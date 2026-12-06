import Lab.Spec
open Lab
namespace Proofs.X014
theorem main : ∀ {α : Type} [DecidableEq α] (P : XmssParams α) (sk : Nat → List α) (st st' : Nat)
  (d : List Nat) (sig : XmssSig α),
  2 ≤ P.w → (∀ x ∈ d, x < P.w) → (∀ j, (sk j).length = d.length + P.len2) →
  P.sign sk st d = some (st', sig) → P.verify (P.root sk) d sig = true := by
  sorry
end Proofs.X014
