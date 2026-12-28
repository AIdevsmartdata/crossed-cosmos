/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.
-/
import Mathlib
import StatementScreening

/-!
# Electric screening in the infinite states: the statement alone

This file holds eleven short definitions and one statement, `InfiniteVolumeScreening`. It does not prove the statement; `CheckStates.lean` does, from the folder `Ecran`.
It uses Mathlib and, from `Statement.lean`: the group `SU2` (complex 2 × 2 matrices) with its Haar measure `haar`, the torus (`Site`, `Link`), the Wilson `action`, the constant `rate`.

**The model.** The spatial lattice is `ℤ^d` with `d ≥ 2`, and there is ONE periodic time step. A field is a matrix of SU(2) on each spatial link and a matrix `V x` of SU(2) on each site `x`:
the time link which starts at `x` and comes back to `x`. The states are the limits of the Wilson measures of large tori.

**Read this before the statement.**
* Infinite volume means that all the sides of the spatial torus tend to infinity. The lattice spacing is fixed and there is still ONE time step: no continuum limit, no zero temperature limit.
* One of the two functions must be odd under time reflection, which replaces every `V x` by its inverse. Half the trace of `V x` is even, and nothing is said about its correlations.
  So this is not a mass gap, not even for one time step, and it is not the Clay problem.
* The constant `rate d` is about `8·10⁻²⁵` for `d = 2`. At the distance `10²⁴ β` the bound is better than the Cauchy–Schwarz inequality by less than a factor 3. It is a qualitative result.
* Nothing is said about the number of periodic limits, or about the existence of a state `ν` of part 3 other than the periodic limits.

**How to read the symbols.** `A → B → C` reads "if `A` and `B`, then `C`"; so the hypotheses come one after the other, each followed by an arrow. `fun x => f x` is the function that sends `x`
to `f x`. `Fin d` is the set `{0, …, d - 1}`, here the set of the axes, and `ZMod n` the set of the classes modulo `n`. A field `ω` is a pair: `ω.1` holds the matrices of the links, `ω.2` those of
the sites. `Measure X` is the set of the measures on `X` (here on the Borel sets), and `IsProbabilityMeasure μ` means that the total mass of `μ` is 1. `∫ ω, F ω ∂μ` is the integral of `F` for the
measure `μ`; `∀ᵐ ω ∂μ` means "for `μ`-almost every `ω`"; `μ.map T` is the image of `μ` by the map `T`; `ν ≪ μ` means that `ν` is absolutely continuous with respect to `μ`; `Measurable F` means
that `F` is Borel, and `MemLp F 2 μ` that it is square integrable for `μ`; `C(X, ℝ)` is the set of the continuous real functions on `X`; `Tendsto u atTop (𝓝 a)` means that `u k` tends to `a` when
`k` tends to infinity, and `Tendsto u atTop atTop` that `u k` tends to infinity; `conj` is complex conjugation; `Pi.single i 1` is the unit vector of the axis `i`; `(x : ZMod n)` is the class of the
integer `x` modulo `n`.
-/

open MeasureTheory Filter Topology
open scoped ComplexConjugate

noncomputable section

namespace ElectricScreening

variable {d : ℕ}

/-! ## Fields on the infinite lattice -/

/-- The sites of the infinite lattice `ℤ^d`. -/
abbrev ZSite (d : ℕ) := Fin d → ℤ

/-- The spatial links of `ℤ^d`. The link `(x, i)` goes from `x` to `x + e_i`. -/
abbrev ZLink (d : ℕ) := ZSite d × Fin d

/-- A field on `ℤ^d`: a matrix of SU(2) on each spatial link, and a matrix of SU(2) on each site (the time link). The space of all fields has the product topology. It is compact. -/
abbrev ZField (d : ℕ) := (ZLink d → SU2) × (ZSite d → SU2)

/-- Translation: `shift z ω` has at `x` the value of `ω` at `x + z`. -/
def shift (z : ZSite d) (ω : ZField d) : ZField d := (fun l => ω.1 (l.1 + z, l.2), fun x => ω.2 (x + z))

/-- Time reflection: every time link is replaced by its inverse; the spatial links do not change. -/
def timeReflect (ω : ZField d) : ZField d := (ω.1, fun x => (ω.2 x)⁻¹)

/-! ## Periodic limits -/

/-- A field `(U, V)` of the torus with sides `N i`, read periodically on `ℤ^d`: its value at `x` is the value of `(U, V)` at `x` modulo the sides. -/
def unroll (N : Fin d → ℕ) (U : Link N → SU2) (V : Site N → SU2) : ZField d :=
  (fun l => U (fun i => (l.1 i : ZMod (N i)), l.2), fun x => V fun i => (x i : ZMod (N i)))

/-- The mean of `F` on the torus with sides `N i`: the integral of `F` with the weight `exp (β action)` and the product of the Haar measures, divided by the integral of the weight.
When `F` is continuous, so are all these functions, on compact spaces: the integrals exist. -/
def torusMean (N : Fin d → ℕ) [∀ i, NeZero (N i)] (β : ℝ) (F : ZField d → ℝ) : ℝ :=
  (∫ U : Link N → SU2, ∫ V : Site N → SU2, F (unroll N U V) * Real.exp (β * action U V) ∂(Measure.pi fun _ => haar) ∂(Measure.pi fun _ => haar)) /
    ∫ U : Link N → SU2, ∫ V : Site N → SU2, Real.exp (β * action U V) ∂(Measure.pi fun _ => haar) ∂(Measure.pi fun _ => haar)

/-- `μ` is a **periodic limit** at the inverse coupling `β`: it is a probability measure on the fields of `ℤ^d`, and there is a sequence of tori, ALL of whose sides tend to infinity, such that
the mean on the torus of every continuous function `F` tends to the integral of `F` for `μ`. (The text says: "any weak subsequential limit of (1.1) as all spatial periods diverge".
`NeZero (N k i)` says that the side `N k i` is not zero.) -/
def IsPeriodicLimit (β : ℝ) (μ : Measure (ZField d)) : Prop :=
  IsProbabilityMeasure μ ∧ ∃ (N : ℕ → Fin d → ℕ) (_ : ∀ k i, NeZero (N k i)), (∀ i, Tendsto (fun k => N k i) atTop atTop) ∧
    ∀ F : C(ZField d, ℝ), Tendsto (fun k => torusMean (N k) β F) atTop (𝓝 (∫ ω, F ω ∂μ))

/-! ## The bound -/

/-- `F` depends only on the region `P`: two fields with the same values on the sites of `P`, and on the links that have BOTH ends in `P`, give the same value to `F`. -/
def DependsOnlyOn (P : Set (ZSite d)) (F : ZField d → ℂ) : Prop :=
  ∀ ω ω' : ZField d, (∀ x ∈ P, ω.2 x = ω'.2 x) → (∀ x i, x ∈ P → x + Pi.single i 1 ∈ P → ω.1 (x, i) = ω'.1 (x, i)) → F ω = F ω'

/-- `F` is odd in the state `ν`: time reflection changes its sign, for `ν`-almost every field. -/
def IsOdd (ν : Measure (ZField d)) (F : ZField d → ℂ) : Prop := ∀ᵐ ω ∂ν, F (timeReflect ω) = -F ω

/-- **The screening bound in the state `ν`**, formula (1.2) of the text. Take an axis `j` and an integer `t ≥ 0`. Let `F` depend only on the half-space `x_j ≤ 0`, and `G` only on the half-space
`x_j ≥ t`; both are complex valued, Borel and square integrable, and at least one of them is odd. Then `|ν(F̄ G) - conj ν(F) · ν(G)| ≤ exp (-c_d t / β) ‖F‖ ‖G‖`, with the norms of `L²(ν)`. -/
def ScreeningBound (β : ℝ) (ν : Measure (ZField d)) : Prop :=
  ∀ (j : Fin d) (t : ℕ) (F G : ZField d → ℂ), Measurable F → Measurable G → MemLp F 2 ν → MemLp G 2 ν →
    DependsOnlyOn {x | x j ≤ 0} F → DependsOnlyOn {x | (t : ℤ) ≤ x j} G → (IsOdd ν F ∨ IsOdd ν G) →
      ‖∫ ω, conj (F ω) * G ω ∂ν - conj (∫ ω, F ω ∂ν) * ∫ ω, G ω ∂ν‖
        ≤ Real.exp (-(rate d * t / β)) * √(∫ ω, ‖F ω‖ ^ 2 ∂ν) * √(∫ ω, ‖G ω‖ ^ 2 ∂ν)

/-! ## The statement -/

/-- **Theorem 1.1 of the text, for the infinite states** (doi 10.5281/zenodo.25694870). Let `d ≥ 2` and `β ≥ 1`.
1. There is at least one periodic limit.
2. Every periodic limit is invariant under translations and satisfies the screening bound.
3. Every probability measure `ν` that is invariant under translations and absolutely continuous with respect to a periodic limit `μ` satisfies the screening bound.

The last sentence of the theorem, on the transfer operator, is `OddSectorGap` in `Statement.lean`. The text takes `F` and `G` local; this is not needed here. -/
def InfiniteVolumeScreening : Prop :=
  ∀ (d : ℕ) (β : ℝ), 2 ≤ d → 1 ≤ β →
    (∃ μ : Measure (ZField d), IsPeriodicLimit β μ) ∧
    (∀ μ : Measure (ZField d), IsPeriodicLimit β μ → (∀ z, μ.map (shift z) = μ) ∧ ScreeningBound β μ) ∧
    (∀ μ ν : Measure (ZField d), IsPeriodicLimit β μ → IsProbabilityMeasure ν → ν ≪ μ → (∀ z, ν.map (shift z) = ν) → ScreeningBound β ν)

end ElectricScreening
