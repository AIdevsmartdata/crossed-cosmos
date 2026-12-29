import YM.Copies.L7.Vide.Poincare

/-!
# A field of small action whose curvature has no divergence is flat, and the flux in the plane `23` is trivial

* `curvature_zero`: the curvature inequality, the Sobolev inequality and the Poincaré inequality give `K = 0`.
* `P_eq_one`, `S_eq_zero`: all plaquettes are `1` and the action is zero.
* `flux_trivial`: the product of the signs of a rectangle in the plane `23` is not `-1`.
-/

open Quaternion Finset

noncomputable section
namespace Vide.Data

variable {G : Type*} [AddCommGroup G] (D : Data G)

lemma re_P_le (i j : Fin 4) (x : G) : (D.P i j x).re ≤ 1 := by
  have h := abs_re_le (D.P i j x)
  rw [D.norm_P] at h
  exact (abs_le.1 h).2

variable [Fintype G]

/-- The Wilson action. -/
noncomputable def S : ℝ := ∑ x, ((1 - (D.P 0 1 x).re) + (1 - (D.P 0 2 x).re) +
  (1 - (D.P 0 3 x).re) + (1 - (D.P 1 2 x).re) + (1 - (D.P 1 3 x).re) + (1 - (D.P 2 3 x).re))

/-- The part of the action which belongs to one plane. -/
lemma plane_le {i j : Fin 4} (hij : i < j) : ∑ x, (1 - (D.P i j x).re) ≤ D.S := by
  refine sum_le_sum fun x _ => ?_
  have h01 := D.re_P_le 0 1 x
  have h02 := D.re_P_le 0 2 x
  have h03 := D.re_P_le 0 3 x
  have h12 := D.re_P_le 1 2 x
  have h13 := D.re_P_le 1 3 x
  have h23 := D.re_P_le 2 3 x
  fin_cases i <;> fin_cases j <;> first | exact absurd hij (by decide) | (simp only [Fin.isValue, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] at *; linarith)

lemma plane_sq_le {i j : Fin 4} (hij : i < j) : ∑ x, ‖D.P i j x - 1‖ ^ 2 ≤ 2 * D.S := by
  calc ∑ x, ‖D.P i j x - 1‖ ^ 2 = ∑ x, 2 * (1 - (D.P i j x).re) :=
        sum_congr rfl fun x _ => dist_one_sq (D.norm_P i j x)
    _ = 2 * ∑ x, (1 - (D.P i j x).re) := by rw [mul_sum]
    _ ≤ _ := by linarith [D.plane_le hij]

lemma re_nonneg (hs : D.S ≤ 1) {i j : Fin 4} (hij : i < j) (x : G) : 0 ≤ (D.P i j x).re := by
  have h1 : 1 - (D.P i j x).re ≤ ∑ x, (1 - (D.P i j x).re) :=
    single_le_sum (f := fun x => 1 - (D.P i j x).re)
      (fun x _ => by linarith [D.re_P_le i j x]) (mem_univ x)
  linarith [D.plane_le hij]

lemma S_nonneg : 0 ≤ D.S := by
  refine le_trans ?_ (D.plane_le (i := 0) (j := 1) (by decide))
  exact sum_nonneg fun x _ => by linarith [D.re_P_le 0 1 x]

/-- The norms of the curvature of one plane. Here `R` is the square of the norm of `ℓ⁴`. -/
lemma norms {κ : ℝ} (κ0 : 0 ≤ κ) {i j : Fin 4} (hP : ∑ x, ‖D.P i j x - 1‖ ^ 2 ≤ κ ^ 2) :
    qua (D.K i j) ≤ κ ^ 2 * Real.sqrt (qua (D.K i j)) ∧
      cub (D.K i j) ≤ κ * Real.sqrt (qua (D.K i j)) := by
  have hn : nsq (D.K i j) ≤ κ ^ 2 := by
    refine le_trans (sum_le_sum fun x _ => ?_) hP
    have h : D.K i j x = (D.P i j x - 1).im := by rw [K]; ext <;> simp
    rw [h]
    exact pow_le_pow_left₀ (norm_nonneg _) (norm_im_le _) 2
  have n0 := nsq_nonneg (D.K i j)
  have q0 : 0 ≤ qua (D.K i j) := sum_nonneg fun x _ => by positivity
  obtain ⟨R, hR⟩ : ∃ R, R = Real.sqrt (qua (D.K i j)) := ⟨_, rfl⟩
  have R0 : 0 ≤ R := hR ▸ Real.sqrt_nonneg _
  have R2 : qua (D.K i j) = R ^ 2 := by rw [hR, Real.sq_sqrt q0]
  have hq : qua (D.K i j) ≤ nsq (D.K i j) ^ 2 := by
    calc qua (D.K i j) ≤ ∑ x, nsq (D.K i j) * ‖D.K i j x‖ ^ 2 := by
          refine sum_le_sum fun x _ => ?_
          have h1 : ‖D.K i j x‖ ^ 2 ≤ nsq (D.K i j) :=
            single_le_sum (f := fun x => ‖D.K i j x‖ ^ 2) (fun x _ => sq_nonneg _) (mem_univ x)
          nlinarith [mul_le_mul_of_nonneg_right h1 (sq_nonneg ‖D.K i j x‖)]
      _ = _ := by rw [← mul_sum, sq]; rfl
  have hRn : R ≤ κ ^ 2 := by
    rw [R2] at hq
    exact ((pow_le_pow_iff_left₀ R0 n0 two_ne_zero).1 hq).trans hn
  rw [← hR]
  constructor
  · rw [R2, sq R]; exact mul_le_mul_of_nonneg_right hRn R0
  · have cs := sum_mul_sq_le_sq_mul_sq univ (fun x => ‖D.K i j x‖) (fun x => ‖D.K i j x‖ ^ 2)
    have e1 : ∑ x, ‖D.K i j x‖ * ‖D.K i j x‖ ^ 2 = cub (D.K i j) :=
      sum_congr rfl fun x _ => by ring
    have e2 : ∑ x, (‖D.K i j x‖ ^ 2) ^ 2 = R ^ 2 := by
      rw [← R2]; exact sum_congr rfl fun x _ => by ring
    rw [e1, e2] at cs
    have h : cub (D.K i j) ^ 2 ≤ (κ * R) ^ 2 := by
      calc _ ≤ _ := cs
        _ ≤ κ ^ 2 * R ^ 2 := mul_le_mul_of_nonneg_right hn (sq_nonneg _)
        _ = _ := by ring
    exact (abs_le_of_sq_le_sq' h (by positivity)).2

/-- The hypotheses on the box: the periods of the four directions, the Sobolev inequality, and the
products of the signs of the closed rectangles in the planes `01`, `02` and `12`. -/
structure Closed (N m n : ℕ) : Prop where
  pos : 0 < N
  sob : Sobolev G D.e N
  per0 : N • D.e 0 = 0
  per1 : N • D.e 1 = 0
  per2 : m • D.e 2 = 0
  per3 : n • D.e 3 = 0
  sgn01 : ∀ x, D.sgn 0 1 N N x = -1
  sgn02 : ∀ x, D.sgn 0 2 N m x = 1
  sgn12 : ∀ x, D.sgn 1 2 N m x = 1

/-- The covariant divergence of the curvature is zero. -/
structure DivFree : Prop where
  J0 : D.D₂ 1 (D.K 0 1) + D.D₂ 2 (D.K 0 2) + D.D₂ 3 (D.K 0 3) = 0
  J1 : D.D₂ 0 (D.K 0 1) - D.D₂ 2 (D.K 1 2) - D.D₂ 3 (D.K 1 3) = 0
  J2 : D.D₂ 0 (D.K 0 2) + D.D₂ 1 (D.K 1 2) - D.D₂ 3 (D.K 2 3) = 0
  J3 : D.D₂ 0 (D.K 0 3) + D.D₂ 1 (D.K 1 3) + D.D₂ 2 (D.K 2 3) = 0

variable {D}

/-- **No curvature.** -/
theorem curvature_zero {N m n : ℕ} (hC : D.Closed N m n) (hJ : D.DivFree)
    (hs : D.S ≤ 1 / 10 ^ 4) {i j : Fin 4} (hij : i < j) (x : G) : D.K i j x = 0 := by
  have hs1 : D.S ≤ 1 := hs.trans (by norm_num)
  have S0 := D.S_nonneg
  obtain ⟨κ, hκ⟩ : ∃ κ, κ = Real.sqrt (2 * D.S) := ⟨_, rfl⟩
  have κ0 : 0 ≤ κ := hκ ▸ Real.sqrt_nonneg _
  have κ2 : κ ^ 2 = 2 * D.S := by rw [hκ, Real.sq_sqrt (by linarith)]
  have κ1 : κ ≤ 1 / 70 := by
    refine (pow_le_pow_iff_left₀ κ0 (by norm_num) two_ne_zero).1 ?_
    rw [κ2]; norm_num at hs ⊢; linarith
  have κ3 : κ ^ 2 ≤ 1 / 4900 := by rw [κ2]; norm_num at hs ⊢; linarith
  have hP : ∀ {i j : Fin 4}, i < j → ∑ x, ‖D.P i j x - 1‖ ^ 2 ≤ κ ^ 2 := by
    intro i j hij; rw [κ2]; exact D.plane_sq_le hij
  have im : ∀ i j x, (D.K i j x).re = 0 := fun i j x => by simp [K]
  -- the three bounds for one plane
  have B : ∀ {i j : Fin 4}, i < j → 0 ≤ Real.sqrt (qua (D.K i j)) ∧
      Real.sqrt (qua (D.K i j)) ≤ 7 / 4 * D.E (D.K i j) ∧
      qua (D.K i j) ≤ 1 / 4900 * Real.sqrt (qua (D.K i j)) ∧
      cub (D.K i j) ≤ 1 / 70 * Real.sqrt (qua (D.K i j)) := by
    intro i j hij
    have r0 := Real.sqrt_nonneg (qua (D.K i j))
    have nn := D.norms κ0 (hP hij)
    exact ⟨r0, D.poincare hC.pos hC.sob hC.per0 hC.per1 hC.sgn01 κ0 κ1 (hP (by decide)) (im i j),
      nn.1.trans (mul_le_mul_of_nonneg_right κ3 r0), nn.2.trans (mul_le_mul_of_nonneg_right κ1 r0)⟩
  have main := D.curvature_inequality (fun i j hij y => D.re_nonneg hs1 hij y) hJ.J0 hJ.J1 hJ.J2 hJ.J3
  obtain ⟨r1, a1, b1, c1⟩ := B (i := 0) (j := 1) (by decide)
  obtain ⟨r2, a2, b2, c2⟩ := B (i := 0) (j := 2) (by decide)
  obtain ⟨r3, a3, b3, c3⟩ := B (i := 0) (j := 3) (by decide)
  obtain ⟨r4, a4, b4, c4⟩ := B (i := 1) (j := 2) (by decide)
  obtain ⟨r5, a5, b5, c5⟩ := B (i := 1) (j := 3) (by decide)
  obtain ⟨r6, a6, b6, c6⟩ := B (i := 2) (j := 3) (by decide)
  have R0 : ∀ {i j : Fin 4}, i < j → Real.sqrt (qua (D.K i j)) ≤ 0 := by
    intro i j hij
    fin_cases i <;> fin_cases j <;> first | exact absurd hij (by decide) | (simp only [Fin.isValue, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk]; linarith)
  have q0 : qua (D.K i j) ≤ 0 := Real.sqrt_eq_zero'.1 (le_antisymm (R0 hij) (Real.sqrt_nonneg _))
  have h1 : ‖D.K i j x‖ ^ 4 ≤ qua (D.K i j) :=
    single_le_sum (f := fun x => ‖D.K i j x‖ ^ 4) (fun x _ => by positivity) (mem_univ x)
  have h2 : ‖D.K i j x‖ ^ 4 = 0 := le_antisymm (h1.trans q0) (by positivity)
  exact norm_eq_zero.1 (pow_eq_zero_iff (n := 4) (by norm_num) |>.1 h2)

/-- All plaquettes are `1`. -/
theorem P_eq_one {N m n : ℕ} (hC : D.Closed N m n) (hJ : D.DivFree) (hs : D.S ≤ 1 / 10 ^ 4)
    {i j : Fin 4} (hij : i < j) (x : G) : D.P i j x = 1 := by
  have h := dist_one_sq_le (D.norm_P i j x) (D.re_nonneg (hs.trans (by norm_num)) hij x)
  have h0 : (D.P i j x).im = 0 := curvature_zero hC hJ hs hij x
  rw [h0, norm_zero] at h
  have h1 : ‖D.P i j x - 1‖ ^ 2 = 0 := le_antisymm (by linarith) (sq_nonneg _)
  exact sub_eq_zero.1 (norm_eq_zero.1 (pow_eq_zero_iff (n := 2) (by norm_num) |>.1 h1))

/-- The action is zero. -/
theorem S_eq_zero {N m n : ℕ} (hC : D.Closed N m n) (hJ : D.DivFree) (hs : D.S ≤ 1 / 10 ^ 4) :
    D.S = 0 := by
  refine sum_eq_zero fun x _ => ?_
  rw [P_eq_one hC hJ hs (by decide), P_eq_one hC hJ hs (by decide), P_eq_one hC hJ hs (by decide),
    P_eq_one hC hJ hs (by decide), P_eq_one hC hJ hs (by decide), P_eq_one hC hJ hs (by decide)]
  simp

omit [Fintype G] in
/-- If all plaquettes of a plane are `1`, then the holonomies commute up to the sign. -/
lemma holonomy_flat {i j : Fin 4} (h : ∀ x, D.P i j x = 1) {m n : ℕ} (hm : m • D.e i = 0)
    (hn : n • D.e j = 0) (x : G) :
    D.T i m x * D.T j n x = D.sgn i j m n x • (D.T j n x * D.T i m x) := by
  have h1 := D.holonomy i j hm hn x
  simp only [h, sub_self, norm_zero, sum_const_zero] at h1
  exact sub_eq_zero.1 (norm_le_zero_iff.1 h1)

/-- **The flux in the plane `23` is trivial.** -/
theorem flux_trivial {N m n : ℕ} (hC : D.Closed N m n) (hJ : D.DivFree) (hs : D.S ≤ 1 / 10 ^ 4)
    (x : G) : D.sgn 2 3 m n x ≠ -1 := by
  intro hsgn
  have h01 := holonomy_flat (fun x => P_eq_one hC hJ hs (i := 0) (j := 1) (by decide) x)
    hC.per0 hC.per1 x
  have h02 := holonomy_flat (fun x => P_eq_one hC hJ hs (i := 0) (j := 2) (by decide) x)
    hC.per0 hC.per2 x
  have h12 := holonomy_flat (fun x => P_eq_one hC hJ hs (i := 1) (j := 2) (by decide) x)
    hC.per1 hC.per2 x
  have h23 := holonomy_flat (fun x => P_eq_one hC hJ hs (i := 2) (j := 3) (by decide) x)
    hC.per2 hC.per3 x
  rw [hC.sgn01, neg_one_smul] at h01
  rw [hC.sgn02, one_smul] at h02
  rw [hC.sgn12, one_smul] at h12
  rw [hsgn, neg_one_smul] at h23
  have na := D.norm_T 0 N x
  have nb := D.norm_T 1 N x
  have nc := D.norm_T 2 m x
  have nd := D.norm_T 3 n x
  generalize D.T 0 N x = a at *
  generalize D.T 1 N x = b at *
  generalize D.T 2 m x = c at *
  generalize D.T 3 n x = d at *
  -- the imaginary part of `c` is fixed by the two conjugations
  have fa : a * c.im * star a = c.im := by
    rw [← im_conj na, h02, mul_assoc, mul_star_of_unit na, mul_one]
  have fb : b * c.im * star b = c.im := by
    rw [← im_conj nb, h12, mul_assoc, mul_star_of_unit nb, mul_one]
  have r := rigid_pair na nb (v := c.im) (by simp)
  rw [fa, fb, h01, neg_add_cancel, sub_self, norm_zero] at r
  have c0 : c.im = 0 := by
    have : ‖c.im‖ ^ 2 = 0 := le_antisymm (by linarith) (sq_nonneg _)
    exact norm_eq_zero.1 (pow_eq_zero_iff (n := 2) (by norm_num) |>.1 this)
  have hc : c = (c.re : ℍ[ℝ]) := by
    have := Quaternion.re_add_im c
    rw [c0, add_zero] at this
    exact this.symm
  have hcd : c * d = d * c := by rw [hc]; exact Quaternion.coe_commutes _ _
  have h0 : c * d = 0 := by
    have h2 : c * d = -(c * d) := by nth_rw 2 [hcd]; exact h23
    have h3 : (2 : ℝ) • (c * d) = 0 := by
      rw [two_smul]; nth_rw 2 [h2]; exact add_neg_cancel _
    exact (smul_eq_zero.1 h3).resolve_left (by norm_num)
  have : ‖c * d‖ = 1 := by rw [norm_mul, nc, nd, one_mul]
  rw [h0, norm_zero] at this
  exact zero_ne_one this

end Vide.Data
