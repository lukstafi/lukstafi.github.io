# Experiment C: how often the book's checks rejected an agent's work

Measured on 28 Nov 2026 from local transcripts. The question: while AI agents rewrote *Curious OCaml*, how often did each kind of automatic check reject something, how fast did it answer, and how many edits did it take to get back to a passing run?

## Data

**Fourth edition (Claude Code).** There is one session: `~/.claude/projects/-Users-lukstafi-curious-ocaml-worktrees-book-update-worthiness-91ac3d/25dc05d1-….jsonl`, 11.7 MB. It has 32 subagent transcripts in `…/subagents/agent-*.jsonl`, 120 MB with the main file. The records are JSON lines. `assistant` records carry `tool_use` blocks and `user` records carry the matching `tool_result` blocks, each with a `timestamp`. Subagent records have `isSidechain: true` and live in their own files. A `SendMessage` continuation of a subagent is appended to that subagent's file. Large outputs are stored in `…/tool-results/*.txt`, and the extractor reads them in. `~/.claude/projects/-Users-lukstafi-curious-ocaml/` holds only memory files. No other `~/.claude/projects/*curious-ocaml*` directory exists, and no transcript in another project has a `curious-ocaml` working directory.

The whole fourth edition is in this one session: **2026-11-28 15:40:19 to 19:51:21 UTC** (16:40 to 20:51 local), about 4 h 11 min. The repository's commits fall on the same day. I found nothing from 27 Nov.

**Third edition (Codex).** There are two sessions whose working directory is a `curious-ocaml` checkout, both zstd-compressed under `~/.codex/sessions/2026/10/`:

- `01a10339…`, 3 Oct, 19:24 to 20:24 UTC, with a resumption that ends 4 Oct 08:17 UTC: the editorial review.
- `01a10608…`, 4 Oct, 08:29 to 10:57 UTC: the third-edition rewrite.

Neither has subagent sessions. I checked `parent_thread_id` and `forked_from_id` of every rollout from 3 to 5 Oct. Their format is tractable, with caveats given below, and they are analysed as a separate table.

## How to re-run

All scripts are standard-library Python, run with `python3 -I`. DATA is a directory outside the repository; I used `/private/tmp/claude-501/…/scratchpad/expC/`.

```
python3 -I extract_claude.py DATA            # -> DATA/calls.jsonl, prints the inventory
python3 -I analyze.py DATA                   # -> DATA/runs.json, prints tables 2-4
python3 -I validate_sample.py DATA 40 20261128   # -> DATA/validation_sample.txt, for reading by hand
python3 -I find_defects.py DATA/defects.txt  # keyword hits for the known defects
python3 -I extract_codex.py DATA/codex_out   # decompresses into DATA/codex_out/raw, -> calls.jsonl
python3 -I analyze.py DATA/codex_out "Codex (third edition)"
```

`rules.py` holds every rule described below.

## Rules

**Check runs.** A shell call counts as a check run when one of its commands, after heredoc bodies are removed and the line is split at `; && || | ( ) $(`, starts with one of these:

- `dune runtest` or `dune test`, `dune build … @…runtest`, or `ocaml-mdx test` (class *dune_runtest*);
- `dune build` (*dune_build*), or `dune exec` (*dune_exec*);
- `ocaml`, `ocamlfind`, `ocamlc` or `ocamlopt` with a file or other argument; `-version` and `-where` queries are excluded (*ocaml_direct*);
- a built executable `…/_build*/default/….exe` (*run_exe*);
- `scripts/check_book.py` (*check_book*), or `scripts/render_figures.py` (*render_figures*);
- `dune build @pdfs…`, `dune build @site…`, `pandoc`, or `*latex` (*pdf_site*).

Environment assignments and `timeout`, `time` and `opam exec --` prefixes are stripped first. Of the 461 calls, 138 contain more than one class. Each call gets one primary class, in the priority order runtest > build > exec > ocaml > exe > check_book > render_figures > pdf_site. Each call is counted once.

**Failure.** A run fails when its output shows the error of a check: a compiler `Error:` line, an MDX or `.expected` promotion diff, an uncaught exception or failed assertion, a dune or MDX configuration error, a book or figure check message, a LaTeX error, or a timeout. Lines prefixed by `grep -n` or `uniq -c` count. So do diff fragments whose header was cut off by `head` or `tail`.

The exit code alone is not enough. Most agents piped dune through `| tail` or `| head`, or ran further commands after it. Of the 93 failures, 85 show a zero exit code: the exit code reported is that of the last command.

When the exit code is nonzero but no check error appears in the output, the run counts as failed only if the check is the last command. Otherwise it counts as passing: grep, ls or awk set the code. Five runs are in that position. Some output is not a check error and is ignored: `ls: …: No such file`, and Python tracebacks from the agent's own edit scripts (`File "<stdin>"`). One command that the permission system refused never ran and is excluded.

**First cause.** Each failed run is classified by the earliest error in its output, ignoring shell noise:

- *compile:syntax*: `Error: Syntax error` and its relatives.
- *compile:unbound*: `Error: Unbound value|module|constructor|type…`.
- *compile:type-mismatch*: `This expression has type … but an expression was expected of type`, plus `The value … has type`, `This constructor has type` and `should not be a … literal`.
- *compile:other-type*: labels (`The label … was expected`), arity, GADT or existential escape, signature mismatch, `This match case could not be refuted`, and other type-checker errors.
- *compile:warning-as-error*: `Error (warning N …)`.
- *mdx-mismatch*: a `File "….md", line 1, characters 0-0:` diff whose new text is not a compiler error or an exception. It has three sub-classes:
  - *toplevel output differs*: the hunk is inside a `# phrase;;` transcript.
  - *included source file out of sync*: a plain code block that MDX rewrote from a `<!-- $MDX file=… -->` include, which means the chapter's copy and the project file differ.
  - *diff body not shown*: the agent's grep cut the +/- lines.

  When the new text of an MDX diff contains `Error:`, the run counts under compile ("via MDX"); when it contains `Exception:`, under runtime.
- *runtime:assert*: `Assert_failure` or `Assertion failed`.
- *runtime:exception*: other uncaught exceptions.
- *runtime:expected-diff*: a law test's output differs from its `.expected` file.
- *runtime:test-exit*: a dune test stanza exited nonzero without an exception.
- *build/env*: dune configuration errors (`Module X doesn't exist`, `enabled_if` field limits, `select` format), missing or hidden libraries (`Library … is hidden`, `No such package`, `Package … not found`), stale objects (`inconsistent assumptions`), missing files (`Cannot find file`), `Another Dune instance`, and `[mdx] Fatal error: invalid code block`.
- *book-structure*: messages of `check_book.py` and `render_figures.py --check` (`Regenerate diagrams:`, `not consecutive from 1`, and so on).
- *pdf/latex*: `! LaTeX Error`, `! Undefined control sequence`, and the like.
- *timeout/background*: the run was moved to the background.

**Latency** is the timestamp of the tool result minus the timestamp of the assistant record that issued the call. It covers the whole shell call: an edit script, the check, and the commands after it.

**Edits.** An edit is an `Edit` or `Write` tool call, or a shell call that writes files: `sed -i`, `perl -i`, `cat > f` or `cat <<EOF > f`, Python `open(…,'w')`, `.write(` or `.write_text(`, `tee`, `dune promote`, `cp …/README.md.corrected …` (accepting MDX's output by copying it), appending with `>>` to a source file, `git apply`/`checkout --`/`restore`, or `apply_patch` in Codex. Of the 664 edits in the fourth-edition data, 143 are tool edits and 521 are shell edits. In the Codex data there are 5 `apply_patch` calls and 82 shell edits. Many shell edits write scratch probe files rather than the book.

**Edits to green.** After a failed run, I count the edits by the same agent up to the next passing run of the same primary class, including that run if it also edits. Two variants are reported: the next pass with the same targets (chapter or project names, executables, aliases) and the next pass of the class on any target. Elapsed time runs from the failed result to the passing result.

Each agent's calls are taken in its own transcript order. Agents ran in parallel in one worktree, each with its own `--build-dir`. Edits by other agents are therefore not counted, although they can make a run fail or pass. One such case is in the data: an agent's full `dune runtest` stopped at `projects/autodiff/dune: Module Laws doesn't exist`, a file another agent was writing.

## 1. Inventory

| | main agent | subagents (sidechains) | total |
|---|---|---|---|
| transcript files | 1 | 32 | 33 |
| assistant messages (distinct API message ids) | 244 | 1,743 | 1,987 |
| tool calls | 253 | 2,054 | 2,307 |
| shell (Bash) calls | 120 | 1,365 | 1,485 |
| Edit / Write calls | 9 | 134 | 143 |
| check runs (rule above) | 31 | 430 | 461 |

The main agent made 32 `Agent` calls and 26 `SendMessage` continuations. The subagents were chapter merges, consistency passes, diagram passes, and builds of the project modules (unifier, Datalog, red-black maps, GUI). They used two models; the metadata names `opus` and an unnamed default. No context compaction is recorded in any Claude transcript. One check run, a slow particle-filter probe, hit the 120 s Bash timeout and was moved to the background.

Codex: session `01a10339` has 127 exec scripts with 128 shell commands, 40 polls of running commands and 4 patches. Session `01a10608` has 174 scripts with 179 commands, 73 polls and 1 patch. Codex compacted its context once in the first session and twice in the second. Of the 77 Codex check runs, 77 have an exit code or output, but 9 come from scripts whose results I could not align one-to-one with their commands (see caveats).

## 2. Check runs, failures, latency

**Fourth edition (Claude Code).** Latency is in seconds.

| class | runs (main / sub) | failed (main / sub) | fail % | median | p90 | max |
|---|---|---|---|---|---|---|
| dune_runtest (MDX + law tests) | 286 (19 / 267) | 66 (3 / 63) | 23 | 1.5 | 4.1 | 59 |
| dune_build | 22 (0 / 22) | 3 (0 / 3) | 14 | 0.6 | 4.3 | 40 |
| ocaml_direct (toplevel scripts, compiles) | 59 (0 / 59) | 17 (0 / 17) | 29 | 0.3 | 1.4 | 120* |
| run_exe | 5 (0 / 5) | 1 (0 / 1) | 20 | 0.9 | 10 | 16 |
| check_book | 15 (3 / 12) | 3 (1 / 2) | 20 | 0.4 | 2.4 | 5.6 |
| render_figures | 49 (3 / 46) | 1 (1 / 0) | 2 | 0.9 | 4.2 | 12 |
| pdf_site (PDF/HTML builds, pandoc) | 25 (6 / 19) | 2 (0 / 2) | 8 | 0.7 | 28 | 52 |
| **all** | **461 (31 / 430)** | **93 (5 / 88)** | **20** | 0.9 | | |

\* The 120 s run is the timeout.

Failed runs answered faster than passing ones. For dune_runtest the median was 1.1 s for failures and 1.6 s for passes; the p90 was 3.6 s and 4.1 s. Only 10 of the 461 runs took longer than 10 s, and 7 took longer than 30 s: full-book runs, PDF builds and the timeout.

These latencies are short because dune caches: each agent re-ran one chapter in its own build directory. The 26 whole-book `dune runtest` calls took 0.2 s to 59 s, with a median of about 2 s. About 830 code blocks type-check, which the main agent reported as "four seconds". The PDF build took about 41 s.

70 of the 461 runs (28 of the failures) were experiments in a scratch directory: probe programs and MDX behaviour tests, not the book.

**Third edition (Codex).** A separate table; latency in seconds.

| class | runs | failed | fail % | median | p90 | max |
|---|---|---|---|---|---|---|
| dune_runtest (incl. `ocaml-mdx test`) | 60 | 16 | 27 | 0.8 | 40 | 287 |
| dune_build | 1 | 0 | 0 | 16 | | |
| dune_exec | 1 | 0 | 0 | 0.5 | | |
| ocaml_direct | 3 | 0 | 0 | 2.2 | 3.3 | 3.5 |
| render_figures | 3 | 1 | 33 | 0.2 | | |
| pdf_site | 9 | 0 | 0 | 27 | 112 | 194 |
| **all** | **77** | **17** | **22** | | | |

Codex ran checks much less often: 77 against 461. It more often ran the whole book (`dune runtest`, then `dune build` of README and the site), so its passing runs have a long tail: p90 of 62 s. Its latency for a long command runs until the poll that returned the exit code.

## 3. What rejected

**Fourth edition: failed runs by first cause.**

| first cause | runs | % | main | sub | via MDX |
|---|---|---|---|---|---|
| MDX mismatch | 33 | 35 | 1 | 32 | |
|   (toplevel output differs) | 15 | | | | |
|   (included source file out of sync) | 14 | | | | |
|   (diff body not shown) | 4 | | | | |
| compile-time, all | 21 | 23 | 0 | 21 | 4 |
|   type mismatch | 11 | 12 | | | 0 |
|   other type-checker (GADT case not refutable 2, type escaping its scope 1, labels 1, duplicate type name 1) | 5 | 5 | | | 2 |
|   unbound value/module | 3 | 3 | | | 2 |
|   warning as error (w32 unused value) | 1 | 1 | | | |
|   syntax | 1 | 1 | | | |
| run-time, all | 17 | 18 | 0 | 17 | 4 |
|   failed assertion | 10 | 11 | | | 4 |
|   law-test output differs from `.expected` | 4 | 4 | | | |
|   other uncaught exception | 2 | 2 | | | |
|   test exited nonzero | 1 | 1 | | | |
| build system / environment | 14 | 15 | 1 | 13 | |
| book structure / figure checks | 5 | 5 | 3 | 2 | |
| PDF / LaTeX | 2 | 2 | 0 | 2 | |
| timeout | 1 | 1 | 0 | 1 | |
| **total** | **93** | 100 | 5 | 88 | 8 |

The 14 build/env failures break down as dune configuration errors 6 (optional libraries, `enabled_if` needing dune 3.15, modules declared before they existed), missing, hidden or stale libraries 4, missing files or packages 3, and other dune errors 1. Most of them came from one agent that made the GUI libraries optional in dune.

**By command class.** In dune_runtest, MDX 33, runtime 15 (assert 9, `.expected` 4, test-exit 1, exception 1), build/env 9, compile 8 (4 type mismatch, 2 unbound, 2 other) and book-structure 1. In ocaml_direct, compile 11 (7 type mismatch, 2 other, 1 unbound, 1 syntax), build/env 3, runtime 2 and timeout 1. In dune_build, compile 2 (one w32, one labels) and build/env 1. check_book and render_figures failed only on book-structure. pdf_site failed on LaTeX twice.

**All error occurrences in the failed runs.** A run can print many errors. The counts are MDX diffs 35, build/env 34, type mismatch 21, failed assertions 20, LaTeX 13, other type errors 7, book-structure 6, `.expected` diffs 4, unbound 3, other exceptions 3, test-exit 2, syntax 1, warning 1, timeout 1, unclassified 1, plus 7 shell-noise lines and 2 edit-script tracebacks that are not check errors.

**Third edition (Codex): failed runs by first cause.** There were 17:

- compile-time 7: unbound 3, two of them via MDX; other type-checker 2 (an exception/variant constructor clash, and a GADT escape via MDX); syntax 1; type mismatch 1.
- build/env 7: an invalid MDX code-block label 3, `No such package: bogue/lwd` from `#require` 2, a dune 3.15 feature 1, `Another Dune instance is currently running` 1.
- runtime 1: a deliberate `assert false` probe of MDX.
- script crash 1 (`render_figures.py`).
- unclassified 1: exit 1 with empty output.

## 4. Edits to green

**Fourth edition, next passing run with the same class and targets.**

| first cause | failed runs | reached green | edits median | p90 | max | elapsed median | p90 |
|---|---|---|---|---|---|---|---|
| MDX mismatch | 33 | 31 | 1 | 3 | 6 | 13 s | 43 s |
| compile | 21 | 13 | 1 | 4 | 4 | 11 s | 60 s |
| runtime | 17 | 15 | 2 | 5 | 8 | 24 s | 43 s |
| build/env | 14 | 9 | 3 | 12 | 25 | 69 s | 21 min |
| book-structure | 5 | 3 | 2 | 6 | 7 | 4 min | 18 min |
| pdf/latex | 2 | 1 | 0 | | | 12 s | |
| **all** | **93** | **72** | **2** | **4** | 25 | **20 s** | **2 min** |

The distribution of edits per failed run that reached green: 0 edits 1, 1 edit 33, 2 edits 17, 3 edits 10, 4 edits 4, 5 edits 1, 6 or more 6.

A streak of consecutive failures on the same class counts as one episode. There were 64 episodes; 45 reached green with a median of 1 edit (p90 5) and a median of 18 s (p90 about 4 min).

Without the same-target condition, 85 of 93 failed runs reach a later pass: median 1 edit, p90 5, median 20 s. The 21 failed runs that never reach a pass on the same targets are mostly scratch probes the agent dropped, toplevel experiments that print type errors meant for the prose, and build/env trials in throwaway dune projects.

The first version of the edit rule showed 10 "zero-edit" recoveries. Reading them showed 8 to be edits the rule missed: copying MDX's `README.md.corrected` over the chapter, once through a shell variable, and appending `;;` with `>>`. The rule now counts those. The 1 that remains is a LaTeX failure fixed by changing pandoc's command-line options.

**Third edition (Codex), same targets.** 7 of 17 reached green, each after 1 edit; median 20 s, p90 about 4 min. On any target, all 17 reached green: median 1 edit, p90 3, median 67 s.

The edit counts are low partly because Codex usually wrote a file and ran the check in the same shell call. That counts as one edit inside the green run.

## 5. Validation

**Sample.** I drew 40 failed runs with `random.seed(20261128)` and read each output excerpt.

**First pass.** All 40 had the right top-level class (compile, MDX, runtime, build/env, book-structure). Four were wrong in the sub-class:

- Two MDX diffs of code reflowed inside `$MDX file=` includes were called "layout only" or "output differs" instead of "included source out of sync". The marker comment lay more than 12 lines above the hunk.
- One further MDX case, S17, was ambiguous between the same two sub-classes.
- A label error (`The label ?observe was expected to not be optional`) was called a type mismatch.

That was a systematic error, so I changed the rule. MDX rewrites a plain code block only when it is included from a file, so any MDX hunk without a toplevel prompt or `;;` near it now counts as an include out of sync. Label errors are tested first. After the change the sample scores 40/40. Because the fix was tuned on this sample, I also read a **fresh holdout of 15** other failed runs (seed 7): 15/15 correct.

**Earlier rule fixes.** Reading all failed runs during development, before the sample was drawn, made me change four things:

- Nonzero exit codes from a trailing `ls`, `grep` or `awk` (5 runs) no longer count as check failures.
- The agent's own Python edit-script crashes, and the one permission refusal, are excluded.
- OCaml 5's `Assertion failed` message counts as an assertion.
- Diff fragments with a cut header, and `grep -n`/`uniq -c`-prefixed errors, are recognised.

I also scanned all passing runs for "error", "exception", "failed" and diff lines. That found the cut-header cases above (11 runs now counted as failures). The remaining hits were book prose, grep output of sources, and probe programs that print what they found, such as `LEAVES FAILS …` or `check fails at depth 4 …`.

**Deliberate failures.** Some failures were runs the agent expected to fail:

- S23: the agent changed an expected output to `… + 99` to check that MDX catches it.
- S33: it planted a type error and failing assertions to check that the optional GUI tests are wired in.
- S27: an MDX behaviour probe in a scratch file.
- In the holdout, T1 and T8: toplevel scripts that print the type errors quoted in the prose.

Two more runs (S20, S39) failed because the agent had replaced assertions with prints to look at values. About 3 to 5 of 40, or 8 to 12 %, of the failures are therefore not "the check caught a mistake". The script cannot tell them apart.

## 6. The known defects

For each defect: who found it, when (UTC), which run revealed it, and what kind of check.

**1. Pipe pretty-printer off by one at a line end.** It was in the second edition and `projects/pipes`. The chapter 7 merge agent found it at **28 Nov 15:54:59** with a scratch OCaml program. The program compared the pipe-based printers with the reference `pretty` on 300,000 seeded random documents and printed:

```
delta=0 total=300000 bad1=3527 … w=1 doc=(L . G[L]) direct="\n " pipe="\n\n"
```

An exhaustive run over 243 small documents a few seconds earlier had found no disagreement. The bug was in `format`/`breaks`, which set the line end to `p+w` instead of `p+1+w`. After the fix, MDX reported the changed transcript (`GBeg 8` became `GBeg 9`) at 16:03:44. That was a consequence of the fix, not the discovery. **Caught by running a program:** a random differential test against a reference implementation. My failure rule counts that run as passing, because the probe exited normally.

**2. Red-black deletion's `bubble` (original lecture).** The agent that built `projects/maps` read the lecture notes (18:03). At 18:07:02 it wrote `laws.ml`, which already asserted that the lecture's code fails on two predicted counterexamples. The first run, `dune runtest projects/maps` at **18:07:12**, failed:

```
Fatal error: exception File "projects/maps/laws.ml", line 257, characters 2-8: Assertion failed
```

So one of the two predictions (insert 1..6, remove 6) was wrong. At 18:08:09 a loop over all insertion orders in the law test printed `LEAVES FAILS 1,2,3 remove 3 | 1,3,2 remove 3 | …`, which characterised the real failures. The final test covers every insertion order of six keys (720) with deletions and passes for the fixed version. **Suspected while reading** (there is no run before the counterexamples were written down), **confirmed and characterised by executed assertions and exhaustive tests.**

Later (18:25:24) the chapter 4 consistency agent planted the bug again to check that the tests catch it: `check fails at depth 4: add 1; add 2; add 3; remove 1 -> (EE B2 B3)`.

**3. Honey Islands solver missing solutions.** This was found in the third edition (Codex session `01a10339`, 3 Oct). The review document, written at 19:53:49, already said a solution removing an island's seed "may be missed". That came from reading. At **20:00:03** the agent ran a hand-built counterexample through `ocaml-mdx test` (radius-2 board with honey only at (-4,0), (2,0) and (4,0)), and it printed:

```
Confirmed: check_correct accepts removal of isolated first cell; find_to_eat returns no solutions.
```

The exhaustive oracle (`Honey.reference`, which checks every subset on small boards) was written in the next session, after the defect was known; I did not trace its first run. **Caught by reading, confirmed by running a targeted program.** The transcript does not show it being found by an exhaustive oracle.

**4. Particle filter counting an observation twice.** Also third edition, session `01a10339`. At **19:28:32 (3 Oct)** the agent appended a probe to an extracted copy of chapter 9. The model was `flip 0.5`, then an `observe` of 0.8 or 0.2, then an irrelevant `flip`, and the exact posterior, worked out by hand, is 0.8. The probe printed:

```
REPLAY COUNTEREXAMPLE expected 0.8, got 0.9417
TYPED REPLAY COUNTEREXAMPLE expected 0.8, got 0.9409
```

After the fix (19:36), a re-run gave `CHECK PF 0 = 0.8024` (19:42). **Caught by running a program against an exact value.** The probe was written for a suspected defect, so the suspicion came from reading. In the fourth edition the chapter 9 agent rebuilt the second edition's filter with "observations counted once" asserted against exact enumeration. No failing run precedes that; it applied the known fix.

**5. Resampling could select a zero-weight particle.** The fourth edition's chapter 9 agent reports it in the third edition's `resample_indices` ("when r = 0.0 or on rounding"). No failing check precedes the fix. The first trace is the rewritten `sample_index` (16:02:59), with a comment "never return an index of weight zero" and an assertion added afterwards. **By reading, as far as the transcript shows.**

**6a. Substitution applied twice in merged evaluators.** The chapter 11 merge agent ran a targeted toplevel probe at **15:54:11**: `fun x -> y` under `y := x`. It printed:

```
val r : lexpr_t = LExpr_t (Lambda (Abs ("_1", LExpr_t (Lambda (VarL "_1")))))
```

The correct answer is `fun _1 -> x`. At 15:59:03 it compared against a reference module `Ref`. **Caught by running a program**, judged by the agent reading the output; no assertion fired.

**6b. Free-variable function with no variable case.** No failing run was found. The agent read `freevars_expr` (`| Num _ -> [] | Add … | _ -> []`) at 15:50:17, and the fix appears in an edit at 16:04:47 together with new assertions. **By reading, as far as shown.**

**7. Bogue GUI drawing: commands queued from inside a queued command, and the display's pixel scale ignored.** This was the "Compile GUI code for real" agent, 16:53 to 17:21. It read Bogue's interface (16:57: the area size is "logical"; use `drawing_size` for physical pixels). Then it ran probe programs against the real library:

- 17:00:27, at scale 2: `output size 400x200 drawing_size=400x200` for a 200×100 area.
- **17:11:52**: `outer command ran 6 times, inner commands ran 20 times`, which shows the queue growing.
- 17:12:49, pixel checks of the honeycomb at this display's scale 1.75: `bad 231 of 342`.

The law test `bogue_laws` with pixel assertions at scales 1 and 2 then failed during development (17:13:12, `Assertion failed`, line 130) before passing. **Caught by compiling and running against the real library**, with probes and pixel assertions. No type error was involved in these two defects.

**8. The claim that `Y f` reduces to `f (Y f)`.** The chapter 4 merge agent traced normal-order reduction of `Y F` and `Θ F` with its interpreter at **15:55:48**. The trace shows `Y F → (λa. F (a a)) (λa. F (a a)) → F ((λa. F (a a)) (λa. F (a a)))`: F applied to something that is not `Y F`. Meanwhile `Θ F` reaches `F (Θ F)`. The text was corrected to say Curry's Y is only beta-equal; later the agent added executed assertions of the exact terms after 1 to 3 call-by-value steps. **Caught by running a program** (a reduction trace) and reading its output; the claim itself was suspected while reading.

**Summary.** None of the eight was caught by the type checker:

| caught by | defects |
|---|---|
| running a program the agent wrote | 1, 4, 6a, 7, 8 |
| executed assertions and exhaustive tests, after a suspicion from reading | 2 |
| reading, confirmed by a targeted run | 3 |
| reading, with no failing run visible | 5, 6b |

The book's routine checks (MDX transcripts, law tests) did not reveal any of them first. MDX and the law tests appear only after the fact, as the place where the fix was pinned down.

## Caveats

- **Errors fixed before any run are invisible.** The type checker's share of the "work" is understated: an agent that reads a compiler message in its head, or writes correct code the first time, leaves no failing run. Conversely, a reading agent that finds a bug also leaves no failing run (defects 5 and 6b).
- **Deliberate and exploratory failures** (about 10 % in the sample) are counted as failures. So are 70 runs in scratch directories (28 failures), which are experiments rather than the book.
- **One shell call can run several checks.** The run gets one primary class, and its first cause may come from a different check in the same call (for example `render_figures --check` inside a call whose primary class is dune_runtest).
- **The exit code is masked** in 85 of 93 failures. The failure rule rests on output text, and agents often filtered that output (`| grep`, `| head`). A failure whose output was filtered away entirely would be counted as a pass. I found none in the keyword scan, but it cannot be ruled out.
- **Latency** includes whatever else the shell call did and is dominated by dune's cache. It is not the cost of a cold build. The one background run is counted at its 120 s timeout. For Codex, latency runs from the script call to the result that carried the exit code, and parallel commands in one script share the timestamps.
- **Parallel agents** shared the worktree. An agent's run can fail or pass because of another agent's edits, and those edits are not in its own edit count. The main agent ran few checks (31); its merges and integration builds were green partly through the subagents' work.
- **Edit counts** include shell writes to scratch probe files. They count tool calls, not lines or files changed. `dune promote` counts as an edit.
- **Checks run outside the transcripts** are not seen: CI on the pull request, and anything the author ran by hand in a terminal.
- **Context compaction:** none in the Claude session. Codex compacted 3 times; that affects only its reasoning, not the tool records used here.
- **Codex extraction** is approximate. In the review session, 50 single-command scripts returned plain text with no exit code, and 14 scripts returned a different number of results than they had commands, so their outputs could not be paired one-to-one. 9 of the 77 Codex check runs are affected, and their pass or fail status rests on output text alone. One probe output (defect 4) was attached to the wrong command by the extractor; I read it from the raw record.
- **Model and session identity:** the 4th-edition subagents used two models, and this analysis does not separate them.
