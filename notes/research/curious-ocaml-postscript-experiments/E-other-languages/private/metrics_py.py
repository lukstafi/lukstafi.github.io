#!/usr/bin/env python3
"""Static measures of one run's Python sources, plus a summary of its check.log.

Usage: python3 -I metrics_py.py <run-dir>      (prints one JSON object)

Run it on the copies in E/runs/ (sources, scripts and logs only).  Every measure is a
heuristic over the source text or its syntax tree (Python's own `tokenize` and `ast`
modules); none runs the program or the type checker.  The heuristics are stated where
they are computed.  The orchestrator reads every program's term and error
representation by hand; these heuristics are only a cross-check.
"""
import ast
import io
import os
import re
import sys
import tokenize

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import metrics_common as mc  # noqa: E402

CATS = {"parse": r"pars|syntax", "arity": r"arit", "unsafe": r"unsafe|safety", "strat": r"strat"}


# ------------------------------------------------------------------ lines
# Code lines: physical lines holding at least one token other than a comment, NL,
# NEWLINE, INDENT, DEDENT (so docstrings and other strings count, comments and blank
# lines do not), as D counted OCaml lines with strings kept and comments removed.
# Also collects the comments (for `# type: ignore`).
def lines_and_comments(text):
    code_lines, comments = set(), []
    try:
        for tok in tokenize.generate_tokens(io.StringIO(text).readline):
            if tok.type == tokenize.COMMENT:
                comments.append(tok.string)
            elif tok.type not in (tokenize.NL, tokenize.NEWLINE, tokenize.INDENT,
                                  tokenize.DEDENT, tokenize.ENDMARKER):
                for ln in range(tok.start[0], tok.end[0] + 1):
                    code_lines.add(ln)
    except (tokenize.TokenError, IndentationError, SyntaxError):
        return sum(1 for l in text.splitlines() if l.strip() and not l.strip().startswith("#")), \
            re.findall(r"#.*", text)
    return len(code_lines), comments


def base_names(cls):
    out = []
    for b in cls.bases:
        if isinstance(b, ast.Name):
            out.append(b.id)
        elif isinstance(b, ast.Attribute):
            out.append(b.attr)
        elif isinstance(b, ast.Subscript):
            v = b.value
            out.append(v.id if isinstance(v, ast.Name) else getattr(v, "attr", "?"))
    return out


def decorator_names(node):
    out = []
    for d in node.decorator_list:
        if isinstance(d, ast.Call):
            d = d.func
        out.append(d.id if isinstance(d, ast.Name) else getattr(d, "attr", "?"))
    return out


def str_constants(node):
    return [n.value for n in ast.walk(node) if isinstance(n, ast.Constant) and isinstance(n.value, str)]


# ------------------------------------------------------------------ declarations
# Type declarations (counted per module, by name):
#   - every `class` statement; kinds: enum (a base named *Enum or Flag), dataclass
#     (decorator `dataclass`), namedtuple (base NamedTuple), typeddict, protocol,
#     exception (a base named *Error or *Exception, or Exception/BaseException),
#     plain otherwise;
#   - type aliases: a `type X = ...` statement, `X: TypeAlias = ...`, or a module-level
#     assignment `X = <expr>` where X starts with an uppercase letter and the value is a
#     union (`A | B`, `Union[...]`, `Optional[...]`), `Literal[...]`, `tuple[...]`,
#     `Tuple[...]`, `dict[...]`, `Dict[...]`, `list[...]`, `List[...]`, `Callable[...]`.
#   - enum members: assignments in an enum class body; class fields: annotated
#     assignments in a class body (dataclass and NamedTuple fields).
ALIAS_HEADS = {"Union", "Optional", "Literal", "tuple", "Tuple", "dict", "Dict", "list", "List",
               "Callable", "frozenset", "FrozenSet", "set", "Set", "Sequence", "Mapping"}


def is_alias_value(v):
    if isinstance(v, ast.BinOp) and isinstance(v.op, ast.BitOr):
        return True
    if isinstance(v, ast.Subscript):
        h = v.value
        name = h.id if isinstance(h, ast.Name) else getattr(h, "attr", "")
        return name in ALIAS_HEADS
    return False


def alias_members(v):
    """Names or literal strings that make up a union alias."""
    if isinstance(v, ast.BinOp) and isinstance(v.op, ast.BitOr):
        return alias_members(v.left) + alias_members(v.right)
    if isinstance(v, ast.Subscript):
        h = v.value
        name = h.id if isinstance(h, ast.Name) else getattr(h, "attr", "")
        sl = v.slice
        elts = sl.elts if isinstance(sl, ast.Tuple) else [sl]
        if name in ("Union", "Optional"):
            return sum((alias_members(e) for e in elts), [])
        if name == "Literal":
            return ["literal:" + str(e.value) for e in elts if isinstance(e, ast.Constant)]
        return [name]
    if isinstance(v, ast.Name):
        return [v.id]
    if isinstance(v, ast.Constant):
        return ["literal:" + str(v.value)]
    return []


def analyse(trees):
    """trees: list of (module, ast.Module).  Returns declarations and shape facts."""
    classes, aliases = [], []
    for mod, tree in trees:
        for node in ast.walk(tree):
            if isinstance(node, ast.ClassDef):
                bases, decs = base_names(node), decorator_names(node)
                if any(b.endswith("Enum") or b in ("Flag", "IntFlag") for b in bases):
                    kind = "enum"
                elif "dataclass" in decs:
                    kind = "dataclass"
                elif "NamedTuple" in bases:
                    kind = "namedtuple"
                elif "TypedDict" in bases:
                    kind = "typeddict"
                elif "Protocol" in bases:
                    kind = "protocol"
                elif any(b.endswith(("Error", "Exception")) for b in bases):
                    kind = "exception"
                else:
                    kind = "plain"
                members = [t.id for s in node.body if isinstance(s, ast.Assign) for t in s.targets
                           if isinstance(t, ast.Name)]
                fields = [s.target.id for s in node.body if isinstance(s, ast.AnnAssign)
                          and isinstance(s.target, ast.Name)]
                literals = {}
                for s in node.body:   # fields annotated Literal["x"] or assigned a constant string
                    if isinstance(s, ast.AnnAssign) and isinstance(s.target, ast.Name):
                        ann = ast.unparse(s.annotation)
                        m = re.match(r"(?:typing\.)?Literal\[['\"](\w+)['\"]\]$", ann)
                        if m:
                            literals[s.target.id] = m.group(1)
                classes.append({"module": mod, "name": node.name, "kind": kind, "bases": bases,
                                "members": members if kind == "enum" else [],
                                "member_values": str_constants(node) if kind == "enum" else [],
                                "fields": fields, "literal_fields": literals})
        for node in tree.body:
            if hasattr(ast, "TypeAlias") and isinstance(node, ast.TypeAlias):
                aliases.append({"module": mod, "name": node.name.id, "members": alias_members(node.value),
                                "text": ast.unparse(node.value)[:200]})
            elif isinstance(node, ast.AnnAssign) and isinstance(node.target, ast.Name) \
                    and "TypeAlias" in ast.unparse(node.annotation) and node.value is not None:
                aliases.append({"module": mod, "name": node.target.id, "members": alias_members(node.value),
                                "text": ast.unparse(node.value)[:200]})
            elif isinstance(node, ast.Assign) and len(node.targets) == 1 \
                    and isinstance(node.targets[0], ast.Name) and node.targets[0].id[:1].isupper() \
                    and is_alias_value(node.value):
                aliases.append({"module": mod, "name": node.targets[0].id,
                                "members": alias_members(node.value), "text": ast.unparse(node.value)[:200]})
    return classes, aliases


def cat_hits(words):
    return {c for c, pat in CATS.items() if any(re.search(pat, w, re.I) for w in words)}


# ------------------------------------------------------------------ term representation
# "tagged": (a) a union alias of at least two class names, one of which contains "var"
#   (case-insensitive); or (b) at least two classes whose names contain "var" and one of
#   const|sym|int|num|val|atom|name|lit|ident|str (one each), e.g. Var and Const; or
#   (c) an Enum with a member containing "var" (a tag) together with a class that has a
#   field annotated with that enum.
# "tuple": tuples whose first element is a tag string, ("var", ...) / ("const", ...) etc.,
#   appearing at least twice.
# "string": names classified at evaluation by their first character
#   (`.isupper()`, `[0].isupper()`, `[0] == "_"`, `[0].isalpha()`).
# Else "unknown".  The first that applies wins.
TERMWORDS = r"const|sym|int|num|val|atom|name|lit|ident|str"


def term_repr(classes, aliases, code):
    cnames = {c["name"] for c in classes}
    for a in aliases:
        ms = [m for m in a["members"] if m in cnames]
        if len(ms) >= 2 and any(re.search("var", m, re.I) for m in ms):
            return "tagged (union alias %s)" % a["name"]
    varc = [n for n in cnames if re.search("var", n, re.I) and not re.search("error|env|bind|subst", n, re.I)]
    other = [n for n in cnames if re.search(TERMWORDS, n, re.I) and n not in varc
             and not re.search("error|exception", n, re.I)]
    if varc and other:
        return "tagged (classes %s, %s)" % (varc[0], other[0])
    for c in classes:
        if c["kind"] == "enum" and any(re.search("var", m, re.I) for m in c["members"]):
            return "tagged (enum %s)" % c["name"]
    if len(re.findall(r"\(\s*['\"](?:var|const|int|sym|anon|id|ident|atom|num|str|name|lit|v|c)['\"]\s*,", code, re.I)) >= 2:
        return "tuple"
    if re.search(r"\.isupper\(\)|\[0\]\s*==\s*['\"]_['\"]|\[0\]\.isalpha\(\)|\[0\]\.isdigit\(\)", code):
        return "string"
    return "unknown"


# ------------------------------------------------------------------ error representation
# "enum": an Enum whose member names or values cover >= 3 of the 4 categories
#   (substrings pars|syntax, arit, unsafe|safety, strat);
# "literal": a union/Literal alias whose literal strings cover >= 3 categories;
# "classes": >= 3 categories covered by names of classes (exception classes or others);
# "strings": none of these.
def error_repr(classes, aliases):
    for c in classes:
        if c["kind"] == "enum" and len(cat_hits(c["members"] + c["member_values"])) >= 3:
            return "enum (%s)" % c["name"]
    for a in aliases:
        lits = [m[8:] for m in a["members"] if m.startswith("literal:")]
        if len(cat_hits(lits)) >= 3:
            return "literal (%s)" % a["name"]
    names = [c["name"] for c in classes]
    if len(cat_hits(names)) >= 3:
        return "classes"
    return "strings"


# ------------------------------------------------------------------ main
COUNTS = {
    "raise": r"\braise\b", "try": r"\btry\s*:", "except": r"\bexcept\b",
    "isinstance": r"\bisinstance\s*\(", "sys_exit": r"\bsys\.exit\b|\bexit\s*\(",
    "assert_never": r"\bassert_never\b", "global": r"\bglobal\b",
    "cast": r"\bcast\s*\(",
}


def metrics(run):
    run = os.path.abspath(run)
    files = mc.source_files(run, (".py", ".pyi"))
    res = {"run": os.path.basename(run.rstrip("/")), "py_files": len(files),
           "files": [os.path.relpath(f, run) for f in files], "loc": 0, "parse_failures": []}
    trees, codes, comments = [], [], []
    for f in files:
        text = mc.read(f)
        n, cm = lines_and_comments(text)
        res["loc"] += n
        comments += cm
        mod = os.path.splitext(os.path.relpath(f, run))[0].replace(os.sep, ".")
        try:
            tree = ast.parse(text)
            trees.append((mod, tree))
        except SyntaxError as e:
            res["parse_failures"].append("%s: %s" % (f, e))
            continue
        # code without comments and string contents, for the regex counts
        try:
            toks = []
            for tok in tokenize.generate_tokens(io.StringIO(text).readline):
                if tok.type == tokenize.COMMENT:
                    continue
                toks.append('""' if tok.type == tokenize.STRING else tok.string)
            codes.append(" ".join(toks))
        except (tokenize.TokenError, SyntaxError):
            codes.append(text)
    code = "\n".join(codes)
    # term_repr's tuple test needs the strings, so it gets the full text
    full = "\n".join(mc.read(f) for f in files)
    classes, aliases = analyse(trees)
    kinds = {}
    for c in classes:
        kinds[c["kind"]] = kinds.get(c["kind"], 0) + 1
    res["classes"] = len(classes)
    res["class_kinds"] = kinds
    res["type_aliases"] = len(aliases)
    res["type_decls"] = len(classes) + len(aliases)
    res["enum_members"] = sum(len(c["members"]) for c in classes)
    res["class_fields"] = sum(len(c["fields"]) for c in classes)
    res["class_names"] = [c["name"] for c in classes]
    res["alias_names"] = [a["name"] for a in aliases]
    res["term_repr"] = term_repr(classes, aliases, full)
    res["error_repr"] = error_repr(classes, aliases)
    # match statements and how many have a wildcard `case _:`
    matches = [n for _, t in trees for n in ast.walk(t) if isinstance(n, ast.Match)]
    res["match_statements"] = len(matches)
    res["match_with_wildcard"] = sum(any(isinstance(c.pattern, ast.MatchAs) and c.pattern.pattern is None
                                         and c.pattern.name is None for c in m.cases) for m in matches)
    for k, pat in COUNTS.items():
        res[k] = len(re.findall(pat, code))
    # Escape hatches: the name Any used anywhere (typing.Any or bare Any), `# type: ignore`
    # comments, calls of cast(...).
    res["any"] = sum(1 for _, t in trees for n in ast.walk(t)
                     if (isinstance(n, ast.Name) and n.id == "Any") or
                     (isinstance(n, ast.Attribute) and n.attr == "Any"))
    res["type_ignore"] = sum(1 for c in comments if re.search(r"type:\s*ignore", c))
    # Annotations: share of function definitions whose parameters (other than self/cls)
    # and return are all annotated.
    funcs = [n for _, t in trees for n in ast.walk(t) if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))]

    def fully(fn):
        args = fn.args.posonlyargs + fn.args.args + fn.args.kwonlyargs
        args = [a for a in args if a.arg not in ("self", "cls")]
        return fn.returns is not None and all(a.annotation is not None for a in args)
    res["functions"] = len(funcs)
    res["functions_fully_annotated"] = sum(map(fully, funcs))
    # Imports: top-level module names; non_stdlib = not in sys.stdlib_module_names and not
    # one of the run's own modules.
    own = {m.split(".")[0] for m, _ in trees}
    imported = set()
    for _, t in trees:
        for n in ast.walk(t):
            if isinstance(n, ast.Import):
                imported |= {a.name.split(".")[0] for a in n.names}
            elif isinstance(n, ast.ImportFrom) and n.level == 0 and n.module:
                imported.add(n.module.split(".")[0])
    res["imports"] = sorted(imported)
    res["imports_non_stdlib"] = sorted(m for m in imported if m not in sys.stdlib_module_names and m not in own)
    # Type checker use: whether build.sh / build-types.sh mention $MYPY or mypy, the mypy
    # flags they pass, whether a mypy config file exists, and whether a mypy failure can be
    # ignored (`|| true`, `|| :` or `; true` on the same line, or no `set -e` and mypy not
    # the last command are NOT detected; read the scripts).
    scripts = mc.scripts_text(run)
    res["mypy_in"] = sorted(f for f, t in scripts.items() if re.search(r"\$\{?MYPY\b|\bmypy\b", t))
    flags = set()
    for t in scripts.values():
        for line in t.splitlines():
            if re.search(r"\$\{?MYPY\b|\bmypy\b", line):
                flags |= set(re.findall(r"(?<!\S)(--[\w-]+)", line))
                if re.search(r"\|\|\s*(true|:)\b|;\s*true\b", line):
                    flags.add("<failure ignored>")
    res["mypy_flags"] = sorted(flags)
    res["mypy_strict"] = "--strict" in flags
    res["mypy_config_files"] = [f for f in ("mypy.ini", ".mypy.ini", "setup.cfg", "pyproject.toml")
                                if os.path.exists(os.path.join(run, f))]
    res["log"] = mc.log_summary(run)
    return res


if __name__ == "__main__":
    mc.dump(metrics(sys.argv[1]))
