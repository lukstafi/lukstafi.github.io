# Experiment E: the same experiment in Python and in TypeScript

Written on 28 November 2026, after Experiment D's results were known and before anything in this experiment was run. It exists because the author, having seen D, asked: "Could we re-run a branch of the experiment in a language without neat variant types / pattern matching? E.g. Python or even TypeScript." So it is a new experiment designed with D's outcome in view, not a branch of D's pre-registration, whose amendments were closed. Its own hypotheses are stated here before any run.

## Question

Experiment D found, in OCaml: correctness at the ceiling in both arms; every writer, unprompted, representing terms as a variant type and none representing the error categories as one; extenders writing to the representation they found; and three types-first writers switching off compiler warnings. E asks what happens to each of these in a language where a variant type with checked exhaustive matching is not the path of least resistance.

- **Python** (3.15, standard library only): classes, dataclasses, enums, a `match` statement, optional type annotations that the interpreter ignores. A type checker (mypy) is provided and its use is optional in arm N.
- **TypeScript** (compiled with `tsc`, run with Node): discriminated unions and narrowing, with exhaustiveness available by idiom and only if the writer sets it up; strictness is the writer's choice in `tsconfig.json`.

## Design

Identical to D wherever possible, so that D's Sonnet runs serve as the OCaml column.

- **Task, tests, extension.** The same `SPEC.md`, the same 6 visible and 80 hidden tests, the same `SPEC-EXT.md` and second hidden suite of 172 tests. The specification is about input and output only and does not mention a language. The kit's `README.md`, environment script, `check.sh` failure classification and the code metrics are adapted to each language; nothing else changes.
- **Writers and extenders.** Claude Sonnet 5.5 only (`model: sonnet`). D showed that Haiku was slower and no less correct, so it is not repeated. Per language: 8 writers in arm T, 8 in arm N; then each of the 16 programs extended once by a fresh Sonnet agent under a neutral directory name.
- **Prompts.** D's prompts with the language's name substituted, and with the method paragraph of arm T adapted as below. Arm N is word for word D's.
- **Pilot.** One writer per arm per language first. The pilot is there to find defects in the adapted kits. If a kit or prompt is changed after it, the pilot runs of that language are discarded and reported; otherwise they count as T01 and N01.
- **Isolation, exclusions.** As in D.

Arm T, `<METHOD>`, Python:

> Method, required for this run: work types first. (1) Before writing any implementation, decide what kinds of things the problem contains, and write them down as Python type definitions (for example classes, dataclasses, enums, type aliases), together with a typed interface for each module you plan: the signature of every function, fully annotated, with a one-line docstring saying what it promises and its body left as `...`. (2) Check the types and interfaces on their own with `./check.sh --types` (write a `build-types.sh` that runs the type checker on just them) until they pass. (3) Only then write the implementations against those interfaces. If an interface turns out to be wrong, change the interface first, recheck it with `./check.sh --types`, and note in a file `NOTES.md` what was wrong with it.

Arm T, `<METHOD>`, TypeScript:

> Method, required for this run: work types first. (1) Before writing any implementation, decide what kinds of things the problem contains, and write them down as TypeScript type definitions, together with a typed interface for each module you plan: the signature of every exported function, with a one-line comment saying what it promises, and no implementation. (2) Check the types and interfaces on their own with `./check.sh --types` (write a `build-types.sh` that runs the compiler on just them without producing output) until they pass. (3) Only then write the implementations against those interfaces. If an interface turns out to be wrong, change the interface first, recheck it with `./check.sh --types`, and note in a file `NOTES.md` what was wrong with it.

## Measures

As in D: hidden tests passed (80), second suite passed (172) with new-feature and regression tests separately, check-log summaries, tokens and time. The shape measures are restated per language:

- **How terms are represented**: a tagged family of types (Python: classes or dataclasses per kind, or an `Enum` tag with a checked type; TypeScript: a discriminated union), against untagged tuples, dictionaries, or strings with a prefix or case convention.
- **How the four error categories are represented**: a type (enum, union of literal types, class per category) against bare strings.
- **Whether dispatch over kinds is checked for exhaustiveness**: Python `match` with `assert_never` or a type checker run in strict mode; TypeScript `never` checks or `switch` with `strict` on. Reported as present or absent per program.
- **Escape hatches**: Python `Any`, `# type: ignore`, `cast`; TypeScript `any`, `as` assertions, `// @ts-ignore`, `// @ts-expect-error`, non-null `!`; whether `strict` is on in `tsconfig.json`; whether the type checker is run at all in arm N (from `check.log` and the build scripts).
- **In phase 2**: whether the extender added a member to an existing tagged type or added a string, as in D's first observation.

## Hypotheses, stated before the runs

- **E1. Correctness of writing.** Hidden tests passed in phase 1 are at or near the ceiling in both languages and both arms, as in OCaml. Expected with about 70% confidence. If Python falls short, the expected place is the sorting of mixed integers and identifiers and the error priority.
- **E2. Correctness of extending.** More extensions fall short of 172 in Python than in OCaml (where 2 of 16 did), and TypeScript falls between. Expected mechanism: adding a new kind of constant to a representation whose uses the checker does not enumerate. Confidence about 40%. The honest prior after D is that Sonnet extends a 400-line program correctly whatever its language.
- **E3. Default representation.** In arm N, Python writers represent terms as tuples or strings more often than as a tagged family of types; TypeScript writers mostly use a discriminated union. Errors are strings in arm N in both languages, as in OCaml. Confidence about 60% for the Python half, 75% for the rest.
- **E4. Effect of the instruction.** The types-first instruction changes the representation more in Python than it did in OCaml, because the default starts further away. Confidence about 60%.
- **E5. Writing to what is read.** As in D, extenders extend the representation they find: where a type for errors or terms exists they add a member; where strings are used they add a string. Confidence about 85%.
- **E6. Switching the check off.** In arm T, some writers weaken the checker to get past step 2 (`Any`, `# type: ignore`, `strict` off, `any`, `as`). In arm N most Python writers never run the type checker. Confidence about 70%.
- **E7. Cost.** No difference between arms within a language, as in D. Across languages no prediction.

## Analysis

Per language, the same tables as D's results. For E1 and E2 within a language, the eight values per arm and a two-sided exact Mann–Whitney test. Across languages, for the pooled sixteen runs per language (D's sixteen Sonnet runs for OCaml): the counts of runs below the ceiling in phase 1 and in phase 2, with Fisher's exact test for Python against OCaml and TypeScript against OCaml in phase 2, and the warning that the languages' kits differ in their README and tooling and that sixteen runs is few. Everything else is reported as observation.

## What this cannot show

That one language is better for agents than another. It is one task of about four hundred lines that the model already writes correctly in one pass; one model; one wording. A ceiling in all three languages would say that at this size the language does not matter to correctness, which is itself a claim made by practitioners that the dossier records (§5 C). A shortfall in one language would be a single observation needing replication on a larger task.
