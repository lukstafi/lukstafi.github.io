#!/bin/bash
# Compiles the interfaces alone, in dependency order, to check the work types.
set -e
. ./ocaml-env.sh
$OCAMLC -c value.mli
$OCAMLC -c ast.mli
$OCAMLC -c lexer.mli
$OCAMLC -c parser.mli
$OCAMLC -c db.mli
$OCAMLC -c matching.mli
$OCAMLC -c stratify.mli
$OCAMLC -c check.mli
$OCAMLC -c eval.mli
$OCAMLC -c query.mli
$OCAMLC -c main.mli
