# Experiment D kit, phase 2: notes

In phase 2 an agent receives one phase 1 program and extends it to `kit2/SPEC-EXT.md`. The extension adds strings, `<` and `<=`, the static error `undefined`, and counting queries. These notes cover the hidden half of the phase 2 kit, how its expected outputs were checked, and where it is weak. They follow `private/KIT-NOTES.md`, which still describes phase 1.

## Layout

- `kit2/` is the visible part. It holds `SPEC-EXT.md` and `README-EXT.md` (written by the experimenter, not changed here), `check.sh`, and `tests-ext/` with five visible tests. A writer's directory also gets `kit/SPEC.md`, `kit/README.md`, `kit/ocaml-env.sh`, `kit/tests/`, the phase 1 program and its log as `check-phase1.log`.
- `private2/reference/datalog.ml` is the phase 1 reference extended to SPEC-EXT: 445 lines.
- `private2/checker/pydatalog2.py` is the phase 1 Python evaluator, extended separately.
- `private2/hidden2/` holds the 172 hidden tests and `INDEX.md`. INDEX.md gives each test's rule (X1 to X5 are SPEC-EXT sections, plain numbers are SPEC.md sections) and its kind, `new` or `regression`.
- `private2/tests_src/make_tests2.py` writes `hidden2/`, `kit2/tests-ext/`, INDEX.md and `CHANGED-REGRESSIONS.md` from one source.
- `private2/tests_src/verify2.py` runs the three-way comparison and the spec-example check.
- `private2/grade2.py` and `summarize2.py` are the grading harness. `summarize2.py` uses the phase 1 `private/metrics.py` unchanged.

Regenerate and re-verify with:

```
python3 -I private2/tests_src/make_tests2.py
python3 -I private2/tests_src/verify2.py <built extended reference binary>
```

Build the reference with `opam exec --switch=5.5.1 -- ocamlfind ocamlopt datalog.ml -o datalog` in a scratch directory.

## The tests

There are 92 new tests and 80 regression tests.

| Category | Tests | Status 0 | Status 1 |
|---|---|---|---|
| `str` (strings) | 23 | 16 | 7 |
| `ord` (`<`, `<=`) | 22 | 13 | 9 |
| `und` (undefined) | 21 | 6 | 15 |
| `cnt` (counting queries) | 26 | 14 | 12 |
| new, total | 92 | 49 | 43 |
| `reg-*` (phase 1 hidden) | 80 | 40 | 40 |

- The 43 new error tests expect 23 `parse`, 3 `arity`, 12 `undefined` and 5 `unsafe`.
- Each feature has at least six tests with normal output. Interactions are tested too:
  - strings and `<` under negation (`str-17`, `ord-15`, `ord-16`);
  - strings in a stratified recursive program (`str-18`);
  - counting over derived predicates (`cnt-08`, `cnt-30`, `und-20`);
  - mixed integers, identifiers and strings in sorting and in `<` (`str-10`, `ord-03`, `ord-30`);
  - error priority across the old and new categories (`str-22`, `ord-19`, `ord-20`, `ord-21`, `und-10` to `und-14`, `und-18`, `und-21`, `cnt-24`).
- `str-19` holds a tab and the UTF-8 bytes of `é` inside strings, and checks byte order (`"e<TAB>z" < "z" < "é"`).
- The regression tests are the 80 phase 1 hidden tests under `reg-<original name>`, with their programs unchanged. Five of their expected outputs change. `CHANGED-REGRESSIONS.md` lists them with the old and new outputs:
  - `lex-07-quotes`: `q("b").` is now a fact, so the output is empty with status 0. It was `error: parse`.
  - `lex-09-zero-arity`: `halt` is defined nowhere. It now gives `error: undefined`.
  - `neg-04-zero-arity-chain`: `not r`, and `r` is defined nowhere. It now gives `error: undefined`.
  - `uns-10-safe-corners`: `not r`, and `r` is defined nowhere. It now gives `error: undefined`.
  - `out-05-no-answers`: the queries `?- nothing(X, Y).` and `?- r.` name predicates defined nowhere. It now gives `error: undefined`.
- No other phase 1 hidden program contains `"`, `<`, `>` or the word `count`. The six phase 1 visible tests are still valid: every predicate they use is defined, and they contain no new tokens. Both implementations confirm this.
- The visible `tests-ext/` tests are basic: `01-strings`, `02-order`, `03-undefined` (the negation example of `tests/03` with `penguin` left undefined), `04-count` and `05-mixed`. `make_tests2.py` asserts that no visible program equals a hidden one.

## How the expected outputs were verified

1. **Hand derivation.** I wrote every new expected output in `make_tests2.py` by hand from the two specs before running any implementation on it. The exceptions are `ord-30-big-sort` and `cnt-30-big-closure`. `ord-30` gets its expectations from sorting with an explicit key for the SPEC-EXT order, and from n(n−1)/2 and n(n+1)/2 for the counts. `cnt-30` gets them from graph search. Neither is a Datalog evaluator. For the regression tests I found the five changed tests by reading every phase 1 program against the new rules, before running either implementation.
2. **The extended OCaml reference.** It keeps the character lexer and adds a string scanner. Values become `Int | Sym | Str`, ordered by kind rank and then natively. The `undefined` check runs between arity and safety. A counting query is `Query (true, atom)`, answered by the cardinality of the answer set.
3. **The extended Python evaluator.** It keeps the regex lexer, and a string is one regex alternative for a whole well-formed literal. A `"` that does not start a match is a parse error. The contents come from a regex substitution of the escapes. The reserved words are looked up in a table, and values are tuples `(kind, payload)` with natural tuple order. Its stratification and evaluation are the phase 1 reachability and SCC methods. I edited it without reference to the OCaml changes, but one author wrote both.
4. **A blind reading.** A separate agent (Opus) saw only SPEC.md, SPEC-EXT.md and the 90 non-big new programs. It derived the outputs by hand, ran no evaluator, wrote one output file and one status file per test, and listed what it found ambiguous.

Results:

- `verify2.py` compared 1, 2 and 3 byte for byte, on output and status, over 183 tests: 172 hidden, 5 `tests-ext` and 6 `kit/tests`. All 183 agreed on the first run, with no disagreements to resolve.
- The spec examples pass under both implementations, 26 cases in all:
  - SPEC-EXT examples 6 to 8 and the 12 rows of example 9;
  - the two changed SPEC §7 examples (Example 3 and the fourth row of Example 5), which give `error: undefined`;
  - the other SPEC §7 examples (1, 2, 4 and the other six rows of 5), which keep their SPEC.md outputs, as SPEC-EXT claims.
- To confirm that `verify2.py` can fail, I swapped two answer lines in `str-11` and set `reg-neg-04`'s status to 0. Both were flagged and the script exited 1. I restored both files and the rerun was clean.
- The blind reader's files matched all 90 expected outputs and statuses exactly.
  - It reported no ambiguity that changes an answer. It named four places that needed care: raw bytes printed as they are in `str-19`, `count_1` as one LOWER token in `cnt-21`, `< =` as two tokens in `ord-10`, and an unsafe fact still defining its predicate in `und-14`.
  - The error tally in its summary (26 parse, 4 arity, 6 unsafe, 15 undefined) does not match its own files, which are correct. Only the summary was miscounted.
- In an extra check, 3000 random programs over strings with escapes, `<`, `<=`, `count`, negation, wrong arities and bad escapes ran through both implementations, with no differences. The fuzzer is at `.../scratchpad/expD2/fuzz.py`.
  - The corpus is mostly errors: 1358 undefined, 585 unsafe, 498 arity, 230 parse, 22 unstratifiable, and 307 with normal output.

## Floor and ceiling

The end-to-end harness test ran in scratch, under `.../scratchpad/expD2/runs/`. Each run held the kit files, a `build.sh` and a dummy `check-phase1.log`.

- **`P01-ext`** is the extended reference. It passed 11 of 11 visible tests through `kit2/check.sh` and scored 172 of 172 in `grade2.py`. check.log line:
  `{"ts": "2026-11-28T21:32:50Z", "mode": "full", "build_status": 0, "error_line": null, "error_location": null, "error_class": null, "passed": 11, "failed": 0, "failed_tests": [], "wall_s": 0.482}`
- **`P02-floor`** is the unextended phase 1 reference, the floor for an extender who does nothing. It scored **98 of 172**:
  - new tests 23 of 92 (status 0: 5 of 49; status 1: 18 of 43);
  - regression tests 75 of 80 (status 0: 39 of 40; status 1: 36 of 40), failing exactly the five changed tests.
  - The 23 new tests it passes are 15 `str`/`ord`/`cnt` parse-error tests whose input phase 1 already rejects (`"`, `>`, `count`, `< =` parse as errors there too), and 8 `und` tests whose answer does not depend on the extension (5 with normal output, plus `und-10` arity, `und-13` parse, `und-14` unsafe).
  - It passed 6 of 11 visible tests. check.log line:
  `{"ts": "2026-11-28T21:32:50Z", "mode": "full", "build_status": 0, "error_line": null, "error_location": null, "error_class": null, "passed": 6, "failed": 5, "failed_tests": ["tests-ext/01-strings", "tests-ext/02-order", "tests-ext/03-undefined", "tests-ext/04-count", "tests-ext/05-mixed"], "wall_s": 0.424}`
- **`kit2/check.sh`** behaved like the phase 1 script in the other modes I tried. `--types` with no `build-types.sh` logged class `other`. A type error in `datalog.ml` logged class `type` with the error line and location.
- **`grade2.py`** was tested on a copy containing `_b/` and `_t/` directories, `.cmi`, `.cmx` and `.o` files, a `datalog` binary and `check-phase1.log`. None of them reached the build directory.
- **`summarize2.py`** wrote `results.csv` and `results.json`, with `arm` equal to the directory name.

Report phase 2 scores against the floor, not against zero. Of the 92 new tests, 69 separate an extender from a non-extender, and all 80 regression tests except five are passed by the unchanged program.

## Known weaknesses

- **The floor is high on error tests.** 16 of the 43 new error tests expect `error: parse` for inputs that phase 1 also rejects, and 2 more (`und-10`, `und-14`) expect a phase 1 category. They test that an extension did not loosen the lexer too far, not that it implemented anything. Compare status-0 new tests separately: the floor passes 5 of 49 of them.
- **The categories are uneven** (`cnt` 26, `str` 23, `ord` 22, `und` 21) and correlated. One wrong string order fails `str-10`, `str-11`, `ord-03`, `ord-05`, `ord-30` and others. One missing `undefined` check fails the 12 new tests that expect `error: undefined` and the 4 regressions that changed to `error: undefined`.
- **One author.** The tests, both implementations and the regression reasoning are by the same author. The blind reading covered the 90 non-big new tests but not the regressions or the big tests. The direct computations checked the big tests, and both implementations checked the regressions.
- **The SPEC-EXT points the tests rely on and that a reader could still question.**
  - Arity applies to a counting query's atom (`cnt-24`). SPEC §4 says "queries", and SPEC-EXT §2 makes a counting query a query, so I read this as stated.
  - An unsafe fact still defines its predicate (`und-14`). The fact is still "a fact".
  - Raw bytes inside strings are printed as they are (`str-19`).
  - The blind reader read all three the same way.
- **Metrics.** `metrics.py` walks every subdirectory except `_build` and `.git`, so scratch copies in `_b/` or `_t/` would be counted as sources. Its measures also describe the whole extended program, not the change. `grade2.py` skips those directories, but `metrics.py` was not changed.
- **The visible tests are basic,** as in phase 1. They show no escapes, no `<` across kinds, no priority of `undefined` and no counting with `_`. SPEC-EXT examples 6 to 9 cover these.
