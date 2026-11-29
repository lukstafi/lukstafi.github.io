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
            if c.islower():
                toks.append((w, None) if w in ("not", "count") else ("LOWER", w))
            else:
                toks.append(("UPPER", w))
            i = j
        elif c == "_":
            if i + 1 < n and data[i + 1].isascii() and (data[i + 1].isalnum() or data[i + 1] == "_"):
                raise ParseError
            toks.append(("ANON", "_"))
            i += 1
        elif "0" <= c <= "9":
            j = i
            while j < n and "0" <= data[j] <= "9":
                j += 1
            if j - i > 18:
                raise ParseError
            toks.append(("INT", int(data[i:j])))
            i = j
        elif c == ":" and data[i:i + 2] == ":-":
            toks.append((":-", None)); i += 2
        elif c == "?" and data[i:i + 2] == "?-":
            toks.append(("?-", None)); i += 2
        elif c == "!" and data[i:i + 2] == "!=":
            toks.append(("!=", None)); i += 2
        elif c == '"':
            j = i + 1
            buf = []
            while True:
                if j >= n or data[j] == "\n":
                    raise ParseError
                d = data[j]
                if d == '"':
                    break
                if d == "\\":
                    if j + 1 < n and data[j + 1] in '"\\':
                        buf.append(data[j + 1])
                        j += 2
                        continue
                    raise ParseError
                buf.append(d)
                j += 1
            toks.append(("STRING", "".join(buf)))
            i = j + 1
        elif c == "<":
            if data[i:i + 2] == "<=":
                toks.append(("<=", None)); i += 2
            else:
                toks.append(("<", None)); i += 1
        elif c in "(),.=":
            toks.append((c, None)); i += 1
        else:
            raise ParseError
    return toks


# term: ('c', value) | ('v', name) | ('_',)
CMPOPS = ("=", "!=", "<", "<=")


def parse(toks):
    pos = 0
    n = len(toks)

    def peek(k=0):
        return toks[pos + k][0] if pos + k < n else None

    def take(kind):
        nonlocal pos
        if peek() != kind:
            raise ParseError
        v = toks[pos][1]
        pos += 1
        return v

    def term():
        nonlocal pos
        k = peek()
        if k == "LOWER" or k == "INT":
            v = toks[pos][1]; pos += 1
            return ("c", v)
        if k == "STRING":
            v = toks[pos][1]; pos += 1
            return ("c", ("s", v))
        if k == "UPPER":
            v = toks[pos][1]; pos += 1
            return ("v", v)
        if k == "ANON":
            pos += 1
            return ("_",)
        raise ParseError

    def atom():
        name = take("LOWER")
        args = []
        if peek() == "(":
            pos_inc()
            args.append(term())
            while peek() == ",":
                pos_inc()
                args.append(term())
            take(")")
        return (name, args)

    def pos_inc():
        nonlocal pos
        pos += 1

    facts, rules, queries = [], [], []
    while pos < n:
        if peek() == "?-":
            pos += 1
            cnt = False
            if peek() == "count":
                pos += 1
                cnt = True
            a = atom()
            take(".")
            queries.append((a, cnt))
            continue
        h = atom()
        if peek() == ".":
            pos += 1
            facts.append(h)
            continue
        take(":-")
        body = []
        while True:
            k = peek()
            if k == "not":
                pos += 1
                body.append(("neg", atom()))
            elif k == "LOWER" and peek(1) in CMPOPS:
                t1 = term()
                op = toks[pos][0]; pos += 1
                body.append((op, t1, term()))
            elif k == "LOWER":
                body.append(("pos", atom()))
            else:
                t1 = term()
                if peek() not in CMPOPS:
                    raise ParseError
                op = toks[pos][0]; pos += 1
                body.append((op, t1, term()))
            if peek() == ",":
                pos += 1
                continue
            take(".")
            break
        rules.append((h, body))
    return facts, rules, queries


def static_check(facts, rules, queries):
    arity = {}
    bad = False
    atoms = list(facts) + [q[0] for q in queries]
    for h, body in rules:
        atoms.append(h)
        for l in body:
            if l[0] in ("pos", "neg"):
                atoms.append(l[1])
    for name, args in atoms:
        if arity.setdefault(name, len(args)) != len(args):
            return "arity"
    defined = {a[0] for a in facts} | {h[0] for h, _ in rules}
    for h, body in rules:
        for l in body:
            if l[0] in ("pos", "neg") and l[1][0] not in defined:
                return "undefined"
    for q, _ in queries:
        if q[0] not in defined:
            return "undefined"
    for name, args in facts:
        if any(t[0] != "c" for t in args):
            return "unsafe"
    for h, body in rules:
        if any(t[0] == "_" for t in h[1]):
            return "unsafe"
        posvars = set()
        need = set()
        for t in h[1]:
            if t[0] == "v":
                need.add(t[1])
        for l in body:
            if l[0] == "pos":
                for t in l[1][1]:
                    if t[0] == "v":
                        posvars.add(t[1])
            elif l[0] == "neg":
                for t in l[1][1]:
                    if t[0] == "v":
                        need.add(t[1])
            else:
                for t in l[1:]:
                    if t[0] == "_":
                        return "unsafe"
                    if t[0] == "v":
                        need.add(t[1])
        if not need <= posvars:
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
        self.s = set()
        self.idx = {}

    def add(self, t):
        if t in self.s:
            return False
        self.s.add(t)
        for ps, d in self.idx.items():
            d.setdefault(tuple(t[p] for p in ps), []).append(t)
        return True

    def lookup(self, ps, key):
        d = self.idx.get(ps)
        if d is None:
            d = {}
            for t in self.s:
                d.setdefault(tuple(t[p] for p in ps), []).append(t)
            self.idx[ps] = d
        return d.get(key, ())


def compile_rule(h, body):
    vm = {}

    def conv(t):
        if t[0] == "c":
            return ("c", t[1])
        if t[0] == "_":
            return ("w",)
        if t[1] not in vm:
            vm[t[1]] = len(vm)
        return ("v", vm[t[1]])

    poss, negs, cmps = [], [], []
    for l in body:
        if l[0] == "pos":
            poss.append((l[1][0], [conv(t) for t in l[1][1]]))
    for l in body:
        if l[0] == "neg":
            negs.append((l[1][0], [conv(t) for t in l[1][1]]))
        elif l[0] != "pos":
            cmps.append((l[0], conv(l[1]), conv(l[2])))
    head = (h[0], [conv(t) for t in h[1]])
    return head, poss, negs, cmps, len(vm)


def order_atoms(poss, first):
    order = []
    bound = set()
    rem = list(range(len(poss)))
    if first is not None:
        order.append(first)
        rem.remove(first)
        for a in poss[first][1]:
            if a[0] == "v":
                bound.add(a[1])
    while rem:
        def score(i):
            return sum(1 for a in poss[i][1] if a[0] == "c" or (a[0] == "v" and a[1] in bound))
        b = max(rem, key=score)
        rem.remove(b)
        order.append(b)
        for a in poss[b][1]:
            if a[0] == "v":
                bound.add(a[1])
    return order


def fire(crule, M, delta_i, delta_rel, out):
    head, poss, negs, cmps, nv = crule
    order = order_atoms(poss, delta_i)
    env = [None] * nv

    def val(a):
        return a[1] if a[0] == "c" else env[a[1]]

    def finish():
        for pred, args in negs:
            r = M.get(pred)
            if r is None:
                continue
            ps = tuple(i for i, a in enumerate(args) if a[0] != "w")
            key = tuple(val(args[i]) for i in ps)
            if ps:
                if r.lookup(ps, key):
                    return
            elif r.s:
                return
        for eq, a, b in cmps:
            x, y = val(a), val(b)
            if eq == "=":
                ok = x == y
            elif eq == "!=":
                ok = x != y
            elif eq == "<":
                ok = sortkey_val(x) < sortkey_val(y)
            else:
                ok = sortkey_val(x) <= sortkey_val(y)
            if not ok:
                return
        out.append((head[0], tuple(val(a) for a in head[1])))

    def go(k):
        if k == len(order):
            finish()
            return
        i = order[k]
        pred, args = poss[i]
        if i == delta_i:
            cands = delta_rel.s
            ps = ()
            key = ()
        else:
            r = M.get(pred)
            if r is None:
                return
            ps = tuple(j for j, a in enumerate(args)
                       if a[0] == "c" or (a[0] == "v" and env[a[1]] is not None))
            key = tuple(val(args[j]) for j in ps)
            cands = r.lookup(ps, key) if ps else r.s
        for t in cands:
            newly = []
            ok = True
            for j, a in enumerate(args):
                if a[0] == "c":
                    if t[j] != a[1]:
                        ok = False
                        break
                elif a[0] == "v":
                    cur = env[a[1]]
                    if cur is None:
                        env[a[1]] = t[j]
                        newly.append(a[1])
                    elif cur != t[j]:
                        ok = False
                        break
            if ok:
                go(k + 1)
            for v in newly:
                env[v] = None

    go(0)


def sortkey_val(v):
    if isinstance(v, int):
        return (0, v, "")
    if isinstance(v, tuple):
        return (2, 0, v[1])
    return (1, 0, v)


def fmt(v):
    if isinstance(v, tuple):
        return '"' + v[1].replace("\\", "\\\\").replace('"', '\\"') + '"'
    return str(v)


def main():
    data = sys.stdin.buffer.read().decode("latin-1")
    try:
        facts, rules, queries = parse(lex(data))
    except ParseError:
        print("error: parse")
        sys.exit(1)
    err = static_check(facts, rules, queries)
    if err:
        print("error: " + err)
        sys.exit(1)

    M = {}
    for name, args in facts:
        M.setdefault(name, Rel()).add(tuple(a[1] for a in args))

    # strata
    strat = {}
    cons = []
    for h, body in rules:
        strat.setdefault(h[0], 0)
        for l in body:
            if l[0] in ("pos", "neg"):
                strat.setdefault(l[1][0], 0)
                cons.append((h[0], l[1][0], 1 if l[0] == "neg" else 0))
    changed = True
    while changed:
        changed = False
        for h, q, w in cons:
            if strat[h] < strat[q] + w:
                strat[h] = strat[q] + w
                changed = True
    crules = [(compile_rule(h, b)) for h, b in rules]
    maxs = max(strat.values(), default=-1)
    for s in range(maxs + 1):
        rs = [c for c in crules if strat[c[0][0]] == s]
        if not rs:
            continue
        heads = {c[0][0] for c in rs}
        out = []
        for c in rs:
            fire(c, M, None, None, out)
        while True:
            delta = {}
            for p, t in out:
                r = M.setdefault(p, Rel())
                if r.add(t):
                    delta.setdefault(p, Rel()).add(t)
            if not delta:
                break
            out = []
            for c in rs:
                for i, (pred, _) in enumerate(c[1]):
                    if pred in heads and pred in delta:
                        fire(c, M, i, delta[pred], out)

    lines = []
    for (name, args), cnt in queries:
        def tf(t):
            if t[0] == "c":
                return fmt(t[1])
            if t[0] == "v":
                return t[1]
            return "_"
        lines.append("?- " + ("count " if cnt else "") + name + ("(" + ", ".join(tf(t) for t in args) + ")" if args else "") + ".")
        vars_ = []
        for t in args:
            if t[0] == "v" and t[1] not in vars_:
                vars_.append(t[1])
        r = M.get(name)
        res = set()
        if r is not None:
            for f in r.s:
                th = {}
                ok = True
                for t, v in zip(args, f):
                    if t[0] == "c":
                        if t[1] != v:
                            ok = False
                            break
                    elif t[0] == "v":
                        if th.setdefault(t[1], v) != v:
                            ok = False
                            break
                if ok:
                    res.add(tuple(th[x] for x in vars_))
        if cnt:
            lines.append("count = %d" % (len(res) if vars_ else (1 if res else 0)))
        elif not res:
            lines.append("no")
        elif not vars_:
            lines.append("yes")
        else:
            for tup in sorted(res, key=lambda tp: [sortkey_val(v) for v in tp]):
                lines.append(", ".join(x + " = " + fmt(v) for x, v in zip(vars_, tup)))
    sys.stdout.write("".join(l + "\n" for l in lines))


sys.setrecursionlimit(10000)
main()
