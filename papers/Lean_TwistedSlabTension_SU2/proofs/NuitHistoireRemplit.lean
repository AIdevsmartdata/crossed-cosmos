import NuitHistoireSection
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 350000
set_option maxRecDepth 8192
variable {n : Side}

lemma via_parts {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
    (u : X → Carre.Link) (hu : Measurable u) (f : YM.Copies.Part Om → X → Y) (hf : ∀ a, Measurable (f a)) :
    Measurable (fun x => f (proj Om (u x)) x) := by
  intro A hA
  have he : (fun x => f (proj Om (u x)) x) ⁻¹' A =
      ⋃ a : YM.Copies.Part Om, u ⁻¹' {z | proj Om z = a} ∩ f a ⁻¹' A := by
    ext x
    simp [Set.mem_preimage]
  rw [he]
  exact MeasurableSet.iUnion fun a => (hu (fibers Om a)).inter (hf a hA)

lemma fill_meas (n : Side) : Measurable (Function.uncurry (fill (n := n))) := by
  refine measurable_pi_lambda _ fun e => ?_
  have hu : Measurable (fun z : Carre.Fine n × V n => z.1 e) :=
    (measurable_pi_apply e).comp measurable_fst
  unfold Function.uncurry
  by_cases he : e ∈ free n
  · simp only [fill,dif_pos he]
    exact via_parts _ hu (fun p z => elt (fun a => z.2 (⟨e,he⟩,a)) (sectionAt e p))
      (fun p => (Carre.elt_cont _).measurable.comp
        (measurable_pi_lambda _ fun a => (measurable_pi_apply _).comp measurable_snd))
  · simpa only [fill,dif_neg he] using hu

lemma compatible_meas (n : Side) : MeasurableSet {U : Carre.Fine n | compatible U} := by
  simp only [compatible,Set.setOf_exists,Set.setOf_forall]
  refine MeasurableSet.iUnion fun g => MeasurableSet.iInter fun e =>
    MeasurableSet.iInter fun he => ?_
  have hh : Measurable (fun y : Carre.Fine n => y e) := measurable_pi_apply e
  exact hh (fibers Om (g e.1 * cls Om (standard e) * (g (e.1 + step e.2))⁻¹))

lemma pass_meas (u : ℝ) (n : Side) : MeasurableSet {U : Carre.Fine n | pass u U} := by
  change MeasurableSet ({U : Carre.Fine n | compatible U} ∩
    {U | ∀ f ∈ tested n, G81.chord (faceValue U f) ≤ u})
  refine (compatible_meas n).inter ?_
  simp only [Set.setOf_forall]
  refine MeasurableSet.iInter fun f => MeasurableSet.iInter fun _ => ?_
  have hc : Continuous fun U : Carre.Fine n => G81.chord (faceValue U f) := by unfold faceValue; fun_prop
  exact (isClosed_le hc continuous_const).measurableSet

namespace Action
variable (A : Action n) (u t : ℝ) (hut : u ≤ t)

lemma integ (a : ℝ) (y : Carre.Fine n) :
    Integrable (weight (fun z v => pass a (fill z v)) (fun z v => A.L (fill z v)) y)
      (coreHaar (I n)) := by
  have hm : Measurable (fill y) :=
    (fill_meas n).comp (show Measurable (fun v : V n => (y,v)) from
      measurable_const.prodMk measurable_id)
  have he : Measurable (weight (fun z v => pass a (fill z v)) (fun z v => A.L (fill z v)) y) :=
    Measurable.ite (hm (pass_meas a n)) ((A.measurable.comp hm).neg.exp) measurable_const
  obtain ⟨K,hK⟩ := A.lower
  letI : IsProbabilityMeasure (coreHaar (I n)) := by unfold coreHaar; infer_instance
  refine Integrable.of_bound he.aestronglyMeasurable (Real.exp (-K))
    (Filter.Eventually.of_forall fun v => ?_)
  unfold weight
  split
  · rw [Real.norm_of_nonneg (Real.exp_pos _).le]
    exact Real.exp_monotone (neg_le_neg (hK _))
  · rw [norm_zero]
    exact (Real.exp_pos _).le

def D (A : Action n) (u t : ℝ) (hut : u ≤ t) : Core (Carre.Fine n) (V n) where
  dv := coreHaar (I n)
  prob := by unfold coreHaar; infer_instance
  A y v := pass u (fill y v)
  T y v := pass t (fill y v)
  L y v := A.L (fill y v)
  C := flip
  invol := flip_flip
  sub y v h := ⟨h.1,fun f hf => (h.2 f hf).trans hut⟩
  integ y := ⟨A.integ u y,A.integ t y⟩

theorem borel : (A.D u t hut).BorelData :=
  ⟨fill_meas n (pass_meas u n), fill_meas n (pass_meas t n),
    A.measurable.comp (fill_meas n),flip_meas n⟩

end Action

#print axioms Action.D
end Disk.Engine.Patch81
