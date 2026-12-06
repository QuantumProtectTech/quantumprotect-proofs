import Lab.Spec
open Lab
namespace Proofs.X017
theorem main : ∀ {α : Type} (P : XmssParams α) (sk : Nat → List α) (st : Nat) (ds : List (List Nat)),
  (P.run sk st ds).length ≤ 2 ^ P.h := by
  sorry
end Proofs.X017
