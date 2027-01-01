# How Noise Finds Its Way to the Data

Working outline, 31 December 2026. Second of the three deep learning essays in [future post ideas](../../future-post-ideas.md). The order, figures and mathematical companion are proposals. [The small experiments](noise-to-data-check.py) have been run. Results and limits below.

*Possible subtitle.* A network learns the average of many motions. How can following the average take us to all the right places?

## The question

[The loss essay](what-a-loss-asks-for-essay-outline.md#9-an-average-that-gives-the-game-away) ends on a machine that prints either $-2$ or $+2$ with equal probability. Show a predictor a noisy reading of the number and ask for its best estimate under squared loss. Almost surely the estimate is a number the machine never prints. A generator trained by squared loss ought to face the same difficulty.

**First surprise.** It can learn an average motion that carries the whole population correctly. Individual samples can change destinations in the process. **Second surprise.** Once we know how the population moves, we can put fresh noise back into the motion and still carry it correctly. **Practical consequence.** When the network and the solver make mistakes, different ways of doing this come apart.

Keep three objects visible in the figures. What does the cloud look like at each instant? Which dot in one picture became which dot in the next? What did we ask the network to predict? Let the answers separate one at a time. Teach straight-line flow matching first. Diffusion enters when we try to identify a sample across two pictures.

## Part I. Following an average

### 1. An impossible answer on every trial

Restate the small calculation so a reader can start here. Let $Y$ be the number printed, $Z$ independent standard Gaussian noise and $X=Y+\sigma Z$. The likelihood ratio of the two faces is $\exp(4x/\sigma^2)$. Under squared loss the best answer is

$$
m(x)=\mathbb E[Y\mid X=x]=2\tanh(2x/\sigma^2).
$$

Give the predictor every advantage. Feed it readings from the *correct* distribution of $X$. Every answer still falls strictly between the faces. Where has the missing variation gone? Expand the square from the first essay a second time.

$$
\operatorname{Var}(Y)=\operatorname{Var}(m(X))+\mathbb E[\operatorname{Var}(Y\mid X)].
$$

A good objection to meet immediately. Here we can recover the odds from $m(x)$ and toss a coin. We could even toss the original fair coin. The example gives us a known answer against which to test a method that has access only to sample pairs during training. A mean does not usually specify the conditional law.

**Make one change for the rest of the essay.** Give the printer a little jitter. Write $Y=2S+\delta E$ with $S=\pm1$ equally likely, $\delta=.25$ and $E$ a fresh independent standard Gaussian. These are the actual peaks in [the code for the Demon's Figure 4](../../scripts/figures/demon_is_a_learner.py#L283). Each face now has a width. An invertible smooth flow of a Gaussian cannot put positive probability on either of two points in finite time. With jitter we can check even the last instant. Without jitter the endpoint of our construction is a limit. The old tanh formula will reappear as the estimate of the *sign*, with the appropriate scaling.

### 2. Five ways to give the machine back its variation

One short spread. Give each method a sampling instruction and a training question. Use the same printed number where possible.

| Method | How to draw | What the learner needs |
|---|---|---|
| Autoregression | Record the reading as digits. Draw each digit given the prefix. | A conditional probability table at each position, learned by the log score. State the precision. |
| Latent variables | Draw a hidden cause, then draw a reading given the cause. Here the sign makes a perfect latent variable. | In a VAE an encoder approximates the posterior during training. At generation time the prior supplies the latent. Recall [the image example](../how-does-a-policy-improve.md#the-different-jobs-of-a-world-model). |
| Change of variables | Give a Gaussian draw the same percentile among the readings. | A reversible transformation. Its local expansion determines the density by the Jacobian formula. |
| Energy model | Propose moves and use relative plausibility to explore the two peaks. | Learn energies up to an additive constant. A sampler can spend a long time on one peak. Recall [the Boltzmann machine](../the-demon-is-a-learner-mathematics.md). |
| Adversarial learning | Transform a noise draw with a generator trained against a discriminator. | In the original logistic game with equal priors the ideal discriminator reports $p_{\rm data}/(p_{\rm data}+p_{\rm gen})$. Return briefly to the source-identification game in the loss essay. |

These are overlapping choices. A latent image generator can use a flow to draw its latent and an autoregressive model to encode a prompt. Spend the time on the third row. In one dimension, sorting the samples tells us the transport. What could replace sorting in a space with a million coordinates?

### 3. Draw the lines, then throw the pairs away

Use **generation time** $t$ throughout, 0 for noise and 1 for data. Independently draw $Z$ and $Y$. Join them by a line,

$$
X_t=(1-t)Z+tY,\qquad \dot X_t=Y-Z.
$$

A training example is easy to manufacture. Draw a time, compute the point on the line and give the network the point and the time. Keep the endpoints hidden. Train on $\|v_\theta(t,X_t)-(Y-Z)\|^2$. At generation time draw new noise and solve $\dot U_t=v_\theta(t,U_t)$. Training can sample a point directly. Generation has to discover where to ask the next question.

| One training update | One generated sample |
|---|---|
| Draw a batch of independent triples $(Y,Z,t)$, with $t$ uniform on $[0,1]$. | Draw $u$ from the standard Gaussian. Choose $N$ steps. |
| Form $x=(1-t)Z+tY$ for each triple. | For $i=0,\ldots,N-1$, evaluate the network at $(i/N,u)$. |
| Differentiate the average squared error against $Y-Z$ and update the weights. | Replace $u$ by $u+v_\theta(i/N,u)/N$ each time. Return the last $u$. |

**What happens at the crossing?** At $t=1/2$, the line from $-2$ to $+2$ and its opposite both pass through zero. Their velocities are $+4$ and $-4$. The pairing was useful for producing a training label. A particle passing through an ordinary point of the cloud has no access to its particular pairing. Apply the conditional-mean calculation from [§3 of the loss essay](what-a-loss-asks-for-essay-outline.md#3-what-can-a-single-answer-say). The population answer is

$$
v(t,x)=\mathbb E[Y-Z\mid X_t=x].
$$

At the center symmetry gives zero. Wouldn't everything pile up there? Look first at what a single Euler step actually does. Since $v(0,z)=-z$, a step of length 1 takes *every* sample to zero. The continuous motion sends half the samples toward each peak. What happens between the two endpoints? Keep this failed sampler in the experiment.

**Figure 1.** A few independent straight lines over a shaded time series of the densities. Alongside, draw paths of fixed percentile through *the same shading*. Track the 75th percentile. It starts by moving left, though it ends near the center of the right peak.

| $t$ | 0 | .25 | .50 | .75 | 1 |
|---|---:|---:|---:|---:|---:|
| 75th percentile | .67449 | .62719 | 1.00007 | 1.50000 | 2.00000 |

The true path turns. It begins with velocity $-.67449$ and already has velocity $+.51958$ at a quarter of the way through. Read the two drawings as alternative assignments of identities to the same sequence of clouds. Do not use the isolated two-line crossing as a proof. A distribution with just those two lines would develop a singularity at the crossing.

### 4. What crosses a boundary

Fix a point $x$. Count how much probability is to its left. What changes the count is the **net** traffic across $x$. A right-moving and a left-moving particle can cancel in that count. Density times mean velocity gives exactly that traffic. Write $F_t$ for the cumulative distribution and $p_t$ for the density.

$$
\partial_t F_t(x)=-p_t(x)v(t,x),\qquad
\frac{d}{dt}F_t(U_t)=-p_t(U_t)v(t,U_t)+p_t(U_t)\dot U_t=0.
$$

This proves the percentile prescription for our smooth positive densities with vanishing flux at infinity. It explains how particles following an average velocity keep both peaks. A particle in the lower half stays in the lower half. With independent training endpoints it had an even chance of being paired with either sign.

**Why it works beyond a line.** Replace the count by any smooth compactly supported test function $f$. Differentiate its population average along the training lines and condition on the point.

$$
\frac{d}{dt}\mathbb E f(X_t)
=\mathbb E[\nabla f(X_t)\cdot\dot X_t]
=\int \nabla f(x)\cdot v(t,x)\,p_t(x)\,dx.
$$

Integration by parts gives $\partial_t p_t+\nabla\cdot(p_t v)=0$. This is the continuity equation. The generated flow solves the same equation with the same start. Invoke uniqueness where justified, for example for smooth velocities with an integrable spatial Lipschitz bound and suitable growth. The mixture below has bounded coefficients on the closed interval. In several dimensions the equation fixes a divergence. One can add circulation with $\nabla\cdot(p_t w)=0$ and keep the same densities.

**Two facts to separate.** The squared loss against an individual line exceeds the corresponding loss against the mean field by the expected conditional variance of the labels. That difference is independent of the network. This licenses the *training* shortcut. Conservation and uniqueness license *sampling*. See [Lipman et al., equations (8)–(9) and Theorems 1–2](https://arxiv.org/abs/2210.02747) and [Liu, Gong and Liu, Theorem 3.3 and equation (10)](https://arxiv.org/abs/2209.03003). The former paper also uses endpoints with a little residual noise. Specify which endpoint each calculation reaches.

**Where the straightness went.** Pair $Z$ with $T(Z)=F_1^{-1}(\Phi(Z))$ instead. This increasing pairing is the one-dimensional quadratic optimal transport. Its interpolating lines never cross. Knowing the point and time now identifies the whole line. With the exact field even a single Euler step from 0 works. In one dimension the first exact flow has already produced this pairing, so training again on its endpoints can straighten the paths. This is a particularly simple case of *reflow*. An independent pairing with straight conditional lines need not minimize the transport cost between the two populations. Keep that distinction when discussing the conditional optimal transport paths in Lipman et al. and the convex cost comparison in Liu et al., Theorem 3.5.

## Part II. Putting the noise back in

### 5. Four questions about the same point

Generalize the drawing to $X_t=a(t)Y+b(t)Z$, still with **independent** standard Gaussian $Z$. The re-pairing at the end of §4 would break this independence. Write $m=\mathbb E[Y\mid X_t=x]$, $e=\mathbb E[Z\mid X_t=x]$ and $s=\nabla_x\log p_t(x)$, the score in the coordinates of the sample. Differentiate the Gaussian mixture under its integral. The derivative of each component contributes its own displacement divided by minus its variance. Dividing by the mixture density turns the weights into posterior probabilities.

$$
s=\frac{a m-x}{b^2}=-\frac{e}{b},\qquad
x=a m+b e,\qquad v=\dot a m+\dot b e.
$$

Teach the conversion by solving two linear equations. For $D=\dot a b-a\dot b$,

$$
m=\frac{b v-\dot b x}{D},\qquad e=\frac{\dot a x-a v}{D}.
$$

Use the interior where $a,b,D$ are nonzero. The formulas survive a change of units but can be ill-conditioned near an endpoint. For the straight line they reduce to $m=x+(1-t)v$ and $e=x-tv$. One Euler step from time $t$ all the way to the end is exactly the posterior mean. Now we can say why that shortcut in §1 failed.

**One solvable example for the figures and the code.** Put $\mu=2a$, $d=a^2\delta^2+b^2$ and $r=\tanh(\mu x/d)$. The cloud is an equal mixture of two Gaussians with means $\pm\mu$ and variance $d$. First work within a component, then average over its sign.

$$
r=\mathbb E[S\mid X_t=x],\quad s=-\frac{x-\mu r}{d},\quad
v=\dot\mu r+\frac{\dot d}{2d}(x-\mu r).
$$

The term in $\dot\mu$ carries the centers. The other changes the spread. The check differentiates the independently inverted mixture CDF in time and compares the resulting speeds with this formula at 2,048 percentiles.

**The same information can carry a different price.** Derive the identity for a per-example target $V=\dot aY+\dot bZ$. If the network outputs $\hat v$ and we convert its answer as above, then

$$
\|\hat e-Z\|^2=\frac{a^2}{D^2}\|\hat v-V\|^2,\qquad
\|\hat m-Y\|^2=\frac{b^2}{D^2}\|\hat v-V\|^2.
$$

On the line, noise prediction weights velocity errors by $t^2$ and clean prediction by $(1-t)^2$. With enough room and strictly positive weights almost everywhere in time the pointwise winners agree. A shared finite network must decide where to spend its capacity. This is the missing bit of the first essay again. Directly training different output heads can also change the available functions. Isolate weighting first.

### 6. A film that can be run backward

Return to [*The Demon Is a Learner*, mathematics §12.10](../the-demon-is-a-learner-mathematics.md#reversing-a-diffusion). For this calculation give the noising experiment its own clock $u$ and run it for $T=3$. The forward Ornstein–Uhlenbeck process is

$$
dX=-X\,du+\sqrt2\,dW_u,\qquad X_0=Y.
$$

At any *one* time its law is that of $e^{-u}Y+\sqrt{1-e^{-2u}}Z$. Reusing one $Z$ across times gives smooth interpolating curves in the interior. The diffusion continually draws fresh increments. The same formula for a snapshot supplies training examples for both. It says nothing by itself about which later point belongs to which earlier one.

Use elapsed reverse time $\tau=T-u$ and abbreviate the score of the current density by $s$. Substitution into §5 with $a=e^{\tau-T}$ and $b=\sqrt{1-a^2}$ gives the probability-flow velocity $x+s$. Put it beside the reverse diffusion.

| Motion toward the data | Drift | Brownian coefficient |
|---|---|---|
| Probability-flow ODE | $x+s$ | $0$ |
| Reverse OU diffusion | $x+2s$ | $\sqrt2$ |
| A family with the same densities | $x+(1+\epsilon)s$ | $\sqrt{2\epsilon}$ |

Here $\epsilon\geq0$ can depend on time alone. Explain the extra score by writing out the density equation. The extra drift contributes $-\epsilon\nabla\cdot(p s)$, the added noise contributes $+\epsilon\Delta p$, and the two cancel because $p s=\nabla p$. This check proves equality of the snapshots under uniqueness. Identifying the second row as the actual reversed path law uses diffusion time reversal. Cite [Song et al., equations (6), (7) and (13)](https://arxiv.org/abs/2011.13456) and [Albergo, Boffi and Vanden-Eijnden, Theorems 6–8 and Corollary 10](https://arxiv.org/abs/2303.08797). Their clocks and conventions differ.

**Figure 2.** Put the deterministic and noisy return trips over the same density contours. Color by *starting* sign and inspect the colors at the end. Under percentile transport no sample changes sign between the endpoints. Under reversed OU about 46% do. The two endpoint histograms alone cannot tell us which movie we watched.

**A check without a time discretization.** At $u=3$ use the actual Gaussian mixture, with residual centers $\pm2e^{-3}$, for both starts. The earlier figure used the equilibrium Gaussian as an approximation. For the ODE match percentiles. For the SDE draw the original sign conditional on the final noisy reading, then the original reading conditional on both by Gaussian regression. This samples the two endpoints of the reversed process. With 100,000 starting quantiles we got 0% and 46.131% opposite signs. The analytic probability of disagreeing with the *component* sign is $\Phi(-2e^{-3}/\sqrt{d})\simeq .46030$. Replacing the component sign by that of the clean reading changes the probability by at most $\Phi(-8)$. This measures endpoint disagreement, not how often a Brownian path crosses zero. The full path drawing remains to be made.


### 7. What happens at a finite step?

Use a short table of noise levels. Number them in the direction of **corruption**, $k=0$ clean through $K$ noisy. With fresh independent noise at each step, take $X_k=\sqrt{\alpha_k}X_{k-1}+\sqrt{1-\alpha_k}\,Z_k$. Two substitutions show why the product $\bar\alpha_k=\prod_{j=1}^k\alpha_j$ appears. The training draw has the same conditional law as

$$
X_k=\sqrt{\bar\alpha_k}Y+\sqrt{1-\bar\alpha_k}Z.
$$

Train to predict this aggregate noise. To draw the previous state, [Ho, Jain and Abbeel, Algorithms 1–2 and equations (11)–(14)](https://arxiv.org/abs/2006.11239) use a Gaussian reverse step centered at

$$
\hat\mu_k=\frac{1}{\sqrt{\alpha_k}}\left(x_k-
\frac{1-\alpha_k}{\sqrt{1-\bar\alpha_k}}\,\hat e_k\right).
$$

Derive the mean by conditioning on $Y$ first. At finite step size the exact reverse transition given $x_k$ alone can be a mixture. Even a perfect noise estimate gives only its mean here. With a Gaussian reverse model we still have to choose a variance. The simplified noise loss changes the weighting of the variational bound.

**A deterministic alternative.** In [DDIM, equation (12)](https://arxiv.org/abs/2010.02502) turn off the added noise. At a less corrupted level $j$, use the current estimates in $x_j=\sqrt{\bar\alpha_j}\hat m_k+\sqrt{1-\bar\alpha_j}\hat e_k$. The estimates change at the next evaluation. For linear $a,b$ this reuse of the two estimates is exactly an Euler step of the velocity in §5. For curved schedules replacing the coefficients by their tangents gives Euler only to first order. Different finite samplers can share a network.

**A schedule has several jobs.** Show one noise level on four rulers. The coefficients set the signal and noise scales. The training distribution over times decides how often we see them. The loss weights decide what we pay there. The sampling grid decides where we spend network evaluations. Doubling training density in an interval and halving its weight, with normalization handled, can preserve the expected objective and change the variance of the gradients. The solver never sees those training examples. Use [Nichol and Dhariwal, Figures 3 and 5](https://arxiv.org/abs/2102.09672) to motivate looking at where the schedule spends time.

## Part III. When the answers part company

### 8. A better solution of the wrong equation

**Question for the reader.** I give the sampler eight times as many calls to the same trained network. It follows the predicted motion more closely. Must its samples improve?

[Our pilot](noise-to-data-check.py) holds the target distribution fixed and varies three things. Use the line and the quarter circle $(a,b)=(\sin(\pi t/2),\cos(\pi t/2))$. For each, train a network to output velocity with either uniform weighting or the weighting induced by noise prediction in §5. Normalize the latter to have average one, giving $3t^2$ on the line and $2\sin^2(\pi t/2)$ on the arc. Draw times uniformly. Keep the output parameterization fixed. Vary the number of Euler steps after training.

Measure how far the generated percentiles lie from the correct ones on average, in the units printed by the machine. In one dimension this estimates Wasserstein distance $W_1$. Use 2,048 equally spaced midpoint quantiles of the starting Gaussian and sort the outputs. The reference quantiles come from inverting the mixture CDF. A collapsed sample at zero scores about 2. Check the implementation first by feeding the same sampler the analytic velocity from §5.

| Path and field | 1 call | 4 calls | 16 calls | 128 calls |
|---|---:|---:|---:|---:|
| Line, analytic | 2.000 | .164 | .0445 | .0057 |
| Line, learned, velocity weighting | 1.854 | .285 | .1233 | .1133 |
| Line, learned, noise weighting | 1.710 | .256 | .0822 | .0828 |
| Arc, analytic | 1.207 | .086 | .0164 | .0021 |
| Arc, learned, velocity weighting | 1.206 | .194 | .0924 | .0802 |
| Arc, learned, noise weighting | 1.232 | .177 | .0733 | .0655 |

Learned entries are columnwise medians of three paired seeds. The two hidden layers have 32 units each with SiLU activations. Adam took 3,000 steps at .003 on batches of 512 fresh examples. Within each seed the four runs share initialization, data, noise and times. The analytic rows still incur integration error. The one-step arc result has a simple check. At time zero its true mean velocity is zero, so one Euler step returns the starting Gaussian.

**The result worth showing.** Inspect the line with noise weighting, seed 1, selected after seeing the runs. Compare each answer also to a fine numerical solution of *the learned field*, using the explicit midpoint method with 1,024 steps.

| Euler steps | Distance to learned flow reference | Distance to data |
|---|---:|---:|
| 16 | .05131 | .05751 |
| 128 | .00647 | .08977 |

The reference itself is .09531 from the data. Switching the reference to 512 midpoint steps changes its distribution by about .0000016. Some of the error in the coarse solution compensated for error in the learned field. Here the less accurate integrator made a better generator. With one call even the crude learned line beats the analytic line, whose first step we know collapses. This is a reason to keep both controls when comparing generators.

**Figure 3.** Two pairs of points joined from 16 to 128 steps for that one network. Put the other seeds in thin lines or show their values alongside. Across all twelve trained networks, 128 Euler steps brought the generated distribution closer to the fine solution than 16 did. Eleven times this also brought it closer to the data. The exception is the run above. Doubling the grid to 4,096 quantiles in that run gives distances to data of .05753 and .08986. The pilot supplies a counterexample to monotone improvement. Three seeds and two hand-picked paths cannot rank training recipes.

**An image-scale comparison to read carefully.** [Esser et al., §5.1, Tables 1–2](https://arxiv.org/abs/2403.03206) vary the distribution of training times. Their rectified flow with logit-normal parameters $(.50,.60)$ has average rank 1.00 in the 50-step comparison and 8.50 in the five-step comparison. Those are ranks from a joint comparison using FID and CLIP scores across settings. They concern where a method places relative to competitors. They do not establish that our error cancellation explains their result. Their $t$ runs in the opposite direction to ours.

### 9. Where the words enter the picture

Follow one text-conditioned image through both loops. In [Rombach et al., §§3.1–3.3](https://arxiv.org/abs/2112.10752) a pretrained encoder compresses an image into a spatial array. The training pair lives there. A U-Net reads the noisy array and consults text through cross-attention. At generation time the decoder turns the final array into pixels. An autoencoder round trip on a real image tests what was already lost before the generator learned anything. In [Esser et al., Figure 2 and §4](https://arxiv.org/abs/2403.03206) the image becomes a sequence of latent patches. Text and image have separate weights and meet in joint attention. Mark what changed in the architecture and what changed in the training path on separate drawings.

**Guidance changes the question.** Drop the condition on a fraction of training examples. At inference combine predictions from the same network with and without the words,

$$
v_g=v_{\varnothing}+g(v_c-v_{\varnothing}).
$$

At $g=0$ ignore the condition. At 1 use the conditional prediction. Above 1 extrapolate. [Ho and Salimans, Algorithm 2 and equation (6)](https://arxiv.org/abs/2207.12598) use noise prediction and $g=1+w$. The affine conversion in §5 commutes with the combination. Count the two predictions when quoting sampling cost.

**A second trap that survives perfect training.** At a fixed time the guided score is the gradient of the log of $p_t(x\mid c)^g p_t(x)^{1-g}$ wherever these densities are positive. Do these powered densities evolve according to the guided motion? Work out a variant of [Bradley and Nakkiran, §3.1](https://arxiv.org/abs/2408.09000). Draw $C$ and $E$ as independent standard Gaussians. Let $Y=C+E$ and condition on $C=1$. Their example uses $C=0$. The shift here also lets us see the mean move.

The unconditional and conditional variances are 2 and 1. With $g=2$ the powered endpoint density is proportional to $p(y\mid 1)^2/p(y)$, a Gaussian with variance $2/3$. Along the line the marginal variance for an endpoint variance $j$ is $d_j=(1-t)^2+jt^2$. Its velocity has slope $\dot d_j/(2d_j)$ by Gaussian regression. The guided slope is twice the conditional slope minus the unconditional slope. Integrating twice that slope gives the change in log variance, so the actual guided ODE ends with variance $1^2/2=1/2$. The script gives .49993 at 20,000 Euler steps. The mean is about 1.623, compared with $4/3$ for the powered density. At scales 0 and 1 it recovers 2 and 1 to within .001. Each instantaneous score has an interpretation. We still have to check that the proposed sequence of densities obeys the equation of motion.

### 10. A hand can go around either side

Return to [the two routes around an obstacle](../how-does-a-policy-improve.md#improving-a-distribution-without-throwing-away-the-prior). With demonstrations on both sides, direct least squares on the entire maneuver can send the hand into the obstacle. A flow policy instead predicts a motion through the space of possible maneuvers. It averages velocities at *the current noisy maneuver*. The generated maneuver can still be unsafe. Draw the two clocks so a bend in the generative path cannot be mistaken for a turn of the wrist.

[Physical Intelligence, π₀, §IV, p. 5](https://arxiv.org/abs/2410.24164) makes this literal. Each target contains 50 successive controls. A noisy version of the entire chunk is refined in ten Euler steps conditioned on images, an instruction and the robot state. The training target is the clean chunk minus the sampled noise. Use the paper's explicit sampling expression $\tau A+(1-\tau)\epsilon$ for the drawing. Its conditional covariance is $(1-\tau)^2 I$ even though the neighboring Gaussian notation prints $(1-\tau)I$.

**Fill the hole in [the POCO discussion](../how-does-a-policy-improve.md#recent-agents-bring-the-constructions-together).** Write the supervised loss left inside that essay's weighted update, using [POCO, equations (6)–(8)](https://arxiv.org/abs/2604.01860). For a state $c$ and fixed chunk $y$ it is

$$
\ell_\theta(c,y)=\mathbb E_{t,Z}
\|v_\theta(t,(1-t)Z+ty,c)-(y-Z)\|^2.
$$

A critic can change which completed chunks are emphasized. The loss still judges a whole velocity field. Here is a test of the likelihood approximation in equations (18)–(20). In one dimension compare $v_0=0$ and $v_1=k(2t-1)$ independent of position. The second takes every point out and back. Both leave the initial Gaussian unchanged at the endpoint and hence have identical final log density everywhere. Yet at *every* fixed target $y$ the second adds $k^2/3$ to the supervised loss under uniform independent $t$. The cross term integrates to zero. No parameter-independent offset makes these losses equal to negative log likelihood in general. This says nothing against the empirical utility of the approximation.

**Closing image.** Two lines in the training picture crossed. The average velocity kept track of the net traffic across each boundary. It let us discard the original pairings. Return to the 75th percentile, which first went left and ended up at the right peak.

## What belongs in a companion

1. **Transport.** Give the one-dimensional quantile proof with boundary terms, the weak equation in several dimensions, and the regularity needed to identify a flow. Derive $d\log p_t(U_t)/dt=-\nabla\cdot v(t,U_t)$ and connect it to likelihood and the POCO example. Separate couplings, rectification and optimal transport.
2. **Scores and clocks.** Work out Gaussian conditioning, singular endpoints, the reverse-time sign convention, the Fokker–Planck cancellation and the general stochastic interpolant $I(t,X_0,X_1)+\gamma(t)Z$. In [Albergo et al., Definition 1 and §2.2](https://arxiv.org/abs/2303.08797) the added $Z$ is independent of the paired endpoints. Here our Gaussian source itself supplied the independent noise. Track which derivative can be estimated in each construction. Leave likelihood bounds out unless their specific assumptions are checked.
3. **Numerics.** Give the reverse DDPM posterior conditional on clean data, the DDIM step, error weights under changes of target and time, the OU endpoint sampler and the guidance counterexample. Compare additional solvers at equal numbers of field evaluations. A midpoint step costs two.
4. **Optional discrete coda.** Hide each token until an independent uniform reveal time. Conditional on still being masked at $t$, its chance of being revealed by $t+h$ is $h/(1-t)$. On reveal draw from its posterior given the visible context. The role of current is played by rates of probability transfer between strings. [Gat et al., equation (24), Proposition 5 and the masked case](https://arxiv.org/abs/2407.15595) give the connection to cross-entropy. Several simultaneous independent reveals can miss correlations. For two identical hidden bits, revealing both from fair one-bit marginals makes them disagree half the time. Give this a box or leave it for a language essay.

## Drafting and source record

Give the most room to the percentile that turns, the cancellation in the density equation and the solver that gets worse as it gets better. The generative families need one spread. The guided Gaussian and the POCO round trip can go to the companion if the main line gets crowded. Keep the two clocks for the robot in the main text.

The cited passages of the primary papers were checked for this outline, including the theorem statements, the short transport argument of Liu et al., the training and sampling equations, the Esser comparison tables and the action-chunk recipe. This was a targeted reading. The broad comparison in §2 is a proposed teaching sequence. Check original historical sources for that spread when drafting. No full proof audit or replication of image or robot training.

Run the checks from the site root with `uv run --python 3.13 notes/research/noise-to-data-check.py`. The script pins its dependencies. The pilot used CPU training on this host. The calculations and tables above are available for planning figures. No figures or companion have been drafted.
