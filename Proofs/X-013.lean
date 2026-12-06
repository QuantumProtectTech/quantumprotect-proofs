import Lab.Spec
open Lab
namespace Proofs.X013
theorem main : ∀ {α : Type} (N : α → α → α) (h : Nat) (leaf : Nat → α) (i : Nat) (x : α) (path : List α),
  i < 2 ^ h → path.length = h → climb N x i path = merkleRoot N h leaf → x ≠ leaf i →
  ∃ a b c e, (a, b) ≠ (c, e) ∧ N a b = N c e := by
  sorry
end Proofs.X013
