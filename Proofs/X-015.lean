import Lab.Spec
open Lab
namespace Proofs.X015
theorem main : ∀ {α : Type} (P : XmssParams α) (sk : Nat → List α) (st st' : Nat) (d : List Nat) (sig : XmssSig α),
  P.sign sk st d = some (st', sig) → st' = st + 1 ∧ sig.idx = st := by
  sorry
end Proofs.X015
