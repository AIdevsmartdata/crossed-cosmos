import NuitGazMilieu
import NuitGazFacteurs
import NuitHistoireBande
import NuitHistoireChaine

/-!
Two disjoint regions suffice for a fixed reflection, irrespective of
the number of selected cells in each half. The protected margin is
propagated through the actual RG footprints at each step.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open YM.Next.UVStress YM.Cells Chain Tiles Disk.Chess.Torus
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 1900000
set_option maxRecDepth 8192
variable {n : Side} {H : YM.RG.History G81} {i : Axis} {j J h m l R : ℕ}

def strip (n : Side) (i : Axis) (R : ℕ) (b : Bool) : Set (Site n) :=
  {y | band (!b) n.val R (Lattice.lift y i)}

def zone (H : YM.RG.History G81) (i : Axis) (j : ℕ) (b : Bool) :=
  strip (H.S.side j 0) i (margin H j) b

theorem zone_step (H : YM.RG.History G81) (i : Axis) (j : ℕ) (b : Bool) :
    shadow (H.levels.clock.op j 0) (zone H i j b) ⊆ zone H i (j+1) b := by
  rintro _ ⟨x,hx,z,hz,rfl⟩
  let S := H.levels.clock.op j 0
  let f := H.S.side (j+1) 0
  let v : Cover := z + S.patch.L.val • Lattice.lift x
  have hy : wrap f z + S.ratio.embed x = wrap f v := by
    unfold v
    rw [map_add]
    rfl
  change band (!b) _ _ _ at hx
  have hv : band (!b) f.val (margin H (j+1)) (v i) := by
    simp only [v,Pi.add_apply,nsmul_eq_mul]
    exact band_step S.patch.L.property S.sizes (margin_paid H j) hx
      ⟨(box_test.mp hz).1 _,(box_test.mp hz).2 _⟩
  have he : Lattice.lift (wrap f v) i = v i := by
    apply (ZMod.valMinAbs_spec _ _).mpr
    refine ⟨rfl, ?_⟩
    change -(f.val : ℤ) < v i*2 ∧ v i*2 ≤ f.val
    rw [mul_comm]
    exact band_centers hv
  change band (!b) _ _ _
  rw [hy,he]
  exact hv

lemma disjoint (H : YM.RG.History G81) (i : Axis) (j : ℕ) :
    Pairwise (Disjoint on zone H i j) := by
  intro b c hbc
  refine Set.disjoint_left.mpr fun x hx hy => ?_
  cases b <;> cases c <;> simp [zone,strip,band,sideSign] at hx hy hbc <;> omega

lemma left {y : Site n} (hy : y ∈ strip n i R true) (d : Axis) :
    pos i 0 (y,d) := by
  have h := val_of_band y (m := R) i hy
  simp only [pos,sub_zero]
  exact ⟨h.2,Or.inr h.1⟩

lemma right {y : Site n} (hy : y ∈ strip n i R false) (d : Axis) :
    neg i 0 (y,d) := by
  simp only [strip,Set.mem_setOf,band,sideSign,Bool.not_false,if_true] at hy
  have he : ((((Lattice.lift y i + n.val).toNat : ℕ):Per n)) = y i := by
    rw [← Int.cast_natCast,Int.toNat_of_nonneg (by omega),Int.cast_add,Int.cast_natCast,
      ZMod.natCast_self,add_zero]
    exact ZMod.coe_valMinAbs _
  have hv : (y i).val = (Lattice.lift y i + n.val).toNat :=
    (congrArg ZMod.val he.symm).trans (ZMod.val_natCast_of_lt (by omega))
  simp only [neg,sub_zero]
  exact Or.inl (by omega)

lemma agree_first {G : Gauge} (i : Axis) (R : ℕ) (z x y : Config G n) :
    Agrees (strip n i R true) (joint i 0 z x y) (joint i 0 z x x) := by
  rintro ⟨p,d⟩ hp _
  exact first_half i 0 z x y _ (not_both i 0 _ (left hp d))

lemma agree_last {G : Gauge} (i : Axis) (R : ℕ) (z x y : Config G n) :
    Agrees (strip n i R false) (joint i 0 z x y) (joint i 0 z y y) := by
  rintro ⟨p,d⟩ hp _
  exact last_half i 0 z x y _ (fun h => not_both i 0 _ h (right hp d))

lemma strip_of_val {y : Site n} {b : Bool}
    (hy : if b then R < (y i).val ∧ 2*((y i).val+R) < n.val
          else R < n.val - (y i).val ∧ 2*(n.val-(y i).val+R) < n.val) :
    y ∈ strip n i R b := by
  have hv := ZMod.val_lt (y i)
  cases b <;> simp [strip,band,sideSign] at hy ⊢
  · have he : Lattice.lift y i = (y i).val - (n.val:ℤ) := by
      apply (ZMod.valMinAbs_spec _ _).mpr
      exact ⟨by rw [Int.cast_sub,Int.cast_natCast,Int.cast_natCast,ZMod.natCast_self,
        ZMod.natCast_zmod_val,sub_zero],by constructor <;> omega⟩
    rw [he]
    omega
  · have he : Lattice.lift y i = ((y i).val:ℤ) := by
      apply (ZMod.valMinAbs_spec _ _).mpr
      exact ⟨by rw [Int.cast_natCast,ZMod.natCast_zmod_val],by constructor <;> omega⟩
    rw [he]
    omega

variable [NeZero (m+m)]

lemma strip_face (hR : R+2 < l/2) (hm : (m+m)*l = n.val)
    (f : Face (Per n)) (i : Axis) (a : Chess.Torus.Circle m) (c : Cells m) :
    Border (centred l f i a c) (fun e => e.1 ∈ strip n i R (half i a c) ∧
      e.1 + step e.2 ∈ strip n i R (half i a c)) := by
  let x := (centred l f i a c).1
  have hs (y : Site n) (hy : y i = x i ∨ y i = x i + 1) :
      y ∈ strip n i R (half i a c) := by
    apply strip_of_val
    rcases hy with he|he
    · simpa only [he,x,Nat.cast_zero,add_zero] using interval hR hm f i a c 0 (by decide)
    · simpa only [he,x,Nat.cast_one] using interval hR hm f i a c 1 (by decide)
  have ho (d : Axis) : x + step d ∈ strip n i R (half i a c) := by
    apply hs
    by_cases h : i = d <;> simp [step_apply,h]
  have ht (d e : Axis) (hde : d ≠ e) :
      x + step d + step e ∈ strip n i R (half i a c) := by
    apply hs
    by_cases hd : i = d
    · subst d
      simp [step_apply,hde]
    · by_cases he : i = e <;> simp [step_apply,hd,he,hde.symm]
  exact ⟨⟨hs x (Or.inl rfl),ho _⟩,⟨hs x (Or.inl rfl),ho _⟩,
    ⟨ho _,ht _ _ f.2.property.ne⟩,⟨ho _,ht _ _ f.2.property.ne.symm⟩⟩

#print axioms zone_step
#print axioms strip_face
end Disk.Engine.Planes
