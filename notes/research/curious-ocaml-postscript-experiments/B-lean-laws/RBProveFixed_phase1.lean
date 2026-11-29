/- Probe 1(c): the true statement, for the fixed version (red_black.ml). -/
import RedBlack
open RB RB.Tree RB.Color

/-- The intermediate invariant of `del`, as a Bool so that it can be tested first:
    the result of `del k t` either is a valid subtree of the same black height
    (its root may be red), or has a double black root and becomes such a tree
    of black height one less when that root is made one black lighter. Bounds
    `lo`, `hi` carry the search-tree ordering. -/
def delOK (lo hi : Option Nat) (n : Nat) (t : Tree) : Bool :=
  blackHeight lo hi t == some n ||
  (Fixed.isDouble t && n ≥ 1 && blackHeight lo hi (Fixed.redderTree t) == some (n - 1))

def insertAll (x : Nat) : List Nat → List (List Nat)
  | [] => [[x]]
  | y :: ys => (x :: y :: ys) :: (insertAll x ys).map (y :: ·)
def perms : List Nat → List (List Nat)
  | [] => [[]]
  | x :: xs => (perms xs).flatMap (insertAll x)

-- Test the invariant before trying to prove it: every insertion order of 1..n, n ≤ 7,
-- every key 0..n+1. Prints the number of cases and of failures.
#eval Id.run do
  let mut total := 0
  let mut bad := 0
  for n in [0:8] do
    for order in perms (List.range' 1 n) do
      let t := build order
      match blackHeight none none t with
      | none => bad := bad + 1000000   -- build itself produced an invalid tree
      | some h =>
        for k in List.range (n + 2) do
          total := total + 1
          if !delOK none none h (Fixed.del k t) then bad := bad + 1
  return (total, bad)

/-- `delOK` holds for the whole tree but is too weak as an induction hypothesis: it
    allows `del k a` to come back with a red root, and under a red parent that is
    a red-red violation that `bubble` does not repair. The strengthened version
    adds: the result has a red root only if the input had one. -/
def delOK2 (lo hi : Option Nat) (n : Nat) (t r : Tree) : Bool :=
  delOK lo hi n r && (!isRed r || isRed t)

/-- Every subtree, with the bounds its position imposes. -/
def subtrees (lo hi : Option Nat) : Tree → List (Option Nat × Option Nat × Tree)
  | E => [(lo, hi, E)]
  | EE => [(lo, hi, EE)]
  | T c a (k, v) b =>
    (lo, hi, T c a (k, v) b) :: (subtrees lo (some k) a ++ subtrees (some k) hi b)

-- Test both invariants on every subtree of every tree built from 1..n, n ≤ 7:
-- (cases, delOK failures, delOK2 failures, cases where del returns red from black).
#eval Id.run do
  let mut total := 0
  let mut bad1 := 0
  let mut bad2 := 0
  let mut redFromBlack := 0
  for n in [0:8] do
    for order in perms (List.range' 1 n) do
      for (lo, hi, s) in subtrees none none (build order) do
        match blackHeight lo hi s with
        | none => pure ()
        | some h =>
          for k in List.range (n + 2) do
            total := total + 1
            let r := Fixed.del k s
            if !delOK lo hi h r then bad1 := bad1 + 1
            if !delOK2 lo hi h s r then bad2 := bad2 + 1
            if isRed r && !isRed s then redFromBlack := redFromBlack + 1
  return (total, bad1, bad2, redFromBlack)

/-- The invariant of `del`, the heart of the proof. -/
theorem del_spec (k : Nat) (t : Tree) (lo hi : Option Nat) (n : Nat)
    (h : blackHeight lo hi t = some n) : delOK2 lo hi n t (Fixed.del k t) = true := by
  induction t generalizing lo hi n with
  | E =>
    simp [blackHeight] at h; subst h
    simp [Fixed.del, delOK2, delOK, blackHeight, isRed]
  | EE => simp [blackHeight] at h
  | T c a x b iha ihb =>
    obtain ⟨k2, v2⟩ := x
    simp only [Fixed.del]
    by_cases hk : k = k2
    · simp only [hk, ite_true]
      sorry -- SORRY 1a: removeRoot keeps the invariant
    · simp only [hk, ite_false]
      by_cases hlt : k < k2
      · simp only [hlt, ite_true]
        trace_state
        sorry -- SORRY 1b: bubble after deleting on the left
      · simp only [hlt, ite_false]
        sorry -- SORRY 1c: bubble after deleting on the right

/-- Making the root black keeps a valid subtree valid (its black height may grow). -/
theorem blacken_root_valid (a b : Tree) (x : K) (c : Color) (n : Nat)
    (h : blackHeight none none (T c a x b) = some n) :
    valid (T B a x b) = true := by
  obtain ⟨k, v⟩ := x
  simp only [blackHeight] at h
  split at h
  · rename_i hc
    split at h
    · rename_i m1 m2 ha hb
      split at h
      · rename_i hab
        subst hab
        simp [valid, isRed, blackHeight, ha, hb]
      · simp at h
    · simp at h
  · simp at h

theorem fixed_remove_valid (k : Nat) (t : Tree) (h : valid t = true) :
    valid (Fixed.remove k t) = true := by
  simp only [valid, Bool.and_eq_true, Bool.not_eq_true'] at h
  obtain ⟨_, hbh⟩ := h
  obtain ⟨n, hn⟩ := Option.isSome_iff_exists.mp hbh
  have hd := ((Bool.and_eq_true _ _).mp (del_spec k t none none n hn)).1
  simp only [Fixed.remove]
  split
  · rename_i c a x b heq
    rw [heq] at hd
    simp only [delOK, Bool.or_eq_true, beq_iff_eq, Bool.and_eq_true, decide_eq_true_eq] at hd
    rcases hd with hd | ⟨⟨_, _⟩, hd⟩
    · exact blacken_root_valid a b x c n hd
    · simp only [Fixed.redderTree] at hd
      exact blacken_root_valid a b x _ _ hd
  · decide
  · decide

#print axioms fixed_remove_valid
