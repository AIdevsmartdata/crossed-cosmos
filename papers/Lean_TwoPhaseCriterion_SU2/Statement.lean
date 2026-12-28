/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

/-!
# One inequality on two small boxes, for SU(2) lattice gauge theory with a short periodic axis: the statements alone

This file holds definitions and eight statements: `NeutralGapFromOneBox`, `NeutralGapFromOrder`, `SignIsOdd`, `NeutralGapFromThickOrder`, `TwoVacuaFromOneBox`, `KernelReadsLattice`, `LimitBelowThreshold`,
`FalseAtZero`. It does not prove them. The proofs are in the folders `TwoPhase` and `OneBox`; the file `CheckStatement.lean` proves the eight statements from them. This file depends on Mathlib only, so that a
reader can judge the statements without the proofs.

Read this before the statements.
* The statements about a gap are conditional. The inequality between partition functions of two finite boxes is a HYPOTHESIS. It is not proved here at any coupling. At `β = 0` it is false (`FalseAtZero`):
  it describes the ordered phase, at large `β`. The texts which use the criterion prove the inequality for large `β` by an analysis which is not in Lean.
* The lattice is three-dimensional and one of its three axes has a fixed number `s ≥ 1` of sites. The lattice spacing is fixed. There is no continuum limit, no physical mass, and nothing about dimension
  four. This is not the Clay problem.
* The bounds do not depend on `s`, nor on the width `L` of the slice. The coupling `β` enters only through the hypothesis.
-/

open MeasureTheory

noncomputable section

namespace OneInequality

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

/-- The element `-1` of SU(2), the generator of its centre. -/
def minusOne : SU2 := ⟨-1, Matrix.mem_specialUnitaryGroup_iff.2 ⟨Unitary.mem_iff.2 ⟨by simp, by simp⟩, by simp [Matrix.det_fin_two]⟩⟩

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
to 0. So a twist flips one plaquette for each point of the third axis. -/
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

/-! ## The two sums of partition functions. The axis 0 is the short axis, with `s` sites -/

/-- `P(a,b)`: a quarter of the sum of the eight partition functions of the box `s × a × b`. -/
def P (β : ℝ) (s a b : ℕ) : ℝ := (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Ztwisted β x y z s a b) / 4

/-- `W(a,b)`: half of the sum over the four twists of the two planes which contain the short axis. -/
def W (β : ℝ) (s a b : ℕ) : ℝ := (∑ y : Bool, ∑ z : Bool, Ztwisted β false y z s a b) / 2

/-! ## The transfer operator along the axis 2, on the slices `s × L` -/

/-- The fields on the links of the periodic rectangle `s × L`. A link is given by its origin and its axis; the axis 0 is the short one. -/
abbrev Slice (s L : ℕ) := (Fin s × Fin L) × Fin 2 → SU2

/-- One step along the axis `i` of the rectangle. -/
def step2 {s L : ℕ} (v : Fin s × Fin L) (i : Fin 2) : Fin s × Fin L := if i = 0 then (next v.1, v.2) else (v.1, next v.2)

/-- The Wilson action of the plaquettes in the slice. With `z = true` the plaquette with the origin (0,0) has the opposite trace. -/
def sliceAction (z : Bool) {s L : ℕ} (U : Slice s L) : ℝ :=
  ∑ v : Fin s × Fin L, (1 - (if z = true ∧ v.1.val = 0 ∧ v.2.val = 0 then -1 else 1) * halfTrace (U (v, 0) * U (step2 v 0, 1) * (U (step2 v 1, 0))⁻¹ * (U (v, 1))⁻¹))

/-- The Wilson action of the plaquettes between two neighbouring slices `U`, `U'`; `h v` is the link from the site `v` of `U` to the same site of `U'`. -/
def layerAction {s L : ℕ} (U : Slice s L) (h : Fin s × Fin L → SU2) (U' : Slice s L) : ℝ :=
  ∑ e : (Fin s × Fin L) × Fin 2, (1 - halfTrace (U e * h (step2 e.1 e.2) * (U' e)⁻¹ * (h e.1)⁻¹))

/-- The kernel of the transfer operator: half of the action of each slice, and the integral over the links between them. The ordinary operator has `z = false`. -/
def transferKernel (β : ℝ) (z : Bool) (s L : ℕ) (U U' : Slice s L) : ℝ :=
  Real.exp (-β / 2 * sliceAction z U) * (∫ h : Fin s × Fin L → SU2, Real.exp (-β * layerAction U h U') ∂(Measure.pi fun _ => haar)) * Real.exp (-β / 2 * sliceAction z U')

/-- The product of the Haar measures on a slice. -/
def sliceMeasure (s L : ℕ) : Measure (Slice s L) := Measure.pi fun _ => haar

/-- The centre symmetry: the sign of the links along the short axis is changed, in the layer 0. A line which winds once around the short axis changes its sign. -/
def centre {s L : ℕ} (U : Slice s L) : Slice s L := fun e => if e.2.val = 0 ∧ e.1.1.val = 0 then minusOne * U e else U e

/-- The same for the long axis of the slice: the sign of the links along the axis 1 with origin 0 on this axis. -/
def seam {s L : ℕ} (U : Slice s L) : Slice s L := fun e => if e.2.val = 1 ∧ e.1.2.val = 0 then minusOne * U e else U e

/-- **Gap `m` in the neutral sector.** The transfer operator `T` on the real `L²` of the slice `s × L` has a continuous, strictly positive eigenfunction `ψ` with an eigenvalue `lam > 0`; and
`‖T f‖ ≤ lam e^{-m} ‖f‖` for every `f` which is even under `centre` and `seam` and orthogonal to `ψ`. Moreover `P(u,L)` is `lam ^ u` up to the factor `1 + e^{-m u}`, for the lengths `u ≥ L/2`: the
contribution of all the other eigenvalues of the neutral sectors to this trace is at most `lam ^ u e^{-m u}`. -/
def NeutralGap (β : ℝ) (s L : ℕ) (m : ℝ) : Prop :=
  ∃ (ψ : Slice s L → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ U, 0 < ψ U) ∧ (∀ U, ∫ U', transferKernel β false s L U U' * ψ U' ∂sliceMeasure s L = lam * ψ U) ∧
    (∀ f : Slice s L → ℝ, MemLp f 2 (sliceMeasure s L) → (∀ᵐ U ∂sliceMeasure s L, f (centre U) = f U) → (∀ᵐ U ∂sliceMeasure s L, f (seam U) = f U) → ∫ U, f U * ψ U ∂sliceMeasure s L = 0 →
      ∫ U, (∫ U', transferKernel β false s L U U' * f U' ∂sliceMeasure s L) ^ 2 ∂sliceMeasure s L ≤ (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂sliceMeasure s L) ∧
    (∀ u : ℕ, 2 ≤ u → lam ^ u ≤ P β s u L) ∧ ∀ u : ℕ, 2 ≤ u → L ≤ 2 * u → P β s u L ≤ (1 + Real.exp (-(m * u))) * lam ^ u

/-- **Two vacua, and a gap `m` above them.** `T` has a continuous, strictly positive eigenfunction `ψ`, even under the centre, with the eigenvalue `lam`, and a continuous eigenfunction `φ ≠ 0`, odd under the
centre, with an eigenvalue `mu` between `lam e^{-m}` and `lam`; the relative distance of `mu` and `lam` is at most `ε`; and `‖T f‖ ≤ lam e^{-m} ‖f‖` for every `f` orthogonal to `ψ` and `φ`. So `T` has
exactly two eigenvalues larger than `lam e^{-m}`, counted with multiplicity. Moreover the ordinary partition function of the box `s × L × u` is `lam ^ u + mu ^ u` up to `2 lam ^ u e^{-m u}`, for the lengths
`u ≥ L`. -/
def TwoVacua (β : ℝ) (s L : ℕ) (m ε : ℝ) : Prop :=
  ∃ (ψ φ : Slice s L → ℝ) (lam mu : ℝ), 0 < lam ∧ lam * Real.exp (-m) < mu ∧ mu ≤ lam ∧ (1 - ε) * lam ≤ mu ∧ Continuous ψ ∧ Continuous φ ∧ (∀ U, 0 < ψ U) ∧ φ ≠ 0 ∧
    (∀ U, ψ (centre U) = ψ U) ∧ (∀ U, φ (centre U) = -φ U) ∧
    (∀ U, ∫ U', transferKernel β false s L U U' * ψ U' ∂sliceMeasure s L = lam * ψ U) ∧ (∀ U, ∫ U', transferKernel β false s L U U' * φ U' ∂sliceMeasure s L = mu * φ U) ∧
    (∀ f : Slice s L → ℝ, MemLp f 2 (sliceMeasure s L) → ∫ U, f U * ψ U ∂sliceMeasure s L = 0 → ∫ U, f U * φ U ∂sliceMeasure s L = 0 →
      ∫ U, (∫ U', transferKernel β false s L U U' * f U' ∂sliceMeasure s L) ^ 2 ∂sliceMeasure s L ≤ (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂sliceMeasure s L) ∧
    (∀ u : ℕ, 2 ≤ u → lam ^ u + mu ^ u ≤ Ztwisted β false false false s L u) ∧ ∀ u : ℕ, 2 ≤ u → L ≤ u → Ztwisted β false false false s L u ≤ lam ^ u + mu ^ u + 2 * (lam * Real.exp (-m)) ^ u

/-! ## An order parameter on the box `s × a × b` -/

/-- The expectation of `F` under the Wilson measure of the periodic box `a × b × c`, without twist. -/
def mean (β : ℝ) (a b c : ℕ) (F : (Link a b c → SU2) → ℝ) : ℝ :=
  (∫ U : Link a b c → SU2, F U * Real.exp (-β * twistedAction false false false a b c U) ∂(Measure.pi fun _ => haar)) / Ztwisted β false false false a b c

/-- The slice of the box `s × a × b` at the coordinate `t < a` of the axis 1: its links have the axes 0 and 2, and it is a slice `s × b`. -/
def slice1 {s a b : ℕ} (t : ℕ) (U : Link s a b → SU2) : Slice s b := fun e => if h : t < a then U ((e.1.1, ⟨t, h⟩, e.1.2), if e.2 = 0 then 0 else 2) else 1

/-- The slice at the coordinate `t < b` of the axis 2: its links have the axes 0 and 1, and it is a slice `s × a`. -/
def slice2 {s a b : ℕ} (t : ℕ) (U : Link s a b → SU2) : Slice s a := fun e => if h : t < b then U ((e.1.1, e.1.2, ⟨t, h⟩), if e.2 = 0 then 0 else 1) else 1

/-- An observable of a slice which is measurable, bounded by 1, and odd under the centre. -/
structure OddObservable {s L : ℕ} (M : Slice s L → ℝ) : Prop where
  measurable : Measurable M
  bounded : ∀ U, |M U| ≤ 1
  odd : ∀ᵐ U ∂sliceMeasure s L, M (centre U) = -M U

/-- The order parameter of the texts: the sign of the sum, over the long axis, of the traces of the lines which wind once around the short axis. The sign of 0 is 0. -/
def orderSign {s L : ℕ} (U : Slice s L) : ℝ := Real.sign (∑ j : Fin L, halfTrace (List.ofFn fun i : Fin s => U ((i, j), 0)).prod)

/-- Translation of the fields of the periodic box `a × b × c` by `t` steps along the axis 2. -/
def translate {a b c : ℕ} (t : ℕ) (U : Link a b c → SU2) : Link a b c → SU2 := fun e => U ((e.1.1, e.1.2.1, next^[t] e.1.2.2), e.2)

/-- The centre symmetry on the fields of a box: the sign of the links of the axis 0 with origin in the layer `x₀ = 0` is changed. -/
def centreBox {a b c : ℕ} (U : Link a b c → SU2) : Link a b c → SU2 := fun e => if e.2.val = 0 ∧ e.1.1.val = 0 then minusOne * U e else U e

/-- An odd observable which reads only the `R` layers `x₂ < R` of the axis 2: the links of the three axes with origin in these layers. -/
structure OddThickObservable {a b c : ℕ} (R : ℕ) (M : (Link a b c → SU2) → ℝ) : Prop where
  measurable : Measurable M
  bounded : ∀ U, |M U| ≤ 1
  odd : ∀ U, M (centreBox U) = -M U
  reads : ∀ U V, (∀ e : Link a b c, e.1.2.2.val < R → U e = V e) → M U = M V

/-! ## The statements -/

/-- **Statement 1 (the form of the texts).** Let `0 < h ≤ 1/4` and `l ≥ 2`. IF `P(l,2l)² ≤ (1 + h) P(2l,2l)` for this one `l`, THEN on every slice `s × L` with `L ≥ 2l` the transfer operator has in the neutral
sector the gap `(1/6 + log (1/(4h))) / l` per lattice step. For `h = 1/4`, that is under `P(l,2l)² ≤ (5/4) P(2l,2l)`, the gap is `1/(6l)`. It is larger than the rate `log (1/(3.71 h)) / l` of the texts. -/
def NeutralGapFromOneBox : Prop :=
  ∀ (β h : ℝ) (s l : ℕ), 0 ≤ β → 0 < h → h ≤ 1 / 4 → 0 < s → 2 ≤ l → P β s l (2 * l) ^ 2 ≤ (1 + h) * P β s (2 * l) (2 * l) →
    ∀ L : ℕ, 2 * l ≤ L → NeutralGap β s L ((1 / 6 + Real.log (1 / (4 * h))) / l)

/-- **Statement 1' (the hypothesis in the form which the texts verify).** On the box `s × l × 2l`, `l` even, let `r₁`, `r₂` be the correlations of an odd observable at half a period, along the axis 1 (period `l`)
and along the axis 2 (period `2l`). Put `u_i = √(1 - r_i²)` and `η = u₁ + u₂ + min u₁ u₂`. IF `Z(l,2l)² (1 + η)² ≤ 2 (1 + h) Z(2l,2l)`, where `Z(a,b)` is the ordinary partition function of the box
`s × a × b`, THEN the conclusion of statement 1 holds. For `h = 1/4` the threshold is `5/2`. -/
def NeutralGapFromOrder : Prop :=
  ∀ (β h : ℝ) (s l : ℕ), 0 ≤ β → 0 < h → h ≤ 1 / 4 → 0 < s → 0 < l → Even l → ∀ (M₁ : Slice s (2 * l) → ℝ) (M₂ : Slice s l → ℝ), OddObservable M₁ → OddObservable M₂ →
    let r₁ := mean β s l (2 * l) fun U => M₁ (slice1 0 U) * M₁ (slice1 (l / 2) U)
    let r₂ := mean β s l (2 * l) fun U => M₂ (slice2 0 U) * M₂ (slice2 l U)
    let u₁ := Real.sqrt (1 - r₁ ^ 2)
    let u₂ := Real.sqrt (1 - r₂ ^ 2)
    let η := u₁ + u₂ + min u₁ u₂
    Ztwisted β false false false s l (2 * l) ^ 2 * (1 + η) ^ 2 ≤ 2 * (1 + h) * Ztwisted β false false false s (2 * l) (2 * l) →
      ∀ L : ℕ, 2 * l ≤ L → NeutralGap β s L ((1 / 6 + Real.log (1 / (4 * h))) / l)

/-- **Statement 1''.** The sign used in the texts is an odd observable, so it can be taken for `M₁` and `M₂`. -/
def SignIsOdd : Prop := ∀ s L : ℕ, 0 < s → OddObservable (orderSign : Slice s L → ℝ)

/-- **Statement 1''' (order parameters which read several layers).** Let `l = 4k`. `M₁`, `M₂` are odd observables which read at most `k - 1` and `2k - 1` layers of the axis 2, on the boxes `s × 2l × l` and
`s × l × 2l`; so `r₁` is a correlation at half a period along a side `l`, and `r₂` along a side `2l`. With `u_i = √(1 - r_i⁴)` in place of `√(1 - r_i²)` the conclusion is the same as in statement 1'. This is
the form of the text on high temperature, where the order parameter is the sign of a column of several slices. -/
def NeutralGapFromThickOrder : Prop :=
  ∀ (β h : ℝ) (s k : ℕ), 0 ≤ β → 0 < h → h ≤ 1 / 4 → 0 < s → 0 < k → ∀ (M₁ : (Link s (2 * (4 * k)) (4 * k) → SU2) → ℝ) (M₂ : (Link s (4 * k) (2 * (4 * k)) → SU2) → ℝ),
    OddThickObservable (k - 1) M₁ → OddThickObservable (2 * k - 1) M₂ →
      let r₁ := mean β s (2 * (4 * k)) (4 * k) fun U => M₁ U * M₁ (translate (2 * k) U)
      let r₂ := mean β s (4 * k) (2 * (4 * k)) fun U => M₂ U * M₂ (translate (4 * k) U)
      let u₁ := Real.sqrt (1 - r₁ ^ 4)
      let u₂ := Real.sqrt (1 - r₂ ^ 4)
      let η := u₁ + u₂ + min u₁ u₂
      Ztwisted β false false false s (4 * k) (2 * (4 * k)) ^ 2 * (1 + η) ^ 2 ≤ 2 * (1 + h) * Ztwisted β false false false s (2 * (4 * k)) (2 * (4 * k)) →
        ∀ L : ℕ, 2 * (4 * k) ≤ L → NeutralGap β s L ((1 / 6 + Real.log (1 / (4 * h))) / (4 * k : ℕ))

/-- **Statement 2 (two phases).** Let `l ≥ 1`. IF `W(6l,8l)⁴ ≤ 1.094 W(8l,8l)³` for this one `l`, THEN on every slice `s × L` with `L ≥ 8l` the transfer operator has two vacua, with the gap `3/(16 l)` per
lattice step above them. The relative distance of the two eigenvalues is at most `e^{-3L/(32 l)}`: it tends to 0 when `L` tends to infinity. -/
def TwoVacuaFromOneBox : Prop :=
  ∀ (β : ℝ) (s l : ℕ), 0 ≤ β → 0 < s → 0 < l → W β s (6 * l) (8 * l) ^ 4 ≤ 1.094 * W β s (8 * l) (8 * l) ^ 3 →
    ∀ L : ℕ, 8 * l ≤ L → TwoVacua β s L (3 / (16 * l)) (Real.exp (-(3 * L / (32 * l))))

/-- **Statement 3.** The kernel above is the transfer kernel of the lattice, with all the twists: the partition function of the box `s × L × u` is the trace of the power `u` of the operator with the twist `z`
in the slice, where the twist `x` inserts `seam` once and the twist `y` inserts `centre` once. -/
def KernelReadsLattice : Prop :=
  ∀ (β : ℝ) (x y z : Bool) (s L u : ℕ), 0 < u → Ztwisted β x y z s L u =
    ∫ U : Fin u → Slice s L, ∏ t, transferKernel β z s L (if t.val = 0 then (if x then seam else id) ((if y then centre else id) (U t)) else U t) (U (next t)) ∂(Measure.pi fun _ => sliceMeasure s L)

/-- `S(u) = ∑_{d ≥ 1} exp (-(d² - 1) u)`; here `d = n + 1`. In the texts `Z(l,2l)² / Z(2l,2l)`, without twist, tends to `2 S(ϑ²)² / S(2ϑ²)` when `β` tends to infinity with `s` fixed and `l / √(s β) → ϑ`, and
the ratio `P(l,2l)² / P(2l,2l)` is at most half of it, up to a factor which tends to 1. This limit is not in Lean. -/
def S (u : ℝ) : ℝ := ∑' n : ℕ, Real.exp (-((((n : ℝ) + 1) ^ 2 - 1) * u))

/-- **Statement 4.** For every `u ≥ 1` the number `S(u)² / S(2u)` is below the threshold `5/4` of statement 1. -/
def LimitBelowThreshold : Prop := ∀ u : ℝ, 1 ≤ u → S u ^ 2 / S (2 * u) ≤ 1 + 9 / 4 * Real.exp (-(3 * u)) ∧ 1 + 9 / 4 * Real.exp (-(3 * u)) < 5 / 4

/-- **Statement 5 (a warning).** At `β = 0` the two inequalities are false, for all sizes. -/
def FalseAtZero : Prop := ∀ s l : ℕ, ¬ P 0 s l (2 * l) ^ 2 ≤ 5 / 4 * P 0 s (2 * l) (2 * l) ∧ ¬ W 0 s (6 * l) (8 * l) ^ 4 ≤ 1.094 * W 0 s (8 * l) (8 * l) ^ 3

end OneInequality
