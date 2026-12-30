import NuitCoupeControle
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1600000
set_option maxRecDepth 8192

open YM.Vac.Numbers
namespace Regime

lemma threshold_wide {N x t K d : ℝ} (hx : 0 < x) (hl : 1 ≤ Real.log x)
    (ht : x ≤ t) (ht' : t ≤ d*x) (hn : x/P x ≤ N^4) (hd : K^2*d ≤ P x) :
    K ≤ N^2 * ((Real.sqrt t)⁻¹ * P t) := by
  have hp := hx.trans_le ht
  have hs : P x ≤ P t := by
    have hlog := Real.log_le_log (zero_lt_one.trans_le hl) (Real.log_le_log hx ht)
    exact Real.exp_monotone (pow_le_pow_left₀ (Real.log_nonneg hl) hlog 2)
  have he : 0 < P x := Real.exp_pos _
  have hf := he.trans_le hs
  apply le_of_pow_le_pow_left₀ (by decide : (2:ℕ) ≠ 0) (by positivity)
  rw [mul_pow,mul_pow,inv_pow,Real.sq_sqrt hp.le,← pow_mul,← mul_assoc, mul_right_comm,
    ← div_eq_mul_inv]
  apply (le_div_iff₀ hp).mpr
  calc
    _ ≤ K^2 * (d*x) := mul_le_mul_of_nonneg_left ht' (sq_nonneg _)
    _ ≤ P x * x := by rw [← mul_assoc]; exact mul_le_mul_of_nonneg_right hd hx.le
    _ = x/P x * (P x)^2 := by field_simp
    _ ≤ N^4 * (P t)^2 := mul_le_mul hn (pow_le_pow_left₀ he.le hs _) (sq_nonneg _) (by positivity)

variable {s : Sheet G81} {D : Rolls s} {θ : Protection D} {M C x : ℝ}

lemma profile_side {b k d h : ℕ} {H : History G81} {E : GasEngine H.levels H}
    (pf : Profile81 θ M C k d x b h H E) :
    x / P x ≤ ((H.S.side h 0).val:ℝ)^4 ∧
      100*(Real.log x)^2 ≤ ((H.S.side h 0).val:ℝ) := by
  have wait := pf.2.2.2.2.2.1
  have hp : (H.S.period 0).val = b := wait.period
  rw [Schedule.side,PNat.mul_coe,Nat.cast_mul,hp]
  refine ⟨?_, pf.2.2.1.trans (le_mul_of_one_le_right (Nat.cast_nonneg _)
    (by exact_mod_cast (show 1 ≤ (H.S.denominator h).val from (H.S.denominator h).property)))⟩
  have hden : (H.S.denominator h).val = (D.L s.first).val^h :=
    wait.initial.denominator h (Nat.le_succ h)
  rw [hden,Nat.cast_pow]
  exact pf.2.2.2.2.1.1

end Regime
end Disk.Engine
