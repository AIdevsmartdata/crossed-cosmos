import NuitDisqueUniforme

/-!
Physical bounds on links and loops at step size d.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Model
open Filter Set
open scoped Topology
set_option maxHeartbeats 650000

def target (M : Model Space) (x : Space) (d : ℝ) (i j : Fin 4) :=
  d^2 • (M.sample x (direction i) (direction j) d).lead

def face (M : Model Space) (y : Space) (d : ℝ) (p : Orient) :=
  M.circuit y (direction p.val.1) (direction p.val.2) d

variable {M : Model Space} {c : Space → ℝ} {K η d : ℝ} {x y : Space}

lemma Bounds.target_le (h : M.Bounds c K y d) {i j : Fin 4} (hij : i < j) :
    ‖M.target y d i j‖ ≤ K*d^2 := by
  rw [target,norm_smul,Real.norm_of_nonneg (sq_nonneg _),mul_comm K]
  exact mul_le_mul_of_nonneg_left (h.lead ⟨(i,j),hij⟩) (sq_nonneg _)

lemma Bounds.face_eq (h : M.Bounds c K y d) (hd : 0 < d) (p : Orient) :
    M.face y d p = (M.cell y d p).face :=
  M.circuit_eq _ _ _ hd.ne' (h.positive p)

lemma Bounds.face_cost (h : M.Bounds c K y d) (hd : 0 < d) (p : Orient) :
    ‖(M.face y d p : Q) - 1‖^2 ≤ d^4 * (M.cell y d p).cost := by
  rw [h.face_eq hd]
  exact (M.cell y d p).bound (M.flat _ _ _ hd.ne') (h.positive p)

lemma Bounds.face_le (h : M.Bounds c K y d) (hd : 0 < d) (hk : 0 ≤ K) (p : Orient) :
    ‖(M.face y d p : Q) - 1‖ ≤ K*d^2 := by
  apply (sq_le_sq₀ (norm_nonneg _) (by positivity : 0 ≤ K*d^2)).mp
  refine (h.face_cost hd p).trans ?_
  exact (mul_le_mul_of_nonneg_left (h.small p) (by positivity : 0 ≤ d^4)).trans_eq (by ring)

lemma Bounds.faces (h : M.Bounds c K y d) (hd : 0 < d) :
    (∑ p : Orient, ‖(M.face y d p : Q) - 1‖^2) ≤ d^4 * (c y + 0.001) := by
  refine (Finset.sum_le_sum (fun p _ => h.face_cost hd p)).trans ?_
  rw [← Finset.mul_sum]
  exact mul_le_mul_of_nonneg_left h.sum (by positivity)

lemma Uniform.variation (h : M.Uniform c K η x y d) (hd : 0 < d) (p : Orient) :
    ‖(M.face y d p : Q).im - M.target x d p.val.1 p.val.2‖ ≤ η*d^2 := by
  rw [h.bound.face_eq hd,(M.cell y d p).exact_lead
    (M.flat _ _ _ hd.ne') (h.bound.positive p)]
  change ‖d^2 • (M.cell y d p).lead - d^2 • (M.cell x d p).lead‖ ≤ _
  rw [← smul_sub,norm_smul,Real.norm_of_nonneg (sq_nonneg _),mul_comm η]
  exact mul_le_mul_of_nonneg_left (h.oscillation p) (sq_nonneg _)

#print axioms Uniform.variation
#print axioms Bounds.faces
end Disk.Quat.Model
