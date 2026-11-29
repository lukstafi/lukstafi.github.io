/-
  The binary search tree map of Curious OCaml, Section 4.11, with Nat keys,
  and the laws of Section 4.8 / 4.12 proved for every tree satisfying the
  search-tree invariant.
-/

namespace GrindTry

-- PROGRAM
inductive Tree (β : Type) where
  | empty : Tree β
  | node : Tree β → Nat → β → Tree β → Tree β
deriving Repr, DecidableEq

open Tree

variable {β : Type}

def member (k : Nat) : Tree β → Bool
  | empty => false
  | node m1 k2 _ m2 =>
    if k = k2 then true
    else if k < k2 then member k m1
    else member k m2

def find (k : Nat) : Tree β → Option β
  | empty => none
  | node m1 k2 v m2 =>
    if k = k2 then some v
    else if k < k2 then find k m1
    else find k m2

def add (k : Nat) (v : β) : Tree β → Tree β
  | empty => node empty k v empty
  | node m1 k2 v2 m2 =>
    if k = k2 then node m1 k v m2
    else if k < k2 then node (add k v m1) k2 v2 m2
    else node m1 k2 v2 (add k v m2)

def splitRightmost : Tree β → Option (Nat × β × Tree β)
  | empty => none
  | node m1 k v empty => some (k, v, m1)
  | node m1 k v m2 =>
    match splitRightmost m2 with
    | some (rk, rv, rm) => some (rk, rv, node m1 k v rm)
    | none => none

def remove (k : Nat) : Tree β → Tree β
  | empty => empty
  | node m1 k2 v m2 =>
    if k = k2 then
      match m1, m2 with
      | m1, empty => m1
      | empty, m2 => m2
      | m1, m2 =>
        match splitRightmost m1 with
        | some (rk, rv, rm) => node rm rk rv m2
        | none => m2   -- unreachable: m1 is a node here
    else if k < k2 then node (remove k m1) k2 v m2
    else node m1 k2 v (remove k m2)
-- END PROGRAM

-- STATEMENTS (invariant)
def AllKeys (P : Nat → Prop) : Tree β → Prop
  | empty => True
  | node m1 k _ m2 => AllKeys P m1 ∧ P k ∧ AllKeys P m2

def Ordered : Tree β → Prop
  | empty => True
  | node m1 k _ m2 =>
    Ordered m1 ∧ Ordered m2 ∧ AllKeys (· < k) m1 ∧ AllKeys (k < ·) m2
-- END STATEMENTS


theorem find_add_g (j k : Nat) (v : β) (m : Tree β) :
    find j (add k v m) = if j = k then some v else find j m := by
  induction m <;> grind [find, add]

theorem member_eq_find_isSome_g (k : Nat) (m : Tree β) :
    member k m = (find k m).isSome := by
  induction m <;> grind [member, find]

theorem find_none_of_allKeys_g {P : Nat → Prop} {j : Nat} {t : Tree β}
    (h : AllKeys P t) (hj : ¬ P j) : find j t = none := by
  induction t <;> grind [find, AllKeys]

theorem allKeys_add_g {P : Nat → Prop} {k : Nat} {v : β} (hk : P k) {t : Tree β}
    (h : AllKeys P t) : AllKeys P (add k v t) := by
  induction t <;> grind [add, AllKeys]

theorem ordered_add_g {k : Nat} {v : β} {t : Tree β} (h : Ordered t) :
    Ordered (add k v t) := by
  induction t <;> grind [add, Ordered, AllKeys, allKeys_add_g]

theorem allKeys_mono_g {P Q : Nat → Prop} (hpq : ∀ x, P x → Q x) {t : Tree β}
    (h : AllKeys P t) : AllKeys Q t := by
  induction t <;> grind [AllKeys]

theorem splitRightmost_allKeys_g {P : Nat → Prop} {t : Tree β} {rk rv rm}
    (h : splitRightmost t = some (rk, rv, rm)) (ha : AllKeys P t) : P rk ∧ AllKeys P rm := by
  fun_induction splitRightmost t generalizing rk rv rm <;> grind [AllKeys]

theorem splitRightmost_spec_g {t : Tree β} {rk rv rm}
    (h : splitRightmost t = some (rk, rv, rm)) (ho : Ordered t) :
      Ordered rm ∧ AllKeys (· < rk) rm ∧
      ∀ j, find j t = if j = rk then some rv else find j rm := by
  fun_induction splitRightmost t generalizing rk rv rm <;>
    grind [Ordered, AllKeys, find, find_none_of_allKeys_g, splitRightmost_allKeys_g, allKeys_mono_g]

theorem splitRightmost_node_isSome_g (m1 : Tree β) (k : Nat) (v : β) (m2 : Tree β) :
    (splitRightmost (node m1 k v m2)).isSome := by
  fun_induction splitRightmost (node m1 k v m2) <;> grind [splitRightmost]

theorem splitRightmost_lt_g {t : Tree β} {rk rv rm k}
    (h : splitRightmost t = some (rk, rv, rm)) (ha : AllKeys (· < k) t) :
    rk < k ∧ AllKeys (· < k) rm := splitRightmost_allKeys_g h ha

theorem find_remove_g (j k : Nat) {m : Tree β} (ho : Ordered m) :
    find j (remove k m) = if j = k then none else find j m := by
  fun_induction remove k m <;>
    grind [Ordered, AllKeys, find, find_none_of_allKeys_g, splitRightmost_spec_g, splitRightmost_lt_g, splitRightmost_node_isSome_g, splitRightmost]

end GrindTry
