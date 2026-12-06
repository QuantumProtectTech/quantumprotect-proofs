import Lab.Spec
open Lab
namespace Proofs.X003
theorem main : ∀ {α : Type} [DecidableEq α] (H : α → α) (sk : LamportKey α) (m m' : List Bool) (sig' : List α),
  sk.zero.length = m.length → sk.one.length = m.length →
  lamportVerify H (sk.pub H) m' sig' = true → m' ≠ m →
  ∃ (i : Nat) (b : Bool) (s' : α), m[i]? = some (!b) ∧ m'[i]? = some b ∧ sig'[i]? = some s' ∧
    some (H s') = (if b then (sk.pub H).one else (sk.pub H).zero)[i]? := by
  sorry
end Proofs.X003
