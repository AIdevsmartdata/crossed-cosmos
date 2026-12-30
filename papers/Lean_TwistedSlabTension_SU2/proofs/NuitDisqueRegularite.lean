import NuitDisqueVitesses
import NuitDisquePlaquettes
import NuitDisqueGrille

/-!
The derivative identities on the two charts sum to the Cartesian
density on the four-dimensional grid.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter Real Axis
open scoped Topology ContDiff
set_option maxHeartbeats 850000

def exactCost (f : ℝ → ℝ) (x : Space) :=
  fieldCost f (x.2.re,x.2.im) x.1

lemma exactCost_eq (f : ℝ → ℝ) (x : Space) :
    exactCost f x = mass f (speed x.1.1 x.1.2) (area x.1.1 x.1.2) x.2 := rfl

lemma exactCost_cont {f : ℝ → ℝ} (hf : Collar.SmoothDisk f) :
    Continuous (exactCost f) := by
  have he : exactCost f = fun x =>
      mass f 0 0 x.2 +
      ((mass f 1 0 x.2 - mass f 0 0 x.2) * Function.uncurry speed x.1 +
      (mass f 0 1 x.2 - mass f 0 0 x.2) * Function.uncurry area x.1) := by
    funext x
    rw [exactCost_eq]
    unfold mass Cartesian Function.uncurry
    ring
  rw [he]
  have hm (g h : ℝ) : Continuous (fun x : Space => mass f g h x.2) :=
    (mass_cont hf g h).comp continuous_snd
  exact (hm 0 0).add ((((hm 1 0).sub (hm 0 0)).mul
    (continuous_speed.comp continuous_fst)).add
    (((hm 0 1).sub (hm 0 0)).mul (continuous_area.comp continuous_fst)))

lemma density_eq_sum (f : ℝ → ℝ) (b : Bool) (x : Space) (hz : x.2 ≠ 0) :
    ∑ p : Orient, ‖value (f ‖x.2‖) (grad f x) (potential b x) p‖^2 = exactCost f x := by
  let t := angle b x.2
  let u := q x.1.1 x.1.2
  let r := grad f x
  let a := potential b x
  let φ := f ‖x.2‖
  let T (i j : Fin 4) := Sample.tensor φ (r i) (r j) (a i) (a j)
  change (∑ p : Orient, ‖T p.val.1 p.val.2‖^2) = _
  rw [orient_sum (fun i j => ‖T i j‖^2),show T 2 3 = -T 3 2 from tensor_swap ..,norm_neg]
  change six φ (deriv f ‖x.2‖) (co x.2) (si x.2) ‖x.2‖ u
    (spin t u (d₁ x.1.1 x.1.2)) (spin t u (d₂ x.1.1 x.1.2)) = _
  exact (six_tensor _ _ _ _ _ _ _ _ (co_si hz) (norm_pos_iff.mpr hz)).trans
    (by rw [angle_sin b hz]; rfl)

lemma regular {f : ℝ → ℝ} (hf : Collar.SmoothDisk f)
    {b : Bool} {x : Space} (hx : side b x.2 ∈ Complex.slitPlane) :
    (wave f b).Regular (exactCost f) x :=
  ⟨(exactCost_cont hf).continuousAt,grad f x,potential b x,wave_jet hf hx,
    density_eq_sum _ _ _ (nonzero hx)⟩

#print axioms regular
end Disk.Quat
