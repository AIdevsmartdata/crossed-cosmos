import NuitDisqueTransitions

/-!
A concrete kernel on the product of all level fields. Starting at the
Wilson field at J, build a path by applying each density once from J−1
down to coordinate 0. Above J the path is padded by the identity.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Chain
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

variable {H : YM.RG.History G81} {i j J : ℕ}

abbrev start (H : YM.RG.History G81) (J : ℕ) :=
  YM.Wilson.law G81 (H.S.side J 0) (H.β J 0 J)

structure Segment (H : YM.RG.History G81) (J i : ℕ) where
  ν : Measure (State H)
  prob : IsProbabilityMeasure ν
  κ : fields H J → Measure (State H)
  meas : Measurable κ
  kernel : ∀ U, IsProbabilityMeasure (κ U)
  fine : ν.map (fun u => u J) = start H J
  restrict : ∀ A : Set (fields H J), MeasurableSet A →
    ν.restrict (hit H J A) = ((start H J).restrict A).bind κ
  pairs : ∀ j, i ≤ j → j < J → Adjacent ν J j

lemma bind_prob {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
    (μ : Measure X) [IsProbabilityMeasure μ] (k : X → Measure Y)
    (hk : Measurable k) [∀ x, IsProbabilityMeasure (k x)] :
    IsProbabilityMeasure (μ.bind k) := by
  constructor
  rw [Measure.bind_apply MeasurableSet.univ hk.aemeasurable]
  simp

def first (H : YM.RG.History G81) (J : ℕ) : Segment H J J := by
  let f := put (H := H) J (fun _ => 1)
  have hf : Measurable f := put_fixed _ _
  let κ := fun U => Measure.dirac (f U)
  have hk : Measurable κ := Measure.measurable_dirac.comp hf
  let μ := start H J
  letI : IsProbabilityMeasure μ := by unfold μ start; infer_instance
  have he (A : Set (fields H J)) : f ⁻¹' hit H J A = A := by
    ext U; simp [f, hit, put]
  refine {
    ν := μ.map f
    prob := ⟨by rw [Measure.map_apply hf MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
    κ := κ
    meas := hk
    kernel := fun U => inferInstanceAs (IsProbabilityMeasure (Measure.dirac (f U)))
    fine := ?_
    restrict := ?_
    pairs := by intro j h h'; omega }
  · ext A hA
    rw [Measure.map_apply (measurable_pi_apply J) hA,
      Measure.map_apply hf (measurable_pi_apply J hA), he]
  · intro A hA
    ext B hB
    rw [Measure.restrict_apply hB, Measure.map_apply hf (hB.inter (measurable_pi_apply _ hA)),
      Set.preimage_inter, he, Measure.bind_apply hB hk.aemeasurable]
    change μ (f ⁻¹' B ∩ A) = ∫⁻ U in A, Measure.dirac (f U) B ∂μ
    simp_rw [Measure.dirac_apply' _ hB]
    change μ (f ⁻¹' B ∩ A) = ∫⁻ U in A, (f ⁻¹' B).indicator (fun _ => (1:ℝ≥0∞)) U ∂μ
    rw [lintegral_indicator (hf hB), setLIntegral_one, Measure.restrict_apply (hf hB)]

def next (C : Segment H J (i+1)) (h : i < J) : Segment H J i := by
  letI : IsProbabilityMeasure C.ν := C.prob
  let k := move H J i
  have hk : Measurable k := move_meas _ _ _
  letI : ∀ u, IsProbabilityMeasure (k u) := move_prob _ _ _
  refine {
    ν := C.ν.bind k
    prob := bind_prob C.ν k hk
    κ := fun U => (C.κ U).bind k
    meas := (Measure.measurable_bind' hk).comp C.meas
    kernel := fun U => by
      letI := C.kernel U
      exact bind_prob (C.κ U) k hk
    fine := (same_map C.ν h.ne).trans C.fine
    restrict := ?_
    pairs := ?_ }
  · intro A hA
    rw [show (C.ν.bind k).restrict (hit H J A) = _ from
      stabilize (J := J) C.ν (measurable_pi_apply J hA) (stable_hit h.ne A),
      C.restrict A hA, Measure.bind_bind C.meas.aemeasurable hk.aemeasurable]
  · intro j hij hj
    rcases Nat.eq_or_lt_of_le hij with rfl | hij
    · exact make C.ν J i
    · exact keep C.ν hij (C.pairs j hij hj)

def complete (H : YM.RG.History G81) (J : ℕ) : Segment H J 0 :=
  Nat.decreasingInduction (motive := fun m _ => Segment H J m)
    (fun _ hi C => next C hi) (first H J) (Nat.zero_le J)

def Segment.path (C : Segment H J 0) : PathLaw C.ν H J where
  u i u := u i
  meas i := measurable_pi_apply i
  initial := ⟨measurable_pi_apply J, C.fine⟩
  adjacent i hi := C.pairs i (Nat.zero_le i) hi

#print axioms complete
#print axioms Segment.path
end Disk.Engine.Chain
