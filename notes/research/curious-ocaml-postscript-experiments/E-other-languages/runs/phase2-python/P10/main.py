import sys

class ParseError(Exception):
    pass

def lex(data):
    toks = []
    i, n = 0, len(data)
    while i < n:
        c = data[i]
        if c in " \t\n\r":
            i += 1
        elif c == "%":
            while i < n and data[i] != "\n":
                i += 1
        elif "a" <= c <= "z" or "A" <= c <= "Z":
            j = i + 1
            while j < n and (data[j].isascii() and (data[j].isalnum() or data[j] == "_")):
                j += 1
            w = data[i:j]
            if c.isupper():
                toks.append(("UPPER", w))
            elif w == "not":
                toks.append(("not", w))
            elif w == "count":
                toks.append(("count", w))
            else:
                toks.append(("LOWER", w))
            i = j
        elif c == "_":
            if i + 1 < n and data[i + 1].isascii() and (data[i + 1].isalnum() or data[i + 1] == "_"):
                raise ParseError()
            toks.append(("ANON", c))
            i += 1
        elif "0" <= c <= "9":
            j = i
            while j < n and "0" <= data[j] <= "9":
                j += 1
            if j - i > 18:
                raise ParseError()
            toks.append(("INT", int(data[i:j])))
            i = j
        elif c == '"':
            j = i + 1
            buf = []
            while True:
                if j >= n or data[j] == "\n":
                    raise ParseError()
                d = data[j]
                if d == '"':
                    j += 1
                    break
                if d == "\\":
                    if j + 1 >= n or data[j + 1] not in '"\\':
                        raise ParseError()
                    buf.append(data[j + 1])
                    j += 2
                else:
                    buf.append(d)
                    j += 1
            toks.append(("STRING", "".join(buf)))
            i = j
        elif data.startswith("<=", i):
            toks.append(("<=", None)); i += 2
        elif c == "<":
            toks.append(("<", None)); i += 1
        elif data.startswith(":-", i):
            toks.append((":-", None)); i += 2
        elif data.startswith("?-", i):
            toks.append(("?-", None)); i += 2
        elif data.startswith("!=", i):
            toks.append(("!=", None)); i += 2
        elif c in "(),.=":
            toks.append((c, None)); i += 1
        else:
            raise ParseError()
    return toks

# term: (0, value) const | (1, name) var | (2, None) anon
# atom: (pred, tuple of terms)

class Parser:
    def __init__(self, toks):
        self.t = toks
        self.p = 0

    def peek(self, k=0):
        q = self.p + k
        return self.t[q][0] if q < len(self.t) else None

    def next(self):
        if self.p >= len(self.t):
            raise ParseError()
        tk = self.t[self.p]
        self.p += 1
        return tk

    def expect(self, k):
        tk = self.next()
        if tk[0] != k:
            raise ParseError()
        return tk

    def term(self):
        k, v = self.next()
        if k == "LOWER":
            return (0, (1, v))
        if k == "INT":
            return (0, (0, v))
        if k == "STRING":
            return (0, (2, v))
        if k == "UPPER":
            return (1, v)
        if k == "ANON":
            return (2, None)
        raise ParseError()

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
            raise ParseError()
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
                raise ParseError()
        return facts, rules, queries

def fmtv(v):
    if v[0] == 2:
        return '"' + v[1].replace("\\", "\\\\").replace('"', '\\"') + '"'
    return str(v[1])

def fmt(t):
    k, v = t
    if k == 0:
        return fmtv(v)
    if k == 1:
        return str(v)
    return "_"

def check_and_stratify(facts, rules, queries):
    ar = {}
    allatoms = list(facts) + [q[0] for q in queries] + [r[0] for r in rules]
    for _, body in rules:
        for l in body:
            if l[0] in ("pos", "neg"):
                allatoms.append(l[1])
    for name, args in allatoms:
        if ar.setdefault(name, len(args)) != len(args):
            return "arity", None
    defined = {a[0] for a in facts} | {r[0][0] for r in rules}
    for _, body in rules:
        for l in body:
            if l[0] in ("pos", "neg") and l[1][0] not in defined:
                return "undefined", None
    for q in queries:
        if q[0][0] not in defined:
            return "undefined", None
    for _, args in facts:
        if any(t[0] != 0 for t in args):
            return "unsafe", None
    for h, body in rules:
        if any(t[0] == 2 for t in h[1]):
            return "unsafe", None
        posv = set()
        for l in body:
            if l[0] == "pos":
                posv.update(t[1] for t in l[1][1] if t[0] == 1)
        need = [t for t in h[1]]
        for l in body:
            if l[0] == "neg":
                need += l[1][1]
            elif l[0] in ("eq", "ne", "lt", "le"):
                if l[1][0] == 2 or l[2][0] == 2:
                    return "unsafe", None
                need += [l[1], l[2]]
        if any(t[0] == 1 and t[1] not in posv for t in need):
            return "unsafe", None
    edges = {}
    neg = []
    for h, body in rules:
        for l in body:
            if l[0] in ("pos", "neg"):
                q = l[1][0]
                edges.setdefault(h[0], set()).add(q)
                if l[0] == "neg":
                    neg.append((h[0], q))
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
    for h, q in neg:
        if h in reach(q):
            return "unstratifiable", None
    s = {name: 0 for name in ar}
    changed = True
    while changed:
        changed = False
        for h, body in rules:
            for l in body:
                if l[0] in ("pos", "neg"):
                    need = s[l[1][0]] + (1 if l[0] == "neg" else 0)
                    if need > s[h[0]]:
                        s[h[0]] = need
                        changed = True
    return None, s

class Store:
    def __init__(self):
        self.rel = {}
        self.idx = {}  # (pred, positions) -> dict

    def add(self, pred, tup):
        r = self.rel.setdefault(pred, set())
        if tup in r:
            return False
        r.add(tup)
        for (p, pos), d in self.idx.items():
            if p == pred:
                d.setdefault(tuple(tup[i] for i in pos), []).append(tup)
        return True

    def lookup(self, pred, pos, key):
        k = (pred, pos)
        d = self.idx.get(k)
        if d is None:
            d = {}
            for tup in self.rel.get(pred, ()):
                d.setdefault(tuple(tup[i] for i in pos), []).append(tup)
            self.idx[k] = d
        return d.get(key, ())

def val(t, env):
    return t[1] if t[0] == 0 else env[t[1]]

def run_rule(store, head, body, delta_i, delta, out):
    pos_atoms = [(i, l[1]) for i, l in enumerate(body) if l[0] == "pos"]
    filters = [l for l in body if l[0] != "pos"]

    def finish(env):
        for l in filters:
            if l[0] == "neg":
                pred, args = l[1]
                r = store.rel.get(pred)
                if r:
                    if all(t[0] != 2 for t in args):
                        if tuple(val(t, env) for t in args) in r:
                            return
                    else:
                        pos = tuple(j for j, t in enumerate(args) if t[0] != 2)
                        key = tuple(val(args[j], env) for j in pos)
                        if store.lookup(pred, pos, key):
                            return
            elif l[0] == "eq":
                if val(l[1], env) != val(l[2], env):
                    return
            elif l[0] == "ne":
                if val(l[1], env) == val(l[2], env):
                    return
            elif l[0] == "lt":
                if not val(l[1], env) < val(l[2], env):
                    return
            else:
                if not val(l[1], env) <= val(l[2], env):
                    return
        out.append(tuple(val(t, env) for t in head[1]))

    def go(k, env):
        if k == len(pos_atoms):
            finish(env)
            return
        i, (pred, args) = pos_atoms[k]
        if i == delta_i:
            cands = delta
        else:
            pos = []
            key = []
            for j, t in enumerate(args):
                if t[0] == 0:
                    pos.append(j); key.append(t[1])
                elif t[0] == 1 and t[1] in env:
                    pos.append(j); key.append(env[t[1]])
            cands = store.lookup(pred, tuple(pos), tuple(key)) if pos else store.rel.get(pred, ())
        for tup in list(cands):
            e = env
            ok = True
            copied = False
            for j, t in enumerate(args):
                if t[0] == 0:
                    if tup[j] != t[1]:
                        ok = False; break
                elif t[0] == 1:
                    if t[1] in e:
                        if e[t[1]] != tup[j]:
                            ok = False; break
                    else:
                        if not copied:
                            e = dict(e); copied = True
                        e[t[1]] = tup[j]
            if ok:
                go(k + 1, e)

    go(0, {})

def evaluate(facts, rules, strata):
    store = Store()
    for pred, args in facts:
        store.add(pred, tuple(t[1] for t in args))
    k = max(strata.values(), default=0)
    for i in range(k + 1):
        rs = [r for r in rules if strata[r[0][0]] == i]
        if not rs:
            continue
        delta = {}
        def apply(out_list, hp):
            nd = []
            for tup in out_list:
                if store.add(hp, tup):
                    nd.append(tup)
            return nd
        for h, body in rs:
            out = []
            run_rule(store, h, body, -1, None, out)
            delta.setdefault(h[0], []).extend(apply(out, h[0]))
        while any(delta.values()):
            newd = {}
            for h, body in rs:
                for bi, l in enumerate(body):
                    if l[0] == "pos" and l[1][0] in delta and delta[l[1][0]] and strata[l[1][0]] == i:
                        out = []
                        run_rule(store, h, body, bi, delta[l[1][0]], out)
                        newd.setdefault(h[0], []).extend(apply(out, h[0]))
            delta = newd
    return store

def answer(store, q):
    (pred, args), cnt = q
    lines = ["?- " + ("count " if cnt else "") + pred + ("(" + ", ".join(fmt(t) for t in args) + ")" if args else "") + "."]
    vars_ = []
    for t in args:
        if t[0] == 1 and t[1] not in vars_:
            vars_.append(t[1])
    res = set()
    for tup in store.rel.get(pred, ()):
        env = {}
        ok = True
        for t, v in zip(args, tup):
            if t[0] == 0:
                if t[1] != v:
                    ok = False; break
            elif t[0] == 1:
                if env.setdefault(t[1], v) != v:
                    ok = False; break
        if ok:
            res.add(tuple(env[x] for x in vars_))
    if cnt:
        lines.append("count = %d" % (len(res) if vars_ else (1 if res else 0)))
    elif not vars_:
        lines.append("yes" if res else "no")
    elif not res:
        lines.append("no")
    else:
        for tup in sorted(res):
            lines.append(", ".join("%s = %s" % (x, fmtv(v)) for x, v in zip(vars_, tup)))
    return lines

def main():
    data = sys.stdin.buffer.read().decode("latin-1")
    try:
        facts, rules, queries = Parser(lex(data)).program()
    except ParseError:
        print("error: parse")
        sys.exit(1)
    err, strata = check_and_stratify(facts, rules, queries)
    if err:
        print("error: " + err)
        sys.exit(1)
    store = evaluate(facts, rules, strata)
    out = []
    for q in queries:
        out.extend(answer(store, q))
    if out:
        sys.stdout.buffer.write(("\n".join(out) + "\n").encode("latin-1"))

main()
