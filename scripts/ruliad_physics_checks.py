"""Numerical checks for notes/research/observers-and-the-ruliad-physics.md.

Needs numpy only. Sections:
  1. four qubit rays against the four-point inequality (tensor paper, Eq. 4.5)
  2. graph metrics against the same inequality
  3. a shared bit on a triangle: bulk price, broadcast trees, block coding
  4. a marker on a 1+1 light-cone lattice, histories counted
  5. the same marker with a phase at each corner
  6. the twin experiment as a two-arm interferometer
"""
import itertools
import math

import numpy as np

# ----------------------------------------------------------------- 1
print("== 1. Four equatorial qubit rays ==")
kets = [np.array([1, 1j ** k]) / math.sqrt(2) for k in range(4)]


def fubini_study(a, b):
    return math.acos(min(1.0, abs(np.vdot(a, b))))


def chord(a, b):
    pa, pb = np.outer(a, a.conj()), np.outer(b, b.conj())
    return np.linalg.norm(pa - pb) / math.sqrt(2)


for name, d in (("Fubini-Study", fubini_study), ("chord", chord)):
    diag = d(kets[0], kets[2]) ** 2 + d(kets[1], kets[3]) ** 2
    sides = sum(d(kets[i], kets[(i + 1) % 4]) ** 2 for i in range(4))
    print(f"  {name:13s} diagonals^2 = {diag:.4f}  sides^2 = {sides:.4f}")

# ----------------------------------------------------------------- 2
print("\n== 2. Graph metrics against diagonals^2 <= sides^2 ==")


def worst_violation(dist, pts):
    worst = 0.0
    for a, b, c, d in itertools.permutations(pts, 4):
        lhs = dist(a, c) ** 2 + dist(b, d) ** 2
        rhs = dist(a, b) ** 2 + dist(b, c) ** 2 + dist(c, d) ** 2 + dist(d, a) ** 2
        worst = max(worst, lhs - rhs)
    return worst


for n in range(3, 10):
    v = worst_violation(lambda i, j: min((i - j) % n, (j - i) % n), range(n))
    print(f"  cycle C{n}: largest excess {v:.0f}")
grid = [(x, y) for x in range(3) for y in range(3)]
print(f"  3x3 grid, taxicab:   {worst_violation(lambda p, q: abs(p[0]-q[0]) + abs(p[1]-q[1]), grid):.0f}")
print(f"  3x3 grid, king moves: {worst_violation(lambda p, q: max(abs(p[0]-q[0]), abs(p[1]-q[1])), grid):.0f}")
print(f"  3x3 grid, Euclidean: {worst_violation(lambda p, q: math.hypot(p[0]-q[0], p[1]-q[1]), grid):.1e}")
print(f"  star with three leaves: {worst_violation(lambda i, j: 0 if i == j else (1 if 0 in (i, j) else 2), range(4)):.0f}")

# ----------------------------------------------------------------- 3
print("\n== 3. One common bit on an equilateral triangle of side 1 ==")
P, steiner = 3.0, math.sqrt(3)
print(f"  bulk price {P/2}, Steiner tree {steiner:.4f}, two sides 2.0")


def behrend(d, m):
    """(ln N, ln |B|) for digits < d in base 2d-1, m digits, largest sphere by pigeonhole."""
    return m * math.log(2 * d - 1), m * math.log(d) - math.log(m * (d - 1) ** 2 + 1)


rows = []
for m in range(2, 40):
    for d in list(range(2, 60)) + [2 ** e for e in range(6, 60)]:
        ln_n3, ln_b = behrend(d, m)             # B inside [N], N = n/3
        ln_n = ln_n3 + math.log(3)
        rows.append((ln_n / math.log(2), (ln_n3 + ln_b) / ln_n, (ln_b - 2 * ln_n3 - 3 * math.log(3)) / math.log(10)))
bits, rate, kept = min(r for r in rows if r[1] > P / steiner)
print(f"  block coding first beats the tree at {bits:.0f}-bit wires: price {P/rate:.4f} per common bit,")
print(f"    keeping a fraction 10^{kept:.0f} of the runs")
for cap in (16, 64, 256, 1024):
    bits, rate, kept = max((r for r in rows if r[0] <= cap), key=lambda r: r[1])
    print(f"  wires up to {cap:4d} bits: price {P/rate:.4f}, kept fraction 10^{kept:.0f}")

# ----------------------------------------------------------------- 4
print("\n== 4. Light-cone marker, histories counted: weight q per corner ==")
N, q, Rmax = 2000, 0.01, 140
W = np.zeros((2 * N + 1, 2, Rmax + 1))          # position, direction (1 = right), corners
W[N, 1, 0] = 1.0
for t in range(1, N + 1):
    new = np.zeros_like(W)
    new[1:, 1, :] += (1 - q) * W[:-1, 1, :]
    new[:-1, 0, :] += (1 - q) * W[1:, 0, :]
    new[:-1, 0, 1:] += q * W[1:, 1, :-1]
    new[1:, 1, 1:] += q * W[:-1, 0, :-1]
    W = new
    if t in (10, 50, 100, 200):
        pr = W.sum(axis=(0, 2))
        print(f"  t={t:4d}: mean velocity {pr[1] - pr[0]:.5f}, (1-2q)^t = {(1 - 2*q)**t:.5f}")
print(f"  mean displacement after {N} steps: {np.dot(np.arange(-N, N + 1), W.sum(axis=(1, 2))):.1f} cells")
print("    v     -ln P/(qN)  1-sqrt(1-v^2)   E[corners | v]/(qN)  sqrt(1-v^2)")
for v in (0.0, 0.2, 0.4, 0.6, 0.8, 0.9):
    i = N + 2 * int(round(v * N / 2))
    px = W[i].sum()
    corners = (W[i].sum(axis=0) * np.arange(Rmax + 1)).sum() / px
    print(f"   {v:.1f}    {-math.log(px)/(q*N):.4f}      {1 - math.sqrt(1 - v*v):.4f}          {corners/(q*N):.4f}           {math.sqrt(1 - v*v):.4f}")
# cost of sustaining velocity v by biasing the reversal rates (relative entropy per unit time, rate a = 1)
for v in (0.2, 0.6, 0.9):
    f, rho = (1 + v) / 2, math.sqrt((1 - v) / (1 + v))
    kl = f * (rho * math.log(rho) - rho + 1) + (1 - f) * (-math.log(rho) / rho - 1 / rho + 1)
    print(f"  driven marker at v={v}: relative entropy rate {kl:.4f}, 1 - sqrt(1-v^2) = {1 - math.sqrt(1 - v*v):.4f}")

# ----------------------------------------------------------------- 5
print("\n== 5. Same marker, weight i sin(theta) per corner ==")


def walk(psi, th, steps):
    """psi[x, 0] moves left, psi[x, 1] moves right; periodic lattice."""
    c, s = math.cos(th), 1j * math.sin(th)
    for _ in range(steps):
        r = c * psi[:, 1] + s * psi[:, 0]
        l = c * psi[:, 0] + s * psi[:, 1]
        psi = np.stack([np.roll(l, -1), np.roll(r, 1)], axis=1)
    return psi


def omega(k, th):
    return math.acos(math.cos(th) * math.cos(k))


def vgroup(k, th):
    return math.cos(th) * math.sin(k) / math.sin(omega(k, th)) if k else 0.0


def packet(L, k0, sigma, th, x0):
    """Gaussian packet of positive-frequency states around phase gradient k0."""
    ks = 2 * np.pi * np.fft.fftfreq(L)
    amp = np.exp(-((ks - k0 + np.pi) % (2 * np.pi) - np.pi) ** 2 * sigma ** 2) * np.exp(-1j * ks * x0)
    c, s = math.cos(th), 1j * math.sin(th)
    spin = np.zeros((L, 2), dtype=complex)
    for j, k in enumerate(ks):
        U = np.array([[np.exp(1j*k) * c, np.exp(1j*k) * s], [np.exp(-1j*k) * s, np.exp(-1j*k) * c]])
        w, vecs = np.linalg.eig(U)
        spin[j] = vecs[:, np.argmin(np.abs(w - np.exp(-1j * omega(k, th))))]
    psi = np.fft.ifft(amp[:, None] * spin, axis=0)
    return psi / np.linalg.norm(psi)


th, L, sigma, T = 0.1, 8192, 60.0, 2000
c2 = th * math.cos(th) / math.sin(th)
x = np.arange(L)
print(f"  theta = {th}: low-speed c^2 = {c2:.5f}, fastest packet {math.cos(th):.5f}")
print("    k     group v   measured v   phase lag/step   theta*sqrt(1-v^2/c^2)")
runs = {}
for k0 in (0.0, 0.02, 0.05, 0.1, 0.2, 0.4, 0.8):
    psi0 = packet(L, k0, sigma, th, L // 2)
    psi = walk(psi0, th, T)
    runs[k0] = (psi0, psi)
    vmeas = (np.dot(x, (np.abs(psi)**2).sum(axis=1)) - np.dot(x, (np.abs(psi0)**2).sum(axis=1))) / T
    v = vgroup(k0, th)
    print(f"   {k0:4.2f}   {v:.5f}    {vmeas:8.5f}      {omega(k0, th) - k0*v:.6f}        {th*math.sqrt(1 - v*v/c2):.6f}")

# ----------------------------------------------------------------- 6
print("\n== 6. Twins as two arms: phase of the traveller against the one at rest ==")
home = np.vdot(*runs[0.0])
print("    k      v      measured   T(theta-(omega-kv))   T*theta*(1-sqrt(1-v^2/c^2))")
for k0 in (0.02, 0.05, 0.1, 0.2, 0.4, 0.8):
    v = vgroup(k0, th)
    psi0, psi = runs[k0]
    shift = int(round(v * T))                   # out and back with ideal mirrors = translate back by vT
    arm = np.vdot(psi0, np.roll(psi, -shift, axis=0)) * np.exp(1j * k0 * (v * T - shift))
    pred = T * (th - (omega(k0, th) - k0 * v))
    meas = np.angle(arm / home * np.exp(-1j * pred)) + pred
    print(f"   {k0:4.2f}  {v:.4f}   {meas:9.4f}      {pred:9.4f}             {T*th*(1 - math.sqrt(1 - v*v/c2)):9.4f}")
print(f"  (the arm at rest also picks up {np.angle(home * np.exp(1j*th*T)):.3f} rad from spreading)")
