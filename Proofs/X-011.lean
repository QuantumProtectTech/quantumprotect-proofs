import Lab.Spec
open Lab
namespace Proofs.X011
theorem main : ∀ {α : Type} (N : α → α → α) (h : Nat) (leaf : Nat → α) (i : Nat),
  i < 2 ^ h → climb N (leaf i) i (authPath N h leaf i) = merkleRoot N h leaf := by
  sorry
end Proofs.X011
