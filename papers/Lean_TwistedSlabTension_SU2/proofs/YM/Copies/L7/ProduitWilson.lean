import Mathlib
noncomputable section
namespace YM.Copies.L7

open Real Finset
/-- Product over the `N`-th roots of unity: `∏ (2 cosh ω - 2 cos (2πj/N)) = 2 cosh (N ω) - 2`.
Hint: `2 cosh ω - 2 cos θ = |e^ω - e^{iθ}|^2 e^{-ω}`; use `X^N - 1 = ∏ (X - ζ)` over the `N`-th roots of unity
(for instance `Complex.isPrimitiveRoot_exp` and `X_pow_sub_one_eq_prod`, or `Polynomial.nthRootsFinset`). -/
theorem prod_cosh_sub_cos (N : ℕ) (hN : 0 < N) (ω : ℝ) :
    ∏ j ∈ range N, (2 * cosh ω - 2 * cos (2 * π * j / N)) = 2 * cosh (N * ω) - 2 := by
  classical
  letI : NeZero N := ⟨hN.ne'⟩
  let ζ : ℂ := Complex.exp (2 * π * Complex.I / N)
  let z : ℂ := Complex.exp (ω : ℂ)

  have hexp_pow (a : ℂ) (n : ℕ) :
      Complex.exp a ^ n = Complex.exp ((n : ℂ) * a) := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [pow_succ, ih]
      have harg : ((n.succ : ℕ) : ℂ) * a = (n : ℂ) * a + a := by
        push_cast
        ring
      rw [harg, Complex.exp_add]

  have hexp_pow_real (x : ℝ) (n : ℕ) :
      Real.exp x ^ n = Real.exp (n * x) := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [pow_succ, ih]
      have harg : ((n.succ : ℕ) : ℝ) * x = (n : ℝ) * x + x := by
        push_cast
        ring
      rw [harg, Real.exp_add]

  have hζ : IsPrimitiveRoot ζ N := by
    dsimp [ζ]
    exact Complex.isPrimitiveRoot_exp N hN.ne'

  have hroot (j : ℕ) :
      ζ ^ j = Complex.exp ((2 * π * j / N : ℝ) * Complex.I) := by
    dsimp [ζ]
    rw [hexp_pow]
    congr 1
    push_cast
    ring

  have hzpow : z ^ N = Complex.exp ((N * ω : ℝ) : ℂ) := by
    dsimp [z]
    rw [hexp_pow]
    congr 1
    push_cast
    ring

  have hfactor (x : ℝ) :
      2 * cosh ω - 2 * cos x =
        Real.exp (-ω) *
          Complex.normSq (Complex.exp (ω : ℂ) - Complex.exp (x * Complex.I)) := by
    have hnorm :
        Complex.normSq (Complex.exp (ω : ℂ) - Complex.exp (x * Complex.I)) =
          (Real.exp ω) ^ 2 - 2 * Real.exp ω * cos x + 1 := by
      simp [Complex.normSq, Complex.exp_re, Complex.exp_im] <;>
        nlinarith [Real.sin_sq_add_cos_sq x]
    rw [hnorm, Real.cosh_eq, Real.exp_neg]
    field_simp [Real.exp_ne_zero] <;> ring

  have hfinal (y : ℝ) :
      Real.exp (-y) * Complex.normSq (Complex.exp (y : ℂ) - 1) =
        2 * cosh y - 2 := by
    have hnorm :
        Complex.normSq (Complex.exp (y : ℂ) - 1) = (Real.exp y - 1) ^ 2 := by
      simp [Complex.normSq, Complex.exp_re, Complex.exp_im] <;> ring
    rw [hnorm, Real.cosh_eq, Real.exp_neg]
    field_simp [Real.exp_ne_zero] <;> ring

  have hroots : Polynomial.nthRootsFinset N (1 : ℂ) =
      (range N).image (fun j => ζ ^ j) := by
    ext x
    constructor
    · intro hx
      have hxpow : x ^ N = 1 :=
        (Polynomial.mem_nthRootsFinset hN (1 : ℂ)).mp hx
      obtain ⟨j, hj, hjx⟩ := hζ.eq_pow_of_pow_eq_one hxpow
      apply Finset.mem_image.mpr
      refine ⟨j, Finset.mem_range.mpr hj, ?_⟩
      rw [hjx]
    · intro hx
      obtain ⟨j, hj, rfl⟩ := Finset.mem_image.mp hx
      apply (Polynomial.mem_nthRootsFinset hN (1 : ℂ)).mpr
      calc
        (ζ ^ j) ^ N = (ζ ^ N) ^ j := by
          rw [← pow_mul, mul_comm, pow_mul]
        _ = 1 := by rw [hζ.pow_eq_one, one_pow]

  have hprod : z ^ N - 1 = ∏ j ∈ range N, (z - ζ ^ j) := by
    have h := congrArg (Polynomial.eval z)
      (Polynomial.X_pow_sub_one_eq_prod hN hζ)
    calc
      z ^ N - 1 = ∏ x ∈ Polynomial.nthRootsFinset N (1 : ℂ), (z - x) := by
        simpa only [Polynomial.eval_sub, Polynomial.eval_pow, Polynomial.eval_X,
          Polynomial.eval_one, Polynomial.eval_prod, Polynomial.eval_C] using h
      _ = ∏ x ∈ (range N).image (fun j => ζ ^ j), (z - x) := by rw [hroots]
      _ = ∏ j ∈ range N, (z - ζ ^ j) := by
        apply Finset.prod_image
        intro i hi j hj hij
        exact hζ.pow_inj (Finset.mem_range.mp hi) (Finset.mem_range.mp hj) hij

  have hnormprod (s : Finset ℕ) (f : ℕ → ℂ) :
      (s.prod (fun j => Complex.normSq (f j))) =
        Complex.normSq (s.prod f) := by
    induction s using Finset.induction_on with
    | empty => simp [Complex.normSq]
    | @insert a s ha ih =>
      simp only [Finset.prod_insert ha, Complex.normSq_mul, ih]

  have hconst : Real.exp (-ω) ^ N = Real.exp (-(N * ω)) := by
    rw [hexp_pow_real]
    congr 1
    push_cast
    ring

  calc
    ∏ j ∈ range N, (2 * cosh ω - 2 * cos (2 * π * j / N)) =
        ∏ j ∈ range N, (Real.exp (-ω) * Complex.normSq (z - ζ ^ j)) := by
      apply Finset.prod_congr rfl
      intro j hj
      rw [hroot]
      simpa [z] using hfactor (2 * π * j / N)
    _ = Real.exp (-ω) ^ N *
        ∏ j ∈ range N, Complex.normSq (z - ζ ^ j) := by
      simp [Finset.prod_mul_distrib]
    _ = Real.exp (-ω) ^ N * Complex.normSq (z ^ N - 1) := by
      rw [hnormprod (range N) (fun j => z - ζ ^ j), ← hprod]
    _ = Real.exp (-(N * ω)) *
        Complex.normSq (Complex.exp ((N * ω : ℝ) : ℂ) - 1) := by
      rw [hconst, hzpow]
    _ = 2 * cosh (N * ω) - 2 := hfinal (N * ω)

open Real
/-- With `ω = 2 arsinh (s/2)` one has `2 cosh ω - 2 = s^2`. -/
theorem cosh_two_arsinh (s : ℝ) : 2 * cosh (2 * arsinh (s / 2)) - 2 = s ^ 2 := by
  rw [cosh_two_mul, cosh_sq, sinh_arsinh]
  ring

open Real
/-- The elementary bound for `F a = 2 (log (1 - e^{-3a}) - 3 log (1 - e^{-a}))`. -/
theorem F_bounds (a : ℝ) (ha : 0 < a) :
    0 < 2 * (log (1 - exp (-3 * a)) - 3 * log (1 - exp (-a))) ∧
    2 * (log (1 - exp (-3 * a)) - 3 * log (1 - exp (-a))) ≤ 6 * exp (-a) / (1 - exp (-a)) := by
  have he : 0 < exp (-a) := exp_pos _
  have he_lt : exp (-a) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  have hden : 0 < 1 - exp (-a) := sub_pos.mpr he_lt
  have h3 : exp (-3 * a) = exp (-a) ^ 3 := by
    calc
      exp (-3 * a) = exp ((-a) + (-a) + (-a)) := by congr 1 <;> ring
      _ = exp (-a) ^ 3 := by rw [exp_add, exp_add]; ring
  have hA : 0 < 1 - exp (-3 * a) := by
    have h : exp (-3 * a) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
    linarith
  let t : ℝ := exp (-a) / (1 - exp (-a))
  have ht : 0 < t := div_pos he hden
  have hratio :
      (1 - exp (-3 * a)) / (1 - exp (-a)) ^ 3 = 1 + 3 * t + 3 * t ^ 2 := by
    rw [h3]
    dsimp [t]
    field_simp [ne_of_gt hden]
    <;> ring
  have hlog :
      log (1 - exp (-3 * a)) - 3 * log (1 - exp (-a)) =
        log (1 + 3 * t + 3 * t ^ 2) := by
    calc
      log (1 - exp (-3 * a)) - 3 * log (1 - exp (-a)) =
          log (1 - exp (-3 * a)) - log ((1 - exp (-a)) ^ 3) := by
            norm_num [Real.log_pow]
      _ = log ((1 - exp (-3 * a)) / (1 - exp (-a)) ^ 3) :=
        (Real.log_div (ne_of_gt hA) (ne_of_gt (pow_pos hden 3))).symm
      _ = log (1 + 3 * t + 3 * t ^ 2) := by rw [hratio]
  have hQ : 1 < 1 + 3 * t + 3 * t ^ 2 := by
    nlinarith [sq_nonneg t]
  have hQle : 1 + 3 * t + 3 * t ^ 2 ≤ (1 + t) ^ 3 := by
    nlinarith [pow_pos ht 3]
  have hlogQ_upper : log (1 + 3 * t + 3 * t ^ 2) ≤ 3 * t := by
    calc
      log (1 + 3 * t + 3 * t ^ 2) ≤ log ((1 + t) ^ 3) :=
        Real.log_le_log (by positivity) hQle
      _ = 3 * log (1 + t) := by norm_num [Real.log_pow]
      _ ≤ 3 * t := by
        have h := Real.log_le_sub_one_of_pos (show 0 < 1 + t by positivity)
        nlinarith
  constructor
  · rw [hlog]
    exact mul_pos (by norm_num) (Real.log_pos hQ)
  · rw [hlog]
    calc
      2 * log (1 + 3 * t + 3 * t ^ 2) ≤ 2 * (3 * t) := by gcongr
      _ = 6 * exp (-a) / (1 - exp (-a)) := by dsimp [t]; ring

open Real Finset
-- Use the fourth-axis product 2 cosh(nw) - 2 = exp(nw) (1-exp(-nw))² and log_mul.
theorem log_hyp (a : ℝ) (ha : 0 < a) :
    Real.log (2 * Real.cosh a - 2) = a + 2 * Real.log (1 - Real.exp (-a)) := by
  have hpos : 0 < 1 - Real.exp (-a) := by
    have h : Real.exp (-a) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
    linarith
  have hfactor : 2 * Real.cosh a - 2 =
      Real.exp a * (1 - Real.exp (-a)) ^ 2 := by
    rw [Real.cosh_eq, Real.exp_neg]
    field_simp [Real.exp_ne_zero] ; ring
  rw [hfactor, Real.log_mul (Real.exp_ne_zero a) (pow_ne_zero 2 hpos.ne'),
    Real.log_pow, Real.log_exp]
  norm_num


#print axioms prod_cosh_sub_cos
#print axioms F_bounds
end YM.Copies.L7
