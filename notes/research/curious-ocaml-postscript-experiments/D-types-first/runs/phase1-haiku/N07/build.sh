#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT main.ml -o datalog
rm -f main.cm* main.o
