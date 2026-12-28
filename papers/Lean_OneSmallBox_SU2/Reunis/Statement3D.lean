/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

/-!
# Two inequalities on periodic boxes of one size, and a spectral gap in three dimensions: the statements alone

This file holds definitions and four statements, `AbstractTest`, `WilsonHypotheses`, `GapFromOneBox` and `KernelReadsLattice`. It does not prove them. The proofs are in the folder `OneBox`; the file
`CheckStatement.lean` proves the four statements from it. This file depends on Mathlib only, so that a reader can judge the statements without the proofs. `AbstractTest` is Theorem 1 of the text *Two
inequalities on periodic boxes of one size, and a spectral gap in three dimensions*, called "the text" below; `GapFromOneBox` is its application to SU(2).

Read this before the statements.
* The statements are conditional. The two inequalities between partition functions of finite boxes are HYPOTHESES. For SU(2) they are proved here only at very strong coupling, where the
  conclusion is classical (`CheckStatement.strong_coupling`). At other couplings they are not proved.
* The lattice spacing is fixed. There is no continuum limit, no physical mass, and nothing about dimension four. This is not the Clay problem.
* The gap is that of the transfer operator on finite square slices, per lattice step. It does not depend on the slice.
-/

open MeasureTheory

noncomputable section

namespace OneBoxTest

/-! ## The two inequalities -/

/-- `(-1) ^ (h x)`. -/
def sign (h x : Bool) : ℝ := if h && x then -1 else 1

/-- `w_h(a,b,c)`, `h = (h₀,h₁,h₂)`: the mean of the eight numbers `Z x y z a b c` with the signs `(-1)^(h·κ)`, `κ = (x,y,z)`. For `h = 0` it is the plain mean `W`.
`Z x y z a b c` is a partition function on the periodic box `a × b × c`; the twists `x`, `y`, `z` belong to the axes 0, 1, 2. -/
def w (Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (h₀ h₁ h₂ : Bool) (a b c : ℕ) : ℝ :=
  (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, sign h₀ x * sign h₁ y * sign h₂ z * Z x y z a b c) / 8

/-- **The two inequalities** on the boxes `(3n/2) × 2n × 2n` and `2n × 2n × 2n`: `W(3n/2,2n,2n)⁴ ≤ 1.026 W(2n,2n,2n)³` and `w₀₁₀(3n/2,2n,2n) ≤ W(3n/2,2n,2n) / 10`. -/
def TwoInequalities (Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (n : ℕ) : Prop :=
  w Z false false false (3 * n / 2) (2 * n) (2 * n) ^ 4 ≤ 1.026 * w Z false false false (2 * n) (2 * n) (2 * n) ^ 3 ∧
  w Z false true false (3 * n / 2) (2 * n) (2 * n) ≤ 1 / 10 * w Z false false false (3 * n / 2) (2 * n) (2 * n)

/-! ## The abstract test -/

/-- The lengths for which the hypotheses are asked: multiples of `d`, at least 2. With `d = 2` these are the positive even lengths. -/
def Length (d a : ℕ) : Prop := d ∣ a ∧ 2 ≤ a

/-- Hypothesis (S): symmetry under permutations of the axes, the lengths and the twists together. Two transpositions generate all permutations. -/
def AxisSymmetric (d : ℕ) (Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) : Prop :=
  ∀ (x y z : Bool) (a b c : ℕ), Length d a → Length d b → Length d c → Z x y z a b c = Z y x z b a c ∧ Z x y z a b c = Z x z y a c b

/-- `S` has the trace `τ`: the sum of the diagonal elements is `τ` in every Hilbert basis. -/
def HasTrace {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] (S : H →L[ℂ] H) (τ : ℝ) : Prop :=
  ∀ {J : Type} (e : HilbertBasis J ℂ H), HasSum (fun j => inner ℂ (e j) (S (e j))) (τ : ℂ)

/-- Hypothesis (T) for the section `b × c`, with the axis 0 as the time and the twist `x`: on a Hilbert space `H` there are a bounded operator `T ≥ 0` such that `T ^ 2` is trace class and two self-adjoint
involutions `C₁`, `C₂`, all commuting, and `Z x y z a b c = Tr (C₂ ^ y C₁ ^ z T ^ a)` for every length `a`. By (S) it is enough to ask this for the axis 0. -/
structure TransferData (d : ℕ) (Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ) (x : Bool) (b c : ℕ) (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] where
  T : H →L[ℂ] H
  C₁ : H →L[ℂ] H
  C₂ : H →L[ℂ] H
  T_pos : T.IsPositive
  C₁_symm : (C₁ : H →ₗ[ℂ] H).IsSymmetric
  C₂_symm : (C₂ : H →ₗ[ℂ] H).IsSymmetric
  C₁_sq : C₁ * C₁ = 1
  C₂_sq : C₂ * C₂ = 1
  T_C₁ : T * C₁ = C₁ * T
  T_C₂ : T * C₂ = C₂ * T
  C₁_C₂ : C₁ * C₂ = C₂ * C₁
  sq_trace : ∃ τ : ℝ, HasTrace (T ^ 2) τ
  trace : ∀ {a : ℕ}, Length d a → ∀ y z : Bool, HasTrace ((if y then C₂ else 1) * (if z then C₁ else 1) * T ^ a) (Z x y z a b c)

/-- **Statement 1 (the abstract test).** Assume (S), and (T) for all sections and both twists, for the lengths which are multiples of `d ≥ 1` and at least 2. Let `n` be a positive multiple of `2 d` with
`W(2n,2n,2n) > 0`, for which the two inequalities hold, and let `M ≥ 8n` be a multiple of `d`. THEN the transfer operator `T` without twist on the section `M × M` has a unit eigenvector `Ω` with an eigenvalue
`lam > 0`, and `‖T v‖ ≤ lam e^{-1/(12n)} ‖v‖` for every `v` orthogonal to `Ω`. In other words `log (λ₀ / λ₁) ≥ 1 / (12 n)` for the two largest eigenvalues, and the bound does not depend on `M`. The text has
`d = 2` (even lengths, `4 ∣ n`), and `d = 1` in the remark after the theorem (all lengths at least 2, `n` even). -/
def AbstractTest : Prop :=
  ∀ d : ℕ, 0 < d → ∀ Z : Bool → Bool → Bool → ℕ → ℕ → ℕ → ℝ, AxisSymmetric d Z →
    (∀ (x : Bool) (b c : ℕ), Length d b → Length d c →
      ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H), Nonempty (TransferData d Z x b c H)) →
    ∀ n : ℕ, 0 < n → 2 * d ∣ n → 0 < w Z false false false (2 * n) (2 * n) (2 * n) → TwoInequalities Z n → ∀ M : ℕ, d ∣ M → 8 * n ≤ M →
      ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] (D : TransferData d Z false M M H),
        ∃ (Ω : H) (lam : ℝ), ‖Ω‖ = 1 ∧ 0 < lam ∧ D.T Ω = (lam : ℂ) • Ω ∧ ∀ v, inner ℂ Ω v = 0 → ‖D.T v‖ ≤ lam * Real.exp (-(1 / (12 * n))) * ‖v‖

/-! ## SU(2) lattice gauge theory on a periodic box, with centre twists -/

/-- The point after `x` on a cycle of `n` points. -/
def next {n : ℕ} (x : Fin n) : Fin n :=
  ⟨(x.val + 1) % n, Nat.mod_lt _ (lt_of_le_of_lt (Nat.zero_le x.val) x.isLt)⟩

abbrev Site (a b c : ℕ) := Fin a × Fin b × Fin c

/-- A link is given by its origin and its axis. -/
abbrev Link (a b c : ℕ) := Site a b c × Fin 3

/-- The coordinate planes `i < j`. -/
abbrev Plane := {p : Fin 3 × Fin 3 // p.1 < p.2}

/-- One step along the axis `i`. -/
def step (a b c : ℕ) (v : Site a b c) (i : Fin 3) : Site a b c :=
  let (x, y, z) := v
  if i = 0 then (next x, y, z)
  else if i = 1 then (x, next y, z)
  else (x, y, next z)

/-- SU(2): complex 2 × 2 matrices, unitary, of determinant one. -/
abbrev SU2 := Matrix.specialUnitaryGroup (Fin 2) ℂ

instance : MeasurableSpace SU2 := borel SU2
instance : BorelSpace SU2 := ⟨rfl⟩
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

/-- The product around the plaquette `(v, i < j)`: `U(v,i) U(v+i,j) U(v+j,i)⁻¹ U(v,j)⁻¹`. -/
def plaquette (a b c : ℕ) (U : Link a b c → SU2) (p : Site a b c × Plane) : SU2 :=
  U (p.1, p.2.val.1) * U (step a b c p.1 p.2.val.1, p.2.val.2) *
    (U (step a b c p.1 p.2.val.2, p.2.val.1))⁻¹ * (U (p.1, p.2.val.2))⁻¹

/-- The sign of a plaquette under the twists `x`, `y`, `z`: `-1` on the flipped plaquettes, `1` elsewhere. `p.1` is the origin of the plaquette and `p.2` its plane.
The twist `x` flips the plaquettes of the plane (1,2) whose origin has the coordinates 1 and 2 equal to 0; `y`: plane (0,2), coordinates 0 and 2 equal to 0; `z`: plane (0,1), coordinates 0 and 1 equal
to 0. -/
def twistSign (x y z : Bool) {a b c : ℕ} (p : Site a b c × Plane) : ℝ :=
  if (x = true ∧ p.2.val.1.val = 1 ∧ p.2.val.2.val = 2 ∧ p.1.2.1.val = 0 ∧ p.1.2.2.val = 0) ∨
      (y = true ∧ p.2.val.1.val = 0 ∧ p.2.val.2.val = 2 ∧ p.1.1.val = 0 ∧ p.1.2.2.val = 0) ∨
      (z = true ∧ p.2.val.1.val = 0 ∧ p.2.val.2.val = 1 ∧ p.1.1.val = 0 ∧ p.1.2.1.val = 0) then -1 else 1

/-- The Wilson action `∑ (1 - ½ tr U_p)`, where the flipped plaquettes have the opposite trace. -/
def twistedAction (x y z : Bool) (a b c : ℕ) (U : Link a b c → SU2) : ℝ :=
  ∑ p : Site a b c × Plane, (1 - twistSign x y z p * halfTrace (plaquette a b c U p))

/-- The partition function of the periodic box `a × b × c` at the coupling `β`, with the twists `x`, `y`, `z`. -/
def Ztwisted (β : ℝ) (x y z : Bool) (a b c : ℕ) : ℝ :=
  ∫ U : Link a b c → SU2, Real.exp (-β * twistedAction x y z a b c U) ∂(Measure.pi fun _ => haar)

/-! ## The transfer operator of a square slice -/

/-- The fields on the links of the periodic square `M × M`. A link is given by its origin and its axis. -/
abbrev Slice (M : ℕ) := (Fin M × Fin M) × Fin 2 → SU2

/-- One step along the axis `i` of the square. -/
def step2 {M : ℕ} (v : Fin M × Fin M) (i : Fin 2) : Fin M × Fin M := if i = 0 then (next v.1, v.2) else (v.1, next v.2)

/-- The Wilson action of the plaquettes in the slice. -/
def sliceAction {M : ℕ} (U : Slice M) : ℝ :=
  ∑ v : Fin M × Fin M, (1 - halfTrace (U (v, 0) * U (step2 v 0, 1) * (U (step2 v 1, 0))⁻¹ * (U (v, 1))⁻¹))

/-- The Wilson action of the plaquettes between two neighbouring slices `U`, `U'`; `h v` is the link from the site `v` of `U` to the same site of `U'`. -/
def layerAction {M : ℕ} (U : Slice M) (h : Fin M × Fin M → SU2) (U' : Slice M) : ℝ :=
  ∑ e : (Fin M × Fin M) × Fin 2, (1 - halfTrace (U e * h (step2 e.1 e.2) * (U' e)⁻¹ * (h e.1)⁻¹))

/-- The kernel of the transfer operator: half of the action of each slice, and the integral over the links between them. -/
def transferKernel (β : ℝ) (M : ℕ) (U U' : Slice M) : ℝ :=
  Real.exp (-β / 2 * sliceAction U) * (∫ h : Fin M × Fin M → SU2, Real.exp (-β * layerAction U h U') ∂(Measure.pi fun _ => haar)) * Real.exp (-β / 2 * sliceAction U')

/-- The product of the Haar measures on a slice. -/
def sliceMeasure (M : ℕ) : Measure (Slice M) := Measure.pi fun _ => haar

/-- **Gap `m` of the transfer operator** `T` on the real `L²` of the slice `M × M`: there is a continuous, strictly positive eigenfunction `ψ` with an eigenvalue `lam > 0`, and `‖T f‖ ≤ lam e^{-m} ‖f‖` for
every `f` orthogonal to `ψ`. So all the other eigenvalues are at most `lam e^{-m}` in absolute value. -/
def Gap (β : ℝ) (M : ℕ) (m : ℝ) : Prop :=
  ∃ (ψ : Slice M → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ U, 0 < ψ U) ∧ (∀ U, ∫ U', transferKernel β M U U' * ψ U' ∂sliceMeasure M = lam * ψ U) ∧
    ∀ f : Slice M → ℝ, MemLp f 2 (sliceMeasure M) → ∫ U, f U * ψ U ∂sliceMeasure M = 0 →
      ∫ U, (∫ U', transferKernel β M U U' * f U' ∂sliceMeasure M) ^ 2 ∂sliceMeasure M ≤ (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂sliceMeasure M

/-! ## The statements for SU(2) -/

/-- **Statement 2.** For `β ≥ 0` the partition functions of SU(2) satisfy (S) and (T) for all sides at least 2. -/
def WilsonHypotheses : Prop :=
  ∀ β : ℝ, 0 ≤ β → AxisSymmetric 1 (Ztwisted β) ∧ ∀ (x : Bool) (b c : ℕ), Length 1 b → Length 1 c →
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H), Nonempty (TransferData 1 (Ztwisted β) x b c H)

/-- **Statement 3 (SU(2), Haar integrals).** For every `β ≥ 0` and every positive even `n`: IF the two inequalities hold for the partition functions of this one size, THEN on every slice `M × M` with
`M ≥ 8n` the transfer operator has the gap `1/(12n)` per lattice step. The gap does not depend on `M`. -/
def GapFromOneBox : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∀ n : ℕ, 0 < n → 2 ∣ n → TwoInequalities (Ztwisted β) n → ∀ M : ℕ, 8 * n ≤ M → Gap β M (1 / (12 * n))

/-- **Statement 4.** The kernel above is the transfer kernel of the lattice: the partition function without twist of the box `M × M × m` is the trace of the power `m` of the operator. -/
def KernelReadsLattice : Prop :=
  ∀ (β : ℝ) (M m : ℕ), Ztwisted β false false false M M m = ∫ U : Fin m → Slice M, ∏ t, transferKernel β M (U t) (U (next t)) ∂(Measure.pi fun _ => sliceMeasure M)

end OneBoxTest
