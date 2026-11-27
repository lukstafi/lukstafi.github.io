# Dossier: deep learning theory

Status: research pass, 27 Nov 2026, for the entry "Deep learning theory" in `future-post-ideas.md`. Nothing here is essay prose. No essay is drafted. The file is uncommitted.

Scope, in the author's words: "things like the neural tangent kernel, possibly some results from optimization theory, explaining why and to what degree old-school machine learning theory seems outdated (VC dimension, PAC etc.)", and "Teaching the renormalization group is a value of its own if we can make any use of it."

Recommendation in brief (argued in §6 and §7).

- **Spine.** Classical theory gave a hypothesis class one number. The theory that works gives a spectrum and asks where each resource cuts it: the number of samples, the training time, the step size, the width. The renormalization group is the calculus of a moving cutoff, so the essay can teach it and then use it. This keeps the proposed spine (counting gives way to ordering) after two corrections, stated in §6.1.
- **Form.** One essay with a mathematics companion page, on the model of *The Demon Is a Learner*. The scope read at full strength would run past 11,000 words. The fallback is two essays split between generalization and training. Confidence in "one essay plus companion" is about 60 percent.

Companion dossier: `renormalization-deep-learning-dossier.md`, cited below as **RD** with its section numbers. Nothing from it is repeated here.

## Evidence labels

As in RD.

- **[P]** read in the primary text during this pass. A quotation or a location is given.
- **[P\*]** seen in the primary text only as a search hit. Recheck before relying on it.
- **[A]** abstract only.
- **[C]** citation only. The bibliographic record was confirmed.
- **[S: source]** second-hand, reported by the named source.
- **[I]** inferred: this dossier's reasoning.
- **[U]** unverified: from memory.

"Crossref" after a reference means its record was checked for that DOI. Quotations come from the arXiv versions named in §10. A quotation that begins mid-sentence in its source may be capitalized here, and inline mathematics inside a quotation is retypeset. Appendix A says how the reading was done.

## Legend

DEMON = *The Demon Is a Learner*; DEMON-M = its mathematics page; BOOK = *The Bookmaker Is a Learner*; BSS = *Before the Search Settles*; ONT = *An Ontology That Pays for Itself*; WDAT = *What a Description Answers To*. Numbers after a colon are line numbers in the `.md` source.

SSBD = Shalev-Shwartz and Ben-David, *Understanding Machine Learning* (2014). PDLT = Roberts, Yaida and Hanin, *The Principles of Deep Learning Theory*. NTK = neural tangent kernel. PL = Polyak–Łojasiewicz. EoS = edge of stability.

---

## 1. Where the site already touches this

All [P] in the site's files. The search covered VC dimension, PAC, tangent kernel, double descent, overparameterization, implicit bias, generalization bound and regret, and the neighbouring terms listed in Appendix A.

**Present.**

1. **PAC-Bayes.** DEMON-M:295–297 (§12.2) states Catoni's bound and reads its right side as a free energy with temperature $1/\lambda$. DEMON-M:293 derives weight decay and a width term from $D(q\|p_0)$ for Gaussians.
2. **Occam factor, BIC, flat minima.** DEMON-M:317–327 (§12.4). Laplace's method gives MacKay's Occam factor and Schwarz's $\frac d2\ln N$. The flat-minima argument is "the same computation", with Dinh et al.'s caveat: "Width alone is not the invariant, and width measured against a prior is."
3. **Two-part codes.** DEMON:108 identifies Zurek's sum with the minimum description length principle. ONT:49–51 uses code length to choose an ontology.
4. **Solomonoff's prior and dominance.** BSS:45–49. "For every computable probability $\mu$ over sequences, $M(x)\ge 2^{-K(\mu)}\mu(x)$", and "this is a regret bound".
5. **Regret.** BOOK:109–122. Hedge, its regret of at most $\log n/\eta$ plus a term growing with $\eta$, and the identity of the logarithmic market scoring rule with Hedge.
6. **The bottleneck bound.** DEMON:148. Kawaguchi et al.'s bound on the generalization gap by $I[X,Z\mid Y]$.
7. **Gradient descent as overdamped motion.** DEMON:25–58. The loss as a Lyapunov function, the PL condition and its consequences, and one sentence, at DEMON:38, that is the tangent-kernel regime without the name: "Wide neural networks satisfy it in a ball around their initialization" (Liu, Zhu and Belkin).
8. **Stochastic gradient noise.** DEMON:42–44. The diffusion model of SGD (Li, Tai and E), and Chaudhari and Soatto's result that SGD does not settle into the Gibbs distribution.
9. **Momentum, Nesterov, Wasserstein flow, mirror descent and the Fisher drag.** DEMON:46–58.
10. **Slow manifolds.** DEMON-M:21–35 (§7). Tikhonov's theorem and the elimination of a fast variable. §5.3 below uses it.
11. **Mean field and phase transitions.** DEMON-M:381–393 (§12.9).
12. **The permutation symmetry of neurons.** WDAT:216. §5.2 below connects it to mode connectivity.

**Absent.** VC dimension, PAC learning and uniform convergence. Fitting random labels, double descent, benign overfitting. Non-vacuous bounds for networks. The tangent kernel, lazy training, mean-field and feature-learning limits, finite-width corrections. Learning curves and spectral bias. Saddle points, mode connectivity, implicit bias, the edge of stability. Block spins, fixed points, relevant operators (RD §1).

**One sentence the new essay would qualify.** DEMON:36: "The loss decreases along every trajectory, so it serves as a Lyapunov function". That is true of gradient flow. Full-batch gradient descent on networks at practical step sizes runs where the loss "behaves non-monotonically over short timescales" (Cohen et al. 2021, §5.3). The essay should say so without contradicting DEMON: the first-order law is recovered for the time-averaged trajectory.

---

## 2. A map of the three areas

For orientation. Each line is argued in §3 to §5.

| | Settled | Contested | The site has |
|---|---|---|---|
| Classical theory | What VC and PAC guarantee. That uniform bounds over the class are vacuous for networks. That non-vacuous bounds exist through a prior or a code. | Whether anything needed rethinking. Whether the surviving bounds explain. Which complexity measure predicts. | PAC-Bayes, Occam factor, MDL, Solomonoff, regret |
| Tangent kernel | The infinite-width kernel limit. That it learns no features. Learning curves of kernel regression. | How far practical networks are from the limit. What a theory of feature learning looks like. | One sentence (PL near initialization) |
| Optimization | Convergence when overparameterized. Saddles are escaped. Implicit bias in simple models. The edge of stability as a phenomenon. | Flatness and generalization. Whether stochasticity matters. Why Adam wins on transformers. | Overdamped law, PL, SGD noise, flat minima and their caveat |

---

## 3. Area 1: classical learning theory and what became of it

### 3.1 What the classical theory guarantees

S. Shalev-Shwartz and S. Ben-David, *Understanding Machine Learning: From Theory to Algorithms*, Cambridge University Press 2014, [doi:10.1017/CBO9781107298019](https://doi.org/10.1017/CBO9781107298019) (Crossref). Read from the authors' online copy: Definition 3.1, Theorems 6.7 and 6.8, the opening of chapter 7, Theorem 7.7. [P]

- **PAC learnability** (Definition 3.1). A class is PAC learnable if there is a sample size $m_{\mathcal H}(\epsilon,\delta)$ and an algorithm such that "for every distribution D over X, and for every labeling function", given that many examples, the algorithm returns a hypothesis with error at most $\epsilon$ with probability at least $1-\delta$. The quantifier over every distribution is the definition's strength and its weakness.
- **The fundamental theorem** (Theorem 6.7). For binary classification with the 0–1 loss the following are equivalent: the class "has the uniform convergence property"; "any ERM rule is a successful agnostic PAC learner"; the class is agnostic PAC learnable; it is PAC learnable; any ERM rule is a successful PAC learner; the class "has a finite VC-dimension".
- **The quantitative version** (Theorem 6.8). With VC dimension $d$, the sample complexity of agnostic PAC learning lies between $C_1\frac{d+\log(1/\delta)}{\epsilon^2}$ and $C_2\frac{d+\log(1/\delta)}{\epsilon^2}$. "Not only does the VC-dimension characterize PAC learnability; it even determines the sample complexity."
- **The nonuniform half** (chapter 7). "Nonuniform learnability" lets the sample size depend on the hypothesis competed against. It yields structural risk minimization and, for countable classes, minimum description length. Theorem 7.7: for a prefix-free description language, with probability more than $1-\delta$, for all $h$ at once, $L_D(h)\le L_S(h)+\sqrt{\frac{|h|+\ln(2/\delta)}{2m}}$, where $|h|$ is the length of the description. "The MDL paradigm gives a formal justification to a philosophical principle of induction called Occam's razor."

So the standard textbook of the classical theory already contains both a count and an order. [I]

Original sources, record only: L. G. Valiant, "A theory of the learnable", Commun. ACM 27 (1984) 1134–1142, [doi:10.1145/1968.1972](https://doi.org/10.1145/1968.1972). V. N. Vapnik and A. Ya. Chervonenkis, "On the Uniform Convergence of Relative Frequencies of Events to Their Probabilities", Theory Probab. Appl. 16 (1971) 264–280, [doi:10.1137/1116025](https://doi.org/10.1137/1116025). A. Blumer, A. Ehrenfeucht, D. Haussler and M. K. Warmuth, "Occam's Razor", Inf. Process. Lett. 24 (1987) 377–380, [doi:10.1016/0020-0190(87)90114-1](https://doi.org/10.1016/0020-0190(87)90114-1), and "Learnability and the Vapnik-Chervonenkis dimension", J. ACM 36 (1989) 929–965, [doi:10.1145/76359.76371](https://doi.org/10.1145/76359.76371). D. A. McAllester, "PAC-Bayesian model averaging", COLT 1999, 164–170, [doi:10.1145/307400.307435](https://doi.org/10.1145/307400.307435). P. L. Bartlett, "The sample complexity of pattern classification with neural networks: the size of the weights is more important than the size of the network", IEEE Trans. Inf. Theory 44 (1998) 525–536, [doi:10.1109/18.661502](https://doi.org/10.1109/18.661502). All [C], Crossref.

### 3.2 The evidence that uniform bounds are vacuous for networks

- **The count is too large.** P. L. Bartlett, N. Harvey, C. Liaw and A. Mehrabian, "Nearly-tight VC-dimension and pseudodimension bounds for piecewise linear neural networks", [arXiv:1703.02930](https://arxiv.org/abs/1703.02930). For $W$ weights and $L$ layers, "the VC-dimension is $O(WL\log(W))$", with examples at $\Omega(WL\log(W/L))$. [A] With more weights than examples, Theorem 6.8 then promises nothing. [I]
- **Random labels.** C. Zhang, S. Bengio, M. Hardt, B. Recht and O. Vinyals, "Understanding deep learning requires rethinking generalization", ICLR 2017, [arXiv:1611.03530](https://arxiv.org/abs/1611.03530). Read: abstract, §1, the passage on Rademacher complexity. "Deep neural networks easily fit random labels." Since they fit random labels, "we expect that $\hat{\mathfrak R}_n(\mathcal H)\approx 1$ for the corresponding model class". "This is, of course, a trivial upper bound on the Rademacher complexity that does not lead to useful generalization bounds in realistic settings. A similar reasoning applies to VC-dimension". The observations "rule out all of VC-dimension, Rademacher complexity, and uniform stability as possible explanations for the generalization performance of state-of-the-art neural networks." Explicit regularization does "not adequately explain the generalization error". [P] The journal version: "Understanding deep learning (still) requires rethinking generalization", Commun. ACM 64 (2021) 107–115, [doi:10.1145/3446776](https://doi.org/10.1145/3446776) (Crossref). [C]
- **Double descent.** M. Belkin, D. Hsu, S. Ma and S. Mandal, "Reconciling modern machine-learning practice and the classical bias–variance trade-off", PNAS 116 (2019) 15849–15854, [doi:10.1073/pnas.1903070116](https://doi.org/10.1073/pnas.1903070116) (Crossref), arXiv:1812.11118. The "double descent" curve "subsumes the textbook U-shaped bias-variance trade-off curve by showing how increasing model capacity beyond the point of interpolation results in improved performance." [A] P. Nakkiran et al., "Deep Double Descent: Where Bigger Models and More Data Hurt", [arXiv:1912.02292](https://arxiv.org/abs/1912.02292): the effect appears in model size and in training epochs, and there are "regimes where increasing (even quadrupling) the number of train samples actually hurts test performance." [A]
- **Benign overfitting.** P. L. Bartlett, P. M. Long, G. Lugosi and A. Tsigler, "Benign overfitting in linear regression", PNAS 117 (2020) 30063–30070, [doi:10.1073/pnas.1907378117](https://doi.org/10.1073/pnas.1907378117) (Crossref), arXiv:1906.11300. A characterization of when the minimum-norm interpolant predicts nearly optimally, "in terms of two notions of the effective rank of the data covariance. It shows that overparameterization is essential for benign overfitting in this setting: the number of directions in parameter space that are unimportant for prediction must significantly exceed the sample size." [A] T. Hastie, A. Montanari, S. Rosset and R. J. Tibshirani, "Surprises in high-dimensional ridgeless least squares interpolation", Ann. Statist. 50 (2022) 949–986, [doi:10.1214/21-AOS2133](https://doi.org/10.1214/21-AOS2133) (Crossref), arXiv:1903.08560. [A]
- **Uniform convergence itself.** V. Nagarajan and J. Z. Kolter, "Uniform convergence may be unable to explain generalization in deep learning", NeurIPS 2019 [U for the venue], [arXiv:1902.04742](https://arxiv.org/abs/1902.04742). Read: abstract and introduction. Existing bounds "can increase with the training dataset size." And there are overparameterized linear classifiers and networks trained by gradient descent "where uniform convergence provably cannot 'explain generalization' – even if we take into account the implicit bias of GD to the fullest extent possible": applying two-sided uniform convergence to the set of classifiers gradient descent outputs "will yield only a vacuous generalization guarantee". [P]
- **The survey verdict.** P. L. Bartlett, A. Montanari and A. Rakhlin, "Deep learning: a statistical viewpoint", Acta Numerica 30 (2021) 87–201, [doi:10.1017/S0962492921000027](https://doi.org/10.1017/S0962492921000027) (Crossref), arXiv:2103.09177. Read: abstract and part of the introduction. They "review classical uniform convergence results and why they fall short". The models "are outside the realm of uniform convergence": "enormously complex, with many parameters, they are trained with no explicit regularization to control their statistical complexity, and they typically exhibit a near-perfect fit to noisy training data". Their positive account: a prediction rule decomposes "into a simple component that is useful for prediction and a spiky component that is useful for overfitting but, in a favorable setting, does not harm prediction accuracy." [P] M. Belkin, "Fit without fear: remarkable mathematical phenomena of deep learning through the prism of interpolation", Acta Numerica 30 (2021) 203–248, [doi:10.1017/S0962492921000039](https://doi.org/10.1017/S0962492921000039) (Crossref), arXiv:2105.14368. [A]

### 3.3 What survives, and why

**Occam and compression bounds, PAC-Bayes.** They survive because they bound the hypothesis found, by its description length or its divergence from a prior. They do not bound the worst hypothesis in the class. [I]

- G. K. Dziugaite and D. M. Roy, "Computing Nonvacuous Generalization Bounds for Deep (Stochastic) Neural Networks with Many More Parameters than Training Data", UAI 2017 [U for the venue], [arXiv:1703.11008](https://arxiv.org/abs/1703.11008). "Logically, in order to explain generalization, we need nonvacuous bounds." By optimizing a PAC-Bayes bound they obtain "nonvacuous generalization bounds for deep stochastic neural network classifiers with millions of parameters trained on only tens of thousands of examples", and connect them "to recent and old work on flat minima and MDL-based explanations of generalization." [A]
- W. Zhou, V. Veitch, M. Austern, R. P. Adams and P. Orbanz, "Non-vacuous Generalization Bounds at the ImageNet Scale: a PAC-Bayesian Compression Approach", ICLR 2019, [arXiv:1804.05862](https://arxiv.org/abs/1804.05862). "A generalization bound for compressed networks based on the compressed size". "An increase in overfitting increases the number of bits required to describe a trained network." [A]
- S. Arora, R. Ge, B. Neyshabur and Y. Zhang, "Stronger generalization bounds for deep nets via a compression approach", [arXiv:1802.05296](https://arxiv.org/abs/1802.05296). Earlier PAC-Bayes and margin analyses "do not as yet result in sample complexity bounds better than naive parameter counting". [A]
- S. Lotfi et al., "PAC-Bayes Compression Bounds So Tight That They Can Explain Generalization", NeurIPS 2022 [U for the venue], [arXiv:2211.13609](https://arxiv.org/abs/2211.13609). Earlier non-vacuous bounds "tend to be uninformative about why deep learning works". "Large models can be compressed to a much greater extent than previously known, encapsulating Occam's razor." [A]
- S. Lotfi et al., "Non-Vacuous Generalization Bounds for Large Language Models", ICML 2024 [U for the venue], [arXiv:2312.17173](https://arxiv.org/abs/2312.17173). "The first non-vacuous generalization bounds for pretrained large language models". "Larger models have better generalization bounds and are more compressible than smaller models." [A]
- S. Lotfi et al., "Unlocking Tokens as Data Points for Generalization Bounds on Larger Language Models", [arXiv:2407.18158](https://arxiv.org/abs/2407.18158). The candid assessment of the previous paper: its bounds "are vacuous for large models at the billion-parameter scale" and were for "compressed models that generate low-quality text". Counting tokens through "properties of martingales" gives "non-vacuous generalization bounds for LLMs as large as LLaMA2-70B." [A] The martingale argument is the sequential, online form of a generalization bound. It is the natural link to BOOK's regret and BSS's dominance. [I]
- M. Finzi et al., "Compute-Optimal LLMs Provably Generalize Better with Scale", ICLR 2025, [arXiv:2504.15208](https://arxiv.org/abs/2504.15208). Bounds "in the compute-optimal regime, as described by the Chinchilla scaling laws". [A]
- L. Blier and Y. Ollivier, "The Description Length of Deep Learning Models", [arXiv:1802.07044](https://arxiv.org/abs/1802.07044). Deep networks "compress the training data even when accounting for parameter encoding." [A] G. Delétang et al., "Language Modeling Is Compression", ICLR 2024, [arXiv:2309.10668](https://arxiv.org/abs/2309.10668). [A]
- Recent, abstracts or search summaries only: bounds computed on unmodified trained networks, "including ImageNet-scale models with 600M parameters" ([arXiv:2503.07325](https://arxiv.org/abs/2503.07325)) [A]; a paper asserting that compression-based theory is "currently the only route to non-vacuous generalization bounds for LLMs" ([arXiv:2507.01752](https://arxiv.org/abs/2507.01752)) [S: search summary]; bounds for reinforcement-learning post-training ([arXiv:2607.14506](https://arxiv.org/abs/2607.14506)) [S: search summary].

**The strongest defence of the classical theory.** A. G. Wilson, "Deep Learning is Not So Mysterious or Different", [arXiv:2503.02113](https://arxiv.org/abs/2503.02113) (v2, 2025). Read: abstract, the opening position statement, the passages on the countable hypothesis bound and the Solomonoff prior. [P]

> In other words, understanding deep learning does not require rethinking generalization, and it never did.

- The phenomena "are not distinct to neural networks, or particularly mysterious". VC dimension and Rademacher complexity "do not explain these phenomena", but "they are formally described by other long-standing frameworks such as PAC-Bayes … and even simple countable hypothesis generalization bounds".
- The unifying principle is "soft inductive biases": "rather than restricting the hypothesis space to avoid overfitting, embrace a flexible hypothesis space, with a soft preference for simpler solutions that are consistent with the data."
- The bound is SSBD's Theorem 7.7 with "a Solomonoff prior $P(h)=2^{-K(h|A)}/Z$", so that risk is bounded by empirical risk plus a term in $K(h|A)$, the Kolmogorov complexity of the hypothesis given the architecture. "Unlike Rademacher complexity, these bounds do not penalize a model for having a hypothesis space H that can fit noise".
- What he grants as distinctive of deep learning: "its ability for representation learning, phenomena such as mode connectivity, and its relative universality."
- "The textbooks wouldn't need to be re-written had they paid attention to what was already" known.

This position is close to the site's own. BSS has the Solomonoff prior and its dominance. DEMON-M has PAC-Bayes as free energy. ONT has compression as a method. [I]

Related: M. Goldblum, M. Finzi, K. Rowan and A. G. Wilson, "The No Free Lunch Theorem, Kolmogorov Complexity, and the Role of Inductive Biases in Machine Learning", [arXiv:2304.05366](https://arxiv.org/abs/2304.05366): "real-world problems disproportionately generate low-complexity data, and we argue that neural network models share this same preference". [A] G. Valle-Pérez, C. Q. Camargo and A. A. Louis, "Deep learning generalizes because the parameter-function map is biased towards simple functions", ICLR 2019, [arXiv:1805.08522](https://arxiv.org/abs/1805.08522). [A] C. Mingard et al., "Is SGD a Bayesian sampler? Well, almost", [arXiv:2006.15191](https://arxiv.org/abs/2006.15191): the probability that SGD finds a function "correlates remarkably well" with the Bayesian posterior under random sampling of parameters, which "is strongly biased towards low-error and low complexity functions." [A]

**Other defences.**

- J. Negrea, G. K. Dziugaite and D. M. Roy, "In Defense of Uniform Convergence: Generalization via derandomization with an application to interpolating predictors", ICML 2020 [U for the venue], [arXiv:1912.04265](https://arxiv.org/abs/1912.04265). In Nagarajan and Kolter's and Bartlett et al.'s settings the learned classifier "does not belong to a nonrandom class with a tight uniform bound on two-sided generalization error", yet its risk can be bounded through a surrogate, built "by conditioning and denoising", that belongs to a class "with uniformly small generalization error." [A] Uniform convergence returns, applied to a stand-in. [I]
- A. Curth, A. Jeffares and M. van der Schaar, "A U-turn on Double Descent: Rethinking Parameter Counting in Statistical Learning", NeurIPS 2023 [U for the venue], [arXiv:2310.18988](https://arxiv.org/abs/2310.18988). In classical methods the second descent "appears exactly (and only) when and where the transition between these underlying axes occurs, and that its location is thus not inherently tied to the interpolation threshold p = n." The x-axis hides "multiple, distinct complexity axes". [A] With an effective count of parameters the U-shape comes back. [S: the abstract's continuation was not read; I for the last sentence]
- C. H. Martin and M. W. Mahoney, "Rethinking generalization requires revisiting old ideas: statistical mechanics approaches and complex learning behavior", [arXiv:1710.09553](https://arxiv.org/abs/1710.09553). The remedy is to go "beyond worst-case theoretical capacity control frameworks" and "revisit old ideas in the statistical mechanics of neural networks", with two control parameters, a load and an effective temperature. [A] This is the average-case tradition that §4.4 continues.

**Margin bounds.** P. L. Bartlett, D. J. Foster and M. Telgarsky, "Spectrally-normalized margin bounds for neural networks", [arXiv:1706.08498](https://arxiv.org/abs/1706.08498): a bound scaling with "the product of the spectral norms of the weight matrices", which tracks excess risk on original and random labels. [A] But Y. Jiang, B. Neyshabur, H. Mobahi, D. Krishnan and S. Bengio, "Fantastic Generalization Measures and Where to Find Them", ICLR 2020 [U for the venue], [arXiv:1912.02178](https://arxiv.org/abs/1912.02178), testing more than 40 measures on over 10,000 networks: "Many norm-based measures not only perform poorly, but negatively correlate with generalization", and the spectral-norm product "has very strong negative correlation with generalization." Sharpness-based and optimization-based measures did best. [P]

**Algorithmic stability.** M. Hardt, B. Recht and Y. Singer, "Train faster, generalize better: Stability of stochastic gradient descent", ICML 2016 [U for the venue], [arXiv:1509.01240](https://arxiv.org/abs/1509.01240): "parametric models trained by a stochastic gradient method (SGM) with few iterations have vanishing generalization error", by stability "in the sense of Bousquet and Elisseeff". [A] It is a property of the algorithm. Zhang et al. include uniform stability among what random labels rule out, since that notion ignores the data. [P for Zhang et al.]

**Online learning and regret.** A regret bound holds for every sequence and needs no distribution. N. Cesa-Bianchi, A. Conconi and C. Gentile, "On the Generalization Ability of On-Line Learning Algorithms", IEEE Trans. Inf. Theory 50 (2004) 2050–2057, [doi:10.1109/TIT.2004.833339](https://doi.org/10.1109/TIT.2004.833339) (Crossref), is the standard conversion from regret to a generalization bound. [C; U for the description] No source read here argues that regret theory was damaged by deep learning. BOOK and BSS already present it. [I]

**Other candidates for the right count.** Singular learning theory: D. Murfet et al., "Deep Learning is Singular, and That's Good", [arXiv:2010.11560](https://arxiv.org/abs/2010.11560), on why "the Laplace approximation" is "not appropriate" for networks [A]; E. Lau et al., "The Local Learning Coefficient", [arXiv:2308.12108](https://arxiv.org/abs/2308.12108) [A]. This bears on DEMON-M §12.4, which uses Laplace's method. The essay need not take it up. [I]

### 3.4 Why, and to what degree

A summary for the author's question. [I, on the sources above]

- *What is outdated.* The one-number, distribution-free, class-level guarantee, as an explanation of why trained networks generalize. For networks the number exceeds the sample size, and by Theorem 6.8 the bound is then tight for some distribution, so it cannot be improved without leaving its assumptions.
- *Why.* The guarantee quantifies over every distribution and every ERM. Deep learning succeeds on particular distributions with a particular algorithm, in a class that can fit anything.
- *What is not outdated.* The theory's nonuniform half (Theorem 7.7, PAC-Bayes), stability, margins as one input among others, and regret. The fundamental theorem also remains a true characterization of distribution-free learnability.
- *To what degree, in the defenders' terms.* Wilson: not at all, if one reads the right chapter. Negrea et al.: uniform convergence still works through a surrogate. Curth et al.: the U-shaped curve survives a correct count.
- *To what degree, in the critics' terms.* The surviving bounds apply to a compressed or randomized stand-in for the network. They certify that it generalizes and say little about why training found a compressible solution. That second question moved to optimization (§5) and to the spectral theory of §4.4.
- *What replaced the count, where there is a positive theory.* An average-case calculation for a given data spectrum: Bartlett et al.'s effective ranks, the learning curves of §4.4.

---

## 4. Area 2: the tangent kernel and its neighbours

### 4.1 The limit

- A. Jacot, F. Gabriel and C. Hongler, "Neural Tangent Kernel: Convergence and Generalization in Neural Networks", NeurIPS 2018 [U for the venue], [arXiv:1806.07572](https://arxiv.org/abs/1806.07572). Read: abstract. During gradient descent the network function "follows the kernel gradient of the functional cost (which is convex, in contrast to the parameter cost) w.r.t. a new kernel: the Neural Tangent Kernel". "While the NTK is random at initialization and varies during training, in the infinite-width limit it converges to an explicit limiting kernel and it stays constant during training." For least squares the function "follows a linear differential equation", and "the convergence is fastest along the largest kernel principal components of the input data with respect to the NTK, hence suggesting a theoretical motivation for early stopping." [P]
- J. Lee et al., "Wide Neural Networks of Any Depth Evolve as Linear Models Under Gradient Descent", [arXiv:1902.06720](https://arxiv.org/abs/1902.06720). In the limit the dynamics "are governed by a linear model obtained from the first-order Taylor expansion of the network around its initial parameters." [A]
- J. Lee et al., "Deep Neural Networks as Gaussian Processes", ICLR 2018, [arXiv:1711.00165](https://arxiv.org/abs/1711.00165): the network at initialization, in the same limit. [A]
- L. Chizat, E. Oyallon and F. Bach, "On Lazy Training in Differentiable Programming", [arXiv:1812.07956](https://arxiv.org/abs/1812.07956). Lazy training "is not specific to overparameterized neural networks, and is due to a choice of scaling, often implicit, that makes the model behave as its linearization around the initialization". Their experiments "bring a critical note": performance of deep convolutional networks "degrades when trained in the lazy regime. This makes it unlikely that 'lazy training' is behind the many successes of neural networks". [A]

### 4.2 What the limit cannot do

- G. Yang and E. J. Hu, "Feature Learning in Infinite-Width Neural Networks" (Tensor Programs IV), ICML 2021 [U for the venue], [arXiv:2011.14522](https://arxiv.org/abs/2011.14522). "The standard and NTK parametrizations of a neural network do not admit infinite-width limits that can learn features". In a space of parametrizations that includes the standard, tangent-kernel and mean-field ones, "any parametrization in this space either admits feature learning or has an infinite-width training dynamics given by kernel gradient descent, but not both". In the kernel limit word embeddings "are essentially random". [P for the abstract and the figure caption]
- PDLT, §6.3 and §10.1. "We conclude that there is no representation learning at infinite width." The contents list §10.1.2 as "No Representation Learning". The cause is "the lack of interlayer correlation" at infinite width. [P]
- B. Ghorbani, S. Mei, T. Misiakiewicz and A. Montanari, "When Do Neural Networks Outperform Kernel Methods?", [arXiv:2006.13409](https://arxiv.org/abs/2006.13409). "If covariates are nearly isotropic, RKHS methods suffer from the curse of dimensionality, while NNs can overcome it by learning the best low-dimensional representation." [A]
- A. Damian, J. D. Lee and M. Soltanolkotabi, "Neural Networks can Learn Representations with Gradient Descent", [arXiv:2206.15144](https://arxiv.org/abs/2206.15144): "a large class of functions which cannot be efficiently learned by kernel methods but can be easily learned with gradient descent on a two layer neural network outside the kernel regime". [A] J. Ba et al., "High-dimensional Asymptotics of Feature Learning: How One Gradient Step Improves the Representation", [arXiv:2205.01445](https://arxiv.org/abs/2205.01445): the first step adds "a rank-1 'spike'" aligned with the teacher. [A]

### 4.3 Are practical networks in the kernel regime?

Mostly not, with exceptions. [I, on the items below]

- S. Fort et al., "Deep learning versus kernel learning: an empirical study of loss landscape geometry and the time evolution of the Neural Tangent Kernel", [arXiv:2010.15110](https://arxiv.org/abs/2010.15110). "Standard training … diverges from its linearization in ways that are poorly understood." There is "a highly chaotic rapid initial transient that within 2 to 3 epochs determines the final linearly connected basin of low loss". During it "the NTK changes rapidly, learning useful features from the training data that enables it to outperform the standard initial NTK by a factor of 3 in less than 3 to 4 epochs." [A]
- N. Vyas, Y. Bansal and P. Nakkiran, "Limitations of the NTK for Understanding Generalization in Deep Learning", [arXiv:2206.10012](https://arxiv.org/abs/2206.10012). Finite networks "have significantly better data scaling exponents as compared to their corresponding empirical and infinite NTKs at initialization." The gap is in the exponent, "beyond just a few percentage points of test accuracy." "The empirical NTK continues to evolve throughout most of the training". [A]
- S. Arora et al., "On Exact Computation with an Infinitely Wide Neural Net", [arXiv:1904.11955](https://arxiv.org/abs/1904.11955): the exact convolutional tangent kernel, computed to measure the gap. [A; the reported accuracy gap was not read]
- M. Geiger, S. Spigler, A. Jacot and M. Wyart, "Disentangling feature and lazy training in deep neural networks", [arXiv:1906.08034](https://arxiv.org/abs/1906.08034): scaling the last layer by $\alpha h^{-1/2}$ and varying $\alpha$ and width $h$ shows a crossover between "lazy training" and "feature training". [A] B. Woodworth et al., "Kernel and Rich Regimes in Overparametrized Models", [arXiv:2002.09277](https://arxiv.org/abs/2002.09277): "the scale of the initialization controls the transition between the 'kernel' (aka lazy) and 'rich' (aka active) regimes". [A]
- For the kernel view: A. Wei, W. Hu and J. Steinhardt, "More Than a Toy: Random Matrix Models Predict How Real-World Neural Representations Generalize", [arXiv:2203.06176](https://arxiv.org/abs/2203.06176). For kernels taken from trained networks on real data, "the classical GCV estimator (Craven and Wahba, 1978) accurately predicts generalization risk even in such overparameterized settings." [A] So the kernel machinery works once the kernel is the learned one. [I] S. Malladi et al., "A Kernel-Based View of Language Model Fine-Tuning", [arXiv:2210.05643](https://arxiv.org/abs/2210.05643). [C: only the paper's motivating questions were read] J. Turnbull and J. Simon, "You Don't Need Feature Learning to Do In-Context Learning", [arXiv:2611.13431](https://arxiv.org/abs/2611.13431) (10 Nov 2026): kernel machines on an in-context regression task "learn successively-higher-degree components" as sample size grows. [A]
- T. Kumar, B. Bordelon, S. J. Gershman and C. Pehlevan, "Grokking as the Transition from Lazy to Rich Training Dynamics", ICLR 2024, [arXiv:2310.06110](https://arxiv.org/abs/2310.06110). [A]

### 4.4 Learning curves of kernel regression

This is the part of the field with the most complete theory, and the part where the proposed spine is literally true.

- B. Bordelon, A. Canatar and C. Pehlevan, "Spectrum Dependent Learning Curves in Kernel Regression and Wide Neural Networks", ICML 2020 [U for the venue], [arXiv:2002.02561](https://arxiv.org/abs/2002.02561). "We identify a new spectral principle: as the size of the training set grows, kernel machines and neural networks fit successively higher spectral modes of the target function." [A]
- A. Canatar, B. Bordelon and C. Pehlevan, "Spectral bias and task-model alignment explain generalization in kernel regression and infinitely wide neural networks", Nat. Commun. 12 (2021) 2914, [doi:10.1038/s41467-021-23103-1](https://doi.org/10.1038/s41467-021-23103-1) (Crossref), arXiv:2006.13198. Read: abstract and one results passage. In a given learning stage, "target modes with $K>L$ … act as noise in the current stage", and "kernel eigenvalues with $K>L$ act as a regularizer in the current stage." More data "may impair generalization when noisy or not expressible by the kernel, leading to non-monotonic learning curves with possibly many peaks." [P]
- J. B. Simon, M. Dickens, D. Karkada and M. R. DeWeese, "The Eigenlearning Framework: A Conservation Law Perspective on Kernel Regression and Wide Neural Networks", TMLR 2023 [U for the venue], [arXiv:2110.03922](https://arxiv.org/abs/2110.03922). Read: abstract, introduction, §4.1. Kernel ridge regression is "an explicit competition among kernel eigenmodes for a fixed supply of a quantity we term 'learnability.'" Total learnability over a complete basis "is no greater than the number of training samples, with equality at zero ridge parameter. This formal conservation law makes concrete the recent folklore intuition that, given n samples, KRR and wide NNs can reliably learn at most n orthogonal functions". The equations: the effective regularization $\kappa$ is the unique positive solution of $n=\sum_i\frac{\lambda_i}{\lambda_i+\kappa}+\frac{\delta}{\kappa}$, with $\delta$ the ridge, and the learnability of mode $i$ is $L_i=\frac{\lambda_i}{\lambda_i+\kappa}$. They "draw a tight analogy between our framework and the free Fermi gas". [P]
- A. Atanasov, J. A. Zavatone-Veth and C. Pehlevan, "Scaling and renormalization in high-dimensional regression", [arXiv:2405.00592](https://arxiv.org/abs/2405.00592) (v4, 2025). Read: abstract and introduction. "Statistical fluctuations in empirical covariance matrices can be absorbed into a renormalization of the ridge parameter." "The ridge is rescaled (or more properly renormalized) to a new value." The key parameter $\kappa$ is "a multiplicatively renormalized ridge parameter", and "non-monotonicities in the generalization error can be interpreted as renormalization effects". [P]
- Spectral bias in time: N. Rahaman et al., "On the Spectral Bias of Neural Networks", ICML 2019 [U for the venue], [arXiv:1806.08734](https://arxiv.org/abs/1806.08734): "a learning bias of deep networks towards low frequency functions". [A] A. M. Saxe, J. L. McClelland and S. Ganguli, "Exact solutions to the nonlinear dynamics of learning in deep linear neural networks", [arXiv:1312.6120](https://arxiv.org/abs/1312.6120): "the timescale of learning of each input-output mode α … is inversely proportional to the correlation strength $s_α$ of the mode. Thus the stronger an input-output relationship, the quicker it is learned." [P]
- Scaling laws: Y. Bahri et al., "Explaining Neural Scaling Laws", [arXiv:2102.06701](https://arxiv.org/abs/2102.06701): "variance-limited and resolution-limited scaling behavior for both dataset and model size", the second obtainable "from the spectrum of certain kernels". [A] A. Maloney, D. A. Roberts and J. Sully, "A Solvable Model of Neural Scaling Laws", [arXiv:2210.16859](https://arxiv.org/abs/2210.16859). [A] B. Bordelon, A. Atanasov and C. Pehlevan, "A Dynamical Model of Neural Scaling Laws", [arXiv:2402.01092](https://arxiv.org/abs/2402.01092). [A] E. J. Michaud et al., "The Quantization Model of Neural Scaling", [arXiv:2303.13506](https://arxiv.org/abs/2303.13506): "when quanta are learned in order of decreasing use frequency, then a power law in use frequencies explains observed power law scaling of loss." [A] A. Caponnetto and E. De Vito, "Optimal Rates for the Regularized Least-Squares Algorithm", Found. Comput. Math. 7 (2007) 331–368, [doi:10.1007/s10208-006-0196-8](https://doi.org/10.1007/s10208-006-0196-8) (Crossref): the classical source of rates from spectral decay. [C]
- The Wilsonian versions are in RD §3.2: Howard et al. integrate out unlearnable modes and obtain a flow of the ridge parameter, and Peraza Coppola et al. add rescaling and classify perturbations.

### 4.5 Finite width

- PDLT (RD §3.1 for the flow in depth). Read here: the preface passage on regimes, §6.3. The expansion parameter is the aspect ratio $r=L/n$. For small $r$ "the finite-width effective theory truncated at order 1/n … gives an accurate accounting of the trained network output. These networks are effectively deep." For large $r$ "the neurons are strongly coupled: networks will behave chaotically … These networks are overly deep." "Most networks of practical use actually have reasonably small depth-to-width ratios". Representation learning is absent at infinite width and present at finite width. [P]
- B. Hanin and M. Nica, "Finite Depth and Width Corrections to the Neural Tangent Kernel", [arXiv:1909.05989](https://arxiv.org/abs/1909.05989). At initialization in a ReLU network the kernel's "standard deviation is exponential in the ratio of network depth to width." "Even in the limit of infinite overparameterization, the NTK is not deterministic if depth and width simultaneously tend to infinity." And "the mean of its first SGD update is also exponential in the ratio". [A]
- E. Dyer and G. Gur-Ari, "Asymptotics of Wide Networks from Feynman Diagrams", [arXiv:1909.11304](https://arxiv.org/abs/1909.11304). [A]
- Criticality at initialization: B. Poole et al., "Exponential expressivity in deep neural networks through transient chaos", [arXiv:1606.05340](https://arxiv.org/abs/1606.05340): "an order-to-chaos expressivity phase transition". [A] S. S. Schoenholz, J. Gilmer, S. Ganguli and J. Sohl-Dickstein, "Deep Information Propagation", ICLR 2017, [arXiv:1611.01232](https://arxiv.org/abs/1611.01232): "depth scales that naturally limit the maximum depth of signal propagation", "random networks may be trained precisely when information can travel through them", and "in networks at the edge of chaos, one of these depth scales diverges. Thus arbitrarily deep networks may be trained only sufficiently close to criticality." [A]

### 4.6 Theories of feature learning

No consensus theory. Four lines. [I]

1. **Other infinite-width limits.** S. Mei, A. Montanari and P.-M. Nguyen, "A mean field view of the landscape of two-layer neural networks", PNAS 115 (2018), [doi:10.1073/pnas.1806579115](https://doi.org/10.1073/pnas.1806579115) (Crossref), arXiv:1804.06561: in a scaling limit SGD "is captured by a certain non-linear partial differential" equation. [A] L. Chizat and F. Bach, "On the Global Convergence of Gradient Descent for Over-parameterized Models using Optimal Transport", [arXiv:1805.09545](https://arxiv.org/abs/1805.09545): the many-particle gradient flow "converges to global minimizers", by Wasserstein gradient flow. [A] This is the JKO geometry of DEMON:48. [I] Yang and Hu's feature-learning limit (§4.2), extended to depth in G. Yang et al., "Tensor Programs VI: Feature Learning in Infinite-Depth Neural Networks", [arXiv:2310.02244](https://arxiv.org/abs/2310.02244). [A] B. Bordelon and C. Pehlevan, "Self-Consistent Dynamical Field Theory of Kernel Evolution in Wide Neural Networks", [arXiv:2205.09653](https://arxiv.org/abs/2205.09653). [A]
2. **Kernels that adapt or rescale.** Li and Sompolinsky's kernel renormalization (RD §3.2). I. Seroussi, G. Naveh and Z. Ringel, "Separation of scales and a thermodynamic description of feature learning in some CNNs", Nat. Commun. 14 (2023) 908, [doi:10.1038/s41467-023-36361-y](https://doi.org/10.1038/s41467-023-36361-y) (Crossref), arXiv:2112.15383: layers "couple only through the second moment (kernels) of their activations and preactivations", and "for infinite width DNNs, these kernels are inert, while for finite ones they adapt to the data". [A] R. Pacelli et al., "A statistical mechanics framework for Bayesian deep neural networks beyond the infinite-width limit", Nat. Mach. Intell. 5 (2023) 1497–1507, [doi:10.1038/s42256-023-00767-6](https://doi.org/10.1038/s42256-023-00767-6) (Crossref). [C] K. Fischer et al., "Critical feature learning in deep neural networks", [arXiv:2405.10761](https://arxiv.org/abs/2405.10761): the prior is "a superposition of Gaussian processes, whose kernels are distributed with a variance that depends inversely on the network width". [P\*] N. Rubin et al., "From Kernels to Features: A Multi-Scale Adaptive Theory of Feature Learning", [arXiv:2502.03210](https://arxiv.org/abs/2502.03210): "kernel adaptation can be reduced to an effective kernel rescaling". [P\*] C. Lauditi, B. Bordelon and C. Pehlevan, "Adaptive kernel predictors from feature-learning infinite limits of neural networks", [arXiv:2502.07998](https://arxiv.org/abs/2502.07998). [C]
3. **A mechanism stated directly.** A. Radhakrishnan, D. Beaglehole, P. Pandit and M. Belkin, "Mechanism for feature learning in neural networks and backpropagation-free machine learning models", Science 383 (2024) 1461–1467, [doi:10.1126/science.adi5639](https://doi.org/10.1126/science.adi5639) (Crossref), arXiv:2212.13881: "neural feature learning occurs by implementing the average gradient outer product to up-weight features strongly related to model output." [A]
4. **Solvable networks.** Saxe et al. (§4.4). A. Atanasov, B. Bordelon and C. Pehlevan, "Neural Networks as Kernel Learners: The Silent Alignment Effect", [arXiv:2111.00034](https://arxiv.org/abs/2111.00034). [A] Y. Li et al.'s review, "Towards a Statistical Understanding of Neural Networks: Beyond the Neural Tangent Kernel Theories", [arXiv:2412.18756](https://arxiv.org/abs/2412.18756). [A]

---

## 5. Area 3: optimization

DEMON:25–58 and DEMON-M §7, §10, §12.4 already cover the overdamped picture, the PL condition, SGD as a diffusion that is not Gibbs, momentum, the Fisher drag and flat minima with their caveat. This section lists only what an essay would add.

### 5.1 Why descent finds global minima

- **The link between §4 and DEMON's PL sentence.** C. Liu, L. Zhu and M. Belkin, "Loss landscapes and optimization in over-parameterized non-linear systems and neural networks", Appl. Comput. Harmon. Anal. 59 (2022) 85–116, [doi:10.1016/j.acha.2021.12.009](https://doi.org/10.1016/j.acha.2021.12.009) (Crossref), arXiv:2003.00307. Such problems "are generally not convex, even locally", and instead "satisfy PL\*, a variant of the Polyak-Lojasiewicz condition on most (but not all) of the parameter space". "The PL\* condition of these systems is closely related to the condition number of the tangent kernel". [A] So the constant in DEMON's inequality is the smallest eigenvalue of the kernel of §4.1. The essay can add this one identification. [I]
- S. S. Du, X. Zhai, B. Poczós and A. Singh, "Gradient Descent Provably Optimizes Over-parameterized Neural Networks", ICLR 2019, [arXiv:1810.02054](https://arxiv.org/abs/1810.02054). [A] Z. Allen-Zhu, Y. Li and Z. Song, [arXiv:1811.03962](https://arxiv.org/abs/1811.03962). [C]
- **Saddles.** Y. Dauphin et al., "Identifying and attacking the saddle point problem in high-dimensional non-convex optimization", [arXiv:1406.2572](https://arxiv.org/abs/1406.2572): the difficulty "originates from the proliferation of saddle points, not local minima". [A] J. D. Lee, M. Simchowitz, M. I. Jordan and B. Recht, "Gradient Descent Converges to Minimizers", [arXiv:1602.04915](https://arxiv.org/abs/1602.04915): gradient descent "converges to a local minimizer, almost surely with random initialization. This is proved by applying the Stable Manifold Theorem". [A] C. Jin et al., "How to Escape Saddle Points Efficiently", [arXiv:1703.00887](https://arxiv.org/abs/1703.00887): perturbed descent reaches a second-order stationary point in a number of iterations depending "only poly-logarithmically on dimension". [A] DEMON:38 notes that under PL a region "holds no saddles". These results cover the regions where PL fails. [I]

### 5.2 The shape of the set of minima

- T. Garipov et al., "Loss Surfaces, Mode Connectivity, and Fast Ensembling of DNNs", [arXiv:1802.10026](https://arxiv.org/abs/1802.10026): optima "are in fact connected by simple curves over which training and test accuracy are nearly constant." [A]
- J. Frankle, G. K. Dziugaite, D. M. Roy and M. Carbin, "Linear Mode Connectivity and the Lottery Ticket Hypothesis", [arXiv:1912.05671](https://arxiv.org/abs/1912.05671): networks "become stable to SGD noise … early in training. From then on, the outcome of optimization is determined to a linearly connected region." [A] Compare Fort et al.'s two to three epochs (§4.3).
- R. Entezari, H. Sedghi, O. Saukh and B. Neyshabur, "The Role of Permutation Invariance in Linear Mode Connectivity of Neural Networks", [arXiv:2110.06296](https://arxiv.org/abs/2110.06296): "if the permutation invariance of neural networks is taken into account, SGD solutions will likely have no barrier in the linear interpolation between them." [A] S. K. Ainsworth, J. Hayase and S. Srinivasa, "Git Re-Basin: Merging Models modulo Permutation Symmetries", ICLR 2023, [arXiv:2209.04836](https://arxiv.org/abs/2209.04836): loss landscapes "often contain (nearly) a single basin after accounting for all possible" permutation symmetries. [A]
- This is WDAT:216's residual symmetry, seen in the loss landscape. It is also evidence on the question RD §4.3 left open, whether different trained networks share one structure: up to permutation, often yes, in the sense of one basin. [I]

### 5.3 The implicit bias of the algorithm

- **Theorems in simple models.** D. Soudry et al., "The Implicit Bias of Gradient Descent on Separable Data", JMLR 19 (2018), [arXiv:1710.10345](https://arxiv.org/abs/1710.10345): on separable data with logistic loss, "the predictor converges to the direction of the max-margin (hard margin SVM) solution", and "this convergence is very slow, and only logarithmic in the convergence of the loss itself." [A] K. Lyu and J. Li, "Gradient Descent Maximizes the Margin of Homogeneous Neural Networks", ICLR 2020, [arXiv:1906.05890](https://arxiv.org/abs/1906.05890): the normalized margin converges "to the objective value at a KKT point" of a margin-maximization problem. [A] S. Gunasekar et al., "Implicit Regularization in Matrix Factorization", [arXiv:1705.09280](https://arxiv.org/abs/1705.09280): a conjecture that descent from near the origin "converges to the minimum nuclear norm solution." [A] N. Razin and N. Cohen, "Implicit Regularization in Deep Learning May Not Be Explainable by Norms", [arXiv:2005.06398](https://arxiv.org/abs/2005.06398): there are problems "on which the implicit regularization drives all norms (and quasi-norms) towards infinity", and "a potentially more useful interpretation is minimization of rank." [A] Survey: G. Vardi, "On the Implicit Bias in Deep-Learning Algorithms", [arXiv:2208.12591](https://arxiv.org/abs/2208.12591). [A]
- **Flatness.** N. S. Keskar et al., "On Large-Batch Training for Deep Learning: Generalization Gap and Sharp Minima", ICLR 2017, [arXiv:1609.04836](https://arxiv.org/abs/1609.04836): "large-batch methods tend to converge to sharp minimizers … In contrast, small-batch methods consistently converge to flat minimizers". [A] DEMON-M:327 has Dinh et al.'s objection. New since then: M. Andriushchenko et al., "A Modern Look at the Relationship between Sharpness and Generalization", ICML 2023 [U for the venue], [arXiv:2302.07011](https://arxiv.org/abs/2302.07011): across transformers and fine-tuning, "sharpness does not correlate well with generalization but rather with some training parameters like the learning rate", and in several cases there is "a consistent negative correlation of sharpness with out-of-distribution error implying that sharper minima can generalize better." [P] P. Foret et al., "Sharpness-Aware Minimization for Efficiently Improving Generalization", ICLR 2021, [arXiv:2010.01412](https://arxiv.org/abs/2010.01412). [C]
- **The edge of stability.** J. M. Cohen et al., "Gradient Descent on Neural Networks Typically Occurs at the Edge of Stability", ICLR 2021, [arXiv:2103.00065](https://arxiv.org/abs/2103.00065). Read: abstract, the passages on width. "The maximum eigenvalue of the training loss Hessian hovers just above the value 2/(step size), and the training loss behaves non-monotonically over short timescales, yet consistently decreases over long timescales." At infinite width in the tangent-kernel parametrization "the Hessian moves a vanishingly small amount during training …, which implies that no progressive sharpening occurs", and "progressive sharpening occurs to a lesser degree as networks become increasingly wide." [P] So progressive sharpening is a signature of leaving the kernel regime. [I]
- A. Damian, E. Nichani and J. D. Lee, "Self-Stabilization: The Implicit Bias of Gradient Descent at the Edge of Stability", ICLR 2023 [U for the venue], [arXiv:2209.15594](https://arxiv.org/abs/2209.15594): the dynamics "can be captured by a cubic Taylor expansion", and "gradient descent at the edge of stability implicitly follows projected gradient descent (PGD) under the constraint $S(θ)\le 2/η$." [A]
- J. Cohen, A. Damian et al., "Understanding Optimization in Deep Learning with Central Flows", [arXiv:2410.24206](https://arxiv.org/abs/2410.24206). Read: the introduction. "While the exact trajectory of an oscillatory optimizer may be challenging to analyze, the time-averaged (i.e. smoothed) trajectory is often much more tractable." A central flow "characterizes this time-averaged trajectory" and predicts long-term trajectories "for generic neural networks with a high degree of numerical accuracy". It shows "how adaptive optimizers implicitly navigate towards regions where they can take larger steps." [P]
- Follow-ups in 2026. R. Berthier, "The Multiple Timescales of Gradient Descent on the Edge of Stability: A Perturbative Derivation of the Central Flow", [arXiv:2609.01034](https://arxiv.org/abs/2609.01034): gradient descent is treated "as a singularly perturbed dynamical system", and "three timescales emerge: a fast timescale of oscillations along the sharpest direction, an intermediate timescale of the self-stabilization mechanism, and a slow timescale". [A; the author's name is from the search summary] E. Regis and S. Chewi, "Unifying Central Flow, Rod Flow, and the Edge Coupling", [arXiv:2611.08358](https://arxiv.org/abs/2611.08358): "both models can be interpreted as performing a coarse-graining in time". [A] A paper on which conservation laws of gradient flow survive at the edge ([arXiv:2611.06718](https://arxiv.org/abs/2611.06718)) and a "rod flow" model for Adam ([arXiv:2605.06821](https://arxiv.org/abs/2605.06821)). [S: search summary]
- This is DEMON-M §7's method applied one level up. There a fast velocity is eliminated and Aristotle's law remains. Here a fast oscillation is eliminated and a first-order flow with a curvature constraint remains. [I]
- A. Lewkowycz et al., "The large learning rate phase of deep learning: the catapult mechanism", [arXiv:2003.02218](https://arxiv.org/abs/2003.02218): two regimes "separated by a phase transition. In the small learning rate phase, training can be understood using the existing theory of infinitely wide neural networks. At large learning rates the model captures qualitatively distinct phenomena, including the convergence of gradient descent dynamics to flatter minima." [A]

### 5.4 Stochastic gradient noise

Beyond DEMON:42–44.

- **When the diffusion model holds.** Z. Li, S. Malladi and S. Arora, "On the Validity of Modeling SGD with Stochastic Differential Equations (SDEs)", [arXiv:2102.12470](https://arxiv.org/abs/2102.12470): formal justification "only applies to SGD with tiny LR". They give "a theoretically motivated testable necessary condition for the SDE approximation and its most famous implication, the linear scaling rule", and an account of why the rule "fails at large LR/batch sizes". [P]
- **What finite steps add.** S. L. Smith, B. Dherin, D. G. T. Barrett and S. De, "On the Origin of Implicit Regularization in Stochastic Gradient Descent", ICLR 2021, [arXiv:2101.12176](https://arxiv.org/abs/2101.12176): for small finite learning rates the mean iterate follows gradient flow "on a modified loss. This modified loss is composed of the original loss function and an implicit regularizer, which penalizes the norms of the minibatch gradients", with scale "proportional to the ratio of the learning rate to the batch size." [P]
- **Noise on the manifold of minima.** A. Damian, T. Ma and J. D. Lee, "Label Noise SGD Provably Prefers Flat Global Minimizers", [arXiv:2106.06530](https://arxiv.org/abs/2106.06530): SGD with label noise "converges to a stationary point of a regularized loss". [A] Z. Li, T. Wang and S. Arora, "What Happens after SGD Reaches Zero Loss? –A Mathematical Framework", [arXiv:2110.06914](https://arxiv.org/abs/2110.06914): near a manifold of minimizers the noise "locally decreases a regularizer-like term, the sharpness of loss". [A]
- **Whether noise is needed.** J. Geiping et al., "Stochastic Training is Not Necessary for Generalization", ICLR 2022 [U for the venue], [arXiv:2109.14119](https://arxiv.org/abs/2109.14119): "non-stochastic full-batch training can achieve comparably strong performance to SGD on CIFAR-10", and "the implicit regularization of SGD can be completely replaced with explicit regularization". [A] S. Mandt, M. D. Hoffman and D. M. Blei, "Stochastic Gradient Descent as Approximate Bayesian Inference", JMLR 18 (2017), [arXiv:1704.04289](https://arxiv.org/abs/1704.04289). [A]
- **Adam.** F. Kunstner et al., "Noise Is Not the Main Factor Behind the Gap Between SGD and Adam on Transformers, but Sign Descent Might Be", ICLR 2023, [arXiv:2304.13960](https://arxiv.org/abs/2304.13960). [C] F. Kunstner et al., "Heavy-Tailed Class Imbalance and Why Adam Outperforms Gradient Descent on Language Models", [arXiv:2402.19449](https://arxiv.org/abs/2402.19449): with gradient descent "the loss of infrequent words decreases more slowly than the loss of frequent ones", and "Adam and sign-based methods are less sensitive to this problem." [A] WDAT:212 already notes that Adam "privileges the basis that the weights are stored in".

### 5.5 The Nexus preprint

H. Chen, H. Zhang, X. Li, Y. Dong, K. Shen and J. Zhu, "Nexus: Same Pretraining Loss, Better Downstream Generalization via Common Minima", [arXiv:2604.09258](https://arxiv.org/abs/2604.09258) (v3, 5 Nov 2026; Tsinghua University and ByteDance Seed). Read: abstract, the description of the inner loop, the conclusion. [P]

- The question: "Does the model converge to a common minimizer across all data sources …, or merely a minimizer of the summed loss". "Standard optimizers (e.g., AdamW) often converge to points where task-specific minima are distant from each other."
- The method: an inner loop that steps on one source's gradient and evaluates the next source's gradient "at this displaced location". This "is mathematically equivalent to a conventional" update plus a regularizer, a Jacobian-vector product that raises gradient similarity across sources.
- The result: across "models ranging from 130M to 3B parameters", better downstream performance "despite achieving the same pretraining loss". "On the 3B model, Nexus reduces the out-of-distribution loss by 0.012 and yields up to a 15.0% accuracy improvement on complex reasoning tasks (e.g., GSM8k)."
- Their reading: "This finding challenges the reliance on pretraining loss as the sole proxy for model evaluation and demonstrates the importance of implicit biases".
- Their limit: the method "achieves a moderate reduction in geometric distance", and they hope for variants "without introducing significant computational overhead."

Assessment as an example. [I]

- It is a clean statement of the point of §5.3 at language-model scale: equal training loss, different solutions, different generalization. That is what a class-level bound cannot see and what an account of implicit bias is for.
- Its regularizer is kin to Smith et al.'s (§5.4). Both reward agreement between the gradients of different pieces of the data. Smith et al. find the term implicit in shuffled SGD. Nexus adds it on purpose across data sources. The paper's reference list includes Reptile. Whether it cites Smith et al. was not checked.
- Cautions. It is a preprint with one group's experiments. Search results list it on both the ICML 2026 and the NeurIPS 2026 sites, and the venue was not confirmed. [S: search summary] "Same pretraining loss" is an empirical match at reported precision. The essay should use it as an illustration and not rest a claim on it.

---

## 6. The questions

### 6.1 The proposed spine, tested

The proposal: classical theory counted hypotheses, with one capacity number for a class and the worst case over distributions. What replaced it orders hypotheses and asks how far the data reaches down the order. The tangent-kernel limit is the free theory or Gaussian fixed point. Feature learning is the deviation from it, with depth over width as the relevant coupling. With a given number of samples a kernel learns its top modes while the rest are integrated out.

**Supported.**

- *One number, worst case.* Definition 3.1 quantifies "for every distribution". Theorem 6.8 makes the VC dimension the whole of the sample complexity. [P]
- *An order and how far the data reaches.* For kernel regression this is a theorem. Simon et al.: total learnability "is no greater than the number of training samples". Bordelon et al.: with more data, "successively higher spectral modes". [P, A]
- *The rest are integrated out.* Canatar et al.: unlearned target modes "act as noise" and unlearned kernel eigenvalues "act as a regularizer". Atanasov et al.: a "renormalized ridge". Howard et al. do the integration as a Wilsonian flow (RD §3.2). [P]
- *The tangent-kernel limit as the free theory.* PDLT: the infinite-width distribution is Gaussian, and interactions enter at order $1/n$ (RD §3.1). Peraza Coppola et al.: "a Gaussian Process–like UV fixed point" (RD §3.2). [P]

**Only an analogy.**

- *An order of hypotheses in a deep network.* The surviving bounds use a prior or a code length, which is an order. Nothing shows that training descends that order as kernel regression descends its spectrum. Mingard et al.'s correlation between SGD and the Bayesian posterior is the nearest evidence, from an abstract. [A, I]
- *Fixed point.* The Gaussian limit is a fixed point of summing and rescaling in width, which is the central limit theorem (G. Jona-Lasinio, "Renormalization Group and Probability Theory", [arXiv:cond-mat/0009219](https://arxiv.org/abs/cond-mat/0009219) [A]). It is a fixed point of a depth recursion only at a critical initialization (§4.5). The phrase needs its flow named each time. [I]

**Wrong, or needing correction.**

1. *"What replaced it orders them."* The order did not replace the count. It was the other half of the classical theory: Occam's razor bound in 1987, PAC-Bayes in 1999, chapter 7 of the standard textbook. Wilson's whole argument is that the order was there. The accurate statement: the uniform count failed, and the nonuniform order survived. [P]
2. *"Depth over width as the relevant coupling."* True of the expansion around the kernel limit in the standard and tangent-kernel parametrizations (PDLT; Hanin and Nica). Not true in general. In the mean-field and maximal-update parametrizations feature learning is of order one at infinite width, at any depth (Yang and Hu: one or the other, "but not both"). Chizat et al. show that laziness is "a choice of scaling". Vyas et al. find that the gap to kernels is a different exponent, which a small correction does not produce. There are at least two knobs: $L/n$ and the laziness scale. [P, A]
3. *"Asks how far the data reaches."* Sample size is one of several cutoffs. Training time cuts the same spectrum (Jacot et al.; Saxe et al.). The step size cuts the curvature spectrum (Cohen et al.). An essay that names only the data misses the link to optimization. [I]
4. *"Counted hypotheses."* Literally true of the finite-class bound, $\log|\mathcal H|$. The VC dimension counts the labelings a class can realize on a sample. A small point of wording. [I]

### 6.2 (a) Settled, contested, already on the site

The table of §2 with the evidence of §3 to §5. In one line each:

- **Classical theory.** Settled: the uniform, distribution-free count is vacuous for networks, and bounds through a prior or a code are not. Contested: whether that is a refutation or a rereading (Zhang et al. against Wilson), and whether a bound on a compressed stand-in explains. On the site: the surviving half, in DEMON-M §12.2 and §12.4, BSS and BOOK.
- **Tangent kernel.** Settled: the limit, its lack of feature learning, and the learning curves of kernel regression. Contested: the distance of practice from the limit, and the theory of feature learning. On the site: one sentence.
- **Optimization.** Settled: convergence under overparameterization, escape from saddles, implicit bias in linear and homogeneous models, the edge of stability as an observed regime with a working reduced model. Contested: flatness, the need for noise, Adam. On the site: the base (overdamped law, PL, noise, flat minima).

### 6.3 (b) Where the renormalization group does real work

Ranked by how much is computed with it. [I, on the sources]

1. **Critical initialization and depth scales** (§4.5; RD §3.1). The kernel of a random network obeys a recursion in depth. Its fixed points and their stability give a correlation length in layers. Signals propagate, and training works, only within that length, and it diverges at criticality. This is fixed-point analysis of an iterated map, the same mathematics as the decimation recursion $\tanh J'=\tanh^2 J$ of RD §2.1. It predicts initialization hyperparameters. It is the best place to teach the method, because the reader can iterate both maps by hand.
2. **The $L/n$ expansion** (§4.5; RD §3.1). Non-Gaussianity is irrelevant in the width direction, where it shrinks as $1/n$ by the central limit theorem. It is relevant in the depth direction, where it grows with each layer. The ratio $L/n$ is what remains. This gives the essay a way to explain "relevant" with two flows in one object. It predicts the fluctuation of the tangent kernel (Hanin and Nica) and an optimal aspect ratio (PDLT, appendix titles seen).
3. **The renormalized ridge** (§4.4; RD §3.2). Modes that $n$ samples cannot resolve do not vanish from the calculation. They return as an effective regularization $\kappa$ and an effective noise. This is what "integrating out" means, with a formula, and it explains double descent and benign overfitting in the same breath as learning curves. Atanasov et al. obtain it by a self-consistent resummation, and Howard et al. as a step-by-step flow.
4. **Scaling laws** (§4.4; RD §3.2). Exponents of learning curves follow from the decay of a spectrum, as critical exponents follow from scaling dimensions. Peraza Coppola et al. compute corrections and classify perturbations. Universality here is "weak", in their word.
5. **Kernel rescaling in feature learning** (§4.6; RD §3.2). Integrating out weights layer by layer leaves a rescaled kernel. A real calculation, and the least settled.
6. **Coarse-graining in time** (§5.3). Central flows average over the fast oscillation at the edge of stability. Berthier's three timescales are a multiple-scale analysis. This is elimination of fast variables, which the site already has in DEMON-M §7. It is coarse-graining and not a renormalization group.

Where it supplies only vocabulary: depth as scale in trained networks (RD §4.1), power-law spectra read as criticality (RD §3.5), "universality" for converging representations (RD §3.6).

Where it has no part: §3. No source read uses it for PAC, VC or PAC-Bayes. The nearest bridge is formal: the effective number of resolved modes, $\sum_i\lambda_i/(\lambda_i+\kappa)$, has the same form in the eigenlearning equations and in the effective dimensionality that Wilson uses (his §3.2, after Maddox et al. 2020 [S: Wilson; the formula there was not read]). RD §3.4's sloppy models are the same idea in parameter space.

What transfers from RD: §2.1 (decimation, for teaching), §3.1 (the flow in depth), §3.2 (the kernel and data-amount flows), §3.4 (stiff and sloppy directions), §4.1's table of what plays "scale". What stays with the interpretability synthesis: RD §4.3 and thesis T3. RD's thesis T2 (relevance as a bottleneck) could go either way and is not needed here.

### 6.4 (c) Candidate spines

**Spine A. The count failed and the order survived.** The proposed spine with correction 1 of §6.1.

- *Claim.* Classical theory had two halves. The uniform half, one number for a class, cannot explain networks, which can fit anything. The nonuniform half, a prior over hypotheses, can, and now gives non-vacuous bounds for language models. What is new is evidence that training finds hypotheses early in the order.
- *Support.* SSBD chapters 6 and 7. Zhang et al. Dziugaite and Roy through Lotfi et al. and Finzi et al. Wilson. The site's own PAC-Bayes, Solomonoff and MDL passages.
- *What would sink it.* It is Wilson's 2025 thesis, so the essay would be a restatement. It uses neither the tangent kernel nor optimization nor the renormalization group, so it does not cover the author's scope. The bounds hold for compressed stand-ins, which is a real gap in the claim that the order explains.

**Spine B. A spectrum and its cutoffs.** Recommended.

- *Claim.* Classical theory gave a class one number. What works gives a spectrum, and each resource cuts it. The number of samples resolves the modes above $\kappa$ and turns the rest into noise and regularization. Training time reaches the modes with rate above $1/t$. The step size forbids curvature above $2/\eta$. Width suppresses interactions as $1/n$ while depth amplifies them. The renormalization group is the method for asking what a description becomes as a cutoff moves, and which details stop mattering. In the lazy regime all of this is exact and concerns one spectrum, the tangent kernel's. Feature learning is the regime where the spectrum itself moves, and there the theory is unfinished.
- *Support.*
  - One kernel, four roles, in the lazy regime. Appendix B derives this and checks it numerically, and corrects the first wording given here. With $\mu_1\ge\dots\ge\mu_n$ the eigenvalues of the kernel's Gram matrix on the sample: the PL constant is $\mu_n/n$ (Liu, Zhu and Belkin). The rates at which residual modes are fitted are $\mu_j/n$ (Jacot et al.). The sharpness is $\mu_1/n$, since for squared loss the Hessian at a fit is $J^\top J/n$ and shares its nonzero spectrum with $JJ^\top/n$. A population mode with eigenvalue $\lambda_i$ has learnability $\lambda_i/(\lambda_i+\kappa)$ (Simon et al.), which concerns the kernel's population spectrum and not its Gram spectrum. The first three are exact. The fourth holds under Gaussian universality. The two spectra are bridged conditionally: $\mu_j/n\approx\lambda_j$ for resolved modes, and $\kappa\approx 1/\operatorname{tr}(K+\delta)^{-1}$ for Gaussian-like features with many more parameters than samples. The PL constant and $\kappa$ are not equal: $\mu_n/n\le 1/\operatorname{tr}K^{-1}\le\mu_n$ at zero ridge. [P or A for each role; I for the Hessian step, the trace form of $\kappa$ and the synthesis]
  - Progressive sharpening does not occur in the kernel limit (Cohen et al.), so the edge of stability and feature learning are one departure seen twice. [P; I for the gloss]
  - The order of Spine A is a spectrum too: a prior's weights on hypotheses. So B contains A as its statistical first act.
  - It answers "to what degree": the classical picture is wrong to the degree that a cutoff falls inside the spectrum and not above it.
- *What would sink it.*
  - The exactness is confined to the lazy regime, and practice is not lazy (§4.3). If the reader takes the kernel picture for the theory of deep learning, the essay misleads. The essay must present feature learning as the open part, with Vyas et al. and Chizat et al. as the warning.
  - The step-size cutoff differs in kind from the sample-size cutoff. One constrains where the trajectory can sit, the other which modes are fitted. A reviewer could call the unification verbal. The $J^\top J$ identity is what makes it more than verbal, and it holds only for squared loss near a fit.
  - No source states the four-role identity in one place. It is this dossier's synthesis and needs a derivation on the companion page and a check by a second reader.
  - The classical theory enters only as a foil, which a defender such as Wilson would call unfair. Spine A as the first act answers that.

**Spine C. Three limits and the size of their small parameters.**

- *Claim.* Each classical theory is exact in a limit: many samples per parameter, infinite width, vanishing step size. Each has a small parameter: $p/n$, $L/n$ and the laziness scale, $\eta\lambda_{\max}$. Deep learning runs where none is small. "Outdated" means "leading order".
- *Support.* PDLT's explicit expansion. Lewkowycz et al.'s two learning-rate phases. Cohen et al.'s $2/\eta$. Belkin et al.'s interpolation threshold.
- *What would sink it.* PAC theory is not the leading order of an expansion. It is a worst-case bound, so area 1 fits by force. And an essay organized by limits reads as a survey with three parts.

**Recommendation.** Spine B, with Spine A as its opening section and Spine C's phrase "to what degree" as the measure. B is the only candidate that uses all three areas, puts the renormalization group to work in items 1 to 3 of §6.3, and ends on an honest open problem.

### 6.5 (d) One essay or more

An estimate of the essay under Spine B, in words. [I]

| Part | Words |
|---|---|
| Opening; what the classical theory promised | 900 |
| Random labels, the vacuous count, the order that survived (Spine A) | 1,400 |
| Teaching the renormalization group: decimation, fixed points, relevant and irrelevant, the central limit theorem as a fixed point | 1,300 |
| The kernel limit; learning curves; the renormalized ridge | 1,700 |
| Width, depth and $L/n$; what the limit cannot learn; feature learning as a moving spectrum | 1,600 |
| Optimization: the step size as a cutoff; implicit bias; Nexus | 1,300 |
| What is open; closing | 700 |
| Total | about 8,900 |

- This fits under the 11,000-word ceiling only if the controversies of §3.3 are compressed to a few paragraphs and optimization stays within what DEMON does not cover.
- **Recommended: one essay with a mathematics companion page.** The derivations of §6.6 would break the essay's line, and the site has the form already.
- **Fallback: two essays.** If the author wants the classical debate at length, split at the natural seam. Essay one: generalization (§3 with the learning curves of §4.4, and the renormalized ridge as the use of the method). Essay two: training (§4.1 to §4.3, §4.5, §4.6 and §5, with critical initialization and $L/n$ as the use of the method). The companion page would serve both.
- Confidence that one essay plus companion suffices: about 60 percent. The risk is the teaching section. If it grows past 1,500 words, split.

### 6.6 (e) Derivations for a companion page

In the order the essay would call on them. Sources in brackets.

1. **The finite-class bound and Occam's bound.** Hoeffding's inequality and a union bound weighted by $2^{-|h|}$. Ten lines. [SSBD Theorems 7.4 and 7.7] Link to DEMON-M §12.2 for PAC-Bayes and show Occam's bound as its point-mass case. Do not repeat the PAC-Bayes proof.
2. **Why fitting random labels makes a uniform bound vacuous.** The Rademacher complexity is near 1. [Zhang et al.]
3. **Decimation of the one-dimensional Ising chain.** $\tanh J'=\tanh^2 J$, its fixed points, the flow. [RD §2.1; any textbook]
4. **The central limit theorem as a fixed point.** Sum and rescale. The $k$-th cumulant scales as $n^{1-k/2}$, so the variance is marginal and the rest are irrelevant. [Jona-Lasinio, abstract only: derive independently]
5. **The kernel recursion of a random network and its fixed point.** Linearize to get the depth scale. Criticality as the condition that the scale diverges. Set beside item 3. [Poole et al.; Schoenholz et al.; PDLT chapter 5]
6. **The tangent kernel.** $\dot f=-\Theta\,(f-y)$ for squared loss. Constancy of $\Theta$ at infinite width, stated. Modes decay as $e^{-\lambda_i t}$. Early stopping as a ridge. [Jacot et al.; Lee et al.]
7. **PL from the kernel.** $|\nabla L|^2\ge 2\lambda_{\min}(\Theta)\,L$ in three lines, joining item 6 to DEMON:38. [Liu, Zhu and Belkin]
8. **Hessian and kernel share a spectrum.** $J^\top J$ and $JJ^\top$. The stability threshold $2/\eta$ for a quadratic. [standard; Cohen et al.]
9. **The eigenlearning equations.** $\kappa$ from $n=\sum_i\lambda_i/(\lambda_i+\kappa)+\delta/\kappa$, learnability $\lambda_i/(\lambda_i+\kappa)$, test risk. A derivation by the cavity method or by deterministic equivalents. Double descent and the condition for benign overfitting as corollaries. [Simon et al.; Atanasov et al.; Bartlett et al.]
10. **One Wilsonian step for Gaussian-process regression.** Integrate out one unlearnable mode and watch the ridge shift. Check that iterating reproduces $\kappa$. [Howard et al., RD §3.2: the calculation was not read in detail and must be worked from the paper]
11. **The $1/n$ correction in a deep linear network.** The fourth cumulant of the output grows with $L/n$. [PDLT chapter 3: seen in the contents only]
12. **Lazy and rich.** Chizat et al.'s scaling argument. Woodworth et al.'s diagonal linear network, where the implicit bias moves from an $\ell_2$ to an $\ell_1$ character as the initialization shrinks. [abstracts only: work from the papers]
13. **Implicit bias in two lines and in one page.** Gradient descent on least squares from zero converges to the minimum-norm interpolant. The max-margin direction for logistic loss on separable data, sketched. [Soudry et al.]
14. **Self-stabilization at the edge.** The cubic term that turns growth of the oscillation into a fall in sharpness, and the central flow, stated. [Damian et al.; Cohen et al. 2024]
15. **The modified loss of a finite step.** Backward error analysis. [Smith et al.; the coefficient is to be taken from the paper, not from memory]

Items 3, 4, 5 and 10 are the renormalization-group teaching sequence. Items 6 to 9 carry Spine B's identity.

---

## 7. Recommendation

- **Spine B**: a spectrum and its cutoffs, with the surviving half of the classical theory as the first act.
- **One essay with a mathematics companion page**, about 9,000 words plus derivations. Split into two essays at generalization and training if the classical debate is to be told in full.
- **Teach the renormalization group through two maps the reader can iterate**: decimation of the Ising chain and the kernel recursion of a random network. Then use it three times: critical initialization, $L/n$, the renormalized ridge.
- **End on feature learning as the open problem**, with the kernel picture marked as the solved special case.
- **Do not repeat DEMON.** Link to its PL passage and add the one identification that the PL constant is a kernel eigenvalue. Link to its flat-minima caveat and add Andriushchenko et al. Qualify its Lyapunov sentence with the edge of stability, and recover the first-order law by time-averaging.

---

## 8. Not verified, not reached

- The four-role identity of Spine B is this dossier's synthesis. No source read states it whole. It is now derived in Appendix B and checked numerically on a linear model and on a small two-layer network. The Hessian–kernel step has a source after all, found by the parent session and confirmed in the text: Cohen et al. write that "for square loss, the neural tangent kernel shares eigenvalues with the Gauss-Newton matrix, which approximates the Hessian", and credit Kopitkov and Indelman (2020, not opened) with observing the kernel's top eigenvalue rise "until flatlining at 2/η". [P] On width, Cohen et al. say both that at infinite width "no progressive sharpening occurs" and that it "occurs to a greater degree" for narrower networks, "which is consistent with infinite-width NTK theory". [P] An independent review found no algebraic error and narrowed three statements (Appendix B.8).
- Quotations are from arXiv versions, extracted with `pdftotext`. None was checked against a journal version. SSBD was read in the authors' online copy.
- Abstract only: most papers of §3.2, §3.3, §4 and §5, as labelled. The accuracy gap between the convolutional tangent kernel and trained networks (Arora et al.) was not read. Malladi et al.'s conclusions were not read.
- Venues marked [U] are from memory.
- Not opened: Valiant 1984; Vapnik and Chervonenkis 1971; Blumer et al.; McAllester 1999; Bartlett 1998; Bousquet and Elisseeff 2002; Cesa-Bianchi et al. 2004; Caponnetto and De Vito 2007; Pacelli et al.; Allen-Zhu et al.; Foret et al.; Kunstner et al. 2023; Maddox et al. 2020; Barrett and Dherin; Chiang et al. on whether the optimizer's bias matters at all; Blanc et al.; Simsekli et al. on heavy-tailed noise; Choromanska et al. and Kawaguchi 2016 on landscapes; Draxler et al.; Paquette et al. on phases of scaling laws.
- PDLT beyond chapters 4 to 6 and the preface passage. Its NTK chapters and its appendix on the optimal aspect ratio were seen in the contents only.
- Howard et al.'s calculation (item 10 of §6.6) was not read in detail.
- The 2026 preprints are unreviewed. Berthier's authorship of arXiv:2609.01034 is from a search summary. arXiv:2611.06718, 2605.06821, 2507.01752 and 2607.14506 are known from search summaries only.
- Nexus: venue unconfirmed; experiments not examined beyond the abstract and conclusion.
- No search was made of the statistical-mechanics-of-learning literature before 2017 (Gardner, Seung, Sompolinsky and Tishby, and others), which is the ancestor of §4.4. Martin and Mahoney point to it.
- Singular learning theory was read at abstract level only.
- `renormalization-deep-learning-dossier.md` was not reopened. Another session is appending to it, and its section numbers are cited as they stood when it was written.

---

## 9. Open questions for the author

1. **The spine.** Does Spine B (a spectrum and its cutoffs) appeal, or is the plainer Spine A (the count failed and the order survived) preferred, at the cost of leaving the renormalization group with little to do?
2. **One essay or two.** Is the classical debate (Zhang et al. against Wilson, Nagarajan and Kolter against Negrea et al.) to be told at length? If so, two essays.
3. **Position on Wilson.** The site's commitments (Solomonoff, PAC-Bayes as free energy, compression as method) put it near Wilson's side. Should the essay say that it never needed rethinking, or keep the critics' point that a bound on a stand-in does not explain why training finds it?
4. **How much kernel.** The kernel regime is the solved case and not the practical one. How many words may the solved case take before the essay turns to what it misses?
5. **The teaching example.** Decimation and the kernel recursion as the two maps. Or the central limit theorem first, as the shortest fixed-point argument?
6. **Optimization.** Is the edge of stability enough, with implicit bias in a paragraph, or does the author want saddles and mode connectivity in the essay proper?
7. **Nexus.** Use it as the closing example for implicit bias, with its caveats, or leave an unreviewed preprint out?
8. **The companion page.** A new page, or an extension of DEMON-M, which is near its ceiling?
9. **A check.** Answered on 27 Nov 2026: the author asked for the four-role identity to be derived and reviewed. See Appendix B.

---

## 10. Source register

"Read" says how much was read in this pass. Journal records are in the text where given.

| Source | Identifier | Read |
|---|---|---|
| Shalev-Shwartz and Ben-David 2014 | doi:10.1017/CBO9781107298019; authors' online copy | Def. 3.1, Thms 6.7, 6.8, 7.7, ch. 7 opening |
| Zhang et al. 2017 | arXiv:1611.03530v2 | abstract, §1, one passage |
| Bartlett, Harvey, Liaw and Mehrabian | arXiv:1703.02930 | abstract |
| Belkin, Hsu, Ma and Mandal 2019 | arXiv:1812.11118 | abstract |
| Nakkiran et al. 2019 | arXiv:1912.02292v1 | abstract |
| Bartlett, Long, Lugosi and Tsigler 2020 | arXiv:1906.11300 | abstract |
| Hastie et al. 2022 | arXiv:1903.08560v5 | abstract |
| Nagarajan and Kolter 2019 | arXiv:1902.04742v4 | abstract, introduction |
| Negrea, Dziugaite and Roy 2020 | arXiv:1912.04265v3 | abstract |
| Bartlett, Montanari and Rakhlin 2021 | arXiv:2103.09177v1 | abstract, part of introduction |
| Belkin 2021 | arXiv:2105.14368v1 | abstract |
| Dziugaite and Roy 2017 | arXiv:1703.11008 | abstract |
| Zhou et al. 2019 | arXiv:1804.05862v3 | abstract |
| Arora, Ge, Neyshabur and Zhang 2018 | arXiv:1802.05296v4 | abstract |
| Lotfi et al. 2022 | arXiv:2211.13609v1 | abstract |
| Lotfi et al. 2024a | arXiv:2312.17173v3 | abstract |
| Lotfi et al. 2024b | arXiv:2407.18158 | abstract, figure caption |
| Finzi et al. 2025 | arXiv:2504.15208v1 | abstract |
| Blier and Ollivier 2018 | arXiv:1802.07044v5 | abstract |
| Delétang et al. 2024 | arXiv:2309.10668v2 | abstract |
| Wilson 2025 | arXiv:2503.02113v2 | abstract, position statement, §3.1 passages |
| Goldblum et al. 2023 | arXiv:2304.05366 | abstract |
| Valle-Pérez, Camargo and Louis 2019 | arXiv:1805.08522v5 | abstract |
| Mingard et al. 2020 | arXiv:2006.15191 | abstract |
| Curth, Jeffares and van der Schaar 2023 | arXiv:2310.18988v1 | abstract |
| Martin and Mahoney 2017 | arXiv:1710.09553 | abstract |
| Bartlett, Foster and Telgarsky 2017 | arXiv:1706.08498 | abstract |
| Jiang et al. 2019 | arXiv:1912.02178 | abstract, findings list |
| Hardt, Recht and Singer 2016 | arXiv:1509.01240 | abstract |
| Neyshabur, Tomioka and Srebro 2015 | arXiv:1412.6614v4 | abstract |
| Murfet et al. 2020; Lau et al. 2023 | arXiv:2010.11560; arXiv:2308.12108v2 | abstracts |
| arXiv:2503.07325 | arXiv:2503.07325 | abstract |
| Jacot, Gabriel and Hongler 2018 | arXiv:1806.07572v4 | abstract |
| Lee et al. 2019 | arXiv:1902.06720v4 | abstract |
| Lee et al. 2018 | arXiv:1711.00165v3 | abstract |
| Chizat, Oyallon and Bach 2019 | arXiv:1812.07956v5 | abstract |
| Arora et al. 2019 | arXiv:1904.11955v2 | abstract |
| Yang and Hu 2021 | arXiv:2011.14522 | abstract, Figure 1 caption |
| Roberts, Yaida and Hanin 2022 | arXiv:2106.10165v2 | preface passage, §6.3 passages, contents |
| Ghorbani et al. 2020 | arXiv:2006.13409 | abstract |
| Damian, Lee and Soltanolkotabi 2022 | arXiv:2206.15144v1 | abstract |
| Ba et al. 2022 | arXiv:2205.01445 | abstract |
| Fort et al. 2020 | arXiv:2010.15110v1 | abstract |
| Vyas, Bansal and Nakkiran 2022 | arXiv:2206.10012v1 | abstract |
| Geiger et al. 2020 | arXiv:1906.08034 | abstract |
| Woodworth et al. 2020 | arXiv:2002.09277v3 | abstract |
| Wei, Hu and Steinhardt 2022 | arXiv:2203.06176 | abstract |
| Malladi et al. 2023 | arXiv:2210.05643 | opening only |
| Turnbull and Simon 2026 | arXiv:2611.13431v1 | abstract |
| Kumar et al. 2024 | arXiv:2310.06110v3 | abstract |
| Bordelon, Canatar and Pehlevan 2020 | arXiv:2002.02561v7 | abstract |
| Canatar, Bordelon and Pehlevan 2021 | arXiv:2006.13198 | abstract, one passage |
| Simon et al. 2023 | arXiv:2110.03922v6 | abstract, introduction, §4.1 |
| Atanasov, Zavatone-Veth and Pehlevan | arXiv:2405.00592v4 | abstract, introduction |
| Rahaman et al. 2019 | arXiv:1806.08734 | abstract |
| Saxe, McClelland and Ganguli | arXiv:1312.6120 | abstract, one passage |
| Bahri et al. 2021; Maloney et al. 2022; Bordelon et al. 2024; Michaud et al. 2023 | arXiv:2102.06701; 2210.16859v1; 2402.01092v4; 2303.13506v3 | abstracts |
| Hanin and Nica 2019 | arXiv:1909.05989v1 | abstract |
| Dyer and Gur-Ari 2019 | arXiv:1909.11304v1 | abstract |
| Poole et al. 2016 | arXiv:1606.05340v2 | abstract |
| Schoenholz et al. 2017 | arXiv:1611.01232v2 | abstract |
| Mei, Montanari and Nguyen 2018 | arXiv:1804.06561v2 | abstract |
| Chizat and Bach 2018 | arXiv:1805.09545v2 | abstract |
| Yang et al. 2023 | arXiv:2310.02244v5 | abstract |
| Bordelon and Pehlevan 2022 | arXiv:2205.09653v3 | abstract |
| Seroussi, Naveh and Ringel 2023 | arXiv:2112.15383v3 | abstract |
| Fischer et al. 2024 | arXiv:2405.10761v1 | one passage |
| Rubin et al. 2025 | arXiv:2502.03210v2 | one passage |
| Radhakrishnan et al. 2024 | arXiv:2212.13881v3 | abstract |
| Atanasov, Bordelon and Pehlevan 2021 | arXiv:2111.00034v2 | abstract |
| Li et al. 2024 | arXiv:2412.18756 | abstract |
| Liu, Zhu and Belkin 2022 | arXiv:2003.00307 | abstract |
| Du et al. 2019 | arXiv:1810.02054v2 | abstract |
| Dauphin et al. 2014; Lee et al. 2016; Jin et al. 2017 | arXiv:1406.2572; 1602.04915v2; 1703.00887 | abstracts |
| Garipov et al. 2018; Frankle et al. 2020; Entezari et al. 2021; Ainsworth et al. 2023 | arXiv:1802.10026v4; 1912.05671v4; 2110.06296; 2209.04836v6 | abstracts |
| Soudry et al. 2018; Lyu and Li 2020; Gunasekar et al. 2017; Razin and Cohen 2020; Vardi 2022 | arXiv:1710.10345; 1906.05890v4; 1705.09280v1; 2005.06398v2; 2208.12591v3 | abstracts |
| Keskar et al. 2017 | arXiv:1609.04836v2 | abstract |
| Andriushchenko et al. 2023 | arXiv:2302.07011 | abstract, introduction passages |
| Cohen et al. 2021 | arXiv:2103.00065 | abstract, passages on width |
| Damian, Nichani and Lee 2023 | arXiv:2209.15594 | abstract |
| Cohen, Damian et al. 2024 | arXiv:2410.24206 | introduction |
| Berthier 2026 | arXiv:2609.01034 | abstract |
| Regis and Chewi 2026 | arXiv:2611.08358 | abstract |
| Lewkowycz et al. 2020 | arXiv:2003.02218 | abstract |
| Li, Malladi and Arora 2021 | arXiv:2102.12470 | abstract, contributions |
| Smith et al. 2021 | arXiv:2101.12176v1 | abstract |
| Damian, Ma and Lee 2021; Li, Wang and Arora 2022 | arXiv:2106.06530v2; 2110.06914 | abstracts |
| Geiping et al. 2022 | arXiv:2109.14119v2 | abstract |
| Mandt, Hoffman and Blei 2017 | arXiv:1704.04289 | abstract |
| Kunstner et al. 2024 | arXiv:2402.19449 | abstract |
| Chen et al. 2026 (Nexus) | arXiv:2604.09258v3 | abstract, method passage, conclusion |
| Jona-Lasinio 2000 | arXiv:cond-mat/0009219 | abstract |

## Appendix A. How the reading was done

- 126 arXiv PDFs were downloaded and converted with `pdftotext`. Abstracts were read for all that are cited, and passages were located by keyword search in the extracted text. SSBD was read the same way from the authors' online PDF.
- 21 DOIs were checked against Crossref.
- Five web searches were run on 27 Nov 2026 for work since 2025 in each area, for the Nexus preprint, and for defences of the classical theory. They found the 2025 and 2026 items in §3.3, §4.3 and §5.3. They are not an exhaustive survey.
- The site's essays were searched for: VC dimension, PAC, PAC-Bayes, tangent kernel, NTK, double descent, overparameterization, implicit bias, implicit regularization, generalization bound, regret, uniform convergence, benign overfitting, flat minima, sharpness, edge of stability, lazy training, feature learning, mean field, Occam, minimum description, Solomonoff, grokking, lottery ticket, mode connectivity, singular learning. The passages in §1 were read.
- No subagents were used.

## Appendix B. The four-role identity, derived and checked

Added 27 Nov 2026 at the author's request. It derives the claim behind Spine B (§6.4) and says how far it holds. The derivation is this dossier's [I] except where a source is named. An independent review found no algebraic error and narrowed three statements. This text is the corrected version, and B.8 records what changed.

### B.1 Setting

- A model $f(x;w)$ with scalar output and parameters $w\in\mathbb R^p$. A sample $x_1,\dots,x_n$ with targets $y\in\mathbb R^n$. Residual $r=f-y\in\mathbb R^n$ and loss $L(w)=|r|^2/(2n)$. Everything below is for this squared loss.
- The Jacobian $J\in\mathbb R^{n\times p}$, $J_{a\alpha}=\partial f(x_a)/\partial w_\alpha$. The Gram matrix of the tangent kernel on the sample, $K=JJ^\top\in\mathbb R^{n\times n}$, with eigenvalues $\mu_1\ge\dots\ge\mu_n\ge 0$.
- The lazy regime: $J$ does not depend on $w$. This is exact for a model linear in its parameters. It is the infinite-width limit of §4.1.
- The population spectrum. The kernel $k(x,x')=\nabla_w f(x)\cdot\nabla_w f(x')$ has eigenvalues $\lambda_1\ge\lambda_2\ge\dots$ and eigenfunctions $\phi_i$ orthonormal under the data distribution.

Two spectra of one kernel are in play: the $n$ Gram eigenvalues $\mu_j$ on the sample, and the population eigenvalues $\lambda_i$. The Hessian's spectrum is the Gram spectrum again (role 3).

### B.2 What is exact

**Role 1: the PL constant.** $\nabla L=J^\top r/n$, so
$$\tfrac12|\nabla L|^2=\frac{r^\top K r}{2n^2}\ \ge\ \frac{\mu_n}{n}\cdot\frac{|r|^2}{2n}=\frac{\mu_n}{n}\,L.$$
This holds at every $w$ of any model, with $K=K(w)$. It says something when $\mu_n>0$, which needs $p\ge n$. In the lazy regime $K$ is constant, the minimum of $L$ is $0$, and this is the PL inequality of DEMON:38 with $\mu_{\mathrm{PL}}=\mu_n/n$. Equality holds when $r$ is the bottom eigenvector of $K$. Outside the lazy regime one needs a lower bound on $\mu_n(K(w))$ over a ball around the initialization, which is Liu, Zhu and Belkin's condition (§5.1): the square loss is PL\* at $w$ with constant "$\mu=\lambda_{\min}(K(w))$", "the smallest eigenvalue of the kernel matrix". [P]

**Role 2: the rates.** Under gradient flow $\dot w=-\nabla L$,
$$\dot r=J\dot w=-\frac1n K r.$$
In the lazy regime, in the eigenbasis of $K$, $r_j(t)=e^{-\mu_j t/n}r_j(0)$. Mode $j$ of the residual is fitted at time about $n/\mu_j$. This is Jacot et al.'s statement that convergence "is fastest along the largest kernel principal components". Gradient descent with step $\eta$ multiplies $r_j$ by $1-\eta\mu_j/n$ per step. It is stable exactly when $\eta\mu_1/n<2$.

**Role 3: the sharpness.**
$$\nabla^2L=\frac1n J^\top J+\frac1n\sum_a r_a\,\nabla^2_w f(x_a).$$
The second term vanishes in the lazy regime, and in any model at a point that fits the data. $J^\top J$ and $JJ^\top$ have the same nonzero eigenvalues, by the singular value decomposition of $J$. Cohen et al. state the fact: "for square loss, the neural tangent kernel shares eigenvalues with the Gauss-Newton matrix, which approximates the Hessian". [P] So the Hessian's nonzero eigenvalues are $\mu_j/n$, and the largest is the sharpness $S=\mu_1/n$. The stability condition $S<2/\eta$ is the condition of role 2. The other $p-n$ eigenvalues are zero. They are the directions along the valley floor of DEMON:38, and the PL constant is the smallest nonzero Hessian eigenvalue. The ratio $S/\mu_{\mathrm{PL}}=\mu_1/\mu_n$ is the condition number of $K$.

**Role 4, first half: an exact sum rule.** Take a model linear in its parameters, $f(x)=\psi(x)\cdot w$, with features $\psi_i=\sqrt{\lambda_i}\,\phi_i$. Write $\zeta_i\in\mathbb R^n$ for $\phi_i$ evaluated on the sample. Then $K=\sum_i\lambda_i\zeta_i\zeta_i^\top$. Ridge regression with ridge $\delta$, in Simon et al.'s convention, gives $\hat w=J^\top(K+\delta)^{-1}y$. Let the target be $\phi_i$ itself, so $y=\zeta_i$. The coefficient of $\phi_i$ in the fitted function is
$$\hat L_i=\lambda_i\,\zeta_i^\top(K+\delta)^{-1}\zeta_i.$$
Summing over $i$,
$$\sum_i\hat L_i=\operatorname{tr}\bigl[(K+\delta)^{-1}K\bigr]=n-\delta\operatorname{tr}(K+\delta)^{-1}.$$
This is Simon et al.'s conservation law, and the middle expression is their equation 53: total learnability is at most $n$, "with equality at zero ridge parameter". [P] Define $\hat\kappa=1/\operatorname{tr}(K+\delta)^{-1}$. The sum rule reads $n=\sum_i\hat L_i+\delta/\hat\kappa$, at any finite $n$ and for any features.

**Role 4, second half: an exact cavity form.** Remove mode $i$ from the Gram matrix: $K=K_{-i}+\lambda_i\zeta_i\zeta_i^\top$. The Sherman–Morrison formula gives
$$\hat L_i=\frac{\lambda_i q_i}{1+\lambda_i q_i}=\frac{\lambda_i}{\lambda_i+1/q_i},\qquad q_i=\zeta_i^\top(K_{-i}+\delta)^{-1}\zeta_i.$$
At zero ridge this needs $p>n$, so that $K_{-i}$ is invertible. Each mode's learnability has the form $\lambda_i/(\lambda_i+\text{threshold})$ exactly, with its own threshold $1/q_i$. Simon et al. describe their derivation as "an eigenmode-removal argument reminiscent of the cavity method". [P]

### B.3 The bridge between the two spectra, and its conditions

The eigenlearning framework says that the thresholds $1/q_i$ are all one number $\kappa$, fixed by the population spectrum through $n=\sum_i\lambda_i/(\lambda_i+\kappa)+\delta/\kappa$ (§4.4). Its assumption is "an experimentally-validated 'universality' assumption that the kernel features may be replaced by independent Gaussian features with the same statistics", and its authors say that results under it "are nonrigorous". [P]

A stronger statement ties $\kappa$ to the Gram spectrum. Suppose that

1. $\zeta_i$ is independent of the other modes, with mean-zero entries;
2. its entries have the same variance at every sample point;
3. the matrix $A=(K+\delta)^{-1}$ is not dominated by a few eigenvalues: $\operatorname{tr}A^2\ll(\operatorname{tr}A)^2$.

Then $q_i$ concentrates on $\operatorname{tr}(K_{-i}+\delta)^{-1}$, which differs from $\operatorname{tr}A=1/\hat\kappa$ by a rank-one correction. So $\hat L_i\approx\lambda_i/(\lambda_i+\hat\kappa)$, and substituting into the exact sum rule gives the equation that defines $\kappa$. Hence
$$\kappa\ \approx\ \hat\kappa=\frac{1}{\operatorname{tr}(K+\delta)^{-1}}=\Bigl[\sum_{j=1}^n\frac{1}{\mu_j+\delta}\Bigr]^{-1}.$$

- This is the Silverstein equation: $1/\kappa$ is the Stieltjes transform of $K/n$ at $-\delta/n$. [S: the reviewer of B.8 confirmed the identification; no reference was checked]
- For $\delta>0$ the sum rule gives $\delta/\hat\kappa=n-\operatorname{tr}[K(K+\delta)^{-1}]$, which is the quantity generalized cross-validation is built on. Atanasov et al. make the same point: the renormalization can be estimated "using only training data". [P for the quotation; I for the rest]
- **The trace form is more fragile than eigenlearning itself.** It fails at zero ridge in three cases, all at $n=300$:
  - *$p$ close to $n$.* Isotropic Gaussian features with $p=301$: $\hat\kappa$ ranged from $2\times10^{-4}$ to $8\times10^{-3}$ over ten seeds against $\kappa=3.3\times10^{-3}$. Condition 3 fails.
  - *Per-sample scale variation.* Multiply each row of Gaussian features by a random positive factor, keeping unit variance on average. Then $\hat\kappa/\kappa\approx0.08$. The measured learnabilities still match the population $\kappa$ (mode 100: 0.652 against 0.653), because the interpolant at zero ridge does not change when rows are rescaled, and $\operatorname{tr}K^{-1}$ does. Condition 2 fails.
  - *Fourier eigenfunctions on a circle.* $\hat\kappa/\kappa\approx0.02$, because nearly coincident sample points make $K$ nearly singular. [S: reviewer]
  
  The first two were found by the reviewer and reproduced here. With a ridge of $\delta=3$ the trace form recovers in all three, to within a few percent. In the rescaled case with that ridge the learnabilities themselves then depart from the eigenlearning prediction (mode 100: 0.050 measured against 0.079), which is universality failing and not the trace form.
- So the dependable statement is the exact one: each mode has threshold $1/q_i$. That the thresholds agree across modes is eigenlearning's claim. That they equal $1/\operatorname{tr}(K+\delta)^{-1}$ holds for Gaussian-like features with $p$ well above $n$, or when the ridge dominates the bottom of the Gram spectrum.

### B.4 How the roles connect

1. **A two-sided bound between the PL constant and $\hat\kappa$.** At zero ridge $\hat\kappa$ is the harmonic mean of the Gram eigenvalues divided by $n$. A harmonic mean of $n$ positive numbers lies between the smallest and $n$ times the smallest. So
$$\mu_{\mathrm{PL}}=\frac{\mu_n}{n}\ \le\ \hat\kappa\ \le\ \mu_n=n\,\mu_{\mathrm{PL}}.$$
The ratio $\mu_{\mathrm{PL}}/\hat\kappa$ lies between $1/n$ and $1$. It is $1$ when all Gram eigenvalues are equal, and it approaches $1/n$ when one eigenvalue is far below the rest. For Gaussian features with $p\gg n$ the ratio was between 0.18 and 0.34 in the checks of B.6, so there the two are of one order. That is an observation about that setting and not a consequence of the bound: with $p=301$ and $n=300$ the ratio was 0.005, about $1.5/n$. With a ridge the bound becomes $(\mu_n+\delta)/n\le\hat\kappa\le\mu_n+\delta$.
2. **Resolved modes carry population eigenvalues, approximately.** For modes with $\lambda_j\gg\kappa$, $\mu_j/n\approx\lambda_j$. For Gaussian features the relative fluctuation is about $\sqrt{2/n}$, and there is a bias that grows as $\lambda_j$ comes down toward $\kappa$. The reviewer measured ratios of 0.91 to 1.11 for the top ten modes at $n=300$, and a bias of 5 to 16 percent of either sign at $\lambda_j/\kappa$ between 5 and 8. [S: reviewer] So the fitting rate of a well-resolved mode is about $\lambda_j$ and the sharpness is about $\lambda_1$, with no systematic dependence on the sample size. For modes at or below $\kappa$ the Gram eigenvalues are set by the unresolved bulk and not by any single $\lambda_j$. In the isotropic check of B.6, where nothing is resolved, $\mu_1/n$ is 5.8 against $\lambda_1=1$.
3. **Three thresholds on one axis.** On the axis of eigenvalue per sample:
   - training time $t$ has fitted the residual modes with $\mu_j/n\gtrsim 1/t$;
   - a sample of size $n$ has resolved the population modes with $\lambda_i\gtrsim\kappa$;
   - a step size $\eta$ is stable when $\mu_1/n<2/\eta$.
   The first two cut from below and select which modes are learned. The third bounds from above and constrains where the trajectory can stay. They are different kinds of threshold, as §6.4 warned.
4. **Stopping early resembles a ridge.** For one mode, gradient flow from zero leaves the fraction $1-e^{-\mu t/n}$ fitted, and a ridge leaves $\mu/(\mu+\delta)$. The two curves have the same shape with $\delta$ about $0.7\,n/t$, and differ by at most 0.14 there. [I; the gap is the reviewer's figure]
5. **Outside the lazy regime the step size caps the kernel.** Near a fit $S\approx\mu_1(K(w))/n$. The edge-of-stability constraint $S\le 2/\eta$ (Damian et al.) then says that training cannot stay near a fit whose kernel has top Gram eigenvalue above $2n/\eta$. Progressive sharpening is growth of that eigenvalue. Cohen et al. cite Kopitkov and Indelman (2020, not opened) for the observation that the kernel's largest eigenvalue "rose until flatlining at 2/η". [P for the quotation] This links §5.3 to feature learning. Away from a fit the residual term of role 3 is present and the statement is approximate.

### B.5 Where it stops

- **A moving kernel.** Role 1 holds pointwise with $K(w)$. Role 3 holds at fits, and approximately near them. Role 2's rates become time-dependent. Role 4 is a statement about a fixed kernel and has no counterpart.
- **Away from a fit.** The Hessian has the extra term $\frac1n\sum_a r_a\nabla^2 f(x_a)$. In B.6 it shifts the top eigenvalue by about 2 percent at width 16 and by less than 0.1 percent at width 1,024. The reviewer saw 3 to 10 percent at width 16.
- **Other losses.** All four roles are for squared loss. With cross-entropy the Hessian is $J^\top DJ/n$ plus a residual term, where $D$ holds the second derivatives of the loss. Cohen et al. report that near the end of training "even as the maximum Hessian eigenvalue drops, the maximum NTK eigenvalue still increases". [P] The squared gradient then scales as $L^2$ near zero loss, so there is no PL constant and the rates are not exponential. [S: reviewer]
- **Ridge and role 1.** In the lazy model with objective $L+\delta|w|^2/(2n)$ the Hessian is $(J^\top J+\delta)/n$. Its smallest eigenvalue is $\delta/n$ when $p>n$. On the row space of $J$, where gradient flow from $w=0$ stays, the smallest is $(\mu_n+\delta)/n$.
- **Real kernels.** Role 4 rests on Gaussian universality, and the trace form of B.3 on more. Wei, Hu and Steinhardt (§4.3) find generalized cross-validation accurate for kernels from trained networks. That is evidence and not proof.
- **Several outputs.** $K$ becomes $nC\times nC$ for $C$ outputs. The algebra is unchanged. (Not checked numerically.)

### B.6 Numerical checks

Run on 27 Nov 2026 with numpy and scipy. The scripts were kept outside the repository and are not committed. The reviewer wrote separate scripts and obtained the same figures to the precision shown.

**Linear model.** Gaussian features with population eigenvalues $\lambda_i=i^{-\alpha}$, $p=3{,}000$, three seeds each.

| Check | $n=300$, $\alpha=1.5$, $\delta=0$ | $n=300$, $\alpha=1.5$, $\delta=3$ | $n=300$, $\alpha=2.5$, $\delta=0$ |
|---|---|---|---|
| Nonzero Hessian eigenvalues against $\mu_j/n$, largest relative gap | $3\times10^{-13}$ | same | $1\times10^{-10}$ |
| $\tfrac12\lvert\nabla L\rvert^2/L$ in the worst direction against $\mu_n/n$ | equal ($1.60\times10^{-4}$) | n/a | equal ($2.29\times10^{-7}$) |
| Smallest $\tfrac12\lvert\nabla L\rvert^2/L$ over 200 random points | $5.4\times10^{-3}$ | n/a | $8.7\times10^{-4}$ |
| Loss after 400 steps at $\eta=1.98/S$, relative to start | 0.34 | same | 0.92 |
| Loss after 400 steps at $\eta=2.02/S$, relative to start | over 100 | same | over 100 |
| $\kappa$ from the population equation | $5.302\times10^{-4}$ | $1.1688\times10^{-2}$ | $1.248\times10^{-6}$ |
| $\hat\kappa=1/\operatorname{tr}(K+\delta)^{-1}$ | $5.285\times10^{-4}$ | $1.1688\times10^{-2}$ | $1.237\times10^{-6}$ |
| Sum rule $\sum_i\hat L_i=n-\delta/\hat\kappa$, residual | $10^{-12}$ | $10^{-13}$ | $10^{-10}$ |
| Cavity form for one mode, residual | $10^{-14}$ | $10^{-15}$ | $10^{-12}$ |
| $\mu_{\mathrm{PL}}/\hat\kappa$ | 0.30 | n/a | 0.19 |

Learnability of modes 1, 10, 50, 100, 200, 500 at $n=300$, $\alpha=1.5$, $\delta=0$, mean of three seeds: measured 0.9995, 0.984, 0.837, 0.647, 0.391, 0.137; predicted by $\lambda_i/(\lambda_i+\kappa)$ 0.9995, 0.984, 0.842, 0.654, 0.400, 0.144. A single draw scatters around the prediction by 0.02 to 0.09. [S: reviewer] Top three Gram eigenvalues over $n$: 1.022, 0.355, 0.202 against population 1, 0.354, 0.192.

Two further settings. At $n=100$ the ratio $\mu_{\mathrm{PL}}/\hat\kappa$ was 0.34. In an isotropic model ($\lambda_i=1$, $p=600$, $n=300$) $\kappa=1$ against $\hat\kappa=1.003$, every learnability was near $1/2$, and the ratio was 0.18. The failure cases are in B.3.

**Two-layer network.** $f(x)=m^{-1/2}\sum_k a_k\tanh(w_k\cdot x)$, 24 points in 6 dimensions, smooth targets, squared loss, gradient descent at step $0.5/S$, a quarter of the stability threshold, trained until the loss fell by a factor of $10^5$. Two seeds per width. The top Hessian eigenvalue was computed by Lanczos iteration on finite-difference Hessian-vector products.

| Width $m$ | Top Hessian against $\mu_1/n$ at initialization | The same at the fit | Relative change of $K$ over training |
|---|---|---|---|
| 16 | 0.2835 against 0.2776 | 0.2642 against 0.2642 | 0.14 |
| 64 | 0.2337 against 0.2336 | 0.2425 against 0.2425 | 0.07 |
| 1,024 | 0.2338 against 0.2339 | 0.2342 against 0.2342 | 0.004 |
| 8,192 | 0.2402 against 0.2402 | 0.2401 against 0.2401 | 0.0004 |

(First seed of each width. The second seeds agree in pattern.)

- At a fit the top Hessian eigenvalue equals $\mu_1/n$ to four digits at every width, as role 3 says.
- The kernel's change over training falls with width. The wide networks are lazy and the narrow ones are less so. The rate of the fall depends on the task.
- This smooth, easy problem shows no progressive sharpening at any width. Cohen et al. report that for shallow networks and easy data the sharpness "may rise only a small amount". [P] With noisy targets the reviewer saw $\mu_1/n$ rise from 0.29 to 0.73 at width 16, and larger kernel changes at every width. [S: reviewer] The check confirms the identity. It is not a demonstration of the edge of stability.

### B.7 Verdict on the claim

The claim of §6.4 holds in the lazy regime for squared loss, in this form.

1. It is one kernel seen through two spectra. Roles 1 to 3 are exact statements about its Gram spectrum on the sample, given a constant Jacobian (or, for role 3, a fit). Role 4 is about its population spectrum.
2. The bridge between the spectra is conditional. For resolved modes $\mu_j/n\approx\lambda_j$. The effective regularization satisfies $\kappa\approx1/\operatorname{tr}(K+\delta)^{-1}$ for Gaussian-like features with $p$ well above $n$, or with enough ridge. It can fail by an order of magnitude or more otherwise, while eigenlearning's predictions still hold.
3. The PL constant is not $\kappa$. At zero ridge $\mu_n/n\le\hat\kappa\le\mu_n$. The two were within a factor of 3 to 6 for Gaussian features with $p\gg n$, and a factor of 200 apart when $p$ was just above $n$.
4. Within role 4, the sum rule and the cavity form are exact for any features. Only the step from mode-dependent thresholds to one $\kappa$ needs universality.

For the essay: it is safe to say that in the solved case one kernel sets the speed of training, the largest stable step, and what a sample of a given size can learn. The essay should not say that the three thresholds are one number, and should not present the trace form of $\kappa$ as general.

The parent session raised the two-spectra point independently while this appendix was being written. Its observation that the two spectra "part ways" below the resolved modes, and that the parting may be where $\kappa$ sits, agrees with B.4 item 2.

### B.8 Independent review

A fresh agent with no access to the derivation's reasoning or scripts re-derived B.2 and B.3 from the definitions and ran its own numerical tests on 27 Nov 2026.

- **Outcome.** "No algebraic error found in B.2 or B.3; every 1/n and 1/2 factor and every inequality direction checks." Every entry of the B.6 tables was consistent with its runs.
- **Narrowed after review.**
  - The first version said that $\kappa$ "is a function of the Gram spectrum alone". That is false in general. B.3 now states the three conditions and the three failure cases.
  - The first version said that the PL constant and $\kappa$ "are of one order". That holds for Gaussian features with $p\gg n$ and not as a rule. B.4 item 1 now says so.
  - The first version said that roles 1 to 3 "need nothing". They need squared loss and a constant Jacobian or a fit.
- **Smaller corrections taken.** The fluctuation and bias in $\mu_j/n\approx\lambda_j$. The ridge bullet's restriction to the lazy model. Cross-entropy breaks roles 1 and 2 as well as 3. "Near a fit" in B.4 item 5. The $p>n$ condition on the cavity form. The dependence of B.6's network observations on the task.
- **Not checked by the reviewer.** Simon et al.'s equation 53 and all quotations (these were checked against the source texts by this session). The claims attributed to Wei, Hu and Steinhardt, to Cohen et al. and to Damian et al. Width 8,192. The multi-output bullet. B.4 item 5 numerically.
- **Not checked by anyone.** The Silverstein identification against a reference. Kernels on real data.
