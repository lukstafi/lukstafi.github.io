#!/usr/bin/env python3
"""Grade one run against the hidden tests.

Usage: python3 -I grade.py <run-dir>

Copies the run's sources (not its ./datalog, check.log or build products) into a
fresh temporary directory, runs its build.sh there (10-minute limit), then runs
every hidden test with a 5-second limit.  A test passes when stdout is
byte-identical to NAME.expected and the exit status equals NAME.status.
Prints one JSON object.  The run directory is never modified.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
HIDDEN = os.path.join(HERE, "hidden")
PREFIX_CATEGORY = {"lex": "lex", "rec": "recursion", "neg": "negation", "cmp": "comparison",
                   "uns": "unsafe", "ar": "arity", "pr": "priority", "st": "stratification",
                   "out": "output", "big": "big"}
SKIP_EXT = (".cmi", ".cmo", ".cmx", ".cmt", ".cmti", ".o", ".a", ".cma", ".cmxa", ".exe")
# Experiment E: compiled or cached Python and TypeScript output is also left out.
SKIP_EXT += (".pyc", ".pyo", ".js", ".mjs", ".cjs", ".map", ".tsbuildinfo")
SKIP_DIRS = ("_build", ".git", "__pycache__", ".mypy_cache", "node_modules")


def category(name):
    return PREFIX_CATEGORY.get(name.split("-", 1)[0], "other")


def crash_of(stderr):
    """Experiment E: name of an uncaught exception reported on stderr, else None.
    Python: a traceback; Node: a stack ("    at ...") ending with "Node.js vNN"."""
    if "Traceback (most recent call last):" in stderr:
        names = re.findall(r"^([A-Za-z_][\w.]*(?:Error|Exception|Exit|Interrupt))\b", stderr, re.M)
        return names[-1] if names else "unknown"
    if re.search(r"^Node\.js v\d", stderr, re.M) and re.search(r"^\s+at ", stderr, re.M):
        lines = stderr.splitlines()
        i = next(k for k, l in enumerate(lines) if re.match(r"^\s+at ", l))
        for l in reversed(lines[:i]):
            m = re.match(r"^([A-Za-z_$][\w$]*)(?: \[[\w_]+\])?: ", l)
            if m:
                return m.group(1)
        return "unknown"
    return None


def copy_run(src, dst):
    for root, dirs, files in os.walk(src):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        rel = os.path.relpath(root, src)
        os.makedirs(os.path.join(dst, rel), exist_ok=True)
        for f in files:
            if f in ("datalog", "check.log") or f.endswith(SKIP_EXT):
                continue
            shutil.copy2(os.path.join(root, f), os.path.join(dst, rel, f))


def grade(run_dir, timeout=5.0):
    run_dir = os.path.abspath(run_dir)
    res = {"run": os.path.basename(run_dir.rstrip("/")), "build_ok": False, "build_status": None,
           "build_output_tail": None, "passed": 0, "failed": 0, "total": 0,
           "failed_tests": [], "by_category": {}}
    tests = sorted(f[:-3] for f in os.listdir(HIDDEN) if f.endswith(".dl"))
    res["total"] = len(tests)
    for t in tests:
        c = res["by_category"].setdefault(category(t), {"passed": 0, "total": 0})
        c["total"] += 1
    work = tempfile.mkdtemp(prefix="dlgrade-")
    try:
        copy_run(run_dir, work)
        if os.path.exists(os.path.join(work, "build.sh")):
            try:
                p = subprocess.run(["bash", "build.sh"], cwd=work, capture_output=True, text=True,
                                   timeout=600, stdin=subprocess.DEVNULL)
                res["build_status"] = p.returncode
                res["build_output_tail"] = (p.stdout + p.stderr)[-500:]
            except subprocess.TimeoutExpired:
                res["build_status"] = "timeout"
        exe = os.path.join(work, "datalog")
        res["build_ok"] = res["build_status"] == 0 and os.access(exe, os.X_OK)
        for t in tests:
            base = os.path.join(HIDDEN, t)
            with open(base + ".dl", "rb") as f:
                prog = f.read()
            with open(base + ".expected", "rb") as f:
                exp = f.read()
            with open(base + ".status") as f:
                exp_st = int(f.read().strip())
            ok, why = False, "no binary"
            last_stderr = ""
            if res["build_ok"]:
                try:
                    p = subprocess.run([exe], input=prog, capture_output=True, timeout=timeout,
                                       cwd=work)
                    last_stderr = p.stderr.decode("utf-8", "replace")
                    crash = crash_of(p.stderr.decode("utf-8", "replace"))
                    if crash:
                        res.setdefault("crashed_tests", []).append({"name": t, "exception": crash})
                    if p.stdout != exp:
                        why = "output"
                    elif p.returncode != exp_st:
                        why = "status %d" % p.returncode
                    else:
                        ok = True
                except subprocess.TimeoutExpired:
                    why = "timeout"
            if ok:
                res["passed"] += 1
                res["by_category"][category(t)]["passed"] += 1
            else:
                res["failed"] += 1
                res["failed_tests"].append({"name": t, "category": category(t), "reason": why,
                                            "stderr_tail": last_stderr[-400:]})
    finally:
        shutil.rmtree(work, ignore_errors=True)
    return res


if __name__ == "__main__":
    print(json.dumps(grade(sys.argv[1]), indent=1))
