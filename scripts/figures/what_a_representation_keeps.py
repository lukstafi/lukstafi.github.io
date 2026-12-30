"""Figures for notes/what-a-representation-keeps.md.

Run from the repository root:

    uv run --with matplotlib --with numpy python scripts/figures/what_a_representation_keeps.py

Two figures:

1. representation-beliefs.svg. The beliefs an ideal observer can reach about a
   source with three hidden states, after up to nine tokens, drawn in the
   triangle of beliefs. Beside it, the same beliefs after an invertible linear
   map, which predicts every future as well.
2. representation-write-read.svg. Two trained three-layer networks, one linear
   and one with ReLU units, with weight decay in the loss. For each, what the
   first layer writes (W1 W1^T) beside what the second reads (W2^T W2).

The training for figure 2 repeats notes/research/representation-balance-check.py
with fewer units, so that the matrices can be read. Pass 1 or 2 to draw one figure.
"""

import pathlib
import sys

import matplotlib

matplotlib.use("svg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "notes/images"
BG, INK, MUTED = "#fffff8", "#2b2b2b", "#6b6b6b"
TEAL, ORANGE, MAUVE = "#258983", "#c97537", "#8d5a97"
plt.rcParams.update({
    "figure.facecolor": BG, "savefig.facecolor": BG, "axes.facecolor": BG,
    "text.color": INK, "axes.labelcolor": INK, "axes.edgecolor": MUTED,
    "xtick.color": MUTED, "ytick.color": MUTED, "font.size": 10, "svg.fonttype": "none",
})


def source(x=0.05, a=0.85):
    """Three hidden states, three tokens. The state stays with chance 1 - 2x; the token names the new state with chance a."""
    move = np.full((3, 3), x) + (1 - 3 * x) * np.eye(3)
    name = np.full((3, 3), (1 - a) / 2) + (a - (1 - a) / 2) * np.eye(3)
    return [move * name[:, k] for k in range(3)]          # T_k[i, j] = P(token k, new state j | state i)


def beliefs(T, depth):
    layer, seen = np.full((1, 3), 1 / 3), [np.full((1, 3), 1 / 3)]
    for _ in range(depth):
        step = np.concatenate([layer @ t for t in T])
        layer = step / step.sum(1, keepdims=True)
        seen.append(layer)
    return np.concatenate(seen)


def figure_beliefs():
    T = source()
    b = beliefs(T, 9)
    A = np.array([[1.0, 0.55, 0.1], [-0.35, 0.8, 0.5], [0.2, -0.3, 0.9]])
    # Check the claim of the caption: from bA the odds of any future follow linearly.
    rng, inv, worst = np.random.default_rng(0), np.linalg.inv(A), 0.0
    for _ in range(200):
        w = rng.integers(0, 3, rng.integers(1, 7))
        v = np.ones(3)
        for k in w[::-1]:
            v = T[k] @ v
        worst = max(worst, np.abs((b @ A) @ (inv @ v) - b @ v).max())
    print(f"beliefs drawn: {len(b)}; largest error in a future's chance after the map: {worst:.1e}")
    corners = np.eye(3)
    flat = np.array([[0, 0], [1, 0], [0.5, np.sqrt(3) / 2]])
    rgb = np.array([[int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)] for c in (TEAL, ORANGE, MAUVE)])
    fig, axes = plt.subplots(1, 2, figsize=(7.4, 3.4), constrained_layout=True)
    for ax, M, title in ((axes[0], np.eye(3), "beliefs"), (axes[1], A, "the same state in other coordinates")):
        p, c = b @ M @ flat, corners @ M @ flat
        ax.fill(*c.T, facecolor="none", edgecolor=MUTED, lw=0.8)
        ax.scatter(*p.T, s=0.9, c=np.clip(b @ rgb, 0, 1), linewidths=0, rasterized=True)
        ax.set_title(title, fontsize=10)
        ax.set_aspect("equal")
        ax.axis("off")
    for (x, y), name, dy in zip(flat, ("surely state 1", "surely state 2", "surely state 3"), (-0.07, -0.07, 0.03)):
        axes[0].text(x, y + dy, name, ha="center", fontsize=8, color=MUTED)
    fig.savefig(OUT / "representation-beliefs.svg", dpi=220)


def train(relu, seed=1, d=8, k=8, m=4, n=600, lam=0.01, steps=60000):
    rng = np.random.default_rng(seed)
    X = rng.normal(size=(d, n))
    P = np.linalg.qr(rng.normal(size=(d, 2)))[0].T @ X
    Y = np.stack([1.5 * P[0], P[1], np.maximum(P[0] + P[1], 0), np.abs(P[1])]) + 0.1 * rng.normal(size=(m, n))
    W = [rng.normal(size=s) * 0.35 for s in ((k, d), (k, k), (m, k))]
    f = (lambda z: np.maximum(z, 0)) if relu else (lambda z: z)
    g = (lambda z: (z > 0) * 1.0) if relu else (lambda z: np.ones_like(z))
    for t in range(steps):
        z1 = W[0] @ X
        a1 = f(z1)
        z2 = W[1] @ a1
        a2 = f(z2)
        e = (W[2] @ a2 - Y) / n
        b2 = (W[2].T @ e) * g(z2)
        b1 = (W[1].T @ b2) * g(z1)
        lr = 0.05 if t < 0.7 * steps else 0.01
        W = [w - lr * (q + lam * w) for w, q in zip(W, (b1 @ X.T, b2 @ a1.T, e @ a2.T))]
    return W


def figure_write_read():
    fig, axes = plt.subplots(1, 4, figsize=(7.4, 2.25), constrained_layout=True)
    for i, relu in enumerate((False, True)):
        W = train(relu)
        wrote, read = W[0] @ W[0].T, W[1].T @ W[1]
        rel = np.linalg.norm(wrote - read) / np.linalg.norm(wrote)
        diag = np.linalg.norm(np.diag(wrote - read)) / np.linalg.norm(np.diag(wrote))
        print(("ReLU" if relu else "linear"), f"whole matrices differ by {rel:.1e}, diagonals by {diag:.1e}")
        top = max(np.abs(wrote).max(), np.abs(read).max())
        cmap = matplotlib.colors.LinearSegmentedColormap.from_list("d", [ORANGE, BG, TEAL])
        for ax, mat, what in ((axes[2 * i], wrote, "layer 1 writes"), (axes[2 * i + 1], read, "layer 2 reads")):
            ax.imshow(mat, cmap=cmap, vmin=-top, vmax=top, interpolation="nearest")
            ax.set_xticks([])
            ax.set_yticks([])
            ax.set_title(("ReLU: " if relu else "linear: ") + what, fontsize=8.5)
            for s in ax.spines.values():
                s.set_linewidth(0.6)
    fig.savefig(OUT / "representation-write-read.svg")


if __name__ == "__main__":
    which = sys.argv[1:] or ["1", "2"]
    if "1" in which:
        figure_beliefs()
    if "2" in which:
        figure_write_read()
