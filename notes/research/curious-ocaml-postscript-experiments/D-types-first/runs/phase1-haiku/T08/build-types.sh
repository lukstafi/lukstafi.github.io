#!/bin/bash
# Compiles the interfaces alone, in dependency order.
set -e
. ./ocaml-env.sh
$OCAMLC -c value.mli ast.mli lexer.mli parser.mli arity.mli safety.mli stratify.mli matcher.mli db.mli eval.mli query.mli
