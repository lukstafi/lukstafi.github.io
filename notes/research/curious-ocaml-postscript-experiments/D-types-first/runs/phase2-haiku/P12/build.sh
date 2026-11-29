#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT -O3 datalog.ml -o datalog 2>/dev/null || $OCAMLOPT datalog.ml -o datalog
