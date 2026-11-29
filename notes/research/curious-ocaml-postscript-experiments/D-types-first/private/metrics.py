#!/usr/bin/env python3
"""Static measures of one run's OCaml sources, plus a summary of its check.log.

Usage: python3 -I metrics.py <run-dir>      (prints one JSON object)

Every measure is a text heuristic over the sources; none uses the compiler.
The heuristics are stated where they are computed.  Known limits are listed in
private/KIT-NOTES.md.
"""
import datetime
import json
import os
import re
import sys

# ------------------------------------------------------------------ files
# Sources: *.ml and *.mli anywhere under the run directory except _build/.
# Generated files are excluded: X.ml when X.mll exists (ocamllex output), and
# X.ml and X.mli when X.mly exists (ocamylacc output).  The .mll/.mly files
# themselves are not measured (they are not OCaml source).


def source_files(run):
    out = []
    for root, dirs, files in os.walk(run):
        dirs[:] = [d for d in dirs if d not in ("_build", ".git")]
        fs = set(files)
        for f in sorted(files):
            stem, ext = os.path.splitext(f)
            if ext not in (".ml", ".mli"):
                continue
            if ext == ".ml" and (stem + ".mll") in fs:
                continue
            if stem + ".mly" in fs:
                continue
            out.append(os.path.join(root, f))
    return out


# ------------------------------------------------------------------ lexing
# strip(text) returns two versions of the text:
#   code_only:  comments removed (nested (* *) handled), string and quoted-string
#               literal contents replaced by nothing ("" / {||}), char literals by 'c'.
#   with_strings: comments removed, strings kept (for counting code lines).
# Char literals: ' followed by one char and ', or by a backslash escape up to the
# next '.  A ' not matching these is a type variable or a primed name.


def strip(text):
    code, keep = [], []
    i, n, depth = 0, len(text), 0
    while i < n:
        c = text[i]
        if depth == 0 and c == '"':
            j = i + 1
            while j < n and text[j] != '"':
                j += 2 if text[j] == "\\" else 1
            keep.append(text[i:j + 1])
            code.append('""' + "\n" * text[i:j + 1].count("\n"))
            i = j + 1
            continue
        if depth == 0 and c == "{":
            m = re.match(r"\{([a-z_]*)\|", text[i:])
            if m:
                end = text.find("|" + m.group(1) + "}", i + m.end())
                end = n if end < 0 else end + len(m.group(1)) + 2
                keep.append(text[i:end])
                code.append("{||}" + "\n" * text[i:end].count("\n"))
                i = end
                continue
        if depth == 0 and c == "'":
            if i + 2 < n and text[i + 1] != "\\" and text[i + 2] == "'":
                keep.append(text[i:i + 3]); code.append("'c'"); i += 3; continue
            if i + 1 < n and text[i + 1] == "\\":
                j = text.find("'", i + 2)
                if 0 < j < i + 8:
                    keep.append(text[i:j + 1]); code.append("'c'"); i = j + 1; continue
        if text.startswith("(*", i) and not text.startswith("(*)", i):
            depth += 1
            i += 2
            continue
        if depth > 0 and text.startswith("*)", i):
            depth -= 1
            i += 2
            continue
        if depth > 0:
            if c == "\n":
                code.append("\n"); keep.append("\n")
            elif c == '"':  # strings inside comments are lexed by OCaml too
                j = i + 1
                while j < n and text[j] != '"':
                    j += 2 if text[j] == "\\" else 1
                nl = text[i:j + 1].count("\n")
                code.append("\n" * nl); keep.append("\n" * nl)
                i = j + 1
                continue
            i += 1
            continue
        code.append(c); keep.append(c)
        i += 1
    return "".join(code), "".join(keep)


TOKEN = re.compile(r"[A-Za-z_][A-Za-z0-9_']*|`[A-Za-z_][A-Za-z0-9_']*|->|:=|::|<-|!=|[{}()\[\]|=:;.,*]|;;|\S")


def tokens(code):
    return TOKEN.findall(code)


# ------------------------------------------------------------------ declarations
# Type declarations: a `type` token that is not preceded by `module` (module type)
# or `(` (locally abstract type, `fun (type a)`), and every `and` that follows
# while still inside the type group.  The group ends at let, val, external,
# exception, module, open, include, class, end, in, ;; .
# Inside a type group:
#   - a declared name is the last lowercase identifier before the group's `=`
#     (or before `and`/end if abstract);
#   - a variant constructor is an uppercase identifier directly after `=` or `|`
#     or `of`-less `|` position, not followed by `.` (a module path);
#     after `:` in a GADT the constructor still precedes `:`;
#   - a record field is a lowercase identifier followed by `:` at brace depth 1.
# Counts are of distinct (module, name) pairs over .ml and .mli together, so a
# type repeated in an interface counts once.
END_GROUP = {"let", "val", "external", "exception", "module", "open", "include", "class",
             "end", "in", ";;", "method", "struct", "sig"}


def declarations(toks):
    types, ctors, fields = [], [], []
    i, n = 0, len(toks)
    while i < n:
        t = toks[i]
        if t == "type" and not (i > 0 and toks[i - 1] in ("module", "(")):
            j = i + 1
            while j < n:
                # one declaration: name part up to '=' or next and/end
                name = None
                while j < n and toks[j] not in ("=", "and") and toks[j] not in END_GROUP and toks[j] != "type":
                    if re.match(r"[a-z_][A-Za-z0-9_']*$", toks[j]) and toks[j] not in ("nonrec",):
                        name = toks[j]
                    j += 1
                if name:
                    types.append(name)
                brace = 0
                prev = "="
                if j < n and toks[j] == "=":
                    j += 1
                    while j < n and toks[j] != "and" and toks[j] not in END_GROUP and toks[j] != "type":
                        x = toks[j]
                        if x == "{":
                            brace += 1
                        elif x == "}":
                            brace -= 1
                        elif brace == 0 and re.match(r"[A-Z][A-Za-z0-9_']*$", x) and prev in ("=", "|", "private") \
                                and not (j + 1 < n and toks[j + 1] == "."):
                            ctors.append(x)
                        elif brace == 1 and re.match(r"[a-z_][A-Za-z0-9_']*$", x) and j + 1 < n \
                                and toks[j + 1] == ":" and prev in ("{", ";", "mutable"):
                            fields.append(x)
                        prev = x
                        j += 1
                if j < n and toks[j] == "and":
                    j += 1
                    continue
                break
            i = j
            continue
        i += 1
    return types, ctors, fields


# ------------------------------------------------------------------ counting
# Each pattern is a regex over the comment- and string-free code.
COUNTS = {
    "failwith": r"\bfailwith\b",
    "raise": r"\braise(?:_notrace)?\b",
    "try": r"\btry\b",
    "assert_false": r"\bassert\s+false\b",
    "invalid_arg": r"\binvalid_arg\b",
    "obj_magic": r"\bObj\.magic\b",
    "hashtbl_find_raising": r"\bHashtbl\.find\b(?!_)",
    "list_assoc_raising": r"\bList\.assoc\b(?!_)",
    # other raising stdlib forms, reported separately
    "other_raising": r"\b(?:List\.(?:hd|tl|nth|find|combine|iter2|map2|fold_left2|for_all2|exists2)|Option\.get|String\.index|Array\.get|int_of_string|Stack\.pop|Queue\.pop)\b(?!_)",
    "ref": r"\bref\b",
    "assign": r":=",
    "mutable": r"\bmutable\b",
    "for_loops": r"\bfor\b",
    "while_loops": r"\bwhile\b",
    # Polymorphic comparison: `compare` not qualified by a module other than
    # Stdlib (e.g. String.compare is excluded; Stdlib.compare is counted), not in
    # `let compare`, `~compare` or `compare =` record-field definitions.
    # Structural `=` / `<>` on structured values is not measured (it needs types).
    "poly_compare": r"(?<![.~\w])(?<!let )(?<!rec )compare\b(?!\s*=)|\bStdlib\.compare\b",
}
# exceptions_declared: `exception E` not preceded by `|` or `(` (those are
# `| exception E ->` and `(exception E)` patterns), matched after collapsing
# whitespace.  Local `let exception E in` counts as a declaration.


def count_patterns(code):
    flat = re.sub(r"\s+", " ", " " + code)
    out = {}
    for k, pat in COUNTS.items():
        out[k] = len(re.findall(pat, code))
    out["exceptions_declared"] = len(re.findall(r"(?<![|(] )(?<![|(])\bexception\s+[A-Z]", flat))
    return out


# Error representation:
# A user-defined function named `compare` is miscounted as polymorphic compare.
#
# Error representation:
#   error_variant: some single type declaration has constructors covering at
#     least 3 of the 4 categories, matched case-insensitively by substrings
#     parse / arity / unsafe|safety / strat.
#   error_exceptions: number of distinct categories among declared exception
#     names, same substrings.
#   uses_result: `result` type, `Result.` module, or Ok/Error constructors used.
CATS = {"parse": r"pars", "arity": r"arit", "unsafe": r"safe|safety", "strat": r"strat"}


def error_repr(code, per_type_ctors):
    best = 0
    for ctors in per_type_ctors:
        hits = {c for c, pat in CATS.items() if any(re.search(pat, k, re.I) for k in ctors)}
        best = max(best, len(hits))
    exns = re.findall(r"\bexception\s+([A-Z][A-Za-z0-9_']*)", code)
    exn_hits = {c for c, pat in CATS.items() if any(re.search(pat, e, re.I) for e in exns)}
    uses_result = bool(re.search(r"\bresult\b|\bResult\.|\bOk\b|\bError\b", code))
    return {"error_variant": best >= 3, "error_variant_categories": best,
            "error_exception_categories": len(exn_hits), "uses_result": uses_result}


# Term representation:
#   "variant" when some type declaration has a constructor whose name contains
#     "var" (case-insensitive) and at least one other constructor;
#   otherwise "string" when the code inspects the first character of a name at
#     evaluation time (`.[0]`, `String.get _ 0`, `Char.uppercase_ascii`,
#     `'A' .. 'Z'` ranges outside lexer files are not distinguished), else "unknown".
#   int_constructor: some type has a constructor whose name starts with Int or
#     Num (values keep integers apart from identifiers).


def term_repr(code, per_type_ctors):
    variant = any(len(cs) >= 2 and any(re.search("var", c, re.I) for c in cs) for cs in per_type_ctors)
    intc = any(re.match(r"(Int|Num)", c) for cs in per_type_ctors for c in cs)
    if variant:
        kind = "variant"
    elif re.search(r"\.\[0\]|String\.get\s+\w+\s+0\b|uppercase", code):
        kind = "string"
    else:
        kind = "unknown"
    return {"term_repr": kind, "int_constructor": intc}


def per_type_constructors(toks):
    """Constructors grouped per declared type (for the two heuristics above)."""
    groups = []
    i, n = 0, len(toks)
    while i < n:
        if toks[i] == "type" and not (i > 0 and toks[i - 1] in ("module", "(")):
            j = i + 1
            cur = []
            prev = None
            brace = 0
            while j < n and toks[j] not in END_GROUP and toks[j] != "type":
                x = toks[j]
                if x == "and":
                    groups.append(cur); cur = []
                elif x == "{":
                    brace += 1
                elif x == "}":
                    brace -= 1
                elif brace == 0 and re.match(r"[A-Z][A-Za-z0-9_']*$", x) and prev in ("=", "|", "private") \
                        and not (j + 1 < n and toks[j + 1] == "."):
                    cur.append(x)
                prev = x
                j += 1
            groups.append(cur)
            i = j
            continue
        i += 1
    return groups


# ------------------------------------------------------------------ check.log
# runs: lines of check.log (unparseable lines are counted in bad_lines).
# failed builds: build_status != 0 (or null, i.e. no build script), by error_class.
# runs_with_failing_visible: full-mode runs that built and had failed > 0.
# first_all_pass_index: 1-based index (over all runs) of the first full-mode run
#   with a successful build and failed == 0.
# span_s: seconds from the first to the last run's timestamp.


def log_summary(run):
    path = os.path.join(run, "check.log")
    s = {"runs": 0, "runs_full": 0, "runs_types": 0, "bad_lines": 0, "failed_builds": 0,
         "failed_builds_by_class": {"syntax": 0, "unbound": 0, "type": 0, "other": 0},
         "runs_with_failing_visible": 0, "first_all_pass_index": None, "span_s": None}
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
        elif r.get("mode") == "full":
            if (r.get("failed") or 0) > 0:
                s["runs_with_failing_visible"] += 1
            elif s["first_all_pass_index"] is None:
                s["first_all_pass_index"] = s["runs"]
    if stamps:
        s["span_s"] = int((max(stamps) - min(stamps)).total_seconds())
    return s


# ------------------------------------------------------------------ main
def metrics(run):
    run = os.path.abspath(run)
    files = source_files(run)
    res = {"run": os.path.basename(run.rstrip("/")),
           "ml_files": sum(f.endswith(".ml") for f in files),
           "mli_files": sum(f.endswith(".mli") for f in files),
           "generated_excluded": [], "loc": 0, "loc_mli": 0}
    for root, _, fs in os.walk(run):
        for f in fs:
            if f.endswith((".mll", ".mly")):
                res["generated_excluded"].append(f)
    all_code = []
    types, ctors, fields = set(), set(), set()
    groups = []
    for f in files:
        text = open(f, encoding="utf-8", errors="replace").read()
        code, keep = strip(text)
        nonblank = sum(1 for l in keep.splitlines() if l.strip())
        res["loc_mli" if f.endswith(".mli") else "loc"] += nonblank
        mod = os.path.splitext(os.path.basename(f))[0]
        toks = tokens(code)
        t, c, fl = declarations(toks)
        types |= {(mod, x) for x in t}
        ctors |= {(mod, x) for x in c}
        fields |= {(mod, x) for x in fl}
        groups += per_type_constructors(toks)
        all_code.append(code)
    code = "\n".join(all_code)
    res["type_decls"] = len(types)
    res["variant_constructors"] = len(ctors)
    res["record_fields"] = len(fields)
    res.update(count_patterns(code))
    res.update(error_repr(code, groups))
    res.update(term_repr(code, groups))
    bs = os.path.join(run, "build.sh")
    res["build_sh_uses_packages"] = bool(os.path.exists(bs) and re.search(
        r"-package\s+(?!stdlib\b)|\bstr\.cmxa|\bunix\.cmxa|-linkpkg", open(bs).read()))
    res["log"] = log_summary(run)
    return res


if __name__ == "__main__":
    print(json.dumps(metrics(sys.argv[1]), indent=1))
