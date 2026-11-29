#!/bin/bash
set -e
. ./python-env.sh
"$MYPY" --strict --disable-error-code=empty-body dl_types.py dl_parser.py dl_checks.py dl_engine.py dl_output.py main.py
