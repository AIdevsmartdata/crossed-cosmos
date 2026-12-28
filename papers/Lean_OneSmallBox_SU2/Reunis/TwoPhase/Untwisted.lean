/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import TwoPhase.Proofs

/-!
# The test on untwisted tori

The texts do not verify the inequality `P(l,2l)² ≤ (5/4) P(2l,2l)` directly. They bound the ratio `z = Z(l,2l)² / Z(2l,2l)` of the ordinary partition functions, and the correlations `r₁`, `r₂` of an odd
observable of a slice at half a period, in the two directions of the box `l × 2l`. With `u_i = √(1 - r_i²)` and `η = u₁ + u₂ + min u₁ u₂`, the inequality `z (1 + η)² ≤ 2 (1 + h)`, `h ≤ 1/4`, gives
`P(l,2l)² ≤ (1 + h) P(2l,2l)`. This is the lemma "test on untwisted tori" of the texts.

* `order_inequality`: a correlation close to 1 at half a period makes the partition function with the twist small. For a symmetric kernel: `p² + q² ≤ N²`.
* `untwisted_test`: the algebra of the eight partition functions.
-/

noncomputable section

namespace TwoPhase

open MeasureTheory ChaineHaar OneBox Haar3 Haar3.Aire Haar3.Aire.Flux Haar3.Torsions Haar3.Cube

/-! ## A correlation at half a period, and the trace with the involution -/

section Order

variable {X : Type} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ] {K : X → X → ℝ}

/-- The pointwise inequality: `α (a² - b²) m + 2 β a b ≤ R (a² + b²)` for `|m| ≤ 1` and `R² = α² + β²`. -/
theorem pointwise {α β R a b m : ℝ} (hR : 0 ≤ R) (h : R ^ 2 = α ^ 2 + β ^ 2) (hm : |m| ≤ 1) : α * ((a ^ 2 - b ^ 2) * m) + β * (2 * (a * b)) ≤ R * (a ^ 2 + b ^ 2) := by
  have m1 : m ^ 2 ≤ 1 := by rw [← sq_abs]; exact pow_le_one₀ (abs_nonneg _) hm
  refine le_of_sq_le_sq ?_ (by positivity)
  have c : (α * ((a ^ 2 - b ^ 2) * m) + β * (2 * (a * b))) ^ 2 ≤ (α ^ 2 + β ^ 2) * (((a ^ 2 - b ^ 2) * m) ^ 2 + (2 * (a * b)) ^ 2) := by
    nlinarith [sq_nonneg (α * (2 * (a * b)) - β * ((a ^ 2 - b ^ 2) * m))]
  have d : ((a ^ 2 - b ^ 2) * m) ^ 2 + (2 * (a * b)) ^ 2 ≤ (a ^ 2 + b ^ 2) ^ 2 := by
    nlinarith [mul_le_mul_of_nonneg_left m1 (sq_nonneg (a ^ 2 - b ^ 2))]
  calc _ ≤ (α ^ 2 + β ^ 2) * (((a ^ 2 - b ^ 2) * m) ^ 2 + (2 * (a * b)) ^ 2) := c
    _ ≤ (α ^ 2 + β ^ 2) * (a ^ 2 + b ^ 2) ^ 2 := mul_le_mul_of_nonneg_left d (by positivity)
    _ = _ := by rw [← h]; ring

/-- **Order and twist.** `σ` is a measure preserving involution, `M` is odd under `σ` and `|M| ≤ 1`. With `N = Tr K^(2T)`, `q = Tr σ K^(2T)` and `p` the trace with `M` inserted at the times `0` and `T`:
`p² + q² ≤ N²`. -/
theorem order_inequality (hK : Noyau.Borne K) (hsym : ∀ x y, K x y = K y x) {σ : X → X} (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x) {M : X → ℝ} (hM : Measurable M) (hM1 : ∀ x, |M x| ≤ 1)
    (hMσ : ∀ᵐ x ∂μ, M (σ x) = -M x) {T : ℕ} (hT : 1 ≤ T) :
    (∫ xs : Fin (2 * T) → X, (∏ t, K (xs t) (xs (finRotate (2 * T) t))) * M (xs ⟨0, by omega⟩) * M (xs ⟨T, by omega⟩) ∂(Measure.pi fun _ => μ)) ^ 2 +
      (∫ x, Noyau.iter μ K (2 * T - 1) (σ x) x ∂μ) ^ 2 ≤ Noyau.cyc μ K (2 * T) ^ 2 := by
  have hk := bdd_of_borne hK
  obtain ⟨S, hS⟩ : ∃ S, S = MassGap.KernelPower.iter μ K (T - 1) := ⟨_, rfl⟩
  have bS : MassGap.KernelPower.Bdd S := hS ▸ hk.iter _
  have sS : ∀ x y, S x y = S y x := hS ▸ MassGap.CyclicKernel.iter_symm hk hsym (T - 1)
  obtain ⟨D, hD⟩ := bS.bdd
  -- integrals over the product
  let ρ := μ.prod μ
  let e : X ≃ᵐ X := ⟨⟨σ, σ, hσσ, hσσ⟩, hσ.measurable, hσ.measurable⟩
  have he : MeasurePreserving (e.prodCongr (MeasurableEquiv.refl X)) ρ ρ := (show MeasurePreserving e μ μ from hσ).prod (MeasurePreserving.id μ)
  have hsub : ∀ F : X × X → ℝ, ∫ w, F (σ w.1, w.2) ∂ρ = ∫ w, F w ∂ρ := fun F => he.integral_comp' F
  have mS : Measurable fun w : X × X => S w.1 w.2 := bS.meas
  have mSσ : Measurable fun w : X × X => S (σ w.1) w.2 := bS.meas.comp ((hσ.measurable.comp measurable_fst).prodMk measurable_snd)
  have int : ∀ {F : X × X → ℝ}, Measurable F → (∃ C, ∀ w, |F w| ≤ C) → Integrable F ρ := fun hF ⟨C, hC⟩ => MassGap.KernelPower.integrable_of_bdd hF hC
  have DD : ∀ x y x' y', |S x y * S x' y'| ≤ D * D := fun x y x' y' => by
    rw [abs_mul]; exact mul_le_mul (hD _ _) (hD _ _) (abs_nonneg _) ((abs_nonneg _).trans (hD x y))
  have mM : Measurable fun w : X × X => M w.1 * M w.2 := (hM.comp measurable_fst).mul (hM.comp measurable_snd)
  have MM : ∀ w : X × X, |M w.1 * M w.2| ≤ 1 := fun w => by rw [abs_mul]; exact (mul_le_mul (hM1 _) (hM1 _) (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
  -- the four functions on the product
  have i1 : Integrable (fun w : X × X => S w.1 w.2 ^ 2) ρ := int (mS.pow_const 2) ⟨D * D, fun w => by rw [pow_two]; exact DD _ _ _ _⟩
  have i2 : Integrable (fun w : X × X => S (σ w.1) w.2 ^ 2) ρ := int (mSσ.pow_const 2) ⟨D * D, fun w => by rw [pow_two]; exact DD _ _ _ _⟩
  have i3 : Integrable (fun w : X × X => S w.1 w.2 * S (σ w.1) w.2) ρ := int (mS.mul mSσ) ⟨D * D, fun w => DD _ _ _ _⟩
  have i4 : Integrable (fun w : X × X => S w.1 w.2 ^ 2 * (M w.1 * M w.2)) ρ := int ((mS.pow_const 2).mul mM) ⟨D * D * 1, fun w => by
    rw [abs_mul, pow_two]; exact mul_le_mul (DD _ _ _ _) (MM w) (abs_nonneg _) ((abs_nonneg _).trans (DD w.1 w.2 w.1 w.2))⟩
  have i5 : Integrable (fun w : X × X => S (σ w.1) w.2 ^ 2 * (M w.1 * M w.2)) ρ := int ((mSσ.pow_const 2).mul mM) ⟨D * D * 1, fun w => by
    rw [abs_mul, pow_two]; exact mul_le_mul (DD _ _ _ _) (MM w) (abs_nonneg _) ((abs_nonneg _).trans (DD w.1 w.2 w.1 w.2))⟩
  have i6 : Integrable (fun w : X × X => S w.1 w.2 ^ 2 * (M w.1 * M w.2) - S (σ w.1) w.2 ^ 2 * (M w.1 * M w.2)) ρ := i4.sub i5
  have i7 : Integrable (fun w : X × X => 2 * (S w.1 w.2 * S (σ w.1) w.2)) ρ := i3.const_mul 2
  have i8 : Integrable (fun w : X × X => S w.1 w.2 ^ 2 + S (σ w.1) w.2 ^ 2) ρ := i1.add i2
  -- the three numbers
  obtain ⟨p, hp⟩ : ∃ p, p = ∫ w, S w.1 w.2 ^ 2 * (M w.1 * M w.2) ∂ρ := ⟨_, rfl⟩
  obtain ⟨q, hq⟩ : ∃ q, q = ∫ w, S w.1 w.2 * S (σ w.1) w.2 ∂ρ := ⟨_, rfl⟩
  obtain ⟨N, hN⟩ : ∃ N, N = ∫ w, S w.1 w.2 ^ 2 ∂ρ := ⟨_, rfl⟩
  have eN : Noyau.cyc μ K (2 * T) = N := by
    rw [cyc_hs hK hsym hT, ← hS, hN]
    exact (integral_prod (fun w : X × X => S w.1 w.2 ^ 2) i1).symm
  have eq : ∫ x, Noyau.iter μ K (2 * T - 1) (σ x) x ∂μ = q := by
    rw [hq, integral_prod _ i3, iter_eq_kernelPower, show 2 * T - 1 = (T - 1) + (T - 1) + 1 by omega, MassGap.KernelPower.iter_add hk, ← hS]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
    change S (σ x) y * S y x = S x y * S (σ x) y
    rw [sS y x, mul_comm]
  have ep : ∫ xs : Fin (2 * T) → X, (∏ t, K (xs t) (xs (finRotate (2 * T) t))) * M (xs ⟨0, by omega⟩) * M (xs ⟨T, by omega⟩) ∂(Measure.pi fun _ => μ) = p := by
    rw [cycle_deux hK hM hM1 (T := T) (b := T - 1) hT (by omega) (by omega) (by omega), ← hS, hp, integral_prod _ i4]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
    change M x * (S x y * (M y * S y x)) = S x y ^ 2 * (M x * M y)
    rw [sS y x]
    ring
  rw [eN, eq, ep]
  -- the change of variables
  have Nσ : ∫ w, S (σ w.1) w.2 ^ 2 ∂ρ = N := by rw [hN]; exact hsub fun w => S w.1 w.2 ^ 2
  have pσ : ∫ w, S (σ w.1) w.2 ^ 2 * (M w.1 * M w.2) ∂ρ = -p := by
    rw [hp, ← hsub fun w => S w.1 w.2 ^ 2 * (M w.1 * M w.2), ← integral_neg]
    refine integral_congr_ae ?_
    filter_upwards [(Measure.quasiMeasurePreserving_fst (μ := μ) (ν := μ)).ae hMσ] with w hw
    change _ = -(S (σ w.1) w.2 ^ 2 * (M (σ w.1) * M w.2))
    rw [hw]
    ring
  -- integration of the pointwise inequality
  obtain ⟨R, hR⟩ : ∃ R, R = Real.sqrt (p ^ 2 + q ^ 2) := ⟨_, rfl⟩
  have R0 : 0 ≤ R := hR ▸ Real.sqrt_nonneg _
  have R2 : R ^ 2 = p ^ 2 + q ^ 2 := by rw [hR]; exact Real.sq_sqrt (by positivity)
  have key : ∫ w, (p * (S w.1 w.2 ^ 2 * (M w.1 * M w.2) - S (σ w.1) w.2 ^ 2 * (M w.1 * M w.2)) + q * (2 * (S w.1 w.2 * S (σ w.1) w.2))) ∂ρ ≤ ∫ w, R * (S w.1 w.2 ^ 2 + S (σ w.1) w.2 ^ 2) ∂ρ := by
    refine integral_mono ((i6.const_mul p).add (i7.const_mul q)) (i8.const_mul R) fun w => ?_
    have := pointwise (a := S w.1 w.2) (b := S (σ w.1) w.2) R0 R2 (MM w)
    calc _ = p * ((S w.1 w.2 ^ 2 - S (σ w.1) w.2 ^ 2) * (M w.1 * M w.2)) + q * (2 * (S w.1 w.2 * S (σ w.1) w.2)) := by ring
      _ ≤ _ := this
  have l1 : ∫ w, (p * (S w.1 w.2 ^ 2 * (M w.1 * M w.2) - S (σ w.1) w.2 ^ 2 * (M w.1 * M w.2)) + q * (2 * (S w.1 w.2 * S (σ w.1) w.2))) ∂ρ = p * (p - -p) + q * (2 * q) := by
    rw [integral_add (i6.const_mul p) (i7.const_mul q), integral_const_mul, integral_const_mul, integral_const_mul, integral_sub i4 i5, ← hp, pσ, ← hq]
  have l2 : ∫ w, R * (S w.1 w.2 ^ 2 + S (σ w.1) w.2 ^ 2) ∂ρ = R * (N + N) := by
    rw [integral_const_mul, integral_add i1 i2, ← hN, Nσ]
  rw [l1, l2] at key
  have N0 : 0 ≤ N := hN ▸ integral_nonneg fun w => sq_nonneg _
  rcases R0.eq_or_lt with h0 | h0
  · rw [← R2, ← h0]
    nlinarith [sq_nonneg N]
  · have : R ≤ N := by
      refine le_of_mul_le_mul_left ?_ h0
      nlinarith
    rw [← R2]
    exact pow_le_pow_left₀ R0 this 2

end Order

/-! ## The algebra of the eight partition functions -/

/-- The last step, without division: `ZA`, `ZB` are the ordinary partition functions of the boxes `l × 2l` and `2l × 2l`, and `O` is the trace over the odd states of the seam on the first box. -/
theorem last_step {ZA ZB O η ρ PA PB : ℝ} (hA : 0 ≤ ZA) (hO : 0 ≤ O) (hOA : 2 * O ≤ ZA) (hη : 0 ≤ η) (hρ0 : 0 ≤ ρ) (hρ : ρ ≤ 5 / 4) (test : ZA ^ 2 * (1 + η) ^ 2 ≤ 2 * ρ * ZB)
    (hPA0 : 0 ≤ PA) (hPA : 2 * PA ≤ ZA * (1 + η) - O) (hPB : ZB - O ^ 2 ≤ 2 * PB) : PA ^ 2 ≤ ρ * PB := by
  have a : (2 * PA) ^ 2 ≤ (ZA * (1 + η) - O) ^ 2 := pow_le_pow_left₀ (by linarith) hPA 2
  have b : 2 * ρ * (ZB - O ^ 2) ≤ 2 * ρ * (2 * PB) := mul_le_mul_of_nonneg_left hPB (by linarith)
  have c : 2 * ρ * O ^ 2 ≤ 5 / 2 * O ^ 2 := mul_le_mul_of_nonneg_right (by linarith) (sq_nonneg O)
  have d : 7 / 2 * O * O ≤ 2 * ZA * O := mul_le_mul_of_nonneg_right (by linarith) hO
  have e : 0 ≤ ZA * η * O := mul_nonneg (mul_nonneg hA hη) hO
  nlinarith

/-- The sector traces at even lengths are nonnegative. -/
theorem sector_nonneg (β : ℝ) (s : ℕ) (x h₁ h₂ : Bool) {a : ℕ} (ha : 1 ≤ a) (b : ℕ) : 0 ≤ secteur (Z8 β) x h₁ h₂ (2 * a) (2 * b) s := by
  obtain ⟨J, z, F⟩ := (reading_even β s).2 x h₁ h₂ b
  exact F.value_nonneg ha

/-- **The test on untwisted tori**, for the boxes `2T × 4T` and `4T × 4T`. The numbers `u₁`, `u₂` bound the two partition functions with one twist across a seam of the plane; the third twist (`z`) needs no
bound. The conclusion is the hypothesis of `CritereAvecTaux`, with `ρ = 1 + h`. -/
theorem untwisted_test (β : ℝ) (s : ℕ) {T : ℕ} (hT : 1 ≤ T) {u₁ u₂ ρ : ℝ} (hu₁ : 0 ≤ u₁) (hu₂ : 0 ≤ u₂) (hρ0 : 0 ≤ ρ) (hρ : ρ ≤ 5 / 4)
    (H₁ : Z8 β false true false (2 * T) (2 * (2 * T)) s ≤ u₁ * Z8 β false false false (2 * T) (2 * (2 * T)) s)
    (H₂ : Z8 β true false false (2 * T) (2 * (2 * T)) s ≤ u₂ * Z8 β false false false (2 * T) (2 * (2 * T)) s)
    (test : Z8 β false false false (2 * T) (2 * (2 * T)) s ^ 2 * (1 + (u₁ + u₂ + min u₁ u₂)) ^ 2 ≤ 2 * ρ * Z8 β false false false (2 * (2 * T)) (2 * (2 * T)) s) :
    (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * T) (2 * (2 * T)) s) ^ 2 ≤ 4 * ρ * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * (2 * T)) (2 * (2 * T)) s := by
  have pos := Z8_pos β
  -- signs read in the direction 0, then in the direction 1
  have a1 := add_nonneg (sector_nonneg β s true false true hT (2 * T)) (sector_nonneg β s true true true hT (2 * T))
  have a2 := sector_nonneg β s true true false hT (2 * T)
  have a3 := add_nonneg (sector_nonneg β s false false true hT (2 * T)) (sector_nonneg β s false true true hT (2 * T))
  have b1 := add_nonneg (sector_nonneg β s true false true (by omega : 1 ≤ 2 * T) T) (sector_nonneg β s true true true (by omega : 1 ≤ 2 * T) T)
  have b2 := sector_nonneg β s true true false (by omega : 1 ≤ 2 * T) T
  -- the odd states of the seam: doubling of the time
  have O : ∀ a, (Z8 β false false false (2 * a) (2 * (2 * T)) s - Z8 β false false true (2 * a) (2 * (2 * T)) s) / 2 =
      secteur (Z8 β) false false true (2 * a) (2 * (2 * T)) s + secteur (Z8 β) false true true (2 * a) (2 * (2 * T)) s := fun a => by
    unfold secteur
    simp only [Fintype.sum_bool, Haar3.Cube.sg, Bool.false_and, Bool.true_and, Bool.false_eq_true, ite_true, ite_false]
    ring
  have dbl : (Z8 β false false false (2 * (2 * T)) (2 * (2 * T)) s - Z8 β false false true (2 * (2 * T)) (2 * (2 * T)) s) / 2 ≤
      ((Z8 β false false false (2 * T) (2 * (2 * T)) s - Z8 β false false true (2 * T) (2 * (2 * T)) s) / 2) ^ 2 := by
    obtain ⟨J, z, F⟩ := (reading_even β s).2 false false true (2 * T)
    obtain ⟨J', w, G⟩ := (reading_even β s).2 false true true (2 * T)
    have U := (F.union G le_rfl).pow_le le_rfl hT (by omega : T ≤ 2 * T)
    rw [O, O]
    refine le_of_pow_le_pow_left₀ (n := T) (by omega) (sq_nonneg _) ?_
    rw [← pow_mul]
    exact U
  unfold secteur at a1 a2 a3 b1 b2
  simp only [Fintype.sum_bool, Haar3.Cube.sg, Bool.false_and, Bool.true_and, Bool.false_eq_true, ite_true, ite_false] at a1 a2 a3 b1 b2
  simp only [Z8_sym01 β _ _ _ (2 * (2 * T)) (2 * T)] at b1 b2
  simp only [Fintype.sum_bool]
  -- the weight of the two twists together is at most the smaller of the two bounds
  have m : (Z8 β true true false (2 * T) (2 * (2 * T)) s + Z8 β true true true (2 * T) (2 * (2 * T)) s) / 2 ≤ min u₁ u₂ * Z8 β false false false (2 * T) (2 * (2 * T)) s := by
    rcases le_total u₁ u₂ with h | h
    · rw [min_eq_left h]; linarith
    · rw [min_eq_right h]; linarith
  have f := last_step (PA := (Z8 β true true true (2 * T) (2 * (2 * T)) s + Z8 β true true false (2 * T) (2 * (2 * T)) s +
        (Z8 β true false true (2 * T) (2 * (2 * T)) s + Z8 β true false false (2 * T) (2 * (2 * T)) s) +
      (Z8 β false true true (2 * T) (2 * (2 * T)) s + Z8 β false true false (2 * T) (2 * (2 * T)) s +
        (Z8 β false false true (2 * T) (2 * (2 * T)) s + Z8 β false false false (2 * T) (2 * (2 * T)) s))) / 4)
    (PB := (Z8 β true true true (2 * (2 * T)) (2 * (2 * T)) s + Z8 β true true false (2 * (2 * T)) (2 * (2 * T)) s +
        (Z8 β true false true (2 * (2 * T)) (2 * (2 * T)) s + Z8 β true false false (2 * (2 * T)) (2 * (2 * T)) s) +
      (Z8 β false true true (2 * (2 * T)) (2 * (2 * T)) s + Z8 β false true false (2 * (2 * T)) (2 * (2 * T)) s +
        (Z8 β false false true (2 * (2 * T)) (2 * (2 * T)) s + Z8 β false false false (2 * (2 * T)) (2 * (2 * T)) s))) / 4)
    (O := (Z8 β false false false (2 * T) (2 * (2 * T)) s - Z8 β false false true (2 * T) (2 * (2 * T)) s) / 2)
    (pos false false false (2 * T) (2 * (2 * T)) s).le (by linarith) (by linarith [pos false false true (2 * T) (2 * (2 * T)) s])
    (by have := le_min hu₁ hu₂; linarith : 0 ≤ u₁ + u₂ + min u₁ u₂) hρ0 hρ test
    (by linarith [pos true true true (2 * T) (2 * (2 * T)) s, pos true true false (2 * T) (2 * (2 * T)) s, pos true false true (2 * T) (2 * (2 * T)) s, pos true false false (2 * T) (2 * (2 * T)) s,
      pos false true true (2 * T) (2 * (2 * T)) s, pos false true false (2 * T) (2 * (2 * T)) s, pos false false true (2 * T) (2 * (2 * T)) s, pos false false false (2 * T) (2 * (2 * T)) s])
    (by nlinarith)
    (by linarith [pos true true true (2 * (2 * T)) (2 * (2 * T)) s, pos true true false (2 * (2 * T)) (2 * (2 * T)) s, pos true false true (2 * (2 * T)) (2 * (2 * T)) s,
      pos true false false (2 * (2 * T)) (2 * (2 * T)) s, pos false true true (2 * (2 * T)) (2 * (2 * T)) s, pos false true false (2 * (2 * T)) (2 * (2 * T)) s])
  nlinarith

end TwoPhase
