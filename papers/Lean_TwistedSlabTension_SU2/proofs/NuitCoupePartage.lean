import NuitCoupeCanaux
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


lemma loc_pull (Q : Rep G n) (m : ℕ) (s : Signed) (x : Site n) (U : Config G n) :
    loc Q m x (pull s 0 U) = loc Q m (s.act x) U := by
  unfold loc
  refine congrArg (fun y : ℝ => (Fintype.card Signed : ℝ)⁻¹ * y) ?_
  let f (t : Signed) := densityM Q.path Q.clip Q.p Q.beta m (pull t 0 U)
    ((t⁻¹).act (s.act x))
  refine Eq.trans ?_ (Equiv.sum_comp (Equiv.mulLeft s) f)
  apply Finset.sum_congr rfl
  intro t _
  change _ = densityM Q.path Q.clip Q.p Q.beta m (pull (s*t) 0 U) (((s*t)⁻¹).act (s.act x))
  rw [pull_pull, mul_inv_rev,Signed.act_mul]
  simp only [affine,Signed.act_zero,add_zero,← Signed.act_mul,inv_mul_cancel,
    Signed.act_one]

variable {ι : Type} [Fintype ι]
def patch (mask : Finset (Site n)) (s : Signed) := mask.image s.act
def remnant (mask : Finset (Site n)) (r : ι → Signed) : Finset (Site n) :=
  Finset.univ \ Finset.univ.biUnion (fun i => patch mask (r i))

def outside (Q : Rep G n) (Z : ℝ) (m : ℕ)
    (mask : Finset (Site n)) (r : ι → Signed) (U : Config G n) :=
  Real.log Z - Q.v * Fintype.card (Site n) + ∑ x ∈ remnant mask r, loc Q m x U

lemma split_cut (Q : Rep G n) (Z : ℝ) (m : ℕ) (mask : Finset (Site n)) (r : ι → Signed)
    (hd : Pairwise fun i j => Disjoint (patch mask (r i)) (patch mask (r j))) (U : Config G n) :
    cut Q Z m U = outside Q Z m mask r U +
      ∑ i, ∑ x ∈ mask, loc Q m x (pull (r i) 0 U) := by
  unfold cut outside remnant
  rw [add_assoc]
  refine congrArg (fun v => Real.log Z - Q.v * Fintype.card (Site n) + v) ?_
  let S := Finset.univ.biUnion (fun i => patch mask (r i))
  refine Eq.trans (Finset.sum_sdiff (Finset.subset_univ S) (f := fun x => loc Q m x U)).symm ?_
  apply congrArg (_ + ·)
  dsimp only [S]
  rw [Finset.sum_biUnion (fun i _ j _ h => hd h)]
  apply Finset.sum_congr rfl
  intro i _
  unfold patch
  have hi : Set.InjOn (r i).act (mask : Set (Site n)) := (r i).actEquiv.injective.injOn
  rw [Finset.sum_image hi]
  exact Finset.sum_congr rfl fun x _ => (loc_pull Q m (r i) x U).symm

end Disk.Cut
