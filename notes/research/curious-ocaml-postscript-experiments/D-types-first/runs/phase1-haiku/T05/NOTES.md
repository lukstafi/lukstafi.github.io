# Notes

## Types and interfaces first

Stage 1 wrote the interfaces (`value.mli`, `syntax.mli` with its type-only `syntax.ml`,
`lexer.mli`, `parser.mli`, `analysis.mli`, `db.mli`, `join.mli`, `eval.mli`, `query.mli`,
`driver.mli`) and `build-types.sh`. `./check.sh --types` passed on them before any
implementation was written.

## What was wrong with the interfaces

- `db.mli`: the first version had only `create`, `add`, `mem` and `facts`. The naive join
  rebuilt the full fact list of a predicate for every partial substitution, which could be
  too slow for a long recursive chain within the 5-second limit. I added
  `facts_by_first : t -> string -> Value.t -> Value.t list list`, an index on the first
  argument, and `join.ml` uses it when the first argument is already bound. This change was
  made after the other implementations existed, not before, so the stage-1 order was not
  followed for it. `./check.sh --types` was rerun after the change and passed.
- No other interface was changed. The rest of the implementation matched the signatures as
  first written.

## Design choices

- `main.ml` has no interface; it only reads standard input and calls `Driver.run`.
- Stratification is the least one (relaxation from 0, failing when a level exceeds the
  number of predicate names), so the model is computed stratum by stratum as in SPEC 5.
- Within a rule, positive atoms are joined first, then negations and comparisons are checked
  against the bound assignment.
- `Syntax` and `Lexer` share constructor names (`Eq`, `Anon`); the parser opens `Lexer` and
  writes `Syntax.` in front of the AST constructors.
