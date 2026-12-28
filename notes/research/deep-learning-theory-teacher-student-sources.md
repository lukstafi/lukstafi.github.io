# Sources for the teacher-student sections of *How Far the Data Reaches*

Status: 10 Dec 2026. Two sections were added to the essay on this day, "Data from a teacher" and "A spectrum that is learned", with sections 10 and 11 of the mathematics page and a seventh figure. Their seed is a seminar by Lenka Zdeborová. This note records what was read, where the seminar and the papers disagree, and what in the new sections is ours. Nothing here is essay prose.

Labels are those of `deep-learning-theory-reading-pass.md`: **[R]** read in the primary text by a delegated reader, with exact quotations and locations reported; **[P]** read by this session; **[M]** cited from memory and not reread. The readers worked from arXiv TeX sources and PDFs. The quotations were not machine-checked against the texts in this pass, unlike those of the reading pass of 30 Nov.

## The seminar

"Generalization in Attention-Based Models: Insights from Solvable High-Dimensional Models", Kempner Seminar Series, Harvard University, 6 March 2026. Video: https://www.youtube.com/watch?v=hECIITnOGho (uploaded 9 March 2026, channel "Kempner Institute at Harvard University"). Event page: https://kempnerinstitute.harvard.edu/events/lenka-zdeborova. [R for the metadata]

The session had the auto-generated captions only (`notes/private/Zdeborova-generalization-attention-transcript.md`, not tracked). The captions garble names and numbers, so the essay paraphrases the seminar and quotes none of it. The slides were not seen. Which six papers the seminar lists was inferred from its content and not confirmed.

## Where the seminar and the papers differ

1. **The message-passing threshold.** The captions give 1.13 and later 1.30. Barbier et al. print "α_AMP(ρ=1) ≈ 1.128" (§3.2). Maillard, Loureiro, Krzakala and Zdeborová (arXiv 2006.05228, Table 1) print "≃ 1.12", and Sarao Mannelli et al. print 1.13. The essay uses 1.128. [R]
2. **Plain gradient descent.** The seminar says about 7 at the simulated sizes and that the ratio grows as the logarithm of the dimension. Sarao Mannelli et al. (arXiv 2006.06997) say "in general before α∼7.0" in arXiv v1 and "in general before α ≈ 11" in the NeurIPS version. Their replica estimate is 13.8. The arXiv version conjectures that the ratio is of order one. The NeurIPS version says the numerics "may be both consistent" with a finite threshold and with a logarithmic shift. The essay reports both versions and attributes the logarithmic reading to the seminar. [R]
3. **"Second order" at 1/2 and "spinodal" at 1.13.** The seminar uses both words. Barbier et al. use neither for this channel. They do say the hard phase "is associated to a first order phase transition". The essay uses only that. [R]
4. **The supercooled-water image** is the seminar's. The 2016 review (arXiv 1511.02476) has no such analogy. Its vocabulary is paramagnet, spinodal, nucleation. The essay attributes the image to the seminar. [R]
5. **The α = 2 theorem** gives a positive limiting probability that the teacher is the only minimizer, not probability one (Sarao Mannelli, Vanden-Eijnden and Zdeborová, Theorem 3.1). The seminar says gradient descent "will need only twice the dimension". The essay says "with positive probability". [R]
6. **The caution to theory papers** that train the product of key and query, and the one about linear attention, are in the seminar and in neither version of arXiv 2509.24914. The essay attributes the first to the seminar. [R]
7. **Two equations for δ and ε.** The seminar says the solution needs two scalar equations. The paper's Claim 4.1 has η, δ and ε. The essay says "a few scalar equations". Not checked further.
8. **Seven phases.** The seminar's slide has seven phases of the scaling law. Defilippis et al. (v3) count eight spectral phases and five nontrivial rates. The essay gives only the rates at the best weight decay (Corollary 1). [R]

## Papers read by the delegated readers [R]

Phase retrieval:

- Barbier, Krzakala, Macris, Miolane, Zdeborová, arXiv 1708.03395 (PNAS 2019). Thresholds 1/2, 1, 1.128. "hard phase" defined in §3.1. Theorems 1 and 2 need noise Δ > 0 for a continuous output. The noiseless values are numerical evaluations. Optimality of message passing among efficient algorithms is a conjecture. Read again on 26 Dec 2026 (arXiv v3, pp. 5–11) for the two formulas the essay now names: the replica-symmetric free entropy (equations 3 to 6, Theorem 1) with its maximizer q* as the overlap (equations 7 to 9), and the state evolution of message passing (equation 10), whose proofs the paper cites from earlier work; its fixed points are the critical points of the potential (§2.4). α_c = 1/2 is the stability of the q = 0 fixed point (equation 11), α_IT = ρ, α_AMP(ρ=1) ≈ 1.128. The channel is φ(z) = |z|, "quadratic (or equivalently sign-less) measurements". The hypothesis on Δ was taken from the earlier reading and from a fetched copy of §4.1, not reread in the PDF.
- Mondelli and Montanari, arXiv 1708.05932. Weak recovery at 1/2 in the real case, in remarks to proved theorems.
- Sarao Mannelli, Biroli, Cammarota, Krzakala, Urbani, Zdeborová, arXiv 2006.06997. See item 2 above.
- Sarao Mannelli, Vanden-Eijnden, Zdeborová, arXiv 2006.15459. Theorems 3.1 and 4.1. The general threshold α = m* + 1 is heuristic.
- Zdeborová and Krzakala, arXiv 1511.02476. The rule linking first-order transitions to hardness (§VII). Review statements, not theorems.
- Gardner and Derrida 1989: cited as Barbier et al. cite it. Not opened.

Attention:

- Troiani, Cui, Dandi, Krzakala, Zdeborová, arXiv 2502.00901. The class is from Cui et al. 2024. Proofs are "outlined". The two-layer example with thresholds 0.14 and 0.79 is a numerical evaluation.
- Boncoraglio, Troiani, Erba, Zdeborová, arXiv 2506.01582 (v3). Replica method, called heuristic. The equivalence to quadratic networks holds for the linear model with T = L = 1.
- Boncoraglio, Erba, Troiani, Xu, Krzakala, Zdeborová, arXiv 2509.24914 v2 (title changed from v1; v2 is "Single-Head Attention in High Dimensions: A Theory of Generalization, Weights Spectra, and Scaling Laws"). Results are claims with proof sketches. The error decomposition rests on Conjecture E.1.
- Defilippis, Xu, Girardin, Troiani, Erba, Zdeborová, Loureiro, Krzakala, arXiv 2509.24882 (v3 read). Heuristic, stated as Conjecture 1. Global minimum only.
- Maillard, Troiani, Martin, Krzakala, Zdeborová, arXiv 2408.03733. Universality is Conjecture 4.1.
- Erba, Troiani, Zdeborová, Krzakala, arXiv 2505.17958. Universality cited as a conditional theorem from Xu et al. 2025, which was not opened.
- Duranthon, Marion, Boyer, Loureiro, Zdeborová, arXiv 2509.21936. Proposition 4.2 and Corollary 4.3 are proved, the second over a restricted set of linear students. The empirical quotation is their summary of Shen et al. 2024, which was not opened.
- Cui, Behrens, Krzakala, Zdeborová, arXiv 2402.03902. Read and not used in the essay.

Background:

- Donoho 2000, from the archived copy. Section numbers differ between circulating versions.
- Srebro, Rennie, Jaakkola 2004, Lemma 1. Recht, Fazel, Parrilo, arXiv 0706.4138 v1, Lemma 5.1. The phrase "matrix sensing" is not in Recht et al., who say "affine rank minimization". The essay cites them for the problem and uses the later name.
- Ghorbani, Mei, Misiakiewicz, Montanari, arXiv 1904.12191 v3, Theorem 3. Data uniform on the sphere, rotation-invariant kernels.
- Martin and Mahoney, JMLR 22 (2021), §1.3.
- Kamradt's repository and post of November 2023. The essay links the repository and quotes nothing from it.

## Later papers, added the same day

After the two sections were written the author asked for results later than the seminar. Four papers were read in full by delegated readers, from the arXiv TeX sources, and written in. [R]

- **Farné, Boncoraglio, Zdeborová, arXiv 2603.25579 v2 (v1 26 Mar 2026, v2 8 Sep 2026).** Essay: "Rules and facts", at the end of "Data from a teacher"; mathematics page §10.3. Replica-symmetric derivation with a Gaussian equivalence step, no theorems. The α^(−1/2) rate is derived for square loss and is a conjecture from numerics for hinge loss. The essay quotes the rate without naming the loss. The CNN experiments are in v2 only. No error values for the CNNs are printed in the text. Belkin's bound argument is not discussed in the paper.
- **Girardin, Troiani, Xu, Erba, Krzakala, Zdeborová, arXiv 2606.28242 v1.** Essay: second paragraph of "A scaling law"; mathematics page §11.6. "Results", read as replica-symmetric predictions, with "two leaps of faith". Non-convex for p < d. "Structured data" means only the target's power-law spectrum. "Double descent" is named only in a figure caption, so the essay says "a peak near the boundary" and does not use the term. The paper has no compute-optimal trade-off and no statement in the form of an empirical scaling law.
- **Xu, Sagitova, Zdeborová, Krzakala, arXiv 2609.03858 v1.** Essay: two paragraphs in "What is not solved". The abstract is stronger than the theorems in three ways, and the essay follows the theorems. The trap for direct optimization of S is conditional on vanishing cross-gradients on the uninformative manifold, and with a first-order signal direct S also recovers weakly on the d² log d scale. The log d comes from the step-size cap of the theorems and is not a lower bound over algorithms. Nothing is shown about reaching the minima of the static analyses, and the paper does not compare with n = αd². The theorems assume a large weight decay, which the simulations do without. The paper declares that language models were used in drafting.
- **Dandi, Gamarnik, Pernice, Zdeborová, arXiv 2603.14573 v1.** Essay: one paragraph in "What is not solved". A new proof of known equations, for a fixed number of steps and i.i.d. subgaussian designs. It does not touch replica predictions for minima, so the essay's sentence that those are not rigorous stands.

Read as abstracts only and not used: arXiv 2610.33846 (early stopping under label noise), 2611.26228 and 2603.03993 (head specialization), 2610.01578 and 2602.10680 (autoencoders), 2610.01712 (in-context learning), 2606.05899 (LoRA), 2612.12049 (reasoning depth). The list came from the author feed https://arxiv.org/a/zdeborova_l_1 on 10 Dec 2026.

Ours in these additions:

- The reading of the two kernel numbers of the Rules-and-Facts model as "the linear level the sample reaches" and "cells, one for each training point" (essay, and mathematics page §10.3). It rests on El Karoui's linearization of kernel matrices, cited from memory [M] and checked by simulation.
- The link from the Rules-and-Facts passage to *The Algebraic Mind Meets the Neural World* (added at the author's word). The paper's introduction frames the model by the past-tense debate and cites Pinker and Ullman 2002 and McClelland and Patterson 2002. [P, read in the paper's text by this session] Ours: that a lost fact gets the rule's label ("breaked"), that the rule answers wherever a cell does not, the "middle answer" to the debate, and the remark that the model's memory lacks the family resemblance of Pinker's irregulars. Considered and left out of the essay: a double dissociation from the model's two knobs (ridge against linear strength), the parallel with Pinker's German argument about minority defaults, and the point that the model does not touch Marcus's training independence. The paper's appendix records that the model was suggested in a conversation with ChatGPT-4o in March 2025.
- "The width cuts the teacher's spectrum at rank p. It is a hard cut where weight decay made a soft one", and the remark that Δpd/n is the classical rate of parameters over samples.
- The balancing of the two rates on the mathematics page (§11.6).
- The sentence that Zdeborová "closed the seminar by saying that she wanted a model in which a learner does both at once" paraphrases the captions' last minute.

## What is ours in the new sections

1. The application of Ghorbani et al.'s theorem to the squaring teacher (essay, "A kernel on this problem"; mathematics page §10.1). The theorem is for the sphere and the teacher-student model has Gaussian inputs. The essay says so.
2. The reading that the positive semidefinite constraint is what excludes the bad solutions of the wide student. It is a gloss on Theorem 3.1 and not a statement of the paper.
3. "The order over hypotheses has now appeared in three forms."
4. The comparison of the threshold on the teacher's spectrum with the kernel's threshold κ. The essay says the resemblance is ours and not a result.
5. The joining of Claim 4.1 with the Baik–Ben Arous–Péché transition (mathematics page §11.4). The transition's formula is cited from memory [M] and was checked by simulation in this session. The normalization of Z in Claim 4.1 was not compared with the one used on the mathematics page, so the statement "an eigenvalue shows only if it exceeds δ" holds in the page's normalization and may differ from the paper's δ by a constant factor.
6. Figure 7 and its numbers (`scripts/figures/how_far_the_data_reaches.py 7`). Single draws at d = 48.

## Tried and left out

A simulation of the seminar's comparison for phase retrieval: plain gradient descent against the overparameterized quadratic student. At d = 100 plain descent recovered the teacher in 5 of 10 runs at α = 4 and in 10 of 10 at α = 8. The wide student was still converging after 60,000 steps (relative error about 0.01 at α = 3). At sizes this session could run, the contrast of 7 against 2 does not show cleanly, so no figure was made from it.

## Not decided by the author

- The placement of the two sections, after "When the spectrum moves" and before the closing.
- The split point for the two Substack parts.
- Whether the index description and the subtitle should mention the teacher-student material.
- The essay's date line (still 2026-11-30).
