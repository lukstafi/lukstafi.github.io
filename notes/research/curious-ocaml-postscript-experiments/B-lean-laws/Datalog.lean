/- Probe 2: four ways to get the saturation loop accepted. The body of `loop` is
   the same in all four; only the recursion scheme around it changes. -/

structure Stats where
  rounds : Nat
  firings : Nat
  derived : List Nat
deriving Repr, Inhabited   -- `partial` and `partial_fixpoint` need a nonempty result type

def dedup {F : Type} [DecidableEq F] : List F → List F
  | [] => []
  | x :: xs => if x ∈ xs then dedup xs else x :: dedup xs

variable {F : Type} [DecidableEq F]

theorem mem_of_mem_dedup {α : Type} [DecidableEq α] {x : α} :
    ∀ {l : List α}, x ∈ dedup l → x ∈ l
  | [], h => by simp [dedup] at h
  | y :: ys, h => by
    simp only [dedup] at h
    split at h
    · exact List.mem_cons_of_mem _ (mem_of_mem_dedup h)
    · simp only [List.mem_cons] at h ⊢
      rcases h with h | h
      · exact Or.inl h
      · exact Or.inr (mem_of_mem_dedup h)

theorem mem_dedup {α : Type} [DecidableEq α] {x : α} :
    ∀ {l : List α}, x ∈ l → x ∈ dedup l
  | [], h => by simp at h
  | y :: ys, h => by
    simp only [dedup]
    split
    · rename_i hy
      simp only [List.mem_cons] at h
      rcases h with rfl | h
      · exact mem_dedup hy
      · exact mem_dedup h
    · simp only [List.mem_cons] at h ⊢
      rcases h with h | h
      · exact Or.inl h
      · exact Or.inr (mem_dedup h)


/-! ### 1. `partial` -/
partial def loopPartial (round : List F → List F → List F)
    (n : Nat) (db delta : List F) (firings : Nat) (derived : List Nat) :
    List F × Stats :=
  let fired := round db delta
  let fresh := (dedup fired).filter (· ∉ db)
  let firings := firings + fired.length
  let derived := fresh.length :: derived
  if fresh.isEmpty then (db, { rounds := n, firings, derived := derived.reverse })
  else loopPartial round (n + 1) (db ++ fresh) fresh firings derived

-- Cost: the definition is opaque to the logic. Nothing can be proved about it:
/--
error: Tactic `unfold` failed to unfold `loopPartial` in
  (loopPartial round 1 db db 0 []).fst = db
-/
#guard_msgs in
example (round : List F → List F → List F) (db : List F) (h : round db db = []) :
    (loopPartial round 1 db db 0 []).1 = db := by
  unfold loopPartial

/-! ### 2. Explicit fuel -/
def loopFuel (round : List F → List F → List F) :
    (fuel : Nat) → (n : Nat) → (db delta : List F) → (firings : Nat) → (derived : List Nat) →
    Option (List F × Stats)
  | 0, _, _, _, _, _ => none          -- out of fuel: no answer
  | fuel + 1, n, db, delta, firings, derived =>
    let fired := round db delta
    let fresh := (dedup fired).filter (· ∉ db)
    let firings := firings + fired.length
    let derived := fresh.length :: derived
    if fresh.isEmpty then some (db, { rounds := n, firings, derived := derived.reverse })
    else loopFuel round fuel (n + 1) (db ++ fresh) fresh firings derived

-- Cost: an extra argument and an `Option`; every theorem must say "for enough fuel".
-- What one can prove at once: a successful run returns a database that the last
-- round cannot extend.
theorem loopFuel_fixpoint (round : List F → List F → List F) :
    ∀ fuel n db delta firings derived r s,
      loopFuel round fuel n db delta firings derived = some (r, s) →
      ∃ delta', ∀ f ∈ round r delta', f ∈ r := by
  intro fuel
  induction fuel with
  | zero => intro n db delta firings derived r s h; simp [loopFuel] at h
  | succ fuel ih =>
    intro n db delta firings derived r s h
    simp only [loopFuel] at h
    split at h
    · rename_i hfresh
      simp only [Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, -⟩ := h
      refine ⟨delta, fun f hf => ?_⟩
      by_cases hn : f ∈ db
      · exact hn
      · have : f ∈ (dedup (round db delta)).filter (· ∉ db) := by
          simp only [List.mem_filter, decide_eq_true_eq]
          exact ⟨mem_dedup hf, hn⟩
        simp [List.isEmpty_iff] at hfresh
        exact absurd (hfresh f (List.mem_filter.mp this).1) hn
    · exact ih _ _ _ _ _ r s h

/-! ### 3. `partial_fixpoint` -/
def loopPF (round : List F → List F → List F)
    (n : Nat) (db delta : List F) (firings : Nat) (derived : List Nat) :
    List F × Stats :=
  let fired := round db delta
  let fresh := (dedup fired).filter (· ∉ db)
  let firings := firings + fired.length
  let derived := fresh.length :: derived
  if fresh.isEmpty then (db, { rounds := n, firings, derived := derived.reverse })
  else loopPF round (n + 1) (db ++ fresh) fresh firings derived
partial_fixpoint

-- Cost/benefit: the equation is available, so it unfolds in proofs:
example (round : List F → List F → List F) (db : List F) (h : round db db = []) :
    (loopPF round 1 db db 0 []).1 = db := by
  rw [loopPF]; simp [h, dedup]

/-! ### 4. Well-founded recursion on a measure -/
-- Measure: the number of facts of a finite universe U not yet in db. What must be
-- proved about a round: it only derives facts of U from a database inside U.

theorem length_filter_lt {α : Type} (p q : α → Bool) (hqp : ∀ x, q x = true → p x = true) :
    ∀ (U : List α) (x : α), x ∈ U → p x = true → q x = false →
      (U.filter q).length < (U.filter p).length := by
  intro U
  induction U with
  | nil => intro x hx; simp at hx
  | cons y ys ih =>
    intro x hx hpx hqx
    have hle : ∀ (V : List α), (V.filter q).length ≤ (V.filter p).length := by
      intro V
      induction V with
      | nil => simp
      | cons z zs ihz =>
        by_cases hq : q z = true
        · simp [hq, hqp z hq]; omega
        · by_cases hp : p z = true
          · simp [hq, hp]; omega
          · simp [hq, hp]; omega
    simp only [List.mem_cons] at hx
    rcases hx with rfl | hx
    · simp [hpx, hqx]; have := hle ys; omega
    · have := ih x hx hpx hqx
      by_cases hq : q y = true
      · simp [hq, hqp y hq]; omega
      · by_cases hp : p y = true
        · simp [hq, hp]; omega
        · simp [hq, hp]; omega

def loopWF (U : List F) (round : List F → List F → List F)
    (hU : ∀ db delta, (∀ f ∈ db, f ∈ U) → ∀ f ∈ round db delta, f ∈ U)
    (n : Nat) (db delta : List F) (hdb : ∀ f ∈ db, f ∈ U)
    (firings : Nat) (derived : List Nat) : List F × Stats :=
  let fired := round db delta
  let fresh := (dedup fired).filter (· ∉ db)
  let firings := firings + fired.length
  let derived := fresh.length :: derived
  if h : fresh.isEmpty then (db, { rounds := n, firings, derived := derived.reverse })
  else
    loopWF U round hU (n + 1) (db ++ fresh) fresh
      (by
        intro f hf
        rcases List.mem_append.mp hf with hf | hf
        · exact hdb f hf
        · exact hU db delta hdb f (mem_of_mem_dedup (List.mem_filter.mp hf).1))
      firings derived
termination_by (U.filter (fun f => decide (f ∉ db))).length
decreasing_by
  obtain ⟨x, hx⟩ := List.exists_mem_of_ne_nil _ (by simpa [List.isEmpty_iff] using h)
  have hxU : x ∈ U := hU db delta hdb x (mem_of_mem_dedup (List.mem_filter.mp hx).1)
  have hxdb : x ∉ db := by simpa using (List.mem_filter.mp hx).2
  apply length_filter_lt (fun f => decide (f ∉ db)) (fun f => decide (f ∉ db ++ _))
  · intro y hy; simp only [decide_eq_true_eq, List.mem_append, not_or] at hy ⊢; exact hy.1
  · exact hxU
  · simpa using hxdb
  · simp only [decide_eq_false_iff_not, Classical.not_not, List.mem_append]; exact Or.inr hx

/-! ### The four on one example: transitive closure of 1→2→3→4. -/
def tcRound (db _delta : List (Nat × Nat)) : List (Nat × Nat) :=
  db.flatMap fun (a, b) => db.filterMap fun (b', c) => if b = b' then some (a, c) else none

def edges : List (Nat × Nat) := [(1, 2), (2, 3), (3, 4)]
def U4 : List (Nat × Nat) := (List.range' 1 4).flatMap fun a => (List.range' 1 4).map (a, ·)

theorem tcRound_closed : ∀ db delta, (∀ f ∈ db, f ∈ U4) → ∀ f ∈ tcRound db delta, f ∈ U4 := by
  intro db delta hdb f hf
  simp only [tcRound, List.mem_flatMap, List.mem_filterMap] at hf
  obtain ⟨⟨a, b⟩, hab, ⟨b', c⟩, hbc, h⟩ := hf
  split at h
  · simp only [Option.some.injEq] at h; subst h
    have h1 := hdb _ hab; have h2 := hdb _ hbc
    simp [U4] at h1 h2 ⊢; omega
  · simp at h

#eval loopPartial tcRound 1 edges edges 0 []
#eval loopFuel tcRound 10 1 edges edges 0 []
#eval loopFuel tcRound 1 1 edges edges 0 []
#eval loopPF tcRound 1 edges edges 0 []
#eval loopWF U4 tcRound tcRound_closed 1 edges edges (by decide) 0 []

/-! ### What each scheme gives for later proofs -/
#check @loopPF.fixpoint_induct
#check @loopWF.induct
#check @loopFuel.induct
-- Kernel evaluation of the four on the example:
example : (loopFuel tcRound 10 1 edges edges 0 []).isSome = true := by decide
-- The same `decide` on loopPF and loopWF fails ("Tactic `decide` failed to reduce ...
-- reduction got stuck at (loopPF tcRound 1 edges edges 0 []).fst.length.beq 6", and the
-- same for loopWF); see RESULTS.md. Both are removed so that the file checks.
