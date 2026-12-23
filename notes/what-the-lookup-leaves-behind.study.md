---
title: "Study notes: What the Lookup Leaves Behind"
essay: what-the-lookup-leaves-behind
track: keeps-learning
reviewed-against: "8729b71"
requires:
  - {at: every-layer-a-store#selection-is-learned-retrieval, for: how a selector chooses what attention reads}
  - {at: filling-the-stores#selectors-cannot-learn-through-top-k, for: how full attention teaches a selector}
  - {at: who-teaches-the-weights#the-model-with-privileged-context-as-teacher, for: teaching a model with a copy that saw more}
  - {at: how-llms-could-place-explicit-memories#ten-million-tokens, for: finding keys by resemblance, strength: helpful}
  - {at: where-experience-goes#a-ladder-of-stores, for: where a lesson can survive, strength: helpful}
  - {at: how-can-a-reward-train-a-neural-network#learning-values-from-experience, for: how a later error can correct an earlier prediction, strength: helpful}
  - {at: learning-about-what-you-do-not-do#learning-off-the-policy, for: predicting what another choice would have led to, strength: helpful}
introduces:
  - {term: pooling before or after scoring, at: what-the-router-can-see, gloss: "Link summarizes keys and scores the summary. MiniMax scores individual keys and keeps the best score in the chunk", related: ["selector", "native sparse attention designs"]}
  - {term: compressing the index or the entries, at: what-the-router-can-see, gloss: "a reader can use a summary to find a passage and still read every original key and value in it", related: ["compressed sparse attention", "explicit memory"]}
  - {term: position in scoring and grouping, at: what-the-router-can-see, gloss: "even a router that ignores the rotation encoding position can group keys by where they occur", related: ["Latent Sparse Attention", "three placements of a memory"]}
  - {term: peak and total attention, at: the-teacher-reads-everything, gloss: "two targets for a selector, the largest weight in a chunk and the sum of the weights it receives", related: ["distilling a selector from the attention it replaces", "pooling before or after scoring"]}
  - {term: rewarding a lookup, at: a-reward-for-looking, gloss: "using the reward for an answer to train the choice of passages read in giving it", related: ["REINFORCE", "baseline and advantage", "peak and total attention"]}
  - {term: surprise as elapsed time, at: after-the-conversation-is-gone, gloss: "a slow layer can advance as far on one unexpected warning as on a thousand familiar messages", related: ["learned clock", "uneven writing", "learning from a lookup"]}
  - {term: delayed gain in recall, at: after-the-conversation-is-gone, gloss: "the advantage of having been told a fact grows while the learner reads unrelated text", related: ["ladder of stores", "λ-return and eligibility trace", "Complementary Learning Systems", "blocking recall during learning"]}
  - {term: learning from a lookup, at: a-good-memory-can-make-a-poor-learner, gloss: "a retrieved answer can spare the weights a prediction error or give an unaided prediction a target to match", related: ["self-distillation with privileged context", "consolidation as an M-step", "rewarding a lookup"]}
  - {term: blocking recall during learning, at: a-good-memory-can-make-a-poor-learner, gloss: "deny one learner access to an episode between exposure and test, then test both learners with the episode gone", related: ["explicit memory", "learning from a lookup"]}
  - {term: composition and revision, at: a-good-memory-can-make-a-poor-learner, gloss: "use a fact in a new combination, then change the fact and check which answers change with it", related: ["deflationary and substantive answers about consolidation", "revision that answers to fit"]}
  - {term: forecasts for alternative actions, at: what-would-have-happened, gloss: "predict separately what would follow each available choice, even when only one outcome will be observed", related: ["state value and action value", "general value function", "coverage condition", "schema mechanism", "learning from a lookup"]}
uses:
  - {term: selector, from: every-layer-a-store}
  - {term: compressed sparse attention, from: every-layer-a-store}
  - {term: learned clock, from: every-layer-a-store}
  - {term: distilling a selector from the attention it replaces, from: filling-the-stores}
  - {term: Latent Sparse Attention, from: how-llms-could-place-explicit-memories}
  - {term: stale keys, from: how-llms-could-place-explicit-memories}
  - {term: ladder of stores, from: where-experience-goes}
  - {term: self-distillation with privileged context, from: who-teaches-the-weights}
  - {term: REINFORCE, from: how-can-a-reward-train-a-neural-network}
  - {term: temporal-difference error, from: how-can-a-reward-train-a-neural-network}
  - {term: λ-return and eligibility trace, from: how-can-a-reward-train-a-neural-network}
  - {term: coverage condition, from: learning-about-what-you-do-not-do}
---

### The routine and the catalogue {kind=distinguish}

An agent names the routine that dropped the leading zeroes from Massachusetts postal codes. A month later it imports a catalogue without losing any zeroes. What would you take away before the second test? What second column would you add?

::: answer
Take away the log and any hint about Massachusetts. A column of part numbers tests whether the agent preserves the distinction between `007` and `7`. Add a column of quantities with the same two entries. A rule to keep every digit string as text saves the part numbers but gives the agent no reason to add the quantities to fourteen.
:::

### The next issue {kind=explain at=one-line-in-four-million-tokens}

The question names an issue and asks for the first exception in the next one. Why might two successive attention layers choose different passages? What can both layers always see?

::: answer
A first layer can find the title by its words. The next can use what the first read to look for the following issue and its first exception. The answer need share no words with the title. Link keeps the beginning of the log and a recent window in view at both layers. Only the choice from the intervening history has to be made afresh.
:::

### Where did the two threes occur? {kind=compute at=what-the-router-can-see}

One chunk contains keys $(3,0)$ and $(0,3)$. Another contains $(3,3)$ and $(0,0)$. Give both selectors those keys and use the query $(1,1)$. What does each chunk tell Link's router? What are the best dot products? At what point can Link tell the difference?

::: answer
In both chunks the coordinatewise minimum is $(0,0)$, the mean is $(1.5,1.5)$ and the maximum is $(3,3)$. Any projection of that summary gives the same result for both. MiniMax scores before pooling. The first pair of scores is $3,3$ and the second is $6,0$, so it prefers the second chunk. Link can see the difference when attention reads the original keys of a selected chunk. It cannot use that read to rescue a chunk the same layer has already passed over.
:::

### After the selector succeeds {kind=distinguish at=what-the-router-can-see}

A selector returns the passage containing an exception. Does it follow that the reader gets a separate key and value for each token of the exception? Compare Link with a compressed sparse attention layer of DeepSeek-V4-Pro. Put the passage far outside the recent window.

::: answer
Link compresses the index. Once a chunk wins, the reader gets all its original keys and values. In the DeepSeek layer the reader gets pooled entries for the distant passage. Even a perfect choice of passage cannot restore a distinction that the pooling lost.
:::

### Moving a line {kind=distinguish at=what-the-router-can-see}

Move an exception farther back in the log. Suppose for the moment that only its position and its neighbours change. Which part of the move can affect Link's router? How do SeerAttention-R and D-LSA treat position?

::: answer
Link scores on coordinates spared the position-dependent rotation. A move can still change which keys go into the chunk summary. SeerAttention-R also gives the summary the position of the first token in its chunk. D-LSA on Qwen-3.8-27B uses the unrotated coordinates, pools four neighbours and groups the results by resemblance within a larger block. Even in Link, attention gets the rotated coordinates back when it reads the chosen chunk.
:::

### Which passage did the teacher prefer? {kind=compute at=the-teacher-reads-everything}

One head gives a single word in passage A a weight of 0.30. Two heads each give a word in B a weight of 0.20. All other weights in those passages are zero. How do the teachers rank A and B? If these are the only two selectable passages, what fraction of Link's target goes to B?

::: answer
SeerAttention-R takes the peak across heads and positions. A wins by 0.30 to 0.20. Link adds the weights, so B wins by 0.40 to 0.30 and gets $0.40/0.70=4/7$ of the target. These weights come from the teacher's full read. The router has to predict them before it gets that read.
:::

### A reader outruns its teacher {kind=limits at=the-teacher-reads-everything}

Link beats full attention by 12.9 percentage points at one million tokens and 19.2 at four million. Which comparison better answers the objection that full attention suffered from stretching its position encoding beyond training? Why would you hesitate to treat the 1,024 questions at four million as independent trials?

::: answer
At one million the full reader uses the position encoding it trained with. A lead remains even there. At four million the questions share just eight logs. An especially confusing log can spoil many answers together. Link led on all eight, but the comparison leaves open how another sparse reader would have fared with the same training.
:::

### A fixed budget for reading {kind=derive at=the-teacher-reads-everything}

Double the length of a long log while keeping the chunk size and number of chunks selected per query fixed. About how much does the work of reading selected tokens grow over the whole log? How much does the work of scoring chunk summaries grow? Which bill does the tree in Latent Sparse Attention address?

::: answer
Twice as many queries each read the same number of selected tokens, so the first bill doubles. A query at position $t$ scores about $t/L$ summaries for chunk size $L$. Summing over the log gives about $n^2/(2L)$ scores for $n$ tokens, so the second bill quadruples. A tree lets the selector leave whole branches of summaries unscored. The original keys and values still take space.
:::

### Who earned the reward? {kind=case at=a-reward-for-looking}

Three attempts earn 1, 0 and 0. Subtract the mean reward of the other attempts from each. Which choices in Link get the resulting credit? Design a comparison that isolates the contribution of rewarding the reads.

::: answer
The three differences are $1,-1/2,-1/2$. Each grades both the chunks chosen and the words generated on that attempt. Start both runs from the same checkpoint and sample both kinds of choice in each. In one run omit the terms for the chunk choices from the policy gradient. Compare at the same training budget. A run that simply continues ordinary task training checks the value of spending the budget that way, but changes both kinds of credit at once.
:::

### A warning the learner expected {kind=compute at=after-the-conversation-is-gone}

In the proposed DeepSchema clock, a slow layer carries a fraction $e^{-cs}$ of its old state straight through a step. Let $c=1/2$ and let the next symbol have probability $1/16$ unaided and $1/4$ after a lookup. Neither surprise reaches the cap. Which forecast lets more of the old state through? How much of this calculation can we attribute to CLA-1?

::: answer
With $s=-\log p$ the fraction is $p^{1/2}$. The unaided forecast leaves a quarter and the assisted forecast leaves half. A successful lookup can slow the clock if the assisted forecast sets it. The fraction measures only the direct contribution of the old state. The candidate update can also depend on that state. Constructor says surprise sets the pace of the higher layers in CLA-1. It gives neither this equation nor the choice of forecast.
:::

### When was the store cleared? {kind=limits at=after-the-conversation-is-gone}

A learner is told a fact once. Its advantage over a control that never saw the fact grows as both read unrelated text. The testers clear recurrent state and episodic memory before each test. What does the delayed gain in recall tell us about where the lesson survived? What does it leave open about how it got there?

::: answer
The gain survives in the weights when the other two stores are gone. An episode could still have been retrieved during the intervening reading and helped change those weights. Or a correction set in motion at the first encounter could still be affecting them. Clearing a store just before the test cannot distinguish those histories.
:::

### A growing lead {kind=compute at=after-the-conversation-is-gone}

Suppose a learner recalls 60 percent of the facts it was told and guesses 40 percent of the controls. A week later the lead has grown to 30 percentage points. Give numbers consistent with a decline in recall. What would you ask to see alongside a graph of the lead?

::: answer
Recall could fall to 55 percent while correct guesses on the controls fall to 25 percent. Plot both rates separately against the amount of intervening text. The numbers here are invented. Constructor gives the advantage without an absolute scale for recall.
:::

### Yesterday's key {kind=explain at=after-the-conversation-is-gone}

The log is intact. A month later the learner cannot find the line it wrote down. How could you check for stale keys? Why does the same worry arise less sharply in Link's test?

::: answer
Take a copy of the learner and compute fresh keys for the same stored passages with its current weights. Compare retrieval under the same queries using the old and fresh keys. Recovery with fresh keys points to a mismatch between the reader and the old index. Link holds the weights fixed while it processes the test log. In CLA-1 the weights keep changing, and the account leaves the treatment of old keys open.
:::

### How much of the lesson can a lookup return? {kind=derive at=a-good-memory-can-make-a-poor-learner}

The right colour is green. Let $p$ be its probability unaided and $q$ its probability with the lookup. In the essay's additive example the push on the green score is the target probability minus the predicted one. Write the pushes for ordinary training without and with the lookup. Now let the assisted forecast teach the unaided one. How is the third push related to the first two? What if the episode is out of date and $q<p$?

::: answer
Ordinary training gives $1-p$ and $1-q$. Holding the teacher fixed, distillation gives $q-p$. That is exactly the difference between the first two pushes. For $p=0.20$ and $q=0.99$ the lookup costs the ordinary learner $0.79$ of the push and can give the pupil that much back. If $q<p$, imitation pushes the pupil away from green. The calculation gives the derivative of the loss with respect to one score, with the sign reversed. How much the network remembers next week remains to be measured.
:::

### Three copies after one conversation {kind=case at=a-good-memory-can-make-a-poor-learner}

Design the three runs with *zup*. A fourth copy is tested after every thousand words and then put back into training. What has gone wrong with that fourth run?

::: answer
Copy the entire learner, including the running statistics of its updates. Give all three the same intervening text.

- Let the first read the episode as usual.
- Block the second from reading it from the end of the conversation onwards.
- Let the third read it and train an unaided prediction to match the assisted one.

Record actual reads. At each checkpoint test a fresh copy of each learner with learning off, its recurrent state cleared and its episodic memory empty. Discard the test copies. Returning a tested copy to training risks giving it a reminder or carrying the test's changes to its stores into the next interval.
:::

### The blocked learner pulls ahead {kind=argue at=a-good-memory-can-make-a-poor-learner}

After a delay the learner denied the episode does better on *zup* than the one allowed to read it. Which explanation does that favour? Suppose instead that both improve equally. What would you clear next, and what control would you keep?

::: answer
Check the record of reads. If the learner with access retrieved the episode, the ready answer may have spared its weights a useful error. Check whether teaching the unaided prediction recovers the loss. Equal gains would show that the gain can occur without further reads of that episode. Clear eligibility traces and the running statistics of weight updates separately at the end of the conversation. Repeat each intervention on matched facts the learner was never told, so a general cost of resetting the learner does not pass for a lost lesson.
:::

### A word changes colour {kind=case at=a-good-memory-can-make-a-poor-learner}

Teach *twice* on other words. The learner answers *twice zup* with *green green*. Now teach it that *zup* means red. What three probes would separate a failure to revise the word from a failure to use its new meaning and from damage to an unrelated word?

::: answer
Ask for *zup*, *twice zup* and an unchanged word, *dax*. Green on the first probe suggests the revision failed. Red on the first and *green green* on the second show that the new answer has yet to carry over to the combination. A changed answer on *dax* reveals a cost elsewhere. Test on separate copies so one probe cannot supply the answer to another.
:::

### A test passes {kind=distinguish at=what-would-have-happened}

The forecast of success rises from 0.3 to 0.8 after a test passes. Compute the temporal-difference error with no intermediate reward and no discounting. Give two histories consistent with that number which call for different advice about the next import.

::: answer
The error is $0+0.8-0.3=0.5$. The test may have revealed that the importer already preserved zeroes. Or changing the column to strings may have saved them. Only the second history gives a reason to repeat the change. A forecast of success can rise by the same amount in either history.
:::

### The unused handle {kind=case at=what-would-have-happened}

In the workshop a learner always pulls the left handle on seeing red. Can a perfect record of those trials check its forecast for the right handle on red? Give one remedy during training and another available to the experimenter in a simulated workshop.

::: answer
The record gives no outcomes for the right handle on red. To meet the coverage condition, sometimes try each handle in that situation and record the odds as they change. For a direct check, copy the workshop before the choice and try a different handle in each copy. Keep the mark, the workshop convention and what the learner has seen fixed. Now both forecasts can be checked from the same starting point.
:::
