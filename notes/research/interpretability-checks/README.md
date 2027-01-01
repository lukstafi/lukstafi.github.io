# Two checks for the interpretability essay, 31 December 2026

Both programs run on CPU. Run from this directory with a temporary data directory. The scripts check the hashes of the inputs. No model files belong in the repository. Tested with Python 3.12, NumPy 2.6.0, PyTorch 2.16.0 and TransformerLens 3.9.0. Omit `--reference` to skip the optional TransformerLens check. The codebook check only needs NumPy.

```sh
data=$(mktemp -d)
model=https://huggingface.co/NeelNanda/Attn_Only_2L512W_C4_Code/resolve/4fb5f8490562081b69a0139e0469f36e88fdb160
curl -fLsS "$model/model_final.pth" -o "$data/model.pth"
python3 induction.py "$data/model.pth" --reference

book=https://huggingface.co/datasets/carl-allen/qwen3-4b-lcm-codebook/resolve/9e0a78bbf3439d31915fdba14aa0d09fd86ae69c
for f in W31d_P1b_BlobPruned_P.npz whole_word_clean_indices.npy
do
    curl -fLsS "$book/$f" -o "$data/$f"
done
curl -fLsS https://huggingface.co/Qwen/Qwen3-4B-Base/resolve/906bfd4b4dc7f14ee4320094d8b41684abff8539/tokenizer.json -o "$data/tokenizer.json"
python3 allen.py "$data"
```

## An induction head from its weights

[Code](induction.py) · [output](induction.txt) · [checkpoint and configuration](https://huggingface.co/NeelNanda/Attn_Only_2L512W_C4_Code/tree/4fb5f8490562081b69a0139e0469f36e88fdb160)

The question comes from [Elhage et al., “How Induction Heads Work”](https://transformer-circuits.pub/2021/framework/index.html). This is our own small test on a public checkpoint. The architecture has two layers of eight heads each, learned additive positions, pre-layer normalization and no MLPs. Heads and layers are numbered from zero. The following describes the scores using column vectors. The checkpoint stores the transposes.

1. **Shift.** For each first-layer head, project the first 64 position embeddings alone through the query and key matrices. Score the mean mass one place back under an unmasked, unscaled softmax of the dot products. This is a ranking heuristic. The real attention includes tokens, biases, a causal mask and scaling.
2. **Match.** Take 4,096 vocabulary rows sampled without replacement and subtract their mean. For a first-layer head $i$ and second-layer head $j$, compare $Q_j G_1 e$ with $K_j G_1 O_i V_i G_0 e$ over the same tokens $e$. Here $G$ subtracts the channel mean and applies the learned normalization gain. Compare the two arrays by Frobenius cosine. A high score means the query for a token resembles the key made from the earlier head's write of that token.
3. **Copy.** Compare $G_f O_j V_j G_1 e$ to the corresponding centered unembedding rows by the same cosine. The final normalization gain is $G_f$. All three scores omit biases and normalization denominators. No token sequences enter them. Select the first head by shift and the second by the product of the positive parts of match and copy. This picks 0.3 → 1.6. Head 1.6 also wins both of its scores separately.
4. **Run.** Draw 64 disjoint strings of 64 distinct token IDs from the unused rows of the same random permutation. Either leave each string alone or repeat its first 32 tokens twice. No start token. Score the first 31 queries of the second half. For query $32+t$, the target position is $t+1$ in the first half. The foil is $(t+2)$ modulo 32 in that half. Measure the mean attention on the target and the final logit difference between target and foil. On distinct strings the target is only a position control. Head 0.3 puts 67.5% of its attention on the preceding position in the first half. The optional check compares all attention probabilities and full vocabulary logits for the first four intact repeated sequences against a separately implemented TransformerLens forward pass.
5. **Interrupt.** Subtract head $i$'s write from the input to the key of 1.6 only, keeping the original layer normalization denominator. Recompute its attention and the final prediction. Leave the queries, values, other heads and direct residual contribution alone. Repeat for every first-layer head.

| Input and intervention | Attention of 1.6 on target | Target minus foil, logits |
|---|---:|---:|
| Repeated, intact | 41.13% | 3.893 |
| Repeated, remove 0.3 → key | 7.52% | 0.137 |
| Repeated, remove 0.0 → key | 22.79% | 2.117 |
| Distinct, intact | 1.52% | −0.373 |
| Distinct, remove 0.3 → key | 1.69% | −0.362 |

The predicted connection gives the largest drop on both measures. The runner-up 0.0 has a modest match score (0.159 against 0.857 for 0.3). The static ranking gives no quantitative theory of the size of the effects. Removing a term can change competition among keys. We have measured a path's contribution under this intervention, not identified a unique algorithm. One trained model, one draw, artificial repeats, no estimate of a share of language modelling loss. The margin uses two tokens, so it cannot be read as accuracy. The reference check covers the intact pass only.

### The runner-up, and a graph with attention frozen

31 December 2026, later the same day. [Code](induction_followup.py) · [output](induction_followup.txt). Run `python3 induction_followup.py "$data/model.pth"`. Same checkpoint, strings, foil and conventions. This run used Python 3.14.4, PyTorch 2.14.0 and NumPy 2.5.3 on Linux, where `induction.py` without `--reference` reproduces its recorded output exactly. The script asserts that each decomposition below sums to the quantity it decomposes.

**Head 1.7.** The scores of step 3 rate 1.7 second. Its match with 0.3 is 0.556 and its copy 0.291, so the product is 58% of that of 1.6. In the run it puts 4.8% of its attention on the successor, against 41.1%. It spreads 58% over the rest of the first copy. Split the key at each position into the terms of the residual stream. Take the score of the successor minus the mean score of the other allowed keys.

| | 1.6 | 1.7 |
|---|---:|---:|
| Match with 0.3, cosine | 0.857 | 0.556 |
| Match with 0.3, mean dot product over the same tokens, divided by 8 | 0.245 | 0.043 |
| Copy, cosine | 0.324 | 0.291 |
| Copy, mean dot product | 5.67 | 6.05 |
| Run: advantage of the successor key, all terms | 4.37 | 0.92 |
| Run: the part from the write of 0.3 | 2.83 | 0.58 |
| Run: what the other keys cost in log odds | 4.91 | 4.22 |
| Run: attention on the successor | 41.1% | 4.8% |
| Run: the same after removing 0.3 from this head's keys | 7.5% | 2.9% |

The cosine discarded the size. The same products without the division give 1.7 a sixth of the match of 1.6, and the run gives it a fifth of the advantage. Head 1.7 has the same connection at a fraction of the strength, and it copies as well as 1.6. The weights already said so. Of the 2.83 in head 1.6, 3.15 pairs the write of 0.3 in the key with the bare token in the query, which is the term the static table computes. The other query terms sum to −0.32.

**Head 0.0.** The static match of 0.0 with 1.6 is a fifth of that of 0.3 under either normalization (0.159 against 0.857, and 0.047 against 0.245). In the run its write supplies 1.28 of the advantage, against 2.83. Of that 1.28 the bare token in the query accounts for 0.17. Two first-layer writes at the query position account for 1.16, with 0.61 from 0.0 itself and 0.54 from 0.3. The static table has the bare token on the query side and cannot contain this term.

**What the writes carry.** Freeze the first attention pattern and its normalization scale, and split each write of 0.0 and 0.3 by how far back its source lies. Head 0.3 looks one place back (69%). Head 0.0 spreads over the recent past, with 19% one back, 24% two back and 15% three back. The largest pairs of a query term and a key term, for the key written by 0.0:

| Query term at the second occurrence of a token | Key term at the successor of its first occurrence | Advantage |
|---|---|---:|
| 0.3 wrote the token one back | 0.0 wrote the token two back | 0.50 |
| 0.0 wrote the token one back | 0.0 wrote the token two back | 0.29 |
| 0.0 wrote the token two back | 0.0 wrote the token three back | 0.23 |
| the bare token | 0.0 wrote the token one back | 0.20 |
| 0.0 wrote the query's own token | 0.0 wrote the token one back | 0.11 |

In each of the first three rows the two terms come from the same token of the repeated string. Two places back from the successor is one place back from the first occurrence. So the first two rows match the token before the query with the token before the first occurrence, and the third matches the tokens two before. The last two rows are the original match, on the token itself. For the key written by 0.3 one pair holds nearly everything: the bare token against the token one back, 3.21 of 2.83, with small negative terms making up the difference.

**A prediction, written into the script before its last part was run.** If the second route matches the tokens before the query against the tokens before a key, it should fail when a token recurs after different predecessors. Make the second half of each string the first half in shuffled order. The prediction was that head 1.6 would put about 24% of its attention on the successor, between 20% and 27%, near what cutting 0.0 leaves on exact repeats, and that the cut of 0.0 would now cost a few points and not eighteen.

| Strings, 1,920 queries each | Attention of 1.6 on the successor | After removing 0.0 from its keys | After removing 0.3 |
|---|---:|---:|---:|
| Exact repeat | 42.4% | 23.5% | 7.7% |
| Shuffled repeat | 20.5% | 20.1% | 2.4% |

The shuffled strings give 20.5%, at the low end of the predicted range. The cut of 0.0 costs 0.5 points on them, against 18.9 on exact repeats. The exact-repeat row drops the first query of each string, whose token has no predecessor, so it differs slightly from the 41.1% above. In shuffled strings the distance from the query to the key also varies, which exact repeats hold at 31. The second column suggests this matters little: without the route through 0.0 the two kinds of string differ by 3.4 points.

**Frozen attention.** Hold both attention patterns and the three normalization scales at their observed values. The model is then affine in the embeddings, and the margin is an exact sum over paths. The script checks the remainder against a run of the frozen model on a zero input.

| Path | Target minus foil, logits |
|---|---:|
| All paths | 3.893 |
| 1.6 reading the embedding at the successor | 4.296 |
| 1.6 reading the embedding at the foil | −0.377 |
| 1.7 reading embeddings | 0.206 |
| Everything through 0.3: direct, and through second-layer values | −0.006 |
| Biases | −0.031 |

| Intervention on 0.3 | Change in the margin |
|---|---:|
| Predicted by the frozen sum | +0.006 |
| Remove it from the keys of 1.6 only | −3.756 |
| Remove its write everywhere and recompute the second layer | −4.141 |

The frozen sum shows what 1.6 copied and assigns nothing to the head that told it where to look. This is the attention-only analogue of a local replacement model. There are no MLPs, so there are no transcoder features or error nodes, and the paths are exact. The published method freezes the same quantities and its authors list the missing attention circuits among its limitations. The comparison shows the size of that omission on one task. It is no test of their graphs.

### With the start token, and how often the top guess is right (2 January 2027)

[Code](accuracy.py) · [output](accuracy.txt) · [first check with the token](induction_start.txt) · [follow-up with the token](induction_followup_start.txt)

Every run above fed the model the bare strings. The model was trained with a start token in front of its text: `<|BOS|>`, id 1 in `NeelNanda/gpt-neox-tokenizer-digits` (`<|EOS|>` is 0, `<|PAD|>` is 2). The margin compares two tokens and is not accuracy, as the first section says. `accuracy.py` asks whether the successor is the model's top guess among all 48,262 tokens, on the same 64 strings, over the same 31 queries of the second half. Both earlier scripts now take `--start <id>`, which puts that token at position 0 and moves the string one place on. Without the option they reproduce `induction.txt` and `induction_followup.txt` exactly. Run on PyTorch 2.14.0, NumPy 2.5.3, Python 3.14.4.

| On 32 random tokens, repeated once | Bare string | Start token in front |
|---|---:|---:|
| Top guess is the successor | 0.5% | 53.3% |
| Mean probability of the successor | 0.3% | 19.5% |
| Median rank of the successor (0 is the top) | 3,724 | 0 |
| Successor scores highest among the string's own 32 tokens | 11.4% | 91.1% |
| Head 0.3, attention one place back | 67.5% | 51.0% |
| Head 1.6, attention on the successor | 41.1% | 63.5% |
| The same with an unrelated second half | 1.5% | 0.7% |
| Head 1.7, attention on the successor | 4.8% | 5.1% |
| Margin | 3.893 | 10.561 |
| Remove 0.3 → keys of 1.6: attention, margin | 7.5%, 0.137 | 12.4%, 1.701 |
| Remove 0.0 → keys of 1.6: attention, margin | 22.8%, 2.117 | 37.5%, 7.134 |
| Remove the write of 0.3 everywhere: change in the margin | −4.141 | −10.205 |
| Advantage in 1.6 from the key written by 0.3, and in 1.7 | 2.83, 0.58 | 3.99, 0.82 |
| Advantage in 1.6 from the key written by 0.0 | 1.28 | 1.97 |
| The same, bare query token alone: key by 0.3, key by 0.0 | 3.15, 0.17 | 4.40, 0.29 |
| Frozen sum: 1.6 reading the successor's embedding; all paths through 0.3 | 4.30, −0.006 | 10.23, −0.020 |
| Exact repeat (1,920 queries): 1.6 intact, 0.0 cut, 0.3 cut | 42.4%, 23.5%, 7.7% | 64.5%, 38.0%, 12.7% |
| Shuffled repeat: 1.6 intact, 0.0 cut, 0.3 cut | 20.5%, 20.1%, 2.4% | 27.6%, 31.7%, 2.4% |
| Margin, exact and shuffled | 3.99, 1.78 | 10.70, 5.59 |

**What holds with the token.** The static scores use no strings and are unchanged. The same pair of heads does the work. The cut of 0.3 from the keys of 1.6 takes most of the margin (8.86 of the 10.20 lost when 0.3 is removed everywhere, 87% against 91% on bare strings). Head 1.7 still puts a twelfth of the attention of 1.6 on the successor with a fifth of the advantage. The key written by 0.0 still adds about half of what the key written by 0.3 adds, again almost none of it through the bare query token, and the four largest pairs are the same four in the same order (0.65, 0.51, 0.39, 0.33). The frozen sum again gives everything to 1.6 and nothing to 0.3.

**What differs.** The model copies. By query, the top guess is right 14% of the time at the first repeated token, 38% at the second, and between 42% and 67% from the third on. On a third copy it is right 71% of the time. With token ids below 2,000 in place of uniform draws it is right 79% of the time on the second copy. On bare strings the successor gains about four logits on a foil and rises from the middle of the vocabulary to about rank 3,700, which is far from a right guess. The first token of a bare string then stands where the start token should: the second-layer heads rest 49% to 88% of their attention on position 0 (1.6 and 1.7 excepted).

On shuffled repeats the prediction of part 3 was written for bare strings and was not written again. Its analogue with the token would be the 38.0% that the cut of 0.0 leaves on exact repeats. The measured value is 27.6%, ten points lower, and the cut of 0.0 now raises the attention of 1.6 by four points where on bare strings it cost half a point. With the token the second route does more than fall silent when the context differs. It counts against the successor.

**Other start tokens.** `<|PAD|>` in front works as well as `<|BOS|>` (top guess right 58.8%). `<|EOS|>` in front ends the copying: 1.6 puts 0.5% on the successor and the margin is 0.05.

**Consequence for the essay.** Its numbers for Part I are those of the bare strings, and its opening ("its guesses come right") describes the model with the token. Reported to the author on 2 January 2027.

## Allen's spelling example

[Code](allen.py) · [output](allen.txt) · [source and licence, CC BY 4.0](https://huggingface.co/datasets/carl-allen/qwen3-4b-lcm-codebook) · [loader](https://github.com/carl-allen/latent-concept-model/blob/main/lcm/codebook.py)

Read the sparse indices and map the token IDs through the Qwen3-4B-Base vocabulary. Remove the leading space marker for the ASCII comparisons. Rows count tokens, which need not have distinct stripped spellings. The eight pairs are the ones displayed in Allen's Table 7. They were chosen by the author. This checks a published illustration, not out-of-sample discovery. No hidden states, fit, prediction metrics or steering runs were reproduced. The full list of 54 hits in the output lets a reader judge the label.

## Two lesions in the same layers

31 December 2026. [Hassam Gani's post](https://hassamgani.com/blog/double-dissociation) · [alphaXiv](https://www.alphaxiv.org/abs/2612.double-dissociation) · [report files and evaluation code](https://github.com/HassamGani/weight-space-double-dissociation/tree/f008211c12cf70db89824859bd758af71cca055c) · [weight deltas](https://huggingface.co/HassamGani/weight-space-double-dissociation/tree/03452dbcdb03cbec1546491b85bd436cc844c441).

Run `python3 dissociation.py` with curl available. [The script](dissociation.py) reads the archived JSONs and the initial 128 KiB of each of eight safetensors files, enough for the header and index arrays. It checks the per-layer counts against the reports and intersects the indices, treating head and MLP indices as separate namespaces. [Output](dissociation.txt) lists scores in the order TriviaQA, GSM8K, direct arithmetic, MMLU knowledge, MMLU math. Scores are taken from the reports. No model runs. The check concerns selected indices, not the numerical values of the deleted columns.

| Model | Units selected for both edits | Layers touched by both | Raw top 2% MLP Jaccard, reported |
|---|---:|---:|---:|
| Llama 3.1 8B | 0 | 29/32 | .2600 |
| Qwen 2.5 7B | 0 | 25/28 | .1950 |
| Qwen 2.5 14B | 0 | 45/48 | .2187 |
| Mistral 7B | 0 | 18/32 | .1686 |

**What survives.** The two edits hit different units and have a strikingly different effect on two held-out benchmarks. In Qwen 14B the math edit leaves 10.7% on GSM8K, against 96% for both the intact model and its matched random control. The same edit takes TriviaQA from 65% to 61.5%. The memory edit leaves 39.5% on TriviaQA and 88.7% on GSM8K. A formatting failure alone looks implausible. In the Qwen 7B samples, 44 of 45 math-edited generations still contain the requested answer marker. Of these, 42 are scored wrong. These are example files, not the complete test set.

**What the design buys.** The selection explicitly rewards specificity. The post mentions first-order importance but gives no complete scoring recipe. The public evaluator applies a supplied edit. Reconstructing the search from it is a different problem. Before specificity ranking the reported MLP overlaps are substantial. With equal list sizes the share of either list in common is $2J/(1+J)$, about 29–41%. A random pair of equally sized 2% lists would share about 2% of either list in expectation. The raw rankings are not released here. The public summary overstates layer separation. Different peaks in depth are compatible with the extensive overlap above.

**What travels.** On Llama the math edit costs 38.3 points on MMLU knowledge and 9.2 on MMLU math, where the latter starts at 30% on four choices. On direct arithmetic the targeted and matched random math edits both bring 56% to zero. Gani acknowledges these problems. The verifier's default arithmetic generator with seed 42 yields none of the 30 published expressions, even though these are the same across models. The verifier may use a different draw. Its prose test contains eight fixed sentences. One random control score per edit gives no estimate of the spread across masks. All four models are instruction-tuned. The experiments cannot date the separation to pretraining.

**Use in the essay.** Selective damage can locate two operations on which the tasks depend differently, even if nearly all other work is shared. A useful follow-up would give the same quantities as facts in one condition and require their calculation in another, then cross both with a choice of response format. To distinguish losing a fact from losing access to it, try recognition, recall and use as an unspoken intermediate on the same items.
