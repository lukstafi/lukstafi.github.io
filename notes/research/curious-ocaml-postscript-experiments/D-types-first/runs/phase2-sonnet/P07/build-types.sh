#!/bin/bash
set -e
. ./ocaml-env.sh
mkdir -p _types
$OCAMLC -c -o _types/ast.cmi ast.mli
$OCAMLC -I _types -c -o _types/reader.cmi reader.mli
$OCAMLC -I _types -c -o _types/check.cmi check.mli
$OCAMLC -I _types -c -o _types/eval.cmi eval.mli
