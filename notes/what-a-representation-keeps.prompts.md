# Prompts for What a Representation Keeps

*The human-side prompts that developed and steered the draft, in conversation order, from one session between 29 and 31 December 2026. Assistant responses, short approvals, interface metadata and prompts about the tools are omitted. The research record, with what was read in each source, is in the repository under [notes/research](https://github.com/lukstafi/lukstafi.github.io/tree/main/notes/research).*

## The seed (29 Dec 2026)

Any ideas for the next essay?

Could / should we also touch on the Platonic representation hypothesis?

Maybe the "Platonic Reasoning" paper https://arxiv.org/abs/2611.41696 would also fit?

Let's proceed, thanks! Not too much weight on the JEPA angle, up to you though.

## From interpretability to representations

"Open where the last essay stopped. In the lazy regime a network's features are the random features of its initialization." Do you mean where part 1 stopped? Part 2 was about learning features.

"So "the network uses it" and "the data taught it" have come apart" -- haven't we just said that spurious directions are data sampling artifact? (So data did teach them.)

Is there more to this than a handwavy postscript to the deep learning theory? Its claims are borderline trivial, I don't know if we have any (technical or otherwise) details to flesh out what "respected by the system's parts", and it hovers around the Platonic hypothesis and the "holographic vs. neuron-centric" question rather than discuss positive interpretability results. We can own it and not call it the interpretability essay. Rather, we can develop it as a continuation of the deep learning theory essay, on understanding representations.

No I think polysemy and the seed test would still belong, to make the essay more substantial. What I imagine for the interpretability essay is: (a) concrete examples; (b) methods (and their shortcomings) e.g. circuit analysis, SAEs, transcoders, steering vectors; (c) architectural theories like J-space.

## The pilot and the belief states (30 Dec 2026)

Yes, run the seed-test pilot before drafting.

A weekly paperpile triage found these two papers, WDYT? […]

I like this outline, good progress! Do you think some of the theory from POMDPs about belief states would be relevant?

Yes, check the sources and work them into section 2.

"only for distinctions that neither the reward nor the next token calls for" -- where does the next token come from? Normalization or the training recipe?

Is the "what would change my mind" section describing real possibilities? If we keep this section it should follow the counterfactuals to make them conceivable.

Nicely worked out, thanks. Q1: Yes, move the centre to section 2. Q2: Yes, the pilot is enough. Q3: Keep the chess example/mention. Q4: Good to update, but not strictly necessary, can be acknowledged in the current essay instead. But updating maybe makes things cleaner.

## The read-through (30 and 31 Dec 2026)

"In the same way WW^⊤ records how strongly the layer writes each direction of its output." Could you explain it in one more sentence? Is it the same bilinear form?

Add the equation in a parenthetical or after a colon: $u\cdot Wh=(W^\top u)\cdot h$. Makes it very easy to follow (nice contrast with the previous, hard essay.)

Is h_i^⊤ on the correct side of the gradient?

In the set out equation, let's add the intermediate step using W^T dl/dz, WDYT?

But I don't see that used in the argument, which only relies on layer composition? Okay let's add it. Then later on, this is unclear "The authors treat the case where a word has one vector and not two"

Ah so word2vec was using a query-key style formula? I forgot that.

Yes, add the query-key sentence, thanks!

The opening sentence "The word2vec algorithm of 2013 gives each word a vector" states the simplified view. Maybe it's ok (the "in fact" disarming the contradiction)

"They cannot be turned among themselves, because each has its own output weights" is unclear, do you mean they cannot be turned because they're fixed by the output space?

Maybe we could link from the "Trees" paragraph to one of our two essays that tried to force a grammar formalism interpretation onto transformers?

"A birth year follows from nothing else about a person." Well...

"The last digit of the year cannot." -> "The last digit of the year less likely." ?

Well depends how many other facts you know, e.g. when they started primary school is a strong determinant. This is irrelevant to the content, only pushing back to remove reader distraction.
