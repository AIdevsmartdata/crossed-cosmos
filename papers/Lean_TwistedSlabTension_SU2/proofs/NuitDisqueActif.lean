import NuitDisquePerturbation

/-!
Physical small-face tests activate every retained row at a centre.
A signed face channel can shift its base by two single steps. We
include both further steps to the opposite face vertex.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Collar
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 650000

variable {G : Gauge} {n : Side}

lemma shift_bound (x : Site n) (d : Step) :
    separation x (x + (if d.neg then d.vec else 0)) ≤ 1 := by
  by_cases hd : d.neg = true
  · rw [if_pos hd,separation_comm,separation,add_sub_cancel_left,Step.vec,if_pos hd,pdist_neg]
    exact pdist_step _
  · simp [hd]

lemma lower_bound (p : Face (Per n)) (s : Signed) :
    separation (s.act p.1) (Face.send s 0 p).1 ≤ 2 := by
  change separation _ (Face.lower p s 0) ≤ _
  unfold Face.lower atFace affine
  rw [add_zero]
  let a := (posDir p.2.val.1).rotate s
  let b := (posDir p.2.val.2).rotate s
  exact (separation_triangle _ (s.act p.1 + (if a.neg then a.vec else 0)) _).trans
    (Nat.add_le_add (shift_bound _ a) (shift_bound _ b))

lemma next_vertex (x y : Site n) (i : Axis) :
    separation x (y + Lattice.step i) ≤ separation x y + 1 := by
  apply (separation_triangle x y _).trans
  apply Nat.add_le_add_left
  rw [separation_comm,separation,add_sub_cancel_left]
  exact pdist_step _

def internal (box : Set (Site n)) (p : Face (Per n)) :=
  p.1 ∈ box ∧ p.1 + Lattice.step p.2.val.1 ∈ box ∧
  p.1 + Lattice.step p.2.val.2 ∈ box ∧
  p.1 + Lattice.step p.2.val.1 + Lattice.step p.2.val.2 ∈ box

lemma activate (Q : Rep G n) (m : ℕ) (mask : Finset (Site n)) (box : Set (Site n))
    (X : Config G n)
    (room : ∀ x ∈ mask, ∀ y, separation x y ≤ radius Q.clip Q.p m → y ∈ box)
    (small : ∀ p, internal box p → G.chord (faceValue X p) ≤ Q.p.threshold) :
    Active Q mask X := by
  intro x hx s p
  by_cases hp : separation ((s⁻¹).act x) p.1 + 4 ≤ radius Q.clip Q.p m
  · let e := Face.send s 0 p
    have hu : separation x (s.act p.1) = separation ((s⁻¹).act x) p.1 := by
      rw [← separation_signed ((s⁻¹).act x) p.1 s, Signed.act_inv]
    have he : separation x e.1 + 2 ≤ radius Q.clip Q.p m := by
      have hh := separation_triangle x (s.act p.1) e.1
      have hd : separation (s.act p.1) e.1 ≤ 2 := lower_bound p s
      omega
    have hm : internal box e := by
      have h₁ := next_vertex x e.1 e.2.val.1
      have h₂ := next_vertex x e.1 e.2.val.2
      have h₃ := next_vertex x (e.1 + Lattice.step e.2.val.1) e.2.val.2
      exact ⟨room x hx _ (by omega),room x hx _ (by omega),
        room x hx _ (by omega),room x hx _ (by omega)⟩
    rw [Face.send_price X p s 0 G.chord G.chord_inv (fun k g => G.chord_conj g k)]
    have hc := Q.clip.radius_pos
    exact (small e hm).trans (le_mul_of_one_le_right Q.p.threshold_pos.le
      (Real.one_le_exp (by positivity)))
  · have hf := far Q.clip Q.p (x:=(s⁻¹).act x) (z:=p.1) (by unfold radius at hp; omega)
    exact (G.chord_le_two _).trans hf

#print axioms activate
end Disk.Collar
