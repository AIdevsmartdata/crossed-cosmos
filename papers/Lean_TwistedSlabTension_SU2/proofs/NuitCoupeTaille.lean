import NuitCoupeDensite
set_option autoImplicit false
noncomputable section
open scoped Topology
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def length (T : Stage) (x : ℝ) : ℕ := ⌈4 * Real.log x / T.width⌉₊
def extent (T : Stage) : ℝ := 4 / T.width + 2*T.clip.relaxation + 10
def factor (T : Stage) :=
  2 * (Fintype.card PlaqAxes * (4*T.paths^2) + T.paths*2^3 + T.paths*2^4) + 4

lemma exp_length (T : Stage) {x : ℝ} (hx : 0 < x) :
    Real.exp (-(T.width * length T x)) ≤ (x^4)⁻¹ := by
  rw [Real.exp_neg]
  refine inv_anti₀ (by positivity) ?_
  have h := (div_le_iff₀ T.width_pos).mp (Nat.le_ceil (4*Real.log x / T.width))
  rw [mul_comm T.width]
  calc
    _ = Real.exp (4 * Real.log x) := by
      rw [show (4:ℝ) = (4:ℕ) by norm_num,Real.exp_nat_mul,Real.exp_log hx]
    _ ≤ _ := Real.exp_monotone h

lemma extent_bound (T : Stage) (p : BudgetPoint) {x : ℝ} (hx : 2 ≤ x)
    (hl : 1 ≤ Real.log x) (ht : x⁻¹ ≤ p.threshold) :
    (radius T.clip p (length T x) : ℝ) ≤ extent T * Real.log x := by
  have hw := T.width_pos
  have hd := T.clip.radius_pos
  have h0 : 0 < x := by linarith
  have hlog : 0 ≤ Real.log x := by linarith
  have ha : (length T x : ℝ) < 4 * Real.log x / T.width + 1 :=
    Nat.ceil_lt_add_one (by positivity)
  have he : Real.log (2/p.threshold) ≤ 2*Real.log x := by
    have hu := p.threshold_pos
    rw [two_mul,← Real.log_mul h0.ne' h0.ne']
    apply Real.log_le_log (by positivity)
    apply le_trans (div_le_div_of_nonneg_left (by norm_num) (by positivity) ht)
    rw [div_inv_eq_mul]
    exact mul_le_mul_of_nonneg_right hx h0.le
  have hb : (⌈T.clip.relaxation * Real.log (2/p.threshold)⌉₊:ℝ) <
      T.clip.relaxation*(2*Real.log x)+1 := by
    exact (Nat.cast_le.mpr (Nat.ceil_mono (mul_le_mul_of_nonneg_left he hd.le))).trans_lt
      (Nat.ceil_lt_add_one (by positivity))
  unfold radius extent
  rw [Nat.cast_add,Nat.cast_max,Nat.cast_ofNat, ← le_sub_iff_add_le]
  apply max_le
  · rw [show 4 * Real.log x / T.width = 4/T.width * Real.log x by ring] at ha
    nlinarith only [ha, hl, mul_nonneg hd.le hlog]
  · nlinarith only [hb,hl,mul_nonneg (by positivity : 0 ≤ (4:ℝ)/T.width) hlog]

lemma price_bound (T : Stage) {x β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 2*x^2)
    (hΛ : Λ ≤ x^2) : price T.paths Λ β ≤ factor T * x^2 := by
  have hp := T.paths_pos
  unfold price factor
  rw [abs_of_nonneg hb]
  exact (add_le_add (mul_le_mul_of_nonneg_right hu (by positivity))
    (mul_le_mul_of_nonneg_right hΛ (by positivity : 0 ≤ (2:ℝ)^2))).trans_eq (by ring)

lemma eligible (T : Stage) {q : ℝ} (hq : 0 < q) :
    ∀ᶠ x : ℝ in atTop, factor T / x + x ^ (-(1:ℝ)/10) ≤ q := by
  have h1 : Tendsto (fun x : ℝ => factor T / x) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop tendsto_id
  have h2 : Tendsto (fun x : ℝ => x ^ (-(1:ℝ)/10)) atTop (𝓝 0) :=
    by simpa only [neg_div] using tendsto_rpow_neg_atTop (by norm_num : (0:ℝ)<1/10)
  exact (h1.add h2).eventually (ge_mem_nhds (by simpa using hq))

end Disk.Cut
