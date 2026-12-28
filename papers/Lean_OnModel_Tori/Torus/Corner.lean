import Torus.Cyclic

/-!
A net of cells. In `ZMod L` the class `a` goes to the corner `N * (a.val / N)` of its cell, at
distance less than `N`. A corner within `11N` of a given site is one of `75` explicit points
(neighbouring cells, first cells, last cells).
-/

namespace OAI

noncomputable section
namespace ClassicalON.Torus
variable {L : ℕ}

def corner (N : ℕ) (a : ZMod L) : ZMod L := (((N * (a.val / N) : ℕ) : ℤ) : ZMod L)

theorem corner_close [NeZero L] (N : ℕ) (hN : 0 < N) (a : ZMod L) : cyc (a - corner N a) ≤ N := by
  refine (cyc_le _ ((a.val % N : ℕ) : ℤ) ?_).trans ?_
  · unfold corner
    rw [eq_sub_iff_add_eq, ← Int.cast_add, ← Nat.cast_add, Nat.mod_add_div, Int.cast_natCast,
      ZMod.natCast_zmod_val]
  · rw [abs_of_nonneg (by positivity)]
    exact_mod_cast (Nat.mod_lt _ hN).le

abbrev CornerCode := Fin 3 × Fin 25

/-- The 75 candidates seen from the class `z`. -/
def cornerStep (N : ℕ) (z : ZMod L) (c : CornerCode) : ZMod L :=
  ((N * (if c.1 = 0 then ((z.val / N : ℕ) : ℤ) + c.2.val - 12
    else if c.1 = 1 then (c.2.val : ℤ)
    else ((L / N : ℕ) : ℤ) - c.2.val) : ℤ) : ZMod L)

theorem cornerStep_surj [NeZero L] (N : ℕ) (hN : 0 < N) (z a : ZMod L)
    (h : cyc (corner N a - z) ≤ 11*N) : ∃ c, cornerStep N z c = corner N a := by
  set m := (corner N a - z).valMinAbs with hm
  have hmabs : |m| ≤ 11*N := h
  have hmb := abs_le.mp hmabs
  let k := a.val / N
  let i := z.val / N
  let M := L / N
  have hcast : (((N * k : ℕ) : ℤ) - (z.val : ℤ) - m : ZMod L) = 0 := by
    rw [hm, ZMod.coe_valMinAbs]
    simp [corner, k]
  have hdvd : (L : ℤ) ∣ ((N * k : ℕ) : ℤ) - (z.val : ℤ) - m := by
    rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
    push_cast at hcast ⊢
    exact hcast
  obtain ⟨q, hq⟩ := hdvd
  have hz := z.val_lt
  have ha := a.val_lt
  have hk1 : N * k ≤ a.val := Nat.mul_div_le _ _
  have hi1 : N * i ≤ z.val := Nat.mul_div_le _ _
  have hi2 : z.val < N * (i + 1) := Nat.lt_mul_div_succ _ hN
  have hM1 : N * M ≤ L := Nat.mul_div_le _ _
  have hM2 : L < N * (M + 1) := Nat.lt_mul_div_succ _ hN
  have hNz : (0:ℤ) < N := by exact_mod_cast hN
  zify at hz ha hk1 hi1 hi2 hM1 hM2
  push_cast at hq
  have hkM : (k:ℤ) ≤ M := by
    have : (N:ℤ) * k < N * (M + 1) := by linarith
    have := lt_of_mul_lt_mul_left this hNz.le
    omega
  have hk0 : (0:ℤ) ≤ k := by positivity
  rcases lt_trichotomy q 0 with hq0 | hq0 | hq0
  · have hLq : (L:ℤ) * q ≤ -L := by nlinarith
    have : (N:ℤ) * k < N * 11 := by linarith
    have := lt_of_mul_lt_mul_left this hNz.le
    refine ⟨(1, ⟨k, by omega⟩), ?_⟩
    simp [cornerStep, corner, k]
  · subst hq0
    have h1 : (N:ℤ) * k < N * (i + 12) := by nlinarith
    have h2 : (N:ℤ) * i < N * (k + 12) := by nlinarith
    have h1' := lt_of_mul_lt_mul_left h1 hNz.le
    have h2' := lt_of_mul_lt_mul_left h2 hNz.le
    refine ⟨(0, ⟨(k + 12 - i : ℤ).toNat, by omega⟩), ?_⟩
    have he : ((i:ℕ):ℤ) + (((k + 12 - i : ℤ).toNat : ℕ) : ℤ) - 12 = (k:ℤ) := by omega
    simp only [cornerStep, corner, ite_true]
    change ((N * (((i:ℕ):ℤ) + (((k + 12 - i : ℤ).toNat : ℕ) : ℤ) - 12) : ℤ) : ZMod L) = _
    rw [he]
    exact congrArg (Int.cast : ℤ → ZMod L) (Nat.cast_mul N k).symm
  · have hLq : (L:ℤ) ≤ L * q := by nlinarith
    have h1 : (N:ℤ) * M < N * (k + 12) := by nlinarith
    have h1' := lt_of_mul_lt_mul_left h1 hNz.le
    refine ⟨(2, ⟨(M - k : ℤ).toNat, by omega⟩), ?_⟩
    have he : ((M:ℕ):ℤ) - (((M - k : ℤ).toNat : ℕ) : ℤ) = (k:ℤ) := by omega
    have h20 : (2 : Fin 3) ≠ 0 := by decide
    have h21 : (2 : Fin 3) ≠ 1 := by decide
    simp only [cornerStep, corner, h20, h21, ite_false]
    change ((N * (((M:ℕ):ℤ) - (((M - k : ℤ).toNat : ℕ) : ℤ)) : ℤ) : ZMod L) = _
    rw [he]
    exact congrArg (Int.cast : ℤ → ZMod L) (Nat.cast_mul N k).symm

end ClassicalON.Torus

end

end OAI
