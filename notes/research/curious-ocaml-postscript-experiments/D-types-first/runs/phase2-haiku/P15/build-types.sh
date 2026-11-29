#!/bin/bash
set -e
. ./ocaml-env.sh
mkdir -p _t && cp types.ml parse.mli check.mli eval.mli _t/ && cd _t
$OCAMLC -c types.ml parse.mli check.mli eval.mli
