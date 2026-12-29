import YM.Copies.L7.Vide.Courbure

/-!
# Holonomies and the covariant Poincaré inequality

* `T i n x` is the transport along `n` steps in the direction `i`.
* `rectangle`: the two transports along the halves of a rectangle differ by at most the sum of the
  distances of the plaquettes to `1`.
* `poincare`: if the holonomies in the directions `0` and `1` almost anticommute in the mean, then
  `‖f‖₄² ≤ 7/4 ‖∇f‖₂²` for every function `f` with imaginary values.
-/

open Quaternion Finset

noncomputable section
namespace Vide.Data

/-- The Sobolev inequality for the group `G` with the steps `e i`; the number `N` is the length of the
shortest side. It is proved for the box in `Vide.Sobolev`. -/
def Sobolev (G : Type*) [AddCommGroup G] [Fintype G] (e : Fin 4 → G) (N : ℕ) : Prop :=
  ∀ u : G → ℝ, (∀ x, 0 ≤ u x) → ∑ x, u x ^ 4 ≤
    (9 / 8 * (∑ x, (u (x + e 0) - u x) ^ 2 + ∑ x, (u (x + e 1) - u x) ^ 2 +
      ∑ x, (u (x + e 2) - u x) ^ 2 + ∑ x, (u (x + e 3) - u x) ^ 2) +
      2 / (N : ℝ) ^ 2 * ∑ x, u x ^ 2) ^ 2

variable {G : Type*} [AddCommGroup G] (D : Data G)

/-- Transport along `n` steps in the direction `i`. -/
noncomputable def T (i : Fin 4) : ℕ → G → ℍ[ℝ]
  | 0, _ => 1
  | n + 1, x => T i n x * D.U (x + n • D.e i) i

lemma norm_T (i : Fin 4) (n : ℕ) (x : G) : ‖D.T i n x‖ = 1 := by
  induction n with
  | zero => simp [T]
  | succ n ih => rw [T, norm_mul, ih, D.unit, one_mul]

/-! ### Lines -/

lemma line_point (i : Fin 4) (f : G → ℍ[ℝ]) (n : ℕ) (x : G) :
    ‖D.T i n x * f (x + n • D.e i) * star (D.T i n x) - f x‖ ≤
      ∑ m ∈ range n, ‖D.D₁ i f (x + m • D.e i)‖ := by
  induction n with
  | zero => simp [T]
  | succ n ih =>
    have e : D.T i (n + 1) x * f (x + (n + 1) • D.e i) * star (D.T i (n + 1) x) - f x =
        D.T i n x * D.D₁ i f (x + n • D.e i) * star (D.T i n x) +
          (D.T i n x * f (x + n • D.e i) * star (D.T i n x) - f x) := by
      have h : D.D₁ i f (x + n • D.e i) = D.U (x + n • D.e i) i * f (x + n • D.e i + D.e i) *
          star (D.U (x + n • D.e i) i) - f (x + n • D.e i) := rfl
      rw [h, T, star_mul, succ_nsmul, add_assoc]
      simp only [mul_sub, sub_mul, mul_assoc]
      abel
    rw [e, sum_range_succ, add_comm (∑ m ∈ range n, _)]
    refine (norm_add_le _ _).trans ?_
    rw [norm_conj (D.norm_T i n x)]
    linarith

variable [Fintype G]

lemma line_sum (i : Fin 4) (f : G → ℍ[ℝ]) {n : ℕ} (hn : n • D.e i = 0) :
    ∑ x, ‖D.T i n x * f x * star (D.T i n x) - f x‖ ^ 2 ≤ (n : ℝ) ^ 2 * nsq (D.D₁ i f) := by
  have h : ∀ x, ‖D.T i n x * f x * star (D.T i n x) - f x‖ ^ 2 ≤
      n * ∑ m ∈ range n, ‖D.D₁ i f (x + m • D.e i)‖ ^ 2 := by
    intro x
    have h1 := D.line_point i f n x
    rw [hn, add_zero] at h1
    have h2 := sq_sum_le_card_mul_sum_sq (s := range n)
      (f := fun m => ‖D.D₁ i f (x + m • D.e i)‖)
    rw [card_range] at h2
    exact (pow_le_pow_left₀ (norm_nonneg _) h1 2).trans h2
  calc ∑ x, ‖D.T i n x * f x * star (D.T i n x) - f x‖ ^ 2
      ≤ ∑ x, n * ∑ m ∈ range n, ‖D.D₁ i f (x + m • D.e i)‖ ^ 2 := sum_le_sum fun x _ => h x
    _ = n * ∑ m ∈ range n, ∑ x, ‖D.D₁ i f (x + m • D.e i)‖ ^ 2 := by rw [← mul_sum, sum_comm]
    _ = n * ∑ _m ∈ range n, nsq (D.D₁ i f) := by
        congr 1
        exact sum_congr rfl fun m _ => sum_shift (fun x => ‖D.D₁ i f x‖ ^ 2) _
    _ = _ := by rw [sum_const, card_range, nsmul_eq_mul]; ring

omit [Fintype G]

/-! ### Rectangles -/

lemma plaq_dist {a b c d : ℍ[ℝ]} {z : ℝ} (hc : ‖c‖ = 1) (hd : ‖d‖ = 1) (hz : z * z = 1) :
    ‖a * b - z • (d * c)‖ = ‖z • (a * b * star c * star d) - 1‖ := by
  have e : a * b - z • (d * c) = z • ((z • (a * b * star c * star d) - 1) * (d * c)) := by
    rw [sub_mul, smul_mul_assoc, one_mul, smul_sub, smul_smul, hz, one_smul]
    simp only [mul_assoc, star_mul_cancel_left hd, star_mul_of_unit hc, mul_one]
  have nz : ‖z‖ = 1 := by
    rw [Real.norm_eq_abs]
    rcases mul_self_eq_one_iff.1 hz with h | h <;> rw [h] <;> norm_num
  rw [e, norm_smul, nz, one_mul, norm_mul, norm_mul, hc, hd, mul_one, mul_one]

/-- The product of the signs in a rectangle with `m × n` plaquettes. -/
noncomputable def sgn (i j : Fin 4) (m n : ℕ) (x : G) : ℝ :=
  ∏ l ∈ range m, ∏ r ∈ range n, D.ζ i j (x + l • D.e i + r • D.e j)

lemma norm_prod_ζ (i j : Fin 4) (n : ℕ) (x : G) :
    ‖∏ r ∈ range n, D.ζ i j (x + r • D.e j)‖ = 1 := by
  rw [norm_prod]
  exact prod_eq_one fun r _ => D.norm_ζ i j _

/-- One link times a transport in the direction `j`. -/
lemma strip (i j : Fin 4) (n : ℕ) (x : G) :
    ‖D.U x i * D.T j n (x + D.e i) -
        (∏ r ∈ range n, D.ζ i j (x + r • D.e j)) • (D.T j n x * D.U (x + n • D.e j) i)‖ ≤
      ∑ r ∈ range n, ‖D.P i j (x + r • D.e j) - 1‖ := by
  induction n with
  | zero => simp [T]
  | succ n ih =>
    obtain ⟨s, hs⟩ : ∃ s, s = ∏ r ∈ range n, D.ζ i j (x + r • D.e j) := ⟨_, rfl⟩
    have ns : ‖s‖ = 1 := hs ▸ D.norm_prod_ζ i j n x
    rw [prod_range_succ, sum_range_succ, ← hs]
    rw [← hs] at ih
    have e1 : x + D.e i + n • D.e j = x + n • D.e j + D.e i := add_right_comm _ _ _
    have e2 : x + (n + 1) • D.e j = x + n • D.e j + D.e j := by rw [succ_nsmul, add_assoc]
    have e : D.U x i * D.T j (n + 1) (x + D.e i) -
        (s * D.ζ i j (x + n • D.e j)) • (D.T j (n + 1) x * D.U (x + (n + 1) • D.e j) i) =
        (D.U x i * D.T j n (x + D.e i) - s • (D.T j n x * D.U (x + n • D.e j) i)) *
            D.U (x + n • D.e j + D.e i) j +
          s • (D.T j n x * (D.U (x + n • D.e j) i * D.U (x + n • D.e j + D.e i) j -
            D.ζ i j (x + n • D.e j) • (D.U (x + n • D.e j) j *
              D.U (x + n • D.e j + D.e j) i))) := by
      rw [T, T, e1, e2]
      simp only [mul_sub, sub_mul, smul_sub, mul_smul_comm, smul_mul_assoc, smul_smul, mul_assoc]
      abel
    rw [e]
    refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
    · rw [norm_mul, D.unit, mul_one]; exact ih
    · rw [norm_smul, ns, one_mul, norm_mul, D.norm_T, one_mul,
        plaq_dist (D.unit _ _) (D.unit _ _) (D.sign i j _)]
      rfl

/-- **The two halves of a rectangle.** -/
lemma rectangle (i j : Fin 4) (m n : ℕ) (x : G) :
    ‖D.T i m x * D.T j n (x + m • D.e i) -
        D.sgn i j m n x • (D.T j n x * D.T i m (x + n • D.e j))‖ ≤
      ∑ l ∈ range m, ∑ r ∈ range n, ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖ := by
  induction m with
  | zero => simp [T, sgn]
  | succ m ih =>
    obtain ⟨S, hS⟩ : ∃ S, S = D.sgn i j m n x := ⟨_, rfl⟩
    obtain ⟨s, hs⟩ : ∃ s, s = ∏ r ∈ range n, D.ζ i j (x + m • D.e i + r • D.e j) := ⟨_, rfl⟩
    have ns : ‖s‖ = 1 := hs ▸ D.norm_prod_ζ i j n _
    have h1 : D.sgn i j (m + 1) n x = S * s := by rw [sgn, prod_range_succ, ← hs, hS, sgn]
    rw [h1, sum_range_succ]
    rw [← hS] at ih
    have st := D.strip i j n (x + m • D.e i)
    rw [← hs] at st
    have e1 : x + n • D.e j + m • D.e i = x + m • D.e i + n • D.e j := add_right_comm _ _ _
    have e2 : x + (m + 1) • D.e i = x + m • D.e i + D.e i := by rw [succ_nsmul, add_assoc]
    have e : D.T i (m + 1) x * D.T j n (x + (m + 1) • D.e i) -
        (S * s) • (D.T j n x * D.T i (m + 1) (x + n • D.e j)) =
        s • ((D.T i m x * D.T j n (x + m • D.e i) -
            S • (D.T j n x * D.T i m (x + n • D.e j))) * D.U (x + m • D.e i + n • D.e j) i) +
          D.T i m x * (D.U (x + m • D.e i) i * D.T j n (x + m • D.e i + D.e i) -
            s • (D.T j n (x + m • D.e i) * D.U (x + m • D.e i + n • D.e j) i)) := by
      rw [T, T, e1, e2]
      simp only [mul_sub, sub_mul, smul_sub, mul_smul_comm, smul_mul_assoc, smul_smul, mul_assoc,
        mul_comm s S]
      abel
    rw [e]
    refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
    · rw [norm_smul, ns, one_mul, norm_mul, D.unit, mul_one]; exact ih
    · rw [norm_mul, D.norm_T, one_mul]; exact st

/-- The holonomies of two closed lines commute up to the sign of the rectangle and the curvature. -/
lemma holonomy (i j : Fin 4) {m n : ℕ} (hm : m • D.e i = 0) (hn : n • D.e j = 0) (x : G) :
    ‖D.T i m x * D.T j n x - D.sgn i j m n x • (D.T j n x * D.T i m x)‖ ≤
      ∑ l ∈ range m, ∑ r ∈ range n, ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖ := by
  have h := D.rectangle i j m n x
  rwa [hm, hn, add_zero] at h

variable [Fintype G]

lemma rectangle_sum (i j : Fin 4) (m n : ℕ) :
    ∑ x, (∑ l ∈ range m, ∑ r ∈ range n, ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖) ^ 2 ≤
      ((m : ℝ) * n) ^ 2 * ∑ x, ‖D.P i j x - 1‖ ^ 2 := by
  have h : ∀ x, (∑ l ∈ range m, ∑ r ∈ range n, ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖) ^ 2 ≤
      m * ∑ l ∈ range m, (n * ∑ r ∈ range n, ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖ ^ 2) := by
    intro x
    have h1 := sq_sum_le_card_mul_sum_sq (s := range m)
      (f := fun l => ∑ r ∈ range n, ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖)
    rw [card_range] at h1
    refine h1.trans (mul_le_mul_of_nonneg_left (sum_le_sum fun l _ => ?_) (Nat.cast_nonneg m))
    have h2 := sq_sum_le_card_mul_sum_sq (s := range n)
      (f := fun r => ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖)
    rwa [card_range] at h2
  calc ∑ x, (∑ l ∈ range m, ∑ r ∈ range n, ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖) ^ 2
      ≤ ∑ x, m * ∑ l ∈ range m, (n * ∑ r ∈ range n,
          ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖ ^ 2) := sum_le_sum fun x _ => h x
    _ = m * ∑ l ∈ range m, (n * ∑ r ∈ range n, ∑ x,
          ‖D.P i j (x + l • D.e i + r • D.e j) - 1‖ ^ 2) := by
        rw [← mul_sum, sum_comm]
        congr 1
        refine sum_congr rfl fun l _ => ?_
        rw [← mul_sum, sum_comm]
    _ = m * ∑ _l ∈ range m, (n * ∑ _r ∈ range n, ∑ x, ‖D.P i j x - 1‖ ^ 2) := by
        congr 1
        refine sum_congr rfl fun l _ => ?_
        congr 1
        refine sum_congr rfl fun r _ => ?_
        simp only [add_assoc]
        exact sum_shift (fun x => ‖D.P i j x - 1‖ ^ 2) _
    _ = _ := by
        rw [sum_const, sum_const, card_range, card_range, nsmul_eq_mul, nsmul_eq_mul]; ring

/-! ### The Poincaré inequality -/

lemma E_nonneg (f : G → ℍ[ℝ]) : 0 ≤ D.E f := by
  have h0 := nsq_nonneg (D.D₁ 0 f)
  have h1 := nsq_nonneg (D.D₁ 1 f)
  have h2 := nsq_nonneg (D.D₁ 2 f)
  have h3 := nsq_nonneg (D.D₁ 3 f)
  rw [E]; positivity

/-- The Sobolev inequality for covariant differences. -/
lemma sobolev_cov {N : ℕ} (hS : Sobolev G D.e N) (f : G → ℍ[ℝ]) :
    Real.sqrt (qua f) ≤ 9 / 8 * D.E f + 2 / (N : ℝ) ^ 2 * nsq f := by
  have kato : ∀ i, ∑ x, (‖f (x + D.e i)‖ - ‖f x‖) ^ 2 ≤ nsq (D.D₁ i f) := by
    intro i
    refine sum_le_sum fun x _ => ?_
    have h1 : ‖f (x + D.e i)‖ = ‖D.U x i * f (x + D.e i) * star (D.U x i)‖ :=
      (norm_conj (D.unit x i) _).symm
    have h2 := abs_norm_sub_norm_le (D.U x i * f (x + D.e i) * star (D.U x i)) (f x)
    rw [← h1] at h2
    have h3 := pow_le_pow_left₀ (abs_nonneg _) h2 2
    rwa [sq_abs] at h3
  have h := hS (fun x => ‖f x‖) (fun x => norm_nonneg _)
  have hE := D.E_nonneg f
  have hF := nsq_nonneg f
  have pos : 0 ≤ 9 / 8 * D.E f + 2 / (N : ℝ) ^ 2 * nsq f := by positivity
  rw [Real.sqrt_le_left pos]
  refine h.trans (pow_le_pow_left₀ ?_ ?_ 2)
  · have := fun i => sum_nonneg fun x (_ : x ∈ univ) => sq_nonneg (‖f (x + D.e i)‖ - ‖f x‖)
    have h0 := this 0
    have h1 := this 1
    have h2 := this 2
    have h3 := this 3
    have h4 : 0 ≤ ∑ x, ‖f x‖ ^ 2 := hF
    positivity
  · have h0 := kato 0
    have h1 := kato 1
    have h2 := kato 2
    have h3 := kato 3
    rw [E]
    have : ∑ x, ‖f x‖ ^ 2 = nsq f := rfl
    rw [this]
    linarith

/-- **The covariant Poincaré inequality.** The sides in the directions `0` and `1` are `N`, and the
product of the signs of each rectangle in the plane `01` is `-1`. If `∑ ‖P₀₁ - 1‖² ≤ κ²` with
`κ ≤ 1/70`, then `‖f‖₄² ≤ 7/4 ‖∇f‖₂²` for the functions with imaginary values. -/
theorem poincare {N : ℕ} (hN : 0 < N) (hS : Sobolev G D.e N) (h0 : N • D.e 0 = 0)
    (h1 : N • D.e 1 = 0) (hsgn : ∀ x, D.sgn 0 1 N N x = -1) {κ : ℝ} (κ0 : 0 ≤ κ) (hκ : κ ≤ 1 / 70)
    (hP : ∑ x, ‖D.P 0 1 x - 1‖ ^ 2 ≤ κ ^ 2) {f : G → ℍ[ℝ]} (hf : ∀ x, (f x).re = 0) :
    Real.sqrt (qua f) ≤ 7 / 4 * D.E f := by
  have Nr : (0 : ℝ) < N := Nat.cast_pos.2 hN
  obtain ⟨R, hR⟩ : ∃ R, R = Real.sqrt (qua f) := ⟨_, rfl⟩
  obtain ⟨δ, hδ⟩ : ∃ δ : G → ℝ, ∀ x, δ x = ‖D.T 0 N x * D.T 1 N x + D.T 1 N x * D.T 0 N x‖ :=
    ⟨_, fun _ => rfl⟩
  have q0 : 0 ≤ qua f := sum_nonneg fun x _ => by positivity
  have R0 : 0 ≤ R := hR ▸ Real.sqrt_nonneg _
  have R2 : R ^ 2 = qua f := by rw [hR, Real.sq_sqrt q0]
  have hδ2 : ∑ x, δ x ^ 2 ≤ ((N : ℝ) ^ 2 * κ) ^ 2 := by
    calc ∑ x, δ x ^ 2 ≤ ∑ x, (∑ l ∈ range N, ∑ r ∈ range N,
          ‖D.P 0 1 (x + l • D.e 0 + r • D.e 1) - 1‖) ^ 2 := by
          refine sum_le_sum fun x _ => pow_le_pow_left₀ (hδ x ▸ norm_nonneg _) ?_ 2
          have h := D.holonomy 0 1 h0 h1 x
          rw [hsgn x, neg_one_smul, sub_neg_eq_add] at h
          rwa [hδ x]
      _ ≤ ((N : ℝ) * N) ^ 2 * ∑ x, ‖D.P 0 1 x - 1‖ ^ 2 := D.rectangle_sum 0 1 N N
      _ ≤ ((N : ℝ) * N) ^ 2 * κ ^ 2 := mul_le_mul_of_nonneg_left hP (by positivity)
      _ = _ := by ring
  have bad : ∑ x, δ x * ‖f x‖ ^ 2 ≤ (N : ℝ) ^ 2 * κ * R := by
    have cs := sum_mul_sq_le_sq_mul_sq univ δ (fun x => ‖f x‖ ^ 2)
    have e : ∑ x, (‖f x‖ ^ 2) ^ 2 = R ^ 2 := by
      rw [R2]; exact sum_congr rfl fun x _ => by ring
    rw [e] at cs
    have h : (∑ x, δ x * ‖f x‖ ^ 2) ^ 2 ≤ ((N : ℝ) ^ 2 * κ * R) ^ 2 := by
      calc _ ≤ _ := cs
        _ ≤ ((N : ℝ) ^ 2 * κ) ^ 2 * R ^ 2 := mul_le_mul_of_nonneg_right hδ2 (sq_nonneg _)
        _ = _ := by ring
    exact abs_le_of_sq_le_sq' h (by positivity) |>.2
  have main : nsq f ≤ (N : ℝ) ^ 2 * (1 / 4 * D.E f + 2 * κ * R) := by
    have l0 := D.line_sum 0 f h0
    have l1 := D.line_sum 1 f h1
    have h2 := nsq_nonneg (D.D₁ 2 f)
    have h3 := nsq_nonneg (D.D₁ 3 f)
    have hE : nsq (D.D₁ 0 f) + nsq (D.D₁ 1 f) ≤ D.E f := by rw [E]; linarith
    have hE' := mul_le_mul_of_nonneg_left hE (sq_nonneg (N : ℝ))
    calc nsq f ≤ ∑ x, (1 / 4 * (‖D.T 0 N x * f x * star (D.T 0 N x) - f x‖ ^ 2 +
          ‖D.T 1 N x * f x * star (D.T 1 N x) - f x‖ ^ 2) + 2 * (δ x * ‖f x‖ ^ 2)) := by
          refine sum_le_sum fun x _ => ?_
          have := rigid_pair (D.norm_T 0 N x) (D.norm_T 1 N x) (hf x)
          rw [← hδ x] at this
          linarith
      _ = 1 / 4 * (∑ x, ‖D.T 0 N x * f x * star (D.T 0 N x) - f x‖ ^ 2 +
          ∑ x, ‖D.T 1 N x * f x * star (D.T 1 N x) - f x‖ ^ 2) +
            2 * ∑ x, δ x * ‖f x‖ ^ 2 := by
          rw [sum_add_distrib, ← mul_sum, ← mul_sum, sum_add_distrib]
      _ ≤ _ := by nlinarith
  have sob := D.sobolev_cov hS f
  rw [← hR] at sob ⊢
  have hF : 2 / (N : ℝ) ^ 2 * nsq f ≤ 2 * (1 / 4 * D.E f + 2 * κ * R) := by
    calc 2 / (N : ℝ) ^ 2 * nsq f ≤ 2 / (N : ℝ) ^ 2 * ((N : ℝ) ^ 2 * (1 / 4 * D.E f + 2 * κ * R)) :=
          mul_le_mul_of_nonneg_left main (by positivity)
      _ = _ := by field_simp
  have hE := D.E_nonneg f
  have : κ * R ≤ 1 / 70 * R := mul_le_mul_of_nonneg_right hκ R0
  linarith

end Vide.Data
