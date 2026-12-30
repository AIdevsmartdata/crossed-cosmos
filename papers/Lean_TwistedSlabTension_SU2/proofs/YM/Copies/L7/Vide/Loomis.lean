import Mathlib

/-!
# The inequality of Loomis and Whitney in dimension four, for finite sums

`holder3` is Hölder's inequality for three functions, and `loomisWhitney4` follows from four applications of it.
Both are stated without roots.
-/

open Finset

namespace Vide

/-! ### Hölder's inequality for three functions, and the inequality of Loomis and Whitney -/

lemma amgm3 {x y z : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z) :
    x * y * z ≤ ((x + y + z) / 3) ^ 3 := by
  nlinarith [mul_nonneg hx (sq_nonneg (y - z)), mul_nonneg hy (sq_nonneg (x - z)),
    mul_nonneg hz (sq_nonneg (x - y)), mul_nonneg hx (sq_nonneg (x - y)),
    mul_nonneg hx (sq_nonneg (x - z)), mul_nonneg hy (sq_nonneg (y - z)),
    mul_nonneg hy (sq_nonneg (x - y)), mul_nonneg hz (sq_nonneg (y - z)),
    mul_nonneg hz (sq_nonneg (x - z))]

/-- Hölder's inequality for three functions, without roots. -/
lemma holder3 {ι : Type*} [Fintype ι] {w a b c : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (ha : ∀ i, 0 ≤ a i)
    (hb : ∀ i, 0 ≤ b i) (hc : ∀ i, 0 ≤ c i) (h : ∀ i, w i ^ 3 ≤ a i * b i * c i) :
    (∑ i, w i) ^ 3 ≤ (∑ i, a i) * (∑ i, b i) * (∑ i, c i) := by
  obtain ⟨A, hAe⟩ : ∃ A, A = ∑ i, a i := ⟨_, rfl⟩
  obtain ⟨B, hBe⟩ : ∃ B, B = ∑ i, b i := ⟨_, rfl⟩
  obtain ⟨C, hCe⟩ : ∃ C, C = ∑ i, c i := ⟨_, rfl⟩
  have hA : 0 ≤ A := hAe ▸ sum_nonneg fun i _ => ha i
  have hB : 0 ≤ B := hBe ▸ sum_nonneg fun i _ => hb i
  have hC : 0 ≤ C := hCe ▸ sum_nonneg fun i _ => hc i
  rw [← hAe, ← hBe, ← hCe]
  rcases (mul_nonneg (mul_nonneg hA hB) hC).eq_or_lt with h0 | h0
  · have hz : ∀ i, w i = 0 := by
      intro i
      have h1 : a i ≤ A := hAe ▸ single_le_sum (fun i _ => ha i) (mem_univ i)
      have h2 : b i ≤ B := hBe ▸ single_le_sum (fun i _ => hb i) (mem_univ i)
      have h3 : c i ≤ C := hCe ▸ single_le_sum (fun i _ => hc i) (mem_univ i)
      have h4 : a i * b i * c i ≤ A * B * C :=
        mul_le_mul (mul_le_mul h1 h2 (hb i) hA) h3 (hc i) (mul_nonneg hA hB)
      have h5 : w i ^ 3 ≤ 0 := by linarith [h i]
      exact pow_eq_zero_iff (n := 3) (by norm_num) |>.1 (le_antisymm h5 (pow_nonneg (hw i) 3))
    simp [hz, ← h0]
  · have hA' : 0 < A := by
      rcases hA.eq_or_lt with e | e
      · rw [← e] at h0; simp at h0
      · exact e
    have hB' : 0 < B := by
      rcases hB.eq_or_lt with e | e
      · rw [← e] at h0; simp at h0
      · exact e
    have hC' : 0 < C := by
      rcases hC.eq_or_lt with e | e
      · rw [← e] at h0; simp at h0
      · exact e
    obtain ⟨T, hT, hT3⟩ : ∃ T : ℝ, 0 < T ∧ T ^ 3 = A * B * C :=
      ⟨(A * B * C) ^ (((3 : ℕ) : ℝ)⁻¹), Real.rpow_pos_of_pos h0 _,
        Real.rpow_inv_natCast_pow h0.le (by norm_num)⟩
    have key : ∀ i, w i / T ≤ (a i / A + b i / B + c i / C) / 3 := by
      intro i
      have p1 : 0 ≤ a i / A := div_nonneg (ha i) hA
      have p2 : 0 ≤ b i / B := div_nonneg (hb i) hB
      have p3 : 0 ≤ c i / C := div_nonneg (hc i) hC
      have h1 : (w i / T) ^ 3 ≤ ((a i / A + b i / B + c i / C) / 3) ^ 3 := by
        calc (w i / T) ^ 3 = w i ^ 3 / (A * B * C) := by rw [div_pow, hT3]
          _ ≤ (a i * b i * c i) / (A * B * C) := by
              exact div_le_div_of_nonneg_right (h i) h0.le
          _ = (a i / A) * (b i / B) * (c i / C) := by
              field_simp
          _ ≤ _ := amgm3 p1 p2 p3
      exact (pow_le_pow_iff_left₀ (div_nonneg (hw i) hT.le) (by positivity) (by norm_num)).1 h1
    have hs : (∑ i, w i) / T ≤ 1 := by
      calc (∑ i, w i) / T = ∑ i, w i / T := by rw [sum_div]
        _ ≤ ∑ i, (a i / A + b i / B + c i / C) / 3 := sum_le_sum fun i _ => key i
        _ = ((∑ i, a i) / A + (∑ i, b i) / B + (∑ i, c i) / C) / 3 := by
            rw [← sum_div, sum_add_distrib, sum_add_distrib, sum_div, sum_div, sum_div]
        _ = 1 := by
            rw [← hAe, ← hBe, ← hCe, div_self hA'.ne', div_self hB'.ne', div_self hC'.ne']
            norm_num
    have hW : (∑ i, w i) ≤ T := by rwa [div_le_one hT] at hs
    calc (∑ i, w i) ^ 3 ≤ T ^ 3 := pow_le_pow_left₀ (sum_nonneg fun i _ => hw i) hW 3
      _ = A * B * C := hT3

/-- The inequality of Loomis and Whitney in dimension four, without roots. -/
lemma loomisWhitney4 {α β γ δ : Type*} [Fintype α] [Fintype β] [Fintype γ] [Fintype δ]
    {w : α → β → γ → δ → ℝ} {g₁ : β → γ → δ → ℝ} {g₂ : α → γ → δ → ℝ} {g₃ : α → β → δ → ℝ}
    {g₄ : α → β → γ → ℝ}
    (hw : ∀ a b c d, 0 ≤ w a b c d) (h₁ : ∀ b c d, 0 ≤ g₁ b c d) (h₂ : ∀ a c d, 0 ≤ g₂ a c d)
    (h₃ : ∀ a b d, 0 ≤ g₃ a b d) (h₄ : ∀ a b c, 0 ≤ g₄ a b c)
    (h : ∀ a b c d, w a b c d ^ 3 ≤ g₁ b c d * g₂ a c d * g₃ a b d * g₄ a b c) :
    (∑ a, ∑ b, ∑ c, ∑ d, w a b c d) ^ 3 ≤
      (∑ b, ∑ c, ∑ d, g₁ b c d) * (∑ a, ∑ c, ∑ d, g₂ a c d) * (∑ a, ∑ b, ∑ d, g₃ a b d) *
        (∑ a, ∑ b, ∑ c, g₄ a b c) := by
  have s1 : ∀ a b c, (∑ d, w a b c d) ^ 3 ≤
      (∑ d, g₁ b c d) * (∑ d, g₂ a c d) * ((∑ d, g₃ a b d) * g₄ a b c) := by
    intro a b c
    have := holder3 (w := fun d => w a b c d) (a := fun d => g₁ b c d) (b := fun d => g₂ a c d)
      (c := fun d => g₃ a b d * g₄ a b c) (fun d => hw a b c d) (fun d => h₁ b c d)
      (fun d => h₂ a c d) (fun d => mul_nonneg (h₃ a b d) (h₄ a b c))
      (fun d => (h a b c d).trans (le_of_eq (by ring)))
    rwa [← sum_mul] at this
  have s2 : ∀ a b, (∑ c, ∑ d, w a b c d) ^ 3 ≤
      (∑ c, ∑ d, g₁ b c d) * (∑ c, ∑ d, g₂ a c d) * ((∑ d, g₃ a b d) * ∑ c, g₄ a b c) := by
    intro a b
    have := holder3 (w := fun c => ∑ d, w a b c d) (a := fun c => ∑ d, g₁ b c d)
      (b := fun c => ∑ d, g₂ a c d) (c := fun c => (∑ d, g₃ a b d) * g₄ a b c)
      (fun c => sum_nonneg fun d _ => hw a b c d) (fun c => sum_nonneg fun d _ => h₁ b c d)
      (fun c => sum_nonneg fun d _ => h₂ a c d)
      (fun c => mul_nonneg (sum_nonneg fun d _ => h₃ a b d) (h₄ a b c)) (fun c => s1 a b c)
    rwa [← mul_sum] at this
  have s3 : ∀ a, (∑ b, ∑ c, ∑ d, w a b c d) ^ 3 ≤
      ((∑ b, ∑ c, ∑ d, g₁ b c d) * (∑ c, ∑ d, g₂ a c d)) * (∑ b, ∑ d, g₃ a b d) *
        (∑ b, ∑ c, g₄ a b c) := by
    intro a
    have := holder3 (w := fun b => ∑ c, ∑ d, w a b c d)
      (a := fun b => (∑ c, ∑ d, g₁ b c d) * (∑ c, ∑ d, g₂ a c d))
      (b := fun b => ∑ d, g₃ a b d) (c := fun b => ∑ c, g₄ a b c)
      (fun b => sum_nonneg fun c _ => sum_nonneg fun d _ => hw a b c d)
      (fun b => mul_nonneg (sum_nonneg fun c _ => sum_nonneg fun d _ => h₁ b c d)
        (sum_nonneg fun c _ => sum_nonneg fun d _ => h₂ a c d))
      (fun b => sum_nonneg fun d _ => h₃ a b d) (fun b => sum_nonneg fun c _ => h₄ a b c)
      (fun b => (s2 a b).trans (le_of_eq (by ring)))
    rwa [← sum_mul] at this
  have s4 := holder3 (w := fun a => ∑ b, ∑ c, ∑ d, w a b c d)
      (a := fun a => (∑ b, ∑ c, ∑ d, g₁ b c d) * (∑ c, ∑ d, g₂ a c d))
      (b := fun a => ∑ b, ∑ d, g₃ a b d) (c := fun a => ∑ b, ∑ c, g₄ a b c)
      (fun a => sum_nonneg fun b _ => sum_nonneg fun c _ => sum_nonneg fun d _ => hw a b c d)
      (fun a => mul_nonneg
        (sum_nonneg fun b _ => sum_nonneg fun c _ => sum_nonneg fun d _ => h₁ b c d)
        (sum_nonneg fun c _ => sum_nonneg fun d _ => h₂ a c d))
      (fun a => sum_nonneg fun b _ => sum_nonneg fun d _ => h₃ a b d)
      (fun a => sum_nonneg fun b _ => sum_nonneg fun c _ => h₄ a b c) (fun a => s3 a)
  rwa [← mul_sum] at s4

end Vide
