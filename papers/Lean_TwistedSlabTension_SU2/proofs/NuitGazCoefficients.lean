import NuitGazPesee

/-! Regroup the signed plaquette weights by complete columns. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson.Central
open MeasureTheory PlanLean2 YM.Copies
open scoped BigOperators
set_option maxHeartbeats 960000

variable {L : Shape} [∀ i, NeZero (L i)]

def c (q : Field L 1) (p : Point L) :=
  ∑ x : Site L, if (x 0,x 1) = p then coefficient q x else 0

def w (β : ℝ) (q : Field L 1) :=
  density β false q * ∏ p : Point L, Real.exp (-β * c q p)

lemma w_nonneg (β : ℝ) (q : Field L 1) : 0 ≤ w β q :=
  mul_nonneg (Finset.prod_nonneg fun _ _ => (dens_pos (wt_poids β).pos _ _ _).le)
    (Finset.prod_nonneg fun _ _ => (Real.exp_pos _).le)

lemma regroup (q : Field L 1) (g : Point L → ℝ) :
    (∏ x : Site L, Real.exp (g (x 0,x 1) * coefficient q x)) =
    ∏ p : Point L, Real.exp (g p * c q p) := by
  rw [← Real.exp_sum, ← Real.exp_sum]
  unfold c
  simp_rw [Finset.mul_sum]
  rw [Finset.sum_comm (s := (Finset.univ : Finset (Point L)))]
  refine congrArg Real.exp (Finset.sum_congr rfl fun x _ => ?_)
  rw [Finset.sum_eq_single_of_mem (x 0,x 1) (Finset.mem_univ _)]
  · rw [if_pos rfl]
  · intro p _ hp
    rw [if_neg (Ne.symm hp), mul_zero]

lemma density_signed (β : ℝ) (q : Field L 1) (s : Point L → Bool) :
    density β (total s) (translate (paths s) 1 q) =
      w β q * ∏ p : Point L, Real.exp (β * (if s p then -1 else 1) * c q p) := by
  rw [density_shift, regroup q (fun p => β * (signReal (s p) - 1)), w,
    mul_assoc, ← Finset.prod_mul_distrib]
  refine congrArg (_ * ·) (Finset.prod_congr rfl fun p _ => ?_)
  rw [← Real.exp_add]
  unfold signReal
  congr 1
  ring

theorem signed_shift (β : ℝ) (s : Point L → Bool) :
    Integrable (fun q => w β q * ∏ p, Real.exp (β * (if s p then -1 else 1) * c q p))
      (du L 1) ∧
    (∫ q, w β q * ∏ p, Real.exp (β * (if s p then -1 else 1) * c q p) ∂du L 1) =
      Zt (wt β) negOne (flux (total s)) L := by
  haveI : IsProbabilityMeasure (du L 1) := by unfold du; infer_instance
  have hc : Continuous (density (L := L) (k := 1) β (total s)) :=
    continuous_finsetProd _ fun a _ =>
      (dens_continue (L := L) (wt_poids β).cont negOne (flux (total s))).comp (continuous_apply a)
  have hi := hc.integrable_of_hasCompactSupport (μ := du L 1) (HasCompactSupport.of_compactSpace _)
  simp_rw [← density_signed]
  refine ⟨(preserves (paths s) 1).integrable_comp_of_integrable hi,?_⟩
  rw [(preserves (paths s) 1).integral_comp' (density β (total s)), copies_partition, pow_one]

#print axioms signed_shift
end Disk.Wilson.Central
