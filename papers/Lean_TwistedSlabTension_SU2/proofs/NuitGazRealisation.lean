import NuitGazFacteurs
import NuitGazDeux

/-!
Physical reflection positivity for arbitrary bounded half-observables
with the correct value on each doubled marking.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open YM YM.Lattice YM.Wilson YM.RG YM.Copies MeasureTheory Filter Disk.Chess
set_option maxHeartbeats 2600000
set_option maxRecDepth 8192
variable {G : Gauge} {n : Side} (i : Axis) (t : Per n) (β : ℝ)
  {α : Type*} {edge : α → α → Bool}

def weighted (F : Config G n → ℝ) (U : Config G n) : ℝ :=
  bare β U * F U / partition G n β

def partialWeight (F : Config G n → ℝ) (z x : Config G n) : ℝ :=
  factor i t β z x * F (joint i t z x x) / Real.sqrt (partition G n β)

structure HalfTests (G : Gauge) (W : Pattern α → ℝ) (r : Mirror edge) where
  read : Pattern α → Bool → Config G n → ℝ
  expectation : ∀ S, W S = ∫ U, weighted β (fun V => read S true V * read S false V) U ∂prior G n
  integrable : ∀ S, Integrable (weighted β (fun V => read S true V * read S false V)) (prior G n)
  first : ∀ S z x y, read S true (joint i t z x y) = read S true (joint i t z x x)
  last : ∀ S z x y, read S false (joint i t z x y) = read S false (joint i t z y y)
  image : ∀ S b d U, rho i t U = U → read (r.double S b) d U = read S b U

local instance initLaw (G : Gauge) (n : Side) : IsProbabilityMeasure (prior G n) := by
  unfold prior
  infer_instance

variable {i t β} {W : Pattern α → ℝ} {r : Mirror edge}

def HalfTests.decompose (d : HalfTests i t β G W r) (hn : 2 ∣ n.val) : Split W r := by
  let R : Realization (prior G n) (fun p => joint i t p.1 p.2.1 p.2.2) W r :=
    { pres := joint_pres i t
      total := fun S => weighted β (fun V => d.read S true V * d.read S false V)
      part := fun S b => partialWeight i t β (d.read S b)
      integ := d.integrable
      mass := d.expectation
      sides := by
        intro S z x y
        simp only [weighted,partialWeight]
        rw [bare_joint i t hn,d.first S z x y,d.last S z x y,div_mul_div_comm,
          Real.mul_self_sqrt (partition_pos _).le]
        ring
      copy := by
        intro S b c
        funext z x
        rw [partialWeight,partialWeight,d.image _ _ _ _ (joint_reflect i t z x x hn)] }
  exact R.split

#print axioms HalfTests.decompose
end Disk.Engine.Planes
