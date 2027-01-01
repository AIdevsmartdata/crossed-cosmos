import Mathlib

/-! # The mean Casimir of the flux controls the wall partition function at every angle

`p n` is the probability that the flux carries the SU(2) representation of dimension `n`,
`ψ n θ` the normalized character at `e^{θX}`, `φ = Σ p n ψ n` the ratio `Z(e^{θX}) / Z(1)`, and
`K = Σ p n (n² - 1)/3` the mean Casimir. -/

open Real Filter Topology

namespace YM.Casimir

/-- Normalized SU(2) character of dimension `n` at `e^{θX}` (junk value `0` for `n = 0`). -/
noncomputable def ψ (n : ℕ) (θ : ℝ) : ℝ :=
  (1 / (n : ℝ)) * ∑ j ∈ Finset.range n, Real.cos (((n : ℝ) - 1 - 2 * j) * θ)

/-- The weights `n - 1 - 2j`. -/
noncomputable def m (n j : ℕ) : ℝ := (n : ℝ) - 1 - 2 * j

lemma ψ_eq (n : ℕ) (θ : ℝ) :
    ψ n θ = (1 / (n : ℝ)) * ∑ j ∈ Finset.range n, Real.cos (m n j * θ) := rfl

lemma n_mul_ψ (n : ℕ) (θ : ℝ) :
    (n : ℝ) * ψ n θ = ∑ j ∈ Finset.range n, Real.cos (m n j * θ) := by
  rcases Nat.eq_zero_or_pos n with h | h
  · subst h; simp [ψ]
  · have : (n : ℝ) ≠ 0 := by positivity
    rw [ψ_eq, ← mul_assoc, mul_one_div_cancel this, one_mul]

/-- **1.** The character formula `sin θ · χ_n = sin nθ`. -/
theorem sin_mul_character (n : ℕ) (θ : ℝ) :
    Real.sin θ * ((n : ℝ) * ψ n θ) = Real.sin (n * θ) := by
  rw [n_mul_ψ, Finset.mul_sum]
  have key : ∀ j : ℕ, Real.sin θ * Real.cos (m n j * θ) =
      (Real.sin (((n : ℝ) - 2 * (j : ℕ)) * θ)
        - Real.sin (((n : ℝ) - 2 * ((j + 1 : ℕ) : ℝ)) * θ)) / 2 := by
    intro j
    have e1 : ((n : ℝ) - 2 * (j : ℕ)) * θ = m n j * θ + θ := by unfold m; ring
    have e2 : ((n : ℝ) - 2 * ((j + 1 : ℕ) : ℝ)) * θ = m n j * θ - θ := by
      unfold m; push_cast; ring
    rw [e1, e2, Real.sin_add, Real.sin_sub]; ring
  simp_rw [key]
  rw [← Finset.sum_div,
    Finset.sum_range_sub' (fun j : ℕ => Real.sin (((n : ℝ) - 2 * j) * θ))]
  have e : ((n : ℝ) - 2 * n) * θ = -(n * θ) := by ring
  simp only [Nat.cast_zero, mul_zero, sub_zero, e, Real.sin_neg]
  ring

/-- **1.** `ψ n 0 = 1`. -/
theorem ψ_zero {n : ℕ} (hn : 1 ≤ n) : ψ n 0 = 1 := by
  have : (n : ℝ) ≠ 0 := by
    have : (1 : ℝ) ≤ n := by exact_mod_cast hn
    positivity
  simp [ψ, this]

/-- **1.** `|ψ n θ| ≤ 1`. -/
theorem abs_ψ_le (n : ℕ) (θ : ℝ) : |ψ n θ| ≤ 1 := by
  rcases Nat.eq_zero_or_pos n with h | h
  · subst h; simp [ψ]
  have hn : (0 : ℝ) < n := by exact_mod_cast h
  have hs : |∑ j ∈ Finset.range n, Real.cos (m n j * θ)| ≤ n := by
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    refine (Finset.sum_le_sum fun j _ => Real.abs_cos_le_one _).trans ?_
    simp
  rw [ψ_eq, abs_mul, abs_of_nonneg (by positivity : (0:ℝ) ≤ 1 / n), one_div_mul_eq_div,
    div_le_one hn]
  exact hs

lemma abs_m_le {n j : ℕ} (hj : j ∈ Finset.range n) : |m n j| ≤ n := by
  have h1 : (j : ℝ) + 1 ≤ n := by exact_mod_cast Finset.mem_range.1 hj
  have h0 : (0 : ℝ) ≤ j := Nat.cast_nonneg j
  unfold m
  rw [abs_le]; constructor <;> linarith

/-- First derivative of `ψ n`. -/
noncomputable def ψ1 (n : ℕ) (θ : ℝ) : ℝ :=
  (1 / (n : ℝ)) * ∑ j ∈ Finset.range n, -(Real.sin (m n j * θ) * m n j)

/-- Second derivative of `ψ n`. -/
noncomputable def ψ2 (n : ℕ) (θ : ℝ) : ℝ :=
  (1 / (n : ℝ)) * ∑ j ∈ Finset.range n, -(Real.cos (m n j * θ) * m n j * m n j)

lemma hasDerivAt_ψ (n : ℕ) (θ : ℝ) : HasDerivAt (ψ n) (ψ1 n θ) θ := by
  have h : ∀ j ∈ Finset.range n, HasDerivAt (fun t => Real.cos (m n j * t))
      (-(Real.sin (m n j * θ) * m n j)) θ := by
    intro j _
    have := ((hasDerivAt_id θ).const_mul (m n j)).cos
    simpa [neg_mul] using this
  exact (HasDerivAt.fun_sum h).const_mul (1 / (n : ℝ))

lemma hasDerivAt_ψ1 (n : ℕ) (θ : ℝ) : HasDerivAt (ψ1 n) (ψ2 n θ) θ := by
  have h : ∀ j ∈ Finset.range n, HasDerivAt (fun t => -(Real.sin (m n j * t) * m n j))
      (-(Real.cos (m n j * θ) * m n j * m n j)) θ := by
    intro j _
    have := ((((hasDerivAt_id θ).const_mul (m n j)).sin).mul_const (m n j)).neg
    exact this.congr_deriv (by simp)
  exact (HasDerivAt.fun_sum h).const_mul (1 / (n : ℝ))

lemma abs_avg_le {n : ℕ} (a : ℕ → ℝ) {C : ℝ} (hC : 0 ≤ C) (h : ∀ j ∈ Finset.range n, |a j| ≤ C) :
    |(1 / (n : ℝ)) * ∑ j ∈ Finset.range n, a j| ≤ C := by
  rcases Nat.eq_zero_or_pos n with h0 | h0
  · subst h0; simpa using hC
  have hn : (0 : ℝ) < n := by exact_mod_cast h0
  have hs : |∑ j ∈ Finset.range n, a j| ≤ n * C := by
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    refine (Finset.sum_le_sum h).trans ?_
    simp
  rw [abs_mul, abs_of_nonneg (by positivity : (0:ℝ) ≤ 1 / n), one_div_mul_eq_div,
    div_le_iff₀ hn, mul_comm C]
  exact hs

lemma abs_ψ1_le (n : ℕ) (θ : ℝ) : |ψ1 n θ| ≤ (n : ℝ) ^ 2 := by
  have h1 : |ψ1 n θ| ≤ n := by
    refine abs_avg_le _ (Nat.cast_nonneg n) fun j hj => ?_
    rw [abs_neg, abs_mul]
    exact (mul_le_mul (Real.abs_sin_le_one _) (abs_m_le hj) (abs_nonneg _) zero_le_one).trans
      (one_mul _).le
  refine h1.trans ?_
  rcases Nat.eq_zero_or_pos n with h0 | h0
  · subst h0; simp
  have : (1 : ℝ) ≤ n := by exact_mod_cast h0
  nlinarith

lemma abs_ψ2_le (n : ℕ) (θ : ℝ) : |ψ2 n θ| ≤ (n : ℝ) ^ 2 := by
  refine abs_avg_le _ (sq_nonneg _) fun j hj => ?_
  rw [abs_neg, abs_mul, abs_mul, sq]
  have := abs_m_le hj
  refine mul_le_mul ?_ this (abs_nonneg _) (Nat.cast_nonneg n)
  exact (mul_le_mul (Real.abs_cos_le_one _) this (abs_nonneg _) zero_le_one).trans (one_mul _).le

lemma sum_shift_sq (a : ℝ) (n : ℕ) : ∑ j ∈ Finset.range n, (a - 2 * (j : ℝ)) ^ 2
    = n * a ^ 2 - 2 * a * n * (n - 1) + 2 * ((n : ℝ) - 1) * n * (2 * n - 1) / 3 := by
  induction n with
  | zero => simp
  | succ k ih => rw [Finset.sum_range_succ, ih]; push_cast; ring

lemma sum_m_sq (n : ℕ) : ∑ j ∈ Finset.range n, (m n j) ^ 2 = n * ((n : ℝ) ^ 2 - 1) / 3 := by
  unfold m
  rw [sum_shift_sq]; ring

lemma ψ2_zero (n : ℕ) : ψ2 n 0 = -(((n : ℝ) ^ 2 - 1) / 3) * (if n = 0 then 0 else 1) := by
  have e : ∑ j ∈ Finset.range n, -(Real.cos (m n j * 0) * m n j * m n j)
      = -(n * ((n : ℝ) ^ 2 - 1) / 3) := by
    rw [← sum_m_sq, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [mul_zero, Real.cos_zero]; ring
  unfold ψ2
  rw [e]
  split_ifs with h
  · subst h; simp
  · have : (n : ℝ) ≠ 0 := by exact_mod_cast h
    field_simp

/-- The data: a probability on the dimensions with a finite second moment. -/
structure Law (p : ℕ → ℝ) : Prop where
  nonneg : ∀ n, 0 ≤ p n
  zero : p 0 = 0
  total : HasSum p 1
  moment : Summable fun n : ℕ => (n : ℝ) ^ 2 * p n

/-- `φ θ = Z(e^{θX}) / Z(1)`. -/
noncomputable def φ (p : ℕ → ℝ) (θ : ℝ) : ℝ := ∑' n, p n * ψ n θ

/-- The mean Casimir of the flux, `E_p[(n² - 1)/3]`. -/
noncomputable def K (p : ℕ → ℝ) : ℝ := ∑' n, p n * (((n : ℝ) ^ 2 - 1) / 3)

variable {p : ℕ → ℝ}

lemma summable_dom (hp : Law p) (g : ℕ → ℝ) (h : ∀ n, |g n| ≤ (n : ℝ) ^ 2) :
    Summable fun n => p n * g n := by
  refine Summable.of_norm_bounded hp.moment fun n => ?_
  rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (hp.nonneg n), mul_comm]
  exact mul_le_mul_of_nonneg_right (h n) (hp.nonneg n)

lemma summable_φ (hp : Law p) (θ : ℝ) : Summable fun n => p n * ψ n θ := by
  refine Summable.of_norm_bounded hp.total.summable fun n => ?_
  rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (hp.nonneg n)]
  exact mul_le_of_le_one_right (hp.nonneg n) (abs_ψ_le n θ)

lemma summable_K (hp : Law p) : Summable fun n => p n * (((n : ℝ) ^ 2 - 1) / 3) := by
  have key : ∀ n, 0 ≤ p n * (((n : ℝ) ^ 2 - 1) / 3) ∧
      p n * (((n : ℝ) ^ 2 - 1) / 3) ≤ (n : ℝ) ^ 2 * p n := by
    intro n
    rcases Nat.eq_zero_or_pos n with h0 | h0
    · subst h0; simp [hp.zero]
    have : (1 : ℝ) ≤ n := by exact_mod_cast h0
    have h2 : (1:ℝ) ≤ (n:ℝ)^2 := by nlinarith
    refine ⟨mul_nonneg (hp.nonneg n) (by linarith), ?_⟩
    rw [mul_comm ((n : ℝ) ^ 2)]
    exact mul_le_mul_of_nonneg_left (by linarith) (hp.nonneg n)
  exact Summable.of_nonneg_of_le (fun n => (key n).1) (fun n => (key n).2) hp.moment

lemma bound_u (hp : Law p) (g : ℕ → ℝ → ℝ) (h : ∀ n θ, |g n θ| ≤ (n : ℝ) ^ 2) (n : ℕ) (θ : ℝ) :
    ‖p n * g n θ‖ ≤ (n : ℝ) ^ 2 * p n := by
  rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (hp.nonneg n), mul_comm]
  exact mul_le_mul_of_nonneg_right (h n θ) (hp.nonneg n)

lemma hasDerivAt_φ (hp : Law p) (θ : ℝ) : HasDerivAt (φ p) (∑' n, p n * ψ1 n θ) θ :=
  hasDerivAt_tsum (g := fun n t => p n * ψ n t) (g' := fun n t => p n * ψ1 n t) hp.moment
    (fun n t => (hasDerivAt_ψ n t).const_mul (p n))
    (fun n t => bound_u hp ψ1 abs_ψ1_le n t) (summable_φ hp 0) θ

lemma hasDerivAt_φ1 (hp : Law p) (θ : ℝ) :
    HasDerivAt (fun t => ∑' n, p n * ψ1 n t) (∑' n, p n * ψ2 n θ) θ :=
  hasDerivAt_tsum (g := fun n t => p n * ψ1 n t) (g' := fun n t => p n * ψ2 n t) hp.moment
    (fun n t => (hasDerivAt_ψ1 n t).const_mul (p n))
    (fun n t => bound_u hp ψ2 abs_ψ2_le n t)
    (summable_dom hp (fun n => ψ1 n 0) fun n => abs_ψ1_le n 0) θ

lemma deriv_φ (hp : Law p) : deriv (φ p) = fun t => ∑' n, p n * ψ1 n t :=
  funext fun t => (hasDerivAt_φ hp t).deriv

/-- **2.** `φ` is twice differentiable at every point. -/
theorem φ_twice_differentiable (hp : Law p) :
    Differentiable ℝ (φ p) ∧ Differentiable ℝ (deriv (φ p)) := by
  refine ⟨fun θ => (hasDerivAt_φ hp θ).differentiableAt, ?_⟩
  rw [deriv_φ hp]
  exact fun θ => (hasDerivAt_φ1 hp θ).differentiableAt

/-- **2.** `φ 0 = 1`. -/
theorem φ_zero (hp : Law p) : φ p 0 = 1 := by
  have e : (fun n => p n * ψ n 0) = p := by
    funext n
    rcases Nat.eq_zero_or_pos n with h0 | h0
    · subst h0; simp [hp.zero]
    · rw [ψ_zero h0, mul_one]
  unfold φ
  rw [e]; exact hp.total.tsum_eq

/-- **2.** `φ'(0) = 0`. -/
theorem deriv_φ_zero (hp : Law p) : deriv (φ p) 0 = 0 := by
  rw [deriv_φ hp]
  have e : ∀ n, p n * ψ1 n 0 = 0 := by
    intro n; simp [ψ1]
  simp only [e, tsum_zero]

/-- **2.** `φ''(0) = -K`. -/
theorem deriv2_φ_zero (hp : Law p) : deriv (deriv (φ p)) 0 = -K p := by
  rw [deriv_φ hp, (hasDerivAt_φ1 hp 0).deriv]
  unfold K
  rw [← tsum_neg]
  refine tsum_congr fun n => ?_
  rw [ψ2_zero]
  split_ifs with h
  · subst h; simp [hp.zero]
  · ring

/-- **2.** `-(log φ)''(0) = K`. -/
theorem deriv2_log_φ_zero (hp : Law p) :
    -deriv (deriv (fun θ => Real.log (φ p θ))) 0 = K p := by
  have d1 := (φ_twice_differentiable hp).1
  have d2 := (φ_twice_differentiable hp).2
  have h0 : φ p 0 ≠ 0 := by rw [φ_zero hp]; exact one_ne_zero
  have ev : deriv (fun θ => Real.log (φ p θ)) =ᶠ[𝓝 0] fun θ => deriv (φ p) θ / φ p θ := by
    filter_upwards [d1.continuous.continuousAt.eventually_ne h0] with θ hθ
    exact ((d1 θ).hasDerivAt.log hθ).deriv
  have h := ((d2 0).hasDerivAt.fun_div (d1 0).hasDerivAt h0).deriv
  rw [ev.deriv_eq, h, deriv2_φ_zero hp, deriv_φ_zero hp, φ_zero hp]
  ring

lemma one_sub_φ (hp : Law p) (θ : ℝ) :
    HasSum (fun n => p n * (1 - ψ n θ)) (1 - φ p θ) := by
  have h := hp.total.sub (summable_φ hp θ).hasSum
  simpa only [mul_sub, mul_one, φ] using h

lemma one_sub_ψ_le (n : ℕ) (hn : 1 ≤ n) (θ : ℝ) :
    1 - ψ n θ ≤ (((n : ℝ) ^ 2 - 1) / 3) * (θ ^ 2 / 2) := by
  have hn0 : (0 : ℝ) < n := by
    have : (1 : ℝ) ≤ n := by exact_mod_cast hn
    linarith
  have h : ∑ j ∈ Finset.range n, (1 - (m n j * θ) ^ 2 / 2)
      ≤ ∑ j ∈ Finset.range n, Real.cos (m n j * θ) :=
    Finset.sum_le_sum fun j _ => Real.one_sub_sq_div_two_le_cos
  have e : ∑ j ∈ Finset.range n, (1 - (m n j * θ) ^ 2 / 2)
      = n * (1 - (((n : ℝ) ^ 2 - 1) / 3) * (θ ^ 2 / 2)) := by
    have e1 : ∀ j, 1 - (m n j * θ) ^ 2 / 2 = 1 - (θ ^ 2 / 2) * (m n j) ^ 2 := fun j => by ring
    simp_rw [e1]
    rw [Finset.sum_sub_distrib, ← Finset.mul_sum, sum_m_sq]
    simp; ring
  rw [e, ← n_mul_ψ] at h
  have := le_of_mul_le_mul_left h hn0
  linarith

/-- **3.** Quadratic bound at every angle. -/
theorem one_sub_φ_le_quadratic (hp : Law p) (θ : ℝ) : 1 - φ p θ ≤ K p * θ ^ 2 / 2 := by
  have h2 := (summable_K hp).hasSum.mul_right (θ ^ 2 / 2)
  have := hasSum_le (fun n => ?_) (one_sub_φ hp θ) h2
  · unfold K; linarith
  rcases Nat.eq_zero_or_pos n with h0 | h0
  · subst h0; simp [hp.zero]
  rw [mul_assoc]
  exact mul_le_mul_of_nonneg_left (one_sub_ψ_le n h0 θ) (hp.nonneg n)

/-- `P(n ≥ 2)`. -/
noncomputable def tail (p : ℕ → ℝ) : ℝ := ∑' n, if 2 ≤ n then p n else 0

/-- `P(n even)`. -/
noncomputable def evenMass (p : ℕ → ℝ) : ℝ := ∑' n, if Even n then p n else 0

lemma summable_ite (hp : Law p) (P : ℕ → Prop) [DecidablePred P] :
    Summable fun n => if P n then p n else 0 := by
  refine Summable.of_nonneg_of_le (fun n => ?_) (fun n => ?_) hp.total.summable
  · split_ifs
    exacts [hp.nonneg n, le_rfl]
  · split_ifs
    exacts [le_rfl, hp.nonneg n]

/-- **3.** `1 - φ θ ≤ 2 P(n ≥ 2)`. -/
theorem one_sub_φ_le_tail (hp : Law p) (θ : ℝ) : 1 - φ p θ ≤ 2 * tail p := by
  have h2 := (summable_ite hp (fun n => 2 ≤ n)).hasSum.mul_left 2
  refine hasSum_le (fun n => ?_) (one_sub_φ hp θ) h2
  split_ifs with h
  · have := (abs_le.1 (abs_ψ_le n θ)).1
    rw [mul_comm 2]
    exact mul_le_mul_of_nonneg_left (by linarith) (hp.nonneg n)
  · have : n = 0 ∨ n = 1 := by omega
    rcases this with h0 | h1
    · subst h0; simp [hp.zero]
    · subst h1; simp [ψ]

/-- **3.** `φ θ ≤ 1`, so that the two bounds above control `|1 - φ θ|`. -/
theorem φ_le_one (hp : Law p) (θ : ℝ) : φ p θ ≤ 1 := by
  refine hasSum_le (fun n => ?_) (summable_φ hp θ).hasSum hp.total
  exact mul_le_of_le_one_right (hp.nonneg n) (abs_le.1 (abs_ψ_le n θ)).2

/-- **3.** `|1 - φ θ| ≤ 2 P(n ≥ 2)`. -/
theorem abs_one_sub_φ_le_tail (hp : Law p) (θ : ℝ) : |1 - φ p θ| ≤ 2 * tail p := by
  rw [abs_of_nonneg (sub_nonneg.2 (φ_le_one hp θ))]
  exact one_sub_φ_le_tail hp θ

/-- **3.** `P(n ≥ 2) ≤ K` (Markov). -/
theorem tail_le_K (hp : Law p) : tail p ≤ K p := by
  refine hasSum_le (fun n => ?_) (summable_ite hp (fun n => 2 ≤ n)).hasSum (summable_K hp).hasSum
  split_ifs with h
  · have h2 : (2 : ℝ) ≤ n := by exact_mod_cast h
    have : (1:ℝ) ≤ ((n : ℝ) ^ 2 - 1) / 3 := by nlinarith
    exact le_mul_of_one_le_right (hp.nonneg n) this
  · have : n = 0 ∨ n = 1 := by omega
    rcases this with h0 | h1
    · subst h0; simp [hp.zero]
    · subst h1; simp

lemma ψ_pi {n : ℕ} (hn : 1 ≤ n) : ψ n π = if Even n then -1 else 1 := by
  obtain ⟨k, rfl⟩ : ∃ k, n = k + 1 := ⟨n - 1, by omega⟩
  have e : ∀ j ∈ Finset.range (k + 1), Real.cos (m (k + 1) j * π) = (-1) ^ k := by
    intro j _
    have e1 : m (k + 1) j * π = (k : ℝ) * π - (j : ℝ) * (2 * π) := by
      unfold m; push_cast; ring
    rw [e1, Real.cos_sub_nat_mul_two_pi, Real.cos_nat_mul_pi]
  have hk : ((k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
  rw [ψ_eq, Finset.sum_congr rfl e, Finset.sum_const, Finset.card_range, nsmul_eq_mul,
    ← mul_assoc, one_div_mul_cancel hk, one_mul]
  rcases Nat.even_or_odd k with h | h
  · rw [h.neg_one_pow, if_neg (by simpa [Nat.even_add_one] using h)]
  · rw [h.neg_one_pow, if_pos h.add_one]

/-- **4.** The center vortex: `φ π = 1 - 2 P(n even)`. -/
theorem φ_pi (hp : Law p) : φ p π = 1 - 2 * evenMass p := by
  have h := hp.total.sub ((summable_ite hp (fun n => Even n)).hasSum.mul_left 2)
  refine HasSum.tsum_eq (h.congr_fun fun n => ?_)
  rcases Nat.eq_zero_or_pos n with h0 | h0
  · subst h0; simp [hp.zero]
  rw [ψ_pi h0]
  split_ifs <;> ring

lemma evenMass_le_tail (hp : Law p) : evenMass p ≤ tail p := by
  refine hasSum_le (fun n => ?_) (summable_ite hp (fun n => Even n)).hasSum
    (summable_ite hp (fun n => 2 ≤ n)).hasSum
  split_ifs with h1 h2 h2
  · exact le_rfl
  · have : n = 0 := by
      rcases h1 with ⟨k, hk⟩; omega
    subst this; rw [hp.zero]
  · exact hp.nonneg n
  · exact le_rfl

/-- **4.** `φ π ≥ 1 - 2K`. -/
theorem φ_pi_ge (hp : Law p) : 1 - 2 * K p ≤ φ p π := by
  rw [φ_pi hp]
  linarith [(evenMass_le_tail hp).trans (tail_le_K hp)]

/-- **The mean Casimir controls every angle.** For a law `p` on the dimensions `n ≥ 1` with
finite second moment, `φ = Σ p_n χ_n / n` is twice differentiable, `K = E_p[(n²-1)/3]` is its
curvature at `0` (also that of `-log φ`), and `K` bounds `1 - φ θ` at every angle `θ`. -/
theorem casimir_controls_every_angle (p : ℕ → ℝ) (hp : Law p) :
    (Differentiable ℝ (φ p) ∧ Differentiable ℝ (deriv (φ p))) ∧
    φ p 0 = 1 ∧ deriv (φ p) 0 = 0 ∧ deriv (deriv (φ p)) 0 = -K p ∧
    -deriv (deriv (fun θ => Real.log (φ p θ))) 0 = K p ∧
    (∀ θ, 1 - φ p θ ≤ K p * θ ^ 2 / 2) ∧
    (∀ θ, |1 - φ p θ| ≤ 2 * tail p) ∧ 2 * tail p ≤ 2 * K p ∧
    φ p π = 1 - 2 * evenMass p ∧ 1 - 2 * K p ≤ φ p π :=
  ⟨φ_twice_differentiable hp, φ_zero hp, deriv_φ_zero hp, deriv2_φ_zero hp,
    deriv2_log_φ_zero hp, one_sub_φ_le_quadratic hp, abs_one_sub_φ_le_tail hp,
    by linarith [tail_le_K hp], φ_pi hp, φ_pi_ge hp⟩

#print axioms sin_mul_character
#print axioms ψ_zero
#print axioms abs_ψ_le
#print axioms casimir_controls_every_angle

end YM.Casimir
