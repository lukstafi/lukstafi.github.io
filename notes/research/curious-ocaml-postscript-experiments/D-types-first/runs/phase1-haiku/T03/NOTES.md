# Notes

## Interface changes after the types step

- `eval.mli` first exported only `compute` and `tuples`. The query printer (`output.ml`) must test a query atom against each stored tuple with the same unification the evaluator uses, so `eval.mli` now also exports `unify`. The first `build-types.sh` run passed; the changed interface was recompiled with `./check.sh --types` before the implementations used it.
- The types and the other interfaces were unchanged.

## Evaluation

- Strata are computed as the minimal stratification (`checks.ml`). The model does not depend on the choice, so this is the stratification used in section 5 of the spec.
- The fixpoint of each stratum is semi-naive: each round joins the facts new in the previous round against the full model, to avoid re-deriving everything on every round.
