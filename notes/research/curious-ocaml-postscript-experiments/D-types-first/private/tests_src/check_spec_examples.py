#!/usr/bin/env python3
"""Runs the worked examples of kit/SPEC.md section 7 through the reference
binary and the Python evaluator and compares with the outputs printed in the
spec.  Usage: python3 -I check_spec_examples.py <reference-binary>"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
D = os.path.dirname(os.path.dirname(HERE))
spec = open(os.path.join(D, "kit", "SPEC.md")).read()
sec = spec[spec.index("## 7. Worked examples"):]
cases = []
for m in re.finditer(r"Input:\n```\n(.*?)```\nOutput \(exit status (\d)\):\n```\n(.*?)```", sec, re.S):
    cases.append((m.group(1), m.group(3), int(m.group(2))))
for m in re.finditer(r"^\| `([^`]*)` \| `(error: [a-z]+)`", sec, re.M):
    cases.append((m.group(1), m.group(2) + "\n", 1))
checker = os.path.join(D, "private", "checker", "pydatalog.py")
bad = 0
for prog, out, st in cases:
    for cmd in ([sys.argv[1]], [sys.executable, "-I", checker]):
        p = subprocess.run(cmd, input=prog.encode(), capture_output=True)
        if (p.stdout.decode(), p.returncode) != (out, st):
            bad += 1
            print("MISMATCH", cmd[-1], repr(prog[:60]), repr(p.stdout.decode()), p.returncode)
print("spec examples: %d cases, %d mismatches" % (len(cases), bad))
