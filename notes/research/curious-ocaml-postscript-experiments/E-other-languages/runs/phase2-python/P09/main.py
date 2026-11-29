import sys


class ParseError(Exception):
    pass


def tokenize(data):
    toks = []
    i, n = 0, len(data)
    lo = set(range(97, 123))
    up = set(range(65, 91))
    dg = set(range(48, 58))
    while i < n:
        c = data[i]
        if c in (32, 9, 10, 13):
            i += 1
        elif c == 37:
            while i < n and data[i] != 10:
                i += 1
        elif c in lo or c in up or c == 95:
            j = i + 1
            while j < n and (data[j] in lo or data[j] in up or data[j] in dg or data[j] == 95):
                j += 1
            w = data[i:j].decode()
            if c == 95:
                if j - i > 1:
                    raise ParseError
                toks.append(("ANON", "_"))
            elif c in up:
                toks.append(("UPPER", w))
            elif w == "not":
                toks.append(("not", w))
            elif w == "count":
                toks.append(("count", w))
            else:
                toks.append(("LOWER", w))
            i = j
        elif c in dg:
            j = i
            while j < n and data[j] in dg:
                j += 1
            if j - i > 18:
                raise ParseError
            toks.append(("INT", int(data[i:j])))
            i = j
        elif c in (40, 41, 44, 46, 61):
            toks.append((chr(c), None))
            i += 1
        elif c == 34:
            j = i + 1
            buf = bytearray()
            while True:
                if j >= n:
                    raise ParseError
                d = data[j]
                if d == 34:
                    j += 1
                    break
                if d == 10:
                    raise ParseError
                if d == 92:
                    e = data[j + 1:j + 2]
                    if e == b'"' or e == b"\\":
                        buf += e
                        j += 2
                        continue
                    raise ParseError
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
            raise ParseError
    return toks


class Parser:
    def __init__(self, toks):
        self.t = toks
        self.p = 0

    def peek(self, k=0):
        q = self.p + k
        return self.t[q][0] if q < len(self.t) else None

    def next(self):
        if self.p >= len(self.t):
            raise ParseError
        r = self.t[self.p]
        self.p += 1
        return r

    def expect(self, kind):
        r = self.next()
        if r[0] != kind:
            raise ParseError
        return r

    def term(self):
        k, v = self.next()
        if k == "LOWER" or k == "INT" or k == "STRING":
            return ("c", v)
        if k == "UPPER":
            return ("v", v)
        if k == "ANON":
            return ("_", None)
        raise ParseError

    def atom(self):
        name = self.expect("LOWER")[1]
        args = []
        if self.peek() == "(":
            self.next()
            args.append(self.term())
            while self.peek() == ",":
                self.next()
                args.append(self.term())
            self.expect(")")
        return (name, tuple(args))

    def literal(self):
        k = self.peek()
        if k == "not":
            self.next()
            return ("neg", self.atom())
        if k == "LOWER" and self.peek(1) not in ("=", "!=", "<", "<="):
            return ("pos", self.atom())
        a = self.term()
        op = self.next()[0]
        if op not in ("=", "!=", "<", "<="):
            raise ParseError
        b = self.term()
        return ({"=": "eq", "!=": "ne", "<": "lt", "<=": "le"}[op], a, b)

    def program(self):
        facts, rules, queries = [], [], []
        while self.p < len(self.t):
            if self.peek() == "?-":
                self.next()
                cnt = False
                if self.peek() == "count":
                    self.next()
                    cnt = True
                a = self.atom()
                self.expect(".")
                queries.append((a, cnt))
                continue
            h = self.atom()
            k = self.next()[0]
            if k == ".":
                facts.append(h)
            elif k == ":-":
                body = [self.literal()]
                while self.peek() == ",":
                    self.next()
                    body.append(self.literal())
                self.expect(".")
                rules.append((h, body))
            else:
                raise ParseError
        return facts, rules, queries


def fail(cat):
    sys.stdout.write("error: %s\n" % cat)
    sys.exit(1)


def vkey(v):
    if isinstance(v, int):
        return (0, v, b"")
    if isinstance(v, bytes):
        return (2, 0, v)
    return (1, 0, v.encode())


def fmtv(v):
    if isinstance(v, bytes):
        return '"' + v.replace(b"\\", b"\\\\").replace(b'"', b'\\"').decode("latin-1") + '"'
    return str(v)


def fmt(t):
    if t[0] == "c":
        return fmtv(t[1])
    if t[0] == "v":
        return t[1]
    return "_"


def fmt_atom(a):
    if not a[1]:
        return a[0]
    return "%s(%s)" % (a[0], ", ".join(fmt(t) for t in a[1]))


def main():
    data = sys.stdin.buffer.read()
    try:
        facts, rules, queries = Parser(tokenize(data)).program()
    except ParseError:
        fail("parse")
    qflags = [q[1] for q in queries]
    queries = [q[0] for q in queries]
    # arity
    ar = {}
    allatoms = list(facts) + list(queries)
    for h, body in rules:
        allatoms.append(h)
        for l in body:
            if l[0] in ("pos", "neg"):
                allatoms.append(l[1])
    for a in allatoms:
        if ar.setdefault(a[0], len(a[1])) != len(a[1]):
            fail("arity")
    defined = {a[0] for a in facts} | {h[0] for h, _ in rules}
    for h, body in rules:
        for l in body:
            if l[0] in ("pos", "neg") and l[1][0] not in defined:
                fail("undefined")
    for a in queries:
        if a[0] not in defined:
            fail("undefined")
    # safety
    unsafe = False
    for f in facts:
        if any(t[0] != "c" for t in f[1]):
            unsafe = True
    for h, body in rules:
        if any(t[0] == "_" for t in h[1]):
            unsafe = True
        posv = set()
        need = set()
        for t in h[1]:
            if t[0] == "v":
                need.add(t[1])
        for l in body:
            if l[0] == "pos":
                for t in l[1][1]:
                    if t[0] == "v":
                        posv.add(t[1])
            elif l[0] == "neg":
                for t in l[1][1]:
                    if t[0] == "v":
                        need.add(t[1])
            else:
                for t in l[1:]:
                    if t[0] == "_":
                        unsafe = True
                    elif t[0] == "v":
                        need.add(t[1])
        if need - posv:
            unsafe = True
    if unsafe:
        fail("unsafe")
    # stratification
    edges = {}
    negedges = []
    for h, body in rules:
        for l in body:
            if l[0] in ("pos", "neg"):
                edges.setdefault(h[0], set()).add(l[1][0])
                if l[0] == "neg":
                    negedges.append((h[0], l[1][0]))

    def reach(src):
        seen = {src}
        st = [src]
        while st:
            x = st.pop()
            for y in edges.get(x, ()):
                if y not in seen:
                    seen.add(y)
                    st.append(y)
        return seen
    for h, q in negedges:
        if h in reach(q):
            fail("unstratifiable")
    s = {}
    for h, body in rules:
        s.setdefault(h[0], 0)
        for l in body:
            if l[0] in ("pos", "neg"):
                s.setdefault(l[1][0], 0)
    changed = True
    while changed:
        changed = False
        for h, body in rules:
            for l in body:
                if l[0] in ("pos", "neg"):
                    v = s[l[1][0]] + (1 if l[0] == "neg" else 0)
                    if v > s[h[0]]:
                        s[h[0]] = v
                        changed = True

    # evaluation
    rel = {}
    indexes = {}
    by_pred_idx = {}

    def getrel(p):
        r = rel.get(p)
        if r is None:
            r = rel[p] = set()
        return r

    def getindex(p, pos):
        k = (p, pos)
        ix = indexes.get(k)
        if ix is None:
            ix = {}
            for f in getrel(p):
                ix.setdefault(tuple(f[i] for i in pos), []).append(f)
            indexes[k] = ix
            by_pred_idx.setdefault(p, []).append((pos, ix))
        return ix

    def add(p, f):
        r = getrel(p)
        if f in r:
            return False
        r.add(f)
        for pos, ix in by_pred_idx.get(p, ()):
            ix.setdefault(tuple(f[i] for i in pos), []).append(f)
        return True

    for f in facts:
        add(f[0], tuple(t[1] for t in f[1]))

    def plan(rule, dpos):
        """Return list of steps for the rule; dpos = index of delta body atom or None."""
        h, body = rule
        items = list(enumerate(body))
        bound = set()
        steps = []
        remaining = items[:]

        def varsof(l):
            out = set()
            ts = l[1][1] if l[0] in ("pos", "neg") else l[1:]
            for t in ts:
                if t[0] == "v":
                    out.add(t[1])
            return out
        while remaining:
            pick = None
            for it in remaining:
                if it[1][0] != "pos" and varsof(it[1]) <= bound:
                    pick = it
                    break
            if pick is None:
                if dpos is not None and any(i == dpos for i, _ in remaining):
                    pick = [it for it in remaining if it[0] == dpos][0]
                else:
                    best = None
                    for it in remaining:
                        if it[1][0] == "pos":
                            sc = sum(1 for t in it[1][1][1]
                                     if t[0] == "c" or (t[0] == "v" and t[1] in bound))
                            if best is None or sc > best[0]:
                                best = (sc, it)
                    pick = best[1]
            remaining.remove(pick)
            i, l = pick
            if l[0] == "pos":
                terms = l[1][1]
                pos = tuple(j for j, t in enumerate(terms)
                            if t[0] == "c" or (t[0] == "v" and t[1] in bound))
                steps.append(("pos", l[1][0], terms, pos, i == dpos))
                bound |= varsof(l)
            elif l[0] == "neg":
                terms = l[1][1]
                pos = tuple(j for j, t in enumerate(terms) if t[0] != "_")
                steps.append(("neg", l[1][0], terms, pos))
            else:
                steps.append((l[0], l[1], l[2]))
        return steps

    def val(t, env):
        return t[1] if t[0] == "c" else env[t[1]]

    def run(steps, hd, delta, out):
        n = len(steps)
        env = {}

        def go(k):
            if k == n:
                out.add((hd[0], tuple(val(t, env) for t in hd[1])))
                return
            st = steps[k]
            kind = st[0]
            if kind == "pos":
                _, p, terms, pos, isd = st
                if isd:
                    cands = delta.get(p, ())
                elif pos:
                    key = tuple(val(terms[j], env) for j in pos)
                    cands = getindex(p, pos).get(key, ())
                else:
                    cands = getrel(p)
                if isd or not pos:
                    pass
                for f in cands:
                    newb = []
                    ok = True
                    for j, t in enumerate(terms):
                        tk = t[0]
                        if tk == "c":
                            if f[j] != t[1] or type(f[j]) is not type(t[1]):
                                ok = False
                                break
                        elif tk == "v":
                            nm = t[1]
                            if nm in env:
                                v = env[nm]
                                if f[j] != v or type(f[j]) is not type(v):
                                    ok = False
                                    break
                            else:
                                env[nm] = f[j]
                                newb.append(nm)
                    if ok:
                        go(k + 1)
                    for nm in newb:
                        del env[nm]
            elif kind == "neg":
                _, p, terms, pos = st
                key = tuple(val(terms[j], env) for j in pos)
                if key not in getindex(p, pos):
                    go(k + 1)
            else:
                a = val(st[1], env)
                b = val(st[2], env)
                if kind in ("eq", "ne"):
                    eq = a == b and type(a) is type(b)
                    ok2 = eq == (kind == "eq")
                elif kind == "lt":
                    ok2 = vkey(a) < vkey(b)
                else:
                    ok2 = vkey(a) <= vkey(b)
                if ok2:
                    go(k + 1)
        go(0)

    maxs = max(s.values()) if s else 0
    for i in range(maxs + 1):
        srules = [r for r in rules if s[r[0][0]] == i]
        if not srules:
            continue
        spreds = {p for p, v in s.items() if v == i}
        full = [(r[0], plan(r, None)) for r in srules]
        variants = []
        for r in srules:
            for j, l in enumerate(r[1]):
                if l[0] == "pos" and l[1][0] in spreds:
                    variants.append((r[0], plan(r, j)))
        out = set()
        for hd, steps in full:
            run(steps, hd, {}, out)
        delta = {}
        for p in spreds:
            if p in rel:
                delta[p] = list(rel[p])
        while True:
            new = {}
            for p, f in out:
                if add(p, f):
                    new.setdefault(p, []).append(f)
            if not new:
                break
            for p, l in new.items():
                delta.setdefault(p, [])
            # delta = initial facts + new, only on first round; later only new
            nd = new
            if delta is not None and not getattr(main, "_x", None):
                pass
            delta = nd
            out = set()
            for hd, steps in variants:
                run(steps, hd, delta, out)

    # queries
    res = []
    for q, cnt in zip(queries, qflags):
        res.append("?- " + ("count " if cnt else "") + fmt_atom(q) + ".")
        terms = q[1]
        vars_ = []
        for t in terms:
            if t[0] == "v" and t[1] not in vars_:
                vars_.append(t[1])
        tuples = set()
        for f in getrel(q[0]):
            env = {}
            ok = True
            for j, t in enumerate(terms):
                if t[0] == "c":
                    if f[j] != t[1] or type(f[j]) is not type(t[1]):
                        ok = False
                        break
                elif t[0] == "v":
                    if t[1] in env:
                        v = env[t[1]]
                        if f[j] != v or type(f[j]) is not type(v):
                            ok = False
                            break
                    else:
                        env[t[1]] = f[j]
            if ok:
                tuples.add(tuple(env[v] for v in vars_))
        if cnt:
            res.append("count = %d" % (len(tuples) if vars_ else (1 if tuples else 0)))
        elif not vars_:
            res.append("yes" if tuples else "no")
        elif not tuples:
            res.append("no")
        else:
            for tp in sorted(tuples, key=lambda x: [vkey(v) for v in x]):
                res.append(", ".join("%s = %s" % (n, fmtv(v)) for n, v in zip(vars_, tp)))
    if res:
        sys.stdout.write("\n".join(res) + "\n")


main()
