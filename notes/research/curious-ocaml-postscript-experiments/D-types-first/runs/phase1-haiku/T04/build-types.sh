#!/bin/bash
# Compiles the shared types and the interfaces on their own; produces no datalog binary.
set -e
. ./ocaml-env.sh
$OCAMLC -c ast.mli
$OCAMLC -c ast.ml
$OCAMLC -c value.mli
$OCAMLC -c lexer.mli
$OCAMLC -c parser.mli
$OCAMLC -c checks.mli
$OCAMLC -c stratify.mli
$OCAMLC -c db.mli
$OCAMLC -c eval.mli
$OCAMLC -c query.mli
$OCAMLC -c driver.mli
$OCAMLC -c main.mli
