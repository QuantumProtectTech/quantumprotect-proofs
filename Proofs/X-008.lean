import Lab.Spec
open Lab
namespace Proofs.X008
theorem main : ∀ {α : Type} [DecidableEq α] (H : α → α) (w len2 : Nat) (sk : List α) (d : List Nat),
  2 ≤ w → (∀ x ∈ d, x < w) → sk.length = d.length + len2 →
  wotsVerify H w len2 (wotsPub H w sk) d (wotsSign H w len2 sk d) = true := by
  sorry
end Proofs.X008
