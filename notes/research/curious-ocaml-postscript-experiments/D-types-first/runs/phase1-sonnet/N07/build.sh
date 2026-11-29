#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT datalog.ml -o datalog
