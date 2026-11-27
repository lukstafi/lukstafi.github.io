"""Two entangled markers on the line: a Bell test read off a bag of tokens.

Companion to notes/research/observers-and-the-ruliad-physics.md (fourth pass).
Pure Python. Uses the rules of ruliad_multiway_marker.py.

Each lab holds one marker. A lab's setting is how many steps it lets its marker
run before it looks. Its outcome is +1 if the marker is then right of its starting
cell (or on it, facing right) and -1 otherwise. With `rule="facing"` the outcome is
the way the marker faces.

The bag is read three ways:
  string   one hand for the string: tokens of one configuration cancel when the SUM
           of the two hands differs by a half turn
  marker   marker by marker: tokens cancel when one marker's hand differs by a half
           turn and the other marker's hand is the same
  count    no cancelling: every token counts
"""
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import product

from ruliad_multiway_marker import build_rules, mark

WIDTH, A0, B0 = 33, 8, 24


def markers(state):
    return [(x, tok[-2], int(tok[-1])) for x, tok in enumerate(state) if tok[-1].isdigit()]


def step_marker(bag, rules, which):
    """Apply every rule in every way to the `which`-th marker (0 = left) of every token."""
    out = Counter()
    for state, count in bag.items():
        x = markers(state)[which][0]
        for lhs, rhs, mult in rules:
            n = len(lhs)
            for i in range(max(0, x - n + 1), min(x, len(state) - n) + 1):
                if state[i:i + n] == lhs:
                    out[state[:i] + rhs + state[i + n:]] += count * mult
    return out


def singlet():
    """Tokens for (A right, B left) - (A left, B right): the minus sign is a half turn on B's hand."""
    def string(da, ha, db, hb):
        cells = ["_"] * WIDTH
        cells[A0], cells[B0] = mark("_", da, ha), mark("_", db, hb)
        return tuple(cells)
    return Counter({string(">", 0, "<", 0): 1, string("<", 0, ">", 2): 1})


def outcome(x, d, start, rule):
    if rule == "facing":
        return 1 if d == ">" else -1
    return 1 if (x > start or (x == start and d == ">")) else -1


def run(rules, na, nb):
    bag = singlet()
    for _ in range(na):
        bag = step_marker(bag, rules, 0)
    for _ in range(nb):
        bag = step_marker(bag, rules, 1)
    return bag


def read(bag, rule):
    """Joint weights of the outcomes (a, b) under the three readings, and the bookkeeping."""
    by_config = defaultdict(Counter)
    for state, count in bag.items():
        (xa, da, ha), (xb, db, hb) = markers(state)
        by_config[(xa, da, xb, db)][(ha, hb)] += count
    w = {k: Counter() for k in ("string", "marker", "count")}
    stats = Counter()
    for (xa, da, xb, db), hands in by_config.items():
        ab = (outcome(xa, da, A0, rule), outcome(xb, db, B0, rule))
        # one hand for the string: signed counts by the sum of the hands
        tot = [sum(c for (ha, hb), c in hands.items() if (ha + hb) % 4 == t) for t in range(4)]
        re, im = tot[0] - tot[2], tot[1] - tot[3]
        w["string"][ab] += re * re + im * im
        stats["tokens"] += sum(hands.values())
        stats["left, string"] += abs(re) + abs(im)
        # marker by marker: a sign for each hand separately, four real components
        comp = Counter()
        for (ha, hb), c in hands.items():
            sign = (-1 if ha >= 2 else 1) * (-1 if hb >= 2 else 1)
            comp[(ha % 2, hb % 2)] += sign * c
        w["marker"][ab] += sum(v * v for v in comp.values())
        stats["left, marker"] += sum(abs(v) for v in comp.values())
        w["count"][ab] += sum(hands.values())
    return w, stats


def correlation(weights):
    total = sum(weights.values())
    return Fraction(sum(a * b * v for (a, b), v in weights.items()), total)


def marginal(weights, side):
    total = sum(weights.values())
    return Fraction(sum(v for k, v in weights.items() if k[side] == 1), total)


def amplitude_check(rules_pr, na, nb, bag):
    """Compare the string reading with a direct product of one-marker amplitudes."""
    p, r = rules_pr

    def walk(d0, n, start):
        amp = {(start, d0): (1, 0)}
        for _ in range(n):
            new = defaultdict(lambda: (0, 0))
            for (x, d), (re, im) in amp.items():
                keep = (x + 1, ">") if d == ">" else (x - 1, "<")
                turn = (x - 1, "<") if d == ">" else (x + 1, ">")
                new[keep] = (new[keep][0] + p * re, new[keep][1] + p * im)
                new[turn] = (new[turn][0] - r * im, new[turn][1] + r * re)
            amp = dict(new)
        return amp

    def mul(u, v):
        return (u[0] * v[0] - u[1] * v[1], u[0] * v[1] + u[1] * v[0])

    direct = defaultdict(lambda: (0, 0))
    for (da, db, sign) in ((">", "<", 1), ("<", ">", -1)):
        for (ka, va), (kb, vb) in product(walk(da, na, A0).items(), walk(db, nb, B0).items()):
            m = mul(va, vb)
            direct[ka + kb] = (direct[ka + kb][0] + sign * m[0], direct[ka + kb][1] + sign * m[1])
    signed = defaultdict(lambda: (0, 0))
    for state, count in bag.items():
        (xa, da, ha), (xb, db, hb) = markers(state)
        t = (ha + hb) % 4
        re, im = [(1, 0), (0, 1), (-1, 0), (0, -1)][t]
        k = (xa, da, xb, db)
        signed[k] = (signed[k][0] + count * re, signed[k][1] + count * im)
    return {k: v for k, v in direct.items() if v != (0, 0)} == {k: v for k, v in signed.items() if v != (0, 0)}


def experiment(p, r, a_steps, b_steps, rule):
    rules = build_rules(p, r)
    print(f"\n== keep weight {p}, corner weight {r}; lab A waits {a_steps} steps, lab B waits {b_steps}; outcome: {rule} ==")
    E = {k: {} for k in ("string", "marker", "count")}
    marg = defaultdict(dict)
    ok = True
    for na, nb in product(a_steps, b_steps):
        bag = run(rules, na, nb)
        ok &= amplitude_check((p, r), na, nb, bag)
        w, stats = read(bag, rule)
        for k in E:
            E[k][(na, nb)] = correlation(w[k])
            marg[k][(na, nb)] = (marginal(w[k], 0), marginal(w[k], 1))
        print(f"  steps ({na},{nb}): {stats['tokens']:6d} tokens; left after cancelling by string {stats['left, string']:5d}, "
              f"marker by marker {stats['left, marker']:5d};  E_string = {str(E['string'][(na, nb)]):>10s}  "
              f"E_marker = {str(E['marker'][(na, nb)]):>10s}  E_count = {str(E['count'][(na, nb)]):>8s}")
    print(f"  signed counts by the sum of hands equal the product amplitudes: {ok}")
    (a0, a1), (b0, b1) = a_steps, b_steps
    for k in ("string", "marker", "count"):
        S = abs(E[k][(a0, b0)] + E[k][(a0, b1)] - E[k][(a1, b0)] + E[k][(a1, b1)])
        sig_a = all(marg[k][(na, b0)][0] == marg[k][(na, b1)][0] for na in a_steps)
        sig_b = all(marg[k][(a0, nb)][1] == marg[k][(a1, nb)][1] for nb in b_steps)
        print(f"  {k:6s}: S = {S} = {float(S):.4f}   A's odds unmoved by B's setting: {sig_a}; B's by A's: {sig_b}")
    return E


if __name__ == "__main__":
    experiment(1, 1, (0, 1), (0, 4), "side")
    experiment(1, 2, (0, 1), (0, 3), "facing")

    # the order of the two labs' steps does not matter
    rules = build_rules(1, 1)
    bag = run(rules, 1, 4)
    other = singlet()
    for _ in range(4):
        other = step_marker(other, rules, 1)
    other = step_marker(other, rules, 0)
    print(f"\n  steps (1,4), plain rules: same bag whichever lab steps first: {bag == other}")

    # an opposed pair in which neither marker's hand is opposed on its own
    by = defaultdict(Counter)
    for state, count in bag.items():
        (xa, da, ha), (xb, db, hb) = markers(state)
        by[(xa, da, xb, db)][(ha, hb)] += count
    for (xa, da, xb, db), hands in sorted(by.items()):
        pairs = [(h1, h2) for h1, h2 in product(hands, repeat=2)
                 if (sum(h1) - sum(h2)) % 4 == 2 and h1[0] != h2[0] and h1[1] != h2[1]]
        if pairs:
            h1, h2 = pairs[0]
            print(f"  example: A at {xa - A0:+d} facing {da}, B at {xb - B0:+d} facing {db}; hands {h1} against {h2}")
            break
