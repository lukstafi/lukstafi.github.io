---
title: "Study notes: How Far the Data Reaches"
essay: how-far-the-data-reaches
track: learners-and-uncertainty
reviewed-against: "be09181"
requires:
  - {at: the-demon-is-a-learner#aristotle-was-right-about-a-regime, for: "gradient descent as motion against friction, the Polyak–Łojasiewicz condition, and the loss as a Lyapunov function"}
  - {at: before-the-search-settles#a-prior-over-theories, for: "Solomonoff's prior and its guarantee of dominance", strength: helpful}
  - {at: the-demon-is-a-learner-mathematics#mean-field-and-the-cavity, for: "the cavity method, order parameters and thresholds of inference", strength: helpful}
  - {at: the-demon-is-a-learner-mathematics#gibbss-variational-principle-is-the-evidence-lower-bound, for: "the PAC-Bayes bound, read as a free energy", strength: helpful}
  - {at: the-demon-is-a-learner#what-forgetting-costs, for: "stochastic layers as a Markov chain in depth, and Mehta and Schwab's match to the renormalization group", strength: helpful}
  - {at: the-demon-is-a-learner-mathematics#laplaces-method-measures-the-width-of-a-basin, for: "why sharpness depends on the coordinates chosen for the weights", strength: helpful}
  - {at: every-layer-a-store#softmax-attention-uses-every-power, for: "queries and keys, interference among the keys of a store, and the exponential that suppresses it", strength: helpful}
  - {at: algebraic-mind-meets-neural-world#pinkers-words-and-rules-the-empirical-backbone, for: "Pinker's rule for the regular verbs and memory for the irregular ones", strength: helpful}
introduces:
  - {term: PAC learning, at: one-number-for-a-class, gloss: "probably approximately correct learning, in which some number of examples is enough whatever distribution the data come from", related: ["VC dimension", "statistical limit and computational limit"]}
  - {term: VC dimension, at: one-number-for-a-class, gloss: "the size of the largest set of points on which a class can produce every possible labeling", related: ["uniform convergence"]}
  - {term: uniform convergence, at: one-number-for-a-class, gloss: "training error close to true error for all the hypotheses of a class at once"}
  - {term: description-length bound, at: the-order-that-survived-and-the-spectrum-beside-it, gloss: "Occam's razor as a theorem, in which true error exceeds training error by at most a term that grows with the length in bits of the hypothesis found, in a language fixed before the data", related: ["Solomonoff's prior", "Kolmogorov complexity", "two-part code", "order over hypotheses"]}
  - {term: order over hypotheses, at: the-order-that-survived-and-the-spectrum-beside-it, gloss: "the ranking of hypotheses by the weight a prior gives them before the data arrive", related: ["Solomonoff's prior", "kernel as a prior"]}
  - {term: benign overfitting, at: the-order-that-survived-and-the-spectrum-beside-it, gloss: "a predictor fits training labels that are partly wrong and still predicts well", related: ["effective ridge"]}
  - {term: effective dimension, at: the-order-that-survived-and-the-spectrum-beside-it, gloss: "Zhang's soft count of the directions of a kernel that are visible at a given scale", related: ["learnability (of an eigenmode)", "threshold κ"]}
  - {term: renormalization step and flow, at: a-step-that-can-be-repeated, gloss: "sum out the detail that is not resolved, rescale, and get a description of the same kind; repeated, the descriptions form a flow", related: ["coarse graining", "physics as a coarse-graining", "macrostate and microstate"]}
  - {term: "relevant, marginal and irrelevant parameters", at: a-step-that-can-be-repeated, gloss: "parameters that grow, stay or shrink under the step", related: ["universality class"]}
  - {term: universality class, at: a-step-that-can-be-repeated, gloss: "the set of starting points that flow to one fixed point", related: ["macrostate as predictor"]}
  - {term: tangent kernel, at: the-solved-case-a-network-that-is-a-kernel, gloss: "how much a small step of the weights that changes the output at one input also changes it at another"}
  - {term: lazy regime, at: the-solved-case-a-network-that-is-a-kernel, gloss: "training in which the weights barely move, the kernel stays constant and the network is its own linearization", related: ["tangent kernel", "Polyak–Łojasiewicz condition", "feature learning"]}
  - {term: kernel as a prior, at: the-solved-case-a-network-that-is-a-kernel, gloss: "a kernel gives each of its eigenmodes a prior variance, so ranking hypotheses by prior weight is ranking the modes by eigenvalue", related: ["order over hypotheses"]}
  - {term: learnability (of an eigenmode), at: what-n-samples-can-resolve, gloss: "the coefficient of an eigenfunction in the prediction when the kernel is trained on samples of that eigenfunction; over all modes it totals at most the number of samples", related: ["effective dimension"]}
  - {term: threshold κ, at: what-n-samples-can-resolve, gloss: "the eigenvalue at which a mode is half learned; more samples lower it"}
  - {term: effective ridge, at: what-n-samples-can-resolve, gloss: "the explicit ridge plus the unlearned part of every eigenvalue, since the modes a sample cannot resolve act as a ridge on those it can", related: ["renormalization step and flow", "threshold κ", "coarse graining"]}
  - {term: peak along the number of samples, at: what-n-samples-can-resolve, gloss: "test error that rises with more samples where the sample size meets a sharp drop of the spectrum; not the double descent of Belkin and colleagues, where the model grows at a fixed sample", related: ["benign overfitting"]}
  - {term: sharpness, at: the-step-size-is-a-cutoff-too, gloss: "the largest curvature of the loss"}
  - {term: edge of stability, at: the-step-size-is-a-cutoff-too, gloss: "full-batch training in which the sharpness rises to 2 over the step size and stays there", related: ["sharpness", "central flow", "overdamped limit"]}
  - {term: central flow, at: the-step-size-is-a-cutoff-too, gloss: "gradient flow held inside the region where the sharpness is at most 2 over the step size, which tracks full-batch descent averaged over its oscillations"}
  - {term: three cutoffs on one spectrum, at: the-step-size-is-a-cutoff-too, gloss: "the number of samples cuts at the threshold κ, the training time at 1/t and the step size at 2/η; the first two select modes from below and the third bounds from above", related: ["threshold κ", "depth-to-width ratio"]}
  - {term: implicit bias, at: the-step-size-is-a-cutoff-too, gloss: "which of the many fits to the data an algorithm, or a parametrization, lands on", related: ["weight decay as a nuclear-norm penalty", "underdetermination of the landscape"]}
  - {term: ordered and chaotic phases, at: width-against-depth, gloss: "below criticality any two inputs become indistinguishable with depth; above it nearby inputs are driven apart"}
  - {term: depth-to-width ratio, at: width-against-depth, gloss: "what survives of depth and width in a network's deviation from the Gaussian limit; it measures the distance from the solved case", related: ["lazy regime"]}
  - {term: feature learning, at: when-the-spectrum-moves, gloss: "training in which the kernel moves and the network adjusts its features", related: ["lazy regime", "edge of stability"]}
  - {term: statistical-query learning, at: when-the-spectrum-moves, gloss: "learning only from statistical averages over the data, which gradient training nearly is", related: ["statistical limit and computational limit"]}
  - {term: teacher and student, at: data-from-a-teacher, gloss: "random inputs labeled by a network of known form with hidden weights, and a network trained on the labeled inputs", related: ["order parameter"]}
  - {term: order parameter, at: data-from-a-teacher, gloss: "one of the few numbers that fix the test error once the dimension is large", related: ["mean field and the cavity method", "macrostate and microstate"]}
  - {term: statistical limit and computational limit, at: data-from-a-teacher, gloss: "what the best possible learner extracts from the samples, whatever time it takes, and what a feasible algorithm extracts", related: ["hard phase", "usable information", "Levin search"]}
  - {term: hard phase, at: data-from-a-teacher, gloss: "the region where the error of message passing lies strictly above the optimal one", related: ["approximate message passing"]}
  - {term: approximate message passing, at: data-from-a-teacher, gloss: "rounds of prediction and correction with the echo of the previous round subtracted, so that one number, the overlap with the teacher, tracks the algorithm in high dimension", related: ["mean field and the cavity method"]}
  - {term: rules and facts, at: data-from-a-teacher, gloss: "a share of the labels follows a teacher's rule and the rest are coin flips; the learner is scored on the rule for new inputs and on recall of the facts", related: ["words and rules", "benign overfitting", "effective ridge"]}
  - {term: matrix sensing, at: a-spectrum-that-is-learned, gloss: "recovering a matrix of low rank from linear measurements of it"}
  - {term: weight decay as a nuclear-norm penalty, at: a-spectrum-that-is-learned, gloss: "weight decay on the factors charges their product a flat rate for each unit of each singular value, which sets the small ones to zero", related: ["AdamW", "order over hypotheses"]}
  - {term: spectral outliers and bulk, at: a-spectrum-that-is-learned, gloss: "outlying eigenvalues of the learned matrix correspond one to one to the recovered eigenvalues of the teacher, and the bulk holds spurious directions induced by noise", related: ["threshold κ"]}
  - {term: scaling law, at: a-spectrum-that-is-learned, gloss: "the exponent of a learning curve, in samples or in width, set by the exponent of the teacher's spectrum", related: ["spectral outliers and bulk"]}
  - {term: single-location regression, at: a-spectrum-that-is-learned, gloss: "a task in which one token alone determines the label and is marked only by a shift along a hidden direction, as a model of retrieving a needle from a haystack", related: ["interference between stored keys", "outer-product store"]}
uses:
  - {term: Polyak–Łojasiewicz condition, from: the-demon-is-a-learner}
  - {term: overdamped limit, from: the-demon-is-a-learner}
  - {term: coarse graining, from: the-demon-is-a-learner}
  - {term: Kolmogorov complexity, from: the-demon-is-a-learner}
  - {term: mean field and the cavity method, from: the-demon-is-a-learner-mathematics}
  - {term: free energy, from: the-demon-is-a-learner-mathematics}
  - {term: "Solomonoff's prior", from: before-the-search-settles}
  - {term: interference between stored keys, from: every-layer-a-store}
  - {term: words and rules, from: algebraic-mind-meets-neural-world}
---

The answers state what the essay says, and they keep its marks of what is proved, what is derived by methods not yet rigorous, and what is its authors' own reading. The [mathematics page](/notes/how-far-the-data-reaches-mathematics.html) has [questions of its own](/notes/how-far-the-data-reaches-mathematics.study.html).

### What random labels rule out {kind=argue}

Zhang and colleagues trained one network, with unchanged hyperparameters, on images with their true labels and with random ones. Both runs fitted the training set perfectly. Why can no guarantee that depends only on the set of functions the network can represent explain the accuracy on test images? What does the essay say the data act on instead?

::: answer
The set of functions the network is able to represent is the same in both runs, so a guarantee that depends only on that set must hold in both. With random labels a perfect fit predicts nothing about new images. So such a guarantee cannot promise that a perfect fit predicts anything, and the test accuracy has to come from the structure that the random labels lack.

The data act on a spectrum, a list of directions with a weight on each. Each resource of training cuts the list somewhere: the number of samples, the training time, the step size, the width of the network.
:::

### One number for a class {kind=state at=one-number-for-a-class}

What may the number of examples in PAC learning not depend on? Define the VC dimension, in general and in the image of the store. Which three properties does the fundamental theorem of statistical learning say coincide?

::: answer
The number may depend on the margin and on the confidence asked for. It may not depend on where the data come from.

The VC dimension is the size of the largest set of points on which the class can produce every possible labeling. In the store, it is the longest list for which the shelves hold a match however the list is filled in.

For a class of binary classifiers these coincide:

- The class has finite VC dimension.
- Training error is close to true error for all its hypotheses at once, a property called uniform convergence.
- The class is learnable by the simplest rule there is: pick any hypothesis that minimizes the training error.

The examples needed grow in proportion to the VC dimension.
:::

### The count exceeds the sample {kind=limits at=one-number-for-a-class}

A network of piecewise-linear units with $W$ weights and $L$ layers has VC dimension at most of order $WL\log W$. Take the constant as one and evaluate $WL\log_2W$ for a million weights and ten layers, against 55,000 training examples. Nagarajan and Kolter restrict the class to the hypotheses that gradient descent actually outputs. What do they show, and what limits does the essay put on it? Does any of this refute the fundamental theorem?

::: answer
$10^6\times10\times20=2\times10^8$, several thousand times the sample. A guarantee computed from such a number promises nothing at that sample size.

They exhibit settings where uniform convergence over the restricted class still fails: "even the tightest uniform convergence bound is nearly vacuous despite good generalization."

- The result is proved for a constructed linear classifier trained by one gradient step and for a network whose hidden layer is frozen, and it is shown by experiment for a ReLU network.
- It concerns bounds on the absolute difference between training and test error.
- It has an answer. Negrea, Dziugaite and Roy apply uniform convergence to a surrogate predictor close to the learned one and recover a bound.

It does not refute the theorem, which characterizes learning that assumes nothing about the distribution and is exact about that kind of learning. Images and sentences are not worst-case data.
:::

### The description-length bound {kind=compute at=the-order-that-survived-and-the-spectrum-beside-it}

State the description-length bound. A network of a million weights, stored at 32 bits each, is trained on 50,000 examples. Evaluate the capacity term, leaving out the confidence. With $\delta=0.05$, how short must a description be for the term to come to $0.1$?

::: answer
Fix, before seeing any data, a language in which every hypothesis has a description, and write $|h|$ for the length of the description of $h$ in bits. With probability more than $1-\delta$ over a sample of $n$ examples, every hypothesis satisfies
$$L_D(h)\ \le\ L_S(h)+\sqrt{\frac{|h|+\ln(2/\delta)}{2n}},$$
where $L_S$ is the training error and $L_D$ the true error.

For the stored weights $|h|=3.2\times10^7$ and $2n=10^5$, so the term is $\sqrt{320}\approx18$. An error cannot exceed 1, and the bound says nothing.

For the term to be $0.1$ the fraction under the root must be $0.01$, so $|h|+\ln40=1{,}000$ and $|h|\approx996$ bits.
:::

### What the order certifies {kind=limits at=the-order-that-survived-and-the-spectrum-beside-it}

Why is a network that can fit random labels no embarrassment to the description-length bound? The essay states two limits on what the bound explains. Give both. For the second, say between which values a correct and informative bound must land when a fraction $q=0.2$ of the labels is randomized.

::: answer
A bound of this kind judges the hypothesis that was found, by its place in an order fixed before the data. It does not care what else the class contains. In the store, the bound asks how near the door the match was found, not how much the store holds. The fit to random labels has no short description, and the bound correctly promises nothing for it.

- A bound certifies a short hypothesis once training has found one. It does not say why training finds one.
- A predictor can fit training labels that are partly wrong and still predict well, which is called benign overfitting. Belkin argues that no bound of the form training error plus a capacity term can account for it. With $q=0.2$ the bound has to land between $q/2=0.1$ and $1/2$, so its capacity term would have to know the noise level. The description-length bound has that form.
:::

### A soft count {kind=compute at=the-order-that-survived-and-the-spectrum-beside-it}

A kernel has eigenvalues $1$, $0.1$, $0.01$ and $0.001$. Compute Zhang's effective dimension $D_\lambda=\sum_i\lambda_i/(\lambda_i+\lambda)$ at the scale $\lambda=0.01$. What does the sum count? Which question does a bound leave open, to which this count turns out to be the answer?

::: answer
$\frac{1}{1.01}+\frac{0.1}{0.11}+\frac{0.01}{0.02}+\frac{0.001}{0.011}=0.99+0.91+0.50+0.09=2.49$.

A direction whose eigenvalue is well above the scale contributes nearly 1, and a direction well below it contributes nearly 0. The sum counts, softly, the directions that are visible at scale $\lambda$.

A bound holds for whatever hypothesis is found, so it cannot say which will be found. The open question is how far down a prior a given amount of data reaches. For one prior, a kernel's, the answer can be computed, and there the effective dimension turns out to be the answer.
:::

### The chain {kind=compute at=a-step-that-can-be-repeated}

Summing over every second spin of the Ising chain squares the correlation $t=\tanh J$ between neighbors. Iterate the map six times from $t=0.9$. Which chains flow to each of the two fixed points? For a chain at $t=0.99$, about how many steps bring it away from $t=1$, and over what distance are its spins correlated?

::: answer
$0.81$, $0.656$, $0.430$, $0.185$, $0.034$, $0.0012$.

At $t=0$ the spins are independent, and every chain with $t<1$ flows there. At $t=1$ the spins are locked together, and only a chain that starts exactly there stays.

A chain at $t=1-\varepsilon$ goes to about $1-2\varepsilon$, so its distance from the fixed point doubles at each step. With $\varepsilon=0.01$ that takes $\log_2100\approx7$ doublings, and seven doublings of the spacing is about a hundred spins. A hundred spins is also the distance over which the spins are correlated, since $t^r$ falls by a factor $e$ in about $1/\varepsilon$ places. The linearized flow at a fixed point measures a length, in steps of the flow.
:::

### The sum {kind=compute at=a-step-that-can-be-repeated}

The step $X'=(X_1+X_2)/\sqrt2$ multiplies the $k$-th cumulant by $2^{1-k/2}$. Give the factor for $k=1,\dots,4$ and the name of each kind of parameter. A distribution has zero mean, third cumulant 2 and fourth cumulant 6. What are the two after six steps? What is a universality class?

::: answer
The factors are $\sqrt2\approx1.41$, $1$, $1/\sqrt2\approx0.71$ and $1/2$.

- A parameter that grows is relevant. The mean has to be set to zero exactly for the flow to reach a fixed point at all.
- A parameter the step leaves alone is marginal. The variance is one, so there is a line of fixed points, one for each variance.
- A parameter that shrinks is irrelevant: the skewness, the tail weight and every higher cumulant.

Six steps add $n=64$ copies. The third cumulant falls as $1/\sqrt n$, to $2/8=0.25$, and the fourth as $1/n$, to $6/64\approx0.09$.

A universality class is the set of starting points that flow to one fixed point. Every distribution with zero mean and a given variance flows to the same Gaussian.
:::

### The tangent kernel and the lazy regime {kind=state at=the-solved-case-a-network-that-is-a-kernel}

Define the tangent kernel and say what it measures. What is proved about it at infinite width, and under what conditions? Is laziness special to networks, and what did Yang and Hu prove about the choice of scaling?

::: answer
$\Theta(x,x')=\nabla_wf(x)\cdot\nabla_wf(x')$ measures how much a small step of the weights that changes the output at $x'$ also changes it at $x$.

Jacot, Gabriel and Hongler showed that in the limit of infinite width the kernel "converges to an explicit limiting kernel and it stays constant during training". Their theorem takes the widths to infinity one after another, under gradient flow, for a smooth activation, on a bounded interval of time. Lee and colleagues give the statement for all time and for discrete steps, with squared loss and a small enough learning rate.

It is not special to networks. Laziness "is due to a choice of scaling": multiply the output of almost any model by a large factor, start it near zero, and it trains as its own linearization. How the weights and the learning rate are scaled as the width grows is a choice. Yang and Hu proved that across a family of such choices a network in the limit "either admits feature learning or has an infinite-width training dynamics given by kernel gradient descent, but not both" ([when the spectrum moves](/notes/how-far-the-data-reaches.html#when-the-spectrum-moves)).
:::

### The kernel is a prior {kind=compute at=the-solved-case-a-network-that-is-a-kernel}

In the kernel's eigenbasis the prior gives the coefficient of mode $i$ a variance $\lambda_i$, and the regularizer is $\sum_ic_i^2/\lambda_i$. Price a function that has coefficient 1 on a mode with $\lambda=0.5$ and coefficient 1 on a mode with $\lambda=0.01$. What does the order over hypotheses become for this prior? Give the three cautions the essay attaches.

::: answer
A unit of amplitude along mode $i$ is priced at $1/(2\lambda_i)$, so the function costs $\frac{1}{2\times0.5}+\frac{1}{2\times0.01}=1+50=51$, nearly all of it for the weak mode.

The ranking of hypotheses by prior weight is, for this prior, the ranking of the eigenmodes by eigenvalue.

- The price is not a code length for a function. With infinitely many modes a function drawn from the prior has infinite norm with probability one, so the price is a negative log density only on finitely many modes or on the training points.
- This prior is not the distribution of the network at initialization, which is a Gaussian process with a different kernel. Nor is an ensemble of trained networks a Bayesian posterior. What is a posterior mean is the prediction averaged over initializations.
- Two sets of eigenmodes are in play. The population modes depend on the distribution of inputs and not on the sample. The modes that govern training are the eigenvectors of the Gram matrix on the sample.
:::

### Rates, and a cutoff in time {kind=compute at=the-solved-case-a-network-that-is-a-kernel}

With a constant kernel the error along eigenvector $j$ of the Gram matrix decays as $e^{-\mu_jt/n}$. A sample of $n=100$ has Gram eigenvalues $100$, $10$ and $1$, the last being the smallest. What fraction of each of the three modes is fitted at time $t=20$? Which constant from *The Demon Is a Learner* is the slowest rate? Compare the three fractions with those that a ridge of $0.6\,n/t$ leaves.

::: answer
The rates $\mu_j/n$ are $1$, $0.1$ and $0.01$. At $t=20$ the fitted fractions $1-e^{-\mu t/n}$ are $1.00$, $1-e^{-2}=0.86$ and $1-e^{-0.2}=0.18$. Training time is a cutoff on the spectrum: the modes with $\mu_j/n$ above $1/t=0.05$ have been fitted and the rest have not.

The slowest rate, $\mu_n/n=0.01$, is the constant of the Polyak–Łojasiewicz condition in the lazy regime, and no larger constant works.

The ridge is $0.6\times100/20=3$. It leaves the fractions $\mu/(\mu+\delta)$: $100/103=0.97$, $10/13=0.77$ and $1/4=0.25$. The differences are $0.03$, $0.10$ and $0.07$. The cutoff is soft, and the comparison with a ridge is the authors' own.
:::

### Learnability, and the ridge a sample brings {kind=compute at=what-n-samples-can-resolve}

State the conservation law of learnability and the formula for how a sample distributes it. A kernel has 200 equal eigenvalues $\lambda=1$ and is trained on $n=50$ samples at zero ridge. Find $\kappa$, the learnability of each mode, and $n\kappa$. Why do the modes that a sample cannot resolve act as a ridge?

::: answer
The learnability of mode $i$ is the coefficient of the eigenfunction $\phi_i$ in the prediction when kernel regression is trained on $n$ samples of $\phi_i$ itself. The total over all modes "is no greater than the number of training samples, with equality at zero ridge parameter" (Simon and colleagues). Each mode gets
$$\mathcal L_i=\frac{\lambda_i}{\lambda_i+\kappa},\qquad\text{where }\kappa\text{ solves}\qquad n=\sum_i\frac{\lambda_i}{\lambda_i+\kappa}+\frac{\delta}{\kappa}.$$

In the example $50=200/(1+\kappa)$, so $\kappa=3$. Every learnability is $1/4$, and the total is $50$. Multiplying the equation by $\kappa$ gives $n\kappa=\delta+\sum_i\lambda_i(1-\mathcal L_i)$. Here $n\kappa=150$, and the unlearned part is $200\times1\times\tfrac34=150$. So $n\kappa$ is the ridge the sample effectively has: the explicit ridge plus the unlearned part of every eigenvalue.

The values of the unresolved modes are nearly uncorrelated from one sample point to the next, so together they add to the Gram matrix nearly the identity times the sum of their eigenvalues. That is a ridge on the modes the sample can resolve.
:::

### A peak along the number of samples {kind=compute at=what-n-samples-can-resolve}

For a kernel with 200 equal eigenvalues at zero ridge, compute the factor $\mathcal E_0=n/(n-\sum_i\mathcal L_i^2)$ at $n=100$, $180$, $220$ and $400$. Why does the error fall again beyond the peak? Is this the double descent of Belkin and colleagues?

::: answer
For $n$ below 200 every learnability is $n/200$, so $\sum_i\mathcal L_i^2=n^2/200$ and $\mathcal E_0=200/(200-n)$: $2$ at $n=100$ and $10$ at $n=180$. For $n$ above 200 every mode is learned fully, so $\mathcal E_0=n/(n-200)$: $11$ at $n=220$ and $2$ at $n=400$. The factor multiplies the label noise plus the unlearned part of the target. It is large where little is left unlearned to serve as a ridge.

The error falls again once the samples outnumber the strong modes, because the surplus samples average the noise.

It is not. This peak is along the number of samples, at a fixed model. The double descent of Belkin and colleagues is a different experiment, in which the size of the model varies at a fixed sample, and this kernel theory does not explain it.
:::

### Exact, supported, not proved {kind=limits at=what-n-samples-can-resolve}

Of the conservation law and the formula $\mathcal L_i=\lambda_i/(\lambda_i+\kappa)$, which is exact and which rests on an assumption? How far does the theory explain benign overfitting, and what does the theorem of Bartlett, Long, Lugosi and Tsigler cover? Are the slowest rate of training and the threshold of learning one number?

::: answer
- The conservation law is exact, for any kernel and any sample. The formula rests on an assumption that "the kernel features may be replaced by independent Gaussian features with the same statistics", and its authors say: "Results in this section are nonrigorous." The order is well supported by the authors' own check on MNIST images, and it is not proved.
- The theory explains benign overfitting in outline: a kernel with a long tail of small eigenvalues regularizes itself, so it can fit noisy labels exactly and lose little. The theorem is narrower. It is about linear regression, and for a fixed spectrum that decays as a power of the index, up to logarithmic factors, its condition holds only at exponent 1, and its authors note that their assumptions "do not apply" to the tangent kernel.
- They are not one number. The rates of training are eigenvalues of the Gram matrix on the sample, and learnability is governed by the eigenvalues over the distribution of the data. At zero ridge the estimate of $\kappa$ lies between $\mu_n/n$ and $\mu_n$.
:::

### The stability threshold {kind=compute at=the-step-size-is-a-cutoff-too}

With squared loss and a constant kernel, a step of gradient descent with step size $\eta$ multiplies the error along eigenvector $j$ by $1-\eta\mu_j/n$. A sample of $n=100$ has largest Gram eigenvalue $\mu_1=400$. What is the sharpness, and which step sizes are stable? What happens along the sharpest direction at $\eta=0.4$ and at $\eta=0.6$? List the three roles of the Gram matrix and the fourth role beside them.

::: answer
The sharpness, the largest curvature of the loss, is $\mu_1/n=4$. The error shrinks along every eigenvector only if $\mu_1/n<2/\eta$, so the step must be below $0.5$.

At $\eta=0.4$ the factor is $-0.6$: the error changes sign at each step and shrinks. At $\eta=0.6$ the factor is $-1.4$: the iterate overshoots the valley along its sharpest direction by more at every step, and the loss diverges.

The smallest eigenvalue of the Gram matrix is the constant that guarantees convergence, its eigenvalues are the rates at which the modes are fitted, and its largest eigenvalue decides which step sizes are stable. The fourth role belongs to the same kernel's spectrum over the data: it decides what $n$ samples can learn. The four are exact only for squared loss and a kernel that does not move.
:::

### The edge of stability {kind=limits at=the-step-size-is-a-cutoff-too}

What does full-batch gradient descent do at the threshold $2/\eta$, and why is that not a breakdown? *The Demon Is a Learner* said that the loss serves as a Lyapunov function. Where does that hold, and which quantity is monotone at the edge? What is proved here, and what rests on experiment?

::: answer
The sharpness rises during training until it reaches $2/\eta$, and then it stays. When it passes $2/\eta$ the iterate starts to oscillate across the valley along the sharpest direction. Through the third derivative of the loss, the oscillation pushes the iterate toward regions of lower sharpness. The sharpness falls back, and the cycle starts again.

The claim is true of gradient flow, and of descent with a small enough step. At the edge the loss of the actual iterates goes up and down. Averaged over the oscillations, the trajectory is tracked by the central flow, gradient flow held inside the region where the sharpness is at most $2/\eta$. Along it the monotone quantity is the loss at the time-averaged weights. The time-averaged loss is a different and larger quantity.

- Proved: near the edge, gradient descent "implicitly follows projected gradient descent (PGD) under the constraint S(θ) ≤ 2/η". The theorem is local, covers a single unstable direction, and assumes progressive sharpening instead of explaining it.
- Experiment only: the central flow, whose authors call their analysis "currently nonrigorous".
- The evidence is for full-batch training. Under stochastic gradient descent "the sharpness does not flatline at any value".
:::

### Order, chaos and a depth scale {kind=compute at=width-against-depth}

The correlation between the signals of two inputs in a wide random network has a fixed point at $c=1$, where a small distance from 1 is multiplied at each layer by a slope $\chi_1$. Describe the two phases. Compute the depth scale $\xi=-1/\ln\chi_1$ at $\chi_1=0.9$ and at $\chi_1=0.99$. How firm is the conclusion that a network trains when information can travel through it?

::: answer
- If $\chi_1<1$ the fixed point attracts, any two inputs become indistinguishable with depth, and the network forgets what it was given. This is the ordered phase.
- If $\chi_1>1$ the fixed point repels, nearby inputs are driven apart, and the output is a scramble of the input. This is the chaotic phase.

$\xi=-1/\ln0.9\approx9.5$ layers and $-1/\ln0.99\approx99.5$ layers. The depth grows without bound as $\chi_1$ approaches 1, and on the critical line $\chi_1=1$ a signal survives through many layers.

That random networks "may be trained precisely when information can travel through them" is a hypothesis, tested by experiment on fully connected networks. The calculation is an approximation and not a theorem, and its authors note that it "does not apply to unbounded activations, such as rectified linear units".
:::

### Width against depth {kind=compute at=width-against-depth}

In a deep network with no nonlinearity, the fourth moment of an output after $\ell$ layers exceeds its Gaussian value by the fraction $(1+2/N)^{\ell-1}-1$. Evaluate it at width $N=100$ for $\ell=11$ and for $\ell=101$, against $2(\ell-1)/N$ and $e^{2}-1$. What survives of depth and width, and what does it measure? At depth 50 and width 500, compute the leading deviation $\nu\,\ell/N$ for linear networks ($\nu=2$), ReLU ($\nu=5$) and the class of tanh ($\nu=\tfrac23$).

::: answer
For $\ell=11$: $1.02^{10}-1=0.219$, close to $2(\ell-1)/N=0.2$. For $\ell=101$: $1.02^{100}-1=6.24$, where the linear estimate of $2$ is far off and $e^{2}-1=6.39$, the limit at a ratio of depth to width of one, is close.

The deviation shrinks with width and grows with depth, and what survives of the pair is their ratio $r=L/N$. It measures how far a network stands from the solved case. A network with small $r$ is close to the Gaussian limit. A network with $r$ of order one is far from it, however wide.

With $\ell/N=0.1$ the deviations are $0.2$, $0.5$ and $0.067$. Activation functions fall into universality classes, which share the exponents of these flows and not the coefficients.
:::

### Barron's two rates {kind=compute at=when-the-spectrum-moves}

State Barron's theorem on features that are adjusted against features that are fixed. Compare the two rates for 100 units or terms in 20 input dimensions. What does the theorem leave out?

::: answer
A network with one hidden layer of $n$ units, with its inner weights adjusted, approximates any function whose Fourier transform has a bounded first moment to squared error of order $1/n$. A series expansion with $n$ terms, in which only the parameters of the linear combination are adjusted, cannot do better than order $1/n^{2/d}$ in $d$ input dimensions. A kernel method is of the second kind: it builds its prediction from features fixed in advance.

With $n=100$ and $d=20$ the two rates are $0.01$ and $100^{-0.1}\approx0.63$.

The dimension still hides in the constant of the first bound. And the theorem says that good weights exist, not that training finds them.
:::

### Equal loss, and the limit that binds {kind=case at=when-the-spectrum-moves}

Liu, Xie, Li and Ma exhibit language models with the same optimal pre-training loss. How do the models differ, and what does that show? For parity over a hidden subset of $k=3$ among $d=30$ input bits, how many subsets are candidates, and what is known about gradient training on such a problem? Which limit binds where features are learned?

::: answer
The models predict a missing token equally well and differ in what their internal features are good for: "the same (statistically optimal) pre-training loss but different downstream performance". In the solved case the kernel and the sample fix the function that training returns. Here the loss is the same and the functions differ, and a theory that predicts the loss alone cannot see the difference.

There are $\binom{30}{3}=4{,}060$ candidate subsets. Few samples determine the subset, and finding it is a search. Kearns proved that no algorithm that learns only from statistical averages over the data can find parities efficiently, and gradient training is nearly such an algorithm. With fine gradients it can do more: in experiments on small instances, networks do learn a sparse parity, after a number of steps that "nearly matches SQ lower bounds".

In the solved case the limit on learning was the number of samples. "Where features are learned, the limit that binds is time."
:::

### The limit of the join {kind=limits at=when-the-spectrum-moves}

In the solved case the order over hypotheses was the kernel's spectrum, and the data reached down it mode by mode. For a trained network, what is the status of the link between the order of the description-length bound and such a descent? What is the nearest evidence? Where does the machinery of the solved case return?

::: answer
For a trained network the order of the description-length bound is a code length for the weights that training found. "Nothing shows that training descends a prior's order as kernel regression descends its spectrum. The link is an analogy."

The nearest evidence is from the lazy side. On wide networks, the probability that training finds a function and the probability that the fixed-kernel Gaussian process assigns it "agree within less than one order of magnitude" (Mingard and colleagues).

The machinery returns once the kernel is the learned one. Generalized cross-validation, a classical estimate built from the training error and the Gram matrix, predicts the test risk of regression with the tangent kernels of pretrained residual networks. The solved case may extend further than its assumptions, "as a description of where training has arrived, though not of how it got there."
:::

### Data from a teacher {kind=case at=data-from-a-teacher}

Describe the teacher, the student and the limit that makes the model solvable. For the teacher that squares its input, three values of $\alpha=n/d$ are known: $1/2$, $1$ and about $1.128$. What happens at each? What is the stretch between the last two called, and how firmly are the values established?

::: answer
The inputs are random, with independent Gaussian coordinates. A teacher, a network of a known form whose weights are hidden, gives each input its label. A student is trained on $n$ labeled inputs and judged on the teacher's labels for new ones. The dimension $d$ and the number of samples grow together at a fixed ratio $\alpha$, and the test error becomes a function of $\alpha$.

- Below $\alpha=1/2$ no learner predicts better than a guess that ignores the inputs.
- From $\alpha=1$ on, the samples determine the teacher, and the best possible learner has no test error.
- The best efficient algorithm known, approximate message passing, reaches that only above $\alpha\approx1.128$.

The stretch is the hard phase, the region where the error of message passing lies strictly above the optimal one. Whether any efficient algorithm does better there is open.

Of the two formulas behind the values, the one for the best possible learner is proved for labels that carry at least a little noise, and the recursion for message passing was proved in earlier work. The values come from evaluating the two numerically with the noise removed.
:::

### A kernel and two students {kind=compute at=data-from-a-teacher}

Take the teacher that squares in dimension $d=1{,}000$. A kernel that depends only on the angle between two inputs has $d$ eigenmodes of degree one and about $d^2/2$ of degree two. What does it learn from $2{,}000$ samples, and about how many would it need? Compare two students trained by gradient descent: one unit that squares, and a hidden layer of $m\ge d$ such units. Which question left by the description-length bound does the comparison answer?

::: answer
On the sphere the square is a constant plus a polynomial of degree exactly two, with no linear part. A sample of size $\alpha d$ reaches only into the first level, the $1{,}000$ modes of degree one, so the kernel learns the mean of the labels and nothing more. It needs more than $d^{2-\delta}$ samples, close to a million here. The application of the theorem to this teacher is the authors' own.

The student with one unit has a loss that is not convex, and in simulations it needed a ratio $\alpha$ of 7 or more. For the wide student there are theorems: gradient flow from a generic start converges to a global minimizer of the training loss, and for $\alpha>2$, here $2{,}000$ samples, with positive probability in the limit the only minimizer is the teacher.

The bound does not say why training finds a short hypothesis. In this one model the question has an answer: "Width removed the bad minima and did not add bad solutions."
:::

### Rules and facts {kind=case at=data-from-a-teacher}

In the model of rules and facts, how are the labels made, and how is the learner scored? What does a kernel with a stronger linear part than the best ratio do, and one with a weaker? Give the essay's own reading of where the facts are stored.

::: answer
A share $1-\varepsilon$ of the training labels comes from a teacher's rule, the sign of $w^*\cdot x$. A share $\varepsilon$ is coin flips, and these are the facts. The learner is not told which label is which. It is scored on new inputs against the rule, and on its own training set for recall of the facts.

The strength of the kernel's linear part governs rule learning, and the combined strength of everything of higher order allows memorization. With a stronger linear part the kernel learns the rule as well and loses facts. A fact that is lost gets the rule's label, which is the error of a child who says "breaked". With a weaker one it keeps the facts and learns the rule worse.

The reading is the authors' own. A sample of size $\alpha d$ reaches the first level of the kernel's eigenmodes, the linear one, and the rule lives there. Unresolved modes come back as a ridge. On the training points a ridge is one separate cell for each point, and the facts are stored in those cells. A cell answers only at its own training point, and everywhere else the rule answers.
:::

### A matrix, and a flat rate {kind=derive at=a-spectrum-that-is-learned}

Show that the output of a student with $m$ hidden units that square, and the score an attention layer gives a pair of tokens before the softmax, are each linear in a matrix. Why is weight decay on the factor $W$ a flat rate on the spectrum of $S=W^\top W$, and what does it do that weight decay on the product does not? Evaluate the sample scales of the two learners for a teacher of rank $p_0=5$ in dimension $d=1{,}000$.

::: answer
The student's output is $\frac1m\sum_k(w_k\cdot x)^2=x^\top Sx$ with $S=W^\top W/m$. It is linear in $S$, so the squared error is convex in $S$. The score is $x_a^\top W_Q^\top W_K\,x_b$, a bilinear form in the two tokens that is linear in the product $M=W_Q^\top W_K$.

Weight decay is the sum of the squared weights, $\lVert W\rVert_F^2=\operatorname{tr}W^\top W$, which is the sum of the eigenvalues of $S$. So it charges the product a flat rate for each unit of each singular value, and a flat rate makes zeros: "a weight decay in $W$ thus implies a low-rank learned attention matrix". Weight decay on $M$ itself is the sum of its squared singular values. It shrinks every singular value in proportion and sets none to zero.

The factored learner reaches vanishing error at a sample scale of order $dp_0=5{,}000$, and the other needs order $d^2=1{,}000{,}000$. "An algorithm chooses among the fits. A parametrization chooses too."
:::

### Outliers and bulk {kind=distinguish at=a-spectrum-that-is-learned}

Give the recipe for the statistics of the matrix that the learned weights build. What does its spectrum consist of, and which of the teacher's eigenvalues show in it? Set the essay's two answers to the question of how far the data reach side by side.

::: answer
Take the teacher's matrix $S_0$. Add a symmetric matrix of independent Gaussian entries, at a strength $\delta$. Lower every eigenvalue by $\epsilon$, and set the negative ones to zero. Up to a factor, the result has the statistics of the matrix that the learned weights build. The numbers $\delta$ and $\epsilon$ are order parameters.

The noise alone would give a bulk of eigenvalues in the shape of a semicircle. The spectrum is that bulk "together with a finite number of outlying eigenvalues that are in one-to-one correspondence with the recovered target eigenvalues". An eigenvalue of $S_0$ shows above the bulk only if it exceeds the strength of the noise, and the direction learned for it is tilted from the teacher's.

For a kernel the data reached down a list of directions fixed in advance, to a threshold $\kappa$ that more samples lower. Here they reach down the teacher's own spectrum, as far as its eigenvalues stand above the noise of a finite sample, in directions the student had to find.
:::

### Two scaling laws {kind=compute at=a-spectrum-that-is-learned}

The teacher's eigenvalues fall as $i^{-\gamma}$. With the best weight decay, the excess error of a wide student falls as $n_{\rm eff}^{-1+1/(2\gamma)}$, with $n_{\rm eff}=n/d$. Evaluate the exponent for $\gamma=1$ and $\gamma=2$. A student with $p<d$ hidden units has error $p^{1-2\gamma}$ when samples are ample and $\Delta\,pd/n$ when they are fewer. By what factor does doubling the width cut the first at $\gamma=1.5$, and what is the second for $\Delta=0.1$, $p=10$, $d=100$ and $n=100{,}000$? What is the status of these rates?

::: answer
The exponent is $-1/2$ for $\gamma=1$ and $-3/4$ for $\gamma=2$. The exponent of the learning curve is set by the exponent of the teacher's spectrum.

The width acts as a rank constraint: the student can hold at most $p$ of the teacher's directions, and $p^{1-2\gamma}$ is the sum of the squares of the teacher's eigenvalues beyond the $p$-th. At $\gamma=1.5$ that is $p^{-2}$, so doubling the width cuts the error by four. The second is $0.1\times1{,}000/100{,}000=0.001$: the noise times the number of parameters over the number of samples, the rate of classical statistics.

The rates in samples are derived for the minimum of the loss, extended "heuristically beyond their proven setting", and stated as a conjecture. The rates in width rest on an argument that its authors say takes "two leaps of faith". They "do not claim that the precise exponents derived here transfer directly to realistic deep architectures".
:::

### A softmax can point {kind=connect at=a-spectrum-that-is-learned}

What is single-location regression? What can a student with softmax weights attain that a student with linear weights cannot, and why? How does the statement differ in kind from the count in *Every Layer a Store*?

::: answer
A sequence of $L$ tokens in which one token alone determines the label, and that token is marked only by a shift of strength $\nu$ along a hidden direction. It models the test in which a fact is placed somewhere in a long text and the model is asked to retrieve it.

Given unlimited data, a student that weights the tokens by a softmax of their projections on a learned direction attains the best error any predictor can. A student with linear weights cannot. In one variant of the task its error tends to that of predicting nothing as the sequence grows, "while the softmax attention reaches perfect prediction for all $L$". A softmax can point at one token. A linear weighting averages over all of them, and every other token adds noise.

*Every Layer a Store* met the same noise as the interference among the keys of a store, which the exponential in the softmax suppresses ([softmax attention uses every power](/notes/every-layer-a-store.html#softmax-attention-uses-every-power)). There it was a count for random keys. Here it is a theorem about what a trained student can reach, proved in the second case for linear students of a restricted form.
:::

### What is not solved {kind=limits at=a-spectrum-that-is-learned}

In what three ways do the solved models differ from the setting of a language model? What is the largest gap between the solutions and training? A theory of the dynamics has begun. What does it prove, and what does it not show?

::: answer
- The tokens are independent Gaussian vectors with no structure among them. The sequence length stays fixed. The labels are given by a teacher, where a language model predicts its own next token.
- The largest gap is the algorithm. The solutions describe global minima of the training loss, and that gradient descent finds them is checked by simulation.
- The theory of the dynamics follows stochastic gradient descent that draws a fresh sample at every step, so no training set is fitted. It proves that the limiting loss landscape is finite-dimensional, and that the trajectory forms an infinite hierarchy that can be cut off at an error that shrinks geometrically.
- It does not show that training on a fixed sample reaches the minima of the static solutions. The teacher's models say where training arrives, and for one algorithm how it sets out.
:::

### To what degree {kind=recall at=to-what-degree}

Which one part of classical learning theory does the essay call outdated, and which five stand? Where does each resource of training cut the spectrum? Which theory applies in each of the three cases?

::: answer
Outdated: the count of what a class can fit, taken without regard to the distribution, as an explanation of why networks generalize. Standing:

- The fundamental theorem, as a characterization of learning that assumes nothing.
- The order over hypotheses, as a guarantee for whatever short hypothesis is found.
- The spectrum and its soft count, the terms in which the solved case is solved.
- The question of feasible time, which reaches furthest into the open case.
- The physicists' theory of the typical case, which fixed a law for the data from the start.

The number of samples cuts at $\kappa$, the training time at $1/t$, the step size at $2/\eta$. The width, through its ratio to the depth, decides whether there is a fixed spectrum to cut.

- Where a cutoff lies beyond every eigenvalue that matters, the classical asymptotics hold.
- Where a cutoff falls inside the spectrum, the theory of the last decade applies: which directions are resolved, in what order, and what the unresolved ones leave behind.
- Where the spectrum itself moves, neither theory is finished. What exists there are models solved for a teacher's data.
:::
