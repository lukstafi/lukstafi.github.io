import sys
import re

class ParseError(Exception):
    pass


class Str(bytes):
    pass


TOK = re.compile(rb'[ \t\n\r]+|%[^\n]*|([a-z][A-Za-z0-9_]*)|([A-Z][A-Za-z0-9_]*)|(_[A-Za-z0-9_]*)|([0-9]+)|(:-|\?-|!=|<=|[(),.=<])|("(?:[^"\\\n]|\\["\\])*")')


def unesc(raw):
    out = bytearray()
    i = 0
    while i < len(raw):
        if raw[i] == 92:
            i += 1
        out.append(raw[i])
        i += 1
    return bytes(out)


def lex(data):
    toks = []
    pos = 0
    n = len(data)
    while pos < n:
        m = TOK.match(data, pos)
        if not m:
            raise ParseError()
        pos = m.end()
        if m.group(1) is not None:
            w = m.group(1).decode()
            toks.append((w, None) if w in ('not', 'count') else ('lower', w))
        elif m.group(2) is not None:
            toks.append(('upper', m.group(2).decode()))
        elif m.group(3) is not None:
            if m.group(3) != b'_':
                raise ParseError()
            toks.append(('anon', '_'))
        elif m.group(4) is not None:
            if len(m.group(4)) > 18:
                raise ParseError()
            toks.append(('int', int(m.group(4))))
        elif m.group(5) is not None:
            toks.append((m.group(5).decode(), None))
        elif m.group(6) is not None:
            raw = m.group(6)[1:-1]
            toks.append(('str', Str(unesc(raw))))
    return toks


# term: ('c', value) | ('v', name) | ('_', None)
def parse(toks):
    i = 0
    n = len(toks)

    def peek(k=0):
        return toks[i + k][0] if i + k < n else None

    def expect(kind):
        nonlocal i
        if peek() != kind:
            raise ParseError()
        i += 1

    def term():
        nonlocal i
        k = peek()
        if k == 'lower' or k == 'int' or k == 'str':
            v = toks[i][1]
            i += 1
            return ('c', v)
        if k == 'upper':
            v = toks[i][1]
            i += 1
            return ('v', v)
        if k == 'anon':
            i += 1
            return ('_', None)
        raise ParseError()

    def atom():
        nonlocal i
        if peek() != 'lower':
            raise ParseError()
        name = toks[i][1]
        i += 1
        args = []
        if peek() == '(':
            i += 1
            args.append(term())
            while peek() == ',':
                i += 1
                args.append(term())
            expect(')')
        return (name, tuple(args))

    def literal():
        nonlocal i
        k = peek()
        if k == 'not':
            i += 1
            return ('neg', atom())
        if k == 'lower' and peek(1) not in ('=', '!=', '<', '<='):
            return ('pos', atom())
        a = term()
        op = peek()
        if op not in ('=', '!=', '<', '<='):
            raise ParseError()
        i += 1
        b = term()
        return ({'=': 'eq', '!=': 'ne', '<': 'lt', '<=': 'le'}[op], a, b)

    facts, rules, queries = [], [], []
    while i < n:
        if peek() == '?-':
            i += 1
            cnt = False
            if peek() == 'count':
                i += 1
                cnt = True
            a = atom()
            expect('.')
            queries.append((a, cnt))
            continue
        h = atom()
        if peek() == '.':
            i += 1
            facts.append(h)
        elif peek() == ':-':
            i += 1
            body = [literal()]
            while peek() == ',':
                i += 1
                body.append(literal())
            expect('.')
            rules.append((h, body))
        else:
            raise ParseError()
    return facts, rules, queries


def check(facts, rules, queries):
    ar = {}
    allatoms = list(facts) + [q[0] for q in queries]
    for h, body in rules:
        allatoms.append(h)
        for l in body:
            if l[0] in ('pos', 'neg'):
                allatoms.append(l[1])
    for name, args in allatoms:
        if ar.setdefault(name, len(args)) != len(args):
            return 'arity'
    defined = set(n for n, _ in facts) | set(h[0] for h, _ in rules)
    for h, body in rules:
        for l in body:
            if l[0] in ('pos', 'neg') and l[1][0] not in defined:
                return 'undefined'
    for q, _ in queries:
        if q[0] not in defined:
            return 'undefined'
    for name, args in facts:
        if any(t[0] != 'c' for t in args):
            return 'unsafe'
    for h, body in rules:
        if any(t[0] == '_' for t in h[1]):
            return 'unsafe'
        safe = set()
        need = set()
        for t in h[1]:
            if t[0] == 'v':
                need.add(t[1])
        for l in body:
            if l[0] == 'pos':
                for t in l[1][1]:
                    if t[0] == 'v':
                        safe.add(t[1])
            elif l[0] == 'neg':
                for t in l[1][1]:
                    if t[0] == 'v':
                        need.add(t[1])
            else:
                for t in l[1:]:
                    if t[0] == '_':
                        return 'unsafe'
                    if t[0] == 'v':
                        need.add(t[1])
        if not need <= safe:
            return 'unsafe'
    # stratification
    edges = {}
    for h, body in rules:
        for l in body:
            if l[0] in ('pos', 'neg'):
                edges.setdefault(h[0], set()).add((l[1][0], l[0] == 'neg'))
    reach = {}

    def reachable(src):
        if src in reach:
            return reach[src]
        seen = {src}
        st = [src]
        while st:
            x = st.pop()
            for q, _ in edges.get(x, ()):
                if q not in seen:
                    seen.add(q)
                    st.append(q)
        reach[src] = seen
        return seen
    for h in list(edges):
        for q, neg in edges[h]:
            if neg and h in reachable(q):
                return 'unstratifiable'
    return None


class Rel:
    def __init__(self):
        self.s = set()
        self.idx = {}

    def add(self, t):
        if t in self.s:
            return False
        self.s.add(t)
        for pos, d in self.idx.items():
            d.setdefault(tuple(t[p] for p in pos), []).append(t)
        return True

    def lookup(self, pos, key):
        if not pos:
            return self.s
        d = self.idx.get(pos)
        if d is None:
            d = {}
            for t in self.s:
                d.setdefault(tuple(t[p] for p in pos), []).append(t)
            self.idx[pos] = d
        return d.get(key, ())


def vkey(v):
    if isinstance(v, int):
        return (0, v, '')
    if isinstance(v, Str):
        return (2, 0, bytes(v))
    return (1, 0, v)


def fmt(v):
    if isinstance(v, Str):
        return '"' + bytes(v).replace(b'\\', b'\\\\').replace(b'"', b'\\"').decode('latin-1') + '"'
    return str(v)


def solve(facts, rules, queries):
    rels = {}

    def rel(name):
        r = rels.get(name)
        if r is None:
            r = rels[name] = Rel()
        return r
    for name, args in facts:
        rel(name).add(tuple(t[1] for t in args))
    # strata
    preds = set(rels)
    for h, body in rules:
        preds.add(h[0])
        for l in body:
            if l[0] in ('pos', 'neg'):
                preds.add(l[1][0])
    s = {p: 0 for p in preds}
    changed = True
    while changed:
        changed = False
        for h, body in rules:
            for l in body:
                if l[0] in ('pos', 'neg'):
                    need = s[l[1][0]] + (1 if l[0] == 'neg' else 0)
                    if s[h[0]] < need:
                        s[h[0]] = need
                        changed = True
    k = max(s.values(), default=0)
    for lvl in range(k + 1):
        rs = [r for r in rules if s[r[0][0]] == lvl]
        if not rs:
            continue
        delta = None
        first = True
        while True:
            newd = {}
            for h, body in rs:
                pos = [l[1] for l in body if l[0] == 'pos']
                filt = [l for l in body if l[0] != 'pos']
                if first:
                    variants = [None]
                else:
                    variants = [j for j, a in enumerate(pos) if s[a[0]] == lvl and a[0] in delta]
                for v in variants:
                    order = list(range(len(pos)))
                    if v is not None:
                        order.remove(v)
                        order.insert(0, v)
                    derive(h, pos, filt, order, v, delta, rel, newd)
            if not newd:
                break
            delta = {}
            for name, ts in newd.items():
                r = rel(name)
                dr = Rel()
                for t in ts:
                    if r.add(t):
                        dr.add(t)
                if dr.s:
                    delta[name] = dr
            if not delta:
                break
            first = False
    out = []
    for (name, args), cnt in queries:
        out.append('?- ' + ('count ' if cnt else '') + name + ('(' + ', '.join(fmt(t[1]) if t[0] != '_' else '_' for t in args) + ')' if args else '') + '.')
        r = rels.get(name)
        vars_ = []
        for t in args:
            if t[0] == 'v' and t[1] not in vars_:
                vars_.append(t[1])
        res = set()
        for t in (r.s if r else ()):
            th = {}
            ok = True
            for a, v in zip(args, t):
                if a[0] == 'c':
                    if a[1] != v or type(a[1]) is not type(v):
                        ok = False
                        break
                elif a[0] == 'v':
                    if th.setdefault(a[1], v) != v or type(th[a[1]]) is not type(v):
                        ok = False
                        break
            if ok:
                res.add(tuple(th[x] for x in vars_))
        if cnt:
            out.append('count = %d' % (len(res) if vars_ else (1 if res else 0)))
        elif not vars_:
            out.append('yes' if res else 'no')
        elif not res:
            out.append('no')
        else:
            for tup in sorted(res, key=lambda tp: tuple(vkey(x) for x in tp)):
                out.append(', '.join(x + ' = ' + fmt(v) for x, v in zip(vars_, tup)))
    return out


def derive(h, pos, filt, order, dv, delta, rel, newd):
    hname, hargs = h
    full_head = rel(hname)
    results = newd.setdefault(hname, set())

    def getrel(j):
        a = pos[j]
        if j == dv:
            return delta[a[0]]
        return rel(a[0])

    def check_filters(th):
        for l in filt:
            if l[0] == 'neg':
                name, args = l[1]
                r = rel(name)
                ps = []
                key = []
                for p, t in enumerate(args):
                    if t[0] == 'c':
                        ps.append(p)
                        key.append(t[1])
                    elif t[0] == 'v':
                        ps.append(p)
                        key.append(th[t[1]])
                found = False
                for _ in r.lookup(tuple(ps), tuple(key)):
                    found = True
                    break
                if found:
                    return False
            else:
                a = l[1][1] if l[1][0] == 'c' else th[l[1][1]]
                b = l[2][1] if l[2][0] == 'c' else th[l[2][1]]
                if l[0] in ('lt', 'le'):
                    ka, kb = vkey(a), vkey(b)
                    if not (ka < kb if l[0] == 'lt' else ka <= kb):
                        return False
                    continue
                eq = a == b and type(a) is type(b)
                if eq != (l[0] == 'eq'):
                    return False
        return True

    def go(oi, th):
        if oi == len(order):
            if check_filters(th):
                t = tuple(x[1] if x[0] == 'c' else th[x[1]] for x in hargs)
                if t not in full_head.s:
                    results.add(t)
            return
        j = order[oi]
        a = pos[j]
        r = getrel(j)
        ps = []
        key = []
        for p, t in enumerate(a[1]):
            if t[0] == 'c':
                ps.append(p)
                key.append(t[1])
            elif t[0] == 'v' and t[1] in th:
                ps.append(p)
                key.append(th[t[1]])
        for tup in list(r.lookup(tuple(ps), tuple(key))):
            # type check for constants/bound (True==1 not an issue: ints only, no bools)
            ok = True
            new = []
            for p, t in enumerate(a[1]):
                if t[0] == 'c':
                    if type(tup[p]) is not type(t[1]):
                        ok = False
                        break
                elif t[0] == 'v':
                    v = tup[p]
                    if t[1] in th:
                        if type(th[t[1]]) is not type(v):
                            ok = False
                            break
                    else:
                        th[t[1]] = v
                        new.append(t[1])
            if ok:
                go(oi + 1, th)
            for x in new:
                del th[x]
    go(0, {})


def main():
    data = sys.stdin.buffer.read()
    try:
        facts, rules, queries = parse(lex(data))
    except ParseError:
        print('error: parse')
        sys.exit(1)
    e = check(facts, rules, queries)
    if e:
        print('error: ' + e)
        sys.exit(1)
    sys.stdout.buffer.write(''.join(l + '\n' for l in solve(facts, rules, queries)).encode('latin-1'))


sys.setrecursionlimit(10000)
main()
