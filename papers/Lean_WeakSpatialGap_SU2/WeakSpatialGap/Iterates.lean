import WeakSpatialGap.Definitions

/-!
# Gap, file 1: iterated kernels on a compact space

Continuity, symmetry, positivity and semigroup law of `iter ν T n`.
-/

set_option linter.unusedSectionVars false
set_option linter.unusedSimpArgs false

open MeasureTheory
open scoped BigOperators

noncomputable section
namespace WeakSpatial

universe u

section
variable {Y : Type u} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y] [SecondCountableTopology Y]
  [MeasurableSpace Y] [BorelSpace Y] (ν : Measure Y) [IsFiniteMeasure ν]

/-- A continuous function on a compact space is integrable. -/
theorem integrable_cont {f : Y → ℝ} (hf : Continuous f) : Integrable f ν :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace f)

/-- An integral with a parameter is continuous. -/
theorem continuous_param {Z : Type*} [TopologicalSpace Z] [CompactSpace Z] [T2Space Z]
    [SecondCountableTopology Z] {f : Z → Y → ℝ}
    (hf : Continuous (Function.uncurry f)) : Continuous fun z => ∫ y, f z y ∂ν := by
  obtain ⟨C, hC⟩ := isCompact_univ.exists_bound_of_continuousOn hf.continuousOn
  refine continuous_of_dominated (bound := fun _ => C) (fun z => ?_) (fun z => ?_)
    (integrable_const _) ?_
  · exact (hf.comp (Continuous.prodMk_right z)).aestronglyMeasurable
  · exact Filter.Eventually.of_forall fun y => hC (z, y) (Set.mem_univ _)
  · exact Filter.Eventually.of_forall fun y => hf.comp (Continuous.prodMk_left y)

variable {T : Y → Y → ℝ}

theorem iter_cont (hT : Continuous (Function.uncurry T)) (n : ℕ) :
    Continuous (Function.uncurry (iter ν T n)) := by
  induction n with
  | zero => exact hT
  | succ n ih =>
    refine continuous_param ν (Z := Y × Y) (f := fun p W => iter ν T n p.1 W * T W p.2) ?_
    exact (ih.comp ((continuous_fst.comp continuous_fst).prodMk continuous_snd)).mul
      (hT.comp (continuous_snd.prodMk (continuous_snd.comp continuous_fst)))

theorem cont_left {K : Y → Y → ℝ} (hK : Continuous (Function.uncurry K)) (V : Y) :
    Continuous fun U => K U V := hK.comp (Continuous.prodMk_left V)

theorem cont_right {K : Y → Y → ℝ} (hK : Continuous (Function.uncurry K)) (U : Y) :
    Continuous fun V => K U V := hK.comp (Continuous.prodMk_right U)

/-- Fubini for two continuous kernels against integrable functions. -/
theorem fubini {F : Y → Y → ℝ} (hF : Continuous (Function.uncurry F)) {h k : Y → ℝ}
    (hh : Integrable h ν) (hk : Integrable k ν) :
    ∫ U, ∫ W, F U W * h W * k U ∂ν ∂ν = ∫ W, ∫ U, F U W * h W * k U ∂ν ∂ν := by
  refine integral_integral_swap ?_
  obtain ⟨C, hC⟩ := isCompact_univ.exists_bound_of_continuousOn hF.continuousOn
  have h1 : Integrable (fun p : Y × Y => k p.1 * h p.2) (ν.prod ν) := hk.mul_prod hh
  refine (h1.bdd_mul (c := C) hF.aestronglyMeasurable
    (Filter.Eventually.of_forall fun p => hC p (Set.mem_univ _))).congr ?_
  exact Filter.Eventually.of_forall fun p => by
    simp only [Function.uncurry]; ring

/-- Composition of kernels acting on an integrable function. -/
theorem comp_apply {K L : Y → Y → ℝ} (hK : Continuous (Function.uncurry K))
    (hL : Continuous (Function.uncurry L)) {h : Y → ℝ} (hh : Integrable h ν) (U : Y) :
    ∫ W, K U W * (∫ V, L W V * h V ∂ν) ∂ν = ∫ V, (∫ W, K U W * L W V ∂ν) * h V ∂ν := by
  have := fubini ν hL hh (integrable_cont ν (cont_right hK U))
  calc ∫ W, K U W * (∫ V, L W V * h V ∂ν) ∂ν
      = ∫ W, ∫ V, L W V * h V * K U W ∂ν ∂ν := by
        refine integral_congr_ae (Filter.Eventually.of_forall fun W => ?_)
        simp only [integral_mul_const]; ring
    _ = ∫ V, ∫ W, L W V * h V * K U W ∂ν ∂ν := this
    _ = _ := by
        refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
        simp only [← integral_mul_const]
        refine integral_congr_ae (Filter.Eventually.of_forall fun W => ?_)
        simp only []; ring

/-- Semigroup law. -/
theorem iter_add (hT : Continuous (Function.uncurry T)) (m n : ℕ) (U V : Y) :
    iter ν T (m + n + 1) U V = ∫ W, iter ν T m U W * iter ν T n W V ∂ν := by
  induction n generalizing V with
  | zero => rfl
  | succ n ih =>
    have h1 : iter ν T (m + (n + 1) + 1) U V = ∫ W, iter ν T (m + n + 1) U W * T W V ∂ν := rfl
    rw [h1]
    simp only [ih]
    rw [← comp_apply ν (iter_cont ν hT m) (iter_cont ν hT n)
      (integrable_cont ν (cont_left hT V)) U]
    rfl

theorem iter_symm (hT : Continuous (Function.uncurry T)) (hs : ∀ U V, T U V = T V U) (n : ℕ)
    (U V : Y) : iter ν T n U V = iter ν T n V U := by
  induction n generalizing U V with
  | zero => exact hs U V
  | succ n ih =>
    have h2 : iter ν T (n + 1) V U = ∫ W, iter ν T 0 V W * iter ν T n W U ∂ν := by
      rw [← iter_add ν hT]; congr 1; omega
    rw [h2]
    refine integral_congr_ae (Filter.Eventually.of_forall fun W => ?_)
    simp only [iter]
    rw [ih U W, hs W V]; ring

theorem integral_pos_of_cont [Nonempty Y] [NeZero ν] {f : Y → ℝ} (hf : Continuous f)
    (h0 : ∀ y, 0 < f y) : 0 < ∫ y, f y ∂ν := by
  rw [integral_pos_iff_support_of_nonneg (fun y => (h0 y).le) (integrable_cont ν hf)]
  have : Function.support f = Set.univ := by
    ext y; simp [(h0 y).ne']
  rw [this]
  exact Measure.measure_univ_pos.2 (NeZero.ne ν)

theorem iter_pos [Nonempty Y] [NeZero ν] (hT : Continuous (Function.uncurry T))
    (hp : ∀ U V, 0 < T U V) (n : ℕ) (U V : Y) : 0 < iter ν T n U V := by
  induction n generalizing U V with
  | zero => exact hp U V
  | succ n ih =>
    exact integral_pos_of_cont ν ((cont_right (iter_cont ν hT n) U).mul (cont_left hT V))
      fun W => mul_pos (ih U W) (hp W V)

/-- Symmetry of the operator. -/
theorem symm_apply (hT : Continuous (Function.uncurry T)) (hs : ∀ U V, T U V = T V U)
    {h k : Y → ℝ} (hh : Integrable h ν) (hk : Integrable k ν) :
    ∫ U, (∫ W, T U W * h W ∂ν) * k U ∂ν = ∫ W, h W * (∫ U, T W U * k U ∂ν) ∂ν := by
  have := fubini ν hT hh hk
  simp only [← integral_mul_const, ← integral_const_mul]
  rw [this]
  refine integral_congr_ae (Filter.Eventually.of_forall fun W => ?_)
  refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
  simp only [hs U W]; ring

end
end WeakSpatial
