#!/bin/bash
set -e
. ./ts-env.sh
rm -rf out
$TSC --strict --target es2022 --module commonjs --types node --outDir out main.ts
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/out/main.js" "$@"\n' "$NODE" > datalog
chmod +x datalog
