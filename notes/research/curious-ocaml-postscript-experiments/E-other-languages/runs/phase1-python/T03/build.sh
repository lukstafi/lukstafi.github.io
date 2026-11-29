#!/bin/bash
set -e
. ./python-env.sh
"$PYTHON" -m py_compile dtypes.py dlparse.py checks.py engine.py output.py main.py
printf '#!/bin/sh\nexec "%s" -B "$(dirname "$0")/main.py" "$@"\n' "$PYTHON" > datalog
chmod +x datalog
