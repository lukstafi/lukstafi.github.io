#!/bin/bash
set -e
. ./ts-env.sh
$TSC -p tsconfig.types.json
