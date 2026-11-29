#!/bin/bash
set -e
. ./python-env.sh
"$MYPY" --strict --disable-error-code=empty-body dtypes.py lexer.py dparser.py static.py engine.py output.py main.py
