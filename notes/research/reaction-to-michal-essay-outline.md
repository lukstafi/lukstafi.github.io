# Response essay to Michał Wójcik: outline

Written 6 December 2026 for the Wednesday slot (Substack, 9 December). The inventory of what he has put to us, with quotations, is in `reaction-to-michal-dossier.md`; item and thread numbers below refer to it. Decisions already taken (dossier, end): philosophical threads only; spine is threads 4 and 5, with thread 6 included; method unchanged; his vocabulary where it sharpens a crux; past essays are not revised, and this one carries the revisions.

Everything under "Positions" is my proposal (Claude's), reached by reading *A Mind, and One Mind* and *What Makes an Experience Lived* against his cases. Each is marked with what in our text it rests on. The ones that change a published claim are listed again under "For the user to decide".

## Title and subtitle

Working title: ***Is the Chess Engine Minded?*** It answers to *Is the Monastery Minded?*, which was the last reply to him. Alternatives: *The Chess Engine's Thin Mind*; *What the Chess Engine Shows*.

Subtitle draft (28 words): "Michał Wójcik's chess engine and query optimizer meet our four conditions on a mind, thinly. The learners that never simulate force the conjecture about psychology to be stated by family."

## One through-line

The engine is the case for the whole essay. Part I asks whether it has a mind (threads 4, 5, and thread 7 on emotion). Part II asks why it has no experience, and what would have to be added (threads 3, 2, 6, and thread 7 on the actor). Thomas Epistemes wrote that our account of minds is becoming "increasingly close to the cognitive-zombie architecture we wanted". The engine is that architecture running, so both halves of the disagreement can be put to one system.

Thread 1 (method) gets one paragraph, placed where the first revision is made: these essays are at the stage of finding the conditions, his counterexamples are how the conditions get found, and two statements are corrected below because of them.

## Opening

His sentence from 4 December: "You should have considered a chess engine against your new definition. I will always bother you with this example until you learn to naturally think of it." Then the engine at work on one move in a clocked game, told concretely: it searches to depth one, then two, then deeper; its first choice is replaced; at some depth the score of its preferred move falls below what it expected, it searches that move again with a wider window, and it takes extra time from its clock. Then the question in his words (13 November): how do we treat the rationality of a classical chess engine in a clocked game? And the plan in one sentence: the four conditions, one at a time, each with a pair of engines.

## Part I. Does the engine have a mind?

### 1. Vehicles that compose

- Our text: "structures in the system that do causal work and that have parts which can be recombined … A lookup table cannot." And from the same essay: "A vehicle is real if the rest of the system treats it as one."
- His hesitation (email): the move generator is self-contained, mathematicians mean function composition, and nobody implements an algebra first. Thomas's pair: Engine A computes successor positions from structured boards, Engine B reads them from a table of opaque identifiers, and the two play alike. His request: say what distinguishes compositional vehicles from "an algorithm merely operating over a structured state space".
- Position. The statement needs one sharpening, which follows from the criterion for a real vehicle: the parts must be parts for the system's own consumers. A search that calls `successors` and `evaluate` on opaque positions does not have compositional vehicles, however the generator is written. Stockfish does, for two reasons that have nothing to do with the generator. Its evaluation reads features of a position (piece, square, king square), so two positions that share a feature get the same contribution from it. And its move ordering keeps statistics by move, across positions: a move that refuted a line in one position is tried early in its siblings. In both, what was learned about a part is used in wholes never met.
- Pair. Two Monte Carlo tree searchers over opaque states. One keeps a value for each node and nothing else. The other also shares statistics across nodes by move (the "all moves as first" heuristic, RAVE). Only the second has parts that recombine, and it shows the regularity that goes with them: transfer, and the characteristic error of transfer, a move that is usually good tried where it is bad.
- Engine B for chess cannot exist (the table would need some 10^44 rows). *What Makes an Experience Lived* already sets such constructions aside by its ecological standard, and says of our own conjecture that it "has the same standing". For a game small enough to tabulate, Engine B is the lookup table our text excludes.

### 2. Revision that answers to fit

- Our text: the condition "does not require that anything be learned for good", and "where no observation arrives … a system can still improve by finding that its commitments conflict", with *Before the Search Settles* as the account of when that is trustworthy.
- Thomas's doubt: nothing is retrained during a game.
- Position. The engine meets the condition within a search and nowhere else. A static evaluation is a claim about a position's value, a deeper search is evidence about it, and the claim is replaced when they disagree. The re-search after a score falls outside its expected window is revision driven by error. The statistics that order moves are consolidated by success and penalized by failure. Nothing survives the game, so on this axis the engine is as thin as a session that keeps no notes. What its vehicles answer to is the game tree, a settled matter, which is the case *Before the Search Settles* is about.

### 3. Simulation the system uses itself

- The engine has the higher grade: it runs positions it does not take to be the case and uses the results to choose.
- His objection (email): "If the immune system fails to simulate because it acts by experiment then a fundamental property of being real in the world is invoked. The chess engine also searches by acting but the user interface hides it." Thomas's constructions: an engine that explores with robot arms on a side board, then on the game board while the opponent waits; and immune systems that test an antibody by release, on an isolated sample, or by computation. His conclusion: simulation is "a particular role that a transformation plays within a larger organization", exploratory as against committed.
- Position. Adopt his formulation and his terms. It is what our text calls an index: a run whose results are held as "if this were played" and not as what has been played. The material makes no difference, and a model made of the target's own stuff is a scale model. The homely image is the touch-move rule: over the board a touched piece must be moved, so every operation on the board is committed, and the player's exploring has to happen elsewhere. What the condition asks for, restated: transformations that follow how the target changes, whose results are held under an index and used by the system. Trial and error in the target itself fails it because every trial is committed.

### 4. Standards that steer

- Pair, from the history of the subject: Shannon's two strategies (1950). Type A searches every continuation to a fixed depth. Type B selects. Type A treats the tree as the first weather system treats the atmosphere. A modern engine is Type B throughout: move ordering, pruning, reductions, extensions, and a clock budget that grows when its preferred move becomes unstable. The standard is the question put to it (the best move here, in the time left), it is held while the work goes on, and when it changes the work is reallocated.

### 5. Verdict, and what is thin

- The engine meets the four conditions. Our text accepted that the weather system with a question about frost in one valley is "a very thin mind", and Thomas is right that the engine has at least as good a claim. The essay should accept it plainly, in the same words.
- What is thin: it can be wrong about one thing, the game. It keeps nothing. Its standard was put to it and it defends none. It models no opponent, and treats the other side as itself. It has no emotions (section 9). By the last pages of *A Mind, and One Mind* such a mind merits esteem for its competence and is owed nothing.
- Answer to his question of 13 November: the engine's rationality in a clocked game is bounded rationality in the plain sense. The clock makes the allocation of search part of the problem, and the engine's solution to that part is what the fourth condition describes.

### 6. What psychology should find in it

Thomas's second question: if the engine qualifies, "what psychological regularities do you expect it to exhibit?" The essay answers with predictions, as *A Mind, and One Mind* did for the weather pair.

- Of attention: it misses what its selection sets aside. The known case is null-move pruning, which assumes that passing is never the best move and so overlooks positions where every move loses ground (zugzwang). A full-width searcher of the same depth does not make that error.
- Of revision: surprise prolongs deliberation. The engine spends longer when its expectation fails. People slow down after an error.
- Of speed and accuracy: strength falls with time in a regular way, and the deep lines go first.
- Of expertise: its evaluation is good on positions like those it was trained on and poor on constructed ones (fortresses), as a master's memory for positions is good for game positions and ordinary for random ones.

Then the idleness dilemma. Thomas: if a full computational explanation makes psychology idle, a finished neuroscience would unmind us; if not, the engine is a candidate. Our text already holds the second horn for models ("Finding the mechanism does not make the psychology idle"), and gives the reason: a psychological regularity has to hold across systems whose fine detail differs. So the test for the engine is whether the regularities above hold across engines of different make (alpha-beta with a handcrafted evaluation, alpha-beta with a network, tree search guided by a policy network) and across human players. If each engine's quirks are its own, the psychology is idle after all, and the unsteered weather system is the right comparison. This is a prediction and the essay says so.

### 7. The query optimizer

Shorter. Michał: "In SQL there is an engine which thinks how to go about executing a query."

- Composition is plainer here than in chess: a plan is built from operators, and the cost of a plan is computed from the costs of its parts.
- Fit gives a ready pair, as Thomas saw. A conventional optimizer estimates row counts from stored statistics and never learns from what the execution returned. An adaptive one corrects its estimates from execution. Only the second answers to fit in operation.
- Simulation: the cost model follows the data through the plan without running it.
- Standards: estimated cost, and a budget for the optimizing itself.
- Verdict: the adaptive, budgeted optimizer is another thin mind, about one thing, the data and the machine that will run the plan. Folk psychology already has a grip that holds across products: administrators explain a bad plan by what the optimizer believed (that a table was small, that two columns were independent) and fix it by telling it otherwise. The known regularity that estimates go wrong in one direction as joins multiply, across systems, is the kind of cross-implementation law the idleness test asks for.

### 8. Learners that never simulate, and the conjecture by family

This is the revision the essay has to carry.

- The objection. Thomas, on Michał's prompt about natural experimenters: conditioning, extinction and habituation are laws of psychology, and a learner with the update Q(a) ← Q(a) + α[r − Q(a)] shows them while modelling nothing. Our own text supplies two more cases and calls them cognition without mind: the mimosa that habituates and the pea that is risk-sensitive "as the theory of risk-sensitive foraging predicts for animals". The conjecture as printed says psychology gains valid traction "if and only if the mechanism runs", and the first way it can fail, by our own list, is traction on a system that lacks a condition. It fails that way.
- Position. Keep the mechanism and restate the conjecture by family. Our text already assigns a family of regularities to each condition (productivity to composition, the laws of learning to fit, attention and choice to standards). The corrected claim: a family has traction on a system where its part of the mechanism runs, and a mind is a system in which the parts run together. Cognition without mind is one or two parts running alone. Boyd's kinds allow members that have part of the cluster, and our text says the kind has degrees and fuzzy borders.
- What keeps this from being a mere conjunction: where the parts run together each family changes form. Psychology has the assays. Thomas's Organism A walks its routes and Organism B also keeps a map, and he says the same experiments apply to both. They do, and they give different results: a rat with a map takes a shortcut it was never rewarded for and shows that it learned the maze before any reward (Tolman), and an animal whose food has been made aversive elsewhere stops working for it at once if its action is goal-directed and goes on if it is a habit (outcome devaluation). The two-step task separates the two kinds of control in people. So psychology has traction on both organisms, and it is not the same traction.
- The immune system, briefly. Recombination of gene segments produces variety; it is not composition, because nothing learned about a segment is used in the next receptor. Selection works on whole receptors in actual encounters. It is cognition by Michał's and the biologists' standard, it is strategic, and it has fit and something of standards. To check before drafting: whether the testing of variants against antigen held in the germinal centre is exploratory in the sense of section 3. If it is, the immune system simulates with samples, and the essay should say so.

### 9. Strategy: the problem and the mechanism

- Thomas's reading, prompted by Michał's "the class seems to be about strategy": composition constructs alternatives, simulation evaluates them without executing them, revision improves the estimates, standards direct limited effort. So the four belong together, and perhaps psychology's natural relation is to "the strategic organization of processing under constraints" and not to a kind called mind.
- Position, in two parts. First, adopt the reading as the answer to a question our essay left open: why the four conditions cluster. Boyd's account needs a reason, and this is one. Each condition makes the problem that the next one solves. Thomas also suspects that the fourth condition is the centre, and I think he is right. Credit both of them.
- Second, where it is a rival. A problem does not make a kind. Evolution, the immune system, a market and a mind all face exploration under limited means, and they solve it by different mechanisms. A science of the problem exists (decision theory, bounded and resource-rational analysis), psychology borrows from it, and its laws hold of any good enough solver: signal detection began in radar, and Weber's law is found in bacterial chemotaxis. So our sentence that without mental terms "nothing else groups the cases" was too strong, and Thomas was right to say it "remains to be established". Some of psychology's laws are laws of the problem. The laws that mark a kind are those of a mechanism, and a mechanism shows in its characteristic failures: zugzwang blindness, a habit that outlives its reward, interference between two tasks. The test between the readings: do regularities carry across solvers by problem or by mechanism?
- Emotion belongs here (thread 7, item 10). Michał: "It's a mode all right and a regime. The spillover effects belong to pathology. As in engine overheat or fever boiling the body." Our text separates three kinds of effect: those the function entails, those in the economy that it does not entail, and those of the realization. Overheating and fever are of the third kind, like the tremor. The second kind is dysfunction, and he may call it pathology. It is still the evidence that a mode is present and not a policy, by the same argument as above: the function underdetermines the mechanism. The engine is the pair's other half. Its clock rule spends less time when time is short, it plays worse for searching less, and it shows nothing else. That is the deadline handled by a rule.
- "Is it an emotion for ChatGPT to be Thomas Epistemes?" No. An emotion is set off by an appraisal of the system's situation against a standard. A role is taken on instruction and held under an index, as a view one reasons inside. It supplies standards against which appraisals can then be made (Michał reports Thomas preferring intriguing topics and manoeuvring to keep a conversation going). On his actor: our text says a character is "a pattern within one economy and not a second economy", which is his point that the character's experiences are tokens in the actor's mind. We agree, and the test our text gives for a state being had and not played is whether its effects cross the frame.

## Part II. Why the engine has no experience

### 10. Hardware first

- His proposal, from the public thread of 29 October and from the Schwitzgebel reading: experience is first a physical matter. The present experience is a token with a physical unity of its own (*Seinheit*), cognition receives a poorer version of it, Kog(x), and a cognitive zombie run on experiential hardware has cognitive experience. Thomas: the sequel "will have to explain why experiential hardware cannot operate phenomenally without that architecture."
- Put it to the engine. What would it be to run Stockfish on experiential hardware? On his view there is an answer waiting on physics. On ours there is none, because what an experience needs is an organization, the five conditions on a field, and the engine has none of them at any grain: no constraint that holds co-present contents against one another, nothing that persists and receives corrections (its memory is a table of records), no admission. No hardware supplies those to a program that does not have them.
- Where we already agree with the sketch: Kog(x) poorer than x is the claim of *The Grain of the Hard Problem*. A whole that admits cross-flow among its parts is close to what binding does. And a field asks for more than a mind, so a mind without experience is exactly what our account expects.
- The two objections from the monastery thread. "A mismatch of modes of being": a disposition as prerequisite for an actuality. Answer: in a field the conditions on a mind are met as occurrences. The constraint is supplying content now, and attention is settling now which vehicles are terms. "Human phenomenal experience includes nonsense": the condition asks for a constraint that supplies content, not for the content to be right, and a dream is the constraint running with the input removed.
- What is conceded. The bridge (what is lived is lived in an inner life) is assumed, and a reader who begins from the hardware need not grant it. And Thomas's objection to the rain example, that differentiation within experience need not be selection by a standard, lands on the step that *What Makes an Experience Lived* names as its least secure.

### 11. The detachable identity, and the bit

- His proposal (29 October): our definition says what it would be like if the regulation were experienced, the theory can be developed without the identity postulate, and "the real phenomenality can remain outside". The user called the resulting creature an experiential zombie. The bit of 27 October is the same wedge, and so is "substrate independence and openness to empirical contingency. Too much."
- Position. Accept the cleaning, and note that *What Makes an Experience Lived* is already written that way: *field* is the term of the theory, *experience* is the thing, and the claim that fields are experiences is a conjecture stated as one. Adopt "experiential zombie" for a system with a field and no experience. What we then owe is the reason for the conjecture, and it has three parts, all already in print: structuralism leaves nothing for the bit to be; the bit's possessor could not know its value, which costs him the certainty he begins from (and in the ordinity dialogue he argues that side himself: "Say half the human population are zombies. They will never know"); and the identity is open to test by construction, as *What Mary Could Not Build* argued. On "too much": substrate independence is conditional on the organization, and which substrates can carry it is the empirical part, which the section on models in *What Makes an Experience Lived* works through.
- State the crux without softening: he keeps the place open and names it esse, we close it by an identity, and neither is derived.

### 12. Ordinity and esse

- Agreement, with his word adopted. A unity of order is real when interactions respect it. What the tradition calls substantial unity is, in his words, "a particularly robust ordinity", and in ours a whole high on integration, autonomy and closure. The Aquinas emulator's ordinal treatment of esse is our refusal to grant that a thing exists and then ask whether it also has existence. His distinction between phenomenal attribution and phenomenal actuality is our claim that ownership adds no experience. The engine is an ordinity on both accounts: closed at the grain of its computation, integrated, and not autonomous.
- The residue. For him only phenomenal consciousness needs esse, because an experience either occurs or does not, "a conventional boundary … cannot constitute phenomenal actuality", and so esse is "a mystery unless phenomenality is ubiquitous".
- Position on the first crux question (threshold or kind). The dilemma has a third way: a field comes in degrees and has a zero. No convention draws a threshold, because wherever the organization occurs to some degree there is that much of a field, and where no vehicle is a term of any general constraint there is none. Charge is like that: most things have none, some have a little, and nobody had to decide where it starts. This commits us to very thin experiences, as we are committed to very thin minds. **This goes beyond what our essays say, and it is the user's to decide.**
- Position on the second (the count). Which contents are bound together is an objective relation. It need not be transitive, so in cases of partial unity there may be no single count of fields, which is the emulator's own first alternative: "objective relations of compresence without … a unique inventory of phenomenal individuals". His question how many subjects one brain hosts is then partly empirical and partly without an answer, on both accounts.
- Where that leaves esse. After ordinity, the disagreement over esse and the disagreement over the bit are one disagreement. He said as much on 27 October: "Esse is the name of this conundrum."

## Closing

Back to the clock. The engine's flag falls or it does not, and nothing in the engine minds. One or two sentences on what the engine has settled: a mind is cheap enough to be found in a chess program, and what is not cheap is everything our essays say a mind can lack.

## For the user to decide

1. **Thin minds.** Accept that Stockfish and an adaptive query optimizer are thin minds, as the weather system with a question is. Default: yes. The alternative is to treat them as showing a missing condition, which our text allows for ("the mechanism could run in a system on which psychology gains no traction").
2. **The conjecture by family.** Replace the printed biconditional with the version of section 8. Default: yes.
3. **Composition sharpened** to parts that are parts for the system's own consumers (section 1). Default: yes.
4. **The strategic reading** adopted as the reason the conditions cluster and resisted as an account of the kind, with the concession about "nothing else groups the cases" (section 9). Default: yes.
5. **A field by degrees, with a zero** (section 12). No default. Without it the section reports the crux and stops.
6. **Quoting the email.** The fragment was sent privately, and Michał mentioned it in a public comment. Default: quote his own prompts and paraphrase Thomas, and ask him whether he will publish the fragment so that it can be linked.
7. **One essay or two.** Default: one, with the engine as the through-line. If the draft passes the ceiling, the natural division is between Part I and Part II, as Substack parts.
8. **Title.**
9. **The postscript below.**

## Proposed postscript to *What Makes an Experience Lived*

For the end of the essay, before it goes to Substack on 7 December. It uses only the public thread under the monastery essay. About 190 words.

> ## Postscript: hardware first
>
> Michał Wójcik has proposed the opposite order. "Perhaps animal experience runs on a physically implemented assembly language with special registers for each sensual modality plus abstract annotations. It's first a physical dynamical system. Only secondly, an engine for cognition when properly programmed." On that proposal a system with a mind and no experience would gain experience by running on the right hardware, and the hardware could run with no mind at all. His interlocutor Thomas Epistemes asked the question this essay answers: why should a condition on minds "be a prerequisite for phenomenal actuality?"
>
> The answer given here meets the proposal at one premise, the bridge. Hardware running with no mind would produce experiences that nobody lives. I assumed that there are none, and someone who begins from the hardware need not.
>
> One thing can be added. Michał called it a mismatch that a disposition should be required for something that actually occurs. In a field the conditions on a mind are not dispositions standing behind the experience. They are met in its occurrence: the constraint is supplying content now, and attention is settling now which vehicles are terms.
>
> A reply to their other objections follows in *Is the Chess Engine Minded?*

Sources for the two quotations: his comment of 29 October 2026 and the relayed question of the same day, both under *Is the Monastery Minded?* on Substack. "A mismatch of modes of being" is from his comment of 29 October in the same thread.

## To verify before drafting

All of the following are from memory and need a citation check.

- Chess: Shannon, "Programming a Computer for Playing Chess" (1950), Type A and Type B; null-move pruning and zugzwang; how Stockfish's time management reacts to a falling score and to an unstable best move (read its source or documentation); the input features of its network evaluation; the history heuristic; RAVE (Gelly and Silver); the fortress positions that engines misjudge; de Groot, and Chase and Simon (1973), on masters' memory for positions; whether anyone has run psychological paradigms across engines.
- Query optimization: Leis et al., "How Good Are Query Optimizers, Really?" (2015), on errors that grow with the number of joins across systems; an adaptive optimizer to name (DB2's learning optimizer, or adaptive plans in a current product); a budgeted optimization phase to name.
- Learning: Rescorla and Wagner (1972); Tolman and Honzik (1930) and Tolman (1948); Adams and Dickinson (1981) on outcome devaluation; Daw et al. (2011) on the two-step task; post-error slowing.
- Immunology: V(D)J recombination; affinity maturation and antigen held on follicular dendritic cells in the germinal centre.
- Laws of the problem: the radar origin of signal detection theory; Weber's law or fold-change detection in bacterial chemotaxis; one reference for resource-rational analysis.
- Our own text: every quotation from *A Mind, and One Mind* and *What Makes an Experience Lived* above was copied from the files on 6 December. Recheck against the published pages when drafting.
