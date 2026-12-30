import NuitSignATransfert

/-! The detector can be chosen with values exactly in the three-element
set, with the nodal value fixed to zero. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory MassGap.SlabTransferAdjoint Area.Wilson TwistedSlab Haar3.Aire.Flux
open scoped InnerProductSpace
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

lemma phase_values (x : ℝ) : phase x ∈ ({-1,0,1} : Set ℝ) := by
  rcases lt_trichotomy x 0 with hn|hz|hp
  · have h : phase x = -1 := by rw [phase,abs_of_neg hn,div_neg,div_self hn.ne]
    simp [h]
  · simp [phase,hz]
  · simp [phase,abs_of_pos hp,div_self hp.ne']

variable {N M : ℕ} [NeZero N] [NeZero M] {β σ : ℝ} {S : Sectors}
  {ψ φ : Lp ℝ 2 (μ N M)} {u : Observable (Slice N M)}

theorem Detected.sign (h : Detected β S N M ψ φ u) :
    ∃ v, Detected β S N M ψ φ v ∧ (∀ X, v.val X ∈ ({-1,0,1} : Set ℝ)) ∧
      (∀ᵐ X ∂μ N M, v.val X = phase (φ X * ψ X)) := by
  let v := signal
    (representative_meas (partie_borne continuous_T.measurable (plain_bounded β) (-1))
      (S.odd.top M) φ)
    (representative_meas (partie_borne continuous_T.measurable (plain_bounded β) 1)
      (S.even.top M) ψ)
  have he := representative_ae (S.even.top_pos M (NeZero.pos M)) h.even.2.1
  have ho := representative_ae (S.odd.top_pos M (NeZero.pos M)) h.odd.2.1
  have hv : ∀ᵐ X ∂μ N M, v.val X = phase (φ X * ψ X) := by
    filter_upwards [ho,he] with X hφ hψ
    simp only [v,signal,hφ,hψ]
  have hu : inner ℝ φ (u.act (μ N M) ψ) ≤ inner ℝ φ (v.act (μ N M) ψ) := by
    rw [real_inner_Lp,real_inner_Lp]
    refine integral_mono_ae ((Lp.memLp φ).integrable_mul (Lp.memLp (u.act (μ N M) ψ)))
      ((Lp.memLp φ).integrable_mul (Lp.memLp (v.act (μ N M) ψ))) ?_
    filter_upwards [hv,u.act_ae ψ,v.act_ae ψ] with X hx h1 h2
    rw [h1,h2,hx,mul_left_comm (φ X),mul_left_comm (φ X),phase_mul]
    exact (le_abs_self _).trans (by rw [abs_mul]; exact mul_le_of_le_one_left (abs_nonneg _) (u.bound X))
  refine ⟨v,⟨h.even,h.odd,?_,?_,h.nonneg.trans hu,
    h.overlap.trans (pow_le_pow_left₀ h.nonneg hu 2)⟩,fun _ => phase_values _,hv⟩
  · intro X
    simp only [v,signal,representative_parity TT (-1) (by norm_num),
      representative_parity TT 1 (by norm_num),one_mul,neg_mul,phase_neg]
  · intro g X
    simp only [v,signal,representative,MassGap.SlabKernelOperator.kernelFun,
      projected_gauge β _ g X]

#print axioms Detected.sign
end Tension.Detect
