#!/bin/bash
# Compiles the types and the interfaces alone; produces no ./datalog.
set -e
. ./ocaml-env.sh
$OCAMLC -c types.ml
$OCAMLC -c lexer.mli
$OCAMLC -c parser.mli
$OCAMLC -c check.mli
$OCAMLC -c eval.mli
$OCAMLC -c output.mli
