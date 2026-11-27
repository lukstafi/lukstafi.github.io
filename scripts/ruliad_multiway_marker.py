"""The light-cone marker as a string-rewriting multiway system.

Companion to notes/research/observers-and-the-ruliad-physics.md (third pass).
Pure Python, no dependencies.

A state is a string of cell tokens. A marker token records the way it faces and a
"hand" in Z4 that advances at each corner. Rules rewrite adjacent tokens:

    keep     >h _  ->  _ >h          _ <h  ->  <h _
    corner   _ >h  ->  <h+1 _        <h _  ->  _ >h+1

Special cells: a plate P adds `plate` quarter turns to a marker that enters it,
an absorber X swallows a marker that enters it.
"""
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import product

I_POW = [(1, 0), (0, 1), (-1, 0), (0, -1)]          # i^h as (re, im)


def tokens():
    cells = ["_", "P"]
    marks = [f"{c if c != '_' else ''}{d}{h}" for c in cells for d in "><" for h in range(4)]
    return cells, marks


def mark(cell, d, h):
    return f"{cell if cell != '_' else ''}{d}{h % 4}"


def build_rules(p=1, r=1, plate=0, completion=False):
    """Rules as (lhs tuple, rhs tuple, multiplicity)."""
    rules = []
    cells = ["_", "P"]
    for a, b, h in product(cells, cells, range(4)):
        s = plate if b == "P" else 0
        rules.append(((mark(a, ">", h), b), (a, mark(b, ">", h + s)), p))            # keep right
        rules.append(((b, mark(a, ">", h)), (mark(b, "<", h + 1 + s), a), r))        # corner, then left
        rules.append(((b, mark(a, "<", h)), (mark(b, "<", h + s), a), p))            # keep left
        rules.append(((mark(a, "<", h), b), (a, mark(b, ">", h + 1 + s)), r))        # corner, then right
    for a, h in product(cells, range(4)):                                            # absorber
        for d, mult in ((">", p), ("<", r)):
            rules.append(((mark(a, d, h), "X"), (a, "*"), mult))
        for d, mult in ((">", r), ("<", p)):
            rules.append((("X", mark(a, d, h)), ("*", a), mult))
    if completion:
        # Knuth-Bendix style: identify the two successors of every one-step branch pair
        for h in range(4):
            for lhs, rhs in (
                (("_", "_", mark("_", ">", h)), (mark("_", "<", h + 1), "_", "_")),
                ((mark("_", "<", h), "_", "_"), ("_", "_", mark("_", ">", h + 1))),
            ):
                rules.append((lhs, rhs, 1))
                rules.append((rhs, lhs, 1))
    return rules


def successors(state, rules):
    out = Counter()
    for lhs, rhs, mult in rules:
        n = len(lhs)
        for i in range(len(state) - n + 1):
            if state[i:i + n] == lhs:
                out[state[:i] + rhs + state[i + n:]] += mult
    return out


def evolve(start, rules, steps, cancel=False):
    """Multiway evolution by levels. Returns the levels (state -> path count),
    the parents of each level, and the weight absorbed at each level.
    With cancel=True, tokens of one state with opposite hands annihilate after every step."""
    level, levels, parents, absorbed = Counter({start: 1}), [], [], []
    events = 0
    for _ in range(steps):
        nxt, par = Counter(), defaultdict(set)
        for state, count in level.items():
            for succ, mult in successors(state, rules).items():
                nxt[succ] += count * mult
                par[succ].add(state)
        gone = sum(c for s, c in nxt.items() if "*" in s)
        absorbed.append(gone)
        nxt = Counter({s: c for s, c in nxt.items() if "*" not in s})
        if cancel:
            for s in list(nxt):
                o = opposite(s)
                if o in nxt and nxt[s] and nxt[o]:
                    k = min(nxt[s], nxt[o])
                    nxt[s] -= k
                    nxt[o] -= k
                    events += k
            nxt = Counter({s: c for s, c in nxt.items() if c})
        levels.append(nxt)
        parents.append(par)
        level = nxt
    return levels, parents, absorbed, events


def locate(state):
    for x, tok in enumerate(state):
        if tok[-1].isdigit():
            return x, tok[-2], int(tok[-1])
    return None


def opposite(state):
    x, d, h = locate(state)
    tok = state[x]
    return state[:x] + (tok[:-1] + str((h + 2) % 4),) + state[x + 1:]


def detector(level):
    """(cell, facing) -> [unsigned count, (re, im) of the signed count]."""
    out = defaultdict(lambda: [0, (0, 0)])
    for state, count in level.items():
        x, d, h = locate(state)
        e = out[(x, d)]
        e[0] += count
        e[1] = (e[1][0] + count * I_POW[h][0], e[1][1] + count * I_POW[h][1])
    return out


def unitary(n, steps, p, r, start_x):
    """Direct sum over the same paths with weights p (keep) and i r (corner), unnormalised."""
    amp = {(start_x, ">"): (1, 0)}
    for _ in range(steps):
        new = defaultdict(lambda: (0, 0))
        for (x, d), (re, im) in amp.items():
            keep = (x + 1, ">") if d == ">" else (x - 1, "<")
            turn = (x - 1, "<") if d == ">" else (x + 1, ">")
            new[keep] = (new[keep][0] + p * re, new[keep][1] + p * im)
            new[turn] = (new[turn][0] - r * im, new[turn][1] + r * re)
        amp = dict(new)
    return amp


def line(n, x0, special=None):
    cells = ["_"] * n
    for x, c in (special or {}).items():
        cells[x] = c
    cells[x0] = mark(cells[x0], ">", 0)
    return tuple(cells)


if __name__ == "__main__":
    W, X0 = 25, 12

    print("== A. Plain multiway counts ==")
    rules = build_rules()
    levels, parents, _, _ = evolve(line(W, X0), rules, 8)
    for n in (2, 4, 8):
        det = detector(levels[n - 1])
        print(f"  step {n}: {len(levels[n-1])} states, {sum(levels[n-1].values())} histories; "
              f"counts by cell {sorted((x - X0, d, c[0]) for (x, d), c in det.items())}"[:230])

    print("\n== B. Signed counts against the direct sum with a factor i at each corner ==")
    for p, r in ((1, 1), (4, 3)):
        lv, _, _, _ = evolve(line(W, X0), build_rules(p, r), 8)
        ok = all(dict((k, v[1]) for k, v in detector(lv[n - 1]).items()) == unitary(W, n, p, r, X0) for n in range(1, 9))
        norm = sum(a * a + b * b for a, b in unitary(W, 8, p, r, X0).values())
        print(f"  weights keep {p}, corner {r}: signed counts equal amplitudes at every step: {ok}; "
              f"sum of squares at step 8 = {norm} = {p*p + r*r}^8: {norm == (p*p + r*r)**8}")
    dark = []
    for n in range(1, 9):
        for (x, d), (count, (re, im)) in sorted(detector(levels[n - 1]).items()):
            if count and re == 0 and im == 0:
                dark.append((n, x - X0, d, count))
    print(f"  cells reached by histories whose signed count is zero (step, cell, facing, histories): {dark[:6]}")

    print("\n== C. Branchial graph of one step ==")
    last, par = levels[7], parents[7]
    adj = defaultdict(set)
    kids = defaultdict(set)
    for s, ps in par.items():
        for q in ps:
            kids[q].add(s)
    for q, ks in kids.items():
        for a in ks:
            for b in ks:
                if a != b:
                    adj[a].add(b)
    seen, comps = set(), []
    for s in last:
        if s in seen:
            continue
        comp, stack = [], [s]
        while stack:
            u = stack.pop()
            if u in seen:
                continue
            seen.add(u)
            comp.append(u)
            stack.extend(adj[u] - seen)
        comps.append(comp)
    full = [c for c in comps if len(c) == 4 and all(len(adj[u]) == 2 for u in c)]
    print(f"  step 8: {len(last)} states in {len(comps)} components; {len(full)} are 4-cycles")
    c = full[len(full) // 2]
    order = [c[0]]
    while len(order) < 4:
        order.append(next(v for v in adj[order[-1]] if v not in order))
    print("  one cycle, in order (cell, facing, hand):", [(locate(s)[0] - X0,) + locate(s)[1:] for s in order])
    anti = all(locate(order[i])[:2] == locate(order[i + 2])[:2] and (locate(order[i])[2] + 2) % 4 == locate(order[i + 2])[2]
               for i in range(2))
    print(f"  opposite corners of the cycle are one cell and facing with opposite hands: {anti}")

    print("\n== D. An interferometer: phase plate and blocked arm ==")
    N, DET, ARM = 3, (X0 - 1, "<"), X0 + 1
    print(f"  detector: cell -1 facing left after {N} steps (dark in B). Plate or absorber at cell +1, on one of its two histories.")
    print("    setting      histories at detector   signed count    intensity/2^N    absorbed histories")
    for label, special, plate in (("open", None, 0), ("plate +1", {ARM: "P"}, 1), ("plate +2", {ARM: "P"}, 2),
                                  ("plate +3", {ARM: "P"}, 3), ("blocked", {ARM: "X"}, 0)):
        lv, _, ab, _ = evolve(line(W, X0, special), build_rules(plate=plate), N)
        count, (re, im) = detector(lv[N - 1])[DET]
        absorbed = sum(a * 2 ** (N - 1 - t) for t, a in enumerate(ab))     # in units of final histories
        print(f"    {label:10s}        {count:3d}               {re:+d}{im:+d}i          {Fraction(re*re + im*im, 2**N)!s:6s}            {absorbed}")
    lv, _, _, _ = evolve(line(W, X0), build_rules(completion=True), N)
    det = detector(lv[N - 1])
    zero = [k for k, v in det.items() if v[0] == 0]
    print(f"  with completion rules added: {sum(lv[N-1].values())} histories, detector count {det[DET][0]}, "
          f"reached cells with zero count: {len(zero)}")
    for plate in (0, 2):
        lv, _, _, _ = evolve(line(W, X0, {ARM: "P"}), build_rules(plate=plate, completion=False), N)
        print(f"  unsigned counts by cell, plate +{plate}: {sorted((x - X0, d, v[0]) for (x, d), v in detector(lv[N-1]).items())}")

    print("\n== E. Cancellation as a production: opposite hands annihilate ==")
    print("    step   histories   tokens left   annihilated so far   net = signed count   same-hand pairs*2 + tokens = sum of squares")
    for p, r in ((1, 1), (4, 3)):
        lv, _, _, _ = evolve(line(61, 30), build_rules(p, r), 14)
        events = 0
        for n in (2, 4, 8, 14):
            cv, _, _, ev = evolve(line(61, 30), build_rules(p, r), n, cancel=True)
            net_ok = all(detector(cv[n - 1])[k][1] == detector(lv[n - 1])[k][1] for k in detector(lv[n - 1]))
            left = sum(cv[n - 1].values())
            pairs2 = sum(c * (c - 1) for c in cv[n - 1].values())
            print(f"    {n:3d}   {(p + r)**n:12d}   {left:10d}   {ev:14d}            {net_ok}          {pairs2 + left == (p*p + r*r)**n}")
    cv, _, ab, _ = evolve(line(W, X0, {ARM: "X"}), build_rules(), N, cancel=True)
    op, _, _, _ = evolve(line(W, X0), build_rules(), N, cancel=True)
    print(f"  tokens at the dark detector: arm open {detector(op[N-1])[DET][0]}, arm blocked {detector(cv[N-1])[DET][0]}")
