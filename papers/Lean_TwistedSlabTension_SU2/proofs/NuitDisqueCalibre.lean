import NuitGazFamille
import GasRadius
import YM.Copies.Pente

/-!
Physical calibration of one sheet at every refinement, including
the starting cutoff. The fine coupling differs from the affine
running value by at most log(D)/1296.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

open Filter MeasureTheory YM YM.Lattice YM.Wilson YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {s : Sheet G81} {D : Rolls s} {θ : Protection D} {M C B : ℝ} {k m : ℕ}
    {read : Reading}

lemma slope81_exact : G81.slopeConstant = 81 * (11 / (3*Real.pi^2)) := by
  have he := slope_groupe Om
  rw [show Fintype.card Om = 81 by rw [Fintype.card_prod,ZMod.card]] at he
  simpa only [Nat.cast_ofNat] using he

theorem calibre (r : Run) (h : family81 θ M C k m read B r) (j : ℕ) :
    B ≤ r.β j ∧
    |r.β j - (B + 11 / (3*Real.pi^2) * Real.log (r.D j : ℝ))| ≤
      Real.log (r.D j : ℝ) / 1296 := by
  obtain ⟨b,i,H,E,pf,rfl⟩ := h
  obtain ⟨_,_,_,_,_,hw,_,_⟩ := pf
  have he := topGap H hw.selected j 0 j le_rfl
  change |H.β j 0 j - (H.levels.clock.bar + G81.slopeConstant*H.S.scale j)| ≤
    (2*H.S.scale j - H.S.scale j)/16 at he
  rw [hw.bar,slope81_exact] at he
  have hs : H.S.scale j = Real.log ((H.S.denominator j).val : ℝ) := by
    simp only [Schedule.scale,Schedule.a,inv_inv]
  have hz : 0 ≤ H.S.scale j := hs.trans_ge
    (Real.log_nonneg (by exact_mod_cast (H.S.denominator j).property))
  have hk : (1:ℝ)/1296 ≤ 11 / (3*Real.pi^2) := by
    have hp := Real.pi_pos
    rw [le_div_iff₀ (by positivity)]
    nlinarith only [Real.pi_lt_four,hp]
  obtain ⟨hl,hu⟩ := abs_le.mp he
  change B ≤ H.β j 0 j / 81 ∧
    |H.β j 0 j / 81 - (B + 11 / (3*Real.pi^2) * Real.log ((H.S.denominator j).val : ℝ))| ≤
      Real.log ((H.S.denominator j).val : ℝ) / 1296
  rw [← hs]
  refine ⟨?_,abs_le.mpr ⟨?_,?_⟩⟩
  · linarith only [hl,mul_le_mul_of_nonneg_right hk hz]
  · linarith only [hl]
  · linarith only [hu]

theorem calibre_zero (r : Run) (h : family81 θ M C k m read B r) :
    r.D 0 = 1 ∧ r.β 0 = B := by
  have he : r.D 0 = 1 := by
    obtain ⟨_,_,_,_,_,rfl⟩ := h
    rfl
  refine ⟨he,?_⟩
  have hh := (calibre r h 0).2
  simpa [he,sub_eq_zero] using hh

#print axioms calibre
#print axioms calibre_zero
end TwistedSlab
