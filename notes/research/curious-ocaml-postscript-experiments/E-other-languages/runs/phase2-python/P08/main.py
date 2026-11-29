import sys

class ParseError(Exception):
    pass

def lex(data):
    toks = []
    i, n = 0, len(data)
    while i < n:
        c = data[i]
        if c in b' \t\n\r':
            i += 1
        elif c == 0x25:
            while i < n and data[i] != 10:
                i += 1
        elif 97 <= c <= 122 or 65 <= c <= 90:
            j = i + 1
            while j < n and (chr(data[j]).isascii() and (chr(data[j]).isalnum() or data[j] == 95)):
                j += 1
            w = data[i:j].decode()
            if c >= 97:
                toks.append((w,) if w in ('not', 'count') else ('L', w))
            else:
                toks.append(('U', w))
            i = j
        elif c == 95:
            if i + 1 < n and (chr(data[i + 1]).isascii() and (chr(data[i + 1]).isalnum() or data[i + 1] == 95)):
                raise ParseError
            toks.append(('_',))
            i += 1
        elif 48 <= c <= 57:
            j = i
            while j < n and 48 <= data[j] <= 57:
                j += 1
            if j - i > 18:
                raise ParseError
            toks.append(('I', int(data[i:j])))
            i = j
        elif c == 0x22:
            j = i + 1
            buf = bytearray()
            while True:
                if j >= n or data[j] == 10:
                    raise ParseError
                d = data[j]
                if d == 0x22:
                    break
                if d == 0x5c:
                    if j + 1 < n and data[j + 1] in (0x22, 0x5c):
                        buf.append(data[j + 1]); j += 2
                        continue
                    raise ParseError
                buf.append(d); j += 1
            toks.append(('S', bytes(buf)))
            i = j + 1
        elif c == 0x3c:
            if data[i + 1:i + 2] == b'=':
                toks.append(('<=',)); i += 2
            else:
                toks.append(('<',)); i += 1
        elif c in b'(),.=':
            toks.append((chr(c),))
            i += 1
        elif c == 0x3a and data[i + 1:i + 2] == b'-':
            toks.append((':-',)); i += 2
        elif c == 0x3f and data[i + 1:i + 2] == b'-':
            toks.append(('?-',)); i += 2
        elif c == 0x21 and data[i + 1:i + 2] == b'=':
            toks.append(('!=',)); i += 2
        else:
            raise ParseError
    return toks

OPS = {'=': 'eq', '!=': 'ne', '<': 'lt', '<=': 'le'}
CMP = ('eq', 'ne', 'lt', 'le')

# term: ('c', value) | ('v', name) | ('_',)
def parse(toks):
    pos = 0
    n = len(toks)
    def peek(k=0):
        return toks[pos + k][0] if pos + k < n else None
    def take():
        nonlocal pos
        if pos >= n:
            raise ParseError
        t = toks[pos]; pos += 1
        return t
    def expect(k):
        t = take()
        if t[0] != k:
            raise ParseError
        return t
    def term():
        t = take()
        if t[0] == 'L' or t[0] == 'I' or t[0] == 'S':
            return ('c', t[1])
        if t[0] == 'U':
            return ('v', t[1])
        if t[0] == '_':
            return ('_',)
        raise ParseError
    def atom():
        t = expect('L')
        if peek() == '(':
            take()
            args = [term()]
            while peek() == ',':
                take(); args.append(term())
            expect(')')
            return (t[1], tuple(args))
        return (t[1], ())
    facts, rules, queries = [], [], []
    while pos < n:
        k = peek()
        if k == '?-':
            take()
            cnt = False
            if peek() == 'count':
                take(); cnt = True
            a = atom(); expect('.')
            queries.append((a, cnt))
            continue
        a = atom()
        k = peek()
        if k == '.':
            take(); facts.append(a)
        elif k == ':-':
            take()
            body = []
            while True:
                k = peek()
                if k == 'not':
                    take(); body.append(('neg', atom()))
                elif k == 'L' and peek(1) in ('=', '!=', '<', '<='):
                    l = term(); op = take()[0]; r = term()
                    body.append((OPS[op], l, r))
                elif k == 'L':
                    body.append(('pos', atom()))
                else:
                    l = term(); op = take()[0]
                    if op not in OPS:
                        raise ParseError
                    r = term()
                    body.append((OPS[op], l, r))
                if peek() == ',':
                    take(); continue
                expect('.')
                break
            rules.append((a, body))
        else:
            raise ParseError
    return facts, rules, queries

def check(facts, rules, queries):
    ar = {}
    allatoms = list(facts) + [q[0] for q in queries]
    for h, body in rules:
        allatoms.append(h)
        for l in body:
            if l[0] in ('pos', 'neg'):
                allatoms.append(l[1])
    for p, args in allatoms:
        if ar.setdefault(p, len(args)) != len(args):
            return 'arity'
    defined = set(p for p, _ in facts) | set(h[0] for h, _ in rules)
    for h, body in rules:
        for l in body:
            if l[0] in ('pos', 'neg') and l[1][0] not in defined:
                return 'undefined'
    for (p, _), _c in queries:
        if p not in defined:
            return 'undefined'
    unsafe = False
    for p, args in facts:
        if any(t[0] != 'c' for t in args):
            unsafe = True
    for h, body in rules:
        if any(t[0] == '_' for t in h[1]):
            unsafe = True
        posv = set()
        for l in body:
            if l[0] == 'pos':
                posv.update(t[1] for t in l[1][1] if t[0] == 'v')
        need = [t for t in h[1]]
        for l in body:
            if l[0] == 'neg':
                need += l[1][1]
            elif l[0] in CMP:
                if l[1][0] == '_' or l[2][0] == '_':
                    unsafe = True
                need += [l[1], l[2]]
        for t in need:
            if t[0] == 'v' and t[1] not in posv:
                unsafe = True
    if unsafe:
        return 'unsafe'
    edges = {}
    neg = []
    for h, body in rules:
        for l in body:
            if l[0] in ('pos', 'neg'):
                edges.setdefault(h[0], set()).add(l[1][0])
                if l[0] == 'neg':
                    neg.append((h[0], l[1][0]))
    for h, q in neg:
        seen = {q}; st = [q]
        while st:
            x = st.pop()
            for y in edges.get(x, ()):
                if y not in seen:
                    seen.add(y); st.append(y)
        if h in seen:
            return 'unstratifiable'
    return None

def vkey(v):
    if isinstance(v, int):
        return (0, v, b'')
    if isinstance(v, str):
        return (1, 0, v.encode())
    return (2, 0, v)

def fmt(v):
    if isinstance(v, bytes):
        return '"' + v.replace(b'\\', b'\\\\').replace(b'"', b'\\"').decode('latin-1') + '"'
    return str(v)

class Rule:
    pass

def compile_rule(h, body):
    r = Rule()
    vid = {}
    def conv(t):
        if t[0] == 'c':
            return (0, t[1])
        if t[0] == 'v':
            return (1, vid.setdefault(t[1], len(vid)))
        return (2, None)
    r.head = (h[0], [conv(t) for t in h[1]])
    r.pos = []; r.filters = []
    for l in body:
        if l[0] == 'pos':
            r.pos.append((l[1][0], [conv(t) for t in l[1][1]]))
    for l in body:
        if l[0] == 'neg':
            r.filters.append(('neg', l[1][0], [conv(t) for t in l[1][1]]))
        elif l[0] in CMP:
            r.filters.append((l[0], conv(l[1]), conv(l[2])))
    r.nvars = len(vid)
    return r

def main():
    data = sys.stdin.buffer.read()
    try:
        facts, rules, queries = parse(lex(data))
    except ParseError:
        print('error: parse'); sys.exit(1)
    err = check(facts, rules, queries)
    if err:
        print('error: ' + err); sys.exit(1)

    # strata
    preds = set()
    for p, _ in facts: preds.add(p)
    for (p, _), _c in queries: preds.add(p)
    for h, body in rules:
        preds.add(h[0])
        for l in body:
            if l[0] in ('pos', 'neg'): preds.add(l[1][0])
    s = {p: 0 for p in preds}
    changed = True
    while changed:
        changed = False
        for h, body in rules:
            for l in body:
                if l[0] in ('pos', 'neg'):
                    need = s[l[1][0]] + (1 if l[0] == 'neg' else 0)
                    if s[h[0]] < need:
                        s[h[0]] = need; changed = True
    M = {}
    idx = {}
    def add(p, t):
        st = M.setdefault(p, set())
        if t in st:
            return False
        st.add(t)
        for (ip, pp), d in idx.items():
            if ip == p:
                d.setdefault(tuple(t[i] for i in pp), []).append(t)
        return True
    def lookup(p, pp):
        key = (p, pp)
        d = idx.get(key)
        if d is None:
            d = {}
            for t in M.get(p, ()):
                d.setdefault(tuple(t[i] for i in pp), []).append(t)
            idx[key] = d
        return d
    for p, args in facts:
        add(p, tuple(t[1] for t in args))
    crules = [compile_rule(h, b) for h, b in rules]
    byst = {}
    for r in crules:
        byst.setdefault(s[r.head[0]], []).append(r)

    def run(r, dpos, delta, out):
        pos = r.pos
        env = [None] * r.nvars
        def val(t):
            return t[1] if t[0] == 0 else env[t[1]]
        def fin():
            for f in r.filters:
                if f[0] == 'neg':
                    pat = f[2]
                    bpos = tuple(i for i, t in enumerate(pat) if t[0] != 2)
                    if not bpos:
                        if M.get(f[1]):
                            return
                    else:
                        key = tuple(val(pat[i]) for i in bpos)
                        if key in lookup(f[1], bpos):
                            return
                elif f[0] == 'eq':
                    if val(f[1]) != val(f[2]) or type(val(f[1])) != type(val(f[2])):
                        return
                elif f[0] == 'ne':
                    a, b = val(f[1]), val(f[2])
                    if a == b and type(a) == type(b):
                        return
                else:
                    ka, kb = vkey(val(f[1])), vkey(val(f[2]))
                    if not (ka < kb if f[0] == 'lt' else ka <= kb):
                        return
            out.add(tuple(val(t) for t in r.head[1]))
        def go(i):
            if i == len(pos):
                fin(); return
            p, pat = pos[i]
            bpos = tuple(j for j, t in enumerate(pat) if t[0] == 0 or (t[0] == 1 and env[t[1]] is not None))
            if i == dpos:
                cands = delta.get(p, ())
            elif bpos:
                cands = lookup(p, bpos).get(tuple(val(pat[j]) for j in bpos), ())
            else:
                cands = M.get(p, ())
            for t in list(cands):
                newly = []
                ok = True
                for j, pt in enumerate(pat):
                    if pt[0] == 0:
                        if t[j] != pt[1] or type(t[j]) != type(pt[1]):
                            ok = False; break
                    elif pt[0] == 1:
                        cur = env[pt[1]]
                        if cur is None:
                            env[pt[1]] = t[j]; newly.append(pt[1])
                        elif cur != t[j] or type(cur) != type(t[j]):
                            ok = False; break
                if ok:
                    go(i + 1)
                for v in newly:
                    env[v] = None
        go(0)

    for k in sorted(byst):
        rs = byst[k]
        delta = {}
        for r in rs:
            out = set()
            run(r, -1, None, out)
            for t in out:
                if add(r.head[0], t):
                    delta.setdefault(r.head[0], []).append(t)
        while delta:
            new = {}
            for r in rs:
                for i, (p, _) in enumerate(r.pos):
                    if p in delta and s[p] == k:
                        out = set()
                        run(r, i, delta, out)
                        for t in out:
                            if add(r.head[0], t):
                                new.setdefault(r.head[0], []).append(t)
            delta = new

    o = []
    for (p, args), cnt in queries:
        hd = p
        if args:
            hd += '(' + ', '.join(fmt(t[1]) if t[0] == 'c' else (t[1] if t[0] == 'v' else '_') for t in args) + ')'
        o.append('?- ' + ('count ' if cnt else '') + hd + '.')
        names = []
        for t in args:
            if t[0] == 'v' and t[1] not in names:
                names.append(t[1])
        res = set()
        for f in M.get(p, ()):
            b = {}
            ok = True
            for t, v in zip(args, f):
                if t[0] == 'c':
                    if t[1] != v or type(t[1]) != type(v):
                        ok = False; break
                elif t[0] == 'v':
                    if t[1] in b:
                        if b[t[1]] != v or type(b[t[1]]) != type(v):
                            ok = False; break
                    else:
                        b[t[1]] = v
            if ok:
                res.add(tuple(b[x] for x in names))
        if cnt:
            o.append('count = %d' % (len(res) if names else (1 if res else 0)))
        elif not names:
            o.append('yes' if res else 'no')
        elif not res:
            o.append('no')
        else:
            for tup in sorted(res, key=lambda tp: [vkey(v) for v in tp]):
                o.append(', '.join('%s = %s' % (x, fmt(v)) for x, v in zip(names, tup)))
    sys.stdout.buffer.write(''.join(l + '\n' for l in o).encode('latin-1'))

main()
