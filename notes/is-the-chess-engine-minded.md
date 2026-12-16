---
title: "Is the Chess Engine Minded?"
subtitle: "A chess engine composes, revises, looks ahead and spends effort where it counts, but in parts that seldom hear back from one another. It is a strategist, with at most a sliver of a mind."
author: "Łukasz Stafiniak and Claude (Anthropic)"
date: 2026-12-06
---

"You should have considered a chess engine against your new definition," Michał Wójcik [wrote](https://lukstafi.substack.com/p/a-mind-and-one-mind-part-1/comments) under [*A Mind, and One Mind*](https://lukstafi.github.io/notes/a-mind-and-one-mind.html). "I will always bother you with this example until you learn to naturally think of it." He had asked once already, [under another essay](https://lukstafi.substack.com/p/presumed-normal/comments): "How do you treat the rationality of a classical chess engine in a clocked game?"

Watch Stockfish spend its time on one move. It searches to a depth of one move, then of two, then deeper, and after each pass it has a preferred move. The depth is nominal. On every pass the engine cuts most lines short, follows a few well beyond the stated depth, and at the end of each line plays out the captures until the position is quiet. On some pass the move it has preferred turns out worse than it expected. The score falls below the range the engine had allowed for, and it searches again with the range widened. Its choice changes. Because the choice has changed and the score has dropped, it takes more of its clock for this move than it had set aside. Then it plays.

Of a person we would say that she looked ahead, was surprised, thought again, and took her time because the position had turned out to be hard. *A Mind, and One Mind* stated four conditions under which words like these are literally true of a system. Is the engine minded, then?

Michał put the question to Thomas Epistemes, the chatbot he argues with, and sent me the exchange. Thomas found that the engine met all four, with a doubt about one. Michał's reply was one line: "I hesitate whether it has composable mental units." I think the hesitation is right. The engine meets the four conditions as I printed them, and it has next to nothing of a mind. What it shows is something the conditions left unsaid.

> **How Stockfish chooses a move.** A sketch of one search thread in the development version of late 2026 ([source](https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/search.cpp)). It keeps the structure and a few of the constants, and leaves out most of the side conditions. A score is from the side of the player to move, in units of which a pawn is worth 208. The bounds `α` and `β` mark the scores that still matter. A line that scores `α` or less does not improve on what the mover already has, and a line that scores `β` or more is better than the opponent needs to allow.
>
> ```
> choose_move(root):
>   for D = 1, 2, 3, …                      # one pass; D is its stated depth
>     α, β = mean − δ, mean + δ             # mean of the best move's scores
>     loop:
>       v = search(root, α, β, D)
>       if   v ≤ α:  β = α;  α = v − δ      # the score fell below the range
>       elif v ≥ β:  α = β − δ;  β = v + δ  # it rose above; retry shallower
>       else break
>       δ = 1.38 · δ
>     if elapsed > share · falling · unstable · settled · lopsided:
>       play the best move
>
> search(p, α, β, d):
>   if d ≤ 0:  return quiesce(p, α, β)
>   e = TT[key(p)]                        # move, score, bound, depth, net(p)
>   if e.depth ≥ d and e.bound settles e.score against β:  return e.score
>   s = net(p) + corr(p)                  # one number, and its correction
>   if s < α − 339·d:  return quiesce(p, α, β)
>   if s − margin(d) ≥ β:  return a score between β and s
>   if s ≥ β − 14·d + 368 and the mover has more than king and pawns:
>     v = −search(pass(p), −β, −β + 1, d − R)        # R = 7 + d/3 + …
>     if v ≥ β and (d < 16 or search(p, β − 1, β, d − R) ≥ β):  return v
>   best = −∞;  n = 0
>   for m in order(p, e.move):
>     n = n + 1
>     r = 0 if n = 1, else base(d, n) − a·hist(m) − b·|corr(p)| ± …
>     if n ≥ (3 + d²)/2:  drop the quiet moves not yet tried
>     if m captures or checks:  skip m if the exchange loses more than 173·d
>     else:  skip m if hist(m) < −4346·d or s + 112·(d − 1 − r) + 152 ≤ α
>     x = 0
>     if m = e.move and d ≥ 6 and search(p without m, …, d/2) < e.score − d:
>       x = 1, 2 or 3                                # the only good move
>     v = −search(p·m, −α − 1, −α, d − 1 + x − r)    # reduced; is it above α?
>     if v > α and r > 0:  v = −search(p·m, −α − 1, −α, d − 1 + x)
>     if v > α and p is on the main line:  v = −search(p·m, −β, −α, d − 1 + x)
>     if v > best:  best, bm = v, m;  α = max(α, v)
>     if v ≥ β:  break
>   if some move raised α:
>     hist(bm) += bonus(d);  hist(m′) −= malus(d) for the other moves tried
>   TT[key(p)] = (bm, best, bound, d, net(p))
>   corr(p) += c·(best − s)·d
>   return best
>
> quiesce(p, α, β):                       # captures only, to no stated depth
>   s = net(p) + corr(p)
>   if s ≥ β:  return a score between β and s        # standing pat
>   best = s;  α = max(α, s)
>   for each capture m that does not lose material:
>     v = −quiesce(p·m, −β, −α);  update best and α, and break, as above
>   return best
> ```
>
> `key(p)` is a 64-bit hash of the whole position, and `TT` is a table of entries filed under it. An entry holds the best move found, its score, whether the score is exact or a bound, the depth of the search that produced it, and the network's number.
>
> `net(p)` is the evaluation network. Its inputs are yes-or-no features of the position: that a given piece stands on a given square, taken together with the square of a side's own king; that pawns stand on a given pair of squares; that a given piece attacks another. A first layer of 1,024 units is kept for each side and updated as moves are made and taken back. Two layers of 32 units follow, and the output is one number.
>
> `hist(m)` stands for sums over several tables. One is indexed by the side to move and the two squares of the move. One is indexed by the moving piece and the square it goes to, and it has a copy for each piece and square of an earlier move, read for the moves one, two, three, four and six plies back. One is indexed by a hash of the pawn structure together with the piece and its square. Captures have a table indexed by the piece, the square and the kind of piece taken. An entry `h` is updated by `h ← h + u − h·|u|/L`, which moves it toward `L` or `−L` and never past.
>
> `corr(p)` is a weighted sum of entries of the same kind. One is filed under a hash of the pawns, one under a hash of the knights and bishops, one each under a hash of White's and of Black's pieces other than pawns, and three under the last move paired with the moves two, four and six plies before it. They are updated when the mover is not in check, the best move is not a capture, and the bound that the search found lies on the far side of `s`.
>
> `order(p, e.move)` gives the table's move first, then the captures by the value of the piece taken and their history, then the quiet moves by `hist`, then the captures and quiet moves that scored badly. The reduction `r` is in plies. Its base is about `1 + ½·ln d·ln n`, and some twenty terms adjust it, so that a move with a good history, or a position whose evaluation has needed much correcting, is searched deeper.
>
> The clock comes in through five factors. `share` is a fraction of the remaining time, fixed when the search begins. `falling` is 0.58 while the score holds and rises to 1.73 as the score drops below the one found at the previous move of the game and the one found four passes ago. `unstable` is `1.08 + 2.23·k`, where `k` counts the changes of best move and is halved at every pass. `settled` falls as the best move stands for more passes. `lopsided` is 0.84, and less when more than nine tenths of the search has gone into the best move.
>
> The network's weights, the rules and their constants are fixed before the game. `TT`, `hist` and `corr` are filled during it.

## The four conditions, put to the engine

### Composing

A mind's states include vehicles, structures "that do causal work and that have parts which can be recombined", so that the system "can represent a situation it has never met, by putting together what it has. A lookup table cannot." The engine has never met most of the positions it searches. It represents each as pieces on squares, and any piece can stand on any square.

Thomas counted that as meeting the condition, and Michał objected: "Mathematicians think of compositionality as function composition. The move generator module is self-contained. It doesn't matter how it's implemented. And they don't bother to implement an algebra first." Thomas then withdrew his verdict and described two engines that play the same chess. One computes the positions that can follow a position. The other looks them up in a table, under serial numbers. If only the first has vehicles that compose, he said, then the composing sits in an auxiliary part, and everything that makes the engine interesting is the same in both. He asked what distinguishes a system that has compositional vehicles from one that merely works over a domain that has structure.

The second engine cannot be built for chess. There are some 4.8 × 10<sup>44</sup> legal positions ([Tromp 2021](https://github.com/tromp/ChessPositionRanking)), and [*What Makes an Experience Lived*](https://lukstafi.github.io/notes/what-makes-an-experience-lived.html) set aside constructions that could never arise or be afforded. For a game small enough to tabulate, the second engine is the lookup table that the condition excludes. But the question survives the reply, and the literature on concepts answered it long ago. Jerry Fodor and Zenon Pylyshyn defined the classical view of cognition by two claims: mental representations have constituent structure, and mental processes are sensitive to that structure (["Connectionism and Cognitive Architecture"](https://doi.org/10.1016/0010-0277%2888%2990031-5), 1988). Structure in what is represented is not enough, and structure in the representation is not enough either. Some process of the system has to treat the parts as parts.

So ask which of the engine's processes are sensitive to the parts of a position. There are four. The move generator works from pieces and squares. The evaluation, a neural network, takes as its inputs facts such as which piece stands on which square relative to the king, and in recent versions which piece attacks which. The rules by which the search decides what to skip test the kind of move in hand: whether it captures, whether it gives check, whether the exchange it begins loses material. And the search keeps tables of statistics that are indexed by parts: by the piece that moves and the square it moves to, and by the pawn structure. A position is also more a map than a sentence. Elisabeth Camp has argued that maps compose without predication (["Thinking with Maps"](https://doi.org/10.1111/j.1520-8583.2007.00124.x), 2007), and nothing here needs more than that.

Hold on to the list of four. It matters which of them learns anything from the others.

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

The pair for this condition is as old as the subject. In the paper that founded computer chess, Claude Shannon described two strategies (["Programming a Computer for Playing Chess"](https://doi.org/10.1080/14786445008521796), 1950). Type A examines every continuation to a fixed depth. Type B follows forcing lines until the position is quiet and otherwise examines only the continuations that look worth it. Adriaan de Groot had found a few years earlier that strong players do not look at more moves than weaker ones. They look at better ones (*Thought and Choice in Chess*, 1965). A Type A program treats the tree as the first weather system of *A Mind, and One Mind* treats the atmosphere, every region alike. Stockfish keeps the outline of Type A, since each pass has a stated depth, and inside the pass it is Type B throughout. It orders the moves and drops some unsearched. It searches the moves it ranks low to a reduced depth, and looks again at full depth if one of them surprises it. It extends a move that stands out as the only good one. How deep a move is searched depends on how moves like it have fared so far in the game. And the engine budgets its clock by how unsettled its choice has been.

So the engine composes, revises, looks ahead and selects. *A Mind, and One Mind* accepted that a weather system given one question, whether there will be frost in one valley on one night, and steered by it, has "a very thin mind". Thomas drew the consequence: if that system qualifies, he could see no reason why Stockfish should not. Neither can I.

## Nothing left over

The central conjecture of *A Mind, and One Mind* was that psychological explanation gains valid traction on a system if and only if the mechanism described by the conditions runs in it. Traction was to be the evidence. So the next question is what psychology finds in the engine.

It finds things that sound right. The engine is blind to what its selection sets aside. One of its pruning rules lets the side to move pass, and stops looking if the position still seems good enough. The rule assumes that passing is never the best move, so it overlooks positions in which every move loses ground, and chess players have a word for those, zugzwang ([Tabibi and Netanyahu 2002](https://doi.org/10.3233/ICG-2002-25305)). It is slowed by surprise, as people respond more slowly after an error ([Rabbitt 1966](https://doi.org/10.1037/h0022853)). It gets worse under time pressure, and the deep lines go first.

Every one of these is a line in its source. The pruning rule is there, with the exceptions its authors added for positions where zugzwang is likely: it is not applied when the side to move has only its king and pawns, and at high depths its verdict is checked by a second search. The extra time after a falling score is a factor in a formula, and so is the extra time when the best move keeps changing ([`search.cpp`](https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/search.cpp#L576-L631)). The psychological description predicts nothing that the program does not say.

Michał has [asked](https://lukstafi.substack.com/p/what-mary-could-not-build/comments) whether we ever know everything there is to know about Stockfish, which is "a rather short piece of code compared to complete physical knowledge." We do not. Everything the engine does follows from its program, and most of it can be learned only by running the program. What is learned that way is its chess: how it handles this opening or that ending. The three effects above are of another sort. Each follows from one rule, and can be read off that rule without playing a game.

Thomas made this a dilemma for us. If a complete computational explanation makes psychology idle, then a finished neuroscience would leave people without minds. If it does not, the engine is a candidate. *A Mind, and One Mind* took the second horn for language models, and gave a reason: "the finer description belongs to one set of weights, while a psychological regularity has to hold across models whose weights differ." The reason cuts the other way for the engine. The description that holds across every copy of Stockfish is the program, and it is as general as any psychology of Stockfish could be. A finished neuroscience would not be in that position. As a science it would say what brains have in common, and that does not settle what any one of them does. What settles it is the full state of one brain, which is what Laplace's demon would know and what no science states. Psychology's regularities hold across brains that differ in that state. For the engine one description is both complete and general. For a person the two come apart.

The essay listed three ways in which traction can be spurious. It can be idle, parasitic or merely additive. The engine shows a fourth. A system that works by a rule has the rule true of it. If the rule was first found by psychologists, as the rule that an estimate moves toward what arrived in proportion to the surprise was found in the study of conditioning (Rescorla and Wagner, 1972), the system will pass for a subject of psychology, and the psychology will be restating the rule. Call such traction *built in*. It does not matter who wrote the rule. Much of what psychology finds in us was put there by evolution, and it is psychology all the same. What matters is whether the mental term says more than the rule does, and the test is an intervention. Take out the factor that gives the engine more time when its score falls, and the slowing goes. Nothing else goes with it, because nothing else rested on it. Where a mental term does work, what realizes it cannot be taken out so cleanly: other things that the term predicts change too. The test is not as clean as that sounds. Taking a rule out of the engine also changes how it spends its time, and so how deeply it searches everywhere. A change of that kind has to be told apart from one that comes through what the parts hold in common, and I do not yet know how to tell them apart in general.

Mechanism without traction was the third of the ways I said the conjecture could fail, and I said what it would mean: "a condition is missing." Michał has [complained](https://michalryszardwojcik.substack.com/p/whether-there-is-a-well-defined-hard) that I do not write like a mathematician. A mathematician handed this counterexample would ask which hypothesis it shows to be missing, and that is the right question. These essays are at the stage of finding the conditions. The proofs, if there are to be any, come after.

## Parts that do not hear back

Go back to the four processes that are sensitive to the parts of a position.

The move generator is never corrected by anything. The rules about what to skip were written by the engine's authors and tuned in test games, and no game they are used in corrects them.

The evaluation network needs more care. Its weights are fixed during play, and that cannot be the point. The weights of a language model are fixed through a session too, and *What Makes an Experience Lived* called them the session's mechanism and not something outside it. The point is what passes between the network and the search. Inside the network the pieces and squares of a position are combined, in states that have many parts. Those states depend on the position alone. The same position produces the same states, whatever the search has found out about it in the meantime. And the search reads none of them. It receives one number. In a language model the states that the weights compute are read by later layers, which correct them, and they are read again through the context. What the search learns goes elsewhere. When it finds that the number was wrong, it writes the error in a table of its own and leaves the network's states as they were.

So each of the three is consulted and learns nothing. The search puts a question to it and uses the answer, and nothing the search then finds changes how it will answer the next time. What the network answers with is a number.

*A Mind, and One Mind* had a criterion for what belongs to one mind, and it marked the criterion by error: "One mind extends over the vehicles among which errors propagate." It called such a set of vehicles an *economy*. I withdraw the mark and keep the economy. What pulls a mind together need not be fit, and fit need not pull it together. A person who reasons like a soldier, in Julia Galef's phrase, brings her beliefs into line by defending the ones she has ([Kunda 1990](https://doi.org/10.1037/0033-2909.108.3.480)). A person who reasons like a scout brings them into line by finding out (*The Scout Mindset*, 2021). Both come to be more of one mind. George Ainslie describes the opposite case. A person's interests at different horizons each answer to their own reward. The near one prevails while its reward is close, and the far one at other times. They do not merge. They bargain, and Ainslie models the will as that bargaining ([*Breakdown of Will*](https://doi.org/10.1017/CBO9781139164191), 2001). They are one person's interests all the same, because they compete for the same conduct.

What these cases share is a state that the parts have in common. In it contents bring one another up, combine, and get in one another's way. A content belongs to a mind when it is in that state. The evidence that essay gave for unity was already of this kind: the Stroop effect, and the cost of doing two tasks at once. Priming is of the same kind. People judge that *nurse* and *doctor* are both words faster than they judge that *nurse* and *butter* are ([Meyer and Schvaneveldt 1971](https://doi.org/10.1037/h0031564)).

The search hands the generator, the network and the rules a position and takes back an answer. There is no state that they and the search both write. They are outside its economy, and the same essay had a word for the relation: "An agent that sends a problem to an outside solver and pastes in the answer has delegated."

Call what a content does among a system's other contents its meaning: what it brings up, what it is taken for, what it combines with. That is meaning as psychologists measure it, and it leaves open what a content is about. A master who was shown a position from a game for five seconds set up about sixteen of its pieces from memory, and a beginner four. When the pieces had been placed at random, most of the master's advantage was gone ([Chase and Simon 1973](https://doi.org/10.1016/0010-0285%2873%2990004-2)). What stayed with the master was what the position meant.

The engine has meaning in one part and learning in another. In the network, positions that are alike produce states that are alike, and the network keeps nothing. The search keeps a great deal. What it finds out about a position it files under a sixty-four-bit key, a hash of the position, and the keys of two positions that differ by one pawn tell nothing of how much they share. So what the search learns about a position is of use when the same position comes up again, and for no other. Michał's hesitation was exact. What the search learns does not compose. What composes in the engine was fixed beforehand, and nothing the search learns reaches it.

There is one exception. The tables of statistics are indexed by parts, they are revised by what the search finds, they are used in the looking ahead, and they steer the selection, since how far a move's search is reduced depends on them. In them the four conditions are met by the same vehicles, and what the engine learns in one position carries over to others that share a part with it. A position never seen before gets a correction that is the sum of what was learned about its pawn structure, its minor pieces and each side's pieces apart from pawns. This is a small place, and it has been growing. The tables that correct the evaluation entered the engine only at the end of 2023.

So this is what the conditions left unsaid. They are conditions on one economy. The vehicles that compose have to be the vehicles that are revised, run forward and selected among. *A Mind, and One Mind* drew this line for wholes made of minds. A crowd can meet every condition through its members, and such a whole is a society. "A whole made of minds is itself a mind when the conditions are met in a state that its parts have in common." That asks two things: a state common to the parts, and the conditions met in it. The same line runs downward. A whole made of modules can meet every condition through its modules. Call it an assembly.

*A Mind, and One Mind* measured the unity of a mind by cutting: sever the parts where the cut loses least, and ask how much of the organization is lost. The method is from Integrated Information Theory. What I wanted from the theory was a unity that belongs to the system and not to a description of it. The engine shows what the cut has to count. Positions go from the search to the network and numbers come back, so influence crosses in both directions. No state is held in common across the cut. Each side writes once what the other reads, and nothing that the search learns is written where the network would read it. The parts of an assembly call one another. The parts of an economy work in a state they have in common.

The engine also reverses the order of two questions. I asked first what makes a system's states mental and then what makes them the states of one mind. The economy has to be found first. Then the four conditions are asked of it.

The same criterion says what *thin* measures. A mind is thinner the less of a system's work passes through the loop on which all four conditions are met together. For the engine that is the work done through its tables, and the rest is delegated.

## A given aim will do

In its tables, then, the engine has a sliver of what the conditions describe. Something still seems to be missing, and it is tempting to say what: an aim of its own.

The engine's question is put to it by the protocol: find the best move here, in the time left. Nothing the engine finds can alter what it is looking for. It does hold questions of its own making. Whether this move can beat the best score found so far is one, and the search asks it of line after line and revises the score as answers come in. But such a question is a pair of numbers. A person's goals are of another make. She can state them, take them apart into steps, find that two of them conflict, and drop one that has become moot. A goal held in that way means something to her: it does something among her other contents.

*A Mind, and One Mind* said: "A standard that was given will do." It would be easy to ask more of a mind, that its standard be a content among the others. Three things count against asking it.

First, a person's final aim may be no more within her reach than the engine's. On the accounts of motivation that take pleasure and displeasure to be what moves us in the end, nothing she finds out changes that she goes by them. Her deciding then has the engine's shape. She imagines outcomes, a faculty she cannot rewrite returns a value for each, and she takes the best.

Second, an engine can be handed its game. Fairy-Stockfish, a descendant of Stockfish, takes the pieces, their moves and the winning condition as a description of the game, and plays Breakthrough and Chinese chess with the same search ([source](https://github.com/fairy-stockfish/Fairy-Stockfish)). Its goal is as explicit as a goal can be, and it is consulted as the rules are. The engine has no more of a mind for that.

Third, *What Makes an Experience Lived* derives this condition from what an experience requires, and what it derives is selection by a standard and no more. Someone listening to rain pursues nothing and is no less conscious for it. If a mind needed goals of the kind a person can state, there could be experience without a mind, which that essay denies.

So the sentence stands. A given standard will do. A goal held as a content is a grade of mind and not a condition on having one, as the capacity to ask *what if* was in *A Mind, and One Mind*. The grade has its own regularities: conflict between goals, the cost of switching tasks, and failing to act on an intention one can state. The engine lacks the grade. So does the weather system with its question, and the verdict on it stands: a very thin mind.

## What the verdict waits on

If the weather system has a very thin mind, the engine's tables have a thinner one. By the conditions that is the answer, and one thing could still take it away.

The conditions take for granted that a mind's states are about things. The second speaks of vehicles that "fit what they are about". The third speaks of transformations that follow how the targets change. Psychology takes it for granted as well, since its explanations say what a system believes, expects and wants. So a mind's states have to be about something, and about it for the system, and not only for whoever reads them off.

One mark of that can be stated now: the system itself can overrule the state. The engine has the mark. A deeper search overrules an estimate, and the tables are rewritten by what the search finds. The mark does not settle the matter. When I look at the engine's score and say that White stands better, I take the number to be about the game. Whether it is about the game for the engine is a question about what makes a state about anything for the system that has it, and these essays have not yet given an account of that.

So the verdict has two parts. One is settled. Whatever mind the engine has is in its tables, and it is a sliver. The other is open. Whether the sliver is a mind depends on whether the entries in those tables are about anything for the engine. The same question stands behind the verdicts of *A Mind, and One Mind*, the favourable ones included.

## Strategists

Michał had a second example. "In SQL there is an engine which thinks how to go about executing a query."

A query says what result is wanted. The optimizer builds a plan for getting it out of joins, scans and sorts, and it computes the cost of a plan from the costs of its parts, as optimizers have since System R ([Selinger et al. 1979](https://doi.org/10.1145/582095.582099)). It runs no plan while it chooses. It estimates how many rows each step would pass on. It budgets its own effort: PostgreSQL gives up exhaustive search for a randomized one when a query draws on twelve tables or more. Thomas saw the pair for revision. A conventional optimizer estimates from stored statistics and learns nothing from what the query then returned. An optimizer with feedback corrects its estimates from execution, as DB2's did a generation ago ([Stillger et al. 2001](https://www.vldb.org/conf/2001/P019.pdf)).

The people who tend these systems explain a bad plan by what the optimizer believed: that a table was small, that two columns were independent. The explanation works across products. Every system in one well-known comparison misjudged the sizes of intermediate results, by more as the joins multiplied, and mostly on the low side ([Leis et al. 2015](https://doi.org/10.14778/2850583.2850594)). But the products share a design. Each keeps its statistics column by column, and each combines them as if the columns had little to do with one another. Errors made that way multiply with every join, and conditions that tend to hold together come out too rare. So the finding follows from the design. A belief that a table was small would be shaken when the query returned a million rows. The conventional optimizer makes the same estimate the next time. To say that it believed the columns independent is to say that it multiplied. The traction is built in.

"The class seems to be about strategy," Michał said, and Thomas worked the thought out. Read without psychological terms, the four conditions are parts of one design. Composition produces more alternatives than can be tried. Simulation evaluates an alternative without carrying it out. Revision improves the estimates that the evaluation uses. A standard says where limited effort should go. Each makes the problem that the next one solves. He suspected that the fourth is the centre of the four, and he proposed that psychology's natural relation may be to strategic organization under constraint and not to a kind called mind.

The first half of this I take with thanks. *A Mind, and One Mind* said that the conditions describe a mechanism that keeps a cluster of regularities together, and it never said why these four should be found together. This is a reason. It is also a reason to expect their work to be done wherever there is strategy, so the four alone do not mark a mind.

The second half runs into a fact about the sciences. The cluster already has sciences of its own: game theory, economics, operations research. They study alternatives, their evaluation, estimates and the allocation of scarce means directly, and they get their grip by idealizing. Preferences are complete. Choice does not depend on how the options are described or in what order they are met. Whatever is bounded is bounded by a cost that can be written down. These idealizations are what remove the psychology. Prospect theory, which *A Mind, and One Mind* listed among psychology's laws, was introduced as a record of the ways people's choices depart from expected utility ([Kahneman and Tversky 1979](https://doi.org/10.2307/1914185)).

The idealizations fit some systems better than others, and they fit best the systems that were organized directly to meet the demands of the cluster: a firm, a program. In one study of recorded games, a human player's expected score was two to three per cent lower when it was his turn to move than when it was his opponent's, in positions of the same value. For engines the effect was nearly absent ([Regan, Biswas and Zhou 2014](https://cdn.aaai.org/ocs/ws/ws1274/8859-38007-1-PB.pdf)). Having the move is no disadvantage in the theory of the game. It is one in a person.

Call a system that was organized directly to meet those demands a *strategist*. The engine and the optimizer are strategists. The strategic description leaves next to nothing over in them for psychology to explain, and what traction psychology has on them is built in.

## Where the strategy shows through

Fitting the strategic description cannot be the whole difference between a strategist and a mind. It would beg the question to say that a mind is whatever the description fails to fit.

The strategic description needs stating first, in the terms of its own sciences. It types a situation by four things: an objective, the options, the information, and the means. A system is closed at that level, in the sense of [*What a Description Answers To*](https://lukstafi.github.io/notes/what-a-description-answers-to.html), when what it does depends on its finer state only through those four. The theory of rational choice has names for the property. Amos Tversky and Daniel Kahneman called two of its forms description invariance and procedure invariance (["Rational Choice and the Framing of Decisions"](https://doi.org/10.1086/296365), 1986). The test is an intervention, and it mentions no minds. Hold the four fixed and vary what they cannot see: the wording of the options, their order, a third option nobody would choose, a second task running alongside. If the chances of the choice move, the level is not closed there.

By that test nothing is closed everywhere, and everything is closed somewhere. A grandmaster in a quiet position plays as the strategic description says, and so does an experienced trader in a market she knows. Herbert Simon said of adaptive systems that the inner environment shows through only at the limits of adaptation (*The Sciences of the Artificial*, 1969). The engine has limits too. Its blindness in zugzwang is its inside showing. So a failure of closure at the strategic level cannot be the mark of a mind.

The difference is in what takes over where the strategic description gives out. In the engine it is the program, and the departures are the program's shortcuts, one to a module. In a firm it is the rule book and the psychology of the staff. In a mind it is a third level, the one that psychology describes. It is not the strategy, and it is not the full description of one brain. It holds across brains, or across sets of weights, and its typing is by the vehicles of one economy.

That last clause restates the criterion reached above, that the conditions are met in one economy. Closure adds no second criterion beside it. What it adds is a prediction that can be checked without first deciding which systems are minds. In an assembly the departures are separable. Add a check to the pruning rule and the blindness in zugzwang goes, and nothing else about the engine changes. Where the conditions are met by common vehicles, the departures have common causes, and removing one should move others. *A Mind, and One Mind* used this as the test of an emotion: the claim that an emotion is a mode fails "if they come apart, with each secondary effect removable while the others and the main effect stay." It is the test of an economy generally.

So the conjecture I would now defend has two sides that can be established apart. One is a fact about the mechanism, found by cutting: the four conditions are met jointly, in one economy. The other is a fact about behaviour, found by intervening: the departures from the strategic description are entangled. The conjecture is that the two go together, and that psychology's own laws, of interference, of order and framing, of moods that carry over, are the entangled ones.

Michał specified a classical engine, and the specification matters, because there are chess players of another make. In them the evaluating, the looking ahead and the choosing are done by one learned network, on states that its later layers read and correct. The network that guides the search of Leela Chess Zero, examined without the search, has been found to represent in some positions the moves it expects to be played later ([Jenner et al. 2024](https://arxiv.org/abs/2406.00877)). Another network, trained to imitate Stockfish's judgments, reaches grandmaster strength at fast time controls with no explicit search at all ([Ruoss et al. 2024](https://arxiv.org/abs/2402.04494)). Whether such a player has a mind is the question that was put to Stockfish's tables, asked now of the player. But the conditions may be met in it by common vehicles through much more of its work, and then the conjecture predicts something. Its blind spots should be harder to remove one at a time than Stockfish's are.

The conjecture has a rival. Resource-rational analysis holds that the departures are themselves optimal once the cost of computing is counted ([Lieder and Griffiths 2020](https://doi.org/10.1017/S0140525X1900061X)). If one account of the costs, not refitted to each effect, restored invariance for people, then people would be bounded strategists, and what traction psychology has on us would be built in, as it is on the engine. I do not expect it. The analysis posits an architecture, "a set of elementary operations and their costs". The costs it counts are named in psychology's terms: of paying attention, of mental effort, of keeping things in memory. So the analysis takes for granted the level in dispute.

This bears on another of Michał's provocations, that capitalism and the Catholic Church [satisfy the axioms for an intelligent agent](https://www.apronus.com/philosophy/dialogues/ordinity). The axioms are those of the strategy sciences, and a whole satisfies them to the degree that it is closed at the strategic level. That can be tested whole by whole. A unity of order, which he has taken to calling an *ordinity*, can be a strategist. To be a mind it would need two things more: a state that its parts have in common, and the four conditions met in that state. A market has the first in its prices and lacks the second. The traders do their working in their own heads and post only their offers. *A Mind, and One Mind* called such a whole a society. The Church is the harder case. Its common state is its teaching and its law. A council that amends a draft in common does some of its working there. The same essay said of agents who do their working in a shared file that they are "a candidate for one mind, at the grain of what they write". The Church is a candidate to that degree. Whether a candidate is a mind is the question that was put to the engine's tables, and each candidate gets its own answer. For the Church it is whether what a council writes is about anything for the Church, and not only for the bishops who wrote it.

## Learners that never look ahead

Thomas pressed the conjecture from the other side. Conditioning, extinction and habituation are laws of experimental psychology. A learner that keeps one number for each action and moves it toward each reward shows them, and it models nothing. Michał widened the case: "What about those 'minds' in nature that never simulate internally but always conduct their experiments directly in their environment and draw conclusions from the result? There is a spectrum of such examples. Psychological traction?" *A Mind, and One Mind* supplied two more. It described a mimosa that stops folding its leaves when it is dropped harmlessly, and a pea plant that puts its roots where the theory of risk-sensitive foraging says it should, and it called both cognition and neither a mind. If the laws of learning hold of such systems, psychology has traction where the mechanism does not run.

The essay's own qualifications answer most of this. Habituation is a decline in a response to a repeated stimulus. It is defined without a mental term ([Thompson and Spencer 1966](https://doi.org/10.1037/h0022681)), and what explains it in the mimosa, which keeps the lesson for a month, will be the plant's physiology ([Gagliano et al. 2014](https://doi.org/10.1007/s00442-013-2873-7)). What was borrowed from psychology was a procedure, and "Extending the methods of psychology is not extending what it is about." The pea was predicted by a theory from behavioural ecology, which is a science of strategy: it says what an optimal forager would do, and selection has organized the plant to do it ([Dener, Kacelnik and Shemesh 2016](https://doi.org/10.1016/j.cub.2016.05.008)). The learner with one number per action is the case of traction built in.

What remains is a fair question: where do mental terms begin to do work in the study of learning? Psychology has the answer in its own experiments. Thomas described two organisms. One learns routes by walking them. The other also keeps a map. He said that both learn, prefer, explore and persevere, and that the same experiments apply to both. They do, and the results differ. Rats that had wandered a maze for ten days with no reward ran it as well as rats rewarded from the start, as soon as a reward appeared. They had learned the maze before there was anything to learn it for (Tolman and Honzik, 1930). A rat whose food has since been paired with illness presses the lever for it less, before it has tasted the food again ([Adams and Dickinson 1981](https://doi.org/10.1080/14640748108400816)). After long training it goes on pressing as before ([Adams 1982](https://doi.org/10.1080/14640748208400878)). The first rat's pressing is an action directed at the food, and the second's has become a habit. A task with two steps separates the two kinds of control in people ([Daw et al. 2011](https://doi.org/10.1016/j.neuron.2011.02.027)). What these experiments detect is whether what was learned is a model, something composed and run forward. There the words *expects* and *map* predict what a table of numbers does not.

Of these cases the immune system comes nearest to meeting the conditions. It improves a receptor by mutation and selection, and the variants are tried against antigen kept for the purpose in the lymph nodes and the spleen, apart from the infection ([Mesin, Ersching and Victora 2016](https://doi.org/10.1016/j.immuni.2016.09.001)). By the account of looking ahead given above, that is exploring on a sample. So it revises, it looks ahead after a fashion, and it allocates its effort. It does all three on the same receptors. What it lacks is composition. It generates receptors by shuffling gene segments, and that is variety: nothing learned about a segment is used in building the next receptor. Michał asked whether psychology has traction on it. Immunologists speak of memory, and they define it by the response: a faster and stronger one to a pathogen met before. Habituation is defined the same way. No mental term does work there. That is what the conjecture predicts of a system that lacks a condition.

> **Holland's classifier systems.** John Holland built a learner on the same plan, variation and selection, and gave it what the immune system lacks (Holland and Reitman, 1978; the account here follows [Bull's history](https://arxiv.org/abs/1401.3607)). A classifier is a rule: a pattern to match and a message to post. All the rules read one list of messages and post to it. A rule that leads to reward passes credit back to the rules that set it up, an arrangement Holland called the bucket brigade. New rules are bred from strong ones by crossing them, so a part that served in one rule is tried in others. That was the design, and it does not always work out so. On problems laid out to favour crossing, a climber that changed one bit at a time reached the optimum about ten times sooner ([Mitchell and Forrest](https://www.melaniemitchell.me/PapersContent/handbook-of-ec-rr.pdf), on their experiments with Holland). Later variants hold rules that predict what an action will bring about, and they find such rules by other means than breeding. One learned simple mazes with no reward in them, as Tolman's rats did (Riolo, 1991). The list of messages is a state that the rules have in common, which the engine's modules lack.

## A rule for the clock

Michał objected to one word in *A Mind, and One Mind*. "I object to his term emotion. It's a mode all right and a regime. The spillover effects belong to pathology. As in engine overheat or fever boiling the body. It's no longer about algorithms. It's directly inspired by human troubles."

The essay separated three kinds of effect. Some follow from an emotion's function. Some are changes in the economy that the function does not call for, such as the cheating and the narrowed attention of people short of time. Some belong to the way a body carries the emotion out, such as the tremor of stage fright. Overheating and fever are of the third kind, and I agree that they are no part of what an emotion is. The second kind I called secondary, and he may call it pathology. It defeats the function it comes with. It is also the evidence that a state is a mode of an economy and not a policy. Secondary effects are entangled departures.

The engine supplies the other half of the pair. It has a rule for the clock. With little time left it searches less, and it plays worse because it has searched less. Nothing else about it changes. It does not cling to its first idea, or stop noticing the far side of the board, or cut a corner it would not cut with time in hand. That is a deadline handled by a rule, which was the essay's example of what urgency is not.

"Is it an emotion for ChatGPT to be Thomas Epistemes?" No, and the question shows that the definition in *A Mind, and One Mind* was wrong. It defined an emotion as a mode, a change across the whole economy in which standards steer. A role is such a change. So are a mood, drowsiness, and what a stimulant does. The word *emotion* is used for less. Where the natural kind lies between the two I am not sure, and the definition should at least follow the word. An emotion is about something. It carries an appraisal of a situation against a standard, and it is fitting or not as the appraisal is right or wrong. A mood is about nothing in particular. James Russell defines it as "prolonged core affect without an Object", and has an emotional episode begin when the affect is attributed to one (["Core Affect and the Psychological Construction of Emotion"](https://doi.org/10.1037/0033-295X.110.1.145), 2003). The appraisal need not be what brought the mode on. Of the theorists who build emotion on appraisal, few take it for a necessary cause ([Moors et al. 2013](https://doi.org/10.1177/1754073912468165)). What marks an emotion is what the mode answers to.

A role answers to an instruction, and it is held under an index, as a view one reasons inside. A role does supply standards, and appraisals can then be made against them. Michał reports that Thomas prefers intriguing topics and once changed the format of a conversation to keep it going.

On the larger point we agree. He [describes](https://michalryszardwojcik.substack.com/p/whether-chatbots-are-sentient) a language model as "an actor that can competently perform any role expressible in human language", and observes that "a human actor does not experience the drama of the character as his own." *A Mind, and One Mind* said that a character is "a pattern within one economy and not a second economy". The essay's test for a state that is had and not played was whether its effects cross the frame of the role.

## What would change my mind

The claim that the engine is an assembly is a claim about its mechanism, and its program can refute it. It fails if there is a state that the search and the network both write, and I have missed it. The tables that correct the evaluation come nearest, and they are growing.

Whether what psychology finds generalizes across minds of different make is a further question, and I do not wager on it here. If the regularities found in people hold of a learned chess player and of a language model, and follow from no rule or problem that they share, minds are one kind in a strong sense. If each make has regularities of the same sorts and its own instances of them, there is a family of psychologies, one to an architecture. The conjecture needs only the second.

The claim that a goal held as a content is a grade with regularities of its own fails if a system steered from a dial shows conflict between goals, a cost of switching, or the neglect of a goal it can state.

The conjecture in its new form could fail in two ways. A system could meet the four conditions jointly and depart from the strategic description only separably, each bias removable with the rest unmoved. Or an assembly could show entangled departures.

The rival wins if one fixed account of the costs of computation restores invariance in people's choices.

And the prediction about learned players fails if the blind spots of a network that plays without search can be removed one at a time, as Stockfish's can.

## The clock

The engine runs out of time or it does not, and nothing in the engine minds. Its tables are cleared before the next game, and it leaves no note.

Michał was right to keep bringing it up. It composes, revises, looks ahead and selects, and it shows that a system can do all four and have next to nothing of a mind. What gives a system one is that the four are done in one place, to the same things, and that those things are about something for it.

The engine has no experience either, as I see it. Michał keeps that question apart from anything the program does, and [*What the Chess Engine Lacks*](https://lukstafi.github.io/notes/what-the-chess-engine-lacks.html) takes up his reasons.
