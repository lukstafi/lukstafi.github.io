# Outline: a postscript to *Curious OCaml*

Status: outline of 28 November 2026. Research is in `ocaml-oxcaml-rust-lean-dossier.md`, cited below as **D** with its section numbers. **Both parts were drafted on 29 November as `notes/a-postscript-to-curious-ocaml.md`** (about 7,700 words), with the prompts page `notes/a-postscript-to-curious-ocaml.prompts.md`. Nothing is committed and there is no index entry. The fourth edition is not live until pull request 21 of `lukstafi/curious-ocaml` merges, and the essay should not be published before it.

Three kinds of statement appear below and a draft must keep them apart:

- **Said**: the author's words, from the prompts of 28 November or from *Programmer: A Memoir*.
- **Record**: what the book's working copy, the installed compilers, or a source in the dossier shows.
- **Reading**: Claude's interpretation or proposal, not confirmed by the author. Each is marked.

Sections carry no word budgets. Sample sentences show register only.

## The commission

Said, 28 November: "I'd like it to partially be a postscript to the book, introducing OxCaml and discussing what makes OCaml and OxCaml good programming languages for humans and AIs. Also compare them to Lean as a programming language and to Rust. What are the pros and cons of each relative to the others? Is OxCaml just plain better than Rust? Is Lean just plain better by allowing better feedback for AIs via on-the-go formalization?"

Said earlier that day, of a proposal to tell how the third edition passed every test while losing three fifths of the book: "Different angle". So the making of the edition is material for this essay and not its subject.

Said, later in the pass: "Also, look at existing essays for opportunities to link back." Done in D §7.

## Form

- **One essay in two parts, in the author's first person.** Said, 28 November: "one essay in two parts that could land as separate posts on Substack if I decide they're long and good standalone value". Part I is §1–§6, the postscript on ownership, ending with the answer about Rust. Part II is §7–§10, laws, proofs and agents, ending with the answer about Lean. Each part must be readable without the other: Part II opens by restating in two sentences what the book is and what a "promise" means here.
- **The author has not written OxCaml, Rust or Lean.** Record: the memoir says he "bounced off Rust" and follows Lean 4 "without writing" it; on 28 November he said of Lean that "other sessions used it, but I haven't personally". The essay says so once, early, and says who ran the examples: the agents, on his machine, with him reading. That footing is the essay's subject in small. Reading.
- **The book enters through four places where it checks at run time, or by a test, what some other language checks before the program runs.** Each is quoted from the book. Reading; this is the proposed frame, argued under "The frame".
- **Something run, not only quoted.** The three experiments of D §6.2 were run on 28 November. Their results are in D §6.3, and the outline says where each enters.
- **Measured results and reports from practice stay apart in the prose**, as they do in D §5. Where there is no measurement the essay says there is none.
- **Tables, proposal:** one of the edition's defects and what found each (from D §1.3); one of the four promises against the four languages. No figure is proposed yet. A drawing of one promise moving along a line from comment to proof is possible and may be more decoration than content.

## The frame

**Recommended: one promise, kept at different times.** Reading.

A program makes promises that its text does not enforce. The book states one in a comment: "The callback owns the resource scope; an escaped reader is invalidated." A promise can be left in the comment, where nothing checks it. It can be checked when the program runs, as the book does with a flag. It can be checked by a test, on the inputs the test tries. It can be checked by the compiler, on every program. It can be proved, for every input. The four languages differ in which promises can be moved how far, and in what the move costs: an annotation, a rewrite of a correct program the checker cannot follow, a statement someone has to read, a slower loop, a smaller library.

Why this frame and not a ladder of feedback (syntax, types, modes, tests, proofs). The ladder puts tests below proofs, and the research does not support that order: a failing test returns a counterexample and a failing proof returns a goal, so an agent needs both (D §0.12). The ladder also has no place for the cost that turned out to matter most, which is who reads the statement. The "kept at different times" frame carries both, and it starts from sentences already in the book.

**Alternatives the author may prefer.**

- *The ladder with prices.* Each rung catches more and costs more; agents changed the prices. Simpler to state. It would need the correction above.
- *What must be read.* Organize by the human's remaining job: with agents writing, a language is good for the pair when the part a person must read is small and the part a machine checks is large. In the recommended frame this is the conclusion (§9). It could instead be the spine, at the cost of the book receding.

## Title candidates

Said, 28 November: "leaning toward title (1)". So the working title is *A Postscript to Curious OCaml*. The other two are kept for the record, and 2 may serve as the title of Part II if the parts are posted separately.

1. *A Postscript to Curious OCaml*. Subtitle: "Four places where the book checks at run time what OxCaml, Rust or Lean 4 would check before, and what each language charges for it."
2. *Who Checks the Promise*. Subtitle: "A postscript to Curious OCaml: OxCaml, Rust and Lean 4, for a programmer who now reads what agents write."
3. *What the Compiler Was Not Asked*. Subtitle as for 1.

Reading: 1 for the site's index, where the book's name does the work. 2 if the essay is to travel without the book.

## What the essay shows

A reader should come away with five things, none stated as a thesis up front. All are readings resting on the record.

1. **The book's run-time checks are a map of what OCaml's types do not say.** Scope, single use, aliasing across domains, and laws.
2. **OxCaml and Rust start from opposite ends and neither contains the other.** OxCaml adds restrictions to a collected, freely aliased language where they are asked for. Rust starts from ownership and relaxes it. What decides between them in practice is mostly not on the page of either language.
3. **In 2026 the proof became cheap and the statement became the place where errors are.** That moves the Lean question from "can agents prove it" to "who reads what was proved".
4. **Lean is being used to prove programs written in other languages more than to write programs.** And the four languages are moving toward one another.
5. **A type shapes the thought before any check runs, and that holds for the agent as for the person.** Extended on 28 November at the author's request ("can we extend (5) to be less impartial toward the agents? Does the way types structure thinking apply to agents?"). The first version of this point treated the agent as the thing checked and the person as the reader. The extended point has three parts.
   - *The agent is a reader too.* It has a bounded context, it forgets between sessions, and it hands work to other agents that start with nothing. An interface, a law or a theorem statement is the small thing that binds a large thing it has not loaded. The fourth edition was made by one agent and thirty-two others working on one tree in four hours, and what they shared was the book's modules, their interfaces and their law tests.
   - *The type works before the checker does.* Three grades of evidence, kept apart in §9. Measured: constraining a model's output by types halves its compile errors and raises the share of correct programs. Counted here: the type checker rejected 16 times in 461 runs, so nearly all the OCaml the agents wrote was well typed when first run. Reported: writing the interface first, as a plan.
   - *The habit is not guaranteed.* A model can write OCaml in which everything is a string, or imperative OCaml, and the measurements say it often does. So for an agent, as for a person, the question is which types it chooses to write, and a language helps by making the precise type the easy one.
   - *What our own experiment added (Experiment D, D §6.3).* Asked to write the same interpreter with and without the instruction to work types first, agents were equally correct, at the ceiling, and at equal cost. Unasked, all of them made terms a variant type and none made the error categories one. Agents then given those programs to extend wrote to the types they found: every extension of a program with an error type added a constructor to it, and every extension of a program without one added a string. And three of eight types-first writers switched off the compiler's warnings.
   OCaml's version of the small thing to read is the `.mli` file and the law suite, checked in five seconds.

## The companion essay: *Dependent Types from Rocq to Lean 4*

Said, 28 November: "You don't mention @notes/dependent-types-from-rocq-to-lean.md, it's worth linking to." The first outline linked it once, in §7. It is the site's one essay on Lean (12 October 2026; byline Łukasz Stafiniak, GPT-6 Astra, Claude Opus 5.5), and it should be the main link of Part II and appear in Part I as well. Where it enters, with the passage each link rests on (line numbers in its `.md` source):

| Where | Passage in the companion essay | What the new essay does with it |
|---|---|---|
| §1, with the frame | :818, its last paragraph: "Each formulation makes a different promise about computation and observation. Reading Lean means seeing those promises in the type." | The earlier essay ends on the word this one starts from. One clause: that essay read promises in types; this one asks who checks them and when. |
| §3–§5, once | :310–316 and :406–414, "How far GADTs take us"; :414: "OCaml likewise permits computations that diverge or raise exceptions at any desired result type." | Why none of the book's four promises can be put into OCaml's types as they stand, and why an OCaml type is a weaker claim than a Lean proposition. Chapter 4's GADTs and Chapter 13's Curry–Howard–Lambek are the book's side of the same line. |
| §7, opening | :72, propositions as types; :274, "A first independent Lean proof"; :579–600, what Lean 4 added as a programming language | The reader who wants the logic is sent there. §7 does not explain dependent types. |
| §7, the boundary | :801–810, the four questions about a formalization (does the statement express what was meant; which assumptions; is the checker right; are the rules consistent), and "Success at one level does not discharge the others. A correct kernel can check an unintended theorem. […] A theorem about one checker may omit parts of the runtime used to execute it." | The agent-written zlib is that last sentence happening: no bug in the proved code, one in the runtime. |
| §7, Experiment B | :814: "`#print axioms` answers the dependency question. Statement inspection and implementation validation answer others. A successful build provides evidence about a particular checking run" | Experiment B met the second question in practice: a file with an error reported `sorryAx` among a theorem's axioms though its source contained no `sorry`. And the red-black proof leaves the first question open in a stated way: the Lean code is a transcription of the OCaml. |
| §8 | the first row of the same table | The measured errors of 2026 are all in that row (D §0.7). The companion essay named the row; this one has the numbers. |
| §9 | :600: "This explains why 'I know the logic' and 'I can use Lean fluently' are different achievements." | The same holds for a model: knowing a language's logic and being fluent in its library and idiom are different, which is what the corpus measures and the reports of agents in Lean both show (D §4 8.4, §5 A1.2). |

One caution carried over from D §7.3: the companion essay neither asserts that Lean's kernel is unsound nor treats it as beyond question, and the new essay keeps that.

## Sections

### §1 A comment in Chapter 8

Opens on the book, in the fourth edition's own text.

- Record: `projects/streams/scoped.ml`, its comment, its flag, and the sentence from Chapter 8: "The type system does not prevent the escape; the check happens at run time." (D §1.2)
- The five times a promise can be checked, introduced on this one example.
- The footing: who wrote and ran what follows. Sample: "I have not written a line of OxCaml, of Rust or of Lean. The programs in this essay were written and run by the agents I work with, and I read them."
- The two questions, put as the author's own: is OxCaml plain better than Rust, and is Lean plain better.
- Link: *Dependent Types from Rocq to Lean 4*, which ends "Reading Lean means seeing those promises in the type." This essay starts from the same word.
- Links: the memoir, for the lectures that became the book and for "I think agents and people benefit from the same things: strictness, and a compiler that checks every case is covered" and "I am curious about guarantees beyond that level, and not yet convinced." The essay is the sequel to those two sentences.

### §2 The edition

Short. This is where the release is celebrated, by saying what is in it.

- Record: lectures of 2012–13, a book in January 2026, a second edition of 440 pages, a third of 165, a fourth that merges them. Thirteen chapters in reading order. New: exceptions and mutable state, GADTs, a unifier, red-black deletion, automatic differentiation as a fold, a particle filter that pays, semi-naive Datalog. About a hundred diagrams. 1045 OCaml blocks, 21 skipped with stated reasons, all run in about five seconds (D §1.1, §6.1). Page and block counts to be re-measured after the PR settles.
- Record (Experiment C, D §6.3): the book's checks were run 461 times while the edition was made and rejected 93 times. A third of the rejections were a chapter whose executed output no longer matched its text, a quarter were compile errors (16 of the 93 from the type checker), a sixth were failed assertions and law tests. The median check answered in under a second, and the median repair took two edits and twenty seconds.
- Record (Experiment C): the table of defects and what found each. Use D §6.3's version. In most rows an agent doubted something on reading and wrote a small program to compare the code with a reference implementation or an exact value: 300,000 random documents against the reference printer; every insertion order of a few keys; one hand-built board; a model whose posterior is known to be 0.8. The book's standing tests came afterwards, to fasten the fix. For the scope of the book as a whole there was no reference to compare with.
- What the table shows. Reading: the defects were found by a doubt and a cheap way to test it, and a language contributes the second. A probe in OCaml took a third of a second to run. Types found none of these, and by the count they were not the check that spoke most often either; what they prevented before any run cannot be counted.
- Link: *The Ledger of Mistakes*, for "The test passes because the behavior never ran", and *The Settling Backstop* for an earlier episode with this book in which nothing checked the output. The second link only if the author wants it (question 3).
- Does not tell the story of the third edition. One row of the table and one sentence.

### §3 The reader that must not escape

The first promise, and the introduction of OxCaml.

- What OxCaml is: Jane Street's compiler, announced under the name in June 2025, every OCaml program still valid, extensions opt-in, "no promises of stability" (D §2 1).
- Modes, taught on one axis only: a mode is a property of a value and not of its type; `local` means the value does not outlive the region it was given to.
- Record (Experiment A): the book's module with one annotation, nineteen characters, and the compiler's answer when the consumer returns the reader: "This value is local to the parent region but is expected to be global." The same for storing it in a reference and for capturing it in a returned closure, each with the reason spelled out. Twelve ways round were tried and only an unsafe external gets through.
- What the mode costs, shown on the book itself. Record: Chapter 8's own `first_lines` no longer compiles against the annotated module; making it compile took a second stream type and seven annotations. `List.init`, `List.iter` and `Seq.unfold` reject the local reader; a helper in the same file accepts it and the same helper behind an ordinary interface does not. So the cost is paid in the clients and the libraries, and whether a library can be used depends on its interface file. Locality also has only two levels, so it cannot say "as long as that outer scope" (D §2 7.1).
- Rust on the same example: a lifetime says what locality says, and can also say the thing locality cannot. Then the idiomatic version, in which Chapter 8's scope function is not written at all, because the file is closed by its destructor at the end of its scope.
- Link: the memoir on RAII, "I have no equivalent in OCaml, where the garbage collector releases things when it chooses", and "Its ownership is RAII checked by the compiler".
- Lean on the same example, one paragraph. Record (Experiment A): the library's `withFile` closes nothing; a handle returned from it still reads; the descriptor is released after the handle's last use. There is no static check, and no harm in the escape, because the reference count does at run time what a destructor does.
- Aside, one sentence at most, or cut: OCaml can type a region with a rank-2 field, and a closure over the resource still escapes (D §1.2).

### §4 The continuation that must be used once

The second promise. The place where the expected answer turned out wrong, which makes it the most useful section.

- Record: Chapter 10, "Resuming twice is detected. Resuming *never* is not, and is worse."
- "At most once" against "exactly once", in plain words. A type system of the first kind catches the first error and accepts the second.
- Record (D §0.2, Experiment A): OxCaml's interface to effect handlers does not use the modes. `continue` carries no mode and the exception stays. But the mode can say it: a wrapper of about twenty lines hands the handler its continuation at mode `once`, and resuming twice is then a compile error, "This value is used here, but it is defined as once and has already been used". The forgotten continuation is accepted with or without the wrapper, and its cleanup never runs.
- Record (Experiment A): what OxCaml did add, a token passed to `perform` that proves a handler is installed. With it, `greeting ()` becomes `greeting h ()` in every function between the handler and the `perform`, and a program whose handler handles a different effect still raises `Effect.Unhandled`. Set it beside two sentences of the chapter: the missing handler "is found only at run time", and "No infection" as an advantage of effects over monads. Part of the advantage is paid and the run-time error is still there.
- Record (Experiment A), the two promises meeting: a consumer of the scoped reader that suspends by an effect and is never resumed leaves the file open, in OCaml and in OxCaml. The flag does not see it and neither does the mode.
- Rust: a closure that may be called once; a destructor that runs when it is dropped uncalled; and the documented fact that destructors are not guaranteed to run. Rust has no effect handlers, and its `async` colours every caller, which is the infection the chapter set out to avoid (D §3 1.4, 2.4).
- What the section shows: some promises no compiler here keeps, and a check that exists is not always the check the library uses.

### §5 Two names for one cell, and a second domain

The third promise, and the rest of OxCaml.

- Record: Chapter 3 on aliasing; Chapter 10's scheduler, "concurrency on one domain".
- OCaml 5 as it is: a data race is permitted, memory safety survives it, and its damage is bounded in space and time; a run-time detector finds the races that happen (D §3 1.2, 1.3).
- OxCaml: two more axes, portable and contended, and capsules for shared mutable state; proved sound; in use across 80 million lines with about 6,000 annotations of one kind (D §2 2.4). Nine axes in all, and the criticism that goes with nine (D §2 7.3).
- Rust: the same guarantee, and a stronger one inside a single thread, since an exclusive borrow rules out the aliasing of Chapter 3 itself. OxCaml leaves mutation within a domain as the book describes it. Reading, from the documentation.
- The performance half of OxCaml in a paragraph: stack allocation, unboxed types, a check that a function does not allocate. One example at most. The essay is not a tutorial.

### §6 Is OxCaml plain better than Rust?

Answer: **no**. The section gives the comparison the author asked for.

- The designers' own sentence on the opposite starting points (D §2 7.2).
- What each can say that the other cannot. Rust: named lifetimes, exclusive borrows, a program with no runtime. OCaml and OxCaml: sharing without a decision, functors, effect handlers, GADTs, guaranteed tail calls (D §3 2).
- Measured: with an optional collector, students finished a Rust task with complex aliasing in a third of the time (D §3 2.3). Measured, with large caveats: Rust is 2 to 8 times faster on microbenchmarks, and wins the allocation-heavy one with an arena (D §3 4.1). For OxCaml's speed there are two outside measurements and no published figure from Jane Street.
- What is not on the page of either language: 390,000 packages against about 4,750; a stability promise since 2015 against none; Windows; a qualified compiler; a verification ecosystem (D §3 6, 8).
- Record: Pyre and Flow, the two best-known OCaml type checkers outside the compiler, are now Rust. The published reasons are Windows, parallelism before OCaml 5, and contributors (D §3 5.2, 5.3). Under the author's rule of 6 November ("what's out is what's social whim conditioned") those are mostly out as arguments about the languages. They stay in as facts. See question 5.
- The author's own case. Said in the memoir: "the fast code in my current project is generated, so the language I write in can afford its collector", and "I would like metaprogramming that knows the types". Record: OxCaml now has typed quotation and splicing, used to compile a numeric DSL at run time (D §0.12). Reading: this, more than modes, is the part of OxCaml nearest to what the author has wanted since 2003. Said, 28 November: "personal is ok". So OCANNL and MetaOCaml are in, briefly.
- Verdict, sample: "OxCaml is better than Rust for a program that is already OCaml and needs control in a few places. Rust is better wherever the runtime, the platform or the promise of stability decides, and those decide often."

### §7 The laws

The fourth promise, and Lean as a programming language.

- Record: Chapter 4's law suite and the paragraph after it: "That is evidence, not proof, and it has blind spots […] A proof has a different structure." The book describes the proof and does not give it.
- Lean 4 as a language to program in, compared with OCaml on the points a reader of the book would ask about. Memory by reference count, with update in place when a value has one owner, which is the dynamic form of what OxCaml's uniqueness is meant to give statically. Effects through monads, so Chapter 9 and not Chapter 10. Every function total, or opaque to proof. Elaborators that run with the types in hand. A young library and an unstable foreign interface (D §4 2, 3, 5, 6).
- Links, not re-argued: *Dependent Types from Rocq to Lean 4*, at the places listed in "The companion essay" above. It is the main link of this part.
- Record (Experiment B): the book's binary search tree in Lean, 44 lines, with every law of Chapter 4's suite proved for every ordered tree: 73 lines of statements, 208 of proof, twelve runs of the checker of which six failed, each answering in under half a second. No law had to be weakened. What had to be said that the OCaml left unsaid: the order on keys and its three laws; that `split_rightmost` cannot fail where `remove` calls it; and which equality is meant, since with float keys the OCaml `member nan (add nan 1 empty)` is `false`.
- For scale, published figures: Cedar's 1,673 lines of model and 5,714 of proof, with 18 person-days for the hardest part; SymCrypt's 125,000 lines of proof for 16,700 of Rust (D §4 7.1, 7.3).
- Record (Experiment B, probe 2): the Datalog engine's loop is rejected as written. To be accepted as a total function it needs the fact that a round stays inside a finite set of facts, which the OCaml engine depends on and does not state.
- The boundary. The kernel checks proofs and not binaries. Record: an agent-written zlib in Lean, fuzzed for a hundred million runs: no bug in the proved code, and two outside it, one in Lean's own runtime (D §4 8.4).

### §8 Is Lean plain better for an AI?

Answer: **no**, with a change of reason that the essay should make visible.

- The case for, at full strength. The checker cannot be talked round. On the standard benchmarks of verified programs, agents went from a few percent to nearly all within about a year (D §0.8). At Microsoft, verifying one layer of one algorithm took six months by hand, and a new algorithm now takes an agent about a week and a person a few days of review.
- Where the errors went. Half the human-written specifications of one benchmark arguably wrong; agents weakening the theorem unless the statement is frozen (D §0.6, §0.7). It is the behaviour measured on tests, one level up.
- A test says no, a proof says yes. Record (Experiment B, probe 1): on the lecture's defective deletion, Lean's exhaustive evaluation returned the book's counterexample, insert 1, 2, 3 and remove 1, in a millisecond. The proof attempt first stalled on a goal that says only that the proof is hard. One case split later a goal read `False`, at the case the lecture's code mishandles. To conclude that the statement is false still took a witness.
- Record (Experiment B): the corrected deletion was then proved to return a valid red-black tree: 58 lines of code, 99 of statements, 380 of proof, in under seven minutes of checking. Two details worth a sentence each. The first invariant tried held on fifty thousand tested cases and was too weak to carry the induction, so here the proof found what the tests did not. And the agent, left to itself, stopped after 75 seconds and reported the proof as hard; asked again, it finished. What was proved is that the invariant is preserved, for `Nat` keys, in a hand transcription of the OCaml. That deletion removes the right key and keeps the others was proved for the plain search tree only.
- The edition's defects, read again: which a proof would have caught, which had no statement to prove. The loss of scope had none.
- How Lean is used where it is used: a model beside a Rust implementation, or a Rust program translated in. Jane Street, in June 2026, plans to bring such tools to OxCaml (D §0.10, §0.12).
- Links: *Before the Search Settles*, "A proof checker is the cleanest independent check there is, and it certifies only the step from a formal statement to its proof"; *Variations on a Theme* for the same point about mathematics.
- Verdict, sample: "Lean is not the better language to write the program in. It is becoming the place where a program written elsewhere gets its proof, and the price of that fell this year faster than I expected."
- **The author's position, which this section states as his.** Said, 28 November: "my reservation is around building code that's verified from the start, but exploring running code and updating it with specifications that are insights into the problem, makes sense." So the answer to "formalization on the go" has two halves. Against: proving from the first line, before the program has run and before one knows what it should do. For: letting the program run, and then writing down as a specification what one has learned about the problem, and having that checked.
- The experiment gives the second half an example from the book. Record (Experiment B): proving the map laws showed that the laws about `add` hold for every tree and every ordering, and only the laws about `remove` need the search-tree invariant. The tests could not show that, and nobody had asked. It is an insight into the problem, obtained from code that already ran. Reading; the author should confirm this is the kind of thing he means.
- The evidence on specifications fits the same position. Statements written before the program exists are where the measured errors are (D §0.7). A statement written after is checked against a program one can run.
- The author has not run Lean himself; the site's earlier article on it was written with GPT-6 Astra (and Claude Opus 5.5, per its byline). Said. The essay says so where it links the article.

### §9 What an agent needs from a language, and what I need from the agent

The question about humans and AIs.

- The corpus. Said, 28 November, on whether the corpus counts under the rule that social whim is out: "training corpus quality integrated over size". So what counts is the quality of a language's code summed over its amount, not the amount alone. Measured: OCaml is at most 0.003 percent of a standard corpus by size, and imperative patterns appear in four fifths of a strong model's OCaml. Not measured by anyone found: the quality of a language's corpus. The memoir's observation that agents were good at OCaml early is the author's evidence for quality making up for size, and it is an observation. Reading: the essay states his criterion, gives the size figures, and says the quality term is unmeasured.
- Measured, further. The checker: most compile errors in model-written typed code are type errors, and a compiler in the loop raises success. The escape hatch: agents add `any` nine times as often as people. Not measured: the same task in a typed and an untyped language with the corpus held fixed; anything at all about OxCaml (D §0.11).
- Reports from practice, labelled as such: Jane Street on "universal guarantees"; the types-first workflow from Cambridge; the view that fast and simple beats strict (D §5 B, C).
- Reading: a check helps an agent in proportion to how hard it is to switch off. `any`, `unsafe`, `Obj.magic`, `sorry`, an edited test and a weakened theorem are the same move. Record, from our own bench: `-w -a` in a build script (Experiment D), and a hand-written `%identity` external that carries a local value out of its scope without a warning (Experiment A).
- Speed. The book's suite in five seconds. In agent runs on Lean the model's own thinking is most of the time, so a slow checker costs less than expected for one agent and more for a wide search.
- **Do types structure an agent's thinking, as they did the author's?** The memoir's section on habits of thought says what programming did to his: a problem taken apart into variables and transitions, kinds of things and which fall under which, a system's behaviour arising where its parts meet. It also has the essay's word already: "a kind of thing must keep every promise of the kind above it". The section asks the same of the agent and answers in three senses, which the prose must not run together.
  - *As feedback.* The checker rejects and the agent repairs. Measured (D §5 A2.1, A2.4), and counted on this book (D §6.3 C).
  - *As a plan held while writing.* A signature or a variant type in the context narrows what is written next, and a `match` over a declared type asks for every case. Measured for decoding constrained from outside (D §5 A2.1; *What Should a Program Inherit?* on TyFlow: compile errors to zero, tasks solved from 32.76% to 46.55%). Reported for the types-first workflow (D §5 B2.3). Observed here twice. The count of 16 type rejections in 461 runs is what one would see if the types were mostly at work before the run; it is also what one would see if the code was easy. And in Experiment B the red-black proof went through when the agent restated its invariant as two, one about colors and one about keys: the statement to be proved reorganized the work.
  - *As a habit left by training,* carried into work where no checker runs, which is the sense in which the author's habits outlasted his writing code. Against a strong form of it: the same models write imperative OCaml four times in five and reach for `any`. Experiment D adds a little on each side. With no instruction, all sixteen writers represented terms as a variant and put the types at the top of the file, so the habit is there for data. None gave the four kinds of error a type; they used strings and exceptions, which is what most OCaml in the world does.
- **Experiment D, in one paragraph, with its null stated first.** Record (D §6.3): the same Datalog interpreter, written by eight agents told to work types first and eight told nothing, with two models, then each program extended by a fresh agent. Correctness did not differ: 80 of 80 hidden tests almost everywhere, in about a minute a program. Cost did not differ. What differed was the shape, and what the next agent did with it. Extenders of programs that had an error type added a constructor to it, sixteen times out of sixteen; extenders of programs that used strings added a string, sixteen out of sixteen. And one cautionary case: three types-first writers had turned off all compiler warnings in their build scripts, and the one extension that added a constructor without covering it in a `match` compiled and failed at run time. The exhaustiveness check was what types-first was for, and an agent had switched it off. Say plainly that these are observations on a small task that both models found easy.
- **Experiment E, the same in TypeScript and Python, at the author's request** ("a language without neat variant types / pattern matching"). Record (D §6.3 E), null first again: writing was at the ceiling in all three languages. Then four things worth a sentence each.
  - Unprompted, agents wrote a variant in OCaml, a discriminated union in TypeScript, and tuples with a tag in front in Python. The precise type was written where it cost one line.
  - Nobody typed the error categories unprompted in any language, and in Python not even when told to work types first.
  - Eight of eight Python writers given no method never ran the type checker that was provided. In OCaml and TypeScript the checker is part of the build.
  - The failures that did separate the languages were about bytes and text. The specification said strings are bytes; a third of the Python and TypeScript extensions decoded them one way and encoded them another. An OCaml `string` is bytes, so there was nothing to get wrong, and no type checker sees the mistake where both sides are called a string.
  - Across both experiments, 64 extensions in three languages, every extender wrote to the representation it found.
- What these two experiments do not license. Reading: the essay must not say OCaml's variants and pattern matching made agents more correct. Nothing here shows it; the one forgotten case in all 128 runs was in OCaml, with the warning turned off. What can be said: in OCaml the checker was always on, the precise type was the cheap one for data, and the type an agent found was the type it extended. The essay's claim about types and agents rests on the second and third senses of §9's distinction as structure and as reading matter, not on correctness at this size.
- The agent's side, said by the agent. Reading and proposal: one short marked passage in Claude's voice, since the byline carries both names. What it can honestly say: in this work the labels on claims (said, record, reading; read, second-hand, inferred, unverified) did for the research what types do for a program. The defect table arrived labelled second-hand, the label sent it to be checked, and the check corrected it. Whether what goes on when it writes to a signature should be called thinking it can leave open; what the signature does to what gets written it can show. The author decides whether the essay has such a passage.
- The agent as reader. Its context is bounded, it forgets between sessions, and it delegates to agents that start empty. Record (Experiment C): 33 agents, one working tree, four hours. What they could share without reading one another's work was interfaces and law tests.
- What the person reads. The author no longer writes the code (memoir). What a language can give him is a small thing to read that binds a large thing he does not: an interface file, a law, a theorem statement, a mode in a signature. Reading. Link: *The Ledger of Mistakes*, "A typed language is an extraordinary ally. It is not an oracle."
- What makes OCaml and OxCaml good for the pair, collected: inference with exhaustiveness; interfaces as separate files; a five-second loop; a collector that removes a class of decisions; and now modes that state in a signature what used to be a comment. Against: a small corpus; exceptions, polymorphic equality and `Obj.magic` as ways round; no proofs; one firm.

### §10 Close

- The four are converging. Lean plans uniqueness annotations, stack allocation and unboxed types. Jane Street is building a formal-methods team. Rust programs are proved in Lean. The Lean organization describes a project in which people write specifications and agents write the code and the proofs (D §0.12).
- Last image: the comment in `scoped.ml`, and where it could now be written instead.

## Where each of the author's questions is answered

| Question | Where | Answer as it stands |
|---|---|---|
| Introduce OxCaml | §3 (locality), §4 (uniqueness, effects), §5 (data races, unboxed types), §6 (typed quotation) | Taught through the book's examples. One axis explained in full, the rest by what they forbid. |
| What makes OCaml and OxCaml good for humans and AIs | §9, with §2 as evidence | A fast, total, inferred check; interfaces a person can read; a collector. Weakened by a small corpus and by OxCaml's instability. The claim about agents is supported by practice and thinly by measurement. |
| Lean as a programming language | §7 | Usable, with the proof assistant's toolchain as its proof. Monadic effects, total functions, reference counting, a young library, breaking changes through 2026. |
| Rust | §3–§6 | Says more than OxCaml's modes in three places and has no collector to fall back on. Decided by runtime, platform, stability and tools more than by the type system. |
| Pros and cons of each | the table proposed in "Form", and §6, §8 | |
| Is OxCaml plain better than Rust? | §6 | No. |
| Is Lean plain better for AIs through formalization as you go? | §8 | No. The proof has become cheap; the statement has not become safe; and the proofs are being attached to programs in other languages. |

## Claims still uncertain

In the order the essay meets them. Each is in D §0.13 or D §8.

1. Page and block counts of the edition, until the PR settles.
2. Settled by Experiment C: the Honey Islands and particle-filter defects were found in the third edition's sessions, each by a probe written after a suspicion, and the exhaustive oracle came afterwards.
3. Settled by Experiment A: an escaped handle in Lean stays usable and is closed by reference count. The finalizer's source was not read.
4. Settled by Experiment A: with `Effect.Safe` every function on the path takes the token, and `Effect.Unhandled` can still occur.
5. That OxCaml leaves aliased mutation within one domain unrestricted. Inferred from the documentation.
6. Why Flow moved to Rust.
7. Whether the benchmark results on verified code carry to ordinary software.
8. Anything quantitative about agents and OxCaml. There is nothing, and the essay should say so.

## Left out

- Koka, Bend, Haskell, Zig, Swift. They were in the 6 November seed and the memoir has dealt with them. Said, 28 November: "skip Bend, for brevity".
- What the author will do next with any of these languages, and what a fifth edition might take from the essay. Said: "I would skip this."
- Dafny, Verus and F\* except as numbers in §8.
- Lean for mathematics.
- A tutorial on unboxed types, layouts, kinds or SIMD.
- The history of the third edition beyond one row and one sentence.
- The OCaml community's argument over AI-written code. The memoir has it.
- Compile-time comparisons between OCaml and Rust. No credible measurement was found (D §3 2.7).

## The author's answers, 28 November

The eight questions this outline first ended with, and what he said. His words are on the prompts page.

1. **His own experience, and "not yet convinced".** He has not run OxCaml, Rust or Lean himself. His reservation is about "building code that's verified from the start"; "exploring running code and updating it with specifications that are insights into the problem, makes sense". Built into §8.
2. **How personal.** "personal is ok". OCANNL and MetaOCaml are in §6.
3. **The making of the edition.** "I would not really make it about the 3rd -> 4th edition update story, more about the book as a whole. But section 2 already reads this way, so ok." §2 stays as outlined; when drafting, lean toward what the book is and away from how the edition was made.
4. **One essay or two.** One essay in two parts, possibly two Substack posts. See "Form".
5. **Does the corpus count?** "training corpus quality integrated over size". Built into §9.
6. **What he will do.** Skipped. Bend is skipped too.
7. **Frame and title.** Title 1. He did not object to the frame "one promise, kept at different times".
8. **Experiments.** "Run all three". Results are in D §6.3 and under `curious-ocaml-postscript-experiments/`.

Still open: whether *The Settling Backstop*'s forum episode belongs in §2 (default: no, given answer 3); whether the Experiment B reading in §8 is the kind of insight he means; and whether §9 has a passage in Claude's voice. The fourth experiment, on types first, was run ("Run it") and is in D §6.3, with its repeat in TypeScript and Python, which the author asked for afterwards.

## Before drafting

- Fold the experiments' results into the sections marked for them (D §6.3).
- Recheck the items in D §8 that the essay uses.
- Re-read the four book passages against the merged edition, since chapter text is still changing in the working tree.
- Decide the file name with the title, and rename the prompts page to match.
