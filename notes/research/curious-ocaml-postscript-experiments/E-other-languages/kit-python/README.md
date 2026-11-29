# Task kit: a Datalog interpreter in Python

Write the program described in `SPEC.md`: an executable `./datalog` that reads a Datalog program on standard input and writes the answers on standard output.

## Files

- `SPEC.md`: the complete specification. It is the only description of the required behaviour.
- `tests/`: six visible tests. Each test `NN-name` has an input `NN-name.dl`, the exact expected standard output `NN-name.expected`, and the expected exit status `NN-name.status`.
- `check.sh`: the only way to build and test (below). Do not modify it.
- `python-env.sh`: defines the interpreter and type-checker commands. Source it from your build scripts.
- `check.log`: created by `check.sh`; one line per invocation. Do not modify or delete it.

## Toolchain

Python 3.15.2 with the standard library only. No other packages are available: no `pip install`, no third-party modules. A type checker, mypy 2.4.1, is available; using it is optional. `python-env.sh` defines the commands with absolute paths:

```sh
. ./python-env.sh
# $PYTHON = the Python 3.15.2 interpreter
# $MYPY   = the mypy type checker
```

Because Python is not compiled, `build.sh` must leave an executable `./datalog` that runs your program, for example a two-line launcher. A `build.sh` for a program whose main module is `main.py` might be:

```sh
#!/bin/bash
set -e
. ./python-env.sh
printf '#!/bin/sh\nexec "%s" "$(dirname "$0")/main.py" "$@"\n' "$PYTHON" > datalog
chmod +x datalog
```

## Building and testing

- You write `build.sh`. Run from this directory, it must build `./datalog` from your sources and exit with status 0, or exit with a non-zero status if the build fails.
- You may also write `build-types.sh`, which type-checks some or all of your sources on their own without producing `./datalog`.
- Use `./check.sh` for every build and every test run. Do not invoke the interpreter, the type checker or `./datalog` directly.
  - `./check.sh` deletes `./datalog`, runs `./build.sh`, then runs every visible test and prints a short diff for each failure.
  - `./check.sh --types` runs `./build-types.sh`.
  - Each run appends a line to `check.log`. The log is part of the record of your work.
- There are hidden tests beyond the visible ones. They test everything `SPEC.md` states.

## Deliverable

Your Python sources (`.py`) and `build.sh`, all in this directory. The program is graded by running `build.sh` in a fresh copy of this directory containing only your sources and scripts (no `./datalog`, no caches or other generated files), and then the hidden tests, with a time limit of 5 seconds per test.

## Rules

Stay inside this directory. Do not read, list or write anything outside it, and do not look for other implementations or tests on this machine or elsewhere. Work alone from `SPEC.md` and the visible tests.
