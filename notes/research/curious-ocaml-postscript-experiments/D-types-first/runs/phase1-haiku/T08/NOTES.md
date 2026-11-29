# Notes

## Types and interfaces

Planned modules, in dependency order: `value`, `ast`, `lexer`, `parser`, `arity`, `safety`, `stratify`, `matcher`, `db`, `eval`, `query`, plus `main`. Each has an `.mli` with a one-line comment on every value. `./check.sh --types` (via `build-types.sh`) compiled all interfaces on their own before any implementation was written.

Interface changes after the types compiled: none. Every implementation matched its interface as first written, so no interface was revised.

## Notes on the implementation

- `lexer.ml` raises an internal `Lex_error` and converts it to `Error` at the top of `tokenize`. The exception is not in the `.mli`.
- `parser.ml` uses an internal `Syntax` exception; any violation of SPEC sections 2 and 3 becomes `Error "parse"`.
- `stratify.ml` computes a stratification by relaxation rather than by SCCs. A level reaching the number of predicate names means a negative cycle, which gives `Error "unstratifiable"`.
- `eval.ml` runs naive fixpoint iteration per stratum, not semi-naive. It is correct under the spec but may be slow on large recursive inputs. The visible tests are small.
- Output lines are collected for all queries before printing, so a static error prints only the error line.
