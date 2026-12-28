---
title: "How Far the Data Reaches: The Mathematics"
subtitle: "Derivations for the essay: two bounds by Hoeffding's inequality, two renormalization maps worked by hand, the tangent kernel and its three roles, learnability and its conservation law, one Wilsonian step for a Gaussian process, the divergence that joins a bound to a spectrum, the edge of stability from a cubic term, the flows in depth of random networks, and a teacher's matrix recovered under a penalty on its spectrum"
author: "Łukasz Stafiniak and Claude (Anthropic)"
date: 2026-11-30
header-includes:
  - |
    <style>
    .katex-display { overflow-x: auto; overflow-y: hidden; padding: 0.3em 0; }
    .katex-display > .katex { width: max-content; min-width: 100%; }
    article table { display: block; max-width: 100%; overflow-x: auto; }
    </style>
---

*This page accompanies [How Far the Data Reaches](https://lukstafi.github.io/notes/how-far-the-data-reaches.html) and follows its order. It derives what the essay states. Where a derivation follows a paper, the paper and the equation are named. Where it is ours, the page says so. The PAC-Bayes bound, Laplace's method, the cavity method on graphs and the overdamped limit are on the [mathematics page of The Demon Is a Learner](https://lukstafi.github.io/notes/the-demon-is-a-learner-mathematics.html) and are not repeated.*

Notation. A sample has $n$ inputs $x_1,\dots,x_n$ with targets $y\in\mathbb R^n$. The inputs taken together are $X$, so $f(X)\in\mathbb R^n$ is the vector of outputs on the sample and $k(x,X)$ is the row of kernel values $k(x,x_a)$. A model $f(x;w)$ has parameters $w\in\mathbb R^p$. The loss is $L(w)=\frac1{2n}\sum_a(f(x_a)-y_a)^2$ unless another is named. The Jacobian $J\in\mathbb R^{n\times p}$ has entries $\partial f(x_a)/\partial w_\alpha$, and $K=JJ^\top$ is the Gram matrix of the tangent kernel on the sample, with eigenvalues $\mu_1\ge\dots\ge\mu_n$. Over the distribution of inputs the kernel has eigenfunctions $\phi_i$, orthonormal under that distribution, with eigenvalues $\lambda_1\ge\lambda_2\ge\dots$. The ridge is $\delta$, in the convention where the prediction is $k(x,X)(K+\delta)^{-1}y$. The step size is $\eta$. The width of a network's hidden layers is $N$ and its depth is $L$. On this page "the essay" means *How Far the Data Reaches*. The figures and the numbers quoted from our own checks come from `scripts/figures/how_far_the_data_reaches.py`, and the earlier checks they repeat are in `scripts/dl_theory_checks/`.

## 1. The count and the order

**A bound for one hypothesis.** Let the loss of a hypothesis $h$ on an example lie in $[0,1]$. Write $L_D(h)$ for its mean over the distribution and $L_S(h)$ for its mean over a sample $S$ of $n$ independent examples. [Hoeffding's inequality](https://en.wikipedia.org/wiki/Hoeffding%27s_inequality) bounds how far a mean of independent bounded quantities falls below its expectation. If $X_1,\dots,X_n$ are independent with values in $[0,1]$ and $\bar X$ is their mean, then for every $t>0$
$$\Pr\bigl[\mathbb E\bar X-\bar X\ge t\bigr]\le e^{-2nt^2},$$
and the same bound holds for $\bar X-\mathbb E\bar X$. For a hypothesis fixed before the sample is drawn, its losses on the $n$ examples are such quantities, with mean $L_S(h)$ and expectation $L_D(h)$. So
$$\Pr\bigl[L_D(h)-L_S(h)>t\bigr]\le e^{-2nt^2}.$$

**A weighted union.** Let the class be countable, and give each hypothesis a weight $w(h)\ge0$ with $\sum_hw(h)\le1$, chosen before the sample. Allow hypothesis $h$ a failure probability $w(h)\,\delta$, which fixes its own deviation $t(h)$ by $e^{-2nt(h)^2}=w(h)\delta$. The failure probabilities sum to at most $\delta$. So with probability at least $1-\delta$, for every $h$ at once,
$$L_D(h)\le L_S(h)+\sqrt{\frac{\ln\frac1{w(h)}+\ln\frac1\delta}{2n}}.$$
A finite class of size $M$ with equal weights gives the textbook bound with $\ln M$. A prefix-free description language gives weights $w(h)=2^{-|h|}$, which sum to at most 1 by Kraft's inequality, and $\ln\frac1{w(h)}=|h|\ln2\le|h|$. That is Theorem 7.7 of Shalev-Shwartz and Ben-David, whose two-sided form has $\ln(2/\delta)$. With $|h|$ replaced by the prefix-free Kolmogorov complexity of $h$ it is the bound A. G. Wilson uses ([arXiv:2503.02113](https://arxiv.org/abs/2503.02113), equation 2). The whole proof is a budget of failure probability spent unevenly, and the order over hypotheses is the spending plan.

**Random labels and the Rademacher complexity.** This argument is ours. Zhang et al. state its conclusion as an expectation. For a class $H$ of functions with values $\pm1$, the empirical Rademacher complexity on inputs $x_1,\dots,x_n$ is
$$\hat{\mathfrak R}(H)=\mathbb E_\sigma\,\sup_{h\in H}\frac1n\sum_{a=1}^n\sigma_a\,h(x_a),$$
with $\sigma_a$ independent uniform signs. Take the signs as labels. If training on the labels $\sigma$ returns a hypothesis of the class that classifies a fraction $A(\sigma)$ of the points correctly, then for that $\sigma$ the supremum is at least $A-(1-A)=2A-1$. Averaging over $\sigma$,
$$\hat{\mathfrak R}(H)\ \ge\ 2\,\mathbb E_\sigma[A(\sigma)]-1.$$
A training accuracy of 0.99 on random binary labels gives a complexity of at least 0.98, against a largest possible value of 1. A bound of the form $L_D\le L_S+2\hat{\mathfrak R}+\dots$ then says nothing. Two gaps separate this from the experiment. The experiments of Zhang et al. have ten or a thousand classes and not two, and they report accuracy for a few draws of the labels and not its mean.

**Margins and spectral norms.** The margin of a classifier on an example is the amount by which its output for the correct class exceeds its largest output for any other class. A margin bound replaces the training error by the fraction of training examples whose margin is below some $\gamma$, and pays for it with a term that measures how fast the function can change on the scale of $\gamma$. For a network with weight matrices $W_1,\dots,W_d$ that term is built from two norms. The *spectral norm* of a matrix is its largest singular value, which is the largest factor by which it can stretch a vector:
$$\lVert W\rVert_2=\max_{x\ne0}\frac{\lvert Wx\rvert}{\lvert x\rvert}.$$
If the activation function does not stretch its argument, as ReLU and tanh do not, a change in the network's input changes its output by at most $\prod_i\lVert W_i\rVert_2$ times as much. The product of the spectral norms bounds how steep the network can be. The *Frobenius norm* $\lVert W\rVert_F$ is the root of the sum of the squared entries, which equals the root of the sum of the squared singular values, so the ratio $\lVert W\rVert_F^2/\lVert W\rVert_2^2$ lies between 1 and the rank of $W$.

The spectrally normalized margin bound of Bartlett, Foster and Telgarsky (2017), as Jiang et al. restate it ([arXiv:1912.02178](https://arxiv.org/abs/1912.02178), their Theorem 3 and equation 26), has the main term
$$\frac1{\gamma^2}\ \prod_{i=1}^d\lVert W_i\rVert_2^2\ \sum_{j=1}^d\frac{\lVert W_j\rVert_F^2}{\lVert W_j\rVert_2^2},$$
which enters the bound divided by the number of examples, under a square root. The theorem measures the Frobenius norm as a distance from reference matrices such as the initial weights, and the measure in their tables takes the reference to be zero. Their $\gamma$ is the tenth percentile of the margins on the training set. We read the restatement and not the original paper. Across their trained networks the rank correlation with the generalization gap is $-0.537$ for this measure, $-0.251$ for the VC dimension, and $+0.124$ for the inverse margin alone (their Tables 1 and 2). A measure that should be small for networks that generalize is larger for them.

**Two priors, two bounds.** The non-vacuous bounds of Lotfi et al. (2022) differ by a large factor according to the prior. On CIFAR-10 the bound on error is 58.2 percent with a prior chosen without the data and 16.6 percent with a prior that depends on part of the data (their Table 2).

## 2. Decimation of the Ising chain

Spins $s_i=\pm1$ on a line have probability proportional to $\exp\bigl(J\sum_is_is_{i+1}\bigr)$. Sum over one spin $s$ whose neighbors are $a$ and $b$. Only two factors contain it:
$$\sum_{s=\pm1}e^{Js(a+b)}=2\cosh\bigl(J(a+b)\bigr).$$
The neighbors are $\pm1$, so $a+b$ is $\pm2$ when they agree and $0$ when they differ. Since $\cosh$ is even and $\cosh0=1$, the result takes two values: $2\cosh2J$ when $a=b$, and $2$ when $a\ne b$. Any function of two spins that depends only on whether they agree can be written $A\,e^{J'ab}$. Matching the two cases,
$$A\,e^{J'}=2\cosh2J,\qquad A\,e^{-J'}=2,\qquad\text{so}\qquad e^{2J'}=\cosh2J.$$
Summing out every second spin therefore leaves a chain of the same form on the remaining spins, with coupling $J'$ and a constant factor $A$ per removed spin, which does not affect probabilities. In terms of $t=\tanh J$,
$$\tanh J'=\frac{e^{2J'}-1}{e^{2J'}+1}=\frac{\cosh2J-1}{\cosh2J+1}=\tanh^2J.$$

The correlation between two spins of an open chain $r$ places apart is $t^r$. To see it, expand each factor as $e^{Jss'}=\cosh J\,(1+t\,ss')$ and sum over the spins: only the product of the bonds between the two spins survives. The new neighbors were two places apart, which gives $t'=t^2$ at once, provided one knows that the new chain has no other couplings. The sum above is the proof that it has none. In two dimensions the same sum produces couplings between next-nearest neighbors and among four spins, and the step no longer closes on one parameter.

The correlation length $\xi$, defined by $t^r=e^{-r/\xi}$, is $\xi=-1/\ln t$. One step halves it when it is measured in the new spacing: $\xi'=-1/\ln t^2=\xi/2$. Near $t=1$, with $t=1-\varepsilon$, the map is $\varepsilon'=2\varepsilon-\varepsilon^2$, so the linearized map has eigenvalue 2 and $\xi\approx1/\varepsilon$. The number of steps needed to bring $\varepsilon$ to order one is $\log_2(1/\varepsilon)=\log_2\xi$.

## 3. The central limit theorem as a fixed point

The cumulants $\kappa_k$ of a random quantity $X$ are the coefficients of its cumulant generating function, $\ln\mathbb E\,e^{sX}=\sum_{k\ge1}\kappa_ks^k/k!$. Two properties follow from the definition. For independent $X_1,X_2$ the generating functions add, so cumulants add. And $\ln\mathbb E\,e^{s(cX)}$ is the generating function of $X$ at $cs$, so $\kappa_k(cX)=c^k\kappa_k(X)$. For the step $X'=(X_1+X_2)/\sqrt2$ with independent copies,
$$\kappa_k'=2\cdot2^{-k/2}\,\kappa_k=2^{1-k/2}\,\kappa_k.$$
The step is linear on the space of cumulant sequences and diagonal in these coordinates, with eigenvalues $\sqrt2,\ 1,\ 1/\sqrt2,\ 1/2,\dots$ for $k=1,2,3,4,\dots$ A fixed point has $\kappa_k=0$ for every $k$ with eigenvalue different from 1, which leaves $\kappa_2$ free: the centered Gaussians. One direction is relevant, one marginal, the rest irrelevant.

After $j$ steps the quantity is $n^{-1/2}\sum_{a=1}^nX_a$ with $n=2^j$, and $\kappa_k=n^{1-k/2}\kappa_k(X)$. The skewness falls as $n^{-1/2}$ and the fourth cumulant as $n^{-1}$. The rate $n^{-1/2}$ is that of the Berry–Esseen theorem, which bounds the distance to the Gaussian by the third absolute moment over $\sqrt n$.

The figure in the essay uses the exponential distribution with its mean subtracted, whose cumulants are $\kappa_k=(k-1)!$, so $\kappa_3=2$ and $\kappa_4=6$. A sum of $n$ such variables has a gamma distribution, which gives the densities exactly.

Two remarks on scope. The argument through cumulants needs all moments to exist. The theorem itself needs only a finite variance, and distributions without one flow to other fixed points, the stable laws, under a step with a different rescaling. And if the mean is not zero it grows as $\sqrt2$ per step and the flow leaves every fixed point. Centering the variable is the tuning of the relevant parameter.

## 4. A network that is a kernel

### 4.1 The tangent kernel and its dynamics

Under gradient flow $\dot w=-\nabla_wL$ with $\nabla_wL=\frac1nJ^\top r$ and residual $r=f(X)-y$, the output at any input $x$ moves by the chain rule:
$$\frac{d}{dt}f(x)=\nabla_wf(x)\cdot\dot w=-\frac1n\sum_a\Theta(x,x_a)\,r_a,\qquad\Theta(x,x')=\nabla_wf(x)\cdot\nabla_wf(x').$$
On the training inputs, $\dot r=-\frac1nKr$. No approximation has been made. The equation is closed only if $\Theta$ does not depend on $w$. The factor $1/n$ comes from the mean in the loss and is the normalization of Jacot, Gabriel and Hongler ([arXiv:1806.07572](https://arxiv.org/abs/1806.07572), §5). Lee et al. ([arXiv:1902.06720](https://arxiv.org/abs/1902.06720)) and Liu, Zhu and Belkin use the summed loss, and their rates have no $1/n$.

If $J$ is constant, then $f$ is affine in $w$: $f(x;w)=f(x;w_0)+\nabla_wf(x;w_0)\cdot(w-w_0)$. In the eigenbasis of $K$, with $r=\sum_jr_ju_j$,
$$r_j(t)=e^{-\mu_jt/n}\,r_j(0).$$

### 4.2 Why the kernel stays constant

This is a sketch of the argument of Lee et al. (their Theorem G.1 and Lemma 1), in the summed-loss normalization they use. We read the statements and the structure of the proof and did not check its estimates. Scale the Jacobian so that the Gram matrix $\hat\Theta=\frac1NJJ^\top$ has entries of order one at width $N$. Three facts carry the proof.

1. *The Jacobian is bounded and Lipschitz near the initialization.* With high probability over the initial weights, $\frac1{\sqrt N}\lVert J(w)\rVert_F\le C$ and $\frac1{\sqrt N}\lVert J(w)-J(\tilde w)\rVert_F\le C\lVert w-\tilde w\rVert_2$ for all $w,\tilde w$ in a ball around $w_0$ whose radius is of order $N^{-1/2}$ in their parametrization. This is their Lemma 1, and it needs an activation whose derivative is bounded and Lipschitz.
2. *While the kernel is close to its initial value, the residual decays geometrically.* The limiting kernel has a smallest eigenvalue $\lambda_{\min}>0$ on the training set. If $\hat\Theta_t$ stays close enough to it, each step of gradient descent with rate $\eta_0/N$ contracts the residual by a factor $1-\eta_0\lambda_{\min}/3$.
3. *A geometric decay makes the path short.* Each step moves the weights by $\frac{\eta_0}N\lVert J^\top r\rVert\le\frac{\eta_0C}{\sqrt N}\lVert r\rVert$. Summing the geometric series, the total distance traveled is at most $\frac{3CR_0}{\lambda_{\min}}N^{-1/2}$, where $R_0$ bounds the initial residual.

The three close a circle. By fact 1, a displacement of that size changes the kernel by at most
$$\lVert\hat\Theta_t-\hat\Theta_0\rVert_F\le\frac1N\bigl(\lVert J_t\rVert+\lVert J_0\rVert\bigr)\lVert J_t-J_0\rVert\le2C^2\lVert w_t-w_0\rVert\le\frac{6C^3R_0}{\lambda_{\min}}\,N^{-1/2},$$
which is their bound. For large $N$ that is small enough to keep fact 2 in force, and an induction over the steps makes the argument rigorous. The picture behind it: every weight moves by an amount that vanishes with the width, the function still changes by order one because there are many weights, and the Jacobian, which depends on each weight smoothly, hardly changes.

The conditions are those the essay lists. Squared loss, a learning rate below $2/(\lambda_{\min}+\lambda_{\max})$ for the limiting kernel, a positive $\lambda_{\min}$, and a smooth activation. Jacot et al. prove positive definiteness for inputs on a sphere, a non-polynomial activation and at least two layers. Their own constancy theorem takes the widths to infinity one after another and covers a bounded time. ReLU is outside both theorems, and both groups use it in their experiments.

### 4.3 The kernel as a prior

**Ridge regression and the posterior mean.** Let $f$ be a Gaussian process with mean zero and covariance $k$, observed as $y_a=f(x_a)+\xi_a$ with independent noise of variance $\sigma^2$. The vector $(f(x),y)$ is jointly Gaussian with $\operatorname{Cov}(f(x),y)=k(x,X)$ and $\operatorname{Cov}(y)=K+\sigma^2I$, so
$$\mathbb E[f(x)\mid y]=k(x,X)\,(K+\sigma^2I)^{-1}y.$$
Kernel ridge regression minimizes $\sum_a(g(x_a)-y_a)^2+\delta\lVert g\rVert_k^2$ over the kernel's function space. The second term is the penalty, or regularizer: of two functions that fit the sample equally well, the one of smaller norm is chosen. The norm is written out under "The price of a function" below. The minimizer is a combination $\sum_a\alpha_a\,k(\cdot,x_a)$ of the kernel at the training points. For such a function the objective is $\lVert K\alpha-y\rVert^2+\delta\,\alpha^\top K\alpha$, which is least at $\alpha=(K+\delta I)^{-1}y$, so the solution is $k(x,X)(K+\delta I)^{-1}y$. The two agree when $\delta=\sigma^2$. Kanagawa et al. ([arXiv:1807.02582](https://arxiv.org/abs/1807.02582), Proposition 3.6) average the squared errors in the objective, which divides the data term by $n$. Their condition is then $\sigma^2=n\lambda$ for their ridge $\lambda$, the same statement with $\delta=n\lambda$.

**The interpolant of least displacement.** This argument is ours and is linear algebra. Take the linearized network, $f(x)=f_0(x)+\nabla_wf_0(x)\cdot\omega$ with $\omega=w-w_0$. Gradient descent from $\omega=0$ changes $\omega$ only by multiples of the rows of $J$, so $\omega$ stays in the row space of $J$. A vector in the row space is $J^\top\alpha$ for some $\alpha\in\mathbb R^n$. It fits the data when $JJ^\top\alpha=K\alpha=y-f_0(X)$, and for an invertible $K$ that fixes $\alpha=K^{-1}(y-f_0(X))$. Any other solution of $J\omega=y-f_0(X)$ differs from this one by a vector $v$ with $Jv=0$. Such a $v$ is orthogonal to the row space, so the squared norm of the other solution is larger by $\lVert v\rVert^2$. Among the solutions, then, exactly one lies in the row space, and it is the one of least norm:
$$\omega_\infty=J^\top K^{-1}\bigl(y-f_0(X)\bigr),\qquad f_\infty(x)-f_0(x)=\Theta(x,X)\,K^{-1}\bigl(y-f_0(X)\bigr).$$
The second formula is the first put into the linearized network, since $\nabla_wf_0(x)\cdot J^\top$ is the row $\Theta(x,X)$. Now put the prior $\omega\sim\mathcal N(0,I)$ on the displacement. Then $f-f_0$ is a Gaussian process with covariance $\nabla_wf_0(x)\cdot\nabla_wf_0(x')=\Theta(x,x')$, and by the formula above with $\sigma^2=0$ its posterior mean given the residual targets is the same expression. The change that training makes to the function is the posterior mean under the tangent kernel. Lee et al. give $\omega_\infty$ (their equation 8), and Jacot et al. state the reading as a posterior mean for the limit (their §5).

A single trained network is $f_\infty=f_0+\Theta(\cdot,X)K^{-1}(y-f_0(X))$. It differs from kernel regression on $y$ by $f_0-\Theta(\cdot,X)K^{-1}f_0(X)$, a term that vanishes on the training inputs and has mean zero over initializations. So the prediction averaged over initializations is kernel regression, and one network is not.

**Two different kernels.** At initialization $f_0$ is itself a Gaussian process, with the covariance $\mathcal K$ of the random network, which is not $\Theta$. The trained ensemble has mean $\Theta K^{-1}y$ and a covariance that mixes $\mathcal K$ and $\Theta$ (Lee et al., equation 16), and it is the posterior of no single prior, except when only the last layer is trained, where the two kernels coincide.

**The price of a function.** [Mercer's theorem](https://en.wikipedia.org/wiki/Mercer%27s_theorem) writes $k(x,x')=\sum_i\lambda_i\phi_i(x)\phi_i(x')$. A draw from the prior is $f=\sum_iz_i\sqrt{\lambda_i}\,\phi_i$ with independent standard Gaussian $z_i$ (the [Karhunen–Loève expansion](https://en.wikipedia.org/wiki/Kosambi%E2%80%93Karhunen%E2%80%93Lo%C3%A8ve_theorem)), so the coefficient $c_i$ of $\phi_i$ has variance $\lambda_i$. The norm of the kernel's function space is $\lVert f\rVert_k^2=\sum_ic_i^2/\lambda_i$ (Kanagawa et al., Theorem 4.2). On finitely many modes the prior density is proportional to $\exp\bigl(-\tfrac12\sum_ic_i^2/\lambda_i\bigr)$, and half the squared norm, the essay's price, is a negative log density up to a constant. The agreement of ridge regression with the posterior mean then has a reason. Divided by $2\delta$, the ridge objective is the squared error over $2\delta$, which is the negative log likelihood under noise of variance $\delta$, plus the price. Its minimizer is the most probable function given the data, and for a Gaussian the most probable is the mean. With infinitely many modes the expected squared norm of a draw is $\sum_i\mathbb E[z_i^2]=\infty$, and a draw lies in the function space with probability zero (their Corollary 4.10). The posterior mean does lie in it. So the norm ranks functions by prior weight in the sense that matters for regression, and it is not the code length of a function.

The eigenfunctions and eigenvalues depend on the distribution of inputs. The kernel and its norm do not (their Remarks 4.1 and 4.3). The ranking of modes is therefore a fact about a kernel and a distribution together.

### 4.4 Three roles of the Gram matrix

All three are exact for squared loss when $J$ is constant. Where a weaker condition suffices it is stated.

**The slowest rate is the PL constant.** At any $w$ of any model,
$$\tfrac12\lvert\nabla L\rvert^2=\frac{r^\top Kr}{2n^2}\ \ge\ \frac{\mu_n}{n}\cdot\frac{\lvert r\rvert^2}{2n}=\frac{\mu_n}{n}\,L,$$
with equality when $r$ is the bottom eigenvector of $K$. This is the Polyak–Łojasiewicz inequality with constant $\mu_n/n$ wherever $\mu_n(K(w))$ is bounded below, and it has content only if $p\ge n$. Liu, Zhu and Belkin ([arXiv:2003.00307](https://arxiv.org/abs/2003.00307), Theorem 1) state it for the summed loss, where the constant is $\mu_n$. Their definition and their proof differ by a factor 2 in the inequality, and the form above is the one their proof establishes.

**The eigenvalues are the rates.** From §4.1, mode $j$ of the residual decays as $e^{-\mu_jt/n}$. Gradient descent with step $\eta$ replaces the factor by $(1-\eta\mu_j/n)^t$.

**The largest eigenvalue is the sharpness.** The Hessian is
$$\nabla^2L=\frac1nJ^\top J+\frac1n\sum_ar_a\,\nabla_w^2f(x_a).$$
The second term vanishes when $f$ is affine in $w$, and in any model at a point where the residual is zero. The matrices $J^\top J$ and $JJ^\top$ have the same nonzero eigenvalues. So the nonzero eigenvalues of the Hessian are $\mu_j/n$, the other $p-n$ are zero, and the sharpness is $\mu_1/n$.

**The stability threshold.** For a quadratic loss with Hessian eigenvalues $h_j$, a step of gradient descent multiplies the displacement from the minimum along eigenvector $j$ by $1-\eta h_j$. The displacement shrinks if and only if $\lvert1-\eta h_j\rvert<1$, that is $h_j<2/\eta$. With $h_1=\mu_1/n$ this is the condition in the essay. The ratio of the first role to the third, $\mu_1/\mu_n$, is the condition number of $K$, and the number of steps to convergence at the largest stable step is of that order.

**Early stopping against a ridge.** This comparison is ours. Starting from zero, gradient flow has fitted the fraction $1-e^{-\mu t/n}$ of a mode with Gram eigenvalue $\mu$ at time $t$. Ridge regression fits the fraction $\mu/(\mu+\delta)$. Both are functions of $x=\mu t/n$ if $\delta=c\,n/t$: $1-e^{-x}$ and $x/(x+c)$. Their largest difference over all $x$ is smallest near $c=0.55$, where it is 0.11, and it is 0.12 at $c=0.6$. The two filters are similar and not equal.

## 5. What $n$ samples can resolve

The setting is a model linear in its parameters, $f(x)=\psi(x)\cdot w$, with features $\psi_i=\sqrt{\lambda_i}\,\phi_i$. Kernel regression with the kernel $k=\sum_i\lambda_i\phi_i\phi_i$ is this model. Write $\zeta_i\in\mathbb R^n$ for the eigenfunction $\phi_i$ evaluated on the sample, so that $K=\sum_i\lambda_i\,\zeta_i\zeta_i^\top$.

### 5.1 The sum rule

Let the target be $\phi_i$, so $y=\zeta_i$. The fitted weights are $\hat w=J^\top(K+\delta)^{-1}y$ with $J_{aj}=\sqrt{\lambda_j}\,\zeta_{j,a}$, and the coefficient of $\phi_i$ in the fitted function is $\sqrt{\lambda_i}\,\hat w_i$:
$$\hat{\mathcal L}_i=\lambda_i\,\zeta_i^\top(K+\delta)^{-1}\zeta_i.$$
This is the learnability of mode $i$ on this sample. Summing over modes,
$$\sum_i\hat{\mathcal L}_i=\operatorname{tr}\Bigl[(K+\delta)^{-1}\sum_i\lambda_i\zeta_i\zeta_i^\top\Bigr]=\operatorname{tr}\bigl[(K+\delta)^{-1}K\bigr]=n-\delta\operatorname{tr}(K+\delta)^{-1}.$$
The total is at most $n$, with equality at zero ridge when $K$ is invertible. Nothing was assumed about the features. This is the conservation law of Simon et al. ([arXiv:2110.03922](https://arxiv.org/abs/2110.03922), Theorem 3.2), and the middle expression is their equation 53. In our runs it held to ten digits. The matrix $(K+\delta)^{-1}K$ is the hat matrix of a linear smoother, and its trace is the classical count of a smoother's effective degrees of freedom.

### 5.2 One mode removed

Take mode $i$ out of the Gram matrix: $K=K_{-i}+\lambda_i\zeta_i\zeta_i^\top$. The Sherman–Morrison formula for a rank-one change gives, with $q_i=\zeta_i^\top(K_{-i}+\delta)^{-1}\zeta_i$,
$$\zeta_i^\top(K+\delta)^{-1}\zeta_i=q_i-\frac{\lambda_iq_i^2}{1+\lambda_iq_i}=\frac{q_i}{1+\lambda_iq_i},\qquad\text{so}\qquad\hat{\mathcal L}_i=\frac{\lambda_i}{\lambda_i+1/q_i}.$$
At zero ridge this needs more modes than samples, so that $K_{-i}$ is invertible. The form is exact. Each mode has learnability $\lambda_i/(\lambda_i+\text{threshold})$, with its own threshold $1/q_i$ fixed by how the rest of the kernel looks from that mode. In particular $0\le\hat{\mathcal L}_i<1$.

### 5.3 One threshold

The step that is not proved is that the thresholds are one number. If the vector $\zeta_i$ behaves like a vector of independent Gaussian entries, independent of the other modes, then $q_i$ concentrates on $\operatorname{tr}(K_{-i}+\delta)^{-1}$, which hardly depends on $i$. Simon et al. make the assumption that "the kernel features may be replaced by independent Gaussian features with the same statistics", argue the concentration and the independence of $i$ without proving them (their Appendix I.6 and I.7), and call the results nonrigorous. Granting one threshold $\kappa$ and taking expectations, $\mathcal L_i=\lambda_i/(\lambda_i+\kappa)$, and the sum rule at zero ridge fixes $\kappa$:
$$\sum_i\frac{\lambda_i}{\lambda_i+\kappa}=n.$$
A ridge can be restored by a device of theirs. Add $M$ further modes with eigenvalue $\delta/M$ each and no target power. As $M$ grows their contribution to $K$ tends to $\delta I$, and their contribution to the sum is $M\cdot\frac{\delta/M}{\delta/M+\kappa}\to\delta/\kappa$. So
$$n=\sum_i\frac{\lambda_i}{\lambda_i+\kappa}+\frac\delta\kappa.$$

Three readings of the equation, all elementary.

- *As an effective dimension.* The sum is T. Zhang's $D_\kappa$ ([Neural Comput. 17 (2005)](https://doi.org/10.1162/0899766054323008), equation 8, written in the eigenbasis). The equation is $n=D_\kappa+\delta/\kappa$.
- *As a ridge.* Since $\kappa\,\mathcal L_i=\lambda_i(1-\mathcal L_i)$, multiplying by $\kappa$ gives $n\kappa=\delta+\sum_i\lambda_i(1-\mathcal L_i)$.
- *As a bound.* Split the last sum at any index $\ell<n$. The first $\ell$ terms are $\kappa\mathcal L_i\le\kappa$ each, and the rest are at most $\lambda_i$. So $\kappa\le\bigl(\delta+\sum_{i>\ell}\lambda_i\bigr)/(n-\ell)$, which is Lemma I.1(c) of Simon et al. The threshold is at most the ridge plus a tail of the spectrum, shared among the samples not spent on the head.

For a spectrum $\lambda_i=i^{-\alpha}$ with $\alpha>1$ and no ridge, replacing the sum by an integral gives $n\approx c_\alpha\,\kappa^{-1/\alpha}$ with $c_\alpha=\frac{\pi/\alpha}{\sin(\pi/\alpha)}$, so $\kappa\approx c_\alpha^{\alpha}\,n^{-\alpha}$. The threshold is the $n$-th eigenvalue times a constant, which is 3.8 at $\alpha=1.5$. That is the precise sense of "about $n$ directions".

### 5.4 The threshold from the sample

Under the same concentration, $1/q_i\approx1/\operatorname{tr}(K+\delta)^{-1}$, since the two traces differ by a rank-one correction. So
$$\kappa\ \approx\ \hat\kappa=\frac{1}{\operatorname{tr}(K+\delta)^{-1}}=\Bigl[\sum_{j=1}^n\frac1{\mu_j+\delta}\Bigr]^{-1}.$$
Substituted into the exact sum rule of §5.1, this gives back the equation for $\kappa$. The relation is in the literature in other notation. Atanasov, Zavatone-Veth and Pehlevan state it as their equation 26 ([arXiv:2405.00592](https://arxiv.org/abs/2405.00592)), and Wei, Hu and Steinhardt make it half of a hypothesis they call the local Marchenko–Pastur law ([arXiv:2203.06176](https://arxiv.org/abs/2203.06176), equation 5). Both state it asymptotically, and the first warn about the limit of zero ridge.

Three conditions carry the derivation: the entries of $\zeta_i$ have mean zero and are independent of the other modes, they have the same variance at every sample point, and $(K+\delta)^{-1}$ is not dominated by a few eigenvalues. Our checks found the relation good where the conditions hold and poor where they do not.

| Setting, zero ridge | $\hat\kappa/\kappa$ |
|---|---|
| Gaussian features, $\lambda_i=i^{-1.5}$, 3,000 modes, $n=30$, 100, 300 | 0.99, 1.00, 1.00 |
| ReLU tangent kernel on 6,000 MNIST images, $n=100$, 300, 1,000 | 1.00, 1.02, 1.15 |
| Isotropic Gaussian features, 301 modes, $n=300$ | 0.06 to 2.4 over ten seeds |
| Gaussian features with each sample scaled by a random factor, $n=300$ | about 0.08 |
| Fourier modes on a circle, where sample points nearly coincide, $n=300$ | about 0.02 |

The first two rows are printed by the figure script. The last three are from the checks recorded in our research notes. An independent reviewer of those notes found the third and fourth, which we reproduced, and the fifth is the reviewer's alone. In the scaled case the measured learnabilities still follow the population $\kappa$, because the interpolant at zero ridge does not change when a sample's row is rescaled and $\operatorname{tr}K^{-1}$ does. A ridge well above the smallest Gram eigenvalues repairs the relation in all three failing cases. On MNIST the drift upward with $n$ has a simple source: the training points are drawn without replacement from the finite set that stands for the population. In the toy case of $M$ equal eigenvalues the ratio is exactly $1/(1-n/M)$, which is 1.20 at $n/M=1/6$.

At zero ridge $\hat\kappa$ is the harmonic mean of the Gram eigenvalues divided by $n$, and a harmonic mean of $n$ positive numbers lies between the smallest and $n$ times the smallest:
$$\frac{\mu_n}{n}\ \le\ \hat\kappa\ \le\ \mu_n.$$
The left end is the PL constant of §4.4. For the first row of the table at $n=300$, $\mu_n/n=1.6\times10^{-4}$ against $\hat\kappa=5.3\times10^{-4}$, a ratio of 0.30. With 301 isotropic modes the ratio was 0.005. The slowest rate of training and the threshold of learning are of one order for well-spread spectra and are not one number.

### 5.5 The test error

The route is that of Simon et al. (their Appendix I.9), and the algebra here is ours. It reproduces their equations 8, 9 and 14. Work at zero ridge and zero noise, and restore both at the end. Let $\Phi$ be the matrix whose rows are the vectors $\zeta_i^\top$, and $\Lambda=\operatorname{diag}(\lambda_i)$. A target with coefficients $v$ is fitted with coefficients $\hat v=\Lambda Zv$, where
$$Z=\Phi\,(\Phi^\top\Lambda\Phi)^{-1}\Phi^\top.$$
The result of §5.3 is $\mathbb E[Z]=(\Lambda+\kappa)^{-1}$. Here $\kappa$ is a function of all the eigenvalues.

Second moments come from a derivative. Differentiating the definition of $Z$ with respect to a diagonal entry of $\Lambda$ gives $\partial Z_{ii}/\partial\lambda_j=-Z_{ij}Z_{ji}=-Z_{ij}^2$. Take expectations and use the formula for $\mathbb E[Z]$:
$$\mathbb E\bigl[Z_{ij}^2\bigr]=-\frac{\partial}{\partial\lambda_j}\frac1{\lambda_i+\kappa}=\frac{\delta_{ij}}{(\lambda_i+\kappa)^2}+\frac{1}{(\lambda_i+\kappa)^2}\frac{\partial\kappa}{\partial\lambda_j}.$$
The derivative of $\kappa$ follows from differentiating its defining equation:
$$\frac{\kappa}{(\lambda_j+\kappa)^2}-\frac{\partial\kappa}{\partial\lambda_j}\sum_m\frac{\lambda_m}{(\lambda_m+\kappa)^2}=0,\qquad\text{so}\qquad\frac{\partial\kappa}{\partial\lambda_j}=\frac{\kappa^2}{(\lambda_j+\kappa)^2}\cdot\frac1q,\quad q=\sum_m\frac{\kappa\lambda_m}{(\lambda_m+\kappa)^2}.$$
In terms of learnabilities $q=\sum_m\mathcal L_m(1-\mathcal L_m)=n-\sum_m\mathcal L_m^2$.

Flipping the sign of one mode leaves the law of $\Phi$ unchanged, which makes $\mathbb E[Z_{ij}Z_{ik}]$ vanish unless $j=k$. So
$$\mathbb E\bigl[\hat v_i^2\bigr]=\lambda_i^2\sum_jv_j^2\,\mathbb E\bigl[Z_{ij}^2\bigr]=\mathcal L_i^2v_i^2+\frac{\mathcal L_i^2}{q}\sum_j(1-\mathcal L_j)^2v_j^2,$$
using $\kappa/(\lambda_j+\kappa)=1-\mathcal L_j$. The mean is $\mathbb E[\hat v_i]=\mathcal L_iv_i$. Write $B=\sum_j(1-\mathcal L_j)^2v_j^2$. The variance of $\hat v_i$ is $\mathcal L_i^2B/q$, and the test error is
$$\mathcal E=\sum_i\mathbb E\bigl[(\hat v_i-v_i)^2\bigr]=B+\frac{\sum_i\mathcal L_i^2}{q}\,B=\frac{n}{n-\sum_i\mathcal L_i^2}\;B=\mathcal E_0\,B.$$
Label noise of variance $\epsilon^2$ enters as target power on a mode of eigenvalue zero. Such a mode has learnability zero and adds $\epsilon^2$ to $B$, which gives the formula in the essay, with the same noise counted in the test targets. A ridge enters through $\kappa$ as in §5.3 and does not change the algebra.

The factor $\mathcal E_0$ is the test error on pure noise of unit variance. The first term of $\mathcal E_0B$ is a bias: each mode is shrunk by its learnability. The second is a variance, and it is the bias and the noise fed back through the modes that were fitted.

### 5.6 A peak in the number of samples, and benign overfitting

Since $0\le\mathcal L_i\le1$ and $\sum_i\mathcal L_i\le n$, the denominator $n-\sum_i\mathcal L_i^2$ is nonnegative, and it is small exactly when nearly every learnability is close to 0 or 1 and those close to 1 number nearly $n$. That happens when the spectrum drops sharply near index $n$.

*Equal eigenvalues.* Take $M$ modes with one eigenvalue and zero ridge. For $n<M$ every learnability is $n/M$, so $\mathcal E_0=M/(M-n)$ and
$$\mathcal E=\Bigl(1-\frac nM\Bigr)\lvert v\rvert^2+\frac{M}{M-n}\,\epsilon^2.$$
For $n>M$ the threshold is zero, every learnability is 1, and $\mathcal E=\frac{n}{n-M}\epsilon^2$. The error diverges at $n=M$ from both sides. Subtracting the noise in the test targets, these are the bias $\lvert v\rvert^2(1-n/M)$ and the variances $\epsilon^2n/(M-n)$ and $\epsilon^2M/(n-M)$ that Hastie, Montanari, Rosset and Tibshirani prove for isotropic features ([arXiv:1903.08560](https://arxiv.org/abs/1903.08560), Theorem 1 and Proposition 2). The figure in the essay shows this case with $M=200$ and $\epsilon^2=0.1$, and the simulated points fall on the curves. A ridge keeps $\kappa$ away from zero and removes the divergence. The axis is the number of samples at a fixed kernel. The double descent of Belkin, Hsu, Ma and Mandal has the number of features on the axis at a fixed sample, and their limiting kernel machine has no peak.

*A resolved head and a long tail.* This estimate is ours, and it shows only that two formulas have one form. Suppose the first $k$ modes are resolved, $\mathcal L_i\approx1$, and the rest are far below the threshold, $\mathcal L_i\approx\lambda_i/\kappa$, with $k\ll n$ and no ridge. The second reading of §5.3 gives $\kappa\approx\frac1n\sum_{i>k}\lambda_i$: the tail is the ridge. Then
$$\sum_i\mathcal L_i^2\approx k+\frac{n^2\sum_{i>k}\lambda_i^2}{\bigl(\sum_{i>k}\lambda_i\bigr)^2},\qquad\mathcal E_0-1\approx\frac kn+\frac{n}{R_k},\qquad R_k=\frac{\bigl(\sum_{i>k}\lambda_i\bigr)^2}{\sum_{i>k}\lambda_i^2}.$$
The cost of fitting noise is small when few modes are resolved and the tail has an effective rank $R_k$ much larger than $n$: many small directions among which the noise is spread thin.

The theorem of Bartlett, Long, Lugosi and Tsigler ([arXiv:1906.11300](https://arxiv.org/abs/1906.11300), Theorem 4) is about the interpolant of least norm in linear regression with independent subgaussian components, and its variance term is $\frac{k^*}{n}+\frac{n}{R_{k^*}}$, with $k^*$ the smallest $k$ for which a second effective rank, $r_k=\sum_{i>k}\lambda_i/\lambda_{k+1}$, is at least a constant times $n$. We did not work through its proof. Its consequence for a fixed spectrum is strict: with $\lambda_k=k^{-\alpha}\ln^{-\beta}(k+1)$, overfitting is benign if and only if $\alpha=1$ and $\beta>1$ (their Theorem 6). A power law steeper than $1/k$ has too short a tail. Benign overfitting in their sense needs either that borderline decay or a spectrum that changes with $n$, and the authors say that their assumptions do not hold for the tangent kernel.

### 5.7 Conventions of five papers

The same threshold and the same ridge appear under different names. Here $P$ or $p$ is the number of samples in the papers that use those letters.

| Paper | Its ridge, in terms of $\delta$ | Its threshold, in terms of $\kappa$ |
|---|---|---|
| Simon et al. 2023 | $\delta$ | $\kappa$ |
| Bordelon, Canatar and Pehlevan 2020 | $\lambda=\delta$ | $t+\lambda=n\kappa$ |
| Canatar, Bordelon and Pehlevan 2021 | $\lambda=\delta$ | their $\kappa$ is $n\kappa$ |
| Atanasov et al. 2025 | $\lambda=\delta/n$ | $\kappa$ |
| Wei, Hu and Steinhardt 2022 | $\lambda=\delta/n$ | $\kappa$ |
| Howard et al. 2025 | $\sigma^2=\delta$ | $\sigma^2_{\mathrm{eff}}/\eta\approx\kappa$, with $\eta$ the mean number of samples |

The matching is by a reader's algebra recorded in our research notes, and for the last row it is approximate, as the next section explains.

## 6. One Wilsonian step

Howard, Jefferson, Maiti and Ringel ([arXiv:2405.06008](https://arxiv.org/abs/2405.06008), §III) treat Gaussian-process regression, averaged over data sets, as a field theory in which the modes of the process are the fields. They split the modes at a cutoff index. In their calculation the feature modes above the cutoff are integrated out first, with the features approximated as jointly Gaussian. What remains couples the modes below the cutoff to the data through the quadratic form $(f_<-y_<)^\top(\sigma^2+C)^{-1}(f_<-y_<)$, where $C$ is built from the process modes above the cutoff (their equations 27 and 30). Under the prior those modes give $\langle C\rangle=\sum_{k>\text{cutoff}}\lambda_k$ times the identity (equation 31). Take a shell of modes thin enough that its eigenvalues sum to $\delta c\ll\sigma^2$, and keep the leading order in $C$. That replaces $C$ by its mean, and the ridge becomes
$$\sigma'^2=\sigma^2+\delta c$$
(equation 33). Repeating the step shell by shell gives the flow $\sigma_c^2=\sigma^2+c$, with $c$ the sum of the eigenvalues integrated out so far (equation 34). The description after each step is again Gaussian-process regression on the remaining modes. Only one parameter has moved.

The same step can be seen without the field theory. This version is ours. Write the process as $f=f_<+f_>$. On the training inputs the part above the cutoff is the vector $g$ with $g_a=\sum_{k>\text{cutoff}}f_k\,\phi_k(x_a)$, and under the prior it is Gaussian with covariance
$$\operatorname{Cov}(g_a,g_b)=\sum_{k>\text{cutoff}}\lambda_k\,\phi_k(x_a)\phi_k(x_b).$$
Averaged over the draw of the inputs, $\phi_k(x_a)\phi_k(x_b)$ is $\delta_{ab}$, because the eigenfunctions are orthonormal and the inputs independent. Replace the covariance by its average, $\bigl(\sum_{k>\text{cutoff}}\lambda_k\bigr)I$. Then $g$ is white noise, independent of $f_<$, and the observations $y=f_<(X)+g+\xi$ are observations of $f_<$ with noise variance $\sigma^2+\sum_{k>\text{cutoff}}\lambda_k$. The unresolved modes have become noise in the labels, and noise in the labels is a ridge. The replacement is good when the fluctuations of the covariance around its average are small beside the ridge already present, which is the condition of thin shells.

The flow stops where a mode becomes learnable. With $\eta$ the mean number of samples, Howard et al. take a mode to be learned in the fraction $\lambda_k/(\lambda_k+\sigma^2_{\mathrm{eff}}/\eta)$, with $\sigma^2_{\mathrm{eff}}=\sigma^2+\sum_{k>\text{cutoff}}\lambda_k$ (their equations 35 to 37). Compare the second reading of §5.3:
$$n\,\kappa=\delta+\sum_i\lambda_i\,(1-\mathcal L_i)\qquad\text{against}\qquad\eta\cdot\frac{\sigma^2_{\mathrm{eff}}}{\eta}=\sigma^2+\sum_{k>\text{cutoff}}\lambda_k.$$
The two coincide when the weights $1-\mathcal L_i$ are replaced by a step, 0 for each mode kept and 1 for each mode beyond the cutoff. The flow has a sharp cutoff and a free threshold for where to place it. The learning-curve theory has a soft one and no free threshold. The flow's formula for the error also lacks the factor $\mathcal E_0$. The authors call their result "similar" to the threshold of Canatar et al., and that is the accurate word.

## 7. The divergence of the posterior from the prior

For Gaussian-process regression with noise variance $\delta$, the prior on the training outputs is $\mathcal N(0,K)$ and the posterior is $\mathcal N(m,\Sigma)$ with
$$m=K(K+\delta)^{-1}y,\qquad\Sigma=K-K(K+\delta)^{-1}K=\delta\,K(K+\delta)^{-1}.$$
The posterior and the prior processes share the conditional law of the function given its values on the training inputs, so their divergence is that of these two $n$-dimensional Gaussians (M. Seeger, [JMLR 3 (2002)](https://www.jmlr.org/papers/v3/seeger02a.html), §2.2). The divergence of $\mathcal N(m,\Sigma)$ from $\mathcal N(0,K)$ is
$$\tfrac12\bigl[\operatorname{tr}(K^{-1}\Sigma)-n+m^\top K^{-1}m+\ln\det K-\ln\det\Sigma\bigr].$$
Term by term: $\operatorname{tr}(K^{-1}\Sigma)=\operatorname{tr}\,\delta(K+\delta)^{-1}=n-\operatorname{tr}K(K+\delta)^{-1}$. The quadratic term is $y^\top(K+\delta)^{-1}K(K+\delta)^{-1}y$. And $\ln\det K-\ln\det\Sigma=\ln\det\bigl((K+\delta)/\delta\bigr)$. So
$$D(\text{posterior}\,\Vert\,\text{prior})=\tfrac12\Bigl[\sum_{j=1}^n\ln\Bigl(1+\frac{\mu_j}{\delta}\Bigr)-\sum_i\hat{\mathcal L}_i+y^\top(K+\delta)^{-1}K(K+\delta)^{-1}y\Bigr].$$
The first term counts, on a logarithmic scale, the Gram eigenvalues that stand above the ridge. The second is the total learnability of §5.1. The third is the squared norm of the fitted function in the kernel's function space. The formula is Seeger's equation 11 with the regression posterior put in, and it agrees with a direct numerical evaluation.

Where the meeting of the bound and the spectrum stops:

- Seeger's theorem, in which this divergence is the complexity term, is for classification with a bounded loss. For regression he claims no bound, and writes that the extension to unbounded losses is open "even in the special case of Gaussian process regression".
- The divergence is infinite at zero ridge, since $\ln(1+\mu_j/\delta)\to\infty$. A predictor that interpolates has no finite divergence from the prior, and a bound of this family then needs a posterior with some width. The essay's second section met the same limit: a description-length bound has nothing to say about a predictor that fits noise exactly.
- A Gaussian prior on functions gives a single function no code length (§4.3). The divergence takes the place that $\lvert h\rvert$ has in the description-length bound, and it is a property of a posterior and not of a hypothesis.
- A bound holds for every distribution of data and says nothing of what will be found. The learning curve of §5 is computed for the spectrum of one distribution and says what is found. They share the prior.

## 8. The edge of stability

The threshold $2/\eta$ is in §4.4. Here is the mechanism that holds training at it, following Damian, Nichani and Lee ([arXiv:2209.15594](https://arxiv.org/abs/2209.15594), §4.1), who mark this part of their paper as a heuristic. Their theorem is a local statement about a neighborhood of a constrained trajectory, with a single unstable eigenvalue and with progressive sharpening assumed.

Let $S(w)$ be the sharpness, the top eigenvalue of the Hessian, with unit eigenvector $u$. If the top eigenvalue is simple, its gradient is a third derivative of the loss: $\nabla S=\nabla^3L(u,u)$ (their Lemma 2). Now expand the loss to third order around a point on the trajectory. Let $x$ be the displacement along $u$, and let $y=S-2/\eta$ be the excess of the sharpness over the threshold. Two things happen in one step.

Along $u$ the loss is a parabola of curvature $S$, so the step multiplies the displacement by $1-\eta S=-(1+\eta y)$:
$$x_{t+1}\approx-(1+\eta y_t)\,x_t.$$
The sign flips every step, and the size grows while $y>0$ and shrinks while $y<0$.

The sharpness changes for two reasons. The motion along the valley changes it at the rate $\alpha=-\nabla L\cdot\nabla S$ per unit of step size, and $\alpha>0$ is progressive sharpening. The oscillation changes it too. The loss contains the term $\tfrac12S(w)x^2$, whose gradient with respect to the position is $\tfrac12x^2\nabla S$. A gradient step therefore moves the weights by $-\eta\tfrac12x^2\nabla S$, which lowers $S$ by $\eta\tfrac12x^2\lvert\nabla S\rvert^2$. With $\beta=\lvert\nabla S\rvert^2$,
$$y_{t+1}\approx y_t+\eta\Bigl(\alpha-\frac{\beta}{2}x_t^2\Bigr).$$
These are their equation 3. An oscillation of size $\lvert x\rvert$ is a force that pushes the sharpness down, in proportion to $x^2$.

In continuous time, with $X=\lvert x\rvert$, the pair becomes $X'=XY$, $Y'=\alpha-\tfrac\beta2X^2$, up to the scale of time. It has the fixed point $Y=0$, $X=\delta=\sqrt{2\alpha/\beta}$, and a conserved quantity,
$$g=h\Bigl(\frac{\beta X^2}{2\alpha}\Bigr)+\frac{Y^2}{\alpha},\qquad h(z)=z-\ln z-1,$$
as differentiation confirms: $g'=\frac{\beta X^2Y}{\alpha}-2Y+\frac{2Y}{\alpha}\bigl(\alpha-\frac\beta2X^2\bigr)=0$. The orbits are closed curves around the fixed point. The sharpness rises above $2/\eta$, the oscillation grows, the oscillation pushes the sharpness below $2/\eta$, the oscillation decays, and the cycle repeats. The discrete map spirals where the flow cycles.

Averaging over a cycle gives the central flow of Cohen, Damian, Talwalkar, Kolter and Lee for one unstable direction ([arXiv:2410.24206](https://arxiv.org/abs/2410.24206), equations 11 to 15). An oscillation of variance $\sigma^2$ adds $\tfrac12\sigma^2\nabla S$ to the mean gradient:
$$\frac{dw}{dt}=-\eta\Bigl[\nabla L+\tfrac12\sigma^2\,\nabla S\Bigr].$$
At the edge the sharpness must not change, $\nabla S\cdot\frac{dw}{dt}=0$, which fixes
$$\sigma^2=\frac{2\,\langle\nabla S,-\nabla L\rangle}{\lvert\nabla S\rvert^2}=\frac{2\alpha}{\beta}.$$
That is $\delta^2$, the fixed point above. With this value the flow is gradient flow with the component of $\nabla L$ along $\nabla S$ removed, a projection onto the surface of constant sharpness. Along the central flow the loss at the averaged weights does not increase (their Proposition 1). The average of the loss over the oscillation is larger by $\sigma^2/\eta$ in this one-direction case, which is the oscillation's own contribution $\tfrac12S\sigma^2$ at $S=2/\eta$.

What is proved and what is not. The stability threshold of a quadratic is elementary. The coupling of gradient descent to a constrained trajectory is a theorem under the conditions named above. The central flow is derived by informal averaging and checked against experiments on small networks. Its authors call it nonrigorous, and it is for full-batch training without momentum. In the figure of the essay, the network has ten tanh units, twenty points on a line and targets given by a Chebyshev polynomial of degree 6. At a step of 0.1 its sharpness rises from 0.21 to 3.6 and settles at 2.2. At steps of 2 and 4/3 the sharpness in the second half of training averages 1.005 and 1.486, against thresholds of 1 and 1.5, and the loss rises on 39 and 13 percent of the steps.

**The modified loss of a small step.** Below the threshold a different expansion applies. One step of gradient descent with step $\varepsilon$ on a loss $C$ is $w+\varepsilon f(w)$ with $f=-\nabla C$. Look for a vector field $\tilde f=f+\varepsilon f_1$ whose flow for time $\varepsilon$ gives the same point to second order. The flow gives $w+\varepsilon\tilde f+\tfrac12\varepsilon^2(\nabla\tilde f)\tilde f+\dots=w+\varepsilon f+\varepsilon^2\bigl(f_1+\tfrac12(\nabla f)f\bigr)+\dots$, so $f_1=-\tfrac12(\nabla f)f=-\tfrac12\nabla^2C\,\nabla C=-\tfrac14\nabla\lvert\nabla C\rvert^2$. Gradient descent follows, to this order, the gradient flow of
$$\tilde C=C+\frac\varepsilon4\,\lvert\nabla C\rvert^2.$$
This is the full-batch result that Smith, Dherin, Barrett and De restate ([arXiv:2101.12176](https://arxiv.org/abs/2101.12176), equations 10 and 11) and extend to shuffled stochastic gradient descent, where the mean over orderings of an epoch of $m$ batches adds $\frac{\varepsilon}{4m}\sum_k\lvert\nabla\hat C_k\rvert^2$ over the batch losses $\hat C_k$. The expansion assumes a small step. Cohen, Damian et al. tested the modified flow and report that it fails at the edge of stability.

## 9. Depth

### 9.1 The correlation map of a random tanh network

A layer computes $z'_i=\sum_jW_{ij}\phi(z_j)+b_i$ with independent $W_{ij}\sim\mathcal N(0,\sigma_w^2/N)$ and $b_i\sim\mathcal N(0,\sigma_b^2)$. For large $N$ the preactivations $z_j$ of a layer are treated as independent Gaussians. This is the mean-field approximation of Poole et al. ([arXiv:1606.05340](https://arxiv.org/abs/1606.05340)) and Schoenholz et al. ([arXiv:1611.01232](https://arxiv.org/abs/1611.01232)), and everything in this subsection is conditional on it. The variance $q$ of a preactivation then obeys
$$q'=\sigma_w^2\int\!\mathcal Dz\ \phi\bigl(\sqrt q\,z\bigr)^2+\sigma_b^2,$$
with $\mathcal Dz$ the standard Gaussian measure. For $\phi=\tanh$ the map has a fixed point $q^*$, which iteration reaches. For two inputs whose preactivations both have variance $q^*$ and correlation $c$,
$$c'=\frac1{q^*}\Bigl[\sigma_w^2\int\!\mathcal Dz_1\mathcal Dz_2\ \phi(u_1)\,\phi(u_2)+\sigma_b^2\Bigr],\qquad u_1=\sqrt{q^*}z_1,\quad u_2=\sqrt{q^*}\bigl(cz_1+\sqrt{1-c^2}\,z_2\bigr).$$
At $c=1$ the bracket is the variance map at its fixed point, so $c=1$ is a fixed point.

The derivative of the map follows from a fact about Gaussian expectations: for jointly Gaussian $u_1,u_2$, the derivative of $\mathbb E[F(u_1)G(u_2)]$ with respect to their covariance is $\mathbb E[F'(u_1)G'(u_2)]$. The covariance here is $q^*c$, so
$$\frac{dc'}{dc}=\sigma_w^2\int\!\mathcal Dz_1\mathcal Dz_2\ \phi'(u_1)\,\phi'(u_2),\qquad\chi_1=\frac{dc'}{dc}\Big|_{c=1}=\sigma_w^2\int\!\mathcal Dz\ \phi'\bigl(\sqrt{q^*}z\bigr)^2.$$
This is equation 5 of Schoenholz et al. Near $c=1$, with $\varepsilon=1-c$, the map is $\varepsilon'=\chi_1\varepsilon+\dots$ In the ordered phase, $\chi_1<1$, the correlation approaches 1 as $e^{-\ell/\xi}$ with $\xi=-1/\ln\chi_1$, and $\xi\to\infty$ as $\chi_1\to1$ (their equation 9). The same $\chi_1$ is the factor by which the squared norm of a backpropagated gradient changes per layer, under a further approximation of theirs, so in the ordered phase gradients vanish over the same depth.

At the critical line the linear term does nothing and the next term decides. Applying the Gaussian fact twice,
$$\frac{d^2c'}{dc^2}\Big|_{c=1}=q^*\sigma_w^2\int\!\mathcal Dz\ \phi''\bigl(\sqrt{q^*}z\bigr)^2=:a>0,$$
so $\varepsilon'=\varepsilon-\tfrac a2\varepsilon^2+\dots$, whose solution is $\varepsilon_\ell\approx2/(a\,\ell)$. The approach is a power law. This step is ours. For bias variance 0.05 the critical weight variance is 1.761, the fixed variance is 0.570 and $a=0.324$. The formula gives $1-c=0.031$ after 200 layers, and iterating the map from $c=0.05$ gives 0.032.

The measured statement of Schoenholz et al. is that fully connected networks train up to a depth of about $6\,\xi$. It is an experimental finding with an unexplained factor, and the analysis does not cover unbounded activations.

### 9.2 ReLU

For $\phi(z)=\max(z,0)$ the Gaussian integral is exact and linear: $\int\!\mathcal Dz\,\phi(\sqrt qz)^2=q/2$. The variance map is $q'=\tfrac12\sigma_w^2\,q+\sigma_b^2$, with multiplier $\chi=\sigma_w^2/2$. For $\chi>1$ the variance explodes, and for $\chi<1$ it contracts to $\sigma_b^2/(1-\chi)$. At $\sigma_w^2=2$ and $\sigma_b^2=0$ every $q$ is a fixed point. That is the critical initialization of Roberts, Yaida and Hanin ([arXiv:2106.10165](https://arxiv.org/abs/2106.10165), equation 5.67), a weight variance of 2 over the width of the layer below.

At that point the angle $\psi$ between two inputs obeys
$$\cos\psi'=\cos\psi+\frac1\pi\bigl(\sin\psi-\psi\cos\psi\bigr)$$
(their equation 5.162 with $\rho=1/\pi$). It is the arc-cosine formula for $2\,\mathbb E[\phi(u_1)\phi(u_2)]$ with unit Gaussians at angle $\psi$, which the figure script checks by sampling. For small angles, $\psi'=\psi-\psi^2/(3\pi)+\dots$, so $\psi_\ell\approx3\pi/\ell$: again a power law at criticality, and the angle between any two inputs closes slowly with depth.

### 9.3 The four-point function of a deep linear network

Let $z^{(\ell+1)}=W^{(\ell+1)}z^{(\ell)}$ with independent entries $W_{ij}\sim\mathcal N(0,C_W/N)$ and all hidden layers of width $N$. The result is equation 3.28 of Roberts, Yaida and Hanin, who obtain it by Wick contractions. The derivation here is ours and uses one fact: given $z^{(\ell)}$, the vector $z^{(\ell+1)}$ is Gaussian with independent components of variance $C_W\lvert z^{(\ell)}\rvert^2/N$.

Define $G_2^{(\ell)}=\mathbb E[z_i^2]$ in layer $\ell$. By symmetry among the neurons the fourth moments of a layer have the form $\mathbb E[z_iz_jz_kz_l]=(\delta_{ij}\delta_{kl}+\delta_{ik}\delta_{jl}+\delta_{il}\delta_{jk})\,G_4^{(\ell)}$, so $\mathbb E[z_i^4]=3G_4$ and $\mathbb E[z_i^2z_j^2]=G_4$ for $i\ne j$. A Gaussian layer would have $G_4=G_2^2$.

Second moments: $G_2^{(\ell+1)}=C_W\,\mathbb E\lvert z^{(\ell)}\rvert^2/N=C_W\,G_2^{(\ell)}$.

Fourth moments: for a Gaussian of variance $s$, the fourth moment is $3s^2$. So
$$3\,G_4^{(\ell+1)}=3\,C_W^2\,\frac{\mathbb E\bigl[\lvert z^{(\ell)}\rvert^4\bigr]}{N^2},\qquad\mathbb E\bigl[\lvert z\rvert^4\bigr]=\sum_{j,k}\mathbb E[z_j^2z_k^2]=3N\,G_4+N(N-1)\,G_4=N(N+2)\,G_4.$$
Hence
$$G_4^{(\ell+1)}=C_W^2\Bigl(1+\frac2N\Bigr)G_4^{(\ell)}.$$
The first layer acts on a fixed input and is exactly Gaussian, $G_4^{(1)}=(G_2^{(1)})^2$. Therefore
$$\frac{G_4^{(\ell)}}{\bigl(G_2^{(\ell)}\bigr)^2}-1=\Bigl(1+\frac2N\Bigr)^{\ell-1}-1.$$
At fixed depth this is $2(\ell-1)/N+O(1/N^2)$. With $\ell,N\to\infty$ at fixed $r=\ell/N$ it tends to $e^{2r}-1$. The source of the factor is plain in the derivation: the squared norm of a layer of $N$ Gaussians fluctuates by a relative amount of order $1/\sqrt N$, each layer multiplies the next layer's scale by that fluctuating norm, and the fluctuations compound. The simulation in the essay's figure multiplies random matrices and measures $\mathbb E[z^4]/(3\,\mathbb E[z^2]^2)-1$ at the outputs. At width 32 and depth 20 it found 2.15 against the exact 2.16.

For nonlinear networks at criticality, the corresponding quantity grows as $\nu\,\ell/N$ to leading order, with $\nu=2$ for linear networks, 5 for ReLU and $2/3$ for tanh (their equations 5.128 to 5.131). We did not rederive those coefficients.

## 10. A teacher that squares

The teacher is $y=(w^*\cdot x)^2$ with $\lVert w^*\rVert=1$, the inputs have independent standard Gaussian coordinates, and $n=\alpha d$. The thresholds $1/2$, $1$ and $1.128$ are quoted in the essay from Mondelli and Montanari ([arXiv:1708.05932](https://arxiv.org/abs/1708.05932)) and Barbier et al. ([arXiv:1708.03395](https://arxiv.org/abs/1708.03395), §3.2), and we did not rederive them. A later paper of the same group prints the last as 1.12 and another as 1.13.

Two formulas of Barbier et al. stand behind the thresholds. In their notation the dimension is $n$, the number of samples is $m=\alpha n$, and $\rho$ is the second moment of a weight of the teacher, here 1. The first formula is the limit of the free entropy, the logarithm of the posterior's normalizing constant $\mathcal Z$ per weight (their equations 3 to 6 and Theorem 1):
$$\frac1n\ln\mathcal Z\ \to\ \sup_{q\in[0,\rho]}\ \inf_{r\ge0}\ f_{\rm RS}(q,r),\qquad f_{\rm RS}(q,r)=\psi_{P_0}(r)+\alpha\,\Psi_{P_{\rm out}}(q;\rho)-\frac{rq}{2}.$$
The functions $\psi_{P_0}$ and $\Psi_{P_{\rm out}}$ are the free entropies of two scalar problems: one weight seen through Gaussian noise, and one label. The maximizer $q^*$ is the overlap between the teacher and a sample from the posterior (their equation 7), and the best possible errors follow from it. The mean squared error on the weights is $\rho-q^*$ (equation 8), and equation 9 gives the test error. The second formula is the state evolution of message passing (equation 10),
$$q^t=2\,\psi'_{P_0}(r^t),\qquad r^t=2\alpha\,\Psi'_{P_{\rm out}}(q^{t-1};\rho),$$
which tracks the overlap between the teacher and the algorithm's estimate after $t$ steps. They cite its proofs from earlier work. The fixed points of the recursion are the critical points of $f_{\rm RS}$, so message passing is optimal when it converges to the maximizer and suboptimal otherwise.

The three thresholds are read off these formulas. Below $1/2$ the fixed point $q=0$ of the recursion is stable (their equation 11). From 1 on, the maximizer is $q^*=\rho$. Above 1.128 the recursion reaches $q=\rho$. Theorem 1 needs Gaussian noise of variance $\Delta>0$ in the labels when the output is continuous, and the authors evaluate the formulas numerically for the case without noise. Their channel is $y=\lvert w^*\cdot x\rvert$, which carries the same information as the square.

### 10.1 What a fixed kernel sees of the teacher

This argument is ours. It applies a theorem of Ghorbani, Mei, Misiakiewicz and Montanari ([arXiv:1904.12191](https://arxiv.org/abs/1904.12191), Theorem 3), which is stated for inputs uniform on the sphere $\lVert x\rVert^2=d$ and not for Gaussian inputs. On that sphere
$$(w^*\cdot x)^2=1+\Bigl((w^*\cdot x)^2-\frac{\lVert x\rVert^2}{d}\Bigr).$$
The bracket is a homogeneous polynomial of degree 2, and its Laplacian is $2\lVert w^*\rVert^2-2=0$. A homogeneous harmonic polynomial restricts to the sphere as a spherical harmonic of its degree, so the bracket is orthogonal, under the uniform distribution, to the constants and to every linear function. The teacher has a mean and a part of degree exactly 2, and nothing of degree 1.

A kernel that depends on $x\cdot x'$ alone has the spherical harmonics for eigenfunctions, one eigenvalue for each degree. The space of degree 1 has dimension $d$ and the space of degree 2 has dimension $d(d+1)/2-1$. The theorem says that with $n\le d^{2-\delta}$ samples the test error of any predictor of the form $\sum_aa_a\,k(x_a,x)$ is at least the squared norm of the part of the target above degree 1, up to terms that vanish as $d$ grows. For this teacher that part is the bracket, whose variance is close to 2, the variance of the labels. So with $n$ proportional to $d$ a kernel of this kind predicts no better than the mean label.

### 10.2 The wide student is a positive semidefinite matrix

A student with $m$ hidden units that square is
$$f(x)=\frac1m\sum_{k=1}^m(w_k\cdot x)^2=x^\top Sx,\qquad S=\frac1mW^\top W,$$
with the $w_k$ as the rows of $W$. Every positive semidefinite matrix of rank at most $m$ is of this form, so for $m\ge d$ the student ranges over all of them. The output is linear in $S$ and the squared error is convex in $S$. The teacher is $A^*=w^*w^{*\top}$.

Sarao Mannelli, Vanden-Eijnden and Zdeborová ([arXiv:2006.15459](https://arxiv.org/abs/2006.15459)) prove two things. Gradient flow on $W$ from a generic start converges to a global minimizer of the training loss (their Theorem 4.1). And with $n=\lfloor\alpha d\rfloor$ and $d\to\infty$, the probability that the set of positive semidefinite minimizers is other than $\{A^*\}$ tends to 1 for $\alpha\le2$, while the probability that it is exactly $\{A^*\}$ has a positive limit for $\alpha>2$ (their Theorem 3.1). The second statement gives a positive probability and not probability one. A symmetric matrix has $d(d+1)/2$ entries, so $2d$ linear equations leave a space of solutions of dimension about $d^2/2$. What singles out the teacher is the constraint $S\succeq0$. For a teacher with $m^*$ units the authors give the threshold $\alpha=m^*+1$, by a heuristic argument and simulation.

### 10.3 Rules and facts

In the model of Farné, Boncoraglio and Zdeborová ([arXiv:2603.25579](https://arxiv.org/abs/2603.25579)) the inputs are standard Gaussian, a label is $\operatorname{sign}(w^*\cdot x)$ with probability $1-\varepsilon$ and a fair coin with probability $\varepsilon$, and $n=\alpha d$. The formulas below are transcribed from the paper, which derives them by the replica method. We did not rederive them.

A kernel $K(x\cdot x'/d)$ enters the solution through two numbers (their equation 31),
$$\mu_1^2=K'(0),\qquad\mu_\star^2=K(1)-K(0)-K'(0),$$
and only through the angle $\gamma=\arctan(\mu_1/\mu_\star)$. Any kernel with $\mu_\star>0$ recalls every fact as the ridge tends to zero. Kernel ridge regression at its best ridge recalls every fact exactly when the angle is at most
$$\gamma^{\rm opt}(\varepsilon)=\arctan\Bigl[\Bigl(\frac{\pi}{2(1-\varepsilon)^2}-1\Bigr)^{-1/2}\Bigr]$$
(their equation 40), a value that does not depend on $\alpha$. At that angle the best ridge is zero, so the fit that recalls everything is also the best for the rule. At a larger angle the best ridge is positive and some facts are lost. At a smaller one the facts are kept and the error on the rule is higher than it need be. With the best ridge the error on the rule falls as $\alpha^{-1/2}$ for the square loss, whatever the kernel (their equation 42), against $1/\alpha$ for the Bayes-optimal learner.

*Where the cells come from.* This reading is ours. It rests on a classical fact about kernel matrices in high dimension, due to El Karoui (Ann. Statist. 38, 2010), which we cite from memory and checked by simulation. For inputs with independent standard Gaussian coordinates and $n$ proportional to $d$, the off-diagonal arguments $x_a\cdot x_b/d$ are of order $1/\sqrt d$ and the diagonal ones are close to 1. Expanding $K$ to first order off the diagonal gives, in operator norm,
$$K\Bigl(\frac{XX^\top}{d}\Bigr)\ \approx\ \Bigl(K(0)+\frac{K''(0)}{2d}\Bigr)\mathbf 1\mathbf 1^\top+K'(0)\,\frac{XX^\top}{d}+\bigl(K(1)-K(0)-K'(0)\bigr)\,I.$$
The Gram matrix is that of a linear kernel of strength $\mu_1^2$, plus a constant, plus $\mu_\star^2$ times the identity. Everything in the kernel above first order has collapsed into the identity. For $K(t)=e^t$ and $n=2d$ the operator norm of the difference between the two sides was 0.67 at $d=400$ and 0.25 at $d=1600$, where the identity term has norm 0.72 and the matrix itself about $2d$.

The identity term is a ridge of size $\mu_\star^2$ on a linear regression. This is §5's statement that the unlearned part of every eigenvalue adds to the ridge, in the case where all of the kernel beyond its linear level is unlearned. An identity in the Gram matrix is also a feature that is nonzero at one training point and nowhere else. Its coefficient can be set to fit that point's label at no cost to any other prediction, on the training set or off it. Those features are the cells. The angle $\gamma$ compares the strength of the linear kernel with the size of the ridge the cells bring with them.

## 11. Attention as a matrix to be recovered

### 11.1 A bilinear score is a trace

The score of a pair of tokens is
$$x_a^\top W_Q^\top W_K\,x_b=\operatorname{tr}\bigl(M\,x_bx_a^\top\bigr),\qquad M=W_Q^\top W_K,$$
a linear measurement of $M$ by the matrix $x_bx_a^\top$. With tied weights $W_Q=W_K=W$ the product is $S=W^\top W$, symmetric and positive semidefinite. Tokens with independent standard Gaussian coordinates have $\mathbb E[x_bx_a^\top]=\delta_{ab}I$, and the attention-indexed model of Boncoraglio et al. ([arXiv:2506.01582](https://arxiv.org/abs/2506.01582), equations 1 and 2) subtracts that mean and rescales:
$$h_{ab}=\frac{x_a^\top Sx_b-\delta_{ab}\operatorname{tr}S}{\sqrt d}.$$
For one token this is $\operatorname{tr}(SZ)$ with $Z=(xx^\top-I)/\sqrt d$, the form in which Maillard et al. ([arXiv:2408.03733](https://arxiv.org/abs/2408.03733), equation 10) write the quadratic network of the last section. The matrix $Z$ is symmetric with mean zero, and its entries are far from independent. The solutions replace it by a symmetric matrix of independent Gaussian entries. Maillard et al. state as their Conjecture 4.1 that the replacement leaves the free entropy unchanged to leading order. Erba et al. ([arXiv:2505.17958](https://arxiv.org/abs/2505.17958), Appendix A.2) cite a theorem to that effect for the minimum of a convex training loss, under conditions on the target and the penalty that we did not check.

### 11.2 Weight decay on the factors

*Tied weights.* For $S=W^\top W$,
$$\lVert W\rVert_F^2=\operatorname{tr}W^\top W=\operatorname{tr}S=\sum_i s_i,$$
the sum of the eigenvalues of $S$, which are its singular values because $S\succeq0$. So
$$\min_W\ \Bigl[\ell(W^\top W)+\lambda\lVert W\rVert_F^2\Bigr]=\min_{S\succeq0,\ \operatorname{rank}S\le m}\ \Bigl[\ell(S)+\lambda\operatorname{tr}S\Bigr]$$
for any loss $\ell$ that depends on the weights through the product. When $m\ge d$ and $\ell$ is convex in $S$, the right side is a convex problem. The left side is not convex in $W$, and the equality is of the minimal values, not a statement about what gradient descent on $W$ finds.

*Separate keys and queries.* The nuclear norm $\lVert M\rVert_*$ is the sum of the singular values of $M$. The claim is
$$\lVert M\rVert_*=\min_{M=A^\top B}\ \tfrac12\bigl(\lVert A\rVert_F^2+\lVert B\rVert_F^2\bigr),$$
over factors with at least $\operatorname{rank}M$ rows. The nuclear norm is dual to the operator norm: $\lVert M\rVert_*=\max_{\lVert C\rVert_{\rm op}\le1}\operatorname{tr}(C^\top M)$. For any factorization and any such $C$,
$$\operatorname{tr}(C^\top A^\top B)=\langle AC,B\rangle\le\lVert AC\rVert_F\,\lVert B\rVert_F\le\lVert A\rVert_F\,\lVert B\rVert_F\le\tfrac12\bigl(\lVert A\rVert_F^2+\lVert B\rVert_F^2\bigr),$$
so the nuclear norm is at most the right side. For equality take the singular value decomposition $M=U\Sigma V^\top$ and the factors $A=\Sigma^{1/2}U^\top$, $B=\Sigma^{1/2}V^\top$, each with squared norm $\operatorname{tr}\Sigma$. The statement is Lemma 1 of Srebro, Rennie and Jaakkola (2004), given there without proof, and it is inside the proof of Lemma 5.1 of Recht, Fazel and Parrilo ([arXiv:0706.4138](https://arxiv.org/abs/0706.4138)).

### 11.3 A flat rate and a proportional one

The two penalties differ already when the matrix is observed directly. Let $A$ be symmetric with eigenvalues $a_i$, and minimize $\tfrac12\lVert S-A\rVert_F^2$ plus a penalty. Both penalties below depend on $S$ through its eigenvalues only, so the minimizer shares the eigenvectors of $A$, and its eigenvalues $s_i$ are found one at a time.

| Penalty | Arises from | $s_i$ | Fraction of $a_i$ kept |
|---|---|---|---|
| $\lambda\operatorname{tr}S$, with $S\succeq0$ | weight decay on the factor | $\max(a_i-\lambda,\,0)$ | $\max(1-\lambda/a_i,\,0)$ |
| $\tfrac\lambda2\lVert S\rVert_F^2$ | weight decay on the product | $a_i/(1+\lambda)$ | $1/(1+\lambda)$ |

The first charges $\lambda$ for each unit of eigenvalue. An eigenvalue below $\lambda$ is not worth its price and is set to zero, and one well above $\lambda$ is kept almost whole. The second charges in proportion to the square, keeps the same fraction of every eigenvalue, and sets none to zero. For comparison, kernel regression keeps the fraction $\lambda_i/(\lambda_i+\kappa)$ of mode $i$ (§5.3). That fraction grows with the eigenvalue as the first row's does, and it never reaches zero.

With measurements in place of direct observation, the trace-penalized problem is solved by alternating a gradient step on the loss with the first row's map. In the analysis of Erba et al. the corresponding step lowers each eigenvalue by a constant, cuts at zero and rescales (their equation 48). The description of the learned weights in Boncoraglio et al. ([arXiv:2509.24914](https://arxiv.org/abs/2509.24914), Claim 4.1) has the same shape: the matrix the weights build is distributed as
$$\eta\,\operatorname{ReLU}\bigl(S_0+\delta Z-\epsilon I\bigr),$$
where $S_0$ is the teacher's matrix, $Z$ is a symmetric Gaussian matrix, and the function acts on eigenvalues. We transcribed the formula from the paper's source and did not rederive it.

### 11.4 A spike in noise

Which of the teacher's eigenvalues survive in $S_0+\delta Z$ is a classical question about random matrices. Normalize $Z$ so that its eigenvalues fill the interval $[-2,2]$ as $d$ grows, with off-diagonal entries of variance $1/d$. Let $S_0=s\,vv^\top$ for a unit vector $v$. Then the largest eigenvalue of $S_0+\delta Z$, and the squared overlap of its eigenvector with $v$, converge to
$$\begin{cases}s+\dfrac{\delta^2}{s}\quad\text{and}\quad 1-\dfrac{\delta^2}{s^2},&s>\delta,\\[2ex]2\delta\quad\text{and}\quad0,&s\le\delta.\end{cases}$$
A spike weaker than the noise strength leaves no trace: the top eigenvalue sits at the edge of the bulk and its eigenvector is unrelated to $v$. A stronger spike appears above the bulk, pushed up by $\delta^2/s$, with an eigenvector tilted away from $v$. The same holds for finitely many spikes, each by its own strength. The transition is named after Baik, Ben Arous and Péché, who found it for covariance matrices (Ann. Probab. 33, 2005), and the form used here is in Benaych-Georges and Nadakuditi ([arXiv:0910.2120](https://arxiv.org/abs/0910.2120)). We cite both from memory and checked the formula by simulation. At $d=1500$ and $\delta=0.5$, a spike of $s=1$ gave an eigenvalue of 1.232 against the predicted 1.25 and an overlap of 0.744 against 0.75, a spike of $s=2$ gave 2.104 against 2.125 and 0.936 against 0.938, and a spike of $s=0.3$ gave 1.007, at the edge, with an overlap of 0.002.

Joined with the formula of §11.3, and the joining is ours, this says when the student has learned an eigenvalue $s$ of the teacher. The spike must exceed $\delta$, and its outlier must clear the threshold, $s+\delta^2/s>\epsilon$. The learned value is then $\eta\,(s+\delta^2/s-\epsilon)$, in a direction whose squared overlap with the teacher's is $1-\delta^2/s^2$.

### 11.5 The figure

The essay's figure solves both problems of §11.3 with measurements. The teacher is a symmetric matrix in dimension $d=48$ with eigenvalues $1,\tfrac12,\dots,\tfrac1{12}$ in random directions and zero elsewhere. The labels are $y=\operatorname{tr}\bigl(S^*(xx^\top-I)\bigr)$ plus Gaussian noise of standard deviation 0.25, where the labels themselves have standard deviation about 1.8. The factored student minimizes $\frac1{2n}\sum_\mu\bigl(y_\mu-\operatorname{tr}S(x_\mu x_\mu^\top-I)\bigr)^2+\lambda\operatorname{tr}S$ over $S\succeq0$, by the alternation described above with acceleration. By §11.2 its minimum is that of a student with at least $d$ hidden units and weight decay $\lambda$ on its weights. The product student minimizes the same loss with $\tfrac\lambda2\lVert S\rVert_F^2$ over symmetric $S$, a ridge regression solved in closed form. For each student and each sample size, $\lambda$ was taken from a grid as the value with the lowest test error, which is a choice no learner could make and favors neither. The test error is $\lVert S-S^*\rVert_F^2/\lVert S^*\rVert_F^2$, the error on fresh inputs relative to predicting zero.

| $n/d^2$ | 0.05 | 0.08 | 0.12 | 0.2 | 0.3 | 0.5 | 0.8 |
|---|---|---|---|---|---|---|---|
| factor | 0.59 | 0.48 | 0.29 | 0.13 | 0.055 | 0.022 | 0.011 |
| product | 0.88 | 0.84 | 0.80 | 0.63 | 0.48 | 0.14 | 0.042 |

These are single draws at one dimension, and they illustrate the mechanism without testing the asymptotic formulas. At $n=0.2\,d^2$ the factored student's matrix has rank 17, with the teacher's twelve directions and five small spurious ones, and the product student's has all 48 eigenvalues nonzero, the smallest at $-0.14$.

### 11.6 The width as a cut in rank

A quadratic student with $p<d$ hidden units builds a positive semidefinite matrix of rank at most $p$ (§10.2). Let the teacher's matrix have eigenvalues $s_i$ proportional to $i^{-\gamma}$ with $\gamma>1/2$. The matrix of rank $p$ nearest to it in Frobenius norm keeps the $p$ largest eigenvalues and their directions, and the squared distance is the tail
$$\sum_{i>p}s_i^2\ \propto\ \sum_{i>p}i^{-2\gamma}\ \approx\ \int_p^\infty x^{-2\gamma}\,dx=\frac{p^{\,1-2\gamma}}{2\gamma-1}.$$
At $\gamma=1.5$ the sum is 0.00452 for $p=10$ against 0.005 from the integral, and $4.95\times10^{-5}$ for $p=100$ against $5\times10^{-5}$. With the eigenvalues normalized to unit sum of squares, this is the error that Girardin et al. ([arXiv:2606.28242](https://arxiv.org/abs/2606.28242), their equation 71) find for a student with ample data, $n\gg d\,p^{2\gamma}$. That the trained student attains the best approximation of its rank is their result and not a consequence of this calculation.

For fewer samples, $pd\ll n\ll p^{2\gamma}d$, with small weight decay, they find $\Delta\,pd/n$ (their equation 89), where $\Delta$ is the variance of the label noise and $pd$ the number of weights. The two terms balance at $p^{2\gamma}\sim n/d$, the best width, and the error there is of order $(n/d)^{-1+1/(2\gamma)}$ up to the noise factor. That is the rate at the best weight decay in Defilippis et al. The balancing is our arithmetic, and it agrees with their equations 18 and 19.

*Sources.* Those of the essay, listed at its end, and in addition: Hastie, Montanari, Rosset and Tibshirani, "Surprises in high-dimensional ridgeless least squares interpolation", arXiv 1903.08560; Seeger, "PAC-Bayesian generalisation error bounds for Gaussian process classification", JMLR 3 (2002) 233–269; Baik, Ben Arous and Péché, "Phase transition of the largest eigenvalue for nonnull complex sample covariance matrices", Ann. Probab. 33 (2005); Benaych-Georges and Nadakuditi, "The eigenvalues and eigenvectors of finite, low rank perturbations of large random matrices", arXiv 0910.2120; El Karoui, "The spectrum of kernel random matrices", Ann. Statist. 38 (2010). The research notes, with the record of what was read in each source, are in the repository under `notes/research/`: `deep-learning-theory-dossier.md` (its Appendix B has the four roles and the first numerical checks), `deep-learning-theory-reading-pass.md` and `deep-learning-theory-essay-outline.md` (its section 7a has the check on MNIST).
