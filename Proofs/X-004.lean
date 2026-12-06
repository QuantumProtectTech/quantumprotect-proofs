import Lab.Spec
open Lab
namespace Proofs.X004
theorem main : ∀ {α : Type} (H : α → α) (i j : Nat) (x : α), chain H i (chain H j x) = chain H (i + j) x := by
  sorry
end Proofs.X004
