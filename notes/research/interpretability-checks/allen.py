"""Inspect the released word codes with NumPy only. Pass the data directory."""
import hashlib
import json
from pathlib import Path
import sys

import numpy as np


def checked(name, digest):
    path = Path(sys.argv[1]) / name
    assert hashlib.sha256(path.read_bytes()).hexdigest() == digest
    return path


z = np.load(checked("W31d_P1b_BlobPruned_P.npz",
                    "f37aca3728d14a6680578bfbf1b5f3d5e26ef90b12b8b2936fd58619f2767b06"))
ids = np.load(checked("whole_word_clean_indices.npy",
                      "63b3a7f3f3719961764bc155d20e040eb4a8e3e0c97d98a547f18f88bd369b46"))
tok = checked("tokenizer.json", "c0382117ea329cdf097041132f6d735924b697924d6f6fc3945713e96ce87539")
vocab = json.loads(tok.read_text())["model"]["vocab"]
# Only compare ASCII tokens, dropping the tokenizer's leading space marker.
reverse = {n: s.removeprefix("Ġ") for s, n in vocab.items()}
words = np.array([reverse[int(i)] for i in ids])
rows, cols = z["rows"], z["cols"]
n, k = z["shape"]
assert n == len(ids)
assert len(np.unique(np.ravel_multi_index((rows, cols), (n, k)))) == len(rows)
print(n, "rows", k, "columns", len(rows), "ones", len(rows)/n, "per row")
hits = words[rows[cols == 10540]]
print("10540:", len(hits), "rows", *hits)
print("UK US shared UK-only US-only 10540-in-UK 10540-in-US")
for pair in ("colour color", "centre center", "favour favor", "behaviour behavior",
             "defence defense", "programme program", "honour honor", "neighbour neighbor"):
    a, b = pair.split()
    assert (words == a).sum() == (words == b).sum() == 1
    x, y = (set(cols[words[rows] == w]) for w in [a, b])
    print(pair, len(x & y), len(x - y), len(y - x), 10540 in x, 10540 in y)
