#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT ast.ml value.ml lexer.ml parser.ml checks.ml stratify.ml db.ml eval.ml query.ml driver.ml main.ml -o datalog
