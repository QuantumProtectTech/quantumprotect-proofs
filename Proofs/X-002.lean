import Lab.Spec
open Lab
namespace Proofs.X002
theorem main : ∀ {α : Type} [DecidableEq α] (H : α → α) (pk : LamportKey α) (m : List Bool) (sig : List α),
  lamportVerify H pk m sig = true → sig.length = m.length := by
  sorry
end Proofs.X002
