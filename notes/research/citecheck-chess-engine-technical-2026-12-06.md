Citation and fact check of the chess-engine (Stockfish) and query-optimizer claims for the response essay to Michał (working title *Is the Chess Engine Minded?*).
Date: 6 December 2026. Every claim was looked up on the web; where something could not be looked up, the entry says so.

## How to read this

- Verdicts: CONFIRMED / CORRECT WITH CHANGES / WRONG / COULD NOT VERIFY.
- "Stockfish master" means commit `96b1f64ec4b4bf725e6e5443fe99d14bac003f81` (30 November 2026), the tip of `master` on the day of the check. I downloaded `search.cpp`, `timeman.cpp`, `movepick.cpp`, `history.h`, `tt.cpp`, `position.cpp`, `search.h`, `thread.cpp` and the NNUE headers and read the relevant lines. Line numbers refer to that commit. The latest release is Stockfish 19 (5 September 2026). Stockfish's constants change weekly, so quote names, not numbers.
- Permalink pattern: `https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/<file>#L<from>-L<to>`
- Bibliographic data (volume, issue, pages) were checked against the Crossref record for each DOI unless stated otherwise.
- "CPW" is the Chess Programming Wiki (chessprogramming.org), a secondary source.
- A list of what was not verified at first hand closes the file.

Summary: claims 3, 6, 8, 10, 11 and 19 need changed wording. Claims 1, 5, 12, 15, 17 and 18 are right but carry a nuance worth keeping. Claim 13 has a mostly negative answer. Nothing is flatly wrong.

---

## 1. Shannon's Type A and Type B strategies

**Verdict: CONFIRMED** (one refinement to the gloss of Type B).

Read in the paper text (a transcription of the article hosted at vision.unipv.it):

- Type A: "A strategy of this sort, in which all variations are considered out to a definite number of moves and the move then determined form a formula such as (1) will be called type A strategy." (end of section 4; "form" is a typo for "from" in the transcription).
- Shannon's judgement of it: "a machine operating according to the type A strategy would be both slow and a weak player."
- Type B is defined by two improvements, not one: "(1) Examine forceful variations out as far as possible and evaluate only at reasonable positions, where some quasi-stability has been established. (2) Select the variations to be explored by some process so that the machine does not waste its time in totally pointless variations. A strategy with these two improvements will be called a type B strategy." (section 6).

So "examine only selected continuations" is half of Type B. The other half is variable depth: follow forcing lines until the position is quiet. If the essay needs one phrase: "Type B: follow forcing lines until the position is quiet, and examine only selected continuations."

Shannon writes "type A" and "type B" in lower case; the capitalised forms are later usage.

Useful aside: in the same section Shannon cites de Groot's 1946 think-aloud experiments as his evidence that masters search selectively ("the chess master examined sixteen variations ... The total number of positions considered was 44").

Citation: Claude E. Shannon (1950). "XXII. Programming a Computer for Playing Chess." *The London, Edinburgh, and Dublin Philosophical Magazine and Journal of Science*, Series 7, 41(314), 256–275 (March 1950). DOI: https://doi.org/10.1080/14786445008521796. Received 8 November 1949; first presented at the National IRE Convention, 9 March 1949, New York (which is why some sources date it 1949).

Readable text: https://vision.unipv.it/IA1/ProgrammingaComputerforPlayingChess.pdf

## 2. Null-move pruning and zugzwang

**Verdict: CONFIRMED.**

The assumption and its failure case, from CPW (https://www.chessprogramming.org/Null_Move_Pruning): "In almost all chess positions, making a null move (passing a turn) is worse than the best legal move." "One particular exception to the Null Move Observation is the case zugzwangs." "The null move will produce very bad results in zugzwang positions." The basic implementation guards against "positions where the side to move has only king and pawns", and the null move "cannot be used when the side to move is in check."

A small precision on the logic. The engine gives the opponent a free move and searches at reduced depth. If the position is still good enough (score at least beta), it concludes that some real move would be at least as good, and cuts the node off. Zugzwang is the case where every real move is worse than passing, so the inference fails.

What Stockfish master does (`search.cpp` lines 1024–1072, "Step 10. Null move search with verification search"):

- Null move is tried only if, among other conditions, `pos.non_pawn_material(us)` is non-zero: the side to move has at least one piece other than king and pawns. When in check the whole step is skipped (`if (ss->inCheck) goto moves_loop;`, line 989).
- If the null-move search returns at least beta: at depth below 16 the node is cut off at once. At depth 16 or more Stockfish runs a verification search. Source comment: "Do verification search at high depths, with null move pruning disabled until ply exceeds nmpMinPly." The node is cut off only if that search also reaches beta.
- New in the 30 November 2026 commit: if the null-move search fails low by a small margin, the rest of the node is searched one ply shallower.

So the essay's wording is right: Stockfish both restricts null move (none with only king and pawns) and verifies it (at high depth).

The verification idea has a paper: Omid David Tabibi and Nathan S. Netanyahu (2002). "Verified Null-Move Pruning." *ICGA Journal* 25(3), 153–161. DOI: https://doi.org/10.3233/ICG-2002-25305; arXiv:0808.1125. The abstract says the method, unlike standard null-move pruning, detects most zugzwangs. (CPW records a remark attributed to a Stockfish author that verification search "has almost nothing to do with zugzwang" in practice; I did not trace it to its origin.)

Stockfish permalink: https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/search.cpp#L1024-L1072

## 3. Iterative deepening with aspiration windows

**Verdict: CORRECT WITH CHANGES** (one detail: what the window is centred on).

Confirmed in Stockfish master, `search.cpp`, function `iterative_deepening()`:

- The loop increments `rootDepth` by one each iteration (lines 341–344).
- Before each depth the window is reset (lines 383–387): `alpha = avg - delta`, `beta = avg + delta`. Source comment (lines 392–393): "Start with a small aspiration window and, in the case of a fail high/low, enlarge the window progressively."
- On failure (lines 426–446): "In case of failing low/high increase aspiration window and re-search, otherwise exit the loop." On a fail low, beta is pulled down to the old alpha and alpha is lowered. On a fail high, beta is raised. Then `delta` grows (`delta += 49 * delta / 128`) and the search repeats.

The change: the window is centred on `rootMoves[pvIdx].averageScore`, a running average of the root move's score over earlier searches, not on the previous iteration's score as such. The half-width also depends on how much that score has fluctuated (`meanSquaredScore`). The textbook description (CPW: "use a guess of the expected value (usually from the last iteration in iterative deepening)") matches the essay's wording; Stockfish's version refines it.

Suggested wording: "at each new depth it expects the score to fall in a narrow window around its running estimate from earlier iterations; if the score falls outside ('fail low' or 'fail high') it widens the window and searches again."

Two further details, if useful: after a fail high Stockfish re-searches at reduced depth (`failedHighCnt`), and on a fail low it cancels a pending decision to stop on ponderhit.

Sources: https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/search.cpp#L383-L449 ; https://www.chessprogramming.org/Aspiration_Windows

## 4. Time management: best-move instability and falling eval

**Verdict: CONFIRMED.** The names exist in the current source. They are in `search.cpp`, not `timeman.cpp`.

`timeman.cpp` only computes a base budget for the move (`optimumTime`, `maximumTime`) from the clock, increment, moves to go and game ply. The per-move adjustment happens at the end of each iteration in `search.cpp` lines 576–631 ("Do we have time for the next iteration? Can we stop searching now?"):

```
totalTime = optimum() * fallingEval * reduction * bestMoveInstability * highBestMoveEffort
```

- `fallingEval` (lines 581–585): grows when the current best score is below the average score of the previous move's search (`bestPreviousAverageScore`) and below the score recorded four iterations ago (`iterValue`); clamped to a fixed range. A dropping score buys more time, a rising score less.
- `bestMoveInstability` (line 603): a linear function of `totBestMoveChanges`, the number of times the best root move changed, summed over all threads and halved each iteration ("Age out and update PV variability metric"). The counter is incremented at line 1537 under the comment "This information is used for time management."
- `reduction` / `timeReduction` (lines 587–593): "If the bestMove is stable over several iterations, reduce time accordingly", based on how many iterations ago the best move last changed (`lastBestMoveDepth`).
- `highBestMoveEffort` (lines 605–606): less time when a very large share of the nodes went into the best move (`nodesEffort`).

The search stops when elapsed time exceeds `totalTime` or the hard maximum.

Permalink: https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/search.cpp#L576-L631

I found no official prose documentation of these factors; the source is the authority.

## 5. The history heuristic

**Verdict: CONFIRMED.**

Origin and definition (CPW, https://www.chessprogramming.org/History_Heuristic): "a dynamic move ordering method based on the number of cutoffs caused by a given move"; it "was invented by Jonathan Schaeffer in 1983"; the table is addressed "either by [from][to] (the Butterfly Boards) or by [piece][to]"; "The added value is typically a multiple of depth or depth * depth." On penalties: "When a quiet move fails high, it is also common to apply a penalty to all quiet moves that were previously searched."

Stockfish master:

- `history.h` lines 123–127: "ButterflyHistory records how often quiet moves have been successful or unsuccessful during the current search, and is used for reduction and move ordering decisions. It uses 2 tables (one for each color) indexed by the move's from and to squares". Further tables: `PieceToHistory` "addressed by a move's [piece][to]"; `ContinuationHistory`, "the combined history of a given pair of moves"; `PawnHistory`, "addressed by the pawn structure and a move's [piece][to]"; `CapturePieceToHistory` for captures.
- `movepick.cpp` line 175: "Quiet moves are ordered using the history tables."
- `search.cpp`, `update_all_stats` (lines 1987–2045): the best move gets a `bonus`; then "Decrease stats for all non-best quiet moves" with a `malus`, and "Decrease stats for all non-best capture moves". The variable is named `malus`.

Two precisions:

- Stockfish rewards the move "that produces search value greater than alpha" (comment at line 1601). In most nodes that is a beta cutoff; in principal-variation nodes it can be a move that only raised alpha. "A move that caused a cutoff or proved best elsewhere" is exact; "caused a beta cutoff" is fine as shorthand.
- The tables survive from one move of the game to the next. At the start of each search `mainHistory` is scaled down (`* 720 / 1024`, line 338), not cleared; a full reset happens only in `clear()` ("Reset histories, usually before a new game").

Citations (bibliographic data from Crossref; I did not read the papers, the description is CPW's):

- Jonathan Schaeffer (1983). "The History Heuristic." *ICCA Journal* 6(3), 16–19. DOI: https://doi.org/10.3233/ICG-1983-6305
- Jonathan Schaeffer (1989). "The History Heuristic and Alpha-Beta Search Enhancements in Practice." *IEEE Transactions on Pattern Analysis and Machine Intelligence* 11(11), 1203–1212. DOI: https://doi.org/10.1109/34.42858

Stockfish permalinks: https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/history.h#L123-L145 ; https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/search.cpp#L1987-L2045

## 6. NNUE input features, incremental update, fixed weights

**Verdict: CORRECT WITH CHANGES.** The HalfKP description is right for 2020 and out of date for the current engine. The incremental update and the fixed weights are confirmed, with a caveat about what "fixed" covers.

HalfKP, from the official NNUE documentation (https://official-stockfish.github.io/docs/nnue-pytorch-wiki/docs/nnue.html): "Each feature is a tuple `(our_king_square, piece_square, piece_type, piece_color)`, where `piece_type` is not a king". "The total number of features is `64*64*5*2=40960`." HalfKA differs in that "kings are included". CPW (https://www.chessprogramming.org/Stockfish_NNUE): NNUE was "introduced in 2018 by Yu Nasu" for shogi, ported to Stockfish by Hisayori Noda (nodchip), merged into master in August 2020 and released in Stockfish 12 (2 September 2020); "HalfKAv2 as applied in Stockfish 14".

What changed since (GitHub release notes):

- Stockfish 18 (31 January 2026): "This release introduces the SFNNv10 network architecture. The network's input layer has been augmented with 'Threat Inputs' features ... These features allow the engine to 'see' which pieces are threatened more naturally".
- Stockfish 19 (5 September 2026): "This release introduces the SFNNv16 network architecture, reducing binary size by removing redundant threat features while increasing strength by introducing new pawn-pair features. The secondary neural network, introduced in Stockfish 16.1, has been retired".
- Master (`src/nnue/nnue_architecture.h` lines 39–42) uses three input feature sets: `PSQFeatureSet = Features::K32H3`, `ThreatFeatureSet = Features::FullThreats`, `PairFeatureSet = Features::PP_3Wide`. From `k32h3.h`: "Feature K32H3: Combination of the position of own king (32 buckets), a piece-square block (3 states) and piece-square positions. Position mirrored such that king is always on e..h files." So the king-relative piece-square inputs survive, with the king square coarsened to 32 buckets, and there are now also inputs for which piece attacks which and for pairs of pawns.

Suggested wording: "The network's original inputs (2020, 'HalfKP') were triples of own king square, piece type and colour, and piece square. Later versions kept king-relative piece-square inputs and, since Stockfish 18 (2026), added inputs for attack relations between pieces."

Incremental update: confirmed. CPW: "The efficiency of NNUE is due to incremental update of the input layer outputs" on make and unmake move. The official doc describes the first-layer "accumulator", updated "based on what features (columns) were added or removed", and says "The accumulator can either be updated lazily on evaluation, or on each move." Master has `forward_update_incremental` and `backward_update_incremental` in `src/nnue/nnue_accumulator.h`. A king move that changes the king bucket forces a refresh of that side's accumulator, served from a cache.

Weights fixed during play: confirmed in the sense meant. The network is read from a file ("a file with the .nnue extension, storing the neural network for the NNUE evaluation", README) and reaches the search as a `const` reference (`search.h` line 212). Training happens offline in the separate nnue-pytorch project, on "data provided by the Leela Chess Zero project" (README). I found no sentence in the official docs that says in so many words that the weights do not change during play; the claim rests on the code.

Caveat that matters for an essay about whether the engine learns. The network is fixed, but the static evaluation the search uses is not the network's output alone. Stockfish adds a "correction history" term learned during the search. `history.h` lines 147–149: "Correction histories record differences between the static evaluation of positions and their search score. It is used to improve the static evaluation used by some search heuristics." The Stockfish 18 release notes: "utilizing 'Correction History' to dynamically adjust evaluations based on patterns found during the search itself." The correction is indexed by hashes of the pawn structure, the minor pieces, each side's non-pawn material, and by the preceding moves (`search.cpp` lines 95–139). As far as I could see it is reset in `clear()` (new game) and not at the start of each search. So within a game the engine does adjust its evaluation from its own search results, by a mechanism outside the network. "Its evaluation is fixed during play" would be wrong; "the network's weights are fixed during play" is right.

Sources: https://official-stockfish.github.io/docs/nnue-pytorch-wiki/docs/nnue.html ; https://github.com/official-stockfish/Stockfish/releases/tag/sf_18 ; https://github.com/official-stockfish/Stockfish/releases/tag/sf_19 ; https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/nnue/nnue_architecture.h#L39-L42

## 7. Transposition table keyed by a Zobrist hash

**Verdict: CONFIRMED.**

CPW (https://www.chessprogramming.org/Zobrist_Hashing): at initialisation the program generates "One number for each piece at each square", plus one for side to move, four for castling rights and eight for en-passant files (781 numbers); the key is their XOR; XOR being its own inverse "allows a fast incremental update of the hash key during make or unmake moves"; "Key collisions or type-1 errors are inherent in using Zobrist keys with far fewer bits than required."

Stockfish master: `position.cpp` has a `Zobrist` namespace with `psq[PIECE_NB][SQUARE_NB]`, `enpassant[FILE_NB]`, `castling[...]` and a side key, and `do_move` updates the key by XOR (`k ^= Zobrist::psq[pc][from] ^ Zobrist::psq[pc][to]`, line 1016). `tt.cpp`, `probe(const Key key)` (lines 261–266): "Looks up the current position in the transposition table. Calling probe(key) returns true if the key is found (which may be a collision)". The 64-bit key selects a cluster of three entries, and only the low 21 bits of the key are stored to tell the entries apart (lines 97–104).

So in the table a position is its key, and two different positions that land in the same cluster with the same 21 bits are treated as one. Two notes if the essay leans on "a position is identified by a hash key":

- The key covers more than piece placement: side to move, castling rights and en-passant file are part of it.
- It holds for the transposition table but no longer for repetition detection. Current master compares both the key and the actual piece placement there (`stp->key == st->key && stp->piecePlacement == st->piecePlacement`, `position.cpp` line 1151).

Citation: Albert L. Zobrist (1970). "A New Hashing Method with Application for Game Playing." Technical Report #88, Computer Sciences Department, University of Wisconsin, Madison. Reprinted in *ICCA Journal* 13(2), 1990. (As listed by CPW; not checked against the report.)

Stockfish permalink: https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/tt.cpp#L261-L311

## 8. Lazy SMP

**Verdict: CORRECT WITH CHANGES.** "Share only the transposition table" is the textbook definition. It is not true of the current Stockfish.

The definition, from Stockfish's own glossary (https://official-stockfish.github.io/docs/stockfish-wiki/Terminology.html): Lazy SMP is "The idea of executing the search function on N many threads and share the Transposition table." CPW (https://www.chessprogramming.org/Lazy_SMP): threads "search the same root position, but are launched with different depths, and/or varying move ordering at the root node"; "Notably Stockfish 7, released in January 2016, switched from YBW to lazy SMP."

Stockfish master shares more:

- `history.h` lines 201–205: "Set of histories shared between groups of threads. To avoid excessive cross-node data transfer, histories are shared only between threads on a given NUMA node." The `SharedHistories` struct holds the correction history, the continuation history and the pawn history; each worker has a reference to it (`search.h` line 339). The from-to history (`mainHistory`), the low-ply history and the capture history remain per thread.
- The main thread's time management sums `bestMoveChanges` over all threads (`search.cpp` lines 597–603).
- When the search ends, the move played is chosen by a vote among threads (`ThreadPool::get_best_thread`, `thread.cpp` from line 339).
- The network weights are shared read-only.

The threads still search the same root independently, with no division of work. They diverge through small per-thread differences: the aspiration half-width and the null-move reduction depend on the thread index (`search.cpp` lines 384 and 1032–1034). The Stockfish 18 notes mention "refining how threads interact during a search". I did not establish in which version the shared histories arrived.

Suggested wording: "threads search the same position largely independently and communicate only through shared tables: the transposition table and, in recent versions, some of the move-ordering and evaluation-correction statistics."

Permalink: https://github.com/official-stockfish/Stockfish/blob/96b1f64ec4b4bf725e6e5443fe99d14bac003f81/src/history.h#L201-L256

## 9. RAVE / all-moves-as-first

**Verdict: CONFIRMED.** Read in the authors' preprint of the 2011 article (dated 22 March 2011, "Preprint submitted to Elsevier").

- Plain MCTS: "Monte-Carlo tree search separately estimates the value of each state and each action in the search tree. As a result, it cannot generalise between related positions or related moves."
- AMAF: "The underlying idea of the all-moves-as-first (AMAF) heuristic ... is to have one general value for each move, regardless of when it is played."
- RAVE: "the Rapid Action Value Estimation (RAVE) algorithm, shares the value of actions across each subtree of the search tree." "The basic idea of RAVE is to generalise over subtrees. The assumption is that the value of action a in state s will be similar from all states within subtree τ(s)."
- The weakness, in the authors' words (section 4.3): "The RAVE algorithm learns very quickly, but it is often wrong. The principal assumption of RAVE, that a particular move has the same value across an entire subtree, is frequently violated. There are many situations, for example during tactical battles, in which nearby changes can completely change the value of a move: sometimes rendering it redundant; sometimes making it even more vital." Their remedy, MC-RAVE, mixes the RAVE value with the ordinary per-node value and shifts weight to the latter as a node accumulates visits.

A scoping precision: the sharing is per subtree, not global. Each node keeps its own AMAF statistics, gathered from all simulations that pass through it. "Statistics for a move are shared across the positions below a node" is exact.

A sentence the essay can use: the authors draw the parallel to claim 5 themselves. "RAVE is closely related to the history heuristic in alpha-beta search. ... the history heuristic remembers the success of each move at various depths; the most successful moves are tried first in subsequent positions. RAVE is similar, but because it is a best-first not depth-first search, it must store values for each subtree."

Citations:

- Sylvain Gelly and David Silver (2011). "Monte-Carlo tree search and rapid action value estimation in computer Go." *Artificial Intelligence* 175(11), 1856–1875. DOI: https://doi.org/10.1016/j.artint.2011.03.007
- Sylvain Gelly and David Silver (2007). "Combining online and offline knowledge in UCT." *Proceedings of the 24th International Conference on Machine Learning (ICML 2007)*, 273–280. DOI: https://doi.org/10.1145/1273496.1273531. The ICML paper has a different title from the journal article.

Preprint text: https://www.cs.utexas.edu/~pstone/Courses/394Rspring13/resources/mcrave.pdf

## 10. Fortress positions and the 2017 Penrose puzzle

**Verdict: CORRECT WITH CHANGES.** The general claim has support for Leela-type engines up to about 2023 and for alpha-beta engines of 2012. I found no study that establishes it for the current Stockfish, and the Stockfish developers claim improvement. The Penrose puzzle is a publicised example but a weak one.

What is established, source by source:

- Penrose puzzle, 2017. ChessBase (Frederic Friedel, 24 April 2017, https://en.chessbase.com/post/on-human-and-computer-intelligence-in-chess): the position was published by Roger Penrose through the Penrose Institute, devised "to defeat an artificially intelligent (AI) computer but be solvable for humans"; engines give "a very high evaluation in favour of Black". The same article reports that engines given White hold the draw anyway ("defending perfectly with white!"), and Friedel calls it "Not the best example of the difference between human and machine thinking." So the puzzle shows a wrong evaluation number, not wrong play. I did not find a statement from the Penrose Institute itself, only press coverage.
- Leela Chess Zero. Hedinn Steingrimsson (2021). "Chess fortresses, a causal test for state of the art Symbolic [Neuro] architectures." *2021 IEEE Conference on Games (CoG)*, 1–8. DOI: https://doi.org/10.1109/COG52621.2021.9619010. I did not obtain the full text. As described by Zahavy et al. (next item): a set of fortress positions perturbed by adding or removing pieces; "the best performing Lc0 network did not solve all the fortress positions they considered"; "Steingrimsson concluded that Lc0 struggles to generalise to puzzle positions."
- AlphaZero. Tom Zahavy, Vivek Veeriah, Shaobo Hou, Kevin Waugh, Matthew Lai, Edouard Leurent, Nenad Tomašev, Lisa Schut, Demis Hassabis, Satinder Singh (2023). "Diversifying AI: Towards Creative Chess with AlphaZero." arXiv:2308.09175 (v3, July 2024). https://arxiv.org/abs/2308.09175. On a "Penrose set" of puzzles "including fortresses and Penrose positions", standard AlphaZero "only solved 11.76% of the Challenge set and 3.64% of the Penrose set". "there remain positions that confuse modern chess engines like Lc0". The authors attribute the failures to out-of-distribution generalisation and note that "these puzzles were collected and composed by chess players deliberately to trick computers". A team of diversified AlphaZero agents "successfully solved two notoriously challenging Penrose positions".
- Alpha-beta engines of 2012. Matej Guid and Ivan Bratko (2012). "Detecting Fortresses in Chess." *Elektrotehniški vestnik*, 2012, issue 1–2. https://ev.fe.uni-lj.si/1-2-2012/Guid.pdf. Per a search summary of the paper: "the strongest chess programs are not able to detect fortresses" (tested on Rybka and Houdini 1.5a). Not read in full; volume and page numbers not verified.
- Stockfish today. The Stockfish 18 release notes (January 2026) say search refinements "allow the engine to detect stalemates and evaluate fortresses significantly better than previous versions." That is a developer claim, not a measurement. It does mean that "Stockfish misjudges fortresses" cannot be put in the present tense on the evidence I found. I found no published test of Stockfish 17 to 19, or of current Lc0 networks, on fortress positions.

Suggested wording: "Engines have long given confident winning scores to blocked 'fortress' positions that a club player sees are drawn. A puzzle published by Roger Penrose in 2017 made the point famous, and studies in 2021 and 2023 found that Leela Chess Zero and AlphaZero still failed on many such composed positions." Avoid "both Stockfish/NNUE and Leela misjudge" as a flat present-tense statement, and avoid implying that the engine would misplay the Penrose position.

## 11. Jenner et al. 2024 and Ruoss et al. 2024

**Verdict: CORRECT WITH CHANGES** (the Ruoss paper's title changed; a small precision on Jenner).

Jenner et al.:

- Erik Jenner, Shreyas Kapur, Vasil Georgiev, Cameron Allen, Scott Emmons, Stuart Russell (2024). "Evidence of Learned Look-Ahead in a Chess-Playing Neural Network." *Advances in Neural Information Processing Systems 37 (NeurIPS 2024)*. arXiv:2406.00877 (submitted 2 June 2024). https://arxiv.org/abs/2406.00877 ; proceedings PDF https://proceedings.nips.cc/paper_files/paper/2024/file/37d9f19150fce07bced2a81fc87d47a6-Paper-Conference.pdf. (The NeurIPS venue is from a search result listing the proceedings and poster pages; I did not open the proceedings PDF.)
- Finding, from the arXiv abstract: "We present evidence of learned look-ahead in the policy network of Leela Chess Zero"; Leela internally represents future optimal moves, and these representations matter for its output in certain board states; a simple probe predicts the optimal move two turns ahead with 92% accuracy in positions with a single best line. According to a search summary, the NeurIPS abstract says "policy and value network".
- One sentence: with no search at run time, Leela's network encodes its own likely move two turns ahead, and intervening on that encoding changes the move it chooses now. Keep the hedge "in certain board states": the evidence is for tactical positions with one clearly best line.

Ruoss et al.:

- The arXiv id 2402.04494, DeepMind and the year are right. "Grandmaster-Level Chess Without Search" is the title of version 1 (7 February 2024, eight authors). Version 2 (21 October 2024) and the published paper are titled "Amortized Planning with Large-Scale Transformers: A Case Study on Chess", with ten authors.
- Published citation: Anian Ruoss, Grégoire Delétang, Sourabh Medapati, Jordi Grau-Moya, Li Kevin Wenliang, Elliot Catt, John Reid, Cannada A. Lewis, Joel Veness, Tim Genewein (2024). "Amortized Planning with Large-Scale Transformers: A Case Study on Chess." *Advances in Neural Information Processing Systems 37 (NeurIPS 2024)*. arXiv:2402.04494. https://arxiv.org/abs/2402.04494 ; https://proceedings.neurips.cc/paper_files/paper/2024/hash/78f0db30c39c850de728c769f42fc903-Abstract.html
- Finding: transformers of up to 270 million parameters, trained by supervised learning on Stockfish 16's annotations of 10 million games ("ChessBench"), yield a policy that performs no explicit search and "achieves a surprisingly strong Lichess blitz Elo of 2895 against humans (grandmaster level)". The v2 abstract is more guarded than the v1 title: Stockfish's search can be approximated well by distillation, but perfect distillation is still out of reach.
- If the essay uses the "Grandmaster-Level Chess Without Search" title, say "first circulated as"; otherwise cite the published title.

## 12. Chase and Simon 1973; de Groot

**Verdict: CONFIRMED**, with three nuances.

Chase and Simon, read in the paper:

- Three subjects: a master (M, Hans Berliner), a Class A player (A) and a beginner (B). After a 5-second view of a middle-game position from a real game, "M was able to place an average of about 16 pieces correctly on the first trial, while A and B placed about eight and four, respectively."
- Random positions: "In the random, unstructured positions there was no relation at all between memory of the position and playing strength." And "the first-trial performances of all three subjects on the random positions was even poorer than B's performance on the actual game positions."
- Their summary of the earlier Dutch result: "when chess positions were constructed by placing the same numbers of pieces randomly on the board, the masters could then do no better in reconstructing them than weaker players".

Nuance 1: the experiment had three subjects, and it replicated and extended de Groot's (and Jongman's) recall experiments, as the paper says. Credit the recall finding to de Groot; credit the detailed random-position data and the chunking analysis to Chase and Simon.

Nuance 2: "largely disappears" is the right hedge. Later work found that a small skill advantage survives with random positions: Fernand Gobet and Herbert A. Simon (1996). "Recall of random and distorted chess positions: Implications for the theory of expertise." *Memory & Cognition* 24(4), 493–503. DOI: https://doi.org/10.3758/BF03200937 (finding as reported in search summaries; not read).

De Groot, as summarised by Chase and Simon on their first page: "de Groot was unable to find any gross differences in the statistics of their thought processes: the number of moves considered, search heuristics, depth of search, and so on. Masters search through about the same number of possibilities as weaker players - perhaps even fewer, almost certainly not more - but they are very good at coming up with the 'right' moves for further consideration, whereas weaker players spend considerable time analyzing the consequences of bad moves."

Nuance 3: de Groot's weaker players were strong players, not novices (a secondary review says most of his analyses compared grandmasters with candidate masters). Later work over a wider range of skill reportedly found that search depth rises somewhat with skill: Neil Charness (1981). "Search in chess: Age and skill differences." *Journal of Experimental Psychology: Human Perception and Performance* 7, 467–476 (at second hand: a small linear relation between rating and depth, with a ceiling at high skill; not read). "Grandmasters did not search more or deeper than strong experts, but searched better moves" is the exact version of the essay's sentence.

Citations:

- William G. Chase and Herbert A. Simon (1973). "Perception in chess." *Cognitive Psychology* 4(1), 55–81. DOI: https://doi.org/10.1016/0010-0285(73)90004-2
- Adriaan D. de Groot (1946). *Het denken van den schaker: een experimenteel-psychologische studie*. Amsterdam: N.V. Noord-Hollandsche Uitgevers Maatschappij. (Doctoral thesis, University of Amsterdam. Publisher as given by CPW, which spells it "Noord-Hollandse"; not checked against a library record.)
- Adriaan D. de Groot (1965). *Thought and Choice in Chess*. The Hague: Mouton. Second edition 1978 (The Hague: Mouton; Psychological Studies 4). Reprinted 2008 by Amsterdam University Press. The English edition is a translation with additions.

## 13. Experimental-psychology paradigms applied to chess engines

**Verdict: little exists.** After five targeted searches I found no study that runs a classic paradigm of chess psychology on engines (brief-presentation recall with real versus random positions, Einstellung, search statistics of the think-aloud kind) and compares the resulting regularities across engine architectures. This is a negative search result, not proof of absence. What exists falls into five groups.

(a) Distributional comparison of human and computer play, with engines as the yardstick. The nearest thing to a psychology of engine play:

- Kenneth W. Regan, Tamal Biswas, Jason Zhou (2014). "Human and Computer Preferences at Chess." *Multidisciplinary Workshop on Advances in Preference Handling: Papers from the AAAI-14 Workshop*. https://cdn.aaai.org/ocs/ws/ws1274/8859-38007-1-PB.pdf. Abstract: "(1) The average error per move scales uniformly higher the more advantage is enjoyed by either side, with the effect much sharper for humans than computers; (2) For almost any degree of advantage or disadvantage, a human player has a significant 2–3% lower scoring expectation if it is his/her turn to move, than when the opponent is to move; the effect is nearly absent for computers. (3) Humans prefer to drive games into positions with fewer reasonable options and earlier resolutions, even when playing as human-computer freestyle tandems." They ask whether (1) "owes more to human perception of relative value, akin to phenomena documented by Kahneman and Tversky, or to rational risk-taking". The analysing engines (Komodo 6, Stockfish DD, Houdini 4, Rybka 3) are all of the alpha-beta family; engines are instruments and a comparison class here, not subjects compared by architecture.
- Adamo Cerioli, Edward D. Lee, Vito D. P. Servedio (2025). "AI sustains higher strategic tension than humans in chess." arXiv:2508.13213. Engines sustain more piece-to-piece "tension" for longer than grandmasters; "human players systematically limit tension and game complexity". I did not check whether engines of different architecture are separated.
- Jesung Park (2026). "Engine-Equal, Human-Unequal: A Reproducible Outcome Skew in Engine-Assessed Equal Chess Positions." arXiv:2607.25655. Positions Stockfish 18 rates equal are not equal in human results. Observational.

(b) Move-matching, the line the question sets aside: Reid McIlroy-Young, Siddhartha Sen, Jon Kleinberg, Ashton Anderson (2020). "Aligning Superhuman AI with Human Behavior: Chess as a Model System." *Proceedings of the 26th ACM SIGKDD International Conference on Knowledge Discovery & Data Mining (KDD '20)*, 1677–1687. DOI: https://doi.org/10.1145/3394486.3403219. (Crossref says 26th; the arXiv page says 25th.) It contains one cross-architecture comparison: depth-limited Stockfish and Leela networks of varying strength were each scored on how well they predict human moves, and neither tracks human skill level as Maia does (per the authors' blog summary).

(c) Cross-architecture comparison on test positions (performance, not psychological regularities):

- Shiva Maharaj, Nick Polson, Alex Turk (2022). "Chess AI: Competing Paradigms for Machine Intelligence." *Entropy* 24(4), 550. DOI: https://doi.org/10.3390/e24040550. "We use Plaskett's Puzzle, a famous endgame study from the late 1970s, to compare the two engines. Our experiments show that Stockfish outperforms LCZero on the puzzle." One position.
- Steingrimsson 2021 and Zahavy et al. 2023 (claim 10): fortress and puzzle sets as probes of generalisation in Lc0 and AlphaZero.

(d) Probing what the networks represent, with human concepts as the reference:

- Thomas McGrath, Andrei Kapishnikov, Nenad Tomašev, Adam Pearce, Martin Wattenberg, Demis Hassabis, Been Kim, Ulrich Paquet, Vladimir Kramnik (2022). "Acquisition of chess knowledge in AlphaZero." *PNAS* 119(47), e2206625119. DOI: https://doi.org/10.1073/pnas.2206625119. Linear probes for human concepts, plus "a behavioral analysis of opening play".
- Aðalsteinn Pálsson and Yngvi Björnsson (2023). "Unveiling Concepts Learned by a World-Class Chess-Playing Agent." *IJCAI 2023*, 4864–4872. DOI: https://doi.org/10.24963/ijcai.2023/541. A similar analysis of Stockfish's NNUE, compared with Stockfish's old hand-written evaluation. With McGrath et al. this is the closest thing to one instrument applied to two architectures, but the papers are separate and AlphaZero appears in this one mainly as related work.
- Lisa Schut, Nenad Tomašev, Thomas McGrath, Demis Hassabis, Ulrich Paquet, Been Kim (2025). "Bridging the human–AI knowledge gap through concept discovery and transfer in AlphaZero." *PNAS* 122(13). DOI: https://doi.org/10.1073/pnas.2406675122. Concepts extracted from AlphaZero and taught to four grandmasters.
- Jenner et al. 2024 (claim 11) and follow-ups.

(e) Human-side paradigms for which I found no engine counterpart: recall of real versus random positions (claim 12), and the Einstellung effect in chess (searches returned only human studies, for example an eye-tracking study by Sheridan and Reingold, *PLOS ONE*, 2013).

A sentence for the essay: "Engines have been compared with humans by the moves they choose and the errors each makes, and their networks have been probed for human concepts. I found no study that puts engines of different design through the experimental paradigms of chess psychology and compares the regularities that result."

## 14. Number of legal chess positions

**Verdict: CONFIRMED.**

John Tromp's ChessPositionRanking project (README, https://github.com/tromp/ChessPositionRanking): two independent samples of one million random positions gave estimates of 4.79 × 10^44 and 4.85 × 10^44; combined, "the number of legal chess positions is approximately (4.82 +- 0.03) * 10^44", at 95% confidence. His summary page (https://tromp.github.io/chess/chess.html): "the number is approximately 4.8 x 10^44."

Method in one sentence: positions are ranked, that is, put in correspondence with the integers of a range that covers all legal positions; random integers are drawn; each resulting position is tested for legality (reachability from the initial position, by a proof-game engine plus manual analysis); the legal fraction is scaled up.

Notes:

- It is a statistical estimate, not a count. Say "about 4.8 × 10^44".
- "Legal" means reachable by a legal game. Most such positions have many promoted pieces and would never arise in play.
- There is no journal article; the repository is the source. Cite as: John Tromp (2021). *Chess Position Ranking*. https://github.com/tromp/ChessPositionRanking

## 15. FIDE touch-move rule

**Verdict: CONFIRMED** (Article 4, specifically 4.3; one word to watch).

FIDE Laws of Chess taking effect from 1 January 2023 (approved by the FIDE General Assembly on 7 August 2022). The FIDE Handbook lists no later edition on the day of the check. Article 4 is "The Act of Moving the Pieces".

- 4.3: "Except as provided in Article 4.2.1, if the player having the move touches on the chessboard, with the intention of moving or capturing: 4.3.1 one or more of his/her own pieces, he/she must move the first piece touched that can be moved. 4.3.2 one or more of his/her opponent's pieces, he/she must capture the first piece touched that can be captured."
- 4.2.1 is the "j'adoube" exception. 4.2.2: "Any other physical contact with a piece, except for clearly accidental contact, shall be considered to be intent."
- The Handbook's glossary: "touch move 4.3 If a player touches a piece with the intention of moving it, He/She is obliged to move it."

The text says "with the intention of moving or capturing", not "deliberately". That wording is already in the 2014, 2017 and 2018 editions; "deliberately" appears only in 4.4.2, on castling. "A player who touches a piece intending to move it must move it" matches the Laws. The obligation applies only to the player having the move, and only if the piece has a legal move.

Source: https://handbook.fide.com/chapter/E012023

## 16. Leis et al., "How Good Are Query Optimizers, Really?"

**Verdict: CONFIRMED.** Read in the paper.

- Abstract: "we introduce the Join Order Benchmark (JOB) ... We investigate the quality of industrial-strength cardinality estimators and find that all estimators routinely produce large errors."
- Systems: "PostgreSQL, HyPer, and 3 commercial systems" (anonymised as DBMS A, B, C).
- Orders of magnitude (section 3.2, joins): "For all systems we routinely observe misestimates by a factor of 1000 or more."
- Growth with joins: "the errors grow exponentially (note the logarithmic scale) as the number of joins increases". "For PostgreSQL 16% of the estimates for 1 join are wrong by a factor of 10 or more. This percentage increases to 32% with 2 joins, and to 52% with 3 joins."
- Underestimation: "all tested systems - though DBMS A to a lesser degree - tend to systematically underestimate the results sizes of queries with multiple joins."
- Cause: "the true decrease is less than the independence assumption used by PostgreSQL (and apparently by the other systems) predicts." "No system tested was able to detect join-crossing correlations."

Two precisions. The large errors are in the estimates for joins; for single-table selections "the median q-error is close to the optimal value of 1 for all systems". And the paper's second headline is that these errors matter more than the cost model, which "has much less influence on query performance than the cardinality estimates."

Citation: Viktor Leis, Andrey Gubichev, Atanas Mirchev, Peter Boncz, Alfons Kemper, Thomas Neumann (2015). "How Good Are Query Optimizers, Really?" *Proceedings of the VLDB Endowment* 9(3), 204–215. DOI: https://doi.org/10.14778/2850583.2850594. PDF: https://www.vldb.org/pvldb/vol9/p204-leis.pdf. The same group published a retrospective, "Still Asking: How Good Are Query Optimizers, Really?", PVLDB 18(12), 2025; do not confuse the DOIs.

## 17. The independence assumption

**Verdict: CONFIRMED**, with the direction stated carefully.

- PostgreSQL documentation, "Extended Statistics" (https://www.postgresql.org/docs/current/planner-stats.html#PLANNER-STATS-EXTENDED): "It is common to see slow queries running bad execution plans because multiple columns used in the query clauses are correlated. The planner normally assumes that multiple conditions are independent of each other, an assumption that does not hold when column values are correlated."
- LEO paper (claim 18), section on correlation: "Optimizers usually assume independence of columns. This allows for estimating the selectivity of a conjunctive predicate as a product of the selectivity of the atomic predicates. However, correlations sometimes exist between columns, when the columns are not independent. In this case, the independence assumption underestimates the selectivity of a conjunctive predicate."
- Leis et al.: "PostgreSQL simply assumes independence and multiplies the selectivities".

Direction: the three sources say "correlated" and mean the usual case, conditions that tend to hold together (city and postal code). Multiplying selectivities then underestimates. If the conditions tend to exclude each other it overestimates; this follows from the arithmetic, and Leis et al. mention "(anti-)correlations" in passing. "When the conditions tend to hold together" is the exact phrase if the essay wants one.

Not every system applies pure independence. SQL Server's current estimator defaults to "partially correlated" predicates with exponential backoff (CE feedback page, claim 18), and Leis et al. speculate that one commercial system uses a damping factor.

## 18. LEO, feedback features, and the conventional optimizer

**Verdict: CONFIRMED** (drop "adaptive joins" and "adaptive plans" from the list of examples).

LEO, read in the paper. Abstract: "we introduce LEO, DB2's LEarning Optimizer, as a comprehensive way to repair incorrect statistics and cardinality estimates of a query execution plan. By monitoring previously executed queries, LEO compares the optimizer's estimates with actuals at each step in a QEP, and computes adjustments to cost estimates and statistics that may be used during future query optimizations. ... In this way, LEO introduces a feedback loop to query optimization ... allowing the optimizer to actually learn from its past mistakes."

Citation: Michael Stillger, Guy M. Lohman, Volker Markl, Mokhtar Kandil (2001). "LEO – DB2's LEarning Optimizer." *Proceedings of the 27th VLDB Conference*, Roma, Italy, 2001. PDF at the VLDB site: https://www.vldb.org/conf/2001/P019.pdf (it refused automated access on the day; the copy I read, with the proceedings footer, is https://15721.courses.cs.cmu.edu/spring2023/papers/18-costmodels/stillger-vldb2001.pdf). Page range COULD NOT VERIFY: 19–28 is consistent with the file name P019 and the ten-page length, but no bibliographic database was reachable to confirm it. There is no DOI.

Current mainstream features of the same kind:

- SQL Server, cardinality estimation (CE) feedback, from SQL Server 2022: https://learn.microsoft.com/en-us/sql/relational-databases/performance/intelligent-query-processing-cardinality-estimation-feedback . "Cardinality estimation (CE) feedback learns which CE model assumptions are optimal over time, and then applies the historically most correct assumption". "We identify incorrectness by looking at actual vs. estimated rows from plan operators." One assumption it adjusts is the correlation model of claim 17 (fully independent, partially correlated, fully correlated). A verified adjustment is stored as a Query Store hint. Note what is learned: which of a few fixed modelling assumptions suits a repeated query, not corrected row counts. It requires Query Store and compatibility level 160.
- Oracle, statistics feedback: https://docs.oracle.com/en/database/oracle/oracle-database/19/tgsql/query-optimizer-concepts.html . "A form of reoptimization known as statistics feedback (formerly known as cardinality feedback) automatically improves plans for repeated queries that have cardinality misestimates." The same page says "By default, adaptive statistics are disabled"; I did not work out which forms of statistics feedback that default switches off.
- "Adaptive joins" (SQL Server 2017 on) and Oracle "adaptive plans" are a different thing and should not be given as examples of learning from execution. They defer a choice within one execution. SQL Server: adaptive joins "enable the choice of a Hash Join or Nested Loops join method to be deferred until after the first input has been scanned" (https://learn.microsoft.com/en-us/sql/relational-databases/performance/joins). Oracle: "An adaptive query plan enables the optimizer to make a plan decision for a statement during execution." Nothing is carried over to the next query.

The conventional optimizer:

- SQL Server (CE feedback page): "Cardinality estimation in SQL Server is derived primarily from histograms created when indexes or statistics are created, either manually or automatically." Architecture guide: "The input to the Query Optimizer consists of the query, the database schema (object definitions), and the object statistics."
- PostgreSQL (https://www.postgresql.org/docs/current/planner-stats.html): entries in `pg_statistic` "are updated by the ANALYZE and VACUUM ANALYZE commands, and are always approximate even when freshly updated"; per column they include most-common values and histogram bounds. That PostgreSQL has no feedback from execution to estimation is my reading of the documentation's silence, not a quoted statement.
- Leis et al. on the state of practice in 2015: some commercial systems support "ex post feedback from previous query runs", but "these features are either not enabled by default or are not fully automatic."

So "a conventional optimizer estimates row counts from stored statistics and does not learn from the query it has just run" is right as a description of the basic design, with the qualification that the commercial systems have feedback features.

## 19. Optimizers budget their own effort

**Verdict: CORRECT WITH CHANGES** (the PostgreSQL threshold is stated slightly wrong; the SQL Server stage structure is real but officially undocumented).

PostgreSQL (documentation for version 19, the current one; https://www.postgresql.org/docs/current/runtime-config-query.html#GUC-GEQO-THRESHOLD). `geqo_threshold`: "Use genetic query optimization to plan queries with at least this many FROM items involved. ... The default is 12. For simpler queries it is usually best to use the regular, exhaustive-search planner, but for queries with many tables the exhaustive search takes too long, often longer than the penalty of executing a suboptimal plan."

- The change: the threshold counts FROM items (tables), and GEQO applies at 12 or more, not above 12 joins. Write "for queries over twelve or more tables".
- Why (https://www.postgresql.org/docs/current/geqo-intro.html): the normal optimizer "performs a near-exhaustive search over the space of alternative strategies. This algorithm, first introduced in IBM's System R database, produces a near-optimal join order, but can take an enormous amount of time and memory space when the number of joins in the query grows large."
- Related settings: `geqo_effort` "Controls the trade-off between planning time and query plan quality in GEQO"; `from_collapse_limit` and `join_collapse_limit` (default 8): "Smaller values reduce planning time but might yield inferior query plans."

SQL Server:

- Trading plan quality for optimization time is documented. Architecture guide (https://learn.microsoft.com/en-us/sql/relational-databases/query-processing-architecture-guide): "Some complex statements have thousands of possible execution plans. In these cases, the Query Optimizer doesn't analyze all possible combinations. Instead, it uses complex algorithms to find an execution plan that has a cost reasonably close to the minimum possible cost." "It finds a plan with a reasonable estimated cost within the time available for optimization."
- Optimizer timeout is documented (https://learn.microsoft.com/en-us/troubleshoot/sql/database-engine/performance/troubleshoot-optimizer-timeout-performance): "To limit the time it spends optimizing a query relative to executing it, the optimizer stops exploring plans when it reaches a task threshold. The threshold is based on the number of possibilities the optimizer considers, not on elapsed time." Closest to self-budgeting: "The query optimizer might adjust the timeout threshold based on the cost of the plan it has found so far. For example, if it finds a plan that appears relatively efficient, it might reduce the number of tasks it uses to look for a better plan."
- "Good enough plan found" is a real value, documented only in the plan schema: `StatementOptmEarlyAbortReason` has exactly three values, `TimeOut`, `MemoryLimitExceeded` and `GoodEnoughPlanFound` (https://schemas.microsoft.com/sqlserver/2004/07/showplan/sql2022/showplanxml.xsd). I found no official prose explaining it.
- The stages appear as counter names (`trivial plan`, `search 0`, `search 1`, `search 2`, `gain stage 0 to stage 1`, `timeout`) in `sys.dm_exec_query_optimizer_info`, where the documentation marks each of them "Internal only" (https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-exec-query-optimizer-info-transact-sql). The usual account of staged optimization comes from books and blogs, which I did not check. "Staged optimization" is safe to mention but cannot be linked to an official description.

Suggested wording: "SQL Server's optimizer stops when it has spent a budget of search steps, a budget it may shrink when the best plan so far already looks cheap, and it records in the plan whether it stopped on 'TimeOut' or 'GoodEnoughPlanFound'."

## 20. Selinger et al. and bottom-up costing

**Verdict: CONFIRMED.** Read in the paper.

- Cost measure: "COST = PAGE FETCHES + W * (RSI CALLS)", a weighted sum of I/O and CPU.
- Bottom-up search: "To find the optimal plan for joining n relations, a tree of possible solutions is constructed. ... the search is performed by finding the best way to join subsets of the relations. For each set of relations joined, the cardinality of the composite relation is estimated and saved. In addition, for the unordered join, and for each interesting order obtained by the join thus far, the cheapest solution for achieving that order and the cost of that solution are saved."
- Cost of a plan from its parts: "The costs for joins are computed from the costs of the scans on each of the relations and the cardinalities." For a nested-loop join the cost is C-outer(path1) + N * C-inner(path2), where N is the estimated cardinality of the outer composite: "N = (product of the cardinalities of all relations T of the join so far) * (product of the selectivity factors of all applicable predicates)". The independence assumption of claim 17 is visible in that formula.

"Interesting orders" is the paper's own term. I did not find the phrase "dynamic programming" in the scan's text layer; later literature names the method that way, and the PostgreSQL manual credits the near-exhaustive search to System R (claim 19).

Citation: P. Griffiths Selinger, M. M. Astrahan, D. D. Chamberlin, R. A. Lorie, T. G. Price (1979). "Access Path Selection in a Relational Database Management System." *Proceedings of the 1979 ACM SIGMOD International Conference on Management of Data*, 23–34. DOI: https://doi.org/10.1145/582095.582099. Usually cited as "Selinger et al."

Scan read: https://courses.cs.washington.edu/courses/cse444/25wi/papers/selinger79.pdf

---

## 21. Holland's classifier systems (added 14 December 2026, for the box)

**Verdict: CONFIRMED through secondary sources; two primary papers not read.**

Read: Larry Bull, "A Brief History of Learning Classifier Systems: From CS-1 to XCS", arXiv:1401.3607 (January 2014), <https://arxiv.org/abs/1401.3607>; and Melanie Mitchell and Stephanie Forrest, "Fitness Landscapes: Royal Road Functions", entry B2.7.5 of the *Handbook of Evolutionary Computation*, author's copy at <https://www.melaniemitchell.me/PapersContent/handbook-of-ec-rr.pdf> (the copy carries no year).

- Origin. Bull: the formalism was "[introduc]ed by John Holland [1976] and based around his more well-known invention – the Genetic Algorithm (GA)[Holland, 1975]. A few years later, in collaboration with Judith Reitman, he presented the first implementation of an LCS in 'Cognitive System Level 1' (CS-1) [Holland & Reitman, 1978]." Reference as Bull gives it: Holland, J.H. & Reitman, J.H. (1978), "Cognitive Systems Based in Adaptive Algorithms", in Waterman & Hayes-Roth (eds), *Pattern-directed Inference Systems*, Academic Press, pp. 313–329.
- Rules and the message list. Bull on CS-1: the system responds "based on this input, its last action, and the current contents of an internal memory space, termed a message list"; "The rule conditions are strings of characters from the ternary alphabet {0,1,#}." On Holland's revised system: "The message list is extended to enable multiple rules to post their assertions", and a rule fires when its "condition matches the external message and/or the other contents of the messa[ge list]".
- Bucket brigade. Bull: "a reinforcement learning scheme based upon an economic metaphor, known as the 'bucket brigade' (after the water passing chains of fire fighters)". He quotes Holland 1986: "Thus, the bucket brigade assures that early-acting, stage-setting classifiers receive credit if they (on average) make possible later, overtly rewarding acts".
- Breeding. Bull: "the periodically applied GA uses rule strength to select two parents, these are then combined using one-point crossover and mutated."
- The design was hard to realize. Bull: "Holland's full system was somewhat complex and practical experience found it difficult to realize the envisaged behaviour/performance".
- Royal road. Mitchell and Forrest: the functions were meant to "lay out a 'royal road' for the GA". "while the GA found the optimum on R1 in an average of ∼ 60,000 function evaluations, neither SAHC nor NAHC ever found the optimum within the maximum of 256,000 function evaluations. However, RMHC found the optimum in an average of ∼ 6,000 function evaluations—approximately a factor of 10 faster than the GA." RMHC is random-mutation hill-climbing: "Choose a locus at random to mutate. If the mutation leads to an equal or higher fitness, then set best-evaluated to the resulting string". Their conclusion: "it is not enough to invoke the Building-Block Hypothesis for this purpose." They also describe an idealized GA that beats the hill-climber, so the box says "does not always work out so" and no more. These experiments were on a plain genetic algorithm, not on a classifier system.
- Lookahead and latent learning. Bull quotes Holland and Reitman: "Cognitive maps allow the system to use lookahead to explore, without overt acts, the consequences of various courses of action." And: "Riolo [1991] was first to implement lookahead capabilities within LCS with his CFSC2 ... Rule chains which accurately map features in simple mazes with or without overt reward (latent learning) are reported to emerge under a rule discovery process which is driven by internal and external messages rather than a GA." Hence the box's "they find such rules by other means than breeding". Also: "Stolzmann [1998] presented ... the Anticipatory Classifier System (ACS) ... A famous experiment with rats in a T-maze [Seward, 1949] is simulated and the results indicate similar behaviour from the ACS." Riolo's reference as Bull gives it: "Lookahead Planning and Latent Learning in a Classifier System", in J-A. Meyer & S. Wilson (eds), *From Animals to Animats*, MIT Press, 1991.

Not read: Riolo 1991, Holland and Reitman 1978, Holland 1986, Stolzmann 1998, and the original royal road papers (Mitchell, Forrest and Holland 1992; Forrest and Mitchell 1993). The comparison to Tolman's rats in the box is the essay's; Riolo's title says latent learning, and Stolzmann's simulated experiment was Seward's.

Also for the immune-system paragraph, same day: the sentence that immunologists define memory by the response, "a faster and stronger one to a pathogen met before", is not sourced at first hand. A search reported the definition in Janeway et al., *Immunobiology*, 5th edition (2001), on the NCBI Bookshelf, and the page would not open for an automated reader. The essay gives no citation for it.

## What was not verified at first hand

- Schaeffer 1983 and 1989: bibliographic data only; content from CPW.
- Zobrist 1970: citation as listed by CPW.
- Steingrimsson 2021 and Guid and Bratko 2012: not read; findings as described by Zahavy et al. and by search summaries. Guid and Bratko's volume and pages are missing.
- Gobet and Simon 1996 and Charness 1981: findings at second hand.
- De Groot 1946 publisher: from CPW only.
- LEO page range: not confirmed.
- Jenner et al. NeurIPS proceedings entry: seen in search results, not opened.
- The Penrose Institute's own account of the 2017 puzzle: not found; press coverage only.
- No engine was run. Statements about what engines evaluate come from the cited sources.
- Claim 13's negative finding rests on five searches.
- In which Stockfish version threads began to share history tables.
