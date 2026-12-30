# Outline: what a representation keeps

Status: outline, 29 Dec 2026. Nothing drafted. This replaces the interpretability outline written earlier the same day. The author judged that one a "handwavy postscript", with claims "borderline trivial", and proposed a continuation of *How Far the Data Reaches*, on understanding representations. The author's decisions:
- It is not called the interpretability essay. That essay keeps its own slot (plan in [future-post-ideas.md](../../future-post-ideas.md)).
- Polysemy and the seed test belong here, "to make the essay more substantial".
- The Platonic representation hypothesis is touched on, with little weight on the JEPA angle.

The rest is Claude's proposal and is **not confirmed**. Sections carry no word budget. Older evidence is cited as THESES ([litcheck](interpretability-theses-litcheck-2026-12-21.md)) and FRESH ([freshness check](interpretability-freshness-2026-12-21.md)).

## The essay in brief

**Question.** A trained network turns its input into one vector after another. What do these vectors keep of the input, and what settles that?

**Answer, in four parts.**
1. *The task* settles which distinctions must be kept. For a predictor these are the differences between pasts that matter to any future, and not only to the next token.
2. *Training* ties what a layer reads to what the rest of the network uses. With weight decay this is an exact identity at the end of training.
3. *Symmetry* settles the form. Where a layer can be rotated without changing the function, only a subspace is settled. Where it cannot, single neurons carry meaning.
4. *Room* settles what must share. When there is more to keep than there are neurons, features double up, and the question is which ones and why.

**Titles.** *What a Representation Keeps* (recommended). *What a Layer Reads*.

**Subtitle, first attempt.** "A network must keep whatever its later predictions will need. Training decides what each layer reads, symmetry decides whether single neurons mean anything, and lack of room decides what they share."

**Status of the claims.** The essay must keep these apart.

| Claim | Status |
|---|---|
| The identity for what a layer reads | Exact at a stationary point with L2 weight decay |
| Whole-matrix match between linear layers; per-neuron match for ReLU | Follows from the identity; the gradient-flow version is a theorem of Du, Hu and Lee. Fails under AdamW in our small test |
| Neural feature ansatz | Conjecture. Proved in special cases, with known counterexamples |
| Belief states in transformers | Theory predicts; confirmed on small sources, and in language models given such sources in the prompt |
| The smallest linear state is fixed up to a linear map | Linear algebra |
| Reward training mostly stops using distinctions and does not erase them | One paper, small sources |
| Word vectors, modular addition, grammar trees | Solved models, checked against training |
| Unrelated pairings scatter across seeds | Our pilot: they do, in one layer of a small network |
| Related pairings recur | Our pilot: more often than chance, but most scatter too |

## Sections

### 1. A bit worth remembering

Open on a source of bits that repeats one pattern: a random bit, another random bit, then their exclusive or. After the first bit the next one is a coin flip, whatever the first was. So for predicting the next token, a first bit of 0 and a first bit of 1 are the same. One step later the difference decides the answer. A good predictor keeps a distinction that its next prediction does not use.

This is the Random–Random–XOR process of Shai et al., so the opening example is also the first experiment.

### 2. What prediction needs

(Extended 30 Dec with the theory of partially observed decision problems, at the author's suggestion. The line of the section: *a state is what the past says about the future, and the task decides how much of it to keep.*)

**The belief.** Two pasts need to be told apart if they give different odds to some future. The optimal state is a *belief*: a probability for each hidden state of the source, updated with each token. In the theory of acting under partial observation, the belief is "a sufficient statistic for the past history" (Kaelbling, Littman and Cassandra 1998). Beliefs have a geometry. For a source with three hidden states they lie in a triangle, and the reachable ones can form a fractal.

**Why a linear form is natural.** Let the belief be a row vector $b$, and let $T_w$ be the matrix for passing through the hidden states while emitting the tokens $w$. The chance of $w$ is $b\,T_w\mathbf 1$, which is linear in $b$. So a network that holds the belief linearly can read off the chance of any future with one linear map. The value of acting has the same shape: each plan's value is linear in the belief, and the best value over a finite horizon is the largest of these (Smallwood and Sondik 1973, as told by Kaelbling et al.).
- Do not overclaim. This says the linear form is convenient, and does not prove that training finds it. The last layer needs logarithms of probabilities, which are not linear in $b$.

**Which belief?** Many different hidden mechanisms produce the same data, so "the probability of each hidden state" depends on whose mechanism we chose.
- Littman, Sutton and Singh (2001) drop the hidden states. Their state is a list of predictions: the odds of a few chosen futures, from which the odds of every other future follow linearly. They need no more predictions than the smallest hidden-state model has states.
- Put the odds of every future after every past into one table. The smallest linear state has as many coordinates as the table has rank (Singh, James and Rudary 2004). Any two smallest states differ by an invertible linear map, since both factor the same table. (Standard linear algebra; the one-line proof goes on the mathematics page. Riechers, Elliott and Shai say the same in passing: the geometry is "unique up to a linear transformation".)
- This is the point of section 4 in advance. The source settles a space and settles no axes. State it here and let section 4 pick it up.
- The table can have finite rank when no finite hidden-state model exists. Riechers, Elliott and Shai trained networks on such sources and report that the activations match the small linear state better than a finite classical approximation. They call these states "quantum" and "post-quantum". Explain the content without the label, or say plainly that no quantum physics is involved.

**What networks hold.**
- Shai et al. trained transformers on small sources and found the predicted fractal in the final layer with a linear map.
- For Random–Random–XOR, distances between the network's states follow distances between beliefs (R² = 0.95) far better than distances between next-token predictions (R² = 0.31).
- **Do not omit:** in that case no single layer holds the geometry. It appears only when the activations of all layers are taken together, and by the last layer it is gone. That is expected: the last layer needs only the next token.
- Balcells et al. (2026) prompted six open language models with output from 40 small sources the models had not been trained on. Beliefs could be read linearly from the activations, with peak R² between 0.83 and 0.99, and replacing the belief changed the predictions. The sources were chosen for low entropy and clear geometry, and the authors warn that linear regression can find structure that is not there.
- For recurrent networks, sufficiency for the future is a theorem. A transformer can reread the past, so for transformers it is a hypothesis.

**When the task is to act.** A predictor needs every distinction that bears on any future. An agent needs those that bear on its reward, and those it needs to keep its state up to date. In the opening example an agent paid only for guessing the two random bits gains nothing from remembering the first.

So does a language model forget when training turns from predicting to earning reward? Li et al., "Erased, Rerouted, or Rescaled?" (October 2026), test this where the belief is known exactly.
- Mostly it keeps the distinction and stops using it. What the reward ignores "is usually retained after its role in the policy changes".
- Training that stays anchored to the original model goes on using such distinctions where that model did. Without the anchor their use fades.
- "Genuine erasure appears only under persistent pressure such as prolonged weight decay". It hit the distinctions that matter only for later tokens. Distinctions visible in the next-token odds stayed decodable.
- **Say where the next token comes in.** Reward training has no next-token loss by default. With an anchor, the penalty for leaving the original model supplies one: the anchor is that model's own next-token distribution, so whatever shapes those odds stays in the objective. Without an anchor nothing in the objective asks for them. After supervised training with heavy decay they were still decodable (0.90 of the original), but hardly used (0.06) and with 0.002 of their former share of the variance. So they had nearly vanished in strength, and a probe could still find them. The parts of the paper we read do not explain why a probe finds these and not the others. Our guess, unchecked: recent tokens in the input still reveal them.
- **This hands over to section 3**, with care. Its identity is about how strongly a layer reads a direction, and says nothing about whether a probe can find it. The collapse in strength is what one would expect from it. The paper trained with AdamW, so the identity does not apply exactly.
- Limits: small synthetic sources and a one-step decision. The language-model part covers three pairs of released models from one family.

**Leave out:** planning algorithms, value iteration, complexity results. [*Which World Model?*](../which-world-model.md) meets belief states through another paper, and [*The Given and the Found*](../the-given-and-the-found.md) has MuZero's model, which keeps only what matters for reward, value and policy. Link both and do not repeat them.

### 3. What a layer reads

This section says exactly what "respected by the system's own parts" means for a network.

Let a layer compute $z=Wh$. The matrix $W^\top W$ says how strongly it *reads* each direction of $h$: a direction $v$ with $Wv=0$ is ignored. The matrix $WW^\top$ says how strongly it *writes* each direction of $z$.

**The identity.** At a stationary point of the loss with weight decay $\lambda$, the gradient of the loss cancels the decay, so $\lambda W=-\frac1n\sum_i g_ih_i^\top$ with $g_i=\partial\ell_i/\partial z_i$. Multiply by $W^\top$ on the left:
$$\lambda\,W^\top W=-\frac1n\sum_i\frac{\partial\ell_i}{\partial h_i}\,h_i^\top .$$
In words: a layer reads a direction exactly as strongly as the loss responds to the activations along it. A direction that nothing later uses is not read at all. Boix-Adserà et al. derive an identity of this kind from first-order optimality and call it the Features at Convergence Theorem.

**Two consequences for neighbours.** Multiply by $W^\top$ on the right instead, and the same formula gives $\lambda WW^\top=-\frac1n\sum_i g_iz_i^\top$, what the layer writes. Compare it with what the next layer reads.
- *Linear layers.* The next layer's input is $z$ itself, so the two are equal as whole matrices: $W_{l+1}^\top W_{l+1}=W_lW_l^\top$.
- *ReLU layers.* The next input is $\phi(z)$. For ReLU $\phi'(z)\,z=\phi(z)$, so the two agree on the diagonal, one neuron at a time. Off the diagonal nothing forces them to agree.

Du, Hu and Lee proved the counterpart without weight decay: gradient flow keeps these differences constant, so a small start stays nearly balanced.

**Checked numerically** (three layers, two seeds each, [script](representation-balance-check.py)). In the linear networks whole matrices agree to about one part in $10^{14}$. In the ReLU networks the per-neuron strengths agree to about one part in $10^{7}$, and the whole matrices differ by 48 to 83 percent.

**A two-neuron example to print.** $f(x)=[x_1]_++[x_2]_+$, with one ReLU neuron for each input. The first layer writes the identity matrix. The next layer reads the matrix of ones. The diagonals agree and the rest does not. Tansley et al. use this function as a counterexample to the ansatz below.

**The better-known conjecture, briefly.** The neural feature ansatz says that $W^\top W$ is proportional to a power of the average outer product of the network's gradients with respect to that layer's input. It fits trained networks well. Tansley et al. prove it for deep linear networks, with exponent one over the depth, and show ReLU networks where it fails. Our linear runs agree with the exponent 1/3 for three layers. Caution: a cosine between two such matrices starts high, near 0.9 in our untrained ReLU networks, so a figure like 0.98 says less than it seems to.

**Limits.** The identity needs plain L2 decay and a stationary point. Language models use AdamW, normalization layers and residual streams, and are not trained to a stationary point.

We tried the first difference (30 Dec, [script](representation-adamw-check.py): the same small task, new data at every step, two seeds each).
- With plain gradient descent and L2 decay the match survives noisy training: within 2 percent for whole matrices in linear networks, and within 1 percent per neuron in ReLU networks.
- With AdamW it fails in both, per neuron as well. What is written and what is read differ by 60 to 400 percent.
- The weaker statement mostly survives: layers stop reading input directions that carry nothing. Under AdamW these are read thousands of times more weakly than the useful ones. The exception is the linear network with light decay, at about 15 percent, where the decay had not had time to act.

So the match between neighbours belongs to a training recipe. The essay must say so where it states the result, and not only here.

### 4. Holographic or neuron by neuron

The question of whether meaning sits in neurons or is spread over them has an answer that depends on the layer.

- Where the hidden space can be rotated without changing the function or the penalty, training settles a subspace and no axes. Part II of *How Far the Data Reaches* has an example. The wide student of squaring units depends on its weights only through $S=W^\top W/m$, so its units can be rotated among themselves. (Our inference from the formulas.)
- Word vectors are the same: their loss is unchanged by any rotation of the space, and the solution is stated up to one.
- A ReLU layer allows only permutations and rescalings. Section 3 showed the trace this leaves: agreement neuron by neuron and nothing more.
- The optimizer has to be blind to rotations too. Adam is not: it rescales each coordinate separately, and Elhage et al. (2023) provisionally blame it for special axes in the residual stream, where the function has none. *What a Description Answers To* covers this.
- Permission is not compulsion. The nonlinearity makes neurons special, and something still has to line features up with them. In Zhou and Klindt's experiment weight decay raises the runs that line up from 3 of 10 to 10 of 10 (five latents, synthetic data).
- [*What a Description Answers To*](../what-a-description-answers-to.md) has the philosophical side. Link it.

### 5. Three representations derived from the data

Each case answers: what was assumed, what was derived, how it was checked.

**Word vectors.** Karkada, Simon and Bahri solve a close approximation of word2vec. The vectors are fixed by a matrix of co-occurrence statistics. Training learns its eigenvectors one at a time, the strongest first, until the dimensions run out. On Wikipedia the leading ones read as topics. This continues the spectrum of *How Far the Data Reaches*, now on real text. Limits: tied weights, modest scale, and one step the authors conjecture can be made rigorous.

**Clocks.** Networks trained to add modulo a prime represent numbers as angles and add by turning. Morwani et al. prove why for one hidden layer of squaring units: of all solutions that fit, the one with the largest margin uses waves, and every neuron carries a single frequency. Solutions without waves exist and have a smaller margin. Here single neurons mean something, by theorem.

**Trees.** Doshi et al. generate sentences from a hierarchy of rules. The best predictor passes beliefs up the tree and back down, and they lay its messages out layer by layer. Trained transformers roughly follow the profile. This is section 2 with a structured source: the middle layers hold the abstract levels.

### 6. Kept by mistake

A network keeps what its *sample* suggests, and the sample is not its *source*. In the solved model at the end of *How Far the Data Reaches* the learned spectrum has outliers that match the teacher's directions and a bulk of "spurious directions induced by noise". Both were learned from the data and both enter the output. A fresh sample gives back the outliers, slightly tilted, and a different bulk.

Section 3's identity does not tell them apart, since it speaks of the training loss. This is the reason to retrain: it shows what a single network cannot.

(The author's correction of 29 Dec: a sampling artifact is also taught by the data. Say *sample* or *source*, never a bare "the data".)

### 7. Not enough room

- With more features than neurons, some must share. In [*Every Layer a Store*](../every-layer-a-store.md) the price of sharing was interference.
- **Mouth and bank.** The mouths of a face and of a river are related senses: polysemy. The bank of a river and the bank that lends money are not: homonymy. The founding definition of a "polysemantic" neuron, a response to "multiple unrelated inputs", describes homonymy. Later usage covers any neuron with several patterns (THESES §3.5).
- Relatedness is graded. The essay needs only the two ends.
- **Which features share?** Section 6 gives a test that needs no judge of meaning. A pairing that is an accident of the start should not come back under another seed. A pairing that the source favours should.

| | Senses related | Senses unrelated |
|---|---|---|
| **Pairing recurs** | Polysemy: one distinction doing for both | Something else favours it, such as features that never occur together |
| **Pairing scatters** | The relation permits the pairing and does not compel it | Homonymy, an accident of the start |

- *Toy Models of Superposition* found that correlations among features strongly influence which are grouped. So the top right cell is a live possibility.
- **When nothing is related.** A birth year follows from nothing else about a person. In a 550B model one readable neuron suffices for about half of very famous people, and obscure people need dozens or hundreds (Pearce and Batson, FRESH). Section 5's cases had structure to exploit. This one has none.
- Read before drafting: Boix-Adserà et al., "Revenge of Monosemanticity" ([2608.24007](https://arxiv.org/abs/2608.24007), abstract seen). On clustered data they find neurons that specialize in one cluster, with a provable saving in data.

### 8. The seed test

The pilot was run on 30 December ([scripts and output](seed-test/README.md)). One middle layer of Pythia-160M, 3,072 neurons; 2,335 of them had two or more senses. The question for each: does any neuron of the same layer in a retrained network carry both senses?

| Senses | New start | New order of the data | Matched control |
|---|---|---|---|
| Unrelated | 0.4% | 0.5% | 0.1% |
| In between | 1.8% | 4.0% | 0.6% |
| Related | 6.4% | 11.1% | 1.6% and 2.2% |

The control pairs a sense with an equally related sense taken from another neuron. Reversing the direction (retrained to original) gives the same order: 0.4, 2.3 and 3.9 percent.

**What it shows.**
- *Unrelated pairings are accidents of training.* They almost never come back. Of the nine that did, two or three look related to the eye (two groups of numerals; "do" and "his") and were scored as unrelated.
- *Relatedness helps and does not compel.* Related pairings return four to five times as often as the control (about twice as often in the reversed direction), and most of them still scatter. When both senses exist somewhere in the retrained layer, 22 percent of related pairs share a neuron again after a new start, and 30 percent after a new order. For unrelated pairs it is 1 percent.
- *Co-occurrence does not explain it.* With relatedness and co-occurrence in one regression, relatedness carries the effect and co-occurrence adds nothing measurable. The top right cell of the table in section 7 is nearly empty here.
- *The start matters more than the order.* Related pairs recur in 13 percent of cases after a new order and 6 percent after a new start, over all pairs; the difference is 7 points, with a 95 percent interval of 4 to 10.

So the clean formula "polysemy recurs, homonymy scatters" is half right. Almost every pairing is particular to its network. What relatedness changes is the odds.

**What it does not show.**
- One layer only. About 38 percent of senses were not found in the same layer of the network with a new start. They may sit in another layer, so recurrence is underestimated.
- Some "related" pairs may be one sense that the clustering split in two. That would inflate the last row. It cannot explain the first.
- The rates depend on how strictly a sense counts as carried. At a looser setting the related rate is 18 percent, at a stricter one nothing recurs after a new start. The order of the three rows holds at the looser setting and has too few cases to judge at the stricter one.
- Strongest activations only, one small model, and one retrained network of each kind.

**A full run would add:** every layer of the retrained network, more seeds of both kinds, a second measure of relatedness, and a check on split senses.

### 9. The same shape in other coordinates

Short. Two networks can agree on which inputs lie near which and share no directions at all.

- Doshi et al. separate the two in their model. A shared upper grammar is enough for similar geometry, even between networks trained apart. Shared coordinates need sentences that mix the languages.
- That gives the Platonic representation hypothesis of Huh et al. a mechanism in one solvable case: networks agree because their sources share their upper levels. How much real networks agree is disputed. Coarse agreement is well supported and fine agreement is not.
- One sentence on chess, if wanted. Self-play networks grow more alike as they train, while one of them drifts away from a network that imitates human players. The source of the first is the game, and the source of the second is people playing it. (One family of engines, no variation of seeds.)
- Leave the JEPA papers out, or give them a footnote.

### 10. What this does not reach

The solved cases are small, and the identity is for a training recipe that language models do not use. What is inside a large network has to be looked for. That is the work of interpretability, and the next essay takes it up: its examples, its methods and their failures, and its theories of how the parts fit together.

### What would change my mind

(Rewritten 30 Dec. The author asked whether these are real possibilities, and that each be followed through until the reader can picture it. An earlier item, a layer at the end of training with plain weight decay that strongly reads what nothing uses, was dropped: the identity rules it out, so it was not a possibility at all.)

**The seating is forced.** Picture more guests than chairs, where guests who never come on the same evening can share one. The best seating then follows from who comes when, and every host who works it out arrives at the same plan. If features are packed into neurons like that, unrelated senses share a neuron for a reason, and the same odd couples return in every retraining. The mechanism is real: *Toy Models* found that correlations among features strongly influence which are grouped. Our pilot does not show it, in one layer of one small network. A run over all layers, or a larger network pressed harder for room, still could. Then section 7 would be wrong to call such pairings accidents, and one could draw up a catalogue of them.

**The network looks things up.** Picture a reader who keeps the book open and remembers nothing, turning back a page whenever a question comes. A transformer can do this, since attention reaches every earlier token. In the opening example it would let the first bit go by, and fetch it only when the exclusive or is due. It would predict as well as a network that keeps the belief. A probe between the two moments would find nothing, and cutting attention to the first token at the last moment would ruin the prediction. We are part of the way there already: for that source no single layer held the whole belief. If this is how networks handle rich sources, the first claim holds of the network together with its text, and of no vector inside it.

**The weights are sediment.** Picture a path worn by people who have since moved away. A layer may read a direction strongly because it once mattered, or because the optimizer pushed it there, and nothing now depends on it. Section 3 excludes this for one training recipe. Language models use another, and in our small test the match between layers fails under it (section 3, limits). If large networks are like this, the strength of a weight records history and not use, and section 3 describes a tidy special case. One could look: compare how strongly the layers of a public model read each direction with how much its loss responds there, from checkpoint to checkpoint.

## The seed test

The design as planned on 29 December. The pilot followed it, with one addition: a third network with a new data order.

**Models.** Pythia-160M (12 layers of 3,072 neurons), from the PolyPythias suite.
- *Initialization varies, data order fixed:* the original, `weight-seed1-corrected` and `weight-seed2-corrected`. No public `weight-seed3-corrected` was found.
- *Data order varies, initialization fixed:* the original and `data-seed1` to `data-seed3`.
- *Both vary:* `seed1` to `seed9`.
- **Do not use the uncorrected `weight-seed` models.** Their model card says a training error made them continue from the original weights, so they "do **not** vary weight initialization".

The split matters. It separates two accidents, the starting point and the order of the examples.

**Procedure.**
1. Collect each neuron's strongest contexts on one fixed sample of text, and cluster them into senses.
2. For each neuron with two or more senses, record the pair.
3. In every other network, ask whether some neuron carries the same pair.
4. Compare with chance. Shuffle the pairings while keeping how many neurons carry each sense.
5. Score relatedness in the representation of a network *not* being tested, so that the answer is not built in. Score co-occurrence in the text separately.

**Prediction.** Recurrence rises with relatedness after co-occurrence is accounted for.

**Risks.**
- Only about 1.3% of Pythia-160M's neurons were universal in Gurnee et al., so the comparison must be of pairs of senses and not of whole neurons. Power may still be low.
- Strong activations only. Weak ones may carry other senses (FRESH A.4).
- Clustering decides what counts as a sense. Fix it on one network before looking at the others.
- 160M is small, and what holds there may not hold at scale.

**Pilot.** Two networks and one middle layer, to see whether any pairings recur above chance. Decide on the full run after that.

## Decisions by the author, 30 December

1. **Section 2 is the centre**: what a state must keep. Section 3 is the solved special case that makes "what a layer reads" exact, for one training recipe.
2. The pilot of the seed test is enough for the essay, labelled as a pilot.
3. The chess example stays in section 9.
4. The last sentence of *How Far the Data Reaches* now reads "An essay on representations takes that up." Changed in the source on 30 December; the published page and the Substack copy of Part 2 still have the old one.

Read since: Boix-Adserà et al. ([2507.05644](https://arxiv.org/abs/2507.05644)). Their Theorem 3.1 is the identity of section 3, with a two-line proof, for any weight matrix that enters by multiplication; their Remark 3.4 is the counterpart for what a layer writes. Credit both to them. The comparison of neighbouring layers is a corollary we add. They checked the identity on five-layer ReLU networks for MNIST and CIFAR-10, trained to convergence.

## What was read on 29 December

- **Main text read in large part:** Shai et al. ([2405.15943](https://arxiv.org/abs/2405.15943)); Doshi et al. ([2610.07168](https://arxiv.org/abs/2610.07168)); Litman and Sejnowski ([2612.09309](https://arxiv.org/abs/2612.09309)).
- **Introduction and passages:** Karkada, Simon and Bahri ([2502.09863](https://arxiv.org/abs/2502.09863)); Morwani et al. ([2311.07568](https://arxiv.org/abs/2311.07568)); Du, Hu and Lee ([1806.00900](https://arxiv.org/abs/1806.00900)); Radhakrishnan et al. ([2212.13881](https://arxiv.org/abs/2212.13881)); Tansley et al. ([2510.15563](https://arxiv.org/abs/2510.15563)); Huh et al. ([2405.07987](https://arxiv.org/abs/2405.07987)); Gröger et al. ([2602.14486](https://arxiv.org/abs/2602.14486)); Koepke et al. ([2604.18572](https://arxiv.org/abs/2604.18572)); Gurnee et al. ([2401.12181](https://arxiv.org/abs/2401.12181)).
- **Abstract only:** Boix-Adserà et al., *The Features at Convergence Theorem* ([2507.05644](https://arxiv.org/abs/2507.05644)), which must be read before section 3 is drafted. The derivation in section 3 is ours, and its exact relation to theirs is unchecked. Also Shi et al. ([2610.20286](https://arxiv.org/abs/2610.20286)), who argue that global convergence "remains open".
- **Added 30 December for section 2.** Read in part: Kaelbling, Littman and Cassandra, *Artificial Intelligence* 101 (1998); Littman, Sutton and Singh, NIPS 2001 ([PDF](https://proceedings.neurips.cc/paper_files/paper/2001/file/1e4d36177d71bbb3558e43af9577d70e-Paper.pdf)); Singh, James and Rudary, UAI 2004 ([1207.4167](https://arxiv.org/abs/1207.4167)); Li, Zheng, Wu and Chen, "Erased, Rerouted, or Rescaled?" ([2610.05292](https://arxiv.org/abs/2610.05292)); Balcells et al. ([2609.17376](https://arxiv.org/abs/2609.17376)); Riechers, Elliott and Shai ([2507.07432](https://arxiv.org/abs/2507.07432)). Smallwood and Sondik 1973 was not opened and is cited through Kaelbling et al.
- **Worth following up:** "Transformers learn factored representations" ([2602.02385](https://arxiv.org/abs/2602.02385), abstract), on what a network gives up to save dimensions, for section 7; belief states in more natural text ([2608.26887](https://arxiv.org/abs/2608.26887), [2604.02685](https://arxiv.org/abs/2604.02685)); Saxe, McClelland and Ganguli on semantic development ([1810.10531](https://arxiv.org/abs/1810.10531)), a possible fourth case for section 5.
- **Added 30 December, from the author's weekly triage:**
  - Goodfire, [*Neuron-Based Attention Might Just Work*](https://www.goodfire.com/research/neuron-based-attention-might-just-work) (23 December). Main text and the parts of the appendix on seeds read. For **section 4**: in ordinary attention "we can arbitrarily rotate the queries and keys together without changing a single attention score", so its dimensions mean nothing one by one. They insert ReLU neurons and get units that can be read. The 26B model keeps everything else frozen. The seed figures come from another experiment, on layer 12 of Qwen3-1.7B: 17 to 21 percent of the new neurons match across two seeds when they start from independent component analysis. For random starts they give 1 to 4 percent.
  - Peng, Kleinberg and Garg, *A Testable Theory of Atomic Features* ([2610.05794](https://arxiv.org/abs/2610.05794)). Introduction, theory statements, seed appendix and discussion read. For the **interpretability essay**, under sparse autoencoders. It varies the dictionary and never the network, and it studies text-embedding models; the authors name residual streams as a next step.
- No proof was checked in any of these papers. The only proofs checked are the short ones in section 3.
