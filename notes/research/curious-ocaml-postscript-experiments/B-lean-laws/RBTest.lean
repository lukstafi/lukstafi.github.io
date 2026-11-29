/- Probe 1(a): testing inside Lean. Needs RedBlack.olean on LEAN_PATH. -/
import RedBlack
open RB RB.Tree RB.Color

def insertAll (x : Nat) : List Nat → List (List Nat)
  | [] => [[x]]
  | y :: ys => (x :: y :: ys) :: (insertAll x ys).map (y :: ·)

def perms : List Nat → List (List Nat)
  | [] => [[]]
  | x :: xs => (perms xs).flatMap (insertAll x)

/-- First (insertion order, removed key) for which `rm` leaves an invalid tree,
    searching n = 1, 2, ... up to `maxN`, keys 1..n, removed key 0..n+1. -/
def firstFailure (rm : Nat → Tree → Tree) (maxN : Nat) : Option (List Nat × Nat × Tree) := Id.run do
  for n in [1:maxN+1] do
    for order in perms (List.range' 1 n) do
      let t := build order
      for k in List.range (n + 2) do
        let t' := rm k t
        if !valid t' then return some (order, k, t')
  return none

/-- Number of (order, key) cases checked and the number that fail. -/
def countFailures (rm : Nat → Tree → Tree) (n : Nat) : Nat × Nat := Id.run do
  let mut total := 0
  let mut bad := 0
  for order in perms (List.range' 1 n) do
    let t := build order
    for k in List.range (n + 2) do
      total := total + 1
      if !valid (rm k t) then bad := bad + 1
  return (total, bad)

#eval (do
  let t0 ← IO.monoMsNow
  let r := firstFailure Lecture.remove 6
  IO.println s!"lecture: first failure {repr r}"
  let t1 ← IO.monoMsNow
  IO.println s!"  found in {t1 - t0} ms" : IO Unit)

#eval (do
  let t0 ← IO.monoMsNow
  let r := firstFailure Fixed.remove 7
  IO.println s!"fixed: first failure up to n = 7: {repr r}"
  let t1 ← IO.monoMsNow
  IO.println s!"  searched in {t1 - t0} ms" : IO Unit)

#eval (List.range 7).map fun n => (n, countFailures Lecture.remove n)
#eval (List.range 7).map fun n => (n, countFailures Fixed.remove n)

-- The book's counterexample, by the kernel. `decide` (and `decide +kernel`) get stuck
-- on the well-founded definitions (removeRoot/splitRightmost, Lecture.balance,
-- delete/removeMax); `simp` with their equation lemmas evaluates them.
example : build [1, 2, 3] = T B (T B E (1, 1) E) (2, 2) (T B E (3, 3) E) := by decide
theorem lecture_counterexample :
    Lecture.remove 1 (build [1, 2, 3]) = T B EE (2, 2) (T B E (3, 3) E) := by
  simp [build, add, ins, balance, Lecture.remove, Lecture.removeL, Lecture.delete, Lecture.bubble]
theorem lecture_counterexample_invalid : valid (Lecture.remove 1 (build [1, 2, 3])) = false := by
  rw [lecture_counterexample]; decide
theorem fixed_same_tree : valid (Fixed.remove 1 (build [1, 2, 3])) = true := by
  simp [build, add, ins, balance, Fixed.remove, Fixed.del, Fixed.removeRoot, Fixed.bubble,
    Fixed.isDouble, Fixed.rebalance, Fixed.blacker, Fixed.redderTree, Fixed.redder, valid,
    blackHeight, isRed]
#print axioms lecture_counterexample_invalid
#print axioms fixed_same_tree
-- The second defect (README, defect 2):
#eval Lecture.remove 3 (build [1, 2, 3])
