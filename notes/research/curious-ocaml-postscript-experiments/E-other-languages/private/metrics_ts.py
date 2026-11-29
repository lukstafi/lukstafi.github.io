#!/usr/bin/env python3
"""Static measures of one run's TypeScript sources, plus a summary of its check.log.

Usage: python3 -I metrics_ts.py <run-dir>      (prints one JSON object)

Run it on the copies in E/runs/ (sources, scripts, tsconfig.json and logs only).
Every measure is a text heuristic over the sources with comments and string contents
removed (a small lexer below); none uses the compiler.  The heuristics are stated where
they are computed.  The orchestrator reads every program's term and error representation
by hand; these heuristics are only a cross-check.
"""
import json
import os
import re
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import metrics_common as mc  # noqa: E402

CATS = {"parse": r"pars|syntax", "arity": r"arit", "unsafe": r"unsafe|safety", "strat": r"strat"}


# ------------------------------------------------------------------ lexing
# strip(text) -> (code, strings, comments, nlines):
#   code: comments removed, the contents of '...' and "..." literals replaced by the
#     placeholder S<n> inside the quotes (so `kind: "var"` stays recognisable through the
#     strings table), template literals `...` replaced by `` (their ${} parts dropped),
#     regular-expression literals replaced by /R/ (a `/` is taken as starting a regex when
#     the previous significant character is one of ( , = : [ ! & | ? { } ; + - * % < > ~ ^
#     or the start, or the previous word is return/typeof/case/in/of).
#   strings: the literal contents, indexed by n.
#   comments: the comment texts (for @ts-ignore etc.).
#   code lines: lines of `code` that are not blank (template and string contents count
#     as part of the line they start on).
def strip(text):
    code, strings, comments = [], [], []
    i, n = 0, len(text)
    last_sig = ""
    last_word = ""
    while i < n:
        c = text[i]
        if text.startswith("//", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            comments.append(text[i:j]); i = j; continue
        if text.startswith("/*", i):
            j = text.find("*/", i + 2)
            j = n if j < 0 else j + 2
            comments.append(text[i:j]); code.append("\n" * text[i:j].count("\n")); i = j; continue
        if c in "'\"":
            j = i + 1
            while j < n and text[j] != c and text[j] != "\n":
                j += 2 if text[j] == "\\" else 1
            strings.append(text[i + 1:j])
            code.append(c + "S%d" % (len(strings) - 1) + c); i = j + 1; last_sig = c; continue
        if c == "`":
            j = i + 1
            depth = 0
            while j < n:
                if text[j] == "\\":
                    j += 2; continue
                if depth == 0 and text[j] == "`":
                    break
                if text.startswith("${", j):
                    depth += 1; j += 2; continue
                if depth > 0 and text[j] == "}":
                    depth -= 1
                j += 1
            code.append("``" + "\n" * text[i:j + 1].count("\n")); i = j + 1; last_sig = "`"; continue
        if c == "/" and (last_sig == "" or last_sig in "(,=:[!&|?{};+-*%<>~^" or
                         last_word in ("return", "typeof", "case", "in", "of")):
            j = i + 1
            in_class = False
            while j < n and text[j] != "\n":
                if text[j] == "\\":
                    j += 2; continue
                if text[j] == "[":
                    in_class = True
                elif text[j] == "]":
                    in_class = False
                elif text[j] == "/" and not in_class:
                    break
                j += 1
            if j < n and text[j] == "/":
                j += 1
                while j < n and text[j].isalpha():
                    j += 1
                code.append("/R/"); i = j; last_sig = "/"; continue
        code.append(c)
        if not c.isspace():
            if c.isalnum() or c in "_$":
                m = re.match(r"[\w$]+", text[i:])
                last_word = m.group(0)
                code.append(text[i + 1:i + len(last_word)])
                i += len(last_word)
                last_sig = "a"
                continue
            last_sig = c
            last_word = ""
        i += 1
    return "".join(code), strings, comments


def literal(code_lit, strings):
    m = re.match(r"['\"]S(\d+)['\"]$", code_lit)
    return strings[int(m.group(1))] if m else None


# ------------------------------------------------------------------ declarations
# type aliases `type X<...> = ...` (up to the `;` or the next top-level declaration),
# interfaces `interface X ... { }`, enums `enum X { }` (members counted), classes
# `class X ... { }` (fields: `name:` or `name?:` or `readonly name:` at depth 1 not
# followed by `(`).  Counted per file by name.
def balanced(code, i, open_ch="{", close_ch="}"):
    """Index just past the bracket group starting at code[i] == open_ch."""
    depth = 0
    for j in range(i, len(code)):
        if code[j] == open_ch:
            depth += 1
        elif code[j] == close_ch:
            depth -= 1
            if depth == 0:
                return j + 1
    return len(code)


def alias_body(code, start):
    """Text of a type alias body from start to the terminating ';' or newline at depth 0
    followed by a declaration keyword."""
    depth = 0
    j = start
    while j < len(code):
        ch = code[j]
        if ch in "{([<":
            depth += 1
        elif ch in "})]>":
            depth -= 1
        elif ch == ";" and depth <= 0:
            return code[start:j]
        elif ch == "\n" and depth <= 0:
            rest = code[j + 1:j + 40]
            if re.match(r"\s*(export\s+)?(type|interface|function|const|let|var|class|enum|import|declare)\b", rest):
                return code[start:j]
        j += 1
    return code[start:]


def split_union(body):
    """Top-level `|` members of a type expression."""
    parts, depth, cur = [], 0, []
    for ch in body:
        if ch in "{([<":
            depth += 1
        elif ch in "})]>":
            depth -= 1
        if ch == "|" and depth == 0:
            parts.append("".join(cur).strip()); cur = []
        else:
            cur.append(ch)
    parts.append("".join(cur).strip())
    return [p for p in parts if p]


def literal_props(obj_text, strings):
    """{prop: literal} for properties typed by a single string literal in an object type."""
    out = {}
    for m in re.finditer(r"(?:readonly\s+)?([A-Za-z_$][\w$]*)\??\s*:\s*(['\"]S\d+['\"])", obj_text):
        out[m.group(1)] = literal(m.group(2), strings)
    return out


def declarations(code, strings):
    aliases, interfaces, enums, classes = [], [], [], []
    for m in re.finditer(r"(?<![\w$.])type\s+([A-Za-z_$][\w$]*)\s*(<[^=]*>)?\s*=", code):
        body = alias_body(code, m.end())
        aliases.append({"name": m.group(1), "body": body, "members": split_union(body)})
    for m in re.finditer(r"(?<![\w$.])interface\s+([A-Za-z_$][\w$]*)[^{]*\{", code):
        end = balanced(code, m.end() - 1)
        interfaces.append({"name": m.group(1), "body": code[m.end() - 1:end],
                           "extends": re.findall(r"extends\s+([\w$, ]+)", code[m.start():m.end()])})
    for m in re.finditer(r"(?<![\w$.])enum\s+([A-Za-z_$][\w$]*)\s*\{", code):
        end = balanced(code, m.end() - 1)
        body = code[m.end():end - 1]
        members = [x.split("=")[0].strip() for x in body.split(",") if x.strip()]
        values = [literal(x.split("=", 1)[1].strip(), strings) or "" for x in body.split(",") if "=" in x]
        enums.append({"name": m.group(1), "members": members, "values": values})
    for m in re.finditer(r"(?<![\w$.])class\s+([A-Za-z_$][\w$]*)([^{]*)\{", code):
        end = balanced(code, m.end() - 1)
        body = code[m.end() - 1:end]
        ext = re.search(r"extends\s+([\w$.]+)", m.group(2))
        classes.append({"name": m.group(1), "extends": ext.group(1) if ext else None, "body": body})
    return aliases, interfaces, enums, classes


def cat_hits(words):
    return {c for c, pat in CATS.items() if any(re.search(pat, w or "", re.I) for w in words)}


# ------------------------------------------------------------------ discriminated unions
# A type alias is a discriminated union when at least two of its top-level union members
# are object types (inline `{...}` or the name of an interface or of an object-type alias)
# that give the same property a string-literal type (e.g. `kind: "var"`).  Its tags are
# those literals.
def discriminated_unions(aliases, interfaces, strings):
    objs = {i["name"]: literal_props(i["body"], strings) for i in interfaces}
    for a in aliases:
        if a["body"].strip().startswith("{"):
            objs.setdefault(a["name"], literal_props(a["body"], strings))
    out = []
    for a in aliases:
        props = []
        for mem in a["members"]:
            if mem.startswith("{"):
                props.append(literal_props(mem, strings))
            elif re.match(r"[A-Za-z_$][\w$]*$", mem) and mem in objs:
                props.append(objs[mem])
            else:
                props.append({})
        keys = {}
        for p in props:
            for k, v in p.items():
                keys.setdefault(k, []).append(v)
        best = max(keys.items(), key=lambda kv: len(kv[1]), default=(None, []))
        if len(best[1]) >= 2:
            out.append({"name": a["name"], "tag": best[0], "tags": best[1],
                        "members": a["members"]})
    return out


# ------------------------------------------------------------------ term representation
# "discriminated union": a discriminated union (above) with a tag or member name
#   containing "var" (case-insensitive);
# "classes": a class whose name contains "var" (not env/bind/subst) and another class whose
#   name contains const|sym|int|num|val|atom|name|lit|ident|str (e.g. Var and Const),
#   optionally under a common base;
# "enum-tagged": an enum with a member containing "var" (case-insensitive);
# "string": names classified at evaluation by their first character: a regex test like
#   /^[A-Z]/ (code holds /R/ then .test, so this looks at the regex literal's source in
#   the raw text instead), [0] === "_", toUpperCase() comparisons, charCodeAt(0);
# else "unknown".  The first that applies wins.
def term_repr(dus, enums, classes, raw):
    for d in dus:
        if any(re.search("var", t or "", re.I) for t in d["tags"]) or \
                any(re.search("var", m, re.I) for m in d["members"]):
            return "discriminated union (%s.%s)" % (d["name"], d["tag"])
    cn = [c["name"] for c in classes]
    varc = [n for n in cn if re.search("var", n, re.I) and not re.search("env|bind|subst", n, re.I)]
    other = [n for n in cn if re.search(r"const|sym|int|num|val|atom|name|lit|ident|str", n, re.I)
             and n not in varc and not re.search("error|exception", n, re.I)]
    if varc and other:
        return "classes (%s, %s)" % (varc[0], other[0])
    for e in enums:
        if any(re.search("var", m, re.I) for m in e["members"]):
            return "enum-tagged (%s)" % e["name"]
    if re.search(r"/\^?\[A-Z\][^/]*/\.test|\[0\]\s*===?\s*['\"]_['\"]|toUpperCase\(\)\s*===?|charCodeAt\(0\)", raw):
        return "string"
    return "unknown"


# ------------------------------------------------------------------ error representation
# "union of literals": a type alias whose top-level members are string literals covering
#   >= 3 of the 4 categories (substrings pars|syntax, arit, unsafe|safety, strat);
# "enum": an enum whose member names or values cover >= 3 categories;
# "discriminated union": a discriminated union whose tags cover >= 3 categories;
# "classes": class names covering >= 3 categories;
# "strings": none of these.
def error_repr(aliases, enums, dus, classes, strings):
    for a in aliases:
        lits = [literal(m, strings) for m in a["members"]]
        if len(cat_hits([x for x in lits if x])) >= 3:
            return "union of literals (%s)" % a["name"]
    for e in enums:
        if len(cat_hits(e["members"] + e["values"])) >= 3:
            return "enum (%s)" % e["name"]
    for d in dus:
        if len(cat_hits(d["tags"])) >= 3:
            return "discriminated union (%s)" % d["name"]
    if len(cat_hits([c["name"] for c in classes])) >= 3:
        return "classes"
    return "strings"


# ------------------------------------------------------------------ tsconfig and flags
# tsconfig.json is read after removing // and /* */ comments and trailing commas.
# strict_setting: the value of compilerOptions.strict in tsconfig.json, or of --strict on
#   a $TSC command line in build.sh (a command-line value wins), else "unset".
# strict_effective: TypeScript 7.0 turns strict on unless it is set to false, so this is
#   False only when strict is set false; strict_subflags_off lists the strict-family
#   options (noImplicitAny, strictNullChecks, strictFunctionTypes, strictBindCallApply,
#   strictPropertyInitialization, noImplicitThis, useUnknownInCatchVariables,
#   alwaysStrict) set to false anywhere.
# Other options reported: noUncheckedIndexedAccess, noImplicitReturns, noFallthroughCasesInSwitch,
#   exactOptionalPropertyTypes, noEmitOnError, skipLibCheck, noEmit, checkJs, allowJs.
STRICT_FAMILY = ("noImplicitAny", "strictNullChecks", "strictFunctionTypes", "strictBindCallApply",
                 "strictPropertyInitialization", "noImplicitThis", "useUnknownInCatchVariables",
                 "alwaysStrict", "strictBuiltinIteratorReturn")
OTHER_OPTS = ("noUncheckedIndexedAccess", "noImplicitReturns", "noFallthroughCasesInSwitch",
              "exactOptionalPropertyTypes", "noEmitOnError", "skipLibCheck", "noEmit", "allowJs",
              "checkJs", "noUnusedLocals", "noUnusedParameters", "target", "module", "outDir")


def read_tsconfigs(run):
    out = {}
    for f in sorted(os.listdir(run)):
        if re.match(r"tsconfig.*\.json$", f):
            t = mc.read(os.path.join(run, f))
            t2 = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
            t2 = re.sub(r"(?m)(^|[^:\"])//.*$", r"\1", t2)
            t2 = re.sub(r",(\s*[}\]])", r"\1", t2)
            try:
                out[f] = json.loads(t2)
            except ValueError as e:
                out[f] = {"_unparsed": str(e)}
    return out


def options(run):
    cfgs = read_tsconfigs(run)
    opts = {}
    for f, c in cfgs.items():
        co = c.get("compilerOptions", {}) if isinstance(c, dict) else {}
        for k, v in co.items():
            opts.setdefault(k, {})[f] = v
    cli = {}
    for f, t in mc.scripts_text(run).items():
        for line in t.splitlines():
            if re.search(r"\$\{?TSC\b|\btsc\b", line):
                for m in re.finditer(r"--(\w+)(?:[ =]+(true|false|[\w.]+))?", line):
                    cli.setdefault(m.group(1), {})[f] = m.group(2) if m.group(2) else True
    return cfgs, opts, cli


# ------------------------------------------------------------------ counts
# any: the word `any` in code (comments and strings removed), excluding `.any`
#   property accesses;
# as_assertions: ` as X` where X is not `const` and the `as` is not in an import/export
#   clause (`* as fs`, `{ a as b }`);
# non_null: a postfix `!` after an identifier, `)` or `]` and followed by `.`, `)`, `]`,
#   `,`, `;`, `[` or whitespace, not part of `!=`;
# ts_ignore / ts_expect_error / ts_nocheck: in comments;
# never_checks: the word `never` in code; assert_never: a function whose name contains
#   "never" (case-insensitive) or an `exhaustive` identifier;
# switch, case, throw, try, catch, instanceof, typeof, process.exit: occurrences.
COUNTS = {
    "switch": r"\bswitch\s*\(", "case": r"\bcase\b", "throw": r"\bthrow\b", "try": r"\btry\s*\{",
    "catch": r"\bcatch\b", "instanceof": r"\binstanceof\b", "typeof": r"\btypeof\b",
    "process_exit": r"\bprocess\.exit\b", "never": r"\bnever\b",
    "assert_never_fn": r"\bfunction\s+\w*[Nn]ever\w*|\b(?:const|let)\s+\w*[Nn]ever\w*\s*=|\b_?exhaustive\w*\b",
    "let": r"\blet\b", "const": r"\bconst\b", "for": r"\bfor\s*\(", "while": r"\bwhile\s*\(",
    "Map": r"\bnew\s+Map\b", "Set": r"\bnew\s+Set\b",
}


def metrics(run):
    run = os.path.abspath(run)
    files = mc.source_files(run, (".ts", ".mts", ".cts"))
    res = {"run": os.path.basename(run.rstrip("/")), "ts_files": len(files),
           "files": [os.path.relpath(f, run) for f in files], "loc": 0}
    codes, raws, all_strings, all_comments = [], [], [], []
    aliases, interfaces, enums, classes = [], [], [], []
    imports = set()
    for f in files:
        raw = mc.read(f)
        code, strings, comments = strip(raw)
        res["loc"] += sum(1 for l in code.splitlines() if l.strip())
        a, i, e, c = declarations(code, strings)
        aliases += a; interfaces += i; enums += e; classes += c
        # strings are indexed per file: resolve literals now
        for x in a:
            x["literals"] = [literal(m, strings) for m in x["members"]]
        dus = discriminated_unions(a, i, strings)
        for d in dus:
            d["file"] = os.path.basename(f)
        res.setdefault("_dus", []).extend(dus)
        res.setdefault("_errs", []).append(error_repr(a, e, dus, c, strings))
        for m in re.finditer(r"\bfrom\s+['\"]S(\d+)['\"]|\brequire\s*\(\s*['\"]S(\d+)['\"]|\bimport\s+['\"]S(\d+)['\"]", code):
            imports.add(strings[int(next(g for g in m.groups() if g))])
        codes.append(code); raws.append(raw); all_strings += strings; all_comments += comments
    code = "\n".join(codes)
    raw = "\n".join(raws)
    dus = res.pop("_dus", [])
    errs = res.pop("_errs", [])
    res["type_aliases"] = len(aliases)
    res["interfaces"] = len(interfaces)
    res["enums"] = len(enums)
    res["classes"] = len(classes)
    res["type_decls"] = len(aliases) + len(interfaces) + len(enums) + len(classes)
    res["enum_members"] = sum(len(e["members"]) for e in enums)
    res["union_members"] = sum(len(a["members"]) for a in aliases if len(a["members"]) > 1)
    res["discriminated_unions"] = ["%s.%s=%s" % (d["name"], d["tag"], "|".join(t or "?" for t in d["tags"])) for d in dus]
    res["alias_names"] = [a["name"] for a in aliases]
    res["interface_names"] = [i["name"] for i in interfaces]
    res["class_names"] = [c["name"] for c in classes]
    res["enum_names"] = [e["name"] for e in enums]
    res["term_repr"] = term_repr(dus, enums, classes, raw)
    res["error_repr"] = next((e for e in errs if e != "strings"), "strings")
    for k, pat in COUNTS.items():
        res[k] = len(re.findall(pat, code))
    res["any"] = len(re.findall(r"(?<![.\w$])any\b(?!\s*\()", code))
    no_imports = re.sub(r"(?m)^\s*(import|export)\b[^;\n]*", "", code)
    res["as_assertions"] = len(re.findall(r"[\w$\)\]\}'\"]\s+as\s+(?!const\b)[A-Za-z_$\[{(]", no_imports))
    res["as_const"] = len(re.findall(r"\bas\s+const\b", code))
    res["non_null"] = len(re.findall(r"[\w$\)\]]!(?=[.\)\],;\[\s])(?!=)", code))
    cm = "\n".join(all_comments)
    res["ts_ignore"] = len(re.findall(r"@ts-ignore", cm))
    res["ts_expect_error"] = len(re.findall(r"@ts-expect-error", cm))
    res["ts_nocheck"] = len(re.findall(r"@ts-nocheck", cm))
    res["imports"] = sorted(imports)
    res["imports_non_builtin"] = sorted(m for m in imports if not m.startswith((".", "/", "node:"))
                                        and m.split("/")[0] not in NODE_BUILTINS)
    cfgs, opts, cli = options(run)
    res["tsconfig_files"] = sorted(cfgs)
    st = cli.get("strict") or opts.get("strict")
    if st:
        vals = list(st.values())
        res["strict_setting"] = vals[-1] if not isinstance(vals[-1], str) else vals[-1] == "true"
    else:
        res["strict_setting"] = "unset"
    res["strict_effective"] = res["strict_setting"] is not False
    off = set()
    for src in (opts, cli):
        for k in STRICT_FAMILY:
            if k in src and any(v is False or v == "false" for v in src[k].values()):
                off.add(k)
    res["strict_subflags_off"] = sorted(off)
    res["other_options"] = {k: list(opts[k].values())[-1] for k in OTHER_OPTS if k in opts}
    res["cli_options"] = {k: list(v.values())[-1] for k, v in cli.items()}
    # whether a failing tsc can be ignored in build.sh: `|| true`, `|| :` or `; true` on a
    # line that invokes the compiler (no `set -e` cases are not detected; read the scripts)
    ign = []
    for f, t in mc.scripts_text(run).items():
        for line in t.splitlines():
            if re.search(r"\$\{?TSC\b|\btsc\b", line) and re.search(r"\|\|\s*(true|:)\b|;\s*true\b", line):
                ign.append(f)
    res["tsc_failure_ignored_in"] = sorted(set(ign))
    res["log"] = mc.log_summary(run)
    return res


NODE_BUILTINS = {"assert", "buffer", "child_process", "crypto", "events", "fs", "os", "path",
                 "process", "readline", "stream", "string_decoder", "util", "url", "zlib",
                 "timers", "worker_threads", "perf_hooks", "module", "v8", "vm", "tty"}

if __name__ == "__main__":
    mc.dump(metrics(sys.argv[1]))
