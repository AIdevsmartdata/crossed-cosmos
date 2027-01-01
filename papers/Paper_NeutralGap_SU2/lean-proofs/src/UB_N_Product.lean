import UB_N_Walsh

/-!
Product decomposition of a sector table. The two block inequalities
imply exact factorization at binary axial entries. The three rotated
vacuum normalizations determine the sizes of all three axes.
-/

noncomputable section
namespace Neutral.Walsh

def Axis (f : K → ℝ) : Prop :=
  f o = 1 ∧ (∀ x, f x = 0 ∨ f x = 1) ∧ (∑ x, f x) = 2

private theorem binary {x : ℝ} (h0 : 0 ≤ x) (h1 : x ≤ 1)
    (hi : ∃ n : ℤ, x = (n:ℝ)) : x = 0 ∨ x = 1 := by
  obtain ⟨n, rfl⟩ := hi
  have hn : (0:ℤ) ≤ n := by exact_mod_cast h0
  have hn' : n ≤ (1:ℤ) := by exact_mod_cast h1
  rcases (show n = 0 ∨ n = 1 by omega) with h | h <;> simp [h]

private theorem pair_mass (u v : K → ℝ) (f : Block)
    (h : ∀ x y, f x y = u x * v y) (hv : rot f o o = 1) :
    (∑ x, u x) * (∑ y, v y) = 4 := by
  rw [block_zero] at hv
  simp only [h, ← Finset.mul_sum, ← Finset.sum_mul] at hv
  linarith

private theorem three_masses {x y z : ℝ} (hx : 0 ≤ x)
    (hxy : x * y = 4) (hxz : x * z = 4) (hyz : y * z = 4) :
    x = 2 ∧ y = 2 ∧ z = 2 := by
  have hz : z ≠ 0 := by
    intro he
    rw [he, mul_zero] at hxz
    norm_num at hxz
  have he : x = y := mul_right_cancel₀ hz (hxz.trans hyz.symm)
  subst y
  have hx2 : x = 2 := by nlinarith
  subst x
  exact ⟨rfl, rfl, by linarith⟩

theorem product (A : Table) (h : Good A) :
    Axis (fun x => A x o o) ∧ Axis (fun y => A o y o) ∧ Axis (fun z => A o o z) ∧
    ∀ x y z, A x y z = A x o o * A o y o * A o o z := by
  have h₁ (x y z : K) : A x y z ≤ A x o o := block_upper (A x) (h.p1 x) y z
  have h₂ (x y z : K) : A x y z ≤ A o y o :=
    block_upper (fun u v => A u y v) (h.p2 y) x z
  have h₃ (x y z : K) : A x y z ≤ A o o z :=
    block_upper (fun u v => A u v z) (h.p3 z) x y
  have bx (x : K) := binary (h.nonneg x o o) ((h₂ x o o).trans_eq h.vac) (h.i1 x)
  have by' (y : K) := binary (h.nonneg o y o) ((h₁ o y o).trans_eq h.vac) (h.i2 y)
  have bz (z : K) := binary (h.nonneg o o z) ((h₁ o o z).trans_eq h.vac) (h.i3 z)
  have hp (x y z : K) : A x y z = A x o o * A o y o * A o o z := by
    have h0 := h.nonneg x y z
    rcases bx x with hx | hx
    · rw [hx, zero_mul, zero_mul]
      exact le_antisymm ((h₁ x y z).trans_eq hx) h0
    rcases by' y with hy | hy
    · rw [hy, mul_zero, zero_mul]
      exact le_antisymm ((h₂ x y z).trans_eq hy) h0
    rcases bz z with hz | hz
    · rw [hz, mul_zero]
      exact le_antisymm ((h₃ x y z).trans_eq hz) h0
    rw [hx, hy, hz, one_mul, one_mul]
    refine le_antisymm ((h₁ x y z).trans_eq hx) ?_
    have hxy : A x o o + A o y o - A o o o ≤ A x y o :=
      block_lower (fun u v => A u v o) (h.p3 o) x y
    have hxz : A x o o + A o o z - A o o o ≤ A x o z :=
      block_lower (fun u v => A u o v) (h.p2 o) x z
    have hxyz : A x y o + A x o z - A x o o ≤ A x y z :=
      block_lower (A x) (h.p1 x) y z
    linarith only [hx, hy, hz, h.vac, hxy, hxz, hxyz]
  have hxy := pair_mass (fun x => A x o o) (fun y => A o y o)
    (fun x y => A x y o) (fun x y => by simpa only [h.vac, mul_one] using hp x y o) h.v3
  have hxz := pair_mass (fun x => A x o o) (fun z => A o o z)
    (fun x z => A x o z) (fun x z => by simpa only [h.vac, mul_one] using hp x o z) h.v2
  have hyz := pair_mass (fun y => A o y o) (fun z => A o o z)
    (A o) (fun y z => by simpa only [h.vac, one_mul] using hp o y z) h.v1
  obtain ⟨sx, sy, sz⟩ := three_masses (Finset.sum_nonneg fun x _ => h.nonneg x o o)
    hxy hxz hyz
  exact ⟨⟨h.vac, bx, sx⟩, ⟨h.vac, by', sy⟩, ⟨h.vac, bz, sz⟩, hp⟩

#print axioms product
end Neutral.Walsh
