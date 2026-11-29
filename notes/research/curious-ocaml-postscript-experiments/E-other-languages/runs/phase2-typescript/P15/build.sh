#!/bin/bash
set -e
. ./ts-env.sh
$TSC --target es2022 --module nodenext --moduleResolution nodenext --strict --types node main.ts
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/main.js" "$@"\n' "$NODE" > datalog
chmod +x datalog
