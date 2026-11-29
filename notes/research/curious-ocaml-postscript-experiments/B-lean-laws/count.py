"""Line counts for a Lean file. Method: count non-blank lines that are not
comments (lines starting with `--`, and lines inside /- ... -/ blocks).
Classes: program = between `-- PROGRAM` and `-- END PROGRAM`;
statements = between `-- STATEMENTS...` and `-- END STATEMENTS` (definitions of
invariants and assumptions), plus each theorem's header from `theorem` up to and
including the line where its `:=` occurs (or up to its first `|` line, for
proofs by pattern matching); proof = the remaining lines of a
theorem until the next top-level command; other = everything else (namespace,
variable, examples, #print, instances)."""
import sys, re
def count(path):
    c = dict(program=0, statements=0, proof=0, other=0)
    mode = None; inblock = False; inthm = None
    for raw in open(path):
        line = raw.rstrip('\n'); s = line.strip()
        if s.startswith('-- PROGRAM'): mode = 'program'; continue
        if s.startswith('-- END PROGRAM') or s.startswith('-- END STATEMENTS'): mode = None; continue
        if s.startswith('-- STATEMENTS'): mode = 'statements'; continue
        if inblock:
            if '-/' in s: inblock = False
            continue
        if s.startswith('/-'):
            if '-/' not in s[2:]: inblock = True
            continue
        if not s or s.startswith('--'): continue
        toplevel = not line.startswith(' ')
        if toplevel:
            inthm = None
            if re.match(r'(private )?theorem ', s): inthm = 'header'
        if mode: c[mode] += 1; continue
        if inthm == 'header' and s.startswith('|'):
            inthm = 'proof'   # proof by pattern matching: no `:=` in the header
        if inthm == 'header':
            c['statements'] += 1
            if ':=' in s: inthm = 'proof'
            continue
        if inthm == 'proof': c['proof'] += 1; continue
        c['other'] += 1
    return c
for p in sys.argv[1:]:
    print(p, count(p))
