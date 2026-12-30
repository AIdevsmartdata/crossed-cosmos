import Sectors

set_option autoImplicit false
noncomputable section

namespace Tension
open Filter
open scoped Topology

/-- Symmetry moves the power norm inequality to the width variable.
The logarithmic error at the smaller width is bounded independently of
the height, so a sufficiently large height rules out any increase. -/
private theorem slope_anti (S : Sector) {m n : ℕ} (hm : 1 ≤ m) (hmn : m ≤ n) :
    Real.log (S.top n) / (n : ℝ) ≤ Real.log (S.top m) / (m : ℝ) := by
  have hn := hm.trans hmn
  have mp : (0 : ℝ) < m := by exact_mod_cast (show 0 < m from hm)
  have np : (0 : ℝ) < n := by exact_mod_cast (show 0 < n from hn)
  apply (div_le_div_iff₀ np mp).2
  by_contra! h
  have hd := sub_pos.mpr h
  obtain ⟨k, hk⟩ := exists_nat_gt
    ((n : ℝ) * Real.log (1 + S.r m 1) /
      (Real.log (S.top n) * (m : ℝ) - Real.log (S.top m) * (n : ℝ)))
  let t := k + 1
  have ht : 1 ≤ t := Nat.succ_pos k
  have hkt : (k : ℝ) ≤ t := by exact_mod_cast (Nat.le_succ k)
  have hlarge := (div_lt_iff₀ hd).1 (hk.trans_le hkt)
  have hnorm := S.norm ht hm hmn
  rw [S.sym t n ht hn, S.sym t m ht hm] at hnorm
  have hpow : (S.top n ^ t) ^ m ≤ (S.top m ^ t * (1 + S.r m 1)) ^ n := by
    calc
      _ ≤ S.Y n t ^ m := pow_le_pow_left₀ (pow_pos (S.top_pos n hn) t).le
        (S.Y_low hn ht) m
      _ ≤ S.Y m t ^ n := hnorm
      _ ≤ _ := by
        apply pow_le_pow_left₀ (S.Y_pos hm ht).le
        rw [S.form m t hm ht]
        exact mul_le_mul_of_nonneg_left (add_le_add le_rfl (S.anti hm (le_refl 1) ht))
          (pow_pos (S.top_pos m hm) t).le
  have hr : 0 < 1 + S.r m 1 := by linarith [S.r_nonneg hm (le_refl 1)]
  have hl := Real.log_le_log (pow_pos (pow_pos (S.top_pos n hn) t) m) hpow
  rw [Real.log_pow, Real.log_pow, Real.log_pow,
    Real.log_mul (pow_pos (S.top_pos m hm) t).ne' hr.ne', Real.log_pow] at hl
  linarith only [hl, hlarge]

/-- At height two the trace is at most the radius times the trace at
height one. The transposed rectangle gives a uniform lower bound. -/
private theorem slope_lower (S : Sector) {m : ℕ} (hm : 1 ≤ m) :
    Real.log (S.top 2) - Real.log (S.Y 1 1) ≤ Real.log (S.top m) / (m : ℝ) := by
  have h2 : 1 ≤ (2 : ℕ) := by decide
  have h1 : S.Y 1 m ≤ S.Y 1 1 ^ m := by
    simpa only [pow_one] using S.norm (le_refl 1) (le_refl 1) hm
  have hpow : S.top 2 ^ m ≤ S.top m * S.Y 1 1 ^ m := by
    calc
      _ ≤ S.Y 2 m := S.Y_low h2 hm
      _ = S.Y m 2 := S.sym 2 m h2 hm
      _ ≤ S.top m * S.Y m 1 := by
        rw [S.form m 2 hm h2, S.form m 1 hm le_rfl, pow_one, ← mul_assoc, ← sq]
        exact mul_le_mul_of_nonneg_left (add_le_add le_rfl (S.anti hm (le_refl 1) h2))
          (sq_nonneg _)
      _ ≤ _ := by
        rw [S.sym m 1 hm le_rfl]
        exact mul_le_mul_of_nonneg_left h1 (S.top_pos m hm).le
  have hl := Real.log_le_log (pow_pos (S.top_pos 2 h2) m) hpow
  rw [Real.log_pow, Real.log_mul (S.top_pos m hm).ne'
    (pow_pos (S.Y_pos (le_refl 1) (le_refl 1)) m).ne', Real.log_pow] at hl
  apply (le_div_iff₀ (show (0 : ℝ) < m by exact_mod_cast (show 0 < m from hm))).2
  linarith only [hl]

theorem Sector.slope (S : Sector) :
    ∃ f : ℝ, (∀ M : ℕ, 1 ≤ M → (M : ℝ) * f ≤ Real.log (S.top M)) ∧
      Tendsto (fun M : ℕ => Real.log (S.top M) / (M : ℝ)) atTop (𝓝 f) := by
  let a := fun M : ℕ => Real.log (S.top M) / (M : ℝ)
  let A := a '' Set.Ici 1
  have hne : A.Nonempty := ⟨a 1, 1, Set.mem_Ici.mpr (le_refl 1), rfl⟩
  have hb : BddBelow A := by
    refine ⟨Real.log (S.top 2) - Real.log (S.Y 1 1), ?_⟩
    rintro _ ⟨m, hm, rfl⟩
    exact slope_lower S hm
  have hlo (m : ℕ) (hm : 1 ≤ m) : sInf A ≤ a m := csInf_le hb ⟨m, hm, rfl⟩
  refine ⟨sInf A, ?_, tendsto_order.2 ⟨?_, ?_⟩⟩
  · intro m hm
    have mp : (0 : ℝ) < m := by exact_mod_cast (show 0 < m from hm)
    rw [mul_comm]
    exact (le_div_iff₀ mp).1 (hlo m hm)
  · intro b h
    filter_upwards [eventually_ge_atTop 1] with m hm
    exact h.trans_le (hlo m hm)
  · intro b h
    have hex : ∃ m : ℕ, 1 ≤ m ∧ a m < b := by
      by_contra! hnone
      apply h.not_ge
      apply le_csInf hne
      rintro _ ⟨m, hm, rfl⟩
      exact hnone m hm
    obtain ⟨m, hm, hmb⟩ := hex
    filter_upwards [eventually_ge_atTop m] with n hn
    exact (slope_anti S hm hn).trans_lt hmb

end Tension
