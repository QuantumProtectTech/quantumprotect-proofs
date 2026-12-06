import Lab.Spec
open Lab
namespace Proofs.X016
theorem main : ∀ {α : Type} (P : XmssParams α) (sk : Nat → List α) (ds : List (List Nat)),
  ((P.run sk 0 ds).map (fun p => p.2.idx)).Nodup := by
  sorry
end Proofs.X016
