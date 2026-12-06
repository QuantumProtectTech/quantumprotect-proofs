import Lab.Spec
open Lab
namespace Proofs.X001
theorem main : ∀ {α : Type} [DecidableEq α] (H : α → α) (sk : LamportKey α) (m : List Bool),
  sk.zero.length = m.length → sk.one.length = m.length →
  lamportVerify H (sk.pub H) m (lamportSign sk m) = true := by
  sorry
end Proofs.X001
