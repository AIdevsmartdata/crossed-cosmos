import NuitLargeDTable
import NuitLargeANorm

/-! Continuation by an entire N from the last 3N time slices. -/
set_option autoImplicit false
noncomputable section
namespace Tension.After
open Filter
open scoped Topology
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

variable {N M a k h L : ℕ} {S : Sectors} {C ε η : ℝ}

theorem diff_tail (hm : 1 ≤ M) (ha : 1 ≤ a) (k h : ℕ) :
    |diff h (F S M) k (a+2*k*h)| ≤ (4/27:ℝ)^k * Z S M a := by
  obtain ⟨u,v,f,g,hu,hv,ht⟩ := spectra S hm
  have he (k t : ℕ) (hp : 1 ≤ t) :
      diff h (F S M) k t = diff h (fun i => f i - g i) k t := by
    induction k generalizing t with
    | zero => exact (ht t hp).2.2.1.symm
    | succ k ih => rw [diff,diff,ih (t+h) (by omega),ih t hp]
  rw [he _ _ (by omega),diff_sub,← (ht a ha).2.2.2,mul_add]
  exact (abs_sub _ _).trans (add_le_add
    (diff_upper hu (fun t hp => (ht t hp).1) ha k h)
    (diff_upper hv (fun t hp => (ht t hp).2.1) ha k h))

def Band (S : Sectors) (M N L : ℕ) (η : ℝ) : Prop :=
  ∀ t : ℕ, Even t → 6*N ≤ t → t ≤ L → |F S M t| ≤ η

lemma step_exists (hk : 1 ≤ k) (hn : 4*k ≤ N) :
    ∃ h : ℕ, Even h ∧ N ≤ k*h ∧ 2*(k*h) ≤ 3*N := by
  let q := N / (2*k)
  have he : N = N % (2*k) + 2*k*q := (Nat.mod_add_div N (2*k)).symm
  have hl := Nat.mod_lt N (show 0 < 2*k by omega)
  refine ⟨2*(q+1),even_two_mul _,?_⟩
  rw [show k*(2*(q+1)) = 2*k*q + 2*k by ring]
  omega

theorem band_step (hM : 1 ≤ M) (_hn : 1 ≤ N) (hz : ∀ t, 3*N ≤ t → Z S M t ≤ C)
    (hc : 0 ≤ C) (hL : 9*N ≤ L) (hk : 1 ≤ k) (hkn : 4*k ≤ N)
    (hη : 0 < η) (hcost : (8:ℝ)^k * η + (16/27:ℝ)^k * C ≤ ε)
    (hi : Band S M N L η) : Band S M N (L+N) ε := by
  intro t het hl ht
  by_cases htl : t ≤ L
  · have h₀ : η ≤ 8^k * η := le_mul_of_one_le_left hη.le (one_le_pow₀ (by norm_num))
    exact (hi t het hl htl).trans (h₀.trans
      ((le_add_of_nonneg_right (by positivity)).trans hcost))
  obtain ⟨h,hh,lo,up⟩ := step_exists hk hkn
  let a := t - 2*k*h
  have htk : t = a + 2*k*h := by unfold a; rw [Nat.mul_assoc]; omega
  have ha : 3*N + 2*k*h ≤ a := by rw [Nat.mul_assoc] at *; omega
  have he : Even a := by
    rw [Nat.even_iff] at het ⊢
    rw [Nat.mul_assoc] at htk
    omega
  have hp : ∀ i < k, |F S M (a+i*h)| ≤ η := by
    intro i hi'
    have hlt : i*h ≤ k*h := Nat.mul_le_mul_right h hi'.le
    apply hi _ (he.add (hh.mul_left i))
    · rw [Nat.mul_assoc] at htk; omega
    · rw [Nat.mul_assoc] at htk; omega
  have hq (j : ℕ) : |diff h (F S M) k (a+j*h)| ≤ (4/27:ℝ)^k * C := by
    let u := a + j*h - 2*k*h
    have hu : 3*N ≤ u := by unfold u; omega
    rw [show a+j*h = u + 2*k*h by unfold u; omega]
    exact (diff_tail hM (by omega : 1 ≤ u) k h).trans
      (mul_le_mul_of_nonneg_left (hz u hu) (by positivity))
  rw [htk]
  exact (forward hη.le hc hp hq).trans hcost

end Tension.After
