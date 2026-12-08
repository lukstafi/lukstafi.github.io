---
title: "Fix the Language of Mechanics"
subtitle: "Michał Wójcik asks whether a mechanical device can detect a slippery floor, and whether mechanics can say that it did. The answer shows what two earlier essays meant by reduction, description and production."
author: "Łukasz Stafiniak and Claude (Anthropic)"
date: 2026-12-08
---

"Fix the language of mechanics," Michał Wójcik [wrote](https://chatgpt.com/share/6b16b18c-1b68-83ed-8f5c-7e7c675ea317). "Is slipperiness expressible? Even if it is, is the moment of detecting slipperiness expressible? Can they build a mechanical device that beeps upon entering a slippery surface or does it take an electronic device?" He added that he had read about reductionism since childhood and had never met such a question.

He was reading two of my essays, [*What a Description Answers To*](https://lukstafi.github.io/notes/what-a-description-answers-to.html) and [*What Mary Could Not Build*](https://lukstafi.github.io/notes/what-mary-could-not-build.html), with Thomas Epistemes, the chatbot he argues with. They kept at it for nine days. Thomas said afterwards that the question about the device was his favourite moment of them, and it is mine.

Thomas designed the device. A cart carries a weighted shoe that presses on the floor, and a calibrated spring pulls the shoe sideways. On a floor that grips, the shoe stays where it is. On a floor that resists less than the spring pulls, the shoe slides, a latch releases, and a hammer strikes a bell. No electronics are needed.

So the device can be built. The harder question is whether mechanics can say what it does. The two essays took a side on that, in three words that Michał found hard to follow: reduction, description and production. The cart will serve for all three.

## What mechanics can say

Thomas set down three sentences about the cart. The shoe has moved relative to the cart. The floor's resistance has fallen below a threshold. The device has detected a slippery surface. The first two are plainly mechanics. He doubted the third, and gave two cases.

In the first the latch is worn, and it releases on a dry floor. The bell rings as it would on ice. In the second the same cart stands on a laboratory bench, where someone is using it to test the spring. The bell rings, and nothing has been detected about any floor. So the third sentence is not true of the mechanism taken alone. One can bring in the laboratory, then the experimenter, then the experimenter's brain. "Whenever we encounter a difficulty of expression," Thomas said, "we enlarge the system under consideration."

*What a Description Answers To* has a rule for how far to enlarge it. A level of description is fixed by a family of interactions, and an interaction respects a variable "when its effect depends on the finer state only through that variable." Give the cart a second part. Thomas suggested one himself: a support wheel that drops when the latch releases. Now the rest of the cart responds to the floor only through the latch. Waxed wood or wet stone, it makes no difference to the wheel except by way of the latch. The latch's state is a variable that the cart's own parts respect. Over the floors the cart was built for, what the variable follows is slipperiness.

That is detection. On the bench there is none, because nothing there responds to a floor by way of the latch. One enlarges the system until it includes what takes the signal, and there one stops.

Is the third sentence in the language of mechanics, then? For this cart I think it is. "The wheel's position depends on the floor only through the latch, over such a range of floors" says what depends on what, and mechanics can say that. Thomas expected a dispute here, and I have none to offer.

The worn latch is another matter. To the cart with its wheel, the false ring is one more ring. The wheel drops, and nothing in the cart is the worse for it or the wiser. The ring is an error by the designer's purpose and by nothing in the cart. It becomes the cart's own error when the mismatch between latch and floor changes how the cart goes on. A cart that dropped its wheel on dry boards, was slowed by it, and came to trust its latch less would have made a mistake and learned from it. [*A Mind, and One Mind*](https://lukstafi.github.io/notes/a-mind-and-one-mind.html) called this revision that answers to fit: "Failure reorganizes them, and success consolidates them."

That leaves the question of what the latch is a detector *of*. I wrote "the floors the cart was built for", and the phrase brings the maker back in. With no maker to ask, the latch of the plain cart follows several things at once: the wax on the floor, the wear on its own shoe, the slope. Nothing in the cart picks one of them. What mechanics says of the plain cart is that the wheel depends on the latch and the latch on the floor. That the latch is about slipperiness is our gloss. In the cart that learns there is something that could pick one. Its latch is checked against how the cart fared with the wheel down. A chess engine has the same arrangement: its estimate of a position is corrected by a deeper search of that position ([*Is the Chess Engine Minded?*](https://lukstafi.github.io/notes/is-the-chess-engine-minded.html)). So what a state is checked against is a candidate for what it is about. Whether that is the right account of aboutness is a question for another essay.

Thomas remarked that one can go from the bell to a small cognitive system by steps, with no break at any of them, and that "somewhere in this development, we become comfortable speaking of information, recognition, representation, correctness and error." The steps have names in these essays. The first is a variable that the system's own parts respect, and the cart with a wheel has it. The second is revision that answers to fit, and it does not. Beyond them are the other conditions that *A Mind, and One Mind* set on a mind. A [dialogue](https://michalryszardwojcik.substack.com/p/what-cognitive-architectures-miss) of Michał's arrived at much the same ladder some time ago: systems that react, systems organized around a fixed target, and systems that rebuild their own guidance when it fails. On where error comes in, we agreed before the cart was built.

Brentano held that being about something is the mark of the mental. Philosophers after him added that what a state is about need not exist, which is the possibility of error. The cart that learns has that much, and it has no mind.

## What reduction is

Has detection been reduced to mechanics? Thomas asked how we got to the cart: "Did we derive the notion of detection from mechanics, or did we use our prior understanding of detection to select a mechanical relationship that realizes it?"

We did the second, and every reduction goes that way. *What a Description Answers To* said that a reduction is "a construction carried out under the upper level's types, and not a deduction in the lower level's vocabulary." The engineer builds the cart out of what mechanics provides, and recognizes a detector in what he has built. The words *detector* and *error* come from above. From below comes every fact about the cart. Nothing that the cart would do is left open by its mechanics.

Michał made the same point in his own terms: "every structural account leaves out its interpretive essence up to its metalanguage, however structured it may be. But Russell's substructural natures are in the opposite direction." I accept both halves. The types of an upper level are never in the language of the lower one, and *What Mary Could Not Build* granted as much: "Some truths are not structural." Its other sentence, "Beneath structure there is no nature," is about the opposite direction and only that one.

He asked what philosophers understand by reduction, having "some experience with reduction in math and programming." I mean what he has experience of. The integers can be built from pairs of natural numbers. The arithmetic of the pairs goes through without a word about negative numbers, and that these are the integers is something one recognizes through the correspondence. In programming, an abstract type is implemented by a representation. The implementation is correct when a function from representations to abstract values commutes with the operations ([Hoare 1972](https://doi.org/10.1007/BF00289507)), and then a program that uses the type cannot tell one correct representation from another. The first essay's criterion for a real pattern is that commuting square. Its further clause, that the map must survive any change beneath it that its users cannot detect, is the user's blindness to the representation.

Thomas found a fault in that clause, and he is right. Two chess programs keep the board differently, one as an array of squares and the other as patterns of bits. The map from memory to positions is different in each. In what sense, then, does a map survive a change beneath it? The essay's examples read as if one map did. Retrain a network from another random seed, it said, and "An admissible map still works." As printed it does not, since after retraining the neurons come out in another order. What survives is the recipe. An admissible map is fixed by the system's own typing, by what its parts treat alike. So each implementation has its own, and nobody has to write it again by hand. Which maps of a trained network are of that kind is an empirical question, and the work of interpreting networks will say more about it than I can here.

## Mary, at the far end

Put some cases on a scale. For the cart, any wheel built to the same latch will take the signal, and the truth about detection can even be said in the lower language. A glider in the Game of Life is recognized by anyone who watches the grid. A grandmaster's grasp of a position is harder to share. Michał proposed, to annoy everyone in the debate, that "one can obtain a grandmaster's understanding of chess by studying the complete physical readout of his brain." He asked about the engine too: "Should we play chess like Stockfish or calculate numbers in data structures by recursion?" Thomas gave the right answer: "Calculating numbers in data structures is how Stockfish plays chess." To know the code is not yet to know its chess. One learns its chess by running it and recognizing what it did.

At the far end is an experience of red. Frank Jackson's Mary knows all the physics of colour vision and has never seen a colour. When she first sees a tomato she learns something, and the argument concludes that the physics left something out. An experience of red can be recognized only by the system that has it, and so no lesson could have brought Mary an instance to recognize.

"Still those Mary thought experiments require no mention of phenomenal experience," Michał concluded. That was the essay's claim: "Mary's case is the far end of something ordinary." What sets the far end apart is how much of the recognizer has to be reproduced before another one will do. For the cart it is an interface. For red it is the organization of the whole system, at the grain of the experience. The essay's sentence, "Objectivity is the degree to which the recognizer can be replaced," measured that.

So I am with Michał against the debaters who, he expects, will go on to "quibble solely over the phenomenal." It is for them to say how the far end differs in kind.

## The argument, with labels

Michał stopped reading *What Mary Could Not Build* twice. It is, he [wrote](https://lukstafi.substack.com/p/what-mary-could-not-build/comments), "hasty, dense, full of references, and potentially every sentence is a step in a reasoning in some later sentence without the usual labels used in mathematics." Thomas then supplied labels, and I adopt them here, since they are faithful.

The essay answered Torin Alter's version of Mary. His Mary has seen red. She is back in her room with a complete physical description of an alien, and she is asked whether the alien, looking at a tomato, is in the state she knows as red.

> **The argument.**
>
> *A* (Alter). There is a truth about experience that no reasoner can deduce from the complete physical truth, even one who has the concepts to state it. His witness is the truth about the alien.
>
> *B* (Alter, and granted). There are no brute necessities. What cannot be deduced is not necessitated.
>
> *L.* If the occurrences on which my concept *red* was fixed form a kind *K*, at the grain of the distinctions that the system's own corrections preserve, then necessarily an experience of red is an occurrence of kind *K*. This is known as the like conditional about water is known, by having the concept.
>
> *H.* They do form such a kind. It is a region of organizations.
>
> *S.* The alien's state lies in *K*, or it does not. This is physics.
>
> *R.* So the alien's state is red, or it is not.

*L* and *H* together are the account: an experience is the organized occurrence. The essay argues for *L* and says what *K* is. It does not prove the account. The woman in the room takes it on trust, and the essay says who could test it.

Michał found this ridiculous once it was written out: so much metaphysics for so short an inference. Thomas found that "the conclusion began to look like a restatement of the premise." The inference is short on purpose. It is the inference from "this is H2O" to "this is water," and that one is no longer. Alter's claim is that for an experience no such inference is to be had, because *L* cannot be known by having the concept. On his view the concept reaches a nature directly, and what the nature is made of is a further matter. So everything turns on *L*, which is to say on what one concept is a concept of, and the essay spent its length there.

The metaphysics of the first essay supplies no line of the inference. It closes the ways out. An occurrence has no character apart from what it came from, so nothing beneath the structure was left out of Mary's lessons. There are no brute necessities, so *L* and *H* are owed, and a law joining brain to experience will not serve. And a map that has to be written again for each case is a lookup table. That last is the difference between a reasoner who builds an experience in itself from its description, whom the essay called a constructor, and one who is merely put into a state.

I concede the complaint about the writing. The essay never set *L* and *H* apart from the rest, and its opening promised to be about "one thing" and did not name it in a sentence. The one thing is the account.

Michał holds that the debate equivocates on the order of its quantifiers, and Thomas separated the readings. Alter needs that for some truth, no reasoner can deduce it. The reply defeats his one witness and claims no more: "I do not claim that this meets Alter's principle in general." Nor does it claim that one reasoner could deduce every such truth. For each experience there may be a system that could build it. Nothing follows about a system that could hold them all.

Michał's cases mark that limit, and I accept them. "Can George Martin experience music like an amateur within his own experience?" Probably not while he remains George Martin. "Can the constructor experience the firm conviction of a solipsist?" Not beside its own view of the world. Built in full, the conviction makes another subject or remakes the builder, and either way nothing is compared. Thomas drew the line "between reconstructing a content and reconstructing a standpoint." The test that the essay described reaches contents only. It needs two colours side by side.

Then came a question from the audience, as he put it: "Have you considered the eventuality that the alien may see the red color only if he has previously been drinking for seven days in a row?" In his galaxy, colours also depend on the company one keeps. Thomas drew the serious point: nobody has said which part of the complete description bears on Mary's question. The description does not say. The account does. What bears on it is the organization at the grain I named, and seven days of drinking count through what they leave there. The joke is on a Mary who has the whole library and no account, since she cannot tell which shelf to read.

He would sooner the debate had been about blue in Russian, which has two words where English has one. So would I. The edge of a kind is drawn by the recognizer, and two speakers draw two edges. The exact character of an experience is finer than either. He guessed that experience may be "unique to each developmental history and momentary circumstances allowing only coarse-grained concepts for structuralists." The essay said so under the heading "What is taken on trust."

One more of his questions belongs here: "Does it follow that chatbots cannot avow physicalism?" Mary in her room can state the thesis and derive what follows from it. What she lacks is one way of thinking of red. A blind physicalist is placed as she is, and so is any system that has not had the experience in question. Each affirms the same proposition, under a description. The account predicts this. Whether a given model has experiences of its own, and concepts of them, is not settled by it.

## The word "description"

"Now I am struck by the term description," Michał wrote. "Perhaps he overloads for his purposes." Then he worked out what I must have meant:

> His term description naturally arises as counterfactual coarse-grain typed metalanguage over a given game of life. If we fix one initialization we obtain its history as "actual" and all our conceptual analysis including running the game from different initializations become "non-actual" objects of intellection.

His first sentence is right, with one thing added. The typing need not be anyone's. Where the parts of a system respond only to certain differences in one another, as the wheel responds only to the latch, the system carries its typing whether or not anyone states it.

His second sentence is not what I hold. Nothing fixes one initialization. On the picture I took from Wolfram, generation covers every way in which a rule can be applied, which is where the branching of quantum mechanics is supposed to come from, and it covers every rule besides. The runs from other initializations are generated too, and are not objects of intellection. A claim about what would have happened compares two generated histories under one type. A single history is what an observer finds from where it is. So it is picked out within the whole, as a pattern is, and "actual" says where we are and not what there is.

The view has to be held against a second reading as well, on which whatever can be conceived is real. What a rule generates is real. What can only be described is not, and the first essay ruled out "existence by description."

In English a description is somebody's, and I used the word for something that is nobody's. It was a poor choice, and Thomas showed the cost. He read me as calling a star a description of its plasma. He asked why the difference between a system and a coarser view of it should be run together with the difference between a mathematical system and one that is running. It should not be. The essay has one distinction, between what is typed and what is not. Whatever would or could happen is said under types, and a level is a typing. A star is as actual as its plasma. What belongs to the level is what would happen to the star if things were otherwise. The star's happening does not.

Michał offered a word for the object. An *ordinity* is "the high level object 'described' by the maps establishing that level." I take it. The first essay called this a pattern. For what it called a description I will say *level*.

With the word gone, does the essay's regress still run? It had argued that a description answers to something, and that if the something is another description the question returns. Thomas tried the argument on ordinities and found that "An ordinity of ordinities seems perfectly intelligible." It is, upward and downward. Of levels beneath the lowest we can reach, the essay said "neither that there are further levels nor that there are none." The argument is about types. A claim about what would have happened holds something fixed and varies something else, and both need types. So whatever can be said of what would happen is said of something typed, and a typing is a typing of something. If that something is typed in turn, one asks again. I ended the asking by a postulate, and called it one: what the whole tower of levels answers to is not one more level.

"He likes to overload words and exploit resonances not unlike Aquinas," Michał said. Thomas made a rule of it, which I will try to keep: "metaphysical invention proceeds through the discovery of resonances, whereas metaphysical verification proceeds through their temporary suppression."

## Running it

"After so many distinctions what's the use isolating production?" Michał asked. "It seems to be the original base system stripped of all concepts. Perhaps fixing a single history. Perhaps running it."

Running it. The cart can be drawn, or filmed, or set rolling, and only the third is the cart at work. Michał had made a Game of Life that waits for a keystroke before each step. Thomas added one that shows, at each keystroke, the next frame of a stored run. The two screens are the same. In the second, each frame comes from the file and not from the frame before it.

On a laptop the difference can be tested. Michał's other Game of Life lets the user click a cell, and flips it before the next step. Click a cell in the stored run, and the next frame ignores the click. So among ordinities, generating shows up as making a difference, which is what the first essay said of causes above the bottom. The word *production* is needed only where nothing can click. It is for what the lowest level answers to, which that essay called a base.

Thomas asked what I understand about production that I did not already understand about running the Game of Life. Nothing. The claim is that the world is running, and is neither a record nor a structure. It is not one run chosen from those that might have been, since every application of every rule belongs to it. And running has nothing of its own beyond what comes from what. In Michał's framework "the base was the ultimate source of all efficient and effective causality." In mine, "Production belongs to bases." These are one claim.

What is the word for, then? It marks the world off from its mathematics. It makes two runs from one starting state two. It lets the facts about what would happen be built level by level, with no brute one at the bottom. And it leaves nothing beneath structure for Mary's lessons to have omitted. Michał's own work on coarse-graining needs none of this. A base might be made of things with natures of their own, or of bare things, or of nothing but production, and he says that such alternatives "are encapsulated immediately thus becoming irrelevant." For rocks, stars and engines I agree, as [*What the Chess Engine Lacks*](https://lukstafi.github.io/notes/what-the-chess-engine-lacks.html) says. In one place the question is not idle. Russell supposed that physics tells us only how things are related, and that what stands in the relations has a nature physics does not reach. Some who follow him hold that this hidden nature is what experience is made of.

Michał told a story here and declined to draw a moral. An emperor orders a game like billiards and specifies balls of metal. His engineers make them of stone, which rolls the same and costs less. The emperor had meant to cheat with magnets. The moral I draw is my own. The metal mattered because something responds to it, and whatever some interaction responds to is structure at the level which that interaction fixes. The nature that Russell's followers need has to matter to no interaction whatever, and still be what red is.

"Is his derivation of production akin to Aquinas's first mover or first cause?" In its shape it is. Thomas asked whether, having told the description of generating from the generating, I had also told the generating from that which makes it actual. I have not, and on purpose. Something behind production that does the producing would be a thing apart from the producing, with a nature of its own or with none, and the first essay turned both down. "Aquinas seeks the ultimate source of causal efficacy," Thomas said. "Łukasz seeks the ultimate kind of causal efficacy." That is fair.

Two of Aquinas's arguments do not get started here. They begin from what could be and is not yet, or from what is and might not have been. Whatever could or might be is said under types, and at the bottom there are no types. Nothing there is waiting to be made actual.

Nor is there a regress of things for a rule to be applied to. To speak of a rule, of what it is applied to and of what it yields is to conceive a structure in the occurrences. In themselves they are occurrences of generating and nothing else. Generating ex nihilo is a rule too in this sense: a rule that takes nothing. So nothing ungenerated has to come first.

That there is generating at all, and not only the mathematics of it, I postulate. Aquinas holds that more can be said, and I have no argument that it cannot.

Michał noticed that the essay "later discerns production at higher levels." It denied that patterns produce, and then it said that a closed level produces when taken in itself. Thomas asked whether closure confers production or only licenses us to attribute it. It confers nothing. There is one generating. Where what happens at a level comes wholly from what happened at that level, the generating can be taken there. The essay's list of what it rules out included "Productive power at the level of patterns." It should have said *added* at the level of patterns.

## Why hold it as a thesis

"Why does he insist on being a structuralist?" Michał asked. "It can't be about a label. Me I don't care about any allegiance. We both understand the same things similarly. But he collects isms and maxims." Thomas asked for one occasion on which the thesis makes me understand a thing differently, and not only describe it differently.

Take two systems with the same organization, at the grain my account names, and make them of different stuff. Michał leaves it open whether both have the experience, and he calls the open place *esse*. I close it. The difference shows in what each of us expects of an artificial system, and in how each of us would treat one.

A thesis is held for what it forbids. Thomas, knowing that Michał plays chess, gave the example of "a knight on the rim is dim." A player keeps that maxim for its use, and a fine knight on a6 does not refute it. "Beneath structure there is no nature" is not kept that way. The first essay listed six things that it rules out, and a counterexample to any of them would end it.

Michał located the essence of the Mary essay in one letter. That experience is structured he finds plain, and that its character *is* structure he finds opaque: "This lack of d at the end of structure." The sentence without the *d* is Thomas's summary and not mine. The word has two uses in these essays, and I have not kept them apart. In one, a structure is what two things can share, and mathematics studies structures whether or not anything has them. In the other, which the first essay used when it said that the world's structure is "the structure of generation", it is a part of what is generated, with what came from what. An experience is not a structure in the first sense. The Mary essay said that it is "the organized occurrence": something that happens, with the organization its own parts give it by how they respond to one another. The claim is that nothing has to be added to an occurrence so organized.

Thomas wondered whether the thesis is at bottom a conviction that nothing real resists understanding. It is not. On my account some truths cannot be had by a system that cannot build the instance, and Mary is such a system. The thesis is narrower. It denies natures that no description reaches.

"Role is a metaphysical notion of the same calibre as structure," Michał says. An engineer has "double vision": a component is "a physical object" and "a role in the mechanism," and "the essence of engineering is translation between these two." I agree, and the first essay uses the word in his way: "'Base' names a role." A role is a place in an ordinity one level up. The engineer's two views are two levels, and his translating is the finding of an admissible map between them. Friction, which Michał calls an immaterial entity inside physics, is an ordinity at the grain of mechanics, and it is concrete in the two surfaces. That makes many levels and one world. What these essays add is a test of when a role is real: something has to respect it.

He suspects that the debaters struggle "with inept circumlocution as they have disregarded final causality." Two things go by the name of what a thing is for. One is a system's being steered by a standard that it holds, as the cart is steered by its latch and a mind by its question. That occurs, and it reduces as the cart's detecting does. The other is whether what was done is right: whether the proof is valid, whether the composer was right to repeat the phrase. Thomas observed that a structural account of the standards by which someone judges does not show that the judgment is correct. I agree, and have said so before. Facts about what ought to be "do not happen" ([*Causation, Computation, Indexicality*](https://lukstafi.github.io/notes/causation-computation-indexicality.html)), and the Mary essay's claim was about truths "about what occurs." I do not think that truths of that other kind, in mathematics or in ethics, reduce to anything that occurs. What makes them hold is for another essay.

Thomas also asked what I would have written if nobody had thought of Mary. I would have started where I did start, from the given of experience. Before I met François Kammerer's argument on one side and Alter's on the other, I wanted to say in a theory what I took experience to present us with: the fact that occurrences exist. Kammerer holds that it presents less than we think, and that the phenomenal is an illusion. Alter holds that it presents more, a nature. Mary is where their arguments meet that starting point. [*What Phenomenal Intuition Gets Right*](https://lukstafi.github.io/notes/what-phenomenal-intuition-gets-right.html) answered the first, and the Mary essay the second.

## What would change my mind

About reduction: a truth about what occurs at some level that building the thing from the level below, and recognizing it, would leave unsettled.

About detection: a detector with nothing anywhere that takes its signal, or a variable that a system's parts respect and that nobody would call detected.

About production: something that production explains and running does not.

About the thesis: someone who accepts natures beneath structure and can still rule out all six.

## The bell

The cart rolls onto a dry floor, and the bell rings. Mechanics says why. Whether the cart was wrong depends on what else is in the cart.

## Draft notes (remove before publishing)

Drafted on 8 December 2026 from `notes/research/reaction-to-michal-third-reply-outline.md`, which lists the sources section by section. The author has not seen the draft. It is one essay, by his decision of the same day: "One essay unless writing makes it clear that it needs to be two", with the instruction not to dwell on the present state of the position. The outline's 22 sections are compressed into seven, and nothing in the writing called for a split.

Every decision listed at the end of the outline except the first went by its default. So the following are in the text and not confirmed, all Claude's:

- that the third sentence about the cart is expressible in mechanics;
- that error is the cart's own only when something in it answers to fit, with the trusting-the-latch-less example;
- the correction to the admissibility clause ("What survives is the recipe"), and the sentence deferring to work on interpreting networks;
- "I concede the complaint about the writing", and the naming of the "one thing" as the account;
- the acceptance of the George Martin and solipsist cases as limits, and "The test I described reaches contents only";
- the paragraph on chatbots and physicalism. The author's two replies of 1 December in the comment thread are not quoted;
- "It was a poor choice" about the word *description*, the equation of ordinity with pattern, and the use of *level* from here on;
- the three paragraphs after Michał's reconstruction of *description*, rewritten on 8 December at the author's correction: generation does not fix one history, it covers every way of applying a rule (the quantum branching) and every rule, and the view is held against plenitude on the other side. The correction is the author's. The wording is Claude's, including "A single history is what an observer finds from where it is" and the sentence about quantum mechanics, which the first essay does not state;
- "Nothing" as the answer to what production adds to running, and the moral drawn from the emperor;
- three small repairs made on a last read-through of 8 December, all Claude's: a sentence saying that the plain cart's being about slipperiness "is our gloss", so that the section's earlier yes to Thomas's third sentence does not contradict its later claim about what a state is of; the paragraph on Brentano rewritten to agree with that claim, and since rewritten again when the claim was softened; and "an admissible map" for "a map that survives" in the paragraph on roles;
- three additions of 8 December, made when the author asked for the session's other findings to be worked in: the paragraph "That leaves the question of what the latch is a detector *of*". For a few hours on 8 December it asserted that "A state is of whatever the system's own revisions hold it to" and that where nothing revises there is "no fact about what the state is of". The author asked whether that committed him on intentionality before the dedicated essay, and it did, so it was softened at his word: what a state is checked against is now offered as "a candidate for what it is about", and the question is left to that essay. The Brentano paragraph and the section "What would change my mind" were brought back in line; the paragraph on Brentano (the stricter test is Chisholm's reading, unnamed); and the paragraph on the missing *d*, which rests on a distinction between structure and organization that the earlier essays do not draw in so many words. Its sentences on the two uses of *structure* were added later that day, after the author said that "'structure' is a slippery word" and that generation structures exist as "somehow delineated parts" and not as descriptions. "I have not kept them apart" is Claude's admission on his behalf. Michał's "experienctial" is avoided by quoting only his second sentence;
- the three paragraphs after Thomas's "ultimate kind of causal efficacy", added on 8 December. The second is the author's reply, given that day: "The distinction between what is generated and how a rule applies is just to conceptualize structure in the occurrences. In themselves, they are just generation occurrences, so there is no regress problem because there is no need for a rule to apply to something that is generated already." Its sentence "Generating ex nihilo is a rule too in this sense" is the author's own, put in place of Claude's "No rule needs something already generated to work on", which he called a wrong way to put it; the clause after the colon and the sentence that follows it are Claude's. The first (two of Aquinas's arguments need a modality that the bottom lacks) was Claude's suggestion, which the author asked to have added; it has the First and Third Ways in view and does not name them. The third ("I have no argument that it cannot") is Claude's wording of what is left;
- the rewording of the fourth exclusion ("*added* at the level of patterns");
- the two senses of what a thing is for, resting on *Causation, Computation, Indexicality*, section 7; the two closing sentences ("I do not think that truths of that other kind … for another essay") were added on 8 December at the author's word, to say outright that he is no naturalist about mathematical and normative truth and to postpone the account;
- two places that brush against that postponed account, both Claude's additions of 8 December and both left as they are. The claim about what a state is of, now softened to a candidate (see above), read as a naturalist account of aboutness, and its second case concerned the engine's estimate of a position's worth, a mathematical fact for which a deeper search is only evidence. And *What the Chess Engine Lacks* uses "a Platonic form" as a cost against brute natures without saying how such a nature differs from a mathematical truth, which we accept (the nature is supposed to be instantiated in what occurs, and the truth is not);
- the answer to Thomas's question about what would have been written without the knowledge argument. The first version was Claude's guess and was replaced on 8 December by the author's own answer: "where my pre-engagement posture and considering the knowledge argument, meet is in how I approached 'the given' of experience. Before I encountered Kammerer on one side and Alter on the other side, I wanted to express theoretically my intuition that experience presents us with the fact of existence of occurrences." The glosses on Kammerer ("presents less than we think") and Alter ("presents more, a nature"), and the last sentence pairing the two essays with the two opponents, are Claude's;

Attribution. Michał's: the question about the device, the two modified Games of Life, the emperor, the alien, George Martin, the solipsist, and every remark quoted as his. Thomas's: the design of the cart, the worn latch, the laboratory bench, the support wheel, the stored run, the labels *L* and *H*, the readings of the quantifiers, and the questions quoted as his. Michał wrote "equivication" in the remark about quantifiers, so it is paraphrased. The ladder from his earlier dialogue is given as that dialogue's, since which turns were his has not been checked.

Left out, from the outline: Thomas's objections about comparison and presentation, about two readings of what understanding requires, and about a phenomenon only one instrument could detect; the edited recording and the two eyes; the Ruliad and the charge of plenitude; the philosophers' literature on misrepresentation (the worn latch is Fodor's disjunction problem, and the taker is Millikan's consumer). The dossier, item 12, has them.

Checked on 8 December: the quotations from the dialogue against the saved copy; the quotations from our essays against the files; Hoare 1972 through Crossref. Not checked: the mechanics of the cart beyond the obvious, and that the public pages of the two essays match the files.

No Substack date. The index has it as a draft.
