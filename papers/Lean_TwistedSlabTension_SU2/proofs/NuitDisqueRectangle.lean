import NuitDisqueIntegration
import NuitDisqueRiemann

/-!
The transverse grid can use the interval [-1/4,3/4]. The support
is inside its inscribed disk of radius 1/4. The half-step accounts
for centering at the midpoint of the marked face.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter MeasureTheory Set Real Profile
set_option maxHeartbeats 650000

def transverse (f : ℝ → ℝ) (g h : ℝ) (p : ℝ × ℝ) :=
  mass f g h (Complex.measurableEquivRealProd.symm p)

def lower : ℝ := -1/4

variable {f : ℝ → ℝ} (hf : Collar.SmoothDisk f)
include hf

lemma transverse_cont (g h : ℝ) : Continuous (transverse f g h) :=
  (mass_cont hf g h).comp Complex.equivRealProdCLM.symm.continuous

lemma transverse_integral (g h : ℝ) :
    (∫ x in lower..lower+1, ∫ y in lower..lower+1, transverse f g h (x,y)) =
      2 * radialEnergy g h f := by
  let I := Ioc lower (lower+1)
  have he : ∀ p : ℝ × ℝ, p ∉ I ×ˢ I → transverse f g h p = 0 := by
    intro p hp
    apply mass_out hf g h
    let z := Complex.measurableEquivRealProd.symm p
    have hr : |p.1| ≤ ‖z‖ := Complex.abs_re_le_norm z
    have hi : |p.2| ≤ ‖z‖ := Complex.abs_im_le_norm z
    by_contra! h
    apply hp
    change ‖z‖ < Profile.radius at h
    unfold I
    norm_num [mem_prod,mem_Ioc,lower,Profile.radius] at h ⊢
    obtain ⟨hb,hc⟩ := abs_le.mp hr
    obtain ⟨hd,hk⟩ := abs_le.mp hi
    constructor <;> constructor <;> linarith
  have hp : Integrable (transverse f g h) (volume.prod volume) :=
    Complex.volume_preserving_equiv_real_prod.symm.integrable_comp_of_integrable (mass_int hf g h)
  have hr : Integrable (transverse f g h) ((volume.restrict I).prod (volume.restrict I)) := by
    rw [Measure.prod_restrict]
    exact hp.restrict
  simp_rw [intervalIntegral.integral_of_le (show lower ≤ lower+1 by linarith)]
  rw [← integral_prod (transverse f g h) hr,Measure.prod_restrict,
    setIntegral_eq_integral_of_forall_compl_eq_zero he]
  exact (Complex.volume_preserving_equiv_real_prod.symm.integral_comp' (mass f g h)).trans
    (integral_cost hf g h)

lemma transverse_upper (g h : ℝ) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n : ℕ in atTop, Grid.mean2 n lower (1/2) (transverse f g h) ≤
      2 * radialEnergy g h f + 2 * ε := by
  rw [← transverse_integral hf g h]
  exact Grid.upper2 _ (by norm_num) (transverse_cont hf g h) hε

#print axioms transverse_upper
end Disk.Quat
