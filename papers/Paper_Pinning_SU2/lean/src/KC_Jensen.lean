import KC_Paire2

/-! # Averaging over conjugations, then Jensen -/

open MeasureTheory Filter Topology Finset

namespace YM.Mur

open YM.MK (G Q haarG)

variable {T : Type*} [Fintype T]

attribute [local irreducible] haarG

/-- `h^r`. -/
noncomputable def cj (h : T → G) (r : G) : T → G := fun t => r * h t * r⁻¹

lemma cont_cj : Continuous (fun p : G × (T → G) => cj p.2 p.1) := by
  refine continuous_pi fun t => ?_
  show Continuous fun p : G × (T → G) => p.1 * p.2 t * p.1⁻¹
  have a : Continuous (fun p : G × (T → G) => p.1) := continuous_fst
  have b : Continuous (fun p : G × (T → G) => p.2 t) := (continuous_apply t).comp continuous_snd
  have ai : Continuous (fun p : G × (T → G) => p.1⁻¹) := a.inv
  exact (a.mul b).mul ai

lemma cont_cj_left (h : T → G) : Continuous (cj h) := by
  refine continuous_pi fun t => ?_
  show Continuous fun r : G => r * h t * r⁻¹
  have ai : Continuous (fun r : G => r⁻¹) := continuous_id.inv
  exact (continuous_id.mul continuous_const).mul ai

/-- `∫ f(h^r) dr ≥ f₁(h) + f(1) - f₁(1)`. -/
def MeanIneq (f1 f : (T → G) → ℝ) : Prop :=
  ∀ h, f1 h + f 1 - f1 1 ≤ ∫ r : G, f (cj h r) ∂haarG

lemma int_G {f : G → ℝ} (cf : Continuous f) : Integrable f haarG := integrable_cont haarG cf

lemma MeanIneq.add {f1 f g1 g : (T → G) → ℝ} (cf : Continuous f) (cg : Continuous g)
    (a : MeanIneq f1 f) (b : MeanIneq g1 g) :
    MeanIneq (fun h => f1 h + g1 h) (fun h => f h + g h) := by
  intro h
  have i1 : Integrable (fun r : G => f (cj h r)) haarG := int_G (cf.comp (cont_cj_left h))
  have i2 : Integrable (fun r : G => g (cj h r)) haarG := int_G (cg.comp (cont_cj_left h))
  have e := integral_add i1 i2
  have x := a h
  have y := b h
  show f1 h + g1 h + (f 1 + g 1) - (f1 1 + g1 1) ≤ ∫ r : G, (f (cj h r) + g (cj h r)) ∂haarG
  rw [e]
  linarith

lemma MeanIneq.sum {ι : Type*} [Fintype ι] {f1 f : ι → (T → G) → ℝ}
    (cf : ∀ k, Continuous (f k)) (a : ∀ k, MeanIneq (f1 k) (f k)) :
    MeanIneq (fun h => ∑ k, f1 k h) (fun h => ∑ k, f k h) := by
  intro h
  have i : ∀ k ∈ (univ : Finset ι), Integrable (fun r : G => f k (cj h r)) haarG :=
    fun k _ => int_G ((cf k).comp (cont_cj_left h))
  have e := integral_finset_sum (μ := haarG) univ i
  show (∑ k, f1 k h) + (∑ k, f k 1) - (∑ k, f1 k 1) ≤ ∫ r : G, (∑ k, f k (cj h r)) ∂haarG
  rw [e, ← sum_add_distrib, ← sum_sub_distrib]
  exact sum_le_sum fun k _ => a k h

lemma jensen_exp {g : G → ℝ} (cg : Continuous g) {l : ℝ} (hl : l ≤ ∫ r, g r ∂haarG) :
    Real.exp l ≤ ∫ r, Real.exp (g r) ∂haarG := by
  set m := ∫ r, g r ∂haarG with hm
  refine (Real.exp_le_exp.2 hl).trans ?_
  have t : ∀ r, Real.exp m * (1 + (g r - m)) ≤ Real.exp (g r) := by
    intro r
    have h1 := Real.add_one_le_exp (g r - m)
    have h2 := mul_le_mul_of_nonneg_left h1 (Real.exp_pos m).le
    rw [← Real.exp_add, add_sub_cancel] at h2
    rwa [add_comm 1]
  have i1 : Integrable (fun r => Real.exp m * (1 + (g r - m))) haarG :=
    int_G (continuous_const.mul (continuous_const.add (cg.sub continuous_const)))
  have i3 : Integrable (fun r => Real.exp (g r)) haarG := int_G cg.rexp
  have i := integral_mono i1 i3 t
  have ig : Integrable g haarG := int_G cg
  have ig' : Integrable (fun r => g r - m) haarG := ig.sub (integrable_const _)
  have e : ∫ r, Real.exp m * (1 + (g r - m)) ∂haarG = Real.exp m := by
    rw [integral_const_mul, integral_add (integrable_const _) ig',
      integral_sub ig (integrable_const _), integral_const, integral_const, probReal_univ,
      one_smul, one_smul, ← hm]
    ring
  rwa [e] at i

/-- Invariance of the product Haar measure under conjugation. -/
lemma integral_cj (r : G) (φ : (T → G) → ℝ) :
    ∫ h, φ (cj h r) ∂Measure.pi (fun _ : T => haarG)
      = ∫ h, φ h ∂Measure.pi (fun _ : T => haarG) := by
  set E : (T → G) ≃ᵐ (T → G) := MeasurableEquiv.piCongrRight fun _ : T =>
    (MeasurableEquiv.mulLeft r).trans (MeasurableEquiv.mulRight r⁻¹) with hE
  have mpc : MeasurePreserving ((MeasurableEquiv.mulLeft r).trans (MeasurableEquiv.mulRight r⁻¹))
      haarG haarG :=
    (measurePreserving_mul_right haarG r⁻¹).comp (measurePreserving_mul_left haarG r)
  have mp : MeasurePreserving E (Measure.pi fun _ : T => haarG)
      (Measure.pi fun _ : T => haarG) :=
    measurePreserving_pi _ _ (fun _ => mpc)
  have e : ∀ h : T → G, cj h r = E h := fun h => rfl
  simp only [e]
  exact mp.integral_comp' φ

lemma abs_step {α : Type*} [TopologicalSpace α] [CompactSpace α] [MeasurableSpace α]
    [OpensMeasurableSpace α] (ν : Measure α) [IsFiniteMeasure ν] {A B I : α → ℝ} (l : ℝ)
    (cA : Continuous A) (cB : Continuous B) (cI : Continuous I)
    (swap : ∫ h, Real.exp (B h) ∂ν = ∫ h, I h ∂ν) (point : ∀ h, Real.exp l * A h ≤ I h) :
    Real.exp l * ∫ h, A h ∂ν ≤ ∫ h, Real.exp (B h) ∂ν := by
  rw [swap, ← integral_const_mul]
  exact integral_mono ((integrable_cont ν cA).const_mul _) (integrable_cont ν cI) point

lemma swap_step {α : Type*} [TopologicalSpace α] [CompactSpace α] [MeasurableSpace α]
    [BorelSpace α] [SecondCountableTopology α] [LocallyCompactSpace α] (ν : Measure α)
    [IsProbabilityMeasure ν]
    (ρ : Measure G) [IsProbabilityMeasure ρ] (Φ : G → α → ℝ) (Ψ : α → ℝ)
    (c : Continuous (Function.uncurry Φ)) (inv : ∀ r, ∫ h, Φ r h ∂ν = ∫ h, Ψ h ∂ν) :
    Continuous (fun h => ∫ r, Φ r h ∂ρ) ∧ ∫ h, Ψ h ∂ν = ∫ h, ∫ r, Φ r h ∂ρ ∂ν := by
  have c3 : Continuous (Function.uncurry fun (h : α) (r : G) => Φ r h) := c.comp continuous_swap
  have h := continuous_parametric_integral_of_continuous (μ := ρ) c3 isCompact_univ
  simp only [Measure.restrict_univ] at h
  refine ⟨h, ?_⟩
  rw [← integral_integral_swap (integrable_cont (ρ.prod ν) c)]
  simp only [inv]
  rw [integral_const, probReal_univ, one_smul]

/-- Averaging over the conjugations, then Jensen. -/
theorem integral_le_of_mean {F F1 : (T → G) → ℝ} (cF : Continuous F) (cF1 : Continuous F1)
    (ineq : MeanIneq F1 F) :
    Real.exp (F 1) * ∫ h, Real.exp (F1 h) ∂Measure.pi (fun _ : T => haarG)
      ≤ Real.exp (F1 1) * ∫ h, Real.exp (F h) ∂Measure.pi (fun _ : T => haarG) := by
  have c2 : Continuous (Function.uncurry fun (r : G) (h : T → G) => Real.exp (F (cj h r))) :=
    (cF.comp cont_cj).rexp
  have s := swap_step (Measure.pi (fun _ : T => haarG)) haarG
    (fun r h => Real.exp (F (cj h r))) (fun h => Real.exp (F h)) c2
    (fun r => integral_cj r (fun h => Real.exp (F h)))
  have point : ∀ h, Real.exp (F 1 - F1 1) * Real.exp (F1 h)
      ≤ ∫ r : G, Real.exp (F (cj h r)) ∂haarG := by
    intro h
    have e : Real.exp (F 1 - F1 1) * Real.exp (F1 h) = Real.exp (F1 h + F 1 - F1 1) := by
      rw [← Real.exp_add]; congr 1; ring
    rw [e]
    exact jensen_exp (g := fun r => F (cj h r)) (cF.comp (cont_cj_left h)) (ineq h)
  have main := abs_step (Measure.pi (fun _ : T => haarG)) (F 1 - F1 1) cF1.rexp cF s.1 s.2 point
  have m := mul_le_mul_of_nonneg_left main (Real.exp_pos (F1 1)).le
  have e : ∀ Z : ℝ, Real.exp (F1 1) * (Real.exp (F 1 - F1 1) * Z) = Real.exp (F 1) * Z := by
    intro Z
    rw [← mul_assoc, ← Real.exp_add]; congr 2; ring
  rw [e] at m
  exact m

end YM.Mur
