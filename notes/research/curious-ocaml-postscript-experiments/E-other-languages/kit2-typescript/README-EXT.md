# Task kit, part 2: extending the Datalog interpreter

This directory holds a working TypeScript implementation of the program described in `SPEC.md`, written by someone else, with its build script. Your task is to change it so that it implements the extension described in `SPEC-EXT.md`: string constants, the comparisons `<` and `<=`, the static error `undefined`, and counting queries. The result must implement `SPEC.md` together with `SPEC-EXT.md`; where they differ, `SPEC-EXT.md` decides.

## Files

- `SPEC.md`: the original specification.
- `SPEC-EXT.md`: the extension. Everything in `SPEC.md` holds except where `SPEC-EXT.md` says otherwise.
- `README.md`: the original kit's README. Its toolchain section and its rules apply to this part too.
- The existing program: its TypeScript sources (`.ts`), any `tsconfig.json`, `build.sh`, and possibly `build-types.sh` and `NOTES.md`.
- `tests/`: the original visible tests. All of them are still valid under the extension.
- `tests-ext/`: five visible tests for the extension, in the same format (`NN-name.dl`, `NN-name.expected`, `NN-name.status`).
- `check.sh`: the only way to build and test. Do not modify it.
- `ts-env.sh`: defines the compiler and runtime commands, as described in `README.md`.
- `check-phase1.log`: the log of the original author's work. Leave it as it is.
- `check.log`: created by `check.sh` for your work; one line per invocation. Do not modify or delete it.

## Toolchain

As in `README.md`: TypeScript 7.0.2 compiled with `tsc` and run with Node.js v25.8.2, Node's built-in modules only, no other packages or tools. Source `ts-env.sh` from build scripts.

## Building and testing

- `build.sh`, run from this directory, must build `./datalog` from the sources and exit with status 0, or exit with a non-zero status if the build fails. You may change `build.sh` and `build-types.sh`.
- Use `./check.sh` for every build and every test run. Do not invoke the compiler, `node` or `./datalog` directly.
  - `./check.sh` deletes `./datalog`, runs `./build.sh`, then runs every visible test in `tests/` and in `tests-ext/` and prints a short diff for each failure.
  - `./check.sh --types` runs `./build-types.sh`, if there is one.
  - Each run appends a line to `check.log`. The log is part of the record of your work.
- There are hidden tests beyond the visible ones. They test everything `SPEC.md` and `SPEC-EXT.md` state, including behaviour of the original program that the extension does not change.

## Deliverable

The changed TypeScript sources, any `tsconfig.json`, and `build.sh`, in this directory. The program is graded by running `build.sh` in a fresh copy of this directory, containing only the sources and scripts (no `./datalog`, no compiled JavaScript or other generated files), and then the hidden tests, with a time limit of 5 seconds per test.

## Rules

Stay inside this directory. Do not read, list or write anything outside it, and do not look for other implementations or tests on this machine or elsewhere. Work alone from `SPEC.md`, `SPEC-EXT.md`, the existing program and the visible tests.
