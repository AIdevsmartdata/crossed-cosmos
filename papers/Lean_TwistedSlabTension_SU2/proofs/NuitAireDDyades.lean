import NuitAireDCadre

set_option autoImplicit false
noncomputable section
namespace Area
set_option maxHeartbeats 480000
variable {S : Tension.Sectors} {w : Readout}

def span (u p : ℕ) := 2^(p+1) * u

lemma span_gt {u : ℕ} (h : 0 < u) (p : ℕ) : u < span u p := by
  have hp : 1 < 2^(p+1:ℕ) := one_lt_pow₀ (by decide : 1 < (2:ℕ)) (by omega)
  unfold span
  simpa only [one_mul] using Nat.mul_lt_mul_of_pos_right hp h

lemma span_step (u p : ℕ) : span u (p+1) = span (2*u) p := by
  unfold span
  rw [pow_succ 2 (p+1),Nat.mul_assoc]

lemma span_even (u p : ℕ) : Even (span u p) := by
  unfold span
  rw [pow_succ]
  exact Even.mul_right (even_two.mul_left _) _

lemma double_iter (X : ℕ → ℝ) (Y : ℝ) {u : ℕ} (hu : 0 < u) (p : ℕ)
    (step : ∀ a : ℕ, 0 < a → 2*a < span u p → X a ^ 2 ≤ X (2*a))
    (last : ∀ a : ℕ, 0 < a → 2*a = span u p → X a ^ 2 ≤ Y) :
    |X u| ^ (2^(p+1):ℕ) ≤ Y := by
  induction p generalizing u with
  | zero =>
    rw [show (2^(0+1):ℕ) = 2 by decide,sq_abs]
    exact last u hu (by simp [span])
  | succ p ih =>
    rw [span_step] at step last
    have hl := step u hu (span_gt (by omega) p)
    have hpos : 0 ≤ X (2*u) := (sq_nonneg _).trans hl
    have he := ih (by omega : 0 < 2*u) step last
    rw [abs_of_nonneg hpos] at he
    rw [pow_succ' (2:ℕ) (p+1),pow_mul,sq_abs]
    exact (pow_le_pow_left₀ (sq_nonneg _) hl _).trans he

theorem Mirrors.iterate (h : Mirrors S w) {u v : ℕ} (hu : 0 < u) (hv : 0 < v) (p q : ℕ) :
    |w u v (span u p) (span v q)| ^ (2^(p+1) * 2^(q+1) : ℕ) ≤
      4 ^ (2^(q+1) : ℕ) * (S.odd.Y (span u p) (span v q) / S.even.Y (span u p) (span v q)) := by
  obtain ⟨z,hx,hl,hy,hf⟩ := h
  have hm := span_gt hu p
  have ht := span_gt hv q
  have a := double_iter (fun a => w a v (span u p) (span v q))
    (4*z v (span u p) (span v q)) hu p
    (fun a hh ha => hx a v _ _ hh hv ht ha (span_even u p))
    (fun a hh ha => hl a v _ _ hh hv ht ha)
  have b := double_iter (fun b => z b (span u p) (span v q))
    (S.odd.Y (span u p) (span v q) / S.even.Y (span u p) (span v q)) hv q
    (fun b hh hb => hy b _ _ hh (hu.trans hm) hb (span_even v q))
    (fun b hh hb => hf b _ _ hh (hu.trans hm) hb)
  rw [pow_mul]
  have h0 := (le_abs_self (z v (span u p) (span v q)))
  have ha := a.trans (mul_le_mul_of_nonneg_left h0 (by norm_num : (0:ℝ) ≤ 4))
  refine (pow_le_pow_left₀ (by positivity) ha _).trans ?_
  rw [mul_pow]
  exact mul_le_mul_of_nonneg_left b (by positivity)

#print axioms Mirrors.iterate
end Area
