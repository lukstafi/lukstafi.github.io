#!/bin/bash
set -e
. ./python-env.sh
"$MYPY" --strict --disable-error-code=empty-body dtypes.py dlparse.py checks.py engine.py output.py main.py
