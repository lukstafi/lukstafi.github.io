# How a Language Model Gets Its Answer

Working outline, second version, 31 December 2026. The [author's brief](../what-a-representation-keeps.prompts.md#L23) asks for concrete discoveries, methods and their shortcomings, and architectural theories including J-space. The author then asked to group examples by method, explaining the method first, and to investigate the weights. This version reorders and cuts [the first outline](../private/interpretability-essay-outline-first-2026-12-31.md), written by Astra the same day, after a review and two follow-up checks. Source statements are carried over from it unless marked. The order, argument and experiments are proposals.

## Status, 31 December 2026 (evening)

A full draft exists: [how-a-language-model-gets-its-answer.md](../how-a-language-model-gets-its-answer.md), about 9,400 words with two figures. It follows this outline's order. The sources were then checked against the primary texts in five reports, `interpretability-citecheck-1` to `-5-2026-12-31.md`. **Where a report corrects a statement below, the draft follows the report and this outline is superseded.** The corrections that changed the draft:

- **The name task.** Wang et al.'s sentence is "When Mary and John went to the store, John gave a drink to". The Ruth and Ben sentence was ours. Their three criteria are faithfulness, completeness and minimality. In their circuit the induction heads supply a note of a repeat and its position, and do not copy.
- **Makelov's toy** is theirs exactly, and they warn that in the toy the three wires are a convention, since a rotation makes the illusory direction the faithful one. The draft says so and uses it to open the section on units. Their illusory patch in GPT-2 is a partial effect, 47% of the margin.
- **The toy in the draft is now our variant** (1 January 2027, with the author): two wires in a layer beside the main line, $h(x)=(x,0)$ and $y=x+2h_2$. Exchanging the whole layer does nothing and exchanging along $v$ moves the answer fully, which matches the GPT-2 numbers and needs no choice of coordinates. In their three-wire toy the layer is the only road, so exchanging the whole state moves the answer too, and only the choice of wires marks $v$ as illusory.
- **Cao et al. is cut.** Its evidence for head 5.5 is one heat map on one prompt, with no control and no effect on the output.
- **Shabalin and Piotrowski** was cut and then restored the same evening with its results stated correctly, at the author's request: the seed comparison for single-layer TopK transcoders, the exception for JumpReLU, and no conclusion on cross-layer transcoders. The 75.6% is not used. It comes from a different transcoder and depth than the seed comparison the outline joined it to.
- **Added the same evening** after a comparison of scope with five sources the author named: Tigges et al., *Neurons as an Interpretable Basis* (Goodfire), in the section on units, and Zhang and McCoy on tensor product representations (arXiv 2608.29034) after the binding paragraph. The survey of Barez et al. (arXiv 2611.08438) was used as a map of what the essay leaves out. ICA Lens (Liu et al., arXiv 2606.11722) follows the census, at the author's request, as a third road to units. On 1 January 2027 a paragraph on the modulation lens (LessWrong, 31 December 2026) was added to the workspace section, also at his request: the dictionary half only, read from the post's text without its figures or the linked write-up. Its trained verbaliser is left for the introspection essay.
- **Attribution graphs.** Ameisen et al. give the failure on a two-layer attention-only induction model as their own example. The frozen sum puts numbers on their example and the draft credits them. Dallas: with Dallas inhibited the Texas features go to 0%, and the clean contrast is the row for "say a capital".
- **Arora et al.** The agreement tasks use the base model. The sentence that a circuit can be sparse while its neurons do many jobs is not theirs and is dropped.
- **Wendler et al.** The reading as a bias in concept space is in their first version. They ran no intervention, and they declined the tuned lens because it would "optimize away" the signal.
- **Panickssery et al.** The dessert example is a favorable one. On their own averages the sycophancy vector lowers the multiple-choice score. Tan et al. compare groups of questions and test multiple choice only.
- **Gurnee et al.** The language swap is a patch in lens coordinates and not a steering vector. Over eight passages continuation and detection followed the swap one time in eight, not never. The inserted sentence is French. The authors cite the 5% against 2% to show that behaviour changes little, and their headline is the lens readout. The 54% to 9% holds at one injection strength.
- **Chalmers** does discuss the broadcast heads, as influence on later layers. He does not take up the relay across positions or the ablation. The draft says only that.
- **Cairns et al.** conclude that the tests are easily satisfied. They did not look for broadcast heads.
- **Dubovikov et al.** Detection goes with naming there and with continuing under the lens. Table numbers changed between versions.
- **Gross et al.** The length of a proof is the arithmetic needed to check its bound.

One finding concerns a published essay. [*A Mind, and One Mind*](../a-mind-and-one-mind.md), line 302, says that Ayonrinde and Lindsey "found that several different ways of looking for such representations give similar results". Their finding is that their own lens recovers more, and the remark about workspaces coming "on the cheap" is one conditional sentence in an appendix (report 4, section 5). Not changed here.

## The question

[*What a Representation Keeps*](../what-a-representation-keeps.md#where-the-solved-cases-end) ended where we can no longer specify a good representation in advance. Take up its last problem. **How do we tell what the model ordinarily does from what our instrument makes it do?**

Develop one answer through the essay. A contribution inside a network is a product. One factor is a connection, which is in the weights and has a direction and a size. The other is what arrives along the connection on a particular input. Each instrument gets at the product by holding something fixed. Reading the weights leaves the input out. A cut changes one term and keeps the rest as it was. A graph of one answer freezes where attention looked. A lens fixes the reader to the words the model could say. **An account is tested by letting go of what the instrument held.** Where it survives, we have predicted an effect we did not use to find it.

Do not state this as a rule and then illustrate it. The reader should meet it three times before it is named: in a head the weights overrate, in a graph that assigns nothing to the head that matters most, and in a patch that works for the wrong reason.

**Two recurring examples.** Copying a token opens the essay, leads into choosing a name, and returns as a test of what an attribution graph leaves out and of which heads broadcast. Naming a language and writing in it carries sections 5 and 6. Keep the other examples local. Each section teaches one operation before showing what someone found by performing it.

**Length.** Seven sections. The first outline would have drafted at 11 to 13 thousand words. This one should come in under ten. If it does not, split after section 2: weights and interventions on the copy example make a complete first part.

## 1. Reading the weights

**Opening move.** Here are the weights of a small model with sixteen attention heads. Before running it, say which two heads will complete a repeated string, and where each will look. Then run it.

### Where will a head look, and what will it copy?

Bring back the store in [*Every Layer a Store*](../every-layer-a-store.md). Use column vectors throughout. For a query at position $t$ and a source at $s$, separate the score and the write,

$$s_{ts}=x_t^\top Q^\top K x_s/\sqrt{d_k},$$

$$y_t=\sum_{s\le t}\operatorname{softmax}_{s}(s_{ts})\,OVx_s.$$

Start with a stripped-down attention-only transformer. Set biases, normalization and position terms aside for the content calculation. $E$ has a column per token and $U$ turns a state into word scores. Inspect two tables.

- $UO_jV_jE$. Does reading token $B$ raise the score for $B$?
- $E^\top Q_j^\top K_j O_i V_i E$. Does a query for $A$ match a key made from an earlier head's write of $A$?

Suppose head $i$ writes the previous token at every position. At the position of $B$ in $A\,B\,\ldots\,A$, the key of $j$ can then match the earlier $A$, while its value still supplies $B$. Show **one position with two different jobs**. The shift gets the address right. The second head supplies the answer. The second table is one term in the expansion of the score, before the softmax. The key and the query each hold several terms, and every pair of them contributes.

[Elhage et al.](https://transformer-circuits.pub/2021/framework/index.html), especially “Detecting Copying”, “Induction Heads” and “Checking the Mechanistic Theory”. The authors use a mixture of weight analysis and runs on repeated random tokens. Their eigenvalue statistic is a heuristic. Our illustration uses a different score and checkpoint.

### The prediction and the run

[Our calculation, code and controls](interpretability-checks/README.md). In a two-layer model with eight heads per layer, score the shift from the position embeddings, then match and copy from the token embeddings and the head matrices. Without running a sequence the scores pick head 3 in the first layer and head 6 in the second, counting from zero. State the prediction before revealing the run.

On 64 random strings of 32 distinct tokens repeated twice, head 3 puts 68% of its attention one place back in the first copy. At the second occurrence of a token, head 6 puts 41% on the successor of its first occurrence. With an unrelated second half the corresponding positions get 1.5%.

### The head the weights overrated

[Follow-up check](interpretability-checks/README.md#the-runner-up-and-a-graph-with-attention-frozen). The same scores rate head 7 of the second layer at 58% of head 6. In the run it puts 4.8% on the successor. Give the table.

| | Head 6 | Head 7 |
|---|---:|---:|
| Match with head 3, as a cosine | 0.857 | 0.556 |
| The same product, not divided by the norms | 0.245 | 0.043 |
| Run: the successor's advantage from head 3's write, in score units | 2.83 | 0.58 |
| Run: attention on the successor | 41.1% | 4.8% |

Our match score was a cosine, which keeps the direction of a connection and discards its size. Without the division head 7 has a sixth of head 6's match, and in the run it has a fifth of the advantage. Head 7 has the same connection, much weaker. It copies as well as head 6. The softmax then turns a fivefold difference in score into a ninefold difference in attention. The weights held the answer and our normalization threw it away. Tell it in the order it happened, since the unnormalized score was computed after the run.

### Direction, size, and what arrives

Now name what the example showed. Recall $W^\top W$ and $WW^\top$ from [the preceding essay](../what-a-representation-keeps.md#what-a-layer-reads). The singular value decomposition pairs the two lists of directions,

$$Wx=\sum_i \sigma_i u_i(v_i^\top x).$$

A direction $v_i$ is read, a direction $u_i$ is written. A later read $r$ sees $\sigma_i(r^\top u_i)(v_i^\top x)$. The first inner product and the size $\sigma_i$ are in the weights. The second inner product depends on the input. The cosine reported the first factor alone.

The opposite mistake is as easy. Keeping the largest singular values optimizes a matrix approximation in the usual Euclidean norms. It need not keep what matters on a particular input. A layer with diagonal entries 10 and 1 receives $(0,1)$ and its reader takes the second coordinate. Rank one by magnitude loses the entire answer. Equal singular values also leave choices of axes. This equation returns for transcoders in section 4 and for the heads that broadcast in section 6.

**Held fixed.** No input entered the scores. The run let that go.

## 2. Interrupting a computation

**Method.** Remove a component, replace it by its mean, or borrow its activation from a second run. Each specifies a different alternative. To isolate a path, change what reaches one particular reader. Measure a logit difference, the log odds between two possible answers. Holding the rest fixed is itself an experimental choice.

**Finish our experiment.** Do head 3's 68% and head 6's 41% have anything to do with each other? Remove the first head's contribution only to the second head's keys. Hold the normalization denominator fixed, recompute attention, let the answer change. The 41% falls to 7.5%. The mean advantage of the right successor over a foil falls from 3.89 logits to 0.14. Of all eight such cuts this has the largest effect. The foil is another token from the first copy. No accuracy claim. Then let go of what the cut held. Remove head 3's write everywhere and recompute the second layer, normalization included. The margin falls by 4.14 instead of 3.76. The cut found most of what head 3 does for this answer.

**A route the table could not contain.** Cutting head 0's contribution also hurts, bringing attention down to 23%. Its match with head 6 is a fifth of head 3's under either normalization. Head 0's write supplies 1.28 of the successor's advantage of 4.37 in score units. Of that, 1.16 pairs with what heads 0 and 3 wrote at the query position, and 0.17 with the bare token. Our table has the bare token on the query side. Terms left out of the expansion can cooperate with the one we computed as well as compete with it.

**What the second route matches, and a prediction** ([traced](interpretability-checks/README.md#the-runner-up-and-a-graph-with-attention-frozen) after the author's decision 4). Head 0 spreads its attention over the last three tokens, 19%, 24% and 15%. The largest terms pair what was written at the query from the token before it with what was written at the key from the token two before the key, which is the token before the first occurrence. So the second route matches the tokens before the query against the tokens before the candidate, where the first route matches the token itself. Head 6 finds its place by the last few words and not only the last one. This predicts a second effect. On strings whose second half is the first half in shuffled order, each token recurs after different predecessors. The prediction, written into the script before the run, was about 24% of head 6's attention on the successor, between 20% and 27%, and a cut of head 0 that costs a few points and not eighteen. The run gave 20.5%, and the cut cost 0.5 points against 18.9 on exact repeats. This is the essay's own case of an account that predicted an effect it was not built from. Give it room. Show all eight cuts in a small plot if drafting.

**Choosing a name.** In “Ruth and Ben went shopping. Ben handed the bag to …”, compare a version with Ruth as giver. Introduce the task as a test of a narrow template. [Wang et al.](https://arxiv.org/pdf/2211.00593), §§3–4 and Appendix D, traced GPT-2 small. One set of heads registers repetition. Some use the very shift just explained. Others change the queries of heads that copy names, discouraging them from copying the repeated one. Backup heads step in when the main copiers are removed. Explain preserving performance with only the circuit, removing it, and checking for missing paths separately. The paper's hardest completeness tests expose gaps. The backup heads carry the point that removal measures what the rest of the model does without a part, which can differ from what the part was doing.

[An instructive return to weights](https://arxiv.org/pdf/2609.37731), Cao et al. §5.1. A joint decomposition of weights and activations finds components in head 5.5 for names on the query side and tokens following names on the key side. Editing the pair suppresses the attention pattern. This is a more specific prediction than a label on a whole head. The decomposition used activations, and the behavioural task was already known. Two or three sentences.

### A successful patch can create a path

Work this out on paper, adapting [Makelov, Lange and Nanda](https://arxiv.org/pdf/2311.17030), §§3–5. On ordinary inputs suppose $h(x)=(x,0,x)$ and the next layer reads $y=2h_2+h_3$. The ordinary answer is $x$, carried by the third wire. Replace just the projection on $v=(1,1,0)/\sqrt 2$ with its value on another input $x'$.

$$h'=h(x)+vv^\top(h(x')-h(x))=(x+\Delta/2,\Delta/2,x),\qquad \Delta=x'-x.$$

The new answer is exactly $x'$. The first wire supplied the difference but the reader ignores it. The second wire can change the answer but normally stays silent. **We connected the two.** Patch each wire separately as a control. Neither patch changes the answer. Patching the third works by the ordinary route.

In the terms of section 1, the patch joined a connection of size 2 that nothing travels along to a signal that no one reads. Go back to the name task. The authors find both an illusory intervention inside an MLP and a much better supported one in the residual stream. For the latter they can check where the signal comes from and which heads use it. This is the concrete content we owed [*What a Description Answers To*](../what-a-description-answers-to.md#whose-interventions). There is no need to reargue the philosophy.

**Held fixed.** Everything off the patched direction. The separate wires let that go.

## 3. Choosing the units

**Method.** A sparse autoencoder (SAE) fits $h\simeq b+\sum_i d_i z_i(h)$ with many available directions and few active ones. Explain the reconstruction error and the cost of using another direction. Draw the encoder that recognizes a pattern separately from the decoder that puts its contribution back. Ask what the strongest examples of a feature tell us about the examples it misses.

[Chanin et al.](https://arxiv.org/pdf/2409.14507), §5.2, Figs. 6–7. In a Gemma Scope dictionary at layer 3, feature 6510 appears to mean “starts with S”. It misses the token *short*. Another feature, 1085, fires on forms of *short*. A separate probe and the model can both get the initial right. Write down the saving. Whenever $B$ implies $A$, replace $aA+bB$ by $a(A-B)+(a+b)B$ for binary indicators. The two reconstructions coincide, and the second spends one fewer active unit on every $B$. This is a simplified incentive for absorption. A normalized decoder and a particular encoder can change the costs.

**Do we need the dictionary?** [Arora et al.](https://arxiv.org/pdf/2601.22594), the four subject–verb agreement tasks. Using actual MLP hidden activations before the down projection, and changing the attribution rule, makes small neuron circuits competitive with SAE circuits on these tasks. A circuit can be sparse even if its individual neurons do many jobs. The previous essay's sections on polysemy have the background. Do not repeat them.

**Held fixed.** The dictionary's width and its price for an active unit. The probe, the model's own behaviour and a change of units let that go.

## 4. Drawing a graph of one answer

**Method.** Change the training target. A transcoder takes the input of an MLP and predicts its output through sparse features. For a direct residual connection the contribution to a later feature's preactivation is $z_i(x)\,e_j^\top d_i$. Here are the two factors of section 1, the strength of the connection and how much travelled along it. [Dunefsky, Chlenski and Nanda](https://arxiv.org/pdf/2406.11944), §3. A cross-layer transcoder can write to several layers.

[The local replacement model](https://transformer-circuits.pub/2025/attribution-graphs/methods.html) freezes attention patterns and normalization denominators on the prompt, and adds back the discrepancy at each MLP output. That buys an exact match at the observed point before pruning. It leaves the response to a change open. Draw an error node.

**Return to the copy.** [Computed on the same strings](interpretability-checks/README.md#the-runner-up-and-a-graph-with-attention-frozen). With both attention patterns and the normalization scales frozen, the margin of 3.89 logits is an exact sum over paths.

| | Logits |
|---|---:|
| Frozen sum: head 6 reading the successor's embedding | 4.30 |
| Frozen sum: everything that passes through head 3 | −0.006 |
| Change on removing head 3 from head 6's keys | −3.76 |
| Change on removing head 3's write everywhere | −4.14 |

**The frozen sum shows what head 6 copied. It assigns nothing to the head that told it where to look.** The model has no MLPs, so this is the analogue of a replacement model without features or error nodes. It measures the size of an omission the authors themselves list, missing attention circuits. It is no test of their graphs. Later work from the same group, [QK attributions](https://transformer-circuits.pub/2025/attention-qk/), writes an attention score as a sum over pairs of a query feature and a key feature. Our split of head 6's score in section 2 is the same operation on the terms of a model small enough to need no features. Known here only through a search summary. Read it before drafting.

**Dallas.** Teach the graph on [Claude 3.5 Haiku](https://transformer-circuits.pub/2025/attribution-graphs/biology.html). Draw separate routes from Dallas to Texas and from the question to a demand for a capital. Include the shortcut from Dallas to the Austin output features. In the underlying model inhibiting the Dallas group weakens Texas and largely spares the request for a capital. Inhibiting the capital group largely spares Texas. Replacing Texas with California features from an Oakland prompt produces Sacramento. The selective effects are more informative than the final token alone. They are also where the account lets go of the replacement, since the interventions run on the model itself.

Arora et al., Fig. 6, recover a related grouping in Llama 3.1 8B Instruct. They chose 23 legible neurons from 257 candidates. Steering the state group alone failed to change the top prediction. Two models, two analyses and some agreement on intermediate operations. No head-to-head comparison on the same checkpoint.

**Which features did the extra machinery earn us?** [Shabalin and Piotrowski](https://arxiv.org/pdf/2610.24521), §§2.3, 3.5. In their Gemma 3 4B layer 22 seed comparison, most matched features in most configurations resemble individual neurons at both ends. Yet on 1,500 bigrams the top activating text for the selected dictionary feature contains the target in 75.6% of cases, against almost none for neurons. This is a test of what the top example shows, not recall on all occurrences. Keep one positive result for each vocabulary. First to go if the section runs long.

**Held fixed.** Where attention looked, the normalization scales, and the error added back at each MLP.

## 5. Reading a state and writing to it

Sections 1 to 4 followed one answer through parts. This section and the next ask what a state holds, with the second recurring example.

**Three ways to read.** A language model comes with an instrument for reading the state at its final layer. What happens if we use it a few layers earlier? Write $h_\ell$ for the running state at one position and $N$ for the final normalization. The **logit lens** treats the state as ready to read,

$$p_\ell=\operatorname{softmax}(U N(h_\ell)).$$

The **tuned lens** learns an affine map for each layer that makes its state more predictive of the model's final answer when read through the unembedding,

$$q_\ell=\operatorname{softmax}(U N(A_\ell h_\ell+b_\ell)).$$

Draw a single residual stream with these ways out. A **probe** can instead learn to answer an investigator's question, such as which language the passage is in. Its teacher can be a person who labelled the passages. For the tuned lens the teacher is the rest of the model. The third way out, an average derivative, comes in section 6.

[Belrose et al.](https://arxiv.org/pdf/2303.08112), §§3–4, Figs. 5, 17–18. In several small models the untuned lens often returns the token just read. The apparent history of an answer changes with the lens. The authors also remove directions important to the tuned lens and measure how much the model's own predictions change. Give them credit for testing beyond prediction. A learned lens raises a question the fixed one does not. How much of the remaining computation has the lens learned to do itself?

**A finding with the plain lens** (new in this version). [Wendler et al.](https://arxiv.org/abs/2402.10588) give Llama 2 prompts in other languages with a single correct next token. In the middle layers the logit lens puts more probability on the English version of the right word than on the version in the prompt's language. Does the model pass through English, or does the lens, which reads with the model's output weights, find English in whatever is there? The authors' later version leans to a bias in the space of concepts over a translation step. Checked only against the abstract and a search summary. Read the paper before using it. This is the essay's question in one experiment, and it brings in language.

**Writing.** At a specified layer and position take the mean difference $v=\mathbb E[h^+-h^-]$ over pairs that differ in the desired respect. At generation time add $\alpha v$ to the residual stream. Compare with the patch of section 2, which took its size from another particular run. A classifier's normal can differ from the difference of means. In the common-covariance Gaussian case the linear discriminant is proportional to $\Sigma^{-1}v$. A good way to tell which class a point belongs to and a typical displacement between classes answer different questions.

[Panickssery et al.](https://arxiv.org/pdf/2312.06681), Fig. 1, Table 1 and the open-ended evaluations. Learn from multiple-choice answers and try on free text. At layer 13 in Llama 2 7B, the sign of the intervention changes whether the assistant approves of eating dessert at every meal. The transfer from answer letters to prose is the interesting part. [Tan et al.](https://arxiv.org/pdf/2407.12404), Figs. 1, 3–4. Swapping which of A and B stands for the desired answer can change how easily the model is steered, even after balancing the extraction pairs. Some individual effects reverse. One short paragraph for the pair.

**Use the two wires.** If we can move a model toward agreement, did it ordinarily consult an estimate of how much to agree? The two wires of section 2 show why that inference needs evidence. A direction becomes more interesting when several downstream processes appear to consult it, especially if we can predict which ones will ignore it. Section 6 runs that test on a language.

**Held fixed.** The reader, for a lens. The format of the prompts, for a steering vector.

## 6. What can use the answer?

**Make the third lens.** Return to the picture in section 5. Let $h_{\ell,t}$ be the state at position $t$ in layer $\ell$. Follow a small change through the remaining layers. Average the resulting linear maps over prompts and positions,

$$J_\ell=\mathbb E_{p,t,t'\ge t}\left[\frac{\partial h_{L,t'}}{\partial h_{\ell,t}}\right].$$

Apply this average map before reading out the word scores.

$$p^J_\ell=\operatorname{softmax}(U N(J_\ell h_{\ell,t})).$$

The logit lens takes the identity, the tuned lens learns to predict, the Jacobian lens measures the average response to perturbations. An average derivative applied to a whole state is a readout heuristic. It need not give the value of the nonlinear function. For token $w$ with output row $u_w^\top$, the authors take $J_\ell^\top u_w$ as a candidate direction. This pulls back a read through the stack, just as $W^\top u$ did through one layer in the previous essay. It omits the derivative of the final normalization.

[Gurnee et al.](https://transformer-circuits.pub/2026/workspace/index.html), definition, intervention protocols and Figs. 20–21. The rows can span the whole stream. Their **J-space** restricts the state to a sparse, nonnegative combination of lens vectors, typically at most 25. Explain why saying “the subspace” without specifying the active set can mislead. The stronger workspace proposal is that a content available in this form can be supplied to many different computations. Looking for words has already favoured verbalization. Test what else changes.

**One passage, four questions.** The lens reads Spanish at similar rates across tasks. Swap the lens coordinates for Spanish and French at the question tokens. This is the writing of section 5 with the direction chosen by the lens. Lay out the predictions and observations from the paper's worked passage.

| What the model is asked to do | With the swap |
|---|---|
| Name the language | Answers French |
| Supply an author or the former currency | Hugo instead of García Márquez, franc instead of peseta |
| Continue the passage | Continues in Spanish |
| Detect a sentence in another language | Still detects the intrusion |

The study repeats the comparison over eight passages. Use the small denominator. This is stronger than observing a language label in the readout. The currency question makes the language an unspoken intermediate. The two rows that do not change show which processes ignore the direction. For contrast, automatic line wrapping can work even when the count barely appears in the lens.

**Return to the copy matrix.** In “Broadcast Across Tokens”, Gurnee et al. put the candidate directions through each head's $OV$ matrix. How strongly does it transmit them? Does the output still resemble the same word more than the alternatives? These are the size and the direction of section 1, and the authors keep both. Compare with rotated copies of the whole set of directions, which preserve the geometry among them. Pick the top 1% of heads in the relevant layers by the two scores together. Silence those heads and compare with silencing as many random heads in the same layers. On ordinary text the most likely next token changes at 5% of positions against 2% for the controls. In a separate test the fraction of injected concepts the model reports falls from 54% to 9%, with no comparable fall for the controls. A reading of the weights has predicted a behaviour. This essay owns the number as that test. The introspection essay refers back and asks what a report is.

**Objections already on record.** [*A Mind, and One Mind*](../a-mind-and-one-mind.md) reported three disputes and Chalmers's objection in a paragraph each. Do not repeat the survey. Use each where it does work.

- Chalmers objects that the J-space is not broadcast, since the other parts are influenced only through outputs fed back as inputs. The head test bears on this directly, because those heads carry the directions from one token to later ones within a pass. Reread his text for whether he addresses that section before saying the result answers him.
- [Ostrow et al.](https://arxiv.org/pdf/2610.31955) explain how averaging favours perturbations amplified coherently across positions and prompts. They vary the source in a hidden Markov problem and test the prediction both on a Bayes filter and on a trained transformer. This is a direct return to the belief states of the previous essay. The lens can favour a signal for reasons we can derive without assuming a workspace.
- [Dawlah et al.](https://arxiv.org/pdf/2611.19176) ask who did what to whom. Role directions can steer reports. Removing the selected workspace directions impairs binding beyond random controls in one of three models. The exception matters. Return briefly to Ruth and Ben. Being able to put both names into words falls short of assigning the bag to the right person.
- Cairns and colleagues report that GPT-2 passes most of the functional tests with almost none of the structure. Known here only through the earlier essay's sentence. Reread the post, then decide whether it shows that the tests are too easy or that the structure is not needed.

**The same split by another instrument.** [*Every Layer a Store*](../every-layer-a-store.md#what-the-trained-hybrids-do-with-their-stores) already reported that hybrids keep content in the attention cache and language in the recurrent state. [Dubovikov, Takáč and Lahlou](https://arxiv.org/pdf/2612.28608), §5, Tables 3–4 and 16–17, find the split between continuing a language and naming it in three Qwen3.5 checkpoints. Passage continuation depends heavily on the recurrent buffers, naming on attention to the passage. The long-context 27B results resist a blanket claim. Two sentences and a link back.

**What would distinguish the explanations?** The two papers vary different things on different models. A memory that retains an instruction need not be the place where a reader later uses it. State one test in two or three sentences. On one hybrid model, cross a donor-state swap after the passage with a lens swap during the question. If the operations are separable, a conflicting pair yields a Spanish continuation and a French currency. Against the rival that the swap simply favours French words, ask for an arbitrary symbol under a country-to-symbol key randomized on each trial. Not run. Decide before drafting whether to run the key test. The first outline has the full protocol with its controls.

[The earlier discussion of unity](../a-mind-and-one-mind.md) asks how far corrections propagate. Stop here at what can use a content. The introspection essay can ask whether the model can tell us how it came by the answer, including the line-break case.

**Held fixed.** The reader is the vocabulary, so the lens finds what the model is disposed to say. Tasks whose answers never name the language let that go.

## 7. How far does the explanation go?

Come back to the copy. We selected a response in advance and measured one route. The cut left 7.5% of the attention. A second route runs through a term we have not traced. Removing head 3 everywhere costs more than the cut. No tally of successes on this task will tell us all the other things either head does.

End with a constructive case. [Gross et al.](https://arxiv.org/pdf/2406.11779), §§2–5, ask how often a small transformer finds the largest of a list of numbers. A short explanation lets them bound the effects of what is left out. Give the omitted terms as much scope to hurt the answer as the bounds allow, then count inputs on which the answer still wins. Their measure of proof length includes the computation needed to check the bound. The 151 seeds are instances to which proof strategies were applied. Each set of weights needs its own bound.

A proof holds nothing fixed. Every term the explanation omits is given its worst case. This connects to the earlier question about admissibility. A method of explanation can carry over to a new network even when the parts and their contributions must be located afresh. Avoid a general verdict about certification. The limits of coverage and the change in the field's ambitions are documented in the [December review, §4](interpretability-theses-litcheck-2026-12-21.md).

## Editorial and source record

- The passages to spend space on are the **prediction, the run and the overrated head**, the **cut and the frozen sum**, the **patch that connects two wires**, and the **language swap**. Allow the reader to work each out. The proof can be a short ending.
- The lines marked **Held fixed** are for the outline. In prose each should be a sentence of the section's own, in its own words. A repeated label would read as a rubric.
- Source statements are those of the first outline, whose author inspected the primary texts in the sections or around the experiments indicated, including the derivations of the head composition, patching example, local replacement model and Jacobian readout. That was a targeted pass. For Ostrow the theory is represented by the account of selectivity and the Bayes filter test. No proof audit, exhaustive appendix review or interaction with the papers' live diagrams. This version read no source afresh. It adds Wendler et al. and the QK attributions paper from search summaries, and Chalmers and Cairns from the paragraph in *A Mind, and One Mind*. All four are marked where used.
- The fresh numerical work is in [the checks](interpretability-checks/README.md): the induction scores, the cuts, the runner-up and the frozen sum. One trained model, one draw of strings. No claimed independent replication of the papers' benchmarks.
- The weighting of the examples is new. The earlier [architecture audit](architecture-interpretability-and-audit.md) and [December research report](interpretability-freshness-2026-12-21.md) supply background, especially for the hybrid and neuron studies. The previous synthesis's polysemy and retraining sections have already appeared. Do not borrow the old claim that a feature must recur on retraining to be real.
- Before drafting figures, decide whether to use the full table of eight cuts or just three rows. Draw the name circuit as a simplification and distinguish connections inferred in a replacement model from effects tested on the original. If using numerical circuit scores, specify exactly what is ablated and avoid using “completeness” for different metrics in the same figure.

### Decisions, taken by the author on 31 December 2026

1. One essay. The split point after section 2 is kept in reserve.
2. Section 5 keeps Wendler et al., once read.
3. The randomized-key test of section 6 is stated as a prediction and not run.
4. The second route of section 2 is traced. Done the same day, with a prediction that held.

The sources are being checked against the primary texts in `interpretability-citecheck-1` to `-5-2026-12-31.md`.

### Cut from the first outline

The text of each is in [the first outline](../private/interpretability-essay-outline-first-2026-12-31.md).

- **Xue and Andrzejak**, the SVD of GPT-2's MLP down projections. The first outline already warned against reading its target-conditioned ranking as a prediction. The diagonal example makes the point.
- **The return to birth years** (Pearce and Batson). The previous essay told the story. The restoring and removing comparison ended on a caveat.
- **Gani's double dissociation.** The backup heads make the point about shared computation. Two edits of 2% of units each will touch nearly every layer by chance, so the overlap in layers corrects the post's summary and is no finding. The search procedure is underspecified. The [check](interpretability-checks/README.md#two-lesions-in-the-same-layers) stays in the repository.
- **Peng, Kleinberg and Garg.** Their tests use text embedding models.
- **Allen's word codes**, already left to [the postscript](representations-allen-postscript.md).
- **Murphy and Brostow**, cross-model alignment. It belongs with the previous essay's convergence discussion.
- **The bilinear inset** (Pearce, Dooms et al.). In reserve. It fits after section 3 if the essay has room, since its feature directions came from SAEs.
- **The instruction experiment and the noise placebo** in the hybrid paper, and two of the three bullets of the proposed test.
- **The steering section** as a section. Its method and its two papers are in section 5, and its question is answered by the swap in section 6.

### Other approaches to weights considered

The term “weight-based” can hide three quite different operations. One can multiply the existing matrices, learn a factorization of them, or design a network whose matrices are easier to inspect. Keep the first in the main line, the second beside the name task, and the third in reserve.

- [Turner, Wu and Batson](https://transformer-circuits.pub/2026/interference_effectiveness_helpfulness/index.html), worked example and definitions. In their one-layer model the strongest direct token-to-logit connection from *IN* favours *utions*, which never follows it in the training set. The direct path including position has a different top vote. In completing *ACETYLCHOLINE* none of the direct, attention and MLP paths individually ranks the final E first. Their sum does. Use this if the toy diagonal matrix of section 1 seems too easy. Their effectiveness estimate uses the predictive distribution, and helpfulness also uses the observed target.
- [Gao et al.](https://arxiv.org/pdf/2511.13653), abstract and circuit-pruning setup. Training with many weights fixed at zero makes some small circuits inspectable at a cost in capability. [Yan et al.](https://arxiv.org/pdf/2608.03913), abstract, instead factor trained projections into two sparse factors. A circuit unit is then an intermediate coordinate chosen by the factorization. Neither operation licenses reading sparsity straight off an ordinary dense model.
- [Golimblevskaia et al.](https://arxiv.org/pdf/2510.14936), abstract and introduction. Interpreting an existing feature from its weights without fresh activation examples is distinct from discovering the feature without data. [Tiled SVD](https://arxiv.org/pdf/2608.06969), abstract and evaluation scope, adds a choice of how to partition the coordinates. A positive result on energy in a matrix's output leaves the behavioural question open. Keep these out of the main text.
