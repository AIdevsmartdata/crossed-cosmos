/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Paquets
import YM.Slice.Resident

/-! Integer physical translations of smeared lattice insertions.
Both supports must fit the actual fundamental cell. -/
set_option autoImplicit false
noncomputable section
namespace YM.OSGap
open Lattice Wilson Cells Slice Extraction Filter Set Function
open scoped Topology Matrix.Norms.Frobenius
variable {G : Gauge} {S : Schedule} {j p n : ℕ}

lemma place_add_wrap (x : Site (S.side j p)) (u : Cover)
    (h : ∀ a, -(S.radius p) < (S.place x + S.gridPoint j u) a ∧
                   (S.place x + S.gridPoint j u) a < S.radius p) :
    S.place (x + wrap (S.side j p) u) = S.place x + S.gridPoint j u := by
  have he : lift (x + wrap (S.side j p) u) = lift x + u := by
    refine lift_eq_iff.mpr ⟨by simp, ?_⟩
    intro i
    have H := h i
    change -(S.radius p) < S.a j * (lift x i : ℝ) + S.a j * (u i : ℝ) ∧
      S.a j * (lift x i : ℝ) + S.a j * (u i : ℝ) < S.radius p at H
    rw [Schedule.radius, ← S.span_side j p] at H
    have H1 : -((S.side j p).val : ℝ) < 2 * ((lift x i : ℝ) + (u i : ℝ)) := by
      apply lt_of_mul_lt_mul_left _ (S.a_pos j).le
      linarith
    have H2 : 2 * ((lift x i : ℝ) + (u i : ℝ)) ≤ ((S.side j p).val : ℝ) := by
      apply le_of_mul_le_mul_left _ (S.a_pos j)
      linarith
    rw [Pi.add_apply]
    exact_mod_cast And.intro H1 H2
  rw [Schedule.place, he]
  apply PiLp.ext
  intro i
  change S.a j * (((lift x i + u i : ℤ) : ℝ)) =
    S.a j * (lift x i : ℝ) + S.a j * (u i : ℝ)
  rw [Int.cast_add, mul_add]

lemma cells_add_wrap (C : Family G) (j p : ℕ) {n : ℕ}
    (r : Fin n → Site (C.side j p)) (u : Cover) (d : Points n)
    (hd : ∀ i, d i = C.S.gridPoint j u)
    (h : Order.cells C j p r + d ∈ Inside C.S p n) :
    Order.cells C j p (fun i => r i + wrap (C.side j p) u) =
      Order.cells C j p r + d := by
  apply PiLp.ext
  intro i
  change C.S.place (r i + wrap (C.side j p) u) = C.S.place (r i) + d i
  rw [hd]
  apply place_add_wrap
  intro a
  have H := h i a
  change -(C.S.radius p) < (C.S.place (r i) + d i) a ∧
    (C.S.place (r i) + d i) a < C.S.radius p at H
  rwa [hd] at H

def timeStep (S : Schedule) (j t : ℕ) : Cover :=
  fun i => ((t * (S.denominator j).val : ℕ) : ℤ) * (Lattice.step timeAxis : Cover) i

lemma timeStep_wrap (S : Schedule) (j p t : ℕ) :
    wrap (S.side j p) (timeStep S j t) =
       Time.offset timeAxis ((t * (S.denominator j).val : ℕ) : Per (S.side j p)) := by
  ext i
  change ((timeStep S j t i : ℤ) : Per (S.side j p)) = _
  by_cases e : i = timeAxis <;> simp [e, timeStep]

lemma timeStep_real (S : Schedule) (j t : ℕ) :
    S.gridPoint j (timeStep S j t) = (t:ℝ) • basis timeAxis := by
  apply PiLp.ext
  intro i
  change S.a j * ((timeStep S j t i : ℤ) : ℝ) = (t : ℝ) * basis timeAxis i
  by_cases e : i = timeAxis
  · have hn : (0 : ℝ) < (S.denominator j).val := by exact_mod_cast (S.denominator j).property
    simp [e,timeStep,Schedule.a]
    field_simp
  · simp [e,timeStep]



lemma weight_translate (C : Family G) (Q : ProbeT C.book) (t j p : ℕ)
    (hQ : suitable C.S p Q.f) (hV : suitable C.S p (pushTime Q t).f)
    (r : Fin Q.n → Site (C.side j p)) :
    Banks.weightValue C Q j p r = Banks.weightValue C (pushTime Q t) j p
      (fun i => r i + Time.offset timeAxis ((t * (C.S.denominator j).val : ℕ) :
        Per (C.side j p))) := by
  let d := offset4 Q.n t
  let u := timeStep C.S j t
  let r' := fun i => r i + wrap (C.side j p) u
  let x := Order.cells C j p r
  let y := Order.cells C j p r'
  have hd : ∀ i, d i = C.S.gridPoint j u := fun _ => (timeStep_real C.S j t).symm
  rw [← timeStep_wrap]
  change Q.f x = Q.f (y + -d)
  by_cases hx : Q.f x = 0
  · rw [hx]
    by_contra hv
    have hy : y + -d ∈ Inside C.S p Q.n := hQ (subset_closure (Ne.symm hv))
    have hn : ∀ i, (-d) i = C.S.gridPoint j (-u) := by
      intro i
      change -(d i) = _
      rw [hd]
      apply PiLp.ext
      intro a
      change -(C.S.a j * (u a : ℝ)) = C.S.a j * ((-u a : ℤ) : ℝ)
      rw [Int.cast_neg, mul_neg]
    have h := cells_add_wrap C j p r' (-u) (-d) hn hy
    have he : (fun i => r' i + wrap (C.side j p) (-u)) = r := by
      funext i
      simp [r']
    rw [he] at h
    exact hv (hx.symm.trans (congrArg (fun z => Q.f z) h))
  · have hn : (pushTime Q t).f (x+d) ≠ 0 := by
      change Q.f (x+d+ -d) ≠ 0
      simpa using hx
    have hi : x+d ∈ Inside C.S p Q.n := hV (subset_closure hn)
    have h : y = x+d := cells_add_wrap C j p r u d hd hi
    rw [h, add_neg_cancel_right]

lemma stem_shift (C : Family G) (Q : ProbeT C.book) (t j p : ℕ)
    (hQ : suitable C.S p Q.f) (hV : suitable C.S p (pushTime Q t).f)
    (U : Config G (C.side j p)) :
    Banks.stem C Q j p (translate (Time.offset timeAxis
      ((t * (C.S.denominator j).val : ℕ) : Per (C.side j p))) U) =
      Banks.stem C (pushTime Q t) j p U := by
  let b := Time.offset timeAxis ((t * (C.S.denominator j).val : ℕ) : Per (C.side j p))
  let e := Equiv.addRight (fun _ : Fin Q.n => b)
  unfold Banks.stem
  refine Eq.trans ?_ (Equiv.sum_comp e (fun r : Fin Q.n → Site (C.side j p) => Banks.base C (pushTime Q t) j p r U))
  apply Finset.sum_congr rfl
  intro r _
  unfold Banks.base
  rw [weight_translate C Q t j p hQ hV]
  suffices he : (∏ i, C.seen (Q.v i) (r i) (translate b U)) =
      (∏ i, C.seen (Q.v i) (r i+b) U) by
    exact congrArg (fun z : ℂ => _ * z) he
  refine Finset.prod_congr rfl ?_
  intro i _
  exact C.translation (r i) b (Q.v i).2 U

theorem stem_translate (C : Family G) (Q : ProbeT C.book) (t : ℕ) :
    ∀ᶠ p : ℕ in atTop, ∀ j (U : Config G (C.side j p)),
    Banks.stem C Q j p (translate (Time.offset timeAxis
      ((t * (C.S.denominator j).val : ℕ) : Per (C.side j p))) U) =
      Banks.stem C (pushTime Q t) j p U := by
  filter_upwards [reading C.S Q.f, reading C.S (pushTime Q t).f] with p hQ hV
  exact fun j U => stem_shift C Q t j p hQ hV U

#print axioms stem_translate
end YM.OSGap

