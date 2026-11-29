#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLC -c types.mli parse.mli check.mli eval.mli
