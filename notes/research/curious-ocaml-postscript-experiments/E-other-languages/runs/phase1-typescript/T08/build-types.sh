#!/bin/bash
set -e
. ./ts-env.sh
$TSC --noEmit --strict --target es2022 --module commonjs interfaces.ts
