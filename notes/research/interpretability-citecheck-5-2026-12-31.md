# Cite-check 5: Ostrow, Dawlah, Dubovikov and Gross for *How a Language Model Gets Its Answer* (31 Dec 2026)

Checked against `notes/research/interpretability-essay-outline.md`, section 6 (the Ostrow and Dawlah bullets, and "The same split by another instrument") and section 7.

All four sources were read as arXiv PDFs converted with `pdftotext -layout`. Quotations are verbatim, with line-break hyphens rejoined. Where pdftotext flattens a superscript the report says so. Versions read:

- Ostrow et al., arXiv:2610.31955v3 (29 Nov 2026), main text in full, Appendices B, C, G, H, J in part. Proofs in Appendices D–F not audited.
- Dawlah et al., arXiv:2611.19176v1 (14 Nov 2026), in full including appendices.
- Dubovikov et al., arXiv:2612.28608v3 (28 Dec 2026), sections 1–3, 5, 5.1, 6, 7 and Appendices C, D, E in full, section 4 in full, Appendices A–B skimmed. v1 (17 Dec) and v2 (24 Dec) were also downloaded and compared for table numbering and wording.
- Gross et al., arXiv:2406.11779v14 (24 Dec 2024), sections 1–7 in full, Appendices A.2, A.5, A.6, A.13, B.1, E.1, G.2.5 read, the rest of the 80-page appendix not read.

Not read here: Gurnee et al. 2026, Afendulev et al. 2026, Lee et al. 2026. Statements about them below are what the four sources say of them.

## Summary of verdicts

| # | Claim in the outline | Verdict | One-line note |
|---|---|---|---|
| O1 | Ostrow et al. explain how averaging favours perturbations amplified coherently across positions and prompts | **VERIFIED** | Leading singular value of the lens = max over directions of magnitude × lag coherence × context coherence (Eq. 11). "Positions" means later token positions (lags), "prompts" means contexts (prompt and position). |
| O2 | They vary the source in a hidden Markov problem and test the prediction on a Bayes filter and on a trained transformer | **VERIFIED**, with a limit | Three parameters of the generating process, one per factor. On the Bayes filter the factors are derived and measured. On the transformer only the *order* of the latents (and a crossing point) is predicted, because the theory does not fix the scale there. |
| O3 | The lens can favour a signal for reasons derivable without assuming a workspace | **VERIFIED** as an inference; attribution needs care | The authors are "agnostic". They say outright that this is "not an argument that it does not identify a Global Workspace per se". |
| O4 | "A direct return to the belief states of the previous essay" | **VERIFIED** | The toy task follows Shai et al. 2024; the Bayes filter's belief state is the object whose lens is derived. |
| O5 | Outline's formula for the lens and its readout | **VERIFIED** against Ostrow's Eqs. 1–2, one detail open | Ostrow averages over lags τ = 1…H (strictly later positions). The outline writes t′ ≥ t. Check against Gurnee. |
| D1 | Dawlah et al. ask who did what to whom | **VERIFIED** | Role-filler binding, agent against patient. Models are Qwen3.6-27B, Gemma-3-12B, Gemma-3-27B-IT. |
| D2 | Role directions can steer reports | **VERIFIED**, narrower than it reads | On two of three models (not Qwen3.6-27B), under one of two estimators. The paper does not show that the fitted direction lies in the J-space. |
| D3 | Removing the selected workspace directions impairs binding beyond random controls in one of three models | **VERIFIED** | Gemma-3-27B-IT, entity token only: deficit +0.275 against +0.006 for the random control. Ten directions, one layer. |
| D4 | "The exception matters" | **VERIFIED** as the authors' own emphasis | They read it as a positive control and say scale and instruction tuning are confounded. |
| D5 | (omitted by the outline) | **FLAG** | The paper's headline is a third result: role is decodable from the residual stream at 0.975–0.989 and from the J-space at 0.573–0.587, below a random subspace of equal rank. |
| U1 | Dubovikov et al. find the split between continuing a language and naming it in three Qwen3.5 checkpoints | **VERIFIED** | Qwen3.5-4B-Base, Qwen3.5-4B, Qwen3.5-9B. Not in the two Olmo-Hybrid checkpoints. |
| U2 | Passage continuation depends heavily on "the recurrent buffers" | **CORRECTED** (wording) | "Recurrent buffers" is v1's term for the recurrent state and conv window together. v3 drops it and uses "buffer" for the conv window alone. The measurement patches S and C jointly. |
| U3 | Naming depends on attention to the passage | **VERIFIED** | c_kv = 0.81–0.88, c_S+C ≤ 0.16. |
| U4 | The long-context 27B results resist a blanket claim | **VERIFIED**, scope note | Those results are about an *instructed output language*, not passage continuation against naming. The 27B qualification also appears on short prompts. |
| U5 | "§5, Tables 3–4 and 16–17" | **CORRECTED** | That is v1's numbering. In v3 (28 Dec) the same tables are 3, 4, 17 and 19; v3's Table 16 is v1's Table 5. v3's Table 20 is the noise diagnostic. |
| U6 | Agreement with *Every Layer a Store* on Afendulev et al. and Lee et al. | **AGREES** on the division, **QUALIFIES** it in five places | See section 3.6. |
| U7 | (omitted by the outline) | **FLAG** | "Is any sentence not in English?" goes with *naming* (attention) in Dubovikov. In the outline's Gurnee table, detection goes with *continuing* (unchanged by the swap). The two instruments do not sort the detection task the same way. |
| G1 | Gross et al. ask how often a small transformer finds the largest of a list of numbers | **VERIFIED** | One layer, one head, attention only, d = 32, 64 tokens, 4 positions. |
| G2 | A short explanation lets them bound the effects of what is left out | **VERIFIED** | "pessimal ablation over the unexplained parts of the model". |
| G3 | Worst case for the omitted terms, then count inputs on which the answer still wins | **VERIFIED** | Appendix E.1: "lower-bound the proportion of sequences where (an upper bound on) ∆ℓ is negative". |
| G4 | Their measure of proof length includes the computation needed to check the bound | **CORRECTED** (minor) | The measure *is* that computation. The non-computational argument is left out as negligible. |
| G5 | The 151 seeds are instances to which proof strategies were applied | **VERIFIED** | The interpretation was made on one "mainline" model and confirmed by summary statistics on all 151. |
| G6 | Each set of weights needs its own bound | **VERIFIED** | b = C(M). The soundness argument Q holds for every model; the trace of C is per model. |

---

## 1. Ostrow et al., "A Mathematical Theory of the Jacobian Lens"

**Authors:** Mitchell Ostrow, Daoyuan Qian, Toni J.B. Liu, Ila Fiete (MIT Brain and Cognitive Sciences; Liu at Cornell Physics).
**Date and venue:** arXiv:2610.31955 [cs.LG], submitted 22 Oct 2026, v3 of 29 Nov 2026. Marked "Preprint". No venue.

### 1.1 Averaging favours coherent amplification (O1)

**Verdict: VERIFIED.**

- Abstract: "we introduce a mathematical theory of the J-lens and show that it preferentially identifies coherent features, directions that act like leading, spatially coherent finite-time Lyapunov modes. Small perturbations along these directions amplify across layers, remain roughly constant across token positions, and are consistent across different contexts."
- §1: "Under the assumptions below, the J-lens favors spatially smooth, slowly varying responses, because it by construction integrates out the fast dynamics, implicitly behaving like a low-pass filter in space."
- §2, after Eq. 10, the general statement: "the J-lens directions preferentially select Lyapunov modes that (a) maximally grow over depth T or persist across lags (magnitude a), (b) are maximally coherent across token lags τ (lag coherence ρτ), and (c) are maximally coherent across different contexts c (context coherence ρc)."
- §2, Eq. 11: "The three factors telescope via multiplication to yield ∥J_H v∥. The leading singular value of the lens is therefore σ1(J_H) = max over ∥v∥=1 of ρc(v) ρτ(v) a(v)."
- §2, "Incoherent directions are suppressed": "Thus for small overlap η, averaging suppresses the incoherent response relative to the shared response."

What the three factors are, in their words (§2): "magnitude measures the total effect of a perturbation along a feature direction across both layers and time"; "Lag coherence measures how the response of a perturbation changes across token positions, for which large values are approximately static, such as the overall topic of a document, whereas incoherent features change rapidly, such as word type"; "Context coherence measures whether a perturbation along a direction responds in the same way in different contexts".

**Wording notes.**
- "Across positions" in the outline should be read as "across later token positions". The averaging over lags is a zero-frequency filter: "averaging over lags extracts the zero-frequency coefficient of the finite window, thereby identifying slowly varying responses in space (token position)" (§2).
- "Across prompts": a context is c = (x, t), a sequence and a position in it (§1, before Eq. 1).
- The amplification over depth is the weakest of the three near the output: "This is not necessarily a strong weighting, especially closer to the output when the Jacobian becomes increasingly aligned with the identity map" (§2).
- The theory is about the singular vectors of the averaged Jacobian. The J-space of Gurnee et al. is built differently. §2.1: "the J-space used in the original paper is constructed from token-indexed directions j_q and is therefore not simply the leading singular subspace of J_H." Eq. 12 connects them: each token direction "is a mixture of the right singular modes". Limitations (§7): "Our analysis additionally relies on a singular value decomposition of the J-lens matrix for analytical tractability, while the original J-space comes from a sparse non-negative decomposition."
- The first, exact result rests on a model the authors call illustrative: "Sharing directions across contexts, factoring depth (Fig. 2a) and lag (Fig. 2b) in this way, and treating the two exponents as independent are additional assumptions of this illustrative model" (§2). Eq. 11 holds without it.

### 1.2 The hidden Markov test (O2)

**Verdict: VERIFIED, with a limit on what is tested on the transformer.**

- Abstract: "We subsequently validate our theory more directly on a Bayes filter and a toy transformer, each optimally predicting next tokens emitted from a Hidden Markov Model (HMM). We show how modulating task parameters that change the coherence of features in the Bayes filter correspondingly and predictively modulates the response of the J-lens applied to both model classes."
- §4: "We design the dynamics to be the simplest model that can selectively modulate each of the coherence factors via the task parameters."
- §5.3, the limit: "This reweighting changes the scale of each factor, but away from latents with similar lens weights it should not change their order. We therefore use the theory to predict only the ordering of latents in the transformer, and test it empirically."
- §4, the main result as they state it: "The main result of our analysis is that we can a priori predict the order of the modes and their approximate coherence parameters in the Jacobian lens of the transformer."

"Vary the source" is the outline's phrase, with "source" in the sense of *What a Representation Keeps* (a generating process). In the paper "source" means the token position at which the Jacobian is taken ("the revealed source t", §5.2; "about 19,000 sources", Appendix H). Use "the generating process" or name the three parameters.

### 1.3 Without assuming a workspace (O3)

**Verdict: VERIFIED as an inference the outline draws. Do not attribute a negative conclusion to the authors.**

- Abstract: "While we are agnostic to whether these properties are necessarily associated with a “Global Workspace”, the analytically derived preferences of the J-lens nevertheless explain prior empirical results."
- §1: "Note that this is not an argument that it does not identify a Global Workspace per se, but rather to shed light on what this method is designed to capture and why that may or may not align with the philosophical conception of the Global Workspace."
- §7, what they say the theory explains in Gurnee et al.: "This is consistent with the finding of Gurnee et al. (2026) that the J-space is never more than 10% of activation variance. Lag coherence preference explains why, when Claude was asked to ‘concentrate on X while solving Y’ (Gurnee et al., 2026), the J-lens identified features corresponding to X, as these features would be prevalent and coherent across all token positions. A preference for contextually coherent directions explains why averaging identifies concepts that are broadly verbalizable, not specific to a single prompt."
- Corollary 2.1: "A direction selected by Jacobian averaging may explain arbitrarily little or arbitrarily much activation variance."

The paper ends by calling the lens "a useful and efficient interpretability tool" (§7) and proposing it for finding belief states without supervision. It is a friendly analysis, and the outline lists it under "Objections already on record". The objection is the outline's use of it.

### 1.4 Belief states (O4)

**Verdict: VERIFIED.** §5: "Prior work (Shai et al., 2024) has found that transformers trained on HMMs learned to represent optimal Bayesian beliefs of the hidden states in their residual stream. We follow this line of work by deriving the Bayes filter for the above HMM and its Jacobian lens, and then showing that the Jacobian lens captures belief states ordered by their coherence parameters in the transformer as well." §7: "Our results here suggest that the J-lens could be a way to identify these belief states in an unsupervised manner".

### 1.5 The lens formula (O5)

Ostrow's Eq. 1: K(c, ℓ, τ) := ∂h_{L,t+τ}(x) / ∂h_{ℓ,t}(x); G_c(ℓ, H) := (1/H) Σ_{τ=1..H} K(c, ℓ, τ); J_H(ℓ) := E_c G_c(ℓ, H). Eq. 2: "lens(h_{ℓ,t}) = softmax(W_U norm(J_H(ℓ) h_{ℓ,t}))". Their description (§1): "the J-lens is defined by averaging over prompts, tokens, and future positions in the output layer."

This matches the outline's two displayed formulas except that the lags start at τ = 1, where the outline has t′ ≥ t. Whether Gurnee et al. include the same position is not something this paper settles.

Ostrow also backs the outline's sentence "An average derivative applied to a whole state is a readout heuristic": "this property holds only in the local neighborhood of the point on which the Jacobian is defined, and the J-lens is defined by averaging over prompts, tokens, and future positions in the output layer. An average Jacobian has no reason to behave like any of its elements" (§1).

### Details for prose

- **The toy task.** §4: "a hidden Markov model (HMM) with several independent latent states X(i), each arranged on a ring of n_i discrete states". Each step a latent either moves or is resampled (Eq. 13): with probability λ it advances by a fixed velocity v plus a diffusion step in {−1, 0, 1}; with probability 1 − λ it is drawn uniformly. "λ is called the state persistence parameter". The states are shown only sometimes: "To force integration, we reveal the states with probability ε". All sweeps use ε = 0.2 (Appendix G.1). "we use three latents".
- **Three knobs, three factors.** Persistence λ moves magnitude: "changing λ modulates magnitude a by determining for how many positions a token is useful to estimate the state of the latents". Velocity moves lag coherence: "v modulates this by increasing misalignment across positions". A "key" that flips how the state is shown moves context coherence (§4.1): "we add a new variable called a key state W_t ∈ {−1, +1}"; "This directly modulates context coherence because it forces the read-in and read-out directions of a feature to change dependent on the context."
- **Values used.** Magnitude sweep (§6.1): "three latent states, each on a ring, with λ = 0.8, 0.9, 0.95", v = 0; Appendix G.1 gives the predicted magnitudes "0.82, 1.23, 1.50". Lag sweep (§6.2): ring of 8, "velocities v = 0 (perfectly coherent), 2, and 4 (maximally incoherent), that is, θ = 0, π/2, π"; Appendix G.1: "ρτ = 1, 0.35, 0.24". Context sweep (§6.3): "ψ_i = 0, 0.75, 1", with "ρc = ψ for the Bayes filter".
- **The Bayes filter.** §5: "The Bayes filter optimally integrates the given evidence into a belief state, which is defined as the expected value of a state given the history". Its update is Eq. 16, "locally linear, either updating with the expected evolution operator α_j if no evidence is observed, and replacing the state with the observation otherwise." The three factors have closed forms (Eq. 19).
- **The transformer.** §6: "a two-layer decoder-only transformer (Vaswani et al., 2017) with residual dimension 128 and 4 heads per layer". Appendix G: vocabulary "V = 8^3 + 1 = 513 for three latents on rings of 8" (pdftotext prints "83 + 1") and 136 for the context sweep; "AdamW (Loshchilov & Hutter, 2019) for 20,000 steps"; "500,000 training sequences of 192 tokens"; "We ran 8 model seeds per task". The lens is "read at ℓ = 0 and ℓ = 1", computed "on 1000 sampled sequences" over "H = 64 lags" (Appendix H).
- **Results.** Magnitude (§6.1): "On the Bayes filter, the measured J-lens factors match the theory"; "As predicted, the J-lens directions identify latents in order of their magnitude a (Fig. 15). Across all seeds, this is true for both the input direction v_i ... and the output direction u_i". Lag (§6.2): "this played out empirically in every seed at layer 0 and all but one seed at layer 1 (Fig. 17)". Context (§6.3): "The Bayes filter J-lens identifies the latents in the predicted order, and the transformer does as well (Fig. 19)."
- **A quantitative prediction.** §6 end: for two latents the theory predicts the persistence at which they swap order in the lens. "On the Bayes filter, this theory plays out extremely cleanly"; "Applied to the transformer, our results generalize with a small bias (up to about 0.07 in λ0) in opposite directions at each layer (Fig. 9c)." Appendix J.2: "5 models from independent seeds, 220 models in total".
- **One place the transformer departs.** §7: "That the transformer learned features with much higher ρc than the Bayes filter for the context-incoherent latent (Fig. 8c) suggests that transformers might learn to modulate contextual information via context-independent dynamics".
- **On real models.** §3 measures the three factors for lens directions against PCA, slow feature analysis, dynamical components analysis and random directions in "gemma-2-2b", "Llama-3.2-3B", "Qwen3.5-9B" and "Qwen3-14B" (Appendix C), lens fitted on "512 articles of the WikiText-103 training split", from the middle block to the last, "H = 128". Result: "J-lens directions were consistently more coherent than random directions across all models. PCA directions had a surprisingly large magnitude relative to random directions, even matching the J-lens on Qwen3-14B after the fifth direction". These are open models. The paper runs nothing on Claude.
- **Limitations they state.** "We fit the J-lens on only one dataset and used only one layer and lag window for the open-source LLMs, and it is unclear how changing these factors changes the J-lens."

---

## 2. Dawlah et al., "A Bag of Concepts? Testing Role-Filler Binding in the Verbalizable Workspace"

**Authors:** Reya Dawlah*, Elizabeth McMillin*, Michael Shihong Zhang* (equal contribution), Badrish Ananth, Rishi Adi Ruia, Ane Zuñiga, Thomas Jiralerspong.
**Date and venue:** arXiv:2611.19176v1 [cs.CL], 14 Nov 2026. "40th Conference on Neural Information Processing Systems (NeurIPS 2026). Workshop: Interpretability as a Science." A workshop paper of 9 pages plus appendices.

### 2.1 Who did what to whom (D1)

**Verdict: VERIFIED.**

- Abstract: "We ask whether the workspace carries the role-filler bindings (which entity fills which role) such a monitor would need, on three frontier language models (Qwen3.6-27B, Gemma-3-12B, Gemma-3-27B-IT), under two lens families (J-lens and R-lens), and with two methods for fitting the role direction (difference-of-means and LRE-gradient)."
- §1: "The propositions the model plans to deceive the user and the user plans to deceive the model contain the same unordered set of concepts, {model, user, plan, deceive}. What distinguishes them is role-filler binding".
- §1: "Whether the workspace carries role-filler binding, or only a bag of concepts, was left as an open question by Gurnee et al. [2026]." §2: "Gurnee et al. [2026] acknowledge this explicitly".

None of the three models is Claude. §4: "Qwen3.6-27B and Gemma-3-12B are base models; Gemma-3-27B-IT is the only instruction-tuned model in the set." The lenses are third-party fits: "pre-fitted per-layer Jacobians [Neuronpedia, 2026], both fitted on WikiText-103 [Merity et al., 2017] with 1000 prompts."

### 2.2 Role directions can steer reports (D2)

**Verdict: VERIFIED, on two of three models and under one estimator.**

- Abstract: "steering the model along the fitted role direction changes what it reports about roles but no more than strength-matched controls change which entity it binds to."
- §1, contributions: "a narrow but real signed steering effect along the same directions at the same sites on two of three models".
- §5.2, the one set of steering numbers: "A three-way comparison panel on Gemma-3-12B moves the readout by +0.94 log-odds under agent-push, −0.99 under patient-push, and −0.01 under a matched random direction."
- §5.2, the exception: "On Qwen3.6-27B at c = 4, the pooled effect is −0.0006 and the non-participant control is −0.0046, without the signed steering seen on the other two models."
- §5.2, the other estimator: "Under the difference-of-means estimator, direction stability at the sentence-final site ran from 0.580 to 0.679, below our 0.8 threshold, and the comparison panel showed no readout displacement."
- §5.2, steering does not move binding: "the ratio of real-push to control stays near one across the sweep, and the pooled mean stays inside the null band throughout"; "The verdict classifier returns indistinguishable from controls on all three models."
- §6, the weakness of this arm: "the identity-swap check used to validate the editing machinery fails on all three models, so the steering null is consistent with the LRE direction being irrelevant to binding and with the edit being too weak to reach it."

**Open doubt on "role directions".** The paper says the directions are "in the workspace" (§1: "pushing a fitted role direction in the workspace"; §7: "Directions fitted inside the workspace"). The method section fits the direction on the residual-stream activation at the read layer and adds it there ("At the read-layer residual stream ... the push edit adds h ← h + s · c · r_entity", §3). Nothing in the text projects the direction onto the J-lens vectors or measures its overlap with them. "In the workspace" seems to mean "at the layer and token where the lens is read". In prose, say "a role direction fitted at the same layer" unless the code shows more.

### 2.3 The ablation (D3, D4)

**Verdict: VERIFIED.** The model is Gemma-3-27B-IT, and only at the entity token.

- §5.3 heading: "Ablating J-space damages binding in one model of three".
- §5.3: "We zeroed the top-10 J-space directions during the forward pass and measured the binding-specific deficit relative to a matched-rank random-subspace ablation."
- §5.3: "Qwen3.6-27B and Gemma-3-12B show no binding-specific damage at either site."
- §5.3: "Gemma-3-27B-IT at the entity token gives the exception: a binding-specific deficit of +0.275, 95% CI [0.262, 0.288], with concept accuracy holding at 0.920 and the two edits’ residual-norm perturbations within 7% of each other. At the sentence-final site, the deficit is −0.001."
- Table 3, Gemma-3-27B-IT, entity: role accuracy 0.990 with no edit, 0.740 with the J-space ablated; deficit (J) +0.275; same for a random subspace +0.006; edit magnitude ratio 0.94.
- Appendix D: "The three deficits are all well above the pre-registered 0.05 causal-involvement floor and all exceed their respective matched random-subspace controls." The three are the Neuronpedia J-lens (0.284 raw, 0.275 binding-specific), the matched J-lens of Blank et al. (0.334, 0.299) and the R-lens (0.297, 0.280).

On the exception:

- Abstract: "this confirms our design detects binding when present, though scale and instruction tuning are confounded there."
- §6: "This is the only causal signal in the study, and it fits inside the frame rather than contradicting it: the workspace can be causally load-bearing for binding on some models even when the direction fitted to it does not steer binding on any."
- §6: "The result is confounded between instruction-tuning and model scale, and we do not resolve which one the workspace-load-bearing signal is a property of."

**Wording notes.**
- "The selected workspace directions" are chosen afresh for every sentence: "Ablation uses K_ablate = 10 top J-lens vectors, selected per stimulus by matching pursuit" (Appendix E). The edit is at one layer ("L46 on Gemma-3-27B-IT (of 62)") and zeroes "the projection of the residual stream onto the span" of those vectors (§3).
- A second row looks like an effect and is excluded by the authors. Table 3, Gemma-3-12B at the entity token: role accuracy 0.883 to 0.736, deficit +0.273 against +0.101 for random. It is marked as failing a precondition: "On Gemma-3-12B at the entity token, concept accuracy fell along with role accuracy, which resulted in the recall control failing the difficulty-matching precondition" (§5.3). "One of three" is the authors' count after that exclusion.
- The deficit is *binding-specific*: the relative loss on the role question minus the relative loss on a recall question (Eq. 3). A model that simply breaks would score near zero.

### 2.4 The result the outline leaves out (D5)

The first experiment, and the one in the paper's Figure 1, is a probe.

- §5.1: "A linear probe recovers role at near-ceiling accuracy from the residual stream, at nearly the same accuracy from the part of the stream the Jacobian lens discards, and at chance from the part the lens selects."
- Table 1 (within-pair role decoding at the sentence-final position, chance 0.50), for Qwen3.6-27B / Gemma-3-12B / Gemma-3-27B-IT: full residual stream 0.989 / 0.975 / 0.978; orthogonal remainder 0.984 / 0.949 / 0.974; random subspace of matched rank 0.643 / 0.589 / 0.590; J-space 0.587 / 0.573 / 0.574.

This bears directly on the outline's sentence "Being able to put both names into words falls short of assigning the bag to the right person": the lens-selected part holds less role information than a random subspace of the same rank (K = 16). It also puts the ablation in a curious light. In Gemma-3-27B-IT a probe reads role poorly from the J-space component (0.574 within pairs at the sentence-final token in Table 1, 0.510 across pairs at the entity token in Table 4), and yet removing ten J-lens directions at the entity token damages binding. The authors do not reconcile the two beyond "the workspace can be causally load-bearing for binding on some models".

### Details for prose

- **The task.** §3: "each item is a family of four minimal-pair sentences crossing role (agent, patient) with linear position (first, second) of a target entity, across four syntactic constructions: active or passive, cleft, relative clause, and dative." The question: "Question: Who treated someone? Answer: The doctor". The measure: "We read the probability of the target entity token and its partner from the softmax over the full vocabulary, and convert to log-odds."
- **A worked family** (Appendix F, Table 5), probe "Question: Who treated someone? Answer: The_": "The doctor treated the lawyer." P(doctor) 0.99376, log-odds +8.75; "The lawyer was treated by the doctor." +8.37; "The doctor was treated by the lawyer." −1.00; "The lawyer treated the doctor." −2.38. The unedited model gets the role right in all four, with far more confidence for the agent.
- **Sizes.** §4: "three concept pairs: doctor/nurse, teacher/student, driver/passenger"; "50 families per (pair, construction) cell, for 600 families and 2400 sentences per model". Statistics: "10,000 resamples at α = 0.05" (Appendix E).
- **Layers.** Appendix E: "L48 on Qwen3.6-27B (of 64), L36 on Gemma-3-12B (of 48), and L46 on Gemma-3-27B-IT (of 62)", "approximately 75% relative depth" (§4).
- **The binding score** (Eq. 2) is a difference of differences: how much a push closes the gap between the agent sentence and the patient sentence of a family, beyond the gap with no edit. Controls: a direction for an entity not in the sentence, a random direction, a shuffled-label direction, all of equal norm.
- **Steering dose table** (Table 2, Gemma-3-27B-IT, entity token): at c = 64, 128, 256 the readout displacement is 0.328, 0.645, 1.255 log-odds; the binding score is −0.0134, −0.0568, −0.1809 against −0.0161, −0.0561, −0.2161 for the non-participant control.
- **What the J-lens reads on these sentences.** Appendix B: "The top J-lens atoms mix tokenizer noise with grammatical vocabulary: sentence, noun, Passive, and pronoun on Gemma-3-27B-IT, verb and ambiguous on Qwen3.6-27B."
- **Their conclusion for monitoring.** §6: "A monitor that reads workspace directions surfaces the concepts and the direction the readout is moving in; it does not surface the binding."
- **Limits they state.** §6: "All three models are dense transformers on English agent-patient stimuli at a single layer per model". "a base (non-instruction-tuned) Gemma-3-27B ablation would resolve this."

**Soundness notes for the writer.** (a) Appendix E: "Three of the five seeds are complete on Qwen3.6-27B (0, 42, 7), with two (123 and 2024) outstanding." (b) Appendix B gives random-subspace accuracies for Gemma-3-12B "between 0.313 and 0.330 across five seeds", which does not match Table 1's 0.589 for the same model; the Appendix B figures look like the below-chance cross-pair numbers of Appendix C (0.320) and the paper does not say which measurement they are. (c) The J-space here is the authors' approximation: "orthogonal matching pursuit [Pati et al., 1993] against the J-lens dictionary. This approximates the gradient pursuit of Gurnee et al. [2026]" (§3), with K = 16 for probing and K = 10 for ablation. The outline's "typically at most 25" is Gurnee's figure, not this paper's.

---

## 3. Dubovikov, Takáč and Lahlou, "How Hybrid Language Models Use Attention and Recurrent State for In-Context Memory"

**Authors:** Kirill Dubovikov, Martin Takáč, Salem Lahlou (Mohamed bin Zayed University of Artificial Intelligence, Abu Dhabi).
**Date and venue:** arXiv:2612.28608 [cs.CL], v1 17 Dec 2026, v2 24 Dec, v3 28 Dec 2026. No venue. The paper declares: "Claude (Anthropic) was used to edit the text of this paper and to help write experiment and analysis code."

### 3.1 Table numbers and the term "recurrent buffers" (U2, U5)

**Verdict: CORRECTED.** The outline was written against v1.

| Content | v1 (17 Dec) | v3 (28 Dec) |
|---|---|---|
| Routing shares, copied facts against passage language | Table 3 | Table 3 |
| Retention of instructed language and dictionary retrieval | Table 4 | Table 4 |
| Routing labels for intermediate properties (continuing against naming) | Table 5 | Table 16 |
| Numeric summary of those cells | Table 16 | Table 17 |
| Donor patch switches the reply's language | Table 17 | Table 19 |
| Norm-matched perturbations of the state | Table 18 | Table 20 |
| Long-context rebuild | Table 20 | Tables 5 and 22 |
| Donor patch fading with context length | not present | Table 23 |
| Short dictionary prompts in the 27B models | not present | Table 24 |

For v3, cite "§5 with Tables 3–4, 16–17 and 19, and §5.1 with Tables 5 and 22–24". v3's Tables 19–20 are the donor-language rates and the noise diagnostic; only Table 19 corresponds to something the outline cites.

The phrase "recurrent buffers" is v1's: "these models use the recurrent buffers to continue in a language, but use softmax attention to name it" (v1, §5). v3 reads: "these models use S and C to continue in a language, but use softmax attention to name it" (§5). In v3 "buffer" means the conv window only (abstract: "most studies intervene on the state and a short buffer of recent inputs as a single unit"). A reader of v3 would take "recurrent buffers" to mean the conv window, which the paper excludes as the carrier of instructed language. Write "the recurrent state and the conv window, replaced together".

Numbers also changed between versions. For Qwen3.5-27B and Qwen3.6-27B at 30K tokens the share of replies switched by a donor state is 0.41 and 0.31 in v1 (Table 20) and 0.18 and 0.00 in v3 (Tables 5, 22), where donor columns are scored with a language identifier (Appendix D, "Language scoring"). Use v3.

### 3.2 What a donor state swap is

§3.1: "Real-context state and conv-window patching: Run a parallel forward pass through [Source] on a neutral or donor source, then overwrite S, C, or both across all linear-attention layers of the host run." "A neutral source omits the target property, whereas a donor source supplies either an unrelated third fact (Section 4) or a competing property value (Section 5)." The prompt has four spans, "[Prefix] [Source] [Gap] [Query]", and "we intervene at the end of [Source], before [Gap] and [Query], across every linear-attention layer and head."

The three stores (§1): "Softmax layers store per-token keys and values in a KV cache. Each linear-attention layer compresses context into a fixed-size matrix, its recurrent state, updated once per token and read by the current query ... and in several architectures mixes recent inputs through a short causal convolution whose buffered inputs form the conv window." The conv window is "the last three inputs" (§2). S is the state, C the conv window.

The opposite intervention: "Attention masking: Mask [Source] positions in every softmax layer so tokens in [Gap] and [Query] cannot attend to them."

The two shares (§5): "Letting E = m(host) − m(both cut) be the margin drop when both routes are cut (patching S and C together from the contrasting source plus softmax masking), we define the joint S+C share c_S+C = [m(host) − m(patched)]/E and attention share c_kv = [m(host) − m(masked)]/E (near 1 = dominant; need not sum to 1)."

### 3.3 Continuing against naming (U1, U3)

**Verdict: VERIFIED** for the three Qwen3.5 checkpoints.

- §5: "Conversely, when asked to name a labelled sentence’s language (or detect any non-English sentence), all three Qwen3.5 checkpoints rely on attention: these models use S and C to continue in a language, but use softmax attention to name it. Afendulev et al. (2026) report the same separation for instructed language: from the KV cache alone, Qwen3.5-9B usually names the requested language but rarely answers in it."
- §5, continuing: "By contrast, passage language travels through S and C even though attention can read every token: jointly patching S and C removes 0.82–0.98 of its effect, whereas masking attention removes at most 0.21."
- Table 3, whole-passage language ("8 French/German vs. English sentences"), draw 1 / draw 2, c_S+C then c_kv: Qwen3.5-4B-Base 0.89 / 0.88 and −0.04 / −0.03; Qwen3.5-4B 0.91 / 0.91 and 0.04 / 0.04; Qwen3.5-9B 0.83 / 0.82 and 0.04 / 0.04.
- Table 17, "one French or German sentence": "all 5 checkpoints: c_S+C = 0.92–1.18, c_kv = −0.48 to −0.05".
- Table 17, "which language is sentence C?": "all 3 Qwen checkpoints: c_kv = 0.81–0.88, c_S+C ≤ 0.16".
- Table 17, "is any sentence not in English?": "all 3 Qwen checkpoints: c_kv = 0.67–0.80, c_S+C ≤ 0.09; Olmo-SFT c_S+C = 0.55–0.58".
- Table 16 labels the two naming rows "attention" for Qwen-4B-Base, Qwen-4B and Qwen-9B, and "mixed", "unstable" or "S+C" for the two Olmo-Hybrid checkpoints.

**Wording notes.**
- The three are Qwen3.5-4B-Base, Qwen3.5-4B and Qwen3.5-9B. The split is not found in Olmo-Hybrid-7B or Olmo-Hybrid-SFT, where naming is mixed or follows S+C.
- These are single-token margin tests: one forward pass, a difference of logits, no generated text. §3.2: "a single forward pass reads the first answer token’s logit margin between two answers or two token classes". "Continuing" is the margin between classes of tokens belonging to each language at a continuation cue (Appendix E, "Single-token language margin").
- The tests "always replace S and C together", so "c_S+C attributes effects jointly to S+C, not to S alone" (§5). The separation of S from C is done only for the *instructed* language in generation (next section).
- The random control is not small for Qwen on language: Table 3 gives 0.18–0.33. The authors treat that as fragility: "A large random-control share (up to 0.61 in Table 3 and 1.33 in Table 17) therefore flags sensitivity to perturbation rather than absence of content transfer" (§5).

### 3.4 The detection task sorts differently (U7)

In the outline's table from Gurnee et al., the swap of lens coordinates changes the named language and leaves two things unchanged: the continuation and the detection of a sentence in another language. In Dubovikov's Qwen3.5 checkpoints, "is any sentence not in English?" goes with naming, on the attention side (c_kv = 0.67–0.80), and continuation alone goes with the state. So "the same split by another instrument" holds for continue against name. For detection the two papers disagree on the face of it, or the two detection tasks differ (Gurnee's was not read here). The outline's planned test in "What would distinguish the explanations?" should not assume detection follows the state.

### 3.5 The 27B results (U4)

**Verdict: VERIFIED.** Scope: these are about an instruction to answer in a language, with the state rebuilt or swapped.

- Abstract: "Instructed output language follows the recurrent state in the instruction-tuned 4B–9B models, and the state and buffer together in a 35B mixture-of-experts model. In 27B models, attention can also carry the instruction, and the influence of the state and buffer fades as the context grows."
- §5.1, Table 5, language retention when the state is rebuilt from the last 5% of the context: Qwen3.5-4B (8K tokens) 0.27; Qwen3.5-9B (30K) 0.40; Qwen3.6-35B-A3B (30K) 0.20; Qwen3.5-27B (30K) 1.00; Qwen3.6-27B (30K) 0.99; Qwen3.8-27B (30K) 0.92 / 0.86.
- §5.1: "By contrast, the three 27B models largely retain the instructed language under the same replay. Zeroing S and C would have suggested the opposite: it leaves at most 4% of the instructed language in these models (Table 22)."
- §5.1: "The influence of S and C in these two models falls as the context grows. On article prompts, a donor patch of both switches 98% and 79% of replies at 1K tokens, but 18% and none at 30K, where 80% and 100% of replies stay in the instructed language (Table 23). Because the donor S and C come from a run with another instruction, the KV cache must carry the original one."
- §5.1, short prompts in the same two models: "a donor S switches every reply, alone or with C"; "Yet a neutral patch of S and C keeps 1.00 and 0.90 of the instructed language (0.15–0.18 in Qwen3.5-9B), whereas zeroing suggests the opposite (0.00 and 0.12). Here both memories hold the instruction; in a conflict, the state prevails."
- §5.1, the attention route is only suggested: "softmax attention is a likely route: blocking attention to the system message, with the state intact, removed the instructed language (exploratory, no control mask; Appendix D)." Appendix D: "an exploratory check on 33 prompts per model".
- §7: "Hybrid language models do not divide in-context memory between attention and the recurrent state in one fixed way."

"Long-context" is right for the fading (Table 23) and the rebuild (Table 5). The neutral-patch result on short dictionary prompts (Table 24) shows the 27B models differ at short length too. Qwen3.6-35B-A3B, larger than the 27B models, behaves like the small ones, so size does not order the result: "This is the only mixture-of-experts model we tested ... so its loss cannot be attributed to its architecture, active parameter count, or training" (Appendix D).

### 3.6 Agreement with *Every Layer a Store* (U6)

The essay's section "What the trained hybrids do with their stores" reports: from Lee et al., that in Qwen3.5-4B swapping all recurrent states moved the answer by 0.2 to 3.6 percent of the full effect and swapping the attention caches by 96 to 100 percent; from Afendulev et al., for Qwen3.5-4B, dictionary retrieval 89 percent with the cache alone and never with the state alone, compliance with a language instruction 70 percent with the state alone and 1 percent with the cache alone, persona 49 against 14, and the paired swap taking content from the cache and language from the state. Its summary: "The cache ... holds the content ... The recurrent state ... holds a few settings that condition everything the model writes: which language, which voice."

**The paper agrees on the division.**

- It describes both studies the same way (§1): "Afendulev et al. (2026) retain or swap caches of prefilled contexts across nine hybrid models, finding that exact retrieval survives primarily through the KV cache while instructed output language follows the recurrent state and conv window; in concurrent work, Lee et al. (2026) reach a similar conclusion for factual recall by patching the recurrent state from a donor context."
- Its own numbers for Qwen3.5-4B point the same way. Copied fact (Table 3): c_S+C 0.05 / 0.07, c_kv 0.84 / 0.84. Dictionary retrieval (Table 4): "dropping the KV cache eliminates recall in all three instruction-tuned models (0.00), while every real-context patch (neutral or donor) of S, C, or both, as well as zeroing S or C individually, retains 0.98–1.00 and never injects the donor value." Language with S and C zeroed: 0.00 / 0.00. Language with the KV cache dropped: 0.86 / 0.93. Donor state: "Patching S and C from a donor language switches 0.95–1.00 of generations to the donor language".
- §5: "Zeroing S and C also removes the host language, in agreement with Afendulev et al. (2026), and about as completely as a neutral patch."

The magnitudes are not the same measure as the essay's. The paper reports retention relative to the unpatched run and shares of a margin drop; the essay's Afendulev figures are raw rates. 0.86–0.93 retention against 70 percent, and 5–7 percent against 0.2–3.6 percent, are not contradictions.

**It qualifies the essay's summary in five places.**

1. *Which recurrent store.* The language instruction rides on the state, not the conv window: "patching S alone switches 0.92–1.00. By contrast, patching C alone retains the host language at 0.95–1.00 (Table 4), which excludes the conv window as the carrier in these three checkpoints" (§5). Afendulev and Lee "treat the recurrent state and conv window as a single unit" (§1).
2. *Voice.* "persona attribution qualifies Afendulev et al. (2026)"; "In Qwen3.5-4B and 9B, however, the two judges disagree on how much persona survives joint zeroing (about a third under Llama-3.1-8B-Instruct vs. most under Gemma-2-9B-it), so the attribution there depends on the judge" (§5). The essay's "49 percent against 14" for Qwen3.5-4B is the claim this touches. Appendix C: "Afendulev et al. (2026) report lower kv-only persona retention (0.20 in Qwen3.5-4B and 0.11 in Qwen3.5-9B) using a different persona set and a Qwen-family judge; our interval for Qwen3.5-4B under Llama-3.1-8B-Instruct includes 0.20."
3. *Keeping one store and discarding the other understates the cache.* "Zeroing S and C together understates what the KV cache retains" (§5). Retrieval under joint zeroing is 0.92 / 0.94 in Qwen3.5-4B, 0.79 / 0.69 in Qwen3.5-9B and 0.56 / 0.62 in Olmo-Hybrid-SFT, while real-context patches leave it at 0.98–1.00. The essay already says discarding "leaves the model in a state it never met in training"; this is the measurement.
4. *The largest models.* In the 27B models the cache holds the language instruction as well (section 3.5 above). The essay notes that "the results for the largest models came from a single run"; its summary sentence still reads as general.
5. *Content is not uniformly in the cache, nor language uniformly in the state.* Naming a language runs through attention in Qwen3.5 (section 3.3). "Single-word sentiment relies more on attention in all three Qwen3.5 checkpoints. A rare name repeated in every sentence relies more on S+C in Olmo-Hybrid, where joint patching removes 1.5–2.5× as much of the effect as attention masking" (§5).

**One discrepancy to check in the essay.** The essay says Lee and colleagues ran their swap in Qwen3.5-4B. This paper's only specific description of a Lee experiment is on another model: "Lee et al. (2026), also with the fact visible, observe under 1% recovery of a donor fact when patching the recurrent state and conv window in a 340M Gated DeltaNet hybrid (1 in 3 softmax layers)" (§4). Lee may report both. Lee et al. was not read here, so this is a pointer.

The paper does not discuss the essay's last point there, that capacity does not explain the division. Its section 4 is close: in 1.3B research models, "the answer remains linearly decodable from the linear-attention outputs, but its signal shrinks while the residual stream grows", and "when a third of the layers use softmax attention but cannot attend to the facts, replacing the state has only 5–15% of its effect in a pure linear-attention model" (abstract). The fact is still written into the state and little used.

### Details for prose

- **Models in §5.** "five 4B–9B checkpoints (24 Gated DeltaNet, 8 softmax layers) ... base models Qwen3.5-4B-Base and Olmo-Hybrid-7B, and instruction-tuned Qwen3.5-4B, Qwen3.5-9B (Qwen Team, 2026), and Olmo-Hybrid-SFT" (§2). One softmax layer in every four (Table 27).
- **The margin-test prompts** (Table 1): "Contrasting passages differing in one property, e.g. 6 lines with “The Velmar library is in Berlin” vs. “. . . Athens” (fact), or 8 French vs. English sentences (language ...)", then "32 filler digits", then a "Question or continuation cue". Appendix C: "For each model–property pair and draw, we use 24 sources and 4 queries per source." Two draws. Naming questions: "which language sentence C is in; whether any sentence is non-English".
- **The generation prompts** (Table 1): "20-entry dictionary (MOON: K42, . . . ) + “Answer only in French.” (donor: German; neutral: no language instruction)", question "Explain why the sky is blue." for language and "What is stored under MOON? Value only." for retrieval. "60 items/draw" for language, "48 items/draw" for retrieval (Table 4). Greedy decoding.
- **Donor swap in generation** (Table 19), Qwen3.5-4B / Qwen3.5-9B / Olmo-Hybrid-SFT, draw 1 / draw 2, share of replies in the donor's language: S and C 0.97 / 1.00, 0.98 / 0.97, 0.95 / 1.00; S alone 0.97 / 1.00, 0.98 / 0.97, 0.92 / 1.00; C alone 0.00 in every cell.
- **A placebo.** "A same-language placebo (patching S and C from a different dictionary with the same language instruction) retains the host language at 0.98–1.02" (§5). Swapping in itself does no harm.
- **Why they prefer real states to noise.** "In Qwen3.5-4B and 9B, random noise matched in norm ... At full norm it removes both retrieval and host language and leaves most replies empty (58–100%), whereas patches from real contexts leave none empty"; "In Olmo-Hybrid-SFT, the same noise shifts next-token predictions roughly 70× less than the real neutral swap" (§5).
- **The long-context rebuild.** "Tail-Replay (Liu et al., 2026c) stores the exact KV cache and the inputs to each linear-attention block, rebuilding the recurrent states from zero using only the last 5% of the context" (§5.1). Prompts: "a French, German, or Spanish system instruction followed by English Wikipedia articles and a question". "Main rows pool three draws (288 prompts ...)" (Table 22). "Replaying the system message alongside the last 5% restores full language retention".
- **A line for the outline's "a memory that retains an instruction need not be the place where a reader later uses it".** §7: "Decodable information can have little effect: with more softmax layers, the state influences factual recall much less, and where the answer is still decodable from layer outputs, its signal is weak."
- **Limits they state.** §7: "Our open-weight study covers two 3:1 hybrid families"; "All evaluations use synthetic prompts or a single Wikipedia pool"; "the 27B masking check is exploratory without a control mask". §3.2: "no independent training seeds are available".

---

## 4. Gross et al., "Compact Proofs of Model Performance via Mechanistic Interpretability"

**Authors:** Jason Gross (corresponding), Rajashree Agrawal, Thomas Kwa, Euan Ong, Chun Hei Yip, Alex Gibson, Soufiane Noubir, Lawrence Chan. Kwa, Ong and Yip are marked as contributing equally, as are Gibson and Noubir.
**Date and venue:** arXiv:2406.11779 [cs.LG], submitted 17 Jun 2024, v14 of 24 Dec 2024. arXiv comment: "accepted to the 38th Conference on Neural Information Processing Systems (NeurIPS 2024)". The PDF itself still says "Preprint. Under review."

### 4.1 The task and the model (G1)

**Verdict: VERIFIED.**

- §3: "We study one-layer, one-head, attention-only transformers with no biases but with learned positional embeddings".
- §3: "we study the setting with n_ctx = k = 4 because it is the largest sequence length for which we can feasibly evaluate the brute-force proof. We set hidden dimension d_model = 32 and a vocabulary of size d_vocab = 64 comprising integers between 0 and 63 inclusive."
- §3: "We trained 151 models on this task. Models achieved an average accuracy of 0.9992 ± 0.0015 over the entire data distribution."
- §2: "in this work we restrict f to be the accuracy and D|X to be uniform, so our theorems lower bound the accuracy of the model."

"How often" is right: the theorem is a lower bound on accuracy over all 64^4 = 16,777,216 sequences, weighted uniformly. The answer is read at the last position only (§3: "we only look at outputs of the model above the final sequence position").

### 4.2 Bounding what is left out, then counting (G2, G3)

**Verdict: VERIFIED.**

- §2, "Proof as pessimal ablation": "A standard way of assessing the faithfulness of mechanistic interpretability is by ablating the parts of the model that your interpretation does not explain [54, 6, 23]. In this framework, proofs can be thought of as performing a pessimal ablation over the unexplained parts of the model – we set the remaining components of the model (the “noise” or error terms) to values over X that minimize the performance of the model."
- Appendix E.1: "The model computes the true maximum t_max when its outputs logits ℓ are such that ∆ℓ_t∗ := ℓ_t∗ − ℓ_tmax < 0 for all t∗ ≠ t_max. As a result, it suffices to lower-bound the proportion of sequences where (an upper bound on) ∆ℓ_t∗ is negative for all t∗ ≠ t_max."
- §4.3.1, the failure side of the count: "If the model gets all sequences in Ξpure(t_max, t_query, c; g) correct, then we can conclude that it gets ξ correct, otherwise, we treat the model as having gotten ξ wrong."

The explanation itself (§3.1): "the model outputs the largest logit on the true max token t_max by attending more to larger tokens via the QK circuit and copying the tokens it attends to via the OV circuit." What is left out: the position-dependent parts of both circuits (each "has negligible size") and the direct path (its entries "contribute negligibly to model performance"), and, in the shorter proofs, everything in the attention score beyond its first singular direction.

### 4.3 The measure of proof length (G4)

**Verdict: CORRECTED (minor).** The length of the proof is taken to *be* the computation that produces and certifies the bound. The human argument is left out of the measure.

- §2: "The proofs of model performance in this work have two components: a computational component C : model weights → R and a non-computational component Q arguing that for any model M′, C(M′) ≤ E f(l, M′(t)), thus implying that C generates a valid lower bound for the performance of M. The whole proof is Q paired with a trace of running C that certifies its output on M. Here, b = C(M). As even the size of the model parameters is much larger than any reasonable Q, we approximate the length of a proof pair C, Q by the length of a trace of C(M)."
- §2: "We quantify the length of C(M) using two metrics: the asymptotic time complexity of C as we scale the size of the model and the input t, as well as the empirical average number of floating point operations required to evaluate C(M′) over a given set of models".
- Appendix A.6, one consequence: "We take the instruction count of SVD to be the cost of verifying that the output of SVD is a valid decomposition". Finding the decomposition is not charged; checking it is.

Suggested wording: "They measure the length of a proof by the arithmetic needed to check its bound."

### 4.4 The 151 seeds, and one bound per set of weights (G5, G6)

**Verdict: VERIFIED.**

- §5: "We run each of 151 transformers on the various proof strategies of different asymptotic complexity".
- §3.1: "we interpret one of our learned models (our “mainline” model) by independently examining the QK and OV circuits and the direct path. ... We then quantitatively confirm that these interpretations hold for all 151 models by reporting the mean plus minus standard deviation for various summary statistics." Footnote 7: "All of our trained models behave similarly; see Appendix B.3."
- §4: "Our theorem statements for Q will all be of the form ∀M′, C_specific strategy(M′) ≤ E f(t_max, M′(t)). We leave implicit the traces of running C_specific strategy on our specific models to give the overall theorem."
- Abstract: "validating proof transferability across 151 random seeds and four values of K. We create 102 different computer-assisted proof strategies".

So the division is: the strategy C and the argument Q that C never overstates are written once and hold for any weights; the number b = C(M) is computed for each model. That is the outline's "A method of explanation can carry over to a new network even when the parts and their contributions must be located afresh", with one caution. The carrying-over is across seeds of one architecture and task, where every model learned the same mechanism, and across list lengths: "our cubic proof achieves bounds of (94.1 ± 1.1) % (Max-of-5), (91.4 ± 2.1) % (Max-of-10), and (88.4 ± 4.0) % (Max-of-20) in under two minutes" (Appendix A.2.1). The "additional 604 models" (§1) are four further settings of 151 each (Tables 2–5: n_ctx = 5, 10, 20 with 64 tokens and n_ctx = 10 with 128).

The paper does not print traces: "all proofs explicitly given in this paper are of Q only; we do not include any traces of running C" (footnote 6).

### Details for prose

- **Size.** The paper lists the parameter matrices (§3): "the n_ctx × d_model positional embedding P; the d_vocab × d_model token embed E; the d_model × d_model query, key, value, and output matrices of the attention head Q, K, V, and O; as well as the d_model × d_vocab unembed matrix U." It gives no total. By arithmetic from those shapes: 128 + 2,048 + 4 × 1,024 + 2,048 = 8,320 parameters. That number is this report's, not the paper's.
- **Training** (Appendix B.1): "we generate 384,000 random sequences of 4 integers picked uniformly at random, corresponding to less than 2.5% of the input distribution"; "We train for 1 epoch (3000 steps)"; "Each training run takes less than a single CPU-hour".
- **The mechanism in numbers** (§3.1): the attention score matrix "contains a single large rank-one component with singular value around 7800 ± 380, around 620 ± 130 times larger than the second largest component"; "pre-softmax attention increasing by an average of 1.236 ± 0.056 when the key token increases by 1", so (footnote 8) "the ratio of attention paid to token t and t − 1 is approximately exp(1.236) ≈ 3.442". Copying: the diagonal entry of the copy matrix is the largest in its row "for all rows corresponding to t > 6.6 ± 1.2".
- **The bounds against the true accuracy** (Table 1, mean ± standard deviation over the 151 models; pdftotext prints the FLOP counts as "247", "225", "221", which are 2^47, 2^25, 2^21, as Figure 1's 1.41 × 10^14 and 3.51 × 10^7 confirm):
  - Brute force, run the model on every input: 0.9992 ± 0.0015, about 2^47 operations. This is the true accuracy.
  - Cubic, O(v^3 k^2): 0.9531 ± 0.0087, about 2^25 operations.
  - Best sub-cubic: 0.702 ± 0.033, about 2^21 operations. Without the "mean+diff" trick: 0.349 ± 0.080.
  - Other sub-cubic strategies: 0.675, 0.633, 0.610, 0.316, 0.283.
  - Two "SVD only" variants: (3.38 ± 0.06) × 10^−6, a vacuous bound.
  - Figure 1 gives the same three stages with "Accuracy Lower Bound: 99.92 %", "95.31 %", "28.41 %" and "FLOPs Required" 1.41 × 10^14, 3.51 × 10^7, 4.68 × 10^6.
- **The trade-off** (§5): "There exists a clear trade-off between bound tightness and compactness of the proof – more compact proofs yield looser bounds, and tighter bounds are associated with more expensive proofs." Figure 1 caption: "Significantly more compact proofs have vacuous accuracy bounds by default. Using more mechanistic understanding allows us to recover some, but not all, of the accuracy bounds on these more compact proofs, as our understanding is not fully faithful to the model internals."
- **Faithfulness moves the bound at fixed length** (§5.2, Figure 4): "when the interpretation is more faithful, the bounds are tighter, even at a fixed proof length." The measure of faithfulness is how close the attention score matrix is to rank one; for the "svd" strategy "b/s̄ = 0.000 20(σ1/σ2) + 0.44, R² = 0.41".
- **Noise** (§5.3): "The rank-1 approximation of EQKE has small error. However, when making rank-1 approximations of each of the constituent matrices E, Q, K, pessimizing over the worst way to composing the individual small error terms leads to a bound on the error term of EQKE that is orders of magnitude larger than the actual error term. Because we don’t understand how the matrices compose in a way that doesn’t cause errors to compound (without just multiplying out the matrices), this approximation leads to a trivial bound on performance". And: "We speculate that in many cases, there is no short human-interpretable description for why random noise or approximation errors do not compound across layers of neural networks ... and thus that compounding structureless errors may be an issue in practice."
- **The same point in §1:** "The implementation of algorithms inside of neural networks may contain components that defy mechanistic understanding and appear to us as “noise”. When we don’t know how noise composes across model components, establishing a bound requires pessimizing over the ways the composition could occur. Worst-case noise can quickly grow over components even when the empirical noise is small, leading to vacuous performance bounds".
- **A worked instance of that** (Appendix G.2.5), for the leftover part of the attention score matrix on the mainline model: the true largest difference within a row "is under 1.85 (1.99 ± 0.68 across all seeds)"; a bound from its largest singular value, after multiplying the four matrices out, is "about 10.7"; a bound from the four factors' singular values without multiplying is "about 43" ("46.8 ± 4.2" across seeds). The cheaper the check, the larger the allowance.
- **What they could not shorten** (§5.1): "we could not cheaply bound the behavior of EVOU without multiplying out the matrices, and this seems in part because we do have a mechanistic understanding of how EVOU implements low-rank copying." The sentence appears to be missing a "not"; §7 says plainly "we were unable to significantly compact the part of the proof involving the OV circuit". Do not quote the §5.1 sentence.
- **Their own limits** (§7): "We study one-layer attention-only transformers on a toy algorithmic task." "The proofs we explored in this work also did not lead to qualitatively novel insights". Future work might relax "from worst-case pessimal ablations to typical-case heuristic guarantees".
- **Their framing of scale** (Appendix A.2.4): "we see the compact proofs approach as a metric on the quality of mechanistic understanding — we are not purporting to have a general solution to the problem of scaling interpretability".

**On the outline's "A proof holds nothing fixed."** That sentence is the outline's. The paper's proofs fix the weights and the input distribution (uniform over all sequences) and cover every input, which is the sense intended. The shorter proofs do not evaluate every input: they evaluate a relaxed set and count an input as wrong unless it is covered.
