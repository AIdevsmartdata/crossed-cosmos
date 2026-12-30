import YM.RG.History
/-! An integer interval for all local chart arguments at once. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open YM YM.Lattice

theorem limits_ready (δ : ℝ) (hd : 0 < δ) :
    ∃ (ρ : ℝ) (N : ℕ), 0 < ρ ∧ ∀ (n : Side) (m : ℕ),
      N ≤ n.val → (m:ℝ) ≤ ρ*n.val →
      12000 < n.val ∧ 10000*(m+10) ≤ n.val ∧ 3*((m+10:ℕ):ℝ)/n.val < δ := by
  let ρ := min (1/20000) (δ/12)
  have hp : 0 < ρ := lt_min (by norm_num) (by positivity)
  obtain ⟨N,hN⟩ := exists_nat_gt (10/ρ)
  refine ⟨ρ,max 12001 N,hp,?_⟩
  intro n m hn hm
  obtain ⟨hb,hn'⟩ := max_le_iff.mp hn
  have hn0 : (0:ℝ) < n.val := by exact_mod_cast n.property
  have he : 10 < ρ * n.val := by
    rw [mul_comm]
    exact (div_lt_iff₀ hp).mp (hN.trans_le (Nat.cast_le.mpr hn'))
  have hc : ρ*n.val ≤ 1/20000*(n.val:ℝ) :=
    mul_le_mul_of_nonneg_right (min_le_left _ _) hn0.le
  have hd' : ρ*n.val ≤ δ/12*(n.val:ℝ) :=
    mul_le_mul_of_nonneg_right (min_le_right _ _) hn0.le
  refine ⟨hb,?_,?_⟩
  · have hh : 10000*((m:ℝ)+10) ≤ (n.val:ℝ) := by linarith only [hm,he,hc]
    exact_mod_cast hh
  · apply (div_lt_iff₀ hn0).mpr
    push_cast
    linarith only [hm,he,hd']

#print axioms limits_ready
end Disk.Quat.Frame
