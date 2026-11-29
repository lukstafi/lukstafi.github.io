#!/usr/bin/env python3
"""Tables and tests for E/RESULTS.md (Appendix A).

Usage: python3 -I stats.py <E>   (prints Markdown)

Mann-Whitney U, two-sided, exact, as in D's analysis/stats.py: the permutation
distribution of U over all C(16, 8) = 12870 splits of the 16 observed values, midranks
for ties; p = share of splits with |U - 32| >= |U_obs - 32|; U computed for arm T.
Fisher's exact test, two-sided: sum of hypergeometric probabilities of all 2x2 tables
with the observed margins that are no more probable than the observed table.
"""
import csv, itertools, json, math, os, statistics, sys
E = sys.argv[1]


def U(a, b):
    return sum((x > y) + 0.5 * (x == y) for x in a for y in b)


def mw(a, b):
    allv = a + b; n1 = len(a); mu = n1 * len(b) / 2
    obs = abs(U(a, b) - mu); hit = tot = 0
    for idx in itertools.combinations(range(len(allv)), n1):
        s = set(idx)
        g1 = [allv[i] for i in idx]; g2 = [allv[i] for i in range(len(allv)) if i not in s]
        tot += 1
        if abs(U(g1, g2) - mu) >= obs - 1e-9:
            hit += 1
    return U(a, b), hit / tot, hit, tot


def fisher(a, b, c, d):
    """Two-sided Fisher exact p for [[a, b], [c, d]]."""
    r1, r2, c1, n = a + b, c + d, a + c, a + b + c + d
    def pr(x):
        return math.comb(r1, x) * math.comb(r2, c1 - x) / math.comb(n, c1)
    p0 = pr(a)
    lo, hi = max(0, c1 - r2), min(r1, c1)
    return sum(pr(x) for x in range(lo, hi + 1) if pr(x) <= p0 * (1 + 1e-9))


def fmt(v):
    if isinstance(v, float) and v.is_integer():
        v = int(v)
    return "%g" % v if isinstance(v, (int, float)) else str(v)


def row(name, t, n, test=False):
    s = "| %s | %s | %s | %s [%s–%s] | %s [%s–%s] |" % (
        name, " ".join(fmt(x) for x in t), " ".join(fmt(x) for x in n),
        fmt(statistics.median(t)), fmt(min(t)), fmt(max(t)),
        fmt(statistics.median(n)), fmt(min(n)), fmt(max(n)))
    if test:
        u, p, h, tot = mw(t, n)
        s += " U=%g, p=%.4f (%d/%d) |" % (u, p, h, tot)
    else:
        s += " |"
    return s


HDR = ("| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |\n"
       "|---|---|---|---|---|---|")
T = ["T%02d" % i for i in range(1, 9)]; N = ["N%02d" % i for i in range(1, 9)]
u1 = {(r["language"], r["run"]): r for r in csv.DictReader(open(os.path.join(E, "usage-phase1.csv")))}
u2 = {(r["language"], r["original_run"]): r for r in csv.DictReader(open(os.path.join(E, "usage-phase2.csv")))}
below = {}
for lang in ("python", "typescript"):
    r1 = {x["run"]: x for x in json.load(open(os.path.join(E, "analysis", "results-phase1-%s.json" % lang)))}
    r2 = {x["ext"]["orig_run"]: x for x in json.load(open(os.path.join(E, "analysis", "results-phase2-%s.json" % lang)))}
    print("\n### Phase 1, %s writers\n" % lang)
    print(HDR)
    g = lambda run, f: f(r1[run])
    def both(f):
        return [f(r1[r]) for r in T], [f(r1[r]) for r in N]
    hid = lambda r: r["grade"]["passed"]
    fails = lambda r: {x["name"] for x in r["grade"]["failed_tests"]}
    st0 = {t[:-7] for t in os.listdir(os.path.join(E, "private", "hidden")) if t.endswith(".status")
           and open(os.path.join(E, "private", "hidden", t)).read().strip() == "0"}
    print(row("E1 hidden passed /80", *both(hid), test=True))
    print(row("normal-output tests /43", *both(lambda r: 43 - len(fails(r) & st0))))
    print(row("error tests /37", *both(lambda r: 37 - len(fails(r) - st0))))
    print(row("hidden tests ending in an uncaught exception", *both(lambda r: len(r["grade"].get("crashed_tests", [])))))
    L = lambda k: (lambda r: r["metrics"]["log"][k])
    for k in ("runs", "runs_types", "runs_full", "failed_builds", "runs_with_failing_visible", "runs_with_crash", "first_all_pass_index", "span_s"):
        print(row("check.log " + k, *both(L(k))))
    for c in ("syntax", "unbound", "type", "other"):
        print(row("  failed builds, " + c, *both(lambda r, c=c: r["metrics"]["log"]["failed_builds_by_class"][c])))
    M = lambda k: (lambda r: r["metrics"][k])
    files = "py_files" if lang == "python" else "ts_files"
    for k in [files, "loc", "type_decls"] + (["classes", "type_aliases", "enum_members", "class_fields", "match_statements", "assert_never", "isinstance", "raise", "try", "any", "type_ignore", "cast", "functions", "functions_fully_annotated"] if lang == "python"
              else ["type_aliases", "interfaces", "enums", "classes", "union_members", "switch", "never", "throw", "try", "any", "as_assertions", "non_null", "ts_ignore", "ts_expect_error", "Map", "Set"]):
        print(row(k, *both(M(k))))
    if lang == "python":
        print(row("mypy invoked by a build script (1=yes)", *both(lambda r: int(bool(r["metrics"]["mypy_in"])))))
        print(row("mypy --strict (1=yes)", *both(lambda r: int(r["metrics"]["mypy_strict"]))))
    else:
        print(row("strict effective (1=yes)", *both(lambda r: int(r["metrics"]["strict_effective"]))))
    print(row("E7 tokens", [int(u1[(lang, r)]["tokens"]) for r in T], [int(u1[(lang, r)]["tokens"]) for r in N]))
    print(row("E7 duration, ms", [int(u1[(lang, r)]["duration_ms"]) for r in T], [int(u1[(lang, r)]["duration_ms"]) for r in N]))
    print(row("tool uses", [int(u1[(lang, r)]["tool_uses"]) for r in T], [int(u1[(lang, r)]["tool_uses"]) for r in N]))
    print("\nheuristic term_repr: T %s; N %s" % (" / ".join(r1[r]["metrics"]["term_repr"] for r in T), " / ".join(r1[r]["metrics"]["term_repr"] for r in N)))
    print("\nheuristic error_repr: T %s; N %s" % (" / ".join(r1[r]["metrics"]["error_repr"] for r in T), " / ".join(r1[r]["metrics"]["error_repr"] for r in N)))

    print("\n### Phase 2, %s extenders (columns: original writer's run T01..T08, N01..N08)\n" % lang)
    print("codes: T %s; N %s\n" % (" ".join(r2[r]["code"] for r in T), " ".join(r2[r]["code"] for r in N)))
    print(HDR)
    def both2(f):
        return [f(r2[r]) for r in T], [f(r2[r]) for r in N]
    print(row("E2 hidden2 passed /172", *both2(lambda r: r["grade"]["passed"]), test=True))
    print(row("new tests /92", *both2(lambda r: r["grade"]["by_kind"]["new"]["passed"])))
    print(row("regression tests /80", *both2(lambda r: r["grade"]["by_kind"]["regression"]["passed"])))
    print(row("hidden tests ending in an uncaught exception", *both2(lambda r: len(r["grade"].get("crashed_tests", [])))))
    for k in ("runs", "runs_types", "failed_builds", "runs_with_failing_visible", "runs_with_crash"):
        print(row("check.log " + k, *both2(lambda r, k=k: r["metrics"]["log"][k])))
    for k in ("lines_added", "lines_removed", "files_changed", "files_new", "decls_added"):
        print(row(k, *both2(lambda r, k=k: r["ext"][k])))
    print(row("type definitions changed (1=yes)", *both2(lambda r: int(r["ext"]["types_changed"]))))
    for k in ("loc", "type_decls", "any"):
        print(row(k + " after", *both2(lambda r, k=k: r["metrics"][k])))
    if lang == "typescript":
        for k in ("as_assertions", "non_null"):
            print(row(k + " after", *both2(lambda r, k=k: r["metrics"][k])))
    else:
        for k in ("type_ignore", "cast"):
            print(row(k + " after", *both2(lambda r, k=k: r["metrics"][k])))
    print(row("tokens", [int(u2[(lang, r)]["tokens"]) for r in T], [int(u2[(lang, r)]["tokens"]) for r in N]))
    print(row("duration, ms", [int(u2[(lang, r)]["duration_ms"]) for r in T], [int(u2[(lang, r)]["duration_ms"]) for r in N]))
    print(row("tool uses", [int(u2[(lang, r)]["tool_uses"]) for r in T], [int(u2[(lang, r)]["tool_uses"]) for r in N]))
    print("\nfailed tests: " + "; ".join("%s(%s): %s" % (r2[r]["code"], r, ";".join(x["name"] for x in r2[r]["grade"]["failed_tests"]))
                                       for r in T + N if r2[r]["grade"]["failed_tests"]))
    below[lang] = (sum(r1[r]["grade"]["passed"] < 80 for r in T + N), sum(r2[r]["grade"]["passed"] < 172 for r in T + N))
    print("\npooled: %d of 16 below 80 in phase 1; %d of 16 below 172 in phase 2" % below[lang])
    for ph, key in ((1, "tokens"), (1, "duration_ms"), (2, "tokens"), (2, "duration_ms")):
        u = u1 if ph == 1 else u2
        vals = [int(u[(lang, r)][key]) for r in T + N]
        print("phase %d %s: total %d, median %g" % (ph, key, sum(vals), statistics.median(vals)))

print("\n### Across languages (Fisher's exact test, two-sided; OCaml = D's sixteen Sonnet runs: 2 of 16 below 80, 2 of 16 below 172)\n")
for lang in ("python", "typescript"):
    b1, b2 = below[lang]
    print("- %s phase 2: %d/16 against OCaml 2/16, p=%.4f" % (lang, b2, fisher(b2, 16 - b2, 2, 14)))
    print("- %s phase 1 (exploratory): %d/16 against OCaml 2/16, p=%.4f" % (lang, b1, fisher(b1, 16 - b1, 2, 14)))
