import NuitCoupeAtomes
import NuitCoupeCinetique
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def toll (C Λ b t : ℝ) := |b| * (C*t^3 + C*t^4) + Λ*t^2

lemma atom_toll (Q : Rep G n) (h : Q.path.Bounds Q.clip σ C Λ)
    (m : ℕ) (x : Site n) (U : Config G n) :
    |loc Q m x U - mainSite Q m x U| ≤ toll C Λ Q.beta Q.p.threshold := by
  have hh (V : Config G n) (z : Site n) :
      |densityM Q.path Q.clip Q.p Q.beta m V z -
          Q.beta * ∑ i : PlaqAxes, shortBase Q.path Q.clip Q.p m V (z,i)| ≤
        toll C Λ Q.beta Q.p.threshold := by
    unfold densityM toll
    rw [mul_add,add_assoc,add_sub_cancel_left]
    apply (abs_add_le ..).trans
    rw [abs_mul]
    exact add_le_add (mul_le_mul_of_nonneg_left ((abs_add_le ..).trans
      (add_le_add (small_atom _ _ h.width h.three ..) (small_atom _ _ h.width h.four ..)))
      (abs_nonneg _)) (small_atom _ _ h.width h.two ..)
  unfold loc mainSite
  rw [← mul_sub, ← Finset.sum_sub_distrib, abs_mul, abs_of_nonneg (by positivity)]
  have he : (0 : ℝ) < Fintype.card Signed := by positivity
  apply (mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) (by positivity)).trans
  apply (mul_le_mul_of_nonneg_left (Finset.sum_le_sum (fun s _ =>
    hh (pull s 0 U) ((s⁻¹).act x))) (by positivity)).trans_eq
  rw [Finset.sum_const,Finset.card_univ,nsmul_eq_mul,inv_mul_cancel_left₀ he.ne']

lemma mask_toll (Q : Rep G n) (h : Q.path.Bounds Q.clip σ C Λ)
    (m : ℕ) (mask : Finset (Site n)) (U : Config G n) :
    |(∑ x ∈ mask, loc Q m x U) - kinetic Q m mask U| ≤
      mask.card * toll C Λ Q.beta Q.p.threshold := by
  unfold kinetic
  rw [← Finset.sum_sub_distrib]
  exact (Finset.abs_sum_le_sum_abs _ _).trans
    ((Finset.sum_le_sum (fun x _ => atom_toll Q h m x U)).trans_eq (by
      rw [Finset.sum_const,nsmul_eq_mul]))

lemma bounded_below (Q : Rep G n) (h : Q.path.Bounds Q.clip σ C Λ)
    (hb : 0 ≤ Q.beta) (m : ℕ) :
    ∃ K : ℝ, ∀ x U, K ≤ loc Q m x U := by
  refine ⟨- toll C Λ Q.beta Q.p.threshold, fun x U => ?_⟩
  exact ((abs_le.mp (atom_toll Q h m x U)).1).trans
    (sub_le_self _ (mainSite_nonneg Q hb m x U))

#print axioms mask_toll
end Disk.Cut
