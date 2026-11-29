#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT -w -a ast.mli ast.ml reader.mli reader.ml check.mli check.ml eval.mli eval.ml main.ml -o datalog
