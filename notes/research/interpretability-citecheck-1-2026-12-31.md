# Cite-check 1: sections 1 and 2 of the interpretability essay outline (31 Dec 2026)

Checked: the statements that [the outline](interpretability-essay-outline.md), sections "1. Reading the weights" and "2. Interrupting a computation", attributes to Elhage et al. 2021, Wang et al. 2022, Cao et al. 2026 and Makelov, Lange and Nanda 2023.

All four sources were downloaded on 31 Dec 2026 and read as text: the Elhage HTML page converted to plain text, with its equation figures (embedded PNGs) extracted and read as images; the three arXiv PDFs via `pdftotext -layout`, with one page of Cao et al. also read as an image. Quotations are verbatim. Line-break hyphens from the PDFs are rejoined, and mathematical symbols that pdftotext scattered are written inline. The sections named in the outline were read in full, plus the appendices they point to. Not read: Elhage's interactive diagrams, Wang's Appendices J to M, most of Makelov's Appendices D and E, Cao's sections 4 and Appendices A to F. The outline's own numerical checks were not re-run.

The outline changed once during the check: a paragraph on the second route was added to section 2. It cites no source and is covered only by item 10 of the wording list.

Versions read: Elhage et al., the live page with its 2023 follow-up and correction notes. Wang et al., arXiv v1 of 1 Nov 2022, the only arXiv version. Cao et al., arXiv v2 of 1 Oct 2026. Makelov et al., arXiv v2 of 6 Dec 2023.

## Summary of verdicts

| # | Claim in the outline | Verdict | One-line note |
|---|---|---|---|
| E1 | The table $UO_jV_jE$ answers whether reading a token raises that token's score | **VERIFIED** | Their "OV circuit", $W_U W_{OV}^h W_E$ with $W_{OV}=W_OW_V$. |
| E2 | The table $E^\top Q_j^\top K_j O_i V_i E$ is a term of the attention score | **VERIFIED** | Their pure K-composition term is $\mathrm{Id}\otimes A^{h_k}\otimes(W_E^TW_{QK}^hW_{OV}^{h_k}W_E)$ with $W_{QK}=W_Q^TW_K$. Same matrix, same order, column-vector convention. |
| E3 | It is one term of the score before the softmax; key and query each hold several terms and every pair contributes | **VERIFIED** | Four groups: no composition, Q, K, and Q with K. In their models the expansion has no position terms at all, see E6. |
| E4 | A previous-token head shifts the key, so the position of $B$ is addressed by $A$ and supplies $B$ | **VERIFIED** | "The central trick to induction heads is that the key is computed from tokens shifted one token back." |
| E5 | "A mixture of weight analysis and runs on repeated random tokens" | **VERIFIED**, with a nuance | One random sequence "repeated three times", shown as an attention diagram. No numbers. The heads were picked from a weight score first. |
| E6 | "Their eigenvalue statistic is a heuristic" | **VERIFIED** | Their words are "summary statistic" and "working formalization". "Heuristic" is the outline's word. |
| E7 | Section titles; "stripped-down attention-only transformer", biases, normalization and positions set aside | **VERIFIED**, two small fixes | The section is titled "Detecting Copying Behavior". Their models keep position out of the residual stream, so positions are absent by design, not set aside. |
| W1 | Wang et al. "traced GPT-2 small" | **VERIFIED** | 26 heads in 7 classes. |
| W2 | The sentence "Ruth and Ben went shopping. Ben handed the bag to …" and the comparison "with Ruth as giver" | **CORRECTED** (not the paper's) | The paper's sentence is "When Mary and John went to the store, John gave a drink to". Its contrast for patching and ablation is three unrelated names, not a swapped giver. |
| W3 | "A test of a narrow template" | **VERIFIED** | 15 templates, single-token names, places and objects. |
| W4 | "One set of heads registers repetition. Some use the very shift just explained." | **VERIFIED**, with a nuance | Duplicate Token Heads and Induction Heads. Only the Induction Heads use Previous Token Heads, by key composition. Their output is used here as a position signal, not to copy $B$, and the authors did not check the weights. |
| W5 | "Others change the queries of heads that copy names, discouraging them from copying the repeated one" | **VERIFIED**; wording ambiguous | These are the S-Inhibition Heads, a separate class downstream of the repetition heads, not "others" among them. |
| W6 | "Backup heads step in when the main copiers are removed" | **VERIFIED** | "only 5% drop in logit difference". Eight heads, of mixed behaviour. Removal is mean ablation. |
| W7 | Three checks: "preserving performance with only the circuit, removing it, and checking for missing paths" | **CORRECTED** | The paper's three are faithfulness, completeness and minimality. The outline's list has no minimality, and "removing it" is not one of the three. |
| W8 | "The paper's hardest completeness tests expose gaps" | **VERIFIED** | Greedy search finds sets with incompleteness "up to 3.09 (87% of the original logit difference)". |
| C1 | Cao et al. §5.1: a joint decomposition of weights and activations | **VERIFIED** | ASPD, "Activation-Supported Parameter Decomposition". |
| C2 | Components in head 5.5 for names on the query side and tokens following names on the key side | **VERIFIED** | Components 164Q and 5897K of GPT-2 small head 5.5. |
| C3 | "Editing the pair suppresses the attention pattern" | **VERIFIED**, much thinner than it sounds | One prompt, one cell of the attention pattern, a heat map without numbers. No effect on the output was measured for this edit. The figure is in Appendix G, not §5.1. |
| C4 | "A more specific prediction than a label on a whole head" | **CORRECTED** (overstated) | The pair is more local than a head but coarser than induction: "token following a name", not the token after the same name. The authors list this as a limitation. It was found on the run, not predicted. |
| C5 | "The decomposition used activations, and the behavioural task was already known" | **VERIFIED** | Trained on 2B tokens of OpenWebText. "We started with the blueprint of the IOI circuit". |
| M1 | The toy example $h(x)=(x,0,x)$, $y=2h_2+h_3$, patch along $(1,1,0)/\sqrt2$ is adapted from theirs | **VERIFIED**; it is theirs exactly | $w_1=(1,0,1)$, $w_2=(0,2,1)$, the same direction, the same patched activation. Nothing was adapted except the letter $\Delta$. |
| M2 | Their terms for the two directions | **VERIFIED** | $h_1$ "causally disconnected", $h_2$ "dormant", $h_3$ "mediates the signal". |
| M3 | Patching each wire separately changes nothing; patching the third works by the ordinary route | **VERIFIED** | Stated in general in §3.2 and for $h_3$ in §3.3. |
| M4 | (omission) The toy alone shows a created path | **NOT FOUND**; the paper says the opposite | Footnote 4 and Appendix A.3: in a rotated basis the "illusory" direction is the faithful one. The verdict depends on taking the wires as given. |
| M5 | On the name task: "an illusory intervention inside an MLP and a much better supported one in the residual stream" | **VERIFIED** | Both at the last token, layer 8, both found by DAS. The MLP patch moves the log odds 46.7% and flips 4.2% of answers; the residual one 140.7% and 74.8%. |
| M6 | For the residual direction "they can check where the signal comes from and which heads use it" | **VERIFIED**, with a nuance | Written by the S-Inhibition heads (Appendix C, Fig. 20). The readers are the Name Movers taken from Wang et al.; the test is alignment with their query matrices and gradient. |
| M7 | (asked) §6 on fact editing | **VERIFIED**; not used in the outline | GPT2-XL, 40 fact pairs. Illusory patches change facts; rank-1 edits (ROME) are approximately 1-dimensional subspace interventions. |

---

## Elhage et al. 2021

**Citation.** Nelson Elhage, Neel Nanda, Catherine Olsson, Tom Henighan, Nicholas Joseph, Ben Mann, Amanda Askell, Yuntao Bai, Anna Chen, Tom Conerly, Nova DasSarma, Dawn Drain, Deep Ganguli, Zac Hatfield-Dodds, Danny Hernandez, Andy Jones, Jackson Kernion, Liane Lovitt, Kamal Ndousse, Dario Amodei, Tom Brown, Jack Clark, Jared Kaplan, Sam McCandlish, Chris Olah, "A Mathematical Framework for Transformer Circuits", Transformer Circuits Thread (Anthropic), published 22 December 2021. https://transformer-circuits.pub/2021/framework/index.html. The first three authors are marked "Core Research Contributor". The page carries two later notes by Chris Olah, "Summary of Follow-Up Research" ("as of February 2023") and "Correction: Attention Head Composition Diagram".

### E1. The table $UO_jV_jE$

**Verdict: VERIFIED.** Section "Splitting Attention Head terms into Query-Key and Output-Value Circuits":

> "$W_UW_{OV}^hW_E$ — We call this matrix the “Output-Value (OV) circuit.” It describes how a given token will affect the output logits if attended to."

Notation appendix, "Variable Definitions": "$W^h_{OV} = W^h_{O}W^h_{V}$ [parameter, low-rank]". So their $W_UW_{OV}^hW_E$ is the outline's $UO_jV_jE$.

### E2. The table $E^\top Q_j^\top K_j O_i V_i E$

**Verdict: VERIFIED.** The expansion is in the equation figure of section "Path Expansion of Attention Scores QK Circuit" (an image in the page, read as an image). It gives, for a second-layer head $h$,

$$C^{h\in H_2}_{QK}=\mathrm{Id}\otimes\mathrm{Id}\otimes\left(W_E^TW_{QK}^hW_E\right)+\sum_{h_q\in H_1}A^{h_q}\otimes\mathrm{Id}\otimes\left(W_E^T{W_{OV}^{h_q}}^TW_{QK}^hW_E\right)+\sum_{h_k\in H_1}\mathrm{Id}\otimes A^{h_k}\otimes\left(W_E^TW_{QK}^hW_{OV}^{h_k}W_E\right)+\sum_{h_q\in H_1}\sum_{h_k\in H_1}A^{h_q}\otimes A^{h_k}\otimes\left(W_E^T{W_{OV}^{h_q}}^TW_{QK}^hW_{OV}^{h_k}W_E\right).$$

The figure's caption for the third group: "These terms correspond to pure **K-composition**. A previous attention head is used to generate part of the key, but the query side is the first layer direct path."

**Their notation and conventions.**

- Notation appendix: "$W^h_{QK} = W^h_{Q^T}W^h_{K}$" (the superscript is a typo for ${W^h_Q}^T W^h_K$; the body has "$A = \text{softmax}(x^T W_Q^T W_K x)$"). So $W_E^TW_{QK}^hW_{OV}^{h_k}W_E=E^\top Q_j^\top K_jO_iV_iE$, with the outline's $j$ their $h$ (second layer) and the outline's $i$ their $h_k$ (first layer).
- Shapes: "$W_E$ [$d_\text{model}$, $n_\text{vocab}$] Token embedding", "$W_U$ [$n_\text{vocab}$, $d_\text{model}$]", "$W^h_Q, W^h_K, W^h_V$ [$d_\text{head}$, $d_\text{model}$]", "$W^h_O$ [$d_\text{model}$, $d_\text{head}$]". So $E$ has a column per token and vectors are columns, as in the outline.
- Tensor notation: "Each term will be of the form $A_q \otimes A_k \otimes W$ where $x (A_q \otimes A_k \otimes W) y = A_q^T x W y A_k$, meaning that $A_q$ describes the movement of query-side information between tokens, $A_k$ describes the movement of key-side information between tokens, and $W$ describes how they product together to form an attention score."
- The rows of the token-by-token table are query tokens: "each entry describes how much a given query token "wants" to attend to a given key token" (said of the one-layer table $W_E^T W_{QK}^h W_E$).
- They write no $1/\sqrt{d_k}$. The outline's score formula has it. That is the outline's own formula, not an attribution.
- Attention pattern notation: "$A^h = \text{softmax}^*( t^T \cdot C_{QK}^h t )$", with "$\text{softmax}^*()$ … Softmax with autoregressive mask".

### E3. One term among several, before the softmax

**Verdict: VERIFIED.** Same section:

> "But for the second layer QK-circuit, both Q-composition and K-composition come into play, with previous layer attention heads potentially influencing the construction of the keys and queries. … We can write this down as a product, with the first layer both on the "key side" and "query side." Then we apply our path expansion trick to the product."

The figure's first line shows the product: the query side is the direct path plus one term per first-layer head, the key side likewise, and $W^h_{QK}$ sits between them. With $n$ first-layer heads the product has $(1+n)^2$ terms. The outline's "every pair of them contributes" is exact.

### E4. The shifted key

**Verdict: VERIFIED.** Section "How Induction Heads Work":

> "The central trick to induction heads is that the key is computed from tokens shifted one token back. The query searches for "similar" key vectors, but because keys are shifted, finds the next token."

> "The minimal way to create an induction head is to use K-composition with a previous token head to shift the key vector forward one token. This creates a term of the form $\text{Id} \otimes A^{h_{-1}} \otimes W$ in the QK-circuit (where $A^{h_{-1}}$ denotes an attention pattern attending to the previous token). If $W$ matches cases where the tokens are the same — the QK version of a "copying matrix" — then this term will increase attention scores when the previous token before the source position is the same as the destination token."

Section "Function of Induction Heads" gives the pattern as "Two layer model induction head: [a][b] … [a] → [b]".

### E5. Weight analysis and runs on repeated random tokens

**Verdict: VERIFIED, with a nuance.** Section "Function of Induction Heads":

> "Given that we believe induction heads are attending to previous copies of the token and shifting forward, they should be able to do this on totally random repeated patterns. This is likely the hardest test one can give them, since they can't rely on normal statistics about which tokens typically come after other tokens. Since the tokens are uniformly sampled random tokens from our vocabulary, we represent the nth token in our vocabulary as <n>, with the exception of the special token <START>."

Caption: "Attention heads are shown acting on a random sequence of tokens, repeated three times."

Nuances for the writer:

- The random-token run is an interactive attention diagram of one sequence. The paper reports no attention percentages and no logit differences for it. Its conclusion is "This seems like pretty strong evidence that our hypothesis of induction heads is right."
- The order was weights first. Section "Checking the Mechanistic Theory": "We originally looked at these attention heads because they had larger than random chance K-composition, and now we've come back to look, in part, at the K-composition term."
- The weight score that picked the heads was normalized. Section "Analyzing a Two-Layer Model", "Correction": "This is measured by looking at the Frobenius norm of the product of the relevant matrices, divided by the norms of the individual matrices. … for K-Composition $||W_{QK}^{h_2}W_{OV}^{h_1}||_F / (||W_{QK}^{h_2}||_F ||W_{OV}^{h_1}||_F)$ … By default, we subtract off the empirical expected amount for random matrices of the same shapes". This is the same kind of normalization as the cosine that the outline's "head the weights overrated" turns on.
- That diagram had a bug, corrected in a note. "Correction: Attention Head Composition Diagram": "there is more attention head composition going on in that model than it seemed." And: "The main addition is that two of the induction heads also rely on a head which attends to the last several tokens, rather than just the previous token." This parallels the outline's second route through head 0, and could be cited there.
- They also showed the heads on natural text, "the first paragraph of Harry Potter and the Philosopher's Stone", and cautioned: "looking at attention patterns on a single piece of text — especially a well-known paragraph like this one — can't give us very high confidence as to how these heads behave in generality."

### E6. The eigenvalue statistic is a heuristic

**Verdict: VERIFIED.** The statistic is $\sum_i\lambda_i/\sum_i|\lambda_i|$ over the eigenvalues of a token-by-token matrix (figure axis labels in "Detecting Copying Behavior" and "Checking the Mechanistic Theory"). Section "Detecting Copying Behavior":

> "One can even collapse that down further and get a histogram of how many of the attention heads are copying (if one trusts the eigenvalues as a summary statistic)"

> "Positive eigenvalues still mean that the matrix is, in some sense, "copying on average", and they're still quite strong evidence of copying in that they seem improbable by default and empirically seem to align with copying. But they shouldn't be considered a dispositive proof that a matrix is copying in all senses one might reasonably mean."

> "For the purposes of this paper, we'll continue to use the eigenvalue-based summary statistic. We don't think it's perfect, but it seems like quite strong evidence of copying, and empirically aligns with manual inspection and other definitions."

Section "Checking the Mechanistic Theory":

> "Although we're not confident that the eigenvalue summary statistic from the Detecting Copying section is the best possible summary statistic for detecting "copying" or "matching" matrices, we've chosen to use it as a working formalization. If we think of our attention heads as points in a 2D space of QK and OV eigenvalue positivity, all the induction heads turn out to be in an extreme right hand corner."

The figure there plots, for each second-layer head, the positivity of $W_UW^h_{OV}W_E$ against the positivity of $W_E^TW^h_{QK}W^{h_{-1}}_{OV}W_E$. So the outline's two tables are exactly the two matrices their check uses. They never call the statistic a "heuristic". If the prose quotes, use "summary statistic".

### E7. Sections and model simplifications

**Verdict: VERIFIED, two small fixes.**

- The section is titled "Detecting Copying Behavior", not "Detecting Copying". The authors themselves refer to it as "the Detecting Copying section".
- "Model Simplifications": "we focus on “attention-only” transformers, which don't have MLP layers"; "We do not consider biases"; "We also ignore layer normalization."
- Positions are not "set aside" in their treatment. They are absent from the residual stream by design. "Model Details": "We use a positional mechanism similar to Press et al., adding sinusoidal embeddings immediately before multiplying by $W_Q$ and $W_K$ to produce queries and keys." "Pointer Arithmetic with Positional Embeddings": "Our models use a slightly unusual positional mechanism … which doesn't put positional information into the residual stream."
- This matters for the outline's own checkpoint, which has learned additive positions. The same appendix: "We observed at least one case in GPT-2 where an induction head was implemented using this approach, instead of the one described above. First, an attention head attended to a similar token, returning its positional embedding. Next, a query vector for another attention head was constructed with q-composition, rotating the positional embedding forward one token." A model with positions in the residual stream has a second way to build the head, and more terms in the expansion than the four groups above.

### Details for prose

- **Models.** "Model Details": "The models used as examples in this paper are zero, one, and two layer decoder-only, attention-only transformers. For all models, $d_\text{model} = n_\text{heads} * d_\text{head}$, typically with $n_\text{heads}=12$ and $d_\text{head}=64$, but also with one explicitly noted example where $n_\text{heads}=32$ and $d_\text{head}=128$." So the analysed two-layer model has 12 heads per layer and width 768, against the outline's 8 per layer. "Models have a context size of 2048 tokens". The 32-head model appears only in the one-layer skip-trigram tables.
- **Scale of the tables.** "Summarizing OV/QK Matrices": "They are 50,000 × 50,000 matrices, but only rank $d_\text{head}$ (64 or 128)."
- **What they found in the two-layer model.** "Analyzing a Two-Layer Model": "Small two-layer models seem to often (though not always) have a very simple structure of composition, where the only type of composition is K-composition between a single first layer head and some of the second layer heads." The first-layer head "primarily attends to the previous token, and to a lesser extent the present token and the token two back." After the correction, see E5.
- **Behaviour of an induction head when there is no match.** "Function of Induction Heads": "Induction heads search over the context for previous examples of the present token. If they don't find it, they attend to the first token (in our case, a special token placed at the start), and do nothing."
- **One-layer baseline.** "Detecting Copying Behavior": "It appears that 10 out of 12 heads are significantly copying!"
- **The frozen-attention idea** that the outline uses in section 4 is here too. "OV and QK Independence (The Freezing Attention Patterns Trick)": "you replace the attention patterns with the "frozen" attention patterns you collected the first time. This gives you a function where the logits are a linear function of the tokens!"
- **Their own caveat on the narrowness of the name task**, from the 2023 note: "A paper by Wang et al. described a complex circuit of attention heads (however it is only analyzed on a narrow sub-distribution)."

---

## Wang et al. 2022

**Citation.** Kevin Wang, Alexandre Variengien, Arthur Conmy, Buck Shlegeris, Jacob Steinhardt (Redwood Research; Steinhardt also UC Berkeley), "Interpretability in the Wild: a Circuit for Indirect Object Identification in GPT-2 small", arXiv:2211.00593v1, 1 November 2022. Published at ICLR 2023: Makelov et al.'s reference list gives "In The Eleventh International Conference on Learning Representations, 2023. URL https://openreview.net/forum?id=NpsVSN6o4ul", and an OpenReview title search returns a record with venue "ICLR 2023". All quotations below are from arXiv v1. The ICLR text was not read (the OpenReview forum page asks for a browser challenge).

### W1. GPT-2 small

**Verdict: VERIFIED.** Abstract: "we bridge this gap by presenting an explanation for how GPT-2 small performs a natural language task called indirect object identification (IOI). Our explanation encompasses 26 attention heads grouped into 7 main classes, which we discovered using a combination of interpretability approaches relying on causal interventions." §2: "GPT-2 small is a decoder-only transformer with 12 layers and 12 attention heads per attention layer."

### W2. The example sentence and its contrast

**Verdict: CORRECTED.** The outline's "Ruth and Ben went shopping. Ben handed the bag to …" is not in the paper. It does not say it is, but a reader of the essay may take it for the paper's sentence.

The paper's sentences:

- §1 and §3: "In IOI, sentences such as “When Mary and John went to the store, John gave a drink to” should be completed with “Mary”."
- §2: "A sentence containing indirect object identification (IOI) has an initial dependent clause, e.g “When Mary and John went to the store”, and a main clause, e.g “John gave a bottle of milk to Mary”."
- §4.4, the adversarial example: "“John and Mary went to the store. Mary had a good day. John gave a bottle of milk to”".
- Appendix E, Figure 14, lists the 15 templates, for example "Then, [B] and [A] went to the [PLACE]. [B] gave a [OBJECT] to [A]".

The outline's contrast "a version with Ruth as giver" is not the paper's contrast. The paper patches from, and averages over, sentences with three unrelated names. §2.1: "all knockouts are performed in a modified $p_{IOI}$ distribution called $p_{ABC}$. It relies on the same generation procedure, but instead of using two names (IO and S) it used three unrelated random names (A, B and C)." §3.1: "We will always take $x_{orig}$ to be a sample from $p_{IOI}$, and $x_{new}$ the corresponding sample from $p_{ABC}$". A sentence with the roles swapped appears only as one of six datasets in Appendix A ("IO←S2 replacement: we make IO become the subject of the sentence and S the indirect object."). The pair with the two names in swapped order is Makelov et al.'s (see M5).

The paper's measure is the one the outline names. §2: "Logit difference measures the difference in logit value between the two names, where a positive score means the correct name (IO) has higher probability."

### W3. A narrow template

**Verdict: VERIFIED.** §2: "We create dataset samples for IOI using 15 templates (see Appendix E) with random single-token names, places and items." Appendix E: "Each name was drawn from a list of 100 English first names, while the place and the object were chosen among a hand-made list of 20 common words. All the words chosen were one token long". The outline's "test of a narrow template" is the outline's framing. The paper calls the task "linguistically meaningful" and says, in §5, "these highly detailed (though narrow) examples are crucial".

### W4. Heads that register repetition, some by the shift

**Verdict: VERIFIED, with a nuance.** §3:

> "Duplicate Token Heads identify tokens that have already appeared in the sentence. They are active at the S2 token, attend primarily to the S1 token, and signal that token duplication has occurred by writing the position of the duplicate token."

> "Induction Heads perform the same role as the Duplicate Token Heads through an induction mechanism. They are active at position S2, attend to token S1+1 (mediated by the Previous Token Heads), and their output is used both as a pointer to S1 and as a signal that S is duplicated."

Appendix D: "Induction Heads rely on key composition with Previous Token Heads to recognize patterns of the form [A] [B] ... [A]. In the context of IOI, the repeated token [A] is S2. We thus searched for heads directly affecting Induction Heads keys at the S1+1 position (the [B] token in the general pattern). For this, we used path patching. … We identify two main heads causing a decrease in logit difference (and thus contributing positively to the logit difference): 4.11 and 2.2. These heads pay primary attention to the previous token."

Heads by class, Figure 2: Previous Token Heads 2.2, 4.11; Duplicate Token Heads 0.1, 3.0 (0.10); Induction Heads 5.5, 6.9 (5.8, 5.9); S-Inhibition Heads 7.3, 7.9, 8.6, 8.10; Name Mover Heads 9.9, 9.6, 10.0; Negative Name Mover Heads 10.7, 11.10; Backup Name Mover Heads 9.0, 9.7, 10.1, 10.2, 10.6, 10.10, 11.2, 11.9. Heads in brackets are the "fuzzy" ones of Appendix C. The notation is layer.head, counted from zero.

Nuances:

- Only the Induction Heads use the shift. The Duplicate Token Heads attend from S2 straight to S1. The task brief's phrase "some duplicate-token/induction heads use previous-token information" should read "the induction heads".
- Here the induction heads use the address but not the copy. §3.3: "Moreover, in the context we study, Induction Heads perform a different function compared to what was described in their original discovery. In our circuit, Induction Heads’ outputs are used as positional signals for S-Inhibition values. We did not investigate how this mechanism was implemented." §1: "We found known structures (specifically induction heads (Elhage et al., 2021)) that were used in unexpected ways."
- The evidence for the shift is causal and behavioural, not from weights. §3.3: "For Induction Heads, we would perform the more thorough parameter analysis in Elhage et al. (2021) to validate the copying and key composition properties at the parameter level." This is under "Missing validations and caveats", "checks that we omitted due to time constraints". It is the gap that Cao et al. address, and a good bridge to them.
- Appendix D also rules out the other route: "Olsson et al. (2022) also describes an induction mechanism relying on query composition in GPT-2. We performed path patching to investigate heads influencing the Induction Heads queries at the S2 position, but did not find any significant effect."

### W5. Heads that change the name copiers' queries

**Verdict: VERIFIED; the wording is ambiguous.** §3: "S-Inhibition Heads remove duplicate tokens from Name Mover Heads’ attention. They are active at the END token, attend to the S2 token, and write in the query of the Name Mover Heads, inhibiting their attention to S1 and S2 tokens." §3.2: "Heads 7.3, 7.9, 8.6, 8.10 directly influence the Name Mover Heads’ queries, causing a significant drop in logit difference through this path." And: "Patching these heads leads to a greater probability on S1 (and thus less on IO). We therefore call these heads S-Inhibition Heads, since their effect is to decrease attention to S1."

The outline's sequence "One set of heads registers repetition. Some … Others change the queries" can be read as making the S-Inhibition heads a subset of the repetition heads. They are a third class. They sit at the last token and read the repetition heads' output through their values (§3.3: "S-Inhibition heads output information about the position of S1 but don’t attend to it directly. They thus must rely on the output of other heads through value composition").

What they write. §3.2: "We discovered two signals through which S-Inhibition Heads do this. The first, the token signal, contains the value of the token S and causes Name Mover Heads to avoid occurrences of that token. The second, the position signal, contains information about the position of the S1 token, causing Name Mover Heads to avoid the S1 position no matter the value of the token at this position. … Both effects matter, but position signals have a greater effect than token signals." Appendix A: "the logit difference can be well approximated by $2.31S_{pos} + 0.99S_{tok}$, with a mean error of 7% relative to the baseline logit difference." The dominant signal is a position, which is why Makelov et al. look for a position direction.

"Heads that copy names" is right. §3.1: "We hypothesize that these heads (i) attend to the correct name and (ii) copy whatever they attend to. We therefore call these heads Name Mover Heads." "All three Name Mover Heads have a copy score above 95%, compared to less than 20% for an average head."

### W6. Backup heads

**Verdict: VERIFIED.** §3.4:

> "To make sure that we didn’t miss any copies, we knocked out all the Name Mover Heads at once. To our surprise, the circuit still worked (only 5% drop in logit difference). After the knockout, we found the new heads directly affecting the logits using the same path patching experiment from Section 3.1. These new heads compensate for the loss of Name Movers Heads by replacing their role."

§3: "Backup Name Mover Heads do not normally move the IO token to the output, but take on this role if the regular Name Mover Heads are knocked out."

Details that qualify "step in":

- The eight are a mixed lot. §3.4: "4 heads show a close resemblance to Name Mover Heads, 2 heads equally attend to IO and S and copy them, 1 head pays more attention to S1 and copies it, and 1 head seems to track and copy subjects of clauses, copying S2 in this case." Appendix F: "We arbitrarily chose to keep the eight heads that were not part of any other groups, and affected the logit difference with an effect size above the threshold of 2%."
- The negative heads change too. Appendix F: "the Negative Name Mover Heads have a less negative effect on logit difference, and 10.7 even has a positive effect on the logit difference after the knockout."
- The cause is a guess. §3.4: "We hypothesize that this compensation phenomenon is caused by the use of dropout during training." Appendix F: "Both the reason and the mechanism of this compensation effect are still unclear."
- "Knocked out" means mean ablation, not zeroing. See Details for prose.

The outline's gloss, that removal measures what the rest of the model does without a part, is the outline's. The paper's nearest sentence is §1: "This complicates the search for complete mechanisms, as different model structure is found when some components are ablated."

### W7. The three checks

**Verdict: CORRECTED.** The outline's "preserving performance with only the circuit, removing it, and checking for missing paths" does not match the paper's three criteria. §1:

> "These criteria are faithfulness (the circuit can perform the task as well as the whole model), completeness (the circuit contains all the nodes used to perform the task), and minimality (the circuit doesn’t contain nodes irrelevant to the task)."

Definitions, §4, with $F(C)$ the mean logit difference when everything outside $C$ is knocked out:

- Faithfulness: "asks that $C$ has similar performance to the full model $M$, as measured by $|F(M) − F(C)|$."
- Completeness, §4.1: "for every subset $K ⊆ C$, the incompleteness score $|F(C \setminus K) − F(M \setminus K)|$ should be small. In other words, $C$ and $M$ should not just be similar, but remain similar under knockouts."
- Minimality, §4.2: "whether for every node $v ∈ C$ there exists a subset $K ⊆ C \setminus \{v\}$ that has high minimality score $|F(C \setminus (K ∪ \{v\})) − F(C \setminus K)|$."

So the first of the outline's three is faithfulness and the third is completeness. The middle one, "removing it", is not a criterion. Removing parts of the circuit from both the circuit and the whole model, and comparing, is how completeness is tested. Minimality, that each head is needed in some context, is missing from the outline.

### W8. The hardest completeness tests

**Verdict: VERIFIED.** §4.1:

> "All results are shown in Figure 6a. The first two methods of sampling $K$ suggested to us that our circuit was complete, as every incompleteness score computed with those methods was small. However, the third resulted in sets $K$ that had high incompleteness score: up to 3.09 (87% of the original logit difference). These greedily-found sets were usually not semantically interpretable (containing heads from multiple categories), and investigating them would be an interesting direction of future work."

The three ways of choosing $K$: uniformly random subsets of the circuit, a whole class of heads, and a greedy search that maximizes the score. Abstract: "Though these criteria support our explanation, they also point to remaining gaps in our understanding." §1: "Our circuit shows significant improvements compared to a naïve (but faithful) circuit, but fails to pass the most challenging tests." §4.3: "when we applied the greedy heuristic to optimize for the incompleteness score, both circuits have similarly large incompleteness scores."

### Details for prose

- **Task.** §1: "of the two names in the sentence, predict the name that isn’t the subject of the last clause." The algorithm, §3: "1. Identify all previous names in the sentence (Mary, John, John). 2. Remove all names that are duplicated (in the example above: John). 3. Output the remaining name."
- **Baseline performance.** §2: "Over 100,000 dataset examples, GPT-2 small has mean logit difference of 3.56 (IO predicted over S 99.3% of the time), and mean IO probability of 49%." Figure 8 prints 3.55 and "0.7%" for the same distribution.
- **Size of the circuit.** §1: "We discover a circuit of 26 attention heads–1.1% of the total number of (head, token position) pairs–that completes the bulk of this task."
- **Faithfulness number.** §4: "For the circuit $C$ from Figure 2, we find that $|F(M) − F(C)| = 0.46$, or only 13% of $F(M) = 3.56$. In other words, $C$ achieves 87% of the performance of $M$." Note that 87% also appears in W8 as the worst incompleteness. The two are different quantities.
- **What "removing" a head means.** §2.1: "0 is an arbitrary value, and subsequent nodes might rely on the average activation value as an implicit bias term. Perhaps because of this, we find zero ablation to lead to noisy results in practice. To address this, we instead knockout nodes through mean ablation: replacing them with their average activation value across some reference distribution". "Mean-ablations remove the information that varies in the reference distribution (e.g. the value of the name outputted by a head) but will preserve constant information (e.g. the fact that a head is outputting a name)." And: "we compute the mean of a node across samples of the same template." This backs the outline's sentence that each kind of removal specifies a different alternative.
- **Path patching**, the outline's "change what reaches one particular reader". §3.1: "Given inputs $x_{orig}$ and $x_{new}$, and a set of paths $P$ emanating from a node $h$, path patching runs a forward pass on $x_{orig}$, but for the paths in $P$ it replaces the activations for $h$ with those from $x_{new}$. In our case, $h$ will be a fixed attention head and $P$ consists of all direct paths from $h$ to a set of components $R$, i.e. paths through residual connections and MLPs (but not through other attention heads)". Appendix B: "we additionally compute this logit difference as an average over $N > 200$ pairs".
- **Name movers.** §3.1: "the average attention probability of all heads over $p_{IOI}$ is 0.59"; correlation between attention on a name and writing in its direction "ρ > 0.81, N = 500".
- **What was not touched.** §3: "In all of our experiments, we do not intervene on MLPs, layer norms, or embedding matrices". "we found that knocking out each MLP individually led to good task performance, except for the first layer. However, knocking out all MLPs after the first layer makes the model unable to perform the task (Appendix J)."
- **Test on repeated random tokens**, parallel to the outline's run. Appendix H: "We run GPT-2 small on sequences of 100 tokens sampled uniformly at random from GPT-2’s token vocabulary. Each sequence A was duplicated to form AA". §3.3: "Previous Token Heads attend primarily to the previous token and 2 Induction Heads demonstrate both prefix-matching and copying."
- **A prediction from the circuit.** §4.4: duplicating the IO name as well "causes the model to predict S over IO 23% of the time"; Figure 8 gives logit difference 1.23 against 3.55, and "23.4%". The authors add: "those examples are simple enough that they could have been found without our circuit with enough effort."
- **Minimality.** §4.2: "all have a nontrivial impact (at least 1% of the original logit difference)."

---

## Cao et al. 2026

**Citation.** Tue M. Cao, Lisiane Pruinelli, My T. Thai (University of Florida; Cao and Thai in Computer and Information Science and Engineering, Pruinelli in the College of Nursing), "Weights Read and Write Features: Scalable Parameter Decomposition Grounded in Activation Space", arXiv:2609.37731v2 [cs.LG], submitted 29 September 2026, revised 1 October 2026. The arXiv comment field says "preprint". No venue. Code: https://github.com/tue147/weights-read-write. Method name: **Activation-Supported Parameter Decomposition (ASPD)**.

### C1. A joint decomposition of weights and activations

**Verdict: VERIFIED.** Abstract: "We introduce Activation-Supported Parameter Decomposition (ASPD), which jointly decomposes activation and parameter spaces and grounds each learned weight component in the activation features it reads or writes."

How it works, §3.1 and §3.3. Each weight matrix $W$ is written with rank-one components "$P_c = u_c v_c^⊤$" and a gate: "$e_{t,c} = g_{t,c}(X)(v_c^⊤ x_t)$, $ŷ_t = \sum_c e_{t,c} u_c$". "The direction $v_c$ determines what information the component reads, $g_{t,c}$ determines when it is active, and $u_c$ determines what information it writes to the downstream activation." The gate is tied to a sparse feature of the residual stream: "We set $C = F$ and learn a shared sparse encoder … The same latent coordinate defines activation feature $c$ and gates weight component $c$". "In our implementation, $g^s$ is a per-token BatchTopK encoder (Bussmann et al., 2024). We use $ϕ(s) = I[s > 0]$ … so each weight component is either active or ablated at a token." The loss is a reconstruction of the matrix's output plus a reconstruction of the activations (Eqs. 6 to 8).

So a component is a rank-one piece of a weight matrix together with a learned, input-dependent switch. It is not a direction read off the weights alone.

### C2. The two components in head 5.5

**Verdict: VERIFIED.** §5.1:

> "In induction head H5.5, we found component 164Q activates on “names” and 5897K on “tokens following names”; removing this pair suppresses the induction attention pattern."

The model is GPT-2 small. §5: "we train ASPD jointly across all 72 weight matrices of GPT-2 small, with 6,144 components per matrix and 442,368 weight components in total." Appendix G.1: "We denote H8.6 as the 6th attention head at layer 8 of GPT2s." The labels "names" and "token followed a name" are the authors' readings of the texts on which a component fires (Figure 9 shows the examples).

### C3. Editing the pair suppresses the attention pattern

**Verdict: VERIFIED, but the evidence is one heat map.** Appendix G.2, "Induction heads":

> "We analyzed the attention pattern of H5.5 at position Q : 9(John) − K : 4(went) that exhibits the induction behavior in Figure 9. We found that 164Q (“names”) and 5897K (“token followed a name”) contribute the most to the attention position, and editing them removed the induction pattern entirely."

Figure 9 caption: "QK circuit at position Q : 9(John) − K : 4(went) of H5.5 (“induction head”). We observed that components 164Q (“names”), 5897K (“token followed a name”) contribute strongly to the attention pattern and ablating those components suppress the “induction” attention pattern."

What was edited, Appendix G.1, "QK weight editing": "we define an edit by deleting components from a parameter. For $E_Q$ a set of components of $Q$ and $E_K$ a set of components of $K$, we set $W^Q_{edit} = W_Q − \sum_{c∈E_Q} P^Q_c$, $W^K_{edit} = W_K − \sum_{c∈E_K} P^K_c$, and recompute the pattern of head $h$ from the edited matrices … We then report $∆pattern(edit) = pattern − pattern_{edit}$, which represents how the pattern changes under the edit." §5.1 calls it "directly removing this QK component pair from the frozen weights".

What was measured: the attention pattern of head 5.5 on one prompt. Appendix G: "We use the original prompt “When Mary and John went to the store, John gave a drink to”." Figure 9 (read as an image) shows the unmodified pattern beside the difference after "Remove 164Q, 5897 K", with the cell from "John" (position 9) to "went" (position 4) circled. There is no number, no second prompt, no random-pair control, and no effect on the logit difference for this edit.

Location: the outline cites §5.1. §5.1 has the sentence. Its own figure (Figure 2) shows the analogous edit in the S-inhibition head 8.6, not 5.5. The 5.5 edit is Figure 9 in Appendix G.

### C4. "A more specific prediction than a label on a whole head"

**Verdict: CORRECTED (overstated).** Two points.

First, the component is coarser than the mechanism. An induction head must match the query token to the token before the key. The components found say "a name" and "a token after a name". §5.1: "The decomposition does not isolate every mechanism at the finest possible granularity. For example, H5.5 contains a component representing “token following a name” rather than the more specific “token after John” signal, and several similarly behaving components remain only partially understood." Appendix G.2: "Limitation: our method did not learn the component that specifically represents the “token after John” signal, making our explanation here less localized compared to what we would want". Taken literally, the pair predicts attention from any name to the token after any name.

Second, it was not a prediction. The pair was chosen as the largest contributors to one attention cell on the run. Appendix G.1, "QK contribution": "contrib$^{QK}_h(c_1, t_1; c_2, t_2) = \frac{1}{\sqrt{d_h}} e_{c_1}(x_{t_1})\, e_{c_2}(x_{t_2}) ⟨u^h_{c_1}, u^h_{c_2}⟩$", which uses the activations on that prompt.

What can be said: the decomposition locates a part of the head's query and key matrices whose removal takes away the attention on that example, and gives each part a label from the text it fires on.

One point in the paper helps the outline's argument. Appendix I: "The causal effect between two components $c_1$, $c_2$ is controlled by both the activation space at which they fire and their geometry … We therefore score a component pair by the corpus average of its first-order contribution rather than by pure cosine similarity." §3.4, Eq. 9: "Interact$(c_1, c_2) = E_{X,t}[g_{t,c_2}(X)\, e_{t,c_1}] ⟨u_{c_1}, v_{c_2}⟩$ … The first factor measures whether the two components participate on the same data, while $⟨u_{c_1}, v_{c_2}⟩$ measures whether the information written by $c_1$ aligns with the direction read by $c_2$." This is the outline's product of a connection and what arrives, stated by the authors.

### C5. Activations used; task already known

**Verdict: VERIFIED.** Appendix C.3: "we use the same 2B training tokens (OpenWebText at sequence length 512, batch size 16, 250k steps, bf16, data-parallel over 4 GPUs) … We enforce the sparsity using BatchTopK with k = 32 at every matrix." Appendix G.2: "We started with the blueprint of the IOI circuit (see Figure 1 or Figure 2 in Wang et al. (2022))". §1: "Without training on circuit labels, ASPD recovers weight components corresponding to known computations". So the decomposition was trained without the task, and the analysis was steered by the known circuit.

### Details for prose

- **The link from the previous-token head.** Appendix G.2: in head 4.11, components "2774V (“John”, top-1) and 341V (“names”, top-8) fire on 3(John). Those components contribute the most to the components 5608O (“follow names like “John”, “James”, “Joan”, etc.”) and 5690 (“follow a name”) respectively on 4(went), signaling that the head moves the information of “previous token is name” and “previous name is John” to the residual stream". Figure 8 caption: "Component 5690O H4.11 (“tokens followed a name”) … contributes strongly to the component 5897V H5.5 (“tokens followed a name”)." So a name-specific write exists in 4.11 (5608O), but the pair edited in 5.5 is the generic one.
- **Position numbering.** In the prompt, 1 is "Mary", 3 and 9 are "John", 4 is "went", 13 is "to".
- **The edit shown in the main text.** §5.1 and Figure 2: "Within H8.6, components 14Q and 101K … contribute strongly to the S-inhibition attention pattern. Figure 2 shows the effect of directly removing this QK component pair from the frozen weights: the S-inhibition attention pattern is substantially suppressed."
- **The authors' own claim of what the edits show.** §5.1: "This direct intervention provides causal evidence for the identified parameter-level mechanism, while attribution patching and behavioral probes provide supporting evidence."
- **Limits they state.** Appendix G.2: "There are likely many components that we did not fully understand in the fire pattern; for example, there are many different “token followed a name” components, but only a few of them are important." "We did not explore how the circuit works on the ABC prompt".
- **Component numbers are unreliable in the text.** The key-side component of 5.5 is "5897K" in §5.1, Figure 1 and Figure 9. The value-side one is "5897V" in Figure 8 and its caption, "4897V" in the Figure 10 caption, and "5890V" in Appendix G.2. The output components are "228, 665, 729" in Figure 1 and "7290O" in the Figure 10 caption. Cite 164Q and 5897K and leave the others out.
- **Layer normalization** is ignored in the cross-layer scores. Appendix G.1: "we report the un-normalised composition $⟨u_{c_1}, v_{c_2}⟩$ rather than folding that LayerNorm into the read direction."

---

## Makelov, Lange and Nanda 2023

**Citation.** Aleksandar Makelov, Georg Lange (both SERI MATS, equal contribution), Neel Nanda, "Is This the Subspace You Are Looking for? An Interpretability Illusion for Subspace Activation Patching", arXiv:2311.17030v2, submitted 28 November 2023, revised 6 December 2023. The arXiv comment field says "NeurIPS 2023 Workshop on Attributing Model Behavior at Scale". An OpenReview title search also returns a record with venue "ICLR 2024 poster". The ICLR text was not read. Code: https://github.com/amakelov/activation-patching-illusion.

### M1. The toy example

**Verdict: VERIFIED. The outline's example is theirs exactly, not an adaptation.** §3.3, "The Illusion in a Toy Model":

> "consider a network $M$ that takes in an input $x ∈ R$, computes a three-dimensional hidden representation $h = xw_1$, and then a real-valued output $y = w_2^T h$. Define the weights to be $w_1 = (1, 0, 1)$, and $w_2 = (0, 2, 1)$ and observe that $M(x) = x$, i.e. the network computes the identity function: $x ↦ h = (x, 0, x) ↦ y = 0 × x + 2 × 0 + 1 × x = x$."

> "However, patching along the sum of the causally disconnected direction $h_1$ and the dormant direction $h_2$ represented by the unit vector $v_{illusory} = (\frac{1}{\sqrt2}, \frac{1}{\sqrt2}, 0)$ has the same effect: using Equation 1, patching from $x′$ into $x$ along $v_{illusory}$ results in the hidden activation $h^{patched} = (\frac{x + x′}{2}, \frac{x′ − x}{2}, x)^⊤$ which when multiplied with $w_2$ gives the final output $2 × \frac{x′ − x}{2} + 1 × x = x′$."

The patch rule is their Equation 1, §3.1: "patching from A into B along $v$ results in the patched activation $act_B^{patched} = act_B + (p_A − p_B)v$", with $p_A = v^⊤ act_A$. The outline's $h'=h(x)+vv^\top(h(x')-h(x))$ is the same, and $(x+\Delta/2,\Delta/2,x)$ equals their $(\frac{x+x'}{2},\frac{x'-x}{2},x)$. The only changes are the letter $\Delta$ and writing the reader as $y=2h_2+h_3$. The prose should say "their example", not "adapting".

### M2. Their terms

**Verdict: VERIFIED.** §3.3:

> "the $h_1$ direction is causally disconnected: setting it to any value has no effect on the output; the $h_2$ direction is dormant: it is constant (always 0) on the data, but setting it to some other value will affect the model’s output; the $h_3$ direction mediates the signal through the network: the input $x$ is copied to it, and is in turn copied to the output".

General definitions, §3.2: "$v_{disconnected}$ is a causally disconnected direction in activation space: it distinguishes between the two prompts, but is in the nullspace of all downstream model components"; "$v_{dormant}$ is a dormant direction in activation space: it can in principle steer the model’s output in the intended way, but is not activated differently by the two prompts". The combined direction is "$v_{illusory}$". Formal versions are in §3.5. The outline's "the first wire supplied the difference but the reader ignores it" and "the second wire can change the answer but normally stays silent" match.

The outline's heading "A successful patch can create a path" has the authors' backing. §1: "instead of localizing a variable used by the model, subspace interventions such as subspace activation patching can create such a variable by activating a dormant pathway." Figure 3 caption: "Patching the illusory subspace $v_{MLP}$ adds a new path (red) along the established one".

### M3. The separate patches as controls

**Verdict: VERIFIED.** §3.2: "This contribution would not exist if we patched only along $v_{disconnected}$ (because it would be nullified by $W_{out}$) or $v_{dormant}$ (because then we would have $p_A ≈ p_B$)." §3.3: "patching along $h_3$ from $x′$ into $x$ makes the network output $x′$ instead of $x$." In the toy the paper does not write out the two single-wire patches. They follow at once: $h_1$ has weight 0, and $h_2$ is 0 on both inputs.

The paper's practical version of the control is different from "patch each wire". §3.4: write $v = v_{null} + v_{row}$ with $v_{null}$ the projection on $\ker W_{out}$, then "compare the strength of the patch to patching along the subspace spanned by $v_{row}$ alone, obtained by removing the causally disconnected part of $v$" and "check how dormant $v_{row}$ is compared to $v_{null}$ by comparing the spread of projections of the examples on both directions."

### M4. What the toy cannot show by itself

**Verdict: NOT FOUND in the outline; the paper flags it.** The outline's "**We connected the two**" treats the three wires as given. The authors say that in the toy this is a convention. Footnote 4:

> "An important note on this particular example is that the distinction between causally disconnected, dormant and faithful to the computation directions is artificial, and here it is only used for exposition. In particular, we show in Appendix A.3 that re-parametrizing the hidden layer of the network via a rotation makes $v_{illusory}$ take the role of the faithful direction $e_3$, and the two other (rotated) basis vectors become a disconnected/dormant pair. By contrast, when we exhibit the illusion in real-world scenarios, a reparametrization of this kind would need to combine activations between different model components, such as MLP layers and residual stream activations."

Appendix A.3 gives the rotated basis $d_1 = (e_1 + e_2)/\sqrt2$, $d_2 = (−e_1 + e_2 − 2e_3)/\sqrt6$, $d_3 = (−e_1 + e_2 + e_3)/\sqrt3$: "From this point of view, $d_1$ takes the role that $e_3$ had before … By contrast, $d_2$ is now a causally disconnected direction, and $d_3$ is a dormant direction."

§8 on what makes the real case an illusion: "For an explanation to be ‘illusory’, there has to be some notion of what the ‘true’ explanation is. We admit that a definition of a ‘ground truth’ mechanistic explanation is conceptually challenging." And: "A further implicit assumption in our work is that model components are meaningful boundaries for mechanistic explanation." They also name the rival reading, "two subspaces mediating the position signal, but which have opposite contributions to the MLP’s output that cancel out", and argue it is "the less likely mechanistic explanation".

For the essay this is a gift, since section 3 is "Choosing the units". But section 2 should not present the toy as settling which wire is real. What settles it in the real model is that the MLP's hidden units and its output matrix are a given boundary, and that the rest of the evidence (M5, M6) agrees.

### M5. The name task: an illusory direction in an MLP, a supported one in the residual stream

**Verdict: VERIFIED.** §4.2: "We let $v_{MLP}$ and $v_{resid}$ be 1-dimensional subspaces found by DAS in the layer 8 MLP activations and layer 8 residual stream output at the last token, respectively (see Figure 3). Both of these locations are between the S-Inhibition and Name Mover heads; however, Wang et al. (2023) did not find any significant contribution from the MLP layer, making it a potential location for our illusion." DAS is distributed alignment search (Geiger et al., 2023b), an optimization for a direction whose patching changes the output.

The feature is a position, not a name. §4.1: "The dominant part of this signal is of the form ‘Don’t attend to the name in first/second position in the first sentence’ depending on where the S name appears … In other words, this signal detects whether the example is an ABB or BAB example."

The patches, §4.3: "we patch from an example of the form ‘Then, Mary and John went to the store. John gave a book to’ (an ABB example) into the corresponding example ‘Then, John and Mary went to the store. John gave a book to’ (a BAB example), and vice-versa. Our activation patches have the goal of making the model output the S name instead of the IO name."

The measure, §4.3: "FLDD … $= 1 − \frac{logitdiff_{ι(x←x′)}(x)}{logitdiff(x)}$", the "average fractional logit difference decrease". "The average FLDD is 0 when the patch does not, on average, change the model’s log-odds. … values above 100% indicating that the patch more often than not makes the model prefer the S name over the IO name." Also "interchange accuracy … the fraction of patches for which the model predicts the S (i.e., wrong) name for the patched run."

Table 1 (FLDD, interchange accuracy):

| Patch | FLDD | Interchange accuracy |
|---|---:|---:|
| full MLP | −8% | 0.0% |
| $v_{MLP}$ | 46.7% | 4.2% |
| $v_{MLP}$ rowspace | 13.5% | 0.2% |
| $v_{MLP}$ nullspace | 0% | 0.0% |
| full residual stream | 123.6% | 54.8% |
| $v_{resid}$ | 140.7% | 74.8% |
| $v_{resid}$ rowspace | 127.5% | 63.1% |
| $v_{resid}$ nullspace | 13.9% | 0.4% |
| $v_{grad}$ | 111.5% | 45.1% |
| $v_{grad}$ rowspace | 106.47% | 40.6% |
| $v_{grad}$ nullspace | 2.2% | 0.0% |

§4.4: "While patching the $v_{MLP}$ direction has a significant effect on the FLDD metric (46.7%), this effect is greatly diminished when we remove the component of $v_{MLP}$ in $\ker W_{out}$ whose activations are (provably) causally disconnected from model predictions (13.5%), or when we patch the entire MLP activation (−8%, actually increasing confidence). By contrast, performing analogous ablations on $v_{resid}$ leads to roughly the same numbers for the three analogous interventions (140.7%/127.5%/123.6%".

Points to keep straight in prose:

- The illusory patch is a partial success. It moves the log odds about half way and flips the answer in 4.2% of cases. In the toy the answer flips exactly. Do not write that the MLP patch "works" as the residual one does.
- The striking contrast is inside the MLP: one direction gives 46.7%, the whole activation gives −8%.
- "Inside an MLP" means the hidden activations after the nonlinearity, before the output matrix. §4.4: "Note that $W_{out} ∈ R^{768×3072}$, so its kernel occupies at least 2304 dimensions, or 3/4 of the total dimension of the space of MLP activations."
- Both directions were found by the same optimization. §8: "optimization-based methods using subspace activation patching, such as DAS (Geiger et al., 2023b) can find both faithful (Section 5) and illusory (Section 4) features".
- The two halves are about equal, as in the toy. Footnote 6: "The projection of $v_{MLP}$ onto $\ker W_{out}$ is substantial: it has norm ≈ 0.65, and the orthogonal projection onto $(\ker W_{out})^⊤$ has norm ≈ 0.75".
- The dormant path is shown directly. §4.4: "in Figure 4, we plot the projection of the MLP layer’s contribution to the residual stream on the gradient direction $v_{grad}$ before and after patching … in the absence of intervention, the MLP output is weakly sensitive to the name position information, whereas after the patch this changes significantly." Figure 4 caption: "the patch activates a potential mediator of this feature that is normally dormant, taking model activations off-distribution."

### M6. Where the residual signal comes from and which heads use it

**Verdict: VERIFIED, with a nuance.** Four pieces of evidence.

1. **Removing the unread part does not hurt.** For the residual stream there is no exact nullspace, so they build a proxy from the readers Wang et al. named. §5.1: "Let $W_Q^{NM} ∈ R^{(3×64)×768} = R^{192×768}$ be the stacked query matrices of the three name mover heads (which are full-rank). We use the 192-dimensional subspace $(\ker W_Q^{NM})^⊤$ as a proxy for the causally relevant subspace of the residual stream at the last token position after layer 8." Result: "removing the causally disconnected component of $v_{resid}$ does not significantly diminish the effect of the patch in terms of the logit difference metrics (as it does for $v_{MLP}$)." Numbers in the table above: 140.7% against 127.5%.
2. **It lies in what the name movers read.** §5.1: "Both $v_{resid}$ and $v_{grad}$ have a significant fraction of their norm in the $(\ker W_Q^{NM})^⊤$ subspace (91% and 98%, respectively)." Footnote 7 gives the baseline: "a random isotropic unit vector would have on average $\sqrt{192/768} = \frac12$ of its ℓ2-norm" there.
3. **It agrees with a direction computed from the readers without optimization on outputs.** §4.2: $v_{grad}$ is "the gradient … of the difference of attention scores of these heads on the S and IO names with respect to the residual stream at the last token, right after layer 8." §5.1: "the cosine similarity between $v_{resid}$ and $v_{grad}$ is ≈ 0.78, which is significant (the baseline for random vectors in the residual stream is on the order of $\frac{1}{\sqrt{768}} ≈ 0.03$)."
4. **It is written by the expected heads.** Appendix C: "we sampled activations from head and MLP outputs at the last token position of IOI prompts, and calculated their dot product with $v_{resid}$ (Figure 20). We found that the dot products of most heads and MLPs was low, and that the S-inhibition heads were the only heads whose dot product differed between different patterns ABB and BAB. This shows that only the S-inhibition heads write to the $v_{resid}$ direction (as one would hope)." Figure 20 caption: "S-Inhibition heads but not MLP8 write to the position subspace in the residual stream that is causally connected to the name movers on the IOI task".

Also the structural argument, §5.1: "the residual stream at the last token … is a full bottleneck for the model’s computation over the last token position: all updates to that position are added to it. … there can be no earlier model component that activates the directions we find in a way that skips over the patch via a residual connection (unlike for $v_{MLP}$)."

The nuance: "which heads use it" was not discovered from the direction. The three Name Mover heads come from Wang et al., and the check is alignment with their query matrices and gradient. Footnote 8 adds a conjecture that other heads read it too: "the $v_{resid}$ patch is more successful than the $v_{grad}$ patch; we conjecture that this is due to $v_{resid}$ being able to contribute to all downstream attention heads, not just the three name-mover heads", naming the Backup Name Movers. "Where the signal comes from" is the stronger half of the outline's sentence.

### M7. Section 6, fact editing

**Verdict: VERIFIED as described in the brief. The outline's section 2 does not use it.** §6: "we show that DAS (Geiger et al., 2023b) finds illusory 1-dimensional subspace patches that change factual recall (e.g., to make a model complete ‘The Eiffel Tower is in’ with ‘ Rome’ instead of ‘ Paris’). The patches found strongly update the model’s confidence towards the false completion, but the effect disappears when the causally disconnected component of the subspace is removed, or when the entire MLP activation containing the subspace is patched instead." And: "for a wide range of layers in the middle of the model (GPT2-XL …), rank-1 fact editing using the ROME method (Meng et al., 2022a) is approximately equivalent to a 1-dimensional subspace intervention that generalizes activation patching." Conclusion: "these findings provide a mechanistic explanation for the observation of prior work (Hase et al., 2023) that ROME works even in layers where the fact is supposedly not stored."

Data, Appendix D.1: "We use the first 1000 examples from the COUNTERFACT dataset (Meng et al., 2022a). We filter the facts which GPT2-XL correctly recalls. … This results in a collection of 40 fact pairs spanning 8 different relations." The fact-patching results are a plot by layer (Figure 7), without a table of numbers.

If the essay wants a second, non-toy case of "a successful edit does not show where the thing was", this is it, in one sentence.

### Details for prose

- **Model and data.** Appendix B.1: "We use GPT2-Small for the IOI task, with a dataset that spans 216 single-token names, 144 single-token objects and 75 single-token places, which are split 1 : 1 across a training and test set." Three templates, two for training and one for test: "the test set relies on unseen templates, names, objects and places."
- **Baseline.** Appendix B.1: "On the test partition of this dataset, GPT2-Small achieves an accuracy of ≈ 91%. The average difference of logits between the correct and incorrect name is ≈ 3.3, and the logit of the correct name is greater than that of the incorrect name in ≈ 99% of examples." §4.3 gives "on average ≈ 3.5 (for this average value, the probability ratio in favor of the IO name is $e^{3.5} ≈ 33$)". The two averages differ in the paper. Wang et al.'s is 3.56.
- **Log odds.** §4.3: "the logit difference is a meaningful quantifier of the model’s confidence for one name over the other (it is equal to the log-odds between the two names assigned by the model)". This backs the outline's gloss of logit difference in the Method paragraph.
- **Training the direction.** Appendix B.3: "We optimize DAS to maximize the logit difference between the name that should be predicted if the position information from the source example is correct and the other name." "minibatch training over a training set of several hundred patching pairs."
- **It is the place, not the MLP's contents.** Appendix B.5, with random MLP weights: "This setup finds a subspace that reduces logit difference even more than the $v_{MLP}$ direction. This suggests that the existence of the $v_{MLP}$ subspace is less about what information MLP8 contains, and more about where MLP8 is in the network." §8: "In some sense, the illusory subspace is a ‘necessity of linear algebra’."
- **Higher dimensions.** Appendix B.6, 100-dimensional subspaces: "for $V_{resid}$: 190% FLDD and 89% interchange accuracy; for $V_{MLP}$: 62% FLDD and 13% interchange accuracy". With the disconnected part split off, "patching on MLP8 mostly removes the effect of the patch (FLDD: 17%, interchange accuracy: 2%)."
- **Their recommendation.** §8: "We recommend running such methods in activation bottlenecks, especially the residual stream, as well as using validations beyond end-to-end evaluations to ascertain the precise role of such features."
- **They do not condemn the method.** Abstract: "However, this does not imply that activation patching of subspaces is intrinsically unfit for interpretability."
- **Why 46.7% counts.** Appendix B.4: "the position signal itself is written to by 4 heads, and chiefly read by 3 other heads. As computation tends to be distributed, when patching an individual component accuracy may be a misleading metric".

---

## Wording in the outline to change

1. **Line 79, the sentence and its contrast.** Either use the paper's sentence ("When Mary and John went to the store, John gave a drink to", answer " Mary") or mark the Ruth and Ben sentence as ours. "Compare a version with Ruth as giver" is not what Wang et al. patch from. Their contrast is the same template with three unrelated names. The swapped-order pair is Makelov et al.'s.
2. **Line 79, the three checks.** Name them as the paper does: faithfulness (the circuit alone does about as well, 87%), completeness (circuit and model stay alike when parts of the circuit are knocked out of both), minimality (each head matters in some context). "Removing it" is not one of them.
3. **Line 79, "Others change the queries".** Make the S-Inhibition heads a separate step: repetition heads at the second mention, then heads at the last word that read them and write into the name movers' queries.
4. **Line 79, "Some use the very shift just explained."** True of the two induction heads (5.5, 6.9) through previous-token heads 2.2 and 4.11. Add that in this circuit their output serves as a pointer to the first mention, not as a copy of the next token, and that Wang et al. did not check the weights.
5. **Line 81, Cao et al.** "A more specific prediction than a label on a whole head" should go. The pair is a part of the head, labelled "names" and "token following a name", picked on the run for one prompt, and its removal was shown on that prompt's attention pattern only. The authors say it is less specific than "token after John". Cite Appendix G and Figure 9 with §5.1.
6. **Line 85, "adapting".** The example is theirs unchanged.
7. **Lines 85–91, the toy.** Add the authors' own caveat that in the toy the choice of wires is a convention (a rotation makes the patched direction the faithful one), or the section claims more than the source.
8. **Line 91, the MLP result.** If numbers are given: the direction inside the MLP shifts the log odds by 46.7% and flips 4.2% of answers; the whole MLP activation, −8%; the residual direction, 140.7% and 74.8%.
9. **Line 36.** "Detecting Copying Behavior". "Heuristic" is our word for their "summary statistic". Their models are 12 heads per layer and keep position out of the residual stream.
10. **Line 77, the second route** (added to the outline while this check ran; it attributes nothing to the sources). Elhage et al.'s correction note reports the same thing in their model: "two of the induction heads also rely on a head which attends to the last several tokens, rather than just the previous token." One clause could cite it.

Line numbers are those of the outline at the end of the check (244 lines).

## Open doubts

- **Wang et al., published version.** Only arXiv v1 exists and was read. The ICLR 2023 text may have different numbers (87%, 3.09, 5%, the head lists). Check before quoting numbers as "the paper's".
- **Makelov et al., published version.** The arXiv v2 text was read. The ICLR 2024 version was not compared.
- **Cao et al.** A three-month-old preprint, not peer reviewed, with inconsistent component numbers. The 5.5 edit rests on one figure for one prompt. The released code was not inspected.
- **Elhage et al., count of induction heads.** The text does not say how many second-layer heads are induction heads. The corrected composition figure colours several. No number is given here.
- **The outline's claim that its scores "pick head 3 in the first layer and head 6 in the second"** and the numbers of the cuts were not re-run. They agree with `interpretability-checks/README.md`.
