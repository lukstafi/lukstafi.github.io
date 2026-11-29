/- Probe 1(c), phase 2: the decomposed invariants, shared by the tests and the proofs. -/
import RedBlack
open RB RB.Tree RB.Color

namespace RB

/-- Black height ignoring keys: `blackHeight` without the bounds. -/
def rbh : Tree → Option Nat
  | E => some 0
  | EE => none
  | T c l _ r =>
    if (c == R || c == B) && (c == B || !(isRed l || isRed r)) then
      match rbh l, rbh r with
      | some a, some b => if a = b then some (if c = B then a + 1 else a) else none
      | _, _ => none
    else none

/-- In-order keys. -/
def keys : Tree → List Nat
  | E | EE => []
  | T _ l (k, _) r => keys l ++ k :: keys r

/-- The color invariant of `del`, without keys: the result is a valid tree of the
    same black height whose root is red only if the input root was, or it is
    double black and becomes valid of height one less when made lighter. -/
def DelInv (wasRed : Bool) (r : Tree) (n : Nat) : Prop :=
  (rbh r = some n ∧ (isRed r = true → wasRed = true)) ∨
  (Fixed.isDouble r = true ∧ rbh (Fixed.redderTree r) = some (n - 1) ∧ 1 ≤ n)

instance (w : Bool) (r : Tree) (n : Nat) : Decidable (DelInv w r n) := by
  unfold DelInv; infer_instance

end RB
