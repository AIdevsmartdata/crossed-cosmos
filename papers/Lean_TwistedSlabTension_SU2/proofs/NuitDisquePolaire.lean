import NuitDisqueRotation
import NuitDisqueEnergieTordue

/-!
Energy of the six polar curvature components of the radial ansatz.
The variable t is the ordinary angle divided by 2π. After the angular
change of variables, π absorbs both the volume factor and the 1/2.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Axis
open Set MeasureTheory Real Profile
open scoped ContDiff
set_option maxHeartbeats 250000
set_option maxRecDepth 4600

def polar (u v w : V) (r t a da : ℝ) :=
  let p := angular u
  let i := spin t u v
  let j := spin t u w
  r * (da^2 * (sq p / r^2 + sq i + sq j) +
    (a^2-a)^2 * ((sq (bracket p i) + sq (bracket p j)) / r^2 + sq (bracket i j)))

def density (r t a da x y : ℝ) :=
  polar (q x y) (d₁ x y) (d₂ x y) r t a da

def radialCoeff (r da : ℝ) := da^2/(4*r)
def speedCoeff (r a da : ℝ) := r * da^2 + a^2 * (1-a)^2 / r
def areaCoeff (r a : ℝ) := 4 * r * a^2 * (1-a)^2

lemma polar_eq (r t a da : ℝ) (u v w : V) (hu : sq u = 1) (hv : dot v u = 0)
    (hw : dot w u = 0) : polar u v w r t a da =
      radialCoeff r da + (speedCoeff r a da * sn t^2) * (sq v + sq w) +
      (areaCoeff r a * sn t^4) * sq (cross v w) := by
  unfold polar
  dsimp only
  rw [angular_sq _ hu,spin_sq _ _ _ hu hv,spin_sq _ _ _ hu hw,
    bracket_angular _ _ _ hu hv, bracket_angular _ _ _ hu hw,bracket_spin _ _ _ _ hu hv hw]
  unfold radialCoeff speedCoeff areaCoeff
  by_cases hr : r = 0
  · simp [hr]
  · field_simp
    ring

lemma density_eq (r t a da x y : ℝ) :
    density r t a da x y = radialCoeff r da +
      (speedCoeff r a da * sn t^2) * speed x y + (areaCoeff r a * sn t^4) * area x y :=
  polar_eq r t a da _ _ _ (q_sq x y) (tangent₁ x y) (tangent₂ x y)

lemma average_affine (a b d : ℝ) :
    average (fun x y => a + b * speed x y + d * area x y) = a + b * G₀ + d * H₁ := by
  have h (y : ℝ) :
      (∫ x in (0:ℝ)..1, a + b * speed x y + d * area x y) =
      a + b * (∫ x in (0:ℝ)..1, speed x y) + d * (∫ x in (0:ℝ)..1, area x y) := by
    have hs : Continuous (fun x => speed x y) :=
      continuous_speed.comp (f := fun x => (x,y)) (continuous_id.prodMk continuous_const)
    have ht : Continuous (fun x => area x y) :=
      continuous_area.comp (f := fun x => (x,y)) (continuous_id.prodMk continuous_const)
    rw [intervalIntegral.integral_add,intervalIntegral.integral_add,
      intervalIntegral.integral_const_mul,intervalIntegral.integral_const_mul]
    · simp
    all_goals exact Continuous.intervalIntegrable (by fun_prop) _ _
  have hs : Continuous (fun y => ∫ x in (0:ℝ)..1, speed x y) := by
    apply intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    exact continuous_speed.comp (f := @Prod.swap ℝ ℝ) continuous_swap
  have ht : Continuous (fun y => ∫ x in (0:ℝ)..1, area x y) := by
    apply intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    exact continuous_area.comp (f := @Prod.swap ℝ ℝ) continuous_swap
  unfold G₀ H₁ average
  simp_rw [h]
  rw [intervalIntegral.integral_add,intervalIntegral.integral_add,
    intervalIntegral.integral_const_mul,intervalIntegral.integral_const_mul]
  · simp
  all_goals exact Continuous.intervalIntegrable (by fun_prop) _ _

lemma angular_average (a b d : ℝ) :
    (∫ t in (0:ℝ)..1, a + b * sn t^2 + d * sn t^4) = a + b/2 + 3*d/8 := by
  have he (t : ℝ) : a + b * sn t^2 + d * sn t^4 =
      polynomial (a+b+d) (-b-2*d) d 0 0 (c t) := by
    unfold polynomial c
    linear_combination (b+d*(sn t^2+1-cs t^2)) * (trig t)
  simp_rw [he]
  rw [quadrature]
  ring

lemma polar_average (r : ℝ) (f : ℝ → ℝ) :
    (∫ t in (0:ℝ)..1, average (density r t (f r) (deriv f r))) = radialCost G₀ H₁ f r := by
  have he (t a da : ℝ) : average (density r t a da) =
      radialCoeff r da + (speedCoeff r a da * G₀) * sn t^2 +
      (areaCoeff r a * H₁) * sn t^4 := by
    rw [show density r t a da = _ from funext (fun x => funext (density_eq r t a da x)),
      average_affine]
    ring
  simp_rw [he]
  rw [angular_average]
  unfold radialCost radialCoeff speedCoeff areaCoeff
  ring

def polarEnergy (f : ℝ → ℝ) : ℝ :=
  π * (∫ r in (0:ℝ)..Profile.radius, ∫ t in (0:ℝ)..1,
    average (density r t (f r) (deriv f r)))

lemma polarEnergy_eq (f : ℝ → ℝ) : polarEnergy f = radialEnergy G₀ H₁ f := by
  unfold polarEnergy
  simp_rw [polar_average]
  rfl

theorem competitor :
    ∃ (f : ℝ → ℝ) (η : ℝ), 0 < η ∧ 4 * η < Profile.radius ∧
      ContDiff ℝ ∞ f ∧ (∀ r ≤ η, f r = 0) ∧ (∀ r ≥ Profile.radius - η, f r = 1) ∧
      polarEnergy f < 45.6 := by
  obtain ⟨f,η,h,h',hf,h₀,h₁,he⟩ := twisted_profile
  exact ⟨f,η,h,h',hf,h₀,h₁,(polarEnergy_eq f).trans_lt he⟩

#print axioms competitor
end Disk.Axis
