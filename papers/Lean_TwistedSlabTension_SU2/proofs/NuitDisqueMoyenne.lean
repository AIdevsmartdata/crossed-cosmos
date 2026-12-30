import YM.Copies.Plaquette

/-!
The normalized chord of a pure link is the root mean square over
all sheets. The common finite label cancels from a link perturbation.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Collar
open YM YM.Copies
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000

variable {Ω : Type} [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

lemma price_emb (g : Ω → S.El) :
    (groupe Ω).price (emb Ω g) = (Fintype.card Ω : ℝ)⁻¹ * ∑ a, S.price (g a) := by
  have he : ((groupe Ω).mat (emb Ω g)).trace.re =
      4 * ∑ a, (S.mat (g a)).trace.re := by
    change (T Ω g 0 0 0).trace.re = _
    rw [T_plain,trace_J,show (4:ℂ) = ((4:ℝ):ℂ) by norm_num,
      Complex.re_ofReal_mul,Complex.re_sum]
  have hc : (0:ℝ) < Fintype.card Ω := by
    haveI : Nonempty Ω := ⟨0⟩
    exact_mod_cast Fintype.card_pos
  unfold Gauge.price
  rw [he,rep_groupe]
  have hs : (S.repDim : ℝ) = 2 := by norm_num [show S.repDim = 2 from rfl]
  simp only [hs,Finset.sum_sub_distrib,Finset.sum_const,Finset.card_univ,
    nsmul_eq_mul,mul_one,← Finset.sum_div]
  field_simp
  ring

lemma chord_emb (g : Ω → S.El) :
    (groupe Ω).chord (emb Ω g)^2 =
      (Fintype.card Ω : ℝ)⁻¹ * ∑ a, S.chord (g a)^2 := by
  simp_rw [Gauge.chord_price,price_emb,← Finset.mul_sum]
  ring

lemma step_elt (g h : Ω → S.El) (b : Fin3 Ω) {r : ℝ} (hr : 0 ≤ r)
    (hh : ∀ a, S.chord (g a * (h a)⁻¹) ≤ r) :
    (groupe Ω).chord (elt g b * (elt h b)⁻¹) ≤ r := by
  have he : elt g b * (elt h b)⁻¹ = emb Ω (g*h⁻¹) := by
    rw [elt_eq,elt_eq Ω h b,map_mul,map_inv]
    group
  have hc : (Fintype.card Ω : ℝ) ≠ 0 := by
    haveI : Nonempty Ω := ⟨0⟩
    positivity
  apply le_of_pow_le_pow_left₀ two_ne_zero hr
  rw [he,chord_emb]
  apply (mul_le_mul_of_nonneg_left (Finset.sum_le_sum
    (fun a _ => pow_le_pow_left₀ (S.chord_nonneg _) (hh a) 2))
    (by positivity : 0 ≤ (Fintype.card Ω : ℝ)⁻¹)).trans_eq
  simp [hc]

#print axioms step_elt
end Disk.Collar
