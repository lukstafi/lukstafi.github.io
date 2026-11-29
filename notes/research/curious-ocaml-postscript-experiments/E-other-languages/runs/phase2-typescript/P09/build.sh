#!/bin/bash
set -e
. ./ts-env.sh
$TSC --strict --target es2022 --module nodenext --types node --skipLibCheck --outDir out main.ts
cat > out/package.json <<'EOP'
{"type":"commonjs"}
EOP
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/out/main.js" "$@"\n' "$NODE" > datalog
chmod +x datalog
