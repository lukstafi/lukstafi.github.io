#!/bin/bash
set -e
. ./ocaml-env.sh
mkdir -p _types
$OCAMLC -c -o _types/types.cmo types.ml
$OCAMLC -I _types -c -o _types/parse.cmi parse.mli
$OCAMLC -I _types -c -o _types/check.cmi check.mli
$OCAMLC -I _types -c -o _types/eval.cmi eval.mli
