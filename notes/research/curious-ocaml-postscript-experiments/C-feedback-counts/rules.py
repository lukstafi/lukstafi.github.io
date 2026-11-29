"""Rules shared by the analyses: which shell commands are checks, which are
edits, whether a check run failed, and what rejected it."""
import re

# ---------------------------------------------------------------- commands

HEREDOC = re.compile(r"<<-?\s*(['\"]?)(\w+)\1")


def strip_heredocs(cmd):
    """Drop heredoc bodies (file contents written by cat/python) so that
    text inside them is not mistaken for commands."""
    out, lines, i = [], cmd.split('\n'), 0
    while i < len(lines):
        line = lines[i]
        out.append(line)
        m = HEREDOC.search(line)
        i += 1
        if m:
            term = m.group(2)
            while i < len(lines) and lines[i].strip() != term:
                i += 1
            i += 1
    return '\n'.join(out)


SEP = re.compile(r"\|\||&&|[;|\n(){}]|\$\(|\bthen\b|\bdo\b|\belse\b")
WRAP = re.compile(r"^(?:(?:\w+=\S*|timeout\s+\S+|gtimeout\s+\S+|time|nice|command|env|"
                  r"opam\s+exec\s+--|exec|!)\s+)+")


def segments(cmd):
    for seg in SEP.split(strip_heredocs(cmd)):
        seg = seg.strip()
        seg = WRAP.sub('', seg)
        if seg:
            yield seg


# command classes, in the order a segment is tested
CLASS_RULES = [
    ('pdf_site', re.compile(r"^dune\s+build\b.*@(pdfs?|site|html|book)\b|^(pandoc|xelatex|lualatex|pdflatex|latexmk)\s+(?!--version)|"
                            r"^make\b.*\b(pdf|site|html)\b")),
    ('dune_runtest', re.compile(r"^dune\s+(runtest|test)\b|^dune\s+build\b.*@\S*runtest\b|^(ocaml-)?mdx\s+test\b")),
    ('dune_exec', re.compile(r"^dune\s+exec\b")),
    ('dune_build', re.compile(r"^dune\s+build\b")),
    ('ocaml_direct', re.compile(r"^(ocamlfind\s+)?(ocaml|ocamlc|ocamlopt|ocamlfind|utop|ocamlopt\.opt|ocamlc\.opt)\s+"
                                r"(?!-version|--version|-where|-vnum|list\b|query\b|printconf\b|--help|-help)\S")),
    ('check_book', re.compile(r"^(\S*python3?\s+(-\w+\s+)*)?(\./)?[\w./$-]*scripts/check_book\.py(?![\\\w])(?!\s+--help)")),
    ('render_figures', re.compile(r"^(\S*python3?\s+(-\w+\s+)*)?(\./)?[\w./$-]*scripts/render_figures\.py(?![\\\w])(?!\s+--help)")),
    ('run_exe', re.compile(r"^(\./|\S*/)?_build\S*/default/\S+\.(exe|bc)\b")),
]
PRIORITY = ['dune_runtest', 'dune_build', 'dune_exec', 'ocaml_direct', 'run_exe',
            'check_book', 'render_figures', 'pdf_site']


def check_classes(cmd):
    found = []
    for seg in segments(cmd):
        for name, rx in CLASS_RULES:
            if rx.search(seg):
                if name == 'ocaml_direct' and (re.search(r'\s-(version|where|vnum)\b', seg) or
                                               re.match(r'ocaml\s+skip', seg)):
                    break
                if name not in found:
                    found.append(name)
                break
    return found


def primary_class(classes):
    for p in PRIORITY:
        if p in classes:
            return p
    return None


# shell commands that modify files (beyond Edit/Write tool calls)
SHELL_EDIT = re.compile(
    r"\bsed\s+-i|\bperl\s+-\S*i|\bdune\s+promote\b|--auto-promote|\bgit\s+(apply|checkout\s+--|restore)\b|"
    r"\bpatch\s+-|\.write_text\(|\bopen\([^)]*['\"]w['\"]|\.write\(|"
    r"\bcat\s*>\s*(?!/dev/null)\S|\bcat\s+<<-?\s*['\"]?\w+['\"]?\s*>\s*\S|\btee\s+(?!/dev)\S|"
    r"\bocamlformat\b.*\s-i\b|\bdune\s+fmt\b|@fmt\b.*promote|"
    r"\bcp\s+\S*\.corrected\s|"     # accepting MDX's corrected file by copying it
    r"\bcp\s+\"?\$\w+\"?\s+chapter[\w$]+/|"  # ... also through a shell variable
    r">>\s*\"?[\w./$-]+\.(ml|mli|md|py)\b")  # appending to a source file


def is_edit(call):
    if call['tool'] in ('Edit', 'Write', 'MultiEdit', 'NotebookEdit'):
        return True
    if call['tool'] == 'Bash':
        return bool(SHELL_EDIT.search(call['input'].get('command', '')))
    return False


# ------------------------------------------------------------ failure test

COMPILER_ERR = re.compile(r'^File "[^"]+", lines? \d+(-\d+)?, characters \d+-\d+:', re.M)
# optional prefixes: `uniq -c` counts, `grep -n` line numbers
PFX = r'(?:[ \t]*\d+[ \t]+|\d+[:-])?'
ERROR_LINE = re.compile(r'^' + PFX + r'(?=Error(?: \(warning \d+[^)]*\))?:)', re.M)
MDX_DIFF_HDR = re.compile(r'^File "[^"]+\.(md|mld|t)", line 1, characters 0-0:\s*$', re.M)
EXPECTED_DIFF_HDR = re.compile(r'^File "[^"]+\.expected", line 1, characters 0-0:\s*$', re.M)
OTHER_DIFF_HDR = re.compile(r'^File "[^"]+", line 1, characters 0-0:\s*$', re.M)
EXIT = re.compile(r'^Exit code (\d+)', re.M)


NOT_RUN = re.compile(r'Permission for this command was denied|was blocked by|User rejected|hook error')


def check_error_occurrences(call):
    """Error occurrences that belong to a check (drops shell noise such as
    `ls: x: No such file` and tracebacks of the agent's own edit scripts)."""
    return [o for o in run_causes(call) if o[1] not in ('shell/env', 'edit-script-crash')]


def status(call, classes=None):
    """'fail', 'pass', 'not-run' or 'pass?' (nonzero exit with no check error
    in the output: the code came from a later non-check command such as
    grep or ls, or the output was cut).

    A run fails when its output shows a compiler, dune, MDX, test or
    book-check error (needed because pipes such as `| head` hide dune's
    exit code), or when its exit code is nonzero and the check is the last
    command of the shell call."""
    out = call.get('output') or ''
    if NOT_RUN.search(out[:400]):
        return 'not-run'
    if check_error_occurrences(call):
        return 'fail'
    if call.get('is_error'):
        segs = list(segments(call['input'].get('command', '')))
        last = segs[-1] if segs else ''
        # strip trailing pipes to head/tail/grep: the check is still last
        if any(rx.search(last) for _, rx in CLASS_RULES):
            return 'fail'
        return 'pass?'
    return 'pass'


def failed(call):
    return status(call) == 'fail'


# ------------------------------------------------------ cause classification

def classify_error_text(msg):
    """Classify the text of one compiler/dune error (the 'Error: ...' body
    plus a few lines after)."""
    m = msg
    if re.search(r'^Error: (Cannot find file|I/O error)', m):
        return 'build/env', 'missing file'
    if re.search(r'^Error \(warning (\d+)', m):
        n = re.search(r'^Error \(warning (\d+)', m).group(1)
        return 'compile:warning-as-error', 'w' + n
    if re.search(r'^Error: Syntax error|^Error: Illegal character|^Error: String literal not terminated|'
                 r'^Error: Comment not terminated|^Error: This \'\w+\' might be unmatched|Unclosed', m):
        return 'compile:syntax', None
    if re.search(r'^Error: Unbound (value|module|constructor|type|record field|field|module type|class|type constructor|label|instance variable)', m):
        return 'compile:unbound', re.search(r'^Error: Unbound (\w+( \w+)?)', m).group(1)
    if re.search(r'The label \S+ was expected|labels? ~?\S* (was|were) omitted|This function is applied to arguments\s+in an order different', m):
        return 'compile:other-type', 'labels'
    if re.search(r'^Error: (The constructor|The record field|The field) \S+ (expects|belongs|does not belong)|'
                 r'^Error: This expression has type|^Error: This pattern matches values of type|'
                 r'^Error: The value \S+ has type|^Error: This constant has type|^Error: The type of this|'
                 r'^Error: This expression should not be a function|^Error: The implementation .* does not match', m):
        if 'does not match the interface' in m or 'Signature mismatch' in m:
            return 'compile:other-type', 'signature'
        if re.search(r'^Error: This expression has type .*\n?.*is not a function; it cannot be applied', m) or \
           'It is applied to too many arguments' in m or 'it cannot be applied' in m:
            return 'compile:other-type', 'arity'
        if re.search(r'escape|existential', m):
            return 'compile:other-type', 'gadt/existential'
        return 'compile:type-mismatch', None
    if re.search(r'^Error: Signature mismatch|^Error: The implementation|does not match the interface|'
                 r'^Error: In this `with\' constraint', m):
        return 'compile:other-type', 'signature'
    if re.search(r'escape|existential|rigid|^Error: This type .* should be an instance|^Error: The type constructor \S+ would escape', m):
        return 'compile:other-type', 'gadt/existential/scope'
    if re.search(r'labell?ed|label ~|optional argument|^Error: The function applied to this argument', m):
        return 'compile:other-type', 'labels'
    if re.search(r'applied to too many arguments|is not a function|This function has type|'
                 r'^Error: The constructor \S+ expects \d+ argument', m):
        return 'compile:other-type', 'arity'
    if re.search(r'contains type variables that cannot be generalized|weak type', m):
        return 'compile:other-type', 'value restriction'
    if re.search(r'^Error: (Multiple definition|The type .* is not|This variant|The module|This module|'
                 r'Type \S+ is not|The record|Some record fields are undefined|This record|In this definition|'
                 r'Recursive|This kind|This expression has a function type|The type abbreviation|'
                 r'This type|Types marked|The method|Cannot|This GADT|Unexpected|This match case|'
                 r'Variable \S+ must occur|The variable \S+ on the left|This instance|The \S+ constructor)', m):
        return 'compile:other-type', 'other'
    if re.search(r'^Error: (The constructor \S+ has type|This constructor has type|This expression should not be a|'
                 r'This expression has type)', m):
        return 'compile:type-mismatch', None
    if re.search(r'^Error: Library "[^"]+" in \S+ is hidden|^Error: Library "[^"]+" not found|'
                 r'^Error: The files [\s\S]{0,400}?make inconsistent assumptions|^Error: Unbound library', m):
        return 'build/env', 'missing or hidden library / stale objects'
    if re.search(r'^Error: Another Dune instance', m):
        return 'build/env', 'dune lock'
    if re.search(r'^Error: Module \S+ doesn\'t exist|^Error: Only architecture|^Error: The format for files in this select|'
                 r'is only available since version', m):
        return 'build/env', 'dune configuration'
    if re.search(r'^Error: (Library|Program) "[^"]+" not found|^Error: No rule to make target|'
                 r'^Error: Unknown|^Error: Don\'t know|^Error: Module \S+ in directory|^Error: Conflict|'
                 r'^Error: Multiple rules|^Error: No implementations provided|^Error: The library|'
                 r'^Error: Atom or quoted|^Error: Invalid|^Error: Unable to|^Error: (\S+ )?[Ff]ield|'
                 r'^Error: Dependency cycle|^Error: Required by|^Error: I/O error|^Error: \S+: No such file|'
                 r'^Error: Too many arguments|^Error: The following|^Error: Unknown field|^Error: Module "|'
                 r'^Error: Modules? .* (is|are) (excluded|used in several)|^Error: exception|^Error: The package|'
                 r'^Error: \S+\.\S+ is not', m):
        return 'build/env', 'dune'
    if re.search(r'^Error: (File unavailable|Unbound library|No such file|Cannot find file)', m):
        return 'build/env', 'missing file'
    return 'unclassified', m.split('\n')[0][:80]


def first_error_block(out, start):
    lines = out[start:].split('\n')
    return '\n'.join(lines[:8])


def error_occurrences(out):
    """Yield (position, class, detail, excerpt) for every recognisable error in the output."""
    occ = []
    # compiler errors: 'Error...' lines; walk back to the File header for position
    for m in ERROR_LINE.finditer(out):
        body = out[m.end(): m.end() + 600]
        cls, det = classify_error_text(body)
        # header position = last 'File "' before the Error line, if within 2k chars
        hdr = out.rfind('File "', max(0, m.start() - 2000), m.start())
        pos = hdr if hdr >= 0 else m.start()
        hdr_line = out[pos: out.find('\n', pos)] if hdr >= 0 else ''
        via_mdx = bool(re.search(r'\.md"', hdr_line))
        occ.append((pos, cls, det, out[pos: m.start() + 300], via_mdx))
    # diff fragments whose File header was cut by head/tail/grep
    has_hdr = bool(OTHER_DIFF_HDR.search(out))
    git_diff = re.search(r'^diff --git a/(?!_build)', out, re.M)
    if not has_hdr:
        m = re.search(r'^\+\+\+ b/_build\S*\.exe\.output', out, re.M)
        if m:
            occ.append((m.start(), 'runtime:expected-diff', 'header cut', out[m.start(): m.start() + 600], False))
        else:
            m = re.search(r'^' + PFX + r'(\+\+\+ b/_build\S*\.corrected|\+```mdx-error|[-+]- : |@@ -\d+(,\d+)? \+\d+(,\d+)? @@)', out, re.M)
            if m and not (git_diff and git_diff.start() < m.start()):
                seg = out[m.start(): m.start() + 4000]
                occ.append((m.start(), 'mdx-diff', 'header cut', out[m.start(): m.start() + 600],
                            '\n'.join(re.sub(r'^' + PFX, '', l) for l in seg.split('\n'))))
    # a test stanza whose executable exited nonzero without an OCaml exception
    for m in re.finditer(r'^File "[^"]*dune", line \d+, characters \d+-\d+:\n\s*\d+ \|\s*\((name|test)', out, re.M):
        nxt = out[m.end(): m.end() + 1500]
        if not re.search(r'Fatal error|Exception|^Error', nxt.split('\nFile "')[0], re.M):
            occ.append((m.start(), 'runtime:test-exit', 'test exited nonzero', out[m.start(): m.start() + 500], False))
    # promotion diffs
    for m in OTHER_DIFF_HDR.finditer(out):
        hdr = m.group(0)
        if EXPECTED_DIFF_HDR.match(hdr):
            occ.append((m.start(), 'runtime:expected-diff', None, out[m.start(): m.start() + 600], False))
        elif MDX_DIFF_HDR.match(hdr):
            seg = out[m.end(): m.end() + 4000]
            nxt = OTHER_DIFF_HDR.search(seg)
            if nxt:
                seg = seg[:nxt.start()]
            occ.append((m.start(), 'mdx-diff', None, out[m.start(): m.start() + 600], seg))
        else:
            occ.append((m.start(), 'build/env', 'promotion diff (generated file)', out[m.start(): m.start() + 400], False))
    for m in re.finditer(r'Exception: [A-Z]\w*(\.\w+)*|Fatal error: exception \S+|Uncaught exception\S*', out):
        line = out[m.start(): out.find('\n', m.start()) if out.find('\n', m.start()) > 0 else len(out)]
        k = 'runtime:assert' if ('Assert_failure' in line or 'Assertion failed' in line) else 'runtime:exception'
        if 'Cannot download rescue config' in line:
            occ.append((m.start(), 'build/env', 'library runtime configuration missing', out[max(0, m.start() - 300): m.start() + 200], False))
            continue
        occ.append((m.start(), k, out[m.start(): m.start() + 60].split('\n')[0], out[max(0, m.start() - 200): m.start() + 300], None))
    for m in re.finditer(r'No such package: \S+', out):
        occ.append((m.start(), 'build/env', 'missing library (toplevel #require)', out[max(0, m.start() - 200): m.start() + 200], False))
    for m in re.finditer(r'\[mdx\] Fatal error: [^\n]*', out):
        occ.append((m.start(), 'build/env', 'mdx: invalid code block', out[m.start(): m.start() + 300], False))
    for m in re.finditer(r'^Traceback \(most recent call last\)', out, re.M):
        tb = out[m.start(): m.start() + 1500]
        k = 'edit-script-crash' if re.search(r'File "<(stdin|string)>"', tb) and 'scripts/' not in tb.split('Error')[0] else 'script-crash'
        occ.append((m.start(), k, None, out[m.start(): m.start() + 600], False))
    for m in re.finditer(r'^' + PFX + r'(! (LaTeX Error|Undefined control sequence|Missing|Emergency stop|Package \S+ Error)[^\n]*|Error producing PDF|!  ==> Fatal error occurred)', out, re.M):
        occ.append((m.start(), 'pdf/latex', m.group(0)[:60], out[m.start(): m.start() + 300], False))
    for m in re.finditer(r'^Cannot find file \S+|ocamlfind: Package `[^\']+\' not found', out, re.M):
        occ.append((m.start(), 'build/env', 'missing file or package', out[m.start(): m.start() + 200], False))
    for m in re.finditer(r'Regenerate diagrams:|declares chapter|Figure names must be unique|no font has|'
                         r'nested or unclosed fence|classify block as|skipped block needs|missing \*\*|'
                         r'combined manuscript order|not consecutive from 1|unresolved authoring placeholder|unclosed fence', out):
        occ.append((m.start(), 'book-structure', m.group(0), out[max(0, m.start() - 100): m.start() + 300], False))
    for m in re.finditer(r'Command (timed out|was aborted)|moved to the background', out):
        occ.append((m.start(), 'timeout/background', None, out[m.start(): m.start() + 200], False))
    for m in re.finditer(r'(\(eval\):\d+: )?(command not found|no such file or directory): \S+|No such file or directory', out):
        occ.append((m.start(), 'shell/env', m.group(0)[:80], out[max(0, m.start() - 100): m.start() + 200], False))
    occ.sort(key=lambda x: x[0])
    return occ


def refine_mdx(occ):
    """An MDX diff whose new (+) lines contain a compiler error counts as
    compile-time (via MDX); one whose + lines show an exception counts as
    run-time (via MDX); otherwise it is an output mismatch."""
    pos, cls, det, exc, seg = occ
    if cls != 'mdx-diff':
        return occ
    plus = '\n'.join(l[1:] for l in seg.split('\n') if l.startswith('+'))
    minus = '\n'.join(l[1:] for l in seg.split('\n') if l.startswith('-'))
    m = ERROR_LINE.search(plus)
    if m:
        c, d = classify_error_text(plus[m.start():])
        # an expected error that changed text is still a transcript mismatch
        if not ERROR_LINE.search(minus):
            return (pos, c, d, exc, 'via-mdx')
        return (pos, 'mdx-mismatch', 'error text changed', exc, None)
    if re.search(r'Exception: Assert_failure', plus) and 'Assert_failure' not in minus:
        return (pos, 'runtime:assert', 'via-mdx', exc, 'via-mdx')
    if re.search(r'^Exception: ', plus, re.M) and not re.search(r'^Exception: ', minus, re.M):
        return (pos, 'runtime:exception', 'via-mdx', exc, 'via-mdx')
    pm = [l for l in seg.split('\n') if l.startswith(('+', '-')) and not l.startswith(('+++', '---'))]
    if not pm:
        return (pos, 'mdx-mismatch', 'diff body not shown (output cut)', exc, None)
    first_pm = seg.find('\n' + pm[0])
    ctx = [l for l in seg[:first_pm].split('\n')[-12:] if l.startswith(' ') or l.startswith('@@')]
    # Toplevel transcript: a '# phrase', a phrase ending in ';;' or an
    # output line ('- :', 'val', 'type', 'Exception') next to the change.
    hunk_lines = [l for l in seg.split('\n') if l[:1] in (' ', '+', '-') and not l.startswith(('+++', '---'))]
    toplevel = any(re.match(r'^[ +-](# |- :|val \w|Exception)', l) or l.rstrip().endswith(';;') for l in hunk_lines[:40])
    if any('$MDX file=' in l for l in ctx) or not toplevel:
        # MDX rewrites a plain code block only when it is included from a
        # source file (`<!-- $MDX file=... -->`), so a change there means the
        # chapter's copy and the project file differ.
        return (pos, 'mdx-mismatch', 'included source file out of sync', exc, None)
    if re.sub(r'\s+', '', plus) == re.sub(r'\s+', '', minus):
        return (pos, 'mdx-mismatch', 'toplevel output: line breaks only', exc, None)
    return (pos, 'mdx-mismatch', 'toplevel output differs', exc, None)


def run_causes(call):
    out = call.get('output') or ''
    occ = [refine_mdx(o) for o in error_occurrences(out)]
    return occ


def first_cause(call):
    occ = run_causes(call)
    # skip shell noise if a real check error is present
    real = [o for o in occ if o[1] not in ('shell/env', 'edit-script-crash')]
    if real:
        return real[0]
    if occ:
        return occ[0]
    out = call.get('output') or ''
    m = EXIT.search(out)
    return (0, 'unclassified', 'exit ' + (m.group(1) if m else '?'), out[:300], None)


def top_class(cls):
    return cls.split(':')[0] if cls.startswith('compile') or cls.startswith('runtime') else cls
