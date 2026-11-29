#!/bin/bash
set -e
. ./python-env.sh
"$MYPY" --strict --disable-error-code=empty-body dtypes.py lexer.py dparse.py static.py engine.py render.py main.py
