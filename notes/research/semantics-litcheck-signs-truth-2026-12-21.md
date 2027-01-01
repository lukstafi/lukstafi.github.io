# Signs and truth: a reading pass for the essay on intentionality and semantics

Date: 21 December 2026. This pass covers the second and third layers of the shape proposed in `future-post-ideas.md` (signs; truth) and the programming-language anchor. Two sibling passes cover content determination for internal states and the interpretation problem. Nothing here repeats them.

Evidence labels. **[P]** read in the primary text, with section or page. **[A]** abstract, publisher page, catalogue record or search snippet only. **[S]** from a named secondary source. **[I]** my own inference. Where I state something from memory that I could not check in this pass, the label says "recalled".

How it was read. Each quoted text was downloaded with curl and read as a file (PDF through `pdftotext`, HTML stripped to text). Quotations are verbatim from those files. Three scans are OCR (Putnam 1975, Lewis 1975, Plotkin 1977); I normalised obvious OCR damage in punctuation and wrote "L" for Lewis's script letter, and I avoided quoting where the scan was garbled. The files are in `/private/tmp/claude-501/s/063870190136/scratchpad/sem-signs/` and will not survive a reboot. Stanford Encyclopedia entries are cited as SEP with their revision dates. Section 10 is my reading and is **not confirmed by the author**. No position is recommended.

## 1. Summary

The site already commits to more than the idea file suggests. It calls a content's role among other contents "meaning as psychologists measure it", which "leaves open what a content is about". It treats phenomenal concepts as kind terms by deference ("We defer to what was there over what recognition delivered"). It says that languages "carry content no individual speaker holds". On truth, mathematical facts "obtain absolutely", moral truths "are discovered, not constructed", and a system reaches normative structure "through the same cognitive processes that give it access to mathematical and logical structure". That last sentence is the site's only published answer to the Benacerraf–Field challenge, and it passes the question to mathematics.

On signs, the 2020–2026 debate sorts by theory of meaning. Communicative intent gives a no (Bender and Koller). Conceptual role gives a yes with reference optional (Piantadosi and Hill). Historical externalism gives a qualified yes (Mandelkern and Linzen; Koch; Cappelen and Dever), contested by Ostertag and by Lederman and Mahowald. Teleosemantics gives a yes through selection in training (Mollo and Millière). Brandomian readings split. Almost every positive account rests on history. Present-tense materials exist in Putnam, Burge, Lewis and Brandom, and each demands attitudes of the speaker.

On truth, "objectivity without objects" is Putnam's title (Lecture 3 of *Ethics without Ontology*). Kreisel's dictum is Dummett's paraphrase. Tait is not as close as the brief supposed: for him "provability is the criterion for truth". Each option for objectivity without Platonism collides with a published sentence: the modal option with "To make modality primitive is to put the description where the thing described should be"; the proof-theoretic option with the rejection of construction; the relaxed option with "discovered, not constructed"; Wolfram's account of truth with the non-naturalism outright.

On correctness, the normativity-of-meaning debate has "little consensus". Its sides line up with the two labels. If semantic correctness is only having correctness conditions, the account of what occurs is self-sufficient (non-naturalist). If it is genuinely normative, it is not (anti-naturalist).

On the programming anchor, operational and denotational semantics are both descriptions. By the site's own sentence a description of generation is "a record". The analogy has one precise thing to offer: adequacy ties a denotation to a fact that no finite run shows.

Not read at first hand: Burge, Kripke, Dummett, Benacerraf, Field, Putnam 1967 and 2004, Hellman, Parfit, Scanlon, Dworkin, Enoch, Street, McDowell, Clarke-Doane, Tait 1986, the semantics textbooks.

## 2. What the site has already published

File names are in `notes/`. Quotations are exact.

### On meaning, reference and signs

1. **Role is not aboutness.** `is-the-chess-engine-minded.md`: "Call what a content does among a system's other contents its meaning: what it brings up, what it is taken for, what it combines with. That is meaning as psychologists measure it, and it leaves open what a content is about." This publishes a conceptual-role sense of "meaning" and explicitly separates it from reference. [P]

2. **A mark of aboutness, not an account.** Same file: "One mark of that can be stated now: the system itself can overrule the state." And: "Whether it is about the game for the engine is a question about what makes a state about anything for the system that has it, and these essays have not yet given an account of that." [P]

3. **Deference to the kind, for phenomenal concepts.** `what-mary-could-not-build.md`: "We defer to what was there over what recognition delivered, and that is how one treats a term for a kind." Also: "Water is not whatever looks and tastes like water." The essay endorses the Putnam–Kripke treatment for "feeling pain" and "seeing red" "with one qualification". The deference published here is to the nature of the sample, not to experts. [P]

4. **Whether a model means its words is left open.** `fix-the-language-of-mechanics.md`: "But to avow something is to mean it. When the blind physicalist writes 'physicalism is true', she says what she believes. When a chatbot writes the same words, does it mean anything by them? The account of experience does not answer that." The first sentence ties meaning to avowal, which leans toward a speaker's attitude. [P; the lean is I]

5. **Whether correction settles content is posed as a question.** Same file: "Can a system's corrections settle what its states are about, or do they take it for granted?" And of Michał's two-sentence account: "Is that all there is to a state's meaning, or must the system also be able to find the state wrong?" [P]

6. **Three senses of "what a thing is for".** Same file: a role "reduces as the cart's detecting does"; a standard "steers the system"; "The third is whether what was done is right: whether the proof is valid, whether the composer was right to repeat the phrase." Then: "Thomas observed that a structural account of the standards by which someone judges does not show that the judgment is correct. I agree, and have said so before." So the site already separates holding a standard from being correct. [P]

7. **Content beyond the individual.** `restless-form-of-meaning.md`: "Languages carry content no individual speaker holds; traditions carry normative content that exceeds any single carrier". And: "long-running practices shape what counts as success or failure within them in ways no participant fully authors." This is a published social externalism about linguistic content, made in passing. [P; the classification is I]

8. **Vehicles do the work.** `concept_theories.md` reports Quilty-Dunn: "content is epiphenomenal", and says this "aligns with the vehicle-content distinction I emphasized". [P]

9. **Grounding matters architecturally.** Same file: "If this is right, then grounding matters even for abstract concepts, but not in the way empiricist grounding stories suggest. It matters architecturally rather than semantically." For models: "the concern isn't that LLMs can't think about democracy — they manifestly can, in some sense — but that without perceptual calibration, the truth-preserving character of their abstract reasoning may be more fragile than it appears." This concedes model thought "in some sense" and locates the worry in reliability, not in meaning. [P]

10. **Correctness conditions are given, and their source is the open question.** `the-given-and-the-found.md`: "The first is the **correctness condition**: what makes an answer right." "The condition is a fact about the *task*, prior to any network." `a-parser-without-a-grammar.md` names as a debt "where the *correctness condition* comes from". "Correctness" in these essays is the non-prescriptive sense: a condition that sorts answers. [P; the classification is I]

11. **Semantics-preserving maps.** `what-must-be-true.md`: "A reduction has to preserve the exact meaning of the constraints and the admissible answers." And: "An implementation correspondence can explain how the abductive operation is performed. It does not erase the operation." `presumed-normal.md`: "So derivability at a stage is not yet the consequence relation." "Final derivability is sound and complete for the semantics of the previous section." The second essay already contains a dynamic proof notion, a model-theoretic semantics, and a theorem relating them. [P]

`algebraic-mind-meets-neural-world.md` takes no position on meaning or truth that I could find. [P, by search]

### On mathematical truth

12. **Mathematical facts do not happen.** `causation-computation-indexicality.md` §5: "Mathematical facts are structure without indexicality. '2+3=5' does not happen anywhere, to anything. It obtains absolutely, without reference to any particular location in any generated world." [P]

13. **Patterns are real as mathematics.** Same file §3: "This modal depth belongs to the pattern as a mathematical structure, independent of any particular physical realisation." Of the dust man: "The pattern is real as mathematics. It is not realised in the dust." [P]

14. **Computability as the organiser of mathematics.** Same file §6: "The deep correspondences in mathematics — the ones that feel like discoveries — may be the internal joints of computability showing through." §5: "Both proceed by constructing things and building theories of those constructions." [P]

15. **Mathematics outruns what can be generated.** `what-a-description-answers-to.md`: "Mathematics studies structures whether or not anything answers to them, and some may be structures that nothing could answer to. To describe a structure is not to show that it can be generated." [P]

16. **No primitive modality, no brute necessity.** Same file: "To make modality primitive is to put the description where the thing described should be." The list of things ruled out includes "Modal structure with nothing non-modal for it to answer to" and "Brute necessities: modal facts at a level that cannot be constructed from the level below." As published, neither sentence is scoped to what occurs. [P; the remark on scope is I]

17. **Not reducible.** `fix-the-language-of-mechanics.md`: "The truths of mathematics are not about occurrences, and they do not reduce to anything that occurs." "That seven is prime is as structural as a truth can be, and it is not reducible in this sense." And: "I do not think that truths of that other kind, in mathematics or in ethics, reduce to anything that occurs. What makes them hold is for another essay." [P]

18. **Settled facts, and a truth the axioms leave open.** `before-the-search-settles.md` is subtitled "Probabilities for mathematical facts that are already decided". It says "the value of a chess position is determined by the rules, so AlphaZero learned mathematics about chess with no evidence beyond its own play. Its check was internal and independent of its beliefs." It also treats the case where "every instance $S[0], S[1], \dots$ is provable but $\forall x.\,S[x]$ is not", and speaks of "a universal statement that the axioms leave open". The essay reasons as if such a statement has a truth value that the given axioms do not fix. [P; the last sentence is I]

19. **Anti-Platonism, in an earlier form.** `presence-and-actuality.md`: "Arbitrary abstractions do not acquire autonomous reality just because we can specify them or map them onto something else. The difference is between postulating an organization and establishing its constructive possibility. Once the latter is established, no further act or privileged substance is needed to bestow existence on it." `the-possible-the-real-and-the-actual.md` rejects the view that "abstracta … have ontological standing independent of their grounding". The Platonism rejected in these essays is about existence of experiences, minds and worlds, not about mathematical truth. [P; the last sentence is I]

### On normative truth

20. **Non-natural and not generated.** `causation-computation-indexicality.md` §7: "Following Parfit and Putnam, we hold that normative facts are real, irreducible, and neither physical nor natural." "They obtain like mathematical facts — they are not generated by the causal–computational primitive, they do not happen." "Our proposal: normative facts are the mathematics of indexicality." [P]

21. **Epistemology as the bridge.** Same section: "Epistemology is the bridge case that demonstrates normative realism, because even thoroughgoing naturalists accept that there is a real difference between good and bad epistemic practice that is not merely conventional." [P]

22. **Discovered, tracked, and "not beyond Nature".** `existential-optimism-alignment.md`: "Normative facts do not require a conduit from beyond Nature, because they are not beyond Nature. They are the mathematical structure of indexicality, which is constitutively grounded in computation, which is causation." "A being that genuinely models itself as an indexical unity among other indexical unities has access to normative structure not through mystical intuition but through the same cognitive processes that give it access to mathematical and logical structure." "moral truths are discovered rather than constructed". On moral progress: "it is a trajectory of improved tracking. The normative structure was always there." The author has said the "grounded" sentence is to be read weakly. [P; the last sentence is from the memory note]

23. **Against construction by agreement.** `consciousness-moral-worth.md`: "Moral truths are discovered, not constructed." "They are real and objective, not outputs of a hypothetical agreement process." [P]

24. **Free uptake.** `restless-form-of-meaning.md` lands on "optimality without essence, participatory excellence without naturalistic grounding", and holds that "even an objective normative order requires free uptake". [P]

## 3. Meaning as use, with correction and deference

**Read.** Putnam 1975 in the Minnesota scan, the sections on the division of labour and on indexicality. Lewis 1975, the thesis, antithesis and synthesis and the definition of convention. Brandom, *Making It Explicit*, from the copies on his own course pages: chapter 1 on regularism and sanctions, chapter 7 on anaphora and names, chapter 8 section VI on objectivity. SEP on reference, on externalism, and on Sellars. Not read: Wittgenstein, Sellars, Burge and Kripke in the original; *Articulating Reasons*; Jackman.

### Putnam: two contributions, and neither is a baptism

[Putnam, "The Meaning of 'Meaning'"](https://hdl.handle.net/11299/185225) (1975) names two things that the old theory left out. "Traditional semantic theory leaves out only two contributions to the determination of extension - the contribution of society and the contribution of the real world!" (pp. 164–165) [P]

The contribution of society is the division of linguistic labour. A speaker "does not have to acquire the method of recognizing if something is or is not gold. He can rely on a special subclass of speakers." "In case of doubt, other speakers would rely on the judgment of these 'expert' speakers." What fixes the extension is stated in the present tense: "it is only the sociolinguistic state of the collective linguistic body to which the speaker belongs that fixes the extension." (pp. 144–146) [P]

The contribution of the world is indexical. "The extension of our terms depends upon the actual nature of the particular things that serve as paradigms", and "this actual nature is not, in general, fully known to the speaker." (pp. 164–165) The relation to the paradigm is theoretical: whether something is the same liquid "may take an indeterminate amount of scientific investigation to determine" (pp. 142–143). [P]

Putnam says that the Twin Earth case of 1750 "does not involve division of linguistic labor", because there were no experts on water (pp. 146–147). So the two contributions are independent. Deference to experts is one thing and deference to the nature of the samples is another. [P; the second sentence is I]

Neither contribution, as Putnam states it, is historical. The first is a state of a collective body. The second is a relation to things that now serve as paradigms. History enters only through the question of how a word came to have those paradigms. [I]

### Burge: a disposition to accept correction

Not read in the original. [SEP, "Externalism About the Mind"](https://plato.stanford.edu/entries/content-externalism/) (2020) reports the arthritis case: the patient has a belief about arthritis because he "inhabits a linguistic community made up of people who use the term 'arthritis' in a certain way, and Larry would allow himself to be corrected by expert members of that community." [S]

On this report the condition is dispositional and present-tense: what the speaker would accept if corrected. It is also a condition on the speaker's attitudes. [I]

### Kripke: where history is essential

Not read in the original. [SEP, "Reference"](https://plato.stanford.edu/entries/reference/) (rev. 2024), §2.2: "Reference, on this sort of view, is fixed by a dubbing." Later speakers borrow: "borrowers needn't be able to identify any of the lenders they are in fact relying on. All that is required is that borrowers are appropriately linked to their lenders through chains of communication." [S]

This is the account on which history does the work and present dispositions do almost none. [Ostertag 2025](https://aclanthology.org/2025.cl-2.8/) reports Kripke's further condition as an "intention, at each point, to preserve the reference of the person from whom they first learned the name". [S: Ostertag, p. 652] That intention is a present attitude, and it is where the debate about models has gone (section 4).

### Lewis: a convention is a present regularity sustained by attitudes

[Lewis, "Languages and Language"](https://hdl.handle.net/11299/185227) (1975) sets two answers side by side. Thesis: "What is a language? Something which assigns meanings to certain strings of types of sounds or of marks." Antithesis: "What is language? A social phenomenon which is part of the natural history of human beings". (p. 3) [P]

The synthesis: "a language L is used by a population P if and only if there prevails in P a convention of truthfulness and trust in L, sustained by an interest in communication." (p. 10; the proposal is first stated on p. 7) [P]

A convention is defined by what now prevails: a regularity, the members' belief that others conform, their preference to conform given that others do, an available alternative, and common knowledge of all this (pp. 4–6). No clause mentions how the regularity began. [P; the last sentence is my reading of the clauses I saw]

So Lewis gives a fully present-tense condition for a population's using a language. Its price is that every clause is about beliefs and preferences. A party to the convention must have them. [I]

### Brandom: correction alone does not fix a norm

[Brandom, *Making It Explicit*](https://sites.pitt.edu/~rbrandom/Courses/2022%20Phil%20of%20Language/Reasons%20texts/Brandom%20MIE%20Part%20One.pdf) (1994) is the nearest thing to "use within a practice of correction", and its first chapter argues that the phrase is not yet an account.

Brandom accepts that treating a performance as correct or incorrect is to be explained "in terms of positive and negative sanctions, rewards and punishments". He then argues that a pattern of sanctioning inherits the problem it was meant to solve. "Just as there is no such thing as the regularity of performance evinced by some actual course of conduct … so there is no such thing as the regularity that is being reinforced by a certain set of responses to responses, or even dispositions to respond to responses." And: "But assessing, sanctioning, is itself something that can be done correctly or incorrectly." What matters is not being punished but "deserving punishment, that is, being correctly punished". (p. 36) [P]

The target of that passage is John Haugeland's version, "which appeals only to patterns of positive and negative reinforcement" (p. 36). The idea file lists Haugeland as an unchecked lead for "standards the system holds itself to". Brandom's criticism of the early Haugeland is the place to start. [P for the quotation; the pointer is I]

Brandom's own way out is that sanctions may be specified in normative terms without end: "It is compatible with the sanctions paradigm of assessment, and so of normative attitude, that it should be 'norms all the way down.' Such an interpretation would not support any reduction of normative status to nonnormatively specifiable dispositions" (p. 44). [P]

He rejects the communal version. It is "the orienting mistake … of treating I-we relations rather than I-thou relations as the fundamental social structure" (p. 39). [P]

**Objectivity.** [Part Two](https://sites.pitt.edu/~rbrandom/Courses/2024%20Philosophy%20of%20Language/Texts/MIE%20Part%20Two.pdf), chapter 8. Brandom denies that objective correctness needs "nonperspectival facts" and denies that it is communal agreement. "Rather, the distinction between claims or applications of concepts that are objectively correct and those that are merely taken to be correct is a structural feature of each scorekeeping perspective. Indeed, the required notion of objective correctness is just what is expressed by *de re* specifications of the conceptual contents of ascribed commitments." (p. 595) "On this account, objectivity is a structural aspect of the social-perspectival form of conceptual contents." (p. 597) [P]

Of the communal view he says it "cannot find room for the possibility of error regarding that privileged perspective; what the community takes to be correct is correct." (p. 599) [P]

This is an "objectivity without objects" for empirical content: the difference between being right and being taken to be right is built into the form of the practice, and nothing is posited to make claims true. Whether it gives more than the form of objectivity is the standard complaint. A PhilArchive paper by Reinikainen argues that the missing piece is conceptual realism. [A: search snippet only]

**History.** Brandom recasts the causal-historical picture. "Causal-historical theories of proper names then appear as dark ways of talking about the sorts of anaphoric chains that link tokenings of proper names into recurrence structures." The live questions become ones "about what determines when it is correct to treat one tokening as anaphorically dependent on another." (p. 470) [P]

On this recasting the chain is not a past fact that fixes reference by itself. It is something a scorekeeper now takes a token to continue, and can be right or wrong about. That is a present-tense form of the historical view, at the cost of norms all the way down. [I]

### Wittgenstein and Sellars, briefly

Not read in the original. [SEP, "Wilfrid Sellars"](https://plato.stanford.edu/entries/sellars/) quotes the sentence that the later tradition builds on: "in characterizing an episode or a state as that of knowing, we are not giving an empirical description of that episode or state; we are placing it in the logical space of reasons, of justifying and being able to justify what one says" (*Empiricism and the Philosophy of Mind* §36). [S]

Bender and Koller's gloss on "meaning is use" is quoted in section 4. It shows that the slogan does not by itself decide between use as distribution and use as communicative practice. [I]

### Temporal externalism, the foil

Not read; PhilArchive refused automated download. [Jackman, "We Live Forwards but Understand Backwards: Linguistic Practices and Future Behavior"](https://philarchive.org/archive/JACWLF) (*Pacific Philosophical Quarterly* 80, 1999) argues that what a speaker means can depend on later usage. [A: search snippet]

It is the opposite pole from a present-tense condition. The historical view makes present meaning depend on the past; this one makes it depend on the future. [I]

### One further item

[Cappelen and Deutsch, "Reference without Deference"](https://hermancappelen.net/docs/ReferenceWithoutDeference.pdf) (forthcoming, an Oxford handbook) is reported to argue that shared externalist content does not require deference to experts or to one's community, and that the appeal to deference is a residue of internalism. [A: search snippet; the PDF did not download] If that is their claim, it is the externalist position furthest from "deference for kind terms", and it should be read before the phrase is used.

### Objections to hold in view

- Deference presupposes attitudes: to defer is to be disposed to accept correction, or to intend to use a word as others do. Every present-tense version above carries this. [I]
- Brandom's regress: a practice of correction fixes a norm only if the correcting can itself be correct (p. 36). [P]
- Inference does not fix reference. Mandelkern and Linzen: "Earthians and Twin Earthians will associate the same inferences with 'water', but the words in their respective languages refer to different things." (§5) [P]

## 4. Do a language model's words mean anything, and refer?

Each entry gives the theory of meaning assumed, the verdict, and the key argument.

**Bender and Koller 2020**, ["Climbing towards NLU"](https://aclanthology.org/2020.acl-main.463/). Read: abstract, §3, §4, §7. Theory: meaning is a relation between expressions and communicative intents, mediated by conventional meaning. "We take meaning to be the relation M ⊆ E × I which contains pairs (e, i) of natural language expressions e and the communicative intents i they can be used to evoke." (§3.1) Conventional meanings "must have interpretations, such as a means of testing them for truth against a model of the world." Verdict: no. "a system trained only on form has a priori no way to learn meaning." (abstract) Key argument: the octopus who taps a cable learns only form; when its replies seem apt, "It is not that O's utterances make sense, but rather, that A can make sense of them." (§4) On use: "the slogan 'meaning is use' … refers not to 'use' as 'distribution in a text corpus' but rather that language is used in the real world to convey communicative intents to real people." (§7) [P]

**Piantadosi and Hill 2022**, ["Meaning without reference in large language models"](https://arxiv.org/abs/2208.02957). Read in full (6 pages). Theory: conceptual role. Meaning "arises from conceptual role", and "meaning cannot be determined from a model's architecture, training data, or objective function, but only by examination of how its internal states relate to each other." (abstract) Verdict: models "likely capture important aspects of meaning". Reference is demoted: "we find it productive to consider reference as just one (optional) aspect of a word's full conceptual role." Key argument against Bender and Koller: "they do not demonstrate that reference is the key to meaning—instead they assume it." (Conclusion) [P]

**Mandelkern and Linzen 2024**, ["Do Language Models' Words Refer?"](https://arxiv.org/abs/2308.05576) (*Computational Linguistics* 50). Read in full. Theory: Kripke–Putnam externalism. Verdict: a qualified yes on reference; nothing is claimed about understanding. Key argument: a person who reads one false sentence about Peano can thereafter refer to Peano, so reference does not need grounding in beliefs or experience. "The inputs to LMs are not just forms, but forms with particular histories of referential use." (§4) "Simply being part of a speech community whose use of a word is historically connected to a particular referent in the right way suffices for a speaker to be able to produce a referring instance of that word." (§6) [P]

They name deference as the second route: "In other cases, what determines reference is deference to contemporaneous experts." (§4.1) They state the remaining condition as a thin intention: "a speaker can produce a referential word iff she intends that word to refer to whatever its natural history in her speech community determines as its referent". Whether a model has even an implicit intention of that kind they do not settle: "We leave this as an open question." (§5) [P]

**Ostertag 2025**, ["Language Models and Externalism: A Reply to Mandelkern and Linzen"](https://aclanthology.org/2025.cl-2.8/) (*Computational Linguistics* 51). Read: abstract, §1, conclusion. Verdict: the quick route fails. "a term's natural history does not generally ground its referential properties." (abstract) He accepts a conditional: "if we can make sense of LMs possessing referential intentions, or if deference to usage is not essential to reference, then there is no principled barrier to LMs' outputs referring." His doubt is about the antecedent. (pp. 658–659) [P]

**Baggio and Murphy 2024**, ["On the referential capacity of language models: An internalist rejoinder to Mandelkern & Linzen"](https://arxiv.org/abs/2406.00159). Read: the first page only. They say the externalist claim applies to a narrow class of expressions and offer an internalist alternative from theoretical linguistics. [P for the first page; the rest not read]

**Koch 2025**, ["Babbling stochastic parrots? A Kripkean argument for reference in large language models"](https://journals.ub.uni-koeln.de/index.php/phai/article/view/2325) (*Philosophy of AI*, pp. 19–33). Read: abstract and the outline in §1. Theory: Kripke. Verdict: yes "at least for proper names and so-called paradigm terms". "The key insight here is that the LLM may inherit reference from its training-data through a reference-sustaining training mechanism." He treats the question of referential intentions as the crux. A reply by Green prefers an Austin-inspired account, and Koch answers in the same journal. [P for the abstract; the exchange is A, from the search result]

**Cappelen and Dever 2021**, [*Making AI Intelligible*](https://library.oapen.org/handle/20.500.12657/48783) (OUP, open access; also [arXiv](https://arxiv.org/abs/2406.08134)). Read: contents, chapters 4 and 5 in part. Theory: externalism with the human-specific parts abstracted away, which they call "a de-anthropocentrized metasemantics" (pp. 68–70). Their case is a credit-scoring network, not a language model. For predicates they propose a Kripkean anchoring through training: "SmartCredit's outputs express the property of high risk because the training of SmartCredit's neural network was done against the property of high risk, thereby anchoring the program to that property." In slogan form: "AI Anchoring: SmartCredit is anchored in high risk via a scoring function that scores well for matching high risk hand coding and low for not matching." (pp. 87–89) They call it "just a schematic view". Later chapters add a teleofunctional account of predication. [P]

**Cappelen and Dever 2025**, [*Recognizing Artificial Minds*](https://arxiv.org/abs/2504.13988) (draft, forthcoming OUP; formerly "Going Whole Hog"). Read: preface and chapter 1 in part. The thesis is that language models are full linguistic and cognitive agents. They say the new book "argues — to some extent against our earlier book — that we should begin in a more theory-neutral way", and "We still think externalism will, in the end, be the right framework". [P]

**Lederman and Mahowald 2024**, ["Are Language Models More Like Libraries or Like Librarians?"](https://arxiv.org/abs/2401.04854) (*TACL*). Read: abstract, §1, §3.1, the start of §4. They defend, then test, "bibliotechnism": models are cultural technologies whose text has only derivative meaning, as a photocopy has. "We stipulate that it is only agents—that is, entities that have beliefs, desires, and intentions—that produce tokens which refer or are meaningful basically." (§3.1) They show that "even novel text may inherit its meaning from original human-generated text". The challenge is novel reference: a model coins a name for a new entity and goes on using it. That would be explained "if LLMs were not cultural technologies but had beliefs, desires, and intentions", which interpretationism allows. (abstract) [P]

**Mollo and Millière**, ["The Vector Grounding Problem"](https://arxiv.org/abs/2304.01481) (v3, December 2025; forthcoming in *Philosophy and the Mind Sciences*). Read: abstract, §1, §4 headings, §5–6 in part. Theory: teleosemantics. They ask whether a model's states can have "intrinsic meaning", independent of what interpreters project. Verdict: yes. "referential grounding is achieved when a system's internal states satisfy two conditions derived from teleosemantic theories of representation: (1) they stand in appropriate causal-informational relations to the world, and (2) they have a history of selection that has endowed them with the function of carrying this information." (abstract) Next-token prediction alone "appears insufficient for establishing the normativity required for genuine reference to the external world"; fine-tuning on human preferences supplies norms such as factual accuracy, and pre-training may suffice "within some constrained domains" (§6). [P]

Their note 23 bears on the chess engine: "The relevant world need not be our shared, physical world, but can encompass other extra-linguistic domains, such as the 'game world' of chess rules, pieces, and moves." [P]

**Millière and Buckner 2024**, ["A Philosophical Introduction to Language Models, Part I"](https://arxiv.org/abs/2401.03910). Read: the passage on semantic competence (pp. 15–16). They split semantic competence, after Marconi, into inferential and referential. On the externalist route they caution: "The conditions for belonging to a linguistic community on an externalist view of reference should not be trivialized." And: "Without appropriate world-involving functions acquired through learning or selection, merely inheriting a causal link to human linguistic practices might be insufficient to achieve referential grounding and intrinsic meaning." [P] [Part II](https://arxiv.org/abs/2405.03207) was downloaded and not read.

**Grindrod 2024**, ["Large language models and linguistic intentionality"](https://arxiv.org/abs/2404.09576) (*Synthese*). Read: abstract, §1, the section on Evans. His move is to separate two metasemantic questions. Earlier work asked whether models meet the conditions for mental content. He asks whether they meet the conditions for linguistic content, whose "distinguishing feature" is "dependency on a pre-existing linguistic system". Using Evans: "LLMs can plausibly be thought of as consumers of naming practices." They are "only ever consumers". [P]

Grindrod's split is the same cut as the proposed first and second layers. It is published support for treating signs apart from states. [I]

**Brandomian readings.** Three, with three verdicts.

- [Arai and Tsugawa](https://arxiv.org/abs/2412.14501) (v2, June 2025). Read: abstract, §8. They propose Brandom's inferentialism as the foundational semantics for models, and "a consensus theory of truth appropriate for LLMs", realised through human feedback in training. §8: "This theory of truth that determines truth within a community of language users is generally called the consensus theory of truth". [P] This attributes to Brandom the view he rejects at *Making It Explicit* p. 599. [I, from the two texts]
- [Gubelmann 2024](https://aclanthology.org/2024.emnlp-main.651/), "Pragmatic Norms Are All You Need" (EMNLP). Read: abstract, §4 in part. The grounding problem arises only on a correspondence theory of meaning. On a pragmatist theory "strongly influenced by Brandom", meaning lies "not in mappings to nonsymbolic entities, but rather in the norm-governed way in which they are being used by a community of speakers" (pp. 11667–11668). So the problem "does not apply to LLMs". [P]
- [Fenoglio 2026](https://arxiv.org/abs/2607.28137), "Asymmetric Communication: Large Language Models and Language Games" (arXiv, July 2026). Read: abstract, §3 in part. The same apparatus gives a no. In human–model exchange "a single side carries all normative activity". Model outputs "enter human scorekeeping practices as objects of assessment without undertaking scorekeeping themselves." The criterion is declared not to be behavioural: "No behavioral evidence can satisfy a positional criterion". [P]

Fenoglio's last sentence makes the verdict independent of anything a model could do. That is a cost of the position by the standard the site set for the chess engine: an exclusion "needs its own reason". [I; the quoted standard is from the memory index]

**Others.** [Havlík 2023](https://arxiv.org/abs/2310.17407) argues that models' understanding is "not being simulated but duplicated". [Lyre 2024](https://arxiv.org/abs/2402.10992) treats grounding as gradual along functional, social and causal dimensions and finds "basic evidence in all three". [A for both: abstracts only]

### What the debate shows

Each verdict follows from the theory of meaning brought to it. No paper I read argues for its theory of meaning against the others at length. [I]

Almost every positive account of reference is historical: a causal chain (Mandelkern and Linzen, Koch), an anchoring in training (Cappelen and Dever), a history of selection (Mollo and Millière). [I]

The residue in every externalist account is an attitude: an intention to conform, a disposition to defer, an undertaking of commitment. Mandelkern and Linzen leave it open, Ostertag doubts it, Lederman and Mahowald show what would supply it. [I]

## 5. Formal and distributional semantics as theories of what meaning is

**Read.** [SEP, "Theories of Meaning"](https://plato.stanford.edu/entries/meaning/) (Speaks, rev. July 2024), §1. Lewis 1975, as above. Not read: Lewis 1970 (paywalled), Montague, Stalnaker.

The distinction the brief asks for is stated by Lewis, quoted in SEP §1: "I distinguish two topics: first, the description of possible languages or grammars as abstract semantic systems whereby symbols are associated with aspects of the world; and, second, the description of the psychological and sociological facts whereby a particular one of these abstract semantic systems is the one used by a person or population. Only confusion comes of mixing these two topics." (Lewis 1970: 19) [S]

Speaks's terms are "semantic theory" and "metasemantic theory". A semantic theory "is a specification of the meanings of the words and sentences of some symbol system". A metasemantic theory "tries to explain what about some person or group gives the symbols of their language the meanings that they have". He notes that the second kind is "also sometimes called 'foundational theories of meaning'". [S] The pair "descriptive semantics" and "foundational semantics" is Stalnaker's wording. [recalled; not checked]

Truth-conditional, model-theoretic semantics is a semantic theory in this sense: a function from expressions to meanings, with sentence meanings as sets of worlds (Lewis 1975, p. 3). [P]

Distributional semantics is harder to place. As a description of what words mean it is a rival semantic theory, of the conceptual-role family. As an account of how a model's words come to mean what they do, it is a metasemantic claim. The LLM debate runs the two together. Grindrod's paper is the clearest in keeping them apart. [I]

Section 10(d) says how the programmer's anchor maps onto this.

## 6. Operational against denotational semantics

**Read.** [Plotkin, "LCF Considered as a Programming Language"](https://homepages.inf.ed.ac.uk/gdp/publications/LCF.pdf) (1977), abstract and §1, in a poor OCR scan. [Abramsky, Jagadeesan and Malacaria, "Full Abstraction for PCF"](https://arxiv.org/abs/1311.6125), abstract and §1. [Girard, "On the meaning of logical rules I"](https://girard.perso.math.cnrs.fr/meaning1.pdf) (1999), §1–2. [Martin-Löf, "On the Meanings of the Logical Constants and the Justifications of the Logical Laws"](https://www.hf.uio.no/ifikk/forskning/publikasjoner/tidsskrifter/njpl/vol1no1/meaning.pdf) (1996), second lecture. SEP on proof-theoretic semantics, on intuitionistic type theory, and on the philosophy of computer science. Not read: Winskel, Gunter, Pierce; Hyland and Ong; Nickau; Loader; Turner, Rapaport and White in the original.

### The technical statements

The definitions in this subsection are the standard ones. I recalled them and checked them against Plotkin's abstract and the Abramsky paper, not against a textbook. [recalled, partly P]

An operational semantics defines, by rules, a relation of evaluation or reduction on program terms: this term evaluates to that value. A denotational semantics is a compositional map from terms into a mathematical structure, classically Scott domains, in which a term of function type denotes a continuous function and divergence denotes the least element.

- *Soundness*: if a program evaluates to a value, the two have the same denotation.
- *Computational adequacy*: for a program of ground type, if its denotation is that of a value, it evaluates to that value. Equivalently, a program denotes the bottom element exactly when it does not terminate. Plotkin's abstract: "It turns out that a program denotes ⊥ in any of several possible semantics iff it does not terminate. From this it follows that if two terms have the same denotation in one of these semantics, they have the same behaviour in all contexts. The converse fails for all the semantics." [P; "⊥" restored from the scan]
- *Full abstraction*: two terms have the same denotation if and only if no program context can tell them apart. Adequacy gives one direction. The other fails for the standard model of PCF because the model contains functions, such as parallel-or, that no sequential program defines, and these functions separate terms that no context separates.

Plotkin showed that adding a parallel conditional to the language restores the match: "equivalence does coincide with denotational equivalence in one of the semantics considered, which may therefore be called 'fully abstract'." He left the sequential case open. [P; the quotation is restored from a damaged scan, with a stray footnote mark removed]

The usual proof of adequacy goes by a logical relation, a predicate defined by induction on types that ties terms to elements of the model. [recalled; Plotkin's proof was not read through]

**Game semantics.** Abramsky, Jagadeesan and Malacaria interpret types as games and terms as strategies. Their abstract: "We then obtain an order-extensional fully abstract model of PCF by quotienting the intensional model by the intrinsic preorder. This is the first syntax-independent description of the fully abstract model for PCF." They credit Hyland and Ong with "very similar results by a somewhat different route", and Nickau with "essentially the same model and results as Hyland and Ong". [P]

They also say what was contested: "there is much less agreement as to what exactly the problem is, or more particularly as to the precise criteria for a solution." (§1) [P]

**Loader.** "Loader proved that observation equivalence for Finitary PCF is undecidable. This shows that an intensional description of the fully abstract model is the best that we can hope to do." (§1) [S: Abramsky et al. on Loader]

Two features matter for the analogy. The fully abstract model is reached by taking a richer model and identifying whatever the operational side cannot tell apart. And no effective presentation of that model exists, even for the fragment with only booleans. [P for both, in the texts just quoted; that they matter is I]

### Who has used the pair as a model of meaning

**Proof-theoretic semantics.** [SEP, "Proof-Theoretic Semantics"](https://plato.stanford.edu/entries/proof-theoretic-semantics/) (Schroeder-Heister, rev. 2023): "Proof-theoretic semantics is an alternative to truth-condition semantics. It is based on the fundamental assumption that the central notion in terms of which meanings are assigned to certain expressions of our language, in particular to logical constants, is that of proof rather than truth." The name was chosen "in order not to leave the term 'semantics' to denotationalism alone". It "belongs to inferentialism (a term coined by Brandom…)". And §2.5: "For intuitionistic systems, proof-theoretic semantics in categorial form comes probably closest to what denotational semantics is in the classical case." [S]

So the logicians' version of the contrast exists and is named: inferentialism against denotationalism. It sets meaning-by-rules against meaning-by-denotation. It does not set production against description. [S for the first sentence; the second is I]

**Dummett and the anti-realist link.** Same entry, §1.2: "According to Dummett (1975), the logical position of intuitionism corresponds to the philosophical position of anti-realism." "Major parts of proof-theoretic semantics follow Dummett". [S] This is why the family does not fit the author: it comes bundled with truth tied to proof.

**Martin-Löf.** [SEP, "Intuitionistic Type Theory"](https://plato.stanford.edu/entries/type-theory-intuitionistic/) §5: his meaning explanations follow "the Wittgensteinian meaning-as-use tradition", and "To explain the meaning of a judgment we must first know how the terms in the judgment are computed to canonical form." [S] This is meaning given by an operational semantics, said outright.

In the 1996 lectures he explains a proposition by what counts as its verification, and truth by the possibility of verifying: "Thus this explanation equates truth with verifiability, solvability, fulfillability, or realizability. The important point to observe here is the change from *is* in *A is true* to *can* in *A can be verified*, or *A is verifiable*." (second lecture) [P]

On proof, he separates the formal object from the real thing. Of the textbook definition, a finite sequence of formulas: "Now, this is not what a real proof is." And: "the proof of a judgement is the very act of grasping it. Thus a proof is, not an object, but an act." "And the act is primarily the act as it is being performed." (second lecture) [P]

This is the nearest published view I found to the author's correction of 8 December, that a proof occurs only as a pattern at a level for a system whose own typing treats its steps as steps. Martin-Löf's proof is an act of a knower, not a sequence of marks and not a generated structure. He differs in what follows for truth: truth is what can be so grasped. [I]

**Girard.** He rejects both Tarskian semantics and the syntax/semantics division. "Tarski's explanation of truth presupposes a meta-world in which the principles of logic already make sense". "Our claim is that the opposition syntax/semantics has lost its pregnancy". His motto: "The meaning of logical rules is to be found in the rules themselves." (§1) On Tarski: "Truth therefore commutes to all operations, i.e. the truth of A is expressed by A." (§2.3) [P]

He does this while keeping truth objective: "Without questioning the objectivity of mathematical truth, incompleteness denies the actual possibility of mechanically solving —say— a well-chosen diophantine equation." (§1) [P] Girard is a published case of locating meaning on the operational side and holding truth objective. He does not say what the objectivity consists in, in the part I read.

**Philosophy of computer science.** [SEP, "The Philosophy of Computer Science"](https://plato.stanford.edu/entries/computer-science/) (Angius, Primiero and Turner, rev. February 2025), §4.1, reports Turner: "Depending on whether an operational or a denotational semantics is preferred, meaning is given in terms of respectively the operations of an abstract machine or of mathematical partial functions from set of states to set of states." And: "Both in the case of an operational and of a denotational semantics, programs can be understood as mathematical theories expressing the operations of an implementing machine." An operational semantics makes the language "akin to an axiomatic theory of operations". [S]

Turner's notion of a specification is the part that bears on correctness. "something is a specification when it is given correctness jurisdiction over an artefact" (§2.2, quoting Turner 2011). A model and a specification "can be equivalent in their informational content but differ in their direction of governance (Turner 2020)": when model and system disagree, the model is revised; when specification and system disagree, the system is. [S]

Rapaport defines "an implementation I as the semantic interpretation of a syntactic or abstract domain A in a medium of implementation M", and holds that the relation is asymmetric (§5.1). [S]

### Where I found nobody

I found no one who states the author's framing as a general thesis: operational semantics as what generates, denotational semantics as a structure, the theorems between them as maps that must carry over. The nearest are Martin-Löf (meaning by computation), Girard (meaning in the rules) and Turner (direction of governance). [I]

Leads recalled and not read: Moschovakis, "Sense and denotation as algorithm and value" (1994), which reads Frege's sense as an algorithm and reference as its value; Dummett's sense as a procedure for determining reference; Tichý's constructions. [recalled; unverified]

## 7. Mathematical truth: objectivity without objects

**Read.** [SEP, "Platonism in the Philosophy of Mathematics"](https://plato.stanford.edu/entries/platonism-mathematics/) (Linnebo, rev. 2023), §1.4, §3.1 and note 7. [Tait, "Beyond the axioms: the question of objectivity in mathematics"](https://web.archive.org/web/2022/https://home.uchicago.edu/~wwtx/objectivity.pdf) (*Philosophia Mathematica* 9, 2001; the author's preprint), nearly in full. [Hamkins, "The set-theoretic multiverse"](https://arxiv.org/abs/1108.4223), abstract and the passage on arithmetic. [Feferman, "Is the Continuum Hypothesis a definite mathematical problem?"](https://math.stanford.edu/~feferman/papers/IsCHdefinite.pdf), §1 and §2(b). [Wolfram, "The Physicalization of Metamathematics"](https://arxiv.org/abs/2204.05123), abstract and §20. SEP on structuralism, intuitionism and incompleteness. Not read: Kreisel 1958, Dummett, Putnam 1967 and 2004, Hellman, Benacerraf 1973, Field, Clarke-Doane, Tait 1986, Parsons.

### The line itself has a name

SEP §1.4 calls it truth-value realism: "the view that every well-formed mathematical statement has a unique and objective truth-value that is independent of whether it can be known by us and whether it follows logically from our current mathematical theories." It is "a metaphysical view. But unlike platonism it is not an ontological view." And: "truth-value realism does not by itself entail Existence and thus implies neither object realism nor platonism." [S]

The entry adds that the view owes something: there are "various accounts of how mathematical statements can come to possess unique and objective truth-values which do not posit a realm of mathematical objects." The position is a line only once one of those accounts is chosen. [S; the last sentence is I]

### Kreisel's dictum

SEP note 7: "As Kreisel remarked in a review of Wittgenstein, 'the problem is not the existence of mathematical objects but the objectivity of mathematical statements'. (Dummett 1978b, p. xxxviii)". Linnebo adds: "The remark of Kreisel's to which Dummett is alluding appears to be Kreisel 1958, p. 138, fn. 1 (which, if so, is rather less memorable than Dummett's paraphrase)." He cites Isaacson 1994 and Gaifman 1975 as holding related views. [S]

So the dictum in its quotable form is Dummett's. Neither Dummett's page nor Kreisel's footnote was checked here. Gaifman 1975 is worth a look, since `before-the-search-settles.md` already uses Gaifman. [I]

Tait gives the idea an older source. Of a passage from Cantor he writes: "We have here the modern origin, as far as I know, of the view that the question of objectivity in mathematics concerns, not primarily the existence of objects, but the objectivity of mathematical discourse." (preprint p. 2) [P]

### Putnam: the phrase is his

"Objectivity without Objects" is the title of Lecture 3 of Putnam's *Ethics without Ontology* (Harvard, 2004), and Lecture 4 is "'Ontology': An Obituary". [A: [catalogue table of contents](https://oeaw.ac.at/resources/Record/9780674042391/TOC); the book was not read]

The idea file uses the phrase without a source. `causation-computation-indexicality.md` §7 already cites "Parfit and Putnam" for normative facts. The book is the first thing to read for the third layer. [I]

"Mathematics without Foundations" (1967) was not read. [SEP, "Structuralism in the Philosophy of Mathematics"](https://plato.stanford.edu/entries/structuralism-mathematics/) §1.2 reports it as the source of the modal picture that Hellman developed. [S]

### Hellman: modality in place of objects

SEP, same section. For Hellman an arithmetic sentence is analysed as: "Necessarily, for all relational systems M, if M is a model of the Dedekind-Peano axioms, then" the sentence holds in M, together with the assumption that such a model is possible. The aim is "structuralism without structures". The modal notions are primitive: "the relevant possibilities and necessities are not reducible to anything further." [S]

Standard objections: the primitive modality is as much in need of an epistemology as the objects were; the possibility assumption does the work that existence did. [recalled; not checked]

### Tait: realism without an external criterion, and with truth tied to proof

The brief guessed that Tait would be very close to the author. On the 2001 paper, he is close on one half and opposed on the other.

Close: he rejects the picture of a realm to which mathematics answers. "The view that there is an external criterion of mathematical existence and truth and that numbers, functions, sets, etc., satisfy it, is often called 'Platonism'; but Plato deserves a better fate." He keeps "realism" for "the view that we can truthfully assert the existence of numbers and the like without explaining the assertion away as saying something else", and calls it "the default position". The rejected view he calls "super-realism". (preprint pp. 3–4) [P]

His objection to super-realism: "it implies an alienation of truth in mathematics from what we actually do: mathematics become speculative in the sense that even the most elementary computations, deductions and propositions must answer to a reality which we, at best, can only partially comprehend and about which we could be wrong." (p. 4) [P]

Opposed: "From the realist perspective, what is objective are the grounds for judging truth of mathematical propositions, including existential ones, namely, derivability from the axioms." (pp. 4–5) Realism "is compatible with the view that what is true in mathematics is what can be proved; and, given the essential incompleteness of mathematics, this is an open-ended notion, depending on what new axioms we admit." (p. 6) He qualifies: "when I say that provability is the criterion for truth, I don't mean provability from some particular axioms. Rather I am saying that, in mathematics, the assertion of truth is justified only by a proof" (pp. 9–10). [P]

On undecided sentences he accepts the consequence. "on the axiomatic conception, the axioms define the subject matter and so there is no criterion for truth beyond what can be proved from the axioms. So, on this view, there is no issue of truth concerning a proposed new axiom prior to its acceptence." He adds that this "does not amount to saying that CH is neither true nor false", since excluded middle still applies. (pp. 10–11) [P]

So Tait has objectivity without objects and without a realm. He does not have truths that outrun proof. He is the clearest statement of the cost of dropping the realm while keeping "realism". The 1986 paper, "Truth and Proof: The Platonism of Mathematics" (*Synthese* 69), which the 2001 paper cites for the argument that an external denial of the existence of numbers makes no sense, and so neither does an external affirmation (pp. 4–5), was not read. [I; the report of the citation is P]

### Dummett, intuitionism and the foil

Not read in the original. [SEP, "Intuitionism in the Philosophy of Mathematics"](https://plato.stanford.edu/entries/intuitionism/): "The truth of a mathematical statement can only be conceived via a mental construction that proves it to be true". [S] The BHK reading explains each connective by what counts as a proof of a statement built with it (§3.1). [S]

Martin-Löf's version, quoted in section 6, differs from a crude version in one respect that matters here. Truth is what *can* be verified, not what has been. So truths outrun the proofs that occur. They do not outrun the proofs there could be. [P for Martin-Löf's sentence; the gloss is I]

### What incompleteness does and does not show

The first theorem gives, for a consistent formal system of the usual kind, a sentence the system neither proves nor refutes. [SEP, "Gödel's Incompleteness Theorems"](https://plato.stanford.edu/entries/goedel-incompleteness/) [S]

That the undecided sentence is *true* is a further claim. It is proved in a stronger system from the assumption that the first is consistent, and "true" there means true in the standard natural numbers. [recalled; standard]

So the argument from incompleteness to "truth outruns proof" has two premises that the theorem does not supply: that arithmetic sentences have determinate truth values, and that there is a determinate standard structure. Each has been denied in print.

- Tait: truth outruns any *given* axioms and is still tied to proof, open-endedly (above). [P]
- Hamkins: determinacy fails even for arithmetic. "There seems little reason why two different concepts of set need to agree even on the concept of the natural numbers." Peano's categoricity proof "is sensible only in the context of a fixed concept of subsets of N, and so this ellipses carries the baggage of a set-theoretic ontology." "Every model of set theory finds its own natural numbers N to be 'the standard' model of arithmetic". (pp. 13–14, 25) His view is a realism about many universes, "each instantiated in a corresponding set-theoretic universe" (abstract), so it is plural and Platonist at once. [P]
- Feferman: arithmetic is definite and the continuum hypothesis is not. "the Continuum Hypothesis (CH) is not a definite mathematical problem." (introduction) His conceptual structuralism: "The basic objects of mathematical thought exist only as mental conceptions"; "Truth in full is applicable only to completely clear conceptions"; "The objectivity of mathematics lies in its stability and coherence under repeated communication, critical scrutiny and expansion by many individuals often working independently of each other." And: "The objectivity of mathematics is a special case of intersubjective objectivity that is ubiquitous in social reality." (§2(b), theses 1, 5, 10) [P]

Feferman is anti-Platonist and holds that truth is objective. He does it by making mathematical objectivity a kind of social objectivity, with Searle as his authority. That is the modest naturalist reading the idea file wants the label to rule out. [P for the position; the comparison is I]

Girard, quoted in section 6, takes incompleteness as leaving objectivity untouched. [P]

### Benacerraf and Field

Benacerraf 1973 and Field were not read. SEP §3.1 gives Field's version in three premises: mathematicians are reliable; "it must at least in principle be possible to explain the reliability"; and "If mathematical platonism is true, then this reliability cannot be explained even in principle." Field's support for the third is that "the truth-values of our mathematical assertions depend on facts involving platonic entities that reside in a realm outside of space-time". [S]

As stated, the third premise is about objects in a realm. The challenge is usually taken to reach further. Any view on which mathematical truth is independent of our practice owes an explanation of why our practice gets it right. Dropping the objects does not drop the debt. [I]

Linnebo notes replies that offer "more minimal explanations of the reliability claim" and cites Clarke-Doane among them. [S]

**Clarke-Doane.** *Morality and Mathematics* (OUP, 2020) and "What is the Benacerraf Problem?" (2017) were not read; the publisher page and PhilPapers refused download. From search summaries only: he argues that debunking arguments do not show that the relevant beliefs fail to be safe or sensitive, and that the way to secure reliability in mathematics is a pluralism on which divergent theories are each true of something. [A: search snippets; treat as unverified]

**Parsons.** Not read.

### Wolfram

In "The Physicalization of Metamathematics" Wolfram claims "that mathematics as currently practiced can be viewed as derived from the ruliad in a direct Platonic fashion analogous to our experience of the physical world" (abstract). [P]

§20, "The Notion of Truth", gives his account. Within an axiom system, a statement that is generated counts as true. "But in the ruliad every statement is generated. So what criterion can we use to determine which we should consider 'true'?" His answer is the observer: a bounded observer builds an entailment fabric, a false statement makes it explode, and so "it's reasonable to take the generation or entailment of a statement as a signal that the statement can be considered true." The conclusion: "The ruliad is in a sense a unique and absolute thing. And we might have imagined that it would lead us to a unique and absolute definition of truth in mathematics. But what we've seen is that that's not the case. And instead our notion of truth is something based on how we sample the ruliad as mathematical observers." [P]

Two things follow for the author. Wolfram says in so many words that every statement "is generated", which is the sentence the author called a category error. And his notion of truth is relative to observers of a kind, which is neither absolute nor non-natural. [P for Wolfram; the comparison is I]

**Criticism.** I found little. [Natal, "Refuting the Metaphysics of Wolfram and Tegmark"](https://arxiv.org/abs/2411.12562) (arXiv, 2024; not peer-reviewed) argues that Wolfram "must adopt a radical epistemology through his so-called Observer Theory because there is no clear notion of Truth", and that both authors "conflate … the inherent potential … of mathematical truths with their instantiation or actuality". [P for the abstract] A reply by Harvey Friedman on the Foundations of Mathematics list (March 2022) is listed by search; the archive page returned an error. [A] The site's own Wolfram dossiers hold no criticism of the metamathematics essay. [P, by search of `notes/research/`]

### A proof as an act at a level

The author holds that a proof is not an occurrence of generation but a pattern typed at a level by some system. The published views I found near it:

- Martin-Löf: the formal sequence "is not what a real proof is"; "a proof is, not an object, but an act" (section 6). [P]
- Leads recalled and not read: Sundholm on proof-acts, proof-objects and proof-traces; Azzouni's "derivation-indicator" view, on which a mathematician's proof indicates a formal derivation without being one; Prawitz on tenseless provability. [recalled; unverified]

None of these, as far as I recall them, joins an act view of proof to a truth that outruns possible proof. Martin-Löf joins it to the opposite. [I]

## 8. Normative truth without a realm, and the normativity of meaning

**Read.** NDPR reviews of Scanlon and of Parfit's third volume. [SEP, "The Normativity of Meaning and Content"](https://plato.stanford.edu/entries/meaning-normativity/) (Glüer, Wikforss and Ganapini, rev. December 2022), the introduction, §2.1.1 and §4. SEP on morality and evolutionary biology, for Street. [SEP, "Moral Non-Naturalism"](https://plato.stanford.edu/entries/moral-non-naturalism/) (rev. June 2025), by search: it does not discuss quietism, Scanlon or Dworkin. Not read: Parfit, Scanlon, Dworkin, Kramer, Skorupski, Nagel, Enoch, Street, McPherson, Boghossian, Hattiangadi.

### Scanlon

[Bruce Russell's review](https://ndpr.nd.edu/reviews/being-realistic-about-reasons/) of *Being Realistic about Reasons* (NDPR 2014.07.36) quotes the core. Statements in each domain are "capable of truth and falsity, and that the truth values of statements about one domain, insofar as they do not conflict with statements of some other domain, are properly settled by the standards of the domain that they are about" (Scanlon p. 19). "Normative truths do not require strange metaphysical truth-makers. Such truths are determined by the standards of the normative domain itself" (p. 62). On knowledge: "It seems that we can discover normative truths and mathematical truths simply by thinking about these subjects in the right way" (p. 70). [S]

Russell's objection is the one any such view meets. He finds Scanlon "of two minds about the nature of domain-specific standards", "sometimes treating them as determining truth, sometimes as determining reasonable belief, acceptance, or commitment". If they determine only reasonable belief, "the question about what makes statements about numbers and reasons true remains unanswered." If they determine truth, fallibilism is lost. [S]

### Parfit

[Mark van Roojen's review](https://ndpr.nd.edu/reviews/on-what-matters-volume-iii/) of *On What Matters*, volume III (NDPR 2017.10.21): "Non-realist Cognitivism is a newfangled variant of non-naturalism." Normative properties are non-natural, and Parfit denies that they are "ontologically weighty"; property talk is "merely pleonastic". [S]

Van Roojen's objection: pleonastic property talk "does not by itself license the conclusion that talk of this or that property is ontologically lightweight." And on what remains: "It thus looks like there is nothing more to a Parfitian non-ontological fact or property than the content of a thought." This "puts the difference between normative and non-normative properties in the mind." [S]

The view was called Non-Metaphysical Cognitivism in volume two and renamed in volume three. [A: search snippet of a PhilArchive paper by Akhlaghi]

### Dworkin, Kramer, Skorupski, Nagel

Not read. Dworkin's "Objectivity and Truth: You'd Better Believe It" (1996) holds that questions about the objectivity of morality are themselves first-order moral questions, so that there is no external standpoint from which to pose a further metaphysical one. Kramer's *Moral Realism as a Moral Doctrine* (2009) develops this. [recalled; unverified]

### The objections

- **McPherson**, ["Against Quietist Normative Realism"](https://philarchive.org/archive/MCPAQN) (*Philosophical Studies* 154, 2011): the quietist defence does not silence metaphysical questions about reasons and at best moves them. [A: the abstract as rendered by a search result; not quoted because not seen at first hand] A later paper by Enoch and McPherson on the same theme was not verified.
- **Enoch**, *Taking Morality Seriously* (2011), is the rival that accepts the ontology and argues from the indispensability of normative truths to deliberation. [S: SEP "Moral Non-Naturalism" cites it for this strategy; the book was not read]
- **Street.** [SEP, "Morality and Evolutionary Biology"](https://plato.stanford.edu/entries/morality-biology/) §4.1: "Our system of evaluative judgments is thoroughly saturated with evolutionary influence" (Street 2006, 114). Selection shaped these dispositions by fitness, so "it would be a sheer coincidence if our evolutionarily shaped moral beliefs happened to align with the moral truths". The argument is aimed at views on which truth "consists in accurately representing independent moral facts". [S]
- **Supervenience.** SEP "Moral Non-Naturalism" §6: non-naturalism "seems unable to explain" why the moral supervenes on the natural, if the two are wholly distinct. [S]

Street's dilemma is Field's challenge moved to ethics. Both ask for an explanation of reliability about truths that are independent of us. [I]

### Is semantic correctness normative?

The SEP entry's verdict on the state of play: "Both debates are very much on-going and at this point there is little consensus as to whether normativism holds for either meaning or content." [S]

The argument for normativity is short. Boghossian (1989): if "green" means green, then it "applies correctly only to green objects", and that "implies … a whole set of normative truths about my behavior with that expression" (§2.1.1). The entry calls this "the simple argument". [S]

The reply: opponents "do not challenge" that meaningful expressions have correctness conditions, "which, again, seems trivially true. Rather, they deny that [it] has normative consequences just by itself. The crucial claim here is that 'correct' can be used both normatively and non-normatively". On the non-normative reading, correctness conditions give "only a way of categorizing applications of 'green' into two basic kinds (the true and the false, for instance)". "The notion of semantic correctness is non-normative in just this sense: That an application of e is correct, does not entail that it ought to be made". The entry lists Fodor, Horwich, Glüer, Wikforss, Dretske and Hattiangadi 2006 for this side. [S]

On the bearing for naturalism (§4): "many normativists about meaning/content hold that the essential normativity of meaning/content makes at least (fully) reductive naturalism untenable." The authors' own summary: "it seems fair to say that at this point in time, the case from normativism against reductive naturalism about meaning/content has not yet been fully made." They add, after Hattiangadi, that the normativist's case "ends up being hostage to whatever controversial assumptions" the arguments of Hume and Moore need. [S]

So the answer to the brief's question is: it is not widely agreed that semantic correctness is genuinely normative. The entry's authors are themselves on the anti-normativist side, and that should be weighed in reading their summary. [S for the state of play; the caution is I]

## 9. Naturalism's self-sufficiency

One paragraph each. The remarks on the chess engine are all mine. [I]

**Sellars.** Read through SEP only. To call a state one of knowing is to place it "in the logical space of reasons", not to describe it empirically; and the idea that epistemic facts can be analysed "without remainder" into non-epistemic ones is "a mistake of a piece with the so-called 'naturalistic fallacy' in ethics" (*EPM* §36 and §5, as quoted in SEP). [S] Sellars was otherwise a scientific realist, and the tradition divides over which half to keep. [S: SEP mentions the left and right readings] On the engine: to say that its estimate is *about* the position's worth and can be *wrong* is to place it in the space of reasons; a description of the search, however complete, does not do that. Whether the engine is itself in that space, or only placed there by us, is the question the site has left open.

**McDowell.** Not read; no open source was reached, and what follows is recalled. *Mind and World* (1994) holds that the space of reasons is sui generis and yet not supernatural: responsiveness to reasons belongs to our "second nature", acquired by upbringing, and a naturalism that equates nature with the realm of law is too narrow. He names the two errors "bald naturalism" and "rampant platonism". [recalled; unverified] This is the nearest published position to "anti-naturalist and anti-Platonist" as a pair of exclusions. On the engine: it has no second nature, so its states are not in the space of reasons, and its "estimate" is ours. McDowell's standard critics say that "second nature" names the reconciliation without giving it. [recalled]

**Price.** Read through [Willem deVries's review](https://ndpr.nd.edu/reviews/naturalism-without-mirrors/) of *Naturalism without Mirrors* (NDPR 2011.09.11). Price calls the hard cases "placement problems": morality, modality, meaning and the mental, and by extension mathematics. They arise, he says, only for "object naturalism", the view that "The object of each kind of talk is an aspect of the world-as-studied-by-science, or else nothing at all" (p. 186). His "subject naturalism" asks instead what creatures like us do with such talk, and his "Priority Thesis" puts it first. The result is "a global expressivism combined with functional pluralism". [S] Price is the foil: he keeps naturalism self-sufficient by denying that truth-talk in these domains answers to anything. On the engine: there is no fact of the position's worth for the estimate to answer to; there is the practice of chess talk and the uses it serves. That gives up `before-the-search-settles.md`'s "mathematical facts that are already decided".

**The Canberra plan.** Not read. The review of *Naturalism and Normativity* cites Jackson for the programme of "eliminating or locating" normative features. [S] On the engine: the position's worth is located, by analysis, in facts about the game tree, and those are either abstract, which reopens the question about mathematics, or they are facts about possible play, which are modal.

**Liberal naturalism.** Read through [Benedict Smith's review](https://ndpr.nd.edu/reviews/naturalism-and-normativity/) of De Caro and Macarthur (eds.), *Naturalism and Normativity* (NDPR 2011.02.22): "a central tenet is that there is more to what is natural, and more to how we can investigate it, than Scientific Naturalism could allow", including ways of understanding that are "non-scientific yet non-supernatural". It "is not a precise doctrine". [S] This is the label under which a non-naturalist about norms can decline to be called anti-naturalist. On the engine it says nothing definite.

**SEP on the general bind.** [SEP, "Naturalism"](https://plato.stanford.edu/entries/naturalism/) §1.8, on mathematics: "So we seem required to choose between non-naturalist realism about non-spatiotemporal mathematical entities or naturalist irrealism." [S] The author's line refuses both horns. The entry does not consider truth-value realism without objects, which is the position that refuses them. [I]

## 10. Against the site's positions

Everything in this section is my reading. [I] It lays out options and collisions and recommends nothing.

### (a) Options for "signs", and where a model trained on human text falls

The published constraints are items 1–9 of section 2, and from the idea file: vehicles are real; content can be indeterminate; mentality does not depend on history; "may be externalists about reference"; a preference for present-tense conditions.

**Option 1. Role only.** A sign's meaning is what it does among the system's other contents and signs. This is the sense already published (item 1). A model has meaning in this sense to the degree that its internal roles are what Piantadosi and Hill say they are. The option says nothing about reference, as the site itself notes. It cannot be the whole of the second layer, since Twin Earth shows that role does not fix reference, and the site accepts Twin Earth for water (item 3).

**Option 2. Historical inheritance.** A token refers because of the chain it continues or the selection that shaped it. The model's words refer by inheritance (Mandelkern and Linzen; Koch), or its states do by training history (Cappelen and Dever; Mollo and Millière). This is the best-developed positive view and the one the author is least inclined to. It does not contradict "whether a state is mental does not depend on its history", because that sentence is about mentality and the site allows externalism about reference. It does bring Swampman back for signs. It also meets Lederman and Mahowald's point: inheritance gives derivative meaning, the kind a photocopy has, and the idea file wants an account of intrinsic against derived aboutness.

**Option 3. Present-tense deference.** A token refers through the speaker's present standing in a practice: a disposition to accept correction (Burge), membership in a collective body whose state fixes extension (Putnam), being party to a convention of truthfulness and trust (Lewis). The texts support reading all three in the present tense (section 3). Where a model falls depends on whether it has the attitudes each requires. Lewis's convention needs beliefs and preferences about others. Burge's needs a disposition to revise under correction. A model with fixed weights can be corrected within a conversation and not beyond it. Correction during training is a history of selection, which is option 2 again. So the present-tense option sends the question straight back to the first layer: does the model have the attitudes? Published sentence strained: none. Published sentence it would use: "to avow something is to mean it" (item 4).

Option 3 splits in two, after Putnam. Deference to experts is social. Deference to the nature of the samples is indexical. The Mary essay uses the second (item 3). For a model the second needs an answer to "which samples are its samples", and a model has no "here" of its own unless it borrows the community's.

**Option 4. A normative practice.** A token means what it does through its place in the giving and asking for reasons, where speakers undertake commitments and keep score on one another (Brandom). Whether a model falls under it is disputed on exactly the point of undertaking (Gubelmann yes, Fenoglio no, Arai and Tsugawa yes with a consensus theory of truth that Brandom rejects). This option collides with the site in two places. Brandom's practice is essentially between scorekeepers, and the site's one published mark of aboutness is internal: "the system itself can overrule the state" (item 2). And Brandom holds that the norms do not reduce ("norms all the way down"), which would put the second layer on the non-natural side (see (c)).

**Option 5. Communicative intent.** A token means something only as used by a speaker with an intent (Bender and Koller, after Grice). The model's words mean nothing unless it has intents. This is option 3's dependence on attitudes stated as the whole theory.

**Across the options.** Grindrod's cut suggests a way of holding two at once: a word-type has its meaning in the public language by options 2–4, and a model can be a consumer of it cheaply; whether the model *means* it is a further question about the model. The site's sentence about the chatbot (item 4) already draws that line. What the idea file asks for, an account that sorts "a chess engine's tables and a language model without special pleading", is not supplied by any paper I read. Fenoglio's exclusion is by position and admits no evidence. Lederman and Mahowald's novel-reference test is the one behavioural criterion on offer.

### (b) Options for truths that are objective, not generated and not Platonic

Each with its standard objection and the published sentence it strains.

**B1. Bare truth-value realism.** Mathematical statements have objective truth values; nothing is said about what gives them. Objection: this states the position and does not hold it; and Field's challenge applies in full, since reliability about truths independent of us is unexplained. Strains: nothing. It is what item 12 already says ("It obtains absolutely"). It leaves "What makes them hold is for another essay" unanswered.

**B2. The modal option (Putnam 1967, Hellman).** Arithmetic truths are necessities about whatever would satisfy the axioms, with a primitive possibility that something could. Objection: primitive modality needs an epistemology as badly as objects do. Strains, directly: "To make modality primitive is to put the description where the thing described should be", and the ruled-out item "Brute necessities" (item 16). The memory note already records that "no brute necessity" is to be scoped to what occurs, but the published sentences are not scoped. On the site's account modal facts are constructed from a lower level under a typing. A mathematical possibility that nothing could generate (item 15) has no lower level. So B2 needs a second, unconstructed modality, and the essay would have to say why that one is allowed.

**B3. Axiomatic realism (Tait).** Truth is objective because the grounds for it, proof from axioms, are objective; there is no external criterion. Objection: for a sentence the axioms do not settle there is "no issue of truth" before a new axiom is adopted. Strains: item 18, where an essay treats a universal statement with every instance provable as a truth "that the axioms leave open"; and the idea file's "truths outrun the proofs that occur", in its strong reading. It fits a weak reading: truths outrun the proofs that have occurred, since provable is not proved.

**B4. Truth as provability in principle (Martin-Löf, Prawitz, Dummett).** A proof is an act; a proposition is true if it can be proved. Objection: classical bivalence goes, or else "can" must be idealised beyond any system, at which point it is B2 with a subject added. Strains: "To describe a structure is not to show that it can be generated" (item 15) and the settled position that mathematics is not to be explained as construction. It fits the author's account of proof better than any other option, and item 14's "Both proceed by constructing things" leans toward it.

**B5. Conceptual structuralism (Feferman).** Mathematical objects are shared conceptions; objectivity is intersubjective stability; some questions are definite and some are not. Objection: it makes mathematical truth a kind of social fact. Strains: "It obtains absolutely, without reference to any particular location in any generated world" (item 12), and the non-naturalism itself. It is the modest naturalist reading. It does supply a graded notion of definiteness, which the logical-uncertainty essay could use.

**B6. Relaxed or quietist realism (Scanlon, Parfit, Dworkin, Putnam 2004).** Truths in a domain are settled by the domain's own standards; there are no truth-makers. Objections: Russell's dilemma (standards fix truth, or only justified belief); van Roojen's (nothing is left but the content of a thought); McPherson's (the metaphysical question is moved, not silenced). Against Field and Street it does well only on the reading where standards fix truth, and that reading sits badly with "discovered, not constructed" and "improved tracking. The normative structure was always there." (items 22, 23). "Tracking" is the word Street's argument is built to attack.

**B7. Pluralism (Hamkins; Clarke-Doane as reported).** Each coherent concept has its truths. Objection: determinacy is lost, for Hamkins even in arithmetic; and Hamkins's version multiplies universes, which is more Platonism, not less. Strains: "mathematical facts that are already decided" (item 18), unless restricted to facts fixed by given rules.

**B8. Truth as what observers of our kind sample (Wolfram).** Strains: the non-naturalism outright, and the author's correction that a proof does not occur as a generation. It is the view the label must rule out, and it is stated in a text the site otherwise builds on.

**The site's own published answer to the reliability challenge** is in item 22: access to normative structure comes "through the same cognitive processes that give it access to mathematical and logical structure." This answers Carlsmith's question about ethics by pointing to mathematics. It does not answer Field's question about mathematics. Read with "not beyond Nature" and "constitutively grounded in computation", it answers by making the truths natural, which the author has asked to be read weakly.

**A partial answer the site already has and has not claimed.** `before-the-search-settles.md` explains how a system is reliable about facts "determined by the rules": it runs the rules, and "Its check was internal and independent of its beliefs." For truths that a computation can reach, reliability is explained by the system's instantiating the rules, with no contact with abstract objects. That is an answer to Field for one class of truths. It stops where proof search stops. For a universal statement whose every instance checks, the same essay says the method cannot get there. So the site's material divides mathematical truths into those for which the reliability challenge is met by computation and those for which it is not, and "truths outrun the proofs that occur" is about the second class. Whether the second class has determinate truth values is exactly what Tait, Feferman and Hamkins dispute.

**Normative truth.** "The mathematics of indexicality" (item 20) inherits whichever option is chosen for mathematics, plus one more question: why truths of that mathematics give reasons. The memory note records this as open. Scanlon's sentence that normative and mathematical truths are discovered "simply by thinking about these subjects in the right way" is the same wager as item 22, and Russell's review shows where it is pressed.

### (c) Does "correctness as the hinge" survive the normativity-of-meaning debate?

It survives, but as two different hinges, and the debate decides which.

The site uses "correct" in two ways already. In `the-given-and-the-found.md` a correctness condition is "what makes an answer right", "a fact about the *task*" (item 10). That is the sorting sense. In `fix-the-language-of-mechanics.md` the third sense of "what a thing is for" is "whether what was done is right", and a structural account of someone's standards "does not show that the judgment is correct" (item 6). That is closer to the normative sense.

*If semantic correctness is only the sorting sense* (Glüer, Wikforss, Hattiangadi), then a state's or a sign's being correct is its being true, and nothing prescriptive follows. For contents about what occurs, being true is a fact about what occurs, and it reduces. The first two layers are then naturalist through and through. The hinge to the non-natural is not correctness as such. It is truth, and only where the content is mathematical or normative. On this reading the chess engine's estimate is about a mathematical fact, and its correctness is non-natural only because that fact is. This is the *non-naturalist* reading in Claude's gloss: the account of what occurs is self-sufficient, and some truths lie outside it.

*If semantic correctness is genuinely normative* (Boghossian, Brandom, the Sellarsian tradition), then for any content at all, to mean something is to be subject to an ought. Meaning is then on the non-natural side from the start, including the meaning of "the floor is slippery". The first two layers are not naturalist. This is the *anti-naturalist* reading: fit and aboutness answer to something that does not occur.

So the choice between the two labels, which the author left open on 8 December, coincides with a choice in a debate that SEP describes as having "little consensus". The essay cannot use "correctness" as a neutral hinge without saying which sense it means.

Two published sentences bear on the choice. Item 21 calls epistemology "the bridge case that demonstrates normative realism", on the ground that good and bad epistemic practice differ really. That treats the correctness of belief-forming as normative in the full sense, which leans to the second reading. Item 6 says a role "reduces as the cart's detecting does" and a held standard is something the system has, while correctness is a third thing. That keeps roles and standards natural and puts only correctness outside, which is compatible with either reading.

Brandom's regress (section 3) is a separate threat to the phrase "a practice of correction". A pattern of corrections fixes a content only if the corrections can themselves be right. The site has posed this in its own words: "Can a system's corrections settle what its states are about, or do they take it for granted?" Brandom's answer is that they cannot settle it in non-normative terms. An answer in present-tense, dispositional terms would have to meet his gerrymandering argument at the level of the correcting dispositions.

### (d) How far the operational/denotational analogy carries

**What maps.** The pair gives a clean case of two accounts of the same language, one by rules that say what comes from what and one by a structure given at once, with theorems that say when they agree. Soundness, adequacy and full abstraction are a ready vocabulary for "maps that must carry over", graded by strength. `presumed-normal.md` already has the same shape in a logic: derivability at a stage, a semantics, and a completeness theorem between final derivability and the semantics (item 11).

**Where it breaks, first.** Both semantics are descriptions. In Lewis's terms both are "abstract semantic systems"; neither is the "psychological and sociological facts" in virtue of which a system is in use. Turner says the same from inside the field: under either semantics a program is "a mathematical theory". An operational semantics is a set of rules that defines a relation. It generates nothing. What generates is a machine running. The site has the sentence for this: "The generation can be described too, and the description is one more structure: a record of what came from what. The world is not the record." By that sentence an operational semantics is a record. So the anchor, taken literally, places production against description inside description.

The place in computer science where production meets description is implementation: the relation between a running machine and either semantics. That is Rapaport's and Turner's topic, and it is where Putnam's triviality argument lives. The sibling pass on interpretation covers it.

**Where it still carries, in a weaker form.** Operational and denotational semantics differ as two *kinds* of description that the site already distinguishes: a description of a generation, step by step, and a description of a structure "given all at once". The adequacy theorems relate these two kinds. That is a real instance of the distinction between generation structure and structure as a description gives it, which the author drew on 8 December. It is not an instance of production against description.

**What full abstraction shows about direction.** In the PCF story the denotational model is judged by the operational notion: a model is fully abstract when it distinguishes exactly what program contexts distinguish, and the game model reaches that by "quotienting" by what cannot be told apart. Loader's result says that this quotient has no effective presentation. In Turner's phrase, the operational side holds "correctness jurisdiction" there. In the Scott–Strachey use the direction is the other way: the denotational semantics is the specification and an implementation answers to it. [recalled for the second sentence] So the pair does not come with a fixed direction of governance. The analogy can illustrate the question "which side answers to which" and cannot settle it.

**One thing it offers the third layer.** Adequacy says that a program denotes the bottom element exactly when it never terminates. Termination is something a run shows by occurring. Non-termination is shown by no stage of any run. The denotational semantics states it as a plain fact about the program. So the pair contains, in the author's own field, a worked case of a truth about what a generation does that no occurrence within the generation establishes, tied by theorem to the generating rules. It is the same division as in (b): what running the rules can reach and what it cannot. That is the part of the anchor that bears on "truths outrun the proofs that occur". It does not tell us what makes the non-termination fact hold beyond the rules themselves, and a critic in Tait's position would say the rules are all there is to it.

**Where it breaks, second.** A programming language is given by its definition. Someone laid the semantics down, and "the language" is whatever the definition says. For a natural language and for a mind nothing is laid down, and the metasemantic question is the whole question. The anchor has nothing to say there. Girard and Martin-Löf, who do treat meaning operationally in general, pay for it with a view of truth the author rejects, or, in Girard's case, with objectivity affirmed and unexplained.

## 11. Corrections to the reading list

1. **Kreisel's dictum.** The quotable sentence is Dummett's paraphrase. SEP gives Dummett 1978, p. xxxviii, and Kreisel 1958, p. 138, note 1, and says the original is "rather less memorable". Neither was checked at first hand.
2. **"Objectivity without objects"** is the title of Lecture 3 of Putnam's *Ethics without Ontology* (2004). The idea file uses it unattributed.
3. **Tait.** The brief guessed "likely very close to the author's line". On the 2001 paper he rejects an external realm and ties truth to proof: "provability is the criterion for truth". He is close on anti-Platonism and opposed on truths that outrun proof. The 1986 paper was not read; Tait's own page lists only the 2001 paper, and his site is now reachable only through the web archive. One search result gave the 1986 pages as 341–408; I recall 341–370. Check before citing.
4. **Arai and Tsugawa.** The current title (v2, June 2025) is "Do Large Language Models Advocate for Inferentialism?". The title in the brief was that of v1.
5. **Ostertag.** The paper is "Language Models and Externalism: A Reply to Mandelkern and Linzen", *Computational Linguistics* 51(2), 2025. A search for a paper titled "…Some negative results" found nothing.
6. **Cappelen and Dever 2021** is about machine-learning systems in general, with a credit-scoring network as the running case. It predates the current models. Their 2025 book is now titled *Recognizing Artificial Minds*.
7. **Mollo and Millière** is forthcoming in *Philosophy and the Mind Sciences* (v3, December 2025).
8. **Speaks's SEP entry** uses "semantic theory" and "metasemantic theory", with "foundational theories of meaning" as a synonym, and credits the distinction to Lewis 1970, p. 19.
9. **Parfit's label** changed from Non-Metaphysical Cognitivism (volume two) to Non-Realist Cognitivism (volume three).
10. **Loader's result** is cited by Abramsky and colleagues as 1996 ("to appear"); the journal publication is 2001.
11. **Hamkins's multiverse** is not an anti-Platonist option. It is a realism about many universes.
12. **SEP "Moral Non-Naturalism"** does not cover quietism, Scanlon or Dworkin. The literature on relaxed realism has to be reached another way.
13. **New since the brief:** Fenoglio 2026 (a Brandomian no); Koch 2025 with Green's reply; Baggio and Murphy 2024; Gubelmann 2024; Cappelen and Deutsch, "Reference without Deference".

## 12. Not found or not read

**Refused automated download.** PhilArchive and PhilPapers (Jackman; McPherson; Berry's review of Clarke-Doane; Reinikainen on Brandom), the OUP site, the Michigan journals (*Ergo*, *Philosophers' Imprint*), ScienceDirect (Loader). Cappelen's site returned a web page in place of the PDF. Tait's home page is gone from the live web. The FOM list archive returned errors for both posts sought (Tait 1998, Friedman 2022). Two NDPR addresses I guessed do not exist (*Ethics without Ontology*; *Articulating Reasons*; *Naturalism in Question*). The IEP page for McDowell returned no content.

**Paywalled or not online, not read.** Wittgenstein; Sellars; Burge, "Individualism and the Mental"; Kripke, *Naming and Necessity* and the book on rules; Brandom, *Articulating Reasons*; Lewis, "General Semantics" (one sentence via SEP); Montague; Stalnaker; Dummett; Prawitz; Kreisel 1958; Putnam 1967 and 2004; Hellman; Benacerraf 1973; Field; Parsons; Clarke-Doane; Tait 1986; Parfit; Scanlon; Dworkin; Kramer; Skorupski; Nagel; Enoch; Street 2006; Boghossian; Hattiangadi 2006; McDowell; Price in the original; De Caro and Macarthur in the original; Winskel, Gunter, Pierce; Hyland and Ong; Nickau; Turner, Rapaport and White in the original.

**Downloaded and read only in part.** Brandom, *Making It Explicit* (pp. 34–46, 469–471, 592–601 of about 740). Cappelen and Dever, both books. Mollo and Millière (§7 unread). Millière and Buckner (Part I in one passage; Part II not at all). Lederman and Mahowald (§4–5 skimmed). Wolfram (abstract and §20 of a very long text). Hamkins (abstract and two passages). Plotkin (abstract and introduction; the scan's OCR is poor and no proof was followed). Girard (§1–2 of five sections). Martin-Löf (second lecture; the third, on the logical constants, unread). Abstracts only: Havlík, Lyre, Koch beyond §1, Baggio and Murphy beyond page 1.

**Not found.** A published statement of the operational/denotational pair as production against description. A published view that joins an act account of proof to truth beyond possible proof. Peer-reviewed criticism of Wolfram's metamathematics essay. Any paper that gives a criterion sorting a chess engine's tables from a language model on intrinsic against derived aboutness.

**Recalled and unverified, flagged in the text.** McDowell's position; Dworkin and Kramer; the textbook definitions in section 6; the Scott–Strachey direction of governance; Moschovakis, Sundholm, Azzouni and Prawitz as leads; Stalnaker's wording.
