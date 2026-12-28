import WeakSpatialGap.Iterates

/-!
# Gap, file 2: the positive eigenfunction, from the exchange inequality alone
-/

set_option linter.unusedSectionVars false

open MeasureTheory Filter Topology
open scoped BigOperators

noncomputable section
namespace WeakSpatial

universe u

section
variable {Y : Type u} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y] [SecondCountableTopology Y]
  [MeasurableSpace Y] [BorelSpace Y] (ν : Measure Y) [IsFiniteMeasure ν]

/-- The exchange inequality integrated against two nonnegative continuous functions of the end
points. -/
theorem cross_int {K : Y → Y → ℝ} (hK : Continuous (Function.uncurry K)) {p : ℝ}
    (h : ∀ U V U' V' : Y, p * (K U U' * K V V') ≤ K U V' * K V U') {a a' : Y → ℝ}
    (ha : Continuous a) (ha' : Continuous a') (ha0 : ∀ y, 0 ≤ a y) (ha0' : ∀ y, 0 ≤ a' y)
    (U V : Y) :
    p * ((∫ W, K U W * a W ∂ν) * ∫ W, K V W * a' W ∂ν) ≤
      (∫ W, K U W * a' W ∂ν) * ∫ W, K V W * a W ∂ν := by
  have h1 : ∀ W', p * ((∫ W, K U W * a W ∂ν) * K V W') ≤ K U W' * ∫ W, K V W * a W ∂ν := by
    intro W'
    have : ∫ W, (p * K V W') * (K U W * a W) ∂ν ≤ ∫ W, K U W' * (K V W * a W) ∂ν := by
      refine integral_mono (integrable_cont ν (by have := cont_right hK U; fun_prop))
        (integrable_cont ν (by have := cont_right hK V; fun_prop)) fun W => ?_
      have := mul_le_mul_of_nonneg_right (h U V W W') (ha0 W)
      simp only []
      nlinarith [this]
    rw [integral_const_mul, integral_const_mul] at this
    linarith
  have h2 : ∫ W', (p * (∫ W, K U W * a W ∂ν)) * (K V W' * a' W') ∂ν ≤
      ∫ W', (∫ W, K V W * a W ∂ν) * (K U W' * a' W') ∂ν := by
    refine integral_mono (integrable_cont ν (by have := cont_right hK V; fun_prop))
      (integrable_cont ν (by have := cont_right hK U; fun_prop)) fun W' => ?_
    have := mul_le_mul_of_nonneg_right (h1 W') (ha0' W')
    simp only []
    nlinarith [this]
  rw [integral_const_mul, integral_const_mul] at h2
  linarith

/-- Two constants for a continuous positive kernel on a compact space. -/
theorem kernel_bounds [Nonempty Y] {T : Y → Y → ℝ} (hT : Continuous (Function.uncurry T))
    (hp : ∀ U V, 0 < T U V) : ∃ c M : ℝ, 0 < c ∧ 0 < M ∧ ∀ U V, c ≤ T U V ∧ T U V ≤ M := by
  obtain ⟨x, -, hx⟩ := isCompact_univ.exists_isMinOn Set.univ_nonempty hT.continuousOn
  obtain ⟨y, -, hy⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hT.continuousOn
  exact ⟨T x.1 x.2, T y.1 y.2, hp _ _, hp _ _, fun U V =>
    ⟨hx (Set.mem_univ (U, V)), hy (Set.mem_univ (U, V))⟩⟩

theorem half_pow_tendsto (C : ℝ) : Tendsto (fun N : ℕ => C * (1 / 2 : ℝ) ^ N) atTop (𝓝 0) := by
  have := (tendsto_pow_atTop_nhds_zero_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num)
    (by norm_num)).const_mul C
  simpa using this

/-- **The eigenfunction.** The exchange inequality gives a continuous, strictly positive
eigenfunction, as the uniform limit of `iter n U V₀ / iter n U₀ V₀`. -/
theorem exists_eigenfunction [Nonempty Y] [NeZero ν] {T : Y → Y → ℝ}
    (hT : Continuous (Function.uncurry T)) (hp : ∀ U V, 0 < T U V) {D : ℕ} (hD : 1 ≤ D) {C : ℝ}
    (hC : 0 ≤ C) (hX : CrossRatio ν T D C) :
    ∃ (ψ : Y → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ U, 0 < ψ U) ∧
      ∀ U, ∫ U', T U U' * ψ U' ∂ν = lam * ψ U := by
  obtain ⟨U₀⟩ := (inferInstance : Nonempty Y)
  obtain ⟨c, M, hc, hM, hcM⟩ := kernel_bounds hT hp
  have hI := iter_cont ν hT
  have hIp := iter_pos ν hT hp
  set B : ℝ := M / c with hB
  have hB0 : 0 < B := div_pos hM hc
  have hTB : ∀ U V W, T U W ≤ B * T V W := by
    intro U V W
    rw [hB, div_mul_eq_mul_div, le_div_iff₀ hc]
    nlinarith [(hcM U W).2, (hcM V W).1, (hcM V W).2, hp U W]
  have hIB : ∀ n U V W, iter ν T n U W ≤ B * iter ν T n V W := by
    intro n U V W
    cases n with
    | zero => exact hTB U V W
    | succ n =>
      have e : ∀ U, iter ν T (n + 1) U W = ∫ Z, T U Z * iter ν T n Z W ∂ν := by
        intro U
        have := iter_add ν hT 0 n U W
        rw [zero_add] at this
        exact this
      rw [e, e, ← integral_const_mul]
      have c1 := cont_left (hI n) W
      refine integral_mono
        (integrable_cont ν (by have := cont_right hT U; fun_prop))
        (integrable_cont ν (by have := cont_right hT V; fun_prop)) fun Z => ?_
      have := mul_le_mul_of_nonneg_right (hTB U V Z) (hIp n Z W).le
      simp only []
      linarith
  set R : ℕ → Y → ℝ := fun n U => iter ν T n U U₀ / iter ν T n U₀ U₀ with hR
  have hRc : ∀ n, Continuous (R n) := fun n => (cont_left (hI n) U₀).div_const _
  have hRB : ∀ n U, R n U ≤ B := fun n U => (div_le_iff₀ (hIp n _ _)).2 (hIB n U U₀ U₀)
  have hR1 : ∀ n U, 1 / B ≤ R n U := fun n U => by
    rw [hR, div_le_div_iff₀ hB0 (hIp n _ _), one_mul, mul_comm]
    exact hIB n U₀ U U₀
  have hR0 : ∀ n U, 0 < R n U := fun n U => div_pos (hIp n _ _) (hIp n _ _)
  -- the comparison of two times
  have hcmp : ∀ N, 1 ≤ N → ∀ n n', N * D ≤ n → N * D ≤ n' → ∀ U,
      (1 - C * (1 / 2) ^ N) * R n U ≤ R n' U := by
    intro N hN n n' hn hn' U
    have hND : 1 ≤ N * D := Nat.mul_pos hN hD
    obtain ⟨j, rfl⟩ : ∃ j, n = N * D - 1 + j + 1 := ⟨n - N * D, by omega⟩
    obtain ⟨j', rfl⟩ : ∃ j', n' = N * D - 1 + j' + 1 := ⟨n' - N * D, by omega⟩
    have h1 := cross_int ν (hI (N * D - 1)) (hX N hN) (cont_left (hI j) U₀)
      (cont_left (hI j') U₀) (fun y => (hIp j y U₀).le) (fun y => (hIp j' y U₀).le) U U₀
    simp only [← iter_add ν hT] at h1
    rw [hR]
    simp only []
    rw [← mul_div_assoc, div_le_div_iff₀ (hIp _ _ _) (hIp _ _ _)]
    linarith
  have hdist : ∀ N, 1 ≤ N → ∀ n n', N * D ≤ n → N * D ≤ n' → ∀ U,
      |R n U - R n' U| ≤ C * (1 / 2) ^ N * B := by
    intro N hN n n' hn hn' U
    have hP : 0 ≤ C * (1 / 2 : ℝ) ^ N := by positivity
    have h1 := hcmp N hN n n' hn hn' U
    have h2 := hcmp N hN n' n hn' hn U
    have h3 := mul_le_mul_of_nonneg_left (hRB n U) hP
    have h4 := mul_le_mul_of_nonneg_left (hRB n' U) hP
    rw [abs_le]; constructor <;> nlinarith
  have hcau : UniformCauchySeqOn R atTop Set.univ := by
    rw [Metric.uniformCauchySeqOn_iff]
    intro ε hε
    have := half_pow_tendsto (C * B)
    obtain ⟨N, hN⟩ := ((this.eventually (gt_mem_nhds hε)).and (eventually_ge_atTop 1)).exists
    refine ⟨N * D, fun m hm n hn U _ => ?_⟩
    rw [Real.dist_eq]
    refine (hdist N hN.2 m n hm hn U).trans_lt ?_
    have := hN.1
    linarith
  have hlim : ∀ U, ∃ l, Tendsto (fun n => R n U) atTop (𝓝 l) := fun U =>
    cauchySeq_tendsto_of_complete (hcau.cauchySeq (Set.mem_univ U))
  choose ψ hψ using hlim
  have hψc : Continuous ψ := by
    rw [← continuousOn_univ]
    exact (hcau.tendstoUniformlyOn_of_tendsto fun U _ => hψ U).continuousOn
      (Frequently.of_forall fun n => (hRc n).continuousOn)
  have hψ1 : ∀ U, 1 / B ≤ ψ U := fun U => ge_of_tendsto' (hψ U) fun n => hR1 n U
  have hψ0 : ∀ U, 0 < ψ U := fun U => (one_div_pos.2 hB0).trans_le (hψ1 U)
  have hTψ : ∀ U, Tendsto (fun n => ∫ W, T U W * R n W ∂ν) atTop (𝓝 (∫ W, T U W * ψ W ∂ν)) := by
    intro U
    refine tendsto_integral_of_dominated_convergence (fun _ => M * B) (fun n => ?_)
      (integrable_const _) (fun n => ?_) ?_
    · exact ((cont_right hT U).mul (hRc n)).aestronglyMeasurable
    · refine Eventually.of_forall fun W => ?_
      rw [Real.norm_eq_abs, abs_of_pos (mul_pos (hp U W) (hR0 n W))]
      exact mul_le_mul (hcM U W).2 (hRB n W) (hR0 n W).le hM.le
    · exact Eventually.of_forall fun W => (hψ W).const_mul _
  have hstep : ∀ n U, ∫ W, T U W * R n W ∂ν = (∫ W, T U₀ W * R n W ∂ν) * R (n + 1) U := by
    intro n U
    have e : ∀ U, ∫ W, T U W * R n W ∂ν = iter ν T (n + 1) U U₀ / iter ν T n U₀ U₀ := by
      intro U
      have := iter_add ν hT 0 n U U₀
      rw [zero_add] at this
      rw [this, ← integral_div]
      refine integral_congr_ae (Eventually.of_forall fun W => ?_)
      simp only [hR, iter]; ring
    rw [e, e, hR]
    have h1 := (hIp (n + 1) U₀ U₀).ne'
    have h2 := (hIp n U₀ U₀).ne'
    field_simp
  refine ⟨ψ, ∫ W, T U₀ W * ψ W ∂ν, ?_, hψc, hψ0, fun U => ?_⟩
  · exact integral_pos_of_cont ν ((cont_right hT U₀).mul hψc) fun W => mul_pos (hp U₀ W) (hψ0 W)
  · refine tendsto_nhds_unique (hTψ U) ?_
    simp only [hstep _ U]
    exact (hTψ U₀).mul ((hψ U).comp (tendsto_add_atTop_nat 1))

end
end WeakSpatial
