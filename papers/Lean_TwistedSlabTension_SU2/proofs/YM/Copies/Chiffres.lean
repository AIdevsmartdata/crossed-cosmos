import Mathlib

/-!
# NEW FILE. Digits: the cycle of length `a N` as `a` turns around the cycle of length `N`

`dig N a (y,k)` : the site of the long cycle above the site `y` of the short cycle, on the sheet `k`. The sheet
decreases by one when the short coordinate goes from its last site `-1` to `0`. The point `(-1,0)` is sent to `0`.
-/
set_option autoImplicit false
namespace YM.Copies
open Function

def dig (N a : ℕ) (p : ZMod N × ZMod a) : ZMod (a*N) := ((p.1.val + 1 : ℕ) : ZMod (a*N)) - ((N * (p.2.val + 1) : ℕ) : ZMod (a*N))

variable {N a : ℕ} [NeZero N] [NeZero a]

lemma neg_one_iff (y : ZMod N) : y = -1 ↔ y.val + 1 = N := by
  constructor
  · rintro rfl
    have h : ((ZMod.val (-1 : ZMod N) + 1 : ℕ) : ZMod N) = 0 := by push_cast; rw [ZMod.natCast_zmod_val]; ring
    obtain ⟨c,hc⟩ := (ZMod.natCast_eq_zero_iff _ _).mp h
    have h1 := ZMod.val_lt (-1 : ZMod N)
    have h2 : 0 < N := Nat.pos_of_ne_zero (NeZero.ne N)
    have : c = 1 := by
      rcases Nat.lt_or_ge c 1 with hc' | hc'
      · interval_cases c; omega
      · rcases Nat.lt_or_ge 1 c with h3 | h3
        · have : N * 2 ≤ N * c := Nat.mul_le_mul_left _ h3
          omega
        · omega
    rw [hc, this, mul_one]
  · intro h
    have h1 : ((y.val + 1 : ℕ) : ZMod N) = 0 := by rw [h]; exact ZMod.natCast_self N
    push_cast at h1; rw [ZMod.natCast_zmod_val] at h1
    exact eq_neg_of_add_eq_zero_left h1

lemma val_succ {y : ZMod N} (h : y ≠ -1) : (y + 1).val = y.val + 1 := by
  have h1 : y.val + 1 ≠ N := fun e => h ((neg_one_iff y).mpr e)
  have h2 := ZMod.val_lt y
  rw [ZMod.val_add, ZMod.val_one_eq_one_mod, Nat.add_mod_mod, Nat.mod_eq_of_lt (by omega)]

lemma dig_step (y : ZMod N) (k : ZMod a) : dig N a (y + 1, if y = -1 then k - 1 else k) = dig N a (y,k) + 1 := by
  unfold dig
  by_cases h : y = -1
  · rw [if_pos h]
    have h1 := (neg_one_iff y).mp h
    have h2 : (y + 1).val = 0 := by rw [h]; simp
    simp only [h2, h1]
    -- one sheet down
    have h3 : ((N * ((k - 1).val + 1) : ℕ) : ZMod (a*N)) = ((N * k.val : ℕ) : ZMod (a*N)) := by
      by_cases hk : k = 0
      · subst hk
        have h4 : (0 - 1 : ZMod a).val + 1 = a := by rw [zero_sub]; exact (neg_one_iff (-1 : ZMod a)).mp rfl
        rw [h4, ZMod.val_zero, mul_zero, mul_comm N a, ZMod.natCast_self, Nat.cast_zero]
      · have h4 : k - 1 ≠ -1 := fun e => hk (by simpa using e)
        have h5 := val_succ h4
        rw [sub_add_cancel] at h5; rw [← h5]
    rw [h3]; push_cast; ring
  · rw [if_neg h, val_succ h]; push_cast; ring

lemma dig_inj : Injective (dig N a) := by
  rintro ⟨y,k⟩ ⟨y',k'⟩ h
  have hN : 0 < N := Nat.pos_of_ne_zero (NeZero.ne N)
  have hv := ZMod.val_lt y; have hv' := ZMod.val_lt y'; have hk := ZMod.val_lt k; have hk' := ZMod.val_lt k'
  unfold dig at h
  simp only at h
  have h1 : (((y.val + 1 + N*(k'.val+1) : ℕ)) : ZMod (a*N)) = ((y'.val + 1 + N*(k.val+1) : ℕ) : ZMod (a*N)) := by
    push_cast at h ⊢; linear_combination h
  have h2 := (ZMod.natCast_eq_natCast_iff _ _ _).mp h1
  have h3 : y.val = y'.val := by
    have h4 := (Nat.ModEq.of_mul_left a h2)
    have h5 : (y.val + 1) % N = (y'.val + 1) % N := by
      have : (y.val + 1 + N*(k'.val+1)) % N = (y'.val + 1 + N*(k.val+1)) % N := h4
      simpa using this
    rcases Nat.lt_or_ge (y.val+1) N with a1 | a1 <;> rcases Nat.lt_or_ge (y'.val+1) N with a2 | a2
    · rw [Nat.mod_eq_of_lt a1, Nat.mod_eq_of_lt a2] at h5; omega
    · rw [Nat.mod_eq_of_lt a1, show y'.val + 1 = N by omega, Nat.mod_self] at h5; omega
    · rw [Nat.mod_eq_of_lt a2, show y.val + 1 = N by omega, Nat.mod_self] at h5; omega
    · omega
  have h6 : k.val = k'.val := by
    rw [h3] at h2
    have h7 := Nat.ModEq.add_left_cancel' _ h2
    have h8 : N * (k'.val+1) ≡ N * (k.val+1) [MOD N * a] := by rwa [mul_comm N a]
    have h9 := Nat.ModEq.mul_left_cancel' hN.ne' h8
    have h10 : (k'.val + 1) % a = (k.val + 1) % a := h9
    rcases Nat.lt_or_ge (k.val+1) a with a1 | a1 <;> rcases Nat.lt_or_ge (k'.val+1) a with a2 | a2
    · rw [Nat.mod_eq_of_lt a1, Nat.mod_eq_of_lt a2] at h10; omega
    · rw [Nat.mod_eq_of_lt a1, show k'.val + 1 = a by omega, Nat.mod_self] at h10; omega
    · rw [Nat.mod_eq_of_lt a2, show k.val + 1 = a by omega, Nat.mod_self] at h10; omega
    · omega
  exact Prod.ext (ZMod.val_injective _ h3) (ZMod.val_injective _ h6)

lemma dig_last : dig N a (-1, 0) = 0 := by
  unfold dig
  simp only [(neg_one_iff (-1 : ZMod N)).mp rfl, ZMod.val_zero, zero_add, mul_one, sub_self]

lemma dig_zero (y : ZMod N) (k : ZMod a) : dig N a (y,k) = 0 ↔ y = -1 ∧ k = 0 := by
  rw [← dig_last (N := N) (a := a)]
  constructor
  · intro h; have := dig_inj h; exact ⟨congr_arg Prod.fst this, congr_arg Prod.snd this⟩
  · rintro ⟨rfl,rfl⟩; rfl
end YM.Copies
