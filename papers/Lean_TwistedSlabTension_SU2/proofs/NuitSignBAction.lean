import YM.Copies.Spectre

/-! Bounded real observables as multiplication operators on the spatial L² space. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory
open MassGap.SlabTransferAdjoint

structure Observable (X : Type) [MeasurableSpace X] where
  val : X → ℝ
  meas : Measurable val
  bound : ∀ x, |val x| ≤ 1

variable {X : Type} [MeasurableSpace X] {μ : Measure X}

lemma abs_mem (f : Lp ℝ 2 μ) : MemLp (fun x => |f x|) 2 μ := by
  simpa only [Real.norm_eq_abs] using (Lp.memLp f).norm

def modulus (f : Lp ℝ 2 μ) : Lp ℝ 2 μ := (abs_mem f).toLp _

lemma modulus_ae (f : Lp ℝ 2 μ) : ⇑(modulus f) =ᵐ[μ] fun x => |f x| :=
  (abs_mem f).coeFn_toLp

lemma modulus_norm (f : Lp ℝ 2 μ) : ‖modulus f‖ = ‖f‖ := by
  have he : ‖modulus f‖ ^ 2 = ‖f‖ ^ 2 := by
    rw [norm_sq_eq_integral,norm_sq_eq_integral]
    apply integral_congr_ae
    filter_upwards [modulus_ae f] with x hx
    rw [hx,sq_abs]
  nlinarith only [he,norm_nonneg (modulus f),norm_nonneg f]

namespace Observable

variable (u : Observable X)

lemma small (f : Lp ℝ 2 μ) (x : X) : ‖u.val x * f x‖ ≤ ‖f x‖ := by
  rw [norm_mul,Real.norm_eq_abs]
  exact mul_le_of_le_one_left (norm_nonneg _) (u.bound x)

lemma mem (f : Lp ℝ 2 μ) : MemLp (fun x => u.val x * f x) 2 μ :=
  (Lp.memLp f).mono (u.meas.aestronglyMeasurable.mul (Lp.memLp f).1)
    (Filter.Eventually.of_forall (u.small f))

def applyTo (f : Lp ℝ 2 μ) : Lp ℝ 2 μ := (u.mem f).toLp _

lemma applyTo_ae (f : Lp ℝ 2 μ) : ⇑(u.applyTo f) =ᵐ[μ] fun x => u.val x * f x :=
  (u.mem f).coeFn_toLp

lemma norm_applyTo (f : Lp ℝ 2 μ) : ‖u.applyTo f‖ ≤ ‖f‖ := by
  apply Lp.norm_le_norm_of_ae_le
  filter_upwards [u.applyTo_ae f] with x hx
  rw [hx]
  exact u.small f x

def lin (μ : Measure X) : Lp ℝ 2 μ →ₗ[ℝ] Lp ℝ 2 μ where
  toFun := u.applyTo
  map_add' f g := by
    apply Lp.ext
    filter_upwards [u.applyTo_ae (f+g),Lp.coeFn_add f g,Lp.coeFn_add (u.applyTo f) (u.applyTo g),
      u.applyTo_ae f,u.applyTo_ae g] with x hx h1 h2 h3 h4
    rw [hx,h1,h2]
    simp only [Pi.add_apply,h3,h4,mul_add]
  map_smul' c f := by
    apply Lp.ext
    filter_upwards [u.applyTo_ae (c • f),Lp.coeFn_smul c f,Lp.coeFn_smul c (u.applyTo f),
      u.applyTo_ae f] with x hx h1 h2 h3
    rw [hx,h1]
    simp only [RingHom.id_apply,h2,Pi.smul_apply,h3,smul_eq_mul,mul_left_comm]

def act (μ : Measure X) : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ :=
  (u.lin μ).mkContinuous 1 fun f => by rw [one_mul]; exact u.norm_applyTo f

lemma act_ae (f : Lp ℝ 2 μ) : ⇑(u.act μ f) =ᵐ[μ] fun x => u.val x * f x :=
  u.applyTo_ae f

lemma norm_act (f : Lp ℝ 2 μ) : ‖u.act μ f‖ ≤ ‖f‖ := u.norm_applyTo f

#print axioms act
#print axioms modulus_norm
end Observable
end Tension.Detect
