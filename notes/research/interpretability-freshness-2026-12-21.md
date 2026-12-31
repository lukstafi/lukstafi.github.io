# Interpretability freshness check, 21 December 2026

Scope: items after 26 October 2026 that bear on [architecture-interpretability-and-audit.md](architecture-interpretability-and-audit.md) and on the planned interpretability synthesis, plus the items that dossier lists as pending or unread. Items dated before 26 October that the earlier check missed are marked *missed earlier*.

Labels follow the dossier. **Confirmed** means I read the statement in the primary text, config or code, from a downloaded file. **Reported** means it comes from an abstract, an index page, a post or a comment, and was not checked in the primary. **Inferred** means my argument.

Method: arXiv API listings sorted by date for about 35 queries; the Goodfire, Anthropic, OpenAI and Transluce research indexes; the LessWrong API for posts, comments and threads; Hugging Face listings and configs for the six vendors. Downloads are in `/private/tmp/claude-501/s/063870190136/scratchpad/interp-fresh/` and will not survive a reboot. The arXiv API searches titles and abstracts only, so a paper that names a checkpoint only in its body was not found by name.

---

## 1. Summary

Seven things changed.

1. **The companion paper appeared** (*Neurons as an Interpretable Basis*, 10 November). It studies Qwen3.6-35B-A3B, not Qwen3-32B or Kimi K3. Its figure for "one main job" is 69 percent of neuron poles, from circuit clustering and an LLM judge. It says nothing on how a graph crosses KDA layers, AttnRes or expert dispatch.
2. **The weak-activation crux moved.** Goodfire ablates 92.2 percent of routed activations and leaves the always-on shared expert intact. Leo Gao reports that the shared expert is "the key delta" between his numbers and theirs. Reasoning benchmarks fell by up to 21 points before a fine-tune.
3. **Anthropic ran the facts test the dossier asked for.** In a 550B MoE, a birth year sits in one readable neuron for about half of very famous people and in a cloud of dozens or hundreds of neurons for the rest. The authors call that computation in superposition.
4. **A rival vocabulary for thesis 1 exists.** An Anthropic Fellows post sorts polysemantic neurons by what they write. One sign of one neuron writes two unrelated concepts in about 1 percent of cases.
5. **For thesis 4:** in transcoders, the features that recur across training seeds are mostly copies of neurons (Shabalin and Piotrowski, missed earlier).
6. **Zhou and Klindt's Section 9.1:** weight decay does much of the symmetry breaking in their experiments.
7. **The pinned checkpoints are aging.** Kimi K3.1 Pro replaces K3's 24 full-attention MLA layers with learned sparse attention. Qwen4-35B-A3B has four residual streams and an n-gram table.

*Atoms, Not Knowledge* is weaker than its abstract: the two-hop result comes from a 124M test bed.

Nothing new was found on V4-Pro or V4.1-Flash mixing weights, K3's pseudo-queries, per-token gate trajectories, or a state lens for delta-rule layers.

---

## A. Items the dossier lists as pending or unread

### A.1 Goodfire's companion paper

**Tigges, Kowal, McGrath, Lewis and Cammarata, [*Neurons as an Interpretable Basis*](https://www.goodfire.com/research/neurons-as-an-interpretable-basis)** (Goodfire, 10 November 2026). Not on arXiv as far as I could find. Read: the [markdown version](https://www.goodfire.com/research/neurons-as-an-interpretable-basis/article.md), all prose sections and appendices; I skipped the repeated per-neuron figure data and the table of synthesized texts.

*Scale.* One model: Qwen3.6-35B-A3B, a mixture of experts with 40 layers, about 5.26 million neurons, 256 experts of 512 neurons per layer, 8 routed per token and one shared expert that is always active. The paper names linear attention among the model's architectural details. The corpus is 10 billion tokens. The detailed study covers 2,734 neurons, which is 5,468 poles. [Confirmed]

The paper does not study Kimi K3 and never names it. The essay still says that K3 is for "a future companion paper", and this paper calls itself "the first in a series". [Confirmed]

**How "one main job" was judged.** The unit is a *pole*: the positive or the negative side of a SwiGLU neuron. The procedure has four steps. [Confirmed]
- Each strong firing (97th percentile and above) is described by the upstream neurons that drive its gate and up projections. The attribution is first-order, with RMSNorm frozen at its actual scale.
- Firings with similar input profiles are grouped by Leiden community detection into *subcircuits*. The median pole has 19.
- Claude Opus 5.5 groups the subcircuits into *modes* in two passes. The paper says the mode count depends on "the descriptive granularity imposed by this procedure".
- Each mode is weighted by its share of the KL damage from ablating the pole.

*Results.* Of 5,468 poles, 2,556 (47 percent) have one mode, 2,673 have two or more, and 239 have no readable mode. In 1,231 of the multi-mode poles the main mode does at least 90 percent of the damage. So 69 percent of poles are "dominated by one mode". Among multi-mode poles the median share of damage outside the main mode is 14 percent, and 27 percent have half or more outside it. Weighted to population frequency, the number of causally important modes has mean 1.56 and median 1.04. [Confirmed]

*Checks.* Repeating the Opus grouping three times on 219 poles gave 96 percent agreement on one mode against several. Clustering two halves of the documents separately recovered 68 percent of subcircuits. Downstream readers classify the active mode at macro-F1 0.853. Readers play no part in the initial clustering, though they are used when clusters are merged. [Confirmed]

*Relation to the essay's 90 percent.* The paper never states 90 percent. The essay's figure is for Qwen3-32B and comes from agent-written "neuron papers". The two numbers use different models, units and procedures. [Confirmed for the absence; Inferred for the comparison]

*Relatedness is graded.* Similarity between a pole's modes, measured by embedding the mode descriptions, has "a broad, unimodal distribution". The paper's examples run from two Python modes to "a mathematical mode and one related to Japanese honorifics". [Confirmed]

*How unrelated modes are told apart.* The neuron writes one direction whatever its mode. Downstream readers take the neuron through their up projection and take context "primers" through their gate, so a reader fires only when the neuron fires in its mode. The worked case is a neuron with an oral-surgery mode and a marine mode. The paper says its examples "do not establish how prevalent these mechanisms are". [Confirmed]

**Whether weak activations are ablatable in LLMs.** Partly, and with one large caveat. [Confirmed for the numbers below]
- Keeping the top 320 of each token's 4,096 routed neurons per layer, by router-weighted activation, ablates 92.2 percent. Loss rises from 1.886 to 1.940 and KL is 0.140 on 8.4M tokens of web text.
- Log-likelihood benchmarks move by +0.3 to −2.2 points.
- Benchmarks with generated reasoning fall: SuperGPQA −13.0, GPQA-Diamond −11.1, MMLU-Pro −8.3, MBPP+ −20.9. The ablated model loops and re-checks its answers.
- A fine-tune of 100M tokens under the mask (91M distillation, 9M reinforcement learning, all weights trained) restores most of the loss. MMLU-Pro stays 2.9 points down.
- Controls fail: a random 64 neurons per expert gives KL 2.511, and keeping the weakest 448 of 512 gives KL 2.885.
- **The shared expert is never ablated.** It holds 20,480 neurons, about 0.4 percent of the model, and it is always on.
- The paper concedes "a band of neuron operation that cannot be ablated but where the neuron's function is less or only occasionally apparent".

*A second regime.* About a third of activations have both gate and up projection negative (the paper's Q3). Ablating them cuts reasoning short. Patching them back restores it even when the sequence is reversed or taken from another prompt (13 of 17 and 10 of 15 problems, on 24 GSM8K items). The authors leave it unexplained. [Confirmed]

*Descriptions tested.* A judge given a description picks the firing snippet from a pair in 91.4 percent of cases over all bands, and in 95.5 percent at the 99.99th percentile and above. A simulator given the description restores 73 percent of what a perfect ten-level reader restores, in the top three bands only. Agents wrote text that beat the corpus maximum for 120 of 128 poles. [Confirmed]

*Random baseline.* Eight neurons recover as much of a layer's effect as 128 to 256 random directions. [Confirmed: stated in the text; the figure was not inspected]

**How the K3 graph crosses KDA layers, AttnRes and expert dispatch.** Not answered. For Qwen3.6 the paper fixes three conventions and omits the rest. [Confirmed]
- A neuron's activation is defined as its SwiGLU output times its expert's router weight.
- In the simulation runs, routing is held to the clean model's routing.
- Reader attribution runs along the residual stream at the same position. Paths through attention are an open question: some neurons' "primary downstream readers (and in some cases, inputs) were attention layers".
- The paper does not discuss recurrent state, Gated DeltaNet or the KV cache. "Linear attention" appears once, in the sentence that explains the choice of model.

**Related changes to the essay.** [*Neural Networks Are Already Clean*](https://already-clean.goodfire.com/) was revised on 30 October. A footnote withdraws "it's not a cat and car neuron, it's a V-shape neuron" as "too strong": the neuron "does detect the objects in the grid", and the claim is only that the mixture is not arbitrary. [Confirmed: text version read for this passage]

**The Colorado neuron.** The paper answers the most cited counterexample, a Qwen3-32B neuron that fires on Colorado and on the Tornado web framework. About 98.8 percent of its causal effect is on Colorado, mountain places and other places. The Tornado link is causally real: the model puts 30 percent on Colorado as the state where Tornado was developed and 0.7 percent on California, and suppressing the neuron reverses the order. The authors "do not know why the Tornado association exists". [Confirmed]

### A.2 Zhou and Klindt, Section 9.1

**[*Complete or Sparse*](https://arxiv.org/abs/2610.20851)**, arXiv 2610.20851. Still at v2 (19 October); no v3. Read: the PDF's Sections 5, 6, 7 and 9.1 in full. Scale: synthetic, five latents, 100 classes, encoder widths 5→64→64→64→5, ten seeds.

*What 9.1 says.* [Confirmed]
- The non-negative (ReLU) encoder reaches axis alignment slowly and unreliably. Without weight decay, 3 of 10 runs reached MCC 0.90 within a million updates, and the median final MCC was 0.878.
- With weight decay 0.003, 0.01 and 0.03 the counts were 7, 9 and 10 of 10, and the median time to threshold fell from 640,000 updates to 133,500.
- The authors found weight decay by noticing that runs which converged had a flatter power spectrum, and they call a penalty on activation scale "an important assumption in prior work".
- In the ablations, removing weight decay "leaves linear alignment near 0.999 but reduces MCC to 0.829", against 0.994 with it.
- With weight decay on, a LeakyReLU output reaches MCC 0.987 and a **linear output reaches 0.968**.
- Signed latents break the result: MCC 0.770 at a sign-flip probability of 0.1 and 0.049 at 0.5.
- A log-normal conditional reduces MCC to 0.668; Gamma and Weibull keep it near 0.99.
- The authors warn that the ablations are not tests of necessity.

*Reading.* In the main text the linear output stays mixed, and those runs use zero weight decay. With weight decay the linear output is nearly axis-aligned. So in this setup the energy penalty, acting on non-negative sparse latents, does most of the symmetry breaking, and the non-negative activation is not needed. [Inferred]

*Two facts the dossier lacks.* Section 5.4 tests a cross-system prediction: units that score as more interpretable are more likely to have a match in another model. It holds for all twelve pairs of four ImageNet models and more weakly for three small language models. The acknowledgments say the work "was supported by a Goodfire Research Grant and conducted using Silico, Goodfire's interpretability research agent". [Confirmed]

*Responses.* None found. The paper is listed as a [NeurIPS 2026 poster](https://neurips.cc/virtual/2026/poster/155305). [Reported: search result]

### A.3 *Atoms, Not Knowledge*

**Gao, Tian, Yang and Yin, [arXiv 2610.25317](https://arxiv.org/abs/2610.25317)** (v1, 18 October; no later version). Read: the whole PDF, ten pages. The authors are from Shibei Qiyuan AI Technology and Xi'an Jiaotong University.

*Design.* A fact is written into a hash-addressed n-gram table by training a residual on the rows that the fact's tokens address, with the backbone frozen. The rows are then restored. Three measurements follow: coverage, load and two-hop composition. [Confirmed]

*Scale, by experiment.* This is the point the abstract blurs. [Confirmed]
- *Writing conditions*: self-trained beds of 283M, 779M, 1.7B and 7B.
- *Production writes*: Qwen3.8-Flash-Next-FP8, given as 176.95B parameters with a table of 320,001,536 rows by 160 columns. 132 targets ended top-ranked with no failures: 93 newly promoted and 39 already there. One write of 80 rows flips its target and leaves unrelated prompts bit-identical.
- *DeepSeek-V4.1-Flash*: one corrective target promoted and two counterfactual targets not promoted. That is three targets.
- *Load*: coverage falls from 98.0 percent at 50 facts to 12.7 percent at 1,000. The text calls these "production points".
- **Composition: a 124M bed.** Fifty three-entity chains, three seeds. Two-hop success is 26 percent against 25 percent expected from independent hops, with a 15 percent floor from mismatched probes.
- *Dose and load controls for composition*: 779M and 283M beds.
- *Composition on the production table*: six chains, in an appendix. Hop-2 and two-hop generations "were overridden by backbone priors in all six chains".

*Other numbers.* Supplying the intermediate entity in the prompt raises two-hop success from 13 of 50 to 27 of 50 on the 124M bed. The module gate stays open (0.95 to 1.0) throughout. At production scale the gate value is bit-identical before and after a write, so the write travels through the value projection. No paraphrase of the 80-row target reached the written answer. [Confirmed]

*Limits.* Synthetic entities, single-token answers, first-token rank as the metric. No code link. Many statistics are "recomputed from archived raw logs". The load-law figure's caption attributes the decay to address collisions, and the text says collisions are four orders of magnitude too rare. [Confirmed]

*Use for the facts crux.* The paper shows that a rank-promoting write into a hashed table does not compose in a GPT-2-sized model, and that at production scale such writes do not even survive generation. It is not evidence about how a trained network stores facts. [Inferred]

### A.4 Gao's numbers, and the debate since

**Gao's numbers did not appear as a write-up.** His [post](https://www.lesswrong.com/posts/Dkh7pXKjoNWkkxQDz/neural-networks-are-not-already-clean) still carries the footnote that promises them. He gave the result in a [shortform comment of 2 December](https://www.lesswrong.com/posts/YiRsCfkJ2ERGpRpen/leogao-s-shortform?commentId=yoEbsA2XoXRshLtbY): "the key delta between the goodfire neuron sparsification results … and my results (which found huge loss hits from ablating neurons) is the shared expert, which goodfire leaves unablated, but my experiments did ablate. when i ablate all but the shared expert, i'm able to replicate goodfire's results." No numbers accompany it. [Confirmed: thread read through the LessWrong API]

The same thread holds the rest of the exchange. [Confirmed]
- **Nanda** (2 December): "it is obviously unreasonable to leave in the shared expert and ignore it when arguing that neurons are sparse and interpretable - you're ignoring all the most important neurons!"
- **Gao** (4 December) resists reading the result as redundancy, "since the shared expert is a small fraction of the active params (~10%)".
- **Caleb Briggs** argues that the shared expert does mechanical work. He reports that about 70 percent of shared neurons have read and write directions with cosine above 0.5, against 0.59 percent of routed neurons, and reads them as garbage collection. [Reported: one comment, no write-up]
- **Gao** (26 November), on the ablation itself: the claim that "the difference between 0 and 0.1 doesn't matter a lot" is "a very surprising result. it makes the task of explaining considerably easier."
- **Gao** (30 November): "please stop looking at top activating examples". The more extreme the percentile, "the more monosemantic things look, whether or not the actual underlying data is monosemantic".

Cammarata has no LessWrong account that I could find, and I did not search X. Nanda's only other comment since October says the method is "probably very non-robust" to gradient attacks and that this is fine for his threat models.

**Independent audits.** All are community work and unreviewed.
- **InnerAtom, [part 1](https://www.lesswrong.com/posts/mAdoteHdqQkZarDYi/llms-are-not-already-clean-part-1)** (28 November) fixes Goodfire's 2.9 percent loss budget and measures 23 open models from 270M to 35B. Dense models need 21 to 38 percent of active neurons per token. The share falls with size and the count rises: Gemma 3 goes from about 14K to about 286K neurons per token. With the shared expert counted, Qwen3.6-35B-A3B keeps about 18 percent under Goodfire's rule. In a comment the authors report that zeroing the shared expert alone raises that model's loss by 175 percent, against 149 percent for zeroing all 256 routed experts. [Confirmed: post and comment read; the full paper on the authors' site was not]
- **InnerAtom, [part 2](https://www.lesswrong.com/posts/KbdhGjMSpbSDmmugF)** (1 December) labels 359 poles of Qwen3-32B from the top 0.1 percent of firings, with Claude Opus 5.5 as a blind judge and a pre-registered rule. 49.4 percent have one job, about 7 percent two related jobs, about 34 percent two or more unrelated jobs. Labelling from the top 5 percent of firings cuts the one-job share about threefold; the unreadable share rises, not the multi-job share. The one-job share falls with size in Qwen3 base models, from 0.587 at 0.6B to 0.502 at 14B. The labeller reads inputs only, which the authors flag. [Confirmed: post read; full paper not read; the posts have scores of 3 and 1]
- **Zsoldos, [*One Bit of Superposition*](https://www.lesswrong.com/posts/RQyZwRhFdPuExNYPG/one-bit-of-superposition-what-quiet-mlp-neurons-carry-and)** (16 December), ten models from GPT-2 to a 4-bit Qwen2.5-7B. Replacing each neuron's activations below its 90th percentile with a constant per sign repairs 75 to 96 percent of the ablation damage. Replacing them with the neuron's mean repairs between −6 and 85 percent. On GSM8K, Qwen3-1.7B scores 80.0 intact, 62.3 under mean ablation and 75.0 with the sign kept. He reads the weak values as cross-talk from other concepts that jointly identify context. [Confirmed: first half of the post read; single author; the Zenodo paper not read]
- **Shabalin** (as neverix), [*Takes on "Already Clean"*](https://www.lesswrong.com/posts/p6kaX6LqfTHFqC6r6/takes-on-already-clean) (6 November): a neuron graph is an "overlay" that gives handles without explaining the model, and Goodfire's labels "most likely can't be used for enumerative safety". [Confirmed: first third read]

### A.5 Open items 1 and 4

- **V4-Pro and V4.1-Flash hyper-connection weights:** no published inspection found. Zhao et al. on V4-Flash remains the only measurement.
- **K3's AttnRes pseudo-queries:** nothing beyond the weights-only audit already in the dossier.
- **Per-token gate trajectories on K3 or Qwen3.8-2.4T:** not found.
- **A state lens for GDN or KDA:** not found. The query for Jacobian-lens papers that mention hybrids, recurrent state or DeltaNet returned three entries, none new.

Related small-scale work on mHC is in Section B.

---

## B. New work on the seven checkpoints, their families and successors

### On the checkpoints or their direct successors

**Dooms et al. (Goodfire), [*Frontier safety monitors for Kimi K3.1 Pro*](https://www.goodfire.com/research/kimi-k3-1-monitors)** (7 December). Read: whole post. Activation probes for ten behaviours on K3.1 Pro, as the first stage of a cascade with an LLM judge. The monitors flag more than 95 percent of misuse violations, against 49 to 89 percent for the model's own refusals. In FAR.AI's exercise, universal jailbreaks fell from 138 to 0, and the monitors missed 33 of 89,348 successful jailbreaks. Compute overhead is 1.2 percent. The post gives no layers, no probe architecture and no stream convention, and does not mention the KDA state. The probes are gated to organizations that serve the model. [Confirmed; company-reported]

**Pearce and Batson (Anthropic), [*How many neurons does a model use to store someone's birthday?*](https://transformer-circuits.pub/2026/birthyears/index.html)** (18 December). Its model list includes "DeepSeek V4 (MIT)" and Qwen3.6 among the models of its cross-model figure. The text does not say whether V4 means Pro or Flash, and the per-model results are in an interactive figure I could not read. The main results are in Section C. [Confirmed for the list]

**Molinari and Bettineschi, [*Multi-Agent Collusion and the J-Space*](https://arxiv.org/abs/2611.02153)** (1 November). Jacobian-lens readouts and interventions on DeepSeek-V4-Flash (284B). Before replying, 86 percent of colluding agents represent misrepresentation, concealment or remorse. [Reported: abstract]

**Young, [arXiv 2611.17846](https://arxiv.org/abs/2611.17846)** (13 November) compares refusal-direction ablation on five release pairs, including Qwen3.8-27B against Qwen2.5-32B. **García-Carrasco et al., [arXiv 2612.24055](https://arxiv.org/abs/2612.24055)** (15 December) prune MLP neurons for single tasks, with a scaling test on Qwen3.8-27B. [Reported: abstracts]

**Alfano et al., [arXiv 2611.37857](https://arxiv.org/abs/2611.37857)** (27 November) uses Kimi K3 only as a text-monitor baseline (72.7 percent of harmful chunks, against 93.1 for a probe on another model). [Reported: abstract]

### Recurrent state and hybrids

**Dubovikov, Takáč and Lahlou, [*How Hybrid Language Models Use Attention and Recurrent State for In-Context Memory*](https://arxiv.org/abs/2612.28608)** (17 December). Scale: five controlled 1.3B series with 0 to 8 softmax layers of 24, and open 3:1 hybrids of the Qwen3.5, 3.6 and 3.8 and Olmo-Hybrid families at 4B to 35B. [Reported: abstract only]
- It intervenes on the KV cache, the recurrent state and the convolution window separately.
- In the 1.3B series, the effect of patching recurrent state on a masked fact falls below 0.5 (normalized to the pure linear-attention model) after two softmax layers, and to 0.05 to 0.15 with eight. The answer stays linearly decodable; "the signal is weakened relative to the residual stream, not erased".
- In the 4B to 35B hybrids the split holds: attention supports exact copying, and the recurrent components steer language and style.
- "Common ablations can mislead: zeroing both recurrent buffers degrades behaviors that patches from real contexts preserve."
- In 8K to 30K-token contexts, rebuilding the state from the last 5 percent of the prompt makes some models lose the instructed language.

**Lu et al., [arXiv 2612.20573](https://arxiv.org/abs/2612.20573)** (13 December): Qwen3.5-4B, Granite-4.0-H-Micro and eight distilled hybrids all drop to zero standalone exact recall when the softmax prefix caches are masked. **Cheng et al., [arXiv 2612.01267](https://arxiv.org/abs/2612.01267)** (1 December): in controlled hybrids and Qwen3.5, the recurrent layers carry context to assemble keys, and global attention matches and copies. **Ma et al., [arXiv 2611.06084](https://arxiv.org/abs/2611.06084)** (4 November): on Qwen3.8-Flash-Next, "writes are easier than reads". [Reported: abstracts]

### Depth mixers

All small scale, none on V4 or K3. [Reported: abstracts]
- **Shang et al., [*Gated Delta Hyper-Connections*](https://arxiv.org/abs/2612.29156)** (17 December), 4B and 7B MoE models: under doubly stochastic mixing the stream-average component grows across depth faster than the rest of the state, and write gates concentrate during training. The fix adds a decay and a write-aligned erasure, which is the delta rule on the depth axis.
- **Zhang et al., [arXiv 2611.05984](https://arxiv.org/abs/2611.05984)** (4 November): learned read and write gates without mixing match mHC, and so does unconstrained mixing with fixed gates.
- **He et al., [cmHC, arXiv 2611.27193](https://arxiv.org/abs/2611.27193)** (20 November): under-mixed matrices leave nearly independent streams, and over-mixed ones make the streams indistinguishable.
- **Agarwal et al., [arXiv 2611.24567](https://arxiv.org/abs/2611.24567)** (18 November): giving streams different training objectives makes them specialize.
- **Zhao, [arXiv 2611.21655](https://arxiv.org/abs/2611.21655)** (27 October): steering spread over depth by AttnRes-style weights, on 0.6B and 0.8B models.

### Elsewhere at Goodfire, Anthropic and OpenAI

- **Shilov et al. (Goodfire), [*Discovering Neuron Communities*](https://www.goodfire.com/research/neuron-communities)** (17 November; arXiv 2611.23112): thousands of small neuron groups in Llama-3.1-8B that are necessary and sufficient for tasks such as agreement and copying. [Reported: index summary]
- **Lee et al. (Goodfire), [*Interpreting Inkling 2 Mini*](https://www.goodfire.com/research/interpreting-inkling-2-mini)** (20 November): input decomposition across blocks and loops of a looped model. [Reported: index summary]
- **Shone and Dunlap (Anthropic Fellows), [part 2](https://alignment.anthropic.com/2026/neuron-basis-applications/)** (November): neurons chosen from readouts used for detection, steering and model diffing. [Reported: index summary]
- **OpenAI**, *Training activation classifiers for safety and alignment* (2 November) and *What affects chain-of-thought monitorability across the model lifecycle?* (10 November). [Reported: titles on the [index](https://alignment.openai.com/)]
- **Transluce**: no interpretability report after October on its front page. [Confirmed]

---

## C. New work on the four theses

### Thesis 1: polysemy against homonymy

**Shone and Dunlap (Anthropic Fellows), [*Returning to the neuron basis for interpretability, part 1*](https://alignment.anthropic.com/2026/neuron-basis-theory/)** (23 November). Read: main text and discussion; appendices not read. Scale: Llama-3.1-8B-Instruct, Qwen3-8B, Qwen3-14B, OLMo-3-32B.

*The taxonomy.* A neuron is classified by what it adds to the residual stream as well as by when it fires. A neuron "adds" a concept only if zeroing it lowers the probability of that concept's words. [Confirmed]
- *Type 1* fires on unrelated subjects and adds one concept in all of them.
- *Type 2* adds unrelated concepts with its two signs.
- *Type 3* adds two unrelated concepts with one sign.

*Results.* Type 3 is at most about 1 percent of signed directions with a measurable effect, in random samples of middle-layer neurons. A screen of all middle-layer neurons found 35, such as a Llama neuron that adds both Elon Musk and protein translation, and a Qwen3-8B neuron that adds Singapore and the Flutter framework. [Confirmed]

*The lead example.* One Llama neuron adds "John" for the password cracker John the Ripper and for the author of the fourth Gospel. The post counts that as one concept. [Confirmed] By the lexicographer's test it is homonymy: two unrelated referents that share a word form. So "one concept" here means one output token family, and a neuron can be clean by this count and homonymous by thesis 1's. [Inferred]

*Fixed basis.* A neuron's output vector, added at another layer, still raises its concept more than a random direction at 90 to 98 percent of concept-layer pairs before the last tenth of depth. [Confirmed]

*Weak activations.* The post proposes that a weak activation adds "a smaller amount of the same concept". Zsoldos's result (A.4) is a direct challenge to that. [Confirmed for the proposal; Inferred for the conflict]

*Limits.* The readout is the Jacobian lens. A blind judge rated a readout as related to the neuron's top passages in 73, 31 and 19 percent of ratings at high, middle and low readability, against 4 to 6 percent for controls. The neurons with the least readable outputs tend to align with the queries of later attention heads.

**Goodfire's "modes"** (A.1) are the second new vocabulary. The paper cites the psychology of categories for the point that relatedness depends on the interpreter: Murphy and Medin (1985), Barsalou's goal-derived categories (1983), and a 2026 paper by Klindt and others that compares neuron labelling to the *Connections* word game. It then declines to rest anything on relatedness: "considering semantic similarity of the texts that activate them as a secondary question". [Confirmed]

**Bykov et al., [PFAD, arXiv 2612.12690](https://arxiv.org/abs/2612.12690)** (8 December) fits a mixture of affine models to a feature's responses over a whole dataset, so as to catch patterns with moderate responses. Vision models. [Reported: abstract]

### Thesis 2: the training regime decides

- **Zhou and Klindt §9.1** (A.2) is the direct evidence: weight decay turns 3 of 10 axis-aligned runs into 10 of 10.
- **Scale may cut the other way.** InnerAtom's one-job share falls with model size and its neurons-per-token count rises (A.4). Cammarata's essay argues that scale helps. Shabalin and Piotrowski find that the share of transcoder features that copy neurons rises with size. The three measure different things. [Inferred]
- **Fel et al. (Goodfire), [*Shaping and Monitoring Models Through Their Internal Representations*](https://www.goodfire.com/research/mechanistic-shaping)** (5 November; arXiv 2611.07071) penalizes reliance on, or expression of, a concept found by interpretability during training. Training against a probe can relocate or re-encode the concept. In their experiments "the concept remained monitorable after shaping, though it often required a retrained probe". [Reported: first quarter of the post read; paper not read]
- **Mack, [*Towards Scalable Weight-Sparse Models*](https://www.lesswrong.com/posts/vhtTJ6XqwqzaKsFEj/towards-scalable-weight-sparse-models)** (19 December) trains models that are sparse by construction, with over a million features per layer, and finds smaller circuits than Gao et al.'s weight-sparse transformers, though "often not fully faithful". [Confirmed: introduction read]
- **Das et al., [arXiv 2612.00222](https://arxiv.org/abs/2612.00222)** (30 November): the reported fall of superposition under adversarial training is partly an artifact of weight scale; a weight penalty that shrinks the weights as much does as well on their registered score. Toy model. [Reported: abstract]
- A commenter proposed testing whether Cammarata's growth account depends on the optimizer. No result was posted. [Confirmed]

### The facts crux (the dossier's A.3, thesis 2)

**Pearce and Batson (Anthropic), [birth years](https://transformer-circuits.pub/2026/birthyears/index.html)** (18 December). Read: whole text; the figures are interactive and were read only through captions. Scale: Nemotron 3 Ultra, a 550B mixture of experts; 768,474 people whose birth year the model completes correctly.

*Why birth years.* The exact year "isn't tightly correlated with other attributes of a person". That is the arbitrary binding the dossier asked for. [Confirmed]

*Method.* Zero all routed experts in layers 34 to 42 on every token, leaving the shared expert alone. Add neurons back in order of activation until 80 percent of the damage to the last digit's log odds is undone. [Confirmed]

*Results.* [Confirmed]
- For about half of very famous people (100 or more Wikipedia pages), one neuron suffices. That neuron is readable: its top texts mention the person and it writes the year.
- For obscure people the top neuron points at the right year 4 percent of the time. Dozens or hundreds of neurons are needed. In the worked example the top 200 sum to the right year and undo 93 percent of the damage.
- A single neuron is almost never necessary: ablating a famous person's top neuron changes the predicted year 1 percent of the time.
- Across fact types, obscure subjects need about ten times as many neurons as famous ones.
- The apparent meaning of an obscure person's top neuron comes mostly from the router. One neuron's top names are almost all Greek because its expert selects Greek people; the neuron itself fires on 9 percent of them and loosely selects names by first letter.
- The authors' hypothesis: experts sort by job or nationality, neurons by spelling, and the model in effect hashes each person over many neurons.

*Their conclusion.* "One couldn't reason about obscure people's birth years from text descriptions of each neuron's firing patterns and outputs." The case "can be viewed as a case of computation in superposition", and "there may be an irreducible limit to how much of a model we can understand one neuron at a time".

**Shone and Dunlap, finding 3** (above), on 18 facts in Llama-3.1-8B: removing a fact takes 44 to 273 neurons for 15 of them, because several paths reach the answer. Removing only the neurons that write the answer leaves it on top for 15 of 18. The neurons involved "generally represent concepts related to that fact". After removal the model gives another plausible answer. [Confirmed]

The two results differ on the long tail. The Fellows post picks well-known subjects and finds distributed, readable storage. The birth-year post starts from everything the model knows and finds that most of it is not readable neuron by neuron. [Inferred]

### Thesis 3: mapping is not certifying

- **Lindsey (Anthropic), [*Interpretability team priorities update*](https://transformer-circuits.pub/2026/priorities-update/index.html)** (3 December). Read in full. "Global mechanistic understanding has proven difficult", for three stated reasons: interference weights, attribution to sampled tokens, and "the multiplicity of mechanisms involved in most behaviors". "Behavior-specific mechanistic localization" is "much more immediately tractable". White-box monitors run in production and are "not yet reliable enough to serve as a primary line of defense". The team now studies "the model's native components, such as neurons and attention heads", not replacement models. [Confirmed]
- **Pearce and Batson** make the coverage point by design: "we start from a behavior and go looking for neurons instead of starting from an interpretable neuron". Starting from the facts the model knows "helps avoid streetlight effects". [Confirmed]
- **Gao** (8 December) asks for "conceptual research on what numbers to make go up for ambitious interpretability", work that "consists of trying to understand what it even means to understand things". [Confirmed]
- **Goodfire's own evaluations** are all conditional on the strong band: detection from the 97th percentile, simulation from the 99.9th. [Confirmed]
- **Liu et al., [CircuitPERTURB, arXiv 2612.20402](https://arxiv.org/abs/2612.20402)** (13 December) certifies a circuit claim over every traffic mix that request logs allow, or abstains. On random and single-task mixes, activation and attribution patching name the wrong component in 16 to 75 percent of cases. [Reported: abstract]

### Thesis 4: a feature is a subspace that survives retraining

**Shabalin and Piotrowski, [*Many Transcoder Features Are Neurons in Disguise*](https://arxiv.org/abs/2610.24521)** (17 October; NeurIPS InterpScience workshop). *Missed earlier.* Read: Sections 1 to 3.7, 4, 5 and 6 of the PDF; appendices not read. Scale: 13 open transcoders on dense Gemma, Qwen and Llama models from 1B to 27B.
- A *neuron feature* is a transcoder feature whose encoder and decoder both align with one MLP neuron (cosine above 0.6 or 0.7). [Confirmed]
- In the Gemma family, neuron features rise from 5.9 to 37.1 percent of the late-layer dictionary between 1B and 27B, and from 57.9 to 82.8 percent of feature activations. [Confirmed]
- **Across seeds.** The authors train pairs of transcoders that differ only in seed and match features by encoder and decoder cosine above 0.7. A shared feature is more than 50 percent likely to be a neuron feature in most configurations. A dictionary of a million features found about 22 thousand stable ones, against 20,480 sign-split neurons in the layer (Gemma 3 4B, layer 22). [Confirmed]
- The transcoder's Jacobian aligns with the MLP's at about 0.3. The neuron features alone reach the same figure, and the rest reach about 0.05. [Confirmed]
- In TopK transcoders the other features "stay close to their random initialization" (median cosine 0.48). [Confirmed]
- Neurons fail on bigrams. A dictionary feature fires on its target bigram for 75.6 percent of 1,500 bigrams, and neurons for close to none. In Gemma 4 26B-A4B, an MoE, neurons match 20.1 percent. [Confirmed]
- *Limits.* Dense models, one layer for the seed study, first-order faithfulness only. JumpReLU transcoders have "a substantial amount" of features that recur across seeds without being neuron features, and the paper does not characterize them. [Confirmed]

This is stability of a dictionary across seeds on one fixed network. Thesis 4 concerns retraining the network. The result says which features of a description are not artifacts of the describing tool. [Inferred]

**Other items.**
- **Goodfire's fine-tune under the mask** trains all weights for 100M tokens. The authors report that the most-changed neurons "retained their meanings" and kept the same number of modes. No numbers are given. [Confirmed as a claim]
- **A basis inherited through initialization.** Goodfire suspects Qwen3-32B was initialized by copying layers of Qwen3-14B, "since many neurons align semantically 24 layers apart", and reads the Tornado association as surviving the copy. [Confirmed as a stated suspicion] That would be a neuron basis fixed by history and kept through further training. [Inferred]
- **Zhou and Klindt §5.4** (A.2): interpretable units recur across models.
- **Murphy and Brostow, [arXiv 2611.33304](https://arxiv.org/abs/2611.33304)** (24 November): the Jacobian-lens spaces of language and vision models "agree approximately up to a rotation". [Reported: abstract]
- **Hu et al., [*Representational Atoms*, arXiv 2611.14168](https://arxiv.org/abs/2611.14168)** (10 November) define fundamental representational units by fidelity and stability, and report that the more stable units are more monosemantic. [Reported: abstract]
- **Cross-seed SAE work**, all [Reported: abstracts]: [Lim et al., arXiv 2611.33182](https://arxiv.org/abs/2611.33182) (25 October) predict a feature's cross-seed stability from one run, with neighbour crowding as the best predictor; [Suvorikova et al., arXiv 2611.05655](https://arxiv.org/abs/2611.05655) (3 November) give an optimal-transport test for when two latents are the same feature; [Li, arXiv 2611.34637](https://arxiv.org/abs/2611.34637) (25 November) shows that features matched by direction across seeds can differ in the effect of ablating them (vision encoders).
- **Thasarathan et al., [*Cross-Model Circuit Discovery*, arXiv 2612.06811](https://arxiv.org/abs/2612.06811)** (4 December): a few hundred shared features per class recover most of the circuit accuracy across pairs of vision models. [Reported: abstract]
- **A counter-result.** [Koehler, arXiv 2612.31026](https://arxiv.org/abs/2612.31026) (18 December) marks chimneys from outside the model in an image generator, FLUX.2. No neuron exceeds its threshold at half of 503 marked chimneys. Half of the block's shift lies on 65 of 18,432 neurons, against 223 for a random direction, and the rest thins out over the block. [Reported: abstract; single author]

---

## D. Model releases since 26 October

- **Kimi K3.1 Pro** ([weights](https://huggingface.co/moonshotai/Kimi-K3.1-Pro), 2 November). Post-trained from K3. The config adds a `dsa_config` on the 24 layers that were full attention: `index_topk: 2048`, 32 index heads of dimension 128, `index_rope_dim: 0`. The card says: "Compared with Kimi K3, we replace the full-attention Gated MLA layers with Gated DeepSeek Sparse Attention (Gated DSA) layers". The 69 KDA layers, `attn_res_block_size: 12`, 896 experts and 16 per token are unchanged. [Confirmed: config diffed against K3's; card read] Whether the sparse layers keep MLA's shared latent underneath was not checked in code. This settles the architecture dossier's question about pinning Kimi: the successor changes the attention type.
- **Qwen4-35B-A3B** ([weights](https://huggingface.co/Qwen/Qwen4-35B-A3B), 3 December). The config has `hc_count: 4` and `hc_lowrank: 256`, 30 linear-attention and 10 attention layers of 40, an indexer with budget 2048, and an n-gram embedding read at layer 2. The card gives "35B with 3B activated, plus 20B n-gram embedding and 2B MTP" and the layout "10 × (3 × (Gated DeltaNet → MoE) → 1 × (Qwen Sparse Attention → MoE))". The card does not mention the four streams; they are in the config only. The card names **Qwen4-Max** as the flagship, by API. [Confirmed: config and card]
- **DeepSeek-V4.1-Flash-1214** ([card](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214), 12 December). The config is identical to the 1017 release, key for key. The card reports parallel tool calling. [Confirmed]
- **AliceAI-Foundation-80B-A3B-Base** (Yandex, [arXiv 2611.34529](https://arxiv.org/abs/2611.34529), 25 November): KDA with full attention, Attention Residuals, trained with Muon, Apache 2.0. A second open adopter of K3's stack, at a size where experiments are affordable. [Reported: abstract]
- **MiniMax M4** appears as a column in DeepSeek's comparison table. No repository under MiniMaxAI was found. [Reported]
- **GLM and MiMo:** no language-model repository newer than 1 October in the 25 most recent listings of zai-org and XiaomiMiMo. [Confirmed for the listings]

---

## E. Follow-up reads (21 December, second pass)

Two sources the first pass left unread. This section supersedes the abstract-level entry for Dubovikov et al. in Section B.

### E.1 Dubovikov, Takáč and Lahlou on hybrid memory

**[*How Hybrid Language Models Use Attention and Recurrent State for In-Context Memory*](https://arxiv.org/abs/2612.28608)**, arXiv 2612.28608, v1, 17 December 2026. Authors at MBZUAI. Read: the main text in full; in the appendices, Tables 17 to 20 with their text, the long-context tests of Appendix F and the failed hypotheses of Appendix G. Appendices A, B, D, E and H were not read.

**Design.** A hybrid has three memories: the KV cache of the softmax layers, the recurrent state *S* of each linear-attention layer, and the *conv window* *C*, the last three inputs to a width-4 causal convolution. The paper intervenes on each separately. [Confirmed]
- *Real-context patch*: run a parallel pass on a neutral or donor source and overwrite *S*, *C* or both in every linear-attention layer.
- *Attention masking*: block later tokens from attending to the source in every softmax layer.
- *Zeroing*, "following Afendulev et al. (2026)": zero *S* and *C* together, or either alone.
- *Dropping the KV cache*, also following Afendulev et al.: mask all prefilled positions and restart query positions at 0.
- *Random control*: Gaussian noise with the same Frobenius norm per head as the patch it controls.

**Scale, by experiment.** [Confirmed]
- *Factual recall under masking* (Section 4): five series of 1.3B research models (Gated DeltaNet, DeltaNet, GLA, HGRN2, RetNet), each with 0, 1, 2, 4 or 8 softmax layers of 24, trained on 100B tokens. Two draws of 32 counterfactual facts; filler of 128, 512 or 1,024 tokens. The linear probe covers two of the five series.
- *Routing shares by logit margin* (Section 5): five checkpoints, Qwen3.5-4B-Base, Qwen3.5-4B, Qwen3.5-9B, Olmo-Hybrid-7B and Olmo-Hybrid-SFT. Here *S* and *C* are always patched together.
- *Generation with S and C separated* (Section 5): the three instruction-tuned checkpoints only. 60 language items and 48 dictionary items per draw, two draws.
- *Long contexts* (Section 5.1): Qwen3.5-4B at 8K tokens; Qwen3.5-9B, Qwen3.5-27B, Qwen3.6-27B, Qwen3.8-27B and the MoE Qwen3.6-35B-A3B at 30K. Main rows pool 288 prompts; Qwen3.8-27B has two single draws.
- No Kimi model, no KDA layer, no Mamba hybrid in the open-weight experiments. Qwen3.8 appears only in the long-context test.

**The numbers behind each abstract claim.** [Confirmed]
- *Recall from the state falls as softmax layers are added.* With attention to the fact masked, the effect of a donor state on the answer margin, net of the random control and relative to the pure linear-attention model, "falls below our 0.50 threshold after just two softmax layers and drops to 0.05–0.15" at eight of 24. This holds in all five series and both draws.
- *Weakened, not erased.* At eight softmax layers a probe on the summed linear-attention outputs still recovers the answer: 1.00 of the pure-model level in DeltaNet and 0.55 to 0.83 in Gated DeltaNet. The answer component's raw norm falls to 0.15 to 0.39 while the final residual stream grows 1.6 to 1.8 times, so its contribution to the logits falls to 0.08 to 0.19.
- *Not repaired.* Real-context state patches "decay passively rather than being actively repaired in the state": excess correction lies between −0.13 and +0.06, where −1 is full repair.
- *Topic survives where facts do not.* State patches keep 0.64 to 1.30 of the pure-model topic effect against 0.05 to 0.62 for facts (three series; reported "descriptively without a formal verdict").
- *Copied content rides attention.* For a copied fact or format, masking attention removes 0.57 to 0.95 of the effect and a joint *S*+*C* patch at most 0.23, in all five checkpoints.
- *Passage language rides the buffers.* A joint patch removes 0.82 to 0.98; masking removes at most 0.21.
- *Instructed language rides S, not C.* A donor *S* switches 0.92 to 1.00 of generations to the donor's language. A donor *C* switches none. A placebo state from the same instruction keeps the language at 0.98 to 1.02.
- *Naming is not continuing.* Asked which language a sentence is in, "all three Qwen3.5 checkpoints rely on attention: these models use the recurrent buffers to continue in a language, but use softmax attention to name it".
- *Long contexts.* Rebuilding the state from the last 5 percent of the prompt leaves language retention at 0.27 (Qwen3.5-4B), 0.40 (Qwen3.5-9B) and 0.20 (Qwen3.6-35B-A3B). Replaying the system message as well restores it to 1.01 or 1.02. The 27B models keep it: 1.00 (Qwen3.5-27B), 0.99 (Qwen3.6-27B), 0.92 and 0.86 (Qwen3.8-27B).

**What it says about zeroing.** Three separate statements. [Confirmed]
1. *Joint zeroing understates the KV cache.* On dictionary retrieval, every real-context patch of *S*, *C* or both retains 0.98 to 1.00, and so does zeroing *S* alone or *C* alone. Zeroing both retains 0.92 and 0.94 in Qwen3.5-4B, 0.79 and 0.69 in Qwen3.5-9B, and 0.56 and 0.62 in Olmo-Hybrid-SFT. The authors: zeroing *S* and *C* together introduces "out-of-distribution degradation that understates what the KV cache retains alone".
2. *For instructed language at 4B to 9B, zeroing agrees with a real patch.* Zeroing both gives retention 0.00, 0.20 and 0.03, and 0.00 in the three models; a neutral real patch gives 0.00, 0.15 and 0.18, and 0.00. The paper says this is "confirming Afendulev et al. (2026) while excluding the conv window as the carrier".
3. *Zeroing and real patches disagree elsewhere.* In Olmo-Hybrid-SFT, zeroing *C* alone removes most of the persona and a donor *C* leaves it intact, "another case where zeroing and real-context patching disagree". In the 27B models, zeroing removes the instructed language (retention 0.00 to 0.04) and a state rebuilt without the instruction keeps it.

The paper's own summary of the prior work: both earlier studies "treat the recurrent state and conv window as a single unit, omit norm-matched random controls for whole-state patches, and isolate the KV cache by zeroing both recurrent buffers, an intervention that can push states out of distribution".

**Noise is not a neutral control either.** Norm-matched Gaussian noise gives empty replies on 58 to 83 percent of prompts in Qwen3.5-4B and 95 to 100 percent in Qwen3.5-9B, against none for real patches. In Olmo-Hybrid-SFT the same noise shifts the output about 70 times less than the real swap. The fragility sits in value directions outside each head's dominant subspace, in the lowest third of the linear-attention layers. [Confirmed]

**Persona.** In Olmo-Hybrid-SFT both judges see the persona removed by zeroing or a neutral patch. In Qwen3.5-4B and 9B the two judges disagree on how much survives joint zeroing: 0.37 to 0.44 under Llama-3.1-8B-Instruct and 0.83 to 0.95 under Gemma-2-9B-it. The authors "make no claim about which system controls persona there". With the KV cache dropped, persona retention in Qwen3.5-4B is 0.00 to 0.04 under one judge and 0.15 to 0.25 under the other. Both judges agree that a donor state installs the donor's persona and that the conv window does not carry it. [Confirmed]

**The 27B models.** A donor state switches the language in 0.41 (Qwen3.5-27B) and 0.31 (Qwen3.6-27B) of replies, against 0.95 to 1.00 in the smaller models and the 35B MoE. Blocking attention from the question and answer to the system message removed the instructed language from all 33 replies per model. That check has no control mask. The authors leave open whether both routes are needed. [Confirmed]

**Limits.** Two open-weight families. Single training runs, so intervals reflect prompts and not seeds. In the 1.3B series the softmax count, layer placement and linear-layer count vary together. Synthetic prompts and one Wikipedia pool. Three of twelve conversation settings passed the baseline criterion. Appendix G lists eight hypotheses that failed. [Confirmed]

**What this means for Addendum B.1.** B.1 reports four results from Afendulev et al. on Qwen3.5-4B, and their extension to Kimi-Linear-48B. Its second result joins language and persona, which come apart here, so the list below has six items. All reasoning below is [Inferred] from the confirmed numbers above.

1. *Exact retrieval lives in the KV cache (0.89 kv-only, 0.00 rec-only).* **Survives, and the direction is stronger than B.1 says.** Dropping the cache gives 0.00 in all three models here, and no real-context patch of the recurrent buffers moves retrieval. The kv-only figure is a lower bound, because it was obtained by joint zeroing. For Qwen3.5-4B the bias is small (0.92 to 0.94 here, 0.89 there). For other models it can be large (0.56 to 0.62 in Olmo-Hybrid-SFT), so a weak kv-only retrieval score in B.1's source does not show that the state contributes.
2. *Output language follows the recurrent state (0.70 rec-only, 0.01 kv-only).* **Survives at 4B and 9B, and is sharpened.** A neutral real patch removes the language as fully as zeroing does, a placebo state keeps it, and the carrier is *S* and not the conv window. **In doubt at 27B.** B.1's Qwen3.5-27B figure comes from zeroing, and here a zeroed state and a rebuilt state that never saw the instruction give opposite answers. At that size the instruction can be recovered without the state written when it was read, and a donor state wins in a minority of replies.
3. *Persona follows the recurrent state (0.49 against 0.14).* **In doubt for Qwen3.5.** With both buffers zeroed, which is B.1's kv-only condition, the two judges find 0.37 to 0.44 and 0.83 to 0.95 of the persona surviving, against B.1's kv-only 0.14. They disagree by a factor of two, and the authors decline to attribute. It holds for Olmo-Hybrid-SFT, which B.1 does not report. A discrepancy, checked by the coordinating session against the downloaded PDF of Afendulev et al.: their table gives kv-only persona 0.14 [0.12, 0.16] for Qwen3.5-4B and 0.06 for Qwen3.5-9B, so the dossier's 0.14 is right, and this paper's "0.20/0.11 kv-only rates of Afendulev et al. 2026" does not match the version read. [Confirmed for both numbers; the cause, perhaps another version, is unknown]
4. *In the swap, the value comes from the KV source and the language from the recurrent source.* **Survives. This is the best-supported of the four.** It is replicated here with real donor states and no zeroing: a donor *S* switches the language in 0.92 to 1.00 of replies while retrieval stays at 1.00 on the host's value and "never injects the donor value".
5. *KV-only models report the instruction and do not act on it.* **Not retested; consistent.** The finding that Qwen3.5 names a language through attention and continues in it through the buffers supports the mechanism on a different task (a passage's language, not an instruction). The "does not act" half rests on a zeroed state, which is sound at 4B and 9B by item 2 and untested above that.
6. *The same dissociation in Kimi-Linear-48B.* **Unaffected and still unverified.** Nothing here touches KDA, Kimi or the Mamba hybrids. B.1's point estimates for them rest on zeroing alone.

Two further points for the dossier. Section 4 gives controlled support for B.1's claim that "the routing of retrieval through the cache is learned": the fact is still decodable from the linear-attention outputs and is outweighed, not missing. And the passive-decay check agrees with the dossier's derivation that a state perturbation is not repaired inside a delta-rule layer. [Inferred]

### E.2 Arora, Wu, Steinhardt and Schwettmann on neuron circuits

**[*Language Model Circuits Are Sparse in the Neuron Basis*](https://arxiv.org/abs/2601.22594)**, arXiv 2601.22594, v1 30 January 2026, v2 11 June 2026; ICML 2026 spotlight. Authors at Transluce and Stanford. Read: the main text in full; Appendices C, D, E and G; the prose of Appendix H. Appendices A, B and F and the neuron tables of H were not read.

**The claim.** "For the first time, we empirically show that MLP neurons are as sparse a feature basis as SAEs." Circuits found in the neuron basis are "equally sparse and faithful as those obtained from SAE features". Two changes close the gap. [Confirmed]
1. *Use the MLP's hidden activations, not its outputs.* The pre-down-projection activations "are a privileged basis", "due to the element-wise nonlinearity". Earlier baselines used the post-projection outputs.
2. *Use RelP for attribution, not Integrated Gradients.* RelP takes one backward pass through a replacement model in which the nonlinearities are linearized: the RMSNorm denominator, the SiLU gate and the attention pattern are frozen. The forward pass is the original model's, and "our final evaluations are performed on the original model".

**Models and scale.** All dense. Llama 3.1 8B (base for the benchmark, Instruct for case studies) with the 8x Llama Scope SAEs; Gemma-2-2B and Gemma-2-9B with Gemma Scope SAEs in an appendix. [Confirmed]

**Method.** The benchmark is subject-verb agreement from Marks et al. (2025): four templated tasks, 300 training pairs and 40 held-out pairs each. A circuit is the top-*k* nodes by attribution. *Faithfulness* is the share of the logit difference kept when everything outside the circuit is mean-ablated. *Completeness* is the share kept when the circuit itself is ablated; a perfect circuit scores 1 and 0. [Confirmed]

**Numbers.** [Confirmed, with one caveat on exponents]
- MLP activations give circuits smaller than MLP outputs "by a factor of 100×", on Llama and again on Gemma-2-2B.
- With Integrated Gradients, "we still find neurons to be somewhat less sparse than SAE features".
- With RelP, "performance reaches near-perfect faithfulness and completeness with only ∼ 200 neurons". The abstract gives the size as about 10² neurons; the extracted text flattens the exponent.
- RelP uses one backward pass against ten for IG.
- For edges, RelP with stop-gradients on intermediate MLPs reaches "over 80% faithfulness" with about 10⁵ edges, from a candidate set built on the top 10³ neurons (exponents again flattened in my extraction).
- The same ordering holds without counterfactual pairs, and with zero ablation.
- On the Mechanistic Interpretability Benchmark, at the grain of heads and MLPs, RelP is best on three tasks and second on two.

**Case study.** The two-hop question "What is the capital of the state containing Dallas?", on 50 such questions. Tracing one prompt gives 257 neurons above threshold. The authors "manually identified a subset of 23 neurons with particularly meaningful descriptions", which fall into six groups matching the categories Lindsey et al. (2025) found with cross-layer transcoders in a different model. Steering each group changes the output as its label predicts, except the "state" group. One neuron, whose description is "the phrase 'is' when referring to state capitals", "can be steered to flip the top output from the capital to the state in a majority of examples". Twelve always-active neurons were removed by hand before analysis. Descriptions come from an earlier automatic labelling of Llama neurons (Choi et al., 2024). [Confirmed]

Three more case studies are in the appendix. Addition: neurons for each value of the sum modulo 10, whose automatic descriptions "do not indicate their mod-10 role". Antonyms in nine languages: "hundreds of neurons strongly encoding language information" and no single antonym neuron. User modelling, which the authors call "relatively contrived". [Confirmed: prose skimmed]

**Limits the paper states.** "There are still too many neurons in a reasonably comprehensive circuit for a human being to easily interpret." The implementation is slow. [Confirmed]

**Limits it does not state.** [Inferred]
- The quantitative claim rests on four templated agreement tasks with 40 test pairs each.
- The comparison is with SAEs on MLP outputs, attention outputs and the residual stream. Transcoders and cross-layer transcoders are matched only by replicating their case studies.
- "Sparse" means few neurons per behaviour. The paper says nothing on whether a neuron's weak activations matter or on how many jobs a neuron has.
- Readability is shown for 23 hand-picked neurons of 257.
- No mixture of experts, no hybrid, nothing above 9B.

**A hypothesis relevant to thesis 2.** "One explanation for why the MLP activations are sparse is that sparsity is a desirable property in Transformer MLPs which is being selected for by architectural changes." The paper names gated MLPs and mixture-of-experts routing. It offers no test. [Confirmed as stated]

**How the later sources use it.**
- **Goodfire's companion paper** cites it as "the foundational work of Arora & Wu (2025)", through the Transluce page and not the arXiv paper, and takes three things: the sparsification experiments are "inspired by" it, the circuit appendix uses RelP "with some modifications", and the conclusion says "Alongside Arora & Wu (2025), we find that sparse but strong activations are responsible for the majority of a neuron's causal effect". [Confirmed in Goodfire's text] The arXiv paper makes no claim about activation strength in the parts I read. Either the Transluce page says more, or Goodfire credits it with a finding that is Goodfire's own. The page was not read. [Inferred]
- **Shabalin and Piotrowski** state it with its hedge: neurons recover circuits "(in some settings)" as sparse and faithful as learned features. They build their neuron attribution graphs with RelP and name it as the closest prior work. [Confirmed]
- **The Anthropic Fellows post** describes it accurately: it finds "small, readable neuron circuits for two-hop questions" and tests them "by steering hand-picked groups of neurons". [Confirmed]
- **InnerAtom** calls it "foundational work" showing "that circuits built from neurons can be both sparse and faithful". Cammarata's essay links it. Mack's weight-sparse post cites it for approximating a dense model with something sparser. [Confirmed]

**What the essay can take from it.** The result that started the neuron revival is narrower than its reputation: a rotation-sensitive basis plus a better attribution method gives small circuits on a grammar benchmark in dense models up to 9B. The 100-fold gap between activations and outputs is a clean instance of the essay's test case: the same layer has a privileged basis on one side of the down projection and none on the other, and the elementwise nonlinearity is what breaks the symmetry. [Inferred]

---

## Consequences for the dossier

All reasoning in this section is [Inferred].

**Finding 1 and Part 1.1 (what exists on the seven).** Add probes on K3.1 Pro, Jacobian-lens work on V4-Flash, and DeepSeek V4 in Anthropic's cross-model figure. There is still no SAE, transcoder or attribution study on any of the seven, and the K3 neuron graph is still a single hand-picked slice with no method. The companion paper did not cover K3.

**Finding 3 (stream conventions under mHC and AttnRes).** Stands, still unaddressed. The K3.1 monitors disclose no convention.

**Finding 5 (MoE).** Three additions.
- The shared expert is causally disproportionate. Results on routed neurons do not transfer to it, and every one of the seven with a shared expert inherits the question.
- Part of the selectivity of expert neurons belongs to the router. InnerAtom reproduces it with k-means, and Anthropic's Greek-names neuron shows it in one case. This qualifies the dossier's "expert-level units look more interpretable than dense neurons".
- Goodfire's convention (activation times router weight; routing frozen) is a second instance of treating dispatch as given. The dispatch discontinuity is still unexamined.

**Finding 6 (attention variants).** Out of date for the Kimi flagship. "MLA keeps an explicit softmax per head, so attention-pattern analysis transfers" describes K3 and not K3.1 Pro. "Whether induction and retrieval heads survive top-k conversion is untested" now applies to a model that was converted after training, which makes K3 against K3.1 Pro a natural experiment.

**Finding 7 and Addendum B.1 (recurrent state).** Dubovikov et al. has now been read in full (E.1), and B.1 needs revising in four ways.
- *Keep the split, and rest it on the swap.* Retrieval in the cache and instructed language in the state both survive finer interventions at 4B and 9B. The swap result is replicated with real donor states and no zeroing, so it is the result to cite.
- *Treat every kv-only number as a lower bound.* Joint zeroing of the state and the conv window degrades retrieval that real patches leave intact, by up to 44 points in one model.
- *Withdraw persona for Qwen3.5.* Two judges disagree on it and the authors decline to attribute it. B.1's sentence that the state "carries standing settings of the generation" should name output language and leave persona open.
- *Limit the claim by size.* At 27B the instructed language survives a state rebuilt without the instruction, and attention to the system message appears necessary. The 35B MoE behaves like the small models. So "the state carries the instruction" holds for Qwen3.5-4B, Qwen3.5-9B and Qwen3.6-35B-A3B, and is open for the 27B models, including Qwen3.8-27B.

The carrier is the recurrent state proper and not the conv window, which B.1's source could not separate. Nothing in the paper tests KDA, so B.1's line on Kimi-Linear-48B stands as a point estimate obtained by zeroing. The design for open item 6 should use real-context patches and separate the two buffers.

**Part 1.6 (depth).** Small-scale work now treats mHC as a memory that needs explicit forgetting, which extends B.3's reading. Nothing new at V4 scale.

**Open item 4.** Unchanged: V4-Pro, V4.1-Flash and K3's pseudo-queries are uninspected.

**Open item 7.** Closed for the first two questions and for §9.1. The third question, how the K3 graph crosses KDA, AttnRes and dispatch, is still open, and the published method for Qwen3.6 suggests the answer is "along the residual stream at one position, with routing frozen".

**Addendum A.1.**
- "The audit method is not described" is out of date.
- The 4e:55 bullet should carry the 30 October revision.
- The 90 percent figure now needs three numbers beside it: 47 and 69 percent of poles in Qwen3.6-35B-A3B by Goodfire's own procedure, and 49 percent in Qwen3-32B by an independent, unreviewed audit.
- "Weak activations are 'surprisingly ablatable' (details to come)": the details came. They hold for routed neurons, with the shared expert untouched, before generated reasoning is measured.

**Addendum A.3, thesis 1.** Two rival vocabularies now exist, and neither is the linguistic one. Goodfire counts modes and treats relatedness as graded and secondary. The Fellows post counts concepts written per sign. The essay's distinction has a use both lack: the John neuron is one concept by the Fellows' count and a homonym by the lexicographer's. Goodfire's unimodal relatedness distribution is a caution: by that measure there is no gap between related and unrelated senses. The Colorado and Tornado neuron is the worked case of a motivated-looking neuron with one causally real accidental sense.

**Addendum A.3, thesis 2 (the facts crux).** The sharper test has been run, on birth years. The answer splits by fame: local and readable for famous subjects, a low-rank cloud for the rest. Each side of the exchange is right about one end. The umbrella-to-bee example now looks like the famous-subject case.

**Addendum A.3, thesis 3 (the regime decides).** §9.1 supports it more strongly than the dossier could say: the recipe ingredient is weight decay, and with it even a linear output aligns. Two cautions belong beside it. The result needs non-negative latents, and it collapses under signed ones. And the first independent scale trends run against "larger is cleaner".

**Addendum A.3, thesis 4 (mapping against certifying).** Now has primary sources on both sides. Anthropic's priorities update concedes that global decomposition is hard and that white-box monitors are not a primary defense. The birth-year post states the coverage argument in its design. Nanda's objection to the shared expert is the same point: a claim of sparsity that leaves out the most important neurons maps and does not certify.

**The essay's fourth thesis (survival under retraining).** The dossier has no entry for it. Shabalin and Piotrowski is the closest evidence, with the stated gap between reseeding a dictionary and retraining a network. Zhou and Klindt §5.4 and the layer-copy observation are smaller pieces.

**Addendum B.5.**
- "The companion paper has not appeared": out of date.
- The toy replication agrees with Goodfire, and it is a dense toy with no shared expert, so it does not touch the present dispute.
- The *Atoms* bullet should say that the 26-against-25 result is from a 124M bed and that the production models contribute rank promotions and six failed chains.

**Addendum B.8.** "Read *Atoms, Not Knowledge* before using it": done; it should not carry weight for the facts crux. "Read 2609.19101 in full": already done on 26 October.

**The seven as a frame.** Two of the seven now have successors that change what the dossier says about them (K3.1 Pro; Qwen4 as the open line after Qwen3.8). The essay should say which date its statements are pinned to.

---

## Not found or not read

**Looked for and not found.**
- A published inspection of V4-Pro or V4.1-Flash hyper-connection weights, or of K3's pseudo-queries beyond the existing audit.
- Per-token gate trajectories on K3 or Qwen3.8-2.4T.
- A state lens or Jacobian lens for GDN or KDA state.
- SAEs, transcoders or attribution graphs on any of the seven, or on K3.1 Pro, Qwen4, MiniMax M3.1-Flash or GLM-5.3-Flash.
- Interpretability of Single-Pass mHC or of Engram in V4.1-Flash beyond *Atoms*.
- A write-up of Gao's ablation numbers.
- Any reply by Cammarata to Gao, Nanda or InnerAtom. X was not searched.
- A response to Zhou and Klindt, or a v3.
- A NeurIPS 2026 mechanistic-interpretability workshop paper list. The search returned only the reproducibility track and the ICML workshop page.
- Google DeepMind's safety blog: the fetch was blocked.
- The model "Beam-501B-A23B" named in arXiv 2611.37857: not identified.

**Found and read only in part or not at all.**
- Abstract only: Lu et al., Cheng et al., Ma et al., Molinari and Bettineschi, the five mHC and AttnRes papers, Young, García-Carrasco et al., the AliceAI report, PFAD, *Representational Atoms*, the cross-seed SAE papers, *Cross-Model Circuit Discovery*, the J-space Platonic paper, CircuitPERTURB, Koehler, Das et al.
- Index line only: Anthropic Fellows part 2; Goodfire's neuron communities and Inkling posts; the two OpenAI posts; Anthropic's December circuits update.
- Part only: Shabalin and Piotrowski's appendices (60 pages), including the MoE appendix and the clustering of polysemantic neurons; the Fellows post's appendices; Goodfire's mechanistic-shaping post and its paper (2611.07071); Zsoldos's post and Zenodo paper; Shabalin's commentary; InnerAtom's two full papers.
- Figures: Goodfire's and Anthropic's interactive figures were read through captions and data tables only.
- Read in the second pass, with parts left out: Dubovikov et al. (2612.28608), Appendices A, B, D, E and H; Arora et al. (2601.22594), Appendices A, B and F and the neuron tables of Appendix H.
- Cited by the sources and not read: Klindt et al. (2026) on the *Connections* comparison; the Transluce page that Goodfire cites as "Arora & Wu (2025)" ([transluce.org/neuron-circuits](https://transluce.org/neuron-circuits)); Arora et al.'s follow-up on automatic description of attribution graphs (arXiv 2604.07615); Afendulev et al.'s persona figures, to settle the 0.14 against 0.20 discrepancy noted in E.1; Drori, *Weight-sparse circuits may be interpretable yet unfaithful*; the companion audit to *Atoms* (arXiv 2610.21553).
- Titles only, about the workspace result and bearing on the audit part of the dossier: Dehaene et al.'s commentary on Gurnee et al. (arXiv 2612.30393); *Entity J-Space Is an Output Interface* (2612.25419); *Can a Language Model Lose Its Global Workspace Without Changing Its Behavior?* (2612.15303); *Does the Workspace Do the Work?* (2611.26018); *A Bag of Concepts? Testing Role-Filler Binding in the Verbalizable Workspace* (2611.19176).
