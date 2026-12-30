import NuitDisquePrix
import NuitDisqueSeize

/-!
Comparison in the coarse mesh. A core comprises all copies together.
The hypotheses on the two charts are statements about Haar measure,
the truncated action, coordinates and flags. No equality of marked
integrals and no comparison of gas weights is assumed.
-/

set_option autoImplicit false
noncomputable section
namespace Disk
open MeasureTheory

variable {Y V X Flag : Type*} [MeasurableSpace V]

structure Core (Y V : Type*) [MeasurableSpace V] where
  dv : Measure V
  prob : IsProbabilityMeasure dv
  A : Y → V → Prop
  T : Y → V → Prop
  L : Y → V → ℝ
  C : Y → Y
  invol : Function.Involutive C
  sub : ∀ y v, A y v → T y v
  integ : ∀ y, Integrable (weight A L y) dv ∧ Integrable (weight T L y) dv

attribute [instance] Core.prob

namespace Core
variable (D : Core Y V)

/-- The only geometric price hypotheses are an atom bound and a
positive-volume set of inexpensive fillings of each flipped collar. -/
structure Filling (B k ε : ℝ) : Prop where
  Bpos : 0 < B
  kpos : 0 < k
  eps : 0 ≤ ε
  small : 3 * ε ≤ k / 5
  lower : ∀ y v, D.A y v → -ε * B ≤ D.L y v
  good : ∀ y, (∃ v, D.A y v) → ∃ S : Set V, MeasurableSet S ∧
    Real.exp (-ε * B) ≤ D.dv.real S ∧
    ∀ v ∈ S, D.T (D.C y) v ∧ D.L (D.C y) v ≤ (45.8 * k + ε) * B

def F : Y → V → ℝ := reading D.dv D.A D.T D.L D.C

theorem price {B k ε : ℝ} (h : D.Filling B k ε) :
    (∀ y v, 0 ≤ D.F y v ∧ D.F y v ≤ Real.exp (46 * k * B)) ∧
    (∀ y, (∫ v, D.F (D.C y) v * Real.exp (-D.L (D.C y) v) ∂D.dv) =
      mass D.dv D.A D.L y) :=
  diskPrice D.dv D.A D.T D.L D.C B k ε D.invol h.Bpos h.kpos h.eps h.small
    D.integ h.lower h.good

/-- At the target we read F. At the reference we read the tight test.
Incompatible quotient data have value zero on either side. -/
def value (target : Bool) (y : Y) (v : V) : ℝ := by
  classical
  exact if target then D.F y v else if D.A y v then 1 else 0

def localValue (target : Bool) (z : Option (Y × V)) : ℝ :=
  match z with
  | none => 0
  | some (y, v) => D.value target y v

lemma local_bound {B k ε : ℝ} (h : D.Filling B k ε) (z : Option (Y × V)) :
    0 ≤ D.localValue true z ∧ D.localValue true z ≤ Real.exp (46 * k * B) := by
  rcases z with _ | ⟨y,v⟩
  · exact ⟨le_rfl, (Real.exp_pos _).le⟩
  · exact (D.price h).1 y v

lemma local_test (z : Option (Y × V)) :
    0 ≤ D.localValue false z ∧ D.localValue false z ≤ 1 := by
  classical
  rcases z with _ | ⟨y,v⟩
  · exact ⟨le_rfl, zero_le_one⟩
  · by_cases ha : D.A y v <;> simp [localValue, value, ha]

lemma passes (a : Bool) (y : Y) (v : V) (hne : D.value a y v ≠ 0) : D.T y v := by
  classical
  cases a
  · apply D.sub
    by_contra hn
    simp [value, hn] at hne
  · by_contra hn
    simp [value, F, reading, hn] at hne

def collar (a : Bool) (y : Y) : Y := if a then D.C y else y

lemma integrate {B k ε : ℝ} (h : D.Filling B k ε) (a : Bool) (y : Y) :
    (∫ v, D.value a (D.collar a y) v *
      Real.exp (-D.L (D.collar a y) v) ∂D.dv) = mass D.dv D.A D.L y := by
  classical
  cases a
  · apply integral_congr_ae
    refine Filter.Eventually.of_forall fun v => ?_
    by_cases ha : D.A y v <;> simp [value, collar, weight, ha]
  · exact (D.price h).2 y

end Core

def readAt (D : Core Y V) (coord : Tile → X → Option (Y × V)) (a : Bool) :
    Tile → X → ℝ := fun i x => D.localValue a (coord i x)

/-- A chart from the same exterior and the same free core variables.
Only terms whose centres lie in a marked action square enter the sum.
The flag identity is required just for passing cores. -/
structure Charts (D : Core Y V) [MeasurableSpace X] (dx : Measure X)
    (S : Bool → Set X) (coord : Tile → X → Option (Y × V))
    (cut : X → ℝ) (bad : X → Flag) (E : Mark) (R : Type*) [MeasurableSpace R] where
  dr : Measure R
  mult : ℝ
  join : Bool → R → (↥E → V) → X
  outer : R → ℝ
  flags : R → Flag
  y : R → ↥E → Y
  haar : ∀ (a : Bool) (f : X → ℝ), Integrable f dx →
    (∫ x in S (if a then parity E else false), f x ∂dx) =
      mult * ∫ r, ∫ v, f (join a r v) ∂Measure.pi (fun _ : ↥E => D.dv) ∂dr
  coordinates : ∀ a r v (i : ↥E), D.localValue a (coord i (join a r v)) =
    D.value a (D.collar a (y r i)) (v i)
  split : ∀ a r v, cut (join a r v) =
    outer r + ∑ i : ↥E, D.L (D.collar a (y r i)) (v i)
  common : ∀ a r v, (∀ i : ↥E, D.T (D.collar a (y r i)) (v i)) →
    bad (join a r v) = flags r

variable [MeasurableSpace X]
variable {D : Core Y V} {dx : Measure X} {S : Bool → Set X}
    {coord : Tile → X → Option (Y × V)} {cut : X → ℝ} {bad : X → Flag}
    {E : Mark} {R : Type*} [MeasurableSpace R]

def flagIntegrand (D : Core Y V) (coord : Tile → X → Option (Y × V))
    (cut : X → ℝ) (bad : X → Flag) (E : Mark) (a : Bool) (ψ : Flag → ℝ) (x : X) : ℝ :=
  Real.exp (-cut x) * ψ (bad x) * prodOn (readAt D coord a) E x

namespace Charts
variable (c : Charts D dx S coord cut bad E R)

lemma core_product (a : Bool) (r : R) (v : ↥E → V) :
    prodOn (readAt D coord a) E (c.join a r v) =
      ∏ i : ↥E, D.value a (D.collar a (c.y r i)) (v i) := by
  unfold prodOn
  rw [← Finset.prod_attach]
  refine Finset.prod_congr rfl fun i _ => ?_
  unfold readAt
  exact c.coordinates a r v i

lemma pointwise (a : Bool) (r : R) (v : ↥E → V) (ψ : Flag → ℝ) :
    flagIntegrand D coord cut bad E a ψ (c.join a r v) =
      Real.exp (-c.outer r) * ψ (c.flags r) *
        ∏ i : ↥E, (D.value a (D.collar a (c.y r i)) (v i) *
          Real.exp (-D.L (D.collar a (c.y r i)) (v i))) := by
  unfold flagIntegrand
  rw [c.core_product, Finset.prod_mul_distrib]
  by_cases hp : ∀ i : ↥E, D.T (D.collar a (c.y r i)) (v i)
  · rw [c.common a r v hp, c.split, neg_add, Real.exp_add, ← Finset.sum_neg_distrib,
      Real.exp_sum]
    ring
  · push Not at hp
    obtain ⟨i,hi⟩ := hp
    have hz : D.value a (D.collar a (c.y r i)) (v i) = 0 :=
      Classical.byContradiction fun ne => hi (D.passes _ _ _ ne)
    rw [Finset.prod_eq_zero (Finset.mem_univ i) hz, mul_zero, zero_mul, mul_zero]

lemma evaluate {B k ε : ℝ} (h : D.Filling B k ε) (a : Bool) (ψ : Flag → ℝ)
    (hi : Integrable (flagIntegrand D coord cut bad E a ψ) dx) :
    (∫ x in S (if a then parity E else false),
      flagIntegrand D coord cut bad E a ψ x ∂dx) =
      c.mult * ∫ r, Real.exp (-c.outer r) * ψ (c.flags r) *
        ∏ i : ↥E, mass D.dv D.A D.L (c.y r i) ∂c.dr := by
  rw [c.haar a _ hi]
  congr 1
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun r => ?_
  simp_rw [c.pointwise]
  rw [integral_const_mul, integral_fintype_prod_eq_prod
    (fun (i : ↥E) (v : V) => D.value a (D.collar a (c.y r i)) v *
      Real.exp (-D.L (D.collar a (c.y r i)) v))]
  simp_rw [D.integrate h]

include c in
/-- Gluing holds for a signed flag observable too, provided it is integrable. -/
theorem glue {B k ε : ℝ} (h : D.Filling B k ε) (ψ : Flag → ℝ)
    (hi : ∀ a, Integrable (flagIntegrand D coord cut bad E a ψ) dx) :
    (∫ x in S (parity E), flagIntegrand D coord cut bad E true ψ x ∂dx) =
      ∫ x in S false, flagIntegrand D coord cut bad E false ψ x ∂dx :=
  (c.evaluate h true ψ (hi true)).trans (c.evaluate h false ψ (hi false)).symm

end Charts

#print axioms Charts.glue

end Disk
