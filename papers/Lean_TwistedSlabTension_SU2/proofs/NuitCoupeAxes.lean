import NuitDisqueCanal
import NuitCoupeRayon
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut Disk.Collar
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {Q : Rep G n} {m : ℕ}
    {mask : Finset (Site n)} {X : Config G n} {f : ℝ → ℝ}

def move (s : Signed) (p : Face (Per n)) : Face (Per n) :=
  Face.send s 0 ((s⁻¹).act p.1,p.2)

lemma move_injective (s : Signed) : Function.Injective (move (n := n) s) := by
  intro a b h
  have he := Face.injective_send s 0 h
  have hi := congrArg Prod.snd he
  exact Prod.ext ((s⁻¹).act_injective (congrArg Prod.fst he)) hi

lemma chord_move (X : Config G n) (s : Signed) (x : Site n) (i : PlaqAxes) :
    G.chord (faceValue (pull s 0 X) ((s⁻¹).act x,i)) =
      G.chord (faceValue X (move s (x,i))) :=
  Face.send_price X _ s 0 G.chord G.chord_inv fun k g => G.chord_conj g k

lemma sep_one (x : Site n) (a : Step) :
    separation x (x+(if a.neg then a.vec else 0)) ≤ 1 := by
  split
  · rw [separation_comm,separation,add_sub_cancel_left]
    exact step_le _
  · simp

lemma move_two (s : Signed) (p : Face (Per n)) : separation p.1 (move s p).1 ≤ 2 := by
  unfold move Face.send Face.lower
  simp only [affine,Signed.act_inv,add_zero]
  unfold atFace
  exact (separation_triangle ..).trans (Nat.add_le_add (sep_one _ _) (sep_one _ _))

def squares (A : Finset (Site n)) (X : Config G n) :=
  ∑ x ∈ A, ∑ i : PlaqAxes, G.chord (faceValue X (x,i)) ^ 2

lemma chord_enlarge (X : Config G n) (s : Signed) (A : Finset (Site n))
    (ha : ∀ x ∈ mask, ∀ y, separation x y ≤ 2 → y ∈ A) :
    chordCost mask X s ≤ squares A X := by
  let src : Finset (Face (Per n)) := mask ×ˢ Finset.univ
  let tar : Finset (Face (Per n)) := A ×ˢ Finset.univ
  let f (p : Face (Per n)) := G.chord (faceValue X p) ^ 2
  have sub : src.image (move s) ⊆ tar := by
    intro q hq
    obtain ⟨p,hp,rfl⟩ := Finset.mem_image.mp hq
    exact Finset.mem_product.mpr ⟨ha _ (Finset.mem_product.mp hp).1 _ (move_two s p),
      Finset.mem_univ _⟩
  have hh : ∑ p ∈ src.image (move s), f p ≤ ∑ p ∈ tar, f p :=
    Finset.sum_le_sum_of_subset_of_nonneg sub fun _ _ _ => sq_nonneg _
  rw [Finset.sum_image (move_injective s).injOn] at hh
  unfold src tar at hh
  rw [Finset.sum_product,Finset.sum_product] at hh
  unfold chordCost
  simp_rw [chord_move]
  exact hh

#print axioms chord_enlarge
end Disk.Mode
