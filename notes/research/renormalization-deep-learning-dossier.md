# Dossier: renormalization and deep learning

Status: research pass, 27 Nov 2026, for the first entry of `future-post-ideas.md`: "Renormalization and deep learning: is a network's depth a renormalization-group flow?" Nothing here is essay prose. No essay is drafted. The file is uncommitted.

Purpose: let the author decide whether the idea carries an essay of its own or a section of another essay.

Verdict in brief (argued in §4.5): a section, most naturally of the interpretability synthesis. Confidence about 70 percent. The question as posed has an answer that the literature already gives, and the answer is mostly "no, not depth". Two claims that the sources do not make are available (§4.4, theses T2 and T3). Both attach to essays that exist or are planned, and together they fill a section. They would carry an essay only if the author wants a third piece in the line of *The Standard of Motion* and *The Demon Is a Learner* and is willing to teach the renormalization group in it.

## Evidence labels

The labels are those of `structural-realism-variants-dossier.md`.

- **[P]** read in the primary text during this pass. A quotation or a location is given.
- **[P\*]** seen in the primary text only as a search hit, without its context. Recheck before relying on it.
- **[A]** abstract only. The work exists as cited. What it argues is known only from its abstract.
- **[C]** citation only. The bibliographic record was confirmed and nothing of the content was read.
- **[S: source]** second-hand: reported by the named source, which was read.
- **[I]** inferred: this dossier's own reasoning, not a claim found in a source.
- **[U]** unverified: from memory, not confirmed in this pass.

"Crossref" after a reference means its title, authors, journal, volume, pages and year were checked against the Crossref record for that DOI. A quotation that begins mid-sentence in its source may be capitalized here, and inline mathematics inside a quotation is retypeset. Quotations come from the arXiv versions named in the source register (§8), not from the journal versions. Appendix A says how the reading was done.

## Legend for the site's essays

DEMON = *The Demon Is a Learner* (`notes/the-demon-is-a-learner.md`); DEMON-M = its mathematics page; WDAT = *What a Description Answers To*; GRAIN = *The Grain of the Hard Problem*; WPQM = `notes/wolfram-physics-quantum-mechanics.md`; INTERP = `notes/research/architecture-interpretability-and-audit.md`. Numbers after a colon are line numbers in the `.md` source.

Abbreviations for sources: MS = Mehta and Schwab 2014; LT = Lin and Tegmark 2016 (arXiv v1 and v2); LTR = Lin, Tegmark and Rolnick 2017 (arXiv v3 and v4, and the journal version); KJR = Koch-Janusz and Ringel 2018; PDLT = Roberts, Yaida and Hanin, *The Principles of Deep Learning Theory*. RG = renormalization group; IB = information bottleneck; RBM = restricted Boltzmann machine.

---

## 1. Where the site already touches this

An essay or section would link to these passages and not repeat them. All are [P] in the site's own files.

1. **The depth passage.** DEMON:94. A stack of stochastic layers connected only in sequence is a Markov chain in depth. The H-theorem for Markov chains applies with depth in place of time. "Each layer is a coarse graining." Then: "Pankaj Mehta and David Schwab matched stacked restricted Boltzmann machines to the renormalization group, the method by which physics coarse-grains a system one scale at a time." The sentence is accurate as it stands (§2.1). "Matched" claims no more than the paper shows.
2. **The H-theorem.** DEMON-M:135–143 (§9.7). $D(\mu P\|\pi P)\le D(\mu\|\pi)$ for any kernel $P$. The arrow comes from "a kernel chosen without reference to $\mu_t$". This is the data-processing inequality that every account of information lost with depth rests on.
3. **Relevant information and the bottleneck.** DEMON:140–148 and DEMON-M:194–226 (§10.3). Still, Sivak, Bell and Crooks 2012: dissipation is at least $kT(I_{\text{mem}}-I_{\text{pred}})$. Still 2020: efficiency falls with $I_{\text{mem}}/I_{\text{rel}}$. Minimizing the bound on dissipation gives the information bottleneck of Tishby, Pereira and Bialek, with the temperature ratio as the trade-off parameter. Kawaguchi et al. 2023 bound generalization by $I[X,Z\mid Y]$. This is the site's standing account of "relevant".
4. **Macrostates as predictors.** DEMON:172. Shalizi and Moore: "The observer supplies the observables. The dynamics then decides which refinement of them makes states that 'predict their own future'." A JEPA searches for such states. This is the answer the site already gives to "whose coarse-graining?", and T2 below extends it.
5. **Diffusion.** DEMON:166 and DEMON-M:395–410 (§12.10). The forward process forgets, a trained score reverses it at the level of ensembles, and Premkumar's neural entropy is the floor on what the network stores. Nothing there mentions scale. The inverse-RG reading of diffusion (§2.5) would be new to the site.
6. **Mean field, criticality.** DEMON-M:381–393 (§12.9). Mean field, the cavity method, phase transitions as thresholds. DEMON-M §12 is a toolbox of ten statistical-mechanics tools for learners, and the renormalization group is not among them. §12.5 is headed "Fluctuation equals response" (heading seen, section not reread in this pass).
7. **The reality criterion.** WDAT:144: "A pattern is real, relative to a family of interventions, when a model of it is a causal abstraction of the system under an admissible map." WDAT:174: "A map is *admissible* when it is stable under any shift of the lower level that the family of interventions cannot detect." WDAT:176–178 gives the examples, among them "Retrain the network from a different random seed." WDAT:156 reports Rosas et al.'s three closures. WDAT:162: "Exact abstraction is rare. An approximate one needs a tolerance, and a tolerance looks like a choice. The family sets it."
8. **The basis test case.** WDAT:206–216. The function fixes a representation only up to an invertible linear map. An elementwise nonlinearity, an energy cost, the optimizer or an analyst's sparsity penalty can each break the symmetry. "In every case one symmetry is left. Swap two neurons, together with their weights, and nothing changes." INTERP:589–593 (thesis 5) states the same case for the interpretability synthesis.
9. **Coarse-grainings relative to interactions.** GRAIN:125: "A coarse variable earns reality when interventions and interactions repeatedly respect it." GRAIN:129 reconciles this with Wolfram's observers.
10. **Universality in the Ruliad notes.** WPQM:151–159 calls the claim that all observers see the same large-scale physics "a universality conjecture". The word is used in the RG sense there without the RG. The Ruliad geometry note is being edited by another session and was not opened.
11. **Other uses of the word.** DEMON:52 uses "renormalization" for normalizing a probability vector in mirror descent. `the-possible-the-real-and-the-actual.md`:51 uses renormalization in quantum field theory as an example of removing artifacts of a description. Neither bears on this topic.

Not on the site: block spins, fixed points, relevant and irrelevant operators, scaling dimensions, universality classes as technical terms, the Mehta–Schwab critiques, RSMI, RG readings of diffusion.

---

## 2. The sources named in the seed

### 2.1 Mehta and Schwab 2014

P. Mehta and D. J. Schwab, "An exact mapping between the Variational Renormalization Group and Deep Learning", [arXiv:1410.3831](https://arxiv.org/abs/1410.3831) (v1, 14 Oct 2014, 8 pages). Read in full. The arXiv listing shows no journal reference, and a Crossref title search found no journal version. [P]

**What is mapped to what.** [P]

- Kadanoff's variational RG couples the physical spins $v$ to coarse spins $h$ through an operator $T_\lambda(v,h)$ with variational parameters $\lambda$. The coarse Hamiltonian is defined by $e^{-H^{RG}_\lambda[h]} = \operatorname{Tr}_v e^{T_\lambda(v,h)-H(v)}$ (their eq. 6).
- An RBM has a joint energy $E(v,h)$ and marginals $p_\lambda(v)$, $p_\lambda(h)$.
- The mapping is their eq. 18: $T(v,h) = -E(v,h) + H[v]$, where $H[v]$ is the Hamiltonian of the data distribution. "This equation defines a one-to-one mapping between the variational RG scheme and RBM based DNNs."
- From it follows eq. 21, $H^{RG}_\lambda[h] = H^{RBM}_\lambda[h]$: the renormalized Hamiltonian is the Hamiltonian of the RBM's marginal over hidden units.
- $e^{T}$ is "a variational approximation for the conditional probability of the hidden spins given the visible spins". The RG is exact, meaning $\operatorname{Tr}_h e^{T_\lambda(v,h)}=1$, exactly when the RBM's marginal over $v$ reproduces the data distribution.

**Under which assumptions.** [P] except where marked.

- The data Hamiltonian $H[v]$ enters the definition of $T$. So the mapping is a change of notation: any joint distribution over $(v,h)$ defines a $T$. [I] The authors say as much: "the correspondence does not rely on the explicit form of the energy $E(\{h_j\},\{v_j\})$ and hence holds for any Boltzmann Machine."
- The two procedures choose $\lambda$ differently. Kadanoff minimizes a free-energy difference. The RBM minimizes a KL divergence. "Thus, the two approaches employ distinct variational approximation schemes for coarse graining."
- The setting is unsupervised, layer-wise training of stacked RBMs on binary data. "Here we are concerned solely with the unsupervised aspect of training DNNs". In a supervised setting "relevant and irrelevant are ultimately determined by the problem at hand".
- Nothing in the mapping requires the hidden units to be fewer, to be local blocks, or to live at a larger scale. The RG overview takes $M<N$ hidden spins, but the RBM section notes that "dimensional expansions are common". There is no rescaling step and no statement about fixed points or relevant operators of a trained network. [I]

**The examples.** [P]

- One-dimensional Ising model. The decimation recursion $\tanh J^{(n+1)} = \tanh^2 J^{(n)}$ is realized by an architecture built by hand, not learned. The authors note its "important shortcoming": "it contains no information about half of the visible spins".
- Two-dimensional Ising model at $J=0.408$, just above the critical temperature. A 1600–400–100–25 stack trained by contrastive divergence with an L1 penalty. Receptive fields come out local and grow with depth. "Surprisingly, this local block spin structure emerges from the training process, suggesting the DNN is self-organizing to implement block spin renormalization." No convolutional structure was built in. No RG quantity (a flow of couplings, an exponent) is extracted from the trained network.

**Their own hedges.** [P] The abstract ends: "Our results suggests [sic] that deep learning algorithms may be employing a generalized RG-like scheme to learn relevant features from data." The discussion names an obstacle: "RG is commonly applied to physical systems with many symmetries. This is in contrast to deep learning which is often applied to data with limited structure."

**Assessment.** [I] The exact part is true and weak. It says that marginalizing the visible layer of a latent-variable model is an RG step in Kadanoff's generalized sense, where any stochastic map to new variables counts. Erdmenger, Grosvenor and Jefferson put it this way: "this is merely a structural analogy that holds for any (Bayesian) hierarchical model (including deep or stacked RBMs…)" (§3.2). [P] That is the content of DEMON:94: a Markov chain in depth. The strong part, that trained networks coarse-grain by scale, rests on one numerical example.

### 2.2 Lin and Tegmark, then Lin, Tegmark and Rolnick; the Schwab–Mehta comment

H. W. Lin, M. Tegmark and D. Rolnick, "Why does deep and cheap learning work so well?", J. Stat. Phys. 168 (2017) 1223–1247, [doi:10.1007/s10955-017-1836-5](https://doi.org/10.1007/s10955-017-1836-5) (Crossref), [arXiv:1608.08225](https://arxiv.org/abs/1608.08225). Read: the RG material of v1 (29 Aug 2016, Lin and Tegmark only) and of v4 (3 Aug 2017, with Rolnick), sections on sufficient statistics and renormalization, and the appendix of v1. The no-flattening theorems were not read.

D. J. Schwab and P. Mehta, "Comment on 'Why does deep and cheap learning work so well?'", [arXiv:1609.03541](https://arxiv.org/abs/1609.03541) (12 Sep 2016). Read in full.

**The version history matters.** [P]

- v1 and v2 (Aug and Sep 2016, two authors) contain an appendix, "Why matching partition functions do not imply matching probability distributions". The main text announces it: "we construct a counter-example to a recent claim [32] that a so-called 'exact' RG is equivalent to perfectly reconstructing the empirical probability distribution in an unsupervised problem."
- Schwab and Mehta replied within two weeks. "The central criticism in [2] to our work is that a coarse-graining transformation that preserves the free energy does not suffice to reconstruct the empirical (microscopic) probability distribution. … We entirely agree with this statement and never claimed otherwise." The counterexample violates the trace condition $\operatorname{Tr}_h e^{T(v,h)}=1$, which is what the mapping uses, so it "does not invalidate the mapping". They concede a typo: their eq. 8 "is not a biconditional. This typo possibly contributed to this misunderstanding".
- v3 (2 May 2017, Rolnick added) and v4 have no such appendix and no occurrence of "counterexample". The only appendix is on the polynomial no-flattening theorem. I found no statement of why it was removed. [I: the comment is the likely reason.]

**What the published version says.** [P, v4]

- "Although the connection between RG and machine learning has been studied or alluded to repeatedly [7, 33–36], there are significant misconceptions in the literature concerning the connection which we will now attempt to clear up." Reference 7 is MS.
- "Contrary to some claims in the literature, effective field theory and the renormalization group have little to do with the idea of unsupervised learning and pattern-finding. Instead, the standard renormalization procedures in statistical physics are essentially a feature extractor for supervised learning, where the features typically correspond to long-wavelength/macroscopic degrees of freedom. In other words, effective field theory only makes sense if we specify what features we are interested in."
- Their working definition of renormalization has three ingredients: random variables, a coarse-graining map $R$, "and a requirement that this operation leaves the Hamiltonian invariant except for parameter changes". The map must take a space of theories to itself so that it can be iterated. MS's mapping has no such requirement. [I]
- Their toy example gives the dictionary: parameters that survive block averaging "correspond to 'relevant operators' by physicists and 'signal' by machine-learners", the rest to "'irrelevant operators' by physicists and 'noise' by machine-learners".
- They frame RG as "a special case of approximate information distillation", in the setting of minimal sufficient statistics of a hierarchical generative process (their Theorem 2: the hierarchy "can be optimally reversed one step at a time").
- They leave the question open: "calling some procedure renormalization or not is ultimately a matter of semantics; what remains to be seen is whether or not semantics has teeth, namely, whether the intuition about fixed points of the renormalization group flow can provide concrete insight into machine learning algorithms."
- Footnote 7 allows one exception. MERA is an unsupervised variational method whose solution "has an interpretation as generating an RG flow". "This is only possible due to the extra mathematical structure in the problem (the specific tensor network found in MERA); a generic variational Ansatz does not give rise to any RG interpretation and vice versa."

**What the critique does and does not establish.** [I]

- It does not refute the mapping. The one direct refutation was withdrawn.
- It establishes that RG needs a specification of what to keep, and that in physics the specification is "long-wavelength". Relative to that target RG is supervised. This is the point T2 builds on.
- It does not show that unsupervised networks never coarse-grain by scale. It shows that nothing in an unsupervised objective makes them do so.

### 2.3 Koch-Janusz and Ringel 2018 and the work that followed

M. Koch-Janusz and Z. Ringel, "Mutual information, neural networks and the renormalization group", Nature Physics 14 (2018) 578–582, [doi:10.1038/s41567-018-0081-4](https://doi.org/10.1038/s41567-018-0081-4) (Crossref), [arXiv:1704.06279](https://arxiv.org/abs/1704.06279) (v2). Read: main text in full, and the supplementary section "Comparison with contrastive divergence trained RBMs". The rest of the supplement was skimmed.

**The construction.** [P] Take a block $V$ of the system and its environment $E$, separated by a buffer. Find hidden variables $H$, a stochastic function of $V$, that maximize the mutual information $I(H:E)$. Their definition of relevance:

> "Relevance" is understood here in the following way: the degrees of freedom RG captures govern the long distance behaviour of the theory, and therefore the experimentally measurable physical properties; they carry the most information about the system at large, as opposed to local fluctuations. We thus formally define the random variable H as a composite function of degrees of freedom in V maximizing the mutual information (MI) between H and the environment E.

The buffer is there because otherwise the mutual information "would take into account correlations of V with its immediate vicinity". The network that computes $P_\Lambda(H|V)$ is a single RBM-shaped layer. Iterating the procedure on its samples gives RG steps. Depth of a network plays no part: the scale variable is the block size, and a new network is trained at each step. [P for the procedure; I for the remark]

**Results.** [P] On the Ising model the network recovers Kadanoff's block spin and an RG flow of the effective temperature away from $T_c$. On the dimer model it finds the local electric fields, which are the known relevant variables. Added pairs of strongly coupled spins, a pronounced local pattern with no long-range role, receive vanishing weights.

**How close to the information bottleneck.** [P] The authors say it themselves: RSMI "offers a neural network implementation of a variant of the Information Bottleneck method". Finding $P_\Lambda(H|V)$ that maximizes the mutual information under constraints "has a formal solution", with the IB paper as the reference. Gordon et al. (below) make the relation exact: RSMI "contains no tradeoff β, but instead a fixed cardinality |H|. … RSMI is thus a β → ∞ limit of IB under the constraint of fixed |H|."

**How close to Still's relevant information.** [I] Neither KJR nor Kline and Palmer cites Still. Gordon et al. cite two of Still's IB papers (Still, Bialek and Bottou on geometric clustering; Still, "Information Bottleneck Approach to Predictive Inference", Entropy 16 (2014) 968–989) in their reference list [P\*], and not her thermodynamic papers. The kinship is through the bottleneck, and it is this dossier's inference. Still's $I_{\text{rel}}$ is $I[M,Y]$ for a variable $Y$ that work extraction can exploit. Still et al.'s 2012 $I_{\text{pred}}$ takes $Y$ to be the signal's future. RSMI takes $Y$ to be the spatially distant environment. All three are the relevant-information term of an IB with a different relevance variable. See §4.2.

**Their position on the dispute.** [P] From the supplement:

> Ref.[37] claims an "exact" mapping between the two, while Tegmark and Lin assert, to the contrary, that RG is entirely unrelated to unsupervised learning [12]. Our theoretical arguments, as well as explicit numerical results on dimer model disprove the very general claims of Ref. [37], however, we cannot entirely agree with Tegmark and Lin either. The crucial point is that a neural network is not specified without the cost function.

Main text: the RSMI filters for the dimer model "are orthogonal to those obtained using Kullback-Leibler (KL) divergence", and "this shows that standard RBMs minimizing the KL-divergence do not generally perform RG, thereby contradicting prior claims [37]." A contrastive-divergence RBM given few hidden units learns the irrelevant spin pairs: "we would discard all of the dimer model in the first step, ending up with a trivial system of decoupled spin pairs."

This is the strongest sceptical result against the Mehta–Schwab reading, and it comes from the authors who built the best positive case. [I]

**A detail that matters for §4.3.** [P] With two hidden units on the dimer model, "the two filters recognize $E_y$ and $E_x + E_y$ electrical fields, respectively". With four, "the remaining neurons extract linear superpositions $E_x + E_y$ or $E_x − E_y$ of the fields." The procedure finds the relevant subspace and returns it in a mixed basis.

**Follow-ups.**

- P. M. Lenggenhager, D. E. Gökmen, Z. Ringel, S. D. Huber and M. Koch-Janusz, "Optimal Renormalization Group Transformation from Information Theory", Phys. Rev. X 10 (2020) 011037, [doi:10.1103/PhysRevX.10.011037](https://doi.org/10.1103/PhysRevX.10.011037) (Crossref), arXiv:1809.09632. "We prove that a perfect RSMI coarse-graining does not increase the range of interactions in the renormalized Hamiltonian". [A] This gives the mutual-information criterion a physical justification: it keeps the coarse theory local.
- A. Gordon, A. Banerjee, M. Koch-Janusz and Z. Ringel, "Relevance in the Renormalization Group and in Information Theory", Phys. Rev. Lett. 126 (2021) 240601, [doi:10.1103/PhysRevLett.126.240601](https://doi.org/10.1103/PhysRevLett.126.240601) (Crossref), arXiv:2012.01447. Read: main text; supplement not read. This is the key paper for question 2. "We establish equivalence between the information-theoretic notion of relevance defined in the Information Bottleneck (IB) formalism of compression theory, and the field-theoretic relevance of the Renormalization Group. We show analytically that for statistical physical systems described by a field theory the 'relevant' degrees of freedom found using IB compression indeed correspond to operators with the lowest scaling dimensions." [P] The setting: a system on a cylinder described by a conformal field theory, the relevance variable $E$ beyond a buffer whose thickness is "formally taken to infinity", and the solution worked out analytically "around the first IB transition". The result: "the optimal IB encoder depends on V only via $r_v$, i.e. the matrix element of the most relevant operator in the sense of RG". [P] Numerics confirm it for the critical two-dimensional Ising model, where the feature extracted "is indeed the most relevant local operator, i.e. the magnetization". They add that "all IB transitions reflect successive breaking of permutation symmetry" of the labels of $H$. [P] The mechanism: the eigenvalues of the transfer matrix along the cylinder decay as $e^{-2\pi\Delta_i/L}$, so operators of lowest scaling dimension carry correlations furthest. [P for the formula; I for the gloss]
- A. G. Kline and S. E. Palmer, "Gaussian information bottleneck and the non-perturbative renormalization group", New J. Phys. 24 (2022) 033007, [doi:10.1088/1367-2630/ac395d](https://doi.org/10.1088/1367-2630/ac395d) (Crossref), arXiv:2107.13700. Read: abstract and introduction. For Gaussian statistics the IB has "a semigroup structure, in which successive transformations remain IB-optimal", and maps onto soft-cutoff non-perturbative RG. They state the general mismatch: "there is not an obvious equivalent of the IB relevance variable Y in RG." [P] Their conclusion runs from IB to RG: "IB can be used to impose a notion of 'large scale' structure, such as biological function, on an RG procedure." [A]

### 2.4 RBM flows toward criticality

- S. Iso, S. Shiba and S. Yokoo, "Scale-invariant feature extraction of neural network and renormalization group flow", Phys. Rev. E 97 (2018) 053304, [doi:10.1103/PhysRevE.97.053304](https://doi.org/10.1103/PhysRevE.97.053304) (Crossref), arXiv:1801.07172. Read: abstract, introduction, search hits in the results. An RBM trained on Ising configurations at temperatures from 0 to 6 "generates a flow along which the temperature approaches the critical value $T_c = 2.27$. This behavior is opposite to the typical RG flow of the Ising model." [P]
- S. S. Funai and D. Giataganas, "Thermodynamics and feature extraction by machine learning", Phys. Rev. Research 2 (2020) 033415, [doi:10.1103/PhysRevResearch.2.033415](https://doi.org/10.1103/PhysRevResearch.2.033415) (Crossref), arXiv:1810.08179. The flow approaches configurations of maximal specific heat. "Our results suggest an alternative explanation of how the machine identifies the physical phase transitions, by recognizing certain properties of the configuration like the maximization of the specific heat, instead of associating directly the recognition procedure with the RG flow and its fixed points." [A]
- E. de Mello Koch, R. de Mello Koch and L. Cheng, "Is Deep Learning a Renormalization Group Flow?", IEEE Access 8 (2020) 106487–106505, [doi:10.1109/ACCESS.2020.3000901](https://doi.org/10.1109/ACCESS.2020.3000901) (Crossref), arXiv:1906.05212. Read: abstract and conclusions. [P]
  - "The RBM flow appears to drive configurations towards the critical temperature. The RG would drive configurations to ever higher temperatures due to the fact that the temperature corresponds to a relevant perturbation. Another important difference between the RBM flow and RG is that the number of spins is a constant of the RBM flow, but decreases with the RG flow."
  - The RBM flow reproduces the scaling dimension of the spin and fails for the next primary operators. "We therefore conclude that the RBM flow and RG are distinct, but they do agree on the largest scale structure of the generated patterns."
  - On depth: correlators between visible and hidden units show the "bright spots" of block averaging. But in a stack of three RBMs "the temperature appears to flow when moving between the first and second layers of a deep network, but is fixed when moving between the second and third layers. … It questions the identification of layers of a deep network with steps in an RG flow."

**What the "flow" is.** [P: Iso et al., search hits in their section 2.3 and in their results; de Mello Koch et al., conclusions] The RBM flow is the iteration of reconstruction by one trained RBM: sample hidden from visible, visible from hidden, and repeat. It is a Markov chain on configurations of fixed size. It is not a flow through depth, and it does not coarse-grain. A chain of this kind converges to the model's stationary distribution, so the flow shows which ensemble the RBM has learned as typical. [I]

**Assessment.** [I] This item of the seed is evidence against identifying an RBM with an RG step, not for it. Its interest is the finding that a model trained on a mixture of temperatures settles near the scale-invariant point.

### 2.5 Diffusion models read as inverse RG

- J. Cotler and S. Rezchikov, "Renormalization group flow as optimal transport", Phys. Rev. D 108 (2023) 025003, [doi:10.1103/PhysRevD.108.025003](https://doi.org/10.1103/PhysRevD.108.025003) (Crossref), arXiv:2202.11737. "We establish that Polchinski's equation for exact renormalization group flow is equivalent to the optimal transport gradient flow of a field-theoretic relative entropy." A regularized relative entropy "is in fact an RG monotone". [A]
- J. Cotler and S. Rezchikov, "Renormalizing Diffusion Models", [arXiv:2308.12355](https://arxiv.org/abs/2308.12355) (v2, Sep 2023). Read: abstract and §1.2. "Nonperturbative renormalization group schemes in physics can naturally be written as diffusion processes in the space of fields." The models "learn the inverse process to an explicitly-specified renormalization group scheme". [A] The caveat is in §1.2: "the diffusion SDEs associated to renormalization group schemes have correlations between model variables, in contrast to the original SDEs used in the machine-learning community for image modeling." In the RG scheme (Carosso's) the drift is a discrete Laplacian that couples neighbouring sites, so "high-frequency fluctuations … will be turned to data-independent noise" first. In the standard scheme "each variable evolves according to its own decoupled SDE". They add a conjecture: "We suspect that various architectures of multiscale diffusion models correspond rigorously to implementations of various renormalization group schemes". [P] No journal version was checked.
- D. S. Berman and M. S. Klinger, "The Inverse of Exact Renormalization Group Flows as Statistical Inference", Entropy 26 (2024) 389, [doi:10.3390/e26050389](https://doi.org/10.3390/e26050389) (Crossref), arXiv:2212.11379. Bayesian updating written as a diffusion, matched to exact RG: "renormalization can be understood as the inverse of statistical inference." [A]
- D. S. Berman, M. S. Klinger and A. G. Stapleton, "Bayesian renormalization", Mach. Learn.: Sci. Technol. 4 (2023) 045011, [doi:10.1088/2632-2153/ad0102](https://doi.org/10.1088/2632-2153/ad0102) (Crossref), arXiv:2305.10491. Read: abstract, introduction, the start of §3. [P]
  - "The Fisher metric defines a correlation length that plays the role of an emergent RG scale". The scale is "a proxy for the maximum number of unique observations that can be made about a given system".
  - On standard diffusion: "naive diffusion lacks a very crucial feature which is at the core of a good renormalization group flow; namely a meaningful notion of scale. … naive diffusion removes information in an essentially unstructured way."
  - "Stiff and sloppy parameters are the data science answer to the idea of relevant and irrelevant operators."
  - "An RG universality class should correspond to the set of all models/theories which yield equivalent predictions below a threshold set by the amount of useful information that can be collected about the system in question."
- A. Sheshmani, Y.-Z. You, B. Buyukates, A. Ziashahabi and S. Avestimehr, "Renormalization group flow, optimal transport, and diffusion-based generative model", Phys. Rev. E 111 (2025) 015304, [doi:10.1103/PhysRevE.111.015304](https://doi.org/10.1103/PhysRevE.111.015304) (Crossref), arXiv:2402.17090. A diffusion model built "by reversing the momentum-space RG flow", with a scale-dependent noise schedule in Fourier space. [A]
- K. Masuki and Y. Ashida, "Generative diffusion model with inverse renormalization group flows", [arXiv:2501.09064](https://arxiv.org/abs/2501.09064) (Jan 2025). Standard diffusion models "overlook inherent multiscale structures in data". Their flow "progressively erases data information from fine-scale details to coarse-grained structures". [A] The same authors, "Renormalization Group Flow Matching for Scalable Local Generative Modeling", [arXiv:2608.23696](https://arxiv.org/abs/2608.23696) (Aug 2026): an exact RG flow as the probability path in flow matching, with a proof that the flow "can be accurately approximated by local velocity fields" over a range that grows as $\ln L$. [A]
- T. Marchand, M. Ozawa, G. Biroli and S. Mallat, "Wavelet Conditional Renormalization Group", arXiv:2207.04941, published as "Multiscale Data-Driven Energy Estimation and Generation", Phys. Rev. X 13 (2023) 041038, [doi:10.1103/PhysRevX.13.041038](https://doi.org/10.1103/PhysRevX.13.041038) (Crossref). The method "proceeds scale by scale, estimating models for the conditional probabilities of 'fast degrees of freedom' conditioned by coarse-grained fields", in an orthogonal wavelet basis, and samples "by going from coarse to fine scales". [A] The discussion relates the scheme to U-Nets and says "it may be a conditional RG which is calculated in many deep neural networks." [P\*]
- F. Guth, S. Coste, V. De Bortoli and S. Mallat, "Wavelet Score-Based Generative Modeling", [arXiv:2208.05003](https://arxiv.org/abs/2208.05003) (NeurIPS 2022 [U for the venue]). Factorizing "into a product of conditional probabilities of wavelet coefficients across scales" removes the ill-conditioning of the score. [A]
- Z. Kadkhodaie, F. Guth, S. Mallat and E. P. Simoncelli, "Learning multi-scale local conditional probability models of images", ICLR 2023, [arXiv:2303.02984](https://arxiv.org/abs/2303.02984). Score estimation "can be reduced to low-dimensional Markov conditional models across scales". [A]
- A. Sclocchi, A. Favero and M. Wyart, "A phase transition in diffusion models reveals the hierarchical nature of data", PNAS 122 (2025) e2408799121, [doi:10.1073/pnas.2408799121](https://doi.org/10.1073/pnas.2408799121) (Crossref), arXiv:2402.16991. In a hierarchical model of data, reversing from noise level $t$ shows a transition "where the probability of reconstructing high-level features, like the class of an image, suddenly drops", while low-level features evolve smoothly. "Our analysis characterizes the relationship between time and scale in diffusion models". [A] The paper does not use RG language beyond citing Marchand et al. [P\*]
- F. Falck et al., "A Fourier Space Perspective on Diffusion Models", [arXiv:2505.11278](https://arxiv.org/abs/2505.11278) (May 2025). Under the standard forward process, data with decaying Fourier spectra have "high-frequency components being corrupted faster and earlier", and "the reverse process then generates low-frequency information before high-frequency details." A forward process "which corrupts all frequencies at the same rate, removing the typical frequency hierarchy during generation" performs "on par with DDPM on standard imaging benchmarks". [A] The coarse-to-fine reading goes back to S. Dieleman's blog post "Diffusion is spectral autoregression" (Sep 2024). [S: Falck et al. via a search summary; the post was not opened]

**Assessment.** [I]

- The exact statement is about equations. Exact RG flows are diffusions on the space of field configurations, so a diffusion model can be trained to invert a chosen RG scheme. This is a design, like the architectures of §3.3.
- A standard diffusion model adds independent noise to every coordinate. It is not a scale-ordered RG scheme. It becomes scale-ordered in effect because natural data have decaying spectra: a mode is lost when the noise passes its amplitude. The scale variable is then the noise level, read against the data's spectrum.
- Falck et al. show the ordering is not needed for sample quality.
- In every one of these readings the coarse-graining variable is noise level or sampler time. The depth of the denoising network is not in the correspondence at all.

---

## 3. Since 2018: the other threads

### 3.1 The effective theory of deep networks

D. A. Roberts, S. Yaida and B. Hanin, *The Principles of Deep Learning Theory*, Cambridge University Press 2022, [doi:10.1017/9781009023405](https://doi.org/10.1017/9781009023405) (Crossref), [arXiv:2106.10165](https://arxiv.org/abs/2106.10165) (v2). Read: the chapter 4 introduction, §4.6 "RG Flow and RG Flow", the start of §5.3 on universality classes, the summary at the head of §5.4. [P]

- The object is an ensemble of multilayer perceptrons at random initialization, at large but finite width $n$. Marginalizing over the preactivations of one layer gives recursions for the couplings of the next layer's distribution: the kernel and, at order $1/n$, a four-point vertex.
- "Renormalization marginalizes over the microscopic degrees of freedom in the system to yield an effective coarse-grained description at long distances. This is analogous to the way we recursively marginalize over preactivations in previous layers … Given the complete parallel, we will call our flow representation group (RG) flow."
- "Note to physicists: the flow in networks from input to output is a flow from the ultraviolet to the infrared."
- "In the language of RG flow, couplings that grow with the flow are called relevant and those that shrink are called irrelevant." The finding: "finite-width corrections are relevant under representation group flow and … deeper networks deviate more and more from the simple infinite-width limit." The controlling parameter is the depth-to-width ratio $L/n$.
- Universality classes are classes of activation functions: "Activation functions that form a universality class will have an identical effective description after flowing through many layers".
- A footnote apologizes for the name: the flow "is technically a semigroup".

Assessment. [I] This is the one account in which depth is the flow parameter and the RG vocabulary has theorems behind it: recursions, fixed points (criticality of the initialization), relevant couplings, universality classes. What flows is the distribution over an ensemble of networks for fixed inputs. There, coarse-grained means marginalized over earlier layers. No scale in the data is involved, and nothing is said about what a trained network keeps of its input. The authors call the relation a "parallel" and give their flow its own name.

Later chapters extend the recursions to the neural tangent kernel and to training (chapter titles seen in the contents, not read).

### 3.2 Neural-network field theory and Wilsonian RG

- J. Halverson, A. Maiti and K. Stoner, "Neural networks and quantum field theory", Mach. Learn.: Sci. Technol. 2 (2021) 035002, [doi:10.1088/2632-2153/abeca3](https://doi.org/10.1088/2632-2153/abeca3) (Crossref), arXiv:2008.08601. The distribution over functions computed by random networks is treated as a field theory, Gaussian at infinite width. [C; U for the description]
- H. Erbin, V. Lahoche and D. Ousmane Samary, "Non-perturbative renormalization for the neural network-QFT correspondence", Mach. Learn.: Sci. Technol. 3 (2022) 015027, [doi:10.1088/2632-2153/ac4f69](https://doi.org/10.1088/2632-2153/ac4f69) (Crossref), arXiv:2108.01403. [C]
- K. T. Grosvenor and R. Jefferson, "The edge of chaos: quantum field theory and deep neural networks", [arXiv:2109.13247](https://arxiv.org/abs/2109.13247). Loop corrections "in the ratio of depth T to width N", with an analogy to the O(N) vector model. [A]
- I. Banta, T. Cai, N. Craig and Z. Zhang, "Structures of Neural Network Effective Theories", [arXiv:2305.02334](https://arxiv.org/abs/2305.02334). A diagrammatic version of the PDLT calculation at initialization. [A]
- J. Erdmenger, K. T. Grosvenor and R. Jefferson, "Towards quantifying information flows: relative entropy in deep neural networks and the renormalization group", SciPost Phys. 12 (2022) 041, [doi:10.21468/SciPostPhys.12.1.041](https://doi.org/10.21468/SciPostPhys.12.1.041) (Crossref), arXiv:2107.06898. Read: abstract and introduction. They compute the KL divergence under decimation of the Ising model and as a function of depth in a random feedforward network, and find "qualitatively identical behavior characterized by the monotonic increase to a parameter-dependent asymptotic value". They also find that "the relative entropy appears insensitive to the phase structure of either system." Their caveat is the clearest statement of what the layer analogy does not show: "Contrary to some suggestions in the literature, this formal analogy with RG does not suffice to explain how deep neural networks learn. During the learning process, the couplings in the Hamiltonian are dynamically updated, whereas these are fixed under RG". [P]
- Q. Li and H. Sompolinsky, "Statistical Mechanics of Deep Linear Neural Networks: The Backpropagating Kernel Renormalization", Phys. Rev. X 11 (2021) 031059, [doi:10.1103/PhysRevX.11.031059](https://doi.org/10.1103/PhysRevX.11.031059) (Crossref), arXiv:2012.04030. Weights are integrated out "layer-by-layer starting from the network output layer and progressing backward". [A] Here "renormalization" means that each integration rescales a kernel. Depth is the variable, the direction is output to input, and the object is the posterior over weights after training.
- J. N. Howard, R. Jefferson, A. Maiti and Z. Ringel, "Wilsonian Renormalization of Neural Network Gaussian Processes", [arXiv:2405.06008](https://arxiv.org/abs/2405.06008) (v3, May 2025). Read: abstract and introduction. "We systematically integrate out the unlearnable modes of the GP kernel, thereby obtaining an RG flow of the GP in which the data sets the IR scale." The approach "goes beyond structural analogies between RG and neural networks by providing a natural connection between RG flow and learnable vs. unlearnable modes." Their introduction is a compact map of the field. It sorts earlier work by what is taken as the scale, and concludes: "the notion of scale and the relation to actual DNN priors remains quite varied across these works." [P] No journal version was checked.
- G. Peraza Coppola, M. Helias and Z. Ringel, "Renormalization group for deep neural networks: Universality of learning and scaling laws", [arXiv:2510.25553](https://arxiv.org/abs/2510.25553) (v2, Jan 2026). Read: abstract and introduction. "Unlike in physics, we lack a precise, let alone a canonical, notion of what defines 'scale' in data or models, and how coarse-graining should be implemented." They take the low eigenmodes of the kernel as the high-energy degrees of freedom, add a rescaling step, and classify perturbations as relevant or irrelevant. "The concept of scaling intervals naturally replaces that of scaling dimensions." They find "a form of universality at large data limits, governed by a Gaussian Process–like UV fixed point", and derive corrections to neural scaling laws. [P]
- Z. Ringel, N. Rubin, E. Mor, M. Helias and I. Seroussi, "Applications of Statistical Field Theory in Deep Learning", [arXiv:2502.18553](https://arxiv.org/abs/2502.18553) (v3, Apr 2025). A book-length introduction. Only the contents were seen. [C]

Assessment. [I] In the two papers with predictions (Howard et al., Coppola et al.) the coarse-graining variable is the index of a kernel eigenmode, and the scale is set by the amount of data. Depth is a hyperparameter of the kernel. These are RG treatments of learning curves, not of the forward pass.

### 3.3 Architectures built as a renormalization group

- C. Bény, "Deep learning and the renormalization group", [arXiv:1301.3124](https://arxiv.org/abs/1301.3124) (2013). Read: abstract and introduction. It predates MS. Bény compares "the ideas behind the RG on the one hand and deep machine learning on the other, where depth and scale play a similar role", and converts the multiscale entanglement renormalization ansatz (MERA) into a learning algorithm. [P]
- S.-H. Li and L. Wang, "Neural Network Renormalization Group", Phys. Rev. Lett. 121 (2018) 260601, [doi:10.1103/PhysRevLett.121.260601](https://doi.org/10.1103/PhysRevLett.121.260601) (Crossref), arXiv:1802.02840. A reversible generative model with hierarchical architecture. "The neural network directly maps independent Gaussian noises to physical configurations following the inverse RG flow." [A]
- The wavelet-conditional models and RG diffusion models of §2.5.

In these, a level of the hierarchy is a scale because the architecture was designed so. They show that RG can be implemented by networks. They do not show that networks trained without such a design implement it. LTR's footnote 7 says the same of MERA (§2.2). [I]

### 3.4 Information geometry: sloppy models

- B. B. Machta, R. Chachra, M. K. Transtrum and J. P. Sethna, "Parameter Space Compression Underlies Emergent Theories and Predictive Models", Science 342 (2013) 604–607, [doi:10.1126/science.1238723](https://doi.org/10.1126/science.1238723) (Crossref), arXiv:1303.6738. Microscopic details "are compressed into just a few governing parameters", through "a hierarchy of parameter importance quantified by the eigenvalues of the Fisher Information Matrix". "The emergence of effective continuum and universal theories in physics is due to the same parameter space hierarchy that underlies predictive modeling in other areas of science." [A]
- A. Raju, B. B. Machta and J. P. Sethna, "Information loss under coarse graining: A geometric approach", Phys. Rev. E 98 (2018) 052112, [doi:10.1103/PhysRevE.98.052112](https://doi.org/10.1103/PhysRevE.98.052112) (Crossref), arXiv:1710.05787. "Information about relevant parameters is preserved, with distances along relevant directions maintained under flow. By contrast, irrelevant parameters become less distinguishable under the flow, with distances along irrelevant directions contracting according to renormalization group exponents." [A]

These supply a third notion of relevance, in parameter space: a direction is relevant when observations at the coarse scale can distinguish models along it. Berman et al. build on it (§2.5). It is the notion closest to WDAT's admissibility clause (§4.3). [I]

### 3.5 Power-law spectra and scale invariance

- C. Stringer, M. Pachitariu, N. Steinmetz, M. Carandini and K. D. Harris, "High-dimensional geometry of population responses in visual cortex", Nature 571 (2019) 361–365, [doi:10.1038/s41586-019-1346-5](https://doi.org/10.1038/s41586-019-1346-5) (Crossref). Abstract only, through Europe PMC. In mouse visual cortex "the nth principal component variance scaled as 1/n. This scaling was not inherited from the power law spectrum of natural images, because it persisted after stimulus whitening. We proved mathematically that if the variance spectrum was to decay more slowly then the population code could not be smooth". "The theory also predicts larger power-law exponents for lower-dimensional stimulus ensembles". [A] Their explanation is a smoothness constraint. It does not appeal to criticality or to an RG fixed point. [A for the first sentence; I for the second, which rests on the abstract only]
- D. A. Pospisil and J. W. Pillow, "Revisiting the high-dimensional geometry of population responses in the visual cortex", PNAS 122 (2025) e2506535122, [doi:10.1073/pnas.2506535122](https://doi.org/10.1073/pnas.2506535122) (Crossref). Read: abstract and passages of the full text through Europe PMC. Stringer et al.'s estimator is biased. Reanalysis of the same data shows that "the signal eigenspectrum in mouse V1 is not consistent with a power law. Rather, it is well described by a broken power law", and the tail "is not at the critical limit of α = 1, but decays significantly faster". "Overall, our approach overturns prior results". [P]
- J. Nassar, P. A. Sokol, S. Chung, K. D. Harris and I. M. Park, "On 1/n neural representation and robustness", NeurIPS 2020 [U for the venue], [arXiv:2012.04729](https://arxiv.org/abs/2012.04729). Imposing a 1/n spectrum on artificial networks "makes them more robust to adversarial attacks". [A]
- A. Ghosh, A. K. Mondal, K. K. Agrawal and B. Richards, "Investigating Power laws in Deep Representation Learning", [arXiv:2202.05808](https://arxiv.org/abs/2202.05808). Across objectives and architectures, "proximity of α to 1, is strongly correlated to the downstream generalization performance." [A]
- S. Bradde and W. Bialek, "PCA Meets RG", J. Stat. Phys. 167 (2017) 462–475, [doi:10.1007/s10955-017-1770-6](https://doi.org/10.1007/s10955-017-1770-6) (Crossref), arXiv:1610.09733. When a covariance spectrum is nearly continuous, varying the cutoff on principal components "is analogous to the momentum shell renormalization group", and "we can define relevant and irrelevant operators, where the role of dimensionality is played by properties of the eigenvalue density." [A]
- L. Meshulam, J. L. Gauthier, C. D. Brody, D. W. Tank and W. Bialek, "Coarse Graining, Fixed Points, and Scaling in a Large Population of Neurons", Phys. Rev. Lett. 123 (2019) 178103, [doi:10.1103/PhysRevLett.123.178103](https://doi.org/10.1103/PhysRevLett.123.178103) (Crossref), arXiv:1809.08461. Coarse-graining hippocampal activity by correlation: "the collective behavior of the network is described by a non-trivial fixed point." [A]
- Two replies to Meshulam et al.:
  - G. Nicoletti, S. Suweis and A. Maritan, "Scaling and criticality in a phenomenological renormalization group", Phys. Rev. Research 2 (2020) 023144, [doi:10.1103/PhysRevResearch.2.023144](https://doi.org/10.1103/PhysRevResearch.2.023144) (Crossref), arXiv:2001.04353 (under a different title). In the contact process "some scaling features persist in the super-critical system up to a distance of 10% from $λ_c$." [A]
  - M. C. Morrell, A. J. Sederberg and I. Nemenman, "Latent Dynamical Variables Produce Signatures of Spatiotemporal Criticality in Large Biological Systems", Phys. Rev. Lett. 126 (2021) 118302, [doi:10.1103/PhysRevLett.126.118302](https://doi.org/10.1103/PhysRevLett.126.118302) (Crossref), arXiv:2008.04435. Conditionally independent neurons coupled to a few slow latent fields reproduce "the experimentally-observed scalings, suggesting that they may arise from coupling the neural population activity to latent dynamic stimuli." [A]
- A. Nakamuta and J. Teramae, "Learning reshapes power-law anisotropy in internal representations", [arXiv:2608.15239](https://arxiv.org/abs/2608.15239) (v2, Oct 2026). An exactly solved two-layer linear network: in the feature-learning regime the local exponent of the representation spectrum "evolves nonmonotonically over the course of training", and in the lazy regime it stays put. The spectra arise from "the dynamic interaction between input statistics and task structure". [A]
- C. H. Martin, "A Spectral Renormalization-Group View of Learning", [arXiv:2611.00422](https://arxiv.org/abs/2611.00422) (v2, 5 Nov 2026). Heavy-tailed weight spectra with exponent near 2, read as "the proposed Wilsonian marginal condition". One author, from a consultancy, extending his earlier theories. [A] Treat as a proposal.

Assessment. [I] A power-law spectrum does not by itself show scale invariance in the RG sense. The best-known case has a non-critical explanation from its own authors and is now disputed as a measurement. The neural "fixed point" findings have latent-variable explanations. In networks, the 2026 solvable model derives the exponents from input and task statistics. The thread supports a caution, not a thesis.

### 3.6 Interpretability

- L. Greenspan, D. Berman, A. Brill, R. Jefferson, A. Kolchinsky, J. Lin, A. Mack, A. Maiti, F. E. Rosas, A. Stapleton, L. Teixeira and D. Vaintrob, "Towards Worst-Case Guarantees with Scale-Aware Interpretability", [arXiv:2602.05184](https://arxiv.org/abs/2602.05184) (5 Feb 2026). Read: abstract, introduction, §2.2.2, the passage on relevance in §3, §3.3.2 on universality, the opening of §4.2. An agenda paper, with no results. Its authors include those of Bayesian renormalization, of the Gaussian-process RG, and of the closure paper WDAT cites (Rosas). [P]
  - "Our goal is not to claim that modern NNs are renormalisable in a strict field-theoretic sense, but that renormalisation suggests concrete questions and failure modes for interpretability methods."
  - Two kinds of renormalization are distinguished. Implicit: what the network does. Explicit: what an analysis tool does. Sparse autoencoders are the example of the second. "Increasing the hidden dimension in SAEs often yields finer-grained semantic features—a coarse 'scientist' feature splits into Einstein, Turing, Goeppert-Mayer. This resembles RG flows where previously degenerate observables separate at finer resolution".
  - On scale: language models "are not explicitly trained to coarse-grain over the data scale", and there are "multiple model-natural scales".
  - "Relevance is not an absolute notion. It is defined relative to the scale at which we observe or intervene on the system".
  - On universality: "If it is shown to hold, a universality-like property could guarantee that effective features and their relevance order should not change wildly under small changes in data, initialization, or architecture, for a fixed model family. … However, there is no fundamental reason a NN theory space must have this fixed point structure".
  - Data-space coarse-grainings are to be judged by "the closure they afford at each scale (e.g., statistical, informational, causal, computational)".
  - The paper cites Paulo and Belrose 2025 for the fact that sparse autoencoders "trained on the same data learn different features". [S: Greenspan et al.; the cited paper was not opened]
  - It grew out of L. Greenspan's "Renormalization Roadmap" (LessWrong, March 2025). [S: search summary; not opened]
- P. Haggi-Mani and I. Rish, "Rank Collapse, Fixed Points, and the Renormalization Group Structure of MLP Residual Networks", [arXiv:2606.10324](https://arxiv.org/abs/2606.10324) (9 Jun 2026). Read: abstract, introduction, conclusion, limitations. A six-layer residual MLP of width 64 trained on masked prediction over synthetic Markov chains. [P]
  - Earlier treatments of the depth analogy "remain qualitative and metaphorical".
  - Effective rank falls with depth for chains of short correlation length and not for long ones.
  - Kernel drift between layers is "concentrated at one or two specific layer transitions, with the remainder of the network operating near a fixed point. This discrete-transition structure challenges a naive uniform-cascade reading of depth-as-scale".
  - "The MLP residual stack does not implement an RG flow, but rather its outcome".
  - Limitations stated: tiny networks, a confound in input rank, no scaling exponents yet.
- The same authors, "Relevant and Irrelevant: A Renormalization Group Analysis of Transformer Attention", [arXiv:2607.15449](https://arxiv.org/abs/2607.15449) (16 Jul 2026). Read: abstract and the passage on universality. Attention is treated as a perturbation of the MLP fixed point, relevant for long-correlation data and irrelevant for short. "The relevance of attention is not a property of the architecture but of the spectral structure of the data-generating process". And a distinction worth keeping: "different inputs converging to the same x̃\* is a statement about stability, not universality. Universality in the RG sense would require different trained networks — with different weights, training data, or hyperparameters — to share the same fixed-point structure … That is a much stronger claim, and one we do not make here." [P]
- H. Rajpal and D. Goodman, "Invariance before structure: two modes of emergent compression in representation learning", [arXiv:2611.07952](https://arxiv.org/abs/2611.07952) (5 Nov 2026). Distinguishes "state-space compression, where a learned representation gains predictive power over its own future beyond what the network's units can predict individually, and parameter-space compression, where networks with different micro-level parameters converge to the same representation." In a reservoir with a trained bottleneck the second appears first. [A] The two modes correspond to WDAT's closure and admissibility. [I]
- M. Huh, B. Cheung, T. Wang and P. Isola, "The Platonic Representation Hypothesis", [arXiv:2405.07987](https://arxiv.org/abs/2405.07987). Networks "measure distance between datapoints in a more and more alike way" as they grow. [A] What converges is a kernel, which is unchanged by rotating the representation. [I]
- Not opened, reported by others: M. F. Martin's 2023 post "The Transformer as Renormalization Group Flow" [S: Haggi-Mani and Rish]; F. Gong and Z. Xia, "Interpreting Deep Learning by Establishing a Rigorous Corresponding Relationship with Renormalization Group", [arXiv:2212.00005](https://arxiv.org/abs/2212.00005), which claims for the one-dimensional Ising model that "the training process of neural network is equivalent to RG" [A]; G. Le Pera and C. Nordio, [arXiv:2607.10770](https://arxiv.org/abs/2607.10770) (Jul 2026), a "Wilsonian depth RG flow" on a learning metric, by two independent researchers [A, speculative].

No paper found connects RG relevance to the identifiability of a neuron basis, or to causal abstraction with a constraint on the map. Greenspan et al. come nearest, and they pose the question without answering it. [I, from the searches of Appendix A, which were not exhaustive]

### 3.7 Tishby and the information-bottleneck account of depth

N. Tishby and N. Zaslavsky, "Deep Learning and the Information Bottleneck Principle", [arXiv:1503.02406](https://arxiv.org/abs/1503.02406) (2015). Read: introduction and search hits. They open from MS: "An important insight provided by that paper is that features along the layers become more and more statistically decoupled as the layers gets [sic] closer to the RG fixed point." They then recast the goal of a deep network as an IB trade-off, with layers near the "bifurcation" points of the IB curve, which are "phase transitions between different topological representations". [P] MS make no claim about a fixed point of a trained network, so the "insight" is Tishby and Zaslavsky's gloss. [I]

A. M. Saxe et al., "On the information bottleneck theory of deep learning", J. Stat. Mech. (2019) 124020, [doi:10.1088/1742-5468/ab3985](https://doi.org/10.1088/1742-5468/ab3985) (Crossref). [C] The standard critique of the compression-phase claims. [U: not read in this pass] DEMON:148 already carries the needed caution from Kawaguchi et al.: compressing is "one way to generalize, not the only one and not a necessary one".

S. Still, J. P. Crutchfield and C. J. Ellison, "Optimal causal inference: Estimating stored information and approximating causal architecture", Chaos 20 (2010) 037111, [doi:10.1063/1.3489885](https://doi.org/10.1063/1.3489885) (Crossref), arXiv:0708.1580. A bottleneck whose relevance variable is the future: "in the limit in which a model complexity constraint is relaxed, filtering finds the exact causal architecture of a stochastic dynamical system, known as the causal-state partition." Abrupt changes along the trade-off "capture distinct scales of structural organization". [A] This connects the bottleneck to the Shalizi–Moore macrostates of DEMON:172.

### 3.8 The sceptical positions, collected

Strongest first. [I for the ordering]

1. **A network is not specified without its cost function** (KJR). A KL-trained RBM on the dimer model keeps what is locally conspicuous and discards what is relevant at long distance. Demonstrated numerically.
2. **The exact mapping holds for any hierarchical latent-variable model** (Erdmenger et al.; MS's own remark that it "holds for any Boltzmann Machine"). So it cannot explain anything specific to deep learning.
3. **RG needs a target, and the target is supplied from outside** (LTR). Unsupervised learning has none of the right kind.
4. **Layers do not behave as RG steps when measured** (de Mello Koch et al.: the temperature stops flowing after the second layer; Haggi-Mani and Rish: drift at one or two transitions; Erdmenger et al.: relative entropy blind to phase structure).
5. **There is no canonical scale** (Howard et al.; Coppola et al.; Greenspan et al.). Each treatment picks its own.
6. **RG fixes couplings and learning moves them** (Erdmenger et al.).
7. **Apparent scale invariance has cheaper explanations** (Pospisil and Pillow; Morrell et al.; Nicoletti et al.; Stringer et al.'s own smoothness account).
8. **Data have "limited structure"** (MS's own caveat): no symmetry guarantees fixed points or universality in a learning problem.

---

## 4. The five questions

### 4.1 In which senses is depth an RG flow?

**Exact, and nearly empty.** For a stack of stochastic layers, passing from one layer to the next is a marginalization, and MS show that any such marginalization can be written as a Kadanoff variational RG step (§2.1). The statement holds for every hierarchical latent-variable model. Its content is the Markov property and data processing, which DEMON:94 already states. [I, on P]

**A theorem, for ensembles.** For random networks at large finite width, the statistics of preactivations obey recursions in depth with fixed points, relevant couplings and universality classes of activation functions (PDLT, §3.1). Depth is the flow parameter and $L/n$ the coupling. The flow describes an ensemble at initialization. It involves no scale in the data. [P]

**By construction.** In MERA-derived models, NeuralRG, wavelet-conditional models and RG diffusion, a level of the hierarchy is a scale because the designer made it one (§3.3, §2.5). [A, P]

**An analogy with mixed evidence.** In networks trained without such a design, depth sometimes tracks scale and often does not. For: block-like receptive fields that grow with depth in MS's Ising example, and "bright spots" in de Mello Koch et al. Against: KJR's dimer result, the stalled temperature flow in de Mello Koch et al., the one or two sharp transitions in Haggi-Mani and Rish. [P]

**Not at all.** The RBM flow toward criticality is an iteration of sampling, not depth (§2.4). In diffusion models the flow parameter is noise level, not the depth of the denoiser (§2.5). In the Gaussian-process RG it is the index of a kernel mode (§3.2). [P]

What is missing from the exact sense, compared with RG as physicists use it. [I]

1. *A space of theories mapped to itself.* RG iterates one map on one space, so it has fixed points (LTR's third ingredient). Successive layers of a network are different maps between different spaces.
2. *Rescaling.* After coarse-graining, RG rescales so that theories at different scales can be compared. Only Coppola et al. add this step for networks, and they note that earlier schemes "do not include a rescaling step".
3. *A criterion for what is kept.* The trace condition says the coarse description loses nothing about the free energy. It does not say which variables to keep. Physics supplies "long-distance". KJR supply mutual information with the far environment. A KL-trained RBM supplies neither.

**The coarse-graining variable, by account.**

| Account | Variable that plays "scale" | What flows | Depth's role |
|---|---|---|---|
| MS 2014 | layer index of stacked RBMs | Hamiltonian of the hidden marginal | is the variable, by definition |
| PDLT | layer index, with $L/n$ | couplings of the preactivation distribution over an ensemble | is the variable |
| Li and Sompolinsky | layer index, output to input | kernel in the weight posterior | is the variable |
| Iso et al.; Funai and Giataganas | iterations of reconstruction by one RBM | sampled configurations | none |
| KJR; Gordon et al. | block size in real space | couplings of the coarse system | none: one layer per step, retrained |
| Wavelet-conditional models; NeuralRG | wavelet scale, level of a designed hierarchy | conditional distributions | equals scale by design |
| RG diffusion; standard diffusion read spectrally | noise level, sampler time | the data distribution | none: one denoiser at all levels |
| Sclocchi et al. | noise level, against levels of a data hierarchy | which features survive | none |
| Howard et al.; Coppola et al. | kernel eigenmode index, set by data amount | ridge parameter, couplings of the output distribution | a hyperparameter |
| Bayesian renormalization; sloppy models | Fisher-information scale, number of observations | the model in parameter space | none |
| Bradde and Bialek | rank cutoff in PCA | distribution of retained components | none |
| Greenspan et al., "explicit" | dictionary size of a sparse autoencoder | the analyst's feature set | none |
| Training time | no developed account found | — | — |

Training time has no developed account. Erdmenger et al. name the obstacle: training changes the couplings that RG holds fixed. Gong and Xia's claim was not read beyond its abstract. [I]

### 4.2 What "relevant" means in each account

| Account | "Relevant" means | Relative to | Same as IB relevance? |
|---|---|---|---|
| RG proper | a perturbation of a fixed point that grows under coarse-graining and rescaling | a fixed point and a notion of scale | a special case, under conditions (Gordon et al.) |
| MS | used loosely for "features worth learning" | not defined | no notion to compare |
| LTR | signal for a stated prediction target; what a sufficient statistic keeps | the target | yes: the IB at full retention is a minimal sufficient statistic [I] |
| KJR | carries mutual information with the distant environment | the far side of a buffer | yes, by the authors' statement; the fixed-cardinality limit of IB |
| Gordon et al. | the operators of lowest scaling dimension, which the IB encoder selects | a conformal field theory, far environment, strong compression | proven equal in that setting |
| PDLT | a coupling that grows with depth, in practice the non-Gaussianity at finite width | depth, ensemble of initializations | no: no relevance variable, no task, no data scale |
| Howard et al.; Coppola et al. | a perturbation that grows as unlearnable modes are integrated out | kernel spectrum and data amount | no, though "learnable" plays a similar part |
| Sloppy models; Bayesian renormalization | a stiff direction of the Fisher metric, one that available observations can resolve | the observations available | close in spirit: what the data can tell apart |
| Tishby; Kawaguchi et al. | information about the label | the label | is the IB |
| Still et al. 2012; Still 2020 | information about the signal's future; about what work extraction can use | the future; the work variable | is the IB, per DEMON-M §10.3 |
| Still, Crutchfield and Ellison 2010 | information about the future, with causal states in the limit | the future | is the IB |

**Answer.** [I, resting on Gordon et al., KJR, Kline and Palmer, LTR]

- RG relevance and IB relevance are different kinds of thing. RG relevance is dynamical: a property of how an operator's coupling behaves under a flow near a fixed point. IB relevance is informational: what a variable tells about a chosen second variable $Y$.
- They coincide when $Y$ is the spatially distant part of the same system and the system is a local field theory near criticality. Gordon et al. prove this in a limit. The bridge is the transfer matrix: operators of lowest scaling dimension have the slowest-decaying correlations, so they carry the most information across a distance.
- In general they do not coincide. Kline and Palmer: "there is not an obvious equivalent of the IB relevance variable Y in RG." With $Y$ a label there is no scale, no fixed point and no scaling dimension.
- So RG relevance is one member of a family: the bottleneck with the relevance variable set to "far away". The site already has three other members: the label (Kawaguchi), the future (Still 2012; Shalizi and Moore) and usable work (Still 2020).
- The Markov-chain reading of DEMON:94 fits here. A transfer matrix is a Markov kernel in distance. What survives many steps of any Markov kernel are its slow modes. Haggi-Mani and Rish test this with Markov-chain data and report that the transformer "selectively preserves slow Markov modes" when correlations are long. [P for the quotation; I for the link]

### 4.3 Does the RG view say which features or directions are real?

**On the basis test case: no, and it says so instructively.** [I, on P]

- *Information-theoretic relevance is blind to basis.* Mutual information with the environment does not change when $H$ is reparametrized invertibly. KJR's dimer result shows the consequence. The relevant variables are the two electric-field components, and the trained units came out as $E_y$ and $E_x+E_y$, then $E_x+E_y$ and $E_x-E_y$ (§2.3). The procedure finds the relevant subspace and leaves the basis free. This is a published instance, in the RG setting, of the situation in Zhou and Klindt's Theorem 4.1 (INTERP:522): the right representation up to a linear map.
- *RG proper does single out directions, in another space.* Scaling operators are the eigen-directions of the flow linearized at a fixed point. They are selected by the dynamics of coarse-graining, which is the sense of "real because a process selected it" in INTERP thesis 5. But they are directions in the space of observables or couplings, not axes of a layer. A network can carry the magnetization along any direction of its activation space.
- *Where a symmetry makes relevant operators degenerate, RG fixes only the multiplet.* $E_x$ and $E_y$ are exchanged by a lattice rotation, so nothing in the long-distance physics prefers one mixture of them. Something else must break the tie. That is the structure of the test case: a symmetry of the description, and a separate process that may or may not break it.
- *The residual permutation symmetry appears too.* Gordon et al. describe the IB transitions as "successive breaking of permutation symmetry" among the labels of $H$. WDAT:216 ends on the same symmetry: "Swap two neurons … and nothing changes."
- *The ensemble theory is blind by construction.* PDLT's couplings are statistics of the preactivation distribution over initializations, the same for every neuron of a layer. The book introduces random initialization as the strategy that "breaks this permutation symmetry" among the neurons of a layer [P: the paragraph around the search hit, in its chapter on initialization]. Its relevant couplings say how strongly neurons interact, not which neuron or direction carries what. [I]
- The mechanisms that do select a neuron basis in WDAT:210–214 (elementwise nonlinearity, an energy cost, the optimizer's coordinate-wise normalization) are local to units. None of the RG treatments read here models them. [I]

**On the criterion: yes, RG is its best worked case.** [I, on P]

- WDAT's admissibility clause asks that a map be "stable under any shift of the lower level that the family of interventions cannot detect". Universality is that stability, with a theory behind it. Many microscopic models flow to one fixed point, and the description by its few relevant couplings holds across all of them.
- Irrelevant operators classify the shifts of the lower level that large-scale probes cannot detect. Their effects decay as a power of the scale ratio. That gives WDAT:162's "tolerance" a value that depends on scale and is not chosen.
- Relevant couplings are the variables that coarse interventions can act on with one effect whatever the micro-state. WDAT's own example, setting the temperature of a gas, is the textbook relevant coupling. An intervention along an irrelevant direction has no stable coarse effect. So "relevant" in RG and "respected by the family" in WDAT pick out the same variables, in the cases where RG applies.
- The sources come close to saying it. Berman et al.: a universality class is "the set of all models/theories which yield equivalent predictions below a threshold set by the amount of useful information that can be collected". Raju et al.: distances along irrelevant directions contract under the flow. Machta et al.: predictions are possible "despite large uncertainties in the microscopic parameters". These are stated for observation. WDAT's criterion is stated for intervention.
- The gap between observation and intervention needs an argument. In equilibrium one is available: response to a small field equals a correlation (DEMON-M §12.5, by its heading). Rosas et al.'s equivalence of informational and causal closure (WDAT:156) is the general form. I have not worked the argument through, and it should be before an essay asserts the identification.

**For networks the matter is open.** [P for the quotations]

- Whether trained networks show universality in this sense is not known. Haggi-Mani and Rish: universality "would require different trained networks … to share the same fixed-point structure", "a much stronger claim, and one we do not make here." Greenspan et al.: "there is no fundamental reason a NN theory space must have this fixed point structure".
- The evidence that exists is about kernels and subspaces, not axes. The Platonic representation hypothesis reports convergence of distance structure. Sparse-autoencoder features differ between runs (Paulo and Belrose, via Greenspan et al.).
- So the RG view sharpens what to ask of a feature. Ask which subspace or observable survives a change of seed, data or architecture, and at what scale of probing. Do not ask the RG which axis.

### 4.4 Candidate theses

Each is a claim an essay or section could make that the cited papers do not make in this form.

**T1. Depth is not the scale.**

- *Claim.* "Is depth an RG flow?" has no answer until one says what plays the part of scale. The exact mapping makes every stack of stochastic layers an RG, which shows that it carries no information. Three things turn a coarse-graining into an RG: a space of theories mapped to itself, a rescaling, and a criterion for what to keep. Each serious account supplies them from a different variable, and in most the variable is not depth: noise level, kernel-mode index, distance, amount of data.
- *Support.* §4.1 and its table. Howard et al.: "the notion of scale … remains quite varied across these works." Coppola et al.: "we lack a precise, let alone a canonical, notion of what defines 'scale'". KJR: "a neural network is not specified without the cost function."
- *What would sink it.* It is a synthesis of what specialists say in their related-work sections, so its novelty is expository. A measurement of scaling exponents against depth in trained language models would weaken its negative half. Haggi-Mani and Rish name this as their next experiment.
- *Size.* A few paragraphs. It is the honest answer to the seed's question and not much more.

**T2. Relevance is a bottleneck whose label is the far side.**

- *Claim.* The relevant operators of the RG, Still's relevant information, the label information of the bottleneck and Shalizi and Moore's macrostates are one construction with four choices of relevance variable: what is far away, what work can use, the label, the future. LTR's charge that RG is "supervised" is then correct and harmless. Every coarse-graining needs something to be relevant to. The observer or the task supplies it, and the dynamics decides the rest (DEMON:172). RG is the case where the supplier is distance, and the only case with a theorem that ties informational relevance to a dynamical property.
- *Support.* KJR and Gordon et al. (§2.3). LTR (§2.2). Still, Crutchfield and Ellison (§3.7). DEMON-M §10.3 for the thermodynamic member. A unification that includes Still's thermodynamic bound was not found in the sources. [I: the searches were not exhaustive]
- *What would sink it.* Gordon et al.'s theorem is narrow: a conformal field theory, strong compression, a large buffer. Kline and Palmer doubt a general equivalent of $Y$ in RG. If the family resemblance is all there is, the claim is a relabelling. And Gordon et al. and Kline and Palmer already state the IB–RG half.
- *Size.* Two or three paragraphs. It extends a published essay (DEMON), which is a reason to place it in a later essay as a link back.

**T3. Universality is admissibility.**

- *Claim.* The renormalization group is the worked theory of WDAT's admissibility clause. Universality says which changes of the lower level leave a description standing. Irrelevant operators give the tolerance. Relevant couplings are the variables that coarse interventions respect. Applied to networks, this says what a real feature could be: a subspace or observable that survives retraining, with the choice of axes inside it left to whatever breaks the symmetry. KJR's dimer filters are the worked example: the right subspace, an arbitrary basis.
- *Support.* §4.3. KJR's Fig. 4 text. Gordon et al. on permutation symmetry. Berman et al., Raju et al. and Machta et al. on equivalence classes and contraction. Haggi-Mani and Rish and Greenspan et al. on what universality would require of networks.
- *What would sink it.*
  1. If the step from observational insensitivity to interventional respect fails outside equilibrium, the identification is only an analogy.
  2. If trained networks have no fixed-point structure, the claim says nothing about networks beyond KJR's physical example.
  3. Priority. Greenspan et al. already propose universality as a guarantee of feature stability and name the closures. The link to causal abstraction with an admissibility clause is the site's own, as far as I found.
  4. Philosophy of physics has an older literature on universality and multiple realizability (Batterman, among others). It was not searched in this pass. [U] The claim's novelty there is unchecked, and `structural-realism-variants-dossier.md` should be searched for it first.
- *Size.* A section of 800 to 1,500 words with the dimer example, or the spine of a short essay.

### 4.5 Verdict

**A section, of the interpretability synthesis.** Confidence about 70 percent.

Reasons.

1. *The seed's question has a known answer.* Depth is an RG flow exactly only in the sense DEMON:94 already states, and as a theorem only for ensemble statistics at initialization. The literature says the rest (§3.8). An essay on the question alone would be a survey.
2. *The original claims attach elsewhere.* T3 is an application of WDAT's criterion and an answer to INTERP thesis 5, whose test case it completes with a physical example. T2 extends DEMON's account of relevant information. T1 is the bridge from DEMON:94. In the interpretability synthesis they form one section: T1 in a paragraph, T2 as the definition of "relevant", T3 as the point.
3. *The exposition has a cost.* Any use of T2 or T3 needs block spins, fixed points, relevant and irrelevant operators and universality. That is 600 to 1,000 words before a claim is made. A section can afford it once. DEMON-M's toolbox would have been the place for it, and that page is near its length ceiling.
4. *The evidence for networks is thin.* The positive results are on Ising and dimer models and on six-layer toy networks. The 2026 papers that test the depth analogy are preprints with stated limitations. An essay resting on them would be hostage to the next measurement.

What would change the verdict to an essay.

- The author wants a third piece after *The Standard of Motion* and *The Demon Is a Learner*, on scale. T1, T2 and T3 chain into one argument (depth is not the scale; relevance needs a far side; universality is admissibility), and the diffusion reading of §2.5 continues DEMON's closing section. This would cohere at perhaps 4,000 to 5,000 words with a companion derivation of one-dimensional decimation.
- T3 survives the two checks it needs (the observation-to-intervention step, and the philosophy literature) and the author judges it too large for a section.

If it is a section, the planned order loses its second item, and the interpretability synthesis follows the Ruliad geometry essay directly. The Ruliad essay may want one sentence from this material: the "universality conjecture" of WPQM:151 is a claim about a fixed point over rules, and §3.8's cautions apply to it. [I]

---

## 5. Corrections to the seed's wording

The seed is the first entry of `future-post-ideas.md`.

1. **"its critiques (Lin, Tegmark and Rolnick 2017)".** The direct critique of the mapping is a counterexample in an appendix of arXiv v1 and v2 (Lin and Tegmark, 2016). It was removed in v3 and is absent from the published paper, after Schwab and Mehta's comment (arXiv:1609.03541). Cite the 2017 paper for the claim that RG is supervised feature extraction and for "significant misconceptions". Cite v1 for the counterexample, and say it was withdrawn. The critiques that survive are KJR's and Erdmenger et al.'s (§3.8).
2. **"Mehta and Schwab's mapping of stacked RBMs to variational RG".** Accurate. Two precisions. The mapping is between one RBM layer and one step of Kadanoff's variational RG, and it holds "for any Boltzmann Machine". The paper is an arXiv preprint, with no journal version found.
3. **"which is close kin to the information bottleneck".** Confirmed, and stronger: the authors call RSMI "a variant of the Information Bottleneck method", and Gordon et al. show it is the IB's fixed-cardinality limit.
4. **"and to Still's relevant information".** No source read here makes this link. It is an inference through the IB (§2.3, §4.2). State it as the essay's own.
5. **"RBM flows toward criticality".** These are flows under repeated reconstruction by one RBM, not flows through depth. The direction is opposite to RG, as Iso et al.'s abstract says. The item counts against the identification.
6. **"diffusion models read as inverse RG".** True of exact RG equations and of models designed to invert an RG scheme. A standard diffusion model, with independent noise per coordinate, is scale-ordered only through the spectrum of its data, and the ordering is not needed for quality (Falck et al.).
7. **"is a network's depth a renormalization-group flow?"** In most of the literature since 2020 the flow variable is not depth (§4.1). The title question may mislead about where the subject now is.

The depth passage in DEMON:94 needs no correction.

The candidate threads named in the task, checked:

- Effective theory with couplings flowing in depth (Roberts, Yaida and Hanin): confirmed. Their name for it is "representation group flow".
- Wilsonian RG for neural-network Gaussian processes: confirmed (Howard, Jefferson, Maiti and Ringel). The variable is kernel modes.
- Neural-network field theory: confirmed as citations (Halverson et al.; Erbin et al.); not read.
- RG flow as optimal transport: confirmed (Cotler and Rezchikov).
- Bayesian renormalization: confirmed (Berman, Klinger and Stapleton).
- Multiscale and wavelet-conditional generative models: confirmed (Marchand et al.; Guth et al.; Kadkhodaie et al.). Marchand et al. was published under a different title.
- Stringer et al. 2019: confirmed. Their own account is smoothness, not scale invariance, and the measurement is disputed by Pospisil and Pillow 2025.

---

## 6. Not verified, not reached

- Quotations are from arXiv versions. None was checked against a journal version. Text was extracted with `pdftotext`, so hyphenation and symbols may differ from the PDFs.
- Stringer et al. 2019: abstract only. The full text was not retrievable through Europe PMC. The relation between exponent and stimulus dimension is known to me only from the abstract's one sentence.
- Not opened: Dieleman's blog post; Greenspan's LessWrong roadmap and the follow-up posts; M. F. Martin's 2023 post; Paulo and Belrose 2025; Saxe et al. 2019; Halverson et al.; Erbin et al.; the Ringel et al. 2025 monograph beyond its contents; the supplements of KJR (beyond one section) and of Gordon et al.; PDLT beyond chapters 4 and 5.
- Abstract only: most of §2.5, §3.4 and §3.5, as labelled.
- The papers dated 2026 are preprints. Their peer-review status was not checked. Le Pera and Nordio and C. H. Martin are single-group proposals outside the main line.
- Venue for Guth et al. 2022 and Nassar et al. 2020 is from memory.
- No search was made of the philosophy-of-physics literature on universality, multiple realizability and real patterns. T3's novelty depends on it.
- No search was made for RG treatments of transformers in the peer-reviewed literature beyond what the two Haggi-Mani and Rish preprints cite.
- Whether Lin and Tegmark said why the counterexample was removed: not found.
- The Ruliad geometry note was not opened, by instruction.

---

## 7. Open questions for the author

1. **Section or essay.** Does a third essay on scale, after *The Standard of Motion* and *The Demon Is a Learner*, appeal enough to pay for teaching the renormalization group? If not, the material is a section.
2. **Which thesis leads.** T3 serves the interpretability synthesis and WDAT. T2 serves DEMON. Which does the author want to be seen claiming?
3. **The dimer example.** KJR's filters ($E_y$ and $E_x+E_y$) are a physical case of the right subspace in an arbitrary basis. Should the interpretability synthesis use it beside Zhou and Klindt's theorem, or is one physics example too many there?
4. **Observation and intervention.** T3 needs the step from indistinguishability at long distance to respect by coarse interventions. Is the equilibrium argument (response equals correlation) enough for the essay, or should the claim be limited to the admissibility clause in an observational form?
5. **Philosophy check.** Should a pass on Batterman and the universality literature be run before T3 is used? It would extend `structural-realism-variants-dossier.md`.
6. **Diffusion.** DEMON treats diffusion without scale. Is the spectral reading (noise level as a cutoff, the ordering shown unnecessary by Falck et al.) wanted anywhere, or does it stay out?
7. **The Ruliad essay.** Should it borrow the RG meaning of "universality" for the claim that observers at different rules see the same physics?
8. **The seed entry.** If the verdict is accepted, should the entry in `future-post-ideas.md` be folded into the interpretability entry, with the corrections of §5?

---

## 8. Source register

"Read" says how much of the text was read in this pass.

| Source | Identifier | Read |
|---|---|---|
| Mehta and Schwab 2014 | arXiv:1410.3831v1 | full |
| Lin and Tegmark 2016 | arXiv:1608.08225v1 (v2 checked for the appendix) | RG section, appendix |
| Lin, Tegmark and Rolnick 2017 | arXiv:1608.08225v4 (v3 checked); doi:10.1007/s10955-017-1836-5 | §§ on sufficient statistics and renormalization |
| Schwab and Mehta 2016 | arXiv:1609.03541v1 | full |
| Koch-Janusz and Ringel 2018 | arXiv:1704.06279v2; doi:10.1038/s41567-018-0081-4 | main text; one supplementary section |
| Lenggenhager et al. 2020 | arXiv:1809.09632v2; doi:10.1103/PhysRevX.10.011037 | abstract |
| Gordon et al. 2021 | arXiv:2012.01447v1; doi:10.1103/PhysRevLett.126.240601 | main text |
| Kline and Palmer 2022 | arXiv:2107.13700v1; doi:10.1088/1367-2630/ac395d | abstract, introduction |
| Iso, Shiba and Yokoo 2018 | arXiv:1801.07172v1; doi:10.1103/PhysRevE.97.053304 | abstract, introduction, search hits |
| Funai and Giataganas 2020 | arXiv:1810.08179v1; doi:10.1103/PhysRevResearch.2.033415 | abstract |
| de Mello Koch, de Mello Koch and Cheng 2020 | arXiv:1906.05212v2; doi:10.1109/ACCESS.2020.3000901 | abstract, conclusions |
| Bény 2013 | arXiv:1301.3124v4 | abstract, introduction |
| Cotler and Rezchikov 2023 | arXiv:2202.11737v3; doi:10.1103/PhysRevD.108.025003 | abstract |
| Cotler and Rezchikov 2023b | arXiv:2308.12355v2 | abstract, §1.2 |
| Berman and Klinger 2024 | arXiv:2212.11379v2; doi:10.3390/e26050389 | abstract |
| Berman, Klinger and Stapleton 2023 | arXiv:2305.10491v3; doi:10.1088/2632-2153/ad0102 | abstract, introduction, start of §3 |
| Sheshmani et al. 2025 | arXiv:2402.17090v2; doi:10.1103/PhysRevE.111.015304 | abstract |
| Masuki and Ashida 2025 | arXiv:2501.09064v1 | abstract |
| Masuki and Ashida 2026 | arXiv:2608.23696v1 | abstract |
| Marchand et al. 2023 | arXiv:2207.04941v1; doi:10.1103/PhysRevX.13.041038 | abstract, search hits |
| Guth et al. 2022 | arXiv:2208.05003v1 | abstract |
| Kadkhodaie et al. 2023 | arXiv:2303.02984v1 | abstract |
| Sclocchi, Favero and Wyart 2025 | arXiv:2402.16991v3; doi:10.1073/pnas.2408799121 | abstract, search hits |
| Falck et al. 2025 | arXiv:2505.11278v1 | abstract |
| Roberts, Yaida and Hanin 2022 | arXiv:2106.10165v2; doi:10.1017/9781009023405 | ch. 4 introduction, §4.6, parts of §5.3–5.4 |
| Halverson, Maiti and Stoner 2021 | arXiv:2008.08601; doi:10.1088/2632-2153/abeca3 | citation |
| Erbin, Lahoche and Ousmane Samary 2022 | arXiv:2108.01403; doi:10.1088/2632-2153/ac4f69 | citation |
| Grosvenor and Jefferson 2021 | arXiv:2109.13247v2 | abstract |
| Banta et al. 2023 | arXiv:2305.02334v1 | abstract |
| Erdmenger, Grosvenor and Jefferson 2022 | arXiv:2107.06898v2; doi:10.21468/SciPostPhys.12.1.041 | abstract, introduction |
| Li and Sompolinsky 2021 | arXiv:2012.04030v2; doi:10.1103/PhysRevX.11.031059 | abstract |
| Howard et al. 2024 | arXiv:2405.06008v3 | abstract, introduction |
| Peraza Coppola, Helias and Ringel 2025 | arXiv:2510.25553v2 | abstract, introduction |
| Ringel et al. 2025 | arXiv:2502.18553v3 | contents |
| Li and Wang 2018 | arXiv:1802.02840; doi:10.1103/PhysRevLett.121.260601 | abstract |
| Machta et al. 2013 | arXiv:1303.6738v1; doi:10.1126/science.1238723 | abstract |
| Raju, Machta and Sethna 2018 | arXiv:1710.05787v2; doi:10.1103/PhysRevE.98.052112 | abstract |
| Stringer et al. 2019 | doi:10.1038/s41586-019-1346-5 | abstract |
| Pospisil and Pillow 2025 | doi:10.1073/pnas.2506535122 | abstract, passages |
| Nassar et al. 2020 | arXiv:2012.04729v1 | abstract |
| Ghosh et al. 2022 | arXiv:2202.05808v1 | abstract |
| Bradde and Bialek 2017 | arXiv:1610.09733v1; doi:10.1007/s10955-017-1770-6 | abstract |
| Meshulam et al. 2019 | arXiv:1809.08461v1; doi:10.1103/PhysRevLett.123.178103 | abstract |
| Nicoletti, Suweis and Maritan 2020 | arXiv:2001.04353v1; doi:10.1103/PhysRevResearch.2.023144 | abstract |
| Morrell, Sederberg and Nemenman 2021 | arXiv:2008.04435v1; doi:10.1103/PhysRevLett.126.118302 | abstract |
| Nakamuta and Teramae 2026 | arXiv:2608.15239v2 | abstract |
| C. H. Martin 2026 | arXiv:2611.00422v2 | abstract |
| Greenspan et al. 2026 | arXiv:2602.05184v1 | abstract, §§1, 2.2.2, parts of 3, 3.3.2, 4.2 |
| Haggi-Mani and Rish 2026a | arXiv:2606.10324v1 | abstract, introduction, conclusion, limitations |
| Haggi-Mani and Rish 2026b | arXiv:2607.15449v1 | abstract, one passage |
| Rajpal and Goodman 2026 | arXiv:2611.07952v1 | abstract |
| Huh et al. 2024 | arXiv:2405.07987v5 | abstract |
| Gong and Xia 2022 | arXiv:2212.00005v1 | abstract |
| Le Pera and Nordio 2026 | arXiv:2607.10770v1 | abstract |
| Tishby and Zaslavsky 2015 | arXiv:1503.02406v1 | introduction, search hits |
| Saxe et al. 2019 | doi:10.1088/1742-5468/ab3985 | citation |
| Still, Crutchfield and Ellison 2010 | arXiv:0708.1580v2; doi:10.1063/1.3489885 | abstract |

## Appendix A. How the reading was done

- arXiv PDFs were downloaded and converted to text with `pdftotext`. Passages were read in the extracted text. Quotations were copied from it, with line-break hyphens rejoined.
- Lin and Tegmark's versions 1 to 4 were each downloaded and searched for the appendix.
- Thirty DOIs were checked against Crossref records. The Mehta–Schwab title was searched in Crossref and returned no journal article.
- Stringer et al. and Pospisil and Pillow were retrieved through Europe PMC: abstract only for the first, full text for the second.
- Eight web searches were run on 27 Nov 2026 for work since 2024 and for sceptical positions. They found the 2025 and 2026 preprints in §3.2, §3.5 and §3.6. They are not an exhaustive survey.
- The site's essays were searched for renormalization, coarse-graining, information bottleneck, criticality, universality, scale invariance and power law, and the passages in §1 were read.
- No subagents were used. All reading and all labels are from this one pass.
