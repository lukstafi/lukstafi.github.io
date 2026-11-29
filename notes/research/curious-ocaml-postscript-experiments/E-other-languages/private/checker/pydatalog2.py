#!/usr/bin/env python3
"""Second, independently written evaluator for kit/SPEC.md extended by
kit2/SPEC-EXT.md, used only to cross-check expected outputs.  Deliberately
structured differently from the OCaml reference:
  - strings are one regex alternative (a whole well-formed string literal);
    a '"' where that regex does not match is a parse error, and the contents
    are recovered by a regex substitution of the two escapes;
  - the reserved words are looked up in a table after the word regex;
  - the order of values is Python's tuple order on (kind, payload) with
    kind 0 = integer, 1 = identifier, 2 = string, payload compared natively
    (text is decoded as latin-1, so str order is byte order);
  - counting queries reuse the answer set and take its length;
  - regex-driven lexer instead of a character loop;
  - the unstratifiable test is the literal reachability definition of SPEC 4
    (a negative edge h->q with h reachable from q), not stratum relaxation;
  - evaluation runs strongly connected components in dependency order
    (each SCC to its own fixpoint), not numbered strata;
  - values are Python tuples (0, int) / (1, str) so that the natural tuple
    order is the SPEC 6 order.
Usage: python3 -I pydatalog.py < program.dl   (prints output, exits 0/1)
"""
import re
import sys

TOKEN_RE = re.compile(r"""
   (?P<ws>[ \t\r\n]+)
 | (?P<string>"(?:[^"\\\n]|\\["\\])*")
 | (?P<comment>%[^\n]*)
 | (?P<word>[a-zA-Z][a-zA-Z0-9_]*)
 | (?P<anon>_(?![a-zA-Z0-9_]))
 | (?P<int>[0-9]+)
 | (?P<punct>:-|\?-|!=|<=|[(),.=<])
""", re.VERBOSE)


RESERVED = ("not", "count")
CMP_OPS = {"=": "eq", "!=": "neq", "<": "lt", "<=": "le"}


class StaticError(Exception):
    pass


def lex(text):
    out = []
    i = 0
    while i < len(text):
        m = TOKEN_RE.match(text, i)
        if not m:
            raise StaticError("parse")
        i = m.end()
        kind = m.lastgroup
        s = m.group()
        if kind in ("ws", "comment"):
            continue
        if kind == "word":
            if s[0].isupper():
                out.append(("var", s))
            elif s in RESERVED:
                out.append((s, s))
            else:
                out.append(("sym", s))
        elif kind == "string":
            out.append(("str", re.sub(r'\\(.)', r'\1', s[1:-1])))
        elif kind == "anon":
            out.append(("anon", "_"))
        elif kind == "int":
            if len(s) > 18:
                raise StaticError("parse")
            out.append(("int", int(s, 10)))
        else:
            out.append((s, s))
    out.append(("eof", None))
    return out


# terms: ("c", value) | ("v", name) | ("_",)
# value: (0, int) | (1, str) | (2, str)   (kind first, so tuple order is SPEC-EXT 4)
class Parser:
    def __init__(self, toks):
        self.t = toks
        self.i = 0

    def kind(self, k=0):
        j = min(self.i + k, len(self.t) - 1)
        return self.t[j][0]

    def take(self, kind=None):
        tok = self.t[self.i]
        if kind is not None and tok[0] != kind:
            raise StaticError("parse")
        if tok[0] != "eof":
            self.i += 1
        return tok

    def term(self):
        k, v = self.take()
        if k == "sym":
            return ("c", (1, v))
        if k == "int":
            return ("c", (0, v))
        if k == "str":
            return ("c", (2, v))
        if k == "var":
            return ("v", v)
        if k == "anon":
            return ("_",)
        raise StaticError("parse")

    def atom(self):
        _, name = self.take("sym")
        args = []
        if self.kind() == "(":
            self.take("(")
            args.append(self.term())
            while self.kind() == ",":
                self.take(",")
                args.append(self.term())
            self.take(")")
        return (name, tuple(args))

    def literal(self):
        k = self.kind()
        if k == "not":
            self.take()
            return ("neg", self.atom())
        if k == "sym" and self.kind(1) not in CMP_OPS:
            return ("pos", self.atom())
        if k in ("sym", "int", "str", "var", "anon"):
            a = self.term()
            op = self.kind()
            if op not in CMP_OPS:
                raise StaticError("parse")
            self.take()
            b = self.term()
            return (CMP_OPS[op], a, b)
        raise StaticError("parse")

    def program(self):
        clauses = []
        while self.kind() != "eof":
            if self.kind() == "?-":
                self.take()
                counting = self.kind() == "count"
                if counting:
                    self.take()
                a = self.atom()
                self.take(".")
                clauses.append(("query", a, counting))
                continue
            head = self.atom()
            if self.kind() == ".":
                self.take()
                clauses.append(("fact", head))
            elif self.kind() == ":-":
                self.take()
                body = [self.literal()]
                while self.kind() == ",":
                    self.take()
                    body.append(self.literal())
                self.take(".")
                clauses.append(("rule", head, body))
            else:
                raise StaticError("parse")
        return clauses


def all_atoms(clauses):
    for c in clauses:
        if c[0] in ("fact", "query"):
            yield c[1]
        else:
            yield c[1]
            for lit in c[2]:
                if lit[0] in ("pos", "neg"):
                    yield lit[1]


def check(clauses):
    arity = {}
    for name, args in all_atoms(clauses):
        if arity.setdefault(name, len(args)) != len(args):
            raise StaticError("arity")
    heads = {c[1][0] for c in clauses if c[0] in ("fact", "rule")}
    used = [c[1] for c in clauses if c[0] == "query"]
    used += [lit[1] for c in clauses if c[0] == "rule" for lit in c[2] if lit[0] in ("pos", "neg")]
    if any(a[0] not in heads for a in used):
        raise StaticError("undefined")
    for c in clauses:
        if c[0] == "fact":
            if any(t[0] != "c" for t in c[1][1]):
                raise StaticError("unsafe")
        elif c[0] == "rule":
            head, body = c[1], c[2]
            safe = {t[1] for lit in body if lit[0] == "pos" for t in lit[1][1] if t[0] == "v"}
            needed = []
            if any(t[0] == "_" for t in head[1]):
                raise StaticError("unsafe")
            needed += [t for t in head[1]]
            for lit in body:
                if lit[0] == "neg":
                    needed += list(lit[1][1])
                elif lit[0] in ("eq", "neq", "lt", "le"):
                    if lit[1][0] == "_" or lit[2][0] == "_":
                        raise StaticError("unsafe")
                    needed += [lit[1], lit[2]]
            for t in needed:
                if t[0] == "v" and t[1] not in safe:
                    raise StaticError("unsafe")
    # dependency graph
    edges = []
    preds = {a[0] for a in all_atoms(clauses)}
    for c in clauses:
        if c[0] == "rule":
            for lit in c[2]:
                if lit[0] in ("pos", "neg"):
                    edges.append((c[1][0], lit[1][0], lit[0] == "neg"))
    succ = {p: set() for p in preds}
    for h, q, _ in edges:
        succ[h].add(q)

    def reach(p):
        seen = {p}
        stack = [p]
        while stack:
            x = stack.pop()
            for y in succ[x]:
                if y not in seen:
                    seen.add(y)
                    stack.append(y)
        return seen

    reachable = {p: reach(p) for p in preds}
    for h, q, neg in edges:
        if neg and h in reachable[q]:
            raise StaticError("unstratifiable")
    return preds, reachable


def matches(pattern, fact, env):
    env = dict(env)
    for t, v in zip(pattern, fact):
        if t[0] == "_":
            continue
        if t[0] == "c":
            if t[1] != v:
                return None
        else:
            if t[1] in env:
                if env[t[1]] != v:
                    return None
            else:
                env[t[1]] = v
    return env


def val(t, env):
    return t[1] if t[0] == "c" else env[t[1]]


def run_rule(rule, db):
    head, body = rule[1], rule[2]
    envs = [{}]
    for lit in body:
        if lit[0] == "pos":
            name, pat = lit[1]
            envs = [e2 for e in envs for f in db.get(name, ()) for e2 in [matches(pat, f, e)] if e2 is not None]
    out = set()
    for e in envs:
        ok = True
        for lit in body:
            if lit[0] == "neg":
                name, pat = lit[1]
                inst = tuple(("c", e[t[1]]) if t[0] == "v" else t for t in pat)
                if any(matches(inst, f, {}) is not None for f in db.get(name, ())):
                    ok = False
            elif lit[0] == "eq":
                ok = ok and val(lit[1], e) == val(lit[2], e)
            elif lit[0] == "neq":
                ok = ok and val(lit[1], e) != val(lit[2], e)
            elif lit[0] == "lt":
                ok = ok and val(lit[1], e) < val(lit[2], e)
            elif lit[0] == "le":
                ok = ok and val(lit[1], e) <= val(lit[2], e)
        if ok:
            out.add(tuple(val(t, e) for t in head[1]))
    return out


def evaluate(clauses, preds, reachable):
    db = {}
    for c in clauses:
        if c[0] == "fact":
            db.setdefault(c[1][0], set()).add(tuple(t[1] for t in c[1][1]))
    # SCCs: p ~ q iff mutually reachable
    sccs = []
    done = set()
    for p in sorted(preds):
        if p in done:
            continue
        comp = {q for q in preds if q in reachable[p] and p in reachable[q]}
        done |= comp
        sccs.append(comp)
    # order: an SCC must come after every SCC it reaches
    ordered = []
    remaining = list(sccs)
    while remaining:
        for comp in remaining:
            p = next(iter(comp))
            deps = reachable[p] - comp
            if all(any(d in o for o in ordered) for d in deps):
                ordered.append(comp)
                remaining.remove(comp)
                break
        else:
            raise AssertionError("no SCC order")
    rules = [c for c in clauses if c[0] == "rule"]
    for comp in ordered:
        mine = [r for r in rules if r[1][0] in comp]
        while True:
            new = False
            for r in mine:
                for f in run_rule(r, db):
                    s = db.setdefault(r[1][0], set())
                    if f not in s:
                        s.add(f)
                        new = True
            if not new:
                break
    return db


def show_val(v):
    if v[0] == 2:
        return '"' + "".join("\\" + ch if ch in '"\\' else ch for ch in v[1]) + '"'
    return str(v[1])


def show_term(t):
    if t[0] == "c":
        return show_val(t[1])
    return "_" if t[0] == "_" else t[1]


def main():
    text = sys.stdin.buffer.read().decode("latin-1")
    try:
        clauses = Parser(lex(text)).program()
        preds, reachable = check(clauses)
    except StaticError as e:
        sys.stdout.buffer.write(("error: %s\n" % e.args[0]).encode("latin-1"))
        sys.exit(1)
    db = evaluate(clauses, preds, reachable)
    lines = []
    for c in clauses:
        if c[0] != "query":
            continue
        name, pat = c[1]
        counting = c[2]
        lines.append(("?- count " if counting else "?- ") + name + ("(" + ", ".join(show_term(t) for t in pat) + ")" if pat else "") + ".")
        order = []
        for t in pat:
            if t[0] == "v" and t[1] not in order:
                order.append(t[1])
        found = set()
        for f in db.get(name, ()):
            e = matches(pat, f, {})
            if e is not None:
                found.add(tuple(e[v] for v in order))
        if counting:
            lines.append("count = %d" % len(found))
        elif not order:
            lines.append("yes" if found else "no")
        elif not found:
            lines.append("no")
        else:
            for tup in sorted(found):
                lines.append(", ".join("%s = %s" % (v, show_val(x)) for v, x in zip(order, tup)))
    sys.stdout.buffer.write("".join(l + "\n" for l in lines).encode("latin-1"))
    sys.exit(0)


if __name__ == "__main__":
    main()
