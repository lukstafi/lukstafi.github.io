#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT types.mli types.ml lexer.mli lexer.ml parser.mli parser.ml checks.mli checks.ml eval.mli eval.ml output.mli output.ml main.ml -o datalog
