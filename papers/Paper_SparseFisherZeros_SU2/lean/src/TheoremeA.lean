import LogBeta
import WilsonG
import BoiteLarge

/-! **Conditional**, on one slope hypothesis and the entry bound.
The output refers to large even sections at fixed lattice spacing.
No limit in the lattice spacing is taken in this file. -/
noncomputable section
namespace OneSmallBox
open Descent Set
set_option autoImplicit false

theorem G_continuous (n : ℕ) : Continuous (G n) := by
  unfold G
  exact (continuous_const.mul
    ((continuous_Z _ _ _ _).log (fun _ => (Bridge.Z_pos _ _ _ _ _).ne'))).sub
    (continuous_const.mul
      ((continuous_Z _ _ _ _).log (fun _ => (Bridge.Z_pos _ _ _ _ _).ne')))

theorem G_iff (n : ℕ) (β : ℝ) : G n β ≤ threshold ↔ Wide β n := by
  have hz := Bridge.Z_pos β (3*n/2) (2*n) (2*n) (2*n)
  have hy := Bridge.Z_pos β (2*n) (2*n) (2*n) (2*n)
  have hr : (0 : ℝ) < 1.01402 := by norm_num
  unfold G threshold Wide
  conv_rhs =>
    rw [← Real.log_le_log_iff (pow_pos hz _) (mul_pos hr (pow_pos hy _))]
    rw [Real.log_mul hr.ne' (pow_pos hy 3).ne', Real.log_pow, Real.log_pow]
  push_cast
  exact sub_le_iff_le_add

/-- The entry at large bare coupling. This is a separate input.
No prescribed rate or bounded ratio of consecutive box sizes. -/
def R (C : ℝ) : Prop := Entry G C

/-- P and P' have the same closed band. The function φ is independent of n. -/
def P (β₀ C : ℝ) : Prop := Slope G (fun _ => 1) β₀ threshold C
def PLog (β₀ C : ℝ) : Prop := Slope G id β₀ threshold C

/-- Fixed-coupling lattice theorem with an additive cost. -/
theorem A_uniform {β₀ β C : ℝ} (hC : threshold ≤ C) (hr : R C)
    (hp : P β₀ C) (hb : β₀ ≤ β) (N : ℕ) :
    ∃ n : ℕ, N ≤ n ∧ 0 < n ∧ 4 ∣ n ∧ Wide β n ∧ GapConclusion β n := by
  obtain ⟨n,hN,hn,h4,hg⟩ :=
    at_fixed_uniform G hC G_continuous hr hp hb N
  have h := (G_iff n β).mp hg
  exact ⟨n,hN,hn,h4,h,wide_gap β hn h4 h⟩

/-- Fixed-coupling lattice theorem with a multiplicative cost.
β > 0 is required because the argument uses log β. -/
theorem A_log {β₀ β C : ℝ} (hC : threshold ≤ C) (hr : R C)
    (hp : PLog β₀ C) (hpos : 0 < β) (hb : β₀ ≤ β) (N : ℕ) :
    ∃ n : ℕ, N ≤ n ∧ 0 < n ∧ 4 ∣ n ∧ Wide β n ∧ GapConclusion β n := by
  obtain ⟨n,hN,hn,h4,hg⟩ :=
    at_fixed G hC G_continuous hr hp hpos hb N
  have h := (G_iff n β).mp hg
  exact ⟨n,hN,hn,h4,h,wide_gap β hn h4 h⟩

#print axioms A_uniform
#print axioms A_log
end OneSmallBox
