import NuitHistoireBoite
import NuitDisqueQuaternion
import YM.Copies.L7.Vide.Vides

/-!
The exact signed reference field in native coordinates.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion Vide YM YM.Lattice Disk.Engine.Patch81
set_option maxHeartbeats 600000
set_option maxRecDepth 8192
variable {n : Side}

abbrev Field (n : Side) := Bond n → U

def gi : U := ⟨qI,unit_mem norm_qI⟩
def gj : U := ⟨qJ,unit_mem norm_qJ⟩
def gamma (d : Fin 4) : U :=
  if d = 0 then gi else if d = 1 then gj else 1

def vac (e : Bond n) : U := if e.1 e.2 = -1 then gamma e.2 else 1
 
def long (x : Site n) (d : Fin 4) :=
  (((x (YM.Copies.axesPerm d)).val : ℝ) - ((n.val / 4 : ℕ) : ℝ) - 1/2) / n.val

def rho (x : Site n) := Real.sqrt (long x 0 ^ 2 + long x 1 ^ 2)

lemma gamma_zero : gamma 0 = gi := if_pos rfl
lemma gamma_one : gamma 1 = gj := by simp [gamma]
lemma gamma_short {d : Fin 4} (h : 2 ≤ d) : gamma d = 1 := by
  rw [gamma,if_neg (by omega),if_neg (by omega)]

def kink (x : Site n) (i j : Fin 4) : Prop :=
  i = 0 ∧ j = 1 ∧ x i = -1 ∧ x j = -1

instance (x : Site n) (i j : Fin 4) : Decidable (kink x i j) := by
  unfold kink
  infer_instance

def pair (X : Field n) (x : Site n) (i j : Fin 4) : U :=
  X (x,i) * X (x+step i,j)

def defect (X : Field n) (x : Site n) (i j : Fin 4) : ℝ :=
  if kink x i j then ‖(pair X x i j : ℍ[ℝ]) + (pair X x j i : ℍ[ℝ])‖
  else ‖(pair X x i j : ℍ[ℝ]) - (pair X x j i : ℍ[ℝ])‖

def Small (X : Field n) (δ : ℝ) :=
  ∀ f ∈ tested n, defect X f.1 f.2.val.1 f.2.val.2 ≤ δ

lemma vac_step (x : Site n) (i j : Fin 4) (h : i ≠ j) :
    vac (x+step i,j) = vac (x,j) := by
  simp [vac,step_apply,h.symm]

lemma vac_anti (x : Site n) (i j : Fin 4) (h : kink x i j) :
    (pair vac x i j : ℍ[ℝ]) = -(pair vac x j i : ℍ[ℝ]) := by
  obtain ⟨rfl,rfl,ha,hb⟩ := h
  rw [pair,pair,vac_step _ 0 1 (by decide),vac_step _ 1 0 (by decide)]
  simp only [vac,ha,hb,if_true,gamma_zero,gamma_one]
  change qI * qJ = -(qJ * qI)
  rw [qIJ,qJI,neg_neg]

lemma vac_comm (x : Site n) (i j : Fin 4) (hij : i < j) (h : ¬ kink x i j) :
    pair vac x i j = pair vac x j i := by
  rw [pair,pair,vac_step _ i j hij.ne,vac_step _ j i hij.ne.symm]
  by_cases hj : 2 ≤ j
  · simp [vac,gamma_short hj]
  have hi : i = 0 := by omega
  have hj' : j = 1 := by omega
  by_cases hx : x i = -1
  · have hy : x j ≠ -1 := fun hh => h ⟨hi,hj',hx,hh⟩
    simp [vac,hy]
  · simp [vac,hx]

#print axioms vac_comm
#print axioms vac_anti
end Disk.Quat.Frame
