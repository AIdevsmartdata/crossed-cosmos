import NuitCoupeSymbole
import NuitDisqueCentre
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut Disk.Collar
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {Q : Rep G n} {m : ℕ}
    {mask : Finset (Site n)} {X : Config G n} {f : ℝ → ℝ}

def sample (X : Config G n) (s : Signed) (x : Site n) (i : PlaqAxes) :=
  G.curvature (faceValue (pull s 0 X) ((s⁻¹).act x,i))

def observed (mask : Finset (Site n)) (X : Config G n) (s : Signed) : Array G mask :=
  fun a i => sample X s a.1.val i a.2

lemma observe_eq (mask : Finset (Site n)) (X : Config G n) (s : Signed) :
    norm (observed mask X s) = ∑ x ∈ mask, ∑ i : PlaqAxes, ‖sample X s x i‖^2 := by
  unfold norm observed
  rw [Fintype.sum_prod_type,← Finset.sum_attach mask]
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun i _ => by simp [EuclideanSpace.norm_sq_eq]

lemma observe_le (mask : Finset (Site n)) (X : Config G n) (s : Signed) :
    norm (observed mask X s) ≤ chordCost mask X s := by
  rw [observe_eq]
  exact Finset.sum_le_sum fun _ _ => Finset.sum_le_sum fun _ _ =>
    pow_le_pow_left₀ (_root_.norm_nonneg _) (G.curvature_norm _) _

lemma projection (R : PathData G) (X : PlaqAxes → G.Color) (i : PlaqAxes) (j : G.ColorIndex) :
    Cut.linear R X i j = row R (fun a => X a j) i := by
  unfold Cut.linear row
  simp

lemma error_eq (Q : Rep G n) (m : ℕ) (mask : Finset (Site n))
    (X : Config G n) (s : Signed) :
    norm (error (ideal Q.path (observed mask X s)) (values Q m mask X s)) =
      ∑ x ∈ mask, ∑ i : PlaqAxes,
        ‖shortRow Q.path m (pull s 0 X) ((s⁻¹).act x,i) -
          Cut.linear Q.path (sample X s x) i‖^2 := by
  unfold norm error ideal values observed
  rw [Fintype.sum_prod_type,← Finset.sum_attach mask]
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun i _ => by simp [EuclideanSpace.norm_sq_eq,projection]

#print axioms error_eq
end Disk.Mode
