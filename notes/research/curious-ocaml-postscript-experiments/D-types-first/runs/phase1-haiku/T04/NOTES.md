# Notes

## Interfaces

Written first, compiled with `./check.sh --types` (via `build-types.sh`), and not changed afterwards. No interface turned out to be wrong, so nothing was corrected.

## Design choices (not fixed by the interfaces)

- Lexing is hand-written (`lexer.ml`), and parsing is recursive descent (`parser.ml`). No ocamllex or ocamlyacc.
- Stratification (`stratify.ml`) relaxes stratum numbers to a fixpoint; a stratum above the number of predicate names means a cycle through a negative edge. This is equivalent to the SPEC's reachability test.
- Evaluation (`eval.ml`) is naive: each round derives all facts from a snapshot of the model, then adds them, until a round adds nothing. Negation is judged against the same snapshot, which is safe because negated predicates lie in lower strata.
- Query output (`query.ml`) collects distinct tuples with `List.sort_uniq` under the SPEC's value order.
