/-
  Probe 1: red-black deletion with double black (BB) and negative black (NB).
  Two versions of deletion:
  * `Fixed`: projects/maps/red_black.ml (the corrected code);
  * `Lecture`: the lecture's code as given (module `Lecture`, variant `Given`,
    in projects/maps/laws.ml).
  Keys and values are Nat. OCaml's `failwith` / `raise Not_found` become `panic!`,
  which in compiled code prints a message and returns `default`; logically it
  *is* `default`. The `Inhabited` instances choose defaults that are not valid
  trees, so a panic cannot pass the validity check by accident at the point where
  it happens.
-/

namespace RB

inductive Color | R | B | BB | NB
deriving DecidableEq, Repr

instance : Inhabited Color := ⟨.NB⟩

open Color

abbrev K := Nat × Nat

inductive Tree
  | E
  | EE
  | T : Color → Tree → K → Tree → Tree
deriving DecidableEq, Repr

instance : Inhabited Tree := ⟨.EE⟩

open Tree

/-! ## Validity: `check_red_black` of red_black.ml, as a Bool -/

def isRed : Tree → Bool
  | T R _ _ _ => true
  | _ => false

def blackHeight (lo hi : Option Nat) : Tree → Option Nat
  | E => some 0
  | EE => none
  | T color left (x, _) right =>
    if (color == R || color == B) && (match lo with | none => true | some l => decide (l < x))
       && (match hi with | none => true | some h => decide (x < h))
       && (color == B || !(isRed left || isRed right)) then
      match blackHeight lo (some x) left, blackHeight (some x) hi right with
      | some a, some b => if a = b then some (if color = B then a + 1 else a) else none
      | _, _ => none
    else none

def valid (t : Tree) : Bool := !isRed t && (blackHeight none none t).isSome

/-! ## Insertion (red_black.ml; shared by both versions) -/

def balance : Color → Tree → K → Tree → Tree
  | B, T R (T R a x b) y c, z, d
  | B, T R a x (T R b y c), z, d
  | B, a, x, T R (T R b y c) z d
  | B, a, x, T R b y (T R c z d) => T R (T B a x b) y (T B c z d)
  | color, a, x, b => T color a x b

def ins (k : Nat) (v : Nat) : Tree → Tree
  | E => T R E (k, v) E
  | T color a (k2, v2) b =>
    if k < k2 then balance color (ins k v a) (k2, v2) b
    else if k > k2 then balance color a (k2, v2) (ins k v b)
    else T color a (k, v) b
  | EE => panic! "add: impossible"

def add (k v : Nat) (m : Tree) : Tree :=
  match ins k v m with
  | T _ a y b => T B a y b
  | E | EE => panic! "add: impossible"

def build (ks : List Nat) : Tree := ks.foldl (fun t k => add k k t) E

/-! ## The fixed deletion (red_black.ml) -/
namespace Fixed

def blacker : Color → Color
  | NB => R | R => B | B => BB
  | BB => panic! "blacker: impossible"

def redder : Color → Color
  | BB => B | B => R | R => NB
  | NB => panic! "redder: impossible"

def redderTree : Tree → Tree
  | EE => E
  | T color a x b => T (redder color) a x b
  | E => panic! "redder_tree: impossible"

def isDouble : Tree → Bool
  | EE | T BB _ _ _ => true
  | E | T _ _ _ _ => false

def rebalance : Color → Tree → K → Tree → Tree
  | BB, T R (T R a x b) y c, z, d
  | BB, T R a x (T R b y c), z, d
  | BB, a, x, T R (T R b y c) z d
  | BB, a, x, T R b y (T R c z d) => T B (T B a x b) y (T B c z d)
  | BB, a, x, T NB (T B b y c) z (d@(T B _ _ _)) =>
      T B (T B a x b) y (balance B c z (redderTree d))
  | BB, T NB (a@(T B _ _ _)) x (T B b y c), z, d =>
      T B (balance B (redderTree a) x b) y (T B c z d)
  | color, a, x, b => balance color a x b

def bubble (color : Color) (a : Tree) (x : K) (b : Tree) : Tree :=
  if isDouble a || isDouble b then
    rebalance (blacker color) (redderTree a) x (redderTree b)
  else T color a x b

mutual
def removeRoot : Tree → Tree
  | T R E _ E => E
  | T B E _ E => EE
  | T B (T R a y b) _ E
  | T B E _ (T R a y b) => T B a y b
  | T color (a@(T _ _ _ _)) _ (b@(T _ _ _ _)) =>
      match splitRightmost a with
      | (y, a) => bubble color a y b
  | _ => panic! "remove_root: impossible"
termination_by t => (sizeOf t, 0)

def splitRightmost : Tree → K × Tree
  | T c a y E => (y, removeRoot (T c a y E))
  | T color a x b =>
      match splitRightmost b with
      | (y, b) => (y, bubble color a x b)
  | E | EE => panic! "Not_found"
termination_by t => (sizeOf t, 1)
end

def del (k : Nat) : Tree → Tree
  | E => E
  | T color a (k2, v2) b =>
    if k = k2 then removeRoot (T color a (k2, v2) b)
    else if k < k2 then bubble color (del k a) (k2, v2) b
    else bubble color a (k2, v2) (del k b)
  | EE => panic! "remove: impossible"

def remove (k : Nat) (m : Tree) : Tree :=
  match del k m with
  | T _ a x b => T B a x b
  | E | EE => E

end Fixed

/-! ## The lecture's deletion, bubble as given (laws.ml, module Lecture, Given) -/
namespace Lecture

def blacken : Color → Color
  | R => B | B => BB | NB => R
  | BB => panic! "blacken: impossible"

def whiten : Color → Color
  | R => NB | B => R | BB => B
  | NB => panic! "whiten: impossible"

def rank : Color → Nat
  | BB => 1
  | _ => 0

def balance : Color → Tree → K → Tree → Tree
  | B, T R (T R a x b) y c, z, d
  | B, T R a x (T R b y c), z, d
  | B, a, x, T R (T R b y c) z d
  | B, a, x, T R b y (T R c z d) => T (whiten B) (T B a x b) y (T B c z d)
  | BB, T R (T R a x b) y c, z, d
  | BB, T R a x (T R b y c), z, d
  | BB, a, x, T R (T R b y c) z d
  | BB, a, x, T R b y (T R c z d) => T (whiten BB) (T B a x b) y (T B c z d)
  | BB, T NB (T B a w b) x (T B c y d), z, e =>
      T B (balance B (T R a w b) x c) y (T B d z e)
  | BB, a, x, T NB (T B b y c) z (T B d w e) =>
      T B (T B a x b) y (balance B c z (T R d w e))
  | color, a, x, b => T color a x b
termination_by c => rank c
decreasing_by all_goals simp [rank]

def bubble : Color → Tree → K → Tree → Tree
  | c1, T c2 a x b, y, T c3 c z d =>
    if c1 = BB || c2 = BB then
      balance (blacken c1) (T (whiten c2) a x b) y (T (whiten c3) c z d)
    else T c1 (T c2 a x b) y (T c3 c z d)
  | c, a, x, b => T c a x b

def findMax : Tree → K
  | T _ _ y E => y
  | T _ _ _ b => findMax b
  | _ => panic! "Not_found"

mutual
def delete : Tree → Tree
  | T R E _ E => E
  | T B E _ E => EE
  | T B (T R a p b) _ E
  | T B E _ (T R a p b) => T B a p b
  | T c (a@(T _ _ _ _)) _ (b@(T _ _ _ _)) => bubble c (removeMax a) (findMax a) b
  | _ => panic! "delete: impossible"
termination_by t => (sizeOf t, 0)

def removeMax : Tree → Tree
  | T c a x E => delete (T c a x E)
  | T c a x b => bubble c a x (removeMax b)
  | _ => panic! "Not_found"
termination_by t => (sizeOf t, 1)
end

def removeL (k : Nat) : Tree → Tree
  | EE => panic! "remove: impossible"
  | E => E
  | T c a (k2, v2) b =>
    if k = k2 then delete (T c a (k2, v2) b)
    else if k < k2 then bubble c (removeL k a) (k2, v2) b
    else bubble c a (k2, v2) (removeL k b)

def remove (k : Nat) (m : Tree) : Tree :=
  match removeL k m with
  | T _ a x b => T B a x b
  | E | EE => E

end Lecture

end RB
