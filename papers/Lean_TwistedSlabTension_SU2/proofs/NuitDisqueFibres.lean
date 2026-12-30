import Mathlib

/-!
Product integration with finitely many disjoint fibers, each of the
same positive mass. The outer measure counts the fibers separately.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Fibres
open MeasureTheory
open scoped ENNReal
set_option maxHeartbeats 650000

variable {X Y R V I : Type*} [MeasurableSpace X] [MeasurableSpace Y]
    [MeasurableSpace R] [MeasurableSpace V] [Fintype I]

structure Data (dx : Measure X) (dy : Measure Y) (A : Set X)
    (dr : Measure R) (dv : Measure V) (w : ℝ≥0∞) (I : Type*) where
  fiber : I → Set X
  mf : ∀ i, MeasurableSet (fiber i)
  union : A = ⋃ i, fiber i
  disjoint : Pairwise (Function.onFun Disjoint fiber)
  build : I → Y → X
  mb : ∀ i, Measurable (build i)
  factor : ∀ i, dx.restrict (fiber i) = w • dy.map (build i)
  label : R → I
  slot : ∀ i, MeasurableSet {r | label r = i}
  links : R × V → Y
  meas : Measurable links
  preserves : ∀ i, MeasurePreserving links
    ((dr.prod dv).restrict {p | label p.1 = i}) dy

variable {dr : Measure R} {dv : Measure V} {dx : Measure X} {dy : Measure Y}
    {A : Set X} {w : ℝ≥0∞}
namespace Data
variable (c : Data dx dy A dr dv w I)

def join (p : R × V) : X := c.build (c.label p.1) (c.links p)
def piece (i : I) : Set (R × V) := {p | c.label p.1 = i}

omit [Fintype I] in
lemma piece_meas (i : I) : MeasurableSet (c.piece i) :=
  measurable_fst (c.slot i)

omit [Fintype I] in
lemma preimage (B : Set X) :
    c.join ⁻¹' B = ⋃ i, (c.links ⁻¹' (c.build i ⁻¹' B)) ∩ c.piece i := by
  ext p
  constructor
  · intro hp; exact Set.mem_iUnion.mpr ⟨c.label p.1,hp,rfl⟩
  · intro hp
    obtain ⟨i,hv,he⟩ := Set.mem_iUnion.mp hp
    change c.label p.1 = i at he
    subst i
    exact hv

lemma join_meas : Measurable c.join := by
  intro B hB
  rw [c.preimage B]
  exact MeasurableSet.iUnion fun i =>
    (c.meas (c.mb i hB)).inter (c.piece_meas i)

lemma sector : dx.restrict A = w • (dr.prod dv).map c.join := by
  ext B hB
  rw [Measure.restrict_apply hB]
  conv_lhs => rw [c.union]
  rw [Set.inter_iUnion, measure_iUnion,
    tsum_fintype, Measure.smul_apply, smul_eq_mul, Measure.map_apply c.join_meas hB,
    c.preimage B, measure_iUnion, tsum_fintype, Finset.mul_sum]
  · refine Finset.sum_congr rfl fun i _ => ?_
    have hf := c.mb i hB
    have hu := c.meas hf
    have he := (c.preserves i).measure_preimage hf.nullMeasurableSet
    rw [← Measure.restrict_apply hB, c.factor i, Measure.smul_apply,
      smul_eq_mul, Measure.map_apply (c.mb i) hB, ← Measure.restrict_apply hu]
    exact congrArg (w * ·) he.symm
  · intro i j hne
    exact Set.disjoint_left.mpr fun p hp hp' =>
      hne (Eq.trans (show c.label p.1 = i from hp.2).symm hp'.2)
  · exact fun i => (c.meas (c.mb i hB)).inter (c.piece_meas i)
  · exact fun i j h => (c.disjoint h).mono Set.inter_subset_right Set.inter_subset_right
  · exact fun i => hB.inter (c.mf i)

lemma haar [IsFiniteMeasure dr] [IsFiniteMeasure dv] (f : X → ℝ)
    (hp : w ≠ 0) (ht : w ≠ ⊤) (hi : Integrable f dx) :
    (∫ U in A, f U ∂dx) = w.toReal * ∫ r, ∫ v, f (c.join (r,v)) ∂dv ∂dr := by
  have hi' := hi.integrableOn (s := A)
  unfold IntegrableOn at hi'
  rw [c.sector] at hi'
  have hg := (integrable_smul_measure hp ht).mp hi'
  have hf := (integrable_map_measure hg.aestronglyMeasurable c.join_meas.aemeasurable).mp hg
  rw [c.sector, integral_smul_measure, smul_eq_mul,
    integral_map c.join_meas.aemeasurable hg.aestronglyMeasurable, integral_prod (fun p => f (c.join p)) hf]

#print axioms haar
end Data
end Disk.Fibres
