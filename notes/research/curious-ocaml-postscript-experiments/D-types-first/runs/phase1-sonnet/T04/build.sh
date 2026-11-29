#!/bin/bash
set -e
. ./ocaml-env.sh
rm -rf _b && mkdir _b && cp *.ml *.mli _b/
cd _b
$OCAMLOPT ast.ml parse.mli parse.ml check.mli check.ml eval.mli eval.ml query.mli query.ml main.ml -o ../datalog
cd .. && rm -rf _b
