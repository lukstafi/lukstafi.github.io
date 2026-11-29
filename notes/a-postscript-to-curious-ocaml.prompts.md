# Prompts for A Postscript to Curious OCaml

*The human-side prompts that developed and steered the draft, in conversation order. Assistant responses, button replies, and interface metadata are omitted, except where a line in italics says what a short answer was answering.*

## The seed, 28 November

What do you think of the book? I'm thinking we could write an essay for our blog ~/lukstafi.github.io/notes/ to celebrate the release of this new edition.

*Claude proposed an essay about how the third edition passed every test while losing three fifths of the book.*

Different angle

For the blog essay, I'd like it to partially be a postscript to the book, introducing OxCaml and discussing what makes OCaml and OxCaml good programming languages for humans and AIs. Also compare them to Lean as a programming language and to Rust. What are the pros and cons of each relative to the others? Is OxCaml just plain better than Rust? Is Lean just plain better by allowing better feedback for AIs via on-the-go formalization?

*Asked whether the essay should be prepared in its own session in the blog repository:*

New session

## During the research

Also, look at existing essays for opportunities to link back.

## Answers to the outline's questions

*The outline ended with eight questions: his own experience with these languages and where his doubt about proofs stood; how personal the essay should be; how much of the making of the edition belongs in it; one essay or two; whether the size of a language's training corpus counts, given his earlier rule that what social whim conditions is out; whether the essay should say what he will do next; the frame and the title; and which experiments to run.*

Q1: my reservation is around building code that's verified from the start, but exploring running code and updating it with specifications that are insights into the problem, makes sense. I haven't run any of these myself since; but we wrote an article about Lean for the blog with GPT Astra. Q2: personal is ok. Q3: I would not really make it about the 3rd -> 4th edition update story, more about the book as a whole. But section 2 already reads this way, so ok. Q4: one essay in two parts that could land as separate posts on Substack if I decide they're long and good standalone value. Q5: training corpus quality integrated over size. Q6: I would skip this. Also skip Bend, for brevity. Q7: leaning toward title (1).

## After the experiments

For "What the essay shows", can we extend (5) to be less impartial toward the agents? Does the way types structure thinking apply to agents?

*Asked whether to run a small experiment comparing agents told to write types first with agents given no method:*

Run it

You don't mention @notes/dependent-types-from-rocq-to-lean.md , it's worth linking to.

Could we re-run a branch of the experiment in a language without neat variant types / pattern matching? E.g. Python or even TypeScript.

*Asked whether to draft the first part or both:*

Draft both parts
