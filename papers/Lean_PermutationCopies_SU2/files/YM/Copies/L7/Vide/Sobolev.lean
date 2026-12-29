import YM.Copies.L7.Vide.Loomis

/-!
# A Sobolev inequality on the discrete torus of dimension four

`sobolev4`: for a function `u ≥ 0` on `ℤ/n₁ × ℤ/n₂ × ℤ/n₃ × ℤ/n₄` with all `n_i ≥ N`,
`∑ u⁴ ≤ (9/8 · ∑_μ ∑ (u(x + e_μ) - u(x))² + 2/N² · ∑ u²)²`.

The proof is direct on the torus. On each circle, `u³` is at most its mean plus half of its total variation.
The inequality of Loomis and Whitney (`Vide.Loomis`) and the Cauchy-Schwarz inequality do the rest.
-/

open Finset

namespace Vide

/-! ### Functions on a circle -/

/-- A sum over `n` consecutive points of the circle `ℤ/n` is a sum over the circle. -/
lemma sum_range_zmod (n : ℕ) [NeZero n] {M : Type*} [AddCommMonoid M] (F : ZMod n → M)
    (y : ZMod n) : ∑ j ∈ range n, F (y + (j : ZMod n)) = ∑ z, F z := by
  have h1 : ∑ j ∈ range n, F (y + (j : ZMod n)) = ∑ z : ZMod n, F (y + z) := by
    refine Finset.sum_bij' (fun j _ => (j : ZMod n)) (fun z _ => z.val) ?_ ?_ ?_ ?_ ?_
    · intro j _; exact mem_univ _
    · intro z _; exact mem_range.2 (ZMod.val_lt z)
    · intro j hj; exact ZMod.val_cast_of_lt (mem_range.1 hj)
    · intro z _; exact ZMod.natCast_zmod_val z
    · intro j _; rfl
  rw [h1]
  exact Fintype.sum_equiv (Equiv.addLeft y) _ _ (fun z => rfl)

/-- Two values of a function on a circle differ by at most half of the total variation. -/
lemma circle_bound (n : ℕ) [NeZero n] (f : ZMod n → ℝ) (x y : ZMod n) :
    2 * (f x - f y) ≤ ∑ z, |f (z + 1) - f z| := by
  obtain ⟨g, hg⟩ : ∃ g : ℕ → ℝ, ∀ j, g j = f (y + (j : ZMod n)) := ⟨_, fun _ => rfl⟩
  have hk : (x - y).val ≤ n := (ZMod.val_lt _).le
  have g0 : g 0 = f y := by simp [hg]
  have gn : g n = f y := by simp [hg]
  have gk : g (x - y).val = f x := by
    rw [hg, ZMod.natCast_zmod_val]; congr 1; abel
  have e1 : ∑ j ∈ range (x - y).val, (g (j + 1) - g j) = g (x - y).val - g 0 := sum_range_sub g _
  have e2 : ∑ j ∈ Ico (x - y).val n, (g (j + 1) - g j) = g n - g (x - y).val := sum_Ico_sub g hk
  have e3 : ∑ j ∈ range (x - y).val, |g (j + 1) - g j| +
      ∑ j ∈ Ico (x - y).val n, |g (j + 1) - g j| = ∑ j ∈ range n, |g (j + 1) - g j| :=
    sum_range_add_sum_Ico _ hk
  have e4 : ∑ j ∈ range n, |g (j + 1) - g j| = ∑ z, |f (z + 1) - f z| := by
    rw [← sum_range_zmod n (fun z => |f (z + 1) - f z|) y]
    refine sum_congr rfl fun j _ => ?_
    rw [hg, hg]
    push_cast
    rw [add_assoc]
  have h1 := abs_sum_le_sum_abs (fun j => g (j + 1) - g j) (range (x - y).val)
  have h2 := abs_sum_le_sum_abs (fun j => g (j + 1) - g j) (Ico (x - y).val n)
  simp only [e1] at h1
  simp only [e2] at h2
  have h3 := le_abs_self (g (x - y).val - g 0)
  have h4 := neg_abs_le (g n - g (x - y).val)
  rw [gk, g0] at h1 h3
  rw [gk, gn] at h2 h4
  linarith

/-- A value of a function on a circle is at most the mean plus half of the total variation. -/
lemma circle_mean (n : ℕ) [NeZero n] (f : ZMod n → ℝ) (x : ZMod n) :
    f x ≤ (∑ z, f z) / n + (∑ z, |f (z + 1) - f z|) / 2 := by
  have h : ∑ y : ZMod n, 2 * (f x - f y) ≤ ∑ _y : ZMod n, ∑ z, |f (z + 1) - f z| :=
    sum_le_sum fun y _ => circle_bound n f x y
  rw [← mul_sum, sum_sub_distrib, sum_const, sum_const, card_univ, ZMod.card, nsmul_eq_mul,
    nsmul_eq_mul] at h
  have hn : (0 : ℝ) < n := Nat.cast_pos.2 (NeZero.pos n)
  have h' : f x - (∑ z, f z) / n ≤ (∑ z, |f (z + 1) - f z|) / 2 := by
    have : (n : ℝ) * (f x - (∑ z, f z) / n) ≤ n * ((∑ z, |f (z + 1) - f z|) / 2) := by
      have e : (n : ℝ) * (f x - (∑ z, f z) / n) = n * f x - ∑ z, f z := by
        field_simp
      rw [e]; linarith
    exact le_of_mul_le_mul_left this hn
  linarith

/-! ### The powers of `u` -/

section powers
variable {G : Type*} [AddCommGroup G] [Fintype G]

/-- The sum over a finite group is invariant under translations. -/
lemma sum_shift {M : Type*} [AddCommMonoid M] (F : G → M) (a : G) : ∑ x, F (x + a) = ∑ x, F x :=
  Fintype.sum_equiv (Equiv.addRight a) _ _ (fun _ => rfl)

omit [AddCommGroup G] in
lemma sum_cube_sq_le {u : G → ℝ} : (∑ x, u x ^ 3) ^ 2 ≤ (∑ x, u x ^ 2) * ∑ x, u x ^ 4 := by
  have := sum_mul_sq_le_sq_mul_sq univ (fun x => u x) (fun x => u x ^ 2)
  calc (∑ x, u x ^ 3) ^ 2 = (∑ x, u x * u x ^ 2) ^ 2 := by
        congr 1; exact sum_congr rfl fun x _ => by ring
    _ ≤ _ := this
    _ = _ := by congr 1; exact sum_congr rfl fun x _ => by ring

lemma cube_diff {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) :
    |b ^ 3 - a ^ 3| ≤ |b - a| * (3 / 2 * (a ^ 2 + b ^ 2)) := by
  have h : b ^ 3 - a ^ 3 = (b - a) * (b ^ 2 + a * b + a ^ 2) := by ring
  rw [h, abs_mul]
  refine mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
  rw [abs_of_nonneg (by positivity)]
  nlinarith [sq_nonneg (a - b)]

/-- The total variation of `u³` in one direction. -/
lemma variation_cube_sq_le {u : G → ℝ} (hu : ∀ x, 0 ≤ u x) (a : G) :
    (∑ x, |u (x + a) ^ 3 - u x ^ 3|) ^ 2 ≤
      9 * ((∑ x, (u (x + a) - u x) ^ 2) * ∑ x, u x ^ 4) := by
  have h1 : ∑ x, |u (x + a) ^ 3 - u x ^ 3| ≤
      ∑ x, |u (x + a) - u x| * (3 / 2 * (u x ^ 2 + u (x + a) ^ 2)) :=
    sum_le_sum fun x _ => cube_diff (hu x) (hu (x + a))
  have h2 := sum_mul_sq_le_sq_mul_sq univ (fun x => |u (x + a) - u x|)
    (fun x => 3 / 2 * (u x ^ 2 + u (x + a) ^ 2))
  have h3 : ∑ x, (3 / 2 * (u x ^ 2 + u (x + a) ^ 2)) ^ 2 ≤ 9 * ∑ x, u x ^ 4 := by
    have hs : ∑ x, u (x + a) ^ 4 = ∑ x, u x ^ 4 := sum_shift (fun x => u x ^ 4) a
    calc ∑ x, (3 / 2 * (u x ^ 2 + u (x + a) ^ 2)) ^ 2
        ≤ ∑ x, (9 / 2 * u x ^ 4 + 9 / 2 * u (x + a) ^ 4) := by
          refine sum_le_sum fun x _ => ?_
          nlinarith [sq_nonneg (u x ^ 2 - u (x + a) ^ 2)]
      _ = 9 * ∑ x, u x ^ 4 := by
          rw [sum_add_distrib, ← mul_sum, ← mul_sum, hs]; ring
  have h4 : ∑ x, |u (x + a) - u x| ^ 2 = ∑ x, (u (x + a) - u x) ^ 2 :=
    sum_congr rfl fun x _ => sq_abs _
  rw [h4] at h2
  calc (∑ x, |u (x + a) ^ 3 - u x ^ 3|) ^ 2
      ≤ (∑ x, |u (x + a) - u x| * (3 / 2 * (u x ^ 2 + u (x + a) ^ 2))) ^ 2 :=
        pow_le_pow_left₀ (sum_nonneg fun x _ => abs_nonneg _) h1 2
    _ ≤ _ := h2
    _ ≤ (∑ x, (u (x + a) - u x) ^ 2) * (9 * ∑ x, u x ^ 4) :=
        mul_le_mul_of_nonneg_left h3 (sum_nonneg fun x _ => sq_nonneg _)
    _ = _ := by ring

end powers

/-! ### The end of the proof -/

lemma final_algebra {Q I₁ I₂ I₃ I₄ m₁ m₂ m₃ m₄ : ℝ} (hQ : 0 ≤ Q) (hm₁ : 0 ≤ m₁) (hm₂ : 0 ≤ m₂) (hm₃ : 0 ≤ m₃) (hm₄ : 0 ≤ m₄)
    (h : Q ^ 3 ≤ I₁ * I₂ * I₃ * I₄) (h₁ : I₁ ^ 2 ≤ 2 * Q * m₁) (h₂ : I₂ ^ 2 ≤ 2 * Q * m₂)
    (h₃ : I₃ ^ 2 ≤ 2 * Q * m₃) (h₄ : I₄ ^ 2 ≤ 2 * Q * m₄) :
    Q ≤ ((m₁ + m₂ + m₃ + m₄) / 2) ^ 2 := by
  rcases hQ.eq_or_lt with h0 | h0
  · rw [← h0]; positivity
  have a : (Q ^ 3) ^ 2 ≤ (I₁ * I₂ * I₃ * I₄) ^ 2 := pow_le_pow_left₀ (pow_nonneg hQ 3) h 2
  have b : (I₁ * I₂ * I₃ * I₄) ^ 2 = I₁ ^ 2 * I₂ ^ 2 * I₃ ^ 2 * I₄ ^ 2 := by ring
  have c : I₁ ^ 2 * I₂ ^ 2 * I₃ ^ 2 * I₄ ^ 2 ≤
      (2 * Q * m₁) * (2 * Q * m₂) * (2 * Q * m₃) * (2 * Q * m₄) :=
    mul_le_mul (mul_le_mul (mul_le_mul h₁ h₂ (sq_nonneg _) (by positivity)) h₃ (sq_nonneg _)
      (by positivity)) h₄ (sq_nonneg _) (by positivity)
  have d : Q ^ 2 ≤ 16 * (m₁ * m₂ * (m₃ * m₄)) := by
    have : Q ^ 4 * Q ^ 2 ≤ Q ^ 4 * (16 * (m₁ * m₂ * (m₃ * m₄))) := by
      calc Q ^ 4 * Q ^ 2 = (Q ^ 3) ^ 2 := by ring
        _ ≤ _ := a.trans (b.le.trans c)
        _ = _ := by ring
    exact le_of_mul_le_mul_left this (by positivity)
  have e1 : m₁ * m₂ ≤ ((m₁ + m₂) / 2) ^ 2 := by nlinarith [sq_nonneg (m₁ - m₂)]
  have e2 : m₃ * m₄ ≤ ((m₃ + m₄) / 2) ^ 2 := by nlinarith [sq_nonneg (m₃ - m₄)]
  have e3 : m₁ * m₂ * (m₃ * m₄) ≤ ((m₁ + m₂) / 2) ^ 2 * ((m₃ + m₄) / 2) ^ 2 :=
    mul_le_mul e1 e2 (by positivity) (by positivity)
  have e4 : ((m₁ + m₂) / 2) * ((m₃ + m₄) / 2) ≤ ((m₁ + m₂ + m₃ + m₄) / 4) ^ 2 := by
    nlinarith [sq_nonneg (m₁ + m₂ - m₃ - m₄)]
  have e5 : (((m₁ + m₂) / 2) * ((m₃ + m₄) / 2)) ^ 2 ≤ (((m₁ + m₂ + m₃ + m₄) / 4) ^ 2) ^ 2 :=
    pow_le_pow_left₀ (by positivity) e4 2
  have f : Q ^ 2 ≤ (((m₁ + m₂ + m₃ + m₄) / 2) ^ 2) ^ 2 := by
    calc Q ^ 2 ≤ 16 * (m₁ * m₂ * (m₃ * m₄)) := d
      _ ≤ 16 * (((m₁ + m₂) / 2) ^ 2 * ((m₃ + m₄) / 2) ^ 2) := by linarith
      _ = 16 * (((m₁ + m₂) / 2) * ((m₃ + m₄) / 2)) ^ 2 := by ring
      _ ≤ 16 * (((m₁ + m₂ + m₃ + m₄) / 4) ^ 2) ^ 2 := by linarith
      _ = _ := by ring
  exact (pow_le_pow_iff_left₀ h0.le (by positivity) (by norm_num)).1 f

/-- One factor of the product: the mean of `u³` plus half of the variation. -/
lemma factor_sq_le {T V L D Q n N : ℝ} (hT : 0 ≤ T) (hN : 0 < N) (hn : N ≤ n)
    (h1 : T ^ 2 ≤ L * Q) (h2 : V ^ 2 ≤ 9 * (D * Q)) :
    (T / n + V / 2) ^ 2 ≤ 2 * Q * (L / N ^ 2 + 9 / 4 * D) := by
  have hn0 : 0 < n := lt_of_lt_of_le hN hn
  have h3 : (T / n) ^ 2 ≤ (L * Q) / N ^ 2 := by
    calc (T / n) ^ 2 ≤ (T / N) ^ 2 :=
          pow_le_pow_left₀ (div_nonneg hT hn0.le) (div_le_div_of_nonneg_left hT hN hn) 2
      _ = T ^ 2 / N ^ 2 := by rw [div_pow]
      _ ≤ _ := div_le_div_of_nonneg_right h1 (by positivity)
  have h4 : (T / n + V / 2) ^ 2 ≤ 2 * (T / n) ^ 2 + 2 * (V / 2) ^ 2 := by
    nlinarith [sq_nonneg (T / n - V / 2)]
  calc (T / n + V / 2) ^ 2 ≤ 2 * (T / n) ^ 2 + 2 * (V / 2) ^ 2 := h4
    _ ≤ 2 * ((L * Q) / N ^ 2) + 9 / 2 * (D * Q) := by nlinarith
    _ = _ := by ring

/-- **The Sobolev inequality on the discrete torus of dimension four.** -/
theorem sobolev4 (n₁ n₂ n₃ n₄ N : ℕ) [NeZero n₁] [NeZero n₂] [NeZero n₃] [NeZero n₄]
    (hN : 0 < N) (h₁ : N ≤ n₁) (h₂ : N ≤ n₂) (h₃ : N ≤ n₃) (h₄ : N ≤ n₄)
    (u : ZMod n₁ × ZMod n₂ × ZMod n₃ × ZMod n₄ → ℝ) (hu : ∀ x, 0 ≤ u x) :
    ∑ x, u x ^ 4 ≤
      (9 / 8 * (∑ x, (u (x + (1, 0, 0, 0)) - u x) ^ 2 + ∑ x, (u (x + (0, 1, 0, 0)) - u x) ^ 2 +
          ∑ x, (u (x + (0, 0, 1, 0)) - u x) ^ 2 + ∑ x, (u (x + (0, 0, 0, 1)) - u x) ^ 2) +
        2 / (N : ℝ) ^ 2 * ∑ x, u x ^ 2) ^ 2 := by
  have hNr : (0 : ℝ) < N := Nat.cast_pos.2 hN
  have c₁ : (N : ℝ) ≤ n₁ := Nat.cast_le.2 h₁
  have c₂ : (N : ℝ) ≤ n₂ := Nat.cast_le.2 h₂
  have c₃ : (N : ℝ) ≤ n₃ := Nat.cast_le.2 h₃
  have c₄ : (N : ℝ) ≤ n₄ := Nat.cast_le.2 h₄
  -- the four functions, one for each direction
  let g₁ : ZMod n₂ → ZMod n₃ → ZMod n₄ → ℝ := fun b c d =>
    (∑ a, u (a, b, c, d) ^ 3) / n₁ + (∑ a, |u (a + 1, b, c, d) ^ 3 - u (a, b, c, d) ^ 3|) / 2
  let g₂ : ZMod n₁ → ZMod n₃ → ZMod n₄ → ℝ := fun a c d =>
    (∑ b, u (a, b, c, d) ^ 3) / n₂ + (∑ b, |u (a, b + 1, c, d) ^ 3 - u (a, b, c, d) ^ 3|) / 2
  let g₃ : ZMod n₁ → ZMod n₂ → ZMod n₄ → ℝ := fun a b d =>
    (∑ c, u (a, b, c, d) ^ 3) / n₃ + (∑ c, |u (a, b, c + 1, d) ^ 3 - u (a, b, c, d) ^ 3|) / 2
  let g₄ : ZMod n₁ → ZMod n₂ → ZMod n₃ → ℝ := fun a b c =>
    (∑ d, u (a, b, c, d) ^ 3) / n₄ + (∑ d, |u (a, b, c, d + 1) ^ 3 - u (a, b, c, d) ^ 3|) / 2
  have p3 : ∀ x, 0 ≤ u x ^ 3 := fun x => pow_nonneg (hu x) 3
  have k₁ : ∀ a b c d, u (a, b, c, d) ^ 3 ≤ g₁ b c d := fun a b c d =>
    circle_mean n₁ (fun a => u (a, b, c, d) ^ 3) a
  have k₂ : ∀ a b c d, u (a, b, c, d) ^ 3 ≤ g₂ a c d := fun a b c d =>
    circle_mean n₂ (fun b => u (a, b, c, d) ^ 3) b
  have k₃ : ∀ a b c d, u (a, b, c, d) ^ 3 ≤ g₃ a b d := fun a b c d =>
    circle_mean n₃ (fun c => u (a, b, c, d) ^ 3) c
  have k₄ : ∀ a b c d, u (a, b, c, d) ^ 3 ≤ g₄ a b c := fun a b c d =>
    circle_mean n₄ (fun d => u (a, b, c, d) ^ 3) d
  have q₁ : ∀ b c d, 0 ≤ g₁ b c d := fun b c d => (p3 _).trans (k₁ 0 b c d)
  have q₂ : ∀ a c d, 0 ≤ g₂ a c d := fun a c d => (p3 _).trans (k₂ a 0 c d)
  have q₃ : ∀ a b d, 0 ≤ g₃ a b d := fun a b d => (p3 _).trans (k₃ a b 0 d)
  have q₄ : ∀ a b c, 0 ≤ g₄ a b c := fun a b c => (p3 _).trans (k₄ a b c 0)
  have hLW := loomisWhitney4 (w := fun a b c d => u (a, b, c, d) ^ 4) (g₁ := g₁) (g₂ := g₂)
    (g₃ := g₃) (g₄ := g₄) (fun a b c d => pow_nonneg (hu _) 4) q₁ q₂ q₃ q₄ (fun a b c d => by
      calc (u (a, b, c, d) ^ 4) ^ 3
          = u (a, b, c, d) ^ 3 * u (a, b, c, d) ^ 3 * u (a, b, c, d) ^ 3 * u (a, b, c, d) ^ 3 := by
            ring
        _ ≤ g₁ b c d * g₂ a c d * g₃ a b d * g₄ a b c :=
            mul_le_mul (mul_le_mul (mul_le_mul (k₁ a b c d) (k₂ a b c d) (p3 _) (q₁ b c d))
              (k₃ a b c d) (p3 _) (mul_nonneg (q₁ b c d) (q₂ a c d))) (k₄ a b c d) (p3 _)
              (mul_nonneg (mul_nonneg (q₁ b c d) (q₂ a c d)) (q₃ a b d)))
  -- the sums
  have P : ∀ F : ZMod n₁ × ZMod n₂ × ZMod n₃ × ZMod n₄ → ℝ,
      ∑ x, F x = ∑ a, ∑ b, ∑ c, ∑ d, F (a, b, c, d) := by
    intro F
    rw [Fintype.sum_prod_type]
    refine sum_congr rfl fun a _ => ?_
    rw [Fintype.sum_prod_type]
    refine sum_congr rfl fun b _ => ?_
    rw [Fintype.sum_prod_type]
  have r₁ : ∑ b, ∑ c, ∑ d, g₁ b c d = (∑ x, u x ^ 3) / n₁ +
      (∑ x, |u (x + (1, 0, 0, 0)) ^ 3 - u x ^ 3|) / 2 := by
    have C : ∀ F : ZMod n₁ → ZMod n₂ → ZMod n₃ → ZMod n₄ → ℝ,
        ∑ b, ∑ c, ∑ d, ∑ a, F a b c d = ∑ a, ∑ b, ∑ c, ∑ d, F a b c d := by
      intro F
      calc ∑ b, ∑ c, ∑ d, ∑ a, F a b c d = ∑ b, ∑ c, ∑ a, ∑ d, F a b c d :=
            sum_congr rfl fun b _ => sum_congr rfl fun c _ => sum_comm
        _ = ∑ b, ∑ a, ∑ c, ∑ d, F a b c d := sum_congr rfl fun b _ => sum_comm
        _ = _ := sum_comm
    rw [P, P, ← C, ← C]
    simp only [g₁, sum_add_distrib, sum_div, Prod.mk_add_mk, add_zero]
  have r₂ : ∑ a, ∑ c, ∑ d, g₂ a c d = (∑ x, u x ^ 3) / n₂ +
      (∑ x, |u (x + (0, 1, 0, 0)) ^ 3 - u x ^ 3|) / 2 := by
    have C : ∀ F : ZMod n₁ → ZMod n₂ → ZMod n₃ → ZMod n₄ → ℝ,
        ∑ a, ∑ c, ∑ d, ∑ b, F a b c d = ∑ a, ∑ b, ∑ c, ∑ d, F a b c d := by
      intro F
      refine sum_congr rfl fun a _ => ?_
      calc ∑ c, ∑ d, ∑ b, F a b c d = ∑ c, ∑ b, ∑ d, F a b c d :=
            sum_congr rfl fun c _ => sum_comm
        _ = _ := sum_comm
    rw [P, P, ← C, ← C]
    simp only [g₂, sum_add_distrib, sum_div, Prod.mk_add_mk, add_zero]
  have r₃ : ∑ a, ∑ b, ∑ d, g₃ a b d = (∑ x, u x ^ 3) / n₃ +
      (∑ x, |u (x + (0, 0, 1, 0)) ^ 3 - u x ^ 3|) / 2 := by
    have C : ∀ F : ZMod n₁ → ZMod n₂ → ZMod n₃ → ZMod n₄ → ℝ,
        ∑ a, ∑ b, ∑ d, ∑ c, F a b c d = ∑ a, ∑ b, ∑ c, ∑ d, F a b c d := by
      intro F
      exact sum_congr rfl fun a _ => sum_congr rfl fun b _ => sum_comm
    rw [P, P, ← C, ← C]
    simp only [g₃, sum_add_distrib, sum_div, Prod.mk_add_mk, add_zero]
  have r₄ : ∑ a, ∑ b, ∑ c, g₄ a b c = (∑ x, u x ^ 3) / n₄ +
      (∑ x, |u (x + (0, 0, 0, 1)) ^ 3 - u x ^ 3|) / 2 := by
    rw [P, P]
    simp only [g₄, sum_add_distrib, sum_div, Prod.mk_add_mk, add_zero]
  have hLW' : (∑ x, u x ^ 4) ^ 3 ≤ (∑ b, ∑ c, ∑ d, g₁ b c d) * (∑ a, ∑ c, ∑ d, g₂ a c d) *
      (∑ a, ∑ b, ∑ d, g₃ a b d) * (∑ a, ∑ b, ∑ c, g₄ a b c) := by
    rw [P (fun x => u x ^ 4)]; exact hLW
  have T0 : 0 ≤ ∑ x, u x ^ 3 := sum_nonneg fun x _ => p3 x
  have L0 : 0 ≤ ∑ x, u x ^ 2 := sum_nonneg fun x _ => sq_nonneg _
  have D0 : ∀ a, 0 ≤ ∑ x, (u (x + a) - u x) ^ 2 := fun a => sum_nonneg fun x _ => sq_nonneg _
  have fin := final_algebra (sum_nonneg fun x _ => pow_nonneg (hu x) 4)
    (m₁ := (∑ x, u x ^ 2) / (N : ℝ) ^ 2 + 9 / 4 * ∑ x, (u (x + (1, 0, 0, 0)) - u x) ^ 2)
    (m₂ := (∑ x, u x ^ 2) / (N : ℝ) ^ 2 + 9 / 4 * ∑ x, (u (x + (0, 1, 0, 0)) - u x) ^ 2)
    (m₃ := (∑ x, u x ^ 2) / (N : ℝ) ^ 2 + 9 / 4 * ∑ x, (u (x + (0, 0, 1, 0)) - u x) ^ 2)
    (m₄ := (∑ x, u x ^ 2) / (N : ℝ) ^ 2 + 9 / 4 * ∑ x, (u (x + (0, 0, 0, 1)) - u x) ^ 2)
    (by have := D0 (1, 0, 0, 0); positivity) (by have := D0 (0, 1, 0, 0); positivity)
    (by have := D0 (0, 0, 1, 0); positivity) (by have := D0 (0, 0, 0, 1); positivity) hLW'
    (by rw [r₁]; exact factor_sq_le T0 hNr c₁ sum_cube_sq_le (variation_cube_sq_le hu _))
    (by rw [r₂]; exact factor_sq_le T0 hNr c₂ sum_cube_sq_le (variation_cube_sq_le hu _))
    (by rw [r₃]; exact factor_sq_le T0 hNr c₃ sum_cube_sq_le (variation_cube_sq_le hu _))
    (by rw [r₄]; exact factor_sq_le T0 hNr c₄ sum_cube_sq_le (variation_cube_sq_le hu _))
  refine fin.trans (le_of_eq ?_)
  ring

end Vide
