# Cite-check 2: sections 3 and 4 of the interpretability essay outline (31 Dec 2026)

Checked against `notes/research/interpretability-essay-outline.md`, sections "3. Choosing the units" and "4. Drawing a graph of one answer".

All seven sources were downloaded on 31 Dec 2026 and read as text (arXiv PDFs via pdftotext; the three Transformer Circuits pages as HTML converted to plain text). Quotations are verbatim. Numbers that exist only inside figures are marked **[figure]**: for the two Anthropic pages they are text labels inside the figure SVGs or were read off the rendered image, for Arora et al. they were read off the rendered PDF page. Nothing here rests on memory of the papers.

Versions read: arXiv 2409.14507v6 (17 Nov 2025); 2601.22594v2 (11 Jun 2026); 2406.11944v2 (6 Nov 2024); 2610.24521v1 (17 Oct 2026).

## Summary of verdicts

| # | Claim in the outline | Verdict | One-line note |
|---|---|---|---|
| 1a | Chanin et al. §5.2, Figs. 6–7: Gemma Scope dictionary at layer 3, feature 6510 "starts with S" misses *short*, feature 1085 fires on forms of *short*, probe and model both get the letter | **VERIFIED** | Model is Gemma-2-2B; the SAE is the 16k-width, L0 = 59 residual-stream SAE at layer 3. The paper says "latent", not "feature", for dictionary units. |
| 1b | The outline's algebra $aA+bB = a(A-B)+(a+b)B$ as "a simplified incentive for absorption" | **VERIFIED** (the paper has an equivalent argument) | Fig. 1, the §3 toy model and the proof in App. A.2 are the same construction with a dial δ from 0 to 1. The paper counts the saving in L1 (summed activations), not in number of active units. |
| 2a | Arora et al.: four subject–verb agreement tasks; MLP hidden activations before the down projection; changed attribution rule; small neuron circuits competitive with SAE circuits | **VERIFIED**, with a model to add | Llama 3.1 8B **base** (not Instruct) with Llama Scope 8x SAEs; the rule is RelP in place of Integrated Gradients. The paper gives no table for this comparison, only curves and three round numbers ("100×", "∼ 200 neurons", "≈ 10²"). |
| 2a′ | "A circuit can be sparse even if its individual neurons do many jobs" | **NOT FOUND** in Arora et al. | It is the outline's own inference. Shabalin and Piotrowski §2.5 supports it and could carry the citation. |
| 2b | Arora et al. Fig. 6: Llama 3.1 8B Instruct, 23 legible neurons from 257 candidates, steering the state group alone failed to change the top prediction | **VERIFIED** | The state group was zeroed (×0), the other groups were steered at ×−4, ×0 or ×4. In Haiku too, inhibiting "state" leaves Austin on top at 91% (see 5), so this failure is shared and not a difference between the models. |
| 3 | Dunefsky, Chlenski and Nanda §3: contribution $z_i(x)\,e_j^\top d_i$, an input-dependent factor times an input-invariant one | **VERIFIED** | §3.2.1, Eq. 7; derivation in App. D.2. The paper says contribution to the "activation" of the later feature, with the bias dropped and the feature assumed active; "preactivation" is the outline's (correct) reading. Same token position only. |
| 4 | Ameisen et al.: local replacement model freezes attention patterns and normalization denominators, adds error nodes, is exact at the observed prompt; cross-layer transcoders; limitation "missing attention circuits" | **VERIFIED** | Limitation passage quoted below. "Before pruning" is the outline's gloss; the paper's own figure is that default pruning cuts nodes tenfold and loses 20% of the behaviour explained. |
| 5 | Lindsey et al.: Dallas → Texas → Austin on Claude 3.5 Haiku; feature groups; shortcut; inhibition effects; California swap gives Sacramento | **VERIFIED**, two wordings **CORRECTED** | "Inhibiting Dallas weakens Texas": the figure shows Texas at 0%. "Inhibiting capital largely spares Texas": the paper's words are "largely unchanged", the figure shows 67%. |
| 5′ | "the interventions run on the model itself" | **VERIFIED**, with a caveat | They run "in the original model", but through cross-layer transcoder features, with constrained patching, and with attention patterns frozen. The account lets go of the transcoder's forward pass, not of the feature vocabulary or of the frozen attention. |
| 6a | Shabalin and Piotrowski §3.5: Gemma 3 4B, layer 22, seed comparison; most matched features in most configurations resemble individual neurons at both ends | **VERIFIED** for the authors' TopK transcoders | Table 1: 78%, 74%, 67%, 62%, 48% of cross-seed features are neuron features at widths 32k to 1M. For JumpReLU transcoders the paper reports the opposite (13k neuron features against 67k stable ones). |
| 6b | Same paper §2.3: on 1,500 bigrams the top activating text of the selected dictionary feature contains the target in 75.6% of cases, against almost none for neurons | **CORRECTED** (setting) | The number is right (75.6% against 0.0%). It comes from a different transcoder (Gemmascope, a public JumpReLU release) and from layers 0–5, not from the layer 22 transcoders of the seed comparison. |
| 7 | "Tracing Attention Computation Through Feature Interactions": an attention score written as a sum over pairs of a query feature and a key feature | **VERIFIED** (now read in full) | Kamath, Ameisen et al., 31 July 2025. The sum also has bias and error terms; the features are residual-stream SAE or crosscoder features, not the transcoder's; it explains the score before the softmax, not the pattern. Numbers are sparse and sit in figures. |

---

## 1. Chanin et al., "A is for Absorption"

**Source.** David Chanin, James Wilken-Smith, Tomáš Dulka, Hardik Bhatnagar, Satvik Golechha, Joseph Bloom, "A is for Absorption: Studying Feature Splitting and Absorption in Sparse Autoencoders". arXiv:2409.14507 (v6, 17 Nov 2025). Footer: "39th Conference on Neural Information Processing Systems (NeurIPS 2025)." The first four authors are marked as equal contributors. Affiliations: LASR Labs, University College London, Tübingen AI Center, MATS, Decode Research.

### 1a. The example

**Verdict: VERIFIED.** §5.2 is titled "Why do SAE latents underperform?" in v6, and Figs. 6–7 are the figures the outline names.

- §5.2, first paragraph: "The Gemma Scope layer 3, 16k width, 59 L0 SAE has a latent, 6510, which appears to act as a classifier for “starts with S”, achieving an F1 of 0.81. However, this latent fails to activate on some tokens the probe can classify, and which the model can spell, such as the token _short."
- §5.2, second paragraph: "The main “starts with S” latent, 6510, activates on all these tokens except _short. This SAE also has a token-aligned latent, 1085, which activates on variants of the word “short” (“ short”, “SHORT”, etc...)."
- Model and dictionaries, §4: "We use the base Gemma-2-2B model for most of our studies, along with the full set of Gemma Scope residual stream SAEs of width 16k and 65k released by Deepmind [19]."
- Fig. 6a caption: "Layer 3, L0=59 SAE latent activations for tokens that start with “S”. The core “starts with S” latent, 6510, fails to activate on the token _short. The “short”-token aligned latent 1085 activates instead." The tokens on the axis **[figure]** are snake, soggy, steam, short, soccer, sax.

Wording to watch: the paper reserves "feature" for the true underlying property and says "latent" for a unit of the dictionary. The outline's "feature 6510" is the paper's "latent 6510". "Dictionary" is the outline's word; the paper says SAE.

### 1b. Why absorption happens, and the outline's algebra

**Verdict: VERIFIED. The paper has an equivalent argument, in three places.**

The sparsity incentive, in the authors' words:

- Abstract: "we show that seemingly monosemantic features fail to fire where they should, and instead get “absorbed” into their children features. We coin this phenomenon feature absorption, and show that it is caused by optimizing for sparsity in SAEs whenever the underlying features form a hierarchy."
- §3: "Absorption is caused by the SAE sparsity penalty in the presence of hierarchical features. When two features form a hierarchy, for instance “starts with S” and “short”, the SAE can merge the “starts with S” feature direction into a latent tracking “short” and then not fire the main “starts with S” latent. This means firing one latent instead of two, increasing sparsity while retaining perfect reconstruction."
- §5.2, end: "Feature absorption is likely a logical consequence of SAE sparsity loss. If a dense and sparse feature co-occur, absorbing the dense feature into a latent tracking the sparse feature will increase sparsity."
- §2 defines the hierarchy as the outline does ("B implies A"): "We say features f1 and f2 form a hierarchy with f1 as the parent and f2 as the child if f2 =⇒ f1 , meaning every time f2 fires f1 must also fire."

The same algebra as the outline's:

- Fig. 1 is the outline's identity as a table. "Ideal interpretable solution": Latent 1 encoder "starts with S", decoder "starts with S"; Latent 2 encoder "short", decoder "short". "Uninterpretable absorption solution": Latent 1 encoder "¬“short” ∧ “starts S”", decoder "starts with S"; Latent 2 encoder "short", decoder "“short” + “starts S”". Under it: "The ideal interpretable solution requires firing 2 latents to represent “short”." and "Absorption only requires firing 1 latent to represent “short”, and is unfortunately what the SAE learns." The outline's $(A-B)$ is the encoder "¬short ∧ starts S", and its $(a+b)B$ is the decoder "short + starts S".
- Appendix A.2, "Proof: absorption decreases SAE loss for hierarchical features", makes it a one-parameter family. H5: "We,1 = f1 − δf2", "We,2 = f2", "Wd,1 = f1", "Wd,2 = f2 + δf1", with "δ = 0 represents no absorption, while δ = 1 represents full absorption." Proposition 1: reconstruction is perfect for every δ. Proposition 2: the expected sparsity loss from the two latents is "p11 (2 − δ) + p10", with derivative "−p11", where p11 is the probability that parent and child occur together. Corollary: "If p11 > 0 ... then increasing δ strictly decreases" the sparsity loss. The outline's identity is the case δ = 1 with unit coefficients.
- A trained toy SAE finds this solution (§3, Fig. 2b, Fig. 3): four orthogonal true features in 50 dimensions, feature 0 firing with probability 0.25 and the others 0.05, feature 1 made to fire only when feature 0 does. "Latent 0 fires if feature 0 is active but not feature 1 ... latent 1, which tracks feature 1, has absorbed the feature 0 direction."

Where the outline and the paper differ:

- The paper counts the saving in L1, the sum of activation magnitudes (H4: "Lsp = Eh∼D Σi |zi |"). With unit magnitudes that is 2 against 1 on every co-occurrence, which agrees with the outline's "one fewer active unit on every B", but the paper's quantity is p11 per unit of δ, not a count of units.
- The outline's caveat ("A normalized decoder and a particular encoder can change the costs") is not discussed in the paper, and it applies to the paper's own proof: the absorbing decoder "f2 + δf1" has norm √(1+δ²), the proof has no decoder-norm constraint and no biases (H3: "No bias terms are used"), and item 4 of its conclusion adds "assuming the SAE learns or is constrained to these forms of We and Wd". So the paper's argument is as simplified as the outline's. Keep the caveat as the author's.
- The paper's proof assumes orthogonal unit-norm true features (H1).

### Details for prose

- **Task.** First letter of a single token, elicited in context. §4: "Our experiments on LLM SAEs focus on predicting the first-letter of a single token containing characters from the English alphabet (a-z, A-Z) and an optional leading space." The prompt template is "{token} has the first letter: {capitalized_first_letter}", for example "tartan has the first letter: T / mirth has the first letter: M / dog has the first letter:". Activations are read at the token being spelled: "we extract residual stream activations at the _dog token index."
- **The probe.** A logistic-regression linear probe on the same activations, 80/20 train/test split (§4). It is the baseline the latent is compared with: "no SAE matches LR probe performance" (§5.1).
- **How 6510 was picked.** §5.1: "the SAE latent whose encoder direction has highest cosine similarity with the probe". It is the probe-aligned latent, not one chosen by its top examples.
- **How good 6510 looks.** F1 of 0.81 as a "starts with S" classifier (§5.2).
- **How the S information gets through on *short*.** §5.2: "Latent 1085 has a cosine similarity with the “starts with S” probe of 0.12 ... despite latent 1085 having only about 1/5 the cosine similarity with the probe as the main latent 6510, we see it activates with about 5 times the magnitude of latent 6510 on the _short token, thus contributing a similar amount of the “starts with S” probe direction to the residual stream." Fig. 6b gives the two cosines **[figure]**: "id 6510, cos 0.52" and "id 1085, cos 0.12".
- **The causal check.** The metric is the correct letter's logit minus the mean logit of the other letters (§4). §5.2: "latent 1085 has a dramatically larger ablation effect compared with all other SAE latents. This suggests latent 1085 is causally responsible for the model knowing that _short starts with S." Then the probe direction is projected out of latent 1085: "After removing the probe component from latent 1085, it no longer has a significant ablation effect."
- **The moral in their words.** §5.2: "it may be tempting to conclude this latent tracks the interpretable feature of beginning with the letter “S”. However, this latent quietly fails to activate on the _short token, leading us to a false sense of understanding."
- **How general.** Contribution (4): "we validate that feature absorption occurs in every LLM SAE we tested, including hundreds of open-source SAEs." §5.3: "We see absorption rate increases with higher sparsity and higher SAE width." Also their own SAEs on Qwen2 0.5B and Llama 3.2 1B. Their metric is, by their account, "likely an under-estimate", and it cannot be applied past layer 17 of Gemma 2 2B.

---

## 2. Arora et al., "Language Model Circuits Are Sparse in the Neuron Basis"

**Source.** Aryaman Arora, Zhengxuan Wu, Jacob Steinhardt, Sarah Schwettmann, "Language Model Circuits Are Sparse in the Neuron Basis". arXiv:2601.22594 (v2, 11 Jun 2026). Footer: "Proceedings of the 43 rd International Conference on Machine Learning, Seoul, South Korea. PMLR 306, 2026." Arora and Wu are marked as equal contributors. Affiliations: Transluce, Stanford University. Code: github.com/TransluceAI/circuits.

### 2a. The subject–verb agreement comparison

**Verdict: VERIFIED.** Add the model. Do not promise exact numbers: the paper has none for this comparison beyond three round figures.

- **The tasks.** §4: "We evaluate the trade-off between sparsity and faithfulness/completeness on the subject-verb agreement (SVA) benchmark in Marks et al. (2025). This standard benchmark provides four simple templatic datasets (simple, rc, within rc, nounpp)". Table 1 gives one example each: "The parents" → "are" (counterfactual "The parent" → "is"); "The athlete that the managers" → "like"; "The athlete that the managers like" → "does"; "The secretaries near the cars" → "have".
- **The model.** §4: "We use the Llama 3.1 8B base model." Footnote 2: "In §E, we report addition results for Gemma 2 2B and Gemma 2 9B with the Gemma Scope SAEs". The outline names a model only for Fig. 6 (Llama 3.1 8B Instruct); the agreement experiments use the base model, a different checkpoint.
- **The SAE baseline.** §4: "For the SAE basis, we use the 8x width SAEs from Llama Scope (He et al., 2024)." SAEs on MLP outputs, attention outputs and the residual stream. "For SAEs, we allow the error term to be included as a node as well".
- **Change 1, which activations.** §1: "Prior work uses the post-down projection MLP outputs as a baseline comparison to learned features; we instead use the pre-down projection MLP activations, which are a privileged basis and yield significantly sparser circuits." §3.1 defines them: "MLP activations: h(i) ... are the pre-down projection hidden activations within the MLP."
- **Change 2, the attribution rule.** §1: "Most circuit tracing work uses Integrated Gradients (Sundararajan et al., 2017), which has been found to be noisy on deep models and expensive to compute accurately (Makino et al., 2024). When we switch to a stronger and more efficient attribution method (RelP; Jafari et al., 2025) we close the remaining gap." RelP is "relevance patching" (reference list: Jafari, Eberle, Khakzar, Nanda, "Relp: Faithful and efficient circuit discovery in language models via relevance patching", arXiv:2508.21258). Footnote 4: "We concurrently developed the RelP attribution method along with Jafari et al. (2025) did".
- **What RelP is.** §5.2: "To score the causal importance of a component with RelP, we apply gradient-based attribution to a replacement model, wherein all nonlinearities are replaced with linear approximations such that the model remains locally faithful to the original on a specific input ... While this modifies the backward pass computation, it retains the same forward pass as the original model. Importantly, our final evaluations are performed on the original model." Table 2 lists the linearisations: RMSNorm with its denominator frozen, SiLU as "xi · Freeze(σ(xi ))", attention as "Σk Freeze(Aqk )vk". Plus "the half rule from layerwise relevance propagation (LRP), which divides the gradient by two through multiplicative interactions". The score is activation (or its difference from the counterfactual) times that gradient (Eqs. 10–13). One backward pass, against 10 for their Integrated Gradients.
- **The results, all the numbers the text gives.**
  - §5.1: "We find that MLP activations yield significantly smaller circuits than MLP outputs (by a factor of 100×). Using MLP activations instead of MLP outputs also significantly closes the gap with SAEs."
  - §5.2: "When using IG to compute attribution scores, we still find neurons to be somewhat less sparse than SAE features." Then: "RelP outperforms IG in almost all settings. For MLP activations, performance reaches near-perfect faithfulness and completeness with only ∼ 200 neurons. ... Finally, RelP slightly improves performance for SAEs trained on MLP outputs, but not for residual stream SAEs." And: "RelP therefore closes the gap between MLP neuron sparsity and SAE sparsity."
  - Abstract: "On a standard subject-verb agreement benchmark (Marks et al., 2025), a circuit of ≈ 10² MLP neurons is enough to control model behaviour."
  - Conclusion: "neuron-level circuit tracing on the MLP activations can achieve the same performance as SAE circuits with equivalent sparsity."
  - Fig. 2 **[figure, read off the plot, approximate]**: with RelP, the neuron curve for MLP activations rises from 0 to 1 in faithfulness between about 10 and 100 nodes, the same decade as the curve for SAEs on MLP outputs. The neuron curve then overshoots to about 1.5 between 10³ and 10⁴ nodes before returning to 1. The paper does not comment on the overshoot.

Flags:

- "Exact comparison numbers" do not exist for this result. A writer can say "about a hundred to two hundred neurons" and "a hundredfold fewer than with MLP outputs", each with the quote above. No circuit size for the SAE is stated in the text.
- "Circuit" here means a set of nodes found by thresholding attribution scores; the same unit at different token positions counts as different nodes (§3.1: "We treat the same unit at different token positions j as distinct nodes"). The size is not a count of distinct neurons.
- RelP freezes attention patterns and normalisation denominators, the same things the local replacement model of Ameisen et al. holds fixed. Only the evaluation (mean ablation on the real model) is free of them. This bears on the outline's section 4, where "held fixed" lists those items for the feature graphs: the neuron circuits are found under the same freezing.
- The claim in Gemma 2 (App. E) is weaker than for Llama: "MLP activations substantially close the gap with SAE-based representations" and "remain competitive".

### 2a′. "A circuit can be sparse even if its individual neurons do many jobs"

**Verdict: NOT FOUND in this paper.** Arora et al. do not say their neurons are polysemantic. They say the opposite direction is open: "Until we better understand what properties the true feature basis has, it seems prudent to exhaust the neuron basis first" (§7), and they lean on automatic neuron descriptions. The sentence is the outline's inference and should read as the author's. If a citation is wanted, Shabalin and Piotrowski §2.5 says it: "at broad activation ranges, individual neurons are polysemantic. However, top activations of neurons can be as monosemantic as transcoder feature activations."

### 2b. Fig. 6, the 'Texas' circuit

**Verdict: VERIFIED.**

- §6: "We now use neuron-level circuit tracing to investigate how Llama 3.1 8B Instruct performs a simple multi-hop reasoning task for retrieving state capitals, following Lindsey et al. (2025)."
- §6.1: "We performed automatic circuit tracing on the input to recover a subset of 257 total neurons with high attribution scores, then manually identified a subset of 23 neurons with particularly meaningful descriptions; the circuit is schematically depicted in Figure 6. These neurons, listed in Figure 6b, cluster into six groups that match the categories from Lindsey et al. (2025). This is striking, since we are investigating a different model (Llama 3.1 8B Instruct) and a different set of representations (the neuron basis)."
- §6.1: "All clusters except for “state” change the model’s top prediction when steered. The changes to model output correspond to the hypothesised role of each cluster; for example, suppressing the “Texas” cluster causes the model to still output state capitals but for other states."
- Fig. 6 caption: "(a) Schematic of 23 key neurons in the ‘Texas’ circuit, their interactions, and the effects of steering groups of them." "(b) Key neurons in the ‘Texas’ circuit, clustered into 6 groups."

Fig. 6a numbers **[figure]**, top three next tokens after steering one cluster:

| Cluster (neurons) | Multiplier | Top outputs |
|---|---|---|
| none (original) | | Austin 96.88%, Texas 1.38%, The 0.74% |
| capital (6) | ×−4 | Texas 84.77%, Austin 11.47%, Oklahoma 1.21% |
| state (6) | ×0 | Austin 96.48%, Texas 1.37%, The 0.84% |
| Dallas (2) | ×−4 | Ohio 2.93%, Arizona 2.75%, Delhi 2.43% |
| Texas (2) | ×−4 | Columbus 34.38%, Hartford 20.80%, Harris 11.13% |
| say a capital (4) | ×0 | Texas 70.70%, Austin 22.95%, The 2.14% |
| say Austin (3) | ×4 | Oklahoma 42.77%, Texas 29.30%, Austin 15.72% |

Flags:

- The multipliers differ by cluster. §6.1: "We show the top next-token predictions after steering each cluster for the Texas example (selecting a single α ∈ [−4, 4]) in the figure." The state cluster was zeroed, not driven negative. The paper does not report whether a stronger multiplier on "state" would have moved the answer. "Failed to change the top prediction" is exact for the intervention shown.
- The figure prints "say Austin: ×4", a positive multiplier that lowers Austin. The cluster's neurons are listed with "+" signs (L30/N8371+, L31/N4876+, L31/N6705+). The paper does not explain it. Do not describe this panel in prose without checking further.
- The same thing happens in Haiku. In Lindsey et al.'s inhibition figure, inhibiting the "state" supernode at −2× leaves the top output at "Austin 91%" (see 5). So the state group's weakness is common to both analyses. The outline's sentence can be read as marking a failure of the neuron analysis; it is not one.
- The prompts differ. Haiku gets a completion prompt, "Fact: the capital of the state containing Dallas is". Llama gets a chat question with a prefilled answer (App. G.2): user "What is the capital of the state containing Dallas?", assistant prefilled "Answer:". The paper: "uses the same question style as Lindsey et al., but is reformatted for the chat-tuned model we study."
- The neuron labels are machine-written (§6, "Neuron descriptions": "automatic neuron descriptions from Choi et al. (2024)"), and the 23 were chosen by hand for "particularly meaningful descriptions". 12 always-on neurons were removed by hand first (App. G.1). The outline's "legible" is a fair word for this.
- "No head-to-head comparison on the same checkpoint" is correct, and the paper says so about the field: "Ameisen et al. (2025) do not report the minimal ablation of their gradient-based tracing algorithm where CLTs are replaced with neurons" (§7).

### Details for prose

- **Circuit quality measures** (§3.2). Faithfulness: with everything outside the circuit mean-ablated, how much of the full model's logit difference between the right and the wrong verb form remains (1 is perfect). Completeness: the same with the circuit itself ablated (0 is perfect). "A perfect circuit thus has faithfulness 1 and completeness 0."
- **Sample sizes.** "For each task, we take a training set of 300 pairs of original and counterfactual inputs and evaluate on 40 held-out pairs, following Marks et al. (2025)."
- **Why the hidden activations.** §5.1: "we hypothesize that MLP activations work better because the activation coordinates are a privileged basis (due to the element-wise nonlinearity), whereas the MLP outputs are not."
- **Tracing the capital question.** Metric: "the total value of the top-k next-token logits ... where k = 5"; nodes kept if RelP attribution is at least τ = 0.005 of that total. Dataset: "a simple dataset of 50 multi-hop reasoning questions involving state capitals".
- **Single neuron.** §6.2: L23/N8079, described as "the phrase “is” when referring to state capitals"; "This single neuron can be steered to flip the top output from the capital to the state in a majority of examples."
- **Their own limitation.** §7: "there are still too many neurons in a reasonably comprehensive circuit for a human being to easily interpret."

---

## 3. Dunefsky, Chlenski and Nanda, "Transcoders Find Interpretable LLM Feature Circuits"

**Source.** Jacob Dunefsky (Yale University), Philippe Chlenski (Columbia University), Neel Nanda, "Transcoders Find Interpretable LLM Feature Circuits". arXiv:2406.11944 (v2, 6 Nov 2024). Footer: "38th Conference on Neural Information Processing Systems (NeurIPS 2024)." Dunefsky and Chlenski are marked as equal contributors.

**Verdict: VERIFIED.** The formula is in §3.2.1, Eq. 7. Cite "§3.2.1" if a finer reference is wanted.

- What a transcoder is, §3.1: "Transcoders aim to learn a “sparsified” approximation of an MLP sublayer: they approximate the output of an MLP sublayer as a sparse linear combination of feature vectors." Eqs. 3–4: zTC(x) = ReLU(Wenc x + benc), TC(x) = Wdec zTC(x) + bdec, "where x is the input to the MLP sublayer". Loss, Eq. 5: ∥MLP(x) − TC(x)∥² + λ1∥zTC(x)∥1, labelled "faithfulness loss" and "sparsity penalty". This supports the outline's "Change the training target".
- The formula, §3.2.1: "This attribution is given by the product of two terms: the earlier feature’s activation (which depends on the input to the model), and the dot product of the earlier feature’s decoder vector with the later feature’s encoder vector (which is independent of the model input)." Eq. 7 is the activation of feature i in the layer l transcoder at token t, labelled "input-dependent", times (f_dec^(l,i) · f_enc^(l′,i′)), labelled "input-invariant", "for layer l < l′".
- The separation, §3.2.1: "Note that fdec · fenc is input-invariant: once the transcoders have been trained, this term does not depend on the input to the model. This term, analyzed in isolation, can thus be viewed as providing information about the general behavior of the model. ... As such, this expression cleanly factorizes into a term reflecting the general input-invariant connection between the pair of features and an interpretable term reflecting the importance of the earlier feature on the current input."
- Why an SAE does not give this, §3.2: with SAEs the input-times-gradient attribution through the MLP is z(∂z′/∂y)(∂y/∂z), and "not only is z input-dependent, but so is ∂z′/∂z as well, because ∂y/∂z is. This means that we cannot use SAEs to understand the general behavior of MLPs on various inputs."

Subtleties against the outline's wording:

- **"Preactivation".** The paper says "the contribution of feature i in transcoder l to the activation of feature i′ in transcoder l′ on token t". The derivation (App. D.2) shows it is the pre-ReLU quantity: "if we ignore the constant bias term ... then, assuming that this feature is active (which allows us to ignore the ReLU), the activation of feature i′ depends solely on" the dot product of its encoder vector with the MLP input. The outline's "preactivation" is the accurate word; the paper does not use it here.
- **"For a direct residual connection".** Correct, and narrower than it may sound: same token position, earlier layer to later layer, no attention head in between. §3.2.2: "So far, we have addressed how to find the attribution of a lower-layer transcoder feature directly on a higher-layer transcoder feature at the same token. But transcoder features can also be mediated by attention heads." Eq. 8 handles one head, with the attention score as an extra input-dependent factor.
- **The approximation hidden in the formula.** App. D.2 replaces the MLP by the transcoder: "if the layer l transcoder is a sufficiently good approximation to the layer l MLP, we can replace the latter with the former". And LayerNorm is treated as a constant: "LayerNorm nonlinearities can be approximated as a linear transformation that scales its input by a constant ... We follow this approach in our circuit analysis by multiplying each f feature vector by the appropriate LayerNorm “scaling constant”" (App. D.3). So "input-invariant" holds up to the normalisation scale, which does depend on the input. This is the same quantity the outline's section 4 lists under "Held fixed".
- **Notation.** The outline's $z_i(x)\,e_j^\top d_i$ matches Eq. 7 with $d_i$ the earlier feature's decoder vector and $e_j$ the later feature's encoder vector. The paper writes f_dec and f_enc.
- **Cross-layer transcoders are not in this paper.** The outline's next sentence ("A cross-layer transcoder can write to several layers") belongs to Ameisen et al. (see 4). The outline's paragraph order could suggest otherwise.

### Details for prose

- **Models.** Abstract: "We then successfully train transcoders on language models with 120M, 410M, and 1.4B parameters, and find them to perform at least on par with SAEs in terms of sparsity, faithfulness, and human-interpretability." These are GPT2-small and two Pythia models (footnote 2 mentions "the “Pythia” family").
- **Each feature has two vectors**, §3.1: "the encoder vector is used to determine how much the feature should activate; the decoder vector is then scaled by this amount, and the resulting weighted sum of decoder vectors is the output of the transcoder."
- **An example of the input-invariant reading**, §3.2.4, de-embeddings: "for a certain GPT2-small MLP0 transcoder feature that we investigated, the tokens with the highest scores were oglu, owsky, zyk, chenko, and kowski. Notice the interpretable pattern: all of these tokens come from European surnames, primarily Polish ones".
- **Case study.** The GPT2-small "greater-than" circuit (§5.2).

---

## 4. Ameisen et al. 2025, "Circuit Tracing: Revealing Computational Graphs in Language Models"

**Source.** Emmanuel Ameisen*, Jack Lindsey*, Adam Pearce*, Wes Gurnee*, Nicholas L. Turner*, Brian Chen*, Craig Citro*, David Abrahams, Shan Carter, Basil Hosmer, Jonathan Marcus, Michael Sklar, Adly Templeton, Trenton Bricken, Callum McDougall, Hoagy Cunningham, Thomas Henighan, Adam Jermyn, Andy Jones, Andrew Persic, Zhenyi Qi, T. Ben Thompson, Sam Zimmerman, Kelley Rivoire, Thomas Conerly, Chris Olah, Joshua Batson*. "Circuit Tracing: Revealing Computational Graphs in Language Models". Transformer Circuits Thread, Anthropic. Published March 27, 2025. (* core contributor.) https://transformer-circuits.pub/2025/attribution-graphs/methods.html

**Verdict: VERIFIED on every point.**

- **Cross-layer transcoder.** § Architecture: "A cross-layer transcoder (CLT) consists of neurons (“features”) divided into L layers ... The features receive input from the model’s residual stream at their associated layer, but are “cross-layer” in the sense that they can provide output to all subsequent layers." And: "An ℓth layer feature contributes to the reconstruction of the MLP outputs in layers ℓ, ℓ+1, …, L, using a separate set of linear decoder weights for each output layer." The outline's "can write to several layers" is right; precisely, to its own layer and every later one.
- **The local replacement model.** § The Local Replacement Model: "when studying a fixed prompt p, we construct a local replacement model, which / Substitutes the CLT for the MLP layers (as in the replacement model); / Uses the attention patterns and normalization denominators from the underlying model's forward pass on p ... / Adds an error adjustment to the CLT output at each (token position, layer) pair equal to the difference between the true MLP output on p and the CLT output on p".
- **Exactness at the observed prompt, and what it does not buy.** Same section: "After this error adjustment and freezing of attention and normalization nonlinearities, we've effectively re-written the underlying model's computation on the prompt p in terms of different basic units; all of the error-corrected replacement model's activations and logit outputs exactly match those of the underlying model. However, this does not guarantee that the local replacement model and underlying model use the same mechanisms. We can measure differences in mechanism by measuring how differently these models respond to perturbations". Footnote: "This is similar in spirit to a Taylor approximation of a function f at a point a; both agree locally in a neighborhood of a but diverge in behavior as you move away." This is the outline's "It leaves the response to a change open", in the authors' words.
- **Error nodes.** § Constructing an Attribution Graph for a Prompt: "Additional input nodes (“error nodes”) correspond to the portion of each MLP output in the underlying model left unexplained by the CLT." And: "Note that error nodes have no input edges." § Limitations: error nodes "provide input to other nodes but receive no input themselves (they “pop out of nowhere”) and which are not interpretable."
- **The edge weight has the two factors of Dunefsky et al.** "the edge weight between them is defined to be A_{s→t} := a_s w_{s→t}, where w_{s→t} is the (virtual) weight in the local replacement model viewed as a fully connected neural network and a_s is the activation of the source feature." And: "The core logic by which we construct the graph is essentially the same as that of Dunefsky et al., extended to handle cross-layer transcoders." Linearity: "Because attention patterns and normalization denominators are frozen, the impact of a source feature's activation on a target feature's pre-activation via each path is linear in the activation of the source feature."
- **What the frozen graph leaves out**, stated where the graph is defined: "Note that these graphs do not contain information about the influence of nodes on other nodes via their influence on attention patterns, but do contain information about node-to-node influence through the outputs of frozen attention. In other words, we account for the information which flows from one token position to another, but not why the model moved that information." Footnote: "That is, our model ignores the "QK-circuits" but captures the "OV-circuits"."

**The limitation passage** (§ Limitations, "Missing Attention Circuits"):

> "One significant limitation of our approach is that we compute our attribution graphs with respect to fixed attention patterns. This makes attribution a well-defined and principled operation, but also means that our graphs do not attempt to explain how the model’s attention patterns were formed, or how these patterns mediate feature-feature interactions through attention head output-value matrices. In this paper, we have focused on case studies where this is not too much of an issue – cases where attention patterns are not responsible for the “interesting part” or “crux” of the model’s computation. However, we have also found many cases where this limitation renders our attribution graphs essentially useless."

The one-line version in the limitations list: "Missing Attention Circuits – We don't explain how attention patterns are computed by QK-circuits, and can sometimes "miss the interesting part" of the computation as a result."

Their own example is the same kind of task as the outline's copy model (§ Example: Induction): "Let's consider for a moment a much simpler model – a humble 2-layer attention-only model ... If we were to apply our present method, the answer isn’t very informative. It would simply tell us that the model predicted "Sally", because there was a token "Sally" earlier in the context. This misses the entire interesting story! The induction head attends to "Sally" because it was preceded by "Aunt", which matches the present token. Previous methods ... were able to elucidate this, and so this case might even be seen as a kind of regression." The outline's frozen-sum table measures this on a two-layer attention-only model; the authors describe the same failure qualitatively on the same kind of model. Worth a sentence, since it shows the outline's experiment is the authors' own thought experiment carried out.

They also name the remedy that the 2025 QK paper later builds (§ Future Directions on Attention): "Ultimately, the QK-circuit is a quadratic form over the residual stream. This means that attributions can naturally be made to pairs of key-side and query-side features."

Flags:

- **"Before pruning"** is the outline's qualification, and it is correct but unquoted. The paper on pruning: "With our default parameters, we typically reduce the number of nodes by a factor of 10, while only reducing the behavior explained by 20%." A pruned graph "often contains hundreds of nodes and tens of thousands of edges".
- **The replacement model without the error terms is far from exact.** § From Cross-Layer Transcoder to Replacement Model: "Our largest 18L CLT matches the underlying model’s next-token completion on 50% of a diverse set of pretraining-style prompts". That is the gap the error nodes close.
- **Interventions also freeze attention.** § Validating Attribution Graph Hypotheses with Interventions: "Similarly, in our perturbation experiments, we keep attention patterns fixed at the values observed during an unperturbed forward pass. This methodological choice means our results don't account for how perturbations might have altered the attention patterns themselves." See 5′.

### Details for prose

- **Models.** "We trained CLTs of varying sizes on a small 18-layer transformer model (“18L”), and on Claude 3.5 Haiku. The total number of features across all layers ranged from 300K to 10M features (for 18L) and from 300K to 30M features (for Haiku)."
- **Node types.** Output nodes (candidate tokens, "required to reach 95% of the probability mass, up to a total of 10"), feature nodes, token-embedding nodes, error nodes.
- **Density.** "our replacement model features are sparsely active (on the order of a hundred active features per token position)"; "the number of edges can grow to the millions even for short prompts".
- **The authors' own caution on what interventions test** (§ Nuances of Steering with Cross-Layer Features): "direct feature-feature interactions described by an attribution graph are nearly forced to be confirmed in steering experiments (when we freeze attention patterns) ... Thus, the nontrivial thing we are testing with perturbation experiments is the validity of the attribution graph’s claims about “knock-on effects.”"
- **Why −2× and not 0** (§ Unexplained Variance and Choice of Steering Factors): "in inhibition experiments, to meaningfully change the output predictions we often must clamp features to negative multiples of their original value, rather than simply to 0."

---

## 5. Lindsey et al. 2025, "On the Biology of a Large Language Model"

**Source.** Jack Lindsey†, Wes Gurnee*, Emmanuel Ameisen*, Brian Chen*, Adam Pearce*, Nicholas L. Turner*, Craig Citro*, David Abrahams, Shan Carter, Basil Hosmer, Jonathan Marcus, Michael Sklar, Adly Templeton, Trenton Bricken, Callum McDougall, Hoagy Cunningham, Thomas Henighan, Adam Jermyn, Andy Jones, Andrew Persic, Zhenyi Qi, T. Ben Thompson, Sam Zimmerman, Kelley Rivoire, Thomas Conerly, Chris Olah, Joshua Batson*. "On the Biology of a Large Language Model". Transformer Circuits Thread, Anthropic. Published March 27, 2025. († lead contributor, * core contributor.) https://transformer-circuits.pub/2025/attribution-graphs/biology.html. Section: "Introductory Example: Multi-step Reasoning".

### The graph

**Verdict: VERIFIED.**

- **Prompt.** "Let’s consider the prompt Fact: the capital of the state containing Dallas is, which Claude 3.5 Haiku successfully completes with Austin." Baseline top outputs **[figure]**: Austin 98%.
- **Feature groups (supernodes).** Six in the diagrams **[figure]**: "capital", "state", "Dallas", "say a capital", "Texas", "say Austin". Text: "several features about the word and/or concept of a capital city" form the "capital" supernode; features that "promote outputting the name of a capital more generally" form "say a capital"; "several features representing a variety of contexts relating to the state of Texas, not specific to a particular city" form "Texas"; a feature that "most strongly promotes responding with the “Austin” token" goes into "say Austin".
- **The routes.** "The Dallas features (with some contribution from state features) activate a group of features that represent concepts related to the state of Texas. / In parallel, the features activated by the word capital activate another cluster of output features that cause the model to say the name of a capital ... / The Texas features and the say a capital features jointly upweight the probability of the model saying Austin. They do so via two pathways: / directly impacting the Austin output, and / indirectly, by activating a cluster of say Austin output features."
- **The shortcut.** "There also exists a “shortcut” edge directly from Dallas to say Austin." Later, § Commonly Observed Circuit Components: "although we focused on the two-step path from Dallas → Texas → Austin, there also exist direct positive connections from “Dallas” features to “Austin” features!" The section's claim: "the model performs genuine two-step reasoning internally, which coexists alongside “shortcut” reasoning."
- **What the graph is a graph of.** "The graph indicates that the replacement model does in fact perform “multi-hop reasoning”". The authors say replacement model here, not Haiku.

### The inhibition experiments

**Verdict: VERIFIED in direction; two of the outline's wordings CORRECTED against the figure.**

Text: "we performed intervention experiments on the feature groups above by inhibiting each of them (clamping them to a negative multiple of their original value ...) and measuring the impact on the activations of features in the other clusters, as well as on the model output." "For instance, inhibiting “Dallas” features decreases the activation of “Texas” features (and features downstream of “Texas,” like “Say Austin”) but leaves “say a capital” features largely unaffected. Likewise, inhibiting “capital” features decreases the activation of “say a capital” features (and those downstream, like “say Austin”) while leaving “Texas” features largely unchanged." "For instance, inhibiting the “Dallas” cluster causes the model to output other state capitals, while inhibiting the “say a capital” cluster causes it to output non-capital completions."

The numbers **[figure: text labels in the SVG, panel assignment confirmed on the rendered image]**. Caption: "Interventions testing the Dallas capital prompt. Node activations are measured relative to the baseline activation." Every inhibition is at −2×. A dash marks the inhibited group.

| Inhibited (−2×) | capital | state | Dallas | say a capital | Texas | say Austin | Top outputs |
|---|---:|---:|---:|---:|---:|---:|---|
| none | 100% | 100% | 100% | 100% | 100% | 100% | Austin 98%; (blank token) 0.8%; austin 0.2% |
| Dallas | 100% | 99% | – | 88% | 0% | 0% | Albany 34%, Sacramento 33%, Springfield 3%, not 3% |
| capital | – | 90% | 93% | 5% | 67% | 0% | Texas 66%, the 6%, larger 3% |
| state | 96% | – | 95% | 76% | 64% | 41% | Austin 91%, the 1%, Texas 1% |
| say a capital | 100% | 100% | 100% | – | 91% | 18% | Texas 76%, located 4%, Houston 3%, Austin 1% |
| Texas | 101% | 101% | 100% | 100% | – | 21% | (blank token) 11%, located 8%, not 7%, Austin 6%, a 6% |

Against the outline's sentences:

- "Inhibiting the Dallas group weakens Texas and largely spares the request for a capital." Texas goes to **0%**, not merely weaker; "say a capital" stays at 88%. Say "switches off" or give the numbers.
- "Inhibiting the capital group largely spares Texas." The paper's words are "largely unchanged", but the figure shows Texas at **67%**, a loss of a third. With the number in view, "largely spares" overstates. The cleaner contrast is the "say a capital" row: inhibiting "say a capital" leaves Texas at 91% and turns the answer into "Texas" (76%). Either use that row for the claim, or say 67% and let the reader judge.
- The selectivity is therefore asymmetric: Dallas → "say a capital" 88% is clean; capital → Texas 67% is less so. The paper does not discuss the asymmetry.
- The outline's "request for a capital" is the paper's "say a capital" supernode, an output-side group, distinct from the input-side "capital" group. A reader who sees the diagram will see both names; keep them apart.
- Inhibiting "state" leaves the answer at Austin 91%. See 2b.
- Under Dallas inhibition the outputs are other states' capitals (Albany, Sacramento, Springfield): the demand for a capital survives without the state. Under "say a capital" inhibition the output is "Texas": the state survives without the demand. These two output rows are the most vivid form of the outline's point that "the selective effects are more informative than the final token alone".

### The swap

**Verdict: VERIFIED.**

- "To identify features representing another state, we consider a related prompt, where we use “Oakland” instead of “Dallas” – Fact: the capital of the state containing Oakland is."
- "We now return to our original prompt, and swap “Texas” for “California” by inhibiting the activations of the Texas cluster and activating the California features identified from the “Oakland” prompt. In response to these perturbations, the model outputs “Sacramento” (the capital of California)."
- **[figure]** Texas at −2×, California at +2×: Sacramento 97%; "say Austin" at 0%, "say a capital" at 91%. Caption: "Interventions replacing Texas with other states, provinces, and countries in the Dallas capital prompt."
- Other swaps **[figure]**: Georgia +2× → Atlanta 78%; British Columbia +8× → Victoria 92%; China +8× → Beijing 66%; Byzantine Empire +8× → Constantinople 93%. Text: "in some cases the magnitude of the feature injection required to change the model’s output is larger ... these correspond to cases where the features being injected do not correspond to a U.S. state".

### 5′. "the interventions run on the model itself"

**Verdict: VERIFIED, with a caveat that touches the outline's sentence "They are also where the account lets go of the replacement".**

- They do run on the model: "To gain confidence that the mechanisms we describe are real and significant, we can perform intervention experiments in the original model, such as inhibiting feature groups and observing their effects on other features and on the model’s output" (§ Method Overview). And: "The graphs above describe mechanisms used by our interpretable replacement model. To validate that these mechanisms are representative of the actual model, we performed intervention experiments".
- But the handles are the transcoder's features, written into the model's MLP outputs up to a chosen layer. Method Overview footnote: "Performing interventions with cross-layer transcoder features requires choosing an “intervention layer,” with the perturbation applied up to that layer. Our interventions in this paper use the “constrained patching” technique described in our companion paper, which clamps activations prior to the intervention layer at perturbed values, preventing any indirect effects of the perturbation from manifesting prior to the intervention layer. Thus, effects of perturbations on features prior to the intervention layer are guaranteed to agree with the direct effects predicted by the attribution graph. ... in some cases (direct effects prior to the intervention layer) is trivial. In general, we regard the effects of interventions on the model’s actual outputs as the most important source of validation, as model outputs are simple to interpret and not affected by these methodological artifacts."
- The percentages for the other feature groups are transcoder-feature activations read off the perturbed model, so they are measured in the replacement's vocabulary.
- Attention is frozen during the perturbation. The methods paper says so outright (quoted in 4). The Biology paper says it by exception: one intervention is described as done "(while freezing the model’s attention patterns)" and another carries the footnote "For this intervention to produce a refusal, we have to keep attention patterns unfrozen" (§ Life of a Jailbreak). For the Dallas experiments the Biology paper does not state the setting; the methods paper's default is frozen. **Open doubt**: not stated for this figure.

So the experiments let go of the transcoder's forward pass and of the error terms, since the real MLPs and the real downstream layers respond. They do not let go of the feature vocabulary, of the choice of intervention layer, or (by default) of the frozen attention. The authors' own ranking is that the output tokens are the cleanest evidence, the between-group percentages less so.

### Details for prose

- **Transcoder size.** "In this paper, we use a CLT with a total of 30 million features across all layers."
- **Success rate.** § A note on our approach: "we’ve found that our attribution graphs provide us with satisfying insight for about a quarter of the prompts we’ve tried". And: "These examples serve as existence proofs".
- **Order of work.** "Importantly, we choose our feature labelings and supernode groupings prior to measuring perturbation results."
- **Status of graphs.** "Because they are based on our replacement model, we cannot use attribution graphs to draw conclusions with certainty about the underlying model (i.e. Claude 3.5 Haiku). Thus, the attribution graphs provide hypotheses about mechanisms operating in the underlying model."
- **Simplification.** "We stress that this graph simplifies the true mechanisms considerably".
- **Supernodes are hand-made groups of features**: "By manually grouping these related graph nodes together into supernodes, we can obtain a simplified depiction".
- **The Biology paper's own line on attention** (§ Limitations): "Missing Attention Circuits – We don't explain how attention patterns are computed by the model, and often miss the interesting part of the computation as a result."

---

## 6. Shabalin and Piotrowski, "Comparing Sparsified MLPs and Transcoders"

**Source.** Stepan Shabalin (Anthropic Fellows; Georgia Institute of Technology) and Mateusz Piotrowski (Anthropic), equal contribution, "Comparing Sparsified MLPs and Transcoders: Many Transcoder Features Are Neurons in Disguise". arXiv:2610.24521 (v1, 17 Oct 2026). Footer: "40th Conference on Neural Information Processing Systems (NeurIPS 2026). Workshop: Interpretability as a Science." 60 pages with appendices.

### 6a. The seed comparison (§3.5)

**Verdict: VERIFIED for the transcoders the section reports; the paper itself records an exception.**

- Section title: "Cross-seed stability: most features reliably learned by transcoders are neuron features".
- Setup: "we train two transcoders that differ only in the initialization seed, then ask, for each feature in run A, whether there exists a feature in run B with high (> 0.7) encoder and decoder cosine similarity. For a feature to be considered “real”, it should reoccur between seeds." "Table 1 shows the prevalence of such features among neuron and non-neuron features in transcoders trained on Gemma 3 4B L22 at k=64 and several widths M."
- Result: "Most features shared between seeds are neuron features. Given a feature is shared between seeds, it is > 50% likely to be a neuron feature for most training configurations."
- "Resemble individual neurons at both ends" is the paper's definition of a neuron feature (§3.1): "we define a transcoder feature as a neuron feature if its encoder and decoder both exceed a cosine threshold to the same neuron’s effective encoder (Wup ± Wgate) and decoder (Wdown)." Threshold 0.7 here; footnote 7: "The threshold separating the cluster from the bulk varies between 0.6 and 0.9 across transcoders."

Table 1 (counts in the dictionary; the last column is computed here from the table):

| Width M | shared between seeds | neuron features | both | both / shared |
|---|---:|---:|---:|---:|
| 32k | 9.8k | 8.1k | 7.6k | 78% |
| 65k | 13.0k | 10.2k | 9.6k | 74% |
| 128k | 16.5k | 11.8k | 11.1k | 67% |
| 256k | 20.4k | 14.2k | 12.6k | 62% |
| 1M | 22.0k | 11.5k | 10.5k | 48% |

Flags:

- "Most configurations" is right and needed: at 1M the share is just under half.
- These are the authors' own TopK transcoders (k = 64), two seeds per cell (App. D.3: "Each cell uses n=2 seeds"). They are per-layer transcoders for one layer of one model.
- The paper reports that JumpReLU transcoders behave differently. App. D.3: "At M =262k, our TopK k=64 has 14k neuron features and 21k cross-seed-stable features; the JumpReLU codebase’s TopK has 14k and 28k; JumpReLU has 13k and 67k. JumpReLU identifies a large set of features that reoccur across seeds but do not align with model neurons." Limitations: "We do not characterise features that recur across seeds in JumpReLU transcoders without being neuron features, even though there is a substantial amount present." The public transcoders people use (Gemma Scope) and Anthropic's cross-layer transcoders are JumpReLU. The headline of §3.5 should not be stated for transcoders in general.
- The paper is about per-layer transcoders. On cross-layer ones it has only a "preliminary investigation" (§3.4, App. Q) and says in its limitations "our analyses on cross-layer transcoders use only two narrow models and do not make a conclusion". The outline places this paragraph after the cross-layer graphs under the question "Which features did the extra machinery earn us?" The paper answers that question for per-layer transcoders.
- The companion fact a writer may want (§3.5): "even the 1M-feature dictionary only discovered 22 thousand stable features, which is comparable to the 20,480 neurons found in the original model after accounting for sign."

### 6b. The bigram result (§2.3)

**Verdict: the number is VERIFIED; the outline's setting is CORRECTED.**

- §2.3 ("Sparse probing, bigrams, and concept representation"): "We therefore extended the benchmark to 1 500 phrase bigrams sampled from FineWeb (Appendix B.2). Even though transcoders win the comparison, neurons score a high mean AUC of 0.988, making it unclear whether transcoders truly find missing bigrams. Therefore, we sanity-check if the selected feature actually fires on the target bigram. Inspecting the top max-activating context on FineWeb, the dictionary feature fires on the target bigram for 75.6% of bigrams, while neurons fire on close to 0%."
- App. C.2, the exact definition: "for each of the 1,500 bigrams we pick the best k = 1 probe across L0–L5 (same picker on every method) and check whether the chosen feature’s top-1 max-act example contains the target bigram. Gemmascope hits 75.6% vs 0.0% for sign-split Gemma 3 4B neurons; the Qwen 3 4B matryoshka-TopK transcoder hits 21.7% vs 0.6% for its sign-split neurons."
- Table 7 caption: "Match reports the rate at which the chosen (best k = 1 across L0–L5) feature’s top-1 max-activating example contains the target bigram."

**What the 75.6% measures.** For each of 1,500 two-word phrases (for example "social security", "prime factors", "public health"), a one-feature logistic-regression probe is fitted on each of layers 0 to 5 to tell the phrase from near misses; the single best feature across those layers is taken; its single strongest example in FineWeb text is looked up; the count is how often that example contains the phrase. It is 75.6% of 1,500 for Gemmascope transcoder features and 0.0% for sign-split neurons of Gemma 3 4B. The outline's reading ("a test of what the top example shows, not recall on all occurrences") is correct.

What the outline's sentence gets wrong or leaves out:

- **Different layers.** The bigram test is on layers **0–5**. The sentence before it in the outline is about layer 22, and "Yet" joins them as if they were one setting.
- **Different transcoder.** The bigram test uses Gemmascope, the public release for Gemma 3 4B (App. B.1: "Gemmascope L0-small or L0-big for Gemma 3 4B [McDougall et al., 2025]"), not the authors' TopK transcoders from the seed comparison.
- **The two facts are complementary by layer, in the paper's own account.** §3.2: "the percentage of neuron features climbs from near zero in early layers to over 50% through the middle of the model." And §2: "If very specific features or analysis of early layers is necessary, transcoders may provide an advantage". So the picture is: early layers, where the transcoder finds bigram features neurons lack; late layers, where much of the transcoder is neurons. The outline's "one positive result for each vocabulary" survives, but as a contrast between depths as well as between vocabularies.
- **"Almost none"**: 0.0% in Table 7; "close to 0%" in the main text. Either is fine.
- **The match rate depends on how the transcoder was trained.** App. C.2: "The plain non-matryoshka TopK transcoder for Qwen has similar AUC but matches bigrams only on 2.6% of the features, so the gap on this metric is driven by training-time inductive bias more than feature quality."
- **The authors do not claim the bigram features are the model's.** §5: "While we include examples of monosemantic features discovered by transcoders not present in the original basis — bigrams (Appendix C.2) and color (Appendix R.1) – we are uncertain about the extent to which these features are truly represented by the original model."
- **A small inconsistency in the paper.** App. B.2 says the second metric is "the fraction of the selected feature’s top-10 max-activating examples on FineWeb that contain the target bigram"; App. C.2 and Table 7 say top-1. Use top-1, which is where the number is reported.

### Details for prose

- **What they compare.** Transcoder features against the model's own MLP neurons, each neuron split by the sign of its activation and kept only when among the top k in its layer (§2.1: "we sparsify the MLP via top-k thresholding on the (sign-split) neuron activations").
- **Headline.** Abstract: "We define neuron features as transcoder features whose weights are strongly aligned with individual MLP neurons, and show that they account for a substantial fraction of active features in late layers across 13 open-source transcoders. Only neuron features have a stable correspondence with something in the underlying MLP: other features vary more between training runs, do not match the MLP’s Jacobian, and change less significantly from their random initialization."
- **How the bigrams were chosen** (App. B.2): "Phrase bigrams are extracted from a 1B-token sample of FineWeb. From 30.9M phrase-bigram types we keep 11,614 that have count ≥ 3000 and enough negatives, then select the top 1,500 by pointwise mutual information". "Each dataset has 3,200 samples (1,600 positive, 800 of each negative type)."
- **Probe accuracy on the same task** (Table 7, Gemma 3 4B, mean test AUC by layer L0–L5). Neurons, one feature: .891, .886, .854, .875, .871, .874. Gemmascope, one feature: .988, .977, .985, .984, .973, .964. With eight features: neurons .991, .982, .987, .985, .984, .984; Gemmascope .996, .990, .995, .996, .991, .988. So eight neurons nearly match one transcoder feature as a detector, while no single neuron's top example shows the phrase. That is the paper's reason for the "sanity-check".
- **Where neurons win** (§2.3): on the 113 general probing tasks, "neurons match or exceed the transcoder on every model (Table 5)".
- **Neurons' polysemy, their version** (§2.5): "At the top of each feature’s activation distribution, neurons score comparably to transcoder features (Figure 3b). Under quantile sampling (higher k), scores of neurons degrade noticeably compared to transcoder features."
- **Share of activity** (§3.2): "Although neuron features remain a small fraction of the dictionary, they account for over half of all feature activations in late layers."
- **Scope** (§6): "Our results are restricted to base models ... we only use per-layer transcoders."

---

## 7. "Tracing Attention Computation Through Feature Interactions"

**Source.** Harish Kamath*, Emmanuel Ameisen*, Isaac Kauvar, Rodrigo Luger, Wes Gurnee, Adam Pearce, Sam Zimmerman, Joshua Batson, Thomas Conerly, Chris Olah, Jack Lindsey. "Tracing Attention Computation Through Feature Interactions". Transformer Circuits Thread, Anthropic. Published July 31st, 2025. (* core research contributor.) https://transformer-circuits.pub/2025/attention-qk/ . Suggested citation on the page: "Kamath, Ameisen, et al., "Tracing Attention Computation", Transformer Circuits, 2025." The page was read in full; the outline's note "Known here only through a search summary" can go.

**Verdict: VERIFIED.** "Later work from the same group" holds: Ameisen, Lindsey, Gurnee, Pearce, Zimmerman, Batson, Conerly and Olah are on both papers. The model throughout is Claude 3.5 Haiku.

### What a QK attribution is

- Introduction: "Our method is centered on “QK attributions,” which describe attention head scores as a bilinear function of feature activations on the respective query and key positions."
- § High-level strategy: "The core insight underlying our method is the fact that attention scores (prior to softmax) are a bilinear function of the residual stream at the query and key positions. Thus, if we have a decomposition of the residual stream as a sum of feature components, we can rewrite the attention scores as a sum of dot products between feature-feature pairs (one on the query position, one on the key position). We call this decomposition “QK attribution”".
- § QK attributions: "We simply expand the key and query activations to describe them in terms of feature activations (along with a bias and residual error), and then multiply out the bilinear interaction". "The sum of these terms adds up to the attention score."
- The formula is an image on the page **[figure]**. It reads: score(p_k, p_q) = x_{p_q}ᵀ W_QK x_{p_k}; each side is expanded as Σ_f a_f(p) v_f + b + e_p (feature activations times dictionary vectors, a bias, an error); the product gives "Feature-Feature Interactions" Σ_{f,f′} a_f(p_q) v_fᵀ W_QK a_{f′}(p_k) v_{f′}, "Feature-Error Interactions", "Key Feature - Query Bias Interactions" ("We can think of this as a constant preference to attend or not attend to keys with certain features"), "Key Error - Query Bias Interactions", "Key Bias Interactions - Ignore! Since this term is constant across different key positions, they have no effect after the softmax and can be ignored", and "Error-Error Interactions".

Against the outline's sentence ("writes an attention score as a sum over pairs of a query feature and a key feature"):

- Correct, and incomplete in three ways a writer should know. (1) The sum has bias and error terms as well as feature pairs. (2) The features are not the transcoder's. § QK attributions: "we assume that we have trained sparse autoencoders (SAEs) on the residual stream of each layer of the model"; in practice "weakly causal crosscoders (WCCs)". The authors note the cost: "our attributions through MLP layers are no longer linear as they are in transcoder-based attribution graphs." (3) It explains the score, not the pattern: "One limitation of this approach is that it does not directly explain the attention pattern itself, which involves competition between the attention scores at multiple context positions".
- The idea is not claimed as new. "Note that the same strategy was used by [two citations] to analyze QK circuits, but explored in less depth." And § Related work: "The work most closely related to ours is [citation], which computed QK attributions for some important heads in the indirect object identification (IOI) task". The citation keys in the page source are `ge2024automatically` and `wynroe2024bilinear`; the page's bibliography is loaded separately and was not resolved here. **Open doubt**: full references for these two.
- The paper has a second half the outline does not mention: "head loadings", which say which attention heads carry each edge of a graph. "for each edge in an attribution graph, we keep track of the extent to which that edge was mediated by different attention heads."
- The outline's comparison ("Our split of head 6's score in section 2 is the same operation on the terms of a model small enough to need no features") is the author's claim, and the paper supports it: the operation is the expansion of a bilinear form over the summands of the query and of the key. In a small model with no MLPs the summands are the model's own terms. Nothing in the paper contradicts it.

### The authors' statement of what was missing

§ The problem: "freezing attention patterns and summing over heads like this means our attribution graphs are “missing” key information about attentional computation, in two respects: / The graphs left it ambiguous which (sequences of) heads were strongly involved in mediating a given edge. / Even if we did identify the important heads, we failed to explain the mechanistic source of each head’s attention pattern – how the QK circuit of each head gave rise to its pattern. Indeed, by conditioning on attention patterns when computing gradients, our graphs ignored QK circuits entirely." And: "In our original paper, we pointed out that for many prompts, this missing QK information renders attribution graphs useless."

This is the authors' own endorsement of the point the outline's frozen-sum table makes with numbers.

### One worked example: induction on "Aunt Sally"

- **Prompt.** "I always loved visiting Aunt Sally. Whenever I was feeling sad, Aunt", which "Claude 3.5 Haiku completes ... with “Sally”."
- **What the old graph showed.** "the attribution graph for this prompt shows a strong direct edge from “Sally” features (on the “Sally” token) to the “Sally” logit on the final token. In other words, the model said “Sally” because it attended to the “Sally” token. This is not a useful explanation of the model’s computation!"
- **What QK attribution adds, step 1 (where the last "Aunt" looks).** "When we inspect the QK attributions for these heads, we find interactions between: / Features representing “Aunt” or “Aunt / Uncle / other family signifiers” on the query side / Two categories of features on the key side: / Features representing names (either names in general or “Sally” specifically) / Features representing “this is the name of an Aunt / Uncle” that activate on name tokens following “Aunt” or “Uncle”". "Thus, the QK circuit for these induction-relevant heads appears to combine two heuristics: (1) searching for any name token at all, (2) searching specifically for names of aunt/uncles."
- **Step 2 (how "Sally" comes to be marked as an aunt's name).** "query-side “first name” features interacting with key-side “title preceding name” features (activating on words like “Aunt”, “Mr.”, etc.)." Figure caption: "The “previous token” head works as a precursor to the induction mechanism."
- **The intervention.** "We begin by choosing a set of heads with high head loadings (roughly 3–10% of heads) between the two tokens. On these heads, we scale the “Name of Aunt/Uncle” features from the “Sally” token only within the QK circuit for those heads ... We see that removing this feature from the key side completely removes the model’s induction capability, and the model predicts generic Aunt names instead." Footnote: "if we freeze the attention pattern for heads that we are not steering, we need fewer than half of the number of heads to produce the same effect."
- **Numbers.** The text gives only "roughly 3–10% of heads". The intervention figure **[figure, read off a log-scale plot, approximate]** shows the probability of "Sally" near 1 at strength 0× to 1×, falling below 0.1 by about −3×, and at −6× the top prediction is "Margaret" (about 0.05), with "Sarah" and "Ruth" next. Figure caption: "As we steer negatively, the model stops performing induction, and begins to predict generic aunt names instead."
- **A table of pair scores exists but may be schematic.** The figure captioned "An illustration of how we visualize QK attributions" **[figure]** lists query feature, key feature and "Δ score": Aunt/Uncle × Male First Name +0.75; sir × Male First Name +0.34; Descriptors × Male First Name +0.31; Titles × Male First Name +0.22; sir × John/Joe +0.22; Aunt/Uncle × Sally +0.19. With marginals: query Aunt/Uncle +1.28, sir +1.06; key Male First Name +2.23, John/Joe +1.13, Sally +0.95. The paper does not say which prompt, head or layer these come from, nor whether they are measured. **Open doubt**: do not present them as results.
- **A second, cleaner example if one is wanted.** § Multiple parallel QK interactions, prompt "I always loved visiting Aunt Mary Sue. Whenever I was feeling sad, Aunt Mary", completed with "Sue": "query-side “Mary” features interact with key-side “token after ‘Mary’” features, and, independently, we see that query and key-side “Name of Aunt/Uncle” features interact with one another. Notably, we do not see strong contributions from the cross terms ... that is, the rank of this QK attributions matrix is at least 2."

The outline asked for "one worked example with its numbers". The paper's examples are qualitative: named feature pairs, and plots of output probability against steering strength. There is no table of an attention score split into measured contributions. The essay's own split of head 6's score is therefore more quantitative than anything in the cited paper, which is worth knowing before writing "the same operation".

### Details for prose

- **Other case studies.** Antonyms (Le contraire de "petit" est " → "grand"); the multiple-choice question from the methods paper's limitations section, now explained ("“Correct-answer” features that activate on the tokens associated with the correct answer" on the key side meet "Features that activate when the model needs to say an answer" on the query side); and "concordance" and "discordance" heads that check "The color of a banana is yellow?".
- **Attention normalisation.** "there may exist a normalization step between the residual stream and the linear transformations W_Q and W_K. In this case, the feature vectors should first be transformed by linearization of the normalization layer".
- **Positional schemes.** Footnote: "the commonly used rotary positional embeddings involve modifying the linear transformation depending on the context position, and thus attention scores will be influenced by positional information not present in the residual stream."
- **Open problems they list.** § Future work: "Our QK attributions explain attention scores, but attention patterns involve an extra softmax step which introduces competition between context positions." And: "Naively, the computation scales quadratically with context length."

---

## Corrections and open doubts, in one place

Corrections to the outline's wording:

1. **Section 4, Dallas.** "Inhibiting the Dallas group weakens Texas": Texas is at 0%. "Inhibiting the capital group largely spares Texas": the figure shows 67%; the clean case is inhibiting "say a capital" (Texas 91%).
2. **Section 4, Shabalin and Piotrowski.** The 75.6% is from Gemmascope transcoders at layers 0–5, not from the layer 22 transcoders of the seed comparison. The seed result holds for the authors' TopK transcoders; for JumpReLU the paper reports many stable non-neuron features.
3. **Section 3, Arora et al.** The agreement experiments use Llama 3.1 8B base, the capital circuit uses the Instruct model. There are no exact comparison numbers, only "100×", "∼ 200 neurons" and "≈ 10²". The sentence "A circuit can be sparse even if its individual neurons do many jobs" is not theirs.
4. **Section 4, Arora et al. Fig. 6.** The state group was zeroed, not steered negatively, and the Haiku experiment shows the same insensitivity to "state" (Austin 91%).
5. **Section 4, "the interventions run on the model itself".** True, but with transcoder features as handles, constrained patching, and attention frozen. The authors rank output tokens above between-group percentages as evidence.
6. **Section 4, QK attributions.** The sum includes bias and error terms, uses residual-stream SAE or crosscoder features, and explains pre-softmax scores. The method is credited in part to earlier work.
7. **Section 4, Dunefsky et al.** The formula is in §3.2.1 (Eq. 7) and holds at one token position with LayerNorm treated as a constant scale.
8. **Section 3, Chanin et al.** The paper's term for a dictionary unit is "latent". Its proof of the incentive is in L1 terms and is as idealised as the outline's algebra (no biases, no decoder normalisation).

Open doubts:

- Whether attention was frozen in the Dallas interventions specifically. The methods paper states it as the default; the Biology paper states only the exceptions.
- Whether the pair scores in the QK paper's illustration figure are measured values.
- The two prior works the QK paper credits (`ge2024automatically`, `wynroe2024bilinear`) were not resolved to full references.
- Arora et al.'s "say Austin: ×4" panel, where a positive multiplier lowers Austin, is unexplained in the paper.
- Arora et al.'s Fig. 2 curve readings (onset near 10² nodes, overshoot to about 1.5) are from the plot and approximate.
- The downloaded copies are in the session scratchpad (`/private/tmp/claude-501/s/667727327634/scratchpad/citecheck-2/`), which does not survive a reboot.
