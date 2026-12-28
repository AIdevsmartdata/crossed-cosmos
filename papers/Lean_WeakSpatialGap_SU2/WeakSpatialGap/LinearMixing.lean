import WeakSpatialGap.SU2Roots
import WeakSpatialGap.RatioContraction

/-!
# Linear mixing time, file 3: the motion of one link is mixed after a time of order β

`K_t` is the kernel of `t` steps (`iter haar (linkKernel β) (t - 1)`), `c = ½tr`.
1. Two-point inequality: `K_t(x, rᵗ y) · K_t(x, r⁻ᵗ y) ≥ exp(-2βt(1 - c(r))) · K_t(x, y)²`.
2. With a `t`-th root `r` of `g`: `K_t(1, g) ≥ exp(-5β/t) · K_t(1, 1)`.
3. For `t` even, `K_t(1, 1)` is the maximum of `K_t`. For `t ≥ 10 β` the rows of `K_t` differ by a
   factor at most `5/3`, so each further block of `t` steps divides the distance to 1 by 4.
-/

set_option linter.unusedSectionVars false

open MeasureTheory Filter Topology WeakSpatial
open scoped BigOperators

noncomputable section
namespace UniformGapTorus

/-! ### Invariance -/

theorem linkKernel_mul_left (β : ℝ) (a g h : SU2) :
    linkKernel β (a * g) (a * h) = linkKernel β g h := by
  unfold linkKernel
  have e : a * g * (a * h)⁻¹ = a * (g * h⁻¹) * a⁻¹ := by group
  rw [e, halfTrace_mul_comm, inv_mul_cancel_left]

theorem linkKernel_mul_right (β : ℝ) (a g h : SU2) :
    linkKernel β (g * a) (h * a) = linkKernel β g h := by
  unfold linkKernel
  have e : g * a * (h * a)⁻¹ = g * h⁻¹ := by group
  rw [e]

theorem linkIter_mul_right (β : ℝ) (n : ℕ) (a x y : SU2) :
    iter haar (linkKernel β) n (x * a) (y * a) = iter haar (linkKernel β) n x y := by
  induction n generalizing y with
  | zero => exact linkKernel_mul_right β a x y
  | succ n ih =>
    change ∫ w, iter haar (linkKernel β) n (x * a) w * linkKernel β w (y * a) ∂haar =
      ∫ w, iter haar (linkKernel β) n x w * linkKernel β w y ∂haar
    rw [← integral_mul_right_eq_self (μ := haar)
      (fun w => iter haar (linkKernel β) n (x * a) w * linkKernel β w (y * a)) a]
    simp only [ih, linkKernel_mul_right]

/-- The kernel depends on `y x⁻¹` only. -/
theorem linkIter_eq_one (β : ℝ) (n : ℕ) (x y : SU2) :
    iter haar (linkKernel β) n x y = iter haar (linkKernel β) n 1 (y * x⁻¹) := by
  rw [← linkIter_mul_right β n x 1 (y * x⁻¹), one_mul, inv_mul_cancel_right]

theorem linkIter_inv (β : ℝ) (n : ℕ) (g : SU2) :
    iter haar (linkKernel β) n 1 g⁻¹ = iter haar (linkKernel β) n 1 g := by
  rw [← linkIter_mul_right β n g 1 g⁻¹, one_mul, inv_mul_cancel,
    iter_symm haar (linkKernel_cont β) (linkKernel_symm β)]

/-! ### The two-point inequality -/

theorem linkIter_pos (β : ℝ) (n : ℕ) (x y : SU2) : 0 < iter haar (linkKernel β) n x y :=
  iter_pos haar (linkKernel_cont β) (fun _ _ => div_pos (Real.exp_pos _) (mass_pos β)) n x y

/-- One step. -/
theorem linkKernel_two_point {β : ℝ} (hβ : 0 ≤ β) (r x y : SU2) :
    (Real.exp (-(β * (1 - halfTrace r))) * linkKernel β x y) ^ 2 ≤
      linkKernel β x (r * y) * linkKernel β x (r⁻¹ * y) := by
  have e1 : halfTrace (x * (r * y)⁻¹) = halfTrace (r⁻¹ * (x * y⁻¹)) := by
    rw [mul_inv_rev, ← mul_assoc, halfTrace_mul_comm]
  have e2 : halfTrace (x * (r⁻¹ * y)⁻¹) = halfTrace (r * (x * y⁻¹)) := by
    rw [mul_inv_rev, inv_inv, ← mul_assoc, halfTrace_mul_comm]
  have h := halfTrace_two_point r (x * y⁻¹)
  have h1 := (abs_le.1 (abs_halfTrace_le (x * y⁻¹))).2
  have h2 := (abs_le.1 (abs_halfTrace_le r)).2
  have hm := mass_pos β
  unfold linkKernel
  rw [e1, e2, mul_pow, div_pow, div_mul_div_comm, ← Real.exp_add, ← Real.exp_nat_mul,
    ← Real.exp_nat_mul, ← mul_div_assoc, ← Real.exp_add, ← sq]
  refine div_le_div_of_nonneg_right (Real.exp_le_exp.2 ?_) (by positivity)
  push_cast
  have h3 : 0 ≤ β * ((1 - halfTrace r) * (1 - halfTrace (x * y⁻¹))) :=
    mul_nonneg hβ (mul_nonneg (by linarith) (by linarith))
  nlinarith

/-- `n + 1` steps. -/
theorem linkIter_two_point {β : ℝ} (hβ : 0 ≤ β) (r : SU2) (n : ℕ) (x y : SU2) :
    (Real.exp (-(β * (n + 1) * (1 - halfTrace r))) * iter haar (linkKernel β) n x y) ^ 2 ≤
      iter haar (linkKernel β) n x (r ^ (n + 1) * y) *
        iter haar (linkKernel β) n x (r⁻¹ ^ (n + 1) * y) := by
  induction n generalizing y with
  | zero => simpa [iter] using linkKernel_two_point hβ r x y
  | succ n ih =>
    have cq := linkKernel_cont β
    have cn := iter_cont haar cq n
    -- the change of variable `w = aⁿ⁺¹ w'` in the last integral
    have shiftVar : ∀ a : SU2, iter haar (linkKernel β) (n + 1) x (a ^ (n + 1 + 1) * y) =
        ∫ w, iter haar (linkKernel β) n x (a ^ (n + 1) * w) * linkKernel β w (a * y) ∂haar := by
      intro a
      change ∫ w, iter haar (linkKernel β) n x w * linkKernel β w (a ^ (n + 1 + 1) * y) ∂haar = _
      rw [← integral_mul_left_eq_self (μ := haar)
        (fun w => iter haar (linkKernel β) n x w * linkKernel β w (a ^ (n + 1 + 1) * y))
        (a ^ (n + 1))]
      refine integral_congr_ae (Eventually.of_forall fun w => ?_)
      simp only
      rw [pow_succ a (n + 1), mul_assoc, linkKernel_mul_left]
    have cont : ∀ a : SU2, Continuous fun w =>
        iter haar (linkKernel β) n x (a ^ (n + 1) * w) * linkKernel β w (a * y) := fun a =>
      ((cont_right cn x).comp (continuous_const.mul continuous_id)).mul (cont_left cq (a * y))
    have e : Real.exp (-(β * ((n + 1 : ℕ) + 1) * (1 - halfTrace r))) *
        iter haar (linkKernel β) (n + 1) x y =
        ∫ w, (Real.exp (-(β * (n + 1) * (1 - halfTrace r))) * iter haar (linkKernel β) n x w) *
          (Real.exp (-(β * (1 - halfTrace r))) * linkKernel β w y) ∂haar := by
      have : ∀ w, (Real.exp (-(β * (n + 1) * (1 - halfTrace r))) *
          iter haar (linkKernel β) n x w) * (Real.exp (-(β * (1 - halfTrace r))) *
            linkKernel β w y) = Real.exp (-(β * ((n + 1 : ℕ) + 1) * (1 - halfTrace r))) *
          (iter haar (linkKernel β) n x w * linkKernel β w y) := fun w => by
        have h2 : Real.exp (-(β * ((n + 1 : ℕ) + 1) * (1 - halfTrace r))) =
            Real.exp (-(β * (n + 1) * (1 - halfTrace r))) *
              Real.exp (-(β * (1 - halfTrace r))) := by
          rw [← Real.exp_add]; congr 1; push_cast; ring
        rw [h2]; ring
      simp only [this]
      rw [integral_const_mul]
      rfl
    rw [shiftVar r, shiftVar r⁻¹, e]
    refine sq_integral_le haar (cont r) (cont r⁻¹)
      ((continuous_const.mul (cont_right cn x)).mul (continuous_const.mul (cont_left cq y)))
      (fun w => mul_pos (linkIter_pos β n _ _) (div_pos (Real.exp_pos _) (mass_pos β)))
      fun w => ?_
    calc _ = (Real.exp (-(β * (n + 1) * (1 - halfTrace r))) *
          iter haar (linkKernel β) n x w) ^ 2 *
          (Real.exp (-(β * (1 - halfTrace r))) * linkKernel β w y) ^ 2 := by ring
      _ ≤ (iter haar (linkKernel β) n x (r ^ (n + 1) * w) *
          iter haar (linkKernel β) n x (r⁻¹ ^ (n + 1) * w)) *
          (linkKernel β w (r * y) * linkKernel β w (r⁻¹ * y)) :=
        mul_le_mul (ih w) (linkKernel_two_point hβ r w y) (sq_nonneg _)
          (mul_pos (linkIter_pos β n _ _) (linkIter_pos β n _ _)).le
      _ = _ := by ring

/-! ### The kernel after an even number of steps -/

/-- The value at `g` is almost the value at 1. -/
theorem linkIter_lower {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (g : SU2) :
    Real.exp (-(5 * β / (n + 1))) * iter haar (linkKernel β) n 1 1 ≤
      iter haar (linkKernel β) n 1 g := by
  obtain ⟨r, hr, hc⟩ := exists_root g (Nat.le_add_left 1 n)
  have h := linkIter_two_point hβ r n 1 1
  rw [mul_one, mul_one, inv_pow, hr, linkIter_inv, ← sq] at h
  have h1 := (pow_le_pow_iff_left₀ (mul_pos (Real.exp_pos _) (linkIter_pos β n 1 1)).le
    (linkIter_pos β n 1 g).le two_ne_zero).1 h
  refine le_trans (mul_le_mul_of_nonneg_right (Real.exp_le_exp.2 ?_) (linkIter_pos β n 1 1).le) h1
  have hn : (0 : ℝ) < n + 1 := by positivity
  push_cast at hc
  have h2 : β * (n + 1) * (1 - halfTrace r) ≤ β * (n + 1) * (5 / ((n : ℝ) + 1) ^ 2) :=
    mul_le_mul_of_nonneg_left hc (by positivity)
  have h3 : β * (n + 1) * (5 / ((n : ℝ) + 1) ^ 2) = 5 * β / (n + 1) := by
    field_simp
  linarith

/-- For an even number of steps the maximum is on the diagonal. -/
theorem linkIter_upper (β : ℝ) (m : ℕ) (x y : SU2) :
    iter haar (linkKernel β) (m + m + 1) x y ≤ iter haar (linkKernel β) (m + m + 1) 1 1 := by
  have cq := linkKernel_cont β
  have cn := iter_cont haar cq m
  have d : ∀ z, iter haar (linkKernel β) (m + m + 1) 1 1 =
      ∫ w, iter haar (linkKernel β) m z w ^ 2 ∂haar := fun z => by
    have h1 : iter haar (linkKernel β) (m + m + 1) z z =
        iter haar (linkKernel β) (m + m + 1) 1 1 := by
      rw [linkIter_eq_one, mul_inv_cancel]
    rw [← h1, iter_add haar cq]
    refine integral_congr_ae (Eventually.of_forall fun w => ?_)
    simp only
    rw [iter_symm haar cq (linkKernel_symm β) m w z, sq]
  have ix : Integrable (fun w => iter haar (linkKernel β) m x w ^ 2) haar :=
    integrable_cont haar ((cont_right cn x).pow 2)
  have iy : Integrable (fun w => iter haar (linkKernel β) m y w ^ 2) haar :=
    integrable_cont haar ((cont_right cn y).pow 2)
  have h2 : iter haar (linkKernel β) (m + m + 1) x y ≤
      ∫ w, (1 / 2 * iter haar (linkKernel β) m x w ^ 2 +
        1 / 2 * iter haar (linkKernel β) m y w ^ 2) ∂haar := by
    rw [iter_add haar cq]
    refine integral_mono (integrable_cont haar ((cont_right cn x).mul (cont_left cn y)))
      ((ix.const_mul _).add (iy.const_mul _)) fun w => ?_
    simp only
    rw [iter_symm haar cq (linkKernel_symm β) m w y]
    nlinarith [sq_nonneg (iter haar (linkKernel β) m x w - iter haar (linkKernel β) m y w)]
  rw [integral_add (ix.const_mul _) (iy.const_mul _), integral_const_mul, integral_const_mul,
    ← d x, ← d y] at h2
  linarith

/-! ### Mixing -/

theorem three_fifths_le_exp : (3 / 5 : ℝ) ≤ Real.exp (-(1 / 2)) := by
  have h1 := Real.exp_one_lt_d9
  have h2 : Real.exp (-(1 / 2)) ^ 2 * Real.exp 1 = 1 := by
    rw [← Real.exp_nat_mul, ← Real.exp_add]; norm_num
  have h3 := Real.exp_pos (-(1 / 2))
  by_contra h
  have h4 : Real.exp (-(1 / 2)) ^ 2 ≤ (3 / 5) ^ 2 := pow_le_pow_left₀ h3.le (not_le.1 h).le 2
  nlinarith [sq_nonneg (Real.exp (-(1 / 2)))]

/-- Half the length of a block: the block has `2 (⌊5β⌋ + 1)` steps. -/
def halfBlock (β : ℝ) : ℕ := ⌊5 * β⌋₊

theorem halfBlock_le {β : ℝ} (hβ : 0 ≤ β) : (halfBlock β : ℝ) ≤ 5 * β :=
  Nat.floor_le (by positivity)

theorem lt_halfBlock (β : ℝ) : 5 * β < halfBlock β + 1 := Nat.lt_floor_add_one _

/-- The rows of the kernel of one block differ by a factor at most `5 / 3`. -/
theorem block_ratio {β : ℝ} (hβ : 0 ≤ β) (x x' w : SU2) :
    3 / 5 * iter haar (linkKernel β) (halfBlock β + halfBlock β + 1) x w ≤
      iter haar (linkKernel β) (halfBlock β + halfBlock β + 1) x' w := by
  set m := halfBlock β with hm
  have hm1 : 5 * β < m + 1 := lt_halfBlock β
  have h0 : (0 : ℝ) ≤ m := Nat.cast_nonneg m
  have h1 := linkIter_upper β m x w
  have h2 := linkIter_lower hβ (m + m + 1) (w * x'⁻¹)
  rw [← linkIter_eq_one] at h2
  refine le_trans ?_ h2
  refine mul_le_mul (three_fifths_le_exp.trans (Real.exp_le_exp.2 ?_)) h1
    (linkIter_pos β _ _ _).le (Real.exp_pos _).le
  rw [neg_le_neg_iff, div_le_iff₀ (by positivity)]
  push_cast
  linarith

/-- **Linear mixing time.** After `k + 1` blocks of `2 (⌊5β⌋ + 1)` steps, the kernel of one link is
at distance at most `(2/3) (1/4)ᵏ` from 1. -/
theorem link_mixing_linear {β : ℝ} (hβ : 0 ≤ β) (k : ℕ) (x y : SU2) :
    |iter haar (linkKernel β) ((k + 1) * (2 * (halfBlock β + 1)) - 1) x y - 1| ≤
      2 / 3 * (1 / 4) ^ k := by
  have cq := linkKernel_cont β
  set d := halfBlock β + halfBlock β + 1 with hd
  have h := iter_sub_one_le_ratio haar (iter_cont haar cq d)
    (iter_symm haar cq (linkKernel_symm β) d) (iter_mass haar cq (linkKernel_mass β) d)
    (ε := 3 / 5) (by norm_num) (by norm_num) (block_ratio hβ) k x y
  rw [ExchangeIneq.iter_iter haar (linkKernel β) cq d k] at h
  have e : 2 * (halfBlock β + 1) = d + 1 := by omega
  rw [e]
  refine h.trans (le_of_eq ?_)
  norm_num

end UniformGapTorus
