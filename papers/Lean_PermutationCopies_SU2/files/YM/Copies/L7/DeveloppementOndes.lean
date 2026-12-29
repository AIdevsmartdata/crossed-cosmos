import YM.Copies.L7.DeveloppementRangs
import YM.Work.F07.Read

/-! Continuation of the signed rows before averaging, with a width uniform in the box. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Dev
open YM.Lattice YM.Wilson YM.RG YM.Laurent
variable {G : Gauge} {P : PathData G} {p : Clip} {w C Λ : ℝ}

theorem size_step (i : Axis) : size (step i : Cover) = 1 := by
  simp [size,step,Pi.single_apply,apply_ite]

theorem size_vec (d : Step) : size (d.vec : Cover) = 1 := by
  unfold Step.vec
  split <;> simp [size_neg,size_step]

theorem size_stop (x : Cover) (l : Walk) : size (stop x l) ≤ size x + l.length := by
  induction l generalizing x with
  | nil => simp [stop]
  | cons d l ih =>
    rw [stop,List.length_cons]
    have h := size_add x d.vec
    rw [size_vec] at h
    specialize ih (x+d.vec)
    omega

theorem size_act (σ : Signed) (x : Cover) : size (σ.act x) = size x := by
  unfold size
  rw [← Equiv.sum_comp σ.perm (fun i => (σ.act x i).natAbs)]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [σ.act_at]
  split <;> simp

theorem size_offset (σ : Signed) (s : Slot) : size (offset σ s) ≤ s.length := by
  have ha (d : Step) : size (if d.neg then d.vec else (0 : Cover)) ≤ 1 := by
    split
    · exact (size_vec d).le
    · simp [size]
  have hb : size (σ.act s.offset) ≤ s.walk.length := by
    rw [size_act]
    have h := size_stop 0 s.walk
    rw [show size (0 : Cover) = 0 by simp [size],zero_add] at h
    exact h
  simp only [offset,Lattice.Face.lower,atFace,affine,add_zero,Slot.length]
  refine (size_add _ _).trans ((Nat.add_le_add
    ((size_add _ _).trans (Nat.add_le_add hb (ha _))) (ha _)).trans ?_)
  omega

def amplitude (row : Rangs) (σ : Signed) (q i : PlaqAxes) (n : ℕ) : ℂ :=
  if input row σ q n = i then (coeff row σ q n : ℂ) else 0

def waves (row : Rangs) (σ : Signed) (z : CMom) : Matrix PlaqAxes PlaqAxes ℂ :=
  fun q i => ∑' n, mode z (shift row σ q n) * amplitude row σ q i n

def embed (k : Mom) : CMom := fun i => (k i : ℂ)

theorem waves_real (row : Rangs) (σ : Signed) (k : Mom) :
    waves row σ (embed k) = rowSymbol row σ k := by
  apply Matrix.ext
  intro q i
  unfold waves rowSymbol
  refine tsum_congr fun n => ?_
  by_cases he : input row σ q n = i <;> simp [he,amplitude,mode,embed,mul_comm]

theorem waves_conj (row : Rangs) (σ : Signed) (k : Mom) :
    (waves row σ (-embed k)).transpose = (rowSymbol row σ k).conjTranspose := by
  rw [← waves_real]
  apply Matrix.ext
  intro i q
  rw [Matrix.transpose_apply,Matrix.conjTranspose_apply,waves,waves,tsum_star]
  refine tsum_congr fun n => ?_
  have h := mode_adjoint (embed k) (shift row σ q n)
  rw [show star (embed k) = embed k by ext a : 1; simp [embed],mode_opposite] at h
  rw [mode_inverse,star_mul,h]
  by_cases he : input row σ q n = i <;> simp [amplitude,he,mul_comm]

theorem row_periodic (row : Rangs) (σ : Signed) (k : Mom) (l : Cover) :
    rowSymbol row σ (fun i => k i + 2 * Real.pi * (l i : ℝ)) = rowSymbol row σ k := by
  rw [← waves_real,← waves_real,
    show embed (fun i => k i + 2 * Real.pi * (l i : ℝ)) = embed k + reciprocal l by
      ext i : 1; simp [embed,reciprocal]]
  apply Matrix.ext
  intro q i
  simp only [waves, mode_phase, mode_periodic, mul_one]

theorem waves_budget {row : Rangs} {q : PlaqAxes} (hw : 0 < w) (hb : Budget row w C q)
    (σ : Signed) (i : PlaqAxes) :
    SumBudget (fun n => Real.exp (w * size (shift row σ q n)) * ‖amplitude row σ q i n‖) C := by
  have hn (n) : 0 ≤ Real.exp (w * size (shift row σ q n)) * ‖amplitude row σ q i n‖ :=
    by positivity
  have he (n) : Real.exp (w * size (shift row σ q n)) * ‖amplitude row σ q i n‖ ≤
      |(row q n).1| * Real.exp (w * (row q n).2.length) := by
    rw [mul_comm]
    apply mul_le_mul _ _ (Real.exp_pos _).le (abs_nonneg _)
    · unfold amplitude
      split
      · simp [coeff_abs]
      · simp
    · exact Real.exp_monotone (mul_le_mul_of_nonneg_left
        (Nat.cast_le.mpr (size_offset σ (row q n).2)) hw.le)
  have hs := Summable.of_nonneg_of_le hn he hb.2.1
  exact ⟨hn,hs,(hs.tsum_le_tsum he hb.2.1).trans hb.2.2⟩

theorem waves_estimate {row : Rangs} {q : PlaqAxes} (hw : 0 < w) (hb : Budget row w C q)
    (σ : Signed) (i : PlaqAxes) {z : CMom} (hz : z ∈ tube (w/2)) :
    Summable (fun n => mode z (shift row σ q n) * amplitude row σ q i n) ∧
    ‖waves row σ z q i‖ ≤ C := by
  have hb' := waves_budget hw hb σ i
  have he (n) : ‖mode z (shift row σ q n) * amplitude row σ q i n‖ ≤
      Real.exp (w * size (shift row σ q n)) * ‖amplitude row σ q i n‖ := by
    rw [norm_mul]
    exact mul_le_mul_of_nonneg_right
      (reward z _ w (fun a => (hz a).le.trans (by linarith))) (norm_nonneg _)
  have hs := Summable.of_nonneg_of_le (fun _ => norm_nonneg _) he hb'.2.1
  exact ⟨hs.of_norm,(norm_tsum_le_tsum_norm hs).trans
    ((hs.tsum_le_tsum he hb'.2.1).trans hb'.2.2)⟩

/- Local adaptation of YM.Work.F07.readDeriv. The index set is ℕ, so several
   traversals may have the same shift without first merging their coefficients. -/
private def arg (x : Cover) : CMom →L[ℂ] ℂ :=
  Complex.I • ∑ i, (x i : ℂ) • (ContinuousLinearMap.proj (R := ℂ) i : CMom →L[ℂ] ℂ)

private lemma mode_eq (x : Cover) (p : CMom) : mode p x = Complex.exp (arg x p) := by
  simp [arg, mode, mul_comm]

private lemma arg_bound (x : Cover) : ‖arg x‖ ≤ size x := by
  unfold arg size
  rw [norm_smul, Complex.norm_I, one_mul, Nat.cast_sum]
  refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun i _ => ?_)
  have h : ‖(ContinuousLinearMap.proj (R := ℂ) i : CMom →L[ℂ] ℂ)‖ ≤ 1 := by
    apply ContinuousLinearMap.opNorm_le_bound _ zero_le_one
    intro p
    simpa using (norm_le_pi_norm p i)
  rw [norm_smul]
  apply (mul_le_of_le_one_right (norm_nonneg _) h).trans
  rw [Complex.norm_intCast, ← Int.cast_abs]
  simp

theorem waves_diff {row : Rangs} {q : PlaqAxes} (hw : 0 < w) (hb : Budget row w C q)
    (σ : Signed) (i : PlaqAxes) :
    DifferentiableOn ℂ (fun z => waves row σ z q i) (tube (w/2)) := by
  intro z hz
  let x := shift row σ q
  let f := amplitude row σ q i
  let g : ℕ → CMom → ℂ := fun n p => mode p (x n) * f n
  let d : ℕ → CMom → CMom →L[ℂ] ℂ := fun n p => f n • mode p (x n) • arg (x n)
  have hg (n p) : HasFDerivAt (g n) (d n p) p := by
    simp only [d,g,mode_eq]
    exact ((arg (x n)).hasFDerivAt.cexp).mul_const _
  let u := fun n => (w/2)⁻¹ * (Real.exp (w*size (x n))*‖f n‖)
  have hu : Summable u := (waves_budget hw hb σ i).2.1.mul_left _
  have hd (n p) (hp : p ∈ tube (w/2)) : ‖d n p‖ ≤ u n := by
    have hx : ‖mode p (x n)‖ ≤ Real.exp (w/2*size (x n)) :=
      reward p _ _ fun a => (hp a).le
    have hy : (size (x n) : ℝ) ≤ (w/2)⁻¹*Real.exp (w/2*size (x n)) := by
      have he := Real.add_one_le_exp (w/2*(size (x n) : ℝ))
      rw [inv_mul_eq_div, le_div_iff₀ (by positivity)]
      linarith
    simp only [d, norm_smul]
    calc
      _ ≤ ‖f n‖ * (Real.exp (w/2*size (x n)) * ((w/2)⁻¹ * Real.exp (w/2*size (x n)))) :=
        mul_le_mul_of_nonneg_left
          (mul_le_mul hx ((arg_bound _).trans hy) (norm_nonneg _) (Real.exp_pos _).le)
          (norm_nonneg _)
      _ = u n := by
        unfold u
        rw [show w*size (x n) = w/2*size (x n) + w/2*size (x n) by ring,Real.exp_add]
        ring
  have he := hasFDerivAt_tsum_of_isPreconnected (f := g) (f' := d) hu
    (YM.Work.F07.stripOpen (α := Axis) (w/2))
    (YM.Work.F07.stripConvex (α := Axis) (w/2)).isPreconnected (fun n p _ => hg n p) hd hz
    (waves_estimate hw hb σ i hz).1 hz
  exact he.differentiableAt.differentiableWithinAt

#print axioms waves_diff
end YM.Copies.L7.Dev
