import NuitDisqueRecollement

/-!
The two levels are coupled under one measure. Conditional independence
is only imposed between marked tiles. There is one random output per tile,
with all copies in that tile retained together.
-/

set_option autoImplicit false
noncomputable section
namespace Disk
open MeasureTheory

variable {Y V U View X Ω : Type*} [MeasurableSpace V]
variable [MeasurableSpace (Option (Y × V))]
variable [MeasurableSpace U] [MeasurableSpace Ω]

abbrev Local (Y V : Type*) := Option (Y × V)

def lift (D : Core Y V) (K : View → Measure (Local Y V)) (v : View) : ℝ :=
  ∫ z, D.localValue true z ∂K v

lemma lift_bounds {D : Core Y V} {B k ε : ℝ} (h : D.Filling B k ε)
    (K : View → Measure (Local Y V)) (hp : ∀ v, IsProbabilityMeasure (K v))
    (hm : Measurable (D.localValue true)) (v : View) :
    0 ≤ lift D K v ∧ lift D K v ≤ Real.exp (46 * k * B) := by
  letI : IsProbabilityMeasure (K v) := hp v
  have hi : Integrable (D.localValue true) (K v) := by
    refine Integrable.of_bound hm.aestronglyMeasurable (Real.exp (46 * k * B))
      (Filter.Eventually.of_forall fun z => ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (D.local_bound h z).1]
    exact (D.local_bound h z).2
  exact ⟨integral_nonneg (fun z => (D.local_bound h z).1),
    (integral_mono hi (integrable_const _) (fun z => (D.local_bound h z).2)).trans_eq
      (by simp)⟩

def observe (coord : Tile → X → Local Y V) (x : Ω → X) (E : Mark) (ω : Ω) :
    ↥E → Local Y V := fun i => coord i (x ω)

def probe (D : Core Y V) (coord : Tile → X → Local Y V)
    (x : Ω → X) (E : Mark) (ω : Ω) : ℝ :=
  prodOn (readAt D coord true) E (x ω)

/-- Fine disintegration in Wilson normalization. Z is the one-copy
partition function. The same factor p / Z^81 applies to both sectors
after quotient gauge fixing. The flip is a Haar bijection on *all*
fine links, without fixing their values on the cuts. -/
structure History (D : Core Y V) (μ : Measure U) (ν : Measure Ω)
    (W : Tile → U → ℝ) (project : Tile → U → View) (K : View → Measure (Local Y V))
    (coord : Tile → X → Local Y V) (x : Ω → X) (SJ : Bool → Set Ω) (Z p : ℝ) where
  du : Measure U
  density : Bool → U → ℝ
  flip : Mark → U ≃ᵐ U
  sample : Bool → U → Measure Ω
  allLinks : ∀ E, MeasurePreserving (flip E) du du
  stack : ∀ E u, density (parity E) (flip E u) =
    density false u * prodOn W E u
  bare : ∀ g : U → ℝ, Integrable g μ → (∫ u, g u ∂μ) =
    (Z ^ 81)⁻¹ * ∫ u, density false u * g u ∂du
  conditional : ∀ b (g : Ω → ℝ), Integrable g ν → (∫ ω in SJ b, g ω ∂ν) =
    p / Z ^ 81 * ∫ u, density b u * (∫ ω, g ω ∂sample b u) ∂du
  law : ∀ v, IsProbabilityMeasure (K v)
  meas : Measurable (D.localValue true)
  measurable : ∀ E, Measurable (observe coord x E)
  independent : ∀ E u, Measure.map (observe coord x E)
      (sample (parity E) (flip E u)) =
    Measure.pi (fun i : ↥E => K (project i u))

variable {D : Core Y V} {μ : Measure U} {ν : Measure Ω}
    {W : Tile → U → ℝ} {project : Tile → U → View} {K : View → Measure (Local Y V)}
    {coord : Tile → X → Local Y V} {x : Ω → X} {SJ : Bool → Set Ω} {Z p : ℝ}

def marked (W : Tile → U → ℝ) (project : Tile → U → View)
    (f : View → ℝ) (i : Tile) (u : U) : ℝ := W i u * f (project i u)

namespace History
variable (H : History D μ ν W project K coord x SJ Z p)

lemma draws (E : Mark) (u : U) :
    (∫ ω, probe D coord x E ω ∂H.sample (parity E) (H.flip E u)) =
      prodOn (fun i u => lift D K (project i u)) E u := by
  let ψ := fun z : ↥E → Local Y V => ∏ i : ↥E, D.localValue true (z i)
  have he : probe D coord x E = ψ ∘ observe coord x E := by
    funext ω
    unfold probe prodOn
    rw [← Finset.prod_attach]
    rfl
  have hm : Measurable ψ :=
    Finset.measurable_prod _ fun i _ => H.meas.comp (measurable_pi_apply i)
  letI : ∀ i : ↥E, IsProbabilityMeasure (K (project i u)) := fun i => H.law _
  simp only [he, Function.comp_apply]
  rw [← integral_map (H.measurable E).aemeasurable hm.aestronglyMeasurable,
    H.independent]
  unfold ψ prodOn
  rw [integral_fintype_prod_eq_prod (fun (_ : ↥E) z => D.localValue true z),
    ← Finset.prod_attach E]
  rfl

include H in
lemma fine (hp : 0 < p) (E : Mark)
    (hi : Integrable (prodOn (marked W project (lift D K)) E) μ)
    (hj : Integrable (probe D coord x E) ν) :
    moment μ (marked W project (lift D K)) E =
      p⁻¹ * ∫ ω in SJ (parity E), probe D coord x E ω ∂ν := by
  unfold moment
  rw [H.bare _ hi, H.conditional _ _ hj, ← (H.allLinks E).integral_comp'
    (fun u => H.density (parity E) u *
      ∫ ω, probe D coord x E ω ∂H.sample (parity E) u)]
  rw [← mul_assoc p⁻¹, div_eq_mul_inv, ← mul_assoc, inv_mul_cancel₀ hp.ne', one_mul]
  congr 1
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun u => ?_
  dsimp only
  rw [H.stack, H.draws]
  simp only [prodOn, marked, Finset.prod_mul_distrib, mul_assoc]

end History

/-- An exceptional set for disagreement of the two sector indicators.
A difference merely between the two marginal probabilities would not suffice. -/
structure Disagreement (ν : Measure Ω) (SJ Sh : Bool → Set Ω) (η : ℝ) : Prop where
  measJ : ∀ b, MeasurableSet (SJ b)
  meash : ∀ b, MeasurableSet (Sh b)
  exc : ∀ b, ∃ E : Set Ω, MeasurableSet E ∧ ν.real E ≤ η ∧
    ∀ ω, ω ∉ E → (ω ∈ SJ b ↔ ω ∈ Sh b)

lemma change_sector [IsFiniteMeasure ν] {Sh : Bool → Set Ω} {η L : ℝ}
    (h : Disagreement ν SJ Sh η) (s : Bool)
    {g : Ω → ℝ} (hi : Integrable g ν) (hg : ∀ ω, |g ω| ≤ L) (hl : 0 ≤ L) :
    |(∫ ω in SJ s, g ω ∂ν) - ∫ ω in Sh s, g ω ∂ν| ≤ L * η := by
  obtain ⟨E, hE, hη, he⟩ := h.exc s
  let f := fun ω => (SJ s).indicator g ω - (Sh s).indicator g ω
  have hf : Integrable f ν := (hi.indicator (h.measJ s)).sub (hi.indicator (h.meash s))
  have small (ω : Ω) : ‖f ω‖ ≤ E.indicator (fun _ => L) ω := by
    by_cases hw : ω ∈ E
    · rw [Set.indicator_of_mem hw, Real.norm_eq_abs]
      by_cases hj : ω ∈ SJ s <;> by_cases hh : ω ∈ Sh s <;>
        simp [f, hj, hh, hg ω, hl]
    · rw [Set.indicator_of_notMem hw]
      by_cases hj : ω ∈ SJ s
      · simp [f, hj, (he ω hw).mp hj]
      · simp [f, hj, mt (he ω hw).mpr hj]
  rw [← integral_indicator (h.measJ s), ← integral_indicator (h.meash s),
    ← integral_sub (hi.indicator (h.measJ s)) (hi.indicator (h.meash s))]
  calc
    _ = ‖∫ ω, f ω ∂ν‖ := (Real.norm_eq_abs _).symm
    _ ≤ ∫ ω, ‖f ω‖ ∂ν := norm_integral_le_integral_norm _
    _ ≤ ∫ ω, E.indicator (fun _ => L) ω ∂ν :=
      integral_mono hf.norm ((integrable_const _).indicator hE) small
    _ = ν.real E * L := by rw [integral_indicator hE, setIntegral_const, smul_eq_mul]
    _ ≤ _ := by rw [mul_comm]; exact mul_le_mul_of_nonneg_left hη hl

omit [MeasurableSpace (Option (Y × V))] [MeasurableSpace Ω] in
lemma probe_bound {B k ε : ℝ} (h : D.Filling B k ε)
    (coord : Tile → X → Local Y V) (x : Ω → X) (E : Mark) (ω : Ω) :
    |probe D coord x E ω| ≤ Real.exp (184 * k * B) := by
  have hL : 1 ≤ Real.exp (46 * k * B) := Real.one_le_exp_iff.mpr
    (mul_nonneg (mul_nonneg (by norm_num) h.kpos.le) h.Bpos.le)
  unfold probe prodOn
  rw [Finset.abs_prod]
  calc
    _ ≤ ∏ _i ∈ E, Real.exp (46 * k * B) := by
      refine Finset.prod_le_prod (fun i _ => abs_nonneg _) fun i _ => ?_
      unfold readAt
      rw [abs_of_nonneg (D.local_bound h _).1]
      exact (D.local_bound h _).2
    _ = Real.exp (46 * k * B) ^ E.card := Finset.prod_const _
    _ ≤ Real.exp (46 * k * B) ^ 4 :=
      pow_le_pow_right₀ hL (by simpa [Tile] using Finset.card_le_univ E)
    _ = _ := by rw [← Real.exp_nat_mul]; congr 1; push_cast; ring

#print axioms History.fine
#print axioms change_sector

end Disk
