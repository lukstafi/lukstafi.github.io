# Reading pass for the deep learning theory essay

Status: 30 Nov 2026. A reading of the main results of the sources that `deep-learning-theory-essay-outline.md` leans on, which the dossier had mostly from abstracts. Nothing here is essay prose. The outline has been corrected from it. Cited from the outline as **RP**, with the appendix letter.

## How it was done

- Six readers, one per part of the essay, each a delegated agent of this session. Each read the main results of its sources in the locally saved texts, opened the PDF pages for formulas and theorem statements, and wrote notes with exact quotations and locations. The notes are Appendices A to F, unedited except for heading levels.
- Every quotation in the appendices was checked by script against the extracted source texts. All matched.
- This session then read for itself the passages behind the findings that change the essay most. Those are listed under "Checked by this session" below.
- Two sources that a reader could not retrieve were fetched afterwards from their authors' pages and read in part by this session: Schapire, Freund, Bartlett and Lee 1998, and Zhang 2005.

## Labels

- **[R]** read in the primary text by a delegated reader in this pass. Quotations machine-checked. The finding itself was not reread by this session.
- **[P]** read in the primary text by this session.
- "Reader's algebra" in an appendix marks a short derivation by the reader. It is not a statement of the source.

In the appendices, "S" is a temporary directory, and line numbers of the form "txt N" refer to files in it. They will not survive the session. Page, theorem and equation numbers are the durable locations.

## 1. What changes for the essay

The full lists of corrections head each appendix. These are the ones that alter a claim of the outline, grouped by how much they alter it.

### 1.1 Claims that were too strong

1. **"The order survived" needs its sense stated.** Belkin's survey argues that no bound of the form "training risk plus a capacity term" can be tight for a predictor that interpolates noisy labels: such performance "is incompatible with WYSIWYG bounds, independently of the nature of the capacity term". [P] The description-length bound has that form. So the order survives as a guarantee for short hypotheses. It does not account for harmless fitting of noise. That account is the spectral one. (Appendix E, correction 14.)
2. **Only the total learnability is exact.** Simon et al.'s Theorem 3.2 gives the sum. The ordering of modes by eigenvalue and the soft threshold are their equation 7, which they call nonrigorous. [R] The outline said the answer "is exact". (Appendix B, correction 2.)
3. **The single threshold is not new.** Simon et al. trace the risk estimator to "Sollich (2001)" and call the at-most-$n$-functions picture "recent folklore". [P] What they claim as new is the conservation law. The outline listed the threshold among what is new. (Appendix B, correction 8.)
4. **The edge of stability is a full-batch result.** Under SGD "the sharpness does not flatline at any value". [P] The central flow is, in its authors' words, "currently nonrigorous and is ultimately supported by experiments rather than mathematical proof". [P] The only theorem in that group is local and assumes progressive sharpening. [R] The outline said "practice sits at the threshold" and "obeys a flow". (Appendix D, corrections 1 and 2.)
5. **Kernel theory does not explain double descent and benign overfitting "at once".** Belkin et al.'s double descent is in model size at fixed sample size. The kernel theory's non-monotone curves are in sample size. Bartlett et al. find that a fixed power-law spectrum is benign only at exponent 1, and say that their assumptions "do not apply" to the tangent-kernel case. [P for the last quotation; R for the rest] (Appendix B, correction 7.)
6. **"No representation learning at infinite width" holds in one scaling.** It is the book's statement for its own parametrization. Yang and Hu's limit learns features at infinite width. Left unqualified, §7 contradicted §8. [R] (Appendix C, correction 7.)
7. **Barron's rate is dimension-free in the exponent only.** "If $C_f$ is exponentially large in $d$, then an exponentially large value of $n$ would be required". [P, from a scanned text] (Appendix F, correction 1.)
8. **"Non-vacuous" covers bounds of very different strength**, and the newest are not bounds on a stand-in in the old sense. Lotfi et al. 2024b bound post-training-quantized copies of deployed models, "without altering the pretraining procedure at all", and the bound covers "contexts seen at training" and "not … data with contexts that are different". [P] ImageNet top-1 error below 96.5 percent is among the non-vacuous results. [R] (Appendix E, corrections 1 and 7.)
9. **Several results in §8 are narrower than cited.** The statistical-query limit on gradient methods binds only when gradients are coarse relative to the batch. The $n^{O(k)}$ steps for parities are an empirical finding on small instances. Mingard et al.'s posterior is the fixed-kernel one. Ghorbani et al.'s network result is an approximation theorem. Fully connected networks can do better in the lazy regime. [R] (Appendix F, corrections 3 to 8.)

### 1.2 Claims that were mis-sourced or mis-stated

1. **The trace form of $\kappa$ is in the literature.** Atanasov et al. state it (their equation 26), and Wei et al. make it a hypothesis they call the "local Marchenko-Pastur law". [P for both passages; R for the matching of conventions] The dossier's Appendix B.3 presented it as this project's inference with an unchecked identification. Neither source calls it the Silverstein equation. This settles the first of the two unchecked items of the dossier's §8. (Appendix B, correction 1.)
2. **Kernel ridge regression and the Gaussian-process posterior mean agree when $\sigma^2=n\lambda$** in Kanagawa et al.'s convention, where the ridge objective averages the errors. [P] In the outline's convention, with $(K+\delta)^{-1}$, the ridge $\delta$ is the noise variance. The convention must be said. (Appendix A, correction 1.)
3. **Constancy of the kernel.** Jacot et al.'s theorem is for widths taken to infinity in sequence, gradient flow, smooth activations and a bounded time interval. The statement for all time, discrete steps and squared loss is Lee et al. 2019. The Gaussian-process limit at initialization is derived, not proved, in Lee et al. 2018. [R] (Appendix A, corrections 5 and 9.)
4. **Which eigenmodes.** The modes that govern training are those of the Gram matrix on the sample, and they depend on the sampled inputs. Only the population modes are independent of the sample. The outline said the eigenmodes "do not depend … on the sample". [R] (Appendix A, correction 2.)
5. **The prior's "cost".** The norm identity holds. As a negative log density it is literal only for finitely many modes: a draw from the prior lies outside the kernel's function space with probability one. [R] (Appendix A, correction 3.)
6. **Howard et al. do not obtain "the same shift".** Their flow has a sharp cutoff, and they call the relation to $\kappa$ "similar". Atanasov et al. and Howard et al. also integrate out different things: sample fluctuations in one, kernel modes in the other. [P for "similar"; R for the rest] (Appendix B, corrections 3 and 4.)
7. **The PAC-Bayes divergence.** The outline's formula is the special case of Seeger's equation 11 for the regression posterior (reader's algebra, agreeing with this session's derivation). Seeger's theorem is for classification. He calls the extension to unbounded losses challenging "even in the special case of Gaussian process regression". [P] (Appendix B, correction 6.)
8. **The teaching example T5.** Schoenholz et al.'s framework "does not apply to unbounded activations, such as rectified linear units". [P] For a ReLU network the variance map is already linear, with a line of fixed points at criticality, so there is nothing to linearize. The picture of a nonlinear map with a fixed point and a diverging depth scale is the tanh case. The trainability claim is a hypothesis tested by experiment, with trainable depth about six times the depth scale. [R] (Appendix C, corrections 1 to 3.)
9. **The teaching example T6.** The exact result for a deep linear network is an excess of $[(1+2/n)^{\ell-1}-1]$ times the squared two-point function, which is $2(\ell-1)/n$ at leading order and $e^{2r}-1$ in the double limit with $r=L/n$. It is not linear in $L/n$. [R] (Appendix C, correction 4.)
10. **Margins.** Norm-based bounds correlate negatively with generalization in Jiang et al. (the spectral bound: $\tau=-0.537$), but the margin itself correlates weakly positively. Belkin's "implausible" is about data-dependent bounds for interpolating predictors, on the evidence of kernel experiments. [P for the figure and the passage; R for the tables] (Appendix E, corrections 3 and 4.)
11. **Tikhonov's theorem is not "the method" at the edge of stability.** The central flow averages over two timescales, and no source uses that theorem. What is monotone along the flow is the loss at the time-averaged weights, not the time-averaged loss. The modified loss of Smith et al. is reported to fail at the edge. [R] (Appendix D, corrections 3 and 4.)
12. **The Nexus preprint.** "Same loss" is validation loss matched to within 0.01 by tuning one hyperparameter. At the largest scale the loss gap is 0.004 against an out-of-distribution gain of 0.012. The data are in-house. The paper cites a peer-reviewed precedent for the same claim: Liu, Xie, Li and Ma, "Same pre-training loss, better downstream: Implicit bias matters for language models", ICML 2023, which was not read. [R] (Appendix D, correction 6.)

### 1.3 Additions

1. **The boosting observation, from its source.** "The test error of the generated classifier usually does not increase as its size becomes very large, and often is observed to decrease even after the training error reaches zero." In the paper's example the training error is zero after five rounds and "the test error continues to drop" from 8.4 percent to 3.1 percent at round 1,000. (Schapire, Freund, Bartlett and Lee 1998, abstract and introduction.) [P]
2. **The classical effective dimension, from its source.** Zhang 2005 defines "a scale-sensitive effective dimension", $D_\lambda=\operatorname{tr}\bigl[(\mathbb E\,\psi\psi^\top+\lambda I)^{-1}\,\mathbb E\,\psi\psi^\top\bigr]$ (his equation 8). [P] In the kernel's eigenbasis this is $\sum_i\lambda_i/(\lambda_i+\lambda)$. So the equation that defines $\kappa$ reads $n=D_\kappa+\delta/\kappa$: the sample size equals the classical effective dimension at the scale the sample itself sets. [I]
3. **Wilson's paper has the soft count too**, applied to the Hessian, and does not join it to his bound. Bartlett, Montanari and Rakhlin's "effective dimension" is a different, hard-threshold quantity, and they end by asking what the proper definition is. [R] (Appendix E, corrections 12 and 13.)
4. **Constants and formulas for the companion.** Critical initialization for ReLU is bias variance 0 and weight variance $2/n$ in the book's normalization. The coefficient of $\ell/n$ is 2 for linear networks, 5 for ReLU and 2/3 for the tanh class. Hanin and Nica's theorem gives $\exp(5\beta)$ for the diagonal kernel entry of a ReLU network, with $\beta$ the ratio of depth to width. The modified loss has coefficient $\epsilon/4$ for full-batch descent and $\epsilon/(4m)$ per epoch of shuffled SGD. The diagonal linear network's regularizer is given in Appendix F. [R]

## 2. Checked by this session

Passages this session read in the source texts after the readers reported, each confirming the reader: Kanagawa et al. Proposition 3.6; Lotfi et al. 2024b on post-training quantization and on contexts; Wilson's Appendix A on the newest bounds; Finzi et al. on what the bound does not explain; Barron on the constant; Cohen et al. on SGD; Simon et al. on Sollich and on folklore; Howard et al. on "similar"; Bartlett et al. on the tangent-kernel case; Schoenholz et al. on unbounded activations; Jiang et al.'s $\tau=-0.537$; the central-flows paper's limitations; Seeger on regression; the Nexus paper on choosing its hyperparameter; Belkin on bounds for interpolating predictors; Atanasov et al.'s equation 26; Wei et al.'s hypothesis; Schapire et al. 1998; Zhang 2005.

Not checked by this session: everything else in the appendices. The readers' tables of numbers, theorem conditions and reader's algebra are [R].

## 3. Still unread

- Proofs and most appendices of every paper.
- Kopitkov and Indelman 2020, and Liu, Xie, Li and Ma 2023: not among the sources.
- Valiant 1984, Kimeldorf and Wahba 1970, Craven and Wahba 1978, Caponnetto and De Vito 2007, Kearns and Valiant 1994, Blum and Rivest 1992, Gardner 1988, Seung, Sompolinsky and Tishby 1992: records only.
- Roberts, Yaida and Hanin: chapters 7 to 9 and parts of chapter 5. Atanasov et al.: sections IV and V. Howard et al.: section V. Hastie et al.: section 4 onward. Simon et al.: appendices C to F.
- Finzi et al.'s bound values exist only in a figure and were read off the plot by the reader.
- Schapire et al. 1998 and Zhang 2005 were read by this session in their abstracts and the passages quoted, not in full.


---

## Appendix A. Reader's notes: the solved case (outline §4)

Conventions. "txt L" is a line number in `txt2/<id>.txt`; "p." is the PDF page as printed. Quotations are copied from the .txt files (line breaks replaced by one space). Formulas are given outside quotations and were checked against the PDF pages named. Statements marked "(my rearrangement)" or "(my inference)" are not in the source.

### Corrections the outline needs

1. **§4, "The ridge is the noise variance."** Kanagawa et al. state the equivalence as $\sigma^2 = n\lambda$ (Proposition 3.6, pp. 21–22), because their ridge objective averages the squared errors: $\frac1n\sum_i (f(x_i)-y_i)^2 + \lambda\|f\|^2_{\mathcal H_k}$ (eq. 23, p. 19). In their normalization the ridge is the noise variance divided by $n$ (Remark 3.9: $\lambda=\sigma^2/n$). "The ridge is the noise variance" holds only if the data term is a sum. The outline uses per-sample rates $\mu_j/n$ elsewhere, so the factor $n$ must be fixed one way and said.

2. **§4, "They do not depend on the labels or on the sample."** For the modes that govern training this contradicts Jacot et al. Their modes are the kernel principal components of the data, eigenfunctions of an operator built from the empirical input distribution of the finite training set (§5, pp. 6–7; $p^{in}$ is "the empirical distribution on a finite dataset", §2, p. 3). They depend on the sampled inputs, not on the labels. Only the population (Mercer) eigensystem is sample-free, and it depends on the measure $\nu$ (Kanagawa Remark 4.1, p. 30). The next bullet's $\mu_1\ge\dots\ge\mu_n$ "on $n$ points" are sample-dependent too. Say which eigensystem is meant in each sentence.

3. **§4, "costs $\sum_i c_i^2/(2\lambda_i)$ under the prior, which is half its squared norm in the kernel's function space"; M6b "the prior cost".** The norm identity is supported (Theorem 4.2, p. 30, after a change of variable, see below). The reading as a cost under the prior is not in Kanagawa §3–4 (not found), and the paper says what blocks a literal reading: a draw from the prior lies in the kernel's function space with probability 0 when that space is infinite-dimensional (Corollary 4.10, p. 34), and the truncation to $m$ modes has expected squared norm $m$ (Remark 4.9, p. 34). The cost is a negative log density only for finitely many modes (or on the $n$ training points); in infinite dimension it is finite only on a set of prior probability zero. The posterior mean does lie in the function space (Remark 3.8, p. 22).

4. **§4, "The slowest rate $\mu_n/n$ is the PL constant (Liu, Zhu and Belkin …)".** Three weakenings. (a) Liu, Zhu and Belkin use the summed loss $\frac12\|F(w)-y\|^2$ and the unnormalized kernel $K(w)=DF(w)DF(w)^T$; their constant is $\lambda_{\min}(K(w))$ with no $1/n$ (eq. 4, p. 3; Theorem 1, p. 8). The $1/n$ is the outline's normalization. (b) Theorem 1 is a sufficient condition: the loss is $\mu$-PL* wherever $\lambda_{\min}(K(w))\ge\mu$. The converse is only Proposition 3 (if $\lambda_{\min}=0$ the condition fails for some $y$). "Is the PL constant" should be "is a PL constant" or "bounds it from below, for every label vector". (c) The paper is inconsistent by a factor 2: the definition (eq. 3, p. 3) reads $\|\nabla L\|^2\ge\mu L$, the proof of Theorem 1 (p. 8) establishes $\frac12\|\nabla L\|^2\ge\mu L$. State the convention used.

5. **§4, "in the infinite-width limit the kernel 'stays constant during training' (Jacot et al.)"; M6.** The quotation is exact, but the theorem is narrower than the sentence: widths taken to infinity one after another (appendix, p. 11), gradient flow not gradient descent, the $1/\sqrt{n_\ell}$ parametrization with standard normal parameters, a Lipschitz twice-differentiable nonlinearity with bounded second derivative, and a bounded time interval $[0,T]$ (Theorem 2, p. 6). The experiments use ReLU, which the theorem does not cover. Constancy for all $t\ge0$, discrete gradient descent and a joint width $n$ are Lee et al. 2019 (Theorem 2.1, p. 6, labelled "Informal"; formal versions Theorems G.1, G.2, G.4), for squared loss, learning rate below $2/(\lambda_{\min}(\Theta)+\lambda_{\max}(\Theta))$ and $\lambda_{\min}(\Theta)>0$. Attribute the all-time statement to Lee et al., not Jacot et al.

6. **§4, "Only the mean prediction is a posterior mean."** Lee et al. 2019 do not say this (not found). The source for it is Jacot et al., p. 7: the mean term "is the maximum-a-posteriori" estimate under a Gaussian prior with the limiting tangent kernel, with noise-free conditions. Two conditions the outline should carry: the mean is over random initializations, where the initial function is a centered Gaussian process; a single trained network differs from kernel regression by a term in the initial function that vanishes only on the training points (Jacot p. 7; Lee eq. 11, p. 4). And the Gram matrix must be invertible; Jacot et al. prove positive-definiteness only for data on the unit sphere, a non-polynomial Lipschitz nonlinearity and depth $L\ge2$ (Proposition 2, p. 6).

7. **§4, "The trained ensemble is not a Bayesian posterior either".** The quotation is exact (contributions list, p. 2). The body adds two exceptions the outline omits: training only the readout layer does sample the posterior of the initialization Gaussian process (§2.3.1, p. 5; SM §D), and footnote 10 (p. 5) excepts the case where the two kernels agree up to a scalar.

8. **§4, "'most (but not all)'" if the essay uses the phrase.** In Liu, Zhu and Belkin it refers to a heuristic parameter-counting argument for generic over-parameterized systems ("we argue", "we expect"), not to a theorem and not to networks specifically. What is proved for wide networks is a ball of any fixed radius $R$ around a Gaussian initialization, at width $\tilde\Omega\big(nR^{6L+2}/(\lambda_0-\mu\rho^{-2})^2\big)$ (Theorem 4, p. 13), with twice-differentiable activations (ReLU excluded) and $\lambda_0>0$ assumed.

9. **§4, "At initialization a wide network is a Gaussian process (Lee et al. 2018)".** Lee et al. 2018 derive this by a central-limit argument with widths taken to infinity in succession, under an assumption that the central limit theorem applies (footnote 1, p. 1). There is no theorem or proof in the paper. Lee et al. 2019 cite it "for more details" and cite Matthews et al. and Novak et al. "for a formal treatment" (p. 5). Jacot et al. give a proof for their setup (Proposition 1, appendix A.1). The single-hidden-layer result is credited to Neal.

10. **§4, "Stopping early acts like a ridge" [I].** Jacot et al. offer the mode decomposition as "a motivation for the use of early stopping"; their ridge statement is about $t\to\infty$ (ridge going to zero). Chizat et al. say only that "early stopping is a form of regularization". None of the seven sources states a ridge-equivalent of a stopping time. Keep it marked as the essay's own.

11. **§4, "Training is then linear (Lee et al. 2019)".** Linear in the parameters (first-order Taylor expansion) and proved for squared loss only (Theorems 2.1, 2.2). The function obeys a linear differential equation only for least squares (Jacot §5). Lee et al. use the total loss, so their equation has no $1/n$ (footnote 6, p. 3); M6's $\dot f=-\Theta(f-y)/n$ is Jacot's normalization.

12. **§4 quotation of Kanagawa.** The outline capitalizes "The estimator"; the source has "the estimator" mid-sentence (abstract). The Kimeldorf–Wahba credit is supported (introduction, p. 3).

13. **M7, "exact roles".** Du et al.'s rate is governed by $\lambda_0=\lambda_{\min}(H^\infty)$, where $H^\infty$ is the limiting Gram matrix for training the first layer only of a two-layer ReLU network; the bound is an inequality with rate $\lambda_0$, obtained from $\lambda_{\min}(H(t))\ge\lambda_0/2$ along the path. Exactness holds for the fixed-kernel linear system, not for these finite-width theorems.

---

#### Jacot, Gabriel, Hongler, 2018 (v4, 2020), 1806.07572

Read: abstract, §1–§7 (pp. 1–9) in full; appendix opening and statements of Proposition 1, Theorems 1 and 2, Lemma 1 (pp. 11–14; txt L696–945). PDF pp. 5–7 checked for formulas. Appendix proofs A.2–A.4 not read in detail.

What it establishes:
- Setup (§2, pp. 2–3). Fully connected, layers $0..L$, parameters i.i.d. $\mathcal N(0,1)$, preactivations $\tilde\alpha^{(\ell+1)}=\frac{1}{\sqrt{n_\ell}}W^{(\ell)}\alpha^{(\ell)}+\beta b^{(\ell)}$ (the "NTK" parametrization; Remark 1 contrasts it with LeCun initialization). Nonlinearity Lipschitz, twice differentiable, bounded second derivative. Input distribution is the empirical measure on a finite dataset.
- Proposition 1 (p. 5; appendix p. 11): at initialization, as $n_1,\dots,n_{L-1}\to\infty$, outputs tend in law to i.i.d. centered Gaussian processes with covariance $\Sigma^{(L)}$, $\Sigma^{(1)}(x,x')=\frac1{n_0}x^Tx'+\beta^2$, $\Sigma^{(L+1)}(x,x')=\mathbb E_{f\sim\mathcal N(0,\Sigma^{(L)})}[\sigma(f(x))\sigma(f(x'))]+\beta^2$. Lipschitz nonlinearity. The appendix restates it with "sequentially".
- Theorem 1 (p. 5): at initialization, Lipschitz nonlinearity, same limit, the tangent kernel converges in probability to a deterministic kernel $\Theta^{(L)}_\infty\otimes Id_{n_L}$ with $\Theta^{(1)}_\infty=\Sigma^{(1)}$, $\Theta^{(L+1)}_\infty=\Theta^{(L)}_\infty\dot\Sigma^{(L+1)}+\Sigma^{(L+1)}$, $\dot\Sigma^{(L+1)}=\mathbb E[\dot\sigma(f(x))\dot\sigma(f(x'))]$.
- Theorem 2 (p. 6): nonlinearity Lipschitz, twice differentiable, bounded second derivative. For any $T$ such that $\int_0^T\|d_t\|_{p^{in}}dt$ stays stochastically bounded, as $n_1,\dots,n_{L-1}\to\infty$, $\Theta^{(L)}(t)\to\Theta^{(L)}_\infty\otimes Id_{n_L}$ uniformly for $t\in[0,T]$. Training is the continuous-time flow $\partial_t\theta_p=\langle\partial_{\theta_p}F^{(L)},d_t\rangle_{p^{in}}$, for a general "training direction" $d_t$; any cost whose direction satisfies the integral condition. Least squares satisfies it (§5, p. 6).
- Limit order: sequential. Appendix p. 11 (txt L700–702): first $n_1\to\infty$, then $n_2$, and so on.
- Positive-definiteness (Proposition 2, p. 6): for a non-polynomial Lipschitz nonlinearity, the limiting kernel restricted to the unit sphere is positive-definite if $L\ge2$. For other data it is postulated ("It seems natural to postulate", p. 6).
- Least squares (§5, pp. 6–7). Cost $C(f)=\frac12\|f-f^*\|^2_{p^{in}}=\frac12\mathbb E_{x\sim p^{in}}\|f(x)-f^*(x)\|^2$. Kernel gradient flow $\partial_t f_t=\Phi_K(\langle f^*-f,\cdot\rangle_{p^{in}})$, solution $f_t=f^*+e^{-t\Pi}(f_0-f^*)$, with $\Pi(f)_k(x)=\frac1N\sum_{i=1}^N\sum_{k'}f_{k'}(x_i)K_{kk'}(x_i,x)$. Trajectory $f_t=f^*+\Delta^0_f+\sum_{i=1}^{Nn_L}e^{-t\lambda_i}\Delta^i_f$ where $\lambda_i$ are eigenvalues of $\Pi$ (so they carry the $1/N$) and the eigenfunctions are the kernel principal components of the data.
- Limit $t\to\infty$ (p. 7), assuming the Gram matrix invertible: $f_{\infty,k}(x)=\kappa_{x,k}^T\tilde K^{-1}y^*+\big(f_0(x)-\kappa_{x,k}^T\tilde K^{-1}y_0\big)$. First term: MAP estimate under prior $\mathcal N(0,\Theta^{(L)}_\infty)$ with conditions $f_k(x_i)=f^*_k(x_i)$, equal to kernel ridge regression as the regularization goes to zero. Second term: centered Gaussian whose variance vanishes on the data.
- Proved versus observed. Proved: Proposition 1, Theorems 1 and 2, Proposition 2; the least-squares solution is exact algebra for kernel gradient flow. Observed numerically (§6, pp. 7–9), all with ReLU, $\beta=0.1$, learning rate 1.0, scalar output: (i) Fig. 1, depth $L=4$, widths 500 and 10000, 10 initializations, kernel at $t=0$ and after 200 steps; the kernel "inflates", less for the wider network. (ii) Fig. 2, widths 50 and 1000, 10 initializations, 4 points on the unit circle, 1000 steps; compared with limiting Gaussian percentiles approximated at width 10000. (iii) MNIST, $N=512$ digits, kernel from width 10000, first three eigenvalues $\lambda_1=0.0457$, $\lambda_2=0.00108$, $\lambda_3=0.00078$ (§6.3, p. 8); widths 100, 1000, 10000; wider networks deviate less from the straight line; smaller networks converge faster.

Quotations:
- "While the NTK is random at initialization and varies during training, in the infinite-width limit it converges to an explicit limiting kernel and it stays constant during training." (abstract, p. 1; txt L21–23)
- "Our second key result is that the NTK stays asymptotically constant during training." (§4.2, p. 6; txt L317)
- "This leads to much simpler proofs, but our results could in principle be strengthened to the more general setting" (appendix, p. 11; txt L701–702; said of the sequential limit)
- "While these smoothness assumptions greatly simplify the proofs of our results, they do not seem to be strictly needed for the results to hold true." (footnote 1, p. 2; txt L95–96)
- "The convergence is indeed faster along the eigenspaces corresponding to larger eigenvalues" (§5, p. 7; txt L412–413)
- "Early stopping hence focuses the convergence on the most relevant kernel principal components, while avoiding to fit the ones in eigenspaces with lower eigenvalues" (§5, p. 7; txt L413–415)
- "The first term, the mean, has an important statistical interpretation: it is the maximum-a-posteriori" (§5, p. 7; txt L429)
- "Equivalently, it is equal to the kernel ridge regression (22) as the regularization goes to zero" (§5, p. 7; txt L433–434)
- "we take the ReLU nonlinearity" (§6, p. 7; txt L440)
- "After 200 steps of training, we observe that the NTK tends to “inflate”." (§6.1, p. 8; txt L506–507)
- "A surprising observation is that smaller networks appear to converge faster than wider ones." (§6.3, p. 9)

Bears on the outline:
- §4 bullet 2, "stays constant during training": supports the quotation; weakens the unqualified sentence (correction 5).
- §4, "Residual mode $j$ is fitted at rate $\mu_j/n$, the strongest first (Jacot et al.)": supports. The rate is the eigenvalue of $\Pi$, which is the Gram eigenvalue over $N$, under gradient flow on the mean half-squared loss.
- §4, weight-displacement bullet, "The change it makes to the function, from the function's values at initialization, is the posterior mean given the residual targets": supported by the $t\to\infty$ formula, since $f_\infty-f_0=\kappa^T\tilde K^{-1}(y^*-y_0)$ (my rearrangement of the p. 7 formula). The words "least displacement" are not in this paper.
- §4, "Only the mean prediction is a posterior mean": this paper is the source (correction 6).
- §4, "does not depend ... on the sample": contradicts for the training modes (correction 2).
- §4, early stopping as a ridge: weakens (correction 10).
- M6: the form $\dot f=-\Theta(f-y)/n$ matches this paper's normalization. The sketch of constancy can cite Remark 4 (p. 6) and Lemma 1 (p. 14): individual activations and weights move by an amount that vanishes with width.

Not found or open:
- Any statement for discrete gradient descent, for a joint (non-sequential) limit, or for unbounded time at finite width: not found.
- A proof that the theorems hold for ReLU: not found (footnote 1 conjectures it).
- A ridge-equivalent of a stopping time: not found.

---

#### Lee, Xiao, Schoenholz, Bahri, Novak, Sohl-Dickstein, Pennington, 2019, 1902.06720

Read: abstract and §1–§2.5 (pp. 1–7; txt L1–500); Fig. 1 and Fig. 2 captions; SM §D opening and closing (txt L1620–1690); SM §G assumptions and statements of Lemma 1, Theorems G.1, G.2, G.4 (txt L1923–2130, L2420–2440); statement of Theorem H.1 (txt L2470–2490). PDF pp. 4–6 checked for formulas. §3 experiments beyond the two figure captions, SM §B (cross-entropy, momentum), §C, §E, §F and proofs not read.

What it establishes:
- Setup (§2.1, p. 3). NTK parametrization $W^{l}_{ij}=\frac{\sigma_\omega}{\sqrt{n_l}}\omega^l_{ij}$, $b^l_j=\sigma_b\beta^l_j$, trainable variables standard normal (eq. 1). Total loss, not average (footnote 6). Gradient flow: $\dot f_t(\mathcal X)=-\eta\hat\Theta_t(\mathcal X,\mathcal X)\nabla_{f_t(\mathcal X)}\mathcal L$ (eq. 3, p. 4).
- Linearized network $f^{lin}_t(x)=f_0(x)+\nabla_\theta f_0(x)\,\omega_t$, $\omega_t=\theta_t-\theta_0$ (eq. 5, p. 4). For squared loss, closed forms (eqs. 8–11, p. 4): $\omega_t=-\nabla_\theta f_0(\mathcal X)^T\hat\Theta_0^{-1}(I-e^{-\eta\hat\Theta_0t})(f_0(\mathcal X)-\mathcal Y)$; $f^{lin}_t(x)=\mu_t(x)+\gamma_t(x)$ with $\mu_t(x)=\hat\Theta_0(x,\mathcal X)\hat\Theta_0^{-1}(I-e^{-\eta\hat\Theta_0t})\mathcal Y$ and $\gamma_t(x)=f_0(x)-\hat\Theta_0(x,\mathcal X)\hat\Theta_0^{-1}(I-e^{-\eta\hat\Theta_0t})f_0(\mathcal X)$.
- Corollary 1 (p. 5): as width goes to infinity, for every test point and $t\ge0$, $f^{lin}_t$ converges in distribution to a Gaussian with mean $\mu(\mathcal X_T)=\Theta(\mathcal X_T,\mathcal X)\Theta^{-1}(I-e^{-\eta\Theta t})\mathcal Y$ (eq. 14) and covariance (eq. 15) $\Sigma=\mathcal K(\mathcal X_T,\mathcal X_T)+\Theta(\mathcal X_T,\mathcal X)\Theta^{-1}(I-e^{-\eta\Theta t})\mathcal K(I-e^{-\eta\Theta t})\Theta^{-1}\Theta(\mathcal X,\mathcal X_T)-\big(\Theta(\mathcal X_T,\mathcal X)\Theta^{-1}(I-e^{-\eta\Theta t})\mathcal K(\mathcal X,\mathcal X_T)+h.c.\big)$, where $\mathcal K$ is the kernel of the network at initialization and $\Theta$ the limiting tangent kernel. Limit $\lim_{t\to\infty}\lim_{n\to\infty}$ (eq. 16): mean $\Theta(\mathcal X_T,\mathcal X)\Theta^{-1}\mathcal Y$, covariance $\mathcal K(\mathcal X_T,\mathcal X_T)+\Theta(\mathcal X_T,\mathcal X)\Theta^{-1}\mathcal K\Theta^{-1}\Theta(\mathcal X,\mathcal X_T)-(\Theta(\mathcal X_T,\mathcal X)\Theta^{-1}\mathcal K(\mathcal X,\mathcal X_T)+h.c.)$.
- Theorem 2.1 (p. 6, labelled "Informal"): $n_1=\dots=n_L=n$, $\lambda_{\min}(\Theta)>0$, squared loss, gradient descent with $\eta<\eta_{critical}:=2(\lambda_{\min}(\Theta)+\lambda_{\max}(\Theta))^{-1}$ or gradient flow, $\|x\|_2\le1$; with probability arbitrarily close to 1, $\sup_{t\ge0}\|f_t(x)-f^{lin}_t(x)\|_2$, $\sup_{t\ge0}\|\theta_t-\theta_0\|_2/\sqrt n$, $\sup_{t\ge0}\|\hat\Theta_t-\hat\Theta_0\|_F$ are all $O(n^{-1/2})$ as $n\to\infty$ (eq. 17). Unbounded time.
- Theorem 2.2 (p. 6): if $\eta<\eta_{critical}$, for $\|x\|_2\le1$, as $n\to\infty$, $f_t(x)$ converges in distribution to the Gaussian of eqs. 14–15.
- Formal versions (SM §G): Assumptions 1–4 are equal widths, the analytic kernel full-rank with $\eta_{critical}=2(\lambda_{\min}+\lambda_{\max})^{-1}$, training set in a compact set with distinct inputs, and an activation with bounded $|\phi(0)|$, bounded derivative and Lipschitz derivative (eq. S38). Theorem G.1 (standard parametrization, learning rate $\eta_0/n$): residual $\le(1-\eta_0\lambda_{\min}/3)^tR_0$ and $\sup_t\|\hat\Theta_0-\hat\Theta_t\|_F\le\frac{6K^3R_0}{\lambda_{\min}}n^{-1/2}$ with probability $\ge1-\delta_0$ for $n\ge N$. Theorem G.4 is the NTK-parametrization analogue.
- Mean at infinite time versus kernel regression: yes, the mean over initializations equals $\Theta(\mathcal X_T,\mathcal X)\Theta^{-1}\mathcal Y$ (eq. 16), which is ridgeless kernel regression with the tangent kernel (the paper does not use the words "kernel regression"; grep finds none). Conditions: squared loss, $\Theta$ invertible, $\eta<\eta_{critical}$, and the mean taken over the initial function, a centered Gaussian. For one network the extra term $\gamma_t$ (eq. 11) remains; it vanishes on training inputs as $t\to\infty$ and vanishes everywhere only if $f_0\equiv0$ (my inference from eqs. 10–11).
- Training only the readout layer: the tangent kernel converges to $\mathcal K$ and the $t\to\infty$ distribution is the posterior of the initialization Gaussian process (§2.3.1, p. 5; SM §D).
- Observed: Fig. 1 (p. 6), three-hidden-layer ReLU networks, $\eta=1.0$, MNIST subset $|\mathcal D|=128$, after $T=2^{17}$ steps; change in kernels "upper bounded by" $O(1/\sqrt n)$ "but is closer to" $O(1/n)$. Fig. 2 (p. 7): ensemble of 100 networks, 3 hidden layers of width 8192, tanh, $\sigma_w^2=1.5$, no bias, $\eta=0.5$, $|\mathcal D|=128$.

Quotations:
- "as the width becomes large, the neural network can be effectively replaced by its first-order Taylor expansion with respect to its parameters at initialization." (§1, p. 1; txt L36–38)
- "while both methods generate draws from a GP, gradient descent does not generate samples from the posterior of any probabilistic model." (§1 contributions, p. 2; txt L65–67)
- "Equations 14 and 15 do not admit an interpretation corresponding to the posterior sampling of a probabilistic model" (§2.3.1, p. 5; txt L324–325)
- "One possible exception is when the NNGP kernel and NTK are the same up to a scalar multiplication. This is the case when the activation function is the identity function and there is no bias term." (footnote 10, p. 5; txt L334–335)
- "from GD training does not generally correspond to a Bayesian posterior" (§2.3.1, p. 6; txt L442)
- "Therefore, in the infinite width case, the optimized neural network is performing posterior sampling if only the readout layer is being trained." (SM §D; txt L1684–1685)
- "This stability was first observed and proved in [13] in the gradient flow and sequential limit" (§2.4, p. 6; txt L460; [13] is Jacot et al.)
- "To simplify the notation for later equations, we use the total loss here instead of the average loss" (footnote 6, p. 3; txt L181)
- "We note that linearization result holds both in standard and NTK parameterization" (§1, p. 2; txt L72–73)

Bears on the outline:
- §4, "Training is then linear (Lee et al. 2019)": supports, for squared loss, with the conditions of correction 11.
- §4, first caution, "this prior is not the distribution of the network at initialization, which is a Gaussian process with a different kernel": supports ($\mathcal K$ versus $\Theta$, eqs. 12–16), with the footnote-10 exception.
- §4, the quotation "gradient descent does not generate samples from the posterior of any probabilistic model": exact. Weakened by the readout-only case and footnote 10 (correction 7).
- §4, "Only the mean prediction is a posterior mean": the formula in eq. 16 supports it by comparison with eq. 13 (my inference); the paper does not say it (correction 6).
- §4, weight-displacement bullet: eq. 8 gives the trained displacement $\omega_\infty=-\nabla_\theta f_0(\mathcal X)^T\hat\Theta_0^{-1}(f_0(\mathcal X)-\mathcal Y)$; that this is the least-norm solution is not stated in the paper.
- M7 and §6: the step-size threshold in the theorem is $2/(\lambda_{\min}(\Theta)+\lambda_{\max}(\Theta))$, for the total loss in NTK parametrization, not $2/\lambda_{\max}$.

Not found or open:
- "minimum norm", "least norm", "kernel regression", "ridge": not found in the text.
- A theorem for losses other than squared loss: not found in what I read (§2.5 says of SM §B "we derive corresponding results" for cross-entropy and momentum; not read).
- A statement that the mean is a posterior mean: not found.

---

#### Lee, Bahri, Novak, Schoenholz, Pennington, Sohl-Dickstein, 2018, 1711.00165

Read: abstract, §1, §2.1–§2.5, §3 description and performance paragraphs (pp. 1–7; txt L1–520); opening of Appendix C (txt L1017–1030). PDF pp. 4–5 checked for formulas. §3.2 on signal propagation, appendices not read.

What it establishes:
- Derivation, not theorem. One hidden layer (§2.2, p. 3): the output is a sum of i.i.d. terms, so by the central limit theorem it is Gaussian as $N_1\to\infty$; any finite collection of inputs is jointly Gaussian; hence a Gaussian process. Credited to Neal (1994) and Williams (1997).
- Deep case (§2.3, p. 4): by induction, taking widths to infinity in succession. Weights have variance $\sigma_w^2/N_l$, biases $\sigma_b^2$.
- Kernel recursion (eqs. 4–6, p. 4): $K^l(x,x')=\sigma_b^2+\sigma_w^2\,\mathbb E_{z^{l-1}_i\sim\mathcal{GP}(0,K^{l-1})}[\phi(z^{l-1}_i(x))\phi(z^{l-1}_i(x'))]$, written $K^l(x,x')=\sigma_b^2+\sigma_w^2F_\phi(K^{l-1}(x,x'),K^{l-1}(x,x),K^{l-1}(x',x'))$, base case $K^0(x,x')=\sigma_b^2+\sigma_w^2\frac{x\cdot x'}{d_{in}}$. The same recursion as in the mean-field theory of signal propagation (Poole et al., Schoenholz et al.) and compositional kernels (Cho and Saul; Daniely et al.).
- Bayesian prediction (§2.4, p. 5): with Gaussian observation noise of variance $\sigma_\epsilon^2$, $\bar\mu=K_{x^*,\mathcal D}(K_{\mathcal D,\mathcal D}+\sigma_\epsilon^2I_n)^{-1}t$ (eq. 8), $\bar K=K_{x^*,x^*}-K_{x^*,\mathcal D}(K_{\mathcal D,\mathcal D}+\sigma_\epsilon^2I_n)^{-1}K_{x^*,\mathcal D}^T$ (eq. 9).
- Argued versus proved: everything is argued from the central limit theorem under a standing assumption (footnote 1). Appendix C gives a second derivation by marginalizing over intermediate layers, for Gaussian weights, said not to depend on the order of limits. Rates of convergence are attributed to concurrent work by Matthews et al.
- Observed (§3, pp. 6–7): MNIST and CIFAR-10, fully connected, squared loss, Adam, ReLU or tanh; the Gaussian process often outperforms finite-width trained networks, and trained networks approach it as width grows (Fig. 1; widths 5 to 5000 in the legend).

Quotations:
- "In this work, we derive the exact equivalence between infinitely wide deep networks and GPs." (abstract, p. 1)
- "Throughout this paper, we assume the conditions on the parameter distributions and nonlinearities are such that the Central Limit Theorem will hold; for instance, that the weight variance is scaled inversely proportional to the layer width." (footnote 1, p. 1)
- "We proceed by taking the hidden layer widths to be infinite in succession" (§2.3, p. 4)
- "A concurrent work (de G. Matthews et al., 2018) further derives the convergence rate towards a GP if all layers are taken to infinite width simultaneously, but at different rates." (§2.3, p. 4)
- "We find that the NNGP often outperforms trained finite width networks." (§3.1, p. 6)
- "were the neural networks trained in a fully Bayesian fashion, rather than by SGD, the approach to NNGP in the large width limit would be guaranteed." (§3.1, p. 7)

Bears on the outline:
- §4 bullet 1, "At initialization a wide network is a Gaussian process (Lee et al. 2018)" and "This is §3's central limit theorem in the width direction": supports the content and the reading as a central limit theorem; weakens the citation as a proof (correction 9).
- §4, first caution (the initialization process has "a different kernel"): supports, the kernel here is $K^L$ of eqs. 4–6, with no derivative term.

Not found or open:
- A theorem, a rate, or conditions on the nonlinearity beyond footnote 1: not found.
- Anything about training dynamics or the tangent kernel: not found (the paper predates it).

---

#### Chizat, Oyallon, Bach, 2019 (v5, 2020), 1812.07956

Read: all of the main text, §1–§4 (pp. 1–9; txt L1–560). PDF pp. 3–6 and 9 checked for formulas and the Fig. 3 table. Appendices not read.

What it establishes:
- Definition (§1.1, p. 2). Model $h:\mathbb R^p\to\mathcal F$, loss $R$, objective $F(w)=R(h(w))$, linearized model $\bar h(w)=h(w_0)+Dh(w_0)(w-w_0)$. Lazy training is the situation where the optimization paths of $F$ and of $\bar F=R\circ\bar h$ stay close until the algorithm stops.
- Scale criterion (§1.2, p. 3), informal: for the square loss, $\kappa_h(w_0):=\|h(w_0)-y^\star\|\frac{\|D^2h(w_0)\|}{\|Dh(w_0)\|^2}\ll1$ (eq. 1). For a rescaled model, $\kappa_{\alpha h}(w_0)=\frac1\alpha\|\alpha h(w_0)-y^\star\|\frac{\|D^2h(w_0)\|}{\|Dh(w_0)\|^2}$, which decays as $1/\alpha$ when $\|\alpha h(w_0)-y^\star\|$ stays bounded. For a $q$-homogeneous model, scaling the initialization by $\lambda$ equals scaling $\alpha$ by $\lambda^q$. For two-layer models $h_m=\alpha(m)\sum_i\phi(\theta_i)$ with $\mathbb E\phi(\theta_i)=0$: $\mathbb E[\kappa_{h_m}(w_0)]\lesssim m^{-1/2}+(m\alpha(m))^{-1}$, so lazy whenever $m\alpha(m)\to\infty$; $\alpha(m)=1/m$ is the mean-field scaling and is not lazy. Footnote 3: the criterion is only sufficient.
- Scaled objective (§2.1, p. 4): $F_\alpha(w)=\frac1{\alpha^2}R(\alpha h(w))$ (eq. 2). Assumption 2.1: $h$ differentiable with locally Lipschitz differential, $R$ differentiable with Lipschitz gradient. Gradient flow throughout.
- Theorem 2.2 (p. 5): if $h(w_0)=0$, for fixed horizon $T$: $\sup_{[0,T]}\|w_\alpha(t)-w_0\|=O(1/\alpha)$, $\sup_{[0,T]}\|w_\alpha(t)-\bar w_\alpha(t)\|=O(1/\alpha^2)$, $\sup_{[0,T]}\|\alpha h(w_\alpha(t))-\alpha\bar h(\bar w_\alpha(t))\|=O(1/\alpha)$. No convexity of $R$. Constants would grow exponentially in $T$.
- Theorem 2.3 (p. 5), square loss: with $h$ and $Dh$ Lipschitz on a ball of radius $r$ around $w_0$, for $T=K/\mathrm{Lip}(h)^2$: $\frac{\|\alpha h(w_\alpha(T))-\alpha\bar h(\bar w_\alpha(T))\|}{\|\alpha h(w_0)-y^\star\|}\le\frac{K^2}{\alpha}\frac{\mathrm{Lip}(Dh)}{\mathrm{Lip}(h)^2}\|\alpha h(w_0)-y^\star\|$, provided $\alpha\ge K\|\alpha h(w_0)-y^\star\|/(r\,\mathrm{Lip}(h))$.
- Theorem 2.4 (p. 6), over-parameterized: $R$ $M$-smooth and $m$-strongly convex, $\kappa=M/m$, smallest singular value $\sigma_{\min}$ of $Dh(w_0)^\intercal$ positive, $\|h(w_0)\|\le C_0:=\sigma_{\min}^3/(32\kappa^{3/2}\|Dh(w_0)\|\mathrm{Lip}(Dh))$, $\alpha>\|y^*\|/C_0$. Then $\|\alpha h(w_\alpha(t))-y^*\|\le\sqrt\kappa\|\alpha h(w_0)-y^*\|\exp(-m\sigma_{\min}^2t/4)$ for $t\ge0$. If also $h(w_0)=0$: uniformly in $t\ge0$, $\|w_\alpha(t)-w_0\|=O(1/\alpha)$, $\|\alpha h(w_\alpha(t))-\alpha\bar h(\bar w_\alpha(t))\|=O(1/\alpha)$, $\|w_\alpha(t)-\bar w_\alpha(t)\|=O(\log\alpha/\alpha^2)$.
- Theorem 2.5 (p. 6), under-parameterized: $\mathcal F$ separable, $R$ strongly convex, $h(w_0)=0$, rank of $Dh$ locally constant; for large $\alpha$ the flow converges geometrically to a local minimum of $F_\alpha$, in general not global.
- Experiments, two-layer (§3.1, p. 7; Figs. 1–2): student $\sum_{j\le m}a_j\max(b_j\cdot x,0)$, square loss, teacher with $m_0=3$ neurons, inputs uniform on the unit sphere. Fig. 1: initialization variance $\tau^2$, non-lazy at $\tau=0.1$, lazy at $\tau=2$; panels (a)–(b) $n=15$, $m=20$; panel (c) $n=1000$, $m=50$, 100 dimensions (caption), 10 runs; test loss worsens as $\tau$ grows and plateaus at the linearized model's value. Fig. 2(a): $d=100$, 5 runs, scaling $1/\sqrt m$ (lazy, poor generalization as $m$ grows) against $1/m$ (test error near 0). Fig. 2(b): $d=100$, $m=50$, SGD batch 200 on the population loss, 2000 samples for evaluation, 5 runs.
- Experiments, CNN (§3.2, pp. 8–9). VGG-11 on CIFAR10, SGD with momentum 0.9, no BatchNorm, centered model, square loss divided by $\alpha^2$, batch 128, $\eta_0=1$, 70 epochs, $\alpha=10^k$ for $k=0,\dots,7$. Fig. 3(a) is a plot: accuracy drops as $\alpha$ grows and then plateaus while the stability of activations approaches 100% (read off the plot, test accuracy goes from near 90% to the mid-50s; no table). Fig. 3(b) table (p. 9), widened models (channels ×8 for VGG, ×7 for ResNet), linearized at $\alpha=10^7$, batch 8, cross-entropy divided by $\alpha^2$: ResNet wide linearized 55.0 train / 56.7 test; VGG-11 wide linearized 61.0 / 61.7; prior features 82.3 test; random features 84.2 test; VGG-11 wide standard 99.9 / 89.7; ResNet wide standard 99.4 / 91.0. They cite Arora et al. for 77.4% test with a linearized CNN of special architecture (p. 8).

Quotations:
- "this “lazy training” phenomenon is not specific to overparameterized neural networks, and is due to a choice of scaling, often implicit, that makes the model behave as its linearization around the initialization" (abstract, p. 1; txt L18–19)
- "By introducing an explicit scale factor, we show that essentially any parametric model can be trained in this lazy regime if its output is close to zero at initialization." (§1, p. 1; txt L41–43)
- "We call lazy training the less expected situation where these two paths remain close until the algorithm is stopped." (§1.1, p. 2)
- "It is possible to track the constants in Theorem 2.2 but they would depend exponentially on the time horizon" (§2.2, p. 5)
- "early stopping is a form of regularization" (§3.1, p. 7; txt L419)
- "This is corroborated by numerical experiments where it is seen that the performance of networks trained in the lazy regime degrades and in particular does not exceed that of some classical linear methods." (§4, p. 9)
- "Thus we stress that we do not claim that wide neural networks do not show a lazy behavior, but rather that those which exhibit good performances are far from this asymptotic behavior." (§3.2, p. 9)

Bears on the outline:
- §4 bullet 3, "Laziness 'is due to a choice of scaling' and is not special to networks": supports; the quotation is exact. The source adds a condition worth one clause: the output at initialization must be zero or bounded relative to the scale.
- §4 signpost to §8 ("why practice is elsewhere"): supported by §3.2 and the Fig. 3(b) numbers, and by the remark that wide networks with standard initialization do become lazy while the well-performing ones are far from that limit.
- §4, early stopping as a ridge: only "a form of regularization" (correction 10).

Not found or open:
- A width requirement for networks: not in the main theorems, which are stated in the scale $\alpha$ (the two-layer bound on $\kappa_{h_m}$ is proved in Appendix A.2, not read).
- Numerical values for Fig. 3(a): plot only.

---

#### Kanagawa, Hennig, Sejdinovic, Sriperumbudur, 2018, 1807.02582 (sections 3 and 4)

Read: abstract and the introduction's first paragraphs (for the outline's quotation and the Kimeldorf–Wahba credit; txt L20–30, L106–113); §3 opening, §3.1, §3.2, §3.3 in full (pp. 14–22; txt L819–1270); §4 opening, §4.1, §4.2 in full, start of §4.3 (pp. 28–35; txt L1640–2095). PDF pp. 19, 21–22, 30–31 checked for formulas. §3.4, §3.5, §4.3 after Definition 4.11, §4.4 not read.

What it establishes:
- Posterior (Theorem 3.1, p. 16): model $y_i=f(x_i)+\xi_i$ (eq. 11), prior $f\sim\mathcal{GP}(m,k)$ (eq. 12), $\xi_i$ i.i.d. $\mathcal N(0,\sigma^2)$ (eq. 13). Then $f|Y\sim\mathcal{GP}(\bar m,\bar k)$ with $\bar m(x)=m(x)+k_{xX}(k_{XX}+\sigma^2I_n)^{-1}(Y-m_X)$ (eq. 16), $\bar k(x,x')=k(x,x')-k_{xX}(k_{XX}+\sigma^2I_n)^{-1}k_{Xx'}$ (eq. 17). Noise-free version (Theorem 3.3, p. 17) with $k_{XX}$ invertible: the same with $\sigma^2=0$ (eqs. 21–22).
- Ridge regression (Theorem 3.4, p. 19): $\hat f=\arg\min_{f\in\mathcal H_k}\frac1n\sum_i(f(x_i)-y_i)^2+\lambda\|f\|^2_{\mathcal H_k}$ (eq. 23) has the unique solution $\hat f(x)=k_{xX}(k_{XX}+n\lambda I_n)^{-1}Y$ (eq. 24), for $\lambda>0$.
- Interpolation (Theorem 3.5, p. 20): with $k_{XX}$ invertible, $\hat f(x)=k_{xX}k_{XX}^{-1}f_X$ (eq. 29) is the unique minimizer of $\|f\|_{\mathcal H_k}$ subject to $f(x_i)=\mathsf f(x_i)$ (eq. 30).
- The equivalence (Proposition 3.6, pp. 21–22): for a positive definite kernel $k$ and data $(X,Y)$, $\bar m=\hat f$ if $\sigma^2=n\lambda$, where $\bar m$ is the posterior mean under the zero-mean prior $\mathcal{GP}(0,k)$ with i.i.d. Gaussian noise of variance $\sigma^2>0$, and $\hat f$ is the ridge solution with constant $\lambda>0$. Noise-free (Proposition 3.7, p. 22): with $k_{XX}$ invertible, the posterior mean of interpolation equals the kernel interpolant. Remark 3.9: noise plays the role of regularization, $\lambda=\sigma^2/n$.
- Mercer (Theorem 4.1, p. 30): $\mathcal X$ compact metric, $k$ continuous, $\nu$ a finite Borel measure with support $\mathcal X$, $(\phi_i,\lambda_i)$ the eigensystem of $T_kf=\int k(\cdot,x)f(x)d\nu(x)$ (eq. 47), orthonormal in $L_2(\nu)$, $\lambda_1\ge\lambda_2\ge\dots>0$. Then $k(x,x')=\sum_i\lambda_i\phi_i(x)\phi_i(x')$ (eq. 49), absolutely and uniformly.
- Function space (Theorem 4.2, p. 30): $\mathcal H_k=\{f=\sum_i\alpha_i\lambda_i^{1/2}\phi_i:\|f\|^2_{\mathcal H_k}=\sum_i\alpha_i^2<\infty\}$ (eq. 50); $(\lambda_i^{1/2}\phi_i)$ is an orthonormal basis. So for $f=\sum_ic_i\phi_i$, $\|f\|^2_{\mathcal H_k}=\sum_ic_i^2/\lambda_i$ (my rearrangement, $c_i=\alpha_i\lambda_i^{1/2}$).
- Karhunen–Loève (Theorem 4.3, p. 31), same assumptions: for $\mathsf f\sim\mathcal{GP}(0,k)$, $z_i:=\lambda_i^{-1/2}\int\mathsf f(x)\phi_i(x)d\nu(x)$ (eq. 51) satisfy $z_i\sim\mathcal N(0,1)$, $\mathbb E[z_iz_j]=\delta_{ij}$ (eq. 52); and $\mathsf f(x)=\sum_iz_i\lambda_i^{1/2}\phi_i(x)$ (eq. 55) with convergence in mean square, uniform in $x$ (eq. 54). So the coefficient of $\phi_i$ has variance $\lambda_i$.
- Dependence on the measure (Remarks 4.1, 4.3, p. 30): the eigensystem depends on $\nu$; the kernel and the function space do not.
- Sample paths (§4.2, pp. 32–35). Theorem 4.9 (generalized Driscoll zero-one law): for $\mathcal H_k\subset\mathcal H_r$ and mean in $\mathcal H_r$, if the inclusion is Hilbert–Schmidt a version of the process lies in $\mathcal H_r$ with probability 1; if not, the process lies in $\mathcal H_r$ with probability 0. Corollary 4.10 (p. 34): if $\mathcal H_k$ is infinite-dimensional, $\mathsf f\in\mathcal H_k$ with probability 0; if finite-dimensional, a version lies in $\mathcal H_k$ with probability 1. Remark 4.9: truncations $f_m$ have $\mathbb E\|f_m\|^2_{\mathcal H_k}=m$; the authors say this heuristic is not a proof. Samples do lie in suitable powers of the function space (§4.3). Example 4.1: Brownian motion, whose function space is the Cameron–Martin space.

Quotations:
- "the estimator of kernel ridge regression is identical to the posterior mean of Gaussian process regression" (abstract, p. 1; txt L24–25)
- "if both use the same kernel, the posterior mean of Gaussian process regression equals the estimator of kernel ridge regression [Kimeldorf and Wahba, 1970]" (§1, p. 3; txt L109–111)
- "the additive Gaussian noise assumption (11) in GP regression plays the role of regularization in KRR, as the two estimators are identical" (Remark 3.9, p. 22; txt L1235–1236)
- "the solution to the optimization problem (30) is interpreted as the smoothest function in the RKHS that passes all the training data" (Remark 3.6, p. 21; txt L1207–1209)
- "a different choice of ν results in a different eigensystem" (Remark 4.1, p. 30; txt L1740–1741)
- "While GP sample paths fall outside of the RKHS of the GP covariance kernel almost surely" (§4 opening, p. 28; txt L1675–1676)
- "This implies that GP samples are “rougher”, or less regular, than RKHS functions" (§4.2, p. 34; txt L1979–1980)
- "Note that, while this argument is intuitive, it is not a proof." (Remark 4.9, p. 34; txt L2031–2032)

Bears on the outline:
- §4, the quoted equivalence "with the same kernel" and the Kimeldorf–Wahba credit: supports (capitalization, correction 12).
- §4, "The ridge is the noise variance": weakens, factor $n$ (correction 1).
- §4, "In the kernel's eigenbasis mode $i$ has prior variance $\lambda_i$ (the Karhunen–Loève expansion; Kanagawa et al. §4.1.3)": supports (Theorem 4.3), under compactness, continuity and full support, with mean-square convergence. The [P\*: contents only] flag can be lifted.
- §4, "costs $\sum_ic_i^2/(2\lambda_i)$ under the prior, which is half its squared norm in the kernel's function space": the norm half is supported; the cost half is not in the source and needs the sample-path caveat (correction 3).
- §4, "its eigenmodes also depend on the distribution of the inputs": supports (Remark 4.1). Adds: the norm in the function space does not depend on that distribution (Remark 4.3), so the ranking by eigenvalue is measure-dependent while the penalty is not.
- §4 and M6b, "the interpolant of least displacement": Theorem 3.5 gives the function-space half (the interpolant of least norm). The weight-space reading is the essay's.

Not found or open:
- Any statement of the function-space norm as a negative log prior density, a "cost", or a MAP reading: not found in §3–§4.2 (grep for "density", "log", "a posteriori" in those sections returns only the likelihood).
- §3.5 (weight-vector viewpoint; regularization and noise) not read; it may bear on M6b.
- The extracted text at txt L1666 reads "and hence does belong to that RKHS almost surely", which contradicts the rest of the section; a missing "not" in the source or the extraction. Do not quote that sentence.

---

#### Liu, Zhu, Belkin, 2020 (version of May 28, 2021), 2003.00307

Read: abstract, §1 through "Wide neural networks satisfy PL* condition" (pp. 1–4; txt L10–180); §4 opening, Definition 3, Theorem 1, Proposition 3 and the discussion to §4.1 (pp. 8–9; txt L357–430); §4.2 with Theorems 4 and 5 and the proof steps (pp. 12–14; txt L600–715); Theorem 6 and the discussion after it (p. 15; txt L750–800); Theorem 8 statement (p. 16; txt L830–852). PDF pp. 3, 8, 13 checked as images; pages of other items located by text search. §2, §3, §4.1 (Theorems 2, 3), §5 SGD, §6 and appendices not read.

What it establishes:
- Definition (eq. 3, p. 3): a non-negative $L$ is $\mu$-PL* on a set $S$ if $\|\nabla L(w)\|^2\ge\mu L(w)$ for all $w\in S$. The proof of Theorem 1 (p. 8) uses $\frac12\|\nabla L(w)\|^2\ge\mu L(w)$. The two differ by a factor 2 (both checked in the PDF).
- Tangent kernel (p. 3): $K(w)=DF(w)DF^T(w)$, an $n\times n$ matrix, for a system $F:\mathbb R^m\to\mathbb R^n$.
- Theorem 1 (p. 8): if $\lambda_{\min}(K(w))\ge\mu$ on $S$ ("$\mu$-uniformly conditioned", Definition 3), the square loss $L(w)=\frac12\|F(w)-y\|^2$ is $\mu$-PL* on $S$. Proof in one line: $\frac12\|\nabla L\|^2=\frac12(F-y)^TK(F-y)\ge\lambda_{\min}(K)L$.
- Proposition 3 (p. 8): if $\lambda_{\min}(K(w_0))=0$, the system cannot be PL* for all $y$ on any set containing $w_0$.
- "Most (but not all)" (p. 3 and §4, pp. 8–9): a parameter-counting heuristic. The singular set where $K(w)$ is rank-deficient is expected to have codimension $m-n+1$; for $m>n$ it is expected to be of measure zero, and points failing $\mu$-PL* for small $\mu$ are expected near it. Stated with "we argue" and "we expect"; no theorem. One worked special case: for Gaussian $DF$, $\mathbb E\log\kappa<2\log\frac{m}{m-n+1}+5$ (p. 9, cited from their ref. [9]).
- Theorem 4 (p. 13): network of eq. 17 with factors $1/\sqrt{m_{l-1}}$, weights $\mathcal N(0,I)$, twice-differentiable activations, last-layer activation with $|\sigma'_{L+1}|\ge\rho>0$, $\lambda_0:=\lambda_{\min}(K(W_0))>0$. For any $\mu\in(0,\lambda_0\rho^2)$, if the width $m=\tilde\Omega\Big(\frac{nR^{6L+2}}{(\lambda_0-\mu\rho^{-2})^2}\Big)$ (eq. 18), then the square loss is $\mu$-PL* in the ball $B(w_0,R)$. $m$ is the minimum hidden width. It rests on Theorem 5 (their earlier paper): in $B(W_0,R)$, with high probability, $\|H_f(W)\|=\tilde O(R^{3L}/\sqrt m)$ (eq. 19).
- Size of the ball needed (Theorem 6, p. 15): $R=2L_F\|F(w_0)-y\|/\mu$, with $F$ $L_F$-Lipschitz and $\beta_F$-smooth; then a solution exists in the ball and gradient descent with step $\eta\le1/(L_F^2+\beta_F\|F(w_0)-y\|)$ converges, $L(w_t)\le(1-\kappa^{-1})^tL(w_0)$, $\kappa=1/(\eta\mu)$ (eq. 26). Theorem 8 (p. 16): for networks, width $\tilde\Omega\big(\frac{n}{\mu^{6L+2}(\lambda_0-\mu\rho^{-2})^2}\big)$, $R=O(1/\mu)$, $L(W_t)\le(1-\eta\mu)^tL(W_0)$ (eq. 28).
- $\lambda_0>0$ is assumed in Theorem 4; the text says it is proven for infinitely wide networks with non-degenerate data, citing Du et al.

Quotations:
- "they satisfy PL∗ , a variant of the Polyak-Lojasiewicz condition on most (but not all) of the parameter space" (abstract, p. 1; txt L18–19)
- "is the smallest eigenvalue of the kernel matrix. Thus verification of the PL∗ condition reduces to analyzing the spectrum of the tangent kernel matrix" (§1, p. 3; txt L123–124)
- "The intuition is based on simple parameter counting." (§1, p. 3; txt L132–133)
- "we expect the surroundings of the singular set, where the PL∗ condition does not hold, to be “small” compared to the totality of the parameter space." (§1, p. 4; txt L143–145)
- "In this section we argue that loss landscapes of over-parameterized systems satisfy the PL∗ condition across most of their parameter space." (§4, p. 8; txt L361–362)
- "the following theorem shows that neural networks with sufficient width satisfies the PL∗ condition in a ball of any fixed radius around" (§4.2, p. 13; txt L639–640)
- "Although this assumption excludes ReLU, but we believe the same results also apply when the hidden layer activation functions are ReLU." (§4.2, p. 12; txt L622–623)
- "Hence, the conditioning of the tangent kernel and the satisfaction of the PL∗ condition outside of this ball are irrelevant to this optimization and are not required." (§5, p. 15)

Bears on the outline:
- §4, "The slowest rate $\mu_n/n$ is the PL constant (Liu, Zhu and Belkin: 'the smallest eigenvalue of the kernel matrix')": the quoted phrase is exact (txt L123). Weakens on normalization, on "is" versus "is at least", and on the factor 2 (correction 4).
- §4 "Links" line, "the constant is a kernel eigenvalue": supports, as a sufficient condition (Theorem 1) with a partial converse (Proposition 3).
- M7, "PL constant": supports with the same caveats. In the fixed-kernel linear case the bound is attained for a residual along the bottom eigenvector (my inference from the one-line proof), which is the sense in which the role is exact.

Not found or open:
- A theorem that PL* holds on most of parameter space, with any measure of "most": not found.
- A formal numbered definition of PL*: not found; eq. 3 in the introduction is the only definition (the relaxed variant is Definition 5).
- A result for ReLU hidden layers: not found (stated as a belief).

---

#### Du, Zhai, Poczós, Singh, 2019, 1810.02054

Read: abstract, §1 (pp. 1–3), the Jacot paragraph of §2 (p. 4), §3 through Theorem 3.3 including Lemmas 3.1–3.4 (pp. 4–7), Theorem 4.1 and the start of its proof (p. 8). PDF pp. 4–8 checked. Rest of §4, §5, appendix not read.

What it establishes (main theorem in one paragraph):
- Two-layer ReLU network $f(W,a,x)=\frac1{\sqrt m}\sum_{r=1}^ma_r\sigma(w_r^\top x)$ (eq. 1), loss $L=\sum_{i=1}^n\frac12(f(W,a,x_i)-y_i)^2$ (eq. 2), first layer trained, second layer fixed. Assumption 3.1 (p. 4): $H^\infty_{ij}=\mathbb E_{w\sim N(0,I)}[x_i^\top x_j\,\mathbb I\{w^\top x_i\ge0,w^\top x_j\ge0\}]$ and $\lambda_0:=\lambda_{\min}(H^\infty)>0$; Theorem 3.1 (p. 5): this holds if no two inputs are parallel. Theorem 3.2 (p. 5), gradient flow: with $\|x_i\|_2=1$, $|y_i|\le C$, $w_r\sim N(0,I)$, $a_r$ uniform on $\{-1,1\}$, and $m=\Omega\big(\frac{n^6}{\lambda_0^4\delta^3}\big)$, with probability at least $1-\delta$, $\|u(t)-y\|_2^2\le\exp(-\lambda_0t)\|u(0)-y\|_2^2$. Theorem 4.1 (p. 8), gradient descent: same width, step size $\eta=O\big(\frac{\lambda_0}{n^2}\big)$, $\|u(k)-y\|_2^2\le\big(1-\frac{\eta\lambda_0}{2}\big)^k\|u(0)-y\|_2^2$ for all $k$. Theorem 3.3 (p. 7): both layers, gradient flow, $m=\Omega\big(\frac{n^6\log(m/\delta)}{\lambda_0^4\delta^3}\big)$, same rate. The quantity in the role of the kernel's smallest eigenvalue is $\lambda_0$, the least eigenvalue of the limiting Gram matrix $H^\infty$. The dynamics of predictions is $\frac{d}{dt}u(t)=H(t)(y-u(t))$ (eq. 7) with $H_{ij}(t)=\frac1mx_i^\top x_j\sum_r\mathbb I\{x_i^\top w_r(t)\ge0,x_j^\top w_r(t)\ge0\}$ (eq. 6); the proof keeps $\lambda_{\min}(H(t))\ge\lambda_0/2$ for all $t$ (Lemma 3.4, p. 7) because each $w_r$ stays within $O(\sqrt n\|y-u(0)\|/(\sqrt m\lambda_0))$ of its initial value (Lemma 3.3, p. 6). The rate depends on $\lambda_0$ and not on $m$.

Quotations:
- "we show as long as m is large enough and no two inputs are parallel, randomly initialized gradient descent converges to a globally optimal solution at a linear convergence rate for the quadratic loss function." (abstract, p. 1)
- "as long as this Gram matrix’s least eigenvalue is lower bounded, gradient descent enjoys a linear rate" (§1, p. 2; txt L107–108)
- "Lastly, we note the specific convergence rate depends on λ0 but independent of the number of hidden nodes m." (§3, p. 5; txt L281–282)
- "if every layer’s weight matrix is infinitely wide, then for finite training time, the convergence of gradient descent can be characterized by a kernel." (§2, p. 4; txt L189–190; said of Jacot et al.)
- "Our proof technique relies on a Gram matrix which is the kernel matrix in their paper." (§2, p. 4; txt L190–191)
- "we are able to prove the Gram matrix is stable for infinite training time." (§2, p. 4; txt L192–193)

Bears on the outline:
- §4 and M7, rates set by the Gram matrix's smallest eigenvalue: supports, as an upper bound on the residual at finite width, for a two-layer ReLU network (correction 13). Summed loss, so no $1/n$ in the rate.
- §4 bullet 2: independent confirmation that Jacot et al.'s constancy is for "finite training time" (correction 5).
- §4, ReLU: this is the one source of the seven that proves a result for ReLU.

Not found or open:
- Results for deep networks: not in this paper.
- Per-mode rates (other eigenvalues of $H^\infty$): not found; only $\lambda_0$ appears.


---

## Appendix B. Reader's notes: learning curves (outline §5)

Reader's conventions in these notes. "txt N" is a line number in the extracted text file of that source. Page numbers are the printed page numbers of the PDF. Formulas were checked against the PDF pages named. Anything marked **[reader's algebra]** is a short derivation made while reading to match conventions. It is not a statement of the source.

### Corrections the outline needs

1. **The trace form of kappa is in two of the sources. It is not only this project's inference, and neither source calls it the Silverstein equation.** (Outline §5 "its trace form", §7a "whether $\kappa$ equals $1/\operatorname{tr}(K+\delta)^{-1}$", M8; dossier B.3 "[S: the reviewer of B.8 confirmed the identification; no reference was checked]".) Atanasov et al. state it as eq. (26) and the display that follows it (p. 21–22). Wei et al. make it half of their Hypothesis 1, eq. (5) (p. 7), and use it at zero ridge in the proof of Proposition 4 (appendix C). With conventions matched ($K=XX^\top$, $\delta=P\lambda$) both are $\kappa\approx 1/\operatorname{tr}(K+\delta)^{-1}$, so B.3's formula agrees. Wei et al. name it the "local Marchenko-Pastur law". Atanasov et al. call it a deterministic equivalence. Simon et al. do not state it at all. Both sources state it as an asymptotic statement or a hypothesis. Atanasov et al. warn about the zero-ridge limit. The error bound of Wei et al.'s theorem grows as $1/\lambda$.
2. **Only the total is exact.** Outline §5: "the data reaches down the prior's eigenmodes to about the $n$-th, softly, in order of prior weight. For squared loss this is the conservation law, and it is exact." Theorem 3.2 of Simon et al. gives only $\sum_f \mathcal L^{(D)}(f)=n$. The ordering by eigenvalue and the soft cutoff are eq. (7), which the paper calls nonrigorous. The paper's own parity bound takes its ordering from eq. (7) (p. 10).
3. **Howard et al. do not obtain "the same shift".** Outline §5: "Howard et al. obtain the same shift as a step-by-step flow." Their flow is $\sigma_c^2=\sigma^2+c$ with a sharp cutoff, eq. (34) p. 14. They call it "similar" to Canatar et al.'s kappa and name two differences. It equals eq. (6) of Simon et al. only if the soft weights $1-\mathcal L_i$ are replaced by a step **[reader's algebra]**. It needs Gaussian feature modes, shells small against the running ridge, the equivalent-kernel approximation at the end, and a free threshold $T$.
4. **Atanasov et al. and Howard et al. integrate out different things.** Outline §5 puts them in one bullet as "Integrating out". Atanasov et al. absorb the statistical fluctuations of the sample covariance, and the flow they mention is in the number of data points $P$ (§II.G, p. 15–16). Howard et al. integrate out kernel modes above a cutoff.
5. **"act as noise" and "act as a regularizer" are stated for one setting.** Outline §5 attributes them to Canatar et al. without the setting. They are observation 2 under eq. (9), p. 10: rotation-invariant kernels, spherically symmetric data, the limit of separated learning stages. The authors leave the real-data analogue open (p. 13). The general statement is the kappa equation in eq. (4), p. 4.
6. **Seeger gives the divergence, and the outline's formula is its special case. Seeger's theorem does not cover regression.** Outline §5: "the divergence of the posterior from the prior, which is the complexity term of a PAC-Bayes bound". Seeger eq. (11), p. 244, is the divergence for any Gaussian posterior approximation. Putting in the regression posterior gives the outline's three terms exactly **[reader's algebra]**. Theorem 2 is for the Gibbs classifier with zero-one loss, and Seeger says the extension to unbounded losses is open "even in the special case of Gaussian process regression" (p. 262–263).
7. **Belkin et al.'s double descent is in model size. Bartlett et al.'s condition excludes fast-decaying fixed spectra.** Outline §5: "What this explains at once: double descent (Belkin et al.) and benign overfitting". Belkin et al. vary the number of features or parameters at fixed $n$. The kernel theory's peak is in $n$ and needs a sharp spectral cutoff (Simon et al. p. 8). Bartlett et al. Theorem 6(1), p. 7: with a fixed infinite-dimensional covariance of eigenvalues $k^{-\alpha}\ln^{-\beta}(k+1)$, overfitting is benign iff $\alpha=1$ and $\beta>1$. They say their assumptions "do not apply" to the tangent-kernel case (p. 8).
8. **The single threshold is not new with these papers.** Outline §5: "New are the single threshold $\kappa$ that the sample itself sets at zero ridge, and the reading of the unresolved tail as noise and as ridge." Simon et al. credit Sollich (2001) with the omniscient risk estimator and say every comparable work solves a self-consistent equation for an effective regularization (p. 2, p. 18). They call the tail-as-ridge reading "modern folklore" (p. 30). What they claim as new is the conservation law and the explicit formula (20) for kappa.
9. **Wei et al. do not report a test of Gaussian universality of learnability.** Outline §7a item 1: "as Simon et al. and Wei, Hu and Steinhardt report for their own experiments". Wei et al. test the generalized cross-validation estimate of risk, and the mutual consistency of eqs. (5) and (6), on empirical tangent kernels of ResNets. They say the omniscient estimate is hard to evaluate because the sample covariance converges slowly (§3.2, p. 5). Simon et al.'s real-data agreement is stated in words only ("good agreement in all cases", p. 8), for two-class subsets of MNIST and CIFAR-10.
10. **§7a item 3 has support in Simon et al.** Their appendix I.1 and I.10 treat sampling without replacement from $M$ points and conclude that eq. (6) applies unmodified at zero ridge (p. 29, p. 36–37). So the inflation the outline saw belongs to the trace form, as the outline says.
11. **Conventions for M8.** The same kappa appears as $\kappa$ (Simon; Atanasov §II–III.C; Wei), as $\kappa/P$ (Canatar; Atanasov §III.D), as $(t+\lambda)/p$ (Bordelon), and as $\sigma_{\mathrm{eff}}^2/\eta$ (Howard, approximately). Ridge: $\delta$ (Simon) $=\lambda$ (Canatar, Bordelon) $=\sigma^2$ (Howard) $=P\lambda$ (Atanasov) $=N\lambda$ (Wei).
12. **Atanasov et al.'s degrees of freedom are fractions.** $\mathrm{df}_1$ and $\mathrm{df}_2$ are normalized traces between 0 and 1 (p. 10–11). The classical effective degrees of freedom of the outline's §2 is $N\,\mathrm{df}_1$.

---

#### Simon, Dickens, Karkada, DeWeese, 2023 (v6), 2110.03922

Read: abstract, §1–§7 (p. 1–12) in full; appendix A (p. 17–19), B (p. 19–21), G (p. 25–27), H (p. 27–29), I.1–I.8 and I.10–I.11 (p. 29–33, 36–37). PDF p. 5–8 opened for the theorem and equations. Appendices C–F and I.9 not read beyond headings.

What it establishes:

- **Setting and conventions** (p. 3–4). Samples i.i.d. from $p$. Labels $y_i=f(x_i)+\eta_i$ with noise variance $\epsilon^2$, and the same noise is added to test targets (footnote 2: subtract $\epsilon^2$ for noiseless targets). Predictor, eq. (1): $\hat f(x)=k_{xD}(K_{DD}+\delta I_n)^{-1}y$. The ridge $\delta$ enters unnormalized, with no factor of $n$. Eigenvalues are those of the kernel operator under the data measure, with $\langle\phi_i,\phi_j\rangle=\delta_{ij}$ (§2.1). In the discrete setting the eigenproblem carries a factor $M^{-1}$ (appendix I.1, p. 29).
- **Learnability**, eq. (3), p. 4: for $\|f\|=1$, $\mathcal L^{(D)}(f)=\langle f,\hat f\rangle$ and $\mathcal L(f)=\mathbb E_D[\mathcal L^{(D)}(f)]$.
- **Theorem 3.2 (conservation of learnability)**, p. 5. For any complete basis $\mathcal F$ of orthogonal functions: when $\delta=0$, $\sum_{f\in\mathcal F}\mathcal L^{(D)}(f)=\sum_{f\in\mathcal F}\mathcal L(f)=n$ (eq. 4); when $\delta>0$, both sums are $<n$ (eq. 5). Assumptions: kernel ridge regression as in eq. (1) with the kernel matrix nonsingular. No assumption on the features. The paper says the results of §3 "are rigorous and exact". Proof, appendix H.1, p. 29: the sum is $\operatorname{Tr}T^{(D)}=\operatorname{Tr}[K(K+\delta I_n)^{-1}]$ (eq. 53), which is $n$ at $\delta=0$. Here $T^{(D)}=\Lambda\Phi(\Phi^\top\Lambda\Phi+\delta I_n)^{-1}\Phi^\top$ is the "learning transfer matrix" (eq. 56), which the paper says is essentially the hat matrix of linear regression (p. 6).
- **Proposition 3.1**, p. 4, rigorous: (a) $\mathcal L(\phi_i),\mathcal L^{(D)}(\phi_i)\in[0,1]$; (c) adding a data point cannot lower $\mathcal L^{(D)}(\phi_i)$; (d) raising $\lambda_i$ raises $\mathcal L^{(D)}(\phi_i)$ and lowers every other mode's, and raising $\delta$ lowers them; (e) $\mathcal E(f)\ge\mathcal B(f)\ge(1-\mathcal L(f))^2$.
- **Eigenlearning equations**, p. 6, nonrigorous. $\kappa$ is the unique positive solution of $n=\sum_i\frac{\lambda_i}{\lambda_i+\kappa}+\frac{\delta}{\kappa}$ (eq. 6). $\mathcal L_i=\frac{\lambda_i}{\lambda_i+\kappa}$ (eq. 7). Overfitting coefficient $\mathcal E_0=n\,\frac{\partial\kappa}{\partial\delta}=\frac{n}{n-\sum_i\mathcal L_i^2}$ (eq. 8). Test MSE $\mathcal E(f)=\mathcal E_0\bigl(\sum_i(1-\mathcal L_i)^2v_i^2+\epsilon^2\bigr)$ (eq. 9). Bias $\mathcal B=\mathcal E/\mathcal E_0$ (eq. 10). Variance $\mathcal V=\frac{\mathcal E_0-1}{\mathcal E_0}\mathcal E$ (eq. 11). Train MSE $\mathcal E_{tr}=\frac{\delta^2}{n^2\kappa^2}\mathcal E$ (eq. 12), quoted from Canatar et al. (footnote 4). $\mathbb E[\hat v_i]=\mathcal L_iv_i$ (eq. 13). $\operatorname{Cov}[\hat v_i,\hat v_j]=\frac{\mathcal E\,\mathcal L_i^2}{n}\delta_{ij}$ (eq. 14).
- **Reading of $\mathcal E_0$**, p. 7. It is the test MSE on pure noise and is greater than one. Its denominator vanishes when the $n$ units of learnability sit entirely on the first $n$ modes. The paper says this happens when eigenvalues drop sharply near index $n$ and that this is the cause of double-descent peaks, citing Belkin et al.
- **Derivation route**, appendix I, p. 29–37.
  - I.3: set $\delta=0$ and $\epsilon=0$, to be restored at the end by shifting all eigenvalues by $\delta/M$ (eq. 57).
  - I.4, p. 31: **the universality assumption enters here.** $\Phi_{ij}$ is replaced by i.i.d. $N(0,1)$. The paper says only symmetry of the distribution and concentration of certain scalars are really used.
  - I.5: sign-flip symmetry makes $\mathbb E[T^{(D)}]$ diagonal (eq. 59).
  - I.6, p. 31–32: Sherman–Morrison on mode $i$ gives $\mathbb E[T^{(D)}_{ii}]=\mathbb E\bigl[\lambda_i/(\lambda_i+\kappa_i^{(\Phi)})\bigr]$ with $\kappa_i^{(\Phi)}=\bigl[\phi_i^\top(\Phi_{(i)}^\top\Lambda_{(i)}\Phi_{(i)})^{-1}\phi_i\bigr]^{-1}$ (eq. 61). This is the dossier's exact cavity form $1/q_i$ at zero ridge.
  - I.7, p. 32–33: $\kappa_i^{(\Phi)}$ is argued to concentrate, by appeal to self-averaging and to Figure 2, not by proof. Mode-independence is argued by inserting one mode and removing another (eqs. 62–67), using exchangeability of the Gaussian rows.
  - I.8, p. 33: $\kappa$ is fixed by the zero-ridge case of Theorem 3.2: $\sum_i\lambda_i/(\lambda_i+\kappa)=n$ (eq. 69).
  - I.10, p. 36–37: restoring the ridge gives eq. (92), which is eq. (6), on taking $\delta=0$ or $M\to\infty$. In the discrete setting with positive ridge there are corrections in $\delta/M$ (eqs. 89–91).
- **Kappa and the training kernel matrix.** The paper never writes $\kappa$ as a trace of $(K+\delta)^{-1}$. The only trace of the training matrix is eq. (53), the sum rule. The explicit formula it gives is eq. (20), p. 11, at $\delta=0$: $\kappa=m_n(\lambda_1,\lambda_2,\dots)/m_{n-1}(\lambda_1,\lambda_2,\dots)$ with $m_n$ the elementary symmetric polynomial, obtained in the thermodynamic limit (appendix G.1, eq. 32). Appendix I.11 gives bounds: $\kappa\le\frac{1}{n-\ell}\bigl(\delta+\sum_{i>\ell}\lambda_i\bigr)$ for $\ell<n$ and $\kappa\ge\lambda_\ell(\ell/n-1)$ for $\ell\ge n$ (Lemma I.1(c),(d), p. 37).
- **Experiments**, §5 p. 8 and appendix B p. 19–21.
  - Kernel: the tangent kernel of a fully connected ReLU network with four hidden layers; finite networks of width 500. Figure 1 also uses tanh. The smoothness experiment (§6.3) uses a polynomial kernel.
  - Synthetic domains: unit circle discretized into $M=256$ points, the 8-dimensional hypercube, the 7-sphere. 30 trials (B.4).
  - Real data: two-class subsets of MNIST (0/1, 3/8) and CIFAR-10 (bird/truck, deer/horse), targets $\pm1$, eigenvalues and coefficients computed from a sample of $M\sim O(10^4)$ training points (B.2), 15 trials (B.4). Figure 2 D, H.
  - Because the population is a finite sample that contains the training points, the paper corrects test MSE and learnability to off-training-set values through $M\mathcal E=n\mathcal E_{tr}+(M-n)\mathcal E_{OTS}$ (B.2, p. 20).
  - Agreement is reported in words. No error figure is given. The paper declines to run larger real-data experiments and points to Wei et al. (p. 8).
  - Deep bootstrap experiment (§6.1, Figure 3): kernel regression on binarized MNIST against a ResNet-18 on CIFAR-10.
- **Parity**, §6.2, p. 9–10. For a rotation-invariant kernel on $\{\pm1\}^d$ with $d$ odd, the eigenfunctions are the subset parities with eigenvalue depending on $|S|$. An ordering of eigenvalues from Yang and Salman, with eq. (7), gives $\mathcal L_1\ge\mathcal L_3\ge\dots\ge\mathcal L_d$ over $2^{d-1}$ modes. The conservation law gives $\mathcal L_d\le n/2^{d-1}$, and Proposition 3.1(e) gives $\mathcal E(\phi_{[d]})\ge(1-n/2^{d-1})^2$ (eq. 18). So MSE below $\epsilon$ needs $n\ge2^{d-1}(1-\epsilon^{1/2})$. The ordering step uses eq. (7), so the bound inherits the universality assumption.
- **Fermi gas**, §6.4 p. 11 and appendix G p. 25–27. With $\varepsilon_i=-\ln\lambda_i$ and $\mu=-\ln\kappa$, the Fermi–Dirac occupation $(1+e^{\varepsilon_i-\mu})^{-1}$ is the learnability $\mathcal L_i$, and choosing $\kappa$ so that learnabilities sum to $n$ is choosing the chemical potential so that the gas holds $n$ particles on average. Computing the occupation in the canonical ensemble gives the explicit formula (20), and $n/\mathcal E_0$ corresponds to the variance of the particle number (eq. 33).

Quotations:

- "over a complete basis of target functions (such as the kernel eigenbasis), is no greater than the number of" — abstract-level statement in §1, p. 1, txt 44. The sentence continues after the page break at txt 47: "training samples, with equality at zero ridge parameter."
- "Results in this section are nonrigorous." — §4, p. 5, txt 242.
- "kernel features may be replaced by independent Gaussian features with the same statistics without changing" — §4, p. 5, txt 244.
- "We show the mode-independence of κ with an eigenmode-removal argument reminiscent of the cavity method" — §4 sketch, p. 6, txt 255.
- "We will only really use the facts that the distribution is symmetric and that certain scalar" — appendix I.4, p. 31, txt 2076.
- "The validity of this approximation is ultimately justified by the close match of ours and others’ theories with" — appendix I.4, p. 31, txt 2066.
- "This could be shown rigorously by means of random matrix theory." — appendix I.7, p. 32, txt 2261.
- "solving a self-consistent equation for an effective regularization parameter, which we call κ in our work." — appendix A, p. 18, txt 1162.
- "folklore that many small eigenvalues together act as an effective ridge parameter equal to their sum and" — appendix I.3, p. 30, txt 2021.
- "This overconfidence occurs when the kernel eigenvalues drop sharply around index n and is" — §4.2, p. 7, txt 350.
- "This phenomenon is distinct from double descent. Double descent requires a finite number of nonzero" — §4.3, p. 8, txt 491.
- "finding good agreement in all cases. Appendix C repeats one of these experiments with network widths" — §5, p. 8, txt 504.
- "has shown it does not quite hold in certain noisy low-dimensional settings." — appendix A, footnote 12, p. 18, txt 1192.
- "In the discrete setting with zero ridge, we find that these expressions apply unmodified." — appendix I.10, p. 37, txt 2793.
- "We find that − ln κ is analogous to µ, the state energies are analogous to kernel eigenvalues, and the states’" — §6.4, p. 11, txt 697.

Bears on the outline:

- Supports §5 bullet 2 as written: the quotation, the learnability formula, the kappa equation in this convention, "exact for any features", and the authors' own word "nonrigorous" for the single kappa.
- Supports §5 bullet "The method of the derivation": the paper's route is mode removal by Sherman–Morrison, and it names the cavity method.
- Supports §5 "The total learnability is the smoother's effective degrees of freedom": the sum is $\operatorname{Tr}[K(K+\delta)^{-1}]$, eq. (53), and $T^{(D)}$ is called essentially the hat matrix.
- Weakens §5 "For squared loss this is the conservation law, and it is exact" (correction 2).
- Weakens §5 "New are the single threshold $\kappa$ …" (correction 8).
- Supports §7a item 3 (correction 10). The paper's own remedy for a finite population is the off-training-set correction of B.2, which §7a does not apply. §7a measures learnability over the whole population including the training points, which is the paper's discrete setting.
- Bears on D§B.3: the paper does not contain the trace form. B.3's "stronger statement" is not from this source.
- Bears on §7a "Limits of the check": the paper's own real-data test is of the same kind and scale (binary tasks, $M\sim10^4$), so §7a is a comparable check and not a weaker one.

Not found or open:

- A statement that $\kappa$ equals $1/\operatorname{tr}(K+\delta)^{-1}$: not found.
- A numerical measure of agreement between theory and experiment: not found.
- Appendices C, D, E, F and I.9: not read.

---

#### Atanasov, Zavatone-Veth, Pehlevan, 2025 (v4), 2405.00592

Read: abstract and §I through §I.B overview (p. 1–6, in part); §II.A–§II.G (p. 8–16) in full; §III.A–§III.G (p. 17–24) in full; appendix B.4–B.5 (p. 64–65) in part. PDF p. 14–15 and 21–22 opened for eqs. (17)–(20) and (26). §IV–§V not read.

What it establishes:

- **Conventions** (p. 8, p. 17). $X\in\mathbb R^{P\times N}$, $P$ samples, $N$ features. $\hat\Sigma=\frac1PX^\top X$. Ridge objective $\frac1P\sum_\mu(x_\mu^\top w-y_\mu)^2+\lambda\|w\|^2$ (eq. 1), so $\hat w=(X^\top X+P\lambda I)^{-1}X^\top y$. Hence $\lambda=\delta/n$ in Simon et al.'s convention. $\operatorname{tr}$ is the normalized trace $\frac1N\operatorname{Tr}$ (p. 9). Resolvent $g_A(z)=\operatorname{tr}(zI-A)^{-1}$.
- **Degrees of freedom**, §II.D, eq. (4), p. 10: $\mathrm{df}^1_A(\lambda)=\operatorname{tr}[A(A+\lambda I)^{-1}]$ and $\mathrm{df}^2_A(\lambda)=\operatorname{tr}[A^2(A+\lambda I)^{-2}]$. Both lie between 0 and 1 and are read as the fraction of eigenvalues resolved at scale $\lambda$ (p. 11). Identity (5): $\frac{d}{d\lambda}(\lambda\,\mathrm{df}_1)=\mathrm{df}_2$. Sources cited for the first: Hastie et al. (2009), section 7.6, and Hastie et al. (2022); for the notation, Bach (2024).
- **Deterministic equivalences**, §II.F, p. 14–15. For $\hat\Sigma=\Sigma^{1/2}W\Sigma^{1/2}$ with $W$ white Wishart:
  - eq. (17): $\mathrm{df}^1_{\hat\Sigma}(\lambda)\simeq\mathrm{df}^1_{\Sigma}(\kappa)$, with $\kappa=\lambda S_W(-\mathrm{df}_1)$, and explicitly $\kappa=\dfrac{\lambda}{1-\frac NP\mathrm{df}_1}$ (unnumbered, p. 14).
  - eq. (18): $\hat\Sigma(\hat\Sigma+\lambda I)^{-1}\simeq\Sigma(\Sigma+\kappa I)^{-1}$.
  - eq. (19): $\operatorname{tr}((\hat\Sigma+\lambda I)^{-1})\simeq\frac\kappa\lambda\operatorname{tr}((\Sigma+\kappa I)^{-1})$ and $(\hat\Sigma+\lambda I)^{-1}\simeq\frac\kappa\lambda(\Sigma+\kappa I)^{-1}$.
  - eq. (20): the same with any rotation-invariant multiplicative noise $M$, $\kappa=\lambda S_M$.
  - "$\simeq$" means the ratio of traces against any bounded test matrix tends to 1 in probability as $N\to\infty$ (p. 13).
- **[reader's algebra] The kappa equation is Simon et al.'s.** $\kappa(1-\frac1P\sum_k\frac{\eta_k}{\eta_k+\kappa})=\lambda$ is $P=\sum_k\frac{\eta_k}{\eta_k+\kappa}+\frac{P\lambda}{\kappa}$, which is eq. (6) of Simon et al. with $\delta=P\lambda$.
- **The check asked for: trace of the empirical resolvent and kappa.** §III.E, p. 21–22.
  - eq. (26): $-g_{\frac1PXX^\top}(-\lambda)=\dfrac{1-\mathrm{df}^1_{\frac1PXX^\top}(\lambda)}{\lambda}=\dfrac{1-\frac NP\mathrm{df}^1_{\hat\Sigma}(\lambda)}{\lambda}\simeq\dfrac1\kappa$.
  - The display after "This is equivalent to equation (26), namely" (p. 22): $\kappa\simeq\dfrac{1}{-g_{\frac1PXX^\top}(-\lambda)}=\dfrac{1}{\frac1P\operatorname{Tr}\bigl[(\frac1PXX^\top+\lambda I)^{-1}\bigr]}$.
  - **[reader's algebra]** With $K=XX^\top$ and $\delta=P\lambda$: $\frac1P\operatorname{Tr}[(\frac1PK+\lambda I)^{-1}]=\operatorname{Tr}[(K+\delta I)^{-1}]$. So the paper's statement is $\kappa\simeq1/\operatorname{Tr}(K+\delta I)^{-1}$, which is B.3's $\hat\kappa$. Also $-g_{K/P}(-\lambda)$ is the Stieltjes transform of $K/n$ at $-\delta/n$ in the convention $\int\rho(x)/(x-z)\,dx$. **B.3 agrees with the paper once conventions are matched.**
  - The paper does not use the name "Silverstein". The word does not occur in the text file.
- **Estimating the renormalized ridge from training data**, §III.B end (p. 19) and §III.E (p. 22). $S=(1-q\,\mathrm{df}^1_{\hat\Sigma}(\lambda))^{-1}$ with $q=N/P$ is computable from the sample. Then $\kappa\simeq\hat S\lambda$ and $E_{out}\simeq\hat S^2E_{tr}$. The second is the generalized cross-validation estimator $E_{GCV}=E_{tr}/(1-\frac NP\mathrm{df}^1_{\hat\Sigma}(\lambda))^2$, cited to Craven and Wahba (1978) and Golub et al. (1979), and equivalent to the kernel alignment risk estimator of Jacot et al. (2020b). Train–test relation: $E_{tr}\simeq\frac{\lambda^2}{\kappa^2}[E_g+\sigma_\epsilon^2]$ (p. 22), which matches Simon et al.'s eq. (12) with $\lambda=\delta/n$.
- **Risk**, §III.B, eq. (25), p. 19: $E_g\simeq\frac{\kappa^2}{1-\gamma}\sum_k\frac{\eta_k\bar w_k^2}{(\kappa+\eta_k)^2}+\sigma_\epsilon^2\frac{\gamma}{1-\gamma}$, with $\gamma=\frac NP\mathrm{df}_2(\kappa)=\frac1P\operatorname{Tr}[\Sigma^2(\Sigma+\kappa I)^{-2}]$. Setting: Gaussian covariates $x_\mu\sim N(0,\Sigma)$, proportional limit $N,P\to\infty$. For kernels, §III.D p. 20–21, by Gaussian universality and "redefining $\kappa\to\kappa/P$", this becomes Canatar et al.'s formula.
- **Isotropic case**, §III.C, p. 19: as $\lambda\to0$, $\kappa=\max(0,\frac NP-1)$ and $\gamma=\min(\frac NP,\frac PN)$.
- **"Why is this renormalization?"**, §II.G, p. 15–16. Three points. The diagrammatic derivation mirrors self-energy diagrams and is exact here. The change from $\lambda$ to $\kappa$ absorbs the statistical fluctuations in passing from $\hat\Sigma$ to $\Sigma$, as a renormalized mass absorbs fluctuations. $\kappa$ can stay nonzero as $\lambda\to0$, which is compared to radiative mass generation. On a flow: the equivalences integrate out all fluctuations at once, but one can write $\hat\Sigma_P(\hat\Sigma_P+\lambda)^{-1}\simeq\hat\Sigma_{P'}(\hat\Sigma_{P'}+\lambda')^{-1}\simeq\Sigma(\Sigma+\kappa)^{-1}$ with $\lambda'=\lambda S_{W_{N/P}}/S_{W_{N/P'}}$, a flow in the amount of data.
- **Double descent as a renormalization effect**, §III.F, p. 22. $E_g$ diverges as $\gamma\to1$. For $P>N$, $\lambda\to0$ sends $\kappa\to0$, and the variance explodes only as $N\to P$. For $N>P$, $\kappa$ stays nonzero at $\lambda=0$, $\gamma\le\frac{1}{1+\kappa/\eta_1}<1$ by eq. (8), and the divergence is reduced.
- **Unlearned modes as noise**, §III.G, p. 23–24: with a spectrum of separated plateaus, the modes above the current plateau enter the kappa equation as an added ridge $\tilde\lambda_\ell=\lambda+\tilde\sigma_\ell^2$ with $\tilde\sigma_\ell^2=\frac1P\sum_{k>\ell}N_k\eta_k$ (eq. 28 and the line after it), and the unlearned target power enters $E_g$ as noise.
- **Cautions the paper states**, §III.D, p. 21: Gaussian equivalence is proved only for particular settings; the interchange of the ridgeless limit with $N\to\infty$ is unclear; low-dimensional counterexamples exist (Tomasini et al. 2022).

Quotations:

- "covariance. When this replacement is made, the ridge is rescaled (or more properly renormalized) to a new" — §I, principle 3, p. 4, txt 255.
- "The first way gives an estimate of κ from the empirical data" — §II.F, p. 14, txt 859.
- "It is the signal capture threshold, or equivalently the resolution. Eigenvalues larger than κ will correspond" — §II.F, p. 15, txt 890.
- "The change from λ to κ is exactly due to κ absorbing the contributions of the statistical fluctuations when we go" — §II.G, p. 15, txt 906.
- "descent in unregularized ridge regression has the same underlying mechanism as the “radiative mass generation” in" — §II.G, p. 15, txt 916.
- "that we have written down specifically integrate out all fluctuations in order to yield the deterministic quantities that" — §II.G, p. 15, txt 920.
- "varying P gives a “flow” between covariances of different amount of data." — §II.G, p. 16, txt 927.
- "The S transform also allows us to also estimate κ directly from a given training set, without full knowledge of the" — §III.E, p. 22, txt 1399.
- "and in-sample errors. By estimating the S-transform using only training data, one can arrive at prior results on" — §I.B, txt 401.
- "The first of these appears prominently in statistics when defining the effective" — §II.D, p. 10, txt 624.
- "degrees of freedom of a linear estimator, see for example section 7.6 of Hastie et al. (2009) and Hastie et al. (2022)." — §II.D, p. 10, txt 625.
- "However, when λ → 0 it is not clear that one can interchange" — §III.D, p. 21, txt 1301.
- "methods; some sufficient conditions are obtained in very recent work of Misiakiewicz and Saeed (2024), who obtain" — §III.D, p. 21, txt 1303.
- "this way, the renormalized ridge captures the inductive bias of overparameterization towards simple interpolating" — §III.F, p. 22, txt 1444.
- "We see that even when σϵ = 0, the second term (coming from the non-learnable higher modes) acts as an effective" — §III.G, p. 24, txt 1542.

Bears on the outline:

- Supports §5 bullet 3's quotation "is rescaled (or more properly renormalized)".
- Supports D§B.3's trace form, and supplies the reference B.3 lacks (correction 1). Supports B.3's second sub-bullet on generalized cross-validation and its quotation "using only training data" (the source's sentence is about the S-transform, from which kappa follows by $\kappa\simeq\hat S\lambda$).
- Weakens the outline's grouping of this paper with Howard et al. under "Integrating out" of unresolved modes (correction 4). The unresolved-modes-as-noise statement is here too, but in §III.G for plateau spectra, and it is a separate step from the renormalization of §II.G.
- Weakens §7a "The trace form of $\kappa$ holds within about 15 percent at zero ridge" only in this sense: the source derives the trace form in the proportional limit for Gaussian or rotation-invariant noise and flags the zero-ridge limit as delicate. It gives no finite-sample error.
- Supports §5 "The total learnability is the smoother's effective degrees of freedom of §2", with the normalization caveat (correction 12).
- Supports M8's "double descent" item: §III.F gives the mechanism in terms of $\gamma$ and $\kappa$.

Not found or open:

- The name "Silverstein equation": not found.
- A finite-sample bound on the error of $\kappa\simeq1/\operatorname{Tr}(K+\delta)^{-1}$: not found.
- §IV, §V, appendix A: not read.

---

#### Canatar, Bordelon, Pehlevan, 2021 (arXiv v6, 2022), 2006.13198

Read: abstract, Introduction, Results, Discussion, and Methods through "Modal errors" (p. 1–16) in full. PDF p. 4 and p. 10 opened for eqs. (4) and (9). Supplementary notes not read.

What it establishes:

- **Setting**, eq. (1), p. 3: minimize $\frac{1}{2\lambda}\sum_{\mu=1}^P(f(x^\mu)-y^\mu)^2+\frac12\langle f,f\rangle_{\mathcal H}$. So $\lambda$ is Simon et al.'s $\delta$. Noise variance $\sigma^2$. Eigenproblem under the data density, eq. (3). Eigenvalues $\eta_\rho$, target coefficients $\bar w_\rho$ in the basis $\psi_\rho=\sqrt{\eta_\rho}\phi_\rho$.
- **Generalization error**, eq. (4), p. 4:
  $E_g=\dfrac{1}{1-\gamma}\sum_\rho\dfrac{\eta_\rho}{(\kappa+P\eta_\rho)^2}\bigl(\kappa^2\bar w_\rho^2+\sigma^2P\eta_\rho\bigr)$, $\quad\kappa=\lambda+\sum_\rho\dfrac{\kappa\eta_\rho}{\kappa+P\eta_\rho}$, $\quad\gamma=\sum_\rho\dfrac{P\eta_\rho^2}{(\kappa+P\eta_\rho)^2}$.
  (The PDF prints the noise symbol in eq. (4) with a tilde. The surrounding text calls the term "$\sigma$-dependent".) Stated as the typical behaviour in a thermodynamic limit $P\to\infty$, with the remark that it describes average curves well at small $P$.
- **[reader's algebra] Correspondence with Simon et al.** Divide the kappa equation by $\kappa$ and set $\kappa=P\kappa_S$: $P=\lambda/\kappa_S+\sum_\rho\eta_\rho/(\eta_\rho+\kappa_S)$. So $\kappa_{\text{Canatar}}=n\,\kappa_{\text{Simon}}$ with $\lambda=\delta$. This matches Simon et al.'s Table 2 and Atanasov et al.'s "redefining $\kappa\to\kappa/P$". In this form the equation reads $\kappa=\lambda+\sum_\rho\eta_\rho(1-\mathcal L_\rho)$: the ridge plus the unlearned part of each eigenvalue. The mean estimator is $\sum_\rho\frac{P\eta_\rho}{P\eta_\rho+\kappa}\bar w_\rho\psi_\rho$ (p. 4), which is Simon et al.'s eq. (13).
- **Spectral bias**, eq. (5), p. 4, and Methods eqs. (15)–(17): normalized mode errors $E_\rho=\frac{1}{1-\gamma}\frac{\kappa^2}{(\kappa+P\eta_\rho)^2}$ are ordered opposite to the eigenvalues at every $P$, for $\sigma=0$.
- **Effective regularization and effective noise**, eq. (9), p. 10. Setting: rotation-invariant kernel, spherically isotropic data, degeneracy $N(D,K)\sim O(D^K)$, a separate limit $P,D\to\infty$ for each stage $L$ with $\alpha=P/N(D,L)$ finite. Then
  $E_g^{(L)}(\alpha)=\bar\eta_L\bar w_L^2\dfrac{\tilde\kappa^2+\tilde\sigma_L^2\alpha}{(\tilde\kappa+\alpha)^2-\alpha}+\sum_{K>L}\bar\eta_K\bar w_K^2$, with $\tilde\sigma_L^2=\dfrac{\sigma^2+E_g^{(L)}(\infty)}{\bar\eta_L\bar w_L^2}$ and $\tilde\lambda_L=\dfrac{\lambda+\sum_{K>L}\bar\eta_K}{\bar\eta_L}$,
  where $\bar\eta_K=N(D,K)\eta_K$. The peak of the noise term is at $\alpha=1+\tilde\lambda_L$, and the error diverges there only if $\tilde\lambda_L=0$ (observation 3, p. 10).
- **Band-limited case**, eq. (7), p. 7: $N$ equal eigenvalues, $\alpha=P/N$. At $\lambda=0$ with noise there is a divergence at $\alpha=1$. $\kappa_\lambda(\alpha)$ is said to be related to the Stieltjes transform of a Wishart matrix. Optimal ridge $\lambda^*=\sigma^2$ (p. 9).
- **Real data**, p. 5–6. (i) Two-layer tangent kernel on MNIST, 0 against 1 and 8 against 9, one-hot targets, 50 trials (Figure 1). (ii) Gaussian kernel with bandwidth $\omega=0.1$ and ridge $\lambda=0.01$ on MNIST and CIFAR-10, without noise and with $\sigma^2=0.5$, 160 trials (Figure 2). With noise the curve has a peak, caused by the variance alone. Eigenvalues come from the kernel eigenproblem on the dataset (uncentered kernel PCA). Agreement is described in words.
- **Assumptions the paper names**, p. 15: a Gaussian approximation for the average over the dataset in feature space, and a replica-symmetric ansatz.

Quotations:

- "kernel eigenvalues with K > L act as a regularizer in the current" — Results, observation 2 under eq. (9), p. 10, txt 518.
- "act as noise in the current" — same sentence pair, p. 10, txt 517.
- "curves. It will be interesting to see if analogues of these concepts can be defined for real datasets." — Discussion, p. 13, txt 642.
- "show that modes of the target function corresponding to zero eigenvalues of the kernel act effectively" — Results, heuristic 3, p. 7, txt 298.
- "average learning curves very well for finite P for even as low as a few samples. We observe that the variance" — Results, p. 4, txt 177.
- "a peak, a feature that has been named “double-descent” [3, 37]. By decomposing Eg into the bias and the" — Results, p. 6, txt 283.
- "approximation [79] and a replica symmetric ansätz [33]. While these assumptions were validated by the" — Discussion, p. 15, txt 708.
- "requires eigendecomposition of the kernel on the full dataset which is computationally costly. Second, its" — Discussion, p. 15, txt 705.

Bears on the outline:

- Supports §5 bullet 3's two quotations, with a narrowed scope (correction 5).
- Supports §5 bullet 1 (the spectral principle) with a proved ordering, for $\sigma=0$ and within the theory's approximations.
- Supports M8's double-descent item: the peak in $n$ needs noise or inexpressible target power, and sits at $\alpha=1+\tilde\lambda_L$ per stage.
- Supports §7a item 1 in kind: eigenvalues from the dataset, kernel regression on MNIST and CIFAR-10, agreement in words.

Not found or open:

- A general-spectrum statement that the unlearned tail acts as a ridge, beyond eq. (4) itself: not found in the main text.
- Supplementary Notes 1–6: not read.

---

#### Bordelon, Canatar, Pehlevan, 2020 (arXiv v7, 2021), 2002.02561

Read: abstract, §1–§5 (main text) in full; the two-column extraction garbles §2.2, so PDF p. 4–7 were opened for Propositions 1–3 and eqs. (11)–(33). Supplement not read.

What it establishes:

- **Setting**, eq. (1)–(2), p. 3: minimize $\sum_{i=1}^p(f(x_i)-y_i)^2+\lambda\|f\|_{\mathcal H}^2$, so $f(x)=y^\top(K+\lambda I)^{-1}k(x)$ and $\lambda$ is Simon et al.'s $\delta$. Targets are noiseless, $y_i=f^*(x_i)$. Eigenvalues $\lambda_\rho$ under the data density (eq. 6).
- **Proposition 2**, p. 5: under the continuous approximation, the diagonal elements $g_\rho$ of the averaged matrix satisfy $g_\rho(p,v)=\bigl(\frac{1}{\lambda_\rho}+v+\frac{p}{\lambda+\sum_\gamma g_\gamma(p,v)}\bigr)^{-1}$ (eq. 20).
- **Proposition 3**, p. 5: under that approximation, $E_\rho(p)=\frac{\langle\bar w_\rho^2\rangle}{\lambda_\rho}\bigl(\frac{1}{\lambda_\rho}+\frac{p}{\lambda+t(p)}\bigr)^{-2}\bigl(1-\frac{p\gamma(p)}{(\lambda+t(p))^2}\bigr)^{-1}$ (eq. 21), with $t(p)=\sum_\rho\bigl(\frac{1}{\lambda_\rho}+\frac{p}{\lambda+t(p)}\bigr)^{-1}$ (eq. 22) and $\gamma(p)=\sum_\rho\bigl(\frac{1}{\lambda_\rho}+\frac{p}{\lambda+t(p)}\bigr)^{-2}$ (eq. 23).
- **[reader's algebra]** With $\kappa=(\lambda+t)/p$, eq. (22) is $p=\lambda/\kappa+\sum_\rho\lambda_\rho/(\lambda_\rho+\kappa)$, Simon et al.'s eq. (6). This is the entry "$(t+\lambda)/n$" in Simon et al.'s Table 2.
- **Assumptions.** The approximation is made in deriving the PDE (17): in the Woodbury update for one new sample, numerator and denominator are averaged separately (eq. 19), and $p$ is treated as continuous. A replica calculation with a saddle-point approximation gives the same curves (§2.3). The paper calls its theory approximate and notes one artifact: $E_\rho$ depends only on $\bar w_\rho$.
- **Spectral principle**, §2.4, eq. (26), p. 6: for $\lambda_\gamma>\lambda_\rho$, $\frac{d}{dp}\log E_\rho>\frac{d}{dp}\log E_\gamma$. A marginal sample gives a larger percentage reduction in error for modes of larger eigenvalue. Mode errors fall asymptotically as $p^{-2}$. Total error can fall as a power law set by the spectrum and target: for $\bar w_\rho^2\lambda_\rho\sim\rho^{-a}$, $\lambda_\rho\sim\rho^{-b}$, $E_g\sim p^{-\min\{a-1,2b\}}$ in the ridgeless case (p. 5).
- **Learning stages**, §3.1, eq. (30), p. 6–7. Setting: inputs uniform on the sphere $\mathbb S^{d-1}$, dot-product kernel, $d\to\infty$, $\lambda_k\sim N(d,k)^{-1}$, $p=\alpha d^\ell$, large $\alpha$. Then $E_{km}(\alpha)/E_{km}(0)\approx1$ for $k>\ell$, $\text{const}/\alpha^2$ for $k=\ell$, and $0$ for $k<\ell$.
- **Experiments**, §4: tangent-kernel regression on the sphere with synthetic targets; finite networks through the Neural Tangents library; a Gaussian kernel with Gaussian data in $d=20$; and MNIST with a discrete measure of $\tilde p=8000$ images and a 3-layer tangent kernel (§4.4, Figure 4b, c).

Quotations:

- "networks fit successively higher spectral modes of" — abstract, p. 1, txt 15. The sentence runs over txt 13–16: "as the size of" / "the training set grows, kernel machines and neural" / "networks fit successively higher spectral modes of" / "the target function."
- "side is difficult so we resort to an approximation, where the" — §2.2, p. 4, txt 398.
- "numerator and denominator are averaged separately." — §2.2, p. 4, txt 399.
- "is an artifact of our approximation scheme, and in a full" — §2.2, p. 5, txt 573.
- "In this paper, we presented an approximate theory of the" — §5, txt 1096.
- "Aggregated NTK regression mode errors for the setup in (b). Eigenmodes of MNIST with larger eigenvalues are learned more rapidly" — Figure 4 caption, txt 1044.
- "set of size p ∼ O(dl ), modes with k < l are perfectly" — §1 contributions, p. 2, txt 82.

Bears on the outline:

- Supports §5 bullet 1. The outline capitalizes the first word of the quotation; the source has "as".
- The label [A] on that bullet can become [P]. Two cautions for the essay's wording: the principle is derived under an approximation the authors name, and the learning-stages result is for uniform data on a high-dimensional sphere.
- Supports M8's convention table (correction 11).

Not found or open:

- A statement about noise or about a peak in the learning curve: not found; the paper treats noiseless targets.
- Supplementary sections: not read.

---

#### Howard, Jefferson, Maiti, Ringel, 2025 (v3), 2405.06008

Read: abstract, §I, §II, §III, §IV and §IV.A (p. 1–18) in full; the opening of §V; appendix E and F captions. PDF p. 14 and p. 17 opened for eqs. (32)–(34) and (36)–(37). §V onward and appendices A–D not read.

What it establishes:

- **Setting**, §II, p. 5–8. Gaussian-process regression, eq. (1): $\tilde f(x_*)=K(x_*,X_n)[K(X_n,X_n)+\sigma^2 1]^{-1}y(X_n)$. So $\sigma^2$ is Simon et al.'s $\delta$. The number of points is Poisson with mean $\eta$. The dataset average is taken with replicas, giving the action (5), which is not quadratic.
- **Equivalent-kernel limit**, eqs. (6), (10)–(12), p. 7–8: for $\eta,\sigma^2\to\infty$ at fixed ratio, the action is quadratic and the average prediction is $\bar f_k=\frac{\lambda_k}{\lambda_k+\sigma^2/\eta}y_k$ (eq. 11). Modes with $\lambda_k\ll\sigma^2/\eta$ are decoupled from the inference and "could just as well have been integrated out".
- **What is integrated out**, §III, p. 8–13. Modes are split at a cutoff $\kappa$ (here an index, not Simon et al.'s threshold) into lesser ($k\le\kappa$) and greater ($k>\kappa$). First the greater feature modes $\varphi_{k>\kappa}$ are integrated out, with the feature distribution approximated as a multivariate Gaussian, which makes greater and lesser features independent (p. 11). The result is the interaction term (29)–(30), in which the greater process modes enter only through the replica-space matrix $C_{mn}=\sum_{k>\kappa}(f_{mk}-y_k)(f_{nk}-y_k)$ (eq. 27). For the average predictor $y_>$ is set to zero.
- **The step**, p. 13–14. Under the free theory of the greater modes, $\langle C_{y_>=0}\rangle=1\cdot\sum_{k>\kappa}\lambda_k$ (eq. 31). Take a shell with $\sum_{k=\kappa-\delta\kappa}^{\kappa}\lambda_k=:\delta c\ll\sigma^2$ (eq. 32). To leading order in $C$, replace $C$ by $\delta c\,1$. The ridge becomes $\sigma'^2=\sigma^2+\delta c$ (eq. 33).
- **The flow**, eq. (34), p. 14: $\sigma_c^2=\sigma^2+c$, where $c$ is the sum of the eigenvalues integrated out so far. What flows is the ridge parameter alone. The step can be repeated while $\delta c$ is smaller than the running ridge. The procedure breaks down when the smallest remaining eigenvalue is comparable to $\sigma_c^2$. The natural stopping point is the first learnable mode, $\lambda=\sigma_c^2/\eta$.
- **Which modes count as unlearnable.** In §IV a sharp rule: learnable for $k\le\kappa$, unlearnable for $k>\kappa$. In §IV.A, p. 17: with the "learnability factor" $L_k:=\frac{\sigma_{\mathrm{eff}}^2}{\eta\lambda_k+\sigma_{\mathrm{eff}}^2}$ (eq. 37), which is 0 for a learned mode, and $\sigma_{\mathrm{eff}}^2=\sigma^2+\sum_{k=\kappa+1}^N\lambda_k$, the cutoff $\kappa$ is found numerically so that $L_\kappa\approx T$ for a chosen threshold $T\in(0,1)$. Figure 1 uses $T=0.01$ (legend, p. 18). Appendix E says the choice of $T$ changes the prediction slightly at high $\eta$.
- **Prediction after the flow**, eq. (35)–(36), p. 16–17: $\hat y(x)=\sum_k\varphi_k(x)\frac{\lambda_k}{\lambda_k+\sigma_{\mathrm{eff}}^2/\eta}y_k$ and $\mathrm{MSE}=\frac1N\sum_kL_k^2y_k^2$. This is the equivalent-kernel formula with the renormalized ridge (footnote 9).
- **Does it match Simon et al.'s kappa equation?** The paper compares itself with Canatar et al. [5], not with Simon et al.: it says the result is similar, that the criterion in [5] is not sharp, and that replacing $C$ by its self-consistent mean gives the same average predictor as [5] (p. 13, p. 14). **[reader's algebra]** Simon et al.'s eq. (6) is $n\kappa=\delta+\sum_i\lambda_i(1-\mathcal L_i)$. Howard et al.'s is $\eta\cdot(\sigma_{\mathrm{eff}}^2/\eta)=\sigma^2+\sum_{k>\kappa}\lambda_k$. They coincide when $1-\mathcal L_i$ is replaced by a step at the cutoff, with $\sigma_{\mathrm{eff}}^2/\eta$ in the place of Simon et al.'s $\kappa$. The learned fraction $\lambda_k/(\lambda_k+\sigma_{\mathrm{eff}}^2/\eta)$ then has the form of eq. (7). The overfitting factor $\mathcal E_0$ of Simon et al. has no counterpart in eq. (36).
- **Scaling**, §IV, p. 15: for $\lambda_k\propto k^{-(1+\alpha)}$ and $\sigma^2=0$, the number of learnable modes scales linearly with the dataset size and the loss as $\eta^{-\alpha}$. The authors say the system then sits at the threshold of the equivalent-kernel approximation, where an order-of-magnitude estimate is expected.
- **Experiments**, §IV.A, Figure 1, p. 16–18: MNIST (8 against 9, 0 against 1; $N=9{,}837$ and $N=10{,}564$) and CIFAR-10 (ship against truck, automobile against bird; $N=10{,}000$), tangent kernel of a fully connected ReLU network, $\sigma^2=10^{-8}$. Both the theory of [5] and the renormalized equivalent-kernel theory follow the empirical scaling; the unrenormalized equivalent kernel does not.
- **Gaussianity of features**, appendix F, p. 38: feature modes of these datasets are often Gaussian, but at very high $k$ they are better described by a Cauchy distribution.

Quotations:

- "Gaussian Process (GP) Regression. We systematically integrate out the unlearnable modes of the" — abstract, txt 20.
- "cases, this results in a universal flow of the ridge parameter, which becomes input-dependent in the" — abstract, txt 22.
- "(fmk with k > κ). To this end, we approximate P [φ] as a multivariate Gaussian distribution." — §III, p. 11, txt 550.
- "We may now repeat this procedure iteratively, as long as δc is smaller than the effective" — §III, p. 14, txt 773.
- "our result in that their κ is the original ridge parameter plus all the eigenfunctions which are" — §III, p. 14, txt 788.
- "there is no notion of RG, nor of a Wilsonian cut-off or RG flows. The same largely holds" — §III, p. 14, txt 790.
- "is not sharp as in our case, but is instead controlled by the ratio of κ over the number of" — §III, p. 14, txt 792.
- "C with its self-consistent mean-value leads to the same average predictor as in [5]." — §III, p. 13, txt 704.
- "of the EK approximation, where it is expected to provide a correct order of magnitude" — §IV, p. 15, txt 863.
- "slightly changes the RG theory prediction at high η, the effect is relatively minor." — appendix E, Figure caption, txt 2538.
- "better described by a Cauchy distribution." — appendix F, p. 38, txt 2488.

Bears on the outline:

- Supports M9 as planned: one step, eqs. (31)–(33), with its condition $\delta c\ll\sigma^2$ and the Gaussian-features assumption.
- Weakens §5 "Howard et al. obtain the same shift as a step-by-step flow" (correction 3). A wording the source supports: the flow reproduces the ridge-plus-tail form of the effective regularization, with a sharp cutoff where the kernel theory has a soft one.
- Weakens the pairing with Atanasov et al. (correction 4): the source itself says the works of [5] and [7] (Atanasov et al.) have no Wilsonian cutoff or flow.
- Bears on §5 "unresolved target modes act as noise": in this paper the target's greater modes are set to zero for the average predictor (p. 13), and their contribution to the loss is added afterwards by summing $y_k^2$ over unlearnable modes. The flow itself moves only the ridge.
- Bears on §7a item 1: a second paper reporting approximately Gaussian feature modes on MNIST and CIFAR-10, with the tail exception of appendix F.

Not found or open:

- A comparison with Simon et al.'s equations: not found. Simon et al. is cited only for the Gaussianity of features (txt 1126, 2484).
- A flow equation in differential form: not found; the flow is given as eq. (34).
- §V (non-Gaussian features), appendices A–D: not read.

---

#### Bartlett, Long, Lugosi, Tsigler, 2020 (arXiv v3), 1906.11300

Read: abstract, §1–§4 (p. 1–8) in full. PDF p. 5–7 opened for Definition 3 and Theorems 4 and 6. Proofs (§5 onward, appendices) not read.

What it establishes:

- **Setting**, Definitions 1–2, p. 4–5. Linear regression in a separable Hilbert space, covariance $\Sigma=\mathbb E[xx^\top]$ with eigenvalues $\lambda_1\ge\lambda_2\ge\dots$. Assumptions: mean zero; $x=V\Lambda^{1/2}z$ with the components of $z$ independent and $\sigma_x^2$-subgaussian; conditional noise variance at least $\sigma^2$; noise $\sigma_y^2$-subgaussian given $x$; almost surely the data span $n$ dimensions after projecting out any eigenvector. Estimator: the minimum-norm interpolant $\hat\theta=X^\top(XX^\top)^{-1}y$ (eq. 1). Excess risk $R(\theta)$.
- **Effective ranks**, Definition 3, p. 5: $r_k(\Sigma)=\dfrac{\sum_{i>k}\lambda_i}{\lambda_{k+1}}$, $\quad R_k(\Sigma)=\dfrac{(\sum_{i>k}\lambda_i)^2}{\sum_{i>k}\lambda_i^2}$. Lemma 5, p. 6: $r_k(\Sigma)\le R_k(\Sigma)\le r_k^2(\Sigma)$.
- **Theorem 4**, p. 5–6. There are constants $b,c,c_1>1$ depending on $\sigma_x$. Let $k^*=\min\{k\ge0:r_k(\Sigma)\ge bn\}$. Let $\delta<1$ with $\log(1/\delta)<n/c$. If $k^*\ge n/c_1$ then $\mathbb E R(\hat\theta)\ge\sigma^2/c$. Otherwise, with probability at least $1-\delta$,
  $R(\hat\theta)\le c\Bigl(\|\theta^*\|^2\|\Sigma\|\max\Bigl\{\sqrt{\tfrac{r_0(\Sigma)}{n}},\tfrac{r_0(\Sigma)}{n},\sqrt{\tfrac{\log(1/\delta)}{n}}\Bigr\}\Bigr)+c\log(1/\delta)\,\sigma_y^2\Bigl(\tfrac{k^*}{n}+\tfrac{n}{R_{k^*}(\Sigma)}\Bigr)$,
  and $\mathbb E R(\hat\theta)\ge\dfrac{\sigma^2}{c}\Bigl(\dfrac{k^*}{n}+\dfrac{n}{R_{k^*}(\Sigma)}\Bigr)$.
  A further lower bound for the first term holds with probability at least $1/4$ for a suitable $\theta^*$ and Gaussian data.
- **Stated condition for benign overfitting**, p. 7: a sequence $\Sigma_n$ with $\|\Sigma_n\|=1$ is benign if $\lim\frac{r_0(\Sigma_n)}{n}=\lim\frac{k_n^*}{n}=\lim\frac{n}{R_{k_n^*}(\Sigma_n)}=0$. In words (p. 6): the eigenvalues should have a small sum compared to $n$, and there should be many eigenvalues no larger than $\lambda_{k^*}$, more than $n$ of them in the sense of the effective rank.
- **Theorem 6**, p. 7. (1) If $\mu_k(\Sigma)=k^{-\alpha}\ln^{-\beta}(k+1)$, then $\Sigma$ is benign iff $\alpha=1$ and $\beta>1$. (2) If $\mu_k(\Sigma_n)=\gamma_k+\epsilon_n$ for $k\le p_n$ and 0 otherwise, with $\gamma_k=\Theta(\exp(-k/\tau))$, then $\Sigma_n$ is benign iff $p_n=\omega(n)$ and $ne^{-o(n)}=\epsilon_np_n=o(n)$.
- **Scope**, §4, p. 8: the theorem does not apply to the tangent-kernel regime, because the features there are not a linear transform of independent components.

Quotations:

- "occurs if and only if there are many low variance (and hence unimportant) directions in parameter" — §1, p. 2, txt 75.
- "space where the label noise can be hidden." — §1, p. 2, txt 76.
- "small, the smallest eigenvalues of Σ must decay slowly." — §1, p. 2, txt 81.
- "large but finite dimensions: in an infinite-dimensional setting, benign overfitting occurs only for" — §1, p. 2, txt 83.
- "a narrow range of decay rates of the eigenvalues. On the other hand, it occurs with any suitably" — §1, p. 2, txt 84.
- "essential for benign overfitting in this setting: the number of non-zero eigenvalues should be large" — §3.1, p. 6, txt 329.
- "assumptions of Theorem 4 do not apply in this case. In particular, the assumption that the random" — §4, p. 8, txt 431.
- "that the slow decay of the eigenvalues of the NTK is in contrast to the case of the gaussian and" — §4, p. 8, txt 434.

Bears on the outline:

- Supports §5 bullet 4's phrase "needs many unimportant directions". The label [A] can become [P].
- Weakens "What this explains at once" as far as benign overfitting goes (correction 7). The theorem is about label noise hidden by the interpolant, for a model with independent subgaussian components. For a fixed kernel with a power-law spectrum steeper than $1/k$, Theorem 6(1) says overfitting is not benign. The paper does not express its condition through an effective regularization.
- Supplies M8's "Bartlett et al.'s condition": Definition 3, $k^*$, and the three limits on p. 7.

Not found or open:

- Any statement relating $r_k$, $R_k$ to an effective regularization or to learnability: not found.
- Proofs: not read.

---

#### Hastie, Montanari, Rosset, Tibshirani, 2019 (arXiv), 1903.08560

Read: §1 summary of results (txt 90–320, in part), §2.2–§2.4, §3.1–§3.2 (p. 8–10). PDF p. 10 opened for Theorem 1 and eq. (8). §4 onward not read.

What it establishes:

- **Setting.** $\gamma=p/n$. Minimum-norm least squares $\hat\beta=(X^\top X)^+X^\top y$ (eq. 4), the limit of ridge $\hat\beta_\lambda=(X^\top X+n\lambda I)^{-1}X^\top y$ as $\lambda\to0^+$. Proposition 1 (p. 9): gradient descent from zero on the least-squares loss converges to it.
- **Proposition 2**, p. 9 (a known result, cited to Serdobolskii and to Tulino and Verdú): for $x=\Sigma^{1/2}z$ with i.i.d. entries of $z$ having zero mean, unit variance, finite fourth moment, and $\lambda_{\min}(\Sigma)\ge c>0$, as $n,p\to\infty$ with $p/n\to\gamma<1$, the risk tends almost surely to $\sigma^2\frac{\gamma}{1-\gamma}$.
- **Theorem 1**, p. 10: for $x$ with i.i.d. entries of zero mean, unit variance and a finite moment of order $4+\eta$, and $\|\beta\|_2^2=r^2$, as $p/n\to\gamma$: bias $B_X\to r^2(1-\frac1\gamma)$ (eq. 6) and variance $V_X\to\sigma^2\frac{1}{\gamma-1}$ (eq. 7), for $\gamma>1$.
- **Isotropic risk**, eq. (8), p. 10: $R_X(\hat\beta;\beta)\to\sigma^2\frac{\gamma}{1-\gamma}$ for $\gamma<1$, and $r^2(1-\frac1\gamma)+\sigma^2\frac{1}{\gamma-1}$ for $\gamma>1$.
- **Where the peak is.** The risk diverges at $\gamma=1$ from both sides. Below 1 it is pure variance. Above 1, for $\mathrm{SNR}=r^2/\sigma^2\le1$ it decreases monotonically to the null risk $r^2$; for $\mathrm{SNR}>1$ it has a local minimum at $\gamma=\frac{\sqrt{\mathrm{SNR}}}{\sqrt{\mathrm{SNR}}-1}$ and approaches $r^2$ from below (p. 10). In the well-specified isotropic case the global minimum is in the underparametrized regime (§1 summary).

Quotations:

- "not depend on β, Σ (see Proposition 2). Interestingly, the asymptotic risk diverges as we approach the" — §1 summary, txt 244.
- "interpolation boundary (as γ → 1)." — §1 summary, txt 245.
- "On (0, 1), there is no bias, and the variance increases with γ; on (1, ∞), the bias increases with γ, and the" — §3.2, p. 10, txt 622.
- "In either case, the risk approaches the null risk as γ → ∞, and achieves its global minimum in the" — §1 summary, txt 254.
- "3. Optimally-tuned ridge regression uses a non-vanishing regularization λ > 0, and dominates the" — §1 summary, txt 259.

Bears on the outline:

- Supports M8's double-descent item with the simplest closed form. It agrees with Atanasov et al.'s isotropic case (§III.C) and Canatar et al.'s eq. (7) at $\lambda=0$.
- A caution for §5 "What this explains at once: double descent": in this exact case the second descent does not go below the best underparametrized risk when the model is well specified.

Not found or open:

- §4–§8 (anisotropic features, misspecification, ridge, cross-validation, nonlinear model): not read.

---

#### Belkin, Hsu, Ma, Mandal, 2019 (arXiv v2), 1812.11118

Read: abstract, §1–§4 (p. 1–11) in full; appendix C headings and captions by search. Appendix A proof not read.

What it establishes:

- **The claim.** A risk curve with two descents as a function of the capacity of the function class at fixed sample size. Capacity is the number of parameters (p. 3). The peak is at the interpolation threshold.
- **Models and datasets.**
  - Random Fourier features with minimum-norm least squares, MNIST subset, $n=10^4$, peak at $N=10^4$ features (Figure 2, p. 5). The kernel machine $h_{n,\infty}$ outperforms every finite $N$ (p. 4).
  - Same on CIFAR-10, 20-Newsgroups, TIMIT, SVHN (appendix C.1–C.2, by captions, txt 767–943). Random ReLU features on MNIST and SVHN (appendix, txt 961).
  - Fully connected network with one hidden layer on MNIST, $n=4\cdot10^3$, $d=784$, $K=10$, threshold observed at $n\cdot K$ parameters (Figure 4, p. 8). A CIFAR-10 two-class subset, $n=960$ (appendix, txt 1034).
  - Random forests on MNIST, $n=10^4$ (Figure 5, p. 9), and $L_2$-boosting (appendix E).
  - A one-dimensional synthetic model (appendix C.4).
- **Mechanism proposed**, p. 3 and p. 6. Capacity does not measure fit to the right inductive bias. The appropriate bias is smoothness as measured by a function-space norm. Past the threshold, a larger class contains interpolants of smaller norm, so the minimum-norm interpolant improves, approaching the kernel solution. Near the threshold, features only weakly present in the data are forced to fit it exactly. For noiseless data the claim is made precise in appendix A (Theorem 1, a bound increasing in the norm).
- **Why it was missed**, p. 10: regularization of all forms attenuates the peak; the peak is narrow; early stopping regularizes.

Quotations:

- "predictors obtained at the interpolation threshold typically have high risk, we show that increasing" — §1, p. 3, txt 118.
- "the function class capacity beyond this point leads to decreasing risk, typically going below the risk" — §1, p. 3, txt 119.
- "(In this paper, function class capacity is identified" — §1, p. 3, txt 111.
- "with the number of parameters needed to specify a function within the class.) The bottom of the" — §1, p. 3, txt 112.
- "contain more candidate predictors compatible with the data, we are able to find interpolating" — §1, p. 3, txt 130.
- "threshold), features not present or only weakly present in the data are forced to fit the training data" — §2, p. 6, txt 304.
- "all forms, can both prevent interpolation and change the effective capacity of the function class," — §4, p. 10, txt 445.
- "(N = n random features) yields the least accurate predictor. (In fact, it has no predictive ability" — §2, p. 4, txt 182.

Bears on the outline:

- Supports §5 bullet 4 that double descent is Belkin et al.'s observation. The label [A] can become [P].
- Weakens "What this explains at once" (correction 7): the paper's axis is model size at fixed $n$, and its limiting kernel machine has no peak. The kernel formulas of §5 give a peak along $n$. A random-features model, which has both axes, is treated in Atanasov et al. §IV (not read) and in Hastie et al. §8 (not read).
- The paper's mechanism is the minimum-norm bias, which is the outline's M12 and M6b, more than its §5.

Not found or open:

- A formula for the risk curve: not found; the paper is empirical apart from appendix A.

---

#### Wei, Hu, Steinhardt, 2022 (v1), 2203.06176

Read: abstract, §1–§5 (p. 1–8) and §6 opening in full (the paper has no printed page numbers, so pages here are PDF page indices); appendix A statements (Hypothesis 6, Theorem 8, Propositions 9–10) from the text file only; proof of Proposition 4 (appendix C); appendix G. PDF p. 3–8 opened for eqs. (1)–(7), Table 2, Hypothesis 1, Theorem 2.

What it establishes:

- **Conventions**, §2.1, p. 3. $X\in\mathbb R^{N\times P}$, $N$ samples, $P$ dimensions. $\hat\Sigma=\frac1NX^\top X$ with eigenvalues $\hat\lambda_i$. Ridge objective $\frac1N\sum_i(y_i-\hat\beta^\top x_i)^2+\lambda\|\hat\beta\|_2^2$, so $\lambda=\delta/N$ in Simon et al.'s convention. Labels noiseless and linear, $y=\beta^\top x$; noise is absorbed as an extra dimension (§3.3).
- **Effective regularization**, eq. (4), p. 7: $\kappa(\lambda,N)$ is the positive solution of $1=\dfrac\lambda\kappa+\dfrac1N\sum_{i=1}^P\dfrac{\lambda_i}{\kappa+\lambda_i}$. **[reader's algebra]** Multiplying by $N$ gives Simon et al.'s eq. (6) with $\delta=N\lambda$: the same kappa.
- **The "local random matrix law"**, Hypothesis 1 (informal), p. 7. The local Marchenko–Pastur law holds over $S\subseteq\mathbb R_{>0}$ if, for every deterministic $v$ with $v^\top\Sigma v\le1$, uniformly over $\lambda\in S$:
  - eq. (5): $\dfrac1N\sum_{i=1}^N\dfrac{1}{\hat\lambda_i+\lambda}\approx\dfrac1\kappa$,
  - eq. (6): $v^\top\lambda(\lambda I+\hat\Sigma)^{-1}v\approx v^\top\kappa(\kappa I+\Sigma)^{-1}v$.
  "Local" is the sense of Knowles and Yin (2017): a non-asymptotic statement with error terms (appendix A, Hypothesis 6, eqs. 10–11, error of order $N^{-1/2+o(1)}$ times factors in $\kappa$ and $\partial\kappa/\partial\lambda$; read from the text file only). Known to hold when $x$ is a linear function of independent random variables with bounded moments, under conditions listed in appendix A (txt 1452–1462).
  - **[reader's algebra]** $\frac1N\sum_i\frac{1}{\hat\lambda_i+\lambda}=\operatorname{Tr}(XX^\top+N\lambda I)^{-1}$. So eq. (5) is $\kappa\approx1/\operatorname{Tr}(K+\delta)^{-1}$, B.3's trace form.
- **The trace form at zero ridge.** Proposition 4, p. 9: if Hypothesis 1 holds as $\lambda\to0$ and $\lambda_i\asymp i^{-1-\gamma}$, then $N^{-1}\operatorname{Tr}((XX^\top)^{-1})\asymp N^{\gamma}$. Its proof (appendix C) starts from $\operatorname{Tr}((XX^\top)^{-1})=\frac1N\sum_i\frac{1}{\hat\lambda_i}\approx\frac1\kappa$ with $\kappa=\kappa(0,N)$. The paper uses this to estimate the decay exponent of the population spectrum from training data. An estimator $\hat\kappa:=\bigl(\frac1N\sum_i(\lambda+\hat\lambda_i)^{-1}\bigr)^{-1}$ is written out in §4.2 (p. 6) and appendix G.
- **The claim about generalized cross-validation.** $\mathrm{GCV}_\lambda:=\bigl(\frac1N\sum_{i=1}^N\frac{\lambda}{\lambda+\hat\lambda_i}\bigr)^{-2}R_{\mathrm{empirical}}(\hat\beta_\lambda)$ (eq. 3, p. 4). Empirically it predicts the generalization risk of kernel ridge regression on these kernels (§4.1). Theorem 2 (informal), p. 8: if Hypothesis 1 holds over $S=(\frac12\lambda,\frac32\lambda)$, then $|\mathrm{GCV}_\lambda-R(\hat\beta_\lambda)|\lesssim N^{-1/2+o(1)}\cdot\frac1\lambda$, under $\mathbb E[y^2]\le1$, $\mathbb E\|x\|_2^2\le1$. Proposition 3: $|\mathrm{GCV}_\lambda-R^\lambda_{\mathrm{omni}}|\lesssim N^{-1/2+o(1)}(1+(N\lambda)^{-3/2})$. Omniscient estimate, eq. (1), p. 3: $R^\lambda_{\mathrm{omni}}=\frac{\partial\kappa}{\partial\lambda}\kappa^2\sum_i\frac{\lambda_i}{(\kappa+\lambda_i)^2}(\beta^\top v_i)^2$.
- **Kernels and datasets**, §2.3, p. 4. Empirical tangent kernels (Jacobian features at given parameters) of ResNet-18, 34, 50, 101, at random initialization and after ImageNet pretraining, with re-initialized output layers. Datasets: CIFAR-10, CIFAR-100, Fashion-MNIST, Flowers-102, Food-101. Table 2 pairs (p. 7): Fashion-MNIST / ResNet-18 at initialization; CIFAR-10 / ResNet-18, CIFAR-100 / ResNet-34, Flowers-102 / ResNet-50, Food-101 / ResNet-101 pretrained. Sample sizes up to 60,000 for Fashion-MNIST and 75,750 for Food-101 (Figure 4 legends, p. 6). Appendix H repeats with last-layer activations.
- **How good**, §4.1, p. 6: over 90% of predictions have at most 0.09 error, relative and absolute; nearly perfect at large $N\lambda$, diverging slightly at small $N\lambda$. Table 2, p. 7: correlations of GCV with the true risk 0.996, 0.999, 0.996, 0.999, 0.979 for the five pairs.
- **Evidence for the hypothesis**, appendix G: eqs. (5) and (6) cannot be checked directly. The paper checks that $f(\lambda,N)=y^\top(XX^\top+N\lambda I)^{-1}y$ plotted against $\hat\kappa(\lambda,N)$ traces nearly one curve across $N$ (Figure 6).
- **Other findings**: the ground-truth function has effectively infinite norm, so norm-based bounds point the wrong way (§3.1, Table 2 negative correlations); $\hat\Sigma$ converges slowly to $\Sigma$, which makes the omniscient estimate hard to evaluate from data (§3.2, p. 5); pretrained kernels have slower eigenvalue decay but better alignment (§6).

Quotations:

- "the GCV estimator converges to the generalization" — abstract, txt 16.
- "risk whenever a local random matrix law holds." — abstract, txt 17.
- "We assume a local version of the Marchenko-Pastur law as" — §5.1, p. 7, txt 644.
- "regularization, as it captures the combined effect of the" — §5.1, p. 7, txt 657.
- "Hypothesis 1 is known to hold when x is a linear function" — §5.1, p. 7, txt 701.
- "in even greater generality, as an instance of the universality" — §5.1, p. 7, txt 705.
- "Proof of Proposition 4. Let κ = κ(0, N ). Applying the Marchenko-Pastur law (5) at λ = 0, we have that" — appendix C, txt 3220.
- "predicted and actual empirical risks, with over 90% of all" — §4.1, p. 6, txt 522.
- "predictions having at most 0.09 error in both relative and" — §4.1, p. 6, txt 523.
- "are nearly perfect for large N λ and only diverge slightly for" — §4.1, p. 6, txt 525.
- "Examining Figure 6, we find that the curves traced out for different values of N almost coincide, as predicted by Hypothesis 1," — appendix G, txt 3565.
- "generalization include the slow convergence of the empirical covariance matrix and the fact that noise and signal are" — §1, p. 1, txt 53.

Bears on the outline:

- Supports D§B.3's trace form and supplies a second reference, including its use at zero ridge (correction 1). The source treats it as a hypothesis to be checked on data, which is what §7a did.
- Weakens §7a item 1's citation (correction 9). What the paper shows on real data is that GCV tracks test risk and that eqs. (5) and (6) are mutually consistent. It does not compare measured learnabilities with $\lambda_i/(\lambda_i+\kappa)$ for a population spectrum, and it argues the population spectrum is hard to get.
- Supports the direction of §7a's "Consequence for the essay", with a difference in kind worth one clause: these are empirical kernels of trained or randomly initialized ResNets, where §7a used analytic kernels.
- Bears on §7a's zero-ridge emphasis: the theorem's bound grows as $1/\lambda$, and the reported accuracy is best at large $N\lambda$.

Not found or open:

- The formal Hypothesis 6 (eqs. 10–11) was read from the text file only; its formulas are not reproduced here.
- A test at exactly zero ridge of eq. (5) against a population kappa: not found.
- Appendices B, D, E, F, H: not read.

---

#### Seeger, 2002, JMLR 3:233–269 (seeger02a)

Read: abstract; §2.1–§2.3 (p. 241–244); §3.1 and §3.1.1 (p. 245–246); the regression paragraph of the discussion (p. 262–263). PDF p. 244–246 opened for eqs. (11), (12), (14)–(18). §1, §3.2, §4 and the appendix proof not read.

What it establishes:

- **Whether the divergence is given: yes.** §2.2, p. 243–244. Prior $P$: zero-mean Gaussian process with kernel $K$. Posterior approximation $Q$: the process obtained from a Gaussian $Q(y_S|S)=N(K_S\hat\alpha_S,\Sigma_S)$ on the training outputs (eq. 8) by the prior's conditional (eq. 7). Because $dQ/dP=Q(y_S|S)/P(y_S)$, the divergence between the processes equals the divergence between the two $n$-dimensional Gaussians.
- **Its form**, eq. (11), p. 244:
  $D[Q\|P]=\tfrac12\log\bigl|\Sigma_S^{-1}K_S\bigr|+\tfrac12\operatorname{tr}\bigl(\Sigma_S^{-1}K_S\bigr)^{-1}+\tfrac12\hat\alpha_S^\top K_S\hat\alpha_S-\tfrac n2.$
  With $\Sigma_S=(W+K_S^{-1})^{-1}$ and $A=I_n+W^{1/2}K_SW^{1/2}$ (eqs. 14, 16), eq. (18), p. 246: $D[Q\|P]=\tfrac12\log|A|+\tfrac12\operatorname{tr}A^{-1}+\tfrac12\hat\alpha_S^\top K_S\hat\alpha_S-\tfrac n2$. Here $W$ is the diagonal matrix of the Laplace approximation for the logistic likelihood (eq. 15).
- **Comparison with the outline's formula [reader's algebra].** For regression with Gaussian noise of variance $\delta$, the exact posterior on the training outputs has $\hat\alpha_S=(K+\delta)^{-1}y$ and $\Sigma_S=(K^{-1}+\delta^{-1}I)^{-1}$, that is, $W=I/\delta$. Then $\Sigma_S^{-1}K=I+K/\delta$, and eq. (11) gives
  - $\tfrac12\log|I+K/\delta|=\tfrac12\sum_j\log(1+\mu_j/\delta)$,
  - $\tfrac12\operatorname{tr}(I+K/\delta)^{-1}-\tfrac n2=-\tfrac12\operatorname{tr}[K(K+\delta)^{-1}]=-\tfrac12\sum_i\hat L_i$,
  - $\tfrac12\,y^\top(K+\delta)^{-1}K(K+\delta)^{-1}y$.
  These are the three terms of the outline's formula, with the same signs and the same factor $\tfrac12$. **The outline's formula is Seeger's eq. (11) at $W=I/\delta$.** Seeger does not write this specialization.
- **The theorem**, Theorem 2, p. 244: for any data distribution over $\mathcal X\times\{-1,+1\}$, with probability at least $1-\delta$ over samples of size $n$, $\mathrm{gen}(Q)\le\mathrm{emp}(S,Q)+D^{-1}_{\mathrm{Ber}}(\mathrm{emp}(S,Q),\varepsilon)$ with $\varepsilon=\frac1n\bigl(D[Q\|P]+\log\frac{n+1}{\delta}\bigr)$ (eq. 12). It is for the Gibbs classifier, which samples $y_*$ from $Q$ and outputs its sign, under zero-one loss.
- **Regression**, p. 262–263: applying the theorem to regression with an unbounded convex loss is named an open problem, not possible for an unrestricted data distribution, and challenging even for Gaussian-process regression.
- **Size of the term**, §3.1.1, p. 246: all eigenvalues of $A$ lie in $(1,1+\lambda_{\max}/4)$ for the logistic case, and $\tfrac12\log|A|+\tfrac12\operatorname{tr}A^{-1}$ lies between $n/2$ and $\tfrac n2(\log(1+\lambda_{\max}/4)+(1+\lambda_{\max}/4)^{-1})$. The $1/4$ comes from the logistic likelihood and does not carry to regression.

Quotations:

- "show how to compute the relative entropy (1) between such prior and posterior Gaussian" — §2, p. 241, txt 418.
- "2.2 The Relative Entropy between Posterior and Prior Gaussian Process" — section heading, p. 243, txt 522.
- "This formula depends of course on the parameters α̂ S and ΣS of the posterior approximation" — §2.2, p. 244, txt 577.
- "paper, by applying the PAC-Bayesian theorem of McAllester (1999a), we prove distributionfree generalisation error bounds for a wide range of approximate Bayesian GP classification" — abstract, txt 15.
- "Another problem is whether the PAC-Bayesian theorem can be applied to regression" — §5 discussion, p. 262, txt 1889.
- "estimation models, using an unbounded, convex loss (instead of the bounded, non-convex" — p. 262, txt 1890.
- "unbounded losses, even in the special case of Gaussian process regression." — p. 263, txt 1902.
- "δ not extremely small), the expression ε(δ, n, P, Q) in (12) is dominated by this term." — §3.1.1, p. 246, txt 721.

Bears on the outline:

- Supports §5 bullet "Where §2's bound and §5's curve meet": the formula is confirmed against eq. (11), and M8b's "Check against Seeger 2002" can be closed. The derivation on the companion can start from eq. (11) and take two lines.
- Weakens the same bullet's clause "which is the complexity term of a PAC-Bayes bound" (correction 6). In Seeger the term is the complexity term of a bound for classification by the Gibbs classifier. For squared-loss regression Seeger offers no bound and says why.
- Supports the first sub-bullet of "Where they do not meet": the divergence is infinite at zero ridge in the specialized formula, since $\log(1+\mu_j/\delta)\to\infty$, and Seeger defines $D[Q\|P]=\infty$ when $Q$ is not absolutely continuous with respect to $P$ (§1.2, txt 263).

Not found or open:

- The regression specialization written out: not found.
- A PAC-Bayes bound for Gaussian-process regression: not found; stated open.
- §4 experiments and the appendix proof of Theorem 1: not read.

---

### Reader's side check (not from any source)

For §7a item 3. In Simon et al.'s discrete setting with all $M$ eigenvalues equal to $\lambda$, the full kernel matrix is $M\lambda I$, so the training Gram matrix is $M\lambda I_n$ and $1/\operatorname{tr}K^{-1}=M\lambda/n$. Eq. (6) at zero ridge gives $\kappa=\lambda(M-n)/n$, and each mode's learnability averages to $n/M=\lambda/(\lambda+\kappa)$ exactly. The ratio of the trace form to $\kappa$ is $1/(1-n/M)$: 1.09, 1.20, 1.33 at $n/M=1/12,1/6,1/4$. The outline's measured ratios were 1.05, 1.15, 1.28. So in this toy case the finite-population inflation belongs entirely to the trace form, and has about the size §7a observed.


---

## Appendix C. Reader's notes: width against depth (outline §7)

Conventions. S = the scratchpad. Quotations are copied from the extracted .txt files, typos and dropped hyphens included, one per line. Formulas were read from the PDFs and are given outside the quotations. For the book, “p.” is the printed page; the PDF page is the printed page plus 8. Statements marked [mine] are my own arithmetic or identification from the formulas read, and are not statements of the source.

### Corrections the outline needs

1. **T5 note and M5: Schoenholz et al. cannot source the ReLU case.** The outline says the ReLU closed forms "must be worked from Schoenholz et al. and PDLT chapter 5". Schoenholz et al. exclude ReLU by name (Discussion, p. 10), tanh is the only activation the paper names (for the phase diagram of Fig. 1(a) and in the discussion of $\xi_q$), and they give no closed form. The two recalled claims are confirmed, but by the book alone: the single-input recursion for a scale-invariant activation is $K^{(\ell+1)}_{00} = C_b + \chi K^{(\ell)}_{00}$ with $\chi = A_2 C_W$ (5.63, 5.62, p. 123), and criticality is $(C_b, C_W) = (0, 1/A_2)$, which is $(0, 2)$ for ReLU (5.67, p. 124), with weight variance $C_W/n_{\ell-1}$ (2.20, p. 48). The outline's phrase "weight variance $2/\text{fan-in}$" omits the second condition, zero bias variance.

2. **T5 and F1: the lesson as described does not fit a ReLU network.** T5 is "T1 again on a second map. Linearizing at a fixed point gives a length, here a depth." For ReLU the variance map is already linear, so there is nothing to linearize, and at criticality every value is a fixed point (a line of fixed points, p. 124). The three-curve picture F1 wants ("the correlation map of a random network below, at and above criticality") is Schoenholz et al.'s Fig. 2(a). Its caption names no activation; tanh is the only one the paper names. For ReLU the book gives a two-input map only at criticality (5.162, p. 150), where the angle between two inputs decays as a power law, $\psi^{(\ell)} \approx (3/\rho)/\ell$ with $\rho = 1/\pi$ (5.166, 5.163). So the essay must choose: tanh for the nonlinear map with a fixed point, a linearization and a diverging depth scale; or ReLU for the familiar initialization. Using ReLU for the first is unsupported by either source.

3. **§7 bullet 1: the trainability sentence is a hypothesis tested by experiment, on a mean-field approximation.** The words "may be trained precisely when information can travel through them" are exact (abstract). In the body the claim is a stated hypothesis of a necessary condition (p. 2, p. 8), and the finding is that networks “appear to be trainable” up to about $6\xi_c$, with the factor unexplained (p. 9). Evidence: fully connected networks, depth 10 to 300, $\sigma_w^2$ from 1 to 4, $\sigma_b^2 = 0.05$, MNIST and CIFAR10, SGD and RMSProp, training accuracy. The depth scales come from expanding the mean-field recursions, and the backward analysis needs a further independence approximation. Nothing here is a theorem about finite networks. Also: there are two depth scales, and only $\xi_c$ diverges; $\xi_q$ stays finite.

4. **T6, M10, F7: “grows as $L/n$” is the leading term only.** Exact, for equal hidden widths $n$ and a single input: $G_4^{(\ell)} - (G_2^{(\ell)})^2 = [(1+2/n)^{\ell-1} - 1]\,(G_2^{(\ell)})^2$ (3.28, p. 62). Leading order in $1/n$ at fixed depth: $2(\ell-1)/n$. With $n, L \to \infty$ at fixed $r = L/n$ it is $(e^{2r}-1)(G_2^{(0)})^2$ at criticality (3.56, p. 69): linear in $r$ for small $r$, exponential for large $r$. The count is $\ell-1$, since the first layer is exactly Gaussian. F7's “collapse onto one curve” holds only in that double limit, and the curve is $e^{2r}-1$ up to a constant, not a line. The book's object is the connected four-point correlator of preactivations; the word kurtosis is not used in chapter 3. T6's "irrelevant in width and relevant in depth" is the outline's gloss: the book uses “relevant” only for growth along depth.

5. **§7 bullet 3: Hanin and Nica's theorem is narrower than "the kernel at initialization fluctuates".** The quoted words are the abstract's. Theorem 1 (p. 4) is for a fully connected ReLU network with one output, biases initialized to zero, and the diagonal entry $K_N(x,x)$ at a single input: $E[K_N(x,x)^2]/E[K_N(x,x)]^2 \simeq \exp(5\beta)(1+O(\beta/n))$, $\beta = d/n$, where $\simeq$ means bounded above and below by universal constants that are not given. Off-diagonal entries, other activations and other architectures are stated as open (p. 3, p. 5). The essay should say that the result is for the diagonal of the tangent kernel of a ReLU network.

6. **§8 bullet on Yang and Hu: the dichotomy has conditions the outline drops.** The quoted words are the abstract's. The theorem (Corollary 3.9, p. 10) is for nontrivial stable abc-parametrizations of an MLP, with tanh or a smoothed ReLU (“σ-gelu”) as activation, as $n \to \infty$ at fixed training time. The authors show it fails for a linear activation (p. 10). “Feature learning” is a formal property, that the last-layer embedding changes by order one in some training scenario, which they call weak (Remark H.10, p. 45). The feature-learning limits actually computed for Word2Vec and Omniglot are of 1-hidden-layer linear networks (p. 28, p. 29).

7. **§7 bullet 3: "At infinite width 'there is no representation learning' (PDLT §6.3)" needs its scope.** The phrase is at §6.3.3, p. 178, for exact Bayesian inference; the gradient-descent version is §10.1.2, p. 252. Both are in the book's own scaling. Yang and Hu's maximal-update scaling is an infinite-width limit that does learn features, so the unqualified sentence contradicts §8's own bullet. In the book, representation learning first appears at order $1/n$, with size proportional to $L/n$ (pp. 292, 312).

8. **§7 bullet 2: quotation case.** The source has "finite-width corrections are relevant under representation group flow" in mid-sentence, lower-case (p. 137). The outline capitalizes the first word.

9. **§7 bullet 1: attribution to Poole et al.** Poole et al. introduce the two recursions, the fixed points and the order-to-chaos transition. They make no claim about trainability and define no depth scale. Their claim is about expressivity in the chaotic phase. The citation "(Schoenholz et al.; Poole et al.)" should attach Poole et al. to the recursion and the transition only.

10. **§7 bullet 4: what is universal.** Exponents are shared within a class; the coefficient of $\ell/n$ is not shared across classes and, within the scale-invariant class, not across members: 2 for linear, 5 for ReLU, 2/3 for the $K^\star = 0$ class (5.120, 5.130, 5.131, pp. 140–142).

11. **“Before drafting” item 5: the optimal aspect ratio is not one number.** What is maximized is the mutual information between two halves of the last layer's neurons, at initialization, to next-to-leading order in $r$. The result is $r^\star = \frac{4}{20+3n_L}\cdot\frac{1}{\nu}$ (A.73, p. 423), which depends on the width $n_L$ of that layer and on the activation through $\nu$.

---

#### Schoenholz, Gilmer, Ganguli and Sohl-Dickstein, 2017, 1611.01232

Read: the whole paper in S/txt2/1611.01232.txt (pp. 1–18: abstract, §§1–6, Appendix 7.1–7.10). PDF pp. 2–4 and 8–9 for the formulas and Fig. 5.

What it establishes:
- Setting (§2, p. 2): fully connected, untrained network of depth $L$, widths $N_l$, weights $W^l_{ij} \sim N(0, \sigma_w^2/N_l)$, biases $b^l_i \sim N(0, \sigma_b^2)$, $z^l_i = \sum_j W^l_{ij} y^l_j + b^l_i$, $y^{l+1}_i = \phi(z^l_i)$.
- The mean-field approximation is an assumption, not a result: replace $z^l_i$ by a Gaussian with the same first two moments (p. 2). All that follows is conditional on it.
- Variance recursion (eq. 3, p. 2): $q^l_{aa} = \sigma_w^2 \int \mathcal{D}z\, \phi^2\!\big(\sqrt{q^{l-1}_{aa}}\,z\big) + \sigma_b^2$, with $\mathcal{D}z$ the standard Gaussian measure. For bounded $\phi$ it has a fixed point $q^*$ for any $\sigma_w^2, \sigma_b^2$ (stated, p. 2).
- Covariance recursion (eq. 4, p. 3): $q^l_{ab} = \sigma_w^2 \int \mathcal{D}z_1 \mathcal{D}z_2\, \phi(u_1)\phi(u_2) + \sigma_b^2$, with $u_1 = \sqrt{q^{l-1}_{aa}}\,z_1$, $u_2 = \sqrt{q^{l-1}_{bb}}\,\big(c^{l-1}_{ab} z_1 + \sqrt{1-(c^{l-1}_{ab})^2}\,z_2\big)$, and correlation $c^l_{ab} = q^l_{ab}/\sqrt{q^l_{aa} q^l_{bb}}$.
- $c^* = 1$ is always a fixed point of the correlation recursion. Its stability is decided by $\chi_1 = \partial c^l_{ab}/\partial c^{l-1}_{ab} = \sigma_w^2 \int \mathcal{D}z\, [\phi'(\sqrt{q^*}z)]^2$ (eq. 5, p. 3), attributed to Poole et al. $\chi_1 = 1$ is the critical line: ordered phase $\chi_1 < 1$ ($c^* = 1$), chaotic phase $\chi_1 > 1$ ($c^* < 1$). The phase diagram shown (Fig. 1(a)) is for tanh.
- Two depth scales, from expanding each recursion to first order about its fixed point (§3, pp. 3–4; derivations in Appendix 7.1, 7.2). Single input: $\epsilon^{l+1} = \epsilon^l[\chi_1 + \sigma_w^2\int \mathcal{D}z\,\phi''(\sqrt{q^*}z)\phi(\sqrt{q^*}z)] + O((\epsilon^l)^2)$ (eq. 6), so $\xi_q^{-1} = -\log[\chi_1 + \sigma_w^2\int \mathcal{D}z\,\phi''(\sqrt{q^*}z)\phi(\sqrt{q^*}z)]$ (eq. 7, p. 4). Two inputs: $\xi_c^{-1} = -\log[\sigma_w^2\int \mathcal{D}z_1\mathcal{D}z_2\,\phi'(u_1^*)\phi'(u_2^*)]$ (eq. 9, p. 4), with $u_1^* = \sqrt{q^*}z_1$, $u_2^* = \sqrt{q^*}(c^*z_1 + \sqrt{1-(c^*)^2}z_2)$. In the ordered phase $\xi_c^{-1} = -\log\chi_1$, so $\xi_c$ diverges where $\chi_1 = 1$. The authors call this a proof; it is a first-order expansion of the mean-field recursion, using $q^l_{aa} \approx q^*$ for the two-input case (Appendix 7.2, p. 12).
- $\xi_q$ does not diverge: for tanh the second term in eq. 6 is negative, so $\xi_q$ stays finite and short as $\chi_1 \to 1$ (p. 5).
- Numerical check of the two scales: iterate eqs. 3 and 4 with $\sigma_w^2$ from 0.1 to 3.0, $\sigma_b^2$ from 0.01 to 0.3, starting at $q = 0.8$, $c = 0.6$; fitted and predicted scales agree (Fig. 2(b),(c), pp. 4–5).
- Gradients (§4, pp. 6–7): with the extra approximation that forward and backward weights are independent, $\tilde q^l_{aa} = \tilde q^{l+1}_{aa}\,\frac{N_{l+1}}{N_l}\,\chi_1$ (eq. 15, p. 6; Appendix eq. 65 prints the ratio as $N_{l+1}/N_{l+2}$), so $\xi_\nabla^{-1} = -\log\chi_1$ (eq. 16): vanishing gradients in the ordered phase, exploding in the chaotic. Checked on random networks of depth 240, width 300, cross-entropy loss on MNIST, $\sigma_w^2$ from 1.0 to 4.0 (Fig. 4, p. 7).
- Dropout with rate $\rho < 1$ removes the $c^* = 1$ fixed point, so no depth scale diverges (§3.1, eq. 13, p. 5).
- The trainability claim (§5, pp. 8–9). Stated as a hypothesis: a necessary condition for training is that information about inputs propagates forward and information about gradients backward. Test: networks with $10 \le L \le 300$, $1 \le \sigma_w^2 \le 4$, $\sigma_b^2 = 0.05$, trained with SGD and RMSProp on MNIST and CIFAR10; learning rate $10^{-3}$ for SGD when $L \lesssim 200$, $10^{-4}$ for larger $L$, $10^{-5}$ for RMSProp. Fig. 5: training accuracy after 200 steps (MNIST, SGD), 2000 steps (CIFAR10, SGD), 14000 steps (MNIST, SGD), 300 steps (MNIST, RMSProp). Result: trainable region is about $L \lesssim 6\xi_c$. Final accuracies: training 100%, test 98% on MNIST and 55% on CIFAR10 (p. 9). With dropout rates 0.99, 0.98, 0.94 the trainable depth is limited to about $L = 100$ (Fig. 6, p. 9).
- Limits stated by the authors (p. 10): not applicable to unbounded activations such as ReLU; fully connected networks only.
- [mine] Comparing formulas, $\chi_1$ is the book's perpendicular susceptibility $\chi_\perp$ (5.51), and the bracket in eq. 7 is the book's parallel susceptibility $\chi_\parallel$ (5.50) after the Gaussian integration by parts the paper uses in Appendix 7.1. So $\xi_q^{-1} = -\log\chi_\parallel$ and, in the ordered phase, $\xi_c^{-1} = -\log\chi_\perp$. Neither source states this identity; the book says only that its analysis is equivalent to these papers at infinite width (footnote 3, p. 110).

Quotations:
- "Our main practical result is to show that random networks may be trained precisely when information can travel through them." (abstract, p. 1)
- "we argue that in networks at the edge of chaos, one of these depth scales diverges. Thus arbitrarily deep networks may be trained only sufficiently close to criticality." (abstract, p. 1)
- "For the remainder of the paper we will take the mean field approximation as given." (§2, p. 2)
- "we hypothesize that a necessary condition for a random neural network to be trainable is that information should be able to pass through it." (§1, p. 2)
- "make an additional approximation that the weights used during forward propagation are drawn independently from the weights used in backpropagation." (§4, p. 6)
- "single input, ξq , is consistently finite and significantly shorter than ξc ." (§3, p. 5)
- "find that networks appear to be trainable when L . 6ξc . It would be interesting to understand why this is the case." (§5, p. 9; the lone period after L is the extraction of the sign for “less than or about”)
- "Moreover, this relationship has no obvious dependence on dataset, duration of training, or minimizer. We therefore conclude that these bounds on trainable hyperparameters are universal." (§5, p. 9)
- "Deviations near the critical point are primarily due to finite size effects." (Fig. 4 caption, p. 7)
- "the framework developed here does not apply to unbounded activations, such as rectified linear units, where it can be shown that there are phases in which eq. 3 does not have a fixed point." (§6, p. 10)
- "We therefore make the somewhat bold hypothesis that a broad class of neural network topologies will be controlled by the fully-connected mean field critical point." (§6, p. 10)

Bears on the outline:
- Supports §7 bullet 1 in outline: a recursion in depth with a fixed point, a linearization, a depth scale, divergence at criticality. Supports T5 and M5 for tanh.
- Weakens §7 bullet 1 as worded. "Networks may be trained precisely when" is a hypothesis plus experiments on two image sets with fully connected networks; the measured boundary is about six depth scales, not one, and the authors do not explain the six. The word “precisely” is theirs.
- Weakens §7 bullet 1, "Linearizing gives a depth scale": there are two, and only the correlation scale diverges.
- Contradicts the T5 note's plan to work the ReLU closed forms from this paper (correction 1).
- Bears on F1: the paper's Fig. 2(a) is the cobweb picture the outline wants, at $\sigma_w^2 = 0.5, 1.8, 3.5$ (activation not named in the caption; presumably tanh). The paper does not say how the correlation approaches 1 exactly at criticality; F1's caption "At criticality the staircase never arrives" is not a statement of this paper. The book gives a power-law approach at its own critical point (see below).

Not found or open:
- The activation and the width used in the training experiments of §5 are not stated in §5. tanh is named for Fig. 1(a) and in the discussion of $\xi_q$; width 300 is given only for the gradient experiment.
- $\sigma_b^2$ for Fig. 2(a): not found.
- No closed form for the critical line; it is shown only as a curve (Fig. 1(a)).
- p. 9 says "twice the predicted depth scale" and then writes $6\xi_c$: an inconsistency in the source.

#### Poole, Lahiri, Raghu, Sohl-Dickstein and Ganguli, 2016, 1606.05340

Read: the whole paper in S/txt2/1606.05340.txt (main text pp. 1–9, Supplementary Material A–F, pp. 11–16). PDF pp. 2–4 and 7–8 for the formulas and Theorem 1.

What it establishes:
- Setting (§2, p. 2): $x^l = \phi(h^l)$, $h^l = W^l x^{l-1} + b^l$, weights i.i.d. Gaussian with variance $\sigma_w^2/N_{l-1}$, biases with variance $\sigma_b^2$. Width is taken large.
- Length map (eq. 3, p. 2): $q^l = \mathcal{V}(q^{l-1}\mid\sigma_w,\sigma_b) \equiv \sigma_w^2\int\mathcal{D}z\,\phi\big(\sqrt{q^{l-1}}z\big)^2 + \sigma_b^2$ for $l = 2,\dots,D$, with $q^1 = \sigma_w^2 q^0 + \sigma_b^2$, $q^0 = x^0\cdot x^0/N_0$. Here $q^l$ is the empirical second moment across the neurons of one network (eq. 2); the derivation rests on a self-averaging assumption (SM A.1, p. 11). For monotonic $\phi$ the map is increasing and concave. For tanh with $\sigma_b = 0$: only fixed point $q^* = 0$ when $\sigma_w < 1$; a second, stable, nonzero fixed point when $\sigma_w > 1$ (p. 3).
- Correlation map (eq. 5, p. 3): $q^l_{12} = \sigma_w^2\int\mathcal{D}z_1\mathcal{D}z_2\,\phi(u_1)\phi(u_2) + \sigma_b^2$, $u_1 = \sqrt{q^{l-1}_{11}}z_1$, $u_2 = \sqrt{q^{l-1}_{22}}\,[c^{l-1}_{12}z_1 + \sqrt{1-(c^{l-1}_{12})^2}z_2]$. Setting both lengths to $q^*$ gives the one-dimensional C-map $c^l_{12} = \frac{1}{q^*}\mathcal{C}(c^{l-1}_{12}, q^*, q^*\mid\sigma_w,\sigma_b)$ (eq. 6, p. 4).
- $c^* = 1$ is always a fixed point; its slope is $\chi_1 = \sigma_w^2\int\mathcal{D}z\,[\phi'(\sqrt{q^*}z)]^2$ (eq. 7, p. 4). $\chi_1 < 1$: ordered, nearby inputs converge. $\chi_1 > 1$: chaotic, nearby inputs separate. $\chi_1$ is also the mean squared growth of a small perturbation across one layer.
- Simulations: tanh, width 1000, $\sigma_b = 0.3$, $\sigma_w = 1.3, 2.5, 4.0$ (Figs. 1, 2). Lengths converge in about 4 layers, correlations in about 20 (p. 4).
- Expressivity (§4, p. 7): for a circle propagated through the network at the fixed-point radius, $\bar g^{E,l} = \chi_1\,\bar g^{E,l-1}$ and $(\bar\kappa^l)^2 = 3\chi_2/\chi_1^2 + (\bar\kappa^{l-1})^2/\chi_1$ (eq. 8), with $\chi_2 = \sigma_w^2\int\mathcal{D}z\,[\phi''(\sqrt{q^*}z)]^2$ (eq. 9). In the chaotic phase the length grows exponentially with depth while the curvature tends to a fixed value. These are mean-field predictions checked by simulation (Fig. 4).
- Theorem 1 (p. 8), the only theorem. Assumptions: one hidden layer; $\phi$ monotonically non-decreasing with bounded range $R$; an input curve such that no one-dimensional projection of its derivative changes sign more than $s$ times. Conclusion: for any weights and biases, the Euclidean length of the hidden-layer curve satisfies $L^E \le N_1(1+s)R$. The paper then states for the circle and tanh ($s = 1$, $R = 2$) the normalized bound $\bar L^E \le 2\sqrt{N_1}$.
- So the claim that deep random functions cannot be computed efficiently by shallow networks joins a theorem about one-hidden-layer networks (an upper bound on curve length) with a mean-field prediction for deep ones. The measure of expressivity is the length and curvature of the image of a curve.

Quotations:
- "Our results reveal an order-to-chaos expressivity phase transition, with networks in the chaotic phase computing nonlinear functions whose global curvature grows exponentially with depth but not width." (abstract, p. 1)
- "generic class of deep random functions cannot be efficiently computed by any shallow network, going beyond prior work restricted to the analysis of single functions." (abstract, p. 1)
- "Thus correlations typically take about 20 layers to approach the fixed point, while lengths need only 4." (§3, p. 4)
- "truncated at a finite depth D, and hence the dynamics are a form of transient chaos." (§3, p. 4)
- "Its derivation relies on the well-known self-averaging assumption in the statistical physics of disordered systems" (SM A.1, p. 11)
- "expand exponentially in depth even for random deep networks, but can only expand as the square root of width no matter what shallow network is chosen." (§5, p. 8)
- "important null model of deep signal propagation that can be used to assess and understand different behavior in trained networks." (§7, p. 9)
- "that our results were mostly insensitive to width, but using larger widths decreased the fluctuations in the averaged quantities." (SM D, p. 14)

Bears on the outline:
- Supports §7 bullet 1 and M5 for the recursion, its fixed points and the transition, as first introduced.
- Weakens the joint citation in §7 bullet 1 (correction 9): nothing here is about training, and no depth scale is defined. The paper's emphasis is the opposite of the trainability reading: the chaotic phase is where it finds expressivity.
- Bears on F1: Fig. 2(A) is the C-map for three weight scales, for tanh at $\sigma_b = 0.3$. Note the axes here are standard deviations $\sigma_w, \sigma_b$; Schoenholz et al. plot variances.

Not found or open:
- With $s = 1$ and $R = 2$, Theorem 1 gives $(1+s)R = 4$, yet the text prints $2\sqrt{N_1}$ for the normalized length. I did not resolve the factor.
- The SM derivation of eq. 8 (B.1–B.3) was read but not checked.

#### Roberts, Yaida and Hanin, 2021, 2106.10165 (The Principles of Deep Learning Theory)

Read: contents; §0 pp. 8–10 (the role of $L/n$); §2.3 p. 48 (initialization); chapter 3 whole (pp. 53–70); §4.6 (pp. 103–108); chapter 5 introduction (pp. 109–110), §5.1 in part (pp. 110–113, 121–123), §5.2 (pp. 123–124), §5.3 opening (p. 125), §5.3.3 (pp. 129–134), §5.4 through 5.4.2's four-point vertex (pp. 136–142), §5.5 opening and its criticality analysis (pp. 145–146, 149–152); §6.3.3 (pp. 177–178), opening of §6.4.3 (p. 185); end of §10.1.2 (pp. 251–252); chapter 11 introduction (pp. 291–293) and the scaling statement of §11.3 (p. 312); a passage of §∞.2.3 (p. 382); Appendix A.3 from (A.54) to its end (pp. 418–424). Formulas checked on PDF pp. 69–71, 76–77, 131–132, 138–139, 148–150, 158–159, 430–432. Not read: chapters 4 (except 4.6), 7–9, most of 10–11, §∞, Appendix B, §5.3.1, §5.3.2, §5.3.4.

What it establishes:

(a) Chapter 3, deep linear networks.
- Setting: $z^{(\ell+1)}_i = \sum_j W^{(\ell+1)}_{ij} z^{(\ell)}_j$, biases off, $E[W^{(\ell)}_{i_1j_1}W^{(\ell)}_{i_2j_2}] = \delta_{i_1i_2}\delta_{j_1j_2}\,C_W/n_{\ell-1}$ (3.4, p. 55). Exact results by Wick contraction; no approximation.
- Two-point: $G^{(\ell+1)}_{\alpha_1\alpha_2} = C_W\,G^{(\ell)}_{\alpha_1\alpha_2}$ (3.14, p. 57), so $G^{(\ell)} = C_W^\ell G^{(0)}$ (3.15). Criticality is $C_W = 1$ (p. 58).
- Four-point, single input. $E[z_{i_1}z_{i_2}z_{i_3}z_{i_4}] \equiv (\delta_{i_1i_2}\delta_{i_3i_4} + \delta_{i_1i_3}\delta_{i_2i_4} + \delta_{i_1i_4}\delta_{i_2i_3})\,G_4^{(\ell)}$ (3.21, p. 61). Recursion $G_4^{(\ell+1)} = C_W^2\,(1 + 2/n_\ell)\,G_4^{(\ell)}$ (3.24), first layer $G_4^{(1)} = C_W^2 (G_2^{(0)})^2$ (3.22). Solution $G_4^{(\ell)} = \big[\prod_{\ell'=1}^{\ell-1}(1 + 2/n_{\ell'})\big]\,(G_2^{(\ell)})^2$ (3.25, p. 61). Exact, any widths, any $C_W$.
- Equal hidden widths: $G_4^{(\ell)} - (G_2^{(\ell)})^2 = \big[(1+2/n)^{\ell-1} - 1\big](G_2^{(\ell)})^2 = \frac{2(\ell-1)}{n}(G_2^{(\ell)})^2 + O(1/n^2)$ (3.28, p. 62). The connected four-point correlator is this difference times the same tensor of Kronecker deltas (3.29).
- The same quantity is the covariance, across neurons $j \ne k$ of a layer, of $z_jz_j$ and $z_kz_k$ (3.30), and it sets the variance over initializations of the layer's mean squared preactivation: $\frac{2\ell}{n}(G_2^{(\ell)})^2 + O(1/n^2)$ (3.33, p. 63).
- Beyond leading order (§3.4): $G_{2m}^{(\ell)} = \big[\prod_{\ell'=1}^{\ell-1}c_{2m}(n_{\ell'})\big](G_2^{(\ell)})^m$ with $c_{2m}(n) = (1+\frac{2}{n})(1+\frac{4}{n})\cdots(1+\frac{2m-2}{n})$ (3.46–3.47, p. 67). The limits $n\to\infty$ and $L\to\infty$ do not commute (3.51). With both to infinity at fixed $r \equiv L/n$ (3.52): $G_{2m}^{(L)} \to e^{m(m-1)r}(G_2^{(L)})^m$ (3.55, p. 69); at criticality $G_4^{(L)} - (G_2^{(L)})^2 = (e^{2r}-1)(G_2^{(0)})^2 = 2r(G_2^{(0)})^2 + O(r^2)$ (3.56), and the connected six-point quantity is $(e^{6r} - 3e^{2r} + 2)(G_2^{(0)})^3 = 12r^2(G_2^{(0)})^3 + O(r^3)$ (3.57).
- [mine] From (3.21) with all four indices equal, $E[z^4] = 3G_4$ and $E[z^2] = G_2$, so the excess kurtosis of one output component is $3\,[(1+2/n)^{L-1} - 1]$, about $6(L-1)/n$ for small $L/n$, and $3(e^{2r}-1)$ in the double limit. The book does not state this.

(b) Chapter 5, criticality.
- Kernel recursion at infinite width (5.1, p. 110): $K^{(\ell+1)}_{\alpha\beta} = C_b + C_W\langle\sigma_\alpha\sigma_\beta\rangle_{K^{(\ell)}}$. Single input (5.4): $K^{(\ell+1)}_{00} = C_b + C_W\,g(K^{(\ell)}_{00})$, $g(K) = \langle\sigma(z)\sigma(z)\rangle_K$ (5.5). Fixed point $K^\star_{00} = C_b + C_W g(K^\star_{00})$ (5.7). Linearized: $\Delta K^{(\ell+1)}_{00} = \chi_\parallel(K^\star_{00})\,\Delta K^{(\ell)}_{00} + O(\Delta^2)$ (5.9), with $\chi_\parallel(K) = C_W g'(K)$ (5.10).
- Two nearby inputs (5.46–5.48, p. 121): the norm difference obeys $\delta K^{(\ell+1)}_{[1]} = \chi_\parallel\,\delta K^{(\ell)}_{[1]}$, the squared distance $\delta\delta K^{(\ell+1)}_{[2]} = \chi_\perp\,\delta\delta K^{(\ell)}_{[2]} + h\,(\delta K^{(\ell)}_{[1]})^2$, with $\chi_\perp(K) = C_W\langle\sigma'(z)\sigma'(z)\rangle_K$ (5.51). Criticality is two conditions, $\chi_\parallel(K^\star_{00}) = 1$ and $\chi_\perp(K^\star_{00}) = 1$ (5.55, p. 122).
- Scale-invariant class, $\sigma(z) = a_+z$ for $z \ge 0$, $a_-z$ for $z<0$ (5.59); ReLU is $a_+ = 1, a_- = 0$. Then $g(K) = A_2K$, $A_2 \equiv (a_+^2 + a_-^2)/2$ (5.60–5.61), $\chi_\parallel = \chi_\perp = A_2C_W \equiv \chi$, independent of $K$ (5.62), and the recursions are exactly linear: $K^{(\ell+1)}_{00} = C_b + \chi K^{(\ell)}_{00}$, $\delta K^{(\ell+1)}_{[1]} = \chi\,\delta K^{(\ell)}_{[1]}$, $\delta\delta K^{(\ell+1)}_{[2]} = \chi\,\delta\delta K^{(\ell)}_{[2]}$ (5.63–5.65, p. 123). $\chi > 1$: exponential explosion. $\chi < 1$: fixed point $C_b/(1-\chi)$, perturbations vanish exponentially. $C_W = 1/A_2$, $C_b = 0$: critical, with a line of fixed points $K^\star_{00} = \frac{1}{A_2}\big(\frac{1}{n_0}\sum_i x_{i;0}^2\big)$ (5.66). $C_W = 1/A_2$, $C_b > 0$: the kernel grows linearly (“semi-criticality”). Critical initialization: $(C_b, C_W)^{\rm critical} = (0, 1/A_2)$ (5.67, p. 124); for ReLU $(0, 2)$, named as the Kaiming initialization.
- Exponents for the scale-invariant class at criticality: single-input kernel constant, $p_0 = 0$ (p. 140). The constancy of $\delta\delta K_{[2]}$ in (5.65) is an artifact for a kinked activation (footnote 11, p. 124; §5.5). The exact angle recursion at criticality for two inputs of equal norm is $\cos\psi^{(\ell+1)} = \cos\psi^{(\ell)} + \rho\,[\sin\psi^{(\ell)} - \psi^{(\ell)}\cos\psi^{(\ell)}]$ (5.162, p. 150), $\rho \equiv \frac{1}{\pi}\frac{(a_+-a_-)^2}{a_+^2+a_-^2}$ (5.163), which is $1/\pi$ for ReLU and 0 for linear. Near the fixed point $\psi^\star = 0$: $\psi^{(\ell+1)} = \psi^{(\ell)} - \frac{\rho}{3}(\psi^{(\ell)})^2 + O(\psi^3)$ (5.164), so $\psi^{(\ell)} = \frac{3}{\rho}\frac{1}{\ell} + O(\log\ell/\ell^2)$ (5.166), exponent $p_\psi = 1$; hence $K^{(\ell)}_{[2]} = K^\star_d\,\frac{9}{4\rho^2}\frac{1}{\ell^2} + \dots$ (5.168, p. 151), true exponent $p_\perp = 2$. For linear networks the angle is preserved exactly.
- $K^\star = 0$ class (smooth $\sigma$ with $\sigma(0) = 0$, $\sigma'(0) \ne 0$; tanh, sin). With Taylor coefficients $\sigma(z) = \sum_p \sigma_p z^p/p!$ (5.80): $(C_b, C_W)^{\rm critical} = (0, 1/\sigma_1^2)$ (5.90, p. 130), fixed point $K^\star_{00} = 0$. Expansions $\chi_\parallel(K) = C_W\sigma_1^2[1 + 2a_1K + 3a_2K^2 + O(K^3)]$, $\chi_\perp(K) = C_W\sigma_1^2[1 + b_1K + O(K^2)]$ (5.84–5.85), with $a_1 = \frac{\sigma_3}{\sigma_1} + \frac34(\frac{\sigma_2}{\sigma_1})^2$, $b_1 = \frac{\sigma_3}{\sigma_1} + (\frac{\sigma_2}{\sigma_1})^2$ (5.86, 5.88); for tanh $a_1 = -2$, $a_2 = 17/3$, $b_1 = -2$ (p. 130). At criticality $\Delta K^{(\ell+1)}_{00} = \Delta K^{(\ell)}_{00} + a_1(\Delta K^{(\ell)}_{00})^2 + \dots$ (5.91), solution $\Delta K^{(\ell)}_{00} = \frac{1}{(-a_1)}\frac{1}{\ell} + \dots$ (5.92, p. 131): exponent $p_0 = 1$. Parallel perturbations fall as $1/\ell^2$, $p_\parallel = 2$ (5.97, p. 133). Perpendicular perturbations fall as $\ell^{-b_1/a_1}$ (5.99); for odd activations such as tanh $p_\perp = 1$ (p. 134).
- The book's critical point for tanh is a point in the $(C_b, C_W)$ plane with zero bias variance. Schoenholz et al.'s criticality is the single condition $\chi_1 = 1$, a line in the $(\sigma_w^2, \sigma_b^2)$ plane (their Fig. 1(a)). The two sources do not mean the same thing by “critical” for tanh.

(c) The leading finite-width correction and $L/n$.
- Definition (4.117, p. 104): the connected four-point correlator of layer $\ell$ equals $\frac{1}{n_{\ell-1}}$ times the four-point vertex $V^{(\ell)}$ with the delta tensor.
- Single-input recursions, equal widths (5.108–5.110, p. 138): $K^{(\ell+1)} = C_b + C_W g(K^{(\ell)})$; $V^{(\ell+1)} = \chi_\parallel^2(K^{(\ell)})\,V^{(\ell)} + C_W^2[\langle\sigma^4\rangle_{K^{(\ell)}} - \langle\sigma^2\rangle^2_{K^{(\ell)}}]$; and a recursion for the $O(1/n)$ correction to the two-point correlator.
- Scale-invariant class at criticality: $V^{(\ell)} = (\ell-1)\big(\frac{3A_4}{A_2^2} - 1\big)(K^\star)^2$, $A_4 \equiv (a_+^4+a_-^4)/2$ (5.120, p. 140); the bracket is 2 for linear and 5 for ReLU. The $O(1/n)$ correction to the single-input two-point correlator vanishes for this class (p. 140).
- $K^\star = 0$ class at criticality: $V^{(\ell)} = \frac{2}{3a_1^2}\frac{1}{\ell} + \dots$ (5.127, p. 141).
- The dimensionless ratio (5.128–5.131, p. 142): $\frac{V^{(\ell)}}{n(K^{(\ell)})^2} = \big(\frac{3A_4}{A_2^2} - 1\big)\frac{\ell}{n} + O(\frac1n)$ for the scale-invariant class, and $= \frac{2}{3}\frac{\ell}{n} + O\big(\frac{\log\ell}{n}\big)$ for the $K^\star = 0$ class. Scaling law $p_V - 2p_0 = -1$ in both classes (5.129). This is where $\ell/n$ enters as the expansion parameter for general activations; chapter 3's (3.28) is the linear case, and the two agree (coefficient 2).
- The book's use of “relevant” (§4.6, pp. 107–108): couplings that grow along the flow in depth are relevant, those that shrink irrelevant, those that do neither marginal. The flow is the layer-by-layer marginalization of preactivations (4.127, p. 107), which the book compares to integrating out fine-grained modes in field theory.

(d) Appendix A.3, the optimal aspect ratio.
- Object: the mutual information between two disjoint sets of $m_1$ and $m_2$ neurons of one layer, for a single input, in the distribution at initialization. To next-to-leading order (A.67, p. 422): $I = \frac{m_1m_2}{8}\Big[\frac{V^{(\ell)}}{n_{\ell-1}(G^{(\ell)})^2}\Big]^2 - \frac{m_1m_2(20+3m_1+3m_2)}{48}\Big[\frac{V^{(\ell)}}{n_{\ell-1}(G^{(\ell)})^2}\Big]^3 + O(1/n^4)$.
- With the bracket at the last layer written as $\nu r$, $r \equiv L/n$ (A.68): $\nu = 2/3$ for the $K^\star = 0$ class (A.69), $\nu = 3A_4/A_2^2 - 1$ for the scale-invariant class (A.70), which is 2 for linear and 5 for ReLU (footnote 26). Then $I = \frac{m_1m_2}{8}\nu^2r^2 - \frac{m_1m_2(20+3m_1+3m_2)}{48}\nu^3r^3 + O(r^4)$ (A.71).
- Maximizing over $r$: $r^\star = \frac{4}{20+3m_1+3m_2}\cdot\frac1\nu$ (A.72, p. 423). Taking $m_1 = m_2 = n_L/2$: $r^\star = \frac{4}{20+3n_L}\cdot\frac1\nu$ (A.73), with maximal value $I = \frac16\big(\frac{n_L}{20+3n_L}\big)^2$ (A.74, p. 424).
- Status: a truncated expansion in $r$, justified a posteriori if $\nu r^\star$ is small (footnote 27); computed on the prior, before any learning (footnote 30). The book reads $r^\star$ as the scale separating “effectively-deep” from “overly-deep” networks (p. 424).
- [mine] $r^\star$ depends on $n_L$, the width of the layer whose neurons are partitioned. If $n_L$ is of the order of the hidden width $n$, then $L^\star = r^\star n$ tends to $4/(3\nu)$ as $n$ grows: 2 for tanh, 4/15 for ReLU. The book does not draw this consequence in the pages read, and I did not find where it fixes $n_L$ relative to $n$.

(e) Representation learning.
- Infinite width, Bayesian inference: the posterior over penultimate-layer preactivations equals the prior, $p(z^{(L-1)}_{\mathcal D}\mid y_A) = p(z^{(L-1)}_{\mathcal D})$ (6.71, p. 178).
- Infinite width, one gradient step: the mean and the covariance of the update to penultimate-layer preactivations are suppressed by $1/n$ (10.11–10.13, pp. 251–252).
- Finite width: representation learning is present at order $1/n$. The quantity that drives it under gradient descent, the differential of the tangent kernel, has statistics of order $1/n$ (p. 292), growing as $\ell/n$ in both universality classes (pp. 292, 312).

Quotations:
- "Thus, the deviation from infinite width is proportional to the depth-to-width ratio of the network, our first encounter with this important emergent scale." (§3.3, p. 62)
- "This is perhaps the most important recurring theme of the book: the leading finitewidth contributions at criticality grow linearly with depth, despite being suppressed by the inverse of the layer widths." (§3.3, p. 63)
- "This approximation is valid so long as the depth of the network doesn’t grow too large." (§3.3, footnote 6, p. 62, on the expansion in 3.28)
- "to be simply Gaussian after a single layer, at least at the four-point correlator level of analysis." (§3.3, p. 60)
- "If all the finite-width couplings were irrelevant, then finite-width networks would asymptote to infinite-width architectures under RG flow." (§4.6, p. 108)
- "the flow is technically a semigroup, rather than a group." (§4.6, footnote 21, p. 105)
- "The initial part of this analysis was first carried out in a series of papers, [45–47], using a different set of techniques that are ultimately equivalent to ours in the infinite-width limit." (ch. 5, footnote 3, p. 110; [45] and [47] are Poole et al. and Schoenholz et al.)
- "an emergent scale given by the aspect ratio of the network depth to the network width, L/n (§5.4). This aspect ratio ultimately serves as the cutoff of our effective theory" (ch. 5 introduction, p. 110)
- "activation functions.13 For the ReLU activation function, this reproduces the Kaiming" (§5.2, p. 124; “13” is a footnote mark; the sentence ends with the values given in (5.67) above)
- "preservation of the whole kernel matrix seen in §3.2 is a special property of the linear activation, and for nonlinear scale-invariant activation functions there is a slow power-law decay of some observables." (§5.2, footnote 11, p. 124)
- "Clearly, all the scale-invariant activation functions form a universality class." (§5.3, p. 125)
- "that finite-width corrections are relevant under representation group flow and that deeper networks deviate more and more from the simple infinite-width limit." (§5.4, p. 137)
- "the strength of such fluctuations is not universal." (§5.4.1, p. 140)
- "and tanh networks of the same depth and width will have a mostly similar sensitivity to such corrections." (§5.4.2, p. 142)
- "penultimate-layer representation; thus, we conclude that there is no representation learning at infinite width." (§6.3.3, p. 178)
- "are equal: mirroring what we found for exact Bayesian inference in §6.3.3, there’s no representation learning for gradient-based learning in the infinite-width limit." (§10.1.2, p. 252)
- "statistics involving the dNTK are O(1/n) and thus only contribute at finite width." (ch. 11 introduction, p. 292)
- "learning – is proportional to our effective theory cutoff, the depth-to-width ratio L/n." (ch. 11 introduction, p. 292)
- "the optimal value of the ratio is likely nonzero but also small." (§∞.2.3, p. 382)
- "large r, the mutual information will reach a local maximum." (A.3, p. 423)
- "from the overly-deep regime where the theory is strongly-coupled and networks are no longer trainable." (A.3, p. 424)
- "remember that our analysis is based entirely on the prior distribution before any learning has taken place." (A.3, footnote 30, p. 424)

Bears on the outline:
- T5 note: confirms "criticality is the familiar initialization with weight variance $2/\text{fan-in}$" and "Its variance recursion is linear" for ReLU, with the addition $C_b = 0$ (correction 1).
- T5 and F1: weakens the plan of teaching "linearizing at a fixed point" on a ReLU network (correction 2). The book's own worked nonlinear case is tanh at $K^\star = 0$, and the ReLU angle map (5.162) at criticality.
- F1's caption, "At criticality the staircase never arrives": in the book, at criticality the approach is a power law in depth, not exponential ($1/\ell$ for the tanh kernel and for the ReLU angle). It does arrive in the limit. The caption should say the approach is no longer exponential.
- T6, M10, F7: supports growth with $L/n$ at leading order and gives the exact formula; weakens “grows as $L/n$” stated without the qualification, and weakens F7's single curve (correction 4). Supports F7's choice of the ratio as the variable only in the double limit; at finite $n$ the exact $(1+2/n)^{L-1}$ depends on $n$ and $L$ separately at relative order $1/n$ [mine].
- §7 bullet 2: supports "Non-Gaussian couplings fall as $1/n$ with width and grow with each layer" and "The parameter that remains is $L/n$" (5.128–5.131). The quotation is in the source in lower case (correction 8).
- §7 bullet 3: supports the quotation "there is no representation learning", located at §6.3.3 rather than “§6.3” generally, and needing its scope (correction 7).
- §7 bullet 4: supports "Activation functions fall into universality classes", with the caveat of correction 10. The book names the scale-invariant class, the $K^\star = 0$ class and “half-stable” classes (SWISH, GELU; §5.3.4, not read), and says sigmoid and softplus admit no criticality (§5.3.2 title; not read).
- “What later essays need”, item (d), "The caution that a coarse-graining without the three ingredients is not a renormalization group, with depth as the example": the book takes the opposite line and presents the flow in depth as a renormalization group flow by marginalization (§4.6), conceding only that it is a semigroup. If the essay uses depth as the cautionary example, it is disagreeing with this source and should say so.
- “Before drafting” item 5: the optimal aspect ratio is now read (correction 11).

Not found or open:
- The numerical value of $C_W^{\rm critical}$ for tanh is not printed in the passages read; the book gives $1/\sigma_1^2$.
- No formula for a single neuron's kurtosis in chapter 3; the [mine] figure above is my arithmetic.
- §5.3.1 (the general algorithm) was not read, so I cannot say how the book treats a tanh network with nonzero bias variance, the case Schoenholz et al. study.
- Whether the book compares its results with Hanin and Nica's exponent: not looked for.

#### Hanin and Nica, 2019, 1909.05989

Read: abstract, §1 (with 1.1, 1.2), §2 with Theorems 1 and 2, §2.1 (pp. 1–5); the passage of §4 that derives the equal-width asymptotics (pp. 8–9); the remark after Lemma 6 (pp. 12–13). PDF pp. 2–5 and 9. Proofs (§3, §§5–7) not read.

What it establishes:
- Setting (§2, p. 4): fully connected ReLU network, input dimension $n_0$, hidden widths $n_1,\dots,n_{d-1}$, output dimension $n_d = 1$, linear output layer, biases initialized to zero but trained. Weights are i.i.d. draws from a measure $\mu$ that is symmetric about 0 with variance 1 and finite fourth moment, rescaled by a factor printed as $(2/n_{i-1})^{-1/2}$ in hidden layers and $(1/n_{i-1})^{-1/2}$ in the last (eq. 3). Depth is $d$; $\beta \equiv \sum_{i=1}^d 1/n_i$, which is $d/n$ for equal widths.
- Object: the on-diagonal tangent kernel $K_N(x,x) = \sum_{\text{weights}}(\partial N/\partial W)^2 + \sum_{\text{biases}}(\partial N/\partial b)^2$ at one input $x$ (eq. 5).
- Theorem 1 (p. 4). Exactly, $E[K_N(x,x)] = d\,\big(\tfrac12 + \tfrac{\|x\|_2^2}{n_0}\big)$. And $E[K_N(x,x)^2]$ is bounded above and below by universal constants times $\exp(5\beta)\Big(\frac{d^2\|x\|_2^4}{n_0^2} + \frac{d\|x\|_2^2}{n_0}\sum_{j=1}^d e^{-5\sum_{i=1}^j 1/n_i} + \sum_{i\le j} e^{-5\sum_{i'=1}^j 1/n_{i'}}\Big)$, times $1 + O(\sum_i 1/n_i^2)$. For equal widths: $\frac{E[K_N(x,x)^2]}{E[K_N(x,x)]^2} \simeq \exp(5\beta)\,(1 + O(\beta/n))$, $\beta = d/n$.
- Theorem 2 (p. 5). For the square loss and one SGD step on a batch of size one containing $x$ itself, $E[\lambda^{-1}\Delta K_N(x,x)]$ is bounded above and below by universal constants times an explicit sum times $\exp(5\beta)$. For equal widths: $\frac{E[\Delta K_N(x,x)]}{E[K_N(x,x)]} \simeq \frac{d\beta}{n_0}\exp(5\beta)\,(1+O(d/n^2))$, that is, a prefactor $d^2/(n\,n_0)$. At fixed $d$ with $n\to\infty$ the prefactor scales as $1/n$. If $d^2/(n n_0) \to 0$ the mean update vanishes. So the first-update statement is not a function of $d/n$ alone; the input dimension enters.
- The constant 5 in the exponent is exact; the constants hidden in $\simeq$ are not given.
- Consequence drawn by the authors: when $n, d \to \infty$ with $d/n$ bounded away from 0, the kernel does not converge to a constant in probability (p. 4).
- Status of the feature-learning reading: a suggestion and a conjecture, not a result (abstract; §1.2, p. 3).
- [mine] Because the hidden constants are unspecified, the two-sided bound says nothing about the variance when $d/n$ is small (a ratio of second moment to squared mean is at least 1 in any case). The theorem bites when $d/n$ is of order one or larger.

Quotations:
- "The standard deviation is exponential in the ratio of network depth to width. Thus, even in the limit of infinite overparameterization, the NTK is not deterministic if depth and width simultaneously tend to infinity." (abstract, p. 1)
- "during training by showing that the mean of its first SGD update is also exponential in the ratio of network depth to width." (abstract, p. 1)
- "Our results suggest that, unlike relatively shallow and wide networks, deep and wide ReLU networks are capable of learning data-dependent features even in the so-called lazy training regime." (abstract, p. 1)
- "In both statements above, ≃ means is bounded above and below by universal constants." (§1, p. 3)
- "deviation of KN (x, x) is at least as large as its mean, showing that its distribution at initialization is not close to a delta function." (§1, p. 2)
- "Thus, we conjecture that there may exist a “weak feature learning” NTK regime in which network depth and width are both large" (§1.2, p. 3)
- "fully connected ReLU nets, gradient-based training is not numerically stable unless d/n is relatively small (but not necessarily zero)." (§1.2, p. 3)
- "Finally, it is an interesting question to what extent our results hold for non-linearities other than ReLU and for network architectures other than fully connected (e.g. convolutional and residual)." (§1.2, p. 3)
- "It is unclear whether this will be true also for larger batches and when the arguments of KN are not equal." (§2, p. 5)

Bears on the outline:
- Supports §7 bullet 3 in substance: a proved statement that fluctuations of the tangent kernel at initialization are controlled by depth over width, exponentially.
- Weakens its wording (correction 5): diagonal entry, single input, ReLU, fully connected, one output; a two-sided bound on the normalized second moment with unnamed constants. "The kernel at initialization fluctuates" reads as a statement about the whole kernel for any network.
- Supports §8's use of depth over width as a measure of distance from the kernel limit (first-update theorem), with the caveat that the prefactor involves $n_0$ and the setting is one step on one example.
- Consistent with the book: both make $d/n$ (the book's $L/n$) the controlling ratio. This paper's exponential in $d/n$ is the counterpart of the book's $e^{2r}$ for linear networks [mine; neither text read makes the comparison].

Not found or open:
- Eq. 3 prints the rescaling with exponent $-1/2$, which taken literally multiplies the weights by $\sqrt{n_{i-1}/2}$. This reads as a misprint for a weight variance of $2/n_{i-1}$; I did not find a sentence in the text read that settles it.
- The error term is printed three ways: $O(d/n^2)$ (p. 2), $O(\beta/n)$ (Theorem 1), $O(d^2/n)$ (p. 9).
- Nothing on off-diagonal kernel entries, on the kernel's spectrum, or on more than one training step.

#### Yang and Hu, 2020 (v3 2022), 2011.14522

Read: abstract, §1 (pp. 1–4), §3.2 (pp. 8–11), §4 (pp. 11–12), §5 (pp. 12–15), §8 (pp. 25–26), §9 and §10 (pp. 26–30), Appendix H definitions H.4, H.5, H.9–H.12, Theorem H.13, Corollary H.14, Remarks H.10, H.15, H.16 (pp. 44–47). PDF pp. 9–10, 28, 30. Not read: §2, §3.1, §§6–7, other appendices.

What it establishes:
- The family (§1, p. 2). For an $L$-hidden-layer MLP of width $n$, $h^1 = W^1\xi$, $x^l = \phi(h^l)$, $h^{l+1} = W^{l+1}x^l$, $f(\xi) = W^{L+1}x^L(\xi)$: an abc-parametrization is a set of numbers $\{a_l, b_l\}_l \cup \{c\}$ with (a) $W^l = n^{-a_l}w^l$ for trainable $w^l$; (b) $w^l_{\alpha\beta} \sim N(0, n^{-2b_l})$; (c) SGD learning rate $\eta n^{-c}$. Only the exponents of $n$ are tracked.
- Members (Table 1, p. 9). Standard: $a_l = 0$; $b_1 = 0$, $b_l = 1/2$ for $l \ge 2$; stable only with $c = 1$. NTK: $a_1 = 0$, $a_l = 1/2$ for $l\ge2$; $b_l = 0$; $c = 0$. Mean field ($L = 1$): $a_1 = 0$, $a_2 = 1$; $b_l = 0$; $c = -1$. Maximal update (Definition 5.1, p. 14): $a_1 = -1/2$, $a_l = 0$ for $2\le l\le L$, $a_{L+1} = 1/2$; $b_l = 1/2$ for all $l$; $c = 0$.
- A symmetry: $a_l \to a_l + \theta$, $b_l \to b_l - \theta$, $c \to c - 2\theta$ leaves the trained function unchanged (eq. 5, p. 8). Under it the maximal-update parametrization with one hidden layer is the mean-field one.
- Stable: preactivations and activations have coordinates of order one at initialization, and they and the output stay bounded during SGD (p. 8; Definition H.4). Trivial: the function does not change during training in the limit.
- The exponent $r$ (Definition 3.2, p. 9): $r \equiv \min(a_{L+1}+b_{L+1},\,2a_{L+1}+c) + c - 1 + \min_{l=1}^{L}[2a_l + \mathbb{I}(l=1)]$. Intuition given: the change of the last-layer features is of order $n^{-r}$. $r = 1/2$ for the standard (with $c=1$) and NTK parametrizations, $r = 0$ for mean field and maximal update (Table 1).
- Theorem 3.3 (p. 9), stability: stable iff $a_1 + b_1 = 0$, $a_l + b_l = 1/2$ for $2\le l\le L$, $a_{L+1}+b_{L+1} \ge 1/2$; $r \ge 0$; $2a_{L+1}+c \ge 1$ and $a_{L+1}+b_{L+1}+r \ge 1$. Theorem 3.4: a stable one is nontrivial iff $a_{L+1}+b_{L+1}+r = 1$ or $2a_{L+1}+c = 1$.
- Definition 3.5 (p. 10), feature learning: the parametrization “admits feature learning” if, as $n\to\infty$, $\Delta x^L_t(\xi)$ has $\Omega(1)$ coordinates for some training routine, some time $t \ge 1$ and some input $\xi$. It "evolves the feature kernel" if $\frac1n\big(x^L_t(\xi)^\top x^L_t(\zeta) - x^L_0(\xi)^\top x^L_0(\zeta)\big) = \Omega(1)$ for some routine, time and inputs. A training routine is a learning rate, a sequence of training pairs and a loss differentiable in the prediction; batch size 1 in the text.
- Definition 3.7 (p. 10), kernel regime: there is a positive semidefinite kernel $K$ such that for every training routine, in the limit, $f_{t+1}(\xi) = f_t(\xi) - \eta K(\xi,\xi_t)\,\mathcal{L}'(f_t(\xi_t), y_t)$ for all $t$ (eq. 9).
- Theorem 3.6: a nontrivial stable abc-parametrization admits feature learning iff it evolves the feature kernel iff $r = 0$. Theorem 3.8: it is in the kernel regime iff $r > 0$. Corollary 3.9 (the “Dynamical Dichotomy”, p. 10): it either admits feature learning or is in the kernel regime, but not both.
- Assumptions of these results: $\phi$ is tanh or a smoothed ReLU (“σ-gelu” with small σ) (Assumption 3.1, p. 8); MLP; the limit $n \to \infty$ at fixed number of steps. The authors say the assumption is needed and give the counterexample of a linear network with only the first layer trained (p. 10). The activation assumption is used to construct a routine that shows feature learning when $r = 0$ (Remark H.15, p. 46).
- Corollary 3.10: any nontrivial stable feature-learning parametrization has $f_0(\xi) \to 0$ as $n\to\infty$. Theorem H.13 adds that the limit function is then deterministic.
- Theorem 4.1 (p. 12): in the standard parametrization the learning rate must be $O(1/n)$ for the output to stay bounded, and then the network is in the kernel regime.
- Maximal update: Theorem 5.6 (p. 15): every weight matrix is “updated maximally” (its update changes the next preactivation by order one) and the last layer is also “initialized maximally”; it is the unique stable abc-parametrization with this property.
- Experiments.
  - Maximum learning rate (figure in §1, p. 3): ReLU MLP with 2 hidden layers, square loss, CIFAR10; the largest stable learning rate scales as 1/width in the standard parametrization and is constant in the maximal-update one.
  - Theory against finite width (Fig. 4, p. 27): maximal-update limits for depth 1, depth 2 and a decoupled depth 2, with linear and quadratic activations, on random $\pm1$ data, widths 1024 and 4096, 100 seeds, a few steps only.
  - Omniglot, 1-shot 5-way, first-order MAML (Table 2, p. 28). Main model: the maximal-update limit of a 1-hidden-layer linear MLP. Meta-test accuracy: limit 66.42 ± .19; finite widths $2^1$ to $2^{13}$ rise from 55.34 ± 1.24 to 66.41 ± .18; linear GP/NTK limit 41.68 ± .09; ReLU GP 47.60 ± .02; ReLU NTK 47.82 ± .04.
  - Word2Vec, CBOW, word analogy accuracy (Table 3, p. 30). Model: 1-hidden-layer network with identity activation. text8: widths $2^6, 2^8, 2^{10}$ give 33.35, 41.58, 42.56; limit 43.31; GP/NTK 0.0. fil9: 44.39, 54.24, 55.69; limit 56.45; GP/NTK 0.0.
  - Computing the limit for nonlinear activations costs exponentially in training time (§8, pp. 25–26), which is why the real-data limits are linear.

Quotations:
- "parametrization in this space either admits feature learning or has an infinite-width training dynamics given by kernel gradient descent, but not both; 2) any such infinite-width limit can be computed using the Tensor Programs technique." (abstract, p. 1)
- "However, we show that the standard and NTK parametrizations of a neural network do not admit infinite-width limits that can learn features" (abstract, p. 1)
- "Our main results in this section (and this section only) will assume φ is either tanh or a smooth version of relu called σ-gelu" (Assumption 3.1, p. 8)
- "A nontrivial stable abc-parametrization either admits feature learning or is in kernel regime, but not both." (Corollary 3.9, p. 10; spans a line break in the .txt)
- "linear, then this dichotomy doesn’t hold, as a 1-hidden-layer linear network where only the first layer is trained would both admit feature learning and is in kernel regime." (§3.2, p. 10)
- "We note that this is a rather weak notion of “feature learning”, as we only require that" (Remark H.10, p. 45)
- "learning limit must be identically 0 at initialization (see Corollary 3.10)." (§1, p. 2)
- "We stress this is in the n → ∞ limit, so does not contradict the feature learning seen in finite-width SP NN." (§1, footnote 6, p. 2)
- "much as possible without blowing up the logits or activations, so we call this the Maximal Update" (§5, p. 12)
- "maximally. µP is the unique stable abc-parametrization with this property." (Theorem 5.6, p. 15)
- "Our main model is the µP limit of a 1-hidden-layer linear MLP." (§9.2, p. 28)
- "both tasks, we find our feature learning infinite-width networks outperform both NTK baselines and finite-width networks, with the latter approaching the infinite-width performance as width increases." (§1, p. 2)
- "nonlinear activation functions and higher depth face computational difficulties exponential with training time. Thus here we only train for a few steps." (Fig. 4 caption, p. 27)
- "For simplicity, we only consider batch size 1; it’s straightforward to generalize to larger batch sizes." (§3.2, footnote 16, p. 10)

Bears on the outline:
- Supports §8's bullet: the quotation is exact and the dichotomy is a theorem.
- Weakens its wording (correction 6): “A parametrization” should be a parametrization in this family (nontrivial, stable), for an MLP with tanh or smoothed ReLU, in the infinite-width limit at fixed training time. The formal “feature learning” is weak by the authors' own account.
- Supports the inference in §8, "the scaling of the network is another" measure of distance from the kernel limit, as an inference: the exponent $r$ is exactly such a measure within the family. The paper itself says nothing about depth over width.
- Bears on §7 bullet 3 (correction 7): an infinite-width limit that learns features exists, so "At infinite width there is no representation learning" holds only for the scalings with $r > 0$, which include the book's.
- Supports §8's "other infinite-width limits (Mei, Montanari and Nguyen; Yang and Hu)": for one hidden layer the maximal-update limit is the mean-field limit up to the symmetry (p. 14).
- If the essay cites the experiments: the limits that beat the kernel baselines on real data are linear one-hidden-layer networks; the nonlinear checks are a few steps on random data.
- For “What later essays need”, interpretability item (a), "the choice between them is a matter of scaling and of depth over width": the scaling half is supported here; the depth-over-width half rests on Hanin and Nica and the book.

Not found or open:
- The proofs (Appendix H.7) and the derivation of the limits (§§6–7) were not read.
- Whether the dichotomy is proved for ReLU itself: the assumption names only tanh and σ-gelu; the authors say they believe it holds for generic nonlinearities (p. 8).
- The comparison with mean-field limits for deeper networks in §2 was not read.


---

## Appendix D. Reader's notes: the step size, implicit bias, Nexus (outline §6)

Outline read: §6 "The step size is a cutoff too", the Nexus bullet and the "two departures are one" bullet of §8, companion rows M12, M13, M14.

Conventions. Quotations are copied from `txt2/<id>.txt`; each sits on a single line of that file unless marked "(two lines)", in which case the two parts are given as separate quotations. Page numbers are PDF pages. Formulas were read from the PDF pages named. "Reader's inference" marks a conclusion of mine that no source states.

### Corrections the outline needs

1. **§6, "Practice sits at the threshold".** Cohen et al. show the edge of stability for full-batch gradient descent (and full-batch momentum). They open with the statement that networks are almost never trained that way, and say that under SGD the sharpness "does not flatline at" any value. They also list a caveat that wide or shallow networks, or easy data, sharpen little, so that stable step sizes can be reasonable. The central-flows paper repeats the restriction: "practical deep learning generally involves minibatch training". Write "full-batch gradient descent sits at the threshold", and give SGD as an open analogue.

2. **§6, "the time-averaged trajectory obeys a flow".** The central flow is derived by "informal mathematical reasoning" and its authors list first among their limitations that "our analysis is currently nonrigorous" and is "ultimately supported by experiments rather than mathematical proof". It is full-batch only, excludes momentum, was tested on small networks, and loses accuracy at large learning rates, with cross-entropy and with ReLU. Both follow-ups keep this status: Berthier calls his derivation "formal rather than rigorous" and says a result of his is not to be "interpreted as a mathematical theorem"; Regis and Chewi "have not formally proven" tracking. The only theorem in the group is Damian, Nichani and Lee's Theorem 1, a local coupling over O(1/ε) steps with one unstable eigenvalue and progressive sharpening assumed. "Obeys" should become "is tracked in experiments by".

3. **§6, "A fast oscillation is eliminated and a first-order law remains", and the Links line "DEMON-M §7 (Tikhonov's theorem) is the method".** Berthier finds three timescales, and Regis and Chewi agree: the central flow averages over two of them (the period-two oscillation and the slower self-stabilization cycle), not one. No source applies Tikhonov's theorem. Cohen, Damian et al. name the method of averaging and slow-fast systems as connections they hope future work explores; Berthier uses the method of multiple scales and says the framework could be improved by "formalizing the derivations through more rigorous techniques". Also on that Links line, "recovered for the time-average": Proposition 1 (p. 18) makes the loss at the time-averaged weights monotone along the central flow. The time-averaged loss is a different quantity, larger by $\frac{1}{\eta}\operatorname{tr}\Sigma(t)$ (eq. 23, p. 16), and no monotonicity is claimed for it.

4. **§6, "Finite steps add a penalty on gradient norms (Smith et al.)".** Three qualifications. (a) Smith et al.'s result is for SGD with random shuffling, for the mean iterate over orderings of fixed batches, to first order, with $m\epsilon$ small; the authors call the last "an extreme approximation". (b) The full-batch penalty $(\epsilon/4)\|\nabla C\|^2$ is Barrett and Dherin's, restated by Smith et al. (c) Cohen, Damian et al. tested this modified flow and report that it "fails in the" edge-of-stability regime, "where most of the discrepancy between gradient descent and gradient flow originates"; Regis and Chewi say the backward-error equations "do not reach the oscillatory regime either". Inside a section whose claim is that training sits at the edge, the gradient-norm penalty must be confined to the stable regime, or the paragraph contradicts the section.

5. **§8, "Progressive sharpening is the top eigenvalue of a moving kernel, and the step size caps it", and §6 bullet 1.** This holds for squared loss, approximately. Cohen et al.'s sentence is in their related-work section, reports Kopitkov and Indelman's observation, and says the Gauss-Newton matrix "approximates the Hessian"; "at a fit" and $\mu_j/n$ are the outline's own. With cross-entropy the two eigenvalues part: the Hessian's top eigenvalue drops late in training while "the maximum NTK eigenvalue still increases". Language models are trained with cross-entropy, so the identification needs the words "for squared loss".

6. **§8, Nexus, "equal training loss can hide different solutions".** What is matched is the pretraining validation loss, to within the authors' own threshold of 0.01, and the match is obtained by choosing the one new hyperparameter as "the largest tested inner learning rate that preserves the baseline’s pretraining loss" (four values tried, on the 3B model). At 3B the matched-loss gap is 0.004 and the out-of-distribution loss gain is 0.012 (Table 2, p. 11): the same order of magnitude. Data and the OOD corpus are in-house. Seeds: three runs at 1B, two at 3B, "with the same data order across runs" (Table 14, p. 45). The authors' own Appendix D.11 shows Nexus also lowers the top Hessian eigenvalue (8.330 to 1.609 at step 50k, 1B model, p. 45) and says the separate contributions of closeness and flatness "remain to be understood". That sits awkwardly beside §6's "Flatness is not a reliable guide". The paper does not cite Smith et al. (2021) or Barrett and Dherin. It does cite a peer-reviewed precedent for the very claim the outline wants illustrated: Liu, Xie, Li and Ma, *Same pre-training loss, better downstream: Implicit bias matters for language models*, ICML 2023 (reference [46]; not among my sources, not read). No venue is printed on the Nexus preprint (v3, 5 Nov 2026).

7. **§6, "Max margin for separable data (Soudry et al.)".** The theorem is for linear predictors without a bias term, a loss with an exponential tail, and a step size below $2\beta^{-1}\sigma_{\max}^{-2}(X)$, that is, a stable step. The authors state that the bias belongs to gradient descent, that an adaptive method such as ADAM "changes this implicit bias", and that in their experiment ADAM does not converge to the max-margin predictor. For networks the available result (Lyu and Li) is weaker: homogeneous networks, and convergence in direction only to a KKT point of the margin problem. Say "for a linear classifier".

8. **§6, Andriushchenko et al., "for transformers".** The quoted sentence is the paper's overall finding, for adaptive (reparametrization-invariant) sharpness measures, on transformers mostly but also ResNets and ConvNets. For ResNets on CIFAR-10 the correlation is strong within subgroups. The same sentence continues that sharpness correlates "rather with some training parameters" such as the learning rate, which supports §6's reading of the step size as what sets sharpness.

9. **Quotations that may fail a machine check.** "hovers just above the value 2/(step size)" spans lines 6–7 of `2103.00065.txt` ("hovers just" / "above the value 2/(step size)"). "no progressive sharpening occurs" spans lines 270–271 in the main text but is whole on line 1505 (Appendix D, p. 24). The other three §6 quotations are each whole on one line (Cohen line 542, Damian line 31, Andriushchenko line 34).

10. **M13 and M14, what to take.** M13: Damian et al.'s simplified system (eq. 3, p. 7) and its ODE with a conserved quantity (eq. 4 and Lemma 3, p. 8); the one-eigenvalue central flow (eqs. 9–15, pp. 10–12) reaches the projected flow in fewer steps and is the better sketch. M14: coefficients are $\epsilon/4$ on $\|\nabla C\|^2$ for full-batch descent and $\epsilon/(4m)$ on $\sum_k\|\nabla\hat C_k\|^2$ for one epoch of shuffled SGD (eqs. 1, 2, 10, 11, 20; pp. 2, 4, 5), with $\epsilon$ the learning rate and $m$ the number of batches per epoch.

---

#### Cohen, Kaur, Li, Kolter, Talwalkar, 2021, 2103.00065

Read: main text in full (pp. 1–12: §1–§7). Appendices A (caveats, p. 17), B (quadratics, pp. 18–19), C (cross-entropy, pp. 20–23), D prose (width, depth, data size, p. 24 and captions), E prose (p. 28), G prose (SGD, p. 31), H (SGD "acclimates", p. 32), K opening (batch norm, p. 59), Q (relation to Jastrzębski et al., p. 84). Not read: appendices F, I, J, L–P beyond what the main text says of them. PDF pages opened: 3, 20.

What it establishes:
- Definitions (§1, p. 1; §3.1, p. 3; §3.2, p. 5). Sharpness is the maximum eigenvalue of the training-loss Hessian. Progressive sharpening: while the sharpness is below $2/\eta$ it tends to rise. Edge of stability: after crossing, (1) the sharpness hovers at or just above $2/\eta$, (2) the training loss is non-monotone over short times and decreases over long times.
- The threshold comes from quadratics: gradient descent with step $\eta$ diverges along any eigenvector whose eigenvalue exceeds $2/\eta$ (§2, pp. 2–3; Proposition 1, p. 18). For momentum the thresholds are $\mathrm{MSS}_{\mathrm{Polyak}}(\eta,\beta)=\frac{1}{\eta}(2+2\beta)$ and $\mathrm{MSS}_{\mathrm{Nesterov}}(\eta,\beta)=\frac{1}{\eta}\left(\frac{2+2\beta}{1+2\beta}\right)$ (eq. 1, p. 3).
- Scope of the evidence. All full-batch. Main example: fully-connected network, two hidden layers of width 200, tanh, on a 5,000-example subset of CIFAR-10 (§3.1, pp. 3–4). Eleven fully-connected and convolutional networks on that subset, each with cross-entropy and MSE (§4, p. 8). Batch norm (App. K). A Transformer on WikiText-2, a one-hidden-layer tanh network on a synthetic 1-d regression, deep linear networks on Gaussian data (§4, p. 9). ResNet and VGG (with and without batch norm) on full CIFAR-10 (§4, p. 9). Momentum (Fig. 7, p. 6).
- A number for how far stable steps are from practice: for VGG-BN on CIFAR-10 under gradient flow the sharpness rises from 6.3 to 2227.6; a stable step would need at least 16,622 iterations where step 0.16 needs 329, a factor of at least 50.5 (§4, p. 9; Figure 7.3's caption gives the initial value as 6.4).
- Squared loss against cross-entropy. With MSE the sharpness hovers a "minuscule amount" above $2/\eta$; with cross-entropy the gap is "small yet non-miniscule" (§3.2, p. 6). With cross-entropy the sharpness drops at the end of training, because the loss's second derivative shrinks as margins grow (§3.1, p. 4; App. C, pp. 20–22). The matrix without the second-derivative weights keeps growing.
- Hessian, Gauss-Newton, tangent kernel. Gauss-Newton approximation (eq. 3, p. 20): $\nabla^2 f(\theta)\approx\frac1n\sum_{i=1}^n \ell''(z_i;y_i)\,\nabla_\theta h(x_i;\theta)\,\nabla_\theta h(x_i;\theta)^T$. It is offered as an empirical approximation: the first term of the decomposition is said to dominate the second in practice. The link to the tangent kernel is one sentence in related work (§3.3, p. 7), for square loss, attributed to Kopitkov and Indelman (2020), who are cited twice: p. 2 ("in their Figure 1(e)") and p. 7. Reference: "Neural spectrum alignment: Empirical study", ICANN 2020 (p. 14).
- Width. At infinite width in NTK parameterization the Hessian barely moves, cited to Jacot et al., Lee et al., Li and Liang, "which implies" no progressive sharpening (§3.1, p. 4). Their own experiment (App. D, p. 24): two-hidden-layer tanh networks of widths 32 to 1024, CIFAR-10 5k subset, cross-entropy, gradient flow, five seeds per width, NTK and standard parameterization; sharpening weakens with width in both. It is also weaker for shallow networks and easy or small datasets.
- SGD. The characterization "only applies to full-batch" descent (§6, p. 11). Large-batch SGD behaves like full batch; smaller batches give lower sharpness (App. G, p. 31). An experiment on one network suggests an analogue: SGD settles where a step sometimes raises and sometimes lowers the loss in expectation (App. H, p. 32).
- Caveats listed by the authors (App. A, p. 17): (1) cross-entropy drop at the end; (2) little sharpening for shallow or wide networks or simple data; (3) sharpness sometimes drops at the start, markedly with batch norm plus MSE; (4) with batch norm the sharpness must be measured between iterates; (5) with ReLU or hardtanh, instability can begin a little below $2/\eta$. They also state they do not know why progressive sharpening occurs (§3.1, p. 4), and that gradient descent tracks gradient flow before the edge for many but not all networks (§3.4, p. 8; §4, p. 10).

Quotations:
- "We empirically demonstrate that full-batch gradient descent on neural network" (abstract, p. 1)
- "Neural networks are almost never trained using (full-batch) gradient descent, even though gradient" (§1, p. 1)
- "the training loss Hessian. We do not claim that this quantity has any connection to generalization." (footnote 2, p. 2)
- "We discuss SGD at greater length in §6. To summarize, while the sharpness does not flatline at" (§1, p. 2)
- "for square loss, the neural tangent kernel shares eigenvalues with the Gauss-Newton matrix," (§3.3, p. 7)
- "which approximates the Hessian." (§3.3, p. 7, the next line)
- "descent with square loss, the maximum eigenvalue of the neural tangent kernel rose until flatlining" (§3.3, p. 7, on Kopitkov and Indelman)
- "eigenvalue drops, the maximum NTK eigenvalue still increases (see Figure 10(d) and Figure 11(d))." (§3.1, p. 4)
- "In our experience, progressive sharpening affects" (App. C, p. 20)
- "amount during training, implying that no progressive sharpening occurs (Jacot et al., 2018; Lee" (App. D, p. 24)
- "and standard parameterizations. We find that progressive sharpening occurs to a lesser degree as" (§3.1, p. 4)
- "Our precise characterization of the behavior of the sharpness only applies to full-batch gradient" (§6, p. 11)
- "1. During large-batch SGD, the sharpness behaves similar to full-batch gradient descent: it" (App. G, p. 31)
- "However, whereas we focus in this paper on the simple yet unrealistic setting of full-batch gradient" (App. Q, p. 84)

Bears on the outline:
- §6 bullet 1: supports with a qualifier. The quoted words are exact. The source says "approximates", for square loss, in a related-work sentence about someone else's observation.
- §6 bullet 2: contradicts "Practice sits at the threshold" (correction 1). Supports the two-part description of the regime.
- §8, the bullet quoting "no progressive sharpening occurs" for the kernel limit: supports. The authors present it as a consequence of cited infinite-width results and back it with a width sweep.
- §8 "Progressive sharpening is the top eigenvalue of a moving kernel": weakens for cross-entropy (correction 5). Supports for square loss.
- F6 (figure: small network, three step sizes): the paper's Figure 5 (p. 5) is the template, and its right column plots sharpness against time = iteration × η, which shows the curves coinciding until each reaches its threshold.

Not found or open:
- Any statement about the factor $1/n$ or about exactness "at a fit": not found.
- What Kopitkov and Indelman showed beyond the two sentences: not in this source.

---

#### Damian, Nichani, Lee, 2022 (v2 April 2023), 2209.15594

Read: abstract, §1–§8 (pp. 1–16) in the text file. PDF pages opened: 3–5, 7–8, 10–11. Not read: appendices (proofs, the generalized dynamics of App. F, the verification of assumptions in App. E).

What it establishes:
- Setting (§3, p. 5). Loss $L\in C^3(\mathbb{R}^d)$, gradient descent with step $\eta$. Sharpness $S(\theta)=\lambda_{\max}(\nabla^2L(\theta))$ with top eigenvector $u(\theta)$ (Definition 1, p. 2). Stable set $\mathcal{M}=\{\theta: S(\theta)\le 2/\eta \text{ and } \nabla L(\theta)\cdot u(\theta)=0\}$. Constrained trajectory $\theta^\dagger_{t+1}=\mathrm{proj}_{\mathcal{M}}(\theta^\dagger_t-\eta\nabla L(\theta^\dagger_t))$ (eq. 2, p. 4). Note the second condition in $\mathcal{M}$: the projection is not onto the sharpness constraint alone.
- Mechanism (Lemma 2, p. 3): if the top eigenvalue is unique, $\nabla S(\theta)=\nabla^3L(\theta)(u(\theta),u(\theta))$. Oscillation along $u$ therefore moves the iterate down the gradient of the sharpness.
- Heuristic four-stage sketch (§4.1, pp. 6–7), under extra simplifying assumptions ($\nabla S\perp u$, and $\nabla L,\nabla S\in\ker\nabla^2L$). With $x_t=u\cdot(\theta_t-\theta^\star)$, $y_t=\nabla S\cdot(\theta_t-\theta^\star)$, $\alpha=-\nabla L\cdot\nabla S$, $\beta=\|\nabla S\|^2$: $x_{t+1}\approx-(1+\eta y_t)x_t$ and $y_{t+1}\approx y_t+\eta\left(\alpha-\beta\frac{x_t^2}{2}\right)$ (eq. 3, p. 7). Continuous version: $X'(t)=X(t)Y(t)$, $Y'(t)=\alpha-\beta\frac{X(t)^2}{2}$ (eq. 4, p. 8), fixed point $(\delta,0)$ with $\delta=\sqrt{2\alpha/\beta}$, conserved quantity $g=h\!\left(\frac{\beta X^2}{2\alpha}\right)+\frac{Y^2}{\alpha}$ with $h(z)=z-\log z-1$ (Lemma 3, p. 8). The authors note it is a Lotka-Volterra system after a change of variables.
- Assumptions of the theorem. Assumption 1 (p. 5): progressive sharpening exists along the constrained trajectory, $\alpha(\theta^\dagger_t)>0$ where $\alpha(\theta)=-\nabla L(\theta)\cdot\nabla S(\theta)$. Assumption 2 (p. 5): eigengap, $\lambda_2(\nabla^2L(\theta^\dagger_t))<c/\eta$ for a constant $c<2$, so a single unstable eigenvalue. Assumption 3 (p. 11): bounds on the third derivative and its Lipschitz constant, $\rho_4=O(\eta\rho_3^2)$. Assumption 4 (p. 11): a quantitative form of Assumption 1. Assumption 5 (p. 11): "non-worst-case" conditions orthogonal to $u_t$. Small parameter $\epsilon=\sup_t\eta\sqrt{\alpha_t}$ (Definition 6, p. 11).
- Theorem 1 (p. 11), in my words. For $t\le\mathscr{T}=O(\epsilon^{-1})$, provided the predicted oscillation stays above $c_1\delta$ in size, the true iterate, loss and sharpness equal those of a predicted two-variable dynamics around the constrained trajectory up to higher-order terms: $L(\theta_t)=L(\theta^\dagger_t)+\hat x_t^2/\eta+O(\epsilon\delta^2/\eta)$, $S(\theta_t)=2/\eta+\hat y_t+(S_t\cdot u_t)\hat x_t+O(\epsilon^2/\eta)$, $\theta_t=\theta^\dagger_t+\hat v_t+O(\epsilon\delta)$. (In the text file the hats print as stray "?" and several $\epsilon$ are dropped.)
- Experiments (§6, p. 12): a 3-layer MLP and a 3-layer CNN with MSE on a 5k subset of CIFAR-10, a 2-layer Transformer with MSE on SST2. Other losses and learning rates in App. G.
- Limits stated (§7.2, p. 14; §8.1–§8.4, pp. 15–16): the coupling is local and does not prove convergence; one unstable eigenvalue only, and dynamics look "significantly more chaotic" with several; progressive sharpening is assumed, not explained; SGD is not covered; the fourth-derivative condition "was violated in some of our experiments, especially when using logistic loss".

Quotations:
- "implicitly follows projected gradient descent (PGD) under the constraint S(θ) ≤ 2/η." (abstract, p. 1)
- "at the edge of stability can be captured by a cubic Taylor expansion: as the iterates" (abstract, p. 1)
- "Unlike progressive sharpening, which is only true for specific loss functions (eg. those" (§1.2, p. 3)
- "We focus on the regime in which there is a single unstable eigenvalue, and we leave" (§3, p. 5)
- "this condition was violated in some of our experiments, especially when using logistic loss." (§7.2, p. 14)
- "However, these conditions are not strictly necessary and our local coupling result is not" (§8.1, p. 15)
- "Our analysis directly assumed the existence of progressive sharpening (Assumption 1), and" (§8.3, p. 16)

Bears on the outline:
- §6 bullet 3: supports the quoted phrase; weakens "Why this is not a breakdown" as a general explanation, since the theorem is local, single-eigenvalue and conditional on sharpening (correction 2).
- M13 "self-stabilization from the cubic term, sketched": supported and ready to use; eqs. 3–4 and Lemma 3 are the sketch. The paper itself marks §4 as heuristic.

Not found or open:
- An explanation of progressive sharpening: explicitly left open by the authors.
- Whether the assumptions hold for language models: not addressed.

---

#### Cohen, Damian, Talwalkar, Kolter, Lee, 2024 (v2 Sept 2025; ICLR 2025), 2410.24206

Read: abstract, §1, §2, §3.1, §3.2 (to 3.2.4), §3.3 (pp. 1–19); the openings of §4 and §5 (pp. 20, 25); §6–§9 (pp. 32–35); Appendix A's opening paragraph (p. 44); Appendix C.1 (pp. 86–88). PDF pages opened: 1, 11–18. Not read: §4.1–5.3 in detail, Appendices A (derivations), B, C.2, D, E.

Author list as printed (PDF p. 1): Jeremy Cohen*, Alex Damian* (first row), Ameet Talwalkar, J. Zico Kolter, Jason D. Lee (second row). Footnote: equal contribution, order by coin flip; "the full version of a paper that was published at ICLR 2025". The text file prints the names in a different order (Cohen, Talwalkar, Damian, Lee, Kolter) because of the two-row layout.

What it establishes:
- What the central flow describes: the time-averaged (smoothed) trajectory of full-batch gradient descent, including at the edge of stability, where gradient flow departs from it (§3.2, pp. 9–10).
- One unstable eigenvalue (§3.2.1, pp. 10–12). Model $w_t=\bar w_t+x_tu_t$ (eq. 7). Averaging the Taylor expansion of the gradient gives $\frac{dw}{dt}=-\eta\left[\nabla L(w)+\tfrac12\sigma^2(t)\nabla S(w)\right]$ (eq. 11, p. 10). Requiring the sharpness to stay at $2/\eta$ fixes $\sigma^2(t)=\frac{2\langle\nabla S(w),-\nabla L(w)\rangle}{\|\nabla S(w)\|^2}$ (eq. 13, p. 11). Equivalent projected form: $\frac{dw}{dt}=-\eta\left[I-\frac{\nabla S(w)\nabla S(w)^\top}{\|\nabla S(w)\|^2}\right]\nabla L(w)$ (eq. 15, p. 12).
- General case (§3.2.2, pp. 12–15). $\frac{dw}{dt}=-\eta\left[\nabla L(w)+\tfrac12\nabla_w\langle H(w),\Sigma(t)\rangle\right]$ (eqs. 19–20, pp. 13–14), where $\Sigma(t)$ models the covariance of the oscillations and is the unique solution of a semidefinite complementarity problem (eq. 70, App. A). Three conditions pick it out: no eigenvalue rises past $2/\eta$; $\Sigma$ is supported on the eigenvectors at $2/\eta$; $\Sigma$ is positive semidefinite (p. 13). Equivalent form: $\frac{dw}{dt}=\eta\,\mathrm{proj}_{T_w\mathbb{S}}[-\nabla L(w)]$ with $\mathbb{S}=\{w:S(w)\le2/\eta\}$ (eq. 21, p. 15). Below the threshold $\Sigma=0$ and the flow is gradient flow.
- Loss. Time-averaged loss prediction: $\mathbb{E}[L(w_t)]\approx L(w(t))+\frac1\eta\operatorname{tr}\Sigma(t)$ (eq. 23, p. 16). Proposition 1 (p. 18): along the central flow $\frac{d}{dt}L(w(t))\le0$. Proposition 2 (p. 19, read from the text file only): the decrease is no faster than gradient flow's.
- The step size has two separate effects in this description (§3.3, p. 19): it rescales time, and it sets the stable region.
- Accuracy and where. Six architectures: CNN, ResNet, ViT, LSTM, sequence Transformer, Mamba. Vision models on a subset of CIFAR-10, sequence models on a synthetic sorting task, each with MSE and cross-entropy (§6, p. 32). Weight-space distance to the discrete run stays small, and the flow predicts the smoothed loss curve and the covariance of oscillations (§6.1, p. 32; Figs. 8, 10, 11, 13). Small scale is a matter of cost: "it is computationally costly to discretize central flows".
- RMSProp and Adam. Central flows are derived for "Scalar RMSProp" (§4) and RMSProp (§5), described as "Adam without momentum". Claim: RMSProp's preconditioner is fixed implicitly by its oscillations, through a convex program involving the Hessian, so it is "implicitly a second-order optimizer" (§5, p. 25); and adaptive methods steer toward lower curvature where they can take larger steps ("acceleration via regularization"). Adam itself is not analysed: bias correction and ε-damping can be accommodated (footnote, p. 25), but the method does "not yet apply to stochastic training or to momentum".
- Limitations stated (§8, p. 35): nonrigorous; full-batch only, no momentum; costly, small networks and datasets only; less accurate at large learning rates and for cross-entropy; may fail with ReLU or other non-smooth parts. Also (§6.1, p. 33): higher-order terms and large spikes throw it off, and the authors do not know whether a corrected flow would do better at large learning rates. Progressive sharpening is "theoretically unexplained" (footnote 5, p. 6). The loss is treated as a black box (§7.1, p. 34).
- On the gradient-norm penalty (related work, p. 4; Appendix C.1, pp. 86–88): the modified flow of Barrett and Dherin and Smith et al. improves slightly on gradient flow in the stable regime and fails at the edge. They add a "subtle confounder" for experiments such as Geiping et al.'s: an explicit gradient-norm penalty lowers the sharpness at which the iteration goes unstable, so it strengthens the implicit curvature regularization (pp. 87–88).

Quotations:
- "derive a differential equation called a central flow that characterizes this time-averaged trajectory. We empirically" (abstract, p. 1)
- "While we derive each central flow using informal mathematical reasoning, we show that these flows can accurately" (§1, p. 2)
- "learning objectives, this modified flow improves slightly over gradient flow in the stable regime, but fails in the" (§2, p. 4)
- "edge of stability regime, where most of the discrepancy between gradient descent and gradient flow originates (see" (§2, p. 4, the next line)
- "such as the method of averaging and slow-fast systems (e.g., Guckenheimer and Holmes, 1983). We hope that these" (§2, p. 4)
- "turning to RMSProp (i.e. Adam without momentum) in Section 5. We show that much of the behavior of these" (§1, p. 2)
- "decreasing. In other words, the central flow loss is a valid potential function for the optimization process:" (§3.3, p. 18)
- "whereas practical deep learning generally involves minibatch training. We study the full-batch setting because, as" (§7.1, p. 34)
- "identify realistic conditions under which our heuristic time-averaging arguments can be made rigorous." (§7.2, p. 34)
- "Before concluding, we review the limitations of our approach. First, our analysis is currently nonrigorous and is" (§8, p. 35)
- "ultimately supported by experiments rather than mathematical proof. Second, our approach is currently restricted to" (§8, p. 35)
- "the setting of deterministic (i.e. full-batch) training and does not yet apply to stochastic training or to momentum." (§8, p. 35)
- "is made increasingly large, and are generally more accurate for MSE loss than cross-entropy loss. Fifth, the central" (§8, p. 35)

Bears on the outline:
- §6 bullet 3, "the time-averaged trajectory obeys a flow": weakens "obeys" (correction 2). Supports the picture of a constrained first-order law.
- §6 Links, "recovered for the time-average": supports for the loss at the averaged weights along the model flow; not for the averaged loss, and not as a theorem about gradient descent (correction 3).
- §6 bullet 4, "The step size bounds where the trajectory can stay": supports, close to the paper's own words about the stable region (§3.3, p. 19).
- §6 bullet 5, Smith et al.: weakens (correction 4).
- §8 Links, "only if Adam is mentioned": if it is, this paper covers RMSProp, not Adam; Regis and Chewi (below) claim Adam.

Not found or open:
- A proof that gradient descent follows the central flow: stated as future work.
- Any experiment at language-model scale: not found; the authors argue scale should not matter but did not test it.

---

#### Berthier, 2026, 2609.01034

Read: abstract, §1–§3 (pp. 1–7), §7 related work and §8 conclusion (pp. 20–22). Skimmed: Appendix B derivation (text only). PDF page opened: 5. Not read: §4–§6.

Author as printed: Raphaël Berthier (Sorbonne Université, Inria), sole author. Dated September 2, 2026; arXiv v1, 1 Sep 2026.

What it establishes:
- Main claim. Assume the loss splits as $f=g+\varepsilon h$, where $g$ has a valley of minimizers (taken to be a linear subspace) and $\varepsilon\ll1$. As $\varepsilon\to0$, gradient descent with step $\eta$ converges to the gradient flow of $h$ constrained to the minimizers of $g$ whose sharpness is at most $2/\eta$: the central flow.
- Result 3.1 (p. 5), codimension one: if the rescaled iterates converge to a limit that stays in the stable valley, the limit satisfies $\partial_{t_3}y_0=-\eta\left[\nabla_yh(0,y_0)+\frac{\sigma^2}{2}\nabla_yS(0,y_0)\right]$ with $\sigma^2(t_3)=0$ or $\eta S(0,y_0(t_3))=2$. Result 3.2 (p. 6) is the matrix version. Convergence and staying in the stable valley are assumed, not derived; the author says artificial examples break the second (Remark 4.3).
- Three timescales (p. 3): $t_1=k$ (oscillation along the sharp direction), $t_2=\varepsilon^{1/2}k$ (self-stabilization), $t_3=\varepsilon k$ (motion along the valley). The central flow is the leading term and lives on $t_3$; the self-stabilization appears at next order.
- Status, by the author's description: formal, not rigorous. The vanishing-step limit cannot answer the question, since then the edge is never reached (p. 2).
- Comparison (§7, p. 21): later approximations (rod flow and two others) average over $t_1$ only and report similar or slightly better accuracy than the central flow.

Quotations:
- "Our approach is formal rather than rigorous; it treats gradient descent as a singularly" (abstract, p. 1)
- "Our results should thus be interpreted as formal derivations, i.e., conjectures with strong" (§1, p. 3)
- "interpreted as a mathematical theorem but rather as a conjecture with strong supporting" (§3, p. 5)
- "The central flow, with its constrained gradient flow formulation, is the simplest and coarsest" (§7, p. 21)

Bears on the outline:
- §6 bullet 3: supports the constrained-flow picture and gives a regime in which it is a limit; weakens "A fast oscillation is eliminated" (two timescales are averaged) and the Tikhonov attribution (correction 3).

Not found or open:
- Any rigorous convergence statement: not found; the conclusion says the framework could be improved by "formalizing the derivations through more rigorous techniques" of singular perturbation theory (p. 22).
- Stochastic or adaptive methods: named as plans only.

---

#### Regis, Chewi, 2026, 2611.08358

Read: abstract, §1, §2 (pp. 1–6), §9 setup and parts of results (pp. 32, 35), §10 conclusion with limitations (p. 36). Not read: §3–§8 (the derivations), appendices. No PDF page opened; no formula is reported from this source.

Authors as printed: Eric Regis and Sinho Chewi, Yale University. arXiv v1, 5 Nov 2026.

What it establishes:
- Main claim. Central flow and rod flow can both be derived from a third object, the "edge coupling", a functional on consecutive iterates whose critical points are the fixed points and period-two orbits of gradient descent. Rod flow keeps the oscillation as a state variable; central flow treats its covariance as a Lagrange multiplier. Rod flow averages over the fast timescale only; central flow over the fast and the intermediate (building on Berthier).
- New flows are derived for heavy ball and Adam (and Nesterov, AdamW in appendices).
- Experiments (§9.1, p. 32): MLP, CNN, ViT, all full-batch on one 5,000-example subset of CIFAR-10 with MSE; optimizers gradient descent, RMSProp, heavy ball, Nesterov, Adam, AdamW. For Adam the flows track the discrete run more closely than the stable flow does (Fig. 11, p. 35), by a smaller margin than for gradient descent on the MLP and CNN.
- Status, by the authors' description: derivations plus experiments, no proof of tracking. Full-batch only.

Quotations:
- "only the fastest time scale, while central flow coarse-grains over both the fast and intermediate" (abstract, p. 1)
- "Hairer et al., 2006] do not reach the oscillatory regime either. Central flow [Cohen et al., 2025] was" (§2, p. 6)
- "Limitations. Rod flow and central flow currently apply only to the full-batch setting. Both are" (§10, p. 36)
- "experimental verification, we have not formally proven that rod flow or central flow precisely tracks" (§10, p. 36)

Bears on the outline:
- §6 bullet 3: same as Berthier (correction 3). It extends the time-averaged description to Adam, at toy scale and without proof, which matters if §6 or §8 mentions Adam.
- §6 bullet 5 (Smith et al.): weakens, second quotation.

Not found or open:
- The definition of the edge coupling and the flows: not read.
- The paper's acknowledgements say language models were used in "brainstorming, drafting, and editing" (p. 36). Worth knowing before leaning on it.

---

#### Smith, Dherin, Barrett, De, 2021, 2101.12176

Read: abstract, §1, §2 (pp. 1–6), start of §3. PDF pages opened: 2, 4, 5. Not read: §3 and §4 in full, appendices.

What it establishes:
- Modified loss for shuffled SGD (eq. 1, p. 2; eq. 20, p. 5): $\tilde C_{SGD}(\omega)=C(\omega)+\frac{\epsilon}{4m}\sum_{k=0}^{m-1}\|\nabla\hat C_k(\omega)\|^2$, with $\epsilon$ the learning rate, $m=N/B$ batches per epoch, $\hat C_k$ the loss on batch $k$. Expanded (eq. 2, p. 2): $\tilde C_{SGD}(\omega)=C(\omega)+\frac\epsilon4\|\nabla C(\omega)\|^2+\frac{\epsilon}{4m}\sum_{i=0}^{m-1}\|\nabla\hat C_i(\omega)-\nabla C(\omega)\|^2$.
- Full-batch case (eqs. 10–11, p. 4): $\dot\omega=-\nabla C(\omega)-(\epsilon/4)\nabla\|\nabla C(\omega)\|^2$, i.e. $\tilde C_{GD}(\omega)=C(\omega)+(\epsilon/4)\|\nabla C(\omega)\|^2$. The paper credits this to Barrett and Dherin (2021) (§1, p. 1).
- Assumptions. Sampling without replacement: each example once per epoch, batches fixed, expectation over the order of the batches (§2.2, p. 4). The statement is about the mean iterate after one epoch, $\mathbb{E}(\omega_m)=\omega(m\epsilon)+O(m^3\epsilon^3)$ (p. 5), not about single runs. A small finite learning rate means, in the authors' usage, that terms of order $m^2\epsilon^2$ count and $m^3\epsilon^3$ do not (p. 5). The stated key limitation is that $m\epsilon=N\epsilon/B$ is assumed small (PDF p. 5; the text file drops the $\epsilon$). The losses must be analytic near the iterate (p. 3).
- Experiment (§2.3, pp. 5–6; Figure 1, p. 6). A 10-1 Wide-ResNet on CIFAR-10, no batch norm (SkipInit), 6400 epochs, batch size 32, SGD without momentum, constant learning rate, weight decay $5\times10^{-4}$. Training on $C+\lambda C_{reg}$ with $\lambda=2^{-6}$ at small learning rate $\epsilon=2^{-9}$ gives higher test accuracy than the plain loss at that rate; the best $\lambda$ equals the best learning rate, $2^{-6}$. The regularizer costs "typically 5-10x overhead" to differentiate. Fashion-MNIST in Appendix D.
- Reader's inference, from eqs. 13–17 (p. 4): the second-order term of an epoch is $\epsilon^2\sum_j\sum_{k<j}\nabla\nabla\hat C_j\nabla\hat C_k$, whose mean over orderings is $\frac12\sum_j\sum_{k\ne j}\nabla\nabla\hat C_j\nabla\hat C_k$. That is one quarter of the gradient of $\sum_{j\ne k}\nabla\hat C_j\cdot\nabla\hat C_k$, entering the update with a plus sign. So sequential steps on different batches ascend the dot products between batch gradients. This is the mechanism Nexus is built on (its eq. 12), with normalization turning dot products into cosines.

Quotations:
- "interpret this phenomenon we prove that for SGD with random shuffling, the mean" (abstract, p. 1)
- "SGD iterate also stays close to the path of gradient flow if the learning rate is small" (abstract, p. 1, the next line)
- "However these results only hold for full batch GD, while in practice SGD with small or moderately" (§1, p. 1, on Barrett and Dherin)
- "We emphasize that our analysis studies the mean evolution of SGD, not the path of individual tra" (§1, p. 2; the word continues "jectories" on the next line)
- "rates on training. The implicit regularization term may not be beneficial in all models and datasets." (§2.2, p. 5)

Bears on the outline:
- §6 bullet 5: supports the bare statement, weakens its generality (correction 4).
- M14: coefficients above. "take the coefficient from the paper": done.
- §8 Nexus: the reader's inference above ties the two; the outline could use Smith et al. to explain why Nexus's inner loop does anything.

Not found or open:
- The sentence calling the neglect of third-order terms "an extreme approximation" is on line 333 of the text file with its symbols garbled; I report it in words and quote only those three words.
- Any treatment of the edge of stability: not found.

---

#### Soudry, Hoffer, Nacson, Gunasekar, Srebro, 2018 (JMLR 19; arXiv v7 2024), 1710.10345

Read: abstract, §1, §2, §3 to Corollary 6 (pp. 1–7), §4.2 opening and Corollary 8's statement, §4.3 (pp. 10–12), §5 (pp. 13–14). PDF pages opened: 4–7. Not read: proofs in the appendices, §4.1, §4.4, §4.5.

What it establishes:
- Setting (§2, pp. 2–3). Linear predictor $w^\top x$, no intercept. Loss $\mathcal{L}(w)=\sum_n\ell(y_nw^\top x_n)$ (eq. 1). Assumption 1: linearly separable data. Assumption 2: $\ell$ positive, differentiable, decreasing to zero, $\beta$-smooth. Assumption 3: $-\ell'$ has a tight exponential tail (logistic and exponential loss qualify). Gradient descent with fixed step $\eta<2\beta^{-1}\sigma_{\max}^{-2}(X)$.
- Theorem 3 (p. 4), in my words. Under those assumptions and from any start, $w(t)=\hat w\log t+\rho(t)$ (eq. 3), where $\hat w=\arg\min\|w\|^2$ subject to $w^\top x_n\ge1$ (eq. 4) is the hard-margin SVM solution, and $\|\rho(t)\|=O(\log\log t)$, bounded for almost all datasets. Hence $w(t)/\|w(t)\|\to\hat w/\|\hat w\|$.
- Rates, Theorem 5 (pp. 6–7): $\left\|\frac{w(t)}{\|w(t)\|}-\frac{\hat w}{\|\hat w\|}\right\|=O\!\left(\frac{\log\log t}{\log t}\right)$ (eq. 8), improving to $O(1/\log t)$ for almost every dataset; margin gap $O(1/\log t)$ (eq. 10); loss $\mathcal{L}(w(t))=O(1/t)$ (eq. 11). So the direction converges logarithmically while the loss falls like $1/t$.
- A consequence the authors stress: validation loss can rise like $\log t$ while the classification error improves (eq. 12 and Corollary 6, p. 7).
- Scope beyond linear. Multi-class cross-entropy (§4.1). A network only "in a certain restricted setting": one layer trained, activations eventually fixed (§4.2 and Corollary 8, p. 10). Momentum and SGD show the same bias in their experiments; ADAM does not (§4.3, p. 12).
- The proof sketch on p. 4 (eqs. 5–6) is short enough for M12: with an exponential loss only the support vectors survive in the gradient as the norm grows, so the limit direction is a non-negative combination of support vectors, which is the KKT condition of the SVM.

Quotations:
- "We examine gradient descent on unregularized logistic regression problems, with homogeneous" (abstract, p. 1)
- "linear predictors on linearly separable datasets. We show the predictor converges to the direction" (abstract, p. 1, the next line)
- "very slow, and only logarithmic in the convergence of the loss itself. This can help explain the" (abstract, p. 1)
- "to gradient descent, and changing the optimization algorithm, e.g. using adaptive learning rate methods such as ADAM (Kingma and Ba, 2015), changes this implicit bias." (§1, p. 2)
- "converges to the L2 max margin predictor, as predicted by our theory, ADAM does not. The implicit" (§4.3, p. 12)
- "is also independent of the step-size used (as long as it is small enough to ensure convergence)" (§5, p. 14)

Bears on the outline:
- §6 bullet 5 and M12: supports for linear classifiers; needs the scope words (correction 7). The step-size condition places the theorem in the stable regime, which is worth one clause in a section about leaving it.

Not found or open:
- Any statement for general nonlinear networks: not found beyond Corollary 8.

---

#### Andriushchenko, Croce, Müller, Hein, Flammarion, 2023 (ICML), 2302.07011

Read: abstract, §1–§3.1, parts of §3.2–§3.3, §4 prose, §5.1–§5.2 prose, §6 (pp. 1–9). The text file interleaves the two columns, so the reading is of sentences, not of continuous argument. No PDF page opened; no formula reported. Not read: appendices.

What it establishes:
- Settings tested (abstract, p. 1; contributions, p. 2; §4, pp. 5–6; §5.1, p. 7). ViT-B/16 trained from scratch on ImageNet-1k, 56 models from Steiner et al., test errors 21.8% to 37.2% (§4, p. 5). ViTs pretrained on ImageNet-21k and fine-tuned (appendix). CLIP ViT-B/32 fine-tuned on ImageNet, 71 models plus the base (p. 5). BERT fine-tuned on MNLI, 50 of 100 available classifiers, evaluated also on HANS (p. 6). ResNet-18 and ViT trained from scratch on CIFAR-10, 200 epochs, varied learning rate, SAM radius, mixup, augmentation (§5.1, p. 7). A diagonal linear network on sparse regression, 200 runs (§5.2, p. 9).
- Sharpness definitions. Adaptive sharpness after Kwon et al. (elementwise rescaling by $|w|$, which makes it invariant to the multiplicative reparametrizations of ResNets and ViTs); average-case and worst-case; with and without logit normalization; several radii. On CIFAR-10, twelve definitions including the standard, non-adaptive ones (p. 7). The main-text figures use worst-case $\ell_\infty$ adaptive sharpness on 256 points.
- Findings and their scope. Rank correlation (Kendall) between sharpness and test error is near zero or negative for ImageNet ViTs (Fig. 2, p. 5). For CLIP fine-tuning, flatter solutions generalize worse out of distribution (p. 6). For BERT on MNLI the correlation "does not exceed 0.04" (p. 6). On CIFAR-10, ResNets show a strong correlation only within subgroups sharing augmentation and mixup; across subgroups it is 0.30 or −0.36; for ViTs it is weak even within subgroups, and −0.68 without logit normalization (p. 7). Sharpness correlates negatively with learning rate (Fig. 6, p. 8), whether or not that helps generalization.
- The authors compare only models on the same loss surface (same architecture and training set), a less demanding test than earlier studies (p. 3).

Quotations:
- "sharpness does not correlate well with generalization but rather with some training parameters" (abstract, p. 1)
- "on MNLI. We focus mostly on transformers for" (abstract, p. 1)
- "Summary of the findings. To conclude, none of the settings" (§4, p. 6)
- "studied above support either the strong or weak hypotheses" (§4, p. 6, the next line)
- "Sharpness captures the learning rate even when it is not" (§5.1, p. 7)
- "findings suggest that one should avoid blanket statements" (§6, p. 9)

Bears on the outline:
- §6 bullet 5: supports "Flatness is not a reliable guide"; the scope "for transformers" is narrower than the source (correction 8). The learning-rate finding supports §6 bullet 4.
- One caution: the paper's sharpness is mostly the adaptive kind; Cohen et al.'s is the plain top Hessian eigenvalue. Cohen et al. disclaim any link to generalization for theirs (footnote 2), so the two sources agree, but they are not measuring one quantity.

Not found or open:
- The exact numbers behind "close to zero or even negative" for each ImageNet panel: in figures, not extracted.

---

#### Chen, Zhang, Li, Dong, Shen, Zhu, 2026, 2604.09258 (Nexus)

Read: main text in full (pp. 1–17), related work (p. 23), assumptions (pp. 23–24), Appendix C.3 statement (p. 34), D.8 (pp. 42–44), D.9–D.12 (pp. 44–45), reference list. PDF pages opened: 4–8, 10–11, 43–45. Not read: proofs (Appendix B, C), D.1–D.7.

Authors as printed: Huanran Chen, Huaqing Zhang, Xiao Li, Yinpeng Dong, Ke Shen, Jun Zhu (Tsinghua University; ByteDance Seed). arXiv v3, 5 Nov 2026; dated November 6, 2026. No venue printed.

What it establishes:
- Hypothesis. A minimizer of the summed loss over data sources may be far from each source's own minimizer or close to all of them; "closeness" at equal pretraining loss should give better downstream loss.
- Method (Algorithm 1, p. 6; Algorithm 3, p. 8). Inner loop: K normalized-SGD steps, each on one source's (in practice, one mini-batch's) gradient, on a copy of the model. The total displacement is handed to the outer optimizer (AdamW) as a pseudo-gradient. In the version actually used, the inner steps run over the mini-batches of one gradient-accumulation window, with per-parameter-matrix normalization. The authors call it a "gradient approximator", not an optimizer.
- What "same pretraining loss" means and how it is established. The pretraining validation loss, compared at the end of training with equal token budgets and identical base hyperparameters. "Same" means a difference below 0.01, the threshold the authors also use for "non-trivial" (§4.1, p. 9; §4.4, p. 12). The inner learning rate γ is swept over {0.01, 0.04, 0.10, 0.40} on the 3B setting and set to 0.10 as the largest value that keeps the baseline's loss; at 0.40 the pretraining loss rises to 1.622 and average accuracy falls to 37.7% (§4.2 and Table 1, p. 10).
- Models, data, baselines. Llama-architecture models of 130M, 300M, 520M, 1.2B, 2.3B non-embedding parameters; the 520M and 2.3B are called 1B and 3B (§4.1, p. 9). An in-house pretraining corpus; an in-house OOD corpus; public data only in Appendix D.3, where the authors say it is contaminated with benchmark samples. Base hyperparameters from Wen et al., checked at 0.5× and 2× learning rate. 1B trained for 4× and 3B for 2× the Chinchilla token count (§4.3, p. 11). Baselines: AdamW; Muon; normalized gradient fed to Adam (the K = 1 case); AdamW at batch size 128; SGDM (appendix). Variations: cosine schedule; math share of the mixture at 10%, 40%, 70%; 4× tokens at 3B.
- Size of the gains (Table 2, p. 11). 3B: pretraining loss 1.606 (AdamW) against 1.602 (Nexus); OOD loss 1.302 against 1.290 (gain 0.012); average downstream loss 1.633 against 1.601; average accuracy 37.1 against 40.3 (+3.2 points); GSM8k 44.0 against 59.0 (+15.0); MATH 32.0 against 40.0; HumanEval 43.0 against 47.0; GPQA 32.8 against 29.6 (−3.2); MBPP unchanged. 1B: pretraining loss 1.826 for both; OOD 1.433 against 1.428; average accuracy 21.9 against 23.6 (+1.7); GSM8k +2.0. Average accuracy gain grows with size: +0.8, +1.5, +1.7, +2.6, +3.2 points from 130M to 2.3B (§4.4, p. 12; Fig. 6). Gradient cosine similarity within the pretraining set rises from 0.4499 to 0.5465 and from pretraining to OOD from 0.2228 to 0.3042 (Table 1, p. 10).
- Repeats (Table 14, p. 45): 1B, three runs: average accuracy 22.43 ± 0.41 against 24.07 ± 0.59; average downstream loss 1.786 ± 0.0012 against 1.756 ± 0.0017. 3B, two runs: 37.40 ± 0.30 against 40.33 ± 0.12. Same data order in all runs.
- Overhead. No additional forward or backward passes. One extra copy of the model in memory, which the authors say can be offloaded. Measured wall-clock overhead 0.55% (1B) and 2.52% (3B) (D.12, p. 45).
- Theory claimed. Theorem 2.1 (pp. 4–5): for quadratic task losses with a shared curvature $a$ and task minimizers drawn i.i.d. with variance $\sigma_B^2$ in a basin, and the downstream task drawn from the same distribution, $\mathbb{E}[L_T(\theta^*_{train,B})]=C_{train}+\frac{a}{K}\sigma_B^2$ (eq. 5). Theorem 2.2 (p. 5): an upper bound of the same shape under local directional strong convexity. Theorem 3.1 (p. 6): at a stationary point, mean squared distance to the task minimizers is bounded by a sum of negative gradient dot products, and by $(1-\text{cosine})$ terms (eq. 7). Theorem 3.2 (p. 7): under bounded gradient norms, smoothness and a Lipschitz Hessian, the algorithm descends $J_{2nd}(\theta)=\gamma\sum_{i=1}^K L_i(\theta)-\gamma^2\frac{K-1}{4K}\sum_{i\ne j}\mathrm{CosSim}(\nabla L_i(\theta),\nabla L_j(\theta))$ (eq. 11), up to a "Jacobian non-symmetric error" and an $O(\gamma^3)$ remainder (eq. 12). Appendix C.3, Theorem C.2 (p. 34): plain normalized SGD already carries a weaker version of the same regularizer.
- The key modelling assumption for the downstream claim is that downstream and pretraining tasks are i.i.d. from one task distribution.
- Citations. Smith, Dherin, Barrett and De (2021): not cited. Barrett and Dherin: not cited. Smith and Le (2018) is cited ([69]) among works on small batches. Gradient-alignment relatives cited: meta-learning, including Reptile (Nichol and Schulman, [55]) and MAML ([19]), and federated learning; the authors say they "repurpose" the inner-outer loop and claim as their contribution the characterization that it optimizes gradient similarity. Edge-of-stability papers ([11], [12], [13]) are cited for gradient-Hessian alignment. The title phrase follows Liu et al. ([46], ICML 2023).
- Limitations stated (p. 17): incompatible with Muon. Elsewhere: the minima do not come to intersect; the reduction in distance is "moderate" (§5.1, p. 15). Flatness also changes (D.11, p. 45). Batch size 128 gives some of the same bias but costs about 0.02 in pretraining loss (D.8, pp. 43–44).

Quotations:
- "boosts downstream performance, despite achieving the same pretraining loss (see Fig. 1). Notably," (abstract, p. 1)
- "loss. Therefore, we choose the largest tested inner learning rate that preserves the baseline’s pretraining loss." (Figure 5 caption, p. 10)
- "Pretraining Datasets. We utilize an in-house pretraining dataset similar to [76]. This corpus is: (1) strictly" (§4.1, p. 9)
- "loss. The OOD loss is evaluated on a strictly cleaned proprietary in-house corpus, which exhibits a strong" (§4.1, p. 9)
- "public datasets are not strictly decontaminated and contain training samples from our benchmarks. This" (§4.1, p. 9)
- "actually maximizes the cosine similarity between mini-batches within a single accumulation step. Since the" (§3.3, p. 8)
- "total number of forward and backward passes remains exactly the same as standard pretraining. The only" (§3.3, p. 9)
- "accounting, the measured wall-clock overhead over AdamW is only 0.55% for the 1B model and 2.52% for the" (D.12, p. 45)
- "We evaluate the stability of Nexus across multiple runs, including three runs for the 1B model and two runs" (D.10, p. 45)
- "for the 3B model, with the same data order across runs. Results are reported in Tab. 14." (D.10, p. 45, the next line)
- "These results suggest that Nexus affects both closeness and flatness. While our theoretical analysis focuses" (D.11, p. 45)
- "individual contributions to downstream generalization remain to be understood." (D.11, p. 45)
- "Limitations. Despite its empirical success and theoretical consistency on AdamW, Nexus currently remains" (p. 17)
- "merely minimize the scalar loss but also implicitly optimizes gradient closeness. This implicit regularization" (App. C.3, p. 34)

Bears on the outline:
- §8 Nexus bullet: supports the weak claim that two training procedures with nearly equal pretraining validation loss can differ downstream. Weakens anything stronger (correction 6): the equality is tuned, the data are private, repeats are two or three with fixed data order, and the mechanism is not isolated from flatness. The bullet's "equal training loss" should read "nearly equal pretraining validation loss".
- §6 bullet 5: tension. If the outline says flatness is not a reliable guide and then uses Nexus, it should note that Nexus's solutions are also flatter by the authors' own measurement.
- §6 bullet 5 (Smith et al.): Nexus's Theorem 3.2 and Theorem C.2 are statements of the same kind as Smith et al.'s (an implicit second-order term from sequential steps), without citing them. Reader's inference; see the Smith block.
- Outline item 17 of §7 ("its experiments and its venue"): experiments read; venue not found.

Not found or open:
- Venue or review status: not found in the text.
- Code or data release: not found in what I read.
- Whether the downstream gains survive on public, uncontaminated data: Appendix D.3 not read.
- What Liu et al. (2023) showed: not among my sources.

---

#### Geiping, Goldblum, Pope, Goldstein, Moeller, 2021 (v2 April 2022; ICLR 2022), 2109.14119

Read: abstract and §1 (pp. 1–2); scattered sentences of §2–§3 located by search (pp. 5, 9–10). No PDF page opened. Authors as printed in the text file: Jonas Geiping, Micah Goldblum, Phillip E. Pope, Tom Goldstein, Michael Moeller.

What it establishes:
- Claim: full-batch training, with no stochasticity, can match a strong SGD baseline on CIFAR-10, so SGD's implicit regularization is replaceable by explicit regularization.
- Scope: ResNet-18 on CIFAR-10 with batch size 50K reaches 95.68% (±0.09) validation accuracy with data augmentation (§1, p. 1), and over 95% with no random augmentation (p. 2). It needs more steps, aggressive gradient clipping, and an explicit gradient-norm penalty of the Smith et al. form computed over fixed blocks of the data (pp. 9–10). The authors note that Smith et al.'s theory does "not guarantee" the regularizer works at their step sizes.
- Cohen, Damian et al. (2410.24206, pp. 87–88) propose a different reading of this result: the penalty lowers the instability threshold, so it strengthens curvature regularization at the edge.

Quotation:
- "we show that the implicit regularization of SGD can be completely replaced with" (abstract, p. 1)

Bears on the outline: §6 bullet 5, supports "Finite steps add a penalty on gradient norms" only as an explicit device that works on one benchmark; the mechanism is disputed by a later source in this same list.

Not found or open: experiments beyond CIFAR-10.

---

#### Li, Malladi, Arora, 2021, 2102.12470

Read: abstract, §1, §2 opening (pp. 1–3). No PDF page opened. Not read: §3–§6, appendices.

What it establishes:
- Claim: modelling finite-learning-rate SGD by an Itô SDE is heuristic; existing proofs need an unrealistically small learning rate. The paper gives (a) SVAG, a simulation that provably converges to the SDE (Theorem 4.3, an order-1 weak approximation), (b) a necessary condition for the SDE approximation and the linear scaling rule to hold, for networks with normalization layers, and (c) experiments in which the SDE does capture training and generalization in the settings tried.
- Scope: closeness is in the weak sense (expectations of test functions). The failure result (§5, Theorem 5.2) is for scale-invariant networks at large learning rate or batch size.

Quotation:
- "equilibrium, the gradient norm must be smaller than its variance." (§1, p. 2)

Bears on the outline: §6's "Does not repeat: SGD as a diffusion". If the essay keeps one clause on the diffusion picture, this source limits it: the approximation is conditional and can be tested.

Not found or open: the precise conditions of Theorem 4.3 and 5.2: not read.

---

#### Lyu, Li, 2019 (ICLR 2020), 1906.05890

Read: abstract, §1 (pp. 1–2), §4.1–§4.3 (pp. 5–7). PDF pages opened: 6, 7. Not read: §2, §3, §5 and appendices.

Main theorem, in one paragraph. Take a network that is positively homogeneous in its parameters, $\Phi(\alpha\theta;x)=\alpha^L\Phi(\theta;x)$ (A2), locally Lipschitz with a chain rule (A1), trained with exponential loss (A3; logistic and cross-entropy in the appendix), and suppose that at some time the loss is below 1, so every training point is classified correctly (A4). Define the normalized margin $\bar\gamma(\theta)=q_{\min}(\theta)/\|\theta\|_2^L$ (eq. 2, p. 6). Theorem 4.1 (p. 6): under gradient flow a smoothed version $\tilde\gamma$, within $O(\|\theta\|_2^{-L})$ of $\bar\gamma$, is non-decreasing after that time, the loss tends to zero and the norm to infinity. Theorem 4.2 (p. 6) gives the same for gradient descent, but under smoothness (S1), which excludes ReLU, and a small enough learning rate (S5). Theorem 4.3 (p. 7): $\mathcal{L}(\theta(t))=\Theta\!\left(\frac{1}{T(\log T)^{2-2/L}}\right)$ and $\|\theta(t)\|_2=\Theta\!\left((\log T)^{1/L}\right)$. Theorem 4.4 (p. 7): every limit point of $\theta(t)/\|\theta(t)\|_2$ lies along a KKT point of $\min\frac12\|\theta\|_2^2$ subject to $q_n(\theta)\ge1$ for all $n$. The authors say plainly that this is a first-order condition, not global margin maximization.

Quotations:
- "is along the direction of a KKT point of the following constrained optimization problem (P):" (Theorem 4.4, p. 7)
- "proving the convergence to KKT points is perhaps the best we can hope for in our setting, and it is" (§4.3, p. 7)

Bears on the outline: §6 bullet 5 and M12. It is what stands behind "max margin" for networks, and it is weaker than the phrase: homogeneous networks without bias terms, after separation, a KKT direction (correction 7).

Not found or open: results for non-homogeneous networks (with biases, normalization, residual connections): not in the parts read.


---

## Appendix E. Reader's notes: the classical theory (outline §1 and §2)

Conventions. Every quotation below was checked by script against `S/txt2/<id>.txt` and matches exactly after collapsing whitespace (a quotation may run across a line break of the .txt file). Typos and extraction artefacts are kept. Page numbers are PDF pages of `S/pdf2/<id>.pdf` (for the textbook, printed page = PDF page of `S/book/uml.pdf`). Formulas were read from the PDF pages with the Read tool. "Outline" means `notes/research/deep-learning-theory-essay-outline.md`.

### Corrections the outline needs

Most important first.

1. **§2, "the bounds hold for a compressed or randomized stand-in".** True of four of the six papers, not of the two newest. Dziugaite and Roy bound a stochastic network obtained by optimizing the bound. Zhou et al. bound a pruned, quantized, noise-perturbed network. Lotfi et al. 2022 and 2024a bound a network *trained inside* a compressed parametrization (the 2024a model "often outputs ungrammatical text"). Lotfi et al. 2024b and Finzi et al. bound a post-training-quantized copy of a deployed pretrained model (2-bit LLaMA2; 4-bit Pythia with prediction smoothing), "without altering the pretraining procedure at all". Wilson says so explicitly: "the more recent non-vacuous bounds are not compression bounds" (App. A, p. 19). The sentence needs to be split by generation of bound. What does remain true of the newest two: the object is still a quantized (and, in Finzi, smoothed) copy, and the quantity bounded is token-level risk on contexts seen in training, "but not on data with contexts that are different" (2407.18158 §4.1, p. 5).

2. **§2, "they certify without explaining why training lands early in the order", attributed to Lotfi et al. 2022 and 2024b.** The two citations support less than the clause says. Lotfi 2022's "uninformative about why deep learning works" is about *earlier* bounds, and its concrete criticism is of data-dependent priors (§5.2, p. 8). Lotfi 2024b criticizes the 2024a bounds for bounding models "that generate low-quality text". Neither says the bounds fail to explain why training finds compressible solutions. The sources that do say it: Finzi et al., "it falls short of explaining why the complexity is low" (§7, p. 10), and Wilson, "But why do larger models appear to have a stronger compression bias? While this is a fascinating open question" (§5.2, p. 8). Re-attribute.

3. **§2, "norm and margin measures correlate poorly with generalization in networks (Jiang et al.)".** Half right. Norm-based measures, including the spectral bound that is normalized by margin, correlate *negatively* (spectral: overall τ = −0.537, Ψ = −0.434, Table 2, p. 9). But the output margin itself correlates positively, if weakly (1/γ: τ = 0.124, Ψ = 0.121, Table 1, p. 8), and the authors write: "These results confirm the general understanding that larger margin, lower cross-entropy and higher entropy would lead to better generalization." (§4.1, p. 8). Path norm is positive too (τ = 0.373). Say norm-based bounds, or norm bounds normalized by margin, not "margin measures".

4. **§2, Belkin's "implausible".** The sentence is in §3.4, not §3.3, and its referent is "explanations based on data-dependent bounds such as those in [82]", not the margins theory of boosting as such. The evidence, reference [12], is Belkin, Ma and Mandal 2018, "To understand deep learning we need to understand kernel learning": kernel machines that interpolate label-noised data and still approach the Bayes risk. The experiments are on kernels, not on boosting or networks. Belkin's wording is stronger than the outline's: "implausible, if not outright impossible".

5. **§2, "Boosting kept improving as its classifiers grew more complex."** Belkin says less: increasing complexity "did not necessarily lead to the expected drop of performance". The stronger statement I found is about iterations, not classifier complexity, and it is in Wyner et al.: "generalization error continues to drop even after interpolation is achieved and maintained" (p. 3). Schapire et al. 1998 was not retrievable, so the original observation is still unread.

6. **§2, "Boosting with large trees also shows double descent (Belkin et al. 2019)".** Curth et al. 2023 dispute exactly this case: the second descent in trees, boosting and random-feature regression appears "exactly (and only)" where the experiment switches from one complexity axis to another (for boosting: rounds, then ensembling), and against an effective parameter count the curves "fold back into more traditional convex shapes". If the essay keeps the sentence it should carry this qualification. Curth et al. limit themselves to non-deep models.

7. **§2, the non-vacuous bounds list: sizes.** "Non-vacuous" covers very different strengths. Zhou et al. on ImageNet: top-1 error < 96.5%, top-5 < 89% (Table 1, p. 7). Dziugaite and Roy: 0.161 to 0.223 on *binary* MNIST only (Table 1, p. 7). Lotfi 2024a: top-1 token error ≤ 96.41%, 12.12 bits per dimension against 15.62 for random guessing (Table 1, p. 6). Wilson's "16.6%" for CIFAR-10 is the *data-dependent-prior* figure; the data-independent one is 58.2% (Lotfi 2022, Table 2, p. 8), and Lotfi 2022 argue that data-dependent bounds "do not explain generalization any further than the prior alone". Do not repeat Wilson's "surprisingly tight" with that number.

8. **§1, Nagarajan and Kolter: "uniform convergence fails even when restricted to what gradient descent outputs".** Supported, with four limits the sentence should not hide. (a) It is proved for a constructed high-dimensional linear classifier trained by one gradient step (Theorem 3.1, p. 7) and for a frozen-hidden-layer exponential network (App. F); for the ReLU network it rests on an experiment. (b) It is about *two-sided* uniform convergence; it "would not apply for hypothetical one-sided" bounds (Remark 3.1, p. 8). (c) The authors disclaim the regularized case. (d) Negrea, Dziugaite and Roy answer it: uniform convergence applied to a surrogate predictor recovers a bound. Also relevant to §2: Appendix J shows derandomized PAC-Bayes bounds on the *unmodified* deterministic classifier are also Ω(1) in that setting (Corollary J.1.1, p. 36). That supports §2's "stand-in" point for the older bounds and should be cited there.

9. **§1, "Random labels make the Rademacher complexity about 1".** Zhang et al. do not prove or measure this. They infer it: "we expect that" the empirical Rademacher complexity is about 1, after noting that "it is straightforward to consider related binary classification problems". The fits were also not all perfect: AlexNet 99.82% and MLP 1x512 99.34% train accuracy on random-label CIFAR10 (Table 1, p. 6), and 95.20% top-1 on random-label ImageNet (Table 2, p. 13). M2 ("Random labels force Rademacher complexity near 1") is therefore the essay's own derivation and should say so.

10. **§1, the quoted phrase "the computational complexity of a learning algorithm".** The source has it as the title of Definition 8.1, capitalized: "(The Computational Complexity of a Learning Algorithm)" (p. 102). Definition 8.1 does not define "efficiently PAC learnable"; it defines "an efficient algorithm with respect to a sequence" of problems, and it also requires the *output hypothesis* to be evaluable within the same time bound. The claim marked [U] about Valiant can be upgraded to [S] from the book: "Valiant (1984) introduced the efficient PAC learning model in which the runtime of the algorithm is required to be polynomial in" 1/ε, 1/δ and the representation size (§8.6, p. 110). The book does not cite Blum and Rivest 1992 or Kearns and Valiant 1994; its hardness sources are Pitt and Valiant 1988, Kearns et al. 1994, Kearns and Vazirani 1994, Klivans and Sherstov 2006. Those two citations stay [C].

11. **§1, "VC dimension of order $WL\log W$".** The upper bound O(WL log W) holds for every piecewise-linear network (Theorem 6, p. 4). The lower bound Ω(WL log(W/L)) is an existence statement: "there exists a ReLU network" (Theorem 3, p. 3). So "of order" is true of the worst case over architectures with W parameters and L layers, eq. (2), not of each architecture. The outline's "the count exceeds the sample" is not in this paper; Dziugaite and Roy supply it (VC bounds of 26 to 187 million against 55,000 examples, Table 1, p. 7).

12. **§2, Bartlett, Montanari and Rakhlin's effective dimension is not the soft count.** "Self-induced regularization" is supported as quoted. But their "effective dimension" is a hard index, k* = min{k : r_k(Σ) ≥ bn}, with effective rank r_k(Σ) = Σ_{i>k} λ_i / λ_{k+1} (p. 23, p. 25), not Σ η/(λ+η). The essay should not let the reader think the two are one definition. The join is their eq. (49): the tail acts as a ridge λ = (b/n) Σ_{i>k} λ_i. The paper itself ends by asking "What is the proper mathematical definition of effective dimension?" (p. 52).

13. **§2, an addition rather than a correction.** Wilson's paper contains the soft count: N_eff(A) = Σ_i λ_i/(λ_i+α) (§3.2, p. 6), applied to the Hessian of the loss, and described as "not a generalization bound in itself". The outline's "second survivor" bullet cites Atanasov et al. only; Wilson puts both survivors in one paper and does not join them.

14. **§2, "the count failed, the order survived": in what sense.** Belkin's §3.4 argument is aimed at every bound of the form empirical risk plus capacity term, "independently of the nature of the capacity term": for a predictor that interpolates labels with noise level q, such a bound must exceed q/2 while staying under 1/2 (eq. 5, p. 12). The description-length bound has that form. It is not refuted, but for an interpolator of noisy labels it can only be loose or vacuous (Lotfi 2022 report 100% for shuffled labels, §6, p. 10). The essay should say the order survives as a bound on short hypotheses, not as an account of benign overfitting of noise; that account is §5's.

Could not do: Schapire, Freund, Bartlett and Lee 1998 (three attempts, blocked); Zhang 2005 (three attempts; the third found the author's link, `http://tongzhang-ml.org/papers/nc05-ker.pdf`, which I did not fetch because the limit was reached).

---

#### Zhang, Bengio, Hardt, Recht, Vinyals, 2017 (v2), 1611.03530

Read: whole main text §1–§6 (pp. 1–10), Table 1 (p. 6), Appendix B Table 2 and Appendix C–E (pp. 13–14). Not read: Appendix A.

What it establishes:
- Architectures and data (§2, p. 4): Inception V3 on ImageNet (ILSVRC 2012); a smaller Inception, AlexNet, and MLPs (1x512, 3x512) on CIFAR10.
- Randomizations (§2.1, p. 4): true labels; partially corrupted labels (each label replaced with probability p by a uniform class); random labels; shuffled pixels (one permutation for all images); random pixels (a different permutation per image); Gaussian pixels with matched mean and variance.
- Results, CIFAR10, random labels, no regularization (Table 1, p. 6): train accuracy 100.0 (Inception), 100.0 (Inception w/o BatchNorm), 99.82 (AlexNet), 100.0 (MLP 3x512), 99.34 (MLP 1x512); test accuracy 9.78, 10.12, 9.86, 10.48, 10.61. Parameter counts 1,649,402; 1,649,402; 1,387,786; 1,735,178; 1,209,866.
- Results, CIFAR10, true labels, no augmentation, no weight decay (Table 1, p. 6): test accuracy 85.75 (Inception), 76.07 (AlexNet), 52.39 (MLP 3x512), 50.51 (MLP 1x512).
- Results, ImageNet, random labels (Table 2, p. 13): top-1 train 95.20 with no regularizers, 87.81 with weight decay, 91.18 with dropout and weight decay; top-1 test 0.11, 0.12, 0.09.
- Partial corruption (Figure 1b, 1c, p. 4): networks fit all corruption levels; test error rises steadily to 90% at full corruption; convergence slows by a small factor.
- With weight decay on CIFAR10 random labels (Table 4, p. 14): Inception 100%, MLP 3x512 100%, MLP 1x512 99.21%, AlexNet "Failed to converge".
- Theorem 1 (§4, p. 8; proof pp. 13–14): a depth-2 ReLU network with 2n + d weights can represent any real-valued function on any sample of n points in d dimensions. Corollary 1 (p. 14): for k ≥ 2, depth k, width O(n/k), O(n + d) weights. It is an expressivity statement; nothing is claimed about what training finds.
- §5: for linear models, SGD from zero converges to the minimum ℓ2-norm interpolant, the kernel solution of XXᵀα = y (eq. 3, p. 9). Kernel interpolation without regularization gives 1.2% test error on MNIST, 0.6% with Gabor features, 46% on CIFAR10 with a Gaussian kernel, 17% with a random conv-net (Table 3, p. 14). The minimum-norm heuristic is then rejected as an explanation: the norm rises from about 220 to 390 with preprocessing while the error halves (§5, p. 9).
- On each classical notion (§2.2, p. 5): Rademacher complexity is *expected* to be about 1; VC and fat-shattering "unless we further restrict the network"; uniform stability cannot distinguish true from random labels because it ignores the labels.

Quotations:
- "Deep neural networks easily fit random labels." (§1.1, p. 2)
- "Since our randomization tests suggest that many neural networks fit the training set with random labels perfectly, we expect" (§2.2, p. 5)
- "This is, of course, a trivial upper bound on the Rademacher complexity that does not lead to useful generalization bounds in realistic settings." (§2.2, p. 5)
- "A similar reasoning applies to VC-dimension and its continuous analog fat-shattering dimension, unless we further restrict the network." (§2.2, p. 5)
- "However, it is solely a property of the algorithm, which does not take into account specifics of the data or the distribution of the labels." (§2.2, on uniform stability, p. 5)
- "Explicit regularization may improve generalization performance, but is neither necessary nor by itself sufficient for controlling generalization error." (§1.1, p. 2)
- "although it does not reach the perfect 100% top-1 accuracy, 95.20% accuracy is still very surprising for a million random labels from 1000 categories." (§2.1, p. 5)
- "However, AlexNet with weight decay turned on fails to converge on random labels." (§3, p. 6)
- "Unfortunately, this notion of minimum norm is not predictive of generalization performance." (§5, p. 9)
- "We argue that we have yet to discover a precise formal measure under which these enormous models are simple." (§6, p. 10)

Bears on the outline:
- §1 bullet 4 ("Random labels make the Rademacher complexity about 1"): supported in substance, weakened in status. It is an expectation from experiment, on related binary problems, and the fit is not always exact. See correction 9.
- M2: the three-line derivation is the essay's; Zhang et al. give only the definition (eq. 1, p. 5) and the remark.
- §2 job statement ("the experiment does not touch the rest"): consistent. The paper tests VC dimension, Rademacher complexity and uniform stability; it does not discuss PAC-Bayes or description-length bounds. Its closing sentence asks for a "formal measure under which these enormous models are simple", which is the opening Wilson takes.
- §4 of the outline (kernels) may want §5 of this paper: it already says that interpolating kernel solutions generalize and that minimum norm does not explain it.

Not found or open: no statement that the paper's result refutes the fundamental theorem; no mention of PAC-Bayes in the text read.

#### Wilson, 2025 (v2, ICML), 2503.02113

Read: whole main text §1–§9 (pp. 1–14), Appendix A (p. 19), B, C (p. 20), Table 1 (p. 21), D (p. 21). Formulas checked on pp. 5–6.

What it establishes:
- Position: benign overfitting, double descent and overparametrization are not specific to neural networks and are described by PAC-Bayes and countable-hypothesis bounds; the unifying idea is "soft inductive biases".
- Theorem 3.1, Countable Hypothesis Bound (p. 5; proof as Theorem C.1, p. 20). Assumptions: risk bounded in [a, a+Δ]; countable hypothesis space with a prior P(h) (Theorem C.1 adds: P does not depend on the sample); empirical risk a mean of n independent terms for fixed h. Then with probability at least 1−δ,
  $$R(h) \le \hat R(h) + \Delta\sqrt{\frac{\log\frac{1}{P(h)} + \log\frac{1}{\delta}}{2n}}\qquad\text{(eq. 1, p. 5)}$$
  Proof: Hoeffding for each h, with a deviation t(h) chosen so that the failure probability is P(h)δ (eq. 6, p. 20), then a union bound over h.
- With the prior P(h) = 2^{−K(h|A)}/Z, K prefix-free Kolmogorov complexity given the architecture A, Z ≤ 1 by Kraft:
  $$R(h) \le \hat R(h) + \Delta\sqrt{\frac{K(h|A)\log 2 + \log\frac{1}{\delta}}{2n}}\qquad\text{(eq. 2, p. 5)}$$
  and in practice $\log 1/P(h) \le K(h|A)\log 2 \le C(h)\log 2 + 2\log C(h)$ (eqs. 3–4, p. 5), where C(h) is the bit length of h under a fixed coding, for instance the stored file size.
- How it is used (p. 6): train with any optimizer; measure the training loss; measure the file size of the stored model; substitute. He relates it to the textbook: Ch 7.3 of Shalev-Shwartz and Ben-David.
- Effective dimensionality (§3.2, p. 6): a formula is given,
  $$N_{\mathrm{eff}}(A) = \sum_i \frac{\lambda_i}{\lambda_i + \alpha},$$
  λ_i the eigenvalues of a matrix A, α "a regularization parameter". It is applied to the Hessian of the loss ("the number of parameters determined from the data") and, in the linear example of §6, to the parameter covariance. It is offered as intuition, not as a bound. Experimental α: 1 for the ResNet-18, 10 for the linear model (App. D, p. 21).
- Benign overfitting (§4, pp. 7–8): reproduced with a 150th-order polynomial with order-dependent regularization (Figure 1a–c) and a Gaussian process on CIFAR-10 with altered labels (Figure 1d); the bounds are said to pass the randomization test of Zhang et al.
- Overparametrization (§5, pp. 8–9): more parameters increase flexibility *and* compression bias; flat solutions occupy more volume; cites full-batch training and "guess and check" as evidence that the optimizer's bias is not necessary.
- Double descent (§6, pp. 9–10): dates to Opper et al. 1989; reproduced in a linear random-feature model; the second descent tracks falling effective dimensionality.
- What is distinctive (§8, pp. 10–13): representation learning (§8.1), universal learning and in-context learning (§8.2), mode connectivity (§8.3). Each is qualified as "relatively" distinctive, and representation learning as "not unique to neural networks".
- Concessions: he is not arguing "that deep learning is fully understood" (p. 1); why larger models compress better is "a fascinating open question" (p. 8); why networks learn adaptive bases efficiently is "not entirely clear" (p. 11); the effect of scale on implicit regularization is at "early stages" (p. 10); Kolmogorov complexity cannot separate randomness from structural complexity (p. 14); Rademacher complexity "could be combined with a prior" (p. 7); the fat-shattering dimension "Possibly describes benign overfitting for larger γ" (Table 1, p. 21).

Quotations:
- "understanding deep learning does not require rethinking generalization, and it never did." (§1, p. 1)
- "We present soft inductive biases as a key unifying principle in explaining these phenomena" (abstract, p. 1)
- "We are not aiming to argue that deep learning is fully understood" (§1, p. 1)
- "We can derive informative bounds through a Solomonoff prior" (§3.1, p. 5)
- "This bound is related to the finite hypothesis bound, but includes a prior P (h) and a countable rather than finite hypothesis space" (§3.1, p. 5)
- "Importantly, we can use any prior to evaluate the bound: it need not have generated the true hypothesis for the data, contain the true hypothesis, or even be used by the model that is trained to find some hypothesis" (§3.1, p. 5)
- "Lotfi et al. (2022a) upper bound the classification error of a model with millions of parameters on CIFAR10 at 16.6% with at least 95% probability" (§3.1, p. 6)
- "The effective dimensionality measures the number of relatively large eigenvalues." (§3.2, p. 6)
- "Like Rademacher complexity, the effective dimension is not a generalization bound in itself, but it is an intuitive quantity that can be formally incorporated into generalization bounds" (§3.2, p. 6)
- "We note that while Rademacher complexity in itself does not describe these phenomena, it could be combined with a prior that would lead to informative bounds for expressive model classes." (§3.3, p. 7)
- "PAC-Bayes and the countable hypothesis bounds clearly pass this test" (§4, p. 8)
- "But why do larger models appear to have a stronger compression bias? While this is a fascinating open question, there are some clues and intuitions." (§5.2, p. 8)
- "contrary to conventional wisdom, the implicit regularization of stochastic optimizers is not likely to play a major role in deep learning generalization" (§7, p. 10)
- "we are still in the early stages of understanding precisely how and why scale and other factors influence the implicit regularization in neural networks." (§7, p. 10)
- "Representation learning is largely what sets neural networks apart from other model classes." (§8.1, p. 11)
- "But neural networks are a relatively efficient way to learn adaptive basis functions, especially in high dimensions. It’s not entirely clear why, either." (§8.1, p. 11)
- "Mode connectivity is a surprising phenomenon that is relatively distinct to neural networks" (§8.3, p. 12)
- "SRM is a way to encode a soft inductive bias, but is more narrowly focused, and often differently motivated." (§9, p. 13)
- "It would be particularly exciting to move beyond Kolmogorov complexity as a measure of information content, in order to distinguish between incompressibility due to randomness versus incompressibility due to structural complexity." (§9, p. 14)
- "the more recent non-vacuous bounds are not compression bounds, such as the bounds on billion parameter LLMs in Lotfi et al. (2024b) and Finzi et al. (2025)." (App. A, p. 19)

Bears on the outline:
- §2 "The defence" bullet: supported as quoted (all three phrases are in the paper). "Wilson's bound is the description-length bound with" a Solomonoff prior: supported; small differences from SSBD Theorem 7.7 are the range factor Δ, log(1/δ) in place of ln(2/δ), conditioning on the architecture, and the file-size upper bound that makes it computable.
- §2 "The limit of the defence": **contradicted in part** by Appendix A, which calls "tight neural network bounds are for unrealistic model compressions" a misconception and gives three replies. See correction 1.
- §2 "dominance and the description-length bound are the same weighting by program length": Wilson makes the neighbouring remark himself (Solomonoff induction as "a maximally overparametrized procedure", p. 6), so the essay's remark is not new relative to him, though the pairing with dominance is the essay's.
- §2 "second survivor" bullet: Wilson has the same soft count. See correction 13.
- M1: supported; Appendix C is the Hoeffding plus weighted-union-bound proof M1 describes.
- Internal tension worth knowing: Wilson says recent bounds get tighter with model size and cites Lotfi 2022a, 2024a, 2024b. Lotfi 2022 itself says its bounds "prefer models with a smaller number of parameters" (p. 11). In Lotfi 2024b the tabulated bounds get *worse* with size: LLaMA2 4.28, 4.51, 6.39 bits per dimension for 7B, 13B, 70B (Table 3, p. 11). Only Lotfi 2024a Table 3 and Finzi Figure 2 show improvement with size.
- Wilson's 16.6% CIFAR-10 figure is the data-dependent-prior bound. See correction 7.

Not found or open: no explicit join between the bound of §3.1 and the effective dimensionality of §3.2 beyond "can be formally incorporated"; no statement about distribution-free learning or the fundamental theorem.

#### Nagarajan and Kolter, 2019 (v4), 1902.04742

Read: abstract, §1–§4 (pp. 1–10), Theorem 3.1 on p. 7 from the PDF, Appendix J opening and Corollary J.1.1 (pp. 33–36, statements only). Not read: Appendices A–I proofs.

What it establishes:
- Empirical part (§2, pp. 3–5): for depth-5, width-1024 networks on MNIST trained by SGD with batch size 1 to a fixed margin, distance from initialization grows at least as m^0.4 and the product of spectral norms as m, so the bounds of Neyshabur et al. 2018 and Bartlett et al. 2017 *grow* with the training set size, as Ω(m^0.68) (Figure 1, p. 4), while test error falls as 1/m^0.43.
- Definition 3.3 (p. 6): the tightest algorithm-dependent uniform convergence bound ε_unif-alg(m, δ). Choose a set S_δ of samples of probability at least 1−δ; let H_δ be the set of hypotheses the algorithm outputs on samples in S_δ; ε_unif-alg is the smallest value bounding |L_D(h) − L̂_S(h)| over all h in H_δ and all S in S_δ. This is the precise sense of "even if we take into account the implicit bias": the class is shrunk to exactly the algorithm's outputs on typical samples, and the supremum still ranges over pairs (h from one sample, S another sample).
- Construction 1 (§3.1, p. 7): inputs in K + D dimensions; the first K coordinates are 2·y·u with ‖u‖² = 1/m, the last D are Gaussian noise N(0, (32/D) I); the learner starts at zero and takes one gradient step of learning rate 1 on y·h(x), giving w₁ = 2mu and w₂ = Σᵢ y⁽ⁱ⁾x₂⁽ⁱ⁾.
- Theorem 3.1 (p. 7): for any ε, δ > 0 with δ ≤ 1/4, when D = Ω(max(m ln(m/δ), m ln(1/ε))) and γ ∈ [0, 1], the margin loss L^(γ) satisfies ε_gen(m, δ) ≤ ε while ε_unif-alg(m, δ) ≥ 1 − ε. For all γ ≥ 0, ε_unif-alg(m, δ) ≥ 1 − ε_gen(m, δ).
- Mechanism (p. 7–8): for each training set S there is a "bad" set S′, S with the noise coordinates negated, which has the same distribution as S, and which the classifier learned on S misclassifies completely. The δ-fraction that uniform convergence may discard is common to all hypotheses, so it cannot remove each hypothesis's own bad set.
- Construction 2 (§3.2, pp. 8–9): 1000-dimensional points on two concentric hyperspheres of radius 1 and 1.1; a two-layer ReLU network of width 100k trained by SGD; the bad set is S projected onto the other sphere with labels flipped, and it is found *empirically* to be completely misclassified (Figure 2, p. 9). Construction 3 (App. F, not read): infinite-width exponential-activation network with frozen hidden layer, in closed form.
- Appendix J (pp. 33–36): derandomized PAC-Bayes bounds of two standard types are lower-bounded by the two-sided ε_unif-alg; Corollary J.1.1 (p. 36) gives a constant lower bound in the setting of §3.1.

Quotations:
- "even if we take into account the implicit bias of GD to the fullest extent possible." (abstract, p. 1)
- "More precisely, even if we consider only the set of classifiers output by GD, which have test errors less than some small" (abstract, p. 1)
- "we must add the disclaimer that our results do not preclude the fact that uniform convergence may still work if GD is run with explicit regularization (such as weight decay)." (§1.1, p. 3)
- "Let us take this to the extreme by applying uniform convergence on “the smallest possible class” of hypotheses, namely, only those hypotheses that are picked by A under D, excluding everything else." (§3, p. 5)
- "In other words, even the tightest uniform convergence bound is nearly vacuous despite good generalization." (§3.1, p. 7)
- "which is what existing techniques bound – and our result would not apply for hypothetical one-sided uniform convergence bounds." (Remark 3.1, p. 8)
- "For our argument, we will rely on a classifier trained empirically, in contrast to our linear examples where we rely on an analytically derived expression for the learned classifier." (§3.2, p. 8)
- "we conjecture that in overparameterized deep networks, SGD finds a fit that is simple at a macroscopic level (leading to good generalization) but also has many microscopic fluctuations (hurting uniform convergence)." (§3.2, p. 9)
- "existing works that have achieved strong uniform convergence bounds on modified networks, may have done so by implicitly suppressing" (§3.2, p. 9)
- "we show that existing deterministic PAC-Bayes based bounds are in fact two-sided in that they are lower bounded by" (App. J, p. 33)

Bears on the outline:
- §1 bullet 5 ("The sharper statement"): supported, with the limits in correction 8. The title's own hedge is "may be unable".
- §2 "The limit of the defence": supported for bounds that derandomize a Gaussian PAC-Bayes bound back to the trained network. It does not reach a one-sided countable-hypothesis bound on a discrete (quantized) hypothesis, which is the form Wilson uses; Remark 3.1 leaves one-sided bounds open.
- §5 of the outline may want the decomposition conjecture (simple part plus harmless microscopic part); it is the same picture as BMR's prediction component plus spiky component.

Not found or open: whether the bad-set phenomenon was verified on standard image benchmarks (the paper says other settings are in Appendix G.2, not read).

#### Negrea, Dziugaite, Roy, 2020/2021 (v3), 1912.04265

Read: abstract, §1–§4 (pp. 1–6), statements in §5 and §7 (pp. 7–13). Not read: proofs.

Main idea and results in a paragraph. The paper answers Nagarajan and Kolter. It first restates their failure precisely: because the problem grows with the sample, the right notion is a *structural* Glivenko–Cantelli property for a sequence of problems (Definition 3.1, p. 4). It then proposes to bound the generalization error of the learned predictor ĥ through a *surrogate* Q coupled to it: E[L_D(ĥ) − L_S(ĥ)] splits into the risk difference between ĥ and Q, the generalization error of Q, and the empirical-risk difference (Lemma 4.1, p. 5); if Q lies with high probability in a class with uniform convergence, the middle term is controlled (Proposition 4.2, p. 6). Two worked cases. For overparameterized linear regression, no class containing the minimum-norm interpolant has vanishing two-sided uniform error (Lemma 5.1, p. 7), but the interpolant of the *noise-free* labels is a surrogate whose class is structurally Glivenko–Cantelli under the benign-covariance condition of Bartlett et al. (Lemma 5.3), giving an expected-risk bound of the same form as theirs (Theorem 5.4, p. 8). For a hypercube example distilled from Nagarajan and Kolter, the learned class is not structurally Glivenko–Cantelli (Theorem 7.4, p. 11), but conditioning away the first k_d input bits gives a surrogate class that is (Lemma 7.6), and a bound follows (Theorem 7.7, p. 12) that is non-vacuous in the high-dimensional regime and shows a form of double descent (Figure 2). A first-page note records that an earlier version claimed slightly weaker covariance conditions and was corrected.

Quotations:
- "In this work, we initiate a response to Nagarajan and Kolter (2019) in defense of the utility of uniform convergence for understanding learning algorithms that obtain zero empirical risk." (§1, p. 2)
- "The basic idea is to introduce a surrogate learning algorithm that closely mimics the learning algorithm of interest, yet whose output belongs to a class (the surrogate hypothesis class) for which a uniform and vanishing bound on two-sided generalization error holds." (§1, p. 2)
- "The surrogate in this case is the minimum-norm interpolating solution on the training data with label noise removed." (§1, p. 3)
- "discarding a few bits of information leads to one that does." (§1.1, p. 3)

Bears on the outline:
- §1 bullet 5: weakens "The sharper statement" as a last word. Uniform convergence fails for the predictor and holds for a nearby surrogate.
- §2 "The limit of the defence": gives the "stand-in" a positive reading. A surrogate is exactly a stand-in, and here it is the analysis device, not a defect. The essay could say that the stand-in recurs on both sides of the argument.

Not found or open: no experiments on trained networks.

#### Dziugaite and Roy, 2017, 1703.11008

Read: abstract, §1, §4–§5, §7 (pp. 1–2, 6–9), Table 1 (p. 7). Not read: §2–§3 derivations, §6, appendices.

- Object of the bound: a stochastic neural network, a Gaussian over weights Q = N(w, diag(s)), obtained by *optimizing the PAC-Bayes bound* by gradient descent starting from the SGD solution, with the prior centred at the random initialization. Not the SGD-trained deterministic network.
- Data and models: binary-label MNIST (digits 0–4 against 5–9), 55,000 training images; fully connected ReLU networks with 1 to 3 hidden layers of 600 or 1200 units.
- Headline values (Table 1, p. 7), PAC-Bayes bound on error for six true-label networks: 0.161 (T-600), 0.179 (T-1200), 0.170 (T-300²), 0.186 (T-600²), 0.223 (T-1200²), 0.201 (T-600³); the bounds hold with probability 0.965. Stochastic-network test error 0.032 to 0.035; SGD test error 0.013 to 0.018. Parameters 326k to 2384k; VC-dimension upper bounds 26 to 187 million. Random labels (R-600): the reported quantity is 1.352, vacuous; KL 201,131 against 5,144 for T-600.
- Authors' caveats: the bounds are loose (held-out bounds are near 3%); only binary MNIST and fully connected networks; getting back to deterministic networks is open.

Quotations:
- "Across a variety of network architectures, our PAC-Bayes bounds on the test error are in the range 16–22%." (§1.1, p. 2)
- "These are far from nonvacuous but loose: Chernoff bounds on the test error based on held-out data are consistently around 3%." (§1.1, p. 2; "far from nonvacuous" is the source's wording)
- "While we cannot entirely explain the magnitude of generalization, we can demonstrate nontrivial generalization." (§1.1, p. 2)
- "we then optimize a PAC-Bayes bound on the error rate of stochastic neural network whose weights are random perturbations of the weights learned by SGD." (§4 opening, p. 6)
- "Our experiments look only at fully connected feed forward networks trained on a binary class variant of MNIST." (§7, p. 9)
- "Going from stochastic networks back to deterministic ones may require additional structure." (§7, p. 9)

Bears on the outline: §2 "stochastic networks (Dziugaite and Roy)": supported. §2 "randomized stand-in": supported, and stronger than the outline says, since the stand-in is also re-optimized. §1 "the count exceeds the sample": this paper supplies the numbers.

Not found or open: none for the purpose.

#### Zhou, Veitch, Austern, Adams, Orbanz, 2019 (v3, ICLR), 1804.05862

Read: whole main text §1–§7 (pp. 1–9), Table 1 (p. 7). Not read: appendices.

- Object of the bound: a compressed network. Theorem 4.1 (p. 5) bounds a point mass at the compressed model by its code length: KL(ρ, π_c) ≤ |ĥ|_c log 2 − log m(|ĥ|_c). Theorem 4.3 (p. 6) improves it for a *stochastic* classifier that adds Gaussian noise to the non-zero weights of the pruned, quantized network. The reported numbers use Theorem 4.3 with the Catoni PAC-Bayes bound (Theorem 2.1, p. 3).
- Headline values (Table 1, p. 7), 95% confidence: MNIST, LeNet-5 pruned to 1.5% of weights and 4-bit codebook: error bound < 46%, effective size 6.23 KiB. ImageNet, MobileNet 0.5 with 67% of parameters pruned: top-1 error bound < 96.5%, top-5 < 89%, effective size 350 KiB (original 5.93 MiB). The stochastic ImageNet network has top-1 training accuracy 65%; the pruned model has validation accuracy 60% (§5, p. 7). A direct Occam bound on a published compressed SqueezeNet gives 98.6% (§5, p. 7).
- Authors' caveats: far from tight; AlexNet and VGG-16 out of reach; the purpose is qualitative evidence.

Quotations:
- "In particular, we provide the first non-vacuous generalization guarantees for realistic architectures applied to the ImageNet classification problem." (abstract, p. 1)
- "The above result takes a compression algorithm and outputs a generalization bound on nets compressed by that algorithm." (§1, p. 2)
- "Their purpose is not to quantify the actual generalization error, but rather to give qualitative evidence that the property underpinning the generalization bound is indeed relevant to generalization performance." (§3, p. 4)
- "Non-vacuous bounds for such models are still out of reach when applying our bound with current compression techniques." (§5, p. 7)
- "We consider the stochastic classifier given by adding Gaussian noise to the non-zero weights, with the variance set in each layer so as not to degrade our prediction performance." (§5, p. 7)
- "However, the bounds are far from tight." (§7, p. 9)

Bears on the outline: §2 "ImageNet (Zhou et al.)": supported, but the number is 96.5% top-1; the essay must not suggest more. §2 "compressed or randomized stand-in": supported; here it is both. The paper also notes its simple bound is a weighted union bound, which supports M1's framing.

Not found or open: the text says "a bound on the training error of 46%" for MNIST (p. 7), evidently meaning test error; the table says "Error Bound".

#### Lotfi, Finzi, Kapoor, Potapczynski, Goldblum, Wilson, 2022 (v1, NeurIPS), 2211.13609

Read: abstract, §1–§7 (pp. 1–11), Table 1 (p. 3), Table 2 (p. 8). Not read: appendices.

- Object of the bound: a network trained in a random linear subspace of its parameters (plus FiLM subspaces), with learned quantization and arithmetic coding; point-mass posterior, universal prior P(h) = 2^{−K(h)}/Z; Catoni variant of PAC-Bayes. A compressed network that is *trained as* compressed, not the standard-trained network.
- Headline values (Table 2, p. 8, δ = 0.05), error bound in %, data-independent prior / data-dependent prior: MNIST 11.6 / 1.4; FashionMNIST 32.8 / 10.1; CIFAR-10 58.2 / 16.6; CIFAR-100 94.6 / 44.4; ImageNet 93.5 / 40.9. With transfer learning (data-independent): CIFAR-10 from ImageNet 35.1; MNIST from SVHN 9.0. Prior state of the art listed there: ImageNet 96.5 (Zhou et al.). The running text gives the ImageNet improvement as "to 94.1%" (§5.1, p. 7) against 93.5 in both tables; an internal inconsistency in the source.
- Full-batch against SGD (§6, p. 10): best bounds 11.55% and 11.20% on MNIST with LeNet5 for SGD and full-batch; 74.68% and 75.3% on CIFAR-10 with ResNet-18.
- Random labels (§6, p. 10): bounds are 100% at every subspace dimension.
- Authors' caveats: data-dependent bounds do not explain; the bounds prefer smaller models; the link from compressed to uncompressed models is open; no converse claim.

Quotations:
- "these bounds tend to be uninformative about why deep learning works." (abstract, p. 1)
- "We train in a random linear subspace of the parameters [45] and perform learned quantization." (§1, p. 1)
- "showing that data-dependent PAC-Bayes bounds do not explain generalization any further than the prior alone." (Figure 1 caption, p. 3)
- "we are scratching the surface of explaining generalization." (§7, p. 11)
- "Our compression bounds prefer models with a smaller number of parameters as shown in Appendix H, instead of larger models which actually tend to generalize better." (§7, p. 11)
- "There is also a question of whether uncompressed models can be related and bounded by the performance of the compressed models" (§7, p. 11)
- "while our bounds show that the compressibility of our models implies generalization, we make no claims about the reverse direction." (§7, p. 12)

Bears on the outline: §2 "Lotfi et al. 2022 on earlier bounds being" uninformative: the words the outline quotes are exact. §2 "compressed or randomized stand-in": supported, in the authors' own words about uncompressed models. See corrections 2 and 7.

Not found or open: Appendix H and I (model size, double descent) not read.

#### Lotfi, Finzi, Kuang, Rudner, Goldblum, Wilson, 2024a (ICML), 2312.17173

Read: abstract, §1, §5–§8 (pp. 1–2, 6–9), Tables 1–3 (pp. 6–8). Not read: §3–§4 derivations in detail, appendices.

- Object of the bound: a GPT-2-architecture model *pretrained from scratch* inside the SubLoRA parametrization (LoRA composed with a random linear subspace, eq. 4, p. 6), then quantized and arithmetic-coded. Document-level bound with prediction smoothing for the unbounded loss and a subsampling bound (eq. 3, p. 6). Data: OpenWebText.
- Headline values (Table 1, p. 6), GPT-2 small, SubLoRA: top-1 error bound 96.41%, top-10 77.90%, top-100 58.34%, bits per dimension 12.12; random guess 99.99%, 99.98%, 99.80%, 15.62. The original, uncompressed model: 100%, 100%, 100%, 70.76 (vacuous).
- The price (Table 2, p. 7): validation bits per dimension 10.53 for the SubLoRA model against 4.35 for the original model.
- Larger models (Table 3, p. 8): bits-per-dimension bounds 12.12, 11.96, 11.95, 12.10, 12.01 for 124M, 354M, 458M, 773M, 849M parameters.
- Authors' caveats: bounds require training from scratch in the compressed parametrization; the bounded model writes poor text; larger models had less hyperparameter search.

Quotations:
- "first non-vacuous generalization bounds for pretrained large language models (LLMs)" (abstract, p. 1)
- "Although the original model with the full set of parameters achieves the best validation performance, it leads to vacuous bounds given its large number of parameters." (§6.3, p. 7)
- "Our procedure for computing generalization bounds requires training LLMs from scratch through our SubLoRA parametrization." (§7.2, p. 9)
- "While the vanilla GPT-2 style model produces reasonable sentences, the SubLoRA pretrained model often outputs ungrammatical text." (§7.2, p. 9)

Bears on the outline: §2 "language models (Lotfi et al. 2024a, 2024b; Finzi et al.)": supported for this paper. §2 "stand-in": supported strongly; the bounded model loses more than half its predictive quality in bits per dimension.

Not found or open: none for the purpose.

#### Lotfi, Kuang, Amos, Goldblum, Finzi, Wilson, 2024b (NeurIPS), 2407.18158

Read: abstract, §1, §4.1, §4.3 opening, §6 (pp. 1–3, 5–6, 10–13), Theorem 1 (p. 5), Tables 1–5 (pp. 10–12). Not read: §5 details, appendices, Table 8.

- Object of the bound: (i) GPT-2 small pretrained in Monarch, Kronecker or LoRA parametrizations and quantized; (ii) *publicly available pretrained* GPT-2 and LLaMA models with post-training quantization only (QuIP# 2-bit for the LLaMA2 results), compressed size measured by gzip of the quantized checkpoint.
- Theorem 1 (p. 5), in my words: for a sampled token sequence x₁..x_m, a model h whose per-token negative log-likelihood lies in [a, a+Δᵢ], and any prior P over a discrete hypothesis space that does not depend on the sequence, with probability at least 1−δ the average over i of the expected next-token loss, with the expectation over X_i resampled from the true conditional given the *observed* context x_{<i}, is at most the empirical per-token loss plus Δ̂ √((log 1/P(h) + log 1/δ)/(2m)), where Δ̂² is the mean of Δᵢ² (eq. 2). Proof by Azuma's inequality for martingales. The sample size is the number of tokens, not documents.
- Headline values. Table 3 (p. 11), LLaMA2, 2-bit, Amber dataset: bits per dimension 4.28 (7B), 4.51 (13B), 6.39 (70B), random guess 14.97; top-1 error 47.50%, 47.85%, 58.26%. Table 2 (p. 11), pretrained GPT2 on OpenWebText: 7.61 (124M), 8.50 (355M), 10.47 (774M), random guess 15.62; top-1 error 74.82%, 79.19%, 89.50%. Table 1 (p. 10), compressed pretraining of GPT2 small: Monarch 7.65, against SubLoRA 10.49 under the same token-level bound.
- Authors' caveats: the bound covers training contexts with resampled next tokens only; a gap to validation loss remains; the LLaMA training data are unknown (they say the bound remains valid because the model need not be trained on the evaluated data).

Quotations:
- "Moreover, these bounds are obtained through restrictive compression techniques, bounding compressed models that generate low-quality text." (abstract, on prior work including 2024a, p. 1)
- "This limitation also applies to state-of-the-art generalization bounds for image classification, which heavily alter the training procedure to optimize the bounds [53, 38, 31]" (§1, p. 2)
- "Our work is the first to compute non-vacuous generalization bounds for models compressed only through post-training quantization and without altering the pretraining procedure at all." (§1, p. 2)
- "The bound ensures generalization on contexts seen at training when the next tokens are resampled, but not on data with contexts that are different." (§4.1, p. 5)
- "While there is still have a gap to close between the typical validation BPD and the constraint of our bounds, our bounds are predictive of generalization and provide insights into model behaviour." (§7, p. 13)

Bears on the outline: §2 "Lotfi et al. 2024b on their own earlier bounds": supported, and the criticism extends to the image bounds. §2 "compressed or randomized stand-in": **weakened** for this paper; the stand-in is a 2-bit quantization of the deployed model. The remaining gap is in *what is bounded*. See correction 1.

Not found or open: whether the 2-bit LLaMA2 models "generate high-quality text" is asserted for the quantized GPT2 small model (p. 12) and generally in the abstract; I did not find a measurement for 2-bit LLaMA2-70B in the pages read.

#### Finzi, Kapoor, Granziol, Gu, De Sa, Kolter, Wilson, 2025 (ICLR), 2504.15208

Read: abstract, §1–§2 parts, Theorem 3.4 and its discussion (p. 6), §4 (pp. 6–7), §6–§7 (pp. 9–10). Not read: §3.1–§3.2 proofs, §5, appendices.

- Object of the bound: a label-smoothed, quantized version of the trained model (GPTQ, 4 bits per parameter), with the right-hand side written in terms of the *original* model's empirical risk plus a measured quantization gap. Models: Pythia checkpoints on the Chinchilla compute-optimal frontier, trained on the Pile; δ = 0.01.
- Theorem 3.4 (p. 6), in my words: for the token stream of the dataset (D possibly dependent tokens), vocabulary V, N parameters, a finite grid K ⊂ (0,1), and any b-bit quantization q of h, there is a smoothed quantized model sq whose tokenwise population risk satisfies, with probability 1−δ,
  $$R_{sq} \le \hat R_h + \mathcal{C}\log V + \Sigma\sqrt{\mathcal{C}} + \sqrt{2\mathcal{C}} + (\hat R_q - \hat R_h)\qquad\text{(eq. 4)},\qquad \mathcal{C} = \tfrac{N}{D}\,b\log 2 + \tfrac{1}{D}\log\tfrac{|K|}{\delta},$$
  with Σ bounded by twice the root-mean-square deviation of the per-token loss from its model-conditional expectation. The four terms are labelled random-guess NLL, loss variation, smoothing cost, quantization gap.
- Headline values: there is no table. Figure 2 left (p. 7) plots the bound and the empirical loss against parameters; read off the plot, approximately, the bound falls from about 6.3 to about 4.3 nats per token while the empirical loss falls from about 3.8 to about 2.0 (my reading of the graph, not stated in the text). The text gives a worked example: gap ≈ 1.8 nats per token, empirical risk "around 2", vacuity threshold log V ≈ 11 (p. 6). Loss variation fitted as 0.27 + 8337 N^{−0.54} (p. 7).
- Authors' caveats: the two largest terms do not shrink with scale; the 12B model failed to quantize and was dropped, and the two smallest were interpolated (p. 7); the bound is token-wise only; the argument does not explain why complexity is low or why the Hessian spectrum behaves as it does.

Quotations:
- "However, the required compression (greater than 100 times) is so severe that it cripples model performance." (§2, on Lotfi et al. 2024a, p. 3)
- "is the expected tokenwise risk of the smoothed and quantized version of hypothesis h." (§3.3, p. 6)
- "The quantization error and loss variance contribute a fraction of a nat per token and decrease with scale" (§4, p. 7)
- "it falls short of explaining why the complexity is low." (§7, p. 10)
- "Even more broadly, our generalization bounds constrain only the token-wise generalization gap." (§7, p. 10)

Bears on the outline: §2 "language models (Lotfi et al. 2024a, 2024b; Finzi et al.)": supported for this paper. §2 "they certify without explaining why training lands early in the order": this is the paper that says it. §2 "stand-in": a quantized, smoothed copy.

Not found or open: exact bound values (figure only).

#### Shalev-Shwartz and Ben-David, 2014, uml

Read: chapter 7 §7.1 opening, §7.2, §7.3, §7.6–§7.7 (pp. 83–97, with pp. 86, 87, 90 from the PDF); chapter 8 §8.1, §8.2 opening and §8.2.1, §8.2.4, §8.3, §8.4, §8.5, §8.6 (pp. 100–110, with pp. 102–103 from the PDF); chapter 20 passages on hardness (pp. 276, 282); §10.6 (p. 141).

What it establishes:
- Definition 8.1, "The Computational Complexity of a Learning Algorithm" (pp. 102–103), in full, in my words. Step 1: given f : (0,1)² → ℕ, a learning task (Z, H, ℓ) and an algorithm A, A solves the task in time O(f) if there is a constant c such that for every distribution D over Z and every ε, δ ∈ (0,1), with i.i.d. samples from D: A terminates after at most c·f(ε, δ) operations; A's output h_A can be applied to a new example in at most c·f(ε, δ) operations; and with probability at least 1−δ, L_D(h_A) ≤ min_{h′∈H} L_D(h′) + ε. Step 2: for a sequence of problems (Z_n, H_n, ℓ_n) and g : ℕ × (0,1)² → ℕ, the runtime of A is O(g) if for all n A solves problem n in time O(f_n) with f_n(ε, δ) = g(n, ε, δ). A is *efficient* with respect to the sequence if its runtime is O(p(n, 1/ε, 1/δ)) for a polynomial p. The abstract machine is a Turing machine or a Turing machine over the reals.
- The phrase efficiently PAC learnable is not defined in Definition 8.1. What efficiency requires there: polynomial runtime in n, 1/ε, 1/δ along a chosen sequence of problems; agnostic-PAC correctness for every distribution; and an output hypothesis that can itself be evaluated within the time bound. Efficiency depends on how the problem is broken into a sequence (p. 103).
- Hardness statements and assumptions. Agnostic ERM for axis-aligned rectangles and Boolean conjunctions is NP-hard; "unless P = NP" there is no algorithm polynomial in m and n (§8.2.2–8.2.3, pp. 105–107). Proper learning of 3-term DNF: no polynomial-time proper learner "unless RP = NP" (§8.2.4, p. 107), yet the class is efficiently learnable improperly, as conjunctions over (2n)³ variables (§8.3, pp. 107–108). Cryptographic hardness (§8.4, pp. 108–110): if trapdoor one-way functions exist, the class of their inverses has polynomial sample complexity and no efficient learner; by reduction, small Boolean circuits are not efficiently learnable even in the realizable case (citing Kearns and Vazirani 1994). Neural networks (ch. 20, pp. 276, 282): intersections of n^c halfspaces are not efficiently PAC learnable even improperly, under the assumption that the unique shortest vector problem has no polynomial-time solution (Klivans and Sherstov 2006).
- Theorem 7.4 (p. 86–87). Assumptions: w : ℕ → [0,1] with Σ w(n) ≤ 1; H = ∪ H_n, each H_n with the uniform convergence property; ε_n(m, δ) the smallest gap achievable for H_n with m samples (eq. 7.1). Then for every δ and D, with probability at least 1−δ, simultaneously for all n and h ∈ H_n, |L_D(h) − L_S(h)| ≤ ε_n(m, w(n)·δ); hence
  $$\forall h\in H,\quad L_D(h) \le L_S(h) + \min_{n:\,h\in H_n}\epsilon_n(m, w(n)\cdot\delta)\qquad\text{(eq. 7.3, p. 87)}.$$
  Proof: union bound with δ_n = w(n)δ.
- Structural risk minimization (p. 87): output the h minimizing L_S(h) + ε_{n(h)}(m, w(n(h))·δ), n(h) the first class containing h. Theorem 7.5: with w(n) = 6/(π²n²), every countable union of uniformly convergent classes is nonuniformly learnable by SRM.
- Theorem 7.7 (p. 90). Assumptions: a prefix-free description language d : H → {0,1}*, |h| the length of d(h). For every m, δ > 0 and D, with probability greater than 1−δ,
  $$\forall h\in H,\quad L_D(h) \le L_S(h) + \sqrt{\frac{|h| + \ln(2/\delta)}{2m}}.$$
  Proof: w(h) = 2^{−|h|} (Kraft, Lemma 7.6), Theorem 7.4 with the Hoeffding rate for singleton classes.
- On choosing the weights or the language (§7.2 p. 86, §7.3 p. 89, §7.3.1 p. 91): the weights express prior knowledge or preference; uniform weights for a finite union; any summable scheme otherwise. The language is arbitrary. The bound holds for any choice made independently of the sample; a different language reverses the preference between two hypotheses, and there is "no inherent generalizability difference between hypotheses". The cost of the choice is the log of the index of the class in which the target sits (p. 88–89).
- The book's own bridge to chapter 8 (§7.6, p. 96): MDL over all C++ programs learns nonuniformly, but the search is exhaustive.

Quotations:
- "which can be interpreted as reflecting the value of knowing a good priority order on the hypotheses in H." (§7.2, p. 89)
- "It follows that in this case, the prior knowledge is solely determined by the weight we assign to each hypothesis." (§7.3, p. 89)
- "Indeed, there is no inherent generalizability difference between hypotheses." (§7.3.1, p. 91)
- "Choosing a description language (or, equivalently, some weighting of hypotheses) is a weak form of committing to a hypothesis." (§7.3.1, p. 91)
- "As long as it is done independently of the training sample, our generalization bound holds." (§7.3.1, p. 91)
- "we need to perform an exhaustive search over all C++ programs, which will take forever." (§7.6, p. 96)
- "It follows that hardness of implementing ERM does not imply hardness of learning." (ch. 8 opening, p. 101)
- "To prevent this “cheating,” we shall require that the output of a learning algorithm must be applied to predict the label of a new example in time that does not exceed the runtime of training" (§8.1, p. 102)
- "We say that A is an efficient algorithm with respect to a sequence" (Definition 8.1, p. 103)
- "there is no polynomial time algorithm that properly learns a sequence of 3-term DNF learning problems in which the dimension of the n’th problem is n." (§8.2.4, p. 107)
- "We claim that there can be no efficient learner for this class." (§8.4, p. 109)
- "Valiant (1984) introduced the efficient PAC learning model in which the runtime of the algorithm is required to be polynomial in" (§8.6, p. 110)
- "This hardness result relies on the cryptographic assumption that there is no polynomial time solution to the unique-shortestvector problem." (§20.8, p. 282)

Bears on the outline:
- §2 bullet on chapter 7: the formula for Theorem 7.7 is exact. "These bound the hypothesis found, by its place in an order fixed before the data": supported, and the book's word is "priority order". "They do not care what else the class contains": supported in the sense that only |h| enters; the class must still be countable and the language prefix-free.
- §2 "The turn" ("Both surviving bounds rest on a prior"): supported by §7.3.1.
- §1 last bullet: see correction 10. Also "It is not outdated, and §8 returns to it": the book's own example (MDL over C++ programs "will take forever") is a ready-made link from the description-length bound to the computational half, and from §2 back to §1.
- "That half produced boosting (Schapire 1990)": supported by §10.6 (p. 141: boosting stemmed from a question of Kearns and Valiant 1988 "and solved by Schapire (1990)"); read in the .txt only.
- M1: supported; the book's route is Theorem 7.4 (weighted union bound) plus Hoeffding for singletons.

Not found or open: Blum and Rivest 1992 and Kearns and Valiant 1994 are not cited in the passages searched (a search of the whole .txt for the two author pairs finds only Kearns & Valiant 1988, on p. 141).

#### Belkin, 2021, 2105.14368 (Fit without fear), §3

Read: §3.2–§3.4 (pp. 6–12), §3.6 and the opening of §3.7 (pp. 16–19), reference list entries [4], [12], [16], [18], [28], [66], [82], [98], [101].

What it establishes:
- The classical frame (§3.2, pp. 6–8): Vapnik's uniform law of large numbers plus capacity control; the U-shaped curve (Figure 1).
- The history (§3.3, pp. 8–9): by the 1990s AdaBoost and neural networks were hard to explain; Breiman's 1995 question; boosting did not overfit as complexity grew; the margins theory of [82] (Schapire, Freund, Bartlett, Lee 1998) restricts attention to plausible predictors and yields data-dependent bounds (eq. 3), which led to Rademacher complexity; it "had not been universally accepted", citing [18] (Buja, Mease, Wyner 2007).
- §3.4 (pp. 10–12): all such bounds are "what you see is what you get". Zhang et al. [101] did not rule out data-dependent bounds. Reference [12] is **Belkin, Ma and Mandal, "To understand deep learning we need to understand kernel learning", ICML 2018**. What it showed, as reported here: kernel machines with Laplace and Gaussian kernels that interpolate training data with a fraction q of labels randomized generalize nearly optimally on similarly corrupted test data; the Laplace kernel tracks the Bayes error even at q = 0.8 (Figure 2, p. 11; synthetic two-class and MNIST ten-class). Belkin's argument: a correct and non-trivial bound of the form of eq. 3 would have to lie between q/2 and 1/2 (eq. 5, p. 12), so its constant would have to be tight within a factor 1/q, and the capacity term would have to know the noise level. He then cites Nagarajan and Kolter [66] and Bartlett and Long [4] for proofs.
- §3.7 (p. 19): the "modern" regime was "historically" observed in boosting [82, 98] and random forests; [98] is Wyner et al.

Quotations:
- "Yet, even in the 1990’s it had become clear that successes of Adaboost [28] and neural networks were difficult to explain from the SRM or bias-variance trade-off paradigms." (§3.3, p. 8)
- "In particular, it was observed that increasing complexity of classifiers (capacity of H) in boosting did not necessarily lead to the expected drop of performance due" (§3.3, p. 8; the sentence ends "to over-fitting." on p. 9)
- "Yet, we note that as an explanation for the effectiveness of Adaboost, the margins theory had not been universally accepted" (§3.3, p. 9)
- "Yet, their argument does not fully rule out explanations based on data-dependent bounds such as those in [82] which can produce nontrivial bounds for interpolating predictors if the true Bayes risk is also small." (§3.4, p. 10)
- "A further empirical analysis in [12] made such explanations implausible, if not outright impossible." (§3.4, p. 10)
- "generalizes nearly optimally (approaches the Bayes risk) to the similarly corrupted test data." (§3.4, p. 11)
- "Thus we see that strong generalization performance of classifiers that interpolate noisy data is incompatible with WYSIWYG bounds, independently of the nature of the capacity term." (§3.4, p. 12)
- "the phenomenon that large number of parameters often do not lead to over-fitting has historically been observed in boosting [82, 98] and random forests" (§3.7, p. 19)

Bears on the outline:
- §2 first bullet: the two quotations are exact apart from the leading "Yet,". The Breiman attribution is as Belkin gives it ([16], "Reflections after refereeing papers for nips", 1995). See corrections 4 and 5.
- §2 "the count failed, the order survived": Belkin's §3.4 argument cuts against *any* bound of the form empirical risk plus capacity term for interpolators of noisy data, "independently of the nature of the capacity term". The description-length bound has that form. It is not refuted (it is simply loose or vacuous for a noise-interpolating hypothesis, whose description must encode the noise), but the essay should say in which sense the order "survived": for hypotheses that are short, not for interpolators of noisy labels. This is a weakening the outline does not yet register.

Not found or open: reference [12] itself was not opened; what it showed is taken from Belkin's report and Figure 2.

#### Wyner, Olson, Bleich, Mease, 2017 (v2, JMLR), 1504.07676

Read: abstract, §1, §2.1, end of §2.2, §3 opening and §3.2 passage on "spiked-smooth", §4.1 opening, §6 with Table 1 (pp. 1–9, 12, 24, 35–37). Not read: simulations in §3.3–§5 in detail.

Main results:
- Thesis (abstract, §1): AdaBoost and random forests work for the same reason; both interpolate the training data and both average, producing a "spiked-smooth" classifier. It is put as a conjecture supported by examples, with no theorem and no technical definition of spiked-smooth.
- Against the statistical view (end of §2.2, p. 8): boosting works best with strong learners; exponential loss does not track generalization error; optimization theory does not explain why test error keeps falling at zero training error.
- On margins (§2.1, p. 6): Breiman's arc-gv maximizes the minimum margin and generalizes worse; Gao and Zhou 2013 revive the theory through the margin distribution; the question is called open.
- §4.1 (p. 24): AdaBoost decomposed as a weighted average of interpolating ensembles (Figure 9), in their words "Viewed in this way, AdaBoost is actually a “random” forest of forests." (§6, p. 36).
- Table 1 (p. 36): increase in test error after flipping 5% of training labels, for AdaBoost / random forest / 1-NN: Haberman 0.13 / 0.52 / 1.55; breast cancer 0.20 / 0.39 / 2.29; voting 1.63 / 0.30 / 2.71; Pima 0.56 / 0.45 / 1.75; German 0.29 / 0.68 / 0.68.
- Practical conclusion: boost large trees, without regularization or early stopping.

Quotations:
- "Rather, random forests is a self-averaging, interpolating algorithm which creates what we denote as a “spiked-smooth” classifier, and we view AdaBoost in the same light." (abstract, p. 1)
- "We conjecture that both AdaBoost and random forests succeed because of this mechanism." (abstract, p. 1)
- "We conclude that boosting should be used like random forests: with large decision trees, without regularization or early stopping." (abstract, p. 1)
- "generalization error continues to drop even after interpolation is achieved and maintained." (§1, p. 3)
- "Breiman designed the arc-gv algorithm to maximize the minimum margin in a data set, and he found that this algorithm actually had worse generalization error than AdaBoost." (§2.1, p. 6)
- "While the margin explanation of AdaBoost is certainly intuitive, its role in producing low generalization error is still an area of active research." (§2.1, p. 6)
- "A technical definition of a spiked-smooth decision surface would lead us too far astray." (§3.2, p. 12)

Bears on the outline: §2 "AdaBoost has been read as an interpolating, self-averaging method": supported; "read as" is the right strength. §2 "It did not settle the matter": supported; the paper treats the margin explanation as contested and alive, not refuted. Bartlett, Montanari and Rakhlin cite this paper's "spiked-smooth" for their own decomposition (2103.09177, p. 21), which links §2 to §5.

Not found or open: none.

#### Jiang, Neyshabur, Mobahi, Krishnan, Bengio, 2019, 1912.02178

Read: abstract, §1, §1.1 (pp. 1–2), §4.1–§4.2 (pp. 8–10), conclusion (p. 12), Tables 1–2 from the PDF (pp. 8–9). Not read: §2–§3 method details, §4.3–§4.4, appendices.

Main results:
- Study: more than 10,000 convolutional networks on CIFAR-10 and SVHN, seven hyperparameter types varied, over 40 complexity measures; rank correlation (Kendall τ), a granulated coefficient Ψ, and conditional mutual information with the generalization gap. Models are those reaching training accuracy above 0.99 (Figure 2 caption, p. 7).
- Table 1 (p. 8), overall τ / Ψ: VC-dimension −0.251 / −0.154; number of parameters −0.175 / −0.154; inverse margin 1/γ 0.124 / 0.121; entropy 0.148 / 0.124; cross-entropy 0.149 / 0.147; oracle with noise 0.02: 0.714 / 0.487.
- Table 2 (p. 9), overall τ / Ψ: Frobenius distance from initialization −0.263 / −0.341; spectral bound ("Spectral orig") −0.537 / −0.434; parameter norm 0.073 / 0.052; path norm 0.373 / 0.311; Fisher–Rao 0.078 / 0.154.
- Sharpness-based and PAC-Bayes measures do best (finding 3, p. 2; Table 3, p. 10, not transcribed).

Quotations:
- "Many norm-based measures not only perform poorly, but negatively correlate with generalization specifically when the optimization procedure injects some stochasticity." (§1, p. 2)
- "VC-dimension as well as the number of parameters are negatively correlated with generalization gap" (§4.1, p. 8)
- "These results confirm the general understanding that larger margin, lower cross-entropy and higher entropy would lead to better generalization." (§4.1, p. 8)
- "The most surprising observation here is that the spectral complexity is strongly negatively correlated with generalization, and negatively correlated with changes within every hyperparameter type." (§4.2, p. 9)
- "We confirmed the effectiveness of the PAC-Bayesian bounds through our experiments and corroborate it as a promising direction for cracking the generalization puzzle." (conclusion, p. 12)

Bears on the outline: §2 first bullet: see correction 3. §1: the negative correlation of VC dimension and parameter count with the generalization gap is direct support for "the count failed" (Table 1, p. 8). §2 "the order survived": the PAC-Bayes result supports it empirically.

Not found or open: sign conventions. The tables report correlation of each *measure* with the generalization *gap*; a positive value means the measure predicts the gap in the expected direction. I read a positive value for 1/γ as: smaller margin, larger gap. That matches the authors' sentence.

#### Curth, Jeffares, van der Schaar, 2023 (NeurIPS), 2310.18988

Read: abstract, §1 (pp. 1–2), §4.2–§4.3 (pp. 7–8), §6 conclusion (pp. 9–10). Not read: §2–§3 experiments in detail, appendices.

Main results:
- Part 1 (§2–§3): in the non-deep double descent experiments of Belkin et al. 2019 (trees, boosting, random-Fourier-feature regression) the x-axis mixes two ways of adding parameters (for trees: leaves, then ensemble size; for boosting: rounds, then ensemble size; for regression: principal components, then excess features). Each axis alone gives a convex curve; the second descent sits at the switch between them, not at p = n (Figure 1, p. 2).
- Part 2 (§4): all three methods are smoothers, f̂(x₀) = ŝ(x₀)·y_train. Definition 1 (eq. 2, p. 8), generalized effective number of parameters for inputs indexed by I₀:
  $$p^0_{\hat s} = \frac{n}{|I_0|}\sum_{j\in I_0}\|\hat s(x^0_j)\|^2 .$$
  On training inputs it recovers the classical variance-based count; for k-nearest neighbours it is n/k. Measured on test inputs it does not increase past the switch (Figure 7, p. 8), and test error against it is U-shaped (Figure 9).
- Interpolating models use different effective parameter counts on training and on test inputs; overparametrization cannot improve in-sample prediction error, which the authors offer as a reason double descent was historically absent (p. 2).

Quotations:
- "We demonstrate that the second descent appears exactly (and only) when and where the transition between these underlying axes occurs, and that its location is thus not inherently tied to the interpolation threshold" (abstract, p. 1)
- "we find that their apparent double descent curves do indeed fold back into more traditional convex shapes" (abstract, p. 1)
- "there is implicitly more than one complexity axis along which the parameter count grows." (§1, p. 2)
- "In this work, we intentionally limited ourselves to the study of non-deep double descent." (§6, p. 10)

Bears on the outline: §2 "Boosting with large trees also shows double descent (Belkin et al. 2019)": weakened. See correction 6. §2 "The second survivor: a spectrum." Supported in spirit, by a third, different effective count (a squared norm of smoother weights at test points, not Σ η/(λ+η)). The essay's §5 could use the train/test distinction: at zero ridge the training-point count is n for every linear interpolator (Proposition 3, App. C, seen in the .txt only), so only the test-point count is informative.

Not found or open: no claim about deep networks.

#### Bartlett, Harvey, Liaw, Mehrabian, 2017 (v3; JMLR 2019), 1703.02930

Read: abstract, §1 and §1.1 (pp. 1–5), Theorem 6 from the PDF (p. 4). Not read: proofs (§2–§5).

Main results:
- Theorem 3 (p. 3): there is a universal constant C such that for any W, L with W > CL > C², there *exists* a ReLU network with at most L layers and at most W parameters whose VC-dimension is at least WL log(W/L)/C.
- Theorem 5 (p. 3): a piecewise-linear network with W parameters and L layers that computes x mod 2 within 1/2 on {0, ..., 2^m − 1} needs m = O(L log(W/L)); the bit-extraction technique cannot give a better lower bound.
- Theorem 6 (p. 4): for a network with W parameters, U units, L layers, piecewise-polynomial activations with p+1 pieces of degree at most d, and effective depth $\bar L = \frac{1}{W}\sum_{i=1}^{L} W_i$: for d = 1, VCdim(F) = O(L̄ W log(pU)); for d = 0, O(W log(pU)); in general O(L̄ W log(pU) + L̄ L W log d).
- Theorem 8 (p. 5): VCdim(sgn(F)) = O(WU log((d+1)p)); tight for piecewise-linear.
- Summary (eq. 2, p. 5): for d(W, L) the largest VC-dimension of a piecewise-linear network with W parameters and L layers, c·WL log(W/L) ≤ d(W, L) ≤ C·WL log W.

Quotations:
- "These bounds are tight for almost the entire range of parameters." (abstract, p. 1)
- "which characterizes uniform convergence of misclassification frequencies to probabilities" (§1, on VC-dimension, p. 2)

Bears on the outline: §1 bullet 3: supported as a worst-case statement. See correction 11. The effective depth L̄ (parameters near the input count more, Remark 7, p. 4) is a detail §7 of the outline (width against depth) might use.

Not found or open: nothing on sample sizes of practical networks.

#### Bartlett, Montanari, Rakhlin, 2021, 2103.09177

Read: §1 and §1.1 overview (pp. 3–5), §2.9 (pp. 16–17, in the .txt), §4 opening, end of §4.1, §4.2 through the discussion after Theorem 4.6 (pp. 20–26; pp. 23–24 from the PDF), §7 passages on self-induced regularization and dimension (p. 52). Not read: §2.1–2.8, §3, §4.3, §5, §6.

What it establishes:
- Introduction (p. 3): two surprises of deep learning, tractable optimization and benign overfitting; both lie "outside the realm of uniform convergence".
- §2.9 (pp. 16–17): for a minimum-complexity interpolant, bounds from uniform convergence must be at least a constant unless there is no noise; cites Nagarajan and Kolter and Bartlett and Long.
- Overview of §4 (p. 5): in every case reviewed, the interpolating rule splits as f̂ = f̂₀ + Δ, a simple component that predicts and a spiky component that overfits harmlessly. For sub-Gaussian features, benign overfitting occurs if and only if the high-variance subspace is low-dimensional and the low-variance subspace has high effective dimension and suitably low energy.
- §4.2 (pp. 22–26). Minimum-norm interpolation in linear regression, covariance eigenvalues λ₁ ≥ λ₂ ≥ .... Split the data matrix at index k: XXᵀ = X_{≤k}X_{≤k}ᵀ + X_{>k}X_{>k}ᵀ (eq. 37). If the second part has eigenvalues in [γ/c, cγ] it acts like γ times the identity (eq. 38), and the first k components then solve a ridge problem with penalty γ (eq. 39). Lemma 4.3 (p. 23; independent coordinates of Σ^{-1/2}x): with high probability the eigenvalues of X_{>k}X_{>k}ᵀ lie between (1/c)Σ_{i>k}λᵢ − cλ_{k+1}n and c(Σ_{i>k}λᵢ + λ_{k+1}n).
- Definitions (p. 23): effective rank at index k,
  $$r_k(\Sigma) = \frac{\sum_{i>k}\lambda_i}{\lambda_{k+1}},$$
  and the effective dimension, the smallest k with r_k(Σ) ≥ bn; restated on p. 25 as k = min{l : r_l(Σ) ≥ bn}. The scale of the self-induced regularization is γ = Σ_{i>k}λᵢ.
- Theorem 4.4 (p. 24; from Tsigler and Bartlett): if the condition number of X_{>k}X_{>k}ᵀ is at most κ with probability 1−δ, then with probability 1−2δ the variance is at most of order σ_ξ² κ² log(1/δ) (k/n + n Σ_{i>k}λᵢ² / (Σ_{i>k}λᵢ)²) (eq. 44).
- Discussion (p. 25): upper and lower bounds match up to constants; the bias and variance resemble ridge regression with the coefficient
  $$\lambda = \frac{b}{n}\sum_{i>k}\lambda_i\qquad\text{(eq. 49)},$$
  and λ_k ≥ λ ≥ λ_{k+1}. Overparametrization matters: the tail must decay slowly with d − k ≫ n.
- §7 (p. 52): the mechanism beyond these models is "an outstanding challenge"; the right definition of effective dimension is posed as a question.

Quotations:
- "Benign overfitting appears to contradict accepted statistical wisdom, which insists on a trade-off between the complexity of a model and its fit to the data." (§1, p. 3)
- "an analysis of benign overfitting must make stronger assumptions about the process that generates the data." (§1.1, p. 4)
- "In that case, we see a self-induced regularization: the projection of the data on the low-variance subspace is well-conditioned, just as it would be if a certain level of statistical regularization were imposed" (§1.1, p. 5)
- "Notice that this self-induced regularization is a consequence of the decay of eigenvalues of the covariance matrix, and should not be confused with the implicit regularization" (§1.1, p. 5)
- "there is also a decomposition into a prediction component and an overfitting component, but there is no explicit parameter that trades off bias and variance." (§4.2, p. 22)
- "Self-induced regularization is a statistical property that also depends on the data-generating mechanism." (footnote 4, p. 22)
- "We may call the smallest such index k the effective dimension, for reasons that will be clear in a bit." (§4.2, p. 23)
- "the bias and variance terms are similar to those that arise in ridge regression (16), with the regularization coefficient determined by the self-induced regularization." (§4.2, p. 25)
- "What is the proper mathematical definition of effective dimension?" (§7, p. 52)

Bears on the outline:
- §2 bullet "What the classical spectral theory lacked": the quoted phrase "a self-induced regularization" is supported. "where the unresolved directions supply the regularization themselves" is a fair paraphrase of eqs. 37–39 and 49. The essay should keep the paper's distinction from implicit regularization (footnote 4), since §6 of the outline treats implicit bias separately.
- The condition is missing from the bullet: it happens when the tail has high effective rank, under distributional assumptions (independent coordinates or a small-ball condition, p. 23), and "interpolation is sub-optimal in a fixed dimension" (§7, p. 52).
- Effective dimension: see correction 12.
- §1 "The fundamental theorem is not refuted." Consistent with p. 4, "must make stronger assumptions about the process that generates the data". That sentence could be the essay's [P] support for the [I] claim.

Not found or open: §6 (random features and neural tangent models), where "self-induced regularization" is developed for kernels, was not read.

#### Kearns, 1998, "Efficient noise-tolerant learning from statistical queries" (fetched)

Source: `https://www.cis.upenn.edu/~mkearns/papers/sq-journal.pdf` (author's version dated June 15, 1998), saved as `S/reading_dl/E/kearns/a1.pdf`; text as `S/txt2/kearns98.txt`. The extraction drops the ligatures ffi and fi and the Greek letters, so quotations avoid words that contain them. Page numbers are of this PDF.

Read: §1 (pp. 1–3), §4 definition of the model (pp. 5–7), §7 Theorem 5 and proof (pp. 17–20), opening of §8 (p. 20).

What it establishes:
- The model (§4, pp. 5–6). The examples oracle is replaced by an oracle STAT(f, D). A query is a pair (χ, τ): χ maps a labelled example to {0,1}, τ ∈ [0,1] is the allowed approximation error. The query asks for P_χ = Pr_{x∼D}[χ(x, f(x)) = 1]; the oracle may return any value within τ of P_χ. Definition 3 (Learning from Statistical Queries): a class F is efficiently learnable from statistical queries using H if there is an algorithm and polynomials p, q, r such that for every target f in F over inputs of length n, every distribution D and every 0 < ε ≤ 1, each query's χ is evaluable in time q(1/ε, n, size(f)), 1/τ is at most r(1/ε, n, size(f)), and the algorithm halts in time p(1/ε, n, size(f)) with a hypothesis of error at most ε.
- Theorem 3 (§5): any class efficiently learnable from statistical queries is efficiently learnable with classification noise. (Statement on p. 10, read in the .txt only.)
- Theorem 5 (§7, p. 18): the class of all parity concepts over n Boolean variables is not efficiently learnable from statistical queries. Proof idea: under the uniform distribution and a uniformly random parity target, the answer to any query has variance at most 1/2^{n+2} over the choice of target (p. 19, read from the PDF), so polynomially many queries of inverse-polynomial tolerance are consistent with almost all parities. The result is information-theoretic, with no complexity assumption. Parities are efficiently learnable in Valiant's model by solving linear equations modulo 2.
- §8 (p. 20): the VC dimension of parities is of order n while the number of statistical queries needed is exponential in n.

Quotations:
- "we thus capture the natural notion of learning algorithms that construct a hypothesis based on statistical properties of large samples rather than on the idiosyncrasies of a particular sample." (§1, p. 2)
- "We answer this question negatively in Section 7 by proving that" (§1, p. 3; the sentence continues that parities cannot be learned from statistical queries)
- "Thus, each query is a request for the probability of some event on the distribution generated by" (§4, p. 6)
- "the class of all parity concepts (where each potential target concept is the parity of some unknown subset of the boolean variables" (§7, p. 18)
- "separates the models with no unproven complexity assumptions." (§7, p. 20)
- "and we have shown that the number of statistical queries required is exponential in n." (§8, p. 20)

Bears on the outline: §1 last bullet and §8 of the outline (the computational half): supports a statement that hardness for a restricted learner can be unconditional. It also gives §1 a clean example that sample complexity and query complexity come apart: VC dimension of order n against exponentially many queries (§8, p. 20). The paper says nothing about gradient descent; any link from statistical queries to gradient methods must come from another source.

Not found or open: the exact lower bound on the number of queries (the text says "exponential in n"; the strengthening is attributed to reference [6]).

#### Schapire, Freund, Bartlett, Lee, 1998, "Boosting the margin"

Not retrievable. Three attempts: the Project Euclid PDF link and the DOI link both returned a bot-protection page (HTTP 200, about 1.1 KB of HTML); `https://www.cc.gatech.edu/~isbell/tutorials/boostingmargins.pdf` returned 403. What secondary sources read here say about it: Belkin §3.3 (margins theory, data-dependent bounds, "introduced specifically to address the apparent lack of over-fitting in boosting"); Wyner et al. §2.1, p. 6 (Schapire et al. "proved that AdaBoost’s generalization error decreases as the size of the margins increase"). The figure showing test error falling after zero training error, and the main theorem, remain unread.

#### Zhang, 2005, "Learning Bounds for Kernel Regression Using Effective Data Dimensionality"

Not retrievable within three attempts. The DOI link returned 403; a guessed author-page URL returned 404; the third request, to the author's publication list, succeeded and gives the paper's link as `http://tongzhang-ml.org/papers/nc05-ker.pdf` (Neural Computation 17, pp. 2077–2098). I did not fetch that link, having reached the limit. The definition of effective dimension in this paper remains unread, so the outline's "their contents were not read" stands.


---

## Appendix F. Reader's notes: when the spectrum moves (outline §8)

Sources read from the extracted text in S/txt2 (S/txt for 2012.04030), with theorem statements and formulas checked against the PDF pages named in each block. Quotations are copied from the .txt files and were machine-checked against them (whitespace-normalized; 75 of 75 found). Formulas are given outside quotation marks. "p." is the PDF page unless a journal page is named (Barron).

### Corrections the outline needs

Most important first. The quoted phrase is the outline's.

1. **Barron, "whatever the input dimension $d$".** True of the exponent only. Theorem 1 (p. 933) bounds the integrated squared error by $(2C)^2/n$, where $C$ bounds the first Fourier moment $\int|\omega|_B F(d\omega)$. Barron himself says that $d$ enters through this constant and that it can be exponentially large in $d$, in which case $n$ must be exponentially large (§II, p. 932). The class also narrows with $d$ (a sufficient condition needs derivatives of order above $1+d/2$). Write: "at a rate $1/n$ whose exponent does not depend on $d$; the dimension hides in the constant". The fixed-basis bound is Theorem 6 (p. 942): worst case over the class, $L_2$ distance at least $\kappa\,(C/d)\,n^{-1/d}$, uniform measure on the unit cube; the advantage is for $d\ge3$.
2. **"The kernel changes fast in the first epochs (Fort et al.)"** sits beside a citation of Vyas et al., who argue against exactly this reading (their Hypothesis 5.1 and §5: no early phase followed by a slowdown; the kernel improves at a steady rate on a log-log scale). In Fort et al. "2 to 3 epochs" is the time for basin fate to be fixed (error barrier between children), and the "factor of 3" is in test error of linearized training switched on at 3 to 4 epochs; afterwards the kernel "changes at constant velocity" and keeps improving to 30 to 90 epochs. ResNet20 on CIFAR-10/100. Safe wording: the kernel changes from the first epochs and keeps changing through training.
3. **Mingard et al. as "the nearest evidence".** Their Bayesian posterior is computed with the infinite-width Gaussian process of the network (NNGP), a fixed-kernel object, and networks were chosen wide to be near that limit. The agreement (probabilities "within less than one order of magnitude" for the high-probability functions; no correlation coefficient given) is on labellings of 50 to 100 test points of binarized MNIST-scale data. So it is evidence that SGD on wide networks follows the kernel's posterior, from the near-lazy side. It does not show that training with a moving spectrum descends a prior's order.
4. **Ghorbani et al. as "the modern form of the contrast".** The quoted sentence is the abstract's statement of background. The paper's theorem for networks (Theorem 4) is an approximation result (infimum over N-neuron networks), like Barron's; only the kernel side is a learning result (Theorem 1: with $d_{\mathrm{eff}}^{\ell}$ samples a kernel learns the degree-$\ell$ part and no more). For "training finds them", cite Damian et al. ($n\gtrsim d^2r+dr^p$ against $d^p$, for a one-gradient-step-then-ridge algorithm) or Abbe et al. 2202.08658.
5. **Abbe et al. 2108.04190, "So lower bounds from Kearns's statistical-query model … say what such training cannot learn".** Only when gradients are coarse relative to the batch: Theorem 1c needs $b\rho^2>C\log(Tp/\delta)$. With fine precision, $\rho<1/(8b)$, minibatch SGD equals PAC and goes beyond SQ (Theorem 1a). And "can always simulate" is about a constructed network and initialization that the authors say is unlike practice. For full-batch GD the SQ bound needs $m\rho^2>C(Tp\log(1/\rho)+\log(1/\delta))$ (Theorem 3c).
6. **Barak et al., "networks learn it after about $n^{O(k)}$ steps".** An empirical finding on small instances ($n\le30$, $k\le4$; success in at least 20% of 25 runs). The theorem for a standard MLP (Theorem 4) puts the $n^{k}$ in the batch size, with a special initialization. The SQ lower bound it "nearly matches" is for constant label noise.
7. **Daniely and Malach, "under certain distributions".** The distributions are built from the target: half the mass has all the parity's bits equal. Training is gradient descent on the population loss. The linear-method bound is Theorem 1: loss at least $\frac12-\frac{\sqrt N B}{2^k\sqrt2}$ for embedding dimension N and weight norm B.
8. **"Practice is not lazy."** Keep the restriction to convolutional networks. Geiger et al. find that fully-connected networks on real data do better in the lazy regime. Vyas et al.'s exponent advantage is for two binary image tasks with CNNs, and at a 1000x smaller learning rate it disappears (.204 network against .213 infinite NTK, Appendix B).
9. **"kernels that rescale or adapt (Li and Sompolinsky; Seroussi, Naveh and Ringel)".** Both describe a Bayesian equilibrium (Gibbs posterior, or gradient descent with noise and weight decay), not SGD. Li and Sompolinsky is exact for deep linear networks only, in the limit $N,P\to\infty$ at fixed $P/N$; Seroussi et al. is an approximation without proofs. Rubin et al. (2502.03210) claim rescaling is the special case of adaptation for the mean output of a linear network.
10. **"a mechanism stated directly (Radhakrishnan et al.)".** It is an ansatz of proportionality, $W_i^{\mathsf T}W_i\propto$ average gradient outer product, supported by correlations (median above .85 on 121 tabular tasks) and proved only for stylized training.
11. **Abbe et al. 2202.08658, "characterized only in special cases".** Supported. The case: sparse functions on the hypercube, two-layer mean-field networks, one-pass SGD, O(d) samples; necessary, and sufficient up to a measure-zero set.
12. **M11.** Woodworth et al.'s Theorem 1 is conditional on gradient flow reaching zero training error. The exact regularizer is $Q_\alpha(\beta)=\alpha^2\sum_i q(\beta_i/\alpha^2)$, $q(z)=2-\sqrt{4+z^2}+z\,\mathrm{arcsinh}(z/2)$. Geiger et al.'s scaling variable is $\sqrt h\,\alpha$ with crossover at $\alpha^*\sim h^{-1/2}$.

### Sources

#### Vyas, Bansal and Nakkiran, 2022, 2206.10012

Read: whole paper in the .txt: abstract, §§1–6 (pp. 1–10), appendices A–F (pp. 14–19); PDF pp. 2 and 8 for Figs. 1 and 4.

What it establishes:
- Purely empirical; no theorem. Classification, test error. The learning curve is fitted by a power law and the exponent β ("scaling constant") is compared between a finite network, its empirical NTK at initialization (ENTK) and its infinite-width NTK. The fit actually used is $L(n) = A(1/n+\alpha)^{\beta}$ (Appendix A.2, p. 14), so β is reported as a positive number and larger is better.
- Main setting (Fig. 1(A), §3 p. 5; details Appendix A.4 p. 15): Myrtle CNN, width 64 channels, NTK parametrization, MSE loss with ±1 labels, SGD with momentum 0.9, learning rate 4.0, batch size 200, optimal early stopping, on "CIFAR-5m-bin" (dog against horse from CIFAR-5m, a synthetic CIFAR-10-like set made by a generative model). Exponents: ENTK .185, infinite NTK .213, network .307 (§3, p. 5).
- Widths 16 and 1024: exponents .276 and .279, against .213 for the infinite NTK (§3 "Effect of Width", p. 5; Fig. 2(a)).
- Learning rate 3x higher: .333; 10x lower: .262; infinite NTK .213 (§3, p. 6; Fig. 3(a)). GD instead of SGD .294; no momentum .310; no early stopping .292, with infinite NTK .213, .213, .219 (pp. 6–7; Fig. 3(b)–(d)).
- With a 1000x smaller learning rate (.004) the gap nearly closes: .204 network, .185 ENTK, .213 infinite NTK (Appendix B, p. 16; Fig. 6(a)). The network exponent is then below the infinite NTK's.
- SVHN-parity (5-layer CNN): .28 network, .22 infinite NTK, .19 ENTK (Appendix E, p. 17; Fig. 9(a)).
- Width at fixed sample size: as width grows, the network first improves and then deteriorates towards the infinite NTK (Fig. 2(b), n = 4000; Fig. 2(c), SVHN-parity, widths up to 4096, n = 1000; §3 p. 5).
- After-kernel (ENTK taken at the end of training on m samples): fitted on the same n samples it matches the network (Fig. 4(a)); it keeps improving with m from 500 to 1024k (Fig. 4(b)); a fixed after-kernel has a worse exponent than the network: network .307, ENTK at init .185, K_16k .103, K_64k .097 (§4.1, p. 8). The text says "Figure 4(b)" where it means 4(c), and the caption of Fig. 4(c) says $K_{32k}$ where the text and the figure's legend say $K_{64k}$ (PDF p. 8): slips in the source. In Fig. 4(c) the after-kernels have lower error than the network at small n and a flatter slope, which is why their exponents are below even the ENTK's.
- Time: the test error of the kernel extracted at batch t and fitted to the full training set is about linear in t on a log-log plot through training (64k samples, until train error < 5%, 32 epochs; Fig. 5(a), §5.1 p. 9). The authors say this contradicts the reading of Fort et al. that the kernel changes fast and then slows: they see about 140 batches (≈ 0.5 epoch) where the kernel is nearly constant, then steady improvement.
- Scope stated by the authors: two binary image tasks, convolutional networks, one synthetic task; no claim of generality.

Quotations:
- "we demonstrate realistic settings where finite-width neural networks have significantly better data scaling exponents" (abstract, p. 1)
- ".185 (empirical NTK), .213 (infinite NTK), .307 (neural" (§3, p. 5; the exponents, with "network)" on the next line)
- "Finally, we show that the empirical NTK continues to evolve throughout most" (abstract, p. 1)
- "In this section we will give evidence that suggests, contrary to prior work, that there is no such “phrase transition”." (§5, p. 8)
- "While we do not claim that these phenomena manifest for all possible datasets and architectures" (§1, p. 2; spans a line break in the .txt)
- "This only lasts for around 140 batches" (§5.1, p. 9; continues: ≈ 0.5 epochs)
- "The measured scaling constants are reasonably close by:" (Appendix B, p. 16)

Bears on the outline:
- Supports §8 bullet 1, "Trained networks have better scaling exponents than their kernels", for two binary image tasks with CNNs at practical learning rates. It should be scoped: "in the settings tested". The 1000x-lower learning-rate run (.204 against .213) shows the advantage is not unconditional.
- Weakens §8 bullet 1, "The kernel changes fast in the first epochs (Fort et al.)": this paper argues directly against that reading (Hypothesis 5.1 and §5). The two papers agree that the kernel keeps changing; they disagree on whether there is an early fast phase followed by a slowdown. If both are cited in one sentence, the essay should not present Fort et al.'s finding as uncontested.
- Bears on §8 last bullet (the learned kernel): fitted on the same data, the after-kernel matches the network (Fig. 4(a)), but no kernel fixed after a constant number of samples or constant time reproduces the network's exponent.

Not found or open:
- No confidence intervals on the exponents themselves (error bars are on the test errors; network and ENTK averaged over 4 initializations, Appendix A.4).
- Only Figs. 1 and 4 were inspected in the PDF (pp. 2, 8); the exponents are from the text, and the figures do not print them. Fig. 1(A) spans train sizes of about 500 to 64k.

#### Fort, Dziugaite, Paul, Kharaghani, Roy and Ganguli, 2020, 2010.15110

Read: abstract, introduction, §§1–8 (pp. 1–10), Appendix C.1–C.2 (p. 15), Appendix D with Table 1 (pp. 18–19).

What it establishes:
- Empirical. Measured together through training: error barrier between "children" spawned from a parent at epoch t_s and trained with independent minibatch noise; kernel distance (one minus the normalized trace inner product of two tangent-kernel Gram matrices; §2, p. 5; open the PDF for the formula, the extraction is garbled); kernel velocity (kernel distance over 0.4 epoch); ReLU-pattern distance; function-space distance; and the test error of "data-dependent NTK" training (train the full network to epoch t̃, then train its linearization).
- Main-paper networks: ResNet20 on CIFAR-10 and CIFAR-100, SGD, learning rate 0.1, momentum 0.9, weight decay 1e-4, 160 or 200 epochs (Table 1, p. 19). Appendix: WideResNet-16-4, ResNet20 without batch norm, a 6-layer CNN.
- "2 to 3 epochs" is the time for the chaotic-to-stable transition, defined by the error barrier between children falling to zero, that is, by the final linearly connected basin being fixed. It is not a statement that the kernel stops changing. §4 (p. 6): the error barrier "drops to zero rapidly within 2-3 epochs" (Fig. 6; constant learning rate, 200 epochs). §3 (p. 6) gives "two to five epochs" for the same barrier in Figs. 2–3 panel B. Appendix C.2 (p. 15) says "at around 10 epochs for all networks".
- The kernel: kernel velocity falls together with the error barrier and then stays at "a low non-zero velocity" (§5, p. 7; Fig. 7, ResNet20, CIFAR-10/100).
- Factor of 3: the test error of the data-dependent NTK taken at t̃ = 3 to 4 epochs is at least 3 times lower than that of the NTK at initialization (§6, p. 8; Fig. 8). It is a factor in error of linearized training, not in any norm of the kernel. By t̃ = 30 to 90 epochs (15% to 45% of 200 epochs) the data-dependent NTK matches full training.
- At very low learning rate (0.001 after the spawn), nonlinear training still beats linearized training, but only when the switch happens in the first few epochs (§7, pp. 8–9; Fig. 9).

Quotations:
- "a highly chaotic rapid initial transient that within 2 to 3 epochs determines the final" (abstract, p. 1)
- "training data that enables it to outperform the standard initial NTK by a factor of 3" (abstract, p. 1)
- "significantly better performance (i.e. error drops by at least a factor of 3) compared to the classic NTK" (§6, p. 8)
- "After this rapid chaotic transient, the NTK changes at" (abstract, p. 1; the sentence continues "constant velocity")
- "the NTK evolves very rapidly early on, but continues" (§3, p. 6)
- "While we only present results for ResNet20 trained on CIFAR10 and CIFAR100 in the main" (§1, p. 3)

Bears on the outline:
- Supports §8 bullet 1, "The kernel changes fast in the first epochs", as this paper's reading. Two cautions. (a) "2 to 3 epochs" belongs to basin fate (error barrier), and "3 to 4 epochs" to the factor of 3 in linearized test error; do not attach "2 to 3 epochs" to the kernel. (b) The same paper says the kernel keeps moving at constant nonzero velocity afterwards and keeps improving up to 30 to 90 epochs. And Vyas et al. dispute the fast-then-slow picture.

Not found or open:
- No single number for how much the kernel distance changes in the first epochs was found in the text (the heatmaps of Figs. 2–4 panel D carry it).
- Formula for kernel distance not transcribed; read S/pdf2/2010.15110.pdf p. 5 if it is needed.

#### Barron, 1993, barron93

Read: abstract, §I Introduction, §II Discussion, §III Context and statement of the theorem (journal pp. 930–933; PDF pp. 1–4, read as images), §X Lower bounds with Theorem 6 and its proof (pp. 942–943; PDF pp. 13–14), "Note added in proof" (p. 944; PDF p. 15). Sections IV–IX (proof, extensions, examples) only skimmed in the OCR text.

What it establishes:
- Network: $f_n(x)=\sum_{k=1}^{n} c_k\,\phi(a_k\cdot x+b_k)+c_0$ (eq. (1), p. 930), φ any sigmoidal function (bounded measurable, limits 1 and 0 at ±∞). Number of parameters $(d+2)n+1$.
- Function class in the Introduction's form: $f(x)=\int_{\mathbb R^d} e^{i\omega\cdot x}\tilde f(\omega)\,d\omega$ (eq. (2)) with $C_f=\int_{\mathbb R^d}|\omega|\,|\tilde f(\omega)|\,d\omega$ finite (eq. (3), p. 930), $|\omega|=(\omega\cdot\omega)^{1/2}$. $\Gamma_C$ is the set of f with $C_f\le C$.
- Proposition 1 (p. 930–931): for every f with $C_f$ finite, every n ≥ 1 and every probability measure μ on the ball $B_r=\{|x|\le r\}$, there is an $f_n$ of form (1) with $\int_{B_r}(f(x)-f_n(x))^2\mu(dx)\le c'_f/n$ (eq. (5)), $c'_f=(2rC_f)^2$. Coefficients may be restricted to $\sum|c_k|\le 2rC$, $c_0=f(0)$.
- Theorem 1 (p. 933), general form: B a bounded set containing 0; $\Gamma_{C,B}$ the functions with a representation $f(x)=f(0)+\int(e^{i\omega\cdot x}-1)\tilde F(d\omega)$ on B (eq. (9)) such that $\int|\omega|_B\,F(d\omega)\le C$ (eq. (10)), where $|\omega|_B=\sup_{x\in B}|\omega\cdot x|$ and F is the magnitude of the complex measure $\tilde F$. For every f in $\Gamma_{C,B}$, every sigmoidal φ, every probability measure μ and every n ≥ 1 there is $f_n$ of form (1) with $\int_B (f(x)-f_n(x))^2\mu(dx)\le (2C)^2/n$ (eq. (11)). The "Note added in proof" (p. 944) improves the constant by a factor of two: bound $C_{f,B}^2/n$ (eq. (69)).
- So the rate is on the integrated squared error (not its root): order 1/n. The exponent of n does not depend on d. The constant does: d enters only through C (and r, and the choice of μ).
- Barron says this himself (§II, p. 932): d "can also appear indirectly through the constant"; $C_f$ is a d-dimensional integral and "often it can be exponentially large in d", in which case n must be exponentially large; §IX gives examples where $C_f$ is $O(d^{1/2})$ or $O(d)$. With Lebesgue measure instead of a probability measure the constant picks up the volume of the ball (eq. (6), p. 932).
- The class itself narrows with d: a sufficient condition for $C_f<\infty$ is square-integrable partial derivatives up to order s, the least integer greater than $1+d/2$ (§II, p. 931). So "the same smoothness assumption" asks for more derivatives as d grows.
- It is an existence result. §II (p. 933): no algorithm is known that provably finds the approximant in time polynomial in d; the curse is avoided "in terms of the accuracy of approximation but not in terms of computational complexity".
- Lower bound for fixed bases: Theorem 6 (§X, p. 942). μ uniform on the unit cube $[0,1]^d$, d(f,g) the $L_2(\mu)$ distance (not squared). For every choice of fixed basis functions $h_1,\dots,h_n$: $\sup_{f\in\Gamma_C} d(f,\mathrm{span}(h_1,\dots,h_n))\ \ge\ \kappa\,\frac{C}{d}\left(\frac1n\right)^{1/d}$ (eq. (59)), κ a universal constant not smaller than $1/(8\pi e^{\pi-1})$. Equivalently the Kolmogorov n-width satisfies $W_n\ge\kappa\frac{C}{d}(1/n)^{1/d}$ (eq. (60)). Squared, this is the abstract's $1/n^{2/d}$. It is a worst case over the class and for one particular μ. The basis functions "are not allowed to depend on f".
- Barron states the advantage for d ≥ 3 (§I p. 931, §II p. 931). At d = 2 the two exponents coincide; for d = 1 fixed bases do better: step functions give $(rC_f/n)^2$ (§II, p. 932).
- The network rate cannot be much better either: §II (p. 932) cites [20] for a worst-case lower bound of $(1/n)^{1+2/d}$ for sigmoidal networks on $\Gamma_C$ when d > 1.

Quotations (OCR text; chosen to avoid garbled symbols):
- "is shown that for series expansions with n terms, in which only the parameters of linear combination are adjusted, the integrated" (abstract, p. 930)
- "Now it must be pointed out that the dimension d can also appear indirectly through the" (§II, pp. 931–932; continues: constant $C_f$)
- "is not surprising that often it can be exponentially large in" (§II, p. 932; continues "d.")
- "We have avoided the effects of the curse of dimensionality in terms of the accuracy of approximation but not in terms of computational complexity." (§II, p. 933)
- "not known whether there is a computational algorithm that can be proven to produce accurate estimates in polynomial time as" (§II, p. 933)
- "The function appruximated is assumed to have a bound on the first moment of the magnitude distribution of the Fourier transform." (abstract, p. 930; "appruximated" is an OCR error)

Bears on the outline:
- §8 bullet 2, "to integrated squared error of order $1/n$ in the number of units, whatever the input dimension $d$": true of the exponent only. The bound is $(2C)^2/n$ (or $C^2/n$ after the note in proof), and C may grow exponentially in d; Barron says so. Precise wording: "at a rate $1/n$ whose exponent does not depend on $d$; the dimension enters through the constant, the Fourier moment $C$, which Barron warns can be exponentially large". Also the class with bounded C is itself a stronger condition in higher d.
- "functions with a bounded first Fourier moment": correct, with the technical form above ($\int|\omega||\tilde f(\omega)|d\omega\le C$, on a bounded domain, error under a probability measure).
- The quoted phrases "series expansions with n terms, in which only the parameters of linear combination are adjusted", "cannot be made smaller than order" and "uniformly for functions satisfying the same smoothness" are in the abstract as quoted. The lower bound is Theorem 6, in $L_2$ distance $\kappa (C/d)\, n^{-1/d}$, uniform measure on the cube.
- "A kernel method is of the second kind: its features are fixed." This is the essay's inference, not Barron's. Theorem 6 needs basis functions that do not depend on f. A kernel method's n basis functions $k(x_i,\cdot)$ depend on the sample inputs but not on the labels, so the theorem applies with n the number of samples, for the uniform measure on the cube. Worth one check when drafting; Barron does not discuss kernels.
- "Barron's theorem says that good weights exist. It does not say that training finds them": supported, and Barron says it in nearly these words (p. 933). §VIII gives a greedy one-node-at-a-time construction (Jones's lemma) that keeps the rate, but each step is itself a nonconvex optimization.

Not found or open:
- Sections IV–IX not read closely (proof of Theorem 1, bounded-parameter version Theorem 3, the iterative Theorem 5, the examples).
- The OCR text is unreliable for symbols; all formulas above were read from the PDF page images.

#### Abbe, Kamath, Malach, Sandon and Srebro, 2021, 2108.04190

Read: abstract, §1, §2 (definitions), §3 with Theorems 1a–1d and Corollaries 1–2 (pp. 1–8; pp. 6–7 read in the PDF), §6 Theorems 3a–3d and Corollary 3 (pp. 13–15), §7 Summary and Discussion (p. 15). §§4–5 and appendices not read.

What it establishes:
- Setting: inputs in $\{0,1\}^n$, labels in {0,1}, square loss. bSGD: minibatch SGD on fresh samples (population loss), with gradients clipped entrywise to [−1,1] and rounded to multiples of ρ with error up to 3ρ/4, chosen adversarially (eqs. (1)–(3), p. 4). fbGD: the same on one fixed sample of size m. "$C'\preceq_\delta C$" means every method in C is matched by one in C′ up to additive error δ on every distribution (Definition 1, p. 5).
- Theorem 1a (p. 6): for all b and ρ < 1/(8b), bSGD on some differentiable model simulates any sample-based (PAC) method with m samples, with $T'=O(mn/\delta)$ steps; and on a neural network of polynomial size (with a special five-piece activation, Fig. 1) simulates any polynomial-time PAC algorithm.
- Theorem 1b: PAC always simulates bSGD (trivial direction).
- Theorem 1c (p. 6): there is a constant C such that if $b\rho^2 > C\log(Tp/\delta)$, then an SQ method with $k'=Tp$ queries and tolerance $\tau'=\rho/8$ does as well as any bSGD(T, ρ, b, p, r) method, up to δ. This holds for every differentiable model, so it is the direction that transfers SQ lower bounds to actual gradient training.
- Theorem 1d (p. 6): for every b, bSGD with precision ρ = τ/16 on a constructed model simulates any SQ method with k queries of tolerance τ, with $T'=k\lceil C\log(k/\delta)/(b\tau^2)\rceil$.
- Summary (eqs. (4)–(7), p. 7): bSGD = PAC if ρ < 1/(8b); bSGD ≈ SQ if $\rho>\omega(\sqrt{(\log n)/b})$; gap in between is open.
- Full batch: Theorem 3a, fbGD simulates PAC if ρ < 1/(8m); Theorem 3c, fbGD is no stronger than SQ if $m\rho^2 > C(Tp\log(1/\rho)+\log(1/\delta))$ (p. 14). Corollary 3: with polynomial parameters fbGD = PAC.
- Role of precision: with fine precision relative to batch size (logarithmically many bits suffice), gradient descent on a suitable model can do anything a sample-based algorithm can, including problems outside SQ. With coarse precision relative to batch size it is confined to SQ.
- The authors' own caveat (§7, p. 15): the simulations need a carefully constructed network and initialization; the result does not say that SGD on a given network learns everything in PAC or SQ.

Quotations:
- "We show that SGD and GD can always simulate learning with statistical queries (SQ), but their ability to go beyond that depends on the precision ρ of the gradient" (abstract, p. 1)
- "the power of SGD is equivalent to that of SQ learning." (abstract, p. 1; the condition stated just before is that $b\rho^2$ is large enough)
- "But we do not think that modern deep learning behaves similar to the constructions in our work." (§7, p. 15)
- "network, with an extremely particular initialization, which doesn’t look anything like deep learning in current" (§7, p. 15)
- "A gap still remains, when the mini-batch size is between" (§7, p. 15; the bounds are $1/\rho$ and $\log(n)/\rho^2$)

Bears on the outline:
- §8 computational bullet: the two quoted phrases are in the abstract. The paraphrase "when gradients are imprecise relative to the batch" matches the condition "$b\rho^2$ large" (Theorem 1c). Two things the bullet leaves out. (a) The other half: with fine precision, $b\rho<1/8$, SGD equals PAC and SQ lower bounds do not bind (Theorem 1a). So "lower bounds from Kearns's statistical-query model … say what such training cannot learn" holds only in the coarse-precision or large-batch regime, with $Tp$ queries of tolerance ρ/8. (b) "can always simulate" is a statement about some constructed model, which the authors say is unlike practice. For the essay's use (what training cannot learn), only Theorem 1c and 3c matter, and those do hold for any model.
- For full-batch GD the SQ bound needs m large against $Tp/\rho^2$ (Theorem 3c), a far stronger condition than for minibatch SGD; the authors call it not tight.

Not found or open:
- Proofs (§§4–5, appendices) not read.

#### Barak, Edelman, Goel, Kakade, Malach and Zhang, 2022, 2207.08799

Read: abstract, §1 with contributions and related work, §2 Preliminaries, §3 (the list of settings and "Robust space of positive results"), §4.1–4.2 with Theorems 4–7 (pp. 1–9; pp. 8–9 read in the PDF), §5, §6 Conclusion, Appendix A.1 (the SQ lower bound). Appendices B–D not read.

What it establishes:
- Problem: (n, k)-sparse parity, $y=\prod_{i\in S}x_i$, x uniform on $\{\pm1\}^n$, |S| = k, online SGD with fresh batches (§2, p. 4).
- Empirical Finding 1 (§1.1, p. 2; detail §3, p. 6): for all n ∈ {10, 20, 30}, k ∈ {2, 3, 4}, batch sizes 1 to 1024, three initializations, three losses and fifteen architecture settings (2-layer MLPs of width 10 to 1000, single neurons with special activations, a simplified Transformer, "PolyNets"), SGD reached 100% accuracy in at least 20% of 25 trials for at least one learning rate out of four, within $t_c\le c\,n^{\alpha k}\le 10^5$ steps "for small architecture-dependent constants c, α". For larger n the power-law exponent worsens (Fig. 2 right; §3).
- "nearly matches SQ lower bounds" refers to this empirical scaling $n^{O(k)}$ against the SQ bound for sparse parities: Ω($n^k$) constant-noise queries (§2, p. 4), in the form $T/\tau^2\ge\Omega(n^k)$ for T queries of tolerance τ (Appendix A.1). The match is of the form of the exponent (O(k) against k), on small instances.
- Theorem 4 (p. 8): k ≥ 2 even, n odd with $n=\Omega(k^4\log(nk/\epsilon))$. With a particular (sign-vector, symmetric) initialization and suitable learning-rate and weight-decay schedules, SGD on a ReLU MLP of width $r=\Omega(2^k k\log(k/\epsilon))$ with batch size $B=\Omega(n^k\log(n/\epsilon))$ and hinge loss reaches expected loss ≤ ε in at most $O(k^3r^2n/\epsilon^2)$ iterations. Footnote 9: at this batch size the relevant indices emerge in a single SGD step. So the $n^{O(k)}$ cost is in the batch.
- Theorem 5 (p. 8): for any D-dimensional embedding Ψ with norm ≤ 1 and weight norm ≤ R, if $DR^2<\epsilon^2\binom nk$ then some k-sparse parity has loss > 1 − ε. A low-width NTK cannot fit all sparse parities.
- Theorems 6–7 (p. 9): for an idealized "disjoint-PolyNet" (product of k linear functions on a partition of the inputs; parity with one index per block), gradient flow spends a fraction $1-O((n')^{1-k/2})$ of its time above 49% error (k ≥ 3), and online SGD at any batch size reaches error ε within $\tilde O((n')^{2k-1}\log(1/\epsilon))$ steps with probability 0.99, n′ = n/k.
- Mechanism claimed: not random search; the population gradient has a "Fourier gap" that SGD amplifies while loss and error stay flat.

Quotations:
- "canonical discrete search problem which is statistically easy but computationally hard." (abstract, p. 1)
- "nearly matches SQ lower bounds, despite the apparent lack of a sparse prior." (abstract, p. 1; the subject is learning on small instances after about $n^{O(k)}$ iterations)
- "It is known from SQ lower bounds that with a constant noise level, gradient" (§1.1, p. 2; the sentence continues: descent on any architecture requires at least $n^{\Omega(k)}$ computational steps)
- "It is an open problem to extend our theoretical results to the small-batch setting, as well as to the full range of" (§6, p. 10)

Bears on the outline:
- Supports §8 computational bullet: "statistically easy but computationally hard" and "nearly matches SQ lower bounds" are in the abstract. Scope to add or keep in mind: "after about $n^{O(k)}$ steps" is an empirical finding on small instances (n ≤ 30, k ≤ 4), with success in at least 20% of trials; the theorem for standard MLPs puts the $n^{k}$ cost in the batch size and needs a special initialization. The SQ lower bound holds "with a constant noise level"; noiseless parities are learnable in polynomial time by Gaussian elimination (§2), which is why the precision caveat of Abbe et al. matters.

Not found or open:
- The values of the fitted constants c, α are in Appendix C, not read.

#### Daniely and Malach, 2020, 2002.07400

Read: abstract, §1, §1.1, §2 Problem setting, §3 Main result with Theorems 1 and 2, §4 proof of Theorem 1, proof sketch of Theorem 2 (pp. 1–4; pp. 2–4 read in the PDF).

What it establishes:
- Inputs $x\in\{\pm1/\sqrt n\}^n$, labels ±1, hinge loss. Target: parity $f_A$ of the k bits in A, k odd.
- Distributions assumed (§2, p. 2): $D_A$ is an even mixture of the uniform distribution and a distribution uniform on the bits outside A whose bits in A are all +1 or all −1, each with probability 1/2. The family is $F=\{D_A: |A|=k\}$. So the input distribution depends on the target set A; it is not the uniform distribution.
- Theorem 1 (p. 3): for any fixed embedding $\Psi:X\to[-1,1]^N$ and linear class with weight norm ≤ B, if k ≤ n/16 there is a $D_A\in F$ with $L_{D_A}(H^B_\Psi)\ge \frac12-\frac{\sqrt N B}{2^k\sqrt2}$. So a linear method over fixed features needs $\sqrt N B$ of order $2^k$: exponential in k in dimension or norm.
- Theorem 2 (p. 3): depth-two network with 2q ReLU6 units, a symmetric initialization, weight regularization, gradient descent on the population loss for T iterations with a specified schedule ($\eta_1=1$, $\lambda_1=1/2$, then $\eta_t=k^2/(T\sqrt q)$, $\lambda_t\le k/n$). If n ≥ Ω(1), $7\le k\le O(n^{1/10})$ and $q\ge\Omega(k^7\log(k/\delta))$, then with probability ≥ 1 − δ some iterate t ≤ T has $P[g^{(t)}(x)\ne f_A(x)]\le L_{D_A}(g^{(t)})\le O\!\left(\frac{k^{10}}{q}+\frac{k^{8}}{\sqrt q}+\frac{qk}{\sqrt n}+\frac{k^2\sqrt q}{T}\right)$.
- Mechanism (proof sketch, p. 4): after the first gradient step the first-layer weights correlate with the bits in A, because under the non-uniform component those bits correlate with the label.

Quotations:
- "We show that under certain distributions, sparse parities are learnable via gradient decent on depth-two network." (abstract, p. 1; spans a line break)
- "distributions, these parities cannot be learned efficiently by linear methods." (abstract, p. 1)
- "of a fixed embedding, unless the embedding dimension or the norm of the weights is exponential:" (§3, p. 3)

Bears on the outline:
- Supports §8 computational bullet as quoted. Two facts to keep straight. The "certain distributions" are built from the target (half the mass has all relevant bits equal), which is what makes the problem easy for a network; this does not contradict the SQ hardness of parity under the uniform distribution. And the training is gradient descent on the population loss, with a special initialization and a prescribed schedule.

Not found or open:
- Full proof of Theorem 2 (§5 and appendix) not read.

#### Abbe, Boix-Adserà and Misiakiewicz, 2022, 2202.08658

Read: abstract, §1, §1.1 (Definitions 1–2, summary of results), §2 (Definitions 3–4, assumptions A0–A3), §3 (Theorems 6–7), §4 (Theorems 9–10), §5 (Proposition 12 and the separation) in the .txt, pp. 1–12. Appendices not read.

What it establishes:
- Setting: target $f_*(x)=h_*(x_I)$ on $\{\pm1\}^d$ depending on P unknown coordinates; two-layer network in the mean-field scaling; one-pass batch SGD (fresh samples); squared error.
- Merged-staircase property (Definitions 1–2, p. 3): the sets S with non-zero Fourier coefficient of $h_*$ can be ordered $S_1,\dots,S_m$ so that $|S_i\setminus\cup_{i'<i}S_{i'}|\le 1$ for each i. Each monomial adds at most one new coordinate. Example with the property: $z_1+z_1z_2+z_1z_2z_3$. Without: $z_1z_2z_3$.
- "Strongly O(d)-SGD-learnable" (Definition 4, p. 7): for fixed P and $h_*$, with n ≥ C·d samples, width N large, and hyperparameters satisfying regularity conditions A0–A3, batch SGD reaches test error ε with probability ≥ 9/10 for every choice of the hidden coordinates.
- Theorem 6 (p. 9): equivalence of strong O(d)-learnability with a dimension-free mean-field dynamics reaching risk below ε.
- Theorem 7 (p. 9), necessity: if $h_*$ lacks the property, the dimension-free dynamics has risk bounded below by some c > 0, so $h_*$ is not strongly O(d)-SGD-learnable.
- Theorem 9 (p. 10), near sufficiency: for any merged-staircase set structure, $h_*$ is strongly O(d)-SGD-learnable for almost every choice of the non-zero Fourier coefficients, with activation $(1+x)^L$, $L=2^{8P}$. Degenerate symmetric examples exist ($z_1+z_2+z_1z_3+z_2z_4$) that have the property and are not learnable.
- Theorem 10 (p. 11): vanilla staircases $\alpha_1z_1+\alpha_2z_1z_2+\dots+\alpha_Pz_1\cdots z_P$ are learnable without the genericity proviso, for activations with non-zero derivatives at 0 up to order P.
- Linear methods (§5, Proposition 12, p. 12): a degree-k target needs $\Omega(d^k)$ samples or features; for P growing slowly with d the staircase needs $d^{\omega_d(1)}$, against $d^{O(1)}$ for the network.

Quotations:
- "but regular networks— no tight characterization has yet been achieved, despite significant developments." (abstract, p. 1)
- "that is both necessary and nearly sufficient for learning in this setting. We further show that" (abstract, p. 1)
- "sequentially such that the supports of the monomials grow by at" (§1.1, p. 4; the next word in the .txt is a stray "Q" before "most one at a time")
- "(1) SGD on two-layer neural networks outperforms linear methods almost surely on non-linear" (§5, p. 12)

Bears on the outline:
- Supports §8 computational bullet, "which functions are learnable is characterized only in special cases". The special case is narrow and worth naming in a clause: sparse functions on the hypercube, two-layer mean-field networks, one-pass SGD, sample budget linear in d, and a condition that is necessary and sufficient only up to a measure-zero set. A pure sparse parity ($z_1z_2z_3$) fails the property: it is not learnable at O(d) samples in this regime, consistent with the $n^{O(k)}$ of Barak et al.

Not found or open:
- Theorem 5 (the dimension-free approximation) and the discrete-time versions (Appendix C) not read.

#### Geiger, Spigler, Jacot and Wyart, 2019 (v4 2020), 1906.08034

Read: abstract, §1, §1.1 contributions (p. 3 read in the PDF), §1.2, §2 (setup), opening of §3, opening of §7, §8 conclusion. The scaling arguments (§§5–6) and appendices not read.

What it establishes:
- Empirical, with scaling arguments. Model trained: $F(w,x)\equiv\alpha\,[f(w,x)-f(w_0,x)]$ (eq. (6), p. 3), f a deep network of width h in NTK parametrization, loss divided by $\alpha^2$ (eq. (7), p. 4), gradient flow. α = O(1) is the NTK setting; $\alpha=O(h^{-1/2})$ is the mean-field setting.
- Scaling variable: $\sqrt h\,\alpha$. Curves of test error against $\sqrt h\alpha$ collapse across widths (Fig. 3(d), §3 p. 6). The boundary between the regimes is at $\alpha^*=O(h^{-1/2})$. Lazy training: $\sqrt h\alpha$ large (the limiting curve is reached for $\sqrt h\alpha\ge10^3$ in Fig. 3(b)); it coincides with training with the kernel frozen at initialization. Feature training: $\sqrt h\alpha$ small; the kernel evolves.
- Which regime does better depends on architecture and data: fully-connected networks do better lazy; a CNN on CIFAR10 does better in feature training (§1.1 (ii), p. 3; §7, p. 12, for training sets of size $10^4$).
- In both regimes the fluctuation of the output with initialization decays as $\delta F=O(h^{-1/2})$ (§1.1 (iii)).
- In feature training there is a time $t_1\sim\sqrt h\,\alpha$ before which dynamics are linear; at $t\sim t_1$ the output has grown by a factor $\sqrt h$ and the kernel change becomes significant; finally $\|\Delta\Theta\|\sim(\sqrt h\alpha)^{-a}$ with a < 2 and a → 2 with depth, for ReLU and Softplus (§1.1 (iv), p. 3).
- Data and architectures: Fashion-MNIST with fully-connected Softplus networks in the main text; MNIST, EMNIST, CIFAR10 and CNNs in §7 (abstract; §1.1).

Quotations:
- "We find that fully-connected architectures generally perform better in the lazy-training regime, while convolutional" (§1.1, p. 3; spans a line break; the .txt reads "We find" at the end of one line and "that fully-connected" at the start of the next)
- "It gives a different view, since for real data we find that for fully-connected networks lazy training tends to outperform feature learning." (§1.2, p. 4)
- "plane the boundary between the two regimes" (§3, p. 6; the sentence begins "The curves collapse, supporting that in the" $(\alpha,h)$ plane, and ends with the scale $\alpha^*=O(h^{-1/2})$)

Bears on the outline:
- Supports M11 ("the scaling argument"): the variable is $\sqrt h\alpha$ and the crossover is at $\alpha^*\sim h^{-1/2}$.
- Weakens §8 bullet 1, "Practice is not lazy", if read as "lazy is worse". Geiger et al. find the opposite for fully-connected networks on real data. The outline's quotation is restricted to convolutional networks, which this paper agrees with (CNN on CIFAR10). Keep the restriction to convolutional networks in the essay sentence.

Not found or open:
- The scaling arguments themselves (§§5–6) not read; M11 will need them from the paper.

#### Woodworth, Gunasekar, Lee, Moroshko, Savarese, Golan, Soudry and Srebro, 2020, 2002.09277

Read: abstract, §1, §2, §3, §4 through Theorem 1 (general case) (pp. 1–5; pp. 3–5 read in the PDF). §§5–7 not read.

What it establishes:
- Scaling variable: the scale α of the initialization, $w(0)=\alpha w_0$, for a D-homogeneous model, under gradient flow on squared loss. α → ∞ gives the kernel regime (after Chizat et al.); α → 0 gives the "rich limit". For homogeneous models scaling the initialization is equivalent to scaling the output (footnote 1, p. 3).
- Model (eq. (3), p. 3): $f(w,x)=\sum_{i=1}^d (w_{+,i}^2-w_{-,i}^2)\,x_i=\langle\beta_w,x\rangle$, $\beta_w=w_+^2-w_-^2$, a "diagonal" linear network with 2d units, initialized at $w_+(0)=w_-(0)=\alpha w_0$ so the initial output is zero. Underdetermined case N ≪ d.
- Theorem 1, special case $w_0=\mathbf 1$ (p. 4): for any 0 < α < ∞, if the gradient-flow limit $\beta^\infty_{\alpha,1}$ fits the data, $X\beta^\infty_{\alpha,1}=y$, then $\beta^\infty_{\alpha,1}=\arg\min_\beta Q_\alpha(\beta)\ \text{s.t.}\ X\beta=y$ (eq. (4)), with $Q_\alpha(\beta)=\alpha^2\sum_{i=1}^d q\!\left(\beta_i/\alpha^2\right)$ and $q(z)=\int_0^z\operatorname{arcsinh}(u/2)\,du=2-\sqrt{4+z^2}+z\operatorname{arcsinh}(z/2)$.
- General case (eq. (5), p. 5): for $w_0$ with no zero entries, $Q_{\alpha,w_0}(\beta)=\sum_i\alpha^2w_{0,i}^2\,q\!\left(\beta_i/(\alpha^2w_{0,i}^2)\right)$.
- Limits (p. 5): as α → ∞, $q(z)=\Theta(z^2)$ near 0 and $Q_\alpha(\beta)\propto\sum_i\beta_i^2$: the minimum $\ell_2$-norm (kernel) solution. As α → 0, $q(z)=\Theta(|z|\log|z|)$ and $Q_\alpha/\log(1/\alpha^2)=\|\beta\|_1+O(1/\log(1/\alpha^2))$: the minimum $\ell_1$-norm solution. The tangent kernel at initialization is $8\alpha^2\langle x,x'\rangle$ (p. 4).
- Theorem 2 (p. 5), how small or large α must be: $\alpha\le\min\{(2(1+\epsilon)\|\beta^*_{\ell_1}\|_1)^{-\frac{2+\epsilon}{2\epsilon}},\ \exp(-d/(\epsilon\|\beta^*_{\ell_1}\|_1))\}$ implies $\|\beta^\infty_{\alpha,1}\|_1\le(1+\epsilon)\|\beta^*_{\ell_1}\|_1$; $\alpha\ge\sqrt{2(1+\epsilon)(1+2/\epsilon)\|\beta^*_{\ell_2}\|_2}$ implies $\|\beta^\infty_{\alpha,1}\|_2^2\le(1+\epsilon)\|\beta^*_{\ell_2}\|_2^2$. Polynomially large α reaches the kernel regime; exponentially small α is needed for the rich limit.
- Sparse regression example (p. 5): in the rich limit $N=\Omega(r^*\log d)$ samples suffice for an $r^*$-sparse target; the kernel solution needs $N=\Omega(d)$.
- Abstract and §1: depth hastens the transition (§5); width matters in matrix factorization (§6); similar behaviour for deep ReLU networks (§7). Not read.

Quotations:
- "the scale of the initialization controls the transition between the “kernel” (aka lazy) and “rich” (aka active) regimes and affects generalization properties in multilayer homogeneous models." (abstract, p. 1; spans line breaks)
- "bias is not an RKHS norm for any choice of kernel." (§4, p. 4; said of the $\ell_1$ bias of the rich limit)
- "This suggests an explanation for the difficulty of empirically demonstrating rich limit behavior in matrix factorization problems" (§4, p. 5; "this" is that exponentially small α is needed for the $\ell_1$ limit)
- "Thus, there seems to be a tension between generalization and optimization: a smaller α might improve" (§4, p. 5)

Bears on the outline:
- Supports M11 ("a diagonal linear network") with an exact statement: Theorem 1 and the function q above. The theorem is conditional on gradient flow reaching zero training error; it does not prove convergence.
- Supports §8's picture of two regimes joined by one parameter. Note for §8 bullet 3, "the scaling of the network is another [measure of distance from the kernel limit]": here the variable is initialization scale, and in Geiger et al. it is output scale times $\sqrt h$; these agree for homogeneous models (footnote 1).

Not found or open:
- §5 (depth D), §6 (matrix factorization and width), §7 (experiments) not read.

#### Ghorbani, Mei, Misiakiewicz and Montanari, 2020 (v2 2021), 2006.13409

Read: abstract, §2.1–2.4 with Theorems 1–4 (pp. 6–10, read in the PDF), first two paragraphs of §3 (p. 10). §1, §4 and appendices not read.

What it establishes:
- Spiked covariates model (§2.1, p. 6): $x=Uz_0+U^\perp z_1$, with $z_0$ uniform on a sphere of radius $r\sqrt{d_0}$ in a signal subspace of dimension $d_0=d^{\eta}$, $z_1$ uniform on a sphere of radius $\sqrt{d-d_0}$, covariate signal-to-noise ratio $r=d^{\kappa/2}$. Target $f_*(x)=\varphi(U^{\mathsf T}x)$ depends only on the signal subspace; labels have Gaussian noise of variance $\tau^2$.
- Theorem 1 (p. 7), kernel ridge regression with any rotationally invariant kernel $h(\langle x_1,x_2\rangle/d)$ (this covers NTKs of fully-connected networks): define $d_{\mathrm{eff}}=\max\{d_0,d/r^2\}=d^{\max(1-\kappa,\eta)}$. If $\omega_d(d_{\mathrm{eff}}^{\ell}\log d_{\mathrm{eff}})\le n\le d_{\mathrm{eff}}^{\ell+1-\delta}$, then for any $\lambda=O_d(1)$, $|R_{\mathrm{KRR}}(f_*;\lambda)-\|P_{>\ell}f_*\|_{L^2}^2|\le o_{d,P}(1)\,(\|f_*\|_{L^2}^2+\tau^2)$ (eq. (5)). In words: with about $d_{\mathrm{eff}}^{\ell}$ samples the kernel learns exactly the degree-ℓ polynomial part of the target and nothing more. For nearly isotropic covariates (κ → 0) $d_{\mathrm{eff}}\approx d$.
- Theorems 2 and 3 (p. 8), approximation error at n = ∞ with N random first-layer weights: random features with $d_{\mathrm{eff}}^{\ell+\delta}\le N\le d_{\mathrm{eff}}^{\ell+1-\delta}$ fit the degree-ℓ part (eq. (7)); the neural-tangent model fits the degree-(ℓ+1) part (eq. (8)).
- Theorem 4 (pp. 9–10), neural networks: this is an approximation result for the class of N-neuron two-layer networks, $R_{\mathrm{NN},N}(f_*)=\inf_{\hat f\in\mathcal F^N_{\mathrm{NN}}}E[(f_*(x)-\hat f(x))^2]$ (eq. (9)). If $d_0^{\ell+\delta}\le N\le d_0^{\ell+1-\delta}$ then $R_{\mathrm{NN},N}(f_*)\le(1+o_d(1))\,\|P_{>\ell+1}f_*\|_{L^2}^2$ (eq. (10)), independently of κ. The network needs widths set by the signal dimension $d_0$ where the fixed-feature models need widths set by $d_{\mathrm{eff}}$. Separation when κ < 1 − η.
- So the comparison proved is: sample complexity of kernels ($d_{\mathrm{eff}}^{\ell}$ for degree ℓ) against approximation power of networks ($d_0^{\ell}$ neurons for degree ℓ+1). No theorem here bounds the sample complexity of a trained network. That side is numerical: Fig. 3 compares the test error of a trained NN (N = 4096) with NT-kernel regression on synthetic data, and the authors note that the NN's error also deteriorates as κ shrinks.
- Experiments: synthetic, d = 1024, $d_0$ = 16, degree-4 target, n = $2^{20}$ (§3, p. 10); FMNIST and CIFAR-10 with added high-frequency noise (not read in detail).

Quotations:
- "covariates are nearly isotropic, RKHS methods suffer from the curse of dimensionality, while NNs can overcome it by learning the best low-dimensional representation." (abstract, p. 1; spans a line break)
- "this curse of dimensionality becomes milder if the covariates display the same low-dimensional structure as the target function, and we precisely characterize this tradeoff." (abstract, p. 1)
- "so rapidly: this behavior deserves further investigation." (§3, p. 10; said of the NN error also deteriorating as κ gets smaller)
- "Consider the approximation error for NNs" (§2.4, p. 9)

Bears on the outline:
- §8 bullet 2, "The modern form of the contrast is Ghorbani et al.'s": the quotation is in the abstract, but there it summarizes what was known ("If covariates are nearly isotropic … "); the paper's new claim is the next sentence, that the curse "becomes milder" when covariates share the target's low-dimensional structure. And the network half is proved only as approximation (Theorem 4), so it is the same kind of statement as Barron's: good weights exist. That fits the bullet's next sentence ("It does not say that training finds them") but the essay should not cite this paper for networks learning the representation by training. For that, Damian et al. and Abbe et al. (2202.08658) are the sources.
- Useful addition for §8: the kernel result is sharp and quantitative (degree ℓ at $n\approx d_{\mathrm{eff}}^{\ell}$), which is the "what n samples can resolve" of §5 in a high-dimensional form.

Not found or open:
- §1 and §4 not read; the image experiments not read.

#### Damian, Lee and Soltanolkotabi, 2022, 2206.15144

Read: abstract, §2 Setup (data, assumptions, network), §3 Main results with Algorithm 1 and Theorems 1 and 2 (pp. 1–6; pp. 5–6 read in the PDF). Theorem 3 (transfer), proofs and experiments not read.

What it establishes:
- Function class: $x\sim N(0,I_d)$; $f^\star$ a degree-p polynomial, normalized, depending on r directions, $f^\star(x)=g(\langle x,u_1\rangle,\dots,\langle x,u_r\rangle)$ (Assumption 1), whose expected Hessian $H=E[\nabla^2f^\star(x)]$ has rank exactly r (Assumption 2). Labels with ±ς noise.
- Algorithm 1 (p. 5) is a stylized gradient method on a two-layer ReLU network of width m with symmetric initialization: subtract the best constant and linear fit from the labels; take one gradient step with weight decay on the first layer W; re-draw the biases; then train only the second layer a by gradient descent with weight decay (ridge regression on the learned features).
- Theorem 1 (p. 5): with $\eta_1=\tilde O(\sqrt d)$, $\lambda_1=\eta_1^{-1}$, $n\ge\tilde\Omega(d^2\kappa^2r)$ and $d\ge\tilde\Omega(\kappa r^{3/2})$, for suitable λ and small η, with probability at least 0.99 the excess population $L^1$ loss satisfies $E_{x,y}|f_{\theta^{(T)}}(x)-y|-\varsigma\le\tilde O\!\left(\sqrt{\frac{dr^p\kappa^{2p}}{n}}+\sqrt{\frac{r^p\kappa^{2p}}{m}}+\frac1{n^{1/4}}\right)$. Here κ is the normalized condition number of H.
- Sample complexity compared (p. 6 and abstract): $n\gtrsim d^2r+dr^p$ for the network with width $m\gtrsim r^p$, against $n\gtrsim d^p$ for kernel methods on degree-p polynomials (stated as known). With fresh data after the first step, $d^2r+r^p$ (Theorem 3).
- Theorem 2 (p. 6), lower bound without Assumption 2: there is a class of degree-p polynomials of one relevant direction such that any correlational statistical query learner with q queries needs tolerance $\tau\le\log^{p/4}(qd)/d^{p/4}$. With the heuristic $\tau\approx1/\sqrt n$ this gives $n\gtrsim d^{p/2}$ for gradient descent; the authors call this step heuristic.

Quotations:
- "we explain this gap by demonstrating that there is a large class of functions which cannot be efficiently learned by kernel methods but can be easily learned with gradient descent" (abstract, p. 1)
- "We emphasize that this is only a heuristic argument as concentration errors are random rather than adversarial." (§3, p. 6)
- "Without the non-degeneracy, there is" (§1, p. 3; the sentence continues with the single-direction family and the $d^{p/2}$ bound)

Bears on the outline:
- Not cited in §8 by name; it is the natural source for the claim that training (not only existence) beats kernels for low-dimensional targets: $d^2r+dr^p$ against $d^p$. The caveat is the algorithm: one gradient step on the first layer, then ridge regression on the second. It is not standard end-to-end training.
- Its Theorem 2 is another instance of §8's computational bullet: a statistical-query lower bound limiting gradient methods.

Not found or open:
- Theorem 3 and the proof (§5) not read.

#### Ba, Erdogdu, Suzuki, Wang, Wu and Yang, 2022, 2205.01445

Read: abstract, §1.1 contributions, part of §1.2, §2.2 Assumption 1, Proposition 1 with eq. (2.4), §4.1–4.3 with Theorems 5, 7, 11, Fact 6, Lemma 10, Corollary 12 (pp. 1–5, 8–11; p. 11 read in the PDF), start of §5. §3 (the rank-one structure of the first step) read only in the abstract and contributions.

What it establishes:
- Setting (Assumption 1, p. 4): two-layer network $f(x)=\frac1{\sqrt N}a^{\mathsf T}\sigma(W^{\mathsf T}x)$ in a mean-field-like scaling; Gaussian inputs; proportional limit $n,d,N\to\infty$ with $n/d\to\psi_1$, $N/d\to\psi_2$; Lipschitz teacher. For the risk results the teacher is single-index, $f^*(x)=\sigma^*(\langle x,\beta^*\rangle)$ (Assumption 2).
- What is analysed: one gradient step on the first layer W with learning rate η on the squared loss, then ridge regression on the features $\sigma(W_1^{\mathsf T}x)$ (the "conjugate kernel"), with fresh data for the ridge step.
- §3 (from the abstract): the first gradient step is approximately rank one, a "spike" aligned with the linear component of the teacher.
- Kernel baseline (Proposition 1, stated as informal, eq. (2.4), p. 5): in this limit, random-features and rotationally invariant kernel ridge estimators have risk at least $\|P_{>1}f^*\|_{L^2}^2$: they learn only the linear part.
- Small step, η = Θ(1): Theorem 5 (p. 8), a Gaussian equivalence holds for the trained features after any fixed number of steps; Fact 6 (p. 9), hence risk ≥ $\|P_{>1}f^*\|^2_{L^2}$ still; Theorem 7 (p. 9), the risk does improve on the initial random features by a quantity δ ≥ 0 that vanishes only in degenerate cases.
- Large step, $\eta=\Theta(\sqrt N)$: Theorem 11 (p. 11), for bounded σ there are constants C, $\psi_1^*$ such that for $n/d>\psi_1^*$ the ridge estimator on the trained features has $R_1(\lambda)\le10\tau^*+C\left(\sqrt{\tau^*}\sqrt{d/n}+d/n\right)$, where $\tau^*=\inf_\kappa E_{\xi_1}[(\sigma^*(\xi_1)-E_{\xi_2}\sigma(\kappa\xi_1+\xi_2))^2]$ (eq. (4.3)). Corollary 12: for σ = σ* = erf, $R_1=O(d/n)$; for σ = σ* = tanh, $R_1<\|P_{>1}f^*\|_{L^2}^2$. So one large step beats the kernel bound, for teacher-student pairs with small τ*.
- Sample complexity compared: in the regime n proportional to d, kernels are stuck at the linear part (the paper cites n = Ω($d^2$) as needed for kernels to go beyond it, §1.2 p. 3), while the one-step-trained features can reach O(d/n) risk in the erf case.

Quotations:
- "Our results demonstrate that even one gradient step can lead to a considerable advantage over random features, and highlight the role of learning rate scaling in the initial phase of training." (abstract, p. 1)
- "However, we emphasize that this separation is only present in specific pairs of" (§4.3, p. 11; continues: $(\sigma,\sigma^*)$ for which $\tau^*$ is small enough)
- "it remains in the “linear regime” and cannot outperform the best linear estimator on the input." (§1.1, p. 2)

Bears on the outline:
- Not cited in §8 by name. It supports §8's bullet on the scaling of the network as a measure of distance from the kernel limit: the same single step is kernel-like at η = Θ(1) and feature-learning at $\eta=\Theta(\sqrt N)$. It also bears on Fort et al.'s "first epochs": here a first step already moves the kernel in a useful direction, but in an idealized setting.

Not found or open:
- §3 (Propositions 1–2, Theorem 3) not read in the body; the kernel lower bound (2.4) is labelled informal and described as a combination of known results; its precise conditions (§2.3) were not read.

#### Mei, Montanari and Nguyen, 2018, 1804.06561

Read: abstract, §1 up to and including §1.1 (pp. 1–5; p. 5 read in the PDF), §3 Theorem 3 and Propositions 2–3 (pp. 12–13). §2 (examples), convergence theorems 5–7 and proofs not read.

What it establishes: a two-layer network written as an average over N hidden units, $\hat y(x;\theta)=\frac1N\sum_i\sigma_*(x;\theta_i)$, trained by one-pass SGD (each example used once) on squared loss. The population risk depends on the weights only through their empirical distribution $\hat\rho^{(N)}$, and becomes $R(\rho)=R_\#+2\int V\,d\rho+\iint U\,d\rho\,d\rho$ (eq. (5), p. 4), convex in ρ. As N → ∞ and step size ε → 0 the empirical distribution after t/ε steps converges to the solution of the "distributional dynamics" $\partial_t\rho_t=2\xi(t)\,\nabla_\theta\!\cdot\!\big(\rho_t\nabla_\theta\Psi(\theta;\rho_t)\big)$, $\Psi(\theta;\rho)=V(\theta)+\int U(\theta,\theta')\rho(d\theta')$ (eqs. (7)–(8), p. 5), a Wasserstein gradient flow of R. Theorem 3 (p. 12) gives the non-asymptotic statement: under regularity conditions A1–A3, risk and test functions track the PDE up to $Ce^{CT}\,\mathrm{err}_{N,D}(z)$ with $\mathrm{err}_{N,D}(z)=\sqrt{1/N\vee\varepsilon}\,[\sqrt{D+\log(N/\varepsilon)}+z]$ (eq. (18)), with probability $1-e^{-z^2}$. The error grows exponentially in the time horizon. Fixed points of the PDE are a larger set than the global minimizers (Proposition 2), so convexity in ρ does not by itself give convergence. Nothing here is a kernel: the object that moves is the distribution of hidden-unit weights.

Quotations:
- "–in a suitable scaling limit– SGD dynamics is captured by a certain non-linear partial differential equation (PDE) that we call distributional dynamics (DD)." (abstract, p. 1)
- "error grows exponentially with the time horizon" (§3, p. 13)

Bears on the outline: supports §8 "other infinite-width limits (Mei, Montanari and Nguyen; …)". Scope for the one sentence: two layers, one-pass SGD, a limit theorem for the dynamics; it says where the weights' distribution goes, not what is learned in general.

Not found or open: the examples of §2 and the convergence results (Theorems 5–7).

#### Li and Sompolinsky, 2020 (v2 2021), 2012.04030

Read: abstract, §I, §II.A–II.B and the start of II.C (pp. 1–5; pp. 4–5 read in the PDF). §§III–VII not read.

What it establishes: for deep linear networks (L hidden layers of width N, scalar output), the object is the Gibbs distribution over weights $P(\Theta)\propto e^{-E/T}$ with cost $E=\frac12\sum_\mu(f(x^\mu,\Theta)-y^\mu)^2+\frac{T}{2\sigma^2}\Theta^{\mathsf T}\Theta$ (eq. (2), p. 3), equal to a Bayesian posterior with Gaussian prior; mostly at T → 0, the zero-training-error solution space. It is an equilibrium calculation, not gradient-descent dynamics. What is integrated out: the weights, one layer at a time, from the readout backwards. Each layer's kernel is the un-averaged Gram matrix of that layer's activations on the P training inputs, $K_l=\frac{\sigma^2}{N}X_l^{\mathsf T}X_l$ (eq. (4), p. 4). Integrating out the top hidden layer gives an effective Hamiltonian of the same form with the kernel multiplied by a scalar: $H_{L-1}(W',u_{L-1})=\frac1{2\sigma^2}\mathrm{Tr}\,W'^{\mathsf T}W'+\frac1{2u_{L-1}}Y^{\mathsf T}K_{L-1}^{-1}Y+\frac12\log\det(K_{L-1}u_{L-1})-\frac N2\log u_{L-1}+\frac1{2\sigma^2}Nu_{L-1}$ (eq. (6), p. 4). The scalar renormalization factor is fixed self-consistently: $1-\sigma^{-2}u_{L-1}=\alpha\,(1-u_{L-1}^{-1}r_{L-1})$ (eq. (7)), with $r_l=\frac1PY^{\mathsf T}K_l^{-1}Y$ the "mean squared readout" (eq. (8)). After l layers, $1-\sigma^{-2}u_{L-l}=\alpha(1-u_{L-l}^{-l}r_{L-l})$ (eq. (10), p. 5), and after all of them $1-\sigma^{-2}u_0=\alpha(1-u_0^{-L}r_0)$ with $r_0=\frac1PY^{\mathsf T}K_0^{-1}Y$, $K_0=\frac{\sigma^2}{N_0}X^{\mathsf T}X$ the input kernel (eqs. (11)–(12), p. 5). The limit taken: $N,N_0,P\to\infty$ with $\alpha=P/N$ and $\alpha_0=P/N_0$ fixed; results stated for α < 1 (wide) and $\alpha_0<1$. The Gaussian-process limit is α → 0, where $K_l=\sigma^{2l}K_0$. The authors caution (p. 5) that the kernel statistics are not fully captured by a scalar factor; some quantities (the mean squared readout, the mean and variance of the predictor) are. A heuristic extension to ReLU networks is tested numerically (abstract).

Quotations:
- "in the successive integration process is renormalized by a scalar renormalization variable which ‘summarizes’ the effect of the integrated downstream weights on the effective Hamiltonian of the remaining weights." (§I, p. 2)
- "namely letting both N and P approach infinity while" (§I, p. 2; continues: keeping the load $\alpha=P/N$ fixed)
- "learning using an equilibrium Gibbs distribution in the weight space." (abstract, p. 1)

Bears on the outline: supports §8 "kernels that rescale or adapt (Li and Sompolinsky; …)" for the rescaling half. Two points for the sentence. It is exact for linear networks and heuristic for ReLU. It describes a posterior, not training by SGD. For the essay's renormalization thread: the "renormalization" here integrates out layers of weights (from output to input) and renormalizes a kernel by a scalar; it is not a coarse-graining over scales of the data.

Not found or open: generalization results (§III), finite temperature, narrow networks, the ReLU extension.

#### Seroussi, Naveh and Ringel, 2021 (v3 2022), 2112.15383

Read: abstract, §1, §1.1 Problem statement (pp. 1–4). The derivation and experiments not read.

What it establishes (as claimed in the abstract and introduction; the authors state that rigorous proofs are left open): for fully trained networks (CNNs and fully-connected) at finite over-parametrization, trained by gradient descent with vanishing learning rate, weight decay and added white noise, so that the equilibrium is a Bayesian posterior, layers couple only through second moments of pre-activations and activations ("pre-kernel" $K^{(l)}$ and "post-kernel" $Q^{(l)}$). Pre-activations are treated as Gaussian by a variational approximation, giving "equations of state" for these kernels. At infinite width the kernels are fixed; at finite width they adapt to the data, and the network behaves as a Gaussian process with a data-aware kernel. A "feature learning scale" χ, proportional to the train MSE times $n^2$ over the number of channels C or width N, controls the departure from the infinite-width kernel and can be O(1) even for C ≫ 1.

Quotations:
- "For infinite width DNNs, these kernels are inert, while for finite ones they adapt to the data and yield a tractable data-aware Gaussian Process." (abstract, p. 1; spans line breaks)
- "Rigorous mathematical proofs are left as an open problem for future research." (§1, p. 3)

Bears on the outline: supports §8 "kernels that rescale or adapt (…; Seroussi, Naveh and Ringel)" for the adapting half. Same caveat as Li and Sompolinsky: a Bayesian equilibrium (noisy gradient descent), and here an approximation, not a theorem.

Not found or open: the equations of state themselves (§2 and the supplement) were not read.

#### Radhakrishnan, Beaglehole, Pandit and Belkin, 2022 (v3 2023), 2212.13881

Read: abstract, §2 Results up to Fig. 2 (pp. 2–4; p. 3 read in the PDF), §2.4 theoretical evidence with Table 1, Proposition 1, Theorem 1 (pp. 9–10), start of §3. Experiments on spurious features, grokking and the Recursive Feature Machine not read.

What it establishes: the "Deep Neural Feature Ansatz", stated exactly (p. 3). For a fully connected network $f(x)=W_{L+1}h_L(x)$, $h_\ell(x)=\phi(W_{\ell-1}h_{\ell-1}(x))$, $h_1(x)=x$, with $W_i$ the weights of layer i, $h_i(x)$ the input to layer i, $f_i$ the sub-network operating on $h_i(x)$, trained on n samples: throughout training, $W_i^{\mathsf T}W_i\ \propto\ \frac1n\sum_{p=1}^n\nabla f_i(h_i(x_p))\,\nabla f_i(h_i(x_p))^{\mathsf T}$, the gradient taken with respect to $h_i(x_p)$. The left side is the "neural feature matrix"; the right side is the average gradient outer product. It is posited, with evidence. Empirical: five-hidden-layer ReLU networks of width 1024 on 121 tabular classification tasks, Pearson correlation between trained feature matrix and average gradient outer product with "median value above .85" (Fig. 2A, p. 3); first-layer weights initialized near zero, and the initial weights subtracted before computing the trained matrix (Fig. 2 caption). Proofs only in restricted settings (Table 1, p. 9): first layer trained from zero initialization with other layers fixed (one sample any number of steps; any samples one step; two-layer linear), and Theorem 1 (p. 10), a statement at infinite width for ReLU networks with random outer layers that assumes a "gradient independence ansatz".

Quotations:
- "trained network is proportional to the average gradient outer product of the network taken with respect to the input to this layer." (§2, p. 3; spans a line break)
- "between the NFMs after training and the average gradient outer products have median value above .85" (§2, p. 3)
- "disrupts exact proportionality in the ansatz but also affects the quality of features learned." (§2.4, p. 10)

Bears on the outline: supports §8 "a mechanism stated directly (Radhakrishnan et al.)". The essay should call it an ansatz with empirical support: a proportionality checked by correlation, on fully connected networks, proved only for stylized training.

Not found or open: Appendix B (how initialization is handled) and the experiments beyond Fig. 2.

#### Saxe, McClelland and Ganguli, 2013 (v3 2014), 1312.6120

Read: abstract, opening, §1.3 "The time course of learning" with eqs. (8)–(12) (pp. 4–6; pp. 5–6 read in the PDF), the heading and first equation of §2. The depth results and the initialization results not read.

What it establishes, for the time course of each mode: a three-layer linear network (one hidden layer), whitened inputs ($\Sigma^{11}=I$), gradient descent in continuous time with time constant τ, and initial weights aligned with the singular vectors of the input-output correlation matrix $\Sigma^{31}$ (a special class; small random initial conditions are shown numerically to follow it closely, Fig. 3). Then the modes decouple. For a mode with singular value s and scalar weights a, b: $\tau\,\dot a=b\,(s-ab)$, $\tau\,\dot b=a\,(s-ab)$ (eq. (8), p. 5), gradient descent on $E=\frac1{2\tau}(s-ab)^2$, with $a^2-b^2$ conserved. With a = b and u = ab: $\tau\,\dot u=2u(s-u)$ (eq. (10), p. 6), time from $u_0$ to $u_f$: $t=\frac{\tau}{2s}\ln\frac{u_f(s-u_0)}{u_0(s-u_f)}$ (eq. (11)), and $u_f(t)=\dfrac{s\,e^{2st/\tau}}{e^{2st/\tau}-1+s/u_0}$ (eq. (12)). Each mode's strength rises as a sigmoid from $u_0$ to s; the time to learn a mode is $t=(\tau/s)\ln(s/\epsilon)=O(\tau/s)$, inversely proportional to its singular value. Stronger modes are learned first, each after a plateau.

Quotations:
- "Thus the stronger an input-output relationship, the quicker it is learned." (§1.3, p. 6; spans a line break)
- "This sigmoid can exhibit sharp transitions from a state of no learning to full learning." (§1.3, p. 6)
- "We note that though the nonlinear networks behaved similarly to the linear case for this particular task, this is likely to be problem dependent." (§1.3, p. 6)

Bears on the outline: supports §8 "solvable linear networks (Saxe et al.)". It is the one of the four answers that literally says how a spectrum is learned over time: mode by mode, at rate proportional to singular value, with sigmoidal onset set by the initial scale $u_0$. Contrast for the essay: in the kernel (lazy) case each mode relaxes exponentially from the start; here small initialization gives a plateau and then a rise. The linear network's function class does not change, though: what moves is the weights, not what is representable.

Not found or open: §2 (depth), §3 (initializations and the edge of chaos).

#### Rubin, Fischer, Lindner, Dahmen, Seroussi, Ringel, Krämer and Helias, 2025, 2502.03210

Read: abstract, §1 with contributions (pp. 1–2), the setup paragraph of §3 (p. 4), §7 Discussion (p. 9, partly). The derivations not read.

What it establishes (as claimed): in the Bayesian setting (posterior over weights with Gaussian priors, equivalent to Langevin training), for a network with one hidden layer, two families of theories are derived from one calculation by choosing a different order parameter: "rescaling" theories (Li and Sompolinsky), where the trained network's mean output is that of a Gaussian process with a rescaled kernel, and "adaptive" theories (Seroussi et al.), where the kernel changes direction. The theory is said to hold across scalings of the readout prior variance, $g_w/N^\gamma$ with γ from 1 (standard) to 2 (mean-field): mean-field needs only a saddle point; standard scaling needs fluctuation corrections. For a linear network the adaptation reduces to a rescaling for the mean output; directional effects appear in the output covariance. For non-linear networks the equivalence breaks down and adaptation changes sample complexity.

Quotations:
- "we find across regimes that kernel adaptation can be reduced to an effective kernel rescaling when predicting the mean network output in the special case of a linear network." (abstract, p. 1; spans line breaks)
- "Moreover, this equivalence breaks down in the case of non-linear networks, where the presence of FL results in changes to the sample complexity" (§7, p. 9)

Bears on the outline: refines §8 "kernels that rescale or adapt": the two are not rival answers of equal standing. By this paper, rescaling is what adaptation looks like for the mean output of a linear network; for non-linear networks the kernel must change direction. Marked "Under Review" in the text read.

Not found or open: the equations (§§4–6).

#### Fischer, Lindner, Dahmen, Ringel, Krämer and Helias, 2024, 2405.10761

Read: abstract and §1 (pp. 1–2). Nothing further.

What it establishes (as claimed in the abstract): for deep non-linear networks trained in a Bayesian manner, the prior over outputs is a superposition of Gaussian processes, $f\sim\int N(0,C)\,p(C)\,dC$, with kernels C whose variance scales inversely with width N. Feature learning is a reweighting of the components by the evidence of the labels. A large-deviation calculation, exact in the proportional limit P = αN → ∞, gives forward-backward equations for the maximum a posteriori kernels in all layers. Kernel adaptation at finite width comes from fluctuations of the prior kernel, which are largest near criticality (the edge of chaos).

Quotations:
- "that the Bayesian prior of the network can be written in closed form as a superposition of Gaussian processes, whose kernels are distributed with a variance that depends inversely on the network" (abstract, p. 1; spans line breaks; continues: width N)
- "larger fluctuations correspond to a more flexible network prior and thus enable stronger adaptation to data." (abstract, p. 1; spans line breaks)

Bears on the outline: relevant to §8 and to §7 (width against depth): it ties feature learning to the finite-width fluctuations of the kernel that §7's $L/n$ measures, and to criticality (M5). Bayesian posterior again, not SGD.

Not found or open: everything beyond the abstract and introduction.

#### Mingard, Valle-Pérez, Skalse and Louis, 2020, 2006.15191

Read: abstract, §1, §1.1 main results (pp. 1–4), §2.1, §3.1.2–3.1.5 and §3.2 (methods and data sets, pp. 6–8), §4.1 with the caption of Fig. 1 (pp. 9–11), caption of Fig. 3 (p. 14). §§5–7 and appendices not read.

What it establishes:
- What is measured. A "function" f is the labelling a trained network gives to a small test set E (typically |E| = 100) on a binarized dataset. $P_{SGD}(f|S)$ (or $P_{OPT}$): the frequency with which a network, trained from random initialization to 100% training accuracy on S, yields f, over $10^4$ to $10^6$ training runs (§3.1.2). $P_B(f|S)$: the Bayesian posterior probability of f under the prior given by random sampling of parameters, conditioned on zero error on S. It is not computed for the finite network: it is estimated with the neural network Gaussian process (the infinite-width limit), by sampling for MSE loss and by expectation propagation for cross-entropy (§3.1.3).
- Networks and data (§1.1, §3.2, §4.1): fully connected networks (2 hidden layers, width 1024, ReLU), CNNs, LSTMs; binarized MNIST and Fashion-MNIST (|S| = 10000, |E| = 100), IMDb reviews (|S| = 45000, |E| = 50), Ionosphere (|S| = 301, |E| = 50); SGD, Adam, Adagrad, Adadelta, RMSprop.
- Strength of agreement, FCN on MNIST with MSE loss (Fig. 1a and caption, §4.1): both distributions sampled $10^6$ times; the functions found by both number 913 and carry 97.70% of the probability mass of $P_{SGD}$ and 99.96% of $P_B$; for these functions the two probabilities "typically agree within less than one order of magnitude", against an average $P_B$ of about $10^{-30}$ over all zero-training-error functions; 90% of the mass of each is in "a few tens of functions", the same ones. Mean test error 1.61% for the GP and 1.88% for SGD.
- The comparison is only possible for high-probability functions; low-probability functions cannot be sampled (§3.1.5).
- The authors' own qualification: first-order agreement, with second-order differences that depend on hyperparameters (abstract). With the NTK (Fig. 3 caption, p. 14): by probability, 65.8% of functions found by SGD are found by the NTK.

Quotations:
- "is strongly biased towards low-error and low complexity functions." (abstract, p. 1; the sentence begins by saying that $P_{SGD}(f|S)$ "correlates remarkably well with" $P_B(f|S)$)
- "We also use Gaussian processes to estimate the Bayesian posterior probability" (abstract, p. 1)
- "that the DNN expresses f upon random sampling of its parameters, conditioned on S." (abstract, p. 1)
- "agree within less than one order of magnitude." (§4.1, p. 11)
- "there remain second order differences that are sensitive to hyperparameter" (abstract, p. 1)
- "dimension, to ensure that we are close to the infinite layer-width NNGP limit." (§3.1.3, p. 7)

Bears on the outline:
- §8 "the reported correlation between what SGD finds and the Bayesian posterior under random weights": accurate as a description of the claim. Three things weaken its use as "the nearest evidence" that training descends a prior's order. (a) The posterior is the Gaussian-process posterior of the infinite-width network, a fixed-kernel object, and the networks were chosen wide "to ensure that we are close to" that limit. So the agreement is evidence that these trained networks behave like their kernel's posterior. It is evidence from the near-lazy side, and it does not speak to the regime §8 is about, where the spectrum moves. (b) No correlation coefficient is reported in the parts read; the measure is agreement within an order of magnitude on the high-probability functions, on log-log scatter plots. (c) Functions are labellings of 50 or 100 test points of binarized datasets.
- It also sits in tension with §8 bullet 1 (Vyas et al., Fort et al.): on MNIST-scale problems a wide network's SGD outcome matches its kernel's Bayesian posterior to first order, while on CIFAR-scale problems with CNNs the kernel has a worse scaling exponent. The essay can say that the correlation is reported where the kernel description is nearly right.

Not found or open: a numerical correlation coefficient (not found in the sections read; grep for "Pearson" and "correlation coefficient" finds nothing in the text). §§5–7 (hyperparameter effects, related work) not read.
