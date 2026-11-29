#!/usr/bin/env python3
"""Draw the validation sample of failed runs (fixed seed) and write, for each,
the command head, the script's classification and the output text around
the first cause, for reading by hand.

Run:  python3 -I validate_sample.py DATADIR [N] [SEED]
Writes DATADIR/validation_sample.txt (contains transcript text).
"""
import json, os, random, sys

d = sys.argv[1]
n = int(sys.argv[2]) if len(sys.argv) > 2 else 40
seed = int(sys.argv[3]) if len(sys.argv) > 3 else 20261128
calls = {}
for l in open(os.path.join(d, 'calls.jsonl')):
    c = json.loads(l)
    calls[c['id']] = c
runs = json.load(open(os.path.join(d, 'runs.json')))
fails = [r for r in runs if r['failed']]
random.seed(seed)
sample = random.sample(fails, min(n, len(fails)))
with open(os.path.join(d, 'validation_sample.txt'), 'w') as o:
    for k, r in enumerate(sample, 1):
        out = calls[r['id']]['output'] or ''
        o.write(f"=== S{k} id={r['id']} agent={r['agent']} class={r['cls']} exit_flag={r['exit_flag']}\n")
        o.write(f"AUTO: {r['cause']} | {r['cause_detail']}\n")
        o.write('CMD: ' + r['cmd'].replace('\n', ' ')[:300] + '\n')
        o.write('OUT (first 1400 chars):\n' + out[:1400] + '\n\n')
print('sample of', len(sample), 'from', len(fails), 'failed runs; seed', seed)
