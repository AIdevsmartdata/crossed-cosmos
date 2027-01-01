import Mathlib

/-! Module F1: geometry on the unit quaternions. -/

open Real

namespace YM.MK

abbrev Q := Quaternion ℝ

/-- Unit imaginary quaternion. -/
structure UnitIm (X : Q) : Prop where
  re : X.re = 0
  norm : ‖X‖ = 1

/-- `cos t + sin t • X`, the one-parameter subgroup `exp (t X)`. -/
noncomputable def rot (X : Q) (t : ℝ) : Q := ((Real.cos t : ℝ) : Q) + Real.sin t • X

/-- Depends only on the real part on the unit sphere (equivalently: central). -/
def Central (f : Q → ℝ) : Prop := ∀ p q : Q, ‖p‖ = 1 → ‖q‖ = 1 → p.re = q.re → f p = f q

/-- The class of functions used by the recursion. -/
structure Adm (f : Q → ℝ) : Prop where
  smooth : ContDiff ℝ 2 f
  pos : ∀ q : Q, ‖q‖ = 1 → 0 < f q
  central : Central f

/-- `-D_X² log f (V)`. -/
noncomputable def Hs (f : Q → ℝ) (V X : Q) : ℝ :=
  -deriv (deriv (fun t => Real.log (f (V * rot X t)))) 0

/-- `-D² log f ≤ J` everywhere. -/
def Stiff (f : Q → ℝ) (J : ℝ) : Prop := ∀ V X : Q, ‖V‖ = 1 → UnitIm X → Hs f V X ≤ J

/-- Squared norm of the imaginary part of `W` orthogonal to `X`. -/
noncomputable def Ft (X W : Q) : ℝ := 1 - W.re ^ 2 - (W * X).re ^ 2

lemma sum_sq (q : Q) : q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 = ‖q‖ ^ 2 := by
  rw [← Quaternion.normSq_def', Quaternion.normSq_eq_norm_mul_self, sq]

lemma norm_one_iff (q : Q) : ‖q‖ = 1 ↔ q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 = 1 := by
  rw [sum_sq]
  constructor
  · intro h; rw [h, one_pow]
  · intro h; exact (pow_eq_one_iff_of_nonneg (norm_nonneg q) two_ne_zero).1 h

lemma UnitIm.sum {X : Q} (hX : UnitIm X) : X.imI ^ 2 + X.imJ ^ 2 + X.imK ^ 2 = 1 := by
  have h := (norm_one_iff X).1 hX.norm
  rw [hX.re] at h
  linarith

lemma rot_re {X : Q} (hX : UnitIm X) (t : ℝ) : (rot X t).re = Real.cos t := by
  simp [rot, hX.re]

lemma norm_rot {X : Q} (hX : UnitIm X) (t : ℝ) : ‖rot X t‖ = 1 := by
  rw [norm_one_iff]
  simp [rot, hX.re]
  linear_combination (Real.sin t) ^ 2 * hX.sum + Real.cos_sq_add_sin_sq t

lemma rot_zero (X : Q) : rot X 0 = 1 := by simp [rot]

lemma mul_rot_re (V X : Q) (t : ℝ) :
    (V * rot X t).re = V.re * Real.cos t + (V * X).re * Real.sin t := by
  simp only [rot, mul_add, Quaternion.mul_coe_eq_smul, mul_smul_comm, Quaternion.re_add,
    Quaternion.re_smul, smul_eq_mul]
  ring

lemma rot_add {X : Q} (hX : UnitIm X) (s t : ℝ) : rot X s * rot X t = rot X (s + t) := by
  have h := hX.sum
  refine QuaternionAlgebra.ext ?_ ?_ ?_ ?_
  · simp [rot, hX.re, Real.cos_add]
    linear_combination (-(Real.sin s * Real.sin t)) * h
  · simp [rot, hX.re, Real.sin_add]; ring
  · simp [rot, hX.re, Real.sin_add]; ring
  · simp [rot, hX.re, Real.sin_add]; ring

lemma contDiff_rot (X : Q) {n : ℕ∞} : ContDiff ℝ n (rot X) := by
  have h1 : ContDiff ℝ n (fun t : ℝ => ((Real.cos t : ℝ) : Q)) := by
    have : (fun t : ℝ => ((Real.cos t : ℝ) : Q)) = fun t => Real.cos t • (1 : Q) := by
      funext t; rw [← Quaternion.coe_mul_eq_smul, mul_one]
    rw [this]
    exact Real.contDiff_cos.smul contDiff_const
  exact h1.add (Real.contDiff_sin.smul contDiff_const)

lemma re_sq_add_le {V X : Q} (hV : ‖V‖ = 1) (hX : UnitIm X) : V.re ^ 2 + (V * X).re ^ 2 ≤ 1 := by
  have h1 := (norm_one_iff V).1 hV
  have h2 := hX.sum
  have h3 : (V * X).re = -(V.imI * X.imI + V.imJ * X.imJ + V.imK * X.imK) := by
    simp [hX.re]; ring
  have h4 : (V.imI * X.imI + V.imJ * X.imJ + V.imK * X.imK) ^ 2
      ≤ (V.imI ^ 2 + V.imJ ^ 2 + V.imK ^ 2) * (X.imI ^ 2 + X.imJ ^ 2 + X.imK ^ 2) := by
    nlinarith [sq_nonneg (V.imI * X.imJ - V.imJ * X.imI), sq_nonneg (V.imI * X.imK - V.imK * X.imI),
      sq_nonneg (V.imJ * X.imK - V.imK * X.imJ)]
  rw [h2, mul_one] at h4
  rw [h3, neg_sq]
  linarith

lemma Ft_nonneg {W X : Q} (hW : ‖W‖ = 1) (hX : UnitIm X) : 0 ≤ Ft X W := by
  have := re_sq_add_le hW hX
  unfold Ft; linarith

/-- Reference unit imaginary. -/
def qI : Q := ⟨0, 1, 0, 0⟩

lemma unitIm_qI : UnitIm qI := ⟨rfl, by rw [norm_one_iff]; simp [qI]⟩

/-- Radial potential. -/
noncomputable def qpot (f : Q → ℝ) (r : ℝ) : ℝ := -Real.log (f (rot qI r))

lemma contDiff_qpot {f : Q → ℝ} (hf : Adm f) : ContDiff ℝ 2 (qpot f) :=
  ((hf.smooth.comp (contDiff_rot qI)).log
    (fun r => (hf.pos _ (norm_rot unitIm_qI r)).ne')).neg

lemma log_eq_qpot {f : Q → ℝ} (hf : Adm f) {V : Q} (hV : ‖V‖ = 1) :
    Real.log (f V) = -qpot f (Real.arccos V.re) := by
  have h1 := (norm_one_iff V).1 hV
  have h2 : V.re ^ 2 ≤ 1 := by nlinarith [sq_nonneg V.imI, sq_nonneg V.imJ, sq_nonneg V.imK]
  have h3 := abs_le.1 (show |V.re| ≤ 1 by
    exact (pow_le_one_iff_of_nonneg (abs_nonneg _) two_ne_zero).1 (by rwa [sq_abs]))
  have : f V = f (rot qI (Real.arccos V.re)) :=
    hf.central _ _ hV (norm_rot unitIm_qI _)
      (by rw [rot_re unitIm_qI, Real.cos_arccos h3.1 h3.2])
  simp [qpot, this]

lemma deriv_qpot_zero {f : Q → ℝ} (hf : Adm f) : deriv (qpot f) 0 = 0 := by
  have he : (fun r => qpot f (-r)) = qpot f := by
    funext r
    unfold qpot
    rw [hf.central _ (rot qI r) (norm_rot unitIm_qI _) (norm_rot unitIm_qI _)
      (by rw [rot_re unitIm_qI, rot_re unitIm_qI, Real.cos_neg])]
  have h := deriv_comp_neg (f := qpot f) (x := (0 : ℝ))
  rw [he, neg_zero] at h
  linarith

lemma deriv_qpot_pi {f : Q → ℝ} (hf : Adm f) : deriv (qpot f) π = 0 := by
  have he : (fun r => qpot f (2 * π - r)) = qpot f := by
    funext r
    unfold qpot
    rw [hf.central _ (rot qI r) (norm_rot unitIm_qI _) (norm_rot unitIm_qI _)
      (by rw [rot_re unitIm_qI, rot_re unitIm_qI, Real.cos_two_pi_sub])]
  have h := deriv_comp_const_sub (f := qpot f) (a := 2 * π) (x := π)
  rw [he, show 2 * π - π = π by ring] at h
  linarith

lemma differentiable_qpot {f : Q → ℝ} (hf : Adm f) : Differentiable ℝ (qpot f) :=
  (contDiff_qpot hf).differentiable (by norm_num)

lemma differentiable_deriv_qpot {f : Q → ℝ} (hf : Adm f) : Differentiable ℝ (deriv (qpot f)) := by
  have h : ContDiff ℝ (1 + 1) (qpot f) := by
    simpa [one_add_one_eq_two] using contDiff_qpot hf
  exact (contDiff_succ_iff_deriv.1 h).2.2.differentiable (by norm_num)

lemma deriv2_qpot_le {f : Q → ℝ} {J : ℝ} (hf : Adm f) (hJ : Stiff f J) (r : ℝ) :
    deriv (deriv (qpot f)) r ≤ J := by
  have h := hJ (rot qI r) qI (norm_rot unitIm_qI r) unitIm_qI
  have he : (fun t => Real.log (f (rot qI r * rot qI t))) = fun t => -qpot f (r + t) := by
    funext t; rw [rot_add unitIm_qI]; simp [qpot]
  have h1 : deriv (fun t => -qpot f (r + t)) = fun t => -deriv (qpot f) (r + t) := by
    funext t
    rw [deriv.fun_neg, deriv_comp_const_add]
  unfold Hs at h
  rw [he, h1, deriv.fun_neg, deriv_comp_const_add, neg_neg, add_zero] at h
  exact h

lemma monotone_aux {f : Q → ℝ} {J : ℝ} (hf : Adm f) (hJ : Stiff f J) :
    Monotone (fun r => J * r - deriv (qpot f) r) := by
  have hd : ∀ r, HasDerivAt (fun r => J * r - deriv (qpot f) r)
      (J - deriv (deriv (qpot f)) r) r := by
    intro r
    have := ((hasDerivAt_id r).const_mul J).sub (differentiable_deriv_qpot hf r).hasDerivAt
    simp only [mul_one, id_eq] at this
    exact this
  refine monotone_of_deriv_nonneg (fun r => (hd r).differentiableAt) (fun r => ?_)
  rw [(hd r).deriv]
  linarith [deriv2_qpot_le hf hJ r]

/-- `u cos u ≤ sin u - sin³ u / 3` on `[0, π]`. -/
lemma mul_cos_le {u : ℝ} (h0 : 0 ≤ u) (h1 : u ≤ π) :
    u * Real.cos u ≤ Real.sin u - Real.sin u ^ 3 / 3 := by
  set g : ℝ → ℝ := fun u => Real.sin u - Real.sin u ^ 3 / 3 - u * Real.cos u with hg
  have hd : ∀ x, HasDerivAt g (Real.sin x * (x - Real.sin x * Real.cos x)) x := by
    intro x
    have := ((Real.hasDerivAt_sin x).sub (((Real.hasDerivAt_sin x).pow 3).div_const 3)).sub
      ((hasDerivAt_id x).mul (Real.hasDerivAt_cos x))
    refine this.congr_deriv ?_
    simp only [id_eq]
    push_cast
    linear_combination (-(Real.cos x)) * Real.sin_sq_add_cos_sq x
      + (Real.cos x) * Real.sin_sq_add_cos_sq x - 0 * Real.sin_sq_add_cos_sq x
  have hm : MonotoneOn g (Set.Icc 0 π) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc 0 π)
      (fun x _ => (hd x).continuousAt.continuousWithinAt)
      (fun x _ => (hd x).differentiableAt.differentiableWithinAt) (fun x hx => ?_)
    rw [interior_Icc] at hx
    rw [(hd x).deriv]
    have hs : 0 ≤ Real.sin x := Real.sin_nonneg_of_nonneg_of_le_pi hx.1.le hx.2.le
    have h2 : Real.sin (2 * x) ≤ 2 * x := Real.sin_le (by linarith [hx.1])
    rw [Real.sin_two_mul] at h2
    exact mul_nonneg hs (by linarith)
  have := hm (Set.left_mem_Icc.2 Real.pi_nonneg) ⟨h0, h1⟩ h0
  simp [hg] at this
  linarith

lemma deriv_qpot_cos_le {f : Q → ℝ} {J : ℝ} (hf : Adm f) (hJ : Stiff f J) (hJ0 : 0 ≤ J)
    {r : ℝ} (h0 : 0 ≤ r) (h1 : r ≤ π) :
    deriv (qpot f) r * Real.cos r ≤ J * (Real.sin r - Real.sin r ^ 3 / 3) := by
  have hm := monotone_aux hf hJ
  rcases le_total r (π / 2) with h | h
  · have hb : deriv (qpot f) r ≤ J * r := by
      have := hm h0
      simp [deriv_qpot_zero hf] at this
      linarith
    have hc : 0 ≤ Real.cos r :=
      Real.cos_nonneg_of_mem_Icc ⟨by linarith [Real.pi_nonneg], h⟩
    calc deriv (qpot f) r * Real.cos r ≤ J * r * Real.cos r := mul_le_mul_of_nonneg_right hb hc
      _ = J * (r * Real.cos r) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left (mul_cos_le h0 h1) hJ0
  · have hb : -deriv (qpot f) r ≤ J * (π - r) := by
      have := hm h1
      simp only [deriv_qpot_pi hf, sub_zero] at this
      linarith
    have hc : 0 ≤ Real.cos (π - r) :=
      Real.cos_nonneg_of_mem_Icc ⟨by linarith [Real.pi_nonneg], by linarith⟩
    have h2 := mul_cos_le (u := π - r) (by linarith) (by linarith)
    rw [Real.sin_pi_sub] at h2
    calc deriv (qpot f) r * Real.cos r = -deriv (qpot f) r * Real.cos (π - r) := by
          rw [Real.cos_pi_sub]; ring
      _ ≤ J * (π - r) * Real.cos (π - r) := mul_le_mul_of_nonneg_right hb hc
      _ = J * ((π - r) * Real.cos (π - r)) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left h2 hJ0

/-- **F1.** The transverse curvature is missing at the maximum. -/
theorem Hs_le_sub {f : Q → ℝ} {J : ℝ} (hf : Adm f) (hJ : Stiff f J) (hJ0 : 0 ≤ J)
    {W X : Q} (hW : ‖W‖ = 1) (hX : UnitIm X) : Hs f W X ≤ J - J / 3 * Ft X W := by
  have hab := re_sq_add_le hW hX
  set a := W.re with ha
  set b := (W * X).re with hb
  have hF : Ft X W = 1 - a ^ 2 - b ^ 2 := rfl
  rcases eq_or_lt_of_le (show a ^ 2 ≤ 1 by nlinarith [sq_nonneg b]) with h1 | h1
  · have hb0 : b ^ 2 = 0 := le_antisymm (by linarith) (sq_nonneg b)
    rw [hF, h1, hb0]
    simpa using hJ W X hW hX
  set x : ℝ → ℝ := fun t => a * Real.cos t + b * Real.sin t with hx
  set x' : ℝ → ℝ := fun t => -(a * Real.sin t) + b * Real.cos t with hx'
  have hdx : ∀ t, HasDerivAt x (x' t) t := by
    intro t
    have := ((Real.hasDerivAt_cos t).const_mul a).add ((Real.hasDerivAt_sin t).const_mul b)
    refine this.congr_deriv ?_
    simp [hx']
  have hdx' : ∀ t, HasDerivAt x' (-x t) t := by
    intro t
    have := (((Real.hasDerivAt_sin t).const_mul a).neg).add ((Real.hasDerivAt_cos t).const_mul b)
    refine this.congr_deriv ?_
    simp [hx]; ring
  have hx0 : x 0 = a := by simp [hx]
  have hx'0 : x' 0 = b := by simp [hx']
  set s := Real.sqrt (1 - a ^ 2) with hs
  have hs0 : 0 < s := Real.sqrt_pos.2 (by linarith)
  have hs2 : s ^ 2 = 1 - a ^ 2 := Real.sq_sqrt (by linarith)
  have hev : ∀ᶠ t in nhds (0 : ℝ), x t ^ 2 < 1 := by
    have hc : Continuous fun t => x t ^ 2 := by
      have : Continuous x := continuous_iff_continuousAt.2 fun t => (hdx t).continuousAt
      exact this.pow 2
    exact hc.continuousAt.eventually_lt_const (by show x 0 ^ 2 < 1; rw [hx0]; exact h1)
  have he : (fun t => Real.log (f (W * rot X t))) = fun t => -qpot f (Real.arccos (x t)) := by
    funext t
    rw [log_eq_qpot hf (by rw [norm_mul, hW, norm_rot hX, one_mul]), mul_rot_re]
  set R' : ℝ → ℝ := fun t => -(x' t / Real.sqrt (1 - x t ^ 2)) with hR'
  have hdR : ∀ t, x t ^ 2 < 1 → HasDerivAt (fun t => Real.arccos (x t)) (R' t) t := by
    intro t ht
    have h2 := abs_lt.1 ((sq_lt_one_iff_abs_lt_one (x t)).1 ht)
    have := (Real.hasDerivAt_arccos h2.1.ne' h2.2.ne).comp t (hdx t)
    refine this.congr_deriv ?_
    simp [hR']; ring
  have hd1 : deriv (fun t => -qpot f (Real.arccos (x t)))
      =ᶠ[nhds 0] fun t => -(deriv (qpot f) (Real.arccos (x t)) * R' t) := by
    filter_upwards [hev] with t ht
    exact (((differentiable_qpot hf _).hasDerivAt.comp t (hdR t ht)).neg).deriv
  have hsq : HasDerivAt (fun t => Real.sqrt (1 - x t ^ 2)) (-(a * b) / s) 0 := by
    have := (((hdx 0).pow 2).const_sub 1).sqrt (by simp [hx0]; linarith)
    refine this.congr_deriv ?_
    simp only [Pi.pow_apply, hx0, hx'0, ← hs]
    push_cast
    field_simp
  have hR'0 : R' 0 = -(b / s) := by simp [hR', hx0, hx'0, ← hs]
  have hdR' : HasDerivAt R' (a / s - a * b ^ 2 / s ^ 3) 0 := by
    have := ((hdx' 0).div hsq (by simp [hx0, ← hs, hs0.ne'])).neg
    refine this.congr_deriv ?_
    simp only [hx0, hx'0, ← hs]
    field_simp
    ring
  have h0 : x 0 ^ 2 < 1 := by rw [hx0]; exact h1
  have hd2 : HasDerivAt (fun t => -(deriv (qpot f) (Real.arccos (x t)) * R' t))
      (-(deriv (deriv (qpot f)) (Real.arccos a) * R' 0 * R' 0
        + deriv (qpot f) (Real.arccos a) * (a / s - a * b ^ 2 / s ^ 3))) 0 := by
    have := (((differentiable_deriv_qpot hf _).hasDerivAt.comp 0 (hdR 0 h0)).mul hdR').neg
    refine this.congr_deriv ?_
    simp [hx0]
  have hH : Hs f W X = deriv (deriv (qpot f)) (Real.arccos a) * (b / s) ^ 2
      + deriv (qpot f) (Real.arccos a) * (a / s - a * b ^ 2 / s ^ 3) := by
    unfold Hs
    rw [he, hd1.deriv_eq, hd2.deriv, hR'0]
    ring
  set r := Real.arccos a with hr
  have ha' := abs_lt.1 ((sq_lt_one_iff_abs_lt_one a).1 h1)
  have hcos : Real.cos r = a := Real.cos_arccos ha'.1.le ha'.2.le
  have hsin : Real.sin r = s := Real.sin_arccos a
  have hq1 := deriv_qpot_cos_le hf hJ hJ0 (r := r) (Real.arccos_nonneg a) (Real.arccos_le_pi a)
  rw [hcos, hsin] at hq1
  have hq2 := deriv2_qpot_le hf hJ r
  have hFs : 0 ≤ (s ^ 2 - b ^ 2) / s ^ 2 := div_nonneg (by linarith) (sq_nonneg s)
  have hsplit : deriv (qpot f) r * (a / s - a * b ^ 2 / s ^ 3)
      = (deriv (qpot f) r * a / s) * ((s ^ 2 - b ^ 2) / s ^ 2) := by
    field_simp
  have hq3 : deriv (qpot f) r * a / s ≤ J * (1 - s ^ 2 / 3) := by
    rw [div_le_iff₀ hs0]
    refine hq1.trans (le_of_eq ?_)
    ring
  rw [hH, hsplit, hF]
  calc _ ≤ J * (b / s) ^ 2 + J * (1 - s ^ 2 / 3) * ((s ^ 2 - b ^ 2) / s ^ 2) :=
        add_le_add (mul_le_mul_of_nonneg_right hq2 (sq_nonneg _))
          (mul_le_mul_of_nonneg_right hq3 hFs)
    _ = J - J / 3 * (s ^ 2 - b ^ 2) := by field_simp; ring
    _ = J - J / 3 * (1 - a ^ 2 - b ^ 2) := by rw [hs2]

#print axioms Hs_le_sub

end YM.MK
