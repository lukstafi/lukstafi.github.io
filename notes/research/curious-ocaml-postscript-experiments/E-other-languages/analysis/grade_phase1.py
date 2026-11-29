#!/usr/bin/env python3
"""Phase 1 grading driver (orchestrator's script, Experiment E).

Usage: TMPDIR=<S>/expE-gradetmp python3 -I grade_phase1.py <E> <lang> <runs-dir>
  lang: python | typescript.  Writes E/results-phase1-<lang>.csv and
  E/analysis/results-phase1-<lang>.json, after copying each run's own files to
  E/runs/phase1-<lang>/<run>/.

- The copy holds the writer's top-level files only (sources, build scripts,
  tsconfig*.json, NOTES.md, check.log) and none of: the kit's files, ./datalog,
  compiled JavaScript, caches, or subdirectories (all writers' subdirectories are
  compiler output: out/, __pycache__/).
- grade.grade() runs on the writer's directory as left (it copies the sources to
  a fresh temporary directory itself).
- metrics_<py|ts>.metrics() runs on the copy (the lesson of D).
- The split by expected status (43 normal, 37 error) is computed from the .status files.
"""
import csv, json, os, shutil, sys
sys.dont_write_bytecode = True
E, lang, runs = sys.argv[1:4]
sys.path.insert(0, os.path.join(E, "private"))
import grade
metrics = __import__("metrics_py" if lang == "python" else "metrics_ts")
KIT = {"check.sh", "README.md", "SPEC.md", "python-env.sh", "ts-env.sh", "datalog"}
SKIP = (".js", ".pyc", ".map", ".tsbuildinfo")


def flatten(prefix, obj, out):
    if isinstance(obj, dict):
        for k, v in obj.items():
            flatten(prefix + k + ".", v, out)
    elif isinstance(obj, list):
        out[prefix[:-1]] = ";".join(x["name"] if isinstance(x, dict) and "name" in x else str(x) for x in obj)
    else:
        out[prefix[:-1]] = obj


rows, full = [], []
dest_root = os.path.join(E, "runs", "phase1-" + lang)
os.makedirs(dest_root, exist_ok=True)
for d in sorted(os.listdir(runs)):
    p = os.path.join(runs, d)
    if not os.path.isdir(p) or d.startswith("."):
        continue
    dest = os.path.join(dest_root, d)
    shutil.rmtree(dest, ignore_errors=True); os.makedirs(dest)
    for f in sorted(os.listdir(p)):
        fp = os.path.join(p, f)
        if os.path.isfile(fp) and f not in KIT and not f.endswith(SKIP):
            shutil.copy2(fp, os.path.join(dest, f))
    g = grade.grade(p); g.pop("build_output_tail", None)
    m = metrics.metrics(dest)
    exp_ok = {t[:-7] for t in os.listdir(grade.HIDDEN) if t.endswith('.status') and open(os.path.join(grade.HIDDEN, t)).read().strip() == '0'}
    alltests = {t[:-3] for t in os.listdir(grade.HIDDEN) if t.endswith('.dl')}
    failed = {f["name"] for f in g["failed_tests"]}
    row = {"language": lang, "run": d, "arm": d[0]}
    row["passed"] = g["passed"]; row["total"] = g["total"]
    row["passed_normal"] = len(exp_ok - failed); row["total_normal"] = len(exp_ok)
    row["passed_error"] = len((alltests - exp_ok) - failed); row["total_error"] = len(alltests - exp_ok)
    flatten("", {k: v for k, v in g.items() if k not in ("run", "passed", "total")}, row)
    flatten("", {k: v for k, v in m.items() if k != "run"}, row)
    rows.append(row); full.append({"run": d, "grade": g, "metrics": m})
    print("%s %s: %s/%s (normal %d/%d, error %d/%d) build_ok=%s crashed=%s failed=%s" % (lang, d, g["passed"], g["total"], row["passed_normal"], row["total_normal"], row["passed_error"], row["total_error"], g["build_ok"], len(g.get("crashed_tests", [])), sorted(failed)))
cols = []
for r in rows:
    for k in r:
        if k not in cols: cols.append(k)
with open(os.path.join(E, "results-phase1-%s.csv" % lang), "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=cols); w.writeheader(); w.writerows(rows)
json.dump(full, open(os.path.join(E, "analysis", "results-phase1-%s.json" % lang), "w"), indent=1)
