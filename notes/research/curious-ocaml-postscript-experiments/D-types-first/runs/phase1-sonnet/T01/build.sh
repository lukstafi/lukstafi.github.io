#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT types.ml parse.mli parse.ml check.mli check.ml eval.mli eval.ml output.mli output.ml main.ml -o datalog
