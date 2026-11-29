#!/usr/bin/env python3
"""Three-way check for phase 2: the hand-written (or directly computed)
expectation, the extended OCaml reference binary, and the independent Python
evaluator (private2/checker/pydatalog2.py), compared byte for byte on stdout
and exit status.  Covers private2/hidden2, kit2/tests-ext and the six phase 1
visible tests (kit/tests).  Then checks the worked examples of SPEC-EXT.md
section 6 (examples 6-9) and the two SPEC.md examples SPEC-EXT says change.

Usage: python3 -I verify2.py <extended-reference-binary>
Exit status 0 when everything agrees, 1 otherwise.
"""
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
D = os.path.dirname(os.path.dirname(HERE))
CHECKER = os.path.join(D, "private2", "checker", "pydatalog2.py")
DIRS = [os.path.join(D, "kit", "tests"), os.path.join(D, "kit2", "tests-ext"),
        os.path.join(D, "private2", "hidden2")]


def run(cmd, data):
    t = time.time()
    p = subprocess.run(cmd, input=data, capture_output=True, timeout=60)
    return p.stdout, p.returncode, time.time() - t


def both(ref, prog):
    return run([ref], prog), run([sys.executable, "-I", CHECKER], prog)


def tests(ref):
    bad = total = 0
    slow = []
    for d in DIRS:
        for f in sorted(os.listdir(d)):
            if not f.endswith(".dl"):
                continue
            base = os.path.join(d, f[:-3])
            prog = open(base + ".dl", "rb").read()
            exp = open(base + ".expected", "rb").read()
            st = int(open(base + ".status").read())
            (r_out, r_st, r_t), (p_out, p_st, p_t) = both(ref, prog)
            total += 1
            if r_t > 0.5 or p_t > 5:
                slow.append((f, round(r_t, 3), round(p_t, 2)))
            probs = []
            if (r_out, r_st) != (exp, st):
                probs.append("reference")
            if (p_out, p_st) != (exp, st):
                probs.append("python")
            if probs:
                bad += 1
                print("DISAGREE %s/%s: %s" % (os.path.basename(d), f, ", ".join(probs)))
                print("  expected:", exp[:400], st)
                print("  ref:     ", r_out[:400], r_st)
                print("  python:  ", p_out[:400], p_st)
    print("tests: %d, disagreements: %d" % (total, bad))
    print("slow (file, ref s, python s):", slow)
    return bad


def spec_cases():
    """Examples 6-9 of SPEC-EXT.md, and SPEC.md examples 3 and 5 with the
    outputs SPEC-EXT.md section 6 gives for them."""
    ext = open(os.path.join(D, "kit2", "SPEC-EXT.md")).read()
    sec = ext[ext.index("## 6. Worked examples"):]
    cases = []
    for m in re.finditer(r"### (Example \d+).*?Input:\n```\n(.*?)```\nOutput \(exit status (\d)\):\n```\n(.*?)```",
                         sec, re.S):
        cases.append((m.group(1), m.group(2), m.group(4), int(m.group(3))))
    for m in re.finditer(r"^\| `([^`]*)` \| `(error: [a-z]+)`", sec, re.M):
        cases.append(("Example 9", m.group(1), m.group(2) + "\n", 1))
    spec = open(os.path.join(D, "kit", "SPEC.md")).read()
    s7 = spec[spec.index("## 7. Worked examples"):]
    ex3 = re.search(r"### Example 3.*?Input:\n```\n(.*?)```", s7, re.S).group(1)
    cases.append(("SPEC Example 3 (changed)", ex3, "error: undefined\n", 1))
    cases.append(("SPEC Example 5 row 4 (changed)", "q(a). p(X) :- q(X), not r(Y).", "error: undefined\n", 1))
    # every other SPEC.md example is claimed unchanged: run it with its SPEC.md output
    for m in re.finditer(r"### (Example \d).*?Input:\n```\n(.*?)```\nOutput \(exit status (\d)\):\n```\n(.*?)```",
                         s7, re.S):
        if m.group(1) != "Example 3":
            cases.append(("SPEC %s (unchanged)" % m.group(1), m.group(2), m.group(4), int(m.group(3))))
    for m in re.finditer(r"^\| `([^`]*)` \| `(error: [a-z]+)`", s7, re.M):
        if m.group(1) != "q(a). p(X) :- q(X), not r(Y).":
            cases.append(("SPEC Example 5 (unchanged)", m.group(1), m.group(2) + "\n", 1))
    return cases


def examples(ref):
    cases = spec_cases()
    bad = 0
    for label, prog, out, st in cases:
        for who, (o, s, _) in zip(("reference", "python"), both(ref, prog.encode())):
            if (o.decode("latin-1"), s) != (out, st):
                bad += 1
                print("MISMATCH %s %s %r -> %r %d" % (label, who, prog[:60], o.decode("latin-1"), s))
    print("spec examples: %d cases (x2 implementations), %d mismatches" % (len(cases), bad))
    return bad


if __name__ == "__main__":
    ref = os.path.abspath(sys.argv[1])
    b = tests(ref) + examples(ref)
    sys.exit(1 if b else 0)
