import NuitGazCentral

/-!
Straightening the finite seam labels on the integer lattice. Its
residual central sign has exactly the Wilson seam curvature after
the coordinate permutation.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 2300000
set_option maxRecDepth 8192
variable {n : Side}
abbrev Bit := Disk.Wilson.Bit

def point (y : Site n) : PlanLean2.Site (Disk.Wilson.Square n.val) :=
  (index (y,0)).1

lemma point_step (y : Site n) (i : Axis) :
    point (y+step i) = point y + Pi.single (axesPerm.symm i) 1 := by
  change Carre.toSite _ (y + step i + (fun _ => 1)) = _
  rw [add_right_comm,Carre.toSite_step]
  rfl

lemma fixed_at (b : Bool) (U : Carre.Input n) (y : Site n) (i : Axis) :
    Carre.fixed n b U (y,i) =
      elt (fun k => U (Carre.sheetIndex k) (index (y,i))) (seam n (Carre.holo b) (y,i)) := by
  rw [Carre.fixed]
  congr 1
  funext k
  simp only [Carre.spread,Carre.eta,el,show (1:ℤ) ≠ -1 by decide,if_false,one_mul,
    Carre.linkE_apply,Carre.wires]
  exact Carre.restore_link (Carre.cube_sides n.val) (U (Carre.sheetIndex k)) (y + (fun _ => 1)) i

def bit (z : ℤ) : Bit := if z = -1 then 1 else 0

lemma bit_mul {z w : ℤ} (hz : z = 1 ∨ z = -1) (hw : w = 1 ∨ w = -1) :
    bit (z*w) = bit z + bit w := by
  rcases hz with rfl|rfl <;> rcases hw with rfl|rfl <;> decide

lemma bit_center (z : ℤ) : Disk.Wilson.center (bit z) = el z := by
  by_cases h : z = -1 <;> simp [h,bit,el,Disk.Wilson.center_zero,Disk.Wilson.center_one]

def labels (n : Side) (b : Bool) := seam n (Carre.holo b)
def here (x : Site n) (z : Cover) := wrap n z + x

lemma here_step (x : Site n) (z : Cover) (i : Axis) :
    here x (z+step i) = here x z + step i := by
  unfold here
  rw [map_add,wrap_step,add_right_comm]

structure Lift (x : Site n) (b : Bool) where
  code : Cover → Fin3 Om
  start : code 0 = 0
  next : ∀ z i, code (z+step i) = code z + labels n b (here x z,i)

def build (x : Site n) (b : Bool) : Lift x b :=
  let p := primitive (seam_flat (n:=n) (Carre.holo b)) x
  ⟨p.choose,p.choose_spec.1,p.choose_spec.2⟩

namespace Lift
variable {x : Site n} {b : Bool} (T : Lift x b)

lemma untranslated (z : Cover) : (T.code z).1 = 0 := by
  have he := const_of_steps (fun w => (T.code w).1) (fun w i => by
    have hz : (Carre.holo b i).1 = 0 := by fin_cases i <;> rfl
    simp only [T.next,Prod.fst_add,labels,seam]
    split <;> simp [hz]) z
  rw [he,T.start]
  rfl

def phase (z : Cover) (i : Axis) := sg (T.code z) (labels n b (here x z,i))
def mark (z : Cover) (i : Axis) : Bit := bit (T.phase z i)
def frame (z : Cover) : G81.El := elt 1 (T.code z)

lemma phase_or (z : Cover) (i : Axis) : T.phase z i = 1 ∨ T.phase z i = -1 := sg_or _ _

lemma normalize (U : Carre.Input n) (z : Cover) (i : Axis) :
    T.frame z * Carre.fixed n b U (here x z,i) * (T.frame (z+step i))⁻¹ =
      sign (T.mark z i) * emb Om (fun k => U (Carre.sheetIndex k) (index (here x z,i))) := by
  rw [fixed_at,frame,frame,T.next,labels,elt_transport,sign,← map_mul]
  congr 1
  funext k
  simp only [mark,phase,Pi.mul_apply,bit_center,T.untranslated,sub_zero]
  rfl

lemma curvature (z : Cover) (i j : Axis) (hij : i < j) :
    T.mark z i + T.mark (z+step i) j + T.mark (z+step j) i + T.mark z j =
      Disk.Wilson.seam b (point (here x z)) (axesPerm.symm i) (axesPerm.symm j) := by
  let y := here x z
  let s := labels n b
  have ha := T.phase_or z i
  have hb := T.phase_or (z+step i) j
  have hc := T.phase_or (z+step j) i
  have hd := T.phase_or z j
  have hp := sg_transport (T.code z) (s (y,i)) (s (y+step i,j)) (s (y+step j,i)) (s (y,j))
    (seam_flat (n:=n) (Carre.holo b) (y,⟨(i,j),hij⟩))
  have he := Carre.eta_face b y i j hij 0
  simp only [Carre.eta,mul_one] at he
  have he' : T.phase z i * T.phase (z+step i) j * T.phase (z+step j) i * T.phase z j =
      if kap b i j = true ∧ (Carre.idx (y,0)).2 i = 0 ∧ (Carre.idx (y,0)).2 j = 0
      then -1 else 1 := by
    simp only [phase,T.next,here_step]
    exact hp.trans he
  have hk := kap_perm b (axesPerm.symm i) (axesPerm.symm j)
  rw [Equiv.apply_symm_apply,Equiv.apply_symm_apply] at hk
  have hy (d : Axis) : point (here x z) (axesPerm.symm d) = 0 ↔ (Carre.idx (y,0)).2 d = 0 := by
    rw [← ZMod.val_eq_zero,← ZMod.val_eq_zero]
    unfold point index
    rw [Carre.toSite_coordinate,Equiv.apply_symm_apply]
    rfl
  unfold mark
  rw [← bit_mul ha hb,← bit_mul (signe_deux ha hb) hc,
    ← bit_mul (signe_deux (signe_deux ha hb) hc) hd,he',Disk.Wilson.seam,← hk]
  simp only [hy]
  split <;> decide

#print axioms normalize
#print axioms curvature
end Lift
end Disk.Engine.Patch81
