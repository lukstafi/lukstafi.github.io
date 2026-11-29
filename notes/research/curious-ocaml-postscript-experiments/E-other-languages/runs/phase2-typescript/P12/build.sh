#!/bin/bash
set -e
. ./ts-env.sh
$TSC main.ts --target es2022 --module nodenext --strict --types node
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/main.js" "$@"\n' "$NODE" > datalog
chmod +x datalog
