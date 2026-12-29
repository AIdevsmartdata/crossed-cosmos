import YM.Copies.Uniforme

/-!
# NEW FILE. Sector probabilities have a limit when the cutoff is removed

`Settles H` : at every fixed level and period, the normalized integrals of bounded measurable functions against the
effective densities converge when the number of levels grows. This is a property of the histories built by analytic
shooting in the public files (`UVExtension.Hearth.arrival`); see `Copies/Limite.lean`.
From it and `sectors_uniform`, the Wilson probability of every set of sectors converges, at every fixed period.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology Classical

variable {G : Gauge}

def Settles (H : History G) : Prop := ∀ (n m : ℕ) (F : Config G (H.S.side m n) → ℂ), Envelope F →
  ∃ z : ℂ, Tendsto (fun N => (∫ U, ((H.rep N n m).eval U : ℂ) * F U ∂prior G (H.S.side m n)) /
    (partition G (H.S.side N n) (H.β N n N) : ℂ)) atTop (𝓝 z)

lemma mass_settles {H : History G} (hS : Settles H) (n m : ℕ) {A : Set (Config G (H.S.side m n))} (hA : MeasurableSet A) :
    CauchySeq fun N => (∫ U in A, (H.rep N n m).eval U ∂prior G (H.S.side m n)) / partition G (H.S.side N n) (H.β N n N) := by
  have hE : Envelope (A.indicator (1 : Config G (H.S.side m n) → ℂ)) :=
    ⟨measurable_const.indicator hA, 1, fun U => by unfold indicator; split <;> simp⟩
  obtain ⟨z,hz⟩ := hS n m _ hE
  have he (N : ℕ) : (∫ U, ((H.rep N n m).eval U : ℂ) * A.indicator (1 : Config G (H.S.side m n) → ℂ) U ∂prior G (H.S.side m n)) /
      (partition G (H.S.side N n) (H.β N n N) : ℂ) =
      (((∫ U in A, (H.rep N n m).eval U ∂prior G (H.S.side m n)) / partition G (H.S.side N n) (H.β N n N) : ℝ) : ℂ) := by
    have h1 (U : Config G (H.S.side m n)) : ((H.rep N n m).eval U : ℂ) * A.indicator (1 : Config G (H.S.side m n) → ℂ) U =
        ((A.indicator (H.rep N n m).eval U : ℝ) : ℂ) := by
      by_cases hU : U ∈ A
      · rw [indicator_of_mem hU, indicator_of_mem hU]; simp
      · rw [indicator_of_notMem hU, indicator_of_notMem hU]; simp
    simp_rw [h1]
    rw [integral_complex_ofReal, integral_indicator hA]; push_cast; rfl
  simp_rw [he] at hz
  have hr := (Complex.continuous_re.tendsto z).comp hz
  exact Tendsto.cauchySeq (x := z.re) (by simpa [Function.comp_def] using hr)

variable {Q : Type*} [Group Q] {π : G.El →* Q} {F : Set G.El}

/-- **The sector probabilities converge.** -/
theorem sector_limits [Finite Q] (hF : Detects π F) (hπ : ∀ q, MeasurableSet {u : G.El | π u = q})
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u) (hs : 10 + 1/16 ≤ G.slopeConstant)
    (H : History G) (h : H.Selected) (hbar : 1 ≤ H.levels.clock.bar) (hpen : H.levels.clock.kernel.penalty = 1)
    (hS : Settles H) (p : ℕ) (T : Set (Axis → Q)) :
    ∃ ℓ : ℝ, Tendsto (fun N => (law G (H.S.side N p) (H.β N p N)).real (Sec π _ T)) atTop (𝓝 ℓ) := by
  obtain ⟨M,hM,hu⟩ := sectors_uniform (F := F) hF hπ hp hs
  let D : ℝ := M * ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2)
  have hD : Tendsto (fun m : ℕ => D * (1/3:ℝ)^m) atTop (𝓝 0) := by
    have := (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0:ℝ) ≤ 1/3) (by norm_num)).const_mul D
    simpa using this
  apply cauchySeq_tendsto_of_complete
  rw [Metric.cauchySeq_iff]
  intro ε hε
  obtain ⟨m,hm⟩ := (hD.eventually (gt_mem_nhds (by positivity : 0 < ε/3))).exists
  obtain ⟨N₀,hN₀⟩ := Metric.cauchySeq_iff.mp (mass_settles hS p m (sec_meas (n := H.S.side m p) hπ T)) (ε/3) (by positivity)
  refine ⟨max m N₀, fun N hN N' hN' => ?_⟩
  have h1 := hu H h hbar hpen N p m ((le_max_left _ _).trans hN) T
  have h2 := hu H h hbar hpen N' p m ((le_max_left _ _).trans hN') T
  have h3 := hN₀ N ((le_max_right _ _).trans hN) N' ((le_max_right _ _).trans hN')
  rw [Real.dist_eq] at h3 ⊢
  have hm' : M * ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2) * (1/3)^m < ε/3 := hm
  rw [abs_le] at h1 h2
  rw [abs_lt] at h3 ⊢
  constructor <;> linarith [h1.1, h1.2, h2.1, h2.2, h3.1, h3.2]

/-- The whole mass is in the flat sectors in the limit. -/
theorem flat_limit [Finite Q] (hπ : ∀ q, MeasurableSet {u : G.El | π u = q})
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u) (hs : 10 + 1/16 ≤ G.slopeConstant)
    (H : History G) (h : H.Selected) (hbar : 1 ≤ H.levels.clock.bar) (p : ℕ) :
    Tendsto (fun N => (law G (H.S.side N p) (H.β N p N)).real (Plat π _)) atTop (𝓝 1) := by
  obtain ⟨M,hM,hu⟩ := defects_uniform (π := π) hπ hp hs
  let D : ℝ := M * ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2)
  have hD : Tendsto (fun N : ℕ => D * (1/3:ℝ)^N) atTop (𝓝 0) := by
    have := (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0:ℝ) ≤ 1/3) (by norm_num)).const_mul D
    simpa using this
  have hz : Tendsto (fun N => (law G (H.S.side N p) (H.β N p N)).real (Plat π _)ᶜ) atTop (𝓝 0) :=
    squeeze_zero (fun N => measureReal_nonneg) (fun N => hu H h hbar N p) hD
  have he (N : ℕ) : (law G (H.S.side N p) (H.β N p N)).real (Plat π _) =
      1 - (law G (H.S.side N p) (H.β N p N)).real (Plat π _)ᶜ := by
    have := probReal_compl_eq_one_sub (μ := law G (H.S.side N p) (H.β N p N)) (plat_meas (n := H.S.side N p) (hπ 1))
    linarith
  simp_rw [he]
  simpa using hz.const_sub 1
end YM.Copies
