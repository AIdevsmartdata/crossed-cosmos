import NuitGazCellules

/-!
Comparison between reflection of the cells and the signed coordinate
action on the field. This accounts for the orientation of both edges.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Tiles
open YM YM.Lattice YM.Wilson YM.RG Disk.Chess.Torus
set_option maxHeartbeats 2200000
variable {n : Side} {m l : ℕ}

lemma rotate (q : PlaqAxes) (i : Axis) : PlaqAxes.rotate (flip i) q = q := by
  refine Subtype.ext ?_
  simp [PlaqAxes.rotate,PlaqAxes.ordered,flip,min_eq_left q.property.le,
    max_eq_right q.property.le]

lemma reflected_site (x : Site n) (i : Axis) (t : Per n) (j : Axis) :
    affine (flip i) (translation i t) x j = if j = i then 2*t - x j else x j := by
  by_cases h : j = i <;> simp [affine,flip,translation,Signed.act,h,sub_eq_neg_add]

lemma edge_shift (i d j : Axis) (n : Side) :
    (if ((posDir d).rotate (flip i)).neg then
      (((posDir d).rotate (flip i)).vec : Site n) else 0) j =
      if d = i ∧ j = i then -1 else 0 := by
  by_cases h : d = i
  · subst d
    by_cases hj : j = i <;> simp [Step.rotate,Step.vec,posDir,flip,step,hj]
  · simp [Step.rotate,posDir,flip,h]

lemma reflected_lower (f : Face (Per n)) (i : Axis) (t : Per n) (j : Axis) :
    Face.lower f (flip i) (translation i t) j =
      if j = i then 2*t - f.1 i - (if tangent f.2 i then 1 else 0) else f.1 j := by
  simp only [Face.lower,atFace,Pi.add_apply,reflected_site,edge_shift]
  by_cases h : j = i
  · subst j
    have hne := f.2.property.ne
    by_cases h₁ : f.2.val.1 = i
    · have h₂ : f.2.val.2 ≠ i := by rw [← h₁]; exact hne.symm
      simp [h₁,h₂,tangent,sub_eq_add_neg]
    · by_cases h₂ : f.2.val.2 = i <;> simp [h₁,h₂,tangent,sub_eq_add_neg]
  · simp [h]

variable [NeZero (m+m)]

theorem send (hl : 2 ∣ l) (hm : (m+m)*l = n.val) (f : Face (Per n)) (i : Axis)
    (a : Chess.Torus.Circle m) (c : Cells m) :
    Face.send (flip i) (translation i (plane l f i a)) (face l f c) =
      face l f (mirror i a c) := by
  refine Prod.ext ?_ (rotate _ _)
  funext j
  change Face.lower _ _ _ _ = _
  rw [reflected_lower]
  by_cases h : j = i
  · subst j
    have hv : (2:Per n) * ((l/2:ℕ):Per n) = l := by
      simpa only [Nat.cast_mul,Nat.cast_ofNat] using congrArg (fun x : ℕ => (x:Per n)) (Nat.mul_div_cancel' hl)
    simp only [face,plane,mirror,if_true,reflected_offset hm]
    by_cases ht : tangent f.2 i <;> simp only [ht, if_true, if_false] <;> linear_combination -hv
  · simp [face,mirror,h]

theorem chord (hl : 2 ∣ l) (hm : (m+m)*l = n.val)
    (f : Face (Per n)) (i : Axis) (a : Chess.Torus.Circle m) (c : Cells m)
    {G : Gauge} (U : Config G n) :
    G.chord (faceValue (pull (flip i) (translation i (plane l f i a)) U) (face l f c)) =
    G.chord (faceValue U (face l f (mirror i a c))) := by
  rw [Face.send_price U _ _ _ G.chord G.chord_inv (fun k g => G.chord_conj g k),
    send hl hm]

#print axioms send
#print axioms chord
end Disk.Engine.Tiles
