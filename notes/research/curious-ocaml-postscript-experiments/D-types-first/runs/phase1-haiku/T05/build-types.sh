#!/bin/bash
# Compiles the interfaces and the type-only module on their own, in dependency order.
set -e
cd "$(dirname "$0")"
. ./ocaml-env.sh
$OCAMLC -c value.mli
$OCAMLC -c syntax.mli
$OCAMLC -c syntax.ml
$OCAMLC -c lexer.mli
$OCAMLC -c parser.mli
$OCAMLC -c db.mli
$OCAMLC -c join.mli
$OCAMLC -c analysis.mli
$OCAMLC -c eval.mli
$OCAMLC -c query.mli
$OCAMLC -c driver.mli
