---
title: "Study notes: What a Representation Keeps"
essay: what-a-representation-keeps
track: learners-and-uncertainty
reviewed-against: "963322e"
requires:
  - {at: how-far-the-data-reaches#a-spectrum-that-is-learned, for: "the wide student of squaring units, and the outliers and bulk of its learned spectrum"}
  - {at: every-layer-a-store#the-outer-product-store, for: "interference between stored keys", strength: helpful}
  - {at: what-a-description-answers-to#whose-interventions, for: "axes that are real for one process and idle in another", strength: helpful}
  - {at: which-world-model, for: "belief states in a model that plans", strength: helpful}
introduces:
  - {term: predictive state, at: whose-hidden-states, gloss: "a state made of the odds that the past gives to a few well-chosen futures, from which the odds of every other future follow linearly", related: ["belief state", "table of pasts and futures"]}
  - {term: table of pasts and futures, at: whose-hidden-states, gloss: "a row for every past, a column for every future, and in each cell the chance of that future after that past; its rank is the size of the smallest linear state", related: ["predictive state"]}
  - {term: "reading and writing strength (of a layer)", at: what-a-layer-reads, gloss: "for a layer z = Wh, the matrix WᵀW says how strongly each input direction is read and WWᵀ how strongly each output direction is written", related: ["probe"]}
  - {term: Features at Convergence Theorem, at: what-a-layer-reads, gloss: "at the end of training with weight decay, a layer reads a direction exactly as strongly as the loss responds to the activations along it", related: ["reading and writing strength (of a layer)", "weight decay as a nuclear-norm penalty"]}
  - {term: balance between neighboring layers, at: what-a-layer-reads, gloss: "what one layer writes equals what the next reads, as whole matrices between linear layers and one neuron at a time across a ReLU", related: ["Features at Convergence Theorem"]}
  - {term: special axes, at: one-neuron-or-many, gloss: "coordinates that cannot be turned into others without changing the function, or that the optimizer favors although they could", related: ["balance between neighboring layers", "AdamW"]}
  - {term: sample and source, at: kept-by-mistake, gloss: "the examples a network was trained on, and what produced them; the network cannot tell what is peculiar to the first from what belongs to the second", related: ["spectral outliers and bulk", "teacher and student"]}
  - {term: polysemy and homonymy of neurons, at: not-enough-room, gloss: "a neuron whose several senses are related, as the mouth of a river and of a face, or unrelated, as the two bats", related: ["superposition", "interference between stored keys", "seed test"]}
  - {term: seed test, at: not-enough-room, gloss: "retrain from another start and ask whether the senses that shared a neuron share one again", related: ["sample and source"]}
  - {term: Platonic representation hypothesis, at: the-same-shape-in-other-coordinates, gloss: "Huh and colleagues' claim that networks trained on different data are converging on a shared statistical model of reality", related: ["shared shape and shared directions"]}
  - {term: shared shape and shared directions, at: the-same-shape-in-other-coordinates, gloss: "two networks can agree on which inputs are close to which and still represent them along different directions", related: ["table of pasts and futures", "special axes"]}
uses:
  - {term: belief state, from: which-world-model}
  - {term: interference between stored keys, from: every-layer-a-store}
  - {term: teacher and student, from: how-far-the-data-reaches}
  - {term: spectral outliers and bulk, from: how-far-the-data-reaches}
---

The answers keep the essay's marks of what is proved, what was measured on small networks, and what is its authors' own reading. The numerical checks and the pilot are in the repository under `notes/research/`.

### A difference worth keeping {kind=explain}

A machine prints a coin toss, a second coin toss, then 1 if they differed and 0 if not, and starts over. After the first bit, why may someone who guesses only the next bit forget it? Why does a good guesser keep it?

::: answer
The second bit is a coin toss whatever the first was, so for the next guess a 0 and a 1 are the same. The third bit is certain to anyone who remembers both tosses, and a coin toss to anyone who has lost either.

What has to be kept is settled by the future, and by more of it than the next step.
:::

### Revising a belief {kind=compute at=beliefs}

A source has three hidden states. At each step it stays where it is with chance 0.9 and moves to either other state with chance 0.05 each. It then prints the name of its new state with chance 0.85, and either other name with chance 0.075. You start with equal probabilities and see a 1. What is your belief? What is the chance that the next token is also a 1?

::: answer
From equal probabilities the move leaves equal probabilities, so the belief is proportional to the chance of printing 1 from each state: $(0.85,\ 0.075,\ 0.075)$, which already adds up to 1.

After the next move the chance of state 1 is $0.85\times0.9+0.15\times0.05=0.7725$, and the other two share $0.2275$. The chance of a 1 is
$$0.7725\times0.85+0.2275\times0.075\approx0.674 .$$
:::

### Why the belief is enough {kind=state at=beliefs}

In what sense is a belief "a sufficient statistic for the past history"? When may two pasts be treated as one, and what does it cost a predictor to merge two that lead to different beliefs?

::: answer
Once you have the belief, going back over everything you saw tells you nothing more about the present state, and so nothing more about what comes next.

Two pasts that lead to the same belief can be treated as one. Two that lead to different beliefs give different odds to some future, unless the hidden states themselves are redundant. A predictor that merged them would sooner or later pay for it.
:::

### Every future at once {kind=derive at=why-a-linear-form-is-natural}

Let $b$ be the belief as a row vector and let $(T_x)_{ij}$ be the chance of moving from state $i$ to state $j$ while printing $x$. Derive the chance that the string $xy$ comes next, and generalize. What does the result say about a network that contains the belief up to a linear map? What does it not say?

::: answer
The chance of printing $x$ and landing in $j$ is $(bT_x)_j$. Printing $y$ from there and landing anywhere gives $P(xy\mid b)=b\,T_xT_y\mathbf 1$. For any string $w$, with $T_w$ the product of its matrices, $P(w\mid b)=b\,T_w\mathbf 1$, which is linear in $b$.

Such a network holds the odds of every future one matrix multiplication away. This makes the linear form convenient. It does not show that training will find it, and the end of the network is an exception, since it has to produce logarithms of probabilities.
:::

### Dropping the hidden states {kind=explain at=whose-hidden-states}

Why does "the belief a network ought to hold" not yet name one thing? What do Littman, Sutton and Singh put in its place, and what do they prove about its size?

::: answer
A belief is a probability for each hidden state, and different mechanisms can print the same tokens with the same frequencies. An observer who knows only what is printed has no reason to prefer the hidden states of one of them.

They let the state be a list of predictions: the odds, given the past, of a few well-chosen futures, from which the odds of every other future follow by a linear formula. The list never needs to be longer than the number of states in the smallest hidden mechanism.
:::

### Fixed up to a linear map {kind=derive at=whose-hidden-states}

Let the table of pasts and futures have rank $r$, and suppose $D=PU=P'U'$, where $P$ and $P'$ assign each past $r$ numbers and $U$ and $U'$ turn them into odds. Show that $P'=PA$ for an invertible $A$. What does the source fix about the state, and what does it leave open?

::: answer
Since $D$ has rank $r$, the matrix $P$ has independent columns and so a left inverse $L$, with $LP=I$. Then $U=LP'U'=AU'$ with $A=LP'$. Substituting, $PAU'=P'U'$. The rows of $U'$ are independent, so $PA=P'$. Both $P$ and $P'$ have rank $r$, so $A$ is invertible.

The source fixes the space in which the state lives, and which pasts lie where relative to one another, up to a linear map. It does not fix the axes, so no coordinate has a meaning of its own that the source could vouch for.
:::

### The sharper test {kind=argue at=what-networks-hold}

Shai and colleagues tested a source with a fractal of beliefs and the three-bit machine. Why is the second the sharper test of whether a network keeps more than its next guess needs? What did they find there, and what did no single layer show?

::: answer
For the three-bit machine many different beliefs give the same odds for the next bit. If the network kept only what its next guess needs, pasts with equal next-bit odds would lie close together. They do not: distances between the network's states follow distances between beliefs much more closely than distances between next-token predictions.

No single layer held the belief. It appeared when the activations of all layers were read together, and by the last layer it was gone, since the last layer needs only the next token.
:::

### From toy sources to language models {kind=limits at=what-networks-hold}

What did Balcells and colleagues add to the finding, and how do we know the models were using what the probe found? Name two reasons for caution.

::: answer
They prompted six open language models with outputs of forty small sources the models had not been trained on. The models learned to predict them within the prompt, and the beliefs could be read off by a linear map. Overwriting the state with an unrelated belief spoiled the predictions, so the models were using it.

The sources were chosen to be easy to predict and to have beliefs of a distinctive shape. And a linear fit can find structure where there is none, as the authors say.
:::

### Paid for two bits {kind=distinguish at=when-the-task-is-to-act}

How do the differences an agent needs compare with those a predictor needs? Use the three-bit machine. Then name the three things that can happen to a difference the reward ignores, and say which is rare.

::: answer
A predictor needs every difference that bears on any future. An agent needs those that bear on its reward, and those it needs to keep its own state up to date. If only the guesses of the two coin tosses are paid, remembering the first bit is a waste.

The difference can be erased. It can stay in the representation while decisions stop depending on it. Or it can stay and be used at a smaller amplitude. Li and colleagues found erasure to be the rare case. It took strong weight decay over ten times the usual number of steps.
:::

### Found and used {kind=distinguish at=when-the-task-is-to-act}

After long training with weight decay, a probe still recovered the differences that show in the next token's odds. What else was measured about the ignored differences, and what distinction does the essay draw from the two together?

::: answer
The network's decisions hardly depended on them, and together they took up about a five-hundredth of their former share of the variance.

A probe that finds something shows that it is there to be found. It does not show that the network still has a use for it. For that one has to ask how strongly the network itself reads it.
:::

### Two sides of one matrix {kind=compute at=what-a-layer-reads}

A layer has $W=\begin{pmatrix}3&0\\0&0\end{pmatrix}$ and computes $z=Wh$. Compute $W^\top W$ and $WW^\top$. Which input direction is ignored, and which output direction is never written? In general, what is the farthest an input of length one can push the output along a unit direction $u$?

::: answer
Both products are $\begin{pmatrix}9&0\\0&0\end{pmatrix}$. The second input coordinate is ignored, and the second output coordinate is never written.

In general $u\cdot Wh=(W^\top u)\cdot h$. Over inputs of length one this is largest when $h$ points along $W^\top u$, and the largest value is $\lVert W^\top u\rVert$, whose square is $u^\top WW^\top u$. Here it is 3 along the first output coordinate.
:::

### What is read at the end of training {kind=derive at=what-a-layer-reads}

The loss is $\frac1n\sum_i\ell_i+\frac\lambda2\lVert W\rVert^2$, the layer computes $z_i=Wh_i$, and the gradient with respect to $W$ vanishes. Derive the formula for $\lambda W^\top W$, and say in words what it means.

::: answer
The gradient of $\ell_i$ with respect to $W$ is $\frac{\partial\ell_i}{\partial z_i}h_i^\top$, so the balance is $\lambda W=-\frac1n\sum_i\frac{\partial\ell_i}{\partial z_i}h_i^\top$. Multiply by $W^\top$ on the left and use the chain rule, $W^\top\frac{\partial\ell_i}{\partial z_i}=\frac{\partial\ell_i}{\partial h_i}$:
$$\lambda W^\top W=-\frac1n\sum_i\frac{\partial\ell_i}{\partial h_i}h_i^\top .$$

A layer reads a direction exactly as strongly as the loss responds to the activations along it. Decay wears every connection down, and a connection survives when something further on keeps renewing it.
:::

### Neighbors agree {kind=derive at=what-a-layer-reads}

Show that between two linear layers $W_{l+1}^\top W_{l+1}=W_lW_l^\top$ at the end of training. Then put a ReLU between them, and show that only the diagonals have to agree.

::: answer
Multiply the balance of layer $l$ by $W_l^\top$ on the right: $\lambda W_lW_l^\top=-\frac1n\sum_i\frac{\partial\ell_i}{\partial z_i}z_i^\top$. Layer $l+1$ has $\lambda W_{l+1}^\top W_{l+1}=-\frac1n\sum_i\frac{\partial\ell_i}{\partial h_i}h_i^\top$ with $h_i$ its own input. Between linear layers that input is $z_i$, so the two sums are the same.

With a ReLU the input is $a=\phi(z)$. For neuron $k$, $\frac{\partial\ell}{\partial z_k}z_k=\frac{\partial\ell}{\partial a_k}\phi'(z_k)z_k=\frac{\partial\ell}{\partial a_k}a_k$, because $\phi'(z)z=\phi(z)$. So the diagonal entries agree. For a pair $j\neq k$ the entries are $\frac{\partial\ell}{\partial a_j}\phi'(z_j)z_k$ and $\frac{\partial\ell}{\partial a_j}\phi(z_k)$, which differ in general.
:::

### Two neurons {kind=compute at=what-a-layer-reads}

A network computes $[x_1]_++[x_2]_+$ with one ReLU neuron per input and output weights of 1. Compute what the first layer writes and what the second reads. Where do they agree?

::: answer
The first layer is the identity, so it writes $\begin{pmatrix}1&0\\0&1\end{pmatrix}$: two neurons with nothing in common. The second layer is $(1\ \ 1)$, so it reads $\begin{pmatrix}1&1\\1&1\end{pmatrix}$: it adds the neurons and cares only about their sum.

The diagonals agree. Off the diagonal the layers have different views of the same pair.
:::

### One recipe {kind=limits at=what-a-layer-reads}

What does the formula assume about training that is false of language models? What happened to the match between neighbors when the essay's authors trained small networks with AdamW, and what survived?

::: answer
It assumes weight decay as a penalty in the loss, and training until the gradient vanishes. AdamW rescales the step for every weight separately and applies its decay outside the loss, and language models are not trained until the gradient vanishes.

With plain gradient descent the match held to within 2 percent. With AdamW it failed, even one neuron at a time. What mostly survived is the weaker statement that layers stop reading directions of the input that carry nothing.
:::

### Could the axes be turned? {kind=distinguish at=one-neuron-or-many}

For each, say whether the axes can be turned without changing the function, and why: queries and keys, a layer of ReLU neurons, squaring units whose squares are simply added up, squaring units whose squares are added with separate weights for each of many answers.

::: answer
- *Queries and keys:* yes. They meet only through their inner product, which a common rotation preserves. Rotary position codes take away part of the freedom.
- *ReLU neurons:* no. Each decides for itself whether to pass its value on. Only reordering and rescaling leave the function alone.
- *Squares added up:* yes. The sum is $\lVert Wx\rVert^2$, a squared length, and $\lVert QWx\rVert=\lVert Wx\rVert$ for a rotation $Q$.
- *Squares with weights for each answer:* in general no. Turning the axes would spoil the weighted sums.
:::

### Two qualifications {kind=limits at=one-neuron-or-many}

Give one case in which axes are special although the function would let them be turned, and one in which neurons are special and features still fail to line up with them.

::: answer
- Certain coordinates stand out in a part of the transformer that could be turned freely. Elhage and colleagues provisionally blame Adam, which rescales each coordinate separately. Such axes are real for the training and idle in the computation.
- Zhou and Klindt trained small ReLU encoders on data with five known latent variables. Without weight decay 3 of 10 runs ended with neurons matching the variables, and with enough of it all 10 did. The information was the same. The recipe decided whether it could be found neuron by neuron.
:::

### Three solved cases {kind=recall at=three-representations-derived-from-their-data}

For topics, clocks and trees, name the structure in the data and the form the representation takes. What does each case leave unproved or simplified?

::: answer
- *Topics.* A matrix of how often words occur together, compared with chance. Training finds its eigenvectors one after another, the strongest first. The solution takes a word's two vectors to be the same, and one step is a conjecture.
- *Clocks.* Addition with a remainder. Numbers become angles, and each neuron carries a single frequency. The proof is for one hidden layer of enough squaring units and for the widest margin.
- *Trees.* A hierarchy of rules. Beliefs are passed up and predictions down, one step per layer. Trained transformers agree with this approximately.
:::

### Why train again {kind=argue at=kept-by-mistake}

Why can the formula for what a layer reads not separate what a network learned about its source from what it picked up from its sample? What does training again show, and by what rule?

::: answer
The loss in the formula is the loss on the sample, and the network uses both kinds. In the solved model one knows what the spectrum of pure noise looks like and can see the large eigenvalues stand out. For most networks nobody knows that.

Whatever stays the same when one ingredient is changed was not put there by that ingredient. Under a fresh sample the directions of the teacher come back slightly tilted, and the bulk comes back different.
:::

### Mouths and bats {kind=distinguish at=not-enough-room}

Tell polysemy from homonymy with a word for each. Which of the two did the founding definition of a "polysemantic neuron" describe? How could retraining tell them apart, and what reason did the toy models give for doubt?

::: answer
The mouth of a river and of a face are related senses: polysemy. The bat that flies and the bat that hits a ball share a word by accident: homonymy. Olah and colleagues meant neurons that respond to "multiple unrelated inputs", which is homonymy.

Unrelated features that share a neuron by accident should be separated by another start, and related ones should meet again. But features might share a neuron because they seldom occur together and so seldom disturb one another. Then the same odd couples would form every time.
:::

### What the pilot showed {kind=limits at=not-enough-room}

State what the pilot found for unrelated and for related senses. Which part of the rule "polysemy returns and homonymy scatters" does it support? For each of the two main doubts, say which row of the table it touches and in which direction.

::: answer
Unrelated senses almost never shared a neuron again. Related senses did so more often than equally related pairs taken from different neurons, and most of them did not either. The rule is right about homonymy. Relatedness raises the odds and does not compel.

- Many senses were not found in the same layer of the copy and may have moved to another. That makes all the rates too low.
- Some related pairs may be one sense that the grouping cut in two. That makes the row of related pairs too high, and leaves the first row alone.
:::

### Shape without directions {kind=connect at=the-same-shape-in-other-coordinates}

Why does the table of pasts and futures lead one to expect that two networks can agree in shape and share no directions? What produced each kind of agreement in Doshi and colleagues' languages? What do the chess networks suggest about the word "reality"?

::: answer
The table fixes the space of the state up to a linear map, and each network is free to choose its own.

Shared upper rules were enough for sentences and their translations to have similar neighbors, even in networks trained apart. Shared directions needed training data that mix the two languages.

Two networks trained on games between machines grew more alike, while one of them grew less like a network trained to imitate people. The first two model the game, and the third models people playing it. What networks converge on seems to be what their sources have in common.
:::

### Book open or book closed {kind=object at=what-would-change-my-mind}

How could a transformer guess the three-bit machine perfectly and hold no belief in any vector? What two observations would reveal it? Which result reported in the essay already leans this way?

::: answer
Attention reaches every earlier token, so the network could let the first bit go by without a trace and fetch it at the moment the third is due.

A probe between the two moments would find nothing, and blocking attention to the first bit at the last moment would ruin the guess.

For this very machine no single layer held the belief. If networks treat rich sources so, what the past says about the future is kept by the network together with its text, and by no vector inside it.
:::
