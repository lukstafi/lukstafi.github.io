"""Parts of the Experiment E metrics shared by metrics_py.py and metrics_ts.py.

- source_files(run, exts): files with those extensions under the run directory,
  skipping subdirectories whose names start with '.' or '_' and the directories
  node_modules and __pycache__ (writers' build scratch, caches).  The metrics are
  meant to be run on the copies in E/runs/, which hold only the writer's sources,
  scripts and logs (the lesson of Experiment D, where metrics.py counted sources
  copied into build scratch directories twice).
- log_summary(run): D's check.log summary, plus the crash counts that E's check.sh
  records (crashed tests per full run).
"""
import datetime
import json
import os

SKIP_DIRS = {"node_modules", "__pycache__"}


def source_files(run, exts):
    out = []
    for root, dirs, files in os.walk(run):
        dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS and not d.startswith((".", "_")))
        for f in sorted(files):
            if f.endswith(exts):
                out.append(os.path.join(root, f))
    return out


# check.log, as in D's metrics.py:
# runs: lines of check.log (unparseable lines are counted in bad_lines).
# failed builds: build_status != 0 (or null, i.e. no build script), by error_class.
# runs_with_failing_visible: full-mode runs that built and had failed > 0.
# first_all_pass_index: 1-based index (over all runs) of the first full-mode run
#   with a successful build and failed == 0.
# span_s: seconds from the first to the last run's timestamp.
# Added for E: runs_with_crash: full runs in which at least one visible test ended in an
#   uncaught exception; crashed_tests_total: the number of such test executions;
#   crash_exceptions: the exception names seen, with counts.


def log_summary(run, name="check.log"):
    path = os.path.join(run, name)
    s = {"runs": 0, "runs_full": 0, "runs_types": 0, "bad_lines": 0, "failed_builds": 0,
         "failed_builds_by_class": {"syntax": 0, "unbound": 0, "type": 0, "other": 0},
         "runs_with_failing_visible": 0, "first_all_pass_index": None, "span_s": None,
         "runs_with_crash": 0, "crashed_tests_total": 0, "crash_exceptions": {},
         "first_failed_build": None}
    if not os.path.exists(path):
        return s
    stamps = []
    for line in open(path, encoding="utf-8", errors="replace"):
        if not line.strip():
            continue
        try:
            r = json.loads(line)
        except ValueError:
            s["bad_lines"] += 1
            continue
        s["runs"] += 1
        s["runs_" + ("types" if r.get("mode") == "types" else "full")] += 1
        try:
            stamps.append(datetime.datetime.strptime(r["ts"], "%Y-%m-%dT%H:%M:%SZ"))
        except (KeyError, ValueError):
            pass
        if r.get("build_status") != 0:
            s["failed_builds"] += 1
            cls = r.get("error_class") or "other"
            s["failed_builds_by_class"][cls if cls in s["failed_builds_by_class"] else "other"] += 1
            if s["first_failed_build"] is None:
                s["first_failed_build"] = "#%d %s %s: %s" % (s["runs"], r.get("mode"), cls,
                                                             (r.get("error_line") or "")[:120])
        elif r.get("mode") == "full":
            if r.get("crashed"):
                s["runs_with_crash"] += 1
                s["crashed_tests_total"] += r["crashed"]
                for c in r.get("crashed_tests") or []:
                    e = c.get("exception", "unknown")
                    s["crash_exceptions"][e] = s["crash_exceptions"].get(e, 0) + 1
            if (r.get("failed") or 0) > 0:
                s["runs_with_failing_visible"] += 1
            elif s["first_all_pass_index"] is None:
                s["first_all_pass_index"] = s["runs"]
    if stamps:
        s["span_s"] = int((max(stamps) - min(stamps)).total_seconds())
    return s


def read(path):
    return open(path, encoding="utf-8", errors="replace").read()


def scripts_text(run):
    """Concatenated text of the run's top-level shell scripts other than check.sh."""
    out = {}
    for f in sorted(os.listdir(run)):
        if f.endswith(".sh") and f != "check.sh" and os.path.isfile(os.path.join(run, f)):
            out[f] = read(os.path.join(run, f))
    return out


def dump(obj):
    print(json.dumps(obj, indent=1))
