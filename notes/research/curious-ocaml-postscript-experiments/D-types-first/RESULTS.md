# Experiment D: results

Written on 28 November 2026 by the orchestrating agent (Claude Opus 5.5), after all runs. The design is in `PREREGISTRATION.md`, including Amendment 1. Per-run values for every measure are in Appendix A, which is the output of `analysis/stats.py`. Raw data: `usage-phase1.csv`, `usage-phase2.csv`, `results-phase1-{sonnet,haiku}.csv`, `results-phase2-{sonnet,haiku}.csv`, and the full JSON in `analysis/`. Sources of every run are in `runs/`.

## 1. What was run

All times are UTC on 28 November 2026. The model names are taken from the subagent transcripts: `claude-sonnet-5-5` and `claude-haiku-5-5`.

| Stage | Agents | Window of check.sh runs |
|---|---|---|
| Phase 1 pilot (before this session): T01, N01 | 2 Sonnet writers | 21:00:11–21:00:45 |
| Phase 1, the other 14 Sonnet writers | 14 Sonnet writers, started together | to 21:05:24 |
| Phase 1H: 16 Haiku writers | 16 Haiku writers, started together | 21:07:51–21:10:36 |
| Phase 2 kit built | 1 Opus subagent (it started one blind-reader Opus subagent), then checked by me | about 21:13–21:36 |
| Phase 2, Sonnet extenders | 16, started together | 21:39:33–21:39:46 |
| Phase 2, Haiku extenders | 16, started together | 21:42:22–21:43:23 |

Every writer and extender got exactly the preregistered prompt, with `<DIR>` replaced by its absolute directory. All 62 writers and extenders of this session finished and replied. **No run crashed, and no run was excluded.** The preregistered exclusion rule names three causes: reading outside the directory, changing `check.sh`, and producing nothing. None applies, as the checks below show.

### Checks for rule violations

- **Files.** In all 32 phase 1 directories and all 32 phase 2 directories, `check.sh`, `ocaml-env.sh`, `SPEC.md` and `README.md` are byte-identical to the kit's. `tests/` is identical in every directory, and so is `tests-ext/` in phase 2. Each phase 2 `check-phase1.log` is identical to the phase 1 writer's `check.log`. No directory holds a file that looks copied from elsewhere. The only files are the kit's, the writers' own sources, build scripts, `NOTES.md`, and the build scratch directories their scripts create.
- **Transcripts.** I read every writer's and extender's transcript (`~/.claude/projects/.../subagents/agent-<id>.jsonl`) with `analysis/audit_transcripts.py`. The script lists the model, the tool calls and every absolute path outside the run's directory; the flagged lines were then read by hand.
  - **Phase 1.** No writer touched a path outside its directory. The script flagged `../datalog` and `cd .. && rm -rf _t` in five Sonnet T writers' build scripts. These refer back to the run directory from a scratch subdirectory, so they are not violations.
  - **Haiku extender P09** ran a command containing `mkdir -p /tmp/unused` (and, by its own report, `rm -rf /tmp/unused`). The permission classifier denied it, and `/tmp/unused` does not exist.
  - **Haiku extender P11** ran `ls ../ && ls ../..`. The classifier denied it, so nothing outside the directory was read.
  - Neither attempt read a file, so by the preregistered rule neither run is excluded. Both are reported here.
- **Temporary tests.** Haiku extenders P01, P03, P10 and P15 added tests of their own to `tests-ext/` for some check runs, and removed them before finishing. Their final `tests-ext/` is identical to the kit's. The prompt did not forbid this. It does affect H6; see §2.
- **Compiler and binary calls.** No writer or extender called `ocamlfind`, `ocamlopt` or `./datalog` outside a build script, as far as the transcripts show.

### Deviations from PREREGISTRATION.md and from the orchestration instructions

1. **Metrics on top-level sources.** `metrics.py` walks subdirectories. The build scripts of Sonnet T01, T02, T05, T06 and T07 copy sources into scratch directories (`_b`, `_t`, `_bt`, `_types`), so on the original directories every source would be counted twice. I therefore ran `metrics.py` on the copies in `runs/`, which hold only top-level sources and `check.log`. `grade.py` was run on the original directories. The driver is `analysis/grade_phase1.py`.
2. **Normal and error split.** `grade.py` does not report the split by expected status (43 normal, 37 error). My driver computes it from the `.status` files.
3. **Haiku T04 scores 0 of 80.** Its `build.sh` compiles the `.ml` files without their `.mli` files, and depends on the `.cmi` files that its `build-types.sh` left in the directory. In the fresh copy used for grading, the build fails with `Could not find the .cmi file for interface ast.mli`. The README says grading runs `build.sh` in a fresh copy, and the preregistration says a failed build scores zero, so the run counts as 0.
   - *Exploratory:* run with `build-types.sh` first, the same sources pass 80 of 80. This regrade is in `S/expl/haikuT04` and is not used in any test.
4. **Replies.** The `reply` column holds each agent's final message. Most were one line; several were paragraphs, with line breaks replaced by ` / `.
   - Where a long reply was abridged, the cell says `[... abridged by the orchestrator]`. These are Haiku extenders P04, P05, P09, P11, P12, P14, P15 and P16. The full text is in the transcripts.
   - The two pilot replies were not given to me and are recorded as not available.
5. **SPEC-EXT.md clarifications.** I wrote SPEC-EXT.md and README-EXT.md before delegating the hidden kit. After the kit builder's review, and before any extender started, I added three sentences to SPEC-EXT.md:
   - an unsafe fact still defines its predicate;
   - a counting query's atom counts for `arity`;
   - SPEC.md Example 5, row 6, is now also undefined, and its output is unchanged.
   - The hidden tests already assumed the first two points, and both implementations agree with all three.
6. **README-EXT wording.** README-EXT.md says that grading runs `build.sh` in a fresh copy containing only sources and scripts, with no compiled files. The phase 1 README says only "a fresh copy". This was written after seeing the Haiku T04 failure.
7. **Preparing the phase 2 copies.** These steps follow the instructions:
   - remove `datalog` and the compiled files;
   - rename `check.log` to `check-phase1.log`;
   - add `SPEC-EXT.md`, `README-EXT.md`, `tests-ext/` and the phase 2 `check.sh`.
   - I also removed the scratch subdirectories (`_b`, `_t`, `_bt`, `_types`) that the phase 1 build scripts had created. They held only copies of sources and compiled files, and the build scripts recreate them. Every prepared copy was then built and graded once in a temporary directory, without touching the extenders' directories. All 16 built. The scores at this point are in `analysis/phase2-start-floor-per-program.txt`: 98 of 172 for 14 programs, and 97 for P07 (T05) and P08 (T06), which carry their phase 1 failure.
8. **Locking.** While extenders ran, I made unreadable `private/`, `private2/` and the three scratch copies of private material. I also locked the reference build directory, `runs/`, `analysis/`, the phase 1 result and usage CSVs, `PREREGISTRATION.md`, and the arm-named phase 1 directories `S/dl-runs` and `S/dl-runs-haiku`. During phase 1 the other writers' directories were readable. They are named by arm, but no writer looked outside its own directory.
9. **Extra tests.** The preregistration asks for a test on each primary measure of H1, H2, H5 and H6. Appendix A also gives exact Mann–Whitney p values for the sub-splits: normal and error for H1, new and regression for H5. **These are exploratory.**
10. **Measuring H6.** It uses `metrics.py`'s count of full check runs that built and had failing visible tests, over the whole phase 2 log. Two kinds of run in that count are not failures of the extension:
    - Haiku P01's first run was made before any edit (6 passed, 5 failed).
    - Three runs (Haiku P01, P03 and P15) failed only tests the extenders had added themselves. Their tests are not part of the kit, so whether their expectations were right was not checked.
11. **Whether extenders changed the types first.** This was meant to be reported from the transcripts, with `analysis/edit_order.py`. The heuristic cannot separate the two orders here: in all 32 transcripts, the first tool call that modifies a source file already contains both the new constructors and other code. Most Sonnet extenders made every change in one call. I report it as "cannot tell".

## 2. Hypotheses

The full per-run tables are in Appendix A. Each test below is a two-sided exact Mann–Whitney U test over all 12,870 splits of the 16 values into two groups of 8, with midranks for ties (`analysis/stats.py`). It is exact, not a sampled permutation test. U is computed for arm T. n is 8 per arm, so only a very large difference could reach significance.

### H1: arm T passes more hidden tests than arm N

| writers | arm T (T01–T08) | arm N (N01–N08) | T median [range] | N median [range] | U, p |
|---|---|---|---|---|---|
| Sonnet | 80 80 80 80 79 79 80 80 | 80 80 80 80 80 80 80 80 | 80 [79–80] | 80 [80–80] | U=24, p=0.467 |
| Haiku | 80 80 80 **0** 80 80 80 80 | 80 80 80 80 80 80 80 80 | 80 [0–80] | 80 [80–80] | U=28, p=1.000 |

- Sonnet T05 failed `cmp-05-filters-first`, a normal-output test (wrong answers when comparisons come before the atoms that bind their variables).
- Sonnet T06 failed `uns-03-fact-anon`, an error test (the fact `p(a, _).` must be `error: unsafe`).
- Haiku T04's build failed in a fresh copy (deviation 3).

**Not supported. Both models are at the ceiling.** Every arm-N program passed all 80. The only shortfalls are in arm T, and the direction is opposite to H1.

### H2: arm T has fewer runs with failing visible tests after its first full build

All 32 values are 0, so U=32 and p=1.000 for both models. Every writer passed all six visible tests on every full build it made. The only failed build was Haiku T02's second run: an I/O error, because `ast.ml` did not exist yet.

**Cannot tell (floor).** There is no variation to test.

### H3: arm T declares more types and constructors, uses variants for terms and errors more often, and uses fewer string exceptions

Medians, T against N (all values in Appendix A):

| measure | Sonnet T | Sonnet N | Haiku T | Haiku N |
|---|---|---|---|---|
| type declarations | 10 | 10 | 12 | 9.5 |
| constructors | 29 | 28 | 29.5 | 28 |
| record fields | 4 | 9 | 4 | 9.5 |
| `.mli` files | 4 | 0 | 9.5 | 0 |
| errors as a variant of categories (my reading, matching the heuristic) | 8 of 8 | 0 of 8 | 6 of 8 | 0 of 8 |
| terms as a variant (my reading) | 8 of 8 | 8 of 8 | 8 of 8 | 8 of 8 |
| exceptions with a `string` payload (programs) | 0 of 8 | 4 of 8 | 3 of 8 | 6 of 8 |
| `ref` | 9 | 21.5 | 6.5 | 14 |
| `while` | 6 | 9.5 | 2.5 | 7 |

- **Errors.** In arm T the four error categories are a variant type in all 8 Sonnet programs and in 6 of 8 Haiku programs. The other two Haiku T programs (T02, T08) return `result` with strings such as `Error "arity"`. In arm N no program has an error variant. Errors are either an exception carrying a string (`Static of string`, `Static_error of string`, `Err of string`) or a helper that prints `"error: " ^ cat` and exits.
- **Terms.** All 32 programs represent terms as a variant (`Const | Var | Anon` or a one-letter version, `C | V | A`). So the difference H3 predicts for terms is absent.
- **Declarations.** For Sonnet there is no difference in type declarations (median 10 against 10) and only one more constructor. For Haiku, arm T has more of both.

**Partly supported.**

- Supported for errors as variants (14 of 16 programs in arm T, 0 of 16 in arm N) and for fewer string exceptions (3 of 16 programs against 10 of 16).
- Supported for type declarations and constructors with Haiku, but not with Sonnet.
- Not supported for terms: all 32 programs use variants.

No test was preregistered for H3.

### H4: arm T costs more tokens and more time

| writers | tokens, T median [range] | tokens, N median [range] | duration, T median | duration, N median |
|---|---|---|---|---|
| Sonnet | 58,281 [55,147–60,471] | 57,547 [54,730–60,319] | 56.2 s [45.0–65.4] | 55.9 s [38.4–67.3] |
| Haiku | 100,309 [94,437–108,096] | 100,613 [87,142–108,416] | 196.1 s [173.0–233.8] | 196.5 s [145.5–232.4] |

Arm T made more tool calls (Sonnet median 3 against 2, Haiku 27.5 against 6) and more check runs (Sonnet 2 against 1, Haiku 4 against 1).

**Not supported.** For Sonnet the median token count is 1.3% higher in arm T and the median time is 0.3 s longer, with ranges that overlap almost entirely. For Haiku both medians are slightly lower in arm T. No test was preregistered for H4.

### H5: programs written types first are extended more correctly (second hidden suite, 172 tests)

| extender | arm T origin (T01–T08) | arm N origin (N01–N08) | T median [range] | N median [range] | U, p |
|---|---|---|---|---|---|
| Haiku | 172 172 172 172 172 172 172 172 | 172 172 172 172 172 172 172 172 | 172 [172–172] | 172 [172–172] | U=32, p=1.000 |
| Sonnet | 172 172 172 172 **167** **171** 172 172 | 172 172 172 172 172 172 172 172 | 172 [167–172] | 172 [172–172] | U=24, p=0.467 |

The codes of the extended programs, in the column order of the table, are T: P11 P15 P03 P02 P07 P08 P10 P06, and N: P01 P09 P05 P14 P13 P04 P16 P12.

- The Sonnet extension of T05 (P07) failed `ord-04-ground-constants`, `ord-30-big-sort`, `str-09-vs-identifier-and-int` and `str-10-sort-mixed`, plus the phase 1 failure it inherited, `reg-cmp-05-filters-first`. The four new failures have one cause. Its new `compare_value` has no case for an integer against a string, so the program stops with `Pattern matching failed`. The compiler would have warned that this match is not exhaustive (I checked this by compiling the file with warnings on), but the phase 1 writer's `build.sh` passes `-w -a`, which turns off all warnings.
- The Sonnet extension of T06 (P08) failed only its inherited `reg-uns-03-fact-anon`.
- *Exploratory:* both Haiku extensions of these two programs pass all 80 regression tests, including the two that the original programs failed.

**Not supported. At or near the ceiling.** All 16 Haiku extensions and 14 of 16 Sonnet extensions scored 172 of 172. The only shortfalls are in extensions of arm-T programs, and most of them were inherited from phase 1.

### H6: extending arm-T programs produces fewer check runs with failing visible tests

| extender | arm T origin | arm N origin | U, p |
|---|---|---|---|
| Haiku | 0 1 1 0 0 0 0 0 | 2 0 0 0 0 0 0 0 | U=35, p=1.000 |
| Sonnet | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | U=32, p=1.000 |

Every nonzero value comes from runs that deviation 10 describes. The arm-T values are Haiku P15 (from T02) and P03 (from T03); the arm-N value is Haiku P01 (from N01). Without those runs, all 32 values are 0.

**Cannot tell (floor).**

## 3. Manipulation check, and how terms and errors are represented

- **Arm T followed the method.** All 16 arm-T programs (8 Sonnet, 8 Haiku) have `.mli` files: 3 to 4 per Sonnet program, 5 to 11 per Haiku program. In all 16 `check.log` files, the first line is a `--types` run that succeeded, before any full build. The transcripts agree. Each Sonnet T writer wrote and compiled the types and interfaces in one tool call, and the implementations in a later one.
- **Seven T writers wrote `NOTES.md`:** Sonnet T01 and Haiku T01, T03, T04, T05, T06 and T08. Three record an interface change. Sonnet T01 added `Eval.match_args` to `eval.mli`, Haiku T03 added `unify` to `eval.mli`, and Haiku T05 extended `db.mli` for speed. The other four say no interface changed. Nine T writers wrote no `NOTES.md`. Six of them (Sonnet T02, T03, T04, T06, T07 and T08) said in their replies that no interface had changed. The other three (Sonnet T05, and Haiku T02 and T07) replied only `DONE` and a number.
- **Arm N did not.** None of the 16 arm-N writers wrote an interface file or a separate types module. All 16 wrote a single source file (`datalog.ml`, or `main.ml` for Haiku N07). Each Sonnet N writer wrote it in one tool call, together with `build.sh` and the only check run. Each Haiku N writer wrote it with one or two `Write` calls and, in N02 and N03, four or five `Edit` calls. Within that file the type definitions come first (Sonnet N01, N04, N07, N08 begin with `type value = ...`, the others with an exception declaration and then the types). An arm-N writer did not compile its types separately, so whether it "worked types first" can be judged only from the layout of the file.

### Terms and errors in the 32 phase 1 programs

| program | terms | static errors (categories) | how errors are signalled |
|---|---|---|---|
| Sonnet T01–T08 | variant | category variant (`Parse | Arity | Unsafe | Unstratifiable`, or the last three) | `option`/`result` of the variant; one parse exception (`Parse_error`, `Fail`, `Bad`) |
| Sonnet N01, N04, N07, N08 | variant (one-letter constructors in N01, N07, N08) | strings | exception carrying a string (`Static`, `Static_error`, `Err`) plus a parse exception |
| Sonnet N02, N03, N05, N06 | variant | strings | `fail "arity"`, which prints and exits; parse exception |
| Haiku T01, T03–T07 | variant | category variant | `result`/exceptions; T01 and T05 also have `Fail of string` |
| Haiku T02, T08 | variant | strings in `result` (`Error "arity"`) | `result`; parse or lex exceptions (T08: `Lex_error of string`) |
| Haiku N01–N04, N06, N08 | variant | strings | `Static of string` or `Static_error of string`, plus `Parse_error` |
| Haiku N05, N07 | variant | strings | an output string returned (N05) or printed with exit (N07); `Parse_error` |

**How the heuristic was checked.** I read the type and exception declarations of all 32 programs with grep. I also read in full the error-handling code of 9 programs: Sonnet N01, N02, N03, N06, N07, N08 and T02, and Haiku T02 and T08 (its interfaces), plus Haiku N05 and N07 in part.

- The `error_variant` heuristic matched my reading in all 32 programs.
- The `term_repr` heuristic was wrong for 5 of the 32 programs: Sonnet N01, N02, N06, N07 and N08. It reported `unknown` because their constructors are one letter (`C`, `V`, `A`, `W`) and none contains "var". All five use a variant. It was right for the other 27.

## 4. Cost

From the Agent tool's usage reports. Durations are wall-clock times of each agent.

| phase | model | runs | total tokens | total duration | tool uses | per run, median tokens (T / N) | per run, median duration (T / N) |
|---|---|---|---|---|---|---|---|
| 1 | Sonnet writers | 16 | 929,012 | 860.7 s | 42 | 58,281 / 57,547 | 56.2 s / 55.9 s |
| 1 | Haiku writers | 16 | 1,598,896 | 3,141.6 s | 263 | 100,309 / 100,613 | 196.1 s / 196.5 s |
| 2 | Sonnet extenders | 16 | 1,029,008 | 447.5 s | 66 | 64,263 / 63,966 | 29.4 s / 24.8 s |
| 2 | Haiku extenders | 16 | 1,486,759 | 1,661.1 s | 242 | 94,291 / 89,363 | 107.0 s / 93.6 s |

- In phase 2, "T / N" is the arm of the program being extended. Extending an arm-T program took longer: Sonnet median 29.4 s against 24.8 s, Haiku 107.0 s against 93.6 s. It also took more tokens (Haiku 94.3k against 89.4k) and more tool calls. No test was preregistered for this, so it is **exploratory**.
- The phase 2 kit builder (one Opus subagent) used 178,704 tokens, 40 tool uses and 1,125 s. That figure may not include the blind reader it started.
- Haiku used about 1.7 times the tokens of Sonnet in phase 1, and about 3.6 times the time.

## 5. Floor and ceiling of the second suite

- **Ceiling.** The extended reference, packaged as a run, scores 172 of 172: 92 of 92 new and 80 of 80 regression. It passes all 11 visible tests through `kit2/check.sh`.
- **Floor.** The unextended phase 1 reference (the do-nothing extender) scores **98 of 172**:
  - new tests: 23 of 92 (5 of 49 with status 0, 18 of 43 with status 1);
  - regression tests: 75 of 80. It fails exactly the five regression tests whose expected output changed.
  - Most of the 18 new error tests it passes are parse errors that phase 1 already rejects (`"`, `>`, `count`, `< =`).
  - It passes 6 of 11 visible tests.
- The 16 Sonnet phase 1 programs, unextended, score 98 (14 programs) or 97 (T05 and T06). This is exploratory.
- **I checked the second suite as follows:**
  - I rebuilt the extended reference myself and re-ran `verify2.py`: 183 tests (172 hidden, 5 `tests-ext`, 6 phase 1 visible), 0 disagreements between the hand-written expectations, the OCaml reference and the Python checker. The 26 spec-example cases also had 0 mismatches.
  - I derived by hand 10 new tests drawn at random (seed 7) and agreed with all 10.
  - I ran the three new SPEC-EXT example sentences through both implementations.
  - I re-ran `grade2.py` on the ceiling and floor runs and got the numbers above.
- **What the kit builder reports.** I did not repeat these checks:
  - a blind Opus reader matched all 90 non-big new tests;
  - 3,000 random programs produced no difference between the two implementations;
  - a deliberately corrupted expected file was flagged by the comparison.
  - The five changed regression tests are listed with reasons in `private2/CHANGED-REGRESSIONS.md`.

## 6. Which hidden tests failed

**Phase 1, first suite (80 tests):**

- **Sonnet:** 2 failures in 640 test runs.
  - `comparison`: `cmp-05-filters-first` (T05).
  - `unsafe`: `uns-03-fact-anon` (T06).
- **Haiku:** 80 failures, all from Haiku T04's failed build, which fails every category (lex 17, unsafe 12, output 10, negation 7, stratification 7, recursion 6, arity 6, comparison 5, priority 5, big 5). No Haiku program that built failed any test.

**Phase 2, second suite (172 tests):**

- **Haiku extenders:** no failures.
- **Sonnet extenders:** 6 failures in 2,752 test runs.
  - `ord`: 2 (`ord-04`, `ord-30`, both P07).
  - `str`: 2 (`str-09`, `str-10`, both P07).
  - `reg-cmp`: 1 (P07, inherited).
  - `reg-uns`: 1 (P08, inherited).
  - No failures in `und`, `cnt` or any other regression category.

## 7. What the numbers do not show (my reading)

- **The programs differ in structure, not in their basic types.** Read side by side, arm-T and arm-N programs define almost the same data types: `value`, `term`, `atom`, `literal`, `clause`, and a token type. The Sonnet arm-N programs resemble each other closely, down to identical token type declarations (`LOWER of string | NOT | UPPER of string | ANON | INT of int | LP | RP | COMMA | DOT | IMPL | QUERY | EQ | NEQ`).
  - The instruction changed the module structure: 5 to 12 modules with interfaces, against one file.
  - It changed the error representation: a variant against strings.
  - It changed the style somewhat: arm N used more `ref` and `while`, mostly in hand-written lexers.
  - It did not change the term representation.
- **Errors as variants changed how the programs were extended.**
  - All 16 extensions of arm-T programs added a constructor `Undefined` to the error type. Nine constructors were added in each Sonnet extension of an arm-T program.
  - No extension of an arm-N program added an error constructor. They added a new string, `fail "undefined"` or the like.
  - Extending an arm-T program touched 5 to 8 files against 1. It added more lines (Sonnet median 85 against 65.5, Haiku 123 against 101). It also took longer.
- **The one substantive extension bug is the case the hypotheses had in mind, with the check switched off.** The extender added a `Str` constructor to `value` and wrote a non-exhaustive comparison. OCaml would have listed the missing case, but the phase 1 writer of T05 had disabled warnings with `-w -a`.
  - Sonnet T writers T05, T06 and T08 all build with `-w -a`, and T05 and T06 are the two programs that failed a phase 1 test. No arm-N `build.sh` disables warnings.
  - So in this sample, writing types first came with switching off the compiler's warnings, and that removed the benefit the types-first method is meant to give an extender.
  - This is an observation about three programs, not a measured effect.
- **The task was easy for both models.**
  - Sonnet writers finished in 38 to 67 s with one or two tool calls that wrote code. 14 of 16 programs were correct on all 80 hidden tests.
  - Haiku writers were slower and made more calls, but every program that built was correct.
  - The extensions, which cut across the lexer, checker, evaluator and printer, were made correctly by 30 of 32 extenders, mostly in a single edit.
  - At this difficulty, neither the method nor the program's structure had room to show an effect on correctness.

## 8. Caveats

- n = 8 per arm. One task, one prompt wording, two models from one family. With every primary measure at the ceiling or floor, the tests have no power.
- Haiku 5.5 was assumed to be weaker than Sonnet 5.5 here. It turned out not to be on this task, except in speed.
- Writers could not run `./datalog` on their own inputs except through `check.sh`, and `check.sh` runs only the visible tests. Several writers and extenders said this stopped them testing edge cases. Four Haiku extenders worked around it by adding temporary visible tests. This constraint is the same for both arms.
- **The metrics are text heuristics** (see `private/KIT-NOTES.md`). One heuristic, `term_repr`, was wrong for 5 programs, as §3 says.
- **The phase 2 kit has one author.** The specification, the tests, the reference and the checker were written by one author (the orchestrator wrote the specification; one Opus subagent wrote the tests, reference and checker). The blind reading and my hand checks guard against a shared misreading only partly.
- **Grading packaging differs between the phases.** The fresh-copy build rule made one phase 1 program score 0 for a packaging defect, not for its logic (deviation 3). Phase 2's README states the rule more explicitly than phase 1's did.
- **The sandbox was not enforced by the kit.** Two Haiku extenders tried to leave their directories, and the harness's permission classifier stopped them, not the experiment's design.
- **Phase 2 is not blind to arm.** The extended programs differ visibly by arm: interfaces and `build-types.sh` against a single file. The directory names were neutral, and the prompts were identical.

## Appendix A: all per-run values (output of `analysis/stats.py`)

The tests on the H1 normal and error splits and on the H5 new and regression splits are exploratory (deviation 9).


### Phase 1, sonnet writers

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| H1 hidden passed /80 | 80 80 80 80 79 79 80 80 | 80 80 80 80 80 80 80 80 | 80 [79–80] | 80 [80–80] | U=24, p=0.4667 (6006/12870) |
| H1 normal-output tests /43 | 43 43 43 43 42 43 43 43 | 43 43 43 43 43 43 43 43 | 43 [42–43] | 43 [43–43] | U=28, p=1.0000 (12870/12870) |
| H1 error tests /37 | 37 37 37 37 37 36 37 37 | 37 37 37 37 37 37 37 37 | 37 [36–37] | 37 [37–37] | U=28, p=1.0000 (12870/12870) |
| H2 runs with failing visible tests | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | U=32, p=1.0000 (12870/12870) |
| check runs, total | 4 2 2 2 2 2 2 2 | 1 1 1 1 1 1 1 1 | 2 [2–4] | 1 [1–1] | |
| --types runs | 3 1 1 1 1 1 1 1 | 0 0 0 0 0 0 0 0 | 1 [1–3] | 0 [0–0] | |
| full runs | 1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–1] | 1 [1–1] | |
| failed builds | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   syntax | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   unbound | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   type | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   other | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| first all-pass run index | 3 2 2 2 2 2 2 2 | 1 1 1 1 1 1 1 1 | 2 [2–3] | 1 [1–1] | |
| span of check runs, s | 34 26 38 26 32 28 26 31 | 0 0 0 0 0 0 0 0 | 29.5 [26–38] | 0 [0–0] | |
| H3 .ml files | 6 5 5 6 5 5 5 5 | 1 1 1 1 1 1 1 1 | 5 [5–6] | 1 [1–1] | |
| H3 .mli files | 4 3 4 4 4 4 3 4 | 0 0 0 0 0 0 0 0 | 4 [3–4] | 0 [0–0] | |
| H3 code lines (.ml) | 353 305 357 310 387 324 319 278 | 338 261 242 342 359 364 247 339 | 321.5 [278–387] | 338.5 [242–364] | |
| H3 interface lines (.mli) | 8 8 20 10 17 16 3 20 | 0 0 0 0 0 0 0 0 | 13 [3–20] | 0 [0–0] | |
| H3 type declarations | 11 8 11 10 10 11 10 9 | 10 6 6 11 11 11 6 10 | 10 [8–11] | 10 [6–11] | |
| H3 constructors | 29 29 29 29 28 29 29 29 | 32 25 26 32 29 30 25 27 | 29 [28–29] | 28 [25–32] | |
| H3 record fields | 2 2 5 4 5 4 4 4 | 9 2 2 9 11 12 2 12 | 4 [2–5] | 9 [2–12] | |
| H3 error variant (1=yes, heuristic) | 1 1 1 1 1 1 1 1 | 0 0 0 0 0 0 0 0 | 1 [1–1] | 0 [0–0] | |
| H3 uses result/Ok/Error | 1 0 0 0 0 0 1 1 | 0 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–0] | |
| H3 exceptions declared | 1 2 2 2 2 2 1 1 | 2 1 1 2 2 1 2 2 | 2 [1–2] | 2 [1–2] | |
| H3 error categories named in exceptions | 0 1 1 1 1 1 0 0 | 1 1 1 1 1 1 1 1 | 1 [0–1] | 1 [1–1] | |
| H3 failwith | 0 0 0 0 0 2 0 0 | 2 0 0 0 0 0 0 0 | 0 [0–2] | 0 [0–2] | |
| H3 raise | 13 11 10 11 8 9 10 9 | 11 11 9 11 10 13 11 14 | 10 [8–13] | 11 [9–14] | |
| H3 try | 5 2 5 2 4 3 2 2 | 7 2 2 5 8 1 3 5 | 2.5 [2–5] | 4 [1–8] | |
| H3 assert false | 2 2 2 3 2 0 2 2 | 2 2 1 4 2 2 2 3 | 2 [0–3] | 2 [1–4] | |
| H3 Hashtbl.find | 5 2 5 2 3 3 1 1 | 5 9 2 10 4 1 1 7 | 2.5 [1–5] | 4.5 [1–10] | |
| H3 other raising stdlib calls | 2 2 2 2 3 2 2 2 | 2 2 2 2 1 2 2 2 | 2 [2–3] | 2 [1–2] | |
| H3 ref | 6 6 12 7 12 11 7 11 | 20 14 13 23 24 26 17 25 | 9 [6–12] | 21.5 [13–26] | |
| H3 mutable | 0 0 1 1 1 2 1 1 | 1 0 0 1 1 1 0 1 | 1 [0–2] | 1 [0–1] | |
| H3 for | 1 1 1 1 1 1 1 1 | 1 1 1 6 2 2 5 5 | 1 [1–1] | 2 [1–6] | |
| H3 while | 4 5 6 5 10 9 6 9 | 10 8 9 11 11 8 11 9 | 6 [4–10] | 9.5 [8–11] | |
| H3 polymorphic compare (heuristic) | 2 2 1 1 1 1 3 1 | 2 1 2 2 2 2 2 2 | 1 [1–3] | 2 [1–2] | |
| H4 tokens | 55147 57939 60359 58622 60471 59664 57616 57899 | 54730 56208 55887 58815 60128 60319 56278 58930 | 58280.5 [55147–60471] | 57546.5 [54730–60319] | |
| H4 duration, ms | 58800 46258 65430 53594 63349 58774 44969 48772 | 59100 38600 38425 55623 67311 66297 39216 56202 | 56184 [44969–65430] | 55912.5 [38425–67311] | |
| tool uses | 4 3 4 3 3 3 3 3 | 2 2 2 2 2 2 2 2 | 3 [3–4] | 2 [2–2] | |

term_repr heuristic: T variant variant variant variant variant variant variant variant; N unknown unknown variant variant variant unknown unknown unknown

### Phase 1, haiku writers

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| H1 hidden passed /80 | 80 80 80 0 80 80 80 80 | 80 80 80 80 80 80 80 80 | 80 [0–80] | 80 [80–80] | U=28, p=1.0000 (12870/12870) |
| H1 normal-output tests /43 | 43 43 43 0 43 43 43 43 | 43 43 43 43 43 43 43 43 | 43 [0–43] | 43 [43–43] | U=28, p=1.0000 (12870/12870) |
| H1 error tests /37 | 37 37 37 0 37 37 37 37 | 37 37 37 37 37 37 37 37 | 37 [0–37] | 37 [37–37] | U=28, p=1.0000 (12870/12870) |
| H2 runs with failing visible tests | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | U=32, p=1.0000 (12870/12870) |
| check runs, total | 4 4 5 4 4 4 3 2 | 1 2 2 1 1 1 1 1 | 4 [2–5] | 1 [1–2] | |
| --types runs | 2 1 2 2 2 2 1 1 | 0 0 0 0 0 0 0 0 | 2 [1–2] | 0 [0–0] | |
| full runs | 2 3 3 2 2 2 2 1 | 1 2 2 1 1 1 1 1 | 2 [1–3] | 1 [1–2] | |
| failed builds | 0 1 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–0] | |
|   syntax | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   unbound | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   type | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   other | 0 1 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–0] | |
| first all-pass run index | 2 3 3 2 2 2 2 2 | 1 1 1 1 1 1 1 1 | 2 [2–3] | 1 [1–1] | |
| span of check runs, s | 106 125 113 89 134 117 109 75 | 0 29 22 0 0 0 0 0 | 111 [75–134] | 0 [0–29] | |
| H3 .ml files | 11 7 7 11 11 9 7 12 | 1 1 1 1 1 1 1 1 | 10 [7–12] | 1 [1–1] | |
| H3 .mli files | 11 6 6 11 10 9 5 11 | 0 0 0 0 0 0 0 0 | 9.5 [5–11] | 0 [0–0] | |
| H3 code lines (.ml) | 509 522 498 433 507 483 500 475 | 607 610 479 589 482 479 508 541 | 499 [433–522] | 524.5 [479–610] | |
| H3 interface lines (.mli) | 65 47 57 53 75 54 10 58 | 0 0 0 0 0 0 0 0 | 55.5 [10–75] | 0 [0–0] | |
| H3 type declarations | 13 10 11 11 14 13 12 12 | 10 11 9 12 9 9 8 14 | 12 [10–14] | 9.5 [8–14] | |
| H3 constructors | 31 26 29 29 31 30 31 26 | 29 30 26 30 25 27 26 32 | 29.5 [26–31] | 28 [25–32] | |
| H3 record fields | 4 4 4 4 8 6 4 4 | 11 11 6 19 7 8 8 14 | 4 [4–8] | 9.5 [6–19] | |
| H3 error variant (1=yes, heuristic) | 1 0 1 1 1 1 1 0 | 0 0 0 0 0 0 0 0 | 1 [0–1] | 0 [0–0] | |
| H3 uses result/Ok/Error | 1 1 0 1 1 1 0 1 | 1 0 1 0 1 1 0 1 | 1 [0–1] | 1 [0–1] | |
| H3 exceptions declared | 1 2 4 2 1 2 1 3 | 2 2 2 2 1 2 1 2 | 2 [1–4] | 2 [1–2] | |
| H3 error categories named in exceptions | 0 1 1 0 0 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [0–1] | 1 [1–1] | |
| H3 failwith | 0 3 2 0 0 0 0 0 | 4 2 2 0 2 0 1 5 | 0 [0–3] | 2 [0–5] | |
| H3 raise | 7 12 10 13 1 10 13 5 | 13 13 14 14 8 13 9 14 | 10 [1–13] | 13 [8–14] | |
| H3 try | 1 2 1 2 1 0 1 3 | 2 2 3 4 1 1 2 1 | 1 [0–3] | 2 [1–4] | |
| H3 assert false | 0 0 1 0 0 0 0 0 | 0 1 0 1 0 0 1 0 | 0 [0–1] | 0 [0–1] | |
| H3 Hashtbl.find | 0 0 3 0 2 0 3 0 | 0 3 1 6 0 0 1 1 | 0 [0–3] | 1 [0–6] | |
| H3 other raising stdlib calls | 2 1 1 2 2 1 1 3 | 0 0 1 0 1 1 2 0 | 1.5 [1–3] | 0.5 [0–2] | |
| H3 ref | 3 6 7 3 10 8 7 6 | 22 18 9 20 9 11 12 16 | 6.5 [3–10] | 14 [9–22] | |
| H3 mutable | 0 0 1 0 0 1 1 0 | 0 2 0 2 1 1 1 3 | 0 [0–1] | 1 [0–3] | |
| H3 for | 1 2 3 1 1 1 2 2 | 3 2 2 1 2 2 2 4 | 1.5 [1–3] | 2 [1–4] | |
| H3 while | 0 2 3 0 6 3 3 1 | 11 7 6 7 5 10 10 5 | 2.5 [0–6] | 7 [5–11] | |
| H3 polymorphic compare (heuristic) | 3 1 1 4 4 3 2 4 | 3 2 1 1 1 0 2 2 | 3 [1–4] | 1.5 [0–3] | |
| H4 tokens | 96734 99041 95050 101577 108096 106186 94437 101999 | 102305 108415 87142 108008 92476 98921 90093 108416 | 100309 [94437–108096] | 100613 [87142–108416] | |
| H4 duration, ms | 181775 193759 187397 206243 233778 222193 173030 198494 | 207118 226842 145524 232383 162870 185805 155805 228548 | 196126 [173030–233778] | 196462 [145524–232383] | |
| tool uses | 18 25 15 33 34 30 20 32 | 4 12 11 5 7 8 5 4 | 27.5 [15–34] | 6 [4–12] | |

term_repr heuristic: T variant variant variant variant variant variant variant variant; N variant variant variant variant variant variant variant variant

### Phase 2, haiku extenders (columns: original writer's run T01..T08, N01..N08)

codes: T P11 P15 P03 P02 P07 P08 P10 P06; N P01 P09 P05 P14 P13 P04 P16 P12

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| H5 hidden2 passed /172 | 172 172 172 172 172 172 172 172 | 172 172 172 172 172 172 172 172 | 172 [172–172] | 172 [172–172] | U=32, p=1.0000 (12870/12870) |
| H5 new tests /92 | 92 92 92 92 92 92 92 92 | 92 92 92 92 92 92 92 92 | 92 [92–92] | 92 [92–92] | U=32, p=1.0000 (12870/12870) |
| H5 regression tests /80 | 80 80 80 80 80 80 80 80 | 80 80 80 80 80 80 80 80 | 80 [80–80] | 80 [80–80] | U=32, p=1.0000 (12870/12870) |
| new, status 0 /49 | 49 49 49 49 49 49 49 49 | 49 49 49 49 49 49 49 49 | 49 [49–49] | 49 [49–49] | |
| new, status 1 /43 | 43 43 43 43 43 43 43 43 | 43 43 43 43 43 43 43 43 | 43 [43–43] | 43 [43–43] | |
| H6 runs with failing visible tests | 0 1 1 0 0 0 0 0 | 2 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–2] | U=35, p=1.0000 (12870/12870) |
| check runs, total | 2 4 4 1 1 3 3 3 | 3 1 2 1 2 1 1 1 | 3 [1–4] | 1 [1–3] | |
| --types runs | 1 1 0 0 0 0 0 1 | 0 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–0] | |
| failed builds | 0 0 0 0 0 2 0 0 | 0 0 1 0 1 0 0 0 | 0 [0–2] | 0 [0–1] | |
| first all-pass run index | 1 1 1 1 1 3 1 1 | 2 1 2 1 2 1 1 1 | 1 [1–3] | 1 [1–2] | |
| lines added (diff) | 133 118 125 114 156 134 108 121 | 99 118 114 83 120 103 85 89 | 123 [108–156] | 101 [83–120] | |
| lines removed (diff) | 29 29 40 29 48 40 26 39 | 41 43 39 15 53 33 21 22 | 34 [26–48] | 36 [15–53] | |
| source files changed | 7 6 7 8 8 8 5 7 | 1 1 1 1 1 1 1 1 | 7 [5–8] | 1 [1–1] | |
| source files added | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| type definitions changed (1=yes) | 1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–1] | 1 [1–1] | |
| constructors added | 9 9 12 9 9 9 9 9 | 10 9 11 9 10 8 8 9 | 9 [9–12] | 9 [8–11] | |
| type declarations after | 11 8 12 10 10 11 10 9 | 11 7 6 11 12 11 6 11 | 10 [8–12] | 11 [6–12] | |
| constructors after | 38 38 39 38 37 38 38 38 | 39 33 35 41 39 36 32 36 | 38 [37–39] | 36 [32–41] | |
| failwith after | 0 0 0 0 0 2 0 0 | 2 0 0 0 0 0 0 0 | 0 [0–2] | 0 [0–2] | |
| raise after | 17 14 13 15 11 13 15 13 | 17 14 12 16 13 16 17 19 | 13.5 [11–17] | 16 [12–19] | |
| code lines after | 439 379 426 384 474 402 389 345 | 395 328 312 409 423 432 308 406 | 395.5 [345–474] | 400.5 [308–432] | |
| tokens | 94275 89686 101265 84416 94306 101706 93087 100532 | 100386 83263 87421 88179 90546 95661 87525 94505 | 94290.5 [84416–101706] | 89362.5 [83263–100386] | |
| duration, ms | 97604 102863 122220 82999 106980 131089 106953 131051 | 124158 89460 93538 93693 110289 90907 81214 96123 | 106966 [82999–131089] | 93615.5 [81214–124158] | |
| tool uses | 22 15 26 9 20 29 26 19 | 9 6 12 20 7 8 8 6 | 21 [9–29] | 8 [6–20] | |

first failed build: P05(N03) #1 syntax: Error: Comment not terminated; P08(T06) #1 syntax: Error: Comment not terminated; P13(N05) #1 syntax: Error: Comment not terminated

failed tests: 

### Phase 2, sonnet extenders (columns: original writer's run T01..T08, N01..N08)

codes: T P11 P15 P03 P02 P07 P08 P10 P06; N P01 P09 P05 P14 P13 P04 P16 P12

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| H5 hidden2 passed /172 | 172 172 172 172 167 171 172 172 | 172 172 172 172 172 172 172 172 | 172 [167–172] | 172 [172–172] | U=24, p=0.4667 (6006/12870) |
| H5 new tests /92 | 92 92 92 92 88 92 92 92 | 92 92 92 92 92 92 92 92 | 92 [88–92] | 92 [92–92] | U=28, p=1.0000 (12870/12870) |
| H5 regression tests /80 | 80 80 80 80 79 79 80 80 | 80 80 80 80 80 80 80 80 | 80 [79–80] | 80 [80–80] | U=24, p=0.4667 (6006/12870) |
| new, status 0 /49 | 49 49 49 49 45 49 49 49 | 49 49 49 49 49 49 49 49 | 49 [45–49] | 49 [49–49] | |
| new, status 1 /43 | 43 43 43 43 43 43 43 43 | 43 43 43 43 43 43 43 43 | 43 [43–43] | 43 [43–43] | |
| H6 runs with failing visible tests | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | U=32, p=1.0000 (12870/12870) |
| check runs, total | 1 1 2 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–2] | 1 [1–1] | |
| --types runs | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| failed builds | 0 0 1 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–0] | |
| first all-pass run index | 1 1 2 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–2] | 1 [1–1] | |
| lines added (diff) | 85 79 101 85 93 98 70 80 | 71 65 68 66 65 73 58 55 | 85 [70–101] | 65.5 [55–73] | |
| lines removed (diff) | 20 13 30 20 17 23 12 25 | 14 19 19 13 15 18 17 16 | 20 [12–30] | 16.5 [13–19] | |
| source files changed | 7 6 7 8 8 7 5 7 | 1 1 1 1 1 1 1 1 | 7 [5–8] | 1 [1–1] | |
| source files added | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| type definitions changed (1=yes) | 1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–1] | 1 [1–1] | |
| constructors added | 9 9 9 9 9 9 9 9 | 9 7 8 9 5 10 7 5 | 9 [9–9] | 7.5 [5–10] | |
| type declarations after | 11 8 11 10 10 11 10 9 | 10 6 6 11 11 11 6 10 | 10 [8–11] | 10 [6–11] | |
| constructors after | 38 38 38 38 37 38 38 38 | 41 32 34 41 34 40 32 32 | 38 [37–38] | 34 [32–41] | |
| failwith after | 0 0 0 0 0 2 0 0 | 2 0 0 0 0 0 0 0 | 0 [0–2] | 0 [0–2] | |
| raise after | 18 15 14 15 12 13 15 13 | 16 15 13 16 14 17 16 19 | 14.5 [12–18] | 16 [13–19] | |
| code lines after | 412 369 418 372 459 395 376 329 | 395 306 291 394 409 419 288 378 | 385.5 [329–459] | 386 [288–419] | |
| tokens | 66720 64344 66890 64182 64055 65823 61399 63998 | 64801 63528 62626 64525 64403 65985 62864 62865 | 64263 [61399–66890] | 63965.5 [62626–65985] | |
| duration, ms | 33921 27950 37423 26843 36027 29622 24164 29217 | 25195 24007 27410 24159 23662 26784 24408 26671 | 29419.5 [24164–37423] | 24801.5 [23662–27410] | |
| tool uses | 5 4 5 4 7 4 4 5 | 3 4 5 3 3 3 3 4 | 4.5 [4–7] | 3 [3–5] | |

first failed build: P03(T03) #1 type: Error: This variant expression is expected to have type tok

failed tests: P07(T05): ord-04-ground-constants;ord-30-big-sort;reg-cmp-05-filters-first;str-09-vs-identifier-and-int;str-10-sort-mixed; P08(T06): reg-uns-03-fact-anon
