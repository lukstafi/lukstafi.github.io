# Interpretability theses: literature check, 21 December 2026

Scope: the standing literature behind three theses of the planned interpretability synthesis, and the philosophy items that section 9 of [renormalization-deep-learning-dossier.md](renormalization-deep-learning-dossier.md) left unread. Work published after 26 October 2026 is in the sibling report, [interpretability-freshness-2026-12-21.md](interpretability-freshness-2026-12-21.md), and is cited here only by pointer.

The theses are numbered as in the brief: 1 is polysemy against homonymy, 3 is mapping against certifying, 4 is the subspace that survives retraining. Addendum A.3 of [architecture-interpretability-and-audit.md](architecture-interpretability-and-audit.md) numbers them differently.

## Evidence labels

- **[P]** read in the primary text, from a downloaded file; the section or page follows.
- **[A]** abstract or publisher record only.
- **[S]** from a secondary source, which is named.
- **[I]** my inference.
- **[U]** recalled and not verified.

"By search" after [P] means that I searched the full text for the stated terms and read around the hits, and did not read the paper through.

Method: PDFs and HTML were fetched with `curl` into `/private/tmp/claude-501/s/063870190136/scratchpad/interp-theses/dl/` and read as text (`pdftotext`). The directory will not survive a reboot. Quotations are verbatim from those files. Where `pdftotext` dropped a hyphen at a line break or garbled a symbol, I restored it and nothing else. No journal version was compared with a preprint.

---

## 1. Summary

**Thesis 4 (a real feature is a subspace that survives retraining).** Most of it is in print, in pieces. Li et al. wrote in 2015 that subspaces "are common to multiple networks" while "the specific basis vectors learned are not". Kunin et al. (2019) proved for linear autoencoders that the subspace is learned and that weight decay selects the axes. Brown, Vyas and Bansal (2023) separated a privileged basis from a convergent one. Gerasimov et al. (2026) titled a paper "Unstable Features, Reproducible Subspaces". Joshi et al. (2026) write "A feature is simply a subspace". Shi et al. (October 2026) call the freedom a gauge. New: the statement as a criterion of reality, placed as the admissibility clause of a causal abstraction, with axes sorted by what selected them. Strongest objection: retraining can change the algorithm and not only the basis (Zhong et al.; McCoy et al.), and a subspace can recur because the data put it there (Heap et al.).

**Thesis 1.** Interpretability defines "polysemantic" by *unrelated* inputs, which is the linguist's homonymy. Nobody found draws the polysemy/homonymy line for units; Ait Hou and Hwa (2026) come nearest. Rodd's 2004 model supplies a runnable test. Strongest objection: relatedness is graded, and the classical tests separate senses from vagueness, not polysemy from homonymy.

**Thesis 3.** Wholly in print: Nanda (May 2025), Sharkey et al. (2025), Anthropic's "existence proofs" (March 2025). Objection: almost nobody still claims certification; Amodei's "MRI for AI" is the surviving target.

**Philosophy.** Batterman and Rice say the renormalization group "provides the relevant modal structure" and that the invariance is "not a case of invariance under causal interventions". Lange and Reutlinger answer that shared features explain it. The essay can use either reading.

---

## 2. Thesis 4: the subspace that survives retraining

### 2.1 Sources read

| Source | Read |
|---|---|
| Roeder, Metz and Kingma, [arXiv 2007.00810](https://arxiv.org/abs/2007.00810) | abstract, §1, §3 with Theorem 1 |
| Khemakhem et al., iVAE, [arXiv 1907.04809](https://arxiv.org/abs/1907.04809) | abstract |
| Khemakhem et al., ICE-BeeM, [arXiv 2002.11537](https://arxiv.org/abs/2002.11537) | abstract; definitions and the non-negativity passage by search |
| Marconato et al., [arXiv 2410.23501](https://arxiv.org/abs/2410.23501) | abstract, §1 |
| Reizinger et al., [arXiv 2410.21869](https://arxiv.org/abs/2410.21869) | abstract |
| Méloux et al., [arXiv 2502.20914](https://arxiv.org/abs/2502.20914) | abstract, §1 |
| Kunin et al., [arXiv 1901.08168](https://arxiv.org/abs/1901.08168) | abstract, §1 |
| Elhage, Lasenby and Olah, [Privileged Bases](https://transformer-circuits.pub/2023/privileged-basis/index.html) | whole text |
| Elhage et al., [Toy Models of Superposition](https://transformer-circuits.pub/2022/toy_model/index.html) | passages on privileged bases, polysemanticity, enumeration, by search |
| Maes et al., [arXiv 2410.19964](https://arxiv.org/abs/2410.19964) | abstract |
| Godfrey et al., [arXiv 2205.14258](https://arxiv.org/abs/2205.14258) | abstract |
| Brown, Vyas and Bansal, [arXiv 2307.12941](https://arxiv.org/abs/2307.12941) | abstract, §§1–4 around search hits |
| Li et al., [arXiv 1511.07543](https://arxiv.org/abs/1511.07543) | abstract, §1 |
| Raghu et al., SVCCA, [arXiv 1706.05806](https://arxiv.org/abs/1706.05806) | abstract, §§1–2 by search |
| Kornblith et al., CKA, [arXiv 1905.00414](https://arxiv.org/abs/1905.00414) | abstract |
| Davari et al., [arXiv 2210.16156](https://arxiv.org/abs/2210.16156) | abstract |
| Ding, Denain and Steinhardt, [arXiv 2108.01661](https://arxiv.org/abs/2108.01661) | abstract, §1 |
| Gurnee et al., [arXiv 2401.12181](https://arxiv.org/abs/2401.12181) | abstract, §1 |
| Huh et al., [arXiv 2405.07987](https://arxiv.org/abs/2405.07987) | abstract; §6 by search |
| Shi et al., [arXiv 2610.20286](https://arxiv.org/abs/2610.20286) | abstract, §1, Theorem 2 and the paragraph after it |
| Bansal, Nakkiran and Barak, [arXiv 2106.07682](https://arxiv.org/abs/2106.07682) | abstract |
| Paulo and Belrose, [arXiv 2501.16615](https://arxiv.org/abs/2501.16615) | abstract, start of §1 |
| Lan et al., [arXiv 2410.06981](https://arxiv.org/abs/2410.06981) | abstract, method passages by search |
| Bricken et al., [Towards Monosemanticity](https://transformer-circuits.pub/2023/monosemantic-features/index.html) | summary of results; the section on model against data, by search |
| Lindsey et al., [Sparse Crosscoders](https://transformer-circuits.pub/2024/crosscoders/index.html) | introduction, §4 opening |
| Song et al., [arXiv 2505.20254](https://arxiv.org/abs/2505.20254) | abstract |
| Gerasimov et al., [arXiv 2606.12138](https://arxiv.org/abs/2606.12138) | abstract, §1, related work, §6 |
| Leask et al., [arXiv 2502.04878](https://arxiv.org/abs/2502.04878) | abstract |
| Bhalla et al., [arXiv 2604.28119](https://arxiv.org/abs/2604.28119) | abstract |
| Engels et al., [arXiv 2405.14860](https://arxiv.org/abs/2405.14860) | abstract, §3.1 |
| Joshi et al., [arXiv 2602.16698](https://arxiv.org/abs/2602.16698) | abstract, notation, §4.2, the appendix entry "Subspace ≠ Coordinates" |
| Cain, [arXiv 2603.06774](https://arxiv.org/abs/2603.06774) | abstract |
| Javidnia, [arXiv 2603.00824](https://arxiv.org/abs/2603.00824) | abstract |
| Williams et al., [arXiv 2506.18852](https://arxiv.org/abs/2506.18852) | abstract, §2.1, start of §2.2 |
| Chughtai and Bushnaq, [Activation space interpretability may be doomed](https://www.lesswrong.com/posts/gYfpPbww3wQRaxAFD/activation-space-interpretability-may-be-doomed) | summary and introduction |
| Bushnaq et al., [arXiv 2405.10927](https://arxiv.org/abs/2405.10927) and [2405.10928](https://arxiv.org/abs/2405.10928) | abstracts |
| Sutter et al., [arXiv 2507.08802](https://arxiv.org/abs/2507.08802) | abstract; by search for seeds, transfer, generalisation |
| Geiger et al., [arXiv 2301.04709](https://arxiv.org/abs/2301.04709) | by search only |
| Makelov, Lange and Nanda, [arXiv 2311.17030](https://arxiv.org/abs/2311.17030) | abstract |
| Zhong et al., [arXiv 2306.17844](https://arxiv.org/abs/2306.17844) | abstract |
| Chughtai, Chan and Nanda, [arXiv 2302.03025](https://arxiv.org/abs/2302.03025) | abstract |
| McCoy, Min and Linzen, [arXiv 1911.02969](https://arxiv.org/abs/1911.02969) | abstract |
| D'Amour et al., [arXiv 2011.03395](https://arxiv.org/abs/2011.03395) | abstract |
| Frankle et al., [arXiv 1912.05671](https://arxiv.org/abs/1912.05671) | abstract |
| Entezari et al., [arXiv 2110.06296](https://arxiv.org/abs/2110.06296) | abstract |
| Ainsworth, Hayase and Srinivasa, [arXiv 2209.04836](https://arxiv.org/abs/2209.04836) | abstract |
| Heap et al., [arXiv 2501.17727](https://arxiv.org/abs/2501.17727) | abstract, start of §1 |
| Pashakhanloo and Zavatone-Veth, [arXiv 2605.21324](https://arxiv.org/abs/2605.21324) | abstract |

Zhou and Klindt (arXiv 2610.20851) was not reread, as instructed.

### 2.2 Identifiability up to a linear map

**The base result is Roeder, Metz and Kingma.** A family of discriminative models, whose output probability is a normalized exponential of an inner product between a data representation and a context representation, is "identifiable in function space, up to a linear indeterminacy". [P: abstract] Theorem 1 says that two parameter settings with the same output distribution have representations related by invertible matrices. [P: §3] The premise is a diversity condition on the contexts. [P: §3]

The paper states its motive as reproducibility across training runs: "every time we learn the representation function, it is approximately the same, regardless of small deviations in the initialization of the parameters or the optimization procedure." [P: §1] Its Figure 1 shows two word-embedding models from different runs, where "different representation functions, learned on the same data distribution, live within linear transformations of each other." [P: Figure 1 caption]

So the theorem is already about retraining. Two runs that reach the same output distribution are two members of one equivalence class, and the class is the orbit of an invertible linear map. [I]

**The nonlinear-ICA line supplies the stronger class.** Khemakhem, Kingma, Monti and Hyvärinen show that a deep latent-variable model is identifiable "up to very simple transformations" when the prior over latents is factorized and conditioned on an additionally observed variable. [A] In ICE-BeeM, Khemakhem, Monti, Kingma and Hyvärinen define a weak identifiability (up to a linear transformation) and a strong one (up to scaling and permutation), and give conditions for the strong one. [P: abstract; Definition 2 by search] One route to the strong form is to make the feature extractor non-negative: "if A induces a rotation in space, then it will violate the non-negativity constraint". [P: the passage after Definition 2]

That is the argument of Zhou and Klindt's Theorem 4.3 in an earlier form. Their Theorem 4.1 is Roeder's result for a classifier. [I, from the dossier's summary of Zhou and Klindt]

**The link to supervised classifiers is from the same group as Zhou and Klindt.** Reizinger, Bizeul, Juhos, Vogt, Balestriero, Brendel and Klindt (ICLR 2025) "prove that even in standard classification tasks, models learn representations of ground-truth factors of variation up to a linear transformation under a certain DGP." [A] Klindt et al., [arXiv 2503.01824](https://arxiv.org/abs/2503.01824), turn this into a three-step programme: linear identifiability, then sparse coding to recover the latents "up to permutation", then interpretability metrics. [P: abstract and Figure 2 caption]

**For language models the result exists.** Marconato, Lachapelle, Weichwald and Gresele (AISTATS 2025) characterize all next-token predictors that induce the same distribution. Their result is "a generalization of the main theorems by Roeder et al. [2021] and Khemakhem et al. [2020a], relaxing the assumptions of diversity and equal representation dimensionality." [P: §1] They then ask which linear properties are shared by the whole class, and show that "under suitable conditions, these linear properties either hold in all or none distribution-equivalent next-token predictors." [P: abstract]

This paper is the nearest formal statement of "what is real independently of the basis". A property that holds in all members of the class is a fact about the function. A property that holds in some is a fact about one parameterization. [I]

**For interpretability explanations the news is bad.** Méloux, Maniu, Portet and Peyrard (ICLR 2025) enumerate explanations of small MLPs and find "multiple circuits can replicate model behavior, multiple interpretations can exist for a circuit, several algorithms can be causally aligned with the neural network, and a single algorithm can be causally aligned with different subspaces of the network." [P: abstract] The last clause matters for the thesis: within one network, the subspace aligned with a given algorithm is not unique.

**For sparse autoencoders**, the 2025–2026 results are in §2.4.

### 2.3 What breaks the symmetry

*What a Description Answers To* already lists four sources of a basis: an elementwise nonlinearity (Godfrey et al., Theorem 3.3), an energy cost on non-negative activations (Zhou and Klindt), the optimizer (Elhage et al.), and an analyst's sparsity penalty. The literature adds one source and sharpens two.

**The elementwise nonlinearity.** *Toy Models of Superposition* introduced the vocabulary: "Often, something about the architecture makes the basis directions special, such as applying an activation function. This "breaks the symmetry", making those directions special, and potentially encouraging features to align with the basis dimensions." [P: section "Privileged vs Non-privileged Bases"] Godfrey et al. (NeurIPS 2022) "speculate that for ReLU networks, the intertwiner groups may provide a justification for the common practice of concentrating model interpretability exploration on the activation basis in hidden layers". [P: abstract]

**The optimizer.** Elhage, Lasenby and Olah (16 March 2023) find that residual-stream activations have kurtosis far above 3, and that a random rotation brings it back to 3. They rule out LayerNorm and floating-point precision by experiment. They "provisionally conclude that the per-dimension normalizers in the Adam optimizer are to blame". [P: abstract] They do not claim more: "we cannot claim to have conclusively put the blame on Adam". [P: conclusion] They did not train with SGD or with rotated Adam moments, and list both as follow-ups. [P: conclusion]

Maes et al. report from the optimization side that "Adam's performance in training transformers degrades under random rotations of the parameter space". [A] That is independent support for Adam's dependence on the basis. It is not a test of Elhage's hypothesis about outlier dimensions. [I]

**Weight decay.** This is the addition. Kunin, Bloom, Goeva and Seed (2019) study linear autoencoders. Without regularization they "learn the subspace spanned by the top principal directions but cannot learn the principal directions themselves". [P: abstract] The reason is a symmetry: "the learned latent representation is only defined up to deformation by invertible linear maps". [P: §1] With an L2 penalty, "regularization reduces the symmetry group from GL_k(ℝ) to the orthogonal group O_k(ℝ)" (notation regularized), and the principal directions appear as the left singular vectors of the decoder. [P: §1 and abstract] The venue, ICML 2019, is from another paper's reference list. [S: Dalili and Mahdavi, arXiv 2606.06333]

This is thesis 4 in the simplest model that has it. The data fix a subspace. The loss has a symmetry that leaves the axes open. A term of the training recipe breaks the symmetry and selects axes. [I] It agrees with what the sibling report found in Zhou and Klindt's §9.1, where weight decay turns 3 of 10 axis-aligned runs into 10 of 10.

Shi, Han, Li, Thompson and Hernández-Lobato (14 October 2026) redo the linear autoencoder with the present vocabulary. Their Theorem 2 is titled "The Gauge of a Linear Head". Its global minimizers "are gauge equivalent". Under gradient flow "the initialization rather than the data determines the spectrum" of the gauge. Weight decay and tied weights remove the freedom. Two runs "come to meet the projector criterion" reliably, which is agreement on the column spaces. [P: Theorem 2, informal version, and the paragraph after it] They add that tests on trained networks "outside the premises of the theorems contradict several of these predictions". [P: §1, contribution 5]

**Normalization layers.** Elhage et al. tested LayerNorm and found it not responsible. [P] Nothing else was read on normalization. Kunin et al.'s *Neural Mechanics* ([arXiv 2012.04728](https://arxiv.org/abs/2012.04728)) was downloaded and not read.

**A basis can be privileged and still not shared.** Brown, Vyas and Bansal ask the two questions separately. For the first, "arbitrary rotations of neural representations cannot be inverted (unlike linear networks)", so the basis is privileged. For the second, "Even in wide networks such as WideResNets, neural networks do not converge to a unique basis". [P: abstract] Their measure is the correlation of matched neurons across two seeds. Two random networks score higher on it than two trained ones at most widths, which "argues against convergent learning in neural networks from the perspective of the basis of neurons." [P: §3.1] They also find that "Basis correlation increases significantly when a few early layers of the network are frozen identically." [P: abstract]

The last finding is a symmetry broken by history: the axes downstream follow the axes upstream. The sibling report's observation that Qwen3-32B may have inherited a basis from copied layers is the same thing at scale. [I]

### 2.4 Stability across seeds, retraining and models

Four different things are varied in this literature, and the thesis concerns only the second. [I]

1. The seed of a dictionary trained on one fixed network.
2. The seed of the network, with data and architecture fixed.
3. The architecture, data or modality.
4. A rotation applied to one fixed network.

**Network seeds: the 2015 statement.** Li, Yosinski, Clune, Lipson and Hopcroft (ICLR 2016) define convergent learning as networks converging "to a set of features which are either individually similar between networks or where subsets of features span similar low-dimensional spaces." Their findings include "(1) that some features are learned reliably in multiple networks, yet other features are not consistently learned; (2) that units learn to span low-dimensional subspaces and, while these subspaces are common to multiple networks, the specific basis vectors learned are not". [P: abstract]

Finding (2) is the empirical half of thesis 4, eleven years old. Finding (1) is its limit.

**Subspace methods and their critics.** Raghu, Gilmer, Yosinski and Sohl-Dickstein treat "layers as subspaces, spanned by neurons" and build a measure "invariant to affine transform". Their first figure makes the thesis's point: "although looking at just neurons (b) seems to indicate that the networks learn very different representations, looking at the SVCCA subspace (d) shows that the information in the representations are (up to a sign) nearly identical." [P: §1]

Kornblith, Norouzi, Lee and Hinton show the cost of that invariance: no statistic "invariant to invertible linear transformation can measure meaningful similarities between representations of higher dimension than the number of data points." They propose CKA, which "can reliably identify correspondences between representations in networks trained from different initializations." [P: abstract]

Ding, Denain and Steinhardt find that the measures "often disagree on fundamental observations, such as whether deep networks differing only in random initialization learn similar representations." [P: abstract] In their tests "CCA is not specific – random initialization noise overwhelms differences between even far-apart layers", and CKA is "not sensitive, failing to detect changes in all but the top 10 principal components of a representation". [P: §1] Davari et al. show that CKA is sensitive to outliers and can be changed while function is kept. [A]

Consequence: "the subspace survives retraining" has no agreed measure. A measure invariant to every linear map is uninformative in high dimension, and one that is not invariant privileges a metric. [I] Cain's preprint states this as a choice between gauge-invariant quantities and "explicitly chosen canonical coordinates". [P: abstract]

**Neurons across seeds.** Gurnee et al. correlate every neuron pair across five GPT-2 seeds and "find that 1-5% of neurons are universal". [P: abstract] Their motive is the converse of the thesis, used as a heuristic: "universal neurons are likely to be interpretable". [P: abstract]

**Across architectures and modalities.** Bansal, Nakkiran and Barak find that "good networks of the same architecture, but trained in very different ways (e.g.: supervised vs. self-supervised learning), can be stitched to each other without drop in performance", and that "typical minima reached by SGD can all be stitched to each other". [P: abstract] Stitching uses a trainable layer, so it tests agreement up to that layer's class of maps. [I]

Huh, Cheung, Wang and Isola "argue that representations in AI models, particularly deep networks, are converging" toward "a shared statistical model of reality". [P: abstract] Their §6 lists limits, among them "Not all representations are presently converging". [P: §6 heading and text]

The replies are known to me only through Shi et al. [S] The Aristotelian Representation Hypothesis (Gröger et al. 2026) "restricts the claimed convergence to local neighborhoods", because calibration against random pairings removes the trend in CKA. *Back into Plato's Cave* (Koepke et al. 2026) finds the neighbour overlap collapses on larger evaluation sets. *Structure over Geometry* (You et al. 2026) separates relational structure from metric geometry. Shi et al.'s own claim is that the criteria form a lattice, and that for independently trained models the "training procedure and objective decide the criteria met reliably across runs." [P: abstract] None of the three replies was read.

**Dictionary seeds.** Bricken et al. reported that sparse autoencoders "applied to different transformer language models produce mostly similar features, more similar to one another than they are to their own model's neurons." [P: summary of results] Paulo and Belrose then found that in a 131K-latent SAE on Llama 3 8B "only 30% of the features were shared across different seeds", and concluded that the features are "a pragmatically useful decomposition of activation space, rather than an exhaustive and universal list of features “truly used” by the model." [P: abstract]

Song et al. answer with a position paper: consistency should be a primary criterion, and a mean correlation of 0.80 across runs is achievable for TopK SAEs. [A] Leask et al. (ICLR 2025) show that SAE latents are neither complete nor atomic across dictionary sizes. [A]

Gerasimov, Rusalev, Balagansky, Kurochkin, Laptev and Gavrilov (10 June 2026) resolve part of the disagreement, and their title is the thesis for dictionaries. Over 96 seeds, "unstable features are individually non-reproducible but concentrate in reproducible lower-rank subspaces, suggesting that seed dependence often reflects basis ambiguity within a shared region of activation space rather than pure noise." [P: abstract; N = 96 from §6] In §6: "feature instability is primarily driven by seed-dependent mixing within a shared subspace, rather than changes in the subspace itself." [P] Stable features carry most of the reconstruction and prediction signal. [P: abstract] A search result lists the paper at ICML 2026. [S: icml.cc listing, not opened]

Lan et al. make the cross-model version a named hypothesis: "even if SAEs across different models learn different feature representations, the spaces spanned by SAE features are similar". [P: abstract] Anthropic's crosscoders "can produce shared sets of features across models", including "completely independent models with different architectures", with the caution that the model-diffing results are "very preliminary". [P: introduction and §4]

The sibling report adds Shabalin and Piotrowski: in transcoders, features that recur across seeds are mostly copies of neurons.

All of this is variation of type 1 or 3. It shows which parts of a description are artifacts of the describing tool. It does not show what survives retraining of the network. [I]

### 2.5 Has the thesis itself been stated?

In parts, yes.

**"A feature is a subspace."** Joshi, Mueller, Klindt, Brendel, Reizinger and Sridhar (v2, 18 March 2026) define it so: "A feature is simply a subspace S ⊂ ℝ^{d_h}." [P: notation, §2] Their appendix has an entry headed "Subspace ≠ Coordinates": "The method identifies a subspace S invariant under rotations within it, and not a particular basis." "So any semantic labelling of individual directions is underdetermined by the subspace-level evidence, it requires coordinate-level identification". What would resolve it: "Constraints that select a unique basis: sparsity, statistical independence, etc." [P: appendix] Their §4.2 grades identification as affine, blockwise ("concept subspace") and elementwise, by the task that needs it. [P: §4.2 and conclusion table]

This is the thesis's first half as method, by authors who include Zhou and Klindt's second author. It is about evidence within one network. It does not mention seeds or retraining except as a robustness check. [P: by search]

Engels et al. (ICLR 2025) define multi-dimensional features and call one irreducible "if no rotation and translation makes it separable or a mixture." [P: §3.1] Bhalla et al. (30 April 2026) conclude that methods "should treat geometric objects, not just individual directions, as the basic units of interpretability." [P: abstract] Geiger's distributed alignment search and Makelov's critique both work with subspaces. Makelov, Lange and Nanda show that a subspace can pass an intervention test through "a dormant parallel pathway", so a subspace is not safe either. [A]

**"The basis is gauge."** Three 2026 preprints use the word. Cain treats representation spaces "as vector spaces with a gauge freedom under the general linear group". [P: abstract; single author, unreviewed] Javidnia proposes "a discrete gauge-theoretic framework for superposition". [A; single author] Shi et al.'s Theorem 2 is the one with a proof and with the symmetry breakers named. [P] Kunin et al. said the same in 2019 in the language of symmetry groups. [P]

**"Real is what recurs."** The idea is in the field as a heuristic and a hope. *Zoom In* made universality one of three founding claims: "Analogous features and circuits form across models and tasks." [P] *Toy Models* nearly defines a feature by it: "curve detectors appear to reliably occur across sufficiently sophisticated vision models, and so are a feature." [P: section "What are Features?"] Gurnee et al. use recurrence as a filter for interpretability. Song et al. want it as an evaluation criterion. Nobody found states it as a criterion of what is real with a philosophical account behind it.

**"Real is what the function fixes."** Marconato et al. come closest formally (§2.2). Bushnaq et al. propose representing a network "in a way that is invariant to reparameterizations that exploit the degeneracies". [P: abstract of arXiv 2405.10927] Chughtai and Bushnaq (8 January 2025) separate "features of the activations" from "features of the model", meaning "the features the model's own computations make use of". [P: summary] That is the essay's distinction between an analyst's family and the system's own.

**Philosophy.** Williams et al. (*Mechanistic Interpretability Needs Philosophy*, v3 of 19 November 2026) take the opposite line. The metaphor of carving a network at its joints "imports a unexamined assumption: that models have a unique and natural decomposition, independent of explanatory context." [P: §2.1] Their standard: "Decompositions should be evaluated not by how well they mirror the unique “real” structure of the network, but by how effectively they support causal understanding, prediction, and intervention across different research contexts." [P: §2.1] They offer no invariance criterion. [P: by search]

Two papers that apply Dennett's real patterns to language models turned up in a search and were not opened: [arXiv 2604.09501](https://arxiv.org/abs/2604.09501) on linguistic structure and [arXiv 2604.04171](https://arxiv.org/abs/2604.04171) on understanding. [S: search summary] Neither title concerns features.

**Causal abstraction.** Sutter et al. do not propose stability across networks as the restriction on maps. Their own suggestion is generalisation within one model: "the ability to learn abstraction maps that transfer beyond training data seems fundamental to interpreting a model". [P: discussion] Seeds appear only as replicates. [P: by search] In Geiger et al.'s framework paper a search for seeds, retraining and transfer across models found nothing relevant. [P: by search]

No source found joins a causal abstraction's map to stability under retraining. That agrees with §9.3 of the renormalization dossier.

### 2.6 What would be new

- The statement as a criterion of reality with a general account behind it. The field has the criterion as a heuristic (Olah, Gurnee, Song) and the mathematics as identifiability (Roeder, Marconato). It has not said that the two are one thing: the shifts a family cannot detect are the identifiability class, and what is real is what is constant on it. [I]
- The placement as the admissibility clause of a causal abstraction, which answers Sutter et al. by restricting the map. [I]
- The sorting of axes by what selected them. Brown et al. separate privileged from convergent. Elhage et al. separate the basis of training from the basis of computation. The essay's sentence, that a basis is real for the process that selected it and idle elsewhere, joins the two. [I]
- The tie to universality in physics. A search of *Zoom In*, Chughtai et al., Gurnee et al. and Huh et al. for the renormalization group, universality classes or statistical physics found nothing. [P: by search] So the interpretability sense of "universality" has not been tied to the physical one by these authors, which the dossier's §9.8 left unchecked.

What is not new, and should be attributed: that subspaces recur where axes do not (Li et al. 2015; Raghu et al. 2017; Gerasimov et al. 2026); that the function fixes the representation only up to a linear map (Roeder et al. 2021 and predecessors); that training terms break the symmetry (Kunin et al. 2019; Elhage et al. 2023; Shi et al. 2026); that a feature is a subspace and axes need further evidence (Joshi et al. 2026).

### 2.7 Objections

**1. Retraining changes more than the basis.** This is the strongest, and it comes in three strengths.

- Different algorithms. Zhong, Liu, Tegmark and Andreas: "Small changes to model hyperparameters and initializations can induce discovery of qualitatively different algorithms from a fixed training set". [P: abstract] Chughtai, Chan and Nanda: the family of circuits can be characterized, "but for a given network the precise circuits learned – as well as the order they develop – are arbitrary." [P: abstract]
- Different generalization. McCoy, Min and Linzen fine-tune 100 instances of BERT. In-distribution accuracy ranges from 83.6% to 84.8%. On one out-of-distribution case "accuracy ranged from 0.0% to 66.2%." [P: abstract] D'Amour et al. name the condition underspecification. [A]
- Different features. Li et al.'s finding (1) above.

A Pizza circuit is real in the network that has it. It makes a difference there under interventions. It does not survive retraining. So survival under retraining cannot be necessary for reality.

The published essay has already conceded this. Its note of December 2026 reads: "The clause holds of changes in the state of one system. A retrained network and a different base are different systems, and each needs a map of its own." [P: *What a Description Answers To*, the bracketed note in "Three trivialities, one cure"] The thesis as worded in `future-post-ideas.md` ("a real feature is a subspace that survives retraining") is the older wording. The essay will have to say which it means. Two readings are open. [I]

- Retraining as a test of the *type*: what recurs is a feature of the task and architecture, as a universality class is a fact about a family of systems. Chughtai et al.'s characterized family of circuits is then the real thing at that level, and each network's circuit is real at its own.
- Retraining as evidence, not criterion: a feature that recurs is unlikely to be an accident of one run, as a simple map is evidence of a stable one.

**2. A stable subspace can come from the data.** Heap, Lawson, Farnik and Aitchison find that "SAEs trained on randomly initialized transformers produce auto-interpretability scores and reconstruction metrics that are similar to those from trained models." [P: abstract; the v2 title is *Automated Interpretability Metrics Do Not Distinguish Trained and Random Transformers*] Bricken et al. put the general point: "Dictionary learning on activations thus mixes data and model properties". Their answer is that downstream use of a feature "must be a property of the model". [P: section "Do features tell us about the model or the data?"]

Two random networks share the token embedding statistics, so a subspace of their activations will recur across seeds without any learning. Recurrence must therefore be recurrence of a subspace *that the network's later computation reads*, which is the essay's "the system's own parts respect it". [I] The Platonic hypothesis makes the same objection in a friendly form: if convergence is toward the statistics of the world, a recurring subspace tells of the world. [I]

**3. Weight-space symmetries are larger than permutation, and permutation matching overstates agreement.** Entezari et al. conjecture that, once permutation is accounted for, SGD solutions have no barrier between them. [A] Ainsworth et al. support it and also report "a counterexample to the single basin theory". [P: abstract] Brown et al. show that the falling barrier "overestimates the similarity of neurons across different networks" and is driven by robustness to noise. [P: §3] Frankle et al. find that the outcome is fixed to a linearly connected region only after an early phase of training. [A] So "same up to permutation" is not established for neurons, and what is fixed early is fixed by the first steps, which is history again. [I]

**4. The equivalence may not be linear.** Sutter et al.'s dilemma is that nothing principled picks linear maps. Pashakhanloo and Zavatone-Veth show that with symmetric stimuli "functionally-equivalent representations are not related by a simple rotation". [P: abstract] Zhou and Klindt's Theorem 4.2 gives a nonlinear optimum when the layer is too narrow. "Subspace" presupposes linearity, which the essay already calls an empirical bet. [I]

**5. Within one network the subspace is not unique either.** Méloux et al. (§2.2) and Makelov et al. (§2.5).

**6. There is no agreed measure of survival.** §2.4.

**7. Pluralism.** Williams et al. would say that asking which decomposition is real is the wrong question. The essay's reply is its relativity to a family, which concedes part of their point. [I]

---

## 3. Thesis 1: "polysemantic" conflates polysemy with homonymy

### 3.1 Sources read

| Source | Read |
|---|---|
| Geeraerts, "Sense individuation", [KU Leuven repository copy](https://lirias.kuleuven.be/retrieve/510382) | §§1–2 in full; §3 headings |
| Sennet, ["Ambiguity"](https://plato.stanford.edu/entries/ambiguity/), SEP, revised 2021 | §1 and §4.1 around search hits |
| Pustejovsky, ["The Generative Lexicon"](https://aclanthology.org/J91-4003.pdf), 1991 | pp. 411–412; passages on logical polysemy by search |
| Rodd, "Lexical Ambiguity", 2017, [UCL repository copy](https://discovery.ucl.ac.uk/id/eprint/1557369/) | §§1–3 |
| Rodd, Gaskell and Marslen-Wilson, [CogSci 2000](https://escholarship.org/uc/item/9k10r3sc) | abstract |
| Klepousniotou 2002; Klepousniotou, Titone and Romero 2008; Klepousniotou et al. 2012; MacGregor, Bouwsema and Klepousniotou 2015 | abstracts, from Europe PMC |
| Haber and Poesio, ["Polysemy"](https://aclanthology.org/2024.cl-1.10.pdf), *Computational Linguistics* 50(1), 2024 | abstract, §§1–2 openings, §5 opening, by search |
| Trott and Bergen, [RAW-C](https://aclanthology.org/2021.acl-long.550.pdf), ACL 2021 | abstract, §1, §3 opening |
| Nair, Srinivasan and Meylan, [arXiv 2010.13057](https://arxiv.org/abs/2010.13057) | abstract |
| Olah et al., [Zoom In](https://distill.pub/2020/circuits/zoom-in/), 2020 | sections on polysemantic neurons, superposition, universality |
| Olah, Mordvintsev and Schubert, [Feature Visualization](https://distill.pub/2017/feature-visualization/), 2017 | by search |
| Olah, [Distributed Representations: Composition & Superposition](https://transformer-circuits.pub/2023/superposition-composition/index.html), 2023 | first two-thirds |
| Scherlis et al., [arXiv 2210.01892](https://arxiv.org/abs/2210.01892) | abstract, §1 |
| Lecomte et al., [arXiv 2312.03096](https://arxiv.org/abs/2312.03096) | abstract |
| Arora et al., [arXiv 1601.03764](https://arxiv.org/abs/1601.03764) | abstract; by search |
| Chanin et al., [arXiv 2409.14507](https://arxiv.org/abs/2409.14507) | abstract |
| Ait Hou and Hwa, [arXiv 2604.00443](https://arxiv.org/abs/2604.00443) | abstract, §§1–2; by search |
| Minegishi et al., [arXiv 2501.06254](https://arxiv.org/abs/2501.06254) | abstract, §1 |
| Gupta and Kumar, [arXiv 2508.16950](https://arxiv.org/abs/2508.16950) | abstract, §1 opening |
| Liu et al., [arXiv 2601.03671](https://arxiv.org/abs/2601.03671) | abstract |

The Geeraerts chapter is chapter 13 of a handbook, pages 233 onward. I recall the volume as N. Riemer (ed.), *The Routledge Handbook of Semantics* (2016). [U] The file itself does not name the volume.

### 3.2 The distinction and its tests

**The definitions.** Homonymy is one form with unrelated meanings. Polysemy is one form with related senses. Rodd: unrelated meanings that "do not share a common origin within the history of the language" are homonyms, and "the ambiguity between semantically related word senses" is polysemy. [P: §2] Pustejovsky asks a lexicon to "Distinguish between homonymy and polysemy", "that is, from the accidental and logical aspects of ambiguity", and credits Weinreich with the terms contrastive and complementary for the same line. [P: p. 411 and n. 2; spacing regularized] Haber and Poesio quote Weinreich: "homonymy is observed in lexical items that accidentally carry two distinct and unrelated meanings". [S: Haber and Poesio §2]

**The three classical tests do a different job.** Geeraerts states them. [P: §2.1]

- *Logical* (Quine): an item is polysemous "if it can simultaneously be clearly true and clearly false of the same referent", as in *Sandeman is a port, but not a port*.
- *Linguistic* (Zwicky and Sadock's identity test): *the ship passed the port, and so did the bartender* is awkward on a mixed reading.
- *Definitional* (Aristotle): an item has more than one meaning "if there is no minimally specific definition covering the extension of the item as a whole".

These tests separate *distinct senses* from *vagueness* (one sense, unspecified in some respect). Geeraerts's contrast is "polysemy, vagueness, ambiguity", and homonymy does not occur in the chapter. [P: by search] A homonym and a polyseme both pass as having two senses. Sennet's encyclopedia entry likewise treats zeugma as "evidence for ambiguity (or polysemy)" without separating them. [P: §4.1]

**What separates polysemy from homonymy is relatedness.** Trott and Bergen give the two standard criteria: "whether the two meanings share an etymology (polysemy) or not (homonymy), or determining whether the two meanings are conceptually related (polysemy) or not (homonymy)." They add: "Both tests can be criticized on multiple grounds (Tuggy, 1993; Valera, 2020), and do not always point in the same direction". [P: §3]

**Co-predication is the one syntactic test that bears on it.** Some polysemes tolerate two senses under one occurrence: "The book was interesting and weighed a ton". [P: Haber and Poesio, Example 14] Homonyms do not. Haber and Poesio trace the test to Zwicky and Sadock and to Norrick (1981), and cite evidence that such acceptability judgments lie on a spectrum. [P: §5]

**Regular polysemy.** Pustejovsky's "logical polysemy" covers alternations that recur across the lexicon, and he lists count/mass, container/containee, figure/ground and product/producer. [P: the list at Example 57] Apresjan 1974 is cited by Haber and Poesio for polysemy as different aspects of one concept. [S] His paper was not read.

### 3.3 Psycholinguistic evidence

**Rodd, Gaskell and Marslen-Wilson.** Earlier studies had found that ambiguous words are recognized faster. The 2000 proceedings paper reports that "while multiple senses did produce faster responses, multiple meanings produced a disadvantage." [P: abstract] Rodd's own summary of the 2002 article: the advantage was replicated only "for words that have many highly related word senses", and for unrelated meanings "they found the reverse effect: an ambiguity disadvantage." [S: Rodd 2017 §3, the author on her own paper] The 2002 article itself is behind a paywall.

Counts from the same study: "only about 7% of common English words should be classified as homonyms", and "at least 80% of common words have multiple related dictionary senses". [S: Rodd 2017 §2]

**The model.** Rodd, Gaskell and Marslen-Wilson (2004) explain both effects in one distributed network. Homonyms have "unrelated, uncorrelated meanings" that "interfere with each other". Polysemes "are represented by a range of different, but highly correlated, patterns of activation across the semantic units". [S: Rodd 2017 §3] The 2004 paper was not read.

This is the distinction stated as geometry: correlated patterns against uncorrelated ones. It transfers to units without translation (§3.6). [I]

**Klepousniotou.** A cross-modal priming study with homonyms, metaphorical polysemes and two kinds of metonymic polysemes found "differential processing depending on the type of ambiguity". [A: 2002] In EEG, "Homonymous words (balanced and unbalanced) showed effects of dominance/frequency", while polysemous words "showed effects of core meaning representation". [A: 2012] At a long delay both meanings of a homonym had decayed, and both senses of a polyseme were still active: "polysemous senses act collaboratively to strengthen the representation", "while the competitive nature of homonymous meanings leads to decay." [A: MacGregor et al. 2015]

**A caution from Rodd.** There is "some disagreement about whether these differences arise because of competition at the level of decision making (Hino, Pexman, & Lupker, 2006) or at the level of lexical-semantic processing (Armstrong & Plaut, 2016)." [P: Rodd 2017 §3]

The site's own `concept_theories.md` has the Quilty-Dunn result, that equivocation over a polyseme is judged more valid than over a homonym. It was not rechecked here.

### 3.4 The distinction is graded

- Klepousniotou, Titone and Romero rated words "as having low, moderate, or highly overlapping senses to approximate a continuum from homonymy to metonymic polysemy". Metaphorical polysemes patterned with homonyms, not with metonymic polysemes. They note that Klein and Murphy (2001) had "found similarities" between polysemy and homonymy. [A]
- Rodd: "many words have meanings that are intermediate in relatedness between these two extremes." [P: §3]
- Haber and Poesio: "polysemous sense similarity covers a wide spectrum between identity of sense and homonymy-like unrelatedness of meaning." [P: abstract]
- Cruse (1982), as Geeraerts quotes him, on chains of acceptable coordinations: "There is just a seamless fabric of meaning-potential". [S: Geeraerts §2.1]
- Geeraerts on the tests: "those criteria are in mutual conflict", and each "need not lead to a stable distinction between polysemy and vagueness". [P: §2.1]
- Sennet: "Many cognitive linguists contend that there there is no principled way to divide these in any case." [P: §1; the doubled word is in the source]

The psycholinguistic effects survive the gradedness. They hold at the ends of the scale. [I]

### 3.5 Prior art in interpretability

**The term is defined as homonymy.** *Zoom In* (2020): "Neural networks often contain “polysemantic neurons” that respond to multiple unrelated inputs." Of neuron 4e:55: "this neuron isn't responding to some commonality of cars and cat faces", "not some subtle shared feature." [P] The article says the case "was discussed in more depth in Feature Visualization". The 2017 article shows 4e:55 as one of the "neurons that represent strange mixtures of ideas" and does not use the word. [P: by search] So the earliest use found is March 2020. Whether an earlier one exists was not checked.

Later definitions keep "unrelated": *Toy Models* ("responding to several unrelated features"), Scherlis et al. ("a mixture of unrelated features"), Bricken et al. ("Polysemanticity typically involves neurons activating for clearly unrelated concepts"), Lecomte et al. ("activate for a set of unrelated features"). [P for each]

**The definition then loosens.** Minegishi et al. (ICLR 2025): "a single neuron corresponds to multiple functionalities". [P: §1] Gupta and Kumar (2025): "multiple, sometimes unrelated, features". [P: abstract] Liu et al. (2026): "multiple, distinct, and often unrelated semantic or structural patterns". [P: abstract]

So the name is borrowed from polysemy, the founding definition is homonymy, and recent usage covers any unit with more than one pattern. The thesis should be stated with that precision. The conflation is in the usage, and it is documentable. [I]

**Nobody found draws the line.** The nearest items:

- Ait Hou and Hwa, *Polysemanticity or Polysemy?* (1 April 2026). They separate a neuron firing for a shared word form from a neuron compressing two concepts. In a 2×2 design, "the lexical-only condition (same word, different meaning) consistently exceeds the semantic-only condition". "18–36%" of SAE features "blend senses". [P: abstract] Their "polysemy" is any word with several meanings: the lead example is *bank*, a textbook homonym, and "homonym" occurs in the paper only in a reference title. [P: by search] So they contrast the interpretability term with the linguistic one, and do not use the linguistic distinction.
- Olah's composition against superposition (4 May 2023). A compositional code reuses a unit across related combinations. A superposition code packs "totally unrelated objects". [P] This is the nearest structural analogue from inside the field: composition is motivated sharing, superposition accidental. It concerns features, not senses of one unit. [I]
- Feature splitting. Bricken et al.: "one base64 feature in a small dictionary splits into three". [P] Chanin et al.: "“math” may split into “algebra”, “geometry”". [P: abstract] Splitting produces families of related features, which is the shape of polysemy at the level of the dictionary. Nobody found calls it that. [I]
- Lecomte et al. point to neuroscience's older term, "mixed selectivity". [P: abstract]
- Arora et al. (2018): "multiple word senses reside in linear superposition within the word embedding and simple sparse coding can recover vectors that approximately capture the senses." [P: abstract] The paper does not separate homonymy from polysemy. [P: by search] It is the origin of the sparse-coding move, applied to words.
- Nair, Srinivasan and Meylan (2020), on words in BERT: "Homonymous senses (e.g., bat as mammal vs. bat as sports equipment) are reliably more distant from one another in the embedding space than polysemous ones". [P: abstract] Trott and Bergen find that BERT's cosine distance correlates with human relatedness judgments and errs in a pattern. [P: abstract]
- The sibling report's two vocabularies, Goodfire's modes and the Anthropic Fellows' types, are the closest in spirit. Neither uses the linguistic terms.

No source found says that "polysemantic" is a misnomer. Two searches were run for it.

### 3.6 Tests from lexicography that could be run on a unit

1. **Relatedness of senses, measured in the model.** Cluster a unit's activating contexts into senses. Measure the similarity of the clusters in the representation the unit reads from, against a baseline of random pairs. This is Rodd's correlated-against-uncorrelated criterion and Nair et al.'s measure, moved from words to units. [I] *Run in part:* Gupta and Kumar score "semantic distinctness via CLIP", with an outside model as judge. [P: abstract] Goodfire's relatedness distribution is another (sibling report); it came out unimodal, with no gap between related and unrelated.

2. **Regularity across units and seeds.** A polysemous pairing should recur; a homonymous one should not. *Toy Models* proposed exactly this as an open question: "whether we should expect polysemantic neurons to group the same features together across models. If the groupings were random, you could use this to detect polysemantic neurons, by comparing across models!" [P: section "Correlated and Anticorrelated Features"] It found that in toy models "correlational structure strongly influences which features are grouped together in superposition." [P: same section] This test joins theses 1 and 4: homonymy is the pairing that does not survive retraining. [I] *Run:* not found for real networks.

3. **Co-occurrence and co-predication.** Superposition depends on the senses not being active together: "As long as cars and dogs don't co-occur, the model can accurately retrieve the dog feature". [P: *Zoom In*] A homonymous unit should show senses that exclude one another in context. A polysemous one should tolerate inputs where both apply, with a coherent downstream effect. [I] *Run in part:* the Fellows' taxonomy by what a neuron writes (sibling report) is the write-side version.

4. **The definitional test.** Is there one description, no broader than needed, that covers all the activating inputs? This is what automated explanation scoring measures. [I] *Run:* routinely, though not under this name. Geeraerts's warning applies: the definitional and logical tests disagree on cases such as *dog*. [P: §2.1]

5. **Etymology.** Did one sense grow out of the other during training? This needs checkpoints. It is the test behind Cammarata's "recursive generalization". *Run:* not found, apart from the anecdotes in the dossier and the sibling report's Colorado and Tornado neuron.

6. **The 2×2 control.** Before any of these, separate a shared word form from shared meaning, as Ait Hou and Hwa do. Their "sense-blind" neurons are a third category: one sense, a word form. [I]

### 3.7 Objections

**1. The distinction is a cline, and its two criteria disagree.** §3.4. A thesis that needs a dichotomy inherits a dispute that linguistics has not settled. The answer available is that the processing differences hold at the ends, and that the essay needs only the ends. [I]

**2. The classical tests are the wrong tests.** They separate senses from vagueness. The dossier's line "Cammarata's local-versus-non-local test is the lexicographer's test" should name relatedness and co-predication, not zeugma in general. [I]

**3. Relatedness is relative to an interpreter.** Goodfire makes this point with Murphy and Medin (sibling report). The reply is to measure relatedness in the network's own upstream representation. That makes the result depend on the layer chosen. [I]

**4. Motivation by co-occurrence is cheap.** The dossier already notes that "iy → do it yourself" follows training history. In a learned system any two senses that share a unit share some cause. The etymological criterion then classes everything as polysemy, and only the synchronic one discriminates. [I]

**5. For the founding authors there was no conflation.** Olah meant unrelated, said so, and ruled out a shared feature for 4e:55. Cammarata's revision of that case is an empirical correction, not a correction of vocabulary. [I]

---

## 4. Thesis 3: mapping a network is not certifying it

### 4.1 Sources read

| Source | Read |
|---|---|
| Adebayo et al., [arXiv 1810.03292](https://arxiv.org/abs/1810.03292); Leavitt and Morcos, [arXiv 2010.12016](https://arxiv.org/abs/2010.12016); Geirhos et al., [arXiv 2306.04719](https://arxiv.org/abs/2306.04719) | abstracts |
| Bolukbasi et al., [arXiv 2104.07143](https://arxiv.org/abs/2104.07143); Friedman et al., [arXiv 2312.03656](https://arxiv.org/abs/2312.03656) | abstracts |
| Wang et al., [arXiv 2211.00593](https://arxiv.org/abs/2211.00593) | abstract, §1 |
| Miller, Chughtai and Saunders, [arXiv 2407.08734](https://arxiv.org/abs/2407.08734) | abstract |
| Engels, Riggs and Tegmark, [arXiv 2410.14670](https://arxiv.org/abs/2410.14670) | abstract |
| Anthropic, [Circuit Tracing](https://transformer-circuits.pub/2025/attribution-graphs/methods.html) and [On the Biology of a Large Language Model](https://transformer-circuits.pub/2025/attribution-graphs/biology.html), 27 March 2025 | introductions and limitation passages by search |
| Elhage et al., *Toy Models*, section "The Strategic Picture" | by search |
| Gross et al., [arXiv 2406.11779](https://arxiv.org/abs/2406.11779) | abstract, §1 |
| Christiano, Neyman and Xu, [arXiv 2211.06738](https://arxiv.org/abs/2211.06738) | abstract |
| Christiano, [Mechanistic anomaly detection and ELK](https://www.alignment.org/blog/mechanistic-anomaly-detection-and-elk/), 25 November 2022 | first two sections |
| Sharkey et al., [arXiv 2501.16496](https://arxiv.org/abs/2501.16496) | passages on enumeration and verification by search |
| Smith et al. (Google DeepMind), [Negative Results for SAEs](https://www.lesswrong.com/posts/4uXCAJNuPKtKBsi28), 26 March 2025 | summary |
| Amodei, [The Urgency of Interpretability](https://www.darioamodei.com/post/the-urgency-of-interpretability), April 2025 | passages by search |
| Nanda, [Interpretability Will Not Reliably Find Deceptive AI](https://www.lesswrong.com/posts/PwnadG4BFjaER3MGf/interpretability-will-not-reliably-find-deceptive-ai), 4 May 2025 | summary, introduction, the list of obstacles |
| Hendrycks and Hiscott, [The Misguided Quest for Mechanistic AI Interpretability](https://ai-frontiers.org/articles/the-misguided-quest-for-mechanistic-ai-interpretability), 15 May 2025 | first third |
| Nanda et al., [A Pragmatic Vision for Interpretability](https://www.lesswrong.com/posts/StENzDcD3kpfGJssR/a-pragmatic-vision-for-interpretability), 1 December 2025 | executive summary, introduction |

The LessWrong posts were read through the GreaterWrong mirror.

### 4.2 Findings

**Illusions.** The warnings are old. Adebayo et al. (2018) showed that "some existing saliency methods are independent both of the model and of the data generating process." [A] Leavitt and Morcos (2020) argued that intuition-led methods "risk—and in some cases have caused—illusory progress". [A] Bolukbasi et al. (2021): neurons "may spuriously appear to encode a single, simple concept, when in fact they are encoding something far more complex", an effect of narrow corpora. [A] Friedman et al. (2023): a simplified model that matches on the training set "may fail to accurately capture the model's behavior out of distribution." [A] Makelov et al. (2023): §2.5.

The common form is that an explanation was validated on the inputs that suggested it. [I]

**Faithfulness and completeness.** Wang et al. (2022) set three criteria for a circuit: faithfulness, completeness ("the circuit contains all the nodes used to perform the task") and minimality. Their own circuit "fails to pass the most challenging tests." [P: §1] Miller, Chughtai and Saunders (2024) find that "existing circuit faithfulness scores reflect both the methodological choices of researchers as well as the actual components of the circuit". [P: abstract]

Completeness here is completeness for one task on one distribution. It says nothing about what else the nodes do. [I]

**Unexplained remainder.** Engels, Riggs and Tegmark call SAE error "dark matter" and find that "about half of the error vector itself and > 90% of its norm" can be linearly predicted from the activation. [P: abstract] Anthropic's attribution graphs carry "error nodes" for "the portion of each MLP output in the underlying model left unexplained". [P: *Circuit Tracing*] The companion paper is candid: the graphs "provide us with satisfying insight for about a quarter of the prompts we've tried", the cases "only capture a small fraction of the mechanisms of the model", and they "serve as existence proofs", "we cannot guarantee" more. [P: *Biology*, "A note on our approach and its limitations"]

**The ambitious claim.** *Toy Models* (2022) wanted "confidence that models will never do certain behaviors", through "the ability to identify and enumerate over all features": "a universal quantifier over the fundamental units of neural network computation". [P: "The Strategic Picture"] Its contribution statement names this "enumerative safety". [P] Paulo and Belrose's abstract quotes these hopes in order to test their presupposition.

**Proposed guarantees.**

- *Compact proofs.* Gross et al. prove accuracy bounds for a small transformer on Max-of-K, across "151 random seeds", and find that "more faithful mechanistic understanding leads to tighter performance bounds." The obstacle is "compounding structureless errors": unexplained noise must be bounded at its worst case. [P: abstract, §1]
- *Heuristic arguments.* Christiano, Neyman and Xu pose an open problem: a "heuristic estimator" that formalizes defeasible reasoning "without also accepting spurious arguments". [P: abstract]
- *Mechanistic anomaly detection.* Christiano (2022): explain why the model behaves as it does on trusted data, then on a new input "ask whether it is for the normal reason or for a different reason." [P] This gives up certifying absence and asks only for a flag on departure from an explained mechanism. [I]
- *Formal verification.* Sharkey et al. (January 2025): "The level of understanding of AI necessary to enable formal verification of large, general AI systems for nontrivial properties is well beyond the current capabilities of mechanistic interpretability." [P] They cite Dalrymple et al. 2024, which was not read.

I did not check the present state of the heuristic-arguments programme.

**The turn in 2025.**

- 26 March. Google DeepMind's team reports that "SAEs underperformed linear probes" on out-of-distribution detection of harmful intent, and that "we are deprioritising fundamental SAE research for the moment". [P]
- April. Amodei argues the other way. The aim is "a true “MRI for AI”", "a checkup that has a high probability of identifying a wide range of issues", and "I would bet strongly in favor of interpretability reaching this point within 5-10 years." [P]
- 4 May. Nanda replies in a personal capacity: "I do not think we will produce high reliability methods to evaluate or monitor the safety of superintelligent systems via current research paradigms, with interpretability or otherwise." On the gap itself: "rigorously proving the absence of deception circuits seems incredibly hard. How do you know you didn't just miss it?" And: "I'm more optimistic about interpretability as a way to potentially demonstrate misalignment, but failure to do so tells us little." [P]
- 15 May. Hendrycks and Hiscott: "Despite years of effort, mechanistic interpretability has failed to provide insight into AI behavior — the result of a flawed foundational assumption." They argue from complex systems that higher-level description is the right grain. [P: subtitle and first sections]
- 1 December. Nanda and seven co-authors announce "a strategic pivot over the past year, from ambitious reverse-engineering to a focus on pragmatic interpretability". "We have been disappointed by the amount of progress made by ambitious mech interp work, from both us and others". [P]

Nanda's May sentence is thesis 3 almost word for word: interpretability can show a problem, and its silence shows little.

### 4.3 Prior art, and what remains

The thesis is in print, stated by the person the dossier casts as its advocate. The dossier's quotation of Nanda from the October exchange ("confident there's nothing we're missing") continues his May 2025 position. [I]

What remains of the ambitious claim: Amodei's forecast, qualified as a "high probability" checkup and not a proof; compact proofs on toy models; and, per the sibling report, Anthropic's own December 2026 statement that global understanding "has proven difficult" and that monitors are "not yet reliable enough to serve as a primary line of defense".

What the essay could add: the diagnosis that relevance-guided exploration cannot supply coverage because relevance is defined by known behaviour, and the link to thesis 4. A map of one network is not a certificate for the next, and admissibility is the condition under which a map transfers. [I]

### 4.4 Objections

1. **The target has moved.** Since 2025 the field's leaders disclaim certification. An essay that argues against it argues with 2022. The live disagreement is whether partial maps are worth more than black-box methods, which Nanda raises and the thesis does not address. [I]
2. **Mapping can shrink what must be certified.** Gross et al. show that understanding shortens proofs. Mechanistic anomaly detection uses a map as the reference for "normal". So the two are not exclusive. [I]
3. **Certification may be the wrong standard anywhere.** Hendrycks and Hiscott's point is that no complex system is understood part by part. [I]

---

## 5. The philosophy items left unread in the renormalization dossier

PhilSci-Archive serves files to `curl` with its default user agent and shows a CAPTCHA to a browser user agent.

### Batterman and Rice 2014, "Minimal Model Explanations"

*Philosophy of Science* 81: 349–376, [doi:10.1086/676677](https://doi.org/10.1086/676677). Read from the Bryn Mawr repository copy, through a 2024 [Wayback snapshot](http://web.archive.org/web/20240416163734/https://repository.brynmawr.edu/cgi/viewcontent.cgi?article=1016&context=philosophy_pubs), since the repository itself blocks scripted requests. Read: abstract, §§1–2 opening, §3.3 (pp. 360–364), §4 from p. 371, start of §5.

The two quotations the dossier took from Woodward check out against the text (pp. 349 and 360). [P]

Their target is the "common features" account, on which a model explains because it shares the relevant features with its target. Their claim is that a minimal model explains because of "a story about why a class of systems will all display the same large-scale behavior because the details that distinguish them are irrelevant." [P: abstract] Three questions must be answered: why the common features are necessary, why the other details are irrelevant, and why different systems have the features in common. [P: p. 361]

The renormalization group answers them on "a space of possible systems", "an abstract space in which each point might represent a real fluid, a possible fluid, a solid, and so on." Systems that flow to one fixed point form the class, and the shared features come out as "a by-product". [P: pp. 362–363]

Three passages bear on the thesis.

- "The renormalization group strategy, in delimiting the universality class, provides the relevant modal structure that makes the model explanatory". [P: p. 364] So for them the universality class is a modal fact, and it is what licenses using a caricature for the real thing.
- The stability is "similar to notions of invariance proposed by Woodward (2003) but of a more generalized form", and "It is not a case of invariance under causal interventions." [P: p. 362, n. 11] This is Woodward's objection of the dossier's §9.5, conceded in advance by the other side, in a paper that thanks Woodward.
- They carry the scheme outside physics. For Fisher's sex-ratio model, "The key part of the explanation of this pattern is in demonstrating that the 1:1 ratio is stable across changes in these genetic assumptions." [P: p. 371] No renormalization group is available there. Robustness proofs stand in for it.

For the essay. Their relation between a minimal model and a real system is the relation between an algorithm and a network under an admissible map: the model is licensed by membership of a class that is stable under change of detail, not by resemblance. [I] They state it for explanation and deny it is interventionist. They do not state it as a condition on a map or as a criterion of reality. [P: within the pages read]

### Lange 2015, "On 'Minimal Model Explanations': A Reply to Batterman and Rice"

*Philosophy of Science* 82: 292–305, [doi:10.1086/680488](https://doi.org/10.1086/680488). Paywalled; no open copy found. Abstract only, from OpenAlex.

He argues that their proposal "cannot account for the apparent explanatory asymmetry of minimal model explanations", that it "threatens ultimately to collapse into a “common features account”", and against "their motivation for thinking that an explanation appealing to “common features” would have to explain the common features' own prevalence." [A]

Reutlinger quotes one sentence of the body: a common-features account "need not say that simply citing the common features suffices; it can require that an explanation show how the common features result in the macrobehavior." [S: Reutlinger 2017, quoting Lange p. 299] Lange's example is Herschel's derivation of a diffusion law from rotational symmetry. [S: Reutlinger]

For the essay: if Lange is right, stability across a class is explained by features the members share. The admissible map then tracks those features, and admissibility needs no modal fact beyond them. That suits the published essay's view that a real pattern is fixed by any admissible finer description. [I]

### Reutlinger 2017, "Do Renormalization Group Explanations Conform to the Commonality Strategy?"

*Journal for General Philosophy of Science* 48: 143–150, [doi:10.1007/s10838-016-9339-7](https://doi.org/10.1007/s10838-016-9339-7). Read in the preprint, [PhilSci 11915](https://philsci-archive.pitt.edu/11915/): §§1–2, §4, start of §5; §3 skimmed.

He defends the commonality strategy for the renormalization group itself. "RG explanations identify common properties of microscopically quite different physical systems", namely "the symmetry properties of the order parameter and the spatial dimensionality of the physical system." [P: §4] Batterman's reply, that these properties "are not sufficient for a system to exhibit the upper level universal behavior", asks too much, since mean kinetic energy is not sufficient for the gas law either. [P: §4, quoting Batterman 2000, p. 136] The common property need only be "a non-redundant part of an explanation". [P: §4] He sets aside whether the explanation is causal or reductive. [P: §1]

For the essay: the common properties are the candidates for what an admissible map preserves. In a network the analogues would be the properties that every retrained instance shares: architecture, loss, data distribution. That gives objection 2 of §2.7 its exact form. A subspace common to all seeds may be explained by the data alone. [I]

### Woodward 2023, "Batter(man)ing Fundamentalism", §8

Draft comments, [PhilSci 21684](https://philsci-archive.pitt.edu/21684/). Read: §8 in full, and the opening of §9.

§8 answers Shapiro and Polger, who hold that two realizers either do not differ or differ in some effect, so that multiple realization is rare. Woodward: this neglects that "universality and autonomy must be understood as relative notions--a theory is autonomous or not with respect to certain explananda, effects or information but not others." Water and oil differ in viscosity, and the Navier–Stokes equations are universal across them all the same. [P]

He then meets the opposite charge, that autonomy is trivial because any theory ignores something. Newtonian gravity ignores colour. That is no case of autonomy, because "there is no underlying fine grained theory that makes discriminations on the basis of color that is then screened off by a more macro theory." [P]

And on scope: there is "quite a lot of it", and in organisms the stability is achieved differently, "since in the former case there is selection for structures that actively maintain higher-level order". His note adds: "Selection of various sorts-- not just natural selection but various forms of learning." [P: §8 and n. 8]

For the essay, three uses. [I]

- The relativity to explananda is the essay's relativity to a family of interventions. An objector who says that two seeds differ in *some* behaviour (McCoy et al.) is answered as Woodward answers the ferret case: universal with respect to what?
- The colour case gives a non-triviality condition for admissibility. A shift counts only if a finer theory distinguishes the states it connects. Otherwise stability under it is free.
- The note on learning is the nearest thing in this literature to "a basis can be real because a process selected it". Woodward says that stability can be maintained by a selecting process. He does not apply it to a choice among symmetric alternatives.

### Franklin and Robertson

Already covered in the dossier's §9.3 (*Emerging into the Rainforest*) and §9.4 (their review of Batterman). Not reread.

### Mainwood 2006, *Is More Different?*

D.Phil. thesis, [PhilSci 8339](https://philsci-archive.pitt.edu/8339/). Two places bear on the thesis. Read: the opening of §3.6, §3.7 to §3.7.2, and the opening of §2.4.

*Chapter 3.* "Kadanoff's approach cannot explain universality in the requisite sense. It can account for the values of the critical exponents for a given microphysical model, but not why their values divide them into universality classes." Wilson's approach does explain it, and it operates on a Hamiltonian that "expresses an effective form for the order parameter field, summing up the contributions of many microphysical spins." A procedure that is both wholly microphysical and shows that heterogeneous Hamiltonians share exponents "is unknown in renormalisation theory." [P: §3.7, §3.7.1]

So the class of shifts under which a description is stable is defined at an effective level, not at the bottom. For networks this supports the dossier's remark that the schemes of Mehta and Schwab and of Koch-Janusz and Ringel are real-space schemes, which on Mainwood's and Franklin's account do not explain universality. [I]

*§2.4, symmetry breaking.* Mainwood presents symmetry breaking as the New Emergentists' central mechanism, responsible for "a “switch” in good coordinates when the system takes on certain configurations." [P: §2.4] This is the physical model for the thesis's second clause. In a ferromagnet the law is symmetric, the magnitude of magnetization is fixed by the law, and its direction is fixed by an accident of history. In a network the loss is symmetric under a group, the subspace is fixed by the data, and the axes are fixed by the initialization, the optimizer or weight decay. [I] Nobody read here draws the parallel. Kunin et al. and Shi et al. come closest, and use the vocabulary of symmetry and gauge without the physics of broken symmetry. I did not read §2.4 past its opening.

### What this adds to §9 of the dossier

- Batterman and Rice's note 11 is a primary source for the claim that universality-class stability is not interventionist. The dossier had it only from Woodward.
- The dispute between Batterman and Rice on one side and Lange and Reutlinger on the other is about what explains the stability. The essay's clause is about whether a map has it. The essay can stay out of the dispute, and should say that the shared features are what a reductionist expects to find beneath an admissible map. [I]
- Woodward's colour case is a condition the admissibility clause lacks.

---

## 6. Corrections to the brief

1. **The classical tests.** The brief lists the definitional, logical and linguistic tests, with Geeraerts 1993 and Tuggy 1993, as tests of the polysemy/homonymy distinction. They are tests of polysemy against vagueness. [P: Geeraerts 2016] The polysemy/homonymy line is drawn by etymology and judged relatedness, and co-predication is the syntactic test that bears on it. [P: Trott and Bergen; Haber and Poesio] Neither 1993 paper was read.
2. **"Polysemantic" at its origin does not conflate.** *Zoom In* defines it by unrelated inputs and denies a shared feature. The conflation is in later usage. [P]
3. **Adam is a provisional suspect.** Elhage et al. say "provisionally conclude" and "we cannot claim to have conclusively put the blame on Adam". [P] The brief's wording is accurate; the essay's sentence "Adam normalizes each coordinate's update separately" should keep the qualification.
4. **"Some labs" is one lab in 2025.** Google DeepMind's team announced the pragmatic turn, in March and December 2025. Anthropic's CEO argued the opposite in April 2025. Anthropic's own narrowing is December 2026 (sibling report). [P]
5. **Thesis 4's wording against the published essay.** `future-post-ideas.md` says "a real feature is a subspace that survives retraining". The essay's December 2026 note says a retrained network is a different system that needs its own map. [P] These need reconciling before drafting (§2.7, objection 1).
6. **Roeder, Metz and Kingma.** Confirmed as ICML 2021, PMLR 139. [P: proceedings page] The arXiv version is July 2020.
7. **Li et al.** arXiv November 2015; published at ICLR 2016. [P]
8. **Paulo and Belrose; Gurnee et al.; Huh et al.; Ainsworth et al.; Entezari et al.; Sutter et al.; Rodd, Gaskell and Marslen-Wilson 2002; Klepousniotou 2002.** Authors, years and titles as recalled. [P or A; Crossref for the two journal articles]
9. **Heap et al.** The paper I had in mind as *Sparse Autoencoders Can Interpret Randomly Initialized Transformers* now carries the title *Automated Interpretability Metrics Do Not Distinguish Trained and Random Transformers* (v2, 27 January 2026). [P]
10. **The dossier's §9.2 entry for Batterman and Rice** is marked [S]. Both quotations are now verified in the primary text.

---

## 7. Not found or not read

**Behind a paywall or a block.**
- Geeraerts 1993 and Tuggy 1993 (*Cognitive Linguistics* 4(3)); De Gruyter returned empty pages to `curl`. Tuggy is reprinted in Geeraerts (ed.), *Cognitive Linguistics: Basic Readings*; a copy on a university course page turned up in a search and was not used.
- Cruse, *Lexical Semantics* (1986) and his 1982 paper; Apresjan 1974; Zwicky and Sadock 1975 (the Stanford PDF is a scan without text).
- Rodd, Gaskell and Marslen-Wilson 2002 and 2004; Klein and Murphy 2001; all four Klepousniotou articles beyond their abstracts.
- Vicente and Falkum, "Polysemy", *Oxford Research Encyclopedia of Linguistics* (CAPTCHA).
- Lange 2015 beyond its abstract.
- McKenna, "Lange on Minimal Model Explanations" and Povich on minimal models: PhilArchive blocked both.

**Downloaded and not read, or read only in abstract.**
- Kunin et al., *Neural Mechanics* (arXiv 2012.04728); Klabunde et al.'s survey of similarity measures (arXiv 2305.06329); Park, Choe and Veitch on the causal inner product (arXiv 2311.03658) beyond its introduction; Geiger et al.'s distributed alignment search (arXiv 2303.02536); Marshall and Kirchner (arXiv 2401.17975); Nguyen, Yosinski and Clune on multifaceted neurons (arXiv 1602.03616); Bereska and Gavves's review (arXiv 2404.14082); Millière and Buckner, Part II (arXiv 2405.03207); Beckmann and Queloz (arXiv 2507.08017); Grindrod on SAEs and holism (arXiv 2603.26207); Shafran et al. (arXiv 2602.02464); Dalili and Mahdavi (arXiv 2606.06333) beyond its abstract.
- Most of the long papers in §2.1 were read in abstract and introduction only, as the table says. In particular no experimental section of Li et al., Kornblith et al., Gurnee et al., Lan et al. or Zhong et al. was read, and no number from them is reported here beyond their abstracts.
- Mainwood's chapters other than the passages listed.

**Named in the brief and not reached.**
- Hyvärinen and Morioka's original nonlinear-ICA papers.
- The replies to the Platonic hypothesis (Gröger et al., Koepke et al., You et al.), known only through Shi et al.
- Causal scrubbing; Dalrymple et al. on guaranteed-safe AI; the present state of ARC's heuristic-arguments work.
- Lottery-ticket results beyond Frankle et al.'s abstract.

**Searched for and not found.**
- A statement that "polysemantic" is a misnomer, or an application of the polysemy/homonymy distinction to neurons or features (two web searches).
- A reality criterion for features stated as invariance under retraining, with an account behind it; or stability across retraining proposed as the restriction on the maps of a causal abstraction (three web searches, and full-text searches of Sutter et al. and Geiger et al.).
- A tie between interpretability's "universality" and the renormalization group, in *Zoom In*, Chughtai et al., Gurnee et al. or Huh et al.
- A study that measures the stability of *subspaces* (not units or dictionary features) across retrained language models at scale, after Li et al. and Raghu et al. Lan et al. and the crosscoder note are the nearest, across different models.
- The philosophical ancestor of "the real is the robust" was not searched. Wimsatt's robustness analysis is the name I recall. [U]

**Limits of the pass.** Web searches were few, about fifteen. PhilPapers was not searched. Abstract-level readings carry the risk that a paper's body qualifies its abstract. No subagents were used, and all labels are from this one pass, which was interrupted once and resumed from the same downloads.
