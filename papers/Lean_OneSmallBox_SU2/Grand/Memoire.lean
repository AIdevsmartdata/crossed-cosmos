/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Grand.Rapport

/-!
# The memory between two opposite sections, in unit quaternions

A periodic box of time length `2 L` is cut by the two sections at the times `0` and `L` into two arcs of the same length `L`. So the joint law of the fields `x, y` of the two sections has the density
`R(x,y)² / Z` with respect to the product Haar measure, where `R` is the kernel of `L` steps of the transfer operator and `Z = ∫∫ R²` is the partition function. The mutual information `I` of the two
sections then bounds the weight of the ground state in the trace: `Z ≤ exp(I) c ^ (2L)`, where `c` is the norm of the transfer operator. The proof is Jensen's inequality and Cauchy–Schwarz; it uses no
spectral theorem.

For any probability space:
* `klDiv_density_le`, `exp_le_integral_sqrt` : for two probability densities `p, q > 0`, a bound of the divergence, and `exp (-KL/2) ≤ ∫ √(p q)` (Jensen);
* `information P`            : the mutual information of the two components of a law `P` on a product, by `InformationTheory.klDiv`; `information_map_le`, `information_map_equiv`: it does not increase when each
  component is replaced by a function of itself, and does not change under measurable equivalences;
* `loiCarre μ R`             : the law of a pair `(x, y)` with the density `R(x,y)² / ∫∫ R²`; `information_loiCarre_le`: its mutual information is finite if `0 < ε ≤ R ≤ C`;
* `hs_le_of_information`     : **the abstract statement**. For a bounded measurable kernel `R > 0`, with `∫ (R g)² ≤ D ∫ g²` for all bounded `g`: `∫∫ R² ≤ exp(I) D`. No topology and no symmetry;
* `cyc_le_of_information`, `cyc_le_exp_information` : the same for the powers of one symmetric kernel, `Tr k ^ (2L) ≤ exp(I) c ^ (2L)`; the second one for a continuous kernel on a compact space, where `I` is
  finite.

For SU(2) on the lattice, in four dimensions, for every real `β`:
* `loiSections_eq`           : the joint law of the two sections under the Wilson measure is `loiCarre`, with `R` the kernel of `L` steps (this is proved, not assumed);
* `ZHaar_le_exp_information` : `I` is finite and `Z ≤ exp(I) c ^ d` for every box of even time length `d`;
* `une_boite_memoire`        : at fixed `β ≥ 0`, if the mutual information of the two opposite sections of the box `(2n)³ × n` is at most `0.0247`, then `Conclusions β n`. This hypothesis is not proved here.
-/

noncomputable section

namespace Grand

open D4
open MeasureTheory D4.ChaineHaar D4.ChaineHaar.Haar D4.BoiteWilson
open scoped ENNReal

/-- The integral of a strictly positive integrable function on a probability space is strictly positive. -/
theorem integral_pos_of_pos {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω} [IsProbabilityMeasure ν] {f : Ω → ℝ} (hf : Integrable f ν) (h0 : ∀ ω, 0 < f ω) : 0 < ∫ ω, f ω ∂ν := by
  rw [integral_pos_iff_support_of_nonneg (fun ω => (h0 ω).le) hf]
  have : Function.support f = Set.univ := Set.eq_univ_of_forall fun ω => (h0 ω).ne'
  rw [this, measure_univ]
  exact one_pos

/-! ## The divergence of two laws with densities -/

section Densities

variable {Ω : Type*} [MeasurableSpace Ω] {ρ : Measure Ω}

/-- A nonnegative function with integral 1 is the density of a probability measure. -/
theorem isProbability_density {p : Ω → ℝ} (hp0 : ∀ ω, 0 ≤ p ω) (ip : Integrable p ρ) (hp1 : ∫ ω, p ω ∂ρ = 1) : IsProbabilityMeasure (ρ.withDensity fun ω => ENNReal.ofReal (p ω)) := by
  constructor
  rw [withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ, ← ofReal_integral_eq_lintegral_ofReal ip (Filter.Eventually.of_forall hp0), hp1, ENNReal.ofReal_one]

/-- The law with the density `p` has the density `p / q` with respect to the law with the density `q`. -/
theorem density_ratio {p q : Ω → ℝ} (hp : Measurable p) (hq : Measurable q) (hq0 : ∀ ω, 0 < q ω) :
    (ρ.withDensity fun ω => ENNReal.ofReal (p ω)) = (ρ.withDensity fun ω => ENNReal.ofReal (q ω)).withDensity fun ω => ENNReal.ofReal (p ω / q ω) := by
  have hd : Measurable fun ω => ENNReal.ofReal (p ω / q ω) := (hp.div hq).ennreal_ofReal
  rw [← withDensity_mul _ hq.ennreal_ofReal hd]
  congr 1
  funext ω
  rw [Pi.mul_apply, ← ENNReal.ofReal_mul (hq0 ω).le, mul_div_cancel₀ _ (hq0 ω).ne']

/-- The logarithm of the likelihood ratio is `log (p / q)`. -/
theorem llr_density [SigmaFinite ρ] {p q : Ω → ℝ} (hp : Measurable p) (hq : Measurable q) (hp0 : ∀ ω, 0 < p ω) (hq0 : ∀ ω, 0 < q ω) :
    llr (ρ.withDensity fun ω => ENNReal.ofReal (p ω)) (ρ.withDensity fun ω => ENNReal.ofReal (q ω)) =ᵐ[ρ.withDensity fun ω => ENNReal.ofReal (p ω)] fun ω => Real.log (p ω / q ω) := by
  have hPQ := density_ratio (ρ := ρ) hp hq hq0
  have hd : Measurable fun ω => ENNReal.ofReal (p ω / q ω) := (hp.div hq).ennreal_ofReal
  have h : (ρ.withDensity fun ω => ENNReal.ofReal (p ω)).rnDeriv (ρ.withDensity fun ω => ENNReal.ofReal (q ω)) =ᵐ[ρ.withDensity fun ω => ENNReal.ofReal (q ω)]
      fun ω => ENNReal.ofReal (p ω / q ω) := by
    conv_lhs => rw [hPQ]
    exact Measure.rnDeriv_withDensity _ hd
  have hac : (ρ.withDensity fun ω => ENNReal.ofReal (p ω)) ≪ ρ.withDensity fun ω => ENNReal.ofReal (q ω) := by
    conv_lhs => rw [hPQ]
    exact withDensity_absolutelyContinuous _ _
  filter_upwards [hac.ae_le h] with ω hω
  rw [llr, hω, ENNReal.toReal_ofReal (div_pos (hp0 ω) (hq0 ω)).le]

/-- If `log (p / q)` lies between two constants, the divergence is at most the larger one; so it is finite. -/
theorem klDiv_density_le [SigmaFinite ρ] {p q : Ω → ℝ} (hp : Measurable p) (hq : Measurable q) (hp0 : ∀ ω, 0 < p ω) (hq0 : ∀ ω, 0 < q ω) (ip : Integrable p ρ) (iq : Integrable q ρ)
    (hp1 : ∫ ω, p ω ∂ρ = 1) (hq1 : ∫ ω, q ω ∂ρ = 1) {j J : ℝ} (hj : ∀ ω, j ≤ Real.log (p ω / q ω)) (hJ : ∀ ω, Real.log (p ω / q ω) ≤ J) :
    InformationTheory.klDiv (ρ.withDensity fun ω => ENNReal.ofReal (p ω)) (ρ.withDensity fun ω => ENNReal.ofReal (q ω)) ≤ ENNReal.ofReal J := by
  have hllr := llr_density (ρ := ρ) hp hq hp0 hq0
  have hac : (ρ.withDensity fun ω => ENNReal.ofReal (p ω)) ≪ ρ.withDensity fun ω => ENNReal.ofReal (q ω) := by
    conv_lhs => rw [density_ratio (ρ := ρ) hp hq hq0]
    exact withDensity_absolutelyContinuous _ _
  have : IsProbabilityMeasure (ρ.withDensity fun ω => ENNReal.ofReal (p ω)) := isProbability_density (fun ω => (hp0 ω).le) ip hp1
  have : IsProbabilityMeasure (ρ.withDensity fun ω => ENNReal.ofReal (q ω)) := isProbability_density (fun ω => (hq0 ω).le) iq hq1
  have hlog : Integrable (fun ω => Real.log (p ω / q ω)) (ρ.withDensity fun ω => ENNReal.ofReal (p ω)) :=
    MassGap.KernelPower.integrable_of_bdd (hp.div hq).log fun ω => abs_le_max_abs_abs (hj ω) (hJ ω)
  rw [InformationTheory.klDiv_of_ac_of_integrable hac ((integrable_congr hllr).2 hlog), probReal_univ, probReal_univ, add_sub_cancel_right, integral_congr_ae hllr]
  refine ENNReal.ofReal_le_ofReal ((integral_mono hlog (integrable_const J) hJ).trans_eq ?_)
  rw [integral_const, probReal_univ, one_smul]

/-- **Jensen.** Let `p, q > 0` be the densities of two probability measures `P, Q` with respect to `ρ`. If the Kullback–Leibler divergence of `P` from `Q` is at most `I`, then
`exp (-I/2) ≤ ∫ √(p q) dρ`. -/
theorem exp_le_integral_sqrt [SigmaFinite ρ] {p q : Ω → ℝ} (hp : Measurable p) (hq : Measurable q) (hp0 : ∀ ω, 0 < p ω) (hq0 : ∀ ω, 0 < q ω) (ip : Integrable p ρ) (iq : Integrable q ρ)
    (hp1 : ∫ ω, p ω ∂ρ = 1) (hq1 : ∫ ω, q ω ∂ρ = 1) {I : ℝ} (hI0 : 0 ≤ I)
    (hI : InformationTheory.klDiv (ρ.withDensity fun ω => ENNReal.ofReal (p ω)) (ρ.withDensity fun ω => ENNReal.ofReal (q ω)) ≤ ENNReal.ofReal I) :
    Real.exp (-(I / 2)) ≤ ∫ ω, √(p ω * q ω) ∂ρ := by
  have hllr := llr_density (ρ := ρ) hp hq hp0 hq0
  set P := ρ.withDensity fun ω => ENNReal.ofReal (p ω) with hP
  set Q := ρ.withDensity fun ω => ENNReal.ofReal (q ω) with hQ
  have : IsProbabilityMeasure P := isProbability_density (fun ω => (hp0 ω).le) ip hp1
  have : IsProbabilityMeasure Q := isProbability_density (fun ω => (hq0 ω).le) iq hq1
  -- the divergence is finite, so it is an integral
  obtain ⟨hac, hint⟩ := InformationTheory.klDiv_ne_top_iff.1 (ne_top_of_le_ne_top ENNReal.ofReal_ne_top hI)
  have hle : ∫ ω, llr P Q ω ∂P ≤ I := by
    rw [← InformationTheory.toReal_klDiv_of_measure_eq hac (by rw [measure_univ, measure_univ])]
    exact ENNReal.toReal_le_of_le_ofReal hI0 hI
  -- the function `s = √(q / p)` and its integral `a`
  have hs0 : ∀ ω, 0 < √(q ω / p ω) := fun ω => Real.sqrt_pos.2 (div_pos (hq0 ω) (hp0 ω))
  have hpt : ∀ ω, (ENNReal.ofReal (p ω)).toReal • √(q ω / p ω) = √(p ω * q ω) := fun ω => by
    have e : p ω * q ω = p ω ^ 2 * (q ω / p ω) := by
      have := (hp0 ω).ne'
      field_simp
    rw [ENNReal.toReal_ofReal (hp0 ω).le, smul_eq_mul, e, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (hp0 ω).le]
  have hlt : ∀ᵐ ω ∂ρ, ENNReal.ofReal (p ω) < ∞ := Filter.Eventually.of_forall fun ω => ENNReal.ofReal_lt_top
  have hsqrt : Integrable (fun ω => √(p ω * q ω)) ρ := by
    refine (ip.add iq).mono' (hp.mul hq).sqrt.aestronglyMeasurable (Filter.Eventually.of_forall fun ω => ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg _), Pi.add_apply]
    exact Real.sqrt_le_iff.2 ⟨(add_pos (hp0 ω) (hq0 ω)).le, by nlinarith [mul_pos (hp0 ω) (hq0 ω), sq_nonneg (p ω), sq_nonneg (q ω)]⟩
  have hsP : Integrable (fun ω => √(q ω / p ω)) P := by
    rw [hP, integrable_withDensity_iff_integrable_smul' hp.ennreal_ofReal hlt]
    simpa only [hpt] using hsqrt
  have ha : ∫ ω, √(q ω / p ω) ∂P = ∫ ω, √(p ω * q ω) ∂ρ := by
    rw [hP, integral_withDensity_eq_integral_toReal_smul hp.ennreal_ofReal hlt]
    simp only [hpt]
  have ha0 : 0 < ∫ ω, √(q ω / p ω) ∂P := integral_pos_of_pos hsP hs0
  rw [← ha]
  set a := ∫ ω, √(q ω / p ω) ∂P with hadef
  -- the tangent of the logarithm at `a`
  have hineq : ∫ ω, -(1 / 2) * llr P Q ω ∂P ≤ ∫ ω, (√(q ω / p ω) / a - 1 + Real.log a) ∂P := by
    refine integral_mono_ae (hint.const_mul _) (((hsP.div_const a).sub (integrable_const 1)).add (integrable_const _)) ?_
    filter_upwards [hllr] with ω hω
    have h1 := Real.log_le_sub_one_of_pos (div_pos (hs0 ω) ha0)
    rw [Real.log_div (hs0 ω).ne' ha0.ne', Real.log_sqrt (div_pos (hq0 ω) (hp0 ω)).le, ← inv_div (p ω) (q ω), Real.log_inv] at h1
    simp only [hω]
    rw [← inv_div (p ω) (q ω)]
    linarith
  have hright : ∫ ω, (√(q ω / p ω) / a - 1 + Real.log a) ∂P = Real.log a := by
    have h1 : Integrable (fun ω => √(q ω / p ω) / a - 1) P := (hsP.div_const a).sub (integrable_const 1)
    rw [integral_add h1 (integrable_const _), integral_sub (hsP.div_const a) (integrable_const 1), integral_div, ← hadef, div_self ha0.ne',
      integral_const, integral_const, probReal_univ]
    simp
  rw [hright, integral_const_mul] at hineq
  exact (Real.le_log_iff_exp_le ha0).1 (by linarith)

end Densities

/-! ## The mutual information of a law on a product -/

section Information

variable {X Y X' Y' : Type*} [MeasurableSpace X] [MeasurableSpace Y] [MeasurableSpace X'] [MeasurableSpace Y']

/-- The mutual information, in natural units, of the two components of a law `P` on a product: the Kullback–Leibler divergence of `P` from the product of its two marginals. -/
def information (P : Measure (X × Y)) : ℝ≥0∞ := InformationTheory.klDiv P ((P.map Prod.fst).prod (P.map Prod.snd))

/-- The mutual information does not increase when each component is replaced by a function of itself (the data processing inequality of Mathlib). -/
theorem information_map_le (P : Measure (X × Y)) [IsFiniteMeasure P] {f : X → X'} {g : Y → Y'} (hf : Measurable f) (hg : Measurable g) : information (P.map (Prod.map f g)) ≤ information P := by
  have hfg : Measurable (Prod.map f g) := hf.prodMap hg
  have h1 : (P.map (Prod.map f g)).map Prod.fst = (P.map Prod.fst).map f := by
    rw [Measure.map_map measurable_fst hfg, Measure.map_map hf measurable_fst]
    rfl
  have h2 : (P.map (Prod.map f g)).map Prod.snd = (P.map Prod.snd).map g := by
    rw [Measure.map_map measurable_snd hfg, Measure.map_map hg measurable_snd]
    rfl
  have : IsFiniteMeasure (P.map Prod.fst) := Measure.isFiniteMeasure_map P Prod.fst
  have : IsFiniteMeasure (P.map Prod.snd) := Measure.isFiniteMeasure_map P Prod.snd
  unfold information
  rw [h1, h2, Measure.map_prod_map _ _ hf hg]
  exact InformationTheory.klDiv_map_le _ _ hfg

/-- The mutual information is the same when the two components are read through measurable equivalences. -/
theorem information_map_equiv (P : Measure (X × Y)) [IsFiniteMeasure P] (e : X ≃ᵐ X') (f : Y ≃ᵐ Y') : information (P.map (Prod.map e f)) = information P := by
  refine le_antisymm (information_map_le P e.measurable f.measurable) ?_
  have : IsFiniteMeasure (P.map (Prod.map e f)) := Measure.isFiniteMeasure_map P _
  have h := information_map_le (P.map (Prod.map e f)) e.symm.measurable f.symm.measurable
  rw [Measure.map_map (e.symm.measurable.prodMap f.symm.measurable) (e.measurable.prodMap f.measurable)] at h
  have hid : Prod.map e.symm f.symm ∘ Prod.map e f = id := by
    funext z
    exact Prod.ext (e.symm_apply_apply _) (f.symm_apply_apply _)
  rwa [hid, Measure.map_id] at h

end Information

/-! ## The abstract statement -/

section Kernel

variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]

/-- The law on `X × X` whose density with respect to `μ ⊗ μ` is the square of the kernel `R` divided by its integral `∫∫ R²`. -/
def loiCarre (μ : Measure X) (R : X → X → ℝ) : Measure (X × X) := (μ.prod μ).withDensity fun z => ENNReal.ofReal (R z.1 z.2 ^ 2 / Noyau.hs μ R)

/-- The first marginal of a law with a bounded density. -/
theorem map_fst_density {p : X → X → ℝ} (hp : Noyau.Borne p) (hp0 : ∀ x y, 0 ≤ p x y) :
    ((μ.prod μ).withDensity fun z => ENNReal.ofReal (p z.1 z.2)).map Prod.fst = μ.withDensity fun x => ENNReal.ofReal (∫ y, p x y ∂μ) := by
  obtain ⟨C, hC⟩ := hp.borne
  have hm : Measurable fun z : X × X => ENNReal.ofReal (p z.1 z.2) := Measurable.ennreal_ofReal hp.mes
  ext S hS
  rw [Measure.map_apply measurable_fst hS, withDensity_apply _ (measurable_fst hS), withDensity_apply _ hS, ← Set.prod_univ, ← Measure.prod_restrict, Measure.restrict_univ,
    lintegral_prod _ hm.aemeasurable]
  refine lintegral_congr fun x => ?_
  exact (ofReal_integral_eq_lintegral_ofReal (MassGap.KernelPower.integrable_of_bdd ((bdd_of_borne hp).row x) (hC x)) (Filter.Eventually.of_forall fun y => hp0 x y)).symm

/-- The second marginal of a law with a bounded density. -/
theorem map_snd_density {p : X → X → ℝ} (hp : Noyau.Borne p) (hp0 : ∀ x y, 0 ≤ p x y) :
    ((μ.prod μ).withDensity fun z => ENNReal.ofReal (p z.1 z.2)).map Prod.snd = μ.withDensity fun y => ENNReal.ofReal (∫ x, p x y ∂μ) := by
  obtain ⟨C, hC⟩ := hp.borne
  have hm : Measurable fun z : X × X => ENNReal.ofReal (p z.1 z.2) := Measurable.ennreal_ofReal hp.mes
  ext S hS
  rw [Measure.map_apply measurable_snd hS, withDensity_apply _ (measurable_snd hS), withDensity_apply _ hS, ← Set.univ_prod, ← Measure.prod_restrict, Measure.restrict_univ,
    lintegral_prod_symm _ hm.aemeasurable]
  refine lintegral_congr fun y => ?_
  exact (ofReal_integral_eq_lintegral_ofReal (MassGap.KernelPower.integrable_of_bdd ((bdd_of_borne hp).col y) fun x => hC x y) (Filter.Eventually.of_forall fun x => hp0 x y)).symm

/-! ### The density of the pair and its two marginals -/

/-- The density of the pair `(x, y)`: the square of the kernel divided by its integral. -/
def dens (μ : Measure X) (R : X → X → ℝ) (x y : X) : ℝ := R x y ^ 2 / Noyau.hs μ R

/-- The density of `x`. -/
def densG (μ : Measure X) (R : X → X → ℝ) (x : X) : ℝ := ∫ y, dens μ R x y ∂μ

/-- The density of `y`. -/
def densD (μ : Measure X) (R : X → X → ℝ) (y : X) : ℝ := ∫ x, dens μ R x y ∂μ

variable {R : X → X → ℝ}

theorem hs_eq_integral (hR : Noyau.Borne R) : Integrable (fun z : X × X => R z.1 z.2 ^ 2) (μ.prod μ) ∧ ∫ z : X × X, R z.1 z.2 ^ 2 ∂(μ.prod μ) = Noyau.hs μ R := by
  obtain ⟨C, hC⟩ := hR.borne
  have h : Integrable (fun z : X × X => R z.1 z.2 ^ 2) (μ.prod μ) := MassGap.KernelPower.integrable_of_bdd (hR.mes.pow_const 2) (C := C ^ 2) fun z => by
    rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hC z.1 z.2) 2
  exact ⟨h, integral_prod _ h⟩

theorem hs_pos (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) : 0 < Noyau.hs μ R := by
  rw [← (hs_eq_integral hR).2]
  exact integral_pos_of_pos (hs_eq_integral hR).1 fun z => pow_pos (hpos _ _) 2

theorem dens_pos (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) (x y : X) : 0 < dens μ R x y := div_pos (pow_pos (hpos x y) 2) (hs_pos hR hpos)

omit [IsProbabilityMeasure μ] in
theorem dens_borne (hR : Noyau.Borne R) : Noyau.Borne (dens μ R) := by
  obtain ⟨C, hC⟩ := hR.borne
  refine ⟨(hR.mes.pow_const 2).div_const _, C ^ 2 / |Noyau.hs μ R|, fun x y => ?_⟩
  unfold dens
  rw [abs_div, abs_pow]
  exact div_le_div_of_nonneg_right (pow_le_pow_left₀ (abs_nonneg _) (hC x y) 2) (abs_nonneg _)

theorem dens_integrable (hR : Noyau.Borne R) : Integrable (fun z : X × X => dens μ R z.1 z.2) (μ.prod μ) := (hs_eq_integral hR).1.div_const _

theorem dens_integral (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) : ∫ z : X × X, dens μ R z.1 z.2 ∂(μ.prod μ) = 1 := by
  unfold dens
  rw [integral_div, (hs_eq_integral hR).2, div_self (hs_pos hR hpos).ne']

theorem densG_borne (hR : Noyau.Borne R) : Measurable (densG μ R) ∧ ∃ B : ℝ, ∀ x, |densG μ R x| ≤ B := by
  obtain ⟨B, hB⟩ := (dens_borne (μ := μ) hR).borne
  exact ⟨MassGap.KernelPower.measurable_integral_right (dens_borne hR).mes, B, fun x => MassGap.KernelPower.abs_integral_le fun y => hB x y⟩

theorem densD_borne (hR : Noyau.Borne R) : Measurable (densD μ R) ∧ ∃ B : ℝ, ∀ y, |densD μ R y| ≤ B := by
  obtain ⟨B, hB⟩ := (dens_borne (μ := μ) hR).borne
  exact ⟨MassGap.KernelPower.measurable_integral_right (F := fun y x => dens μ R x y) ((dens_borne hR).mes.comp measurable_swap), B,
    fun y => MassGap.KernelPower.abs_integral_le fun x => hB x y⟩

theorem dens_row (hR : Noyau.Borne R) (x : X) : Integrable (fun y => dens μ R x y) μ := by
  obtain ⟨B, hB⟩ := (dens_borne (μ := μ) hR).borne
  exact MassGap.KernelPower.integrable_of_bdd ((bdd_of_borne (dens_borne hR)).row x) (hB x)

theorem dens_col (hR : Noyau.Borne R) (y : X) : Integrable (fun x => dens μ R x y) μ := by
  obtain ⟨B, hB⟩ := (dens_borne (μ := μ) hR).borne
  exact MassGap.KernelPower.integrable_of_bdd ((bdd_of_borne (dens_borne hR)).col y) fun x => hB x y

theorem densG_pos (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) (x : X) : 0 < densG μ R x := integral_pos_of_pos (dens_row hR x) (dens_pos hR hpos x)

theorem densD_pos (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) (y : X) : 0 < densD μ R y := integral_pos_of_pos (dens_col hR y) fun x => dens_pos hR hpos x y

theorem densG_integrable (hR : Noyau.Borne R) : Integrable (densG μ R) μ := by
  obtain ⟨hm, B, hB⟩ := densG_borne (μ := μ) hR
  exact MassGap.KernelPower.integrable_of_bdd hm hB

theorem densD_integrable (hR : Noyau.Borne R) : Integrable (densD μ R) μ := by
  obtain ⟨hm, B, hB⟩ := densD_borne (μ := μ) hR
  exact MassGap.KernelPower.integrable_of_bdd hm hB

theorem densG_integral (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) : ∫ x, densG μ R x ∂μ = 1 := by
  rw [← dens_integral (μ := μ) hR hpos]
  exact (integral_prod _ (dens_integrable hR)).symm

theorem densD_integral (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) : ∫ y, densD μ R y ∂μ = 1 := by
  rw [← dens_integral (μ := μ) hR hpos]
  exact (integral_prod_symm _ (dens_integrable hR)).symm

theorem densGD_integral (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) : ∫ z : X × X, densG μ R z.1 * densD μ R z.2 ∂(μ.prod μ) = 1 := by
  rw [integral_prod_mul, densG_integral hR hpos, densD_integral hR hpos, one_mul]

/-- The mutual information of the pair is the divergence between the density of the pair and the product of the densities of `x` and `y`. -/
theorem information_loiCarre (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) :
    information (loiCarre μ R) = InformationTheory.klDiv ((μ.prod μ).withDensity fun z => ENNReal.ofReal (dens μ R z.1 z.2))
      ((μ.prod μ).withDensity fun z => ENNReal.ofReal (densG μ R z.1 * densD μ R z.2)) := by
  have hlaw : loiCarre μ R = (μ.prod μ).withDensity fun z => ENNReal.ofReal (dens μ R z.1 z.2) := rfl
  have h1 := map_fst_density (μ := μ) (dens_borne (μ := μ) hR) fun x y => (dens_pos hR hpos x y).le
  have h2 := map_snd_density (μ := μ) (dens_borne (μ := μ) hR) fun x y => (dens_pos hR hpos x y).le
  have h3 := prod_withDensity (μ := μ) (ν := μ) (densG_borne (μ := μ) hR).1.ennreal_ofReal (densD_borne (μ := μ) hR).1.ennreal_ofReal
  have h4 : (fun z : X × X => ENNReal.ofReal (densG μ R z.1) * ENNReal.ofReal (densD μ R z.2)) = fun z => ENNReal.ofReal (densG μ R z.1 * densD μ R z.2) := by
    funext z
    rw [ENNReal.ofReal_mul (densG_pos hR hpos _).le]
  rw [h4] at h3
  unfold information
  rw [hlaw, h1, h2, ← h3]
  rfl

/-- **The mutual information is finite**, with an explicit bound: if `0 < ε ≤ R ≤ C`, it is at most `4 log (C / ε)`. -/
theorem information_loiCarre_le (hR : Noyau.Borne R) {ε C : ℝ} (hε : 0 < ε) (hlow : ∀ x y, ε ≤ R x y) (hup : ∀ x y, R x y ≤ C) : information (loiCarre μ R) ≤ ENNReal.ofReal (4 * Real.log (C / ε)) := by
  have hpos : ∀ x y, 0 < R x y := fun x y => hε.trans_le (hlow x y)
  have hZ := hs_pos (μ := μ) hR hpos
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  have hC : 0 < C := (hpos (Classical.arbitrary X) (Classical.arbitrary X)).trans_le (hup _ _)
  -- the integral of the square, the density and its marginals between constants
  have lp : ∀ x y, ε ^ 2 / Noyau.hs μ R ≤ dens μ R x y := fun x y => div_le_div_of_nonneg_right (pow_le_pow_left₀ hε.le (hlow x y) 2) hZ.le
  have up : ∀ x y, dens μ R x y ≤ C ^ 2 / Noyau.hs μ R := fun x y => div_le_div_of_nonneg_right (pow_le_pow_left₀ (hpos x y).le (hup x y) 2) hZ.le
  have cst : ∀ c : ℝ, ∫ _ : X, c ∂μ = c := fun c => by rw [integral_const, probReal_univ, one_smul]
  have lG : ∀ x, ε ^ 2 / Noyau.hs μ R ≤ densG μ R x := fun x => (cst _).symm.trans_le (integral_mono (integrable_const _) (dens_row hR x) (lp x))
  have uG : ∀ x, densG μ R x ≤ C ^ 2 / Noyau.hs μ R := fun x => (integral_mono (dens_row hR x) (integrable_const _) (up x)).trans_eq (cst _)
  have lD : ∀ y, ε ^ 2 / Noyau.hs μ R ≤ densD μ R y := fun y => (cst _).symm.trans_le (integral_mono (integrable_const _) (dens_col hR y) fun x => lp x y)
  have uD : ∀ y, densD μ R y ≤ C ^ 2 / Noyau.hs μ R := fun y => (integral_mono (dens_col hR y) (integrable_const _) fun x => up x y).trans_eq (cst _)
  have hZup : Noyau.hs μ R ≤ C ^ 2 := by
    rw [← (hs_eq_integral hR).2]
    refine (integral_mono (hs_eq_integral hR).1 (integrable_const (C ^ 2)) fun z => pow_le_pow_left₀ (hpos _ _).le (hup _ _) 2).trans_eq ?_
    rw [integral_const, probReal_univ, one_smul]
  have a0 : 0 < ε ^ 2 / Noyau.hs μ R := div_pos (pow_pos hε 2) hZ
  have b0 : 0 < C ^ 2 / Noyau.hs μ R := div_pos (pow_pos hC 2) hZ
  have g0 : ∀ z : X × X, 0 < densG μ R z.1 * densD μ R z.2 := fun z => mul_pos (densG_pos hR hpos _) (densD_pos hR hpos _)
  rw [information_loiCarre hR hpos]
  refine klDiv_density_le (j := Real.log (ε ^ 2 / Noyau.hs μ R / (C ^ 2 / Noyau.hs μ R * (C ^ 2 / Noyau.hs μ R)))) (dens_borne hR).mes
    (((densG_borne hR).1.comp measurable_fst).mul ((densD_borne hR).1.comp measurable_snd)) (fun z => dens_pos hR hpos _ _) g0 (dens_integrable hR) ((densG_integrable hR).mul_prod (densD_integrable hR))
    (dens_integral hR hpos) (densGD_integral hR hpos) (fun z => ?_) fun z => ?_
  · refine Real.log_le_log (div_pos a0 (mul_pos b0 b0)) ?_
    exact div_le_div₀ (dens_pos hR hpos _ _).le (lp _ _) (g0 z) (mul_le_mul (uG _) (uD _) (densD_pos hR hpos _).le b0.le)
  · rw [show (4 : ℝ) * Real.log (C / ε) = Real.log ((C / ε) ^ 4) by rw [Real.log_pow]; norm_num]
    refine Real.log_le_log (div_pos (dens_pos hR hpos _ _) (g0 z)) ?_
    calc dens μ R z.1 z.2 / (densG μ R z.1 * densD μ R z.2) ≤ C ^ 2 / Noyau.hs μ R / (ε ^ 2 / Noyau.hs μ R * (ε ^ 2 / Noyau.hs μ R)) :=
          div_le_div₀ b0.le (up _ _) (mul_pos a0 a0) (mul_le_mul (lG _) (lD _) a0.le (densG_pos hR hpos _).le)
      _ = C ^ 2 * Noyau.hs μ R / ε ^ 4 := by field_simp
      _ ≤ C ^ 2 * C ^ 2 / ε ^ 4 := div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hZup (sq_nonneg C)) (by positivity)
      _ = (C / ε) ^ 4 := by rw [div_pow]; ring

/-! ### The information bounds the weight of the ground state -/

/-- **The abstract statement.** Let `R > 0` be a bounded measurable kernel on a probability space `(X, μ)`, let `D` be a bound of the square of the norm of its operator (`∫ (R g)² ≤ D ∫ g²` for every bounded
measurable `g`), and let the pair `(x, y)` have the density `R(x,y)² / ∫∫ R²`. If the mutual information of `x` and `y` is at most `I`, then `∫∫ R² ≤ exp(I) D`.

In spectral words, for a symmetric `R` with the eigenvalues `r_0 ≥ |r_1| ≥ …`: the weight `p₀ = r_0² / ∑ r_j²` of the ground state is at least `exp(-I)`. -/
theorem hs_le_of_information (hR : Noyau.Borne R) (hpos : ∀ x y, 0 < R x y) {D : ℝ}
    (hD : ∀ g : X → ℝ, Measurable g → (∃ B : ℝ, ∀ x, |g x| ≤ B) → ∫ x, (∫ y, R x y * g y ∂μ) ^ 2 ∂μ ≤ D * ∫ x, g x ^ 2 ∂μ)
    {I : ℝ} (hI0 : 0 ≤ I) (hI : information (loiCarre μ R) ≤ ENNReal.ofReal I) : Noyau.hs μ R ≤ Real.exp I * D := by
  have hZ0 := hs_pos (μ := μ) hR hpos
  rw [information_loiCarre hR hpos] at hI
  have hJ := exp_le_integral_sqrt (ρ := μ.prod μ) (p := fun z => dens μ R z.1 z.2) (q := fun z => densG μ R z.1 * densD μ R z.2) (dens_borne hR).mes
    (((densG_borne hR).1.comp measurable_fst).mul ((densD_borne hR).1.comp measurable_snd)) (fun z => dens_pos hR hpos _ _) (fun z => mul_pos (densG_pos hR hpos _) (densD_pos hR hpos _))
    (dens_integrable hR) ((densG_integrable hR).mul_prod (densD_integrable hR)) (dens_integral hR hpos) (densGD_integral hR hpos) hI0 hI
  obtain ⟨C, hC⟩ := hR.borne
  obtain ⟨m₁m, B₁, hB₁⟩ := densG_borne (μ := μ) hR
  obtain ⟨m₂m, B₂, hB₂⟩ := densD_borne (μ := μ) hR
  -- the two functions `f = √m₁` and `g = √m₂`, of norm 1
  obtain ⟨f, hf⟩ : ∃ f : X → ℝ, f = fun x => √(densG μ R x) := ⟨_, rfl⟩
  obtain ⟨g, hg⟩ : ∃ g : X → ℝ, g = fun y => √(densD μ R y) := ⟨_, rfl⟩
  have fm : Measurable f := by rw [hf]; exact m₁m.sqrt
  have gm : Measurable g := by rw [hg]; exact m₂m.sqrt
  have fB : ∀ x, |f x| ≤ √B₁ := fun x => by rw [hf, abs_of_nonneg (Real.sqrt_nonneg _)]; exact Real.sqrt_le_sqrt ((le_abs_self _).trans (hB₁ x))
  have gB : ∀ x, |g x| ≤ √B₂ := fun x => by rw [hg, abs_of_nonneg (Real.sqrt_nonneg _)]; exact Real.sqrt_le_sqrt ((le_abs_self _).trans (hB₂ x))
  have f2 : ∫ x, f x ^ 2 ∂μ = 1 := by
    rw [← densG_integral (μ := μ) hR hpos, hf]
    exact integral_congr_ae (Filter.Eventually.of_forall fun x => Real.sq_sqrt (densG_pos hR hpos x).le)
  have g2 : ∫ x, g x ^ 2 ∂μ = 1 := by
    rw [← densD_integral (μ := μ) hR hpos, hg]
    exact integral_congr_ae (Filter.Eventually.of_forall fun x => Real.sq_sqrt (densD_pos hR hpos x).le)
  -- the integral of Jensen is the matrix element of the kernel between `f` and `g`
  obtain ⟨h, hh⟩ : ∃ h : X → ℝ, h = fun x => ∫ y, R x y * g y ∂μ := ⟨_, rfl⟩
  have gR : ∀ x y, |R x y * g y| ≤ C * √B₂ := fun x y => by rw [abs_mul]; exact mul_le_mul (hC x y) (gB y) (abs_nonneg _) ((abs_nonneg _).trans (hC x y))
  have hm : Measurable h := by
    rw [hh]
    exact MassGap.KernelPower.measurable_integral_right (F := fun x y => R x y * g y) (hR.mes.mul (gm.comp measurable_snd))
  have hB : ∀ x, |h x| ≤ C * √B₂ := fun x => by rw [hh]; exact MassGap.KernelPower.abs_integral_le (gR x)
  have hJ2 : ∫ z : X × X, √(dens μ R z.1 z.2 * (densG μ R z.1 * densD μ R z.2)) ∂(μ.prod μ) = (√(Noyau.hs μ R))⁻¹ * ∫ x, f x * h x ∂μ := by
    have e : ∀ z : X × X, √(dens μ R z.1 z.2 * (densG μ R z.1 * densD μ R z.2)) = (√(Noyau.hs μ R))⁻¹ * (f z.1 * (R z.1 z.2 * g z.2)) := fun z => by
      rw [Real.sqrt_mul (dens_pos hR hpos _ _).le, Real.sqrt_mul (densG_pos hR hpos _).le, hf, hg]
      unfold dens
      rw [Real.sqrt_div (sq_nonneg _), Real.sqrt_sq (hpos _ _).le]
      ring
    simp only [e]
    rw [integral_const_mul]
    congr 1
    have hint : Integrable (fun z : X × X => f z.1 * (R z.1 z.2 * g z.2)) (μ.prod μ) := by
      refine MassGap.KernelPower.integrable_of_bdd ((fm.comp measurable_fst).mul (hR.mes.mul (gm.comp measurable_snd))) (C := √B₁ * (C * √B₂)) fun z => ?_
      rw [abs_mul]
      exact mul_le_mul (fB _) (gR _ _) (abs_nonneg _) (Real.sqrt_nonneg _)
    rw [integral_prod _ hint, hh]
    simp only [integral_const_mul]
  have hCS : (∫ x, f x * h x ∂μ) ^ 2 ≤ D := by
    have h1 := MassGap.KernelPower.sq_integral_mul_le (ν := μ) (f := f) (g := h)
      (MassGap.KernelPower.integrable_of_bdd (fm.pow_const 2) (C := √B₁ ^ 2) fun x => by rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (fB x) 2)
      (MassGap.KernelPower.integrable_of_bdd (hm.pow_const 2) (C := (C * √B₂) ^ 2) fun x => by rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hB x) 2)
      (MassGap.KernelPower.integrable_of_bdd (fm.mul hm) (C := √B₁ * (C * √B₂)) fun x => by
        rw [abs_mul]; exact mul_le_mul (fB x) (hB x) (abs_nonneg _) (Real.sqrt_nonneg _))
    have h2 := hD g gm ⟨_, gB⟩
    rw [g2, mul_one] at h2
    rw [f2, one_mul] at h1
    refine h1.trans ?_
    rw [hh]
    exact h2
  -- conclusion
  rw [hJ2] at hJ
  have hs : 0 < √(Noyau.hs μ R) := Real.sqrt_pos.2 hZ0
  have h1 : √(Noyau.hs μ R) * Real.exp (-(I / 2)) ≤ ∫ x, f x * h x ∂μ := by
    have := mul_le_mul_of_nonneg_left hJ hs.le
    rwa [mul_inv_cancel_left₀ hs.ne'] at this
  have h2 : (√(Noyau.hs μ R) * Real.exp (-(I / 2))) ^ 2 ≤ D := (pow_le_pow_left₀ (by positivity) h1 2).trans hCS
  have h3 : (√(Noyau.hs μ R) * Real.exp (-(I / 2))) ^ 2 = Noyau.hs μ R * Real.exp (-I) := by
    rw [mul_pow, Real.sq_sqrt hZ0.le, ← Real.exp_nat_mul]
    congr 2
    push_cast
    ring
  rw [h3] at h2
  calc Noyau.hs μ R = Real.exp I * (Noyau.hs μ R * Real.exp (-I)) := by rw [mul_left_comm, ← Real.exp_add, add_neg_cancel, Real.exp_zero, mul_one]
    _ ≤ Real.exp I * D := mul_le_mul_of_nonneg_left h2 (Real.exp_pos _).le

/-! ### The powers of one kernel -/

/-- The iterates of a strictly positive bounded kernel are strictly positive. -/
theorem iter_pos {k : X → X → ℝ} (hk : Noyau.Borne k) (hpos : ∀ x y, 0 < k x y) (i : ℕ) : ∀ x y, 0 < Noyau.iter μ k i x y := by
  induction i with
  | zero => exact hpos
  | succ i ih =>
    intro x y
    have hI : MassGap.KernelPower.Bdd (Noyau.iter μ k i) := by rw [iter_eq_kernelPower]; exact (bdd_of_borne hk).iter i
    obtain ⟨C, hC⟩ := hk.borne
    obtain ⟨E, hE⟩ := hI.bdd
    change 0 < ∫ t, k x t * Noyau.iter μ k i t y ∂μ
    refine integral_pos_of_pos (MassGap.KernelPower.integrable_of_bdd (((bdd_of_borne hk).row x).mul (hI.col y)) (C := C * E) fun t => ?_) fun t => mul_pos (hpos x t) (ih t y)
    rw [abs_mul]
    exact mul_le_mul (hC x t) (hE t y) (abs_nonneg _) ((abs_nonneg _).trans (hC x t))

/-- If the square of the norm of the operator of `k` is at most `D`, that of its power `i + 1` is at most `D ^ (i + 1)`. -/
theorem iter_norm_le {k : X → X → ℝ} (hk : Noyau.Borne k) {D : ℝ} (hD0 : 0 ≤ D)
    (hD : ∀ g : X → ℝ, Measurable g → (∃ B : ℝ, ∀ x, |g x| ≤ B) → ∫ x, (∫ y, k x y * g y ∂μ) ^ 2 ∂μ ≤ D * ∫ x, g x ^ 2 ∂μ) (i : ℕ) :
    ∀ g : X → ℝ, Measurable g → (∃ B : ℝ, ∀ x, |g x| ≤ B) → ∫ x, (∫ y, Noyau.iter μ k i x y * g y ∂μ) ^ 2 ∂μ ≤ D ^ (i + 1) * ∫ x, g x ^ 2 ∂μ := by
  induction i with
  | zero => intro g hg hB; rw [zero_add, pow_one]; exact hD g hg hB
  | succ i ih =>
    intro g hg hB
    have hI : MassGap.KernelPower.Bdd (Noyau.iter μ k i) := by rw [iter_eq_kernelPower]; exact (bdd_of_borne hk).iter i
    obtain ⟨C, hC⟩ := hk.borne
    obtain ⟨E, hE⟩ := hI.bdd
    obtain ⟨B, hB'⟩ := hB
    obtain ⟨h, hh⟩ : ∃ h : X → ℝ, h = fun t => ∫ y, Noyau.iter μ k i t y * g y ∂μ := ⟨_, rfl⟩
    have hb : ∀ t y, |Noyau.iter μ k i t y * g y| ≤ E * B := fun t y => by
      rw [abs_mul]; exact mul_le_mul (hE t y) (hB' y) (abs_nonneg _) ((abs_nonneg _).trans (hE t y))
    have hm : Measurable h := by
      rw [hh]
      exact MassGap.KernelPower.measurable_integral_right (F := fun t y => Noyau.iter μ k i t y * g y) (hI.meas.mul (hg.comp measurable_snd))
    have hhB : ∀ t, |h t| ≤ E * B := fun t => by rw [hh]; exact MassGap.KernelPower.abs_integral_le (hb t)
    -- one more step of the operator
    have step : ∀ x, ∫ y, Noyau.iter μ k (i + 1) x y * g y ∂μ = ∫ t, k x t * h t ∂μ := fun x => by
      have hsw := MassGap.KernelPower.swap_bdd (μ := μ) (F := fun y t => k x t * (Noyau.iter μ k i t y * g y))
        ((((bdd_of_borne hk).row x).comp measurable_snd).mul ((hI.meas.comp measurable_swap).mul (hg.comp measurable_fst))) (C := C * (E * B)) fun y t => by
          rw [abs_mul]; exact mul_le_mul (hC x t) (hb t y) (abs_nonneg _) ((abs_nonneg _).trans (hC x t))
      calc ∫ y, Noyau.iter μ k (i + 1) x y * g y ∂μ = ∫ y, ∫ t, k x t * (Noyau.iter μ k i t y * g y) ∂μ ∂μ := by
            refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
            change (∫ t, k x t * Noyau.iter μ k i t y ∂μ) * g y = _
            rw [← integral_mul_const]
            exact integral_congr_ae (Filter.Eventually.of_forall fun t => mul_assoc _ _ _)
        _ = ∫ t, ∫ y, k x t * (Noyau.iter μ k i t y * g y) ∂μ ∂μ := hsw
        _ = _ := by rw [hh]; simp only [integral_const_mul]
    simp only [step]
    calc ∫ x, (∫ t, k x t * h t ∂μ) ^ 2 ∂μ ≤ D * ∫ x, h x ^ 2 ∂μ := hD h hm ⟨_, hhB⟩
      _ ≤ D * (D ^ (i + 1) * ∫ x, g x ^ 2 ∂μ) := by
        refine mul_le_mul_of_nonneg_left ?_ hD0
        rw [hh]
        exact ih g hg ⟨B, hB'⟩
      _ = _ := by ring

/-- **The abstract statement for the powers of one kernel.** `k > 0` is a bounded symmetric kernel on a probability space, `c` the eigenvalue of an eigenfunction `φ` with `|c|` equal to the norm of the operator
(`EstPropre`; such a pair exists for a continuous kernel on a compact space, `D4.ChaineHaar.existe_estPropre_norme`), and `L = i + 1`. If the pair `(x, y)` with the density `k^L (x,y)² / Tr k^(2L)` has a mutual
information at most `I`, then `Tr k^(2L) ≤ exp(I) c^(2L)`. -/
theorem cyc_le_of_information {k : X → X → ℝ} (hk : Noyau.Borne k) (hsym : ∀ x y, k x y = k y x) (hpos : ∀ x y, 0 < k x y) {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) (i : ℕ)
    {I : ℝ} (hI0 : 0 ≤ I) (hI : information (loiCarre μ (Noyau.iter μ k i)) ≤ ENNReal.ofReal I) : Noyau.cyc μ k (2 * (i + 1)) ≤ Real.exp I * c ^ (2 * (i + 1)) := by
  have hIb : Noyau.Borne (Noyau.iter μ k i) := by
    have := (bdd_of_borne hk).iter (μ := μ) i
    rw [← iter_eq_kernelPower] at this
    exact ⟨this.meas, this.bdd⟩
  rw [Noyau.cyc_pair μ hk hsym (i + 1) (by omega), Nat.add_sub_cancel, pow_mul]
  exact hs_le_of_information hIb (iter_pos hk hpos i) (iter_norm_le hk (sq_nonneg c) hφ.2.2.2.2.2 i) hI0 hI

/-- A lower bound of a kernel gives one for its iterates. -/
theorem iter_low {k : X → X → ℝ} (hk : Noyau.Borne k) {ε : ℝ} (hε : 0 < ε) (hlow : ∀ x y, ε ≤ k x y) (i : ℕ) : ∀ x y, ε ^ (i + 1) ≤ Noyau.iter μ k i x y := by
  induction i with
  | zero => intro x y; rw [zero_add, pow_one]; exact hlow x y
  | succ i ih =>
    intro x y
    have hI : MassGap.KernelPower.Bdd (Noyau.iter μ k i) := by rw [iter_eq_kernelPower]; exact (bdd_of_borne hk).iter i
    obtain ⟨C, hC⟩ := hk.borne
    obtain ⟨E, hE⟩ := hI.bdd
    have hint : Integrable (fun t => k x t * Noyau.iter μ k i t y) μ := MassGap.KernelPower.integrable_of_bdd (((bdd_of_borne hk).row x).mul (hI.col y)) (C := C * E) fun t => by
      rw [abs_mul]
      exact mul_le_mul (hC x t) (hE t y) (abs_nonneg _) ((abs_nonneg _).trans (hC x t))
    change ε ^ (i + 1 + 1) ≤ ∫ t, k x t * Noyau.iter μ k i t y ∂μ
    calc ε ^ (i + 1 + 1) = ∫ _ : X, ε * ε ^ (i + 1) ∂μ := by rw [integral_const, probReal_univ, one_smul, pow_succ']
      _ ≤ _ := integral_mono (integrable_const _) hint fun t => mul_le_mul (hlow x t) (ih t y) (pow_pos hε _).le (hε.le.trans (hlow x t))

/-- For the powers of a kernel between two positive constants the mutual information is finite. -/
theorem information_iter_ne_top {k : X → X → ℝ} (hk : Noyau.Borne k) {ε : ℝ} (hε : 0 < ε) (hlow : ∀ x y, ε ≤ k x y) (i : ℕ) : information (loiCarre μ (Noyau.iter μ k i)) ≠ ∞ := by
  have hI : MassGap.KernelPower.Bdd (Noyau.iter μ k i) := by rw [iter_eq_kernelPower]; exact (bdd_of_borne hk).iter i
  obtain ⟨E, hE⟩ := hI.bdd
  exact ne_top_of_le_ne_top ENNReal.ofReal_ne_top (information_loiCarre_le ⟨hI.meas, hI.bdd⟩ (pow_pos hε (i + 1)) (iter_low hk hε hlow i) fun x y => (le_abs_self _).trans (hE x y))

end Kernel

/-- **The abstract statement on a compact space, without hypothesis on the information.** `k > 0` is a continuous symmetric kernel on a compact space with a probability measure `μ`, and `|c|` is the norm of its operator
(`EstPropre`). For `L = i + 1`, let `I` be the mutual information of the pair with the density `k^L (x,y)² / Tr k^(2L)`. Then `I` is finite and `Tr k^(2L) ≤ exp(I) c^(2L)`: the ground state has at least the weight
`exp(-I)` in the trace. -/
theorem cyc_le_exp_information {X : Type*} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hc : Continuous (Function.uncurry k)) (hsym : ∀ x y, k x y = k y x) (hpos : ∀ x y, 0 < k x y) {φ : X → ℝ} {c : ℝ} (hφ : Noyau.EstPropre μ k φ c) (i : ℕ) :
    information (loiCarre μ (Noyau.iter μ k i)) ≠ ∞ ∧ Noyau.cyc μ k (2 * (i + 1)) ≤ Real.exp (information (loiCarre μ (Noyau.iter μ k i))).toReal * c ^ (2 * (i + 1)) := by
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  obtain ⟨C, hC⟩ := (isCompact_range hc.norm).bddAbove
  obtain ⟨ε, hε, hlow⟩ := minore_noyau_compact hc hpos
  have hk : Noyau.Borne k := ⟨hc.measurable, C, fun x y => hC (Set.mem_range_self (x, y))⟩
  have hfin := information_iter_ne_top (μ := μ) hk hε hlow i
  exact ⟨hfin, cyc_le_of_information hk hsym hpos hφ i ENNReal.toReal_nonneg (ENNReal.ofReal_toReal hfin).ge⟩

/-! ## A law from its integrals -/

/-- Two finite measures with densities `w` and `r`: if `∫ f(T ω) w(ω) dν = ∫ f(z) r(z) dη` for every bounded measurable `f`, then `T` carries the first to the second. -/
theorem map_density_eq {Ω E : Type*} [MeasurableSpace Ω] [MeasurableSpace E] {ν : Measure Ω} {η : Measure E} {w : Ω → ℝ} {r : E → ℝ} (iw : Integrable w ν) (hw0 : ∀ ω, 0 ≤ w ω)
    (ir : Integrable r η) (hr0 : ∀ z, 0 ≤ r z) {T : Ω → E} (hT : Measurable T)
    (h : ∀ f : E → ℝ, Measurable f → (∃ B : ℝ, ∀ z, |f z| ≤ B) → ∫ ω, f (T ω) * w ω ∂ν = ∫ z, f z * r z ∂η) :
    (ν.withDensity fun ω => ENNReal.ofReal (w ω)).map T = η.withDensity fun z => ENNReal.ofReal (r z) := by
  ext S hS
  have hT' : MeasurableSet (T ⁻¹' S) := hT hS
  rw [Measure.map_apply hT hS, withDensity_apply _ hT', withDensity_apply _ hS, ← ofReal_integral_eq_lintegral_ofReal iw.integrableOn (Filter.Eventually.of_forall hw0),
    ← ofReal_integral_eq_lintegral_ofReal ir.integrableOn (Filter.Eventually.of_forall hr0)]
  congr 1
  have h1 := h (S.indicator fun _ => 1) (measurable_const.indicator hS) ⟨1, fun z => by by_cases hz : z ∈ S <;> simp [hz]⟩
  have e1 : ∀ ω, S.indicator (fun _ => (1 : ℝ)) (T ω) * w ω = (T ⁻¹' S).indicator w ω := fun ω => by by_cases hω : T ω ∈ S <;> simp [hω]
  have e2 : ∀ z, S.indicator (fun _ => (1 : ℝ)) z * r z = S.indicator r z := fun z => by by_cases hz : z ∈ S <;> simp [hz]
  simp only [e1, e2] at h1
  rwa [integral_indicator hT', integral_indicator hS] at h1

/-! ## The two sections of the periodic box -/

section Sections

open D4.Limite4D.Cylindre D4.NuitHaarTordu D4.AubeFlux

variable {a b c d : ℕ}

/-- The fields of the section at the time `t`: the links of the three space axes. -/
def coupe (t : Fin d) (U : Champ a b c d) : Etat a b c := fun e => U (lienSpatial e t)

theorem coupe_measurable (t : Fin d) : Measurable (coupe (a := a) (b := b) (c := c) t) := measurable_pi_iff.2 fun e => measurable_pi_apply (lienSpatial e t)

theorem coupe_champ (t : Fin d) (p : Chemin a b c d) : coupe t (champ p) = (p t).1 := by
  funext e
  exact configDe_spatial (fun i => (p i).1) (fun i => (p i).2) e t

/-- The Wilson probability measure on the fields of the box `a × b × c × d` (time of length `d`), in unit quaternions: the weight `exp (β ∑ Re U_p)` divided by its integral `ZHaar`. -/
def mesWilson (β : ℝ) (a b c d : ℕ) : Measure (Champ a b c d) :=
  (ENNReal.ofReal (ZHaar β a b c d))⁻¹ • (mesChamp a b c d).withDensity fun U => ENNReal.ofReal (poids4 (WilsonQuat.wilsonW β) a b c d U)

/-- The joint law of the fields of the two sections at the times `s` and `t`. -/
def loiSections (β : ℝ) (a b c : ℕ) {d : ℕ} (s t : Fin d) : Measure (Etat a b c × Etat a b c) := (mesWilson β a b c d).map fun U => (coupe s U, coupe t U)

theorem poids4_pos (β : ℝ) (a b c d : ℕ) (U : Champ a b c d) : 0 < poids4 (WilsonQuat.wilsonW β) a b c d U := by
  unfold poids4
  exact Finset.prod_pos fun _ _ => Real.exp_pos _

theorem poids4_integrable (β : ℝ) (a b c d : ℕ) : Integrable (poids4 (WilsonQuat.wilsonW β) a b c d) (mesChamp a b c d) := by
  have hc : Continuous (poids4 (WilsonQuat.wilsonW β) a b c d) := continuous_poidsGen (pas4 a b c d) β
  exact hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- The Wilson measure has mass 1. -/
instance mesWilson_isProbability (β : ℝ) (a b c d : ℕ) : IsProbabilityMeasure (mesWilson β a b c d) := by
  constructor
  unfold mesWilson
  rw [Measure.smul_apply, withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ,
    ← ofReal_integral_eq_lintegral_ofReal (poids4_integrable β a b c d) (Filter.Eventually.of_forall fun U => (poids4_pos β a b c d U).le), smul_eq_mul]
  exact ENNReal.inv_mul_cancel (ENNReal.ofReal_pos.2 (ZHaar_pos β a b c d)).ne' ENNReal.ofReal_ne_top

/-- The joint law of two sections has mass 1. -/
instance loiSections_isProbability (β : ℝ) (a b c : ℕ) {d : ℕ} (s t : Fin d) : IsProbabilityMeasure (loiSections β a b c s t) :=
  (Measure.isProbabilityMeasure_map_iff ((coupe_measurable s).prodMk (coupe_measurable t)).aemeasurable).2 inferInstance

/-- **The two arcs of the circle.** The integral of a function of the two sections at the times `0` and `l + 1` against the Wilson weight of the box of time length `(l+1) + (l+1)` is the integral of this function
against the square of the kernel of `l + 1` steps. -/
theorem integral_deux_sections (β : ℝ) (a b c l : ℕ) {f : Etat a b c × Etat a b c → ℝ} (hf : Measurable f) (hB : ∃ B : ℝ, ∀ z, |f z| ≤ B) :
    ∫ U, f (coupe (Fin.castAdd (l + 1) (0 : Fin (l + 1))) U, coupe (Fin.natAdd (l + 1) (0 : Fin (l + 1))) U) * poids4 (WilsonQuat.wilsonW β) a b c (l + 1 + (l + 1)) U ∂mesChamp a b c (l + 1 + (l + 1)) =
      ∫ x, ∫ y, f (x, y) * Noyau.iter (mesTranche a b c) (noyauT β a b c) l x y ^ 2 ∂mesTranche a b c ∂mesTranche a b c := by
  have hk := noyauT_borne β a b c
  have hsym := noyauT_symm β a b c
  set μ := mesTranche a b c with hμ
  set k := noyauT β a b c with hkdef
  let A : Champ a b c (l + 1 + (l + 1)) → ℝ := fun U => f (coupe (Fin.castAdd (l + 1) (0 : Fin (l + 1))) U, coupe (Fin.natAdd (l + 1) (0 : Fin (l + 1))) U)
  have hA : MB A := by
    obtain ⟨B, hB⟩ := hB
    exact ⟨hf.comp ((coupe_measurable _).prodMk (coupe_measurable _)), B, fun U => hB _⟩
  let F : Cyl (Etat a b c) (Temps a b c) (l + 1) := fun p z => f (premier p, z)
  have hloc : ∀ p : Chemin a b c (l + 1), ∀ q : Chemin a b c (l + 1), A (champ (Fin.append p q)) = F p (premier q) := fun p q => by
    change f (coupe _ (champ (Fin.append p q)), coupe _ (champ (Fin.append p q))) = f ((p 0).1, (q 0).1)
    rw [coupe_champ, coupe_champ, Fin.append_left, Fin.append_right]
  have h1 := (numerateur_cycle β hA.mes).trans (cycle_insere μ (pas_haar β a b c) (n := l) (m := l) (F := F) (mb_pull hA (champ_mp _ _ _ _).measurable) hloc)
  refine h1.trans ?_
  rw [D4.Limite4D.insere, ite_eq_right (Nat.succ_ne_zero _)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  have h2 : noyau μ (mesTemps a b c) (poidsPas β) F x y = f (x, y) * Noyau.iter μ k l x y := by
    unfold noyau
    have e : ∀ p : IntArc (Etat a b c) (Temps a b c) l, F (arc x p) y * chemin (poidsPas β) (arc x p) y = f (x, y) * chemin (poidsPas β) (arc x p) y := fun p => by
      change f (premier (arc x p), y) * _ = _
      rw [premier_arc]
    simp only [e]
    rw [integral_const_mul, chemin_int μ (pas_haar β a b c) l x y]
    rfl
  change noyau μ (mesTemps a b c) (poidsPas β) F x y * Noyau.iter μ k l y x = f (x, y) * Noyau.iter μ k l x y ^ 2
  rw [h2, D4.Limite4D.Traversee.iter_sym μ hk hsym l y x]
  ring

/-- **The joint law of the two opposite sections.** In a box of even time length `d = 2 (l + 1)`, the fields of the sections at the times `0` and `l + 1`, under the Wilson measure, have the density
`K^(l+1) (x,y)² / Z` with respect to the product of the Haar measures, where `K` is the kernel of the transfer operator and `Z` the integral of `K^(l+1) (x,y)²`. -/
theorem loiSections_eq (β : ℝ) (a b c l : ℕ) :
    loiSections β a b c (Fin.castAdd (l + 1) (0 : Fin (l + 1))) (Fin.natAdd (l + 1) (0 : Fin (l + 1))) = loiCarre (mesTranche a b c) (Noyau.iter (mesTranche a b c) (noyauT β a b c) l) := by
  have hk := noyauT_borne β a b c
  have hsym := noyauT_symm β a b c
  have hZ : ZHaar β a b c (l + 1 + (l + 1)) = Noyau.hs (mesTranche a b c) (Noyau.iter (mesTranche a b c) (noyauT β a b c) l) := by
    rw [ZHaar_cyc, ← two_mul, Noyau.cyc_pair _ hk hsym (l + 1) (by omega), Nat.add_sub_cancel]
  have hZ0 := ZHaar_pos β a b c (l + 1 + (l + 1))
  set R := Noyau.iter (mesTranche a b c) (noyauT β a b c) l with hR
  have hRb : MassGap.KernelPower.Bdd R := by rw [hR, iter_eq_kernelPower]; exact (bdd_of_borne hk).iter l
  obtain ⟨C, hC⟩ := hRb.bdd
  have hw : ∀ U, 0 ≤ poids4 (WilsonQuat.wilsonW β) a b c (l + 1 + (l + 1)) U := fun U => (poids4_pos β a b c _ U).le
  have iR : Integrable (fun z : Etat a b c × Etat a b c => R z.1 z.2 ^ 2) ((mesTranche a b c).prod (mesTranche a b c)) :=
    MassGap.KernelPower.integrable_of_bdd (hRb.meas.pow_const 2) (C := C ^ 2) fun z => by rw [abs_pow]; exact pow_le_pow_left₀ (abs_nonneg _) (hC z.1 z.2) 2
  have hT : Measurable fun U : Champ a b c (l + 1 + (l + 1)) => (coupe (Fin.castAdd (l + 1) (0 : Fin (l + 1))) U, coupe (Fin.natAdd (l + 1) (0 : Fin (l + 1))) U) :=
    (coupe_measurable _).prodMk (coupe_measurable _)
  have hmap := map_density_eq (poids4_integrable β a b c (l + 1 + (l + 1))) hw iR (fun z => sq_nonneg _) hT fun f hf hB => by
    obtain ⟨B, hB⟩ := hB
    rw [integral_deux_sections β a b c l hf ⟨B, hB⟩, integral_prod]
    refine MassGap.KernelPower.integrable_of_bdd (hf.mul (hRb.meas.pow_const 2)) (C := B * C ^ 2) fun z => ?_
    rw [abs_mul, abs_pow]
    exact mul_le_mul (hB z) (pow_le_pow_left₀ (abs_nonneg _) (hC z.1 z.2) 2) (by positivity) ((abs_nonneg _).trans (hB z))
  have hm : Measurable fun z : Etat a b c × Etat a b c => ENNReal.ofReal (R z.1 z.2 ^ 2) := Measurable.ennreal_ofReal (hRb.meas.pow_const 2)
  unfold loiSections mesWilson loiCarre
  rw [Measure.map_smul _ hT.aemeasurable, hmap, ← hZ, ← withDensity_smul _ hm]
  congr 1
  funext z
  rw [Pi.smul_apply, smul_eq_mul, ← ENNReal.ofReal_inv_of_pos hZ0, ← ENNReal.ofReal_mul (inv_nonneg.2 hZ0.le), div_eq_inv_mul]

/-- The same, with the times written `0` and `d / 2`. -/
theorem loiSections_moitie (β : ℝ) (a b c : ℕ) {d l : ℕ} (hd : d = l + 1 + (l + 1)) (h0 : 0 < d) (h1 : d / 2 < d) :
    loiSections β a b c (⟨0, h0⟩ : Fin d) ⟨d / 2, h1⟩ = loiCarre (mesTranche a b c) (Noyau.iter (mesTranche a b c) (noyauT β a b c) l) := by
  subst hd
  have e0 : (⟨0, h0⟩ : Fin (l + 1 + (l + 1))) = Fin.castAdd (l + 1) (0 : Fin (l + 1)) := Fin.ext rfl
  have e1 : (⟨(l + 1 + (l + 1)) / 2, h1⟩ : Fin (l + 1 + (l + 1))) = Fin.natAdd (l + 1) (0 : Fin (l + 1)) := Fin.ext (by
    change (l + 1 + (l + 1)) / 2 = l + 1 + 0
    omega)
  rw [e0, e1]
  exact loiSections_eq β a b c l

/-! ## One box, for SU(2) in four dimensions -/

/-- `exp 0.0247 ≤ 1 + 0.1582²` (`1.0250076 < 1.0250272`), from four terms of the exponential series. -/
theorem exp_seuil : Real.exp 0.0247 ≤ 1 + 0.1582 ^ 2 := by
  refine (Real.exp_bound' (by norm_num) (by norm_num) (n := 4) (by norm_num)).trans ?_
  norm_num [Finset.sum_range_succ, Nat.factorial]

/-- **From the memory to the ground state.** If the mutual information of the two sections at the times `0` and `d / 2` of the box `a × b × c × d` (`d` even) is at most `I`, then `Z(a,b,c,d) ≤ exp(I) c ^ d`,
where `c` is the eigenvalue of the ground state of the transfer operator on the section `a × b × c`. -/
theorem ZHaar_le_of_information (β : ℝ) (a b c : ℕ) {d : ℕ} (hd : Even d) (h0 : 0 < d) {φ : Etat a b c → ℝ} {e : ℝ} (hφ : Noyau.EstPropre (mesTranche a b c) (noyauT β a b c) φ e) {I : ℝ} (hI0 : 0 ≤ I)
    (hI : information (loiSections β a b c (⟨0, h0⟩ : Fin d) ⟨d / 2, Nat.div_lt_self h0 one_lt_two⟩) ≤ ENNReal.ofReal I) : ZHaar β a b c d ≤ Real.exp I * e ^ d := by
  obtain ⟨m, hm⟩ := hd
  obtain ⟨l, rfl⟩ : ∃ l, m = l + 1 := ⟨m - 1, by omega⟩
  rw [loiSections_moitie β a b c hm] at hI
  have h := cyc_le_of_information (noyauT_borne β a b c) (noyauT_symm β a b c) (noyauT_pos β a b c) hφ l hI0 hI
  rwa [two_mul, ← hm, ← ZHaar_cyc] at h

/-- **The same without hypothesis**: the mutual information `I` of the two sections is finite for every `β` and every box of even time length `d > 0`, and `Z(a,b,c,d) ≤ exp(I) c ^ d`. So the test on `I` below is
an inequality between two real numbers. -/
theorem ZHaar_le_exp_information (β : ℝ) (a b c : ℕ) {d : ℕ} (hd : Even d) (h0 : 0 < d) {φ : Etat a b c → ℝ} {e : ℝ} (hφ : Noyau.EstPropre (mesTranche a b c) (noyauT β a b c) φ e) :
    information (loiSections β a b c (⟨0, h0⟩ : Fin d) ⟨d / 2, Nat.div_lt_self h0 one_lt_two⟩) ≠ ∞ ∧
      ZHaar β a b c d ≤ Real.exp (information (loiSections β a b c (⟨0, h0⟩ : Fin d) ⟨d / 2, Nat.div_lt_self h0 one_lt_two⟩)).toReal * e ^ d := by
  have hfin : information (loiSections β a b c (⟨0, h0⟩ : Fin d) ⟨d / 2, Nat.div_lt_self h0 one_lt_two⟩) ≠ ∞ := by
    obtain ⟨m, hm⟩ := hd
    obtain ⟨l, rfl⟩ : ∃ l, m = l + 1 := ⟨m - 1, by omega⟩
    obtain ⟨ε, hε, hlow⟩ := noyauT_minore β a b c
    rw [loiSections_moitie β a b c hm]
    exact information_iter_ne_top (noyauT_borne β a b c) hε hlow l
  exact ⟨hfin, ZHaar_le_of_information β a b c hd h0 hφ ENNReal.toReal_nonneg (ENNReal.ofReal_toReal hfin).ge⟩

/-- **One box and its memory, for SU(2) in four dimensions, on the lattice, at fixed `β ≥ 0`.** `n` is a positive multiple of 4. If the mutual information of the fields of the two sections at the times `0` and
`n / 2`, in the box `(2n)³ × n` with the Wilson measure, is at most `0.0247` nat, then the three conclusions hold at the same `β`: the gap `1 / (5 n)`, one limit, and the area law. The hypothesis is not proved
here. -/
theorem une_boite_memoire {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n)
    (hI : information (loiSections β (2 * n) (2 * n) (2 * n) (⟨0, hn⟩ : Fin n) ⟨n / 2, Nat.div_lt_self hn one_lt_two⟩) ≤ ENNReal.ofReal 0.0247) : Conclusions β n := by
  obtain ⟨C, hC0, hkb, φ, c, hφ, -⟩ := existe_estPropre_norme (mesTranche (2 * n) (2 * n) (2 * n)) (noyauT_continu β _ _ _) (noyauT_symm β _ _ _) (noyauT_pos β _ _ _)
  have hc := (signe_estPropre_SU2Haar β _ _ _ hφ).1
  have hev : Even n := even_iff_two_dvd.2 (dvd_trans (by norm_num) h4)
  refine entree_valeur_propre hβ hn h4 hφ ((ZHaar_le_of_information β _ _ _ hev hn hφ (by norm_num) hI).trans ?_)
  exact mul_le_mul_of_nonneg_right exp_seuil (pow_pos hc n).le

end Sections

end Grand

#print axioms Grand.hs_le_of_information
#print axioms Grand.cyc_le_of_information
#print axioms Grand.cyc_le_exp_information
#print axioms Grand.loiSections_eq
#print axioms Grand.ZHaar_le_exp_information
#print axioms Grand.une_boite_memoire
