import NuitHistoireAction

/-!
For the mask, sort faces by their base points. A face based at a patch
centre is in the image of the corresponding test. Every other face lies
in one exterior comparison box.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {E : Mark} {Q : Rep G81 n} {m : ℕ}

lemma shift_near (x : Site n) (d : Step) :
    separation x (x + (if d.neg then d.vec else 0)) ≤ 1 := by
  cases h : d.neg
  · simp [separation_self]
  · rw [if_pos rfl,separation_comm,separation,add_sub_cancel_left,Step.vec,if_pos h,pdist_neg]
    exact pdist_step _

lemma send_near (s : Signed) (p : Face (Per n)) :
    separation (s.act p.1) (Face.send s 0 p).1 ≤ 2 := by
  simp only [Face.send,Face.lower,atFace,affine,add_zero]
  exact (separation_triangle _ _ _).trans (Nat.add_le_add (shift_near _ _) (shift_near _ _))

lemma face_near {x : Site n} (p : Face (Per n)) (h : separation x p.1 ≤ 2) :
    separation x (p.1+step p.2.val.1) ≤ 3 ∧ separation x (p.1+step p.2.val.2) ≤ 3 ∧
    separation x (p.1+step p.2.val.1+step p.2.val.2) ≤ 4 := by
  have hh (i : Axis) : separation x (p.1+step i) ≤ 3 :=
    (separation_triangle _ _ _).trans (Nat.add_le_add h (near_step _ _))
  exact ⟨hh _,hh _,(separation_triangle _ _ _).trans (Nat.add_le_add (hh _) (near_step _ _))⟩

lemma tested_face (hr : room Q m) {x : Site n} (hx : x ∈ centers n) (p : Face (Per n))
    (h : separation x p.1 ≤ 2) : p ∈ tested n := by
  have hn : 4000*4 < n.val := by unfold room Disk.Cut.radius at hr; omega
  obtain ⟨h1,h2,h12⟩ := face_near p h
  exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,center_near hx h (by omega),
    center_near hx h1 (by omega),center_near hx h2 (by omega),center_near hx h12 hn⟩

lemma remnant_face (hr : room Q m) (p : Face (Per n))
    (hp : p.1 ∉ Disk.Cut.remnant (centers n) (orientation E)) :
    ∃ (i : ↥E) (f : Face (Per n)), f ∈ tested n ∧ Face.send (Carre.mirror i.val) 0 f = p := by
  have hh : p.1 ∈ Finset.univ.biUnion (fun i : ↥E =>
      Disk.Cut.patch (centers n) (orientation E i)) := by
    by_contra he
    exact hp (Finset.mem_sdiff.mpr ⟨Finset.mem_univ _,he⟩)
  obtain ⟨i,_,hi⟩ := Finset.mem_biUnion.mp hh
  obtain ⟨x,hx,he⟩ := Finset.mem_image.mp hi
  let s := Carre.mirror i.val
  obtain ⟨f,rfl⟩ := Finite.injective_iff_surjective.mp (Face.injective_send s (0 : Site n)) p
  refine ⟨i,f,tested_face hr hx f ?_,rfl⟩
  have hv := send_near s f
  change s.act x = _ at he
  rw [← he,separation_comm,separation,← Signed.act_sub,pdist_invariant] at hv
  exact hv

lemma face_local {U V : Carre.Fine n} {R : ℕ} (p : Face (Per n)) (hr : 4 ≤ R)
    (ha : Agrees (Disk.Cut.box p.1 R) U V) : faceValue U p = faceValue V p := by
  obtain ⟨h1,h2,h12⟩ := face_near p (show separation p.1 p.1 ≤ 2 by simp [separation_self])
  have hv : separation p.1 (p.1+step p.2.val.2+step p.2.val.1) ≤ 4 := by
    rw [add_right_comm]; exact h12
  have h0 : separation p.1 p.1 ≤ R := by simp [separation_self]
  unfold faceValue
  rw [face_eq,face_eq,ha (p.1,p.2.val.1) h0 (h1.trans (by omega)),
    ha (p.1,p.2.val.2) h0 (h2.trans (by omega)),
    ha (p.1+step p.2.val.1,p.2.val.2) (h1.trans (by omega)) (h12.trans hr),
    ha (p.1+step p.2.val.2,p.2.val.1) (h2.trans (by omega)) (hv.trans hr)]

#print axioms remnant_face
#print axioms face_local
end Disk.Engine.Patch81
