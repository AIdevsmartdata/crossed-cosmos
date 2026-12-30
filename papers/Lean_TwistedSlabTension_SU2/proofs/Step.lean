import Sectors
import Marks

set_option autoImplicit false

namespace Tension

def Budget (S : Sectors) {N k : ℕ} {Lstar : ℝ} (D : Bands S N k Lstar)
    (M t : ℕ) (z : ℝ) : Prop :=
  16 * D.Q M t ≤ Real.exp (-((k : ℝ)*z)) * S.even.Y M t ^ k

namespace Budget

variable {S : Sectors} {N k M t w : ℕ} {Lstar H ρ z y : ℝ} {D : Bands S N k Lstar}

private theorem transport {E : Sector} {Q : ℕ → ℝ}
    (C : Moment N (E.top M ^ k) Q) (hm : 1 ≤ M) (ht : 1 ≤ t)
    (hv : N ≤ t) (hw : t ≤ w) (hc : E.r M t ≤ z-y)
    (h : 16 * Q t ≤ Real.exp (-((k : ℝ)*z)) * E.Y M t ^ k) :
    16 * Q w ≤ Real.exp (-((k : ℝ)*y)) * E.Y M w ^ k := by
  have hp := E.top_pos M hm
  have hr : 1 + E.r M t ≤ Real.exp (z-y) := by
    rw [add_comm]
    exact (Real.add_one_le_exp _).trans (Real.exp_le_exp.mpr hc)
  have he : Real.exp (-((k : ℝ)*z)) * (1 + E.r M t)^k ≤
      Real.exp (-((k : ℝ)*y)) := by
    calc
      _ ≤ Real.exp (-((k : ℝ)*z)) * Real.exp (z-y)^k :=
        mul_le_mul_of_nonneg_left
          (pow_le_pow_left₀ (add_nonneg zero_le_one (E.r_nonneg hm ht)) hr k)
          (Real.exp_pos _).le
      _ = _ := by rw [← Real.exp_nat_mul, ← Real.exp_add]; congr 1; ring
  calc
    16 * Q w ≤ 16 * ((E.top M ^ k)^(w-t) * Q t) :=
      mul_le_mul_of_nonneg_left (C.step hv hw) (by norm_num)
    _ = (E.top M ^ k)^(w-t) * (16 * Q t) := mul_left_comm _ _ _
    _ ≤ (E.top M ^ k)^(w-t) * (Real.exp (-((k : ℝ)*z)) * E.Y M t ^ k) :=
      mul_le_mul_of_nonneg_left h (pow_nonneg (pow_nonneg hp.le _) _)
    _ = (Real.exp (-((k : ℝ)*z)) * (1 + E.r M t)^k) * (E.top M ^ w)^k := by
      rw [E.form M t hm ht, mul_pow, ← pow_mul, Nat.mul_comm k (w-t), pow_mul,
        show E.top M ^ w = E.top M ^ (w-t) * E.top M ^ t by
          rw [← pow_add, Nat.sub_add_cancel hw], mul_pow]
      ring
    _ ≤ _ := mul_le_mul he (pow_le_pow_left₀ (pow_nonneg hp.le _) (E.Y_low hm (ht.trans hw)) k)
      (pow_nonneg (pow_nonneg hp.le _) _) (Real.exp_pos _).le

theorem time (h : Budget S D M t z) (htest : Test S N k Lstar H ρ D)
    (hm : N ≤ M) (ht : N ≤ t) (hw : t ≤ w) (hc : S.even.r M t ≤ z-y) :
    Budget S D M w y :=
  transport (E := S.even) (M := M) (D.other M hm)
    (htest.size.trans hm) (htest.size.trans ht) ht hw hc h

theorem space (h : Budget S D M t z) (htest : Test S N k Lstar H ρ D)
    (hm : N ≤ M) (ht : N ≤ t) (hw : M ≤ w) (hc : S.even.r t M ≤ z-y) :
    Budget S D w t y := by
  have hm' := htest.size.trans hm
  have ht' := htest.size.trans ht
  unfold Budget at h ⊢
  rw [S.even.sym M t hm' ht'] at h
  rw [S.even.sym w t (hm'.trans hw) ht']
  exact transport (E := S.even) (M := t) (D.space t ht).toMoment ht' hm' hm hw hc h

theorem price (h : Budget S D M t z) (htest : Test S N k Lstar H ρ D)
    (hm : N ≤ M) (ht : N ≤ t) (hz : 0 ≤ z) : ρ ≤ S.R M t := by
  have hm' := htest.size.trans hm
  have ht' := htest.size.trans ht
  have he := S.even.Y_pos hm' ht'
  have ho := S.odd.Y_pos hm' ht'
  have hZ : 0 < S.Z M t := add_pos he ho
  have hQ : D.Q M t / S.Z M t ^ k ≤ 1/16 := by
    apply (div_le_iff₀ (pow_pos hZ k)).mpr
    have hex : Real.exp (-((k : ℝ)*z)) ≤ 1 :=
      Real.exp_le_one_iff.mpr (neg_nonpos.mpr (mul_nonneg (Nat.cast_nonneg _) hz))
    have hY : S.even.Y M t ^ k ≤ S.Z M t ^ k :=
      pow_le_pow_left₀ he.le (le_add_of_nonneg_right ho.le) k
    unfold Budget at h
    linarith only [h, mul_le_mul_of_nonneg_right hex (pow_nonneg he.le k), hY]
  have hA : -(1/2 : ℝ) ≤ D.A M t / S.Z M t ^ k := by
    by_contra! hlt
    have hpow := pow_lt_pow_left₀ (neg_lt_neg hlt) (by norm_num) (by decide : (4 : ℕ) ≠ 0)
    linarith only [hpow, (D.schwarz htest.div hm ht hZ).trans hQ]
  have hR : 0 < S.R M t := div_pos (sub_pos.mpr (S.lt M t hm' ht')) hZ
  by_contra! hlt
  have hpow := pow_lt_pow_left₀ hlt hR.le (Nat.ne_of_gt htest.copies)
  have hL : 0 < Lstar := zero_lt_one.trans_le htest.bound
  linarith only [mul_lt_mul_of_pos_left hpow hL, htest.rho_price, D.cost M t hm ht, hA]

end Budget
end Tension
