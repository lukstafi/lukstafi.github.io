#!/bin/bash
# Builds ./datalog from the interfaces and implementations, in dependency order.
set -e
. ./ocaml-env.sh
$OCAMLOPT types.mli types.ml \
  value.mli value.ml \
  dl_lexer.mli dl_lexer.ml \
  dl_parser.mli dl_parser.ml \
  strata.mli strata.ml \
  static.mli static.ml \
  eval.mli eval.ml \
  answer.mli answer.ml \
  main.mli main.ml \
  -o datalog
