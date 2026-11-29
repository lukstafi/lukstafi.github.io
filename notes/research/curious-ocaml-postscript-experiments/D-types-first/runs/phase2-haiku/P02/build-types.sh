#!/bin/bash
set -e
. ./ocaml-env.sh
rm -rf _t && mkdir _t && cp ast.ml parse.mli check.mli eval.mli query.mli _t/
cd _t
$OCAMLC -c ast.ml parse.mli check.mli eval.mli query.mli
cd .. && rm -rf _t
