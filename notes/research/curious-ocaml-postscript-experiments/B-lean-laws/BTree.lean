/-
  The binary search tree map of Curious OCaml, Section 4.11, with keys from any type
  with decidable `=` and `<`; the laws of `<` that each proof needs are
  assumed per theorem,
  and the laws of Section 4.8 / 4.12 proved for every tree satisfying the
  search-tree invariant.
-/

namespace BTree

set_option linter.unusedSectionVars false

-- PROGRAM
inductive Tree (α β : Type) where
  | empty : Tree α β
  | node : Tree α β → α → β → Tree α β → Tree α β
deriving Repr, DecidableEq

open Tree

variable {α β : Type} [LT α] [DecidableEq α] [DecidableLT α]

def member (k : α) : Tree α β → Bool
  | empty => false
  | node m1 k2 _ m2 =>
    if k = k2 then true
    else if k < k2 then member k m1
    else member k m2

def find (k : α) : Tree α β → Option β
  | empty => none
  | node m1 k2 v m2 =>
    if k = k2 then some v
    else if k < k2 then find k m1
    else find k m2

def add (k : α) (v : β) : Tree α β → Tree α β
  | empty => node empty k v empty
  | node m1 k2 v2 m2 =>
    if k = k2 then node m1 k v m2
    else if k < k2 then node (add k v m1) k2 v2 m2
    else node m1 k2 v2 (add k v m2)

def splitRightmost : Tree α β → Option (α × β × Tree α β)
  | empty => none
  | node m1 k v empty => some (k, v, m1)
  | node m1 k v m2 =>
    match splitRightmost m2 with
    | some (rk, rv, rm) => some (rk, rv, node m1 k v rm)
    | none => none

def remove (k : α) : Tree α β → Tree α β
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

-- STATEMENTS (keys)
/-- What the proofs assume about `<` on keys: a strict total order. -/
class StrictTotal (α : Type) [LT α] : Prop where
  irrefl : ∀ a : α, ¬ a < a
  trans : ∀ {a b c : α}, a < b → b < c → a < c
  total : ∀ {a b : α}, a ≠ b → ¬ a < b → b < a
-- END STATEMENTS

-- STATEMENTS (invariant)
def AllKeys (P : α → Prop) : Tree α β → Prop
  | empty => True
  | node m1 k _ m2 => AllKeys P m1 ∧ P k ∧ AllKeys P m2

def Ordered : Tree α β → Prop
  | empty => True
  | node m1 k _ m2 =>
    Ordered m1 ∧ Ordered m2 ∧ AllKeys (· < k) m1 ∧ AllKeys (k < ·) m2
-- END STATEMENTS

-- PROOFS
theorem lt_asymm' [StrictTotal α] {a b : α} (h : a < b) : ¬ b < a :=
  fun h' => StrictTotal.irrefl a (StrictTotal.trans h h')

theorem ne_of_lt' [StrictTotal α] {a b : α} (h : a < b) : a ≠ b :=
  fun e => StrictTotal.irrefl a (e ▸ h)

theorem allKeys_mono {P Q : α → Prop} (h : ∀ x, P x → Q x) :
    ∀ {t : Tree α β}, AllKeys P t → AllKeys Q t
  | empty, _ => trivial
  | node _ _ _ _, ⟨h1, hk, h2⟩ => ⟨allKeys_mono h h1, h _ hk, allKeys_mono h h2⟩

theorem find_none_of_allKeys {P : α → Prop} {j : α} :
    ∀ {t : Tree α β}, AllKeys P t → ¬ P j → find j t = none
  | empty, _, _ => rfl
  | node m1 k v m2, ⟨h1, hk, h2⟩, hj => by
    have hjk : j ≠ k := fun e => hj (e ▸ hk)
    simp only [find, hjk, ite_false]
    split
    · exact find_none_of_allKeys h1 hj
    · exact find_none_of_allKeys h2 hj

theorem allKeys_add {P : α → Prop} {k : α} {v : β} (hk : P k) :
    ∀ {t : Tree α β}, AllKeys P t → AllKeys P (add k v t)
  | empty, _ => ⟨trivial, hk, trivial⟩
  | node m1 k2 v2 m2, ⟨h1, h2k, h2⟩ => by
    simp only [add]
    split
    · exact ⟨h1, hk, h2⟩
    · split
      · exact ⟨allKeys_add hk h1, h2k, h2⟩
      · exact ⟨h1, h2k, allKeys_add hk h2⟩

theorem ordered_add [StrictTotal α] {k : α} {v : β} :
    ∀ {t : Tree α β}, Ordered t → Ordered (add k v t)
  | empty, _ => ⟨trivial, trivial, trivial, trivial⟩
  | node m1 k2 v2 m2, ⟨o1, o2, a1, a2⟩ => by
    simp only [add]
    split
    · subst_vars; exact ⟨o1, o2, a1, a2⟩
    · split
      · exact ⟨ordered_add o1, o2, allKeys_add (by assumption) a1, a2⟩
      · exact ⟨o1, ordered_add o2, a1, allKeys_add (StrictTotal.total (by assumption) (by assumption)) a2⟩

theorem splitRightmost_node_isSome (m1 : Tree α β) (k : α) (v : β) (m2 : Tree α β) :
    (splitRightmost (node m1 k v m2)).isSome := by
  induction m2 generalizing m1 k v with
  | empty => rfl
  | node a k' v' b _ ih =>
    simp only [splitRightmost]
    split
    · rfl
    · rename_i h; have := ih a k' v'; rw [h] at this; exact absurd this (by simp)

theorem splitRightmost_allKeys {P : α → Prop} :
    ∀ {t : Tree α β} {rk rv rm}, splitRightmost t = some (rk, rv, rm) →
      AllKeys P t → P rk ∧ AllKeys P rm
  | empty, _, _, _, h, _ => by simp [splitRightmost] at h
  | node m1 k v empty, rk, rv, rm, h, ⟨h1, hk, _⟩ => by
    simp only [splitRightmost, Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl, rfl⟩ := h
    exact ⟨hk, h1⟩
  | node m1 k v (node a k' v' b), rk, rv, rm, h, ⟨h1, hk, h2⟩ => by
    simp only [splitRightmost] at h
    split at h
    · rename_i rk' rv' rm' hs
      simp only [Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl, rfl⟩ := h
      have ih := splitRightmost_allKeys hs h2
      exact ⟨ih.1, h1, hk, ih.2⟩
    · simp at h

theorem splitRightmost_spec [StrictTotal α] :
    ∀ {t : Tree α β} {rk rv rm}, splitRightmost t = some (rk, rv, rm) → Ordered t →
      Ordered rm ∧ AllKeys (· < rk) rm ∧
      ∀ j, find j t = if j = rk then some rv else find j rm
  | empty, _, _, _, h, _ => by simp [splitRightmost] at h
  | node m1 k v empty, rk, rv, rm, h, ⟨o1, _, a1, _⟩ => by
    simp only [splitRightmost, Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl, rfl⟩ := h
    refine ⟨o1, a1, fun j => ?_⟩
    simp only [find]
    by_cases hj : j = k
    · simp [hj]
    · by_cases hl : j < k
      · simp [hj, hl]
      · simp [hj, hl, find_none_of_allKeys a1 hl]
  | node m1 k v (node a k' v' b), rk, rv, rm, h, ⟨o1, o2, a1, a2⟩ => by
    simp only [splitRightmost] at h
    split at h
    · rename_i rk' rv' rm' hs
      simp only [Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨e1, e2, e3⟩ := h
      subst e1 e2 e3
      obtain ⟨orm, arm, hf⟩ := splitRightmost_spec hs o2
      obtain ⟨hkrk, a2'⟩ := splitRightmost_allKeys hs a2
      refine ⟨⟨o1, orm, a1, a2'⟩, ⟨allKeys_mono (fun x hx => StrictTotal.trans hx hkrk) a1, hkrk, arm⟩, fun j => ?_⟩
      have hfj := hf j
      simp only [find] at hfj ⊢
      by_cases hj : j = rk'
      · subst hj
        have h1 : ¬ j = k := fun e => ne_of_lt' hkrk e.symm
        have h2 : ¬ j < k := lt_asymm' hkrk
        simp only [h1, h2, ite_false] at hfj ⊢
        simpa using hfj
      · simp only [hj, ite_false] at hfj ⊢
        rw [hfj]
    · simp at h

theorem allKeys_remove {P : α → Prop} {k : α} :
    ∀ {t : Tree α β}, AllKeys P t → AllKeys P (remove k t)
  | empty, _ => trivial
  | node m1 k2 v m2, ⟨h1, hk, h2⟩ => by
    simp only [remove]
    split
    · split
      · exact h1
      · exact h2
      · split
        · rename_i hs
          obtain ⟨hr, hrm⟩ := splitRightmost_allKeys hs h1
          exact ⟨hrm, hr, h2⟩
        · exact h2
    · split
      · exact ⟨allKeys_remove h1, hk, h2⟩
      · exact ⟨h1, hk, allKeys_remove h2⟩

theorem ordered_remove [StrictTotal α] {k : α} :
    ∀ {t : Tree α β}, Ordered t → Ordered (remove k t)
  | empty, _ => trivial
  | node m1 k2 v m2, ⟨o1, o2, a1, a2⟩ => by
    simp only [remove]
    split
    · split
      · exact o1
      · exact o2
      · split
        · rename_i hs
          obtain ⟨orm, arm, _⟩ := splitRightmost_spec hs o1
          obtain ⟨hr, _⟩ := splitRightmost_allKeys hs a1
          exact ⟨orm, o2, arm, allKeys_mono (fun x hx => StrictTotal.trans hr hx) a2⟩
        · exact o2
    · split
      · exact ⟨ordered_remove o1, o2, allKeys_remove a1, a2⟩
      · exact ⟨o1, ordered_remove o2, a1, allKeys_remove a2⟩

theorem ordered_empty : Ordered (empty : Tree α β) := trivial

/-! ## The laws -/

theorem member_eq_find_isSome (k : α) :
    ∀ (m : Tree α β), member k m = (find k m).isSome
  | empty => rfl
  | node m1 k2 v m2 => by
    simp only [member, find]
    split
    · rfl
    · split
      · exact member_eq_find_isSome k m1
      · exact member_eq_find_isSome k m2

theorem find_add (j k : α) (v : β) :
    ∀ (m : Tree α β), find j (add k v m) = if j = k then some v else find j m
  | empty => by simp only [add, find]; by_cases h : j = k <;> simp [h]
  | node m1 k2 v2 m2 => by
    simp only [add]
    by_cases h1 : k = k2
    · subst h1; simp only [ite_true, find]
      by_cases hj : j = k <;> simp [hj]
    · simp only [h1, ite_false]
      by_cases h2 : k < k2
      · simp only [h2, ite_true, find, find_add j k v m1]
        by_cases hj : j = k
        · subst hj; simp [h1, h2]
        · simp [hj]
      · simp only [h2, ite_false, find, find_add j k v m2]
        by_cases hj : j = k
        · subst hj; simp [h1, h2]
        · simp [hj]

theorem find_remove [StrictTotal α] (j k : α) :
    ∀ {m : Tree α β}, Ordered m → find j (remove k m) = if j = k then none else find j m
  | empty, _ => by simp [remove, find]
  | node m1 k2 v m2, ⟨o1, o2, a1, a2⟩ => by
    simp only [remove]
    by_cases hk : k = k2
    · subst hk
      simp only [ite_true]
      split
      · -- right subtree empty: m1 replaces the node
        by_cases hj : j = k
        · subst hj; simp [find_none_of_allKeys a1 (StrictTotal.irrefl j)]
        · by_cases hl : j < k
          · simp [find, hj, hl]
          · simp [find, hj, hl, find_none_of_allKeys a1 hl]
      · -- left subtree empty: m2 replaces the node
        by_cases hj : j = k
        · subst hj; simp [find_none_of_allKeys a2 (StrictTotal.irrefl j)]
        · by_cases hl : j < k
          · have : ¬ k < j := lt_asymm' hl
            simp [find, hj, hl, find_none_of_allKeys a2 this]
          · simp [find, hj, hl]
      · split
        · rename_i rk rv rm hs
          obtain ⟨_, arm, hf⟩ := splitRightmost_spec hs o1
          obtain ⟨hr, _⟩ := splitRightmost_allKeys hs a1
          simp only [find]
          rw [hf j]
          by_cases hj : j = k
          · subst hj
            have h1 : ¬ j = rk := fun e => ne_of_lt' hr e.symm
            have h2 : ¬ j < rk := lt_asymm' hr
            simp [h1, h2, find_none_of_allKeys a2 (StrictTotal.irrefl j)]
          · by_cases hjr : j = rk
            · subst hjr; simp [hj, hr]
            · by_cases hl : j < k
              · by_cases hl2 : j < rk
                · simp [hj, hjr, hl, hl2]
                · simp [hj, hjr, hl, hl2, find_none_of_allKeys arm hl2]
                  have : ¬ k < j := lt_asymm' hl
                  exact find_none_of_allKeys a2 this
              · have : ¬ j < rk := fun h => hl (StrictTotal.trans h hr)
                simp [hj, hjr, hl, this]
        · rename_i hne _ _ hnone
          cases m1 with
          | empty => exact absurd rfl hne
          | node a b c d =>
            have := splitRightmost_node_isSome a b c d
            simp [hnone] at this
    · simp only [hk, ite_false]
      split
      · simp only [find, find_remove j k o1]
        by_cases hj : j = k
        · subst hj; simp [*]
        · simp [hj]
      · simp only [find, find_remove j k o2]
        by_cases hj : j = k
        · subst hj; simp [*]
        · simp [hj]

/-! ## The laws of Sections 4.8 and 4.12, one theorem each -/

theorem member_empty (k : α) : member k (empty : Tree α β) = false := rfl
theorem find_empty (k : α) : find k (empty : Tree α β) = none := rfl
theorem remove_empty (k : α) : remove k (empty : Tree α β) = empty := rfl

theorem find_add_self (k : α) (v : β) (m : Tree α β) :
    find k (add k v m) = some v := by simp [find_add]

theorem find_add_add (k : α) (v1 v2 : β) (m : Tree α β) :
    find k (add k v2 (add k v1 m)) = some v2 := find_add_self k v2 _

theorem member_add_self (k : α) (v : β) (m : Tree α β) :
    member k (add k v m) = true := by simp [member_eq_find_isSome, find_add]

theorem find_add_ne {j k : α} (h : j ≠ k) (v : β) (m : Tree α β) :
    find j (add k v m) = find j m := by simp [find_add, h]

theorem member_add_ne {j k : α} (h : j ≠ k) (v : β) (m : Tree α β) :
    member j (add k v m) = member j m := by simp [member_eq_find_isSome, find_add, h]

theorem find_remove_self [StrictTotal α] (k : α) {m : Tree α β} (hm : Ordered m) :
    find k (remove k m) = none := by simp [find_remove k k hm]

theorem member_remove_self [StrictTotal α] (k : α) {m : Tree α β} (hm : Ordered m) :
    member k (remove k m) = false := by
  simp [member_eq_find_isSome, find_remove k k hm]

theorem find_remove_ne [StrictTotal α] {j k : α} (h : j ≠ k) {m : Tree α β} (hm : Ordered m) :
    find j (remove k m) = find j m := by simp [find_remove j k hm, h]

theorem member_remove_ne [StrictTotal α] {j k : α} (h : j ≠ k) {m : Tree α β} (hm : Ordered m) :
    member j (remove k m) = member j m := by
  simp [member_eq_find_isSome, find_remove j k hm, h]

/-- check: remove after adding twice. -/
theorem member_remove_add_add [StrictTotal α] (k : α) (v1 v2 : β) {m : Tree α β} (hm : Ordered m) :
    member k (remove k (add k v2 (add k v1 m))) = false ∧
    find k (remove k (add k v2 (add k v1 m))) = none :=
  ⟨member_remove_self k (ordered_add (ordered_add hm)),
   find_remove_self k (ordered_add (ordered_add hm))⟩

/-- Section 4.8, the axioms with ⇔, in the book's own form. -/
theorem axiom_member_add (k k2 : α) (v : β) (m : Tree α β) :
    (member k (add k2 v m) = true ∧ k ≠ k2) ↔ (member k m = true ∧ k ≠ k2) := by
  constructor
  · rintro ⟨h1, h2⟩; exact ⟨member_add_ne h2 v m ▸ h1, h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨(member_add_ne h2 v m).symm ▸ h1, h2⟩

theorem axiom_member_remove [StrictTotal α] (k k2 : α) {m : Tree α β} (hm : Ordered m) :
    (member k (remove k2 m) = true ∧ k ≠ k2) ↔ (member k m = true ∧ k ≠ k2) := by
  constructor
  · rintro ⟨h1, h2⟩; exact ⟨member_remove_ne h2 hm ▸ h1, h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨(member_remove_ne h2 hm).symm ▸ h1, h2⟩

theorem axiom_find_add (k k2 : α) (v v2 : β) (m : Tree α β) :
    (find k (add k2 v2 m) = some v ∧ k ≠ k2) ↔ (find k m = some v ∧ k ≠ k2) := by
  constructor
  · rintro ⟨h1, h2⟩; exact ⟨find_add_ne h2 v2 m ▸ h1, h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨(find_add_ne h2 v2 m).symm ▸ h1, h2⟩

theorem axiom_find_remove [StrictTotal α] (k k2 : α) (v : β) {m : Tree α β} (hm : Ordered m) :
    (find k (remove k2 m) = some v ∧ k ≠ k2) ↔ (find k m = some v ∧ k ≠ k2) := by
  constructor
  · rintro ⟨h1, h2⟩; exact ⟨find_remove_ne h2 hm ▸ h1, h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨(find_remove_ne h2 hm).symm ▸ h1, h2⟩

/-! ## The invariant is needed for remove, not for add -/

-- A tree that violates the invariant (key 5 twice): remove 5 leaves a 5 behind.
example : find 5 (remove 5 (node empty (5 : Nat) (0 : Nat) (node empty 5 1 empty))) = some 1 := by decide

-- The book's test of Section 4.11: insert 5, 3, 2, 7, remove 5.
example :
    remove 5 (add 7 7 (add 2 2 (add 3 3 (add (5 : Nat) (5 : Nat) empty)))) = node (node empty 2 2 empty) 3 3 (node empty 7 7 empty) := by decide
-- END PROOFS

end BTree

open BTree in
#print axioms ordered_empty
open BTree in
#print axioms ordered_add
open BTree in
#print axioms ordered_remove
open BTree in
#print axioms member_eq_find_isSome
open BTree in
#print axioms find_add
open BTree in
#print axioms find_remove
open BTree in
#print axioms axiom_member_remove
open BTree in
#print axioms axiom_find_remove
open BTree in
#print axioms member_remove_add_add
open BTree in
#print axioms find_remove_ne
open BTree in
#print axioms member_remove_ne
open BTree in
#print axioms find_add_ne
open BTree in
#print axioms member_add_ne
open BTree in
#print axioms find_add_self
open BTree in
#print axioms find_remove_self

/-! Nat satisfies the assumptions, so the general theorems apply to the book's int keys. -/
instance : BTree.StrictTotal Nat where
  irrefl := Nat.lt_irrefl
  trans := Nat.lt_trans
  total := fun h h' => by omega

instance : BTree.StrictTotal Int where
  irrefl := Int.lt_irrefl
  trans := Int.lt_trans
  total := fun h h' => by omega

example (m : BTree.Tree Int String) (hm : BTree.Ordered m) (k : Int) :
    BTree.find k (BTree.remove k m) = none := BTree.find_remove_self k hm

