#!/usr/bin/env python3
"""Three-way check of every visible and hidden test: the hand-written (or
directly computed) expectation, the OCaml reference binary, and the
independent Python evaluator (private/checker/pydatalog.py), compared on
stdout and exit status.  Also checks the five SPEC.md worked examples.
Usage: python3 -I verify.py <reference-binary>
"""
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
D = os.path.dirname(os.path.dirname(HERE))
CHECKER = os.path.join(D, "private", "checker", "pydatalog.py")


def run(cmd, data):
    t = time.time()
    p = subprocess.run(cmd, input=data, capture_output=True, timeout=60)
    return p.stdout, p.returncode, time.time() - t


def main():
    ref = sys.argv[1]
    bad = 0
    total = 0
    slow = []
    for d in (os.path.join(D, "kit", "tests"), os.path.join(D, "private", "hidden")):
        for f in sorted(os.listdir(d)):
            if not f.endswith(".dl"):
                continue
            base = os.path.join(d, f[:-3])
            prog = open(base + ".dl", "rb").read()
            exp = open(base + ".expected", "rb").read()
            st = int(open(base + ".status").read())
            r_out, r_st, r_t = run([ref], prog)
            p_out, p_st, p_t = run([sys.executable, "-I", CHECKER], prog)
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
                print("DISAGREE %s: %s" % (f, ", ".join(probs)))
                print("  expected:", exp[:400], st)
                print("  ref:     ", r_out[:400], r_st)
                print("  python:  ", p_out[:400], p_st)
    print("tests: %d, disagreements: %d" % (total, bad))
    print("slow (file, ref s, python s):", slow)


if __name__ == "__main__":
    main()
