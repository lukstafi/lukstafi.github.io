#!/bin/bash
# Compiles the interfaces alone, in dependency order; produces no ./datalog.
set -e
. ./ocaml-env.sh
$OCAMLC -c ast.mli
$OCAMLC -c lexer.mli
$OCAMLC -c parser.mli
$OCAMLC -c check.mli
$OCAMLC -c eval.mli
$OCAMLC -c query.mli
