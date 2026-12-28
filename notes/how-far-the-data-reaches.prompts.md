# Prompts for How Far the Data Reaches

*The human-side prompts that developed and steered the draft, in conversation order, from seven sessions between 27 November and 28 December 2026. Assistant responses, button replies, short approvals, interface metadata, and the briefs that one Claude session wrote for another are omitted. The same prompts steered the essay's [mathematics page](how-far-the-data-reaches-mathematics.html). The research record, with what was read in each source, is in the repository under [notes/research](https://github.com/lukstafi/lukstafi.github.io/tree/main/notes/research), in the files whose names begin with `deep-learning-theory`. "[…]" marks a prompt quoted in part.*

## The seed (27 Nov 2026)

I have a rough idea about how to progress. The next essay to be written is the Ruliad geometry one. Then the renormalization one. Then the interpretability synthesis. Then agency and personhood. Then minds in the Ruliad. Then the ethics one. What do you think? This is tentative and can be changed depending on my inclinations in the moment.

Start the renormalization dossier, thanks! […]

Teaching the renormalization group is a value of its own if we can make any use of it. For scope within the theory essay, I had in mind things like the neural tangent kernel, possibly some results from optimization theory, explaining why and to what degree old-school machine learning theory seems outdated (VC dimension, PAC etc.).

Is the mashup of deep learning theory and metaphysics a winning move or a hazard?

We could fold the metaphysical implications into the Ruliad physics essay. That's already in progress but could land right after the machine learning theory one.

I've given the renormalization session a go at deriving the spine it proposed.

Adopt the spine […]

## Classical learning theory (30 Nov 2026)

I seeded this session with VC and PAC, but is that most that there is to classical learning theory?

Yes, fold in the roots. We have the statistical mechanics connection in earlier essays, including the math companion.

Add the Barron sentence […]

We could move some more parts to the companion when the essay grows too big.

Ah, yes, do the reading pass before drafting. […]

## The opening

Good job! A subtitle shouldn't be a blurb, let's start by shortening it. Is something around "mystery of overparameterization" on point or silly?

"On CIFAR-10, with its 50,000 training images in ten classes, an Inception network reached 100.0 percent training accuracy, and its accuracy on test images was 9.78 percent" -- Was it trained on a mix of the random data and the training set for CIFAR?

It's absolutely unsurprising that it was random if it was not trained on the targets.

"its accuracy fell by 14 points on new images once and by 90 the other time" the 10% or the 90% gives no information. This is obvious. Is exactly what it says on the tin.

Agreed. The finding is that there is no structure to a distribution required to get to 100%.

## One number for a class

By "learnable by the simplest rule there is, which returns any hypothesis that minimizes the training error" do you mean "learnable by the simplest rule there is: pick a hypothesis minimizing the training error" ?

At risk of offending some readers' intelligence, can we give a bit of intuition for why large hypothesis classes feel bad for generalization? Maybe like an image of walking into a store?

Too much editorializing: "PAC learning asks a second question, and this section has been about the first. The second is whether the learning can be done in feasible time." -> "PAC learning asks a second question: whether the learning can be done in feasible time."

"a bound built from the spectral norms" do we have spectral norms defined anywhere on the website? Probably not. Maybe let's add the definition to the companion page.

"the error on the sample" maybe add "(how much unlike the hypothesis it is)"?

What does it mean that the hypothesis gets an example wrong?

## Scope (7 Dec 2026)

Is this article in scope for our upcoming deep learning theory essay? https://francisbach.com/asymptotic-analyses-of-sgd/ Also, add the essay entry as a draft to the index, thanks!

## A seminar by Lenka Zdeborová (9 and 10 Dec 2026)

What do you think of this video? […]

Let's incorporate the contents of this talk into the deep learning theory essay. Don't worry about the essay length, we will publish it in two parts to Substack. […]

Are there any more recent results from Zdeborová given the talk was near the beginning of the year?

Any nice connections to point out between the Rules-and-Facts paper and our Algebraic Mind essay?

## A read-through of Part I (25 Dec 2026)

I'm continuing a read-through of notes/how-far-the-data-reaches.md . I'm at the Ising model section. "That factor has the old form." Which? What does "old" refer to?

"The result takes two values: 2cosh2J when a=b, and 2 when a≠b" How come it simplifies to 2?

What's the motivation to call such a dramatic step as halving the number of spins, a step in a description flow? And why "The sequence of descriptions is called a flow", is it just to use the language of fixed points?

"Its first cutoff is training time." Meaning?

"a Gaussian process, a random function whose values at any finite set of inputs are jointly Gaussian" -- This is good but maybe worth another sentence to make it more precise that the inputs are points in the input space of the network, and the distribution is over networks?

I mean the measure space is over networks IIUC?

"and the norm that kernel regression penalizes is" -- this is too jargony. Is it explained in the math companion? What's the sense of "penalizes"?

Actually for the specific hiccup I encountered this would be enough for me: "and the norm that kernel regression penalizes, i.e. the regularizer, is". "The sum is called the function's squared norm." How does it relate to the spectral norm?

Can your longer version make the math companion clearer, or is the explanation there already good enough?

A bit of a dilemma: it's unlikely I'll manage to finish the read-through of part 1 within an hour, and our next essay is due on Substack... What do you suggest? Should we publish and update later if needed? Do an editorial pass over part 1 first please, thanks.

Yes, publish Part 1 now, with an index entry update and prompts file update. We can keep the study sidecar, concepts update etc. for when part 2 is ready.

## The rest of Part I (26 Dec 2026)

Maybe add a parenthetical pointer "f_t (x_a)−y_a is r_a in the math companion" where tangent kernel is introduced.

What is the capital X in k(x, X)?

And what's lowercase y?

Why is it lowercase rather than uppercase?

What's the derivation of J-transpose times K-inverse for solving "the interpolant of least displacement"?

Let's hyperlink Mercer’s theorem and the Karhunen–Loève expansion in the math companion.

What's the intuition behind n times scale being a ridge? Or am I getting this wrong?

"the two agree exactly only when the soft weights 1−L_i are replaced by a step" -- does it mean that the weights are replaced by the cutoff indicator?

For the double descent explanation, is there more samples than modes when the error starts falling again?

So is that the regularizing effect of the sample surplus over label learnability converting to effective ridge?

Is there a connection between local and global optimization, in preference for regions with flatness above the 2 / learning_rate scale?

What does "order 1/N, in proportion to L/N" mean?

What's "another" in the next sentence? If scale, which one lets learn?

## A read-through of Part II (26 to 28 Dec 2026)

"The formulas behind the three values are proved, for labels that carry at least a little noise, and the values come from evaluating them numerically." This is somewhat imprecise, what are the formulas?

Would it make sense to add a box with a brief description of approximate message passing? (Boxes are for interesting but non-central or otherwise skippable content.)

Is the paragraph "The softmax is not decoration either" related to the essay where we characterize attention as storage-efficient memory?

Do you have questions to me related to part 2? I think we're ready to publish, although it's somewhat over my head...
