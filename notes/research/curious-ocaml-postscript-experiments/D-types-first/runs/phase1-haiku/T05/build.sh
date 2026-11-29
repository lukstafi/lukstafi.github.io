#!/bin/bash
# Builds ./datalog from the sources, in dependency order.
set -e
cd "$(dirname "$0")"
. ./ocaml-env.sh
$OCAMLOPT value.mli value.ml \
  syntax.mli syntax.ml \
  lexer.mli lexer.ml \
  parser.mli parser.ml \
  db.mli db.ml \
  join.mli join.ml \
  analysis.mli analysis.ml \
  eval.mli eval.ml \
  query.mli query.ml \
  driver.mli driver.ml \
  main.ml -o datalog
