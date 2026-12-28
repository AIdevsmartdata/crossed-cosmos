/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

/-!
# One small box decides the rest: SU(2) lattice gauge theory in four dimensions, the statements alone

This file holds definitions only: the lattice theory, two tests on one finite box, the conclusions, and the statements which are still open. It proves nothing. It depends on Mathlib only, so that a
reader can judge the statements without the proofs. It uses complex matrices of SU(2) and no quaternions.

Read this before the statements.
* The statements are **conditional**. Each test is an inequality about one finite periodic box, at one coupling `β`. It is a HYPOTHESIS. Nothing here says that a box passes a test at weak coupling.
  It does at `β = 0` (and at strong coupling the conclusions are classical).
* The **lattice spacing is fixed**. There is **no continuum limit** and no physical mass. **This is not the Clay problem.**
* The gap is that of the transfer operator on finite rectangular sections, per lattice step. It does not depend on the section.
* "One limit" speaks of the limit of the mean values on periodic boxes. It does not speak of the uniqueness of the Gibbs measure.

The weight of a field is `exp (-β S)` with the Wilson action `S = ∑_p (1 - ½ tr U_p)`, the sum over the plaquettes of the periodic box; so `β = 4 / g²` for the usual bare coupling `g`.

What the statements say, for `β ≥ 0` and a positive multiple `n` of 4: IF one box passes ONE of the tests `OneBoxRatio β n` (two partition functions), `OneBoxMemory β n` (the mutual information of two
opposite sections) or `OneBoxSeams β n` (the box closed, cut once, cut twice), THEN, at the same `β`: the transfer operator has the gap `1/(5n)` on every section with even sides at least `2n`; the mean
value of every bounded measurable function of finitely many links has one limit along the periodic boxes, with an explicit error for the links of a cube `[0,d]⁴`; and the rectangular Wilson loops with a
corner at the origin, in the plane of the axes 0 and 1, obey an area law.
-/

open MeasureTheory Filter Topology
open scoped ENNReal

noncomputable section

namespace OneSmallBox

/-! ## The periodic box and its fields -/

/-- The point after `x` on a cycle of `n` points. -/
def next {n : ℕ} (x : Fin n) : Fin n :=
  ⟨(x.val + 1) % n, Nat.mod_lt _ (lt_of_le_of_lt (Nat.zero_le x.val) x.isLt)⟩

/-- The sites of the periodic box `a × b × c × d`. The last axis, of length `d`, will be the time. -/
abbrev Site (a b c d : ℕ) := Fin a × Fin b × Fin c × Fin d

/-- A link is given by its origin and its axis. -/
abbrev Link (a b c d : ℕ) := Site a b c d × Fin 4

/-- The six coordinate planes `i < j`. -/
abbrev Plane := {p : Fin 4 × Fin 4 // p.1 < p.2}

/-- One step along the axis `i`. -/
def step (a b c d : ℕ) (v : Site a b c d) (i : Fin 4) : Site a b c d :=
  let (x, y, z, t) := v
  if i = 0 then (next x, y, z, t)
  else if i = 1 then (x, next y, z, t)
  else if i = 2 then (x, y, next z, t)
  else (x, y, z, next t)

/-! ## SU(2) -/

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

/-- The Haar measure of SU(2), of total mass 1. -/
def haar : Measure SU2 := Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts SU2)

/-- Half the trace (a real number for a matrix of SU(2)). -/
def halfTrace (g : SU2) : ℝ := (Matrix.trace (g : Matrix (Fin 2) (Fin 2) ℂ)).re / 2

/-! ## The Wilson action and the partition function -/

/-- The product around the plaquette `(v, i < j)`: `U(v,i) U(v+i,j) U(v+j,i)⁻¹ U(v,j)⁻¹`. -/
def plaquette (a b c d : ℕ) (U : Link a b c d → SU2) (p : Site a b c d × Plane) : SU2 :=
  U (p.1, p.2.val.1) * U (step a b c d p.1 p.2.val.1, p.2.val.2) *
    (U (step a b c d p.1 p.2.val.2, p.2.val.1))⁻¹ * (U (p.1, p.2.val.2))⁻¹

/-- The Wilson action `∑_p (1 - ½ tr U_p)`. -/
def action (a b c d : ℕ) (U : Link a b c d → SU2) : ℝ :=
  ∑ p : Site a b c d × Plane, (1 - halfTrace (plaquette a b c d U p))

/-- The partition function `Z_β(a,b,c,d)` of the periodic box `a × b × c × d`: one Haar integral per link. -/
def Z (β : ℝ) (a b c d : ℕ) : ℝ :=
  ∫ U : Link a b c d → SU2, Real.exp (-β * action a b c d U) ∂(Measure.pi fun _ => haar)

/-! ## The first test: two partition functions -/

/-- **Test (R)**: `Z(3n/2,2n,2n,2n)⁴ ≤ 1.014 · Z(2n,2n,2n,2n)³`. The two sides of the inequality have the same number `48 n⁴` of sites, so the normalisation of the weight does not matter. -/
def OneBoxRatio (β : ℝ) (n : ℕ) : Prop :=
  Z β (3 * n / 2) (2 * n) (2 * n) (2 * n) ^ 4 ≤ 1.014 * Z β (2 * n) (2 * n) (2 * n) (2 * n) ^ 3

/-! ## The transfer operator of a section

The section is a periodic box `a × b × c` in three dimensions. Its fields are the states; the links in the time direction are integrated. -/

abbrev Site3 (a b c : ℕ) := Fin a × Fin b × Fin c

/-- The fields on the links of the section `a × b × c`. -/
abbrev Slice (a b c : ℕ) := Site3 a b c × Fin 3 → SU2

/-- The three planes of the section. -/
abbrev Plane3 := {p : Fin 3 × Fin 3 // p.1 < p.2}

/-- One step along the axis `i` of the section. -/
def step3 {a b c : ℕ} (v : Site3 a b c) (i : Fin 3) : Site3 a b c :=
  let (x, y, z) := v
  if i = 0 then (next x, y, z)
  else if i = 1 then (x, next y, z)
  else (x, y, next z)

/-- The Wilson action of the plaquettes inside the section. -/
def sliceAction {a b c : ℕ} (U : Slice a b c) : ℝ :=
  ∑ p : Site3 a b c × Plane3, (1 - halfTrace (U (p.1, p.2.val.1) * U (step3 p.1 p.2.val.1, p.2.val.2) *
    (U (step3 p.1 p.2.val.2, p.2.val.1))⁻¹ * (U (p.1, p.2.val.2))⁻¹))

/-- The Wilson action of the plaquettes between two neighbouring sections `U`, `U'`; `h v` is the link from the site `v` of `U` to the same site of `U'`. -/
def layerAction {a b c : ℕ} (U : Slice a b c) (h : Site3 a b c → SU2) (U' : Slice a b c) : ℝ :=
  ∑ e : Site3 a b c × Fin 3, (1 - halfTrace (U e * h (step3 e.1 e.2) * (U' e)⁻¹ * (h e.1)⁻¹))

/-- The kernel of the transfer operator: half of the action of each section, and the integral over the links between them. -/
def transferKernel (β : ℝ) (a b c : ℕ) (U U' : Slice a b c) : ℝ :=
  Real.exp (-β / 2 * sliceAction U) * (∫ h : Site3 a b c → SU2, Real.exp (-β * layerAction U h U') ∂(Measure.pi fun _ => haar)) * Real.exp (-β / 2 * sliceAction U')

/-- The product of the Haar measures on a section. -/
def sliceMeasure (a b c : ℕ) : Measure (Slice a b c) := Measure.pi fun _ => haar

/-- **Gap `m` of the transfer operator** `T` on the real `L²` of the section: there is a continuous, strictly positive eigenfunction `ψ` with an eigenvalue `lam > 0`, and `‖T f‖ ≤ lam e^{-m} ‖f‖` for
every `f` orthogonal to `ψ`. So all the other eigenvalues are at most `lam e^{-m}` in absolute value. -/
def Gap (β : ℝ) (a b c : ℕ) (m : ℝ) : Prop :=
  ∃ (ψ : Slice a b c → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ U, 0 < ψ U) ∧ (∀ U, ∫ U', transferKernel β a b c U U' * ψ U' ∂sliceMeasure a b c = lam * ψ U) ∧
    ∀ f : Slice a b c → ℝ, MemLp f 2 (sliceMeasure a b c) → ∫ U, f U * ψ U ∂sliceMeasure a b c = 0 →
      ∫ U, (∫ U', transferKernel β a b c U U' * f U' ∂sliceMeasure a b c) ^ 2 ∂sliceMeasure a b c ≤ (lam * Real.exp (-m)) ^ 2 * ∫ U, f U ^ 2 ∂sliceMeasure a b c

/-- **The kernel is the transfer kernel of the lattice**: the partition function of the box `a × b × c × t` is the trace of the power `t` of the operator. -/
def KernelReadsLattice : Prop :=
  ∀ (β : ℝ) (a b c t : ℕ), Z β a b c t = ∫ U : Fin t → Slice a b c, ∏ s, transferKernel β a b c (U s) (U (next s)) ∂(Measure.pi fun _ => sliceMeasure a b c)

/-! ## Mean values on periodic boxes, read on the lattice `ℤ⁴` -/

abbrev SiteZ := ℤ × ℤ × ℤ × ℤ

/-- A link of `ℤ⁴`: its origin and its axis. -/
abbrev LinkZ := SiteZ × Fin 4

/-- Fields on the links of `ℤ⁴`, with the product topology. -/
abbrev Field := LinkZ → SU2

/-- The coordinate `v_i`. -/
def coord (v : SiteZ) (i : Fin 4) : ℤ := if i = 0 then v.1 else if i = 1 then v.2.1 else if i = 2 then v.2.2.1 else v.2.2.2

/-- The vector `t e_i`. -/
def along (i : Fin 4) (t : ℤ) : SiteZ := (if i = 0 then t else 0, if i = 1 then t else 0, if i = 2 then t else 0, if i = 3 then t else 0)

/-- Reduction modulo `M ≥ 1`. -/
def reduce (M : ℕ) (hM : 0 < M) (x : ℤ) : Fin M :=
  ⟨(x % (M : ℤ)).toNat, by
    have h0 : (0 : ℤ) < M := by exact_mod_cast hM
    have h1 := Int.emod_nonneg x h0.ne'
    have h2 := Int.emod_lt_of_pos x h0
    omega⟩

/-- The periodic field on `ℤ⁴` given by a field on the box `a × b × c × d`. -/
def periodic (a b c d : ℕ) (U : Link a b c d → SU2) : Field := fun l =>
  if h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d then
    U ((reduce a h.1 l.1.1, reduce b h.2.1 l.1.2.1, reduce c h.2.2.1 l.1.2.2.1, reduce d h.2.2.2 l.1.2.2.2), l.2)
  else 1

/-- The Wilson mean value of `f` on the periodic box `a × b × c × d`. -/
def mean (β : ℝ) (a b c d : ℕ) (f : Field → ℝ) : ℝ :=
  (∫ U : Link a b c d → SU2, f (periodic a b c d U) * Real.exp (-β * action a b c d U) ∂(Measure.pi fun _ => haar)) / Z β a b c d

/-- `ν` is the limit of the mean values of `f` when the four sides of the box tend to infinity, in any way (odd sides included). -/
def IsBoxLimit (β : ℝ) (f : Field → ℝ) (ν : ℝ) : Prop :=
  Tendsto (fun p : ℕ × ℕ × ℕ × ℕ => mean β p.1 p.2.1 p.2.2.1 p.2.2.2 f) atTop (𝓝 ν)

/-- The link `l` lies in the cube `[0,d]⁴`, the end points included. -/
def InCube (d : ℕ) (l : LinkZ) : Prop := (∀ i, 0 ≤ coord l.1 i ∧ coord l.1 i ≤ d) ∧ coord l.1 l.2 < d

/-- `f` reads only the links of the set `S`. -/
def ReadsOnly (S : Set LinkZ) (f : Field → ℝ) : Prop := ∀ U V : Field, (∀ l ∈ S, U l = V l) → f U = f V

/-- The error, for a function bounded by `M` of the links of the cube `[0,d]⁴`, on boxes with all sides at least `m`. It decreases like `exp (-κ m)` with `κ = 0.005526 / n`. -/
def errorBound (n d : ℕ) (M : ℝ) (m : ℕ) : ℝ :=
  8 * M * Real.exp (-(81 / 20) - 5526 / (1000000 * n) * ((m : ℝ) - d)) * (1 + Real.exp (0 - 5526 / (1000000 * n) * ((m : ℝ) - 2 * d))) /
    (1 - Real.exp (0 - 5526 / (1000000 * n) * ((m : ℝ) - 2 * d)))

/-! ## Wilson loops -/

/-- The ordered product of the `k` links of axis `i` which follow the site `x`. -/
def line (x : SiteZ) (i : Fin 4) (k : ℕ) (U : Field) : SU2 :=
  (List.ofFn fun t : Fin k => U (x + along i ((t.val : ℕ) : ℤ), i)).prod

/-- The rectangular Wilson loop with the corner at the origin in the plane of the axes 0 and 1, with the sides `R` and `T`: half the trace of the ordered product. -/
def wilsonLoop (R T : ℕ) (U : Field) : ℝ :=
  halfTrace (line 0 0 R U * line (along 0 (R : ℤ)) 1 T U * (line (along 1 (T : ℤ)) 0 R U)⁻¹ * (line 0 1 T U)⁻¹)

/-! ## The second test: the memory between two opposite sections -/

/-- The Wilson probability measure on the fields of the box `a × b × c × d`. -/
def wilsonMeasure (β : ℝ) (a b c d : ℕ) : Measure (Link a b c d → SU2) :=
  (ENNReal.ofReal (Z β a b c d))⁻¹ • (Measure.pi fun _ => haar).withDensity (fun U => ENNReal.ofReal (Real.exp (-β * action a b c d U)))

/-- The links inside the section at the time `t` (the three space axes), as a field of the section. -/
def atTime (a b c d t : ℕ) (U : Link a b c d → SU2) : Slice a b c := fun e =>
  if h : 0 < d then U ((e.1.1, e.1.2.1, e.1.2.2, ⟨t % d, Nat.mod_lt _ h⟩), e.2.castSucc) else 1

/-- The joint law of the two sections at the times `0` and `n/2` in the box `2n × 2n × 2n × n` (time of length `n`). -/
def sectionsLaw (β : ℝ) (n : ℕ) : Measure (Slice (2 * n) (2 * n) (2 * n) × Slice (2 * n) (2 * n) (2 * n)) :=
  (wilsonMeasure β (2 * n) (2 * n) (2 * n) n).map fun U => (atTime (2 * n) (2 * n) (2 * n) n 0 U, atTime (2 * n) (2 * n) (2 * n) n (n / 2) U)

/-- The mutual information of the two sections, in natural units: the Kullback-Leibler divergence of their joint law from the product of its two marginal laws. -/
def sectionsInformation (β : ℝ) (n : ℕ) : ℝ≥0∞ :=
  InformationTheory.klDiv (sectionsLaw β n) (((sectionsLaw β n).map Prod.fst).prod ((sectionsLaw β n).map Prod.snd))

/-- **Test (M)**: the mutual information of the two opposite sections of the box with time `n` and section `(2n)³` is at most `0.034` nat. -/
def OneBoxMemory (β : ℝ) (n : ℕ) : Prop := sectionsInformation β n ≤ ENNReal.ofReal 0.034

/-! ## The third test: the box closed, cut once, cut twice -/

/-- The partition function of the box `(2n)³ × n` with the coupling `u` on the temporal plaquettes which start at the time 0, the coupling `v` on those which start at the time `n/2`, and `β` on all the
others. With `u = v = β` the box is closed. A coupling 0 cuts the box open between two neighbouring sections. -/
def seamZ (β : ℝ) (n : ℕ) (u v : ℝ) : ℝ :=
  ∫ U : Link (2*n) (2*n) (2*n) n → SU2,
    Real.exp (-(∑ p : Site (2*n) (2*n) (2*n) n × Plane,
      (if p.2.val.2 = 3 ∧ p.1.2.2.2.val = 0 then u
       else if p.2.val.2 = 3 ∧ p.1.2.2.2.val = n/2 then v else β) *
        (1 - halfTrace (plaquette (2*n) (2*n) (2*n) n U p)))) ∂(Measure.pi fun _ => haar)

/-- **Test (C)**: `Z(cut once)² ≥ (40/41) · Z(cut twice) · Z(closed)`. -/
def OneBoxSeams (β : ℝ) (n : ℕ) : Prop :=
  seamZ β n 0 β ^ 2 ≥ (40/41 : ℝ) * seamZ β n 0 0 * seamZ β n β β

/-! ## The conclusions -/

/-- **(a)** The gap `1/(5n)` on every section with even sides at least `2n`. -/
def GapConclusion (β : ℝ) (n : ℕ) : Prop :=
  ∀ M₁ M₂ M₃ : ℕ, Even M₁ → Even M₂ → Even M₃ → 2 * n ≤ M₁ → 2 * n ≤ M₂ → 2 * n ≤ M₃ → Gap β M₁ M₂ M₃ (1 / (5 * n))

/-- **(b)** One limit, for every bounded measurable function of finitely many links; and for the links of the cube `[0,d]⁴` an explicit error on every box with all sides at least `m`. -/
structure LimitConclusion (β : ℝ) (n : ℕ) : Prop where
  finitely_many : ∀ (S : Finset LinkZ) (f : Field → ℝ) (M : ℝ), Measurable f → (∀ U, |f U| ≤ M) → ReadsOnly (↑S) f → ∃ ν : ℝ, IsBoxLimit β f ν
  with_error : ∀ (d : ℕ) (f : Field → ℝ) (M : ℝ), Measurable f → (∀ U, |f U| ≤ M) → ReadsOnly {l | InCube d l} f →
    ∃ ν : ℝ, IsBoxLimit β f ν ∧ ∀ a b c e m : ℕ, max (260 * n) (2 * d + 1) ≤ m → m ≤ a → m ≤ b → m ≤ c → m ≤ e →
      |mean β a b c e f - ν| ≤ errorBound n d M m

/-- **(c)** Area law: the limit `ν` of the mean of the Wilson loop `R × T` satisfies `0 ≤ ν ≤ exp (-3 R T / (1400 n)²)`. -/
def AreaConclusion (β : ℝ) (n : ℕ) : Prop :=
  ∀ R T : ℕ, 1 ≤ R → 1 ≤ T → ∃ ν : ℝ, IsBoxLimit β (wilsonLoop R T) ν ∧ 0 ≤ ν ∧ ν ≤ Real.exp (-(3 / (1400 * (n : ℝ)) ^ 2) * R * T)

/-- The three conclusions. -/
structure Conclusions (β : ℝ) (n : ℕ) : Prop where
  gap : GapConclusion β n
  limit : LimitConclusion β n
  area : AreaConclusion β n

/-! ## The statements to be proved -/

/-- **From test (R).** If one box passes, the three conclusions hold at the same `β`. -/
def RatioTest : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∀ n : ℕ, 0 < n → 4 ∣ n → OneBoxRatio β n → Conclusions β n

/-- **From test (M).** The same from the mutual information of two sections. -/
def MemoryTest : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∀ n : ℕ, 0 < n → 4 ∣ n → OneBoxMemory β n → Conclusions β n

/-- **From test (C).** The same from the box closed, cut once and cut twice. -/
def SeamsTest : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∀ n : ℕ, 0 < n → 4 ∣ n → OneBoxSeams β n → Conclusions β n

/-- Test (R) is not empty: it holds at `β = 0`, for every `n`. This says nothing about other couplings. -/
def RatioAtZero : Prop := ∀ n : ℕ, OneBoxRatio 0 n

/-- Test (M) is not empty either: at `β = 0` the two sections are independent. -/
def MemoryAtZero : Prop := ∀ n : ℕ, 0 < n → 4 ∣ n → OneBoxMemory 0 n

/-- Test (C) is not empty either. -/
def SeamsAtZero : Prop := ∀ n : ℕ, OneBoxSeams 0 n

/-! ## The map: what is OPEN

The three statements below are **OPEN**. Nothing in this file or in this project proves them. They say that at every weak coupling some box, not too large, passes a test. Together with `RatioTest`,
`MemoryTest` or `SeamsTest` each of them would give the conclusions at every large `β`, with a box side `n ≤ exp (C β)`. They would still be statements at a fixed lattice spacing. -/

/-- **OPEN.** Some box passes test (R) at every large `β`. -/
def SomeBoxPassesRatio : Prop :=
  ∃ C β₀ : ℝ, ∀ β : ℝ, β₀ ≤ β → ∃ n : ℕ, 0 < n ∧ 4 ∣ n ∧ (n : ℝ) ≤ Real.exp (C * β) ∧ OneBoxRatio β n

/-- **OPEN.** Some box passes test (M) at every large `β`. -/
def SomeBoxPassesMemory : Prop :=
  ∃ C β₀ : ℝ, ∀ β : ℝ, β₀ ≤ β → ∃ n : ℕ, 0 < n ∧ 4 ∣ n ∧ (n : ℝ) ≤ Real.exp (C * β) ∧ OneBoxMemory β n

/-- **OPEN.** Some box passes test (C) at every large `β`. -/
def SomeBoxPassesSeams : Prop :=
  ∃ C β₀ : ℝ, ∀ β : ℝ, β₀ ≤ β → ∃ n : ℕ, 0 < n ∧ 4 ∣ n ∧ (n : ℝ) ≤ Real.exp (C * β) ∧ OneBoxSeams β n

end OneSmallBox
