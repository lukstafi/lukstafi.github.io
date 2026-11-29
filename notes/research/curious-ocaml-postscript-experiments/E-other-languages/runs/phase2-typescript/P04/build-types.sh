#!/bin/bash
set -e
. ./ts-env.sh
$TSC --ignoreConfig --noEmit --strict --target es2022 --module commonjs --types node types.ts
