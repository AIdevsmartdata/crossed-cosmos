import Sectors

/-! Continuation of signed moments using finite differences. -/
set_option autoImplicit false
noncomputable section
namespace Tension.After
open Filter
open scoped Topology
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

def diff (h : ℕ) (f : ℕ → ℝ) : ℕ → ℕ → ℝ
  | 0, t => f t
  | k+1, t => diff h f k (t+h) - diff h f k t

variable {f g : ℕ → ℝ} {a h k : ℕ} {ε : ℝ}

lemma diff_sub (h k a : ℕ) :
    diff h (fun i => f i - g i) k a = diff h f k a - diff h g k a := by
  induction k generalizing a with
  | zero => rfl
  | succ k ih => simp only [diff,ih]; ring

lemma diff_small (hh : ∀ i ≤ k, |f (a+i*h)| ≤ ε) :
    |diff h f k a| ≤ 2^k * ε := by
  induction k generalizing a with
  | zero => simpa [diff] using hh 0 le_rfl
  | succ k ih =>
    rw [diff,pow_succ]
    have h₁ := ih (a := a+h) fun i hi => by
      rw [show a+h+i*h = a+(i+1)*h by ring]; exact hh (i+1) (by omega)
    have h₂ := ih (a := a) fun i hi => hh i (by omega)
    exact (abs_sub _ _).trans (by linarith)

lemma diff_sum {u : ℕ → ℝ}
    (hs : ∀ t, 1 ≤ t → HasSum (fun i => u i ^ t) (f t)) (ha : 1 ≤ a) (k h : ℕ) :
    HasSum (fun i => u i ^ a * (u i ^ h - 1)^k) (diff h f k a) := by
  induction k generalizing a with
  | zero => simpa [diff] using hs a ha
  | succ k ih =>
    rw [diff]
    rw [show (fun i => u i ^ a * (u i ^ h - 1)^(k+1)) =
          (fun i => u i ^ (a+h) * (u i ^ h - 1)^k - u i ^ a * (u i ^ h - 1)^k) from by
          funext i; rw [pow_add,pow_succ]; ring]
    exact (ih (a:=a+h) (by omega)).sub (ih ha)

lemma diff_upper {u : ℕ → ℝ} (hb : ∀ i, u i ∈ Set.Icc (0:ℝ) 1)
    (hs : ∀ t, 1 ≤ t → HasSum (fun i => u i ^ t) (f t)) (ha : 1 ≤ a) (k h : ℕ) :
    |diff h f k (a+2*k*h)| ≤ (4/27:ℝ)^k * f a := by
  have hb' (i : ℕ) : |u i ^ (a+2*k*h) * (u i ^ h - 1)^k| ≤ (4/27:ℝ)^k * u i^a := by
    obtain ⟨hu,hv⟩ := hb i
    have hw : u i ^ h ≤ 1 := pow_le_one₀ hu hv
    rw [pow_add,mul_assoc,show 2*k*h = h*2*k by ring,pow_mul,pow_mul,←mul_pow,abs_mul,
      abs_of_nonneg (pow_nonneg hu a),abs_pow,mul_comm _ (u i ^ a)]
    apply mul_le_mul_of_nonneg_left _ (pow_nonneg hu a)
    apply pow_le_pow_left₀ (abs_nonneg _)
    rw [abs_of_nonpos (mul_nonpos_of_nonneg_of_nonpos (sq_nonneg _) (by linarith))]
    nlinarith [mul_nonneg (sq_nonneg (u i ^ h - 2/3)) (add_nonneg (pow_nonneg hu h) (by norm_num : (0:ℝ) ≤ 1/3))]
  have he := diff_sum hs (a:=a+2*k*h) (by omega) k h
  have ht := (hs a ha).mul_left ((4/27:ℝ)^k)
  refine abs_le.mpr ⟨hasSum_le ?_ ht.neg he, hasSum_le ?_ he ht⟩
  · intro i
    exact (abs_le.mp (hb' i)).1
  · intro i
    exact (abs_le.mp (hb' i)).2

end Tension.After

