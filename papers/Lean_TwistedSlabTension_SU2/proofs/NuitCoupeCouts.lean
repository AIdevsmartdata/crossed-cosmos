import NuitCoupeSerie
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def shortRow (R : PathData G) (m : ℕ) (U : Config G n) (x : Face (Per n)) :=
  chop m (fun i => (R.row x.2 i).2.length) (fun i => R.ellTerms x i U)

def shortAtom {k : ℕ} (F : ℕ → Atom G k) (p : BudgetPoint) (m : ℕ)
    (U : Config G n) (x : Site n) :=
  chop m (fun i => (F i).length) (fun i => (F i).placed p U x)

def shortBase (R : PathData G) (c : Clip) (p : BudgetPoint) (m : ℕ)
    (U : Config G n) (x : Face (Per n)) : ℝ := by
  classical
  exact clipped c p.threshold (G.chord (faceValue U x)) +
    (if kept c p.threshold x.1 U then ‖shortRow R m U x‖^2/2 else 0)

lemma pay {g : ℕ → ℝ} (h : SumBudget g C) {a : ℝ} (ha : 0 ≤ a) :
    SumBudget (fun i => g i * a) (C*a) :=
  ⟨fun i => mul_nonneg (h.1 _) ha,h.2.1.mul_right _,
   by rw [tsum_mul_right]; exact mul_le_mul_of_nonneg_right h.2.2 ha⟩

lemma atom_diff {k : ℕ} (F : ℕ → Atom G k) (p : BudgetPoint)
    (hσ : 0 < σ) (h : SumBudget (fun i ↦ (F i).budget σ) C)
    (m : ℕ) (U : Config G n) (x : Site n) :
    |atomSeries F p U x - shortAtom F p m U x| ≤ C * 2^k * Real.exp (-(σ*m)) := by
  have he : Exponential (fun i => (F i).length) (fun i => (F i).placed p U x)
      σ (C * 2^k) := by
    refine ⟨_,pay h (by positivity : 0 ≤ (2:ℝ)^k),?_⟩
    intro i
    rw [Real.norm_eq_abs]
    exact (mul_le_mul_of_nonneg_right ((F i).placed_bound p U x)
      (Real.exp_pos _).le).trans_eq (by unfold Atom.budget; ring)
  exact (he.cut hσ m).2.2

lemma row_exp (h : R.Bounds c σ C Λ) (U : Config G n) (x : Face (Per n)) :
    Exponential (fun i => (R.row x.2 i).2.length) (fun i => R.ellTerms x i U)
      σ (C * 2) := by
  refine ⟨_,pay (h.rows x.2) (by norm_num : 0 ≤ (2:ℝ)),?_⟩
  intro i
  simp only [ellTerms,norm_smul,Real.norm_eq_abs]
  exact (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left
    (Slot.eval_norm (R.row x.2 i).2 (expandAt x.1 U)) (abs_nonneg (R.row x.2 i).1))
    (Real.exp_pos _).le).trans_eq (by ring)

lemma base_diff (h : R.Bounds c σ C Λ) (p : BudgetPoint)
    (m : ℕ) (U : Config G n) (x : Face (Per n)) :
    |R.baseTerm c p U x - shortBase R c p m U x| ≤ 4*C^2 * Real.exp (-(σ*m)) := by
  classical
  have he : ‖R.ell U x‖ ≤ C*2 ∧ ‖shortRow R m U x‖ ≤ C*2 ∧
      ‖R.ell U x - shortRow R m U x‖ ≤ C*2 * Real.exp (-(σ*m)) :=
    ((row_exp h U x).cut h.width m)
  unfold baseTerm shortBase
  rw [add_sub_add_left_eq_sub]
  split_ifs
  · rw [← sub_div, sq_sub_sq,abs_div,abs_mul,abs_of_nonneg (show (0:ℝ) ≤ 2 by norm_num)]
    have hi := (abs_norm_sub_norm_le (R.ell U x) (shortRow R m U x)).trans he.2.2
    have hj : |‖R.ell U x‖ + ‖shortRow R m U x‖| ≤ C*2 + C*2 := by
      rw [abs_of_nonneg (by positivity)]
      exact add_le_add he.1 he.2.1
    rw [mul_comm |‖R.ell U x‖ + ‖shortRow R m U x‖|]
    exact (div_le_div_of_nonneg_right
      (mul_le_mul hi hj (abs_nonneg _) ((abs_nonneg _).trans hi)) (by norm_num : (0:ℝ) ≤ 2)).trans_eq (by ring)
  · rw [sub_self,abs_zero]; positivity

end Disk.Cut
