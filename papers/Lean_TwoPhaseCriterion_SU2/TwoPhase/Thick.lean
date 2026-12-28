/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import TwoPhase.Reading

/-!
# An order parameter which reads several slices

In the text on high temperature the sign of a column reads several consecutive slices and the links between them. Inserted in `h` steps of the transfer operator it gives a kernel `D` with `|D| ≤ R = K^h`, odd
under the centre, and the correlation at half the period `4h` is `r = Tr (D R D R) / Tr K^(4h)`. The text shows that the partition function with the twist is at most `√(1 - r⁴)` times the ordinary one, with
Schatten norms and Hölder's inequality. Here the same bound is proved with the scalar product of kernels in `L²(μ ⊗ μ)` only: `p⁴ ≤ Z² (Z² - q²)`.

The reading of a function of the lattice field on a thick slab as such a kernel `D` is in `TwoPhase/ThickReading.lean`.
-/

noncomputable section

namespace TwoPhase

open MeasureTheory ChaineHaar OneBox Haar3 Haar3.Aire Haar3.Aire.Flux Haar3.Torsions Haar3.Cube
open MassGap.KernelPower (Bdd conv)

section Thick

variable {X : Type} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]

/-- The scalar product of two kernels. -/
def pr (μ : Measure X) (F G : X → X → ℝ) : ℝ := ∫ w : X × X, F w.1 w.2 * G w.1 w.2 ∂(μ.prod μ)

theorem pr_int {F G : X → X → ℝ} (hF : Bdd F) (hG : Bdd G) : Integrable (fun w : X × X => F w.1 w.2 * G w.1 w.2) (μ.prod μ) := by
  obtain ⟨C, hC⟩ := (bdd_prod hF hG).bdd
  exact MassGap.KernelPower.integrable_of_bdd (bdd_prod hF hG).meas fun w => hC w.1 w.2

omit [IsProbabilityMeasure μ] in
theorem pr_comm (F G : X → X → ℝ) : pr μ F G = pr μ G F := by unfold pr; simp only [mul_comm]

theorem pr_iter {F G : X → X → ℝ} (hF : Bdd F) (hG : Bdd G) : pr μ F G = ∫ x, ∫ y, F x y * G x y ∂μ ∂μ := integral_prod _ (pr_int hF hG)

/-- Transposition. -/
theorem pr_transpose (F G : X → X → ℝ) : pr μ (fun x y => F y x) (fun x y => G y x) = pr μ F G :=
  (Measure.measurePreserving_swap (μ := μ) (ν := μ)).integral_comp' (f := MeasurableEquiv.prodComm) fun w : X × X => F w.1 w.2 * G w.1 w.2

theorem pr_add {F G H : X → X → ℝ} (hF : Bdd F) (hG : Bdd G) (hH : Bdd H) (t : ℝ) : pr μ (fun x y => F x y + t * G x y) H = pr μ F H + t * pr μ G H := by
  unfold pr
  rw [← integral_const_mul, ← integral_add (pr_int hF hH) ((pr_int hG hH).const_mul t)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun w => ?_)
  change (F w.1 w.2 + t * G w.1 w.2) * H w.1 w.2 = _
  ring

/-- Cauchy–Schwarz. -/
theorem pr_cs {F G : X → X → ℝ} (hF : Bdd F) (hG : Bdd G) : pr μ F G ^ 2 ≤ pr μ F F * pr μ G G := by
  have sq : ∀ {H : X → X → ℝ}, Bdd H → Integrable (fun w : X × X => H w.1 w.2 ^ 2) (μ.prod μ) := fun hH => by simpa only [pow_two] using pr_int hH hH
  have := MassGap.KernelPower.sq_integral_mul_le (ν := μ.prod μ) (sq hF) (sq hG) (pr_int hF hG)
  simpa only [pow_two, pr] using this

omit [IsProbabilityMeasure μ] in
theorem pr_self_nonneg (F : X → X → ℝ) : 0 ≤ pr μ F F := integral_nonneg fun _ => mul_self_nonneg _

/-- `⟨A B, C⟩ = ⟨A, C Bᵀ⟩`. -/
theorem pr_right {A B C : X → X → ℝ} (hA : Bdd A) (hB : Bdd B) (hC : Bdd C) : pr μ (conv μ A B) C = pr μ A (conv μ C fun x y => B y x) := by
  rw [pr_iter (hA.conv hB) hC, pr_iter hA (hC.conv (bdd_transp hB))]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  obtain ⟨a, ha⟩ := hA.bdd
  obtain ⟨b, hb⟩ := hB.bdd
  obtain ⟨c, hc⟩ := hC.bdd
  have m : Measurable (Function.uncurry fun z y => A x y * B y z * C x z) := (((hA.row x).comp measurable_snd).mul (hB.meas.comp measurable_swap)).mul ((hC.row x).comp measurable_fst)
  have e := MassGap.KernelPower.swap_bdd (μ := μ) m (C := a * b * c) fun z y => by
    rw [abs_mul, abs_mul]
    exact mul_le_mul (mul_le_mul (ha _ _) (hb _ _) (abs_nonneg _) ((abs_nonneg _).trans (ha x y))) (hc _ _) (abs_nonneg _) (mul_nonneg ((abs_nonneg _).trans (ha x y)) ((abs_nonneg _).trans (hb y z)))
  change ∫ z, (∫ y, A x y * B y z ∂μ) * C x z ∂μ = ∫ y, A x y * ∫ z, C x z * B y z ∂μ ∂μ
  simp only [← integral_mul_const, ← integral_const_mul]
  rw [e]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
  change A x y * B y z * C x z = A x y * (C x z * B y z)
  ring

omit [IsProbabilityMeasure μ] in
theorem conv_transpose (A B : X → X → ℝ) : (fun x y => conv μ A B y x) = conv μ (fun x y => B y x) (fun x y => A y x) := by
  funext x y
  change ∫ z, A y z * B z x ∂μ = ∫ z, B z x * A y z ∂μ
  simp only [mul_comm]

/-- `⟨A B, C⟩ = ⟨B, Aᵀ C⟩`. -/
theorem pr_left {A B C : X → X → ℝ} (hA : Bdd A) (hB : Bdd B) (hC : Bdd C) : pr μ (conv μ A B) C = pr μ B (conv μ (fun x y => A y x) C) := by
  rw [← pr_transpose, conv_transpose, pr_right (bdd_transp hB) (bdd_transp hA) (bdd_transp hC), ← pr_transpose B, conv_transpose]

variable {σ : X → X}

theorem flip_bdd (hσ : Measurable σ) {F : X → X → ℝ} (hF : Bdd F) : Bdd fun x y => F (σ x) y := by
  obtain ⟨C, hC⟩ := hF.bdd
  exact ⟨hF.meas.comp ((hσ.comp measurable_fst).prodMk measurable_snd), C, fun x y => hC _ _⟩

theorem pr_flip (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x) (F G : X → X → ℝ) : pr μ (fun x y => F (σ x) y) (fun x y => G (σ x) y) = pr μ F G := by
  let e : X ≃ᵐ X := ⟨⟨σ, σ, hσσ, hσσ⟩, hσ.measurable, hσ.measurable⟩
  have he : MeasurePreserving (e.prodCongr (MeasurableEquiv.refl X)) (μ.prod μ) (μ.prod μ) := (show MeasurePreserving e μ μ from hσ).prod (MeasurePreserving.id μ)
  exact he.integral_comp' fun w : X × X => F w.1 w.2 * G w.1 w.2

theorem pr_flip_left (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x) (F G : X → X → ℝ) : pr μ (fun x y => F (σ x) y) G = pr μ F (fun x y => G (σ x) y) := by
  have := pr_flip hσ hσσ (μ := μ) F fun x y => G (σ x) y
  simpa only [hσσ] using this

/-- Two pairs of numbers: the Cauchy–Schwarz inequality on the two eigenspaces of the flip. `c, d` are the products of `S` with `E` and with its flip, and so on. -/
theorem two_eigenspaces (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x) {S E : X → X → ℝ} (hS : Bdd S) (hE : Bdd E) :
    (pr μ S E ^ 2 - pr μ S (fun x y => E (σ x) y) ^ 2) ^ 2 ≤ (pr μ S S ^ 2 - pr μ S (fun x y => S (σ x) y) ^ 2) * pr μ E E ^ 2 := by
  have fS := flip_bdd hσ.measurable hS
  have fE := flip_bdd hσ.measurable hE
  have comb : ∀ {F : X → X → ℝ}, Bdd F → ∀ t : ℝ, Bdd fun x y => F x y + t * F (σ x) y := fun {F} hF t => by
    have h2 := flip_bdd hσ.measurable hF
    obtain ⟨C, hC⟩ := h2.bdd
    exact hF.add ⟨h2.meas.const_mul t, |t| * C, fun x y => by rw [abs_mul]; exact mul_le_mul_of_nonneg_left (hC x y) (abs_nonneg t)⟩
  -- the product of two combinations with the same sign
  have ex : ∀ {F G : X → X → ℝ}, Bdd F → Bdd G → ∀ t : ℝ, t * t = 1 → pr μ (fun x y => F x y + t * F (σ x) y) (fun x y => G x y + t * G (σ x) y) = 2 * (pr μ F G + t * pr μ F fun x y => G (σ x) y) :=
    fun {F G} hF hG t ht => by
      have fF := flip_bdd hσ.measurable hF
      have fG := flip_bdd hσ.measurable hG
      rw [pr_add hF fF (comb hG t), pr_comm F, pr_comm (fun x y => F (σ x) y), pr_add hG fG hF, pr_add hG fG fF, pr_flip hσ hσσ, pr_comm G F, pr_comm (fun x y => G (σ x) y) F,
        ← pr_flip_left hσ hσσ G F, pr_comm (fun x y => G (σ x) y) F]
      linear_combination (pr μ F G) * ht
  have cs := fun t => pr_cs (μ := μ) (comb hS t) (comb hE t)
  have c1 := cs 1
  have c2 := cs (-1)
  rw [ex hS hE 1 (by norm_num), ex hS hS 1 (by norm_num), ex hE hE 1 (by norm_num)] at c1
  rw [ex hS hE (-1) (by norm_num), ex hS hS (-1) (by norm_num), ex hE hE (-1) (by norm_num)] at c2
  obtain ⟨c, hc⟩ : ∃ c, c = pr μ S E := ⟨_, rfl⟩
  obtain ⟨d, hd⟩ : ∃ d, d = pr μ S fun x y => E (σ x) y := ⟨_, rfl⟩
  obtain ⟨Z, hZ⟩ : ∃ Z, Z = pr μ S S := ⟨_, rfl⟩
  obtain ⟨q, hq⟩ : ∃ q, q = pr μ S fun x y => S (σ x) y := ⟨_, rfl⟩
  obtain ⟨e, he⟩ : ∃ e, e = pr μ E E := ⟨_, rfl⟩
  obtain ⟨f, hf⟩ : ∃ f, f = pr μ E fun x y => E (σ x) y := ⟨_, rfl⟩
  have q2 : q ^ 2 ≤ Z ^ 2 := by
    have := pr_cs (μ := μ) hS fS
    rw [pr_flip hσ hσσ, ← hq, ← hZ] at this
    rwa [pow_two Z]
  rw [← hc, ← hd, ← hZ, ← hq, ← he, ← hf] at c1 c2
  rw [← hc, ← hd, ← hZ, ← hq, ← he]
  have g1 : (c + d) ^ 2 ≤ (Z + q) * (e + f) := by nlinarith
  have g2 : (c - d) ^ 2 ≤ (Z - q) * (e - f) := by nlinarith
  calc (c ^ 2 - d ^ 2) ^ 2 = (c + d) ^ 2 * (c - d) ^ 2 := by ring
    _ ≤ (Z + q) * (e + f) * ((Z - q) * (e - f)) := mul_le_mul g1 g2 (sq_nonneg _) ((sq_nonneg _).trans g1)
    _ = (Z ^ 2 - q ^ 2) * (e ^ 2 - f ^ 2) := by ring
    _ ≤ (Z ^ 2 - q ^ 2) * e ^ 2 := mul_le_mul_of_nonneg_left (by linarith [sq_nonneg f]) (by linarith)

/-- The pointwise inequality for the trace of the square of an odd kernel. -/
theorem pointwise_four {α β R a₁ a₂ b₁ b₂ : ℝ} (hR : 0 ≤ R) (h : R ^ 2 = α ^ 2 + β ^ 2) : α * (a₁ * b₁ - a₂ * b₂) + β * (a₁ * a₂ + b₁ * b₂) ≤ R / 2 * (a₁ ^ 2 + a₂ ^ 2 + b₁ ^ 2 + b₂ ^ 2) := by
  rcases hR.eq_or_lt with h0 | h0
  · rw [← h0] at h
    have hα : α = 0 := by nlinarith [sq_nonneg α, sq_nonneg β]
    have hβ : β = 0 := by nlinarith [sq_nonneg α, sq_nonneg β]
    rw [← h0, hα, hβ]
    simp
  · refine le_of_mul_le_mul_left ?_ (by linarith : 0 < 2 * R)
    nlinarith [sq_nonneg (R * a₁ - (α * b₁ + β * a₂)), sq_nonneg (R * b₂ - (β * b₁ - α * a₂))]

/-- For a kernel `A` which is odd under the flip of both arguments: `(Tr A²)² + ⟨A, σA⟩² ≤ ‖A‖⁴`. -/
theorem odd_square (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x) {A : X → X → ℝ} (hA : Bdd A) (Aσ : ∀ x y, A (σ x) (σ y) = -A x y) :
    pr μ A (fun x y => A y x) ^ 2 + pr μ A (fun x y => A (σ x) y) ^ 2 ≤ pr μ A A ^ 2 := by
  have tA := bdd_transp hA
  have fA := flip_bdd hσ.measurable hA
  have ftA := flip_bdd hσ.measurable tA
  -- `A(σ y, x)`, the transpose of the flip
  have tfA := bdd_transp fA
  have i1 := pr_int (μ := μ) hA tA
  have i2 := pr_int (μ := μ) fA tfA
  have i3 := pr_int (μ := μ) hA fA
  have i4 := pr_int (μ := μ) tA tfA
  have n1 := pr_int (μ := μ) hA hA
  have n2 := pr_int (μ := μ) fA fA
  have n3 := pr_int (μ := μ) tA tA
  have n4 := pr_int (μ := μ) tfA tfA
  obtain ⟨p, hp⟩ : ∃ p, p = pr μ A fun x y => A y x := ⟨_, rfl⟩
  obtain ⟨w, hw⟩ : ∃ w, w = pr μ A fun x y => A (σ x) y := ⟨_, rfl⟩
  obtain ⟨H, hH⟩ : ∃ H, H = pr μ A A := ⟨_, rfl⟩
  have e2 : pr μ (fun x y => A (σ x) y) (fun x y => A (σ y) x) = -p := by
    -- flip the first argument of both
    rw [pr_flip_left hσ hσσ]
    simp only [Aσ]
    rw [hp]
    unfold pr
    rw [← integral_neg]
    refine integral_congr_ae (Filter.Eventually.of_forall fun v => ?_)
    change A v.1 v.2 * -A v.2 v.1 = -(A v.1 v.2 * A v.2 v.1)
    ring
  have e4 : pr μ (fun x y => A y x) (fun x y => A (σ y) x) = w := by rw [hw]; exact pr_transpose A fun x y => A (σ x) y
  have m2 : pr μ (fun x y => A (σ x) y) (fun x y => A (σ x) y) = H := by rw [hH]; exact pr_flip hσ hσσ A A
  have m3 : pr μ (fun x y => A y x) (fun x y => A y x) = H := by rw [hH]; exact pr_transpose A A
  have m4 : pr μ (fun x y => A (σ y) x) (fun x y => A (σ y) x) = H := by rw [← m2]; exact pr_transpose (fun x y => A (σ x) y) fun x y => A (σ x) y
  rw [← hp, ← hw, ← hH]
  obtain ⟨R, hR⟩ : ∃ R, R = Real.sqrt (p ^ 2 + w ^ 2) := ⟨_, rfl⟩
  have R0 : 0 ≤ R := hR ▸ Real.sqrt_nonneg _
  have R2 : R ^ 2 = p ^ 2 + w ^ 2 := by rw [hR]; exact Real.sq_sqrt (by positivity)
  have j1 : Integrable (fun v : X × X => A v.1 v.2 * A v.2 v.1 - A (σ v.1) v.2 * A (σ v.2) v.1) (μ.prod μ) := i1.sub i2
  have j2 : Integrable (fun v : X × X => A v.1 v.2 * A (σ v.1) v.2 + A v.2 v.1 * A (σ v.2) v.1) (μ.prod μ) := i3.add i4
  have j3 : Integrable (fun v : X × X => A v.1 v.2 * A v.1 v.2 + A (σ v.1) v.2 * A (σ v.1) v.2) (μ.prod μ) := n1.add n2
  have j4 : Integrable (fun v : X × X => A v.2 v.1 * A v.2 v.1 + A (σ v.2) v.1 * A (σ v.2) v.1) (μ.prod μ) := n3.add n4
  have key : ∫ v : X × X, (p * (A v.1 v.2 * A v.2 v.1 - A (σ v.1) v.2 * A (σ v.2) v.1) + w * (A v.1 v.2 * A (σ v.1) v.2 + A v.2 v.1 * A (σ v.2) v.1)) ∂(μ.prod μ) ≤
      ∫ v : X × X, (R / 2 * (A v.1 v.2 * A v.1 v.2 + A (σ v.1) v.2 * A (σ v.1) v.2) + R / 2 * (A v.2 v.1 * A v.2 v.1 + A (σ v.2) v.1 * A (σ v.2) v.1)) ∂(μ.prod μ) := by
    refine integral_mono ((j1.const_mul p).add (j2.const_mul w)) ((j3.const_mul _).add (j4.const_mul _)) fun v => ?_
    have := pointwise_four (a₁ := A v.1 v.2) (a₂ := A (σ v.1) v.2) (b₁ := A v.2 v.1) (b₂ := A (σ v.2) v.1) R0 R2
    calc _ ≤ _ := this
      _ = _ := by ring
  have l1 : ∫ v : X × X, (p * (A v.1 v.2 * A v.2 v.1 - A (σ v.1) v.2 * A (σ v.2) v.1) + w * (A v.1 v.2 * A (σ v.1) v.2 + A v.2 v.1 * A (σ v.2) v.1)) ∂(μ.prod μ) = p * (p - -p) + w * (w + w) := by
    rw [integral_add (j1.const_mul p) (j2.const_mul w), integral_const_mul, integral_const_mul, integral_sub i1 i2, integral_add i3 i4]
    change p * (pr μ A (fun x y => A y x) - pr μ (fun x y => A (σ x) y) (fun x y => A (σ y) x)) + w * (pr μ A (fun x y => A (σ x) y) + pr μ (fun x y => A y x) (fun x y => A (σ y) x)) = _
    rw [e2, e4, ← hp, ← hw]
  have l2 : ∫ v : X × X, (R / 2 * (A v.1 v.2 * A v.1 v.2 + A (σ v.1) v.2 * A (σ v.1) v.2) + R / 2 * (A v.2 v.1 * A v.2 v.1 + A (σ v.2) v.1 * A (σ v.2) v.1)) ∂(μ.prod μ) = R / 2 * (H + H) + R / 2 * (H + H) := by
    rw [integral_add (j3.const_mul _) (j4.const_mul _), integral_const_mul, integral_const_mul, integral_add n1 n2, integral_add n3 n4]
    change R / 2 * (pr μ A A + pr μ (fun x y => A (σ x) y) (fun x y => A (σ x) y)) + R / 2 * (pr μ (fun x y => A y x) (fun x y => A y x) + pr μ (fun x y => A (σ y) x) (fun x y => A (σ y) x)) = _
    rw [m2, m3, m4, ← hH]
  rw [l1, l2] at key
  have H0 : 0 ≤ H := hH ▸ pr_self_nonneg A
  rcases R0.eq_or_lt with h0 | h0
  · rw [← R2, ← h0]
    nlinarith [sq_nonneg H]
  · have : R ≤ H := by
      refine le_of_mul_le_mul_left ?_ h0
      nlinarith
    rw [← R2]
    exact pow_le_pow_left₀ R0 this 2

/-- **Order and twist, thick observables.** `R ≥ 0` is a symmetric kernel which commutes with the flip `σ`, and `D` is a kernel with `|D| ≤ R` which is odd under `σ`. With `S = R²`, `Z = Tr S²`, `q = Tr σ S²`
and `p = Tr (D R D R)`: `p⁴ ≤ Z² (Z² - q²)`. -/
theorem thick_order (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x) {R D : X → X → ℝ} (hR : Bdd R) (hD : Bdd D) (Rsym : ∀ x y, R x y = R y x) (hDR : ∀ x y, |D x y| ≤ R x y)
    (Rσ : ∀ x y, R (σ x) (σ y) = R x y) (Dσ : ∀ x y, D (σ x) (σ y) = -D x y) :
    pr μ (conv μ D R) (fun x y => conv μ D R y x) ^ 4 ≤ pr μ (conv μ R R) (conv μ R R) ^ 2 * (pr μ (conv μ R R) (conv μ R R) ^ 2 - pr μ (conv μ R R) (fun x y => conv μ R R (σ x) y) ^ 2) := by
  let e : X ≃ᵐ X := ⟨⟨σ, σ, hσσ, hσσ⟩, hσ.measurable, hσ.measurable⟩
  have hsub : ∀ u : X → ℝ, ∫ y, u (σ y) ∂μ = ∫ y, u y ∂μ := fun u => MeasurePreserving.integral_comp' (f := e) hσ u
  have hA := hD.conv (μ := μ) hR
  have hS := hR.conv (μ := μ) hR
  have tD := bdd_transp hD
  have fD := flip_bdd hσ.measurable hD
  have hE := tD.conv (μ := μ) hD
  have tR : (fun x y => R y x) = R := by funext x y; exact Rsym y x
  -- `A = D R` is odd
  have Aσ : ∀ x y, conv μ D R (σ x) (σ y) = -conv μ D R x y := fun x y => by
    change ∫ z, D (σ x) z * R z (σ y) ∂μ = -∫ z, D x z * R z y ∂μ
    rw [← hsub, ← integral_neg]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
    change D (σ x) (σ z) * R (σ z) (σ y) = -(D x z * R z y)
    rw [Dσ, Rσ]
    ring
  have h1 := odd_square hσ hσσ hA Aσ
  -- the norm of `A`, and its product with its flip
  have a1 : pr μ (conv μ D R) (conv μ D R) = pr μ (conv μ R R) (conv μ (fun x y => D y x) D) := by
    rw [pr_right hD hR hA, tR, ← MassGap.KernelPower.conv_assoc hD hR hR, pr_comm, pr_left hD hS hD]
  have a2 : pr μ (conv μ D R) (fun x y => conv μ D R (σ x) y) = -pr μ (conv μ R R) (fun x y => conv μ (fun x y => D y x) D (σ x) y) := by
    have e1 : (fun x y => conv μ D R (σ x) y) = conv μ (fun x y => D (σ x) y) R := rfl
    rw [pr_comm, e1, pr_right fD hR hA, tR, ← MassGap.KernelPower.conv_assoc hD hR hR, pr_comm, pr_left hD hS fD]
    unfold pr
    rw [← integral_neg]
    refine integral_congr_ae (Filter.Eventually.of_forall fun v => ?_)
    have e2 : conv μ (fun x y => D y x) (fun x y => D (σ x) y) v.1 v.2 = -conv μ (fun x y => D y x) D (σ v.1) v.2 := by
      change ∫ z, D z v.1 * D (σ z) v.2 ∂μ = -∫ z, D z (σ v.1) * D z v.2 ∂μ
      rw [← hsub fun z => D z (σ v.1) * D z v.2, ← integral_neg]
      refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
      change D z v.1 * D (σ z) v.2 = -(D (σ z) (σ v.1) * D (σ z) v.2)
      rw [Dσ]
      ring
    change conv μ R R v.1 v.2 * conv μ (fun x y => D y x) (fun x y => D (σ x) y) v.1 v.2 = -(conv μ R R v.1 v.2 * conv μ (fun x y => D y x) D (σ v.1) v.2)
    rw [e2]
    ring
  rw [a1, a2, neg_sq] at h1
  have h2 := two_eigenspaces hσ hσσ hS hE
  -- `|Dᵀ D| ≤ R²`
  have h3 : pr μ (conv μ (fun x y => D y x) D) (conv μ (fun x y => D y x) D) ≤ pr μ (conv μ R R) (conv μ R R) := by
    have dom : ∀ x y, |conv μ (fun x y => D y x) D x y| ≤ conv μ R R x y := fun x y => by
      obtain ⟨r, hr⟩ := hR.bdd
      obtain ⟨d, hd⟩ := hD.bdd
      refine (abs_integral_le_integral_abs).trans ?_
      refine integral_mono (MassGap.KernelPower.integrable_of_bdd ((hD.col x).mul (hD.col y)).abs (C := d * d) fun z => ?_) (MassGap.KernelPower.integrable_of_bdd ((hR.row x).mul (hR.col y)) (C := r * r) fun z => ?_) fun z => ?_
      · rw [abs_abs]
        change |D z x * D z y| ≤ _
        rw [abs_mul]
        exact mul_le_mul (hd _ _) (hd _ _) (abs_nonneg _) ((abs_nonneg _).trans (hd z x))
      · rw [abs_mul]
        exact mul_le_mul (hr _ _) (hr _ _) (abs_nonneg _) ((abs_nonneg _).trans (hr x z))
      · change |D z x * D z y| ≤ R x z * R z y
        rw [abs_mul, Rsym x z]
        exact mul_le_mul (hDR _ _) (hDR _ _) (abs_nonneg _) ((abs_nonneg _).trans (hDR z x))
    refine integral_mono (pr_int hE hE) (pr_int hS hS) fun v => ?_
    change conv μ (fun x y => D y x) D v.1 v.2 * conv μ (fun x y => D y x) D v.1 v.2 ≤ conv μ R R v.1 v.2 * conv μ R R v.1 v.2
    rw [← abs_mul_abs_self]
    exact mul_self_le_mul_self (abs_nonneg _) (dom _ _)
  obtain ⟨p, hp⟩ : ∃ p, p = pr μ (conv μ D R) (fun x y => conv μ D R y x) := ⟨_, rfl⟩
  obtain ⟨Z, hZ⟩ : ∃ Z, Z = pr μ (conv μ R R) (conv μ R R) := ⟨_, rfl⟩
  obtain ⟨q, hq⟩ : ∃ q, q = pr μ (conv μ R R) (fun x y => conv μ R R (σ x) y) := ⟨_, rfl⟩
  have q2 : 0 ≤ Z ^ 2 - q ^ 2 := by
    have := pr_cs (μ := μ) hS (flip_bdd hσ.measurable hS)
    rw [pr_flip hσ hσσ, ← hq, ← hZ] at this
    nlinarith
  rw [← hp] at h1 ⊢
  rw [← hZ, ← hq] at h2 ⊢
  rw [← hZ] at h3
  have h4 := pr_self_nonneg (μ := μ) (conv μ (fun x y => D y x) D)
  calc p ^ 4 = (p ^ 2) ^ 2 := by ring
    _ ≤ (pr μ (conv μ R R) (conv μ (fun x y => D y x) D) ^ 2 - pr μ (conv μ R R) (fun x y => conv μ (fun x y => D y x) D (σ x) y) ^ 2) ^ 2 := pow_le_pow_left₀ (sq_nonneg p) (by linarith) 2
    _ ≤ (Z ^ 2 - q ^ 2) * pr μ (conv μ (fun x y => D y x) D) (conv μ (fun x y => D y x) D) ^ 2 := h2
    _ ≤ (Z ^ 2 - q ^ 2) * Z ^ 2 := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ h4 h3 2) q2
    _ = Z ^ 2 * (Z ^ 2 - q ^ 2) := by ring

omit [IsProbabilityMeasure μ] in
/-- The iterates of a kernel commute with the flip. -/
theorem iter_flip (hσ : MeasurePreserving σ μ μ) (hσσ : ∀ x, σ (σ x) = x) {K : X → X → ℝ} (hKσ : ∀ x y, K (σ x) (σ y) = K x y) (i : ℕ) (x y : X) :
    MassGap.KernelPower.iter μ K i (σ x) (σ y) = MassGap.KernelPower.iter μ K i x y := by
  let e : X ≃ᵐ X := ⟨⟨σ, σ, hσσ, hσσ⟩, hσ.measurable, hσ.measurable⟩
  induction i generalizing x with
  | zero => exact hKσ x y
  | succ i ih =>
    change ∫ z, K (σ x) z * MassGap.KernelPower.iter μ K i z (σ y) ∂μ = ∫ z, K x z * MassGap.KernelPower.iter μ K i z y ∂μ
    rw [← MeasurePreserving.integral_comp' (f := e) hσ fun z => K (σ x) z * MassGap.KernelPower.iter μ K i z (σ y)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
    change K (σ x) (σ z) * MassGap.KernelPower.iter μ K i (σ z) (σ y) = _
    rw [hKσ, ih]

end Thick

/-! ## On the lattice -/

/-- An odd observable inserted in `h` steps of the transfer operator of the slices `s × n`: a bounded kernel, at most the kernel of the `h` steps in absolute value, and odd when both slices are flipped. For
example the integral of the weights of `h` steps, over the inner slices and all the links between slices, against a function of these fields which is bounded by 1 and odd under the centre. -/
structure OddInsertion (β : ℝ) (s n h : ℕ) (D : (Lien2 s n → HH1) → (Lien2 s n → HH1) → ℝ) : Prop where
  bdd : Bdd D
  dom : ∀ x y, |D x y| ≤ MassGap.KernelPower.iter (mesTranche2 s n) (noyau2 β s n) (h - 1) x y
  odd : ∀ x y, D (Haar3.Aire.flip s n x) (Haar3.Aire.flip s n y) = -D x y

/-- `Tr (D R D R)`, `R` the kernel of `h` steps: the partition function of the period `4 h` with two insertions at half a period. -/
def twoInsertions (β : ℝ) (s n h : ℕ) (D : (Lien2 s n → HH1) → (Lien2 s n → HH1) → ℝ) : ℝ :=
  pr (mesTranche2 s n) (conv (mesTranche2 s n) D (MassGap.KernelPower.iter (mesTranche2 s n) (noyau2 β s n) (h - 1)))
    fun x y => conv (mesTranche2 s n) D (MassGap.KernelPower.iter (mesTranche2 s n) (noyau2 β s n) (h - 1)) y x

/-- **A correlation at half a period bounds the twist**, thick observables: `√(1 - r⁴)` in place of `√(1 - r²)`. -/
theorem thick_twist_le (β : ℝ) (s n : ℕ) {h : ℕ} (hh : 1 ≤ h) {D : (Lien2 s n → HH1) → (Lien2 s n → HH1) → ℝ} (hD : OddInsertion β s n h D) {r : ℝ}
    (hr : r * Z8 β false false false s n (4 * h) = twoInsertions β s n h D) : Z8 β false true false s n (4 * h) ≤ Real.sqrt (1 - r ^ 4) * Z8 β false false false s n (4 * h) := by
  have hk := bdd_of_borne (noyau2_borne β s n)
  have t := thick_order (μ := mesTranche2 s n) (flip_preserve s n) (flip_flip s n) (hk.iter (h - 1)) hD.bdd (MassGap.CyclicKernel.iter_symm hk (noyau2_symm β s n) (h - 1)) hD.dom
    (iter_flip (flip_preserve s n) (flip_flip s n) (noyau2_flip_flip β s n) (h - 1)) hD.odd
  obtain ⟨S, hS⟩ : ∃ S, S = MassGap.KernelPower.iter (mesTranche2 s n) (noyau2 β s n) (2 * h - 1) := ⟨_, rfl⟩
  have eS : conv (mesTranche2 s n) (MassGap.KernelPower.iter (mesTranche2 s n) (noyau2 β s n) (h - 1)) (MassGap.KernelPower.iter (mesTranche2 s n) (noyau2 β s n) (h - 1)) = S := by
    rw [hS, show 2 * h - 1 = (h - 1) + (h - 1) + 1 by omega, MassGap.KernelPower.iter_add hk]
  have bS : Bdd S := hS ▸ hk.iter _
  have sS : ∀ x y, S x y = S y x := hS ▸ MassGap.CyclicKernel.iter_symm hk (noyau2_symm β s n) (2 * h - 1)
  have e1 : pr (mesTranche2 s n) S S = Z8 β false false false s n (4 * h) := by
    rw [Z8_sans, Z3_cyc, show 4 * h = 2 * (2 * h) by ring, cyc_hs (noyau2_borne β s n) (noyau2_symm β s n) (by omega : 1 ≤ 2 * h), ← hS, pr_iter bS bS]
    unfold MassGap.KernelPower.hs
    simp only [pow_two]
  have e2 : pr (mesTranche2 s n) S (fun x y => S (Haar3.Aire.flip s n x) y) = Z8 β false true false s n (4 * h) := by
    have l := lecture8 β false true false s n (4 * h - 1)
    rw [show 4 * h - 1 + 1 = 4 * h by omega] at l
    rw [l, pr_iter bS (flip_bdd (flip_preserve s n).measurable bS)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
    change _ = Noyau.iter (mesTranche2 s n) (noyau2 β s n) (4 * h - 1) (Haar3.Aire.flip s n x) x
    rw [iter_eq_kernelPower, show 4 * h - 1 = (2 * h - 1) + (2 * h - 1) + 1 by omega, MassGap.KernelPower.iter_add hk, ← hS]
    refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
    change S x y * S (Haar3.Aire.flip s n x) y = S (Haar3.Aire.flip s n x) y * S y x
    rw [sS y x, mul_comm]
  rw [eS, e1, e2] at t
  change twoInsertions β s n h D ^ 4 ≤ _ at t
  rw [← hr] at t
  obtain ⟨N, hN⟩ : ∃ N, N = Z8 β false false false s n (4 * h) := ⟨_, rfl⟩
  obtain ⟨q, hq⟩ : ∃ q, q = Z8 β false true false s n (4 * h) := ⟨_, rfl⟩
  have N0 : 0 < N := hN ▸ Z8_pos β _ _ _ _ _ _
  have q0 : 0 < q := hq ▸ Z8_pos β _ _ _ _ _ _
  rw [← hN, ← hq] at t ⊢
  have t' : r ^ 4 * N ^ 2 ≤ N ^ 2 - q ^ 2 := by
    refine le_of_mul_le_mul_left ?_ (pow_pos N0 2)
    calc N ^ 2 * (r ^ 4 * N ^ 2) = (r * N) ^ 4 := by ring
      _ ≤ _ := t
  have r1 : 0 ≤ 1 - r ^ 4 := by
    by_contra hc
    push Not at hc
    nlinarith [mul_pos_of_neg_of_neg hc (neg_neg_of_pos (pow_pos N0 2)), sq_nonneg q]
  refine le_of_pow_le_pow_left₀ two_ne_zero (mul_nonneg (Real.sqrt_nonneg _) N0.le) ?_
  rw [mul_pow, Real.sq_sqrt r1]
  nlinarith

/-- **From thick order parameters to the hypothesis of the criterion**, on the boxes `s × 4h × 8h` and `s × 8h × 8h`: the form of the text on high temperature, with `u_i = √(1 - r_i⁴)`. -/
theorem criterion_from_thick_order (β : ℝ) (s : ℕ) {h : ℕ} (hh : 1 ≤ h) {D₁ : (Lien2 s (8 * h) → HH1) → (Lien2 s (8 * h) → HH1) → ℝ} {D₂ : (Lien2 s (4 * h) → HH1) → (Lien2 s (4 * h) → HH1) → ℝ}
    (h₁ : OddInsertion β s (8 * h) h D₁) (h₂ : OddInsertion β s (4 * h) (2 * h) D₂) {r₁ r₂ ρ : ℝ} (hρ0 : 0 ≤ ρ) (hρ : ρ ≤ 5 / 4)
    (hr₁ : r₁ * Z8 β false false false s (8 * h) (4 * h) = twoInsertions β s (8 * h) h D₁) (hr₂ : r₂ * Z8 β false false false s (4 * h) (8 * h) = twoInsertions β s (4 * h) (2 * h) D₂)
    (test : Z8 β false false false s (4 * h) (8 * h) ^ 2 * (1 + (Real.sqrt (1 - r₁ ^ 4) + Real.sqrt (1 - r₂ ^ 4) + min (Real.sqrt (1 - r₁ ^ 4)) (Real.sqrt (1 - r₂ ^ 4)))) ^ 2 ≤
      2 * ρ * Z8 β false false false s (8 * h) (8 * h)) :
    (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (4 * h) (2 * (4 * h)) s) ^ 2 ≤ 4 * ρ * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * (4 * h)) (2 * (4 * h)) s := by
  have t₁ := thick_twist_le β s (8 * h) hh h₁ hr₁
  have t₂ := thick_twist_le β s (4 * h) (by omega : 1 ≤ 2 * h) h₂ (by rw [show 4 * (2 * h) = 8 * h by ring]; exact hr₂)
  rw [show 4 * (2 * h) = 8 * h by ring] at t₂
  have turn : ∀ x y z a b, Z8 β x y z s a b = Z8 β y z x a b s := fun x y z a b => by rw [Z8_sym01, Z8_sym12]
  rw [Z8_sym12 β false true false, Z8_sym12 β false false false, turn, turn] at t₁
  rw [turn, turn] at t₂
  rw [turn, turn] at test
  rw [show 4 * h = 2 * (2 * h) by ring, show 8 * h = 2 * (2 * (2 * h)) by ring] at *
  exact untwisted_test β s (T := 2 * h) (by omega) (Real.sqrt_nonneg _) (Real.sqrt_nonneg _) hρ0 hρ t₁ t₂ test

end TwoPhase

#print axioms TwoPhase.thick_order
#print axioms TwoPhase.criterion_from_thick_order
