/- Probe 1(c), phase 2: the true statement for the fixed version (red_black.ml).
   The phase-1 file is kept as RBProveFixed_phase1.lean. Here the invariant of
   `del` is split into a color part (`DelInv`, on `rbh`, keys ignored) and a key
   part (in-order keys only shrink); `blackHeight` is related to both by a bridge
   lemma. Invariants are defined in RBInv.lean and tested in RBInvTest.lean. -/
import RBInv
open RB RB.Tree RB.Color

namespace RB

/-! ## Inversion of `rbh` -/

@[simp] theorem isRed_E : isRed E = false := rfl
@[simp] theorem isRed_EE : isRed EE = false := rfl
@[simp] theorem isRed_TR (a b : Tree) (x : K) : isRed (T R a x b) = true := rfl
@[simp] theorem isRed_TB (a b : Tree) (x : K) : isRed (T B a x b) = false := rfl
@[simp] theorem isRed_TBB (a b : Tree) (x : K) : isRed (T BB a x b) = false := rfl
@[simp] theorem isRed_TNB (a b : Tree) (x : K) : isRed (T NB a x b) = false := rfl

theorem rbh_inv {t : Tree} {n : Nat} (h : rbh t = some n) :
    (t = E ∧ n = 0) ∨
    (∃ a x b m, t = T B a x b ∧ rbh a = some m ∧ rbh b = some m ∧ n = m + 1) ∨
    (∃ a x b, t = T R a x b ∧ rbh a = some n ∧ rbh b = some n ∧
      isRed a = false ∧ isRed b = false) := by
  cases t with
  | E => simp [rbh] at h; exact Or.inl ⟨rfl, h.symm⟩
  | EE => simp [rbh] at h
  | T c a x b =>
    right
    cases c <;> simp only [rbh] at h
    · -- R
      split at h
      · rename_i hc
        split at h
        · rename_i ma mb ha hb
          split at h
          · rename_i hab; subst hab
            simp at h hc; subst h
            exact Or.inr ⟨a, x, b, rfl, ha, hb, by simpa using hc.1, by simpa using hc.2⟩
          · simp at h
        · simp at h
      · simp at h
    · -- B
      split at h
      · split at h
        · rename_i ma mb ha hb
          split at h
          · rename_i hab; subst hab
            simp at h
            exact Or.inl ⟨a, x, b, ma, rfl, ha, hb, h.symm⟩
          · simp at h
        · simp at h
      · simp at h
    · simp at h
    · simp at h

theorem rbh_black_inv {t : Tree} {n : Nat} (h : rbh t = some n) (hr : isRed t = false) :
    (t = E ∧ n = 0) ∨
    (∃ a x b m, t = T B a x b ∧ rbh a = some m ∧ rbh b = some m ∧ n = m + 1) := by
  rcases rbh_inv h with h | h | ⟨a, x, b, rfl, -⟩
  · exact Or.inl h
  · exact Or.inr h
  · simp [isRed] at hr

theorem rbh_T_B {a b : Tree} {x : K} {m : Nat} (ha : rbh a = some m) (hb : rbh b = some m) :
    rbh (T B a x b) = some (m + 1) := by
  simp [rbh, ha, hb]

theorem rbh_T_R {a b : Tree} {x : K} {m : Nat} (ha : rbh a = some m) (hb : rbh b = some m)
    (hra : isRed a = false) (hrb : isRed b = false) :
    rbh (T R a x b) = some m := by
  simp [rbh, ha, hb, hra, hrb]

theorem isDouble_of_rbh {t : Tree} {n : Nat} (h : rbh t = some n) : Fixed.isDouble t = false := by
  rcases rbh_inv h with ⟨rfl, -⟩ | ⟨a, x, b, m, rfl, -⟩ | ⟨a, x, b, rfl, -⟩ <;> rfl

/-! ## `balance B` with a red child that may have a red child -/

theorem balance_red_right {l r1 r2 : Tree} {x y : K} {n : Nat}
    (hl : rbh l = some n) (h1 : rbh r1 = some n) (h2 : rbh r2 = some n) :
    rbh (balance B l x (T R r1 y r2)) = some (n + 1) := by
  rcases rbh_inv hl with ⟨rfl, rfl⟩ | ⟨a, z, b, m, rfl, ha, hb, rfl⟩ |
      ⟨a, z, b, rfl, ha, hb, hra, hrb⟩
  rotate_left 2
  · rcases rbh_black_inv ha hra with ⟨rfl, rfl⟩ | ⟨a1, z1, a2, m1, rfl, ha1, ha2, rfl⟩ <;>
    rcases rbh_black_inv hb hrb with ⟨rfl, -⟩ | ⟨b1, z2, b2, m2, rfl, hb1, hb2, e⟩
    all_goals (try simp only [Option.some.injEq] at *)
    all_goals subst_vars
    all_goals
      rcases rbh_inv h1 with ⟨rfl, -⟩ | ⟨c, u, d, m3, rfl, hc, hd, e1⟩ |
          ⟨c, u, d, rfl, hc, hd, hrc, hrd⟩ <;>
      rcases rbh_inv h2 with ⟨rfl, -⟩ | ⟨e, w, f, m4, rfl, he, hf, e2⟩ |
          ⟨e, w, f, rfl, he, hf, hre, hrf⟩
    all_goals (subst_vars; simp_all [balance, rbh])
  all_goals
    rcases rbh_inv h1 with ⟨rfl, -⟩ | ⟨c, u, d, m3, rfl, hc, hd, e1⟩ |
        ⟨c, u, d, rfl, hc, hd, hrc, hrd⟩ <;>
    rcases rbh_inv h2 with ⟨rfl, -⟩ | ⟨e, w, f, m4, rfl, he, hf, e2⟩ |
        ⟨e, w, f, rfl, he, hf, hre, hrf⟩
  all_goals (subst_vars; simp_all [balance, rbh])


theorem balance_red_left {l1 l2 r : Tree} {x y : K} {n : Nat}
    (h1 : rbh l1 = some n) (h2 : rbh l2 = some n) (hr : rbh r = some n) :
    rbh (balance B (T R l1 y l2) x r) = some (n + 1) := by
  rcases rbh_inv hr with ⟨rfl, rfl⟩ | ⟨a, z, b, m, rfl, ha, hb, rfl⟩ |
      ⟨a, z, b, rfl, ha, hb, hra, hrb⟩
  rotate_left 2
  · rcases rbh_black_inv ha hra with ⟨rfl, rfl⟩ | ⟨a1, z1, a2, m1, rfl, ha1, ha2, rfl⟩ <;>
    rcases rbh_black_inv hb hrb with ⟨rfl, -⟩ | ⟨b1, z2, b2, m2, rfl, hb1, hb2, e⟩
    all_goals (try simp only [Option.some.injEq] at *)
    all_goals subst_vars
    all_goals
      rcases rbh_inv h1 with ⟨rfl, -⟩ | ⟨c, u, d, m3, rfl, hc, hd, e1⟩ |
          ⟨c, u, d, rfl, hc, hd, hrc, hrd⟩ <;>
      rcases rbh_inv h2 with ⟨rfl, -⟩ | ⟨e, w, f, m4, rfl, he, hf, e2⟩ |
          ⟨e, w, f, rfl, he, hf, hre, hrf⟩
    all_goals (subst_vars; simp_all [balance, rbh])
  all_goals
    rcases rbh_inv h1 with ⟨rfl, -⟩ | ⟨c, u, d, m3, rfl, hc, hd, e1⟩ |
        ⟨c, u, d, rfl, hc, hd, hrc, hrd⟩ <;>
    rcases rbh_inv h2 with ⟨rfl, -⟩ | ⟨e, w, f, m4, rfl, he, hf, e2⟩ |
        ⟨e, w, f, rfl, he, hf, hre, hrf⟩
  all_goals (subst_vars; simp_all [balance, rbh])

theorem balance_nonB {c : Color} (hc : c ≠ B) (a b : Tree) (x : K) :
    balance c a x b = T c a x b := by
  cases c <;> simp_all [balance]

theorem rebalance_B (a b : Tree) (x : K) : Fixed.rebalance B a x b = balance B a x b := by
  simp [Fixed.rebalance]

theorem rebalance_R (a b : Tree) (x : K) : Fixed.rebalance R a x b = balance R a x b := by
  simp [Fixed.rebalance]


theorem redder_double {a : Tree} (h : Fixed.isDouble a = true) :
    isRed (Fixed.redderTree a) = false := by
  cases a with
  | E => simp [Fixed.isDouble] at h
  | EE => rfl
  | T c l x r => cases c <;> simp_all [Fixed.isDouble, Fixed.redderTree, Fixed.redder]

/-- `bubble` after the left child changed (it came out of `del` or `splitRightmost`). -/
theorem bubble_left {c : Color} {w : Bool} {a b : Tree} {x : K} {m : Nat}
    (hc : c = R ∨ c = B) (hb : rbh b = some m) (hred : c = R → w = false ∧ isRed b = false)
    (hd : DelInv w a m) :
    DelInv (c == R) (Fixed.bubble c a x b) (if c = B then m + 1 else m) := by
  rcases hd with ⟨ha, hw⟩ | ⟨hda, ha', hm⟩
  · simp only [Fixed.bubble, isDouble_of_rbh ha, isDouble_of_rbh hb, Bool.or_false,
      Bool.false_eq_true, ite_false]
    left
    rcases hc with rfl | rfl
    · obtain ⟨hw', hrb⟩ := hred rfl
      have hra : isRed a = false := by
        cases h : isRed a
        · rfl
        · simp_all
      simp [rbh, ha, hb, hra, hrb]
    · simp [rbh, ha, hb]
  · have hra' := redder_double hda
    simp only [Fixed.bubble, hda, Bool.true_or, ite_true]
    generalize Fixed.redderTree a = a' at ha' hra'
    rcases rbh_inv hb with ⟨rfl, rfl⟩ | ⟨b1, y, b2, m', rfl, hb1, hb2, rfl⟩ |
        ⟨b1, y, b2, rfl, hb1, hb2, hrb1, hrb2⟩
    · omega
    · simp only [Nat.add_sub_cancel] at ha'
      rcases hc with rfl | rfl
      · -- red parent, black sibling: balance B with a red right child
        left
        simp only [Fixed.blacker, Fixed.redderTree, Fixed.redder, rebalance_B]
        exact ⟨balance_red_right ha' hb1 hb2, fun _ => rfl⟩
      · -- black parent, black sibling
        simp only [Fixed.blacker, Fixed.redderTree, Fixed.redder]
        rcases rbh_black_inv ha' hra' with ⟨rfl, rfl⟩ | ⟨a1, z, a2, k, rfl, ha1, ha2, rfl⟩ <;>
        rcases rbh_inv hb1 with ⟨rfl, -⟩ | ⟨c1, u, d1, m3, rfl, hc1, hd1, e1⟩ |
            ⟨c1, u, d1, rfl, hc1, hd1, hrc1, hrd1⟩ <;>
        rcases rbh_inv hb2 with ⟨rfl, -⟩ | ⟨e, v, f, m4, rfl, he, hf, e2⟩ |
            ⟨e, v, f, rfl, he, hf, hre, hrf⟩
        all_goals (subst_vars; simp_all [Fixed.rebalance, balance, rbh, DelInv, Fixed.isDouble,
          Fixed.redderTree, Fixed.redder])
    · -- red sibling: only under a black parent
      rcases hc with rfl | rfl
      · simp at hred
      · simp only [Fixed.blacker, Fixed.redderTree, Fixed.redder]
        rcases rbh_black_inv hb1 hrb1 with ⟨rfl, rfl⟩ | ⟨b11, z, b12, k, rfl, hb11, hb12, rfl⟩
        · omega
        rcases rbh_black_inv hb2 hrb2 with ⟨rfl, h0⟩ | ⟨d1, v, d2, k', rfl, hd1, hd2, e⟩
        · omega
        simp only [Nat.add_sub_cancel] at ha'
        obtain rfl : k' = k := by omega
        have hbal := balance_red_right (x := y) (y := v) hb12 hd1 hd2
        rcases rbh_black_inv ha' hra' with ⟨rfl, rfl⟩ | ⟨a1, z', a2, k2, rfl, ha1, ha2, rfl⟩
        all_goals (simp_all [Fixed.rebalance, rbh, DelInv, Fixed.redderTree, Fixed.redder])


/-- `bubble` after the right child changed. -/
theorem bubble_right {c : Color} {w : Bool} {a b : Tree} {x : K} {m : Nat}
    (hc : c = R ∨ c = B) (hb : rbh b = some m) (hred : c = R → w = false ∧ isRed b = false)
    (hd : DelInv w a m) :
    DelInv (c == R) (Fixed.bubble c b x a) (if c = B then m + 1 else m) := by
  rcases hd with ⟨ha, hw⟩ | ⟨hda, ha', hm⟩
  · simp only [Fixed.bubble, isDouble_of_rbh ha, isDouble_of_rbh hb, Bool.or_false,
      Bool.false_eq_true, ite_false]
    left
    rcases hc with rfl | rfl
    · obtain ⟨hw', hrb⟩ := hred rfl
      have hra : isRed a = false := by
        cases h : isRed a
        · rfl
        · simp_all
      simp [rbh, ha, hb, hra, hrb]
    · simp [rbh, ha, hb]
  · have hra' := redder_double hda
    simp only [Fixed.bubble, hda, Bool.or_true, ite_true]
    generalize Fixed.redderTree a = a' at ha' hra'
    rcases rbh_inv hb with ⟨rfl, rfl⟩ | ⟨b1, y, b2, m', rfl, hb1, hb2, rfl⟩ |
        ⟨b1, y, b2, rfl, hb1, hb2, hrb1, hrb2⟩
    · omega
    · simp only [Nat.add_sub_cancel] at ha'
      rcases hc with rfl | rfl
      · left
        simp only [Fixed.blacker, Fixed.redderTree, Fixed.redder, rebalance_B]
        exact ⟨balance_red_left hb1 hb2 ha', fun _ => rfl⟩
      · simp only [Fixed.blacker, Fixed.redderTree, Fixed.redder]
        rcases rbh_black_inv ha' hra' with ⟨rfl, rfl⟩ | ⟨a1, z, a2, k, rfl, ha1, ha2, rfl⟩ <;>
        rcases rbh_inv hb1 with ⟨rfl, -⟩ | ⟨c1, u, d1, m3, rfl, hc1, hd1, e1⟩ |
            ⟨c1, u, d1, rfl, hc1, hd1, hrc1, hrd1⟩ <;>
        rcases rbh_inv hb2 with ⟨rfl, -⟩ | ⟨e, v, f, m4, rfl, he, hf, e2⟩ |
            ⟨e, v, f, rfl, he, hf, hre, hrf⟩
        all_goals (subst_vars; simp_all [Fixed.rebalance, balance, rbh, DelInv, Fixed.isDouble,
          Fixed.redderTree, Fixed.redder])
    · rcases hc with rfl | rfl
      · simp at hred
      · simp only [Fixed.blacker, Fixed.redderTree, Fixed.redder]
        rcases rbh_black_inv hb1 hrb1 with ⟨rfl, rfl⟩ | ⟨b11, z, b12, k, rfl, hb11, hb12, rfl⟩
        · omega
        rcases rbh_black_inv hb2 hrb2 with ⟨rfl, h0⟩ | ⟨d1, v, d2, k', rfl, hd1, hd2, e⟩
        · omega
        simp only [Nat.add_sub_cancel] at ha'
        obtain rfl : k' = k := by omega
        have hbal := balance_red_left (x := y) (y := z) hb11 hb12 hd1
        rcases rbh_black_inv ha' hra' with ⟨rfl, rfl⟩ | ⟨a1, z', a2, k2, rfl, ha1, ha2, rfl⟩
        all_goals (simp_all [Fixed.rebalance, rbh, DelInv, Fixed.redderTree, Fixed.redder])


/-! ## `removeRoot` and `splitRightmost` -/

theorem removeRoot_two (c ca cb : Color) (a1 a2 b1 b2 : Tree) (ka x kb : K) :
    Fixed.removeRoot (T c (T ca a1 ka a2) x (T cb b1 kb b2)) =
      Fixed.bubble c (Fixed.splitRightmost (T ca a1 ka a2)).2
        (Fixed.splitRightmost (T ca a1 ka a2)).1 (T cb b1 kb b2) := by
  rw [Fixed.removeRoot]

theorem splitRightmost_E (c : Color) (a : Tree) (y : K) :
    Fixed.splitRightmost (T c a y E) = (y, Fixed.removeRoot (T c a y E)) := by
  rw [Fixed.splitRightmost]

theorem splitRightmost_T (c c' : Color) (a b1 b2 : Tree) (y k : K) :
    Fixed.splitRightmost (T c a y (T c' b1 k b2)) =
      ((Fixed.splitRightmost (T c' b1 k b2)).1,
        Fixed.bubble c a y (Fixed.splitRightmost (T c' b1 k b2)).2) := by
  rw [Fixed.splitRightmost]; intro h; cases h


theorem removeRoot_rightE {c : Color} {a : Tree} {y : K} {n : Nat}
    (h : rbh (T c a y E) = some n) :
    DelInv (isRed (T c a y E)) (Fixed.removeRoot (T c a y E)) n := by
  rcases rbh_inv h with ⟨⟨⟩, -⟩ | ⟨a', y', b', m, he, ha, hb, rfl⟩ | ⟨a', y', b', he, ha, hb, hra, hrb⟩
  · simp only [T.injEq] at he
    obtain ⟨rfl, rfl, rfl, rfl⟩ := he
    simp [rbh] at hb; subst hb
    rcases rbh_inv ha with ⟨rfl, -⟩ | ⟨a1, z, a2, k, rfl, -, -, h0⟩ |
        ⟨a1, z, a2, rfl, ha1, ha2, hra1, hra2⟩
    · simp [Fixed.removeRoot, DelInv, Fixed.isDouble, Fixed.redderTree, rbh]
    · omega
    · rcases rbh_black_inv ha1 hra1 with ⟨rfl, -⟩ | ⟨_, _, _, _, rfl, -, -, h0⟩
      · rcases rbh_black_inv ha2 hra2 with ⟨rfl, -⟩ | ⟨_, _, _, _, rfl, -, -, h0⟩
        · simp [Fixed.removeRoot, DelInv, rbh]
        · omega
      · omega
  · simp only [T.injEq] at he
    obtain ⟨rfl, rfl, rfl, rfl⟩ := he
    simp [rbh] at hb; subst hb
    rcases rbh_black_inv ha hra with ⟨rfl, -⟩ | ⟨_, _, _, _, rfl, -, -, h0⟩
    · simp [Fixed.removeRoot, DelInv, rbh]
    · omega

theorem isRed_T {c : Color} (hc : c = R ∨ c = B) (a b : Tree) (x : K) :
    isRed (T c a x b) = (c == R) := by
  rcases hc with rfl | rfl <;> rfl

theorem rbh_T_inv {c : Color} {a b : Tree} {x : K} {n : Nat} (h : rbh (T c a x b) = some n) :
    ∃ m, (c = R ∨ c = B) ∧ rbh a = some m ∧ rbh b = some m ∧
      (c = R → isRed a = false ∧ isRed b = false) ∧ n = (if c = B then m + 1 else m) := by
  rcases rbh_inv h with ⟨⟨⟩, -⟩ | ⟨a', y', b', m, he, ha, hb, rfl⟩ | ⟨a', y', b', he, ha, hb, hra, hrb⟩
  · simp only [T.injEq] at he
    obtain ⟨rfl, rfl, rfl, rfl⟩ := he
    exact ⟨m, Or.inr rfl, ha, hb, by simp, by simp⟩
  · simp only [T.injEq] at he
    obtain ⟨rfl, rfl, rfl, rfl⟩ := he
    exact ⟨n, Or.inl rfl, ha, hb, fun _ => ⟨hra, hrb⟩, by simp⟩

theorem splitRightmost_spec :
    ∀ (t : Tree) (n : Nat), rbh t = some n → t ≠ E →
      DelInv (isRed t) (Fixed.splitRightmost t).2 n
  | E, _, _, h => absurd rfl h
  | EE, _, h, _ => by simp [rbh] at h
  | T c a y E, n, h, _ => by
    rw [splitRightmost_E]; exact removeRoot_rightE h
  | T c a y EE, n, h, _ => by
    obtain ⟨m, -, -, hb, -⟩ := rbh_T_inv h; simp [rbh] at hb
  | T c a y (T c' b1 k b2), n, h, _ => by
    obtain ⟨m, hc, ha, hb, hred, rfl⟩ := rbh_T_inv h
    rw [splitRightmost_T, isRed_T hc]
    have ih := splitRightmost_spec (T c' b1 k b2) m hb (by simp)
    exact bubble_right hc ha (fun hR => ⟨(hred hR).2, (hred hR).1⟩) ih

theorem removeRoot_spec {c : Color} {a b : Tree} {x : K} {n : Nat}
    (h : rbh (T c a x b) = some n) :
    DelInv (isRed (T c a x b)) (Fixed.removeRoot (T c a x b)) n := by
  obtain ⟨m, hc, ha, hb, hred, rfl⟩ := rbh_T_inv h
  cases a with
  | EE => simp [rbh] at ha
  | E =>
    cases b with
    | EE => simp [rbh] at hb
    | E => exact removeRoot_rightE h
    | T cb b1 kb b2 =>
      simp [rbh] at ha; subst ha
      rcases rbh_inv hb with ⟨⟨⟩, -⟩ | ⟨_, _, _, _, he, -, -, h0⟩ | ⟨b1', y', b2', he, hb1, hb2, hrb1, hrb2⟩
      · omega
      · simp only [T.injEq] at he
        obtain ⟨rfl, rfl, rfl, rfl⟩ := he
        rcases hc with rfl | rfl
        · simp at hred
        rcases rbh_black_inv hb1 hrb1 with ⟨rfl, -⟩ | ⟨_, _, _, _, rfl, -, -, h0⟩
        · rcases rbh_black_inv hb2 hrb2 with ⟨rfl, -⟩ | ⟨_, _, _, _, rfl, -, -, h0⟩
          · simp [Fixed.removeRoot, DelInv, rbh]
          · omega
        · omega
  | T ca a1 ka a2 =>
    cases b with
    | EE => simp [rbh] at hb
    | E => exact removeRoot_rightE h
    | T cb b1 kb b2 =>
      rw [removeRoot_two, isRed_T hc]
      have hs := splitRightmost_spec (T ca a1 ka a2) m ha (by simp)
      exact bubble_left hc hb (fun hR => ⟨by rw [(hred hR).1] at hs; exact (hred hR).1, (hred hR).2⟩) hs


/-! ## `del`: the color invariant -/

theorem del_color (k : Nat) :
    ∀ (t : Tree) (n : Nat), rbh t = some n → DelInv (isRed t) (Fixed.del k t) n
  | E, n, h => by
    simp [rbh] at h; subst h
    left; simp [Fixed.del, rbh]
  | EE, _, h => by simp [rbh] at h
  | T c a (k2, v2) b, n, h => by
    obtain ⟨m, hc, ha, hb, hred, rfl⟩ := rbh_T_inv h
    simp only [Fixed.del]
    by_cases hk : k = k2
    · simp only [hk, ite_true]; exact removeRoot_spec h
    · simp only [hk, ite_false]
      rw [isRed_T hc]
      by_cases hlt : k < k2
      · simp only [hlt, ite_true]
        have ih := del_color k a m ha
        exact bubble_left hc hb
          (fun hR => ⟨by rw [(hred hR).1] at ih; exact (hred hR).1, (hred hR).2⟩) ih
      · simp only [hlt, ite_false]
        have ih := del_color k b m hb
        exact bubble_right hc ha
          (fun hR => ⟨by rw [(hred hR).2] at ih; exact (hred hR).2, (hred hR).1⟩) ih

/-! ## Keys -/

theorem keys_T (c : Color) (a b : Tree) (x : K) : keys (T c a x b) = keys a ++ x.1 :: keys b := by
  obtain ⟨k, v⟩ := x; rfl

theorem keys_balance (c : Color) (a b : Tree) (x : K) :
    keys (balance c a x b) = keys a ++ x.1 :: keys b := by
  unfold balance
  split <;> simp_all [keys_T]

theorem keys_redderTree (t : Tree) : keys (Fixed.redderTree t) = keys t := by
  cases t with
  | E => rfl
  | EE => rfl
  | T c a x b => simp [Fixed.redderTree, keys_T]

theorem keys_rebalance (c : Color) (a b : Tree) (x : K) :
    keys (Fixed.rebalance c a x b) = keys a ++ x.1 :: keys b := by
  unfold Fixed.rebalance
  split <;> simp_all [keys_T, keys_balance, keys_redderTree]

theorem keys_bubble (c : Color) (a b : Tree) (x : K) :
    keys (Fixed.bubble c a x b) = keys a ++ x.1 :: keys b := by
  unfold Fixed.bubble
  split <;> simp [keys_T, keys_rebalance, keys_redderTree]


theorem keys_removeRoot_rightE {c : Color} {a : Tree} {y : K} {n : Nat}
    (h : rbh (T c a y E) = some n) : keys (Fixed.removeRoot (T c a y E)) = keys a := by
  obtain ⟨m, hc, ha, hb, hred, -⟩ := rbh_T_inv h
  simp [rbh] at hb; subst hb
  rcases rbh_inv ha with ⟨rfl, -⟩ | ⟨a1, z, a2, k, rfl, -, -, h0⟩ |
      ⟨a1, z, a2, rfl, ha1, ha2, hra1, hra2⟩
  · rcases hc with rfl | rfl <;> simp [Fixed.removeRoot, keys]
  · omega
  · rcases hc with rfl | rfl
    · simp at hred
    rcases rbh_black_inv ha1 hra1 with ⟨rfl, -⟩ | ⟨_, _, _, _, rfl, -, -, h0⟩
    · rcases rbh_black_inv ha2 hra2 with ⟨rfl, -⟩ | ⟨_, _, _, _, rfl, -, -, h0⟩
      · simp [Fixed.removeRoot, keys_T, keys]
      · omega
    · omega

theorem keys_splitRightmost :
    ∀ (t : Tree) (n : Nat), rbh t = some n → t ≠ E →
      keys t = keys (Fixed.splitRightmost t).2 ++ [(Fixed.splitRightmost t).1.1]
  | E, _, _, h => absurd rfl h
  | EE, _, h, _ => by simp [rbh] at h
  | T c a y E, n, h, _ => by
    rw [splitRightmost_E]; simp [keys_removeRoot_rightE h, keys]
  | T c a y EE, n, h, _ => by
    obtain ⟨m, -, -, hb, -⟩ := rbh_T_inv h; simp [rbh] at hb
  | T c a y (T c' b1 k b2), n, h, _ => by
    obtain ⟨m, hc, ha, hb, hred, rfl⟩ := rbh_T_inv h
    rw [splitRightmost_T]
    have ih := keys_splitRightmost (T c' b1 k b2) m hb (by simp)
    rw [keys_T c a (T c' b1 k b2), ih]
    simp [keys_bubble]

theorem keys_removeRoot {c : Color} {a b : Tree} {x : K} {n : Nat}
    (h : rbh (T c a x b) = some n) :
    keys (Fixed.removeRoot (T c a x b)) = keys a ++ keys b := by
  obtain ⟨m, hc, ha, hb, hred, rfl⟩ := rbh_T_inv h
  cases a with
  | EE => simp [rbh] at ha
  | E =>
    cases b with
    | EE => simp [rbh] at hb
    | E => rw [keys_removeRoot_rightE h]; simp [keys]
    | T cb b1 kb b2 =>
      simp [rbh] at ha; subst ha
      rcases rbh_inv hb with ⟨⟨⟩, -⟩ | ⟨_, _, _, _, he, -, -, h0⟩ | ⟨b1', y', b2', he, hb1, hb2, hrb1, hrb2⟩
      · omega
      · simp only [T.injEq] at he
        obtain ⟨rfl, rfl, rfl, rfl⟩ := he
        rcases hc with rfl | rfl
        · simp at hred
        rcases rbh_black_inv hb1 hrb1 with ⟨rfl, -⟩ | ⟨_, _, _, _, rfl, -, -, h0⟩
        · rcases rbh_black_inv hb2 hrb2 with ⟨rfl, -⟩ | ⟨_, _, _, _, rfl, -, -, h0⟩
          · simp [Fixed.removeRoot, keys_T, keys]
          · omega
        · omega
  | T ca a1 ka a2 =>
    cases b with
    | EE => simp [rbh] at hb
    | E => rw [keys_removeRoot_rightE h]; simp [keys]
    | T cb b1 kb b2 =>
      rw [removeRoot_two, keys_bubble,
        keys_splitRightmost (T ca a1 ka a2) m ha (by simp)]
      simp

theorem keys_del (k : Nat) :
    ∀ (t : Tree) (n : Nat), rbh t = some n → (keys (Fixed.del k t)).Sublist (keys t)
  | E, _, _ => by simp [Fixed.del, keys]
  | EE, _, h => by simp [rbh] at h
  | T c a (k2, v2) b, n, h => by
    obtain ⟨m, hc, ha, hb, hred, rfl⟩ := rbh_T_inv h
    simp only [Fixed.del]
    by_cases hk : k = k2
    · simp only [hk, ite_true]
      rw [keys_removeRoot h, keys_T]
      exact List.Sublist.append_left (List.sublist_cons_self _ _) _
    · simp only [hk, ite_false]
      by_cases hlt : k < k2
      · simp only [hlt, ite_true, keys_bubble, keys_T]
        exact (keys_del k a m ha).append_right _
      · simp only [hlt, ite_false, keys_bubble, keys_T]
        exact List.Sublist.append_left ((keys_del k b m hb).cons_cons _) _


/-! ## Bridge: `blackHeight` = `rbh` + sorted keys within the bounds -/

def lob : Option Nat → Nat → Bool
  | none, _ => true
  | some l, x => decide (l < x)

def hib : Option Nat → Nat → Bool
  | none, _ => true
  | some h, x => decide (x < h)

theorem sorted_split (L R : List Nat) (x : Nat) (lo hi : Option Nat) :
    ((L.Pairwise (· < ·) ∧ ∀ y ∈ L, lob lo y = true ∧ hib (some x) y = true) ∧
      lob lo x = true ∧ hib hi x = true ∧
      (R.Pairwise (· < ·) ∧ ∀ y ∈ R, lob (some x) y = true ∧ hib hi y = true)) ↔
    ((L ++ x :: R).Pairwise (· < ·) ∧ ∀ y ∈ L ++ x :: R, lob lo y = true ∧ hib hi y = true) := by
  cases lo <;> cases hi <;> simp [lob, hib, List.pairwise_append, List.pairwise_cons] <;> grind

theorem blackHeight_T (lo hi : Option Nat) (c : Color) (l r : Tree) (x v n : Nat) :
    blackHeight lo hi (T c l (x, v) r) = some n ↔
      (((c == R || c == B) && (c == B || !(isRed l || isRed r))) = true ∧
        lob lo x = true ∧ hib hi x = true) ∧
      ∃ m, blackHeight lo (some x) l = some m ∧ blackHeight (some x) hi r = some m ∧
        n = (if c = B then m + 1 else m) := by
  simp only [blackHeight]
  cases hl : blackHeight lo (some x) l <;> cases hr : blackHeight (some x) hi r <;>
    cases lo <;> cases hi <;> simp [lob, hib] <;> grind

theorem rbh_T_iff (c : Color) (l r : Tree) (x : K) (n : Nat) :
    rbh (T c l x r) = some n ↔
      ((c == R || c == B) && (c == B || !(isRed l || isRed r))) = true ∧
      ∃ m, rbh l = some m ∧ rbh r = some m ∧ n = (if c = B then m + 1 else m) := by
  simp only [rbh]
  cases hl : rbh l <;> cases hr : rbh r <;> simp <;> grind

theorem bridge : ∀ (t : Tree) (lo hi : Option Nat) (n : Nat),
    blackHeight lo hi t = some n ↔
      (rbh t = some n ∧ (keys t).Pairwise (· < ·) ∧
        ∀ y ∈ keys t, lob lo y = true ∧ hib hi y = true)
  | E, lo, hi, n => by simp [blackHeight, rbh, keys]
  | EE, lo, hi, n => by simp [blackHeight, rbh]
  | T c l (x, v) r, lo, hi, n => by
    rw [blackHeight_T, rbh_T_iff, keys_T, ← sorted_split]
    simp only [bridge l, bridge r]
    constructor
    · rintro ⟨⟨hc, hlo, hhi⟩, m, ⟨hl, pl, bl⟩, ⟨hr, pr, br⟩, rfl⟩
      exact ⟨⟨hc, m, hl, hr, rfl⟩, ⟨pl, bl⟩, hlo, hhi, ⟨pr, br⟩⟩
    · rintro ⟨⟨hc, m, hl, hr, rfl⟩, ⟨pl, bl⟩, hlo, hhi, ⟨pr, br⟩⟩
      exact ⟨⟨hc, hlo, hhi⟩, m, ⟨hl, pl, bl⟩, ⟨hr, pr, br⟩, rfl⟩

end RB

/-! ## The theorem (statement unchanged from phase 1) -/

theorem fixed_remove_valid (k : Nat) (t : Tree) (h : valid t = true) :
    valid (Fixed.remove k t) = true := by
  simp only [valid, Bool.and_eq_true, Bool.not_eq_true'] at h
  obtain ⟨_, hbh⟩ := h
  obtain ⟨n, hn⟩ := Option.isSome_iff_exists.mp hbh
  obtain ⟨hr, hsorted, -⟩ := (bridge t none none n).mp hn
  have hd := del_color k t n hr
  have hk := keys_del k t n hr
  simp only [Fixed.remove]
  split
  · rename_i c a x b heq
    rw [heq] at hd hk
    -- the recolored root: some black height, and the same keys
    have hrb : ∃ m, rbh (T B a x b) = some m := by
      rcases hd with ⟨hd, -⟩ | ⟨hdb, hd, -⟩
      · obtain ⟨m, -, ha, hb, -⟩ := rbh_T_inv hd
        exact ⟨_, rbh_T_B ha hb⟩
      · cases c <;> simp [Fixed.isDouble] at hdb
        simp only [Fixed.redderTree, Fixed.redder] at hd
        exact ⟨_, hd⟩
    obtain ⟨m, hm⟩ := hrb
    have hs : (keys (T B a x b)).Pairwise (· < ·) := by
      rw [keys_T] at hk ⊢; exact hsorted.sublist hk
    have := (bridge (T B a x b) none none m).mpr ⟨hm, hs, fun _ _ => ⟨rfl, rfl⟩⟩
    simp [valid, this]
  · decide
  · decide

#print axioms fixed_remove_valid
