---
title: "Study notes: How Far the Data Reaches: The Mathematics"
essay: how-far-the-data-reaches-mathematics
track: learners-and-uncertainty
reviewed-against: "be09181"
requires:
  - {at: how-far-the-data-reaches, for: what the derivations are for, strength: helpful}
  - {at: the-demon-is-a-learner-mathematics#gibbss-variational-principle-is-the-evidence-lower-bound, for: "the PAC-Bayes bound, which this page does not repeat", strength: helpful}
  - {at: the-demon-is-a-learner-mathematics#mean-field-and-the-cavity, for: "the cavity method on graphs", strength: helpful}
  - {at: the-demon-is-a-learner-mathematics#laplaces-method-measures-the-width-of-a-basin, for: "Laplace's method and the caveat on flat minima", strength: helpful}
  - {at: the-demon-is-a-learner-mathematics#the-overdamped-limit, for: "gradient flow as the overdamped limit", strength: helpful}
introduces:
  - {term: weighted union bound, at: the-count-and-the-order, gloss: "a budget of failure probability spent unevenly over the hypotheses, with the order as the spending plan", related: ["description-length bound", "order over hypotheses", "Kolmogorov complexity"]}
  - {term: Rademacher complexity, at: the-count-and-the-order, gloss: "how well a class can correlate with random signs placed on the sample", related: ["VC dimension", "uniform convergence"]}
  - {term: spectral norm, at: the-count-and-the-order, gloss: "the largest singular value of a matrix, the largest factor by which it can stretch a vector", related: ["steepest descent under a norm"]}
  - {term: decimation, at: decimation-of-the-ising-chain, gloss: "summing out every second spin, which leaves a chain of the same form with a new coupling", related: ["renormalization step and flow", "coarse graining"]}
  - {term: correlation length, at: decimation-of-the-ising-chain, gloss: "the distance over which correlations fall by a factor e; one step of the flow halves it", related: ["ordered and chaotic phases"]}
  - {term: cumulant, at: the-central-limit-theorem-as-a-fixed-point, related: ["relevant, marginal and irrelevant parameters", "universality class"]}
  - {term: interpolant of least displacement, at: the-kernel-as-a-prior, gloss: "of the weights that fit the linearized network to the data, gradient descent reaches the one nearest the initial weights; the change it makes to the function is a posterior mean under the tangent kernel", related: ["kernel as a prior", "implicit bias", "tangent kernel"]}
  - {term: three roles of the Gram matrix, at: three-roles-of-the-gram-matrix, gloss: "over the number of samples, its smallest eigenvalue is the PL constant, its eigenvalues are the rates of training, and its largest is the sharpness", related: ["Polyak–Łojasiewicz condition", "sharpness", "three cutoffs on one spectrum"]}
  - {term: sum rule for learnability, at: the-sum-rule, gloss: "the learnabilities of all modes sum to the trace of the hat matrix, which is at most the number of samples whatever the features", related: ["learnability (of an eigenmode)", "effective dimension"]}
  - {term: cavity step for a kernel mode, at: one-mode-removed, gloss: "take one mode out of the Gram matrix; its learnability is exactly its eigenvalue over its eigenvalue plus a threshold of its own", related: ["mean field and the cavity method", "threshold κ"]}
  - {term: overfitting factor, at: the-test-error, gloss: "the test error on pure noise of unit variance, which multiplies the unlearned part of the target and the noise", related: ["peak along the number of samples", "benign overfitting"]}
  - {term: effective rank of the tail, at: a-peak-in-the-number-of-samples-and-benign-overfitting, gloss: "the squared sum of the tail eigenvalues over the sum of their squares; fitting noise is cheap when it is much larger than the sample", related: ["benign overfitting", "effective dimension"]}
  - {term: Wilsonian step, at: one-wilsonian-step, gloss: "integrate out a thin shell of modes; what remains is the same regression with the ridge grown by the eigenvalues removed", related: ["effective ridge", "renormalization step and flow"]}
  - {term: divergence of the posterior from the prior, at: the-divergence-of-the-posterior-from-the-prior, gloss: "for Gaussian-process regression, a function of the Gram eigenvalues, the total learnability and the norm of the fit; the complexity term of a PAC-Bayes bound", related: ["free energy", "description-length bound", "sum rule for learnability"]}
  - {term: modified loss of a small step, at: the-edge-of-stability, gloss: "to second order, gradient descent with a small step follows the gradient flow of the loss plus a quarter of the step times the squared gradient", related: ["implicit bias", "edge of stability"]}
  - {term: correlation map, at: the-correlation-map-of-a-random-tanh-network, gloss: "the correlation between two signals after a layer as a function of the correlation before it, in the mean-field approximation", related: ["ordered and chaotic phases"]}
  - {term: four-point function, at: the-four-point-function-of-a-deep-linear-network, gloss: "the fourth moments of a layer's signals, whose excess over the Gaussian value compounds from layer to layer", related: ["depth-to-width ratio", "cumulant"]}
  - {term: free entropy and state evolution, at: a-teacher-that-squares, gloss: "the two formulas behind the thresholds of phase retrieval. The best learner's overlap maximizes a scalar function, and a recursion tracks the overlap of message passing, with fixed points at that function's critical points", related: ["approximate message passing", "hard phase", "order parameter", "free energy"]}
  - {term: cells of a kernel in high dimension, at: rules-and-facts, gloss: "features that are nonzero at one training point and nowhere else, which arise because everything in the kernel above first order collapses into the identity on the training points", related: ["rules and facts", "effective ridge"]}
  - {term: flat and proportional shrinkage, at: a-flat-rate-and-a-proportional-one, gloss: "a penalty on the trace lowers each eigenvalue by a constant and cuts at zero; a penalty on the squared norm keeps the same fraction of every eigenvalue", related: ["weight decay as a nuclear-norm penalty"]}
  - {term: spike in noise, at: a-spike-in-noise, gloss: "an eigenvalue of the signal shows above the bulk of the noise only if it exceeds the noise strength, and its eigenvector is tilted from the signal's", related: ["spectral outliers and bulk"]}
  - {term: width as a cut in rank, at: the-width-as-a-cut-in-rank, gloss: "a student with fewer hidden units than the dimension holds at most that many of the teacher's directions, and its best error is the tail of squared eigenvalues", related: ["scaling law"]}
uses:
  - {term: description-length bound, from: how-far-the-data-reaches}
  - {term: order over hypotheses, from: how-far-the-data-reaches}
  - {term: "relevant, marginal and irrelevant parameters", from: how-far-the-data-reaches}
  - {term: tangent kernel, from: how-far-the-data-reaches}
  - {term: kernel as a prior, from: how-far-the-data-reaches}
  - {term: learnability (of an eigenmode), from: how-far-the-data-reaches}
  - {term: threshold κ, from: how-far-the-data-reaches}
  - {term: effective ridge, from: how-far-the-data-reaches}
  - {term: effective dimension, from: how-far-the-data-reaches}
  - {term: benign overfitting, from: how-far-the-data-reaches}
  - {term: peak along the number of samples, from: how-far-the-data-reaches}
  - {term: sharpness, from: how-far-the-data-reaches}
  - {term: edge of stability, from: how-far-the-data-reaches}
  - {term: central flow, from: how-far-the-data-reaches}
  - {term: ordered and chaotic phases, from: how-far-the-data-reaches}
  - {term: depth-to-width ratio, from: how-far-the-data-reaches}
  - {term: hard phase, from: how-far-the-data-reaches}
  - {term: approximate message passing, from: how-far-the-data-reaches}
  - {term: rules and facts, from: how-far-the-data-reaches}
  - {term: weight decay as a nuclear-norm penalty, from: how-far-the-data-reaches}
  - {term: spectral outliers and bulk, from: how-far-the-data-reaches}
  - {term: scaling law, from: how-far-the-data-reaches}
  - {term: Polyak–Łojasiewicz condition, from: the-demon-is-a-learner}
  - {term: mean field and the cavity method, from: the-demon-is-a-learner-mathematics}
---

These questions follow the order of the page. Where the page marks a derivation as its authors' own, as transcribed from a paper, or as cited without a check, the answers keep the mark, and the last question asks for the marks together.

### A budget of failure probability {kind=derive at=the-count-and-the-order}

Derive the description-length bound from Hoeffding's inequality. Where does the order over hypotheses enter the proof? For a finite class of 1,024 hypotheses with equal weights, evaluate the second term of the bound at $n=1{,}000$ and $\delta=0.05$.

::: answer
For a hypothesis fixed before the sample is drawn, Hoeffding's inequality gives $\Pr[L_D(h)-L_S(h)>t]\le e^{-2nt^2}$. Give each hypothesis of a countable class a weight $w(h)\ge0$ with $\sum_hw(h)\le1$, chosen before the sample, and allow it a failure probability $w(h)\,\delta$. That fixes its own deviation by $e^{-2nt(h)^2}=w(h)\delta$. The failure probabilities sum to at most $\delta$, so with probability at least $1-\delta$, for every $h$ at once,
$$L_D(h)\le L_S(h)+\sqrt{\frac{\ln\frac1{w(h)}+\ln\frac1\delta}{2n}}.$$
A prefix-free description language gives the weights $2^{-|h|}$, which sum to at most 1 by Kraft's inequality, and $\ln\frac1{w(h)}=|h|\ln2\le|h|$.

The order enters as the weights: "The whole proof is a budget of failure probability spent unevenly, and the order over hypotheses is the spending plan."

With equal weights $1/1024$ the term is $\sqrt{(\ln1024+\ln20)/2000}=\sqrt{(6.93+3.00)/2000}=0.070$.
:::

### Random labels and the Rademacher complexity {kind=compute at=the-count-and-the-order}

Training on random binary labels returns a hypothesis of the class that gets a fraction $A$ of them right. Bound the empirical Rademacher complexity of the class from below, and evaluate the bound for a mean accuracy of $0.95$. Which two gaps separate the argument from the experiment of Zhang et al.?

::: answer
The complexity is $\hat{\mathfrak R}(H)=\mathbb E_\sigma\,\sup_{h\in H}\frac1n\sum_a\sigma_a\,h(x_a)$, with $\sigma_a$ independent uniform signs. Take the signs as labels. A hypothesis that classifies a fraction $A(\sigma)$ of the points correctly makes the sum $A-(1-A)=2A-1$, so the supremum is at least that. Averaging over $\sigma$,
$$\hat{\mathfrak R}(H)\ \ge\ 2\,\mathbb E_\sigma[A(\sigma)]-1.$$
A mean accuracy of $0.95$ gives a complexity of at least $0.90$, against a largest possible value of 1. A bound of the form $L_D\le L_S+2\hat{\mathfrak R}+\dots$ then says nothing.

The experiments have ten or a thousand classes and not two, and they report accuracy for a few draws of the labels and not its mean.
:::

### Decimation {kind=derive at=decimation-of-the-ising-chain}

Sum over one spin $s$ of the Ising chain whose neighbors are $a$ and $b$, and derive the new coupling. Check $\tanh J'=\tanh^2J$ at $J=1$. What does the sum prove that the correlation $t^2$ of spins two places apart does not?

::: answer
Only two factors contain $s$:
$$\sum_{s=\pm1}e^{Js(a+b)}=2\cosh\bigl(J(a+b)\bigr).$$
The neighbors are $\pm1$, so the result is $2\cosh2J$ when $a=b$ and $2$ when $a\ne b$. Any function of two spins that depends only on whether they agree can be written $A\,e^{J'ab}$. Matching the two cases gives $A\,e^{J'}=2\cosh2J$ and $A\,e^{-J'}=2$, so $e^{2J'}=\cosh2J$ and
$$\tanh J'=\frac{\cosh2J-1}{\cosh2J+1}=\tanh^2J.$$

At $J=1$: $\cosh2=3.762$, so $J'=\tfrac12\ln3.762=0.6625$, and $\tanh0.6625=0.580=0.7616^2$.

The new neighbors were two places apart, which gives $t'=t^2$ at once, provided one knows that the new chain has no other couplings. The sum is the proof that it has none.
:::

### The central limit theorem as a fixed point {kind=compute at=the-central-limit-theorem-as-a-fixed-point}

From the cumulant generating function, derive how the step $X'=(X_1+X_2)/\sqrt2$ acts on the cumulants, and find its fixed points. The exponential distribution with its mean subtracted has cumulants $\kappa_k=(k-1)!$. Compute its third and fourth cumulants after four steps. What does the argument need that the theorem does not?

::: answer
The cumulants are the coefficients of $\ln\mathbb E\,e^{sX}=\sum_{k\ge1}\kappa_ks^k/k!$. For independent quantities the generating functions add, so cumulants add. And $\ln\mathbb E\,e^{s(cX)}$ is the generating function of $X$ at $cs$, so $\kappa_k(cX)=c^k\kappa_k(X)$. Hence $\kappa_k'=2\cdot2^{-k/2}\kappa_k=2^{1-k/2}\kappa_k$. A fixed point has $\kappa_k=0$ for every $k\ne2$, which leaves $\kappa_2$ free: the centered Gaussians.

Here $\kappa_3=2$ and $\kappa_4=6$. After four steps $n=16$ and $\kappa_k=n^{1-k/2}\kappa_k(X)$, so $\kappa_3=2/4=0.5$ and $\kappa_4=6/16=0.375$.

The argument through cumulants needs all moments to exist. The theorem itself needs only a finite variance, and distributions without one flow to other fixed points, the stable laws, under a step with a different rescaling.
:::

### The interpolant of least displacement {kind=derive at=the-kernel-as-a-prior}

For the linearized network $f(x)=f_0(x)+\nabla_wf_0(x)\cdot\omega$, show that gradient descent from $\omega=0$ converges to the fit of least norm. Check the formula with one training point, two weights, $J=(3,4)$ and a residual target of 5, against the solution $(5/3,\,0)$. Under which prior is the change of the function a posterior mean?

::: answer
Gradient descent changes $\omega$ only by multiples of the rows of $J$, so $\omega$ stays in the row space of $J$. A vector in the row space is $J^\top\alpha$. It fits the data when $K\alpha=y-f_0(X)$, which for an invertible $K$ fixes $\alpha$. Any other solution differs by a vector $v$ with $Jv=0$, which is orthogonal to the row space, so its squared norm is larger by $\lVert v\rVert^2$. Hence
$$\omega_\infty=J^\top K^{-1}\bigl(y-f_0(X)\bigr),\qquad f_\infty(x)-f_0(x)=\Theta(x,X)\,K^{-1}\bigl(y-f_0(X)\bigr).$$

In the example $K=25$, $\alpha=0.2$ and $\omega_\infty=(0.6,\,0.8)$, of norm 1. The vector $(5/3,\,0)$ also fits, since $3\times5/3=5$, and its norm is $1.67$.

Put the prior $\omega\sim\mathcal N(0,I)$ on the displacement. Then $f-f_0$ is a Gaussian process with covariance $\Theta$, and its posterior mean given the residual targets, at zero noise, is the same expression. The argument is the page's own.
:::

### Three roles of the Gram matrix {kind=derive at=three-roles-of-the-gram-matrix}

From the Gram matrix $K=JJ^\top$, derive the Polyak–Łojasiewicz constant of the squared loss and the sharpness. A sample of $n=2$ has Gram eigenvalues 6 and 2. Give the constant, the two rates, the sharpness and the largest stable step.

::: answer
At any $w$ of any model $\nabla L=\frac1nJ^\top r$, with $r$ the residual, so
$$\tfrac12\lvert\nabla L\rvert^2=\frac{r^\top Kr}{2n^2}\ \ge\ \frac{\mu_n}{n}\cdot\frac{\lvert r\rvert^2}{2n}=\frac{\mu_n}{n}\,L,$$
with equality when $r$ is the bottom eigenvector of $K$. The constant is $\mu_n/n$, wherever $\mu_n$ is bounded below.

The Hessian is $\frac1nJ^\top J+\frac1n\sum_ar_a\nabla_w^2f(x_a)$. The second term vanishes when $f$ is affine in $w$, and in any model at a point where the residual is zero. $J^\top J$ and $JJ^\top$ have the same nonzero eigenvalues, so the nonzero eigenvalues of the Hessian are $\mu_j/n$, and the sharpness is $\mu_1/n$.

In the example the constant is $1$. The residual obeys $\dot r=-\frac1nKr$, so the rates are $3$ and $1$. The sharpness is $3$, and a step multiplies the displacement along the sharpest direction by $1-3\eta$, which shrinks it only for $\eta<2/3$.
:::

### The sum rule {kind=compute at=the-sum-rule}

Write the learnability of mode $i$ on a given sample, and derive the sum rule. A sample of three points has Gram eigenvalues 9, 3 and 1. With ridge $\delta=1$, compute the total learnability in two ways. At zero ridge, compute the estimate $\hat\kappa=1/\operatorname{tr}K^{-1}$ of the threshold and check it against its two bounds.

::: answer
Let the target be $\phi_i$, so that $y=\zeta_i$, the eigenfunction evaluated on the sample. The coefficient of $\phi_i$ in the fitted function is $\hat{\mathcal L}_i=\lambda_i\,\zeta_i^\top(K+\delta)^{-1}\zeta_i$. Since $K=\sum_i\lambda_i\zeta_i\zeta_i^\top$, summing over modes gives
$$\sum_i\hat{\mathcal L}_i=\operatorname{tr}\bigl[(K+\delta)^{-1}K\bigr]=n-\delta\operatorname{tr}(K+\delta)^{-1}.$$
Nothing was assumed about the features.

In the example $\sum_j\mu_j/(\mu_j+1)=0.9+0.75+0.5=2.15$, and $3-(0.1+0.25+0.5)=2.15$.

At zero ridge $\hat\kappa=1/(\tfrac19+\tfrac13+1)=0.69$, the harmonic mean of the Gram eigenvalues divided by $n$. A harmonic mean of $n$ positive numbers lies between the smallest and $n$ times the smallest, so $\mu_n/n\le\hat\kappa\le\mu_n$: here $0.33\le0.69\le1$. The left end is the PL constant, so the slowest rate of training and the threshold of learning are not one number.
:::

### One mode removed, one threshold {kind=derive at=one-mode-removed}

Take mode $i$ out of the Gram matrix and derive the exact form of its learnability. Which step toward a single threshold $\kappa$ is not proved? For the spectrum $\lambda_i=i^{-2}$ at zero ridge, replace the sum by an integral and find $\kappa$ in terms of $n$.

::: answer
Write $K=K_{-i}+\lambda_i\zeta_i\zeta_i^\top$ and $q_i=\zeta_i^\top(K_{-i}+\delta)^{-1}\zeta_i$. The Sherman–Morrison formula for a rank-one change gives $\zeta_i^\top(K+\delta)^{-1}\zeta_i=q_i/(1+\lambda_iq_i)$, so
$$\hat{\mathcal L}_i=\frac{\lambda_i}{\lambda_i+1/q_i}.$$
The form is exact. Each mode has its own threshold $1/q_i$, fixed by how the rest of the kernel looks from that mode.

The step that is not proved is that the thresholds are one number. If $\zeta_i$ behaves like a vector of independent Gaussian entries, independent of the other modes, then $q_i$ concentrates on $\operatorname{tr}(K_{-i}+\delta)^{-1}$, which hardly depends on $i$. Simon et al. argue this without proving it and call the results nonrigorous. Granting one threshold, the sum rule at zero ridge fixes it: $\sum_i\lambda_i/(\lambda_i+\kappa)=n$.

For $\lambda_i=i^{-2}$,
$$n\approx\int_0^\infty\frac{dx}{1+\kappa x^2}=\frac\pi2\,\kappa^{-1/2},\qquad\text{so}\qquad\kappa\approx\Bigl(\frac\pi2\Bigr)^2n^{-2}\approx2.5\,n^{-2}.$$
The threshold is the $n$-th eigenvalue times a constant.
:::

### The test error and its peak {kind=compute at=a-peak-in-the-number-of-samples-and-benign-overfitting}

The test error is $\mathcal E=\mathcal E_0B$, with $B=\sum_j(1-\mathcal L_j)^2v_j^2+\epsilon^2$ and $\mathcal E_0=n/(n-\sum_i\mathcal L_i^2)$. Which part is a bias and which a variance? For $M=200$ equal eigenvalues at zero ridge, with $\lvert v\rvert^2=1$ and $\epsilon^2=0.1$, compute the error at $n=100$, $180$, $300$ and $400$. Then estimate $\mathcal E_0-1$ for $k=10$ resolved modes, $n=1{,}000$ and a tail of effective rank $R_k=100{,}000$.

::: answer
$B$ itself is a bias: each mode is shrunk by its learnability. The rest, $(\mathcal E_0-1)B$, is a variance: the bias and the noise fed back through the modes that were fitted.

For $n<M$ every learnability is $n/M$, so $\mathcal E_0=M/(M-n)$ and $\mathcal E=(1-\tfrac nM)\lvert v\rvert^2+\tfrac{M}{M-n}\epsilon^2$. That is $0.5+0.2=0.7$ at $n=100$ and $0.1+1.0=1.1$ at $n=180$. For $n>M$ the threshold is zero, every learnability is 1, and $\mathcal E=\tfrac{n}{n-M}\epsilon^2$: $0.3$ at $n=300$ and $0.2$ at $n=400$. The error diverges at $n=M$ from both sides.

With the first $k$ modes resolved and the rest far below the threshold, the tail is the ridge, and
$$\mathcal E_0-1\approx\frac kn+\frac{n}{R_k},\qquad R_k=\frac{\bigl(\sum_{i>k}\lambda_i\bigr)^2}{\sum_{i>k}\lambda_i^2}.$$
Here that is $0.01+0.01=0.02$. Fitting noise is cheap when few modes are resolved and the tail has an effective rank much larger than $n$.
:::

### One Wilsonian step {kind=derive at=one-wilsonian-step}

Without the field theory, show why the modes above a cutoff act as noise in the labels. The noise variance is $0.1$, and the modes beyond the cutoff have eigenvalues that sum to $0.4$. What fraction of a mode with eigenvalue $0.01$ is learned from a mean of 100 samples in the formula of Howard et al.? When does that formula coincide with the learning-curve theory?

::: answer
Write the process as $f=f_<+f_>$. On the training inputs the part above the cutoff is a vector $g$, and under the prior it is Gaussian with covariance $\sum_{k>\text{cutoff}}\lambda_k\,\phi_k(x_a)\phi_k(x_b)$. Averaged over the draw of the inputs, $\phi_k(x_a)\phi_k(x_b)$ is $\delta_{ab}$, because the eigenfunctions are orthonormal and the inputs independent. Replace the covariance by its average, $\bigl(\sum_{k>\text{cutoff}}\lambda_k\bigr)I$. Then $g$ is white noise, independent of $f_<$, and the observations are observations of $f_<$ with noise variance $\sigma^2+\sum_{k>\text{cutoff}}\lambda_k$. Noise in the labels is a ridge.

Here the ridge becomes $0.1+0.4=0.5$, and the mode is learned in the fraction $0.01/(0.01+0.5/100)=2/3$.

The formula coincides with $n\kappa=\delta+\sum_i\lambda_i(1-\mathcal L_i)$ when the weights $1-\mathcal L_i$ are replaced by a step, 0 for each mode kept and 1 for each mode beyond the cutoff.
:::

### The divergence of the posterior from the prior {kind=compute at=the-divergence-of-the-posterior-from-the-prior}

For Gaussian-process regression with noise variance $\delta$, give the divergence of the posterior from the prior in terms of the Gram eigenvalues, and name its three terms. Evaluate it for $n=2$, Gram eigenvalues 3 and 1, $\delta=1$, and targets with components 2 and 1 along the two eigenvectors. What happens at zero ridge?

::: answer
$$D(\text{posterior}\,\Vert\,\text{prior})=\tfrac12\Bigl[\sum_{j=1}^n\ln\Bigl(1+\frac{\mu_j}{\delta}\Bigr)-\sum_i\hat{\mathcal L}_i+y^\top(K+\delta)^{-1}K(K+\delta)^{-1}y\Bigr].$$
The first term counts, on a logarithmic scale, the Gram eigenvalues that stand above the ridge. The second is the total learnability. The third is the squared norm of the fitted function in the kernel's function space.

In the example the first term is $\ln4+\ln2=2.08$. The second is $\tfrac34+\tfrac12=1.25$. The third is $\sum_jy_j^2\,\mu_j/(\mu_j+\delta)^2=4\times\tfrac3{16}+1\times\tfrac14=1$. So $D=\tfrac12(2.08-1.25+1)=0.91$ nats.

At zero ridge the divergence is infinite, since $\ln(1+\mu_j/\delta)\to\infty$. A predictor that interpolates has no finite divergence from the prior, and a bound of this family then needs a posterior with some width.
:::

### The edge of stability from a cubic term {kind=derive at=the-edge-of-stability}

Let $x$ be the displacement along the top eigenvector of the Hessian, and $y=S-2/\eta$ the excess of the sharpness over the threshold. Derive the two-variable map of Damian, Nichani and Lee. With $\alpha=0.02$ and $\beta=4$, find the size of the oscillation at the fixed point of its continuous-time form. By how much does the average of the loss then exceed the loss at the averaged weights when $\eta=0.5$?

::: answer
Along the top eigenvector the loss is a parabola of curvature $S$, so a step multiplies the displacement by $1-\eta S=-(1+\eta y)$:
$$x_{t+1}\approx-(1+\eta y_t)\,x_t.$$
The sharpness changes for two reasons. The motion along the valley changes it at the rate $\alpha=-\nabla L\cdot\nabla S$ per unit of step size, and $\alpha>0$ is progressive sharpening. The loss also contains the term $\tfrac12S(w)x^2$, whose gradient with respect to the position is $\tfrac12x^2\nabla S$, so a gradient step lowers $S$ by $\eta\tfrac12x^2\lvert\nabla S\rvert^2$. With $\beta=\lvert\nabla S\rvert^2$,
$$y_{t+1}\approx y_t+\eta\Bigl(\alpha-\frac\beta2x_t^2\Bigr).$$

In continuous time, with $X=\lvert x\rvert$, the pair becomes $X'=XY$, $Y'=\alpha-\tfrac\beta2X^2$, with the fixed point $Y=0$, $X=\sqrt{2\alpha/\beta}$. Here $X=\sqrt{0.04/4}=0.1$.

The central flow has an oscillation of variance $\sigma^2=2\alpha/\beta=0.01$, the square of the fixed point. The average of the loss exceeds the loss at the averaged weights by $\sigma^2/\eta=0.02$, the oscillation's own contribution $\tfrac12S\sigma^2$ at $S=2/\eta$. The source marks the mechanism as a heuristic.
:::

### Flows in depth {kind=compute at=the-correlation-map-of-a-random-tanh-network}

On the critical line of a tanh network, what decides the approach of the correlation to 1? For bias variance $0.05$ the page finds the coefficient $a=0.324$: estimate $1-c$ after 100 layers. For a ReLU network with $\sigma_w^2=1.6$ and $\sigma_b^2=0.1$, find the multiplier of the variance map and the variance it contracts to. At the critical point of ReLU, estimate the angle between two inputs after 100 layers.

::: answer
Near $c=1$, with $\varepsilon=1-c$, the map is $\varepsilon'=\chi_1\varepsilon+\dots$ On the critical line $\chi_1=1$, so the linear term does nothing and the next term decides: $\varepsilon'=\varepsilon-\tfrac a2\varepsilon^2+\dots$, whose solution is $\varepsilon_\ell\approx2/(a\,\ell)$. The approach is a power law. After 100 layers $1-c\approx2/32.4=0.062$. That step is the page's own.

For ReLU the Gaussian integral is exact and linear, so $q'=\tfrac12\sigma_w^2\,q+\sigma_b^2$ with multiplier $\chi=\sigma_w^2/2$. At $\sigma_w^2=1.6$ the multiplier is $0.8$, and the variance contracts to $\sigma_b^2/(1-\chi)=0.5$.

At $\sigma_w^2=2$ and $\sigma_b^2=0$ every $q$ is a fixed point, which is the critical initialization. There the angle obeys $\psi'=\psi-\psi^2/(3\pi)+\dots$ for small angles, so $\psi_\ell\approx3\pi/\ell$: about $0.094$ radians, or $5.4$ degrees, after 100 layers.
:::

### The four-point function {kind=derive at=the-four-point-function-of-a-deep-linear-network}

For a deep linear network with Gaussian weights of variance $C_W/N$, derive the recursion for the fourth moments from one fact about a layer given the layer before. Evaluate the excess over the Gaussian value at width 50 and depth 26, against the estimates $2(\ell-1)/N$ and $e^{2r}-1$. Where does the factor come from?

::: answer
The fact: given $z^{(\ell)}$, the vector $z^{(\ell+1)}$ is Gaussian with independent components of variance $C_W\lvert z^{(\ell)}\rvert^2/N$. By symmetry the fourth moments of a layer are $(\delta_{ij}\delta_{kl}+\delta_{ik}\delta_{jl}+\delta_{il}\delta_{jk})\,G_4$, so $\mathbb E[z_i^4]=3G_4$ and $\mathbb E[z_i^2z_j^2]=G_4$ for $i\ne j$. A Gaussian of variance $s$ has fourth moment $3s^2$, so $3\,G_4^{(\ell+1)}=3\,C_W^2\,\mathbb E\bigl[\lvert z^{(\ell)}\rvert^4\bigr]/N^2$, and $\mathbb E\bigl[\lvert z\rvert^4\bigr]=3N\,G_4+N(N-1)\,G_4=N(N+2)\,G_4$. Hence
$$G_4^{(\ell+1)}=C_W^2\Bigl(1+\frac2N\Bigr)G_4^{(\ell)},\qquad G_2^{(\ell+1)}=C_W\,G_2^{(\ell)}.$$
The first layer acts on a fixed input and is exactly Gaussian, so $G_4^{(\ell)}/(G_2^{(\ell)})^2-1=(1+\tfrac2N)^{\ell-1}-1$.

At $N=50$ and $\ell=26$ the excess is $1.04^{25}-1=1.67$, against $2(\ell-1)/N=1.0$ and $e^{2r}-1=e^{1.04}-1=1.83$ with $r=26/50$.

The squared norm of a layer of $N$ Gaussians fluctuates by a relative amount of order $1/\sqrt N$, each layer multiplies the next layer's scale by that fluctuating norm, and the fluctuations compound.
:::

### Two formulas behind three thresholds {kind=state at=a-teacher-that-squares}

Two formulas of Barbier et al. stand behind the thresholds $1/2$, $1$ and $1.128$ of phase retrieval. What does each give? How are the two related, and how is each threshold read off them?

::: answer
The first is the limit of the free entropy, the logarithm of the posterior's normalizing constant per weight:
$$\frac1n\ln\mathcal Z\ \to\ \sup_{q\in[0,\rho]}\ \inf_{r\ge0}\ f_{\rm RS}(q,r).$$
The maximizer $q^*$ is the overlap between the teacher and a sample from the posterior, and the best possible errors follow from it.

The second is the state evolution of message passing, a recursion that tracks the overlap between the teacher and the algorithm's estimate after $t$ steps.

The fixed points of the recursion are the critical points of $f_{\rm RS}$, so message passing is optimal when it converges to the maximizer and suboptimal otherwise. Below $1/2$ the fixed point $q=0$ of the recursion is stable. From 1 on, the maximizer is $q^*=\rho$. Above $1.128$ the recursion reaches $q=\rho$.

The theorem for the first formula needs Gaussian noise of positive variance in the labels, and the authors evaluate the formulas numerically without noise.
:::

### What a fixed kernel sees of the teacher {kind=derive at=what-a-fixed-kernel-sees-of-the-teacher}

Show that on the sphere $\lVert x\rVert^2=d$ the teacher $(w^*\cdot x)^2$ has a mean, a part of degree exactly 2, and nothing of degree 1. For $d=100$ give the dimensions of the spaces of degree 1 and of degree 2. What follows for a kernel that depends on $x\cdot x'$ alone, when $n$ is proportional to $d$?

::: answer
On the sphere
$$(w^*\cdot x)^2=1+\Bigl((w^*\cdot x)^2-\frac{\lVert x\rVert^2}{d}\Bigr).$$
The bracket is a homogeneous polynomial of degree 2, and its Laplacian is $2\lVert w^*\rVert^2-2=0$. A homogeneous harmonic polynomial restricts to the sphere as a spherical harmonic of its degree, so the bracket is orthogonal, under the uniform distribution, to the constants and to every linear function.

The space of degree 1 has dimension $d=100$, and the space of degree 2 has dimension $d(d+1)/2-1=5{,}049$.

Such a kernel has the spherical harmonics for eigenfunctions, one eigenvalue for each degree. By the theorem of Ghorbani et al., with $n\le d^{2-\delta}$ samples its test error is at least the squared norm of the part of the target above degree 1, which for this teacher is the bracket. So with $n$ proportional to $d$ it predicts no better than the mean label. The argument is the page's own, and the theorem is stated for inputs uniform on the sphere.
:::

### Where the cells come from {kind=compute at=rules-and-facts}

A kernel $K(x\cdot x'/d)$ enters the rules-and-facts model through $\mu_1^2=K'(0)$ and $\mu_\star^2=K(1)-K(0)-K'(0)$. Compute the angle $\gamma=\arctan(\mu_1/\mu_\star)$ for $K(t)=e^t$. At its best ridge a kernel recalls every fact exactly when its angle is at most
$$\gamma^{\rm opt}(\varepsilon)=\arctan\Bigl[\Bigl(\frac{\pi}{2(1-\varepsilon)^2}-1\Bigr)^{-1/2}\Bigr].$$
Evaluate it at $\varepsilon=0.02$ and at $\varepsilon=0.5$, and say what this kernel does in each case. Where do the cells come from?

::: answer
$\mu_1^2=1$ and $\mu_\star^2=e-2=0.718$, so $\gamma=\arctan(1/0.848)\approx49.7^\circ$.

$\gamma^{\rm opt}(0.02)=\arctan(0.636^{-1/2})\approx51.4^\circ$ and $\gamma^{\rm opt}(0.5)=\arctan(5.283^{-1/2})\approx23.5^\circ$. With one label in fifty a fact, the kernel's angle is below the best one: it keeps the facts, and its error on the rule is higher than it need be. With half the labels facts its angle is above the best one: the best ridge is positive and some facts are lost. The formulas are transcribed from the paper.

For Gaussian inputs and $n$ proportional to $d$, the off-diagonal arguments $x_a\cdot x_b/d$ are of order $1/\sqrt d$ and the diagonal ones are close to 1. Expanding $K$ to first order off the diagonal, the Gram matrix is that of a linear kernel of strength $\mu_1^2$, plus a constant, plus $\mu_\star^2$ times the identity. The identity term is a feature that is nonzero at one training point and nowhere else, whose coefficient can be set to fit that point's label at no cost to any other prediction. Those features are the cells. The reading is the page's own.
:::

### Weight decay on the factors {kind=derive at=weight-decay-on-the-factors}

Prove that the nuclear norm of $M$ is the least value of $\tfrac12(\lVert A\rVert_F^2+\lVert B\rVert_F^2)$ over factorizations $M=A^\top B$, and check the claim on $M=\operatorname{diag}(4,1)$ with the balanced factors and with $A=M$, $B=I$. Then observe a symmetric matrix with eigenvalues $3$, $1$ and $0.2$ directly, and apply a penalty $\lambda\operatorname{tr}S$ with $S\succeq0$, and a penalty $\tfrac\lambda2\lVert S\rVert_F^2$, at $\lambda=0.5$.

::: answer
The nuclear norm is dual to the operator norm: $\lVert M\rVert_*=\max_{\lVert C\rVert_{\rm op}\le1}\operatorname{tr}(C^\top M)$. For any factorization and any such $C$,
$$\operatorname{tr}(C^\top A^\top B)=\langle AC,B\rangle\le\lVert AC\rVert_F\,\lVert B\rVert_F\le\lVert A\rVert_F\,\lVert B\rVert_F\le\tfrac12\bigl(\lVert A\rVert_F^2+\lVert B\rVert_F^2\bigr),$$
so the nuclear norm is at most the right side. For equality take the singular value decomposition $M=U\Sigma V^\top$ and the factors $A=\Sigma^{1/2}U^\top$, $B=\Sigma^{1/2}V^\top$, each with squared norm $\operatorname{tr}\Sigma$.

For $\operatorname{diag}(4,1)$ the nuclear norm is 5. The balanced factors $A=B=\operatorname{diag}(2,1)$ give $\tfrac12(5+5)=5$. The factors $A=M$, $B=I$ give $\tfrac12(17+2)=9.5$.

Minimizing $\tfrac12\lVert S-A\rVert_F^2$ plus either penalty is done one eigenvalue at a time. The trace penalty gives $s_i=\max(a_i-\lambda,0)$: $2.5$, $0.5$ and $0$. It charges $\lambda$ for each unit of eigenvalue, and an eigenvalue below $\lambda$ is not worth its price. The other gives $s_i=a_i/(1+\lambda)$: $2$, $0.67$ and $0.13$. It keeps the same fraction of every eigenvalue and sets none to zero.
:::

### A spike in noise {kind=compute at=a-spike-in-noise}

A signal $s\,vv^\top$ of rank one is added to noise $\delta Z$ whose eigenvalues fill $[-2\delta,2\delta]$. Where does the largest eigenvalue sit, and how much does its eigenvector overlap $v$? Evaluate both at $\delta=0.5$ for $s=0.8$ and for $s=0.4$. Joined with the recipe $\eta\,\operatorname{ReLU}(S_0+\delta Z-\epsilon I)$ for the learned weights, when has the student learned an eigenvalue of the teacher?

::: answer
For $s>\delta$ the largest eigenvalue converges to $s+\delta^2/s$ and the squared overlap to $1-\delta^2/s^2$. For $s\le\delta$ they converge to $2\delta$ and $0$.

At $s=0.8$ the eigenvalue is $0.8+0.25/0.8=1.11$, above the edge of the bulk at $1$, and the squared overlap is $1-0.25/0.64=0.61$. At $s=0.4$ the spike is weaker than the noise and leaves no trace: the top eigenvalue sits at the edge, $1.0$, and its eigenvector is unrelated to $v$.

The spike must exceed $\delta$, and its outlier must clear the threshold, $s+\delta^2/s>\epsilon$. The learned value is then $\eta\,(s+\delta^2/s-\epsilon)$, in a direction whose squared overlap with the teacher's is $1-\delta^2/s^2$. The joining is the page's own.
:::

### The width as a cut in rank {kind=compute at=the-width-as-a-cut-in-rank}

The teacher's eigenvalues are proportional to $i^{-\gamma}$, and the student has $p$ hidden units. Estimate the best error of rank $p$, and evaluate it at $\gamma=1$ and $p=20$. Which width balances that error against $\Delta\,pd/n$, and what rate results?

::: answer
The matrix of rank $p$ nearest to the teacher's in Frobenius norm keeps the $p$ largest eigenvalues and their directions, and the squared distance is the tail
$$\sum_{i>p}i^{-2\gamma}\ \approx\ \int_p^\infty x^{-2\gamma}\,dx=\frac{p^{\,1-2\gamma}}{2\gamma-1}.$$
At $\gamma=1$ and $p=20$ the estimate is $1/20=0.05$, and the sum itself is $0.049$.

The two terms balance at $p^{2\gamma}\sim n/d$, the best width. The error there is of order $(n/d)^{-1+1/(2\gamma)}$ up to the noise factor, which is the rate at the best weight decay. The balancing is the page's own arithmetic.
:::

### Ours, transcribed, cited {kind=limits}

Which arguments does the page call its own? Which results does it transcribe or cite without rederiving them? Which step is not proved in the theory of learnability, and which in the account of the edge of stability?

::: answer
- *Its own.* The argument from random labels to the Rademacher complexity, the interpolant of least displacement, the comparison of early stopping with a ridge, the estimate of a resolved head and a long tail, the Wilsonian step without the field theory, the power law at criticality, the derivation of the four-point recursion, the application of the theorem of Ghorbani et al. to the teacher that squares, the reading of the cells, and the joining of the spike with the recipe for the learned weights.
- *Not rederived.* The constancy of the kernel is a sketch of the argument of Lee et al., whose estimates the page did not check. The thresholds of phase retrieval are quoted. The formulas of the rules-and-facts model are transcribed from a paper that derives them by the replica method. The spike in noise and El Karoui's expansion of a kernel matrix are cited from memory and were checked by simulation.
- *Not proved.* That the thresholds of all modes are one number. At the edge of stability the coupling of gradient descent to a constrained trajectory is a theorem that is local and assumes progressive sharpening. The central flow is derived by informal averaging and checked against experiments on small networks.
:::
