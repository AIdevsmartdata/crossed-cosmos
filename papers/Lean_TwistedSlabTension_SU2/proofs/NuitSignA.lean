import Sectors
import YM.Copies.Familles

/-! Identification of a genuine leading eigenvalue from the power traces.
A single tail bound then controls every other basis vector. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
set_option maxHeartbeats 600000

variable {I : Type} {x : I → ℝ} {M : ℕ} {S : Sector}

private lemma radius_le {a b C : ℝ} (hb : 0 < b) (hc : 1 ≤ C)
    (h : ∀ t : ℕ, 1 ≤ t → a ^ t ≤ b ^ t * C) : a ≤ b := by
  by_contra! hlt
  obtain ⟨k,hk⟩ := pow_unbounded_of_one_lt C ((one_lt_div hb).mpr hlt)
  have ht : 1 ≤ k := by
    by_contra! h0
    rw [show k = 0 by omega,pow_zero] at hk
    exact (not_lt.mpr hc) hk
  rw [div_pow] at hk
  exact (not_lt.mpr ((div_le_iff₀ (pow_pos hb k)).mpr (by rw [mul_comm]; exact h k ht))) hk

theorem leading (hm : 1 ≤ M) (hx : ∀ i, 0 ≤ x i)
    (hs : ∀ t, 1 ≤ t → HasSum (fun i => x i ^ t) (S.Y M t)) :
    ∃ j, x j = S.top M ∧ ∀ i, x i ≤ x j := by
  have h1 := hs 1 le_rfl
  simp only [pow_one] at h1
  obtain ⟨j,hj,hmax⟩ := YM.Copies.exists_top hx h1 (S.Y_pos hm le_rfl)
  refine ⟨j, le_antisymm ?_ ?_, hmax⟩
  · apply radius_le (S.top_pos M hm) (le_add_of_nonneg_right (a := 1) (S.r_nonneg hm le_rfl))
    intro t ht
    have hu := le_hasSum (hs t ht) j fun i _ => pow_nonneg (hx i) t
    rw [S.form M t hm ht] at hu
    exact hu.trans (mul_le_mul_of_nonneg_left (add_le_add le_rfl (S.anti hm le_rfl ht))
      (pow_pos (S.top_pos M hm) t).le)
  · have hc : 1 ≤ S.Y M 1 / x j := (one_le_div hj).mpr (le_hasSum h1 j fun i _ => hx i)
    refine radius_le hj hc fun t ht => (S.Y_low hm ht).trans ?_
    have h := (h1.div_const (x j)).mul_left (x j ^ t)
    refine hasSum_le (fun i => ?_) (hs t ht) h
    obtain ⟨s,rfl⟩ : ∃ s, t = s+1 := ⟨t-1,by omega⟩
    rw [pow_succ,pow_succ,mul_assoc,mul_div_cancel₀ _ hj.ne']
    exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (hx i) (hmax i) s) (hx i)

theorem leading_separated (hm : 1 ≤ M) (hx : ∀ i, 0 ≤ x i)
    (hs : ∀ t, 1 ≤ t → HasSum (fun i => x i ^ t) (S.Y M t))
    {r : ℝ} (hr : 0 ≤ r) (ht : S.r M M ≤ r ^ M) :
    ∃ j, x j = S.top M ∧ ∀ i, i ≠ j → x i ≤ S.top M * r := by
  classical
  obtain ⟨j,hj,-⟩ := leading hm hx hs
  refine ⟨j,hj,fun i hi => ?_⟩
  have hsum := hasSum_ite_sub_hasSum (hs M hm) j
  have hu := le_hasSum hsum i fun k _ => by
    by_cases h : k = j
    · simp [h]
    · simpa [h] using pow_nonneg (hx k) M
  simp only [if_neg hi,hj,S.form M M hm hm] at hu
  by_contra! hlo
  have hw : (S.top M * r)^M < x i^M := pow_lt_pow_left₀ hlo (mul_nonneg (S.top_pos M hm).le hr) (by omega)
  rw [mul_pow] at hw
  linarith only [hu,hw,mul_le_mul_of_nonneg_left ht (pow_pos (S.top_pos M hm) M).le]

#print axioms leading_separated
end Tension.Detect
