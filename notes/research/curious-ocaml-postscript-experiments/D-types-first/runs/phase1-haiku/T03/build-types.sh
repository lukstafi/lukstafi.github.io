#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLC -c types.mli
$OCAMLC -c types.ml
$OCAMLC -c lexer.mli
$OCAMLC -c parser.mli
$OCAMLC -c checks.mli
$OCAMLC -c eval.mli
$OCAMLC -c output.mli
