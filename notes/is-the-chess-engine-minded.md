---
title: "Is the Chess Engine Minded?"
subtitle: "A chess engine composes, revises, looks ahead and spends effort where it counts, in parts that seldom hear back from one another and for an aim nothing in it can touch. It is a strategist."
author: "Łukasz Stafiniak and Claude (Anthropic)"
date: 2026-12-07
---

"You should have considered a chess engine against your new definition," Michał Wójcik [wrote](https://lukstafi.substack.com/p/a-mind-and-one-mind-part-1/comments) under [*A Mind, and One Mind*](https://lukstafi.github.io/notes/a-mind-and-one-mind.html). "I will always bother you with this example until you learn to naturally think of it." He had asked once already, [under another essay](https://lukstafi.substack.com/p/presumed-normal/comments): "How do you treat the rationality of a classical chess engine in a clocked game?"

Watch Stockfish spend its time on one move. It searches every line one move deep, then two, then deeper, and at each depth it settles on a move. At some depth the move it has preferred turns out worse than it expected. The score falls outside the range the engine had allowed for, and it searches again with the range widened. Its choice changes. Because the choice has changed and the score has dropped, it takes more of its clock for this move than it had set aside. Then it plays.

Of a person we would say that she looked ahead, was surprised, thought again, and took her time because the position had turned out to be hard. *A Mind, and One Mind* stated four conditions under which words like these are literally true of a system. Is the engine minded, then?

Michał put the question to Thomas Epistemes, the chatbot he argues with, and sent me the exchange. Thomas found that the engine met all four, with a doubt about one. Michał's reply was one line: "I hesitate whether it has composable mental units." I think the hesitation is right. The engine meets the four conditions as I printed them, and it is not a mind. What it shows is something the conditions left unsaid.

## The four conditions, put to the engine

### Composing

A mind's states include vehicles, structures "that do causal work and that have parts which can be recombined", so that the system "can represent a situation it has never met, by putting together what it has. A lookup table cannot." The engine has never met most of the positions it searches. It represents each as pieces on squares, and any piece can stand on any square.

Thomas counted that as meeting the condition, and Michał objected: "Mathematicians think of compositionality as function composition. The move generator module is self-contained. It doesn't matter how it's implemented. And they don't bother to implement an algebra first." Thomas then withdrew his verdict and described two engines that play the same chess. One computes the positions that can follow a position. The other looks them up in a table, under serial numbers. If only the first has vehicles that compose, he said, then the composing sits in an auxiliary part, and everything that makes the engine interesting is the same in both. He asked what distinguishes a system that has compositional vehicles from one that merely works over a domain that has structure.

The second engine cannot be built for chess. There are some 4.8 × 10<sup>44</sup> legal positions ([Tromp 2021](https://github.com/tromp/ChessPositionRanking)), and [*What Makes an Experience Lived*](https://lukstafi.github.io/notes/what-makes-an-experience-lived.html) set aside constructions that could never arise or be afforded. For a game small enough to tabulate, the second engine is the lookup table that the condition excludes. But the question survives the reply, and the literature on concepts answered it long ago. Jerry Fodor and Zenon Pylyshyn defined the classical view of cognition by two claims: mental representations have constituent structure, and mental processes are sensitive to that structure (["Connectionism and Cognitive Architecture"](https://doi.org/10.1016/0010-0277%2888%2990031-5), 1988). Structure in what is represented is not enough, and structure in the representation is not enough either. Some process of the system has to treat the parts as parts.

So ask which of the engine's processes are sensitive to the parts of a position. There are three. The move generator works from pieces and squares. The evaluation, a neural network, takes as its inputs facts such as which piece stands on which square relative to the king, and in recent versions which piece attacks which. And the search keeps tables of statistics that are indexed by parts: by the piece that moves and the square it moves to, and by the pawn structure. A position is also more a map than a sentence. Elisabeth Camp has argued that maps compose without predication (["Thinking with Maps"](https://doi.org/10.1111/j.1520-8583.2007.00124.x), 2007), and nothing here needs more than that.

Hold on to the list of three. It matters which of them hears from the others.

### Revising

The second condition is that vehicles "are kept, changed and replaced according to how well they fit what they are about", and it "does not require that anything be learned for good". Thomas's doubt was about this one, since nothing is retrained during a game.

Within a game a great deal is revised. The engine's estimate of a position is a claim about what best play from there would bring. A deeper search is evidence about the same thing, and when the two disagree the estimate is replaced. The second look after a score falls out of its expected range is revision driven by an error. The tables of statistics are revised as well. A move that proved best in one position is tried earlier in others, and a move that did not is demoted, a practice that goes back to Jonathan Schaeffer's history heuristic ([1989](https://doi.org/10.1109/34.42858)). Recent versions also record how far the evaluation of a position was from what the search then found, filed under the pawn structure and a few other features, and they correct later evaluations by it ([Stockfish source, `history.h`](https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/history.h#L123-L145)). These tables last through the game and are cleared before the next one.

What the engine's claims answer to is the tree of the game, which the rules have already settled. [*Before the Search Settles*](https://lukstafi.github.io/notes/before-the-search-settles.html) was about that case: improving one's view of a settled matter by computing more of it.

### Looking ahead

The third condition asks for simulation that the system uses itself: transformations that follow how the targets change, with the results taken up in the system's own processing. The engine does more than the condition asks. It runs positions that it does not take to be the case, and it chooses by what it finds.

Michał saw a difficulty here, and it arose over the immune system, which improves its antibodies by trying them. "If the immune system fails to simulate because it acts by experiment then a fundamental property of being real in the world is invoked. The chess engine also searches by acting but the user interface hides it." Thomas built the cases. Let an engine explore with robot arms on a second board. Then let it explore on the game board itself while the opponent waits, with only its last move counting. Nothing in its search has changed. And let three immune systems test a new antibody: one by releasing it into the body, one by trying it on a sample of the antigen held apart, one by calculation. The second experiments and simulates at once. Thomas concluded that simulation is no special kind of process. It is a role, and what marks the role is that some operations are exploratory and others are committed.

I accept this, in his words. It is what *A Mind, and One Mind* called an index: a result held as what would follow if this were played, and not as what has been played. A model made of the same stuff as its target is a scale model, and Kenneth Craik's phrase for what a mind runs was a small-scale model. The rules of chess already draw the line. By the touch-move rule a player who touches a piece with the intention of moving it must move it (FIDE Laws of Chess, article 4.3). Every operation on the board is committed, so the player's exploring has to be done somewhere else. Trial and error in the target itself fails the condition for that reason. Every trial counts.

### Selecting

The fourth condition is that the system's work is selected by a standard it holds: "a question to be answered, a task to be done, a state to be reached or kept."

The pair for this condition is as old as the subject. In the paper that founded computer chess, Claude Shannon described two strategies (["Programming a Computer for Playing Chess"](https://doi.org/10.1080/14786445008521796), 1950). Type A examines every continuation to a fixed depth. Type B follows forcing lines until the position is quiet and otherwise examines only the continuations that look worth it. Adriaan de Groot had found a few years earlier that strong players do not look at more moves than weaker ones. They look at better ones (*Thought and Choice in Chess*, 1965). A Type A program treats the tree as the first weather system of *A Mind, and One Mind* treats the atmosphere, every region alike. A modern engine is Type B all the way down. It orders moves, prunes, shortens some lines and lengthens others, and budgets its clock by how unsettled its choice has been.

So the engine composes, revises, looks ahead and selects. *A Mind, and One Mind* accepted that a weather system given one question, whether there will be frost in one valley on one night, and steered by it, has "a very thin mind". Thomas drew the consequence: if that system qualifies, he could see no reason why Stockfish should not. Neither can I.

## Nothing left over

The central conjecture of that essay was that psychological explanation gains valid traction on a system if and only if the mechanism described by the conditions runs in it. Traction was to be the evidence. So the next question is what psychology finds in the engine.

It finds things that sound right. The engine is blind to what its selection sets aside. Its sharpest pruning rule assumes that passing the move is never best, so it overlooks positions in which every move loses ground, and chess players have a word for those, zugzwang ([Tabibi and Netanyahu 2002](https://doi.org/10.3233/ICG-2002-25305)). It is slowed by surprise, as people respond more slowly after an error ([Rabbitt 1966](https://doi.org/10.1037/h0022853)). It gets worse under time pressure, and the deep lines go first.

Every one of these is a line in its source. The pruning rule is there, with the exceptions its authors added for positions where zugzwang is likely. The extra time after a falling score is a factor in a formula, and so is the extra time when the best move keeps changing ([`search.cpp`](https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/search.cpp#L576-L631)). The psychological description predicts nothing that the program does not say.

Thomas made this a dilemma for us. If a complete computational explanation makes psychology idle, then a finished neuroscience would leave people without minds. If it does not, the engine is a candidate. *A Mind, and One Mind* took the second horn for language models, and gave a reason: "the finer description belongs to one set of weights, while a psychological regularity has to hold across models whose weights differ." The reason cuts the other way for the engine. The description that holds across every copy of Stockfish is the program, and it is as general as any psychology of Stockfish could be. A finished neuroscience would not be in that position. No two brains share a specification.

The essay listed three ways in which traction can be spurious. It can be idle, parasitic or merely additive. The engine shows a fourth. A system built to a rule has the rule true of it by construction. If the rule was first found by psychologists, as the rule that an estimate moves toward what arrived in proportion to the surprise was found in the study of conditioning (Rescorla and Wagner, 1972), the system will pass for a subject of psychology, and the psychology will be restating its design. Call such traction *built in*. The remedy is the one for the parasitic case: the construct has to predict something that was not put there.

Mechanism without traction was the third of the ways I said the conjecture could fail, and I said what it would mean: "a condition is missing." Michał has [complained](https://michalryszardwojcik.substack.com/p/whether-there-is-a-well-defined-hard) that I do not write like a mathematician. A mathematician handed this counterexample would ask which hypothesis it shows to be missing, and that is the right question. These essays are at the stage of finding the conditions. The proofs, if there are to be any, come after.

## Parts that do not hear back

Go back to the three processes that are sensitive to the parts of a position.

The move generator is never corrected by anything. The evaluation network was trained beforehand, and during play its weights are fixed. The search consults it many thousands of times a second, and nothing the search finds changes it. Each is a source that sends and does not receive.

*A Mind, and One Mind* had a criterion for cases of that shape, which it used for a different purpose. One mind extends over the vehicles among which errors propagate, an *economy*. "What unifies is a broadcast that returns." A source that broadcasts and hears nothing back is not part of the mind that receives it. By that criterion the generator and the network are outside the economy of the search. They are its instruments, and the same essay had a sentence for the relation: "An agent that sends a problem to an outside solver and pastes in the answer has delegated."

Inside the search a position is a sixty-four-bit key. The table of positions already searched files each result under a hash of the position, and the keys of two positions that differ by one pawn tell nothing of how much they share. Michał's hesitation was exact. The search does not have composable units. Its instruments do, and they are not corrected by what it learns.

One thing in the engine does hear back. The tables of statistics are indexed by parts, they are revised by what the search finds, they are used in the looking ahead, and they steer the selection. In them the four conditions are met by the same vehicles. A position never seen before gets a correction put together from what was learned about its pawns and its pieces. This is a small place, and it has been growing. The table that corrects the evaluation was added in recent years because it made the engine stronger.

So this is what the conditions left unsaid. They are conditions on one economy. The vehicles that compose have to be the vehicles that are revised, run forward and selected among. *A Mind, and One Mind* drew this line for wholes made of minds. A crowd can meet every condition through its members, and such a whole is a society. "A whole made of minds is itself a mind when the conditions are met in a state that its parts have in common." The same line runs downward. A whole made of modules can meet every condition through its modules. Call it an assembly.

This brings back something I had dropped. That essay took from Integrated Information Theory the method of cutting a system and asking what is lost, and used it only to say how much of one mind there is. The theory has a sharper test. A system that can be cut so that influence runs across the cut in one direction only has no integration at all, and so "systems with a purely feed-forward architecture cannot generate consciousness" ([Oizumi, Albantakis and Tononi 2014](https://doi.org/10.1371/journal.pcbi.1003588)). Applied to the substrate, the theory gives verdicts I do not accept. A plain grid of logic gates comes out conscious, as Tononi granted in [an exchange with Scott Aaronson](https://scottaaronson.blog/?p=1823). Applied to the mechanism it gives the right ones. Cut the engine between the network and the search, and the influence runs one way.

It also reverses the order of two questions. I asked first what makes a system's states mental and then what makes them the states of one mind. The economy has to be found first. Then the four conditions are asked of it.

And it says what *thin* measures. A mind is thinner the less of a system's work passes through the loop on which all four conditions are met together. For the engine that is the work done through its tables. The rest is done by instruments.

## An aim nothing in it can touch

The tables still leave one condition met from outside, and the weather system shares the defect.

The engine's question is put to it by the protocol: find the best move here, in the time left. Nothing the engine finds can alter what it is looking for. It does hold questions of its own making. Whether this move can beat the best score found so far is one, and the search asks it of line after line and revises the score as answers come in. But such a question is a pair of numbers. The standard that selects is not one of the vehicles that compose.

*A Mind, and One Mind* said: "A standard that was given will do." I now think that is right only when the given standard is held as a content among the others. It can then be taken apart into steps, come into conflict with something else the system holds, and be found moot. The weather system's question was set on a dial. If the valley will be ten degrees above freezing all week, the system goes on spending its resolution there. So I withdraw the verdict on it. A question on a dial steers, and the system that it steers is not looking for anything.

The condition as now stated has its own family of regularities, as each of the others did. They are the ones that need a goal to be a content: conflict between goals, the cost of switching tasks, and failing to act on an intention one can state. The listener to rain, who pursues nothing, passes as before. Her attention is held by something among her contents, and a noise that matters can take it. A model given a task in its context passes too. The task is text that it reads, interprets and can find to be inconsistent.

There is a prediction here. A chess player in which the looking ahead, the revising and the selecting run in one learned network should be more of a mind than Stockfish, and play worse. Such players exist. One network trained to choose moves without any search has been found to represent, in some positions, moves it expects to be played later ([Jenner et al. 2024](https://arxiv.org/abs/2406.00877)), and another reaches grandmaster strength at fast time controls with no explicit search at all ([Ruoss et al. 2024](https://arxiv.org/abs/2402.04494)). Michał specified a classical engine, and the specification matters.

## Strategists

His second example goes the same way. "In SQL there is an engine which thinks how to go about executing a query."

A query says what result is wanted. The optimizer builds a plan for getting it out of joins, scans and sorts, and it computes the cost of a plan from the costs of its parts, as optimizers have since System R ([Selinger et al. 1979](https://doi.org/10.1145/582095.582099)). It runs no plan while it chooses. It estimates how many rows each step would pass on. It budgets its own effort: PostgreSQL gives up exhaustive search for a randomized one when a query draws on twelve tables or more. Thomas saw the pair for revision. A conventional optimizer estimates from stored statistics and learns nothing from what the query then returned. An optimizer with feedback corrects its estimates from execution, as DB2's did a generation ago ([Stillger et al. 2001](https://www.vldb.org/conf/2001/P019.pdf)).

The people who tend these systems explain a bad plan by what the optimizer believed: that a table was small, that two columns were independent. The explanation works across products. Every system in one well-known comparison misjudged the sizes of intermediate results, by more as the joins multiplied, and mostly on the low side ([Leis et al. 2015](https://doi.org/10.14778/2850583.2850594)). But the belief is a number in a catalogue, the independence is an assumption written into the estimator, and the standard is a cost formula that no query result can touch. The belief is built in, and the steering comes from outside.

"The class seems to be about strategy," Michał said, and Thomas worked the thought out. Read without psychological terms, the four conditions are parts of one design. Composition produces more alternatives than can be tried. Simulation evaluates an alternative without carrying it out. Revision improves the estimates that the evaluation uses. A standard says where limited effort should go. Each makes the problem that the next one solves. He suspected that the fourth is the centre of the four, and he proposed that psychology's natural relation may be to strategic organization under constraint and not to a kind called mind.

The first half of this I take with thanks. *A Mind, and One Mind* said that the conditions describe a mechanism that keeps a cluster of regularities together, and it never said why these four should be found together. This is a reason.

The second half runs into a fact about the sciences. The cluster already has sciences of its own: game theory, economics, operations research. They study alternatives, their evaluation, estimates and the allocation of scarce means directly, and they get their grip by idealizing. Preferences are complete. Choice does not depend on how the options are described or in what order they are met. Whatever is bounded is bounded by a cost that can be written down. These idealizations are what remove the psychology. Prospect theory, which *A Mind, and One Mind* listed among psychology's laws, was introduced as a record of the ways people's choices depart from expected utility ([Kahneman and Tversky 1979](https://doi.org/10.2307/1914185)).

The idealizations fit some systems better than others, and they fit best the systems that were organized directly to meet the demands of the cluster: a firm, a program. In one study of recorded games, a human player's expected score was two to three per cent lower when it was his turn to move than when it was his opponent's, in positions of the same value. For engines the effect was nearly absent ([Regan, Biswas and Zhou 2014](https://cdn.aaai.org/ocs/ws/ws1274/8859-38007-1-PB.pdf)). Having the move is no disadvantage in the theory of the game. It is one in a person.

Call a system of this kind a *strategist*. The engine, the optimizer and the weather system with its question are strategists. The strategic description leaves nothing over in them for psychology to explain, and that is why psychology is idle there.

## Where the strategy shows through

Fitting the strategic description cannot be the whole difference between a strategist and a mind. It would beg the question to say that a mind is whatever the description fails to fit.

The strategic description needs stating first, in the terms of its own sciences. It types a situation by four things: an objective, the options, the information, and the means. A system is closed at that level, in the sense of [*What a Description Answers To*](https://lukstafi.github.io/notes/what-a-description-answers-to.html), when what it does depends on its finer state only through those four. The theory of rational choice has names for the property. Amos Tversky and Daniel Kahneman called two of its forms description invariance and procedure invariance (["Rational Choice and the Framing of Decisions"](https://doi.org/10.1086/296365), 1986). The test is an intervention, and it mentions no minds. Hold the four fixed and vary what they cannot see: the wording of the options, their order, a third option nobody would choose, a second task running alongside. If the chances of the choice move, the level is not closed there.

By that test nothing is closed everywhere, and everything is closed somewhere. A grandmaster in a quiet position plays as the strategic description says, and so does an experienced trader in a market she knows. Herbert Simon said of adaptive systems that the inner environment shows through only at the limits of adaptation (*The Sciences of the Artificial*, 1969). The engine has limits too. Its blindness in zugzwang is its inside showing. So a failure of closure at the strategic level cannot be the mark of a mind.

The difference is in what takes over where the strategic description gives out. In the engine it is the program, and the departures are the program's shortcuts, one to a module. In a firm it is the rule book and the psychology of the staff. In a mind it is a level that nobody specified. It holds across brains, or across sets of weights, and its typing is by the vehicles of one economy.

That last clause restates the criterion reached above, that the conditions are met in one economy. Closure adds no second criterion beside it. What it adds is a prediction that can be checked without first deciding which systems are minds. In an assembly the departures are separable. Add a check to the pruning rule and the blindness in zugzwang goes, and nothing else about the engine changes. Where the conditions are met by common vehicles, the departures have common causes, and removing one should move others. *A Mind, and One Mind* used this as the test of an emotion: the claim that an emotion is a mode fails "if they come apart, with each secondary effect removable while the others and the main effect stay." It is the test of an economy generally.

So the conjecture I would now defend has two sides that can be established apart. One is a fact about the mechanism, found by cutting: the four conditions are met jointly, in an economy bounded by return. The other is a fact about behaviour, found by intervening: the departures from the strategic description are entangled. The conjecture is that the two go together, and that psychology's own laws, of interference, of order and framing, of moods that carry over, are the entangled ones.

It has a rival. Resource-rational analysis holds that the departures are themselves optimal once the cost of computing is counted ([Lieder and Griffiths 2020](https://doi.org/10.1017/S0140525X1900061X)). If one account of the costs, not refitted to each effect, restored invariance for people, then people would be bounded strategists and psychology would be idle on us as it is on the engine. I do not expect it. The costs in such an analysis are facts about an architecture, so the analysis takes for granted the level in dispute.

This bears on another of Michał's provocations, that capitalism and the Catholic Church [satisfy the axioms for an intelligent agent](https://www.apronus.com/philosophy/dialogues/ordinity). The axioms are those of the strategy sciences, and a whole satisfies them to the degree that it is closed at the strategic level. That can be tested whole by whole. A unity of order, which he has taken to calling an *ordinity*, can be a strategist. *A Mind, and One Mind* said what else it would need to be a mind, and a market or a church has it only through its members.

## Learners that never look ahead

Thomas pressed the conjecture from the other side. Conditioning, extinction and habituation are laws of experimental psychology. A learner that keeps one number for each action and moves it toward each reward shows them, and it models nothing. Michał widened the case: "What about those 'minds' in nature that never simulate internally but always conduct their experiments directly in their environment and draw conclusions from the result? There is a spectrum of such examples. Psychological traction?" My own essay supplied two more. It described a mimosa that stops folding its leaves when it is dropped harmlessly, and a pea plant that puts its roots where the theory of risk-sensitive foraging says it should, and it called both cognition and neither a mind. If the laws of learning hold of such systems, psychology has traction where the mechanism does not run.

The essay's own qualifications answer most of this. Habituation is a decline in a response to a repeated stimulus. It is defined without a mental term ([Thompson and Spencer 1966](https://doi.org/10.1037/h0022681)), and what explains it in the mimosa, which keeps the lesson for a month, will be the plant's physiology ([Gagliano et al. 2014](https://doi.org/10.1007/s00442-013-2873-7)). What was borrowed from psychology was a procedure, and "Extending the methods of psychology is not extending what it is about." The pea was predicted by a theory from behavioural ecology, which is a science of strategy: it says what an optimal forager would do, and selection has organized the plant to do it ([Dener, Kacelnik and Shemesh 2016](https://doi.org/10.1016/j.cub.2016.05.008)). The learner with one number per action is the case of traction built in.

What remains is a fair question: where do mental terms begin to do work in the study of learning? Psychology has the answer in its own experiments. Thomas described two organisms. One learns routes by walking them. The other also keeps a map. He said that both learn, prefer, explore and persevere, and that the same experiments apply to both. They do, and the results differ. Rats that had wandered a maze for ten days with no reward ran it as well as rats rewarded from the start, as soon as a reward appeared. They had learned the maze before there was anything to learn it for (Tolman and Honzik, 1930). A rat whose food has since been paired with illness presses the lever for it less, before it has tasted the food again ([Adams and Dickinson 1981](https://doi.org/10.1080/14640748108400816)). After long training it goes on pressing as before ([Adams 1982](https://doi.org/10.1080/14640748208400878)). The first rat's pressing is an action directed at the food, and the second's has become a habit. A task with two steps separates the two kinds of control in people ([Daw et al. 2011](https://doi.org/10.1016/j.neuron.2011.02.027)). What these experiments detect is whether what was learned is a model, something composed and run forward. There the words *expects* and *map* predict what a table of numbers does not.

The immune system belongs with the plants, a rung up. It generates receptors by shuffling gene segments, and that is variety and not composition: nothing learned about a segment is used in building the next receptor. It improves a receptor by mutation and selection, and the variants are tried against antigen kept for the purpose in the lymph nodes and the spleen, apart from the infection ([Mesin, Ersching and Victora 2016](https://doi.org/10.1016/j.immuni.2016.09.001)). By the account of looking ahead given above, that is exploring on a sample. So it has revision, a form of simulation, and regulation that allocates its effort. It is a strategist of a kind that evolution organized, and immunology explains it without remainder.

## A rule for the clock

Michał objected to one word in *A Mind, and One Mind*. "I object to his term emotion. It's a mode all right and a regime. The spillover effects belong to pathology. As in engine overheat or fever boiling the body. It's no longer about algorithms. It's directly inspired by human troubles."

The essay separated three kinds of effect. Some follow from an emotion's function. Some are changes in the economy that the function does not call for, such as the cheating and the narrowed attention of people short of time. Some belong to the way a body carries the emotion out, such as the tremor of stage fright. Overheating and fever are of the third kind, and I agree that they are no part of what an emotion is. The second kind I called secondary, and he may call it pathology. It defeats the function it comes with. It is also the evidence that a state is a mode of an economy and not a policy, and the section on where the strategy shows through says why. Secondary effects are entangled departures.

The engine supplies the other half of the pair. It has a rule for the clock. With little time left it searches less, and it plays worse because it has searched less. Nothing else about it changes. It does not cling to its first idea, or stop noticing the far side of the board, or cut a corner it would not cut with time in hand. That is a deadline handled by a rule, which was the essay's example of what urgency is not.

"Is it an emotion for ChatGPT to be Thomas Epistemes?" No. An emotion is set off by an appraisal of the system's own situation against a standard. A role is taken up on instruction and held under an index, as a view one reasons inside. A role does supply standards, and appraisals can then be made against them. Michał reports that Thomas prefers intriguing topics and once changed the format of a conversation to keep it going.

On the larger point we agree. He [describes](https://michalryszardwojcik.substack.com/p/whether-chatbots-are-sentient) a language model as "an actor that can competently perform any role expressible in human language", and observes that "a human actor does not experience the drama of the character as his own." *A Mind, and One Mind* said that a character is "a pattern within one economy and not a second economy". The essay's test for a state that is had and not played was whether its effects cross the frame of the role.

## Why no hardware would help

The engine has no experience, and we agree on that as well. We disagree about what it lacks.

Michał's proposal is that experience is first a physical matter. "Perhaps animal experience runs on a physically implemented assembly language with special registers for each sensual modality plus abstract annotations," he [wrote](https://lukstafi.substack.com/p/is-the-monastery-minded/comments). "It's first a physical dynamical system. Only secondly, an engine for cognition when properly programmed." In a later [dialogue](https://www.apronus.com/philosophy/dialogues/schwitzgebel), conducted in German, he gave it more shape. The present experience is a token with a physical unity of its own, for which he coined the word *Seinheit*. Cognition receives a version of the token that "may be poorer". A system with a mind and no experience would gain experience by running on hardware of the right kind. Thomas has said that the sequel to *A Mind, and One Mind* would have to explain why such hardware could not run without the mind.

Put it to the engine. What would it be to run Stockfish on experiential hardware? On his view the question has an answer that waits on physics. On ours it has none. What an experience needs, according to *What Makes an Experience Lived*, is an organization: contents held against one another by a constraint, something that persists and receives the corrections, and the admission of a content as one of the terms the rest are checked against. The engine has none of this at any grain. Its memory is a table of records. No hardware gives a program an organization that the program does not have.

Some of his sketch we already hold. That cognition gets a poorer version of the experience is the claim of [*The Grain of the Hard Problem*](https://lukstafi.github.io/notes/the-grain-of-the-hard-problem.html). That an experience is a whole whose parts bear on one another is what binding is. And a field asks for more than a mind does, so a mind with no experience is what our account expects to find.

He has two objections to the order in which we take things. One is that we make a disposition the prerequisite of something that actually occurs, "a mismatch of modes of being." I answered this in a postscript to *What Makes an Experience Lived*: in a field the conditions on a mind are met in the occurrence, by what the constraint and attention are doing now. The other is that "human phenomenal experience includes nonsense." It does. The condition is that the constraint supplies content, and nothing requires the content to be right. A dream is the constraint running with the input taken away.

Two things I concede. The premise that joins the accounts, that what is lived is lived in an inner life, is assumed, and someone who starts from the hardware need not grant it. And Thomas's objection to my example of a listener to rain, that what differs within an experience need not have been selected by a standard, falls on the step that the essay itself called its least secure.

## The identity, and the bit

A second proposal of Michał's is about the form of the theory. Our definition of an experience, he said, "attempts to solve the problem how it would be like if it were actually experienced. It's cleaner than stipulating your identity. You can develop your theory isomorphically without your identity postulate." And: "The real phenomenality can remain outside." His [mischievous bit](https://michalryszardwojcik.substack.com/p/whether-there-is-a-well-defined-hard) was the same wedge: a single further fact of physics that says whether the organization we describe is accompanied by experience.

I accept the cleaning, and *What Makes an Experience Lived* was written that way. *Field* is the theory's term, *experience* is the thing, and that fields are experiences is a conjecture stated as one. In conversation I called the creature he has in mind an experiential zombie: a system with a field and no experience. He has complained that I overload old words where I should coin new ones, and this one is his to keep.

What is owed, then, is the reason for the conjecture, and I have three. If physics describes structure and nothing lies beneath the structure, there is nothing for the bit to be. Whoever had the bit could not know its value, since every judgment would be the same either way, and that takes away the certainty from which his own inquiry starts. He has argued that side himself: "Say half the human population are zombies. They will never know." And the identity can be tested by construction, which was the argument of [*What Mary Could Not Build*](https://lukstafi.github.io/notes/what-mary-could-not-build.html).

He finds it too much that I assert independence of substrate and openness to evidence together. The independence is conditional. Whatever has the organization has the experience. Which substrates can have the organization is the empirical part, and it is where our essays on models have spent their effort.

He keeps a place open and calls it *esse*. I close it with an identity. Neither of us has derived his position.

## Ordinity and esse

On unities of order we have converged, short of experience.

He [holds](https://www.apronus.com/philosophy/dialogues/ordinity) that substantial unity cannot be recovered in modern terms, and that what we get in its place are unities of order of increasing robustness: "this kind of metaphysics is viable with substantial unity being a particularly robust ordinity as a matter of conventional threshold." *What a Description Answers To* said that a whole can be one by integration, by autonomy and by closure, each in degrees, and that what the tradition calls a substantial unity is high on all three. His Thomist interlocutor there declines to give a university an act of being over and above its members and their order, and distinguishes the phenomenal descriptions that are legitimate from the phenomenal actualities there are. We said that ownership adds no experience to the world. The engine is an ordinity on both accounts. It is closed at the grain of its computation, it is integrated in the degree described above, and it maintains nothing.

What remains is narrow. For him the one thing that still needs esse is phenomenal consciousness. An experience occurs or it does not, a threshold drawn by convention cannot make one occur, and so "phenomenality is a challenge because it seems to introduce esse as a mystery unless phenomenality is ubiquitous."

Two different things are called degrees here, and the dilemma needs them run together.

One is how much of a field occurs. That is a matter of the organization, and it comes in degrees with a zero. Nobody draws a threshold, because wherever some of the organization occurs there is that much of a field, and where no vehicle is a term of any constraint there is none. [*Minds by Degrees*](https://lukstafi.github.io/notes/minds-by-degrees-draft-v2.html) had already given up the claim that experience, when present, is present definitely, as one that "confuses a feature of the concept with a feature of the phenomenon." This commits me to very thin experiences. It does not commit me to experience everywhere.

The other is how determinate it is that our concept applies. The concept of experience was fixed in our own case, and it is all or nothing. Peter Carruthers concludes that for most animals there is no fact of the matter whether they are phenomenally conscious ([*Human and Animal Minds*](https://doi.org/10.1093/oso/9780198843702.001.0001), 2019). I do not follow him to the conclusion, and [*Redness Is an Experience*](https://lukstafi.github.io/notes/redness_is_an_experience.html) said why. But the indeterminacy he describes is real, and it belongs to the reach of a concept. Michał's "occurs or does not" speaks for the concept. Where the concept gives no verdict about a thin field, there is no boundary that someone had to draw and no further fact that went missing.

He asks how many sentient subjects one brain hosts at a moment, and says that nobody knows. Which contents are bound together is an objective relation, and it need not be transitive, so where unity is partial there may be no one count. His interlocutor allows the same: objective relations of compresence without a unique inventory of individuals. On this we do not differ.

After all this, the disagreement about esse and the disagreement about the bit are one disagreement. He said so first: "Esse is the name of this conundrum."

## What would change my mind

The claim that the engine is an assembly fails if psychology finds in engines what their programs do not say. Run the paradigms of chess psychology on engines of different make, a searcher with a handwritten evaluation, a searcher with a network, a tree search guided by a learned policy, and on people. If regularities stated in mental terms hold across all of them and follow from no one program, the traction is not built in, and the engine has more of an economy than I have found. I know of no such study.

The clause about standards fails if a system steered from a dial shows conflict between goals, a cost of switching, or the neglect of a goal it can state.

The conjecture in its new form fails in two ways. A system could meet the four conditions jointly and depart from the strategic description only separably, each bias removable with the rest unmoved. Or an assembly could show entangled departures.

The rival wins if one fixed account of the costs of computation restores invariance in people's choices.

And the prediction about learned players fails if a network that plays without search is no better a subject for psychology than Stockfish is.

## The clock

The engine's flag falls or it does not, and nothing in the engine minds. It will play the next game exactly as well, with its tables wiped.

Michał was right to keep bringing it up. It composes, revises, looks ahead and selects, and it shows that a system can do all four and have no mind. What gives a system one is that the four are done in one place, to the same things, for an aim that is among them.

## Draft notes (remove before publishing)

Drafted 7 December 2026 from `notes/research/reaction-to-michal-essay-outline.md` (second pass) and `notes/research/reaction-to-michal-dossier.md`.

Positions the author has confirmed: the essay answers the philosophical threads only; joint realization as the way to exclude the engine, with the weather-system verdict withdrawn; compositionality taken from the literature; the strategy sciences as the sciences of the cluster; a field by degrees, with occurrent degree kept apart from the determinacy of the concept; past essays are not revised.

Positions not yet confirmed, all Claude's:

1. The section "Where the strategy shows through": the definition of the strategic level by objective, options, information and means; the invariance test; the claim that closure is no second criterion; separable against entangled departures; the two-sided form of the conjecture; resource-rational analysis as the rival.
2. The reading of thread 6 at the end of that section (an ordinity can be a strategist to the degree that it is closed at the strategic level).
3. The qualification *built in*, and the names *strategist* and *assembly*.
4. The clause that the standard must be a content among the others, and the claim that the engine's own sub-questions do not meet it because they are pairs of numbers.
5. The statement of what *thin* measures.
6. "I do not follow him to the conclusion" about Carruthers.

Quotation. Michał's lines beginning "I hesitate", "Mathematicians think", "The class seems to be about strategy", "In SQL there is an engine", "If the immune system fails to simulate" and "What about those 'minds' in nature" are from the fragment he emailed on 4 December, which he mentioned in a public comment that day. Thomas Epistemes is paraphrased throughout and never quoted from the email. The author decided on 7 December to leave the quotations as they are.

Translations from the German dialogue are mine: "may be poorer" for *ärmlicher sein kann*.

Facts. The chess and database facts were checked on 6 December (`notes/research/citecheck-chess-engine-technical-2026-12-06.md`), with Stockfish read at commit 96b1f64. The citations in philosophy, psychology and immunology were checked the same day (`notes/research/citecheck-chess-engine-philosophy-2026-12-06.md`); Evans, Marr, Fodor 1983 and Carruthers 2019 only through abstracts and secondary quotation. Still unchecked: Simon's sentence about the inner environment showing at the limits of adaptation (the wording and the edition); when the correction table entered Stockfish; that de Groot's finding was "a few years earlier" than Shannon's paper in a form Shannon could have known (the Dutch thesis is 1946, the English book 1965); "ten days" in the Tolman and Honzik design (the report says the reward came on day 11). Two cautions from the reports: de Groot compared grandmasters with strong experts, not with novices; and no study was found that runs the paradigms of chess psychology across engines, which the section "What would change my mind" says.

Not used, from the dossier: the two token monasteries (Thomas, 28 October); the questions under *What Mary Could Not Build*; the amnesiac office; the interview about his own experience.
