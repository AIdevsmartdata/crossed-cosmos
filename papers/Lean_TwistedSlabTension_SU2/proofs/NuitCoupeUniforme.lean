import NuitCoupeCanaux
import YM.Vac.Caps

set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}

variable {δ w : ℝ} {Q : Rep G n}

def fullLoc (Q : Rep G n) (x : Site n) (U : Config G n) :=
  (Fintype.card Signed : ℝ)⁻¹ * ∑ s : Signed,
    density Q.path Q.clip Q.p Q.beta (pull s 0 U) ((s⁻¹).act x)

lemma full_sum (Q : Rep G n) (U : Config G n) :
    Q.path.inChannels Q.clip Q.p Q.beta U = ∑ x, fullLoc Q x U := by
  unfold inChannels fullLoc
  rw [← Finset.mul_sum, Finset.sum_comm (s := (Finset.univ : Finset (Site n)))]
  refine congrArg (fun y : ℝ => (Fintype.card Signed : ℝ)⁻¹ * y) ?_
  apply Finset.sum_congr rfl
  intro s _
  rw [density_full]
  exact ((s⁻¹).actEquiv.toEquiv.sum_comp
    (density Q.path Q.clip Q.p Q.beta (pull s 0 U))).symm

lemma loc_bound (h : Q.path.Bounds Q.clip σ C Λ)
    (m : ℕ) (U : Config G n) (x : Site n) :
    |fullLoc Q x U - loc Q m x U| ≤ price C Λ Q.beta * Real.exp (-(σ*m)) := by
  unfold fullLoc loc
  rw [← mul_sub, ← Finset.sum_sub_distrib, abs_mul, abs_of_nonneg (by positivity)]
  have he : (0 : ℝ) < Fintype.card Signed := by positivity
  apply (mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) (by positivity)).trans
  apply (mul_le_mul_of_nonneg_left (Finset.sum_le_sum (fun s _ =>
    density_cost h Q.p Q.beta m (pull s 0 U) ((s⁻¹).act x))) (by positivity)).trans_eq
  rw [Finset.sum_const,Finset.card_univ,nsmul_eq_mul,inv_mul_cancel_left₀ he.ne']

lemma cut_cost (h : Q.Lawful σ C Λ δ w) (Z : ℝ) (m : ℕ) (U : Config G n) :
    |(Real.log Z - Q.exponent U) - cut Q Z m U| ≤
      Fintype.card (Site n) * (price C Λ Q.beta * Real.exp (-(σ*m)) + δ) := by
  have main : |Q.path.inChannels Q.clip Q.p Q.beta U - ∑ x, loc Q m x U| ≤
      Fintype.card (Site n) * (price C Λ Q.beta * Real.exp (-(σ*m))) := by
    rw [full_sum,← Finset.sum_sub_distrib]
    apply (Finset.abs_sum_le_sum_abs _ _).trans
    apply (Finset.sum_le_sum (fun x _ => loc_bound h.paths m U x)).trans_eq
    rw [Finset.sum_const,Finset.card_univ,nsmul_eq_mul]
  have hid : (Real.log Z - Q.exponent U) - cut Q Z m U =
      (Q.path.inChannels Q.clip Q.p Q.beta U - ∑ x, loc Q m x U) +
      Q.activities.additive Q.p U := by unfold Rep.exponent cut; ring
  rw [hid, mul_add]
  exact (abs_add_le ..).trans (add_le_add main (volumeE _ h.labels U))

#print axioms cut_cost
#print axioms loc_agrees
#print axioms cut_meas
end Disk.Cut
