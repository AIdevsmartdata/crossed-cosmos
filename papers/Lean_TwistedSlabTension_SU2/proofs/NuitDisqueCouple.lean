import NuitDisqueHistoire
import NuitDisqueFlip

/-!
The sampling law in this file sees only the ordinary, unmodified
Wilson field. All sign changes enter through proved identities. The
conditional product law allows arbitrary shared randomness within a tile.
-/

set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 3200000
variable {Y V X Ω : Type*} [MeasurableSpace V]
variable [MeasurableSpace (Local Y V)] [MeasurableSpace Ω]

structure Draws (N : ℕ) [∀ i, NeZero (Square N i)] (β p : ℝ)
    (D : Core Y V) (ν : Measure Ω) (SJ : Bool → Set Ω)
    (coord : Tile → X → Local Y V) (x : Ω → X) where
  kernel : View N 81 → Measure (Local Y V)
  sample : Bool → Field (Square N) 81 → Measure Ω
  law : ∀ z, IsProbabilityMeasure (kernel z)
  average : ∀ g : Local Y V → ℝ, Measurable g → Measurable (fun z => ∫ y, g y ∂kernel z)
  meas : Measurable (D.localValue true)
  inputs : ∀ E, Measurable (observe coord x E)
  conditional : ∀ b (g : Ω → ℝ), Integrable g ν → (∫ ω in SJ b, g ω ∂ν) =
    p / partition (Square N) β ^ 81 * ∫ u, density β b u *
      (∫ ω, g ω ∂sample b u) ∂du (Square N) 81
  independent : ∀ E u, Measure.map (observe coord x E) (sample (parity E) u) =
    Measure.pi (fun i : ↥E => kernel (project N i u))

variable {N : ℕ} [∀ i, NeZero (Square N i)] {β p : ℝ}
    {D : Core Y V} {ν : Measure Ω} {SJ : Bool → Set Ω}
    {coord : Tile → X → Local Y V} {x : Ω → X}
namespace Draws
variable (d : Draws N β p D ν SJ coord x)

def K : View N 81 → Measure (Local Y V) := fun z => d.kernel (localFlip z)

lemma lift_meas : Measurable (lift D d.K) :=
  (d.average _ d.meas).comp local_meas

def history (hN : 4 ≤ N) :
    Disk.History D (Disk.Wilson.law (Square N) β 81) ν
      (fun i => stack β (tileCenter N (Square N) i)) (project N) d.K
      coord x SJ (partition (Square N) β) p where
  du := du (Square N) 81
  density := density β
  flip E := translate (rays (tileCenter N (Square N)) E) 81
  sample := d.sample
  allLinks E := preserves _ _
  stack E U := rays_identity β _ E
    (centers_injective (L := Square N) hN le_rfl le_rfl).injOn U
  bare g _ := normalized_integral β g
  conditional := d.conditional
  law z := d.law (localFlip z)
  meas := d.meas
  measurable := d.inputs
  independent E U := by
    rw [d.independent]
    congr 1
    funext i
    rw [local_change hN i i.property]
    rfl

lemma probe_int [IsFiniteMeasure ν] {B ε : ℝ} (h : D.Filling B 81 ε)
    (E : Mark) (dr : Draws N β p D ν SJ coord x) :
    Integrable (probe D coord x E) ν := by
  let ψ := fun z : ↥E → Local Y V => ∏ i : ↥E, D.localValue true (z i)
  have he : probe D coord x E = ψ ∘ observe coord x E := by
    funext ω
    unfold probe prodOn
    rw [← Finset.prod_attach]
    rfl
  have hm : Measurable ψ :=
    Finset.measurable_prod _ fun i _ => dr.meas.comp (measurable_pi_apply i)
  have hv : Measurable (probe D coord x E) := he.symm ▸ hm.comp (dr.inputs E)
  refine Integrable.of_bound hv.aestronglyMeasurable (Real.exp (184*81*B))
    (Filter.Eventually.of_forall fun ω => ?_)
  rw [Real.norm_eq_abs]
  exact probe_bound h coord x E ω

lemma fine_int {B ε : ℝ} (h : D.Filling B 81 ε) (E : Mark) :
    Integrable (prodOn (marked (fun i => stack β (tileCenter N (Square N) i))
      (project N) (lift D d.K)) E) (Disk.Wilson.law (Square N) β 81) :=
  project_product_int β N E d.lift_meas
    (lift_bounds h d.K (fun z => d.law (localFlip z)) d.meas) _

end Draws
end Disk.Wilson
