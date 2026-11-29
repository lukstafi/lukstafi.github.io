#!/bin/bash
set -e
. ./ocaml-env.sh
mkdir -p _bt
cp types.ml parse.mli check.mli eval.mli output.mli _bt/
cd _bt
$OCAMLC -c types.ml
$OCAMLC -c parse.mli check.mli eval.mli output.mli
