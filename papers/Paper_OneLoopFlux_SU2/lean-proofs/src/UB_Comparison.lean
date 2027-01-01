import UB_Two

/-!
Scalar calculus for Lemmas one (d) and two. The assumptions are
convexity, the total current sum rule, continuity, and the first
integral of m'' = -2c for each boundary condition separately.
-/

noncomputable section

open scoped Interval

namespace OneLoop

theorem half_mass (n : ℕ) (t : ℝ) (hc : Continuous (cD n t))
    (hk : (∫ u in (0 : ℝ)..t, cD n t u) = k n t) :
    (∫ u in (0 : ℝ)..t / 2, cD n t u) = k n t / 2 := by
  have he : (∫ u in (0 : ℝ)..t / 2, cD n t u) = ∫ u in t / 2..t, cD n t u := by
    have hs : (fun u => cD n t (t - u)) = cD n t := funext (cD_sym n t)
    have h : (∫ u in (0 : ℝ)..t / 2, cD n t (t - u)) = ∫ u in t / 2..t, cD n t u := by
      rw [intervalIntegral.integral_comp_sub_left (cD n t) t, sub_zero, show t - t / 2 = t / 2 by ring]
    rw [hs] at h
    exact h
  have hadd := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
    (hc.intervalIntegrable 0 (t / 2)) (hc.intervalIntegrable (t / 2) t)
  linarith

theorem cD_antitone (n : ℕ) (t : ℝ) (h : ConvexOn ℝ (Set.Icc 0 t) (cD n t)) :
    AntitoneOn (cD n t) (Set.Icc 0 (t / 2)) := by
  intro x hx y hy hxy
  rcases hxy.eq_or_lt with he | hlt
  · subst y
    exact le_rfl
  have ht : 0 < t - 2 * x := by linarith [hy.2]
  let b := (y - x) / (t - 2 * x)
  have hb : 0 ≤ b := div_nonneg (sub_nonneg.mpr hlt.le) ht.le
  have ha : 0 ≤ 1 - b := sub_nonneg.mpr ((div_le_iff₀ ht).mpr (by linarith [hy.2]))
  have h₁ : x ∈ Set.Icc 0 t := ⟨hx.1, by linarith [hx.1, hx.2]⟩
  have h₂ : t - x ∈ Set.Icc 0 t := ⟨by linarith [h₁.2], by linarith [hx.1]⟩
  have hc := h.2 h₁ h₂ ha hb (by ring)
  have hb' : b * (t - 2 * x) = y - x := div_mul_cancel₀ _ ht.ne'
  simp only [smul_eq_mul, cD_sym] at hc
  rw [show (1 - b) * x + b * (t - x) = y by linarith] at hc
  linarith

theorem one_d (n : ℕ) (hn : 1 ≤ n) {t : ℝ} (ht : 0 ≤ t) (hb : OneB n t)
    (hc : Continuous (cD n t)) (hv : ConvexOn ℝ (Set.Icc 0 t) (cD n t))
    (hk : (∫ u in (0 : ℝ)..t, cD n t u) = k n t) : OneD n t := by
  refine ⟨fun u _ => cD_sym n t u, hv, hk, ?_⟩
  intro u hu
  have hcmp := intervalIntegral.integral_mono_on hu.1
    (show IntervalIntegrable (fun _ => cD n t u) MeasureTheory.volume 0 u from intervalIntegrable_const) (hc.intervalIntegrable 0 u)
    (fun s hs => cD_antitone n t hv ⟨hs.1, hs.2.trans hu.2⟩ hu hs.2)
  rw [intervalIntegral.integral_const, sub_zero, smul_eq_mul] at hcmp
  have hn' : 0 ≤ ∫ s in u..t / 2, cD n t s := by
    refine intervalIntegral.integral_nonneg hu.2 (fun s hs => ?_)
    exact c_nn n hn (hu.1.trans hs.1) (by linarith [hs.2] : 0 ≤ t - s)
  have had := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
    (hc.intervalIntegrable 0 u) (hc.intervalIntegrable u (t / 2))
  rw [half_mass n t hc hk] at had
  exact ⟨by linarith, by linarith [hb.2.2.1, hb.2.2.2 u ⟨hu.1, by linarith [hu.2]⟩]⟩

/-- Observable consequences of (mc) for one prescribed kernel.
The derivative at the midpoint vanishes by reflection. -/
def Motion (m c : ℝ → ℝ) (t : ℝ) : Prop :=
  m 0 = 0 ∧ (∀ u ∈ Set.Icc 0 t, m (t - u) = m u) ∧
  ∀ u ∈ Set.Icc 0 t, HasDerivAt m (2 * ∫ s in u..t / 2, c s) u

/-- A monotonicity argument for a primitive with a pointwise derivative. -/
private theorem primitive_mono {F F' : ℝ → ℝ} {a b : ℝ}
    (h : ∀ u ∈ Set.Icc a b, HasDerivAt F (F' u) u)
    (hp : ∀ u ∈ Set.Icc a b, 0 ≤ F' u) :
    MonotoneOn F (Set.Icc a b) := by
  refine monotoneOn_of_hasDerivWithinAt_nonneg (f' := F') (convex_Icc a b) ?_ ?_ ?_
  · exact fun u hu => (h u hu).continuousAt.continuousWithinAt
  · exact fun u hu => (h u (interior_subset hu)).hasDerivWithinAt
  · exact fun u hu => hp u (interior_subset hu)

theorem motion_max {m c : ℝ → ℝ} {t : ℝ} (ht : 0 ≤ t) (hm : Motion m c t)
    (hc : ∀ s ∈ Set.Icc 0 t, 0 ≤ c s) {u : ℝ} (hu : u ∈ Set.Icc 0 t) :
    m u ≤ m (t / 2) := by
  have hf : MonotoneOn m (Set.Icc 0 (t / 2)) := by
    refine primitive_mono (F' := fun x => 2 * ∫ s in x..t / 2, c s)
      (fun x hx => hm.2.2 x ⟨hx.1, by linarith [hx.2]⟩) ?_
    intro x hx
    refine mul_nonneg (by norm_num) (intervalIntegral.integral_nonneg hx.2 ?_)
    exact fun s hs => hc s ⟨hx.1.trans hs.1, by linarith [hs.2]⟩
  have hh : t / 2 ∈ Set.Icc 0 (t / 2) := ⟨by linarith, le_rfl⟩
  rcases le_total u (t / 2) with h | h
  · exact hf ⟨hu.1, h⟩ hh h
  · rw [← hm.2.1 u hu]
    exact hf ⟨sub_nonneg.mpr hu.2, by linarith⟩ hh (by linarith)

/-- Integrate the difference of the two second derivatives once.
The source is d/du (g(u) - g(t-u)). -/
theorem motion_difference (m : ℕ) {t u : ℝ} (ht : 0 ≤ t) (hu : u ∈ Set.Icc 0 t)
    (ho : KernelODE m) (hd : Continuous (cD (m + 1) t)) (hn : Continuous (cN (m + 1) t)) :
    2 * (∫ s in u..t / 2, cN (m + 1) t s) - 2 * (∫ s in u..t / 2, cD (m + 1) t s) =
      (gLine (m + 1) t (t - u) - gLine (m + 1) t u) / 2 := by
  let g' := gLine (m + 1) t
  have h : ∀ s ∈ Set.uIcc u (t / 2), HasDerivAt (fun x => g' x - g' (t - x))
      (4 * (cN (m + 1) t s - cD (m + 1) t s)) s := by
    intro s hs
    have hi : s ∈ Set.Icc 0 t := by
      rcases le_total u (t / 2) with hle | hge
      · rw [Set.uIcc_of_le hle] at hs
        exact ⟨hu.1.trans hs.1, by linarith [hs.2]⟩
      · rw [Set.uIcc_of_ge hge] at hs
        exact ⟨by linarith [hs.1], hs.2.trans hu.2⟩
    have hi' : t - s ∈ Set.Icc 0 t := ⟨sub_nonneg.mpr hi.2, sub_le_self _ hi.1⟩
    have dg := (gLine_deriv (m + 1) ho hi).sub
      ((gLine_deriv (m + 1) ho hi').comp s ((hasDerivAt_id' s).const_sub t))
    convert! dg using 1 <;> try rfl
    rw [two_corr m hi]
    ring
  have he := intervalIntegral.integral_eq_sub_of_hasDerivAt h
    (((hn.sub hd).intervalIntegrable u (t / 2)).const_mul 4)
  rw [intervalIntegral.integral_const_mul,
    intervalIntegral.integral_sub (hn.intervalIntegrable _ _) (hd.intervalIntegrable _ _),
    show t - t / 2 = t / 2 by ring] at he
  unfold g' at he
  linarith

theorem two_identity (m : ℕ) {t u : ℝ} (ht : 0 ≤ t) (hu : u ∈ Set.Icc 0 t)
    (ho : KernelODE m) (hd : Continuous (cD (m + 1) t)) (hn : Continuous (cN (m + 1) t))
    (hg : Continuous (gLine (m + 1) t))
    (hD : Motion (mD (m + 1) t) (cD (m + 1) t) t)
    (hN : Motion (mN (m + 1) t) (cN (m + 1) t) t) :
    mN (m + 1) t u = mD (m + 1) t u +
      (G (m + 1) t - gamma (m + 1) t u - gamma (m + 1) t (t - u)) / 2 := by
  let φ := gLine (m + 1) t
  have hh : ∀ x ∈ Set.uIcc 0 u, HasDerivAt (fun s => mN (m + 1) t s - mD (m + 1) t s)
      ((1/2 : ℝ) * (φ (t - x) - φ x)) x := by
    intro x hx
    rw [Set.uIcc_of_le hu.1] at hx
    have hi : x ∈ Set.Icc 0 t := ⟨hx.1, hx.2.trans hu.2⟩
    have he := (hN.2.2 x hi).sub (hD.2.2 x hi)
    rw [motion_difference m ht hi ho hd hn] at he
    simpa only [φ, div_eq_mul_inv, one_mul, mul_comm] using! he
  have hc : Continuous (fun x => φ (t - x)) := hg.comp (continuous_const.sub continuous_id)
  have he := intervalIntegral.integral_eq_sub_of_hasDerivAt hh
    (((hc.sub hg).intervalIntegrable 0 u).const_mul (1/2 : ℝ))
  rw [intervalIntegral.integral_const_mul,
      intervalIntegral.integral_sub (hc.intervalIntegrable _ _) (hg.intervalIntegrable _ _),
      intervalIntegral.integral_comp_sub_left φ t, sub_zero, hN.1, hD.1] at he
  have ha := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
    (hg.intervalIntegrable 0 (t - u)) (hg.intervalIntegrable (t - u) t)
  unfold G gamma
  unfold φ at he
  linarith

theorem two (m : ℕ) {t : ℝ} (ht : 0 ≤ t) (ho : KernelODE m)
    (hd : Continuous (cD (m + 1) t)) (hn : Continuous (cN (m + 1) t))
    (hg : Continuous (gLine (m + 1) t))
    (hD : Motion (mD (m + 1) t) (cD (m + 1) t) t)
    (hN : Motion (mN (m + 1) t) (cN (m + 1) t) t)
    (hb : OneB (m + 1) t) (hk : (∫ u in (0 : ℝ)..t, cD (m + 1) t u) = k (m + 1) t) :
    Two (m + 1) t := by
  have he := fun u (hu : u ∈ Set.Icc 0 t) => two_identity m ht hu ho hd hn hg hD hN
  have hh : t / 2 ∈ Set.Icc 0 t := ⟨by linarith, by linarith⟩
  have hcD (x : ℝ) (hx : x ∈ Set.Icc 0 t) : 0 ≤ cD (m + 1) t x :=
    c_nn _ (by omega) hx.1 (sub_nonneg.mpr hx.2)
  have hcN (x : ℝ) (hx : x ∈ Set.Icc 0 t) : 0 ≤ cN (m + 1) t x := by
    rw [two_corr m hx]
    have hy : t - x ∈ Set.Icc 0 t := ⟨sub_nonneg.mpr hx.2, sub_le_self _ hx.1⟩
    exact add_nonneg (hcD x hx) (div_nonneg (add_nonneg
      (boundary_nn _ _ _ hx) (boundary_nn _ _ _ hy)) (by norm_num))
  have hi : MonotoneOn (fun x => gamma (m + 1) t x - 2 * mD (m + 1) t x)
      (Set.Icc 0 (t / 2)) := by
    refine primitive_mono (F' := fun x => gLine (m + 1) t x -
      2 * (2 * ∫ v in x..t / 2, cD (m + 1) t v)) ?_ ?_
    · intro x hx
      have hp : HasDerivAt (gamma (m + 1) t) (gLine (m + 1) t x) x :=
        intervalIntegral.integral_hasDerivAt_right (hg.intervalIntegrable _ _)
          hg.stronglyMeasurable.stronglyMeasurableAtFilter hg.continuousAt
      exact hp.sub ((hD.2.2 x ⟨hx.1, hx.2.trans hh.2⟩).const_mul 2)
    · intro x hx
      have hsum := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
        (hd.intervalIntegrable 0 x) (hd.intervalIntegrable x (t / 2))
      rw [half_mass _ _ hd hk] at hsum
      have h0 : 0 ≤ ∫ v in (0 : ℝ)..x, cD (m + 1) t v :=
        intervalIntegral.integral_nonneg hx.1 (fun v hv => hcD v ⟨hv.1, hv.2.trans (hx.2.trans hh.2)⟩)
      linarith [hb.2.2.1, hb.2.2.2 x ⟨hx.1, hx.2.trans hh.2⟩]
  have hmid := hi ⟨le_rfl, hh.1⟩ ⟨hh.1, le_rfl⟩ hh.1
  have hzero : gamma (m + 1) t 0 = 0 := by simp [gamma]
  dsimp only at hmid
  rw [hzero, hD.1] at hmid
  have hm := he (t / 2) hh
  rw [show t - t / 2 = t / 2 by ring] at hm
  have hadd : gamma (m + 1) t (t / 2) + (∫ v in t / 2..t, gLine (m + 1) t v) =
      G (m + 1) t := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
    (hg.intervalIntegrable 0 (t / 2)) (hg.intervalIntegrable (t / 2) t)
  refine ⟨he, ?_, ?_⟩
  · intro u hu
    exact (motion_max ht hN hcN hu).trans (by linarith)
  · have hpos : 0 ≤ gamma (m + 1) t (t / 2) :=
      intervalIntegral.integral_nonneg hh.1 (fun v hv =>
        g_nn _ hv.1 (sub_nonneg.mpr (hv.2.trans hh.2)))
    linarith

#print axioms one_d
#print axioms two

end OneLoop
