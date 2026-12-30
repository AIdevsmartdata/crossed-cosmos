import Mathlib

/-! # From monotonicity to zero (Theorem 10 of the article), as real analysis

`F n` is the free energy of the box of side `n` as a function of the boundary flux `A`, and
`J n = F n''(0)`. One fixed coupling. -/

open Filter Topology Set Asymptotics

namespace YM.Doux

/-- `J n = ∂_A² F_n (0)`. -/
noncomputable def J (F : ℕ → ℝ → ℝ) (n : ℕ) : ℝ := deriv (deriv (F n)) 0

/-- The data of the theorem, except the upper bound on the cost of a large flux. -/
structure Data (F : ℕ → ℝ → ℝ) (ε : ℝ → ℝ → ℝ) : Prop where
  even : ∀ n, 1 ≤ n → ∀ x, F n (-x) = F n x
  diff : ∀ n, 1 ≤ n → ∀ᶠ x in 𝓝 (0 : ℝ), DifferentiableAt ℝ (F n) x
  diff2 : ∀ n, 1 ≤ n → DifferentiableAt ℝ (deriv (F n)) 0
  mono : ∀ m n, 1 ≤ m → 1 ≤ n → J F (m * n) ≤ J F n
  /-- `ε_A δ → 0` as `δ → 0`, `δ ≥ 0`; this contains `ε_A 0 = 0`. -/
  eps : ∀ A, 1 ≤ A → Tendsto (ε A) (𝓝[Ici 0] 0) (𝓝 0)
  compare : ∀ A, 1 ≤ A → ∀ m n : ℕ, 1 ≤ m → 1 ≤ n → A ≤ (((m * n : ℕ) : ℝ)) ^ 2 →
    (m : ℝ) ^ 4 * (F n (A / (m : ℝ) ^ 2) - F n 0) - ε A (J F n - J F (m * n))
      ≤ F (m * n) A - F (m * n) 0

/-- Second order Taylor formula at a critical point of an even function. -/
lemma taylor_even {f : ℝ → ℝ} (ev : ∀ x, f (-x) = f x)
    (d : ∀ᶠ x in 𝓝 (0 : ℝ), DifferentiableAt ℝ f x) (d2 : DifferentiableAt ℝ (deriv f) 0) :
    (fun x => f x - f 0 - deriv (deriv f) 0 * x ^ 2 / 2) =o[𝓝 0] fun x => x ^ 2 := by
  set j := deriv (deriv f) 0 with hj
  have d0 : deriv f 0 = 0 := by
    have h := deriv_comp_neg f (0 : ℝ)
    rw [show (fun x => f (-x)) = f from funext ev, neg_zero] at h
    linarith
  have h1 : (fun x => deriv f x - j * x) =o[𝓝 0] fun x => x := by
    have h := hasDerivAt_iff_isLittleO_nhds_zero.1 d2.hasDerivAt
    simp only [zero_add, d0, sub_zero, smul_eq_mul, ← hj] at h
    exact h.congr_left fun x => by ring
  refine isLittleO_iff.2 fun c hc => ?_
  obtain ⟨r, hr, H⟩ := Metric.eventually_nhds_iff.1 ((isLittleO_iff.1 h1 hc).and d)
  refine Metric.eventually_nhds_iff.2 ⟨r, hr, fun x hx => ?_⟩
  set g := fun t => f t - j * t ^ 2 / 2 with hg
  have hb : ∀ t ∈ Metric.closedBall (0 : ℝ) |x|,
      HasDerivAt g (deriv f t - j * t) t ∧ ‖deriv f t - j * t‖ ≤ c * |x| := by
    intro t ht
    have tx : |t| ≤ |x| := by simpa [Real.norm_eq_abs] using ht
    have tr : dist t 0 < r := by
      rw [Real.dist_eq, sub_zero]
      exact tx.trans_lt (by simpa [Real.dist_eq] using hx)
    obtain ⟨b, dt⟩ := H tr
    refine ⟨?_, b.trans ?_⟩
    · have h := dt.hasDerivAt.sub ((((hasDerivAt_id t).pow 2).const_mul j).div_const 2)
      exact h.congr_deriv (by simp only [id_eq]; push_cast; ring)
    · rw [Real.norm_eq_abs]
      exact mul_le_mul_of_nonneg_left tx hc.le
  have mv := (convex_closedBall (0 : ℝ) |x|).norm_image_sub_le_of_norm_hasDerivWithin_le
    (f := g) (f' := fun t => deriv f t - j * t) (C := c * |x|)
    (fun t ht => (hb t ht).1.hasDerivWithinAt) (fun t ht => (hb t ht).2)
    (x := 0) (y := x) (by simp) (by simp [Real.norm_eq_abs])
  have e : g x - g 0 = f x - f 0 - j * x ^ 2 / 2 := by simp only [hg]; ring
  rw [e, sub_zero] at mv
  refine mv.trans_eq ?_
  rw [mul_assoc, Real.norm_eq_abs x, norm_pow, Real.norm_eq_abs, ← sq]

/-- `m⁴ (F(A/m²) - F 0) → A² F''(0)/2`. -/
lemma scaled_limit {f : ℝ → ℝ} (ev : ∀ x, f (-x) = f x)
    (d : ∀ᶠ x in 𝓝 (0 : ℝ), DifferentiableAt ℝ f x) (d2 : DifferentiableAt ℝ (deriv f) 0)
    {A : ℝ} (hA : A ≠ 0) :
    Tendsto (fun m : ℕ => (m : ℝ) ^ 4 * (f (A / (m : ℝ) ^ 2) - f 0)) atTop
      (𝓝 (A ^ 2 * deriv (deriv f) 0 / 2)) := by
  set j := deriv (deriv f) 0 with hj
  have h0 : Tendsto (fun m : ℕ => A / (m : ℝ) ^ 2) atTop (𝓝 0) :=
    ((tendsto_pow_atTop (two_ne_zero)).comp tendsto_natCast_atTop_atTop).const_div_atTop A
  have h := ((taylor_even ev d d2).comp_tendsto h0).tendsto_div_nhds_zero
  have h' := (h.const_mul (A ^ 2)).add_const (A ^ 2 * j / 2)
  rw [mul_zero, zero_add] at h'
  refine h'.congr' ?_
  filter_upwards [eventually_ge_atTop 1] with m hm
  have m0 : (m : ℝ) ≠ 0 := by positivity
  simp only [Function.comp_apply, ← hj]
  field_simp
  ring

/-- **Theorem 10, general form**: the cost of a flux `A` is at most `c A = o(A²)`. -/
theorem soft_theorem_general {F : ℕ → ℝ → ℝ} {ε : ℝ → ℝ → ℝ} (h : Data F ε) (c : ℝ → ℝ)
    (hc : Tendsto (fun A => c A / A ^ 2) atTop (𝓝 0))
    (upper : ∀ L : ℕ, 1 ≤ L → ∀ A : ℝ, 1 ≤ A → A ≤ (L : ℝ) ^ 2 → F L A - F L 0 ≤ c A) :
    ∀ η > 0, ∃ n : ℕ, 1 ≤ n ∧ J F n < η := by
  intro η hη
  by_contra hcon
  have low : ∀ n : ℕ, 1 ≤ n → η ≤ J F n := fun n hn => by
    by_contra hh
    exact hcon ⟨n, hn, not_le.1 hh⟩
  set S := J F '' Ici 1 with hS
  have ne : S.Nonempty := ⟨J F 1, 1, le_refl (1 : ℕ), rfl⟩
  have bdd : BddBelow S := ⟨η, by rintro x ⟨n, hn, rfl⟩; exact low n hn⟩
  -- a large flux
  obtain ⟨A, hA1, hAc⟩ : ∃ A : ℝ, 1 ≤ A ∧ c A / A ^ 2 < η / 4 :=
    ((eventually_ge_atTop (1 : ℝ)).and
      (hc.eventually (gt_mem_nhds (by positivity : (0 : ℝ) < η / 4)))).exists
  have A0 : 0 < A := by linarith
  have A2 : 0 < A ^ 2 := by positivity
  have hcA : c A < η / 4 * A ^ 2 := (div_lt_iff₀ A2).1 hAc
  -- a small stability error
  have hb : (0 : ℝ) < η / 8 * A ^ 2 := by positivity
  obtain ⟨δ, hδ, Hδ⟩ := Metric.mem_nhdsWithin_iff.1 ((h.eps A hA1).eventually (gt_mem_nhds hb))
  -- a side close to the infimum
  obtain ⟨x, ⟨n, hn, rfl⟩, hx⟩ := exists_lt_of_csInf_lt ne (lt_add_of_pos_right (sInf S) hδ)
  have lim := scaled_limit (h.even n hn) (h.diff n hn) (h.diff2 n hn) A0.ne'
  have ev : ∀ᶠ m : ℕ in atTop, (m : ℝ) ^ 4 * (F n (A / (m : ℝ) ^ 2) - F n 0)
      ≤ η / 4 * A ^ 2 + η / 8 * A ^ 2 := by
    have big : ∀ᶠ m : ℕ in atTop, A ≤ (m : ℝ) :=
      tendsto_natCast_atTop_atTop.eventually (eventually_ge_atTop A)
    filter_upwards [big, eventually_ge_atTop 1] with m hmA hm
    have n1 : (1 : ℝ) ≤ n := by exact_mod_cast hn
    have m1 : (1 : ℝ) ≤ m := by exact_mod_cast hm
    have side : A ≤ (((m * n : ℕ) : ℝ)) ^ 2 := by
      push_cast
      have : (m : ℝ) ≤ (m : ℝ) * n := le_mul_of_one_le_right (by positivity) n1
      have mn1 : (1 : ℝ) ≤ (m : ℝ) * n := m1.trans this
      exact (hmA.trans this).trans (le_self_pow₀ mn1 two_ne_zero)
    have mn : 1 ≤ m * n := Nat.mul_pos hm hn
    have d0 : 0 ≤ J F n - J F (m * n) := sub_nonneg.2 (h.mono m n hm hn)
    have d1 : J F n - J F (m * n) < δ := by
      have : sInf S ≤ J F (m * n) := csInf_le bdd ⟨m * n, mn, rfl⟩
      linarith
    have he : ε A (J F n - J F (m * n)) < η / 8 * A ^ 2 := by
      refine Hδ ⟨?_, d0⟩
      rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_nonneg d0]
      exact d1
    have h1 := h.compare A hA1 m n hm hn side
    have h2 := upper (m * n) mn A hA1 side
    linarith
  have le := le_of_tendsto lim ev
  have : η * A ^ 2 ≤ A ^ 2 * J F n := by
    rw [mul_comm η]
    exact mul_le_mul_of_nonneg_left (low n hn) A2.le
  unfold J at this
  nlinarith

/-- **Theorem 10** with the classical cost `K A^{3/2}` of the unwinding lemma. -/
theorem soft_theorem {F : ℕ → ℝ → ℝ} {ε : ℝ → ℝ → ℝ} (h : Data F ε) (K : ℝ)
    (upper : ∀ L : ℕ, 1 ≤ L → ∀ A : ℝ, 1 ≤ A → A ≤ (L : ℝ) ^ 2 →
      F L A - F L 0 ≤ K * A ^ (3 / 2 : ℝ)) :
    ∀ η > 0, ∃ n : ℕ, 1 ≤ n ∧ J F n < η := by
  refine soft_theorem_general h (fun A => K * A ^ (3 / 2 : ℝ)) ?_ upper
  have t := (tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 1 / 2)).const_mul K
  rw [mul_zero] at t
  refine t.congr' ?_
  filter_upwards [eventually_gt_atTop (0 : ℝ)] with A hA
  rw [mul_div_assoc, ← Real.rpow_natCast A 2, ← Real.rpow_sub hA]
  norm_num

/-- If `J ≥ 0` the infimum is `0`. -/
theorem inf_eq_zero {F : ℕ → ℝ → ℝ} (small : ∀ η > 0, ∃ n : ℕ, 1 ≤ n ∧ J F n < η)
    (nonneg : ∀ n, 1 ≤ n → 0 ≤ J F n) : sInf (J F '' Ici 1) = 0 := by
  have bdd : BddBelow (J F '' Ici 1) := ⟨0, by rintro x ⟨n, hn, rfl⟩; exact nonneg n hn⟩
  have ne : (J F '' Ici 1).Nonempty := ⟨J F 1, 1, le_refl (1 : ℕ), rfl⟩
  refine le_antisymm (le_of_forall_pos_lt_add fun η hη => ?_)
    (le_csInf ne (by rintro x ⟨n, hn, rfl⟩; exact nonneg n hn))
  obtain ⟨n, hn, hlt⟩ := small η hη
  rw [zero_add]
  exact (csInf_le bdd ⟨n, hn, rfl⟩).trans_lt hlt

/-- `J (s k) → 0` along every divisibility chain that absorbs all integers. -/
theorem tendsto_along_chain {F : ℕ → ℝ → ℝ} {ε : ℝ → ℝ → ℝ} (h : Data F ε)
    (small : ∀ η > 0, ∃ n : ℕ, 1 ≤ n ∧ J F n < η) (nonneg : ∀ n, 1 ≤ n → 0 ≤ J F n)
    (s : ℕ → ℕ) (pos : ∀ k, 1 ≤ s k) (chain : ∀ k, s k ∣ s (k + 1))
    (absorb : ∀ n, 1 ≤ n → ∃ k, n ∣ s k) :
    Tendsto (fun k => J F (s k)) atTop (𝓝 0) := by
  refine Metric.tendsto_atTop.2 fun η hη => ?_
  obtain ⟨n, hn, hlt⟩ := small η hη
  obtain ⟨k0, hk0⟩ := absorb n hn
  refine ⟨k0, fun k hk => ?_⟩
  have mono : ∀ j, k0 ≤ j → s k0 ∣ s j := by
    intro j hj
    induction j, hj using Nat.le_induction with
    | base => exact dvd_rfl
    | succ j _ ih => exact ih.trans (chain j)
  obtain ⟨m, hm⟩ := hk0.trans (mono k hk)
  have m1 : 1 ≤ m := by
    rcases Nat.eq_zero_or_pos m with h0 | h0
    · have := pos k; rw [hm, h0, mul_zero] at this; omega
    · exact h0
  have le : J F (s k) ≤ J F n := by
    rw [hm, mul_comm]; exact h.mono m n m1 hn
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (nonneg _ (pos k))]
  exact le.trans_lt hlt

#print axioms soft_theorem_general
#print axioms soft_theorem
#print axioms inf_eq_zero
#print axioms tendsto_along_chain

end YM.Doux
