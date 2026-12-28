/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.NoTwist
import OneBox4.Chain

/-!
# From the hypotheses (S) and (T) of the statement to the weights of the proof

`weights Z e₁ e₂ e₃ h₁ h₂ h₃ a b c d` is the signed mean `w_h` of the 64 partition functions on the box with the sides `2a, 2b, 2c, 2d`. The theorem `cells_of_family` proves `Cells4` for these weights:
the symmetry comes from (S), and each tower is a sum of powers by (T): the eigenvalues of the states with the electric flux `e` are selected by the orthogonality of the characters.
-/

noncomputable section

namespace OneBox4

open OneBox

open OneBoxTest4D

/-! ### The 64 twists as six signs -/

abbrev p01 : Plane := ⟨(0, 1), by decide⟩
abbrev p02 : Plane := ⟨(0, 2), by decide⟩
abbrev p03 : Plane := ⟨(0, 3), by decide⟩
abbrev p12 : Plane := ⟨(1, 2), by decide⟩
abbrev p13 : Plane := ⟨(1, 3), by decide⟩
abbrev p23 : Plane := ⟨(2, 3), by decide⟩

theorem plane_cases (p : Plane) : p = p01 ∨ p = p02 ∨ p = p03 ∨ p = p12 ∨ p = p13 ∨ p = p23 := by
  revert p
  decide

/-- The twist with the given values on the planes (01), (02), (03), (12), (13), (23). -/
def twistOf (x₁ x₂ x₃ x₄ x₅ x₆ : Bool) : Twist := fun p =>
  if p = p01 then x₁ else if p = p02 then x₂ else if p = p03 then x₃ else if p = p12 then x₄ else if p = p13 then x₅ else x₆

def twistEquiv : Bool × Bool × Bool × Bool × Bool × Bool ≃ Twist where
  toFun x := twistOf x.1 x.2.1 x.2.2.1 x.2.2.2.1 x.2.2.2.2.1 x.2.2.2.2.2
  invFun κ := (κ p01, κ p02, κ p03, κ p12, κ p13, κ p23)
  left_inv _ := rfl
  right_inv κ := by
    funext p
    rcases plane_cases p with rfl | rfl | rfl | rfl | rfl | rfl <;> rfl

theorem sum_twist (f : Twist → ℝ) :
    ∑ κ, f κ = ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, ∑ x₄ : Bool, ∑ x₅ : Bool, ∑ x₆ : Bool, f (twistOf x₁ x₂ x₃ x₄ x₅ x₆) := by
  rw [← twistEquiv.sum_comp]
  simp only [Fintype.sum_prod_type]
  rfl

theorem permute01 (x₁ x₂ x₃ x₄ x₅ x₆ : Bool) : permute (Equiv.swap 0 1) (twistOf x₁ x₂ x₃ x₄ x₅ x₆) = twistOf x₁ x₄ x₅ x₂ x₃ x₆ := by
  funext p
  rcases plane_cases p with rfl | rfl | rfl | rfl | rfl | rfl <;> rfl

theorem permute12 (x₁ x₂ x₃ x₄ x₅ x₆ : Bool) : permute (Equiv.swap 1 2) (twistOf x₁ x₂ x₃ x₄ x₅ x₆) = twistOf x₂ x₁ x₃ x₄ x₆ x₅ := by
  funext p
  rcases plane_cases p with rfl | rfl | rfl | rfl | rfl | rfl <;> rfl

theorem permute23 (x₁ x₂ x₃ x₄ x₅ x₆ : Bool) : permute (Equiv.swap 2 3) (twistOf x₁ x₂ x₃ x₄ x₅ x₆) = twistOf x₁ x₃ x₂ x₅ x₄ x₆ := by
  funext p
  rcases plane_cases p with rfl | rfl | rfl | rfl | rfl | rfl <;> rfl

/-! ### The weights -/

/-- The signed sum of 64 numbers. -/
def signed (f : Bool → Bool → Bool → Bool → Bool → Bool → ℝ) (e₁ e₂ e₃ h₁ h₂ h₃ : Bool) : ℝ :=
  ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, ∑ x₄ : Bool, ∑ x₅ : Bool, ∑ x₆ : Bool, sg e₁ x₁ * sg e₂ x₂ * sg e₃ x₃ * sg h₁ x₄ * sg h₂ x₅ * sg h₃ x₆ * f x₁ x₂ x₃ x₄ x₅ x₆

/-- The weights `w_h` on the box with the sides `2a, 2b, 2c, 2d`. -/
def weights (Z : Twist → (Fin 4 → ℕ) → ℝ) : Fluxes := fun e₁ e₂ e₃ h₁ h₂ h₃ a b c d =>
  signed (fun x₁ x₂ x₃ x₄ x₅ x₆ => halve (Z (twistOf x₁ x₂ x₃ x₄ x₅ x₆)) a b c d) e₁ e₂ e₃ h₁ h₂ h₃ / 64

section Reindex

variable (F : Bool → Bool → Bool → Bool → Bool → Bool → ℝ)

theorem reindex01 : ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, ∑ x₄ : Bool, ∑ x₅ : Bool, ∑ x₆ : Bool, F x₁ x₂ x₃ x₄ x₅ x₆ =
    ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, ∑ x₄ : Bool, ∑ x₅ : Bool, ∑ x₆ : Bool, F x₁ x₄ x₅ x₂ x₃ x₆ := by
  simp only [Fintype.sum_bool]
  ring

theorem reindex12 : ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, ∑ x₄ : Bool, ∑ x₅ : Bool, ∑ x₆ : Bool, F x₁ x₂ x₃ x₄ x₅ x₆ =
    ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, ∑ x₄ : Bool, ∑ x₅ : Bool, ∑ x₆ : Bool, F x₂ x₁ x₃ x₄ x₆ x₅ := by
  simp only [Fintype.sum_bool]
  ring

theorem reindex23 : ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, ∑ x₄ : Bool, ∑ x₅ : Bool, ∑ x₆ : Bool, F x₁ x₂ x₃ x₄ x₅ x₆ =
    ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, ∑ x₄ : Bool, ∑ x₅ : Bool, ∑ x₆ : Bool, F x₁ x₃ x₂ x₅ x₄ x₆ := by
  simp only [Fintype.sum_bool]
  ring

end Reindex

section Swap

variable {f g : Bool → Bool → Bool → Bool → Bool → Bool → ℝ} (e₁ e₂ e₃ h₁ h₂ h₃ : Bool)

theorem signed_swap01 (H : ∀ x₁ x₂ x₃ x₄ x₅ x₆, f x₁ x₂ x₃ x₄ x₅ x₆ = g x₁ x₄ x₅ x₂ x₃ x₆) : signed f e₁ e₂ e₃ h₁ h₂ h₃ = signed g e₁ h₁ h₂ e₂ e₃ h₃ := by
  simp only [signed, H]
  rw [reindex01 fun x₁ x₂ x₃ x₄ x₅ x₆ => sg e₁ x₁ * sg h₁ x₂ * sg h₂ x₃ * sg e₂ x₄ * sg e₃ x₅ * sg h₃ x₆ * g x₁ x₂ x₃ x₄ x₅ x₆]
  refine Finset.sum_congr rfl fun x₁ _ => Finset.sum_congr rfl fun x₂ _ => Finset.sum_congr rfl fun x₃ _ => Finset.sum_congr rfl fun x₄ _ => Finset.sum_congr rfl fun x₅ _ =>
    Finset.sum_congr rfl fun x₆ _ => ?_
  ring

theorem signed_swap12 (H : ∀ x₁ x₂ x₃ x₄ x₅ x₆, f x₁ x₂ x₃ x₄ x₅ x₆ = g x₂ x₁ x₃ x₄ x₆ x₅) : signed f e₁ e₂ e₃ h₁ h₂ h₃ = signed g e₂ e₁ e₃ h₁ h₃ h₂ := by
  simp only [signed, H]
  rw [reindex12 fun x₁ x₂ x₃ x₄ x₅ x₆ => sg e₂ x₁ * sg e₁ x₂ * sg e₃ x₃ * sg h₁ x₄ * sg h₃ x₅ * sg h₂ x₆ * g x₁ x₂ x₃ x₄ x₅ x₆]
  refine Finset.sum_congr rfl fun x₁ _ => Finset.sum_congr rfl fun x₂ _ => Finset.sum_congr rfl fun x₃ _ => Finset.sum_congr rfl fun x₄ _ => Finset.sum_congr rfl fun x₅ _ =>
    Finset.sum_congr rfl fun x₆ _ => ?_
  ring

theorem signed_swap23 (H : ∀ x₁ x₂ x₃ x₄ x₅ x₆, f x₁ x₂ x₃ x₄ x₅ x₆ = g x₁ x₃ x₂ x₅ x₄ x₆) : signed f e₁ e₂ e₃ h₁ h₂ h₃ = signed g e₁ e₃ e₂ h₂ h₁ h₃ := by
  simp only [signed, H]
  rw [reindex23 fun x₁ x₂ x₃ x₄ x₅ x₆ => sg e₁ x₁ * sg e₃ x₂ * sg e₂ x₃ * sg h₂ x₄ * sg h₁ x₅ * sg h₃ x₆ * g x₁ x₂ x₃ x₄ x₅ x₆]
  refine Finset.sum_congr rfl fun x₁ _ => Finset.sum_congr rfl fun x₂ _ => Finset.sum_congr rfl fun x₃ _ => Finset.sum_congr rfl fun x₄ _ => Finset.sum_congr rfl fun x₅ _ =>
    Finset.sum_congr rfl fun x₆ _ => ?_
  ring

end Swap

/-- The sum over the electric twists only. -/
def partialSum (f : Bool → Bool → Bool → Bool → Bool → Bool → ℝ) (e₁ e₂ e₃ x₄ x₅ x₆ : Bool) : ℝ :=
  ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, sg e₁ x₁ * sg e₂ x₂ * sg e₃ x₃ * f x₁ x₂ x₃ x₄ x₅ x₆

theorem signed_eq (f : Bool → Bool → Bool → Bool → Bool → Bool → ℝ) (e₁ e₂ e₃ h₁ h₂ h₃ : Bool) :
    signed f e₁ e₂ e₃ h₁ h₂ h₃ = ∑ x₄ : Bool, ∑ x₅ : Bool, ∑ x₆ : Bool, sg h₁ x₄ * sg h₂ x₅ * sg h₃ x₆ * partialSum f e₁ e₂ e₃ x₄ x₅ x₆ := by
  simp only [signed, partialSum, Fintype.sum_bool]
  ring

/-- Inversion of the Fourier transform over the three magnetic twists. -/
theorem had_signed (f : Bool → Bool → Bool → Bool → Bool → Bool → ℝ) (e₁ e₂ e₃ m₁ m₂ m₃ : Bool) :
    had (fun h₁ h₂ h₃ => signed f e₁ e₂ e₃ h₁ h₂ h₃ / 64) (m₁, m₂, m₃) = partialSum f e₁ e₂ e₃ m₁ m₂ m₃ / 8 := by
  simp only [signed_eq, had, Fintype.sum_bool]
  cases m₁ <;> cases m₂ <;> cases m₃ <;> simp only [sg_false_left, sg_true_false, sg_true_true] <;> ring

theorem tower_weights (Z : Twist → (Fin 4 → ℕ) → ℝ) (e₁ e₂ e₃ m₁ m₂ m₃ : Bool) (a b c d : ℕ) :
    tower (weights Z) e₁ e₂ e₃ b c d (m₁, m₂, m₃) a = partialSum (fun x₁ x₂ x₃ x₄ x₅ x₆ => halve (Z (twistOf x₁ x₂ x₃ x₄ x₅ x₆)) a b c d) e₁ e₂ e₃ m₁ m₂ m₃ / 8 :=
  had_signed _ _ _ _ _ _ _

theorem sign_eq_sg (h x : Bool) : OneBoxTest4D.sign h x = sg h x := rfl

theorem abs_sg (h x : Bool) : |sg h x| = 1 := by cases h <;> cases x <;> norm_num [sg]

/-- Orthogonality of the characters. -/
theorem sg_sum (e₁ e₂ e₃ p₁ p₂ p₃ : Bool) :
    (∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, sg e₁ x₁ * sg e₂ x₂ * sg e₃ x₃ * (sg p₁ x₁ * sg p₂ x₂ * sg p₃ x₃)) / 8 = if p₁ = e₁ ∧ p₂ = e₂ ∧ p₃ = e₃ then 1 else 0 := by
  cases e₁ <;> cases e₂ <;> cases e₃ <;> cases p₁ <;> cases p₂ <;> cases p₃ <;> simp [sg] <;> norm_num

/-- (T) for one tower: the trace over the states with the electric flux `e`. -/
theorem power_of_transfer {Z : Twist → (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily Z) (e₁ e₂ e₃ m₁ m₂ m₃ : Bool) {b c d : ℕ} (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) :
    IsPowerSum fun a => partialSum (fun x₁ x₂ x₃ x₄ x₅ x₆ => halve (Z (twistOf x₁ x₂ x₃ x₄ x₅ x₆)) a b c d) e₁ e₂ e₃ m₁ m₂ m₃ / 8 := by
  classical
  obtain ⟨J, t, p, h0, hs, ht⟩ := hZ.transfer (twistOf false false false m₁ m₂ m₃) ![2 * b, 2 * c, 2 * d] (fun i => by fin_cases i <;> simp <;> omega)
  obtain ⟨sel, hsel⟩ : ∃ sel : J → Prop, sel = fun j => p j 0 = e₁ ∧ p j 1 = e₂ ∧ p j 2 = e₃ := ⟨_, rfl⟩
  have z0 : ∀ j, 0 ≤ (if sel j then t j ^ 2 else 0) := fun j => by split_ifs; exacts [sq_nonneg _, le_rfl]
  have zs : Summable fun j => (if sel j then t j ^ 2 else 0) ^ 2 := by
    refine Summable.of_nonneg_of_le (fun j => sq_nonneg _) (fun j => ?_) (summable_sq_sq h0 hs)
    refine pow_le_pow_left₀ (z0 j) ?_ 2
    split_ifs; exacts [le_rfl, sq_nonneg _]
  refine ⟨J, fun j => if sel j then t j ^ 2 else 0, z0, zs, fun a ha => ?_⟩
  have sa : Summable fun j => t j ^ (2 * a) := summable_powers h0 one_le_two hs (by omega)
  have hx : ∀ x₁ x₂ x₃ : Bool, halve (Z (twistOf x₁ x₂ x₃ m₁ m₂ m₃)) a b c d = ∑' j, sg (p j 0) x₁ * sg (p j 1) x₂ * sg (p j 2) x₃ * t j ^ (2 * a) := fun x₁ x₂ x₃ => by
    rw [halve_of_pos _ (by omega) hb hc hd]
    refine (ht (2 * a) (even_two_mul a) (by omega) (twistOf x₁ x₂ x₃ m₁ m₂ m₃) (fun q hq => ?_)).trans (tsum_congr fun j => ?_)
    · rcases plane_cases q with rfl | rfl | rfl | rfl | rfl | rfl
      · exact absurd rfl hq
      · exact absurd rfl hq
      · exact absurd rfl hq
      · rfl
      · rfl
      · rfl
    · rw [Fin.prod_univ_three]
      rfl
  have ss : ∀ x₁ x₂ x₃ : Bool, Summable fun j => sg e₁ x₁ * sg e₂ x₂ * sg e₃ x₃ * (sg (p j 0) x₁ * sg (p j 1) x₂ * sg (p j 2) x₃ * t j ^ (2 * a)) := fun x₁ x₂ x₃ => by
    refine Summable.mul_left _ (Summable.of_norm_bounded sa fun j => ?_)
    rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_mul, abs_sg, abs_sg, abs_sg, one_mul, one_mul, one_mul, abs_of_nonneg (pow_nonneg (h0 j) _)]
  unfold partialSum
  simp only [hx, ← tsum_mul_left]
  have S : ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, ∑' j, sg e₁ x₁ * sg e₂ x₂ * sg e₃ x₃ * (sg (p j 0) x₁ * sg (p j 1) x₂ * sg (p j 2) x₃ * t j ^ (2 * a)) =
      ∑' j, ∑ x₁ : Bool, ∑ x₂ : Bool, ∑ x₃ : Bool, sg e₁ x₁ * sg e₂ x₂ * sg e₃ x₃ * (sg (p j 0) x₁ * sg (p j 1) x₂ * sg (p j 2) x₃ * t j ^ (2 * a)) := by
    rw [Summable.tsum_finsetSum fun x₁ _ => summable_sum fun x₂ _ => summable_sum fun x₃ _ => ss x₁ x₂ x₃]
    refine Finset.sum_congr rfl fun x₁ _ => ?_
    rw [Summable.tsum_finsetSum fun x₂ _ => summable_sum fun x₃ _ => ss x₁ x₂ x₃]
    refine Finset.sum_congr rfl fun x₂ _ => ?_
    rw [Summable.tsum_finsetSum fun x₃ _ => ss x₁ x₂ x₃]
  rw [S, ← tsum_div_const]
  refine tsum_congr fun j => ?_
  have e := sg_sum e₁ e₂ e₃ (p j 0) (p j 1) (p j 2)
  have : (if sel j then t j ^ 2 else 0) ^ a = (if p j 0 = e₁ ∧ p j 1 = e₂ ∧ p j 2 = e₃ then 1 else 0) * t j ^ (2 * a) := by
    simp only [hsel]
    split_ifs
    · rw [one_mul, pow_mul]
    · rw [zero_mul, zero_pow (by omega)]
  rw [this, ← e]
  simp only [Fintype.sum_bool]
  ring

/-- **From (S) and (T) to the form used in the proof.** -/
theorem cells_of_family {Z : Twist → (Fin 4 → ℕ) → ℝ} (hZ : TwistedFamily Z) : Cells4 (weights Z) where
  swap01 e₁ e₂ e₃ h₁ h₂ h₃ a b c d := by
    refine congrArg (· / 64) (signed_swap01 e₁ e₂ e₃ h₁ h₂ h₃ fun x₁ x₂ x₃ x₄ x₅ x₆ => ?_)
    exact halve_swap _ _ (Equiv.swap 0 1) (fun L hL => by rw [← permute01]; exact hZ.symmetry _ _ L hL) (vec_swap01 _ _ _ _) (by tauto)
  swap12 e₁ e₂ e₃ h₁ h₂ h₃ a b c d := by
    refine congrArg (· / 64) (signed_swap12 e₁ e₂ e₃ h₁ h₂ h₃ fun x₁ x₂ x₃ x₄ x₅ x₆ => ?_)
    exact halve_swap _ _ (Equiv.swap 1 2) (fun L hL => by rw [← permute12]; exact hZ.symmetry _ _ L hL) (vec_swap12 _ _ _ _) (by tauto)
  swap23 e₁ e₂ e₃ h₁ h₂ h₃ a b c d := by
    refine congrArg (· / 64) (signed_swap23 e₁ e₂ e₃ h₁ h₂ h₃ fun x₁ x₂ x₃ x₄ x₅ x₆ => ?_)
    exact halve_swap _ _ (Equiv.swap 2 3) (fun L hL => by rw [← permute23]; exact hZ.symmetry _ _ L hL) (vec_swap23 _ _ _ _) (by tauto)
  power e₁ e₂ e₃ b c d m := by
    obtain ⟨m₁, m₂, m₃⟩ := m
    by_cases hz : b = 0 ∨ c = 0 ∨ d = 0
    · refine isPowerSum_zero.congr fun a _ => ?_
      rw [tower_weights]
      have : ∀ x₁ x₂ x₃ : Bool, halve (Z (twistOf x₁ x₂ x₃ m₁ m₂ m₃)) a b c d = 0 := fun x₁ x₂ x₃ => by unfold halve; rw [ite_eq_left (Or.inr hz)]
      simp only [partialSum, this, mul_zero, Finset.sum_const_zero, zero_div]
    · exact (power_of_transfer hZ e₁ e₂ e₃ m₁ m₂ m₃ (b := b) (c := c) (d := d) (by omega) (by omega) (by omega)).congr fun a _ => tower_weights _ _ _ _ _ _ _ _ _ _ _

theorem twistOf_false : twistOf false false false false false false = fun _ => false := by
  funext p
  rcases plane_cases p with rfl | rfl | rfl | rfl | rfl | rfl <;> rfl

/-- The sum over the electric fluxes is the partition function without twist. -/
theorem total_weights (Z : Twist → (Fin 4 → ℕ) → ℝ) (a b c d : ℕ) : total (weights Z) a b c d = halve (Z fun _ => false) a b c d := by
  rw [← twistOf_false]
  simp only [total, tower_weights, partialSum, Fintype.sum_bool, sg_false_left, sg_true_false, sg_true_true]
  ring

theorem W_weights (Z : Twist → (Fin 4 → ℕ) → ℝ) {a b c d : ℕ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) :
    W (weights Z) a b c d = OneBoxTest4D.W Z ![2 * a, 2 * b, 2 * c, 2 * d] := by
  unfold W weights signed OneBoxTest4D.W
  rw [sum_twist]
  simp only [sg_false_left, one_mul, halve_of_pos _ ha hb hc hd]

theorem U_weights (Z : Twist → (Fin 4 → ℕ) → ℝ) {a b c d : ℕ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) :
    U (weights Z) a b c d = u₀₁ Z ![2 * a, 2 * b, 2 * c, 2 * d] := by
  unfold U weights signed u₀₁
  rw [sum_twist]
  simp only [sg_false_left, mul_one, halve_of_pos _ ha hb hc hd]
  rfl

end OneBox4
