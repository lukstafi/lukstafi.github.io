# Notes

## Work types and interfaces

Types and interfaces were written first: `types.mli` (tokens, syntax tree, values,
categories, `Parse_error`), then one `.mli` per module (`value`, `dl_lexer`,
`dl_parser`, `strata`, `static`, `eval`, `answer`, `main`). `./check.sh --types`
(via `build-types.sh`) type-checked them alone before any implementation was written.

## Interface changes

None. No `.mli` was changed after it first compiled. The evaluator was later
changed from a naive fixpoint to semi-naive saturation (only `eval.ml` changed;
`eval.mli` kept the same signature). The reason was cost: a naive round re-joins
every relation, which for transitive closure over long chains risks the 5-second limit.

## Test status

`./check.sh` passes all six visible tests. The hidden tests were not run; correctness
was judged against `SPEC.md`.
