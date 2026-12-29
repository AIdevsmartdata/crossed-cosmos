import Mathlib

/-! A finite-difference identity for tripling the period. -/
noncomputable section
namespace L7

open Finset

def diff (f : ℕ → ℝ) (i : ℕ) : ℝ := f (i + 1) - f i

def move (f : ℕ → ℝ) (j : ℕ) (i : ℕ) : ℝ := f (i + j)

def cycle (n : ℕ) (f : ℕ → ℝ) : ℝ :=
  ∑ a ∈ range n, (2 * f (3 * a) - f (3 * a + 1) - f (3 * a + 2))

lemma sum_move3 {n : ℕ} (f : ℕ → ℝ) (hf : ∀ i, f (i + 3*n) = f i) (j : ℕ) :
    (∑ a ∈ range n, f (3 * a + (j + 3))) = ∑ a ∈ range n, f (3 * a + j) := by
  let g := fun a : ℕ => f (3 * a + j)
  have he : g n = g 0 := by
    change f (3*n+j) = f (3*0+j)
    rw [Nat.add_comm (3*n), hf j]
    simp
  have ht := Finset.sum_range_sub g n
  rw [sum_sub_distrib, he, sub_self, sub_eq_zero] at ht
  refine Eq.trans ?_ ht
  refine sum_congr rfl fun a _ => ?_
  dsimp [g]
  congr 1
  omega

lemma cycle_move3 {n : ℕ} (f : ℕ → ℝ) (hf : ∀ i, f (i + 3*n) = f i) (j : ℕ) :
    cycle n (move f (j+3)) = cycle n (move f j) := by
  unfold cycle move
  simp only [sum_sub_distrib, ← mul_sum, Nat.add_assoc]
  rw [sum_move3 f hf j, ← Nat.add_assoc 1 j 3, ← Nat.add_assoc 2 j 3,
      sum_move3 f hf (1+j), sum_move3 f hf (2+j)]

lemma cycle012 {n : ℕ} (f : ℕ → ℝ) (hf : ∀ i, f (i + 3*n) = f i) :
    cycle n f + cycle n (move f 1) + cycle n (move f 2) = 0 := by
  have h0 := sum_move3 f hf 0
  have h1 := sum_move3 f hf 1
  norm_num at h0 h1
  unfold cycle move
  simp only [sum_sub_distrib, ← mul_sum, Nat.add_assoc]
  norm_num
  linarith

lemma sixth_expand (f : ℕ → ℝ) (i : ℕ) :
    (diff^[6] f) i = f (i+6) - 6*f (i+5) + 15*f (i+4) - 20*f (i+3)
        + 15*f (i+2) - 6*f (i+1) + f i := by
  change diff (diff (diff (diff (diff (diff f))))) i = _
  simp only [diff, Nat.add_assoc]
  ring

lemma cycle6_expand (n : ℕ) (f : ℕ → ℝ) :
    cycle n (diff^[6] f) = cycle n (move f 6) - 6*cycle n (move f 5)
      + 15*cycle n (move f 4) - 20*cycle n (move f 3) + 15*cycle n (move f 2)
      - 6*cycle n (move f 1) + cycle n f := by
  unfold cycle
  simp only [mul_sum, ← sum_sub_distrib, ← sum_add_distrib]
  refine sum_congr rfl fun a _ => ?_
  simp only [sixth_expand, move]
  ring

theorem cycle_six {n : ℕ} (f : ℕ → ℝ) (hf : ∀ i, f (i + 3*n) = f i) :
    cycle n (diff^[6] f) = -27 * cycle n f := by
  have h3 : cycle n (move f 3) = cycle n f := cycle_move3 f hf 0
  rw [cycle6_expand, show cycle n (move f 6) = cycle n (move f 3)
      from cycle_move3 f hf 3, show cycle n (move f 5) = cycle n (move f 2)
      from cycle_move3 f hf 2, show cycle n (move f 4) = cycle n (move f 1)
      from cycle_move3 f hf 1, h3]
  linarith [cycle012 f hf]

theorem cycle_bound {n : ℕ} (f : ℕ → ℝ) (hf : ∀ i, f (i + 3*n) = f i) :
    27 * |cycle n f| ≤ ∑ a ∈ range n, (2 * |(diff^[6] f) (3*a)| +
      |(diff^[6] f) (3*a+1)| + |(diff^[6] f) (3*a+2)|) := by
  have he : |cycle n (diff^[6] f)| = 27 * |cycle n f| := by
    rw [cycle_six f hf, abs_mul]
    norm_num
  rw [← he]
  unfold cycle
  refine le_trans (Finset.abs_sum_le_sum_abs _ _) ?_
  refine sum_le_sum fun a _ => ?_
  apply abs_le.mpr
  constructor <;> linarith [le_abs_self ((diff^[6] f) (3*a)),
    le_abs_self ((diff^[6] f) (3*a+1)), le_abs_self ((diff^[6] f) (3*a+2)),
    neg_le_abs ((diff^[6] f) (3*a)), neg_le_abs ((diff^[6] f) (3*a+1)),
    neg_le_abs ((diff^[6] f) (3*a+2))]

#print axioms L7.cycle_six
#print axioms L7.cycle_bound
end L7
