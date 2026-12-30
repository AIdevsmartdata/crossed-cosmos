import NuitCoupeCanaux
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


lemma face_lift (a : Cover) (i : PlaqAxes) (U : Config G n) (x : Site n) :
    faceValue (expandAt x U) (a,i) = faceValue U (wrap n a + x,i) := by
  simp [faceValue, square, travel, Step.read, Step.used, expandAt, Step.vec,
    posDir, negDir, sub_eq_add_neg, add_assoc,add_left_comm,add_comm]
  congr 5 <;> abel

variable {k : ℕ}

lemma small_leg (a : Atom G k) (p : BudgetPoint) (U : Config G n) (x : Site n)
    (h : Healthy p.threshold (a.footprint x) U) (i : Fin k) :
    ‖(a.leg i).atSite U x‖ ≤ p.threshold := by
  unfold Slot.atSite Slot.eval
  rw [Gauge.norm_adjoint,face_lift]
  apply le_trans (G.curvature_norm _)
  by_contra! hbad
  have hh : wrap n (a.leg i).offset + x ∈ a.footprint x := by
    apply Finset.mem_image.mpr
    refine ⟨(a.leg i).offset, Finset.mem_insert_of_mem ?_, rfl⟩
    exact Finset.mem_biUnion.mpr ⟨i,Finset.mem_univ _, Finset.mem_union_right _ (by
      simp [square,visits])⟩
  exact Finset.disjoint_left.mp h hh ((flags_spec ..).mpr ⟨(wrap n (a.leg i).offset + x, (a.leg i).plaq), by simp [touched,square,visits], hbad⟩)

lemma small_placed (a : Atom G k) (p : BudgetPoint) (U : Config G n) (x : Site n) :
    |a.placed p U x| ≤ a.magnitude * p.threshold^k := by
  have ht := p.threshold_pos
  unfold Atom.placed
  by_cases h : Healthy p.threshold (a.footprint x) U
  · rw [masked_eq _ _ _ _ h]
    have hh (i j) : |(a.leg i).atSite U x j| ≤ p.threshold := calc
      _ = |inner ℝ (EuclideanSpace.basisFun G.ColorIndex ℝ j) ((a.leg i).atSite U x)| := by
        simp only [EuclideanSpace.basisFun_inner]
      _ ≤ _ := (abs_real_inner_le_norm _ _).trans <| by
        rw [OrthonormalBasis.norm_eq_one,one_mul]; exact small_leg a p U x h i
    unfold Atom.unmasked Atom.poly Atom.magnitude
    rw [Finset.sum_mul]
    apply le_trans (Finset.abs_sum_le_sum_abs _ _)
    apply Finset.sum_le_sum
    intro i _
    rw [abs_mul, Finset.abs_prod]
    refine mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
    convert Finset.prod_le_prod (fun _ _ ↦ abs_nonneg _) (fun j _ ↦ hh j (i j)) using 1
    simp
  rw [masked_ne _ _ _ _ h, abs_zero]
  unfold Atom.magnitude
  positivity

lemma small_atom (F : ℕ → Atom G k) (p : BudgetPoint)
    (hσ : 0 < σ) (h : SumBudget (fun i ↦ (F i).budget σ) C)
    (m : ℕ) (U : Config G n) (x : Site n) :
    |shortAtom F p m U x| ≤ C * p.threshold^k := by
  have ht := p.threshold_pos
  rw [← Real.norm_eq_abs]
  apply (total (pay h (by positivity : 0 ≤ p.threshold^k)) (f := fun i =>
    if (F i).length ≤ m then (F i).placed p U x else 0) ?_).2
  intro i
  split
  · rw [Real.norm_eq_abs]
    exact (small_placed (F i) p U x).trans
      (mul_le_mul_of_nonneg_right ((F i).lower_budget σ hσ) (by positivity))
  · rw [norm_zero]
    exact mul_nonneg (h.1 _) (by positivity)

end Disk.Cut
