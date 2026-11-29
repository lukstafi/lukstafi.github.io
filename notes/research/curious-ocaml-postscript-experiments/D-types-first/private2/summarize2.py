#!/usr/bin/env python3
"""Grade and measure every phase 2 run in a directory of runs.

Usage: python3 -I summarize2.py <runs-dir>

Each subdirectory of <runs-dir> is one run (P01..P16).  The arm column is not
meaningful in phase 2 and holds the directory name.  Grades against
private2/hidden2 with grade2.py and measures with the phase 1 metrics.py
(private/metrics.py).  Writes <runs-dir>/results.csv (one row per run) and
<runs-dir>/results.json (the full grade and metrics objects).
"""
import csv
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
sys.path.insert(1, os.path.join(os.path.dirname(HERE), "private"))
import grade2 as grade   # noqa: E402
import metrics           # noqa: E402


def flatten(prefix, obj, out):
    if isinstance(obj, dict):
        for k, v in obj.items():
            flatten(prefix + k + ".", v, out)
    elif isinstance(obj, list):
        out[prefix[:-1]] = ";".join(x["name"] if isinstance(x, dict) else str(x) for x in obj)
    else:
        out[prefix[:-1]] = obj


def main():
    runs_dir = os.path.abspath(sys.argv[1])
    rows, full = [], []
    for d in sorted(os.listdir(runs_dir)):
        path = os.path.join(runs_dir, d)
        if not os.path.isdir(path) or d.startswith("."):
            continue
        g = grade.grade(path)
        m = metrics.metrics(path)
        g.pop("build_output_tail", None)
        row = {"run": d, "arm": d}
        flatten("", {k: v for k, v in g.items() if k != "run"}, row)
        flatten("", {k: v for k, v in m.items() if k != "run"}, row)
        rows.append(row)
        full.append({"run": d, "grade": g, "metrics": m})
        print("%s: %s/%s hidden passed (new %s/%s, regression %s/%s), build_ok=%s" % (
            d, g["passed"], g["total"], g["by_kind"]["new"]["passed"], g["by_kind"]["new"]["total"],
            g["by_kind"]["regression"]["passed"], g["by_kind"]["regression"]["total"], g["build_ok"]))
    cols = []
    for r in rows:
        for k in r:
            if k not in cols:
                cols.append(k)
    with open(os.path.join(runs_dir, "results.csv"), "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        for r in rows:
            w.writerow(r)
    with open(os.path.join(runs_dir, "results.json"), "w") as f:
        json.dump(full, f, indent=1)
    print("wrote", os.path.join(runs_dir, "results.csv"))


if __name__ == "__main__":
    main()
