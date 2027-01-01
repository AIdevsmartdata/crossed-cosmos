import Mathlib

/-!
The segment of physical length m+1 has m interior sites and m+1 links.
Column j of L and R places a site at the links immediately to its left
and right, respectively. All positions start at zero in the Lean indices.
-/

noncomputable section

open scoped Matrix

namespace OneLoop

abbrev Sq (m : ℕ) := Matrix (Fin m) (Fin m) ℝ
abbrev Inc (m : ℕ) := Matrix (Fin (m + 1)) (Fin m) ℝ

def L (m : ℕ) : Inc m := fun i j => if i = j.castSucc then 1 else 0
def R (m : ℕ) : Inc m := fun i j => if i = j.succ then 1 else 0
def d (m : ℕ) : Inc m := L m - R m
def P (m : ℕ) : Inc m := L m + R m
def D (m : ℕ) : Sq m := (d m)ᵀ * d m
def N (m : ℕ) : Sq (m + 1) := d m * (d m)ᵀ

def S (m : ℕ) : Sq m := fun i j => if i.val + 1 = j.val then 1 else 0
def J (m : ℕ) : Sq m := S m - (S m)ᵀ
def A (m : ℕ) : Sq m := S m + (S m)ᵀ

/-- Each endpoint contributes one. For a single link, both ends coincide
and the incidence matrices have no columns. -/
def B (m : ℕ) : Sq (m + 1) :=
  1 + 1 - L m * (L m)ᵀ - R m * (R m)ᵀ

theorem LL (m : ℕ) : (L m)ᵀ * L m = 1 := by
  ext i j
  simp [Matrix.mul_apply, L, Matrix.one_apply, eq_comm]

theorem RR (m : ℕ) : (R m)ᵀ * R m = 1 := by
  ext i j
  simp [Matrix.mul_apply, R, Matrix.one_apply, eq_comm]

theorem RL (m : ℕ) : (R m)ᵀ * L m = S m := by
  ext i j
  simp [Matrix.mul_apply, R, L] <;> simp [S, Fin.ext_iff, eq_comm]

theorem LR (m : ℕ) : (L m)ᵀ * R m = (S m)ᵀ := by
  rw [← RL, Matrix.transpose_mul, Matrix.transpose_transpose]

theorem link_shift (m : ℕ) : L m * (R m)ᵀ = S (m + 1) := by
  ext i j
  rw [Matrix.mul_apply]
  by_cases hi : i.val < m
  · let k : Fin m := ⟨i.val, hi⟩
    rw [Finset.sum_eq_single k]
    · have h : i = k.castSucc := Fin.ext rfl
      simp only [Matrix.transpose_apply, L, R, S, if_pos h, one_mul]
      simp [Fin.ext_iff, k, eq_comm]
    · intro l _ hl
      have h : i ≠ l.castSucc := fun e => hl (Fin.ext (congrArg Fin.val e).symm)
      simp [L, h]
    · simp
  · have h : i.val + 1 ≠ j.val := by omega
    change _ = (if i.val + 1 = j.val then (1 : ℝ) else 0)
    rw [if_neg h]
    apply Finset.sum_eq_zero
    intro k _
    have hk : i ≠ k.castSucc := by intro e; have h : i.val = k.val := congrArg Fin.val e; omega
    simp [L, hk]

theorem link_back (m : ℕ) : R m * (L m)ᵀ = (S (m + 1))ᵀ := by
  rw [← link_shift, Matrix.transpose_mul, Matrix.transpose_transpose]

theorem Lcover (m : ℕ) (i j : Fin (m + 1)) :
    (L m * (L m)ᵀ) i j = if i.val < m then (1 : Sq (m + 1)) i j else 0 := by
  rw [Matrix.mul_apply]
  split
  next hi =>
    let k : Fin m := ⟨i.val, hi⟩
    rw [Finset.sum_eq_single k]
    · have h : i = k.castSucc := Fin.ext rfl
      simp [L, h, Matrix.one_apply, eq_comm]
    · intro l _ hl
      have h : i ≠ l.castSucc := fun e => hl (Fin.ext (congrArg Fin.val e).symm)
      simp [L, h]
    · simp
  next hi =>
    apply Finset.sum_eq_zero
    intro k _
    have hk : i ≠ k.castSucc := by intro e; have h : i.val = k.val := congrArg Fin.val e; omega
    simp [L, hk]

theorem Rcover (m : ℕ) (i j : Fin (m + 1)) :
    (R m * (R m)ᵀ) i j = if 0 < i.val then (1 : Sq (m + 1)) i j else 0 := by
  rw [Matrix.mul_apply]
  split
  next hi =>
    let k : Fin m := ⟨i.val - 1, by omega⟩
    have h : i = k.succ := by apply Fin.ext; simp [k]; omega
    rw [Finset.sum_eq_single k]
    · simp [R, h, Matrix.one_apply, eq_comm]
    · intro l _ hl
      have hl' : i ≠ l.succ := fun e => hl (Fin.succ_injective m (e.symm.trans h))
      simp [R, hl']
    · simp
  next hi =>
    apply Finset.sum_eq_zero
    intro k _
    have hk : i ≠ k.succ := by intro e; have h : i.val = k.val + 1 := congrArg Fin.val e; omega
    simp [R, hk]

theorem B_apply (m : ℕ) (i j : Fin (m + 1)) :
    B m i j = (if i.val = 0 then (1 : Sq (m + 1)) i j else 0) +
              (if i.val = m then (1 : Sq (m + 1)) i j else 0) := by
  simp only [B, Matrix.sub_apply, Matrix.add_apply, Lcover, Rcover]
  split_ifs <;> first | omega | ring

theorem B_nonneg (m : ℕ) (i j : Fin (m + 1)) : 0 ≤ B m i j := by
  rw [B_apply]
  simp only [Matrix.one_apply]
  split_ifs <;> norm_num

theorem P_nonneg (m : ℕ) (i : Fin (m + 1)) (j : Fin m) : 0 ≤ P m i j := by
  simp only [P, Matrix.add_apply, L, R]
  split_ifs <;> norm_num

theorem D_shift (m : ℕ) : D m = 1 + 1 - A m := by
  simp only [D, d, Matrix.transpose_sub, Matrix.sub_mul, Matrix.mul_sub, LL, RR, LR, RL, A]
  abel

theorem N_shift (m : ℕ) : N m = 1 + 1 - B m - A (m + 1) := by
  simp only [N, d, Matrix.transpose_sub, Matrix.sub_mul, Matrix.mul_sub,
    link_shift, link_back, B, A]
  abel

theorem J_skew (m : ℕ) : (J m)ᵀ = -J m := by
  simp only [J, Matrix.transpose_sub, Matrix.transpose_transpose, neg_sub]

theorem Pt_d (m : ℕ) : (P m)ᵀ * d m = J m := by
  simp only [P, d, Matrix.transpose_add, Matrix.add_mul, Matrix.mul_sub, LL, RR, LR, RL, J]
  abel

theorem dt_P (m : ℕ) : (d m)ᵀ * P m = -J m := by
  rw [← J_skew, ← Pt_d, Matrix.transpose_mul, Matrix.transpose_transpose]

theorem Pt_P (m : ℕ) : (P m)ᵀ * P m = (4 : ℝ) • (1 : Sq m) - D m := by
  simp only [P, D_shift, A, Matrix.transpose_add, Matrix.add_mul, Matrix.mul_add, LL, RR, LR, RL]
  rw [show (4 : ℝ) = 2 + 2 by norm_num, add_smul, two_smul]
  abel

theorem P_D (m : ℕ) : P m * D m = N m * P m + (2 : ℝ) • (B m * P m) := by
  have h : (d m)ᵀ * P m = -((P m)ᵀ * d m) := by rw [dt_P, Pt_d]
  have hL : L m * (L m)ᵀ * L m = L m := by rw [Matrix.mul_assoc, LL, Matrix.mul_one]
  have hR : R m * (R m)ᵀ * R m = R m := by rw [Matrix.mul_assoc, RR, Matrix.mul_one]
  unfold N D
  rw [Matrix.mul_assoc (d m) (d m)ᵀ (P m), h]
  simp only [P, d, B, two_smul, Matrix.transpose_add, Matrix.transpose_sub, Matrix.mul_neg,
    Matrix.add_mul, Matrix.sub_mul, Matrix.mul_add, Matrix.mul_sub, Matrix.one_mul,
    ← Matrix.mul_assoc, hL, hR]
  abel

/-- Lemma one (a), with no lower bound on the number of interior sites. -/
theorem one_a (m : ℕ) :
    (P m)ᵀ * d m = J m ∧ (d m)ᵀ * P m = -J m ∧
    (P m)ᵀ * P m = (4 : ℝ) • (1 : Sq m) - D m ∧
    P m * D m = N m * P m + (2 : ℝ) • (B m * P m) :=
  ⟨Pt_d m, dt_P m, Pt_P m, P_D m⟩

/-- First matrix identity in the proof of Lemma two. -/
theorem two_J (m : ℕ) :
    (2 : ℝ) • J (m + 1) = d m * (P m)ᵀ - P m * (d m)ᵀ := by
  simp only [P, d, Matrix.transpose_add, Matrix.transpose_sub, Matrix.add_mul,
    Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_add, link_shift, link_back, J, two_smul]
  abel

theorem N_d (m : ℕ) : N m * d m = d m * D m := by
  simp only [N, D, Matrix.mul_assoc]

#print axioms one_a
#print axioms two_J

end OneLoop
