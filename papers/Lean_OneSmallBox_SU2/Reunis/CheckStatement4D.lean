/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Examples
import OneBox4.Test
import OneBox4.Diagonal
import Statement4D

/-! # Check: the statements of `Statement4D.lean` are proved by the files of the folder `OneBox4` -/

noncomputable section

namespace CheckStatement4D

open OneBoxTest4D OneBox4

/-- **Statement 1 is proved.** -/
theorem test : OneBoxTest4D.Test := by
  intro Z hZ n hn h4 h M hM hMn J t ht
  refine Gap.mono (with_twist hZ hn h4 h hM hM hM (by omega) (by omega) (by omega) ht) ?_
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  exact one_div_le_one_div_of_le (by positivity) (by linarith)

/-- **Statement 2 is proved.** -/
theorem testWithoutTwist : OneBoxTest4D.TestWithoutTwist := by
  intro Z hZ n hn h4 h M hM hMn J t ht
  refine Gap.mono (without_twist hZ hn h4 (OneInequality.mono h (by norm_num)) hM hM hM hMn hMn hMn ht) ?_
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  exact one_div_le_one_div_of_le (by positivity) (by linarith)

/-- **Statement 3 is proved.** -/
theorem testAllSections : OneBoxTest4D.TestAllSections :=
  ⟨fun _ hZ _ hn h4 h _ _ _ e1 e2 e3 m1 m2 m3 => with_twist hZ hn h4 h e1 e2 e3 m1 m2 m3, fun _ hZ _ hn h4 h _ _ _ e1 e2 e3 m1 m2 m3 => without_twist hZ hn h4 h e1 e2 e3 m1 m2 m3⟩

/-- One pair of constants, from its numbers. -/
theorem pair {N : Numbers} (V : Valid N) (hr : N.r ≤ 0.1563) {A φ : ℝ} (hA : A ≤ N.A) (hφ : φ ≤ N.φ) {Z : Twist → (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily Z) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n)
    (h : TwoInequalities Z n A φ) {M₁ M₂ M₃ : ℕ} (e1 : Even M₁) (e2 : Even M₂) (e3 : Even M₃) (m1 : 4 * n ≤ M₁) (m2 : 4 * n ≤ M₂) (m3 : 4 * n ≤ M₃)
    {J : Type} {t : J → ℝ} (ht : Traces t fun a => Z (fun _ => false) ![a, M₁, M₂, M₃]) : Gap t (1 / (7 * n)) :=
  with_pair hZ V hr hn h4 (TwoInequalities.mono hZ hn h4 h hA hφ) e1 e2 e3 m1 m2 m3 ht

/-- `exp y ≤ 1 / (1 - y)` for `y < 1`, in the form used here. -/
theorem exp_le_of {y A : ℝ} (hy : y < 1) (hA : 1 ≤ A * (1 - y)) : Real.exp y ≤ A := by
  have h1 := Real.add_one_le_exp (-y)
  have h2 : Real.exp y * Real.exp (-y) = 1 := by rw [← Real.exp_add]; simp
  have h3 : Real.exp y * (1 - y) ≤ 1 := by
    rw [← h2]
    exact mul_le_mul_of_nonneg_left (by linarith) (Real.exp_pos y).le
  have h4 : 0 < 1 - y := by linarith
  exact le_of_mul_le_mul_right (h3.trans hA) h4

/-- **Statement 4 is proved.** -/
theorem otherPairs : OneBoxTest4D.OtherPairs := by
  constructor
  · intro c hc Z hZ n hn h4 h M hM hMn J t ht
    have hn' : (0 : ℝ) < n := by exact_mod_cast hn
    have weak : ∀ {J : Type} {t : J → ℝ}, Gap t (1 / (7 * n)) → Gap t (1 / (13 * n)) := fun G => Gap.mono G (one_div_le_one_div_of_le (by positivity) (by linarith))
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hc
    rcases hc with rfl | rfl | rfl
    · exact weak (pair pair1_valid (by norm_num [pair1]) (exp_le_of (by norm_num) (by norm_num [pair1])) (by norm_num [pair1]) hZ hn h4 h hM hM hM (by omega) (by omega) (by omega) ht)
    · exact weak (pair pair3_valid (by norm_num [pair3]) (exp_le_of (by norm_num) (by norm_num [pair3])) (by norm_num [pair3]) hZ hn h4 h hM hM hM (by omega) (by omega) (by omega) ht)
    · exact weak (pair pair5_valid (by norm_num [pair5]) (exp_le_of (by norm_num) (by norm_num [pair5])) (by norm_num [pair5]) hZ hn h4 h hM hM hM (by omega) (by omega) (by omega) ht)
  · intro c hc Z hZ n hn h4 h M₁ M₂ M₃ e1 e2 e3 m1 m2 m3 J t ht
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hc
    rcases hc with rfl | rfl | rfl | rfl | rfl
    · exact pair pair1_valid (by norm_num [pair1]) (by norm_num [pair1]) (by norm_num [pair1]) hZ hn h4 h e1 e2 e3 m1 m2 m3 ht
    · exact pair pair2_valid (by norm_num [pair2]) (by norm_num [pair2]) (by norm_num [pair2]) hZ hn h4 h e1 e2 e3 m1 m2 m3 ht
    · exact pair pair3_valid (by norm_num [pair3]) (by norm_num [pair3]) (by norm_num [pair3]) hZ hn h4 h e1 e2 e3 m1 m2 m3 ht
    · exact pair pair4_valid (by norm_num [pair4]) (by norm_num [pair4]) (by norm_num [pair4]) hZ hn h4 h e1 e2 e3 m1 m2 m3 ht
    · exact pair pair5_valid (by norm_num [pair5]) (by norm_num [pair5]) (by norm_num [pair5]) hZ hn h4 h e1 e2 e3 m1 m2 m3 ht

theorem vec_prod (a b c d : ℕ) : ∏ i, (![a, b, c, d] : Fin 4 → ℕ) i = a * b * c * d := by
  simp only [Fin.prod_univ_four, Matrix.cons_val]

/-- **Statement 5 is proved.** -/
theorem examples : OneBoxTest4D.Examples := by
  refine ⟨⟨example4 1 (1 / 2), example4_family 1 (by norm_num), fun n hn h4 => ?_, fun M hM => ⟨_, _, example4_traces 1 (by norm_num) M, Sum.inl 0, Sum.inr fun _ => false, by simp, ?_, ?_⟩⟩,
    ⟨example4 2 0, example4_family 2 le_rfl, fun n hn h4 => ?_, fun M hM => ⟨_, _, example4_traces 2 le_rfl M, fun g hg => ?_⟩⟩,
    ⟨example4 0 1, example4_family 0 zero_le_one, fun n hn h4 => ?_, fun M hM => ⟨_, _, example4_traces 0 zero_le_one M, fun g hg => ?_⟩⟩⟩
  · -- (a): the flux is at most `(1/2) ^ 10 / 8`
    obtain ⟨x, hx⟩ : ∃ x : ℝ, x = (1 / 2 : ℝ) ^ (3 * n / 2 * (2 * n) * (2 * n) * (2 * n)) := ⟨_, rfl⟩
    have x0 : 0 < x := by rw [hx]; positivity
    have x1 : x ≤ (1 / 2) ^ 10 := by
      rw [hx]
      refine pow_le_pow_of_le_one (by norm_num) (by norm_num) ?_
      have a1 : 6 ≤ 3 * n / 2 := by omega
      have a2 : 8 ≤ 2 * n := by omega
      calc 10 ≤ 6 * 8 * 8 * 8 := by norm_num
        _ ≤ _ := Nat.mul_le_mul (Nat.mul_le_mul (Nat.mul_le_mul a1 a2) a2) a2
    have y0 : (0 : ℝ) < (1 / 2 : ℝ) ^ (2 * n * (2 * n) * (2 * n) * (2 * n)) := by positivity
    unfold TwoInequalities
    simp only [W_example4, u_example4, vec_prod, ← hx]
    refine ⟨⟨by positivity, ?_, ?_⟩, by positivity⟩
    · have b1 : ((1 : ℕ) + x / 8) ^ 4 ≤ 1.005 := by
        calc (((1 : ℕ) : ℝ) + x / 8) ^ 4 ≤ (1 + (1 / 2) ^ 10 / 8) ^ 4 := pow_le_pow_left₀ (by positivity) (by push_cast; linarith) 4
          _ ≤ 1.005 := by norm_num
      have b2 : (1 : ℝ) ≤ (((1 : ℕ) : ℝ) + (1 / 2 : ℝ) ^ (2 * n * (2 * n) * (2 * n) * (2 * n)) / 8) ^ 3 := one_le_pow₀ (by push_cast; linarith)
      refine b1.trans ?_
      have := mul_le_mul_of_nonneg_left b2 (by norm_num : (0 : ℝ) ≤ 1 + 1 / 200)
      refine le_trans (by norm_num) this
    · push_cast
      norm_num at x1
      linarith
  · simp [levels]
  · simp [levels]
  · -- (b): two neutral states with the eigenvalue one
    simp only [W_example4, u_example4, vec_prod]
    have a1 : 3 * n / 2 * (2 * n) * (2 * n) * (2 * n) ≠ 0 := by
      have : 0 < 3 * n / 2 := by omega
      positivity
    rw [zero_pow a1]
    exact ⟨by positivity, by norm_num⟩
  · refine no_gap (i := Sum.inl 0) (j := Sum.inl 1) (by simp) ?_ rfl hg
    rintro (l | l)
    · exact le_rfl
    · simp [levels, zero_pow (by positivity : M * M * M ≠ 0)]
  · -- (c): eight states with the eigenvalue one, in one magnetic sector
    simp only [W_example4, vec_prod, one_pow]
    norm_num
  · refine no_gap (i := Sum.inr fun _ => false) (j := Sum.inr fun _ => true) (by simp [funext_iff]) ?_ rfl hg
    rintro (l | l)
    · exact l.elim0
    · exact le_rfl

/-- **Statement 6 is proved.** -/
theorem formsAgree : OneBoxTest4D.FormsAgree := fun _ => family_iff_operators

/-- **Statement 7 is proved.** -/
theorem operatorTest : OneBoxTest4D.OperatorTest := by
  intro Z hS hT n hn h4 h M hM hMn H _ _ _ D
  exact traces_of_operators D fun ht => test Z (family_of_operators hS hT) n hn h4 h M hM hMn ht

/-- **Statement 8 is proved.** -/
theorem operatorTestWithoutTwist : OneBoxTest4D.OperatorTestWithoutTwist := by
  intro Z hS hT n hn h4 h M hM hMn H _ _ _ D
  have hZ : TwistedFamily fun _ => Z := family_of_operators (fun σ _ L hL => hS σ L hL) fun m M' hM' => by
    obtain ⟨H', i1, i2, i3, ⟨D'⟩⟩ := hT M' hM'
    exact ⟨H', i1, i2, i3, ⟨withTwists D' m⟩⟩
  exact traces_of_operators (Z := fun _ => Z) (withTwists D fun _ => false) fun ht => testWithoutTwist Z hZ n hn h4 h M hM hMn ht

end CheckStatement4D

#print axioms CheckStatement4D.test
#print axioms CheckStatement4D.testWithoutTwist
#print axioms CheckStatement4D.testAllSections
#print axioms CheckStatement4D.otherPairs
#print axioms CheckStatement4D.examples
#print axioms CheckStatement4D.formsAgree
#print axioms CheckStatement4D.operatorTest
#print axioms CheckStatement4D.operatorTestWithoutTwist
