---
title: "Across the track: Learners, bets and heat"
track: learners-and-uncertainty
---

Questions whose answers draw on more than one essay. Attempt each group after the last essay of its stage.

## Bets and defaults

Questions whose answers draw on more than one of the first three essays of the track. Attempt them after *An Ontology That Pays for Itself*.

### Finding one and counting all {kind=connect}

*The Bookmaker Is a Learner* and *Presumed Normal* each meet a gap between finding one extreme object and summing over all of them, and each cites the other there. State the two instances. Which parameter connects the two sides of the gap in each?

::: answer
- On a race, matching asks for the finishing order that would cost the house most, which a maximum-weight matching finds in polynomial time. LMSR pricing asks for a sum over all finishing orders, which is #P-hard. As the liquidity $b$ shrinks toward zero the cost function tends to the maximum, so matching is pricing at zero temperature ([the combinatorial wall](/notes/the-bookmaker-is-a-learner.html#the-combinatorial-wall)).
- With a price $w$ on each abnormality, the limit $w\to\infty$ needs only the models of least total price, which an optimization statement finds. Any finite $w$ needs every model, weighted, which takes a count, and counting answer sets is harder than finding one ([the solver keeps no proof](/notes/presumed-normal.html#the-solver-keeps-no-proof)).

In the market $b$ is the temperature. In the logic $w$ is an inverse temperature.
:::

### A proposer with a prior {kind=connect}

*An Ontology That Pays for Itself* states the risk of a language-model proposer in the terms of *The Bookmaker Is a Learner*: it is a bandit problem. Spell out the correspondence. Which remedies does the ontology essay give, and what are their counterparts in the bookmaker essay?

::: answer
A bandit sees only the gain of the arm it pulls. The code length scores only what it is shown. A structure that the proposer's prior makes improbable is rarely shown, so it never collects the evidence that would make it probable. That is the cold learner of the bandit box, which pulls its disfavored arms so rarely that its estimates of them turn into noise ([the bookmaker is a learner](/notes/the-bookmaker-is-a-learner.html#the-bookmaker-is-a-learner)).

The ontology essay calls its remedies those of bandits and markets ([what the language model is for](/notes/an-ontology-that-pays-for-itself.html#what-the-language-model-is-for)).

- Mix into the search some proposals drawn without the prior. Exp3 mixes a little uniform probability into its weights for the same reason.
- Take proposals from sources whose priors differ, and let each source's share of the proposals grow with the bits its accepted proposals save. A market escapes the cold learner's problem because a trader who believes in a cheap outcome profits most by buying it, and over many questions it reweights its traders through their accumulated money.
:::

### Voices that are not independent {kind=connect}

Why does the ontology essay refuse to count several prompts to one language model as several sources? Which result from the bookmaker essay does it cite? What does each essay say that consensus, or a market, needs?

::: answer
Several prompts to one model, or to models trained on the same text, share errors the way copied sources do. Counted separately they would manufacture consensus. In the ontology's code a claim becomes a fact once enough independent sources state it, and detecting copies is a prerequisite for counting sources as independent ([who says so](/notes/an-ontology-that-pays-for-itself.html#who-says-so)). The essay cites the bookmaker essay's report of a simulated market of ten preference-tuned language-model traders whose errors were correlated. The market was right less often than a single one of them. The bookmaker essay draws the matching conclusion for markets: a market aggregates diversity of information, and AI forecasting has yet to supply the diversity the relay needs ([what a market adds to a scoring rule](/notes/the-bookmaker-is-a-learner.html#what-a-market-adds-to-a-scoring-rule)).
:::

### Where a default lives {kind=connect}

The ontology essay divides defaults and contradictions between its code and the logics of *Presumed Normal*. What does the code decide, and what is left to inference? Where can a contradiction still arise in the ontology, and what does an adaptive logic do with it?

::: answer
The code decides whether a default exists: it survives while the rule plus its list of exceptions is cheaper than listing every case or splitting the class ([text is not the world](/notes/an-ontology-that-pays-for-itself.html#text-is-not-the-world)). Whether the default applies to a given dog is a question for inference. *Presumed Normal* describes logics that presume normality case by case unless the premises rule it out, as the rule `flies(X) :- bird(X), not ab(X).` lets a bird fly unless it is shown to be abnormal ([answer sets](/notes/presumed-normal.html#answer-sets)). One three-legged dog breaks a strict "every", so a class-level tuple can carry a typicality strength and leave the rest to default inference.

Two sources that disagree do not make the knowledge base inconsistent: they are two records. Contradictions can still arise inside *Self* ([one judgment](/notes/an-ontology-that-pays-for-itself.html#one-judgment)). There an adaptive logic keeps them from spreading. It falls back to its lower limit logic only where it has to, as the opening proof of *Presumed Normal* lost disjunctive syllogism for $p$ and kept it for $q$ ([a logic in three parts](/notes/presumed-normal.html#a-logic-in-three-parts)).
:::

## Heat and search

Questions whose answers draw on more than one essay of the stage. The first four draw on *The Demon Is a Learner*, its mathematics page and *Before the Search Settles*. Attempt them after the last of the three. The five that follow also draw on *How Far the Data Reaches* and its mathematics page.

### One presumption, four places {kind=connect}

Boltzmann assumed that two balls about to collide are independent. Find the same presumption in a heat bath, in belief propagation and in Cramér's model of the primes. What spoils it in each of the last two?

::: answer
- *The gas.* Mechanics does not supply the number of pairs about to meet, and the assumption is where the arrow of time enters ([the essay](/notes/the-demon-is-a-learner.html#a-gas-of-balls)).
- *The bath.* A kernel chosen without reference to the distribution it acts on is "the Stosszahlansatz for a bath": the molecule arriving at the system has not met it before ([§9.7](/notes/the-demon-is-a-learner-mathematics.html#an-h-theorem-for-any-markov-chain)).
- *Belief propagation.* Messages entering a node are taken to be independent, which is Boltzmann's assumption "moved from time to a graph." What spoils it is correlation coming back around a short loop, a recollision ([§12.9](/notes/the-demon-is-a-learner-mathematics.html#mean-field-and-the-cavity)).
- *The primes.* Cramér treats $n$ and $n+2$ as independent. Divisibility by small primes spoils it, and Hardy and Littlewood's constant is the defeater, as the reversed gas is "a defeater on a grand scale" ([*Before the Search Settles*](/notes/before-the-search-settles.html#presumed-independent)).

In each place the presumption holds until structure is found, and the structure was there all along.
:::

### A reason is a macrostate {kind=connect}

*Before the Search Settles* calls a reason a macrostate. What is a macrostate in *The Demon Is a Learner*? How does the comparison run for a logical inductor, and where does it break?

::: answer
In Shalizi and Moore's construction the observer supplies the observables, and the dynamics decides which refinement of them makes states that predict their own future. A macrostate is what a predictor needs to keep ([the essay](/notes/the-demon-is-a-learner.html#what-a-bounded-observer-can-compress)). A reason is a latent structure with independence presumed beyond it: what a predictor needs to keep, so that the rest can be presumed independent ([*Before the Search Settles*](/notes/before-the-search-settles.html#three-answers)). A logical inductor keeps its structure inside its traders and retains only the prices. It stands to its reasons as Boltzmann's one-ball distribution stands to a gas, which records each ball's statistics and none of the correlations among balls. The comparison breaks because traders act on what they hold. A correlation left out of a gas's description stays out. One left out of the prices is a profit for any efficient trader that finds it, so the market corrects it.
:::

### The same weights, spent three ways {kind=connect}

Chaitin's $\Omega$, Solomonoff's prior and Levin's search each weight a program of length $\ell$ by $2^{-\ell}$. What does each do with the weights, and which of the three is computable? How does a logical inductor's trading firm weight its traders?

::: answer
$\Omega = \sum 2^{-\ell(x)}$ over the halting programs is the chance that a universal computer halts on fair coin flips. It has the shape of a partition function, and it is not computable ([the essay](/notes/the-demon-is-a-learner.html#the-entropy-of-one-state)). Solomonoff's prior spends the weights as probabilities: $M(x)$ is the chance that a monotone machine fed coin flips prints an output beginning with $x$. It must run every program to the end, which no computer can do, and it is logically omniscient about its programs ([the box](/notes/before-the-search-settles.html#a-prior-over-theories)). Levin spends the weights as time. Each program gets the share $2^{-\ell(p)}$ of every phase, the search ends within $4\cdot2^{\ell(p)}\,t(p)$ steps, and it is computable ([the box](/notes/the-demon-is-a-learner.html#what-a-bounded-observer-can-compress)). The trading firm gives trader $k$ with budget $b$ the fixed weight $2^{-k-b}$. The weights halve along the enumeration, not with each bit of a trader's description, and every trader runs in polynomial time, so the inductor is computable ([the construction](/notes/before-the-search-settles.html#a-bookmaker-over-sentences)).
:::

### One theorem, three clocks {kind=connect}

The mathematics page proves $D(\mu P\,\|\,\pi P)\le D(\mu\,\|\,\pi)$ for any Markov kernel. Name three places where the two Demon pages apply it. What do the three kernels have in common? Which process escapes the theorem, and what must it know?

::: answer
- *Depth.* Stochastic layers connected only in sequence form a Markov chain in depth. Two distributions of inputs can only grow harder to tell apart as they pass up the stack, so each layer is a coarse graining ([the essay](/notes/the-demon-is-a-learner.html#what-forgetting-costs)).
- *A bath.* Noise set before the system arrives drives any process, with its law held fixed, toward the stationary distribution of that law ([the essay](/notes/the-demon-is-a-learner.html#the-demon-is-a-learner)).
- *Training.* For stochastic gradient descent the assumption is that each minibatch is drawn fresh, whatever the current weights. Sweeping through a shuffled dataset breaks it a little ([§9.7](/notes/the-demon-is-a-learner-mathematics.html#an-h-theorem-for-any-markov-chain)).

In each the kernel is chosen without reference to the distribution it acts on. The time reversal of a diffusion escapes. Its drift carries the correction $2T\,\nabla\ln(\rho_t/\pi)$, which depends on $\rho_t$, and a diffusion model learns that dependence from data as the score ([§12.10](/notes/the-demon-is-a-learner-mathematics.html#reversing-a-diffusion)).
:::

### Program length, for a sequence and for a sample {kind=connect}

*Before the Search Settles* gives Solomonoff's prior a guarantee of dominance. *How Far the Data Reaches* gives the description-length bound, which Wilson uses with a Solomonoff prior. In what sense are the two one weighting read two ways? Evaluate each for a hypothesis with a program of 1,000 bits: the extra log loss over a whole sequence, and the capacity term for a sample of 50,000 examples at $\delta=0.05$. What does neither say?

::: answer
Both weight a hypothesis by $2^{-\ell}$, with $\ell$ the length of a program for it. Dominance charges the length against a sequence: the total log loss of $M$ exceeds that of any computable $\mu$ by at most $K(\mu)$ bits, plus a constant ([the box](/notes/before-the-search-settles.html#a-prior-over-theories)). The bound charges it against a sample: with probability more than $1-\delta$, every hypothesis has true error at most its training error plus $\sqrt{(|h|+\ln(2/\delta))/(2n)}$ ([the order that survived](/notes/how-far-the-data-reaches.html#the-order-that-survived-and-the-spectrum-beside-it)). In the later essay's words the bound "is the same weighting by program length, read for a sample where dominance reads it for a sequence."

For 1,000 bits the extra loss is at most 1,000 bits in total, however long the sequence. The capacity term is $\sqrt{(1{,}000+3.7)/100{,}000}=0.10$.

Neither says which hypothesis will be found. Solomonoff's prior must run every program to the end, which no computer can do. And a bound "certifies a short hypothesis once training has found one. It does not say why training finds one."
:::

### The constant behind the convergence {kind=connect}

*The Demon Is a Learner* states the Polyak–Łojasiewicz condition, under which the excess loss shrinks at least as fast as $e^{-2\mu t}$. What is the constant $\mu$ in the lazy regime of *How Far the Data Reaches*? Derive it. Then check the two essays' rates against each other on the slowest mode.

::: answer
In the lazy regime, where the tangent kernel stays constant, the constant is $\mu_n/n$: the smallest eigenvalue of the kernel's Gram matrix on the sample, over the number of samples. No larger constant works ([the solved case](/notes/how-far-the-data-reaches.html#the-solved-case-a-network-that-is-a-kernel)).

The condition is $\tfrac12|\nabla L|^2\ge\mu\,(L-L^*)$ ([Aristotle was right about a regime](/notes/the-demon-is-a-learner.html#aristotle-was-right-about-a-regime)). With residual $r$ and Gram matrix $K$ the gradient of the squared loss satisfies
$$\tfrac12|\nabla L|^2=\frac{r^\top Kr}{2n^2}\ \ge\ \frac{\mu_n}{n}\,L,$$
with equality when $r$ is the bottom eigenvector of $K$ ([§4.4](/notes/how-far-the-data-reaches-mathematics.html#three-roles-of-the-gram-matrix)).

The rates agree. With a constant kernel the residual along the slowest mode decays as $e^{-\mu_nt/n}$. The loss is its square, $e^{-2\mu_nt/n}$, which is the bound $e^{-2\mu t}$ met with equality.
:::

### A Lyapunov function, up to the edge {kind=connect}

*The Demon Is a Learner* says of gradient descent that the loss "serves as a Lyapunov function, and the flow has no cycles." For which dynamics does *How Far the Data Reaches* let the claim stand, and where does it fail? What takes the place of the loss there, and how firmly is that established?

::: answer
The claim is true of gradient flow, and of descent with a small enough step. For a quadratic loss the step is small enough when the sharpness, the largest curvature, is below $2/\eta$. In full-batch training the sharpness rises until it reaches $2/\eta$ and then stays, at the edge of stability. There the iterate oscillates across the valley along its sharpest direction, and the loss of the actual iterates goes up and down ([the step size is a cutoff too](/notes/how-far-the-data-reaches.html#the-step-size-is-a-cutoff-too)).

Averaged over the oscillations, the trajectory is tracked by the central flow, which is gradient flow held inside the region where the sharpness is at most $2/\eta$. Along it a monotone quantity is recovered, and it is the loss at the time-averaged weights. The time-averaged loss is a different and larger quantity.

The central flow is supported by experiment and not yet proved, and it does not yet cover stochastic training or momentum.
:::

### The cavity, three more times {kind=connect}

The Demon's mathematics page introduces the cavity method on a graph: remove a site, and its neighbors become independent, which is exact on trees. *How Far the Data Reaches* uses the method and its relatives in three places. For each, say what is taken out or assumed, and what the status of the result is.

::: answer
- *A kernel mode.* Remove one mode from the kernel. Its learnability then has the form $\lambda_i/(\lambda_i+\text{threshold})$ exactly, with a threshold of its own. The assumption is that all the thresholds agree, and it is not proved ([what $n$ samples can resolve](/notes/how-far-the-data-reaches.html#what-n-samples-can-resolve)).
- *A teacher's weights.* The weights are the spins, and the random data are the disorder the spins live in. Approximate message passing subtracts the echo of the previous round's corrections, so that the errors of successive rounds stay nearly independent. Its recursion for the overlap is proved, and the formula for the best possible learner is proved for labels that carry at least a little noise ([data from a teacher](/notes/how-far-the-data-reaches.html#data-from-a-teacher)).
- *Training, step by step.* The dynamical cavity method derives how gradient descent and message passing evolve from one step to the next. It "has remained largely non-rigorous", and for any fixed number of steps it now has a proof. The proof does not reach the predictions for the minimum of a loss ([a spectrum that is learned](/notes/how-far-the-data-reaches.html#a-spectrum-that-is-learned)).
:::

### What is discarded, and what comes back {kind=connect}

In *The Demon Is a Learner* a description that keeps one ball at a time discards the correlations among the balls. What licenses that? In *How Far the Data Reaches* a sample cannot resolve the weak modes of a kernel. What do they leave behind? The Demon also calls each layer of a stack of stochastic layers a coarse graining, and cites a match to the renormalization group. What does the later essay make of that match?

::: answer
- *The gas.* Boltzmann's assumption says the description may discard the correlations, because none of them will come back as an incoming pair. In a gas prepared by ordinary means that is true ([a gas of balls](/notes/the-demon-is-a-learner.html#a-gas-of-balls)).
- *The kernel.* The values of the unresolved modes are nearly uncorrelated from one sample point to the next, so together they add to the Gram matrix nearly the identity times the sum of their eigenvalues. That is a ridge on the modes the sample can resolve ([what $n$ samples can resolve](/notes/how-far-the-data-reaches.html#what-n-samples-can-resolve)).
- *The layers.* The later essay takes the content of the match to be that such layers form a Markov chain, as the Demon says ([what forgetting costs](/notes/the-demon-is-a-learner.html#what-forgetting-costs)), and goes no further. A renormalization group needs a space of descriptions that the step maps to itself, a rescaling, and a criterion for what is kept. For the layers of a network the three are missing: "A network's depth is not a scale in its data." ([a step that can be repeated](/notes/how-far-the-data-reaches.html#a-step-that-can-be-repeated)).
:::

### Weight decay in two roles {kind=connect}

*How Far the Data Reaches* shows what weight decay on the factors does to their product. *What a Representation Keeps* shows what it does to each layer. State both results. How are they related for two linear layers?

::: answer
- On the factors of a product $M=W_2W_1$, weight decay acts as a penalty on the sum of the singular values of $M$. It charges a flat rate for each unit of each singular value, and sets the small ones to zero ([a spectrum that is learned](/notes/how-far-the-data-reaches.html#a-spectrum-that-is-learned)).
- At the end of training a layer reads a direction exactly as strongly as the loss responds to it, and between linear layers $W_2^\top W_2=W_1W_1^\top$ ([what a layer reads](/notes/what-a-representation-keeps.html#what-a-layer-reads)).

The second gives the first its price. When the two sides are balanced, each singular value $s$ of $M$ is split evenly, $\sqrt s$ in each factor. The penalty $\frac12(\lVert W_1\rVert^2+\lVert W_2\rVert^2)$ is then the sum of the singular values, which is the least that builds $M$.
:::

### Kept by mistake, twice {kind=connect}

*How Far the Data Reaches* finds spurious directions in the bulk of a learned spectrum. *What a Representation Keeps* finds unrelated senses sharing a neuron. In each case, what chose them, and what experiment shows it?

::: answer
- The noise of one finite sample chose the bulk. A fresh sample gives a different bulk and returns the outliers slightly tilted ([kept by mistake](/notes/what-a-representation-keeps.html#kept-by-mistake)).
- The course of one training chose the pairs of unrelated senses. In the pilot they almost never shared a neuron again, after a new random start or a new order of the same data ([not enough room](/notes/what-a-representation-keeps.html#not-enough-room)).

Both follow one rule: what changes when an ingredient is changed was put there by it, or at least depended on it.
:::

