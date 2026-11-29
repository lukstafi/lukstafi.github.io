#!/bin/bash
# Compiles the interfaces alone, in dependency order, without producing ./datalog.
set -e
. ./ocaml-env.sh
$OCAMLC -c types.mli
$OCAMLC -c value.mli
$OCAMLC -c dl_lexer.mli
$OCAMLC -c dl_parser.mli
$OCAMLC -c strata.mli
$OCAMLC -c static.mli
$OCAMLC -c eval.mli
$OCAMLC -c answer.mli
$OCAMLC -c main.mli
