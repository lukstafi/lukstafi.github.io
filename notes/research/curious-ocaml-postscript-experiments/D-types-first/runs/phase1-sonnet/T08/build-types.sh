#!/bin/bash
set -e
. ./ocaml-env.sh
mkdir -p _t && cp types.mli parser.mli check.mli eval.mli _t/ && cd _t
$OCAMLC -c types.mli
$OCAMLC -c parser.mli check.mli eval.mli
cd .. && rm -rf _t
