import Sectors

/-!
Sharp conversion of the cubic trace quotient to a relative tail.
Trace symmetry transmits the quotient to an interval of lengths using
only integer powers.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sector
set_option maxHeartbeats 650000

variable (S : Sector) {n M d : ℕ}

lemma pair_cube {x : ℝ} (hn : 1 ≤ n) (hm : 1 ≤ M) (hx : x ≤ 0.01) (hx₀ : 0 ≤ x)
    (h : S.Y M n ^ 3 ≤ (1+3*x)*S.Y M (3*n)) : S.r M n ≤ x := by
  have hp := S.r_nonneg hm hn
  have he : (1+S.r M n)^3 ≤ (1+3*x)*(1+S.r M (3*n)) := by
    rw [S.form M n hm hn,S.form M (3*n) hm (by omega),mul_pow,← pow_mul,
      Nat.mul_comm n 3,mul_left_comm (1+3*x)] at h
    exact le_of_mul_le_mul_left h (pow_pos (S.top_pos M hm) _)
  have hl : S.r M n < 1 := by
    have hu := he.trans (mul_le_mul_of_nonneg_left
      (add_le_add le_rfl (S.anti hm hn (show n ≤ 3*n by omega))) (by positivity))
    rw [pow_succ] at hu
    have hv := le_of_mul_le_mul_right hu (by linarith : 0 < 1 + S.r M n)
    by_contra! h'
    nlinarith only [hv,hx,h']
  have hu := he.trans (mul_le_mul_of_nonneg_left
    (add_le_add le_rfl (S.cube hm hn)) (by positivity))
  have hs : (1+3*S.r M n)*(1+S.r M n^3) ≤ (1+S.r M n)^3 := by
    nlinarith only [mul_nonneg (sq_nonneg (S.r M n))
      (sub_nonneg.mpr (show S.r M n ^ 2 ≤ 1 by nlinarith only [hp,hl]))]
  have hw := le_of_mul_le_mul_right (hs.trans hu) (by positivity : 0 < 1 + S.r M n^3)
  linarith only [hw]

lemma pair_transport (hn : 1 ≤ n) (hM : 3*n ≤ M) (hM' : M ≤ d*n) :
    S.Y M n ^ 3 ≤ (1+S.r (3*n) n)^d * S.Y M (3*n) := by
  have hl : 1 ≤ 3*n := by omega
  have hm := hl.trans hM
  have hp := S.r_nonneg hl hn
  have hv := S.top_pos (3*n) hl
  have hy := S.Y_pos hm hl
  apply le_of_pow_le_pow_left₀ (show n ≠ 0 by omega) (by positivity)
  rw [← pow_mul,mul_pow,← pow_mul,S.sym M n hm hn,S.sym M (3*n) hm hl]
  refine (S.norm hn hl hM).trans ?_
  rw [S.sym n (3*n) hn hl,S.form (3*n) n hl hn,mul_pow,← pow_mul,Nat.mul_comm n M,
    pow_mul,mul_comm]
  exact mul_le_mul (pow_le_pow_right₀ (le_add_of_nonneg_right hp) hM')
    (pow_le_pow_left₀ (pow_pos hv M).le (S.Y_low hl hm) n)
    (by positivity) (by positivity)

lemma pair_shift (hn : 1 ≤ n) (hm : 1 ≤ M) {q : ℝ}
    (h : ∀ i, S.rel M i ^ d ≤ q) :
    S.r M (n+d) ≤ S.r M n * q := by
  refine hasSum_le (fun i => ?_) (S.tail M (n+d) hm (by omega))
    ((S.tail M n hm hn).mul_right q)
  rw [pow_add]
  exact mul_le_mul_of_nonneg_left (h i) (pow_nonneg (S.bounded M i hm).1 _)

#print axioms pair_cube
#print axioms pair_transport
end Tension.Sector
