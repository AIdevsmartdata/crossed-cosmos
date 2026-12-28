/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Statement3D

/-!
# Infinite volume from the same two inequalities: the statement alone

This file adds one statement, `LimitFromOneBox`, to those of `Statement.lean`; `CheckLimit.lean` proves it. The definitions are those of the file `Statement.lean` of an earlier deposit
(doi 10.5281/zenodo.25628350), where the same conclusion was proved under the inequalities with the constants `1.02` and `0.06`. The warnings of `Statement.lean` apply here too: the inequalities are
hypotheses, the lattice spacing is fixed, and `∃!` speaks of the limit along the tori with even sides, not of the uniqueness of the Gibbs measure.
-/

open MeasureTheory Filter Topology

noncomputable section

namespace OneBoxTest

/-- The Wilson action `∑ (1 - ½ tr U_p)`. -/
def action (a b c : ℕ) (U : Link a b c → SU2) : ℝ :=
  ∑ p : Site a b c × Plane, (1 - halfTrace (plaquette a b c U p))

/-- The partition function `Z_β(a,b,c)` of the periodic lattice `a × b × c`. -/
def Z (β : ℝ) (a b c : ℕ) : ℝ :=
  ∫ U : Link a b c → SU2, Real.exp (-β * action a b c U) ∂(Measure.pi fun _ => haar)

abbrev SiteZ := ℤ × ℤ × ℤ

/-- Fields on the links of `ℤ³`, with the product topology: a compact space. -/
abbrev Field := SiteZ × Fin 3 → SU2

/-- The coordinate `v_i`. -/
def coord (v : SiteZ) (i : Fin 3) : ℤ := if i = 0 then v.1 else if i = 1 then v.2.1 else v.2.2

/-- The vector `t e_i`. -/
def along (i : Fin 3) (t : ℤ) : SiteZ := (if i = 0 then t else 0, if i = 1 then t else 0, if i = 2 then t else 0)

/-- Reduction modulo `M ≥ 1`. -/
def reduce (M : ℕ) (hM : 0 < M) (x : ℤ) : Fin M :=
  ⟨(x % (M : ℤ)).toNat, by
    have h0 : (0 : ℤ) < M := by exact_mod_cast hM
    have h1 := Int.emod_nonneg x h0.ne'
    have h2 := Int.emod_lt_of_pos x h0
    omega⟩

/-- The periodic field on `ℤ³` given by a field on the torus `a × b × c`. -/
def periodic (a b c : ℕ) (U : Link a b c → SU2) : Field := fun l =>
  if h : 0 < a ∧ 0 < b ∧ 0 < c then U ((reduce a h.1 l.1.1, reduce b h.2.1 l.1.2.1, reduce c h.2.2 l.1.2.2), l.2) else 1

/-- The Wilson expectation of `f` on the torus `a × b × c`. -/
def expectation (β : ℝ) (a b c : ℕ) (f : Field → ℝ) : ℝ :=
  (∫ U : Link a b c → SU2, f (periodic a b c U) * Real.exp (-β * action a b c U) ∂(Measure.pi fun _ => haar)) / Z β a b c

/-- Translation of fields: `(shift t U)(x, i) = U(x + t, i)`. -/
def shift (t : SiteZ) : C(Field, Field) := ⟨fun U l => U (l.1 + t, l.2), continuous_pi fun _ => continuous_apply _⟩

/-- `f` reads only the links (of the three axes) whose origin `x` has `0 ≤ x_i < R`. The slab is infinite in the two other directions. -/
def InSlab (i : Fin 3) (R : ℕ) (f : Field → ℝ) : Prop :=
  ∀ U V : Field, (∀ l : SiteZ × Fin 3, 0 ≤ coord l.1 i → coord l.1 i < R → U l = V l) → f U = f V

/-- The ordered product of the `n` links of axis `i` which follow the site `x`. -/
def line (x : SiteZ) (i : Fin 3) (n : ℕ) (U : Field) : SU2 :=
  (List.ofFn fun t : Fin n => U (x + along i ((t.val : ℕ) : ℤ), i)).prod

theorem line_continuous (x : SiteZ) (i : Fin 3) (n : ℕ) : Continuous (line x i n) := by
  unfold line
  simp only [List.ofFn_eq_map]
  exact continuous_list_prod _ fun t _ => continuous_apply _

/-- The rectangular Wilson loop with corner `x`, `R` steps along `i` and `S` steps along `j`: half the trace of the ordered product. -/
def loop (x : SiteZ) (i j : Fin 3) (R S : ℕ) : C(Field, ℝ) where
  toFun U := halfTrace (line x i R U * line (x + along i (R : ℤ)) j S U * (line (x + along j (S : ℤ)) i R U)⁻¹ * (line x j S U)⁻¹)
  continuous_toFun := by
    have h : Continuous halfTrace :=
      (Complex.continuous_re.comp (Continuous.matrix_trace continuous_subtype_val)).div_const 2
    exact h.comp ((((line_continuous _ _ _).mul (line_continuous _ _ _)).mul (line_continuous _ _ _).inv).mul (line_continuous _ _ _).inv)

/-- What is proved of the infinite-volume limit `ν`, at the coupling `β` and with the length `N`. -/
structure IsLimit (β : ℝ) (N : ℕ) (ν : C(Field, ℝ) →ₗ[ℝ] ℝ) : Prop where
  /-- `ν f` is the limit along all tori with even sides, in any proportions, when the three sides tend to infinity. -/
  limit : ∀ f : C(Field, ℝ),
    Tendsto (fun p : ℕ × ℕ × ℕ => expectation β (2 * p.1) (2 * p.2.1) (2 * p.2.2) f) atTop (𝓝 (ν f))
  positive : ∀ f : C(Field, ℝ), (∀ U, 0 ≤ f U) → 0 ≤ ν f
  normalised : ν 1 = 1
  invariant : ∀ (t : SiteZ) (f : C(Field, ℝ)), ν (f.comp (shift t)) = ν f
  /-- Decay of the correlations of two slab functions; `(t - R) / N` is the integer quotient. -/
  clustering : ∀ (i : Fin 3) (R t : ℕ), R ≤ t → ∀ f g : C(Field, ℝ), InSlab i R f → InSlab i R g →
    |ν (f * g.comp (shift (along i t))) - ν f * ν g| ≤ ‖f‖ * ‖g‖ * (0.9108 : ℝ) ^ ((t - R) / N)
  /-- Area law for plane rectangles. -/
  area : ∀ (x : SiteZ) (i j : Fin 3), i ≠ j → ∀ R S : ℕ, 1 ≤ R → 1 ≤ S →
    |ν (loop x i j R S)| ≤ Real.exp (-((R : ℝ) * S) / (25 * (N : ℝ) ^ 2))

/-- **Statement 5.** For every `β ≥ 0` and every positive even `n`: IF the two inequalities hold for this one size, THEN there is exactly one linear form with the property `IsLimit`, for `N = 768 n`. -/
def LimitFromOneBox : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∀ n : ℕ, 0 < n → 2 ∣ n → TwoInequalities (Ztwisted β) n → ∃! ν : C(Field, ℝ) →ₗ[ℝ] ℝ, IsLimit β (768 * n) ν

end OneBoxTest
