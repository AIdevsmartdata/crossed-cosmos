/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

/-!
# Electric screening in the SU(2) Wilson model with one periodic time step: the statements alone

This file holds definitions and two statements, `Screening` and `OddSectorGap`. It does not prove them. The proofs are in the folder `Ecran`; the file `CheckStatement.lean` proves both statements from it.
It depends on Mathlib only, so that a reader can judge the statements without the proofs.

**The model.** A spatial torus of dimension `d ≥ 2` with sides `N i ≥ 4`; a matrix `U (x, μ)` of SU(2) on each spatial link; ONE periodic time step, hence one matrix `V x` of SU(2) on each site
(the time link which starts at `x` and comes back to `x`); the Wilson weight `exp (β ∑_p ½ tr U_p)`, over all plaquettes.

**Read this before the statements.**
* The volume is finite and the bound does not depend on it. The lattice spacing is fixed, and there is ONE time step. There is no continuum limit and no zero temperature limit here.
* Only products with an ODD number of vector coordinates in `A` and in `B` are covered. Half the trace of `V x` is the coordinate 0; it is even under time reflection, and nothing is said about its correlations.
  So this is not a mass gap, not even for one time step, and it is not the Clay problem.
* The constant `rate d` is about `8·10⁻²⁵` for `d = 2`: the bound says nothing before a distance of order `10²⁴ β`. It is a qualitative result.
* The absolute value is inside the mean over `U`. Without it the left side would vanish for two distinct sites, by gauge invariance.
-/

open MeasureTheory

noncomputable section

namespace ElectricScreening

/-! ## The group -/

/-- SU(2): complex 2 × 2 matrices, unitary, of determinant one. -/
abbrev SU2 := Matrix.specialUnitaryGroup (Fin 2) ℂ

instance : ContinuousInv SU2 := ⟨Continuous.subtype_mk (continuous_star.comp continuous_subtype_val) _⟩
instance : IsTopologicalGroup SU2 := {}
instance : CompactSpace SU2 := by
  have hK : IsCompact (Set.univ.pi fun _ : Fin 2 => Set.univ.pi fun _ : Fin 2 => Metric.closedBall (0 : ℂ) 1) :=
    isCompact_univ_pi fun _ => isCompact_univ_pi fun _ => isCompact_closedBall 0 1
  have hc : IsClosed {A : Matrix (Fin 2) (Fin 2) ℂ | star A * A = 1 ∧ A * star A = 1 ∧ A.det = 1} :=
    (isClosed_eq (continuous_star.mul continuous_id) continuous_const).inter
      ((isClosed_eq (continuous_id.mul continuous_star) continuous_const).inter
        (isClosed_eq (Continuous.matrix_det continuous_id) continuous_const))
  have hs : ((SU2 : Set (Matrix (Fin 2) (Fin 2) ℂ))) = {A | star A * A = 1 ∧ A * star A = 1 ∧ A.det = 1} := by
    ext A
    simp only [SetLike.mem_coe, Matrix.mem_specialUnitaryGroup_iff, Set.mem_ofPred_eq]
    exact ⟨fun h => ⟨(Unitary.mem_iff.1 h.1).1, (Unitary.mem_iff.1 h.1).2, h.2⟩, fun h => ⟨Unitary.mem_iff.2 ⟨h.1, h.2.1⟩, h.2.2⟩⟩
  refine isCompact_iff_compactSpace.1 (hK.of_isClosed_subset (hs ▸ hc) ?_)
  intro A hA i _ j _
  simpa using entry_norm_bound_of_unitary (Matrix.mem_specialUnitaryGroup_iff.1 hA).1 i j

/-- The normalised Haar measure of SU(2). -/
def haar : Measure SU2 := Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts SU2)

/-- Half the trace (a real number for a matrix of SU(2)). -/
def halfTrace (g : SU2) : ℝ := (Matrix.trace (g : Matrix (Fin 2) (Fin 2) ℂ)).re / 2

/-- The four real coordinates of `g = !![v₀ + i v₁, v₂ + i v₃; -v₂ + i v₃, v₀ - i v₁]`. The coordinate 0 is half the trace. The coordinates 1, 2, 3 (the vector part) change sign under `g ↦ g⁻¹`,
which is time reflection when `g` is a time link. -/
def coord (g : SU2) : Fin 4 → ℝ :=
  ![((g : Matrix (Fin 2) (Fin 2) ℂ) 0 0).re, ((g : Matrix (Fin 2) (Fin 2) ℂ) 0 0).im, ((g : Matrix (Fin 2) (Fin 2) ℂ) 0 1).re, ((g : Matrix (Fin 2) (Fin 2) ℂ) 0 1).im]

/-! ## The lattice and the measure -/

variable {d : ℕ}

/-- The sites of the torus with sides `N i`. -/
abbrev Site (N : Fin d → ℕ) := (i : Fin d) → ZMod (N i)

/-- The spatial links. The link `(x, μ)` goes from `x` to `x + e_μ`. -/
abbrev Link (N : Fin d → ℕ) := Site N × Fin d

/-- The unit vector of the axis `μ`. -/
def e (N : Fin d → ℕ) (μ : Fin d) : Site N := Pi.single μ 1

/-- The nearest neighbour graph of the torus. Distances are graph distances. -/
def torus (N : Fin d → ℕ) : SimpleGraph (Site N) := SimpleGraph.fromRel fun x y => ∃ μ, y = x + e N μ

/-- The Wilson action `∑_p ½ tr U_p` with one periodic time step. First the spatial plaquettes, once each (`μ < ν`); then the plaquettes which contain the time direction, one for each spatial link:
`V_x`, the link from `x` to `y = x + e_μ`, the inverse of `V_y`, and the same link backwards. -/
def action {N : Fin d → ℕ} [∀ i, NeZero (N i)] (U : Link N → SU2) (V : Site N → SU2) : ℝ :=
  (∑ x : Site N, ∑ μ : Fin d, ∑ ν : Fin d,
      if μ < ν then halfTrace (U (x, μ) * U (x + e N μ, ν) * (U (x + e N ν, μ))⁻¹ * (U (x, ν))⁻¹) else 0) +
    ∑ x : Site N, ∑ μ : Fin d, halfTrace (V x * U (x, μ) * (V (x + e N μ))⁻¹ * (U (x, μ))⁻¹)

/-- `E |E[F(V) | U]|` for the probability measure `Z⁻¹ exp (β action) dU dV` (product of Haar measures): the mean over the spatial links `U` of the absolute value of the conditional mean of `F(V)` given `U`.
The conditional mean is `∫ F(V) w dV / ∫ w dV` and the density of `U` is `∫ w dV / Z`, with `w = exp (β action)`; so the product is `Z⁻¹ ∫ |∫ F(V) w dV| dU`. -/
def meanAbsCond (N : Fin d → ℕ) [∀ i, NeZero (N i)] (β : ℝ) (F : (Site N → SU2) → ℝ) : ℝ :=
  (∫ U : Link N → SU2, |∫ V : Site N → SU2, F V * Real.exp (β * action U V) ∂(Measure.pi fun _ => haar)| ∂(Measure.pi fun _ => haar)) /
    ∫ U : Link N → SU2, ∫ V : Site N → SU2, Real.exp (β * action U V) ∂(Measure.pi fun _ => haar) ∂(Measure.pi fun _ => haar)

/-! ## The statement -/

/-- The constant `c_d` of the text, formula (3.1). -/
def rate (d : ℕ) : ℝ :=
  let ρ : ℝ := (1 / (2 * (8 * d + 8 + 9 / 4))) ^ 8
  ρ / (1 + 3 * ρ) * (3 / ((d + 1) * 2 ^ 28)) / 78

/-- **Proposition 2.1 of the text** (doi 10.5281/zenodo.25694870). For `β ≥ 1` and every torus with sides at least 4: let `M` be a product of `q` coordinates of the time links at sites of `A ∪ B`, with
an odd number of vector coordinates at sites of `A` and an odd number at sites of `B`. If `A` and `B` are at distance at least `D`, then
`E |E[M | U]| ≤ 2 (1 + q) e^{q/2} exp (-c_d D / β)`. -/
def Screening : Prop :=
  ∀ (d : ℕ) (N : Fin d → ℕ) [∀ i, NeZero (N i)], 2 ≤ d → (∀ i, 4 ≤ N i) → ∀ β : ℝ, 1 ≤ β →
    ∀ A B : Set (Site N), Disjoint A B → ∀ D : ℕ, (∀ x ∈ A, ∀ y ∈ B, D ≤ (torus N).dist x y) →
      ∀ (q : ℕ) (x : Fin q → Site N) (i : Fin q → Fin 4), (∀ a, x a ∈ A ∪ B) →
        Odd {a | x a ∈ A ∧ i a ≠ 0}.ncard → Odd {a | x a ∈ B ∧ i a ≠ 0}.ncard →
          meanAbsCond N β (fun V => ∏ a, coord (V (x a)) (i a)) ≤ 2 * (1 + q) * Real.exp (q / 2) * Real.exp (-(rate d * D / β))

/-! ## The transfer operator

The same torus, of dimension `d + 1`, is read slice by slice across one axis. A slice is a torus of dimension `d` with its links and its time links. The theorem `Ecran.lecture_Z` proves that the partition function of
the torus is the trace of a power of the operator with the kernel below, and `Ecran.lecture_tore` the same for means: this is what "transfer operator" means. -/

/-- A slice: the spatial links and the time links of a torus with sides `N`. -/
abbrev Slice (N : Fin d → ℕ) := (Link N → SU2) × (Site N → SU2)

/-- The product of the Haar measures on a slice. -/
def sliceMeasure (N : Fin d → ℕ) [∀ i, NeZero (N i)] : Measure (Slice N) := (Measure.pi fun _ => haar).prod (Measure.pi fun _ => haar)

/-- Time reflection: the inverse of every time link. -/
def reflect {N : Fin d → ℕ} (X : Slice N) : Slice N := (X.1, fun y => (X.2 y)⁻¹)

/-- The kernel of the transfer operator, formula (4.1) of the text. Each slice counts for one half; `h y` is the link from the site `y` of the slice `X` to the same site of the slice `X'`. Between the two slices
there is one spatial plaquette for each link of the slice, and one plaquette with the time direction for each site. -/
def transferKernel {N : Fin d → ℕ} [∀ i, NeZero (N i)] (β : ℝ) (X X' : Slice N) : ℝ :=
  Real.exp (β * (action X.1 X.2 + action X'.1 X'.2) / 2) *
    ∫ h : Site N → SU2, Real.exp (β * ((∑ x : Site N, ∑ μ : Fin d, halfTrace (X.1 (x, μ) * h (x + e N μ) * (X'.1 (x, μ))⁻¹ * (h x)⁻¹)) +
      ∑ y : Site N, halfTrace (X.2 y * h y * (X'.2 y)⁻¹ * (h y)⁻¹))) ∂(Measure.pi fun _ => haar)

/-- **Last assertion of Theorem 1.1 of the text**, for real functions. For `β ≥ 1`, on every section of dimension at least one with sides at least 4 (so in space dimension `d + 2`): the transfer operator has a
continuous, strictly positive eigenfunction `ψ`, even under time reflection; its eigenvalue `lam > 0` is the norm of the operator on `L²`; and on the functions that are odd under time reflection the norm is at most
`lam · exp (-c / β)`, where `c` is the constant of the text for the space dimension `d + 2`. The section does not enter the constant. -/
def OddSectorGap : Prop :=
  ∀ (d : ℕ) (N : Fin (d + 1) → ℕ) [∀ i, NeZero (N i)], (∀ i, 4 ≤ N i) → ∀ β : ℝ, 1 ≤ β →
    ∃ (ψ : Slice N → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ X, 0 < ψ X) ∧ (∀ X, ψ (reflect X) = ψ X) ∧
      (∀ X, ∫ Y, transferKernel β X Y * ψ Y ∂sliceMeasure N = lam * ψ X) ∧
      (∀ f : Slice N → ℝ, MemLp f 2 (sliceMeasure N) →
        ∫ X, (∫ Y, transferKernel β X Y * f Y ∂sliceMeasure N) ^ 2 ∂sliceMeasure N ≤ lam ^ 2 * ∫ X, f X ^ 2 ∂sliceMeasure N) ∧
      ∀ f : Slice N → ℝ, MemLp f 2 (sliceMeasure N) → (∀ᵐ X ∂sliceMeasure N, f (reflect X) = -f X) →
        ∫ X, (∫ Y, transferKernel β X Y * f Y ∂sliceMeasure N) ^ 2 ∂sliceMeasure N ≤ (lam * Real.exp (-(rate (d + 2) / β))) ^ 2 * ∫ X, f X ^ 2 ∂sliceMeasure N

end ElectricScreening
