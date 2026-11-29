#!/bin/bash
set -e
. ./ts-env.sh
$TSC --ignoreConfig --noEmit --strict --target es2022 --module nodenext --allowImportingTsExtensions --types node types.ts interfaces.ts
