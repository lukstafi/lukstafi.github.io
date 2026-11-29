/- Probe 1(c), phase 2: test every new intermediate invariant before proving it. -/
import RBInv
open RB RB.Tree RB.Color

def insertAll (x : Nat) : List Nat → List (List Nat)
  | [] => [[x]]
  | y :: ys => (x :: y :: ys) :: (insertAll x ys).map (y :: ·)
def perms : List Nat → List (List Nat)
  | [] => [[]]
  | x :: xs => (perms xs).flatMap (insertAll x)

def subtrees : Tree → List Tree
  | E => [E]
  | EE => [EE]
  | T c a x b => T c a x b :: (subtrees a ++ subtrees b)

def reachable : List Tree := Id.run do
  let mut acc := []
  for n in [0:8] do
    for order in perms (List.range' 1 n) do
      acc := subtrees (build order) ++ acc
  return acc

-- T1: bridge  blackHeight none none t = some n ↔ rbh t = some n ∧ keys sorted
-- T2: del: DelInv (isRed s) (del k s) n, and keys (del k s) sublist of keys s
-- T3: splitRightmost on nonempty s: DelInv (isRed s) _ n; keys s = keys rest ++ [y]
-- T4: removeRoot on nodes: DelInv (isRed s) _ n; keys sublist
#eval Id.run do
  let mut cases := 0
  let mut f1 := 0
  let mut f2 := 0
  let mut f3 := 0
  let mut f4 := 0
  for s in reachable do
    cases := cases + 1
    let sorted := (keys s).Pairwise (· < ·)
    if decide ((blackHeight none none s).isSome) != (decide ((rbh s).isSome ∧ sorted)) then f1 := f1 + 1
    match rbh s with
    | none => pure ()
    | some n =>
      for k in List.range 9 do
        let r := Fixed.del k s
        if !(decide (DelInv (isRed s) r n) && (keys r).isSublist (keys s)) then f2 := f2 + 1
      match s with
      | T _ _ _ _ =>
        let (y, r) := Fixed.splitRightmost s
        if !(decide (DelInv (isRed s) r n) && keys s == keys r ++ [y.1]) then f3 := f3 + 1
        let r := Fixed.removeRoot s
        if !(decide (DelInv (isRed s) r n) && (keys r).isSublist (keys s)) then f4 := f4 + 1
      | _ => pure ()
  return (reachable.length, cases, f1, f2, f3, f4)

/-! The bubble lemma quantifies over all trees, not only reachable ones: test it on
    every tree with at most 3 nodes (all four colors, E or EE at the leaves) as the
    changed child and every valid tree with at most 4 nodes as the sibling. -/
def gens (n : Nat) : Array (List Tree) := Id.run do
  let mut g : Array (List Tree) := #[[E, EE]]
  for m in [1:n+1] do
    let mut l : List Tree := []
    for i in [0:m] do
      for a in g[i]! do
        for b in g[m-1-i]! do
          for c in [R, B, BB, NB] do
            l := T c a (0, 0) b :: l
    g := g.push l
  return g

def upTo (n : Nat) : List Tree := (gens n).toList.flatten

-- T5: bubble with the changed child on the left / on the right.
#eval Id.run do
  let sibs := (upTo 4).filter fun b => (rbh b).isSome
  let chs := upTo 3
  let mut tried := 0
  let mut bad := 0
  for c in [R, B] do
    for w in [false, true] do
      for b in sibs do
        let m := (rbh b).getD 0
        if c == R && (w || isRed b) then continue
        for a in chs do
          if !decide (DelInv w a m) then continue
          tried := tried + 1
          let n := if c == B then m + 1 else m
          if !decide (DelInv (c == R) (Fixed.bubble c a (0, 0) b) n) then bad := bad + 1
          if !decide (DelInv (c == R) (Fixed.bubble c b (0, 0) a) n) then bad := bad + 1
  return (sibs.length, chs.length, tried, bad)
