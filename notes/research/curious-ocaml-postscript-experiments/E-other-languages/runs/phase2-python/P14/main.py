import sys

class ParseError(Exception):
    pass

class Str:
    __slots__ = ('s',)
    def __init__(self, s):
        self.s = s
    def __eq__(self, o):
        return isinstance(o, Str) and o.s == self.s
    def __ne__(self, o):
        return not self.__eq__(o)
    def __hash__(self):
        return hash(('S', self.s))

def lex(s):
    toks = []
    i = 0
    n = len(s)
    while i < n:
        c = s[i]
        if c in ' \t\n\r':
            i += 1
        elif c == '%':
            while i < n and s[i] != '\n':
                i += 1
        elif c.isascii() and c.isalpha():
            j = i + 1
            while j < n and s[j].isascii() and (s[j].isalnum() or s[j] == '_'):
                j += 1
            w = s[i:j]
            if w == 'not' or w == 'count':
                toks.append((w, w))
            elif c.islower():
                toks.append(('low', w))
            else:
                toks.append(('up', w))
            i = j
        elif c == '_':
            if i + 1 < n and s[i + 1].isascii() and (s[i + 1].isalnum() or s[i + 1] == '_'):
                raise ParseError()
            toks.append(('anon', '_'))
            i += 1
        elif '0' <= c <= '9':
            j = i
            while j < n and '0' <= s[j] <= '9':
                j += 1
            if j - i > 18:
                raise ParseError()
            toks.append(('int', int(s[i:j])))
            i = j
        elif c == '"':
            j = i + 1
            buf = []
            while True:
                if j >= n or s[j] == '\n':
                    raise ParseError()
                d = s[j]
                if d == '"':
                    break
                if d == '\\':
                    if j + 1 < n and s[j + 1] in '"\\':
                        buf.append(s[j + 1])
                        j += 2
                        continue
                    raise ParseError()
                buf.append(d)
                j += 1
            toks.append(('str', Str(''.join(buf))))
            i = j + 1
        elif s.startswith('<=', i):
            toks.append(('<=', '<='))
            i += 2
        elif c == '<':
            toks.append(('<', '<'))
            i += 1
        elif c in '(),.=':
            toks.append((c, c))
            i += 1
        elif s.startswith(':-', i):
            toks.append((':-', ':-'))
            i += 2
        elif s.startswith('?-', i):
            toks.append(('?-', '?-'))
            i += 2
        elif s.startswith('!=', i):
            toks.append(('!=', '!='))
            i += 2
        else:
            raise ParseError()
    return toks

# term: ('c', value) | ('v', name) | ('_',)
def parse(toks):
    pos = 0
    n = len(toks)

    def peek(k=0):
        return toks[pos + k][0] if pos + k < n else None

    def take(kind=None):
        nonlocal pos
        if pos >= n or (kind is not None and toks[pos][0] != kind):
            raise ParseError()
        t = toks[pos]
        pos += 1
        return t

    def term():
        t = take()
        if t[0] in ('low', 'int', 'str'):
            return ('c', t[1])
        if t[0] == 'up':
            return ('v', t[1])
        if t[0] == 'anon':
            return ('_',)
        raise ParseError()

    def atom():
        name = take('low')[1]
        args = []
        if peek() == '(':
            take()
            args.append(term())
            while peek() == ',':
                take()
                args.append(term())
            take(')')
        return (name, args)

    def literal():
        k = peek()
        if k == 'not':
            take()
            return ('neg', atom())
        if k == 'low' and peek(1) not in ('=', '!=', '<', '<='):
            return ('pos', atom())
        a = term()
        op = take()[0]
        if op not in ('=', '!=', '<', '<='):
            raise ParseError()
        b = term()
        return ({'=': 'eq', '!=': 'ne', '<': 'lt', '<=': 'le'}[op], a, b)

    facts, rules, queries = [], [], []
    while pos < n:
        if peek() == '?-':
            take()
            cnt = False
            if peek() == 'count':
                take()
                cnt = True
            queries.append(atom() + (cnt,))
            take('.')
            continue
        h = atom()
        if peek() == '.':
            take()
            facts.append(h)
        else:
            take(':-')
            body = [literal()]
            while peek() == ',':
                take()
                body.append(literal())
            take('.')
            rules.append((h, body))
    return facts, rules, queries

def vkey(v):
    if isinstance(v, int):
        return (0, v, b'')
    if isinstance(v, Str):
        return (2, 0, v.s.encode('latin-1'))
    return (1, 0, v.encode('latin-1'))

def fmt(v):
    if isinstance(v, Str):
        return '"' + v.s.replace('\\', '\\\\').replace('"', '\\"') + '"'
    return str(v)

def main():
    data = sys.stdin.buffer.read().decode('latin-1')
    try:
        facts, rules, queries = parse(lex(data))
    except ParseError:
        print('error: parse')
        sys.exit(1)

    # arity
    ar = {}
    allatoms = list(facts) + [h for h, _ in rules] + [q[:2] for q in queries]
    for _, b in rules:
        for l in b:
            if l[0] in ('pos', 'neg'):
                allatoms.append(l[1])
    for name, args in allatoms:
        if ar.setdefault(name, len(args)) != len(args):
            print('error: arity')
            sys.exit(1)

    # undefined
    defined = set(f[0] for f in facts) | set(h[0] for h, _ in rules)
    for _, b in rules:
        for l in b:
            if l[0] in ('pos', 'neg') and l[1][0] not in defined:
                print('error: undefined')
                sys.exit(1)
    for q in queries:
        if q[0] not in defined:
            print('error: undefined')
            sys.exit(1)

    # safety
    unsafe = False
    for name, args in facts:
        if any(t[0] != 'c' for t in args):
            unsafe = True
    for h, body in rules:
        if any(t[0] == '_' for t in h[1]):
            unsafe = True
        posv = set()
        need = set()
        for t in h[1]:
            if t[0] == 'v':
                need.add(t[1])
        for l in body:
            if l[0] == 'pos':
                for t in l[1][1]:
                    if t[0] == 'v':
                        posv.add(t[1])
            elif l[0] == 'neg':
                for t in l[1][1]:
                    if t[0] == 'v':
                        need.add(t[1])
            else:
                for t in l[1:]:
                    if t[0] == '_':
                        unsafe = True
                    elif t[0] == 'v':
                        need.add(t[1])
        if not need <= posv:
            unsafe = True
    if unsafe:
        print('error: unsafe')
        sys.exit(1)

    # stratification
    preds = set(ar)
    edges = {p: set() for p in preds}
    neg = []
    for h, body in rules:
        for l in body:
            if l[0] in ('pos', 'neg'):
                edges[h[0]].add(l[1][0])
                if l[0] == 'neg':
                    neg.append((h[0], l[1][0]))
    reach = {}
    def reachable(src):
        if src in reach:
            return reach[src]
        seen = {src}
        st = [src]
        while st:
            x = st.pop()
            for y in edges[x]:
                if y not in seen:
                    seen.add(y)
                    st.append(y)
        reach[src] = seen
        return seen
    for h, q in neg:
        if h in reachable(q):
            print('error: unstratifiable')
            sys.exit(1)
    strat = {p: 0 for p in preds}
    changed = True
    while changed:
        changed = False
        for h, body in rules:
            for l in body:
                if l[0] in ('pos', 'neg'):
                    need = strat[l[1][0]] + (1 if l[0] == 'neg' else 0)
                    if strat[h[0]] < need:
                        strat[h[0]] = need
                        changed = True

    # evaluation
    store = {p: set() for p in preds}
    lists = {p: [] for p in preds}
    indexes = {}  # (pred, positions) -> dict
    byp = {p: [] for p in preds}  # index keys per pred

    def add(p, t):
        s = store[p]
        if t in s:
            return False
        s.add(t)
        lists[p].append(t)
        for key in byp[p]:
            pos_ = key[1]
            indexes[key].setdefault(tuple(t[j] for j in pos_), []).append(t)
        return True

    def lookup(p, positions, keyvals):
        if not positions:
            return lists[p]
        key = (p, positions)
        d = indexes.get(key)
        if d is None:
            d = {}
            for t in lists[p]:
                d.setdefault(tuple(t[j] for j in positions), []).append(t)
            indexes[key] = d
            byp[p].append(key)
        return d.get(keyvals, ())

    for name, args in facts:
        add(name, tuple(t[1] for t in args))

    # compile rules
    crules = []
    for h, body in rules:
        vid = {}
        def tc(t):
            if t[0] == 'c':
                return (0, t[1])
            if t[0] == 'v':
                return (1, vid.setdefault(t[1], len(vid)))
            return (2, None)
        posl, negl, cmpl = [], [], []
        bound = set()
        for l in body:
            if l[0] == 'pos':
                args = [tc(t) for t in l[1][1]]
                bpos = tuple(j for j, a in enumerate(args)
                             if a[0] == 0 or (a[0] == 1 and a[1] in bound))
                posl.append((l[1][0], args, bpos))
                for a in args:
                    if a[0] == 1:
                        bound.add(a[1])
        for l in body:
            if l[0] == 'neg':
                args = [tc(t) for t in l[1][1]]
                bpos = tuple(j for j, a in enumerate(args) if a[0] != 2)
                negl.append((l[1][0], args, bpos))
            elif l[0] in ('eq', 'ne', 'lt', 'le'):
                cmpl.append((l[0], tc(l[1]), tc(l[2])))
        hd = [tc(t) for t in h[1]]
        crules.append((h[0], hd, posl, negl, cmpl, len(vid)))

    def run_rule(rule, delta_i, delta_list, out):
        hp, hd, posl, negl, cmpl, nv = rule
        env = [None] * nv

        def finish():
            for p, args, bpos in negl:
                kv = tuple(a[1] if a[0] == 0 else env[a[1]] for a in (args[j] for j in bpos))
                if lookup(p, bpos, kv):
                    return
            for eq, a, b in cmpl:
                x = a[1] if a[0] == 0 else env[a[1]]
                y = b[1] if b[0] == 0 else env[b[1]]
                if eq == 'eq' or eq == 'ne':
                    if (x == y and type(x) == type(y)) != (eq == 'eq'):
                        return
                else:
                    kx = vkey(x)
                    ky = vkey(y)
                    if not (kx < ky if eq == 'lt' else kx <= ky):
                        return
            out.append((hp, tuple(a[1] if a[0] == 0 else env[a[1]] for a in hd)))

        def go(i):
            if i == len(posl):
                finish()
                return
            p, args, bpos = posl[i]
            if i == delta_i:
                cands = delta_list
            else:
                kv = tuple(args[j][1] if args[j][0] == 0 else env[args[j][1]] for j in bpos)
                cands = lookup(p, bpos, kv)
            for t in list(cands) if i == delta_i else cands:
                trail = []
                ok = True
                for j, a in enumerate(args):
                    k = a[0]
                    if k == 0:
                        if t[j] != a[1] or type(t[j]) != type(a[1]):
                            ok = False
                            break
                    elif k == 1:
                        cur = env[a[1]]
                        if cur is None:
                            env[a[1]] = t[j]
                            trail.append(a[1])
                        elif cur != t[j] or type(cur) != type(t[j]):
                            ok = False
                            break
                if ok:
                    go(i + 1)
                for v in trail:
                    env[v] = None
        go(0)

    maxs = max(strat.values()) if strat else 0
    for s in range(maxs + 1):
        rs = [r for r in crules if strat[r[0]] == s]
        if not rs:
            continue
        out = []
        for r in rs:
            run_rule(r, -1, None, out)
        while True:
            delta = {}
            for p, t in out:
                if add(p, t):
                    delta.setdefault(p, []).append(t)
            if not delta:
                break
            out = []
            for r in rs:
                for i, (p, _, _) in enumerate(r[2]):
                    if p in delta and strat[p] == s:
                        run_rule(r, i, delta[p], out)

    # queries
    res = []
    for name, args, cnt in queries:
        def ts(t):
            return fmt(t[1]) if t[0] == 'c' else (t[1] if t[0] == 'v' else '_')
        res.append('?- ' + ('count ' if cnt else '') + name + ('(' + ', '.join(ts(t) for t in args) + ')' if args else '') + '.')
        vars_ = []
        for t in args:
            if t[0] == 'v' and t[1] not in vars_:
                vars_.append(t[1])
        tuples = set()
        for f in lists[name]:
            th = {}
            ok = True
            for t, v in zip(args, f):
                if t[0] == 'c':
                    if t[1] != v or type(t[1]) != type(v):
                        ok = False
                        break
                elif t[0] == 'v':
                    if t[1] in th:
                        if th[t[1]] != v or type(th[t[1]]) != type(v):
                            ok = False
                            break
                    else:
                        th[t[1]] = v
            if ok:
                tuples.add(tuple(th[x] for x in vars_))
        if cnt:
            res.append('count = %d' % (len(tuples) if vars_ else (1 if tuples else 0)))
        elif not vars_:
            res.append('yes' if tuples else 'no')
        elif not tuples:
            res.append('no')
        else:
            for tp in sorted(tuples, key=lambda tp: [vkey(v) for v in tp]):
                res.append(', '.join('%s = %s' % (x, fmt(v)) for x, v in zip(vars_, tp)))
    sys.stdout.write(''.join(l + '\n' for l in res))

main()
