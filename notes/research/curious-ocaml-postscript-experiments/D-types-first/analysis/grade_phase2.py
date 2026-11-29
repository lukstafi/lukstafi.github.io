#!/usr/bin/env python3
"""Phase 2 grading driver (orchestrator's script).

Usage: python3 -I grade_phase2.py <D> <runs-dir> <model>
  <runs-dir>: S/dl-ext-<model> (the extenders' directories, P01..P16)
Writes D/results-phase2-<model>.csv and D/analysis/results-phase2-<model>.json.

Per run:
- grade2.grade() on the extender's directory (hidden2 suite, 172 tests);
- metrics.metrics() on the copy of top-level sources and check.log in
  D/runs/phase2-<model>/<code> (scratch subdirectories excluded, as in phase 1);
- lines added/removed: `diff` of the concatenated top-level OCaml sources
  (*.ml, *.mli, sorted by name) of phase 1 (D/runs/phase1-sonnet/<orig>) and
  phase 2, counted as lines starting with '>' and '<' in plain `diff` output;
  also per-file, and number of files changed/added;
- types_changed: the set of (module, type name), (module, constructor) and
  (module, record field) found by metrics.declarations() differs between
  phase 1 and phase 2; also the number of added constructors;
- check.log summary (metrics.log_summary) and: first failed build's
  error_class and error_line, index of the first failed build.
"""
import csv, json, os, subprocess, sys, tempfile
sys.dont_write_bytecode = True
D, runs, model = sys.argv[1:4]
sys.path.insert(0, os.path.join(D, "private2")); sys.path.insert(0, os.path.join(D, "private"))
import grade2, metrics
from summarize import flatten

mapping = {r["code"]: r for r in csv.DictReader(open(os.path.join(D, "private2", "mapping.csv")))}


def sources(d):
    return sorted(f for f in os.listdir(d) if f.endswith((".ml", ".mli", ".mll", ".mly")))


def decls(d):
    out = set()
    for f in sources(d):
        if not f.endswith((".ml", ".mli")):
            continue
        code, _ = metrics.strip(open(os.path.join(d, f), encoding="utf-8", errors="replace").read())
        t, c, fl = metrics.declarations(metrics.tokens(code))
        mod = os.path.splitext(f)[0]
        out |= {("type", mod, x) for x in t} | {("ctor", mod, x) for x in c} | {("field", mod, x) for x in fl}
    return out


def difflines(a, b):
    p = subprocess.run(["diff", a, b], capture_output=True, text=True)
    lines = p.stdout.splitlines()
    return sum(l.startswith(">") for l in lines), sum(l.startswith("<") for l in lines)


rows, full = [], []
for code in sorted(os.listdir(runs)):
    p = os.path.join(runs, code)
    if not os.path.isdir(p) or not code.startswith("P"):
        continue
    orig = mapping[code]["original_run"].split("/")[1]
    before = os.path.join(D, "runs", "phase1-sonnet", orig)
    after = os.path.join(D, "runs", "phase2-" + model, code)
    g = grade2.grade(p); g.pop("build_output_tail", None)
    m = metrics.metrics(after)
    # diff
    added = removed = 0; changed_files = []; new_files = []
    for f in sorted(set(sources(before)) | set(sources(after))):
        a = os.path.join(before, f); b = os.path.join(after, f)
        if not os.path.exists(a):
            new_files.append(f); a = "/dev/null"
        if not os.path.exists(b):
            b = "/dev/null"
        ad, rm = difflines(a, b)
        if ad or rm:
            changed_files.append(f)
        added += ad; removed += rm
    d0, d1 = decls(before), decls(after)
    ctor_added = len({x for x in d1 - d0 if x[0] == "ctor"})
    # check.log extras
    first_fail = None
    log = [json.loads(l) for l in open(os.path.join(p, "check.log")) if l.strip()] if os.path.exists(os.path.join(p, "check.log")) else []
    for i, r in enumerate(log, 1):
        if r.get("build_status") != 0:
            first_fail = {"index": i, "mode": r.get("mode"), "error_class": r.get("error_class"), "error_line": r.get("error_line")}
            break
    ext = {"orig_run": orig, "orig_arm": orig[0], "lines_added": added, "lines_removed": removed,
           "files_changed": len(changed_files), "files_new": len(new_files), "changed_files": changed_files,
           "types_changed": d0 != d1, "decls_added": len(d1 - d0), "decls_removed": len(d0 - d1),
           "constructors_added": ctor_added,
           "first_failed_build_index": first_fail and first_fail["index"],
           "first_failed_build_class": first_fail and first_fail["error_class"],
           "first_failed_build_line": first_fail and first_fail["error_line"]}
    row = {"code": code, "model": model}
    row.update({k: (";".join(v) if isinstance(v, list) else v) for k, v in ext.items()})
    flatten("", {k: v for k, v in g.items() if k != "run"}, row)
    flatten("", {k: v for k, v in m.items() if k != "run"}, row)
    rows.append(row); full.append({"code": code, "ext": ext, "grade": g, "metrics": m})
    print("%s(%s): %d/172 new %d/92 reg %d/80 +%d -%d types_changed=%s ctor+%d firstfail=%s" % (
        code, orig, g["passed"], g["by_kind"]["new"]["passed"], g["by_kind"]["regression"]["passed"],
        added, removed, d0 != d1, ctor_added, first_fail and first_fail["error_class"]))
cols = []
for r in rows:
    for k in r:
        if k not in cols:
            cols.append(k)
with open(os.path.join(D, "results-phase2-%s.csv" % model), "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=cols); w.writeheader(); w.writerows(rows)
json.dump(full, open(os.path.join(D, "analysis", "results-phase2-%s.json" % model), "w"), indent=1)
