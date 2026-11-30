# Outline: an essay on deep learning theory

Status: outline for review, 27 Nov 2026, revised through 30 Nov 2026. Nothing here is essay prose. Sample sentences show register only. Facts and citations come from `deep-learning-theory-dossier.md` (cited as **D§**) and `renormalization-deep-learning-dossier.md` (cited as **RD§**). Evidence labels are the dossiers': [P] read in the primary text, [A] abstract only, [C] citation only, [S] second-hand, [I] inferred, [U] unverified. Items marked **Proposal** are this outline's and are the author's to accept or change.

**Revisions, 27 Nov 2026 (later the same day).** Two joints tightened at the author's request, after a check by the parent session.

1. *The word "order".* §2's order is a prior over hypotheses. §5's is the order of a kernel's eigenmodes. They are now joined where the join is exact, in §4: kernel regression is the posterior mean of a Gaussian process with that kernel, so the kernel is a prior and its eigenvalues are the prior's weights on the eigenmodes. §5 says what the join does not cover, and §8 states the limit for trained networks. The sentence "an order … is a spectrum" is gone from §2.
2. *From §2 to §3.* §3 now opens by saying what the method is for, in the terms of §2's question, before the Ising chain appears (T0 in part 4). A split of the teaching across §3, §4 and §5 was considered and not adopted. Its cost is recorded in part 4.

Budgets moved: §3 to 1,400, §4 to 1,150, §5 to 1,450, §8 to 1,150. The total is about 9,750.

**Revisions, 30 Nov 2026.** The author asked whether VC and PAC are most of classical learning theory. They are not, and three roots were folded in at the author's request after a check against sources.

1. *The spectrum is classical too.* Kernel and smoothing theory already counted the directions that data resolve, softly. §2 now has two survivors, an order and a spectrum, and the thesis no longer says that classical theory had only one number. §5 says what was missing classically.
2. *Boosting came first.* The puzzle of a predictor that fits its training data and keeps improving was posed in the 1990s for boosting, and the margins theory was the classical reply. §2 opens its account of what survived with it.
3. *PAC has a second half.* It also asks for feasible time. §1 says so, and §8 uses it: the theory of what can be learned in feasible time is the classical theory that speaks to feature learning.

The statistical mechanics of learning is not folded in as a root. The author pointed out that earlier essays and the mathematics companion already carry that connection. §5 links to them.

Budgets moved: §1 to 1,000, §2 to 1,250, §5 to 1,500, §8 to 1,250. The total is about 10,250, which leaves about 750 words under the ceiling. Sources added in this revision are listed at the end of part 7.

Later on 30 Nov 2026, at the author's request: one sentence on Barron's approximation theorem in §8, as the classical root of the claim that networks escape the curse of dimensionality where fixed features do not. §8 moves to 1,300 and the total to about 10,300.

Word budgets are estimates for one purpose: to test whether the essay fits under about 11,000 words. They are not targets. Length follows content.

## Decisions this outline follows (author, 27 Nov 2026)

- **Spine.** A spectrum and its cutoffs. The surviving half of classical theory is the opening act: the count failed, the order survived. Feature learning is the open problem at the end.
- **The identity** is used only in the form of D Appendix B.7: one kernel, two spectra, a conditional bridge, squared loss, the lazy regime.
- **The renormalization group** is taught here and used here.
- **No metaphysics.** Stability under a change of law goes to the Ruliad geometry essay, which follows this one. Features that survive retraining stay with the interpretability synthesis. Thesis T3 of RD§4.4 is not in this essay.
- **One essay with a mathematics companion page**, unless the outline shows it cannot fit.
- **No repetition of *The Demon Is a Learner*** or its mathematics page. Link, and add what is new.

## Form

- One essay and one companion page. The essay carries the argument, three or four displayed equations per section at most, and the figures. The companion carries the derivations. The essay links into the companion by section. The companion does not retell the essay.
- **Proposal:** the companion is a new page, `notes/<slug>-mathematics.md`, with its own section numbering. *The Demon Is a Learner*'s mathematics page is near its ceiling and should not be extended.
- **Proposal:** every section after the opening names its cutoff in its first paragraph, so the spine is visible without a roadmap.

## Title candidates

All three are proposals.

1. *How Far the Data Reaches* (preferred)
2. *The Count and the Spectrum*
3. *What a Sample Can Resolve*

Description line for the index, to be tightened: "The best-known guarantee of classical learning theory gave a class of models one number. The theory that works takes up a spectrum that classical theory also knew, and asks where the data, the training time, the step size and the width cut it. With the renormalization group, taught from two maps you can iterate by hand."

---

## 1. Thesis

The best-known guarantee of classical learning theory described a class of models by one number, a count of what the class can fit on the worst data, and for networks that number says nothing. Classical theory also held two finer descriptions, which survive: an order over hypotheses, and, for kernels and smoothers, a spectrum with a soft count of the directions the data resolve. The theory that works for networks takes up the spectrum, and each resource cuts it somewhere: the number of samples, the training time, the step size, the width. In the one case that is fully solved, a network trained in its kernel regime, a single kernel fixes how fast training goes, how large a step is stable, and what a sample of a given size can learn. Deep learning proper begins where that kernel starts to move.

What a reader should be able to say afterwards.

1. Why a network that can fit random labels makes every class-level guarantee empty, and which parts of the classical theory that leaves untouched: the order, the spectrum, and the question of feasible time.
2. What a renormalization-group step is, what a fixed point is, and what "relevant" and "irrelevant" mean, from two examples worked by hand.
3. That with $n$ samples a kernel method learns about $n$ directions, the strongest first, and that the directions it cannot resolve come back as noise and as a ridge.
4. That the step size is a cutoff on curvature, and that practical training sits at it.
5. That non-Gaussian effects shrink with width and grow with depth, so that depth over width measures the distance from the solved case.
6. That feature learning is the regime where the spectrum itself changes, and that no finished theory covers it.

What makes it more than a survey. [I]

- **It is honest about what is old.** The order and the spectrum are both classical. What is new is that a network in a limit is a kernel, what happens at zero ridge, and one kernel doing four jobs.
- **One object carries the middle of the essay.** In the solved case the PL constant, the fitting rates and the sharpness are exact functions of one Gram matrix, and learnability is a function of the same kernel's population spectrum (D§B.2, B.7). No source read states the four together.
- **The renormalization group is used three times after it is taught**: the Gaussian limit in width, the ridge that unresolved modes leave behind, and the growth of interactions with depth.
- **"To what degree" gets a measure.** The classical picture is wrong to the degree that a cutoff falls inside the spectrum.

Sample sentence, register only: "A hundred examples do not teach a kernel a hundred facts. They teach it its hundred strongest directions, and charge the rest to noise."

---

## 2. Opening

**Proposal: the shuffled labels.** In 2016 Zhang and colleagues trained standard image classifiers on a training set whose labels had been replaced at random. The networks reached zero training error. "Deep neural networks easily fit random labels." [P, D§3.2] The same architecture, with the same optimizer and the same hyperparameters, also learns the true labels and generalizes. So nothing that can be said about the class of functions the network can represent tells the two runs apart.

- End the opening on the question the essay answers: if not the class, what does the data act on?
- One sentence of provenance for the reader who knows the classical theory: this is the experiment that Vapnik's and Valiant's guarantees cannot survive, and the essay will say exactly which guarantees those are.

Alternative openings.

- *The dial.* Train one small network by full-batch gradient descent at three step sizes. In each run the largest curvature climbs to $2/\eta$ and stays there [P, D§5.3]. It opens on the cutoff idea directly and postpones the classical theory. It needs figure F6 to exist first.
- *The chain.* Sum out every other spin of an Ising chain and watch the coupling shrink. It opens on the method. It delays the subject of the essay by a section.

---

## 3. Sections

Each section has one job. Budgets are in words. Labels are the dossier's.

### §1 One number for a class (about 1,000)

**Job:** say exactly what the classical theory promised, so the reader can see what broke.

- PAC learnability quantifies over "every distribution D over X" (SSBD Definition 3.1). [P, D§3.1]
- The fundamental theorem: finite VC dimension, uniform convergence and learnability by empirical risk minimization are equivalent, and the VC dimension "even determines the sample complexity" (SSBD Theorems 6.7, 6.8). [P, D§3.1]
- For networks the count exceeds the sample: VC dimension of order $WL\log W$ (Bartlett, Harvey, Liaw and Mehrabian). [A, D§3.2]
- Random labels make the Rademacher complexity about 1, "a trivial upper bound" (Zhang et al.). [P, D§3.2]
- The sharper statement: uniform convergence fails even when restricted to what gradient descent outputs (Nagarajan and Kolter). [P for abstract and introduction, D§3.2]
- The fundamental theorem is not refuted. It characterizes distribution-free learning, and deep learning is not distribution-free. [I, D§3.4]
- PAC learning asks two things, and this section has been about the first. The second is feasible time: Valiant's learner must run in polynomial time, and the textbook gives "the computational complexity of a learning algorithm" its own definition and chapter (SSBD Definition 8.1, chapter 8). [P for the definition's opening; U for Valiant's wording, not opened] That half produced boosting (Schapire 1990) and hardness results (Kearns and Valiant 1994; Blum and Rivest 1992). [C, Crossref] It is not outdated, and §8 returns to it. One short paragraph here.

Links: none needed. Does not repeat: nothing on the site covers this.
Companion: M1, M2.

### §2 The order that survived, and the spectrum beside it (about 1,250)

**Job:** show that the classical theory had more than the count, that the experiment does not touch the rest, and turn the rest into the essay's question.

**Proposal:** the section title above. The adopted phrase "the count failed, the order survived" stays as the section's first claim.

- The puzzle is older than deep learning. "Even in the 1990's it had become clear that successes of Adaboost [28] and neural networks were difficult to explain from the SRM or bias-variance trade-off paradigms" (Belkin 2021), and Breiman asked in 1995 "Why don't heavily parameterized neural networks overfit the data?" [P for Belkin's survey, §3.3; S for Breiman, through it] Boosting kept improving as its classifiers grew more complex. The classical reply was the margins theory (Schapire, Freund, Bartlett and Lee 1998). [C, Crossref; S: Belkin] It did not settle the matter: Belkin reports that later experiments made margin explanations of interpolation "implausible", and norm and margin measures correlate poorly with generalization in networks (Jiang et al.). [P, D§3.3] Boosting with large trees also shows double descent (Belkin et al. 2019), and AdaBoost has been read as an interpolating, self-averaging method (Wyner et al., arXiv:1504.07676). [P for the passage in Belkin et al.; A for Wyner et al.]

- The same textbook's chapter 7: nonuniform learnability, structural risk minimization, and the description-length bound $L_D(h)\le L_S(h)+\sqrt{(|h|+\ln(2/\delta))/2m}$ (SSBD Theorem 7.7). [P, D§3.1] Occam's razor as a theorem dates from 1987 (Blumer et al.) and PAC-Bayes from 1999 (McAllester). [C]
- These bound the hypothesis found, by its place in an order fixed before the data. They do not care what else the class contains. [I, D§3.3]
- They now give non-vacuous bounds: stochastic networks (Dziugaite and Roy), ImageNet (Zhou et al.), language models (Lotfi et al. 2024a, 2024b; Finzi et al.). [A, D§3.3] No number from these papers may be quoted before they are read (checklist item 11).
- The defence: "understanding deep learning does not require rethinking generalization, and it never did" (Wilson 2025), with "soft inductive biases" as the principle. [P, D§3.3] Wilson's bound is the description-length bound with "a Solomonoff prior". [P, D§3.3] The site has Solomonoff's prior and its dominance property already (BSS:45–49), so the essay links there and adds one remark only: dominance and the description-length bound are the same weighting by program length, read once for a sequence and once for a sample.
- The limit of the defence: the bounds hold for a compressed or randomized stand-in, and they certify without explaining why training lands early in the order (Lotfi et al. 2022 on earlier bounds being "uninformative about why deep learning works"; Lotfi et al. 2024b on their own earlier bounds). [A, D§3.3]
- **The second survivor: a spectrum.** The theory of kernels and smoothers never used one number for a class. It counted, softly, the directions a given amount of data and regularization can resolve: "eigenvalues greater than λ will tend to be counted as increasing the dimensionality whereas eigenvalues smaller than λ will tend to be be [sic] ignored", with the count $\sum_k\eta_k/(\lambda+\eta_k)$ (Atanasov et al., in their section on degrees of freedom). [P] The idea is in the title of Zhang's "Learning Bounds for Kernel Regression Using Effective Data Dimensionality" (2005), in generalized cross-validation (Craven and Wahba 1978), and in rates derived from the decay of a spectrum (Caponnetto and De Vito 2007). [C, Crossref, for all three; their contents were not read] The same count is §5's total learnability, $\operatorname{tr}K(K+\delta)^{-1}$ (D§B.2).
- What the classical spectral theory lacked, which is the essay's subject: that a network in a limit is a kernel (§4); the case of zero ridge, where the unresolved directions supply the regularization themselves, "a self-induced regularization" (Bartlett, Montanari and Rakhlin) (§5) [P]; and a join between the order and the spectrum (§4).
- The turn. Both surviving bounds rest on a prior: a weight on each hypothesis, fixed before the data. Call the ranking by that weight the order. The question becomes: how far down a prior does a given amount of data reach? The description-length bound cannot say, because it holds for whatever hypothesis is found. §4 and §5 answer the question for one prior where the answer can be computed, and there the classical spectral count turns out to be the answer.
- A note for drafting: §2 must not say that an order is a spectrum. That identification is made in §4, where it is exact, and its limits are stated in §5 and §8.

Links: DEMON-M §12.2 (PAC-Bayes as free energy) and §12.4 (Occam factor, flat minima). BSS:45–49 (Solomonoff's prior and dominance). BOOK:109–116 (regret, for the sequential form of a bound). ONT (compression as method).
Does not repeat: the PAC-Bayes bound and its proof stay on DEMON-M. Solomonoff's prior, its monotone machines and its dominance stay in *Before the Search Settles* (the author's reminder, 30 Nov 2026). Levin's search stays in DEMON's box. The essay states the description-length bound, which is new to the site, and links.
Companion: M1.

### §3 A step that can be repeated (about 1,400)

**Job:** teach the renormalization group, with exactly the vocabulary the later sections use. The teaching sequence is §4 of this outline.

- **Opening move, before the chain appears (about 150 words).** Restate §2's question in the form the method answers. A description has more detail than the data, or an observer, can fix. What description remains when the unresolved detail is summed out, and which of its parameters still matter? Say that physics has a procedure for exactly this question. Say that the essay will use it three times, and name the three in one sentence: a layer too wide to track neuron by neuron, a sample too small to resolve a kernel, a stack too deep for its interactions to stay small. Then introduce the chain as the question in its smallest case: a row of spins, and an observer who records only every other one.
- Decimation of the Ising chain: sum out every other spin, and the chain is again a chain with a weaker coupling, $\tanh J'=\tanh^2 J$. [RD§2.1, P for the recursion in Mehta and Schwab; standard]
- The central limit theorem as the same kind of step: add in pairs, rescale, repeat. The Gaussian is a fixed point. The mean is relevant, the variance marginal, higher cumulants irrelevant. [I: to be derived on the companion; Jona-Lasinio, A, D§6.1]
- Three ingredients make a coarse-graining a renormalization group: a space of descriptions that the step maps to itself, a rescaling, and a criterion for what is kept. [I, RD§4.1; Lin, Tegmark and Rolnick's definition, P, RD§2.2]
- Universality as a consequence: many starting points, one fixed point.
- A closing sentence that hands the second example to §4: a wide layer adds many terms, and §4 begins there.
- A caution in one paragraph: a network's depth is not the scale. A stack of stochastic layers is a renormalization group only in the sense that it is a Markov chain. [RD§4.1; P for the sources there]

Links: DEMON:94 (layers as a Markov chain; Mehta and Schwab) and DEMON-M §9.7 (the H-theorem). DEMON-M §12.9 (mean field and phase transitions) for the reader who wants the physics background.
Does not repeat: DEMON's depth passage is linked and not retold.
Companion: M3, M4.

### §4 The solved case: a network that is a kernel (about 1,150)

**Job:** introduce the one regime in which everything can be computed, and say plainly that it is a special case.

- At initialization a wide network is a Gaussian process (Lee et al. 2018). [A, D§4.1] This is §3's central limit theorem in the width direction: first use of the method.
- Under gradient descent the function follows a kernel, and in the infinite-width limit the kernel "stays constant during training" (Jacot et al.). [P for the abstract, D§4.1] Training is then linear (Lee et al. 2019). [A]
- Laziness "is due to a choice of scaling" and is not special to networks (Chizat, Oyallon and Bach). [A, D§4.1]
- **The kernel is a prior, exactly.** This is where §2's order becomes a spectrum.
  - "The estimator of kernel ridge regression is identical to the posterior mean of Gaussian process regression" with the same kernel (Kanagawa et al., arXiv:1807.02582, who credit Kimeldorf and Wahba 1970). [P for the abstract and introduction; C for Kimeldorf and Wahba] The ridge is the noise variance.
  - For the tangent kernel the prior is concrete. Put a unit Gaussian prior on the displacement of the weights from their initial values. The linearized network is then a Gaussian process whose covariance is the tangent kernel. Gradient descent from the initialization converges to the interpolant of least displacement. The change it makes to the function, from the function's values at initialization, is the posterior mean given the residual targets. [I: standard linear algebra; companion M6b]
  - The prior's weights are the eigenvalues. In the kernel's eigenbasis mode $i$ has prior variance $\lambda_i$ (the Karhunen–Loève expansion; Kanagawa et al. §4.1.3 [P\*: contents only]). A function with coefficients $c_i$ costs $\sum_i c_i^2/(2\lambda_i)$ under the prior, which is half its squared norm in the kernel's function space. So the ranking of §2 is here the ranking of the eigenvalues. [I]
  - Two cautions the essay must state. First, this prior is not the distribution of the network at initialization, which is a Gaussian process with a different kernel (Lee et al. 2018). The trained ensemble is not a Bayesian posterior either: "gradient descent does not generate samples from the posterior of any probabilistic model" (Lee et al. 2019). [P] Only the mean prediction is a posterior mean. Second, the kernel is fixed before the data, but its eigenmodes also depend on the distribution of the inputs. They do not depend on the labels or on the sample.
- First two roles of the kernel's Gram matrix, with eigenvalues $\mu_1\ge\dots\ge\mu_n$ on $n$ points. The slowest rate $\mu_n/n$ is the PL constant (Liu, Zhu and Belkin: "the smallest eigenvalue of the kernel matrix"). Residual mode $j$ is fitted at rate $\mu_j/n$, the strongest first (Jacot et al.). [P, D§B.2]
- Training time is therefore the first cutoff: at time $t$ the modes with $\mu_j/n$ above $1/t$ are fitted. Stopping early acts like a ridge. [I, D§B.4]
- Signpost for the reader: this regime is where the theory is complete, and §8 says why practice is elsewhere.

Links: DEMON:36–38. The essay adds one identification to DEMON's PL passage: the constant is a kernel eigenvalue.
Does not repeat: the PL condition, the Lyapunov argument and the overdamped picture.
Companion: M6, M6b, M7.

### §5 What $n$ samples can resolve (about 1,500)

**Job:** answer §2's question in the solved case. This is the centre of the essay.

- "As the size of the training set grows, kernel machines and neural networks fit successively higher spectral modes of the target function" (Bordelon, Canatar and Pehlevan). [A, D§4.4]
- The conservation law: total learnability "is no greater than the number of training samples" (Simon et al.). The learnability of a mode with population eigenvalue $\lambda_i$ is $\lambda_i/(\lambda_i+\kappa)$, with $\kappa$ fixed by $n=\sum_i\lambda_i/(\lambda_i+\kappa)+\delta/\kappa$. [P, D§4.4] The sum rule is exact for any features. The single $\kappa$ needs a universality assumption that its authors call nonrigorous. [P, D§B.2, B.3]
- Integrating out, with a formula: unresolved target modes "act as noise" and unresolved kernel eigenvalues "act as a regularizer" (Canatar et al.). The ridge "is rescaled (or more properly renormalized)" (Atanasov et al.). [P, D§4.4] Second use of the method. Howard et al. obtain the same shift as a step-by-step flow. [P for abstract and introduction, RD§3.2]
- What this explains at once: double descent (Belkin et al.) and benign overfitting, which needs many unimportant directions (Bartlett et al.). [A, D§3.2]
- Exponents of learning curves follow from the decay of the spectrum (Bahri et al.; Caponnetto and De Vito). [A, C, D§4.4]
- What is classical here and what is not, in two sentences. The total learnability is the smoother's effective degrees of freedom of §2. New are the single threshold $\kappa$ that the sample itself sets at zero ridge, and the reading of the unresolved tail as noise and as ridge.
- The method of the derivation is on the site already. The learnability formula comes from removing one mode and asking what the rest look like without it (D§B.2), which is the cavity method of DEMON-M §12.9. One sentence, with the link. The essay adds no separate history of the statistical mechanics of learning.
- Two spectra, said once and carefully. The rates of §4 belong to the Gram matrix on the sample. Learnability belongs to the kernel's spectrum over the data distribution. They agree for the modes the sample resolves and part below that. The slowest rate and $\kappa$ are not one number. [I, D§B.7] On MNIST with standard kernels the single threshold and its trace form held to within about 15 percent (§7a).
- The answer to §2, for this prior: the data reaches down the prior's eigenmodes to about the $n$-th, softly, in order of prior weight. For squared loss this is the conservation law, and it is exact.
- Where §2's bound and §5's curve meet. For Gaussian-process regression with ridge $\delta$, the divergence of the posterior from the prior, which is the complexity term of a PAC-Bayes bound, is
  $$\tfrac12\Bigl[\sum_j\log\bigl(1+\mu_j/\delta\bigr)-\sum_i\hat L_i+y^\top(K+\delta)^{-1}K(K+\delta)^{-1}y\Bigr].$$
  The first term counts softly the Gram eigenvalues above the ridge. The second is the total learnability of the sum rule. [I: derived for this outline and checked numerically to twelve digits; to be checked against Seeger 2002, who proves PAC-Bayes bounds for Gaussian-process classification, P for the abstract] **Proposal:** one sentence in the essay, the derivation on the companion (M8b).
- Where they do not meet, to be said in the essay.
  - The description-length bound is for a countable class and a code. A Gaussian prior gives a single function no code length. The divergence above takes its place, and it is infinite at zero ridge. So for a predictor that interpolates, the bound again needs a stand-in with some width, as in §2.
  - The bounds of §2 hold for every distribution and do not say what will be found. The curve of §5 is computed for one distribution's spectrum and says what is found. They share the prior. They are different kinds of statement.
  - So the join is one object, a prior, read twice. It is not one theorem.

Links: DEMON:140–148 (relevant and irrelevant memory; the bottleneck) as a sibling idea, one sentence. DEMON-M §12 (the toolbox of statistical mechanics for learners), in particular §12.9 (mean field, the cavity method, capacity thresholds). *Every Layer a Store*, line 111 (Hopfield's capacity limit), as the site's earlier example of a threshold computed this way.
Does not repeat: nothing.
Companion: M8, M8b, M9. Figures F3, F4, F5.

### §6 The step size is a cutoff too (about 1,000)

**Job:** bring optimization under the same picture, and correct one simplification the site has made.

- Third role of the Gram matrix: for squared loss at a fit the Hessian's nonzero eigenvalues are $\mu_j/n$, so the sharpness is $\mu_1/n$ (Cohen et al.: the kernel "shares eigenvalues with the Gauss-Newton matrix"). [P, D§B.2] Gradient descent is stable when the sharpness is below $2/\eta$. [exact, D§B.2]
- Practice sits at the threshold: the top Hessian eigenvalue "hovers just above the value 2/(step size)" and the loss is non-monotone over short times (Cohen et al. 2021). [P, D§5.3]
- Why this is not a breakdown: descent at the edge "implicitly follows projected gradient descent" under the constraint (Damian, Nichani and Lee) [A], and the time-averaged trajectory obeys a flow (Cohen, Damian et al. 2024) [P for the introduction]. A fast oscillation is eliminated and a first-order law remains.
- This cutoff differs in kind from the first two. Samples and time decide which modes are learned. The step size bounds where the trajectory can stay. [I, D§B.4]
- One paragraph on implicit bias: among the solutions that fit, the algorithm picks one. Max margin for separable data (Soudry et al.) [A]. Finite steps add a penalty on gradient norms (Smith et al.) [P for the abstract]. Flatness is not a reliable guide: "sharpness does not correlate well with generalization" for transformers (Andriushchenko et al.). [P, D§5.3]

Links: DEMON:36 ("serves as a Lyapunov function") is qualified here: true of gradient flow, recovered for the time-average. DEMON-M §7 (Tikhonov's theorem) is the method. DEMON:42–44 and DEMON-M:327 for noise and for the flat-minima caveat.
Does not repeat: SGD as a diffusion, Chaudhari and Soatto, momentum, the Fisher drag, Dinh et al.
Companion: M7, M13, M14. Figure F6.

### §7 Width against depth (about 900)

**Job:** use the method a third time, and give the distance from the solved case a measure.

- The kernel of a random network obeys a recursion in depth with a fixed point. Linearizing gives a depth scale. Networks "may be trained precisely when information can travel through them", and at criticality the scale diverges (Schoenholz et al.; Poole et al.). [A, D§4.5] This is §3's analysis of an iterated map, on a second map.
- Width and depth pull opposite ways. Non-Gaussian couplings fall as $1/n$ with width and grow with each layer. "Finite-width corrections are relevant under representation group flow" (PDLT). [P, RD§3.1] The parameter that remains is $L/n$. [P, D§4.5]
- Consequences: the kernel at initialization fluctuates with "standard deviation … exponential in the ratio of network depth to width" (Hanin and Nica). [A] At infinite width "there is no representation learning" (PDLT §6.3). [P, D§4.2]
- Activation functions fall into universality classes (PDLT). [P, RD§3.1] One sentence.

Links: none on the site.
Companion: M5, M10. Figures F1, F7.

### §8 When the spectrum moves (about 1,300)

**Job:** state the open problem honestly, and place the solved case inside it.

- Practice is not lazy. Lazy training of convolutional networks "degrades" performance (Chizat et al.). [A] Trained networks have better scaling exponents than their kernels (Vyas, Bansal and Nakkiran). [A] The kernel changes fast in the first epochs (Fort et al.). [A, D§4.3]
- The classical root of why adjustable features should matter (added 30 Nov 2026 at the author's request). Barron (1993) showed that networks with one hidden layer, whose inner weights are adjusted, approximate functions with a bounded first Fourier moment to integrated squared error of order $1/n$ in the number of units, whatever the input dimension $d$. In contrast, for "series expansions with n terms, in which only the parameters of linear combination are adjusted", the error "cannot be made smaller than order" $1/n^{2/d}$ "uniformly for functions satisfying the same smoothness assumption". [P for the abstract] A kernel method is of the second kind: its features are fixed. The modern form of the contrast is Ghorbani et al.'s: with nearly isotropic inputs kernel methods "suffer from the curse of dimensionality, while NNs can overcome it by learning the best low-dimensional representation". [A, D§4.2] Barron's theorem says that good weights exist. It does not say that training finds them, which is this section's question. One sentence in the essay, two at most.
- A parametrization "either admits feature learning or has an infinite-width training dynamics given by kernel gradient descent, but not both" (Yang and Hu). [P, D§4.2] So $L/n$ is one measure of distance from the kernel limit and the scaling of the network is another. [I, D§6.1]
- The two departures are one. In the kernel limit "no progressive sharpening occurs" (Cohen et al.). [P] Progressive sharpening is the top eigenvalue of a moving kernel, and the step size caps it. [I, D§B.4 item 5]
- What a theory would have to do: say how the spectrum moves. Four partial answers, one sentence each: other infinite-width limits (Mei, Montanari and Nguyen; Yang and Hu), kernels that rescale or adapt (Li and Sompolinsky; Seroussi, Naveh and Ringel), a mechanism stated directly (Radhakrishnan et al.), solvable linear networks (Saxe et al.). [A, D§4.6]
- **Proposal:** one paragraph on the Nexus preprint as an illustration that equal training loss can hide different solutions, with its status stated. [P for abstract, method and conclusion, D§5.5]
- **The classical theory that does speak to this regime is the computational one.** §1's second half returns. Gradient methods "can always simulate learning with statistical queries", and when gradients are imprecise relative to the batch "the power of SGD is equivalent to that of SQ learning" (Abbe et al., arXiv:2108.04190). [A] So lower bounds from Kearns's statistical-query model (1998) [C, Crossref] say what such training cannot learn in feasible time. The standard case is a sparse parity, "statistically easy but computationally hard": networks learn it after about $n^{O(k)}$ steps, which "nearly matches SQ lower bounds" (Barak et al., arXiv:2207.08799). [A] Under certain distributions sparse parities "are learnable via gradient decent [sic] on depth-two network" and "cannot be learned efficiently by linear methods" (Daniely and Malach, arXiv:2002.07400), and Simon et al. treat the hardness of parity for kernels. [A; P for Simon et al.'s abstract] For networks between the kernel regime and the unconstrained one, which functions are learnable is characterized only in special cases (Abbe et al., arXiv:2202.08658). [A] One paragraph.
- **The limit of the join, stated here.** For a trained network, §2's order is a code length for the weights that were found, and nothing shows that training descends a prior's order as kernel regression descends its spectrum. The link is an analogy. The nearest evidence is the reported correlation between what SGD finds and the Bayesian posterior under random weights (Mingard et al.). [A, D§3.3, §6.1]
- The kernel machinery returns once the kernel is the learned one (Wei, Hu and Steinhardt). [A, D§4.3] One sentence, as a hint of how the solved case may extend.

Links: WDAT:212 (Adam privileges a basis) only if Adam is mentioned.
Companion: M11, M12.

### §9 Closing: to what degree (about 400)

**Job:** answer the author's question in a paragraph, and hand off.

- Outdated: the class-level, distribution-free count as an explanation. Not outdated: the order, and the theorem as a characterization.
- The degree: by how far each cutoff falls inside the spectrum. Above every eigenvalue, the classical asymptotics hold. Inside, the modern theory applies. Where the spectrum moves, neither is finished.
- Hand-offs, one sentence each. To the Ruliad geometry essay: what a fixed point and a universality class are, for laws in place of distributions. To the interpretability synthesis: which regime a network was trained in decides what its features can be.

**Estimated total: about 10,300 words** with a 400-word opening (400 + 1,000 + 1,250 + 1,400 + 1,150 + 1,500 + 1,000 + 900 + 1,300 + 400). This fits under 11,000 with about 700 words of margin. The margin is now thin. If drafting runs long, cut first in §8 (the four partial theories of feature learning to two sentences) and in §6 (the paragraph on implicit bias), before considering the split.

**If it does not fit.** Split after §5. Essay one: opening, §1, §2, §3, a shortened §4, §5, a closing on generalization. Its use of the method is the renormalized ridge. Essay two: §4 in full, §6, §7, §8, a closing on training. Its uses are criticality and $L/n$. The companion page serves both.

### What later essays need this one to have established

Anchors the essay must contain so that later essays can link to them. **Proposal:** give each a stable heading id.

- *For the Ruliad geometry essay.* (a) The three ingredients of a renormalization group: a space of descriptions mapped to itself, a rescaling, a criterion for what is kept. (b) Fixed point, relevant, marginal and irrelevant, each with a worked case. (c) Universality class as the set of starting points that flow to one fixed point, shown by the central limit theorem. (d) The caution that a coarse-graining without the three ingredients is not a renormalization group, with depth as the example.
- *For the interpretability synthesis.* (a) The lazy and the feature-learning regimes, and that the choice between them is a matter of scaling and of depth over width. (b) Relevant and irrelevant, as that essay will apply them to subspaces. (c) If §6 keeps a sentence on it: that solutions found by training lie in one basin up to permutation of neurons (Entezari et al.; Ainsworth et al.) [A, D§5.2], which is WDAT:216's symmetry.
- This essay makes no claim about what is real, about stability under a change of law, or about features that survive retraining.

---

## 4. The teaching sequence for the renormalization group

Placed in §3, immediately before the first use in §4. Two worked examples there, one more in §7, one on the companion page. The section opens on the question it answers (T0), so the reader knows what the tool is for before the first spin appears.

| Step | Where | Example | What it teaches |
|---|---|---|---|
| T0 | §3, first paragraph | §2's question restated: what remains of a description when detail it cannot resolve is summed out | What the method is for, before any physics. Names the three uses to come. |
| T1 | §3 | Decimation of the Ising chain, $\tanh J'=\tanh^2 J$ | A step that returns a description of the same form. A flow. Two fixed points, one stable. |
| T2 | §3 | Add in pairs and rescale by $\sqrt2$ | Rescaling. The Gaussian as a fixed point. Relevant (the mean), marginal (the variance), irrelevant (higher cumulants). Universality. |
| T3 | §4 | Width as the number of terms in the sum | First use: the Gaussian process limit is T2. |
| T4 | §5 | The ridge left by unresolved modes | Second use: what "integrating out" leaves behind. |
| T5 | §7 | The kernel recursion of a random network | T1 again on a second map. Linearizing at a fixed point gives a length, here a depth. Criticality. |
| T6 | §7 | A deep linear network's fourth cumulant | Third use: one coupling, irrelevant in width and relevant in depth. |

Choices and their reasons. All proposals.

- **Decimation before the central limit theorem.** The chain shows the step most literally: variables are summed out and the same kind of object remains. The central limit theorem then adds rescaling and the three-way classification, which the chain's one coupling cannot show.
- **Both maps are one-dimensional**, so a reader can iterate them on a calculator and the essay can draw them as cobweb diagrams (F1).
- **The mean as the relevant direction.** Under add-and-rescale the mean grows by $\sqrt2$ per step, the variance is unchanged, the third cumulant shrinks by $\sqrt2$ and the fourth by 2. A relevant direction must be tuned to stay at the fixed point, which is what the critical initialization of T5 does. [I: to be derived on the companion]
- **The teaching stays in one section.** An alternative was considered: move the central limit theorem step (T2) to the head of §4, where it is used at once, and leave "integrating out" to §5, where T4 already sits. That would shorten the wait between teaching and first use from about 1,400 words to about 800. It would cost about 150 words of re-entry in §4. It would also break up the one section that holds fixed point, relevant and irrelevant, universality and the three ingredients together, which is the anchor the Ruliad geometry essay will link to. Not adopted. The opening move (T0) and §3's closing sentence toward §4 do the same work for about 150 words. Say if the split is preferred.
- **No momentum shells, no field theory, no epsilon expansion.** The essay teaches the idea and three uses. A sentence may say that physics does the same with fields.
- **For T5, a ReLU network.** Its variance recursion is linear, so criticality is the familiar initialization with weight variance $2/\text{fan-in}$. [U: the closed forms are recalled and must be worked from Schoenholz et al. and PDLT chapter 5]

---

## 5. The companion page

Order follows the essay. "Work from the paper" marks a derivation the dossier holds only from an abstract or a contents page.

| # | Derivation | Serves | Status |
|---|---|---|---|
| M1 | Finite-class bound and the description-length bound, by Hoeffding and a weighted union bound | §1, §2 | Statement read (SSBD) [P]. Short. |
| M2 | Random labels force Rademacher complexity near 1 | §1 | [P]. Three lines. |
| M3 | Decimation of the Ising chain | §3 | Standard. Derive. |
| M4 | The central limit theorem as a fixed point; cumulant scaling | §3 | Derive independently. Jona-Lasinio is [A] only. |
| M5 | The kernel recursion of a random network; fixed point; depth scale; criticality | §7 | **Work from the papers** (Schoenholz et al., Poole et al. [A]; PDLT ch. 5 partly read). |
| M6 | The tangent kernel: $\dot f=-\Theta(f-y)/n$; linear dynamics; why the kernel is constant at infinite width, as a sketch | §4 | **Work from the papers** (Jacot et al. abstract only; Lee et al. [A]). |
| M6b | Kernel regression as the posterior mean of a Gaussian process; the interpolant of least displacement; the prior cost $\sum_i c_i^2/(2\lambda_i)$ | §4 | Standard. Derive. Cite Kanagawa et al. [P for abstract and introduction]. |
| M7 | The three exact roles of the Gram matrix: PL constant, rates, sharpness | §4, §6 | Done: D§B.2. Reviewed. |
| M8 | Learnability: the exact sum rule, the exact cavity form, the universality step, the equation for $\kappa$; test risk; double descent; the condition for benign overfitting | §5 | Sum rule, cavity form and the $\kappa$ equation done: D§B.2, B.3. **Work from the papers** for test risk (Simon et al. §4 read; derivation not) and for Bartlett et al.'s condition [A]. |
| M8b | The divergence of the Gaussian-process posterior from its prior, in terms of the Gram spectrum and the total learnability | §5 | Derived for this outline and checked numerically. Check against Seeger 2002 [abstract only]. |
| M9 | One Wilsonian step for Gaussian-process regression: integrate out a mode, watch the ridge shift | §5 | **Work from the paper** (Howard et al.: abstract and introduction only). |
| M10 | The fourth cumulant of a deep linear network grows as $L/n$ | §7 | **Work from the book** (PDLT ch. 3: contents only). |
| M11 | Lazy and rich: the scaling argument; a diagonal linear network | §8 | **Work from the papers** (Chizat et al., Woodworth et al. [A]). Optional. |
| M12 | Implicit bias: the minimum-norm interpolant; the max-margin direction, sketched | §6 | First part standard. Second: **work from the paper** (Soudry et al. [A]). Optional. |
| M13 | The stability threshold for a quadratic; self-stabilization from the cubic term, sketched | §6 | First part done (D§B.2). Second: **work from the paper** (Damian et al. [A]). |
| M14 | The modified loss of a finite step | §6 | **Work from the paper** (Smith et al.: abstract only; take the coefficient from the paper). Optional. |

**Proposal on size.** M3 to M10 (with M6b and M8b) and M13 are the core. M1 and M2 are a short opening section. M11, M12 and M14 are optional and should be dropped first if the page nears 10,000 words. The conditions and failure cases of D§B.3 belong on the companion in full, since the essay will state the bridge between the two spectra in one careful sentence.

**Not on the companion:** PAC-Bayes (DEMON-M §12.2), Laplace's method and flat minima (DEMON-M §12.4), the overdamped limit (DEMON-M §7), the H-theorem (DEMON-M §9.7). Link to each.

---

## 6. Figures

All proposals. One script, `scripts/figures/<slug>.py`, in the manner of `scripts/figures/demon_is_a_learner.py`.

| # | Figure | Shows | Section |
|---|---|---|---|
| F1 | Two cobweb diagrams side by side: $\tanh J'=\tanh^2J$, and the correlation map of a random network below, at and above criticality | A flow and its fixed points, twice. At criticality the staircase never arrives. | §3, §7 |
| F2 | A skewed distribution under repeated add-and-rescale, with its third and fourth cumulants on a log axis | Irrelevant directions dying at their own rates. | §3 |
| F3 | Learnability against mode index for several sample sizes on a power-law spectrum: simulated points on the curve $\lambda_i/(\lambda_i+\kappa)$, with $\kappa$ marked | The soft cutoff moving down the spectrum as $n$ grows. The centre of the essay. | §5 |
| F4 | Test error against $n$ at fixed number of features, with and without a ridge, from the same formula | Double descent as a consequence of §5, not a separate mystery. | §5 |
| F5 | One spectrum on a log axis with three marks: $1/t$, $\kappa$, $2/\eta$ | The cutoffs on one axis, two from below and one from above. | §6 |
| F6 | Full-batch gradient descent on a small network at three step sizes: sharpness against step with the lines $2/\eta$, and the loss with its running mean | The edge of stability, and the time-average that restores a first-order law. | §6 |
| F7 | Excess kurtosis of a deep linear network's output against $L/n$ for several widths and depths | Collapse onto one curve: the coupling is the ratio. | §7 |

Notes for whoever builds them.

- F3 and F4 can reuse the checks of D§B.6, which were run from scratch scripts that are not in the repository. They must be rewritten under `scripts/figures/`.
- F6 needs a task that shows progressive sharpening. The smooth toy problem of D§B.6 does not. The reviewer of D§B.8 saw it with noisy targets at width 16. [S]
- F3 can be drawn a second time from the real-data check of §7a: the same plot for the ReLU tangent kernel on MNIST.

---

## 7. Before drafting

**Sources the essay leans on that were read only as abstracts, in priority order.** Each should be read at least in its main results before the section that cites it is drafted.

1. Jacot, Gabriel and Hongler, arXiv:1806.07572. §4 rests on it.
2. Simon et al., arXiv:2110.03922, beyond the introduction and §4.1: the derivation of test risk, and their experiments on real kernels. §5.
3. Bartlett, Long, Lugosi and Tsigler, arXiv:1906.11300, and Belkin et al., arXiv:1812.11118. §5.
4. Schoenholz et al., arXiv:1611.01232; Poole et al., arXiv:1606.05340; PDLT chapter 5 in full. §7 and T5.
5. PDLT chapter 3 (deep linear networks) and the appendix on the optimal aspect ratio, known from the contents only. §7 and T6.
6. Howard et al., arXiv:2405.06008, the calculation. §5 and M9.
7. Cohen et al., arXiv:2103.00065, in full; Damian, Nichani and Lee, arXiv:2209.15594; Cohen, Damian et al., arXiv:2410.24206, beyond the introduction. §6.
8. Chizat, Oyallon and Bach, arXiv:1812.07956; Yang and Hu, arXiv:2011.14522, beyond abstract and caption. §4, §8.
9. Vyas, Bansal and Nakkiran, arXiv:2206.10012; Fort et al., arXiv:2010.15110. §8.
10. Bordelon, Canatar and Pehlevan, arXiv:2002.02561; Canatar et al., arXiv:2006.13198, beyond one passage; Atanasov et al., arXiv:2405.00592, beyond the introduction. §5.
11. Dziugaite and Roy, arXiv:1703.11008; Lotfi et al., arXiv:2312.17173 and arXiv:2407.18158; Finzi et al., arXiv:2504.15208. §2. No bound's value is to be quoted before this.
12. Nagarajan and Kolter, arXiv:1902.04742, the constructions; Negrea, Dziugaite and Roy, arXiv:1912.04265. §1.
13. Wilson, arXiv:2503.02113, the section on what is distinctive of deep learning. §2.
14. Hanin and Nica, arXiv:1909.05989. §7.
15. Bartlett, Harvey, Liaw and Mehrabian, arXiv:1703.02930. §1.
16. Soudry et al., arXiv:1710.10345; Smith et al., arXiv:2101.12176; Andriushchenko et al., arXiv:2302.07011, beyond the introduction. §6.
17. The Nexus preprint, arXiv:2604.09258, its experiments and its venue, if §8 keeps the paragraph.
18. Lee et al., arXiv:1711.00165 and arXiv:1902.06720. §4.
19. Li and Sompolinsky; Seroussi, Naveh and Ringel; Radhakrishnan et al.; Mei, Montanari and Nguyen; Saxe et al. beyond one passage. One sentence each in §8, so a careful reading of each abstract's claim against its results section is enough.
20. Kanagawa et al., arXiv:1807.02582, sections 3 and 4 (regression and the Karhunen–Loève expansion); Seeger, JMLR 3 (2002) 233–269; Kimeldorf and Wahba 1970, not opened. §4 and §5, for the join between the prior and the spectrum.
21. For the roots added on 30 Nov 2026: Schapire, Freund, Bartlett and Lee 1998, and Breiman's 1995 note, both known here only through Belkin's survey; Wyner et al., arXiv:1504.07676; Zhang 2005; Caponnetto and De Vito 2007; Craven and Wahba 1978; Atanasov et al.'s section on degrees of freedom, read in part. §2 and §5.
22. Barron 1993 beyond its abstract, for the exact class of functions and the form of the lower bound. §8.
23. For the computational half: SSBD chapter 8 in full; Valiant 1984; Kearns 1998; Abbe et al., arXiv:2108.04190; Barak et al., arXiv:2207.08799; Daniely and Malach, arXiv:2002.07400; Abbe et al., arXiv:2202.08658. All abstracts or less. §1 and §8.

**The two unchecked items of D§8.**

- *The Silverstein identification.* D§B.3 identifies $1/\kappa$ with the Stieltjes transform of $K/n$ at $-\delta/n$. The reviewer confirmed it by derivation. No reference was checked. Check it against a random-matrix text or against Atanasov et al.'s own statement before the companion asserts it.
- *Kernels on real data.* Checked on 27 Nov 2026: see §7a. Both the learnability prediction and the trace form of $\kappa$ held on MNIST for a ReLU tangent kernel and two Gaussian kernels. Still unchecked: a second dataset, and the empirical kernel of a trained network.

**Sources added on 30 Nov 2026** (not in either dossier). "Crossref" means the record was checked.

| Source | Identifier | Read |
|---|---|---|
| Belkin, "Fit without fear" | arXiv:2105.14368v1 | §3.3 passage, in addition to the abstract |
| Schapire, Freund, Bartlett and Lee, "Boosting the margin" | Ann. Statist. 26 (1998) 1651–1686, doi:10.1214/aos/1024691352, Crossref | not opened |
| Wyner, Olson, Bleich and Mease, "Explaining the Success of AdaBoost and Random Forests as Interpolating Classifiers" | arXiv:1504.07676 | abstract |
| Zhang, "Learning Bounds for Kernel Regression Using Effective Data Dimensionality" | Neural Comput. 17 (2005) 2077–2098, doi:10.1162/0899766054323008, Crossref | not opened |
| Craven and Wahba, "Smoothing noisy data with spline functions" | Numer. Math. 31 (1978) 377–403, doi:10.1007/BF01404567, Crossref | not opened |
| Atanasov, Zavatone-Veth and Pehlevan | arXiv:2405.00592v4 | the passage defining the soft dimensionality, in addition to the introduction |
| Bartlett, Montanari and Rakhlin | arXiv:2103.09177v1 | one further passage (self-induced regularization) |
| Kearns, "Efficient noise-tolerant learning from statistical queries" | J. ACM 45 (1998) 983–1006, doi:10.1145/293347.293351, Crossref | not opened |
| Kearns and Valiant, "Cryptographic limitations on learning Boolean formulae and finite automata" | J. ACM 41 (1994) 67–95, doi:10.1145/174644.174647, Crossref | not opened |
| Schapire, "The strength of weak learnability" | Mach. Learn. 5 (1990) 197–227, doi:10.1007/BF00116037, Crossref | not opened |
| Blum and Rivest, "Training a 3-node neural network is NP-complete" | Neural Netw. 5 (1992) 117–127, doi:10.1016/S0893-6080(05)80010-3, Crossref | not opened |
| Abbe, Kamath, Malach, Sandon and Srebro, "On the Power of Differentiable Learning versus PAC and SQ Learning" | arXiv:2108.04190v2 | abstract |
| Barak et al., "Hidden Progress in Deep Learning: SGD Learns Parities Near the Computational Limit" | arXiv:2207.08799 | abstract |
| Daniely and Malach, "Learning Parities with Neural Networks" | arXiv:2002.07400v2 | abstract |
| Abbe, Boix-Adserà and Misiakiewicz, "The merged-staircase property" | arXiv:2202.08658 | abstract |
| Barron, "Universal approximation bounds for superpositions of a sigmoidal function" | IEEE Trans. Inf. Theory 39 (1993) 930–945, doi:10.1109/18.256500, Crossref; read in the author's online copy | abstract |
| Gardner; Seung, Sompolinsky and Tishby | doi:10.1088/0305-4470/21/1/030; doi:10.1103/PhysRevA.45.6056, Crossref | not opened |
| Kanagawa, Hennig, Sejdinovic and Sriperumbudur | arXiv:1807.02582 | abstract, introduction (added 27 Nov) |

Left out on purpose: online mistake bounds, and inductive inference in Gold's sense. They are classical learning theory too. Neither bears on the spine. Say if either should come in. Solomonoff's half of inductive inference is on the site in *Before the Search Settles* and is linked from §2, not retold. Approximation theory comes in only as the one sentence on Barron in §8.

**Also open from the dossiers.**

- The statistical mechanics of learning before 2017 was not searched (D§8). Settled on 30 Nov 2026: the author pointed to the earlier essays, and §5 links to DEMON-M §12 and to *Every Layer a Store*. A search of the site finds the toolbox, the cavity method and Hopfield's capacity there. It does not find Gardner (J. Phys. A 21 (1988) 257–270) or Seung, Sompolinsky and Tishby (Phys. Rev. A 45 (1992) 6056–6091) by name. [C, Crossref, for both] **Proposal:** one clause in §5 naming them as the origin of learning curves computed for the typical case, and nothing more.
- T5's closed forms are recalled, not read.
- Kopitkov and Indelman 2020, cited through Cohen et al., was not opened.

---

## 7a. The real-data check (run 27 Nov 2026)

Run at the author's request. It tests D§B.3 on real data: whether learnability follows $\lambda_i/(\lambda_i+\kappa)$, and whether $\kappa$ equals $1/\operatorname{tr}(K+\delta)^{-1}$.

**Setup.**

- Data: MNIST training images, each scaled to unit norm. A random subset of $M$ images with the uniform measure stands for the population, $M=6{,}000$ unless stated.
- Kernels, each with unit diagonal: the infinite-width tangent kernel of a fully connected ReLU network with three hidden layers, computed from the arc-cosine recursion [U: the recursion was written from memory; the matrix it gave was positive definite]; a Gaussian kernel of width 0.5; a Gaussian kernel of width 2, which is very smooth; a Gaussian kernel of width 0.15, which is close to the identity.
- Population eigenvalues $\lambda_i$ and eigenfunctions from the eigendecomposition of the $M\times M$ kernel matrix. Training sets of $n=100$, 300, 1,000 drawn without replacement, 4 to 8 draws each. Ridge zero, and small values up to $10^{-1}$, in the convention $(K+\delta)^{-1}$.
- Measured: the learnability of every mode, $\hat L_i=\lambda_i\zeta_i^\top(K+\delta)^{-1}\zeta_i$; the threshold each mode implies, $\lambda_i(1-\hat L_i)/\hat L_i$; and $\hat\kappa=1/\operatorname{tr}(K+\delta)^{-1}$.

**Results at zero ridge.** Errors and thresholds are over the modes whose predicted learnability lies between 0.05 and 0.95.

| Kernel | $n$ | Mean error of predicted learnability | Per-mode threshold over $\kappa$: 10%, median, 90% | $\hat\kappa/\kappa$ | $\mu_{\mathrm{PL}}/\hat\kappa$ |
|---|---|---|---|---|---|
| ReLU tangent kernel | 100 | 0.014 | 0.83, 1.00, 1.22 | 1.00 | 0.47 |
| ReLU tangent kernel | 300 | 0.008 | 0.92, 1.04, 1.19 | 1.01 | 0.34 |
| ReLU tangent kernel | 1,000 | 0.011 | 0.83, 1.01, 1.13 | 1.15 | 0.31 |
| ReLU tangent kernel, $M=12{,}000$ | 1,000 | 0.005 | 0.97, 1.05, 1.14 | 1.05 | 0.32 |
| Gaussian, width 0.5 | 100 | 0.014 | 0.81, 0.99, 1.21 | 0.99 | 0.37 |
| Gaussian, width 0.5 | 300 | 0.008 | 0.91, 1.05, 1.21 | 0.96 | 0.18 |
| Gaussian, width 0.5 | 1,000 | 0.013 | 0.80, 1.02, 1.16 | 1.04 | 0.11 |
| Gaussian, width 2 | 100 | 0.020 | 0.79, 1.00, 1.28 | 0.89 | 0.22 |
| Gaussian, width 2 | 300 | 0.013 | 0.88, 1.03, 1.20 | 0.85 | 0.14 |
| Gaussian, width 2 | 1,000 | 0.012 | 0.89, 1.04, 1.17 | 0.89 | 0.08 |
| Gaussian, width 0.15 | 300 | 0.026 | 0.57, 1.18, 3.44 | 1.05 | 0.77 |
| Gaussian, width 0.15 | 1,000 | 0.063 | 0.56, 1.09, 2.81 | 1.20 | 0.59 |

For the ReLU tangent kernel at $n=300$, modes 1, 10, 50, 100, 200, 500: measured 0.997, 0.865, 0.507, 0.308, 0.192, 0.084; predicted 0.997, 0.861, 0.514, 0.312, 0.179, 0.088. Top three Gram eigenvalues over $n$ at $n=1{,}000$: 0.398, 0.0256, 0.0209 against population 0.396, 0.0258, 0.0204. The exact sum rule held to $10^{-10}$ in every run. A ridge of $10^{-3}$ changed nothing visible for the kernels of unit scale, and a ridge of $10^{-1}$ moved $\hat\kappa/\kappa$ toward 1 in most settings.

**What it shows.**

1. **Eigenlearning's prediction holds on this data.** For the three ordinary kernels the predicted learnability is within about 0.01 to 0.02 of the measured one, and the per-mode thresholds lie within about 20 percent of one $\kappa$. Gaussian universality is a good description here, as Simon et al. and Wei, Hu and Steinhardt report for their own experiments. [P for Simon et al.'s "experimentally-validated"; A for Wei et al.; D§4.3, §4.4, §B.3]
2. **The trace form of $\kappa$ holds within about 15 percent at zero ridge.** D§B.3 records an order-of-magnitude failure for nearly coincident sample points, and this outline expected it might appear here. It did not. Unit-norm MNIST images do not nearly coincide, and the smallest Gram eigenvalue stayed well away from zero. The very smooth kernel gave the largest gap, $\hat\kappa$ low by 11 to 15 percent.
3. **A finite population inflates $\hat\kappa$.** The ratio $\hat\kappa/\kappa$ grew with the fraction of the population used for training: 1.05 at $n/M=1/12$, 1.15 at $1/6$, 1.28 at $1/4$ (ReLU tangent kernel, $n=3{,}000$ of $12{,}000$). This is an effect of drawing without replacement from a finite set that stands for the distribution. It is not a failure of the formula.
4. **A kernel near the identity is the bad case.** With width 0.15 nothing is resolved, the thresholds scatter by a factor of five, and the prediction errs by 0.03 to 0.06. The top Gram eigenvalue over $n$ is two to six times the population value, as in the isotropic synthetic case of D§B.6.
5. **The PL constant and $\kappa$.** The ratio $\mu_{\mathrm{PL}}/\hat\kappa$ ran from 0.08 to 0.47 for the ordinary kernels: the same order, as for Gaussian features, and drifting down as $n$ grows.

**Consequence for the essay.** §5 may state the bridge with more confidence than D§B.7 allowed: for standard kernels on image data the single threshold and its trace form both hold to within the scatter above. The conditions of D§B.3 stay on the companion page, with its synthetic failure cases, since a dataset of nearly coincident points or a model with barely more parameters than samples would still break the trace form.

**Limits of the check.** One dataset. The population is itself a sample of 6,000 or 12,000 images. The kernels are analytic, not the empirical kernel of a trained network. Test risk was not checked, only learnability. Four to eight draws per setting. The scripts are outside the repository and are not committed.

---

## 8. Open questions for the author

Each has a default, so drafting can proceed without an answer. Questions the decisions above settled are dropped (the spine; one essay or two; the check of the identity).

1. **Title.** Default: *How Far the Data Reaches*.
2. **Opening.** Default: the shuffled labels. The alternative that would change the essay's shape is the dial, which puts optimization first.
3. **Position on Wilson.** Default: agree that the order was always in the theory, and keep the critics' point that a bound on a stand-in does not explain why training finds a compressible solution. The essay then says that the explanation is what §4 to §8 are after.
4. **How much of the essay the solved case may take.** Default: §4 to §6, about a third of the words, with a signpost at the start of §4 and a turn at §8.
5. **Order of the two teaching examples.** Default: decimation first, then the central limit theorem.
6. **Optimization beyond the edge of stability.** Default: one paragraph on implicit bias, nothing on saddle points, and mode connectivity only as the sentence that the interpretability synthesis can link to.
7. **The Nexus paragraph.** Default: keep it in §8 as an illustration, name it as an unreviewed preprint, and drop it if its experiments do not hold up on reading.
8. **The two older claims from the renormalization dossier.** "Depth is not the scale" has a paragraph in §3 by default. "Relevance is a bottleneck with the far side as the label" (RD§4.4, T2) is left out by default: it belongs with DEMON's material on relevant memory and would lengthen §3. Say if it should come in as a box.
9. **The real-data check.** Answered on 27 Nov 2026: the author asked for it, and §7a has the result. Remaining choice: whether F3 shows the synthetic spectrum, the MNIST kernel, or both. Default: both, side by side.
10. **Companion page.** Default: a new page with its own numbering, core derivations M3 to M10 and M13.
11. **A sentence of history** on the statistical mechanics of learning. Answered on 30 Nov 2026: the earlier essays carry it, and §5 links to them. Remaining choice: whether to add one clause naming Gardner and Seung, Sompolinsky and Tishby, whom the site does not yet cite. Default: add the clause.
12. **Displayed mathematics in the essay.** Default: as in *The Demon Is a Learner*: the recursion of T1, the scaling of cumulants, the kernel dynamics, the equation for $\kappa$ and the learnability, the stability threshold. Everything else on the companion.
13. **The divergence formula of §5.** Default: one sentence in the essay saying that in the solved case the complexity term of §2's bound is a function of the same spectrum, with the formula on the companion page.
14. **Teaching in one section or split.** Default: one section with an opening move, as recorded in part 4.
15. **§2's title.** Default: "The order that survived, and the spectrum beside it". The alternative keeps the adopted phrase alone as the title and brings the spectrum in as the section's second half.
16. **How much of the computational half.** Default: one short paragraph in §1 and one in §8. It could carry a section of its own, at the cost of the ceiling.
17. **Approximation theory.** Answered on 30 Nov 2026: the author asked for the sentence on Barron's theorem, and §8 has it.
