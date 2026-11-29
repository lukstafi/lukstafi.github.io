import sys


class ParseError(Exception):
    pass


def lex(data):
    s = data.decode("latin-1")
    n = len(s)
    i = 0
    toks = []
    while i < n:
        c = s[i]
        if c in " \t\n\r":
            i += 1
        elif c == "%":
            j = s.find("\n", i)
            i = n if j < 0 else j + 1
        elif "a" <= c <= "z" or "A" <= c <= "Z":
            j = i + 1
            while j < n and (s[j].isascii() and (s[j].isalnum() or s[j] == "_")):
                j += 1
            w = s[i:j]
            if c >= "a":
                toks.append((w, w) if w in ("not", "count") else ("LOWER", w))
            else:
                toks.append(("UPPER", w))
            i = j
        elif c == "_":
            if i + 1 < n and s[i + 1].isascii() and (s[i + 1].isalnum() or s[i + 1] == "_"):
                raise ParseError
            toks.append(("ANON", "_"))
            i += 1
        elif "0" <= c <= "9":
            j = i
            while j < n and "0" <= s[j] <= "9":
                j += 1
            if j - i > 18:
                raise ParseError
            toks.append(("INT", int(s[i:j])))
            i = j
        elif c == '"':
            j = i + 1
            buf = []
            while True:
                if j >= n or s[j] == "\n":
                    raise ParseError
                d = s[j]
                if d == '"':
                    break
                if d == "\\":
                    if j + 1 < n and s[j + 1] in '"\\':
                        buf.append(s[j + 1])
                        j += 2
                        continue
                    raise ParseError
                buf.append(d)
                j += 1
            toks.append(("STRING", "".join(buf).encode("latin-1")))
            i = j + 1
        elif c == "<":
            if s[i + 1:i + 2] == "=":
                toks.append(("<=", "<="))
                i += 2
            else:
                toks.append(("<", "<"))
                i += 1
        elif c in "(),.=":
            toks.append((c, c))
            i += 1
        elif c == ":" and s[i + 1:i + 2] == "-":
            toks.append((":-", ":-"))
            i += 2
        elif c == "?" and s[i + 1:i + 2] == "-":
            toks.append(("?-", "?-"))
            i += 2
        elif c == "!" and s[i + 1:i + 2] == "=":
            toks.append(("!=", "!="))
            i += 2
        else:
            raise ParseError
    return toks


# term: ("c", value) | ("v", name) | ("_", None)
# atom: (pred, [terms])
# literal: ("pos", atom) | ("neg", atom) | ("eq", t1, t2) | ("ne", t1, t2)

OPS = {"=": "eq", "!=": "ne", "<": "lt", "<=": "le"}


def parse(toks):
    pos = 0
    n = len(toks)

    def peek(k=0):
        return toks[pos + k][0] if pos + k < n else None

    def take(kind=None):
        nonlocal pos
        if pos >= n:
            raise ParseError
        t = toks[pos]
        if kind is not None and t[0] != kind:
            raise ParseError
        pos += 1
        return t

    def term():
        k, v = take()
        if k in ("LOWER", "INT", "STRING"):
            return ("c", v)
        if k == "UPPER":
            return ("v", v)
        if k == "ANON":
            return ("_", None)
        raise ParseError

    def atom():
        name = take("LOWER")[1]
        args = []
        if peek() == "(":
            take()
            args.append(term())
            while peek() == ",":
                take()
                args.append(term())
            take(")")
        return (name, args)

    def literal():
        k = peek()
        if k == "not":
            take()
            return ("neg", atom())
        if k == "LOWER" and peek(1) not in ("=", "!=", "<", "<="):
            return ("pos", atom())
        if k in ("LOWER", "INT", "STRING", "UPPER", "ANON"):
            a = term()
            op = take()[0]
            if op not in OPS:
                raise ParseError
            b = term()
            return (OPS[op], a, b)
        raise ParseError

    facts, rules, queries = [], [], []
    while pos < n:
        if peek() == "?-":
            take()
            cnt = False
            if peek() == "count":
                take()
                cnt = True
            a = atom()
            take(".")
            queries.append((a[0], a[1], cnt))
            continue
        h = atom()
        k = take()[0]
        if k == ".":
            facts.append(h)
        elif k == ":-":
            body = [literal()]
            while peek() == ",":
                take()
                body.append(literal())
            take(".")
            rules.append((h, body))
        else:
            raise ParseError
    return facts, rules, queries


CMP = ("eq", "ne", "lt", "le")


def check(facts, rules, queries):
    arity = {}
    bad = False

    def reg(a):
        nonlocal bad
        if arity.setdefault(a[0], len(a[1])) != len(a[1]):
            bad = True

    for a in facts:
        reg(a)
    for h, body in rules:
        reg(h)
        for l in body:
            if l[0] in ("pos", "neg"):
                reg(l[1])
    for a in queries:
        reg(a[:2])
    if bad:
        return "arity"
    defined = {a[0] for a in facts} | {h[0] for h, _ in rules}
    for h, body in rules:
        for l in body:
            if l[0] in ("pos", "neg") and l[1][0] not in defined:
                return "undefined"
    for q in queries:
        if q[0] not in defined:
            return "undefined"
    unsafe = False
    for a in facts:
        if any(t[0] != "c" for t in a[1]):
            unsafe = True
    for h, body in rules:
        if any(t[0] == "_" for t in h[1]):
            unsafe = True
        posv = set()
        for l in body:
            if l[0] == "pos":
                for t in l[1][1]:
                    if t[0] == "v":
                        posv.add(t[1])
        need = [t for t in h[1]]
        for l in body:
            if l[0] == "neg":
                need += [t for t in l[1][1] if t[0] == "v"]
            elif l[0] in CMP:
                for t in l[1:]:
                    if t[0] == "_":
                        unsafe = True
                    need.append(t)
        for t in need:
            if t[0] == "v" and t[1] not in posv:
                unsafe = True
    if unsafe:
        return "unsafe"
    edges = {}
    neg = []
    for h, body in rules:
        for l in body:
            if l[0] in ("pos", "neg"):
                q = l[1][0]
                edges.setdefault(h[0], set()).add(q)
                if l[0] == "neg":
                    neg.append((h[0], q))
    for h, q in neg:
        seen = {q}
        stack = [q]
        while stack:
            x = stack.pop()
            for y in edges.get(x, ()):
                if y not in seen:
                    seen.add(y)
                    stack.append(y)
        if h in seen:
            return "unstratifiable"
    return None


class Rel:
    def __init__(self):
        self.tuples = set()
        self.idx = {}

    def add(self, t):
        if t in self.tuples:
            return False
        self.tuples.add(t)
        for cols, d in self.idx.items():
            d.setdefault(tuple(t[c] for c in cols), []).append(t)
        return True

    def lookup(self, cols, key):
        if not cols:
            return self.tuples
        d = self.idx.get(cols)
        if d is None:
            d = {}
            for t in self.tuples:
                d.setdefault(tuple(t[c] for c in cols), []).append(t)
            self.idx[cols] = d
        return d.get(key, ())


def compile_rule(h, body):
    vars_ = {}

    def ct(t):
        if t[0] == "c":
            return (0, t[1])
        if t[0] == "_":
            return (2, None)
        return (1, vars_.setdefault(t[1], len(vars_)))

    pos = [(l[1][0], [ct(t) for t in l[1][1]]) for l in body if l[0] == "pos"]
    negs = [(l[1][0], [ct(t) for t in l[1][1]]) for l in body if l[0] == "neg"]
    cmps = [(l[0], ct(l[1]), ct(l[2])) for l in body if l[0] in CMP]
    head = (h[0], [ct(t) for t in h[1]])
    return head, pos, negs, cmps, len(vars_)


def run_rule(rule, M, delta_idx, delta, out):
    head, pos, negs, cmps, nv = rule
    env = [None] * nv
    np_ = len(pos)

    def val(t):
        return t[1] if t[0] == 0 else env[t[1]]

    def finish():
        for op, a, b in cmps:
            x, y = val(a), val(b)
            if op == "eq":
                ok = x == y
            elif op == "ne":
                ok = x != y
            else:
                kx, ky = vkey(x), vkey(y)
                ok = kx < ky if op == "lt" else kx <= ky
            if not ok:
                return
        for pred, terms in negs:
            r = M.get(pred)
            if r is None:
                continue
            cols = tuple(i for i, t in enumerate(terms) if t[0] != 2)
            key = tuple(val(terms[i]) for i in cols)
            if len(r.lookup(cols, key)) > 0:
                return
        out.append((head[0], tuple(val(t) for t in head[1])))

    def go(k):
        if k == np_:
            finish()
            return
        pred, terms = pos[k]
        r = delta if k == delta_idx else M.get(pred)
        if r is None:
            return
        cols = []
        key = []
        for i, t in enumerate(terms):
            if t[0] == 0:
                cols.append(i)
                key.append(t[1])
            elif t[0] == 1 and env[t[1]] is not None:
                cols.append(i)
                key.append(env[t[1]])
        for tup in list(r.lookup(tuple(cols), tuple(key))):
            bound = []
            ok = True
            for i, t in enumerate(terms):
                if t[0] == 1:
                    cur = env[t[1]]
                    if cur is None:
                        env[t[1]] = tup[i]
                        bound.append(t[1])
                    elif cur != tup[i]:
                        ok = False
                        break
            if ok:
                go(k + 1)
            for v in bound:
                env[v] = None

    go(0)


def vkey(v):
    if isinstance(v, int):
        return (0, v, b"")
    if isinstance(v, str):
        return (1, 0, v.encode("latin-1"))
    return (2, 0, v)


def fmt(v):
    if isinstance(v, bytes):
        return '"' + v.decode("latin-1").replace("\\", "\\\\").replace('"', '\\"') + '"'
    return str(v)


def fmt_term(t):
    if t[0] == "c":
        return fmt(t[1])
    if t[0] == "v":
        return t[1]
    return "_"


def main():
    data = sys.stdin.buffer.read()
    try:
        facts, rules, queries = parse(lex(data))
    except ParseError:
        print("error: parse")
        sys.exit(1)
    err = check(facts, rules, queries)
    if err:
        print("error: " + err)
        sys.exit(1)

    M = {}
    for a in facts:
        M.setdefault(a[0], Rel()).add(tuple(t[1] for t in a[1]))

    preds = set(M)
    edges = []
    for h, body in rules:
        preds.add(h[0])
        for l in body:
            if l[0] in ("pos", "neg"):
                preds.add(l[1][0])
                edges.append((h[0], l[1][0], l[0] == "neg"))
    s = {p: 0 for p in preds}
    changed = True
    while changed:
        changed = False
        for h, q, ng in edges:
            need = s[q] + (1 if ng else 0)
            if s[h] < need:
                s[h] = need
                changed = True
    k = max(s.values(), default=0)
    compiled = [(h[0], compile_rule(h, body)) for h, body in rules]
    for i in range(k + 1):
        rs = [c for p, c in compiled if s[p] == i]
        if not rs:
            continue
        out = []
        for r in rs:
            run_rule(r, M, -1, None, out)
        while True:
            delta = {}
            for p, t in out:
                rel = M.setdefault(p, Rel())
                if rel.add(t):
                    delta.setdefault(p, Rel()).add(t)
            if not delta:
                break
            out = []
            for r in rs:
                for j, (pred, _) in enumerate(r[1]):
                    if s[pred] == i and pred in delta:
                        run_rule(r, M, j, delta[pred], out)

    lines = []
    for pred, args, cnt in queries:
        lines.append("?- " + ("count " if cnt else "") + pred + ("(" + ", ".join(fmt_term(t) for t in args) + ")" if args else "") + ".")
        vnames = []
        for t in args:
            if t[0] == "v" and t[1] not in vnames:
                vnames.append(t[1])
        res = set()
        rel = M.get(pred)
        if rel:
            for tup in rel.tuples:
                th = {}
                ok = True
                for t, v in zip(args, tup):
                    if t[0] == "c":
                        if t[1] != v:
                            ok = False
                            break
                    elif t[0] == "v":
                        if th.setdefault(t[1], v) != v:
                            ok = False
                            break
                if ok:
                    res.add(tuple(th[x] for x in vnames))
        if cnt:
            lines.append("count = %d" % len(res))
        elif not vnames:
            lines.append("yes" if res else "no")
        elif not res:
            lines.append("no")
        else:
            for tup in sorted(res, key=lambda t: [vkey(v) for v in t]):
                lines.append(", ".join(n + " = " + fmt(v) for n, v in zip(vnames, tup)))
    sys.stdout.buffer.write("".join(l + "\n" for l in lines).encode("latin-1"))


if __name__ == "__main__":
    sys.setrecursionlimit(10000)
    main()
