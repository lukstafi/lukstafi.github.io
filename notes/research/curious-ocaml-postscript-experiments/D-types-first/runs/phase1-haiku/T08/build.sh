#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT value.mli value.ml ast.mli ast.ml lexer.mli lexer.ml parser.mli parser.ml \
  arity.mli arity.ml safety.mli safety.ml stratify.mli stratify.ml \
  matcher.mli matcher.ml db.mli db.ml eval.mli eval.ml query.mli query.ml \
  main.ml -o datalog
