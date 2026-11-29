#!/bin/bash
set -e
. ./ts-env.sh
$TSC --noEmit --strict --target es2022 --module nodenext --types node --skipLibCheck types.ts interfaces.ts
