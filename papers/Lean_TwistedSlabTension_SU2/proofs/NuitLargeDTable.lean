import NuitLargeDDiff

/-! Pascal propagation from the two boundaries of a difference table. -/
set_option autoImplicit false
noncomputable section
namespace Tension.After
open Filter
open scoped Topology
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

variable {f g : ℕ → ℝ} {a h k : ℕ} {ε C : ℝ}

lemma table (he : 0 ≤ ε) (hc : 0 ≤ C)
    (h₀ : ∀ i < k, |f (a+i*h)| ≤ ε)
    (hk : ∀ j, |diff h f k (a+j*h)| ≤ C) (i j : ℕ) (hi : i ≤ k) :
    |diff h f i (a+j*h)| ≤ 2^j * (2^k * ε + C) := by
  induction j generalizing i with
  | zero =>
    simp only [zero_mul,add_zero,pow_zero,one_mul]
    rcases hi.eq_or_lt with rfl|hil
    · simpa only [zero_mul,add_zero] using
        (hk 0).trans (le_add_of_nonneg_left (mul_nonneg (by positivity) he))
    exact (diff_small (k:=i) (fun j hj => h₀ j (hj.trans_lt hil))).trans
      ((mul_le_mul_of_nonneg_right (pow_le_pow_right₀ (by norm_num : (1:ℝ) ≤ 2) hi) he).trans
        (le_add_of_nonneg_right hc))
  | succ j ih =>
    rcases hi.eq_or_lt with rfl|hil
    · exact (hk _).trans ((le_add_of_nonneg_left (by positivity : 0 ≤ (2:ℝ)^i * ε)).trans
        (le_mul_of_one_le_left (by positivity) (one_le_pow₀ (by norm_num))))
    have heq : diff h f i (a+(j+1)*h) =
        diff h f (i+1) (a+j*h) + diff h f i (a+j*h) := by
      rw [diff,sub_add_cancel,show a+(j+1)*h = a+j*h+h by ring]
    rw [heq,pow_succ]
    exact (abs_add_le _ _).trans (by linarith only [ih i hi,ih (i+1) hil])

theorem forward (he : 0 ≤ ε) (hc : 0 ≤ C)
    (h₀ : ∀ i < k, |f (a+i*h)| ≤ ε)
    (hk : ∀ j, |diff h f k (a+j*h)| ≤ (4/27:ℝ)^k * C) :
    |f (a+2*k*h)| ≤ (8:ℝ)^k * ε + (16/27:ℝ)^k * C := by
  have ht := table he (mul_nonneg (by positivity) hc) h₀ hk 0 (2*k) (Nat.zero_le _)
  rw [diff, pow_mul, mul_add,←mul_assoc, ←mul_pow,←mul_assoc,←mul_pow] at ht
  norm_num at ht
  exact ht

theorem order (C ε : ℝ) (hc : 0 < C) (he : 0 < ε) :
    ∃ k : ℕ, 1 ≤ k ∧ ∃ η : ℝ, 0 < η ∧ (8:ℝ)^k * η + (16/27:ℝ)^k * C ≤ ε := by
  obtain ⟨k,hk⟩ := exists_pow_lt_of_lt_one (show 0 < (ε/2)/C by positivity)
    (show (16/27:ℝ) < 1 by norm_num)
  refine ⟨k+1,by omega,ε/2/8^(k+1),by positivity,?_⟩
  have hx := (lt_div_iff₀ hc).mp hk
  rw [mul_div_cancel₀ _ (by positivity : (8:ℝ)^(k+1) ≠ 0),pow_succ]
  linarith only [hx,he]
end Tension.After
