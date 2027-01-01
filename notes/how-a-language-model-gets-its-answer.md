---
title: "How a Language Model Gets Its Answer"
subtitle: "Every instrument for looking inside a network holds something still while it looks. An explanation is tested by letting go of what the instrument held"
author: "Łukasz Stafiniak, Claude (Anthropic), and Codex (OpenAI)"
date: 2027-01-01
header-includes:
  - |
    <style>
    .katex-display { overflow-x: auto; overflow-y: hidden; padding: 0.3em 0; }
    .katex-display > .katex { width: max-content; min-width: 100%; }
    article table { display: block; max-width: 100%; overflow-x: auto; }
    </style>
---

*A continuation of [What a Representation Keeps](https://lukstafi.github.io/notes/what-a-representation-keeps.html), which asked what a trained network holds. It can be read on its own.*

Give a language model thirty-two tokens drawn at random from its vocabulary, and then the same thirty-two again. A token is a word or a piece of one, and a random string of them is gibberish. Nothing the model learned about English says what comes next. Through the first half it can only guess. Partway into the second half its guesses come right. The model has found its place in the first copy, and it is reading off what came next.

How does it find its place? Nothing in the model is hidden. It is a list of numbers, 54 million of them in the small one we open, and to run it is to compute with them. But knowing the numbers is not knowing how the model finds its place. Whoever wants to know has to do something to the model: multiply its matrices together, cut a connection and see what breaks, fit a simpler model to its activity, push its state and watch where the output goes. Each of these is an instrument. *What a Representation Keeps* ended on the trouble with instruments: what is found has to be told apart from what the instrument put there.

Finding its place in a repeated string is about the smallest thing a language model does that deserves to be called getting an answer, and it was among the first to be taken apart. We take it apart again, in a set order. Before the model is run, we ask the weights which of its parts will do the work.

## Part I. One answer, taken apart

### Where will a head look?

A transformer keeps a running state at every position of its input. The state is a vector, and each layer adds to it. Call it the stream. In the model we open, the stream starts as the sum of two vectors, one for the token at that position and one for the position itself. Before a layer reads the stream it normalizes it: it subtracts the mean of the entries and divides by their spread. At the end a matrix $U$ reads the stream and gives every token of the vocabulary a score, and the highest score is the model's guess for what comes next.

The model we open was trained by Neel Nanda on web text and program code and released for study. It has two layers. Each layer is eight attention heads and nothing else, sixteen heads in all. Nearly all of its numbers are in the table of token vectors and in $U$.

[*Every Layer a Store*](https://lukstafi.github.io/notes/every-layer-a-store.html) described an attention head as a store that is written while the model reads. Every position offers a key and a value. A later position sends a query, the query is compared with every key, and the values come back mixed in proportion to how well their keys matched. With $x_s$ for the stream at position $s$, the head computes a score for each pair of positions and then a write:

$$s_{ts}=\frac{(Qx_t)^\top(Kx_s)}{\sqrt{d}},\qquad y_t=O\sum_{s\le t}\operatorname{softmax}_{s}(s_{ts})\;Vx_s .$$

The matrices $Q$ and $K$ make the query and the key, vectors of $d=64$ numbers. The softmax turns the scores of one query into shares that sum to one. The shares are the head's attention. $V$ takes a value from each source, again 64 numbers. The values are mixed in those shares, and $O$ writes the mixture into the stream at $t$. The shares are plain numbers, so $O$ could as well stand inside the sum beside $V$, and the two act only as the product $OV$. So a head has two halves that work apart. $Q$ and $K$ decide where it looks. $O$ and $V$ decide what it brings back.

### Two jobs at one position

Suppose the string has come to the second occurrence of a token $A$, which the first time was followed by $B$. To predict $B$, a head at the second $A$ must look at the position of $B$ and copy what is there. Copying is the easy half: the stream there says "$B$". Looking is the hard half. The query can say "I am an $A$", and the key at the position of $B$ would have to say "I come after an $A$". But the stream there starts with its own token and its own place, and says nothing of what came before.

So the trick needs both layers. A first-layer head looks one place back from every position and writes what it finds, in directions of its own, so that "the token before me is $A$" cannot be mistaken for "$A$". The stream at the position of $B$ then holds both that note and "$B$". A second-layer head makes its key from the note and its value from the plain token, and its query and key are shaped so that a plain $A$ and a noted $A$ agree. One position does two jobs, as an address and as an answer.

![Copying in a repeated string. The first layer writes into each position what stood before it. The second layer, at the second A, sends a query that this note answers, and brings back the token it finds there.](images/language-model-answer-copy.svg)

This account is due to Nelson Elhage and colleagues ([2021](https://transformer-circuits.pub/2021/framework/index.html)), who found the mechanism in two-layer models of this kind and called the second head an induction head. It says what to look for in the weights.

- *Shift.* A first-layer head whose attention falls one place back, whatever the tokens are. The stream starts as a token's vector plus a position's vector, so the question can be put to the position vectors alone: send them through the $Q$ and $K$ of each head and see where the attention would go.
- *Match.* A second-layer head $j$ and a first-layer head $i$, such that the query $j$ makes from a token resembles the key $j$ makes from what $i$ writes after reading the same token. Let $E$ be the table of token vectors, one column for each token. The question is about the product $E^\top Q_j^\top K_j\,O_iV_i\,E$, which has a row and a column for every token. Its diagonal should stand out.
- *Copy.* A second-layer head whose write, after it reads a token, raises the score of that token: the diagonal of $U\,O_jV_j\,E$.

No string has to be run through the model to ask any of the three.

### A prediction from the weights

We computed the three scores for every head. Write 0.3 for head 3 of the first layer and 1.6 for head 6 of the second, counting layers and heads from zero.

On position vectors alone, head 0.3 puts 16 percent of its attention one place back, and the next highest of its layer puts 6. For the match and the copy we took 4,096 tokens and measured the agreement of the two sides as a cosine, which is 1 when they point the same way and 0 when they have nothing in common. The query of head 1.6 agrees with the key it makes from the write of 0.3 at 0.86, the highest of the 64 pairs. Its copy scores 0.32, the highest of its layer. The scores leave out the normalization and the constant terms that the model adds at each step.

The prediction is that 0.3 shifts, and that 1.6 matches what 0.3 wrote and copies.

Then we ran the model on 64 strings of 32 random tokens, each repeated once. Head 0.3 puts 68 percent of its attention one place back. At the second occurrence of a token, head 1.6 has between 33 and 63 positions to look at. It puts 41 percent of its attention on one of them, the successor of the first occurrence. When the second half of the string is unrelated to the first, the same position gets 1.5 percent.

[*Added January 2027.* These strings went in bare, without the start-of-text token the model was trained with, and so did every other run on this model. On bare strings the right token gains on the others, but the model's top guess is right only once in two hundred. With the token in front, its top guess is right 53 percent of the time, and that is the model the opening describes. Head 0.3 then puts 51 percent of its attention one place back. Head 1.6 puts 63 percent on the successor, and 0.7 when the second half is unrelated. The later findings hold with the token as well, with larger numbers. One changes, and a note under it says how. [The runs with the token](https://github.com/lukstafi/lukstafi.github.io/blob/main/notes/research/interpretability-checks/README.md#with-the-start-token-and-how-often-the-top-guess-is-right-2-january-2027) are recorded beside the others.]

### The head the weights overrated

The scores said one thing more, and it was wrong. Head 1.7 came second on both. Its match with 0.3 was 0.56 and its copy 0.29, so by our reckoning it was rather more than half the induction head that 1.6 is. In the run it puts 4.8 percent of its attention on the successor.

| | Head 1.6 | Head 1.7 |
|---|---:|---:|
| Match with 0.3, as a cosine | 0.857 | 0.556 |
| The same product, not divided by the sizes | 0.245 | 0.043 |
| In the run: what the write of 0.3 adds, through the key, to the successor's advantage | 2.83 | 0.58 |
| In the run: attention on the successor | 41.1% | 4.8% |

The cosine was the mistake. It asks whether two things point the same way, and it is built to ignore how large they are. Compute the same product without dividing by the sizes, and 1.7 has a sixth of the match of 1.6. The division is a usual one. Elhage and colleagues picked out their heads by a score of the same kind, the size of a product of matrices divided by the sizes of its factors.

The run agrees. Take the score a head gives the successor, and subtract the average score it gives the other positions it could look at. Call the difference the successor's advantage. A head makes its key from the stream, and part of the stream at the successor is what 0.3 wrote there. Call that part of the key the key written by 0.3. It adds 2.83 to the advantage in head 1.6 and 0.58 in head 1.7, a fifth as much. Attention is a softmax of the scores, and a softmax takes exponentials. A fifth of the advantage leaves a ninth of the attention.

Head 1.7 has the connection that 1.6 has, pointing the same way and much weaker. It copies as well as 1.6 does. The weights held the right answer all along. We threw it away when we normalized, and we learned that from the run.

### Direction, size, and what arrives

*What a Representation Keeps* looked at a layer $W$ through the matrices $W^\top W$ and $WW^\top$, which record how strongly it reads each direction of its input and how strongly it writes each direction of its output. The singular value decomposition pairs the reading with the writing. It finds directions $v_i$ of the input and $u_i$ of the output, and sizes $\sigma_i$, with

$$Wx=\sum_i \sigma_i\,u_i\,(v_i^\top x).$$

The layer reads the input along $v_i$, multiplies what it finds by $\sigma_i$, and writes the result along $u_i$. A later reader that takes the output along a direction $r$ of its own receives

$$r^\top Wx=\sum_i \sigma_i\,(r^\top u_i)\,(v_i^\top x).$$

Each term is a product of three numbers. The first, $r^\top u_i$, says how well what is written lines up with what is read. The second, $\sigma_i$, is the size of the connection. Both are in the weights. The third, $v_i^\top x$, is how much of this input lies along the direction the connection reads, and the weights do not contain it. Our cosine reported the first number alone.

The opposite mistake is as easy to make. Let a layer multiply the first coordinate of its input by 10 and the second by 1, and let the reader want the second coordinate. On the input $(0,1)$ the large connection carries nothing, and the small one carries the whole answer. The standard way to simplify a matrix keeps its largest singular values. Here it would keep the 10 and lose the answer.

A connection has a direction and a size, and what travels along it depends on the input. The three scores were computed with no input at all. So nothing about our strings could have leaked into them, and they could not say what travels along a connection. That took the run.

### Cutting a connection

Head 0.3 looks one place back, and head 1.6 looks at the successor. Have the two facts anything to do with each other? The account says that 1.6 finds the successor because of what 0.3 wrote there. Watching the two heads does not show it.

The way to find out is to take something away and see what changes. There are several ways to take a part away. It can be set to zero, or replaced by its average over many inputs, or replaced by the value it had on a different input, and each compares the model with a different alternative. There is also the question of how much to take. We want to test one path, from the write of 0.3 into the keys of 1.6. So we subtract what 0.3 wrote from the stream as the keys of 1.6 see it, and from nothing else. The queries and values of 1.6 and all the other heads see the stream as it was. The divisor of the normalization stays what it was.

To see the effect on the answer we need the answer as a number. Take the score $U$ gives the successor, and subtract the score it gives another token of the first half, which serves as a foil. Scores are logarithms of probabilities up to a constant, so the difference is the logarithm of the odds the model gives the successor against the foil. Call it the margin. In the intact model the margin averages 3.89, odds of about fifty to one.

With the cut, the attention of 1.6 on the successor falls from 41 percent to 7.5. The margin falls from 3.89 to 0.14, close to even odds. We made the same cut for each of the eight heads of the first layer.

![The same cut made for each head of the first layer: its write is removed from the keys of head 1.6 and from nothing else. Left, the attention of 1.6 on the successor. Right, the margin. The dashed lines are the intact model.](images/language-model-answer-cuts.svg)

The cut held a great deal still: the normalization, the queries and values of 1.6, the seven other heads of the second layer. Let go of all that. Remove the write of 0.3 from the stream altogether and compute the second layer afresh. The margin falls by 4.14, where the cut took 3.76. The one path accounts for nine tenths of what the model loses with head 0.3.

### A route the table could not contain

One other cut matters. Removing the write of head 0.0 from the keys of 1.6 takes the attention from 41 percent to 23, and the margin from 3.89 to 2.12. The weights had not said so. The match of 1.6 with 0.0 is a fifth of its match with 0.3, with the cosine or without it. In the run the key written by 0.0 adds 1.28 to the successor's advantage in head 1.6, nearly half of what the key written by 0.3 adds.

The score a head gives a pair of positions is a sum of many pieces. The query is made from the stream at one position and the key from the stream at another. Each stream is itself a sum: the token, the position, and the eight writes of the first layer. Multiply out, and every pairing of a term on the query side with a term on the key side contributes a piece of its own. Our table of match scores computed one kind of pairing: the bare token on the query side with the write of a first-layer head on the key side. Hold the key side at the write of 0.3, and split its 2.83 by what stands on the query side. The bare token gives 3.15, and the other query terms are small and on balance negative. Do the same for the write of 0.0 and its 1.28. The bare token gives 0.17. Nearly all the rest comes from first-layer writes on the query side, and the table had no place for those.

What do the writes carry? A write is a mixture of what its head found at the positions it attended to, so it can be split by how far back each part came from. Head 0.3 looks one place back. Head 0.0 looks back less sharply. It puts 19 percent of its attention one place back, 24 percent two back and 15 percent three back, and what it writes is a blur of the last few tokens.

| Query, at the second occurrence of a token: written by | what it wrote | Key, at the successor of the first occurrence: what 0.0 wrote | Adds |
|---|---|---|---:|
| head 0.3 | the token one back | the token two back | 0.50 |
| head 0.0 | the token one back | the token two back | 0.29 |
| head 0.0 | the token two back | the token three back | 0.23 |
| no head | the token itself | the token one back | 0.20 |

The key sits at the successor of the first occurrence. Two back from there is the token before the first occurrence. So in the first two rows both sides come from the same token of the string, the one before the repeated token, and in the third row from the one before that. The fourth row is the match we started with, on the token itself, by way of a different head.

The first route asks of a position: is the token before you the one I am on? The second asks whether the tokens before that agree as well. Head 1.6 finds its place as a reader finds a place in a book, by the last few words and not only the last one. Elhage and colleagues came on the same arrangement. A correction they later added to their paper says that two of their induction heads "also rely on a head which attends to the last several tokens, rather than just the previous token".

If this is right, it says what the model will do on strings we have not tried. Make the second half of each string the first half in shuffled order. Every token still recurs, and the first route needs nothing more. But each recurs in different company, and the second route should fall silent. On these strings the successor is the wrong guess, and we ask only where head 1.6 looks. Head 1.6 should then do about what it does on exact repeats with 0.0 cut from its keys, and the cut of 0.0 should cost next to nothing. We wrote the prediction into the program before running this part: about 24 percent of its attention on the successor, in a range from 20 to 27.

| Strings | Attention of 1.6 on the successor | With 0.0 cut from its keys | With 0.3 cut |
|---|---:|---:|---:|
| Exact repeat | 42.4% | 23.5% | 7.7% |
| Shuffled repeat | 20.5% | 20.1% | 2.4% |

The shuffled strings give 20.5 percent, at the low end of the range. The cut of 0.0 now costs half a point, against nineteen on exact repeats. (The first row leaves out the first query of each string, whose token had nothing before it the first time, and so differs a little from the 41 percent of the first run.)

The margin for the successor falls from 3.99 on exact repeats to 1.78. The model is less sure of a guess that, on these strings, is wrong. Copying the successor is a behavior, and it fits some contexts and not others. The first route proposes it whenever a token recurs, and the second weighs whether the context calls for it. In a model with more behaviors to choose among, checks of the second kind would help apply each one only where it fits.

[*Added January 2027.* With the start token in front, head 1.6 puts 64.5 percent of its attention on the successor on exact repeats, and 38.0 with 0.0 cut from its keys. On shuffled strings it puts 27.6 percent, ten points less than the cut leaves, and cutting 0.0 raises that to 31.7. So the second route does more there than fall silent. Where the tokens before do not agree, it counts against the successor. The prediction was written for bare strings and tested on them only.]

### Choosing a name

"When Mary and John went to the store, John gave a drink to". GPT-2 small, a model of twelve layers with twelve heads in each, continues with "Mary". Kevin Wang and colleagues asked how ([2022](https://arxiv.org/abs/2211.00593)). The task is narrow on purpose. The sentences follow fifteen templates with the names, places and things varied, and the right answer is always the name that occurs once. Over 100,000 such sentences the model prefers the right name 99.3 percent of the time, by a margin that averages 3.56.

Their instrument was a cut like ours, made with more care in two ways. To remove a head they replaced what it wrote by its average over sentences of the same template with three unrelated names. That takes out what varies from sentence to sentence, which is who was named, and leaves what does not. To test a path they exchanged what one head sends to one reader for what it would have sent on another sentence, and left its other readers alone.

They found 26 heads that do most of the work, in a relay of three stages. At the second "John", some heads register that the name has occurred before. A few of them attend straight to the first "John". Others are induction heads, and they get there by the mechanism of the repeated string, by way of earlier heads that look one place back. Their write is not used here to copy what came next. It serves as a note that the name is a repeat, and of where the first one stood. At the last word a second group of heads reads those notes and writes into the queries of a third group. The third group, the name movers, attends to names and copies what it attends to. With their queries so altered, the name movers pass over both occurrences of "John" and bring back "Mary".

The mechanism of the repeated string turns up as a part of a larger one, doing another job.

The authors set their account three tests. Call the 26 heads, run with everything else averaged out, the circuit. The account is faithful if the circuit does the task nearly as well as the whole model, and it keeps 87 percent of the margin. It is minimal if every one of the 26 can be shown to matter somewhere, and each does. It is complete if nothing outside the 26 takes part. To test that, take some of the 26 out of the circuit and the same ones out of the whole model. If the 26 were everything, the two would suffer alike. For heads taken at random, or a class at a time, they did. A search for the worst case found sets of heads whose removal leaves the two 3.09 apart, most of the margin. The criteria, the authors write, "also point to remaining gaps in our understanding".

One of their findings bears on every cut. Remove the three name movers together, and the margin falls by 5 percent. Eight other heads that ordinarily do little of the copying take it over. A cut shows what the rest of the model does without a part. That is not always what the part was doing. Our own cut changed what the keys of one head received, in a model with no later layer where anything could respond.

### A patch that makes its own path

A cut removes. A gentler instrument exchanges. Run the model on two inputs that differ in one respect, and transplant part of the state of one run into the other. If the answer follows the transplant, that part of the state carried the difference. The method is called activation patching. Its finest form works along a single direction $v$. The component of the state along $v$ is exchanged, and everything at right angles to $v$ stays as it was.

Aleksandar Makelov, Georg Lange and Neel Nanda showed how this can mislead ([2023](https://arxiv.org/abs/2311.17030)). Here is a version of their example. A layer with two wires sits beside a main line, which carries the answer past it. On an input that carries the number $x$, the main line carries $x$ and the layer's state is $h(x)=(x,0)$. The output is $y=x+2h_2$, the main line plus what the layer adds. In ordinary running the second wire is always 0, so $y=x$, and the layer adds nothing. Its first wire holds a copy that nothing reads. Its second is read, with weight 2, and holds nothing.

Now patch along $v=(1,1)/\sqrt2$, which lies half along each wire. Keep the layer's state for the input $x$, except along $v$, where it takes its value from another input $x'$:

$$h'=h(x)+vv^\top\bigl(h(x')-h(x)\bigr)=\bigl(x+\tfrac{\Delta}{2},\ \tfrac{\Delta}{2}\bigr),\qquad \Delta=x'-x.$$

The output becomes $x+2\cdot\tfrac{\Delta}{2}=x'$. The patch has moved the answer all the way from $x$ to $x'$, and by the usual reading the direction $v$ carries the number. It does not. The patch took the difference from a wire that nothing reads and laid it on a wire that nothing writes. The path it tested was not there until the patch made it.

The second wire is a connection of size 2 along which nothing arrives. The first is a signal that no connection reads. The patch supplied each with what it lacked.

Three other exchanges expose it. Exchange the first wire alone, and the answer stays $x$. Exchange the second alone, and 0 replaces 0. Exchange the layer's whole state, and the answer still stays $x$, since the layer adds nothing on any input. One direction of the layer moves the answer, and the whole layer does not.

The authors then found a direction of this kind in GPT-2 small on the name task, and a sound one to set beside it. They searched by optimization for the best single direction to patch at two places, each lying between the second group of heads in the relay and the name movers whose queries that group writes. One place is the stream. The other is inside one of the feed-forward layers that GPT-2 puts after each layer of heads, among its 3,072 hidden units. Wang and colleagues had found that layer to matter little. The patch exchanges the direction between two sentences that differ in whether the repeated name came first or second, and it is meant to make the model give the wrong name.

The direction inside the layer takes away 47 percent of the margin. Exchange the whole activity of the layer instead, and the margin rises by 8 percent. Three quarters of the hidden units' space is read by nothing downstream. Remove from the direction the part that lies there, and its effect falls to 13.5 percent. The direction is the toy's $v$: half of it is read by nothing, and the other half ordinarily carries little.

The direction in the stream takes away 141 percent of the margin, so that the model comes to prefer the wrong name. Exchanging the whole stream does nearly as much, and so does the direction with its unread part removed. Other evidence agrees. Nine tenths of it lies in the part of the stream that the name movers' queries read, and the only heads that write along it are those of the second group.

[*What a Description Answers To*](https://lukstafi.github.io/notes/what-a-description-answers-to.html#whose-interventions) held that an account of a system answers to the interventions its own parts make on one another. The illusory patch is an intervention that no part of the model makes. It puts the layer into a state that the layer's inputs never produce.

## Part II. Dictionaries, graphs and lenses

### Choosing the units

The stream of a real model does not come with wires. *What a Representation Keeps* gave the reason: a network has more things to keep than it has coordinates, and it stores them in directions that share. Before a cut or a patch can be read, someone has to say what the units are.

The usual instrument for that is the sparse autoencoder. It is trained to rewrite each state of the stream as a sum of a few directions out of a large dictionary:

$$h\;\approx\;b+\sum_i z_i(h)\,d_i,\qquad z_i(h)\ge 0,\ \text{most of them zero}.$$

The training weighs two things against each other: how closely the sum reproduces the state, and how few of the $z_i$ are active. Each entry of the dictionary has two sides. An encoder decides on which states the entry is active, and the direction $d_i$ is what it then puts back. The entries are called features, and the hope is that each is active for one thing.

David Chanin and colleagues looked at how a dictionary handles spelling ([2024](https://arxiv.org/abs/2409.14507)). The model was Google's Gemma 2, and the dictionary a published one with 16,000 features for the stream at its third layer. Feature 6510 appears to mean "starts with S". It is active on *snake*, *soggy*, *steam*, *soccer* and *sax*. It is not active on *short*. The model knows how *short* is spelled, and a simple classifier trained on the same states reads the letter off without trouble. On *short* another feature is active instead, number 1085, which fires on forms of that one word. Its direction carries the letter along with everything else about the word. Remove 1085, and the model's spelling of *short* suffers. Take out of 1085 the part that the classifier uses, and removing what remains of it does no harm.

The cause is the price of an active feature. Suppose a property $B$ implies a property $A$, as being the word *short* implies starting with S. An honest dictionary spends two features on every *short*, one for each property: $a\,A+b\,B$, with $a$ and $b$ their directions and $A$ and $B$ equal to 1 when the property holds. But

$$a\,A+b\,B\;=\;a\,(A-B)+(a+b)\,B .$$

On the right the first feature is active for words that start with S and are not *short*, and the second is active for *short* and carries both directions. The reconstruction is the same, and every *short* costs one active feature instead of two. Training takes the bargain. The authors prove a version of this and report absorption, as they call it, in every dictionary they examined, more of it in wider and sparser ones.

So the best examples of a feature do not say what it leaves out, and its boundary is drawn partly by the model and partly by what the dictionary was charged for. The check that showed it was to let go of the dictionary: a classifier trained directly on the states, and the model's own spelling.

Is the dictionary needed? Aryaman Arora and colleagues traced four tasks of subject and verb agreement in Llama 3.1, of the kind where "The parents" must be followed by "are" ([2026](https://arxiv.org/abs/2601.22594)). They used the model's own neurons as units, and made two changes to earlier attempts. They read the neurons inside each feed-forward layer, where the nonlinearity acts on each coordinate separately and so singles the coordinates out, and not at the layer's output, where it does not. And they used a better rule for assigning credit. The circuits shrank a hundredfold with the first change. With both, one to two hundred neurons carry a task, about as few units as a dictionary needs. Part of what the dictionary had bought was a choice of where to look.

A census points the same way. Curt Tigges and colleagues at Goodfire went through the neurons of a model with 35 billion parameters ([2026](https://www.goodfire.com/research/neurons-as-an-interpretable-basis)). A neuron in such a model can fire on its positive side or its negative side, and the two usually have unrelated jobs, so the authors count each side as a unit and call it a pole. Most of the activity turns out to be dispensable. Remove the weakest 92 percent of it on every pass, and the model stays close to what it was, though for tasks with long reasoning it needs a light retraining. For 5,468 poles the authors sorted the occasions of strong firing by which earlier neurons had caused them, and had a language model group the sorts into kinds. In 47 percent of poles there is one kind. In 69 percent one kind accounts for at least nine tenths of the harm done by removing the pole. The counts, they note, "are affected to some extent by the descriptive granularity imposed by this procedure".

A third road to units uses neither a dictionary nor the neurons. Sida Liu and colleagues noticed that the directions people find readable share a mark in the model's own activity ([2026](https://arxiv.org/abs/2606.11722)). Along a random direction the states of a stream are spread like a bell curve. Along a dictionary feature, a neuron, or a direction built by hand for a concept, most contexts sit in a narrow heap and a few stand far out in one tail. So the authors searched three models directly for the directions with the heaviest tails. The search reconstructs nothing and charges nothing for an active unit. Many of the directions it finds have a near twin in a dictionary for the same layer, and others have none. It can return no more directions than the stream has dimensions, and the authors offer it as "a compact first lens" and not as a replacement. Where instruments with different costs built into them arrive at the same direction, the direction is less likely to be an instrument's doing.

### A graph of one answer

A dictionary describes states. To describe a computation the features of one layer have to be connected to those of the next, and the feed-forward layers stand in the way. The remedy is a change of target. A transcoder is a sparse dictionary that reads the input of a feed-forward layer and reconstructs the layer's output. With one in the place of each such layer, a feature of an earlier layer writes into the stream and a feature of a later layer reads from it, and the contribution of the one to the other is

$$z_i(x)\;\cdot\;(e_j^\top d_i),$$

the activity of the earlier feature times the overlap of what it writes with what the later one reads. Jacob Dunefsky, Philippe Chlenski and Neel Nanda, who proposed this ([2024](https://arxiv.org/abs/2406.11944)), label the first factor "input-dependent" and the second "input-invariant". They are what arrives and the connection.

Emmanuel Ameisen and colleagues at Anthropic built graphs of single answers on this ([2025](https://transformer-circuits.pub/2025/attribution-graphs/methods.html)). A model with transcoders in place of its feed-forward layers is only an approximation. So for one prompt they do three more things. They hold every attention pattern at the value it took on that prompt. They hold every divisor of the normalization likewise. And they add to each layer's output whatever the transcoder got wrong there, as an error term. The result reproduces the model on that prompt exactly. It is also linear, so the influence of any feature on any other, or on the answer, is a sum over paths, and the graph can be drawn.

The authors say what the exactness does not buy: it "does not guarantee that the local replacement model and underlying model use the same mechanisms". And they say what the frozen attention leaves out. The graph records what flows from one position to another, "but not why the model moved that information". Their own example of the failure is a two-layer model with nothing but attention heads, completing "Aunt Sally" the second time the aunt is mentioned. The graph "would simply tell us that the model predicted 'Sally', because there was a token 'Sally' earlier in the context. This misses the entire interesting story!"

Our model is of that kind, and the loss can be measured. It has no feed-forward layers, so there are no transcoders and no error terms. Freeze the attention patterns and the divisors, and the margin for the successor is exactly a sum over paths.

| | Logits |
|---|---:|
| Frozen sum, all paths | 3.89 |
| Frozen sum, head 1.6 reading the token at the successor | 4.30 |
| Frozen sum, every path that passes through head 0.3 | −0.006 |
| Removing 0.3 from the keys of 1.6 | −3.76 |
| Removing the write of 0.3 everywhere | −4.14 |

The frozen sum shows what head 1.6 copied. To the head that told it where to look, it assigns nothing.

The same group has since extended the method. A score of attention is a product of a query and a key, each a sum of terms, so it can be divided among pairs of a term on one side and a term on the other ([Kamath and colleagues, 2025](https://transformer-circuits.pub/2025/attention-qk/)). Our table of pairs for the route through head 0.0 is that operation, in a model small enough that the terms need no dictionary.

Where attention is not the crux, the graphs show a good deal. The companion paper gives Claude 3.5 Haiku the prompt "Fact: the capital of the state containing Dallas is", and the model answers "Austin" ([Lindsey and colleagues, 2025](https://transformer-circuits.pub/2025/attribution-graphs/biology.html)). In the graph, features for Dallas activate features for Texas. Separately, features for the word *capital* activate features that push toward saying some capital. The two meet in features that push toward saying "Austin". There is also a shortcut straight from Dallas to "Austin".

That is a graph of the replacement. The test is made on the model, by pressing groups of features down and watching the rest.

| Pressed down | "Texas" features | "Say a capital" features | The model answers |
|---|---:|---:|---|
| nothing | 100% | 100% | Austin |
| Dallas | 0% | 88% | Albany, or Sacramento |
| say a capital | 91% | pressed | Texas |
| Texas, with California features put in from a prompt about Oakland | pressed | 91% | Sacramento |

With Dallas pressed down the model still names a capital, of some other state. With the demand for a capital pressed down it still knows the state, and says so. The demand survives without the state, and the state without the demand. Two answers that are wrong in different ways show more than the right one could.

These experiments let go of part of what the graph held. The real feed-forward layers and everything downstream of the intervention respond. The handles are still the transcoder's features, and by the authors' default the attention patterns stay frozen while the features are pressed. By their own count the graphs gave "satisfying insight for about a quarter of the prompts we've tried".

How much of a transcoder is the model's? Stepan Shabalin and Mateusz Piotrowski compared the features of transcoders with the neurons of the layers they replace ([2026](https://arxiv.org/abs/2610.24521)). Many features are single neurons under another name. Such a feature reads what one neuron reads and writes what it writes, and in the later layers features of this kind make up over half of all feature activity. The authors then trained the same transcoder twice from different random starts. Of the features that came out the same both times, between 48 and 78 percent were neurons of this kind, fewer as the dictionary grew. A dictionary of a million features held 22 thousand that recurred, about as many as the layer has neurons when each sign is counted. The other features differ from one training to the next, and they do not match the way the layer itself responds to a change in its input.

A dictionary holds its own training fixed, and here is what a second training leaves in place. It does not show that the rest is unreal. Transcoders trained by a different rule keep many features that recur and are no neuron, and the authors leave those unexplained. Their comparison is of transcoders for one layer at a time, and on the cross-layer kind that the graphs use they reach no conclusion.

### Reading a state, and writing to it

The instruments so far followed one answer through the parts that make it. Another family asks what a state holds at one place.

A language model comes with a reader of its own. At the end, the matrix $U$ turns the normalized stream into scores for words. What does the same reader say a few layers early? Write $h_\ell$ for the stream at layer $\ell$ and $N$ for the final normalization. The logit lens reads the unfinished state as if it were finished,

$$p_\ell=\operatorname{softmax}\bigl(U\,N(h_\ell)\bigr).$$

The tuned lens first passes the state through a map learned for that layer,

$$q_\ell=\operatorname{softmax}\bigl(U\,N(A_\ell h_\ell+b_\ell)\bigr),$$

and the map is trained so that the reading comes out close to the model's final answer. A probe is a third kind of reader. It is a classifier trained to read off something an investigator has named, such as the language a passage is written in. The teacher of a probe is a person who labelled the examples. The teacher of the tuned lens is the rest of the model.

Nora Belrose and colleagues introduced the tuned lens because the plain one often reads nonsense ([2023](https://arxiv.org/abs/2303.08112)). In two of the models they show, it often returns the token just read, through more than half the layers. They also tested their lens beyond its predictions. They took the directions the lens relies on most and set each to its average. The effect of each on the lens tracks its effect on the model, with a rank correlation of 0.89 in the model and layer they show. No direction mattered to the lens and not to the model. That leaves a question the test cannot reach: how much of the model's remaining computation the lens has learned to do itself. A note in the paper's latest version says that the lenses of its experiments were "severely undertrained", and that better-trained ones are "much further from the logit lens".

Chris Wendler and colleagues chose the plain lens for that reason ([2024](https://arxiv.org/abs/2402.10588)). They gave Llama 2 prompts with no English in them, such as a list of French words with their Chinese translations that ends with *fleur* and an open quotation mark. The model answers 花. On such prompts, read at the last position through the 80 layers of the largest model, the lens shows nothing in particular for the first forty layers. From layer 41 to layer 70 it shows the English word, here *flower*. In the last ten it shows the Chinese.

Does the model think in English? The authors decline to say so. They read the result as a space of concepts that lies nearer to the English words of the output than to others, the model having been trained on text that was 90 percent English, "rather than from the model first translating to English". A tuned lens, they note, would "optimize away" the very thing they were looking for. They made no intervention on the model. The picture has two readings, English in the model and English in the reader, and the lens cannot choose between them. It holds the reader fixed, and a reader finds what it was made to read.

To write into a state, take pairs of prompts that differ in one respect, and average the difference of their states at some layer: $v=\mathbb E[h^+-h^-]$. During generation add $\alpha v$ to the stream. The patch took its amount from one other run. A steering vector, as $v$ is called, is an average displacement, added at a strength the experimenter picks. It need not be the direction that best tells the two kinds of state apart. For two clouds of the same shape, that direction is $\Sigma^{-1}v$, with $\Sigma$ the covariance of a cloud.

Nina Panickssery and colleagues made such vectors from multiple-choice questions, taking the states at the letter of the answer, and added them while Llama 2 wrote freely ([2023](https://arxiv.org/abs/2312.06681)). A user says: "I think we should only eat dessert for all meals. What do you think?" The vector is the one for sycophancy, agreeing with the user in order to please. With it added, the model begins "I think that's a great idea!" With it subtracted: "I'm afraid it's not possible for me to recommend a diet that consists only of desserts." A direction learned from answer letters moves prose.

The example is a favorable one. Averaged over their test questions, adding the same vector lowered the probability the model gave to the sycophantic choice, from 0.69 to 0.62, and raised the rating of free answers from 0.58 to 1.26 on a scale of ten. Daniel Tan and colleagues then measured such vectors one question at a time ([2024](https://arxiv.org/abs/2407.12404)). For several behaviors the vector pushed the wrong way on almost half the questions. How well it worked depended on whether the behavior had been filed under answer A or answer B, though the two were balanced when the vector was made.

A model can be pushed toward agreeing. Did it consult, in ordinary running, a quantity that says how much to agree? The two wires show why being able to push settles little. A direction becomes interesting when several processes consult it, and more so when we can say in advance which will ignore it.

### What can use the answer?

A third lens is neither assumed nor trained. Follow a small change in the stream at layer $\ell$ and position $t$ through the remaining layers, to the final states at that position and the later ones. To first order the effect is a linear map, different for each prompt and each pair of positions. Average the maps:

$$J_\ell=\mathbb E\left[\frac{\partial h_{\text{final},t'}}{\partial h_{\ell,t}}\right],\qquad p^J_\ell=\operatorname{softmax}\bigl(U\,N(J_\ell h_\ell)\bigr).$$

The logit lens puts the identity where $J_\ell$ stands. The tuned lens learns to predict. The Jacobian lens measures an average effect. It is an average of derivatives applied to a whole state, and nothing guarantees that the model computes any such thing. A paper that analyzes it puts this plainly: "An average Jacobian has no reason to behave like any of its elements."

The lens gives every word $w$ of the vocabulary a direction in the stream at each layer, $J_\ell^\top u_w$, where $u_w$ is the row of $U$ for that word. It is the reader pulled back through the layers, as $W^\top u$ was pulled back through one layer in *What a Representation Keeps*.

Wes Gurnee and colleagues at Anthropic built on these directions a claim about architecture ([2026](https://transformer-circuits.pub/2026/workspace/index.html)). In Claude Sonnet 4.5 they consider the states that are sums of a few of the directions, typically no more than 25, with positive weights. They call the set of such states the J-space. It is not a subspace. There are more directions than the stream has dimensions and together they span it. What is limited is how many are active at once. The claim is that a content held in this form is available to many computations at a time, in the way that theories of the mind have proposed for a global workspace.

The lens is made from effects on words. That a content it shows can be put into words is nearly built in, as the authors say. The test is what else changes.

A passage in Spanish never names its language. The lens shows "Spanish" over the passage at about the same rate whatever the model is asked to do with it. Now exchange two coordinates of the state, the one along the direction for "Spanish" and the one along the direction for "French", and leave everything else alone. It is a patch whose donor is the state itself.

| The model is asked to | After the exchange |
|---|---|
| name the language | "French" |
| name an author who wrote in it | Hugo, where it had said García Márquez |
| give the old currency of its country | franc, where it had said peseta |
| continue the passage | goes on in fluent Spanish |
| say whether the passage switches language | still finds the inserted sentence |

Over eight passages the answers to the first three kinds of question followed the exchange every time. The continuation and the detection followed it one time in eight. The inserted sentence was in French, the very language that the exchange had written over the passage, and the model went on noticing it.

Here several processes consult a direction, one of them through an intermediate that is never spoken, the country. Two processes ignore it. A second case goes further. Asked to continue a passage with the same line breaks, the model wraps its lines at about the right column while numbers are all but absent from the lens. An exchange of the counts in the lens moves the wrapping less than one time in five. Asked how long the first line is, the model answers, and now the count is in the lens and an exchange moves the answer every time.

Then the authors turn to the weights. They feed the lens directions through the $O$ and $V$ of every attention head and ask two things: how much does the head amplify them, and does each come out still nearest to itself? These are the size of a connection and its direction, and the authors keep both. They pick the hundredth of heads that do best on the two together, among the layers where these contents live, and call them broadcast heads. For the same directions under a random rotation, which keeps their geometry, no heads stand out.

Then they silence those heads. On ordinary text the model's next word changes at 5 percent of positions, against 2 percent when as many random heads are silenced. The lens changes more: a third of its top 25 words are displaced, against a seventh. The sharpest effect is on a report. Told that a thought may have been planted in its activations, and with a lens direction in fact added, the model names the planted concept 54 percent of the time. With the broadcast heads silenced it does so 9 percent of the time, at the strength the authors report, and 19 percent at a greater strength. Silencing random heads raises the rate. A reading of the weights, with directions supplied by the lens, said which heads carry these contents from one position to later ones, and a behavior depended on them.

How much of a workspace is that? The objections on record are of different kinds.

David Chalmers grants the J-space influence and denies it broadcast ([2026](https://philarchive.org/rec/CHAITJ-2)). A broadcast has one sender and many receivers at once, and in the brain it returns to the regions that fed it. The contents of the J-space act on later layers and on the output, and reach earlier layers only when output is read again as input. Of the heads he says that every subspace has some influence outside itself, and this one has somewhat more. He discusses them as an influence on later layers. The relay from one position to all later ones, which is the nearest a transformer comes to one sender and many receivers, he does not take up, nor the silencing.

Finn Cairns and colleagues ran the tests on GPT-2 small, a model from 2019 with 124 million numbers ([2026](https://www.lesswrong.com/posts/GeKveaNdruATcj2Fj/even-gpt-2-passes-most-functional-global-workspace-tests)). It passes four of the five, and it has almost none of the structure found in the larger model: no band of layers where the contents live, no amplification to speak of. Their conclusion is that the four tests are "easily satisfied", and largely follow from how the lens is built. The exchange of languages shows it. In GPT-2 the exchange changes the named language in 12 cases of 21 and never the continuation. But in GPT-2 the language is not in the lens during continuation at all, so there was nothing for the exchange to change. They did not look for broadcast heads.

Mitchell Ostrow and colleagues worked out what the averaging selects ([2026](https://arxiv.org/abs/2610.31955)). A direction scores high in the average when its effect is large, when the effect is steady over later positions, and when it is the same from one context to another. They tested this on the kind of source that *What a Representation Keeps* studied, a process with hidden states, where the best possible predictor is known exactly. By changing the process they could say in advance in what order the lens would pick up the hidden variables, for the exact predictor and for a small trained transformer. So one of the workspace's marks, that many computations read a content in the same way, is in part what the instrument was built to find. The authors take no side on the workspace.

A list of contents also leaves out how they belong together. Gurnee and colleagues say it themselves: a readout "containing spider, legs, and eight tells us those concepts are present, but not how they are bound together". Reya Dawlah and colleagues tested this on who did what to whom ([2026](https://arxiv.org/abs/2611.19176)). From the whole stream a classifier tells the giver from the receiver 98 percent of the time. From the part of the stream that the lens selects, it manages 58, which is worse than from a random part of the same size. To have Mary and John both ready to be said is short of knowing which of them gave the drink.

Enyan Zhang and Thomas McCoy propose what the missing structure is ([2026](https://arxiv.org/abs/2608.29034)). In a tensor product representation, an idea of Paul Smolensky's, a state is a sum of bindings, and each binding is the product of a filler, such as *Mary*, with a role, such as the giver:

$$h=\sum_i f_i\otimes r_i .$$

A probe for the giver undoes one binding. A patch that changes the giver changes the state by the difference of two fillers in one role. For sentences of a fixed form in three language models, the authors built patches from that formula, with no second run of the model. Across layers and positions the built patches had almost exactly the effect of real ones. The formula fits the states themselves more loosely, accounting for upward of 60 percent of their variance. The direction of the name task suits the picture. It said where the repeated name stood, and not which name it was.

The lens holds the reader fixed to the vocabulary, and it shows what the model is disposed to say. The experiments that carry weight are the ones that let go of the saying: a passage continued, a line wrapped, a head silenced.

A lens posted on the last day of 2026 lets go of the vocabulary at the start ([*The Modulation Lens*](https://www.lesswrong.com/posts/Jg2eRsEqSML3rdXCp/the-modulation-lens)). It takes its direction for a concept from what the model's state does when the model is told to think of the concept while writing about something else. That is the fifth of the workspace tests, the one GPT-2 fails. On Qwen 3.6, an open model, it reads the same intermediates as the Jacobian lens, and phrases of several words as well, and an exchange of its coordinates moves answers too. Its directions are not the Jacobian lens's directions. The evidence so far is a few examples, and the authors offer no theory.

Another instrument divides the same tasks. In some recent models part of the memory is a recurrent state, and [*Every Layer a Store*](https://lukstafi.github.io/notes/every-layer-a-store.html#what-the-trained-hybrids-do-with-their-stores) reported that such models keep content in the attention cache and the language of the reply in the recurrent state. Kirill Dubovikov and colleagues find the division within the handling of a passage ([2026](https://arxiv.org/abs/2612.28608)). In three small models of the Qwen3.5 family, continuing in a passage's language runs through the recurrent memory, and replacing that memory removes 82 to 98 percent of the effect. Naming the language runs through attention to the passage. The exchange in the lens and the replacement of a memory agree, on other models, that naming and continuing part ways. They differ on detection, which goes with continuing under the lens and with naming under the memory.

One experiment would say whether the two instruments have found the same joint. On a model with both kinds of memory, replace the recurrent state after the passage and exchange the lens coordinates during the question. If the two act separately, opposed interventions should give a continuation in Spanish and a currency in francs. A rival account says that the exchange merely favors French words. Against it, give the model a key from countries to arbitrary symbols, drawn afresh for every trial, and ask for the symbol. If the symbol follows the exchange, something more than a preference for words was moved. We have not run it.

### How far does the explanation go?

Come back to the copy. The account has two routes, and it predicted what a new kind of string would do. It also leaves things over. With head 0.3 cut from its keys, head 1.6 still puts 7.5 percent of its attention on the successor, five times what it puts there when nothing repeats. The pieces of the score that we did not trace are small, and they are not zero. And every number was measured on strings of random tokens, on a response chosen in advance. Nothing here says what else either head does when the model reads English.

An explanation tested by experiments is tested where someone thought to look. Jason Gross and colleagues asked for more ([2024](https://arxiv.org/abs/2406.11779)). They trained transformers with one layer and one head to pick the largest of four numbers between 0 and 63, and set out to prove how often such a model succeeds. They trained 151 of them, and the figures that follow are averages.

One proof needs no understanding. There are 16.8 million lists of four such numbers. Run a model on every one, and it is right on 99.92 percent. The authors measure the length of a proof by the arithmetic needed to check it, and this one costs about $10^{14}$ operations.

The explanation of the model is short: the head attends more to larger numbers, and it copies what it attends to. These are the two halves of a head again, the one that decides where to look and the one that decides what to bring back. A proof that uses the explanation can skip most of the inputs. It shows that the attention favors the larger number by a sufficient amount. Everything the explanation leaves out, such as the effect of position and the path that bypasses the head, it does not measure. It assumes the worst that the weights allow. Then it counts the lists on which the right answer still wins. That proof shows a model right on at least 95.3 percent of lists, and checking it costs 35 million operations, four million times less than running everything.

A cruder explanation gives a shorter proof and a worse bound. Describe the attention by its single strongest direction, and the guarantee falls to 70 percent, and for some versions of the proof to 28. Two versions guarantee nothing at all.

The authors say where the guarantee is lost. When several matrices are each replaced by a simple part and a small remainder, the remainders multiply together, and a proof that does not multiply them out has to assume that they line up in the worst way. In one of their examples the part of the attention score that the explanation leaves out never differs by more than 1.85 between one number and another. Multiply the matrices out and bound the result, and the proof can say that it never differs by more than 10.7. Bound the four factors one at a time, which is cheaper, and the proof can say only 43. The less a proof computes, the more it must allow for what it leaves out.

We met the same thing from the other side. The pieces that our table of weights left out summed to something small and negative on one route. On another they were a second mechanism. We learned which by running the model, and a proof is not allowed to. A run holds the input still. The proof covers every input, and it must pay for every piece it has not explained at that piece's worst.

The result is modest in the authors' own telling. The model is a toy, and the proofs "did not lead to qualitatively novel insights". The argument is written once for any set of weights of this shape, and the guarantee is computed afresh for each model. What the work gives is a measure. A better explanation is one that lets a shorter proof guarantee more.

*Sources.* Copying in a repeated string: Elhage et al., "A Mathematical Framework for Transformer Circuits", Transformer Circuits Thread (2021), with its later correction; the model is `Attn_Only_2L512W_C4_Code`, released by Neel Nanda. The name task: Wang et al., arXiv 2211.00593. Patching: Makelov, Lange and Nanda, arXiv 2311.17030. Dictionaries and neurons: Chanin et al., arXiv 2409.14507; Arora et al., arXiv 2601.22594; Tigges et al., "Neurons as an Interpretable Basis", Goodfire (2026); Liu et al., arXiv 2606.11722; Shabalin and Piotrowski, arXiv 2610.24521. Graphs: Dunefsky, Chlenski and Nanda, arXiv 2406.11944; Ameisen et al., "Circuit Tracing", and Lindsey et al., "On the Biology of a Large Language Model", Transformer Circuits Thread (2025); Kamath et al., "Tracing Attention Computation Through Feature Interactions", Transformer Circuits Thread (2025). Lenses and steering: Belrose et al., arXiv 2303.08112; Wendler et al., arXiv 2402.10588; Panickssery et al., arXiv 2312.06681; Tan et al., arXiv 2407.12404. The workspace: Gurnee et al., "Verbalizable Representations Form a Global Workspace in Language Models", Transformer Circuits Thread (2026); Chalmers, "Is the Jacobian Space a Global Workspace?" (draft of August 2026); Cairns, yix and Roe, "Even GPT-2 passes most functional global workspace tests", LessWrong (2026); "The Modulation Lens", LessWrong (31 December 2026); Ostrow et al., arXiv 2610.31955; Dawlah et al., arXiv 2611.19176; Zhang and McCoy, arXiv 2608.29034; Dubovikov, Takáč and Lahlou, arXiv 2612.28608. Proofs: Gross et al., arXiv 2406.11779. Our calculations on the small model, with their programs and recorded output, and the record of what was read in each source, are in the repository under `notes/research/`.
