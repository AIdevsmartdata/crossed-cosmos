import NuitSignATransfert

/-! Vacuum weights of the detector. Parity balances the two nonzero
outcomes. The nodal outcome has mass bounded by the splitting. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory MassGap.SlabTransferAdjoint Area.Wilson
open scoped InnerProductSpace
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

variable {X : Type} [MeasurableSpace X] {ν : Measure X}

private lemma sq_int (f : Lp ℝ 2 ν) : Integrable (fun x => (f x)^2) ν := by
  simp only [sq]
  exact (Lp.memLp f).integrable_mul (Lp.memLp f)

def weight (ψ : Lp ℝ 2 ν) (u : Observable X) (c : ℝ) :=
  ∫ x in {x | u.val x = c}, (ψ x)^2 ∂ν

lemma weight_indicator (ψ : Lp ℝ 2 ν) (u : Observable X) (c : ℝ) :
    weight ψ u c = ∫ x, if u.val x = c then (ψ x)^2 else 0 ∂ν := by
  have hm : MeasurableSet {x | u.val x = c} := measurableSet_eq_fun u.meas measurable_const
  rw [weight,← integral_indicator hm]
  simp only [Set.indicator,Set.mem_setOf_eq]

lemma weight_zero (ψ : Lp ℝ 2 ν) (u : Observable X)
    (hu : ∀ x, u.val x ∈ ({-1,0,1} : Set ℝ)) :
    weight ψ u 0 = ‖ψ‖^2 - ‖u.act ν ψ‖^2 := by
  rw [weight_indicator,norm_sq_eq_integral,norm_sq_eq_integral,← integral_sub (sq_int _) (sq_int _)]
  apply integral_congr_ae
  filter_upwards [u.act_ae ψ] with x hx
  rw [hx]
  have h := hu x
  simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at h
  rcases h with h | h | h <;> simp [h]

variable {N M : ℕ} [NeZero N] [NeZero M] {β : ℝ} {S : Sectors}
  {ψ φ : Lp ℝ 2 (μ N M)} {u : Observable (Slice N M)}

namespace Detected

theorem balanced (h : Detected β S N M ψ φ u) (c : ℝ) :
    weight ψ u (-c) = weight ψ u c := by
  have he := (eigen_plain β (S.even.top_pos M (NeZero.pos M))
    (by norm_num : (1:ℝ)*1 = 1) h.even.2.1).2
  rw [weight_indicator,weight_indicator,
    ← integrate_turn T_measure TT (fun x => if u.val x = -c then (ψ x)^2 else 0)]
  apply integral_congr_ae
  filter_upwards [he] with x hx
  simp only [h.parity,hx,one_mul,neg_inj]

theorem nodal (h : Detected β S N M ψ φ u)
    (hu : ∀ x, u.val x ∈ ({-1,0,1} : Set ℝ)) :
    weight ψ u 0 ≤ 2 * (N:ℝ) * S.gap M := by
  have hi := real_inner_le_norm φ (u.act (μ N M) ψ)
  rw [h.odd.1,one_mul] at hi
  have hh := h.overlap.trans (pow_le_pow_left₀ h.nonneg hi 2)
  rw [weight_zero ψ u hu,h.even.1,one_pow]
  linarith only [hh]

#print axioms balanced
#print axioms nodal
end Detected
end Tension.Detect
