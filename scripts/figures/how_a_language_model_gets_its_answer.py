"""Figures for notes/how-a-language-model-gets-its-answer.md.

Run from the repository root:

    uv run --with matplotlib --with numpy python scripts/figures/how_a_language_model_gets_its_answer.py

Two figures:

1. language-model-answer-copy.svg. A schematic of copying in a repeated string:
   a first-layer head writes the preceding token into each position, and a
   second-layer head matches on it and copies.
2. language-model-answer-cuts.svg. The eight cuts of a first-layer head's write
   from the keys of head 1.6. The numbers are read from
   notes/research/interpretability-checks/induction.txt, the recorded output of
   induction.py in that directory. No model is run here.

Pass 1 or 2 to draw one figure.
"""

import pathlib
import re
import sys

import matplotlib

matplotlib.use("svg")
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "notes/images"
CHECKS = ROOT / "notes/research/interpretability-checks"
BG, INK, MUTED = "#fffff8", "#2b2b2b", "#6b6b6b"
TEAL, ORANGE, MAUVE = "#258983", "#c97537", "#8d5a97"
plt.rcParams.update({
    "figure.facecolor": BG, "savefig.facecolor": BG, "axes.facecolor": BG,
    "text.color": INK, "axes.labelcolor": INK, "axes.edgecolor": MUTED,
    "xtick.color": MUTED, "ytick.color": MUTED, "font.size": 10, "svg.fonttype": "none",
})


def figure_copy():
    fig, ax = plt.subplots(figsize=(7.2, 2.9))
    tokens = ["…", "A", "B", "C", "…", "A", "?"]
    xs = [0, 1, 2, 3, 4, 5, 6]
    for x, tok in zip(xs, tokens):
        if tok == "…":
            ax.text(x, 0, tok, ha="center", va="center", color=MUTED, fontsize=13)
            continue
        dashed = tok == "?"
        ax.add_patch(FancyBboxPatch((x - 0.32, -0.3), 0.64, 0.6, boxstyle="round,pad=0.02",
                                    fc=BG, ec=MUTED, lw=1, ls="--" if dashed else "-"))
        ax.text(x, 0, tok, ha="center", va="center", fontsize=13, color=MUTED if dashed else INK)
    # First layer: every position looks one place back. Shown for B.
    ax.add_patch(FancyArrowPatch((2, 0.36), (1, 0.36), connectionstyle="arc3,rad=0.55",
                                 arrowstyle="-|>", mutation_scale=11, color=TEAL, lw=1.4))
    ax.text(1.5, 0.98, "first layer: look one back", ha="center", va="bottom", color=TEAL, fontsize=9)
    ax.text(2, -0.52, "holds: B", ha="center", va="top", fontsize=9)
    ax.text(2, -0.80, "and: after an A", ha="center", va="top", fontsize=9, color=TEAL)
    # Second layer: the second A looks at B and copies it.
    ax.add_patch(FancyArrowPatch((5, 0.36), (2.12, 0.36), connectionstyle="arc3,rad=0.42",
                                 arrowstyle="-|>", mutation_scale=11, color=ORANGE, lw=1.4))
    ax.text(3.7, 1.32, "second layer: “I am an A” finds “after an A”", ha="center", va="bottom",
            color=ORANGE, fontsize=9)
    ax.add_patch(FancyArrowPatch((5.2, -0.36), (5.9, -0.36), connectionstyle="arc3,rad=0.5",
                                 arrowstyle="-|>", mutation_scale=11, color=ORANGE, lw=1.4))
    ax.text(5.55, -0.80, "and brings back B", ha="center", va="top", color=ORANGE, fontsize=9)
    ax.set_xlim(-0.5, 6.6)
    ax.set_ylim(-1.15, 1.7)
    ax.axis("off")
    fig.tight_layout(pad=0.2)
    fig.savefig(OUT / "language-model-answer-copy.svg")


def recorded_cuts():
    """The 'Repeated' block of induction.txt: mass and margin, intact and after each cut."""
    text = (CHECKS / "induction.txt").read_text()
    block = text[text.index("Repeated"):text.index("Distinct")]
    rows = re.findall(r"remove (None|\d) mass ([\d.]+) margin (-?[\d.]+)", block)
    assert len(rows) == 9 and rows[0][0] == "None"
    return [(float(m), float(g)) for _, m, g in rows]


def figure_cuts():
    (mass0, margin0), *cuts = recorded_cuts()
    heads = ["0.%d" % i for i in range(8)]
    fig, axes = plt.subplots(1, 2, figsize=(7.2, 2.7))
    for ax, column, intact, label in ((axes[0], 0, mass0, "attention of 1.6 on the successor"),
                                      (axes[1], 1, margin0, "margin for the successor, logits")):
        values = [c[column] * (100 if column == 0 else 1) for c in cuts]
        intact = intact * (100 if column == 0 else 1)
        colors = [ORANGE if i == 3 else MAUVE if i == 0 else TEAL for i in range(8)]
        ax.bar(heads, values, color=colors, width=0.62)
        ax.axhline(intact, color=MUTED, lw=1, ls="--")
        ax.text(7.45, intact, " intact", va="bottom", ha="right", color=MUTED, fontsize=8)
        ax.set_title(label, fontsize=9.5, loc="left")
        ax.set_xlabel("first-layer head cut from the keys of 1.6")
        if column == 0:
            ax.yaxis.set_major_formatter(lambda v, _: "%d%%" % v)
        for side in ("top", "right"):
            ax.spines[side].set_visible(False)
    fig.tight_layout(pad=0.6)
    fig.savefig(OUT / "language-model-answer-cuts.svg")


if __name__ == "__main__":
    which = sys.argv[1:] or ["1", "2"]
    if "1" in which:
        figure_copy()
    if "2" in which:
        figure_cuts()
