import WeakSpatialGap.Mixing

/-!
# Gap, file 6: the gap survives the average over a gauge group

If a positive kernel `T` with a gap commutes with a measure preserving action, then the averaged
kernel `∫ T U (g • V) dη(g)` has the same gap, with the same eigenfunction and eigenvalue.
-/

set_option linter.unusedSectionVars false

open MeasureTheory Filter Topology
open scoped BigOperators

noncomputable section
namespace WeakSpatial

universe u v

section
variable {Y : Type u} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y] [SecondCountableTopology Y]
  [MeasurableSpace Y] [BorelSpace Y] (ν : Measure Y) [IsFiniteMeasure ν]
  {Γ : Type v} [TopologicalSpace Γ] [CompactSpace Γ] [T2Space Γ] [SecondCountableTopology Γ]
  [MeasurableSpace Γ] [BorelSpace Γ] (η : Measure Γ) [IsProbabilityMeasure η]

/-- The change of variables of one group element. -/
theorem integral_act {a a' : Y → Y} (ha : Continuous a) (ha' : Continuous a')
    (h1 : ∀ y, a (a' y) = y) (h2 : ∀ y, a' (a y) = y) (hm : Measure.map a ν = ν) (f : Y → ℝ) :
    ∫ y, f (a y) ∂ν = ∫ y, f y ∂ν := by
  let e : Y ≃ᵐ Y := (Homeomorph.mk ⟨a, a', h2, h1⟩ ha ha').toMeasurableEquiv
  exact MeasurePreserving.integral_comp' (f := e) ⟨e.measurable, hm⟩ f

/-- The positive eigenfunction of a kernel with a gap is invariant under a measure preserving
symmetry of the kernel. -/
theorem eigen_invariant [Nonempty Y] [NeZero ν] {T : Y → Y → ℝ}
    {ψ : Y → ℝ} {lam m : ℝ} (hm : 0 < m) (hl : 0 < lam) (hψ : Continuous ψ) (hψ0 : ∀ U, 0 < ψ U)
    (hT : Continuous (Function.uncurry T))
    (he : ∀ U, ∫ U', T U U' * ψ U' ∂ν = lam * ψ U)
    (hgap : ∀ f : Y → ℝ, MemLp f 2 ν → ∫ U, f U * ψ U ∂ν = 0 →
      ∫ U, (∫ U', T U U' * f U' ∂ν) ^ 2 ∂ν ≤ (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂ν)
    {a a' : Y → Y} (ha : Continuous a) (ha' : Continuous a') (h1 : ∀ y, a (a' y) = y)
    (h2 : ∀ y, a' (a y) = y) (hmap : Measure.map a ν = ν) (hinv : ∀ U V, T (a U) (a V) = T U V)
    (U : Y) : ψ (a U) = ψ U := by
  set φ : Y → ℝ := fun U => ψ (a U) with hφ
  have hφc : Continuous φ := hψ.comp ha
  have heφ : ∀ U, ∫ U', T U U' * φ U' ∂ν = lam * φ U := by
    intro U
    have := integral_act ν ha ha' h1 h2 hmap (fun V => T (a U) V * ψ V)
    simp only [hinv, he] at this
    exact this
  set Z := ∫ U, ψ U ^ 2 ∂ν with hZ
  have hZ0 : 0 < Z := integral_pos_of_cont ν (hψ.pow 2) fun U => pow_pos (hψ0 U) 2
  set c := (∫ U, φ U * ψ U ∂ν) / Z with hc
  set χ : Y → ℝ := fun U => φ U - c * ψ U with hχ
  have hχc : Continuous χ := by fun_prop
  have hχo : ∫ U, χ U * ψ U ∂ν = 0 := by
    have e : ∀ U, χ U * ψ U = φ U * ψ U - c * ψ U ^ 2 := fun U => by simp only [hχ]; ring
    simp only [e]
    rw [integral_sub (integrable_cont ν (by fun_prop)) (integrable_cont ν (by fun_prop)),
      integral_const_mul, ← hZ, hc, div_mul_cancel₀ _ hZ0.ne', sub_self]
  have heχ : ∀ U, ∫ U', T U U' * χ U' ∂ν = lam * χ U := by
    intro U
    have cU := cont_right hT U
    have e : ∀ V, T U V * χ V = T U V * φ V - c * (T U V * ψ V) := fun V => by
      simp only [hχ]; ring
    simp only [e]
    rw [integral_sub (integrable_cont ν (by fun_prop)) (integrable_cont ν (by fun_prop)),
      integral_const_mul, he, heφ]
    simp only [hχ]; ring
  have hz : ∫ U, χ U ^ 2 ∂ν = 0 := by
    have h := hgap χ (memLp_cont ν hχc) hχo
    simp only [heχ, mul_pow] at h
    rw [integral_const_mul] at h
    have h0 : 0 ≤ ∫ U, χ U ^ 2 ∂ν := integral_nonneg fun U => sq_nonneg _
    have hex : Real.exp (-m) ^ 2 < 1 := by
      have : Real.exp (-m) < 1 := by
        rw [← Real.exp_zero]; exact Real.exp_lt_exp.2 (by linarith)
      exact pow_lt_one₀ (Real.exp_pos _).le this two_ne_zero
    have hl2 : 0 < lam ^ 2 := pow_pos hl 2
    by_contra hne
    have hpos := h0.lt_of_ne (Ne.symm hne)
    have := mul_lt_mul_of_pos_left hex (mul_pos hl2 hpos)
    nlinarith
  have hae : χ =ᵐ[ν] 0 := by
    have := (integral_eq_zero_iff_of_nonneg (fun U => sq_nonneg (χ U))
      (integrable_cont ν (hχc.pow 2))).1 hz
    filter_upwards [this] with U hU
    exact pow_eq_zero_iff two_ne_zero |>.1 hU
  have hχ0 : ∀ U, χ U = 0 := by
    intro U
    have : ∫ U', T U U' * χ U' ∂ν = 0 := by
      refine integral_eq_zero_of_ae ?_
      filter_upwards [hae] with V hV
      simp [hV]
    rw [heχ] at this
    exact (mul_eq_zero.1 this).resolve_left hl.ne'
  have hφψ : ∀ U, φ U = c * ψ U := fun U => sub_eq_zero.1 (hχ0 U)
  have hint : ∫ U, φ U ∂ν = ∫ U, ψ U ∂ν := integral_act ν ha ha' h1 h2 hmap ψ
  simp only [hφψ] at hint
  rw [integral_const_mul] at hint
  have hI : 0 < ∫ U, ψ U ∂ν := integral_pos_of_cont ν hψ hψ0
  have hc1 : c = 1 := by
    have : (c - 1) * ∫ U, ψ U ∂ν = 0 := by linarith
    exact sub_eq_zero.1 ((mul_eq_zero.1 this).resolve_right hI.ne')
  have := hφψ U
  rw [hc1, one_mul] at this
  exact this

/-- **The gap of the averaged kernel.** `act g` is a measure preserving action (only the inverse is
needed), and `T` is invariant under it. -/
theorem HasGap.average [Nonempty Y] [NeZero ν] {T : Y → Y → ℝ} {m : ℝ} (hm : 0 < m)
    (hT : Continuous (Function.uncurry T)) (h : HasGap ν T m) (act act' : Γ → Y → Y)
    (hact : Continuous (Function.uncurry act)) (hact' : Continuous (Function.uncurry act'))
    (h1 : ∀ g y, act g (act' g y) = y) (h2 : ∀ g y, act' g (act g y) = y)
    (hmap : ∀ g, Measure.map (act g) ν = ν) (hinv : ∀ g U V, T (act g U) (act g V) = T U V) :
    HasGap ν (fun U V => ∫ g, T U (act g V) ∂η) m := by
  obtain ⟨ψ, lam, hl, hψ, hψ0, he, hgap⟩ := h
  have ca : ∀ g, Continuous (act g) := fun g => hact.comp (Continuous.prodMk_right g)
  have ca' : ∀ g, Continuous (act' g) := fun g => hact'.comp (Continuous.prodMk_right g)
  have hψi : ∀ g U, ψ (act g U) = ψ U := fun g U =>
    eigen_invariant ν hm hl hψ hψ0 hT he hgap (ca g) (ca' g) (h1 g) (h2 g) (hmap g) (hinv g) U
  obtain ⟨C, hC⟩ := isCompact_univ.exists_bound_of_continuousOn hT.continuousOn
  have hcov : ∀ g (f : Y → ℝ), ∫ y, f (act g y) ∂ν = ∫ y, f y ∂ν := fun g f =>
    integral_act ν (ca g) (ca' g) (h1 g) (h2 g) (hmap g) f
  -- the averaged operator is the average of the operators
  have hswap : ∀ (f : Y → ℝ), Integrable f ν → ∀ U,
      ∫ V, (∫ g, T U (act g V) ∂η) * f V ∂ν = ∫ g, ∫ V, T U (act g V) * f V ∂ν ∂η := by
    intro f hf U
    simp only [← integral_mul_const]
    refine integral_integral_swap ?_
    have hc : Continuous fun p : Y × Γ => T U (act p.2 p.1) :=
      (cont_right hT U).comp (hact.comp (continuous_snd.prodMk continuous_fst))
    have i : Integrable (fun p : Y × Γ => f p.1 * (1 : ℝ)) (ν.prod η) :=
      hf.mul_prod (integrable_const _)
    refine (i.bdd_mul (c := C) hc.aestronglyMeasurable
      (Eventually.of_forall fun p => hC (U, act p.2 p.1) (Set.mem_univ _))).congr ?_
    exact Eventually.of_forall fun p => by simp only [Function.uncurry]; ring
  -- one operator
  have hone : ∀ g (f : Y → ℝ) U,
      ∫ V, T U (act g V) * f V ∂ν = ∫ V, T U V * f (act' g V) ∂ν := by
    intro g f U
    rw [← hcov g fun V => T U V * f (act' g V)]
    simp only [h2]
  have hψi' : ∀ g U, ψ (act' g U) = ψ U := fun g U => by
    rw [← hψi g (act' g U), h1]
  refine ⟨ψ, lam, hl, hψ, hψ0, fun U => ?_, fun f hf ho => ?_⟩
  · rw [hswap ψ (integrable_cont ν hψ)]
    simp only [hone, hψi', he]
    simp
  · have hfi : Integrable f ν := hf.integrable one_le_two
    set F : Γ → Y → ℝ := fun g U => ∫ V, T U (act g V) * f V ∂ν with hF
    have hFc : Continuous (Function.uncurry F) := by
      refine continuous_of_dominated (bound := fun W => C * ‖f W‖) (fun p => ?_) (fun p => ?_)
        (hfi.norm.const_mul C) ?_
      · exact ((cont_right hT p.2).comp (ca p.1)).aestronglyMeasurable.mul hfi.aestronglyMeasurable
      · refine Eventually.of_forall fun W => ?_
        rw [norm_mul]
        exact mul_le_mul_of_nonneg_right (hC (p.2, act p.1 W) (Set.mem_univ _)) (norm_nonneg _)
      · refine Eventually.of_forall fun W => Continuous.mul ?_ continuous_const
        exact hT.comp (continuous_snd.prodMk (hact.comp (continuous_fst.prodMk continuous_const)))
    have hFg : ∀ g, Continuous (F g) := fun g => hFc.comp (Continuous.prodMk_right g)
    have hFU : ∀ U, Continuous fun g => F g U := fun U => hFc.comp (Continuous.prodMk_left U)
    have hbound : ∀ g, ∫ U, F g U ^ 2 ∂ν ≤ (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂ν := by
      intro g
      have hmp : MeasurePreserving (act' g) ν ν := by
        refine ⟨(ca' g).measurable, ?_⟩
        calc Measure.map (act' g) ν = Measure.map (act' g) (Measure.map (act g) ν) := by rw [hmap g]
          _ = Measure.map (act' g ∘ act g) ν :=
            Measure.map_map (ca' g).measurable (ca g).measurable
          _ = ν := by
            have : act' g ∘ act g = id := funext (h2 g)
            rw [this, Measure.map_id]
      have hf' : MemLp (fun U => f (act' g U)) 2 ν := hf.comp_measurePreserving hmp
      have h3 := hgap _ hf' (by
        have := hcov g fun U => f (act' g U) * ψ (act' g U)
        simp only [h2] at this
        simp only [hψi'] at this
        rw [← this]; exact ho)
      have h4 : ∫ U, f (act' g U) ^ 2 ∂ν = ∫ U, f U ^ 2 ∂ν := by
        rw [← hcov g]; simp only [h2]
      rw [h4] at h3
      simp only [hF, hone]
      exact h3
    have hjen : ∀ U, (∫ g, F g U ∂η) ^ 2 ≤ ∫ g, F g U ^ 2 ∂η := by
      intro U
      have := cs η (memLp_cont η (hFU U)) (memLp_const (1 : ℝ))
      simpa using this
    simp only [hswap f hfi]
    calc ∫ U, (∫ g, F g U ∂η) ^ 2 ∂ν ≤ ∫ U, ∫ g, F g U ^ 2 ∂η ∂ν := by
          refine integral_mono (integrable_cont ν ?_) (integrable_cont ν ?_) hjen
          · exact (continuous_param η (f := fun U g => F g U)
              (hFc.comp continuous_swap)).pow 2
          · exact continuous_param η (f := fun U g => F g U ^ 2)
              ((hFc.comp continuous_swap).pow 2)
      _ = ∫ g, ∫ U, F g U ^ 2 ∂ν ∂η := by
          refine integral_integral_swap (integrable_cont (ν.prod η) ?_)
          exact (hFc.comp continuous_swap).pow 2
      _ ≤ ∫ _, (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂ν ∂η := by
          refine integral_mono (integrable_cont η ?_) (integrable_const _) hbound
          exact continuous_param ν (f := fun g U => F g U ^ 2) (hFc.pow 2)
      _ = _ := by simp

end
end WeakSpatial
