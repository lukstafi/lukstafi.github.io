#!/bin/bash
# Builds ./datalog from the sources in this directory.
set -e
. ./ocaml-env.sh
$OCAMLOPT types.ml lexer.mli lexer.ml parser.mli parser.ml check.mli check.ml eval.mli eval.ml output.mli output.ml main.ml -o datalog
