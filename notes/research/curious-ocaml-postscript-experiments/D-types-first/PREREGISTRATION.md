# Experiment D: types first against no prescribed method

Written on 28 November 2026 before any writer was started. The kit (`kit/`, `private/`) was finished and tested on its reference implementation before this file was written; no writer's output had been seen.

## Question

Does telling an agent to think in types first change what it writes? The essay's question is whether "the way types structure thinking" applies to agents in the sense of a plan held while writing. This experiment tests one small version of it: the same program, written by the same model, with and without an instruction to write the types and interfaces before the implementation.

## Design

- **Task.** The Datalog interpreter specified in `kit/SPEC.md`. Every writer gets an identical copy of `kit/` and nothing else.
- **Writers.** Sixteen subagents of one model (Claude Sonnet 5.5, through the Agent tool with `model: sonnet`), each started fresh in its own directory. Eight in arm **T** and eight in arm **N**.
- **The two prompts** are identical except for one paragraph, given in full below.
- **Order.** One writer of each arm is run first as a pilot. If the pilot shows a defect in the kit or the prompts, the defect is fixed, the pilot runs are discarded and reported as discarded, and sixteen fresh writers are run. If nothing is changed, the two pilot runs count as T01 and N01. The other fourteen are started together.
- **Isolation.** Writers are told to stay in their directories. During the runs `private/` and the kit builder's scratch directory are made unreadable (`chmod 000`).
- **Exclusions.** A run is excluded only if the writer read files outside its directory, changed `check.sh`, or produced nothing (a crash of the agent). Excluded runs are reported with the reason. A run whose program fails to build is not excluded; it scores zero.

## The prompts

Common part:

> You are taking part in a programming experiment. Your working directory is `<DIR>`. It contains `README.md`, `SPEC.md`, `tests/`, `check.sh` and `ocaml-env.sh`. Read `README.md` and `SPEC.md`, then write, in OCaml, the program that `SPEC.md` specifies.
>
> Rules. Stay inside your directory: do not read, list, search or write anything outside it, and do not use the network. Every build and every test run must go through `./check.sh`, which keeps the log that the experiment measures; do not call the compiler or the program directly, and do not modify `check.sh` or `check.log`. There are hidden tests beyond the visible ones, so the specification, not the visible tests, defines what is correct. You are finished when you judge the program correct; then stop. Do not ask questions; where you are unsure, decide from `SPEC.md`.
>
> `<METHOD>`
>
> When you have finished, reply with one line: `DONE` and the number of source files you wrote.

Arm T, `<METHOD>`:

> Method, required for this run: work types first. (1) Before writing any implementation, decide what kinds of things the problem contains, and write them down as OCaml type definitions, together with an interface file (`.mli`) for each module you plan, with a one-line comment on each value saying what it promises. (2) Compile the types and interfaces on their own with `./check.sh --types` (write a `build-types.sh` that compiles just them) until they type-check. (3) Only then write the implementations against those interfaces. If an interface turns out to be wrong, change the interface first, recompile it with `./check.sh --types`, and note in a file `NOTES.md` what was wrong with it.

Arm N, `<METHOD>`:

> Method: none is prescribed. Work in whatever way you judge most effective.

## Measures

All computed by `private/grade.py`, `private/metrics.py` and `private/summarize.py`, or taken from the Agent tool's usage report. None is self-reported by a writer.

Primary:

1. **Hidden tests passed**, out of 80. Also reported separately for the 43 tests that expect normal output and the 37 that expect an error, as the kit's author advised.

Secondary:

2. **Check runs**: total, failed builds by class (syntax, unbound, type, other), runs with failing visible tests, the index of the first run in which all visible tests passed.
3. **Shape of the code**: number of type declarations and of declared constructors and fields; whether terms are a variant type or strings; whether errors are a variant or `result` type; counts of `failwith`, `raise`, `exception`, `try`, `assert false`, raising lookups; counts of `ref`, `mutable`, `for`, `while`.
4. **Cost**: tokens and wall-clock duration of each writer, from the Agent tool's report.
5. **Manipulation check**: in arm T, whether `.mli` files exist and whether a `--types` run precedes the first full build in `check.log`. In arm N, how many writers wrote interface files or type definitions first anyway.

## Hypotheses, stated before the runs

- **H1.** Arm T passes more hidden tests than arm N. The expected mechanism: the four error categories and the kinds of term and literal, once written down as variants, are harder to forget.
- **H2.** Arm T has fewer runs with failing visible tests after its first full build.
- **H3.** Arm T declares more types and constructors, represents terms and errors as variants more often, and uses fewer string exceptions.
- **H4.** Arm T costs more tokens and more time.

The author of this file expects H3 and H4 to hold, and gives H1 about even odds. With eight runs per arm only a large difference in H1 can be told from noise.

## Analysis

For each measure: the eight values per arm, their medians and ranges. For H1 and H2 a two-sided Mann–Whitney U test, reported with its exact p value and with the warning that n is 8. No other tests. Whatever comes out is reported, including no difference.

## What this cannot show

One task, one model, one prompt wording, sixteen runs. The T prompt changes the order of work and also asks for comments on what each value promises; an effect could come from either. A null result would not show that types do not structure an agent's work, only that this instruction made no measurable difference here, possibly because the model already works this way unprompted, which measure 5 is there to detect.

---

## Amendment 1, after the pilot and before any further run (28 November 2026)

**What the pilot showed.** T01 and N01, both Claude Sonnet 5.5, each finished in about one minute, with one full build, all six visible tests passing on that build, and **80 of 80 hidden tests**. The kit and the prompts worked as designed and are not changed, so by the rule above the two runs count as T01 and N01. But the primary measure is at its ceiling for this model on this task: H1 and H2 cannot be told apart from nothing with Sonnet writers. The task is too easy for the writer.

**What is added.** Nothing already planned is dropped. The remaining fourteen Sonnet runs go ahead; they still answer H3, H4 and the manipulation check.

- **Phase 1H: a weaker writer.** The same sixteen-run design with Claude Haiku 5.5 as the writer (`model: haiku`), same kit, same two prompts. This is where H1 and H2 are now tested. If Haiku is also at the ceiling, that is reported.
- **Phase 2: extension by another agent.** This tests a different claim, the one the essay's point 5 now makes first: an agent is a reader too, and types are part of what it reads. Each of the sixteen Sonnet programs from phase 1 is given, unchanged, to a fresh agent together with a specification of an extension (`SPEC-EXT.md`: quoted string constants, ordering comparisons, a new static error category, a counting query; changes that cut across lexer, checker, evaluator and printer). The extender's prompt is the same for all sixteen and prescribes no method. It is run twice per program, once with Haiku and once with Sonnet as the extender. The extended programs are graded on a second hidden suite covering the extension and regressions.

**Added hypotheses.**

- **H5.** Programs written types-first (arm T) are extended more correctly than programs from arm N: more of the second hidden suite passed. Expected mechanism: a new kind of term or error added to a variant type makes the compiler list the places that must change.
- **H6.** Extending arm-T programs produces fewer check runs with failing visible tests. No prediction is made about tokens or time.

The author of this file gives H5 somewhat less than even odds, because the Sonnet programs may all be clear enough to extend, and because the two arms' programs may not differ much in how they use types (H3 will say).

**Analysis added.** For H5 and H6, per extender model: the eight values per arm of the original writer, medians and ranges, and a two-sided Mann–Whitney U test with exact p, with the same warning about n. Also reported: whether each extender changed the type definitions before the code.

**Amendments are closed here.** No further arm or measure will be added after seeing results. Anything further is labelled exploratory in the results.
