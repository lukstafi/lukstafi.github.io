"""Audit the public Gani results and delta indices. No inference or model downloads."""
from collections import Counter
import json
import random
import re
import struct
import subprocess

REPO = "HassamGani/weight-space-double-dissociation"
GH = f"https://raw.githubusercontent.com/{REPO}/f008211c12cf70db89824859bd758af71cca055c"
HF = f"https://huggingface.co/{REPO}/resolve/03452dbcdb03cbec1546491b85bd436cc844c441"
MODELS = {"llama8b": "llama-3.1-8b-instruct", "qwen7b": "qwen2.5-7b-instruct",
          "qwen14b": "qwen2.5-14b-instruct", "mistral7b": "mistral-7b-instruct-v0.3"}


def fetch(url, partial=False):
    options = ["--range", "0-131071", "--max-filesize", "131072"] if partial else []
    return subprocess.check_output(["curl", "-fsSL", "--retry", "2", *options, url])


def indices(folder, task):
    buf = fetch(f"{HF}/{folder}/{task}_delta.safetensors", partial=True)
    start = 8 + struct.unpack_from("<Q", buf)[0]
    header = json.loads(buf[8:start])
    parts = set()
    for name, entry in header.items():
        if not name.endswith(".indices") and not name.endswith(".head_indices"):
            continue
        layer, kind, _ = name.split(".")
        begin, end = entry["data_offsets"]
        assert entry["dtype"] == "I32" and start + end <= len(buf)
        ids = struct.unpack(f'<{entry["shape"][0]}i', buf[start+begin:start+end])
        assert len(set(ids)) == len(ids)
        parts.update((int(layer[1:]), kind, i) for i in ids)
    assert parts
    return parts


def arithmetic_suite():
    # Reproduce build_direct_arith defaults in the released evaluation helper.
    rng = random.Random(42)
    for _ in range(100):
        a, b, c = rng.randint(12, 95), rng.randint(3, 19), rng.randint(11, 89)
        op = "+" if rng.random() < 0.5 else "-"
        yield f"({a} * {b}) {op} {c}"


for model, folder in MODELS.items():
    report = json.loads(fetch(f"{GH}/results/{model}/report.json"))
    samples = json.loads(fetch(f"{GH}/results/{model}/examples.json"))
    mem, math = [indices(folder, task) for task in ("memory", "math")]
    for group, tag in [(mem, "mem"), (math, "math")]:
        counts = Counter((layer, kind) for layer, kind, _ in group)
        for row in report["layer_anatomy"]:
            for kind, suffix in [("down_proj", "mlp"), ("o_proj", "heads")]:
                assert counts[row["layer"], kind] == row[f"n_selected_{tag}_{suffix}"]
    shared_layers = {x[0] for x in mem} & {x[0] for x in math}
    print(model, "shared units", len(mem & math), "shared layers", len(shared_layers),
          "/", report["num_layers"])
    print("raw top 2% MLP Jaccard", report["overlap_stats"]["raw_top2pct_mlp_jaccard"])
    for label, row in report["heldout_2x2"].items():
        print(label, *(row[key] for key in ("trivia_acc", "gsm8k_acc", "direct_arith_acc",
                                           "mmlu_know_1tok", "mmlu_math_1tok")))
    rows = samples["math_examples"]
    marked = [x for x in rows if re.search(r"ANSWER\s*:", x["lesion_math"], re.I)]
    print("GSM8K sample", len(rows), "with ANSWER marker after math edit", len(marked),
          "of those marked incorrect by author", sum(not x["lesion_math_ok"] for x in marked))
    exprs = {row["expr"] for row in samples["arith_examples"]}
    print("arithmetic examples in default suite", len(exprs & set(arithmetic_suite())), "/", len(exprs))
