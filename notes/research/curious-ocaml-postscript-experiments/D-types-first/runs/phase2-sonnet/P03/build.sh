#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT types.mli parse.mli check.mli eval.mli types.ml parse.ml check.ml eval.ml main.ml -o datalog
