# Prompts for How a Language Model Gets Its Answer

*The human-side prompts that developed and steered the draft, in conversation order, from one session with Claude on 31 December 2026 and 1 January 2027. Assistant responses, short approvals, interface metadata and prompts about the tools are omitted. An earlier session with GPT-6 Astra produced the first outline and the first calculation on the small model; its prompts are not included here. The research record, with what was read in each source and what the source checks corrected, is in the repository under `notes/research/`. The read-through of Part II will be added when it is done.*

## The brief (29 Dec 2026)

From the [prompts for What a Representation Keeps](what-a-representation-keeps.prompts.html): What I imagine for the interpretability essay is: (a) concrete examples; (b) methods (and their shortcomings) e.g. circuit analysis, SAEs, transcoders, steering vectors; (c) architectural theories like J-space.

## The outline (31 Dec 2026)

What do you think of the outline notes/research/interpretability-essay-outline.md ?

Yes, go ahead. Cut the mention from future-post-ideas, should refer back to this article. […]

Let's take over writing the essay from Astra. Rewrite the outline as you suggested

The decisions sound good

## The first draft

"and every one is there to be read. They do not say." -- That's too much flourish. The numbers are not there to be read but to be computed with.

## Scope against other sources (31 Dec 2026 and 1 Jan 2027)

How does our scope coverage compare to these sources? https://arxiv.org/abs/2606.11722 , https://www.goodfire.com/research/neurons-as-an-interpretable-basis , https://arxiv.org/abs/2608.29034 , https://arxiv.org/abs/2610.24521 , https://arxiv.org/abs/2611.08438

Yes, make both changes. I agree leaving out the other survey topics (not a thematic fit), but why leave out ICA Lens?

Yes, add ICA Lens after the census, thanks!

Is this worth incorporating? https://www.lesswrong.com/posts/Jg2eRsEqSML3rdXCp/the-modulation-lens

## A read-through of Part I (1 Jan 2027)

Basic q: why are layer outputs factored into O and V?

Maybe the formula can have O pulled out then?

The induction heads section doesn't say that "after an" needs to be a subspace, with a tagging and untagging operations. Do I get it?

Don't make the section any longer, it's already long relative to information content. The product for "query's plain $A$ is compared directly with the key's tagged $A$" must do the untagging to compute the distance in one way or another, no?

Confusing: "Nothing about our strings could have leaked into the prediction, and for the same reason the prediction needed the run." Needed the run to see if it's confirmed? Or for what?

"For the key written by 0.0 it gives 0.17 of the 1.28. The rest pairs the write of 0.0 in the key with first-layer writes in the query, and the table had no place for those." This is a bit unclear. The first "it" seems to refer to the token's contribution to the key that 0.0 writes. But "the rest" doesn't speak of what else contributes to the key that 0.0 writes. Sorry if I sound confused.

The query side is at the head 1.6, right?

Actually, both the key and the query are at 1.6. We vary the stream at their input. Right?

"In the run the key written by 0.0 adds 1.28" this is a mental shortcut. "In the run the key (of 1.6) written by 0.0 (into its stream-input) adds 1.28"

We just needed to at least once explain it. If the mental shortcut is a good thinking tool, we don't need to get rid of it. WDYT?

in the table that starts with "In the query, at the second occurrence of a token", the first two rows are identical except for the "Adds" column.

"The second route should fall silent." I'm confused. Isn't the first route that would fail on shuffling more than relying on a mixture of precedents?

But if the second half is shuffled, then a deterministic successor is not predictive for it, no? Isn't the mixture successor more predictive?

I see. We're not checking success in prediction here.

We're not explaining the in-context learning aspect in the section, are we? A dumb-copying induction head would still be an "induction head", no?

But if we trained the network on, for example, both repeats and palindromes, it would need two mechanisms, and it would need to pick between them by context.

So the second route does the in-context-learning job here?

By in-context learning, I only mean the second job: pick the kind of behavior based on context.

I'd like to incorporate this consideration briefly in the essay. Something like an induction head is a behavior, and in a more realistic context, something like the second route would contribute to applying the behavior only in appropriate contexts.

Does this closing sentence still do anything useful? "The account was built from one kind of string. It said what the model would do on another kind, and by about how much."

"It is complete if circuit and model stay alike when the same heads are taken out of both" -- this is slightly unclear. Is "the model" meant to be the LLM, and the circuit the behavior, abstracting away the LLM?

Would it make sense to publish this in two parts for Substack?

"The arithmetic of the toy cannot say which description is right." Why is it different than GPT-2?

[…] Sorry to dwell on it, but `y` was reading the coordinates, why is it fair to rotate inclusive of `y` and not that fixing matrix, is it because of the scope of the selected mechanism?

Sounds like a simplifying improvement. Yes, thanks.
