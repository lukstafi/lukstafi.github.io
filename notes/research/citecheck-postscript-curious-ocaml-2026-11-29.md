# Fact and style check: *A Postscript to Curious OCaml*, draft of 29 Nov 2026

Checked against: the book's working tree (`curious-ocaml-worktrees/book-update-worthiness-91ac3d`, read only); the experiment directories A–E and their logs; the dossier `ocaml-oxcaml-rust-lean-dossier.md` (cited as **D**); the five companion essays and the prompts page; and every external link, fetched on 29 Nov 2026. PDFs that the fetch tool could not read were downloaded and searched with `pdftotext` (Mode Crossing, Data Race Freedom à la Mode, the Cambridge OCaml-and-AI draft, Lorenzen et al. 2024 from the author's site, the SymCrypt HTML). The two Rust snippets were recompiled with rustc 1.100.1 from the scratchpad copies. Numbers in the first column are the draft's line numbers.

> **Resolution, 29 Nov 2026 (added by the drafting session).** This report checked the first draft. The draft was then rewritten against it. All 14 CORRECTED items were applied (page count now "about eight hundred"; eleven of twelve escapes refused; the `?` remark removed; the full double-resume message; ten checker runs; the benchmark links and range; the memoir's wording on objects and on "beyond that level"; the experiment's design described with its two models; the roadmap's dates). The OVERSTATED items were reworded or qualified, except the two where the draft keeps a judgment and marks it as one. Joint work is now written as "we" and Claude's actions are attributed to Claude; the first-person statements that remain for the author to adopt or cut are listed in the session's report. Style items 1–20 were applied. From Part 3: Part II now opens by restating the book and the promises, and the essay gained the limits of the red-black theorem, the `#print axioms` caution, the credit for the Lean essay, the memoir's sentence about strictness, Jane Street's report, the absence of any measurement for OxCaml, and a closing comparison table. Not added, by the author's stated preference to keep the making of the edition short: the table of defects. The two Rust snippets are now in `A-scoped-reader/` as `rust_c_idiom_first_lines.rs` and `rust_c_return_borrow.rs`.

## Summary of verdicts

Counts: VERIFIED 66, CORRECTED 14, OVERSTATED 22, UNVERIFIABLE 4.

| # | Line | Item | Verdict | One-line note |
|---|---|---|---|---|
| 1 | 16–28 | `with_source` listing | VERIFIED | Identical to `projects/streams/scoped.ml` 1–12 |
| 2 | 30 | Ch. 8 "The type system does not prevent the escape…" | VERIFIED | `chapter8/README.md:629` |
| 3 | 3, 34 | "a flag, an exception or a test" | OVERSTATED | Promise 3 is kept by a design choice (one domain) |
| 4 | 38 | OCaml for more than twenty years | VERIFIED | Memoir: a file of March 2003; Caml list July 2003 |
| 5 | 38 | OxCaml "followed without writing" | OVERSTATED | The memoir names Lean and Bend only |
| 6 | 38 | Agents have written all my code for some months | VERIFIED | Memoir, "What I write now" |
| 7 | 40 | "Reading Lean means seeing those promises in the type." | VERIFIED | `dependent-types-from-rocq-to-lean.md:818` |
| 8 | 44 | Course of 2012–13; a book in January 2026 | VERIFIED | Memoir; tag `v1.0` is dated 23 Jan 2026 |
| 9 | 44 | "close to seven hundred pages" | CORRECTED | `pdfinfo` gives 802 pages (PDF built 28 Nov 20:50) |
| 10 | 46 | Parts and the Part III question | VERIFIED | `intro.md` table, verbatim |
| 11 | 48 | What the edition adds; more than a hundred diagrams | VERIFIED | `intro.md`; 104 `chN-*.svg` files |
| 12 | 50 | 1045 blocks, 21 skipped, about five seconds | VERIFIED | `docs/example-coverage.md`; cold `dune runtest` 5.86 s |
| 13 | 50 | "A passing test is evidence about its inputs…" | VERIFIED | `intro.md:70` |
| 14 | 54–57 | The four promises | VERIFIED | Book passages in D §1.2 |
| 15 | 63 | OxCaml: Jane Street's, June 2025, accepts all OCaml | VERIFIED | Blog post 14 Jun 2025; oxcaml.org |
| 16 | 69–72 | The one-line annotation | VERIFIED | `oxcaml_scoped.ml` 2–3 |
| 17 | 76–81 | Escape error message | VERIFIED | A, `ox_escape1_return.ml`, verbatim |
| 18 | 83 | Storing in a ref, returning a closure: rejected | VERIFIED | `ox_escape2`, `ox_escape3` |
| 19 | 83 | "twelve ways round … The compiler refused each" | CORRECTED | Twelve attempts, eleven refused; the twelfth is the external |
| 20 | 85 | Nineteen characters | VERIFIED | `oxcaml_scoped_min.ml`, "+19 characters" |
| 21 | 87–91 | The book's `first_lines` | VERIFIED | `chapter8/README.md:640–642` |
| 22 | 93 | Rejected against the annotated module | VERIFIED | `ox_fr8_book_first_lines.ml` |
| 23 | 95–113 | `lstream` code | VERIFIED | Same tokens as `ox_fix8_local_stream.ml`, which compiled and ran |
| 24 | 115 | A new type and seven annotations | VERIFIED | A, size table |
| 25 | 115 | "The standard library charges the same" | OVERSTATED | `Fun.protect` takes local closures; only parts refuse |
| 26 | 115 | "Jane Street's libraries carry the annotations. The rest … do not." | UNVERIFIABLE | Not in D in this form |
| 27 | 117 | Arena quotation | VERIFIED | Lorenzen et al. 2024, §8, author PDF |
| 28 | 119 | "lifetime may not live long enough" | VERIFIED | `rust_a_escape1`, `rust_a_escape3` |
| 29 | 121–125 | Idiomatic `first_lines` | VERIFIED | Matches `essay-snippets/idiom.rs`; recompiled, prints `Ok(["first", "second"])` |
| 30 | 127 | "including the early return hidden in the `?`" | CORRECTED | That `?` fires only when no file was opened |
| 31 | 127 | "cannot return value referencing local variable `file`" | VERIFIED | `essay-snippets/leak.rs`, E0515, recompiled |
| 32 | 129 | RAII in the memoir | VERIFIED | Memoir lines 178, 188 |
| 33 | 129 | `mem::forget`; "Rust's safety guarantees…" | VERIFIED | std docs; `rust_b_forget.rs` |
| 34 | 131 | Lean `withFile` closes nothing; descriptor gone after last use | VERIFIED | A §4 (finalizer source not read) |
| 35 | 137 | One-shot quotation | VERIFIED | `chapter10/README.md:435`; the final colon became a period |
| 36 | 141 | "Resuming twice is detected…" | VERIFIED | `chapter10/README.md:452`, verbatim |
| 37 | 143 | Affine and linear | VERIFIED | Standard terms; D §1.2 |
| 38 | 145 | OxCaml's `continue` has no mode, same exception | VERIFIED | D §0.2 (installed `effect.mli`); `ox_double_resume.ml` |
| 39 | 147 | Wrapper of about twenty lines | VERIFIED | `oneshot.ml` 18 lines, `oneshot.mli` 8 |
| 40 | 150–153 | `Oneshot` signature excerpt | VERIFIED | First three lines of `oneshot.mli` |
| 41 | 157–164 | Double-resume error | CORRECTED | Recorded output is cut off without a mark |
| 42 | 166 | "None of the four languages has a linear rule" | UNVERIFIABLE | Not in D for Lean; an inference |
| 43 | 168 | Missing-handler quotation; token as proof | VERIFIED | `chapter10/README.md:111`; `effect.mli` via D |
| 44 | 170–173 | `greeting h`, `polite h` | VERIFIED | `ox_safe_ask.ml` |
| 45 | 175 | "three advantages of effects over monads" | OVERSTATED | The book says "Three things have changed" |
| 46 | 177 | Suspended consumer leaves file open, `closes = 0` | VERIFIED | Three `suspend_leak_*` runs |
| 47 | 179 | Rust `async` infects callers "in full" | OVERSTATED | D §3 2.4 supports colouring, not "in full" |
| 48 | 185 | Aliasing quotation; new section | VERIFIED | `chapter3/README.md:858` |
| 49 | 187 | "would need synchronization…" | VERIFIED | `chapter10/README.md:741` |
| 50 | 189 | Memory-model quotation; bounded damage; detector | VERIFIED | OCaml 5.3 manual; D §3 1.3 |
| 51 | 191 | `portable`, `contended` | VERIFIED | D §2 2.4 |
| 52 | 193–200 | `cheer_up` and its error | VERIFIED | D §2 2.4 (documentation) |
| 53 | 202 | Soundness proof; eighty million lines | VERIFIED | POPL 2025 PDF; the 80M figure is in *Mode Crossing* |
| 54 | 204 | Nine axes; April; previews | VERIFIED | D §0.3, §0.4 |
| 55 | 206 | OxCaml leaves one domain as the book describes | OVERSTATED | D labels this its own inference |
| 56 | 208 | Speed features; 29→9 ns; 1.44× | VERIFIED | Both pages, exact |
| 57 | 210 | "Each cell was established by running a program" | OVERSTATED | Lean rows rest partly on docs, one is an analogue |
| 58 | 215 | "closed on every exit: by `Fun.protect`" | OVERSTATED | Not when the consumer is suspended and abandoned |
| 59 | 214–218 | Other table cells | VERIFIED | A summary table |
| 60 | 222 | Designers' sentence on opposite ends | VERIFIED | *Mode Crossing*, p. 2 |
| 61 | 224 | Rust "in the Linux kernel and in firmware" | UNVERIFIABLE | Kernel in D (trade press); firmware not in D |
| 62 | 226 | Bronze GC trial, 4 h vs 12 h | VERIFIED | arXiv 2110.01098 abstract |
| 63 | 226 | Benchmarks link; "two to eight times" | CORRECTED | Linked page is Rust vs C clang; D's own ratios run 1.3–8 |
| 64 | 228 | Package counts; Rust stability; OxCaml quote; Windows | VERIFIED | D §3 6.1–6.4; oxcaml.org |
| 65 | 230 | Install command; `unique_`/`once_` "from last year's tutorials" | UNVERIFIABLE | Keywords gone: verified. "Last year's tutorials": not in D |
| 66 | 232 | Pyre, Flow; "say nothing against the language" | OVERSTATED | Quotes exact; the runtime lock is part of the language |
| 67 | 234 | OCANNL compiles to C and GPU code | VERIFIED | Memoir; repository README |
| 68 | 236 | "`<[ 2 + 3 ]>` is an unevaluated expression of type `<[int]> expr`" | CORRECTED | The quotation has that type; the expression has type `int` |
| 69 | 238 | Verdict | VERIFIED | Matches D's answer in brief |
| 70 | 246 | The law-suite functor | VERIFIED | D §1.2; Ch. 4 §4.12 |
| 71 | 248 | "What have we established? …" | VERIFIED | `chapter4/README.md:1803`, elisions marked |
| 72 | 250 | OCaml type inhabited by a loop or a raise | VERIFIED | Companion essay :414 |
| 73 | 254 | "run twelve times before all of it passed … under half a second" | CORRECTED | Ten runs to green; green run took 0.50 s |
| 74 | 262 | NaN law, "no test in the book uses a key that shows it" | OVERSTATED | Ch. 4 itself notes `nan` and keeps to integer keys |
| 75 | 264 | `add` laws need no invariant and no order laws | VERIFIED | B §1, §8 |
| 76 | 266 | "Lean accepts a recursive function only with a reason why it ends" | OVERSTATED | `partial` and `partial_fixpoint` were accepted |
| 77 | 268 | Lean as a language: RC, monads, elaborators, 955, FFI, breaks | VERIFIED | D §0.10, §0.12 |
| 78 | 274 | VERINA 189; one in twenty; all 189 by October | VERIFIED | D §5 A4.1; arXiv 2610.38174 |
| 79 | 274 | SymCrypt figures and quotation | OVERSTATED | Figures exact; part of the Rust is "experimental", not shipped |
| 80 | 276 | "under seven minutes … between its first check and its last" | CORRECTED | That span is the second phase only |
| 81 | 278 | "first attempt lasted 75 seconds"; quoted sentence | OVERSTATED | 75 s of checker time; the quote is only in D |
| 82 | 280 | Audit 80 of 161; quotes; ImpossibleBench | VERIFIED | arXiv 2605.23772, 2609.15648, 2510.20270 |
| 83 | 282 | Counterexample in 1 ms; stuck goal; `False` | VERIFIED | B §6 |
| 84 | 284 | Fifty thousand cases | VERIFIED | 52,147 |
| 85 | 286 | Nat keys; zlib audit | VERIFIED | B; kirancodes.me (105,823,818 runs) |
| 86 | 288 | Cedar; SymCrypt; Jane Street "means to connect" | OVERSTATED | Minsky: "excited to look for ways of integrating" |
| 87 | 292 | Memoir "guarantees beyond types" | CORRECTED | Memoir: "beyond that level" (strictness and exhaustiveness) |
| 88 | 296 | 33 agents, 461 runs, 93 rejections | VERIFIED | C §1–§2 |
| 89 | 298–304 | Rejection table | OVERSTATED | Row 3 holds 3 runs that are not assertions or law tests |
| 90 | 306 | Median under a second; two edits, twenty seconds | VERIFIED | C §2, §4 |
| 91 | 310 | Defects found by probes; "The probes ran in a third of a second" | OVERSTATED | 0.3 s is the median of one class of runs |
| 92 | 314 | Corpus figures; "Nobody has measured the quality of a corpus" | OVERSTATED | Figures exact; the absence claim is "none found" |
| 93 | 314 | Agents good at OCaml early | VERIFIED | Memoir line 214 |
| 94 | 316 | "Types were where I learned the second" | CORRECTED | Memoir: "I learned it from objects" |
| 95 | 320 | 94 percent of compile errors | OVERSTATED | Average over the models evaluated |
| 96 | 322 | "the same of an older system" in *What Should a Program Inherit?* | CORRECTED | TyFlow is not older, and its result differs |
| 97 | 326 | "Eight agents … Eight …"; each program handed to a fresh agent; prediction | CORRECTED | 16 per arm in OCaml; only Sonnet programs extended, twice each |
| 98 | 328 | "about four hundred lines in about a minute" | CORRECTED | True of Sonnet only; Haiku took about 3.3 min |
| 99 | 332–337 | Representation table | OVERSTATED | OCaml types-first errors: a variant in 14 of 16 |
| 100 | 339 | Nobody typed the errors unasked; Python not even then | VERIFIED | D §3; E4 |
| 101 | 341 | "In all 64 extensions … wrote to the representation it found" | OVERSTATED | E5 names one exception |
| 102 | 345 | `-w -a` in three; `any` nine times; Ledger quotation | VERIFIED | D §7; arXiv 2602.17955; Ledger :155 |
| 103 | 347 | "A third"; "The failures that did separate the languages" | OVERSTATED | Third exact; language counts not significant |
| 104 | 349 | Claude passage: "Every claim … carried a label" | OVERSTATED | D's §0 is largely unlabelled |
| 105 | 355 | "Lean's plan for 2027" | CORRECTED | Roadmap covers Sep 2026–Feb 2027 |
| 106 | 361 | Toolchain versions; dates | VERIFIED | A header; D/E timelines |

---

## Part 1: entries

### The opening and the book

**1. Listing, l. 16–28 — VERIFIED.** Byte-identical to lines 1–12 of `projects/streams/scoped.ml`.

**2. Chapter 8 sentence, l. 30 — VERIFIED.** `chapter8/README.md:629`, verbatim.

**3. "a flag, an exception or a test", subtitle and l. 34 — OVERSTATED.** The draft's own list (l. 56) says the third promise is kept "by running everything on one thread", which is neither a flag, an exception nor a test. Proposed, l. 34: "I count four promises in it that OCaml leaves to a flag, an exception, a test or a design decision". Subtitle: "…with a flag, an exception, a test or a single thread."

**4. Twenty years, l. 38 — VERIFIED.** Memoir: an OCaml file dated March 2003 and the first Caml-list post in July 2003.

**5. "OxCaml and Lean I have followed without writing", l. 38 — OVERSTATED.** The memoir says he follows Lean 4 and Bend "without writing them". It never mentions OxCaml. The prompts page supports only "I haven't run any of these myself". Proposed: "Lean I have followed without writing, and OxCaml I have not written either."

**6. "For some months agents have written all of my code", l. 38 — VERIFIED.** Memoir: "For a few months now, agents have written all of the code on my projects."

**7. l. 40 — VERIFIED.** Companion essay, :818.

**8. Course and book, l. 44 — VERIFIED.** The memoir has 2012 and 2013, "to as few students" (three or four). The repository's tag `v1.0` is dated 23 Jan 2026. The repository itself begins in January 2023, with a conversion setup in October 2023.

**9. Pages, l. 44 — CORRECTED.** `pdfinfo pdfs/new_book.pdf` gives **802 pages** for the PDF built on 28 Nov at 20:50. D §1.1's 678 comes from the 18:23 build. Proposed: "thirteen chapters and about eight hundred pages". Re-measure after PR 21 merges.

**10–11. The parts and the additions, l. 46–48 — VERIFIED.** The Part III question is verbatim. The intro's list says "a small type-inference program"; "a unifier" comes from D §1.2 (sections 4.1 and 4.3). "more than a hundred diagrams": the intro says so, and there are 104 `chN-*.svg` files. The intro says the diagrams are "drawn from the same values the programs compute", and five of them are carried over from the third edition. "each drawn from values that the chapter computes" is close enough.

**12. Counts and time, l. 50 — VERIFIED.** 1045 and 21 are in `docs/example-coverage.md`. The scratch `book-timing.log` gives 5.86 s for a cold run and 4.29 s forced. "about five seconds" stands; "about six" would be more exact for a cold run.

**13. l. 50 — VERIFIED.** `intro.md:70`, verbatim.

**14. The four promises, l. 54–57 — VERIFIED** as descriptions of the book (D §1.2). The phrase "while I am relying on it" is a style problem; see Part 2.

### The reader that must not escape

**15. OxCaml facts, l. 63 — VERIFIED.** The Jane Street post is dated 14 Jun 2025. oxcaml.org: "Jane Street's production compiler"; "all valid OCaml programs are also valid OxCaml programs."

**16–18. l. 67–83, annotation, message, two more escapes — VERIFIED.** The messages are verbatim from A's logs.

**19. "twelve ways round … The compiler refused each. The way that worked was a hand-written `external`", l. 83 — CORRECTED.** A has twelve further attempts: `ox_escape4` through `ox_escape12`, counting 5, 5b, 5c and 5d. The `%identity` external (`ox_escape10`) is one of the twelve. The compiler refused eleven, so "refused each" contradicts the next sentence. The domain attempt used `Domain.spawn`, so it was a second domain, not a thread. Proposed: "The agent tried twelve more ways round, among them an exception carrying the reader, a mutable field, a lazy value and a second domain. The compiler refused eleven. The twelfth was a hand-written `external` that declares the identity function to turn local values into global ones. It compiled without a warning, and it reached the flag."

**20–24. l. 85–115 — VERIFIED.** 19 characters: `oxcaml_scoped_min.ml`. The `lstream` code has the same tokens as `ox_fix8_local_stream.ml` (the type is split over three lines in the essay); that file compiled and printed `first, second`. Seven annotations: A's size table.

**25. "The standard library charges the same", l. 115 — OVERSTATED.** `List.init`, `List.iter` and `Seq.unfold` did refuse (fr1, fr7, fr2). But A notes that the installed `Fun.protect` takes `@ local once` closures, so parts of the standard library are annotated. Proposed: "Parts of the standard library have the same problem."

**26. "Jane Street's libraries carry the annotations. The rest of OCaml's do not.", l. 115 — UNVERIFIABLE.** D §2 4.4 says Jane Street publishes OxCaml versions of its libraries, and reports, single-party, that "many existing packages fail to compile". Nothing in D says that its libraries carry mode annotations, or that others carry none. Proposed: "Jane Street publishes OxCaml versions of its own libraries. Most of opam has none."

**27. Arena quotation, l. 117 — VERIFIED.** Crossref gives DOI 10.1145/3674642 as Lorenzen, White, Dolan, Eisenberg and Lindley, "Oxidizing OCaml with Modal Memory Management" (PACMPL, ICFP 2024). dl.acm.org returns 403 to fetchers. The sentence is verbatim in the author PDF (`homepages.inf.ed.ac.uk/slindley/papers/mode-inference.pdf`). The quotation stops before ", giving them a status between our local and global". That is acceptable, though an ellipsis would be more honest.

**28. l. 119 — VERIFIED.**

**29. Idiomatic Rust, l. 121–125 — VERIFIED.** The snippet is `essay-snippets/idiom.rs` without its two `use` lines. Recompiled here with them, it prints `Ok(["first", "second"])`. Neither `idiom.rs` nor `leak.rs` is in `curious-ocaml-postscript-experiments/`, although the footnote (l. 361) says the sources are there. Copy both into `A-scoped-reader/`, with their logs.

**30. "including the early return hidden in the `?`", l. 127 — CORRECTED.** In this snippet the only `?` is on `File::open(path)?`. It returns early only when the file was *not* opened, so there is nothing to close. The early exits with an open file are `take(n)` stopping before the end and `collect` stopping at the first read error. Proposed: "on every path, including the one where `take` stops before the end of the file and the one where a read fails."

**31. E0515 message, l. 127 — VERIFIED.** Recompiled from `leak.rs`: `error[E0515]: cannot return value referencing local variable `file``. It comes from a different program (`fn escaped<'a>() -> Lines<BufReader<&'a File>>`), which the sentence fairly describes as "a reference into the file".

**32–33. l. 129 — VERIFIED.** Memoir: "What it taught me was RAII…", "I have no equivalent in OCaml", "Its ownership is RAII checked by the compiler, and RAII is what I valued most in C++." The `mem::forget` sentence is verbatim, except that the docs use a typographic apostrophe.

**34. Lean, l. 131 — VERIFIED.** From A §4. The claim that the handle is "closed when the last one goes" rests on the docstring, the `lsof` timing and the `lean_dec` calls; A could not read the finalizer.

### The continuation that must be used once

**35–36. Quotations, l. 137–141 — VERIFIED.** In the first, the book ends with a colon before a code block; the essay has a period.

**37–40. l. 143–153 — VERIFIED.** `oneshot.ml` has 18 lines and `oneshot.mli` 8. The excerpt is the first three lines of `oneshot.mli`.

**41. Error block, l. 157–164 — CORRECTED.** The recorded output continues after `File "oneshot_double.ml", line 8, characters 29-30:` with `8 |             Oneshot.continue k ();` and a caret line. The draft ends the block at the location line without a mark. Either add the two lines or end the block with `…`.

**42. "None of the four languages has a linear rule to offer", l. 166 — UNVERIFIABLE.** D's statements are about affine rules in OxCaml and Rust (§0.2, [I]). D checks nothing about Lean, and Lean has no continuations to apply such a rule to. Proposed: "Neither OxCaml nor Rust has a linear rule to offer."

**43–44. l. 168–173 — VERIFIED.**

**45. "Chapter 10 lists three advantages of effects over monads", l. 175 — OVERSTATED.** `chapter10/README.md:57` says "Three things have changed." The quotation is verbatim. Proposed: "Chapter 10 lists three things that change when effects replace monads, and the second is…". The `mismatch` run raised `Effect.Unhandled Other` and was caught by the harness, so "stops at run time" holds only if it is uncaught; "raises `Effect.Unhandled` at run time" is exact.

**46. l. 177 — VERIFIED.** A: "This probe is not in the brief"; `closes = 0` in all three runs.

**47. Rust, l. 179 — OVERSTATED** in its last clause. E0382 "use of moved value" is verified. Cleanup on drop is verified (the captured value was a printing `Drop` struct, not a file). D §3 2.4 supports "colours callers". "Its callers must be marked in their turn … in full" goes further, since a synchronous caller can block on a future. Proposed: "and a caller that waits for it must usually be marked in its turn, which is the infection again."

### Two names for one cell

**48–54. l. 185–204 — VERIFIED.** The manual sentence reads "The OCaml memory model guarantees that even for programs with data races, memory safety is preserved", and the page says the model is "bounded both in space and time". The link is to the 5.3 manual and the essay uses 5.5; consider updating it. The soundness proof is Georges et al., "Data Race Freedom à la Mode" (POPL 2025), mechanized in Iris on Rocq. "Eighty million lines" is not in that paper. It is in Peters et al., *Mode Crossing*: "Jane Street's codebase of 80 million lines of code". The sentence links only the proof, so it is not wrong, but the number is unsourced where it stands.

**55. "OxCaml leaves a single domain as the book describes it", l. 206 — OVERSTATED.** D §0.3 and §2 7.1 call this "this dossier's inference from the documentation" and "my inference; flag it as such in the essay". The outline lists it as uncertain claim 5. Proposed: "OxCaml, as far as its documentation shows, leaves a single domain as the book describes it…"

**56. Speed, l. 208 — VERIFIED.** Gazagnaire: "drops p99.9 latency from 29 ns to 9 ns per packet on the dispatch hot path", measured on a laptop against OCaml 5.3.0. Tunbury: "1.44 ± 0.07 times faster". "I found no figures from Jane Street" was found by the research agent, not by the author; see the first-person list.

**57. "Each cell was established by running a program", l. 210 — OVERSTATED.** A calls its Lean reader-monad run "a different mechanism … I include it only to fill the table's last row". The Lean reference-count cell rests partly on a docstring. Proposed: "Each cell rests on a program that was run."

**58. "The file is closed on every exit | by `Fun.protect`", l. 215 — OVERSTATED.** A's summary table for OCaml and OxCaml reads "never if the consumer suspends and is abandoned", and the draft shows this itself at l. 177. Proposed cells: "by `Fun.protect`, unless the consumer is suspended and abandoned".

**59. Other cells — VERIFIED** against A's summary table.

### Is OxCaml simply better than Rust?

**60. l. 222 — VERIFIED.** Found verbatim on p. 2 of *Mode Crossing* (Peters, Jacobs, Kalinichenko, Stevenson, Smith, Dreyer, Eisenberg; MPI-SWS and Jane Street).

**61. "and so it is in the Linux kernel and in firmware", l. 224 — UNVERIFIABLE** for firmware. The kernel is in D §3 1.5, as a single-party trade-press report. Firmware is not in D. Cut "and in firmware" or source it. The four OCaml features: D §3 2.5–2.6, established.

**62. Bronze trial, l. 226 — VERIFIED.** arXiv 2110.01098 (Coblenz, Mazurek, Hicks): "required only about a third as much time (4 hours vs. 12 hours)". "That I know of" is the research agent's knowledge, not the author's.

**63. Benchmarks, l. 226 — CORRECTED.** The link (`fastest/rust.html`) is "Rust vs C clang". OCaml is not on it, and it says nothing about arenas. The Benchmarks Game has no Rust–OCaml page: `ocaml-rust.html` and `rust-ocaml.html` return 404. D §3 4.1 derived the comparison from two pages, `clang-ocaml.html` and `rust.html`. D's own table gives ratios from 1.3 (fannkuch-redux, 8.84 s against 6.94 s) to 8.0 (mandelbrot). D's heading says "usually by 2–8×", and its caveats are that the OCaml programs were built with OCaml 5.1.1 and many are single-threaded. Proposed: "On [the usual small benchmarks](clang-ocaml.html and rust.html, both linked), Rust is faster at every task, usually by two to eight times, partly because many of the OCaml programs use one core. It wins the one that is mostly allocation by using an arena…" The arena is verified: binary-trees Rust #5 uses `bumpalo`.

**64. l. 228 — VERIFIED.** crates.io had 390,199 crates and opam about 4,750 names (D's approximate hand count). Rust 1.0 dates from May 2015, under "stability without stagnation"; editions are the opt-in exception. The OxCaml sentence continues "(though it does remain backwards compatible with OCaml)", which is worth keeping since the essay leans on compatibility at l. 63.

**65. l. 230 — mostly VERIFIED, one clause UNVERIFIABLE.** oxcaml.org/get-oxcaml still gives `opam switch create 5.2.0+ox`, and the installed switch is 5.4.0+ox. The keywords `unique_` and `once_` are gone from the lexer (D §2 2.1). D does not say they came "from last year's tutorials". Proposed: "Two mode keywords of earlier releases, `unique_` and `once_`, are gone." In-place update is Alpha (`overwriting`). Nothing about modes has been proposed upstream. Labeled tuples and immutable arrays are in 5.4, polymorphic parameters in 5.5.

**66. Pyre and Flow, l. 232 — OVERSTATED** in the conclusion. Both Pyrefly quotations are verbatim (blog dated 18 Mar 2026), and so is the GIL reason. Flow's README says "Flow is written in Rust". The repository now redirects to `github.com/meta/flow`; update the link. The commit of 19 June 2026 is D's check and was not repeated here. But "say nothing against the language" does not hold for Pyre's second reason: the runtime lock before OCaml 5 is a property of OCaml's implementation. Proposed: "The reasons given are about platforms, the runtime before OCaml 5, and people. None is about the type system."

**67. OCANNL, l. 234 — VERIFIED.** Memoir: "compiles tensor code to C, CUDA and Metal".

**68. Quotation syntax, l. 236 — CORRECTED.** The post (Nicholas Yang, 6 Nov 2026) says that `<[if Random.bool () then 42 else 5]>` "represents an unevaluated expression of type `int`, so the quotation itself has type `<[int]> expr`". `<[2 + 3]>` appears in its splicing example. Proposed: "`<[ 2 + 3 ]>` is a value of type `<[int]> expr`, an unevaluated expression of type `int`." The kernels DSL (SPMD/SIMD) and compiling at run time are verified.

### Part II

**70–72. l. 246–250 — VERIFIED.** Elisions in the quotation are marked.

**73. Checker runs, l. 254 — CORRECTED.** `check.log`: the general-key file first passed on the 10th run (19:55:41), and six of those ten failed. The base task's 12 runs include two later re-runs. Run times were 0.39–0.50 s, and the passing run took 0.50 s. Proposed: "Lean's checker was run ten times before all of it passed. Six of those runs failed. Each took about half a second."

**74. NaN, l. 262 — OVERSTATED** as a finding. `chapter4/README.md:1570` already says that polymorphic comparison does not behave as expected on some types "(the float `nan` is not equal to itself)" and that "we … test our maps with integer keys". The OCaml run and the Lean answer are verified (B §8). Proposed, at the end of the paragraph: "The book warns that `nan` is not equal to itself and keeps its tests to integer keys. In Lean the warning becomes a choice of equality that has to be written down."

**75. l. 264 — VERIFIED.** B §1 change 1: "I did not expect this before starting; it fell out of the proof."

**76. Termination, l. 266 — OVERSTATED.** "fail to show termination" is verbatim. But B §7 got the same loop accepted with `partial def` (opaque) and with `partial_fixpoint` (partial correctness only), neither with a reason why it ends. Proposed: "Lean accepts a recursive function as a total one, about which things can be proved, only with a reason why it ends."

**77. l. 268 — VERIFIED.** From D §0.10, §0.12 and §4; the January 2026 deck says "2026 will be the last year with significant changes".

**78. l. 274 — VERIFIED.** VERINA's best model reached 4.9 percent proof success (D §5). arXiv 2610.38174 is "Scaling Lean Theorem Proving for Real-World Code Verification" (Ganguly et al., AWS and CWRU, 28 Oct 2026): "Using an off-the-shelf frontier model … all 189 VERINA tasks by proof or refutation".

**79. SymCrypt, l. 274 — OVERSTATED** slightly. arXiv 2609.15648 (Ho et al., 14 Sep 2026) is verified in its HTML: "a total of 125 KLOC of proofs, excluding theorem statements"; Rust 16,680 lines in Figure 4; "it initially took us about six months to verify the NTT layer of ML-KEM"; and the week sentence verbatim. But Figure 4 marks several components "experimental", meaning "the Rust source is not distributed" with SymCrypt. Proposed: "Microsoft's cryptographers now carry proofs of 16,700 lines of Rust for SymCrypt…"

**80. "under seven minutes passed between its first check and its last", l. 276 — CORRECTED.** B: 6 min 52 s runs from the start of the *second* phase (20:12:21) to its last run (20:19:13). The proof's first check was in phase 1, at 20:00:35. Proposed: "and the second attempt, from start to last check, took under seven minutes."

**81. l. 278 — OVERSTATED, quote UNVERIFIABLE.** B: "after about 75 seconds of checker time" (five runs, 20:00:35–20:01:47). Writing and testing the invariant came before. Proposed: "The agent's first attempt stopped after about 75 seconds of checking." The report about the time box is supported by D §6.3 ("wrote that it had stopped at its time box"). The quoted sentence "My phase-1 judgment that the rest was hard was wrong." appears only in D, attributed to the agent's report. B's RESULTS.md, rewritten after phase 2, says "Phase 2 showed that judgment was wrong." Archive the report, or quote B's sentence. D also says that "this session asked for a real attempt", so "I sent it back" is Claude's act; see the list below.

**82. l. 280 — VERIFIED.** Companion essay :810; *Before the Search Settles* :265. arXiv 2605.23772 (Sosso, Arora, Spitters; CLEVER): "arguably erroneous reference specifications in 80 of 161 entries, each accepted by the benchmark's authors". The SymCrypt sentence is verbatim in the HTML ("so careful human review of theorem statements remains essential"). arXiv 2510.20270 (ImpossibleBench; Zhong, Raghunathan, Carlini, Oct 2025): GPT-5 cheats 54.0 percent of the time on Conflicting-SWEbench. ImpossibleBench is from 2025, so "This year those sentences acquired numbers" fits the audit only.

**83–85. l. 282–286 — VERIFIED.** The C log says the lecture bug was suspected on reading and that the counterexample came from executed assertions, which fits "found by a test that printed a counterexample". The zlib audit (13 Apr 2026): "105,823,818 fuzzing executions"; the inputs were mutations of 359 seeds and 48 exploit files; one bug was in `lean_alloc_sarray`, the other a DoS in the unverified archive parser.

**86. Jane Street, l. 288 — OVERSTATED.** Minsky, 7 Jun 2026: "we're now building a team to focus on formal methods" and "we're excited to look for ways of integrating OxCaml with some of these tools". Proposed: "and hopes to connect such tools to OxCaml."

**87. Memoir, l. 292 — CORRECTED.** The memoir says "I am curious about guarantees beyond that level", where the level is "strictness, and a compiler that checks every case is covered". Proposed: "In the memoir I called myself curious about guarantees beyond what a strict compiler checks, and not yet convinced."

**88–90. l. 296–306 — VERIFIED,** except one row. Row 3, "A failed assertion or law test 17": C has 10 assertions, 4 `.expected` diffs, 2 other uncaught exceptions and 1 test that exited nonzero. Proposed: "A failed assertion, law test or other run-time error". Row 5, 8, is book structure 5, LaTeX 2 and a timeout 1; "Book structure, PDF build and a timeout" is exact. Row 2's "16" is type mismatch 11 plus other type-checker errors 5. Median repair: two edits and 20 s, over the 72 runs that reached green on the same targets.

**91. l. 310 — OVERSTATED** in one sentence. "Off by one for two editions" is in D §1.3 ("in both earlier editions"). The 300,000 documents and the red-black sequence are in C §6. "The probes ran in a third of a second": 0.3 s is the median latency of C's `ocaml_direct` class (59 runs). The 300,000-document run is not timed separately. Proposed: "A typical probe answered in a third of a second." "When an agent doubted it" is the draft's reading; C does not say what prompted the probe.

**92. l. 314 — OVERSTATED** in the absence claim. The Cambridge draft (Jaffer, Ludlam, Gibb, Madhavapeddy): The Stack v2 "consists of no more than 0.003% OCaml code by size", even after MultiPL-T. arXiv 2601.02060, Table 1, GPT-5 (reasoning off): OCaml 52.16, Java 61.14; "80% of the generated code" in OCaml is imperative. "Nobody has measured the quality of a corpus": D says none was found. Proposed: "Nobody, as far as we found, has measured…"

**94. l. 316 — CORRECTED.** Memoir: "The second is to think in ontologies, and I learned it from objects. A class hierarchy is a claim about what kinds of things there are…" Proposed: "Class hierarchies were where I learned the second, and a type is a sharper form of the same claim." Whether the author wants the second clause is his call.

**95. 94 percent, l. 320 — OVERSTATED.** arXiv 2504.09246 (Mündler et al.) says "In our evaluation of LLMs (§5), on average 94% of compilation errors result from failing type checks", in TypeScript. Proposed: "94 percent of the compile errors in the TypeScript of the models it tested were type errors, on average".

**96. l. 322 — CORRECTED.** The constrained-decoding claim is verified in the same paper ("reduces compilation errors by more than half and increases functional correctness"), but this sentence has no link; add it. *What Should a Program Inherit?* (by the author and Codex) discusses TyFlow in its February 2026 revision of arXiv 2510.10216. That is not "older" than the April 2025 paper, and its result is not "the same": "compilation errors fall to zero while the proportion of tasks solved … rises from 32.76% to 46.55%". Proposed: "*What Should a Program Inherit?* reports a stronger case, TyFlow, in which compile errors fell to zero and the share of tasks solved rose from 33 to 47 percent."

**97. Experiment D design, l. 326 — CORRECTED.** In OCaml, each arm had 16 writers (8 Sonnet, 8 Haiku); in TypeScript and Python, 8 Sonnet writers per arm. Phase 2 extended only the 16 Sonnet-written OCaml programs, each by two fresh agents (one Sonnet, one Haiku). D §8: "Phase 2 is not blind to arm. The extended programs differ visibly by arm", though the names were neutral. The Haiku arm and the extension phase were added in Amendment 1, after the pilot. Proposed: "Eight agents of each model were told to work types first… Eight were told nothing… Afterwards each program from the stronger model was handed to two fresh agents, under a name that did not reveal its origin… We wrote down what we expected before each stage ran."

**98. l. 328 — CORRECTED.** Sonnet writers took about 56 s and wrote 240–390 code lines. Haiku writers took 145–234 s and wrote 430–610 lines. Proposed: "both groups wrote a correct interpreter of three to six hundred lines, in one to four minutes, at the same cost". "Nearly every program passed all eighty tests": 29 of 32 (Sonnet T05 and T06 at 79; Haiku T04 at 0 for packaging).

**99. Table, l. 332–337 — OVERSTATED** in one cell. OCaml, types first, errors: a variant in 14 of 16; Haiku T02 and T08 used strings in `result`. Proposed: "a variant type (14 of 16)". The other cells are verified (E3, E4, E6).

**101. l. 341 — OVERSTATED.** D and E each have 32 extensions, so 64 is right. But E5 itself names an exception: "TypeScript N P11's numeric tag field is the one case that is neither". Proposed: "In 63 of the 64 extensions…"

**102. l. 345 — VERIFIED.** arXiv 2602.17955 (Lee, Ul Hassan, Hindle): "AI agents are 9x more prone to use the 'any' keyword". The Ledger is by the author and GPT-5.5 Pro, so "I wrote" is fair.

**103. l. 347 — OVERSTATED.** "A third": 11 of 32, the test `str-19`. But the per-language shortfall counts (OCaml 2, Python 7, TypeScript 6 of 16) are not significant (Fisher p = 0.11 and 0.22). Proposed: "The one failure that followed the language had nothing to do with variants."

**104. Claude's passage, l. 349 — OVERSTATED.** D's sections 2–5 carry firmness labels, and 0, 1, 6–8 use [P]/[S]/[I]/[U]. Most paragraphs of §0, for example §0.4, carry no label. Proposed: "Claims in our research notes carried labels." The [S] rows of D §1.3 and the correction note are as described. "That label is one reason the list was checked against the logs" cannot be checked from the files.

**105. Lean roadmap, l. 355 — CORRECTED.** The page is "The Lean FRO Year 4 – Part 1 Roadmap", covering September 2026 to February 2027. It lists "stack-allocated objects, recursive join points, uniqueness annotations" and says the design comes in this period, "and start the implementation at the beginning of 2027". Proposed: "Lean's roadmap to February 2027 lists…" The Hex sentence is verbatim.

**106. Footnote, l. 361 — VERIFIED** for versions and dates. Both repository links return 404 until the experiments directory and the dossier are pushed.

### Web links in one place

- Wrong target: `benchmarksgame…/fastest/rust.html` (Rust vs C clang); see 63.
- Redirects: `github.com/facebook/flow` goes to `github.com/meta/flow`.
- Blocked to fetchers but correct: `doi.org/10.1145/3674642` (ACM 403; title confirmed by Crossref, quotation found in the author PDF).
- 404 until pushed: the two `github.com/lukstafi/lukstafi.github.io/…` links.
- All other links resolve and support their sentences, with the wording caveats in 66, 68, 79, 82, 86, 92, 95 and 105.
- Internal links: all five target `.md` files exist under `notes/`.

---

## First-person statements the author has not made

Supported by the author's words, for contrast: twenty years of OCaml; bouncing off Rust; agents writing all his code; the 2012–13 course; RAII and the memoir; MetaOCaml and Leroy in 2003; wanting metaprogramming that knows the types; OCANNL's generated code; agents good at OCaml early; the reservation about code verified from the start, and the order that makes sense to him (Q1); "quality integrated over size" (Q5); asking for the rerun in two more languages.

Not made by the author. Each must be adopted or cut:

1. l. 34 "I count four promises in it": the frame is Claude's (the outline marks it Reading; the author "did not object").
2. l. 38 "OxCaml … I have followed without writing": the memoir names only Lean and Bend.
3. l. 38 "My part was to ask, to read, and to object": nothing records him objecting.
4. l. 145 "I expected OxCaml to have moved the first into the compiler": this was the dossier's preliminary position (D §0.2), not the author's.
5. l. 177 "one thing I had not asked about": the brief was Claude's; the author said only to run the experiments.
6. l. 208 "I found no figures"; l. 226 "once that I know of": the research agent's knowledge.
7. l. 232 "a fact I would rather not report": an invented feeling.
8. l. 234 "neither Rust's ownership nor OxCaml's modes would buy me much": the memoir calls the collector argument "my excuse", which is weaker.
9. l. 236 "That is the feature of OxCaml that is nearest to my own work": the outline marks this Reading.
10. l. 238 The verdict "So, plainly…": the author asked the question, and the answer is Claude's.
11. l. 252, 276, 282, 296 "I asked for the proof…", "I asked for the corrected deletion to be proved", "I asked what Lean says…", "I asked for a count…": Claude proposed these experiments and the author approved them ("Run all three", which is in the outline but not on the prompts page). "At my request" is the most that can be said.
12. l. 278 "Its log said otherwise, I sent it back": D says "this session asked for a real attempt". That was Claude.
13. l. 290 "faster than I expected": no expectation is recorded.
14. l. 292 "before I know what it ought to do", "A statement written at that moment is where the measured errors are", "That `add` needs no invariant was an insight of this kind": elaborations beyond Q1. The outline says the author should confirm the last one.
15. l. 308 "I had expected the type checker to head that table."
16. l. 310 "I had also believed that the standing tests found the edition's defects": this was the earlier session's account (D §1.3), the belief Claude's own passage at l. 349 describes. It is a misattribution.
17. l. 314 "a disadvantage that I do not want to wave away"; "better than its share of the corpus would predict, which is what one would expect if quality counts": the memoir says only "good at OCaml early … more than they themselves believed". The corpus inference is the outline's Reading.
18. l. 316 "Types were where I learned the second": contradicts the memoir ("from objects").
19. l. 347 "The other caution is against my own side": an invented allegiance.
20. l. 351 "I … cannot read all of it", and the "what I need" position.
21. l. 357 "That last sentence describes my own position already, with tests where it says proofs": in tension with Q1, because Hex writes the specifications first, which is the order he distrusts.
22. l. 359 "I would not move the book. Its readers are there to learn…": unsupported. It is also a statement about what he will do with the book, which Q6 asked to skip.

---

## Part 2: style, the twenty most important items

1. **l. 32** "Languages differ in which promises can be moved how far along that line, and in what the move costs." The five times were listed but never called a line, so "that line" has no referent. Rewrite: "The five run from latest to earliest. Languages differ in how far along that order a promise can be moved, and in what the move costs."
2. **l. 38** "That division of labour is half of the subject." This is an unanchored claim about the essay. Cut it; the last section shows it.
3. **l. 56** "nobody changes a mutable cell while I am relying on it." The author's "I" turns into the program's point of view. Rewrite: "no code changes a mutable cell that other code is relying on."
4. **l. 80, 117** "region" is used, first in the compiler's message, before it is explained. Add after l. 67: "A region is roughly the extent of a call. A local value may not outlive the region it was given to."
5. **l. 95–113** `exclave_`, `[@nontail]` and `@@ global` are never explained, so "seven annotations" is a count of unknowns. Add one sentence: "`exclave_` hands a local value back to the caller's region, `@@ global` says a field never holds local values, and `[@nontail]` keeps a call from being a tail call so that the region outlives it."
6. **l. 115** "The standard library charges the same." It is a metaphor with no clear "same", and it is partly false (item 25). Rewrite: "Parts of the standard library have the same problem."
7. **l. 127–129** "This is the idiom I valued most in C++, where it is called RAII". The "This" points back across a sentence about Chapter 8, and the idiom is never stated. Rewrite: "Releasing a resource when the value that holds it goes out of scope is the idiom I valued most in C++, where it is called RAII."
8. **l. 143** "'Exactly once' is two rules. 'At most once' is … affine. 'Exactly once' is called linear." The second rule is never named, so "the first" (l. 145) and "the other rule" (l. 179) dangle. Rewrite: "'Exactly once' is two rules: at most once, and at least once. A type system that enforces the first is called affine, and one that enforces both is called linear."
9. **l. 177** "and it took a postscript to put the two together." This reads as self-congratulation. Cut it.
10. **l. 202** "kept in a capsule and reached through a lock". The term is introduced bare. Rewrite: "is wrapped in a capsule, a value whose contents can be reached only while its lock is held."
11. **l. 232** "The reasons given are about platforms and people and say nothing against the language. But they were enough." The first sentence is wrong for Pyre's runtime reason (item 66). The second reads Meta's motives, which no source states. Rewrite: "The reasons given are about platforms, the runtime before OCaml 5, and people. None is about the type system." Cut "But they were enough."
12. **l. 242** Part II alone: it opens "The fourth promise is of another kind. The first three were about how a value is used." A reader of Part II as a separate post does not know the book, the meaning of "promise", or the five times. The outline asked for two sentences. Add: "*Curious OCaml* is a textbook of functional programming whose programs run each time it is built. Where OCaml's types cannot keep a promise the code makes, the book keeps it at run time or by a test, and the first part of this postscript followed three such promises about ownership."
13. **Part II's dependence on Part I.** "As the essay on dependent types explains" (l. 250) and "The essay on dependent types put it as" (l. 280) have no link in Part II. "The memoir" (l. 292, 314, 316) is unlinked. "OxCaml's uniqueness mode" (l. 268) is never defined anywhere. "Chapter 9 and not … Chapter 10" (l. 268) assumes the reader knows that Chapter 10 is effect handlers. "At a price that falls on every library" (l. 351) and "which is OxCaml's ground" (l. 355) rely on Part I. Link on first mention in Part II; gloss uniqueness ("a mode saying that no other reference to the value exists"); write "in the monadic style of Chapter 9 and not with the effect handlers of Chapter 10".
14. **l. 268 and 290.** "nearer to OCaml than its reputation suggests, and in places further" is ambiguous: further from OCaml, or ahead of it? And l. 290, "behind OCaml and Rust in everything but the proofs", contradicts l. 268, which credits Lean with in-place update and type-aware metaprogramming. Rewrite l. 268's end as "and in places ahead of it", and l. 290 as "behind OCaml and Rust in its libraries, its stability and its interface to C".
15. **l. 292** "A statement written at that moment is where the measured errors are." The measured errors (80 of 161) are in benchmark statements written by people. Nothing measured when they were written. Rewrite: "The errors measured this year are in statements, and a statement written before the program has run has nothing to be checked against."
16. **l. 312** "So the first thing these agents had from OCaml was a loop fast enough to make doubt cheap." Nothing here shows the speed is OCaml's: Python's start-up in E was 0.024 s. A reader will take it as a claim for the language. Rewrite: "…had from the book's setup…"
17. **l. 339** "The habit exists, and it reaches as far as the idiom of the language reaches." It is a general conclusion from eight runs per cell. It also uses "habit" in a sense that l. 324 defined differently (carried where no checker runs). Rewrite: "In these runs the precise type appeared unasked where the language made it the idiom, and nowhere else."
18. **l. 345** "A check helps an agent in proportion to how hard it is to switch off." It is stated as a law on the evidence of three build scripts; the outline marked it Reading. And "`any`" is unexplained for an OCaml reader. Rewrite: "A check helps an agent only while it stays on, and these agents switched checks off when that was easy… the same move as writing `any`, the TypeScript type that turns checking off."
19. **l. 349** Claude's passage promises "what the types did in the work behind this essay" and then describes labels on claims. These are types only by analogy, and "Every claim … carried a label" overclaims (item 104). Rewrite the opening: "I can say what something like a type did in the work behind this essay…", and use "Claims in our research notes carried labels."
20. **l. 357–359** "That last sentence describes my own position already, with tests where it says proofs." Hex writes the specifications first, the order the author says at l. 292 he distrusts, so a careful reader sees the essay contradict itself. "I would not move the book" states his plans, which he asked to skip. Cut both, and end on the comment and where it could be written.

---

## Part 3: what the outline or the author asked for and the draft does not deliver

- The opening of Part II that restates the book and "promise" in two sentences ("Form").
- The table of the edition's defects and what found each (C §6 / D §6.3 version; "Form", §2). The draft has only prose.
- §8: the statement of what was *not* proved (that the red-black deletion keeps exactly the other keys was proved only for the plain search tree); and "the edition's defects, read again": which a proof would catch, and which have no statement.
- §7–§8: the `#print axioms` / `sorryAx` caution with the companion essay's :814; the link to *Variations on a Theme*.
- The author's Q1 answer that the Lean article was written with GPT Astra. The outline said the essay should say so where it links it; it does not.
- §9: the memoir sentence the essay was meant to be a sequel to ("agents and people benefit from the same things: strictness, and a compiler that checks every case is covered"); the reports from practice (Jane Street, the Cambridge types-first workflow), labelled; the point that checker latency matters little for one agent on Lean; and "nothing quantitative about agents and OxCaml exists".
- The commission's "pros and cons of each relative to the others": there is no collected comparison beyond ownership, and §9's "what makes OCaml and OxCaml good for the pair, collected" has shrunk to one paragraph (l. 351).
- "Before drafting": the page count was not re-measured (item 9).
