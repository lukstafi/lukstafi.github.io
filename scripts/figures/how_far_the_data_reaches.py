"""Figures for notes/how-far-the-data-reaches.md.

Run from the repository root:

    uv run --with matplotlib --with numpy python scripts/figures/how_far_the_data_reaches.py

Seven figures:

1. data-reaches-two-maps.svg. The decimation map t' = t^2 of the Ising chain as a
   staircase, and the third and fourth cumulants of a skewed distribution under
   the add-and-rescale step, with densities in an inset.
2. data-reaches-learnability.svg. Learnability of each eigenmode of a kernel at
   three sample sizes, measured on one draw of the sample, against
   lambda_i / (lambda_i + kappa). Left: Gaussian features with a power-law
   spectrum. Right: the tangent kernel of a ReLU network on MNIST images.
3. data-reaches-sample-peak.svg. Test error against the number of samples for a
   kernel with equal eigenvalues, with and without a ridge: formula and simulation.
4. data-reaches-three-cutoffs.svg. One Gram spectrum with the three cutoffs 1/t,
   kappa and 2/eta, and the population spectrum beside it.
5. data-reaches-edge-of-stability.svg. Full-batch gradient descent on a small tanh
   network at three step sizes: sharpness against 2/eta, and the loss.
6. data-reaches-depth.svg. The correlation map of a random tanh network below, at
   and above criticality, and the fourth moment of a deep linear network's
   output against depth over width.
7. data-reaches-learned-spectrum.svg. A quadratic student fitted to a quadratic
   teacher with weight decay on its weights (a trace penalty on the matrix the
   weights build) and with weight decay on that matrix itself: the eigenvalues
   each one learns, and the test error of each against the number of samples.

The right panel of figure 2 needs the MNIST training images (9.9 MB), which are
not in the repository. The script reads the file named by the environment
variable MNIST_IMAGES, or a copy in the system's temporary directory, and
otherwise fetches

    https://ossci-datasets.s3.amazonaws.com/mnist/train-images-idx3-ubyte.gz

and checks its SHA-256. If that fails the panel is left out and the script says so.

The script also prints the numbers the essay and its mathematics page quote.
Pass figure numbers to draw only some of them, for example `... .py 1 6`.
"""

import gzip
import hashlib
import math
import os
import pathlib
import sys
import tempfile
import urllib.request

import matplotlib

matplotlib.use("svg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "notes/images"

BG = "#fffff8"
INK = "#2b2b2b"
MUTED = "#6b6b6b"
GRID = "#e4e4dc"
TEAL = "#258983"
ORANGE = "#c97537"
MAUVE = "#8d5a97"
THREE = (TEAL, ORANGE, MAUVE)

plt.rcParams.update({
    "figure.facecolor": BG,
    "savefig.facecolor": BG,
    "axes.facecolor": BG,
    "text.color": INK,
    "axes.labelcolor": INK,
    "axes.edgecolor": MUTED,
    "xtick.color": MUTED,
    "ytick.color": MUTED,
    "font.size": 10,
    "svg.fonttype": "none",
})


def tidy(ax):
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.tick_params(length=3)


def cobweb(ax, f, x0, steps, color):
    """Staircase of the map f from x0: up to the curve, across to the diagonal."""
    xs, ys = [x0], [x0]
    x = x0
    for _ in range(steps):
        y = f(x)
        xs += [x, y]
        ys += [y, y]
        x = y
    ax.plot(xs, ys, color=color, lw=1.1)
    ax.plot([x0], [x0], "o", ms=3.5, color=color)


def solve_kappa(lam, n, delta):
    """The positive root of  n = sum_i lam_i / (lam_i + kappa) + delta / kappa."""
    lo, hi = 1e-300, lam.sum() + delta + 1.0
    for _ in range(600):
        mid = math.sqrt(lo * hi)
        if (lam / (lam + mid)).sum() + delta / mid - n > 0:
            lo = mid
        else:
            hi = mid
    return math.sqrt(lo * hi)


# --- Figure 1: two maps ------------------------------------------------------


def gamma_density(x, n):
    """Density of (G - n) / sqrt(n) for G ~ Gamma(n, 1): the centered exponential after log2(n) steps."""
    g = n + x * math.sqrt(n)
    out = np.zeros_like(x)
    ok = g > 0
    out[ok] = np.exp((n - 1) * np.log(g[ok]) - g[ok] - math.lgamma(n)) * math.sqrt(n)
    return out


def figure_two_maps():
    fig, (a, b) = plt.subplots(1, 2, figsize=(7.4, 3.3), constrained_layout=True)

    tidy(a)
    t = np.linspace(0, 1, 200)
    a.plot(t, t, color=MUTED, lw=0.8, ls=(0, (2, 3)))
    a.plot(t, t**2, color=TEAL, lw=2)
    cobweb(a, lambda x: x * x, 0.9, 7, ORANGE)
    a.plot([0], [0], "o", ms=6, color=INK, clip_on=False, zorder=5)
    a.plot([1], [1], "o", ms=6, mfc=BG, mec=INK, clip_on=False, zorder=5)
    a.text(0.45, 0.025, "t = 0: independent spins, stable", fontsize=8.5, color=MUTED, va="bottom")
    a.text(0.72, 0.955, "t = 1: locked spins, unstable", fontsize=8.5, color=MUTED, ha="right", va="center")
    a.text(0.7, 0.36, "t′ = t²", color=TEAL, fontsize=10)
    a.set_xlim(0, 1)
    a.set_ylim(0, 1)
    a.set_aspect("equal")
    a.set_xlabel("t = tanh J before the step")
    a.set_ylabel("after the step")
    print("chain from t = 0.9:", [round(0.9 ** (2**k), 4) for k in range(7)])

    # Cumulants of the centered exponential after k steps: sample the exact law of the sum.
    tidy(b)
    rng = np.random.default_rng(0)
    ks = np.arange(0, 8)
    k3, k4 = [], []
    for k in ks:
        n = 2**k
        x = (rng.gamma(n, 1.0, 4_000_000) - n) / math.sqrt(n)
        m2, m3, m4 = (np.mean(x**j) for j in (2, 3, 4))
        k3.append(m3)
        k4.append(m4 - 3 * m2**2)
    b.plot(ks, 2 * 2.0 ** (-ks / 2), color=TEAL, lw=1.6)
    b.plot(ks, 6 * 2.0 ** (-ks), color=ORANGE, lw=1.6)
    b.plot(ks, k3, "o", ms=4.5, color=TEAL)
    b.plot(ks, k4, "s", ms=4.5, color=ORANGE)
    b.text(3.3, 1.5, "third cumulant: ÷ √2 per step", color=TEAL, fontsize=8.5)
    b.text(0.5, 6.4, "fourth cumulant: ÷ 2 per step", color=ORANGE, fontsize=8.5)
    b.set_yscale("log")
    b.set_ylim(0.03, 9)
    b.set_xlabel("steps of add and rescale")
    b.set_ylabel("cumulant")
    print("cumulants measured (k3, k4) at steps 0..7:", np.round(k3, 3), np.round(k4, 3))
    print("            predicted:", np.round(2 * 2.0 ** (-ks / 2), 3), np.round(6 * 2.0 ** (-ks), 3))

    ins = b.inset_axes([0.09, 0.05, 0.4, 0.36])
    x = np.linspace(-3.2, 4.2, 400)
    ins.plot(x, np.exp(-x * x / 2) / math.sqrt(2 * math.pi), color=MUTED, lw=0.9, ls=(0, (2, 2)))
    for k, c in zip((0, 2, 6), THREE):
        ins.plot(x, gamma_density(x, 2**k), color=c, lw=1.2)
    ins.set_xticks([])
    ins.set_yticks([])
    ins.set_ylim(0, 1.02)
    for s in ins.spines.values():
        s.set_color(GRID)
    ins.set_title("density after 0, 2, 6 steps", fontsize=8, color=MUTED, pad=2)

    fig.savefig(OUT / "data-reaches-two-maps.svg")
    plt.close(fig)


# --- Figure 2: learnability ---------------------------------------------------

MNIST_URL = "https://ossci-datasets.s3.amazonaws.com/mnist/train-images-idx3-ubyte.gz"
MNIST_SHA = "440fcabf73cc546fa21475e81ea370265605f56be210a4024d2ca8f203523609"


def mnist_images(count, seed=0):
    """`count` MNIST training images, each scaled to unit norm, or None if they cannot be had."""
    path = os.environ.get("MNIST_IMAGES")
    path = pathlib.Path(path) if path else pathlib.Path(tempfile.gettempdir()) / "mnist-train-images-idx3-ubyte.gz"
    try:
        if not path.exists():
            print("fetching", MNIST_URL)
            urllib.request.urlretrieve(MNIST_URL, path)
        buf = path.read_bytes()
        if hashlib.sha256(buf).hexdigest() != MNIST_SHA:
            raise ValueError("checksum of the MNIST file does not match")
        buf = gzip.decompress(buf)
    except Exception as e:  # no network, a bad file: draw the figure without the panel
        print("MNIST images not available:", e)
        return None
    magic, num, rows, cols = np.frombuffer(buf[:16], dtype=">i4")
    assert magic == 2051 and rows == 28 and cols == 28
    x = np.frombuffer(buf, dtype=np.uint8, offset=16).reshape(num, 784).astype(np.float64)
    x = x[np.random.default_rng(seed).choice(num, size=count, replace=False)]
    return x / np.linalg.norm(x, axis=1, keepdims=True)


def relu_ntk(x, depth):
    """Infinite-width tangent kernel of a fully connected ReLU network, `depth` hidden layers.

    Jacot, Gabriel and Hongler's recursion (their Theorem 1), Theta <- Theta * Sigma' + Sigma,
    with weight variance 2 over the width and no biases. For unit-norm inputs the two Gaussian
    expectations are the arc-cosine functions k1 and k0 below, checked by `check_arccos`.
    """
    sigma = np.clip(x @ x.T, -1.0, 1.0)
    theta = sigma.copy()
    for _ in range(depth):
        ang = np.arccos(np.clip(sigma, -1.0, 1.0))
        k0 = (np.pi - ang) / np.pi
        k1 = (np.sqrt(np.clip(1 - sigma**2, 0, None)) + sigma * (np.pi - ang)) / np.pi
        theta = k1 + theta * k0
        sigma = k1
    return theta / (depth + 1)  # unit diagonal


def check_arccos():
    """2 E[relu(u) relu(v)] and 2 E[step(u) step(v)] for unit Gaussians of correlation rho."""
    rng = np.random.default_rng(1)
    z = rng.standard_normal((2, 2_000_000))
    worst = 0.0
    for rho in (-0.6, 0.0, 0.3, 0.9):
        u, v = z[0], rho * z[0] + math.sqrt(1 - rho * rho) * z[1]
        ang = math.acos(rho)
        k1 = (math.sqrt(1 - rho * rho) + rho * (math.pi - ang)) / math.pi
        k0 = (math.pi - ang) / math.pi
        e1 = 2 * np.mean(np.maximum(u, 0) * np.maximum(v, 0))
        e0 = 2 * np.mean((u > 0) & (v > 0))
        worst = max(worst, abs(e1 - k1), abs(e0 - k0))
    print(f"arc-cosine formulas against sampling, largest gap: {worst:.4f}")


def learnability_panel(ax, lam, features, ns, label_x, upto=None):
    """Points: measured learnability on one draw. Curves: lam / (lam + kappa)."""
    tidy(ax)
    idx = np.arange(1, len(lam) + 1)
    upto = upto or len(lam)                              # modes drawn
    show = np.unique(np.round(np.logspace(0, math.log10(upto), 46)).astype(int)) - 1
    for n, c in zip(ns, THREE):
        kappa = solve_kappa(lam, n, 0.0)
        z = features(n)                                  # n x p: eigenfunctions on the sample
        a = np.linalg.inv((z * lam) @ z.T)               # (K)^{-1}, zero ridge
        measured = lam * np.einsum("ai,ai->i", a @ z, z)
        predicted = lam / (lam + kappa)
        ax.plot(idx, predicted, color=c, lw=1.5, label=f"n = {n}")
        ax.plot(idx[show], measured[show], "o", ms=2.8, color=c, alpha=0.75, mew=0)
        at = np.interp(0.5, predicted[::-1], idx[::-1])  # the mode whose eigenvalue equals kappa
        ax.plot([at, at], [0.41, 0.59], color=c, lw=1.3)
        band = (predicted > 0.05) & (predicted < 0.95)
        khat = 1 / np.trace(a)
        print(f"  n={n}: kappa={kappa:.3e}  1/tr K^-1 over kappa={khat / kappa:.3f}  "
              f"mean |measured - predicted| for 0.05<L<0.95: {np.mean(np.abs(measured - predicted)[band]):.3f}  "
              f"sum of learnabilities={measured.sum():.6f}")
    ax.set_xscale("log")
    ax.set_xlim(1, upto)
    ax.set_ylim(-0.02, 1.04)
    ax.legend(frameon=False, fontsize=8.5, loc="upper right", handlelength=1.4)
    ax.set_xlabel(label_x)


def figure_learnability():
    check_arccos()
    x = mnist_images(6000)
    cols = 2 if x is not None else 1
    fig, axes = plt.subplots(1, cols, figsize=(7.4 if cols == 2 else 4.2, 3.3),
                             constrained_layout=True, sharey=True, squeeze=False)
    axes = axes[0]

    p, alpha = 3000, 1.5
    lam = np.arange(1, p + 1, dtype=float) ** (-alpha)
    rng = np.random.default_rng(3)
    print("learnability, Gaussian features, eigenvalues i^-1.5:")
    learnability_panel(axes[0], lam, lambda n: rng.standard_normal((n, p)), (30, 100, 300),
                       "mode index (Gaussian features)")
    axes[0].set_ylabel("learnability")

    if x is not None:
        m = len(x)
        s, u = np.linalg.eigh(relu_ntk(x, 3))
        s, u = s[::-1], u[:, ::-1]
        keep = s > 1e-10 * s[0]
        lam_m = s[keep] / m
        phi = math.sqrt(m) * u[:, keep]                  # eigenfunctions, mean square 1 on the population
        rng_m = np.random.default_rng(1000)
        print(f"learnability, ReLU tangent kernel on {m} MNIST images "
              f"({keep.sum()} modes kept; top eigenvalues {np.round(lam_m[:3], 4)}):")
        learnability_panel(axes[1], lam_m, lambda n: phi[rng_m.choice(m, size=n, replace=False)],
                           (100, 300, 1000), "mode index (ReLU tangent kernel, MNIST)", upto=4000)
    fig.savefig(OUT / "data-reaches-learnability.svg")
    plt.close(fig)


# --- Figure 3: a peak in the number of samples -------------------------------


def figure_sample_peak():
    big_n, noise = 200, 0.1                  # modes, variance of the label noise
    lam = np.full(big_n, 1.0 / big_n)        # equal eigenvalues, kernel of unit diagonal
    v2 = np.full(big_n, 1.0 / big_n)         # target power per mode, total 1

    def theory(n, delta):
        kappa = solve_kappa(lam, n, max(delta, 1e-12))
        learn = lam / (lam + kappa)
        e0 = n / (n - np.sum(learn**2))
        return e0 * (np.sum((1 - learn) ** 2 * v2) + noise)

    def simulate(n, delta, trials, rng):
        errs = []
        for _ in range(trials):
            phi = rng.standard_normal((n, big_n))
            y = phi @ np.sqrt(v2) + math.sqrt(noise) * rng.standard_normal(n)
            k = (phi * lam) @ phi.T
            if delta == 0:                    # the ridgeless limit: least squares, of least norm
                w = np.linalg.pinv(k, rcond=1e-10, hermitian=True) @ y
            else:
                w = np.linalg.solve(k + delta * np.eye(n), y)
            v_hat = lam * (phi.T @ w)
            errs.append(np.sum((v_hat - np.sqrt(v2)) ** 2) + noise)
        return np.median(errs)

    fig, ax = plt.subplots(figsize=(6.2, 3.3), constrained_layout=True)
    tidy(ax)
    ns = np.unique(np.round(np.logspace(1, math.log10(1200), 240)).astype(int))
    ns = ns[ns != big_n]
    sim_ns = np.array([12, 20, 35, 60, 100, 140, 170, 190, 210, 230, 260, 320, 450, 700, 1100])
    rng = np.random.default_rng(5)
    for delta, c, name in ((0.0, TEAL, "zero ridge"), (noise, ORANGE, "ridge equal to the noise variance")):
        ax.plot(ns, [theory(n, delta) for n in ns], color=c, lw=1.8, label=name)
        ax.plot(sim_ns, [simulate(n, delta, 40, rng) for n in sim_ns], "o", ms=3.6, color=c, mew=0)
    ax.axvline(big_n, color=GRID, lw=1.2, zorder=0)
    ax.axhline(noise, color=MUTED, lw=0.8, ls=(0, (2, 3)))
    ax.text(13, noise * 0.87, "noise in the test labels", color=MUTED, fontsize=8.5, va="top")
    ax.text(big_n * 1.06, 6.5, "samples = modes", color=MUTED, fontsize=8.5)
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_ylim(0.07, 12)
    ax.set_xlabel("number of samples n")
    ax.set_ylabel("test error (mean squared)")
    ax.legend(frameon=False, fontsize=8.5, loc="upper left")
    fig.savefig(OUT / "data-reaches-sample-peak.svg")
    plt.close(fig)
    print("sample peak, theory at n = 100, 190, 400: zero ridge",
          [round(theory(n, 0.0), 3) for n in (100, 190, 400)],
          " with ridge", [round(theory(n, noise), 3) for n in (100, 190, 400)])


# --- Figure 4: three cutoffs on one spectrum ---------------------------------


def figure_three_cutoffs():
    n, p, alpha = 300, 3000, 1.5
    lam = np.arange(1, p + 1, dtype=float) ** (-alpha)
    z = np.random.default_rng(0).standard_normal((n, p))
    mu = np.linalg.eigvalsh((z * lam) @ z.T)[::-1]
    kappa = solve_kappa(lam, n, 0.0)
    khat = 1 / np.sum(1 / mu)
    sharp = mu[0] / n
    two_over_eta = 1.6 * sharp
    one_over_t = 0.03
    print(f"three cutoffs: kappa={kappa:.3e}  1/tr K^-1={khat:.3e}  mu_n/n={mu[-1] / n:.3e}  "
          f"mu_n={mu[-1]:.3e}  sharpness mu_1/n={sharp:.3f}")
    print("  top Gram eigenvalues over n:", np.round(mu[:3] / n, 3), " population:", np.round(lam[:3], 3))

    fig, ax = plt.subplots(figsize=(6.4, 3.5), constrained_layout=True)
    tidy(ax)
    j = np.arange(1, n + 1)
    ax.plot(np.arange(1, p + 1), lam, color=MUTED, lw=1.0, label="eigenvalues over the data distribution, λ")
    ax.plot(j, mu / n, "o", ms=2.6, color=TEAL, mew=0, label="Gram eigenvalues over n, μ/n")
    for y, c, text, x, ha in (
            (two_over_eta, MAUVE, "2/η: a step is stable if every eigenvalue lies below", 2600, "right"),
            (one_over_t, INK, "1/t: modes above are fitted by time t", 2600, "right"),
            (kappa, ORANGE, "κ: modes above are resolved by n samples", 1.1, "left")):
        ax.axhline(y, color=c, lw=1.2, ls=(0, (5, 2)))
        ax.text(x, y * 1.25, text, color=c, fontsize=8.5, ha=ha, va="bottom")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlim(0.9, p)
    ax.set_ylim(5e-6, 9)
    ax.set_xlabel("mode index")
    ax.set_ylabel("eigenvalue")
    ax.legend(frameon=False, fontsize=8.5, loc="lower left")
    fig.savefig(OUT / "data-reaches-three-cutoffs.svg")
    plt.close(fig)

    # Stopping early against a ridge, one mode: 1 - exp(-x) against x / (x + c), x = mu t / n, c = delta t / n.
    xs = np.logspace(-4, 4, 4000)
    for c in (0.5, 0.55, 0.6, 0.7):
        print(f"  early stopping against a ridge of {c} n/t: largest gap "
              f"{np.max(np.abs(1 - np.exp(-xs) - xs / (xs + c))):.3f}")


# --- Figure 5: the edge of stability -----------------------------------------

EOS_WIDTH, EOS_POINTS, EOS_DEGREE, EOS_SCALE = 10, 20, 6, 0.5


def eos_setup():
    """Twenty points on a line, targets a Chebyshev polynomial, a tanh network of ten units."""
    rng = np.random.default_rng(0)
    x = np.linspace(-1, 1, EOS_POINTS)
    inputs = np.c_[x, np.ones(EOS_POINTS)]
    targets = np.cos(EOS_DEGREE * np.arccos(x))
    theta = EOS_SCALE * rng.standard_normal(3 * EOS_WIDTH)
    return inputs, targets, theta


def eos_loss(theta, inputs, targets):
    m = EOS_WIDTH
    out = np.tanh(inputs @ theta[m:].reshape(m, 2).T) @ theta[:m] / math.sqrt(m)
    return 0.5 * np.mean((out - targets) ** 2)


def eos_grad(theta, inputs, targets):
    m = EOS_WIDTH
    a, w = theta[:m], theta[m:].reshape(m, 2)
    t = np.tanh(inputs @ w.T)
    r = (t @ a / math.sqrt(m) - targets) / len(targets)
    return np.concatenate([t.T @ r, ((((1 - t**2) * a) * r[:, None]).T @ inputs).ravel()]) / math.sqrt(m)


def eos_sharpness(theta, inputs, targets, eps=1e-5):
    p = theta.size
    h = np.empty((p, p))
    for i in range(p):
        e = np.zeros(p)
        e[i] = eps
        h[i] = (eos_grad(theta + e, inputs, targets) - eos_grad(theta - e, inputs, targets)) / (2 * eps)
    return np.linalg.eigvalsh((h + h.T) / 2)[-1]


def eos_run(eta, time, every):
    inputs, targets, theta = eos_setup()
    steps = int(time / eta)
    loss, sharp = np.empty(steps), []
    for s in range(steps):
        loss[s] = eos_loss(theta, inputs, targets)
        if s % every == 0:
            sharp.append((s * eta, eos_sharpness(theta, inputs, targets)))
        theta = theta - eta * eos_grad(theta, inputs, targets)
    return np.arange(steps) * eta, loss, np.array(sharp)


def figure_edge_of_stability():
    time = 20000.0
    fig, (top, bot) = plt.subplots(2, 1, figsize=(6.6, 5.0), constrained_layout=True, sharex=True)
    tidy(top)
    tidy(bot)
    t, loss, sharp = eos_run(0.1, time, 400)
    top.plot(sharp[:, 0], sharp[:, 1], color=MUTED, lw=1.0, ls=(0, (1, 1.5)))
    top.text(time * 0.985, sharp[-1, 1] + 0.12, "step 0.1: sharpness unconstrained", color=MUTED,
             fontsize=8.5, ha="right")
    print(f"edge of stability: at step 0.1 the sharpness goes from {sharp[0, 1]:.2f} "
          f"to a largest value {sharp[:, 1].max():.2f} and ends at {sharp[-1, 1]:.2f}")
    for eta, c in zip((2.0, 4 / 3, 1.0), THREE):
        t, loss, sharp = eos_run(eta, time, 4)
        top.plot([0, time], [2 / eta, 2 / eta], color=c, lw=0.9, ls=(0, (5, 2)))
        top.plot(sharp[:, 0], sharp[:, 1], color=c, lw=1.0)
        top.text(time * 1.012, 2 / eta, f"2/η = {2 / eta:.1f}", color=c, fontsize=8.5, va="center")
        bot.plot(t, loss, color=c, lw=0.5, alpha=0.4)
        w = int(300 / eta)
        bot.plot(t[w - 1:], np.convolve(loss, np.ones(w) / w, mode="valid"), color=c, lw=1.5)
        late = sharp[sharp[:, 0] > time / 2, 1]
        up = np.mean(np.diff(loss) > 0)
        print(f"  eta={eta:.3f}: 2/eta={2 / eta:.2f}  sharpness in the second half: mean {late.mean():.3f}, "
              f"min {late.min():.3f}, max {late.max():.3f}  share of steps where the loss rises {up:.2f}  "
              f"final loss {loss[-1]:.1e}")
    top.set_ylabel("sharpness")
    top.set_ylim(0, 3.9)
    bot.set_yscale("log")
    bot.set_ylabel("training loss")
    bot.set_xlabel("step number × step size")
    bot.set_xlim(0, time * 1.13)
    fig.savefig(OUT / "data-reaches-edge-of-stability.svg")
    plt.close(fig)


# --- Figure 6: depth ----------------------------------------------------------

GH_X, GH_W = np.polynomial.hermite_e.hermegauss(120)
GH_W = GH_W / math.sqrt(2 * math.pi)       # weights of a standard Gaussian


def tanh_fixed_variance(sw2, sb2):
    q = 1.0
    for _ in range(4000):
        q = sw2 * np.sum(GH_W * np.tanh(math.sqrt(q) * GH_X) ** 2) + sb2
    return q


def tanh_chi(sw2, sb2):
    q = tanh_fixed_variance(sw2, sb2)
    return sw2 * np.sum(GH_W * (1 - np.tanh(math.sqrt(q) * GH_X) ** 2) ** 2)


def tanh_corr_map(c, sw2, sb2):
    q = tanh_fixed_variance(sw2, sb2)
    u1 = math.sqrt(q) * GH_X[:, None]
    u2 = math.sqrt(q) * (c * GH_X[:, None] + math.sqrt(max(1 - c * c, 0.0)) * GH_X[None, :])
    return (sw2 * np.sum(GH_W[:, None] * GH_W[None, :] * np.tanh(u1) * np.tanh(u2)) + sb2) / q


def linear_network_excess(n, depths, samples, rng, batch):
    """Fourth moment of a deep linear network's outputs over 3 x (second moment)^2, minus 1."""
    s2 = np.zeros(len(depths))
    s4 = np.zeros(len(depths))
    for _ in range(samples // batch):
        z = np.ones((batch, n), dtype=np.float32)
        for layer in range(1, max(depths) + 1):
            w = rng.standard_normal((batch, n, n), dtype=np.float32) / np.float32(math.sqrt(n))
            z = np.einsum("bij,bj->bi", w, z)
            if layer in depths:
                i = depths.index(layer)
                zz = z.astype(np.float64) ** 2
                s2[i] += zz.mean()
                s4[i] += (zz * zz).mean()
    count = samples // batch
    return s4 / count / (3 * (s2 / count) ** 2) - 1


def figure_depth():
    sb2 = 0.05
    lo, hi = 1.0, 3.0
    for _ in range(60):
        mid = (lo + hi) / 2
        lo, hi = (mid, hi) if tanh_chi(mid, sb2) < 1 else (lo, mid)
    crit = (lo + hi) / 2
    print(f"tanh network, bias variance {sb2}: critical weight variance {crit:.4f}")

    fig = plt.figure(figsize=(7.4, 5.6), constrained_layout=True)
    grid = fig.add_gridspec(2, 3, height_ratios=[1, 1.05])
    cs = np.linspace(0, 1, 101)
    for k, (sw2, name, start) in enumerate(((0.6, "ordered", 0.05), (crit, "critical", 0.05), (6.0, "chaotic", 0.97))):
        ax = fig.add_subplot(grid[0, k])
        tidy(ax)
        chi = tanh_chi(sw2, sb2)
        ax.plot(cs, cs, color=MUTED, lw=0.8, ls=(0, (2, 3)))
        ax.plot(cs, [tanh_corr_map(c, sw2, sb2) for c in cs], color=TEAL, lw=1.8)
        cobweb(ax, lambda c: tanh_corr_map(c, sw2, sb2), start, 40, ORANGE)
        ax.set_xlim(0, 1)
        ax.set_ylim(0, 1.0)
        ax.set_aspect("equal")
        ax.set_title(f"{name}\nweight variance {sw2:.2f}, χ₁ = {chi:.2f}", fontsize=8.5, color=INK)
        ax.set_xlabel("correlation before a layer")
        if k == 0:
            ax.set_ylabel("after the layer")
        c, trail = start, []
        for _ in range(200):
            c = tanh_corr_map(c, sw2, sb2)
            trail.append(c)
        print(f"  {name}: sigma_w^2={sw2:.3f} chi_1={chi:.3f}  1 - c after 10, 50, 200 layers: "
              f"{1 - trail[9]:.2e}, {1 - trail[49]:.2e}, {1 - trail[199]:.2e}")
        if name == "critical":
            # Second derivative of the map at c = 1: q* sigma_w^2 E[phi''(sqrt(q*) z)^2]. At criticality
            # the distance from 1 then falls as 2 / (that number x depth).
            q = tanh_fixed_variance(sw2, sb2)
            th = np.tanh(math.sqrt(q) * GH_X)
            curv = q * sw2 * np.sum(GH_W * (2 * th * (1 - th**2)) ** 2)
            print(f"    fixed variance {q:.4f}; curvature at c = 1: {curv:.4f}; "
                  f"2 / (curvature x 200) = {2 / (curv * 200):.2e}")

    ax = fig.add_subplot(grid[1, :])
    tidy(ax)
    r = np.linspace(0, 0.7, 200)
    ax.plot(r, np.exp(2 * r) - 1, color=INK, lw=1.8, label="exp(2r) − 1: depth and width to infinity at a fixed ratio")
    ax.plot(r, 2 * r, color=MUTED, lw=0.9, ls=(0, (2, 3)), label="2r: first order")
    rng = np.random.default_rng(7)
    # Depths stop near r = 0.6: beyond it the eighth moment makes the fourth too noisy to measure.
    plans = ((4, (1, 2, 3), 2_000_000, 100_000), (8, (1, 2, 3, 4, 5), 1_000_000, 50_000),
             (16, (1, 2, 4, 6, 8, 10), 400_000, 20_000), (32, (1, 4, 8, 12, 16, 20), 240_000, 4_000))
    for (n, depths, samples, batch), c in zip(plans, (MAUVE, ORANGE, TEAL, INK)):
        measured = linear_network_excess(n, list(depths), samples, rng, batch)
        d = np.array(depths)
        exact = (1 + 2 / n) ** (d - 1) - 1
        dd = np.arange(1, max(depths) + 1)
        ax.plot(dd / n, (1 + 2 / n) ** (dd - 1) - 1, color=c, lw=0.8, alpha=0.6)
        ax.plot(d / n, measured, "o", ms=4.2, color=c, mew=0, label=f"width {n}: measured; thin line, the exact value")
        print(f"  linear network, width {n}: depths {depths}\n    measured {np.round(measured, 3)}\n"
              f"    exact    {np.round(exact, 3)}")
    ax.set_xlim(0, 0.8)
    ax.set_ylim(0, 2.6)
    ax.set_xlabel("depth over width, r = ℓ/N")
    ax.set_ylabel("excess of the fourth moment\nover its Gaussian value")
    ax.legend(frameon=False, fontsize=8.5, loc="upper left")
    fig.savefig(OUT / "data-reaches-depth.svg")
    plt.close(fig)


# --- Figure 7: a spectrum that is learned -------------------------------------
#
# Teacher: y = <S*, x x^T - I> + noise, with S* symmetric positive semidefinite.
# Factored student: f = x^T W W^T x - tr(W W^T) with weight decay lam |W|_F^2. With
# at least d columns in W its global minimum is the minimum over S >= 0 of
#     (1/2n) sum (y - <S, x x^T - I>)^2 + lam tr S,
# which is convex and is solved here by accelerated proximal gradient: a gradient
# step, then eigenvalues lowered by step * lam and cut at zero.
# Product student: the same loss over symmetric S with (lam/2) |S|_F^2, a ridge
# regression, solved in closed form.


def sense(x, s):
    return np.sum((x @ s) * x, axis=1) - np.trace(s)


def sense_adjoint(x, r):
    return (x * r[:, None]).T @ x - r.sum() * np.eye(x.shape[1])


def fit_factored(x, y, lam, iters=500):
    n, d = x.shape
    v = np.eye(d) / math.sqrt(d)
    for _ in range(30):                       # power iteration for the step size
        v = sense_adjoint(x, sense(x, v)) / n
        lip = np.linalg.norm(v)
        v /= lip
    step = 1.0 / lip
    s = np.zeros((d, d))
    z, t = s, 1.0
    for _ in range(iters):
        m = z - step * sense_adjoint(x, sense(x, z) - y) / n
        ev, u = np.linalg.eigh((m + m.T) / 2)
        s_new = (u * np.maximum(ev - step * lam, 0.0)) @ u.T
        t_new = (1 + math.sqrt(1 + 4 * t * t)) / 2
        z = s_new + (t - 1) / t_new * (s_new - s)
        s, t = s_new, t_new
    return s


def fit_product(x, y, lam):
    n, d = x.shape
    feats = (x[:, :, None] * x[:, None, :]).reshape(n, d * d) - np.eye(d).reshape(1, d * d)
    a = np.linalg.solve(feats @ feats.T + n * lam * np.eye(n), y)
    return (feats.T @ a).reshape(d, d)


def figure_learned_spectrum():
    d, rank, noise = 48, 12, 0.25
    rng = np.random.default_rng(3)
    u, _ = np.linalg.qr(rng.standard_normal((d, d)))
    spec = np.where(np.arange(1, d + 1) <= rank, 1.0 / np.arange(1, d + 1), 0.0)
    teacher = (u * spec) @ u.T

    def test_error(s):                        # E <D, x x^T - I>^2 = 2 |D|_F^2, over the teacher's
        return np.sum((s - teacher) ** 2) / np.sum(teacher**2)

    lams_factored = (0.01, 0.02, 0.04, 0.08, 0.16, 0.32)
    lams_product = (0.01, 0.03, 0.1, 0.3, 1.0, 3.0, 10.0)
    ratios = (0.05, 0.08, 0.12, 0.2, 0.3, 0.5, 0.8)
    shown = 0.2
    errs, spectra = {"factored": [], "product": []}, {}
    for ratio in ratios:
        n = int(ratio * d * d)
        x = rng.standard_normal((n, d))
        y = sense(x, teacher) + noise * rng.standard_normal(n)
        best_f = min((fit_factored(x, y, lam) for lam in lams_factored), key=test_error)
        best_p = min((fit_product(x, y, lam) for lam in lams_product), key=test_error)
        errs["factored"].append(test_error(best_f))
        errs["product"].append(test_error(best_p))
        if ratio == shown:
            spectra["factored"] = np.sort(np.linalg.eigvalsh(best_f))[::-1]
            spectra["product"] = np.sort(np.linalg.eigvalsh((best_p + best_p.T) / 2))[::-1]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(9.0, 3.4), constrained_layout=True)
    tidy(ax1)
    tidy(ax2)
    idx = np.arange(1, 25)
    ax1.axhline(0, color=GRID, lw=1.0, zorder=0)
    ax1.plot(idx, spec[:24], "o", ms=6.5, mfc="none", mec=INK, mew=1.0, label="teacher")
    ax1.plot(idx, spectra["factored"][:24], "o", ms=3.8, color=TEAL, mew=0,
             label="weight decay on the factor")
    ax1.plot(idx, spectra["product"][:24], "s", ms=3.4, color=ORANGE, mew=0,
             label="weight decay on the product")
    ax1.set_xlabel("eigenvalue, in order of size")
    ax1.set_ylabel("eigenvalue of the learned matrix")
    ax1.set_title(f"n = {shown:g} d²", fontsize=9.5, color=MUTED)
    ax1.legend(frameon=False, fontsize=8.5)
    ax2.plot(ratios, errs["factored"], "o-", ms=4, lw=1.6, color=TEAL, label="weight decay on the factor")
    ax2.plot(ratios, errs["product"], "s-", ms=3.8, lw=1.6, color=ORANGE, label="weight decay on the product")
    ax2.set_xscale("log")
    ax2.set_yscale("log")
    ax2.set_xticks([0.05, 0.1, 0.2, 0.4, 0.8])
    ax2.set_xticklabels(["0.05", "0.1", "0.2", "0.4", "0.8"])
    ax2.minorticks_off()
    ax2.set_yscale("log")
    ax2.set_xlabel("samples over d²")
    ax2.set_ylabel("test error, relative to predicting zero")
    ax2.legend(frameon=False, fontsize=8.5, loc="lower left")
    fig.savefig(OUT / "data-reaches-learned-spectrum.svg")
    plt.close(fig)
    print("learned spectrum, d =", d, "teacher rank", rank, "noise", noise)
    print("  ratios", ratios)
    print("  factored", [round(float(e), 4) for e in errs["factored"]])
    print("  product ", [round(float(e), 4) for e in errs["product"]])
    print("  at n =", shown, "d^2: factored rank", int((spectra["factored"] > 1e-6).sum()),
          "top eigenvalues", np.round(spectra["factored"][:6], 2),
          "| product top", np.round(spectra["product"][:6], 2),
          "smallest", round(float(spectra["product"][-1]), 2))


FIGURES = {
    "1": figure_two_maps,
    "2": figure_learnability,
    "3": figure_sample_peak,
    "4": figure_three_cutoffs,
    "5": figure_edge_of_stability,
    "6": figure_depth,
    "7": figure_learned_spectrum,
}

if __name__ == "__main__":
    for key in sys.argv[1:] or FIGURES:
        FIGURES[key]()
