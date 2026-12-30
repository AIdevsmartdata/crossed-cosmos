import NuitDisqueTransport
import NuitCoupeCouts

/-!
Variation of a truncated row under simultaneous link perturbations.
The bound uses the absolute row budget, with no restriction on the
number of indices representing paths of the same length.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Collar
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 650000

variable {G : Gauge} {n : Side} {σ C Λ r : ℝ} {c : Clip} {R : PathData G}

def retained (R : PathData G) (m : ℕ) (X : Config G n) (p : Face (Per n)) (i : ℕ) :=
  if (R.row p.2 i).2.length ≤ m then R.ellTerms p i X else 0

lemma retained_summable (hr : R.Bounds c σ C Λ) (m : ℕ) (X : Config G n)
    (p : Face (Per n)) : Summable (retained R m X p) := by
  obtain ⟨g,b,hg⟩ := row_exp hr X p
  apply Summable.of_norm_bounded b.2.1
  intro i
  unfold retained
  split
  · have hs := hr.width
    exact (le_mul_of_one_le_right (norm_nonneg _) (Real.one_le_exp (by positivity))).trans (hg i)
  · simpa only [norm_zero] using b.1 i

lemma change_row (hr : R.Bounds c σ C Λ) (m : ℕ) {X Y : Config G n}
    (h : ∀ e, step G (X e) (Y e) ≤ r) (hr' : 0 ≤ r) (p : Face (Per n)) :
    ‖shortRow R m X p - shortRow R m Y p‖ ≤ C * (2*m*r) := by
  change ‖(∑' i, retained R m X p i) - ∑' i, retained R m Y p i‖ ≤ _
  rw [← (retained_summable hr m X p).tsum_sub (retained_summable hr m Y p)]
  refine (total (f := fun i => retained R m X p i - retained R m Y p i)
    (pay (hr.rows p.2) (by positivity : 0 ≤ 2*m*r)) ?_).2
  intro i
  unfold retained
  split
  · rename_i hi
    have hl : (2*(R.row p.2 i).2.walk.length + 4:ℝ) ≤ 2*m := by
      unfold Slot.length at hi
      exact_mod_cast (show 2*(R.row p.2 i).2.walk.length + 4 ≤ 2*m by omega)
    simp only [ellTerms,← smul_sub,norm_smul,Real.norm_eq_abs]
    have hs := hr.width
    exact mul_le_mul
      (le_mul_of_one_le_right (abs_nonneg _) (Real.one_le_exp (by positivity)))
      ((change_slot h _ _).trans (mul_le_mul_of_nonneg_right hl hr'))
      (norm_nonneg _) (by positivity)
  · rw [sub_zero,norm_zero]
    positivity

lemma row_price (hr : R.Bounds c σ C Λ) (m : ℕ) {X Y : Config G n}
    (h : ∀ e, step G (X e) (Y e) ≤ r) (hr' : 0 ≤ r) (p : Face (Per n)) :
    ‖shortRow R m X p‖^2 / 2 - ‖shortRow R m Y p‖^2 / 2 ≤ 4*C^2*m*r := by
  have hx : ‖shortRow R m X p‖ ≤ C*2 := ((row_exp hr X p).cut hr.width m).2.1
  have hy : ‖shortRow R m Y p‖ ≤ C*2 := ((row_exp hr Y p).cut hr.width m).2.1
  have hv := (abs_norm_sub_norm_le _ _).trans (change_row hr m h hr' p)
  have hc : 0 ≤ C := by linarith only [hx,norm_nonneg (shortRow R m X p)]
  rw [← sub_div,sq_sub_sq,mul_comm]
  exact (div_le_div_of_nonneg_right
    (mul_le_mul (le_trans (le_abs_self _) hv) (add_le_add hx hy)
      (by positivity) (by positivity)) (by norm_num : (0:ℝ) ≤ 2)).trans_eq (by ring)

#print axioms row_price
end Disk.Collar
