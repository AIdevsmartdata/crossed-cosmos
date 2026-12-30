import NuitDisqueAtlas
import NuitDisqueVolume
import NuitDisqueReflexion

/-!
Reference tightness from the reflection decomposition at cell boundaries,
the direct energy of the disseminated bad faces and a numerical scale
inequality. No probability of the tight tests is an input.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Chess Disk.Chess.Torus
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

attribute [local instance] Atlas.mv Atlas.ml Atlas.mr
variable {s : Atlas} {H : YM.RG.History G81} {h J : ℕ} {B q : ℝ}
    {Ω : Type} [MeasurableSpace Ω] {ν : Measure Ω}
    {m : ℕ} [NeZero (m+m)]

def high (H : YM.RG.History G81) (h : ℕ) (u : ℝ) (f : mesh H h) : Set (fields H h) :=
  {z | u ≤ G81.chord (faceValue z f)}

lemma high_meas (H : YM.RG.History G81) (h : ℕ) (u : ℝ) (f : mesh H h) :
    MeasurableSet (high H h u f) := by
  have hc : Continuous fun z : fields H h => G81.chord (faceValue z f) := by
    unfold faceValue
    fun_prop
  exact (isClosed_le continuous_const hc).measurableSet

def spread (H : YM.RG.History G81) (h : ℕ) (u : ℝ) (a : Cells m → mesh H h) :
    Cells m → Set (fields H h) := fun j => high H h u (a j)

namespace Geometry

structure Dissemination (G : Geometry s H J h B q) (P : PathLaw ν H J)
    (m : ℕ) [NeZero (m+m)] where
  σ : ℝ
  A : ℝ
  Λ : ℝ
  δ : ℝ
  w : ℝ
  t : ℝ
  u : ℝ
  valid : (rep H J h).Lawful σ A Λ δ w
  hb : 0 ≤ (rep H J h).beta
  ht : 0 < t
  ht' : t ≤ (rep H J h).p.threshold
  hu : 0 ≤ u
  hu' : u ≤ (rep H J h).p.threshold
  face : mesh H h → Cells m → mesh H h
  injective : ∀ f, Function.Injective (face f)
  centre : ∀ f, face f 0 = f
  pass : ∀ z ∈ tags H h false, (∀ f, G81.chord (faceValue z f) < u) →
    ∀ i, readAt G.D G.coord false i z = 1
  split : ∀ f (i : Fin 4) (a : Circle m), Nonempty (Chess.Split
    (Chess.weight (ν.map (P.u h)) (spread H h u (face f))) (reflection i a))
  scale : (Fintype.card (mesh H h) : ℝ) *
    Real.exp (budget (rep H J h) A Λ δ w t u m) ≤ gasP81 H J 0 0 * (q/2)

namespace Dissemination
variable {G : Geometry s H J h B q} {P : PathLaw ν H J} [IsProbabilityMeasure ν]
    (D : G.Dissemination P m)

lemma all_cells (hs : H.Selected) (hh : h ≤ J) (f : mesh H h) :
    (ν.map (P.u h)).real (⋂ i, spread H h D.u (D.face f) i) ≤
      Real.exp (budget (rep H J h) D.A D.Λ D.δ D.w D.t D.u m) ^ Fintype.card (Cells m) := by
  let T := ⋂ i, spread H h D.u (D.face f) i
  have hm : MeasurableSet T := MeasurableSet.iInter fun i => high_meas _ _ _ _
  let S := Finset.univ.image (D.face f)
  have he : S.card = Fintype.card (Cells m) := by
    unfold S; rw [Finset.card_image_of_injective _ (D.injective f), Finset.card_univ]
  have hw (U) (hU : U ∈ T) (z) (hz : z ∈ S) : D.u ≤ G81.chord (faceValue U z) := by
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hz
    exact Set.mem_iInter.mp hU i
  have hr := Faces.ratio D.valid D.hb (eval_nonneg H hs J 0 h hh) D.ht D.ht' D.hu D.hu'
    S T hm hw
  change (ν.map (P.u h)).real T ≤ _
  rw [measureReal_def, Measure.map_apply (P.meas h) hm, ← measureReal_def,
    P.marginal hs h hh T hm, ← Real.exp_nat_mul]
  have hz : (∫ U, (rep H J h).eval U ∂dx H h) = gasZ81 H J :=
    H.partition_eq hs J 0 h hh
  rw [he, hz] at hr
  refine hr.trans_eq ?_
  unfold budget
  congr 1
  have hp : (Fintype.card (Cells m) : ℝ) ≠ 0 := by positivity
  field_simp

lemma one_face (hs : H.Selected) (hh : h ≤ J) (f : mesh H h) :
    (ν.map (P.u h)).real (high H h D.u f) ≤
      Real.exp (budget (rep H J h) D.A D.Λ D.δ D.w D.t D.u m) := by
  letI : IsProbabilityMeasure (ν.map (P.u h)) :=
    ⟨by rw [Measure.map_apply (P.meas h) MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩
  have h := reflected (spread H h D.u (D.face f)) (D.split f)
    (Real.exp_pos _) (D.all_cells hs hh f) 0
  simpa only [spread,D.centre f] using h

include D in
theorem typical (hs : H.Selected) (hh : h ≤ J) : G.Typical := by
  let μ := ν.map (P.u h)
  letI : IsProbabilityMeasure μ :=
    ⟨by unfold μ; rw [Measure.map_apply (P.meas h) MeasurableSet.univ,
      Set.preimage_univ, measure_univ]⟩
  have he : μ.real G.fails = (∫ U in G.fails, (rep H J h).eval U ∂dx H h) / gasZ81 H J := by
    unfold μ
    rw [measureReal_def, Measure.map_apply (P.meas h) G.fails_meas]
    exact P.marginal hs h hh _ G.fails_meas
  have hsub : G.fails ⊆ ⋃ f ∈ (Finset.univ : Finset (mesh H h)), high H h D.u f := by
    rintro z ⟨hz,hn⟩
    by_contra hb
    have hl (f) : G81.chord (faceValue z f) < D.u :=
      lt_of_not_ge fun hf => hb (Set.mem_iUnion₂.mpr ⟨f,Finset.mem_univ _,hf⟩)
    apply hn
    refine ⟨?_,D.pass z hz hl⟩
    rw [Finset.eq_empty_iff_forall_notMem]
    intro x hx
    obtain ⟨p,_,hbad⟩ := (flags_spec ..).mp hx
    exact hbad.not_ge ((hl p).le.trans D.hu')
  unfold Typical
  rw [← he]
  calc
    _ ≤ μ.real (⋃ f ∈ (Finset.univ : Finset (mesh H h)), high H h D.u f) :=
      measureReal_mono hsub (measure_ne_top μ _)
    _ ≤ ∑ f : mesh H h, μ.real (high H h D.u f) := measureReal_biUnion_finset_le _ _
    _ ≤ ∑ _f : mesh H h, Real.exp (budget (rep H J h) D.A D.Λ D.δ D.w D.t D.u m) :=
      Finset.sum_le_sum fun f _ => D.one_face hs hh f
    _ ≤ _ := by rw [Finset.sum_const,Finset.card_univ,nsmul_eq_mul]; exact D.scale

#print axioms typical
end Dissemination
end Geometry
end Disk.Engine
