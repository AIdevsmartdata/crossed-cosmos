import WeakSpatialGap.SU2Torus

/-!
# Linear mixing time, file 1: two facts on SU(2)

* `½tr(r g) + ½tr(r⁻¹ g) = 2 · ½tr(r) · ½tr(g)` (Cayley–Hamilton: `r + r⁻¹` is a scalar);
* every matrix `g` of SU(2) has, for every `t ≥ 1`, a root `r` with `r ^ t = g` and
  `1 - ½tr(r) ≤ 5 / t²`. It is the rotation about the axis of `g` with angle `θ / t`.
-/

set_option linter.unusedSectionVars false

open scoped BigOperators ComplexOrder

noncomputable section
namespace UniformGapTorus

local notation "M2" => Matrix (Fin 2) (Fin 2) ℂ

/-! ### Cayley–Hamilton -/

theorem star_mul_self_SU2 (g : SU2) : star (g : M2) * (g : M2) = 1 :=
  (Unitary.mem_iff.1 (Matrix.mem_specialUnitaryGroup_iff.1 g.2).1).1

theorem mul_star_self_SU2 (g : SU2) : (g : M2) * star (g : M2) = 1 :=
  (Unitary.mem_iff.1 (Matrix.mem_specialUnitaryGroup_iff.1 g.2).1).2

theorem star_eq_adjugate (g : SU2) : star (g : M2) = Matrix.adjugate (g : M2) := by
  have h := Matrix.mem_specialUnitaryGroup_iff.1 g.2
  have h2 : (g : M2) * Matrix.adjugate (g : M2) = 1 := by rw [Matrix.mul_adjugate, h.2, one_smul]
  calc star (g : M2) = star (g : M2) * ((g : M2) * Matrix.adjugate (g : M2)) := by
        rw [h2, mul_one]
    _ = _ := by rw [← mul_assoc, star_mul_self_SU2, one_mul]

/-- The trace of a matrix of SU(2) is real. -/
theorem trace_SU2 (g : SU2) : Matrix.trace (g : M2) = ((2 * halfTrace g : ℝ) : ℂ) := by
  have h : star (Matrix.trace (g : M2)) = Matrix.trace (g : M2) := by
    rw [← Matrix.trace_conjTranspose, ← Matrix.star_eq_conjTranspose, star_eq_adjugate,
      Matrix.adjugate_fin_two, Matrix.trace_fin_two, Matrix.trace_fin_two]
    simp [add_comm]
  have h2 := Complex.conj_eq_iff_re.1 h
  rw [← h2]
  congr 1
  unfold halfTrace
  ring

/-- `g + g⁻¹` is the scalar `2 · ½tr(g)`. -/
theorem add_star_SU2 (g : SU2) :
    (g : M2) + star (g : M2) = ((2 * halfTrace g : ℝ) : ℂ) • (1 : M2) := by
  rw [← trace_SU2, star_eq_adjugate, Matrix.adjugate_fin_two, Matrix.trace_fin_two]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [add_comm]

/-- The addition formula of the half trace. -/
theorem halfTrace_two_point (r g : SU2) :
    halfTrace (r * g) + halfTrace (r⁻¹ * g) = 2 * halfTrace r * halfTrace g := by
  have h : Matrix.trace (((r : M2) + star (r : M2)) * (g : M2)) =
      ((2 * halfTrace r : ℝ) : ℂ) * Matrix.trace (g : M2) := by
    rw [add_star_SU2, Matrix.smul_mul, one_mul, Matrix.trace_smul, smul_eq_mul]
  have h2 := congrArg Complex.re h
  rw [add_mul, Matrix.trace_add, Complex.add_re, Complex.re_ofReal_mul] at h2
  unfold halfTrace at h2 ⊢
  rw [Submonoid.coe_mul, Submonoid.coe_mul, coe_inv_SU2]
  linarith

/-! ### Rotations about a fixed axis -/

/-- `cos s + sin s · J`, where `J` is an axis: `J² = -1`. -/
def rot (J : M2) (s : ℝ) : M2 := ((Real.cos s : ℝ) : ℂ) • (1 : M2) + ((Real.sin s : ℝ) : ℂ) • J

theorem rot_zero (J : M2) : rot J 0 = 1 := by simp [rot]

theorem rot_add {J : M2} (hJ : J * J = -1) (s s' : ℝ) : rot J (s + s') = rot J s * rot J s' := by
  unfold rot
  rw [Real.cos_add, Real.sin_add]
  simp only [add_mul, mul_add, Matrix.smul_mul, Matrix.mul_smul, one_mul, mul_one, hJ, smul_neg,
    smul_smul]
  push_cast
  module

theorem rot_pow {J : M2} (hJ : J * J = -1) (s : ℝ) (t : ℕ) : rot J s ^ t = rot J (t * s) := by
  induction t with
  | zero => simp [rot_zero]
  | succ t ih => rw [pow_succ, ih, ← rot_add hJ]; congr 1; push_cast; ring

theorem star_rot {J : M2} (hs : star J = -J) (s : ℝ) : star (rot J s) = rot J (-s) := by
  unfold rot
  rw [star_add, star_smul, star_smul, star_one, hs, Real.cos_neg, Real.sin_neg]
  simp only [Complex.star_def, Complex.conj_ofReal, smul_neg, Complex.ofReal_neg, neg_smul]

theorem det_rot {J : M2} (hJ : J * J = -1) (ht : Matrix.trace J = 0) (s : ℝ) :
    Matrix.det (rot J s) = 1 := by
  have h1 : J 0 0 * J 0 0 + J 0 1 * J 1 0 = -1 := by
    have := congrFun (congrFun hJ 0) 0
    simpa [Matrix.mul_apply, Fin.sum_univ_two] using this
  have h2 : J 1 1 = -J 0 0 := by
    rw [Matrix.trace_fin_two] at ht
    linear_combination ht
  have h3 : ((Real.cos s : ℝ) : ℂ) ^ 2 + ((Real.sin s : ℝ) : ℂ) ^ 2 = 1 := by
    have := Real.cos_sq_add_sin_sq s
    exact_mod_cast this
  rw [Matrix.det_fin_two]
  simp only [rot, Matrix.add_apply, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul, h2]
  simp only [Fin.isValue, reduceIte, one_ne_zero, zero_ne_one, mul_one, mul_zero, zero_add]
  linear_combination h3 - ((Real.sin s : ℝ) : ℂ) ^ 2 * h1

theorem rot_mem {J : M2} (hJ : J * J = -1) (hs : star J = -J) (ht : Matrix.trace J = 0) (s : ℝ) :
    rot J s ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  refine Matrix.mem_specialUnitaryGroup_iff.2 ⟨Unitary.mem_iff.2 ⟨?_, ?_⟩, det_rot hJ ht s⟩
  · rw [star_rot hs, ← rot_add hJ, neg_add_cancel, rot_zero]
  · rw [star_rot hs, ← rot_add hJ, add_neg_cancel, rot_zero]

theorem halfTrace_rot {J : M2} (ht : Matrix.trace J = 0) (s : ℝ) (h : rot J s ∈
    Matrix.specialUnitaryGroup (Fin 2) ℂ) : halfTrace ⟨rot J s, h⟩ = Real.cos s := by
  unfold halfTrace
  change (Matrix.trace (rot J s)).re / 2 = _
  unfold rot
  rw [Matrix.trace_add, Matrix.trace_smul, Matrix.trace_smul, ht, Matrix.trace_one, smul_zero,
    add_zero, smul_eq_mul, Complex.re_ofReal_mul]
  simp

/-! ### Roots -/

/-- Every matrix of SU(2) is a rotation of angle `θ ∈ [0, π]` about some axis. -/
theorem exists_axis (g : SU2) : ∃ (θ : ℝ) (J : M2), 0 ≤ θ ∧ θ ≤ Real.pi ∧ J * J = -1 ∧
    star J = -J ∧ Matrix.trace J = 0 ∧ (g : M2) = rot J θ := by
  have hc := abs_le.1 (abs_halfTrace_le g)
  set c := halfTrace g with hcdef
  set θ := Real.arccos c with hθ
  have hcos : Real.cos θ = c := Real.cos_arccos hc.1 hc.2
  have hsum := add_star_SU2 g
  rw [← hcdef] at hsum
  -- the part without trace
  set N : M2 := (g : M2) - ((c : ℝ) : ℂ) • (1 : M2) with hN
  have hstarg : star (g : M2) = ((2 * c : ℝ) : ℂ) • (1 : M2) - (g : M2) := by
    rw [← hsum]; abel
  have hNs : star N = -N := by
    rw [hN, star_sub, star_smul, star_one, hstarg]
    simp only [Complex.star_def, Complex.conj_ofReal]
    push_cast
    module
  have hNt : Matrix.trace N = 0 := by
    rw [hN, Matrix.trace_sub, Matrix.trace_smul, trace_SU2, Matrix.trace_one, ← hcdef]
    simp
    ring
  have hNN : N * N = -(((Real.sin θ ^ 2 : ℝ) : ℂ) • (1 : M2)) := by
    have h1 := mul_star_self_SU2 g
    rw [hstarg, mul_sub, Matrix.mul_smul, mul_one] at h1
    have h2 : (g : M2) * (g : M2) = ((2 * c : ℝ) : ℂ) • (g : M2) - 1 := by rw [← h1]; abel
    have h3 : Real.sin θ ^ 2 = 1 - c ^ 2 := by rw [Real.sin_sq, hcos]
    rw [hN, sub_mul, mul_sub, mul_sub, h2, h3]
    simp only [Matrix.smul_mul, Matrix.mul_smul, one_mul, mul_one, smul_smul]
    push_cast
    module
  refine ⟨θ, ?_⟩
  by_cases hsin : Real.sin θ = 0
  · -- `g = ± 1`: any axis will do
    have hN0 : N = 0 := by
      refine Matrix.conjTranspose_mul_self_eq_zero.1 ?_
      rw [← Matrix.star_eq_conjTranspose, hNs, neg_mul, hNN, hsin]
      simp
    refine ⟨!![Complex.I, 0; 0, -Complex.I], Real.arccos_nonneg _, Real.arccos_le_pi _, ?_, ?_, ?_,
      ?_⟩
    · ext i j
      fin_cases i <;> fin_cases j <;> simp [Matrix.mul_apply, Fin.sum_univ_two]
    · ext i j
      fin_cases i <;> fin_cases j <;> simp [Matrix.star_apply]
    · simp [Matrix.trace_fin_two]
    · rw [rot, hsin, hcos]
      have : (g : M2) = N + ((c : ℝ) : ℂ) • (1 : M2) := by rw [hN]; abel
      rw [this, hN0]
      simp
  · have hsC : ((Real.sin θ : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hsin
    refine ⟨((Real.sin θ : ℝ) : ℂ)⁻¹ • N, Real.arccos_nonneg _, Real.arccos_le_pi _, ?_, ?_, ?_,
      ?_⟩
    · rw [Matrix.smul_mul, Matrix.mul_smul, hNN, smul_smul, smul_neg, smul_smul]
      have : ((Real.sin θ : ℝ) : ℂ)⁻¹ * ((Real.sin θ : ℝ) : ℂ)⁻¹ * ((Real.sin θ ^ 2 : ℝ) : ℂ) = 1 := by
        rw [Complex.ofReal_pow]
        field_simp
      rw [this, one_smul]
    · rw [star_smul, hNs]
      simp only [star_inv₀, Complex.star_def, Complex.conj_ofReal, smul_neg]
    · rw [Matrix.trace_smul, hNt, smul_zero]
    · rw [rot, smul_smul, mul_inv_cancel₀ hsC, one_smul, hcos, hN]
      abel

/-- Every matrix of SU(2) has a `t`-th root close to 1. -/
theorem exists_root (g : SU2) {t : ℕ} (ht : 1 ≤ t) :
    ∃ r : SU2, r ^ t = g ∧ 1 - halfTrace r ≤ 5 / (t : ℝ) ^ 2 := by
  obtain ⟨θ, J, h0, hpi, hJ, hs, htr, hg⟩ := exists_axis g
  have ht0 : (0 : ℝ) < t := by exact_mod_cast ht
  refine ⟨⟨rot J (θ / t), rot_mem hJ hs htr _⟩, ?_, ?_⟩
  · refine Subtype.ext ?_
    rw [SubmonoidClass.coe_pow, hg]
    change rot J (θ / t) ^ t = _
    rw [rot_pow hJ]
    congr 1
    field_simp
  · rw [halfTrace_rot htr]
    have h1 := Real.one_sub_sq_div_two_le_cos (x := θ / t)
    have h2 : θ ^ 2 ≤ 10 := by
      have := Real.pi_lt_d2
      nlinarith
    have h3 : (θ / t) ^ 2 / 2 ≤ 5 / (t : ℝ) ^ 2 := by
      rw [div_pow, div_div, div_le_div_iff₀ (by positivity) (by positivity)]
      nlinarith [sq_nonneg (t : ℝ)]
    linarith

end UniformGapTorus
