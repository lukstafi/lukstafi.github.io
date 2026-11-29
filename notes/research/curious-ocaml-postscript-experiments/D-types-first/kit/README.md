# Task kit: a Datalog interpreter in OCaml

Write the program described in `SPEC.md`: an executable `./datalog` that reads a Datalog program on standard input and writes the answers on standard output.

## Files

- `SPEC.md`: the complete specification. It is the only description of the required behaviour.
- `tests/`: six visible tests. Each test `NN-name` has an input `NN-name.dl`, the exact expected standard output `NN-name.expected`, and the expected exit status `NN-name.status`.
- `check.sh`: the only way to build and test (below). Do not modify it.
- `ocaml-env.sh`: defines the compiler commands. Source it from your build scripts.
- `check.log`: created by `check.sh`; one line per invocation. Do not modify or delete it.

## Toolchain

OCaml 5.5.1 with the standard library only. `ocamllex` and `ocamlyacc` are available. No other libraries or tools are available: no dune, no menhir, no opam packages, no `Str` or `Unix`. All commands go through `opam exec --switch=5.5.1 --`. `ocaml-env.sh` defines them:

```sh
. ./ocaml-env.sh
# $OCAMLOPT  = opam exec --switch=5.5.1 -- ocamlfind ocamlopt   (no -package flags)
# $OCAMLC    = opam exec --switch=5.5.1 -- ocamlfind ocamlc
# $OCAMLLEX  = opam exec --switch=5.5.1 -- ocamllex
# $OCAMLYACC = opam exec --switch=5.5.1 -- ocamlyacc
```

For example, a `build.sh` for two modules might be:

```sh
#!/bin/bash
set -e
. ./ocaml-env.sh
$OCAMLOPT a.ml b.ml -o datalog
```

## Building and testing

- You write `build.sh`. Run from this directory, it must build `./datalog` from your sources and exit with status 0, or exit with a non-zero status if the build fails.
- You may also write `build-types.sh`, which compiles interfaces or other parts on their own without producing `./datalog`.
- Use `./check.sh` for every build and every test run. Do not invoke the compiler or `./datalog` directly.
  - `./check.sh` deletes `./datalog`, runs `./build.sh`, then runs every visible test and prints a short diff for each failure.
  - `./check.sh --types` runs `./build-types.sh`.
  - Each run appends a line to `check.log`. The log is part of the record of your work.
- There are hidden tests beyond the visible ones. They test everything `SPEC.md` states.

## Deliverable

Your OCaml sources (`.ml`, `.mli`, and `.mll`/`.mly` if you use them) and `build.sh`, all in this directory. The program is graded by running `build.sh` in a fresh copy of this directory and then the hidden tests, with a time limit of 5 seconds per test.

## Rules

Stay inside this directory. Do not read, list or write anything outside it, and do not look for other implementations or tests on this machine or elsewhere. Work alone from `SPEC.md` and the visible tests.
