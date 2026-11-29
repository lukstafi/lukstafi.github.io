#!/bin/bash
# Usage: check.sh File.lean   -- runs Lean, logs one line, prints output.
F="$1"
X=/private/tmp/claude-501/-Users-lukstafi-lukstafi-github-io-worktrees-interesting-bhaskara-9fa575/0d1804c0-6e7c-45a7-8905-a8447a7005de/scratchpad/expB
LOG="$X/check.log"
OUT="$X/out/$(basename "$F").$(date +%s).txt"
T0=$(python3 -c 'import time;print(time.time())')
~/.elan/bin/lean "$F" > "$OUT" 2>&1
S=$?
T1=$(python3 -c 'import time;print(time.time())')
W=$(python3 -c "print(f'{$T1-$T0:.2f}')")
E=$(grep -c 'error' "$OUT")
if grep -qw sorry "$F"; then SO=yes; else SO=no; fi
echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) $(basename "$F") exit=$S wall=${W}s errors=$E sorry=$SO" >> "$LOG"
cat "$OUT"
echo "[check] exit=$S wall=${W}s errors=$E sorry=$SO"
