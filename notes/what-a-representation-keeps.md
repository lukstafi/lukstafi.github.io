---
title: "What a Representation Keeps"
subtitle: "A trained network holds what the past says about the future. The task decides how much of that to keep, and the training decides in what form"
author: "Łukasz Stafiniak and Claude (Anthropic)"
date: 2026-12-31
header-includes:
  - |
    <style>
    .katex-display { overflow-x: auto; overflow-y: hidden; padding: 0.3em 0; }
    .katex-display > .katex { width: max-content; min-width: 100%; }
    article table { display: block; max-width: 100%; overflow-x: auto; }
    </style>
---

*A continuation of [How Far the Data Reaches](https://lukstafi.github.io/notes/how-far-the-data-reaches.html), which asked what a sample can teach a network. It can be read on its own.*

Take a machine that prints bits by a simple rule. It tosses a coin and prints the result. It tosses again and prints that. Then it prints whether the two results differed, 1 if they did and 0 if they did not, and starts over.

Suppose you have to guess each bit before it is printed. The first bit has just come out, and it was a 1. What do you know about the next one? Nothing: it is a coin toss, as it would have been after a 0. For the guess in front of you the two cases are the same, and a guesser who cared about nothing else could forget which of them occurred. One bit later the guesser would regret it. The third bit is certain to anyone who remembers the first two, and a coin toss to anyone who has lost either.

A good guesser therefore keeps a difference that its next guess does not use.

A trained network turns its input into one vector of numbers after another, layer by layer. These vectors are its representations. They keep some differences between inputs and drop others, and it is natural to ask which, and why those. The three bits already give half of the answer. What has to be kept is settled by the future, and by more of it than the next step.

## What the past says about the future

### Beliefs

The machine has a hidden state. At any moment it stands at some place in its cycle, with some results already tossed, and the printed bits are all an observer gets to see. An observer who knows the rule can do no better than to hold a probability for each hidden state and to revise the probabilities as bits come in. Such a list of probabilities is called a *belief*.

Beliefs come from the theory of acting under uncertainty, where a robot has to choose its next move without seeing exactly where it is. The theory's basic result is that the belief is enough. It is "a sufficient statistic for the past history" ([Kaelbling, Littman and Cassandra 1998](https://people.csail.mit.edu/lpk/papers/aij98-pomdp.pdf)): once you have it, going back over everything you saw tells you nothing more about the present state, and so nothing more about what comes next.

Two pasts that lead to the same belief can be treated as one. Two pasts that lead to different beliefs give different odds to some future, unless the hidden states themselves are redundant, and a predictor that merged them would sooner or later pay for it.

Beliefs have a shape. With three hidden states a belief is three numbers that add up to one, and it can be drawn as a point in a triangle whose corners are the states of certainty. Not every point can be reached. For some sources the reachable points form a fractal, as on the left below.

![Every belief an ideal observer can reach within nine tokens, for a source with three hidden states. Left: each point is a belief, placed by its three probabilities. Right: the same points after an invertible linear map. The two versions predict every future equally well.](images/representation-beliefs.svg)

### Why a linear form is natural

Write the belief as a row vector $b$. For a string of tokens $w$, let the matrix $T_w$ hold the chances of passing from each hidden state to each other one while printing $w$. Then the chance that $w$ comes next is
$$P(w\mid b)=b\,T_w\mathbf 1,$$
where $\mathbf 1$ is a column of ones. The formula is linear in $b$, for every $w$ of every length.

So a network whose activations contain the belief, up to a linear map, holds the odds of every future one matrix multiplication away. Matrix multiplications are what the layers of a network do between their nonlinear steps. The theory of action has a companion fact. The value of following a fixed plan is linear in the belief, and over a limited horizon the best achievable value is the largest of finitely many such linear functions.

This makes the linear form convenient. It does not show that training will find it. And the very end of the network is an exception, since what it has to produce are logarithms of probabilities.

### Whose hidden states?

A belief is a probability for each hidden state, and nobody sees the hidden states. Different mechanisms can print the same bits with the same frequencies. An observer who knows only what is printed has no reason to prefer the hidden states of one mechanism to those of another. What, then, is the belief that a network ought to hold?

Michael Littman, Richard Sutton and Satinder Singh proposed in [2001](https://proceedings.neurips.cc/paper_files/paper/2001/file/1e4d36177d71bbb3558e43af9577d70e-Paper.pdf) to drop the hidden states. Let the state be a list of predictions: the odds, given the past, of a few well-chosen futures. If the futures are chosen well, the odds of every other future follow from these by a linear formula. The authors prove that the list never needs to be longer than the number of states in the smallest hidden mechanism.

A table shows what is going on. Give it a row for every possible past and a column for every possible future, and write in each cell the chance of that future after that past. The table is infinite, and it contains everything there is to know about the source as a predictor meets it. In the theory of [Singh, James and Rudary (2004)](https://arxiv.org/abs/1207.4167) the table is not a model of the source but "should be viewed as the system itself". Its rank, the number of independent rows, is the number of coordinates that the smallest linear state needs.

The same table says how far that state is determined. A smallest state is a way of writing the table as a product: a matrix that assigns each past its state, times a matrix that turns states into odds. Two such factorizations of one table differ by an invertible matrix placed between the factors, and by nothing else. The source fixes the space in which the state lives, and it fixes which pasts lie where relative to one another, up to a linear map. It does not fix the axes. No coordinate of the state has a meaning of its own that the source could vouch for. In the figure, the triangle on the right is as good a state as the one on the left.

### What networks hold

Do trained networks hold beliefs? Adam Shai and colleagues tested it in [2024](https://arxiv.org/abs/2405.15943). They trained small transformers to predict the next token of sources whose hidden mechanism they knew. For each input they computed the belief an ideal observer would have. Then they looked for a linear map from the network's activations to the beliefs. The source of the figure above was one of their two main cases, and the fractal was there, in the activations of the last layer.

The other case was the machine with three bits. Here the test is sharper, because many different beliefs give the same odds for the next bit. If the network kept only what its next guess needs, pasts with equal next-bit odds would lie close together. They do not. Distances between the network's states follow distances between beliefs (R² = 0.95) much more closely than distances between next-token predictions (R² = 0.31).

For the three-bit machine, though, no single layer held the belief. It appeared only when the activations of all the layers were read together, and by the last layer it was gone. The last layer needs only the next token.

These sources are tiny, with three to five hidden states. Daniel Balcells and colleagues took the step to real language models ([2026](https://arxiv.org/abs/2609.17376)). They prompted six open language models with long outputs of forty small sources that the models had not been trained on. The models learned to predict them within the prompt, and the beliefs could be read off their activations by a linear map, with peak R² values between 0.83 and 0.99. Overwriting the state with an unrelated belief spoiled the predictions, so the models were using what the probe found. The authors chose sources that are easy to predict and whose beliefs have a distinctive shape, and they caution that a linear fit can find structure where there is none.

The table can also have a small rank when no finite hidden mechanism produces it. The small linear state then exists, and there is no list of hidden states behind it. Paul Riechers, Thomas Elliott and Adam Shai trained networks on such sources ([2025](https://arxiv.org/abs/2507.07432)) and report that the activations match the small linear state better than they match a finite classical approximation. The authors call these states "quantum" and "post-quantum", after the mathematics that describes them. The networks are ordinary ones and no quantum physics is involved. What the result suggests is that a network does not look for the mechanism that a person would write down. It finds the space of the table.

### When the task is to act

A predictor is answerable for every token to come. An agent is answerable for its reward. If the guesser of the three bits were paid only for the two coin tosses, no memory would help, and remembering the first bit would be a waste. In general an agent needs the differences that bear on its reward, and those it needs in order to keep its own state up to date. The game player MuZero is built on this: its learned model is trained to predict [reward, value and policy](https://lukstafi.github.io/notes/the-given-and-the-found.html), and not to reproduce the board.

Language models are trained first to predict and then to earn reward. What becomes of the differences that prediction needed and the reward ignores?

Weihan Li and colleagues followed them in a setting where the belief is known exactly ([2026](https://arxiv.org/abs/2610.05292)). They separate three things that can happen. A difference can be erased. It can stay in the representation while decisions stop depending on it. Or it can stay and be used, at a smaller amplitude. Erasure turned out to be the rare case: "what next-token prediction can see stays decodable under all practical objectives while its variance contracts". Training that is penalized for straying from the original model goes on using the difference where the original did. Without the penalty, decisions can stop using it although it is still there.

To get erasure the authors had to press, with strong weight decay over ten times the usual number of steps. The differences that matter only for later tokens then vanished. The differences that show in the next token's odds met an odder fate. A probe could still recover them almost as well as before, but the network's decisions hardly depended on them, and together the ignored differences took up a five-hundredth of their former share of the variance.

A probe that finds something in a network shows that it is there to be found. It does not show that the network still has a use for it. For that one has to ask how strongly the network itself reads it.

## What a layer reads

Let a layer receive a vector $h$ and compute $z=Wh$. A direction $v$ of the input with $Wv=0$ makes no difference to the layer: move the input along it and the output stays the same. The matrix $W^\top W$ records how strongly the layer reads each direction, since $v^\top W^\top W v$ is the squared length of $Wv$. In the same way $WW^\top$ records how strongly the layer writes each direction of its output. For a direction $u$ of the output, $u^\top WW^\top u$ is the squared length of $W^\top u$, and that length is the farthest an input of length one can push the output along $u$: $u\cdot Wh=(W^\top u)\cdot h$.

What decides how strongly a direction is read? For one recipe of training there is an exact answer. Suppose the loss includes weight decay, a penalty of $\tfrac\lambda2\lVert W\rVert^2$, and training has run until the gradient vanishes. Then
$$\lambda\,W^\top W\;=\;-\frac1n\sum_{i=1}^n W^\top\frac{\partial \ell_i}{\partial z_i}\,h_i^\top\;=\;-\frac1n\sum_{i=1}^n\frac{\partial \ell_i}{\partial h_i}\,h_i^\top ,$$
where $\ell_i$ is the loss on example $i$, $h_i$ is what the layer received on it, $z_i=Wh_i$ is what it computed, and the gradients are columns. Enric Boix-Adserà and colleagues call this the Features at Convergence Theorem ([2025](https://arxiv.org/abs/2507.05644)). The two steps are its proof. At the end of training the pull of the data on $W$ balances the pull of the decay, and the first step is that balance multiplied by $W^\top$. The second is the chain rule.

The formula says that a layer reads a direction exactly as strongly as the loss responds to the activations along it. Weight decay wears every connection down a little at each step. A connection survives when something further on keeps renewing it.

Multiply the same balance by $W^\top$ on the right, and it gives what the layer writes:
$$\lambda\,WW^\top\;=\;-\frac1n\sum_{i=1}^n\frac{\partial \ell_i}{\partial z_i}\,z_i^\top .$$
The two formulas have the same form, one in terms of what comes in and the other in terms of what goes out. In a network of linear layers the output $z_i$ of one layer is the input $h_i$ of the next. The right-hand sides are then the same sum, so at the end of training what one layer writes is what the next layer reads, as whole matrices:
$$W_{l+1}^\top W_{l+1}=W_lW_l^\top .$$

Between the layers of a ReLU network stands the nonlinearity, which passes positive values and turns negative ones into zero. Then the argument goes through one neuron at a time and no further. The strength with which a neuron is written equals the strength with which it is read. About pairs of neurons the argument says nothing. (Simon Du, Wei Hu and Jason Lee proved the counterpart for training without decay in [2018](https://arxiv.org/abs/1806.00900): the differences between the two sides never change, so a network that starts with small weights stays nearly balanced.)

![What the first layer writes and what the second layer reads, in two small trained networks with eight hidden units. Each cell is a pair of units, and the diagonal holds the units by themselves. In the linear network the matrices agree to about thirteen digits. In the ReLU network the diagonals agree and the rest does not.](images/representation-write-read.svg)

The smallest example fits in a line. Let the network compute $[x_1]_++[x_2]_+$, with one ReLU neuron for each input and output weights of 1. Its first layer writes the identity matrix: two neurons with nothing in common. Its second layer reads the matrix whose four entries are all 1: it adds the two neurons, and cares only about their sum. The diagonals agree, and off the diagonal the layers have different views of the same pair.

All of this belongs to one recipe. Language models are trained with AdamW, an optimizer that rescales the step for every weight separately and applies its decay outside the loss, and they are not trained until the gradient vanishes. We trained the same small networks both ways on a stream of fresh, noisy data. With plain gradient descent the match between neighbors held to within 2 percent. With AdamW it failed, even one neuron at a time, by 60 to 400 percent. A weaker statement mostly survived: layers stop reading directions of the input that carry nothing. So the formula makes "what the network reads" exact in a solved case, and says what to measure in the others. It is not a description of a language model.

## One neuron or many

People who look inside networks have long disagreed about where to look. One party reads single neurons. The other holds that meaning is spread over many neurons at once, as an image is spread over a hologram, and that a single one tells you little. The table of pasts and futures takes no side: it fixes a space and no axes. If some axes are special, something else must have made them so.

Ask first whether the axes could be turned without anyone noticing. In the attention layer of a transformer they can. A query and a key meet only through their inner product, so, as a team at Goodfire puts it, "we can arbitrarily rotate the queries and keys together without changing a single attention score" ([Cammarata et al. 2026](https://www.goodfire.com/research/neuron-based-attention-might-just-work)). One coordinate of a query means as little as one coordinate of a point on an unmarked globe. (The rotary position codes that many models use take away part of this freedom.) Word vectors are in the same position. So is the wide student of [*How Far the Data Reaches*](https://lukstafi.github.io/notes/how-far-the-data-reaches.html#a-spectrum-that-is-learned), whose output and penalty depend only on $W^\top W$.

A layer of ReLU neurons is different. Turn its axes and the function changes, since each neuron decides for itself whether to pass its value on. Only reordering the neurons and rescaling them leaves the function alone. The figure above is the trace of this difference. Where the space can be turned, neighbors agree about the whole space. Where it cannot, they agree about the neurons.

The Goodfire team turned the observation into a design. They gave each query and key a small layer of ReLU neurons of its own, inside a language model of 26 billion parameters whose other parts they left alone. Many of the new neurons can be read. One fires on closing parentheses, and works with one that fires on opening parentheses.

Two qualifications keep this from being a rule. The optimizer can make axes special where the function does not. Adam rescales each coordinate separately, and Nelson Elhage and colleagues "provisionally conclude" that this is why certain coordinates stand out in a part of the transformer that could be turned freely ([2023](https://transformer-circuits.pub/2023/privileged-basis/index.html)). Such axes are real for the training and idle in the computation, as [*What a Description Answers To*](https://lukstafi.github.io/notes/what-a-description-answers-to.html#whose-interventions) argued.

The other qualification runs the opposite way. Neurons can be special and features still fail to line up with them. Junze Zhou and David Klindt trained small ReLU encoders on data with five known latent variables ([2026](https://arxiv.org/abs/2610.20851)). Without weight decay, 3 of 10 runs ended with the neurons matching the variables. With enough of it, all 10 did. The same information was there in both cases. The recipe decided whether one could find it neuron by neuron.

## Three representations derived from their data

For a few tasks the whole path has been worked out, from the statistics of the data to the numbers in the network.

**Topics from company.** The word2vec algorithm of 2013 gives each word a vector, trained so that words that occur near one another have a large inner product. Dhruva Karkada, James Simon and Yasaman Bahri solved a close approximation of it ([2025](https://arxiv.org/abs/2502.09863)). The vectors are determined by one matrix, which compares how often each pair of words occurs together with how often it would by chance. Training finds the eigenvectors of this matrix one after another, the strongest first, until the dimensions run out. On Wikipedia the first three read as biography, government and geography. The solved model does nearly as well as the original on a test of analogies, 65 percent against 68. The solution is stated up to a rotation, as it has to be. During training each word in fact has two vectors, one for the word itself and one for its appearances as a neighbor of other words. The score of a pair is a query against a key, as in attention, with one fixed query and one fixed key for each word. The solution covers the simpler case in which the two are the same. One step of the argument is still a conjecture.

**Clocks.** Train a network to add two numbers and give the remainder after division by a prime. It learns to represent numbers as angles and to add them by turning, as one adds hours on a clock. Neel Nanda and colleagues found this by taking such a network apart. Depen Morwani and colleagues proved why it happens, for one hidden layer of squaring units and enough of them ([2023](https://arxiv.org/abs/2311.07568)). Of all the networks that solve the task with weights of a given total size, suitably measured, those that solve it by the widest margin are built of waves: "For every neuron, there exists a frequency such that the Fourier spectra of the input and output weight vectors are supported only on that frequency." Solutions of other kinds exist, but they "have lower margin and thus are not reached by training". Here a single neuron means something by theorem. These units also square their input, like those of the wide student. There the output was the plain sum of the squares. That is the squared length of a vector, and it stays the same when the axes are turned. Here every possible answer adds up the squares with weights of its own, and turning the axes would spoil those sums.

**Trees.** Darshil Doshi and colleagues generate sentences from a hierarchy of rules, in which a hidden symbol at the top produces symbols below it, down to the words ([2026](https://arxiv.org/abs/2610.07168)). For such a source the ideal observer's work can be arranged in steps. Beliefs about ever higher symbols are passed up the tree, and predictions are passed back down to the next word. The authors laid these steps out as the layers of an imaginary network and compared it with transformers trained on the same sentences. The two agree approximately. The trained networks hold the surface of the sentence in their early and late layers and the abstract symbols in the middle. [*A Parser Without a Grammar*](https://lukstafi.github.io/notes/a-parser-without-a-grammar.html) looked for a grammar in the architecture of the transformer, and found that no single formalism fits it. Here the grammar is in the source. A network trained only to predict comes to do part of a parser's work, because the next word depends on it, and what it holds is a belief about the tree and not one tree.

In each case the data contain a structure, and the representation is that structure in a form the training favors: eigenvectors in order of strength, waves of a single frequency, beliefs in the order in which they can be computed.

## Kept by mistake

A network learns from a sample, and it is meant to learn about the source of the sample. It has no way to tell the two apart.

The solved model at the end of *How Far the Data Reaches* shows both. A student network is trained on examples labeled by a hidden teacher. The spectrum of what it learns has a few large eigenvalues, each matching a direction of the teacher, and a bulk of small ones, which "captures spurious directions induced by noise". The student took both from its examples and it uses both. The large ones reflect what the sample has in common with every other sample from this teacher. The bulk reflects what is peculiar to this one.

The formula for what a layer reads cannot separate them, because the loss in it is the loss on the sample. In a model this simple one knows what the spectrum of pure noise looks like, and can see the large eigenvalues stand out from it. For most networks nobody knows that. What one can always do is train a second network on a fresh sample. In the solved model the large directions come back slightly tilted, and the bulk comes back different.

Training again is thus an experiment. Whatever stays the same when one ingredient is changed was not put there by that ingredient. The sample is one ingredient. The random start is another, and so is the order in which the examples come.

## Not enough room

A language model has more to keep than it has neurons, so neurons have to be shared. In [*Every Layer a Store*](https://lukstafi.github.io/notes/every-layer-a-store.html#the-outer-product-store) the price of sharing was interference: whatever else is stored under a similar key leaks into the answer.

Words have the same problem, and linguists sort the results into two kinds. The mouth of a river and the mouth of a face are different things under one word, and one can see how the word got from one to the other. That is *polysemy*. The bat that flies at night and the bat that hits a ball share a word by an accident of history. That is *homonymy*.

Chris Olah and colleagues, who brought the term "polysemantic neurons" into use, meant neurons "that respond to multiple unrelated inputs" ([2020](https://distill.pub/2020/circuits/zoom-in/)). Their example responded to cat faces, the fronts of cars, and cat legs. In a linguist's terms such a neuron is a homonym. In later usage the word has come to cover any neuron with more than one pattern, and the distinction has been lost along the way. Relatedness comes in degrees, for neurons as for words, but the two ends are far enough apart to ask about.

If two unrelated features share a neuron by accident, training the network again from another start should separate them. If the relation between them brought them together, they should meet again. The authors of *Toy Models of Superposition* proposed such a comparison across models ([2022](https://transformer-circuits.pub/2022/toy_model/index.html)): "If the groupings were random, you could use this to detect polysemantic neurons, by comparing across models!" They also gave a reason for doubt. In their toy models "correlational structure strongly influences which features are grouped together". Features might share a neuron because they seldom occur together and so seldom disturb one another, and then the same odd couples would form every time.

We found no report of the test on a real network, so we ran a small one. The Pythia family of language models includes copies trained from a different random start, and copies trained on the same data in a different order. We took the one size that has both, with 160 million parameters, and one layer in the middle of it. For each of its 3,072 neurons we collected the hundred contexts, out of two million, that excite it most, and grouped them by similarity into senses. Similarity was judged by a third network that took no other part. Of the neurons, 2,335 had at least two senses. One fires on "nice", "happy", "liked" and "loved", and also on numerals. For each of them we asked whether any neuron in the same layer of the retrained copy carries both of its senses.

| The two senses are | New start | New order of the data | By chance |
|---|---|---|---|
| unrelated | 0.4% | 0.5% | 0.1% |
| in between | 1.8% | 4.0% | 0.6% |
| related | 6.4% | 11.1% | 1.6–2.2% |

"By chance" is the rate for pairs that are just as related and were taken from two different neurons.

Unrelated senses almost never meet again. In this network their sharing a neuron is an accident of how it was trained. How often the words occur together made no measurable difference, so the forced couples of the toy models did not show up.

Related senses meet again four to five times as often as chance would have it, and most of them do not meet again either. (With the roles of the two networks exchanged, the rate is about twice chance.) Relatedness raises the odds. It does not compel. The neat rule that polysemy returns and homonymy scatters is right about homonymy.

This is a pilot, with one layer, one small model and one retrained copy of each kind. About 38 percent of the senses were not found at all in the same layer of the copy with a new start. They may have moved to another layer, in which case the rates are too low. Some of the related pairs may be one sense that our grouping cut in two, in which case the last row is too high. The first row is exposed to the first of these doubts and not to the second.

**Facts with no relations.** A person's name, nationality and trade may hint at the decade of their birth. They say nothing about the last digit of the year. Adam Pearce and Joshua Batson traced that digit through a language model of 550 billion parameters ([2026](https://transformer-circuits.pub/2026/birthyears/index.html)). For about half of very famous people a single neuron is enough to produce the year, and one can read off what the neuron is about. Most people "require dozens or hundreds". The authors think it possible that the model uses surface properties, such as the spelling of a name, "to essentially hash each person many different ways over many different neurons". Topics, clocks and trees had a structure for training to find. The last digit of an obscure person's birth year has next to none, and it ends up wherever there is room.

## The same shape in other coordinates

Two networks can agree on which inputs are close to which and have no direction in common. The table of pasts and futures leads one to expect as much. It fixes the space of the state up to a linear map, and each network is free to choose its own.

Doshi and colleagues can watch this happen. They give two artificial languages the same upper rules and different lower ones, so that sentences can be translated from one into the other. In the middle layers a sentence and its translation have similar neighbors, even when the two languages were learned by two separate networks. That much follows from the shared upper rules alone. Shared directions are another matter. A probe trained on one language works on the other only if the training data included sentences that mix the two.

This gives a mechanism, in one solvable case, for a claim that has drawn much attention. Minyoung Huh and colleagues argued in [2024](https://arxiv.org/abs/2405.07987) that networks trained on different data, and even networks for images and networks for text, are converging on "a shared statistical model of reality". They called it the Platonic representation hypothesis. How much real networks converge is disputed. By the authors' own measure the agreement between vision and language models reached 0.16 on a scale that goes to 1. Fabian Gröger and colleagues found that after a correction for the size of the networks only agreement about close neighbors remains ([2026](https://arxiv.org/abs/2602.14486)). Sophia Koepke and colleagues found that images and texts share "coarse semantic structure" and little that is finer ([2026](https://arxiv.org/abs/2604.18572)).

"Reality" may also be too quick a name for what they converge on. David Litman and Terrence Sejnowski compared networks that play chess ([2026](https://arxiv.org/abs/2612.09309)). Two of them, built differently and trained on different games between machines, grew more alike as training went on, from 0.42 to 0.53 on a similar scale. Meanwhile one of the two grew less like a network trained to imitate human players, from 0.64 to 0.48. The authors read the hypothesis accordingly: capable networks "converge on a model of the process that generated their data". For the first two that process is the game. For the third it is people playing the game. (The snapshots all come from one family of chess programs, and the authors allow for other explanations.) That many networks arrive at one shape shows that something selects it. The chess networks suggest that it is what their sources have in common. (Whether an engine that plays this well has a mind is [another question](https://lukstafi.github.io/notes/is-the-chess-engine-minded.html).)

## What would change my mind

**The seating is forced.** Picture a dinner series with more guests than chairs. Guests who never come on the same evening can share a chair. Who can share with whom then follows from the guest lists, and every host who works it out arrives at the same plan. If features are packed into neurons in this way, unrelated senses share a neuron for a reason, and the same odd couples return with every retraining. The toy models show that the mechanism exists. Our pilot saw no sign of it, in one layer of one small network. A run over all layers, or a network pressed harder for room, still could. I would then have been wrong to call these couples accidents, and one could draw up a catalogue of them.

**The network looks things up.** Picture a reader who keeps the book open and remembers nothing, and who turns back a page whenever a question comes. A transformer can do the same, because attention reaches every earlier token. Reading the output of the three-bit machine, it could let the first bit go by without a trace and fetch it at the moment the third is due. It would guess as well as a network that carries the belief along. A probe between the two moments would find nothing, and blocking attention to the first bit at the last moment would ruin the guess. We may be partway there: for this very machine, no single layer held the belief. If networks treat rich sources like that, then what the past says about the future is kept by the network together with its text, and by no vector inside it.

**The weights are sediment.** Picture a path worn by people who have since moved away. A layer may read a direction strongly because it once mattered, or because the optimizer pushed it there, with nothing depending on it now. The formula excludes this for its own recipe. Under AdamW our small networks already broke the match between neighbors. If large networks are like that, the strength of a weight records history and not use. One could look, by comparing how strongly the layers of a public model read each direction with how much its loss responds there, from one snapshot of its training to the next.

## Where the solved cases end

In the solved cases one knows the source, and so one knows what a good state would be before looking for it. Someone who opens up a language model does not have that. No one can write down the table of pasts and futures for English. What the model keeps has to be found by looking, with instruments that have their own ways of going wrong, and what is found has to be told apart from what the instrument put there. That is the work of interpretability, and it needs an essay of its own.

*Sources.* Beliefs and predictive states: Smallwood and Sondik, "The optimal control of partially observable Markov processes over a finite horizon", Oper. Res. 21 (1973), cited here through Kaelbling, Littman and Cassandra, Artif. Intell. 101 (1998); Littman, Sutton and Singh, NIPS 2001; Singh, James and Rudary, UAI 2004, arXiv 1207.4167. Beliefs in networks: Shai et al., arXiv 2405.15943; Riechers, Elliott and Shai, arXiv 2507.07432; Balcells et al., arXiv 2609.17376; Li, Zheng, Wu and Chen, arXiv 2610.05292. What layers read: Boix-Adserà et al., arXiv 2507.05644; Du, Hu and Lee, arXiv 1806.00900. The two-neuron example is used by Tansley, Massart and Cartis, arXiv 2510.15563, against an earlier conjecture, the neural feature ansatz of Radhakrishnan et al., arXiv 2212.13881. Axes: Elhage, Lasenby and Olah (2023); Zhou and Klindt, arXiv 2610.20851; Cammarata et al., Goodfire (2026). Derived representations: Karkada, Simon and Bahri, arXiv 2502.09863; Nanda et al., arXiv 2301.05217; Morwani et al., arXiv 2311.07568; Doshi et al., arXiv 2610.07168. Sharing: Olah et al., Distill (2020); Elhage et al., *Toy Models of Superposition* (2022); van der Wal et al., arXiv 2503.09543, for the retrained Pythia models; Pearce and Batson (2026). Convergence: Huh et al., arXiv 2405.07987; Gröger et al., arXiv 2602.14486; Koepke et al., arXiv 2604.18572; Litman and Sejnowski, arXiv 2612.09309. Our numerical checks, the pilot with its scripts and output, and the record of what was read in each source and what was not, are in the repository under `notes/research/`.
