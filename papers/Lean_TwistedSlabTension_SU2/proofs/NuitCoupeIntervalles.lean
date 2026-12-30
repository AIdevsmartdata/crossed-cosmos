import NuitCoupeTaille
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}

open scoped Topology
lemma length_bound (T : Stage) {x : ℝ} (hl : 1 ≤ Real.log x) :
    (length T x:ℝ) + 6 ≤ (4/T.width + 7) * Real.log x := by
  have hw := T.width_pos
  have h0 : 0 ≤ Real.log x := by linarith
  have ha : (length T x : ℝ) < 4*Real.log x / T.width + 1 := Nat.ceil_lt_add_one (by positivity)
  rw [show 4*Real.log x / T.width = 4/T.width * Real.log x by ring] at ha
  linarith

lemma scale_range (T : Stage) (N : ℝ) {ρ : ℝ} (hr : 0 < ρ) :
    ∀ᶠ x : ℝ in atTop, ∀ n : ℝ, 100*(Real.log x)^2 ≤ n →
      N ≤ n ∧ (length T x:ℝ)+6 < ρ*n := by
  filter_upwards [Real.tendsto_log_atTop.eventually (eventually_ge_atTop 1),
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop N),
    Real.tendsto_log_atTop.eventually (eventually_gt_atTop ((4/T.width+7) / ρ))]
    with x hl hN hd
  intro n hn
  have hp : 0 < Real.log x := by linarith
  have hs : (Real.log x)^2 ≤ n := by linarith [sq_nonneg (Real.log x)]
  refine ⟨by nlinarith only [hl,hN,hs], (length_bound T hl).trans_lt ?_⟩
  have hi := mul_lt_mul_of_pos_right ((div_lt_iff₀ hr).mp hd) hp
  exact hi.trans_le ((le_of_eq (by ring : Real.log x * ρ * Real.log x = ρ*(Real.log x)^2)).trans
    (mul_le_mul_of_nonneg_left hs hr.le))

lemma row_ready (T : Stage) (K : ℝ) {η : ℝ} (hη : 0 < η) :
    ∀ᶠ x : ℝ in atTop, K ≤ Real.exp (T.width * length T x) * η := by
  filter_upwards [eventually_gt_atTop (0:ℝ),
    (tendsto_pow_atTop (by decide : (4:ℕ) ≠ 0)).eventually (eventually_ge_atTop (K/η))]
    with x hx hd
  have he := exp_length T hx
  rw [Real.exp_neg] at he
  exact (div_le_iff₀ hη).mp (hd.trans ((inv_le_inv₀ (by positivity) (by positivity)).mp he))
end Disk.Cut
