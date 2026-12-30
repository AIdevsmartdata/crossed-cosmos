import NuitHistoireChaine
import NuitDisqueMarginale

/-!
Each coarse event can be evaluated by its conditional test at the
finest level. Shifting that event by a coarse translation does not
change its probability, since each step transports the translation
to a fine site and the initial Wilson law is translation invariant.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open YM.Next.UVStress YM.Cells Chain
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 2300000
set_option maxRecDepth 8192
variable {H : YM.RG.History G81} {i J h : ℕ}
    {Ω : Type} [MeasurableSpace Ω] {ν : Measure Ω}

private lemma embed_zero {c f : Side} (r : Ratio c f) : r.embed 0 = 0 := by
  exact map_zero r.root

theorem affine_test (J : ℕ) {F : fields H h → ℂ} (hF : Envelope F)
    (hi : h ≤ i) (k : Signed) (z : Site (H.S.side h 0)) :
    Envelope (travelUp H J hi F) ∧
    ∃ t : Site (H.S.side i 0), (z = 0 → t = 0) ∧
      travelUp H J hi (F ∘ pull k z) = travelUp H J hi F ∘ pull k t := by
  induction i, hi using Nat.le_induction with
  | base => exact ⟨by rwa [travelUp_self],z,id,by simp⟩
  | succ i hi ih =>
    obtain ⟨he,t,hz,ht⟩ := ih
    rw [travelUp_succ H J hi,travelUp_succ H J hi,ht]
    let d := H.levels.clock.op i 0
    exact ⟨pulled d he (H.levels.blocks i 0).branches _, d.ratio.embed t,
      fun h => by rw [hz h,embed_zero],
      transfer_shift d he (H.levels.blocks i 0).branches (H.β J 0 (i+1)) k t⟩

def conditional (hh : h ≤ J) (F : fields H h → ℂ) (U : fields H J) : ℝ :=
  (travelUp H J hh F U).re

lemma conditional_env (hh : h ≤ J) {F : fields H h → ℂ} (hF : Envelope F) :
    Envelope (conditional hh F) := by
  obtain ⟨he,_⟩ := affine_test J hF hh 1 0
  obtain ⟨c,hc⟩ := he.cost
  exact ⟨Complex.measurable_re.comp he.meas,c,fun U =>
    (Real.norm_eq_abs _).trans_le ((Complex.abs_re_le_norm _).trans (hc U))⟩

lemma shift (hh : h ≤ J) {F : fields H h → ℂ} (hF : Envelope F)
    (z : Site (H.S.side h 0)) :
    (∫ U, conditional hh F U ∂start H J) =
      ∫ U, conditional hh (F ∘ Lattice.translate z) U ∂start H J := by
  obtain ⟨_,t,_,ht⟩ := affine_test J hF hh 1 z
  have he : conditional hh (F ∘ Lattice.translate z) = conditional hh F ∘ Lattice.translate t := by
    funext U
    exact congrArg Complex.re (congrFun ht U)
  rw [he]
  have hm := (conditional_env hh hF).meas
  have hp := law_translate (G := G81) (H.β J 0 J) t
  conv_lhs => unfold start; rw [← hp.map_eq]
  exact integral_map hp.measurable.aemeasurable hm.aestronglyMeasurable

def flag {X : Type*} (A : Set X) (x : X) : ℂ := A.indicator (fun _ => 1) x

lemma flag_env {X : Type*} [MeasurableSpace X] {A : Set X} (ha : MeasurableSet A) :
    Envelope (flag A) :=
  ⟨measurable_const.indicator ha,1,fun u => by unfold flag Set.indicator; split <;> simp⟩

lemma flag_real (hh : h ≤ J) {A : Set (fields H h)} (ha : MeasurableSet A)
    (U : fields H J) :
    (conditional hh (flag A) U : ℂ) = travelUp H J hh (flag A) U := by
  unfold conditional
  rw [← complete_integral hh U (flag_env ha)]
  let E := {v : State H | v h ∈ A}
  let C := complete H J
  letI := C.kernel U
  have he : (fun v : State H => flag A (v h)) = E.indicator (fun _ => (1:ℂ)) := by
    funext v
    by_cases h : v h ∈ A <;> simp [E,flag,h]
  have hE : MeasurableSet E := measurable_pi_apply h ha
  rw [he]
  rw [integral_indicator hE,setIntegral_const]
  simp

open ProbabilityTheory in
lemma cond_mass (hh : h ≤ J) {A : Set (fields H h)} (ha : MeasurableSet A) :
    (complete H J).ν.real ((fun v => v h) ⁻¹' A) =
      ∫ U, conditional hh (flag A) U ∂start H J := by
  let C := complete H J
  let E : Set (State H) := (fun v => v h) ⁻¹' A
  have hE : MeasurableSet E := measurable_pi_apply h ha
  have hpath : C.ν = (start H J).bind C.κ := by
    simpa [hit] using C.restrict Set.univ MeasurableSet.univ
  letI : IsProbabilityMeasure C.ν := C.prob
  let κ := Kernel.const Unit (start H J)
  let η : Kernel (fields H J) (State H) := ⟨C.κ,C.meas⟩
  let F : State H → ℝ := E.indicator (fun _ => 1)
  have he (U) : (∫ v, F v ∂C.κ U) = conditional hh (flag A) U := by
    apply Complex.ofReal_injective
    rw [flag_real hh ha,← integral_complex_ofReal,← complete_integral hh U (flag_env ha)]
    refine integral_congr_ae (Eventually.of_forall fun v => ?_)
    by_cases h : v h ∈ A <;> simp [F,flag,E,h]
  have hi : Integrable F ((start H J).bind C.κ) := by
    rw [← hpath]
    exact (integrable_const _).indicator hE
  have hc : (∫ v, F v ∂(start H J).bind C.κ) = ∫ U, ∫ v, F v ∂C.κ U ∂start H J :=
    Kernel.integral_comp (a := ()) (κ := κ) (η := η) hi
  simp_rw [he] at hc
  rw [← hpath] at hc
  refine Eq.trans ?_ hc
  unfold F
  rw [integral_indicator hE,setIntegral_const]
  simp [E,C]

lemma mass [IsProbabilityMeasure ν] (P : PathLaw ν H J) (hs : H.Selected) (hh : h ≤ J)
    {A : Set (fields H h)} (ha : MeasurableSet A) :
    (ν.map (P.u h)).real A = ∫ U, conditional hh (flag A) U ∂start H J := by
  let C := complete H J
  letI := C.prob
  rw [← cond_mass hh ha,measureReal_def,Measure.map_apply (P.meas h) ha,← measureReal_def]
  exact (P.marginal hs h hh A ha).trans (C.path.marginal hs h hh A ha).symm

#print axioms shift
#print axioms mass
end Disk.Engine.Planes
