import YM.Copies.Uniforme
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.Topology.Algebra.Group.ClosedSubgroup

/-!
# NEW FILE. Haar measure on the classes of the copies group, in SU(2) variables

`elt g b` is the element of the copies group with SU(2) variables `g` and finite part `b = (a, α, γ)`.
`class_measure` : the restriction of the Haar measure to the class of `b` is the image of a constant times the
product Haar measure of `SU(2)^Ω` under `g ↦ elt g b`. The constant `mass Ω` is the same for all classes.
`field_measure` : the same for the fields whose finite part is prescribed on every link.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology NNReal ENNReal

variable (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

/-- Finite parts: a translation and two Pauli exponents. -/
abbrev Fin3 := Ω × V × V

variable {Ω}
def elt (g : Ω → S.El) (b : Fin3 Ω) : (groupe Ω).El := ⟨⟨T Ω g b.1 b.2.1 b.2.2, T_mem Ω g _ _ _⟩, ⟨g,_,_,_,rfl⟩⟩
lemma mt_elt (g : Ω → S.El) (b : Fin3 Ω) : mt Ω (elt g b) = T Ω g b.1 b.2.1 b.2.2 := rfl

variable (Ω)
/-- The class of a finite part. -/
def cls (b : Fin3 Ω) : Part Ω := proj Ω (elt 1 b)

/-- `SU(2)^Ω` as a homomorphism. -/
def emb : (Ω → S.El) →* (groupe Ω).El where
  toFun g := elt g 0
  map_one' := by apply mt_inj Ω; rw [mt_elt, mt_one]; exact T_one Ω
  map_mul' g g' := by
    apply mt_inj Ω
    rw [mt_mul, mt_elt, mt_elt, mt_elt]
    change T Ω (g*g') 0 0 0 = T Ω g 0 0 0 * T Ω g' 0 0 0
    rw [T_plain, T_plain, T_plain, ← map_mul, ← map_mul]; congr 2

lemma emb_mem (g : Ω → S.El) : emb Ω g ∈ K Ω := ⟨g, rfl⟩

lemma elt_eq (g : Ω → S.El) (b : Fin3 Ω) : elt g b = emb Ω g * elt 1 b := by
  apply mt_inj Ω
  rw [mt_mul, mt_elt, mt_elt]
  change T Ω g b.1 b.2.1 b.2.2 = T Ω g 0 0 0 * T Ω 1 b.1 b.2.1 b.2.2
  rw [T_plain, T_pauli, ← map_mul]; rfl

lemma proj_elt (g : Ω → S.El) (b : Fin3 Ω) : proj Ω (elt g b) = cls Ω b := by
  rw [elt_eq, map_mul, (proj_one Ω _).mpr (emb_mem Ω g), one_mul]; rfl

lemma emb_cont : Continuous (emb Ω) := by
  apply Continuous.subtype_mk
  apply Continuous.subtype_mk
  exact T_cont Ω 0 0 0

lemma emb_inj : Injective (emb Ω) := by
  intro g g' h
  have h1 : T Ω g 0 0 0 = T Ω g' 0 0 0 := congr_arg (mt Ω) h
  rw [T_plain, T_plain] at h1
  have h2 := J0_inj ((ρ Ω).injective h1)
  funext i; exact S.mat_injective (congr_fun h2 i)

lemma emb_range : range (emb Ω) = {u : (groupe Ω).El | u ∈ K Ω} := by
  ext u; constructor
  · rintro ⟨g,rfl⟩; exact emb_mem Ω g
  · rintro ⟨g,hg⟩; exact ⟨g, mt_inj Ω (by rw [hg]; rfl)⟩

lemma open_K : IsOpen {u : (groupe Ω).El | u ∈ K Ω} := by
  haveI : (K Ω).FiniteIndex := by
    haveI : Finite ((groupe Ω).El ⧸ K Ω) := part_finite Ω
    exact Subgroup.finiteIndex_of_finite_quotient
  exact (K Ω).isOpen_of_isClosed_of_finiteIndex (closed_K Ω)

lemma emb_open : Topology.IsOpenEmbedding (emb Ω) :=
  ⟨((emb_cont Ω).isClosedEmbedding (emb_inj Ω)).isEmbedding, by rw [emb_range]; exact open_K Ω⟩

/-- The product Haar measure on the SU(2) variables of one link. -/
def haarΩ : Measure (Ω → S.El) := Measure.pi fun _ => S.probHaar
instance : IsProbabilityMeasure (haarΩ Ω) := by unfold haarΩ; infer_instance
instance : (haarΩ Ω).IsHaarMeasure := by unfold haarΩ; infer_instance

/-- The Haar mass of the identity component. -/
def massK : ℝ≥0 := ((groupe Ω).probHaar {u | u ∈ K Ω}).toNNReal

lemma comap_eq : (groupe Ω).probHaar.comap (emb Ω) = massK Ω • haarΩ Ω := by
  haveI hM : MeasurableMul (groupe Ω).El := inferInstance
  haveI : ((groupe Ω).probHaar.comap (emb Ω)).IsHaarMeasure := Measure.IsHaarMeasure.comap (mH := hM) _ (emb_open Ω)
  have h := Measure.isMulInvariant_eq_smul_of_compactSpace ((groupe Ω).probHaar.comap (emb Ω)) (haarΩ Ω)
  have hc : (Measure.haarScalarFactor ((groupe Ω).probHaar.comap (emb Ω)) (haarΩ Ω)) = massK Ω := by
    have h1 := congr_arg (fun μ : Measure (Ω → S.El) => μ univ) h
    simp only [Measure.smul_apply, measure_univ] at h1
    rw [(emb_open Ω).measurableEmbedding.comap_apply, image_univ, emb_range] at h1
    unfold massK; rw [h1]; simp
  rw [hc] at h; exact h

lemma restrict_K : (groupe Ω).probHaar.restrict {u | u ∈ K Ω} = (massK Ω • haarΩ Ω).map (emb Ω) := by
  rw [← comap_eq, (emb_open Ω).measurableEmbedding.map_comap, emb_range]

/-- **One link.** -/
theorem class_measure (b : Fin3 Ω) : (groupe Ω).probHaar.restrict {u | proj Ω u = cls Ω b} =
    (massK Ω • haarΩ Ω).map fun g => elt g b := by
  have hs : MeasurableSet {u : (groupe Ω).El | proj Ω u = cls Ω b} := fibers Ω _
  have hp := (measurePreserving_mul_right (groupe Ω).probHaar (elt (1 : Ω → S.El) b)).restrict_preimage hs
  have he : (fun u : (groupe Ω).El => u * elt 1 b) ⁻¹' {u | proj Ω u = cls Ω b} = {u | u ∈ K Ω} := by
    ext u
    change proj Ω (u * elt 1 b) = cls Ω b ↔ u ∈ K Ω
    rw [map_mul, ← proj_one]; exact mul_eq_right
  rw [he] at hp
  rw [← hp.map_eq, restrict_K, Measure.map_map hp.measurable (emb_cont Ω).measurable]
  congr 1; funext g; exact (elt_eq Ω g b).symm

variable {n : Side}

/-- The fields with a prescribed finite part. -/
def Over (s : Edge (Site n) → Fin3 Ω) : Set (Config (groupe Ω) n) := {U | ∀ e, proj Ω (U e) = cls Ω (s e)}

/-- The measure of the SU(2) variables: the same for all finite parts. -/
def haarE (n : Side) : Measure (Edge (Site n) → Ω → S.El) := Measure.pi fun _ => massK Ω • haarΩ Ω
instance : IsFiniteMeasure (haarE Ω n) := by unfold haarE; infer_instance

/-- **All links.** -/
theorem field_measure (s : Edge (Site n) → Fin3 Ω) :
    (prior (groupe Ω) n).restrict (Over Ω s) = (haarE Ω n).map fun x e => elt (x e) (s e) := by
  have h1 : Over Ω s = Set.univ.pi fun e => {u : (groupe Ω).El | proj Ω u = cls Ω (s e)} := by
    ext U; simp [Over]
  have hm (b : Fin3 Ω) : Measurable fun g : Ω → S.El => elt g b := by
    have : (fun g : Ω → S.El => elt g b) = fun g => emb Ω g * elt 1 b := funext fun g => elt_eq Ω g b
    rw [this]; exact ((emb_cont Ω).mul continuous_const).measurable
  unfold prior haarE
  rw [h1, Measure.restrict_pi_pi]
  haveI (e : Edge (Site n)) : SigmaFinite ((massK Ω • haarΩ Ω).map fun g => elt g (s e)) := by
    haveI : IsFiniteMeasure ((massK Ω • haarΩ Ω).map fun g => elt g (s e)) := Measure.isFiniteMeasure_map _ _
    infer_instance
  rw [Measure.pi_map_pi (μ := fun _ : Edge (Site n) => massK Ω • haarΩ Ω) (f := fun e g => elt g (s e))
    fun e => (hm (s e)).aemeasurable]
  congr 1; funext e; exact class_measure Ω (s e)
end YM.Copies
