/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib

/-!
# Two inequalities on periodic boxes of one size, and a spectral gap in four dimensions: the statements alone

This file holds definitions and eight statements. It does not prove them. The proofs are in the folder `OneBox4`; the file `CheckStatement4D.lean` proves the eight statements from it.
This file depends on Mathlib only, so that a reader can judge the statements without the proofs. "The text" is the note *Two inequalities on periodic boxes of one size, and a spectral gap in four dimensions*.

Read this before the statements.
* The statements are conditional. The inequalities between partition functions of finite boxes are HYPOTHESES. Nothing here says that they hold for a gauge theory.
* The numbers `Z κ L` are abstract. There is no lattice and no integral in this file. That lattice gauge theory satisfies the hypotheses (S) and (T) is not checked here.
* The lattice spacing is fixed. There is no continuum limit and no physical mass. This is not the Clay problem.
-/

noncomputable section

namespace OneBoxTest4D

/-! ## Partition functions with twists -/

/-- The six coordinate planes `i < j` of the four axes 0, 1, 2, 3. -/
abbrev Plane := {p : Fin 4 × Fin 4 // p.1 < p.2}

/-- A twist: one element of the group `{1,-1}` for each of the six planes. Here `false` stands for `1` and `true` for `-1`. There are 64 twists. -/
abbrev Twist := Plane → Bool

/-- `(-1) ^ (h x)`. -/
def sign (h x : Bool) : ℝ := if h && x then -1 else 1

/-- The twist `κ` after a permutation `σ` of the axes: its value on the plane `{i,j}` is the value of `κ` on the plane `{σ i, σ j}`. (The last case does not occur.) -/
def permute (σ : Equiv.Perm (Fin 4)) (κ : Twist) : Twist := fun p =>
  if h : σ p.1.1 < σ p.1.2 then κ ⟨(σ p.1.1, σ p.1.2), h⟩ else if h' : σ p.1.2 < σ p.1.1 then κ ⟨(σ p.1.2, σ p.1.1), h'⟩ else false

/-- Hypothesis (S): a permutation of the axes, applied to the sides and to the twist together, does not change `Z`. Only positive even sides matter. -/
def AxisSymmetric (Z : Twist → (Fin 4 → ℕ) → ℝ) : Prop :=
  ∀ (σ : Equiv.Perm (Fin 4)) (κ : Twist) (L : Fin 4 → ℕ), (∀ i, Even (L i) ∧ 0 < L i) → Z (permute σ κ) (L ∘ σ) = Z κ L

/-- `Z κ L` is a number for each twist `κ` and each box with the sides `L 0, L 1, L 2, L 3`.

* `symmetry` is hypothesis (S).
* `transfer` is hypothesis (T), with the axis 0 as the time; by (S) this is enough. Fix the section `M 0 × M 1 × M 2` and the twists `m` of the three planes which do not contain the time.
  Then there is a transfer operator `T ≥ 0` with `Tr T² < ∞` and three commuting involutions which commute with it, and `Z` is the trace of the power `a` of `T`, times the involutions of the planes
  (time, i) in which there is a twist. This is written with common eigenvectors, numbered by `J`: `t j` is the eigenvalue of `T`, and `sign (p j i) true = ±1` is the eigenvalue of the involution `i`.
  (The same hypothesis with the operators themselves is `TransferData` below; Statement 6 says that the two forms agree.) -/
structure TwistedFamily (Z : Twist → (Fin 4 → ℕ) → ℝ) : Prop where
  symmetry : AxisSymmetric Z
  transfer : ∀ (m : Twist) (M : Fin 3 → ℕ), (∀ i, Even (M i) ∧ 0 < M i) →
    ∃ (J : Type) (t : J → ℝ) (p : J → Fin 3 → Bool), (∀ j, 0 ≤ t j) ∧ Summable (fun j => t j ^ 2) ∧
      ∀ a, Even a → 0 < a → ∀ κ : Twist, (∀ q, q.1.1 ≠ 0 → κ q = m q) →
        Z κ (Fin.cons a M : Fin 4 → ℕ) = ∑' j, (∏ i : Fin 3, sign (p j i) (κ ⟨(0, i.succ), Fin.succ_pos i⟩)) * t j ^ a

/-- `W(L)`: the mean of the 64 numbers `Z κ L`. -/
def W (Z : Twist → (Fin 4 → ℕ) → ℝ) (L : Fin 4 → ℕ) : ℝ := (∑ κ : Twist, Z κ L) / 64

/-- `u₀₁(L)`: the mean of the 64 numbers `Z κ L` with the signs `κ₀₁`. It is the weight of one unit of flux in the plane of the axes 0 and 1.
It is also the mean over the 32 twists with `κ₀₁ = 1`, minus `W(L)`. -/
def u₀₁ (Z : Twist → (Fin 4 → ℕ) → ℝ) (L : Fin 4 → ℕ) : ℝ := (∑ κ : Twist, sign true (κ ⟨(0, 1), by decide⟩) * Z κ L) / 64

/-! ## The inequalities on one box, and the conclusion -/

/-- The hypotheses (3) and (4) of the text with the constants `A` and `φ`: `W(3n/2,2n,2n,2n)⁴ ≤ A · W(2n,2n,2n,2n)³` and `u₀₁(3n/2,2n,2n,2n) ≤ φ · W(3n/2,2n,2n,2n)`, with `W(2n,2n,2n,2n) > 0`.
Theorem 1 of the text has `A = 1 + 1/200` and `φ = 1/64` for the group `{1,-1}`. -/
def TwoInequalities (Z : Twist → (Fin 4 → ℕ) → ℝ) (n : ℕ) (A φ : ℝ) : Prop :=
  0 < W Z ![2 * n, 2 * n, 2 * n, 2 * n] ∧
  W Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ^ 4 ≤ A * W Z ![2 * n, 2 * n, 2 * n, 2 * n] ^ 3 ∧
  u₀₁ Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ≤ φ * W Z ![3 * n / 2, 2 * n, 2 * n, 2 * n]

/-- The hypothesis of Theorem 2 of the text with the constant `A`: `Z(3n/2,2n,2n,2n)⁴ ≤ A · Z(2n,2n,2n,2n)³`, with `Z(2n,2n,2n,2n) > 0`. The text has `A = 1.011`. -/
def OneInequality (Z : (Fin 4 → ℕ) → ℝ) (n : ℕ) (A : ℝ) : Prop :=
  0 < Z ![2 * n, 2 * n, 2 * n, 2 * n] ∧ Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ^ 4 ≤ A * Z ![2 * n, 2 * n, 2 * n, 2 * n] ^ 3

/-- The numbers `t j ≥ 0` are the eigenvalues, with multiplicity, of an operator `T ≥ 0` with `Tr T² < ∞`, and `f a = Tr T^a` for every positive even `a`. -/
def Traces {J : Type} (t : J → ℝ) (f : ℕ → ℝ) : Prop := (∀ j, 0 ≤ t j) ∧ Summable (fun j => t j ^ 2) ∧ ∀ a, Even a → 0 < a → f a = ∑' j, t j ^ a

/-- One eigenvalue `t i` is positive, and all the others are at most `t i · e^{-g}`. In other words `log (λ₀ / λ₁) ≥ g` for the two largest eigenvalues `λ₀ ≥ λ₁`, counted with multiplicity. -/
def Gap {J : Type} (t : J → ℝ) (g : ℝ) : Prop := ∃ i, 0 < t i ∧ ∀ j, j ≠ i → t j ≤ t i * Real.exp (-g)

/-! ## The statements -/

/-- **Statement 1 (Theorem 1 of the text, for the group `{1,-1}`).** Assume (S) and (T), and the two inequalities with the constants `1 + 1/200` and `1/64` for one positive multiple `n` of 4.
THEN for every even `M ≥ 8n` the transfer operator without twist on the section `M × M × M` has the gap `1/(4n)`. The gap does not depend on `M`. -/
def Test : Prop :=
  ∀ Z, TwistedFamily Z → ∀ n : ℕ, 0 < n → 4 ∣ n → TwoInequalities Z n (1 + 1 / 200) (1 / 64) →
    ∀ M : ℕ, Even M → 8 * n ≤ M → ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z (fun _ => false) ![a, M, M, M]) → Gap t (1 / (4 * n))

/-- **Statement 2 (Theorem 2 of the text): no twist.** Here `Z L` does not depend on a twist, and (S) and (T) say: `Z` is symmetric in the four sides, and on every section it is the trace of the
powers of an operator `T ≥ 0`. Assume the one inequality with the constant `1.011` for one positive multiple `n` of 4. THEN for every even `M ≥ 2n` the transfer operator on the section `M × M × M` has the gap `1/(7n)`. -/
def TestWithoutTwist : Prop :=
  ∀ Z : (Fin 4 → ℕ) → ℝ, TwistedFamily (fun _ => Z) → ∀ n : ℕ, 0 < n → 4 ∣ n → OneInequality Z n 1.011 →
    ∀ M : ℕ, Even M → 2 * n ≤ M → ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z ![a, M, M, M]) → Gap t (1 / (7 * n))

/-- **Statement 3 (more than the text).** The section is any box `M₁ × M₂ × M₃` with even sides, not only a cube.
(a) With twists, and the same two inequalities as in Statement 1: all sides at least `4n`, and the gap `1/(3n)`.
(b) Without twist, and the constant `1.014` instead of `1.011`: all sides at least `2n`, and the gap `1/(5n)`. -/
def TestAllSections : Prop :=
  (∀ Z, TwistedFamily Z → ∀ n : ℕ, 0 < n → 4 ∣ n → TwoInequalities Z n (1 + 1 / 200) (1 / 64) →
    ∀ M₁ M₂ M₃ : ℕ, Even M₁ → Even M₂ → Even M₃ → 4 * n ≤ M₁ → 4 * n ≤ M₂ → 4 * n ≤ M₃ →
      ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z (fun _ => false) ![a, M₁, M₂, M₃]) → Gap t (1 / (3 * n))) ∧
  (∀ Z : (Fin 4 → ℕ) → ℝ, TwistedFamily (fun _ => Z) → ∀ n : ℕ, 0 < n → 4 ∣ n → OneInequality Z n 1.014 →
    ∀ M₁ M₂ M₃ : ℕ, Even M₁ → Even M₂ → Even M₃ → 2 * n ≤ M₁ → 2 * n ≤ M₂ → 2 * n ≤ M₃ →
      ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z ![a, M₁, M₂, M₃]) → Gap t (1 / (5 * n)))

/-- **Statement 4: other pairs of constants.** In the text the first constant is given by its logarithm `α`.
(a) The three pairs `(α, φ)` which the text gives after Theorem 1, with its conclusion: the gap `1/(13n)` on the cubes of side `M ≥ 8n`.
(b) Five pairs `(A, φ)` with larger constants, for all sections with even sides at least `4n`, and the gap `1/(7n)`. The first, the third and the fifth contain the pairs of (a). -/
def OtherPairs : Prop :=
  (∀ c ∈ ([(0.0085, 1 / 250), (0.0065, 1 / 80), (0.002, 1 / 40)] : List (ℝ × ℝ)),
    ∀ Z, TwistedFamily Z → ∀ n : ℕ, 0 < n → 4 ∣ n → TwoInequalities Z n (Real.exp c.1) c.2 →
      ∀ M : ℕ, Even M → 8 * n ≤ M → ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z (fun _ => false) ![a, M, M, M]) → Gap t (1 / (13 * n))) ∧
  (∀ c ∈ ([(1.0095, 1 / 250), (1.008, 1 / 100), (1.0066, 1 / 64), (1.004, 1 / 50), (1.0021, 1 / 40)] : List (ℝ × ℝ)),
    ∀ Z, TwistedFamily Z → ∀ n : ℕ, 0 < n → 4 ∣ n → TwoInequalities Z n c.1 c.2 →
      ∀ M₁ M₂ M₃ : ℕ, Even M₁ → Even M₂ → Even M₃ → 4 * n ≤ M₁ → 4 * n ≤ M₂ → 4 * n ≤ M₃ →
        ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z (fun _ => false) ![a, M₁, M₂, M₃]) → Gap t (1 / (7 * n)))

/-- **Statement 5: the hypotheses can be satisfied, and neither inequality can be dropped.**
(a) There is a family with (S) and (T) for which the two inequalities of Statement 1 hold for every `n`, with a positive flux `u₀₁`, and whose transfer operator has more than one positive eigenvalue on every
cube `M × M × M`. So Statement 1 is not empty.
(b) There is a family with (S), (T) and the second inequality for every `n`, for which there is no gap on any cube. (In the proof: there is no flux at all, and the largest eigenvalue is double.)
(c) There is a family with (S), (T) and the first inequality for every `n`, for which there is no gap on any cube. (In the proof: the largest eigenvalue has the multiplicity 8.) -/
def Examples : Prop :=
  (∃ Z, TwistedFamily Z ∧ (∀ n : ℕ, 0 < n → 4 ∣ n → TwoInequalities Z n (1 + 1 / 200) (1 / 64) ∧ 0 < u₀₁ Z ![3 * n / 2, 2 * n, 2 * n, 2 * n]) ∧
    ∀ M : ℕ, 0 < M → ∃ (J : Type) (t : J → ℝ), Traces t (fun a => Z (fun _ => false) ![a, M, M, M]) ∧ ∃ i j, i ≠ j ∧ 0 < t i ∧ 0 < t j) ∧
  (∃ Z, TwistedFamily Z ∧ (∀ n : ℕ, 0 < n → 4 ∣ n → 0 < W Z ![2 * n, 2 * n, 2 * n, 2 * n] ∧
      u₀₁ Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ≤ 1 / 64 * W Z ![3 * n / 2, 2 * n, 2 * n, 2 * n]) ∧
    ∀ M : ℕ, 0 < M → ∃ (J : Type) (t : J → ℝ), Traces t (fun a => Z (fun _ => false) ![a, M, M, M]) ∧ ∀ g > 0, ¬ Gap t g) ∧
  (∃ Z, TwistedFamily Z ∧ (∀ n : ℕ, 0 < n → 4 ∣ n → 0 < W Z ![2 * n, 2 * n, 2 * n, 2 * n] ∧
      W Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ^ 4 ≤ (1 + 1 / 200) * W Z ![2 * n, 2 * n, 2 * n, 2 * n] ^ 3) ∧
    ∀ M : ℕ, 0 < M → ∃ (J : Type) (t : J → ℝ), Traces t (fun a => Z (fun _ => false) ![a, M, M, M]) ∧ ∀ g > 0, ¬ Gap t g)

/-! ## The same two theorems with operators on Hilbert spaces, as in the text -/

variable {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

/-- `S` has the trace `τ`: the sum of the diagonal elements is `τ` in every Hilbert basis. -/
def HasTrace (S : H →L[ℂ] H) (τ : ℝ) : Prop := ∀ {J : Type} (e : HilbertBasis J ℂ H), HasSum (fun j => inner ℂ (e j) (S (e j))) (τ : ℂ)

/-- Hypothesis (T) of the text for the section `M 0 × M 1 × M 2` and the magnetic twists `m`, with the axis 0 as the time: a bounded operator `T ≥ 0` such that `T²` is trace class, and three
self-adjoint involutions `C 0`, `C 1`, `C 2` (the representations of `{1,-1}`), all commuting, with `Z κ (a, M 0, M 1, M 2) = Tr (C 0 ^ κ₀₁ · C 1 ^ κ₀₂ · C 2 ^ κ₀₃ · T ^ a)`. -/
structure TransferData (Z : Twist → (Fin 4 → ℕ) → ℝ) (m : Twist) (M : Fin 3 → ℕ) (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] where
  T : H →L[ℂ] H
  C : Fin 3 → (H →L[ℂ] H)
  T_pos : T.IsPositive
  C_symm : ∀ i, (C i : H →ₗ[ℂ] H).IsSymmetric
  C_sq : ∀ i, C i * C i = 1
  T_C : ∀ i, T * C i = C i * T
  C_C : ∀ i j, C i * C j = C j * C i
  sq_trace : ∃ τ : ℝ, HasTrace (T ^ 2) τ
  trace : ∀ a, Even a → 0 < a → ∀ κ : Twist, (∀ q, q.1.1 ≠ 0 → κ q = m q) →
    HasTrace ((if κ ⟨(0, 1), by decide⟩ then C 0 else 1) * (if κ ⟨(0, 2), by decide⟩ then C 1 else 1) * (if κ ⟨(0, 3), by decide⟩ then C 2 else 1) * T ^ a) (Z κ (Fin.cons a M : Fin 4 → ℕ))

/-- Hypothesis (T) with operators, for all sections and all magnetic twists. -/
def HasTransferOperators (Z : Twist → (Fin 4 → ℕ) → ℝ) : Prop :=
  ∀ (m : Twist) (M : Fin 3 → ℕ), (∀ i, Even (M i) ∧ 0 < M i) →
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H), Nonempty (TransferData Z m M H)

/-- **Statement 6.** The two forms of (T) agree: a family satisfies (S) and (T) with eigenvalues if and only if it satisfies (S) and (T) with operators. -/
def FormsAgree : Prop := ∀ Z : Twist → (Fin 4 → ℕ) → ℝ, TwistedFamily Z ↔ AxisSymmetric Z ∧ HasTransferOperators Z

/-- The operator `T` has a unit eigenvector `Ω` with an eigenvalue `lam > 0`, and `‖T v‖ ≤ lam e^{-g} ‖v‖` for every `v` orthogonal to `Ω`. For the largest eigenvalues: `log (λ₀ / λ₁) ≥ g`. -/
def OperatorGap (T : H →L[ℂ] H) (g : ℝ) : Prop :=
  ∃ (Ω : H) (lam : ℝ), ‖Ω‖ = 1 ∧ 0 < lam ∧ T Ω = (lam : ℂ) • Ω ∧ ∀ v, inner ℂ Ω v = 0 → ‖T v‖ ≤ lam * Real.exp (-g) * ‖v‖

/-- **Statement 7 (Theorem 1 of the text, for the group `{1,-1}`, with operators).** -/
def OperatorTest : Prop :=
  ∀ Z : Twist → (Fin 4 → ℕ) → ℝ, AxisSymmetric Z → HasTransferOperators Z → ∀ n : ℕ, 0 < n → 4 ∣ n → TwoInequalities Z n (1 + 1 / 200) (1 / 64) →
    ∀ M : ℕ, Even M → 8 * n ≤ M → ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] (D : TransferData Z (fun _ => false) ![M, M, M] H),
      OperatorGap D.T (1 / (4 * n))

/-- Hypothesis (T) without any twist: `Z (a, M 0, M 1, M 2) = Tr T ^ a` for a bounded operator `T ≥ 0` such that `T²` is trace class. -/
structure TransferDataWithoutTwist (Z : (Fin 4 → ℕ) → ℝ) (M : Fin 3 → ℕ) (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] where
  T : H →L[ℂ] H
  T_pos : T.IsPositive
  sq_trace : ∃ τ : ℝ, HasTrace (T ^ 2) τ
  trace : ∀ a, Even a → 0 < a → HasTrace (T ^ a) (Z (Fin.cons a M : Fin 4 → ℕ))

/-- **Statement 8 (Theorem 2 of the text, with operators).** -/
def OperatorTestWithoutTwist : Prop :=
  ∀ Z : (Fin 4 → ℕ) → ℝ, (∀ (σ : Equiv.Perm (Fin 4)) (L : Fin 4 → ℕ), (∀ i, Even (L i) ∧ 0 < L i) → Z (L ∘ σ) = Z L) →
    (∀ M : Fin 3 → ℕ, (∀ i, Even (M i) ∧ 0 < M i) →
      ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H), Nonempty (TransferDataWithoutTwist Z M H)) →
    ∀ n : ℕ, 0 < n → 4 ∣ n → OneInequality Z n 1.011 →
      ∀ M : ℕ, Even M → 2 * n ≤ M → ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] (D : TransferDataWithoutTwist Z ![M, M, M] H),
        OperatorGap D.T (1 / (7 * n))

end OneBoxTest4D
