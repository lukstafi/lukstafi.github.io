#!/bin/bash
set -e
. ./ocaml-env.sh
mkdir -p _b
cp types.ml types.mli parse.ml parse.mli check.ml check.mli eval.ml eval.mli main.ml _b/
cd _b
$OCAMLOPT -w -a types.mli types.ml parse.mli parse.ml check.mli check.ml eval.mli eval.ml main.ml -o ../datalog
