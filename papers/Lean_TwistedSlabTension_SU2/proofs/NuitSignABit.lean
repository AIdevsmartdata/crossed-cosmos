import NuitSignAPhase
import NuitSignAPoids

/-! A three-valued Wilson sign. The null value has small vacuum
probability and the other two values have exactly equal weights. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory MassGap.SlabTransferAdjoint Area.Wilson TwistedSlab
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

variable {N M : ℕ} [NeZero N] [NeZero M] {β σ : ℝ} {S : Sectors}
  {ψ φ : Lp ℝ 2 (μ N M)} {u : Observable (Slice N M)}

theorem Detected.total (h : Detected β S N M ψ φ u)
    (hu : ∀ x, u.val x ∈ ({-1,0,1} : Set ℝ)) :
    weight ψ u (-1) + weight ψ u 0 + weight ψ u 1 = 1 := by
  have hi : Integrable (fun x => (ψ x)^2) (μ N M) := by
    simp only [sq]
    exact (Lp.memLp ψ).integrable_mul (Lp.memLp ψ)
  have hc (c : ℝ) : Integrable (fun x => if u.val x = c then (ψ x)^2 else 0) (μ N M) := by
    have hm : MeasurableSet {x | u.val x = c} := measurableSet_eq_fun u.meas measurable_const
    refine (hi.indicator hm).congr ?_
    filter_upwards with x
    simp only [Set.indicator,Set.mem_setOf_eq]
  rw [weight_indicator,weight_indicator,weight_indicator,
    ← integral_add (hc _) (hc _),← integral_add (show Integrable (fun x => (if u.val x = -1 then (ψ x)^2 else 0) + (if u.val x = 0 then (ψ x)^2 else 0)) (μ N M) from (hc (-1)).add (hc 0)) (hc 1)]
  have he : (∫ x, (ψ x)^2 ∂μ N M) = 1 := by rw [← norm_sq_eq_integral,h.even.1,one_pow]
  refine Eq.trans ?_ he
  apply integral_congr_ae
  filter_upwards with x
  have hv := hu x
  simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at hv
  rcases hv with hv|hv|hv <;> norm_num [hv]

omit [NeZero M] in
theorem bit (hb : 0 < β) (hw : WilsonTraces N β S) (hd : S.Doublet N σ) :
    ∃ (ψ φ : Lp ℝ 2 (μ N (9*N))) (u : Observable (Slice N (9*N))),
      Detected β S N (9*N) ψ φ u ∧
      (∀ X, u.val X ∈ ({-1,0,1} : Set ℝ)) ∧
      (∀ᵐ X ∂μ N (9*N), u.val X = phase (φ X * ψ X)) ∧
      weight ψ u 0 ≤ 2 * (N:ℝ) * S.gap (9*N) ∧
      weight ψ u (-1) = weight ψ u 1 ∧ weight ψ u 1 = (1 - weight ψ u 0)/2 := by
  obtain ⟨ψ,φ,_,h⟩ := single hb hw hd
  obtain ⟨u,hd',hu,hv⟩ := h.sign
  exact ⟨ψ,φ,u,hd',hu,hv,hd'.nodal hu,hd'.balanced 1,
    by linarith only [hd'.total hu,hd'.balanced 1]⟩

#print axioms bit
end Tension.Detect
