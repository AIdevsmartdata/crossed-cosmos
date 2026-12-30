/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

/-! Centred thermal estimate. The auxiliary complex inner product space can
be any Hilbert space of kernels, including L² of a product. No basis,
compactness or finite dimension is required. Inner products are linear
in their second argument. -/
noncomputable section
namespace YM.Thermal
open scoped InnerProductSpace ComplexConjugate
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

def rem (u v : E) : E := v - (inner ℂ u v) • u

lemma rem_sq {u : E} (hu : ‖u‖ = 1) (v : E) :
    ‖rem u v‖ ^ 2 = ‖v‖ ^ 2 - ‖inner ℂ u v‖ ^ 2 := by
  unfold rem
  rw [norm_sub_sq (𝕜 := ℂ), norm_smul, hu, mul_one, inner_smul_right,
    ← inner_conj_symm v u, Complex.mul_conj, Complex.normSq_eq_norm_sq,
    show ∀ z : ℂ, RCLike.re z = z.re from fun _ => rfl, Complex.ofReal_re]
  ring

lemma rem_orth {u : E} (hu : ‖u‖ = 1) (v : E) :
    inner ℂ u (rem u v) = 0 := by
  simp [rem, inner_self_eq_norm_sq_to_K, hu]

/-- First Cauchy inequality. The projection removed from the vacuum
is the *thermal* direction. -/
lemma centered_overlap {A v W : E} (hA : ‖A‖ = 1) (hv : ‖v‖ = 1)
    (hW : inner ℂ A W = 0) :
    ‖inner ℂ v W‖ ^ 2 ≤ (1 - ‖inner ℂ v A‖ ^ 2) * ‖W‖ ^ 2 := by
  have he : inner ℂ (rem A v) W = inner ℂ v W := by
    simp [rem, hW]
  have h := pow_le_pow_left₀ (norm_nonneg (inner ℂ (rem A v) W)) (norm_inner_le_norm (rem A v) W) 2
  rw [he, mul_pow, rem_sq hA, hv, one_pow, ← inner_conj_symm A v,
    Complex.norm_conj] at h
  exact h

/-- Second Cauchy inequality. Here it is the vacuum direction that
is removed from the thermal vector. -/
lemma outer_bound {A v : E} (hA : ‖A‖ = 1) (hv : ‖v‖ = 1) (Y : E) :
    (inner ℂ A Y).re ≤ (star (inner ℂ v A) * inner ℂ v Y).re +
      Real.sqrt ((1 - ‖inner ℂ v A‖ ^ 2) * ‖Y‖ ^ 2) := by
  have h := (Complex.re_le_norm (inner ℂ (rem v A) Y)).trans
    (norm_inner_le_norm (rem v A) Y)
  have he : Real.sqrt ((1 - ‖inner ℂ v A‖ ^ 2) * ‖Y‖ ^ 2) = ‖rem v A‖ * ‖Y‖ := by
    have hh := rem_sq hv A
    rw [hA, one_pow] at hh
    rw [← hh, ← mul_pow, Real.sqrt_sq (by positivity)]
  rw [he, add_comm, ← sub_le_iff_le_add]
  simpa only [rem, inner_sub_left, inner_smul_left, Complex.sub_re, starRingEnd_apply] using h

/-- The diagonal vacuum estimate is the only dynamical input to
the upper bound. Nonnegativity of the full trace is separate. -/
theorem centered_bound {A v W Y : E} {q : ℝ} (hA : ‖A‖ = 1) (hv : ‖v‖ = 1)
    (hW : inner ℂ A W = 0) (hq : q ≤ 1)
    (hdiag : (star (inner ℂ v A) * inner ℂ v Y).re ≤
      q * ‖W‖ ^ 2 + (1-q) * ‖inner ℂ v W‖ ^ 2) :
    (inner ℂ A Y).re ≤
      (q + (1-q)*(1-‖inner ℂ v A‖^2)) * ‖W‖^2 +
      Real.sqrt ((1-‖inner ℂ v A‖^2) * ‖Y‖^2) := by
  refine (outer_bound hA hv Y).trans (add_le_add_left (hdiag.trans ?_) _)
  rw [add_mul, mul_assoc (1-q)]
  exact add_le_add_right (mul_le_mul_of_nonneg_left (centered_overlap hA hv hW)
    (sub_nonneg.mpr hq)) _

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

/-- The gap is a one-step norm bound on the orthogonal complement.
Preservation of the vacuum functional follows from symmetry and T ψ = ψ. -/
structure Gap (T : H →L[ℂ] H) (ψ : H) (r : ℝ) : Prop where
  unit : ‖ψ‖ = 1
  fixed : T ψ = ψ
  leftFixed : ∀ x, inner ℂ ψ (T x) = inner ℂ ψ x
  nonneg : 0 ≤ r
  decay : ∀ x, inner ℂ ψ x = 0 → ‖T x‖ ≤ r * ‖x‖

lemma Gap.power {T : H →L[ℂ] H} {ψ : H} {r : ℝ} (h : Gap T ψ r)
    (s : ℕ) : Gap (T^s) ψ (r^s) := by
  induction s with
  | zero =>
    simp only [pow_zero]
    exact ⟨h.unit, rfl, fun _ => rfl, zero_le_one, fun x _ => by simp⟩
  | succ s ih =>
    rw [pow_succ', pow_succ']
    refine ⟨h.unit, ?_, ?_, mul_nonneg h.nonneg ih.nonneg, ?_⟩
    · change T ((T^s) ψ) = ψ
      rw [ih.fixed, h.fixed]
    · intro x
      exact (h.leftFixed ((T^s) x)).trans (ih.leftFixed x)
    · intro x hx
      rw [mul_assoc]
      exact (h.decay _ ((ih.leftFixed x).trans hx)).trans
        (mul_le_mul_of_nonneg_left (ih.decay x hx) h.nonneg)

lemma Gap.form {T : H →L[ℂ] H} {ψ : H} {r q : ℝ} (h : Gap T ψ r)
    (hr : r ≤ q) (x : H) :
    (inner ℂ x (T x)).re ≤ q * ‖x‖^2 + (1-q)*‖inner ℂ ψ x‖^2 := by
  have he : inner ℂ (rem ψ x) (T (rem ψ x)) =
      inner ℂ x (T x) - (↑(‖inner ℂ ψ x‖^2) : ℂ) := by
    change inner ℂ (x - inner ℂ ψ x • ψ) (T (rem ψ x)) = _
    rw [inner_sub_left,
      inner_smul_left, h.leftFixed, rem_orth h.unit, mul_zero, sub_zero]
    unfold rem
    rw [map_sub, map_smul, h.fixed, inner_sub_right, inner_smul_right,
      ← inner_conj_symm x ψ, Complex.mul_conj, Complex.normSq_eq_norm_sq]
  have hb := (Complex.re_le_norm (inner ℂ (rem ψ x) (T (rem ψ x)))).trans
    ((norm_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_left
      ((h.decay _ (rem_orth h.unit x)).trans (mul_le_mul_of_nonneg_right hr (norm_nonneg _)))
      (norm_nonneg _)))
  rw [he, Complex.sub_re, Complex.ofReal_re, mul_left_comm, ← sq, rem_sq h.unit] at hb
  linarith

/-- In a kernel space put A = T^(M/2)/√Z, v = |ψ⟩⟨ψ|,
W = X T^(M/2-w)/√Z, Y = T^(M/2-2w-s) X* T^s X/√Z.
Then x = W ψ. The diagonal compression identity is the only input
involving the insertion and the time evolution together.
Positivity can be supplied by a squared kernel norm. -/
theorem thermal {T : H →L[ℂ] H} {ψ x : H} {r q ε C₀ C K : ℝ} {s : ℕ}
    (h : Gap T ψ r) (hr : r^s ≤ q) (hq : q ≤ 1)
    {A v W Y : E} (hA : ‖A‖ = 1) (hv : ‖v‖ = 1)
    (hW : inner ℂ A W = 0)
    (hx : ‖x‖ ≤ ‖W‖) (hcomp : inner ℂ ψ x = inner ℂ v W)
    (hdiag : (star (inner ℂ v A) * inner ℂ v Y).re = (inner ℂ x ((T^s) x)).re)
    (he : ε = 1 - ‖inner ℂ v A‖^2)
    (hzero : C₀ = ‖W‖^2) (hk : K = ‖Y‖^2)
    (hc : C = (inner ℂ A Y).re) (hp : 0 ≤ C) :
    0 ≤ C ∧ C ≤ (q + (1-q)*ε) * C₀ + Real.sqrt (ε*K) := by
  refine ⟨hp, ?_⟩
  rw [hc,he,hzero,hk]
  apply centered_bound hA hv hW hq
  rw [hdiag, ← hcomp]
  refine ((h.power s).form hr x).trans ?_
  exact add_le_add_left (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) hx 2)
    ((h.power s).nonneg.trans hr)) _

#print axioms thermal

open Filter Topology

/-- At fixed volume the measured moments may converge on the whole
sequence, even if the transfer estimates only hold on a cofinal set.
The defect e is an upper bound and need not be the actual thermal weight. -/
theorem row_limit {ι : Type*} {l : Filter ι} [l.NeBot]
    {C C₀ K ε : ι → ℝ} {a b k e q : ℝ} (hq : q ≤ 1)
    (hc : Tendsto C l (𝓝 a)) (hz : Tendsto C₀ l (𝓝 b)) (hk : Tendsto K l (𝓝 k))
    (hf : ∃ᶠ i in l, ε i ≤ e ∧ 0 ≤ C₀ i ∧ 0 ≤ K i ∧ 0 ≤ C i ∧
      C i ≤ (q + (1-q)*ε i) * C₀ i + Real.sqrt (ε i*K i)) :
    0 ≤ a ∧ a ≤ (q + (1-q)*e) * b + Real.sqrt (e*k) := by
  have ht : Tendsto (fun i => (q + (1-q)*e) * C₀ i + Real.sqrt (e*K i)) l
      (𝓝 ((q + (1-q)*e) * b + Real.sqrt (e*k))) :=
    (hz.const_mul _).add (Real.continuous_sqrt.continuousAt.tendsto.comp (hk.const_mul _))
  constructor
  · by_contra! h
    obtain ⟨i,hi,hl⟩ := (hf.and_eventually (hc.eventually (gt_mem_nhds h))).exists
    exact (not_lt.mpr hi.2.2.2.1) hl
  · by_contra! h
    obtain ⟨i,⟨he,hz',hk',_,hu⟩,hl⟩ := (hf.and_eventually (ht.eventually_lt hc h)).exists
    apply (not_lt.mpr (hu.trans ?_)) hl
    exact add_le_add (mul_le_mul_of_nonneg_right
      (add_le_add_right (mul_le_mul_of_nonneg_left he (sub_nonneg.mpr hq)) _) hz')
      (Real.sqrt_le_sqrt (mul_le_mul_of_nonneg_right he hk'))

/-- At fixed separation no bound uniform in separation is required on K. -/
theorem volume_limit {ι : Type*} {l : Filter ι} [l.NeBot]
    {C C₀ K e : ι → ℝ} {a b k q : ℝ}
    (hc : Tendsto C l (𝓝 a)) (hz : Tendsto C₀ l (𝓝 b)) (hk : Tendsto K l (𝓝 k))
    (he : Tendsto e l (𝓝 0))
    (hf : ∃ᶠ i in l, 0 ≤ C i ∧ C i ≤ (q + (1-q)*e i) * C₀ i + Real.sqrt (e i*K i)) :
    0 ≤ a ∧ a ≤ q*b := by
  have ht : Tendsto (fun i => (q + (1-q)*e i) * C₀ i + Real.sqrt (e i*K i)) l (𝓝 (q*b)) := by
    simpa using (((he.const_mul (1-q)).const_add q).mul hz).add
      (Real.continuous_sqrt.continuousAt.tendsto.comp (he.mul hk))
  constructor
  · by_contra! h
    obtain ⟨i,hi,hl⟩ := (hf.and_eventually (hc.eventually (gt_mem_nhds h))).exists
    exact (not_lt.mpr hi.1) hl
  · by_contra! h
    obtain ⟨i,hi,hl⟩ := (hf.and_eventually (ht.eventually_lt hc h)).exists
    exact (not_lt.mpr hi.2) hl

#print axioms row_limit
#print axioms volume_limit

/-- Kernel version. The map F evaluates a Hilbert–Schmidt operator on ψ.
U is the uncentred kernel weighted on the right, and X is the centred
insertion (before weighting). Only the vacuum columns of U and Y need
to be computed. The upper estimate does not need positivity of T.
Taking the OS limit supplies positivity independently. -/
theorem column_bound [CompleteSpace H]
    {T : H →L[ℂ] H} {ψ : H} {r q : ℝ} {s : ℕ}
    (h : Gap T ψ r) (hr : r^s ≤ q) (hq : q ≤ 1)
    {A v : E} (hA : ‖A‖ = 1) (hv : ‖v‖ = 1)
    (F : E →L[ℂ] H) (hF : ∀ B, ‖F B‖ ≤ ‖B‖)
    (hpair : ∀ B, inner ℂ ψ (F B) = inner ℂ v B)
    (U Y : E) (X : H →L[ℂ] H) (d : ℕ)
    (hw : F (rem A U) = (inner ℂ v A) • X ψ)
    (hy : F Y = (T^d) (X.adjoint ((T^s) (F (rem A U))))) :
    (inner ℂ A Y).re ≤
      (q + (1-q)*(1-‖inner ℂ v A‖^2)) * ‖rem A U‖^2 +
      Real.sqrt ((1-‖inner ℂ v A‖^2) * ‖Y‖^2) := by
  refine centered_bound hA hv (rem_orth hA U) hq ?_
  have hdiag : star (inner ℂ v A) * inner ℂ v Y =
      inner ℂ (F (rem A U)) ((T^s) (F (rem A U))) := by
    rw [← hpair Y, hy, (h.power d).leftFixed,
      ContinuousLinearMap.adjoint_inner_right, hw, inner_smul_left, starRingEnd_apply]
  rw [hdiag, ← hpair (rem A U)]
  refine ((h.power s).form hr _).trans ?_
  exact add_le_add_left (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) (hF _) 2)
    ((h.power s).nonneg.trans hr)) _

/-- The measured excess over the vacuum bounds the thermal weight. -/
lemma defect_le {A v : E} {Z e : ℝ} (hZ : 1 ≤ Z) (hz : Z - 1 ≤ e)
    (h : ‖inner ℂ v A‖^2 = Z⁻¹) : 1 - ‖inner ℂ v A‖^2 ≤ e := by
  rw [h]
  refine le_trans ?_ hz
  have hp : 0 < Z := by linarith
  rw [sub_le_comm, ← one_div, le_div_iff₀ hp]
  nlinarith [sq_nonneg (Z-1)]
#print axioms column_bound
#print axioms defect_le
end YM.Thermal
