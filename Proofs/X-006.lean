import Lab.Spec
open Lab
namespace Proofs.X006
theorem main : ∀ (w : Nat) (d : List Nat), (∀ x ∈ d, x < w) → checksum w d ≤ d.length * (w - 1) := by
  sorry
end Proofs.X006
