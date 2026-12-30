import NuitGazSpin
import NuitDisqueCoordonnees
import NuitHistoireBords

/-!
Real chart around a centre of the physical body. The short
coordinates are unwrapped and the long coordinates never cross
a seam on the enlarged box.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {r : ℕ} {b x : Site n}

def shortAt (b x : Site n) (i : Fin 4) :=
  ((x i).val:ℝ) / n.val + (period b x i : ℝ)

def coords (b x : Site n) : Space :=
  ((shortAt b x 0,shortAt b x 1),⟨long x 0,long x 1⟩)

lemma coords_self (b : Site n) (i : Fin 4) : period b b i = 0 := by
  simp [period,Lattice.lift]

lemma long_range (hn : 12000 < n.val) (hr : 10000*r ≤ n.val)
    (hb : b ∈ body n) (hx : x ∈ Disk.Cut.box b r) (j : Fin 4) (hj : j = 0 ∨ j = 1) :
    0 < (x (axesPerm j)).val ∧ (x (axesPerm j)).val + 2 < n.val := by
  have hh := hb j hj
  have hy : separation b x ≤ r := hx
  have he := val_near hy (axesPerm j) (by omega) (by omega)
  omega

lemma shortAt_step (hn : 12000 < n.val) (hr : 10000*r ≤ n.val)
    (hx : x ∈ Disk.Cut.box b r) (i j : Fin 4) :
    shortAt b (x+step j) i = shortAt b x i + if i=j then (n.val:ℝ)⁻¹ else 0 := by
  have he := period_shift b (r:=r) (by omega) hx i j
  have hp : (0:ℝ) < n.val := by exact_mod_cast n.property
  unfold shortAt
  by_cases h : i = j <;> simp only [h,if_true,if_false] at he ⊢
  · have hh : (((x+step j : Site n) j).val:ℝ) + (period b (x+step j) j:ℝ) * n.val =
        (x j).val + (period b x j:ℝ) * n.val + 1 := by exact_mod_cast he
    field_simp
    linarith
  · have hh : (((x+step j : Site n) i).val:ℝ) + (period b (x+step j) i:ℝ) * n.val =
        (x i).val + (period b x i:ℝ) * n.val + 0 := by exact_mod_cast he
    field_simp
    linarith

lemma long_axis (hn : 12000 < n.val) (hr : 10000*r ≤ n.val)
    (hb : b ∈ body n) (hx : x ∈ Disk.Cut.box b r) (i j : Fin 4) (hi : i=0 ∨ i=1) :
    long (x+step j) i = long x i + if axesPerm i=j then (n.val:ℝ)⁻¹ else 0 := by
  by_cases h : axesPerm i = j
  · have hw := (long_range hn hr hb hx i hi).2
    have hh : (x (axesPerm i) + 1).val = (x (axesPerm i)).val + 1 := by
      rw [show x (axesPerm i) + 1 = (((x (axesPerm i)).val + 1:ℕ) : Per n) by simp,
        ZMod.val_natCast_of_lt (by omega)]
    rw [long,long,Pi.add_apply,step_apply,if_pos h,hh,Nat.cast_succ,if_pos h]
    ring
  · simp [long,step_apply,h]

lemma coords_step (hn : 12000 < n.val) (hr : 10000*r ≤ n.val)
    (hb : b ∈ body n) (hx : x ∈ Disk.Cut.box b r) (j : Fin 4) :
    coords b (x+step j) = slide (coords b x) (direction j) (n.val:ℝ)⁻¹ := by
  have h₀ := shortAt_step hn hr hx 0 j
  have h₁ := shortAt_step hn hr hx 1 j
  have h₂ := long_axis hn hr hb hx 0 j (Or.inl rfl)
  have h₃ := long_axis hn hr hb hx 1 j (Or.inr rfl)
  rw [show axesPerm 0 = 3 from rfl] at h₂
  rw [show axesPerm 1 = 2 from rfl] at h₃
  unfold coords
  rw [h₀,h₁,h₂,h₃]
  apply Prod.ext
  · apply Prod.ext <;> fin_cases j <;> simp [slide,direction]
  · apply Complex.ext <;> fin_cases j <;> simp [slide,direction]

#print axioms coords_step
end Disk.Quat.Frame
