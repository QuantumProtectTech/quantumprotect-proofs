import Lab.Spec
open Lab
namespace Proofs.X007
theorem main : ∀ (w len2 : Nat) (d d' : List Nat), 2 ≤ w → d'.length = d.length →
  (∀ x ∈ d, x < w) → (∀ x ∈ d', x < w) → d.length * (w - 1) < w ^ len2 → d' ≠ d →
  ∃ i : Nat, ∃ a a', (wotsDigits w len2 d)[i]? = some a ∧ (wotsDigits w len2 d')[i]? = some a' ∧ a' < a := by
  sorry
end Proofs.X007
