import NuitGazDemi

/-!
A plaquette is entirely on one side of the planes, with shared links
allowed on the planes. The same four links can be tested for locality
at the observation scale.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open YM YM.Lattice YM.Wilson YM.RG YM.Copies
set_option maxHeartbeats 2400000
variable {G : Gauge} {n : Side} (i : Axis) (t : Per n)

def Border (f : Face (Per n)) (Q : Bond n → Prop) : Prop :=
  Q (f.1,f.2.val.1) ∧ Q (f.1,f.2.val.2) ∧
  Q (f.1+step f.2.val.1,f.2.val.2) ∧ Q (f.1+step f.2.val.2,f.2.val.1)

lemma same_face (f : Face (Per n)) {u v : Config G n}
    (h : Border f (fun e => u e = v e)) :
    faceValue u f = faceValue v f := by
  obtain ⟨x,⟨⟨a,b⟩,hab⟩⟩ := f
  simp only [Border] at h
  unfold faceValue
  rw [face_eq,face_eq]
  simp only [h.1,h.2.1,h.2.2.1,h.2.2.2]

lemma Border.mono {f : Face (Per n)} {P Q : Bond n → Prop}
    (h : Border f P) (hh : ∀ e, P e → Q e) : Border f Q :=
  ⟨hh _ h.1, hh _ h.2.1, hh _ h.2.2.1, hh _ h.2.2.2⟩

lemma forward (hn : 2 ∣ n.val) {x : Site n} (hx : 2 * (x i - t).val < n.val)
    {a b : Axis} (hab : a ≠ b) : ¬neg i t (x + step a,b) := by
  by_cases ha : a = i
  · subst a
    have hh := hab.symm
    obtain ⟨k,hk⟩ := hn
    simp only [neg,Pi.add_apply,step_apply,if_true,
      show x i + 1 - t = x i - t + 1 by ring,plus,hh,false_and,or_false]
    split <;> omega
  · simp only [neg,Pi.add_apply,step_apply,Ne.symm ha,if_false,add_zero]
    omega

lemma backward {x : Site n} (hx : n.val ≤ 2 * (x i - t).val)
    {a b : Axis} (hab : a ≠ b) : ¬pos i t (x + step a,b) := by
  by_cases ha : a = i
  · subst a
    have hh := hab.symm
    simp only [pos,Pi.add_apply,step_apply,if_true,
      show x i + 1 - t = x i - t + 1 by ring,plus,hh,false_or]
    split <;> omega
  · simp only [pos,Pi.add_apply,step_apply,Ne.symm ha,if_false,add_zero]
    omega

lemma one_side (hn : 2 ∣ n.val) (f : Face (Per n)) :
    Border f (fun e => ¬neg i t e) ∨ Border f (fun e => ¬pos i t e) := by
  rcases lt_or_ge (2*(f.1 i - t).val) n.val with h|h
  · exact Or.inl ⟨by simp only [neg]; omega, by simp only [neg]; omega,
      forward i t hn h f.2.property.ne,forward i t hn h f.2.property.ne.symm⟩
  · exact Or.inr ⟨by simp only [pos]; omega, by simp only [pos]; omega,
      backward i t h f.2.property.ne,backward i t h f.2.property.ne.symm⟩

#print axioms same_face
#print axioms one_side
end Disk.Engine.Planes
