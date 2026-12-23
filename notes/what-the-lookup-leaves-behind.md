---
title: "What the Lookup Leaves Behind"
subtitle: "Constructor’s Link and CLA-1, and an experiment on learning from memory"
author: "Łukasz Stafiniak and Codex (OpenAI)"
date: 2026-12-22
---

The postal codes of Massachusetts have lost their first zero. The programmer remembers fixing this once before. What was the name of the library routine that had helped itself to the zeroes? She searches the log.

A month later she is importing a catalogue of spare parts. She comes to a column of digits and declares it a column of strings. She has forgotten the name of the routine.

I would like a coding agent to do both. I can test the first ability by asking for the name of the routine. To test the second I should give the agent the catalogue, take the log away and keep quiet about Massachusetts.

[Constructor](https://constructoragi.com/), a small research lab in San Francisco, published two accounts of its work a month apart. The November one, [*Link*](https://constructoragi.com/link), includes an experiment very close to the first test. The December one, [*CLA-1*](https://constructoragi.com/cla-1), reports what happens to a learner after its record of the past is taken away. The most curious result is that the learner gets better at recalling a fact while it reads about something else.

There is a question one can ask of the two experiments together. How much did looking something up help the model learn it?

## One line in four million tokens

Constructor made a long session by joining the records of a software agent working on successive issues. Each record has the text of the issue, the agent's messages, its commands and their output. One question gives the title of an issue and asks for the first exception line in the *next* issue. The title occurs once. The answer occurs only in the task it belongs to. Almost everywhere one looks there is a plausible wrong answer.

Here is one way to make the problem easier. Give the model the end of the log and the passages that have the most words in common with the question. The name of the issue should make a good search term. Here is another. Let the model read the whole log, and at every layer where it can look back, let it decide afresh which passages to read closely. A layer that has found the title can give the next layer a better idea of where to look for the exception.

Constructor tried both, using a keyword search called BM25 for the first. The second is Link. The base model, Qwen3.5-9B, already divides the work. Its recurrent layers update a small store as they read. Eight attention layers keep a record of past positions. At each position the model has computed a *key*, by which to find it again, and a *value*, what to get back. [*Every Layer a Store*](https://lukstafi.github.io/notes/every-layer-a-store.html#what-the-trained-hybrids-do-with-their-stores) described a [neat exchange](https://arxiv.org/abs/2609.04434) on a smaller Qwen3.5 model. Give it the attention cache from one prompt and the recurrent state from another. The answer takes its content from the first prompt and its language from the second.

Link leaves the recurrent layers alone. In each attention layer it keeps the beginning of the log and a window of recent text in view. It divides the rest into chunks. A small network, the router, scores each chunk against the present query. The best few enter the read, with all their keys and values intact. Different groups of attention heads can choose different chunks. At the end of a four-million-token log, one head reads about 6,200 positions.

## What the router can see

Suppose one key in a hundred matches the query strongly and the other 99 have scores near zero. Take the mean key and the score falls a hundredfold. How is a single line to catch the reader's eye? Here are some of the ways [sparse attention searches the cache](https://lukstafi.github.io/notes/how-llms-could-place-explicit-memories.html#the-memory-is-the-cache).

| Method | How to find a passage |
|:--------------------|:-------------------------------------------------|
| [Landmark Attention](https://arxiv.org/abs/2305.16300) | Train the model to find each block by a special token at its end. |
| [InfLLM](https://arxiv.org/abs/2402.04617) | Let a few tokens that drew the most attention speak for each block. |
| [Quest](https://arxiv.org/abs/2406.10774) | Use the extremes of each key coordinate to put an upper bound on the best score in a block. |
| [MoBA](https://arxiv.org/abs/2502.13189) | Score the mean key of each block with the query itself. |
| [Native Sparse Attention](https://arxiv.org/abs/2502.11089) | Let attention to compressed passages decide which passages to read in full. |
| [DeepSeek Sparse Attention](https://arxiv.org/abs/2512.02556) | Teach a small indexer to imitate full attention and let it choose individual positions. |
| [CISA](https://arxiv.org/abs/2611.03200) | Score mean keys with one query per group of heads. Try each head's projection and the average of all of them. Keep the one that best imitates the group on sample text. |

Of the seven models in [*Every Layer a Store*](https://lukstafi.github.io/notes/every-layer-a-store.html#selection-is-learned-retrieval), [MiniMax-M3](https://arxiv.org/abs/2606.13392) comes closest to Link. In both models the heads that share keys and values choose their chunks together.

MiniMax makes a separate set of keys for its index. It scores the keys against the query, then takes the highest score in each chunk. Link reverses the order. It takes the minimum, mean and maximum of each coordinate across the chunk. A learned projection turns the lot into a single key to score against the query.

Give the two rules the same keys. One chunk has $(1,0)$ and $(0,1)$. Another has $(1,1)$ and $(0,0)$. In each coordinate the minimum is zero, the mean a half and the maximum one. Nothing Link learns to do with those six numbers can tell the chunks apart. Now ask for $(1,1)$. Add the two coordinates of each key to get its dot product with the query. The best score in the first chunk is one. In the second it is two. Quest's upper bound is two in both cases. MiniMax pays to score every token and can tell whether the two ones occurred together.

Link's reader can see the two ones together too, *if the router lets it look*. Here it matters [which store one compresses](https://lukstafi.github.io/notes/every-layer-a-store.html#compression-pools-positions). In the compressed sparse layers of [DeepSeek-V4-Pro](https://arxiv.org/abs/2606.19348), even the attention that reads the distant past gets pooled entries. Link compresses the index. The reader gets the original keys and values.

How much should a chunk's position in the log matter to the router? Qwen rotates some of the coordinates of a key and a query by angles that depend on where in the text they occur. Link scores chunks using only the coordinates spared the rotation. Once the chunk is chosen, attention gets all the coordinates back. A title can look much the same to the router three million tokens farther away. To work out what came *after* the title, attention still has the order of the words.

[SeerAttention-R](https://arxiv.org/html/2506.08889v1) and Link go about the scoring much the same way. Both take the same three statistics of the keys. Both learn to turn the queries of a group of heads into one query. SeerAttention-R gives the chunk the position of its first token and rotates the router's keys and queries accordingly. The authors found that leaving position out hurt accuracy on long answers. I would like to see the converse experiment on Link.

Position still decides *which keys go together* in Link. Each chunk is a run of consecutive tokens. On Qwen-3.8-27B, [D-LSA](https://arxiv.org/html/2610.42147v2), the distilled version of Latent Sparse Attention, also scores on the unrotated coordinates. Within a longer stretch of the log it pools four neighbouring keys at a time, then groups the results by resemblance. Two exceptions in that stretch can end up in the same group and the lines between them in another. Give the model the wording of an exception and ask where it occurred. Now give it the title of an issue and ask for the first exception in the *next* one. Would we want the same neighbours for both searches?

## The teacher reads everything

An entry that just missed selection and one that missed by a mile have the same effect on the answer. Neither enters the computation. How is the model to learn that the first would have helped?

[Worked example 8 of *Filling the Stores*](https://lukstafi.github.io/notes/filling-the-stores.html#selectors-cannot-learn-through-top-k) gives a selector four entries and lets it keep two. It misses an entry on which the original attention would have spent 35 percent of its weight. We can tell the selector exactly how much it missed by letting the original attention read all four. Link does this for chunks before it trains on any questions. It adds up the attention paid to the positions in each chunk and trains the router to predict the resulting distribution. A query that scarcely looks outside the recent window has little to teach the router and gets little weight.

SeerAttention-R asks the teacher for the largest weight it gave any position in the chunk, across all the heads in the group. Link adds the weights across positions and heads. Suppose one chunk gets 0.3 on a single word and another gets 0.2 apiece on two words. SeerAttention-R's teacher prefers the first chunk. Link's prefers the second.

The teacher has seen every key. The pupil can shut out a great many [near matches](https://lukstafi.github.io/notes/every-layer-a-store.html#long-context-is-an-interference-problem) before they compete with the right one. Once the pupil has learned where to look, Constructor trains the whole system to answer questions. It gives the original model the same task training, down to the order of the sessions.

Here are the percentages of answers that matched, with some allowances for how a path is written. Constructor trained all three systems on million-token sessions. Each entry is the mean of three runs ([technical report](https://constructoragi.com/papers/link-technical-report.pdf), Tables 5–7). Constructor did not run the other sparse methods through the same training (§2).

| What the model reads | 1M | 2M | 4M |
|:---|---:|---:|---:|
| Passages chosen by keyword search, plus the end | 49.5 | 44.0 | 37.3 |
| Everything, with positions rescaled to fit | 56.6 | 46.3 | 36.3 |
| Link's selection | 69.5 | 65.4 | 55.5 |

At four million tokens there were 1,024 questions but only eight logs. The questions about one log can go wrong together. Link led full attention on all eight. The router had seen logs from about half the test tasks while learning to imitate attention, without questions or answers. On the 478 questions at this length about tasks new even to the router, the lead was still 18.1 percentage points.

I put more weight on the first column for one purpose. At four million tokens the full read needs a stretch of its position encoding four times the one it trained with. At one million it runs just as it trained. There already, a model taught where to look by full attention beats full attention by thirteen points. [Full context is a poor upper bound](https://lukstafi.github.io/notes/how-llms-could-place-explicit-memories.html#full-context-is-not-an-upper-bound) on what a reader can get out of a text.

For speed, the last column is the interesting one. The median time to process one log fell from nearly 57 minutes to just under six. The dense model spread its cache over three H100 GPUs, working in turn. Link used one, with about 120 GiB of keys and values in host memory. The bill for finding the chunks still grows. Each new query scores a summary of *every* old chunk. Over a whole log the work of scoring grows quadratically, with a small coefficient (Appendix B.4). One can build [an index over the summaries](https://lukstafi.github.io/notes/how-llms-could-place-explicit-memories.html#who-teaches-the-index). The [tree version of D-LSA](https://lukstafi.github.io/notes/how-llms-could-place-explicit-memories.html#ten-million-tokens) does just that.

## A reward for looking

I called a box in *Filling the Stores* “Taught, not rewarded.” It described another way to train the selector. Let it draw a set of entries at random, with better-scoring sets more likely to be drawn. Reward the choice if the answer comes out better than expected. I thought it a lot to ask of one number, the reward, to grade so many choices when the teacher could tell us about every entry.

Constructor tried it, *after* teaching the selector. The model takes several goes at a question. It samples both the chunks to read and the words of the reply. Each attempt earns the difference between its reward and the mean reward of the other attempts. If all do equally well, nothing changes. Otherwise the model raises the probability of both the reads and the words of the better attempts. This is [the policy gradient for a whole journey](https://lukstafi.github.io/notes/how-can-a-reward-train-a-neural-network.html#from-one-choice-to-a-complete-journey), with part of the journey inside the network.

At four million tokens the score rose from 55.5 to 66.3 percent. How much credit should go to rewarding the reads? The words were rewarded too. And in one run the authors gave a model the same time and GPUs as for a run of reinforcement learning and simply continued the ordinary task training. It scored **77.0 percent** (Table 8 and §6.6). I would now like to see the reinforcement learning repeated with one change. Sample both choices as before and leave the chunk selections out of the policy gradient. How much of the gain survives?

The distinction matters for a proposal I made in [a note to Markus Rabe in 2021](https://lukstafi.github.io/notes/how-llms-could-place-explicit-memories.html). I wanted a model to learn to supply its own scratch work. A passage supplied by retrieval might be very improbable as a continuation of the text. If it helped predict what followed, I wanted to give it credit for that service. Link brings the choice of what to read within reach of just such a reward. The passage itself still has to be there.

## After the conversation is gone

[CLA-1](https://constructoragi.com/cla-1#architecture) is a different model, trained from scratch, with 2.7 billion parameters. The account is much shorter. It gives no equations for the recurrent layers or the weight update. We do not know whether the episodic memory uses any part of Link.

Text comes in a byte at a time. The first of nine recurrent layers advances with every byte. Surprise sets the pace of the other eight. Imagine the importer printing the same progress message a thousand times and then, for the first time, a warning that a postal code has only four digits. A clock that counts bytes gives nearly all the time to the progress messages. A clock that advances with prediction error can give a good share of it to the warning. [EM-LLM](https://arxiv.org/abs/2407.09450) used peaks of surprise to mark the boundaries of episodes in a record. In CLA-1 the surprise changes the rate at which the higher layers take in the news.

Video, sound and the positions of a robot's joints enter through encoders of their own and share the recurrent layers with text. The predictor reads all nine layers. It can also recall particular moments by resemblance to the present one. According to Constructor, a moment earns a longer stay by helping prediction.

> **How fast does a memory age?** We can read a clock off the decay of a memory, as we saw in [*Every Layer a Store*](https://lukstafi.github.io/notes/every-layer-a-store.html#the-recurrent-state-learns-while-it-reads). Take one channel of [Kimi Delta Attention](https://arxiv.org/abs/2510.26692) and set aside the delta rule's correction. Suppose the decay at step $i$ leaves a fraction $\alpha_i$ of the old state. Two steps that each leave half do as much forgetting as one that leaves a quarter. The fractions multiply, so we can measure elapsed time by adding up $-\log\alpha_i$ over the steps.
>
> In [the small learner we propose to build](https://github.com/lukstafi/deep-schema/blob/master/RESEARCH.md#three-time-scales), we can run the argument backwards. Let $s_i$ be the surprise at the next symbol, the negative logarithm of the probability the learner gave it, capped at eight. Advance a layer's clock by $c\,s_i$, with a different rate $c$ for each slow layer. Then the fraction of the old state carried straight through is $\alpha_i=e^{-c s_i}$. If the warning carries as much surprise as the thousand progress messages together, it advances the clock just as far.
>
> Now suppose a lookup makes the warning predictable. Which forecast should set the clock? We can try the forecast the learner makes before consulting its episodic memory and the one it makes afterwards. In the second case the warning may scarcely move the clock.

In CLA-1 the weights change too, even during deployment. Errors reach back a short way through the computation, and some parts keep [*eligibility traces*](https://lukstafi.github.io/notes/how-can-a-reward-train-a-neural-network.html#learning-values-from-experience), marks of recent activity that a later error can act on. The size of a weight change depends on how clearly the average proposed change stands out against its fluctuations.

Now there is a problem we met in [the memory essay](https://lukstafi.github.io/notes/how-llms-could-place-explicit-memories.html#staleness-returns). Suppose the learner stores the episode of the missing zeroes under a key it computes from the log. A month later the network that computes the keys has changed. Would it still file the episode under the same key? Link sidesteps the question by freezing the weights before the test. I could find no account of how CLA-1 addresses it.

Where might the lesson of the missing zeroes survive? The ongoing activity can still bear the imprint of the error. The episodic store can bring back the offending line in the log. The network that reads the catalogue can itself have changed. [*Where Experience Goes*](https://lukstafi.github.io/notes/where-experience-goes.html#a-ladder-of-stores) put these stores on a ladder. Constructor's [Figure 6](https://constructoragi.com/cla-1#fig6) takes two of them away.

To test the weights, the authors clear the recurrent state and the episodic memory. A fact given once in conversation has an advantage over a fact never given. The advantage grows as the model reads unrelated text. Were the other stores available during that reading? The account tells us what was cleared for the test and leaves that question open. In a second experiment, after the model reads Finnish fiction its prediction error on fresh Finnish falls by a reported 21 percent. Reading English fiction gives no such gain. The report leaves the measure of error unspecified. The recall graph gives neither an absolute scale for recall nor a count of how much intervening text “much later” amounts to.

The Finnish experiment tests [what carries over to new material](https://lukstafi.github.io/notes/what-breadth-reaches.html#the-long-timescale-integration-across-sessions). It leaves open how much of the gain one could get by learning the frequencies of letters and their neighbours. The fact result poses the harder puzzle for a theory of [consolidation](https://lukstafi.github.io/notes/how-llms-could-place-explicit-memories.html#consolidation). How does evidence given once get stronger with time, in a learner designed to discount isolated errors?

## A good memory can make a poor learner

Suppose the fact is that *zup* means green. The model has just read *zup* again and has to predict the colour. Its weights alone give green a probability of 0.2. A lookup supplies the old example and the probability rises to 0.99. The next word is indeed *green*.

How much will the weights learn? Take the simplest case. The lookup adds a number to each of the model's scores for the colours, and a softmax turns the sums into probabilities. For the score of the right colour, the push from the usual prediction loss is proportional to one minus its probability. Without the lookup the push is 0.8. With it the push is 0.01. The better the memory does its job, the less the weights have to do.

Now let the model that saw the example [teach a copy that did not](https://lukstafi.github.io/notes/who-teaches-the-weights.html#the-model-with-privileged-context-as-teacher). The teacher puts 0.99 on green and the pupil puts 0.2. Training the pupil to match the teacher gives its green score a push of 0.79. Almost the entire lesson is back.

These are two ways one might build a learner. Constructor gives too little detail to tell which effect prevails in CLA-1. The arithmetic shows why I would like to know. The same lookup can spare the weights a lesson or supply them with one.

In the example the learner saw *zup* again. In Constructor's experiment even that second occasion to use the fact needs explaining. What in the unrelated text prompted a lookup, if anything?

Here is an experiment one could afford on a much smaller model. Give it the fact once, then make copies of the entire learner, including the running statistics of its updates. Feed the copies the same unrelated text. Let one recall the episode as usual. In a second, block reads of that episode from the moment the conversation ends. In a third, let the episode be read and train a second prediction made without it to match the first. Record when the episode is actually recalled. At intervals, take fresh copies for testing. Clear the recurrent state and episodic store of each copy and switch off learning. That way the test itself never gives a learner a second look at *zup*.

If the second learner improves as much as the first, the delayed gain can do without further reads of that episode. Try clearing the traces and the running update statistics separately at the end of the conversation, with the same controls on facts the model was never told. The error the model made when it first saw *zup* might still be moving the weights a thousand words later. If the second learner falls behind, we have evidence that recall helped teach the weights. If it pulls ahead, we have caught a memory shielding them from error.

Then teach *twice* on other words. Ask for *twice zup*. Change *zup* to mean red and ask again. Ask also about *dax*, whose meaning never changed. These are [Ilija Lichkovski's tests of composition and revision](https://lukstafi.github.io/notes/where-experience-goes.html#what-the-benchmarks-can-and-cannot-see) in miniature. A gain on *zup* alone could be a stronger association. To gain on *twice zup*, the learner has to use that association in a combination it has never seen.

## What would have happened

There is another source of lessons in CLA-1. The learner acts. It watches people work, gets corrections in situations its own mistakes have led it into, and eventually works on its own. Constructor shows it writing C for a physical Raspberry Pi. The robots in the demonstrations are simulated.

The model learns several domains in parallel, so an old skill may keep getting practice. To measure [what it forgets](https://lukstafi.github.io/notes/who-teaches-the-weights.html#what-would-count-as-continual-learning), I would also want to see what happens when the practice stops.

An action earns credit by how much the learner's estimate of reaching the goal rises after the world answers it. If the chance was 0.3 before a test run and 0.8 afterwards, the action earns 0.5. This is a [temporal difference](https://lukstafi.github.io/notes/how-can-a-reward-train-a-neural-network.html#learning-values-from-experience) on a step with no intermediate reward and no discount. The eventual outcome teaches the forecast. A failed test can have the useful effect of revising it downwards. One can dispense with a programmer writing a rule for grading each step. One still needs to learn what counts as success.

Suppose the test passes. Running it may have told me that the leading zeroes were safe all along. Or changing the type of the column may have saved them. Either discovery can raise my forecast by half a point. The distinction matters when I open the next file.

In 2013, [reading Gary Drescher's *Made-Up Minds*](https://lukstafi.github.io/notes/drescher-made-up-minds.html), I [wanted to build a learner](https://github.com/lukstafi/deep-schema) around questions of the form “What would happen if I did this?” A single course of action gives fragments of answers to many such questions. Imagine a training exercise in which we toss a coin to decide whether to read a column of digits as strings or as integers. The learner sees one result for each column. Over many trials it can learn to predict what would happen under either choice. We can change the odds of the toss as the learner improves, provided we keep track of them and keep trying both choices. [*Learning About What You Do Not Do*](https://lukstafi.github.io/notes/learning-about-what-you-do-not-do.html#learning-off-the-policy) describes how. Constructor reports a forecast of success. I would like to give the learner a pair of forecasts for the two ways of proceeding.

I called the project DeepSchema. Thirteen years later we have a [research plan](https://github.com/lukstafi/deep-schema/blob/master/RESEARCH.md) for it. We propose to start with *zup* and a small recurrent network. Can we get the delayed gain in recall that Constructor reports? If we can, does it survive blocking the lookup? Does it survive clearing the momentum of the weight updates?

Then we give the learner a [workshop full of drawers](https://github.com/lukstafi/deep-schema/blob/master/docs/experiments.md#e3--the-drawer-and-the-alternative-action). Each drawer has two handles. In one workshop a red mark means the left handle opens the drawer, a blue mark the right. In the next workshop the convention may be reversed. The mark disappears before the learner pulls a handle unless it pays to keep the mark in view. How much is a second look worth to a learner that can remember the first? We can check its forecasts for both choices by making two copies of the workshop.

We can do the same with the catalogue. Give the agent two columns of digits and ask what will happen if it reads each as strings or as integers. Try both. In the column of part numbers, `007` and `7` name two different parts. In the column of quantities, `007` and `7` ought to add up to fourteen.

Now we can tell whether the agent has learned what an identifier is, or merely acquired a superstition about digits.
