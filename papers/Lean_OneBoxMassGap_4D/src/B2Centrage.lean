/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Localite
import B2Fini
import B2Transport

/-! The centering is the mean in the same periodic box. -/
set_option autoImplicit false
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open Slice Lattice Wilson Cells
open scoped NNReal Topology InnerProductSpace ContDiff Matrix.Norms.Frobenius
variable {G : Gauge}

lemma stem0_mean (C : Family G) (Q : ProbeT C.book) (j p : ℕ) :
    Wilson.moment (C.beta j p) (stem0 C Q j p) = 0 := by
  have hc : Continuous (Banks.stem C Q j p) :=
    continuous_finsetSum _ (fun r _ => Banks.elementary C Q r)
  unfold stem0 Wilson.moment
  rw [integral_sub (continuous_integrable _ hc) (integrable_const _)]
  simp

private lemma centered_form {l : Side} (K : Cut l) (β : ℝ)
    (Q V : Config G l → ℂ) (hQ : Continuous Q) (hV : Continuous V)
    (hz : moment β V = moment β Q) :
    (form β K (fun U => V U - moment β Q) (fun U => Q U - moment β Q)).re =
      cov (form β K V Q) (moment β Q) := by
  let z := moment β Q
  let μ := law G l β
  let H := fun U => star (Q (K.pullC G U))
  have hh : Continuous H := (hQ.comp (continuous_pull K.flip K.slide)).star
  have hr : (∫ U, H U ∂μ) = star z := by
    have hu := moment_pull β K.flip K.slide Q (continuous_integrable _ hQ)
    change (∫ U, star ((Q ∘ pull K.flip K.slide) U) ∂μ) = star (moment β Q)
    simp_rw [Complex.star_def]
    rw [integral_conj]
    exact congrArg (starRingEnd ℂ) hu
  have hv : (∫ U, V U - z ∂μ) = 0 := by
    rw [integral_sub (continuous_integrable _ hV) (integrable_const _)]
    simp [← show (∫ U, V U ∂law G l β) = z from hz]
  have h : form β K (fun U => V U - z) (fun U => Q U - z) =
      form β K V Q - z * star z := by
    change (∫ U, (V U-z) * star (Q (K.pullC G U)-z) ∂μ) =
      (∫ U, V U * H U ∂μ) - z * star z
    simp_rw [star_sub, mul_sub]
    change (∫ U, (V U-z) * H U - (V U-z) * star z ∂μ) = _
    have ha : Continuous (fun U => V U - z) := hV.sub continuous_const
    have h1 : Integrable (fun U => (V U-z)*H U) μ :=
      continuous_integrable β (ha.mul hh)
    have h2 : Integrable (fun U => (V U-z)*star z) μ :=
      continuous_integrable β (ha.mul continuous_const)
    have h3 : Integrable (fun U => V U*H U) μ :=
      continuous_integrable β (hV.mul hh)
    have h4 : Integrable (fun U => z*H U) μ :=
      continuous_integrable β (continuous_const.mul hh)
    rw [integral_sub h1 h2, integral_mul_const, hv, zero_mul, sub_zero]
    simp_rw [sub_mul]
    rw [integral_sub h3 h4, integral_const_mul, hr]
  rw [h, Complex.sub_re, Complex.star_def, Complex.mul_conj, Complex.ofReal_re,
      Complex.normSq_eq_norm_sq]
  rfl

theorem stem0_form (C : Family G) (Q : ProbeT C.book) (t : ℕ) :
    ∀ᶠ p : ℕ in atTop, ∀ j,
    (Cells.form (C.beta j p) (Banks.plane C j p timeAxis)
      (fun U => stem0 C Q j p (translate (Time.offset timeAxis
        ((t * (C.S.denominator j).val : ℕ) : Per (C.side j p))) U))
      (stem0 C Q j p)).re = stemPair C Q t j p := by
  filter_upwards [stem_translate C Q t] with p hp
  intro j
  have hc (R : ProbeT C.book) : Continuous (Banks.stem C R j p) :=
    continuous_finsetSum _ (fun r _ => Banks.elementary C R r)
  have hz : moment (C.beta j p) (Banks.stem C (pushTime Q t) j p) =
      moment (C.beta j p) (Banks.stem C Q j p) := by
    let b := Time.offset timeAxis ((t * (C.S.denominator j).val : ℕ) : Per (C.side j p))
    have he : Banks.stem C (pushTime Q t) j p = Banks.stem C Q j p ∘ pull 1 b := by
      funext U
      rw [comp_apply, pull_one]
      exact (hp j U).symm
    rw [he]
    exact moment_pull _ _ _ _ (continuous_integrable _ (hc _))
  unfold stem0 stemPair
  simp_rw [hp j]
  exact centered_form _ _ _ _ (hc _) (hc _) hz

#print axioms stem0_mean
#print axioms stem0_form
end YM.OSGap
