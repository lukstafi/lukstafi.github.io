#!/bin/bash
set -e
. ./ts-env.sh
rm -rf out
$TSC -p tsconfig.json
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/out/main.js" "$@"\n' "$NODE" > datalog
chmod +x datalog
