/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import TwoPhase.Untwisted

/-!
# The order parameter on the lattice

The correlation of an odd observable of a slice at half a period, defined with the Wilson weight on the box `s × a × b`, is read as a trace of the transfer kernel, along the axis 2 (`slices_axis_two`) and along
the axis 1 (`slices_axis_one`). With `order_inequality` it bounds the two partition functions with one twist, and `untwisted_test` gives the hypothesis of the criterion.
-/

noncomputable section

namespace TwoPhase

open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar OneBox Haar3 Haar3.Aire Haar3.Aire.Flux Haar3.Torsions Haar3.Cube

theorem next_rotate {m : ℕ} (t : Fin m) : BoiteWilson.suivant t = finRotate m t := by
  cases m with
  | zero => exact t.elim0
  | succ m =>
    rw [finRotate_apply]
    apply Fin.ext
    simp [BoiteWilson.suivant, Fin.val_add]

/-- **Reading in slices along the axis 2**, for a bounded measurable function of the slices. (For continuous functions this is `lecture_wilson` of `Haar3.lean`; the proof is the same.) -/
theorem slices_axis_two (β : ℝ) {a b c : ℕ} {F : (Fin c → Lien2 a b → HH1) → ℝ} (hF : Measurable F) {B : ℝ} (hB : ∀ xs, |F xs| ≤ B) :
    ∫ U, poidsK (pas3 a b c) (fun _ => β) U * F (tranches U) ∂(Measure.pi fun _ : Lien3 a b c => haarSU2) =
      ∫ xs : Fin c → Lien2 a b → HH1, (∏ t, noyau2 β a b (xs t) (xs (finRotate c t))) * F xs ∂(Measure.pi fun _ => mesTranche2 a b) := by
  let G : (Lien3 a b c → HH1) → ℝ := fun U => poidsK (pas3 a b c) (fun _ => β) U * F (tranches U)
  have htr : Measurable (tranches (a := a) (b := b) (c := c)) := (continuous_pi fun t => continuous_pi fun e => continuous_apply _ : Continuous (tranches (a := a) (b := b) (c := c))).measurable
  have hpc := poidsK_continue (pas3 a b c) (fun _ => β)
  have hG : Measurable G := hpc.measurable.mul (hF.comp htr)
  obtain ⟨W, hW⟩ := isCompact_univ.exists_bound_of_continuousOn hpc.continuousOn
  have hGb : ∀ U, |G U| ≤ W * B := fun U => by
    have h1 := hW U (Set.mem_univ U)
    rw [Real.norm_eq_abs] at h1
    rw [abs_mul]
    exact mul_le_mul h1 (hB _) (abs_nonneg _) ((abs_nonneg _).trans h1)
  have hmp := measurePreserving_configDe a b c
  let μx : Measure (Fin c → Lien2 a b → HH1) := Measure.pi fun _ : Fin c => mesTranche2 a b
  let μh : Measure (Site2 a b → HH1) := Measure.pi fun _ : Site2 a b => haarSU2
  let ν : Measure (Fin c → Site2 a b → HH1) := Measure.pi fun _ : Fin c => μh
  have : IsProbabilityMeasure μh := by dsimp only [μh]; infer_instance
  have : IsProbabilityMeasure ν := by dsimp only [ν]; infer_instance
  have hi : Integrable (fun p : (Fin c → Lien2 a b → HH1) × (Fin c → Site2 a b → HH1) => G (configDe p.1 p.2)) (μx.prod ν) :=
    MassGap.KernelPower.integrable_of_bdd (hG.comp hmp.measurable) fun p => hGb _
  calc
    _ = ∫ U, G U ∂(Measure.map (fun p : (Fin c → Lien2 a b → HH1) × (Fin c → Site2 a b → HH1) => configDe p.1 p.2) (mesTranches a b c)) := by rw [hmp.map_eq]
    _ = ∫ p, G (configDe p.1 p.2) ∂(μx.prod ν) := integral_map hmp.measurable.aemeasurable hG.aestronglyMeasurable
    _ = ∫ xs, ∫ hs, G (configDe xs hs) ∂ν ∂μx := integral_prod _ hi
    _ = _ := by
      refine integral_congr_ae (Filter.Eventually.of_forall fun xs => ?_)
      let f : Fin c → (Site2 a b → HH1) → ℝ := fun t h => tempK (fun _ => β) (xs t) h (xs (BoiteWilson.suivant t))
      have hprod : (∫ hs, (∏ t : Fin c, f t (hs t)) ∂ν) = ∏ t : Fin c, (∫ h, f t h ∂μh) := MeasureTheory.integral_fintype_prod_eq_prod _
      have h1 : ∀ hs : Fin c → Site2 a b → HH1, G (configDe xs hs) = ((∏ t, poidsK (pas2 a b) (fun _ => β) (xs t)) * F xs) * ∏ t : Fin c, f t (hs t) := by
        intro hs
        change poidsK (pas3 a b c) (fun _ => β) (configDe xs hs) * F (tranches (configDe xs hs)) = _
        rw [tranches_configDe, poidsK_decode]
        change _ * (∏ t : Fin c, f t (hs t)) * F xs = _
        ring
      change ∫ hs, G (configDe xs hs) ∂ν = _
      simp only [h1]
      rw [integral_const_mul, hprod, mul_right_comm]
      congr 1
      simp only [f, next_rotate]
      rw [recolle (S := poidsK (pas2 a b) fun _ => β) (fun x => (poidsK_pos _ _ x).le)]
      rfl

/-- The slice of the box `s × a × b` at the coordinate `t` of the axis 1: a field on `s × b`. -/
def slice1 {s a b : ℕ} (U : Lien3 s a b → HH1) (t : Fin a) : Lien2 s b → HH1 := fun e => U ((e.1.1, t, e.1.2), if e.2 = 0 then 0 else 2)

/-- **Reading in slices along the axis 1.** -/
theorem slices_axis_one (β : ℝ) {s a b : ℕ} {F : (Fin a → Lien2 s b → HH1) → ℝ} (hF : Measurable F) {B : ℝ} (hB : ∀ xs, |F xs| ≤ B) :
    ∫ U, poidsK (pas3 s a b) (fun _ => β) U * F (slice1 U) ∂(Measure.pi fun _ : Lien3 s a b => haarSU2) =
      ∫ xs : Fin a → Lien2 s b → HH1, (∏ t, noyau2 β s b (xs t) (xs (finRotate a t))) * F xs ∂(Measure.pi fun _ => mesTranche2 s b) := by
  refine Eq.trans ?_ (slices_axis_two β hF hB)
  refine integral_poidsK_perm (Equiv.swap (1 : Fin 3) 2) (perm23 s a b) (pas3 s a b) (pas3 s b a) (pas3_perm23 s a b) (fun _ => β) (fun _ => β) (fun _ _ => rfl)
    (fun U => F (slice1 U)) (fun U => F (tranches U)) fun U => ?_
  congr 1
  funext t e
  obtain ⟨⟨i, j⟩, k⟩ := e
  fin_cases k <;> rfl

/-! ## The bound of one twist by the correlation -/

/-- An odd observable of the slice `s × n`: measurable, bounded by 1, and odd under the centre almost everywhere. -/
structure OddObservable (s n : ℕ) (M : (Lien2 s n → HH1) → ℝ) : Prop where
  meas : Measurable M
  bound : ∀ U, |M U| ≤ 1
  odd : ∀ᵐ U ∂mesTranche2 s n, M (Haar3.Aire.flip s n U) = -M U

/-- **A correlation at half a period bounds the twist**, for the kernel of the slices `s × n` and the period `2T`. -/
theorem twist_le (β : ℝ) (s n : ℕ) {T : ℕ} (hT : 1 ≤ T) {M : (Lien2 s n → HH1) → ℝ} (hM : OddObservable s n M) {r : ℝ}
    (hr : r * Z8 β false false false s n (2 * T) = ∫ xs : Fin (2 * T) → Lien2 s n → HH1, (∏ t, noyau2 β s n (xs t) (xs (finRotate (2 * T) t))) * (M (xs ⟨0, by omega⟩) * M (xs ⟨T, by omega⟩))
      ∂(Measure.pi fun _ => mesTranche2 s n)) :
    Z8 β false true false s n (2 * T) ≤ Real.sqrt (1 - r ^ 2) * Z8 β false false false s n (2 * T) := by
  have h := order_inequality (μ := mesTranche2 s n) (noyau2_borne β s n) (noyau2_symm β s n) (flip_preserve s n) (flip_flip s n) hM.meas hM.bound hM.odd hT
  have e1 : Noyau.cyc (mesTranche2 s n) (noyau2 β s n) (2 * T) = Z8 β false false false s n (2 * T) := by rw [Z8_sans, Z3_cyc]
  have e2 : ∫ x, Noyau.iter (mesTranche2 s n) (noyau2 β s n) (2 * T - 1) (Haar3.Aire.flip s n x) x ∂(mesTranche2 s n) = Z8 β false true false s n (2 * T) := by
    have := lecture8 β false true false s n (2 * T - 1)
    rw [show 2 * T - 1 + 1 = 2 * T by omega] at this
    exact this.symm
  have e3 : ∫ xs : Fin (2 * T) → Lien2 s n → HH1, (∏ t, noyau2 β s n (xs t) (xs (finRotate (2 * T) t))) * M (xs ⟨0, by omega⟩) * M (xs ⟨T, by omega⟩) ∂(Measure.pi fun _ => mesTranche2 s n) =
      r * Z8 β false false false s n (2 * T) := by
    rw [hr]
    simp only [mul_assoc]
  rw [e1, e2, e3] at h
  have N := Z8_pos β false false false s n (2 * T)
  have q := Z8_pos β false true false s n (2 * T)
  have r1 : 0 ≤ 1 - r ^ 2 := by
    by_contra hc
    push Not at hc
    nlinarith [mul_pos_of_neg_of_neg hc (neg_neg_of_pos (pow_pos N 2)), sq_nonneg (Z8 β false true false s n (2 * T))]
  refine le_of_pow_le_pow_left₀ two_ne_zero (mul_nonneg (Real.sqrt_nonneg _) N.le) ?_
  rw [mul_pow, Real.sq_sqrt r1]
  nlinarith

/-- `η = u₁ + u₂ + min u₁ u₂`, `u_i = √(1 - r_i²)`. -/
def defect (r₁ r₂ : ℝ) : ℝ := Real.sqrt (1 - r₁ ^ 2) + Real.sqrt (1 - r₂ ^ 2) + min (Real.sqrt (1 - r₁ ^ 2)) (Real.sqrt (1 - r₂ ^ 2))

/-- **From the ordinary partition functions and the order parameter to the hypothesis of the criterion**, on the boxes `s × 2T × 4T` and `s × 4T × 4T`. The numbers `r₁`, `r₂` are the correlations at half a
period along the axes 1 and 2 of the first box. -/
theorem criterion_from_order (β : ℝ) (s : ℕ) {T : ℕ} (hT : 1 ≤ T) {M₁ : (Lien2 s (2 * (2 * T)) → HH1) → ℝ} {M₂ : (Lien2 s (2 * T) → HH1) → ℝ}
    (h₁ : OddObservable s (2 * (2 * T)) M₁) (h₂ : OddObservable s (2 * T) M₂) {r₁ r₂ ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ : ρ ≤ 5 / 4)
    (hr₁ : r₁ * Z8 β false false false s (2 * T) (2 * (2 * T)) =
      ∫ U, poidsK (pas3 s (2 * T) (2 * (2 * T))) (fun _ => β) U * (M₁ (slice1 U ⟨0, by omega⟩) * M₁ (slice1 U ⟨T, by omega⟩)) ∂(Measure.pi fun _ : Lien3 s (2 * T) (2 * (2 * T)) => haarSU2))
    (hr₂ : r₂ * Z8 β false false false s (2 * T) (2 * (2 * T)) =
      ∫ U, poidsK (pas3 s (2 * T) (2 * (2 * T))) (fun _ => β) U * (M₂ (tranches U ⟨0, by omega⟩) * M₂ (tranches U ⟨2 * T, by omega⟩)) ∂(Measure.pi fun _ : Lien3 s (2 * T) (2 * (2 * T)) => haarSU2))
    (test : Z8 β false false false s (2 * T) (2 * (2 * T)) ^ 2 * (1 + defect r₁ r₂) ^ 2 ≤ 2 * ρ * Z8 β false false false s (2 * (2 * T)) (2 * (2 * T))) :
    (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * T) (2 * (2 * T)) s) ^ 2 ≤ 4 * ρ * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * (2 * T)) (2 * (2 * T)) s := by
  have two : ∀ {n : ℕ} {M : (Lien2 s n → HH1) → ℝ}, OddObservable s n M → ∀ {c : ℕ} (i j : Fin c), Measurable (fun xs : Fin c → Lien2 s n → HH1 => M (xs i) * M (xs j)) ∧ ∀ xs : Fin c → Lien2 s n → HH1, |M (xs i) * M (xs j)| ≤ 1 :=
    fun {_ _} hM {_} i j => ⟨(hM.meas.comp (measurable_pi_apply i)).mul (hM.meas.comp (measurable_pi_apply j)), fun xs => by
      rw [abs_mul]; exact (mul_le_mul (hM.bound _) (hM.bound _) (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)⟩
  -- the axis 1: the period is `2 T`
  have t₁ : Z8 β false true false s (2 * (2 * T)) (2 * T) ≤ Real.sqrt (1 - r₁ ^ 2) * Z8 β false false false s (2 * (2 * T)) (2 * T) := by
    refine twist_le β s (2 * (2 * T)) hT h₁ ?_
    rw [← Z8_sym12 β false false false s (2 * T) (2 * (2 * T)), hr₁]
    obtain ⟨m, b⟩ := two h₁ (⟨0, by omega⟩ : Fin (2 * T)) ⟨T, by omega⟩
    exact slices_axis_one β (F := fun xs => M₁ (xs ⟨0, by omega⟩) * M₁ (xs ⟨T, by omega⟩)) m b
  -- the axis 2: the period is `4 T`
  have t₂ : Z8 β false true false s (2 * T) (2 * (2 * T)) ≤ Real.sqrt (1 - r₂ ^ 2) * Z8 β false false false s (2 * T) (2 * (2 * T)) := by
    refine twist_le β s (2 * T) (by omega : 1 ≤ 2 * T) h₂ ?_
    rw [hr₂]
    obtain ⟨m, b⟩ := two h₂ (⟨0, by omega⟩ : Fin (2 * (2 * T))) ⟨2 * T, by omega⟩
    exact slices_axis_two β (F := fun xs => M₂ (xs ⟨0, by omega⟩) * M₂ (xs ⟨2 * T, by omega⟩)) m b
  have turn : ∀ x y z a b, Z8 β x y z s a b = Z8 β y z x a b s := fun x y z a b => by rw [Z8_sym01, Z8_sym12]
  rw [Z8_sym12 β false true false, Z8_sym12 β false false false, turn, turn] at t₁
  rw [turn, turn] at t₂
  rw [turn, turn] at test
  exact untwisted_test β s hT (Real.sqrt_nonneg _) (Real.sqrt_nonneg _) hρ0 hρ t₁ t₂ test

end TwoPhase

#print axioms TwoPhase.criterion_from_order
