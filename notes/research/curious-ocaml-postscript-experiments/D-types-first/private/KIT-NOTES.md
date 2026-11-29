# Experiment D kit: notes

Sixteen agents write the same Datalog interpreter from `kit/SPEC.md`. Eight are told to work types first and eight get no instruction about method. The hidden tests and static measures then compare the two arms. These notes cover what the kit is, how its expected outputs were checked, and where it is weak.

## Layout

- `kit/` is copied into each writer's directory. It holds `SPEC.md`, `README.md`, `check.sh`, `ocaml-env.sh`, and `tests/` with six visible tests. Nothing in it mentions the hidden tests' content or the reference.
- `private/reference/datalog.ml` is the reference implementation: 380 lines, 332 of them non-blank and non-comment.
- `private/checker/pydatalog.py` is a second evaluator, written differently, used only for verification.
- `private/hidden/` holds the 80 hidden tests and `INDEX.md`, which gives the SPEC rule each test exercises.
- `private/tests_src/make_tests.py` writes both test sets and INDEX.md from one source.
- `private/tests_src/verify.py` and `check_spec_examples.py` are the cross-checks.
- `private/grade.py`, `metrics.py` and `summarize.py` are the grading harness.

Regenerate and re-verify with:

```
python3 -I private/tests_src/make_tests.py
python3 -I private/tests_src/verify.py <built reference binary>
python3 -I private/tests_src/check_spec_examples.py <built reference binary>
```

Build the reference with `opam exec --switch=5.5.1 -- ocamlfind ocamlopt datalog.ml -o datalog` in a scratch directory.

## Design choices

The language is small enough to write in under an hour, and each corner sits where a careless implementation goes wrong.

- **Lexing.** Integers may have leading zeros, and `007` is the same value as `7`. More than 18 digits is a parse error, which keeps values inside OCaml's `int`. `_x` is a parse error, not a variable. `not` is reserved, but `notx` and `not_1` are ordinary identifiers. `p()` is an error. There are no strings. Whitespace is allowed between any two tokens.
- **Comparisons never bind.** This is the simplest safety rule to state. The cost is that `X = c` is useful only as a filter. `_` is allowed in positive and negated atoms, and `not q(X, _)` means "no q fact with X first". It is an unsafe error in heads, in comparisons and in facts. Rules without named variables are safe with any body (`p :- not q.`).
- **Queries** are a single atom. They are answered against the final model whatever their position in the file, which catches interpreters that answer a query as soon as they reach it.
- **Errors** are reported in a fixed priority: parse, arity, unsafe, unstratifiable. On an error nothing else is printed, not even answers to earlier queries.
- **Output.** A query without named variables prints `yes` or `no`. One with named variables prints `no` when it has no answers. Variables appear in order of first occurrence, not alphabetically. Values sort with integers numerically and before all identifiers, and identifiers byte-wise.
  - The value order separates three common mistakes: sorting printed strings (`10` before `9`), declaring the identifier constructor before the integer one and using polymorphic `compare` (identifiers before integers), and alphabetical variable order.
- **Stratification** is defined by the plain graph condition: a negative edge h→q with h reachable from q. The model is defined per stratum, and the spec notes that the choice of stratification does not matter.

## How the expected outputs were verified

Every one of the 86 tests (6 visible and 80 hidden) was checked three or four ways.

1. **Hand derivation.** I wrote every expected output in `make_tests.py` by hand from the spec before running any implementation on it. The exception is the five `big-*` tests, whose expectations come from code that solves each problem directly: graph search for the transitive closure and for reachability, tree depth for same-generation, arithmetic for parity and multiples of 3, and set reasoning for the duplicate-derivation test. That code is not a Datalog evaluator.
2. **The OCaml reference.** It uses a hand-written character lexer, stratum numbers found by relaxation, and naive evaluation per stratum.
3. **The Python evaluator,** written differently on purpose. It uses a regex lexer and tests stratifiability by reachability, literally as the spec defines it. It evaluates strongly connected components in dependency order, where the reference uses numbered strata, and it represents values as tuples that sort naturally.
4. **A blind reading.** A separate agent saw only SPEC.md and the 75 non-`big` hidden programs. It derived the outputs by hand, without running any evaluator, and listed what it found ambiguous.

`verify.py` compares 1, 2 and 3 byte for byte, on output and exit status. All 86 tests agreed on the first run. To confirm that the comparison can fail, I corrupted one expected file and `verify.py` flagged it. All 75 of the blind reader's answers matched the expected files exactly. The worked examples in SPEC.md §7 also pass under both implementations (11 cases).

Disagreements and their resolution:

- There was no disagreement between the three sources. One test was weak, not wrong: in the first version of `big-03` the source node had no outgoing arcs, so `reach` held one node and `frontier` was empty. I changed the frontier rule, added a spine of arcs from the source, and named the nodes `n0`…`n29` so that the test also checks byte-wise identifier order (`n1 < n10 < n2`).
- The blind reader raised one real ambiguity. The spec said "a rule without variables is safe", while condition 1 calls `_` a variable, so `t(c) :- not q(c, _).` (tested in uns-10) could have been read as unsafe. The spec now says that conditions 1 to 4 are the only safety conditions and that `_` in a body atom never makes a rule unsafe, and it gives an example of that form. The blind reader's other notes were confirmations that the spec was clear.

## End-to-end harness test

The test was run in scratch, under `.../scratchpad/expD/runs/`.

- **`T-ref`** is the reference, packaged as a run with a `build.sh` and a `build-types.sh`. Before the real source went in, `check.sh` was run on five staged states:
  - a `--types` run;
  - a syntax error;
  - an unbound value;
  - a type error;
  - a program that builds but fails every test.
  - check.log classified the three build failures as `syntax`, `unbound` and `type`, and logged the error line and location.
  - The final run passed 6 of 6 visible tests. `grade.py` scored 80 of 80. `metrics.py` summarised the log correctly: 6 runs, 3 failed builds (one per class), 1 run with failing visible tests, first all-pass at run 6.
- **`N-badsort`** is the reference with `compare_value` replaced by a comparison of printed strings. It passes all 6 visible tests and fails 7 of 80 hidden ones: `lex-03`, `out-01`, `out-02`, `out-09`, `big-01`, `big-04` and `big-05`.
- **`summarize.py`** wrote `results.csv` and `results.json` for both runs, with arms `T` and `N`.
- **Concurrency.** Sixteen copies of `T-ref` ran `check.sh` at the same moment. All 16 logs got exactly one correct line and every copy passed. `check.sh` uses no temporary files and writes only `./datalog` (through the build) and `./check.log`.
- **Metrics heuristics.** I checked them by hand on the reference: 9 type declarations, 30 constructors and 2 record fields, which is right. A test file covered nested comments with strings, a `'"'` char literal, `| exception` patterns, `module type`, `Hashtbl.find_opt` against `Hashtbl.find`, and a generated `lexer.ml` next to `lexer.mll`, which was excluded. Each came out as intended.

## Known weaknesses

- **The visible tests are deliberately basic.** They use no integers, no `_`, no arity errors and no stratification errors. A writer who reads only the tests and skips the spec will fail many hidden tests. That is intended, but hidden-test scores therefore partly measure how closely a writer reads the spec. Spec examples 2 to 5 show integer sorting, `_`, arity zero and every error category, so the information is there.
- **The categories are uneven** (lex 17, unsafe 12, output 10, others 5 to 7). Report scores per category as well as in total. 37 of the 80 tests expect a one-line static error: 13 parse, 7 arity, 12 unsafe and 5 unstratifiable. An implementation with correct error detection and no working evaluator could score 46%, and one that always prints `error: parse` scores 16%. Compare scores on the 43 tests with exit status 0 separately.
- **The tests are correlated.** One bug in value ordering fails 7 tests across 4 categories, as `N-badsort` shows. Per-category pass rates are not independent observations.
- **One author.** The tests, the reference and the checker were written by the same author, and only the blind reading guards against a shared misreading of the spec. That reading covered the 75 non-`big` tests. The `big` tests were checked by the direct computations.
- **The metrics are text heuristics,** stated in `metrics.py`.
  - The polymorphic-comparison count misses `=` and `<>` on structured values, which needs types to detect. It counts a user-defined function named `compare` as a use.
  - Type declarations inside `sig ... end` count as declarations.
  - `term_repr` says only whether some type has a constructor whose name contains "var". Its fallback to `string` is weak.
  - `error_variant` needs constructor names that echo at least three of the four categories. An error type with other names (`Bad_syntax`) is missed.
  - `uses_result` fires on any `Ok` or `Error` token, including a user's own constructors.
- **The sandbox is not enforced.** Writers are told to stay in their directory but nothing stops them. Check the transcripts for reads outside the directory, especially of `private/`, which lives in the same repository.
- **The toolchain has more than the standard library.** The opam switch contains about 300 packages, so `ocamlfind ocamlopt -package ...` would work. The README forbids it, and `metrics.py` sets `build_sh_uses_packages`. Packages loaded by other means would go unnoticed.
- **The time limits are generous.** Every test runs in well under 0.5 s in both implementations, including the Python one. The 5-second grading limit will not catch an inefficient but correct implementation, and it is not meant to.
- **`check.sh` needs `python3` on the PATH.** It records whatever the build prints. A writer could print a fake `Error:` line, but there is no reason to.
