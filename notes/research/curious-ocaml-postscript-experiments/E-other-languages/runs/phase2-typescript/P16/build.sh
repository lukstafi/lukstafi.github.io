#!/bin/bash
set -e
. ./ts-env.sh
$TSC -p tsconfig.json
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/main.js" "$@"\n' "$NODE" > datalog
chmod +x datalog
