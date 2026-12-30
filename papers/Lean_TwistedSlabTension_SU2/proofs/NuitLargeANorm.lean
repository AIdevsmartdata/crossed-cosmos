import Sectors

/-! Spectral moments on the common scale of the top even eigenvalue.
The trace ordering at every positive integer time bounds the odd radius
by this same number. -/
set_option autoImplicit false
noncomputable section
namespace Tension.After

def F (S : Sectors) (M t : ℕ) :=
  (S.even.Y M t - S.odd.Y M t) / S.even.top M ^ t

def Z (S : Sectors) (M t : ℕ) := S.Z M t / S.even.top M ^ t

variable (S : Sectors) {M t : ℕ}

lemma one_le_Z (hm : 1 ≤ M) (ht : 1 ≤ t) : 1 ≤ Z S M t :=
  (one_le_div (pow_pos (S.even.top_pos M hm) t)).mpr
    ((S.even.Y_low hm ht).trans (le_add_of_nonneg_right (S.odd.Y_pos hm ht).le))

lemma F_nonneg (hm : 1 ≤ M) (ht : 1 ≤ t) : 0 ≤ F S M t :=
  div_nonneg (sub_nonneg.mpr (S.lt M t hm ht).le) (pow_pos (S.even.top_pos M hm) t).le

lemma F_eq (hm : 1 ≤ M) (ht : 1 ≤ t) : F S M t = S.R M t * Z S M t := by
  have hp : 0 < S.Z M t := add_pos (S.even.Y_pos hm ht) (S.odd.Y_pos hm ht)
  rw [F,Sectors.R,Z,← mul_div_assoc,div_mul_cancel₀ _ hp.ne']

lemma R_le_F (hm : 1 ≤ M) (ht : 1 ≤ t) : S.R M t ≤ F S M t := by
  rw [F_eq S hm ht]
  exact le_mul_of_one_le_right (div_nonneg (sub_nonneg.mpr (S.lt M t hm ht).le)
    (add_pos (S.even.Y_pos hm ht) (S.odd.Y_pos hm ht)).le) (one_le_Z S hm ht)

lemma odd_le_top (hm : 1 ≤ M) : S.odd.top M ≤ S.even.top M := by
  have hp := S.even.top_pos M hm
  by_contra! h
  obtain ⟨k,hk⟩ := pow_unbounded_of_one_lt (1 + S.even.r M 1) ((one_lt_div hp).mpr h)
  have ht : 1 ≤ k := by
    by_contra! h0
    rw [show k = 0 by omega,pow_zero] at hk
    linarith [S.even.r_nonneg hm (le_refl 1)]
  have he := (S.odd.Y_low hm ht).trans_lt (S.lt M k hm ht)
  rw [S.even.form M k hm ht,mul_comm] at he
  rw [div_pow] at hk
  exact (not_le_of_gt hk) (((div_lt_iff₀ (pow_pos hp k)).mpr he).le.trans
    (add_le_add le_rfl (S.even.anti hm (le_refl 1) ht)))

private def values (E : Sector) (M : ℕ) : ℕ → ℝ
  | 0 => 1
  | i+1 => E.rel M i

private lemma normalized (E : Sector) (hm : 1 ≤ M) (he : E.top M ≤ S.even.top M) :
    ∃ u : ℕ → ℝ, (∀ i, u i ∈ Set.Icc (0:ℝ) 1) ∧ ∀ t, 1 ≤ t →
      HasSum (fun i => u i ^ t) (E.Y M t / S.even.top M ^ t) := by
  let a := E.top M / S.even.top M
  have hp := S.even.top_pos M hm
  have ha : 0 ≤ a := (div_pos (E.top_pos M hm) hp).le
  have hb : a ≤ 1 := (div_le_one hp).mpr he
  refine ⟨fun i => a * values E M i,fun i => ?_,fun t ht => ?_⟩
  · have hi : values E M i ∈ Set.Icc (0:ℝ) 1 := by
      cases i with
      | zero => exact ⟨zero_le_one,le_rfl⟩
      | succ i => exact E.bounded M i hm
    exact ⟨mul_nonneg ha hi.1,(mul_le_of_le_one_right ha hi.2).trans hb⟩
  have hv : HasSum (fun i => values E M i ^ t) (1 + E.r M t) := by
    rw [← hasSum_nat_add_iff' 1]
    simp only [Finset.sum_range_one,values,one_pow,add_sub_cancel_left]
    exact E.tail M t hm ht
  simp_rw [mul_pow]
  rw [E.form M t hm ht, mul_div_right_comm, ← div_pow]
  exact hv.mul_left (a^t)

theorem spectra (hm : 1 ≤ M) :
    ∃ u v f g : ℕ → ℝ, (∀ i, u i ∈ Set.Icc (0:ℝ) 1) ∧
      (∀ i, v i ∈ Set.Icc (0:ℝ) 1) ∧ ∀ t, 1 ≤ t →
      HasSum (fun i => u i ^ t) (f t) ∧ HasSum (fun i => v i ^ t) (g t) ∧
      f t - g t = F S M t ∧ f t + g t = Z S M t := by
  obtain ⟨u,hu,hu'⟩ := normalized S S.even hm le_rfl
  obtain ⟨v,hv,hv'⟩ := normalized S S.odd hm (odd_le_top S hm)
  exact ⟨u,v,fun t => S.even.Y M t / S.even.top M ^ t,
    fun t => S.odd.Y M t / S.even.top M ^ t,hu,hv,fun t ht =>
      ⟨hu' t ht,hv' t ht,(sub_div ..).symm,(add_div ..).symm⟩⟩

#print axioms spectra
end Tension.After
