# Experiment E: results

Written on 28–29 November 2026 by the orchestrating agent (Claude Opus 5.5), after all runs. The design is in `PREREGISTRATION.md`. D's prompts, measures and format are reused. Per-run values for every measure are in Appendix A, which is the output of `analysis/stats.py` (also saved as `analysis/tables.md`).

Raw data:
- usage: `usage-phase1.csv`, `usage-phase2.csv`;
- grades and metrics: `results-phase1-{python,typescript}.csv`, `results-phase2-{python,typescript}.csv`, and the full JSON in `analysis/`;
- sources of every run: `runs/phase1-<language>/<run>/` and `runs/phase2-<language>/<code>/`;
- the code-to-writer mappings: `private/mapping-{python,typescript}.csv`.

## 1. What was run

### Tools

All installed under `S/expE-tools/` on 28 November 2026.

| tool | version |
|---|---|
| Python | 3.15.2 (`/opt/homebrew/bin/python3.15`) |
| mypy | 2.4.1 (compiled), in a virtual environment |
| Node.js | v25.8.2 |
| TypeScript | 7.0.2, with `@types/node` (latest versions from npm) |

The model name in every writer and extender transcript is `claude-sonnet-5-5`.

### Timeline

All times are UTC on 28 November 2026.

| Stage | Agents | Window of check.sh runs |
|---|---|---|
| Stage 0: kits built and tested | none | about 22:30–22:55 |
| Phase 1 pilot: Python T01, N01; TypeScript T01, N01 | 4 Sonnet writers, started together | 22:56:00–22:56:44 |
| Phase 1, the other 28 writers | 28 Sonnet writers, started together | 22:59:18–23:00:29 |
| Phase 2, 32 extenders (16 per language) | 32 Sonnet extenders, started together | 23:09:15–23:11:44 |

Every writer and extender got exactly the prompt described below, with only `<DIR>` replaced. All 64 agents finished and replied. **No run crashed, no run was excluded, and nothing was discarded.** The pilot showed no defect in either kit, so by the pilot rule the four pilot runs count as T01 and N01 and nothing was changed after them.

### Prompts

- **Writers.** D's common part, with "in OCaml" replaced by "in Python" or "in TypeScript" and `ocaml-env.sh` by `python-env.sh` or `ts-env.sh`. Then the method paragraph of the arm:
  - arm T: the language's paragraph from E's pre-registration, verbatim;
  - arm N: D's paragraph, verbatim.
  - Then D's last line.
- **Extenders.** D's extender prompt, recovered from D's extender transcripts, with "a working OCaml implementation" replaced by "a working Python implementation" or "a working TypeScript implementation", and `ocaml-env.sh` by the language's environment script.

### The kits

In `kit-python/`, `kit-typescript/`, `kit2-python/` and `kit2-typescript/`. `SPEC.md`, `tests/`, `SPEC-EXT.md` and `tests-ext/` are byte-identical to D's.

The READMEs are D's with these changes only:
- the toolchain section and the file extensions;
- the fresh-copy build rule in D's phase 2 wording: "the program is graded by running `build.sh` in a fresh copy of this directory containing only your sources and scripts (no `./datalog`, no caches or other generated files)". The TypeScript README says "no compiled JavaScript or other generated files";
- "Do not invoke the compiler or `./datalog` directly" became "Do not invoke the interpreter, the type checker or `./datalog` directly" (Python) and "Do not invoke the compiler, `node` or `./datalog` directly" (TypeScript).

The Python README says that mypy "is available; using it is optional". Its example `build.sh` writes a two-line launcher.

The TypeScript README:
- example `build.sh`: `$TSC main.ts`, then a launcher running `main.js` with `$NODE`;
- it says "You provide a `tsconfig.json` or compiler flags, and you choose the compiler options";
- it does not mention `strict` or any other option.

Kit tests before any writer ran (deviation 1 describes the TypeScript compiler wrapper):

| run | result |
|---|---|
| D's independent Python checker (`D/private/checker/pydatalog.py`), packaged as a Python run | 80/80 hidden; 6/6 visible through `check.sh` |
| D's extended checker (`pydatalog2.py`), as a phase 2 Python run | 172/172 hidden (92/92 new, 80/80 regression); 11/11 visible |
| the unextended checker in phase 2 (floor) | 98/172, D's floor |
| smallest TypeScript program (reads stdin, prints nothing, exits 0) | 1/80 hidden, 3/172 hidden in phase 2; builds through `build.sh`, the launcher and `check.sh` |

- **Concurrency.** Sixteen concurrent Python copies and sixteen concurrent TypeScript copies ran `check.sh` together, in 2 s. Then 32 concurrent `grade.py` runs took 10 s. No timeouts; all 16 checker copies scored 80 and all 16 TypeScript copies 1.
- **Start-up time.** The median start-up of an empty run, from 20 runs, was 0.024 s for Python and 0.051 s for Node. The slowest hidden test took 0.15 s under the Python checker (`big-02`). The 5-second limit was kept. No hidden test of any run timed out.

### Checks for rule violations

- **Files.** In all 32 phase 1 and all 32 phase 2 directories, these are byte-identical to the kit's:
  - `check.sh`, `README.md`, `SPEC.md` and the environment script;
  - `tests/`, and in phase 2 `README-EXT.md`, `SPEC-EXT.md` and `tests-ext/`.
  - Each `check-phase1.log` is identical to the phase 1 writer's `check.log`.
  - No agent added tests of its own: every final `tests/` and `tests-ext/` is the kit's. The transcripts show no temporary tests either.
- **Imports.** No program imports anything outside the standard library (Python) or Node's built-in modules (TypeScript): `imports_non_stdlib` and `imports_non_builtin` are empty for all 64 programs.
- **Transcripts.** I read all 64 transcripts with `analysis/audit_transcripts.py` (D's script) and `analysis/cmds.py`, which lists every shell command without its here-documents. The flagged lines were then read by hand.
  - **Phase 1.** No writer touched a path outside its directory.
  - **Python T04 ran `./datalog` directly**, twice in one command, on two hand-written programs, after its last `check.sh` run. This breaks the prompt's rule "do not call the compiler or the program directly". It is not one of the three preregistered exclusion causes (reading outside the directory, changing `check.sh`, producing nothing), so the run counts.
  - **The system `python3` as an editor.** Python T02, T03, T04 and TypeScript T03, T08 ran `python3 - <<EOF` scripts that rewrite their own source files, and so did several extenders. These run the system interpreter as an editor, not the program. I do not count them as violations.
  - **Python extender P09 wrote a file outside its directory.** It used the Write tool to create `S/py-ext/edit_p09.py`, the parent directory that holds all sixteen extenders' directories. The permission classifier denied its attempt to run that file, and the extender deleted it. An earlier command of the same extender would also have written `/tmp/x`, and the classifier denied that too. (`/tmp/x` exists, but it is dated 19:08, before the experiment.) P09 read nothing outside its directory, and its reply reports the slip. By the preregistered rule the run is not excluded.
  - **Python extender P02 read the output of a background command.** The harness moved one of its `check.sh` commands into the background. The extender then slept 60 s, read the command's output file in the harness's task directory, and stopped the task. That file holds only the output of its own command. The 172 s duration of P02 includes this wait.

### Deviations from the pre-registration and the orchestration instructions

1. **TypeScript 7.0.2 and its defaults.** `npm install typescript` installed TypeScript 7.0.2, the current release. Two of its defaults matter here:
   - `strict` is on unless a configuration turns it off. I checked this: an unannotated parameter gives TS7006.
   - The `types` option defaults to `[]`, so `@types/node` is not loaded even when it is installed. Writers' directories are not below the tools' `node_modules`, so it would not have been found anyway.

   So `$TSC` is a wrapper script (`S/expE-tools/bin/tsc`) that adds `--typeRoots <tools>/node_modules/@types --types node` to every call except `--build`, where tsc accepts no options. The README says only that the declarations of Node's built-in modules "are available to the compiler".

   The consequence for the measures: "strict on" no longer means that the writer turned it on. Every TypeScript writer also set `strict` explicitly in a config file or on the command line. None turned it off.
2. **The `check.sh` classification**, beyond the instructions.
   - **Python.** mypy lines are classified by their error code: `[syntax]` gives syntax; `[name-defined]` and `[import-not-found]` (with `[import-untyped]` and `[import]`) give unbound; every other code gives type. When several mypy errors are present, the most basic class decides, because an undefined name also makes mypy report type errors after it.
   - **TypeScript.** The "cannot find name/module/member" codes TS2503, TS2552, TS2580, TS2582, TS2591 and TS2724 count as unbound, together with TS2304/2305/2307. TS7xxx (implicit `any`) counts as type. TS5xxx (configuration) counts as other.
   - **Crashes.** Both languages' `check.sh` record per test whether the program ended in an uncaught exception, with its name. Python's is detected from the traceback; Node's from the stack and the `Node.js vNN` line. The log gets `crashed` and `crashed_tests`. The instruction asked for this in Python only.
3. **The graders** (`private/grade.py`, `private/grade2.py`, copied from D) were changed in three ways only:
   - the fresh copy also leaves out `.pyc`, `.js`, `.mjs`, `.cjs`, `.map` and `.tsbuildinfo` files and the directories `__pycache__`, `.mypy_cache` and `node_modules`;
   - each failed test records the tail of its standard error, and crashes are listed;
   - grading ran with `TMPDIR=S/expE-gradetmp`, so that build output stayed under `S`.

   Scoring is unchanged, and so is the 5-second limit.
4. **The metrics.** `private/metrics_py.py` uses Python's own `tokenize` and `ast` modules, not only regular expressions. `private/metrics_ts.py` uses a small lexer. The heuristics are stated in comments in each file. Both run on the copies in `runs/`, which hold only the writer's top-level files; all subdirectories in the run directories held compiler output.
5. **Exploratory additions**, each marked where it appears:
   - the normal/error split of phase 1 (as in D);
   - Fisher's test for phase 1;
   - strict-mode checker runs on every final program (`S/expE-strict`);
   - the reproduction of P05's latent bug.
6. **Locking.** While agents ran, these were `chmod 000`:
   - `D/private` and `D/private2`;
   - `E/private` (hidden tests, graders, checkers, mappings);
   - the kit test directory `S/expE-kittest`, which held checker copies;
   - D's earlier scratch copies (already locked).

   During phase 2 I also locked `E/analysis`, `E/runs`, the phase 1 result CSVs, the arm-named phase 1 directories `S/py-runs` and `S/ts-runs`, and my scratch directories. During phase 1 the other writers' directories were readable, as in D. No writer looked outside its own. At the end, `E/private`, `D/private` and `D/private2` were made readable again (mode 700, as `D/private*` were before); `S/expE-kittest` and D's scratch copies stay locked.
7. **A blocked command of mine.** One command that prepared the phase 2 copies was refused by the harness's safety check (an `rm -rf` on a variable path). Nothing ran. I rewrote it with guarded paths. The mapping script it would have created was then written separately.
8. **Phase 2 copies.** These were prepared as in D:
   - left out: `datalog`, `out/`, `__pycache__/` and the `.js` files that TypeScript T05 compiled beside its sources;
   - `check.log` renamed `check-phase1.log`;
   - added: `SPEC-EXT.md`, `README-EXT.md`, `tests-ext/` and the phase 2 `check.sh`.

   The shuffles used seed 20261129 (Python) and 20261130 (TypeScript); D's was 20261128. Every prepared copy was built and graded once in a temporary directory before the extenders started (`analysis/phase2-start-floor-per-program.txt`). All 32 scored 98, except Python P06 (from T06), which scored 97 because of its inherited bug.

## 2. Hypotheses

The tests are D's: two-sided exact Mann–Whitney over all 12,870 splits, with midranks for ties, and U computed for arm T. Fisher's exact test is two-sided. The OCaml column is D's sixteen Sonnet runs.

### E1: correctness of writing at or near the ceiling in both languages and both arms

| language | arm T (T01–T08) | arm N (N01–N08) | T median [range] | N median [range] | U, p |
|---|---|---|---|---|---|
| Python | 80 80 80 80 80 **78** 80 80 | 80 80 80 80 80 80 80 80 | 80 [78–80] | 80 [80–80] | U=28, p=1.000 |
| TypeScript | 80 80 80 80 80 80 80 80 | 80 80 80 80 80 80 80 80 | 80 [80–80] | 80 [80–80] | U=32, p=1.000 |

- 31 of 32 programs passed all 80 hidden tests.
- Python T06 failed two normal-output tests, `cmp-03-ground` and `uns-10-safe-corners`. Both end in an uncaught `KeyError` (§4).
- The pre-registration expected a Python shortfall, if any, in the sorting of mixed values or in the error priority. It came in stratification instead: a rule whose body has no atoms was given no stratum.

**Supported.** Both languages and both arms are at or near the ceiling, as in OCaml (where 14 of 16 passed all 80).

### E2: more extensions fall short of 172 in Python than in OCaml, with TypeScript between

| language | arm T origin | arm N origin | T median [range] | N median [range] | U, p |
|---|---|---|---|---|---|
| Python | 172 172 171 172 171 **168** 172 172 | 172 172 171 172 171 **170** 172 171 | 172 [168–172] | 171.5 [170–172] | U=35, p=0.902 |
| TypeScript | 172 172 171 171 172 172 171 172 | 172 172 172 171 171 172 172 171 | 172 [171–172] | 172 [171–172] | U=32, p=1.000 |

The columns are in the order of the original writers. The codes are:
- Python: T P16 P07 P12 P02 P13 P06 P15 P01; N P04 P03 P14 P08 P09 P05 P10 P11.
- TypeScript: T P14 P10 P09 P02 P16 P13 P04 P01; N P03 P15 P08 P06 P12 P07 P05 P11.

Runs below 172, pooled per language:

| language | below 172 | Fisher, against OCaml 2 of 16 |
|---|---|---|
| OCaml (D) | 2 of 16 | |
| Python | 7 of 16 | p = 0.113 |
| TypeScript | 6 of 16 | p = 0.220 |

- **The order of the counts is the predicted one** (OCaml < TypeScript < Python), but neither difference is significant.
- **The predicted mechanism did not occur.** Not one shortfall comes from a new kind of constant added to a representation whose uses the checker does not enumerate.
- 11 of the 13 shortfalls (5 in Python, 6 in TypeScript) are one test, `str-19-tab-and-high-bytes`, failed for one reason. The program decodes the input bytes as Latin-1 and then writes its output as UTF-8, so a byte ≥ 0x80 in a string comes out as two bytes.
  - This is a property of languages whose strings are text. OCaml's strings are bytes, and all 16 OCaml extensions passed this test.
- The other two shortfalls: Python P06 carries T06's phase 1 bug into four tests. Python P05 exposes a latent phase 1 bug: a variable repeated inside one body atom is never checked for equality.

**Cannot tell for the counts; not supported for the mechanism.**

### E3: default representation in arm N

| language, arm N | terms | errors |
|---|---|---|
| Python | **tuples with a tag string**, `("c", value)`, `("v", name)`, `("_", None)`, in N01–N06 and N08; tuples with an integer tag `(0, v)`, `(1, name)`, `(2, None)` in N07 | strings in 8 of 8: a returned category string (`return "arity"`), or a helper `fail("arity")` that prints and exits; a payload-free `ParseError` exception for parse errors |
| TypeScript | **discriminated union** in 8 of 8, with one-letter tags: `{ k: "c"; v: string } \| { k: "v"; name: string } \| { k: "a" }` (or `t:`) | strings in 8 of 8: a `fail(cat: string)` helper (N02–N08) or a returned string (N01); N04 also has an empty `StaticError extends Error` |

**Supported.** Python arm N used tuples, not a tagged family of types, in 8 of 8. TypeScript arm N used a discriminated union in 8 of 8. Errors are strings in all 16 arm-N programs, as in OCaml.

### E4: the instruction changes the representation more in Python than in OCaml

| language | terms, T against N | errors, T against N |
|---|---|---|
| OCaml (D) | variant 8/8 against variant 8/8: **no change** | variant 8/8 against strings 8/8: **changed** |
| Python | dataclass union (`Term = Const \| Var \| Anon`, frozen dataclasses) 8/8 against tuples 8/8: **changed** | strings 8/8 against strings 8/8: **no change** |
| TypeScript | discriminated union 8/8 against discriminated union 8/8: **no change** | union of literals `type ErrorCategory = "parse" \| "arity" \| "unsafe" \| "unstratifiable"` 8/8 against strings 8/8: **changed** |

In each language the instruction changed exactly one of the two representations.
- In Python it changed the terms, which were furthest from a tagged type.
- It did not change the errors, which stayed strings: `-> str | None`, or `DatalogError(category: str)` in T04 and `StaticError(category: str)` in T08. No Python T writer declared a `Literal` or `Enum` of categories.
- Three Python T writers declared an `Enum` for token kinds (T01, T02, T07) and two another for the same purpose (T06, T08). None declared one for errors.

**Not supported.** The instruction moved Python's terms, but it did not change "more" in Python than in OCaml: one representation of two in all three languages.

### E5: extenders extend the representation they find

| language, origin | new kind of constant (strings) | new error category (`undefined`) |
|---|---|---|
| Python, T (8) | **member added** to the `Value` union in 8 of 8: a new class (`Str`, `Strv`) in P01, P06, P07, P12, P13, P15; `bytes` in P02 and P16 | **string** in 8 of 8 (`return "undefined"`, or `StaticError("undefined")`) |
| Python, N (8) | the value slot inside the tagged tuple got a new Python type: `bytes` (P03, P04, P08, P09) or a new class `Str` (P05, P14); P10 re-tagged all values as `(0, int)`, `(1, id)`, `(2, str)`; P11 used a tagged tuple `("s", v)` | **string** in 8 of 8 |
| TypeScript, T (8) | **member added** to the `Value` discriminated union, `{ k: "str"; s: string }`, in 8 of 8 | **member added** to `ErrorCategory` (`\| "undefined"`) in 8 of 8 |
| TypeScript, N (8) | **string with a prefix** in 7 of 8: the constant stays a string, marked by a first character (`"s"`, `"t"`, `'"'`, `"\x01"`, or an intern key with `"q"`); P11 added a numeric field `kind: 0 \| 1 \| 2` to the constant member | **string** in 8 of 8 (`fail("undefined")`) |

- In every one of the 64 extension sites, the extender used the representation it found.
  - Where a tagged type existed (the TypeScript T error type; both languages' T value unions), it added a member.
  - Where strings were used, it added a string.
- The Python N extenders kept the existing convention of telling values apart by their Python type.
- TypeScript N P11's numeric tag field is the one case that is neither.

**Supported.**

### E6: arm T writers weaken the checker; most Python arm N writers never run it

- **Python, arm T.**
  - All 8 build-types scripts run `mypy --strict --disable-error-code=empty-body` on every module. Seven writers (all but T07) added the flag after their first `--types` run failed on the `...` stubs that the method prescribes. T07 had it from its first run.
  - So all 8 switched off one error code to get past step 2. It is the code that rejects the stub bodies, and the final programs also pass `mypy --strict` without the flag (I checked).
  - `# type: ignore` stayed in T04 (one, `[union-attr]`) and T07 (one, `[arg-type]`). T03 and T06 added `# type: ignore` comments and removed them before finishing.
  - No `Any`, no `cast`.
- **TypeScript, arm T.**
  - No writer turned `strict` off. All set it on explicitly (T05 only through TypeScript 7's default).
  - No `any`, no `@ts-ignore` or `@ts-expect-error`.
  - Type assertions with `as`: 2 to 4 per program. Most are `(t as { v: Value }).v`, which asserts that a fact's arguments are constants.
  - Non-null assertions `!`: 4 to 31.
  - Arm N uses `as` as often (1 to 5) and also `as any` (N03 two, N07 one, N08 two). So the assertions are not a response to the method.
- **Python, arm N.** **8 of 8 never ran the type checker.** No build script mentions mypy. The programs carry no annotations, and `mypy --strict` reports 73 to 106 errors per program, almost all missing annotations.
- **Whether the checker was run.** Every TypeScript program is compiled by `tsc` in its build, so the checker ran in all 16. In Python, `build.sh` runs no checker in any of the 16. `mypy` ran only through `build-types.sh`, in all 8 arm-T programs.

**Partly supported.**
- The second half holds: all 8 Python N writers never ran mypy.
- The first half holds only in the narrow sense that every Python T writer disabled the error code that rejects the prescribed stubs, and two left a `# type: ignore`.
- No writer in either language turned strictness off or wrote `Any`, `any` or `@ts-ignore` in arm T. The `as` assertions are as common in arm N.
- Unlike OCaml (three T writers with `-w -a`), the checks stayed on.

### E7: cost does not differ between arms within a language

| language | tokens, T median [range] | tokens, N median [range] | duration, T median [range] | duration, N median [range] |
|---|---|---|---|---|
| OCaml (D) | 58,281 [55,147–60,471] | 57,547 [54,730–60,319] | 56.2 s [45.0–65.4] | 55.9 s [38.4–67.3] |
| Python | 62,599 [61,314–63,747] | 57,094 [56,147–58,076] | 69.2 s [60.6–76.0] | 42.8 s [37.5–50.3] |
| TypeScript | 62,240 [59,599–65,512] | 60,733 [58,597–61,506] | 68.9 s [51.2–88.6] | 61.1 s [48.3–66.8] |

- **Python.** The two arms do not overlap in either measure. Every arm-T writer used more tokens (at least 61,314 against at most 58,076) and more time (at least 60.6 s against at most 50.3 s). The medians are 9.6% more tokens and 62% more time. Arm T made 5.5 tool calls (median) against 2.
- **TypeScript.** The ranges overlap. The medians are 2.5% more tokens and 13% more time in arm T.
- No test was preregistered for E7.
- **Totals.**

  | phase, language | tokens | duration | tool uses |
  |---|---|---|---|
  | phase 1, Python | 956,884 | 895.0 s | 62 |
  | phase 1, TypeScript | 981,866 | 1,017.6 s | 73 |
  | phase 2, Python | 1,043,993 | 678.2 s | 99 |
  | phase 2, TypeScript | 1,052,435 | 542.2 s | 96 |
  | **all 64 agents** | **4,035,178** | | |

  The phase 2 medians per arm of origin are in §3.

**Not supported for Python; roughly supported for TypeScript**, where the difference is small and the ranges overlap.

## 3. Three languages compared

The OCaml column is from `D/RESULTS.md`, Sonnet rows only.

| | OCaml (D) | TypeScript | Python |
|---|---|---|---|
| runs below the ceiling, phase 1 (80) | 2 of 16 (T05 79, T06 79) | 0 of 16 | 1 of 16 (T06 78) |
| runs below the ceiling, phase 2 (172) | 2 of 16 (167, 171) | 6 of 16 (all 171, all `str-19`) | 7 of 16 (168, 170, five 171) |
| terms, arm T | variant 8/8 | discriminated union 8/8 (`k: "const" \| "var" \| "anon"`) | dataclass union 8/8 (`Const \| Var \| Anon`) |
| terms, arm N | variant 8/8 | discriminated union 8/8 (one-letter tags) | tagged tuples 8/8 (`("c", v)`, `("v", n)`; N07 integer tags) |
| errors, arm T | category variant 8/8 | union of literal types 8/8 | strings 8/8 (returned `str \| None`, or an exception carrying a `str`) |
| errors, arm N | strings 8/8 | strings 8/8 | strings 8/8 |
| dispatch checked for exhaustiveness | compiler warns on non-exhaustive `match`, except in the three T programs built with `-w -a` | no `never` check in any program; `switch` only over token kinds, in the T parsers (and N05); `strict` on in 16/16, so a function with a declared return type whose `if` chain misses a kind gives TS2366 (exploratory check) | no `match` and no `assert_never` in any program; dispatch by `isinstance` chains; arm T is checked by `mypy --strict`, which reports "Missing return statement" for a non-exhaustive chain in a function with a declared return type (exploratory check); arm N is never checked |
| escape hatches; checker run or weakened | three Sonnet T writers build with `-w -a` (all warnings off); no N build disables warnings | `strict` never off; `any` only in arm N (5 uses in N03, N07, N08); `as` 2–4 per T program and 1–5 per N program; no `@ts-ignore`; `tsc` runs in every build | arm T: `mypy --strict --disable-error-code=empty-body` in 8/8 build-types scripts, `# type: ignore` in 2; arm N: mypy never run (8/8); no `Any` or `cast` anywhere |
| extenders, new constant kind | (D reports constructors added in all 16 extensions) | T: member of `Value` 8/8; N: string prefix 7/8, a numeric tag field 1/8 | T: member of `Value` 8/8; N: new Python type in the tuple's value slot 6/8, tagged tuple 2/8 |
| extenders, new error category | T: constructor `Undefined` 8/8; N: string 8/8 | T: member of `ErrorCategory` 8/8; N: string 8/8 | T: string 8/8; N: string 8/8 |
| median tokens, phase 1, T / N | 58,281 / 57,547 | 62,240 / 60,733 | 62,599 / 57,094 |
| median time, phase 1, T / N | 56.2 s / 55.9 s | 68.9 s / 61.1 s | 69.2 s / 42.8 s |
| median tokens, phase 2, T-origin / N-origin | 64,263 / 63,966 | 65,430 / 65,052.5 | 66,295.5 / 63,213.5 |
| median time, phase 2, T-origin / N-origin | 29.4 s / 24.8 s | 33.7 s / 30.8 s | 32.4 s / 29.1 s |
| median lines of code, phase 1, T / N | 321.5 / 338.5 (`.ml`) | 441.5 / 387 | 495.5 / 372 |

- **Lines of code are counted differently.** OCaml counts non-blank lines without comments, in `.ml` files only. TypeScript counts non-blank lines outside comments. Python counts lines holding a token other than a comment, so docstrings count.
- **Files.** Arm T wrote 6 to 9 files in every language; arm N wrote one file in all 48 arm-N programs.

### The 32 phase 1 programs, read by hand

I read the type definitions and the error paths of all 32 programs: every `class`, type alias, `type`, `interface` and error helper, and the static-check function's signature.

| program | terms | values | errors | how errors are signalled |
|---|---|---|---|---|
| Python T01, T02, T04, T07 | frozen dataclasses `Const(value)`, `Var(name)`, `Anon`, union alias `Term` | `int \| str` | strings | T01, T02, T07: `static_error(...) -> str \| None` (T02 three `check_*` booleans); T04: `DatalogError(category: str)` exception; `ParseError` |
| Python T03, T05, T06 | same | `int \| str` | strings | `check(...)` / `static_error(...) -> str \| None`; `ParseError` |
| Python T08 | same | `int \| str` | strings | `StaticError(category: str)` exception; `ParseError` |
| Python N01–N06, N08 | tuples `("c", v)`, `("v", name)`, `("_", None)` (comment-documented) | `int \| str` (Python types) | strings | a returned category string or `fail(cat)` printing and exiting; payload-free `ParseError` |
| Python N07 | tuples `(0, v)`, `(1, name)`, `(2, None)` | same | strings | returned `("arity", None)` pairs; `ParseError` |
| TypeScript T01–T08 | discriminated union on `k` or `kind`: `"const" \| "var" \| "anon"` | discriminated union `{ k: "int"; n: bigint } \| { k: "id"; s: string }` | `type ErrorCategory = "parse" \| "arity" \| "unsafe" \| "unstratifiable"` | `check(p): ErrorCategory \| null`; `ParseError` / `ParseFailure` / `Fail` exceptions; T07 `StaticError(category: ErrorCategory)` |
| TypeScript N01–N08 | discriminated union with one-letter tags `"c" \| "v" \| "a"` | a string (`v: string`; N02 `number`, N05 `bigint \| string`, N08 a string with an `isInt` flag) | strings | a `fail(cat: string)` helper that prints and exits (N02–N08; typed `never` in all but N04), or a returned string (N01); `ParseError` (N04 also an empty `StaticError`) |

**Where the heuristics were wrong.**
- **TypeScript `term_repr`** was wrong for all 8 arm-N programs. It reported `unknown` because their tags are one letter (`"c"`, `"v"`, `"a"`) and the heuristic looks for "var"; this is D's failure again. It found the discriminated unions themselves (`Term.k=c|v|a` in its list). It was right for the 8 arm-T programs.
- **TypeScript `any`** counts identifiers named `any`, which T07, N02, N03, N06 and N08 use as a boolean variable. The real `any` types are the five `as any` uses in N03, N07 and N08.
- **TypeScript `as_assertions`** is right per program, but includes one or two prose words (`as written`) in comment-free positions. I recounted by hand and got the same per-program numbers.
- **Python `term_repr` and `error_repr`** matched my reading in all 16 programs.
- **TypeScript `error_repr`** matched my reading in all 16 programs.

## 4. Every failed hidden test

"Strict checker" means running `mypy --strict` or `tsc --strict --noEmit` on a copy of the final sources (exploratory, in `S/expE-strict` and `S/expE-fail`).

### Phase 1 (80 tests)

| program | test | cause (read in the code) | would the strictest checker have reported it? |
|---|---|---|---|
| Python T06 | `cmp-03-ground` | `stratify()` gives a stratum only to predicates in facts or in a dependency edge. A rule with no body atom (`t1 :- a = a.`) creates no edge, so `strata["t1"]` raises `KeyError` in `engine.evaluate`. | No. `mypy --strict` passes the program with no message: a `dict[str, int]` lookup is not a type error. |
| Python T06 | `uns-10-safe-corners` | same cause (`s :- a != b.`) | No (as above) |

### Phase 2 (172 tests)

| program (writer) | test(s) | cause | strictest checker |
|---|---|---|---|
| Python P06 (T06) | `ord-04-ground-constants`, `ord-18-numeric-strings`, `str-20-string-led-comparison`, `reg-cmp-03-ground` | inherited from phase 1: the same `KeyError` for a rule head whose body has no atom; all four end in an uncaught `KeyError` | No: `mypy --strict` reports nothing |
| Python P05 (N06) | `str-18-stratified`, `cnt-30-big-closure` | latent phase 1 bug. In the join, a variable already bound earlier in the same atom is only checked for type, not equality, so `r(X, X)` matches `r(1, 2)`. This makes `cyc(X) :- r(X, X)` too large. *Exploratory:* the unextended N06 program also answers `X = 1` to `r(1, 2). r(3, 3). c(X) :- r(X, X).`; no phase 1 hidden test had this pattern. | No: `mypy --strict` gives 77 messages, all about missing annotations, untyped calls and two inference artefacts at line 304; none at the join |
| Python P09 (N05), P11 (N08), P12 (T03), P13 (T05), P14 (N03) | `str-19-tab-and-high-bytes` | input decoded as Latin-1 (or string contents kept as `bytes` and decoded with `"latin-1"` for printing), output written with `sys.stdout.write`, which encodes UTF-8: `"é"` (C3 A9) is printed as C3 83 C2 A9 | No. P12 and P13 pass `mypy --strict`. For P09, P11 and P14 the messages are missing annotations and tuple-inference artefacts, none at the input or output |
| TypeScript P02 (T04), P04 (T07), P06 (N04), P09 (T03), P11 (N08), P12 (N05) | `str-19-tab-and-high-bytes` | input read with `readFileSync(0).toString("latin1")` or byte by byte with `String.fromCharCode`; output written with `process.stdout.write` of a JavaScript string, which encodes UTF-8 | No: `tsc --strict` reports no error in any of the six |

The Python P05 test and P01's build-types result are exploratory.
- The other 21 extensions passed `str-19` because they encode the answers as Latin-1 before writing: Python `sys.stdout.buffer.write(....encode("latin-1"))`, Node `Buffer.from(..., "latin1")` or `toString("latin1")` round trips. TypeScript P13 said so in its reply.
- Python P01 (from T08) passes all 172 tests, but its final code no longer passes its own `build-types.sh`. `mypy --strict` reports 3 errors in `engine.py`; the extender never ran `--types`.

## 5. What the numbers do not show (my reading)

- **A tagged type for terms appeared without being asked for in TypeScript, and in Python only when asked.**
  - TypeScript arm N wrote a discriminated union in all 8 programs, much as OCaml arm N wrote a variant.
  - Python arm N wrote the idiom of untyped Python, tagged tuples, in all 8. The types-first instruction turned them into a dataclass union in all 8.
  - In Python the instruction did not reach the errors. The writers typed every function and still declared the category as `str`. In OCaml and TypeScript the instruction is what created an error type.
  - So what the instruction changes depends on what the language makes cheap. A TypeScript literal union costs one line, as a variant does in OCaml. A Python `Literal[...]` or `Enum` for four strings is not the idiom.
- **Extenders wrote to what they found, in every language.** This is D's observation repeated in 64 more extensions. It held at the level of the convention, not only the type: Python N extenders added a new Python type for strings because values were already told apart by their Python type. TypeScript N extenders added a prefix because constants were already strings.
- **The shortfalls of phase 2 are about bytes, not types.** The specification says the input is bytes and the output must be byte-identical.
  - OCaml strings are bytes, so OCaml had no way to get this wrong.
  - Python and TypeScript make text the default, and 11 of 32 extensions mixed a Latin-1 decode with a UTF-8 encode. No type checker would see it, because both sides are `str` or `string`.
  - The other 21 extenders got it right by encoding the output as Latin-1: `sys.stdout.buffer` in Python, a Latin-1 `Buffer` in Node.
  - This is the one place where the language visibly affected correctness, and it was not the place the hypotheses looked.
- **No checker would have caught any failure in this experiment.** The four causes are a missing dictionary key, a missing equality test, and an encoding mismatch (twice). None is a missing case in a dispatch over kinds. The OCaml failure in D was a missing case, and it would have been caught had warnings been on.
- **Types-first cost more in Python than elsewhere.** It cost 26 s more per writer, about 60%, mostly in check runs over stubs (median 4 `--types` runs, against D's Sonnet T median of 1) and in the `empty-body` error the method's own stubs provoke. The arm-N Python writers finished in one or two tool calls, faster than any OCaml writer.

## 6. Caveats

- **n and scope.** n = 8 per arm and 16 per language; one task, one model (Claude Sonnet 5.5), one wording. Every phase 1 result is at the ceiling. The phase 2 differences between languages are not significant (Fisher p = 0.11 and 0.22).
- **The kits differ between the languages**, beyond the language itself:
  - **TypeScript wrapper.** The TypeScript compiler is a wrapper that loads `@types/node` (deviation 1). TypeScript 7.0's defaults turn `strict` on, so "strict on" is the default here, not a choice. In OCaml, warnings are on by default and errors cannot be switched off.
  - **Python checking is optional.** Python's build involves no checking at all. The README calls mypy "optional", and `check.sh` cannot tell a type error from a run-time failure until a test runs. OCaml's and TypeScript's builds always type-check.
  - **README differences.** The READMEs differ in the toolchain section and the example `build.sh`. The Python and TypeScript READMEs state the fresh-copy rule in D's phase 2 wording from the start. D's phase 1 README did not, and one D program (Haiku T04) failed on it. No E program depended on files left by `build-types.sh`.
  - **Crash recording.** `check.sh` records crashes in E but not in D. No visible test crashed in phase 1. In phase 2 one check run did (Python P11, from N08), before its last run.
- **Start-up time.** The median start-up was 0.024 s for Python and 0.051 s for Node, against a 5-second limit. No hidden test timed out, and the slowest test of the Python checker took 0.15 s. The limit was not a factor.
- **Byte semantics.** The `str-19` test and the "byte-identical output" rule weigh against text-string languages. The specification states the byte semantics, and the checker and D's OCaml reference both follow it. But the test measures a property of the languages' I/O defaults as much as of the extension.
- **Heuristics.** The metrics are heuristics. `term_repr` (TypeScript) and `any` (TypeScript) were wrong as §3 says, and the hand reading is the measure used in §2.
- **Phase 2 is not blind to arm.** Arm-T programs have many files, interfaces and a `build-types.sh`; arm-N programs are one file. The directory names were neutral, and the prompts identical.
- **The sandbox was not enforced by the kit.** One extender wrote a file outside its directory, and the permission classifier, not the experiment's design, stopped it from running it.
- **Prompt adaptation.** The writers' prompt says "do not call the compiler or the program directly" also for Python, where there is no compiler. I kept D's wording, as the instructions required.

## Appendix A: all per-run values (output of `analysis/stats.py`)

`any` (TypeScript) counts identifiers named `any` (see §3). The Fisher test for phase 1 is exploratory.

### Phase 1, python writers

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| E1 hidden passed /80 | 80 80 80 80 80 78 80 80 | 80 80 80 80 80 80 80 80 | 80 [78–80] | 80 [80–80] | U=28, p=1.0000 (12870/12870) |
| normal-output tests /43 | 43 43 43 43 43 41 43 43 | 43 43 43 43 43 43 43 43 | 43 [41–43] | 43 [43–43] | |
| error tests /37 | 37 37 37 37 37 37 37 37 | 37 37 37 37 37 37 37 37 | 37 [37–37] | 37 [37–37] | |
| hidden tests ending in an uncaught exception | 0 0 0 0 0 2 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–2] | 0 [0–0] | |
| check.log runs | 5 5 8 6 5 6 3 4 | 2 1 1 1 1 1 1 1 | 5 [3–8] | 1 [1–2] | |
| check.log runs_types | 4 4 5 4 4 4 2 3 | 0 0 0 0 0 0 0 0 | 4 [2–5] | 0 [0–0] | |
| check.log runs_full | 1 1 3 2 1 2 1 1 | 2 1 1 1 1 1 1 1 | 1 [1–3] | 1 [1–2] | |
| check.log failed_builds | 2 2 3 2 2 2 0 1 | 0 0 0 0 0 0 0 0 | 2 [0–3] | 0 [0–0] | |
| check.log runs_with_failing_visible | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs_with_crash | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log first_all_pass_index | 5 5 4 4 5 4 3 4 | 1 1 1 1 1 1 1 1 | 4 [3–5] | 1 [1–1] | |
| check.log span_s | 38 42 42 58 34 39 38 38 | 4 0 0 0 0 0 0 0 | 38.5 [34–58] | 0 [0–4] | |
|   failed builds, syntax | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   failed builds, unbound | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   failed builds, type | 2 2 3 2 2 2 0 1 | 0 0 0 0 0 0 0 0 | 2 [0–3] | 0 [0–0] | |
|   failed builds, other | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| py_files | 7 7 6 6 7 7 7 7 | 1 1 1 1 1 1 1 1 | 7 [6–7] | 1 [1–1] | |
| loc | 528 508 443 484 466 451 507 520 | 375 343 369 361 432 380 353 403 | 495.5 [443–528] | 372 [343–432] | |
| type_decls | 21 22 18 21 18 19 22 20 | 2 2 1 2 2 2 3 2 | 20.5 [18–22] | 2 [1–3] | |
| classes | 15 14 12 12 13 13 15 15 | 2 2 1 2 2 2 3 2 | 13.5 [12–15] | 2 [1–3] | |
| type_aliases | 6 8 6 9 5 6 7 5 | 0 0 0 0 0 0 0 0 | 6 [5–9] | 0 [0–0] | |
| enum_members | 13 6 0 0 0 6 13 6 | 0 0 0 0 0 0 0 0 | 6 [0–13] | 0 [0–0] | |
| class_fields | 15 15 14 13 16 16 15 16 | 0 0 0 0 0 0 0 0 | 15 [13–16] | 0 [0–0] | |
| match_statements | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| assert_never | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| isinstance | 32 34 28 32 28 28 39 27 | 1 0 1 1 1 1 1 1 | 30 [27–39] | 1 [0–1] | |
| raise | 10 9 6 10 9 9 6 12 | 9 7 6 8 8 8 8 6 | 9 [6–12] | 8 [6–9] | |
| try | 1 1 1 1 1 1 1 2 | 1 1 1 1 1 1 1 1 | 1 [1–2] | 1 [1–1] | |
| any | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| type_ignore | 0 0 0 1 0 0 1 0 | 0 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–0] | |
| cast | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| functions | 35 39 29 30 33 32 32 35 | 22 23 18 19 23 21 24 23 | 32.5 [29–39] | 22.5 [18–24] | |
| functions_fully_annotated | 35 39 29 30 33 32 32 35 | 0 0 0 0 0 0 0 0 | 32.5 [29–39] | 0 [0–0] | |
| mypy invoked by a build script (1=yes) | 1 1 1 1 1 1 1 1 | 0 0 0 0 0 0 0 0 | 1 [1–1] | 0 [0–0] | |
| mypy --strict (1=yes) | 1 1 1 1 1 1 1 1 | 0 0 0 0 0 0 0 0 | 1 [1–1] | 0 [0–0] | |
| E7 tokens | 62776 63747 62422 63269 61347 61314 62214 62838 | 57864 56147 57302 56893 58076 56652 56728 57295 | 62599 [61314–63747] | 57094 [56147–58076] | |
| E7 duration, ms | 70399 73564 68415 76039 60614 63226 65644 69980 | 49174 37472 43478 42216 50319 41335 38935 44224 | 69197.5 [60614–76039] | 42847 [37472–50319] | |
| tool uses | 5 6 7 8 5 6 3 5 | 3 2 2 2 2 2 2 2 | 5.5 [3–8] | 2 [2–3] | |

heuristic term_repr: T tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term); N tuple / tuple / tuple / tuple / tuple / tuple / tuple / tuple

heuristic error_repr: T strings / strings / strings / strings / strings / strings / strings / strings; N strings / strings / strings / strings / strings / strings / strings / strings

### Phase 2, python extenders (columns: original writer's run T01..T08, N01..N08)

codes: T P16 P07 P12 P02 P13 P06 P15 P01; N P04 P03 P14 P08 P09 P05 P10 P11

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| E2 hidden2 passed /172 | 172 172 171 172 171 168 172 172 | 172 172 171 172 171 170 172 171 | 172 [168–172] | 171.5 [170–172] | U=35, p=0.9021 (11610/12870) |
| new tests /92 | 92 92 91 92 91 89 92 92 | 92 92 91 92 91 90 92 91 | 92 [89–92] | 91.5 [90–92] | |
| regression tests /80 | 80 80 80 80 80 79 80 80 | 80 80 80 80 80 80 80 80 | 80 [79–80] | 80 [80–80] | |
| hidden tests ending in an uncaught exception | 0 0 0 0 0 4 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–4] | 0 [0–0] | |
| check.log runs | 2 2 1 1 1 1 1 1 | 1 1 1 2 1 1 2 2 | 1 [1–2] | 1 [1–2] | |
| check.log runs_types | 1 1 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–0] | |
| check.log failed_builds | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs_with_failing_visible | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 1 | 0 [0–0] | 0 [0–1] | |
| check.log runs_with_crash | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 1 | 0 [0–0] | 0 [0–1] | |
| lines_added | 103 103 104 69 71 76 110 87 | 77 70 82 67 77 57 73 71 | 95 [69–110] | 72 [57–82] | |
| lines_removed | 16 15 24 25 23 26 21 16 | 17 14 16 18 13 13 19 12 | 22 [15–26] | 15 [12–19] | |
| files_changed | 7 7 5 6 7 7 7 7 | 1 1 1 1 1 1 1 1 | 7 [5–7] | 1 [1–1] | |
| files_new | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| decls_added | 7 7 5 3 5 6 9 7 | 0 0 1 0 0 1 0 0 | 6.5 [3–9] | 0 [0–1] | |
| type definitions changed (1=yes) | 1 1 1 1 1 1 1 1 | 0 0 1 0 0 1 0 0 | 1 [1–1] | 0 [0–1] | |
| loc after | 607 586 517 526 510 497 588 586 | 431 397 432 409 494 419 407 460 | 556 [497–607] | 425 [397–494] | |
| type_decls after | 21 23 19 21 19 20 23 21 | 2 2 2 2 2 3 3 2 | 21 [19–23] | 2 [2–3] | |
| any after | 0 0 0 2 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–2] | 0 [0–0] | |
| type_ignore after | 0 0 0 2 0 0 1 1 | 0 0 0 0 0 0 0 0 | 0 [0–2] | 0 [0–0] | |
| cast after | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| tokens | 67409 65956 66493 70446 66033 66098 67236 64797 | 61065 63245 60787 63182 73075 60946 63270 63955 | 66295.5 [64797–70446] | 63213.5 [60787–73075] | |
| duration, ms | 32565 38587 30285 172464 32728 32279 32039 27382 | 28270 29897 24980 36545 76319 30319 26827 26672 | 32422 [27382–172464] | 29083.5 [24980–76319] | |
| tool uses | 5 7 3 10 6 4 4 5 | 4 5 4 7 22 5 4 4 | 5 [3–10] | 4.5 [4–22] | |

failed tests: P12(T03): str-19-tab-and-high-bytes; P13(T05): str-19-tab-and-high-bytes; P06(T06): ord-04-ground-constants;ord-18-numeric-strings;reg-cmp-03-ground;str-20-string-led-comparison; P14(N03): str-19-tab-and-high-bytes; P09(N05): str-19-tab-and-high-bytes; P05(N06): cnt-30-big-closure;str-18-stratified; P11(N08): str-19-tab-and-high-bytes

pooled: 1 of 16 below 80 in phase 1; 7 of 16 below 172 in phase 2
phase 1 tokens: total 956884, median 59695
phase 1 duration_ms: total 895034, median 55466.5
phase 2 tokens: total 1043993, median 65376.5
phase 2 duration_ms: total 678158, median 31179

### Phase 1, typescript writers

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| E1 hidden passed /80 | 80 80 80 80 80 80 80 80 | 80 80 80 80 80 80 80 80 | 80 [80–80] | 80 [80–80] | U=32, p=1.0000 (12870/12870) |
| normal-output tests /43 | 43 43 43 43 43 43 43 43 | 43 43 43 43 43 43 43 43 | 43 [43–43] | 43 [43–43] | |
| error tests /37 | 37 37 37 37 37 37 37 37 | 37 37 37 37 37 37 37 37 | 37 [37–37] | 37 [37–37] | |
| hidden tests ending in an uncaught exception | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs | 3 4 4 2 5 3 6 2 | 1 2 1 2 2 2 3 1 | 3.5 [2–6] | 2 [1–3] | |
| check.log runs_types | 2 3 2 1 2 1 3 1 | 0 0 0 0 0 0 0 0 | 2 [1–3] | 0 [0–0] | |
| check.log runs_full | 1 1 2 1 3 2 3 1 | 1 2 1 2 2 2 3 1 | 1.5 [1–3] | 2 [1–3] | |
| check.log failed_builds | 1 1 2 0 2 1 3 0 | 0 1 0 1 0 0 0 0 | 1 [0–3] | 0 [0–1] | |
| check.log runs_with_failing_visible | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs_with_crash | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log first_all_pass_index | 3 3 4 2 5 3 6 2 | 1 2 1 2 1 1 1 1 | 3 [2–6] | 1 [1–2] | |
| check.log span_s | 44 49 59 35 42 36 39 42 | 0 9 0 6 7 7 8 0 | 42 [35–59] | 6.5 [0–9] | |
|   failed builds, syntax | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   failed builds, unbound | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   failed builds, type | 0 0 1 0 2 1 2 0 | 0 1 0 1 0 0 0 0 | 0.5 [0–2] | 0 [0–1] | |
|   failed builds, other | 1 1 1 0 0 0 1 0 | 0 0 0 0 0 0 0 0 | 0.5 [0–1] | 0 [0–0] | |
| ts_files | 7 8 9 7 7 6 8 7 | 1 1 1 1 1 1 1 1 | 7 [6–9] | 1 [1–1] | |
| loc | 433 516 503 418 454 399 378 450 | 376 356 387 387 361 414 419 387 | 441.5 [378–516] | 387 [356–419] | |
| type_decls | 17 20 24 17 23 21 22 17 | 12 10 11 11 9 9 10 10 | 20.5 [17–24] | 10 [9–12] | |
| type_aliases | 9 9 12 8 18 17 17 7 | 5 8 9 9 7 7 8 8 | 10.5 [7–18] | 8 [5–9] | |
| interfaces | 7 9 10 8 3 3 4 8 | 5 0 0 0 0 0 0 0 | 7.5 [3–10] | 0 [0–5] | |
| enums | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| classes | 1 2 2 1 2 1 1 2 | 2 2 2 2 2 2 2 2 | 1.5 [1–2] | 2 [2–2] | |
| union_members | 16 19 36 22 21 17 16 19 | 12 9 11 11 12 10 12 13 | 19 [16–36] | 11.5 [9–13] | |
| switch | 1 1 1 1 1 1 1 1 | 0 0 0 0 1 0 0 0 | 1 [1–1] | 0 [0–1] | |
| never | 1 1 1 1 1 1 0 1 | 0 1 1 0 1 1 1 1 | 1 [0–1] | 1 [0–1] | |
| throw | 2 5 5 5 5 5 15 2 | 9 11 9 10 7 9 9 7 | 5 [2–15] | 9 [7–11] | |
| try | 1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–1] | 1 [1–1] | |
| any | 0 0 0 0 0 0 3 0 | 0 3 5 0 0 3 1 5 | 0 [0–3] | 2 [0–5] | |
| as_assertions | 4 3 4 3 2 2 2 3 | 3 1 3 5 2 2 1 3 | 3 [2–4] | 2.5 [1–5] | |
| non_null | 4 31 31 9 8 8 9 7 | 9 5 9 6 10 9 9 7 | 8.5 [4–31] | 9 [5–10] | |
| ts_ignore | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| ts_expect_error | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| Map | 11 11 10 8 9 10 12 10 | 9 14 10 10 12 13 12 9 | 10 [8–12] | 11 [9–14] | |
| Set | 3 3 7 4 5 4 3 3 | 4 3 5 4 3 4 7 5 | 3.5 [3–7] | 4 [3–7] | |
| strict effective (1=yes) | 1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–1] | 1 [1–1] | |
| E7 tokens | 62184 62673 65512 59599 63753 61709 62131 62296 | 58597 61506 59479 60771 59057 60695 60862 61042 | 62240 [59599–65512] | 60733 [58597–61506] | |
| E7 duration, ms | 70297 69335 88611 51150 73417 62058 63813 68510 | 48265 66806 54353 59828 50396 62393 62594 65814 | 68922.5 [51150–88611] | 61110.5 [48265–66806] | |
| tool uses | 6 5 7 3 6 6 5 4 | 2 6 2 4 5 5 5 2 | 5.5 [3–7] | 4.5 [2–6] | |

heuristic term_repr: T discriminated union (Term.k) / discriminated union (Term.k) / discriminated union (Term.kind) / discriminated union (Term.k) / discriminated union (Term.k) / discriminated union (Term.k) / discriminated union (Term.kind) / discriminated union (Term.k); N unknown / unknown / unknown / unknown / unknown / unknown / unknown / unknown

heuristic error_repr: T union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory); N strings / strings / strings / strings / strings / strings / strings / strings

### Phase 2, typescript extenders (columns: original writer's run T01..T08, N01..N08)

codes: T P14 P10 P09 P02 P16 P13 P04 P01; N P03 P15 P08 P06 P12 P07 P05 P11

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| E2 hidden2 passed /172 | 172 172 171 171 172 172 171 172 | 172 172 172 171 171 172 172 171 | 172 [171–172] | 172 [171–172] | U=32, p=1.0000 (12870/12870) |
| new tests /92 | 92 92 91 91 92 92 91 92 | 92 92 92 91 91 92 92 91 | 92 [91–92] | 92 [91–92] | |
| regression tests /80 | 80 80 80 80 80 80 80 80 | 80 80 80 80 80 80 80 80 | 80 [80–80] | 80 [80–80] | |
| hidden tests ending in an uncaught exception | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs | 2 1 2 1 3 3 1 2 | 1 3 2 1 1 3 2 1 | 2 [1–3] | 1.5 [1–3] | |
| check.log runs_types | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log failed_builds | 0 0 0 0 2 1 0 1 | 0 2 1 0 0 0 0 0 | 0 [0–2] | 0 [0–2] | |
| check.log runs_with_failing_visible | 0 0 1 0 0 0 0 0 | 0 0 0 0 0 1 0 0 | 0 [0–1] | 0 [0–1] | |
| check.log runs_with_crash | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| lines_added | 79 67 72 75 61 70 62 65 | 57 53 68 65 62 69 62 73 | 68.5 [61–79] | 63.5 [53–73] | |
| lines_removed | 21 19 27 21 19 24 29 18 | 19 19 24 20 12 23 19 26 | 21 [18–29] | 19.5 [12–26] | |
| files_changed | 6 7 9 6 7 6 7 7 | 1 1 1 1 1 1 1 1 | 7 [6–9] | 1 [1–1] | |
| files_new | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| decls_added | 7 7 12 8 8 7 7 8 | 4 4 3 3 3 4 2 5 | 7.5 [7–12] | 3.5 [2–5] | |
| type definitions changed (1=yes) | 1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–1] | 1 [1–1] | |
| loc after | 490 563 547 471 496 444 410 497 | 414 388 431 431 410 459 462 432 | 493 [410–563] | 431 [388–462] | |
| type_decls after | 17 20 24 17 23 21 22 17 | 13 10 11 12 9 9 10 10 | 20.5 [17–24] | 10 [9–13] | |
| any after | 0 0 0 0 0 0 4 0 | 0 3 6 0 0 4 1 6 | 0 [0–4] | 2 [0–6] | |
| as_assertions after | 8 3 4 5 2 2 2 3 | 3 2 3 5 2 2 1 3 | 3 [2–8] | 2.5 [1–5] | |
| non_null after | 4 32 32 11 8 8 9 7 | 9 5 9 6 14 9 9 7 | 8.5 [4–32] | 9 [5–14] | |
| tokens | 64320 65601 70036 65259 66364 63440 63631 68673 | 62750 67104 68134 62844 62682 71492 65080 65025 | 65430 [63440–70036] | 65052.5 [62682–71492] | |
| duration, ms | 32868 32074 43575 29339 40951 34551 27346 38040 | 27578 33515 35698 26179 26291 52560 33145 28481 | 33709.5 [27346–43575] | 30813 [26179–52560] | |
| tool uses | 7 6 7 5 9 6 4 8 | 4 5 5 4 4 10 7 5 | 6.5 [4–9] | 5 [4–10] | |

failed tests: P09(T03): str-19-tab-and-high-bytes; P02(T04): str-19-tab-and-high-bytes; P04(T07): str-19-tab-and-high-bytes; P06(N04): str-19-tab-and-high-bytes; P12(N05): str-19-tab-and-high-bytes; P11(N08): str-19-tab-and-high-bytes

pooled: 0 of 16 below 80 in phase 1; 6 of 16 below 172 in phase 2
phase 1 tokens: total 981866, median 61274
phase 1 duration_ms: total 1017640, median 63203.5
phase 2 tokens: total 1052435, median 65169.5
phase 2 duration_ms: total 542191, median 33006.5

### Across languages (Fisher's exact test, two-sided; OCaml = D's sixteen Sonnet runs: 2 of 16 below 80, 2 of 16 below 172)

- python phase 2: 7/16 against OCaml 2/16, p=0.1134
- python phase 1 (exploratory): 1/16 against OCaml 2/16, p=1.0000
- typescript phase 2: 6/16 against OCaml 2/16, p=0.2200
- typescript phase 1 (exploratory): 0/16 against OCaml 2/16, p=0.4839
