import KC_Cylindre
import KC_Series

/-! # The full constant of Theorem 2, by the Ward identity

`-(log Z)''(0) ≤ κ² |I| (β e - β e²/(24β+3))` for a ring of plaquettes `x → σ x`, each carrying the
flux `κ Θ`, where `e` bounds the mean ring plaquettes. -/

open MeasureTheory Finset

namespace YM.Ring

open YM.MK

/-- Cauchy–Schwarz with four terms. -/
lemma cs4 {a1 a2 a3 a4 b1 b2 b3 b4 M N : ℝ} (hM : 0 ≤ M) (hN : 0 ≤ N)
    (ha : a1 ^ 2 + a2 ^ 2 + a3 ^ 2 + a4 ^ 2 ≤ 2 * M ^ 2)
    (hb : b1 ^ 2 + b2 ^ 2 + b3 ^ 2 + b4 ^ 2 ≤ 2 * N ^ 2) :
    a1 * b1 + a2 * b2 + a3 * b3 + a4 * b4 ≤ 2 * (M * N) := by
  have h := Finset.sum_mul_sq_le_sq_mul_sq (univ : Finset (Fin 4)) ![a1, a2, a3, a4]
    ![b1, b2, b3, b4]
  simp only [Fin.sum_univ_four, Matrix.cons_val_zero, Matrix.cons_val_one,
    Matrix.cons_val_two, Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons] at h
  have h2 : (a1 ^ 2 + a2 ^ 2 + a3 ^ 2 + a4 ^ 2) * (b1 ^ 2 + b2 ^ 2 + b3 ^ 2 + b4 ^ 2)
      ≤ (2 * M ^ 2) * (2 * N ^ 2) :=
    mul_le_mul ha hb (by positivity) (by positivity)
  have h3 : (a1 * b1 + a2 * b2 + a3 * b3 + a4 * b4) ^ 2 ≤ (2 * (M * N)) ^ 2 := by
    refine (h.trans h2).trans_eq ?_
    ring
  exact (abs_le_of_sq_le_sq' h3 (by positivity)).2

lemma re_sq_two {W X : Q} (hX : UnitIm X) : W.re ^ 2 + (W * X).re ^ 2 ≤ ‖W‖ ^ 2 := by
  by_cases h : W = 0
  · subst h
    rw [zero_mul, norm_zero, show (0 : Q).re = 0 from rfl]
    norm_num
  have n0 : ‖W‖ ≠ 0 := norm_ne_zero_iff.2 h
  have u : ‖(‖W‖⁻¹ : ℝ) • W‖ = 1 := by
    rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ n0]
  have r := re_sq_add_le u hX
  rw [smul_mul_assoc, Quaternion.re_smul, Quaternion.re_smul, smul_eq_mul, smul_eq_mul] at r
  have r' := mul_le_mul_of_nonneg_left r (sq_nonneg ‖W‖)
  have e : ‖W‖ ^ 2 * ((‖W‖⁻¹ * W.re) ^ 2 + (‖W‖⁻¹ * (W * X).re) ^ 2)
      = W.re ^ 2 + (W * X).re ^ 2 := by field_simp
  rw [e, mul_one] at r'
  exact r'

section Ward
variable {I E : Type*} [Fintype I] [DecidableEq I] [Fintype E] [DecidableEq E]
  (src tgt : E → I) (m : E → Q)

/-- The Hermitian coupling matrix between the spins (plaquettes with a repeated spin dropped). -/
noncomputable def Km (x y : I) : Q :=
  if x = y then 0 else
    (∑ e, if src e = x ∧ tgt e = y then m e else 0)
    + ∑ e, if tgt e = x ∧ src e = y then star (m e) else 0

lemma Km_self (x : I) : Km src tgt m x x = 0 := if_pos rfl

lemma Km_star (x y : I) : Km src tgt m y x = star (Km src tgt m x y) := by
  unfold Km
  by_cases h : x = y
  · subst h; simp
  rw [if_neg h, if_neg (Ne.symm h), star_add, star_sum, star_sum, add_comm]
  congr 1
  · refine Finset.sum_congr rfl fun e _ => ?_
    simp only [apply_ite (star : Q → Q), star_zero, star_star, and_comm]
  · refine Finset.sum_congr rfl fun e _ => ?_
    simp only [apply_ite (star : Q → Q), star_zero, star_star, and_comm]

/-- The spin `y`, multiplied on the right by `c`. -/
noncomputable def sp (y : I) (c : Q) (q : I → G) : Q := (q y : Q) * c

/-- One term of the field: `Re((q_z c)* K_{zy} (q_y d))`. -/
noncomputable def bil (z y : I) (c d : Q) (q : I → G) : ℝ :=
  (star (sp z c q) * Km src tgt m z y * sp y d q).re

/-- `Σ_y bil z y c (d y)`. -/
noncomputable def P (z : I) (c : Q) (d : I → Q) (q : I → G) : ℝ :=
  ∑ y, bil src tgt m z y c (d y) q

/-- The substitution performed by the derivative `D_x^b` on the right factor of the spin `y`. -/
noncomputable def dl (x : I) (b : Q) (y : I) (c : Q) : Q := if y = x then b * c else 0

/-- `F'` is the derivative of `F` along `q_x ↦ q_x e^{sa}`. -/
def HasD {a : Q} (ha : UnitIm a) (x : I) (F F' : (I → G) → ℝ) : Prop :=
  ∀ q, HasDerivAt (fun s => F (Rm x (grot a ha s) q)) (F' q) 0

lemma Rm_zero {a : Q} (ha : UnitIm a) (x : I) (q : I → G) : Rm x (grot a ha 0) q = q := by
  funext y; unfold Rm; split_ifs <;> simp [grot_zero]

lemma isRm (x : I) {a : Q} (ha : UnitIm a) : Flow (μI I) (fun s => Rm x (grot a ha s)) where
  cont := by
    refine continuous_pi fun y => ?_
    have c : Continuous (fun p : ℝ × (I → G) => p.2 y) := (continuous_apply y).comp continuous_snd
    unfold Rm
    split_ifs
    · exact c.mul ((continuous_grot a ha).comp continuous_fst)
    · exact c
  zero := Rm_zero ha x
  add := by
    intro r s q; funext y; unfold Rm
    split_ifs
    · rw [mul_assoc, grot_add, add_comm]
    · rfl
  inv := fun s g _ => integral_Rm x (grot a ha s) g

lemma hasD_sp {a : Q} (ha : UnitIm a) (x y : I) (c : Q) (q : I → G) :
    HasDerivAt (fun s => sp y c (Rm x (grot a ha s) q)) (sp y (dl x a y c) q) 0 := by
  unfold sp dl Rm
  by_cases h : y = x
  · simp only [if_pos h]
    have r0 : HasDerivAt (rot a) a 0 := by simpa [rot_zero] using hasDerivAt_rot ha 0
    have h' := (r0.const_mul (q y : Q)).mul_const c
    rw [← mul_assoc]
    exact h'
  · simp only [if_neg h, mul_zero]
    exact hasDerivAt_const _ _

lemma hasD_bil {a : Q} (ha : UnitIm a) (x z y : I) (c d : Q) :
    HasD ha x (bil src tgt m z y c d)
      (fun q => bil src tgt m z y (dl x a z c) d q + bil src tgt m z y c (dl x a y d) q) := by
  intro q
  have h := ((hasDerivAt_star' (hasD_sp ha x z c q)).mul_const (Km src tgt m z y)).fun_mul
    (hasD_sp ha x y d q)
  refine (hasDerivAt_re h).congr_deriv ?_
  simp only [Rm_zero, bil, Quaternion.re_add]

lemma HasD.add {a : Q} {ha : UnitIm a} {x : I} {F F' H H' : (I → G) → ℝ}
    (h : HasD ha x F F') (k : HasD ha x H H') :
    HasD ha x (fun q => F q + H q) (fun q => F' q + H' q) := fun q => (h q).add (k q)

lemma HasD.mul {a : Q} {ha : UnitIm a} {x : I} {F F' H H' : (I → G) → ℝ}
    (h : HasD ha x F F') (k : HasD ha x H H') :
    HasD ha x (fun q => F q * H q) (fun q => F' q * H q + F q * H' q) := by
  intro q
  have := (h q).fun_mul (k q)
  simpa only [Rm_zero] using this

lemma HasD.sum {a : Q} {ha : UnitIm a} {x : I} {ι : Type*} (s : Finset ι)
    {F F' : ι → (I → G) → ℝ} (h : ∀ i, HasD ha x (F i) (F' i)) :
    HasD ha x (fun q => ∑ i ∈ s, F i q) (fun q => ∑ i ∈ s, F' i q) :=
  fun q => HasDerivAt.fun_sum fun i _ => h i q

lemma hasD_P {a : Q} (ha : UnitIm a) (x z : I) (c : Q) (d : I → Q) :
    HasD ha x (P src tgt m z c d)
      (fun q => P src tgt m z (dl x a z c) d q
        + P src tgt m z c (fun y => dl x a y (d y)) q) := by
  intro q
  have h := HasD.sum univ (fun y => hasD_bil src tgt m ha x z y c (d y)) q
  refine h.congr_deriv ?_
  exact Finset.sum_add_distrib

lemma cont_sp (y : I) (c : Q) : Continuous (sp y c : (I → G) → Q) :=
  (continuous_subtype_val.comp (continuous_apply y)).mul continuous_const

lemma cont_bil (z y : I) (c d : Q) : Continuous (bil src tgt m z y c d) :=
  cont_re.comp (((cont_sp z c).star.mul continuous_const).mul (cont_sp y d))

lemma cont_P (z : I) (c : Q) (d : I → Q) : Continuous (P src tgt m z c d) :=
  continuous_finset_sum _ fun _ _ => cont_bil _ _ _ _ _ _ _

/-- Integration by parts for one spin. -/
lemma anti {a : Q} {ha : UnitIm a} {x : I} {F F' H H' : (I → G) → ℝ}
    (h : HasD ha x F F') (k : HasD ha x H H') (cF : Continuous F) (cF' : Continuous F')
    (cH : Continuous H) (cH' : Continuous H') :
    ∫ q, F' q * H q ∂μI I = -∫ q, F q * H' q ∂μI I := by
  have z := flow_integral_deriv (μI I) (isRm x ha) (cF.mul cH)
    ((cF'.mul cH).add (cF.mul cH')) (h.mul k)
  have i1 : Integrable (fun q => F' q * H q) (μI I) := integrable_of_cont _ (cF'.mul cH)
  have i2 : Integrable (fun q => F q * H' q) (μI I) := integrable_of_cont _ (cF.mul cH')
  simp only [Pi.add_apply, Pi.mul_apply] at z
  rw [integral_add i1 i2] at z
  linarith

/-! #### The weight and its derivatives -/

/-- The Boltzmann weight at zero flux. -/
noncomputable def rho (β : ℝ) (q : I → G) : ℝ := Real.exp (β * ∑ e, (V src tgt m e q).re)

lemma cont_rho (β : ℝ) : Continuous (rho src tgt m β) :=
  (continuous_const.mul (continuous_finset_sum _ fun e _ =>
    cont_re.comp (cont_V src tgt m e))).rexp

/-- The derivative of the weight: the local field. -/
lemma hasD_rho (β : ℝ) {a : Q} (ha : UnitIm a) (x : I) :
    HasD ha x (rho src tgt m β)
      (fun q => β * P src tgt m x a (fun _ => 1) q * rho src tgt m β q) := by
  have one : ∀ e : E, HasD ha x (fun q => (V src tgt m e q).re) (fun q =>
      (∑ y, if x ≠ y ∧ src e = x ∧ tgt e = y then (star (sp x a q) * m e * sp y 1 q).re else 0)
      + ∑ y, if x ≠ y ∧ tgt e = x ∧ src e = y then
          (star (sp x a q) * star (m e) * sp y 1 q).re else 0) := by
    intro e q
    have s := hasD_sp ha x (src e) 1 q
    have t := hasD_sp ha x (tgt e) 1 q
    have h := hasDerivAt_re (((hasDerivAt_star' s).mul_const (m e)).fun_mul t)
    have ev : (fun s => (V src tgt m e (Rm x (grot a ha s) q)).re)
        = fun s => (star (sp (src e) 1 (Rm x (grot a ha s) q)) * m e
          * sp (tgt e) 1 (Rm x (grot a ha s) q)).re := by
      funext s; simp [V, sp]
    rw [ev]
    refine h.congr_deriv ?_
    simp only [Rm_zero]
    have tr : ∀ (p w : Q), ‖p‖ = 1 → (star p * w * p).re = w.re := by
      intro p w hp
      rw [re_mul_comm, ← mul_assoc, mul_star_one hp, one_mul]
    have z0 : ∀ y : I, sp y (0 : Q) q = 0 := fun y => mul_zero _
    have S1 : (∑ y, if x ≠ y ∧ src e = x ∧ tgt e = y then
          (star (sp x a q) * m e * sp y 1 q).re else 0)
        = if x ≠ tgt e ∧ src e = x then (star (sp x a q) * m e * sp (tgt e) 1 q).re else 0 := by
      rw [Finset.sum_eq_single (tgt e)]
      · simp
      · intro y _ hy; rw [if_neg]; rintro ⟨-, -, h⟩; exact hy h.symm
      · simp
    have S2 : (∑ y, if x ≠ y ∧ tgt e = x ∧ src e = y then
          (star (sp x a q) * star (m e) * sp y 1 q).re else 0)
        = if x ≠ src e ∧ tgt e = x then
          (star (sp x a q) * star (m e) * sp (src e) 1 q).re else 0 := by
      rw [Finset.sum_eq_single (src e)]
      · simp
      · intro y _ hy; rw [if_neg]; rintro ⟨-, -, h⟩; exact hy h.symm
      · simp
    have flip : ∀ (u w : Q), (star u * m e * w).re = (star w * star (m e) * u).re := by
      intro u w
      rw [← Quaternion.re_star (star u * m e * w), star_mul, star_mul, star_star, mul_assoc]
    rw [S1, S2]
    by_cases hs : src e = x <;> by_cases ht : tgt e = x
    · -- both ends at `x`: the plaquette is constant
      rw [if_neg (fun h => h.1 ht.symm), if_neg (fun h => h.1 hs.symm), add_zero]
      have d1 : sp (src e) (dl x a (src e) 1) q = (q x : Q) * a := by
        simp [sp, dl, hs]
      have d2 : sp (tgt e) (dl x a (tgt e) 1) q = (q x : Q) * a := by
        simp [sp, dl, ht]
      have d3 : sp (src e) 1 q = (q x : Q) := by rw [hs]; exact mul_one _
      have d4 : sp (tgt e) 1 q = (q x : Q) := by rw [ht]; exact mul_one _
      rw [d1, d2, d3, d4, Quaternion.re_add]
      have e1 : (star ((q x : Q) * a) * m e * (q x : Q)).re
          = -(a * (star (q x : Q) * m e * (q x : Q))).re := by
        rw [star_mul, star_unitIm ha]; simp only [neg_mul, mul_assoc, Quaternion.re_neg]
      have e2 : (star (q x : Q) * m e * ((q x : Q) * a)).re
          = (a * (star (q x : Q) * m e * (q x : Q))).re := by
        rw [← mul_assoc, re_mul_comm]
      rw [e1, e2, neg_add_cancel]
    · rw [if_pos ⟨fun h => ht h.symm, hs⟩, if_neg (fun h => ht h.2), add_zero]
      have d2 : sp (tgt e) (dl x a (tgt e) 1) q = 0 := by simp [sp, dl, ht]
      have d1 : sp (src e) (dl x a (src e) 1) q = sp x a q := by simp [sp, dl, hs]
      rw [d1, d2, mul_zero, add_zero]
    · rw [if_neg (fun h => hs h.2), if_pos ⟨fun h => hs h.symm, ht⟩, zero_add]
      have d1 : sp (src e) (dl x a (src e) 1) q = 0 := by simp [sp, dl, hs]
      have d2 : sp (tgt e) (dl x a (tgt e) 1) q = sp x a q := by simp [sp, dl, ht]
      rw [d1, d2, star_zero, zero_mul, zero_mul, zero_add, flip]
    · rw [if_neg (fun h => hs h.2), if_neg (fun h => ht h.2), add_zero]
      have d1 : sp (src e) (dl x a (src e) 1) q = 0 := by simp [sp, dl, hs]
      have d2 : sp (tgt e) (dl x a (tgt e) 1) q = 0 := by simp [sp, dl, ht]
      rw [d1, d2, star_zero, zero_mul, zero_mul, mul_zero, add_zero, Quaternion.re_zero]
  have field : ∀ q : I → G, (∑ e : E,
      ((∑ y, if x ≠ y ∧ src e = x ∧ tgt e = y then (star (sp x a q) * m e * sp y 1 q).re else 0)
      + ∑ y, if x ≠ y ∧ tgt e = x ∧ src e = y then
          (star (sp x a q) * star (m e) * sp y 1 q).re else 0))
      = P src tgt m x a (fun _ => 1) q := by
    intro q
    rw [Finset.sum_add_distrib, Finset.sum_comm]
    conv_lhs => arg 2; rw [Finset.sum_comm]
    rw [← Finset.sum_add_distrib]
    unfold P bil
    refine Finset.sum_congr rfl fun y _ => ?_
    unfold Km
    by_cases h : x = y
    · simp only [h, ne_eq, not_true_eq_false, false_and, if_false, Finset.sum_const_zero,
        add_zero, if_true, mul_zero, zero_mul]
      rfl
    simp only [ne_eq, h, not_false_eq_true, true_and, if_false]
    have push : ∀ (f : E → Q), (star (sp x a q) * (∑ e, f e) * sp y 1 q).re
        = ∑ e, (star (sp x a q) * f e * sp y 1 q).re := by
      intro f
      rw [Finset.mul_sum, Finset.sum_mul]
      have := map_sum (alL 1) (fun e => star (sp x a q) * f e * sp y 1 q) univ
      simp only [coe_alL, al_one] at this
      exact this
    rw [mul_add, add_mul, Quaternion.re_add, push, push]
    congr 1
    · refine Finset.sum_congr rfl fun e _ => ?_
      split_ifs
      · rfl
      · rw [mul_zero, zero_mul]
        rfl
    · refine Finset.sum_congr rfl fun e _ => ?_
      split_ifs
      · rfl
      · rw [mul_zero, zero_mul]
        rfl
  intro q
  have h := ((HasD.sum univ one q).const_mul β).exp
  refine h.congr_deriv ?_
  simp only [field, Rm_zero, rho]
  ring

/-! #### Bounds -/

variable (hrow : ∀ x, ∑ y, ‖Km src tgt m x y‖ ≤ 6)

lemma abs_bil (z y : I) (c d : Q) (q : I → G) :
    |bil src tgt m z y c d q| ≤ ‖c‖ * ‖Km src tgt m z y‖ * ‖d‖ := by
  refine (abs_re_le _).trans_eq ?_
  unfold sp
  rw [norm_mul, norm_mul, norm_star, norm_mul, norm_mul, norm_coe, norm_coe, one_mul, one_mul]

/-- The bound on a first derivative. -/
noncomputable def Mb (z x : I) : ℝ := if x = z then 6 else ‖Km src tgt m z x‖

lemma Mb_nonneg (z x : I) : 0 ≤ Mb src tgt m z x := by
  unfold Mb; split_ifs; exacts [by norm_num, norm_nonneg _]

/-- The first derivative `D_x^b h_z^a`. -/
noncomputable def D1 (z : I) (a : Q) (x : I) (b : Q) (q : I → G) : ℝ :=
  P src tgt m z (dl x b z a) (fun _ => 1) q + P src tgt m z a (fun y => dl x b y 1) q

lemma bil_zero_left (z y : I) (d : Q) (q : I → G) : bil src tgt m z y 0 d q = 0 := by
  unfold bil sp; rw [mul_zero, star_zero, zero_mul, zero_mul]; rfl

lemma bil_zero_right (z y : I) (c : Q) (q : I → G) : bil src tgt m z y c 0 q = 0 := by
  unfold bil sp; rw [mul_zero, mul_zero]; rfl

lemma P_zero_left (z : I) (d : I → Q) (q : I → G) : P src tgt m z 0 d q = 0 :=
  Finset.sum_eq_zero fun _ _ => bil_zero_left src tgt m _ _ _ _

lemma P_single (z : I) (c : Q) (d : I → Q) (x : I) (hd : ∀ y, y ≠ x → d y = 0) (q : I → G) :
    P src tgt m z c d q = bil src tgt m z x c (d x) q := by
  unfold P
  refine Finset.sum_eq_single x (fun y _ hy => ?_) (by simp)
  unfold bil sp
  rw [hd y hy, mul_zero, mul_zero, Quaternion.re_zero]

lemma bil_self (z : I) (c d : Q) (q : I → G) : bil src tgt m z z c d q = 0 := by
  unfold bil; rw [Km_self, mul_zero, zero_mul, Quaternion.re_zero]

lemma D1_eq (z : I) (a : Q) (x : I) (b : Q) (q : I → G) :
    D1 src tgt m z a x b q
      = if x = z then P src tgt m z (b * a) (fun _ => 1) q else bil src tgt m z x a b q := by
  have s : P src tgt m z a (fun y => dl x b y 1) q = bil src tgt m z x a b q := by
    rw [P_single src tgt m z a (fun y => dl x b y 1) x (fun y hy => if_neg hy)]
    simp [dl]
  unfold D1
  rw [s]
  split_ifs with h
  · rw [h, bil_self, add_zero]; simp [dl]
  · have : dl x b z a = 0 := if_neg (Ne.symm h)
    rw [this, P_zero_left, zero_add]

include hrow in
lemma abs_P (z : I) (c : Q) (hc : ‖c‖ ≤ 1) (q : I → G) :
    |P src tgt m z c (fun _ => 1) q| ≤ 6 := by
  refine (Finset.abs_sum_le_sum_abs _ _).trans (le_trans (Finset.sum_le_sum fun y _ => ?_)
    (hrow z))
  refine (abs_bil src tgt m z y c 1 q).trans ?_
  rw [norm_one, mul_one]
  exact mul_le_of_le_one_left (norm_nonneg _) hc

section Frame
variable {X Y : Q} (hF : Frame X Y)

include hF in
/-- `Σ (D h)² ≤ 2 M²` over the two transverse directions. -/
lemma frob (z x : I) (hrow : ∀ x, ∑ y, ‖Km src tgt m x y‖ ≤ 6) (q : I → G) :
    D1 src tgt m z Y x Y q ^ 2 + D1 src tgt m z Y x (X * Y) q ^ 2
      + D1 src tgt m z (X * Y) x Y q ^ 2 + D1 src tgt m z (X * Y) x (X * Y) q ^ 2
      ≤ 2 * Mb src tgt m z x ^ 2 := by
  have uY := hF.hY
  have uZ := hF.Z
  have sY : star Y = -Y := star_unitIm uY
  have sZ : star (X * Y) = -(X * Y) := star_unitIm uZ
  have YY : Y * Y = -1 := uY.mul_self
  have ZZ : (X * Y) * (X * Y) = -1 := uZ.mul_self
  have YZ : Y * (X * Y) = X := hF.YZ
  have ZY : (X * Y) * Y = -X := hF.ZY
  have key : ∀ W : Q, ‖W‖ ≤ Mb src tgt m z x →
      (-W).re ^ 2 + (W * X).re ^ 2 + (-(W * X)).re ^ 2 + (-W).re ^ 2
        ≤ 2 * Mb src tgt m z x ^ 2 := by
    intro W hW
    have h := (re_sq_two (W := W) hF.hX).trans (pow_le_pow_left₀ (norm_nonneg _) hW 2)
    simp only [Quaternion.re_neg, neg_sq]
    linarith
  simp only [D1_eq]
  by_cases h : x = z
  · simp only [if_pos h]
    set g := ∑ y, Km src tgt m z y * (q y : Q) with hg
    set W := star (q z : Q) * g with hW
    have eP : ∀ c : Q, P src tgt m z c (fun _ => 1) q = (star c * W).re := by
      intro c
      have : ∀ y, bil src tgt m z y c 1 q = (star c * star (q z : Q) *
          (Km src tgt m z y * (q y : Q))).re := by
        intro y; unfold bil sp; rw [mul_one, star_mul, mul_assoc]
      unfold P
      simp only [this]
      rw [hW, hg, ← mul_assoc, Finset.mul_sum]
      have := map_sum (alL 1) (fun y => star c * star (q z : Q) * (Km src tgt m z y * (q y : Q)))
        univ
      simp only [coe_alL, al_one] at this
      exact this.symm
    have nW : ‖W‖ ≤ Mb src tgt m z x := by
      rw [hW, norm_mul, norm_star, norm_coe, one_mul, hg, Mb, if_pos h]
      refine (norm_sum_le _ _).trans (le_trans (Finset.sum_le_sum fun y _ => ?_) (hrow z))
      rw [norm_mul, norm_coe, mul_one]
    have comm : ∀ c : Q, (star c * W).re = (W * star c).re := fun c => re_mul_comm _ _
    have a1 : (star (Y * Y) * W).re = (-W).re := by rw [YY]; simp
    have a2 : (star ((X * Y) * Y) * W).re = (W * X).re := by
      rw [ZY, comm, star_neg, star_unitIm hF.hX, neg_neg]
    have a3 : (star (Y * (X * Y)) * W).re = (-(W * X)).re := by
      rw [YZ, comm, star_unitIm hF.hX, mul_neg]
    have a4 : (star ((X * Y) * (X * Y)) * W).re = (-W).re := by rw [ZZ]; simp
    rw [eP, eP, eP, eP, a1, a2, a3, a4]
    exact key W nW
  · simp only [if_neg h]
    set W := star (q z : Q) * Km src tgt m z x * (q x : Q) with hW
    have nW : ‖W‖ ≤ Mb src tgt m z x := by
      rw [hW, norm_mul, norm_mul, norm_star, norm_coe, norm_coe, one_mul, mul_one, Mb, if_neg h]
    have eb : ∀ c d : Q, bil src tgt m z x c d q = (W * (d * star c)).re := by
      intro c d
      unfold bil sp
      rw [← mul_assoc W, re_mul_comm (W * d), star_mul, hW]
      simp only [mul_assoc]
    have a1 : (W * (Y * star Y)).re = (-W).re * (-1) := by rw [sY, mul_neg, YY]; simp
    have a2 : (W * ((X * Y) * star Y)).re = (W * X).re := by rw [sY, mul_neg, ZY, neg_neg]
    have a3 : (W * (Y * star (X * Y))).re = (-(W * X)).re := by rw [sZ, mul_neg, YZ, mul_neg]
    have a4 : (W * ((X * Y) * star (X * Y))).re = (-W).re * (-1) := by
      rw [sZ, mul_neg, ZZ]; simp
    rw [eb, eb, eb, eb, a1, a2, a3, a4]
    have := key W nW
    simpa using this

end Frame

/-- The second derivative `D_{x'}^{b'} D_x^b h_z^a`. -/
noncomputable def D2 (z : I) (a : Q) (x : I) (b : Q) (x' : I) (b' : Q) (q : I → G) : ℝ :=
  (P src tgt m z (dl x' b' z (dl x b z a)) (fun _ => 1) q
    + P src tgt m z (dl x b z a) (fun y => dl x' b' y 1) q)
  + (P src tgt m z (dl x' b' z a) (fun y => dl x b y 1) q
    + P src tgt m z a (fun y => dl x' b' y (dl x b y 1)) q)

lemma hasD_D1 {b' : Q} (hb' : UnitIm b') (x' z : I) (a : Q) (x : I) (b : Q) :
    HasD hb' x' (D1 src tgt m z a x b) (D2 src tgt m z a x b x' b') :=
  (hasD_P src tgt m hb' x' z (dl x b z a) (fun _ => 1)).add
    (hasD_P src tgt m hb' x' z a (fun y => dl x b y 1))

lemma cont_D1 (z : I) (a : Q) (x : I) (b : Q) : Continuous (D1 src tgt m z a x b) :=
  (cont_P src tgt m _ _ _).add (cont_P src tgt m _ _ _)

lemma cont_D2 (z : I) (a : Q) (x : I) (b : Q) (x' : I) (b' : Q) :
    Continuous (D2 src tgt m z a x b x' b') :=
  ((cont_P src tgt m _ _ _).add (cont_P src tgt m _ _ _)).add
    ((cont_P src tgt m _ _ _).add (cont_P src tgt m _ _ _))

/-- **Third derivatives.** `D_w^{e} D_{σx}^{b'} D_x^{b} h_z^a`, `w = σ z`, is at most `1` if
`x = z` and vanishes otherwise; similarly with the roles of `z` and `w` exchanged. -/
lemma third (σ : I → I) (inj : Function.Injective σ) (h1 : ∀ x, σ x ≠ x)
    (h2 : ∀ x, σ (σ x) ≠ x) (hK : ∀ z, ‖Km src tgt m z (σ z)‖ ≤ 1)
    (z x : I) {a a' b b' : Q} (ua : UnitIm a) (ua' : UnitIm a') (ub : UnitIm b) (ub' : UnitIm b') :
    (∃ G : (I → G) → ℝ, HasD ua' (σ z) (D2 src tgt m z a x b (σ x) b') G ∧ Continuous G ∧
      ∀ q, |G q| ≤ if x = z then 1 else 0) ∧
    (∃ G : (I → G) → ℝ, HasD ua z (D2 src tgt m (σ z) a' x b (σ x) b') G ∧ Continuous G ∧
      ∀ q, |G q| ≤ if x = z then 1 else 0) := by
  have zero : ∀ {c : Q} (hc : UnitIm c) (y : I) (F : (I → G) → ℝ), F = (fun _ => 0) →
      ∀ (r : ℝ), 0 ≤ r → ∃ G : (I → G) → ℝ, HasD hc y F G ∧ Continuous G ∧ ∀ q, |G q| ≤ r := by
    intro c hc y F hF r hr
    refine ⟨fun _ => 0, ?_, continuous_const, fun _ => by simpa using hr⟩
    intro q; rw [hF]; exact hasDerivAt_const _ _
  have r0 : (0 : ℝ) ≤ if x = z then 1 else 0 := by split_ifs <;> norm_num
  have de : ∀ (z' : I) (c : Q) (x0 : I) (b0 : Q) (x1 : I) {b1 : Q} (u1 : UnitIm b1),
      HasD u1 x1 (D1 src tgt m z' c x0 b0) (D2 src tgt m z' c x0 b0 x1 b1) :=
    fun z' c x0 b0 x1 _ u1 => hasD_D1 src tgt m u1 x1 z' c x0 b0
  have uniq : ∀ {c : Q} (hc : UnitIm c) (y : I) (F F1 F2 : (I → G) → ℝ),
      HasD hc y F F1 → HasD hc y F F2 → F1 = F2 :=
    fun _ _ _ _ _ u v => funext fun q => (u q).unique (v q)
  have bound : ∀ (z' y : I) (c d : Q), ‖c‖ = 1 → ‖d‖ = 1 → ‖Km src tgt m z' y‖ ≤ 1 →
      ∀ q, |bil src tgt m z' y c d q| ≤ 1 := by
    intro z' y c d hc hd hk q
    refine (abs_bil src tgt m z' y c d q).trans ?_
    rw [hc, hd, one_mul, mul_one]; exact hk
  have nm : ∀ {c d : Q}, UnitIm c → UnitIm d → ‖c * d‖ = 1 := by
    intro c d hc hd; rw [norm_mul, hc.norm, hd.norm, one_mul]
  have wz : σ z ≠ z := h1 z
  constructor
  · by_cases hx : x = z
    · subst hx
      -- `D1 = P z (b a) 1`, then `bil z w (b a) b'`, then `bil z w (b a) (a' b')`
      have eF : D2 src tgt m x a x b (σ x) b' = bil src tgt m x (σ x) (b * a) b' := by
        have e1 : D1 src tgt m x a x b = P src tgt m x (b * a) (fun _ => 1) :=
          funext fun q => by rw [D1_eq, if_pos rfl]
        have h := hasD_P src tgt m ub' (σ x) x (b * a) (fun _ => 1)
        rw [← e1] at h
        rw [uniq ub' (σ x) _ _ _ (de x a x b (σ x) ub') h]
        funext q
        have d0 : dl (σ x) b' x (b * a) = 0 := if_neg (Ne.symm wz)
        rw [d0, P_zero_left, zero_add,
          P_single src tgt m x (b * a) (fun y => dl (σ x) b' y 1) (σ x) (fun y hy => if_neg hy)]
        simp [dl]
      refine ⟨bil src tgt m x (σ x) (b * a) (a' * b'), ?_, cont_bil _ _ _ _ _ _ _, fun q => ?_⟩
      · rw [eF]
        have h := hasD_bil src tgt m ua' (σ x) x (σ x) (b * a) b'
        refine fun q => (h q).congr_deriv ?_
        have d0 : dl (σ x) a' x (b * a) = 0 := if_neg (Ne.symm wz)
        have d1 : dl (σ x) a' (σ x) b' = a' * b' := if_pos rfl
        rw [d0, d1]
        dsimp only
        rw [bil_zero_left, zero_add]
      · rw [if_pos rfl]
        exact bound _ _ _ _ (nm ub ua) (nm ua' ub') (hK x) q
    · have e1 : D1 src tgt m z a x b = bil src tgt m z x a b :=
        funext fun q => by rw [D1_eq, if_neg hx]
      have h := hasD_bil src tgt m ub' (σ x) z x a b
      rw [← e1] at h
      have eF := uniq ub' (σ x) _ _ _ (de z a x b (σ x) ub') h
      have d0 : dl (σ x) b' x b = 0 := if_neg (Ne.symm (h1 x))
      have b0 : ∀ q, bil src tgt m z x a 0 q = 0 := fun q => bil_zero_right src tgt m _ _ _ q
      by_cases hs : z = σ x
      · have eF' : D2 src tgt m z a x b (σ x) b' = bil src tgt m z x (b' * a) b := by
          rw [eF]; funext q
          have d1 : dl (σ x) b' z a = b' * a := if_pos hs
          rw [d0, d1, b0, add_zero]
        refine ⟨fun _ => 0, ?_, continuous_const, fun _ => by simpa using r0⟩
        rw [eF']
        refine fun q => (hasD_bil src tgt m ua' (σ z) z x (b' * a) b q).congr_deriv ?_
        have d2 : dl (σ z) a' z (b' * a) = 0 := if_neg (Ne.symm wz)
        have d3 : dl (σ z) a' x b = 0 := by
          refine if_neg (fun h => ?_)
          exact h2 z (by rw [← h, ← hs])
        rw [d2, d3]
        dsimp only
        rw [bil_zero_left, bil_zero_right, add_zero]
      · refine zero ua' (σ z) _ ?_ _ r0
        rw [eF]; funext q
        have d1 : dl (σ x) b' z a = 0 := if_neg hs
        rw [d0, d1, b0, bil_zero_left, add_zero]
  · by_cases hw : x = σ z
    · have nx : x ≠ z := fun h => wz (hw.symm.trans h)
      have e1 : D1 src tgt m (σ z) a' x b = P src tgt m (σ z) (b * a') (fun _ => 1) :=
        funext fun q => by rw [D1_eq, if_pos hw]
      have h := hasD_P src tgt m ub' (σ x) (σ z) (b * a') (fun _ => 1)
      rw [← e1] at h
      have eF := uniq ub' (σ x) _ _ _ (de (σ z) a' x b (σ x) ub') h
      have eF' : D2 src tgt m (σ z) a' x b (σ x) b'
          = bil src tgt m (σ z) (σ x) (b * a') b' := by
        rw [eF]; funext q
        have d0 : dl (σ x) b' (σ z) (b * a') = 0 := by
          refine if_neg (fun h => ?_)
          exact nx (inj h).symm
        rw [d0, P_zero_left, zero_add,
          P_single src tgt m (σ z) (b * a') (fun y => dl (σ x) b' y 1) (σ x) (fun y hy => if_neg hy)]
        simp [dl]
      refine ⟨fun _ => 0, ?_, continuous_const, fun _ => by simpa using r0⟩
      rw [eF']
      refine fun q => (hasD_bil src tgt m ua z (σ z) (σ x) (b * a') b' q).congr_deriv ?_
      have d2 : dl z a (σ z) (b * a') = 0 := if_neg wz
      have d3 : dl z a (σ x) b' = 0 := by
        refine if_neg (fun h => ?_)
        rw [hw] at h
        exact (show σ (σ z) ≠ z from h2 z) h
      rw [d2, d3]
      dsimp only
      rw [bil_zero_left, bil_zero_right, add_zero]
    · have e1 : D1 src tgt m (σ z) a' x b = bil src tgt m (σ z) x a' b :=
        funext fun q => by rw [D1_eq, if_neg hw]
      have h := hasD_bil src tgt m ub' (σ x) (σ z) x a' b
      rw [← e1] at h
      have eF := uniq ub' (σ x) _ _ _ (de (σ z) a' x b (σ x) ub') h
      have d0 : dl (σ x) b' x b = 0 := if_neg (Ne.symm (h1 x))
      have b0 : ∀ q, bil src tgt m (σ z) x a' 0 q = 0 := fun q => bil_zero_right src tgt m _ _ _ q
      by_cases hx : x = z
      · subst hx
        have eF' : D2 src tgt m (σ x) a' x b (σ x) b' = bil src tgt m (σ x) x (b' * a') b := by
          rw [eF]; funext q
          have d1 : dl (σ x) b' (σ x) a' = b' * a' := if_pos rfl
          rw [d0, d1, b0, add_zero]
        refine ⟨bil src tgt m (σ x) x (b' * a') (a * b), ?_, cont_bil _ _ _ _ _ _ _,
          fun q => ?_⟩
        · rw [eF']
          refine fun q => (hasD_bil src tgt m ua x (σ x) x (b' * a') b q).congr_deriv ?_
          have d2 : dl x a (σ x) (b' * a') = 0 := if_neg wz
          have d3 : dl x a x b = a * b := if_pos rfl
          rw [d2, d3]
          dsimp only
          rw [bil_zero_left, zero_add]
        · rw [if_pos rfl]
          refine bound _ _ _ _ (nm ub' ua') (nm ua ub) ?_ q
          rw [Km_star, norm_star]; exact hK x
      · refine zero ua z _ ?_ _ r0
        rw [eF]; funext q
        have d1 : dl (σ x) b' (σ z) a' = 0 := by
          refine if_neg (fun h => ?_)
          exact hx (inj h).symm
        rw [d0, d1, b0, bil_zero_left, add_zero]

/-! #### The Ward identity -/

section Ident
variable (σ : I → I) (h1 : ∀ x, σ x ≠ x) (β : ℝ) {X Y : Q} (hF : Frame X Y)

/-- The local field `h_z^a`. -/
noncomputable def hh (z : I) (a : Q) : (I → G) → ℝ := P src tgt m z a (fun _ => 1)

/-- `h_x^Y h_{σx}^Z - h_x^Z h_{σx}^Y`. -/
noncomputable def Gp (Y X : Q) (x : I) (q : I → G) : ℝ :=
  hh src tgt m x Y q * hh src tgt m (σ x) (X * Y) q
    - hh src tgt m x (X * Y) q * hh src tgt m (σ x) Y q

/-- `𝒮 = ρ⁻¹ 𝒜 ρ`. -/
noncomputable def Sc (Y X : Q) (q : I → G) : ℝ :=
  ∑ x, (β * (bil src tgt m (σ x) x (X * Y) Y q - bil src tgt m (σ x) x Y (X * Y) q)
    + β ^ 2 * Gp src tgt m σ Y X x q)

lemma cont_hh (z : I) (a : Q) : Continuous (hh src tgt m z a) := cont_P src tgt m _ _ _

lemma cont_Gp (x : I) : Continuous (Gp src tgt m σ Y X x) :=
  ((cont_hh src tgt m _ _).mul (cont_hh src tgt m _ _)).sub
    ((cont_hh src tgt m _ _).mul (cont_hh src tgt m _ _))

lemma cont_Sc : Continuous (Sc src tgt m σ β Y X) :=
  continuous_finset_sum _ fun _ _ =>
    (continuous_const.mul ((cont_bil src tgt m _ _ _ _).sub (cont_bil src tgt m _ _ _ _))).add
      (continuous_const.mul (cont_Gp src tgt m σ _))

include h1 in
/-- One term `D_x^b D_{σx}^{b'} ρ`, moved onto `F`. -/
lemma two_parts {b b' : Q} (ub : UnitIm b) (ub' : UnitIm b') (x : I)
    {F F1 F12 : (I → G) → ℝ} (d1 : HasD ub x F F1) (d2 : HasD ub' (σ x) F1 F12)
    (c0 : Continuous F) (c1 : Continuous F1) (c2 : Continuous F12) :
    ∫ q, F q * ((β * bil src tgt m (σ x) x b' b q
        + β ^ 2 * (hh src tgt m (σ x) b' q * hh src tgt m x b q)) * rho src tgt m β q) ∂μI I
      = ∫ q, F12 q * rho src tgt m β q ∂μI I := by
  have r' := hasD_rho src tgt m β ub' (σ x)
  have cr := cont_rho src tgt m β
  have crd : Continuous (fun q => β * hh src tgt m (σ x) b' q * rho src tgt m β q) :=
    (continuous_const.mul (cont_hh src tgt m _ _)).mul cr
  have e : HasD ub x (fun q => β * hh src tgt m (σ x) b' q * rho src tgt m β q)
      (fun q => (β * bil src tgt m (σ x) x b' b q
        + β ^ 2 * (hh src tgt m (σ x) b' q * hh src tgt m x b q)) * rho src tgt m β q) := by
    intro q
    have a1 : HasD ub x (hh src tgt m (σ x) b') (D1 src tgt m (σ x) b' x b) :=
      hasD_P src tgt m ub x (σ x) b' (fun _ => 1)
    have h := ((a1 q).const_mul β).fun_mul (hasD_rho src tgt m β ub x q)
    refine h.congr_deriv ?_
    rw [D1_eq, if_neg (Ne.symm (h1 x)), Rm_zero]
    simp only [hh]
    ring
  have ce : Continuous (fun q => (β * bil src tgt m (σ x) x b' b q
      + β ^ 2 * (hh src tgt m (σ x) b' q * hh src tgt m x b q)) * rho src tgt m β q) :=
    ((continuous_const.mul (cont_bil src tgt m _ _ _ _)).add (continuous_const.mul
      ((cont_hh src tgt m _ _).mul (cont_hh src tgt m _ _)))).mul cr
  have s1 := anti e d1 crd ce c0 c1
  have s2 := anti r' d2 cr crd c1 c2
  have k1 : ∫ q, F q * ((β * bil src tgt m (σ x) x b' b q
        + β ^ 2 * (hh src tgt m (σ x) b' q * hh src tgt m x b q)) * rho src tgt m β q) ∂μI I
      = -∫ q, (β * hh src tgt m (σ x) b' q * rho src tgt m β q) * F1 q ∂μI I := by
    rw [← s1]; exact integral_congr_ae (Filter.Eventually.of_forall fun q => mul_comm _ _)
  have k2 : ∫ q, (β * hh src tgt m (σ x) b' q * rho src tgt m β q) * F1 q ∂μI I
      = -∫ q, F12 q * rho src tgt m β q ∂μI I := by
    have : ∫ q, (β * P src tgt m (σ x) b' (fun _ => 1) q * rho src tgt m β q) * F1 q ∂μI I
        = -∫ q, rho src tgt m β q * F12 q ∂μI I := s2
    unfold hh
    rw [this]
    congr 1
    exact integral_congr_ae (Filter.Eventually.of_forall fun q => mul_comm _ _)
  rw [k1, k2, neg_neg]

include h1 in
/-- **Symmetry of `𝒜`**: `∫ F 𝒮 ρ = Σ_x ∫ (𝒜_x F) ρ`. -/
lemma ward {F : (I → G) → ℝ} (c0 : Continuous F) (FY FZ FYZ FZY : I → (I → G) → ℝ)
    (dY : ∀ x, HasD hF.hY x F (FY x)) (dZ : ∀ x, HasD hF.Z x F (FZ x))
    (dYZ : ∀ x, HasD hF.Z (σ x) (FY x) (FYZ x)) (dZY : ∀ x, HasD hF.hY (σ x) (FZ x) (FZY x))
    (cY : ∀ x, Continuous (FY x)) (cZ : ∀ x, Continuous (FZ x))
    (cYZ : ∀ x, Continuous (FYZ x)) (cZY : ∀ x, Continuous (FZY x)) :
    ∫ q, F q * (Sc src tgt m σ β Y X q * rho src tgt m β q) ∂μI I
      = ∑ x, ∫ q, (FYZ x q - FZY x q) * rho src tgt m β q ∂μI I := by
  have cr := cont_rho src tgt m β
  have ct : ∀ (x : I) (b b' : Q), Continuous (fun q => F q * ((β * bil src tgt m (σ x) x b' b q
      + β ^ 2 * (hh src tgt m (σ x) b' q * hh src tgt m x b q)) * rho src tgt m β q)) :=
    fun x b b' => c0.mul (((continuous_const.mul (cont_bil src tgt m _ _ _ _)).add
      (continuous_const.mul ((cont_hh src tgt m _ _).mul (cont_hh src tgt m _ _)))).mul cr)
  have e : ∀ q, F q * (Sc src tgt m σ β Y X q * rho src tgt m β q) = ∑ x,
      (F q * ((β * bil src tgt m (σ x) x (X * Y) Y q
          + β ^ 2 * (hh src tgt m (σ x) (X * Y) q * hh src tgt m x Y q)) * rho src tgt m β q)
        - F q * ((β * bil src tgt m (σ x) x Y (X * Y) q
          + β ^ 2 * (hh src tgt m (σ x) Y q * hh src tgt m x (X * Y) q))
            * rho src tgt m β q)) := by
    intro q
    unfold Sc Gp
    rw [Finset.sum_mul, Finset.mul_sum]
    exact Finset.sum_congr rfl fun x _ => by ring
  simp_rw [e]
  rw [integral_finset_sum]
  swap
  · exact fun x _ => integrable_of_cont _ ((ct x Y (X * Y)).sub (ct x (X * Y) Y))
  refine Finset.sum_congr rfl fun x _ => ?_
  have i1 : Integrable _ (μI I) := integrable_of_cont (μI I) (ct x Y (X * Y))
  have i2 : Integrable _ (μI I) := integrable_of_cont (μI I) (ct x (X * Y) Y)
  have i3 : Integrable (fun q => FYZ x q * rho src tgt m β q) (μI I) :=
    integrable_of_cont _ ((cYZ x).mul cr)
  have i4 : Integrable (fun q => FZY x q * rho src tgt m β q) (μI I) :=
    integrable_of_cont _ ((cZY x).mul cr)
  rw [integral_sub i1 i2,
    two_parts src tgt m σ h1 β hF.hY hF.Z x (dY x) (dYZ x) c0 (cY x) (cYZ x),
    two_parts src tgt m σ h1 β hF.Z hF.hY x (dZ x) (dZY x) c0 (cZ x) (cZY x),
    ← integral_sub i3 i4]
  exact integral_congr_ae (Filter.Eventually.of_forall fun q => by ring)

/-- `𝒜_x G_z`, expanded. -/
noncomputable def AG (Y X : Q) (z x : I) (q : I → G) : ℝ :=
  let Z := X * Y
  let w := σ z
  let d2 := fun (i : I) (a b b' : Q) => D2 src tgt m i a x b (σ x) b' q
  let h := fun (i : I) (a : Q) => hh src tgt m i a q
  let l := fun (i : I) (a b : Q) => D1 src tgt m i a x b q
  let r := fun (i : I) (a b : Q) => D1 src tgt m i a (σ x) b q
  ((d2 z Y Y Z * h w Z + l z Y Y * r w Z Z + r z Y Z * l w Z Y + h z Y * d2 w Z Y Z)
    - (d2 z Z Y Z * h w Y + l z Z Y * r w Y Z + r z Z Z * l w Y Y + h z Z * d2 w Y Y Z))
  - ((d2 z Y Z Y * h w Z + l z Y Z * r w Z Y + r z Y Y * l w Z Z + h z Y * d2 w Z Z Y)
    - (d2 z Z Z Y * h w Y + l z Z Z * r w Y Y + r z Z Y * l w Y Z + h z Z * d2 w Y Z Y))

include h1 hF in
lemma ward_G (z : I) :
    ∫ q, Gp src tgt m σ Y X z q * (Sc src tgt m σ β Y X q * rho src tgt m β q) ∂μI I
      = ∑ x, ∫ q, AG src tgt m σ Y X z x q * rho src tgt m β q ∂μI I := by
  set w := σ z with hw
  have dh : ∀ (i : I) (a : Q) (x : I) {b : Q} (ub : UnitIm b),
      HasD ub x (hh src tgt m i a) (D1 src tgt m i a x b) :=
    fun i a x _ ub => hasD_P src tgt m ub x i a (fun _ => 1)
  have neg : ∀ {a : Q} {ua : UnitIm a} {x : I} {F F' H H' : (I → G) → ℝ},
      HasD ua x F F' → HasD ua x H H' →
      HasD ua x (fun q => F q - H q) (fun q => F' q - H' q) := fun h k q => (h q).sub (k q)
  set Z := X * Y with hZ
  have cD1 : ∀ (i : I) (a : Q) (x : I) (b : Q), Continuous (D1 src tgt m i a x b) :=
    cont_D1 src tgt m
  have cD2 : ∀ (i : I) (a : Q) (x : I) (b : Q) (x' : I) (b' : Q),
      Continuous (D2 src tgt m i a x b x' b') := cont_D2 src tgt m
  have ch : ∀ (i : I) (a : Q), Continuous (hh src tgt m i a) := cont_hh src tgt m
  -- first derivative of `G_z`
  set F1 := fun (x : I) (b : Q) (q : I → G) =>
    (D1 src tgt m z Y x b q * hh src tgt m w Z q + hh src tgt m z Y q * D1 src tgt m w Z x b q)
    - (D1 src tgt m z Z x b q * hh src tgt m w Y q + hh src tgt m z Z q * D1 src tgt m w Y x b q)
    with hF1
  have dF : ∀ (x : I) {b : Q} (ub : UnitIm b), HasD ub x (Gp src tgt m σ Y X z) (F1 x b) :=
    fun x _ ub => neg ((dh z Y x ub).mul (dh w Z x ub)) ((dh z Z x ub).mul (dh w Y x ub))
  set F2 := fun (x : I) (b b' : Q) (q : I → G) =>
    ((D2 src tgt m z Y x b (σ x) b' q * hh src tgt m w Z q
        + D1 src tgt m z Y x b q * D1 src tgt m w Z (σ x) b' q)
      + (D1 src tgt m z Y (σ x) b' q * D1 src tgt m w Z x b q
        + hh src tgt m z Y q * D2 src tgt m w Z x b (σ x) b' q))
    - ((D2 src tgt m z Z x b (σ x) b' q * hh src tgt m w Y q
        + D1 src tgt m z Z x b q * D1 src tgt m w Y (σ x) b' q)
      + (D1 src tgt m z Z (σ x) b' q * D1 src tgt m w Y x b q
        + hh src tgt m z Z q * D2 src tgt m w Y x b (σ x) b' q))
    with hF2
  have dF2 : ∀ (x : I) (b : Q) {b' : Q} (ub' : UnitIm b'), HasD ub' (σ x) (F1 x b) (F2 x b b') :=
    fun x b _ ub' => neg
      (((hasD_D1 src tgt m ub' (σ x) z Y x b).mul (dh w Z (σ x) ub')).add
        ((dh z Y (σ x) ub').mul (hasD_D1 src tgt m ub' (σ x) w Z x b)))
      (((hasD_D1 src tgt m ub' (σ x) z Z x b).mul (dh w Y (σ x) ub')).add
        ((dh z Z (σ x) ub').mul (hasD_D1 src tgt m ub' (σ x) w Y x b)))
  have cF1 : ∀ x b, Continuous (F1 x b) := fun x b =>
    (((cD1 _ _ _ _).mul (ch _ _)).add ((ch _ _).mul (cD1 _ _ _ _))).sub
      (((cD1 _ _ _ _).mul (ch _ _)).add ((ch _ _).mul (cD1 _ _ _ _)))
  have cF2 : ∀ x b b', Continuous (F2 x b b') := fun x b b' =>
    ((((cD2 _ _ _ _ _ _).mul (ch _ _)).add ((cD1 _ _ _ _).mul (cD1 _ _ _ _))).add
      (((cD1 _ _ _ _).mul (cD1 _ _ _ _)).add ((ch _ _).mul (cD2 _ _ _ _ _ _)))).sub
    ((((cD2 _ _ _ _ _ _).mul (ch _ _)).add ((cD1 _ _ _ _).mul (cD1 _ _ _ _))).add
      (((cD1 _ _ _ _).mul (cD1 _ _ _ _)).add ((ch _ _).mul (cD2 _ _ _ _ _ _))))
  have h := ward src tgt m σ h1 β hF (F := Gp src tgt m σ Y X z) (cont_Gp src tgt m σ z)
    (fun x => F1 x Y) (fun x => F1 x Z) (fun x => F2 x Y Z) (fun x => F2 x Z Y)
    (fun x => dF x hF.hY) (fun x => dF x hF.Z) (fun x => dF2 x Y hF.Z)
    (fun x => dF2 x Z hF.hY) (fun x => cF1 x Y) (fun x => cF1 x Z) (fun x => cF2 x Y Z)
    (fun x => cF2 x Z Y)
  rw [h]
  refine Finset.sum_congr rfl fun x _ => integral_congr_ae
    (Filter.Eventually.of_forall fun q => ?_)
  simp only [AG, hF2, ← hZ, ← hw]
  ring

end Ident

/-! #### The estimate of `∫ 𝒮² ρ` -/

include hrow in
/-- `∫ (𝒜_x G_z) ρ ≤ (2 (M M + M M) + 8 [x = z]/β) Z`. -/
lemma AG_le (σ : I → I) (inj : Function.Injective σ) (h1 : ∀ x, σ x ≠ x)
    (h2 : ∀ x, σ (σ x) ≠ x) (hK : ∀ z, ‖Km src tgt m z (σ z)‖ ≤ 1) {β : ℝ} (hβ : 0 < β)
    {X Y : Q} (hF : Frame X Y) (z x : I) :
    ∫ q, AG src tgt m σ Y X z x q * rho src tgt m β q ∂μI I ≤
      (2 * (Mb src tgt m z x * Mb src tgt m (σ z) (σ x)
          + Mb src tgt m z (σ x) * Mb src tgt m (σ z) x)
        + 8 / β * (if x = z then 1 else 0)) * ∫ q, rho src tgt m β q ∂μI I := by
  set w := σ z with hw
  set Z := X * Y with hZ
  have cr := cont_rho src tgt m β
  have cD1 : ∀ (i : I) (a : Q) (x : I) (b : Q), Continuous (D1 src tgt m i a x b) :=
    cont_D1 src tgt m
  have cD2 : ∀ (i : I) (a : Q) (x : I) (b : Q) (x' : I) (b' : Q),
      Continuous (D2 src tgt m i a x b x' b') := cont_D2 src tgt m
  have ch : ∀ (i : I) (a : Q), Continuous (hh src tgt m i a) := cont_hh src tgt m
  -- the second derivative terms, by one more integration by parts
  have second : ∀ (a a' b b' : Q), UnitIm a → UnitIm a' → UnitIm b → UnitIm b' →
      |∫ q, D2 src tgt m z a x b (σ x) b' q * hh src tgt m w a' q * rho src tgt m β q ∂μI I|
        ≤ (if x = z then 1 else 0) / β * ∫ q, rho src tgt m β q ∂μI I ∧
      |∫ q, hh src tgt m z a q * D2 src tgt m w a' x b (σ x) b' q * rho src tgt m β q ∂μI I|
        ≤ (if x = z then 1 else 0) / β * ∫ q, rho src tgt m β q ∂μI I := by
    intro a a' b b' ua ua' ub ub'
    have core : ∀ {c : Q} (uc : UnitIm c) (y : I) (F G : (I → G) → ℝ), HasD uc y F G →
        Continuous F → Continuous G → (∀ q, |G q| ≤ if x = z then 1 else 0) →
        |∫ q, F q * hh src tgt m y c q * rho src tgt m β q ∂μI I|
          ≤ (if x = z then 1 else 0) / β * ∫ q, rho src tgt m β q ∂μI I := by
      intro c uc y F G d cF cG bG
      have r := hasD_rho src tgt m β uc y
      have crd : Continuous (fun q => β * P src tgt m y c (fun _ => 1) q * rho src tgt m β q) :=
        (continuous_const.mul (ch y c)).mul cr
      have s := anti r d cr crd cF cG
      have e : ∫ q, (β * P src tgt m y c (fun _ => 1) q * rho src tgt m β q) * F q ∂μI I
          = β * ∫ q, F q * hh src tgt m y c q * rho src tgt m β q ∂μI I := by
        rw [← integral_const_mul]
        exact integral_congr_ae (Filter.Eventually.of_forall fun q => by simp only [hh]; ring)
      rw [e] at s
      have b1 : |∫ q, rho src tgt m β q * G q ∂μI I|
          ≤ (if x = z then 1 else 0) * ∫ q, rho src tgt m β q ∂μI I := by
        rw [← integral_const_mul, ← Real.norm_eq_abs]
        refine norm_integral_le_of_norm_le (integrable_of_cont _ (continuous_const.mul cr))
          (Filter.Eventually.of_forall fun q => ?_)
        have p : 0 < rho src tgt m β q := Real.exp_pos _
        rw [Real.norm_eq_abs, abs_mul, abs_of_pos p, mul_comm]
        exact mul_le_mul_of_nonneg_right (bG q) p.le
      rw [← abs_neg, ← s, abs_mul, abs_of_pos hβ] at b1
      rw [div_mul_eq_mul_div, le_div_iff₀ hβ, mul_comm]
      exact b1
    obtain ⟨⟨G1, d1, c1, b1⟩, ⟨G2, d2, c2, b2⟩⟩ :=
      third src tgt m σ inj h1 h2 hK z x ua ua' ub ub'
    refine ⟨core ua' w _ G1 d1 (cD2 _ _ _ _ _ _) c1 b1, ?_⟩
    have := core ua z _ G2 d2 (cD2 _ _ _ _ _ _) c2 b2
    refine le_of_eq_of_le ?_ this
    congr 1
    exact integral_congr_ae (Filter.Eventually.of_forall fun q => by ring)
  -- the products of first derivatives, pointwise
  set first := fun q : I → G =>
    ((D1 src tgt m z Y x Y q * D1 src tgt m w Z (σ x) Z q
        + D1 src tgt m z Y x Z q * (-D1 src tgt m w Z (σ x) Y q))
      + (D1 src tgt m z Z x Y q * (-D1 src tgt m w Y (σ x) Z q)
        + D1 src tgt m z Z x Z q * D1 src tgt m w Y (σ x) Y q))
    + ((D1 src tgt m z Y (σ x) Y q * (-D1 src tgt m w Z x Z q)
        + D1 src tgt m z Y (σ x) Z q * D1 src tgt m w Z x Y q)
      + (D1 src tgt m z Z (σ x) Y q * D1 src tgt m w Y x Z q
        + D1 src tgt m z Z (σ x) Z q * (-D1 src tgt m w Y x Y q))) with hfirst
  have bfirst : ∀ q, first q ≤ 2 * (Mb src tgt m z x * Mb src tgt m w (σ x)
      + Mb src tgt m z (σ x) * Mb src tgt m w x) := by
    intro q
    have f1 := frob src tgt m hF z x hrow q
    have f2 := frob src tgt m hF w (σ x) hrow q
    have f3 := frob src tgt m hF z (σ x) hrow q
    have f4 := frob src tgt m hF w x hrow q
    rw [mul_add]
    refine add_le_add ?_ ?_
    · have c := cs4 (a1 := D1 src tgt m z Y x Y q) (a2 := D1 src tgt m z Y x Z q)
        (a3 := D1 src tgt m z Z x Y q) (a4 := D1 src tgt m z Z x Z q)
        (b1 := D1 src tgt m w Z (σ x) Z q) (b2 := -D1 src tgt m w Z (σ x) Y q)
        (b3 := -D1 src tgt m w Y (σ x) Z q) (b4 := D1 src tgt m w Y (σ x) Y q)
        (Mb_nonneg src tgt m z x) (Mb_nonneg src tgt m w (σ x)) f1
        (by simp only [neg_sq]; linarith)
      linarith
    · have c := cs4 (a1 := D1 src tgt m z Y (σ x) Y q) (a2 := D1 src tgt m z Y (σ x) Z q)
        (a3 := D1 src tgt m z Z (σ x) Y q) (a4 := D1 src tgt m z Z (σ x) Z q)
        (b1 := -D1 src tgt m w Z x Z q) (b2 := D1 src tgt m w Z x Y q)
        (b3 := D1 src tgt m w Y x Z q) (b4 := -D1 src tgt m w Y x Y q)
        (Mb_nonneg src tgt m z (σ x)) (Mb_nonneg src tgt m w x) f3
        (by simp only [neg_sq]; linarith)
      linarith
  have cfirst : Continuous first :=
    ((((cD1 _ _ _ _).mul (cD1 _ _ _ _)).add ((cD1 _ _ _ _).mul (cD1 _ _ _ _).neg)).add
      (((cD1 _ _ _ _).mul (cD1 _ _ _ _).neg).add ((cD1 _ _ _ _).mul (cD1 _ _ _ _)))).add
    ((((cD1 _ _ _ _).mul (cD1 _ _ _ _).neg).add ((cD1 _ _ _ _).mul (cD1 _ _ _ _))).add
      (((cD1 _ _ _ _).mul (cD1 _ _ _ _)).add ((cD1 _ _ _ _).mul (cD1 _ _ _ _).neg)))
  have Ifirst : ∫ q, first q * rho src tgt m β q ∂μI I ≤
      2 * (Mb src tgt m z x * Mb src tgt m w (σ x) + Mb src tgt m z (σ x) * Mb src tgt m w x)
        * ∫ q, rho src tgt m β q ∂μI I := by
    rw [← integral_const_mul]
    refine integral_mono (integrable_of_cont _ (cfirst.mul cr))
      (integrable_of_cont _ (continuous_const.mul cr)) (fun q => ?_)
    exact mul_le_mul_of_nonneg_right (bfirst q) (Real.exp_pos _).le
  -- assembly
  set A := fun (a a' b b' : Q) (q : I → G) =>
    D2 src tgt m z a x b (σ x) b' q * hh src tgt m w a' q * rho src tgt m β q with hA
  set B := fun (a a' b b' : Q) (q : I → G) =>
    hh src tgt m z a q * D2 src tgt m w a' x b (σ x) b' q * rho src tgt m β q with hB
  have iA : ∀ a a' b b', Integrable (A a a' b b') (μI I) := fun a a' b b' =>
    integrable_of_cont _ (((cD2 _ _ _ _ _ _).mul (ch _ _)).mul cr)
  have iB : ∀ a a' b b', Integrable (B a a' b b') (μI I) := fun a a' b b' =>
    integrable_of_cont _ (((ch _ _).mul (cD2 _ _ _ _ _ _)).mul cr)
  have i0 : Integrable (fun q => first q * rho src tgt m β q) (μI I) :=
    integrable_of_cont _ (cfirst.mul cr)
  have split : ∀ q, AG src tgt m σ Y X z x q * rho src tgt m β q
      = first q * rho src tgt m β q
        + ((((A Y Z Y Z q + B Y Z Y Z q) - (A Z Y Y Z q + B Z Y Y Z q))
          - (A Y Z Z Y q + B Y Z Z Y q)) + (A Z Y Z Y q + B Z Y Z Y q)) := by
    intro q
    simp only [AG, hfirst, hA, hB, ← hZ, ← hw]
    ring
  have uY := hF.hY
  have uZ : UnitIm Z := hF.Z
  have i1 : Integrable (fun q => A Y Z Y Z q + B Y Z Y Z q) (μI I) := (iA _ _ _ _).add (iB _ _ _ _)
  have i2 : Integrable (fun q => A Z Y Y Z q + B Z Y Y Z q) (μI I) := (iA _ _ _ _).add (iB _ _ _ _)
  have i3 : Integrable (fun q => A Y Z Z Y q + B Y Z Z Y q) (μI I) := (iA _ _ _ _).add (iB _ _ _ _)
  have i4 : Integrable (fun q => A Z Y Z Y q + B Z Y Z Y q) (μI I) := (iA _ _ _ _).add (iB _ _ _ _)
  have i12 : Integrable (fun q => (A Y Z Y Z q + B Y Z Y Z q) - (A Z Y Y Z q + B Z Y Y Z q))
    (μI I) := i1.sub i2
  have i123 : Integrable (fun q => ((A Y Z Y Z q + B Y Z Y Z q) - (A Z Y Y Z q + B Z Y Y Z q))
      - (A Y Z Z Y q + B Y Z Z Y q)) (μI I) := i12.sub i3
  have i1234 : Integrable (fun q => (((A Y Z Y Z q + B Y Z Y Z q) - (A Z Y Y Z q + B Z Y Y Z q))
      - (A Y Z Z Y q + B Y Z Z Y q)) + (A Z Y Z Y q + B Z Y Z Y q)) (μI I) := i123.add i4
  simp_rw [split]
  rw [integral_add i0 i1234, integral_add i123 i4, integral_sub i12 i3, integral_sub i1 i2,
    integral_add (iA _ _ _ _) (iB _ _ _ _), integral_add (iA _ _ _ _) (iB _ _ _ _),
    integral_add (iA _ _ _ _) (iB _ _ _ _), integral_add (iA _ _ _ _) (iB _ _ _ _)]
  have s1 := second Y Z Y Z uY uZ uY uZ
  have s2 := second Z Y Y Z uZ uY uY uZ
  have s3 := second Y Z Z Y uY uZ uZ uY
  have s4 := second Z Y Z Y uZ uY uZ uY
  have p1 := (le_abs_self _).trans s1.1
  have p2 := (le_abs_self _).trans s1.2
  have p3 := (neg_le_abs _).trans s2.1
  have p4 := (neg_le_abs _).trans s2.2
  have p5 := (neg_le_abs _).trans s3.1
  have p6 := (neg_le_abs _).trans s3.2
  have p7 := (le_abs_self _).trans s4.1
  have p8 := (le_abs_self _).trans s4.2
  have e : 8 / β * (if x = z then (1 : ℝ) else 0) * ∫ q, rho src tgt m β q ∂μI I
      = 8 * ((if x = z then 1 else 0) / β * ∫ q, rho src tgt m β q ∂μI I) := by ring
  rw [add_mul, e]
  simp only [hA, hB] at *
  linarith

end Ward

/-! ### The ring theorem with the Ward constant -/

lemma neg_log_integral_exp_eq {α : Type*} [TopologicalSpace α] [CompactSpace α] [MeasurableSpace α]
    [OpensMeasurableSpace α] (μ : Measure α) [IsFiniteMeasure μ] (hμ : μ ≠ 0)
    (S0 S1 S2 : ℝ → α → ℝ) (c0 : Continuous (Function.uncurry S0))
    (c1 : Continuous (Function.uncurry S1)) (c2 : Continuous (Function.uncurry S2))
    (d0 : ∀ t q, HasDerivAt (fun s => S0 s q) (S1 t q) t)
    (d1 : ∀ t q, HasDerivAt (fun s => S1 s q) (S2 t q) t) :
    -deriv (deriv (fun t => Real.log (∫ q, Real.exp (S0 t q) ∂μ))) 0 =
      -(∫ q, S2 0 q * Real.exp (S0 0 q) ∂μ) / (∫ q, Real.exp (S0 0 q) ∂μ)
      - ((∫ q, S1 0 q ^ 2 * Real.exp (S0 0 q) ∂μ) / (∫ q, Real.exp (S0 0 q) ∂μ)
        - ((∫ q, S1 0 q * Real.exp (S0 0 q) ∂μ) / (∫ q, Real.exp (S0 0 q) ∂μ)) ^ 2) := by
  have slice : ∀ {H : ℝ → α → ℝ}, Continuous (Function.uncurry H) → ∀ t, Continuous (H t) :=
    fun h t => h.comp (Continuous.prodMk_right t)
  have cF : Continuous (Function.uncurry fun t q => Real.exp (S0 t q)) := c0.rexp
  have cF1 : Continuous (Function.uncurry fun t q => Real.exp (S0 t q) * S1 t q) := c0.rexp.mul c1
  have cF2 : Continuous (Function.uncurry fun t q =>
      Real.exp (S0 t q) * S1 t q * S1 t q + Real.exp (S0 t q) * S2 t q) :=
    ((c0.rexp.mul c1).mul c1).add (c0.rexp.mul c2)
  have D0 := hasDerivAt_integral_compact μ cF cF1 (fun t q => (d0 t q).exp)
  have D1 := hasDerivAt_integral_compact μ cF1 cF2 (fun t q => (d0 t q).exp.mul (d1 t q))
  have pos : ∀ t, 0 < ∫ q, Real.exp (S0 t q) ∂μ := fun t => integral_exp_pos μ hμ (slice c0 t)
  have e1 : deriv (fun t => Real.log (∫ q, Real.exp (S0 t q) ∂μ))
      = fun t => (∫ q, Real.exp (S0 t q) * S1 t q ∂μ) / ∫ q, Real.exp (S0 t q) ∂μ :=
    funext fun t => ((D0 t).log (pos t).ne').deriv
  rw [e1, ((D1 0).fun_div (D0 0) (pos 0).ne').deriv]
  have cw : Continuous (fun q => Real.exp (S0 0 q)) := (slice c0 0).rexp
  have cs1 := slice c1 0
  have cs2 := slice c2 0
  have eA : ∫ q, Real.exp (S0 0 q) * S1 0 q ∂μ = ∫ q, S1 0 q * Real.exp (S0 0 q) ∂μ :=
    integral_congr_ae (Filter.Eventually.of_forall fun q => mul_comm _ _)
  have i2 : Integrable (fun q => S1 0 q ^ 2 * Real.exp (S0 0 q)) μ :=
    integrable_of_cont μ ((cs1.pow 2).mul cw)
  have i3 : Integrable (fun q => S2 0 q * Real.exp (S0 0 q)) μ := integrable_of_cont μ (cs2.mul cw)
  have eB : (∫ q, (Real.exp (S0 0 q) * S1 0 q * S1 0 q + Real.exp (S0 0 q) * S2 0 q) ∂μ)
      = (∫ q, S1 0 q ^ 2 * Real.exp (S0 0 q) ∂μ) + ∫ q, S2 0 q * Real.exp (S0 0 q) ∂μ := by
    rw [← integral_add i2 i3]
    refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
    simp only []
    ring
  rw [eA, eB]
  have := (pos 0).ne'
  field_simp
  ring

section Final
variable {I E : Type*} [Fintype I] [DecidableEq I] [Fintype E] [DecidableEq E]
  (src tgt : E → I) (m : E → Q)

lemma row_le (hm : ∀ e, ‖m e‖ = 1) (x : I) :
    ∑ y, ‖Km src tgt m x y‖ ≤ (star' src tgt x).card := by
  have h : ∀ y, ‖Km src tgt m x y‖ ≤ ∑ e,
      ((if src e = x ∧ tgt e = y ∧ x ≠ y then (1:ℝ) else 0)
        + if tgt e = x ∧ src e = y ∧ x ≠ y then (1:ℝ) else 0) := by
    intro y
    unfold Km
    by_cases hxy : x = y
    · rw [if_pos hxy, norm_zero]
      exact Finset.sum_nonneg fun e _ => add_nonneg (by split_ifs <;> norm_num)
        (by split_ifs <;> norm_num)
    rw [if_neg hxy, Finset.sum_add_distrib]
    refine (norm_add_le _ _).trans (add_le_add ?_ ?_) <;>
      refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun e _ => ?_) <;>
      simp only [ne_eq, hxy, not_false_eq_true, and_true] <;>
      split_ifs <;> simp [hm]
  refine (Finset.sum_le_sum fun y _ => h y).trans ?_
  rw [Finset.sum_comm]
  have e1 : ((star' src tgt x).card : ℝ) = ∑ e, if src e = x ∨ tgt e = x then (1:ℝ) else 0 := by
    rw [Finset.sum_boole]; rfl
  rw [e1]
  refine Finset.sum_le_sum fun e _ => ?_
  rw [Finset.sum_add_distrib]
  have one : ∀ (a b : I), ∑ y, (if a = x ∧ b = y ∧ x ≠ y then (1:ℝ) else 0)
      = if a = x ∧ x ≠ b then 1 else 0 := by
    intro a b
    rw [Finset.sum_eq_single b]
    · simp
    · intro y _ hy; rw [if_neg]; rintro ⟨-, h, -⟩; exact hy h.symm
    · simp
  rw [one, one]
  by_cases a : src e = x <;> by_cases b : tgt e = x
  · rw [if_neg (fun h => h.2 b.symm), if_neg (fun h => h.2 a.symm), if_pos (Or.inl a)]; norm_num
  · rw [if_pos ⟨a, Ne.symm b⟩, if_neg (fun h => b h.1), if_pos (Or.inl a)]; norm_num
  · rw [if_neg (fun h => a h.1), if_pos ⟨b, Ne.symm a⟩, if_pos (Or.inr b)]; norm_num
  · rw [if_neg (fun h => a h.1), if_neg (fun h => b h.1), if_neg (fun h => h.elim a b)]; norm_num

variable (hm : ∀ e, ‖m e‖ = 1) (σ : I → I) (inj : Function.Injective σ) (h1 : ∀ x, σ x ≠ x)
  (h2 : ∀ x, σ (σ x) ≠ x) (ι : I → E) (hs : ∀ x, src (ι x) = x) (ht : ∀ x, tgt (ι x) = σ x)
  (hK : ∀ x, Km src tgt m x (σ x) = m (ι x))
  (hrow : ∀ x, ∑ y, ‖Km src tgt m x y‖ ≤ 6)
  (hcount : ∀ z, ∑ x, (Mb src tgt m z x * Mb src tgt m (σ z) (σ x)
      + Mb src tgt m z (σ x) * Mb src tgt m (σ z) x) ≤ 48)

/-- `J = β Σ_x Re(V_x X)`, the derivative of the action in the flux. -/
noncomputable def Jc (β : ℝ) (X : Q) (q : I → G) : ℝ :=
  β * ∑ z, bil src tgt m z (σ z) 1 X q

include hs ht hK in
lemma bil_loop (x : I) (c d : Q) (q : I → G) :
    bil src tgt m x (σ x) c d q = (star c * V src tgt m (ι x) q * d).re := by
  unfold bil sp V
  rw [hK, hs, ht, star_mul]
  simp only [mul_assoc]

include hm h1 h2 inj hs ht hK hrow hcount in
/-- The Ward bound on the variance of `J`: `Var J ≥ β s² / (|I| (24β+3))`, `s = Σ E Re V_x`. -/
lemma var_ge [Nonempty I] {β : ℝ} (hβ : 0 < β) {X : Q} (hX : UnitIm X) :
    β * ((∑ x, ∫ q, (V src tgt m (ι x) q).re * rho src tgt m β q ∂μI I)
          / ∫ q, rho src tgt m β q ∂μI I) ^ 2 / ((Fintype.card I : ℝ) * (24 * β + 3))
      ≤ (∫ q, Jc src tgt m σ β X q ^ 2 * rho src tgt m β q ∂μI I)
          / (∫ q, rho src tgt m β q ∂μI I)
        - ((∫ q, Jc src tgt m σ β X q * rho src tgt m β q ∂μI I)
          / ∫ q, rho src tgt m β q ∂μI I) ^ 2 := by
  obtain ⟨Y, hF⟩ := exists_frame hX
  set ρ := rho src tgt m β with hρ
  set Z := ∫ q, ρ q ∂μI I with hZ
  set U := ∑ x, ∫ q, (V src tgt m (ι x) q).re * ρ q ∂μI I with hU
  set J := Jc src tgt m σ β X with hJ
  set S := Sc src tgt m σ β Y X with hS
  set n := (Fintype.card I : ℝ) with hn
  have n0 : 0 < n := Nat.cast_pos.2 Fintype.card_pos
  have cr : Continuous ρ := cont_rho src tgt m β
  have rpos : ∀ q, 0 < ρ q := fun q => Real.exp_pos _
  have Zpos : 0 < Z := integral_exp_pos (μI I) mu_ne
    (continuous_const.mul (continuous_finset_sum _ fun e _ =>
      cont_re.comp (cont_V src tgt m e)))
  have cJ : Continuous J :=
    continuous_const.mul (continuous_finset_sum _ fun z _ => cont_bil src tgt m _ _ _ _)
  have cS : Continuous S := cont_Sc src tgt m σ β
  have int : ∀ {f : (I → G) → ℝ}, Continuous f → Integrable f (μI I) :=
    fun hf => integrable_of_cont _ hf
  have hK1 : ∀ z, ‖Km src tgt m z (σ z)‖ ≤ 1 := fun z => by rw [hK, hm]
  -- `∫ S ρ = 0`
  have S0 : ∫ q, S q * ρ q ∂μI I = 0 := by
    have z : ∀ (a : Q) (ua : UnitIm a) (x : I),
        HasD ua x (fun _ : I → G => (1:ℝ)) (fun _ => 0) :=
      fun a ua x q => hasDerivAt_const _ _
    have h0 : ∀ (a : Q) (ua : UnitIm a) (x : I), HasD ua x (fun _ : I → G => (0:ℝ)) (fun _ => 0) :=
      fun a ua x q => hasDerivAt_const _ _
    have h := ward src tgt m σ h1 β hF (F := fun _ => 1) continuous_const
      (fun _ _ => 0) (fun _ _ => 0) (fun _ _ => 0) (fun _ _ => 0)
      (fun x => z _ _ _) (fun x => z _ _ _) (fun x => h0 _ _ _) (fun x => h0 _ _ _)
      (fun _ => continuous_const) (fun _ => continuous_const) (fun _ => continuous_const)
      (fun _ => continuous_const)
    simpa only [one_mul, sub_self, zero_mul, integral_zero, Finset.sum_const_zero] using h
  -- `∫ J S ρ = 2 β U`
  have JS : ∫ q, J q * (S q * ρ q) ∂μI I = 2 * β * U := by
    set F1 := fun (x : I) (a : Q) (q : I → G) => β * ∑ z,
      (bil src tgt m z (σ z) (dl x a z 1) X q + bil src tgt m z (σ z) 1 (dl x a (σ z) X) q)
      with hF1
    set F2 := fun (x : I) (a b : Q) (q : I → G) => β * ∑ z,
      ((bil src tgt m z (σ z) (dl (σ x) b z (dl x a z 1)) X q
          + bil src tgt m z (σ z) (dl x a z 1) (dl (σ x) b (σ z) X) q)
        + (bil src tgt m z (σ z) (dl (σ x) b z 1) (dl x a (σ z) X) q
          + bil src tgt m z (σ z) 1 (dl (σ x) b (σ z) (dl x a (σ z) X)) q)) with hF2
    have dF : ∀ (x : I) {a : Q} (ua : UnitIm a), HasD ua x J (F1 x a) := by
      intro x a ua q
      exact (HasD.sum univ (fun z => hasD_bil src tgt m ua x z (σ z) 1 X) q).const_mul β
    have dF2 : ∀ (x : I) (a : Q) {b : Q} (ub : UnitIm b), HasD ub (σ x) (F1 x a) (F2 x a b) := by
      intro x a b ub q
      exact (HasD.sum univ (fun z =>
        (hasD_bil src tgt m ub (σ x) z (σ z) (dl x a z 1) X).add
          (hasD_bil src tgt m ub (σ x) z (σ z) 1 (dl x a (σ z) X))) q).const_mul β
    have cF1 : ∀ x a, Continuous (F1 x a) := fun x a =>
      continuous_const.mul (continuous_finset_sum _ fun z _ =>
        (cont_bil src tgt m _ _ _ _).add (cont_bil src tgt m _ _ _ _))
    have cF2 : ∀ x a b, Continuous (F2 x a b) := fun x a b =>
      continuous_const.mul (continuous_finset_sum _ fun z _ =>
        ((cont_bil src tgt m _ _ _ _).add (cont_bil src tgt m _ _ _ _)).add
          ((cont_bil src tgt m _ _ _ _).add (cont_bil src tgt m _ _ _ _)))
    have h := ward src tgt m σ h1 β hF (F := J) cJ
      (fun x => F1 x Y) (fun x => F1 x (X * Y)) (fun x => F2 x Y (X * Y))
      (fun x => F2 x (X * Y) Y) (fun x => dF x hF.hY) (fun x => dF x hF.Z)
      (fun x => dF2 x Y hF.Z) (fun x => dF2 x (X * Y) hF.hY) (fun x => cF1 x _)
      (fun x => cF1 x _) (fun x => cF2 x _ _) (fun x => cF2 x _ _)
    rw [h, hU, Finset.mul_sum]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
    have only : ∀ a b : Q, F2 x a b q = β * (star a * V src tgt m (ι x) q * (b * X)).re := by
      intro a b
      rw [hF2]
      simp only []
      rw [Finset.sum_eq_single x]
      · have d1 : dl (σ x) b x (dl x a x 1) = 0 := if_neg (Ne.symm (h1 x))
        have d2 : dl x a x (1:Q) = a := by simp [dl]
        have d3 : dl (σ x) b (σ x) X = b * X := if_pos rfl
        have d4 : dl (σ x) b x (1:Q) = 0 := if_neg (Ne.symm (h1 x))
        have d5 : dl x a (σ x) X = 0 := if_neg (h1 x)
        have d6 : dl (σ x) b (σ x) (0:Q) = 0 := by simp [dl]
        rw [d1, d2, d3, d4, d5, d6, bil_zero_left, bil_zero_left, bil_zero_right, zero_add,
          add_zero, add_zero, bil_loop src tgt m σ ι hs ht hK]
      · intro z _ hz
        have d2 : dl x a z (1:Q) = 0 := if_neg hz
        have d3 : dl (σ x) b z (0:Q) = 0 := by simp [dl]
        have c1 : bil src tgt m z (σ z) (dl (σ x) b z 1) (dl x a (σ z) X) q = 0 := by
          by_cases a1 : z = σ x
          · have : dl x a (σ z) X = 0 := by
              refine if_neg (fun h => ?_)
              rw [a1] at h
              exact h2 x h
            rw [this, bil_zero_right]
          · have : dl (σ x) b z (1:Q) = 0 := if_neg a1
            rw [this, bil_zero_left]
        have c2 : bil src tgt m z (σ z) 1 (dl (σ x) b (σ z) (dl x a (σ z) X)) q = 0 := by
          have : dl (σ x) b (σ z) (dl x a (σ z) X) = 0 := by
            unfold dl
            rw [if_neg (fun h => hz (inj h))]
          rw [this, bil_zero_right]
        rw [d2, d3, bil_zero_left, bil_zero_left, c1, c2]
        simp
      · simp
    have YY : Y * Y = -1 := hF.hY.mul_self
    have ZZ : (X * Y) * (X * Y) = -1 := hF.Z.mul_self
    have v1 : (star Y * V src tgt m (ι x) q * ((X * Y) * X)).re = (V src tgt m (ι x) q).re := by
      rw [hF.ZX, star_unitIm hF.hY, neg_mul, neg_mul, Quaternion.re_neg, mul_assoc,
        re_mul_comm, mul_assoc, YY, mul_neg_one, Quaternion.re_neg, neg_neg]
    have v2 : (star (X * Y) * V src tgt m (ι x) q * (Y * X)).re = -(V src tgt m (ι x) q).re := by
      rw [hF.YX, star_unitIm hF.Z, neg_mul, neg_mul, mul_neg, neg_neg, mul_assoc, re_mul_comm,
        mul_assoc, ZZ, mul_neg_one, Quaternion.re_neg]
    show (F2 x Y (X * Y) q - F2 x (X * Y) Y q) * ρ q
      = 2 * β * ((V src tgt m (ι x) q).re * ρ q)
    rw [only, only, v1, v2]
    ring
  -- `∫ S² ρ`
  have SSbound : ∫ q, S q * (S q * ρ q) ∂μI I ≤ n * (96 * β ^ 2 + 12 * β) * Z := by
    have eS : ∀ q, S q = β ^ 2 * (∑ z, Gp src tgt m σ Y X z q) + 2 * J q := by
      intro q
      have t : ∀ x, bil src tgt m (σ x) x (X * Y) Y q - bil src tgt m (σ x) x Y (X * Y) q
          = 2 * bil src tgt m x (σ x) 1 X q := by
        intro x
        have flip : ∀ c d : Q, bil src tgt m (σ x) x c d q
            = (star d * V src tgt m (ι x) q * c).re := by
          intro c d
          rw [← bil_loop src tgt m σ ι hs ht hK x d c q]
          unfold bil
          rw [Km_star src tgt m x (σ x),
            ← Quaternion.re_star (star (sp (σ x) c q) * star (Km src tgt m x (σ x)) * sp x d q),
            star_mul, star_mul, star_star, star_star, mul_assoc]
        rw [flip, flip, bil_loop src tgt m σ ι hs ht hK, star_one, one_mul]
        set W := V src tgt m (ι x) q
        have v1 : (star Y * W * (X * Y)).re = (W * X).re := by
          rw [star_unitIm hF.hY, neg_mul, neg_mul, Quaternion.re_neg, mul_assoc, re_mul_comm,
            mul_assoc, show (X * Y) * Y = -X from hF.ZY, mul_neg, Quaternion.re_neg, neg_neg]
        have v2 : (star (X * Y) * W * Y).re = -(W * X).re := by
          rw [star_unitIm hF.Z, neg_mul, neg_mul, Quaternion.re_neg, mul_assoc, re_mul_comm,
            mul_assoc, show Y * (X * Y) = X from hF.YZ]
        rw [v1, v2]; ring
      rw [hS, hJ]
      unfold Sc Jc
      rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, add_comm]
      simp only [t]
      rw [← Finset.mul_sum]
      ring
    have GS : ∀ z, ∫ q, Gp src tgt m σ Y X z q * (S q * ρ q) ∂μI I ≤ (96 + 8 / β) * Z := by
      intro z
      rw [ward_G src tgt m σ h1 β hF z]
      refine (Finset.sum_le_sum fun x _ =>
        AG_le src tgt m hrow σ inj h1 h2 hK1 hβ hF z x).trans ?_
      rw [← Finset.sum_mul, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
      refine mul_le_mul_of_nonneg_right ?_ Zpos.le
      rw [Finset.sum_ite_eq' univ z (fun _ => (1:ℝ)), if_pos (mem_univ _), mul_one]
      linarith [hcount z]
    have split : ∫ q, S q * (S q * ρ q) ∂μI I
        = β ^ 2 * (∑ z, ∫ q, Gp src tgt m σ Y X z q * (S q * ρ q) ∂μI I)
          + 2 * ∫ q, J q * (S q * ρ q) ∂μI I := by
      have cG : ∀ z, Continuous (fun q => Gp src tgt m σ Y X z q * (S q * ρ q)) :=
        fun z => (cont_Gp src tgt m σ z).mul (cS.mul cr)
      have i1 : Integrable (fun q => β ^ 2 * ∑ z, Gp src tgt m σ Y X z q * (S q * ρ q)) (μI I) :=
        int (continuous_const.mul (continuous_finset_sum _ fun z _ => cG z))
      have i2 : Integrable (fun q => 2 * (J q * (S q * ρ q))) (μI I) :=
        int (continuous_const.mul (cJ.mul (cS.mul cr)))
      rw [← integral_finset_sum _ (fun z _ => int (cG z)), ← integral_const_mul,
        ← integral_const_mul, ← integral_add i1 i2]
      refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
      simp only []
      rw [← Finset.sum_mul]
      conv_lhs => arg 1; rw [eS]
      ring
    have Ule : U ≤ n * Z := by
      rw [hU, hn]
      have : ∀ x, ∫ q, (V src tgt m (ι x) q).re * ρ q ∂μI I ≤ Z := by
        intro x
        refine integral_mono (int ((cont_re.comp (cont_V src tgt m _)).mul cr)) (int cr)
          (fun q => ?_)
        refine mul_le_of_le_one_left (rpos q).le ?_
        exact (le_abs_self _).trans ((abs_re_le _).trans (norm_V src tgt m hm _ q).le)
      refine (Finset.sum_le_sum fun x _ => this x).trans_eq ?_
      rw [Finset.sum_const, nsmul_eq_mul, Finset.card_univ]
    have sumG : (∑ z, ∫ q, Gp src tgt m σ Y X z q * (S q * ρ q) ∂μI I)
        ≤ n * ((96 + 8 / β) * Z) := by
      refine (Finset.sum_le_sum fun z _ => GS z).trans_eq ?_
      rw [Finset.sum_const, nsmul_eq_mul, Finset.card_univ]
    rw [split, JS]
    have a := mul_le_mul_of_nonneg_left sumG (sq_nonneg β)
    have b := mul_le_mul_of_nonneg_left Ule (by positivity : (0:ℝ) ≤ 4 * β)
    have e : β ^ 2 * (n * ((96 + 8 / β) * Z)) = n * (96 * β ^ 2 + 8 * β) * Z := by
      field_simp
    rw [e] at a
    linarith
  -- Cauchy-Schwarz
  set M := (∫ q, J q * ρ q ∂μI I) / Z with hM
  set W := ∫ q, J q ^ 2 * ρ q ∂μI I with hW
  set SS := ∫ q, S q * (S q * ρ q) ∂μI I with hSS
  have varI : ∫ q, (J q - M) ^ 2 * ρ q ∂μI I = W - M ^ 2 * Z := by
    have e : ∀ q, (J q - M) ^ 2 * ρ q
        = J q ^ 2 * ρ q - (2 * M) * (J q * ρ q) + M ^ 2 * ρ q := by intro q; ring
    simp_rw [e]
    have i1 : Integrable (fun q => J q ^ 2 * ρ q) (μI I) := int ((cJ.pow 2).mul cr)
    have i2 : Integrable (fun q => (2 * M) * (J q * ρ q)) (μI I) :=
      int (continuous_const.mul (cJ.mul cr))
    have i3 : Integrable (fun q => M ^ 2 * ρ q) (μI I) := int (continuous_const.mul cr)
    have i12 : Integrable (fun q => J q ^ 2 * ρ q - (2 * M) * (J q * ρ q)) (μI I) := i1.sub i2
    rw [integral_add i12 i3, integral_sub i1 i2, integral_const_mul, integral_const_mul, ← hZ,
      ← hW]
    have : ∫ q, J q * ρ q ∂μI I = M * Z := by rw [hM]; field_simp
    rw [this]; ring
  have cs : (2 * β * U) ^ 2 ≤ (W - M ^ 2 * Z) * SS := by
    have quad : ∀ t : ℝ, 0 ≤ SS * (t * t) + (-2 * (2 * β * U)) * t + (W - M ^ 2 * Z) := by
      intro t
      have p : 0 ≤ ∫ q, ((J q - M) - t * S q) ^ 2 * ρ q ∂μI I :=
        integral_nonneg fun q => mul_nonneg (sq_nonneg _) (rpos q).le
      have e : ∀ q, ((J q - M) - t * S q) ^ 2 * ρ q
          = (J q - M) ^ 2 * ρ q - (2 * t) * (J q * (S q * ρ q)) + (2 * t * M) * (S q * ρ q)
            + (t * t) * (S q * (S q * ρ q)) := by intro q; ring
      simp_rw [e] at p
      have i1 : Integrable (fun q => (J q - M) ^ 2 * ρ q) (μI I) :=
        int (((cJ.sub continuous_const).pow 2).mul cr)
      have i2 : Integrable (fun q => (2 * t) * (J q * (S q * ρ q))) (μI I) :=
        int (continuous_const.mul (cJ.mul (cS.mul cr)))
      have i3 : Integrable (fun q => (2 * t * M) * (S q * ρ q)) (μI I) :=
        int (continuous_const.mul (cS.mul cr))
      have i4 : Integrable (fun q => (t * t) * (S q * (S q * ρ q))) (μI I) :=
        int (continuous_const.mul (cS.mul (cS.mul cr)))
      have i12 : Integrable (fun q => (J q - M) ^ 2 * ρ q - (2 * t) * (J q * (S q * ρ q)))
        (μI I) := i1.sub i2
      have i123 : Integrable (fun q => (J q - M) ^ 2 * ρ q - (2 * t) * (J q * (S q * ρ q))
          + (2 * t * M) * (S q * ρ q)) (μI I) := i12.add i3
      rw [integral_add i123 i4, integral_add i12 i3, integral_sub i1 i2, integral_const_mul,
        integral_const_mul, integral_const_mul, varI, JS, S0, ← hSS] at p
      linarith
    have d := discrim_le_zero quad
    unfold discrim at d
    nlinarith
  have var0 : 0 ≤ W - M ^ 2 * Z := by
    rw [← varI]
    exact integral_nonneg fun q => mul_nonneg (sq_nonneg _) (rpos q).le
  have main : (2 * β * U) ^ 2 ≤ (W - M ^ 2 * Z) * (n * (96 * β ^ 2 + 12 * β) * Z) :=
    cs.trans (mul_le_mul_of_nonneg_left SSbound var0)
  have e2 : W / Z - M ^ 2 = (W - M ^ 2 * Z) / Z := by field_simp
  rw [e2, div_pow, div_le_div_iff₀ (mul_pos n0 (by linarith)) Zpos]
  have key : β * U ^ 2 ≤ (W - M ^ 2 * Z) * (n * (24 * β + 3) * Z) := by
    have : (4 * β) * (β * U ^ 2) ≤ (4 * β) * ((W - M ^ 2 * Z) * (n * (24 * β + 3) * Z)) := by
      nlinarith
    exact le_of_mul_le_mul_left this (by linarith)
  have e3 : β * (U ^ 2 / Z ^ 2) * Z = β * U ^ 2 / Z := by field_simp
  rw [e3, div_le_iff₀ Zpos]
  nlinarith

include hm h1 h2 inj hs ht hK hrow hcount in
/-- **Ring theorem with the Ward constant.** -/
theorem ward_ring [Nonempty I] (φ : E → ℝ) {κ : ℝ} (hφι : ∀ x, φ (ι x) = κ)
    (hφ0 : ∀ e, (∀ x, ι x ≠ e) → φ e = 0) {β : ℝ} (hβ : 0 < β) {X : Q} (hX : UnitIm X)
    {ε : ℝ} (hε : ε ≤ 1)
    (hmean : ∀ x, (∫ q, (V src tgt m (ι x) q).re * rho src tgt m β q ∂μI I)
      / (∫ q, rho src tgt m β q ∂μI I) ≤ ε) :
    -deriv (deriv (fun Θ => Real.log (Zr src tgt m φ β X Θ))) 0 ≤
      κ ^ 2 * (Fintype.card I : ℝ) * (β * ε - β * ε ^ 2 / (24 * β + 3)) := by
  let W := fun (t : ℝ) (e : E) (q : I → G) => V src tgt m e q * rot X (φ e * t)
  let S0 := fun (t : ℝ) (q : I → G) => β * ∑ e, (W t e q).re
  let S1 := fun (t : ℝ) (q : I → G) => β * ∑ e, φ e * (W t e q * X).re
  let S2 := fun (t : ℝ) (q : I → G) => β * ∑ e, φ e * (φ e * (W t e q * X * X).re)
  have cW : ∀ e, Continuous (fun p : ℝ × (I → G) => W p.1 e p.2) := fun e =>
    ((cont_V src tgt m e).comp continuous_snd).mul
      ((contDiff_rot X (n := 0)).continuous.comp (continuous_fst.const_mul _))
  have c0 : Continuous (Function.uncurry S0) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ => cont_re.comp (cW e))
  have c1 : Continuous (Function.uncurry S1) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ =>
      continuous_const.mul (cont_re.comp ((cW e).mul continuous_const)))
  have c2 : Continuous (Function.uncurry S2) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ => continuous_const.mul
      (continuous_const.mul (cont_re.comp (((cW e).mul continuous_const).mul continuous_const))))
  have dr : ∀ (e : E) t, HasDerivAt (fun s => rot X (φ e * s))
      (rot X (φ e * t) * X * (φ e : Q)) t := by
    intro e t
    have hc : HasDerivAt (fun s : ℝ => φ e * s) (φ e) t := by
      simpa using (hasDerivAt_id t).const_mul (φ e)
    have h := (hasDerivAt_rot hX (φ e * t)).scomp t hc
    refine h.congr_deriv ?_
    rw [← Quaternion.coe_mul_eq_smul, Quaternion.coe_commutes]
  have re_coe : ∀ (a : Q) (c : ℝ), (a * (c : Q)).re = c * a.re := by
    intro a c
    rw [← Quaternion.coe_commutes, Quaternion.coe_mul_eq_smul]
    simp
  have d0 : ∀ t q, HasDerivAt (fun s => S0 s q) (S1 t q) t := by
    intro t q
    refine (HasDerivAt.fun_sum fun e _ => ?_).const_mul β
    have h := hasDerivAt_re ((dr e t).const_mul (V src tgt m e q))
    refine h.congr_deriv ?_
    rw [← re_coe]
    simp only [W, mul_assoc]
  have d1 : ∀ t q, HasDerivAt (fun s => S1 s q) (S2 t q) t := by
    intro t q
    refine (HasDerivAt.fun_sum fun e _ => ?_).const_mul β
    have h := hasDerivAt_re (((dr e t).const_mul (V src tgt m e q)).mul_const X)
    refine (h.const_mul (φ e)).congr_deriv ?_
    congr 1
    rw [← re_coe]
    congr 1
    simp only [W, mul_assoc, Quaternion.coe_commutes (φ e) X]
  have eZ : (fun Θ => Real.log (Zr src tgt m φ β X Θ))
      = fun t => Real.log (∫ q, Real.exp (S0 t q) ∂μI I) := rfl
  rw [eZ, neg_log_integral_exp_eq (μI I) mu_ne S0 S1 S2 c0 c1 c2 d0 d1]
  have r0 : ∀ e : E, φ e * 0 = 0 := fun e => mul_zero _
  have S00 : ∀ q, Real.exp (S0 0 q) = rho src tgt m β q := by
    intro q; simp only [S0, W, r0, rot_zero, mul_one, rho]
  have ιinj : Function.Injective ι := fun a b h => by
    have := congrArg src h; rwa [hs, hs] at this
  have only : ∀ f : E → ℝ, (∀ e, (∀ x, ι x ≠ e) → f e = 0) → ∑ e, f e = ∑ x, f (ι x) := by
    intro f hf
    rw [← Finset.sum_image (f := f) (g := ι) (s := univ) (fun a _ b _ h => ιinj h)]
    refine (Finset.sum_subset (Finset.subset_univ _) (fun e _ he => hf e fun x hx => ?_)).symm
    exact he (Finset.mem_image.2 ⟨x, mem_univ _, hx⟩)
  have S10 : ∀ q, S1 0 q = κ * Jc src tgt m σ β X q := by
    intro q
    simp only [S1, W, r0, rot_zero, mul_one]
    rw [only (fun e => φ e * (V src tgt m e q * X).re)
      (fun e he => by simp only [hφ0 e he, zero_mul])]
    unfold Jc
    have : ∀ x, φ (ι x) * (V src tgt m (ι x) q * X).re
        = κ * bil src tgt m x (σ x) 1 X q := by
      intro x
      rw [hφι, bil_loop src tgt m σ ι hs ht hK, star_one, one_mul]
    simp only [this]
    rw [← Finset.mul_sum]; ring
  have S20 : ∀ q, S2 0 q = -(κ ^ 2 * β * ∑ x, (V src tgt m (ι x) q).re) := by
    intro q
    have h : ∀ e, φ e * (φ e * (W 0 e q * X * X).re) = -(φ e ^ 2 * (V src tgt m e q).re) := by
      intro e
      simp only [W, r0, rot_zero, mul_one]
      rw [mul_assoc, hX.mul_self, mul_neg, mul_one, Quaternion.re_neg]
      ring
    simp only [S2, h]
    rw [only (fun e => -(φ e ^ 2 * (V src tgt m e q).re))
      (fun e he => by simp [hφ0 e he])]
    simp only [hφι, Finset.sum_neg_distrib, ← Finset.mul_sum]
    ring
  simp only [S00, S10, S20]
  set ρ := rho src tgt m β with hρ
  set Z := ∫ q, ρ q ∂μI I with hZ
  set J := Jc src tgt m σ β X with hJ
  set U := ∑ x, ∫ q, (V src tgt m (ι x) q).re * ρ q ∂μI I with hU
  have cr : Continuous ρ := cont_rho src tgt m β
  have Zpos : 0 < Z := integral_exp_pos (μI I) mu_ne
    (continuous_const.mul (continuous_finset_sum _ fun e _ =>
      cont_re.comp (cont_V src tgt m e)))
  have eN : -(∫ q, -(κ ^ 2 * β * ∑ x, (V src tgt m (ι x) q).re) * ρ q ∂μI I)
      = κ ^ 2 * β * U := by
    rw [hU, ← integral_neg]
    have i : ∀ x, Integrable (fun q => (V src tgt m (ι x) q).re * ρ q) (μI I) := fun x =>
      integrable_of_cont _ ((cont_re.comp (cont_V src tgt m _)).mul cr)
    rw [← integral_finset_sum _ (fun x _ => i x), ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
    simp only []
    rw [← Finset.sum_mul]; ring
  have eA : ∫ q, (κ * J q) * ρ q ∂μI I = κ * ∫ q, J q * ρ q ∂μI I := by
    rw [← integral_const_mul]
    exact integral_congr_ae (Filter.Eventually.of_forall fun q => by simp only []; ring)
  have eC : ∫ q, (κ * J q) ^ 2 * ρ q ∂μI I = κ ^ 2 * ∫ q, J q ^ 2 * ρ q ∂μI I := by
    rw [← integral_const_mul]
    exact integral_congr_ae (Filter.Eventually.of_forall fun q => by simp only []; ring)
  rw [eN, eA, eC]
  have v := var_ge src tgt m hm σ inj h1 h2 ι hs ht hK hrow hcount hβ hX
  rw [← hρ, ← hZ, ← hJ, ← hU] at v
  set n := (Fintype.card I : ℝ) with hn
  have n0 : 0 < n := Nat.cast_pos.2 Fintype.card_pos
  set s := U / Z with hsdef
  have sle : s ≤ n * ε := by
    have : s = ∑ x, (∫ q, (V src tgt m (ι x) q).re * ρ q ∂μI I) / Z := by
      rw [hsdef, hU, Finset.sum_div]
    rw [this]
    refine (Finset.sum_le_sum fun x _ => hmean x).trans_eq ?_
    rw [Finset.sum_const, nsmul_eq_mul, Finset.card_univ]
  have d0' : (0:ℝ) < 24 * β + 3 := by linarith
  have mono : s - s ^ 2 / (n * (24 * β + 3)) ≤ n * ε - (n * ε) ^ 2 / (n * (24 * β + 3)) := by
    have nd : 0 < n * (24 * β + 3) := mul_pos n0 d0'
    have le1 : n * ε ≤ n := mul_le_of_le_one_right n0.le hε
    have le2 : s + n * ε ≤ n * (24 * β + 3) := by
      have : n * 2 ≤ n * (24 * β + 3) := mul_le_mul_of_nonneg_left (by linarith) n0.le
      linarith
    have : 0 ≤ (n * ε - s) * (n * (24 * β + 3) - (s + n * ε)) :=
      mul_nonneg (by linarith) (by linarith)
    rw [sub_div' nd.ne', sub_div' nd.ne', div_le_div_iff_of_pos_right nd]
    nlinarith
  have e1 : κ ^ 2 * β * U / Z = κ ^ 2 * β * s := by rw [hsdef]; ring
  have e2 : κ ^ 2 * (∫ q, J q ^ 2 * ρ q ∂μI I) / Z - (κ * (∫ q, J q * ρ q ∂μI I) / Z) ^ 2
      = κ ^ 2 * ((∫ q, J q ^ 2 * ρ q ∂μI I) / Z - ((∫ q, J q * ρ q ∂μI I) / Z) ^ 2) := by ring
  rw [e1, e2]
  have a := mul_le_mul_of_nonneg_left v (sq_nonneg κ)
  have b := mul_le_mul_of_nonneg_left mono (mul_nonneg (sq_nonneg κ) hβ.le)
  have e3 : κ ^ 2 * β * (n * ε - (n * ε) ^ 2 / (n * (24 * β + 3)))
      = κ ^ 2 * n * (β * ε - β * ε ^ 2 / (24 * β + 3)) := by
    have := n0.ne'
    have := d0'.ne'
    field_simp
  have e4 : κ ^ 2 * β * (s - s ^ 2 / (n * (24 * β + 3)))
      = κ ^ 2 * β * s - κ ^ 2 * (β * s ^ 2 / (n * (24 * β + 3))) := by ring
  rw [e3, e4] at b
  linarith

end Final

/-! ### Mixtures without loss -/

section Mix2
variable {I E : Type*} [Fintype I] [DecidableEq I] [Fintype E] [DecidableEq E]
  (src tgt : E → I) (φ : E → ℝ)
  {Ω : Type*} [TopologicalSpace Ω] [CompactSpace Ω] [MeasurableSpace Ω] [OpensMeasurableSpace Ω]
  [FirstCountableTopology Ω] [LocallyCompactSpace Ω] (ν : Measure Ω) [IsFiniteMeasure ν]
  (m : Ω → E → Q) (w : Ω → ℝ)

/-- A uniform bound on the curvature of the conditional partition functions passes to the mean. -/
theorem mix_le (hν : ν ≠ 0) (cm : ∀ e, Continuous (fun ω => m ω e)) (cw : Continuous w)
    (wpos : ∀ ω, 0 < w ω) {β : ℝ} {X : Q} (hX : UnitIm X) {B : ℝ}
    (hB : ∀ ω, -deriv (deriv (fun Θ => Real.log (Zr src tgt (m ω) φ β X Θ))) 0 ≤ B) :
    -deriv (deriv (fun Θ => Real.log (Zmix src tgt φ ν m w β X Θ))) 0 ≤ B := by
  let W := fun (t : ℝ) (e : E) (p : Ω × (I → G)) => V src tgt (m p.1) e p.2 * rot X (φ e * t)
  let S0 := fun (t : ℝ) (p : Ω × (I → G)) => β * ∑ e, (W t e p).re
  let S1 := fun (t : ℝ) (p : Ω × (I → G)) => β * ∑ e, φ e * (W t e p * X).re
  let S2 := fun (t : ℝ) (p : Ω × (I → G)) => β * ∑ e, φ e * (φ e * (W t e p * X * X).re)
  have cV : ∀ e, Continuous (fun p : Ω × (I → G) => V src tgt (m p.1) e p.2) := by
    intro e
    have c : ∀ x : I, Continuous (fun p : Ω × (I → G) => (p.2 x : Q)) :=
      fun x => continuous_subtype_val.comp ((continuous_apply x).comp continuous_snd)
    exact ((c (src e)).star.mul ((cm e).comp continuous_fst)).mul (c (tgt e))
  have cW : ∀ e, Continuous (fun x : ℝ × (Ω × (I → G)) => W x.1 e x.2) := fun e =>
    ((cV e).comp continuous_snd).mul
      ((contDiff_rot X (n := 0)).continuous.comp (continuous_fst.const_mul _))
  have c0 : Continuous (Function.uncurry S0) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ => cont_re.comp (cW e))
  have c1 : Continuous (Function.uncurry S1) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ =>
      continuous_const.mul (cont_re.comp ((cW e).mul continuous_const)))
  have c2 : Continuous (Function.uncurry S2) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ => continuous_const.mul
      (continuous_const.mul (cont_re.comp (((cW e).mul continuous_const).mul continuous_const))))
  have dr : ∀ (e : E) t, HasDerivAt (fun s => rot X (φ e * s))
      (rot X (φ e * t) * X * (φ e : Q)) t := by
    intro e t
    have hc : HasDerivAt (fun s : ℝ => φ e * s) (φ e) t := by
      simpa using (hasDerivAt_id t).const_mul (φ e)
    have h := (hasDerivAt_rot hX (φ e * t)).scomp t hc
    refine h.congr_deriv ?_
    rw [← Quaternion.coe_mul_eq_smul, Quaternion.coe_commutes]
  have re_coe : ∀ (a : Q) (c : ℝ), (a * (c : Q)).re = c * a.re := by
    intro a c
    rw [← Quaternion.coe_commutes, Quaternion.coe_mul_eq_smul]
    simp
  have d0 : ∀ t p, HasDerivAt (fun s => S0 s p) (S1 t p) t := by
    intro t p
    refine (HasDerivAt.fun_sum fun e _ => ?_).const_mul β
    have h := hasDerivAt_re ((dr e t).const_mul (V src tgt (m p.1) e p.2))
    refine h.congr_deriv ?_
    rw [← re_coe]
    simp only [W, mul_assoc]
  have d1 : ∀ t p, HasDerivAt (fun s => S1 s p) (S2 t p) t := by
    intro t p
    refine (HasDerivAt.fun_sum fun e _ => ?_).const_mul β
    have h := hasDerivAt_re (((dr e t).const_mul (V src tgt (m p.1) e p.2)).mul_const X)
    refine (h.const_mul (φ e)).congr_deriv ?_
    congr 1
    rw [← re_coe]
    congr 1
    simp only [W, mul_assoc, Quaternion.coe_commutes (φ e) X]
  -- the three functions of `(Θ, ω)`
  let f0 := fun (t : ℝ) (p : Ω × (I → G)) => w p.1 * Real.exp (S0 t p)
  let f1 := fun (t : ℝ) (p : Ω × (I → G)) => w p.1 * (Real.exp (S0 t p) * S1 t p)
  let f2 := fun (t : ℝ) (p : Ω × (I → G)) =>
    w p.1 * (Real.exp (S0 t p) * S1 t p * S1 t p + Real.exp (S0 t p) * S2 t p)
  have cwf : Continuous (fun x : ℝ × (Ω × (I → G)) => w x.2.1) :=
    cw.comp (continuous_fst.comp continuous_snd)
  have cf0 : Continuous (Function.uncurry f0) := cwf.mul c0.rexp
  have cf1 : Continuous (Function.uncurry f1) := cwf.mul (c0.rexp.mul c1)
  have cf2 : Continuous (Function.uncurry f2) :=
    cwf.mul (((c0.rexp.mul c1).mul c1).add (c0.rexp.mul c2))
  have joint : ∀ {f : ℝ → Ω × (I → G) → ℝ}, Continuous (Function.uncurry f) →
      Continuous (Function.uncurry fun t ω => ∫ q, f t (ω, q) ∂μI I) := by
    intro f cf
    have c : Continuous (Function.uncurry fun (a : ℝ × Ω) (q : I → G) => f a.1 (a.2, q)) :=
      cf.comp ((continuous_fst.comp continuous_fst).prodMk
        ((continuous_snd.comp continuous_fst).prodMk continuous_snd))
    have h := continuous_parametric_integral_of_continuous (μ := μI I) c isCompact_univ
    simp only [Measure.restrict_univ] at h
    exact h
  have sl : ∀ {f : ℝ → Ω × (I → G) → ℝ}, Continuous (Function.uncurry f) → ∀ ω,
      Continuous (Function.uncurry fun t q => f t (ω, q)) := fun cf ω =>
    cf.comp (continuous_fst.prodMk (continuous_const.prodMk continuous_snd))
  have D0 : ∀ t ω, HasDerivAt (fun s => ∫ q, f0 s (ω, q) ∂μI I) (∫ q, f1 t (ω, q) ∂μI I) t :=
    fun t ω => hasDerivAt_integral_compact (μI I) (sl cf0 ω) (sl cf1 ω)
      (fun t q => (d0 t (ω, q)).exp.const_mul _) t
  have D1 : ∀ t ω, HasDerivAt (fun s => ∫ q, f1 s (ω, q) ∂μI I) (∫ q, f2 t (ω, q) ∂μI I) t :=
    fun t ω => hasDerivAt_integral_compact (μI I) (sl cf1 ω) (sl cf2 ω)
      (fun t q => ((d0 t (ω, q)).exp.mul (d1 t (ω, q))).const_mul _) t
  have eF : ∀ t ω, ∫ q, f0 t (ω, q) ∂μI I = w ω * Zr src tgt (m ω) φ β X t := by
    intro t ω
    unfold Zr
    rw [← integral_const_mul]
  have zpos : ∀ t ω, 0 < Zr src tgt (m ω) φ β X t := by
    intro t ω
    refine integral_exp_pos (μI I) mu_ne (continuous_const.mul
      (continuous_finset_sum _ fun e _ => cont_re.comp ?_))
    exact (cont_V src tgt (m ω) e).mul continuous_const
  have pos : ∀ t ω, 0 < ∫ q, f0 t (ω, q) ∂μI I := fun t ω => by
    rw [eF]; exact mul_pos (wpos ω) (zpos t ω)
  have eZ : (fun Θ => Real.log (Zmix src tgt φ ν m w β X Θ))
      = fun t => Real.log (∫ ω, (∫ q, f0 t (ω, q) ∂μI I) ∂ν) := by
    funext t
    unfold Zmix
    simp only [eF]
  rw [eZ]
  refine logInt_le ν hν (F := fun t ω => ∫ q, f0 t (ω, q) ∂μI I)
    (F1 := fun t ω => ∫ q, f1 t (ω, q) ∂μI I) (F2 := fun t ω => ∫ q, f2 t (ω, q) ∂μI I)
    (joint cf0) (joint cf1) (joint cf2) D0 D1 pos (fun ω => ?_)
  have e : (fun s => Real.log (∫ q, f0 s (ω, q) ∂μI I))
      = fun s => Real.log (w ω) + Real.log (Zr src tgt (m ω) φ β X s) := by
    funext s
    rw [eF, Real.log_mul (wpos ω).ne' (zpos s ω).ne']
  rw [e, deriv_const_add']
  exact hB ω

end Mix2

/-! ### The cylinder of the article -/

section Cyl2
variable (b ℓ₂ ℓ₃ : ℕ) [NeZero b] [NeZero ℓ₂] [NeZero ℓ₃]

/-- The next ray. -/
def sig (x : Ray b ℓ₂ ℓ₃) : Ray b ℓ₂ ℓ₃ := (x.1 + 1, x.2)

/-- Number of transverse plaquettes joining the positions `s` and `u`. -/
noncomputable def tn (s u : Tor ℓ₂ ℓ₃) : ℝ :=
  (∑ μ : Fin 2, if u = s + stp ℓ₂ ℓ₃ μ then (1:ℝ) else 0)
  + ∑ μ : Fin 2, if s = u + stp ℓ₂ ℓ₃ μ then (1:ℝ) else 0

/-- A bound on the coupling between two different rays. -/
noncomputable def Nn (x y : Ray b ℓ₂ ℓ₃) : ℝ :=
  (if y = sig b ℓ₂ ℓ₃ x then 1 else 0) + (if x = sig b ℓ₂ ℓ₃ y then 1 else 0)
    + (if y.1 = x.1 then tn ℓ₂ ℓ₃ x.2 y.2 else 0)

lemma tn_nonneg (s u : Tor ℓ₂ ℓ₃) : 0 ≤ tn ℓ₂ ℓ₃ s u :=
  add_nonneg (Finset.sum_nonneg fun _ _ => by split_ifs <;> norm_num)
    (Finset.sum_nonneg fun _ _ => by split_ifs <;> norm_num)

lemma tn_le_two {s u : Tor ℓ₂ ℓ₃} (h : u ≠ s) : tn ℓ₂ ℓ₃ s u ≤ 2 := by
  have z : stp ℓ₂ ℓ₃ 0 = stp ℓ₂ ℓ₃ 1 → stp ℓ₂ ℓ₃ 0 = 0 := by
    intro e
    simp only [stp, if_true, one_ne_zero, if_false, Prod.mk.injEq] at e ⊢
    exact Prod.ext e.1 rfl
  have one : ∀ a c : Tor ℓ₂ ℓ₃, c ≠ a →
      (∑ μ : Fin 2, if c = a + stp ℓ₂ ℓ₃ μ then (1:ℝ) else 0) ≤ 1 := by
    intro a c hca
    rw [Fin.sum_univ_two]
    by_cases h0 : c = a + stp ℓ₂ ℓ₃ 0
    · by_cases h1 : c = a + stp ℓ₂ ℓ₃ 1
      · have := z (add_left_cancel (h0.symm.trans h1))
        exact absurd (by rw [h0, this, add_zero]) hca
      · rw [if_pos h0, if_neg h1]; norm_num
    · rw [if_neg h0]; split_ifs <;> norm_num
  unfold tn
  linarith [one s u h, one u s (Ne.symm h)]

lemma sum_tn (s : Tor ℓ₂ ℓ₃) : ∑ u, tn ℓ₂ ℓ₃ s u = 4 := by
  unfold tn
  rw [Finset.sum_add_distrib]
  have a : ∑ u : Tor ℓ₂ ℓ₃, ∑ μ : Fin 2, (if u = s + stp ℓ₂ ℓ₃ μ then (1:ℝ) else 0) = 2 := by
    rw [Finset.sum_comm]
    simp
  have c : ∑ u : Tor ℓ₂ ℓ₃, ∑ μ : Fin 2, (if s = u + stp ℓ₂ ℓ₃ μ then (1:ℝ) else 0) = 2 := by
    rw [Finset.sum_comm]
    have : ∀ (μ : Fin 2) (u : Tor ℓ₂ ℓ₃), (s = u + stp ℓ₂ ℓ₃ μ) = (u = s - stp ℓ₂ ℓ₃ μ) := by
      intro μ u
      exact propext ⟨fun h => eq_sub_of_add_eq h.symm, fun h => by rw [h, sub_add_cancel]⟩
    simp only [this]
    simp
  rw [a, c]; norm_num

lemma norm_Km_cyl (hb : 2 ≤ b) (ω : Inner b ℓ₂ ℓ₃) (x y : Ray b ℓ₂ ℓ₃) :
    ‖Km (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) x y‖ ≤ Nn b ℓ₂ ℓ₃ x y := by
  have nn : 0 ≤ Nn b ℓ₂ ℓ₃ x y := by
    unfold Nn
    refine add_nonneg (add_nonneg (by split_ifs <;> norm_num) (by split_ifs <;> norm_num)) ?_
    split_ifs
    exacts [tn_nonneg _ _ _ _, le_rfl]
  unfold Km
  split_ifs with h
  · rwa [norm_zero]
  set M := mC b ℓ₂ ℓ₃ hb ω with hM
  have hm : ∀ e, ‖M e‖ = 1 := norm_mC b ℓ₂ ℓ₃ hb ω
  have bound : ∀ (p : Plaq b ℓ₂ ℓ₃ → Prop) [DecidablePred p] (f : Plaq b ℓ₂ ℓ₃ → Q),
      (∀ e, ‖f e‖ = 1) → ‖∑ e, if p e then f e else 0‖ ≤ ∑ e, if p e then (1:ℝ) else 0 := by
    intro p _ f hf
    refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun e _ => ?_)
    split_ifs <;> simp [hf]
  have count : ∀ a c : Ray b ℓ₂ ℓ₃,
      (∑ e, if srcC b ℓ₂ ℓ₃ e = a ∧ tgtC b ℓ₂ ℓ₃ e = c then (1:ℝ) else 0)
        ≤ (if c = sig b ℓ₂ ℓ₃ a then 1 else 0)
          + if c.1 = a.1 then ∑ μ : Fin 2, (if c.2 = a.2 + stp ℓ₂ ℓ₃ μ then (1:ℝ) else 0)
            else 0 := by
    intro a c
    rw [Fintype.sum_sum_type]
    refine add_le_add (le_of_eq ?_) (le_of_eq ?_)
    · rw [Finset.sum_eq_single a]
      · have : (srcC b ℓ₂ ℓ₃ (.inl a) = a ∧ tgtC b ℓ₂ ℓ₃ (.inl a) = c)
            = (c = sig b ℓ₂ ℓ₃ a) :=
          propext ⟨fun h => h.2.symm, fun h => ⟨rfl, h.symm⟩⟩
        simp only [this]
      · intro e _ he; rw [if_neg]; rintro ⟨h, -⟩; exact he h
      · simp
    · rw [Fintype.sum_prod_type, Finset.sum_eq_single a]
      · have : ∀ μ : Fin 2, (srcC b ℓ₂ ℓ₃ (.inr (a, μ)) = a ∧ tgtC b ℓ₂ ℓ₃ (.inr (a, μ)) = c)
            = (c.1 = a.1 ∧ c.2 = a.2 + stp ℓ₂ ℓ₃ μ) := by
          intro μ
          refine propext ⟨fun h => ?_, fun h => ⟨rfl, ?_⟩⟩
          · rw [← h.2]; exact ⟨rfl, rfl⟩
          · exact Prod.ext h.1.symm h.2.symm
        simp only [this, ite_and]
        split_ifs <;> simp
      · intro e _ he
        refine Finset.sum_eq_zero fun μ _ => ?_
        rw [if_neg]; rintro ⟨h, -⟩; exact he h
      · simp
  have rev : (∑ e, if tgtC b ℓ₂ ℓ₃ e = x ∧ srcC b ℓ₂ ℓ₃ e = y then (1:ℝ) else 0)
      = ∑ e, if srcC b ℓ₂ ℓ₃ e = y ∧ tgtC b ℓ₂ ℓ₃ e = x then (1:ℝ) else 0 := by
    simp only [and_comm]
  refine (norm_add_le _ _).trans ((add_le_add (bound _ M hm)
    (bound _ (fun e => star (M e)) (fun e => by rw [norm_star, hm]))).trans ?_)
  rw [rev]
  refine (add_le_add (count x y) (count y x)).trans (le_of_eq ?_)
  unfold Nn tn
  by_cases h1 : y.1 = x.1
  · rw [if_pos h1, if_pos h1.symm, if_pos h1]; ring
  · rw [if_neg h1, if_neg (Ne.symm h1), if_neg h1]; ring

lemma three_ne (hb : 2 ≤ b) : (1 : ZMod (2 * b)) + 1 + 1 ≠ 0 := by
  intro h
  have h' : ((3 : ℕ) : ZMod (2 * b)) = 0 := by
    rw [← h]; push_cast; norm_num
  have := Nat.le_of_dvd (by norm_num : 0 < 3) ((ZMod.natCast_eq_zero_iff _ _).1 h')
  omega

lemma point_same {R : Type*} [CommRing R] [DecidableEq R] (n1 : (1:R) ≠ 0)
    (n2 : (1:R) + 1 ≠ 0) (n3 : (1:R) + 1 + 1 ≠ 0) (k : R) :
    (if k = 0 then (6:ℝ) else (if k = 1 then 1 else 0) + (if k + 1 = 0 then 1 else 0))
      * (if k = 0 then (6:ℝ) else (if k = 1 then 1 else 0) + (if k + 1 = 0 then 1 else 0))
    + (if k + 1 = 0 then (6:ℝ) else (if k = 0 then 1 else 0) + (if k + 1 + 1 = 0 then 1 else 0))
      * (if k = 1 then (6:ℝ) else (if k = 1 + 1 then 1 else 0) + (if k = 0 then 1 else 0))
    ≤ ((if k = 0 then (37:ℝ) else 0) + (if k = 1 then 1 else 0))
      + ((if k + 1 = 0 then 1 else 0) + (if k = 1 + 1 then 1 else 0)) := by
  by_cases k0 : k = 0
  · subst k0
    have a : (0:R) ≠ 1 := Ne.symm n1
    have b : (0:R) ≠ 1 + 1 := Ne.symm n2
    simp only [zero_add, if_true, if_neg a, if_neg b, if_neg n1, if_neg n2]
    norm_num
  by_cases k1 : k = 1
  · subst k1
    have a : (1:R) ≠ 1 + 1 := fun h => n1 (by linear_combination -h)
    simp only [if_true, if_neg n1, if_neg n2, if_neg n3, if_neg a]
    norm_num
  by_cases k2 : k + 1 = 0
  · have e : k = -1 := eq_neg_of_add_eq_zero_left k2
    subst e
    have a : (-1:R) ≠ 0 := fun h => n1 (by linear_combination -h)
    have b : (-1:R) ≠ 1 := fun h => n2 (by linear_combination -h)
    have c : (-1:R) ≠ 1 + 1 := fun h => n3 (by linear_combination -h)
    simp only [neg_add_cancel, zero_add, if_true, if_neg a, if_neg b, if_neg c, if_neg n1]
    norm_num
  by_cases k3 : k = 1 + 1
  · subst k3
    have a : (1:R) + 1 ≠ 1 := fun h => n1 (by linear_combination h)
    simp only [if_true, if_neg n2, if_neg a, if_neg n3]
    split_ifs <;> norm_num
  · simp only [if_neg k0, if_neg k1, if_neg k2, if_neg k3, add_zero, zero_add, mul_zero]
    exact le_rfl

/-- The count of the article: `40 + 8 = 48`. -/
lemma count_cyl (hb : 2 ≤ b) (ω : Inner b ℓ₂ ℓ₃) (z : Ray b ℓ₂ ℓ₃) :
    ∑ x, (Mb (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) z x
        * Mb (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) (sig b ℓ₂ ℓ₃ z) (sig b ℓ₂ ℓ₃ x)
      + Mb (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) z (sig b ℓ₂ ℓ₃ x)
        * Mb (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) (sig b ℓ₂ ℓ₃ z) x) ≤ 48 := by
  obtain ⟨c, s⟩ := z
  have n1 := one_ne b hb
  have n2 := two_ne b hb
  have n3 := three_ne b hb
  set N' := fun (z x : Ray b ℓ₂ ℓ₃) => if x = z then (6:ℝ) else Nn b ℓ₂ ℓ₃ z x with hN'
  have le : ∀ z x, Mb (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) z x ≤ N' z x := by
    intro z x
    simp only [Mb, hN']
    split_ifs
    exacts [le_rfl, norm_Km_cyl b ℓ₂ ℓ₃ hb ω z x]
  have M0 := Mb_nonneg (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω)
  -- values of the bound, seen from `(c, s)` and from `(c+1, s)`
  have same : ∀ (c d : ZMod (2 * b)) (s : Tor ℓ₂ ℓ₃), N' (c, s) (d, s)
      = (if d = c then 6 else (if d = c + 1 then 1 else 0) + (if c = d + 1 then 1 else 0)) := by
    intro c d s
    simp only [hN', Nn, sig, Prod.mk.injEq, and_true]
    by_cases h : d = c
    · rw [if_pos h, if_pos h]
    · rw [if_neg h, if_neg h, if_neg h, add_zero]
  have diff : ∀ (c d : ZMod (2 * b)) (s u : Tor ℓ₂ ℓ₃), u ≠ s → N' (c, s) (d, u)
      = (if d = c then tn ℓ₂ ℓ₃ s u else 0) := by
    intro c d s u hu
    simp only [hN', Nn, sig, Prod.mk.injEq, hu, Ne.symm hu, and_false, if_false, zero_add,
      add_zero]
  set B := fun x : Ray b ℓ₂ ℓ₃ =>
    ((if x = (c, s) then (37:ℝ) else 0) + (if x = (c + 1, s) then 1 else 0))
      + ((if x = (c - 1, s) then 1 else 0) + (if x = (c + 1 + 1, s) then 1 else 0))
      + (if x.1 = c ∧ x.2 ≠ s then tn ℓ₂ ℓ₃ s x.2 ^ 2 else 0) with hB
  have point : ∀ x : Ray b ℓ₂ ℓ₃, N' (c, s) x * N' (c + 1, s) (x.1 + 1, x.2)
      + N' (c, s) (x.1 + 1, x.2) * N' (c + 1, s) x ≤ B x := by
    rintro ⟨d, u⟩
    simp only [hB, Prod.mk.injEq]
    by_cases hu : u = s
    · subst hu
      obtain ⟨k, rfl⟩ : ∃ k, d = c + k := ⟨d - c, by ring⟩
      simp only [same, and_true, ne_eq, not_true_eq_false, and_false, if_false, add_zero]
      have q1 : (c + k = c) = (k = 0) := propext ⟨fun h => by linear_combination h,
        fun h => by rw [h, add_zero]⟩
      have q2 : (c + k = c + 1) = (k = 1) := propext (add_right_inj c)
      have q3 : (c = c + k + 1) = (k + 1 = 0) := propext ⟨fun h => by linear_combination -h,
        fun h => by linear_combination -h⟩
      have q4 : (c + k + 1 = c + 1) = (k = 0) := propext ⟨fun h => by linear_combination h,
        fun h => by rw [h, add_zero]⟩
      have q5 : (c + k + 1 = c + 1 + 1) = (k = 1) := propext ⟨fun h => by linear_combination h,
        fun h => by rw [h]⟩
      have q6 : (c + 1 = c + k + 1 + 1) = (k + 1 = 0) := propext ⟨fun h => by linear_combination -h,
        fun h => by linear_combination -h⟩
      have q7 : (c + k + 1 = c) = (k + 1 = 0) := propext ⟨fun h => by linear_combination h,
        fun h => by linear_combination h⟩
      have q8 : (c = c + k + 1 + 1) = (k + 1 + 1 = 0) := propext
        ⟨fun h => by linear_combination -h, fun h => by linear_combination -h⟩
      have q9 : (c + k = c + 1 + 1) = (k = 1 + 1) := propext ⟨fun h => by linear_combination h,
        fun h => by rw [h, add_assoc]⟩
      have q10 : (c + 1 = c + k + 1) = (k = 0) := propext ⟨fun h => by linear_combination -h,
        fun h => by rw [h, add_zero]⟩
      have q11 : (c + k = c - 1) = (k + 1 = 0) := propext ⟨fun h => by linear_combination h,
        fun h => by linear_combination h⟩
      simp only [q1, q2, q3, q4, q5, q6, q7, q8, q9, q10, q11]
      exact point_same n1 n2 n3 k
    · simp only [diff _ _ _ _ hu, hu, and_false, if_false, zero_add, add_zero, ne_eq,
        not_false_eq_true, and_true]
      have a1 : ¬(d + 1 = c ∧ d = c + 1) := by
        rintro ⟨h1, h2⟩
        exact n2 (by rw [h2] at h1; linear_combination h1)
      have cross : (if d + 1 = c then tn ℓ₂ ℓ₃ s u else 0)
          * (if d = c + 1 then tn ℓ₂ ℓ₃ s u else 0) = 0 := by
        by_cases h : d + 1 = c
        · rw [if_neg (fun h' => a1 ⟨h, h'⟩), mul_zero]
        · rw [if_neg h, zero_mul]
      rw [cross, add_zero]
      simp only [add_left_inj]
      by_cases e0 : d = c
      · rw [if_pos e0, if_pos e0, sq]
      · rw [if_neg e0, zero_mul, if_neg e0]
  refine le_trans (Finset.sum_le_sum fun x _ => le_trans (add_le_add
    (mul_le_mul (le _ _) (le _ _) (M0 _ _) ((M0 _ _).trans (le _ _)))
    (mul_le_mul (le _ _) (le _ _) (M0 _ _) ((M0 _ _).trans (le _ _)))) (point x)) ?_
  simp only [hB]
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib, Finset.sum_add_distrib,
    Finset.sum_add_distrib]
  simp only [Finset.sum_ite_eq', mem_univ, if_true]
  have t : ∑ x : Ray b ℓ₂ ℓ₃, (if x.1 = c ∧ x.2 ≠ s then tn ℓ₂ ℓ₃ s x.2 ^ 2 else 0) ≤ 8 := by
    rw [Fintype.sum_prod_type, Finset.sum_eq_single c]
    · have : ∀ u, (if c = c ∧ u ≠ s then tn ℓ₂ ℓ₃ s u ^ 2 else 0) ≤ 2 * tn ℓ₂ ℓ₃ s u := by
        intro u
        split_ifs with h
        · rw [sq]
          exact mul_le_mul_of_nonneg_right (tn_le_two _ _ h.2) (tn_nonneg _ _ _ _)
        · exact mul_nonneg two_pos.le (tn_nonneg _ _ _ _)
      refine (Finset.sum_le_sum fun u _ => this u).trans_eq ?_
      rw [← Finset.mul_sum, sum_tn]; norm_num
    · intro d _ hd
      exact Finset.sum_eq_zero fun u _ => if_neg (fun h => hd h.1)
    · simp
  linarith

/-- **Theorem 2 of the article**: `K̃_{2,b} ≤ β e - β e² / (24β+3)`, `e = √(7β/(7β+6))`. -/
theorem first_doubling_ward (hb : 2 ≤ b) {β : ℝ} (hβ : 0 < β) {X : Q} (hX : UnitIm X) :
    (2 * (b : ℝ)) / ((ℓ₂ : ℝ) * ℓ₃) * Kcyl b ℓ₂ ℓ₃ hb β X
      ≤ β * Real.sqrt (7 * β / (7 * β + 6))
        - β * Real.sqrt (7 * β / (7 * β + 6)) ^ 2 / (24 * β + 3) := by
  set ε := Real.sqrt (7 * β / (7 * β + 6)) with hε
  have ε1 : ε ≤ 1 := by
    rw [hε, Real.sqrt_le_one, div_le_one (by linarith)]
    linarith
  have hb0 : (0 : ℝ) < b := Nat.cast_pos.2 (Nat.pos_of_ne_zero (NeZero.ne b))
  have h2 : (0 : ℝ) < ℓ₂ := Nat.cast_pos.2 (Nat.pos_of_ne_zero (NeZero.ne ℓ₂))
  have h3 : (0 : ℝ) < ℓ₃ := Nat.cast_pos.2 (Nat.pos_of_ne_zero (NeZero.ne ℓ₃))
  have hν : nuC b ℓ₂ ℓ₃ ≠ 0 := IsProbabilityMeasure.ne_zero _
  have each : ∀ ω : Inner b ℓ₂ ℓ₃, -deriv (deriv (fun Θ => Real.log
      (Zr (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) (phiC b ℓ₂ ℓ₃) β X Θ))) 0
      ≤ (1 / (2 * (b : ℝ))) ^ 2 * (Fintype.card (Ray b ℓ₂ ℓ₃) : ℝ)
        * (β * ε - β * ε ^ 2 / (24 * β + 3)) := by
    intro ω
    have h1 : ∀ x, sig b ℓ₂ ℓ₃ x ≠ x := by
      intro x h
      have := congrArg Prod.fst h
      exact one_ne b hb (by simpa [sig] using this)
    have h2' : ∀ x, sig b ℓ₂ ℓ₃ (sig b ℓ₂ ℓ₃ x) ≠ x := by
      intro x h
      have := congrArg Prod.fst h
      exact two_ne b hb (by simpa [sig, add_assoc] using this)
    have inj : Function.Injective (sig b ℓ₂ ℓ₃) := by
      intro x y h
      simp only [sig, Prod.mk.injEq, add_left_inj] at h
      exact Prod.ext h.1 h.2
    have hK : ∀ x, Km (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) x (sig b ℓ₂ ℓ₃ x)
        = mC b ℓ₂ ℓ₃ hb ω (.inl x) := by
      intro x
      unfold Km
      rw [if_neg (Ne.symm (h1 x)), Finset.sum_eq_single (Sum.inl x),
        Finset.sum_eq_zero, add_zero, if_pos ⟨rfl, rfl⟩]
      · intro e _
        rw [if_neg]
        rintro ⟨ht, hs⟩
        rcases e with ⟨c', s'⟩ | ⟨⟨c', s'⟩, μ⟩
        · simp only [tgtC, srcC, sig] at ht hs
          have a1 := congrArg Prod.fst ht
          have a2 := congrArg Prod.fst hs
          simp only at a1 a2
          exact two_ne b hb (by linear_combination a1 - a2)
        · simp only [tgtC, srcC, sig] at ht hs
          have a := congrArg Prod.fst ht
          have b' := congrArg Prod.fst hs
          exact one_ne b hb (by simpa using b'.symm.trans a)
      · intro e _ he
        rw [if_neg]
        rintro ⟨hs, ht⟩
        rcases e with y | ⟨⟨c', s'⟩, μ⟩
        · exact he (congrArg Sum.inl hs)
        · simp only [tgtC, srcC, sig] at ht hs
          have a := congrArg Prod.fst ht
          have a' := congrArg Prod.fst hs
          simp only at a a'
          exact one_ne b hb (by linear_combination a' - a)
      · simp
    refine ward_ring (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) (norm_mC b ℓ₂ ℓ₃ hb ω)
      (sig b ℓ₂ ℓ₃) inj h1 h2' Sum.inl (fun _ => rfl) (fun _ => rfl) hK
      (fun x => (row_le _ _ _ (norm_mC b ℓ₂ ℓ₃ hb ω) x).trans
        (by exact_mod_cast degC b ℓ₂ ℓ₃ x))
      (count_cyl b ℓ₂ ℓ₃ hb ω) (phiC b ℓ₂ ℓ₃) (κ := 1 / (2 * (b : ℝ))) (fun _ => rfl)
      (fun e he => ?_) hβ hX ε1 (fun x => ?_)
    · rcases e with y | y
      · exact absurd rfl (he y)
      · rfl
    · have hl : srcC b ℓ₂ ℓ₃ (.inl x) ≠ tgtC b ℓ₂ ℓ₃ (.inl x) := fun h => h1 x h.symm
      refine mean_plaquette_two _ _ _ (norm_mC b ℓ₂ ℓ₃ hb ω) hβ.le (degC b ℓ₂ ℓ₃) hl ?_
      intro f hf h
      obtain ⟨c, s⟩ := x
      rcases f with ⟨c', s'⟩ | ⟨⟨c', s'⟩, μ⟩
      · simp only [srcC, tgtC, Prod.mk.injEq] at h
        rcases h with ⟨⟨a1, a2⟩, -⟩ | ⟨⟨a1, -⟩, a3, -⟩
        · exact hf (by rw [a1, a2])
        · rw [a1, add_assoc] at a3
          exact two_ne b hb (by simpa using a3)
      · simp only [srcC, tgtC, Prod.mk.injEq] at h
        rcases h with ⟨⟨a1, -⟩, a3, -⟩ | ⟨⟨a1, -⟩, a3, -⟩
        · exact one_ne b hb (by simpa using a3.symm.trans a1)
        · exact one_ne b hb (by simpa using a1.symm.trans a3)
  have h := mix_le (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (phiC b ℓ₂ ℓ₃) (nuC b ℓ₂ ℓ₃)
    (mC b ℓ₂ ℓ₃ hb) (fun ω => Real.exp (β * innerAction b ℓ₂ ℓ₃ ω)) hν (cont_mC b ℓ₂ ℓ₃ hb)
    (continuous_const.mul (cont_innerAction b ℓ₂ ℓ₃)).rexp (fun _ => Real.exp_pos _) hX each
  have hc : (Fintype.card (Ray b ℓ₂ ℓ₃) : ℝ) = 2 * b * (ℓ₂ * ℓ₃) := by
    simp [Fintype.card_prod, ZMod.card]
  rw [hc] at h
  unfold Kcyl Zcyl
  have := mul_le_mul_of_nonneg_left h
    (div_nonneg (by positivity : (0:ℝ) ≤ 2 * b) (mul_pos h2 h3).le)
  refine this.trans_eq ?_
  field_simp

/-- Theorem 2 as displayed: `K̃_{2,b} ≤ B(β) < β - 3β/(7β+6)`. -/
theorem theorem_two (hb : 2 ≤ b) {β : ℝ} (hβ : 0 < β) {X : Q} (hX : UnitIm X) :
    let e := Real.sqrt (7 * β / (7 * β + 6))
    (2 * (b : ℝ)) / ((ℓ₂ : ℝ) * ℓ₃) * Kcyl b ℓ₂ ℓ₃ hb β X ≤ β * e - β * e ^ 2 / (24 * β + 3) ∧
    β * e - β * e ^ 2 / (24 * β + 3) < β - 3 * β / (7 * β + 6) := by
  intro e
  refine ⟨first_doubling_ward b ℓ₂ ℓ₃ hb hβ hX, ?_⟩
  have h := mul_lt_mul_of_pos_left (sqrt_seven_lt hβ) hβ
  have n : 0 ≤ β * e ^ 2 / (24 * β + 3) := div_nonneg (by positivity) (by linarith)
  have eq : β * (1 - 3 / (7 * β + 6)) = β - 3 * β / (7 * β + 6) := by ring
  change β * e < β * (1 - 3 / (7 * β + 6)) at h
  linarith

end Cyl2

#print axioms theorem_two
#print axioms AG_le
#print axioms ward_ring
#print axioms mix_le
#print axioms first_doubling_ward

end YM.Ring
