#!/bin/bash
# Builds ./datalog from the interfaces and implementations, in dependency order.
set -e
. ./ocaml-env.sh
$OCAMLOPT value.mli value.ml ast.mli ast.ml lexer.mli lexer.ml parser.mli parser.ml \
  db.mli db.ml matching.mli matching.ml stratify.mli stratify.ml check.mli check.ml \
  eval.mli eval.ml query.mli query.ml main.mli main.ml -o datalog
