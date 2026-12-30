import NuitDisqueAxeCalcul

/-!
The two short-coordinate energy coefficients of the twisted axis.
The integral is ordered with the first coordinate as inner variable.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Axis
open Set MeasureTheory Real
set_option maxHeartbeats 230000
set_option maxRecDepth 3400

def average (f : ℝ → ℝ → ℝ) :=
  ∫ y in (0:ℝ)..1, ∫ x in (0:ℝ)..1, f x y

lemma average_mono {f g : ℝ → ℝ → ℝ}
    (hf : Continuous (Function.uncurry f)) (hg : Continuous (Function.uncurry g))
    (h : ∀ x y, f x y ≤ g x y) : average f ≤ average g := by
  have hc (p : ℝ → ℝ → ℝ) (hp : Continuous (Function.uncurry p)) :
      Continuous (fun y => ∫ x in (0:ℝ)..1, p x y) := by
    apply intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    exact hp.comp (continuous_snd.prodMk continuous_fst)
  exact intervalIntegral.integral_mono_on zero_le_one
    ((hc f hf).intervalIntegrable _ _) ((hc g hg).intervalIntegrable _ _) fun y _ =>
      intervalIntegral.integral_mono_on zero_le_one
        ((hf.comp (continuous_id.prodMk continuous_const)).intervalIntegrable _ _)
        ((hg.comp (continuous_id.prodMk continuous_const)).intervalIntegrable _ _) fun x _ => h x y

def speed (x y : ℝ) := sq (d₁ x y) + sq (d₂ x y)
def area (x y : ℝ) := sq (cross (d₁ x y) (d₂ x y))
def G₀ := average speed
def H₁ := average area

abbrev VecField := ℝ × ℝ → V

lemma dot_cont {u v : VecField} (hu : ∀ i, Continuous (fun p => u p i))
    (hv : ∀ i, Continuous (fun p => v p i)) :
    Continuous (fun p => dot (u p) (v p)) :=
  (((hu 0).mul (hv 0)).add ((hu 1).mul (hv 1))).add ((hu 2).mul (hv 2))

lemma sq_cont {u : VecField} (hu : ∀ i, Continuous (fun p => u p i)) :
    Continuous (fun p => sq (u p)) := dot_cont hu hu

lemma continuous_d₁ (i : Fin 3) : Continuous (fun p : ℝ × ℝ => d₁ p.1 p.2 i) := by
  have hc : Continuous (fun p : ℝ × ℝ => den p.1 p.2) :=
    continuous_const.add ((c_cont.comp continuous_fst).mul (c_cont.comp continuous_snd))
  have hr (j : Fin 3) : Continuous (fun p : ℝ × ℝ => raw p.1 p.2 j) := by
    fin_cases j
    · exact cs_cont.comp continuous_snd
    · exact cs_cont.comp continuous_fst
    · exact (sn_cont.comp continuous_fst).mul (sn_cont.comp continuous_snd)
  have hp (j : Fin 3) : Continuous (fun p : ℝ × ℝ => dr p.1 p.2 j) := by
    fin_cases j
    · exact continuous_const
    · exact (sn_cont.comp continuous_fst).neg
    · exact (cs_cont.comp continuous_fst).mul (sn_cont.comp continuous_snd)
  have he := dot_cont (u := Function.uncurry dr) (v := Function.uncurry raw) hp hr
  have hh := he.div hc (fun _ => (den_pos _ _).ne')
  exact (continuous_const.mul ((hp i).sub (hh.mul (hr i)))).div hc.sqrt
    (fun _ => (Real.sqrt_pos.mpr (den_pos _ _)).ne')

lemma continuous_d₂ (i : Fin 3) : Continuous (fun p : ℝ × ℝ => d₂ p.1 p.2 i) := by
  have h (j : Fin 3) : Continuous (fun p : ℝ × ℝ => d₁ p.2 p.1 j) :=
    (continuous_d₁ j).comp (f := @Prod.swap ℝ ℝ) continuous_swap
  fin_cases i
  · exact h 1
  · exact h 0
  · exact h 2

lemma continuous_speed : Continuous (Function.uncurry speed) :=
  (sq_cont (u := Function.uncurry d₁) continuous_d₁).add
    (sq_cont (u := Function.uncurry d₂) continuous_d₂)

lemma continuous_area : Continuous (Function.uncurry area) := by
  unfold Function.uncurry area
  simp_rw [cross_sq]
  exact ((sq_cont (u := Function.uncurry d₁) continuous_d₁).mul
    (sq_cont (u := Function.uncurry d₂) continuous_d₂)).sub
    ((dot_cont (u := Function.uncurry d₁) (v := Function.uncurry d₂)
      continuous_d₁ continuous_d₂).pow 2)

lemma g_le : G₀ < 13.4 := by
  let f (x y : ℝ) := π^2 * (bound (c x) (c y) + bound (c y) (c x))
  have hc : Continuous (Function.uncurry f) := by unfold Function.uncurry f bound; fun_prop
  have h (x y : ℝ) : speed x y ≤ f x y := by
    unfold speed f
    rw [speed₁,speed₂,← mul_add]
    apply mul_le_mul_of_nonneg_left _ (sq_nonneg _)
    exact add_le_add (ratio_le ⟨c_nonneg _, c_le _⟩ ⟨c_nonneg _, c_le _⟩)
      (ratio_le ⟨c_nonneg _, c_le _⟩ ⟨c_nonneg _, c_le _⟩)
  apply (average_mono continuous_speed hc h).trans_lt
  unfold average f
  simp_rw [intervalIntegral.integral_const_mul]
  exact bound_int

lemma h_le : H₁ ≤ π^4 := by
  have h := average_mono (g := fun _ _ => π^4) continuous_area continuous_const area_le
  simpa [H₁,average] using h

#print axioms g_le
#print axioms h_le
end Disk.Axis
