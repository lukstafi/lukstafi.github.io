Citation and fact check for the philosophy, psychology, IIT and immunology claims of the response essay to Michał (working title *Is the Chess Engine Minded?*).
Date: 6 December 2026. Every claim was looked up on the web; nothing below rests on recall alone, and gaps are marked.

Note on location: this file was requested at `notes/research/` in the base checkout; a session hook refused writes outside the worktree, so it was written to the same relative path in the worktree `reaction-essay-michal-e04541`.

Verdicts: CONFIRMED / CORRECT WITH CHANGES / WRONG / COULD NOT VERIFY.

How the checks were made: bibliographic data (title, authors, venue, volume, pages, DOI) came from the Crossref API for every item that has a DOI. Abstracts came from PubMed, Europe PMC, OpenAlex or the publisher. Where a full text was openly reachable I read the passage itself (Fodor and Pylyshyn 1988, Camp 2007, Quilty-Dunn et al. 2023, Simon 1962, Rankin et al. 2009, Daw et al. 2011, Oizumi et al. 2014, Mesin et al. 2016, the BBS treatment of Fodor 1983, Clapp and Duhau 2011 for the Evans quotations). Books that are not online (Evans 1982, Marr 1982, Fodor 1983, Carruthers 2019) were checked through publisher abstracts, tables of contents and quotations in secondary literature; this is said at each place.

Summary of what needs attention (no claim is flatly wrong):

- 2 (Evans): the "a is F, b is G" wording is the standard gloss, not Evans's own sentence. Section is 4.3.
- 4 (Quilty-Dunn et al.): the list is right; the sixth label is "abstract content" in the abstract and "Abstract conceptual content" in the body.
- 8 (Adams and Dickinson): attribution right; "away from the lever" could not be verified.
- 12 (pea plants): the paper says "high", not "adequate".
- 16 (chemotaxis): the two papers showed different things, and neither showed an unrestricted Weber's law.
- 17 (Marr): Marr's own names are "computational theory", "representation and algorithm", "hardware implementation".
- 19 (Fodor): Fodor spells it "Quineian".
- 20 (IIT, Aaronson): the paper says a feed-forward system "cannot form a complex" rather than printing "Φ = 0"; Aaronson's own examples are expander graphs and a Vandermonde matrix, and the 2D grid belongs to the follow-up exchange with Tononi.
- 21 (V(D)J): light chains have no D segment.

---

## 1. Fodor and Pylyshyn 1988: the two claims that define the Classical view

**Verdict: CONFIRMED.**

Citation: Jerry A. Fodor and Zenon W. Pylyshyn, "Connectionism and cognitive architecture: A critical analysis", *Cognition* 28(1–2), 1988, pp. 3–71. DOI: <https://doi.org/10.1016/0010-0277(88)90031-5>.

The text (section 2), read in a full-text transcription:

- "underlying the disagreements about details are two architectural differences between the theories"
- Heading of the first: "Combinatorial syntax and semantics for mental representations." Body: Classical theories "take mental representations to have a combinatorial syntax and semantics, in which (a) there is a distinction between structurally atomic and structurally molecular representations; (b) structurally molecular representations have syntactic constituents that are themselves either structurally molecular or are structurally atomic; and (c) the semantic content of a (molecular) representation is a function of the semantic contents of its syntactic parts, together with its constituent structure."
- Heading of the second: "Structure sensitivity of processes." Body: "the principles by which mental states are transformed, or by which an input selects the corresponding output, are defined over structural properties of mental representations."
- "We take (1) and (2) as the claims that define Classical models".

(The transcription I read prints the first heading with "form" for "for"; this looks like a typing slip in that copy, so check the heading against the journal page before quoting it. The body sentence is unaffected.)

Arguments: Part 3 is headed "The need for Symbol Systems: Productivity, Systematicity, Compositionality and Inferential Coherence", with subsections "Productivity of Thought", "Systematicity of cognitive representation", "Compositionality of representations", "The systematicity of inference". So "they argue from productivity and systematicity" is right, and the full list has four items. They also decline to rest the case on productivity: "we propose to view the status of productivity arguments for Classical architectures as moot". They turn to the systematicity argument, which "doesn't require the idealization to unbounded competence."

Sources:
- Crossref record for the DOI above.
- Full-text transcription: <https://pages.ucsd.edu/~msereno/_170_2003/fodor-pylyshyn.pdf>

## 2. Evans, the Generality Constraint

**Verdict: CORRECT WITH CHANGES (attribution of the wording; section confirmed).**

Citation: Gareth Evans, *The Varieties of Reference*, ed. John McDowell, Oxford: Clarendon Press / Oxford University Press, 1982. The constraint is in **section 4.3, "The Generality Constraint"**, in chapter 4, "Russell's Principle" (Part Two: Thought). The table of contents reads: 4.1 Its meaning and importance; 4.2 Verificationism and ideal verificationism; 4.3 The Generality Constraint; 4.4 The fundamental level of thought. The passages quoted in the literature fall on pp. 100–104.

Evans's own wording (as quoted, with page numbers, by Clapp and Duhau 2011):

- p. 100: "there is one fundamental constraint that must be observed in our reflections: I shall call it 'The Generality Constraint'."
- p. 104: "if a subject can be credited with the thought that *a* is *F*, then he must have the conceptual resources for entertaining the thought that *a* is *G*, for every property of being *G* of which he has a conception."
- p. 104, fn. 21: "We thus see the thought that *a* is *F* as lying at the intersection of two series of thoughts: on the one hand, the series of thoughts that *a* is *F*, that *b* is *F*, that *c* is *F*, ... and, on the other hand, the series of thoughts *a* is *F*, that *a* is *G*, that *a* is *H*, ..."

The form in the claim ("a thinker who can think that a is F and that b is G must be able to think that a is G and that b is F") is the standard two-way gloss. Clapp and Duhau quote it from Richard Heck (2007, pp. 121–122): "A thinker who is capable of entertaining the thought that a is F and is also capable of entertaining the thought that b is G will typically also be capable of entertaining the thoughts that a is G and that b is F." It is faithful to Evans (the footnote covers recombination on the subject side too), but it should not be put in quotation marks as Evans's sentence.

Suggested wording: "Evans's Generality Constraint (*The Varieties of Reference*, §4.3): a thinker who can think that *a* is *F* must be able to think that *a* is *G* for every property *G* he has a conception of, and likewise that *b* is *F* for every object *b* he can think of."

I did not see the book's pages directly; the quotations and page numbers are from Clapp and Duhau, and the section number from a scanned table of contents surfaced by search and from Rick Grush's chapter guide.

Sources:
- Lenny Clapp and Laura Duhau, "Varieties of the Generality Constraint", *Manuscrito* 2011: <https://www.scielo.br/j/man/a/fS68S4ZzZGFvhZpfsCbNThB/?lang=en> (PDF read: <https://www.niu.edu/lennyclapp/pdf/Varieties%20of%20the%20Generality%20Constraint.pdf>)
- Rick Grush, *Understanding Evans* (guide to the book, chapter 4): <https://philarchive.org/archive/GRUUE>

## 3. Camp 2007 and Camp 2009

**Verdict: CONFIRMED (titles, venues, years; one-line claims accurate, with a wording note).**

**Camp 2007.** Elisabeth Camp, "Thinking with Maps", *Philosophical Perspectives* 21(1), 2007, pp. 145–182. DOI: <https://doi.org/10.1111/j.1520-8583.2007.00124.x>.

From the text:

- "both sentential and cartographic systems employ recurrent constituents combined according to systematic rules, but ... their compositional principles differ significantly. This demonstrates that maps aren't just languages written in a funny notation"
- "there are non-linguistic combinatorial representational systems."
- "Cartographic systems are sufficiently systematic to satisfy the basic requirements of representation and reasoning that motivate the arguments for Weak-LOT. And because they employ a different combinatorial principle than sentences, they demonstrate the falsity of Strong-LOT."
- Maps deploy "the basic combinatorial principle of spatial isomorphism".

So "a representational format with a compositional semantics that is not sentential" is accurate. Camp's own contrast is between two combinatorial principles, predication for sentences and spatial isomorphism for maps; "not predicative" is a fair paraphrase (she argues a map cannot take on icons with predicative force without becoming a different system), though the slogan "maps are not predicative/propositional" is more exactly the thesis of her later "Why Maps Are Not Propositional" and of Rescorla's "Predication and cartographic representation". She also notes the cost: maps' "use of direct spatial isomorphism" is "ultimately also the source of their representational weakness".

**Camp 2009.** Elisabeth Camp, "Putting Thoughts to Work: Concepts, Systematicity, and Stimulus-Independence", *Philosophy and Phenomenological Research* 78(2), 2009, pp. 275–311. DOI: <https://doi.org/10.1111/j.1933-1592.2009.00245.x>.

Abstract: "it is necessary and sufficient for conceptual thought that a thinker be able to entertain many of the potential thoughts produced by recombining her representational abilities apart from a direct confrontation with the states of affairs being represented."

One-line claim: conceptual thought requires systematic recombination that is also stimulus-independent; full generality is not required ("many of the potential thoughts").

Sources:
- Crossref records for both DOIs; abstract of the 2009 paper via OpenAlex.
- Full text of the 2007 paper read at <https://notebook.colinmclear.net/ox-hugo/camp2007_thinking_with_maps.pdf> (the author's copy is at <https://www.sas.upenn.edu/~campe/Papers/CampMapThought.pdf>).

## 4. Quilty-Dunn, Porot and Mandelbaum 2023: six properties

**Verdict: CONFIRMED (one label differs between abstract and body).**

Citation: Jake Quilty-Dunn, Nicolas Porot and Eric Mandelbaum, "The best game in town: The reemergence of the language-of-thought hypothesis across the cognitive sciences", *Behavioral and Brain Sciences* 46, 2023, e261 (published online 6 December 2022). DOI: <https://doi.org/10.1017/S0140525X22002849>.

Abstract: "(i) discrete constituents; (ii) role-filler independence; (iii) predicate–argument structure; (iv) logical operators; (v) inferential promiscuity; and (vi) abstract content. These properties cluster together throughout cognitive science."

Body (section 2), exact headings: "Property 1: Discrete constituents." "Property 2: Role-filler independence." "Property 3: Predicate-argument structure." "Property 4: Logical operators." "Property 5: Inferential promiscuity." "Property 6: Abstract conceptual content."

So the list in the claim matches the body exactly. Worth knowing for the essay: the authors do not treat the six as jointly necessary. "Many, perhaps all, of these properties are not necessary for a representational scheme to count as a LoT, and some may be shared with other formats. We regard these properties as (somewhat) independent axes on which a format can be assessed for how LoT-like it is. If LoT is a natural kind, then these properties should cluster together homeostatically".

Sources:
- Publisher page: <https://www.cambridge.org/core/journals/behavioral-and-brain-sciences/article/best-game-in-town-the-reemergence-of-the-languageofthought-hypothesis-across-the-cognitive-sciences/76F46784C6C07FF52FF45B934D6D3542>
- Accepted manuscript read for the body text: <https://philosophersannual.org/42articles/quiltydunnetal-thebest.pdf>

## 5. Carruthers 2009: invertebrate concepts and the generality constraint

**Verdict: CONFIRMED.**

Citation: Peter Carruthers, "Invertebrate concepts confront the generality constraint (and win)", in Robert W. Lurz (ed.), *The Philosophy of Animal Minds*, Cambridge: Cambridge University Press, 2009, chapter 5, pp. 89–107. DOI: <https://doi.org/10.1017/CBO9780511819001.006>.

Publisher's summary: "This chapter defends the claim that invertebrates possess concepts" against the generality constraint "first proposed by Evans (1982)". "A number of different versions of that constraint are distinguished. Some are ill-motivated. Those that aren't are not only consistent with but support the claim that invertebrates possess genuine concepts".

The weak/strong terminology and the bees: Clapp and Duhau (2011) report that Carruthers argues a strong reading would "very likely require us to deny thoughts and concepts to most if not all non-human animals" (2009, p. 94), gives the bee example (a bee that can think there is nectar 200 metres north of the hive, and that the brood chamber is above it, may be unable to think there is nectar 200 metres north of the brood chamber), and that he "rejects the 'Strong GC' in favor of what he calls the 'Weak GC'" (terms at 2009, p. 96). The chapter's opening example is the Australian digger wasp.

So "argues that bees and other invertebrates have concepts satisfying a suitably weakened generality constraint" is accurate. A slightly closer wording: he argues that only a weak version of the constraint is well motivated, and that invertebrates satisfy it.

I did not read the chapter itself; the summary is the publisher's and the details are from Clapp and Duhau.

Sources:
- <https://doi.org/10.1017/CBO9780511819001.006>
- Clapp and Duhau 2011 (as in claim 2).

## 6. Rescorla and Wagner 1972

**Verdict: CONFIRMED.**

Citation: Robert A. Rescorla and Allan R. Wagner, "A theory of Pavlovian conditioning: Variations in the effectiveness of reinforcement and nonreinforcement", in Abraham H. Black and William F. Prokasy (eds.), *Classical Conditioning II: Current Research and Theory*, New York: Appleton-Century-Crofts, 1972, pp. 64–99. No DOI.

The rule as usually written: ΔV_X = α_X β (λ − V_tot), where V_tot is the summed associative strength of all stimuli present on the trial, α the salience of the stimulus, β the rate parameter of the US, and λ the maximum conditioning the US supports. "In proportion to the difference between the outcome and the summed prediction" is accurate; ΣV in the claim is V_tot.

(One R package vignette prints the pages as 64–69; two bibliographic records and the standard citation give 64–99.)

Sources:
- <https://en.wikipedia.org/wiki/Rescorla%E2%80%93Wagner_model> (equation and reference)
- Scan of the chapter: <https://about.illinoisstate.edu/vfdouga/files/2021/01/RescorlaWagner.1972.pdf>

## 7. Tolman and Honzik 1930; Tolman 1948

**Verdict: CONFIRMED.**

Citations:
- Edward C. Tolman and Charles H. Honzik, "Introduction and removal of reward, and maze performance in rats", *University of California Publications in Psychology* 4, 1930, pp. 257–275. No DOI.
- Edward C. Tolman, "Cognitive maps in rats and men", *Psychological Review* 55(4), 1948, pp. 189–208. DOI: <https://doi.org/10.1037/h0061626>.

Design, as given in a teaching handout that reproduces the figure: three groups, HR ("Hungry and Rewarded"), HNR ("Hungry and Not Rewarded") and HNR-R ("Hungry and Not rewarded then Reward at Day 11"), run for about 22 days. In the figure the HNR-R curve drops sharply after day 11 to the level of the always-rewarded group, and slightly below it. Textbook summaries say the delayed group performed as well as the always-rewarded group from day 12 on. The wording in the claim is accurate.

Caution for the essay: Robert Jensen, "Behaviorism, latent learning, and cognitive maps: Needed revisions in introductory psychology textbooks", *The Behavior Analyst* 29(2), 2006, pp. 187–209 (DOI <https://doi.org/10.1007/BF03392130>) argues that textbooks overstate what the study shows about reinforcement being unnecessary for learning. The plain description of the result is not in dispute.

I did not read the 1930 paper itself.

Sources:
- Handout with the citation and figure: <https://pigeon.psy.tufts.edu/psych26/handouts/Discovery%20of%20the%20Learning-Performance%20Distinction.pdf>
- Crossref record for Tolman 1948.

## 8. Adams and Dickinson 1981; Adams 1982

**Verdict: CONFIRMED (who showed what), with one detail COULD NOT VERIFY ("away from the lever").**

Citations:
- Christopher D. Adams and Anthony Dickinson, "Instrumental responding following reinforcer devaluation", *The Quarterly Journal of Experimental Psychology Section B* 33(2b), 1981, pp. 109–121. DOI: <https://doi.org/10.1080/14640748108400816>.
- Christopher D. Adams, "Variations in the sensitivity of instrumental responding to reinforcer devaluation", *The Quarterly Journal of Experimental Psychology Section B* 34(2b), 1982, pp. 77–98. DOI: <https://doi.org/10.1080/14640748208400878>.

Adams and Dickinson 1981, abstract: hungry rats were trained to press a lever for a food reinforcer and were also given another food not contingent on pressing. "Subsequently, a food aversion was conditioned to the reinforcer for the experimental group and to the non-contingent food for the control group. In both experiments, animals with an aversion to the reinforcer responded less in an extinction test than animals with an aversion to the non-contingent food." Secondary sources add that the aversion was induced by pairing consumption with lithium chloride.

Adams 1982, abstract: "Experiment I showed successful integration following limited but not extended instrumental training." "Experiment V replicated the extended training effect seen in Experiment I, and provided evidence that this may reflect the degree of exposure to the reinforcer rather than the extent of response practice."

So the attribution in the claim is right: the devaluation effect is Adams and Dickinson 1981, and the loss of sensitivity after extended training is Adams 1982. Two notes:

- The reading of the extended-training result as a shift from goal-directed action to habit is associated with Dickinson, "Actions and habits: the development of behavioural autonomy", *Philosophical Transactions of the Royal Society B* 308(1135), 1985, pp. 67–78 (DOI <https://doi.org/10.1098/rstb.1985.0010>; citation confirmed, text not read). Adams's own abstract speaks of success or failure of "integration" and suggests exposure to the reinforcer, not response practice, is what matters.
- "Away from the lever": the abstracts do not say where the aversion was conditioned or whether the lever was present, and I found no source that describes this detail for the 1981 paper. The logic of the design (devaluation after training, test in extinction so the devalued food is never earned by pressing) is confirmed. A wording that stays within what is verified: "after training, the food was paired with illness; in a later test without food, the rats pressed less".

Sources:
- Crossref records and OpenAlex abstracts for both DOIs.
- Secondary description: "Contextual control of instrumental actions and habits": <https://pmc.ncbi.nlm.nih.gov/articles/PMC4339261/>

## 9. Daw et al. 2011: the two-step task

**Verdict: CONFIRMED.**

Citation: Nathaniel D. Daw, Samuel J. Gershman, Ben Seymour, Peter Dayan and Raymond J. Dolan, "Model-based influences on humans' choices and striatal prediction errors", *Neuron* 69(6), 2011, pp. 1204–1215. DOI: <https://doi.org/10.1016/j.neuron.2011.02.027>.

From the paper: "We designed a multistep decision task in which model-based and model-free influences on human choice behavior could be distinguished." "Subjects (n=17) completed a two-stage Markov decision task". "The logic of the task was that model-based and model-free strategies for RL predict different patterns by which reward obtained in the second stage should impact first-stage choices on subsequent trials."

The paper's own names are "multistep" and "two-stage"; "two-step task" is the name the literature settled on. The paper's finding was a mixture: choices and striatal signals reflected both kinds of prediction.

Source: full text at <https://pmc.ncbi.nlm.nih.gov/articles/PMC3077926/>

## 10. Habituation: Thompson and Spencer 1966; Rankin et al. 2009

**Verdict: CONFIRMED.**

Citations:
- Richard F. Thompson and William A. Spencer, "Habituation: A model phenomenon for the study of neuronal substrates of behavior", *Psychological Review* 73(1), 1966, pp. 16–43. DOI: <https://doi.org/10.1037/h0022681>.
- Catharine H. Rankin, Thomas Abrams, Robert J. Barry, Seema Bhatnagar, David F. Clayton, John Colombo, Gianluca Coppola, Mark A. Geyer, David L. Glanzman, Stephen Marsland, Frances K. McSweeney, Donald A. Wilson, Chun-Fang Wu and Richard F. Thompson, "Habituation revisited: An updated and revised description of the behavioral characteristics of habituation", *Neurobiology of Learning and Memory* 92(2), 2009, pp. 135–138. DOI: <https://doi.org/10.1016/j.nlm.2008.09.012>.

From Rankin et al.:

- Thompson and Spencer "presented a list of nine behavioral characteristics of habituation that appeared to be common in all organisms studied"; the 2009 paper revises the nine and adds "a tenth characteristic", on long-term habituation.
- Definition: "Habituation is defined as a behavioral response decrement that results from repeated stimulation and that does not involve sensory adaptation/sensory fatigue or motor fatigue."
- Characteristic 1, original: "Given that a particular stimulus elicits a response, repeated applications of the stimulus result in decreased response (habituation)." Revised: "Repeated application of a stimulus results in a progressive decrease in some parameter of a response to an asymptotic level."

The characteristics are stated in terms of stimulus, response, decrement, recovery and dishabituation, with no mental vocabulary. The claim is accurate.

Source: full text at <https://pmc.ncbi.nlm.nih.gov/articles/PMC2754195/>

## 11. Gagliano et al. 2014: Mimosa

**Verdict: CONFIRMED, including the duration.**

Citation: Monica Gagliano, Michael Renton, Martial Depczynski and Stefano Mancuso, "Experience teaches plants to learn faster and forget slower in environments where it matters", *Oecologia* 175(1), 2014, pp. 63–72. DOI: <https://doi.org/10.1007/s00442-013-2873-7>.

Abstract: "In *Mimosa pudica*—the sensitive plant—the defensive leaf-folding behaviour in response to repeated physical disturbance exhibits clear habituation". "Astonishingly, *Mimosa* can display the learned response even when left undisturbed in a more favourable environment for a month."

The university press release says the plants "stopped closing their leaves when they learnt that the repeated disturbance had no real damaging consequence" and remembered "for several weeks". Press coverage of the method gives a 15 cm drop along a rail onto foam and a retest after 28 days. "About a month" is the right figure; "28 days" and "15 cm" are from press accounts of the method, since the paper's body is paywalled and I did not read it.

Worth knowing: a published critique exists. Robert Biegler, "Insufficient evidence for habituation in *Mimosa pudica*. Response to Gagliano et al. (2014)", *Oecologia* 186(1), 2018, pp. 33–35. DOI: <https://doi.org/10.1007/s00442-017-4012-3>. I confirmed its existence and title, not its arguments.

Sources:
- PubMed abstract: <https://pubmed.ncbi.nlm.nih.gov/24390479/>
- Press release: <https://www.news.uwa.edu.au/archive/201401156399/research/move-over-elephants-mimosas-have-memories-too/>

## 12. Dener, Kacelnik and Shemesh 2016: pea plants; origin of risk-sensitivity theory

**Verdict: CONFIRMED, with a small wording change ("high", not "adequate").**

Citation: Efrat Dener, Alex Kacelnik and Hagai Shemesh, "Pea plants show risk sensitivity", *Current Biology* 26(13), 2016, pp. 1763–1767. DOI: <https://doi.org/10.1016/j.cub.2016.05.008>.

Abstract: "RST predicts that agents should switch between risk proneness and risk aversion depending on state and circumstances, especially according to the richness of the least variable option." "RST's rationale also applies to plants, where it has not hitherto been tested." "Measuring root growth allocation by split-root pea plants, we show that they favor variability when mean nutrient levels are low and the opposite when they are high, supporting the most widespread RST prediction."

The paper's contrast is low versus high mean nutrient level. The Oxford press release gives the thresholds: risk-prone when the mean concentration was below 0.01 g/L, risk-averse at 0.15 g/L or higher. "Adequate" is an interpretation in the spirit of the energy-budget rule; "high" is what the authors wrote.

Two cautions the authors themselves give in the abstract: in animals "the fit between empirical results and the predictions of risk sensitivity theory ... is weak"; and the plant result may be "a consequence of mechanisms not necessarily evolved to cope with variance", resembling "animal examples in which properties of perception and learning cause risk sensitivity even though they are not risk adaptations."

**Origin of the theory: CONFIRMED.** Risk-sensitivity theory in this sense comes from behavioural ecology and optimal foraging theory around 1980. Houston and Rosenström: "Before 1980, optimal foraging models often assumed that the foraging choices of an animal should maximise expected net energy ... The work of Caraco (1981) and Real (1980) drew attention to the importance of variation about the mean." "From its origins in behavioural ecology, RSF is now analysed in terms of neurophysiology". The founding papers, all confirmed by Crossref:

- Thomas Caraco, "On foraging time allocation in a stochastic environment", *Ecology* 61(1), 1980, pp. 119–128. DOI: <https://doi.org/10.2307/1937162>.
- Thomas Caraco, Steven Martindale and Thomas S. Whittam, "An empirical demonstration of risk-sensitive foraging preferences", *Animal Behaviour* 28(3), 1980, pp. 820–830. DOI: <https://doi.org/10.1016/S0003-3472(80)80142-4>.
- Leslie A. Real, "Fitness, uncertainty, and the role of diversification in evolution and behavior", *The American Naturalist* 115(5), 1980, pp. 623–638. DOI: <https://doi.org/10.1086/283588>.
- D. W. Stephens, "The logic of risk-sensitive foraging preferences", *Animal Behaviour* 29(2), 1981, pp. 628–629. DOI: <https://doi.org/10.1016/S0003-3472(81)80128-5> (the source of the energy-budget rule, according to the reviews).

"Not in psychology" is right for the theory. The vocabulary of risk aversion and risk proneness is shared with the economics of utility, which the reviews discuss.

Sources:
- Abstract: <https://cris.bgu.ac.il/en/publications/pea-plants-show-risk-sensitivity/>
- Alasdair I. Houston and Tom H. Rosenström, "A critical review of risk-sensitive foraging", *Biological Reviews* 99(2), 2024, pp. 478–495 (online November 2023). DOI: <https://doi.org/10.1111/brv.13031>
- Also: Alex Kacelnik and Melissa Bateson, "Risky theories—the effects of variance on foraging decisions", *American Zoologist* 36(4), 1996, pp. 402–434. DOI: <https://doi.org/10.1093/icb/36.4.402> (citation confirmed, text not read).

## 13. Post-error slowing: Rabbitt 1966

**Verdict: CONFIRMED.**

Citation: P. M. A. Rabbitt, "Errors and error correction in choice-response tasks", *Journal of Experimental Psychology* 71(2), 1966, pp. 264–272. DOI: <https://doi.org/10.1037/h0022853>.

Abstract: "Errors and responses correcting errors were 100-150 msec. faster than equivalent correct responses". "The 1st correct response following error correction was slower than other, equivalent, correct responses."

Detail: in Rabbitt's tasks subjects corrected their errors, so the slowed response is the first one after the correction. "People respond more slowly on the trial after an error" is the standard summary and is fine.

Source: Crossref record; abstract via OpenAlex (APA PsycINFO text).

## 14. Kahneman and Tversky 1979

**Verdict: CONFIRMED.**

Citation: Daniel Kahneman and Amos Tversky, "Prospect theory: An analysis of decision under risk", *Econometrica* 47(2), March 1979, pp. 263–291. DOI: <https://doi.org/10.2307/1914185>. (The Econometric Society's page lists the range as 263–292; the usual citation is 263–291.)

First sentence of the abstract: "This paper presents a critique of expected utility theory as a descriptive model of decision making under risk, and develops an alternative model, called prospect theory."

Source: <https://www.econometricsociety.org/publications/econometrica/1979/03/01/prospect-theory-analysis-decision-under-risk>

## 15. Signal detection theory came from radar and communications engineering

**Verdict: CONFIRMED (with a note on the longer psychological prehistory).**

Citations:
- W. W. Peterson, T. G. Birdsall and W. C. Fox, "The theory of signal detectability", *Transactions of the IRE Professional Group on Information Theory* 4(4), 1954, pp. 171–212. DOI: <https://doi.org/10.1109/TIT.1954.1057460>.
- Wilson P. Tanner Jr. and John A. Swets, "A decision-making theory of visual detection", *Psychological Review* 61(6), 1954, pp. 401–409. DOI: <https://doi.org/10.1037/h0058700>.

The Peterson, Birdsall and Fox abstract is plainly an engineering paper: "Suppose an observer is given a voltage varying with time during a prescribed observation interval and is asked to decide whether its source is noise or is signal plus noise." It introduces the likelihood-ratio receiver and "receiver operating characteristic, or ROC, curves". Wikipedia's history: "Much of the early work in detection theory was done by radar researchers", citing Marcum 1947 on pulsed radar; the theory "was fully developed on the theoretical side as described by Peterson, Birdsall and Fox", and the psychological theory was founded in 1954 (Tanner and Swets), then consolidated in Green and Swets, *Signal Detection Theory and Psychophysics* (1966).

Note: John T. Wixted, "The forgotten history of signal detection theory", *Journal of Experimental Psychology: Learning, Memory, and Cognition* 46(2), 2020, pp. 201–233 (DOI <https://doi.org/10.1037/xlm0000732>) traces a psychological line back to Fechner's 1860 "Gaussian-based mathematical framework" and dates the decisive insight in psychophysics to 1953. So "entered psychology from engineering" is the standard account of the 1954 formalism; the idea of noisy internal evidence had psychological ancestors. A safe wording: "the modern theory, with its likelihood ratio and ROC curve, was worked out by radar and communications engineers and carried into psychophysics by Tanner and Swets in 1954."

I did not read Tanner and Swets 1954 itself (no open abstract).

Sources:
- Crossref records; IEEE abstract via OpenAlex.
- <https://en.wikipedia.org/wiki/Detection_theory>
- <https://pubmed.ncbi.nlm.nih.gov/31246058/>

## 16. Weber's law and fold-change detection in bacterial chemotaxis

**Verdict: CORRECT WITH CHANGES.**

The two papers showed different things, and neither showed that Weber's law holds without restriction.

**Mesibov, Ordal and Adler 1973.** Robert Mesibov, George W. Ordal and Julius Adler, "The range of attractant concentrations for bacterial chemotaxis and the threshold and size of response over this range: Weber law and related phenomena", *The Journal of General Physiology* 62(2), 1973, pp. 203–223. DOI: <https://doi.org/10.1085/jgp.62.2.203>.

Method: capillary assays against a background concentration of attractant. Abstract: "Over the center of the response range (on a logarithmic scale), bacteria give similar sized responses to similar fractional increases of concentration, i.e. they respond to ratios of attractant concentration, but the response peaks at the center of the range." "Although the data are inadequate, it appears that the Weber law may be observed over a wide range of concentrations for some attractants but not for others."

**Lazova et al. 2011.** Milena D. Lazova, Tanvir Ahmed, Domenico Bellomo, Roman Stocker and Thomas S. Shimizu, "Response rescaling in bacterial chemotaxis", *Proceedings of the National Academy of Sciences* 108(33), 2011, pp. 13870–13875. DOI: <https://doi.org/10.1073/pnas.1108608108>.

Abstract: "Using in vivo fluorescence resonance energy transfer (FRET) measurements on immobilized cells, we demonstrate that the design of this prokaryotic signaling network follows the fold-change detection (FCD) strategy, responding faithfully to the shape of the input profile irrespective of its absolute intensity. Using a microfluidics-based assay for free swimming cells, we confirm intensity-independent gradient responses at the behavioral level." "Additional FRET experiments confirm that the adaptation timescale is invariant over an ∼10,000-fold range of background concentrations." "To our knowledge, these experiments provide a unique demonstration of FCD in any biological sensory system."

Fold-change detection is the stronger property. The paper's introduction describes Weber's law as the rule that the immediate response to a small step in input "is proportional to the ratio of the step size to the background input"; FCD says the whole time course of the response depends only on the input relative to its background.

Suggested wording: "In *E. coli* chemotaxis the response depends on relative, not absolute, changes in attractant concentration. Mesibov, Ordal and Adler (1973) found that, over the middle of the response range, bacteria 'respond to ratios of attractant concentration'; Lazova and colleagues (2011) showed that the signalling pathway performs fold-change detection, its response following the shape of the input whatever the background level, over a wide but bounded range."

I did not read the body of Lazova et al. (the PNAS page refused the fetch; the Weber's-law sentence above is from a search excerpt of the introduction), so I cannot give the exact concentration ranges or the attractant used.

Sources:
- <https://pubmed.ncbi.nlm.nih.gov/4578974/> (full text: <https://pmc.ncbi.nlm.nih.gov/articles/PMC2226111/>)
- <https://pubmed.ncbi.nlm.nih.gov/21808031/> (full text: <https://pmc.ncbi.nlm.nih.gov/articles/PMC3158140/>)

## 17. Resource-rational analysis; computational rationality; Marr's levels

**Verdict: CONFIRMED for the two citations; CORRECT WITH CHANGES for Marr's names.**

- Falk Lieder and Thomas L. Griffiths, "Resource-rational analysis: Understanding human cognition as the optimal use of limited computational resources", *Behavioral and Brain Sciences* 43, 2020, e1 (published online 4 February 2019). DOI: <https://doi.org/10.1017/S0140525X1900061X>. Abstract: "We identify the rational use of limited resources as a unifying principle underlying these diverse approaches, expressing it in a new cognitive modeling paradigm called resource-rational analysis."
- Samuel J. Gershman, Eric J. Horvitz and Joshua B. Tenenbaum, "Computational rationality: A converging paradigm for intelligence in brains, minds, and machines", *Science* 349(6245), 2015, pp. 273–278. DOI: <https://doi.org/10.1126/science.aac6076>. Abstract: "computational rationality: identifying decisions with highest expected utility, while taking into consideration the costs of computation".

**Added 14 December 2026: the body of Lieder and Griffiths, read for the essay's reply.** Read in the author-hosted copy of the published article (<https://cocosci.princeton.edu/papers/liederresource.pdf>), target article only.

- The architecture is posited. Section 3: "step 2 of resource-rational analysis is to postulate an abstract computational architecture, that is a set of elementary operations and their costs, with which the mind might realize this function." Box 2, step 2: "Posit which class of algorithms the mind's computational architecture might use to approximately solve this problem, the cost of the computational resources used by these algorithms, and the utility of more accurately approximating the correct solution."
- The costs and limits are named in psychology's terms. Section 4.1: the cost "could include an explicit price that people must pay to purchase information ..., the opportunity cost of the decision-maker's time ... and cognitive resources ..., the mental effort of paying attention (C. A. Sims 2003), and the cost of overriding one's automatic response tendencies (Kool & Botvinick 2013)." Section 3: resource rationality "penalizes decision mechanisms by the cost of the mental effort required to execute them". The limits of feasible minds include "a limited set of elementary operations (e.g., counting and memory recall are available but applying Bayes' theorem is not), limited processing speed ..., and potentially other constraints, such as limited working memory." Section 5: chunking as a way "to reduce the cost of memory maintenance".
- The architecture is revised when predictions fail. Box 2, step 5: "Refine the computational-level theory (step 1) or assumed computational architecture and its constraints (step 2) to address significant discrepancies". The authors' response denies that this is overfitting: the method demands "that assumed constraints should be empirically grounded or empirically tested."
- The costs are not yet independently measured. Section 7 (Conclusion): future work should "establish a solid empirical foundation for its assumptions about capacity limits and computational costs." Section 5.4: "If we were able to derive what people's cognitive capacities should be, this would provide a very principled starting point for resource-rational analysis."

A caution for the essay's sentence "named in psychology's terms". That is how the paper names them. Whether the names are needed is another matter: Sims's cost of attention is, as far as I recall and have not checked, a bound on information flow stated without a mental term.

**Marr.** David Marr, *Vision: A Computational Investigation into the Human Representation and Processing of Visual Information*, San Francisco: W. H. Freeman, 1982. Marr's own names for the three levels are **"computational theory"**, **"representation and algorithm"**, and **"hardware implementation"**. The questions attached to them, as secondary sources quote the book: "Computational theory: What is the goal of the computation? Why is it appropriate? What is the logic of the strategy by which it can be carried out?"; representation and algorithm: how can the theory be implemented, and what are the representations for input and output; hardware implementation: how can the representation and algorithm "be realized physically?"

"Computational, algorithmic, implementational" is the common shorthand and is fine as such; if the essay attributes names to Marr, use his. I checked this through secondary pages that quote the book, not the book itself, and could not confirm the figure or page number of the table.

Sources:
- Crossref records and OpenAlex abstracts for the two DOIs.
- <https://homepages.inf.ed.ac.uk/rbf/CVonline/LOCAL_COPIES/GOMES1/marr.html> (names, citing Marr 1982)

## 18. Simon 1962: nearly decomposable systems

**Verdict: CONFIRMED.**

Citation: Herbert A. Simon, "The Architecture of Complexity", *Proceedings of the American Philosophical Society* 106(6), 12 December 1962, pp. 467–482. Stable URL: <https://www.jstor.org/stable/985254>. No DOI.

From the section "Nearly Decomposable Systems" (it begins on p. 473):

- p. 473: "In hierarchic systems, we can distinguish between the interactions among subsystems, on the one hand, and the interactions within subsystems—i.e., among the parts of those subsystems—on the other."
- p. 474: "we may move to a theory of nearly decomposable systems, in which the interactions among the subsystems are weak, but not negligible."
- p. 474: "(a) in a nearly decomposable system, the short-run behavior of each of the component subsystems is approximately independent of the short-run behavior of the other components; (b) in the long run, the behavior of any one of the components depends in only an aggregate way on the behavior of the other components."
- p. 477: "Intra-component linkages are generally stronger than intercomponent linkages."

Source: scan read at <https://homes.cs.washington.edu/~ztatlock/599z-17sp/papers/complexity-simon-62.pdf>

## 19. Fodor 1983: modular input systems, non-modular central systems, "isotropic" and "Quineian"

**Verdict: CONFIRMED (note Fodor's spelling: "Quineian").**

Citation: Jerry A. Fodor, *The Modularity of Mind: An Essay on Faculty Psychology*, Cambridge, MA: MIT Press, 1983.

Fodor's definitions, as quoted from the book in the 1985 *Behavioral and Brain Sciences* treatment (the first with its page reference):

- "By saying that confirmation is isotropic, I mean that the facts relevant to the confirmation of a scientific hypothesis may be drawn from anywhere in the field of previously established empirical (or, of course, demonstrative) truths. Crudely: everything that the scientist knows is, in principle, relevant to determining what else he ought to believe. In principle, our botany constrains our astronomy, if only we could think of ways to make them connect" (p. 105).
- "By saying scientific confirmation is Quineian, I mean that the degree of confirmation assigned to any given hypothesis is sensitive to properties of the entire belief system; as it were, the shape of our whole science bears on the epistemic status of each scientific hypothesis."

The Stanford Encyclopedia entry, on the overall thesis: "The positive part of the modest modularity hypothesis is that input systems are modular"; modularity is "marked by a cluster of psychologically interesting properties—the most interesting and important of these being informational encapsulation"; and "central systems, such as systems involved in belief fixation and practical reasoning, are not modular." Domain specificity is one of the nine features Fodor lists for modular systems.

Notes:
- Fodor writes "Quineian". The Stanford entry and much of the later literature write "Quinean". Either is acceptable in the essay's own prose; in a quotation use "Quineian".
- Strictly, isotropy and Quineianism are introduced as properties of scientific confirmation, and Fodor argues by analogy that the fixation of belief by central systems has them too.

I did not see the book's pages for the central-systems chapter; the quotations are from the BBS commentary, which quotes the book.

Sources:
- Fodor, "Précis of *The Modularity of Mind*", *Behavioral and Brain Sciences* 8(1), 1985, pp. 1–5, with open peer commentary and reply through p. 42. DOI of the précis: <https://doi.org/10.1017/S0140525X0001921X>. Copy read: <https://media.pluto.psy.uconn.edu/Fodor%20modularity%20precis%20w%20comment.pdf>
- Philip Robbins and Zoe Drayson, "Modularity of Mind", *Stanford Encyclopedia of Philosophy* (revised 8 July 2025): <https://plato.stanford.edu/entries/modularity-mind/>

## 20. IIT: feed-forward systems; Aaronson's objection

**Verdict: CONFIRMED for IIT (with a wording note); CORRECT WITH CHANGES for the description of Aaronson's examples.**

**IIT.** Masafumi Oizumi, Larissa Albantakis and Giulio Tononi, "From the phenomenology to the mechanisms of consciousness: Integrated Information Theory 3.0", *PLoS Computational Biology* 10(5), 2014, e1003588. DOI: <https://doi.org/10.1371/journal.pcbi.1003588>.

Section "Complex systems can be unconscious: A 'zombie' feed-forward network":

- "The same lack of feed-back that disqualifies the unconscious photodiode can be extended, by recursion, to any feed-forward system, no matter how numerous its elements and complicated its connectivity (Figure 20B)."
- "Consequently, from the intrinsic perspective, both input and output layer cannot be part of the complex."
- "Therefore, systems with a purely feed-forward architecture cannot generate consciousness."
- Figure 20 caption: "Even complicated systems cannot form a complex if they have a strictly feed-forward architecture"; the input layer "has no causes within the system and the output layer has no effects on it."

Next section: "while the recurrent system gives rise to a complex with Φ^Max>0 in every state, and would therefore be conscious, the feed-forward system does not constitute a complex and is thus unconscious."

So the claim and its reason are right: every element of a complex must have both causes and effects within the system, and a feed-forward chain loses its input and output layers, then the next ones, by recursion. The paper's phrasing is that such a system "cannot form a complex"; "Φ = 0" is the usual shorthand for that, but the sentence to quote is "systems with a purely feed-forward architecture cannot generate consciousness."

**Aaronson.** Scott Aaronson, "Why I Am Not An Integrated Information Theorist (or, The Unconscious Expander)", *Shtetl-Optimized*, 21 May 2014: <https://scottaaronson.blog/?p=1799>.

His examples in that post are a system that applies a Vandermonde matrix to its input ("this system's Φ equals half of its entire information content") and "systems that do nothing but apply a low-density parity-check code", built by wiring logic gates according to a bipartite expander graph with, for example, "XOR gates" at the nodes. His verdict: "the so-constructed expander graphs are not conscious!"

The grid is from the follow-up: "Giulio Tononi and Me: A Phi-nal Exchange", 30 May 2014: <https://scottaaronson.blog/?p=1823>. There Aaronson reports that Tononi "goes further, and says that the 'expander' part is superfluous: even a network of XOR gates arranged in a 2D square grid is conscious", and remarks that by Tononi's lights "Φ=√n is sufficient for consciousness!"

Suggested wording: "Aaronson (2014) showed that simple, regular systems, such as a network of XOR gates wired as an expander graph, can have very high Φ; Tononi in reply accepted that even a two-dimensional grid of such gates would be conscious." "Grid-like" should not be attributed to Aaronson's original post.

## 21. V(D)J recombination

**Verdict: CONFIRMED, with one precision (D segments are not in every chain).**

- Susumu Tonegawa, "Somatic generation of antibody diversity", *Nature* 302, 1983, pp. 575–581. DOI: <https://doi.org/10.1038/302575a0>. Abstract: "In the genome of a germ-line cell, the genetic information for an immunoglobulin polypeptide chain is contained in multiple gene segments scattered along a chromosome. During the development of bone marrow-derived lymphocytes, these gene segments are assembled by recombination which leads to the formation of a complete gene."
- David G. Schatz and Yanhong Ji, "Recombination centres and the orchestration of V(D)J recombination", *Nature Reviews Immunology* 11(4), 2011, pp. 251–263. DOI: <https://doi.org/10.1038/nri2941>. Abstract: the process is orchestrated "to ensure that antigen receptor gene assembly occurs in the appropriate cell lineage and in the proper developmental order."
- Textbook: Janeway, Travers, Walport and Shlomchik, *Immunobiology*, 5th ed. (Garland, 2001), on the generation of diversity in immunoglobulins: <https://www.ncbi.nlm.nih.gov/books/NBK27140/>. As summarised in search results (the NCBI page refused a direct fetch, so I have no verbatim quotation): light-chain V regions are assembled from a V and a J segment; heavy-chain V regions from V, D and J.

Precision: D segments are used only in some chains (immunoglobulin heavy chains, per Janeway; the parentheses in "V(D)J" mark this). Light chains join V to J directly. So "from separate V, D and J gene segments" should read "from separate V, J and, in some chains, D gene segments".

"Before any encounter with antigen": supported in substance. The recombination happens during lymphocyte development in the primary lymphoid organs (bone marrow for B cells, thymus for T cells); Tonegawa's abstract places it "during the development of bone marrow-derived lymphocytes" and separates it from the somatic mutation that adds further diversity. I did not find a primary-source sentence using the exact words "before encounter with antigen"; the general statement is in <https://en.wikipedia.org/wiki/V(D)J_recombination> ("occurs in the primary lymphoid organs").

## 22. Affinity maturation in germinal centres

**Verdict: CONFIRMED, including the point about the retained sample.**

Citations:
- Gabriel D. Victora and Michel C. Nussenzweig, "Germinal Centers", *Annual Review of Immunology* 30, 2012, pp. 429–457. DOI: <https://doi.org/10.1146/annurev-immunol-020711-075032>.
- Gabriel D. Victora and Michel C. Nussenzweig, "Germinal Centers", *Annual Review of Immunology* 40, 2022, pp. 413–442. DOI: <https://doi.org/10.1146/annurev-immunol-120419-022408>. (Both exist, same title; the 2022 one is the update.)
- Luka Mesin, Jonatan Ersching and Gabriel D. Victora, "Germinal Center B Cell Dynamics", *Immunity* 45(3), 2016, pp. 471–482. DOI: <https://doi.org/10.1016/j.immuni.2016.09.001>. Open full text: <https://pmc.ncbi.nlm.nih.gov/articles/PMC5123673/>. This is the one I read in full; the quotations below are from it.
- Balthasar A. Heesters, Riley C. Myers and Michael C. Carroll, "Follicular dendritic cells: dynamic antigen libraries", *Nature Reviews Immunology* 14(7), 2014, pp. 495–504. DOI: <https://doi.org/10.1038/nri3689>.

Abstracts of the two Annual Review papers: the GC "is the site of B cell clonal expansion, somatic hypermutation, and affinity-based selection" (2012); in GCs "B cells undergo the Darwinian process of somatic diversification and affinity-driven selection of immunoglobulins" (2022). I read only the abstracts of these two.

Each part of the claim, from Mesin et al.:

- Dark zone, mutation: the DZ "consists primarily of a tight cluster of highly proliferative B cells"; "DZ B cells have high expression of AID and the error-prone DNA polymerase eta". "iterative cycles of SHM followed by selection (in DZ and LZ, respectively)".
- Light zone, antigen on follicular dendritic cells: the light zone is "rich in FDCs". FDCs perform "the long-term retention of intact antigen within complement-coated immune complexes, in a form that can support affinity-dependent 'testing' of SHM-modified BCRs that occurs during GC selection". Antigen "recycles between the FDC surface and nondegradative endosomal compartments, suggesting a mechanism by which antigen can be maintained on these cells for the extended periods required for efficient affinity maturation".
- T follicular helper cells: "B cells use the BCR to retrieve antigen deposited on the membranes of other cells (FDCs in the case of the GC) in an affinity-dependent manner". "Antigen retrieved in this fashion can be presented to helper T cells, providing a mechanism whereby T cells can sense B cell affinity indirectly. Competition between GC B cells displaying different surface densities of peptide-MHCII for a limited number of Tfh cells would then drive GC selection."
- Re-entry or exit: cyclic re-entry is "now widely regarded as accurate"; "a fraction of LZ B cells with improved affinity is allowed to re-enter the DZ for further rounds of proliferation and SHM"; "in the order of 10–30% of B cells that arrive to the LZ are selected to re-enter the DZ (the remainder either dying by apoptosis or exiting the GC)". Mutated cells are selected "to proliferate and differentiate into antibody-secreting plasma cells and memory B cells."

**The specific question.** Yes: it is accurate to say that the variants are tested against antigen held in the germinal centre and not against the pathogen at the site of infection. GCs "form in the center of the B cell follicles of secondary lymphoid organs", and the antigen the B cells test themselves on is intact antigen kept on follicular dendritic cells in immune complexes. The review itself uses the word "testing", and Heesters and colleagues title their review "dynamic antigen libraries" and write of the "antigen acquisition and retention functions of FDCs". "A retained sample" is a fair image.

Two refinements from the same review, if the essay wants them:

- The decisive signal in the current model is T-cell help, rationed by how much antigen a B cell pulled off the FDC. The test has two steps: capture antigen from the depot, then compete for "a limited number of Tfh cells".
- Most light-zone cells fail: of those that arrive, 10–30% re-enter the dark zone.

One thing I did not check: whether, during a live infection, fresh antigen keeps arriving at the lymph node and replenishing the FDC depot. If the essay leans on "retained" in the sense of "fixed once", that would need its own source.

## 23. Carruthers 2019 on animal consciousness

**Verdict: CONFIRMED.**

Citation: Peter Carruthers, *Human and Animal Minds: The Consciousness Questions Laid to Rest*, Oxford: Oxford University Press, 2019 (published 28 November 2019). DOI: <https://doi.org/10.1093/oso/9780198843702.001.0001>.

Publisher's abstract: "The second puzzle concerns the distribution of phenomenal consciousness across the animal kingdom. Here the book shows that there is, in fact, no fact of the matter. This is because thinking about phenomenal consciousness in other creatures requires us to project our first-person concepts into the mind of another; but such projections fail to result in determinate truth-conditions when the mind of the other is significantly unlike our own." And: consciousness comprises "fine-grained nonconceptual contents that are 'globally broadcast' to a wide range of cognitive systems".

The all-or-nothing versus degrees reasoning is Carruthers's. His own slides for the NYU animal consciousness workshop (18 November 2017, "The problem of animal consciousness") read: "In humans, a sharp step-function for conscious/unconscious. No degrees of broadcasting. But global broadcasting architecture varies by degrees across species." "Conscious experience all-or-none in humans. Maybe concept of consciousness is all-or-none. But the property picked out (globally broadcast nonconceptual content) isn't." "Stop asking whether animals are conscious. But not because they aren't; because no fact of the matter." Reviewers report the same structure: Jonathan Birch speaks of the concept's "intuitive non-gradability", which Carruthers takes as fixed, and a review quotes the book, p. 23: "we can't make sense of degrees of phenomenal consciousness" (this last quotation reached me through a search excerpt of the review, so check it before using it).

Two points of precision:

- The abstract's stated reason is the failure of first-person concepts to yield "determinate truth-conditions" when projected into minds "significantly unlike our own". The mismatch between an all-or-nothing concept and a broadcasting architecture that varies by degree across species is how the argument for that failure runs. Both can be said; the first is the quotable one.
- Scope: the indeterminacy holds for minds significantly unlike ours. "Most non-human animals" is a fair reading, but Carruthers's own phrasing is about degree of unlikeness, and Birch states the thesis as a conditional: "if a global workspace theory of phenomenal consciousness is both correct and fully reductive, then there are no substantive facts to discover about phenomenal consciousness in non-human animals."

I did not read the book.

Sources:
- <https://academic.oup.com/book/32384> (abstract, also in the Crossref record)
- Carruthers's slides: <https://bpb-us-e1.wpmucdn.com/wp.nyu.edu/dist/4/2713/files/2018/05/Carruthers-NYU-Animal-Consciousness-17.pdf>
- Jonathan Birch, "Global workspace theory and animal consciousness", *Philosophical Topics* 48(1), pp. 21–37. DOI: <https://doi.org/10.5840/philtopics20204812>; open copy: <https://researchonline.lse.ac.uk/id/eprint/112796>
- Jonathan Simon, review in *Notre Dame Philosophical Reviews*, 2 December 2020: <https://ndpr.nd.edu/news/human-and-animal-minds-the-consciousness-questions-laid-to-rest/>
