import Lab.Spec
open Lab
namespace Proofs.X005
theorem main : ∀ (w k n : Nat), 2 ≤ w → n < w ^ k →
  fromBaseW w (toBaseW w k n) = n ∧ (toBaseW w k n).length = k ∧ ∀ x ∈ toBaseW w k n, x < w := by
  sorry
end Proofs.X005
