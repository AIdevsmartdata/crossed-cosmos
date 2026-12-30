import NuitHistoireChaine

/-!
For disjoint cones the joint observation law on an arbitrary finite
family of tiles is the product of its one-tile laws. Each step uses the
exact fine footprint of the branches, including both endpoints of each
tested edge. Readings are local gauge-invariant measurable maps.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Chain
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open YM.Next.UVStress YM.Cells
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 2300000
set_option maxRecDepth 8192
variable {H : YM.RG.History G81} {i j J h : ℕ} {ι X : Type*} [MeasurableSpace X]

abbrev Sites (H : YM.RG.History G81) (j : ℕ) := Set (Site (H.S.side j 0))

structure Cones (H : YM.RG.History G81) (h J : ℕ) (ι : Type*) where
  region : ∀ j, ι → Sites H j
  covers : ∀ j, h ≤ j → j < J → ∀ t,
    shadow (H.levels.clock.op j 0) (region j t) ⊆ region (j+1) t
  apart : ∀ j, h ≤ j → j < J → Pairwise (Disjoint on region j)

namespace Cones
variable (C : Cones H h J ι)

theorem propagate {t : ι} {F : fields H h → ℂ}
    (hF : Interior (C.region h t) F) (hi : h ≤ i) (hi' : i ≤ J) :
    Interior (C.region i t) (travelUp H J hi F) := by
  induction i, hi using Nat.le_induction with
  | base => rwa [travelUp_self]
  | succ i hi ih =>
    rw [travelUp_succ H J hi]
    have hiJ : i < J := hi'
    exact (through (H.levels.clock.op i 0) (H.levels.blocks i 0).branches _
      (ih hiJ.le)).enlarges (C.covers i hi hiJ t)

theorem product [Fintype ι] {F : ι → fields H h → ℂ}
    (hF : ∀ t, Interior (C.region h t) (F t)) (hi : h ≤ i) (hi' : i ≤ J) :
    travelUp H J hi (fun v => ∏ t, F t v) =
      fun U => ∏ t, travelUp H J hi (F t) U := by
  induction i, hi using Nat.le_induction with
  | base => simp
  | succ i hi ih =>
    have hiJ : i < J := hi'
    simp_rw [travelUp_succ H J hi, ih hiJ.le]
    exact back_packs (H.levels.clock.op i 0) _ Finset.univ (C.region i)
      (fun t => travelUp H J hi (F t)) (fun _ _ _ _ ht => C.apart i hi hiJ ht)
      (fun t _ => C.propagate (hF t) hi hiJ.le) (H.levels.blocks i 0).branches

def test (f : fields H h → X) (A : Set X) (u : fields H h) : ℂ :=
  (f ⁻¹' A).indicator (fun _ => 1) u

/-- Only the measured outputs are required to be gauge invariant and
local. The raw input variables may include a frame. -/
structure Reads (f : ι → fields H h → X) : Prop where
  measurable : ∀ t, Measurable (f t)
  inside : ∀ t {A : Set X}, MeasurableSet A → Interior (C.region h t) (test (f t) A)

variable {C} {f : ι → fields H h → X}

private lemma indicator_integral {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω)
    [IsProbabilityMeasure μ] {A : Set Ω} (hA : MeasurableSet A) :
    (∫ x, A.indicator (fun _ => (1 : ℂ)) x ∂μ) = (μ.real A : ℂ) := by
  rw [integral_indicator hA, setIntegral_const]
  simp

theorem read_one (hh : h ≤ J) (U : fields H J) (g : fields H h → X)
    (hg : Measurable g) {A : Set X} (hA : MeasurableSet A) :
    ((((complete H J).κ U).map (fun u => g (u h))).real A : ℂ) =
      travelUp H J hh (test g A) U := by
  letI := (complete H J).kernel U
  have he : Envelope (test g A) :=
    ⟨measurable_const.indicator (hg hA),1,fun v => by unfold test Set.indicator; split <;> simp⟩
  have hm : Measurable (fun u : State H => g (u h)) := hg.comp (measurable_pi_apply h)
  rw [← complete_integral hh U he,measureReal_def,Measure.map_apply hm hA]
  exact (indicator_integral ((complete H J).κ U) (hm hA)).symm

omit [MeasurableSpace X] in
private lemma pointwise [Fintype ι] (f : ι → fields H h → X) (A : ι → Set X)
    (u : fields H h) :
    ((fun x t => f t x) ⁻¹' Set.pi Set.univ A).indicator (fun _ => (1 : ℂ)) u =
      ∏ t, test (f t) (A t) u := by
  classical
  by_cases hu : ∀ t, f t u ∈ A t
  · rw [Set.indicator_of_mem (by exact fun t _ => hu t)]
    symm
    exact Finset.prod_eq_one fun t _ => by simp [test,hu t]
  · push Not at hu
    obtain ⟨t,ht⟩ := hu
    have hn : u ∉ ((fun x t => f t x) ⁻¹' Set.pi Set.univ A) :=
      fun hs => ht (hs t (Set.mem_univ _))
    rw [Set.indicator_of_notMem hn]
    symm
    exact Finset.prod_eq_zero (Finset.mem_univ t) (by simp [test,ht])

theorem Reads.joint [Fintype ι] (hr : C.Reads f) (hh : h ≤ J) (U : fields H J) :
    Measure.map (fun u : State H => fun t => f t (u h)) ((complete H J).κ U) =
      Measure.pi (fun t => Measure.map (fun u : State H => f t (u h)) ((complete H J).κ U)) := by
  let μ := (complete H J).κ U
  letI : IsProbabilityMeasure μ := (complete H J).kernel U
  have hm : Measurable (fun u : fields H h => fun t => f t u) :=
    measurable_pi_lambda _ hr.measurable
  have hμ (t : ι) : IsProbabilityMeasure (μ.map (fun u => f t (u h))) := by
    constructor
    have hm' : Measurable (fun u : State H => f t (u h)) := (hr.measurable t).comp (measurable_pi_apply h)
    rw [Measure.map_apply hm' MeasurableSet.univ,
      Set.preimage_univ, measure_univ]
  letI : ∀ t, IsProbabilityMeasure (μ.map (fun u => f t (u h))) := hμ
  refine (Measure.pi_eq (μ := fun t => μ.map (fun u => f t (u h))) fun A hA => ?_).symm
  have ha := MeasurableSet.univ_pi hA
  have hb := hm ha
  have he : Envelope (fun x => ∏ t, test (f t) (A t) x) := by
    simp_rw [← pointwise f A]
    exact ⟨measurable_const.indicator hb,1,fun x => by unfold Set.indicator; split <;> simp⟩
  have hint := complete_integral hh U he
  rw [C.product (fun t => hr.inside t (hA t)) hh le_rfl] at hint
  simp_rw [← read_one hh U _ (hr.measurable _) (hA _), ← pointwise f A] at hint
  rw [← Complex.ofReal_prod] at hint
  have heq := Complex.ofReal_injective
    ((indicator_integral μ (measurable_pi_apply h hb)).symm.trans hint)
  have hm' : Measurable (fun u : State H => fun t => f t (u h)) := hm.comp (measurable_pi_apply h)
  rw [Measure.map_apply hm' ha]
  apply ENNReal.toReal_eq_toReal_iff' (measure_ne_top μ _)
    (ENNReal.prod_ne_top fun t _ => measure_ne_top _ _) |>.mp
  rw [ENNReal.toReal_prod]
  exact heq

#print axioms Reads.joint
end Cones
end Disk.Engine.Chain
