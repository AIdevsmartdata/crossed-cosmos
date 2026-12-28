import WeakSpatialGap.Eigenfunction

/-!
# Gap, file 3: from the exchange inequality to the gap

No spectral theorem: contraction in the weighted sup norm, then log-convexity of `n ↦ ‖Tⁿ f‖²`.
-/

set_option linter.unusedSectionVars false

open MeasureTheory Filter Topology
open scoped BigOperators

noncomputable section
namespace WeakSpatial

universe u

/-- Log-convexity gives `a 1 ^ (n+1) ≤ a 0 ^ n * a (n+1)`. -/
theorem logconvex_pow {a : ℕ → ℝ} (h0 : 0 < a 0) (h1 : 0 < a 1) (hn : ∀ n, 0 ≤ a n)
    (h : ∀ n, a (n + 1) ^ 2 ≤ a n * a (n + 2)) (n : ℕ) : a 1 ^ (n + 1) ≤ a 0 ^ n * a (n + 1) := by
  have key : ∀ n, 0 < a n ∧ 0 < a (n + 1) ∧ a 1 * a n ≤ a 0 * a (n + 1) := by
    intro n
    induction n with
    | zero => exact ⟨h0, h1, by linarith⟩
    | succ n ih =>
      obtain ⟨p0, p1, p2⟩ := ih
      have p3 : 0 < a (n + 2) := by
        by_contra hh
        have : a (n + 2) = 0 := le_antisymm (not_lt.1 hh) (hn _)
        have h' := h n
        rw [this] at h'
        nlinarith [pow_pos p1 2]
      refine ⟨p1, p3, ?_⟩
      refine le_of_mul_le_mul_right ?_ p1
      calc a 1 * a (n + 1) * a (n + 1) = a 1 * a (n + 1) ^ 2 := by ring
        _ ≤ a 1 * (a n * a (n + 2)) := mul_le_mul_of_nonneg_left (h n) h1.le
        _ = a 1 * a n * a (n + 2) := by ring
        _ ≤ a 0 * a (n + 1) * a (n + 2) := mul_le_mul_of_nonneg_right p2 p3.le
        _ = a 0 * a (n + 1 + 1) * a (n + 1) := by ring
  induction n with
  | zero => simp
  | succ n ih =>
    calc a 1 ^ (n + 1 + 1) = a 1 ^ (n + 1) * a 1 := pow_succ _ _
      _ ≤ a 0 ^ n * a (n + 1) * a 1 := mul_le_mul_of_nonneg_right ih h1.le
      _ = a 0 ^ n * (a 1 * a (n + 1)) := by ring
      _ ≤ a 0 ^ n * (a 0 * a (n + 1 + 1)) :=
        mul_le_mul_of_nonneg_left (key (n + 1)).2.2 (pow_nonneg h0.le _)
      _ = _ := by ring

/-- `x ^ N ≤ K * y ^ N` for all `N` forces `x ≤ y`. -/
theorem le_of_pow_le_const {x y K : ℝ} (hy : 0 < y)
    (h : ∀ N : ℕ, 1 ≤ N → x ^ N ≤ K * y ^ N) : x ≤ y := by
  by_contra hh
  push Not at hh
  have h1 : 1 < x / y := (one_lt_div hy).2 hh
  have h2 := (tendsto_pow_atTop_atTop_of_one_lt h1).eventually_gt_atTop K
  obtain ⟨N, hN, hN1⟩ := (h2.and (eventually_ge_atTop 1)).exists
  rw [div_pow, lt_div_iff₀ (pow_pos hy N)] at hN
  exact absurd (h N hN1) (not_le.2 hN)

section
variable {Y : Type u} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y] [SecondCountableTopology Y]
  [MeasurableSpace Y] [BorelSpace Y] (ν : Measure Y) [IsFiniteMeasure ν]

/-- Cauchy–Schwarz for real integrals. -/
theorem cs {h k : Y → ℝ} (hh : MemLp h 2 ν) (hk : MemLp k 2 ν) :
    (∫ U, h U * k U ∂ν) ^ 2 ≤ (∫ U, h U ^ 2 ∂ν) * ∫ U, k U ^ 2 ∂ν := by
  have i1 := hh.integrable_sq
  have i2 := hk.integrable_sq
  have i3 : Integrable (fun U => h U * k U) ν := hh.integrable_mul hk
  have key : ∀ t : ℝ, 0 ≤ (∫ U, k U ^ 2 ∂ν) * (t * t) + (-2 * ∫ U, h U * k U ∂ν) * t +
      ∫ U, h U ^ 2 ∂ν := by
    intro t
    have e : ∫ U, (h U - t * k U) ^ 2 ∂ν = (∫ U, k U ^ 2 ∂ν) * (t * t) +
        (-2 * ∫ U, h U * k U ∂ν) * t + ∫ U, h U ^ 2 ∂ν := by
      have : ∀ U, (h U - t * k U) ^ 2 = (t * t) * k U ^ 2 + (-2 * t) * (h U * k U) + h U ^ 2 :=
        fun U => by ring
      simp only [this]
      have p1 : Integrable (fun U => t * t * k U ^ 2 + -2 * t * (h U * k U)) ν :=
        (i2.const_mul _).add (i3.const_mul _)
      rw [integral_add p1 i1, integral_add (i2.const_mul _) (i3.const_mul _), integral_const_mul, integral_const_mul]
      ring
    rw [← e]
    exact integral_nonneg fun U => sq_nonneg _
  have := discrim_le_zero key
  rw [discrim] at this
  nlinarith

/-- `T h` is continuous for an integrable `h`. -/
theorem apply_cont {T : Y → Y → ℝ} (hT : Continuous (Function.uncurry T)) {h : Y → ℝ}
    (hh : Integrable h ν) : Continuous fun U => ∫ W, T U W * h W ∂ν := by
  obtain ⟨C, hC⟩ := isCompact_univ.exists_bound_of_continuousOn hT.continuousOn
  refine continuous_of_dominated (bound := fun W => C * ‖h W‖) (fun U => ?_) (fun U => ?_)
    (hh.norm.const_mul C) ?_
  · exact (cont_right hT U).aestronglyMeasurable.mul hh.aestronglyMeasurable
  · refine Eventually.of_forall fun W => ?_
    rw [norm_mul]
    exact mul_le_mul_of_nonneg_right (hC (U, W) (Set.mem_univ _)) (norm_nonneg _)
  · exact Eventually.of_forall fun W => (cont_left hT W).mul_const _

theorem memLp_cont {f : Y → ℝ} (hf : Continuous f) : MemLp f 2 ν := by
  obtain ⟨C, hC⟩ := isCompact_univ.exists_bound_of_continuousOn hf.continuousOn
  exact MemLp.of_bound hf.aestronglyMeasurable C
    (Eventually.of_forall fun y => hC y (Set.mem_univ _))

/-- **Contraction.** If `K` satisfies the exchange inequality with error `P`, then on functions
orthogonal to the positive eigenfunction `ψ` it contracts the norm `sup |g| / ψ` by the factor `P`
relative to the eigenvalue. -/
theorem contraction [Nonempty Y] [NeZero ν] {K : Y → Y → ℝ} (hK : Continuous (Function.uncurry K))
    (hs : ∀ U V, K U V = K V U) {P Λ : ℝ} (hΛ : 0 < Λ)
    (h : ∀ U V U' V' : Y, (1 - P) * (K U U' * K V V') ≤ K U V' * K V U') {ψ : Y → ℝ}
    (hψ : Continuous ψ) (hψ0 : ∀ U, 0 < ψ U) (he : ∀ U, ∫ W, K U W * ψ W ∂ν = Λ * ψ U)
    {g : Y → ℝ} (hg : Continuous g) {G : ℝ} (hG : ∀ U, |g U| ≤ G * ψ U)
    (ho : ∫ U, g U * ψ U ∂ν = 0) (U : Y) : |∫ W, K U W * g W ∂ν| ≤ Λ * P * G * ψ U := by
  set Z : ℝ := ∫ U, ψ U ^ 2 ∂ν with hZ
  have hZ0 : 0 < Z := integral_pos_of_cont ν (hψ.pow 2) fun U => pow_pos (hψ0 U) 2
  have cU := cont_right hK
  -- one integration against `ψ`
  have h1 : ∀ V W, (1 - P) * K V W * ψ U ≤ ψ V * K U W := by
    intro V W
    have : ∫ V', ((1 - P) * K V W) * (K U V' * ψ V') ∂ν ≤ ∫ V', K U W * (K V V' * ψ V') ∂ν := by
      refine integral_mono (integrable_cont ν (by have := cU U; fun_prop))
        (integrable_cont ν (by have := cU V; fun_prop)) fun V' => ?_
      have := mul_le_mul_of_nonneg_right (h V U W V') (hψ0 V').le
      simp only []
      nlinarith [this]
    rw [integral_const_mul, integral_const_mul, he, he] at this
    refine le_of_mul_le_mul_left ?_ hΛ
    linarith
  -- second integration
  have h2 : ∀ W, (1 - P) * Λ * ψ U * ψ W ≤ Z * K U W := by
    intro W
    have : ∫ V, ((1 - P) * ψ U) * (K W V * ψ V) ∂ν ≤ ∫ V, K U W * ψ V ^ 2 ∂ν := by
      refine integral_mono (integrable_cont ν (by have := cU W; fun_prop))
        (integrable_cont ν (by fun_prop)) fun V => ?_
      have := mul_le_mul_of_nonneg_right (h1 V W) (hψ0 V).le
      simp only []
      rw [hs W V]
      nlinarith [this]
    rw [integral_const_mul, integral_const_mul, he, ← hZ] at this
    linarith
  have i1 : Integrable (fun W => K U W * g W) ν :=
    integrable_cont ν (by have := cU U; fun_prop)
  have i2 : Integrable (fun W => g W * ψ W) ν := integrable_cont ν (by fun_prop)
  have i3 : Integrable (fun W => K U W * ψ W) ν :=
    integrable_cont ν (by have := cU U; fun_prop)
  have i4 : Integrable (fun W => ψ W ^ 2) ν := integrable_cont ν (by fun_prop)
  have e1 : Z * ∫ W, K U W * g W ∂ν =
      ∫ W, (Z * K U W - (1 - P) * Λ * ψ U * ψ W) * g W ∂ν := by
    have : ∀ W, (Z * K U W - (1 - P) * Λ * ψ U * ψ W) * g W =
        Z * (K U W * g W) - ((1 - P) * Λ * ψ U) * (g W * ψ W) := fun W => by ring
    simp only [this]
    rw [integral_sub (i1.const_mul _) (i2.const_mul _), integral_const_mul, integral_const_mul, ho]
    ring
  have e2 : ∫ W, (Z * K U W - (1 - P) * Λ * ψ U * ψ W) * (G * ψ W) ∂ν = Z * (Λ * P * G * ψ U) := by
    have : ∀ W, (Z * K U W - (1 - P) * Λ * ψ U * ψ W) * (G * ψ W) =
        (Z * G) * (K U W * ψ W) - ((1 - P) * Λ * ψ U * G) * (ψ W ^ 2) := fun W => by ring
    simp only [this]
    rw [integral_sub (i3.const_mul _) (i4.const_mul _), integral_const_mul, integral_const_mul, he,
      ← hZ]
    ring
  have h3 : |Z * ∫ W, K U W * g W ∂ν| ≤ Z * (Λ * P * G * ψ U) := by
    rw [e1, ← e2, ← Real.norm_eq_abs]
    refine norm_integral_le_of_norm_le
      (integrable_cont ν (by have := cU U; fun_prop)) (Eventually.of_forall fun W => ?_)
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (sub_nonneg.2 (h2 W))]
    exact mul_le_mul_of_nonneg_left (hG W) (sub_nonneg.2 (h2 W))
  rw [abs_mul, abs_of_pos hZ0] at h3
  exact le_of_mul_le_mul_left h3 hZ0

theorem iter_eigen {T : Y → Y → ℝ} (hT : Continuous (Function.uncurry T)) {ψ : Y → ℝ}
    (hψ : Continuous ψ) {lam : ℝ} (he : ∀ U, ∫ W, T U W * ψ W ∂ν = lam * ψ U) (n : ℕ) (U : Y) :
    ∫ W, iter ν T n U W * ψ W ∂ν = lam ^ (n + 1) * ψ U := by
  induction n with
  | zero => rw [zero_add, pow_one]; exact he U
  | succ n ih =>
    have := comp_apply ν (iter_cont ν hT n) hT (integrable_cont ν hψ) U
    simp only [he] at this
    change ∫ V, (∫ W, iter ν T n U W * T W V ∂ν) * ψ V ∂ν = _
    rw [← this]
    have e : ∀ W, iter ν T n U W * (lam * ψ W) = lam * (iter ν T n U W * ψ W) := fun W => by ring
    simp only [e]
    rw [integral_const_mul, ih]; ring

/-- The functions `Tⁿ f`. -/
def orbit (T : Y → Y → ℝ) (f : Y → ℝ) : ℕ → Y → ℝ
  | 0 => f
  | n + 1 => fun U => ∫ W, T U W * orbit T f n W ∂ν

theorem orbit_iter {T : Y → Y → ℝ} (hT : Continuous (Function.uncurry T)) {f : Y → ℝ}
    (hf : Integrable f ν) (n : ℕ) (U : Y) :
    orbit ν T f (n + 2) U = ∫ W, iter ν T n U W * orbit ν T f 1 W ∂ν := by
  have h1 : Integrable (orbit ν T f 1) ν := integrable_cont ν (apply_cont ν hT hf)
  induction n generalizing U with
  | zero => rfl
  | succ n ih =>
    have e : orbit ν T f (n + 1 + 2) U = ∫ W, T U W * orbit ν T f (n + 2) W ∂ν := rfl
    rw [e]
    simp only [ih]
    rw [comp_apply ν hT (iter_cont ν hT n) h1 U]
    refine integral_congr_ae (Eventually.of_forall fun V => ?_)
    have := iter_add ν hT 0 n U V
    rw [zero_add] at this
    change (∫ W, T U W * iter ν T n W V ∂ν) * _ = _
    simp only [this]; rfl

/-- The exchange inequality gives the gap `log 2 / D`, with a constant `C` that does not
enter the result. -/
theorem hasGap_of_crossRatio [Nonempty Y] [NeZero ν] (T : Y → Y → ℝ)
    (hT : Continuous (Function.uncurry T)) (hp : ∀ U V, 0 < T U V) (hs : ∀ U V, T U V = T V U)
    (D : ℕ) (hD : 1 ≤ D) (C : ℝ) (hC : 0 ≤ C) (hX : CrossRatio ν T D C) :
    HasGap ν T (Real.log 2 / D) := by
  obtain ⟨ψ, lam, hl, hψ, hψ0, he⟩ := exists_eigenfunction ν hT hp hD hC hX
  refine ⟨ψ, lam, hl, hψ, hψ0, he, fun f hf ho => ?_⟩
  have hfi : Integrable f ν := hf.integrable one_le_two
  set A := orbit ν T f with hA
  have hA1 : ∀ n, Continuous (A (n + 1)) ∧ MemLp (A n) 2 ν := by
    intro n
    induction n with
    | zero => exact ⟨apply_cont ν hT hfi, hf⟩
    | succ n ih =>
      exact ⟨apply_cont ν hT (integrable_cont ν ih.1), memLp_cont ν ih.1⟩
  have hAi : ∀ n, Integrable (A n) ν := fun n => (hA1 n).2.integrable one_le_two
  set a : ℕ → ℝ := fun n => ∫ U, A n U ^ 2 ∂ν with ha
  have ha0 : ∀ n, 0 ≤ a n := fun n => integral_nonneg fun U => sq_nonneg _
  have hconv : ∀ n, a (n + 1) ^ 2 ≤ a n * a (n + 2) := by
    intro n
    have : a (n + 1) = ∫ U, A n U * A (n + 2) U ∂ν := by
      have := symm_apply ν hT hs (hAi n) (hAi (n + 1))
      simp only [ha, pow_two]
      exact this
    rw [this]
    exact cs ν (hA1 n).2 (hA1 (n + 2)).2
  change a 1 ≤ (lam * Real.exp (-(Real.log 2 / D))) ^ 2 * a 0
  have hDr : (0 : ℝ) < D := by exact_mod_cast hD
  rcases (ha0 1).eq_or_lt with h10 | h10
  · rw [← h10]; exact mul_nonneg (sq_nonneg _) (ha0 0)
  have h00 : 0 < a 0 := by
    refine (ha0 0).lt_of_ne fun h => ?_
    have := hconv 0
    rw [← h] at this
    nlinarith [pow_pos h10 2]
  -- the first iterate is orthogonal to `ψ` and bounded by a multiple of `ψ`
  have ho1 : ∫ U, A 1 U * ψ U ∂ν = 0 := by
    have := symm_apply ν hT hs hfi (integrable_cont ν hψ)
    refine Eq.trans this ?_
    have e : ∀ W, f W * (lam * ψ W) = lam * (f W * ψ W) := fun W => by ring
    simp only [he, e]
    rw [integral_const_mul, ho, mul_zero]
  obtain ⟨G, hG⟩ : ∃ G, ∀ U, |A 1 U| ≤ G * ψ U := by
    obtain ⟨G, hG⟩ := isCompact_univ.exists_bound_of_continuousOn
      ((hA1 0).1.div hψ fun U => (hψ0 U).ne').continuousOn
    refine ⟨G, fun U => ?_⟩
    have := hG U (Set.mem_univ _)
    rwa [Pi.div_apply, Real.norm_eq_abs, abs_div, abs_of_pos (hψ0 U), div_le_iff₀ (hψ0 U)] at this
  set Z : ℝ := ∫ U, ψ U ^ 2 ∂ν with hZ
  have hbd : ∀ N, 1 ≤ N → a (N * D + 1) ≤ (lam ^ (N * D) * (C * (1 / 2) ^ N) * G) ^ 2 * Z := by
    intro N hN
    have hND : 1 ≤ N * D := Nat.mul_pos hN hD
    rw [hZ, ← integral_const_mul]
    refine integral_mono (hA1 _).2.integrable_sq (integrable_cont ν (by fun_prop)) fun U => ?_
    have h1 := contraction ν (iter_cont ν hT (N * D - 1)) (iter_symm ν hT hs (N * D - 1))
      (pow_pos hl (N * D - 1 + 1)) (hX N hN) hψ hψ0 (iter_eigen ν hT hψ he (N * D - 1)) (hA1 0).1 hG
      ho1 U
    rw [← orbit_iter ν hT hfi] at h1
    have e1 : N * D - 1 + 2 = N * D + 1 := by omega
    have e2 : N * D - 1 + 1 = N * D := by omega
    rw [e1, e2] at h1
    simp only []
    rw [← mul_pow, ← sq_abs (A _ U)]
    exact pow_le_pow_left₀ (abs_nonneg _) h1 2
  have hmain : a 1 ^ D ≤ ((lam ^ 2) ^ D / 4) * a 0 ^ D := by
    refine le_of_pow_le_const (K := (C * G) ^ 2 * Z / a 1) (by positivity) fun N hN => ?_
    rw [div_mul_eq_mul_div, le_div_iff₀ h10, ← pow_mul, ← pow_succ, mul_comm D N]
    have h1 := logconvex_pow h00 h10 ha0 hconv (N * D)
    refine h1.trans ((mul_le_mul_of_nonneg_left (hbd N hN) (pow_nonneg h00.le _)).trans_eq ?_)
    have e4 : ((1 : ℝ) / 2) ^ N * (1 / 2) ^ N = 1 / 4 ^ N := by
      rw [← mul_pow, ← one_div_pow]; norm_num
    have e5 : (((lam ^ 2) ^ D / 4) * a 0 ^ D) ^ N =
        (lam ^ (N * D) * lam ^ (N * D)) * a 0 ^ (N * D) * (1 / 4 ^ N) := by
      rw [mul_pow, div_pow, ← pow_mul, ← pow_mul, ← pow_mul, ← pow_add, mul_comm D N]
      rw [show N * D + N * D = 2 * (N * D) by ring]
      ring
    rw [mul_comm N D] at *
    rw [e5, ← e4]
    ring
  refine le_of_pow_le_pow_left₀ (by omega : D ≠ 0) (by positivity) (hmain.trans_eq ?_)
  have hexp : Real.exp (-(Real.log 2 / D)) ^ D = 1 / 2 := by
    rw [← Real.exp_nat_mul, show (D : ℝ) * -(Real.log 2 / D) = -Real.log 2 by field_simp,
      Real.exp_neg, Real.exp_log (by norm_num)]
    norm_num
  rw [mul_pow, mul_pow, mul_pow, ← pow_mul (Real.exp _), mul_comm 2 D, pow_mul (Real.exp _), hexp]
  ring

end
end WeakSpatial
