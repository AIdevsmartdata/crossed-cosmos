/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Taux
import B2QuadLim

/-! The two finite matrix inputs and the trace criterion. -/
noncomputable section
namespace YM.OSGap.Quad
open B2Matrix
open scoped ComplexOrder

def DiagonalTrace : Prop :=
  ∀ {n : ℕ} {T : Matrix (Fin n) (Fin n) ℂ} (h : T.IsHermitian) (M : ℕ),
    B2Matrix.Z T M = ∑ i, h.eigenvalues i ^ M

def DiagonalBound : Prop :=
  ∀ {n : ℕ} {T X : Matrix (Fin n) (Fin n) ℂ} {M w s : ℕ} {q ε : ℝ}
    (hT : T.IsHermitian) (i0 : Fin n), 0 < hT.eigenvalues i0 →
    (∀ i, 0 ≤ hT.eigenvalues i) → 0 < B2Matrix.Z T M →
    (∀ i, i ≠ i0 → (hT.eigenvalues i / hT.eigenvalues i0)^s ≤ q) →
    1 - (hT.eigenvalues i0)^M / B2Matrix.Z T M ≤ ε →
    0 ≤ q → 0 ≤ ε → 4*w + 2*s ≤ M →
    0 ≤ B2Matrix.C T X M w s ∧ 0 ≤ B2Matrix.K T X M w s ∧
    B2Matrix.C T X M w s ≤ (q+2*ε)*B2Matrix.C T X M w 0 +
      Real.sqrt (ε*B2Matrix.K T X M w s) + 2*‖B2Matrix.mean T X M w‖^2

theorem bornes_of_diagonal (ht : DiagonalTrace) (hb : DiagonalBound)
    {D L t w : ℕ} {m : ℝ} (hD : 0 < D) (hL : 0 < L) (hm : 0 ≤ m)
    (hw : 4*w+2*(t*D) ≤ L*D) :
    Bornes (L*D) w (t*D) (Real.exp (-m*t)) (Real.exp (-m*L)) := by
  intro n T X hT hZ htr
  have H := hT.isHermitian
  have hr : ∀ i, 0 ≤ H.eigenvalues i := fun i => hT.eigenvalues_nonneg i
  have hs : 0 < ∑ i, H.eigenvalues i ^ (L * D) := by
    rw [← ht H (L * D)]
    exact hZ
  obtain ⟨i0, hmax, hi⟩ :=
    YM.Thermal.exists_max_of_pos H.eigenvalues (Nat.mul_pos hL hD) hs hr
  rw [ht H (L * D), ht H (2 * (L * D))] at htr
  obtain ⟨hq, hε⟩ := YM.Thermal.rates_of_max (t:=t) H.eigenvalues i0
    (Nat.mul_comm L D) hL hm hr hmax hi htr
  rw [Nat.mul_comm D t] at hq
  rw [← ht H (L * D)] at hε
  exact (hb (X:=X) H i0 hi hr hZ hq hε (Real.exp_pos _).le (by positivity) hw).2.2

#print axioms bornes_of_diagonal
end YM.OSGap.Quad

