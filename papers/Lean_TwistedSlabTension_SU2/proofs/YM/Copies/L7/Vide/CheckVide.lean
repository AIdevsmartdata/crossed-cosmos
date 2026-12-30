import YM.Copies.L7.Vide.StatementVide
import YM.Copies.L7.Vide.Critique

/-!
# The proof of the statement `IsolatedVacuum.SecondFluxCosts`

The statement is in `StatementVide.lean`, which depends on Mathlib only. This file connects the box
`ℤ/N × ℤ/N × ℤ/n₃ × ℤ/n₄` with the general theorems on finite commutative groups.
-/

set_option linter.unusedSectionVars false

open Quaternion Finset

noncomputable section

namespace IsolatedVacuum

variable {N n₃ n₄ : ℕ}

/-! ### The signs -/

lemma prod_range_zmod (n : ℕ) [NeZero n] (F : ZMod n → ℝ) (y : ZMod n) :
    ∏ j ∈ range n, F (y + (j : ZMod n)) = ∏ z, F z := by
  have h1 : ∏ j ∈ range n, F (y + (j : ZMod n)) = ∏ z : ZMod n, F (y + z) := by
    refine Finset.prod_bij' (fun j _ => (j : ZMod n)) (fun z _ => z.val) ?_ ?_ ?_ ?_ ?_
    · intro j _; exact mem_univ _
    · intro z _; exact mem_range.2 (ZMod.val_lt z)
    · intro j hj; exact ZMod.val_cast_of_lt (mem_range.1 hj)
    · intro z _; exact ZMod.natCast_zmod_val z
    · intro j _; rfl
  rw [h1]
  exact Fintype.prod_equiv (Equiv.addLeft y) _ _ (fun z => rfl)

/-- One plaquette of a closed rectangle carries the sign `-1`. -/
lemma prod_signs (m n : ℕ) [NeZero m] [NeZero n] (a : ZMod m) (b : ZMod n) :
    ∏ l ∈ range m, ∏ r ∈ range n,
      (if a + (l : ZMod m) = -1 ∧ b + (r : ZMod n) = -1 then (-1 : ℝ) else 1) = -1 := by
  have h1 : ∀ l : ℕ, ∏ r ∈ range n,
      (if a + (l : ZMod m) = -1 ∧ b + (r : ZMod n) = -1 then (-1 : ℝ) else 1) =
      if a + (l : ZMod m) = -1 then (-1 : ℝ) else 1 := by
    intro l
    rw [prod_range_zmod n (fun w => if a + (l : ZMod m) = -1 ∧ w = -1 then (-1 : ℝ) else 1) b]
    by_cases h : a + (l : ZMod m) = -1
    · simp [h]
    · simp [h]
  rw [prod_congr rfl fun l _ => h1 l, prod_range_zmod m (fun z => if z = -1 then (-1 : ℝ) else 1) a]
  simp

lemma fluxSign_sq (s : Fin 2) (x : Site N n₃ n₄) (i j : Fin 4) :
    fluxSign s x i j * fluxSign s x i j = 1 := by
  unfold fluxSign; split_ifs <;> norm_num

lemma fluxSign_ortho (s : Fin 2) (i j k : Fin 4) (x : Site N n₃ n₄) (hi : k ≠ i) (hj : k ≠ j) :
    fluxSign s (x + step k) i j = fluxSign s x i j := by
  obtain ⟨a, b, c, d⟩ := x
  unfold fluxSign
  by_cases h1 : i = 0 ∧ j = 1
  · obtain ⟨rfl, rfl⟩ := h1
    fin_cases k <;> simp_all [step]
  · by_cases h2 : i = 2 ∧ j = 3
    · obtain ⟨rfl, rfl⟩ := h2
      fin_cases k <;> simp_all [step]
    · have e : ∀ y : Site N n₃ n₄, (if i = 0 ∧ j = 1 ∧ y.1 = -1 ∧ y.2.1 = -1 then (-1 : ℝ)
          else if s = 1 ∧ i = 2 ∧ j = 3 ∧ y.2.2.1 = -1 ∧ y.2.2.2 = -1 then -1 else 1) = 1 := by
        intro y
        rw [if_neg (fun h => h1 ⟨h.1, h.2.1⟩), if_neg (fun h => h2 ⟨h.2.1, h.2.2.1⟩)]
      rw [e, e]

/-- The field and the signs, as data on a finite commutative group. -/
def data (s : Fin 2) (U : Field N n₃ n₄) (hU : IsSU2 U) : Vide.Data (Site N n₃ n₄) where
  U := U
  e := step
  ζ := fun i j x => fluxSign s x i j
  unit := hU
  sign := fun i j x => fluxSign_sq s x i j
  ortho := fun i j k x hi hj => fluxSign_ortho s i j k x hi hj

variable [NeZero N] [NeZero n₃] [NeZero n₄]

lemma action_eq (s : Fin 2) (U : Field N n₃ n₄) :
    action s U = Vide.act (step : Fin 4 → Site N n₃ n₄) (fun i j x => fluxSign s x i j) U := by
  have i0 : Finset.Ioi (0 : Fin 4) = {1, 2, 3} := by decide
  have i1 : Finset.Ioi (1 : Fin 4) = {2, 3} := by decide
  have i2 : Finset.Ioi (2 : Fin 4) = {3} := by decide
  have i3 : Finset.Ioi (3 : Fin 4) = ∅ := by decide
  refine sum_congr rfl fun x _ => ?_
  rw [Fin.sum_univ_four, i0, i1, i2, i3, sum_insert (by decide), sum_insert (by decide),
    sum_singleton, sum_insert (by decide), sum_singleton, sum_singleton, sum_empty]
  simp only [plaquette]
  ring

lemma closed (s : Fin 2) (U : Field N n₃ n₄) (hU : IsSU2 U) (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) :
    (data s U hU).Closed N n₃ n₄ where
  pos := NeZero.pos N
  sob := fun u hu => Vide.sobolev4 N N n₃ n₄ N (NeZero.pos N) le_rfl le_rfl h₃ h₄ u hu
  per0 := by simp [data, step]
  per1 := by simp [data, step]
  per2 := by simp [data, step]
  per3 := by simp [data, step]
  sgn01 := by
    intro x
    rw [← prod_signs N N x.1 x.2.1]
    refine prod_congr rfl fun l _ => prod_congr rfl fun r _ => ?_
    simp [data, step, fluxSign]
  sgn02 := by
    intro x
    refine prod_eq_one fun l _ => prod_eq_one fun r _ => ?_
    simp [data, fluxSign]
  sgn12 := by
    intro x
    refine prod_eq_one fun l _ => prod_eq_one fun r _ => ?_
    simp [data, fluxSign]

omit [NeZero N] in
lemma sgn23 (U : Field N n₃ n₄) (hU : IsSU2 U) (x : Site N n₃ n₄) :
    (data 1 U hU).sgn 2 3 n₃ n₄ x = -1 := by
  rw [← prod_signs n₃ n₄ x.2.2.1 x.2.2.2]
  refine prod_congr rfl fun l _ => prod_congr rfl fun r _ => ?_
  simp [data, step, fluxSign]

/-! ### The three parts of the statement -/

theorem critical_small (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) (s : Fin 2) (U : Field N n₃ n₄)
    (hU : IsSU2 U) (hc : IsCritical s U) (hs : action s U ≤ 1 / 10 ^ 4) :
    action s U = 0 ∧ s = 0 := by
  have C := closed s U hU h₃ h₄
  have hSa : (data s U hU).S = action s U :=
    (Vide.Data.S_eq_act _).trans (action_eq s U).symm
  have hS : (data s U hU).S ≤ 1 / 10 ^ 4 := by
    rw [hSa]; exact hs
  have hD : (data s U hU).DivFree := by
    refine Vide.Data.divFree_of_critical fun ξ hξ => ?_
    have h := hc ξ hξ
    simp only [action_eq] at h
    exact h
  constructor
  · rw [← hSa]; exact Vide.Data.S_eq_zero C hD hS
  · by_contra hne
    have h1 : s = 1 := by omega
    subst h1
    exact Vide.Data.flux_trivial C hD hS 0 (sgn23 U hU 0)

theorem second_flux (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) (U : Field N n₃ n₄) (hU : IsSU2 U) :
    1 / 10 ^ 4 < action 1 U := by
  obtain ⟨V, hV, hmin, hcrit⟩ := Vide.exists_min (step : Fin 4 → Site N n₃ n₄)
    (fun i j x => fluxSign 1 x i j)
  have h1 : action 1 V ≤ action 1 U := by rw [action_eq, action_eq]; exact hmin U hU
  have h2 : IsCritical 1 V := by
    intro ξ hξ
    simp only [action_eq]
    exact hcrit ξ hξ
  by_contra h
  have h3 := (critical_small h₃ h₄ 1 V hV h2 (h1.trans (not_lt.1 h))).2
  exact absurd h3 (by decide)

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma vacuum_su2 (z₃ z₄ : ℤˣ) : IsSU2 (vacuum z₃ z₄ : Field N n₃ n₄) := by
  let qi : ℍ[ℝ] := ⟨0, 1, 0, 0⟩
  let qj : ℍ[ℝ] := ⟨0, 0, 1, 0⟩
  have hi : ‖qi‖ = 1 := by
    refine (pow_eq_one_iff_of_nonneg (norm_nonneg qi) two_ne_zero).1 ?_
    rw [Vide.normsq]; norm_num [qi]
  have hj : ‖qj‖ = 1 := by
    refine (pow_eq_one_iff_of_nonneg (norm_nonneg qj) two_ne_zero).1 ?_
    rw [Vide.normsq]; norm_num [qj]
  have hz : ∀ z : ℤˣ, ‖((z : ℤ) : ℍ[ℝ])‖ = 1 := by
    intro z
    rcases Int.units_eq_one_or z with h | h <;> rw [h] <;> simp
  intro x μ
  fin_cases μ
  · change ‖(if x.1 = -1 then ⟨0, 1, 0, 0⟩ else 1 : ℍ[ℝ])‖ = 1
    split_ifs
    · exact hi
    · exact norm_one
  · change ‖(if x.2.1 = -1 then ⟨0, 0, 1, 0⟩ else 1 : ℍ[ℝ])‖ = 1
    split_ifs
    · exact hj
    · exact norm_one
  · change ‖(if x.2.2.1 = -1 then ((z₃ : ℤ) : ℍ[ℝ]) else 1 : ℍ[ℝ])‖ = 1
    split_ifs
    · exact hz _
    · exact norm_one
  · change ‖(if x.2.2.2 = -1 then ((z₄ : ℤ) : ℍ[ℝ]) else 1 : ℍ[ℝ])‖ = 1
    split_ifs
    · exact hz _
    · exact norm_one

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
/-- The flat field on a link of direction `i` does not change under the steps in other directions. -/
lemma vacuum_shift (z₃ z₄ : ℤˣ) {i j : Fin 4} (hij : i ≠ j) (x : Site N n₃ n₄) :
    vacuum z₃ z₄ (x + step j) i = vacuum z₃ z₄ x i := by
  obtain ⟨a, b, c, d⟩ := x
  fin_cases i <;> fin_cases j <;>
    first
    | exact absurd rfl hij
    | simp [vacuum, step]

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
/-- The flat field in the directions `2` and `3` is `1` or `-1`, so it commutes with all quaternions. -/
lemma vacuum_central (z₃ z₄ : ℤˣ) {j : Fin 4} (hj : 2 ≤ j) (x : Site N n₃ n₄) (q : ℍ[ℝ]) :
    vacuum z₃ z₄ x j * q = q * vacuum z₃ z₄ x j := by
  have key : ∀ (p : Prop) [Decidable p] (z : ℤˣ),
      (if p then ((z : ℤ) : ℍ[ℝ]) else 1) * q = q * (if p then ((z : ℤ) : ℍ[ℝ]) else 1) := by
    intro p _ z
    split_ifs
    · exact Int.cast_comm _ _
    · rw [one_mul, mul_one]
  fin_cases j
  · exact absurd hj (by decide)
  · exact absurd hj (by decide)
  · exact key _ z₃
  · exact key _ z₄

/-- All plaquettes of the flat fields are `1`. -/
lemma vacuum_flat (z₃ z₄ : ℤˣ) {i j : Fin 4} (hij : i < j) (x : Site N n₃ n₄) :
    fluxSign 0 x i j • plaquette (vacuum z₃ z₄) x i j = 1 := by
  rw [plaquette, vacuum_shift z₃ z₄ hij.ne', vacuum_shift z₃ z₄ hij.ne]
  by_cases hj : 2 ≤ j
  · have h1 : fluxSign 0 x i j = 1 := by
      have : j ≠ 1 := by rintro rfl; exact absurd hj (by decide)
      simp [fluxSign, this]
    rw [h1, one_smul, ← vacuum_central z₃ z₄ hj, mul_assoc (vacuum z₃ z₄ x j),
      Vide.mul_star_of_unit (vacuum_su2 z₃ z₄ x i), mul_one,
      Vide.mul_star_of_unit (vacuum_su2 z₃ z₄ x j)]
  · have hi : i = 0 := by omega
    have hj1 : j = 1 := by omega
    subst hi hj1
    obtain ⟨a, b, c, d⟩ := x
    by_cases ha : a = -1 <;> by_cases hb : b = -1 <;>
      (ext <;> simp [vacuum, fluxSign, ha, hb])

lemma vacuum_action (z₃ z₄ : ℤˣ) : action 0 (vacuum z₃ z₄ : Field N n₃ n₄) = 0 := by
  refine Finset.sum_eq_zero fun x _ => Finset.sum_eq_zero fun μ _ =>
    Finset.sum_eq_zero fun ν hν => ?_
  rw [vacuum_flat z₃ z₄ (Finset.mem_Ioi.1 hν)]
  simp

/-- **Statement 1 is proved.** -/
theorem second_flux_costs : SecondFluxCosts := by
  intro N n₃ n₄ _ _ _ h₃ h₄
  exact ⟨fun s U hU hc hs => critical_small h₃ h₄ s U hU hc hs,
    fun U hU => second_flux h₃ h₄ U hU, vacuum 1 1, vacuum_su2 1 1, vacuum_action 1 1⟩

end IsolatedVacuum

#print axioms IsolatedVacuum.second_flux_costs
