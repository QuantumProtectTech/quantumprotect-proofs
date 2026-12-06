import Lab.Spec
open Lab
namespace Proofs.X009
theorem main : ∀ {α : Type} (H : α → α) (w len2 : Nat) (sk : List α) (d d' : List Nat) (sig' : List α),
  2 ≤ w → (∀ x ∈ d, x < w) → (∀ x ∈ d', x < w) → d'.length = d.length →
  d.length * (w - 1) < w ^ len2 → sk.length = d.length + len2 →
  wotsRecover H w len2 d' sig' = wotsPub H w sk → d' ≠ d →
  (∃ x y, x ≠ y ∧ H x = H y) ∨
  ∃ (i a a' : Nat) (s s' : α), (wotsDigits w len2 d)[i]? = some a ∧ (wotsDigits w len2 d')[i]? = some a' ∧
    a' < a ∧ (wotsSign H w len2 sk d)[i]? = some s ∧ sig'[i]? = some s' ∧ chain H (a - a') s' = s := by
  sorry
end Proofs.X009
