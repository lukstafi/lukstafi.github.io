/- Probe 1(b): attempt to prove the false statement for the lecture's version. -/
import RedBlack
open RB RB.Tree RB.Color

theorem lecture_remove_valid (k : Nat) (t : Tree) (h : valid t = true) :
    valid (Lecture.remove k t) = true := by
  induction t with
  | E => simpa [Lecture.remove, Lecture.removeL] using h
  | EE => simp [valid, blackHeight, isRed] at h
  | T c l x r ihl ihr =>
    obtain ⟨k2, v2⟩ := x
    simp only [Lecture.remove, Lecture.removeL]
    by_cases hk : k = k2
    · -- k = k2: the root is deleted
      simp only [hk, ite_true]
      sorry
    · simp only [hk, ite_false]
      by_cases hlt : k < k2
      · simp only [hlt, ite_true]
        -- STUCK POINT 1: the goal mentions removeL, the hypothesis ihl mentions remove.
        trace_state
        cases hl : Lecture.removeL k l with
        | E => sorry
        | EE =>
          simp [Lecture.bubble, valid, blackHeight, isRed]
          -- STUCK POINT 2
          trace_state
          sorry
        | T c2 a y b => sorry
      · sorry

/-- What the stuck goal at STUCK POINT 2 asks for exists: a valid left child
    from which `removeL` returns `EE`. Hence the statement is false. -/
example : Lecture.removeL 1 (T B E (1, 1) E) = EE := by
  simp [Lecture.removeL, Lecture.delete]

theorem lecture_remove_not_valid :
    ¬ ∀ k t, valid t = true → valid (Lecture.remove k t) = true := by
  intro h
  have h1 := h 1 (build [1, 2, 3]) (by decide)
  have h2 : valid (Lecture.remove 1 (build [1, 2, 3])) = false := by
    simp [build, add, ins, balance, Lecture.remove, Lecture.removeL, Lecture.delete,
      Lecture.bubble, valid, blackHeight, isRed]
  rw [h1] at h2; contradiction

#print axioms lecture_remove_not_valid
