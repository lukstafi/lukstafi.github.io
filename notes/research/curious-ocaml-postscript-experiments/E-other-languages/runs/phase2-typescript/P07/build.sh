#!/bin/bash
set -e
. ./ts-env.sh
$TSC --target es2022 --module commonjs --strict --types node --skipLibCheck --outDir out main.ts
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/out/main.js" "$@"\n' "$NODE" > datalog
chmod +x datalog
