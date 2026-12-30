import NuitDisqueChemin

/-!
Marginals of the actual coupled chain. Pair laws imply the law at
every coarser scale, including expectations of arbitrary measurable
tests restricted to a measurable sector.
-/

set_option autoImplicit false
noncomputable section
namespace Disk.Engine.PathLaw
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

variable {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω}
    {H : YM.RG.History G81} {J : ℕ} (P : PathLaw ν H J) [IsProbabilityMeasure ν]

private lemma formula {X : Type*} [MeasurableSpace X] {u : Ω → X} {ρ : Measure X}
    (hu : Measurable u) {φ : X → ℝ} (hm : Measurable φ) (hi : Integrable φ ρ)
    (hp : ∀ x, 0 ≤ φ x) (h : ∀ A : Set X, MeasurableSet A →
      ν.real (u ⁻¹' A) = ∫ x in A, φ x ∂ρ) (g : X → ℝ) (hg : Measurable g) :
    (∫ ω, g (u ω) ∂ν) = ∫ x, φ x * g x ∂ρ := by
  have he : ν.map u = ρ.withDensity (fun x => ENNReal.ofReal (φ x)) := by
    ext A hA
    rw [Measure.map_apply hu hA, withDensity_apply _ hA,
      ← ofReal_integral_eq_lintegral_ofReal hi.integrableOn (Eventually.of_forall hp),
      ← h A hA, measureReal_def, ENNReal.ofReal_toReal (measure_ne_top _ _)]
  rw [← integral_map hu.aemeasurable hg.aestronglyMeasurable, he,
    integral_withDensity_eq_integral_toReal_smul hm.ennreal_ofReal
      (Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
  simp_rw [ENNReal.toReal_ofReal (hp _), smul_eq_mul]

lemma marginal (hs : H.Selected) (h : ℕ) (hh : h ≤ J) :
    ∀ A : Set (fields H h), MeasurableSet A → ν.real (P.u h ⁻¹' A) =
      (∫ V in A, (H.rep J 0 h).eval V ∂prior G81 (H.S.side h 0)) / gasZ81 H J := by
  induction hh using Nat.decreasingInduction with
  | self =>
    intro A hA
    have he := congrArg ENNReal.toReal (P.initial.measure_preimage hA.nullMeasurableSet)
    refine he.trans ?_
    rw [(hs.starts J 0).2]
    exact law_real _ hA
  | of_succ i hi ih =>
    intro A hA
    let d := H.levels.clock.op i 0
    let β := H.β J 0 (i+1)
    let φ := (H.rep J 0 (i+1)).eval
    let haar₀ := prior G81 (H.S.side i 0)
    let haar₁ := prior G81 (H.S.side (i+1) 0)
    let a := fun U => ∫ V in A, d.density β U V ∂haar₀
    letI : IsProbabilityMeasure haar₀ := by unfold haar₀ prior; infer_instance
    have hk := d.isKernel (H.levels.blocks i 0).branches β
    have ha : Measurable a :=
      (hk.meas.stronglyMeasurable.integral_prod_right' (ν := haar₀.restrict A)).measurable
    have hin : Integrable φ haar₁ := eval_int H hs J 0 (i+1) hi
    have hm : Measurable φ :=
      ((H.rep J 0 (i+1)).envelope (hs.represents J 0 (i+1) hi).good).meas
    have hprod : Integrable (fun p : fields H (i+1) × fields H i =>
        d.density β p.1 p.2 • φ p.1) (haar₁.prod (haar₀.restrict A)) :=
      (StepData.push_integrand hk φ hin).mono_measure
        (Measure.prod_mono le_rfl Measure.restrict_le_self)
    have hswap : (∫ V in A, d.push β φ V ∂haar₀) = ∫ U, a U * φ U ∂haar₁ := by
      unfold StepData.push
      rw [← integral_integral_swap (μ := haar₁) (ν := haar₀.restrict A)
        (f := fun U V => d.density β U V • φ U) hprod]
      refine integral_congr_ae (Eventually.of_forall fun U => ?_)
      change (∫ V in A, d.density β U V • φ U ∂haar₀) = _
      rw [integral_smul_const]; rfl
    have he := P.adjacent i hi Set.univ MeasurableSet.univ A hA
    rw [Set.preimage_univ, Set.univ_inter, Measure.restrict_univ] at he
    rw [(hs.steps J 0 i hi).1]
    refine he.trans ?_
    change (∫ ω, a (P.u (i+1) ω) ∂ν) = (∫ V in A, d.push β φ V ∂haar₀) / gasZ81 H J
    rw [hswap, formula (P.meas _) (hm.div_const (gasZ81 H J)) (hin.div_const _)
      (fun U => div_nonneg (eval_nonneg H hs J 0 (i+1) hi U) (partition_pos _).le)
      (by intro B hB; rw [integral_div]; exact ih B hB) a ha, ← integral_div]
    exact integral_congr_ae (Eventually.of_forall fun U => by dsimp only; ring)

lemma restricted (hs : H.Selected) (h : ℕ) (hh : h ≤ J)
    {A : Set (fields H h)} (hA : MeasurableSet A) (g : fields H h → ℝ)
    (hg : Measurable g) :
    (∫ ω in P.u h ⁻¹' A, g (P.u h ω) ∂ν) =
      ∫ V in A, (H.rep J 0 h).eval V / gasZ81 H J * g V ∂prior G81 (H.S.side h 0) := by
  have hm := ((H.rep J 0 h).envelope (hs.represents J 0 h hh).good).meas
  have htotal := formula (P.meas h) (hm.div_const (gasZ81 H J))
    ((eval_int H hs J 0 h hh).div_const _)
    (fun V => div_nonneg (eval_nonneg H hs J 0 h hh V) (partition_pos _).le)
    (by intro B hB; rw [integral_div]; exact P.marginal hs h hh B hB)
    (A.indicator g) (hg.indicator hA)
  rw [← integral_indicator (P.meas h hA), ← integral_indicator hA]
  convert htotal using 1
  · congr 1
  · congr 1
    ext V
    by_cases hv : V ∈ A <;> simp [Set.indicator, hv]

#print axioms restricted
end Disk.Engine.PathLaw
