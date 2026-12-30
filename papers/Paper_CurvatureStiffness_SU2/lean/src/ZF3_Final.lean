import ZF_MK
import ZF_Haar
import ZF3_Variation
import ZF3_Weight
import ZF3_Motion
import ZF3_Closure

open MeasureTheory
namespace YM.MK

variable (μ : Measure G) [IsProbabilityMeasure μ] [μ.IsMulRightInvariant]
  [μ.IsInvInvariant]

theorem conv2_Hs_le {f : Q → ℝ} (hf : Adm f) {U X : Q}
    (hU : ‖U‖ = 1) (hX : UnitIm X) :
    Hs (conv2 μ f f) U X ≤ (∫ V : G, Hs f V X * weight2 μ f U V ∂μ) / 2 := by
  have he : (fun t => conv2 μ f f (U * rot X t)) =
      fun t => ∫ V, pairStep f U X t V ∂μ := by
    funext t
    have e := conv2_transport μ (f := f) hf hU hX (1/2*t) (1/2*t)
    rwa [show (1:ℝ)/2*t + 1/2*t = t by ring] at e
  have h := pairStep_variation μ hf hU hX
  have hel : (fun t => Real.log (conv2 μ f f (U * rot X t))) =
      fun t => Real.log (∫ V, pairStep f U X t V ∂μ) :=
    congrArg (fun g : ℝ → ℝ => fun s => Real.log (g s)) he
  rw [← hel] at h
  refine h.trans_eq ?_
  let W : G := ⟨U, by simpa using hU⟩
  let p := fun V : G => f V * f (star (V:Q) * U)
  have cv : Continuous (fun V : G => (V:Q)) := continuous_subtype_val
  have cp : Continuous p := (hf.smooth.continuous.comp cv).mul
      (hf.smooth.continuous.comp (cv.star.mul continuous_const))
  have ch := continuous_Hs hf hX
  have ch' : Continuous (fun V : G => Hs f (star (V:Q) * U) X) := by
    have e : (fun V : G => Hs f (star (V:Q) * U) X) =
        (fun V : G => Hs f V X) ∘ (fun V : G => V⁻¹ * W) := by
      funext V
      change _ = Hs f ((↑(V⁻¹) : Q) * U) X
      rw [f3_inv_coe]
    rw [e]
    exact ch.comp (continuous_inv.mul continuous_const)
  have hu : (∫ v : G, ((Hs f v X + Hs f (star (v:Q) * U) X) / 4) * p v ∂μ) =
      ((∫ v : G, Hs f v X * p v ∂μ) + (∫ v : G, Hs f v X * p v ∂μ)) / 4 := by
    simp_rw [div_mul_eq_mul_div, add_mul]
    rw [integral_div, integral_add (μ := μ)
      (integrable_of_cont μ (f := fun v : G => Hs f v X * p v) (ch.mul cp))
      (integrable_of_cont μ (f := fun v : G => Hs f (star (v : Q) * U) X * p v) (ch'.mul cp))]
    exact congrArg (fun y => ((∫ v : G, Hs f v X * p v ∂μ) + y) / 4)
      (conv2_swap μ hf (fun q => Hs f q X) hU)
  unfold p at hu
  rw [hu]
  simp only [weight2, ← mul_div_assoc, integral_div, conv2]
  ring

theorem conv2_half {f : Q → ℝ} (hf : Adm f) {K : ℝ} (h : Stiff f K) :
    Stiff (conv2 μ f f) (K / 2) := by
  intro U X hU hX
  refine (conv2_Hs_le μ hf hU hX).trans ?_
  obtain ⟨smooth, pos, mass⟩ := weight2_data μ hf hU
  have cw : Continuous (fun v : G => weight2 μ f U v) := smooth.continuous.comp continuous_subtype_val
  have hbound := avg_le μ (h := fun v : G => Hs f v X) (b := fun _ => K)
    cw (continuous_Hs hf hX) continuous_const (fun v => (pos _ (norm_coe v)).le)
    (fun v => h _ _ (norm_coe v) hX)
  rw [integral_const_mul, mass, mul_one] at hbound
  exact div_le_div_of_nonneg_right hbound (by norm_num)

theorem convFacts_proved [μ.IsMulLeftInvariant] : ConvFacts μ :=
  ⟨fun _ hf => conv2_adm μ hf,
   fun _ hf _ _ hs _ hU => weight2_stiff μ hf hs hU,
   fun _ hf _ hU => weight2_data μ hf hU,
   fun _ hf _ _ hs => conv2_half μ hf hs,
   fun _ hf _ _ hU hX => conv2_Hs_le μ hf hU hX⟩

theorem haar_stiff_step {f : Q → ℝ} (hf : Adm f) {J : ℝ} (h0 : 0 ≤ J)
    (h : Stiff f J) : Stiff (T haarG f) (J - J / (12 + 6 * J)) :=
  stiff_step haarG (convFacts_proved haarG) hf h0 h

#print axioms convFacts_proved
#print axioms haar_stiff_step
end YM.MK

