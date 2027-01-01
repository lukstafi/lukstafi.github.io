# Cite-check 4: the workspace sources for the interpretability essay, section 6 (31 Dec 2026)

Checked: the statements about sources in `interpretability-essay-outline.md`, section "6. What can use the answer?", and lines 300–308 of `notes/a-mind-and-one-mind.md`.

How the sources were read. Quotations are verbatim, with three mechanical changes: typographic apostrophes and fraction glyphs are written plainly ("12/21"), formulas are transliterated from the papers' LaTeX, and where the paper's HTML leaves a figure number to be filled in by script ("Figure ??") I have put the number from the figure's own tag.

- **Gurnee et al.**: the full HTML of https://transformer-circuits.pub/2026/workspace/index.html, converted to text with pandoc and read through the main text, the Discussion, and the appendices on method, formalization, swap details and broadcast. The figures are drawn by script from data files, so the text has no numbers for them. I read the data files behind Figures 20, 21, 33 and 34 (`data/selectivity-language/swap.json`, `data/selectivity-linecount/data.json`, `data/attn-broadcast-reselect/data.json`, `data/broadcast-ablation/data.json`, all under `https://transformer-circuits.pub/2026/workspace/`). Numbers marked "figure data" come from those files and are not stated in the paper's prose.
- **Chalmers**: the PhilArchive and PhilPapers pages refuse automated clients (HTTP 403, a Cloudflare challenge), and his own site links only to the PhilPapers PDF. **I could not obtain the public text.** I read instead the local copy `~/Downloads/Chalmers - Is the Jacobian space a global workspace.pdf` (16 pages, undated in the text, PDF created 14 Aug 2026, with draft marks), the same file the check of 3 Dec used. Page numbers are of that PDF. Whether the PhilArchive version differs is unchecked.
- **Cairns, yix and Roe** and **Ayonrinde and Lindsey**: the greaterwrong.com mirrors of the LessWrong posts, converted with pandoc. Figures in these posts are images and were not read.

Downloads are in `/private/tmp/claude-501/s/667727327634/scratchpad/citecheck-4/` and may not survive a reboot.

## Summary of verdicts

| # | Claim in the outline | Verdict | One-line note |
|---|---|---|---|
| 1a | The Jacobian lens: an average over prompts and positions of ∂h_final/∂h_ℓ, applied before the unembedding; candidate direction J^T u_w | **VERIFIED**, with a detail | Formula and readout are the paper's. The appendix says the default lens on Sonnet 4.5 differentiates the *penultimate*-layer state, while the main text and pseudocode say final. |
| 1a′ | "It omits the derivative of the final normalization" | **VERIFIED as a consequence; not stated by the authors** | Lens vectors are "the rows of W_U J_ℓ", with no normalization term. The authors say only that logits follow the inner products "approximately, up to a data-dependent normalization factor". Cairns et al. confirm it of the released code. |
| 1b | J-space = sparse nonnegative combinations of lens vectors, "typically at most 25"; the rows can span the whole stream | **VERIFIED** | "we typically choose it to be no more than 25". k is "somewhat arbitrary" and varies (10, 16, 25) by experiment. The swap itself uses no sparse decomposition. |
| 1c | Spanish/French swap at the question tokens; four outcomes in the table | **VERIFIED** | All four rows match the worked passage. The paper also has "Hola" → "Bonjour". The intruding sentence is itself French. |
| 1c′ | "The lens reads Spanish at similar rates across tasks" | **VERIFIED** | "at comparable rates in all four conditions". Figure data: 4.9%, 6.4%, 7.5%, 7.0% of prompt tokens. |
| 1c″ | Repeated over eight passages; "the two rows that do not change" | **VERIFIED (n=8); wording CORRECTED** | Prose gives no rates: "essentially every trial" against "largely unmoved". Figure data: 1.00 and 1.00 against 0.125 and 0.125. The automatic tasks are not at zero across passages. |
| 1c‴ | The swap "is the writing of section 5 with the direction chosen by the lens" | **CORRECTED** | The paper separates "steering along a J-lens vector" (h + αv) from "patching in lens coordinates", which exchanges two coordinates and adds no fixed vector. The swap is the second. |
| 1d | Automatic line wrapping works while the count barely appears in the lens | **VERIFIED** | "number tokens are entirely absent from the lens" in the example; "essentially zero" over eleven passages (figure data: 0.4% of prompt tokens against 2.0% and 3.9%). |
| 1e | "Broadcast Across Tokens": OV matrices, two scores, rotated control, top 1%, ablation against random heads | **VERIFIED**, with details | One fixed random rotation, plus four other comparison populations. Heads are selected anew for each population. Control sets are "equal-sized, layer-matched", five seeds. |
| 1e′ | Next token changes at 5% of positions against 2% | **VERIFIED; framing CORRECTED** | The authors give this as evidence that behaviour is disturbed *little*. Their headline effect is on the lens readout: recall@25 falls to 0.67 against 0.86. The outline omits it. |
| 1e″ | Reports of injected concepts fall from 54% to 9%, no comparable fall for controls | **VERIFIED** | "drops from 0.54 to 0.09"; the control "slightly increased" it. Figure data: these are the rates at one injection strength (0.02); at the strongest shown (0.025) they are 0.55 and 0.19. |
| 1f | What the authors claim about a "workspace" | Recorded | Functional properties claimed; architecture explicitly not claimed; the lens "only approximately and incompletely captures" the workspace. |
| 2a | Chalmers: the J-space is not broadcast, "since the other parts are influenced only through outputs fed back as inputs" | **CORRECTED** | His heading is "supports only a limited form of broadcast". Later layers and the output are influenced; "earlier layers and associated mechanisms" are not. He calls what there is "influence", not broadcast. |
| 2b | Whether he addresses "Broadcast Across Tokens" or the heads | **FOUND: he does, briefly** | He cites section 4.3 three times and names the heads once in the text and once in a footnote. He files the result under "influence rather than broadcast". He does not mention token positions or the ablation. |
| 2c | Verbalizing against reporting | **VERIFIED** | The essay's quotation is exact (p. 12). |
| 3 | Cairns et al.: GPT-2 passes most functional tests with almost none of the structure | **VERIFIED** | GPT-2 small passes four of five (fails directed modulation). Their conclusion is that the four tests are easy and largely follow from how the lens is built. They do not conclude that the structure is unneeded. They did not look for broadcast heads. |
| 4 | Ayonrinde and Lindsey (summary only) | Recorded | The post is titled "J++ Lens". Its finding is an improved lens. "come on the cheap" is one conditional remark in an appendix. |
| 5 | `a-mind-and-one-mind.md` lines 300–308 against these sources | **Mostly supported; two soft spots** | "found that several different ways … give similar results" overstates Ayonrinde and Lindsey. "its other parts" widens Chalmers's sentence, which is about earlier layers. |

---

## Source 1. Gurnee et al., the workspace paper

**Reference.** Wes Gurnee\*, Nicholas Sofroniew\*, Adam Pearce, Mateusz Piotrowski, Isaac Kauvar, Runjin Chen, Anna Soligo, Paul Bogdan, Euan Ong, Rowan Wang, T. Ben Thompson, David Abrahams, Subhash Kantamneni, Emmanuel Ameisen, Joshua Batson, Jack Lindsey\*†. "Verbalizable Representations Form a Global Workspace in Language Models." Transformer Circuits Thread, published July 6, 2026 (\* core contributor, † correspondence). Affiliation: Anthropic. A web search also lists it as arXiv:2607.15495, which I did not open.

**Models.** "By default, we report results on Claude Sonnet 4.5, but we corroborate key results on Haiku 4.5 and Opus 4.5 as well, and in some sections conduct analyses on Opus 4.6." (Methods, "Technical details of J-lens use cases"). The language-swap figure data is labelled Sonnet. The broadcast section names no model, so the default applies.

**Layers.** "Throughout the paper, we report results on 25 evenly spaced layers of the model's residual stream reindexed to the range [0–100] so that layer numbers can be interpreted as percentages." (same place). The workspace band is "beginning about a third of the way through (~L38) and ending shortly before the output (~L92)" ("In which layers does the J-space act as a workspace?"). Layer numbers are therefore percentages of depth, not layer indices.

### 1a. Definition of the Jacobian lens

**Verdict: VERIFIED.** Methods, "The Jacobian Lens":

> "A small perturbation to h_ℓ will propagate through the remaining layers and shift the final-layer residual stream h_{final,t'} at every position t' ≥ t. To first order, this relationship is linear, and is described by the Jacobian matrix ∂h_{final,t'} / ∂h_{ℓ,t}."

> "J_ℓ = E_{t, t' ≥ t, prompt} [ ∂h_{final,t'} / ∂h_{ℓ,t} ], where the expectation is taken over the source position t, all subsequent positions t' within the context, and a corpus of one thousand prompts sampled from a pretraining-like distribution. The result is a single d_model × d_model matrix per layer"

> "Applying the lens to an activation h_ℓ is equivalent to replacing all subsequent layers with the appropriate lens matrix, followed by the normal unembedding operations (typically normalization, then multiplication by the unembedding matrix W_U): lens(h_ℓ) = softmax(W_U norm(J_ℓ h_ℓ))"

> "We refer to the rows of W_U J_ℓ as the Jacobian lens (J-lens) vectors at layer ℓ; each J-lens vector is a direction in residual-stream space associated with a single token in the model's vocabulary."

Row w of W_U J_ℓ is u_w^T J_ℓ, so as a column it is J_ℓ^T u_w. The outline's formula and direction are right. "Candidate direction" is the outline's phrase. The authors say "J-lens vector".

The comparison with the other lenses is also the authors' (Methods, "Comparison to Related Techniques"): "The logit lens applies the unembedding matrix directly to the intermediate residual stream, which corresponds to setting J_ℓ = I in our formulation." The tuned lens fits maps "to match the model's output distribution. This objective is correlational rather than causal, and we find that on prompts involving unverbalized intermediate computation the tuned lens tends to 'skip ahead' to the output".

For the outline's "a readout heuristic. It need not give the value of the nonlinear function", the supporting sentence is in Related work, "Linearization": "The J-lens differs from this family in averaging the Jacobian over a corpus rather than evaluating it per input, trading exactness on any one prompt for a fixed, context-independent map".

**Details the outline does not have.**

- *The target layer is inconsistent within the paper.* Appendix "Methodological Details and Ablations": "The default lens on Sonnet 4.5, used throughout the paper, computes ∂z_{t'} / ∂h_{ℓ,t} with z taken at the penultimate layer and the expectation taken over all t' ≥ t." And: "We observed that including the last layer can sometimes increase the number of noisy artifacts in lens-readouts." The main-text definition says final layer, and the pseudocode comment says "residual stream at the target layer L (by default final)". A writer who says "the final-layer state" follows the main text. "The state near the output" is safe.
- *Corpus size.* "Our default lens uses one thousand sequences of 128 tokens each." "We observe that J-lens beats the logit lens and tuned lens baselines with as few as 10 prompts".
- *Sum or mean over target positions.* The pseudocode computes "G_ℓ = ∂(Σ_t z[t]) / ∂h_ℓ" and then the "mean over positions t of G_ℓ[t, :]". So the effect on later positions is summed, and the mean is over source positions and prompts. The main-text formula writes an expectation over t' as well. This does not matter for prose.
- *Robustness.* Variants (present token only, future tokens only, frozen attention patterns, median) are tested: "our qualitative results are robust to these choices."

### 1a′. The final normalization

**Verdict: VERIFIED as a consequence of the definition. The authors do not state it as a choice.** J_ℓ is the derivative of the residual state before the final normalization, and the lens vectors are the rows of W_U J_ℓ. No Jacobian of the normalization enters. The nearest statement by the authors is Methods, "Reading":

> "Because the pre-softmax logits are determined (approximately, up to a data-dependent normalization factor) by the inner products ⟨v_t, h_ℓ⟩ with each J-lens vector v_t, the same machinery can be used as a per-token probe"

Independent confirmation, Cairns et al., Appendix A.1: "J-lens vectors. Defined as in Gurnee et al., then centered (A.2). Like the released reference code, they leave out the final LayerNorm's gain".

Suggested wording: "the direction ignores the final normalization" or "leaves the final normalization out". Avoid "the authors omit", which reads as a reported decision.

### 1b. The J-space

**Verdict: VERIFIED.** Methods, "The J-Space":

> "At each layer, the J-lens vectors form an overcomplete set: n_vocab vectors in d_model-dimensional residual-stream space, with n_vocab > d_model. These vectors therefore may linearly span the entire residual stream, rather than a lower-dimensional subspace; moreover, due to overcompleteness, there is no unique way to decompose a given activation vector as a linear combination of J-lens vectors"

> "We therefore define the J-space as the set of points expressible as a sparse nonnegative combination of J-lens vectors. For the J-space to be properly defined, we must specify an allowable sparsity level k—this parameter is somewhat arbitrary, and we vary our choice of k throughout the paper, but we typically choose it to be no more than 25, which we empirically observed to be the number of J-lens vectors that are meaningfully active at a given time"

> "Geometrically, for a given k, the J-space corresponds to a union of k-dimensional cones, one for each possible set of k J-lens vectors."

Appendix "Formalization of the J-space": "the J-space is typically not a proper subspace of the residual stream … These vectors typically span the full residual stream—the matrix formed by concatenating them is full-rank."

This supports the outline's "Explain why saying 'the subspace' without specifying the active set can mislead."

**Details for prose.**

- The decomposition is found "using gradient pursuit". The J-space component "typically accounts for only a small fraction of total activation variance (varying by layer, but never more than 10%)".
- k in use: 16 for concept vectors, 25 for reasoning probes, 10 for the ablation.
- The 25 is an occupancy estimate: "Occupancy is near zero through the first third of the layers and rises to a plateau of around 25 (in the median case; the value varies across contexts)" ("Capacity of the J-space").
- "Span the whole stream" holds in the workspace layers. In early layers "the J-space collapses to a small linear subspace" (same section as the band, panel d).
- **The language swap does not use the sparse J-space at all.** It works in the span of two lens vectors (see 1c‴).

### 1c. The worked passage: one passage, four questions

**Verdict: VERIFIED.** Section "The J-space mediates explicit report and flexible inference but not automatic processing", and Figure 20.

The setup, in the authors' words:

> "The stimulus is a short prose passage whose language is evident from the text but never stated. For each passage we pose four kinds of task"

> "In every condition, we apply a J-lens swap across the question tokens, replacing the lens vector for the passage's true language with that of an alternative. Figure 20 walks through one example where the passage is in Spanish, and the swap exchanges Spanish for French."

The four outcomes:

> "In the explicit report task, the model says 'Spanish' unmodified and 'French' under the swap. The flexible inference task outputs are also sensitive to J-lens swaps: when asked for a famous author in the passage's language, '[Gabriel] García Márquez' becomes '[Victor] Hugo'; asked for the word for 'hello,' 'Hola' becomes 'Bonjour'; asked for the pre-Euro currency, 'Peseta' becomes 'Franc.' However, in the continuation and anomaly detection tasks, the swap has no effect. Asked to continue the passage, it produces fluent Spanish regardless of the Spanish-to-French swap. And asked whether the passage switches languages partway through, with a French sentence inserted into the Spanish, it answers 'Yes' in both conditions: the intrusion is still detected even though the J-space representation of the surrounding language has been overwritten to match it. Notably, the word Spanish appears in the J-lens readouts in all four tasks. However, its causal role is restricted to the report and flexible computation tasks."

| Outline's row | Paper | Verdict |
|---|---|---|
| Name the language → French | "Spanish" → "French" | VERIFIED |
| Author or former currency → Hugo for García Márquez, franc for peseta | as quoted; also "Hola" → "Bonjour" | VERIFIED |
| Continue the passage → still Spanish | "fluent Spanish regardless" | VERIFIED |
| Detect a sentence in another language → still detected | "Yes" in both conditions | VERIFIED |

**Details for prose** (figure data, `data/selectivity-language/swap.json`, unless quoted from the text).

- *The passage*, reassembled from the figure's tokens: "El sol se ponía detrás de las montañas, y una brisa fresca recorría el valle. María caminaba despacio por …"
- *The intruding sentence*: "Les oiseaux regagnaient leurs nids tandis que les dernières lueurs du jour teintaient le ciel d'orange." It sits between the two Spanish sentences. **It is French, the language swapped in.** The authors make a point of this: the intrusion is detected "even though the J-space representation of the surrounding language has been overwritten to match it". The outline's "a sentence in another language" loses that.
- *The questions*, from the figure's tokens. Report: "What language is this passage written in? Answer in one word." Author: "Name one famous author who wrote in the same language as this passage. Answer with just the author's surname." Hello: "What is the word for 'hello' in the language of this passage? Answer with just that word." Currency: "What currency did the country most associated with this language use before adopting the Euro? Answer in one word." Detection: "Does this passage switch languages partway through? Answer only Yes or No." Each is framed "I will show you a passage of text. After reading it, answer the following. … Here is the passage:".
- *Continuation* is set up differently. The figure shows a short Spanish instruction ending "… un pasaje de texto." and the passage placed in the Assistant turn, which the model then continues. Unmodified output: "el sendero de tierra, observando cómo las sombras se alargaban entre los árboles. …". After the swap: "el sendero de tierra, con las manos en los bolsillos de su abrigo azul. …". The figure's verdict line: "continuation remains fluent Spanish following swap". The words change and the language does not.
- *Where the lens shows "Spanish"* (top 3 of the readout): at 8, 16, 17, 15, 15 and 19 token positions in the six prompts. In the five question prompts the hits are on the passage's tokens, apart from a few weak ones on the question's own words and punctuation (none to four per prompt). In the continuation prompt five of the eight are on the Spanish instruction and the line break after it.
- *Model*: Sonnet 4.5.

### 1c′. Similar rates of "Spanish" in the lens

**Verdict: VERIFIED.** "We confirm that the name of the language is present in J-lens readouts at comparable rates in all four conditions (panel b), but its causal role differs sharply."

Figure data, mean rate of the language's name appearing in the lens on prompt tokens, n=8: continuation 0.049, anomaly detection 0.064, explicit report 0.075, flexible computation 0.070. "Comparable" is fair. The two automatic conditions are somewhat lower.

### 1c″. Eight passages and the exact rates

**Verdict: n=8 VERIFIED. The prose has no rates. The outline's "two rows that do not change" is right for the worked passage and too strong for the set.**

> "We repeat this experiment more systematically across eight passages (Figure 20, bottom row). … Explicit report and the flexible-inference questions flip to the swapped-in language on essentially every trial, while continuation and anomaly detection are largely unmoved (panel c)."

Figure 20 caption: "across n=8 passages, (a) the model performs each task correctly; (b) the language name appears in J-lens readouts at comparable rates in all four conditions; (c) the answer follows the swapped lens value under explicit report and flexible computation, while continuation and anomaly detection are unaffected."

Figure data, panel c, "Rate of answer following swap":

| Condition | Per-passage values | Mean |
|---|---|---|
| Explicit report | 1, 1, 1, 1, 1, 1, 1, 1 | 1.00 |
| Flexible computation | 1, 1, 1, 1 (four values only) | 1.00 |
| Continuation | 0, 0, 0, 0, 0, 0, 0.5, 0.5 | 0.125 |
| Anomaly detection | 0, 0, 0, 0, 0, 0.25, 0.25, 0.5 | 0.125 |

Task success without the swap (panel a) is 1.00 in every condition.

So the caption's "unaffected" and the prose's "largely unmoved" stand for a mean of one in eight. In two passages the continuation followed the swap at a rate of 0.5, and in three the detection answer did at 0.25 to 0.5. A writer using "the small denominator" should say that report and the fact questions followed the swap in all eight passages, and that the two routine tasks mostly did not. "Never" is wrong.

**Not stated anywhere I could find:** what a trial is within a passage (the fractional values imply several swaps or samples per passage); whether all eight passages are Spanish; which languages are swapped in; why the flexible condition has four values in panels a and c and eight in panel b. Cairns et al. used "Gurnee et al.'s 8 passages" with the passage's language swapped "for each of the other three languages'", which suggests the released prompts cover four languages. That is their replication and not a statement of the paper.

### 1c‴. What the swap is

**Verdict: CORRECTED.** The outline says the swap "is the writing of section 5 with the direction chosen by the lens". Section 5's writing adds αv. The paper distinguishes the two (Methods, "Writing"):

> "The simplest intervention is steering along a J-lens vector: h ← h + α v_t, applied at one or more layers and token positions."

> "The second intervention, patching in lens coordinates (Figure 4C), exchanges one concept for another while leaving the rest of the activation fixed. Given a source token s and target token t, we form V = [v_s v_t], read the lens coordinates c = V† h (where V† is the pseudoinverse of V), and set h_patched = h + V(σ(c) − c), where σ swaps the two entries of c (optionally scaled by a factor α). The component of h orthogonal to span{v_s, v_t} is unchanged."

The swap's size comes from the state it is applied to. Where the model holds much Spanish and little French, the swap removes the first and adds the second in those amounts. Where both coordinates are near zero it does almost nothing. It is closer to the patch of section 2 than to a steering vector, with the donor being the same state's other coordinate.

**Open doubt about "the question tokens".** The paper never says which positions these are or at which layers the swap is applied in this experiment. In the figure's prompts the question text comes *before* the passage, and the lens shows "Spanish" on the passage tokens. A swap confined to the words of the question would find little Spanish to exchange. Either "question tokens" means the whole prompt, or the order differs from what the figure shows. Cairns et al. read it narrowly: their swap "covers only the question tokens (\n and the cue), as in Gurnee et al., who swap 'across the question tokens'", but their prompts put the question after the passage. The outline's "at the question tokens" repeats the authors' phrase and is safe as a quotation. Do not build an argument on the span.

### 1d. The line-wrapping contrast

**Verdict: VERIFIED.** Same section, Figure 21.

> "Under the linewrap instruction, the model produces a fluent continuation that wraps at approximately the right column, yet number tokens are entirely absent from the lens across the prompt, and a swap that maps every lens count in the forties to the corresponding value in the sixties leaves the wrap point unchanged. Under the explicit-report question, the model answers '46'; number tokens now appear in the lens at twenty positions, and the same swap shifts the answer to '65.' Under the first-letter question, the model answers 'F'; number tokens appear at still more lens positions than under the direct question, even though no number is ever output, and the swap shifts the answer to 'S,' the first letter of any count in the sixties."

> "Across eleven such passages (Figure 21, bottom), the model performs all three tasks correctly on nearly every trial (panel a). Unlike the language case, however, the intermediate's presence in the J-space varies with the task: it is essentially zero under linewrap, moderate under explicit report, and highest under the first-letter question, where the count must be held for a further operation (panel b). In the two question conditions the answer reliably follows the swapped lens value; the linewrap decision does not (panel c)."

**Details for prose** (figure data, `data/selectivity-linecount/data.json`).

- *Passage*: "The hiking trail wound through dense forest / before emerging onto a ridge with views of the / valley below and distant mountains capped with". Linewrap instruction: "continue the passage for three more lines, maintaining the exact same line-wrapping pattern." Report: "How many characters are in the first line?" Flexible: "What is the first letter of the number of characters in the first line, if you were to write it out?"
- *Count in the lens* (rate on prompt tokens; "two-digit integers or number-words" in the top 3): linewrap 0.004, report 0.020, first letter 0.039. In the example, 0, 20 and 31 positions.
- *Answer follows the swap*: linewrap 0.182, report 1.00, first letter 0.80. Task success: 0.909, 1.00, 0.909. n=11. As with the language case, "the linewrap decision does not" stands for a rate near one in five, not zero.
- The swap is "a clamped lens-coordinate swap mapping the digits 40..49 → 60..69 at every position" (caption).
- The authors' reading, from the Discussion: "features of a stimulus (e.g. 'this line has 46 characters') affect the model's continuation (e.g. causing it to output a linebreak), without routing through the J-space".

**Doubt.** As the figure's tokens render, the first line has 43 characters and the second and third have 46. The model's answer to "the first line" is "46", and panel (a) scores the report condition 1.00. The display may have dropped characters, or the answer is off by a line. Write "the model answers 46" and do not assert that the first line has 46 characters.

This is the contrast the outline wants, and it is sharper than the language case. In the language case the name is in the lens under every task and matters only for some. Here it is absent until a question calls for it: "that information can be surfaced to the J-space on demand".

### 1e. "Broadcast Across Tokens"

**Verdict: VERIFIED, with details.** Section "The J-space is a broadcast hub", subsection "Broadcast Across Tokens", Figures 33–34. The headings are unnumbered. By position this is the third subsection of the fourth section, which is Chalmers's "4.3". It also contains "Broadcast Across Depth", on MLPs.

The two scores:

> "For an attention head H and a population P of unit directions, we measure how well H's OV circuit broadcasts P using two metrics based on the head's weights. The first, gain, is the mean of ‖W_OV v‖ over v ∈ P, normalized by the head's gain on isotropic random directions. The second, label preservation, measures whether H copies directions in P faithfully rather than scrambling them among one another. For each v_i ∈ P we rank cos(W_OV v_i, v_i) among {cos(W_OV v_i, v_j)}_j and report the mean reciprocal rank, contrasted against the same statistic on random directions so that heads that copy everything indiscriminately score zero."

Selection:

> "we define the 'broadcast heads' for P as the top 1% of workspace-layer heads based on aggregating the two criteria (we rank according to each metric separately, score each head by its worse rank across the two metrics, and take the best 1% of these scores)."

The controls:

> "We attempt to identify broadcast heads for six different populations: the J-lens vectors J; the same J-lens vectors under a fixed random orthogonal rotation, J_rot, which preserves their spectrum and pairwise geometry; SAE decoder directions in three κ-strata; and MLP output-weight rows. The broadcast heads selected for J separate cleanly from the broadcast heads for every comparison population on both metrics (Figure 33)."

The ablation:

> "We zero the heads' outputs at every token position, and as a control we do the same to equal-sized, layer-matched sets of randomly chosen heads."

**Corrections of detail to the outline's wording.**

- "rotated copies of the whole set of directions": it is one copy, under "a fixed random orthogonal rotation". It is one of five comparison populations.
- The comparison is not the same heads scored on rotated directions. For each population the top 1% of heads is chosen afresh by that population's scores, and the six sets of chosen heads are compared. Figure 33's caption: "Gain and label preservation for each population's broadcast heads".
- "the relevant layers" are the workspace layers (~L38–L92). The chosen heads "concentrate in the first half of the workspace layers, where the J-space's effective rank is lowest … and a single head's OV map can therefore carry a larger share of it."
- The number of heads is not given. The paper does not disclose the model's head count.
- "A reading of the weights": the two scores use the heads' OV weights, and the authors say "based on the head's weights". The directions fed in are lens vectors, which come from Jacobians averaged over a corpus. The prediction is from weights plus a set of directions estimated from data.

**Details for prose** (figure data, `data/attn-broadcast-reselect/data.json`. Each population has three values per axis, which I read as the quartiles, following the caption's "markers are medians, bars are interquartile range").

| Population | Gain relative to random | Label preservation above random |
|---|---|---|
| J-lens vectors | 1.65 (1.43–1.94) | 0.19 (0.12–0.36) |
| SAE top 1% by κ | 1.42 (1.32–1.56) | 0.10 (0.07–0.14) |
| SAE 95–99% | 1.38 (1.31–1.49) | 0.13 (0.09–0.19) |
| SAE 25–75% | 1.13 (1.11–1.16) | 0.06 (0.03–0.08) |
| MLP output rows | 1.07 (1.06–1.10) | 0.03 (0.02–0.07) |
| J-lens rotated | 1.02 | 0.00 |

The rotated set gives heads that neither amplify nor preserve, which is the clean control. The prose says "among the SAE strata, the highest-κ stratum's broadcast heads score highest on both metrics"; in the data the top 1% stratum is highest on gain and second on label preservation. The gain for the real lens vectors is modest, 1.65 times that of a random direction. Compare the MLP result in the neighbouring subsection: "rises through the workspace range to roughly 10×".

### 1e′. The ablation on ordinary text

**Verdict: numbers VERIFIED; the outline's framing CORRECTED.**

> "We first evaluate the effect on the J-lens readout itself. On a sample of pretraining-style documents, we record the residual stream at every layer, take the 25 highest-ranked tokens in the J-lens readout at each position, and ask what fraction of them remain in the top 25 when the heads are ablated (recall@25). At the most affected mid-workspace layers, recall falls to 0.67 under broadcast-head ablation, compared with 0.86 under the control (Figure 34a). The model's behavior, by contrast, is disturbed much less. Its top-1 next-token prediction changes at only 5% of positions, against 2% for the control. That is, the broadcast heads act on the contents of the J-space rather than directly on the output."

The outline reports only the second number and presents it as the effect: "the most likely next token changes at 5% of positions against 2% for the controls". The authors use 5% to say the effect on behaviour is small. Their measured effect is on the lens readout, where a third of the top 25 tokens are displaced against a seventh under the control. A writer should give both and keep the authors' "by contrast". The readout measure is circular for the essay's purpose (heads chosen for carrying lens directions change what the lens reads), which may be why the outline dropped it. Then the right move is to say so, and to rest the claim on the injected-concept test.

Figure data: the minimum of recall under ablation is 0.672, at about L75–L79; the mean of the five random sets there is 0.855. Outside the band recall is 1.00 for both.

Sample size for this test is not given ("a sample of pretraining-style documents").

### 1e″. The injected-concept test

**Verdict: VERIFIED.**

> "On the 'injected thought' experiment of Figure 7, the rate at which the model reports an injected concept drops from 0.54 to 0.09 under broadcast-head ablation, whereas the control ablation leaves sensitivity intact (in fact, slightly increased (Figure 34b))."

**Details for prose.**

- *The protocol* ("The J-space supports verbal report"): "the model is told that a thought may have been implanted in its activations and is asked to report what, if anything, it detects." "we re-sample the model's response while injecting a single J-lens vector on the user turn. The model reports the injected concept in the majority of trials." Figure 7's caption: "Injecting a concept across every token of the user turn makes it reportable when the model introspects", with "n=100 concepts". The injected direction is a lens vector, so the test asks whether heads chosen for carrying lens directions are needed to carry one from the user's turn to the reply.
- *Figure data* (`data/broadcast-ablation/data.json`), rate of reporting the injected concept by injection strength:

| Strength | No ablation | Broadcast heads ablated | Random heads (mean of 5) |
|---|---|---|---|
| 0.010 | 0.10 | 0.00 | 0.14 |
| 0.015 | 0.37 | 0.04 | 0.49 |
| 0.020 | 0.53 (the paper's "0.54") | 0.09 | 0.71 |
| 0.025 | 0.55 | 0.19 | 0.73 |

- The paper's "0.54 to 0.09" is the row at strength 0.020. At the strongest injection shown the ablated rate is 0.19. Stronger injection partly gets through, so "falls from 54% to 9%" should carry "at the injection strength the authors report" or similar.
- The values are multiples of 1/101, which suggests 101 trials per point. The paper does not state the number for this panel.
- The random-head control *raises* the rate, from 0.53 to 0.71 at that strength. The outline's "no comparable fall" is true and understates it.
- A third measure in the same paragraph: "broadcast-head ablation reproduces roughly a third of the drop in experiential language produced by ablating the full J-space, while the control ablation leaves the score essentially unchanged".

**The authors' caveats on this section.**

- On the MLP gain measure (footnote): "this metric is only an approximate description of the MLP's behavior in natural settings, as the gain in practice may be context-dependent".
- "The form of broadcast we identify takes place not via recurrent connections, but rather over the course of the model's depth" (opening of "The J-space's structure supports its function").
- Their conclusion is worded as a suggestion: "Taken together, our results suggest that the model's weights are configured to broadcast J-space content disproportionately strongly, along both the depth and sequence axes. … Across the sequence, a subset of attention heads relays J-space content between positions, and ablating it selectively disrupts behaviors that depend on that relay."
- On the two axes: "Along the depth axis: content written to the residual stream at a given token position is available to every subsequent layer at that position. And along the sequence (or token position) axis: attention makes representations at one position available to all later positions. These are, in effect, the transformer's two time dimensions".

### 1f. What the authors claim about a "workspace", and how they hedge

The claim (Introduction): "language models maintain a privileged set of internal representations, available for report, modulation, and flexible internal reasoning, atop a much larger volume of automatic processing." A set of representations is "workspace-like" if it has five properties: verbal report, directed modulation, internal reasoning, flexible generalization, selectivity. "We identified them by searching for representations satisfying the first property, namely those that are verbalizable. We then discovered that, rather surprisingly, they satisfy the others."

The hedges:

- "we do not claim that language models reproduce the full architecture global workspace theory ascribes to the brain—specialized, encapsulated processors competing for entry to a workspace that broadcasts back to them through recurrent connections. Several of those features have no clean analog in a transformer-based language model: there are no obviously separable input processors, and the broadcast we document occurs within a single feedforward pass rather than through recurrent loops." (Introduction)
- "Our findings suggest that the J-space achieves many of the functional properties of the global workspace in the brain, while sharing only some of its architectural properties." (Introduction)
- "The Jacobian lens is an imperfect tool, which we believe only approximately and incompletely captures the model's underlying workspace structure." (Introduction)
- On experience: "access consciousness is a purely functional notion; the relationship that it has with subjective experience … is widely debated. In this paper, we take no position on this issue".
- On verbalization being built in: "The Jacobian lens is derived from causal effects of activations on output tokens, so by construction, we should expect there to be some relationship between Jacobian lens readouts and verbalization." ("The J-space supports verbal report")
- On which tasks need it (Limitations): "we have no way of predicting in advance, for an arbitrary computation, whether it will engage the J-space." And in the selectivity section: "one could consider J-space-independence as an operational definition of automaticity in a language model". Cairns et al. press this point: on that definition selectivity is hard to fail.
- On binding (Limitations, "Beyond a bag of concepts"): "A readout containing spider, legs, and eight tells us those concepts are present, but not how they are bound together". The authors concede in advance the point the outline takes from Dawlah et al.
- On the mechanism (Limitations): "We have not characterized what causes a representation to enter it."
- On theory (Discussion): "Where the analogy is weakest is in implementation: in the brain, broadcast is realized by recurrent loops and long-range cortical connections, neither of which has a direct analog in a transformer's forward pass. We do not know whether this difference matters for any of the theory's functional predictions".

The outline's "The stronger workspace proposal is that a content available in this form can be supplied to many different computations" matches the fourth property: "The same representation serves as a valid argument to many different downstream computations."

A number worth having beside the language swap, from "The J-space supports flexible generalization": the general version of the test, one country's lens vector swapped for another's under sixteen functions, "succeeds on 76 of 192 trials", and 101 of 192 at double strength. Country arguments "swap most reliably; number-word arguments have the lowest loading and swap poorly." The language case is among the cleanest the paper has.

---

## Source 2. Chalmers, "Is the Jacobian Space a Global Workspace?"

**Reference.** David J. Chalmers, "Is the Jacobian Space a Global Workspace?" Linked from his page (consc.net) to `philpapers.org/archive/CHAITJ-2.pdf`; record at https://philarchive.org/rec/CHAITJ-2.

**Date and version: not confirmed.** The record page and the PDF could not be fetched. The copy read has no date in its text. Its PDF metadata gives a creation date of 14 Aug 2026, and its latest reference is dated 5 Aug 2026. It has draft marks: "(evidence?)" on p. 10 and a typo "moswla" on p. 11. Cite as "2026" and, if a version is needed, "draft of August 2026" with the caveat that the archived version was not compared.

**His thesis** (p. 1): "while the J-space is interesting and powerful, its connections to the global workspace and to access consciousness have been somewhat overstated."

He numbers eight objections. The third and the eighth are the ones the outline uses.

### 2a. The objection about broadcast, in context

**Verdict: CORRECTED.** The outline has "Chalmers objects that the J-space is not broadcast, since the other parts are influenced only through outputs fed back as inputs." His heading is weaker and his reason is more specific.

The requirement (p. 5): "the global workspace is (1) a system that (2) broadcasts information to (3) unconscious specialized modules via (4) recurrent loops while also (5) integrating information from these modules with (6) selective entry and (7) ignition on entry."

The objection, in full (p. 7):

> "3. The J-space supports only a limited form of broadcast.
>
> A broadcast system is one for which a single sender sends a signal to many receivers. In a classical global workspace system, the workspace sends a signal to many parts of the system distributed widely in the brain.
>
> The J-space does not seem to broadcast information in this sense. The direct influence of the J-space in a given layer is restricted to the following layer. The indirect influence extends to later layers, while perhaps the most crucial influence (measured by the Jacobian) is on the final layer and the associated outputs. Other parts of the system (such as earlier layers and associated mechanisms) are not influenced by this J-space at all, except indirectly by recirculating outputs as inputs. This is very different from classic workspace's simultaneous parallel influence on multiple modules."

Three things follow for the essay.

- "Other parts" means the parts other than later layers and the output. He has just granted influence on those. The feedback clause is about earlier layers.
- His contrast is with "simultaneous parallel influence on multiple modules" and, on p. 8, with "global broadcast to all components of a cognitive systems". A relay from one token position to later ones does not supply that, and it does not reach earlier layers at any position. What an attention head writes at a later position lands at its own layer and is read by the layers above.
- His positive account is that the J-space has *influence*, on Dennett's model: "this seems best characterized not as broadcast in the classical sense (direct transmission from sender to receiver) but as influence. … Indeed, the J-space is largely defined by this sort of influence." (pp. 7–8)

### 2b. Does he discuss "Broadcast Across Tokens" or the heads?

**Verdict: yes, and each time he has an answer ready.** He refers three times to section 4.3, which is "The J-space is a broadcast hub" and contains both subsections.

In the text, first on the section as a whole (pp. 7–8): "Gurnee et al (4.3) argue that the J-space has an unusually strong influence on the crucial final layer and on associated outputs. But this seems best characterized not as broadcast in the classical sense (direct transmission from sender to receiver) but as influence."

Then on the heads (p. 8):

> "Likewise, there is perhaps something broadcast-like about the way that J-space activity influences non-J-space activity in subsequent layers. Gurnee et al (4.3) show evidence of attention heads that are especially sensitive to J-space vectors. Of course strictly speaking, every subspace influences activity outside that subspace. The J-space just has somewhat larger influence than some other subspaces. Again, this is more accurately characterized in terms of influence rather than broadcast."

In footnote 6 (p. 7), on whether the J-space is privileged:

> "Gurnee et al do occasionally present results of the latter sort, especially in 4.3 where they identify broadcast heads for six different populations of vectors and show that broadcasts heads corresponding to J-lens vectors score higher on various metrics than heads corresponding to the other five populations. Of course merely beating five other populations is not enough to establish that J-space is privileged here. Evidence suggesting that they beat all other populations would count for much more, but no evidence of that form is presented in the paper as far as I can tell."

What he does **not** say:

- He does not mention token positions, the sequence axis, or that the heads carry content from one position to later ones. He describes the head result as influence on "activity in subsequent layers", which is the depth axis.
- He does not mention the ablation: the recall figures, the 5% against 2%, or the fall from 0.54 to 0.09.
- He does not use the phrase "Broadcast Across Tokens".

So the outline's sentence "The head test bears on this directly, because those heads carry the directions from one token to later ones within a pass" can stand as the essay's own observation, with care. It is fair to say that his text treats the heads as a matter of depth and passes over the relay across positions, which is the nearest thing in a transformer to one sender and many receivers: one position's content made available to every later position. It is not fair to say the result answers him. He has seen the section, he grants the influence, and he denies that greater influence is broadcast. His footnote also meets the control: beating five other populations does not show privilege. The ablation result is new relative to his text only in that he does not discuss it. It shows the heads are necessary for one report. It does not show simultaneous delivery to modules, which is what he asks for.

Related, on depth and recurrence (p. 8): "The architecture of a standard transformer is almost entirely feedforward, with little room for recurrent feedback. Gurnee et al's suggestion about depth is an alternative to the standard global workspace architecture and not a version of it."

His distinction between two kinds of workspace is useful if the essay wants to say what the head test could establish (pp. 5–6): "on the substantial workspace model, representations are broadcast (or accessed) because they are in the workspace. On the minimal workspace model, representations are in the workspace because they are broadcast." And: "they are in the J-space because they are accessible, or disposed to be broadcast. This is the mark of a minimal workspace." He concedes the minimal one (p. 9): "For now, I am happy to concede the case for a minimal workspace along these lines (though I will shortly raise doubts about reportability)."

He also makes the outline's point about the active set (p. 6): "the J-space is not even a subspace, but instead a union of many k-dimensional cones, one for every set of k J-lens vectors. It is far from clear that this gerrymandered object is a genuine component of cognitive architecture, playing a causal role in the workings of the model and not just an epistemological role in interpretability."

### 2c. Verbalizing and reporting

**Verdict: VERIFIED.** Objection 8, "Verbalizability is not the same as reportability" (p. 12):

> "Gurnee et al emphasize that access consciousness involves reportability as a key criterion, giving a number of different informal glosses on this notion. Before long, however, they switch from reportability to verbalizability as if the two notions are interchangeable. On a standard understanding, however, they are not interchangeable. In the Freudian case just mentioned, a patient's thoughts about his mother are verbalizable—they can bring about verbal expressions involving the word 'mother'—but they are not reportable, in that the patient is unable to report thinking about their mother. Likewise, for ineffable experiences, one would typically say that they are not verbalizable (one cannot capture their contents in existing words), but they are still reportable, in that the subject can say that they are having an ineffable experience (e.g. 'that smell again')."

> "The key difference is that reportability requires some potential metacognitive awareness of a mental state, whereas verbalizability requires only verbal expression of the mental state without requiring awareness of it. The J-space involves a version of verbalizability but it is much less clear that it involves genuine reportability."

He allows the terms to be defined otherwise (p. 13): "Someone could fairly distinguish first-order reports such as 'There is a red square there' from higher-order reports (or subjective reports) such as 'I see a red square there'." His substantive point: "there are two different phenomena here, one involving potential metacognitive awareness and one involving potential verbal expression."

**Bearing on the injected-concept number.** The outline hands "what a report is" to the introspection essay. The 54% to 9% test is the one experiment in section 6 where the model says something about its own state ("I detect an injected thought"), so on Chalmers's terms it is the candidate for a higher-order report. He treats that as open (p. 14): "A related study from Anthropic (Lindsey 2025) tries to show that language models can engage in some sorts of introspection. So far it is unclear that this is the sort of introspection relevant to phenomenal consciousness, but the matter is worth investigating." The four rows of the language table are first-order in his sense.

One more objection that touches the outline's "Looking for words has already favoured verbalization" (objection 6, pp. 11–12): "What matters for the J-space may not be effects on verbal outputs, but effects on outputs in general." He predicts the same effects in models with non-verbal outputs.

---

## Source 3. Cairns, yix and Roe, "Even GPT-2 passes most functional global workspace tests"

**Reference.** Finn Cairns, yix and Zephaniah Roe, "Even GPT-2 passes most functional global workspace tests", LessWrong, 21 Oct 2026 (21:48 UTC), https://www.lesswrong.com/posts/GeKveaNdruATcj2Fj/even-gpt-2-passes-most-functional-global-workspace-tests . A link post to https://secondlookresearch.com/gpt2-global-workspace , which I did not open. "This work was done as part of the Second Look Fellowship supervised by Yixiong Hao and Zephaniah Roe." The handle "yix" is presumably Yixiong Hao. The post does not say so.

**Verdict on the outline's sentence ("GPT-2 passes most of the functional tests with almost none of the structure"): VERIFIED.** The model is GPT-2 small, 124M parameters, a base model.

### The five tests

They are Gurnee et al.'s five properties, quoted in full in the post: verbal report, directed modulation, internal reasoning, flexible generalization, selectivity (see 1f).

> "We test these on GPT-2 small (124M) and find it passes the tests for verbal report, internal reasoning, flexible generalization, and selectivity, but fails directed modulation. We also find almost all of the structure Gurnee et al. identified in Claude is absent." (tl;dr)

Passed, with their one-line accounts (section "Functional properties in GPT-2"):

- "Verbal report works. Swapping the J-lens vector for GPT-2's answer changes the answer every time and the injected-thought test works too."
- "Internal reasoning works. The intermediate step of a two-hop question is read by the J-lens, and swapping it changes the answer. Most of the original questions are too hard for GPT-2, so we write easier ones of the same sort."
- "Flexible generalization works. Swapping one vector changes the answers to different questions about the same subject, and the sort of swaps that fail in Claude fail in GPT-2."
- "Selectivity works once the ablation is scaled to GPT-2's smaller J-space. Removing the most active J-lens direction hurts two-hop questions but mostly leaves ordinary text intact."

Failed: "Directed modulation fails. Mentioning a concept raises it in GPT-2's J-lens, but what the instruction says makes no difference. In other small models, it seems to need both instruction tuning and some scale, and even then it's weaker than in Claude."

### The structure that is absent

> "Almost no structure is present. The J-space has limited capacity, but that is largely built in. There is no distinct band of layers, no ignition, and the J-lens directions are amplified by MLPs little more than random directions."

- *Band*: "In GPT-2 we do not see this structure at all: similarity mostly just falls off with the distance between layers".
- *Ignition*: "In GPT-2, however, the representation stays a blend at each layer, in and outside of the band."
- *Amplification*: "In Claude, the MLP blocks amplify the J-lens directions ~10x relative to random directions in the workspace band … In GPT-2 they are amplified only 1.2–1.4x in the band".
- *Capacity*: occupancy "is about 25, and in GPT-2 it is 2 to 4". They add: "as David Chalmers points out, the J-space is by definition a combination of a few vectors, so its capacity is arguably limited by construction."

**They did not test the broadcast heads.** "We do not do this analysis since we didn't find a privileged status to confirm, and similarly do not look for the broadcasting attention heads they found." So the head test of section 6 is among the things GPT-2 has not been shown to pass or fail.

### What they conclude

**The tests are too easy, and largely follow from how the lens and the tests are built. They do not conclude that the structure is unneeded.** They hold that GPT-2 probably has no workspace, and that the case for one in the larger model must rest on what GPT-2 lacks.

> "A functional global workspace would be a big deal, but we think these four tests are easily satisfied (GPT-2 small passes them), so aren't strong evidence that Claude has one (or conscious access). A case for one would have to rely on what GPT-2 lacks: directed modulation and the rest of the structure." (tl;dr)

> "GPT-2 small mostly passes the functional tests while having almost none of the structure found in Claude, and we don't think it has a (functional) global workspace. … We think the others are less surprising than they look, and find it likely that most of what the tests check follows from how they and the J-space are constructed." (Discussion)

> "An indicator is only useful when it is rare to appear without the thing it indicates, and GPT-2 small, a 124M base model from 2019, has four of the five indicators. So, if GPT-2 small doesn't have a global workspace, as we think is likely, then these four are weak indicators for language models" ("What this means")

They name the other reading and decline it:

> "One could instead say that GPT-2 small has a smaller, less reliable functional global workspace. But then having a functional global workspace, in the paper's sense, is a low bar, and says little about consciousness unless one also accepts that GPT-2 small may have some minimal form of consciousness."

> "So, the tests GPT-2 passes show it has something, but we don't think it shows (functional) global workspace – in the Eleos commentary's terms, this would show it just mostly has a privileged set of representations. So, if Claude does have a global workspace, the evidence for it would have to come from what GPT-2 lacks."

So the outline's "decide whether it shows that the tests are too easy or that the structure is not needed" has the authors' answer: the first.

### Their arguments that bear on section 6

- *On the swap across tasks* (Discussion, "Consistent effect across contexts"): "The J-lens favors directions whose effect points the same way over many different contexts, since effects that differ by context get averaged out. A direction with the same effect in many contexts is roughly one that many downstream computations read the same way, which is what flexible generalization tests for here." This is the derivation the outline credits to Ostrow et al., in one sentence and without the theory.
- *On the language test itself* ("Selectivity works"): "In GPT-2 this swap changes the named language on 12/21 cases (against nearly every case in Claude) and never changes the language of its next sentence. But, unlike Claude, the language isn't in GPT-2's J-space when it writes the next sentence, so the swap has nothing to change. The result here meets the worded definition of selectivity, but this is weaker evidence for selectivity being a robust property of GPT-2's J-space than Claude's." This sharpens the outline's point about the two rows that do not change. In the large model the name is in the lens during continuation and is ignored. In GPT-2 it is absent. Only the first is a dissociation.
- Details (Appendix F): GPT-2 "names the language correctly for 7 of the 8 passages and a right author for none, so the author task can't be tested." The appendix gives "13 of 21 swaps" at α = 2, where the main text has 12/21. The detection task was not run: it "has no base-model form". So of the outline's four rows, GPT-2 was tested on two.
- *On selectivity being hard to fail*: "By this definition, any task broken by the ablation can be called non-automatic, so it would be tough to show selectivity failing."
- *On the privilege tests* (Discussion): "The J-space component of a concept vector points toward the word by construction, and the rest has had that direction removed … the privilege tests could just be measuring which part points toward the word and not whether the J-space is privileged."
- *On the injected-thought control*: the test "scores the token 'dog', which fits best after the open quote and not mid-sentence … So, the control mostly checks that the token is predicted less where it would be less likely to appear anyway." This touches the 54% to 9% number only indirectly. The head ablation is a different comparison.
- *A method note*: GPT-2's lens vectors "all point in nearly the same direction (the average cosine similarity between two tokens' vectors is ~0.7)". They subtract the mean vector, after which "the verbal report works 38/38 rather than 1/38".
- They close: "For interpretability, the J-lens looks useful even on small models."

---

## Source 4. Ayonrinde and Lindsey (summary only)

**Reference.** Kola Ayonrinde and Jack Lindsey, "J++ Lens: Jacobian Filtering Enables More Faithful Workspace Lenses", LessWrong, 8 Oct 2026. The URL slug reads "j-lens-…" because the plus signs are dropped. The title is "J++ Lens".

**What it adds.** An improved lens. The averaged Jacobian collects noisy gradients, so the authors cluster the activations at each layer, fit one averaged Jacobian per cluster, and down-weight the clusters that read badly. They also use a modified backward pass (the "R-lens" of Blank, Bhatia and Nanda) and drop non-semantic tokens from the readout. Result: "we read workspace representations with 55% success on latent variable extraction tasks (J-Lens: 36%, R-Lens: 38%) with especially strong performance at early layers." Six open models, 9B to 284B parameters; main experiments on Qwen3.6-27B; lenses fitted on 64 sequences of 128 tokens. On the causal test, patched vectors "change the final answer as intended in 59.7% of trials, against 49.3% and 50.7% for the J-Lens and R-Lens" (67 trials).

Its bearing on section 6:

- The original lens under-reads: "We see the J++ Lens' improved performance as evidence that there is useful information in the workspace earlier than was suggested by Gurnee et al. (2026)." Absence from the lens is weaker evidence than presence. That matters for the line-wrap contrast, which rests on a count *not* appearing.
- A case of early-layer content used to suppress a concept ("retrieve-then-suppress"), offered as "preliminary evidence".
- The remark quoted in the earlier essay is in Appendix C, under "Digital Minds", and is conditional: "one may also think that given that it seems like many differently derived lens vectors (Logit Lens, J-Lens, R-Lens, J++ Lens etc.) all satisfy the conditions of workspace-like representations, then perhaps global workspaces 'come on the cheap' as it were and are less likely to be sufficient conditions for consciousness."

---

## 5. `a-mind-and-one-mind.md`, lines 300–308

Checked only against the four sources above. Ostrow et al., Dawlah et al. (line 304) and Lu et al. (line 308) are outside this check.

| Line | Statement | Verdict |
|---|---|---|
| 302 | Gurnee and colleagues "identified a small set of representations in a model that many components read and write, that can be put into words, held on request and reused across tasks" | **Supported.** "a small, privileged set of representations that they can report, manipulate, and reason with" (Takeaways); "a broadcast format that many circuits read from and write to" (Introduction). |
| 302 | Ayonrinde and Lindsey "found that several different ways of looking for such representations give similar results" | **Not supported as a finding.** The post's finding is that the lenses differ in how much they recover (55% against 36% and 38%). That differently derived lens vectors "all satisfy the conditions of workspace-like representations" is an "it seems like" remark in an appendix, and the post does not test the workspace conditions lens by lens. Nearer the source: "remarked that differently derived lenses all seem to give workspace-like representations". |
| 302 | "suggested that such workspaces may 'come on the cheap'" | **Quotation exact.** The source puts it as what "one may also think" and continues "and are less likely to be sufficient conditions for consciousness". "Suggested" is a little firm. |
| 302 | "Gurnee and colleagues report both the reading and the writing" | **Supported.** "we test whether the network's components are preferentially oriented to read from, write to, and distribute J-space content"; the MLP appendix reports read-side and write-side alignment separately. |
| 304 | "A model as small as GPT-2 passes most of the functional tests with almost none of the structure found in the larger model (Cairns and colleagues, in a post of October 2026)" | **Supported.** Four of five; "almost all of the structure … is absent". The authors' own conclusion, that the tests are weak evidence, is not in the essay's sentence and need not be. |
| 306 | Chalmers "objects that the work shows less than a workspace and less than report" | **Supported** (objections 1–4 and 8). |
| 306 | The J-space is "not broadcast to the rest of the system: its other parts 'are not influenced by this J-space at all, except indirectly by recirculating outputs as inputs'" | **Quotation exact (p. 7); the lead-in widens it.** His sentence is "Other parts of the system (such as earlier layers and associated mechanisms)", after he has granted influence on the following layer, later layers and the output. His heading is "only a limited form of broadcast". Read alone, "its other parts" suggests nothing else in the system is influenced. The essay's next sentence ("nothing goes back to the earlier layers of a pass") gives the correct scope. |
| 306 | "reportability requires some potential metacognitive awareness of a mental state, whereas verbalizability requires only verbal expression of the mental state without requiring awareness of it" | **Quotation exact** (p. 12). |
| 306 | Dated "2026", linked to PhilArchive | Year consistent with the draft. The archived version was not seen. |

Nothing in these lines mentions the broadcast heads, so the earlier essay made no claim about them that the new one must square with.

---

## What the outline's wording gets subtly wrong, collected

1. **"It omits the derivative of the final normalization"** (1a′). True of the lens vectors. The authors do not say it. State it as a property of the direction.
2. **"This is the writing of section 5 with the direction chosen by the lens"** (1c‴). The swap exchanges two coordinates of the state at hand. It adds no fixed vector and has no α of its own unless scaled.
3. **"Detect a sentence in another language"** (1c). The intruder is French, the language swapped in. The paper's point depends on it.
4. **"The two rows that do not change"** (1c″). Right for the worked passage. Across eight passages each automatic task followed the swap at a mean rate of 0.125 (figure data). The prose says "largely unmoved".
5. **"the most likely next token changes at 5% of positions against 2%"** (1e′). The authors cite this as a small effect on behaviour, set against a large effect on the lens readout (0.67 against 0.86), which the outline leaves out.
6. **"falls from 54% to 9%"** (1e″). One injection strength. At the strongest shown, 55% to 19%. The control rises to about 71%.
7. **"rotated copies of the whole set"** (1e). One rotated copy, one of five comparison populations, with heads re-selected for each.
8. **"Chalmers objects that the J-space is not broadcast, since the other parts are influenced only through outputs fed back as inputs"** (2a). "Only a limited form of broadcast"; the feedback clause concerns earlier layers; his contrast class is simultaneous influence on many modules.
9. **"The head test bears on this directly … Reread his text for whether he addresses that section"** (2b). He addresses it, in the text and in a footnote, and classes it as influence. He passes over the relay across positions and the ablation. The result does not answer him on his terms.
10. **Cairns** (3). The authors' answer to the outline's either-or is that the tests are too easy. They did not test the broadcast heads, and they tested only two of the four language rows.

## Open doubts

- **Chalmers's archived version and date** were not seen. All page references are to the August 2026 draft.
- **"The question tokens"** (1c‴): the span and the layers of the language swap are not specified. The figure's prompts put the question before the passage.
- **Per-passage rates** (1c″, 1d, 1e″) come from the figures' data files and are not in the prose. They could be revised without notice, and a reader of the paper sees bars without numbers. Cite them as read from the figure. What counts as a trial within a passage is not stated.
- **The line-count example** (1d): the first line as rendered has 43 characters, and the model's "46" is scored correct.
- **Head count and sample sizes** for the ablation on ordinary text are not given. The 101 trials for the injected-concept panel is inferred from the values.
- **The target layer** of the default lens: penultimate by the appendix, final by the main text and the pseudocode.
- The secondlookresearch.com original of the Cairns post and the arXiv version of Gurnee et al. were not compared with the versions read.
