import Lab.Spec
open Lab
namespace Proofs.X018
theorem main : ∀ {α : Type} [DecidableEq α] (P : XmssParams α) (sk : Nat → List α) (ds : List (List Nat))
  (d' : List Nat) (sig' : XmssSig α),
  2 ≤ P.w → (∀ x ∈ d', x < P.w) → (∀ d ∈ ds, d.length = d'.length ∧ ∀ x ∈ d, x < P.w) →
  d'.length * (P.w - 1) < P.w ^ P.len2 → (∀ j, (sk j).length = d'.length + P.len2) →
  P.verify (P.root sk) d' sig' = true → d' ∉ ds →
  (∃ a b c e, (a, b) ≠ (c, e) ∧ P.N a b = P.N c e) ∨
  (∃ u v : List α, u ≠ v ∧ P.L u = P.L v) ∨
  (∃ x y, x ≠ y ∧ P.H x = P.H y) ∨
  sig'.idx ∉ (P.run sk 0 ds).map (fun p => p.2.idx) ∨
  ∃ d sig, (d, sig) ∈ P.run sk 0 ds ∧ sig.idx = sig'.idx ∧
    ∃ (i a a' : Nat) (s s' : α), (wotsDigits P.w P.len2 d)[i]? = some a ∧
      (wotsDigits P.w P.len2 d')[i]? = some a' ∧ a' < a ∧
      sig.wots[i]? = some s ∧ sig'.wots[i]? = some s' ∧ chain P.H (a - a') s' = s := by
  sorry
end Proofs.X018
