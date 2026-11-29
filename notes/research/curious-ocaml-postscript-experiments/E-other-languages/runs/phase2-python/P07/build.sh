#!/bin/bash
set -e
. ./python-env.sh
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/main.py" "$@"\n' "$PYTHON" > datalog
chmod +x datalog
