import Lab.Spec
open Lab
namespace Proofs.X010
theorem main : ∀ {α : Type} (N : α → α → α) (h : Nat) (leaf leaf' : Nat → α),
  (∀ j, j < 2 ^ h → leaf j = leaf' j) → merkleRoot N h leaf = merkleRoot N h leaf' := by
  sorry
end Proofs.X010
