#!/usr/bin/env python3
"""Tables and tests for RESULTS.md.

Usage: python3 -I stats.py <D>   (prints Markdown)

Mann-Whitney U, two-sided, exact: the permutation distribution of U over all
C(16, 8) = 12870 ways of splitting the 16 observed values into two groups of 8,
with midranks for ties (so it is exact also with ties, conditional on the
observed values).  p = share of splits with |U - 32| >= |U_obs - 32|.
U is computed for arm T as the count of (t, n) pairs with t > n plus half the ties.
"""
import csv, itertools, json, os, statistics, sys
D = sys.argv[1]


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


def num(x):
    if x in (None, "", "None"): return None
    if x in ("True", "False"): return int(x == "True")
    try: return float(x) if "." in str(x) else int(x)
    except ValueError: return x


def fmt(v):
    return "%g" % v if isinstance(v, (int, float)) else str(v)


def row(name, T, N, test=False):
    t = [num(x) for x in T]; n = [num(x) for x in N]
    s = "| %s | %s | %s | %s | %s |" % (name, " ".join(fmt(x) for x in t), " ".join(fmt(x) for x in n),
                                     "%s [%s–%s]" % (fmt(statistics.median(t)), fmt(min(t)), fmt(max(t))),
                                     "%s [%s–%s]" % (fmt(statistics.median(n)), fmt(min(n)), fmt(max(n))))
    if test:
        u, p, h, tot = mw(t, n)
        s += " U=%g, p=%.4f (%d/%d) |" % (u, p, h, tot)
    else:
        s += " |"
    return s


HDR = "| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |\n|---|---|---|---|---|---|"

p1 = {m: {r["run"]: r for r in csv.DictReader(open(os.path.join(D, "results-phase1-%s.csv" % m)))} for m in ("sonnet", "haiku")}
use1 = {(r["model"], r["run"]): r for r in csv.DictReader(open(os.path.join(D, "usage-phase1.csv")))}
Truns = ["T%02d" % i for i in range(1, 9)]; Nruns = ["N%02d" % i for i in range(1, 9)]

for m in ("sonnet", "haiku"):
    R = p1[m]
    print("\n### Phase 1, %s writers\n" % m)
    print(HDR)
    g = lambda k: ([R[r][k] for r in Truns], [R[r][k] for r in Nruns])
    print(row("H1 hidden passed /80", *g("passed"), test=True))
    print(row("H1 normal-output tests /43", *g("passed_normal"), test=True))
    print(row("H1 error tests /37", *g("passed_error"), test=True))
    print(row("H2 runs with failing visible tests", *g("log.runs_with_failing_visible"), test=True))
    for k, lab in [("log.runs", "check runs, total"), ("log.runs_types", "--types runs"), ("log.runs_full", "full runs"),
                   ("log.failed_builds", "failed builds"), ("log.failed_builds_by_class.syntax", "  syntax"),
                   ("log.failed_builds_by_class.unbound", "  unbound"), ("log.failed_builds_by_class.type", "  type"),
                   ("log.failed_builds_by_class.other", "  other"), ("log.first_all_pass_index", "first all-pass run index"),
                   ("log.span_s", "span of check runs, s"),
                   ("ml_files", "H3 .ml files"), ("mli_files", "H3 .mli files"), ("loc", "H3 code lines (.ml)"), ("loc_mli", "H3 interface lines (.mli)"),
                   ("type_decls", "H3 type declarations"), ("variant_constructors", "H3 constructors"), ("record_fields", "H3 record fields"),
                   ("error_variant", "H3 error variant (1=yes, heuristic)"), ("uses_result", "H3 uses result/Ok/Error"),
                   ("exceptions_declared", "H3 exceptions declared"), ("error_exception_categories", "H3 error categories named in exceptions"),
                   ("failwith", "H3 failwith"), ("raise", "H3 raise"), ("try", "H3 try"), ("assert_false", "H3 assert false"),
                   ("hashtbl_find_raising", "H3 Hashtbl.find"), ("other_raising", "H3 other raising stdlib calls"),
                   ("ref", "H3 ref"), ("mutable", "H3 mutable"), ("for_loops", "H3 for"), ("while_loops", "H3 while"),
                   ("poly_compare", "H3 polymorphic compare (heuristic)")]:
        print(row(lab, *g(k)))
    tok = ([use1[(m, r)]["tokens"] for r in Truns], [use1[(m, r)]["tokens"] for r in Nruns])
    dur = ([use1[(m, r)]["duration_ms"] for r in Truns], [use1[(m, r)]["duration_ms"] for r in Nruns])
    tu = ([use1[(m, r)]["tool_uses"] for r in Truns], [use1[(m, r)]["tool_uses"] for r in Nruns])
    print(row("H4 tokens", *tok)); print(row("H4 duration, ms", *dur)); print(row("tool uses", *tu))
    print("\nterm_repr heuristic: T " + " ".join(R[r]["term_repr"] for r in Truns) + "; N " + " ".join(R[r]["term_repr"] for r in Nruns))

mp = {r["code"]: r for r in csv.DictReader(open(os.path.join(D, "private2", "mapping.csv")))}
use2 = {(r["extender_model"], r["code"]): r for r in csv.DictReader(open(os.path.join(D, "usage-phase2.csv")))}
for m in ("haiku", "sonnet"):
    R = {r["code"]: r for r in csv.DictReader(open(os.path.join(D, "results-phase2-%s.csv" % m)))}
    byorig = {r["orig_run"]: r for r in R.values()}
    code_of = {mp[c]["original_run"].split("/")[1]: c for c in mp}
    print("\n### Phase 2, %s extenders (columns: original writer's run T01..T08, N01..N08)\n" % m)
    print("codes: T " + " ".join(code_of[r] for r in Truns) + "; N " + " ".join(code_of[r] for r in Nruns) + "\n")
    print(HDR)
    g = lambda k: ([byorig[r][k] for r in Truns], [byorig[r][k] for r in Nruns])
    print(row("H5 hidden2 passed /172", *g("passed"), test=True))
    print(row("H5 new tests /92", *g("by_kind.new.passed"), test=True))
    print(row("H5 regression tests /80", *g("by_kind.regression.passed"), test=True))
    print(row("new, status 0 /49", *g("by_kind_status.new_status0.passed")))
    print(row("new, status 1 /43", *g("by_kind_status.new_status1.passed")))
    print(row("H6 runs with failing visible tests", *g("log.runs_with_failing_visible"), test=True))
    for k, lab in [("log.runs", "check runs, total"), ("log.runs_types", "--types runs"), ("log.failed_builds", "failed builds"),
                   ("log.first_all_pass_index", "first all-pass run index"),
                   ("lines_added", "lines added (diff)"), ("lines_removed", "lines removed (diff)"),
                   ("files_changed", "source files changed"), ("files_new", "source files added"),
                   ("types_changed", "type definitions changed (1=yes)"), ("constructors_added", "constructors added"),
                   ("type_decls", "type declarations after"), ("variant_constructors", "constructors after"),
                   ("failwith", "failwith after"), ("raise", "raise after"), ("loc", "code lines after")]:
        print(row(lab, *g(k)))
    tok = ([use2[(m, code_of[r])]["tokens"] for r in Truns], [use2[(m, code_of[r])]["tokens"] for r in Nruns])
    dur = ([use2[(m, code_of[r])]["duration_ms"] for r in Truns], [use2[(m, code_of[r])]["duration_ms"] for r in Nruns])
    tu = ([use2[(m, code_of[r])]["tool_uses"] for r in Truns], [use2[(m, code_of[r])]["tool_uses"] for r in Nruns])
    print(row("tokens", *tok)); print(row("duration, ms", *dur)); print(row("tool uses", *tu))
    print("\nfirst failed build: " + "; ".join("%s(%s) #%s %s: %s" % (r["code"], r["orig_run"], r["first_failed_build_index"], r["first_failed_build_class"], r["first_failed_build_line"]) for r in R.values() if r["first_failed_build_class"]))
    print("\nfailed tests: " + "; ".join("%s(%s): %s" % (r["code"], r["orig_run"], r["failed_tests"]) for r in R.values() if r["failed_tests"]))
