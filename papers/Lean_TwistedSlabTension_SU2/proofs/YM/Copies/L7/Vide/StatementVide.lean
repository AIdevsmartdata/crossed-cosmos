import Mathlib

/-!
# Small action on a twisted box in four dimensions: the statements alone

This file contains definitions and two statements. It does not prove them. The files `CheckVide.lean` and
`CheckLandau.lean` prove them. This file depends on Mathlib only, so that a reader can judge the statements
without the proofs.

The model is SU(2) lattice gauge theory with the Wilson action on the periodic four-dimensional box
`ℤ/N × ℤ/N × ℤ/n₃ × ℤ/n₄`, with `n₃ ≥ N` and `n₄ ≥ N`. The group SU(2) is the group of unit quaternions, and half of
the trace of a matrix is the real part of the quaternion.

One unit of 't Hooft flux goes through the short plane `N × N`. It enters by a sign `-1` on one plaquette of
each plane of this kind. For `s = 1` there is also one unit of flux through the plane `n₃ × n₄`.

**Statement 1 (`SecondFluxCosts`).**
* A critical point of the action with an action at most `10⁻⁴` has the action zero, and then `s = 0`.
* With the second flux, every field has an action larger than `10⁻⁴`.
* Without the second flux, there is a field with the action zero.

**Statement 2 (`SmallActionLandauGauge`).** A field with an action at most `10⁻⁵` has `s = 0`. It is gauge equivalent to
a small field in the Landau gauge around one of the four flat fields `vacuum z₃ z₄`, with explicit bounds. The flat field
and the small field are unique, and the gauge transformation is unique up to a global sign.
This is a version for the lattice, and for this twisted box, of a theorem of K. Uhlenbeck.
If the action is zero, then the small field is zero. So the fields of action zero are exactly the gauge transforms of the four
flat fields, and by Statement 1 the critical points with an action at most `10⁻⁴` are also of this form.
(`action_eq_zero_iff` and `critical_is_vacuum` in `CheckLandau.lean`.)

The numbers `10⁻⁴`, `10⁻⁵`, `4`, `43` do not depend on `N`, `n₃`, `n₄`. The statements are about single fields. They do not
contain a measure, a mass or a limit, and they are far from the Clay problem.
-/

open Quaternion

noncomputable section

namespace IsolatedVacuum

/-! ## The model -/

/-- The sites of the box. The directions `0` and `1` are the short ones. -/
abbrev Site (N n₃ n₄ : ℕ) := ZMod N × ZMod N × ZMod n₃ × ZMod n₄

variable {N n₃ n₄ : ℕ}

/-- The unit step in the direction `μ`. -/
def step : Fin 4 → Site N n₃ n₄ := ![(1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1)]

/-- A lattice field: `U x μ` is the quaternion on the link from `x` to `x + step μ`. -/
abbrev Field (N n₃ n₄ : ℕ) := Site N n₃ n₄ → Fin 4 → ℍ[ℝ]

/-- The values of the field are in SU(2), that is, they are unit quaternions. -/
def IsSU2 (U : Field N n₃ n₄) : Prop := ∀ x μ, ‖U x μ‖ = 1

/-- The product of the field around the plaquette at `x` in the plane `μν`. For a unit quaternion the
conjugate `star` is the inverse. -/
def plaquette (U : Field N n₃ n₄) (x : Site N n₃ n₄) (μ ν : Fin 4) : ℍ[ℝ] :=
  U x μ * U (x + step μ) ν * star (U (x + step ν) μ) * star (U x ν)

/-- The sign of a plaquette. It is `-1` in the plane `01` at the sites with `x₀ = x₁ = N - 1`. For `s = 1` it is
also `-1` in the plane `23` at the sites with `x₂ = n₃ - 1` and `x₃ = n₄ - 1`. It is `1` for all other plaquettes.
(In `ℤ/N` the class of `N - 1` is `-1`.) -/
def fluxSign (s : Fin 2) (x : Site N n₃ n₄) (μ ν : Fin 4) : ℝ :=
  if μ = 0 ∧ ν = 1 ∧ x.1 = -1 ∧ x.2.1 = -1 then -1
  else if s = 1 ∧ μ = 2 ∧ ν = 3 ∧ x.2.2.1 = -1 ∧ x.2.2.2 = -1 then -1
  else 1

/-- The Wilson action: the sum of `1 - Re (ζ_p U_p)` over all plaquettes `p`. -/
def action [NeZero N] [NeZero n₃] [NeZero n₄] (s : Fin 2) (U : Field N n₃ n₄) : ℝ :=
  ∑ x, ∑ μ, ∑ ν ∈ Finset.Ioi μ, (1 - (fluxSign s x μ ν • plaquette U x μ ν).re)

/-! ## Statement 1 -/

/-- `U` is a critical point of the action: the derivative at `t = 0` along `exp (t ξ) U` is zero for every choice of
an imaginary quaternion `ξ x μ` on each link. (This function of `t` is differentiable, so `deriv` is the usual derivative.) -/
def IsCritical [NeZero N] [NeZero n₃] [NeZero n₄] (s : Fin 2) (U : Field N n₃ n₄) : Prop :=
  ∀ ξ : Field N n₃ n₄, (∀ x μ, (ξ x μ).re = 0) →
    deriv (fun t : ℝ => action s (fun x μ => NormedSpace.exp (t • ξ x μ) * U x μ)) 0 = 0

/-- **Statement 1.** The fields of zero action are isolated among the critical points, and a second unit of flux costs a
fixed amount of action, on every box. -/
def SecondFluxCosts : Prop :=
  ∀ (N n₃ n₄ : ℕ) [NeZero N] [NeZero n₃] [NeZero n₄], N ≤ n₃ → N ≤ n₄ →
    (∀ (s : Fin 2) (U : Field N n₃ n₄), IsSU2 U → IsCritical s U → action s U ≤ 1 / 10 ^ 4 →
      action s U = 0 ∧ s = 0) ∧
    (∀ U : Field N n₃ n₄, IsSU2 U → 1 / 10 ^ 4 < action 1 U) ∧
    (∃ U : Field N n₃ n₄, IsSU2 U ∧ action 0 U = 0)

/-! ## Statement 2 -/

/-- The four flat fields, one for each pair of signs `z₃, z₄`. The value is `i` on the links of direction `0` which cross the
seam `x₀ = N - 1`, `j` on the links of direction `1` which cross the seam `x₁ = N - 1`, `z₃` and `z₄` on the links of the
directions `2` and `3` which cross their seams, and `1` on all other links. -/
def vacuum (z₃ z₄ : ℤˣ) : Field N n₃ n₄ := fun x =>
  ![if x.1 = -1 then ⟨0, 1, 0, 0⟩ else 1, if x.2.1 = -1 then ⟨0, 0, 1, 0⟩ else 1,
    if x.2.2.1 = -1 then ((z₃ : ℤ) : ℍ[ℝ]) else 1, if x.2.2.2 = -1 then ((z₄ : ℤ) : ℍ[ℝ]) else 1]

/-- The gauge transformation `g` brings `U` to the form `(√(1 - |a|²) + a) V`, where `V` is the flat field `vacuum z₃ z₄` and
`a` is a field of imaginary quaternions. The last condition is the Landau gauge: the divergence of `a` is zero, with the
parallel transport of `V`. -/
structure LandauForm (U : Field N n₃ n₄) (z₃ z₄ : ℤˣ) (g : Site N n₃ n₄ → ℍ[ℝ])
    (a : Field N n₃ n₄) : Prop where
  gauge : ∀ x, ‖g x‖ = 1
  imaginary : ∀ x μ, (a x μ).re = 0
  field : ∀ x μ, g x * U x μ * star (g (x + step μ)) =
    ((Real.sqrt (1 - ‖a x μ‖ ^ 2) : ℝ) + a x μ) * vacuum z₃ z₄ x μ
  landau : ∀ x, ∑ μ, (star (vacuum z₃ z₄ (x - step μ) μ) * a (x - step μ) μ *
    vacuum z₃ z₄ (x - step μ) μ - a x μ) = 0

/-- **Statement 2.** Small action implies a small field in the Landau gauge, with constants that do not depend on the box. The
three bounds are for the covariant differences of `a` in `ℓ²`, for `a` in `ℓ²` and for `a` in `ℓ⁴`. -/
def SmallActionLandauGauge : Prop :=
  ∀ (N n₃ n₄ : ℕ) [NeZero N] [NeZero n₃] [NeZero n₄], N ≤ n₃ → N ≤ n₄ →
    ∀ (s : Fin 2) (U : Field N n₃ n₄), IsSU2 U → action s U ≤ 1 / 10 ^ 5 →
      s = 0 ∧ ∃ (z₃ z₄ : ℤˣ) (g : Site N n₃ n₄ → ℍ[ℝ]) (a : Field N n₃ n₄),
        LandauForm U z₃ z₄ g a ∧
        ∑ x, ∑ μ, ∑ ν, ‖vacuum z₃ z₄ x ν * a (x + step ν) μ * star (vacuum z₃ z₄ x ν) - a x μ‖ ^ 2 ≤
          4 * action s U ∧
        ∑ x, ∑ μ, ‖a x μ‖ ^ 2 ≤ (N : ℝ) ^ 2 * action s U ∧
        ∑ x, ∑ μ, ‖a x μ‖ ^ 4 ≤ 43 * action s U ^ 2 ∧
        ∀ (z₃' z₄' : ℤˣ) (g' : Site N n₃ n₄ → ℍ[ℝ]) (a' : Field N n₃ n₄),
          LandauForm U z₃' z₄' g' a' → ∑ x, ∑ μ, ‖a' x μ‖ ^ 4 < 1 / 10 ^ 8 →
            z₃' = z₃ ∧ z₄' = z₄ ∧ a' = a ∧ (g' = g ∨ g' = -g)

end IsolatedVacuum
