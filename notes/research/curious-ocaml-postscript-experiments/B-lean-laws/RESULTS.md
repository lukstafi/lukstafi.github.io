# Experiment B: proving in Lean 4 the map laws that Curious OCaml tests

Lean 4.36.0 (arm64-apple-darwin24.6.0, commit 611c117b), core library only: no Mathlib, no Plausible, no Lake project. Run on 28 Nov 2026. Every check went through `check.sh`, which appends one line per run to `check.log` (a copy of the scratch log is in this directory). All numbers below come from that log or from the Lean output of the runs it records.

Files:

| File | What it is | Final status |
|---|---|---|
| `BTreeNat.lean` | Base task, `Nat` keys | checks, no `sorry` |
| `BTree.lean` | Base task, any key type with decidable `=`, `<`; order laws assumed per theorem | checks, no `sorry` |
| `GrindTry.lean` | The same lemmas (Nat keys) attempted with `grind` one-liners | fails: 3 errors in 2 theorems (kept as a record) |
| `RedBlack.lean` | Probe 1: red-black type, insertion, fixed deletion (red_black.ml), lecture's deletion (laws.ml, `Given`) | checks |
| `RBTest.lean` | Probe 1(a): exhaustive tests inside Lean | checks |
| `RBProveLecture.lean` | Probe 1(b): attempted proof of the false statement, and its refutation | checks; 5 `sorry` in the abandoned attempt |
| `RBProveFixed_phase1.lean` | Probe 1(c), phase 1: first attempt at the true statement | checks; 3 `sorry` |
| `RBInv.lean` | Probe 1(c), phase 2: the decomposed invariants (`rbh`, `keys`, `DelInv`) | checks |
| `RBInvTest.lean` | Probe 1(c), phase 2: exhaustive tests of those invariants | checks |
| `RBProveFixed.lean` | Probe 1(c), phase 2: the true statement for the fixed version | checks, **no `sorry`** |
| `DatalogDirect.lean` | Probe 2: direct transcription of `run`/`saturate_with` | rejected (termination) |
| `Datalog.lean` | Probe 2: `partial`, fuel, `partial_fixpoint`, well-founded recursion | checks, no `sorry` |
| `check.sh`, `count.py` | logging wrapper; line counter | |

`RBTest`, `RBProveLecture` and `RBProveFixed_phase1` import `RedBlack`; `RBInvTest` and `RBProveFixed` import `RBInv`, which imports `RedBlack`. Both modules are compiled with `lean -o` into the scratch directory and found through `LEAN_PATH`.

## 1. Base task: what was proved

All of these are in `BTree.lean` (namespace `BTree`), with `variable {α β : Type} [LT α] [DecidableEq α] [DecidableLT α]` in scope. `BTreeNat.lean` proves the same list with `Nat` keys and no `StrictTotal` hypothesis.

Invariant and key assumption (copied from the file):

```lean
class StrictTotal (α : Type) [LT α] : Prop where
  irrefl : ∀ a : α, ¬ a < a
  trans : ∀ {a b c : α}, a < b → b < c → a < c
  total : ∀ {a b : α}, a ≠ b → ¬ a < b → b < a

def AllKeys (P : α → Prop) : Tree α β → Prop
  | empty => True
  | node m1 k _ m2 => AllKeys P m1 ∧ P k ∧ AllKeys P m2

def Ordered : Tree α β → Prop
  | empty => True
  | node m1 k _ m2 =>
    Ordered m1 ∧ Ordered m2 ∧ AllKeys (· < k) m1 ∧ AllKeys (k < ·) m2
```

`Ordered` is the search-tree ordering; with `irrefl` it implies unique keys.

Invariant preservation:

```lean
theorem ordered_empty : Ordered (empty : Tree α β)
theorem ordered_add [StrictTotal α] {k : α} {v : β} :
    ∀ {t : Tree α β}, Ordered t → Ordered (add k v t)
theorem ordered_remove [StrictTotal α] {k : α} :
    ∀ {t : Tree α β}, Ordered t → Ordered (remove k t)
```

The laws (`Map_laws.check` and `run` of Section 4.12, and the axioms of Section 4.8):

```lean
theorem member_eq_find_isSome (k : α) :
    ∀ (m : Tree α β), member k m = (find k m).isSome
theorem find_add (j k : α) (v : β) :
    ∀ (m : Tree α β), find j (add k v m) = if j = k then some v else find j m
theorem find_remove [StrictTotal α] (j k : α) :
    ∀ {m : Tree α β}, Ordered m → find j (remove k m) = if j = k then none else find j m
theorem member_empty (k : α) : member k (empty : Tree α β) = false
theorem find_empty (k : α) : find k (empty : Tree α β) = none
theorem remove_empty (k : α) : remove k (empty : Tree α β) = empty
theorem find_add_self (k : α) (v : β) (m : Tree α β) :
    find k (add k v m) = some v
theorem find_add_add (k : α) (v1 v2 : β) (m : Tree α β) :
    find k (add k v2 (add k v1 m)) = some v2
theorem member_add_self (k : α) (v : β) (m : Tree α β) :
    member k (add k v m) = true
theorem find_add_ne {j k : α} (h : j ≠ k) (v : β) (m : Tree α β) :
    find j (add k v m) = find j m
theorem member_add_ne {j k : α} (h : j ≠ k) (v : β) (m : Tree α β) :
    member j (add k v m) = member j m
theorem find_remove_self [StrictTotal α] (k : α) {m : Tree α β} (hm : Ordered m) :
    find k (remove k m) = none
theorem member_remove_self [StrictTotal α] (k : α) {m : Tree α β} (hm : Ordered m) :
    member k (remove k m) = false
theorem find_remove_ne [StrictTotal α] {j k : α} (h : j ≠ k) {m : Tree α β} (hm : Ordered m) :
    find j (remove k m) = find j m
theorem member_remove_ne [StrictTotal α] {j k : α} (h : j ≠ k) {m : Tree α β} (hm : Ordered m) :
    member j (remove k m) = member j m
theorem member_remove_add_add [StrictTotal α] (k : α) (v1 v2 : β) {m : Tree α β} (hm : Ordered m) :
    member k (remove k (add k v2 (add k v1 m))) = false ∧
    find k (remove k (add k v2 (add k v1 m))) = none
theorem axiom_member_add (k k2 : α) (v : β) (m : Tree α β) :
    (member k (add k2 v m) = true ∧ k ≠ k2) ↔ (member k m = true ∧ k ≠ k2)
theorem axiom_member_remove [StrictTotal α] (k k2 : α) {m : Tree α β} (hm : Ordered m) :
    (member k (remove k2 m) = true ∧ k ≠ k2) ↔ (member k m = true ∧ k ≠ k2)
theorem axiom_find_add (k k2 : α) (v v2 : β) (m : Tree α β) :
    (find k (add k2 v2 m) = some v ∧ k ≠ k2) ↔ (find k m = some v ∧ k ≠ k2)
theorem axiom_find_remove [StrictTotal α] (k k2 : α) (v : β) {m : Tree α β} (hm : Ordered m) :
    (find k (remove k2 m) = some v ∧ k ≠ k2) ↔ (find k m = some v ∧ k ≠ k2)
```

Helper lemmas: `lt_asymm'`, `ne_of_lt'`, `allKeys_mono`, `find_none_of_allKeys`, `allKeys_add`, `splitRightmost_node_isSome`, `splitRightmost_allKeys`, `splitRightmost_spec`, `allKeys_remove`. In all, the file has 32 theorems.

Also in the file, checked by `decide`: the book's deletion test of Section 4.11 (insert 5, 3, 2, 7, remove 5 gives `node (node empty 2 2 empty) 3 3 (node empty 7 7 empty)`), and a tree that breaks the invariant (key 5 twice), on which `find 5 (remove 5 …) = some 1`. That second check shows the `Ordered` hypothesis on the remove laws is really needed. After the namespace, `StrictTotal` instances for `Nat` and `Int` (proved by `Nat.lt_irrefl`, `Nat.lt_trans`, `omega`), and an `example` applying `find_remove_self` to `Tree Int String`.

### What was not proved

Everything the task listed for the base task closed. Not attempted: the map built through a sealed signature (`BTreeMap : MAP`). Lean has no module sealing, so the invariant appears as a hypothesis `Ordered m` on each law instead of being enforced by abstraction. A subtype `{t // Ordered t}` would recover the OCaml shape; I did not build it.

### Changes to statements

No law statement had to be weakened. Each change is listed with the original and the reason:

1. **The remove laws need the invariant as a hypothesis.** OCaml tests them only on maps built by the operations. In Lean they carry `(hm : Ordered m)`. The add laws, `member_eq_find_isSome` and the `empty` laws hold for *every* tree, ordered or not, and for *every* `<`, with no `StrictTotal` assumption: `add` and `find` follow the same path. I did not expect this before starting; it fell out of the proof.
2. **`find` returns `Option β`.** The book's `find k (remove k m) = error` became `= none`, and "`find k m = v`" became `= some v`. This is the `find_opt` of `Map_laws`, built into the function.
3. **`run`'s check `observe (M.remove 1 M.empty) = observe M.empty`** is replaced by the stronger `remove_empty : remove k empty = empty`, which holds by `rfl`.
4. **The Section 4.8 axioms with ⇔** are stated in the book's form (`axiom_*`), and also in the more usable form `j ≠ k → find j (op k m) = find j m` (`*_ne`). The ⇔ forms are corollaries of the `*_ne` forms.

## 2. Numbers

Line counts by `count.py`: non-blank, non-comment lines. *Program* means the lines between `-- PROGRAM` markers (type and the six functions, plus `open` and `variable`). *Statements* means the definitions of the invariant and the order assumption, plus every theorem's header up to its `:=` (or up to its first `|` line for a proof by pattern matching). *Proof* means the remaining lines of theorems. *Other* covers namespace lines, examples, `#print`, and instances.

| | `BTree.lean` (general keys) | `BTreeNat.lean` |
|---|---|---|
| program | 44 | 44 |
| statements (all) | 73 (of which 11 for `StrictTotal`, `AllKeys`, `Ordered`) | 67 |
| proof | 208 | 206 |
| other | 46 | 23 |
| theorems | 32 | 30 |
| seconds per check, final file | 0.44 s (also 0.50 s on an earlier run) | 0.43 s |

The OCaml `BTree` module in Section 4.11 is 50 lines with comments. The Lean program has 44 counted lines. The ratio of proof to program is about 4.7 : 1 in lines, or 6.4 : 1 counting statements and proofs together.

Checker runs (from `check.log`):

| | runs | failed (exit ≠ 0) |
|---|---|---|
| base task (`BTreeNat`, `BTree`) | 12 | 6 |
| `grind` experiment | 3 | 3 |
| probe 1 (all red-black files) | 17 | 6 |
| probe 2 | 8 | 5 |
| `Float` side check (Section 8) | 2 | 0 |
| **total, phase 1** | **42** | **20** |
| probe 1(c), phase 2 (`RBInv`, `RBInvTest`, `RBProveFixed`) | 21 | 7 |
| **total, both phases** | **63** | **27** |

The phase-1 counts include a final re-run of each of the 7 final files (all green). One of the 7 phase-2 failures was not a proof error: `LEAN_PATH` was not set in a fresh shell, so the import failed.

Probe 1(c), phase 2 on its own (red-black deletion, from the requested continuation):

| | phase 2 |
|---|---|
| start (noted before any work) | 2026-11-28T20:12:21Z |
| first / last checker run | 20:12:53Z / 20:19:13Z |
| wall clock, phase start to last run | **6 min 52 s** |
| checker runs / failed | 21 / 7 |
| runs on `RBProveFixed.lean` until it closed | 19 (7 failed, one of them the `LEAN_PATH` slip) |
| invariant definitions (`RBInv.lean`: `rbh`, `keys`, `DelInv`, a `Decidable` instance, headers) | 21 lines |
| statements in `RBProveFixed.lean` (theorem headers) | 99 lines, 36 theorems |
| proof in `RBProveFixed.lean` | 380 lines |
| other in `RBProveFixed.lean` (`lob`/`hib`, namespace, `#print`) | 17 lines |
| tests (`RBInvTest.lean`, non-blank lines) | 80 lines |
| seconds per check, final `RBProveFixed.lean` | 2.10 s (1.6–2.1 s over the last runs) |
| seconds per check, `RBInvTest.lean` | 1.98 s |

The program under proof is the fixed deletion in `RedBlack.lean` (`blacker`, `redder`, `redderTree`, `isDouble`, `rebalance`, `bubble`, `removeRoot`, `splitRightmost`, `del`, `remove`, plus `balance` from insertion). It was not changed between the phases.

The `errors` column of the log counts output lines containing the word `error`, so it overcounts slightly (for example, the phrase "with errors" in a termination message).

Wall clock: first run 2026-11-28T19:53:04Z, last run 20:04:57Z, so **11 min 53 s** from the first run to the last. The base task went from the first run (19:53:04) to the first fully green general-key file (19:55:41) in **2 min 37 s**. These spans do not include the time before the first run. In that time I read the sources and wrote the first `BTreeNat.lean`: the program, `AllKeys`, `Ordered`, and the first three lemmas, about 100 lines. The second run then added all the remaining lemmas and laws at once. The real authoring time is therefore longer than the log span; the log only shows how quickly each version checked. Single checks: 0.4–0.5 s for the BST files, 2.8 s for `RedBlack.lean` (compiling the overlapping or-patterns of `balance`/`rebalance`), and 2.0–2.3 s for files that evaluate the red-black functions with `simp`.

## 3. `#print axioms` (final `BTree.lean`)

```
'BTree.ordered_empty' does not depend on any axioms
'BTree.ordered_add' does not depend on any axioms
'BTree.ordered_remove' depends on axioms: [propext]
'BTree.member_eq_find_isSome' does not depend on any axioms
'BTree.find_add' depends on axioms: [propext, Quot.sound]
'BTree.find_remove' depends on axioms: [propext, Quot.sound]
'BTree.axiom_member_remove' depends on axioms: [propext, Quot.sound]
'BTree.axiom_find_remove' depends on axioms: [propext, Quot.sound]
'BTree.member_remove_add_add' depends on axioms: [propext, Quot.sound]
'BTree.find_remove_ne' depends on axioms: [propext, Quot.sound]
'BTree.member_remove_ne' depends on axioms: [propext, Quot.sound]
'BTree.find_add_ne' depends on axioms: [propext, Quot.sound]
'BTree.member_add_ne' depends on axioms: [propext, Quot.sound]
'BTree.find_add_self' depends on axioms: [propext, Quot.sound]
'BTree.find_remove_self' depends on axioms: [propext, Quot.sound]
```

These are Lean's standard axioms, introduced by `simp`. There is no `sorryAx` and no `Classical.choice`. The base files contain no `sorry`, `axiom`, `native_decide`, `partial` or `unsafe` (checked with grep). `BTreeNat.lean` gives the same list under `BTreeNat.`, except that there `ordered_add` and `ordered_remove` also depend on `[propext, Quot.sound]`, from `omega`.

A caution for readers of such output: in a file with elaboration errors, Lean inserts `sorryAx` for the failed proofs. An intermediate run of `BTree.lean` printed `'BTree.find_remove' depends on axioms: [propext, sorryAx, Quot.sound]` although the source contained no `sorry`. A grep for `sorry` in the source does not catch this; `#print axioms` does.

## 4. What the Lean version had to make explicit (items 1 and 4)

Places where the OCaml structure could not be kept, or was kept only with a change:

1. **Guards.** Lean's `match` has no `when`. Each `T (...) when k = k2 -> …` / `when k < k2 -> …` / fall-through sequence became one `node` case with `if k = k2 then … else if k < k2 then … else …`. The order of the tests is unchanged.
2. **`remove`'s three `k = k2` cases** (`T (m1,_,_,Empty)`, `T (Empty,_,_,m2)`, two children) became a nested `match m1, m2 with | m1, empty | empty, m2 | m1, m2` inside the `k = k2` branch. Lean accepts overlapping patterns with first-match semantics, so the case order is the OCaml one.
3. **`Not_found` becomes `Option`.** `find` returns `Option β`. `split_rightmost` returns `Option (α × β × Tree α β)`, so `remove` must handle a `none` from `splitRightmost m1` that cannot occur. I made that branch return `m2` and marked it "unreachable". The proofs then had to prove it unreachable (`splitRightmost_node_isSome`), which OCaml's partial function leaves implicit.
4. **Totality.** All six functions are structurally recursive. Lean accepted them with no termination argument.
5. **Polymorphic `=` and `<`.** OCaml compares keys of any type with built-in structural comparison. Lean needs `[DecidableEq α]` and `[LT α] [DecidableLT α]` in the type of every function. `DecidableEq` is lawful by construction: the instance decides propositional equality. `<` is just a relation, and its laws had to be written down (`StrictTotal`). They are needed as follows (from the proof text): `total` only in `ordered_add`, because a key that is neither equal nor less goes right, and the proof needs it to be greater; `irrefl` and `trans` only on the `remove` side (`splitRightmost_spec`, `ordered_remove`, `find_remove`). None of them is needed by `find_add`, `member_eq_find_isSome` or any add law.
6. **Which `=`.** The port uses `DecidableEq` (propositional equality), not `BEq` (`==`). For keys like `Float` this is a semantic choice (see Section 8): OCaml's `=` on `nan` is false, Lean's `DecidableEq Float` says `nan = nan`.
7. **`as`-patterns and `failwith`** do not arise in `BTree`. They do in probe 1 (Section 5).

## 5. Tactic notes (item 6)

The base proofs are written by hand in the following style: recursion by pattern matching on the tree (term-mode structural recursion, so the recursive call is the induction hypothesis), `simp only [f]` to unfold one step, `split` / `by_cases` on the `if`s, `simp [h1, h2, …]` to close each branch, and explicit lemma applications (`find_none_of_allKeys`, `allKeys_mono`). The breakdown:

- **`simp`** closed every goal of the form "unfold, decide the `if`s given these hypotheses".
- **`omega`** (Nat file only) closed every order fact: transitivity, asymmetry, trichotomy. In the general file each `omega` became a named lemma application (`StrictTotal.trans`, `lt_asymm'`, `StrictTotal.total`); there were 9 such sites. This was the whole cost of generalizing: one run with 8 errors, then green.
- **`decide`** closed the concrete examples. On the red-black trees it failed; see Section 6(a).
- **Manual case analysis** was needed everywhere in the `remove` proofs. `find_remove`'s two-children case needs five facts that the automation would not find for itself: `rk < k`, all keys of `rm` below `rk`, `find j m1` in terms of `rm`, and two "this subtree has no key `j`" facts.
- **`grind`** (`GrindTry.lean`, Nat keys, written after the hand proofs) closed 8 lemmas as one-liners, mostly after `induction t` or `fun_induction`. These were `find_add`, `member_eq_find_isSome`, `find_none_of_allKeys`, `allKeys_add`, `allKeys_mono`, `ordered_add` (once `AllKeys` was added to its hint list), `splitRightmost_allKeys` and `splitRightmost_spec` (both once `induction` was replaced by `fun_induction splitRightmost t`). It **failed** on `find_remove` even with hint lemmas. It also failed on `splitRightmost_node_isSome` under `fun_induction`. The residual goals of `find_remove`:
  ```
  hs : splitRightmost m1 = some (rk, rv, rm)
  ho : Ordered (m1.node k a m2)
  h_3 : ¬find j (rm.node rk rv m2) = if j = k then none else find j (m1.node k a m2)
  h_4 : j = k
  h_5 : j = rk
  ⊢ False
  ```
  This one needs `rk < k`, and grind did not instantiate the higher-order lemma `splitRightmost_allKeys` with `P := (· < k)`. The other residual goal is the unreachable `splitRightmost m1 = none` branch. So `remove`, the function the book calls "harder", is also where automation stops.

## 6. Probe 1: what a failed proof says

The port (`RedBlack.lean`) keeps the OCaml cases in order. The deviations:

- OCaml's or-patterns became Lean alternatives `| p1 | p2 => …`.
- The lecture's `((B | BB) as col)` cannot be nested in a Lean pattern, so its four-pattern group is written twice, once with `B` and once with `BB`, with `whiten B`/`whiten BB` on the right.
- `T (_, _, y, E) as m -> … remove_root m` became `| T c a y E => … removeRoot (T c a y E)`. With the `@`-pattern, the default termination tactic failed on a goal `sizeOf m < 1 + sizeOf a✝¹ + …` because it does not use `h✝ : m = T …`.
- `remove_root`/`split_rightmost` and the lecture's `delete`/`remove_max` are mutually recursive and not structural: `split_rightmost m` calls `remove_root m` on the same tree. They need `termination_by t => (sizeOf t, 0)` / `(sizeOf t, 1)`, a lexicographic measure in which the same-size call goes from tag 1 to tag 0. The lecture's `balance` calls itself (on color `B` from color `BB`) and needs `termination_by c => rank c`.
- `failwith`/`raise Not_found` became `panic!`, with `Inhabited` defaults `EE` and `NB` chosen so that a panic result is not a valid tree.
- The validity check is `check_red_black` as a Bool function (`blackHeight lo hi`, with search-tree bounds, colors R/B only, no red-red, equal black heights, and a non-red root).

### (a) Testing inside Lean

`RBTest.lean` uses exhaustive `#eval`: every insertion order of keys 1..n, then `remove k` for every k in 0..n+1, checking `valid`. Plausible was not needed. Verbatim output:

```
lecture: first failure some ([1, 2, 3], 1, RB.Tree.T (RB.Color.B) (RB.Tree.EE) (2, 2) (RB.Tree.T (RB.Color.B) (RB.Tree.E) (3, 3) (RB.Tree.E)))
  found in 1 ms
fixed: first failure up to n = 7: none
  searched in 208 ms
[(0, 2, 0), (1, 3, 0), (2, 8, 0), (3, 30, 12), (4, 144, 36), (5, 840, 276), (6, 5760, 1944)]
[(0, 2, 0), (1, 3, 0), (2, 8, 0), (3, 30, 0), (4, 144, 0), (5, 840, 0), (6, 5760, 0)]
```

The tuples are (n, cases, failures), lecture first, then fixed. The first counterexample is exactly the book's: insert 1, 2, 3, remove 1 gives `T (B, EE, 2, T (B, E, 3, E))`. It took 1 ms of evaluation, and the file built in 2.35 s. `#eval Lecture.remove 3 (build [1, 2, 3])` prints `… (2, 2) (RB.Tree.EE)`, the README's second defect.

The same facts as theorems: `decide` and `decide +kernel` both **failed** on the red-black functions:

```
error: Tactic `decide` failed to reduce
  @decide (Lecture.remove 1 (build [1, 2, 3]) = T B EE (2, 2) (T B E (3, 3) E))
  …
Reduction got stuck at
  instDecidableEqTree.decEq (Lecture.remove 1 (build [1, 2, 3])) (T B EE (2, 2) (T B E (3, 3) E))
```

This is because the definitions use well-founded recursion, which does not reduce by definitional unfolding. `simp` with the equation lemmas evaluates them. `lecture_counterexample`, `lecture_counterexample_invalid` and `fixed_same_tree` are proved that way, depending on `[propext, Quot.sound]`.

### (b) Proving the false statement

```lean
theorem lecture_remove_valid (k : Nat) (t : Tree) (h : valid t = true) :
    valid (Lecture.remove k t) = true
```

I took the natural route: `induction t`, unfold `Lecture.remove`/`removeL`, case on `k = k2` and `k < k2`. Verbatim goal at the first stuck point (`k < k2` branch):

```
case pos
k : Nat
c : Color
l r : Tree
ihl : valid l = true → valid (Lecture.remove k l) = true
ihr : valid r = true → valid (Lecture.remove k r) = true
k2 v2 : Nat
h : valid (T c l (k2, v2) r) = true
hk : ¬k = k2
hlt : k < k2
⊢ valid
      (match Lecture.bubble c (Lecture.removeL k l) (k2, v2) r with
      | T a a_1 x b => T B a_1 x b
      | E => E
      | EE => E) =
    true
```

This goal says only that the proof is hard. The induction hypothesis is about `remove`, which recolors the root, while the goal is about `removeL` on the subtree, so the IH is useless as stated. Any correct proof would also be stuck here first. Next I did a case split on what `removeL k l` returns and ran `simp [Lecture.bubble, valid, blackHeight, isRed]`. In the `EE` case it left:

```
case pos.EE
…
h : valid (T c l (k2, v2) r) = true
hk : ¬k = k2
hlt : k < k2
hl : Lecture.removeL k l = EE
⊢ False
```

This goal does point at the bug. When the left recursive call returns `EE`, the lecture's `bubble` does not fire, because its pattern requires both children to be `T` nodes. `EE` then stays in the result, and the goal reduces to `False`. The goal alone does not prove the statement false: it is false only if a valid `l` with `removeL k l = EE` exists. Such an `l` is easy to find (`removeL 1 (T B E (1,1) E) = EE`, proved by `simp`). With it, `lecture_remove_not_valid : ¬ ∀ k t, valid t = true → valid (Lecture.remove k t) = true` is proved, depending on `[propext, Quot.sound]`. The abandoned attempt keeps 5 `sorry`, one per branch not pursued (the `k = k2` branch, the `E` and `T` cases of `removeL k l`, the `EE` goal above, and the `k > k2` branch).

Summary: the first stuck goal says only "the proof is hard". The second, reached by a case split the counterexample suggests, says where the bug is. Turning that into "false" still needed a witness. Testing found the witness in 1 ms.

### (c) The true statement, fixed version

```lean
theorem fixed_remove_valid (k : Nat) (t : Tree) (h : valid t = true) :
    valid (Fixed.remove k t) = true
```

This statement is unchanged between the two phases.

**Phase 1** (`RBProveFixed_phase1.lean`, five checker runs from 20:00:35Z to 20:01:47Z):

1. I wrote the intermediate invariant of `del` as a Bool (`delOK`) and **tested it before proving**. It held on all 52147 cases (orders of 1..n, n ≤ 7, every key). The invariant: the result has the same black height, or it has a double-black root and becomes valid with height one less when that root is made lighter.
2. In the induction, `delOK` turned out to be too weak as a hypothesis. It allows `del k a` to return a red root, which under a red parent is a red-red violation that `bubble` does not repair. I strengthened it to `delOK2`, which adds "a red root only if the input root was red". I tested it on every subtree with its bounds: 766077 cases, 0 failures for either invariant, 0 cases of red-from-black. The test could not tell the two invariants apart, since both hold on every reachable tree. The weakness of `delOK` showed only in the shape of the induction step.
3. Proved: `blacken_root_valid`, and `fixed_remove_valid` from `del_spec`. In `del_spec`, the `E` and `EE` cases are proved too. Three `sorry` remained: 1a, `removeRoot` keeps `delOK2`; 1b, `bubble` after deleting on the left, with goal `⊢ delOK2 lo hi n (T c a (k2, v2) b) (Fixed.bubble c (Fixed.del k a) (k2, v2) b) = true`; 1c, the mirror of 1b.

I stopped this attempt early, after about 75 seconds of checker time, not at the time box. At that point I judged the `bubble` case analysis too large to attempt. Phase 2 showed that judgment was wrong.

**Phase 2** (`RBProveFixed.lean`, started 20:12:21Z, closed at 20:19:13Z). **All three `sorry` are closed.** `#print axioms fixed_remove_valid`:

```
'fixed_remove_valid' depends on axioms: [propext, Classical.choice, Quot.sound]
```

There is no `sorryAx`. `RBProveFixed.lean`, `RBInv.lean` and `RedBlack.lean` contain no `sorry`, `axiom`, `native_decide`, `partial` or `unsafe` (grep). `Classical.choice` enters through `simp_all`/`grind`. The failure branches of the program are `panic!`, which is logically `default`. The proof shows they are never reached from a valid tree: every case that would hit one is refuted from the `rbh` hypotheses.

Invariant changes in phase 2, each with its reason:

1. **`delOK2` was split into a color part and a key part.** Phase 1 used `blackHeight lo hi`, which checks bounds and colors together. Every `balance`/`rebalance` case would then have needed case splits on `lo`/`hi` and transitivity of the bounds. In phase 2:
   - `rbh` (in `RBInv.lean`) is `blackHeight` without bounds.
   - The color invariant is `DelInv (wasRed : Bool) (r : Tree) (n : Nat) := (rbh r = some n ∧ (isRed r = true → wasRed = true)) ∨ (Fixed.isDouble r = true ∧ rbh (Fixed.redderTree r) = some (n - 1) ∧ 1 ≤ n)`. This is `delOK2` minus the bounds.
   - The key invariant is `keys (Fixed.del k t) <+ keys t` (sublist of the in-order keys). It needs no ordering hypothesis, because rotations preserve the in-order key list exactly (`keys_balance`, `keys_rebalance`, `keys_bubble`).
   - A bridge lemma relates the two to the definition in the theorem statement: `blackHeight lo hi t = some n ↔ rbh t = some n ∧ (keys t).Pairwise (· < ·) ∧ ∀ y ∈ keys t, lob lo y ∧ hib hi y`.
2. **The "input root" became a Bool `wasRed`.** `removeRoot` replaces the root key by the largest key on the left, so the tree that `bubble` sees is not the input tree. Only its root color matters.
3. **The `bubble` lemmas quantify over all trees, not only reachable ones.** `bubble_left`: if the sibling `b` has `rbh b = some m`, the parent color is `R` or `B`, and a red parent has neither a red sibling nor `wasRed`, then `DelInv wasRed a m → DelInv (c == R) (Fixed.bubble c a x b) (if c = B then m + 1 else m)`. `bubble_right` is the mirror.

Testing before proving (`RBInvTest.lean`, run before the first proof attempt):
- T1–T4 covered 86552 reachable subtrees, from every insertion order of 1..n with n ≤ 7. They tested the bridge, `DelInv` and the key sublist for `del`, `splitRightmost` (with `keys t = keys rest ++ [max]`), and `removeRoot`. Result: 0 failures.
- T5 covered `bubble_left`/`bubble_right` on all trees with at most 3 nodes (5394 trees, all four colors, `E`/`EE` leaves) as the changed child. The siblings were all 16 valid trees with at most 4 nodes. 201 combinations, times two sides: 0 failures.
- **No candidate invariant was refuted by testing in phase 2.** Every candidate passed its test, and every one was then proved.

The structure of the proof, and what closed what:
- **Inversion lemmas.** `rbh_inv` says a tree with `rbh t = some n` is `E`, a black node, or a red node with black children. `rbh_black_inv` does the same for a non-red tree. Case analysis then goes by `rcases` on these instead of on raw constructors, so only valid shapes appear.
- **`balance_red_right`/`balance_red_left`** (`balance B` with a red child that may have one red child): `rcases` down to the depth `balance`'s patterns inspect, at most 6 × 3 × 3 = 54 shapes, each closed by `subst_vars; simp_all [balance, rbh]`. `balance_red_right` needed one fix: `simp [isRed]` unfolded `isRed` inside the hypotheses, so I added `@[simp]` lemmas for `isRed` on each constructor. `balance_red_left` closed at its first run. Each lemma checks in about 1 s.
- **`bubble_left`/`bubble_right`:** the same method, with `rcases` on the sibling and its children, then `simp_all [Fixed.rebalance, balance, rbh, DelInv, …]`. `bubble_left` needed 3 runs (two typos in hypothesis handling). `bubble_right`, written as the mirror, closed at its first run.
- **`removeRoot_spec`, `splitRightmost_spec`, `del_color`:** short structural proofs that apply the lemmas above, plus three equation lemmas proved by `rw [Fixed.removeRoot]` / `rw [Fixed.splitRightmost]`. These functions are well-founded and mutually recursive, so `simp` does not unfold them freely.
- **Key lemmas:** `unfold balance; split <;> simp_all [keys_T]` (and the same for `rebalance`), plus `List.Sublist` combinators.
- **The bridge:** a list lemma `sorted_split` and two characterization lemmas, each closed by `cases` on the bounds and the `Option`s, then `simp … <;> grind`.
- **`fixed_remove_valid`:** 25 lines combining `bridge`, `del_color`, `keys_del` and `List.Pairwise.sublist`.

Brute-force case analysis over colors and shapes, driven by the inversion lemmas, closed every `balance`/`rebalance`/`bubble` lemma. No lemma needed a hand-written argument per case.

## 7. Probe 2: what the checker demands before any theorem

`DatalogDirect.lean` transcribes `run`/`saturate_with` from `engine.ml`, with a database as a `List F` and a round as `List F → List F → List F` returning the fired heads. Lean rejects the direct transcription; verbatim:

```
DatalogDirect.lean:17:10: error: fail to show termination for
  run.loop
with errors
failed to infer structural recursion:
Not considering parameter F of run.loop:
  it is unchanged in the recursive calls
Not considering parameter #2 of run.loop:
  it is unchanged in the recursive calls
Not considering parameter round of run.loop:
  it is unchanged in the recursive calls
Cannot use parameter n:
  failed to eliminate recursive application
    run.loop round (n + 1) (db ++ fresh) fresh firings derived
Cannot use parameter firings:
  failed to eliminate recursive application
    run.loop round (n + 1) (db ++ fresh) fresh firings derived
Cannot use parameter db:
  failed to eliminate recursive application
    run.loop round (n + 1) (db ++ fresh) fresh firings derived
Cannot use parameter delta:
  failed to eliminate recursive application
    run.loop round (n + 1) (db ++ fresh) fresh firings derived
Cannot use parameter derived:
  failed to eliminate recursive application
    run.loop round (n + 1) (db ++ fresh) fresh firings derived


Could not find a decreasing measure.
The basic measures relate at each recursive call as follows:
(<, ≤, =: relation proved, ? all proofs failed, _: no proof attempted)
           n db delta #1 #2
1) 26:9-57 ?  ?     ?  ?  ?

#1: firings
#2: derived

Please use `termination_by` to specify a decreasing measure.
```

`Datalog.lean` shows four ways to get the loop accepted. The loop body is the same in all four. On transitive closure of 1→2→3→4, each returns `[(1, 2), (2, 3), (3, 4), (1, 3), (2, 4), (1, 4)]`, `{ rounds := 3, firings := 10, derived := [2, 1, 0] }`.

1. **`partial def`.** The first attempt failed before any proof, because the result type had to be shown nonempty:
   ```
   error: failed to compile 'partial' definition `loopPartial`, could not prove that the type
     {F : Type} → [DecidableEq F] → (List F → List F → List F) → Nat → List F → List F → Nat → List Nat → List F × Stats
   is nonempty.
   ```
   I fixed it with `deriving Inhabited` on `Stats`. Cost for proofs: the definition is opaque, so nothing can be proved about it. Kept in the file under `#guard_msgs`:
   ```
   error: Tactic `unfold` failed to unfold `loopPartial` in
     (loopPartial round 1 db db 0 []).fst = db
   ```
2. **Explicit fuel** (`loopFuel : (fuel : Nat) → … → Option (List F × Stats)`). It is accepted structurally. Cost: an `Option` result and a fuel argument in every statement, and "enough fuel" becomes a separate theorem. That theorem is not proved here; it would need the same finiteness argument as option 4. On the example, fuel 10 gives `some …` and fuel 1 gives `none`. It reduces in the kernel (`decide` works), and `loopFuel.induct` is generated. I proved `loopFuel_fixpoint` (a successful run returns a database that its last round cannot extend) by induction on fuel.
3. **`partial_fixpoint`.** It applies because the loop is tail-recursive, and it needs the same `Inhabited` instance as `partial`. The equation is available, so `rw [loopPF]` unfolds it in proofs (an `example` does this). It generates `loopPF.fixpoint_induct`, which needs a `Lean.Order.admissible motive`: partial correctness only. It says nothing about termination. `decide` does not reduce it: "reduction got stuck at `(loopPF tcRound 1 edges edges 0 []).fst.length.beq 6`".
4. **Well-founded recursion.** The measure is `(U.filter (fun f => decide (f ∉ db))).length`, the number of facts of a finite universe `U` not yet in the database. What must be proved about a round is that it stays inside `U`: `hU : ∀ db delta, (∀ f ∈ db, f ∈ U) → ∀ f ∈ round db delta, f ∈ U`. The loop also carries the invariant `hdb : ∀ f ∈ db, f ∈ U` as an argument. For Datalog, `U` is the Herbrand base, the finitely many facts over the program's constants, and `hU` is the fact that rules only combine existing constants (true for safe rules). The `decreasing_by` proof is in the file, about 10 lines, plus two lemmas (`length_filter_lt`, `mem_of_mem_dedup`) of about 35 lines. For the example I proved `tcRound_closed`, the closure fact for `U4 = {1..4}²`. `loopWF.induct` is generated. `decide` does not reduce `loopWF` either (same message as for `loopPF`).

The checker demanded two things before any theorem: a nonempty result type for `partial`/`partial_fixpoint`, and, for a total definition, either fuel or a proof that a round stays inside a finite universe. `engine.ml` relies on that second fact without stating it.

## 8. Surprises, and what I could not establish

- **The base task was fast.** Twelve checker runs over 2 min 37 s of log time. Most of the effort went into the first file, written before the first run (see Section 2). I cannot give a reliable figure for authoring time separately from log time.
- **The add laws need neither the invariant nor any law of `<`.** Only the remove laws need `Ordered m`, and only irreflexivity and transitivity. Totality is needed only to show that `add` preserves the invariant.
- **NaN.** I ran the book's `BTree` code in the OCaml 5.5.1 toplevel, on a copy in the scratch directory: `member nan (add nan 1 empty) = false`. The law `member k (add k v m) = true` fails in OCaml for float keys. In Lean, `DecidableEq Float` exists (`instDecidableEqFloat`) and says `decide (nan = nan) = true`, while `nan == nan` is `false`. So the Lean port answers `member nan (add nan 1 empty) = true`, and `find_add_self` applies to `Float` keys as a theorem. The port's choice of `=` (propositional, not `BEq`) is where the two languages part. I did not try to prove `StrictTotal Float`, and I do not expect it to be provable. At run time `total` fails for `nan` (`nan ≠ 1`, and neither `nan < 1` nor `1 < nan`), and `Float` arithmetic is opaque to the logic. So the remove laws are not available for `Float` keys.
- **WF definitions block `decide`.** Red-black deletion and the Datalog loop under `partial_fixpoint` or WF recursion do not evaluate by `decide` or `decide +kernel`; `simp` with equation lemmas does. So in Lean the proof of a concrete counterexample is harder to get than the `#eval` that finds it.
- **`sorryAx` from errors.** A file with errors reports `sorryAx` in `#print axioms` even with no `sorry` in the source (Section 3).
- **Red-black deletion closed in under 7 minutes once attempted in earnest.** Phase 1 left 3 `sorry`, and its write-up overstated the obstacle. Phase 2 closed them in 19 checker runs on the proof file. 7 of those failed, 6 of them on proof errors. The total is 36 theorems: 99 lines of statements, 380 lines of proof, 21 lines of invariant definitions. That is against 58 lines of deletion code (namespace `Fixed` in `RedBlack.lean`, non-blank lines). Two choices made it cheap:
  - Splitting the invariant into colors (`rbh`) and keys (in-order list). Rotations preserve the key list exactly, so ordering costs one `split` per function instead of bound reasoning in every case.
  - Driving the case analysis with inversion lemmas, so `simp_all` only ever sees valid shapes.
- **Tests never said no in phase 2.** Every candidate invariant passed its exhaustive test and was then proved. The one weakness found in the whole probe (`delOK` too weak as an induction hypothesis, phase 1) was invisible to testing: the weaker invariant is true on all reachable trees. Only the induction step exposed it.
- **The panics did not need special treatment.** `panic!` returns `default` (`EE` for trees), and `keys EE = []`. So the key lemma for `redderTree` holds even in the panic case, and in the other lemmas the panic branches are refuted by the `rbh` hypotheses.
- **Not established:** whether `grind` could close `find_remove` (base task) with better hints. I tried two hint sets.

## Addendum, 29 November 2026: the proof printed in the essay

Added during the reading pass. The essay prints `ordered_add` from `BTree.lean` whole, with its last line broken in two to fit the page:

```lean
      · exact ⟨o1, ordered_add o2, a1,
          allKeys_add (StrictTotal.total (by assumption) (by assumption)) a2⟩
```

A copy of `BTree.lean` with that one change was checked with `~/.elan/bin/lean` (Lean 4.36.0): exit 0, about 0.6 seconds, and the same `#print axioms` output as before, including `'BTree.ordered_add' does not depend on any axioms`. `BTree.lean` here is unchanged, so the line counts in Section 2 still hold. Within `ordered_add`, `StrictTotal.total` in that last line is the only use of a law of the order; `allKeys_add` assumes none.
