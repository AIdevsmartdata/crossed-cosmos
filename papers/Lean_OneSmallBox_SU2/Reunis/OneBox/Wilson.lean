/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.KernelGap
import OneBox.TransferPositivity
import OneBox.Abstract

/-!
# The one-box test for the Haar integrals of SU(2) lattice gauge theory in dimension three

The eight partition functions with centre twists are `Haar3.Cube.Z8 β x y z a b c` (unit quaternions, weight `∏ exp (β Re U_p)`, opposite sign of `β` on the flipped plaquettes), and `noyau2 β a b`
is the kernel of the transfer operator on the slice `a × b`. `Haar3.lean` proves that the trace over one sector of charges is the trace of a power of a continuous symmetric kernel (`secteur8_cyc`) and
that `Z3 β a b c` is the trace of the power `c` of `noyau2 β a b` (`Z3_cyc`). With the spectral representation of such kernels:
* for every real `β` the hypotheses (S) and (T) hold for even sides (`wilson_cells_even`; `T` is replaced by its absolute value);
* for `β ≥ 0` the kernels are positive and (S) and (T) hold for all sides at least 2 (`wilson_cells`).
The abstract theorem then gives the gap.
-/

noncomputable section

namespace OneBox

open MeasureTheory ChaineHaar Haar3 Haar3.Aire Haar3.Aire.Flux Haar3.Torsions Haar3.Cube

theorem sectorKernel_continuous (β : ℝ) (z h₁ h₂ : Bool) (a b : ℕ) : Continuous (Function.uncurry (noyauS8 β z h₁ h₂ a b)) :=
  partie_continue (flip_continue8 a b) (partie_continue (flip1_continue8 a b) (noyau8_continu β z a b) _) _

/-- (S) and (T) for the Haar integrals, for every real `β` and even sides; the unit of length is two lattice steps. -/
theorem wilson_cells_even (β : ℝ) : Cells fun x y z a b c => Z8 β x y z (2 * a) (2 * b) (2 * c) where
  symm01 x y z _ _ _ _ _ _ := Z8_sym01 β x y z _ _ _
  symm12 x y z _ _ _ _ _ _ := Z8_sym12 β x y z _ _ _
  power x h₁ h₂ b c _ _ := (cyc_isPowerSum_even (μ := mesTranche2 (2 * c) (2 * b)) (sectorKernel_continuous β x h₁ h₂ (2 * c) (2 * b)) (noyauS8_symm β x h₁ h₂ _ _)).congr
    fun a ha => secteur8_cyc β x h₁ h₂ (2 * b) (2 * c) (by omega : 1 ≤ 2 * a)

/-- (S) and (T) for the Haar integrals, for `β ≥ 0` and all sides. -/
theorem wilson_cells {β : ℝ} (hβ : 0 ≤ β) : Cells (Z8 β) where
  symm01 x y z _ _ _ _ _ _ := Z8_sym01 β x y z _ _ _
  symm12 x y z _ _ _ _ _ _ := Z8_sym12 β x y z _ _ _
  power x h₁ h₂ b c _ _ := (cyc_isPowerSum (μ := mesTranche2 c b) (sectorKernel_continuous β x h₁ h₂ c b) (noyauS8_symm β x h₁ h₂ _ _) (posForm_sector hβ x h₁ h₂ c b)).congr
    fun a ha => secteur8_cyc β x h₁ h₂ b c (by omega : 1 ≤ a)

/-- The mean of the eight partition functions is positive when the first side is even and positive. -/
theorem wilson_pos (β : ℝ) {a : ℕ} (ha : 1 ≤ a) (b c : ℕ) : 0 < poids (Z8 β) false false false (2 * a) b c := by
  obtain ⟨y, hy⟩ := (reseau8 β).vide false b c
  obtain ⟨z, hz⟩ := (reseau8 β).vide true b c
  have y1 := (pow_pos hy.pos (2 * a)).trans_le (hy.bas a ha)
  have z1 := (pow_pos hz.pos (2 * a)).trans_le (hz.bas a ha)
  rw [cub_add] at y1
  rw [cub_sub] at z1
  linarith

/-- The traces of the powers of the kernel of the slice `a × b` are the partition functions without twist. -/
theorem trace_kernel (β : ℝ) (k a b : ℕ) : Noyau.cyc (mesTranche2 a b) (noyau2 β a b) k = Z8 β false false false k a b := by
  rw [Z8_sans, Z3_cycle, Z3_cyc]

/-- The two inequalities of the test, unit quaternions. -/
def Inequalities (β : ℝ) (n : ℕ) : Prop :=
  poids (Z8 β) false false false (3 * n / 2) (2 * n) (2 * n) ^ 4 ≤ 1.026 * poids (Z8 β) false false false (2 * n) (2 * n) (2 * n) ^ 3 ∧
  poids (Z8 β) false true false (3 * n / 2) (2 * n) (2 * n) ≤ 1 / 10 * poids (Z8 β) false false false (3 * n / 2) (2 * n) (2 * n)

theorem exp_factor {n : ℕ} (hn : 0 < n) : Real.exp (-(1 / (10 * (n : ℝ)))) < 1 := by
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  exact (Real.exp_lt_exp.2 (neg_lt_zero.2 (by positivity))).trans_eq Real.exp_zero

/-- The state on the square of side `6 n`, for `β ≥ 0` and even `n = 2 l`; the unit of length is one lattice step. -/
theorem wilson_state {β : ℝ} (hβ : 0 ≤ β) {l : ℕ} (hl : 0 < l) (h : Inequalities β (2 * l)) : SquareState (Z8 β) (3 * l) 0.214 := by
  obtain ⟨h1, h2⟩ := h
  rw [show 3 * (2 * l) / 2 = l * 3 by omega, show 2 * (2 * l) = l * 4 by ring] at h1 h2
  refine cells_test (wilson_cells hβ) hl ?_ h1 h2
  have := wilson_pos β (by omega : 1 ≤ l * 2) (l * 4) (l * 4)
  rwa [show 2 * (l * 2) = l * 4 by ring] at this

/-- The state on the square of side `6 n`, for every real `β` and `n = 4 l`; the unit of length is two lattice steps. -/
theorem wilson_state_even (β : ℝ) {l : ℕ} (hl : 0 < l) (h : Inequalities β (4 * l)) : SquareState (fun x y z a b c => Z8 β x y z (2 * a) (2 * b) (2 * c)) (3 * l) 0.214 := by
  obtain ⟨h1, h2⟩ := h
  rw [show 3 * (4 * l) / 2 = 2 * (l * 3) by omega, show 2 * (4 * l) = 2 * (l * 4) by ring] at h1 h2
  exact cells_test (wilson_cells_even β) hl (wilson_pos β (by omega : 1 ≤ l * 4) _ _) h1 h2

/-- **The one-box test for SU(2), unit quaternions, `β ≥ 0`.** Let `n` be even and positive. The two inequalities on the boxes `(3n/2) × 2n × 2n` and `2n × 2n × 2n` give a gap of the transfer operator on
every slice `a × b` with `a, b ≥ 6 n`: the factor per lattice step is `exp (-1 / (10 n))`. -/
theorem wilson_gap {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h2 : 2 ∣ n) (h : Inequalities β n) {a b : ℕ} (ha : 6 * n ≤ a) (hb : 6 * n ≤ b) :
    HasGap (mesTranche2 a b) (noyau2 β a b) (Real.exp (-(1 / (10 * n)))) := by
  obtain ⟨l, rfl⟩ := h2
  have hl : 0 < l := by omega
  refine gap_of_ratio (noyau2_continu β _ _) (noyau2_symm β _ _) (noyau2_pos β _ _) (Real.exp_pos _).le (exp_factor hn) fun {J t} ht hpos => ?_
  have h0 := hpos (posForm_kernel hβ false a b)
  obtain ⟨i, hi, dom⟩ := all_rectangles (wilson_cells hβ) (m := 3 * l) (by omega) (wilson_state hβ hl h) (a := a) (b := b) (by omega) (by omega) h0 (ht 2 le_rfl).summable fun k hk => by
    rw [← trace_kernel]
    exact (ht k hk).tsum_eq.symm
  refine ⟨i, hi.ne', fun j hj => ?_⟩
  rw [abs_of_nonneg (h0 j), abs_of_pos hi]
  refine (dom j hj).trans (le_of_eq ?_)
  have hl' : (l : ℝ) ≠ 0 := by exact_mod_cast hl.ne'
  congr 2
  push_cast
  field_simp
  norm_num

/-- **The same for every real `β`**, with `4 ∣ n` and `a`, `b` even. -/
theorem wilson_gap_even (β : ℝ) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h : Inequalities β n) {a b : ℕ} (hae : Even a) (hbe : Even b) (ha : 6 * n ≤ a) (hb : 6 * n ≤ b) :
    HasGap (mesTranche2 a b) (noyau2 β a b) (Real.exp (-(1 / (10 * n)))) := by
  obtain ⟨l, rfl⟩ := h4
  obtain ⟨a, rfl⟩ := hae.two_dvd
  obtain ⟨b, rfl⟩ := hbe.two_dvd
  have hl : 0 < l := by omega
  refine gap_of_ratio (noyau2_continu β _ _) (noyau2_symm β _ _) (noyau2_pos β _ _) (Real.exp_pos _).le (exp_factor hn) fun {J t} ht _ => ?_
  have hs : Summable fun j => (t j ^ 2) ^ 2 := by
    simp only [← pow_mul]
    exact (ht (2 * 2) (by norm_num)).summable
  obtain ⟨i, hi, dom⟩ := all_rectangles (wilson_cells_even β) (m := 3 * l) (by omega) (wilson_state_even β hl h) (a := a) (b := b) (by omega) (by omega) (fun j => sq_nonneg (t j)) hs fun k hk => by
    rw [← trace_kernel]
    simp only [← pow_mul]
    exact (ht (2 * k) (by omega)).tsum_eq.symm
  refine ⟨i, fun h0 => by simp [h0] at hi, fun j hj => ?_⟩
  refine le_of_pow_le_pow_left₀ two_ne_zero (by positivity) ?_
  rw [mul_pow, sq_abs, sq_abs]
  refine (dom j hj).trans (le_of_eq ?_)
  have hl' : (l : ℝ) ≠ 0 := by exact_mod_cast hl.ne'
  rw [← Real.exp_nat_mul]
  congr 2
  push_cast
  field_simp
  norm_num

end OneBox
