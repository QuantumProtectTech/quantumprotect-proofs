import Lab.Spec
open Lab
namespace Proofs.X012
theorem main : ∀ {α : Type} (N : α → α → α) (h : Nat) (leaf : Nat → α) (i : Nat), (authPath N h leaf i).length = h := by
  sorry
end Proofs.X012
