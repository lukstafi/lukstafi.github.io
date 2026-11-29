import sys
from collections import defaultdict


class ParseError(Exception):
    pass


def lex(data):
    toks = []
    i, n = 0, len(data)
    alnum = set(b"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_")
    while i < n:
        c = data[i]
        if c in b" \t\n\r":
            i += 1
        elif c == 37:
            while i < n and data[i] != 10:
                i += 1
        elif 97 <= c <= 122 or 65 <= c <= 90:
            j = i + 1
            while j < n and data[j] in alnum and data[j] != 95 or (j < n and data[j] == 95):
                j += 1
            w = data[i:j].decode()
            if 97 <= c <= 122:
                toks.append((w, None) if w in ("not", "count") else ("LOWER", w))
            else:
                toks.append(("UPPER", w))
            i = j
        elif c == 95:
            if i + 1 < n and data[i + 1] in alnum:
                raise ParseError()
            toks.append(("ANON", "_"))
            i += 1
        elif 48 <= c <= 57:
            j = i
            while j < n and 48 <= data[j] <= 57:
                j += 1
            if j - i > 18:
                raise ParseError()
            toks.append(("INT", int(data[i:j])))
            i = j
        elif c in b"(),.=":
            toks.append((chr(c), None))
            i += 1
        elif c == 34:
            j = i + 1
            buf = bytearray()
            while True:
                if j >= n or data[j] == 10:
                    raise ParseError()
                d = data[j]
                if d == 34:
                    j += 1
                    break
                if d == 92:
                    if j + 1 < n and data[j + 1] in (34, 92):
                        buf.append(data[j + 1])
                        j += 2
                        continue
                    raise ParseError()
                buf.append(d)
                j += 1
            toks.append(("STRING", bytes(buf)))
            i = j
        elif c == 60:
            if data[i + 1:i + 2] == b"=":
                toks.append(("<=", None))
                i += 2
            else:
                toks.append(("<", None))
                i += 1
        elif c == 58 and data[i + 1:i + 2] == b"-":
            toks.append((":-", None))
            i += 2
        elif c == 63 and data[i + 1:i + 2] == b"-":
            toks.append(("?-", None))
            i += 2
        elif c == 33 and data[i + 1:i + 2] == b"=":
            toks.append(("!=", None))
            i += 2
        else:
            raise ParseError()
    return toks


# term: ('c', value) | ('v', name) | ('_', None)
class Parser:
    def __init__(self, toks):
        self.t = toks
        self.p = 0

    def peek(self, k=0):
        return self.t[self.p + k][0] if self.p + k < len(self.t) else None

    def take(self, kind=None):
        if self.p >= len(self.t):
            raise ParseError()
        tok = self.t[self.p]
        if kind is not None and tok[0] != kind:
            raise ParseError()
        self.p += 1
        return tok

    def term(self):
        k, v = self.take()
        if k == "LOWER" or k == "INT" or k == "STRING":
            return ("c", v)
        if k == "UPPER":
            return ("v", v)
        if k == "ANON":
            return ("_", None)
        raise ParseError()

    def atom(self):
        name = self.take("LOWER")[1]
        args = []
        if self.peek() == "(":
            self.take()
            args.append(self.term())
            while self.peek() == ",":
                self.take()
                args.append(self.term())
            self.take(")")
        return (name, tuple(args))

    def literal(self):
        k = self.peek()
        if k == "not":
            self.take()
            return ("neg", self.atom())
        if k == "LOWER" and self.peek(1) not in ("=", "!=", "<", "<="):
            return ("pos", self.atom())
        a = self.term()
        op = self.take()[0]
        if op not in ("=", "!=", "<", "<="):
            raise ParseError()
        b = self.term()
        return ({"=": "eq", "!=": "ne", "<": "lt", "<=": "le"}[op], a, b)

    def program(self):
        facts, rules, queries = [], [], []
        while self.p < len(self.t):
            if self.peek() == "?-":
                self.take()
                cnt = self.peek() == "count"
                if cnt:
                    self.take()
                a = self.atom()
                self.take(".")
                queries.append((a[0], a[1], cnt))
            else:
                h = self.atom()
                if self.peek() == ".":
                    self.take()
                    facts.append(h)
                else:
                    self.take(":-")
                    body = [self.literal()]
                    while self.peek() == ",":
                        self.take()
                        body.append(self.literal())
                    self.take(".")
                    rules.append((h, body))
        return facts, rules, queries


def fail(cat):
    sys.stdout.write("error: %s\n" % cat)
    sys.exit(1)


def vars_of(args):
    return {a[1] for a in args if a[0] == "v"}


def check(facts, rules, queries):
    ar = {}
    for a in facts + [r[0] for r in rules] + [(q[0], q[1]) for q in queries] + \
            [l[1] for r in rules for l in r[1] if l[0] in ("pos", "neg")]:
        if ar.setdefault(a[0], len(a[1])) != len(a[1]):
            fail("arity")
    defined = {f[0] for f in facts} | {r[0][0] for r in rules}
    for q in queries:
        if q[0] not in defined:
            fail("undefined")
    for h, body in rules:
        for l in body:
            if l[0] in ("pos", "neg") and l[1][0] not in defined:
                fail("undefined")
    for f in facts:
        if any(t[0] != "c" for t in f[1]):
            fail("unsafe")
    for h, body in rules:
        if any(t[0] == "_" for t in h[1]):
            fail("unsafe")
        posv = set()
        need = vars_of(h[1])
        for l in body:
            if l[0] == "pos":
                posv |= vars_of(l[1][1])
            elif l[0] == "neg":
                need |= vars_of(l[1][1])
            else:
                if l[1][0] == "_" or l[2][0] == "_":
                    fail("unsafe")
                need |= vars_of([l[1], l[2]])
        if not need <= posv:
            fail("unsafe")
    edges = defaultdict(set)
    neg = []
    for h, body in rules:
        for l in body:
            if l[0] in ("pos", "neg"):
                edges[h[0]].add(l[1][0])
                if l[0] == "neg":
                    neg.append((h[0], l[1][0]))
    for h, q in neg:
        seen = {q}
        st = [q]
        while st:
            x = st.pop()
            for y in edges[x]:
                if y not in seen:
                    seen.add(y)
                    st.append(y)
        if h in seen:
            fail("unstratifiable")


def strata(rules):
    s = defaultdict(int)
    changed = True
    while changed:
        changed = False
        for h, body in rules:
            for l in body:
                if l[0] in ("pos", "neg"):
                    need = s[l[1][0]] + (1 if l[0] == "neg" else 0)
                    if s[h[0]] < need:
                        s[h[0]] = need
                        changed = True
    return s


def match_atom(args, tup, b):
    """Return extended binding or None."""
    nb = b
    copied = False
    for t, v in zip(args, tup):
        k = t[0]
        if k == "c":
            if t[1] != v or type(t[1]) is not type(v):
                return None
        elif k == "v":
            name = t[1]
            if name in nb:
                if nb[name] != v or type(nb[name]) is not type(v):
                    return None
            else:
                if not copied:
                    nb = dict(nb)
                    copied = True
                nb[name] = v
    return nb


def val(t, b):
    return t[1] if t[0] == "c" else b[t[1]]


def same(x, y):
    return x == y and type(x) is type(y)


def evaluate(facts, rules):
    M = defaultdict(set)
    for name, args in facts:
        M[name].add(tuple(t[1] for t in args))
    S = strata(rules)
    k = max(S.values(), default=0)
    for i in range(k + 1):
        rs = [r for r in rules if S[r[0][0]] == i]
        if not rs:
            continue
        # prepared rules
        prep = []
        for h, body in rs:
            pos = [l[1] for l in body if l[0] == "pos"]
            filt = [l for l in body if l[0] != "pos"]
            prep.append((h, pos, filt))
        delta = None  # None => first round, all full
        while True:
            index_cache = {}
            new = defaultdict(set)

            def lookup(pred, args, b):
                # candidates for atom given binding b; use index on bound positions
                rel = M.get(pred)
                if not rel:
                    return ()
                pos = []
                key = []
                for j, t in enumerate(args):
                    if t[0] == "c":
                        pos.append(j)
                        key.append(t[1])
                    elif t[0] == "v" and t[1] in b:
                        pos.append(j)
                        key.append(b[t[1]])
                if not pos:
                    return rel
                ck = (pred, tuple(pos))
                idx = index_cache.get(ck)
                if idx is None:
                    idx = defaultdict(list)
                    for tup in rel:
                        idx[tuple(tup[j] for j in pos)].append(tup)
                    index_cache[ck] = idx
                return idx.get(tuple(key), ())

            def run(h, pos, filt, dpos):
                def go(j, b):
                    if j == len(pos):
                        for l in filt:
                            if l[0] == "neg":
                                p, a = l[1]
                                rel = M.get(p)
                                if rel:
                                    if any(t[0] == "_" for t in a):
                                        if any(match_atom(a, tup, b) is not None for tup in rel):
                                            return
                                    elif tuple(val(t, b) for t in a) in rel:
                                        return
                            elif l[0] == "eq":
                                if not same(val(l[1], b), val(l[2], b)):
                                    return
                            elif l[0] == "ne":
                                if same(val(l[1], b), val(l[2], b)):
                                    return
                            else:
                                x, y = sortkey(val(l[1], b)), sortkey(val(l[2], b))
                                if not (x < y if l[0] == "lt" else x <= y):
                                    return
                        tup = tuple(val(t, b) for t in h[1])
                        if tup not in M[h[0]]:
                            new[h[0]].add(tup)
                        return
                    p, a = pos[j]
                    if j == dpos:
                        cands = delta.get(p, ())
                    else:
                        cands = lookup(p, a, b)
                    for tup in cands:
                        nb = match_atom(a, tup, b)
                        if nb is not None:
                            go(j + 1, nb)
                go(0, {})

            for h, pos, filt in prep:
                if delta is None:
                    run(h, pos, filt, -1)
                else:
                    for j, (p, a) in enumerate(pos):
                        if S[p] == i and p in delta:
                            run(h, pos, filt, j)
            added = False
            for p, ts in new.items():
                ts = ts - M[p]
                if ts:
                    M[p] |= ts
                    added = True
                new[p] = ts
            if not added:
                break
            delta = {p: ts for p, ts in new.items() if ts}
    return M


def fmt(t):
    if t[0] == "c":
        if type(t[1]) is bytes:
            return fmtv(t[1])
        return str(t[1])
    if t[0] == "v":
        return t[1]
    return "_"


def fmtv(v):
    if type(v) is bytes:
        return '"' + v.decode("latin-1").replace("\\", "\\\\").replace('"', '\\"') + '"'
    return str(v)


def sortkey(v):
    if type(v) is int:
        return (0, v, "")
    if type(v) is bytes:
        return (2, 0, v)
    return (1, 0, v)


def answer(M, q, out):
    name, args, cnt = q
    out.append("?- " + ("count " if cnt else "") + name + ("(" + ", ".join(fmt(t) for t in args) + ")" if args else "") + ".")
    order = []
    for t in args:
        if t[0] == "v" and t[1] not in order:
            order.append(t[1])
    res = set()
    for tup in M.get(name, ()):
        b = match_atom(args, tup, {})
        if b is not None:
            res.add(tuple(b[v] for v in order))
    if cnt:
        out.append("count = %d" % (len(res) if order else (1 if res else 0)))
    elif not order:
        out.append("yes" if res else "no")
    elif not res:
        out.append("no")
    else:
        for r in sorted(res, key=lambda r: [sortkey(v) for v in r]):
            out.append(", ".join("%s = %s" % (n, fmtv(v)) for n, v in zip(order, r)))


def main():
    data = sys.stdin.buffer.read()
    try:
        facts, rules, queries = Parser(lex(data)).program()
    except ParseError:
        fail("parse")
    check(facts, rules, queries)
    M = evaluate(facts, rules)
    out = []
    for q in queries:
        answer(M, q, out)
    if out:
        sys.stdout.buffer.write(("\n".join(out) + "\n").encode("latin-1"))


sys.setrecursionlimit(10000)
main()
