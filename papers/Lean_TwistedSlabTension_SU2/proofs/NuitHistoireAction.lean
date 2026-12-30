import NuitHistoireBords
import NuitCoupeExacte
import NuitCoupePartage

/-!
The actual truncated RG density yields a local gauge-invariant action
on the base tile. Its translates under the physical mirrors exhaust
exactly the marked action terms.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {Q : Rep G81 n} {Z q r : ℝ} {m : ℕ}

def surface (Q : Rep G81 n) (m : ℕ) (U : Carre.Fine n) : ℝ :=
  ∑ x ∈ centers n, Disk.Cut.loc Q m x U

def room (Q : Rep G81 n) (m : ℕ) :=
  4000 * (Disk.Cut.radius Q.clip Q.p m + 3) < n.val

def tileAction (h : Disk.Cut.Confined Q Z q r m) (hr : room Q m) : Action n where
  L := surface Q m
  measurable := Finset.measurable_sum _ fun x _ => h.measLoc x
  lower := by
    obtain ⟨K,hK⟩ := h.lower
    exact ⟨∑ _x ∈ centers n, K,fun U => Finset.sum_le_sum fun x _ => hK x U⟩
  gauge := by
    intro g U
    exact Finset.sum_congr rfl fun x _ => (h.localize x U _ g (fun e _ _ => rfl)).symm
  localize := by
    intro U V ha
    apply Finset.sum_congr rfl
    intro x hx
    apply h.localize x U V (fun _ => 1)
    have hsub : Disk.Cut.box x (Disk.Cut.radius Q.clip Q.p m) ⊆ body n := by
      intro y hy
      exact center_near hx hy (by unfold room at hr; omega)
    intro e h1 h2
    simpa [Lattice.gauge] using ha e (hsub h1) (hsub h2)

def orientation (E : Mark) (i : ↥E) := Carre.mirror i.val

lemma apart (n : Side) (E : Mark) :
    Pairwise fun i j => Disjoint (Disk.Cut.patch (centers n) (orientation E i))
      (Disk.Cut.patch (centers n) (orientation E j)) := by
  intro i j hij
  refine Finset.disjoint_left.mpr fun x hi hj => ?_
  obtain ⟨y,hy,rfl⟩ := Finset.mem_image.mp hi
  obtain ⟨z,hz,he⟩ := Finset.mem_image.mp hj
  exact hij (Subtype.ext (reflected_disjoint (center_body hy) (center_body hz) he.symm))

lemma out_tile {E : Mark} {x : Site n}
    (hx : x ∈ Disk.Cut.remnant (centers n) (orientation E)) (i : Tile) (hi : i ∈ E) :
    (Carre.mirror i).act x ∉ centers n := by
  intro he
  apply (Finset.mem_sdiff.mp hx).2
  exact Finset.mem_biUnion.mpr ⟨⟨i,hi⟩, Finset.mem_univ _,
    Finset.mem_image.mpr ⟨_,he,mirror_twice i x⟩⟩

lemma outside_far {E : Mark} {x : Site n}
    (hr : room Q m) (hx : x ∈ Disk.Cut.remnant (centers n) (orientation E))
    (i : Tile) (hi : i ∈ E) (e : Slot n) :
    (reflectBond i e.val).1 ∉ Disk.Cut.box x (Disk.Cut.radius Q.clip Q.p m) := by
  intro h
  have hn : 4000 < n.val := by unfold room at hr; omega
  obtain ⟨z,hz,hs⟩ := source_body i e (free_interior hn e.property)
  have he : z ∈ core n ∨ ∃ w ∈ core n, separation w z ≤ 1 := by
    have hz' : z = e.val.1 ∨ z = e.val.1 + step e.val.2 := by
      have hh := hs
      let d := (posDir e.val.2).rotate (Carre.mirror i)
      have hd : (Carre.mirror i).act (e.val.1 + step e.val.2) =
          (Carre.mirror i).act e.val.1 + d.vec := by
        rw [Signed.act_add,Step.vec_rotate,Step.vec_pos]
      change (d.used (affine (Carre.mirror i) 0 e.val.1)).1 = _ at hh
      generalize d = D at hh hd
      rcases D with ⟨k,w|w⟩
      · left; apply (Carre.mirror i).act_injective
        simpa [Step.used,affine] using hh.symm
      · right; apply (Carre.mirror i).act_injective
        rw [hd]; simpa [Step.used,Step.vec,affine,sub_eq_add_neg] using hh.symm
    rcases e.property with h1|h1 <;> rcases hz' with rfl|rfl
    · exact Or.inl h1
    · exact Or.inr ⟨_,h1,near_step _ _⟩
    · exact Or.inr ⟨_,h1,by rw [separation_comm]; exact near_step _ _⟩
    · exact Or.inl h1
  have hsep : separation z ((Carre.mirror i).act x) ≤ Disk.Cut.radius Q.clip Q.p m := by
    change separation x (reflectBond i e.val).1 ≤ _ at h
    rw [hs,separation_comm] at h
    rw [separation,← pdist_invariant (Carre.mirror i),Signed.act_sub,mirror_twice]
    exact h
  apply out_tile hx i hi
  rcases he with hz|⟨w,hw,hh⟩
  · exact core_near hz hsep (by unfold room at hr; omega)
  · exact core_near hw ((separation_triangle w z _).trans (Nat.add_le_add hh hsep))
      (by unfold room at hr; omega)

lemma split (h : Disk.Cut.Confined Q Z q r m) (hr : room Q m)
    (E : Mark) (U : Carre.Fine n) :
    Disk.Cut.cut Q Z m U = Disk.Cut.outside Q Z m (centers n) (orientation E) U +
      ∑ i : ↥E, (tileAction h hr).L (pull (Carre.mirror i.val) 0 U) :=
  Disk.Cut.split_cut Q Z m _ _ (apart n E) U

#print axioms split
#print axioms outside_far
end Disk.Engine.Patch81
