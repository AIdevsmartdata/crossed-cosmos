/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Family
import OneBox4.Pairs

/-!
# The test with twists

`chain` is used once, with the side of the first cube as `4` units and with `W = 1` on this cube. It gives the state on the cube of the double side, that is of side `4n`, with the ratio `N.r` of the pair.
Then `Larger.lean` gives the gap on every section with all sides at least `4n`. The text goes through two scales and starts at `8n`; one scale is enough, see `PROOF.md`.
-/

noncomputable section

namespace OneBox4

open OneBox

open OneBoxTest4D
open Real (exp)

/-! ### Change of the unit of length and of the normalisation -/

theorem Cells4.unit {w : Fluxes} (h : Cells4 w) {l : ℕ} (hl : 0 < l) : Cells4 fun e₁ e₂ e₃ h₁ h₂ h₃ a b c d => w e₁ e₂ e₃ h₁ h₂ h₃ (l * a) (l * b) (l * c) (l * d) where
  swap01 _ _ _ _ _ _ _ _ _ _ := h.swap01 _ _ _ _ _ _ _ _ _ _
  swap12 _ _ _ _ _ _ _ _ _ _ := h.swap12 _ _ _ _ _ _ _ _ _ _
  swap23 _ _ _ _ _ _ _ _ _ _ := h.swap23 _ _ _ _ _ _ _ _ _ _
  power e₁ e₂ e₃ b c d m := (h.power e₁ e₂ e₃ (l * b) (l * c) (l * d) m).comp_mul hl

theorem had_mul (s : ℝ) (y : Bool → Bool → Bool → ℝ) (m : Bool × Bool × Bool) : had (fun h₁ h₂ h₃ => s * y h₁ h₂ h₃) m = s * had y m := by
  simp only [had, Finset.mul_sum]
  refine Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => ?_
  ring

theorem Cells4.normalise {w : Fluxes} (h : Cells4 w) {s : ℝ} (hs : 0 ≤ s) : Cells4 fun e₁ e₂ e₃ h₁ h₂ h₃ a b c d => s ^ (a * b * c * d) * w e₁ e₂ e₃ h₁ h₂ h₃ a b c d where
  swap01 _ _ _ _ _ _ a b c d := by rw [h.swap01, mul_comm a b]
  swap12 _ _ _ _ _ _ a b c d := by rw [h.swap12, mul_right_comm a b c]
  swap23 _ _ _ _ _ _ a b c d := by rw [h.swap23, mul_right_comm (a * b) c d]
  power e₁ e₂ e₃ b c d m := ((h.power e₁ e₂ e₃ b c d m).scale (pow_nonneg hs (b * c * d))).congr fun a _ => by
    simp only [tower, had_mul, ← pow_mul]
    congr 2
    ring

theorem total_normalise (w : Fluxes) (s : ℝ) (l a b c d : ℕ) :
    total (fun e₁ e₂ e₃ h₁ h₂ h₃ a b c d => s ^ (a * b * c * d) * w e₁ e₂ e₃ h₁ h₂ h₃ (l * a) (l * b) (l * c) (l * d)) a b c d = s ^ (a * b * c * d) * total w (l * a) (l * b) (l * c) (l * d) := by
  simp only [total, tower, had_mul, Finset.mul_sum]

/-- The state on the cube of side `8 l`, from the statement for the unit `l`. -/
theorem state_of_unit {P : ℕ → ℕ → ℕ → ℕ → ℝ} (h : Boxes P) {l : ℕ} (hl : 0 < l) {L r : ℝ} (hr : 0 ≤ r) (hL : 0 < L) (low : ∀ k, 2 ≤ k → L ^ k ≤ P (l * k) (l * 8) (l * 8) (l * 8))
    (start : P (l * 6) (l * 8) (l * 8) (l * 8) ≤ (1 + r ^ 3) * L ^ 6) :
    State P (2 * l) 3 (4 * (2 * l)) (4 * (2 * l)) (4 * (2 * l)) r := by
  obtain ⟨K, hK, hKl⟩ : ∃ K : ℝ, 0 < K ∧ K ^ l = L := ⟨L ^ ((l : ℝ)⁻¹), Real.rpow_pos_of_pos hL _, Real.rpow_inv_natCast_pow hL.le hl.ne'⟩
  have e8 : 4 * (2 * l) = l * 8 := by ring
  refine cube_of_bounds h (by omega) (L := K) hr hK (fun k hk => ?_) ?_
  · rw [e8]
    have p := h.power (l * 8) (l * 8) (l * 8)
    have a := p.pow_le (p := k) (q := l * k) hk (Nat.le_mul_of_pos_left k hl)
    refine le_of_pow_le_pow_left₀ (n := l * k) (by positivity) (p.nonneg hk) (le_trans ?_ a)
    calc (K ^ k) ^ (l * k) = (L ^ k) ^ k := by rw [← hKl, ← pow_mul, ← pow_mul, ← pow_mul]; congr 1; ring
      _ ≤ _ := pow_le_pow_left₀ (pow_pos hL k).le (low k hk) k
  · rw [e8, show 3 * (2 * l) = l * 6 by ring, pow_mul, hKl]
    exact start

/-- **The test for a family of weights, for any valid numbers.** The first cube has the side `4 l`, the short box the sides `3 l, 4 l, 4 l, 4 l`. -/
theorem cube_state {w : Fluxes} (h : Cells4 w) (hP : Boxes (total w)) {N : Numbers} (V : Valid N) {l : ℕ} (hl : 0 < l) (hpos : 0 < W w (l * 4) (l * 4) (l * 4) (l * 4))
    (h1 : W w (l * 3) (l * 4) (l * 4) (l * 4) ^ 4 ≤ N.A * W w (l * 4) (l * 4) (l * 4) (l * 4) ^ 3)
    (h2 : U w (l * 3) (l * 4) (l * 4) (l * 4) ≤ N.φ * W w (l * 3) (l * 4) (l * 4) (l * 4)) : State (total w) (2 * l) 3 (4 * (2 * l)) (4 * (2 * l)) (4 * (2 * l)) N.r := by
  obtain ⟨s, hs, hsW⟩ : ∃ s : ℝ, 0 < s ∧ s ^ 256 * W w (l * 4) (l * 4) (l * 4) (l * 4) = 1 :=
    ⟨(W w (l * 4) (l * 4) (l * 4) (l * 4))⁻¹ ^ (((256 : ℕ) : ℝ)⁻¹), Real.rpow_pos_of_pos (inv_pos.2 hpos) _, by
      rw [Real.rpow_inv_natCast_pow (inv_pos.2 hpos).le (by norm_num), inv_mul_cancel₀ hpos.ne']⟩
  have hc := (h.unit hl).normalise hs.le
  obtain ⟨L, hL, low, start⟩ := chain hc V hsW
    (by
      change (s ^ (3 * 4 * 4 * 4) * W w (l * 3) (l * 4) (l * 4) (l * 4)) ^ 4 ≤ N.A
      calc (s ^ (3 * 4 * 4 * 4) * W w (l * 3) (l * 4) (l * 4) (l * 4)) ^ 4 = (s ^ 256) ^ 3 * W w (l * 3) (l * 4) (l * 4) (l * 4) ^ 4 := by ring
        _ ≤ (s ^ 256) ^ 3 * (N.A * W w (l * 4) (l * 4) (l * 4) (l * 4) ^ 3) := mul_le_mul_of_nonneg_left h1 (by positivity)
        _ = N.A * (s ^ 256 * W w (l * 4) (l * 4) (l * 4) (l * 4)) ^ 3 := by ring
        _ = N.A := by rw [hsW, one_pow, mul_one])
    (by
      change s ^ (3 * 4 * 4 * 4) * U w (l * 3) (l * 4) (l * 4) (l * 4) ≤ N.φ * (s ^ (3 * 4 * 4 * 4) * W w (l * 3) (l * 4) (l * 4) (l * 4))
      calc s ^ (3 * 4 * 4 * 4) * U w (l * 3) (l * 4) (l * 4) (l * 4) ≤ s ^ (3 * 4 * 4 * 4) * (N.φ * W w (l * 3) (l * 4) (l * 4) (l * 4)) := mul_le_mul_of_nonneg_left h2 (pow_pos hs _).le
        _ = _ := by ring)
  have hs' : 0 < s ^ 512 := pow_pos hs _
  refine state_of_unit hP hl (L := L / s ^ 512) V.e5.2 (div_pos hL hs') (fun k hk => ?_) ?_
  · have := low k hk
    rw [total_normalise] at this
    rw [div_pow, div_le_iff₀ (pow_pos hs' k), ← pow_mul, show 512 * k = k * 8 * 8 * 8 by ring]
    linarith
  · have := start
    rw [total_normalise] at this
    rw [div_pow, mul_div_assoc', le_div_iff₀ (pow_pos hs' 6), ← pow_mul, show 512 * 6 = 6 * 8 * 8 * 8 by norm_num]
    linarith

/-! ### The theorems -/

/-- The state on the cube of side `4n`, from the two inequalities with the constants of the numbers `N`, in the unit of two lattice steps, `n = 4 l`. -/
theorem state_with_twist {Z : Twist → (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily Z) {N : Numbers} (V : Valid N) {l : ℕ} (hl : 0 < l) (hh : TwoInequalities Z (4 * l) N.A N.φ) :
    State (halve (Z fun _ => false)) (2 * l) 3 (4 * (2 * l)) (4 * (2 * l)) (4 * (2 * l)) N.r := by
  obtain ⟨hpos, h1, h2⟩ := hh
  have hP := boxes_of_family hZ
  have e : total (weights Z) = halve (Z fun _ => false) := by
    funext a b c d
    exact total_weights Z a b c d
  have e4 : 2 * (4 * l) = 2 * (l * 4) := by ring
  have e3 : 3 * (4 * l) / 2 = 2 * (l * 3) := by omega
  rw [e4] at hpos h1 h2
  rw [e3] at h1 h2
  have l3 : 0 < l * 3 := by omega
  have l4 : 0 < l * 4 := by omega
  rw [← W_weights Z l3 l4 l4 l4] at h1 h2
  rw [← W_weights Z l4 l4 l4 l4] at h1 hpos
  rw [← U_weights Z l3 l4 l4 l4] at h2
  have st := cube_state (cells_of_family hZ) (e ▸ hP) V hl hpos h1 h2
  rwa [e] at st

/-- **Theorem 1 of the text for the group `{1,-1}`, for all sections with sides at least `4n`, and with the gap `1/(3n)`.** The text has the cubes of side `M ≥ 8n` and the gap `1/(4n)`. -/
theorem with_twist {Z : Twist → (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily Z) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (hh : TwoInequalities Z n (1 + 1 / 200) (1 / 64))
    {M₁ M₂ M₃ : ℕ} (e1 : Even M₁) (e2 : Even M₂) (e3 : Even M₃) (m1 : 4 * n ≤ M₁) (m2 : 4 * n ≤ M₂) (m3 : 4 * n ≤ M₃)
    {J : Type} {t : J → ℝ} (ht : Traces t fun a => Z (fun _ => false) ![a, M₁, M₂, M₃]) : Gap t (1 / (3 * n)) := by
  obtain ⟨l, rfl⟩ := h4
  have hl : 0 < l := by omega
  obtain ⟨N₁, rfl⟩ := e1.two_dvd
  obtain ⟨N₂, rfl⟩ := e2.two_dvd
  obtain ⟨N₃, rfl⟩ := e3.two_dvd
  have hP := boxes_of_family hZ
  have st := state_with_twist hZ pair0_valid hl (by rw [show pair0.A = 1 + 1 / 200 by norm_num [pair0], show pair0.φ = 1 / 64 by norm_num [pair0]]; exact hh)
  have st1 := first_cut hP (by omega) (cut_of_cube (a := N₁) (b := N₂) (c := N₃) (by omega) (by omega) (by omega) (st.mono pair0_valid.e5.2 (r' := 0.1284) (by norm_num [pair0])))
  have hl' : (l : ℝ) ≠ 0 := by exact_mod_cast hl.ne'
  refine gap_of_halve (by omega) (by omega) (by omega) ht fun {J t} h0 hs hz => ?_
  refine gap_of_cut hP (m := 2 * (2 * l)) (by omega) first_factors (by norm_num) (by norm_num) (by positivity) ?_ st1 h0 hs hz
  have e : -((27 : ℕ) / 40 : ℝ) ≤ -(2 * (1 / (3 * ((4 * l : ℕ) : ℝ))) * ((2 * (2 * l) : ℕ) : ℝ)) := by push_cast; field_simp; norm_num
  exact (le_trans (by norm_num) (exp_fortieths 27)).trans (Real.exp_le_exp.2 e)

/-- **The other pairs of constants**: the gap `1/(7n)` for all sections with sides at least `4n`. -/
theorem with_pair {Z : Twist → (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily Z) {N : Numbers} (V : Valid N) (hr : N.r ≤ 0.1563) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (hh : TwoInequalities Z n N.A N.φ)
    {M₁ M₂ M₃ : ℕ} (e1 : Even M₁) (e2 : Even M₂) (e3 : Even M₃) (m1 : 4 * n ≤ M₁) (m2 : 4 * n ≤ M₂) (m3 : 4 * n ≤ M₃)
    {J : Type} {t : J → ℝ} (ht : Traces t fun a => Z (fun _ => false) ![a, M₁, M₂, M₃]) : Gap t (1 / (7 * n)) := by
  obtain ⟨l, rfl⟩ := h4
  have hl : 0 < l := by omega
  obtain ⟨N₁, rfl⟩ := e1.two_dvd
  obtain ⟨N₂, rfl⟩ := e2.two_dvd
  obtain ⟨N₃, rfl⟩ := e3.two_dvd
  have hP := boxes_of_family hZ
  have st3 := others_cut hP (by omega) (cut_of_cube (a := N₁) (b := N₂) (c := N₃) (by omega) (by omega) (by omega) ((state_with_twist hZ V hl hh).mono V.e5.2 hr))
  have hl' : (l : ℝ) ≠ 0 := by exact_mod_cast hl.ne'
  refine gap_of_halve (by omega) (by omega) (by omega) ht fun {J t} h0 hs hz => ?_
  refine gap_of_cut hP (m := 2 * (2 * (2 * (2 * l)))) (by omega) others_factors (by norm_num) (by norm_num) (by positivity) ?_ st3 h0 hs hz
  have e : -((46 : ℕ) / 40 : ℝ) ≤ -(2 * (1 / (7 * ((4 * l : ℕ) : ℝ))) * ((2 * (2 * (2 * (2 * l))) : ℕ) : ℝ)) := by push_cast; field_simp; norm_num
  exact (le_trans (by norm_num) (exp_fortieths 46)).trans (Real.exp_le_exp.2 e)

/-- `W` is nonnegative on boxes with positive even sides. -/
theorem W_nonneg_of_family {Z : Twist → (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily Z) {a b c d : ℕ} (ha : 2 ≤ a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) :
    0 ≤ OneBoxTest4D.W Z ![2 * a, 2 * b, 2 * c, 2 * d] := by
  rw [← W_weights Z (by omega) hb hc hd]
  exact (cells_of_family hZ).W_nonneg ha

/-- Larger constants are weaker hypotheses. -/
theorem TwoInequalities.mono {Z : Twist → (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily Z) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) {A A' φ φ' : ℝ} (h : TwoInequalities Z n A φ) (hA : A ≤ A') (hφ : φ ≤ φ') :
    TwoInequalities Z n A' φ' := by
  obtain ⟨l, rfl⟩ := h4
  refine ⟨h.1, h.2.1.trans (mul_le_mul_of_nonneg_right hA (pow_pos h.1 3).le), h.2.2.trans (mul_le_mul_of_nonneg_right hφ ?_)⟩
  rw [show 3 * (4 * l) / 2 = 2 * (3 * l) by omega]
  exact W_nonneg_of_family hZ (by omega) (by omega) (by omega) (by omega)

end OneBox4
