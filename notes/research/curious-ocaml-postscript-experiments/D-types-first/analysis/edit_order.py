#!/usr/bin/env python3
"""Heuristic: did each extender change type definitions in its first source edit?

Usage: python3 -I edit_order.py <D> <subagents-dir> <agents-phase2.tsv>
For each extender: the constructors its phase 2 sources add (metrics.declarations,
phase 1 vs phase 2); then, in transcript order, the tool calls that modify a
source file (Write/Edit on *.ml/*.mli, or a Bash command that writes files with
cat >, tee, sed -i, perl -i, python, or apply/patch and mentions .ml).  A call
"touches types" when its payload contains an added constructor right after `|`,
`=` or `of`-less type position (regex  (\\||=)\\s*Ctor\\b ) in a line that also
does not start with `let`/`match` patterns... simplified: the payload contains a
line matching ^\\s*(type .*=.*|\\|)\\s*Ctor\\b for an added constructor.
Prints: code, number of modifying calls, index of first call touching types,
whether the first modifying call touches types, and whether it also touches
non-type code (payload lines other than type lines).
"""
import csv, json, os, re, sys
sys.dont_write_bytecode = True
D, sub, mp = sys.argv[1:4]
sys.path.insert(0, os.path.join(D, "private"))
import metrics
mapping = {r["code"]: r for r in csv.DictReader(open(os.path.join(D, "private2", "mapping.csv")))}


def ctors(d):
    out = set()
    for f in os.listdir(d):
        if f.endswith((".ml", ".mli")):
            code, _ = metrics.strip(open(os.path.join(d, f), errors="replace").read())
            out |= set(metrics.declarations(metrics.tokens(code))[1])
    return out


for line in open(mp):
    aid, label, rd = line.rstrip("\n").split("\t")
    model, code = label.split("/")
    orig = mapping[code]["original_run"].split("/")[1]
    added = ctors(os.path.join(D, "runs", "phase2-" + model, code)) - ctors(os.path.join(D, "runs", "phase1-sonnet", orig))
    pat = re.compile(r"^\s*(type\s+\w+\s*=.*?|\|?.*\|)\s*(%s)\b" % "|".join(map(re.escape, sorted(added)))) if added else None
    calls = []
    for l in open(os.path.join(sub, "agent-%s.jsonl" % aid)):
        e = json.loads(l); m = e.get("message") or {}
        if e.get("type") != "assistant" or not isinstance(m.get("content"), list):
            continue
        for c in m["content"]:
            if c.get("type") != "tool_use":
                continue
            inp = c.get("input", {})
            if c["name"] in ("Write", "Edit") and str(inp.get("file_path", "")).endswith((".ml", ".mli")):
                payload = inp.get("content") or inp.get("new_string") or ""
            elif c["name"] == "Bash" and re.search(r"cat\s*>|tee |sed -i|perl -[pi]|python3?|patch|apply", inp.get("command", "")) and ".ml" in inp.get("command", ""):
                payload = inp["command"]
            else:
                continue
            lines = payload.splitlines()
            tl = [x for x in lines if pat and pat.search(x)]
            calls.append((bool(tl), len(lines) - len(tl) > 3))
    first_t = next((i for i, (t, _) in enumerate(calls, 1) if t), None)
    print("%s\t%s\tadded=%s\tmod_calls=%d\tfirst_types_call=%s\tfirst_call_types=%s\tfirst_call_also_code=%s" % (
        label, orig, ",".join(sorted(added)), len(calls), first_t, calls[0][0] if calls else None, calls[0][1] if calls else None))
