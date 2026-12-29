import YM.Copies.L7.ProduitWilson
import YM.Copies.L7.Grille
import YM.Copies.L7.CoutGauss

/-! Exact free determinant for an arbitrary transverse mode. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7
open Finset _root_.L7

variable {b m : ℕ}

def speedW (k : Mom) : ℝ := 2 * Real.arsinh (Real.sqrt (lam k) / 2)

def massW (a : Colour) (p : TransverseMode b m) :=
  ((m*b:ℕ):ℝ) * speedW (transverse a p)

def waveW (u : ℝ) :=
  2 * (Real.log (1 - Real.exp (-3*u)) - 3 * Real.log (1 - Real.exp (-u)))

lemma transverse_pos (hb : 0 < b) (hm : 0 < m) (a : Colour) (p : TransverseMode b m) :
    0 < lam (transverse a p) := by
  let i : Fin (side .short b m 3) := ⟨0, show 0 < m*b by positivity⟩
  have hw := mode_lower hb a ((splitMode .short b m).symm (p,i))
  rw [momentum_split] at hw
  have he : ldSlice (transverse a p) ((i.val : ℝ) * (2 * Real.pi / side .short b m 3)) =
      transverse a p := by
    funext j
    by_cases hj : j = 3
    · subst j; norm_num [i, ldSlice, transverse]; rfl
    · simp [ldSlice, hj]
  rw [he] at hw
  exact lt_of_lt_of_le (by positivity) hw

lemma speedW_pos {k : Mom} (h : 0 < lam k) : 0 < speedW k := by
  unfold speedW
  exact mul_pos (by norm_num) (Real.arsinh_pos_iff.mpr (by positivity))

lemma massW_pos (hb : 0 < b) (hm : 0 < m) (a : Colour) (p : TransverseMode b m) :
    0 < massW a p := mul_pos (by positivity) (speedW_pos (transverse_pos hb hm a p))

lemma slice_lam {k : Mom} (hk : k 3 = 0) (t : ℝ) :
    lam (ldSlice k t) = lam k + 2 - 2*Real.cos t := by
  norm_num [lam, ldSlice, Fin.sum_univ_four, hk, show (0 : Fin 4) ≠ 3 by decide,
    show (1 : Fin 4) ≠ 3 by decide, show (2 : Fin 4) ≠ 3 by decide]
  <;> ring

lemma log_row {k : Mom} (hk : k 3 = 0) (h : 0 < lam k) (N : ℕ) (hN : 0 < N) :
    (∑ j ∈ range N, - Real.log (lam (ldSlice k (j * (2 * Real.pi / N))))) =
    - ((N:ℝ) * speedW k + 2 * Real.log (1 - Real.exp (-((N:ℝ) * speedW k)))) := by
  have hpos : 0 < (N:ℝ) * speedW k := mul_pos (by positivity) (speedW_pos h)
  have he (j : ℕ) : lam (ldSlice k (j * (2 * Real.pi / N))) =
      2 * Real.cosh (speedW k) - 2 * Real.cos (2 * Real.pi * j / N) := by
    rw [slice_lam hk, show (j:ℝ) * (2 * Real.pi / N) = 2 * Real.pi * j / N by ring]
    have hh := cosh_two_arsinh (Real.sqrt (lam k))
    rw [Real.sq_sqrt h.le] at hh
    unfold speedW
    linarith
  have hz (j : ℕ) (_ : j ∈ range N) : lam (ldSlice k (j * (2 * Real.pi / N))) ≠ 0 := by
    rw [slice_lam hk]
    exact ne_of_gt (by linarith [Real.cos_le_one ((j:ℝ)*(2*Real.pi/N))])
  rw [sum_neg_distrib, ← Real.log_prod hz, ← log_hyp _ hpos]
  simp_rw [he]
  rw [prod_cosh_sub_cos N hN]

lemma row_wilson (hb : 0 < b) (hm : 0 < m) (a : Colour) (p : TransverseMode b m)
    (N : ℕ) (hN : 0 < N) :
    (∑ i ∈ range N, grid (gridLine a p (fun k => - Real.log (lam k))) 0 (2*Real.pi/N) i) =
    - ((N:ℝ) * speedW (transverse a p) +
    2 * Real.log (1 - Real.exp (-((N:ℝ) * speedW (transverse a p))))) := by
  simp only [grid, gridLine, zero_add]
  exact log_row rfl (transverse_pos hb hm a p) N hN

theorem wilson_sum (hb : 0 < b) (hm : 0 < m) :
    yWilson b m = ∑ a : Colour, ∑ p : TransverseMode b m, waveW (massW a p) := by
  unfold yWilson triple
  rw [modeSum_grid, modeSum_grid, mul_sum, ← sum_sub_distrib]
  refine sum_congr rfl fun a _ => ?_
  rw [mul_sum, ← sum_sub_distrib]
  refine sum_congr rfl fun p _ => ?_
  rw [show side .short b m 3 = m*b by rfl, show side .long b m 3 = 3*m*b by rfl]
  rw [row_wilson hb hm a p _ (by positivity), row_wilson hb hm a p _ (by positivity)]
  unfold waveW massW
  push_cast
  ring_nf

theorem wilson_upper (hb : 0 < b) (hm : 0 < m) :
    yWilson b m ≤ ∑ a : Colour, ∑ p : TransverseMode b m,
      6 * Real.exp (-massW a p) / (1 - Real.exp (-massW a p)) := by
  rw [wilson_sum hb hm]
  exact sum_le_sum fun a _ => sum_le_sum fun p _ => (F_bounds _ (massW_pos hb hm a p)).2

#print axioms wilson_sum
#print axioms wilson_upper
end YM.Copies.L7
