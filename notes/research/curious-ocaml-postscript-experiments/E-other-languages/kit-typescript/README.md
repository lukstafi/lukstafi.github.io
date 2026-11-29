# Task kit: a Datalog interpreter in TypeScript

Write the program described in `SPEC.md`: an executable `./datalog` that reads a Datalog program on standard input and writes the answers on standard output.

## Files

- `SPEC.md`: the complete specification. It is the only description of the required behaviour.
- `tests/`: six visible tests. Each test `NN-name` has an input `NN-name.dl`, the exact expected standard output `NN-name.expected`, and the expected exit status `NN-name.status`.
- `check.sh`: the only way to build and test (below). Do not modify it.
- `ts-env.sh`: defines the compiler and runtime commands. Source it from your build scripts.
- `check.log`: created by `check.sh`; one line per invocation. Do not modify or delete it.

## Toolchain

TypeScript 7.0.2, compiled with `tsc` and run with Node.js v25.8.2, with Node's built-in modules only. No other packages are available: no `npm install`, no third-party modules, no bundlers. The type declarations of Node's built-in modules (`@types/node`) are available to the compiler. `ts-env.sh` defines the commands with absolute paths:

```sh
. ./ts-env.sh
# $TSC  = the TypeScript compiler
# $NODE = the Node.js runtime
```

`build.sh` compiles your sources with `$TSC` and leaves an executable `./datalog`, a launcher that runs the compiled JavaScript with `$NODE`. You provide a `tsconfig.json` or compiler flags, and you choose the compiler options. For example, a `build.sh` for a program whose main module is `main.ts` might be:

```sh
#!/bin/bash
set -e
. ./ts-env.sh
$TSC main.ts
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/main.js" "$@"\n' "$NODE" > datalog
chmod +x datalog
```

## Building and testing

- You write `build.sh`. Run from this directory, it must build `./datalog` from your sources and exit with status 0, or exit with a non-zero status if the build fails.
- You may also write `build-types.sh`, which compiles some or all of your sources on their own without producing `./datalog`.
- Use `./check.sh` for every build and every test run. Do not invoke the compiler, `node` or `./datalog` directly.
  - `./check.sh` deletes `./datalog`, runs `./build.sh`, then runs every visible test and prints a short diff for each failure.
  - `./check.sh --types` runs `./build-types.sh`.
  - Each run appends a line to `check.log`. The log is part of the record of your work.
- There are hidden tests beyond the visible ones. They test everything `SPEC.md` states.

## Deliverable

Your TypeScript sources (`.ts`), any `tsconfig.json`, and `build.sh`, all in this directory. The program is graded by running `build.sh` in a fresh copy of this directory containing only your sources and scripts (no `./datalog`, no compiled JavaScript or other generated files), and then the hidden tests, with a time limit of 5 seconds per test.

## Rules

Stay inside this directory. Do not read, list or write anything outside it, and do not look for other implementations or tests on this machine or elsewhere. Work alone from `SPEC.md` and the visible tests.
