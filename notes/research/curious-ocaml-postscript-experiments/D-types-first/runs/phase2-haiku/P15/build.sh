#!/bin/bash
set -e
. ./ocaml-env.sh
mkdir -p _b && cp types.ml parse.mli parse.ml check.mli check.ml eval.mli eval.ml main.ml _b/ && cd _b
$OCAMLOPT types.ml parse.mli parse.ml check.mli check.ml eval.mli eval.ml main.ml -o ../datalog
