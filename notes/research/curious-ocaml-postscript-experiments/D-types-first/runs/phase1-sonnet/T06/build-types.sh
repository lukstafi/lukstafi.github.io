#!/bin/bash
set -e
. ./ocaml-env.sh
mkdir -p _t
cp types.mli parse.mli check.mli eval.mli _t/
cd _t
$OCAMLC -c types.mli parse.mli check.mli eval.mli
