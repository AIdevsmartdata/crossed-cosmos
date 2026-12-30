import Mathlib

/-!
Shared definitions for L7. Directions 0 and 1 carry the magnetic twist.
The same face symbol Q is evaluated on the short and long frequency grids.
All logs use the natural logarithm. This file contains definitions only.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7

open scoped BigOperators

abbrev Dir := Fin 4
abbrev Face := {p : Dir × Dir // p.1 < p.2}
abbrev Mom := Dir → ℝ
abbrev CMom := Dir → ℂ
abbrev Colour := Fin 3
abbrev Symbol := Mom → Matrix Face Face ℂ
abbrev CSymbol := CMom → Matrix Face Face ℂ

/-- 0 = long, 1 = short is avoided by named constructors. -/
inductive Box where
  | long
  | short
  deriving DecidableEq

def side (T : Box) (b m : ℕ) : Dir → ℕ :=
  ![b, b, 3*m*b, if T = .long then 3*m*b else m*b]

def vol (T : Box) (b m : ℕ) : ℕ := ∏ i : Dir, side T b m i

def halfShift (c : Colour) : Mom :=
  ![if c = 0 then 0 else 1/2, if c = 1 then 0 else 1/2, 0, 0]

abbrev Mode (T : Box) (b m : ℕ) := (i : Dir) → Fin (side T b m i)

def momentum {T : Box} {b m : ℕ} (c : Colour) (l : Mode T b m) : Mom :=
  fun i => 2 * Real.pi * (((l i).val : ℝ) + halfShift c i) / side T b m i

def grad (k : Mom) (i : Dir) : ℂ := Complex.exp (Complex.I * (k i : ℂ)) - 1

def lam (k : Mom) : ℝ := ∑ i : Dir, (2 - 2 * Real.cos (k i))

def curl (k : Mom) : Matrix Face Dir ℂ :=
  fun p i => (if i = p.val.2 then grad k p.val.1 else 0) -
             (if i = p.val.1 then grad k p.val.2 else 0)

def longPart (k : Mom) : Matrix Dir Dir ℂ :=
  fun i j => grad k i * star (grad k j)

def oneForm (Q : Symbol) (k : Mom) : Matrix Dir Dir ℂ :=
  (curl k).conjTranspose * Q k * curl k + longPart k

def relativeLog (Q : Symbol) (k : Mom) : ℝ :=
  Real.log ((oneForm Q k).det.re) - 4 * Real.log (lam k)

def tube (σ : ℝ) : Set CMom := {z | ∀ i, |(z i).im| < σ}

/-- A uniform strip, real-frequency ellipticity and the prescribed normalization.
Use the same constants for all levels in a family. -/
structure Admissible (Q : Symbol) (σ C c : ℝ) : Prop where
  strip_pos : 0 < σ
  bound_pos : 0 < C
  lower_pos : 0 < c
  metric_zero : Q 0 = 1
  periodic : ∀ (k : Mom) (l : Dir → ℤ),
    Q (fun i => k i + 2 * Real.pi * (l i : ℝ)) = Q k
  hermitian : ∀ k, (Q k).IsHermitian
  elliptic : ∀ k (v : Face → ℂ),
    c * (∑ i, ‖v i‖ ^ 2) ≤
      (∑ i, star (v i) * (∑ j, Q k i j * v j)).re
  extension : ∃ E : CSymbol,
    (∀ k : Mom, E (fun i => (k i : ℂ)) = Q k) ∧
    (∀ i j : Face, DifferentiableOn ℂ (fun z => E z i j) (tube σ)) ∧
    (∀ z ∈ tube σ, ∀ i j, ‖E z i j‖ ≤ C)

def modeSum (T : Box) (b m : ℕ) (f : Mom → ℝ) : ℝ :=
  ∑ c : Colour, ∑ l : Mode T b m, f (momentum (T := T) (b := b) (m := m) c l)

def triple (b m : ℕ) (f : Mom → ℝ) : ℝ :=
  3 * modeSum .short b m f - modeSum .long b m f

def ell (Q : Symbol) (k : Mom) : ℝ :=
  Real.log (lam k) - (1/2 : ℝ) * Real.log ((oneForm Q k).det.re)

def y (Q : Symbol) (b m : ℕ) : ℝ := triple b m (ell Q)
def yWilson (b m : ℕ) : ℝ := triple b m (fun k => - Real.log (lam k))

def logGaussian (Q : Symbol) (T : Box) (b m : ℕ) (β : ℝ) : ℝ :=
  (vol T b m : ℝ) * (-3 * Real.log (2 * Real.pi^2) +
    (9/2 : ℝ) * Real.log (2 * Real.pi / β)) + modeSum T b m (ell Q)

def geometricFactor (b k : ℕ) : ℝ := ((16 * (k : ℝ)) ^ (3*b^4+1))⁻¹

/-- The factor 2 counts the four classes divided by the two central gauges. -/
def principal (Q : Symbol) (T : Box) (b m : ℕ) (β : ℝ) : ℝ :=
  2 * Real.exp (logGaussian Q T b m β)

/-- Finite data at the boundary with the density on the copies. -/
structure Masses where
  total : ℝ
  long : ℝ
  short : ℝ
  doubleFlux : ℝ

def ArrivalBounds (M : Masses) (x K : ℝ) : Prop :=
  Real.exp (-x/4) * M.total ≤ M.long ∧
  M.short ≤ K * M.long ∧ M.doubleFlux ≤ (1/10^15 : ℝ) * M.long

/-- Arrival is parameterized by K. Aboutissement proves the case K = 4.59.
NuitGazPaireArrivee proves K = 4.0328. Allow room for the errors above 4 * exp(y). -/
structure Comparison (M : Masses) (x ζ ε y₀ : ℝ) : Prop where
  scale : 0 < ζ
  error_nonneg : 0 ≤ ε
  error_small : ε < 1
  total : Real.exp (-x/4) * M.total ≤ (1-ε) * ζ
  long : (1-ε) * ζ ≤ M.long
  short : M.short ≤ (1+ε) * 4 * Real.exp y₀ * ζ
  doubleFlux : M.doubleFlux ≤ (1/10^15 : ℝ) * ((1-ε) * ζ)

end YM.Copies.L7
