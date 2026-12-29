import YM.Copies.Contrat
import YM.Copies.L7.Carte
import YM.Copies.L7.Vide.StatementVide

/-! Second magnetic flux on the actual component field. The shift by one is
essential. On the matrix torus the corner is at zero, on the quaternionic
torus it is at -1. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Flux

open PlanLean2 IsolatedVacuum Quaternion
open scoped Matrix.Norms.Frobenius
open ChartRepresentation
variable {b : ℕ}

abbrev X (b : ℕ) := IsolatedVacuum.Site b (9*b) (3*b)
abbrev Y (b : ℕ) := PlanLean2.Site (big b 3)
abbrev toQ : S.El ≃* ChartGroup := ChartRepresentation.isoSU2.symm

def offset (x : X b) : Y b :=
  Fin.cons (α := fun i : Fin 4 => ZMod (big b 3 i)) (show ZMod b from x.1+1)
    (Fin.cons (α := fun i : Fin 3 => ZMod (big b 3 i.succ)) (show ZMod b from x.2.1+1)
      (Fin.cons (α := fun i : Fin 2 => ZMod (big b 3 i.succ.succ)) (show ZMod (9*b) from x.2.2.1+1)
        (Fin.cons (α := fun i : Fin 1 => ZMod (big b 3 i.succ.succ.succ)) (show ZMod (3*b) from x.2.2.2+1) (fun i => Fin.elim0 i))))

lemma offset_step (x : X b) (i : Fin 4) :
    offset (x + IsolatedVacuum.step i) = offset x + Pi.single i 1 := by
  funext j
  rw [Pi.add_apply]
  by_cases he : j = i
  · subst j
    rw [Pi.single_eq_same]
    fin_cases i <;> simp [offset, IsolatedVacuum.step] <;> rfl
  rw [Pi.single_eq_of_ne he, add_zero]
  fin_cases i <;> fin_cases j <;> try exact False.elim (he rfl)
  all_goals simp [offset, IsolatedVacuum.step] <;> rfl

def readField (U : Lien (big b 3) → S.El) : Field b (9*b) (3*b) :=
  fun x i => (toQ (U (offset x,i)) : ℍ[ℝ])

lemma isSU (U : Lien (big b 3) → S.El) : IsSU2 (readField U) :=
  fun _ _ => chartGroup_norm _

lemma read_plaquette (U : Lien (big b 3) → S.El) (x : X b) (i j : Fin 4) :
    plaquette (readField U) x i j =
      (toQ (plaq U (offset x) i j) : ℍ[ℝ]) := by
  simp only [plaquette, readField, offset_step, plaq, map_mul, map_inv]
  rfl

lemma price_read (u : S.El) : S.price u = 1 - (toQ u : ℍ[ℝ]).re := by
  have ht := chartToSU2_trace (toQ u)
  change (ChartRepresentation.isoSU2 (ChartRepresentation.isoSU2.symm u)).val.val.trace.re / 2 =
    (toQ u : ℍ[ℝ]).re at ht
  rw [MulEquiv.apply_symm_apply] at ht
  rw [← ht]
  change 1 - u.val.val.trace.re / ((2:ℕ):ℝ) = _
  norm_num <;> rfl

lemma price_neg (u : S.El) : S.price (negOne*u) = 1 - (-1:ℝ)*(toQ u : ℍ[ℝ]).re := by
  have h := price_read u
  change 1 - u.val.val.trace.re / ((2:ℕ):ℝ) = _ at h
  change 1 - ((-1:Matrix (Fin (S.n + 1)) (Fin (S.n + 1)) ℂ)*u.val.val).trace.re / ((2:ℕ):ℝ) = _
  rw [Matrix.neg_mul, Matrix.one_mul, Matrix.trace_neg, Complex.neg_re]
  linarith

lemma zero0 (x : X b) : offset x 0 = 0 ↔ x.1 = -1 := by
  change x.1 + 1 = 0 ↔ x.1 = -1
  exact add_eq_zero_iff_eq_neg
lemma zero1 (x : X b) : offset x 1 = 0 ↔ x.2.1 = -1 := by
  change x.2.1 + 1 = 0 ↔ x.2.1 = -1
  exact add_eq_zero_iff_eq_neg
lemma zero2 (x : X b) : offset x 2 = 0 ↔ x.2.2.1 = -1 := by
  change x.2.2.1 + 1 = 0 ↔ x.2.2.1 = -1
  exact add_eq_zero_iff_eq_neg
lemma zero3 (x : X b) : offset x 3 = 0 ↔ x.2.2.2 = -1 := by
  change x.2.2.2 + 1 = 0 ↔ x.2.2.2 = -1
  exact add_eq_zero_iff_eq_neg

set_option maxHeartbeats 800000 in
lemma sign_read (x : X b) (i j : Fin 4) (hij : i < j) (u : S.El) :
    S.price (coin true (offset x) i j * u) =
      1 - fluxSign 1 x i j * (toQ u : ℍ[ℝ]).re := by
  by_cases ha : i = 0 ∧ j = 1
  · rcases ha with ⟨rfl,rfl⟩
    rw [coin, fluxSign]
    by_cases h : x.1 = -1 ∧ x.2.1 = -1
    · rw [if_pos ⟨rfl,(zero0 x).mpr h.1,(zero1 x).mpr h.2⟩,
          if_pos ⟨rfl,rfl,h.1,h.2⟩]
      exact price_neg u
    · rw [if_neg (fun p => h ⟨(zero0 x).mp p.2.1,(zero1 x).mp p.2.2⟩),
          if_neg (fun p => h p.2.2), if_neg (fun p => (by decide : (0:Fin 4) ≠ 2) p.2.1),
          one_mul, one_mul]
      exact price_read u
  by_cases hb : i = 2 ∧ j = 3
  · rcases hb with ⟨rfl,rfl⟩
    rw [coin, fluxSign, if_neg (show ¬ ((2:Fin 4) = 0 ∧ (3:Fin 4) = 1 ∧ x.1 = -1 ∧ x.2.1 = -1) from fun p => (by decide : (2:Fin 4) ≠ 0) p.1)]
    by_cases h : x.2.2.1 = -1 ∧ x.2.2.2 = -1
    · rw [if_pos ⟨rfl,(zero2 x).mpr h.1,(zero3 x).mpr h.2⟩,
          if_pos ⟨rfl,rfl,rfl,h.1,h.2⟩]
      exact price_neg u
    · rw [if_neg (fun p => h ⟨(zero2 x).mp p.2.1,(zero3 x).mp p.2.2⟩),
          if_neg (fun p => h p.2.2.2), one_mul, one_mul]
      exact price_read u
  have hk : kap true i j = false := by
    revert hij ha hb
    fin_cases i <;> fin_cases j <;> decide
  rw [coin, if_neg (fun p => Bool.false_ne_true (hk.symm.trans p.1)), fluxSign,
      if_neg (fun p => ha ⟨p.1,p.2.1⟩), if_neg (fun p => hb ⟨p.2.1,p.2.2.1⟩), one_mul, one_mul]
  exact price_read u

lemma one_face {U : Lien (big b 3) → S.El} {ρ : ℝ} (h : U ∈ Sain true (big b 3) ρ)
    (x : X b) (i j : Fin 4) (hij : i < j) :
    1 - (fluxSign 1 x i j • plaquette (readField U) x i j).re ≤ ρ^2/2 := by
  rw [read_plaquette, Quaternion.re_smul, smul_eq_mul, ← sign_read x i j hij]
  have hc : S.chord (coin true (offset x) i j * plaq U (offset x) i j) ≤ ρ :=
    h (offset x) ⟨(i,j),hij⟩
  have hh := pow_le_pow_left₀ (S.chord_nonneg _) hc 2
  rw [S.chord_price] at hh
  linarith

open Finset
variable [NeZero b]

lemma second_upper {U : Lien (big b 3) → S.El} {ρ : ℝ} (h : U ∈ Sain true (big b 3) ρ) :
    action 1 (readField U) ≤ 216 * (b:ℝ)^4 * ρ^2 := by
  let f := fun (x : X b) (i j : Fin 4) =>
    1 - (fluxSign 1 x i j • plaquette (readField U) x i j).re
  have row (x : X b) (i : Fin 4) : ∑ j ∈ Ioi i, f x i j ≤ 4 * (ρ^2/2) := by
    calc
      _ ≤ ∑ _j ∈ Ioi i, ρ^2 / 2 :=
        Finset.sum_le_sum fun j hj => one_face h x i j (Finset.mem_Ioi.mp hj)
      _ ≤ _ := by
        rw [sum_const, nsmul_eq_mul]
        have hk : (Ioi i).card ≤ 4 := (card_le_univ _).trans (by simp)
        exact mul_le_mul_of_nonneg_right (by exact_mod_cast hk) (by positivity)
  have hc : Fintype.card (X b) = b * (b * (9*b * (3*b))) := by
    simp [X, IsolatedVacuum.Site, Fintype.card_prod, ZMod.card]
  calc
    _ ≤ ∑ _x : X b, ∑ _i : Fin 4, 4 * (ρ^2/2) := by
      exact Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun i _ => row x i
    _ = _ := by
      simp only [sum_const, card_univ, hc, Fintype.card_fin, nsmul_eq_mul]
      push_cast
      ring

lemma no_twist (hflux : SecondFluxCosts) {ρ : ℝ}
    (hρ : 216 * (b:ℝ)^4 * ρ^2 ≤ 1 / 10^4) :
    Sain true (big b 3) ρ = ∅ := by
  apply Set.eq_empty_of_forall_notMem
  intro U hU
  have hh := (hflux b (9*b) (3*b) (by omega) (by omega)).2.1 _ (isSU U)
  exact (not_le_of_gt hh) ((second_upper hU).trans hρ)

#print axioms no_twist
end YM.Copies.L7.Flux
