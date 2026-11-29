#!/usr/bin/env python3
"""Phase 2 grading driver (orchestrator's script, Experiment E), after D's.

Usage: TMPDIR=<S>/expE-gradetmp python3 -I grade_phase2.py <E> <lang> <ext-dir>
  <ext-dir>: S/py-ext or S/ts-ext (P01..P16).
Writes E/results-phase2-<lang>.csv and E/analysis/results-phase2-<lang>.json, after
copying each extender's own files to E/runs/phase2-<lang>/<code>/ (top-level files
only, no kit files, no ./datalog, no compiled JavaScript, no caches; check.log and
check-phase1.log kept).

Per run:
- grade2.grade() on the extender's directory (172 tests);
- metrics on the copy;
- lines added/removed: plain `diff` of each top-level source file (.py or .ts) of
  the phase 1 copy (E/runs/phase1-<lang>/<orig>) against the phase 2 copy, counting
  lines starting with '>' and '<'; files changed and added;
- declarations: a set of (kind, owner, name) facts --
    Python: ("class", C), ("field", C, f), ("enum_member", C, m), ("alias_member", A, m);
    TypeScript: ("alias_member", A, member text), ("iface_prop", I, p), ("enum_member", E, m),
      ("class", C);
  types_changed = the sets differ; members_added = number of added alias/enum members
  and classes.  Which type got the member, and whether a string or tuple case was added
  instead, is read by hand (RESULTS.md).
"""
import csv, json, os, re, shutil, subprocess, sys
sys.dont_write_bytecode = True
E, lang, runs = sys.argv[1:4]
sys.path.insert(0, os.path.join(E, "private"))
import grade2
metrics = __import__("metrics_py" if lang == "python" else "metrics_ts")
EXT = ".py" if lang == "python" else ".ts"
KIT = {"check.sh", "README.md", "SPEC.md", "README-EXT.md", "SPEC-EXT.md", "python-env.sh",
       "ts-env.sh", "datalog"}
SKIP = (".js", ".pyc", ".map", ".tsbuildinfo")
mapping = {r["code"]: r for r in csv.DictReader(open(os.path.join(E, "private", "mapping-%s.csv" % lang)))}


def flatten(prefix, obj, out):
    if isinstance(obj, dict):
        for k, v in obj.items():
            flatten(prefix + k + ".", v, out)
    elif isinstance(obj, list):
        out[prefix[:-1]] = ";".join(x["name"] if isinstance(x, dict) and "name" in x else str(x) for x in obj)
    else:
        out[prefix[:-1]] = obj


def sources(d):
    return sorted(f for f in os.listdir(d) if f.endswith(EXT))


def decls(d):
    out = set()
    if lang == "python":
        import ast
        trees = []
        for f in sources(d):
            try:
                trees.append((f, ast.parse(open(os.path.join(d, f)).read())))
            except SyntaxError:
                pass
        classes, aliases = metrics.analyse(trees)
        for c in classes:
            out.add(("class", c["name"]))
            out |= {("field", c["name"], x) for x in c["fields"]}
            out |= {("enum_member", c["name"], x) for x in c["members"]}
        for a in aliases:
            out |= {("alias_member", a["name"], m) for m in a["members"]}
    else:
        for f in sources(d):
            code, strings, _ = metrics.strip(open(os.path.join(d, f)).read())
            al, ifs, ens, cls = metrics.declarations(code, strings)
            for a in al:
                for m in a["members"]:
                    m2 = re.sub(r"'S(\d+)'|\"S(\d+)\"", lambda g: '"%s"' % strings[int(g.group(1) or g.group(2))], m)
                    out.add(("alias_member", a["name"], re.sub(r"\s+", " ", m2)))
            for i in ifs:
                for p in re.findall(r"(?:readonly\s+)?([A-Za-z_$][\w$]*)\??\s*:", i["body"]):
                    out.add(("iface_prop", i["name"], p))
            for e in ens:
                out |= {("enum_member", e["name"], m) for m in e["members"]}
            out |= {("class", c["name"]) for c in cls}
    return out


def difflines(a, b):
    p = subprocess.run(["diff", a, b], capture_output=True, text=True)
    lines = p.stdout.splitlines()
    return sum(l.startswith(">") for l in lines), sum(l.startswith("<") for l in lines)


rows, full = [], []
dest_root = os.path.join(E, "runs", "phase2-" + lang)
os.makedirs(dest_root, exist_ok=True)
for code in sorted(os.listdir(runs)):
    p = os.path.join(runs, code)
    if not os.path.isdir(p) or not code.startswith("P"):
        continue
    orig = mapping[code]["original_run"].split("/")[1]
    before = os.path.join(E, "runs", "phase1-" + lang, orig)
    after = os.path.join(dest_root, code)
    shutil.rmtree(after, ignore_errors=True); os.makedirs(after)
    for f in sorted(os.listdir(p)):
        fp = os.path.join(p, f)
        if os.path.isfile(fp) and f not in KIT and not f.endswith(SKIP):
            shutil.copy2(fp, os.path.join(after, f))
    g = grade2.grade(p); g.pop("build_output_tail", None)
    m = metrics.metrics(after)
    added = removed = 0; changed, new = [], []
    for f in sorted(set(sources(before)) | set(sources(after))):
        a = os.path.join(before, f); b = os.path.join(after, f)
        if not os.path.exists(a):
            new.append(f); a = "/dev/null"
        if not os.path.exists(b):
            b = "/dev/null"
        ad, rm = difflines(a, b)
        if ad or rm:
            changed.append(f)
        added += ad; removed += rm
    d0, d1 = decls(before), decls(after)
    plus = sorted(d1 - d0)
    ext = {"orig_run": orig, "orig_arm": orig[0], "lines_added": added, "lines_removed": removed,
           "files_changed": len(changed), "files_new": len(new), "changed_files": changed,
           "types_changed": d0 != d1, "decls_added": len(d1 - d0), "decls_removed": len(d0 - d1),
           "members_added": len([x for x in plus if x[0] in ("alias_member", "enum_member", "class")]),
           "decls_added_list": ["/".join(x) for x in plus]}
    row = {"language": lang, "code": code}
    row.update({k: (";".join(v) if isinstance(v, list) else v) for k, v in ext.items()})
    flatten("", {k: v for k, v in g.items() if k != "run"}, row)
    flatten("", {k: v for k, v in m.items() if k != "run"}, row)
    rows.append(row); full.append({"code": code, "ext": ext, "grade": g, "metrics": m})
    print("%s %s(%s): %d/172 new %d/92 reg %d/80 +%d -%d files=%d types_changed=%s +decl %d crashed=%d failed=%s" % (
        lang, code, orig, g["passed"], g["by_kind"]["new"]["passed"], g["by_kind"]["regression"]["passed"],
        added, removed, len(changed), d0 != d1, len(d1 - d0), len(g.get("crashed_tests", [])),
        [f["name"] for f in g["failed_tests"]]))
cols = []
for r in rows:
    for k in r:
        if k not in cols:
            cols.append(k)
with open(os.path.join(E, "results-phase2-%s.csv" % lang), "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=cols); w.writeheader(); w.writerows(rows)
json.dump(full, open(os.path.join(E, "analysis", "results-phase2-%s.json" % lang), "w"), indent=1)
