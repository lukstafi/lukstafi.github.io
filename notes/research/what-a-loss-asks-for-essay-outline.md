# What a Loss Asks For

Working outline, 31 December 2026. First of the three deep learning essays in [future post ideas](../../future-post-ideas.md). The examples, order and experiments below are proposals. The last section includes runnable checks of the coin example and the gradient steps.

*Possible subtitle.* Two forecasters agree on the odds. Give each one bit of memory and they disagree about what to remember.

## The question

[*What a Representation Keeps*](../what-a-representation-keeps.md#what-the-past-says-about-the-future) opens on a bit a good predictor must remember. Give the predictor a harder choice. Two differences matter to the next prediction, and it has room to keep just one. **Which difference is worth keeping?**

There are three occasions to ask what a loss does. Give the learner all the information and all the room it needs. What answer would earn the lowest average loss? Take some of the room away. Which mistakes will it accept? Now catch it in the act of learning. Which mistake will it work on next?

Use the same two losses for all three questions. Their answers agree once and differ twice. In the second half keep the loss fixed and change who supplies the examples and the targets. End with a regression that seems to have lost the very thing we wanted to generate.

## 1. Three coins, one bit

*Opening.* I have three coins. I pick one at random and show you its letter. In a moment I will toss it. By then the letter will be covered and you will have to give me odds on heads. You can leave yourself one mark on a piece of paper. Which coins will you mark?

| Coin | A | B | C |
|---|---:|---:|---:|
| Chance of heads | 1% | 25% | 55% |

Each coin is equally likely. Its bias is known. You choose the marking rule and the two forecasts in advance. No timing, pressure of the pencil or second look at the coin. A neural version has an encoder with two possible messages and a reader with one probability for each message. A single real-valued neuron would have room for all three letters.

Invite an answer before giving the price of an error. A and B are closest. B and C are both coins on which heads is quite plausible. Each consideration will win once.

**A reader who remembers everything.** Let $Y$ be 1 for heads and 0 for tails. Write $p$ for the actual chance of heads given the information at hand and $q$ for the report. The [bookmaker](../the-bookmaker-is-a-learner.md#paying-for-honesty) paid a score. Here the forecaster pays a loss. Use the binary Brier convention $(q-Y)^2$ throughout. Counting both outcomes as separate coordinates doubles it.

$$
R(q;p)=p\,\ell(q,1)+(1-p)\,\ell(q,0).
$$

Work out the excess over reporting $p$.

| Loss on one toss | Excess expected loss |
|---|---|
| $(q-Y)^2$ | $(p-q)^2$ |
| $-Y\log q-(1-Y)\log(1-q)$ | $p\log(p/q)+(1-p)\log((1-p)/(1-q))$ |

Natural logs. Derive the first by expanding the square. Differentiate the second to get $(q-p)/[q(1-q)]$. Both are uniquely minimized at $q=p$. This is strict propriety. A network predicting the next token plays the second game with more outcomes.

**Cover the letters.** Suppose the mark separates C from A and B. Among the unmarked tosses the chance of heads is 13%. Both rules therefore agree on the reader for this encoder. The same holds for every encoder. Give the reader time to wonder how the rules can possibly disagree.

## 2. The price of forgetting

Merging two coins with biases $a,b$ forces a common report $m=(a+b)/2$. The singleton pays no excess. Charge each of the two merged coins its own regret from §1, weighted by its original probability $1/3$. For the square this costs $(a-b)^2/6$. For the log it costs $[2H(m)-H(a)-H(b)]/3$, where $H$ is binary entropy in nats.

| Coins merged | Shared forecast | Extra Brier loss per toss | Extra log loss per toss |
|---|---:|---:|---:|
| A and B | .13 | **.00960** | .05148 |
| B and C | .40 | .01500 | **.03185** |
| A and C | .28 | .04860 | .14726 |

Read down each column. The two constant encoders also lose, since splitting off any coin here improves both scores. Complementing the mark changes nothing. We have exhausted the deterministic one-bit encoders.

**The square keeps C distinct. The log keeps A distinct.** A report of 13% for A puts thirteen times the true probability on heads. Under log loss it is worth making a larger error in percentage points elsewhere to avoid that mistake.

Both forecasters are perfectly calibrated. Among the tosses called 40%, four in ten really do come up heads in the long run. Yet the log forecaster always guesses tails if forced to pick the more likely face. The Brier forecaster guesses heads on C. Their error rates are 27% and $71/300$ respectively. Now offer a bet that pays one unit on heads and costs ten cents to enter. Only the log forecaster can decline A while taking B and C. Neither mark can answer every later question the other can answer.

**Figure 1.** Draw the three coins twice with the two different pairs circled. Underneath each drawing put its two forecasts. Reveal the bet after the reader has seen the classification result. A reliability diagram would put both sets of forecasts exactly on the diagonal.

**What generalizes.** Let $X$ be the input, $M=f(X)$ the message, $P=\Pr(Y=1\mid X)$ and $Q=\mathbb E[P\mid M]$. For any strictly proper binary loss, a free reader of $M$ reports $Q$. Write $H_\ell(p)=R(p;p)$ for the best attainable risk. The cost of keeping only $M$ is

$$
\mathbb E[H_\ell(Q)]-\mathbb E[H_\ell(P)].
$$

For the log this is $I(Y;X\mid M)$. For the square it is $\mathbb E[(P-Q)^2]$. Derive both. Every strictly proper loss agrees on which messages lose *nothing* about these odds. With finite risks, equality requires $P=Q$ almost surely. The losses can rank incomplete messages differently. This qualifies the claim in [*What a Representation Keeps*](../what-a-representation-keeps.md#not-enough-room) about the task deciding what has to survive. The choice becomes visible as soon as a perfect answer is out of reach.

Technical background for this calculation is [Reid and Williamson, *Information, Divergence and Risk for Binary Experiments*](https://arxiv.org/abs/0901.0356), §4.4.1, especially (27). Apply their reduction in risk inside each message. The coin choices and numerical comparison are worked examples for this outline. Make no novelty claim.

**Optional inset on fitting in the other direction.** Fix A and B together. Ordinary log loss averages $D_{\rm KL}(p_i\|q)$, using Bernoulli laws as shorthand. Reverse the arguments and the minimizer averages the *log odds*. Differentiate to get $\operatorname{logit}q=(\operatorname{logit}a+\operatorname{logit}b)/2$. That gives 5.48% in place of 13%. The reverse fit needs access to the target odds here. A single observed toss treated as a point mass would give infinite reverse KL for every interior forecast. This adds a calculation to the [two routes around the obstacle](../how-does-a-policy-improve.md#improving-a-distribution-without-throwing-away-the-prior) and gives a reason to care whether a teacher supplies probabilities or samples.

## 3. What can a single answer say?

A coin hides a coincidence. Its average outcome *is* its chance of heads. Change the values printed on the faces to $-2$ and $+2$. The mean $4p-2$ still gives back $p$. Now allow a third face, 0. A machine that always prints 0 and one that prints either extreme with equal probability have the same mean. Keep both machines for the close.

Hold the input fixed throughout. Ask what one report $a$ can tell us about the conditional law of $Y$.

- **Mean.** Expand $\mathbb E[(Y-a)^2]=\operatorname{Var}(Y)+(a-\mathbb E Y)^2$. The cross term vanishes. Later do this with the information at hand changing from example to example.
- **Median and quantiles.** Price underprediction at $\tau$ per unit and overprediction at $1-\tau$. Move the forecast a little to the right. The cost rises on outcomes to the left and falls on those to the right. At a minimum $F(a^-)\leq\tau\leq F(a)$. With the fair two-faced machine every number between the faces is a median. Move the chance of $+2$ to a quarter. The mean becomes $-1$, the median $-2$ and the 90th percentile $+2$.
- **Robustness.** Replace half the squared residual by its tangent line beyond distance 1 on either side (Huber loss). The estimating equation is $\mathbb E[\operatorname{clip}(a-Y,-1,1)]=0$. In the quarter case the answer is $-5/3$. Move the upper face farther away. Its pull has already reached its limit. Compare in a sentence with the [expectile in IQL](../how-does-a-policy-improve.md#weighted-regression-and-learning-from-a-fixed-dataset), where the two sides get unequal *quadratic* costs.

**An impossible request.** Can we pay for an honest report of variance alone? A point mass at either extreme must uniquely prefer 0. Averaging those two expected losses leaves 0 the unique winner, even though the equal mixture has variance 4. This rules out a single fixed loss on a scalar variance report and one observation for this family. Two repairs show precisely what the proof used. Ask for the first and second moments together, or use two conditionally independent draws and regress on $(Y_1-Y_2)^2/2$. The number of observations in a training example changes what can be learned directly.

[Gneiting, *Making and Evaluating Point Forecasts*](https://arxiv.org/abs/0912.0902), Theorems 2.8, 3.1 and 3.3, gives the convex-level-set obstruction, Bregman scores for the mean and quantile scores. Prove the little obstruction directly. Save the general characterization and its regularity assumptions for a note.

## 4. Which mistake moves the weights?

Go back to the coins. Suppose the reader has just predicted $q=.01$ and sees heads. Compare the two losses on the *same sigmoid output*, $q=\sigma(z)$. For this one observation,

$$
\frac{\partial\ell_{\log}}{\partial z}=q-Y,\qquad
\frac{\partial\ell_{\rm Br}}{\partial z}=2q(1-q)(q-Y).
$$

The derivatives are $-.99$ and $-.019602$. Multiplying a loss by a constant is cheap. Match the slopes at $q=.5$ by doubling the Brier loss. The ratio of magnitudes then varies as $4q(1-q)$, still only .0396 at .01. With both labels in the right proportions for coin A, the *expected* gradient of either rule is zero there. One surprising toss gives no evidence by itself that the forecaster has the wrong odds.

**One calculation explains two results.** For a smooth proper loss the line $R(q;p)$ in $p$ touches the concave curve $H_\ell$ at $q$. Draw that line before writing

$$
R(q;p)=H_\ell(q)+(p-q)H_\ell'(q),\qquad
\partial_z R=(q-p)\,[-H_\ell''(q)]\,\frac{dq}{dz}.
$$

The gap from the curve to the tangent is the Bregman divergence generated by $-H_\ell$. The same curvature that priced the missing bit in §2 weights the error during learning. For the log it cancels the sigmoid factor exactly. For the square it is constant. The link from score to probability gets a vote too. [Reid and Williamson, *Composite Binary Losses*](https://arxiv.org/abs/0912.3301), Corollaries 2, 3 and 11 and Theorem 4. Restrict derivatives to the interior.

**Figure 2.** Two tangent diagrams with the pair A, B and their midpoint. Beside them plot the two matched derivatives for a heads observation. The vertical gaps on the left give the two regrets, and the changing slope on the right explains why a global learning-rate adjustment cannot make the updates agree.

**Return to the moving kernel.** In [*How Far the Data Reaches*](../how-far-the-data-reaches.md#when-the-spectrum-moves) the identification of sharpness with the largest kernel eigenvalue was lost on switching to cross-entropy. Show the obstruction even with a fixed logit Jacobian $J$. For logits affine in the parameters the Hessian of average binary cross-entropy is $J^\top\operatorname{diag}(q_i(1-q_i))J/n$. Its nonzero spectrum is that of the correspondingly weighted Gram matrix divided by $n$. Confidence alone can shrink the curvatures with $JJ^\top$ unchanged. For nonlinear logits add the residual-weighted second derivatives of the logits. This explains a way the identification can fail. It does not derive the trajectory of a trained transformer.

**An experimental trap.** [Hui and Belkin](https://arxiv.org/abs/2006.07322), §5 and Table 9, remove softmax for their square-loss classifier and in some tasks rescale the target and its penalty. A raw score fitted to a one-hot target does not acquire a sigmoid derivative. Before citing a contest between two losses, draw the last layer of each network.

**A small check, run below.** Fit a single logit on 25 heads and 75 tails. Use full-batch descent on the average loss, the matched scales above and step size .25. Starting at a forecast of .01, reaching within one percentage point of .25 takes 116 steps under log loss and 549 under doubled Brier. Start instead at .5 and the counts are 59 and 70. These counts depend on the step and the starting point. Plot the four forecasts against steps. As a control, fit the probability directly with doubled square loss. At this particular step size one step takes it exactly to .25. Now double the weight of heads under log loss. The optimum moves to $2p/(1+p)=.4$. Faster movement and a different destination are experimentally distinguishable.

## 5. When a decision will do

A bet that pays one unit on heads and costs $c$ is worth taking if $p>c$. A single bet requires only a side of that threshold. A price announced *after* the forecast can put the threshold anywhere. This is why a report of the odds earns its keep.

- **A margin.** For a real score $s$ and labels $2Y-1$, hinge loss is $[1-(2Y-1)s]_+$. Between $-1$ and $1$ its conditional risk is $1+(1-2p)s$. Outside, one class has ceased to push. For $0<p<1$ away from a tie, the optimal score is just $+1$ or $-1$. Coin A and coin B now have the same ideal answer even with unlimited room.
- **A tempting inference.** Focal loss multiplies the negative log probability of the observed class by $(1-q_{\rm observed})^\gamma$. Easy cases fade. For the unweighted form and $\gamma>0$, the population optimum preserves the winning class but generally changes the odds. [Charoenphakdee et al.](https://arxiv.org/abs/2011.09172), Theorems 3 and 5. Distinguish this property from measured calibration on a finite test set.
- **An engineering choice.** If the price changes, one can keep the estimated odds and change the rule for acting. Reweighting the positive examples in §4 builds a particular choice into the reported number. Label smoothing changes the target in another way. Mixing a fraction $\epsilon$ of a fair coin into the labels moves the log-loss optimum to $(1-\epsilon)p+\epsilon/2$.

Keep this section short. The coin has now served as a forecast, a decision and a source of gradients. Change the experiment that produced the label.

## 6. Which example belongs here?

Play a stretch of speech. Offer two continuations. One actually came next. Where did the other come from? If only the continuation from the recording has the original speaker’s voice, that alone can give the answer. If the distractor comes from the same recording, that clue is much less useful. In both experiments the network pays cross-entropy on the index of the right continuation.

**Derive InfoNCE.** Given context $x$, draw one continuation from $p(y\mid x)$ and place it in a uniformly chosen slot $I$ among $K$ candidates. Draw the others independently from $r(y)$ with common positive support. Bayes' rule cancels the product of all the noise probabilities.

$$
\Pr(I=i\mid x,y_{1:K})=
\frac{p(y_i\mid x)/r(y_i)}{\sum_j p(y_j\mid x)/r(y_j)}.
$$

A softmax trained by negative log probability of $I$ has its answer from §1. An unrestricted optimal score is $\log p(y\mid x)-\log r(y)$ up to a context-dependent constant. [Van den Oord, Li and Vinyals](https://arxiv.org/abs/1807.03748), §2.3, equations (4)–(5), use the marginal for $r$. The same cancellation gives the formula here. Sampling without replacement or mining candidates jointly requires checking the sampling law again.

**Hold the positive data fixed.** Two possible sounds, U and V, follow a context with probabilities .8 and .2. Consider the trials on which the learner hears one of each. With a fair distractor, U has posterior probability .8 of being the real continuation. Change the distractor probabilities to .9 and .1. Now U has probability $4/13$, so V wins. It was the less likely continuation both times. The order reverses because the question was which sound came from which source. Allow duplicates in the sampling scheme and condition on seeing one of each.

**What happened in speech?** In the same paper, §3.1 and Table 2, a linear classifier on the learned features identifies speech sounds on LibriSpeech with 64.6% accuracy using mixed-speaker negatives and 65.5% using same-speaker negatives. Excluding the current sequence gives 57.3% and 64.6% respectively. Keep the small first difference. Changing the task can make a clue redundant and still leave it in the representation. A claim about losing speaker identity would need a speaker test for each variant.

**One batch of pictures and captions.** Draw a three-by-three table of scores $s_{ij}$ with matching pairs on the diagonal. [CLIP, Figure 3](https://arxiv.org/abs/2103.00020) asks for the correct column in each row and the correct row in each column. [SigLIP, Algorithm 1](https://arxiv.org/abs/2303.15343) asks nine yes-or-no questions with a shared bias. Add a constant to every score. The softmax answers stay fixed while the sigmoid answers move. With no information beyond the base rate the pair probability is $1/3$, so the optimal constant logit is $-\log 2$. The practical meaning of the learned bias is now visible. A second suitable caption can count as a negative in either scheme.

*Optional bridge to metric learning.* Give a triplet hinge loss $[m+s(x,y^-)-s(x,y^+)]_+$ beside two-candidate InfoNCE, $\log(1+\exp(s^- - s^+))$. They use the same comparison. Only the first goes silent at a finite margin. Cut this before cutting the two sounds.

## 7. Who gets to change the answer?

A hidden token supplies its own target. Choose the mask and the learner's information changes. Choose two crops and the learner must work out what they share. Now let the representation of one crop be the target for the other. What prevents both sides from agreeing on a constant?

**The value on the screen can stay the same while the update changes.** Take two scalar outputs $u,v$. Both $(u-v)^2/2$ and $(u-\operatorname{sg}(v))^2/2$ display the same number. Their updates use $(u-v,v-u)$ and $(u-v,0)$ respectively, where $\operatorname{sg}$ passes its argument forward and stops the derivative. In the second rule the target can still move between steps. A constant pair still scores zero. For a concrete use outside vision, recall [the attention selector](../filling-the-stores.md#selectors-cannot-learn-through-top-k) whose teacher could make itself easier to imitate.

[BYOL, Figure 2 and equation (2)](https://arxiv.org/abs/2006.07733) supplies a moving teacher. Show which branch has a predictor, where the normalized vectors are compared, how the views exchange roles and when the teacher's weights are averaged. Keep the averaging separate from stopping the derivative. With a fixed target law, an unconstrained squared-error predictor estimates a conditional mean. Normalizing the prediction to unit length restricts it to the direction of that mean when the mean is nonzero. Changing the teacher changes the problem again.

**One new comparison for [*Which World Model?*](../which-world-model.md#jepa).** Compare the two middle rows of the ablation. The earlier essay used only one of them. In [LeVLJEPA, Table 7](https://arxiv.org/abs/2607.00784v1), after 20,000 steps, direct matching with SIGReg reaches visual effective rank 170 and 2.56% ImageNet linear-probe accuracy. Predictors with stopped targets *without* SIGReg reach rank 161 and 14.36%. Similar effective ranks accompany very different uses of the features. Combining both gives 477 and 27.51%. The two middle rows change several things at once. They challenge rank as a sufficient diagnostic. They do not isolate the effect of stopping a gradient. LeVLJEPA has no moving-average teacher. Leave the wider JEPA argument to the earlier essay.

## 8. A second job for the bit

Go back to the mark. You still have to predict heads. A second reader now has to tell whether the coin was C. Each reader reports a probability and pays log loss. The second loss gets weight $\lambda\geq 0$.

- If the mark isolates C, the new task is free. The main task costs .05148 nats above its full-information minimum.
- If it isolates A, the second reader is uncertain on two thirds of trials, with even odds there. The combined excess is $.03185+\lambda(2/3)\log 2$.
- Isolating B incurs the same auxiliary cost and a higher main cost than isolating A.

At $\lambda\simeq .04248$ the two best marks tie. Increase the weight a little further and the bit changes jobs. In this model even a tiny change in an auxiliary weight near the tie can change the best representation discontinuously. Asking for perfect identification of C as a hard constraint would settle the choice outright. The discontinuity is a property of this discrete optimum. It predicts no sudden jump in an actual training curve.

**During training.** For two smooth losses on shared weights, write their gradients as $g,h$. After an ordinary step along $-(g+\lambda h)$ of size $\eta$, the first loss changes to first order by $-\eta(\lVert g\rVert^2+\lambda g^\top h)$. Opposing gradients can slow the first task while both tasks still improve. Use $g=(1,0)$ and $h=(-1,1)$ with $\lambda=.75$ to check both signs. [Yu et al., §2.3 and Algorithm 1](https://arxiv.org/abs/2001.06782) give a method that projects away conflicting components. Leave optimizer design to *What Makes a Network Trainable*.

*Optional sidebar on learning the weights.* Minimizing $L_1+\lambda L_2$ over $\lambda\geq0$ for $L_2>0$ simply sets $\lambda=0$. Have a Gaussian regression head learn a common variance $v$ instead. Its average negative log likelihood includes both $\mathrm{MSE}/(2v)$ and $(\log v)/2$. At positive MSE the optimum is $v=\mathrm{MSE}$. The normalization of a probability law supplies the price of asking for less precision. Return to §3. Learning the mean alongside the variance gave us more room to report.

## 9. An average that gives the game away

The two machines in §3 still tie at zero. Give the predictor one more observation. The machine produces $Y$ and we show the predictor $X=Y+\sigma Z$ with independent standard Gaussian $Z$ and known $\sigma>0$. Ask for $Y$ under the same squared loss.

For the machine that always prints zero the answer stays zero. For the machine that prints $-2$ or $+2$ with equal probability, the log odds of the upper face are $4x/\sigma^2$ by division of the two Gaussian densities. Hence

$$
\mathbb E[Y\mid X=x]=2\tanh(2x/\sigma^2).
$$

**Figure 3.** Show the two identical unconditional forecasts, then the horizontal line and the S-shaped curve. For a large noise level even the S flattens. At lower noise a small change in the observation can switch the preferred face. The training labels are still individual draws. An entire function of the noisy observation has replaced the one number we asked for before.

A last check against a tempting shortcut. Drawing $X$ from its true noisy distribution and returning this conditional mean once would almost surely give a value strictly between the faces. The generator should *never* do that. How can a succession of such predictions put the mass back on the two faces?

Stop there. [The Demon, §12.10](../the-demon-is-a-learner-mathematics.md#reversing-a-diffusion) already shows paths separating under the exact score. *How Noise Finds Its Way to the Data* can derive the score from the curve, then explain why averaging conditional velocities transports a population. For the handoff see [Song et al., equation (7)](https://arxiv.org/abs/2011.13456) and [Lipman et al., Theorems 1–2](https://arxiv.org/abs/2210.02747). Use the discrete faces as a limiting example when discussing continuous flows with smooth densities.

## Drafting and checks

Spend the space on the cost of a bit, the tangent calculation, the reversal between U and V and the two machines. If the essay runs long, move the reverse KL calculation, weighted Gram matrix and auxiliary-gradient example into boxes. The sections on margins and learned teachers can stay short. No separate JEPA survey. The first essay needs only a single noisy observation. Save paths, solvers and training at many noise levels for the second.

**Evidence.** The three-coin comparisons, two machines and two-sound reversal are calculations for the outline. The code below exhausts the coin partitions up to swapping the bit labels, using the actual per-outcome losses. The empirical numbers in §§6–7 are the papers’ results. The cited portions of the papers were inspected for this outline, including the two ablation tables, loss definitions, selected theorem statements and algorithms. No independent replication of those experiments or full proof review.

Run this block with Python 3. The numbers in §2 come from the first two columns of its output after the label. The third is the error rate when guessing the face.

```python
from math import exp, log

coins = dict(A=.01, B=.25, C=.55)

def risk(groups):
    brier = nll = error = 0
    for group in groups:
        q = sum(coins[i] for i in group) / len(group)
        for i in group:
            p = coins[i]
            brier += p * (1-q)**2 + (1-p) * q**2
            nll -= p * log(q) + (1-p) * log(1-q)
            error += p if q < .5 else 1-p
    return brier/3, nll/3, error/3

b0, l0, _ = risk(["A", "B", "C"])
cost = {}
for groups in (["AB", "C"], ["BC", "A"], ["AC", "B"], ["ABC"]):
    b, l, err = risk(groups)
    cost[groups[0]] = b-b0, l-l0
    print(groups[0], f"{b-b0:.5f} {l-l0:.5f} {err:.5f}")
assert min(cost, key=lambda k: cost[k][0]) == "AB"
assert min(cost, key=lambda k: cost[k][1]) == "BC"
print("auxiliary weight at tie", (cost["AB"][1]-cost["BC"][1]) / (2*log(2)/3))

def steps(start, doubled_brier):
    z = log(start/(1-start))
    for step in range(10000):
        q = 1/(1+exp(-z))
        if abs(q-.25) <= .01:
            return step
        z -= .25 * (q-.25) * (4*q*(1-q) if doubled_brier else 1)
    raise AssertionError("target not reached")

for start in (.01, .5):
    print(start, steps(start, False), steps(start, True))
```
