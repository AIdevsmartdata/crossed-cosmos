import Interface

set_option autoImplicit false

namespace Tension
namespace Sector

variable (S : Sector) {M s t : ℕ}

lemma r_nonneg (hM : 1 ≤ M) (ht : 1 ≤ t) : 0 ≤ S.r M t :=
  (S.tail M t hM ht).nonneg fun i => pow_nonneg (S.bounded M i hM).1 t

lemma Y_low (hM : 1 ≤ M) (ht : 1 ≤ t) : S.top M ^ t ≤ S.Y M t := by
  rw [S.form M t hM ht]
  exact le_mul_of_one_le_right (pow_pos (S.top_pos M hM) t).le
    (le_add_of_nonneg_right (S.r_nonneg hM ht))

lemma Y_pos (hM : 1 ≤ M) (ht : 1 ≤ t) : 0 < S.Y M t :=
  (pow_pos (S.top_pos M hM) t).trans_le (S.Y_low hM ht)

lemma one_le (hM : 1 ≤ M) (ht : 1 ≤ t) (i : ℕ) : S.rel M i ^ t ≤ S.r M t :=
  le_hasSum (S.tail M t hM ht) i fun j _ => pow_nonneg (S.bounded M j hM).1 t

lemma cube (hM : 1 ≤ M) (ht : 1 ≤ t) : S.r M (3*t) ≤ S.r M t ^ 3 := by
  calc
    S.r M (3*t) ≤ S.r M t * S.r M t ^ 2 := by
      refine hasSum_le (fun i => ?_) (S.tail M (3*t) hM (by omega))
        ((S.tail M t hM ht).mul_right (S.r M t ^ 2))
      have hi := pow_nonneg (S.bounded M i hM).1 t
      calc
        S.rel M i ^ (3*t) = S.rel M i ^ t * (S.rel M i ^ t) ^ 2 := by
          rw [Nat.mul_comm 3 t, pow_mul]
          ring
        _ ≤ _ := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hi (S.one_le hM ht i) 2) hi
    _ = S.r M t ^ 3 := by ring

lemma anti (hM : 1 ≤ M) (hs : 1 ≤ s) (hst : s ≤ t) : S.r M t ≤ S.r M s :=
  hasSum_le (fun i => pow_le_pow_of_le_one (S.bounded M i hM).1 (S.bounded M i hM).2 hst)
    (S.tail M t hM (hs.trans hst)) (S.tail M s hM hs)

lemma norm (hM : 1 ≤ M) (hs : 1 ≤ s) (hst : s ≤ t) :
    S.Y M t ^ s ≤ S.Y M s ^ t := by
  have ht := hs.trans hst
  rw [S.form M t hM ht, S.form M s hM hs, mul_pow, mul_pow, ← pow_mul, ← pow_mul,
    Nat.mul_comm t s]
  refine mul_le_mul_of_nonneg_left ?_ (pow_pos (S.top_pos M hM) _).le
  calc
    (1 + S.r M t) ^ s ≤ (1 + S.r M s) ^ s :=
      pow_le_pow_left₀ (add_nonneg zero_le_one (S.r_nonneg hM ht))
        (add_le_add le_rfl (S.anti hM hs hst)) s
    _ ≤ _ := pow_le_pow_right₀ (le_add_of_nonneg_right (S.r_nonneg hM hs)) hst

lemma sub (hM : 1 ≤ M) (hs : 1 ≤ s) (ht : 1 ≤ t) :
    S.Y M (s+t) ≤ S.Y M s * S.Y M t := by
  rw [S.form M (s+t) hM (by omega), pow_add]
  calc
    S.top M ^ s * S.top M ^ t * (1 + S.r M (s+t)) ≤
        S.top M ^ s * S.top M ^ t * (1 + S.r M s) :=
      mul_le_mul_of_nonneg_left (add_le_add le_rfl (S.anti hM hs (Nat.le_add_right s t)))
        (mul_nonneg (pow_pos (S.top_pos M hM) s).le (pow_pos (S.top_pos M hM) t).le)
    _ = S.Y M s * S.top M ^ t := by rw [S.form M s hM hs]; ring
    _ ≤ S.Y M s * S.Y M t := mul_le_mul_of_nonneg_left (S.Y_low hM ht) (S.Y_pos hM hs).le

end Sector
end Tension
