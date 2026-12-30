import NuitCoupeCouts
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def linear (R : PathData G) (X : PlaqAxes → G.Color) (i : PlaqAxes) : G.Color :=
  ∑ j : PlaqAxes, R.symbol0 i j • X j

def slotModel (R : PathData G) (X : PlaqAxes → G.Color) (i : PlaqAxes) (k : ℕ) :=
  (R.row i k).1 • X (R.row i k).2.plaq

lemma symbol_sum (h : R.Bounds c σ C Λ) (X : PlaqAxes → G.Color) (i : PlaqAxes) :
    HasSum (slotModel R X i) (linear R X i) := by
  let f (j : PlaqAxes) (k : ℕ) :=
    (if (R.row i k).2.plaq = j then (R.row i k).1 else 0) • X j
  have he (j : PlaqAxes) : HasSum (f j) (R.symbol0 i j • X j) :=
    (h.symTerms i j).hasSum.smul_const _
  have hs := hasSum_sum (s := Finset.univ) (fun j _ => he j)
  have heq : slotModel R X i = fun k => ∑ j, f j k := by
    funext k
    simp [slotModel,f,ite_smul]
  rw [heq]
  exact hs

lemma row_estimate (h : R.Bounds c σ C Λ) {m : ℕ} (U : Config G n) (x : Site n)
    (X : PlaqAxes → G.Color) {D δ : ℝ} (hd : 0 ≤ δ)
    (hx : ∀ i, ‖X i‖ ≤ D) (hm : D ≤ Real.exp (σ*m) * δ)
    (hclose : ∀ s : Slot, s.length ≤ m → ‖s.atSite U x - X s.plaq‖ ≤ δ)
    (i : PlaqAxes) : ‖shortRow R m U (x,i) - linear R X i‖ ≤ C * δ := by
  let f (k : ℕ) := if (R.row i k).2.length ≤ m then R.ellTerms (x,i) k U else 0
  have hf := (R.ell_dominated h (x,i)).summable U
  have hs : Summable f := by
    apply (hf.indicator {k | (R.row i k).2.length ≤ m}).congr
    intro k
    by_cases hk : (R.row i k).2.length ≤ m <;> simp [hk,f]
  have hu := symbol_sum h X i
  have eq : shortRow R m U (x,i) - linear R X i = ∑' k, (f k - slotModel R X i k) := by
    rw [hs.tsum_sub hu.summable,hu.tsum_eq]
    rfl
  rw [eq]
  apply (total (pay (h.rows i) hd) ?_).2
  intro k
  unfold f slotModel
  rw [mul_assoc]
  split
  · rename_i hk
    simp only [ellTerms,← smul_sub,norm_smul,Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left ((hclose _ hk).trans
      (le_mul_of_one_le_left hd (Real.one_le_exp
        (mul_nonneg h.width.le (Nat.cast_nonneg _))))) (abs_nonneg _)
  · rename_i hk
    rw [zero_sub,norm_neg,norm_smul,Real.norm_eq_abs]
    apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
    exact (hx _).trans (hm.trans (mul_le_mul_of_nonneg_right
      (Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left
        (Nat.cast_le.mpr (not_le.mp hk).le) h.width.le)) hd))

#print axioms row_estimate
end Disk.Cut
