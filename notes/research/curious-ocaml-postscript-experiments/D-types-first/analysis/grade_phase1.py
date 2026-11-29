#!/usr/bin/env python3
"""Phase 1 grading driver (orchestrator's script).

Usage: python3 -I grade_phase1.py <private-dir> <runs-dir> <source-copies-dir> <out.csv> <out.json>

Same as private/summarize.py, with one change: grade.grade() runs on the run
directory as the writer left it, but metrics.metrics() runs on the copy of the
writer's top-level sources and check.log.  Some writers' build scripts copy the
sources into scratch subdirectories (_b, _t, _bt, _types), and metrics.py walks
subdirectories, so on the original directories it would count those copies twice.
"""
import csv, json, os, sys
sys.dont_write_bytecode = True
priv, runs, copies, out_csv, out_json = sys.argv[1:6]
sys.path.insert(0, os.path.abspath(priv))
import grade, metrics
from summarize import flatten
rows, full = [], []
for d in sorted(os.listdir(runs)):
    p = os.path.join(runs, d)
    if not os.path.isdir(p) or d.startswith('.'):
        continue
    g = grade.grade(p); g.pop("build_output_tail", None)
    m = metrics.metrics(os.path.join(copies, d))
    # status-0 vs error tests
    exp_ok = {t[:-7] for t in os.listdir(grade.HIDDEN) if t.endswith('.status') and open(os.path.join(grade.HIDDEN, t)).read().strip() == '0'}
    alltests = {t[:-3] for t in os.listdir(grade.HIDDEN) if t.endswith('.dl')}
    failed = {f["name"] for f in g["failed_tests"]}
    row = {"run": d, "arm": d[0]}
    flatten("", {k: v for k, v in g.items() if k != "run"}, row)
    row["passed_normal"] = len(exp_ok - failed); row["total_normal"] = len(exp_ok)
    row["passed_error"] = len((alltests - exp_ok) - failed); row["total_error"] = len(alltests - exp_ok)
    flatten("", {k: v for k, v in m.items() if k != "run"}, row)
    rows.append(row); full.append({"run": d, "grade": g, "metrics": m})
    print("%s: %s/%s (normal %d/%d, error %d/%d) build_ok=%s" % (d, g["passed"], g["total"], row["passed_normal"], row["total_normal"], row["passed_error"], row["total_error"], g["build_ok"]))
cols = []
for r in rows:
    for k in r:
        if k not in cols: cols.append(k)
with open(out_csv, "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=cols); w.writeheader(); w.writerows(rows)
json.dump(full, open(out_json, "w"), indent=1)
