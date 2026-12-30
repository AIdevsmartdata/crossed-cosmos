import Mathlib

/-!
The four readings are marked independently. The expansion keeps the six
pairs distinct. The empty moment disappears by probability normalization.
Reflection positivity is treated separately from cancellation.
-/

set_option autoImplicit false
noncomputable section
namespace Disk
open MeasureTheory
open scoped BigOperators

abbrev Tile := Fin 4
abbrev Mark := Finset Tile

def parity (E : Mark) : Bool := decide (E.card % 2 = 1)

def prodOn {U : Type*} (g : Tile → U → ℝ) (E : Mark) (u : U) : ℝ :=
  ∏ i ∈ E, g i u

variable {U : Type*} [MeasurableSpace U]

def moment (μ : Measure U) (g : Tile → U → ℝ) (E : Mark) : ℝ :=
  ∫ u, prodOn g E u ∂μ

def fourth (μ : Measure U) (g : Tile → U → ℝ) : ℝ :=
  ∫ u, ∏ i : Tile, (g i u - 1) ∂μ

def Insertion (μ : Measure U) (W F : Tile → U → ℝ) (L η : ℝ) : Prop :=
  (∀ i u, 0 ≤ F i u ∧ F i u ≤ L) ∧
  (∫ u, ∏ i : Tile, (W i u * F i u - 1) ∂μ) ∈ Set.Icc (0 : ℝ) η

def sign (E : Mark) : ℝ := (-1 : ℝ) ^ (4 - E.card)

lemma expand_point (a : Tile → ℝ) :
    (∏ i : Tile, (a i - 1)) =
      ∑ E : Mark, sign E * ∏ i ∈ E, a i := by
  simp only [sub_eq_add_neg, Finset.prod_add, Finset.powerset_univ]
  refine Finset.sum_congr rfl fun E _ => ?_
  rw [Finset.prod_const, Finset.card_sdiff_of_subset (Finset.subset_univ E),
    Finset.card_univ, Fintype.card_fin, mul_comm]
  rfl

lemma sign_zero : ∑ E : Mark, sign E = 0 := by
  simpa using (expand_point fun _ => 1).symm

lemma expand (μ : Measure U) (g : Tile → U → ℝ)
    (hi : ∀ E, Integrable (prodOn g E) μ) :
    fourth μ g = ∑ E : Mark, sign E * moment μ g E := by
  unfold fourth
  have he (u : U) : (∏ i : Tile, (g i u - 1)) =
      ∑ E : Mark, sign E * prodOn g E u :=
    expand_point (fun i => g i u)
  simp_rw [he]
  rw [integral_finsetSum _ (fun E _ => (hi E).const_mul (sign E))]
  exact Finset.sum_congr rfl fun E _ => integral_const_mul _ _

lemma empty_moment (μ : Measure U) [IsProbabilityMeasure μ] (g : Tile → U → ℝ) :
    moment μ g ∅ = 1 := by simp [moment, prodOn]

lemma sixteen (μ : Measure U) [IsProbabilityMeasure μ] (g : Tile → U → ℝ)
    (hi : ∀ E, Integrable (prodOn g E) μ)
    {α : ℝ} (h : ∀ E, E ≠ ∅ → |moment μ g E - 1| ≤ α) :
    |fourth μ g| ≤ 15 * α := by
  let t (E : Mark) : ℝ := sign E * (moment μ g E - 1)
  have he : fourth μ g = ∑ E : Mark, t E := by
    simp only [expand μ g hi, t, mul_sub, mul_one, Finset.sum_sub_distrib,
      sign_zero, sub_zero]
  let S := (Finset.univ : Finset Mark).erase ∅
  have hs : S.card = 15 := by
    unfold S
    rw [Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ]
    simp [Mark, Tile]
  have hz : t ∅ = 0 := by simp [t, empty_moment]
  calc
    |fourth μ g| = |∑ E ∈ S, t E| := by
      rw [he, ← Finset.sum_erase_add _ _ (Finset.mem_univ (∅ : Mark)), hz, add_zero]
    _ ≤ ∑ E ∈ S, |t E| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ _E ∈ S, α := by
      refine Finset.sum_le_sum fun E hE => ?_
      simpa only [t, abs_mul, sign, abs_pow, abs_neg, abs_one, one_pow, one_mul]
        using h E (Finset.mem_erase.mp hE).1
    _ = 15 * α := by rw [Finset.sum_const, hs, nsmul_eq_mul]; norm_num

/-- After conditioning on the tangential links, the two halves are
independent with the same integrand, including the spatial end weights. -/
lemma reflected_nonneg {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
    (dx : Measure X) (dy : Measure Y) [SFinite dy]
    (h : X → Y → ℝ) (w : X → ℝ) (hw : ∀ x, 0 ≤ w x) :
    0 ≤ ∫ x, w x * (∫ u, h x u.1 * h x u.2 ∂dy.prod dy) ∂dx := by
  apply integral_nonneg
  intro x
  change 0 ≤ w x * (∫ u, h x u.1 * h x u.2 ∂dy.prod dy)
  rw [integral_prod_mul (h x) (h x)]
  exact mul_nonneg (hw x) (mul_self_nonneg _)

theorem insertion_of_moments (μ : Measure U) [IsProbabilityMeasure μ]
    (W F : Tile → U → ℝ) (L α : ℝ)
    (hF : ∀ i u, 0 ≤ F i u ∧ F i u ≤ L)
    (hi : ∀ E, Integrable (prodOn (fun i u => W i u * F i u) E) μ)
    (h : ∀ E, E ≠ ∅ → |moment μ (fun i u => W i u * F i u) E - 1| ≤ α)
    (hn : 0 ≤ fourth μ (fun i u => W i u * F i u)) :
    Insertion μ W F L (15 * α) :=
  ⟨hF, hn, (le_abs_self _).trans (sixteen μ _ hi h)⟩

#print axioms insertion_of_moments

end Disk
