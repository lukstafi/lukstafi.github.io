#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT ast.mli ast.ml lexer.mli lexer.ml parser.mli parser.ml check.mli check.ml eval.mli eval.ml query.mli query.ml main.ml -o datalog
