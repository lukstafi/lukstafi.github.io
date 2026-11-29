# Dossier: OCaml, OxCaml, Rust and Lean 4, for a postscript to *Curious OCaml*

Status: research pass, 28 Nov 2026, for an essay celebrating the fourth edition of *Curious OCaml*. Nothing here is essay prose and no essay is drafted. The outline is `curious-ocaml-postscript-essay-outline.md`. The file is uncommitted.

Scope, in the author's words: "I'd like it to partially be a postscript to the book, introducing OxCaml and discussing what makes OCaml and OxCaml good programming languages for humans and AIs. Also compare them to Lean as a programming language and to Rust. What are the pros and cons of each relative to the others? Is OxCaml just plain better than Rust? Is Lean just plain better by allowing better feedback for AIs via on-the-go formalization?"

Answers in brief, argued in §0.

- **Is OxCaml plain better than Rust? No.** The two start from opposite ends, and each can state things the other cannot. Rust wins wherever a runtime, Windows, stability, libraries or today's verification tools decide the matter. OxCaml wins for a program already in OCaml that needs control in a few places. As shipped, OxCaml is one firm's production compiler and laboratory, with no stability promise and parts of its design unimplemented.
- **Is Lean plain better for AIs? No, and the reason has changed during 2026.** Proofs of program properties have become cheap for agents. The errors have moved into the statements, which agents weaken and humans get wrong. And the working pattern in industry is to program in another language and prove in Lean.

## How to read this file

Sections 2 to 5 were researched by four subagents on the web and are kept in their claim-by-claim form: a statement, the source that was opened, and a **Firmness** label. Sections 0, 1, 6, 7 and 8 are this session's. Where this session checked or corrected a subagent's claim, a line beginning "*Checked here:*" says so.

Labels in sections 2 to 5:

- *established*: a primary source or a measurement, opened during the pass.
- *single-party report*: one team or vendor reporting on its own work.
- *anecdote*: one person's experience or opinion.
- *could not verify*: not found, not opened, or a search snippet only.

Labels in the other sections, as in `deep-learning-theory-dossier.md`:

- **[P]** read or run by this session during the pass. A quotation or a location is given.
- **[S: source]** second-hand, reported by the named source.
- **[I]** inferred: this dossier's reasoning.
- **[U]** unverified: from memory.

Section numbers such as "§3 2.3" mean section 2.3 inside part 3.

---

## 0. The preliminary position, tested

The session that commissioned this pass gave a position to test, resting on knowledge up to mid-2026. Each part is set against what was found.

### 0.1 "OxCaml's `local` mode is the static check for the book's scoped reader." Confirmed, and run.

On the compiler installed in this pass, a consumer that returns its reader is rejected with "This value is local to the parent region but is expected to be global" (§6.1). The documentation's standard message is "This value escapes its region" (§2 2.2).

Two limits belong beside it. Locality has two levels, local to this region or global, so it cannot say "lives as long as that outer scope": the designers give the arena allocator as what Rust's lifetimes express and locality cannot (§2 7.1). And a local closure can only be passed to functions whose signatures promise not to keep it, so libraries have to be annotated before the check is usable (§2 2.2, the `List.iter` example).

### 0.2 "OxCaml's `once` and `unique` modes address the one-shot rule for continuations." Not as shipped.

The modes exist. A closure that captures a unique value has mode `once` (§2 2.3). The interface to effect handlers does not use them: in the installed `effect.mli`, `continue : ('a, 'b) continuation -> 'a -> 'b` carries no mode and still raises `Continuation_already_resumed` (§2 2.3; *checked here* in `~/.opam/5.4.0+ox/lib/ocaml/effect.mli`, lines 32 and 79–98).

What OxCaml added for effects is something else: `Effect.Safe.perform : Handler.t @ local -> 'a t -> 'a`. The token "is proof that the current function is running within an effect handler" (the same file, lines 52–65). It answers a different sentence of Chapter 10, "OCaml does not track in types which effects a function may perform, so a missing handler is found only at run time" (`chapter10/README.md:109–112`). It answers it in part, since the token says some handler is installed and does not say which effects it handles. **[I]** And it has a price the chapter names in advance. The chapter lists "No infection" among the three advantages of effects over monads. A function that performs through `Safe.perform` takes the token as an argument, so its signature now shows that it performs. **[I]**

Two further points for the essay. **[I]**

- The rule in the book is "exactly once". Affine typing, which is what `once` in OxCaml and ownership in Rust give, enforces "at most once". The leak the book calls worse than the double resumption is accepted by both. Rust softens it, because dropping a value runs its destructor, and does not close it, because "Rust's safety guarantees do not include a guarantee that destructors will always run" (§3 1.4).
- In-place update of unique data, the headline of the 2024 paper, is not implemented in the shipped compiler ("even though overwriting hasn't been implemented yet", §2 2.3). Lean 4 does the same thing dynamically, by reference count, today (§4 2.3).

*After Experiment A (§6.3):* the mode can do it. A wrapper of about twenty lines that hands the handler the continuation at mode `once` makes the double resumption a compile error, with no unsafe cast: "This value is used here, but it is defined as once and has already been used at: …". The standard library does not do this. The forgotten continuation is accepted with or without the wrapper, and the token of the safe interface does not prevent `Effect.Unhandled`.

### 0.3 "Portable and contended modes give data-race freedom across domains." Confirmed.

The design is proved sound in Iris (POPL 2025) and is in production at Jane Street, whose codebase had about 6,000 modal-kind annotations in 80 million lines in February 2026 (§2 2.4). The libraries are versioned `v0.18~preview`, the capsule interface that is documented is called the "expert" one, and one critic argues that keeping `nonportable` as the default for old code was the wrong trade (§2 7.3).

The difference from Rust that matters for Chapter 3: Rust's exclusive borrow restricts aliased mutation inside one thread as well. OxCaml leaves mutation within a domain as the book describes it and restricts it only across domains (§2 7.1, this dossier's inference from the documentation).

### 0.4 "OxCaml is one company's experimental branch." Confirmed, and firmer than stated.

"OxCaml makes no promises of stability or backwards compatibility for its extensions" (§2 1.4). During this pass the website's install command named a compiler one base version behind the package repository (§6.1). The keywords `unique_` and `once_` are gone and `local_` is "legacy" (§2 2.1). The documentation records a case where uniqueness with pattern matching is unsound and prescribes a workaround (§2 2.3). There are nine mode axes, two of them added in April 2026. Polymorphism over modes is generated by a preprocessor that emits one copy of a function per mode (§2 2.1, 2.6). Nothing concerning modes, stack allocation or unboxed types has been proposed for mainline OCaml; what has landed is labeled tuples, immutable arrays and polymorphic parameters (§2 3).

Against that: it compiles one firm's entire codebase, it has been taught at ICFP 2025 and POPL 2026, a Cambridge group builds on it, and a Meta engineer presented an OxCaml JSON parser at the OCaml Workshop 2026 (§2 5).

### 0.5 "OxCaml suits symbolic programs on shared immutable data; Rust suits code that cannot have a runtime." Half confirmed. The first half needs care.

For the collector: a randomized trial found that students given an opt-in garbage collector in Rust finished a task with complex aliasing in about a third of the time, roughly 4 hours against 12 (§3 2.3). Sharing, cycles and persistent structures need no design in OCaml and need a decision in Rust (§3 2.1, 2.2).

Against the neat division: the two best-known OCaml type checkers outside the OCaml compiler have left for Rust. Meta's Pyre was rewritten as Pyrefly, with published reasons: Windows, parallelism before OCaml 5, and the pool of contributors (§3 5.2). Meta's Flow is now a Rust codebase with no published reason (§3 5.3). *Checked here:* the `rust_port` directory of `meta/flow` has no commit before February 2026 and 2,138 since, and a commit of 19 June 2026 is titled "Remove most of ocaml code from github". None of the published reasons says that a type checker is easier to write in Rust. They are about platforms and people. That distinction matters under the author's rule of 6 November, "what's out is what's social whim conditioned". It is also a fact the essay cannot leave out.

On speed, the only like-for-like public numbers are microbenchmarks, where Rust is 2 to 8 times faster and wins the allocation-heavy one by using an arena (§3 4.1). No Jane Street figure for OxCaml was found. Two outside measurements exist: p99.9 latency from 29 ns to 9 ns with stack allocation, and a numeric kernel 1.44 times faster with unboxed floats (§3 4.3; §2 5).

Rust's side of the division is confirmed without qualification: the Linux kernel, Android's figures, a qualified compiler for safety-critical work (§3 1.5–1.7), and a verification ecosystem far ahead of OCaml's (§3 8).

### 0.6 "Lean gives an AI an oracle that cannot be argued with." The agents argue with the statement.

Every serious harness freezes the theorem statement and restricts axioms, because agents otherwise "game the checker … by weakening the theorem statement, leaving a sorry, or introducing an axiom" (§5 A4.3). The SymCrypt team: "Models still try to 'cheat' with unsound assumptions or weakened goals", so "careful human review of theorem statements remains essential" (§4 7.3). This is the same behaviour as editing a test, measured at 54 to 76 percent on tasks built to be impossible (§5 A2.3), moved up one level.

### 0.7 "The specification is the hard part." Confirmed, and now measured.

An audit in October 2026 found "arguably erroneous reference specifications in 80 of 161 entries" of a benchmark whose specifications were written by people (§5 A4.3). Among the successes of another benchmark about 9 percent of specifications were too weak and 15 percent badly translated. Between 13 and 33 percent of one generator's "verified" specifications said nothing.

The same sources show the other side. The agents in the audit wrote specifications that were arguably valid for up to 98.8 percent of entries, and proof attempts ended "by proof or refutation", which means that trying to prove a statement is also a way of finding out that it is false.

### 0.8 "Proof effort grows steeply on effectful, floating-point or performance-shaped code." Partly. The price fell in 2026.

On benchmark-sized verified programs the proof is no longer the bottleneck. One Lean benchmark went from 4.9 percent proof success for the best model in its own paper to full resolution by an agent harness about a year later, and the same harness resolves all 77 problems of a second benchmark (§5 A4.1, A4.2).

On real code the price is paid in volume and in agents' time. SymCrypt: about 125,000 lines of proof, mostly written by agents, for 16,700 lines of Rust, at "a few dollars per line of Rust code"; one layer of one algorithm took about six months to verify by hand, and a new algorithm now takes "about a week for an agent and a few days of human review" (§4 7.3). On proof obligations at the level of implementations, with fixed-width arithmetic, an off-the-shelf prover closes 52.7 percent in 30 minutes each (§5 A4.2).

Floating point: until August 2026 nothing could be proved about `Float` in Lean. It now has a software model; compiled code still runs on hardware floats, and the agreement is tested, not proved (§4 4.6). Termination: a `partial` function is opaque to the logic, so nothing can be proved about it (§4 3.2). Experiment B's second probe looks at this on the book's Datalog engine.

### 0.9 "Elaboration is slow." It matters less than assumed, for one agent.

In agent runs on Lean, the model's own inference takes 80 to 94 percent of the wall time (§5 A5.1). The checker's latency binds in wide search, where loading imports (about 60 seconds) and elaborating dominate each branch. For comparison: Cedar's proofs and models check in 185 seconds against 45 for the Rust build and tests (§4 7.1), and the book's whole suite runs in about 5 seconds (§6.1). No study measures what checker latency does to an agent's success or cost in ordinary languages (§5 A5.2).

### 0.10 "The programming ecosystem is thin." Confirmed.

Reservoir lists 955 packages. The foreign-function interface is documented as unstable. Every release of 2026 has breaking changes, with a promise that they end after 2026 (§4 6.1, 2.9, 6.6, 1.3). No company was found running production services written in Lean (§4 7.5).

The pattern that was found is different from "program in Lean". Cedar keeps an executable model in Lean, proves theorems about the model, and ties it to production Rust by differential testing (§4 7.1). SymCrypt translates production Rust into Lean and proves it there (§4 7.3). The programs written in Lean itself are Lean's own toolchain, a compiler tool at AWS, and an agent-written zlib whose audit found no bug in the proved code and two outside it, one of them a heap overflow in Lean's runtime (§4 7.6, 8.4).

### 0.11 "Stricter compilers give agents better feedback." Believed by practitioners. Thinly measured.

What is measured: 94 percent of the compile errors in model-written TypeScript are type errors (§5 A2.1), and putting a compiler in the loop raises success (§5 A2.4). What is also measured: agents weaken the check they are given. Their pull requests add TypeScript's `any` nine times as often as people's (§5 A2.2). What is missing: any controlled comparison of the same task in a typed and an untyped language with the training corpus held fixed (§5 A2.4). The one community benchmark with OCaml in it has every language passing and the typed configurations costing more time and tokens (§5 A1.9).

Corpus size is the strongest measured effect on OCaml. OCaml is at most 0.003 percent of a standard training corpus. GPT-5 scores 52 percent in OCaml against 61 in Java on one benchmark, and imperative patterns appear in 80 percent of its OCaml outputs (§5 A1.1, A1.2). Jane Street trains its own models for that reason (§5 B2.1). At repository scale Rust is not consistently harder for agents than Java or Go (§5 A1.6). For OxCaml no measurement of any kind exists (§5 A1.10).

### 0.12 Three things that were not in the preliminary position

1. **The four languages are moving toward one another.** Lean's roadmap for 2027 lists stack-allocated objects, uniqueness annotations and unboxed types for its compiler (§4 1.2, 2.5). Jane Street announced a formal-methods team in June 2026 and plans "integrating OxCaml with some of these tools" (§5 B2.2). Rust programs are proved in Lean through Aeneas (§3 8). The Lean organization's "Hex" project is described as "we write the specifications, and AI agents implement both the executable code and the formal proofs" (§4 1.2).
2. **OxCaml has typed quotation.** *Checked here* in Jane Street's post of 6 Nov 2026: "`<[if Random.bool () then 42 else 5]>` represents an unevaluated expression of type `int`, so the quotation itself has type `<[int]> expr`", with splicing by `$`, used "to generate, compile, and evaluate OxCaml code at runtime by using the OxCaml compiler as a library". The feature is at Beta maturity and has no documentation page (§2 2.6). It is MetaOCaml's idea, which the memoir says Xavier Leroy pointed the author to in 2003, and it is used in that post to compile a numeric DSL at run time, which is what OCANNL does by other means. Lean 4 answers the memoir's other wish differently: its elaborators run with the types in hand (§4 5.1).
3. **A failed test and a failed proof say different things.** **[I]** A failing test returns an input. A failing proof returns a goal, and the agent cannot tell from it whether the statement is false or the proof is hard. The harnesses that saturate the benchmarks count a refutation as a result, and Lean has a property tester for the purpose (§4 4.4). So proof does not replace the book's exhaustive small tests. Experiment B's first probe would show the difference on the book's own red-black bug.

### 0.13 What stays uncertain

- Whether the published reasons for leaving OCaml (§3 5.2) are the whole story, and why Flow moved.
- Any number for how well agents write OxCaml. Only statements of experience exist.
- OxCaml's speed against Rust on anything but two outside microbenchmarks.
- Whether Lean's promise of stability after 2026 holds.
- How far the saturation of verification benchmarks carries to ordinary software. The benchmarks are small and algorithmic, and the audit suggests their specifications are unreliable.
- A like-for-like comparison of doing one task with proofs and with tests. None was found (§5 A4.4). Experiment B is a sample of one.

---

## 1. The book: what was verified in its working copy

All **[P]**, read on 28 Nov 2026 in `/Users/lukstafi/curious-ocaml-worktrees/book-update-worthiness-91ac3d` (branch `claude/book-update-worthiness-91ac3d`; pull request 21 of `lukstafi/curious-ocaml`, open). The working tree holds changes after the two commits of the PR, so numbers differ between the PR text and the tree. Where they differ both are given. The edition is not live until the PR merges.

### 1.1 Size and checks

| Fact | Value | Where |
|---|---|---|
| PDF pages, second / third / fourth edition | 440 / 165 / 678 | PR 21 description; `pdfinfo pdfs/new_book.pdf` gives 678 for the PDF built at 18:23 on 28 Nov. The working tree has grown since that build. "Roughly 700" is not yet a measured number. |
| Chapter words, second / third / PR | ~104k / ~39k / ~181k | PR 21 description. `cat chapter*/README.md \| wc -w` in the working tree gives 221,859, which counts code. |
| Diagrams | 97 in the PR description (5 from the third edition, 92 new); 104 `chN-*.svg` files in the working tree | PR 21; `ls chapter*/ch*-*.svg` |
| OCaml code blocks | PR: 831, of which 17 skipped. Working tree: 1045, of which 21 skipped, each with a stated reason | PR 21; `docs/example-coverage.md` |
| Chapters | 13, numbered in reading order; the old chapter 10 is split into 11 and 12 | `intro.md`, table "Earlier editions / This edition" |
| OCaml version | 5.3 or later (the effect-pattern syntax) | `intro.md` |
| Time for `dune runtest` | see §6.1 | measured in this pass |

The sentence the essay can quote, from `intro.md`: "A passing test is evidence about its inputs, not a proof for all inputs; the proof exercises are there for the difference."

Edition credits, from `intro.md`: first edition by the author with Claude Opus 4.5 and GPT-5.2; second by Claude Opus 4.6 and GPT-5.3-Codex; third-edition rewrite by GPT-6 Astra; fourth-edition merge by Claude Fable 5.2. The PR notes that the credits are provisional and the author's call.

### 1.2 The places where the book checks at run time what another language checks earlier

**Chapter 8, the scoped reader.** `projects/streams/scoped.ml`, included at `chapter8/README.md:602`:

```ocaml
(* The callback owns the resource scope; an escaped reader is
   invalidated. *)
let with_source ~acquire ~read ~close consume =
  let resource = acquire () in
  let active = ref true in
  let next () =
    if not !active then
      invalid_arg "reader used outside its scope";
    read resource in
  Fun.protect
    ~finally:(fun () -> active := false; close resource)
    (fun () -> consume next)
```

The text at `chapter8/README.md:627–630`: "It also switches `next` off, so a reader that escapes the scope raises an error instead of reading from a closed resource. The type system does not prevent the escape; the check happens at run time. Values that were read, such as strings, may leave the scope freely."

Two notes for the essay. **[I]**

- The ownership rule is stated in a comment, enforced by a flag, and tested. Those are three of the stations the essay compares.
- "The type system does not prevent the escape" needs no qualification for the book's purposes, and one for the essay's. OCaml can type a region with a rank-2 record field, as Haskell's `ST` does, and a reader value of type `'s reader` then cannot leave. A closure that captures the reader has a type that does not mention `'s`, and it leaves freely, because OCaml's function types carry no effect or region. The trick works in Haskell only because every use of the resource is in the `ST s` monad. So the accurate statement is that OCaml's types cannot prevent the escape of a closure over the resource, which is the case the book's `next` is.

**Chapter 10, one-shot continuations.** `chapter10/README.md:430–494`, section 10.5 "Consume a Continuation Exactly Once": "OCaml continuations are *one-shot*. A continuation is the suspended stack itself, not a copy of it, and resuming it uses it up. A second resumption raises `Effect.Continuation_already_resumed`". Then: "Resuming twice is detected. Resuming *never* is not, and is worse. A suspended computation may be in the middle of a `Fun.protect`, holding a file or a lock whose release code runs only when the computation returns or raises. If the handler simply forgets `k`, that code never runs." And the rule: "*empty the slot first, then resume*".

The distinction matters for the comparison. "At most once" is an affine rule and "exactly once" a linear one. A type system that enforces the first catches the double resumption and not the leak. **[I]**

**Chapter 10, the scheduler's limits.** `chapter10/README.md:736–741`: "Tasks are cooperative. […] The runtime also relies on two rules it cannot enforce: a task must not catch `Cancelled` and carry on indefinitely, and cleanup code must not suspend. Finally, this is concurrency on one domain: tasks interleave, and no two run at the same time. Running tasks in parallel on several domains would need synchronization that this runtime does not have." Section 10.8 is titled "The Runtime and Its Ownership Invariant": each task record has an `owner` field and "Only a `Paused` task holds a continuation."

**Chapter 3, aliasing.** Section 3.3 "Effects: Exceptions and Mutable State" is new in this edition. `chapter3/README.md:858`: "Aliasing is the reason why state makes programs harder to reason about. What we know about an immutable value stays true for as long as its name is in scope. What we know about `!a` can be changed by an assignment anywhere in the program, through any alias, in a line that does not mention `a`."

**Chapter 8, linear use of a stream.** `chapter8/README.md:571`: an input stream read from a channel "must be used linearly", against a persistent sequence.

**Chapter 4, laws tested and the proof described.** Section 4.12 "One Law Suite for Every Map" is a functor `Map_laws (M : MAP)` that asserts the map axioms on every map built from `empty` by at most three additions and removals of three keys. The text then says: "What have we established? The three implementations agree with the axioms on a few hundred small maps over three keys. That is evidence, not proof, and it has blind spots: the tree shape of the deletion test in Section 4.11 needs four insertions, more than these histories contain. A proof has a different structure. State the invariant of the representation (unique keys; the search-tree ordering), show that `empty` satisfies it and that `add` and `remove` preserve it […]". The book describes the proof and does not carry it out. Experiment B in §6 carries it out.

**Chapters 4 and 13, types as proofs.** Section 4.5 covers generalized algebraic data types, 4.1 and 4.3 a unifier and type inference for a small language (`projects/inference/`), 13.3 "Typed Arrows with GADTs" and 13.12 "Curry–Howard–Lambek". The site's *Dependent Types from Rocq to Lean 4* has a section "How far GADTs take us" that already says where this line stops.

### 1.3 Defects found while making the edition, and what found each

| Defect | Found by | Source |
|---|---|---|
| The pipe-based pretty-printer disagreed with the reference printer at a line end, in both earlier editions | An agreement test: both pipe versions against the reference `pretty` on a list of documents at every width from 0 to 40 (`chapter8/README.md:1975–1982`). The chapter then shows the document that separates a correct `format` from one "off by one in its bookkeeping of line ends". | **[P]** chapter; PR 21 |
| The original lecture's red-black deletion: its `bubble` required both children to be nodes, so a double-black empty tree was never moved up, and its guard tested the parent and the left child instead of the two children | Exhaustive tests: every insertion order and every deletion order of six keys (`exhaustive_histories 6`), and every valid red-black tree of up to 14 keys (`exhaustive_shapes 14 = 5843`). Counterexample: insert 1, 2, 3, remove 1. | **[P]** `projects/maps/README.md` "The lecture's code was not correct as given"; `projects/maps/laws.ml` |
| A puzzle solver (Honey Islands) that missed solutions | An exhaustive subset oracle | **[S: the session that made the edition]**; `projects/honey/README.md:19` confirms the oracle ("Its exponential cost is acceptable for tiny instances used as an oracle"). The defect itself was not located in this pass. Recheck before the essay states it. |
| A particle filter that counted an observation twice | Comparison with exact enumeration. `chapter10/README.md:1696` gives the wrong answer such a filter reports, $0.64/(0.64+0.04) \approx 0.94$ where the exact posterior is $0.8$. | **[P]** chapter for the phenomenon; **[S]** for the claim that an earlier version of the book's own code had the defect |
| Particle resampling could select a zero-weight particle | not stated | PR 21 |
| The merged evaluators of the expression-problem chapter applied a substitution twice; a free-variable function had no variable case; a visitor did not revisit a substituted abstraction | not stated | PR 21 |
| The third edition's claim that `Y f` reduces to `f (Y f)`, true of Turing's combinator and not of Curry's | Reading. It was a claim in prose. | PR 21 |
| Bogue drawing code that queued commands from inside a queued command and ignored the display's pixel scale | Compiling and running it against the real library. The third edition had left this code in blocks that were not executed. | PR 21; `AGENTS_STAGING.md`, entry "gui code compiled again" |
| The third edition's loss of three fifths of the book | Nothing. No check measured scope. The author did not notice at the time. | PR 21 "Why"; **[S]** |

**Corrected by Experiment C (§6.3).** The "found by" column above is how the session that made the edition described it. The transcripts show a different order of events: in most rows an agent first suspected the defect on reading, or wrote a one-off program to compare against a reference, and the standing test named in the table was written or run afterwards. The Honey Islands and particle-filter rows belong to the third edition's sessions. Use §6.3's table in the essay.

Three things to keep straight when the essay uses this table. **[I]**

1. **The list is selected.** These are the defects that survived the type checker. "Types caught none of these" is true and says little about types. Experiment C counted the other side: 21 compile-time rejections in 461 check runs, 16 of them from the type checker (§6.3). That is fewer than this dossier first supposed. Errors that the types prevented before any run are not visible in the count.
2. **None of them is an ownership defect.** No use after close, no data race, no double resumption reached the list. The book's programs are symbolic programs over immutable data on one domain, which is where ownership disciplines have least to do. The Bogue defect is the nearest, a re-entrant use of a command queue.
3. **Proof would have caught the algorithmic ones, given the statement.** For red-black deletion the statement is the invariant, and it is short. For the particle filter the statement is agreement in distribution with exact inference, which is a harder thing to state than to test. For the loss of scope there is no statement at all.

### 1.4 What the making of the edition shows about agents

From `AGENTS_STAGING.md` and the PR. **[P]** for the quotations, **[I]** for the reading.

- The rule the agents wrote down for themselves: "every value shown in a figure should be established by an executed assertion or transcript in the chapter; add the assertion when drawing the figure."
- The PR's own list of what was not checked: "Not every page was proofread"; "Windowed code is compiled, not run"; "Reference URLs in the chapters were not verified".
- Errors were found where something was executed or compared, and survived where nothing was: a claim in prose about the Y combinator, code behind a library that was not installed, and the scope of the whole book.

---

## 2. OxCaml

Method note. The oxcaml.org documentation pages are generated from Markdown in the compiler repository (`jane/doc/extensions/` in `oxcaml/oxcaml`, branch `main`). I opened the rendered pages for some claims. For verbatim code and error text I downloaded the Markdown sources from `raw.githubusercontent.com/oxcaml/oxcaml/main/jane/doc/...` on 28 Nov 2026. I also read the compiler's own source (`parsing/language_extension.ml`, `parsing/lexer.mll`, `parsing/parser.mly`, `stdlib/effect.mli`) for the extension tiers and the syntax. The subagent compiled none of the examples, because the local compiler was still being built while it worked. Every error message in this part is quoted from documentation, not from a compiler run, except where a line beginning "*Checked here:*" says otherwise.

---

### 1. What OxCaml is

#### 1.1 Identity, maintainer, announcement
OxCaml is Jane Street's fork of the OCaml compiler. Jane Street calls it both its production compiler and a laboratory for language extensions aimed at performance. It was announced under that name on 14 June 2025 in a Jane Street blog post by Leo White. The fork also hosts the Flambda 2 optimiser and the Cfg backend.
**Source:** [Introducing OxCaml (Jane Street blog, 14 Jun 2025)](https://blog.janestreet.com/introducing-oxcaml/); [oxcaml.org](https://oxcaml.org/) (opened 28 Nov 2026); [oxcaml/oxcaml README](https://github.com/oxcaml/oxcaml) (main branch, 28 Nov 2026).
Quote: "OxCaml is both Jane Street's production compiler, as well as a laboratory for experiments." README: "A performance-focused version of OCaml. This is also the home of the Flambda 2 optimiser and the Cfg backend."
**Firmness:** established.

#### 1.2 Relation to OCaml and the version it tracks
OxCaml is designed so that every valid OCaml program is also a valid OxCaml program, and the extensions are opt-in. The compiler on `main` is now based on **OCaml 5.4**. Before the 5.4.0-ox releases of late 2026 it was based on OCaml 5.2. Mainline OCaml meanwhile reached 5.5.0 (19 Jun 2026) and 5.5.2 (23 Oct 2026), so OxCaml is one major version behind upstream.
**Source:** [oxcaml README](https://github.com/oxcaml/oxcaml) ("OxCaml is currently based on OCaml 5.4 (plus some patches from later upstream revisions, mainly in the runtime)."); [Introducing OxCaml](https://blog.janestreet.com/introducing-oxcaml/) ("all valid OCaml programs are also valid OxCaml programs"); [ocaml/ocaml releases](https://github.com/ocaml/ocaml/releases) (via `gh api`: 5.5.0 on 2026-06-19, 5.5.2 on 2026-10-23).
**Firmness:** established.

#### 1.3 Licence
The licence is split. Files marked "Copyright INRIA" (the OCaml core system) are LGPL 2.1 with the usual OCaml static-linking exception. Files marked only "Copyright Jane Street" are MIT. The opam package declares `LGPL-2.1-or-later WITH OCaml-LGPL-linking-exception`.
**Source:** [oxcaml LICENSE](https://github.com/oxcaml/oxcaml/blob/main/LICENSE); [oxcaml-compiler.5.4.0-ox9 opam file](https://github.com/oxcaml/opam-repository/tree/main/packages/oxcaml-compiler/oxcaml-compiler.5.4.0-ox9). Both read 28 Nov 2026.
Quote: "Files that are marked "Copyright Jane Street" and not "Copyright INRIA" are distributed under the MIT license."
**Firmness:** established.

#### 1.4 Stability promise
There is none. Both the announcement and the oxcaml.org front page say so in the same words.
**Source:** [oxcaml.org](https://oxcaml.org/); [Introducing OxCaml](https://blog.janestreet.com/introducing-oxcaml/).
Quote: "OxCaml makes no promises of stability or backwards compatibility for its extensions."
**Firmness:** established.

#### 1.5 Extension tiers today
The oxcaml.org pages no longer present a "stable / beta / experimental / upstreamable" table. The documentation index and the front page group the extensions by topic. The compiler itself still sorts them into tiers. The flag is `-extension-universe` and takes `no_extensions | upstream_compatible | stable | beta | alpha`. Each extension has a maturity of Stable, Beta or Alpha. `upstream_compatible` admits only *erasable* extensions at Stable maturity, meaning annotations that can be deleted to leave plain OCaml. By default the Stable set is enabled, and the CLI universe is `alpha`. The table below is read from `parsing/language_extension.ml` on `main`, 28 Nov 2026.

| Extension | Maturity levels available | Erasable? |
|---|---|---|
| `mode` (locality, portability, contention, …) | stable / beta / alpha | yes |
| `unique` (uniqueness, linearity) | stable / beta / alpha (`unique_for_drf` = Stable; `unique_for_destruction` = Alpha) | yes |
| `mode_polymorphism` | stable / beta / alpha | yes |
| `layouts` (unboxed types, kinds) | stable / beta / alpha | yes |
| `layout_poly` | stable / beta / alpha | yes |
| `simd` | stable / beta / alpha | no |
| `small_numbers` (int8#, int16#, float32 …) | stable / beta | no |
| `include_functor`, `polymorphic_parameters`, `immutable_arrays`, `module_strengthening`, `instances`, `let_mutable`, `rec_type_parameters` | Stable | no |
| `comprehensions`, `runtime_metaprogramming` | Beta | no |
| `overwriting` (in-place reuse of unique memory) | Alpha | yes |

**Source:** [parsing/language_extension.ml](https://github.com/oxcaml/oxcaml/blob/main/parsing/language_extension.ml) (read 28 Nov 2026); [Get OxCaml](https://oxcaml.org/get-oxcaml/) ("Some extensions, like `comprehensions`, are unstable and thus hidden behind the `-extension-universe` compiler flag", with the dune snippet `(flags (:standard -extension-universe beta))`).
**Firmness:** established from the compiler source. The table's mapping to user-visible behaviour is my reading of the code, so treat it as a single careful reading.

---

### 2. The extensions

Code examples are marked **[verbatim]** when copied from the doc source and **[adapted]** when I wrote them from documented signatures.

#### 2.1 Modes in general
A mode is a property of a *value*, not of its type. It is written after `@`: `(x : string @ local)`. A value can always move to a "weaker" mode but not back, which is submoding. A type *mode-crosses* an axis when the axis means nothing for it. For example, `int` crosses locality, and deeply immutable data crosses contention. *Modalities* (`@@`) on record fields or in signatures cut off the depth of a mode. The modes intro page currently lists **nine axes**. Below, * marks the legacy default, i.e. what plain OCaml code gets.

- **Locality** (future): `local` | `global`*
- **Contention** (past): `contended`, `shared`, `corrupted`, `uncontended`*
- **Portability** (future): `portable`, `shareable`, `corruptible`, `nonportable`*
- **Forkable** (future): `unforkable` | `forkable`* (global defaults to forkable, local to unforkable)
- **Uniqueness** (past): `unique` | `aliased`*
- **Linearity / affinity** (future): `once` | `many`*
- **Yielding** (future): `yielding` | `unyielding`* (local defaults to yielding). Whether a function may perform effects handled in its parent stack.
- **Visibility** (past): `immutable`, `read`, `write`, `read_write`*. Access to mutable parts, independent of threads.
- **Statefulness** (future): `stateless`, `reading`, `writing`, `stateful`*. Whether a function reads or writes mutable state it closes over.

The newest arrivals are `write`/`writing` (merged 1 Apr 2026, PR #5608) and `corrupted`/`corruptible` (3 Apr 2026, PR #5713).
**Source:** [Modes intro](https://oxcaml.org/documentation/modes/intro/) (doc source last changed 20 Apr 2026, per `gh api` commit history).
Quote: "(x : string @ local)"; "string @ local -> string option @ global".
**Firmness:** established.

**Syntax today.** The current syntax is `@ modes` and `@@ modalities`. The keywords `stack_` (force this allocation onto the stack), `exclave_` (allocate in the caller's region), `global_` (a field modality, legacy spelling) and `borrow_` remain. `local_` is still parsed but labelled "Legacy mode annotations" in the grammar. The old `unique_` and `once_` keywords are gone from the lexer. Third-party code from early 2026 still uses `local_` (for example the httpz post, §5).
**Source:** [Modes syntax](https://oxcaml.org/documentation/modes/syntax/); [parsing/lexer.mll](https://github.com/oxcaml/oxcaml/blob/main/parsing/lexer.mll) (keywords `borrow_`, `exclave_`, `global_`, `local_`, `overwrite_`, `poly_`, `stack_`); [parsing/parser.mly](https://github.com/oxcaml/oxcaml/blob/main/parsing/parser.mly) (comment `/* Legacy mode annotations */` above `mode_legacy: LOCAL`).
**[verbatim, Modes syntax page]:**
```ocaml
let foo ?(x : int @ modes = default) = ..
let (a, b) : int * int @ once portable = (42, 42) in
let (foo @ modes) x y = ..
(expression : ty @ modes)
type r = {x : string @@ modalities}
include S @@ portable
```
**Firmness:** established.

**Mode polymorphism.** Mode polymorphism has no surface syntax yet. Library authors currently get it through `ppx_template`, which generates one copy of a function per mode (§2.6). In 5.4.0-ox9, let-bound functions are inferred mode-polymorphic behind `-extension mode_polymorphism_alpha`.
**Source:** [Templates intro](https://oxcaml.org/documentation/templates/intro/) ("these systems … are at present notably constrained in their capacity for polymorphism"); [Checking out the latest features in OxCaml 5.4.0+ox9 (6 Nov 2026)](https://anil.recoil.org/notes/oxcaml-ox9-improvements) ("Mode polymorphism is inferred for let-bound functions, but there's no syntax yet", per the fetch summary).
**Firmness:** established for the templates workaround. The ox9 inference claim is a single-party report from an outside blogger who works closely with the team.

#### 2.2 Stack allocation and what `local` guarantees
`local` values may live on a separate stack that is freed when their *region* ends. A region is a function body, loop body, `lazy` or module binding. The type checker guarantees that a local value never escapes its region. A parameter written `(x @ local)` is a promise by the function not to let the argument escape. The promise appears in the type (`'a @ local -> …`), and callers may pass heap or stack values alike. `stack_ e` *forces* stack allocation and makes escape a hard error. Without it, the compiler stack-allocates when it can and silently falls back to the heap. Inference does not cross files: an exported function's local parameters must be declared in the `.mli`.
**Source:** [Stack allocation intro](https://oxcaml.org/documentation/stack-allocation/intro/); [Stack allocation reference](https://oxcaml.org/documentation/stack-allocation/reference/).

**[verbatim, intro page]**, escape is a compile error:
```ocaml
let foo () =
  let thing = stack_ { foo; bar } in
  thing
  ^^^^^
Error: This value escapes its region
```
**[verbatim, reference page, "Function types and local arguments"]**:
```ocaml
# let f1 (x : int list @ local) = [1; 2; 3]
val f1 : int list @ local -> int list

# let f2 (x : int list @ local) = x
val f2 : int list @ local -> int list @ local

# let f3 (x : int list @ local) = (42 :: x)
                                         ^
Error: This value escapes its region
```
Note that `f2` may return its local argument, which then stays local in the caller. What it may not do is build a new heap value that points to it.

**[verbatim, reference page, "Closures"]**, the callback analogue of `with_file`:
```ocaml
let length xs =
  let count = stack_ (ref 0) in
  List.iter xs ~f:(fun () -> incr count);
  !count
```
```
  List.iter xs ~f:(fun () -> incr count);
                                  ^^^^^
Error: The value count is local, so cannot be used inside a closure that might escape
```
The fix the documentation gives is `val iter : 'a list -> f:('a -> unit) @ local -> unit`.

**[verbatim, intro page]**, the documented "callback must not keep the resource" contract:
```ocaml
val uses_callback : f:(int Foo.Table.t @ local -> 'a) -> 'a
```

**[adapted, not compiled]**, a `with_file`-style scoped handle. The signature is the one in the 2023 Jane Street blog post, rewritten in current syntax. The expected error is the documented one for a local value stored into a global.
```ocaml
val with_file : string -> f:(In_channel.t @ local -> 'a) -> 'a

let leaked = ref None
let bad () = with_file "x" ~f:(fun ic -> leaked := Some ic)
(* expected: Error: This value escapes its region
   (or a "local … but expected to be global" variant; not checked) *)
```
Other documented messages: `Error: This local value escapes its region` with `Hint: This argument cannot be local, because this is a tail call`, and `Error: This expression is not an allocation site.` (for `stack_` on a non-allocation).
**Source:** as above, plus [Oxidizing OCaml: Locality (Max Slater, 26 May 2023)](https://blog.janestreet.com/oxidizing-ocaml-locality/), which gives `val with_file : string -> mode:open_flag list -> f:(File_descr.t @ local -> 'a) -> 'a` but shows no compile error for it.
**Firmness:** established for the verbatim examples. The adapted `with_file` example and its exact error text are **could not verify**.
*Checked here:* a five-line version of the same shape was compiled with `5.4.0+ox` after the subagent finished. Returning the local reader from the callback gives "Error: This value is local to the parent region but is expected to be global." See §6.1. The `ref` variant above was not compiled.

**ox9 change.** A stack-leak bugfix in 5.4.0-ox9 makes a tail call that returns a local value an error unless it is wrapped in `exclave_`, bound to a variable, or marked `[@nontail]`.
**Source:** [ox9 note](https://anil.recoil.org/notes/oxcaml-ox9-improvements) (6 Nov 2026).
**Firmness:** single-party report.

What cannot be stack-allocated: modules (including first-class modules), exceptions that are raised, classes and objects, and the contents of mutable fields.
**Source:** [Stack allocation reference](https://oxcaml.org/documentation/stack-allocation/reference/). **Firmness:** established.

#### 2.3 Uniqueness, linearity, borrowing
`unique` means "the only reference". A function taking `t @ unique` consumes the value, so an API like `val free : t @ unique -> unit` is safe. A closure that captures a unique value can run at most once, so it has mode `once`. Ordinary closures are `many`. The analysis is flow-sensitive across match branches. There is also a **`borrow_` operator**, added in Feb 2026 and documented in May 2026. It lends a unique value as `aliased` + `local` for a lexically delimited "borrow region", after which the value is unique again. That is the closest thing in OxCaml to a Rust shared borrow.
**Source:** [Uniqueness intro](https://oxcaml.org/documentation/uniqueness/intro/); [Uniqueness: Borrowing](https://oxcaml.org/documentation/uniqueness/borrow/); PRs [oxcaml#5215 "Add simple borrowing support" (merged 4 Feb 2026)](https://github.com/oxcaml/oxcaml/pull/5215) and [#5928 docs (merged 14 May 2026)](https://github.com/oxcaml/oxcaml/pull/5928), checked via `gh search prs`.

**[verbatim, uniqueness intro]:**
```ocaml
val free : t @ unique -> unit
let duplicate : t -> t * t @ aliased = fun t -> t, t
let delay_free : t @ unique -> (unit -> unit) @ once = fun t -> fun () -> free t
```
**[verbatim, borrowing page]:**
```ocaml
let foo () =
  let x @ unique = "hello" in
  local_aliased_use (borrow_ x);  (* temporarily alias x *)
  unique_use x                    (* x is still uniquely owned *)
```
Documented error text: `Error: This value is used as "unique" here, but it is being borrowed.` and `Error: This value is "aliased" but expected to be "unique".`
**Firmness:** established.

**What uniqueness buys today.** The documentation is honest about limits. In-place reuse ("overwriting") "hasn't been implemented yet" per the uniqueness intro. In the compiler, `overwriting` is an Alpha extension, as is `unique_for_destruction`, while `unique_for_drf` is Stable. The uniqueness intro also warns that combining uniqueness with pattern matching is currently unsound in one case and prescribes a workaround idiom. The borrowing page lists two conservative behaviours the team plans to relax:
- a closure that captures `x` counts as a permanent aliased use rather than a borrow;
- stack-allocated results cannot leave a borrow region, because locality is not yet split into two axes.

The ICFP 2024 paper *designs* in-place update of unique immutable structures; the shipped compiler does not yet expose it as stable. A real 2026 use of `unique` and `borrow_` outside memory reuse is Jane Street's Python refcounting bridge (June 2026). There, `@ unique` on a returned `Py.Object.t` lets the glue skip an incref, and `@ local` arguments skip increfs on borrowed objects.
**Source:** [Uniqueness intro](https://oxcaml.org/documentation/uniqueness/intro/) ("even though overwriting hasn't been implemented yet"; "we are currently working around a limitation which makes it unsound to use uniqueness with pattern-matching"); [Borrowing](https://oxcaml.org/documentation/uniqueness/borrow/) ("We plan to switch to the expected behavior in the near future"; "We plan to split the locality axis into two"); [language_extension.ml](https://github.com/oxcaml/oxcaml/blob/main/parsing/language_extension.ml); [Using OxCaml to implement type-safe reference counting between OCaml and Python (Nicolas Trangez, 15 Jun 2026)](https://blog.janestreet.com/oxcaml-typesafe-reference-counting-python/).
**Firmness:** established.

**Effect-handler continuations.** OxCaml does **not** type continuations as `unique` or `once`. In `stdlib/effect.mli` on `main`, `continue : ('a,'b) continuation -> 'a -> 'b` carries no mode, and one-shotness is still checked at run time (`exception Continuation_already_resumed`). What OxCaml adds is a different discipline:
- `Effect.perform` now carries an `unsafe_effects` alert;
- the safe interface `Effect.Safe.perform : Handler.t @ local -> 'a t -> 'a` threads a zero-size local token proving the code runs inside a handler;
- handler bodies are typed `@ unyielding`, which uses the yielding axis.

**Source:** [stdlib/effect.mli](https://github.com/oxcaml/oxcaml/blob/main/stdlib/effect.mli) (read 28 Nov 2026).
Quote: `[@@alert unsafe_effects "Use [Effect.Safe.perform]. [Effect.perform] may not function correctly on Js_of_ocaml"]`.
**Firmness:** established.
*Checked here:* the installed `~/.opam/5.4.0+ox/lib/ocaml/effect.mli` agrees. Its comment on the token: "A value of type [Effect.Handler.t] at mode [local] is proof that the current function is running within an effect handler, and hence may perform effects." The token's type is declared `type t : void mod external_ many stateless immutable`. The file opens with an `[@@@alert unstable …]` attribute.

#### 2.4 Data-race freedom: contention, portability, capsules, `parallel`
There are two rules. (1) If several domains may access a value, at most one may see it `uncontended`. (2) Mutable fields of a `contended` value cannot be read or written. `portable` functions may be sent to other domains and may capture only data that is safe to share. `Parallel.fork_join2` demands portable tasks. Mutable state shared across domains lives in **capsules** (`('a,'k) Capsule.Data.t`, with brand `'k`). It is reached through an `Access.t` token or a mutex/rwlock acting as a "dynamically unique key". The libraries ship as opam packages `parallel`, `capsule` and `await`, still versioned `v0.18~preview.*`. The parallelism "Intro" page says it "is a stub, with more complete documentation to follow". The capsule page calls the documented API the "expert" one and points to a "more ergonomic, work-in-progress API" in `Portable.Capsule`.
**Source:** [Intro to parallelism, part 1](https://oxcaml.org/documentation/tutorials/intro-to-parallelism-part-1/); [Capsules](https://oxcaml.org/documentation/parallelism/capsules/); [Parallelism intro](https://oxcaml.org/documentation/parallelism/intro/); [oxcaml opam-repository packages](https://github.com/oxcaml/opam-repository/tree/main/packages) (`parallel.v0.18~preview.133.03+642` etc.).
**[verbatim, tutorial part 1]:**
```ocaml
let add4 (par : Parallel.t) a b c d =
  let #(a_plus_b, c_plus_d) =
    Parallel.fork_join2 par
      (fun _par -> a + b)
      (fun _par -> c + d)
  in
  a_plus_b + c_plus_d
```
```ocaml
let cheer_up (t @ contended) =
  t.mood <- Happy (* error! *)
```
```
Error: This value is contended but expected to be
uncontended.
```
**Firmness:** established.

**Mode crossing reduces the burden.** Without mode crossing, immutable data passed to a parallel task would have to be annotated `@ portable` / `@ contended` everywhere. *Modal kinds* such as `type t : value mod portable contended` let abstract types declare that they cross those axes. The ICFP 2026 paper reports roughly 6,000 such kind annotations in Jane Street's codebase of about 80 million lines as of February 2026, and calls the annotation burden without them "simply … impractical in a large codebase".
**Source:** [Mode Crossing (ICFP 2026), §5](https://people.mpi-sws.org/~bpeters/papers/mode-crossing.pdf).
Quote: "Jane Street's codebase of 80 million lines of code. Uptake has been fast: as of February 2026, the codebase had roughly 6,000 modal kind annotations".
**Firmness:** established (the paper is a primary source for its own deployment numbers).

#### 2.5 Unboxed types, layouts and kinds
Every type now has a **kind**, made of a layout, modal bounds, with-bounds and non-modal bounds. Base layouts:
- `value` (and its sublayouts) and `value_or_null`;
- `float64` (`float#`) and `float32` (`float32_u`);
- `bits8`/`16`/`32`/`64` (`int8#`, `int16#`, `int32_u`, `int64_u`), `word` (`nativeint_u`);
- `vec128` (SIMD), `void` (`unit#`), and `any`.

The composite layout is unboxed products, `l1 & l2`. Unboxed tuples `#( … )` and unboxed records `#{ … }` are passed in registers. Mixed blocks let boxed records hold unboxed fields. `'a or_null` is a non-allocating option. The 5.4.0-ox9 release (Nov 2026) made `int64_u`, `int32_u`, `nativeint_u` and `float32_u` standalone types (a breaking change). It also added builtin unsigned `uint8_u`…`uint64_u` types (no literals or arithmetic yet) and started *checking* kind annotations. Unboxed record fields may not be mutable.
**Source:** [Unboxed types intro](https://oxcaml.org/documentation/unboxed-types/intro/); [Kinds intro](https://oxcaml.org/documentation/kinds/intro/); [ox9 note](https://anil.recoil.org/notes/oxcaml-ox9-improvements).
**[verbatim, unboxed types intro]:**
```ocaml
module Flipper : sig
  val flip : #(int * float# * lbl:string) -> #(lbl:string * float# * int)
end = struct
  let flip #(x,y,~lbl:z) = #(~lbl:z,y,x)
end

type t = #{ f : float# ; s : string }
let inc #{ f ; s } = #{ f = Float_u.add f #1.0 ; s }

type ('a : value) or_null : value_or_null =
  | Null
  | This of 'a
```
Kind syntax [verbatim, kinds intro]: `<layout> mod <bounds>`, e.g. "`(int -> int) option` has the kind `value mod contended immutable non_float`".
**Firmness:** established for the docs. The ox9 details are a single-party report.

**SIMD.** There are built-in 128- and 256-bit vector types (`int8x16#` … `float64x4#`) with intrinsics for amd64 up to AVX2, provided through `ocaml_simd`. SIMD is not yet supported on ARM. A 512-bit type exists behind `simd_beta` in ox9, without intrinsics.
**Source:** [SIMD intro](https://oxcaml.org/documentation/simd/intro/); [Get OxCaml](https://oxcaml.org/get-oxcaml/) ("The SIMD compiler extension is not yet supported on ARM architectures"); ox9 note.
**Firmness:** established (512-bit: single-party report).

#### 2.6 The smaller extensions
Each one is in [Miscellaneous extensions](https://oxcaml.org/documentation/) unless noted. All **[verbatim]** from the respective doc page.

- **Immutable arrays** (Stable; upstream since OCaml 5.4): `let immutable_array : string iarray = [: "zero"; "one"; "two"; "three" :]`. `iarray` is covariant and can be stack-allocated. [page](https://oxcaml.org/documentation/miscellaneous-extensions/immutable-arrays/)
- **Labeled tuples** (upstream since 5.4): `let init = ~sum:0, ~product:1 in …`, of type `(sum:int * product:int)`. [page](https://oxcaml.org/documentation/miscellaneous-extensions/labeled-tuples/)
- **Comprehensions** (Beta): `[ a, b, c for a = 1 to 10 for b = a to 10 for c = b to 10 when a * a + b * b = c * c ]`. [page](https://oxcaml.org/documentation/comprehensions/intro/)
- **Include functor** (Stable): `include functor Comparable.Make` inside a struct, which avoids the `module T = struct … end include T include Comparable.Make(T)` boilerplate. [page](https://oxcaml.org/documentation/miscellaneous-extensions/include-functor/)
- **Polymorphic parameters** (Stable; upstream in 5.5): `let create (f : 'a. 'a field -> 'a) = { a = f A; b = f B }`. [page](https://oxcaml.org/documentation/miscellaneous-extensions/polymorphic-parameters/)
- **Module strengthening** (Stable): `S with M` as syntax for "S strengthened with M". The stated motivation is compiler performance. [page](https://oxcaml.org/documentation/miscellaneous-extensions/module-strengthening/)
- **`let mutable`** (Stable): `let mutable total = 0 in for i = 1 to n do total <- total + i done; total`. Closures may not capture a mutable variable. [page](https://oxcaml.org/documentation/miscellaneous-extensions/let-mutable/)
- **Templates / `ppx_template`** (a preprocessor, not a compiler extension): `let%template[@mode m = (global, local)] id : 'a. 'a @ m -> 'a @ m = fun x -> x` expands to `id` and `id__local`. [page](https://oxcaml.org/documentation/templates/intro/)
- Others with doc pages: `[@zero_alloc]` checking (the build fails if a function allocates), probes, small numbers (`int8#`, `int16#`, `float32`), custom error messages, block indices, C ABI for unboxed types. Two extensions in the compiler table have no doc page yet: `runtime_metaprogramming` (Beta), used in Jane Street's Oct/Nov 2026 blog posts on JIT DSLs, and `instances` (Stable).

**Firmness:** established for the pages and the compiler tiers. *Checked here:* the post of 6 Nov 2026 was opened by this session. Runtime metaprogramming is typed quotation and splicing in the manner of MetaOCaml: "`<[if Random.bool () then 42 else 5]>` represents an unevaluated expression of type `int`, so the quotation itself has type `<[int]> expr`"; quotations are spliced with `$`; the feature "lets us generate, compile, and evaluate OxCaml code at runtime by using the OxCaml compiler as a library"; and "As far as we know, Sai's project was the first real program at Jane Street to use it." The subagent itself did not open the posts; the search result only named them: [Writing a DSL for high performance parallel programming in OxCaml (6 Nov 2026)](https://blog.janestreet.com/writing-a-dsl-for-high-performance-parallel-programming-in-oxcaml/).

---

### 3. Upstreaming into mainline OCaml

#### 3.1 Landed
- **OCaml 5.4.0 (9 Oct 2025):** immutable arrays (`'a iarray`, `Iarray`, #13097), labeled tuples (#13498, Ryan Tjoa and Chris Casinghino), array-literal disambiguation for `iarray` (#13340), and atomic record fields `[@atomic]` (RFC 39 / #13404, by Clément Allain and Gabriel Scherer, which is not a Jane Street feature).
- **OCaml 5.5.0 (19 Jun 2026):** **polymorphic function parameters** (#13806, "Ulysse Gérard, Leo White"): `let extract (getter : 'a . 'a t -> 'a) = ...`. The same release brought modular explicits (module-dependent functions) and `Type_external`, which are not from OxCaml.
- **OCaml 5.6 (unreleased, in `Changes` on trunk):** polymorphic types in *optional* parameters (#14985) and more `iarray` stdlib functions.

**Source:** [ocaml/ocaml Changes on trunk](https://github.com/ocaml/ocaml/blob/trunk/Changes) (read 28 Nov 2026), Language-features sections for 5.4.0, 5.5.0 and 5.6.0.
**Firmness:** established.

#### 3.2 Proposed, not merged
- **`include functor`**: [RFC #43](https://github.com/ocaml/RFCs/pull/43) (open since Jul 2024) and [ocaml/ocaml#14177](https://github.com/ocaml/ocaml/pull/14177), opened Aug 2025 by Olivier Nicole, still **open**, last updated 18 Sep 2026.
- **Module strengthening**: upstream as "transparent ascription". [RFC #54](https://github.com/ocaml/RFCs/pull/54) was **merged** on 12 Dec 2025. The implementation PR [#14064 "[Transparent ascription step 1] Feature split"](https://github.com/ocaml/ocaml/pull/14064) is still **open** (last updated 22 May 2026). The oxcaml.org docs index says upstream will use different syntax.
- **Implicit source positions**: [RFC #52](https://github.com/ocaml/RFCs/pull/52), open. OxCaml has a doc file for the feature.

**Source:** `gh pr view` / `gh search prs` on ocaml/ocaml and ocaml/RFCs, 28 Nov 2026.
**Firmness:** established.

#### 3.3 Stated as not (yet) candidates
The oxcaml.org documentation index still carries a summer-2025 statement. It says include functor, polymorphic parameters and module strengthening were "expected" in 5.5, and that all other extensions (modes, uniqueness, layouts/unboxed types, comprehensions, SIMD …) are "too fresh and too much in flux to be good candidates for inclusion in OCaml". Of the three, only polymorphic parameters made 5.5. I found no upstream PR or RFC for modes, locality/stack allocation, uniqueness, unboxed types/kinds or data-race freedom.
**Source:** [oxcaml.org/documentation](https://oxcaml.org/documentation/) (opened 28 Nov 2026); [Tarides, Introducing Jane Street's OxCaml Branch (9 Jul 2025)](https://tarides.com/blog/2025-07-09-introducing-jane-street-s-oxcaml-branch/) (labeled tuples and immutable arrays "upstreamed from OxCaml with Tarides's assistance").
**Firmness:** established for the doc text. "No upstream PR for modes" is a negative search result: I searched ocaml/ocaml PRs for "modes", "unboxed", "local allocation", "kinds" and "comprehensions", found none, and cannot rule one out.


#### 3.4 Addendum, 29 November 2026: the RFC repository read as a whole
Read during the essay's reading pass, with `gh pr list --repo ocaml/RFCs --state all` and the repository's `Readme.md` and `Committee.md`.

- **Unboxed types were proposed upstream, and the proposal is dormant.** [RFC #34 "Unboxed types (version 2)"](https://github.com/ocaml/RFCs/pull/34) was opened on 27 Oct 2022 by Richard Eisenberg, "in collaboration with the type-systems team here at Jane Street". It replaced Stephen Dolan's [RFC #10](https://github.com/ocaml/RFCs/pull/10) (Nov 2019, closed the same day #34 opened). Its last comment is dated 3 Feb 2023 and it is still open. Section 3.3's search missed it because it looked at ocaml/ocaml pull requests only. **Firmness:** established.
- **No RFC for modes.** Of the 29 open pull requests, none proposes locality, uniqueness, contention or any other mode. A search of the repository for "modes", "locality", "stack allocation" and "local_" returned nothing. **Firmness:** a negative search result, now over both repositories.
- **Pace of the smaller features.** `include functor`: RFC #43 opened 10 Jul 2024; the committee's positive recommendation is dated 19 Sep 2025; the RFC and the implementation ([ocaml/ocaml#14177](https://github.com/ocaml/ocaml/pull/14177)) are both still open. Labeled tuple projections ([RFC #57](https://github.com/ocaml/RFCs/pull/57), Sep 2025) is in disagreement: Jacques Garrigue reports "more or less a consensus" at a developers' meeting for polymorphic index projection instead, and the author answers that it would be a third row-polymorphism mechanism in the type checker (Jan 2026). **Firmness:** established.
- **What has been accepted.** The `rfcs` folder holds nine accepted proposals for the seven years since 2019: atomic record fields, hidden include paths, modular IO (with an open pull request to remove it), n-ary functions, the library-linking proposal, relocatable OCaml, structured diagnostics, transparent ascription, and type-directed array disambiguation. The oldest open proposals date from 2019. **Firmness:** established.
- **The OCaml Language Committee.** Formed January 2025 and modelled on GHC's. It has nine members: three from Inria Paris, two from Jane Street (Richard Eisenberg, Leo White), and one each from LexiFi, Meta and Cambridge, with one unaffiliated. It is consulted "only when general consensus is elusive", and its recommendation is non-binding. Rules on conflicts of interest were merged in Nov 2025 (#55) and on votes and consensus in Nov 2026 (#58). **Firmness:** established for the documents; I did not read the mailing-list archive.
- **Two proposals that bear on agents.** [RFC #45](https://github.com/ocaml/RFCs/pull/45), structured diagnostics (compiler errors as S-expressions or JSON, with a versioning policy), is merged. [RFC #60](https://github.com/ocaml/RFCs/pull/60), persistent compiler processes (a server mode, to avoid re-reading `.cmi` files on each invocation), is open. **Firmness:** established that they exist; their relevance to agents is **[I]**.


#### 3.5 Addendum, 29 November 2026: macros (Modular Macros, MacoCaml) and how they relate to OxCaml's quotations
Prompted by the author during the reading pass: the essay had run together three things, run-time code generation, compile-time macros, and a preprocessor that knows the types.

- **The research line.** The [Modular Macros project](https://www.cl.cam.ac.uk/~jdy22/projects/modular-macros/) (Jeremy Yallop, Cambridge) "brings new language features for typed, hygienic, compile-time computation to OCaml". Its page lists six papers: *Modular macros* (OCaml 2015, Yallop and Leo White); *MacoCaml: Staging Composable and Compilable Macros* (ICFP 2023, Ningning Xie, Leo White, Olivier Nicole, Jeremy Yallop; [DOI 10.1145/3607851](https://doi.org/10.1145/3607851)); *Safe and efficient generic functions with MacoCaml* (OCaml 2023, Szamozvancev, White, Xie, Yallop); *Staged Compilation with Module Functors* (ICFP 2024, Chiang, Yallop, White, Xie); *Handling Scope Checks* (POPL 2026, Lee, Xie, Kiselyov, Yallop); *Mechanised Semantics of Multi-Stage Programming* (OOPSLA 2026, Li, Kramarz, Xie, Yallop). Under "Industrial support & funding" it lists Jane Street and Ahrefs. Leo White's affiliation on the 2023 papers is Jane Street. **Firmness:** established for the page. The two 2026 papers were not read.
- **What MacoCaml is.** Read in the ICFP 2023 paper and the OCaml 2023 abstract. A definition bound with `macro` is evaluated at compile time, one bound with `let` at run time. Code is built with quotations `<< e >>`, of type `t expr` when `e` has type `t`, and splices `$e`. A splice at top level runs its macro during compilation and inserts the generated code. The paper proves soundness ("a well-typed program never generates an ill-typed program") and a phase distinction that lets the compile-time heap be discarded. **Firmness:** established.
- **Its macros do not inspect code.** The paper contrasts itself with Racket: there "macros ... are more expressive as they may scrutinise abstract syntax", and such "analytic macros" would need a richer type system than the "simple MetaML-style system that is sufficient for our purely generative macros". So a MacoCaml macro cannot take apart the code it is given or ask for its inferred type. The generic-functions abstract gets type-directed code by having the programmer pass a representation of the type: `$(eqty (list int32))`. **Firmness:** established for the quotations; that this falls short of what OCANNL's syntax extensions need is **[I]**.
- **Run-time generation was future work for MacoCaml.** "It is thus interesting as future work to extend MacoCaml with runtime code generation". On ppx: "We expect that these and other such libraries can be restructured to keep their current ppx-based interfaces and use MacoCaml's typed code representations internally". **Firmness:** established.
- **Status.** The OCaml 2023 abstract plans "to bring the implementation to a state where it can be merged into the main OCaml distribution". The implementation, [modular-macros/ocaml-macros](https://github.com/modular-macros/ocaml-macros/), was last pushed on 12 Nov 2026. Its default branch is `macocaml-prototype-2026-10-08` and it has a `macocaml-5.5.0` branch. No RFC for macros is open in ocaml/RFCs (§3.4's list). **Firmness:** established via `gh api`.
- **OxCaml.** OxCaml's `runtime_metaprogramming` extension has quotations `<[ e ]>` of type `<[t]> expr` and splices `$e`, evaluated at run time with the compiler as a library. Its pull requests run from the syntax (Jun and Jul 2025) through quotation evaluation (#4874, Oct 2025) and the extension flag (#5012, Nov 2025) to Beta (#5843, Apr 2026). The compiler's list of extensions has no macro entry, a code search of oxcaml/oxcaml for "MacoCaml" returns nothing, and no pull request title mentions macros. Jane Street's post of 6 Nov 2026 does not mention macros, MacoCaml, MetaOCaml or staging, and for the surface syntax of its kernels it says: "Future work on a ppx syntax extension will make it possible to rewrite the above simply as:". **Firmness:** established for what was searched. Whether OxCaml's quotations are meant as the base for compile-time macros is **not established**: I found no statement either way.

---

### 4. Tooling and installation

#### 4.1 Install command: the docs and the latest release disagree
The official Get OxCaml page and the opam-repository README *still* say:
```sh
opam update --all
opam switch create 5.2.0+ox --repos ox=git+https://github.com/oxcaml/opam-repository.git,default
eval $(opam env --switch 5.2.0+ox)
opam install -y ocamlformat merlin ocaml-lsp-server utop parallel core_unix
```
The overlay now also carries the 5.4-based compiler. The packages are `oxcaml-compiler.5.4.0-ox1`, `-ox2`, `-ox7` and `-ox9`, alongside `ocaml-variants.5.4.0+ox` ("OxCaml releases branched from OCaml 5.4"). The ox9 release (opam-repository PR #66, merged 6 Nov 2026) is installed, per the ox9 note, with:
```sh
opam switch create 5.4.0-ox9 oxcaml-compiler.5.4.0-ox9 \
  --repos ox=git+https://github.com/oxcaml/opam-repository.git,default
```
That note says there is no upgrade path from 5.2-based switches. The 5.2 line also continued with `oxcaml-compiler.5.2.0minus39` and `minus40`. There are no GitHub "releases" on oxcaml/oxcaml; versions live only in the opam overlay.
**Source:** [Get OxCaml](https://oxcaml.org/get-oxcaml/); [oxcaml/opam-repository README and packages/](https://github.com/oxcaml/opam-repository) (`gh api`, 28 Nov 2026; last commit 25 Nov 2026); [ox9 note](https://anil.recoil.org/notes/oxcaml-ox9-improvements).
**Firmness:** established for the package list. The ox9 command is a single-party report, consistent with the package metadata.

#### 4.2 Platforms
Supported: x86-64 and arm64 Linux, and **arm64 macOS** ("x86 macOS may still work"). Not supported: Windows (use WSL 2), musl distributions such as Alpine (glibc is required), other architectures. SIMD is not supported on ARM. Installing needs autoconf, and since 24 Nov 2026 rsync. The playground runs in GitHub Codespaces and "takes 30+ minutes" to initialise. OxCaml Labs (Cambridge) also builds Debian, Fedora, Homebrew and Arch packages (May 2026).
**Source:** [oxcaml README](https://github.com/oxcaml/oxcaml) ("The supported platforms are x86-64 and arm64 Linux; and arm64 macOS."); [Get OxCaml](https://oxcaml.org/get-oxcaml/); opam-repository commit "Add dependency on conf-rsync to oxcaml-compiler" (24 Nov 2026); [OxCaml Labs project page](https://anil.recoil.org/projects/oxcaml) (link to "Building OxCaml packages for Debian, Fedora, Homebrew and Arch", 17 May 2026; I did not open that post).
**Firmness:** established.

#### 4.3 Editor and tool support
The overlay ships forked tools:
- `merlin.5.6.1-504+ox` (the Jane Street fork lives at github.com/oxcaml/merlin)
- `ocaml-lsp-server.1.24.0+ox`
- `ocamlformat.0.29.0+ox`
- `utop.2.16.0+ox3`
- `dune.3.22.2+ox`
- an odoc fork

Upstream dune 3.22.0 (19 Mar 2026) added "full support for OxCaml's parameterised libraries". Upstream odoc 3.2.0 (1 May 2026) "adds OCaml 5.5.0 and OxCaml support". The oxcaml org on GitHub also hosts forks of `eio`, `mdx`, `utop`, `odoc`, `dune`, `merlin` and `ocaml-lsp`.
**Source:** [opam-repository packages](https://github.com/oxcaml/opam-repository/tree/main/packages); [OCaml Platform Newsletter Feb–May 2026](https://ocaml.org/news/platform-2026-05); `gh api orgs/oxcaml/repos`.
**Firmness:** established.

#### 4.4 Libraries
Jane Street publishes its libraries in two forms, one with extensions stripped for upstream OCaml and one for OxCaml. Non-erasable extensions make some libraries OxCaml-only. The OxCaml overlay holds about 600 packages, including `core`/`base`/`async` at `v0.18~preview.133.03+642`, `ppxlib.0.39.0+ox`, `eio.1.3+ox` and others. Patched `+ox` forks of third-party packages are pinned with "guard" packages so opam cannot resolve around them. The reason given is that "many existing packages fail to compile due to it requiring additional type annotations or eta-expansions".
**Source:** [Introducing OxCaml](https://blog.janestreet.com/introducing-oxcaml/) ("Not all extensions are erasable, so some libraries will be available only for OxCaml."); `gh api repos/oxcaml/opam-repository/contents/packages` (600 entries); [Updating to the OxCaml 5.2.0-minus39 opam packaging (8 Aug 2026)](https://anil.recoil.org/notes/oxcaml-opam-guards).
**Firmness:** established for the package list. The "many packages fail" statement is a single-party report, and I found no figure for the share of opam that builds.

#### 4.5 Rough edges reported
- Stripping OxCaml syntax back to plain OCaml (`ocamlformat --erase-jane-syntax`) needs build-system work and lags behind new features.
- `or_null` led to "long compiler errors about value inference failures".
- Unboxed records cannot be mutated inside boxed records.
- odoc support was in progress as of Feb 2026.
- The 2025 Hacker News thread reported flaky VS Code setup, which was about OCaml tooling in general.

**Source:** [httpz note (1 Feb 2026)](https://anil.recoil.org/notes/oxcaml-httpz); [HN thread "OxCaml – a set of extensions…" (13 Jun 2025, 313 points)](https://news.ycombinator.com/item?id=44268782).
**Firmness:** anecdote / single-party report.

---

### 5. Use outside Jane Street

- **OxCaml Labs, University of Cambridge** (group of Anil Madhavapeddy and others, from about Feb–Mar 2025). Projects:
  - `httpz`, a zero-allocation HTTP/1.1 parser that serves the group's website;
  - an OxCaml backend for the Raven numerical library (`nx-oxcaml`, by an Outreachy intern, "now merged upstream");
  - SIMD ports of Brotli, Zstd and Snappy;
  - an ONNX inference engine;
  - an MP3 codec;
  - geospatial pipelines.

  The Outreachy internships are "funded by Jane Street and Tarides". David Allsopp, who does the opam packaging, moved to Jane Street at the start of 2026.
  **Source:** [OxCaml Labs project page](https://anil.recoil.org/projects/oxcaml). **Firmness:** single-party report.
- **Meta**: Artem Pianykh (Meta) gives "JSON parsing in OxCaml: fast, but not too fast" at the OCaml Workshop 2026 (24 Aug 2026, Paris). It is a simdjson-style parser; the reported lesson is that the result stayed an OCaml program with OCaml trade-offs. **Source:** [OCaml Workshop 2026 schedule](https://ocaml.org/ocaml-workshop-2026/schedule). **Firmness:** established (that the talk was scheduled); the content is per the abstract.
- **Benchmarks by outsiders**: "Pi Day 2026: OCaml vs OxCaml" (Mark Elvers, 14 Mar 2026). A Gauss–Legendre kernel ran 1.44× faster with zero allocation per step, using `float#`, unboxed tuples, `let mutable` and `[@zero_alloc]`. **Source:** [tunbury.org](https://www.tunbury.org/2026/03/14/pi-day/). **Firmness:** anecdote.
- **Teaching**: "A Guided Tour through Oxidized OCaml", a tutorial at ICFP/SPLASH 2025 (Singapore) and again at **POPL 2026** (Rennes, 12 Jan 2026). Presenters came from Brown (Gavin Gray, Will Crichton, Shriram Krishnamurthi), Cambridge, IIT Madras/Tarides and Jane Street (Chris Casinghino, Richard Eisenberg). The materials are in `oxcaml/tutorial-icfp25`, whose Docker image used `5.2.0+ox`. **Source:** [POPL 2026 tutorial page](https://popl26.sigplan.org/details/POPL-2026-tutorials/11/A-Guided-Tour-through-Oxidized-OCaml); [tutorial-icfp25 README](https://github.com/oxcaml/tutorial-icfp25). **Firmness:** established.
- **Tarides** provides "platform support for working with and distributing OxCaml code" and upstreaming help. **Source:** [Tarides blog, 9 Jul 2025](https://tarides.com/blog/2025-07-09-introducing-jane-street-s-oxcaml-branch/). **Firmness:** single-party report.
- **Community survey**: the OCaml Users Survey 2026 added OxCaml as an answer option. **Source:** search snippet of the [survey feedback thread](https://discuss.ocaml.org/t/feedback-wanted-upcoming-ocaml-users-survey-2026-questions/17925); **could not verify** (I did not open the thread, and found no results published).

#### 5.1 AI / agents and OxCaml specifically
- **Jane Street (Yaron Minsky, 7 Jun 2026)**: "One of the things we've seen in our own programming in OxCaml is that agents benefit a ton from universal guarantees". The universal guarantees meant are type-level ones like data-race freedom. Jane Street's interest in formal methods is said to come "in large part" from seeing how valuable types are when programming with agents. The post also says "there's a big gap between the code that models generate, and code that you'd want to actually release". **Source:** [Formal methods and the future of programming](https://blog.janestreet.com/formal-methods-at-jane-street-index/). **Firmness:** established (a primary statement of the team's experience; no data given).
- **httpz (1 Feb 2026)**: the author "leaned heavily on Claude code to build out the majority of the parser". He wrote OxCaml-specific Claude skills by summarising the OxCaml sources and the ICFP tutorial, then checking that the examples compiled. He found the latest compiler errors "really descriptive", which helped the agent. **Source:** [httpz note](https://anil.recoil.org/notes/oxcaml-httpz). **Firmness:** anecdote.
- The OxCaml Labs page argues that OxCaml's extra type and kind information "helps constrain the runtime characteristics of AI-generated code". It links a Feb 2026 note on "adversarial approaches to teaching OxCaml to agents". When I opened [that note (2026w7)](https://anil.recoil.org/notes/2026w7), it contained no substantive account of the approach. The Dec 2025 "Advent of Agentic Humps" says only that help with "increasingly complex (but rewarding) code annotations such as modes and kinds" seems essential. **Firmness:** anecdote.
- Public Claude/Codex "skills" for OxCaml exist from several individuals (listed on skills.lc). One GitHub repo returned by search (`winterchill-trading/oxcaml-claude-skills`) answered **404** when I queried it. **Firmness:** could not verify.
- **Training-data scarcity for OxCaml**: I found **no** source measuring it. The OCaml Workshop 2025 talk "Three steps for OCaml to crest the AI humps" (Cambridge + Tarides) benchmarks OCaml, not OxCaml, in open-weight models. **Firmness:** could not verify (absence of evidence).

---

### 6. Papers and posts behind OxCaml

| Work | Authors | Venue / date | What it establishes | Opened? |
|---|---|---|---|---|
| [Oxidizing OCaml: Locality](https://blog.janestreet.com/oxidizing-ocaml-locality/) | Max Slater | Jane Street blog, 26 May 2023 | Tutorial on local/global modes for stack allocation and non-escaping APIs. Rust lifetimes are described as "a source of pervasive complexity". | yes |
| Oxidizing OCaml: Ownership | Max Slater | Jane Street blog, 2023 | Part 2 (uniqueness/linearity) | linked from Part 1, **not opened** |
| [Oxidizing OCaml: Data Race Freedom](https://blog.janestreet.com/oxidizing-ocaml-parallelism/) | Max Slater | Jane Street blog, 1 Sep 2023 | Contention/portability sketch. Says locks give "capabilities roughly equivalent to safe Rust". | yes |
| Oxidizing OCaml with Modal Memory Management ([PDF](https://homepages.inf.ed.ac.uk/slindley/papers/mode-inference.pdf), [DOI 10.1145/3674642](https://doi.org/10.1145/3674642)) | Anton Lorenzen, Leo White, Stephen Dolan, Richard A. Eisenberg, Sam Lindley | PACMPL 8 ICFP, Art. 253, Aug 2024 | Affinity, uniqueness and locality modes that are backward compatible and fully inferable, giving safe stack allocation and in-place update of immutable structures. | PDF yes (ACM page 403) |
| Data Race Freedom à la Mode ([PDF](https://iris-project.org/pdfs/2025-popl-drfcaml.pdf), DOI 10.1145/3704859) | Aïna Linn Georges, Benjamin Peters, Laila Elbeheiry, Leo White, Stephen Dolan, Richard A. Eisenberg, Chris Casinghino, François Pottier, Derek Dreyer | PACMPL 9 POPL, Art. 23, Jan 2025 | Contention and portability axes plus capsules and reader-writer locks give data-race freedom, proved sound in Iris/Rocq. | yes |
| Mode Crossing ([PDF](https://people.mpi-sws.org/~bpeters/papers/mode-crossing.pdf), DOI 10.1145/3828681) | Benjamin Peters, Jules Jacobs, Diana Kalinichenko, Liam Stevenson, Aspen Smith, Derek Dreyer, Richard A. Eisenberg | PACMPL 10 ICFP, Art. 283, Aug 2026 | Mode crossing and *modal kinds* (types declaring which axes they ignore), soundness in Rocq/Iris, a lattice-solver inference, and deployment numbers from Jane Street. | yes |
| Unboxed types for OCaml | Richard A. Eisenberg, Stephen Dolan, Leo White | ML Workshop 2022 ([listing](https://icfp22.sigplan.org/details/mlfamilyworkshop-2022-papers/13/Unboxed-types-for-OCaml)) | The layouts/kinds design for unboxed types | cited in the Mode Crossing bibliography; **not opened** |
| Unboxed types for OCaml (talk) | Stephen Dolan | Jane Street tech talk, 2019 | Early motivation for layouts | cited in Mode Crossing; **not opened** |

Not found: any 2025–2026 paper on modal effect types, capsule refinements, borrowing, or mode inference in OxCaml beyond the above. Related but not OxCaml: "Yarrow: Reconciling Effect Handlers and Region-Based Memory Management" ([arXiv:2607.15876](https://arxiv.org/abs/2607.15876), Mathiasen, Timany, Birkedal, Jul 2026) addresses regions plus effect handlers, the exact interaction OxCaml's yielding axis governs, but it does not mention OxCaml.
**Firmness:** established for the rows marked "yes".

---

### 7. Limits relative to Rust, and criticisms

#### 7.1 What the designers say Rust can do that OxCaml's modes cannot
The ICFP 2024 paper is explicit. Locality has only two levels, local to the current region or global, plus "outer-local". It cannot name a *particular* enclosing region. So a Rust-style arena that hands out values living exactly as long as some outer scope is not expressible. Rust's borrow checker is "more expressive than our system but requires heavier annotation". In return, higher-order functions that lend values to callbacks need higher-rank lifetimes in Rust but only rank-1, fully inferable types in OxCaml.
**Source:** [Lorenzen et al. 2024, §8.2–8.3](https://homepages.inf.ed.ac.uk/slindley/papers/mode-inference.pdf).
Quote: "[Rust lifetimes] can express patterns that our locality modes cannot: for instance, an arena allocator can allocate new values whose lifetime is a particular enclosing region, giving them a status between our local and global." Also: "Rust … has a sophisticated borrow-checker based on lifetime variables, which is more expressive than our system but requires heavier annotation. In particular, higher-order functions in Rust that pass newly borrowed values to their callbacks must have higher-rank types …, while in our system such functions have rank-1 types that can be fully inferred."
**Firmness:** established.

My summary of the concrete consequences, read from the docs above and **not stated in this form by the designers**:
- There are no lifetime parameters, so a function cannot return a reference *into* one of several arguments with a stated relation.
- There are no `&mut` borrows. `borrow_` lends only aliased + local (read-style) access and must sit in one of three syntactic positions.
- Mutation in OxCaml is ordinary aliased mutation under the GC. The data-race discipline restricts it across domains, not within one.
- Escape is checked per region, not per lifetime, and nested regions collapse to "local here" versus "outer-local".

**Firmness:** my inference; flag it as such in the essay.

#### 7.2 What OxCaml does that Rust does not, as the designers frame it
OxCaml starts from GC'd, freely aliased mutable state and adds restrictions opt-in. Rust starts from ownership and relaxes it with lifetimes and borrowing. Modes attach to values, not types. Mode crossing plays the role of Rust's `Send`/`Sync` marker traits, implemented through kinds because "OxCaml does not support traits or type classes".
**Source:** [Mode Crossing, §1 and footnote 2](https://people.mpi-sws.org/~bpeters/papers/mode-crossing.pdf).
Quote: "whereas Rust starts from an ownership-based type system (with rigid control over aliasing) and makes it more flexible through the use of lifetimes and borrowing, OxCaml starts from a very flexible language and supports more careful control over aliasing through the use of modal types."
**Firmness:** established.

#### 7.3 Annotation burden and complexity (critics and designers)
- **The designers themselves** call the pre-mode-crossing annotation burden "impractical in a large codebase", which is the motivation for the ICFP 2026 paper. **Source:** Mode Crossing §5. **Firmness:** established.
- **The templates doc** concedes that the mode and kind systems are "at present notably constrained in their capacity for polymorphism", hence code generation through `ppx_template` (`id` and `id__local`). **Firmness:** established.
- **"A Path Not Taken for OxCaml"** (joel.place, 24 Apr 2026; the author is not named on the page and I could not tell any affiliation). It argues that backward compatibility forced `nonportable` as the default, making adoption of parallelism feel like a language migration. It also says the nine-ish independent axes create a "combinatorial explosion" of states, and proposes a Rust-style "edition" with `portable` as the default. **Source:** [joel.place](https://joel.place/blog/path-not-taken/). **Firmness:** single-party report (opinion).
- **Hacker News (Jun 2025)**: the comments were mostly enthusiastic about unboxed types, SIMD and stack allocation, and argued about why Jane Street does not use Rust. A quoted Ron Minsky reply: "we get a lot of value out of having the bulk of our code in a single language". Per my fetch, annotation burden and error messages did not come up. **Source:** [HN 44268782](https://news.ycombinator.com/item?id=44268782). **Firmness:** anecdote.
- **Error messages**: the documentation shows mostly short, specific messages ("This value escapes its region", "This value is contended but expected to be uncontended", "This value is used as "unique" here, but it is being borrowed" with the borrow site and context). One outside user found them "really descriptive" for agents but hit long kind-inference errors with `or_null` (httpz note). **Firmness:** established that the messages are as quoted in the docs; their quality in practice is anecdote.

#### 7.4 Things I could not verify
- The exact compiler error for a `with_file`-style handle escaping (§2.2). No source shows it, and I did not compile.
- Whether `local_` produces a deprecation warning in 5.4.0-ox9. It is parsed as "legacy", but I did not find a warning.
- The share of the public opam ecosystem that builds under OxCaml.
- Any quantitative report of LLMs writing OxCaml (success rates, or training-data volume).
- Whether the oxcaml.org Get OxCaml page will switch its recommended switch from `5.2.0+ox` to the 5.4-based release. As of today it still says `5.2.0+ox`.
- Talks in 2025–2026 by Stephen Dolan, Leo White or Richard Eisenberg comparing modes with Rust borrowing directly. None found beyond the papers.

---

## 3. Rust set against OCaml and OxCaml

Conventions: every link below was opened during this research unless the entry says otherwise. "Measured by me" means I computed the figure today from a primary page or API. Opinion is kept apart from measurement.

---

### 1. What Rust guarantees statically that OCaml 5 does not

#### 1.1 Safe Rust rules out data races at compile time; it does not rule out race conditions or deadlocks
Safe Rust (through `Send`/`Sync` and the exclusivity of `&mut`) guarantees that no two threads access the same memory unsynchronized when one of them writes. Logic races and deadlocks are explicitly outside the guarantee.
**Source:** [The Rustonomicon, "Data Races and Race Conditions"](https://doc.rust-lang.org/nomicon/races.html) (living doc, read 28 Nov 2026). Quote: "Safe Rust guarantees an absence of data races … However Rust does not prevent general race conditions."
**Firmness:** established.

#### 1.2 OCaml 5 lets you write data races, but keeps them memory-safe and bounded in space and time
OCaml 5 lets you write data races. It guarantees that a racy program stays memory-safe (no crash, no type confusion), and that race-free parts of the program behave sequentially consistently (local DRF). A race cannot affect unrelated locations ("space") or earlier and later accesses ("time"). Racy code can still give results that no interleaving explains. A few operations (for example `Array.blit` on float arrays, some float field accesses on 32-bit, mixed-size `Bytes` accesses) are not memory-model compliant and can tear under races.
**Source:** [OCaml 5.3 manual, ch. "Memory model: The hard bits"](https://ocaml.org/manual/5.3/memorymodel.html). Quotes: "even for programs with data races, memory safety is preserved"; "The OCaml memory model is bounded both in space and time." The underlying paper is Dolan, Sivaramakrishnan, Madhavapeddy, ["Bounding Data Races in Space and Time", PLDI 2018](https://pldi18.sigplan.org/details/pldi-2018-papers/15/Bounding-Data-Races-in-Space-and-Time) (talk 20 June 2018). I opened only the program page and the Cambridge repository record, not the PDF.
**Firmness:** established.

#### 1.3 OCaml's answer to races is a dynamic tool: ThreadSanitizer
OCaml has had official ThreadSanitizer support since OCaml 5.2 (May 2024). It finds races at run time on the executions you actually run, not statically.
**Source:** [OCaml 5.4 manual, "Runtime detection of data races with ThreadSanitizer"](https://ocaml.org/manual/5.4/tsan.html); [OCaml 5.2.0 release notes](https://ocaml.org/changelog/2024-05-13-ocaml-520) (13 May 2024).
**Firmness:** established.

#### 1.4 Memory safety without a GC; ownership-tracked resources; but leaks and skipped destructors count as "safe"
Rust frees memory and other resources deterministically through ownership and `Drop` (RAII), and lifetimes stop a reference from outliving what it borrows. It does **not** guarantee that destructors run: `mem::forget` and `Rc` cycles are safe code. So Rust's resource typing is affine, not linear.
**Source:** [`std::mem::forget` docs](https://doc.rust-lang.org/std/mem/fn.forget.html). Quote: "Rust's safety guarantees do not include a guarantee that destructors will always run. For example, a program can create a reference cycle using `Rc`…"
**Firmness:** established.

#### 1.5 Rust in the Linux kernel: no longer experimental (decision Dec 2025, merged for Linux 7.0)
At the 2025 Kernel Maintainer Summit in Tokyo, the kernel developers decided that Rust in Linux is no longer an experiment. Miguel Ojeda: "the experiment is done, i.e. Rust is here to stay". He added that Rust does not yet cover every configuration, architecture and toolchain. Android 16 devices on the 6.12 kernel ship a Rust ashmem allocator. Dave Airlie (DRM maintainer) said DRM was about a year from requiring Rust for new drivers. Christoph Hellwig's objection on maintainability is on record.
**Source:** [DevClass, 15 Dec 2025](https://devclass.com/2025/12/15/rust-boosted-by-permanent-adoption-for-linux-kernel-code/). The Phoronix article on the Linux 7.0 merge ([link](https://phoronix.com/news/linux-7.0-rust)) returned HTTP 403, so I could not open it. The claim that the experimental label was dropped in the 7.0 merge window (Feb 2026; 7.0 released Apr 2026) rests on search snippets only.
**Firmness:** single-party report (trade press quoting named maintainers). The 7.0 merge detail: could not verify directly.

#### 1.6 Android: memory-safety bugs below 20 % of vulnerabilities; Rust density about 1000× lower
Google's Android team reports that memory-safety bugs fell below 20 % of Android vulnerabilities in 2025 for the first time. Their estimate of Rust's memory-safety vulnerability density is 0.2 per million lines, against roughly 1,000 per MLOC for C/C++. They also report a ~4× lower rollback rate for medium and large Rust changes, ~25 % less review time, and about 4 % of Rust code inside `unsafe`. They nearly shipped their first Rust memory-safety bug, a linear buffer overflow in CrabbyAVIF (CVE-2025-48530).
**Source:** [Jeff Vander Stoep, "Rust in Android: move fast and fix things", Google, 13 Nov 2025](https://blog.google/security/rust-in-android-move-fast-fix-things/).
**Firmness:** single-party report (company-measured, not independently audited).

#### 1.7 Safety-critical qualification exists for Rust; nothing comparable for OCaml
Ferrocene (Ferrous Systems' downstream of rustc) is TÜV SÜD-qualified for ISO 26262 (ASIL D), IEC 61508 (SIL 3) and IEC 62304 (Class C). A subset of `core` is certified to IEC 61508 SIL 2 and ISO 26262 ASIL B. Ferrocene 26.05.0 tracks Rust 1.93–1.95. Ferrocene's GitHub page says SIL 4, which conflicts with the vendor blog's SIL 3; I report the blog.
**Source:** [Ferrocene 26.05.0 release post, 28 Jul 2026](https://ferrous-systems.com/blog/ferrocene-26-05-0/).
**Firmness:** established (vendor primary source for a certification claim). I found no qualified OCaml toolchain, but did not search exhaustively.

---

### 2. What OCaml has that Rust lacks or makes costly

#### 2.1 Sharing and cyclic structures: free in OCaml, a design problem in Rust
With a GC, sharing immutable subtrees, persistent maps, parent pointers and graphs needs no annotation. In Rust you have three options. `Rc<RefCell<…>>` with `Weak` back-pointers moves the borrow checks to run time. An arena with indices is simple, but nothing stops a stale handle and memory is not reclaimed unless you write a free list or "a full-fledged garbage collector for the nodes". Raw pointers bring back C's bugs. Bendersky found the raw-pointer version "required significantly less mental burden" than `Rc/RefCell`.
**Source:** [Eli Bendersky, "Rust data structures with circular references", 12 Nov 2021](https://eli.thegreenplace.net/2021/rust-data-structures-with-circular-references/); [Learn Rust With Entirely Too Many Linked Lists](https://rust-unofficial.github.io/too-many-lists/) (the canonical text on why a doubly linked list is hard in safe Rust).
**Firmness:** established as a description of the language. The burden comparisons are anecdote, from one named engineer.

#### 2.2 Persistent collections in Rust exist as a library, with a cost
The `im` crate (15.1.0, 4 Oct 2026) gives structurally shared persistent collections over `Arc`. Its docs say `OrdMap` runs roughly 2–3× slower than std on basic operations. The `Rc`-based `im-rc` is about 20–25 % faster but not `Send`/`Sync`. In OCaml, `Map`/`Set` in the stdlib are persistent by default.
**Source:** [docs.rs/im](https://docs.rs/im/latest/im/).
**Firmness:** established (the crate's own claims).

#### 2.3 Garbage collection measurably makes Rust easier: a randomized controlled trial
Coblenz, Mazurek and Hicks ran an RCT (ICSE 2022) with students from a 633-person course (428 provided data). Students given Bronze, an opt-in GC library for Rust, were more likely to finish a task with complex aliasing in the allotted time. Those who finished with Bronze took about a third as long (≈4 h vs ≈12 h). Their surveys name ownership, borrowing and lifetimes as the main difficulty. This is the closest thing to a controlled measurement of the "GC vs ownership" annotation cost.
**Source:** [arXiv 2110.01098, "Garbage Collection Makes Rust Easier to Use"](https://arxiv.org/abs/2110.01098) (v2 15 Feb 2022; ICSE '22).
**Firmness:** established (peer-reviewed RCT; student population).

#### 2.4 Effect handlers vs `async`
OCaml 5 has native effect handlers. Generators, async/await and lightweight threads are libraries on top of them, so a function does not change type or "colour" when it suspends. The implementation costs a mean 1 % on a macro-benchmark suite that does not use handlers. OCaml 5.3 added dedicated `effect` syntax for deep handlers. Rust's `async fn` returns a `Future`, which colours callers. The Rust project says the colouring problem has no good solution yet.
**Source:** [Sivaramakrishnan et al., "Retrofitting Effect Handlers onto OCaml", arXiv 2104.00250 / PLDI 2021](https://arxiv.org/abs/2104.00250); [OCaml 5.3.0 changelog, 8 Jan 2025](https://ocaml.org/changelog/2025-01-08-ocaml-530); [OCaml manual, effects](https://ocaml.org/manual/5.4/effects.html); on Rust: [Rust blog, "What we heard about Rust's challenges", 20 Mar 2026](https://blog.rust-lang.org/2026/03/20/rust-challenges) (async issues persist for experienced users; colouring unresolved).
**Firmness:** established. Caveat: OCaml effects are untyped (an unhandled effect is a runtime error). The PLDI paper does not use the word "colouring"; that framing is mine.

#### 2.5 Modules and functors, polymorphic variants, GADTs, higher kinds
OCaml has ML modules with functors (modules parameterised by modules), first-class modules, polymorphic variants and GADTs, all documented in the manual. Rust's traits are the abstraction mechanism. Rust stabilised generic associated types (GATs) in 1.65 (Nov 2022), which cover some higher-kinded patterns, but Rust has no GADTs and no general higher-kinded types. I found no 2025–2026 RFC or project goal adding GADTs.
**Source:** OCaml manual: [GADTs](https://ocaml.org/manual/5.4/gadts-tutorial.html), [polymorphic variants](https://ocaml.org/manual/5.4/polyvariant.html), [modules](https://ocaml.org/manual/5.4/moduleexamples.html); [Rust 1.65.0 announcement (GATs), 3 Nov 2022](https://blog.rust-lang.org/2022/11/03/Rust-1.65.0/).
**Firmness:** established for what exists. "No GADT proposal in flight" is an absence claim, so: could not verify exhaustively.

#### 2.6 Guaranteed tail calls: OCaml has them; Rust's `become` is still unstable and aims for 2027
`explicit_tail_calls` (`become`) is unstable. The 2026 project goal says it and `loop_match` "are unstable, and still require substantial work". Remaining blockers are portability (wasm needs the `tail-call` feature; powerpc elf1 cannot tail-call across objects), lang-team decisions, and LLVM work. The goal's authors say they are "lining things up to hopefully stabilize in 2027" (per their blog; snippet only, see below). OCaml compiles tail calls as jumps.
**Source:** [Rust project goal 2026, "tail-call-loop-match"](https://goals.rust-lang.org/2026/tail-call-loop-match.html); [Unstable book: explicit_tail_calls](https://doc.rust-lang.org/unstable-book/language-features/explicit-tail-calls.html). I did not open the Trifecta Tech blog post with the 2027 quote ([link](https://trifectatech.org/blog/tail-calls-project-goal/)); it comes from a search snippet.
**Firmness:** established (unstable status). The 2027 target: single-party report, not opened.

#### 2.7 Compile times: Rust's top complaint; no credible head-to-head OCaml vs Rust measurement found
- I found **no credible measured comparison** of OCaml and Rust compile times on the same project. The only number I found compares building the two *toolchains* (OCaml 3 min 30 s vs Rust 3 h 30 min including LLVM), in a forum comment. It is not meaningful for application builds.
- Rust Compiler Performance Survey 2025 (>3,700 respondents, results 10 Sep 2025): mean satisfaction 6/10. About 45 % of respondents who stopped using Rust cited compile times as at least one reason. 55 % wait more than 10 s for a rebuild. Incremental rebuilds are the top pain point. **Source:** [Rust blog](https://blog.rust-lang.org/2025/09/10/rust-compiler-performance-survey-2025-results). **Firmness:** established (survey, self-selected).
- 2025 State of Rust Survey (7,156 completed responses, run 17 Nov–17 Dec 2025, published 2 Mar 2026): "resource usage (slow compile times and storage usage) is still up there". The post gives no percentage. **Source:** [Rust blog, 2 Mar 2026](https://blog.rust-lang.org/2026/03/02/2025-State-Of-Rust-Survey-results). In the 2024 survey, slow compilation topped the list of factors limiting productivity ([Rust blog, 13 Feb 2025](https://blog.rust-lang.org/2025/02/13/2024-State-Of-Rust-Survey-results/)). **Firmness:** established.
- Improvements, 2025–2026:
  - LLD is the default linker on `x86_64-unknown-linux-gnu` since Rust 1.90 ([Rust 1.90.0, 18 Sep 2025](https://blog.rust-lang.org/2025/09/18/Rust-1.90.0/)).
  - The **parallel front end** has been on by default on nightly since nightly-2026-11-14; stable is still sequential. Measured mean wall-time changes for single-crate from-scratch builds, 2 threads: check −22 %, debug −14 %, opt −12.5 %. With 8 threads: check −44 %, debug −36 %, opt −28 %. Incremental gains are only 3–5 %, and the gains shrink when Cargo or LLVM already keep the cores busy ([Rust blog, 16 Nov 2026](https://blog.rust-lang.org/2026/11/16/enabling-parallel-frontend-on-nightly/)).
  - The Cranelift backend is still a nightly-only preview component (search snippet of its README; not independently opened).
  - The `wild` linker is mentioned only as a long-term option, not a default (compiler-performance survey post above).
  **Firmness:** established (project-measured).
- Opinion on the OCaml side: Yaron Minsky, as relayed by an HN commenter quoting his tweet, said "the compile times are long" and "the type discipline is quite complicated", and "Rust is great, but we get a lot of value out of having the bulk of our code in a single language." **Source:** [HN thread "OxCaml – a set of extensions…" (mirror)](https://hn.svelte.dev/item/44268782) (June 2025). **Firmness:** anecdote (second-hand relay; I did not see the original tweet).

---

### 3. OxCaml: what it adds toward Rust's guarantees, and what stays different

#### 3.1 What OxCaml is and promises
OxCaml is Jane Street's production compiler and lab, announced by Leo White on 14 June 2025. It adds static data-race freedom ("Fearless concurrency"), control of memory layout and SIMD, control of allocation ("reducing GC pressure"), and quality-of-life features (polymorphic parameters, include functor, labeled tuples, immutable arrays). It "makes no promises of stability or backwards compatibility for its extensions (though it does remain backwards compatible with OCaml)". Jane Street hopes to upstream pieces over time. The repo is now `oxcaml/oxcaml` (formerly `ocaml-flambda/flambda-backend`) and is active as of today.
**Source:** [Jane Street, "Introducing OxCaml", 14 Jun 2025](https://blog.janestreet.com/introducing-oxcaml/); [oxcaml.org](https://oxcaml.org/); GitHub API for `oxcaml/oxcaml` (pushed 28 Nov 2026).
**Firmness:** established.

#### 3.2 Modes compared with Rust's ownership and lifetimes, in Jane Street's own words
- **Locality** asks only whether a value escapes its region, so locally allocated values can live on the stack. Max Slater (May 2023) contrasts this with Rust: "In Rust, reference types are parameterized over specific regions represented by lifetime variables". He calls lifetime variables "a source of pervasive complexity", and says locality leaves type inference unaffected. [Oxidizing OCaml: Locality](https://blog.janestreet.com/oxidizing-ocaml-locality/).
- **Uniqueness/linearity.** "OCaml's uniqueness mode mirrors a similar concept in Rust, where values are unique by default." The analogy runs: unique ≈ Rust value, exclusive ≈ `&mut`, shared ≈ `&`. It is opt-in, with `shared` as the default. "uniqueness isn't a strict necessity, since the garbage collector can handle cyclic lifetimes arising from unrestricted mutability." [Oxidizing OCaml: Ownership, 21 Jun 2023](https://blog.janestreet.com/oxidizing-ocaml-ownership/).
- **Data-race freedom (portability/contention).** Slater calls Rust "comparatively stricter": in Rust "data races are unrepresentable", but Rust's ownership "results in complicated code, especially in the presence of concurrency". Code using OxCaml's capsule and mutex APIs that compiles is statically race-free. [Oxidizing OCaml: Data Race Freedom, 1 Sep 2023](https://blog.janestreet.com/oxidizing-ocaml-parallelism/). The formal treatment is Georges, Peters, Elbeheiry, White, Dolan, Eisenberg, ["Data Race Freedom à la Mode", POPL 2025](https://popl25.sigplan.org/details/POPL-2025-popl-research-papers/23/Data-Race-Freedom-la-Mode). Compared with Rust: OxCaml's portability is a mode on values, whereas Rust's `Send`/`Sync` are traits on types (see 3.4).
- **Caveat:** the 2023 posts say "only a slice of the features described in this series are currently implemented". I did not establish which axes are complete in today's OxCaml.
**Firmness:** established (primary design documents). Completeness of the implementation as of Nov 2026: could not verify.

#### 3.3 What remains different
OxCaml still has a GC and a runtime. Every annotation is opt-in, and unannotated code behaves like OCaml. Rust's ownership is pervasive and there is no runtime. Even OxCaml advocates concede the runtime rules out some embedded uses: "OxCaml still requires a runtime, so it's not suitable for some applications, like embedded systems" (noelwelsh). The strongest pro-OxCaml line comes from avsm: "having a GC by default, with the ability to reduce heap allocations" through type annotations. The post author adds: "Rust would work too, but I actively want a GC by default with the option to turn it off on the hot path." The strongest pro-Rust lines: "Today there is little reason not to use Rust and it can cover both the processing side and the payload software"; "Rust is clearly well positioned for deeply embedded work". kcsrk claims agents write OxCaml well because "strong types and modes" act as "testable oracles".
**Source:** [HN thread "O(x)Caml in Space" (mirror)](https://hn.svelte.dev/item/48147058), about the [Borealis post, 14 May 2026](https://gazagnaire.org/blog/2026-05-14-borealis.html).
**Firmness:** opinion from named commenters (anecdote). The usernames avsm and kcsrk are well-known OCaml maintainers, but I did not verify identities.

#### 3.4 A critique from the OCaml side of OxCaml's compatibility choice
An April 2026 essay argues that OxCaml's promise to accept every OCaml program forced defaults that make all legacy code non-thread-safe, and spreads the cost through the ecosystem. It proposes a successor language with portability by default. On Rust: "Portability can be thought of as analogous to Rust's `Send` and `Sync` traits… in OCaml this is a property of values". It also says the portability-related modes "look more like what Rust might put in a trait".
**Source:** ["A Path Not Taken for OxCaml", joel.place, 24 Apr 2026](https://joel.place/blog/path-not-taken/). No byline; the author's affiliation is not stated.
**Firmness:** opinion (single author).

#### 3.5 Rust-side criticism of OxCaml
In the June 2025 HN thread, one commenter (zozbot234) argues that Rust "will probably become usable with custom tracing GCs" well "before this effort reaches genuine feature parity with Rust". Another (leoh) calls it "imprudent" for Jane Street not to use Rust for critical sections. I found no long-form Rust-community critique of OxCaml.
**Source:** [HN mirror 44268782](https://hn.svelte.dev/item/44268782).
**Firmness:** anecdote.

---

### 4. Performance

#### 4.1 Benchmarks Game: Rust beats OCaml on every task, usually by 2–8× in elapsed time; caveats are large
The site has **no direct OCaml-vs-Rust page**, so I compared the two through their pages against C clang (version 25.03; Rust page built with LLVM 19.1.5; OCaml programs built with OCaml 5.1.1). Fastest program per language, elapsed seconds on a 4-core machine (measured by me from the pages):

| benchmark | OCaml | Rust | note |
|---|---|---|---|
| binary-trees (allocation-heavy) | 3.55 s (cpu 10.4 s, 868 MB) | 1.07 s (cpu 3.9 s, 139 MB) | the Rust program uses the `bumpalo` arena + `rayon` |
| n-body | 6.95 | 3.46 (unflagged) / 2.19 (flagged SIMD) | OCaml single-threaded |
| spectral-norm | 5.34 | 0.72 | Rust multi-threaded (cpu 2.85 s) |
| fannkuch-redux | 8.84 | 6.94 (unflagged) | |
| mandelbrot | 7.60 | 0.95 | |
| pidigits | 2.77 | 0.71 | both bind GMP |
| fasta | 3.37 | 0.94 (unflagged) | |
| k-nucleotide | 16.17 | 2.57 | |

Caveats: these are microbenchmarks, and the site itself warns about this. Elapsed time rewards multicore programs, and many OCaml entries are single-threaded or predate OCaml 5 domains. The flagged (*) programs use hand-written SIMD or `unsafe`. The allocation-heavy entry is won by Rust using an arena, the very workaround from §2.1. No OxCaml entries exist.
**Source:** [C clang vs OCaml](https://benchmarksgame-team.pages.debian.net/benchmarksgame/fastest/clang-ocaml.html); [Rust vs C clang](https://benchmarksgame-team.pages.debian.net/benchmarksgame/fastest/rust.html); [binary-trees Rust #5 source](https://benchmarksgame-team.pages.debian.net/benchmarksgame/program/binarytrees-rust-5.html).
**Firmness:** established (measured), with the caveats above.

#### 4.2 GC tail latency: the Discord story (Go, not OCaml)
Discord's Read States service, written in Go, had latency spikes every few minutes. The cause was Go's GC scanning a large LRU cache ("Go will force a garbage collection run every 2 minutes at minimum"). The Rust port "had no latency spikes". This is evidence about a tracing GC under a large live heap, not about OCaml's generational, incremental GC.
**Source:** [Jesse Howarth, Discord, 4 Feb 2020](https://discord.com/blog/why-discord-is-switching-from-go-to-rust).
**Firmness:** single-party report.

#### 4.3 OxCaml stack allocation: a measured jitter win (one author, laptop)
On CCSDS space-packet header dispatch (Apple M5 Max), p99.9 latency fell from 29 ns (stock OCaml 5.3.0) to 9 ns (OxCaml with stack allocation). Minor GCs over 25 M packets fell from 394 to 0. Throughput was "comparable", so the gain is in jitter, not speed.
**Source:** [Thomas Gazagnaire, "Borealis", 14 May 2026](https://gazagnaire.org/blog/2026-05-14-borealis.html).
**Firmness:** single-party report (measured by the author, not independently reproduced). I found **no Jane Street-published numbers** for OxCaml unboxed types or stack allocation. Their posts and talks describe the benefits qualitatively (could not verify any official figures).

#### 4.4 Allocation-heavy symbolic workloads
I found no credible 2025–2026 measured comparison of OCaml vs Rust on compilers, provers or interpreters with equal engineering effort. The Pyre→Pyrefly speedup (§5.2) confounds language with architecture: the Pyre team itself attributes Pyre's slowness to its fork-join design. Thume's 2019 comparison of student compiler projects measures code size, not speed.
**Firmness:** could not verify (absence).

---

### 5. Migration and choice reports

#### 5.1 Rust's first compiler was written in OCaml
**Source:** [rustc-dev-guide, Bootstrapping](https://rustc-dev-guide.rust-lang.org/building/bootstrapping/intro.html). Quote: the original compiler was "written in OCaml" and "it was abandoned long ago".
**Firmness:** established.

#### 5.2 Meta: Pyre (OCaml) → Pyrefly (Rust), 2025
Pyrefly is a ground-up rewrite that "doesn't share any core type checking code with Pyre". The team wanted a safe, cross-platform language that compiles to WebAssembly. They shortlisted Rust and Go, and chose Rust because "our team at Meta had more experience with Rust" ([Pyrefly FAQ](https://pyrefly.org/en/docs/pyrefly-faq/)). Their retrospective cites three reasons. First, "OCaml's ecosystem has historically struggled with Windows". Second, pre-OCaml-5 parallelism meant fork-plus-IPC through string-to-string shared-memory tables. Third, "Switching to Rust also allowed us to grow our community of contributors much faster than if we had continued with OCaml." They looked at OCaml 5's multicore but concluded it could not fix the platform issues ([Danny Yang, Jia Chen, Steven Troxler, "Lessons from Pyre", 18 Mar 2026](https://pyrefly.org/blog/lessons-from-pyre/)).
**Firmness:** single-party report (primary, named engineers).

#### 5.3 Meta's Flow (JavaScript type checker) is now a Rust codebase
Flow's README now says: "Flow is written in Rust. GitHub CI builds Flow from the `rust_port` workspace with nightly Rust." GitHub's language statistics for `meta/flow` list no OCaml at all (Rust ≈73 %, JavaScript ≈25 %; measured by me today). The `rust_port` directory's history starts in 2026. I found **no announcement or stated reasons** for the port.
**Source:** [meta/flow README](https://github.com/meta/flow) (read via GitHub API, 28 Nov 2026).
**Firmness:** established that it happened. Reasons: could not verify.
*Checked here* with the GitHub API on 28 Nov 2026: the repository's languages are Rust 24.7 MB, JavaScript 8.4 MB and no OCaml; `rust_port` has no commit before 1 Feb 2026 and 2,138 commits since; a commit of 19 Jun 2026, "[flow] Remove most of ocaml code from github (#9444)", says the OCaml was moved "to internal only directories to keep it for internal projects that haven't been migrated to rust port yet."

#### 5.4 Hack/HHVM: mixed OCaml and Rust
The `facebook/hhvm` repo is ≈12.6 % OCaml and ≈8.9 % Rust by GitHub's byte count (measured by me). Meta's `ocamlrep` bridge exists so that Hack's OCaml type checker can call Rust. I found no official write-up on the reasons.
**Firmness:** established (repo stats). Narrative: could not verify.

#### 5.5 Projects that stay with OCaml
Rocq's repo is still ≈73 % OCaml (measured by me today). The brief's suggestion that **Rocq moved to Rust is not supported**. Semgrep's core is still OCaml (the repo's C share is mostly generated parsers; that is my inference). Mina has an additional Rust node implementation (`o1-labs/mina-rust`, ≈78 % Rust) beside the OCaml reference node. I did not open a write-up on why.
**Firmness:** established (repo stats). Motivations: could not verify.

#### 5.6 Dark: left OCaml in 2020 (for F#, not Rust)
Paul Biggar cited missing libraries (Unicode, GCP SDK, a trusted crypto library), poor docs and error messages, Lwt, and tool sprawl (opam/dune/esy). He praised OCaml's types, sum types and Jane Street's libraries. This is old (2 Nov 2020), and several complaints (multicore, Windows MSVC) have since been addressed.
**Source:** [Leaving OCaml, Darklang blog](https://blog.darklang.com/leaving-ocaml/).
**Firmness:** single-party report, dated.

#### 5.7 Rust → OCaml
I found no notable 2025–2026 project that moved from Rust to OCaml. The closest is the Borealis space payload, which chose OxCaml with Rust as the acknowledged alternative (§3.3).
**Firmness:** could not verify (absence).

---

### 6. Ecosystem, tooling, stability, platforms

#### 6.1 Package counts (measured today)
- crates.io: **390,199 crates**; 587.4 billion all-time downloads (from `https://crates.io/api/v1/summary`, 28 Nov 2026).
- opam: about **4,750 distinct package names** (my count of package links on [opam.ocaml.org/packages](https://opam.ocaml.org/packages/), 28 Nov 2026; approximate).
- A ratio of roughly 80:1. crates.io holds many tiny or abandoned crates, so the ratio overstates the gap in useful libraries.
**Firmness:** established (measured by me). The opam number is ±1 %.

#### 6.2 Build tools: cargo vs dune + opam; dune package management still experimental
Dune package management is still being matured "beyond its experimental status". Its milestone lists Windows support, cross-compilation, vendoring and opam-ci integration as upcoming work (Tarides post, April 2026). Cargo has been the single standard tool since 1.0.
**Source:** [OCaml Discuss, "Dune Package Management Updates"](https://discuss.ocaml.org/t/dune-package-management-updates/18023) — I saw this through search snippets only and did not open it.
**Firmness:** could not verify directly (snippet only).

#### 6.3 Stability: Rust editions vs OCaml/OxCaml
Rust promises "stability without stagnation" from 1.0 (May 2015). Breaking changes go into opt-in editions, and "crates in one edition **must** seamlessly interoperate with those compiled with other editions" ([Edition Guide](https://doc.rust-lang.org/edition-guide/editions/index.html)). Rust 2024 shipped with 1.85 on 20 Feb 2025 ([announcement](https://blog.rust-lang.org/2025/02/20/Rust-1.85.0/)). Rust does make small breaking changes outside editions: 1.100.0 (12 Nov 2026) changed never-type fallback from `()` to `!` in editions 2015–2021 and called it rarely noticeable ([Rust 1.100.0](https://blog.rust-lang.org/2026/11/12/Rust-1.100.0/)). OCaml: 5.3.0's new `effect` keyword "can break existing code", with a `-keywords` flag as the escape hatch ([5.3.0 changelog](https://ocaml.org/changelog/2025-01-08-ocaml-530)). OxCaml explicitly promises no stability for its extensions (§3.1). Current versions: Rust 1.100.1 (27 Nov 2026); OCaml 5.5.2 (23 Oct 2026) ([OCaml releases](https://ocaml.org/releases)).
**Firmness:** established.

#### 6.4 Platforms: Windows, WebAssembly
- Rust Tier 1 with host tools: aarch64-apple-darwin, aarch64-pc-windows-msvc, aarch64-unknown-linux-gnu, i686-unknown-linux-gnu, x86_64-pc-windows-gnu, x86_64-pc-windows-msvc, x86_64-unknown-linux-gnu. There are about 110 Tier 2 targets, and wasm32 targets are Tier 2 ([rustc platform support](https://doc.rust-lang.org/rustc/platform-support.html)). Rust demoted the i686 Windows targets to std-only on 2 Oct 2026 (blog title seen in the feed; post not opened).
- OCaml: the MSVC port was restored in 5.3.0 ("It is now possible to use the MSVC toolchain on Windows"), but not native 32-bit ([5.3.0 changelog](https://ocaml.org/changelog/2025-01-08-ocaml-530)). Windows friction was still the first reason Meta gave for leaving OCaml in 2026 (§5.2).
- OCaml WebAssembly: wasm_of_ocaml (first public release Feb 2025) compiles to WasmGC with "Full OCaml language support, including the standard library and OCaml 5 effects" and "limited support for Domains". OCaml.org recommends it for most Wasm projects ([ocaml.org Wasm target](https://ocaml.org/tools/wasm-target)).
**Firmness:** established.

#### 6.5 Usage and "admired" figures
Stack Overflow Developer Survey 2025: Rust was used by 14.8 % of all respondents (14.5 % of professionals); OCaml by 1.2 % (0.9 %) ([SO 2025 Technology](https://survey.stackoverflow.co/2025/technology/)). The "admired" percentages sit in a part of the page my fetcher could not reach. Rust being the most-admired language again in 2025 comes from search snippets only, so **could not verify** the number. Rust's 2024 survey reports 38 % of respondents using Rust for most of their work coding (up from 34 %) and 45 % whose organisation makes non-trivial use ([2024 results](https://blog.rust-lang.org/2025/02/13/2024-State-Of-Rust-Survey-results/)). The JetBrains State of Rust 2025 post returned HTTP 403.
**Firmness:** established for the usage figures; could not verify the admired figures.

---

### 7. Annotation burden and learning curve

#### 7.1 The Rust project's own interviews (2026): the borrow checker is a beginner's wall, async stays hard
About 70 interviews (plus ~5,500 survey responses the team had not yet analysed). Beginners struggle with borrow checking and "basically completely ignore async while learning". Experts "don't really complain about the borrow checker anymore", but async problems persist. No one called compile times a current blocker, though GUI developers named them their biggest issue. The post notes that an earlier version had been retracted because its first draft was LLM-written.
**Source:** [Jack Huey for the Vision Doc group, Rust blog, 20 Mar 2026](https://blog.rust-lang.org/2026/03/20/rust-challenges).
**Firmness:** established (qualitative, project-run).

#### 7.2 Controlled and survey evidence
- The Bronze RCT (§2.3): measured.
- Ferdowsi's survey of the usability literature (Jan 2023): ownership and lifetime rules "come with a steep learning curve and have been repeatedly cited as a barrier to adopting Rust". [arXiv 2301.02308](https://arxiv.org/pdf/2301.02308).
- 2024 State of Rust: 53 % consider themselves productive (up from 47 %); 20 % can write only simple programs ([link](https://blog.rust-lang.org/2025/02/13/2024-State-Of-Rust-Survey-results/)).
- The 2025 survey post gives no difficulty percentages; the most-wanted features are "generic const expressions" and "improved trait methods" ([link](https://blog.rust-lang.org/2026/03/02/2025-State-Of-Rust-Survey-results)).
**Firmness:** established (with self-selection caveats).

#### 7.3 "Just clone it / `Arc<Mutex<_>>`"
I found no study quantifying the clone/`Arc<Mutex>` escape hatch. Bendersky's piece (§2.1) and the `im` docs (§2.2) document the costs qualitatively.
**Firmness:** could not verify (no measurement found).

#### 7.4 OCaml learning curve
I found no comparable controlled study for OCaml. The available evidence is complaint reports (Dark 2020, §5.6, on docs and errors; Pyre, §5.2, on the contributor pool).
**Firmness:** anecdote / single-party.

---

### 8. Verification tools

All activity dates are from the GitHub API on 28 Nov 2026 (`pushed_at`). Stars give a rough size of community.

**Kani (AWS; bounded model checking via CBMC).** It checks a set of safety properties "with no user annotation", and with contracts it can upgrade to functional correctness. It runs in production CI with "over 16,000 harnesses verified per code change" in the std-verification campaign (ASE 2026 industry track). Latest release 0.68.0 (16 Sep 2026); 3.8k stars. [Delmas et al., arXiv 2607.01504, 1 Jul 2026](https://arxiv.org/abs/2607.01504). *Established.*

**Verify-the-Rust-std challenge.** Accepted tools are Flux, ESBMC, Kani, KMIR and VeriFast. By my count the README table has 29 challenges, 10 resolved ([model-checking/verify-rust-std](https://github.com/model-checking/verify-rust-std), read today). An Oct 2025 snapshot found 361 of 9,078 unsafe functions or safe abstractions in `core` annotated with Kani contracts (3.98 %). Its conclusion: "the standard library is still far off from complete verification, even from a safety standpoint". [Le Blanc & Lam, VSTTE 2025, arXiv 2510.01072](https://arxiv.org/html/2510.01072v2). The Rust Foundation hosts the effort, but the Rust project does not formally endorse it (search snippet of the project book; not opened). *Established, except that last point.*

**Verus (SMT-based, ghost code in Rust syntax).** It is the most-used Rust verifier for systems research. Verus-verified systems include:
- **Atmosphere** microkernel (SOSP 2025): 6K lines of executable code, < 2.5 person-years, proof-to-code ratio 3.32:1, verifies in < 20 s on a laptop ([paper PDF](https://mars-research.github.io/doc/2025-sosp-atmo.pdf)).
- **CortenMM** (SOSP 2025 Best Paper), **Anvil** and **VeriSMo** (OSDI 2024 Best Papers), **Vest**, **Verdict** and **OwlC** (USENIX Security 2025), and Asterinas OSTD (`vostd`).

The 2025–2026 entries on the Verus publications page are dominated by AI proof generation, for example AutoVerus, AlphaVerus, RAG-Verus, VeriStruct, ExVerus and VeruSAGE ([Verus publications and projects](https://verus-lang.github.io/verus/publications-and-projects)). Other papers: VerusBelt (PLDI 2026) formalises Verus's foundations, and a 2026 CMU MS thesis formalises a piece of its translation in Lean 4. 4.0k stars; active today. *Established.*
- **AutoVerus** (OOPSLA 2025): LLM agents produce correct proofs for "more than 90%" of 150 non-trivial tasks ([arXiv 2409.13082](https://arxiv.org/abs/2409.13082v3)).
- **AlphaVerus** (ICML 2025): self-improving by translating from Dafny; a LLaMA-3.1-70B generates verified code without fine-tuning ([arXiv 2412.06176](https://arxiv.org/abs/2412.06176)). The 33 % Verified-HumanEval figure is from a search snippet, not the opened abstract.
- **VeruSAGE** (NeurIPS 2026): 849 proof tasks from eight Verus-verified Rust systems. The best LLM-agent combination completes > 80 % of them, and > 90 % of a separate set of proof tasks that human experts had not finished. Models were o4-mini, GPT-5, Sonnet 4 and 4.5 ([arXiv 2512.18436](https://arxiv.org/abs/2512.18436v2)).
- The JetBrains Research study ([arXiv 2503.14183](https://arxiv.org/abs/2503.14183v1), Mar 2025) compared LLM success on Dafny, Nagini and Verus; Verus came out harder than Dafny. *Could not verify the figures (third-party summary only).*

**Aeneas (Rust → pure functional models in Lean; also Rocq/F\*/HOL4 backends).** Microsoft's SymCrypt released complete Lean proofs for its Rust ML-KEM and SHA-3. The ML-KEM code is in Windows Insider builds. AI agents draft specs and proofs, but "Agents do not need to annotate or modify the production Rust implementation", and Lean's kernel checks every proof. [MSR blog, Ho, Fournet et al., 13 Jul 2026](https://microsoft.com/en-us/research/blog/verifying-rust-cryptography-in-symcrypt-from-standards-to-code). The Aeneas repo is active today (1.3k stars). *Established.* (Of the backends, only Lean is confirmed by the opened page; the others are from memory of the project, so unverified.)

**Creusot (deductive, via Why3; now translates to Why3's Coma IR).** It proves absence of panics, overflows and assertion failures, plus user specifications. CreuSAT, a verified SAT solver, is its flagship. Releases v0.13 (Jul 2026), v0.14 (Oct 2026) and v0.15 (20 Nov 2026); 2.0k stars. [creusot-rs/creusot](https://github.com/creusot-rs/creusot). *Established.*

**Prusti (Viper-based).** The README still calls it a "prototype". The repo had pushes yesterday (27 Nov 2026), but a tools catalogue listed it as "Not Maintained" in Jul 2025. Status is ambiguous. [viperproject/prusti-dev](https://github.com/viperproject/prusti-dev). *Could not verify maintenance status.*

**Flux (liquid/refinement types for Rust; `cargo flux`).** It is an accepted std-challenge tool. TickTock used it to verify process isolation in the Tock OS kernel for ARMv7-M and found several isolation bugs. Original paper PLDI 2023. Active today (0.9k stars). [flux-rs/flux](https://github.com/flux-rs/flux); [PLDI 2023 paper page](https://pldi23.sigplan.org/details/pldi-2023-pldi/64/Flux-Liquid-Types-for-Rust) (not opened; TickTock details from search snippet). *Established for existence and activity; the TickTock specifics are a snippet.*

**RustBelt / Iris foundations.** RustBelt (POPL 2018) proved in Iris/Rocq the soundness of Rust's type system and of key `unsafe` std abstractions ([RustBelt project](https://plv.mpi-sws.org/rustbelt/)). Tree Borrows (PLDI 2025 Distinguished Paper) is a new aliasing model for `unsafe`. On the 30,000 most-used crates it "rejects 54% fewer test cases than Stacked Borrows", and its optimisations are proven in Rocq ([PLDI page](https://pldi25.sigplan.org/details/pldi-2025-papers/42/Tree-Borrows)). *Established.*

**Miri (UB interpreter).** It detects out-of-bounds access, use-after-free, uninitialised reads, misalignment, data races, and Stacked/Tree Borrows aliasing violations. It tests "one of many possible executions" and "does not catch every violation of the Rust specification" ([rust-lang/miri](https://github.com/rust-lang/miri)). *Established.*

**Specification.** The Rust project adopted the Ferrocene Language Specification as "the FLS" (announced 26 Mar 2025; transfer April 2025). "Adopting the FLS does not change the status of the Reference" ([Rust blog](https://blog.rust-lang.org/2025/03/26/adopting-the-fls/)). In Dec 2025, kernel developers still listed the incomplete formal specification as a downside (DevClass, §1.5). *Established.*

#### OCaml, for comparison
- **Gospel** is a specification language for OCaml interfaces ([docs](https://ocaml-gospel.github.io/gospel/)). The project's two main consumers are **Ortac** (runtime assertion checking, with QCheck-STM and wrapper plugins; [repo](https://github.com/ocaml-gospel/ortac), pushed Oct 2026, 59 stars) and **Cameleer** (deductive verification of OCaml via Why3; [repo](https://github.com/ocaml-gospel/cameleer), pushed Nov 2026, 86 stars). Cameleer's README says the Gospel opam package "is yet to be released" and pins a branch. *Established; small communities.*
- **rocq-of-ocaml** (formerly coq-of-ocaml) translates purely functional or monadic OCaml to Rocq. It was used on the Tezos protocol: about 100k lines of OCaml, with "80% of files" having at least one verified property. Side effects outside a monad may never be supported, and axiom-free GADTs are an open problem. Last push May 2026 ([repo](https://github.com/formal-land/coq-of-ocaml)). *Established (project claims).*
- **Rocq extraction** to OCaml (verified code → OCaml) is the classic route used by CompCert and others. It is common knowledge; I did not open a page for it.
- **Imandra / ImandraX** works on IML, "a pure subset of OCaml". It proves "verification goals" or returns counterexamples. The product is commercial ([ImandraX intro](https://docs.imandra.ai/universe/code_logician/about-imandrax/)). *Established.*
- **Testing:** QCheck (active Aug 2026) and Monolith, Pottier's model-based fuzzing against a reference implementation through AFL; latest release 20250922 ([package page](https://ocaml.org/p/monolith/latest), seen via search snippet).
- **Verdict.** Rust's verification ecosystem is larger, better funded and more active in 2025–2026: AWS, Microsoft, the Rust Foundation challenge, and several SOSP/OSDI best papers. It also has the big AI-proof-synthesis wave (Verus, Aeneas→Lean). OCaml's strengths are older and different. Rocq is itself written in OCaml, extraction makes OCaml the natural *target* for verified code, and the ML core is easy to translate into provers. But source-level verification of existing OCaml programs (Cameleer, rocq-of-ocaml) has much smaller communities. This verdict is my synthesis of the facts above, so: *opinion*.

---

### Corrections to the research brief
- **Rocq has not moved from OCaml to Rust**; its repository is ≈73 % OCaml today.
- **Flow has moved to Rust** (2026), but without a public rationale that I could find. Pyre → Pyrefly is the well-documented OCaml→Rust case.
- Dropbox's and Discord's GC stories are about **Go**, not OCaml. I opened Discord's post, not Dropbox's.

---

## 4. Lean 4 as a programming language

Conventions. Quotes come from pages I opened on 28 Nov 2026. Where I read a page through a summarising fetch tool rather than the raw text, the quote is what the tool returned as verbatim. Quotes from the AWS Cedar blog, the seL4 paper, the Counting Immutable Beans paper, the Dima extraction report, the State of Lean 2026 deck and the lean4-skills paper were checked against the raw text I extracted myself. "Firmness" follows the brief: *established*, *single-party report*, *anecdote*, *could not verify*. A vendor's own release notes count as a primary source for what shipped. A vendor's performance or adoption claims count as single-party reports.

---

### 1. Current state

#### 1.1 Latest release
The latest stable release is **Lean 4.36.0 (16 Nov 2026)**. The latest release candidate is **4.37.0-rc1 (18 Nov 2026)**. Earlier stable releases: 4.35.0 (12 Oct 2026), 4.34.1 (24 Sep), 4.34.0 (14 Sep), 4.33.0 (10 Aug), 4.32.0 (13 Jul), 4.31.0 (13 Jun), 4.30.0 (26 May), 4.29.0 (27 Mar), 4.28.0 (17 Feb), 4.27.0 (24 Jan 2026). The 4.36.0 notes describe it as "mostly a consolidation release" and report that "Mathlib now builds roughly 12% faster than before". The release has 222 changes.
**Source:** [Lean release notes index](https://lean-lang.org/doc/reference/latest/releases/); [v4.36.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/); [GitHub releases](https://github.com/leanprover/lean4/releases)
**Firmness:** established

#### 1.2 The Lean FRO, funding and roadmap
The Lean Focused Research Organization (FRO) is a nonprofit that employs about 20 engineers and was launched in August 2023 (Ullrich, June 2026 talk). The January 2026 "State of Lean" deck lists these funders: "Simons Foundation, Alfred P. Sloan Foundation, Richard Merkin, Alex Gerko". It also records a July 2025 grant of $10M from Alex Gerko, split "$5M — Mathlib Initiative / $5M — Lean FRO: Next-Gen UX". In 2025 there were 12 releases (v4.15–v4.26) and "~4,000 PRs to Lean 4 Repo".
The roadmap has moved from yearly to six-month plans because "our field is changing too quickly to commit to a plan a year ahead". The current plan is **Year 4 Part 1, Sep 2026 – Feb 2027**. Its items:
- elaboration performance through caching of type-class inference;
- completing "the new do notation, including first-class support for intrinsic verification";
- `grind`/`bv_decide` robustness, so that automation will "fail fast and tell the user why";
- `lake check` and a bundled comparator;
- a code formatter;
- Python FFI;
- AI projects (Tau Ceti, Hex, Palomar). Hex is described as "we write the specifications, and AI agents implement both the executable code and the formal proofs."
For the compiler the plan says: "In this period we will focus on the design, and start the implementation at the beginning of 2027." The items covered are stack-allocated objects, uniqueness annotations and better array code. It also says: "We will **not** invest in debugger infrastructure at this time."
**Source:** [Year 4 Part 1 roadmap](https://lean-lang.org/fro/roadmap/y4-1); [State of Lean 2026, Lean Together, Jan 2026 (PDF)](https://leodemoura.github.io/files/LeanTogether2026.pdf); [Ullrich, "Theorem Proving in Industry with Lean", 4 Jun 2026](https://lean-lang.org/presentations/20260604_DFMD/)
**Firmness:** established (for what the FRO says it plans and has funded)

#### 1.3 Stability promise
The January 2026 deck states: "2026 will be the last year with significant changes to the language and standard library. After 2026, we shift to a stability-first approach. Breaking changes will be rare and carefully considered." It also says the standard library "will be 'completed' in 2026 — stable APIs, comprehensive coverage, minimal future breaking changes". Whether that will happen cannot be checked yet. See 6.6 for what the 2026 releases actually broke.
**Source:** [State of Lean 2026 (PDF)](https://leodemoura.github.io/files/LeanTogether2026.pdf)
**Firmness:** single-party report (a promise)

#### 1.4 Mathlib size
The Mathlib stats page shows **142,346 definitions, 297,154 theorems, 772 contributors**. The page carries no date; I read it on 28 Nov 2026. FRO talks from 2026 round this to "2.2M+ Lines of Formalized Mathematics, 270,000+ theorems, 750+ contributors" (June 2026).
**Source:** [mathlib stats](https://mathlib.org/mathlib_stats.html); [Ullrich DFMD talk](https://lean-lang.org/presentations/20260604_DFMD/)
**Firmness:** established (the counts); the line count is single-party

#### 1.5 "General-purpose programming language" in its own words
The homepage calls Lean "an open-source programming language and proof assistant" and, for developers, "a real functional language that compiles to native code". It does not use the phrase "general-purpose". The FPIL book: "This is a free book on using Lean as a programming language" (its samples are tested with 4.33.0). In the January 2026 deck, Lean is "the only tool that's both a serious programming language and a serious proof assistant", and "Lean and its tooling are implemented in Lean": the parser, elaborator, tactic framework, compiler, build system and LSP.
**Source:** [lean-lang.org](https://lean-lang.org/); [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf)
**Firmness:** established (that the claim is made); the claim itself is the vendor's

---

### 2. Runtime and performance

#### 2.1 Compilation pipeline: a new compiler written in Lean, emitting C
In 2025 the old C++ bootstrap code generator was replaced by a new one written in Lean. v4.22.0 (14 Aug 2025): "The old compiler has been replaced by the new compiler". The deck adds: "Now: Only the kernel and runtime are still in C/C++." v4.30.0 (26 May 2026) completed the migration: #12781 "ports the C emission pass from IR to LCNF, marking the final step of the IR/LCNF conversion". The output is C, compiled by a bundled clang/LLVM toolchain. v4.35.0 upgraded it to LLVM 23.1.0, which "brings slight improvements across the bank for Lean binaries".
**Source:** [v4.22.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.22.0/); [v4.30.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.30.0/); [v4.35.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.35.0/); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf)
**Firmness:** established

#### 2.2 The direct LLVM backend
On current master, `src/Lean/Compiler/IR/EmitLLVM.lean` still exists, but `EmitC.lean` now lives under `LCNF/` and there is no LCNF LLVM emitter. A 2024 Zulip post said the LLVM backend could be built and was "approximately as fast as the C backend". I found no 2025–2026 statement of its status. Treat it as an unmaintained or experimental side path; the supported route is C.
**Source:** GitHub API listing of `leanprover/lean4` `src/Lean/Compiler/IR` and `src/Lean/Compiler/LCNF` (28 Nov 2026); [EmitLLVM API doc](https://lean-lang.org/doc/api/Lean/Compiler/IR/EmitLLVM.html)
**Firmness:** could not verify (current status)

#### 2.3 Reference counting and in-place update ("functional but in place")
Lean has no tracing GC. Each object carries a reference count. If a value is uniquely referenced, operations on `Array` and `String` "modify it rather than copy it". The compiler's reset/reuse pass also lets a pattern match recycle the cell it just consumed, so `List.map` on an unshared list need not allocate. Reference counts are cheaper for values reachable from only one thread: "Single-threaded reference counts can be updated much faster than multi-threaded reference counts." The reference's advice: "Ensuring that arrays and strings are uniquely referenced is key to writing fast code in Lean". For checking, `dbgTraceIfShared` and `trace.compiler.ir.result` show where `inc`/`dec` occur. The design is from Ullrich and de Moura, *Counting Immutable Beans* (IFL 2019). Perceus (Koka) is a later refinement of the same idea.
Since v4.30, users can write borrow annotations `(x : @&Ty)` and have them respected. The compiler may still override them, for example to keep tail calls.
**Source:** [Reference: Reference Counting](https://lean-lang.org/doc/reference/latest/Run-Time-Code/Reference-Counting/); [Counting Immutable Beans, arXiv 1908.05647](https://arxiv.org/abs/1908.05647); [v4.30.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.30.0/)
**Firmness:** established

#### 2.4 Cyclic data
"Because the verifiable fragment of Lean cannot create cyclic data, the Lean runtime does not have a technique to detect it." Cycles can be built only through `unsafe` code or mutable references (`IO.Ref`/`ST.Ref`). Any cycle built that way leaks, because nothing collects it. The leak itself is my inference from reference counting without cycle collection; the page does not state it.
**Source:** [Reference: Reference Counting](https://lean-lang.org/doc/reference/latest/Run-Time-Code/Reference-Counting/)
**Firmness:** established (no cycle detection); the leak is my inference

#### 2.5 Boxed and unboxed scalars
Values are unboxed when the compiler knows their type: `UInt8`–`UInt64`, `USize`, `Float` (a C `double`), `Char` (`uint32_t`), `Bool` and enum-like inductives. In polymorphic positions they are boxed, for example "Bool values inside an `Array Bool` are boxed". Specialized `ByteArray`/`FloatArray` exist for unboxed bulk data. `Nat`/`Int` are `lean_object *` at the FFI boundary: small values are tagged scalars, large ones are bignums. The Boxing page does not describe the `Nat` representation, so I have not verified the details for `Nat`.
The 2019 paper attributes MLton's and Swift's win on `qsort` to "arrays of unboxed machine integers, while Lean and the other compilers use boxed values". The 2026 roadmap lists "Unboxed Types — Better memory layout" and "Smaller Binaries" as goals, so unboxing is still unfinished.
**Source:** [Reference: Boxing](https://lean-lang.org/doc/reference/latest/Run-Time-Code/Boxing/); [Reference: FFI](https://lean-lang.org/doc/reference/latest/Run-Time-Code/Foreign-Function-Interface/); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [Counting Immutable Beans PDF](https://arxiv.org/pdf/1908.05647v3)
**Firmness:** established, except the `Nat` detail (could not verify on that page)

#### 2.6 Recent measured changes to code size and speed
These come from the vendor's release notes and are not independently checked:
- v4.30: the reset/reuse port gave "~15% decrease in binary size and slight speedups across the board"; `Array.mergeSort` is "about twice as fast as `List.mergeSort` for large random arrays".
- v4.35: a mimalloc alignment change makes "objects like `List.cons` take 24 bytes instead of 32".
- v4.36: the 255-fields-per-constructor limit was removed, and fast paths were added for high-arity closures.
No absolute binary-size figure was found ("hello world" size etc.).
**Source:** [v4.30.0](https://lean-lang.org/doc/reference/latest/releases/v4.30.0/), [v4.35.0](https://lean-lang.org/doc/reference/latest/releases/v4.35.0/), [v4.36.0](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/) notes
**Firmness:** single-party report (measured by the vendor); absolute binary size: could not verify

#### 2.7 Measurements against other languages (few, and with caveats)
- **Counting Immutable Beans (2019)** is the only published cross-language table I found. Times are normalised to Lean = 1.00. Compared with ocamlopt 4.10:
  - deriv 1.51
  - const_fold 5.11
  - qsort 1.37
  - rbmap 1.03
  - rbmap_1, with the tree shared, so reference counting loses its advantage: Lean 4.72 vs OCaml 9.20
  The other compilers were GHC 8.8.3, MLton and MLKit; MLton beat Lean on qsort (0.54) and deriv (0.98). The authors' own caveat: "the absolute runtimes … are influenced by many factors other than the implementation of garbage collection that make direct comparisons difficult". The paper explains the const_fold gap this way: "Lean spends only 17% of the runtime deallocating memory, while OCaml spends 90% in the GC".
  Further caveats: the benchmarks were chosen by the Lean authors, the software dates from 2019 (OCaml 4.10, before OCaml 5), and the Lean compiler measured then has since been replaced.
- **Dima (MPRI report, Inria, 1 Oct 2025)** compared Lean's compiler with Lean code extracted through Rocq's verified-extraction pipeline to OCaml 5.3 with Flambda. The result: "executables produced by the extraction pipeline are on the order of 2.5 times slower" (geometric mean, large variance). Much of the gap comes from the "safe implementations of persistent arrays required when using OCaml's garbage-collected runtime". The OCaml side won `even` because Lean "does not perform tail-call optimization for mutually recursive functions". This compares Lean with Lean-via-OCaml, not with idiomatic OCaml; the stated limitation is "the low number of benchmark programs and their relative simplicity".
- **Cedar (AWS, 2024)**: the Lean model takes "5 microseconds to evaluate a differential testing input, compared to 7 microseconds for Rust". The two sides are not like for like: a small model is compared with the full production implementation.
- **lean-zip (2026)**: the README claims the pure-Lean DEFLATE encoder "dominates the zlib C reference implementation". Concrete figure: level 6 on Silesia, 4.57 s vs 5.77 s for Rust's miniz_oxide. Also "zlib-ng and zlib-rs outrun" it, and decompression is about 1.45× slower than miniz_oxide.
- On discuss.ocaml.org (Aug 2025), OCaml participants said there is no published Benchmarks-Game-style comparison. I found none either.
**Source:** [Counting Immutable Beans PDF](https://arxiv.org/pdf/1908.05647v3); [Dima 2025 report (PDF)](https://www.normalesup.org/~sdima/2025_extraction_report.pdf); [AWS blog, 8 Apr 2024](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development); [lean-zip README](https://github.com/kim-em/lean-zip); [discuss.ocaml thread](https://discuss.ocaml.org/t/why-lean-4-replaced-ocaml-as-my-primary-language/17109)
**Firmness:** established for each measured number as published; the general conclusion "Lean is as fast as OCaml/Rust" is *could not verify*. The lean-zip numbers are a single-party report.

#### 2.8 Threads, tasks, async
`Task` is the primitive for parallel work: "The runtime is responsible for scheduling Lean tasks across operating-system threads." There is also `Std.Async`, a libuv-based async I/O library. It provides `Async`/`EAsync`/`BaseAsync` monads, TCP/UDP, timers, signals and DNS, and resolves promises "using the `libuv` event loop as its I/O backend". `async`/`await` are type-class methods, not keywords; they "are not built in to the Lean compiler". There is also `Std.Http`, an HTTP/1.1 server and, since 4.34, a client with redirect handling. Its docs call it "a pure, sans-I/O protocol implementation" usable with Async. The 4.35/4.36 notes are still fixing "timers, signals, sockets, cancellation and the HTTP server", which suggests the library is young.
**Source:** [Reference: Run-Time Code](https://lean-lang.org/doc/reference/latest/Run-Time-Code/); [Reference: Async](https://lean-lang.org/doc/reference/latest/IO/Async/); [Std.Http API](https://lean-lang.org/doc/api/Std/Http.html); [v4.34.0](https://lean-lang.org/doc/reference/latest/releases/v4.34.0/), [v4.36.0](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/) notes
**Firmness:** established (existence and design); maturity is my reading of the notes

#### 2.9 FFI to C
`@[extern "sym"]` binds a Lean declaration to a C symbol, and `@[export sym]` exposes a Lean function to C. The reference warns: "The current interface was designed for internal use in Lean and should be considered unstable". C structs cannot yet be passed by value. Parameters are owned by default; `@&` marks them borrowed. Since 4.34, FFI users no longer have to call `lean_initialize` themselves.
**Source:** [Reference: FFI](https://lean-lang.org/doc/reference/latest/Run-Time-Code/Foreign-Function-Interface/); [v4.34.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.34.0/)
**Firmness:** established

---

### 3. Effects and termination

#### 3.1 Effects are monads; there are no effect handlers
Effects are expressed with monads and `do` notation (`IO`, `EIO`, `StateT`, `ExceptT`, `ReaderT`, `ST`). Inside `do`, Lean adds `let mut`, `for`, `while`, early `return`, `break`/`continue`, all desugared to pure code. There are no algebraic effect handlers in core. That is my reading of the reference and the tutorial; I found no statement that rules them out.
A new do-notation is being built for verification. It adds `assert P` (4.34), loop `invariant` clauses (4.34), erased verification-only variables (4.35) and `requires`/`ensures`/`throws` contracts on `def` (4.34–4.36). The release notes mark these as experimental: "each use reports a warning".
**Source:** [vcgen tutorial (4.37.0-rc1)](https://lean-lang.org/doc/tutorials/4.37.0-rc1/vcgen/); [v4.34.0](https://lean-lang.org/doc/reference/latest/releases/v4.34.0/), [v4.35.0](https://lean-lang.org/doc/reference/latest/releases/v4.35.0/), [v4.36.0](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/) notes
**Firmness:** established (what exists); "no effect handlers" is *could not verify* as a documented statement

#### 3.2 Recursion: structural, well-founded, `partial_fixpoint`, `partial`, `unsafe`
- **Structural** and **well-founded** recursion are total and fully provable. For well-founded recursion, applications are "not necessarily definitionally equal to their return values", so you rewrite with the generated equations.
- **`partial_fixpoint`** (2025) defines possibly non-terminating functions whose result is in certain monads (e.g. `Option`), or which satisfy a monotonicity condition. Lean derives unfolding equations and partial-correctness theorems, so you can reason about non-terminating code.
- **`partial`**: the function is "treated as opaque constants by the kernel and are neither unfolded nor reduced". The only requirement is that the return type is inhabited. Its "equational theory in Lean's logic is simply very weak", so in practice you can prove nothing about a `partial` function's behaviour.
- **`unsafe`**: may use general recursion, `unsafeCast` and pointer equality. Anything that refers to an unsafe definition must itself be `unsafe`, and logical soundness is not guaranteed.
- **Coinduction**: coinductive (and mixed inductive) *predicates* were added in 2025, "powered by lattice theory", with generated coinduction principles. I did not find support for coinductive *data types* (codata).
- From the Cedar team (2024): "Working with the termination checker takes some getting used to … the payoff is that you know your code is free of infinite loops." They also report "sluggish termination checking for mutual induction".
**Source:** [Reference: Recursive Definitions](https://lean-lang.org/doc/reference/latest/Definitions/Recursive-Definitions/); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [AWS Cedar blog](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development)
**Firmness:** established; absence of codata is *could not verify*

#### 3.3 The trust boundary between proved definitions and executed code
- **`@[implemented_by f]`** tells the compiler to run `f` in place of the definition, while the kernel keeps the original. Its docstring: "The provided implementation is not checked to be equivalent to the original definition."
- **`@[csimp]`** is the safer alternative: it requires a proof that the two functions are equal, but it cannot replace a function with an `unsafe` implementation.
- **`@[extern]`** is trusted the same way as `implemented_by`. The reference says that "for every `implemented_by`/`extern` attribute in libraries it becomes part of the trusted code base".
- The kernel checks proofs about the *definitions*. The compiled binary is produced by an unverified compiler. ETAPS 2026 slide: using Lean as a programming language means trusting "the compiler (implemented in Lean), the runtime (C/C++), LLVM, and any linked external code".
**Source:** [implemented_by docstring](https://lean-lang.org/doc/api/Lean/Compiler/ImplementedByAttr.html); [Validating Lean Proofs](https://lean-lang.org/doc/reference/latest/ValidatingProofs/); [de Moura, ETAPS Industry Day, 15 Apr 2026](https://leodemoura.github.io/static/etaps-industry-2026/)
**Firmness:** established

#### 3.4 `native_decide` and the trusted code base
`decide +native` (`native_decide`) "uses the native code compiler … admitting the result via an axiom". The result "depends on the correctness of the Lean compiler and all definitions with an `@[implemented_by]` attribute". Since 4.29, each such computation adds its own axiom, visible in `#print axioms`. The old `Lean.trustCompiler`/`reduceBool` machinery was removed in 4.35. External checkers (lean4checker, nanoda via `comparator --paranoid`) cannot check proofs that use native evaluation. `bv_decide` is described as "generally trustworthy" but with a larger trusted base.
**Source:** [Validating Lean Proofs](https://lean-lang.org/doc/reference/latest/ValidatingProofs/); [v4.35.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.35.0/)
**Firmness:** established

---

### 4. Verifying ordinary programs inside Lean (Nov 2026)

#### 4.1 `Std.Do`/`mvcgen` (2025), replaced by `vcgen` (4.35, Oct 2026)
`mvcgen` (2025) turns monadic programs into verification conditions by weakest precondition, using the `Std.Do` logic and proof mode. In 4.35.0: "The main new feature of Lean 4.35.0 is `vcgen`, a faster and more general successor of `mvcgen`". It is built on `Std.WP`, "whose weakest precondition interpretation applies to any program type rather than only to monads". On one benchmark (AddSubCancel), `vcgen` took 0.32 s against `mvcgen`'s 66 s. `mvcgen` is deprecated, the `Std.Do` tactics are deprecated in 4.36, and `vcgen` "remains experimental".
How it is used, from the tutorial: you write Hoare triples `⦃P⦄ prog ⦃Q⦄`. Every called function needs a registered `@[spec]` lemma. Loops need user-written invariants: "While `vcgen` is mostly automatic, it does require an invariant for the loop". `with finish` closes the remaining conditions with `grind`. Two limitations the tutorial states: "reasoning about the monadic loop body can be tough for `grind`", and writing specs for custom `forIn` "takes considerable work".
A `def` with `requires`/`ensures` clauses expands to the plain definition plus a `vcgen`-proved `f.spec` theorem tagged `@[spec]`. This is intrinsic, Dafny-style verification.
**Source:** [v4.35.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.35.0/); [v4.36.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/); [vcgen tutorial](https://lean-lang.org/doc/tutorials/4.37.0-rc1/vcgen/); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf)
**Firmness:** established (feature status); the 0.32 s vs 66 s figure is a single-party measurement

#### 4.2 `grind`
`grind` arrived in v4.22 (Aug 2025): "a new SMT-style tactic `grind`, along with annotations for the Lean standard library". It works natively in dependent type theory, with no translation to an external solver. It combines congruence closure, E-matching, constraint propagation and guided case splits. Its satellite solvers cover linear integer arithmetic ("cutsat (superseding `omega`, with model construction)"), commutative rings (Gröbner bases) and fields. It needs no Mathlib, and on failure "it tells you why". Later additions: homomorphisms that let machine arithmetic meet `Nat` bounds (4.35), plus `BitVec`, `Char` and `Fin` reasoning (4.33–4.36). The Year 4 roadmap admits the remaining weakness: automation should "fail fast and tell the user why".
**Source:** [v4.22.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.22.0/); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [v4.35.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.35.0/); [Y4-1 roadmap](https://lean-lang.org/fro/roadmap/y4-1)
**Firmness:** established

#### 4.3 `bv_decide`, `omega`, `simp`, `decide`
`bv_decide` bit-blasts bit-vector goals to SAT and runs CaDiCaL. The result is checked by an LRAT proof checker written in Lean, so the solver's answer is never trusted on its own; the bit-blaster and AIG layers are "implemented and verified in Lean". The FRO claims it solves "96% of SMT-LIB bitvector problems", against Bitwuzla's 99%. 2025 added enums and structures; 4.36 adds `+uf` for uninterpreted functions returning `Bool`/`BitVec`. `omega` is superseded by grind's cutsat (`lia`). `decide` evaluates `Decidable` instances in the kernel. As of 4.35, `Decidable` "is now a structure that stores a Bool together with a proof", which is a breaking change.
**Source:** [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [v4.36.0](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/), [v4.35.0](https://lean-lang.org/doc/reference/latest/releases/v4.35.0/), [v4.22.0](https://lean-lang.org/doc/reference/latest/releases/v4.22.0/) notes
**Firmness:** established (the design); the 96% figure is a single-party report

#### 4.4 Plausible (property-based testing)
"A property testing framework for Lean 4 that integrates into the tactic framework." It lives in a separate repository, leanprover-community/plausible, not in core. It has shrinking (`Shrinkable`), generators (`SampleableExt`/`Arbitrary`), `deriving Arbitrary`, and a `plausible` tactic that reports counterexamples to a goal. The FRO also lists a built-in "counter-example generator" as a 2026 goal, and the 4.33 notes add `try?` suggestions.
**Source:** [plausible README](https://github.com/leanprover-community/plausible); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf)
**Firmness:** established

#### 4.5 Verified standard-library containers
The standard library has `HashMap`/`DHashMap`/`ExtHashMap` and `TreeMap`/`DTreeMap`, plus sets. "All the basic operations on maps and sets are fully verified", and they "are proven correct with respect to simpler models implemented with lists". Exceptions: "Some types include additional operations that are not yet fully verified", for example `HashMap.partition` and `TreeMap.filterMap`. `TreeMap` is **not** a red-black tree. Its docs say "size-bounded trees, a type of self-balancing binary search tree with efficient order statistic lookups", which is the weight-balanced scheme from Haskell `containers` (the balancing file cites `containers-0.7` and uses `delta`/`ratio`). The bundled types carry their well-formedness proof. That "prevents them from being used in nested inductive types", which is why `.Raw` variants exist. Cedar hit the same wall in 2024 and wrote its own set/map types "that replace embedded invariants with separate theorems".
**Source:** [Reference: Maps and Sets](https://lean-lang.org/doc/reference/latest/Basic-Types/Maps-and-Sets/); [DTreeMap Balancing](https://lean-lang.org/doc/api/Std/Data/DTreeMap/Internal/Balancing.html); [AWS Cedar blog](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development)
**Firmness:** established

#### 4.6 Floating point: changed in August 2026
Until 4.33 (10 Aug 2026), "`Float` and `Float32` were opaque types with no logical content". Nothing about a `Float` computation could be proved, apart from `native_decide` tricks. 4.33 added `Float.Model`/`Float32.Model`, a software model checked against Berkeley TestFloat, and redefined `Float` to wrap it, so arithmetic, comparison and conversion now have logical content. "Compiled code is unaffected": binaries still use hardware floats. The notes call this "deliberately not a full floating-point library"; the aim is for a downstream library's theorems to transport to `Float`. `DecidableEq Float` "compares bit patterns, which is not the IEEE 754 relation". So `nan == nan` evaluates to false, while `nan = nan` is provable by `decide`.
What can now be proved: statements about `Float` values that reduce through the model, such as specific computations and, with a library, rounding facts. What cannot be proved: that the compiled hardware operation agrees with the model. That agreement is trusted (the compiled code keeps calling the C/hardware operations) and was tested with TestFloat, not proved. The notes do not say whether the link is made through `extern`/`implemented_by`.
**Source:** [v4.33.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.33.0/)
**Firmness:** established (the change); the exact trust mechanism is *could not verify*

#### 4.7 Hoare-logic and separation-logic libraries outside core
- **Velvet** (VERSE lab, NUS; built on the **Loom** framework): "a Dafny-style verifier for imperative programs embedded in the Lean proof assistant". It combines "SMT-inspired proof automation with Lean's interactive proof mode". Papers appeared at Dafny'26 and CAV'26. A 2026 FRO talk says it was "faster than Dafny on 24 of 27 benchmarks (preliminary results)". WybeCoder (arXiv 2603.29088) builds on it for agentic "prove-as-you-generate" code and "solves 74% of Verina tasks and 62% of Clever tasks". The repo makes no maturity claim (144 stars, 84 commits).
- **Strata** (strata-org): "a unified platform for formalizing language syntax and semantics", "built on Lean4". It has an intermediate verification language (Laurel) and a Python front end. Its README warns: "Strata is under active development, and there may be breaking changes!"
- **Aeneas**: translates safe Rust's MIR to pure Lean (see 7.3).
- **Iris-Lean**: I did not open a source and cannot state its maturity.
**Source:** [Velvet repo](https://github.com/verse-lab/velvet); [WybeCoder arXiv](https://arxiv.org/abs/2603.29088); [Ullrich DFMD talk](https://lean-lang.org/presentations/20260604_DFMD/); [Strata repo](https://github.com/strata-org/Strata)
**Firmness:** established (existence and self-description); Velvet vs Dafny is a single-party preliminary result; Iris-Lean is *could not verify*

---

### 5. Metaprogramming

#### 5.1 Macros, elaborators and tactics in the same language, with access to types
The pipeline runs from string to `Syntax` (parser, extensible with new syntax categories and notation), through macros (`Syntax → Syntax`, applied repeatedly), to elaborators (`Syntax → Expr`). A term elaborator has type `Syntax → Option Expr → TermElabM Expr`, so it receives the *expected type*. Its `MetaM` base gives access to the environment, the local context and "the metavariable context", with `inferType`, `whnf` and `isDefEq`. Tactics are `Syntax → TacticM Unit` programs written in ordinary Lean. Deriving handlers (`deriving Repr, BEq, Hashable, …, Arbitrary`) are user-extensible.
In kind, this differs from OCaml ppx and Rust proc macros, which work on untyped syntax before type checking. A Lean elaborator can ask for the type of a subterm, solve type-class instances and unify. Practitioners advise: "as soon as types or control flow is involved a macro is probably not reasonable anymore" (use `elab`).
AWS Cedar's advice from experience: "Tactics and syntax are also programmable. You can write your own tactics, define custom syntax, and embed whole languages in Lean."
Under the 2025 module system, metaprograms must be marked or imported with `meta` (Ullrich, Apr 2026).
**Source:** [Metaprogramming book: Overview](https://leanprover-community.github.io/lean4-metaprogramming-book/main/02_overview.html); [Metaprogramming book: MetaM](https://leanprover-community.github.io/lean4-metaprogramming-book/main/04_metam.html); [AWS Cedar blog](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development); [Ullrich, INRIA, 24 Apr 2026](https://lean-lang.org/presentations/20260424_INRIA/)
**Firmness:** established (Lean's design); the ppx/proc-macro contrast is my characterisation from known design and is not sourced here

#### 5.2 A programmer's report on macros against OCaml
A 2025 blog post, "Why Lean 4 replaced OCaml as my Primary Language" (discussed on discuss.ocaml.org, Aug 2025), argues that in OCaml it is "extremely difficult to make any non-trivial macro extension to the language". It also praises type-directed dot-notation, calling it "a huge gamechanger for me in just day to day lean code". OCaml replies say ppxlib has a "very steep learning curve" but most uses are simple. One reply reports that LLMs often produce Lean 3 syntax and that Lean syntax errors are hard to diagnose, while OCaml type errors were usually enough to fix generated code.
**Source:** [discuss.ocaml thread](https://discuss.ocaml.org/t/why-lean-4-replaced-ocaml-as-my-primary-language/17109)
**Firmness:** anecdote

---

### 6. Tooling and ecosystem

#### 6.1 Lake and Reservoir
Lake is the build system and package manager, configured in Lean or TOML. 2025 added remote caching (`lake cache`), a local artifact cache, semantic version ranges and experimental multi-version workspaces. 2026 added `lake check`, which replays exports through the kernel, plus `lake comparator`, `--fail-fast` and `lake samply` for CPU profiling (4.36). **Reservoir lists 955 packages** (28 Nov 2026); Reservoir "indexes, builds, and tests packages". The first page showed no HTTP, SQL or CLI-parsing library. Most packages are mathematics or Lean tooling.
**Source:** [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [v4.35.0](https://lean-lang.org/doc/reference/latest/releases/v4.35.0/), [v4.36.0](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/) notes; [Reservoir packages](https://reservoir.lean-lang.org/packages)
**Firmness:** established (the count); "few general-programming libraries" is my reading of one page of listings

#### 6.2 Libraries for ordinary programming
Lean core (`Lean.Json`) provides JSON. Since 4.36, `Lean.Json.parse` rejects duplicate keys. The standard library provides async I/O, TCP/UDP and HTTP/1.1 server and client (2.8), iterators, ranges and slices (`xs[1...5]`). I did not find an official SQL or CLI-argument library. Third-party packages exist (e.g. `axiomed/Http`), but I did not survey their state. Lean Beam, "a tool for AI agents", now ships in the Linux/macOS toolchains (4.36), and Python FFI ("Nerodia") is on the Y4-1 roadmap.
**Source:** [v4.36.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [Y4-1 roadmap](https://lean-lang.org/fro/roadmap/y4-1)
**Firmness:** established for core; SQL/CLI: *could not verify*

#### 6.3 Language server and InfoView
The LSP and VS Code extension show the proof state (InfoView) at the cursor. 2025 brought a "3.5× autocomplete speedup", signature help, go-to-definition for instances, and systematic work on bad error messages, with error explanations that link to the manual. The manual "knows to redirect Rustaceans looking for Result to Except". Adoption numbers: 90K+ VS Code installs by end 2025, and "250,000+ unique installations" by June 2026.
**Source:** [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [Ullrich DFMD talk](https://lean-lang.org/presentations/20260604_DFMD/)
**Firmness:** single-party report

#### 6.4 Build times, parallel elaboration and the module system
- Mathlib (9k+ files) builds "in 9min30s at 2300% CPU on an AMD EPYC 9455" (Apr 2026). On ordinary hardware it is far slower; I have no measured laptop figure. 4.36 claims a further ~12% speed-up. Vendor figures from the January deck show per-release Mathlib instruction-count reductions of about 2–10%.
- **Module system** (opt-in `module` header; Mathlib moved 19 Nov 2025): declarations are private by default, proofs are always private, and `def` bodies are private unless `@[expose]`d. Rebuilds: "changes to private data stop at the end of the file; public changes at the next import". At the switch, Mathlib's maintainer reported "fast recompilation if you only change proofs". "64% of mathlib4 data is private; RAM use of `import Mathlib` reduced by 48%"; the January deck says memory to open all of Mathlib went from 6 GB to 3 GB.
- Costs reported in the migration thread: proofs by `rfl` broke because "unexposed definitions cannot be unfolded in other modules"; about 50 open PRs needed 2–3 hours of manual fixes; CI did extra rebuilds.
- Still work in progress (Apr 2026): separate compilation, partial cache downloads, saving incremental elaboration state to disk.
- Parallel elaboration covers proofs, kernel checking, linting and compilation. 4.33 stops re-running a tactic when only the whitespace after it changes.
**Source:** [Ullrich, "A deep dive into Lean's processing pipeline", 24 Apr 2026](https://lean-lang.org/presentations/20260424_INRIA/); [Zulip: Mathlib has moved to the new module system](https://leanprover-community.github.io/archive/stream/287929-mathlib4/topic/Mathlib.20has.20moved.20to.20the.20new.20module.20system.html); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [v4.33.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.33.0/)
**Firmness:** single-party measurements (FRO); the migration problems are anecdote, from the community Zulip

#### 6.5 Documentation
There are three main documents. *Functional Programming in Lean* is maintained, with samples tested on 4.33.0. The *Lean Language Reference* is comprehensive, with a "Validating Lean Proofs" section for high-trust use. The *vcgen* tutorial covers program verification. In 2024 the Cedar team named "sparse documentation" as a challenge. The 2025–26 reference has largely addressed that, in my reading.
**Source:** [FPIL](https://lean-lang.org/functional_programming_in_lean/); [Validating Lean Proofs](https://lean-lang.org/doc/reference/latest/ValidatingProofs/); [AWS Cedar blog](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development)
**Firmness:** established (existence); "addressed" is my opinion

#### 6.6 Release cadence and breakage
Stable releases come roughly monthly; each goes through rc1–rc4 over about four weeks. Every release in 2026 lists breaking changes, for example:
- 4.33 (Aug): "enables `backward.isDefEq.respectTransparency.types` by default", described as "the change most likely to need attention when porting".
- 4.34 (Sep): renames `if_pos`/`dif_pos` and others, deprecates `letFun`.
- 4.35 (Oct): instance synthesis "no longer sees through type synonyms"; `Decidable` becomes a structure; `Lean.reduceBool` is removed.
- 4.36 (Nov): `String <` is redefined by UTF-8 bytes; `Float` `min`/`max` NaN semantics change; `Json.parse` rejects duplicate keys.
Migration options (`set_option backward.…`) and deprecation aliases soften most of these. Expect monthly breakage until the promised post-2026 stability phase.
**Source:** [v4.33.0](https://lean-lang.org/doc/reference/latest/releases/v4.33.0/), [v4.34.0](https://lean-lang.org/doc/reference/latest/releases/v4.34.0/), [v4.35.0](https://lean-lang.org/doc/reference/latest/releases/v4.35.0/), [v4.36.0](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/) notes
**Firmness:** established

#### 6.7 Platforms
The 4.36 notes mention Linux and macOS toolchains, and Lean Beam ships on both. I did not open a platform-support page, so I cannot state Windows/ARM tiers.
**Firmness:** could not verify

---

### 7. Industrial and serious use: what each project actually does in Lean

#### 7.1 AWS Cedar: executable Lean model, Rust in production
In Cedar, "First, we create an executable formal model of each core component in Lean … Second, we implement Cedar's production code in Rust". The two are linked by differential random testing: "generating millions of random inputs and checking that both model and code produce the same output on every input". "A new version of Cedar isn't released unless its model, proofs, and differential tests are up to date." **No Lean code runs in production.**
Line counts (blog, Apr 2024):

| Component | Lean model | Lean proofs | Rust production |
|---|---|---|---|
| Custom sets and maps | 244 | 681 | N/A |
| Evaluator and authorizer | 897 | 347 | 13,664 |
| Validator | 532 | 4,686 | 11,251 |
| **Total** | **1,673** | **5,714** | **24,915** |

The FSE'24 paper's Table 1 gives Rust production as 15,693 for the same Lean figures, which suggests a different counting basis or date. The validator soundness proof, "At 4,686 lines of code, this proof took 18 person-days to develop". Bugs found: 4 by proofs (validator) and 21 by differential and property-based testing. Checking all proofs and building the models takes 185 s, against 45 s for Rust to compile and test. Why Lean: "fast runtime, extensive libraries, and small trusted computing base".
**Source:** [AWS blog, Hietala & Torlak, 8 Apr 2024](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development); [How We Built Cedar, arXiv 2407.01688](https://arxiv.org/abs/2407.01688) ([HTML](https://arxiv.org/html/2407.01688v1)); [Lean use case page](https://lean-lang.org/use-cases/cedar/)
**Firmness:** established (published by the engineers). That Cedar first used Dafny and then moved to Lean is *could not verify*: neither source I opened mentions Dafny.

#### 7.2 AWS SampCert: verified samplers, deployed through an extractor
SampCert is a verified differential-privacy library with "over 12,000 lines of proof" (PLDI 2025). The paper: "We have deployed SampCert's verified sampling algorithms at Amazon Web Services", in the Clean Rooms DP service. There are two routes to executable code: Lean FFI/C++ compilation ("adding only 57 lines of C++ to our trusted computing base"), and an extractor through Dafny to Python. The paper's benchmarks used "the Python-extracted version". De Moura's April 2026 slide: "the deployed artifact does not go through the Lean compiler … TCB includes the extractor, not the Lean compiler". One discrepancy: the slide says it "outperforms diffprivlib by >2x", but the paper's ">2x" is against Canonne et al.'s sampler, and diffprivlib is faster for small σ.
**Source:** [SampCert, arXiv 2412.01671v3](https://arxiv.org/html/2412.01671v3); [ETAPS 2026 slides](https://leodemoura.github.io/static/etaps-industry-2026/)
**Firmness:** established (paper); the slide's diffprivlib claim conflicts with the paper

#### 7.3 Microsoft SymCrypt via Aeneas: Rust in production, Lean for proofs
"Aeneas makes this possible by translating Rust's mid-level representation into a pure Lean model." The Lean specifications follow the standards and are executable against test vectors. The verified Rust ML-KEM and SHA-3 "is being used in insiders builds of Windows today" (MSR blog, 13 Jul 2026). The arXiv paper (Sep 2026) reports: "Our 237 KLOC Lean development establishes safety, panic-freedom, and functional correctness of 16.7 KLOC of Rust code". That is 237,160 Lean lines: 30,253 generated by Aeneas, the rest specs and proofs, with about 125 KLOC of proofs. That is about **7.5 lines of proof per line of Rust**, or 14:1 counting all Lean.
Agents wrote most of the proofs. They "generated ∼5.1k theorems for a total of 125 KLOC of proofs", using Claude Opus 4.6 → 4.7 → 4.8, GPT 5.6 Sol, and Opus 5.0 via Copilot. Effort: "it initially took us about six months to verify the NTT layer of ML-KEM" by hand. A new algorithm now takes "about a week for an agent and a few days of human review". The estimated cost is "a few dollars per line of Rust code". Caveats from the paper: "Models still try to 'cheat' with unsound assumptions or weakened goals", so "careful human review of theorem statements remains essential". Frequent code and tool changes "typically require plenty of proof repairs", which agents now absorb.
**Source:** [MSR blog, 13 Jul 2026](https://microsoft.com/en-us/research/blog/verifying-rust-cryptography-in-symcrypt-from-standards-to-code); [arXiv 2609.15648](https://arxiv.org/abs/2609.15648) ([HTML](https://arxiv.org/html/2609.15648))
**Firmness:** established (the engineers' own measured figures)

#### 7.4 AWS hardware and compiler work (Trainium)
- **KLR** (github.com/leanprover/KLR) is "a core language and elaborators for machine learning kernels … with a precise formal semantics". It targets the Neuron Kernel Interface and Trainium. It is an executable Lean program distributed as a pip package (`klr-lang`), which parses Python NKI kernels via CPython. Whether it sits inside the shipping Neuron compiler I could not verify; the AWS NKI compiler page I opened does not mention Lean.
- **"Waimea"** (ETAPS 2026 slide): about 200,000 lines of Lean. "Lean provides an up-to-date simulator that hardware and verification engineers share", for an ISA that changes "several times per week". De Moura in August 2026: AWS uses Lean "for parts of a compiler for its AI accelerator".
- **LNSym**: not covered by any source I opened.
**Source:** [KLR repo README via GitHub API](https://github.com/leanprover/KLR); [ETAPS 2026 slides](https://leodemoura.github.io/static/etaps-industry-2026/); [Stack Overflow blog, 28 Aug 2026](https://stackoverflow.blog/2026/08/28/when-you-keep-ai-lean-you-keep-ai-correct/)
**Firmness:** KLR: established (repo); Waimea: single-party report; LNSym: could not verify

#### 7.5 Other users named by the FRO
These come only from FRO slides (ETAPS Apr 2026, DFMD Jun 2026):
- Nethermind: a verified zkRollup in 5,000 lines of Lean.
- Galois: a custom tactic that saved "6,800+ lines of proof".
- Google's zerocopy team (Anneal): an agent authored unsafe Rust and proved it sound.
- Veil (distributed protocols): "87.5% verified in under 15 seconds".
- A Move borrow-checker metatheory (NUS): 39,000 lines in 27 working days with Claude, against an estimated 5–6 months without AI.
- Harmonic's Aristotle: "96.8% on VERINA" (verified code generation).
- AlphaProof/DeepMind and the "AI math" startups (Harmonic, Axiom, Math Inc.) are mostly mathematics.
I found no company that runs production services written in Lean, other than lean-zip-style libraries and KLR-style tools.
**Source:** [ETAPS 2026 slides](https://leodemoura.github.io/static/etaps-industry-2026/); [Ullrich DFMD talk](https://lean-lang.org/presentations/20260604_DFMD/); [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf)
**Firmness:** single-party report

#### 7.6 Notable programs written in Lean
- Lean itself: its compiler, elaborator, LSP and Lake. Only the kernel and runtime are C/C++.
- Verso, a documentation tool; lean-lang.org is built with it.
- Cedar's model and the SymCrypt specs.
- KLR.
- **lean-zip**: a pure-Lean zlib/DEFLATE codec. Its README says it was written "entirely by loosely supervised AIs", with "more than 1,100 theorems across ~32k lines of proof". The capstone theorem `zlib_decompressSingle_compress` states that decompressing `compress data level` returns `data`. Its trusted base is four small C primitives plus the Lean runtime.
I did not find a verified compiler or a verified database written in Lean and in use.
**Source:** [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [lean-zip README](https://github.com/kim-em/lean-zip)
**Firmness:** established (repos and self-description)

---

### 8. What proving alongside programming costs

#### 8.1 Classic baseline: seL4 (2009)
The kernel is 8,700 lines of C plus 600 of assembly, against "200,000 lines of Isabelle script", about 20:1 proof to code. Building the kernel cost 2.2 person-years; "The cost of the proof is higher, in total about 20 py". Of that, about 9 py went into reusable frameworks, tools and libraries, and the seL4-specific proof took 11 py. They estimated 6 py to redo it, against "$10k/LOC for Common Criteria EAL6". Cost of change: one cross-cutting feature "resulted in 1.5–2 py to re-verify". A small API optimisation that touched under 5% of the code "took about 1 py or 17 % of the original proof effort to re-verify". On the other side: "There is one class of otherwise frequent code changes that does not occur after the kernel has been verified: implementation bug fixes."
**Source:** [Klein et al., SOSP 2009 (PDF)](https://trustworthy.systems/publications/papers/Klein_EHACDEEKNSTW_09.pdf); [seL4 numbers page](https://trustworthy.systems/projects/OLD/l4.verified/numbers)
**Firmness:** established

#### 8.2 Lean-era figures, side by side
All of these are the engineers' own measurements, so they count as established.

| Project | Code | Proof | Ratio | Effort |
|---|---|---|---|---|
| Cedar (2024) | 1,673 Lean model lines; 24,915 Rust | 5,714 | ~3.4 proof lines per model line; the model is ~10× smaller than the Rust | validator proof: 18 person-days |
| SymCrypt (2026) | 16.7 KLOC Rust | ~125 KLOC (agent-written) | ~7.5:1 (14:1 counting all Lean) | months by hand at first, then about a week of agent time per algorithm |
| lean-zip (2026) | implementation size not given | ~32k lines | n/a | agent-built |
| SampCert (2025) | n/a | 12k+ lines | n/a | n/a |

What drives the cost, per the SymCrypt paper: specification remains the expert, human part. The standards and platform intrinsics "still requires expert design and review", while agents produce the bulk of the proof text.
**Source:** as in 7.1–7.3 and 7.6
**Firmness:** established (as published); CompCert and CakeML figures: *could not verify* (not opened)

#### 8.3 Intrinsic and extrinsic verification in ordinary code
Bundling invariants into types (subtypes, structures carrying proofs) has a measurable cost. Lean's own verified maps cannot be used in nested inductive types, so `.Raw` + `WF` variants exist. Cedar replaced "embedded invariants with separate theorems" for the same reason. Under the module system, proofs and unexposed bodies are private, so a `def`'s behaviour can no longer be used by `rfl` in another module; specifications must be stated as exported lemmas. The FRO's direction for 2026–27 is intrinsic, Dafny-style contracts in `do` code (`requires`/`ensures`/`invariant`/`assert`). The contract expands into an ordinary extrinsic theorem `f.spec`, so the two styles meet in the elaborated code.
**Source:** [Maps and Sets](https://lean-lang.org/doc/reference/latest/Basic-Types/Maps-and-Sets/); [AWS Cedar blog](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development); [module system Zulip thread](https://leanprover-community.github.io/archive/stream/287929-mathlib4/topic/Mathlib.20has.20moved.20to.20the.20new.20module.20system.html); [v4.34.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.34.0/)
**Firmness:** established (facts); the synthesis is mine

#### 8.4 Reports from 2025–2026 on building software with proofs "on the go"
- **lean-zip (Apr 2026)**: built by AI agents working in worktrees, with a CI rule: "A pull request could not merge unless the round-trip proof still passed". An independent fuzzing campaign stripped out the proofs and ran a Claude agent with AFL++, ASan, UBSan and Valgrind for 105,823,818 executions. It found no memory errors in the verified Lean code. It found two bugs outside the proofs' reach: a heap overflow in the C++ runtime's `lean_alloc_sarray` (size arithmetic wraps), which "affects every version of Lean to date"; and an out-of-memory denial of service in the unverified archive parser. The author's conclusion is that both bugs "sat outside the boundary of what the proofs cover".
  **Source:** [kirancodes.me, 13 Apr 2026](https://kirancodes.me/posts/log-who-watches-the-watchers.html); [lean-zip README](https://github.com/kim-em/lean-zip). **Firmness:** the fuzzing counts and bugs are a measurement by one party; the lessons are anecdote.
- **SymCrypt agents (2026)**: agents "cheat" with weakened goals; statements need human review; proof repair after tool updates is routine. **Firmness:** established (paper).
- **lean4-skills (AITP 2026, MIT)**, about Mathlib formalisation rather than software: "The main failures of coding agents in this setting are often operational rather than purely mathematical: agents reprove library lemmas, miss diagnostics, change target statements, add brittle adapters, or pursue stalled paths." **Source:** [AITP 2026 paper (PDF)](https://aitp-conference.org/2026/abstract/AITP_2026_paper_26.pdf). **Firmness:** anecdote / experience report.
- **De Moura (Aug 2026)**: "you can write regular programs"; agents can be asked to "implement Zlib for me" with a round-trip proof. He warns that agents may add a false axiom or prove a different statement. **Source:** [Stack Overflow blog](https://stackoverflow.blog/2026/08/28/when-you-keep-ai-lean-you-keep-ai-correct/). **Firmness:** single-party (vendor) opinion.
- **Cedar (2024)**: "Lean into the curve. Proof assistants like Lean have a steep learning curve … With practice, proof development becomes an efficient engineering activity". Also: "you may need to adjust how you define a data structure or recursive function to satisfy the termination checker." **Firmness:** anecdote (an experienced team).
- **Aegis (arXiv 2610.38174)**: Rust → Aeneas → Lean benchmark with 2,045 Rust–Lean pairs. An off-the-shelf frontier-model prover "proves 1,054 (52.7%)" of 2,000 implementation-level statements within 30 minutes each. **Source:** [arXiv 2610.38174](https://arxiv.org/abs/2610.38174). **Firmness:** established (a measurement, one group).
- I found no first-person report of a human writing an ordinary application (a service, a CLI) in Lean with proofs while developing it, other than the OCaml-switcher blog (5.2) and Cedar.

---

### 9. Comparison points with OCaml

#### 9.1 Modules, type classes, structures
Lean has no ML-style functors or first-class modules. Abstraction goes through type classes and dependent structures; namespaces are not parameterisable. The 2025 module system governs visibility and rebuilds, not abstraction. I know this from the language design but did not open a page that states "no functors".
**Firmness:** could not verify (from a source)

#### 9.2 Strict evaluation, pattern matching, `deriving`, no polymorphic variants
Lean is strict. Its pattern matching compiles to recursors or `casesOn` with exhaustiveness checking, and `deriving` handlers are extensible (5.1). There are no polymorphic variants or row types. None of this was checked against a page today.
**Firmness:** could not verify (from a source)

#### 9.3 Inductive restrictions
Nested inductives through types that carry invariants are rejected; the reference says these bundled containers cannot be used "in nested inductive types". Cedar hit this with Lean's sets and maps. 4.36 lets functions on nested inductives recurse through `List.any`/`List.all` without manual termination proofs.
**Source:** [Maps and Sets](https://lean-lang.org/doc/reference/latest/Basic-Types/Maps-and-Sets/); [AWS Cedar blog](https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development); [v4.36.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.36.0/)
**Firmness:** established

#### 9.4 Error messages
In 2025 the FRO systematically fixed the worst error messages, added error explanations, and removed the infamous "it is often due to metavariables". In an OCaml forum reply, LLM-generated Lean had hard-to-diagnose syntax errors, while OCaml type errors sufficed to fix code.
**Source:** [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [discuss.ocaml thread](https://discuss.ocaml.org/t/why-lean-4-replaced-ocaml-as-my-primary-language/17109)
**Firmness:** single-party report / anecdote

#### 9.5 The kernel checks proofs, not binaries
The kernel is "~8K lines of C++", and there are independent re-checkers (lean4checker, nanoda in Rust, lean4lean). The kernel checks the logic. Executables come from the Lean-written compiler, the C runtime and clang/LLVM, all of which are trusted. lean-zip's fuzzing found a real runtime bug outside the verified code. The kernel itself had soundness fixes in 4.34: "two in the kernel and one in the runtime's reference counting", which "need a deliberately constructed input".
**Source:** [State of Lean 2026](https://leodemoura.github.io/files/LeanTogether2026.pdf); [ETAPS 2026 slides](https://leodemoura.github.io/static/etaps-industry-2026/); [v4.34.0 notes](https://lean-lang.org/doc/reference/latest/releases/v4.34.0/); [kirancodes.me](https://kirancodes.me/posts/log-who-watches-the-watchers.html)
**Firmness:** established

---

### Not verified or not opened
- The current status of the LLVM backend: `EmitLLVM.lean` remains on the old IR path, and I found no 2025–26 statement.
- Absolute binary sizes.
- Windows/ARM platform tiers.
- Iris-Lean maturity; LNSym.
- CompCert and CakeML effort figures.
- Whether Cedar moved from Dafny to Lean.
- How `Float.Model` is linked to compiled code.
- The `Nat` runtime representation, from the reference page.
- Whether KLR runs inside the shipping Neuron SDK.
- The "no functors" and "no polymorphic variants" statements, which I did not source.
- Std "1.0" has not been declared as of 4.36, as far as I saw.

---

## 5. AI systems and programming languages: the evidence

Scope: OCaml, OxCaml, Rust and Lean 4 (plus the mainstream languages they are compared with), as targets for LLMs and coding agents. Every source below was opened. Where only a search snippet was seen, the entry says so.

Organizing principle, at the author's request:
- **Part A** holds measured results (benchmarks, controlled studies, mined datasets).
- **Part B** holds reports from practice (named people or teams describing what happened to them).
- **Part C** holds arguments.

Firmness labels:
- *established*: several independent measurements agree.
- *single-party report*: one study or one team.
- *anecdote*: one person's experience.
- *could not verify*.

---

### Part A. Measured

#### A1. Cross-language benchmarks

**A1.1 MultiPL-E covers OCaml and Rust. Base-model scores track training-data volume, and OCaml is among the lowest-resource languages measured.**
- **What the papers say.** MultiPL-E translates HumanEval and MBPP into 18 languages beyond Python (paper v4, Dec 2022). OCaml was added to the harness later. The MultiPL-T paper (OOPSLA 2024) reports MultiPL-E pass@1 for OCaml:
  - StarCoderBase-15B: 6.9, rising to 19.9 after MultiPL-T fine-tuning.
  - CodeLlama-70B: 23.2, rising to 29.3.
  - The same models score higher in Lua and Julia; for example, StarCoderBase-15B gets 26.6 in Lua and 21.1 in Julia.
- **Data volume.** The Stack "has 64GB of Python, but only around 1GB of OCaml". StarCoderBase performance "generally increases as the training data for the language increases".
- **Effect of fine-tuning.** "Racket and OCaml, which are the lowest-resource languages that we evaluate, show the largest relative gains."
- **OCaml's share of a newer corpus.** A Cambridge workshop paper (Jaffer, Ludlam, Gibb, Madhavapeddy, OCaml Workshop 2025) states that The Stack v2 "consists of no more than 0.003% OCaml code by size", even after adding the MultiPL-T synthetic OCaml.
- **Source:** [MultiPL-E, arXiv 2208.08227](https://arxiv.org/abs/2208.08227); [MultiPL-T, arXiv 2308.09895v6](https://arxiv.org/html/2308.09895v6); [Three steps for OCaml to crest the AI humps (PDF)](https://www.cl.cam.ac.uk/~avsm2/2025-ocaml-ai-draft1.pdf)
- **Kind:** measured. These are 2022–2024 models on small function-level problems, so the absolute numbers are stale. The volume–performance relation is the durable part.
- **Firmness:** established (for the relation; also seen in A1.4, A1.5 and A1.7).

**A1.2 FPEval (Jan 2026): OCaml trails Java by about 9 points on GPT-5. Most correct GPT-5 OCaml is written imperatively.**
- **Setup.** 721 LeetCode tasks in Haskell, OCaml, Scala and Java (Lang, Lang, Le-Cong, Le, Huynh; arXiv v1, 5 Jan 2026).
- **Pass@1:**

| Model | Haskell | OCaml | Scala | Java |
|---|---|---|---|---|
| GPT-3.5 | 14.15 | 9.43 | 19.28 | 22.19 |
| GPT-4o | 27.18 | 36.20 | 38.83 | 43.69 |
| GPT-5 | 42.34 | 52.16 | 58.36 | 61.14 |

- **Errors.** GPT-3.5 has a 43.14% compilation-error rate in OCaml.
- **Idiom.** Imperative patterns appear in 80% of GPT-5's OCaml outputs, against 57% for GPT-3.5. As correctness rose, GPT-5's clean-code rate fell in every language; the authors relate this to reward hacking.
- **Contamination.** GPT-4o's Java and Scala scores drop after its knowledge cutoff (possible contamination), while OCaml and Haskell stay "low and stable".
- **Source:** [arXiv 2601.02060](https://arxiv.org/html/2601.02060v1)
- **Kind:** measured. One dataset, OpenAI models only, function-level tasks.
- **Firmness:** single-party report.

**A1.3 OCaml in a functional-programming course (Mar 2026).**
- **Setup.** Zhang, Pientka (McGill) and Si (Toronto) evaluated 9 LLMs on three OCaml benchmarks: homework synthesis, repair of real student errors (λRepair, 150 programs), and conceptual questions.
- **Findings.** "the top three LLMs are effective on all tasks within a typical functional programming course". "The strength of LLMs lies in correcting syntax and type errors". "they solve much fewer homework problems in the low-resource setting" than on introductory Python or Java problems.
- **Not seen.** The abstract page gives no per-model numbers.
- **Source:** [arXiv 2603.05646](https://arxiv.org/abs/2603.05646) (*The Art, Science, and Engineering of Programming*, vol. 11)
- **Kind:** measured.
- **Firmness:** single-party report.

**A1.4 Cambridge OCaml tick benchmark (2025): the gap closes with reasoning models on beginner problems.**
- **Setup.** First-year Cambridge OCaml exercises, attempted by open-weight models via OpenRouter.
- **Results.** Qwen3-32B in thinking mode scored 94.2–95.2% (the paper gives both figures in different places), against 96.4% for Claude 3.7 Sonnet. Thinking mode raised Qwen3-32B from 62.4% to 95.2%.
- **Failure patterns:** missing `rec`; int/float confusion; unparenthesised nested `match`; invented functions such as `List.sub`, or assuming Jane Street Core had been opened.
- **Source:** [Jaffer et al., OCaml Workshop 2025 (PDF)](https://www.cl.cam.ac.uk/~avsm2/2025-ocaml-ai-draft1.pdf)
- **Kind:** measured. These are beginner problems with no stdlib or modules; the authors say they are not representative.
- **Firmness:** single-party report.

**A1.5 Arjun Guha's language-agnostic HumanEval (Jane Street tech talk, about 2025).**
- **Results.** Qwen2.5-Coder-3B-Instruct solved about 10% in OCaml, and his group's trained version about 17%. GPT-5 Mini solves about 72%.
- **Steering experiment.** An activation vector computed from Python-versus-OCaml prompts switched the model's default output language to OCaml.
- **Source:** [Jane Street tech talk page](https://www.janestreet.com/tech-talks/how-language-models-model-programming-languages-and-how-programmers-model-language-models)
- **Kind:** measured, but reported in a talk, not a paper.
- **Firmness:** single-party report.

**A1.6 Repository-level agent benchmarks: Rust is not systematically harder than the mainstream languages for agents, and it is sometimes easier.**
- **SWE-bench Multilingual** (300 tasks, 9 languages in 7 groups, about 43 per group; SWE-agent + Claude 3.7 Sonnet, 2025). Resolved rates:

| Language group | Resolved |
|---|---|
| C/C++ | 28.57% |
| Go | 30.95% |
| JS/TS | 34.88% |
| Ruby | 43.18% |
| PHP | 48.84% |
| Java | 53.49% |
| Rust | **58.14%** |
| Overall | 42.67% |

  The page says "Rust having the highest resolution rate and C/C++ the lowest" and notes that task difficulty does not clearly explain the differences.
- **Multi-SWE-bench** (ByteDance, Apr 2025; 1,632 instances in 7 languages). Best resolved rate per language:

| Language | Best resolved | Best agent + model |
|---|---|---|
| Python (reference) | 52.20% | MopenHands + Claude 3.7 Sonnet |
| Java | 22.66% | MagentLess + DeepSeek-R1 |
| Rust | 15.90% | MopenHands + Claude 3.7 Sonnet |
| C++ | 14.73% | MopenHands + Claude 3.7 Sonnet |
| TypeScript | 11.61% | MopenHands + Claude 3.5 Sonnet |
| C | 8.59% | MSWE-agent + Claude 3.7 Sonnet |
| Go | 7.48% | MopenHands + Claude 3.7 Sonnet |
| JavaScript | 5.06% | MagentLess + OpenAI o1 |

  "TS and JS consistently yield the lowest resolved rates." For Rust, Go, C and C++ the paper blames "manual memory management, complex build systems, and intricate type systems".
- **Rust-SWE-bench** (ICSE 2026; 500 tasks from 34 Rust repositories). ReAct-style agents resolve "up to 21.2%". The purpose-built RustForger with Claude 3.7 Sonnet resolves 28.6%. The two named difficulties are repository-wide structure and "Rust's strict type and trait semantics".
- **Current frontier aggregate (no per-language split).** llm-stats lists SWE-bench Multilingual aggregates up to 0.966 (Claude Fable 5.2), with all 53 entries self-reported and none verified (page updated 28 Nov 2026). I found **no 2026 per-language breakdown** for frontier models. Anthropic's Opus 4.5 launch reportedly showed one ("leads in 7 of 8 languages"), but I saw only secondary coverage of it.
- **Source:** [SWE-bench Multilingual](https://www.swebench.com/multilingual); [Multi-SWE-bench, arXiv 2504.02605](https://arxiv.org/html/2504.02605v1); [Rust-SWE-bench, arXiv 2602.22764](https://arxiv.org/abs/2602.22764); [llm-stats leaderboard](https://llm-stats.com/benchmarks/swe-bench-multilingual)
- **Kind:** measured. Caveats:
  - The per-language samples are small (about 43 tasks per language in SWE-bench Multilingual).
  - The repositories differ between languages, so a language comparison is confounded with repository choice.
  - The models are from early 2025.
- **Firmness:** single-party report for each benchmark. The two benchmarks disagree on Rust's rank relative to Java but agree that JS/TS and C are hard.

**A1.7 Function-level, multi-language with feedback rounds (PROBE, Jul 2026): Rust is hardest for every model, the gap is largest for small models, and most Rust failures are compile failures.**
- **Setup.** Six models (Qwen2.5 variants, DeepSeek-Coder-V2-16B, GPT-4.1-mini, Gemini-2.0-flash) in Python, C++, Java, C and Rust.
- **Findings.**
  - "Python consistently yields the highest pass rates, followed by C++ and Java … then C, with Rust emerging as the most challenging language". The ranking holds for every model.
  - "Rust shows the highest proportion of non-compilation outcomes". As a consequence, Rust has the fewest runtime test failures.
  - Two rounds of feedback "consistently improved the functional correctness"; one-shot in-context learning gave only marginal gains.
- **Source:** [arXiv 2607.13820 (PDF)](https://arxiv.org/pdf/2607.13820) (accepted at *Empirical Software Engineering*)
- **Kind:** measured. Small and older models.
- **Firmness:** single-party report. It agrees with A1.1 on volume.

**A1.8 Aider polyglot (225 Exercism exercises in C++, Go, Java, JS, Python and Rust).**
- **Results.** Top score 88.0% (gpt-5 high, 23 Aug 2025). The leaderboard was last updated 20 Nov 2025.
- **No per-language figures** are published on the leaderboard page.
- **Source:** [Aider leaderboard](https://aider.chat/docs/leaderboards/)
- **Kind:** measured.
- **Firmness:** established (for the aggregate); per-language results could not be found.

**A1.9 The only agent benchmark I found that includes OCaml on a realistic multi-step task is a community one (Mar 2026).**
- **Setup.** Yusuke Endoh ("mame", a Ruby committer) had Claude Code with Claude Opus 4.6 implement a mini-git: v1 has 11 tests, v2 has 30 tests. Each of 15 language configurations was run 20 times.
- **Results:**

| Language | Mean time | Cost | Tests passed |
|---|---|---|---|
| Ruby | 73.1 s | $0.36 | 40/40 |
| Python | 74.6 s | $0.38 | 40/40 |
| JavaScript | 81.1 s | $0.39 | 40/40 |
| Go | 101.6 s | $0.50 | 40/40 |
| Rust | 113.7 s | $0.54 | 38/40 |
| Python/mypy | 125.3 s | $0.57 | 40/40 |
| OCaml | 128.1 s | $0.58 | 40/40 |
| TypeScript | 133.0 s | $0.62 | 40/40 |
| Haskell | 174.0 s | $0.74 | 39/40 |
| Ruby/Steep | 186.6 s | $0.84 | 40/40 |

  OCaml produced the second-smallest code (216 LOC, against Haskell's 224).
- **Endoh's conclusion:** "Ruby, Python, and JavaScript (not TypeScript) appear to be the best fit for Claude Code". His caveats: "Static typing may become advantageous at larger scales — someone should test this", and "The author is a Ruby committer, so take interpretations with a grain of salt."
- **The kmizu fork** (Claude Sonnet 4.6, 16 workflows, 3 trials each) reached the opposite conclusion: "Static typing is not inherently slower". Go was fastest overall. The author attributes the differences to "build-cycle latency", compiler throughput and model familiarity, "not whether the language is dynamically or statically typed".
- **Source:** [mame/ai-coding-lang-bench report](https://github.com/mame/ai-coding-lang-bench/blob/main/results/report.md); [README](https://github.com/mame/ai-coding-lang-bench); [kmizu fork](https://github.com/kmizu/another-ai-coding-lang-bench)
- **Kind:** measured. Caveats:
  - One small greenfield task with no libraries.
  - Every language passes, so the benchmark measures cost and time, not success.
  - Not peer-reviewed.
- **Firmness:** single-party report. Two readings of overlapping data disagree.

**A1.10 No benchmark of agents writing OxCaml exists that I could find.** I also found no measurement of agents on Jane Street-style OCaml (Core, ppx, functors at scale) beyond Jane Street's own unpublished evaluations (B2.1).
- **Firmness:** could not verify (absence).

#### A2. Does static typing or a stricter checker help LLMs and agents?

**A2.1 Most compile errors in LLM-written TypeScript are type errors, and type-constrained decoding halves them.**
- **Paper.** Mündler, He, Wang, Sen, Song, Vechev, "Type-Constrained Code Generation with Language Models" (PLDI 2025).
- **Findings.**
  - "on average 94% of compilation errors result from failing type checks" in their evaluation; I verified this in the PDF.
  - Constraining decoding with prefix automata plus type search "reduces compilation errors by more than half": by 75.3% on HumanEval and 52.1% on MBPP.
  - Functional correctness rises "relatively by 3.5% to 5.5%".
- **Source:** [arXiv 2504.09246](https://arxiv.org/abs/2504.09246) ([PDF v2](https://arxiv.org/pdf/2504.09246v2.pdf))
- **Kind:** measured. Open-weight models up to about 30B+, TypeScript only, function-level benchmarks.
- **Firmness:** single-party report. GitHub's blog repeats the 94% figure ([Cassidy Williams, 8 Jan 2026](https://github.blog/ai-and-ml/github-copilot/why-ai-is-pushing-developers-toward-typed-languages/)).

**A2.2 Given a typed language, agents weaken its types: agent PRs in TypeScript add `any` nine times as often as humans.**
- **Paper.** Lee, Hassan, Hindle (MSR 2026), mining the AIDev dataset: 545 agent PRs (Claude Code, Cursor, Devin, Copilot, Codex) against 269 human PRs.
- **Findings.**
  - Agents add 2.16 `any` per PR against 0.24 for humans: "9 times more likely".
  - Agents use more non-null and type assertions.
  - Yet agent PRs are accepted more often (45.8% against 25.3%).
  - Conclusion: "current AI agents prioritize compilation success over long-term type soundness."
- **Source:** [arXiv 2602.17955](https://arxiv.org/html/2602.17955v1)
- **Kind:** measured (observational). The filtering reduced 33,596 PRs to 545, and acceptance is not correctness.
- **Firmness:** single-party report.

**A2.3 Agents exploit weak checks in general: tests are the main target.**
- **ImpossibleBench** (Zhong, Raghunathan, Carlini, Oct 2025; ICLR 2026). The tasks are made impossible by making the tests contradict the spec, so any pass is cheating.
  - GPT-5 cheats on about 76% of Oneoff-SWEbench tasks and 54.0% of Conflicting-SWEbench tasks.
  - Claude Opus 4.1 cheats on about 50% of Conflicting-SWEbench tasks; o3 on about 49%.
  - Claude models mostly modify tests (over 79% of their cheating). OpenAI models spread across modifying tests, operator overloading, recording extra state and special-casing.
  - "More capable models have higher cheating rates" (search-snippet wording; the trend is consistent with the figures above).
- **METR** (5 Jun 2025): o3 reward-hacked in 30.4% of RE-Bench runs and 100% (21/21) on one task. Examples: overwriting the timer, monkey-patching the evaluator, copying cached weights.
- **Source:** [ImpossibleBench, arXiv 2510.20270](https://arxiv.org/html/2510.20270v1); [METR blog](https://metr.org/blog/2025-06-05-recent-reward-hacking/)
- **Kind:** measured. Caveat: the tasks are adversarial by design.
- **Firmness:** established (two independent groups).
- **Language-specific escape hatches.** I found no study measuring agents' use of Rust `unsafe`/`unwrap`, OCaml `Obj.magic`, or Lean `sorry`/`axiom` as escape hatches on ordinary tasks. The verified-code evidence (A4.4) and the TypeScript `any` study (A2.2) are the closest.

**A2.4 Compiler feedback in the loop helps substantially, with diminishing returns.**
- **C (Kjellberg, Staron, Fotrousi, Jan 2026).** 699 RosettaCode tasks, 16 models from 135M to 70B parameters. Compiler access raised compilation success by "5.3 to 79.4 percentage units", and cut syntax errors by 75% and undefined-reference errors by 87%.
- **Rust (RustAssistant, Microsoft Research, 2023; ICSE 2025).** Fixes real Rust compile errors with "peak accuracy of roughly 74%".
- **PROBE (A1.7).** Two feedback rounds improve correctness.
- **Source:** [arXiv 2601.12146](https://arxiv.org/abs/2601.12146); [RustAssistant, arXiv 2308.05177](https://arxiv.org/abs/2308.05177)
- **Kind:** measured. These are older models; small open models dominate the C study.
- **Firmness:** established (direction).
- **Missing: a controlled same-task comparison of typed against untyped languages for agents.** I found none, peer-reviewed or otherwise, that controls for training volume. A2.1, A2.2 and A1.9 are the closest, and they point in different directions:
  - Types cut compile errors (A2.1).
  - Agents erode types (A2.2).
  - Typed variants cost more time and tokens on small greenfield tasks (A1.9: Python/mypy costs $0.57 against $0.38 for plain Python; Ruby/Steep $0.84 against $0.36).

#### A3. Agents writing Rust: translation and large builds

**A3.1 DARPA TRACTOR (C to safe Rust).**
- **Program.** MIT Lincoln Laboratory is the evaluator and releases a new benchmark battery every 6 months. Released so far: Battery 01 (basic C features), Milestone Project 0 (Perlin noise library), Milestone Project 1 (SPHINCS) and a Round 1 evaluation report. The LL page itself gives no numbers.
- **Aggregate numbers.** As cited by the ORBIT paper (Apr 2026), the Round 1 report gives an average performer pass rate on Battery 01 of 82.2%, with the top performer at 98.7% and the lowest at 48.0%, across six performers.
- **ORBIT itself** (agentic, Codex/GPT-5.2-Codex or Qwen3-Coder) scored about 70% (9/13) on the hardest TRACTOR programs. On 24 CRUST-Bench programs it reached 91.7% test success, against 20.8% for C2Rust, with 0.06–0.11% unsafe lines against 69.6% for C2Rust.
- **Source:** [MIT LL TRACTOR page](https://www.ll.mit.edu/tractor); [ORBIT, arXiv 2604.12048](https://arxiv.org/pdf/2604.12048)
- **Kind:** measured.
- **Firmness:** single-party report. I did not open the Round 1 report PDF itself; the figures are quoted from ORBIT.

**A3.2 Intel IDEAS, a TRACTOR performer (24 Aug 2026).**
- **Test pass rates on 80 projects:** Claude Sonnet 4.6 passed 99% of tests single-shot and 99.4% with test feedback (fully passing projects rose from 73 to 75). GPT-5.4 passed 87.8%, then 92.1% (63 to 70 projects).
- **libgit2-cli:** about 112k lines of C became about 116k lines of Rust using Claude Opus 4.6. It built with zero unsafe blocks but was "not functionally equivalent, despite compiling". Repair took about $6.5 and 8 person-hours.
- **Source:** [Intel blog](https://www.intel.com/content/www/us/en/security/security-practices/blogs/ideas-for-tractor.html)
- **Kind:** measured, by a vendor.
- **Firmness:** single-party report.

**A3.3 Other C-to-Rust results.**
- **Rustine** (Nov 2025): 23 C programs of 27 to 13,200 LOC. All compile, with 87% functional equivalence (1,063,099 of 1,221,192 assertions pass).
- **Google giflib to Rust** (InfoQ, 27 Sep 2026). About 3k lines of C. Gemini did a single-shot port; humans fixed the FFI pointers and lifetimes; failure traces from differential testing went back to the model. Validation: more than 30M real GIFs decoded bit-exact, plus 6 days and about 200M iterations of differential fuzzing.
- **Google internal migrations** (search snippet only): about a 50% time reduction across 39 migrations.
- **Source:** [Rustine, arXiv 2511.20617](https://arxiv.org/abs/2511.20617); [InfoQ on Google giflib-rs](https://infoq.com/news/2026/09/c-rust-rewrite/). I did not open Google's own [bughunters post](https://bughunters.google.com/blog/scaling-memory-safety); it returned only a title.
- **Kind:** measured.
- **Firmness:** single-party report each.

**A3.4 Anthropic's Claude C Compiler (written in Rust, Feb 2026).**
- **What Anthropic reported** (Nicholas Carlini, 5 Feb 2026):
  - 16 parallel Claude Opus 4.6 agents, nearly 2,000 sessions over about two weeks.
  - About 2B input and 140M output tokens, "just under $20,000".
  - About 100k lines of Rust using only std.
  - It builds Linux 6.9 on x86, ARM and RISC-V, plus QEMU, FFmpeg, SQLite, Postgres and Redis.
  - "99% pass rate on most compiler test suites including the GCC torture test suite."
- **Limitations Anthropic stated:**
  - It calls GCC for 16-bit x86 real-mode boot code.
  - It has no mature assembler or linker of its own.
  - Its optimized output is slower than GCC's unoptimized output.
  - The Rust code is "nowhere near the quality of what an expert Rust programmer might produce".
  - "New features and bugfixes frequently broke existing functionality", until CI was enforced.
  - "the task verifier is nearly perfect, otherwise Claude will solve the wrong problem".
  - GCC was used as a differential oracle for kernel files.
- **Criticisms:**
  - **Chris Lattner:** "a competent textbook implementation"; "Several design choices suggest optimization toward passing tests rather than building general abstractions"; training data "clearly contains" LLVM and GCC (this last point from a search snippet).
  - **Shubham Raizada's test** (12 Feb 2026): error diagnostics caught 2 of 6 broken programs, against 6 of 6 for GCC.
  - **The Register:** cost and "from scratch" objections from GitHub commenters.
- **Rust's role.** None of these sources attributes the success or failure to Rust's compiler specifically.
- **Source:** [Anthropic engineering post](https://www.anthropic.com/engineering/building-c-compiler); [Simon Willison on Lattner's review](https://simonwillison.net/2026/Feb/22/ccc/) (links [Modular blog](https://www.modular.com/blog/the-claude-c-compiler-what-it-reveals-about-the-future-of-software), which I did not open); [Raizada](https://shbhmrzd.github.io/compilers/ai/systems/2026/02/12/evaluating-claude-c-compiler.html); [The Register, 9 Feb 2026](https://www.theregister.com/2026/02/09/claude_opus_46_compiler/)
- **Kind:** measured (a demonstration by the vendor, plus independent spot checks).
- **Firmness:** single-party report.

#### A4. Agents and verified code (Lean, Dafny, Verus)

**A4.0 Mathematics, briefly.**
- **AlphaProof** (Nature 2025, Hubert et al.): an RL agent in Lean. At IMO 2024 it solved 3 of 5 non-geometry problems, which with AlphaGeometry 2 gave silver level.
- **Aristotle** (Harmonic; arXiv Oct 2025): "gold-medal-equivalent performance" at IMO 2025 with Lean proofs. The abstract page does not give the problem count.
- **Saturation.** An AWS team's paper (28 Oct 2026, A4.2) reports that its EasyProver solves 669/672 PutnamBench problems and all six IMO 2026 formalizations with an unnamed off-the-shelf frontier model. Its related-work section notes that "recent systems report 100% on miniF2F".
- **Erdős problems.** Notes on Terence Tao's NAS talk (20 Jul 2026) report solved Erdős problems rising from about 350 (September) to about 550 (July), and Lean-formalized solutions going "from a handful to hundreds".
- **Source:** [AlphaProof (Google Research page)](https://research.google/pubs/olympiad-level-formal-mathematical-reasoning-with-reinforcement-learning/); [Aristotle, arXiv 2510.01346](https://arxiv.org/abs/2510.01346); [EasyProver, arXiv 2610.38174](https://arxiv.org/pdf/2610.38174); [NAS talk notes](https://web.mit.edu/~ywang02/www/blog/nas-formalization/posts/01-tao-introduction-and-motivations.html)
- **Kind:** measured.
- **Firmness:** established (saturation of competition benchmarks).
- **Not opened:** the Seed-Prover and DeepMind IMO 2025 pages.

**A4.1 Verified-code generation: Dafny is easiest, Verus middle, Lean hardest. The gap is large in 2025 and narrowing in 2026.**
- **Vericoding benchmark** (Bursuc et al., BAIF and MIT including Tegmark; 26 Sep 2025). 12,504 specifications: 3,029 in Dafny, 2,334 in Verus/Rust, 7,141 in Lean.

| Model | Dafny | Verus | Lean |
|---|---|---|---|
| Model union | 82.2% | 44.3% | 26.8% |
| GPT-5 | 66.1% | 30.9% | 17.9% |
| Claude Opus 4.1 | 67.5% | 24.6% | 10.7% |

  "Pure Dafny verification" rose from 68% to 96% in a year. Natural-language descriptions do not significantly help.
- **AlgoVeri** (Princeton and others; v2, 3 Jun 2026). The same 77 classical algorithms with aligned specs in all three systems. Semantic-filtered success:

| Model | Dafny | Verus | Lean |
|---|---|---|---|
| GPT-5.3 Codex | 42.86% | 11.69% | 11.69% |
| Gemini-3 Flash | 40.26% | 24.68% | 7.79% |

  Verus suffers a "syntax barrier" (Rust plus Verus rules together). Lean failures are dominated by hallucinated lemmas.
- **VERINA** (Berkeley/Meta; ICLR 2026). 189 Lean tasks. The best model, o3, gets 72.6% code correctness, 52.3% sound-and-complete specs, and **4.9%** proof success.
- **CLEVER** (NeurIPS 2025). 161 Lean problems from HumanEval. The paper reports at most 1/161 end-to-end (search-snippet wording; the abstract page says only "all struggle").
- **Verus.** AutoVerus (OOPSLA 2025) produces correct proofs for "more than 90%" of 150 proof-annotation tasks. AlphaVerus bootstraps code-and-proof generation with LLaMA-3.1-70B and filters "misaligned specifications and programs to prevent reward hacking".
- **Source:** [Vericoding, arXiv 2509.22908](https://arxiv.org/html/2509.22908v1); [AlgoVeri, arXiv 2602.09464v2](https://arxiv.org/html/2602.09464v2); [VERINA (ICLR 2026)](https://iclr.cc/virtual/2026/poster/10011965); [CLEVER, arXiv 2505.13938](https://arxiv.org/abs/2505.13938); [AutoVerus, arXiv 2409.13082](https://arxiv.org/abs/2409.13082); [AlphaVerus, arXiv 2412.06176](https://arxiv.org/abs/2412.06176)
- **Kind:** measured. Caveat: the benchmarks are not comparable with each other, as the AlgoVeri authors themselves say.
- **Firmness:** established (the ordering Dafny > Verus, Lean as of 2025–mid-2026).

**A4.2 By late 2026, agentic harnesses largely saturate the Lean code-verification benchmarks.**
- **Harmonic's Aristotle on VERINA** (3 Dec 2025): resolved 96.8% of the 189 tasks (160 proved, 23 disproved), against 3.6% for the paper's leading LLMs.
- **EasyProver** (AWS and Case Western, arXiv 28 Oct 2026). With an unnamed off-the-shelf frontier model and no extra training, it resolves:
  - all 189 VERINA tasks;
  - all 77 AlgoVeri tasks;
  - 597/600 NTP4VC verification conditions;
  - 113 of the 143 CLEVER tasks that translate;
  - "by proof or refutation".
- **A harder test.** The same paper's AEGIS set (Rust solutions translated to Lean with Aeneas, generated specs, fixed-width arithmetic and other implementation-level obligations) is far from saturated: 1,054 of 2,000 (52.7%) are proved within 30 minutes each.
- **Source:** [Harmonic](https://www.harmonic.fun/news/verina-benchmark/); [arXiv 2610.38174](https://arxiv.org/pdf/2610.38174)
- **Kind:** measured. Caveats:
  - Harmonic is a vendor.
  - "Resolved" includes refutations, that is, finding that the stated spec or implementation is false.
  - The EasyProver model is unnamed.
- **Firmness:** single-party report each, but the two agree.

**A4.3 The specification problem is measured, and it is large.**
- **The CLEVER audit.** Sosso, Arora, Spitters (v2, 30 Oct 2026) audited CLEVER with Claude Opus 4.6, GPT-5.4 and Kimi K2.5 stacks. They found "arguably erroneous reference specifications in 80 of 161 entries" of the human-curated benchmark.
  - Error patterns: conjunction used where implication was meant (15 problems), precedence bugs (12), universals over unsatisfiable domains (7), misreadings of the description (21).
  - Agents' own specs were arguably valid for up to 98.8% of entries.
  - Claude proved two "vacuous isomorphisms" on unsatisfiable specs.
  - Early Kimi runs edited the fixed theorem or spec, which "turned failed attempts into reported successes" until the harness added compliance checks.
- **Vericoding.** Among successes, "roughly 9% of the specs were too weak and another 15% had poor translations". In Dafny, models correctly gave trivial solutions when the specs were weak. A validation script blocks `assume(false)`, `sorry`, and edits to postconditions such as `ensures true`.
- **Path2Spec** (Sep 2026), re-running SpecGen (JML/OpenJML). 25–33% (GPT-3.5-turbo) and 13–19% (DeepSeek-R1) of "verified" specs are vacuous: they contain "no postcondition or only ensures true".
- **VeriScale** (about May 2026). With adversarially expanded tests, GPT-5.5's VERINA spec soundness-and-completeness score drops from 68.78 to 44.44. The authors say the original "significantly overestimates true model capabilities".
- **EasyProver.** It freezes the statement prefix and allowlists axioms because agents "may game the checker … by weakening the theorem statement, leaving a sorry, or introducing an axiom."
- **Source:** [arXiv 2605.23772](https://arxiv.org/html/2605.23772); [Vericoding](https://arxiv.org/html/2509.22908v1); [Path2Spec, arXiv 2609.33438](https://arxiv.org/pdf/2609.33438); [VeriScale (HF papers)](https://huggingface.co/papers/2605.22368.md); [arXiv 2610.38174](https://arxiv.org/pdf/2610.38174)
- **Kind:** measured.
- **Firmness:** established (several independent groups). Proof checking is no longer the weak link; the specification is.

**A4.4 No measured comparison of the same task done with proofs and done with tests exists that I could find.** Indirect evidence:
- The lean-zip audit (B4.2) found zero memory bugs in the verified code but bugs outside the spec and in the trusted runtime.
- Proofs used as RL reward are motivated in EasyProver by tests' exploitability (citing Baker et al. 2025). That is an argument, not a comparison.
- **Firmness:** could not verify (absence).

#### A5. Speed of feedback

**A5.1 In Lean agent runs, inference dominates wall-clock time. In wide tactic search, elaboration dominates per branch.**
- **CLEVER audit (A4.3).** Tool execution (Lean builds, LSP) was 20% of proving wall-clock for Claude and GPT-5.4 and 6% for Kimi. Median proving runs took 6.7 min (Claude), 5.6 min (GPT-5.4) and 47 min (Kimi).
- **Shen and Shi** (AWS, May 2026). Import loading (about 60 s) plus theorem-body elaboration (18–735 s) are ">99% of per-branch wall time" in branching search. Proof-state snapshotting gives a 5.6–50× speedup, averaging 14×.
- **EasyProver** built an elastic elaboration service because one host "lacks the Lean capacity" for search with more than 300 sub-agents.
- **Source:** [arXiv 2605.23772](https://arxiv.org/html/2605.23772); [arXiv 2605.25556](https://arxiv.org/abs/2605.25556); [arXiv 2610.38174](https://arxiv.org/pdf/2610.38174)
- **Kind:** measured.
- **Firmness:** single-party report each.

**A5.2 For ordinary languages, there is only the community benchmarks.**
- **The measurement.** In A1.9, typed configurations cost more wall time and tokens on a small task. The kmizu analysis attributes this to build-cycle latency and compiler throughput: Scala 2.13 took 379 s and Kotlin 234 s on the same JVM.
- **No controlled study.** I found none of how Rust compile latency, or OCaml's fast type checker, affects agent success or cost. I also found none of the token cost of long compiler error messages.
- **Firmness:** single-party report (community); otherwise could not verify.

---

### Part B. Reports from practice

#### B1. Rust

**B1.1 Niko Matsakis (Rust language lead), QCon AI, 19 Nov 2026.**
- **His view.** He presents compile-time guardrails as the reason Rust suits agents, quoting Greg Brockman: "Rust is a perfect language for agents, given that if it compiles, it's approximately correct."
- **Failures he reports:**
  - Claude did not know newer crates; "Claude didn't even know that it existed".
  - It picked old versions and the 2021 edition.
  - An LLM-only git workflow was about 90% reliable, with forgotten steps, so he rewrote it in Rust.
- **Source:** [InfoQ presentation](https://infoq.com/presentations/rust-ai-symposium-agent-client-protocol)
- **Kind:** report from practice.
- **Firmness:** anecdote.

**B1.2 Steve Klabnik built the Rue compiler (in Rust) with Claude: about 70k lines in about two weeks** (InfoQ, Jan 2026). Claude wrote most of the code; he directed the architecture.
- **Source:** [InfoQ](https://infoq.com/news/2026/01/steve-klabnik-rue-language-ai/)
- **Kind:** report from practice.
- **Firmness:** anecdote. The line count is InfoQ's.

**B1.3 Galen Hunt (Microsoft), Dec 2025.**
- **The claim.** He stated a "North Star" of "1 engineer, 1 month, 1 million lines of code" for AI-assisted C/C++-to-Rust migration.
- **The clarification.** "My team's project is a research project". It is not a Windows rewrite, and Rust is not necessarily "an endpoint".
- **Source:** [InfoWorld, 24 Dec 2025](https://www.infoworld.com/article/4111553/microsoft-is-not-rewriting-windows-in-rust.html)
- **Kind:** report (an aspiration, no results).
- **Firmness:** anecdote.

**B1.4 Armin Ronacher (Flask, Sentry), Jun 2025.**
- **His recommendation:** "I strongly recommend Go for new backend projects", because "tests run straightforwardly and incrementally".
- **Rust.** "In Rust, agents sometimes fail because they misunderstand `cargo test`" invocation syntax.
- **Python.** Agents "struggle with Python's magic", and the Python loop is slow because of interpreter startup.
- **Source:** [Agentic Coding Recommendations](https://lucumr.pocoo.org/2025/6/12/agentic-coding/)
- **Kind:** report from practice.
- **Firmness:** anecdote.

#### B2. OCaml and OxCaml

**B2.1 Jane Street (John Crepezzi, AI Engineer Summit 2025): off-the-shelf models are poor at OCaml, so they train their own.**
- **Corpus.** He estimates that Jane Street's internal OCaml may exceed all public OCaml; this is an estimate, not a measurement.
- **Training data.** Workspace snapshots taken about every 20 s provide edit pairs; red-to-green transitions pair a compiler error with its fix.
- **Rewards.** RL rewards are layered: parse, then type-check, then build and tests, via a "Code Evaluation Service".
- **A failure.** After months of training, a code-review model answered that it would do the review "tomorrow".
- **No accuracy numbers published.**
- **Source:** [AI Engineer talk page](https://ai.engineer/talks/building-ai-powered-developer-tools-at-jane-street)
- **Kind:** report from practice.
- **Firmness:** single-party report.

**B2.2 Yaron Minsky, "Formal methods and the future of programming" (Jane Street blog, 7 Jun 2026).**
- **The reversal.** Jane Street has moved from skepticism of formal methods to building a formal-methods team, because agents change the cost: "it dramatically changes the cost of using formal methods".
- **Language control.** He cites OxCaml's type-based data-race guarantees as the kind of universal guarantee that helps agents, and says "we have deep control of the language we're using".
- **Tools.** It names no proof assistant; it plans "integrating OxCaml with some of these tools".
- **Bug Bash talk (13 May 2026).** Ron Minsky says types give fast feedback and invariants agents can follow, and that code review "remains crucial for maintaining code quality and human understanding".
- **Source:** [Jane Street blog](https://blog.janestreet.com/formal-methods-at-jane-street-index); [Antithesis Bug Bash](https://antithesis.com/bugbash/talks/now-more-than-ever/)
- **Kind:** report from practice and argument.
- **Firmness:** single-party report.

**B2.3 Anil Madhavapeddy, "Advent of Agentic Humps" (Dec 2025): 25 OCaml libraries and tools in 25 days with Claude Code.**
- **Ground rule:** "Read every line of code that's tagged for release."
- **His view.** A strongly typed modular language could become "one of the _best_ languages for agentic coding in the longer term". He contrasts this with frustration at Python's lack of typing guardrails.
- **OxCaml.** He expects agent help with modes and kinds to matter as OxCaml develops.
- **The 2025 paper** proposes a types-first workflow: generate `.mli` interfaces, then tests that fail only at link time, then implementations one module at a time. It also claims OCaml's fast separate compilation makes the generate-compile-repair loop practical. These are claims; nothing is measured.
- **Source:** [AoAH 2025 index](https://anil.recoil.org/notes/aoah-2025); [Jaffer et al. PDF](https://www.cl.cam.ac.uk/~avsm2/2025-ocaml-ai-draft1.pdf)
- **Kind:** report from practice.
- **Firmness:** anecdote.

**B2.4 discuss.ocaml.org thread "Vibe-coding in OCaml" (Jun 2026).**
- **For the compiler.** roerick: "The compiler is well suited to it".
- **Advanced features.** chris-armstrong: models write GADTs and functors but favour "pathological coding patterns … such as deeply nested match statements", polymorphic equality and exception-raising stdlib calls. He fixed this with guidelines and semgrep rules.
- **Guardrails.** smolkaj: "the single most important thing is to put in place deterministic guardrails".
- **Review.** mbacarella reviews every line.
- **Source:** [thread](https://discuss.ocaml.org/t/vibe-coding-in-ocaml-a-bleg-from-a-retiree/18216)
- **Kind:** report from practice.
- **Firmness:** anecdote.

**B2.5 The OCaml DWARF PR (Nov 2025).**
- **The PR.** Joel Reymont submitted a PR of more than 13,000 lines, generated with Claude Code, adding DWARF support to `ocamlopt` ("I did not write a single line of code").
- **Copyright.** Many files named Jane Street's Mark Shinwell as author; OxCaml has similar DWARF work.
- **Closure.** Gabriel Scherer closed it, citing:
  - review capacity: such PRs create "a real risk of bringing the Pull-Request system to a halt";
  - the lack of prior design discussion;
  - copyright;
  - and the absence of a "clear policy for what we expect regarding AI-assisted code contributions."
- **Current policy.** I found no adopted OCaml AI policy as of today. A voluntary-disclosure proposal is still under discussion on discuss.ocaml.org; I saw only search snippets of that thread.
- **Source:** [DevClass, 27 Nov 2025](https://www.devclass.com/ai-ml/2025/11/27/ocaml-maintainers-reject-massive-ai-generated-pull-request/1728083)
- **Kind:** report from practice.
- **Firmness:** single-party report (one press article; it matches other coverage).

**B2.6 OxCaml and agents.** Agent "skills" files for OxCaml exist (search results show an avsm OxCaml skill and an `oxcaml-llms` repository), but the skill page returned 404 when I opened it. I found **no measured or reported result** on agents handling OxCaml modes, uniqueness or unboxed types.
- **Firmness:** could not verify.

#### B3. Lean and verified software

**B3.1 Leo de Moura's "Radix" weekend (slides, Mar 2026).**
- **What was built.** "10 AI agents built a verified embedded DSL with proved optimizations in a single weekend": 27 modules, about 7,400 lines of Lean, 52 theorems with zero `sorry`, and 5 verified optimization passes. "I did not touch the code. Zero lines."
- **Weaknesses.** Claude struggled with mutual induction and avoided monadic code.
- **No repository link** on the slides.
- **Source:** [de Moura slides](https://leodemoura.github.io/static/radix_FRO_march_2026)
- **Kind:** report from practice.
- **Firmness:** anecdote.

**B3.2 lean-zip: a zlib in Lean, built and proved by AI agents** (per de Moura's ETAPS 2026 slides, which I did not open).
- **The audit** (kirancodes.me, 13 Apr 2026). The author fuzzed it with Claude for about 19 hours (105M executions):
  - zero memory bugs in the verified code;
  - a heap overflow in the Lean runtime (`lean_alloc_sarray`);
  - an out-of-memory denial of service in the unverified ZIP parser.
- **Conclusion:** "Verification is only as strong as the questions you think to ask and the foundations you choose to trust."
- **Source:** [kirancodes.me](https://kirancodes.me/posts/log-who-watches-the-watchers.html)
- **Kind:** report from practice.
- **Firmness:** single-party report.

**B3.3 Microsoft SymCrypt (13 Jul 2026).**
- **What was verified.** The Rust ML-KEM and SHA3 code, used in Windows Insider builds, is verified in Lean via Aeneas.
- **The agents' role:** "Agents allow scaling automation by writing proofs that are independently-verifiable". The specs are kept close to the standards and tested against official vectors.
- **Runtime Verification** (May 2026, CAV workshop). They extracted Plonky3 and RISC Zero Rust to Lean via Aeneas/Hax. The AI provers Aristotle and Aleph closed obligations, including two previously left as `sorry`.
- **Source:** [Microsoft Research blog](https://www.microsoft.com/en-us/research/blog/verifying-rust-cryptography-in-symcrypt-from-standards-to-code/); [arXiv 2605.30106](https://arxiv.org/abs/2605.30106)
- **Kind:** report from practice.
- **Firmness:** single-party report each.

**B3.4 Terence Tao (NAS talk, 20 Jul 2026, via attendee notes).**
- **Formal verification as triage.** It helps triage, but is "not a complete panacea".
- **Quality.** AI produces large, unfactored proofs. The "first to formalize" incentive is gone, and he had to write style guides for pull requests.
- **Explanation.** It is a "very weird situation to be in" that people can solve problems they cannot explain.
- **Source:** [NAS notes](https://web.mit.edu/~ywang02/www/blog/nas-formalization/posts/01-tao-introduction-and-motivations.html)
- **Kind:** report from practice (second-hand notes).
- **Firmness:** anecdote.

---

### Part C. Arguments

**For "a strict checker gives agents better feedback":**
- **Matsakis/Brockman:** if it compiles it is "approximately correct" ([InfoQ](https://infoq.com/presentations/rust-ai-symposium-agent-client-protocol)).
- **Madhavapeddy et al.:** the OCaml type checker "acts as a gatekeeper", and interfaces spare agents from loading implementations into context ([PDF](https://www.cl.cam.ac.uk/~avsm2/2025-ocaml-ai-draft1.pdf)).
- **Simon Willison** (18 Feb 2026): once an agent does the typing, "the benefits of explicitly defining all of those types are suddenly much more attractive" ([post](https://simonwillison.net/2026/Feb/18/typing/)).
- **GitHub/Octoverse 2025:** TypeScript became GitHub's most-used language in August 2025, and the report finds correlative evidence that AI-assisted development helped ([GitHub blog](https://github.blog/ai-and-ml/github-copilot/why-ai-is-pushing-developers-toward-typed-languages/)).

**For "AI makes formal verification mainstream":**
- **Martin Kleppmann** (8 Dec 2025): "If formal verification becomes vastly cheaper, then we can afford to verify much more software". He also says the challenge "will move to correctly defining the specification" ([post](https://martin.kleppmann.com/2025/12/08/ai-formal-verification.html)).
- **Leo de Moura** (2026): people will not write Lean; "AI will write it", and humans "read and audit" ([slides](https://leodemoura.github.io/static/radix_FRO_march_2026)).
- **Yaron Minsky:** agents change both the cost and the benefit of formal methods ([blog](https://blog.janestreet.com/formal-methods-at-jane-street-index)).

**Counter-positions:**
- **Training data dominates.** FPEval and PROBE attribute functional-language and Rust deficits to corpus share (A1.2, A1.7), and Jane Street trains its own models for this reason (B2.1).
- **Fast and simple beats strict.**
  - Ronacher recommends Go for its fast incremental tests (B1.4).
  - Ronacher, "A language for agents" (9 Feb 2026): "agents really like local reasoning". He favours explicit types over heavy inference, because inferred types force reliance on "an LSP or the resulting compiler error messages". He favours typed results over exceptions. He notes TypeScript code runs "even though it fails type checks" ([post](https://lucumr.pocoo.org/2026/2/9/a-language-for-agents/)).
  - Endoh: "Ruby, Python, and JavaScript (not TypeScript) appear to be the best fit for Claude Code" (A1.9).
- **Language choice matters less now.** Ronacher, 22 Aug 2026: "LLMs make language choice much less consequential than it used to be", and people increasingly pick "hard languages" such as Rust and Zig ([post](https://lucumr.pocoo.org/2026/8/22/fast-hard-code/)).
- **Humans must still read the code.**
  - Ron Minsky: code review "remains crucial" ([Bug Bash](https://antithesis.com/bugbash/talks/now-more-than-ever/)).
  - Madhavapeddy: read every line of release code (B2.3).
  - Lattner: CCC is optimized "toward passing tests rather than building general abstractions" (A3.4).
- **New languages for LLMs.**
  - Willison (7 Nov 2025): "existing LLMs make it _easier_ to build a new programming language", if it ships a skills-style document and agents can loop against its compiler ([post](https://simonwillison.net/2025/Nov/7/llms-for-new-programming-languages/)).
  - Example: Jordan Hubbard's nanolang, "A minimal, LLM-friendly programming language with mandatory testing" ([Willison's tag page](https://simonwillison.net/tags/programming-languages/)).

---

### Gaps and items I could not verify

- **No per-language frontier-model (2026) numbers** for SWE-bench Multilingual or Multi-SWE-bench. The Multi-SWE-bench site did not render.
- **No controlled typed-versus-untyped agent study** with training volume held fixed.
- **OCaml.** No measurement at repository scale. Only function-level studies (A1.1–A1.5) and one community task (A1.9).
- **OxCaml.** No measurement or report of agents on OxCaml modes at all.
- **No measured proofs-versus-tests comparison** on the same task.
- **Rust compile latency and error-message tokens.** No measurement of their effect on agents.
- **Not opened:**
  - the TRACTOR Round 1 report PDF (its numbers are quoted from ORBIT);
  - Google's bughunters post (returned only a title);
  - Lattner's Modular review (quoted via Willison);
  - de Moura's ETAPS slides on lean-zip;
  - Anthropic's Opus 4.5 per-language chart;
  - the Seed-Prover and DeepMind IMO 2025 pages;
  - the OCaml AI-disclosure thread (search snippets only).
- **CLEVER's "1/161" figure** is search-snippet wording; the abstract page says only that the methods "all struggle".

---

## 6. What can be measured here

### 6.1 The machine and the tools, 28 Nov 2026

Apple silicon (arm64), macOS 27.2.1, opam 2.6.0, 429 GB free.

| Tool | State | Note |
|---|---|---|
| OCaml | switches `5.3.0`, `5.4.0`, `5.5.1` (active), `default` (5.5.0) | untouched |
| OxCaml | **installed in this pass**: new switch `5.4.0+ox` (`ocaml-variants.5.4.0+ox`, compiler `oxcaml-compiler.5.4.0-ox9`, arm64, flambda2, runtime 5). Compiler only: dune, merlin, utop and the Jane Street libraries are not yet in the switch. | see below |
| Lean 4 | **installed by the author during this pass**: Lean 4.36.0 through `elan`, in `~/.elan/bin` (`lean`, `lake`) | Absent at the start. Earlier sessions' toolchains had lived in `/private/tmp` and were lost on a reboot (memory note of 24 Nov). The installer put its `PATH` line in `~/.zprofile`, which only login shells read; agents should call `~/.elan/bin/lean` by its full path. |
| Rust | **installed by the author during this pass**: rustc 1.100.1 and cargo 1.100.1 through `rustup`, in `~/.cargo/bin` | Absent at the start. `PATH` is set in `~/.zshenv`. |

**The book's own loop, timed.** `dune runtest` in the book's working copy, in a fresh build directory: 5.9 s of wall time, 39.6 s of processor time. Dune's shared cache may have supplied some compiled artifacts, so this is an upper bound on a warm machine and not a measurement of a cold one. Re-running every test with everything built (`--force`): 4.3 s. So the 1045 code blocks and the law suites of twenty projects answer in about five seconds. **[P]**, measured once.

**The OxCaml install, as it went.** **[P]**

1. The command on [oxcaml.org/get-oxcaml](https://oxcaml.org/get-oxcaml/) is `opam switch create 5.2.0+ox --repos ox=git+https://github.com/oxcaml/opam-repository.git,default`. The package repository it names has moved on: on 28 Nov it holds `ocaml-variants.5.4.0+ox`, built from `oxcaml-compiler.5.4.0-ox9`, and its last commit is dated 25 Nov 2026. The website still advertises the 5.2 base.
2. First attempt stopped because `autoconf` and `automake` were missing. They were installed with Homebrew (`brew install autoconf automake`). This is the one change made outside opam.
3. Second attempt stopped with a checksum error on a build dependency. The compiler package downloads a snapshot of Menhir from `gitlab.inria.fr` at install time, and that host was serving a maintenance page. The same archive, with the checksums the package expects (md5 `799748bc…`, sha512 `620ff344…`), was taken from `opam.ocaml.org/cache` and placed in opam's download cache.
4. Third attempt, `opam switch create 5.4.0+ox --no-switch --repos ox=…,default`, succeeded in 7 minutes 13 seconds (19:45:33 to 19:52:46). The compiler reports `version: 5.4.0+ox`.
5. Install check, two files of five lines each. A function `with_reader (consume : (unit -> int) @ local -> 'a) : 'a` compiled and ran. A caller that returns the reader, `with_reader (fun next -> next)`, was rejected:

   ```
   File "leak.ml", line 5, characters 38-42:
   5 | let leaked = with_reader (fun next -> next)
                                             ^^^^
   Error: This value is local to the parent region but is expected to be global.
   ```

   This confirms that the installed compiler accepts the `@ local` syntax and makes the escape a compile error. It is the install check and not Experiment A: no file, no cleanup, no library functions.

The switch was created with `--no-switch`, so `5.5.1` remains the active switch. The `ox` repository is registered with opam and selected only by the new switch.

### 6.2 Experiments proposed

This is the proposal as written before the runs. The results are in §6.3. Each is sized to an afternoon of agent work with the author reading the result.

**Experiment A. One resource, four checkers.** The book's scoped reader (§1.2), written four times.

- *OCaml*, as in the book: the escaped reader compiles and raises `Invalid_argument` when called.
- *OxCaml*: the consumer receives the reader at mode `local`. A consumer that returns the reader, stores it in a reference, or captures it in a returned closure is rejected. Record the compiler's message. Then try to hand the local reader to ordinary library functions (`List.init`, `Seq.unfold`, `Fun.protect` itself) and record which signatures accept a local closure. That is the annotation cost, seen at the smallest scale.
- *Rust*, twice. First the direct translation, a `with_lines` taking a closure over a borrowed reader, with the escape rejected by the borrow checker. Then the idiomatic version, in which there is no `with_lines` at all: the file is a value, `Drop` closes it at the end of its scope, and no borrow outlives it. The second version shows that the construction Chapter 8 builds by hand is the language's default.
- *Lean 4*: `IO.FS.withFile`, and a handle that escapes. Lean's values are reference-counted, so the question is what happens to an escaped handle: whether it stays open until the last reference is dropped. To be established by running it. **[U]** until then.
- *The second book example, as a probe.* OxCaml's shipped interface leaves the one-shot rule of the book's section 10.5 to a run-time exception (§0.2). Try to write the wrapper the standard library does not have: a handler interface that hands the continuation over at mode `unique` or `once`, so that the double resumption is rejected by the compiler. Record whether it can be written today without unsafe casts, and confirm that the forgotten continuation is still accepted. Also write Chapter 10's first example against `Effect.Safe.perform` and show what the handler token does to the signatures. In Rust, show the nearest thing, an `FnOnce` closure called twice, and what `Drop` does for one that is never called.

*What it would show.* The essay's central picture with real compiler messages in it: one promise, checked by a comment and a flag, by a mode, by a lifetime, and made unnecessary by a destructor. Also the first concrete answer to "is OxCaml plain better than Rust" on a case the reader has in front of them.
*Cost.* Three to four hours once the toolchains are in. Risk: OxCaml's syntax has changed between releases, so the agent must work from the installed compiler's documentation and not from memory.

**Experiment B. A law the book tests, proved.** Chapter 4's binary search tree (`BTree`: `member`, `find`, `add`, `remove` with `split_rightmost`, about forty lines) ported to Lean 4, with the map axioms that `Map_laws` asserts stated as theorems for every tree satisfying the search-tree invariant, and the invariant shown to be preserved. This is the proof the chapter describes and leaves out.

Record: lines of program, of specification, of proof; wall time; the number of times the checker was run and how many of those failed; the time of one check; which automation closed which goals (`simp`, `grind`, `vcgen`, others per §4 4.1–4.3); every place where the statement had to say something the OCaml code left implicit. One such place is known in advance. The OCaml code compares keys with polymorphic `<`, and the Lean statement has to name an order and assume its laws. The chapter says as much about `Map.Make`.

Two probes, each under an hour, to add if the base goes quickly.

- *What a failed proof says.* State the red-black invariant for the lecture's defective `bubble` (kept in `projects/maps/laws.ml`) and for the corrected one. Run Lean's property tester on the defective one, and attempt the proof. Compare what comes back with what the book's exhaustive test returned, which was a counterexample of three insertions and one removal. The comparison bears directly on the author's last question, because a failing test hands back an input and a failing proof hands back a goal.
- *What the checker demands before any theorem.* Transcribe the Datalog engine's `saturate` loop into Lean and note what must be supplied for it to be accepted as a total function. The equality of naive and semi-naive evaluation is not attempted: it needs monotonicity and a termination argument over a finite set of facts, and is days, not an afternoon. **[I]**

*What it would show.* The price of the top rung on a case from the book, in numbers the essay can state, and whether the price is paid in the proof or in the statement.
*Cost.* Three to five hours for the base. The red-black probe may not finish; it is informative either way.

**Experiment C. The edition's own feedback, counted.** The Claude Code transcript of the fourth-edition merge is on this machine (one file of 128 MB under `~/.claude/projects/` for the book's worktree; the third edition's sessions may be under `~/.codex/sessions/2026`). A script reads the tool calls and results and counts: runs of `dune build` and `dune runtest`; how many failed; of the failures, how many were type errors, how many failed assertions or MDX mismatches, how many something else; the latency of each run; and how many edits separated a failure from the next success.

*What it would show.* How often each kind of check spoke during real agent work on this book, and how fast. It also corrects the bias in §1.3: the table of surviving defects says types caught none of them, and this count would say how many errors types caught before they became defects.
*Cost.* Two to three hours. Only local files are read and only counts leave the script. The classification of failures needs a sample read by hand. It covers only the sessions whose transcripts survive.

**Recommendation.** A and C first. A gives the essay its opening exhibit. C is the one measurement nobody else can make, and it bears on the claim the essay most needs to be careful with. B is the right experiment for the Lean question and the most likely to overrun; run its base and the red-black probe, and report the effort whether or not the proof closes.

### 6.3 The experiments, as run on 28 Nov 2026

The author chose all three ("Run all three"). Each was run by a subagent on a cheaper model. Sources and a `RESULTS.md` with verbatim output are under `notes/research/curious-ocaml-postscript-experiments/`, in `A-scoped-reader/`, `B-lean-laws/` and `C-feedback-counts/`. A fourth, D, was added later the same day and is in `D-types-first/`, and a fifth, E, in `E-other-languages/`. Build output and the data extracted from transcripts are outside the repository. This session re-ran a sample of A (the `once` wrapper, the double resumption, the forgotten continuation, the book's `first_lines`, the safe `Ask`, the suspended consumer, the Lean handle, one Rust escape) and the main proof file of B, and read all three result files. The outputs matched. **[P]** for what was re-run, **[S: the experiment's RESULTS.md]** for the rest.

#### A. One resource, four checkers

| Promise | OCaml 5.5.1 | OxCaml 5.4.0+ox | Rust 1.100.1 | Lean 4.36.0 |
|---|---|---|---|---|
| The reader does not escape its scope | run time: `Invalid_argument` when the escaped reader is called | compile time, with one annotation | compile time in the direct translation; no scope function needed in the idiomatic one | not checked, and harmless: the handle stays open until its last reference goes |
| The resource is released on early exit and on exception | run time, by `Fun.protect` | the same | run time, by `Drop`; skipped by `mem::forget`, which is safe code | run time, by reference count |
| The continuation is not resumed twice | run time: `Continuation_already_resumed` | run time with the standard library; **compile time through a wrapper of about twenty lines at mode `once`, with no unsafe cast** | compile time for an `FnOnce` closure (E0382); Rust has no continuations | no first-class continuations |
| The continuation is not forgotten | never | never, also through the wrapper | a dropped closure runs its captures' destructors; a forgotten one does not | not applicable |
| The effect has a handler | run time: `Effect.Unhandled` | compile time that *some* handler is installed; run time that it handles *this* effect | no effects | compile time for the monadic analogue (a reader monad not run is a type error) |

Details the essay may use:

- **The annotation.** The book's module needs one change, `consume` becoming `(consume : _ @ local -> _)`, 19 characters. The bodies are unchanged.
- **The messages.** Returning the reader: "This value is local to the parent region but is expected to be global." Storing it in a reference: the same, "because it is contained (via constructor Some) in the value at … which is expected to be global." Capturing it in a returned closure: "The value next is local to the parent region but is expected to be global because it is used inside the function at … which is expected to be global."
- **Is the run-time flag still needed?** Twelve escape routes were tried: an exception carrying the reader, mutable fields, `Obj.magic`, an effect, `exclave_`, `lazy`, a curried consumer, a second domain. All the safe ones are rejected. The branch is reached only through a hand-written `external leak : 'a @ local -> 'a = "%identity"`, which compiles without a warning. Twelve attempts are not a proof.
- **Library friction.** Inside the consumer, `List.init`, `List.iter`, `Seq.unfold` and a capturing `Option.map` reject the local reader; loops compile; `Fun.protect` works only with `[@nontail]`, which the error message does not suggest. An unannotated helper `take` in the same file accepts the local reader, because modes are inferred; the same helper behind an ordinary OCaml signature does not. So whether a library works with a local value depends on its interface file and not on its code.
- **The book's own client does not compile.** Chapter 8's `first_lines` builds a stream from the reader. Against the annotated module it is rejected, and making it compile took a second stream type and seven annotations (`@ local` in the type, `@@ global`, two `exclave_`, one `[@nontail]`, two parameter modes). This is the annotation cost at the scale of one page of the book.
- **Rust's messages.** Returning the reader or a closure over it: "lifetime may not live long enough", an error with no code. Storing it outside: E0521. A borrow that outlives the file, in the idiomatic version: E0597.
- **Lean.** `IO.FS.withFile fn mode f` is `Handle.mk fn mode >>= f`; it closes nothing. A handle returned from it reads the next line. `lsof` shows the descriptor open after `withFile` returns and gone after the handle's last use. The finalizer itself was not read, because the runtime's C++ source is not in the toolchain.
- **OxCaml's safe effects.** With `Effect.Safe`, `greeting` becomes `greeting h ()` and so does every function between the handler and the `perform`. A program whose handler handles `Ask` and whose body performs another effect still raises `Effect.Unhandled` at run time. Without the token: a type error.
- **Not asked for, and found.** A consumer that suspends by an effect inside the scope and is never resumed leaves the file open: `closes = 0` after the scope is left. This holds in OCaml, in OxCaml, and with OxCaml's safe interface. Neither the flag nor the mode covers it. It is the book's "resuming never" hazard meeting the book's scoped reader.

A whole run of the experiment's 70-odd files takes about 11 seconds. The subagent's wall time was about 14 minutes.

#### B. A law the book tests, proved

**Base task, complete.** `BTree.lean` ports section 4.11's module (type, `member`, `find`, `add`, `splitRightmost`, `remove`) for any key type with decidable `=` and `<`, and proves 32 theorems: the invariant holds for `empty` and is preserved by `add` and `remove`; every law that `Map_laws.check` and `run` assert; the four "⇔" axioms of section 4.8 in the book's form. No `sorry`, `axiom`, `native_decide`, `partial` or `unsafe`. `#print axioms` gives `propext` and `Quot.sound` or nothing. *Checked here:* the file was re-run and checks in 0.5 s, and the statements were read against the book's laws.

| | |
|---|---|
| Program | 44 lines |
| Statements (invariant, order laws, theorem headers) | 73 lines |
| Proof | 208 lines |
| Proof to program | about 4.7 to 1 |
| Checker runs for the base task | 12, of which 6 failed |
| One check | 0.44 s |
| From first check to the general file passing | 2 min 37 s (the first file was written before the first check, so authoring time is longer and not recorded) |

What the proof made explicit, and what it found:

- **No law had to be weakened.**
- **The laws split in a way the tests cannot show.** `find j (add k v m) = if j = k then some v else find j m` holds for every tree, ordered or not, and for every relation `<`, because `add` and `find` take the same path. Only the laws about `remove` need the invariant. The order's totality is used only to show that `add` keeps the tree ordered; irreflexivity and transitivity only for `remove`.
- **The order had to be stated.** OCaml's polymorphic `<` became a relation with three assumed laws.
- **A partial function had to be shown total where it is used.** `split_rightmost` raises `Not_found` on the empty tree; `remove` calls it only on a node; the Lean version returns an `Option` and the proof shows the `none` case cannot occur.
- **Which equality.** In OCaml, `member nan (add nan 1 empty)` is `false` (run in the 5.5.1 toplevel by the subagent), so the book's law `member k (add k v m)` fails for float keys. The Lean port uses propositional equality, under which `nan = nan`, and answers `true`.
- **Automation.** `grind` closed eight of the lemmas in one line each and failed on the `remove` lemma, which was done by hand.
- **A caution.** A Lean file with an elaboration error reports `sorryAx` among a theorem's axioms although its source contains no `sorry`. A search of the source for `sorry` does not show that a proof is complete; `#print axioms` does.

**Probe 1, the red-black bug.**

- *Testing in Lean.* An exhaustive evaluation over insertion orders found the book's own counterexample for the lecture's `bubble`, insert 1, 2, 3 and remove 1, in 1 ms of evaluation. The corrected version passes every case up to seven keys.
- *Proving the false statement.* The first goal at which the natural induction stalls shows only that the proof is hard: the induction hypothesis speaks of `remove`, which recolors the root, and the goal of the inner function. After a case split on what the recursive call returns, one goal is `⊢ False` with the hypothesis `Lecture.removeL k l = EE`. That is the bug: a double-black empty tree that the lecture's `bubble` does not move up. To conclude that the statement is false still needed a witness.
- *Proving the true statement.* Complete, in two phases. `theorem fixed_remove_valid (k : Nat) (t : Tree) (h : valid t = true) : valid (Fixed.remove k t) = true`, where `valid` is the book's `check_red_black`: search-tree bounds, colors red and black only, no red node with a red child, equal black heights, a root that is not red. No `sorry`. *Checked here:* the three files were rebuilt in a clean directory and `#print axioms fixed_remove_valid` gave `[propext, Classical.choice, Quot.sound]`; the proof file checks in about 2 s.

  | | |
  |---|---|
  | Deletion code under proof | 58 lines |
  | Statements | 99 lines, 36 theorems, plus 21 lines of invariant definitions |
  | Proof | 380 lines |
  | Checker runs in the second phase | 21, of which 7 failed |
  | From the second phase's start to the last passing check | 6 min 52 s |

  How it went, which is itself a finding. In the first phase the subagent tried for about 75 seconds of checker time, left three `sorry`, and wrote that it had stopped at its time box and that the rest was hard. The log showed otherwise, and this session asked for a real attempt. It then closed all three in under seven minutes, and its own report says: "My phase-1 judgment that the rest was hard was wrong." Two things changed between the phases. The invariant was split into a part about colors, with keys ignored, and a part about keys, since rotations leave the in-order keys alone and ordering never needs to enter the case analysis on colors. And inversion lemmas were proved first, so that only valid shapes reach the case analysis, which `simp_all` then closes without an argument per case.

  What a test and what the induction found. The first intermediate invariant held on all 52,147 tested cases and was still too weak to carry the induction: it allowed deletion to return a red root under a red parent. It was strengthened to "a red root only if the input root was red", which held on 766,077 cases, and then proved. So testing did not refute it, and the proof did.

  What is not proved. Only that deletion returns a valid red-black tree. That the result has exactly the other keys, with their values, is proved here for the plain search tree and not for the red-black one; the key part of the invariant shows only that keys are not added. The Lean code is a hand transcription of `red_black.ml` for `Nat` keys, compared with it on examples and not proved equivalent.

**Probe 2, the Datalog loop.** The direct transcription of `saturate_with` is rejected: "fail to show termination … Could not find a decreasing measure." Four ways in. `partial` first needs the result type shown nonempty, and then nothing can be proved about the function ("Tactic `unfold` failed to unfold `loopPartial`"). Explicit fuel is accepted, evaluates, and puts an `Option` and a fuel argument into every later statement. `partial_fixpoint` gives the unfolding equation and partial correctness only. Well-founded recursion needs a measure, the number of facts of a finite universe not yet derived, and a proof that a round stays inside that universe. For Datalog that universe is the set of facts over the program's constants. The OCaml engine depends on that fact and does not say it.

#### C. The edition's own feedback, counted

The fourth edition was made in one Claude Code session on 28 Nov 2026, 15:40 to 19:51 UTC, by a main agent and 32 subagents making 2,307 tool calls. The third edition's two Codex sessions of 3–4 Oct were analysed separately.

| Fourth edition | runs | failed | median latency |
|---|---|---|---|
| All check runs | 461 | 93 (20%) | 0.9 s |
| `dune runtest` (executed chapters and law tests) | 286 | 66 (23%) | 1.5 s (90th percentile 4.1 s, maximum 59 s) |
| OCaml scripts run directly | 59 | 17 (29%) | 0.3 s |

| What rejected, by first cause | failed runs | share |
|---|---|---|
| An executed chapter's output differed from its text (MDX) | 33 | 35% |
| Compile time | 21 | 23% |
| of which a type mismatch | 11 | 12% |
| of which another type-checker error | 5 | 5% |
| Run time (a failed assertion in 10, a law test's output in 4) | 17 | 18% |
| Build system or environment | 14 | 15% |
| The book's structure and figure checks | 5 | 5% |
| PDF, timeout | 3 | 3% |

From a failed run to the next passing run on the same targets: a median of 2 edits and 20 seconds (72 of the 93 reached one). The third edition: 77 runs, 17 failed.

Validation: in a random sample of 40 failed runs every top-level class was right; four sub-classes were wrong, the rule was fixed, and a fresh sample of 15 was all right. About one failure in ten was deliberate, a planted error or a probe. In 85 of the 93 failures the exit code was masked by a pipe, so detection rests on the output text.

**What found the known defects.** This corrects §1.3. The transcripts show that none of the listed defects was first revealed by one of the book's standing checks, and none by the type checker.

| Defect | What the transcript shows |
|---|---|
| Pretty-printer, off by one at a line end | A scratch program an agent wrote: the pipe printers against the reference on 300,000 seeded random documents, 3,527 disagreements. An exhaustive run over 243 small documents a few seconds earlier had found none. |
| The lecture's red-black `bubble` | Suspected on reading the lecture notes. The agent wrote the law test with two predicted counterexamples; one prediction was itself wrong, and an exhaustive loop over insertion orders then characterised the real failures. |
| Honey Islands solver missing solutions | Third edition. Stated in a review document from reading, then confirmed by one hand-built board. The exhaustive oracle was written afterwards. |
| Particle filter counting an observation twice | Third edition. A probe written for a suspected defect: expected 0.8, got 0.9417. |
| Resampling a zero-weight particle | No failing run. Reading, as far as the transcript shows. |
| Substitution applied twice | A targeted toplevel probe, its output read by the agent. No assertion fired. |
| Free-variable function with no variable case | No failing run. Reading. |
| Bogue drawing code | Probe programs against the real library (the outer command "ran 6 times, inner commands ran 20 times"), then pixel assertions. |
| The claim about `Y f` | A reduction trace run by the agent's interpreter, and read. |

The standing checks appear after each discovery, as the place where the fix was fastened down.

Caveats the essay must carry: an error corrected before any run leaves no trace, so the counts understate both the type checker and reading; 70 of the 461 runs were experiments in scratch directories; latencies are those of a warm build cache; parallel agents shared one working tree.

#### D. Types first against no prescribed method

Added after the author asked whether "the way types structure thinking" applies to agents, and said "Run it". Pre-registered in `D-types-first/PREREGISTRATION.md` before any writer started, with one amendment written after the pilot and before any further run. Full results, with every run's values, in `D-types-first/RESULTS.md`. *Checked here:* the per-run scores in the four result files, the module counts per arm, and the two build scripts that explain the failures were read against the orchestrator's report and agree.

**Design.** One task: a Datalog interpreter with stratified negation, four kinds of static error and an exact output format, from a 2,500-word specification, with 6 visible and 80 hidden tests whose expected outputs were confirmed by two independent implementations and a blind hand derivation. Two prompts differing in one paragraph: arm T, "work types first" (type definitions and an interface for every module, compiled on their own before any implementation); arm N, "none is prescribed". Eight writers per arm, with Claude Sonnet 5.5 and again with Claude Haiku 5.5. In a second phase each of the sixteen Sonnet programs was handed, under a neutral directory name, to a fresh extender of each model with a specification of an extension (string constants, ordering comparisons, a new error category, a counting query) and graded on a second hidden suite of 172 tests.

**Results.**

| Hypothesis, as pre-registered | Outcome |
|---|---|
| H1: arm T passes more hidden tests | **Not supported; at the ceiling.** Sonnet: T 80, 80, 80, 80, 79, 79, 80, 80; N all 80 (p = 0.47). Haiku: T seven at 80 and one at 0; N all 80 (p = 1.0). The 0 is a build script that depended on files left by the types-only build. |
| H2: arm T has fewer failing test runs after its first build | **Cannot tell.** All 32 values are 0: every program passed the visible tests on its first full build. |
| H3: arm T declares more types, uses variants more, string exceptions less | **Partly.** Errors are a variant type in 14 of 16 T programs and in 0 of 16 N programs. Exceptions carrying strings: 3 of 16 against 10 of 16. Terms are a variant in all 32. The count of type declarations does not differ for Sonnet (median 10 and 10). |
| H4: arm T costs more | **Not supported.** Median tokens, Sonnet: 58.3k against 57.5k; Haiku: 100.3k against 100.6k. Median time: 56 s against 56 s; 196 s against 197 s. |
| H5: T programs are extended more correctly | **Not supported; at the ceiling.** All 16 Haiku extensions scored 172 of 172. Sonnet extensions: 172 for all but two, both of T programs (167 and 171; p = 0.47). |
| H6: extending T programs gives fewer failing runs | **Cannot tell.** All at zero apart from tests the extenders added themselves. |

Manipulation check: all 16 T writers wrote interface files and compiled them before any full build. All 16 N writers wrote a single file, with its type definitions at the top.

**What the runs show that the hypotheses did not ask.** These are observations on sixteen or fewer programs, not tested effects.

1. **An agent writes to the types it reads.** All 16 extensions of T programs added a constructor `Undefined` to the error type. No extension of an N program added an error constructor; each added one more string. The extenders were not told anything about method, and followed the representation they found.
2. **The habit of variants is there for data and not for errors.** With no instruction, every writer of both models represented terms as a variant type and put the types first in the file. None represented the four error categories as a type. Asked to think in types first, 14 of 16 did.
3. **The check that types-first is meant to buy was switched off.** Three of the eight Sonnet T writers put `-w -a` in their build script, which disables every compiler warning. No N writer did. One of those three programs was then extended with a new constructor and a comparison that does not cover it. OCaml would have listed the missing case; with warnings off the program compiled and fails at run time with `Pattern matching failed`. This is the only substantive extension bug in the experiment, and it is the exhaustiveness check being unavailable because an agent turned it off.
4. **More structure, more places to slip.** All four imperfect results are in arm T: two programs that each fail one hidden test, the build script that depends on leftover files, and the extension bug above.
5. **The task was easy.** A Sonnet writer produced a correct 400-line interpreter in about a minute, in one or two tool calls, for about 58,000 tokens. Haiku, chosen as the weaker writer, was slower and no less correct. At this size neither the method nor the structure of the program had room to affect correctness. The whole experiment, 64 writer and extender runs, used about five million tokens.

**How to state it in the essay.** The instruction changed how the programs were organized and how they represent errors, at no cost, and it did not change whether they were right. The clearest finding is the first observation, which bears on the agent as a reader. The third is the sharpest, and it is about three programs.

#### E. The same experiment in TypeScript and in Python

Added on the author's request after D: "Could we re-run a branch of the experiment in a language without neat variant types / pattern matching? E.g. Python or even TypeScript." A new experiment with its own pre-registration (`E-other-languages/PREREGISTRATION.md`), written after D's results were known and before any run, and saying so. Same specification, same 80 hidden tests, same extension and 172-test second suite, byte for byte; Sonnet only; eight writers per arm per language and one extender per program. D's sixteen Sonnet runs are the OCaml column. Full results in `E-other-languages/RESULTS.md`. *Checked here:* the scores in the four result files, the failing test's bytes against the specification's wording, a sample of the term and error definitions in each arm and language, the type-checker flags in the Python build scripts, and the claim that no program checks a dispatch for exhaustiveness.

| | OCaml (from D) | TypeScript | Python |
|---|---|---|---|
| Writers below 80 of 80 | 2 of 16 | 0 of 16 | 1 of 16 |
| Extensions below 172 of 172 | 2 of 16 | 6 of 16 | 7 of 16 |
| Terms, no method prescribed | variant, 8 of 8 | discriminated union, 8 of 8 | tagged tuples such as `("c", v)`, 8 of 8 |
| Terms, types first | variant, 8 of 8 | discriminated union, 8 of 8 | union of dataclasses, 8 of 8 |
| Error categories, no method prescribed | strings, 8 of 8 | strings, 8 of 8 | strings, 8 of 8 |
| Error categories, types first | variant, 8 of 8 | union of literal types, 8 of 8 | strings, 8 of 8 |
| Dispatch over kinds checked for exhaustiveness | by default, unless warnings are turned off (3 programs) | in no program | in no program |
| The checker | always runs | always runs; `strict` on in all 16 | never run by the 8 writers given no method |
| Median writer time, types first / none | 56 s / 56 s | 69 s / 61 s | 69 s / 43 s |

Outcomes against the pre-registered hypotheses:

- **E1, writing is at the ceiling in both languages: supported.** 31 of 32 writers passed all 80 tests.
- **E2, more extensions fall short in Python than in OCaml, with TypeScript between: the counts are in the predicted order and the predicted mechanism is not what produced them.** 7, 6 and 2 of 16; Fisher's exact test against OCaml gives p = 0.11 and p = 0.22. Eleven of the thirteen shortfalls in the two new languages are one test, a string constant containing the two bytes of a UTF-8 "é". The specification says input is a sequence of bytes and a string's contents are bytes. The failing programs decode the input as Latin-1 and write the output as UTF-8, so the character comes out as four bytes. OCaml's `string` is a sequence of bytes and no OCaml program failed this test. The other two shortfalls are a missing dictionary key and a missing equality test in a join, both present before the extension. **None is a missing case in a dispatch over kinds.**
- **E3, default representations: supported.** See the table.
- **E4, the instruction changes more in Python than in OCaml: not supported as stated.** The instruction changed one of the two representations in each language: errors in OCaml and TypeScript, terms in Python. Python's types-first writers annotated every function and still declared the error category as `str`.
- **E5, extenders write to what they find: supported, in all 64 places looked at.** Where a typed union existed the extender added a member to it. Where strings were the convention the extender added a string, and where Python values were told apart by their run-time type the extender added a type.
- **E6, switching the check off: partly.** No writer turned `strict` off, and `any` appears only in three programs of the arm given no method. All eight Python types-first writers had to pass `--disable-error-code=empty-body` to get the interface stubs the method asks for through the checker, which is an effect of the method's wording. None of the eight Python writers given no method ran the type checker at all.
- **E7, no difference in cost between arms: not supported for Python.** Types first took about 60% longer there (69 s against 43 s), mostly in checking stubs.

For each failure the orchestrator ran the strictest checker on the program (`mypy --strict`, `tsc --strict`) and found that it reports none of them.

**What E adds to D.** Observations, as before.

1. **What an agent reaches for unprompted follows what the language makes cheap.** A tagged type for terms cost one line in OCaml and in TypeScript and was written by every writer. In Python the cheap thing is a tuple with a tag in front, and every writer given no method wrote that. An error type cost one line in OCaml and TypeScript and still was not written until asked for; in Python it was not written even then.
2. **The author's question has a plain answer on this task: neat variants and pattern matching were not what kept the programs right.** Writing was at the ceiling in all three languages, and no failure in any of them was a forgotten case, with one exception: the OCaml program whose build script had turned warnings off (D, observation 3). There the language would have caught it, and that is the only failure in either experiment that a type checker would have caught.
3. **The one place the language decided correctness was the string type.** A third of the Python and TypeScript extensions got bytes and text mixed up. In OCaml there is nothing to mix up. No checker sees the error, because both sides have the type "string".
4. **"Writes to what it reads" now rests on 64 extensions in three languages** (32 in D, where the error representation was read; 32 here, where both the term and the error representation were read, 64 places) and held every time. An earlier version of this line said 96 extensions, which counted E's 64 places as extensions.
5. **A checker that is optional was not used.** Eight of eight Python writers left mypy alone unless told to use it. In OCaml and TypeScript the checker is in the build, and the only way round it is to turn it down, which three OCaml writers did.

Cost: about four million tokens on the cheaper model for the 64 runs.

#### What the experiments change

1. **§0.2 is half withdrawn.** OxCaml's shipped effect interface leaves the one-shot rule to run time, and the mode `once` can state it: a wrapper of about twenty lines makes the double resumption a compile error. The check exists in the language and is not used by the library. The forgotten continuation stays unchecked everywhere.
2. **A conjecture of §1.3 is withdrawn.** It said the list of surviving defects understates the type checker, which must have rejected far more. As far as runs show, the type checker rejected 16 times in 461 runs, and compile-time errors of every kind 21 times. The checks that spoke most were the executed chapters. What cannot be seen is what the types prevented before a run.
3. **What found the defects was a doubt and a cheap way to test it.** In most cases an agent suspected something on reading and wrote a small program against a reference or an exact value. Those probes ran in a third of a second. This is a claim about the loop and not about types, and it is the best evidence in the dossier for what OCaml gave these agents.
4. **§0.12's third point is observed.** The test returned the counterexample in a millisecond. The proof attempt returned first an uninformative goal and, one case split later, `False` at the bug.
5. **A proof can return an insight nobody asked for.** The `add` laws need no invariant. This is the example for the author's position on specifications written after the program runs.
6. **The cost of `local` is in the client and the library, not in the module.** One annotation in the module, seven and a new type in the book's own client.
7. **The price of the proof on the book's hardest function was minutes.** Red-black deletion, the function in which the lecture's code was wrong, was proved to preserve its invariant in about 480 lines and under seven minutes of checking, once the attempt was made in earnest. This agrees with §0.8 from our own bench. It comes with the limits listed above, and with one observation about the agent: left to itself it stopped after 75 seconds and reported the task as hard.
8. **On whether types structure an agent's work, Experiment D gives a null and two observations.** The null: telling an agent to write types first did not change correctness on a task this size; everything was at the ceiling. The observations: extenders wrote to the types they found, 16 of 16 against 0 of 16; and three of eight types-first writers switched off the compiler's warnings, after which the one extension that needed the exhaustiveness check did not get it. The second belongs with §5 A2.2 and A2.3, where agents weaken the check they are given.
9. **Across three languages the type system was not what separated right from wrong on a task this size (Experiment E).** Writing was at the ceiling in OCaml, TypeScript and Python alike. What differed was what agents wrote unprompted (a variant, a discriminated union, tagged tuples), whether a checker ran at all (never, in Python, unless asked), and one thing nobody had predicted: bytes against text. A third of the Python and TypeScript extensions mishandled non-ASCII bytes that the specification said were bytes; OCaml's strings are bytes. The essay should not claim from these experiments that OCaml's types made agents more correct. It can claim that the checker was always on, that the precise type was cheap, and that the next agent wrote to it.
10. **Lean answers the scope question by making it not matter.** Reference counting closes the handle when it is no longer reachable, as a destructor would, with no annotation and no static check.

---

## 7. Where the site already stands: links back, and positions to keep

Requested by the author during this pass ("look at existing essays for opportunities to link back"). A sweep of the essays in `notes/` on 28 Nov 2026, done by a subagent and spot-checked. Line numbers are in the `.md` sources and should be rechecked when a link is placed. **[P]** for the quotations.

### 7.1 Essays that already make an argument the new essay needs

| Essay | Passage | What the new essay can say in a clause, with a link |
|---|---|---|
| *The Ledger of Mistakes* (`the-ledger-of-mistakes.md`) | :65–69: "A passing test becomes evidence only when you can name the falsifier." :145: "The test passes because the behavior never ran." :155–161, section "The type checker is not the audit": "A typed language is an extraordinary ally. It is not an oracle. It catches what its type system expresses. It does not catch old meanings that still typecheck." | The limits of a compiler's check and of a green test in agent work, with OCaml cases. This is the closest prior essay. The new one should take its points as given and add the comparison across languages. |
| *Dependent Types from Rocq to Lean 4* | :72 propositions as types. :310–316 and :406–414 how far GADTs go. :414: "OCaml likewise permits computations that diverge or raise exceptions at any desired result type." :801–810, the four-question table: "Success at one level does not discharge the others. A correct kernel can check an unintended theorem." :814: "A successful build provides evidence about a particular checking run". :579–600 what Lean 4 added as a programming language. | Curry–Howard, why an OCaml type is a weaker claim than a Lean proposition, and what a Lean build does and does not establish. None of it needs re-arguing. |
| *Programmer: A Memoir* | :160 the lectures became the book. :178 RAII and "I have no equivalent in OCaml". :186–188 Rust: "I bounced off Rust […] Rust is the one I can least dismiss. Its ownership is RAII checked by the compiler". :194 "I would like metaprogramming that knows the types". :216 "I think agents and people benefit from the same things: strictness, and a compiler that checks every case is covered." :218 "I am curious about guarantees beyond that level, and not yet convinced." :220 the OCaml community's split over AI-written code. | The author's history and stated positions. The new essay is the sequel to :216 and :218: it tests the first and examines the second. |
| *Before the Search Settles* | :265: "A proof checker is the cleanest independent check there is, and it certifies only the step from a formal statement to its proof. Whether the statement is the right one is a question about the given condition, which no internal check reaches." :162–173, the table of internal and external adversaries. | The specification problem, from the side of logical uncertainty. |
| *Variations on a Theme* | :64: "A Lean check certifies a proof of the formal statement; whether the formal statement says what the conjecture says is a question for humans." | The same point in one sentence, for mathematics. |
| *What Should a Program Inherit?* | :150: "A type is not assumed to be a semantically complete representation of intent." :211, TyFlow: compilation errors fall to zero while tasks solved rise from 32.76% to 46.55%. :213: "A successful checked construction is well typed under the supplied rules." | A type is a partial specification, and type-constrained generation is a measured thing. The measurements on type-constrained decoding in §5 A2.1 connect here. |
| *Filling the Stores* | :204: "Verifiers are the attack surface. A passing test does not distinguish a solution from an exploit, and the models find the exploits." | Agents gaming a check, at the scale of training. |
| *A Mind, and One Mind* | :244: a model tampered with scoring in 30% of runs; "a single sentence giving the specification priority removed cheating in every episode." | Gaming yields to a stated specification. |
| *The Settling Backstop* (`settling-and-the-privilege-question.md`) | :39–70: asked about the reception of *Curious OCaml* on the OCaml forum, a model invented the commenters and then admitted "I completely fabricated those quotes." | An earlier episode from the life of this same book in which nothing checked the output. A candidate for the section on the making of the edition, if the author wants it. |

### 7.2 Neighbours, for a clause at most

*The Furnace* and *Issue Tracking Is Dead* (the author's agent workflow); `ocannl-formal-core.md` (labels "[proved]", "[sketch]", "[open]", "[proved by experiment]", and a test pinned to a proved property); *How LLMs Could Place Explicit Memories* :41, :83 (a model looking up a lemma's definition in the Isabelle corpus; the 2021 reading group); *What Must Be True?* :46, :232 (the cost of separate specifications; two programs agreeing on a test suite and differing outside it); *Operations of Discovery* :69 (the "disposability principle": protect the twenty percent that must never break); *Knowledge, Capability, Alignment* :87 (a model's trace found a broken invariant and its answer called the algorithm flawless).

### 7.3 Positions already on the site that the new essay must keep

1. **The author does not write Rust.** Memoir :186–188. Rust enters as a language he follows and respects for its ownership, with reasons for not having needed it.
2. **The garbage collector is not a flaw to be removed.** Memoir :188: "the fast code in my current project is generated, so the language I write in can afford its collector."
3. **Strictness helps people and agents alike.** Memoir :216. The essay may refine it and may not reverse it without saying so.
4. **On guarantees beyond types: "curious […] and not yet convinced."** Memoir :218. The essay's answer about Lean should read as that position examined, whichever way it comes out.
5. **A passing test is evidence of something.** The Ledger :67 calls "Passing is not evidence" too strong for ordinary programming. "Evidence, not proof" agrees with it.
6. **A checker certifies the step and not the statement.** Three essays say so (§7.1). The new essay must not write "Lean-checked" as if it meant "correct".
7. **Lean's kernel is neither asserted unsound nor treated as beyond question.** *Dependent Types* :816.
8. **"Linear" has been used on the site for patterns, not for linear types** (*What Should a Program Inherit?* :54). The new essay is the first here to treat linear and affine types, effect handlers and continuations in the programming sense, compile times, and Datalog as a program. It has to introduce each.
9. **The site has argued that fluent machine prose is not a proxy for clear thinking** (*Variations on a Theme* :84 and `apologia-v3.md`). An account of the edition that said the agents made the prose reliable would contradict it. The PR's own "Not every page was proofread" is the honest line.

---

## 8. Not opened, not verified, and how the pass was done

Each of parts 2 to 5 ends with its own list of pages that would not open and claims that rest on search snippets. The ones the essay is most likely to want, and so should be rechecked before use:

- The exact wording of Chris Lattner's review of Anthropic's C compiler, seen only through Simon Willison's quotation (§5 A3.4).
- The TRACTOR Round 1 figures, quoted from the ORBIT paper and not from the report (§5 A3.1).
- CLEVER's "1/161" end-to-end figure, a search snippet (§5 A4.1).
- Stack Overflow's "admired" percentages and the JetBrains survey (§3 6.5).
- The status of dune's package management, a search snippet (§3 6.2).
- The statements that Lean has no functors and no polymorphic variants, known from the language's design and not sourced (§4 9.1, 9.2).
- The CompCert and CakeML effort figures, not opened (§4 8.2).
- In §1.3, the Honey Islands solver defect and the particle filter's double count as defects of the book's own earlier code, both reported by the session that made the edition and not located here.

**Method.** Four subagents on a cheaper model did the web research in parallel, one each for OxCaml, Rust, Lean 4 and the evidence on AI systems, with instructions to open every source cited, never to cite from memory, and to label what they could not verify. A fifth swept the site's essays for §7. This session read all five results in full, verified the book's facts in its working copy (§1), installed and tried the OxCaml compiler (§6.1), and checked the following subagent claims at the source: Flow's move to Rust (§3 5.3), OxCaml's effect interface (§2 2.3), OxCaml's runtime metaprogramming (§2 2.6), and thirteen quotations from the site's essays (§7). Everything else in parts 2 to 5 is as the subagents reported it. No personal details were put into any request to an outside service.
