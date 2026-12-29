/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Rounds
import Statement4D

/-!
# From a family with (S) and (T) to the boxes of the proof, and the theorem without twist

The unit of length is two lattice steps, so that all even sides become all positive integers. To have no side condition in the proofs, a box with a side 0 gets the value 0.
-/

noncomputable section

namespace OneBox4

open OneBox

open OneBoxTest4D
open Real (exp exp_nat_mul exp_le_exp)

/-- The value on the box with the sides `2a, 2b, 2c, 2d`, and 0 if one side is 0. -/
def halve (Z : (Fin 4 → ℕ) → ℝ) (a b c d : ℕ) : ℝ := if a = 0 ∨ b = 0 ∨ c = 0 ∨ d = 0 then 0 else Z ![2 * a, 2 * b, 2 * c, 2 * d]

theorem halve_of_pos (Z : (Fin 4 → ℕ) → ℝ) {a b c d : ℕ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) : halve Z a b c d = Z ![2 * a, 2 * b, 2 * c, 2 * d] := by
  unfold halve
  rw [if_neg (by omega)]

theorem isPowerSum_zero : IsPowerSum fun _ => 0 :=
  ⟨Unit, fun _ => 0, fun _ => le_rfl, by simp, fun k hk => by simp [show k ≠ 0 by omega]⟩

theorem vec_swap01 (a b c d : ℕ) : (![a, b, c, d] : Fin 4 → ℕ) ∘ (Equiv.swap (0 : Fin 4) 1) = ![b, a, c, d] := by
  funext i; fin_cases i <;> rfl

theorem vec_swap12 (a b c d : ℕ) : (![a, b, c, d] : Fin 4 → ℕ) ∘ (Equiv.swap (1 : Fin 4) 2) = ![a, c, b, d] := by
  funext i; fin_cases i <;> rfl

theorem vec_swap23 (a b c d : ℕ) : (![a, b, c, d] : Fin 4 → ℕ) ∘ (Equiv.swap (2 : Fin 4) 3) = ![a, b, d, c] := by
  funext i; fin_cases i <;> rfl

theorem even_sides {a b c d : ℕ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) (i : Fin 4) :
    Even ((![2 * a, 2 * b, 2 * c, 2 * d] : Fin 4 → ℕ) i) ∧ 0 < (![2 * a, 2 * b, 2 * c, 2 * d] : Fin 4 → ℕ) i := by
  fin_cases i <;> simp [ha, hb, hc, hd]

theorem halve_swap (Z Z' : (Fin 4 → ℕ) → ℝ) (σ : Equiv.Perm (Fin 4)) (hZ : ∀ L : Fin 4 → ℕ, (∀ i, Even (L i) ∧ 0 < L i) → Z' (L ∘ σ) = Z L) {a b c d a' b' c' d' : ℕ}
    (e : (![2 * a, 2 * b, 2 * c, 2 * d] : Fin 4 → ℕ) ∘ σ = ![2 * a', 2 * b', 2 * c', 2 * d'])
    (h0 : (a = 0 ∨ b = 0 ∨ c = 0 ∨ d = 0) ↔ (a' = 0 ∨ b' = 0 ∨ c' = 0 ∨ d' = 0)) : halve Z a b c d = halve Z' a' b' c' d' := by
  unfold halve
  by_cases h : a = 0 ∨ b = 0 ∨ c = 0 ∨ d = 0
  · rw [if_pos h, if_pos (h0.1 h)]
  · rw [if_neg h, if_neg (fun h' => h (h0.2 h')), ← e, hZ _ (even_sides (by omega) (by omega) (by omega) (by omega))]

theorem permute_zero (σ : Equiv.Perm (Fin 4)) : permute σ (fun _ => false) = fun _ => false := by
  funext p
  unfold permute
  split_ifs <;> rfl

theorem sign_false (h : Bool) : sign h false = 1 := by cases h <;> simp [sign]

/-- The squares of the eigenvalues, for the unit of two lattice steps. -/
theorem summable_sq_sq {J : Type} {t : J → ℝ} (h0 : ∀ j, 0 ≤ t j) (hs : Summable fun j => t j ^ 2) : Summable fun j => (t j ^ 2) ^ 2 := by
  simp only [← pow_mul]
  exact summable_powers h0 one_le_two hs (by norm_num)

/-- The partition function without twist satisfies the hypotheses of `Larger.lean`. -/
theorem boxes_of_family {Z : Twist → (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily Z) : Boxes (halve (Z fun _ => false)) where
  symm01 a b c d := halve_swap _ _ (Equiv.swap 0 1) (fun L hL => by simpa only [permute_zero] using hZ.symmetry (Equiv.swap 0 1) (fun _ => false) L hL) (vec_swap01 _ _ _ _) (by tauto)
  symm12 a b c d := halve_swap _ _ (Equiv.swap 1 2) (fun L hL => by simpa only [permute_zero] using hZ.symmetry (Equiv.swap 1 2) (fun _ => false) L hL) (vec_swap12 _ _ _ _) (by tauto)
  symm23 a b c d := halve_swap _ _ (Equiv.swap 2 3) (fun L hL => by simpa only [permute_zero] using hZ.symmetry (Equiv.swap 2 3) (fun _ => false) L hL) (vec_swap23 _ _ _ _) (by tauto)
  power b c d := by
    by_cases h : b = 0 ∨ c = 0 ∨ d = 0
    · exact isPowerSum_zero.congr fun a _ => by unfold halve; rw [if_pos (Or.inr h)]
    · obtain ⟨J, t, p, h0, hs, ht⟩ := hZ.transfer (fun _ => false) ![2 * b, 2 * c, 2 * d] (fun i => by fin_cases i <;> simp <;> omega)
      refine ⟨J, fun j => t j ^ 2, fun j => sq_nonneg _, summable_sq_sq h0 hs, fun a ha => ?_⟩
      simp only [halve_of_pos (Z fun _ => false) (by omega : 0 < a) (by omega : 0 < b) (by omega : 0 < c) (by omega : 0 < d)]
      have := ht (2 * a) (even_two_mul a) (by omega) (fun _ => false) (fun _ _ => rfl)
      simp only [sign_false, Finset.prod_const_one, one_mul] at this
      rw [show (![2 * a, 2 * b, 2 * c, 2 * d] : Fin 4 → ℕ) = Fin.cons (2 * a) ![2 * b, 2 * c, 2 * d] from rfl, this]
      exact tsum_congr fun j => pow_mul _ _ _

/-- From the gap for the unit of two lattice steps to the gap per lattice step. -/
theorem gap_of_halve {Z : (Fin 4 → ℕ) → ℝ} {N₁ N₂ N₃ : ℕ} (h1 : 0 < N₁) (h2 : 0 < N₂) (h3 : 0 < N₃) {J : Type} {t : J → ℝ} (ht : Traces t fun a => Z ![a, 2 * N₁, 2 * N₂, 2 * N₃]) {g : ℝ}
    (H : ∀ {J : Type} {t : J → ℝ}, (∀ j, 0 ≤ t j) → Summable (fun j => t j ^ 2) → (∀ k, 2 ≤ k → halve Z k N₁ N₂ N₃ = ∑' j, t j ^ k) → ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ≤ t i * exp (-(2 * g))) :
    Gap t g := by
  obtain ⟨h0, hs, h⟩ := ht
  obtain ⟨i, hi, a⟩ := H (t := fun j => t j ^ 2) (fun j => sq_nonneg _) (summable_sq_sq h0 hs) (fun k hk => by
    rw [halve_of_pos _ (by omega) h1 h2 h3]
    exact (h (2 * k) (even_two_mul k) (by omega)).trans (tsum_congr fun j => pow_mul _ _ _))
  have ti : 0 < t i := lt_of_pow_lt_pow_left₀ 2 (h0 i) (by simpa using hi)
  refine ⟨i, ti, fun j hj => le_of_pow_le_pow_left₀ two_ne_zero (by positivity) ((a j hj).trans (le_of_eq ?_))⟩
  rw [mul_pow, ← exp_nat_mul]
  congr 2
  push_cast
  ring

/-! ## No twist -/

/-- The cube of side `4 m`: from the inequality to the state `r = 0.1582`. -/
theorem start_without_twist {P : ℕ → ℕ → ℕ → ℕ → ℝ} (h : Boxes P) {m : ℕ} (hm : 0 < m) (hpos : 0 < P (4 * m) (4 * m) (4 * m) (4 * m))
    (h1 : P (3 * m) (4 * m) (4 * m) (4 * m) ^ 4 ≤ 1.014 * P (4 * m) (4 * m) (4 * m) (4 * m) ^ 3) : State P m 3 (4 * m) (4 * m) (4 * m) 0.1582 := by
  have hp := (h.power (4 * m) (4 * m) (4 * m)).comp_mul hm
  obtain ⟨L, T⟩ := hp.top (p := 3) (q := 4) (C := 1.014) (x := 0.1582) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by simpa only [mul_comm m] using hpos)
    (by simpa only [mul_comm m] using h1) (by norm_num)
  obtain ⟨K, hK, hKm⟩ : ∃ K : ℝ, 0 < K ∧ K ^ m = L := ⟨L ^ ((m : ℝ)⁻¹), Real.rpow_pos_of_pos T.pos _, Real.rpow_inv_natCast_pow T.pos.le hm.ne'⟩
  refine cube_of_bounds h hm (L := K) (by norm_num) hK (fun k hk => ?_) ?_
  · -- the largest base is at least `K`
    have p := h.power (4 * m) (4 * m) (4 * m)
    have a := p.pow_le (p := k) (q := m * k) hk (Nat.le_mul_of_pos_left k hm)
    refine le_of_pow_le_pow_left₀ (n := m * k) (by positivity) (p.nonneg hk) (le_trans ?_ a)
    calc (K ^ k) ^ (m * k) = (L ^ k) ^ k := by rw [← hKm, ← pow_mul, ← pow_mul, ← pow_mul]; congr 1; ring
      _ ≤ _ := pow_le_pow_left₀ (pow_pos T.pos k).le (T.low k hk) k
  · have := T.start
    rw [← hKm, ← pow_mul, mul_comm m 3] at this
    exact this

/-- The proof only needs exchange of the sides and power sums on boxes with even sides. -/
theorem without_twist_of_boxes {Z : (Fin 4 → ℕ) → ℝ} (h : Boxes (halve Z)) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h1 : OneInequality Z n 1.014)
    {M₁ M₂ M₃ : ℕ} (e1 : Even M₁) (e2 : Even M₂) (e3 : Even M₃) (m1 : 2 * n ≤ M₁) (m2 : 2 * n ≤ M₂) (m3 : 2 * n ≤ M₃)
    {J : Type} {t : J → ℝ} (ht : Traces t fun a => Z ![a, M₁, M₂, M₃]) : Gap t (1 / (5 * n)) := by
  obtain ⟨m, rfl⟩ := h4
  have hm : 0 < m := by omega
  obtain ⟨N₁, rfl⟩ := e1.two_dvd
  obtain ⟨N₂, rfl⟩ := e2.two_dvd
  obtain ⟨N₃, rfl⟩ := e3.two_dvd
  have st : State (halve Z) m 3 (4 * m) (4 * m) (4 * m) 0.1582 := by
    refine start_without_twist h hm ?_ ?_
    · rw [halve_of_pos _ (by omega) (by omega) (by omega) (by omega)]
      exact h1.1
    · rw [halve_of_pos _ (by omega) (by omega) (by omega) (by omega), halve_of_pos _ (by omega) (by omega) (by omega) (by omega)]
      have e := h1.2
      rwa [show 3 * (4 * m) / 2 = 2 * (3 * m) by omega] at e
  have st3 := free_cut h hm (cut_of_cube (a := N₁) (b := N₂) (c := N₃) (by omega) (by omega) (by omega) st)
  have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  refine gap_of_halve (by omega) (by omega) (by omega) ht fun {J t} h0 hs hz => ?_
  refine gap_of_cut h (m := 2 * (2 * (2 * m))) (by omega) free_factors (by norm_num) (by norm_num) (by positivity) ?_ st3 h0 hs hz
  have e : -(2 * (1 / (5 * ((4 * m : ℕ) : ℝ))) * ((2 * (2 * (2 * m)) : ℕ) : ℝ)) = -((32 : ℕ) / 40) := by push_cast; field_simp; norm_num
  rw [e]
  exact le_trans (by norm_num) (exp_fortieths 32)

/-- The original one-box theorem, for every even section. -/
theorem without_twist {Z : (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily fun _ => Z) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h1 : OneInequality Z n 1.014)
    {M₁ M₂ M₃ : ℕ} (e1 : Even M₁) (e2 : Even M₂) (e3 : Even M₃) (m1 : 2 * n ≤ M₁) (m2 : 2 * n ≤ M₂) (m3 : 2 * n ≤ M₃)
    {J : Type} {t : J → ℝ} (ht : Traces t fun a => Z ![a, M₁, M₂, M₃]) : Gap t (1 / (5 * n)) :=
  without_twist_of_boxes (Z := Z) (boxes_of_family hZ) hn h4 h1 e1 e2 e3 m1 m2 m3 ht

/-- The form required by the kernel norm estimate. The real eigenvalues may have either sign.
Use only the traces at positive even times, starting with the Hilbert–Schmidt norm squared. -/
theorem gap_of_even_traces {Z : (Fin 4 → ℕ) → ℝ} (h : Boxes (halve Z))
    {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h1 : OneInequality Z n 1.014)
    {M₁ M₂ M₃ : ℕ} (e1 : Even M₁) (e2 : Even M₂) (e3 : Even M₃)
    (m1 : 2 * n ≤ M₁) (m2 : 2 * n ≤ M₂) (m3 : 2 * n ≤ M₃)
    {J : Type} {l : J → ℝ}
    (ht : ∀ k : ℕ, 0 < k → HasSum (fun j => l j ^ (2 * k)) (Z ![2 * k, M₁, M₂, M₃])) :
    ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * exp (-(1 / (5 * (n : ℝ)))) := by
  have tr : Traces (fun j => |l j|) (fun a => Z ![a, M₁, M₂, M₃]) := by
    refine ⟨fun _ => abs_nonneg _, ?_, ?_⟩
    · simpa only [sq_abs, mul_one] using (ht 1 one_pos).summable
    · intro a ha hp
      obtain ⟨k, rfl⟩ := ha.two_dvd
      exact (ht k (by omega)).tsum_eq.symm.trans
        (tsum_congr fun j => by rw [pow_mul, pow_mul, sq_abs])
  obtain ⟨i, hi, hrest⟩ := without_twist_of_boxes h hn h4 h1 e1 e2 e3 m1 m2 m3 tr
  exact ⟨i, abs_pos.mp hi, hrest⟩

/-- In the four-argument convention of the Wilson integral, time is last.
The conclusion can be fed directly to the kernel norm estimate. -/
theorem ratio_gap (Z : ℕ → ℕ → ℕ → ℕ → ℝ)
    (h : Boxes fun a b c d => if a = 0 ∨ b = 0 ∨ c = 0 ∨ d = 0 then 0
      else Z (2 * b) (2 * c) (2 * d) (2 * a))
    {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (hpos : 0 < Z (2*n) (2*n) (2*n) (2*n))
    (hR : Z (2*n) (2*n) (2*n) (3*n/2) ^ 4 ≤ 1.014 * Z (2*n) (2*n) (2*n) (2*n) ^ 3)
    {U V W : ℕ} (eU : Even U) (eV : Even V) (eW : Even W)
    (hU : 2*n ≤ U) (hV : 2*n ≤ V) (hW : 2*n ≤ W)
    {J : Type} {l : J → ℝ} (hl : ∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Z U V W a)) :
    ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * exp (-(1 / (5 * (n : ℝ)))) :=
  gap_of_even_traces (Z := fun L => Z (L 1) (L 2) (L 3) (L 0))
    h hn h4 ⟨hpos, hR⟩ eU eV eW hU hV hW (l := l) (fun k hk => hl (2*k) (by omega))

theorem OneInequality.mono {Z : (Fin 4 → ℕ) → ℝ} {n : ℕ} {A A' : ℝ} (h : OneInequality Z n A) (hA : A ≤ A') : OneInequality Z n A' :=
  ⟨h.1, h.2.trans (mul_le_mul_of_nonneg_right hA (pow_pos h.1 3).le)⟩

theorem Gap.mono {J : Type} {t : J → ℝ} {g g' : ℝ} (h : Gap t g) (hg : g' ≤ g) : Gap t g' := by
  obtain ⟨i, hi, a⟩ := h
  exact ⟨i, hi, fun j hj => (a j hj).trans (mul_le_mul_of_nonneg_left (exp_le_exp.2 (neg_le_neg hg)) hi.le)⟩

end OneBox4

#print axioms OneBox4.without_twist
#print axioms OneBox4.gap_of_even_traces
#print axioms OneBox4.ratio_gap
