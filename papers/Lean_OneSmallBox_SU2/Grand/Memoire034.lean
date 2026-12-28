/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No review by a mathematician.
-/
import Grand.Memoire

/-!
# A one-box information criterion at 0.034 nats

This file formalizes a variational proof of the Wilson specialization of
Theorem B in the companion note on memory. We normalize the kernel of the
half-period transfer by its Hilbert–Schmidt norm. The positive and negative
parts of an orthogonal test vector give a nonnegative test kernel of rank at
most two. A scalar lower bound on relative entropy and a cubic moment estimate
then give the input for the existing enlargement theorem.

The final theorem is Grand.Memory034.une_boite_memoire034. Its hypothesis concerns
the mutual information of two opposite sections. The proof does not establish
that this hypothesis holds at weak coupling or in a continuum limit.
-/

noncomputable section
namespace Grand.Memory034

def G : ℝ := 1160563 / 2159042
def D : ℝ := 1199563 / 2159042
def E : ℝ := 4563 / 2159042

theorem G_pos : 0 < G := by norm_num [G]
theorem D_pos : 0 < D := by norm_num [D]
theorem E_pos : 0 < E := by norm_num [E]

/-- Divide the logarithmic inequality by z² before differentiating.
The derivative of the difference has a triple zero at one. -/
private theorem log_lower034 {z : ℝ} (hz : 1 ≤ z) :
    (z-1)*(5*z+1)/(2*z*(z+2)) ≤ Real.log z := by
  let f : ℝ → ℝ := fun x => Real.log x - (x-1)*(5*x+1)/(2*x*(x+2))
  let p : ℝ → ℝ := fun x => (x-1)^3 / (x^2*(x+2)^2)
  have df : ∀ x : ℝ, 1 ≤ x → HasDerivAt f (p x) x := by
    intro x hx
    have xpos : 0 < x := by linarith
    have xp : 0 < x + 2 := by positivity
    have h := hasDerivAt_id' x
    have A := (h.sub_const 1).mul ((h.const_mul 5).add_const 1)
    have B := (h.const_mul 2).mul (h.add_const 2)
    have den : 2*x*(x+2) ≠ 0 := by positivity
    refine ((Real.hasDerivAt_log xpos.ne').sub (A.div B den)).congr_deriv ?_
    dsimp [p]
    field_simp
    ring
  have mono : MonotoneOn f (Set.Ici 1) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg (f' := p) (convex_Ici _) ?_ ?_ ?_
    · intro x hx
      exact (df x hx).continuousAt.continuousWithinAt
    · intro x hx
      exact (df x (interior_subset hx)).hasDerivWithinAt
    · intro x hx
      have h : 0 ≤ x - 1 := sub_nonneg.mpr (interior_subset hx : x ∈ Set.Ici 1)
      dsimp [p]
      positivity
  have h := mono (Set.mem_Ici.mpr (le_refl 1)) (Set.mem_Ici.mpr hz) hz
  have h0 : f 1 = 0 := by norm_num [f]
  rw [h0] at h
  exact sub_nonneg.mp h

set_option maxHeartbeats 600000 in
/-- The factorisation uses the point 117 / 1000 of tangency. -/
private theorem tangent034 {u : ℝ} (hu : 0 < D*u - E) :
    (2/G)*(D*u-E)^2 ≤ 3*(u+1)*u^2/(u+3) := by
  have hu' : 3/1000 ≤ u := by
    unfold D E at hu
    linarith only [hu]
  have hden : 0 < u + 3 := by linarith
  have hp : 0 ≤ (3*G-2*D^2)*u - 6*(E/(117/1000))^2 := by
    unfold G D E
    linarith only [hu']
  have hf : 3*(u+1)*u^2*G - 2*(D*u-E)^2*(u+3) =
      (u-117/1000)^2 * ((3*G-2*D^2)*u - 6*(E/(117/1000))^2) := by
    unfold G D E
    ring
  rw [div_mul_eq_mul_div, div_le_div_iff₀ G_pos hden, ← sub_nonneg, hf]
  exact mul_nonneg (sq_nonneg _) hp

/-- Pointwise lower bound on the information density, after subtracting
the quadratic part and the normalising linear term. -/
theorem scalar034 {z : ℝ} (hz : 0 < z) :
    (2/G) * max (D*(z-1)-E) 0 ^ 2 ≤
      z^2 * Real.log (z^2) - z^2 + 1 - (z-1)^2 := by
  rw [Real.log_pow]
  push_cast
  by_cases h : D*(z-1)-E ≤ 0
  · rw [max_eq_right h, zero_pow (by decide : 2 ≠ 0), mul_zero]
    have hn : 0 ≤ z*Real.log z - z + 1 := by
      have hl := mul_le_mul_of_nonneg_left (Real.one_sub_inv_le_log_of_pos hz) hz.le
      rw [mul_sub, mul_one, mul_inv_cancel₀ hz.ne'] at hl
      linarith only [hl]
    convert mul_nonneg (by positivity : 0 ≤ 2*z) hn using 1
    ring
  · have hh := lt_of_not_ge h
    have h1 : 1 ≤ z := by
      by_contra! hlt
      have hneg := mul_nonpos_of_nonneg_of_nonpos D_pos.le (sub_nonpos.mpr hlt.le)
      linarith only [hh, hneg, E_pos]
    rw [max_eq_left hh.le]
    refine (tangent034 hh).trans ?_
    have h2 : 0 < z+2 := by positivity
    have hl := mul_le_mul_of_nonneg_left (log_lower034 h1) (by positivity : 0 ≤ 2*z^2)
    calc
      _ = 2*z^2*((z-1)*(5*z+1)/(2*z*(z+2))) - z^2 + 1 - (z-1)^2 := by
        rw [show z - 1 + 3 = z + 2 by ring]
        field_simp
        ring
      _ ≤ _ := by linarith only [hl]


open MeasureTheory
open scoped ENNReal

private def loss1 : ℝ := (13/100)*E/D
private def loss2 : ℝ := G*(13/100)^2/(8*D^2)

private theorem loss_budget : 0 ≤ loss1 ∧ 0 ≤ loss2 ∧ loss1 + 2*loss2 ≤ 0.00786 := by
  norm_num [loss1, loss2, G, D, E]

/-- Apply the scalar bound to k/f, then complete a square pointwise.
Only products of the original three functions will be integrated. -/
private theorem pointwise034 {k f w : ℝ} (hk : 0 < k) (hf : 0 < f) (hw : 0 ≤ w) :
    2*k^2 ≤ k^2*Real.log (k^2/f^2) + 2*(k*f) ∧
    2*k^2 + 0.13*((k-f)*w) ≤
      k^2*Real.log (k^2/f^2) + 2*(k*f) + loss1*(f*w) + loss2*w^2 := by
  let H := max (D*(k/f-1)-E) 0 * f
  have gp := G_pos
  have dp := D_pos
  have hH : D*(k-f)-E*f ≤ H := by
    refine le_trans (le_of_eq ?_) (mul_le_mul_of_nonneg_right (le_max_left _ 0) hf.le)
    field_simp
  have h0 : (2/G)*H^2 ≤ k^2*Real.log (k^2/f^2) + 2*(k*f) - 2*k^2 := by
    have hh := mul_le_mul_of_nonneg_right (scalar034 (div_pos hk hf)) (sq_nonneg f)
    rw [div_pow] at hh
    unfold H
    convert hh using 1
    · ring
    · field_simp
      ring
  constructor
  · have hn := mul_nonneg (by positivity : 0 ≤ 2/G) (sq_nonneg H)
    linarith only [hn, h0]
  · have hs : 0 ≤ (2/G)*H^2 - ((13/100)/D)*(H*w) + loss2*w^2 := by
      convert mul_nonneg (by positivity : 0 ≤ 2/G) (sq_nonneg (H-G*(13/100)/(4*D)*w)) using 1
      unfold loss2
      field_simp
      ring
    have ht : 0.13*((k-f)*w) - loss1*(f*w) ≤ ((13/100)/D)*(H*w) := by
      refine le_trans (le_of_eq ?_) (mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_right hH hw) (by positivity))
      unfold loss1
      field_simp
      ring
    linarith only [h0, hs, ht]

section Abstract
variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
variable {K F W : Ω → ℝ} {a j e : ℝ}

/-- The two bounds on the affinity for any nonnegative test W. The normalization
of F² cancels before integration. -/
theorem information034 (hK : ∀ᵐ x ∂μ, 0 < K x) (hF : ∀ᵐ x ∂μ, 0 < F x)
    (hW : ∀ᵐ x ∂μ, 0 ≤ W x)
    (iK : Integrable (fun x => K x ^ 2) μ)
    (iKF : Integrable (fun x => K x * F x) μ)
    (iFW : Integrable (fun x => F x * W x) μ)
    (iBW : Integrable (fun x => (K x - F x) * W x) μ)
    (iW : Integrable (fun x => W x ^ 2) μ)
    (iI : Integrable (fun x => K x ^ 2 * Real.log (K x ^ 2 / F x ^ 2)) μ)
    (hK2 : (∫ x, K x ^ 2 ∂μ) = 1)
    (ha : (∫ x, K x * F x ∂μ) = a)
    (hFW : (∫ x, F x * W x ∂μ) ≤ 1)
    (hBW : j-e ≤ ∫ x, (K x-F x)*W x ∂μ)
    (hW2 : (∫ x, W x ^ 2 ∂μ) ≤ 2)
    (hI : (∫ x, K x ^ 2 * Real.log (K x ^ 2 / F x ^ 2) ∂μ) ≤ 0.034) :
    2*(1-a) ≤ 0.034 ∧ 2*(1-a)+0.13*(j-e)-0.00786 ≤ 0.034 := by
  have iR : Integrable (fun x => K x ^ 2 * Real.log (K x ^ 2 / F x ^ 2) + 2*(K x*F x)) μ :=
    iI.add (iKF.const_mul 2)
  have iR1 : Integrable (fun x => K x ^ 2 * Real.log (K x ^ 2 / F x ^ 2) + 2*(K x*F x) + loss1*(F x*W x)) μ :=
    iR.add (iFW.const_mul loss1)
  have first := integral_mono_ae (iK.const_mul 2) iR (by
    filter_upwards [hK, hF] with x hk hf
    exact (pointwise034 hk hf (le_refl (0 : ℝ))).1)
  have second := integral_mono_ae ((iK.const_mul 2).add (iBW.const_mul 0.13))
      (iR1.add (iW.const_mul loss2)) (by
    filter_upwards [hK, hF, hW] with x hk hf hw
    exact (pointwise034 hk hf hw).2)
  simp only [Pi.add_def, integral_add (iK.const_mul 2) (iBW.const_mul 0.13),
    integral_add iR1 (iW.const_mul loss2),
    integral_add iR (iFW.const_mul loss1), integral_add iI (iKF.const_mul 2),
    integral_const_mul, ha, hK2] at first second
  obtain ⟨hl, hm, hb⟩ := loss_budget
  constructor
  · linarith only [first, hI]
  · linarith only [second, hI, hBW, mul_le_mul_of_nonneg_left hFW hl,
      mul_le_mul_of_nonneg_left hW2 hm, hb]

/-- A finite upper bound on the Kullback–Leibler divergence controls the
integral with respect to the original reference measure. -/
theorem integral_of_klDiv [SigmaFinite μ] {p q : Ω → ℝ}
    (hp : Measurable p) (hq : Measurable q)
    (hp0 : ∀ x, 0 < p x) (hq0 : ∀ x, 0 < q x)
    (ip : Integrable p μ) (iq : Integrable q μ)
    (hp1 : ∫ x, p x ∂μ = 1) (hq1 : ∫ x, q x ∂μ = 1)
    {I : ℝ} (hI0 : 0 ≤ I)
    (hI : InformationTheory.klDiv (μ.withDensity fun x => ENNReal.ofReal (p x))
      (μ.withDensity fun x => ENNReal.ofReal (q x)) ≤ ENNReal.ofReal I) :
    Integrable (fun x => p x * Real.log (p x / q x)) μ ∧
    (∫ x, p x * Real.log (p x / q x) ∂μ) ≤ I := by
  have hllr := llr_density (ρ := μ) hp hq hp0 hq0
  set P := μ.withDensity fun x => ENNReal.ofReal (p x) with hP
  set Q := μ.withDensity fun x => ENNReal.ofReal (q x) with hQ
  have : IsProbabilityMeasure P := isProbability_density (fun x => (hp0 x).le) ip hp1
  have : IsProbabilityMeasure Q := isProbability_density (fun x => (hq0 x).le) iq hq1
  obtain ⟨hac, hint⟩ := InformationTheory.klDiv_ne_top_iff.1 (ne_top_of_le_ne_top ENNReal.ofReal_ne_top hI)
  have hle : ∫ x, llr P Q x ∂P ≤ I := by
    rw [← InformationTheory.toReal_klDiv_of_measure_eq hac (by rw [measure_univ, measure_univ])]
    exact ENNReal.toReal_le_of_le_ofReal hI0 hI
  have hlt : ∀ᵐ x ∂μ, ENNReal.ofReal (p x) < ∞ :=
    Filter.Eventually.of_forall fun x => ENNReal.ofReal_lt_top
  have hpt : ∀ x, (ENNReal.ofReal (p x)).toReal = p x := fun x => ENNReal.toReal_ofReal (hp0 x).le
  have ilog := (integrable_congr hllr).mp hint
  rw [integral_congr_ae hllr, hP, integral_withDensity_eq_integral_toReal_smul hp.ennreal_ofReal hlt] at hle
  rw [hP, integrable_withDensity_iff_integrable_smul' hp.ennreal_ofReal hlt] at ilog
  simpa only [hpt, smul_eq_mul] using And.intro ilog hle

/-- Integrability of a product from the integrability of each square. -/
theorem integrable_prod034 {u v : Ω → ℝ}
    (hu : AEStronglyMeasurable u μ) (hv : AEStronglyMeasurable v μ)
    (iu : Integrable (fun x => u x ^ 2) μ) (iv : Integrable (fun x => v x ^ 2) μ) :
    Integrable (fun x => u x * v x) μ := by
  refine (iu.add iv).mono' (hu.mul hv) (Filter.Eventually.of_forall fun x => ?_)
  rw [Real.norm_eq_abs, Pi.add_apply, abs_le]
  constructor <;> nlinarith [sq_nonneg (u x-v x), sq_nonneg (u x+v x),
    sq_nonneg (u x), sq_nonneg (v x)]

end Abstract

section Kernel

open D4 D4.ChaineHaar D4.ChaineHaar.Haar D4.BoiteWilson

variable {X : Type*} [MeasurableSpace X] {ν : Measure X} [IsProbabilityMeasure ν]
variable {R : X → X → ℝ} {K F W : X × X → ℝ} {a j e : ℝ}

/-- The affinity test for Grand's law of two opposite sections. K and F are
the positive square roots of the joint density and the product density.
The kernel R need not be symmetric for this form of the test. -/
theorem information034_loiCarre (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y)
    (hK : ∀ z, 0 < K z) (hF : ∀ z, 0 < F z)
    (hKs : ∀ z, K z ^ 2 = dens ν R z.1 z.2)
    (hFs : ∀ z, F z ^ 2 = densG ν R z.1 * densD ν R z.2)
    (hW : ∀ᵐ z ∂ν.prod ν, 0 ≤ W z)
    (mW : AEStronglyMeasurable W (ν.prod ν))
    (iW : Integrable (fun z => W z ^ 2) (ν.prod ν))
    (ha : (∫ z, K z * F z ∂ν.prod ν) = a)
    (hFW : (∫ z, F z * W z ∂ν.prod ν) ≤ 1)
    (hBW : j-e ≤ ∫ z, (K z-F z)*W z ∂ν.prod ν)
    (hW2 : (∫ z, W z ^ 2 ∂ν.prod ν) ≤ 2)
    (hI : information (loiCarre ν R) ≤ ENNReal.ofReal 0.034) :
    2*(1-a) ≤ 0.034 ∧ 2*(1-a)+0.13*(j-e)-0.00786 ≤ 0.034 := by
  have mp : Measurable (fun z : X × X => dens ν R z.1 z.2) := (dens_borne hR).mes
  have mq : Measurable (fun z : X × X => densG ν R z.1 * densD ν R z.2) :=
    ((densG_borne hR).1.comp measurable_fst).mul ((densD_borne hR).1.comp measurable_snd)
  have mK : Measurable K := by
    have hh : K = fun z => √(dens ν R z.1 z.2) := by
      funext z
      rw [← hKs, Real.sqrt_sq (hK z).le]
    exact hh.symm ▸ mp.sqrt
  have mF : Measurable F := by
    have hh : F = fun z => √(densG ν R z.1 * densD ν R z.2) := by
      funext z
      rw [← hFs, Real.sqrt_sq (hF z).le]
    exact hh.symm ▸ mq.sqrt
  have iq := (densG_integrable (μ := ν) hR).mul_prod (densD_integrable (μ := ν) hR)
  have iK : Integrable (fun z => K z ^ 2) (ν.prod ν) := by
    simp only [hKs]
    exact dens_integrable hR
  have iF : Integrable (fun z => F z ^ 2) (ν.prod ν) := by
    simp only [hFs]
    exact iq
  have iKF := integrable_prod034 mK.aestronglyMeasurable mF.aestronglyMeasurable iK iF
  have iKW := integrable_prod034 mK.aestronglyMeasurable mW iK iW
  have iFW := integrable_prod034 mF.aestronglyMeasurable mW iF iW
  have iBW : Integrable (fun z => (K z-F z)*W z) (ν.prod ν) := by
    simp only [sub_mul]
    exact iKW.sub iFW
  rw [information_loiCarre hR hpos] at hI
  have hi := integral_of_klDiv mp mq (fun z => dens_pos hR hpos _ _)
    (fun z => mul_pos (densG_pos hR hpos _) (densD_pos hR hpos _))
    (dens_integrable hR) iq (dens_integral hR hpos) (densGD_integral hR hpos)
    (by norm_num : (0 : ℝ) ≤ 0.034) hI
  refine information034 (Filter.Eventually.of_forall hK) (Filter.Eventually.of_forall hF)
    hW iK iKF iFW iBW iW ?_ ?_ ha hFW hBW hW2 ?_
  · simpa only [hKs, hFs] using hi.1
  · simpa only [hKs] using dens_integral (μ := ν) hR hpos
  · simpa only [hKs, hFs] using hi.2

end Kernel
end Grand.Memory034

end

noncomputable section
namespace Grand.Memory034

/-- Two quadratic inequalities along the line through x parallel to f.
Here c is the sum of the two cross terms of K and d is the projection
coefficient. The case e = 0 uses that an affine function bounded
below on the real line is constant. -/
private theorem two_quadratic_bounds {s e a q c d n : ℝ} (hs : 0 < s) (he : 0 ≤ e)
    (hlarge : 1-s ≤ e) (ha : s - a = e * (e - (1 - s)))
    (hlo : ∀ t : ℝ, 0 ≤ q - t*c + t^2*a)
    (hhi : ∀ t : ℝ, 0 ≤ s*n - q - t*(2*s*d-c) + t^2*(s-a)) :
    d^2 ≤ q + e*n := by
  have hse : 0 < s + e := add_pos_of_pos_of_nonneg hs he
  have ha' : a = (s+e)*(1-e) := by linarith only [ha]
  have low : 0 ≤ (s+e)*q - d*c + d^2*(1-e) := by
    calc
      0 ≤ (s+e) * (q - d/(s+e)*c + (d/(s+e))^2*a) :=
        mul_nonneg hse.le (hlo _)
      _ = _ := by
        rw [ha']
        field_simp
  have high : 0 ≤ e*(s*n-q) - d*(2*s*d-c) + d^2*(e-(1-s)) := by
    rcases he.eq_or_lt with he0 | he'
    · have hzero : s-a = 0 := by rw [ha, ← he0, zero_mul]
      have hcross : 2*s*d-c = 0 := by
        by_contra hn
        have h := hhi ((s*n-q+1)/(2*s*d-c))
        rw [hzero, mul_zero, div_mul_cancel₀ _ hn] at h
        linarith only [h]
      rw [hcross, ← he0]
      have h1 : 0 ≤ 0 - (1-s) := by linarith only [hlarge, he0]
      simpa only [zero_mul, mul_zero, sub_zero, zero_add] using
        mul_nonneg (sq_nonneg d) h1
    · calc
        0 ≤ e*(s*n - q - d/e*(2*s*d-c) + (d/e)^2*(s-a)) :=
          mul_nonneg he'.le (hhi _)
        _ = _ := by
          rw [ha]
          field_simp
  apply le_of_mul_le_mul_left _ hs
  linarith only [low, high]

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- The rank-one form of a unit vector is bounded by the positive
form of K plus a scalar multiple of the identity. No compactness or
symmetry assumption on K is needed. -/
theorem exists_rank_one_bound (K : H →L[ℝ] H) (f : H) {s : ℝ}
    (hf : ‖f‖ = 1) (hs : 0 < s) (hs1 : s ≤ 1)
    (hK : ∀ x : H, 0 ≤ inner ℝ (K x) x ∧ inner ℝ (K x) x ≤ s * ‖x‖^2) :
    ∃ e : ℝ, 0 ≤ e ∧ s - inner ℝ (K f) f = e * (e - (1-s)) ∧
      ∀ x : H, inner ℝ f x ^ 2 ≤ inner ℝ (K x) x + e * ‖x‖^2 := by
  have hfa : 0 ≤ s - inner ℝ (K f) f := by
    have h := (hK f).2
    rw [hf, one_pow, mul_one] at h
    exact sub_nonneg.mpr h
  let D := (1-s)^2 + 4*(s - inner ℝ (K f) f)
  let e := (1-s + Real.sqrt D)/2
  have hD : 0 ≤ D := by unfold D; positivity
  have hroot := Real.sq_sqrt hD
  have hlarge : 1-s ≤ e := by
    have h : 1-s ≤ Real.sqrt D := by
      apply le_of_sq_le_sq _ (Real.sqrt_nonneg D)
      rw [hroot]
      unfold D
      linarith only [hfa]
    unfold e
    linarith only [h]
  have he : 0 ≤ e := (sub_nonneg.mpr hs1).trans hlarge
  have ha : s - inner ℝ (K f) f = e * (e - (1-s)) := by
    unfold e
    unfold D at hroot ⊢
    linarith only [hroot]
  refine ⟨e, he, ha, fun x => ?_⟩
  let c := inner ℝ (K x) f + inner ℝ (K f) x
  have hq (t : ℝ) : inner ℝ (K (x - t • f)) (x - t • f) =
      inner ℝ (K x) x - t*c + t^2*inner ℝ (K f) f := by
    simp only [map_sub, map_smul, inner_sub_left, inner_sub_right,
      real_inner_smul_left, real_inner_smul_right]
    unfold c
    ring
  have hn (t : ℝ) : ‖x - t • f‖^2 = ‖x‖^2 - 2*t*inner ℝ f x + t^2 := by
    rw [← real_inner_self_eq_norm_sq]
    simp only [inner_sub_left, inner_sub_right, real_inner_smul_left,
      real_inner_smul_right]
    simp only [real_inner_self_eq_norm_sq, hf]
    rw [real_inner_comm x f]
    ring
  apply two_quadratic_bounds (c := c) hs he hlarge ha
  · intro t
    rw [← hq]
    exact (hK _).1
  · intro t
    have h := (hK (x - t • f)).2
    rw [hq, hn] at h
    linarith only [h]

/-- A two-dimensional spectral subspace leaves one direction
orthogonal to any prescribed f, even for a repeated eigenvalue. -/
theorem exists_orthogonal_rayleigh (K : H →L[ℝ] H) (f u v : H) {s j : ℝ}
    (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) (huv : inner ℝ u v = 0)
    (hKu : K u = s • u) (hKv : K v = j • v) (hjs : j ≤ s) :
    ∃ x : H, ‖x‖ = 1 ∧ inner ℝ f x = 0 ∧ j ≤ inner ℝ (K x) x := by
  by_cases hvf : inner ℝ f v = 0
  · refine ⟨v, hv, hvf, ?_⟩
    rw [hKv, real_inner_smul_left, real_inner_self_eq_norm_sq, hv, one_pow, mul_one]
  let p := inner ℝ f v
  let r := inner ℝ f u
  let y := p • u - r • v
  have hvu : inner ℝ v u = 0 := by rw [real_inner_comm, huv]
  have hy : ‖y‖^2 = p^2 + r^2 := by
    rw [← real_inner_self_eq_norm_sq]
    unfold y
    simp only [inner_sub_left, inner_sub_right, real_inner_smul_left, real_inner_smul_right]
    simp only [real_inner_self_eq_norm_sq, hu, hv, huv, hvu]
    ring
  have hpos : 0 < ‖y‖ := by
    have h : 0 < ‖y‖^2 := by
      rw [hy]
      exact add_pos_of_pos_of_nonneg (sq_pos_of_ne_zero hvf) (sq_nonneg _)
    exact lt_of_le_of_ne (norm_nonneg y) (by intro h0; rw [← h0] at h; norm_num at h)
  have hyf : inner ℝ f y = 0 := by
    unfold y p r
    rw [inner_sub_right, real_inner_smul_right, real_inner_smul_right]
    ring
  have hKy : inner ℝ (K y) y = s*p^2 + j*r^2 := by
    unfold y
    simp only [map_sub, map_smul, hKu, hKv, inner_sub_left, inner_sub_right,
      real_inner_smul_left, real_inner_smul_right, real_inner_self_eq_norm_sq, hu, hv, huv, hvu]
    ring
  refine ⟨‖y‖⁻¹ • y, ?_, ?_, ?_⟩
  · rw [norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hpos.le), inv_mul_cancel₀ hpos.ne']
  · rw [real_inner_smul_right, hyf, mul_zero]
  · rw [map_smul, real_inner_smul_left, real_inner_smul_right, hKy]
    field_simp
    rw [hy]
    linarith only [mul_le_mul_of_nonneg_right hjs (sq_nonneg p)]

/-- Rotating a difference of two orthogonal unit-ball vectors keeps
the sum of their quadratic forms. This includes a zero component. -/
private theorem rotated_pair (K : H →L[ℝ] H) (f g h : H) {a b j e : ℝ}
    (hf : ‖f‖ = 1) (hg : ‖g‖ ≤ 1) (hh : ‖h‖ ≤ 1) (hgh : inner ℝ g h = 0)
    (hab : a^2 + b^2 = 1)
    (hfx : inner ℝ f (a • g - b • h) = 0)
    (hKx : j ≤ inner ℝ (K (a • g - b • h)) (a • g - b • h))
    (he0 : 0 ≤ e)
    (hRank : ∀ x : H, inner ℝ f x ^ 2 ≤ inner ℝ (K x) x + e * ‖x‖^2) :
    inner ℝ f g ^ 2 + inner ℝ f h ^ 2 ≤ 1 ∧
    j-e ≤ (inner ℝ (K g) g - inner ℝ f g ^ 2) + (inner ℝ (K h) h - inner ℝ f h ^ 2) := by
  let x := a • g - b • h
  let y := b • g + a • h
  have hy : ‖y‖^2 ≤ 1 := by
    have hg' : ‖g‖^2 ≤ 1 := by simpa using pow_le_pow_left₀ (norm_nonneg _) hg 2
    have hh' : ‖h‖^2 ≤ 1 := by simpa using pow_le_pow_left₀ (norm_nonneg _) hh 2
    unfold y
    rw [norm_add_sq_real, real_inner_smul_left, real_inner_smul_right, hgh,
      norm_smul, norm_smul, mul_pow, mul_pow, Real.norm_eq_abs, Real.norm_eq_abs, sq_abs, sq_abs]
    linarith only [hab, mul_le_mul_of_nonneg_left hg' (sq_nonneg b),
      mul_le_mul_of_nonneg_left hh' (sq_nonneg a)]
  have sumf : inner ℝ f g ^ 2 + inner ℝ f h ^ 2 = inner ℝ f y ^ 2 := by
    have rot : inner ℝ f x ^ 2 + inner ℝ f y ^ 2 =
        (a^2+b^2) * (inner ℝ f g ^ 2 + inner ℝ f h ^ 2) := by
      unfold x y
      simp only [inner_sub_right, inner_add_right, real_inner_smul_right]
      ring
    change inner ℝ f x = 0 at hfx
    rw [hfx, hab, one_mul, zero_pow (by decide : 2 ≠ 0), zero_add] at rot
    exact rot.symm
  have sumK : inner ℝ (K x) x + inner ℝ (K y) y = inner ℝ (K g) g + inner ℝ (K h) h := by
    calc
      _ = (a^2+b^2) * (inner ℝ (K g) g + inner ℝ (K h) h) := by
        unfold x y
        simp only [map_sub, map_add, map_smul, inner_sub_left, inner_add_left,
          inner_sub_right, inner_add_right, real_inner_smul_left, real_inner_smul_right]
        ring
      _ = _ := by rw [hab, one_mul]
  constructor
  · rw [sumf, ← sq_abs]
    have h := abs_real_inner_le_norm f y
    rw [hf, one_mul] at h
    exact (pow_le_pow_left₀ (abs_nonneg _) h 2).trans hy
  · change j ≤ inner ℝ (K x) x at hKx
    linarith only [sumf, sumK, hKx, hRank y, mul_le_mul_of_nonneg_left hy he0]

open MeasureTheory

private theorem normalize_component (w : H) :
    ‖w‖ • (‖w‖⁻¹ • w) = w ∧ ‖‖w‖⁻¹ • w‖ ≤ 1 := by
  by_cases hw : w = 0
  · simp [hw]
  have hw' : ‖w‖ ≠ 0 := norm_ne_zero_iff.mpr hw
  rw [smul_smul, mul_inv_cancel₀ hw', one_smul,
    norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr (norm_nonneg w)), inv_mul_cancel₀ hw']
  exact ⟨rfl, le_rfl⟩

/-- Two nonnegative, orthogonal functions testing the signed kernel.
Zero positive or negative part is allowed. -/
theorem exists_positive_pair {α : Type*} [MeasurableSpace α] {μ : Measure α}
    (K : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) (f u v : Lp ℝ 2 μ) {s j e : ℝ}
    (hf : ‖f‖ = 1) (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) (huv : inner ℝ u v = 0)
    (hKu : K u = s • u) (hKv : K v = j • v) (hjs : j ≤ s) (he0 : 0 ≤ e)
    (hRank : ∀ x : Lp ℝ 2 μ, inner ℝ f x ^ 2 ≤ inner ℝ (K x) x + e * ‖x‖^2) :
    ∃ g₁ g₂ : Lp ℝ 2 μ, (∀ᵐ z ∂μ, 0 ≤ g₁ z) ∧ (∀ᵐ z ∂μ, 0 ≤ g₂ z) ∧
      ‖g₁‖ ≤ 1 ∧ ‖g₂‖ ≤ 1 ∧ inner ℝ g₁ g₂ = 0 ∧
      inner ℝ f g₁ ^ 2 + inner ℝ f g₂ ^ 2 ≤ 1 ∧
      j-e ≤ (inner ℝ (K g₁) g₁ - inner ℝ f g₁ ^ 2) +
        (inner ℝ (K g₂) g₂ - inner ℝ f g₂ ^ 2) := by
  obtain ⟨x, hx, hfx, hKx⟩ := exists_orthogonal_rayleigh K f u v hu hv huv hKu hKv hjs
  have hadd := norm_add_sq_real x⁺ x⁻
  have hsub := norm_sub_sq_real x⁺ x⁻
  rw [posPart_add_negPart, norm_abs_eq_norm, hx] at hadd
  rw [posPart_sub_negPart, hx] at hsub
  have horth : inner ℝ x⁺ x⁻ = 0 := by linarith only [hadd, hsub]
  have hab : ‖x⁺‖^2 + ‖x⁻‖^2 = 1 := by linarith only [hadd, hsub]
  let g := ‖x⁺‖⁻¹ • x⁺
  let h := ‖x⁻‖⁻¹ • x⁻
  have hnonneg (w : Lp ℝ 2 μ) (hw : 0 ≤ w) :
      ∀ᵐ z ∂μ, 0 ≤ (‖w‖⁻¹ • w : Lp ℝ 2 μ) z := by
    filter_upwards [Lp.coeFn_smul ‖w‖⁻¹ w, (Lp.coeFn_nonneg w).mpr hw] with z hz hz'
    rw [hz, Pi.smul_apply, smul_eq_mul]
    exact mul_nonneg (inv_nonneg.mpr (norm_nonneg w)) hz'
  have hgh : inner ℝ g h = 0 := by
    unfold g h
    rw [real_inner_smul_left, real_inner_smul_right, horth, mul_zero, mul_zero]
  obtain ⟨heqg, hng⟩ := normalize_component x⁺
  obtain ⟨heqh, hnh⟩ := normalize_component x⁻
  have heqx : ‖x⁺‖ • g - ‖x⁻‖ • h = x := by
    unfold g h
    rw [heqg, heqh, posPart_sub_negPart]
  refine ⟨g, h, hnonneg _ (posPart_nonneg x), hnonneg _ (negPart_nonneg x),
    hng, hnh, hgh, ?_⟩
  apply rotated_pair K f g h hf hng hnh hgh hab _ _ he0 hRank
  · rwa [heqx]
  · rwa [heqx]

end Grand.Memory034

end

noncomputable section
namespace Grand.Memory034

/-- Rational bound for one excited eigenvalue. The comparison uses the
unnormalised remainder of the square sum, so it also covers s = 1. -/
theorem cubePoint {s a e j : ℝ} (hs : 0 < s) (hs1 : s ≤ 1) (ha : a ≤ s)
    (he : s-a=e*(e-(1-s))) (hj : 0 ≤ j) (hj2 : j^2 ≤ 1-s^2)
    (h1 : 2*(1-a) ≤ 0.034) (h2 : 2*(1-a)+0.13*(j-e)-0.00786 ≤ 0.034) :
    (1-s^2)*j ≤ (0.1582*s)^3 := by
  by_contra! hbad
  have hs0 : 0.983 ≤ s := by linarith only [ha, h1]
  have hQ : 0 ≤ 1-s^2 := by nlinarith only [hs, hs1]
  have hR : 0 < 0.1582*s := by positivity
  have hql : (0.1582*s)^2 < 1-s^2 := by
    by_contra! hq
    have hjr : j ≤ 0.1582*s := by
      by_contra! hgt
      linarith only [hj2, hq, mul_pos (sub_pos.mpr hgt) (add_pos (hR.trans hgt) hR)]
    have hm := mul_le_mul hq hjr hj (sq_nonneg _)
    linarith only [hm, hbad]
  have hat : 0.0124*s ≤ 1-s := by
    by_contra! hgt
    have hp := mul_pos (sub_pos.mpr hgt) (show 0 < 1.0124*s + 1 by positivity)
    linarith only [hp, hql, sq_nonneg s]
  have hjl : (1-s)/2 ≤ j := by
    by_contra! hlt
    have hq : 1-s^2 ≤ 0.034 := by nlinarith only [hs0, sq_nonneg (1-s)]
    have hjb : j ≤ 0.01 := by linarith only [hs0, hlt]
    have hcm := pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 0.15)
      (show 0.15 ≤ 0.1582*s by linarith only [hs0]) 3
    linarith only [hbad, hcm, mul_le_mul hq hjb hj (by norm_num)]
  -- Complete the square in e. Lower-bound 1-s by 0.0124*s only after
  -- showing that the other factor in the product is nonnegative.
  have h0 : 1-s^2 + (1-s)^2/2 + 0.13*(j-(1-s)/2) ≤ 0.0439725 := by
    linarith only [he, h2, sq_nonneg (e - (1-s)/2 - 0.13/4)]
  have hsquare := pow_le_pow_left₀ (show 0 ≤ 0.0124*s by positivity) hat 2
  have hprod := mul_le_mul_of_nonneg_right
    (show 1.0124*s ≤ 1 by linarith only [hat]) (sub_nonneg.mpr hjl)
  have hhalf : s*((1-s)/2) ≤ (1-s^2)/4 := by linarith only [sq_nonneg (1-s)]
  have hline : 0.9231245*(1-s^2) + 0.131612*s*j ≤
      (0.0439725-0.0124^2/2)*s^2 := by
    linarith only [h0, hsquare, hprod, hhalf]
  -- Subtract the value at (1-s²)/s² = 0.1582² and clear the denominator.
  have hbase : 0.9231245*(1-s^2) + 0.131612*s*j ≤
      (0.9231245*0.1582^2 + 0.131612*0.1582)*s^2 := by
    linarith only [hline, sq_nonneg s]
  have hdiff : 0 ≤ 0.9231245*(1-s^2) - 0.131612*0.1582*s^2 := by
    linarith only [hql, sq_nonneg s]
  have hinc := mul_nonneg hdiff (sub_nonneg.mpr hql.le)
  have hstrict := mul_lt_mul_of_pos_left hbad (show 0 < 0.131612*s by positivity)
  linarith only [hstrict, hinc, mul_le_mul_of_nonneg_right hbase hQ]

/-- Delete one distinguished term from a power sum. -/
private theorem tailPower {J : Type} [DecidableEq J] {x : J → ℝ} (i : J)
    {p : ℕ} (hp : 0 < p) {u : ℝ} (h : HasSum (fun j => x j ^ p) u) :
    HasSum (fun j => (if j = i then 0 else x j) ^ p) (u - x i ^ p) := by
  have hsing : HasSum (fun j => if j = i then x j ^ p else 0) (x i ^ p) := by
    have h' := hasSum_single (f := fun j => if j = i then x j ^ p else 0) i
        (fun j hj => by simp [hj])
    simpa using h'
  refine (h.sub hsing).congr_fun fun j => ?_
  by_cases hj : j = i <;> simp [hj, hp.ne']

/-- Sum the cubic bound, including the case of zero mass off the first index. -/
theorem cubeSum {J : Type} {x : J → ℝ} {i : J} {a e t : ℝ}
    (hx : ∀ j, 0 ≤ x j) (hsq : HasSum (fun j => x j ^ 2) 1)
    (hcu : HasSum (fun j => x j ^ 3) t) (hi : 0 < x i)
    (ha : a ≤ x i) (he : x i - a = e * (e - (1 - x i)))
    (h1 : 2 * (1 - a) ≤ 0.034)
    (h2 : ∀ j, j ≠ i → 2 * (1 - a) + 0.13 * (x j - e) - 0.00786 ≤ 0.034) :
    t ≤ (1 + (0.1582 : ℝ)^3) * x i ^ 3 := by
  classical
  let y (j : J) : ℝ := if j = i then 0 else x j
  have hsq' : HasSum (fun j => y j ^ 2) (1 - x i ^ 2) :=
    tailPower i (by norm_num : 0 < 2) hsq
  have hcu' : HasSum (fun j => y j ^ 3) (t - x i ^ 3) :=
    tailPower i (by norm_num : 0 < 3) hcu
  have hsi : x i ^ 2 ≤ 1 := le_hasSum hsq i (fun j _ => sq_nonneg _)
  have hi1 : x i ≤ 1 := by nlinarith
  have hrest (j : J) : y j ^ 2 ≤ 1 - x i ^ 2 :=
    le_hasSum hsq' j (fun k _ => sq_nonneg _)
  obtain ⟨B,hB,hrem⟩ : ∃ B : ℝ, (∀ j, y j ≤ B) ∧
      B * (1 - x i ^ 2) ≤ (0.1582 * x i)^3 := by
    rcases hsi.eq_or_lt with heq | hlt
    · refine ⟨0, fun j => ?_, by rw [zero_mul]; positivity⟩
      nlinarith only [hrest j, heq]
    · refine ⟨(0.1582 * x i)^3 / (1 - x i ^ 2), fun j => ?_, ?_⟩
      · apply (le_div_iff₀ (sub_pos.mpr hlt)).2
        rw [mul_comm]
        by_cases hj : j = i
        · simp only [y, ite_eq_left hj, mul_zero]
          positivity
        · have hs := hrest j
          simp only [y, ite_eq_right hj] at hs ⊢
          exact cubePoint hi hi1 ha he (hx j) hs h1 (h2 j hj)
      · exact (div_mul_cancel₀ _ (sub_pos.mpr hlt).ne').le
  have htail : t - x i ^ 3 ≤ B * (1 - x i ^ 2) := by
    refine hasSum_le (fun j => ?_) hcu' (hsq'.mul_left B)
    rw [show y j ^ 3 = y j * y j ^ 2 by ring]
    exact mul_le_mul_of_nonneg_right (hB j) (sq_nonneg _)
  linarith only [htail, hrem]

open OneBox D4
open MeasureTheory D4.ChaineHaar D4.MassGap.SlabKernelOperator D4.MassGap.KernelEigen
open scoped ENNReal

/-- Convert a normalized cubic bound at time 2m back into bounds on the
traces of the original transfer kernel. An even power avoids a separate
positive-semidefiniteness assumption on the one-step operator. -/
theorem spectrumCube {X : Type} [TopologicalSpace X] [CompactSpace X]
    [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X]
    {μ : Measure X} [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (H : ∀ {R : X → X → ℝ}, Noyau.Borne R → (∀ x y, 0 < R x y) →
      (∀ x y, R x y = R y x) → information (loiCarre μ R) ≤ ENNReal.ofReal 0.034 →
      ∀ {J : Type} (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) {l : J → ℝ},
      (∀ j, kernelFun R μ (b j : X → ℝ) =ᵐ[μ]
          fun x => (l j * Real.sqrt (Noyau.hs μ R)) * (b j : X → ℝ) x) →
      (∀ j, 0 ≤ l j) → HasSum (fun j => l j ^ 2) 1 →
      ∀ {t : ℝ}, HasSum (fun j => l j ^ 3) t →
      ∀ {i : J}, 0 < l i → (∀ j, l j ≤ l i) →
        t ≤ (1 + (0.1582 : ℝ)^3) * l i ^ 3)
    (hc : Continuous (Function.uncurry k)) (hsym : ∀ x y, k x y = k y x)
    (hpos : ∀ x y, 0 < k x y) {m : ℕ} (hm : 1 ≤ m)
    (hI : information (loiCarre μ (Noyau.iter μ k (2*m-1))) ≤ ENNReal.ofReal 0.034) :
    ∃ L : ℝ, 0 < L ∧ (∀ a : ℕ, 2 ≤ a → L^a ≤ Noyau.cyc μ k (2*a)) ∧
      Noyau.cyc μ k (2*(3*m)) ≤ (1 + (0.1582 : ℝ)^3) * L ^ (3*m) := by
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  obtain ⟨C, hC0, hCb⟩ := exists_bound hc
  have hk : Noyau.Borne k := ⟨kmeas hc, C, hCb⟩
  obtain ⟨J, b, l, hl, htr⟩ := exists_spectrum (μ := μ) hc hC0 hCb hsym
  let R := Noyau.iter μ k (2*m-1)
  have hR : Noyau.Borne R := by
    have := (bdd_of_borne hk).iter (μ := μ) (2*m-1)
    rw [← iter_eq_kernelPower] at this
    exact ⟨this.meas, this.bdd⟩
  have hRp : ∀ x y, 0 < R x y := iter_pos hk hpos _
  have hRs : ∀ x y, R x y = R y x := AubePos.iter_symm μ hk hsym _
  let d := Real.sqrt (Noyau.hs μ R)
  have hd : 0 < d := Real.sqrt_pos.mpr (hs_pos hR hRp)
  let v (j : J) := l j ^ (2*m) / d
  have hv (j : J) : 0 ≤ v j := by
    unfold v
    rw [pow_mul]
    exact div_nonneg (pow_nonneg (sq_nonneg _) _) hd.le
  have hpow (a : ℕ) (ha : 1 ≤ a) : HasSum (fun j => v j ^ a)
      (Noyau.cyc μ k (2*(a*m)) / d^a) := by
    rw [div_eq_mul_inv]
    refine ((htr (2*(a*m)) (by have := Nat.mul_pos ha hm; omega)).mul_right
      (d^a)⁻¹).congr_fun fun j => ?_
    unfold v
    rw [div_pow, ← pow_mul, div_eq_mul_inv, show 2*(a*m) = 2*m*a by ring]
  have hsq : HasSum (fun j => v j ^ 2) 1 := by
    have h := hpow 2 (by norm_num)
    have hd2 : d^2 = Noyau.hs μ R := Real.sq_sqrt (hs_pos hR hRp).le
    rw [Noyau.cyc_pair μ hk hsym (2*m) (by omega), hd2, div_self (hs_pos hR hRp).ne'] at h
    exact h
  have hne : ∃ j, 0 < v j := by
    by_contra! hzero
    have hz : ∀ j, v j = 0 := fun j => le_antisymm (hzero j) (hv j)
    simp only [hz, zero_pow two_ne_zero] at hsq
    exact one_ne_zero (hsq.unique hasSum_zero)
  obtain ⟨i, hi, hmax⟩ := exists_largest hv one_le_two hsq.summable hne
  have heig (j : J) : kernelFun R μ (b j : X → ℝ) =ᵐ[μ]
      fun x => (v j * d) * (b j : X → ℝ) x := by
    have hf : kernelFun k μ (b j : X → ℝ) =ᵐ[μ] fun x => l j * (b j : X → ℝ) x := by
      filter_upwards [coeFn_kernelCLM k C (kmeas hc) hC0 hCb μ μ (b j),
        Lp.coeFn_smul (l j) (b j)] with x h₁ h₂
      rw [← h₁, hl j, h₂]
      rfl
    have ht := kernelFun_iter hk hf (2*m-1)
    rw [Nat.sub_add_cancel (by omega : 1 ≤ 2*m)] at ht
    simp only [v, div_mul_cancel₀ _ hd.ne']
    exact ht
  have hu := H hR hRp hRs hI b heig hv hsq (hpow 3 (by norm_num)) hi hmax
  refine ⟨l i ^ 2, ?_, ?_, ?_⟩
  · apply sq_pos_of_ne_zero
    intro heq
    simp [v, heq, show 2*m ≠ 0 by omega] at hi
  · intro a ha
    rw [← pow_mul]
    exact le_hasSum (htr (2*a) (by omega)) i fun j _ => by rw [pow_mul]; positivity
  · rw [← div_le_div_iff_of_pos_right (pow_pos hd 3)]
    refine hu.trans_eq ?_
    unfold v
    rw [div_pow, ← mul_div_assoc, ← pow_mul, ← pow_mul, show 2*m*3 = 2*(3*m) by ring]

end Grand.Memory034

end

noncomputable section
namespace Grand.Memory034
open MeasureTheory D4 D4.ChaineHaar D4.MassGap.SlabKernelOperator
open D4.MassGap.SlabTransferAdjoint
open scoped ENNReal

section Tensors
variable {X : Type} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]

/-- Kernel of a rank-one operator in a real Hilbert space. -/
def tensor (g : X → ℝ) (z : X × X) : ℝ := g z.1 * g z.2

private theorem tensor_eq_ae {u v : X → ℝ} (h : u =ᵐ[μ] v) :
    tensor u =ᵐ[μ.prod μ] tensor v := by
  filter_upwards [Measure.quasiMeasurePreserving_fst.ae_eq_comp h,
    Measure.quasiMeasurePreserving_snd.ae_eq_comp h] with z h1 h2
  exact congrArg₂ (· * ·) h1 h2

private theorem tensor_nn {u : X → ℝ} (h : ∀ᵐ x ∂μ, 0 ≤ u x) :
    ∀ᵐ z ∂μ.prod μ, 0 ≤ tensor u z := by
  filter_upwards [Measure.quasiMeasurePreserving_fst.ae h,
    Measure.quasiMeasurePreserving_snd.ae h] with z h1 h2
  exact mul_nonneg h1 h2

private theorem tensor_meas (f : Lp ℝ 2 μ) :
    AEStronglyMeasurable (tensor (f : X → ℝ)) (μ.prod μ) :=
  (Lp.memLp f).aestronglyMeasurable.comp_fst.mul (Lp.memLp f).aestronglyMeasurable.comp_snd

private theorem tensor_pair (f g : Lp ℝ 2 μ) :
    Integrable (fun z => tensor (f : X → ℝ) z * tensor (g : X → ℝ) z) (μ.prod μ) ∧
    (∫ z, tensor (f : X → ℝ) z * tensor (g : X → ℝ) z ∂μ.prod μ) = inner ℝ f g ^ 2 := by
  let a := fun x => (f : X → ℝ) x * (g : X → ℝ) x
  have ha : Integrable a μ := (Lp.memLp f).integrable_mul (Lp.memLp g)
  have heq : (fun z => tensor (f : X → ℝ) z * tensor (g : X → ℝ) z) =
      fun z : X × X => a z.1 * a z.2 := by funext z; unfold tensor a; ring
  rw [heq, integral_prod_mul, real_inner_Lp, pow_two]
  exact ⟨ha.mul_prod ha, rfl⟩

private theorem tensor_two (g h : Lp ℝ 2 μ)
    (hg : ‖g‖ ≤ 1) (hh : ‖h‖ ≤ 1) (hgh : inner ℝ g h = 0) :
    let W := fun z => tensor (g : X → ℝ) z + tensor (h : X → ℝ) z
    Integrable (fun z => W z ^ 2) (μ.prod μ) ∧ (∫ z, W z ^ 2 ∂μ.prod μ) ≤ 2 := by
  dsimp only
  have hgg := tensor_pair g g
  have hhh := tensor_pair h h
  have hgh' := tensor_pair g h
  have ex (p q : ℝ) : (p+q)^2 = p*p + 2*(p*q) + q*q := by ring
  simp only [ex]
  refine ⟨(hgg.1.add (hgh'.1.const_mul 2)).add hhh.1, ?_⟩
  have hadd : Integrable (fun z => tensor (g : X → ℝ) z * tensor (g : X → ℝ) z +
      2 * (tensor (g : X → ℝ) z * tensor (h : X → ℝ) z)) (μ.prod μ) :=
    hgg.1.add (hgh'.1.const_mul 2)
  rw [integral_add hadd hhh.1,
      integral_add hgg.1 (hgh'.1.const_mul 2), integral_const_mul,
      hgg.2, hgh'.2, hhh.2, hgh, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq]
  have hg4 := pow_le_pow_left₀ (norm_nonneg g) hg 4
  have hh4 := pow_le_pow_left₀ (norm_nonneg h) hh 4
  linarith

private theorem kernel_pair034 {R : X → X → ℝ} (hR : Noyau.Borne R)
    {C : ℝ} (hC : 0 ≤ C) (hB : ∀ x y, |R x y| ≤ C) (t : ℝ) (g : Lp ℝ 2 μ) :
    let T := t⁻¹ • kernelCLM R C hR.mes hC hB μ μ
    let K := fun z : X × X => R z.1 z.2 / t
    Integrable (fun z => K z * tensor (g : X → ℝ) z) (μ.prod μ) ∧
      (∫ z, K z * tensor (g : X → ℝ) z ∂μ.prod μ) = inner ℝ (T g) g := by
  dsimp only
  have hg : Integrable (g : X → ℝ) μ := (Lp.memLp g).integrable one_le_two
  have h1 : Integrable (fun z : X × X => (R z.1 z.2 / t) * tensor (g : X → ℝ) z) (μ.prod μ) := by
    have h2 := (hg.mul_prod hg).mul_bdd (c := C) hR.mes.aestronglyMeasurable
      (Filter.Eventually.of_forall fun p => by simpa [Real.norm_eq_abs, Function.uncurry] using hB p.1 p.2)
    apply (h2.div_const t).congr
    filter_upwards with z
    simp only [tensor, Function.uncurry]
    ring
  refine ⟨h1, ?_⟩
  rw [integral_prod _ h1, smul_apply, real_inner_smul_left,
      inner_kernelCLM_left, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  dsimp only
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  unfold tensor
  ring

private theorem spectral_interval {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    {J : Type} (b : HilbertBasis J ℝ H) (T : H →L[ℝ] H) {l : J → ℝ} {s : ℝ}
    (hs : ∀ x y, inner ℝ (T x) y = inner ℝ x (T y))
    (he : ∀ j, T (b j) = l j • b j) (hnn : ∀ j, 0 ≤ l j) (hmax : ∀ j, l j ≤ s)
    (x : H) : 0 ≤ inner ℝ (T x) x ∧ inner ℝ (T x) x ≤ s * ‖x‖^2 := by
  have hp := b.hasSum_inner_mul_inner (T x) x
  have hq := (b.hasSum_inner_mul_inner x x).mul_left s
  rw [real_inner_self_eq_norm_sq] at hq
  refine ⟨hp.nonneg fun j => ?_, hasSum_le (fun j => ?_) hp hq⟩
  · rw [hs, he, inner_smul_right, real_inner_comm (b j) x, mul_assoc]
    exact mul_nonneg (hnn j) (mul_self_nonneg _)
  · rw [hs, he, inner_smul_right, real_inner_comm (b j) x, mul_assoc]
    exact mul_le_mul_of_nonneg_right (hmax j) (mul_self_nonneg _)


/-- Convert a nonnegative test kernel into the two inequalities for a
single excited eigenvalue. The zero tensor also gives the first one. -/
private theorem test_pair {R : X → X → ℝ} (hR : Noyau.Borne R)
    (hpos : ∀ x y, 0 < R x y) (hsym : ∀ x y, R x y = R y x)
    (hI : information (loiCarre μ R) ≤ ENNReal.ofReal 0.034)
    {K : X × X → ℝ} (hK : ∀ z, 0 < K z) (hKs : ∀ z, K z ^ 2 = dens μ R z.1 z.2)
    (T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ)
    (pair : ∀ g : Lp ℝ 2 μ, Integrable (fun z => K z * tensor (g : X → ℝ) z) (μ.prod μ) ∧
       (∫ z, K z * tensor (g : X → ℝ) z ∂μ.prod μ) = inner ℝ (T g) g)
    (f : Lp ℝ 2 μ) (hf : (f : X → ℝ) =ᵐ[μ] fun x => Real.sqrt (densG μ R x))
    {j e : ℝ} (g h : Lp ℝ 2 μ)
    (gp : ∀ᵐ x ∂μ, 0 ≤ g x) (hp : ∀ᵐ x ∂μ, 0 ≤ h x)
    (hg : ‖g‖ ≤ 1) (hh : ‖h‖ ≤ 1) (hgh : inner ℝ g h = 0)
    (hfg : inner ℝ f g ^ 2 + inner ℝ f h ^ 2 ≤ 1)
    (hr : j-e ≤ (inner ℝ (T g) g - inner ℝ f g ^ 2) +
      (inner ℝ (T h) h - inner ℝ f h ^ 2)) :
    2*(1-inner ℝ (T f) f) ≤ 0.034 ∧ 2*(1-inner ℝ (T f) f)+0.13*(j-e)-0.00786 ≤ 0.034 := by
  let F := tensor (fun x => Real.sqrt (densG μ R x))
  let W := fun z => tensor (g : X → ℝ) z + tensor (h : X → ℝ) z
  have hD (x : X) : densD μ R x = densG μ R x := by
    unfold densD densG dens
    exact integral_congr_ae (Filter.Eventually.of_forall fun y => by dsimp; rw [hsym y x])
  have hF (z : X × X) : 0 < F z :=
    mul_pos (Real.sqrt_pos.2 (densG_pos hR hpos _)) (Real.sqrt_pos.2 (densG_pos hR hpos _))
  have hFs (z : X × X) : F z ^ 2 = densG μ R z.1 * densD μ R z.2 := by
    unfold F tensor
    rw [mul_pow, Real.sq_sqrt (densG_pos hR hpos _).le, Real.sq_sqrt (densG_pos hR hpos _).le, hD]
  have hw := tensor_two g h hg hh hgh
  have wp : ∀ᵐ z ∂μ.prod μ, 0 ≤ W z := by
    filter_upwards [tensor_nn gp, tensor_nn hp] with z h1 h2 using add_nonneg h1 h2
  have mW : AEStronglyMeasurable W (μ.prod μ) := (tensor_meas g).add (tensor_meas h)
  have heq : tensor (f : X → ℝ) =ᵐ[μ.prod μ] F := tensor_eq_ae hf
  have ha : (∫ z, K z * F z ∂μ.prod μ) = inner ℝ (T f) f := by
    rw [← (pair f).2]
    exact integral_congr_ae (Filter.EventuallyEq.rfl.mul heq.symm)
  have fpair (u : Lp ℝ 2 μ) :
      Integrable (fun z => F z * tensor (u : X → ℝ) z) (μ.prod μ) ∧
      (∫ z, F z * tensor (u : X → ℝ) z ∂μ.prod μ) = inner ℝ f u ^ 2 := by
    have hc : (fun z => tensor (f : X → ℝ) z * tensor (u : X → ℝ) z) =ᵐ[μ.prod μ]
        fun z => F z * tensor (u : X → ℝ) z := heq.mul Filter.EventuallyEq.rfl
    exact ⟨(tensor_pair f u).1.congr hc, (integral_congr_ae hc.symm).trans (tensor_pair f u).2⟩
  refine information034_loiCarre hR hpos hK hF hKs hFs wp mW hw.1 ha ?_ ?_ hw.2 hI
  · simp only [W, mul_add]
    rw [integral_add (fpair g).1 (fpair h).1, (fpair g).2, (fpair h).2]
    exact hfg
  · have step (u : Lp ℝ 2 μ) :
        Integrable (fun z => (K z-F z) * tensor (u : X → ℝ) z) (μ.prod μ) ∧
        (∫ z, (K z-F z)*tensor (u : X → ℝ) z ∂μ.prod μ) = inner ℝ (T u) u - inner ℝ f u ^ 2 := by
      simp only [sub_mul]
      rw [integral_sub (pair u).1 (fpair u).1, (pair u).2, (fpair u).2]
      exact ⟨(pair u).1.sub (fpair u).1, rfl⟩
    simp only [W, mul_add]
    rw [integral_add (step g).1 (step h).1, (step g).2, (step h).2]
    exact hr


/-- The normalized cubic moment is controlled by one mutual information
test, with no restriction on the multiplicity of the top eigenvalue. -/
theorem normalizedCube {R : X → X → ℝ} (hR : Noyau.Borne R)
    (hpos : ∀ x y, 0 < R x y) (hsym : ∀ x y, R x y = R y x)
    (hI : information (loiCarre μ R) ≤ ENNReal.ofReal 0.034)
    {J : Type} (b : HilbertBasis J ℝ (Lp ℝ 2 μ)) {l : J → ℝ}
    (hl : ∀ j, kernelFun R μ (b j : X → ℝ) =ᵐ[μ]
       fun x => (l j * Real.sqrt (Noyau.hs μ R)) * (b j : X → ℝ) x)
    (hnn : ∀ j, 0 ≤ l j) (hsq : HasSum (fun j => l j ^ 2) 1)
    {t : ℝ} (hcu : HasSum (fun j => l j ^ 3) t)
    {i : J} (hi : 0 < l i) (hmax : ∀ j, l j ≤ l i) :
    t ≤ (1 + (0.1582 : ℝ)^3) * l i ^ 3 := by
  let d := Real.sqrt (Noyau.hs μ R)
  have hz : 0 < Noyau.hs μ R := hs_pos hR hpos
  have hd : 0 < d := Real.sqrt_pos.2 hz
  let K := fun z : X × X => R z.1 z.2 / d
  have hK (z : X × X) : 0 < K z := div_pos (hpos _ _) hd
  have hKs (z : X × X) : K z ^ 2 = dens μ R z.1 z.2 := by
    unfold K dens d
    rw [div_pow, Real.sq_sqrt hz.le]
  let g := fun x => Real.sqrt (densG μ R x)
  have hg (x : X) : g x ^ 2 = densG μ R x := Real.sq_sqrt (densG_pos hR hpos x).le
  have mem : MemLp g 2 μ := by
    apply (memLp_two_iff_integrable_sq ((densG_borne hR).1.sqrt.aestronglyMeasurable)).2
    simpa only [g, Real.sq_sqrt (densG_pos (μ := μ) hR hpos _).le] using densG_integrable (μ := μ) hR
  let f := mem.toLp g
  have f_eq : (f : X → ℝ) =ᵐ[μ] g := mem.coeFn_toLp
  have hf : ‖f‖ = 1 := by
    have h : ‖f‖^2 = 1 := by
      rw [norm_sq_eq_integral, ← densG_integral (μ := μ) hR hpos]
      refine integral_congr_ae ?_
      filter_upwards [f_eq] with x hx
      rw [hx, hg]
    nlinarith [norm_nonneg f]
  obtain ⟨C, hB⟩ := hR.borne
  have hC : 0 ≤ C := by
    obtain ⟨x⟩ := nonempty_of_isProbabilityMeasure μ
    exact (abs_nonneg _).trans (hB x x)
  let A := kernelCLM R C hR.mes hC hB μ μ
  let T := d⁻¹ • A
  have hT (x y : Lp ℝ 2 μ) : inner ℝ (T x) y = inner ℝ x (T y) := by
    have hA := (isSelfAdjoint_kernelCLM_of_symm R C hR.mes hC hB μ hsym).isSymmetric x y
    change inner ℝ (A x) y = inner ℝ x (A y) at hA
    simp only [T, smul_apply, real_inner_smul_left, inner_smul_right, hA]
  have hev (j : J) : T (b j) = l j • b j := by
    have htop : A (b j) = (l j * d) • b j := by
      apply Lp.ext
      filter_upwards [coeFn_kernelCLM R C hR.mes hC hB μ μ (b j), hl j,
        Lp.coeFn_smul (l j * d) (b j)] with x h₁ h₂ h₃
      exact h₁.trans (h₂.trans h₃.symm)
    rw [show T (b j) = d⁻¹ • A (b j) from rfl, htop, smul_smul,
      show d⁻¹ * (l j * d) = l j by field_simp]
  have hb := spectral_interval b T hT hev hnn hmax
  have hsi : l i ^ 2 ≤ 1 := le_hasSum hsq i (fun j _ => sq_nonneg _)
  have hs : l i ≤ 1 := by nlinarith
  obtain ⟨e, he0, he, hrank⟩ := exists_rank_one_bound T f hf hi hs hb
  have ha : inner ℝ (T f) f ≤ l i := by simpa [hf] using (hb f).2
  have test := @test_pair X _ μ _ R hR hpos hsym hI K hK hKs T
    (kernel_pair034 hR hC hB d) f f_eq
  refine cubeSum hnn hsq hcu hi ha he ?_ ?_
  · have zero : ∀ᵐ x ∂μ, 0 ≤ (0 : Lp ℝ 2 μ) x := by
      filter_upwards [Lp.coeFn_zero ℝ 2 μ] with x hx
      exact le_of_eq hx.symm
    exact (test (j := 0) (e := 0) 0 0 zero zero (by simp) (by simp) (by simp) (by simp) (by simp)).1
  · intro j hji
    obtain ⟨p,q,hp,hq,hp1,hq1,hpq,hf2,hpq2⟩ := exists_positive_pair T f (b i) (b j) hf
      (b.orthonormal.1 i) (b.orthonormal.1 j) (b.orthonormal.inner_eq_zero (Ne.symm hji))
      (hev i) (hev j) (hmax j) he0 hrank
    exact (test (j := l j) (e := e) p q hp hq hp1 hq1 hpq hf2 hpq2).2

end Tensors
end Grand.Memory034

end

noncomputable section

open MeasureTheory
open scoped ENNReal

namespace Grand.Memory034
open OneBox4 D4 D4.ChaineHaar D4.ChaineHaar.Haar D4.BoiteWilson

/-- The cubic estimate needed to enter the enlargement theorem.
The argument of iter counts one fewer than the number of transfers. -/
def CubicEntry : Prop :=
  ∀ {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X]
    [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
    {k : X → X → ℝ}, Continuous (Function.uncurry k) →
    (∀ x y, k x y = k y x) → (∀ x y, 0 < k x y) → ∀ {m : ℕ}, 0 < m →
    information (loiCarre μ (Noyau.iter μ k (2*m-1))) ≤ ENNReal.ofReal 0.034 →
    ∃ L : ℝ, 0 < L ∧ (∀ a, 2 ≤ a → L^a ≤ Noyau.cyc μ k (2*a)) ∧
      Noyau.cyc μ k (2*(3*m)) ≤ (1+0.1582^3)*L^(3*m)

theorem cubicEntry_proved : CubicEntry := by
  intro X _ _ _ _ _ μ _ k hc hsym hpos m hm hI
  exact spectrumCube (@normalizedCube X _ μ _) hc hsym hpos hm hI

/-- With n = 4m, the cubic estimate gives the initial state at time 6m
on the same spatial section. -/
theorem une_boite_memoire034
    {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n)
    (hI : information (loiSections β (2*n) (2*n) (2*n) (⟨0, hn⟩ : Fin n)
      ⟨n/2, Nat.div_lt_self hn one_lt_two⟩) ≤ ENNReal.ofReal 0.034) : Conclusions β n := by
  obtain ⟨m, rfl⟩ := h4
  have hm : 0 < m := by omega
  have heq : 4*m = 2*m-1+1 + (2*m-1+1) := by omega
  rw [loiSections_moitie β _ _ _ heq] at hI
  have hcube : CubicEntry := cubicEntry_proved
  unfold CubicEntry at hcube
  obtain ⟨L, hL, low, high⟩ := hcube (noyauT_continu β _ _ _) (noyauT_symm β _ _ _)
    (noyauT_pos β _ _ _) hm hI
  refine entree hβ hm (cube_of_bounds (boites β) hm (by norm_num) hL (fun a ha => ?_) ?_)
  · rw [boite_of_pos β (by omega) (by omega) (by omega) (by omega), ZHaar_cyc]
    exact low a ha
  · rw [boite_of_pos β (by omega) (by omega) (by omega) (by omega), ZHaar_cyc]
    exact high

end Grand.Memory034

end

#print axioms Grand.Memory034.cubicEntry_proved
#print axioms Grand.Memory034.une_boite_memoire034
