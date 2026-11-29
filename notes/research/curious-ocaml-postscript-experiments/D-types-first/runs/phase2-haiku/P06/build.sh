#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT -w -a types.mli types.ml parser.mli parser.ml check.mli check.ml eval.mli eval.ml main.ml -o datalog
rm -f *.cmi *.cmx *.o
