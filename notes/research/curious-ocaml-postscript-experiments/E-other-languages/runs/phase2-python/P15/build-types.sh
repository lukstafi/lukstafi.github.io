#!/bin/bash
set -e
. ./python-env.sh
"$MYPY" --strict --disable-error-code=empty-body --cache-dir=/dev/null dltypes.py lexer.py parser.py checks.py engine.py render.py main.py
