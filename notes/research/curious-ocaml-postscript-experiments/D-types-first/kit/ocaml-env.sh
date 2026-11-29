# Source this file from build.sh (and build-types.sh):   . ./ocaml-env.sh
# It defines the only OCaml commands to use (OCaml 5.5.1, standard library only).
OCAML_RUN="opam exec --switch=5.5.1 --"
OCAMLOPT="$OCAML_RUN ocamlfind ocamlopt"   # native compiler; do not pass -package
OCAMLC="$OCAML_RUN ocamlfind ocamlc"       # bytecode compiler, e.g. for compiling .mli files alone
OCAMLLEX="$OCAML_RUN ocamllex"
OCAMLYACC="$OCAML_RUN ocamlyacc"
