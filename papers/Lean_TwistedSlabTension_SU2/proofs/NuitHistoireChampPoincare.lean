/- Adapted from YM.Copies.L7.ChampPoincare for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChamp

/-!
Fourier exponentials on the magnetic torus. The diagonal transition assigns the sign to the last site of each line. A translation by one lattice step puts the seam at site zero.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre
open Finset
open scoped Matrix ComplexConjugate

variable {T : Box} {b m : ℕ}

def stepEquivT (i : Dir) : Equiv.Perm (SiteT T b m) where
  toFun := stepT i
  invFun x := Function.update x i ((finRotate _).symm (x i))
  left_inv x := by
    simp only [stepT, Function.update_self, Equiv.symm_apply_apply, Function.update_idem, Function.update_eq_self]
  right_inv x := by
    simp only [stepT, Function.update_self, Equiv.apply_symm_apply, Function.update_idem, Function.update_eq_self]

theorem sum_stepT (i : Dir) {α : Type*} [AddCommMonoid α] (f : SiteT T b m → α) :
    ∑ x, f (stepT i x) = ∑ x, f x := Equiv.sum_comp (stepEquivT i) f

def phaseT (a : Colour) (l : Mode T b m) (i : Dir) : ℂ :=
  Complex.exp (Complex.I * (momentum (T := T) (b := b) (m := m) a l i : ℂ))

def waveT (a : Colour) (l : Mode T b m) (x : SiteT T b m) : ℂ :=
  ∏ i : Dir, phaseT a l i ^ (x i).val

private lemma halfShift_cases (a : Colour) (i : Dir) :
    halfShift a i = 0 ∨ halfShift a i = 1/2 := by
  fin_cases i <;> simp [halfShift, em]

theorem phaseT_power (a : Colour) (l : Mode T b m) (i : Dir) :
    phaseT a l i ^ side T b m i = if halfShift a i ≠ 0 then -1 else 1 := by
  have hn : (side T b m i : ℂ) ≠ 0 := by exact_mod_cast (Fin.pos (l i)).ne'
  unfold phaseT momentum
  rw [← Complex.exp_nat_mul]
  push_cast
  rw [show (side T b m i : ℂ) * (Complex.I *
    (2 * Real.pi * ((l i).val + (halfShift a i : ℂ)) / side T b m i)) =
    (l i).val * (2 * Real.pi * Complex.I) + 2 * (halfShift a i : ℂ) * Real.pi * Complex.I by
      field_simp, Complex.exp_add, Complex.exp_nat_mul_two_pi_mul_I, one_mul]
  rcases halfShift_cases a i with h | h
  · simp [h]
  · norm_num [h, Complex.exp_pi_mul_I]

private lemma rot_val {n : ℕ} (x : Fin n) :
    (finRotate n x).val = if x.val + 1 = n then 0 else x.val + 1 := by
  cases n with
  | zero => exact x.elim0
  | succ n =>
    rw [finRotate_apply, Fin.val_add_one]
    simp [Fin.ext_iff]


theorem signT_sq (i : Dir) (x : SiteT T b m) (a : Colour) : signT i x a ^ 2 = 1 := by
  unfold signT; split <;> norm_num

theorem waveT_step (a : Colour) (l : Mode T b m) (x : SiteT T b m) (i : Dir) :
    (signT i x a : ℂ) * waveT a l (stepT i x) = phaseT a l i * waveT a l x := by
  have he : (signT i x a : ℂ) * phaseT a l i ^ (stepT i x i).val =
      phaseT a l i * phaseT a l i ^ (x i).val := by
    rw [← pow_succ']
    unfold stepT
    rw [Function.update_self, rot_val]
    by_cases h : (x i).val + 1 = side T b m i
    · rw [if_pos h, h, phaseT_power]
      simp [signT, h, apply_ite Complex.ofReal]
    · simp [signT, h]
  unfold waveT
  rw [← mul_prod_erase _ _ (mem_univ i), ← mul_prod_erase _ (fun j => phaseT a l j ^ (x j).val) (mem_univ i),
    ← mul_assoc, ← mul_assoc, he]
  congr 1
  refine prod_congr rfl fun j hj => ?_
  rw [stepT, Function.update_of_ne (mem_erase.mp hj).1]

theorem norm_phaseT (a : Colour) (l : Mode T b m) (i : Dir) : ‖phaseT a l i‖ = 1 := by
  exact Complex.norm_exp_I_mul_ofReal _

theorem norm_waveT (a : Colour) (l : Mode T b m) (x : SiteT T b m) : ‖waveT a l x‖ = 1 := by
  simp [waveT, norm_prod, norm_pow, norm_phaseT]

private lemma zn_eq {n : ℕ} (u v : Fin n) (z : ℤ)
    (hz : (u.val : ℝ) = v.val + z * (n : ℝ)) : u = v := by
  have he : (u.val : ℤ) = v.val + z * (n : ℤ) := by exact_mod_cast hz
  have h₁ : z ≤ 0 := by
    by_contra! h
    have := mul_le_mul_of_nonneg_right (show (1 : ℤ) ≤ z by omega) (Int.natCast_nonneg n)
    omega
  have h₂ : 0 ≤ z := by
    by_contra! h
    have := mul_le_mul_of_nonneg_right (show z ≤ (-1 : ℤ) by omega) (Int.natCast_nonneg n)
    omega
  simp [le_antisymm h₁ h₂] at he
  exact Fin.ext he

theorem phaseT_injective (a : Colour) :
    Function.Injective (fun l : Mode T b m => phaseT a l) := by
  intro l r e
  funext i
  have h := congrFun e i
  obtain ⟨z, hz⟩ := Complex.exp_eq_exp_iff_exists_int.mp h
  let k := momentum (T := T) (b := b) (m := m) a
  have hc : (k l i : ℂ) = k r i + 2 * (Real.pi : ℂ) * z := by
    apply mul_left_cancel₀ Complex.I_ne_zero
    linear_combination hz
  have hr : k l i = k r i + 2 * Real.pi * z := by exact_mod_cast hc
  have hn : (side T b m i : ℝ) ≠ 0 := by exact_mod_cast (Fin.pos (l i)).ne'
  apply zn_eq _ _ z
  dsimp [k, momentum] at hr
  have hp := Real.pi_pos
  field_simp at hr
  linarith


private lemma phaseT_unit (a : Colour) (l : Mode T b m) (i : Dir) :
    phaseT a l i * star (phaseT a l i) = 1 := by
  rw [Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq, norm_phaseT]
  simp

private lemma waveT_dual_step (a : Colour) (l : Mode T b m) (x : SiteT T b m) (i : Dir) :
    star (waveT a l x) * (signT i x a : ℂ) = phaseT a l i * star (waveT a l (stepT i x)) := by
  have h := congrArg star (waveT_step a l x i)
  simp only [star_mul, Complex.star_def, Complex.conj_ofReal] at h
  have hs : (signT i x a : ℂ) ^ 2 = 1 := by exact_mod_cast signT_sq i x a
  calc
    _ = phaseT a l i * (star (waveT a l x) * star (phaseT a l i)) * (signT i x a : ℂ) := by
      rw [mul_left_comm, phaseT_unit, mul_one]
    _ = _ := by
      simp only [Complex.star_def]
      rw [← h, mul_assoc, mul_assoc, ← sq, hs, mul_one]

/-- Unnormalized transform for one color. -/
def fourierT (a : Colour) (u : SiteT T b m → ℂ) (l : Mode T b m) : ℂ :=
  ∑ x, star (waveT a l x) * u x

theorem fourierT_step (a : Colour) (u : SiteT T b m → ℂ) (l : Mode T b m) (i : Dir) :
    fourierT a (fun x => signT i x a * u (stepT i x)) l = phaseT a l i * fourierT a u l := by
  unfold fourierT
  rw [← sum_stepT i (fun x => star (waveT a l x) * u x), mul_sum]
  refine sum_congr rfl fun x _ => ?_
  rw [← mul_assoc, waveT_dual_step, mul_assoc]

theorem card_siteT (T : Box) (b m : ℕ) : Fintype.card (SiteT T b m) = vol T b m := by
  simp [SiteT, Mode, Fintype.card_pi, vol]

theorem fourierT_wave (a : Colour) (l r : Mode T b m) :
    fourierT a (waveT a r) l = if l = r then (vol T b m : ℂ) else 0 := by
  split
  next h =>
    subst r
    have hu (x : SiteT T b m) : star (waveT a l x) * waveT a l x = 1 := by
      rw [mul_comm, Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq, norm_waveT]
      simp
    simp only [fourierT, hu]
    simp [vol]
  next h =>
    by_contra hn
    apply h
    apply phaseT_injective a
    funext i
    apply mul_right_cancel₀ hn
    rw [← fourierT_step]
    have he : (fun x => (signT i x a : ℂ) * waveT a r (stepT i x)) =
        (fun x => phaseT a r i * waveT a r x) := funext fun x => waveT_step a r x i
    rw [he]
    unfold fourierT
    rw [mul_sum]
    exact sum_congr rfl fun x _ => mul_left_comm _ _ _

def waveMatrixT (T : Box) (b m : ℕ) (a : Colour) :
    Matrix (SiteT T b m) (Mode T b m) ℂ := Matrix.of fun x l => waveT a l x

theorem waveMatrixT_gram (T : Box) (b m : ℕ) (a : Colour) :
    (waveMatrixT T b m a)ᴴ * waveMatrixT T b m a =
      (vol T b m : ℂ) • (1 : Matrix (Mode T b m) (Mode T b m) ℂ) := by
  ext l r
  simpa only [Matrix.mul_apply, Matrix.conjTranspose_apply, waveMatrixT, Matrix.of_apply,
    Matrix.smul_apply, Matrix.one_apply, smul_eq_mul, mul_ite, mul_one, mul_zero, fourierT] using
    fourierT_wave a l r


theorem waveMatrixT_cogram (T : Box) (b m : ℕ) (a : Colour) :
    waveMatrixT T b m a * (waveMatrixT T b m a)ᴴ =
      (vol T b m : ℂ) • (1 : Matrix (SiteT T b m) (SiteT T b m) ℂ) := by
  ext x y
  haveI : Nonempty (SiteT T b m) := ⟨x⟩
  have hv : (vol T b m : ℂ) ≠ 0 := by
    rw [← card_siteT]
    exact_mod_cast Fintype.card_ne_zero
  let W := waveMatrixT T b m a
  let d := (vol T b m : ℂ)
  have he : (d⁻¹ • Wᴴ) * W = 1 := by
    rw [Matrix.smul_mul, waveMatrixT_gram, inv_smul_smul₀ hv]
  have hid : W * Wᴴ = d • (1 : Matrix (SiteT T b m) (SiteT T b m) ℂ) := by
    rw [← mul_eq_one_comm.mp he, Matrix.mul_smul, smul_inv_smul₀ hv]
  exact congrArg (fun M => M x y) hid

theorem fourierT_inverse (a : Colour) (u : SiteT T b m → ℂ) (x : SiteT T b m) :
    ∑ l : Mode T b m, waveT a l x * fourierT a u l = (vol T b m : ℂ) * u x := by
  let W := waveMatrixT T b m a
  change (W *ᵥ (Wᴴ *ᵥ u)) x = _
  rw [Matrix.mulVec_mulVec, waveMatrixT_cogram, Matrix.smul_mulVec, Matrix.one_mulVec]
  rfl

theorem fourierT_parseval (a : Colour) (u v : SiteT T b m → ℂ) :
    ∑ l : Mode T b m, star (fourierT a u l) * fourierT a v l =
      (vol T b m : ℂ) * ∑ x, star (u x) * v x := by
  change (∑ l, star (∑ x, star (waveT a l x) * u x) * fourierT a v l) = _
  simp only [star_sum, star_mul, star_star, sum_mul]
  rw [sum_comm, mul_sum]
  refine sum_congr rfl fun x _ => ?_
  simp only [mul_assoc, ← mul_sum, fourierT_inverse]
  ring

theorem fourierT_norm (a : Colour) (u : SiteT T b m → ℂ) :
    ∑ l : Mode T b m, ‖fourierT a u l‖ ^ 2 = (vol T b m : ℝ) * ∑ x, ‖u x‖ ^ 2 := by
  apply Complex.ofReal_injective
  have hs (z : ℂ) : ((‖z‖^2 : ℝ) : ℂ) = star z * z := by
    rw [mul_comm, Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq]
  simp only [Complex.ofReal_sum, Complex.ofReal_mul, Complex.ofReal_natCast, hs]
  exact fourierT_parseval a u u

/-- One color of the 0-form transform. -/
def fourier0T (v : E0T T b m) (a : Colour) (l : Mode T b m) : ℂ :=
  fourierT a (fun x => v (x,a)) l

def fourier1T (A : E1T T b m) (a : Colour) (l : Mode T b m) (i : Dir) : ℂ :=
  fourier0T (componentT A i) a l

def fourier2T (B : E2T T b m) (a : Colour) (l : Mode T b m) (p : Face) : ℂ :=
  fourierT a (fun x => B ((x,p),a)) l

theorem fourier0T_diff (v : E0T T b m) (a : Colour) (l : Mode T b m) (i : Dir) :
    fourier0T (diffT i v) a l =
      grad (momentum (T := T) (b := b) (m := m) a l) i * fourier0T v a l := by
  have ht : fourier0T (transT i v) a l = phaseT a l i * fourier0T v a l := by
    simpa only [fourier0T, transT, Complex.ofReal_mul] using
      fourierT_step a (fun x => (v (x,a) : ℂ)) l i
  rw [show grad (momentum (T := T) (b := b) (m := m) a l) i = phaseT a l i - 1 from rfl,
    sub_mul, one_mul, ← ht]
  simp only [fourier0T, fourierT, diffT, Pi.sub_apply, Complex.ofReal_sub, mul_sub, sum_sub_distrib]

theorem fourierT_d0 (v : E0T T b m) (a : Colour) (l : Mode T b m) (i : Dir) :
    fourier1T (d0T v) a l i =
      grad (momentum (T := T) (b := b) (m := m) a l) i * fourier0T v a l :=
  fourier0T_diff v a l i

theorem fourierT_d1 (A : E1T T b m) (a : Colour) (l : Mode T b m) :
    fourier2T (d1T A) a l =
      curl (momentum (T := T) (b := b) (m := m) a l) *ᵥ fourier1T A a l := by
  funext p
  let i := p.val.1
  let j := p.val.2
  have h : fourier2T (d1T A) a l p =
      fourier0T (diffT i (componentT A j)) a l - fourier0T (diffT j (componentT A i)) a l := by
    simp only [fourier2T, d1T, fourier0T, fourierT, i, j, Complex.ofReal_sub, mul_sub,
      sum_sub_distrib]
  rw [h, fourier0T_diff, fourier0T_diff]
  simp [Matrix.mulVec, dotProduct, curl, sub_mul, ite_mul, sum_sub_distrib, fourier1T, i, j]


/-!
Each color acquires a factor −1 around a short axis. A telescoping argument on the unit circle proves the Poincaré inequality.
-/

theorem vol_posT (T : Box) (hb : 0 < b) (hm : 0 < m) : 0 < vol T b m := by
  apply prod_pos
  intro i _
  cases T <;> fin_cases i <;> simp [side, hm, hb]

private lemma unit_power_bound {z : ℂ} (hz : ‖z‖ = 1) (n : ℕ) :
    ‖z ^ n - 1‖ ≤ (n : ℝ) * ‖z - 1‖ := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ, Nat.cast_succ, add_mul, one_mul]
    calc
      _ = ‖(z ^ n - 1) * z + (z - 1)‖ := by ring_nf
      _ ≤ ‖(z ^ n - 1) * z‖ + ‖z - 1‖ := norm_add_le ..
      _ ≤ _ := by rw [norm_mul, hz, mul_one]; exact add_le_add_left ih _

theorem grad_sqT (k : Mom) (i : Dir) : ‖grad k i‖ ^ 2 = 2 - 2 * Real.cos (k i) := by
  apply Complex.ofReal_injective
  rw [← Complex.normSq_eq_norm_sq, ← Complex.mul_conj]
  unfold grad
  rw [mul_comm Complex.I, Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  simp only [map_sub, map_add, map_one, map_mul, Complex.conj_ofReal, Complex.conj_I]
  push_cast
  linear_combination Complex.cos_sq_add_sin_sq (k i : ℂ) -
    Complex.sin (k i : ℂ)^2 * Complex.I_sq

theorem lam_sumT (k : Mom) : lam k = ∑ i, ‖grad k i‖ ^ 2 := by simp only [lam, grad_sqT]

theorem lam_leT (k : Mom) : lam k ≤ 16 := by
  calc
    _ ≤ ∑ _ : Dir, (4 : ℝ) := sum_le_sum fun i _ => by linarith [Real.neg_one_le_cos (k i)]
    _ = _ := by norm_num [Dir]

theorem lam_lowerT (a : Colour) (l : Mode T b m) :
    4 ≤ (b : ℝ)^2 * lam (momentum (T := T) (b := b) (m := m) a l) := by
  obtain ⟨i, hi, hs⟩ : ∃ i : Dir, side T b m i = b ∧ halfShift a i ≠ 0 := by
    by_cases h : a = 0
    · exact ⟨1, rfl, by simp [halfShift, h]⟩
    · exact ⟨0, rfl, by simp [halfShift, h]⟩
  have he := phaseT_power a l i
  rw [hi, if_pos hs] at he
  have hu := unit_power_bound (norm_phaseT a l i) b
  rw [he, show (-1 : ℂ) - 1 = -2 by norm_num, norm_neg, Complex.norm_ofNat] at hu
  have h := pow_le_pow_left₀ (by norm_num) hu 2
  rw [mul_pow] at h
  rw [lam_sumT]
  refine le_trans (show (4:ℝ) ≤ (b:ℝ)^2 * ‖phaseT a l i - 1‖^2 by linarith only [h]) ?_
  exact mul_le_mul_of_nonneg_left (single_le_sum (f := fun j => ‖phaseT a l j - 1‖^2)
      (fun j _ => sq_nonneg _) (mem_univ i)) (sq_nonneg _)

theorem parseval0T (v : E0T T b m) (a : Colour) :
    ∑ l, ‖fourier0T v a l‖ ^ 2 = (vol T b m : ℝ) * ∑ x, v (x,a)^2 := by
  simpa only [fourier0T, Complex.norm_real, Real.norm_eq_abs, sq_abs] using
    fourierT_norm a (fun x => (v (x,a) : ℂ))

/-- Real energy without volume normalization and the scalar multiplier. -/
theorem d0T_energy (v : E0T T b m) (a : Colour) :
    (vol T b m : ℝ) * (∑ i : Dir, ∑ x, diffT i v (x,a)^2) =
      ∑ l : Mode T b m, lam (momentum (T := T) (b := b) (m := m) a l) * ‖fourier0T v a l‖^2 := by
  rw [mul_sum]
  simp only [← parseval0T, fourier0T_diff, norm_mul, mul_pow, lam_sumT, sum_mul]
  rw [sum_comm]

theorem poincare_colourT (hb : 0 < b) (hm : 0 < m) (v : E0T T b m) (a : Colour) :
    4 * (∑ x, v (x,a)^2) ≤ (b : ℝ)^2 * (∑ i : Dir, ∑ x, diffT i v (x,a)^2) ∧
    (∑ i : Dir, ∑ x, diffT i v (x,a)^2) ≤ 16 * (∑ x, v (x,a)^2) := by
  have hv : 0 < (vol T b m : ℝ) := by exact_mod_cast vol_posT T hb hm
  constructor
  · apply le_of_mul_le_mul_left _ hv
    rw [mul_left_comm, mul_left_comm (vol T b m : ℝ), ← parseval0T, d0T_energy, mul_sum, mul_sum]
    refine sum_le_sum fun l _ => ?_
    rw [← mul_assoc]
    exact mul_le_mul_of_nonneg_right (lam_lowerT a l) (sq_nonneg _)
  · apply le_of_mul_le_mul_left _ hv
    rw [mul_left_comm (vol T b m : ℝ) 16, ← parseval0T, d0T_energy, mul_sum]
    exact sum_le_sum fun l _ => mul_le_mul_of_nonneg_right (lam_leT _) (sq_nonneg _)

theorem poincare0T (hb : 0 < b) (hm : 0 < m) (v : E0T T b m) :
    4 * (∑ p, v p ^ 2) ≤ (b:ℝ)^2 * (∑ p, d0T v p ^ 2) ∧
    (∑ p, d0T v p ^ 2) ≤ 16 * (∑ p, v p ^ 2) := by
  have h0 : ∑ p, v p^2 = ∑ a : Colour, ∑ x, v (x,a)^2 := by
    rw [Fintype.sum_prod_type, sum_comm]
  have h1 : ∑ p, d0T v p^2 = ∑ a : Colour, ∑ i : Dir, ∑ x, diffT i v (x,a)^2 := by
    rw [Fintype.sum_prod_type, sum_comm]
    refine sum_congr rfl fun a _ => ?_
    rw [Fintype.sum_prod_type, sum_comm]
    rfl
  rw [h0, h1, mul_sum, mul_sum, mul_sum]
  exact ⟨sum_le_sum fun a _ => (poincare_colourT hb hm v a).1,
    sum_le_sum fun a _ => (poincare_colourT hb hm v a).2⟩

#print axioms YM.Copies.L7.Carre.waveMatrixT_gram
#print axioms YM.Copies.L7.Carre.fourierT_inverse
#print axioms YM.Copies.L7.Carre.fourierT_parseval
#print axioms YM.Copies.L7.Carre.fourierT_d0
#print axioms YM.Copies.L7.Carre.fourierT_d1
#print axioms YM.Copies.L7.Carre.poincare0T


theorem fourier0T_injective :
    Function.Injective (fun v : E0T T b m => fourier0T v) := by
  intro u v h
  funext p
  haveI : Nonempty (SiteT T b m) := ⟨p.1⟩
  have hv : (vol T b m : ℂ) ≠ 0 := by
    rw [← card_siteT]
    exact_mod_cast Fintype.card_ne_zero
  apply Complex.ofReal_injective
  apply mul_left_cancel₀ hv
  rw [← fourierT_inverse p.2 (fun x => (u (x,p.2) : ℂ)) p.1,
      ← fourierT_inverse p.2 (fun x => (v (x,p.2) : ℂ)) p.1]
  exact sum_congr rfl fun l _ => congrArg (waveT p.2 l p.1 * ·)
    (congrFun (congrFun h p.2) l)

theorem diffT_comm (i j : Dir) (v : E0T T b m) : diffT i (diffT j v) = diffT j (diffT i v) := by
  apply fourier0T_injective
  funext a l
  simp only [fourier0T_diff, mul_left_comm]

theorem d1T_d0T (v : E0T T b m) : d1T (d0T v) = 0 := by
  funext p
  let i := p.1.2.val.1
  let j := p.1.2.val.2
  exact sub_eq_zero.mpr (congrFun (diffT_comm i j v) (p.1.1,p.2))

theorem d0T_injective (hb : 0 < b) (hm : 0 < m) :
    Function.Injective (d0T (T := T) (b := b) (m := m)) := by
  intro u v e
  have hy : d0T (u-v) = 0 := by
    funext p
    have := congrFun e p
    simp only [d0T, diffT, transT, Pi.sub_apply, Pi.zero_apply] at this ⊢
    linarith
  have h := (poincare0T hb hm (u-v)).1
  rw [hy] at h
  simp only [Pi.zero_apply, zero_pow (by decide : 2 ≠ 0), sum_const_zero, mul_zero] at h
  funext p
  have hu := single_le_sum (f := fun t => (u-v) t ^ 2)
    (fun t _ => sq_nonneg _) (mem_univ p)
  apply sub_eq_zero.mp
  apply sq_eq_zero_iff.mp
  change (u p - v p)^2 ≤ _ at hu
  linarith [sq_nonneg (u p - v p)]

/-- The flat Laplacian on 1-forms acts component by component. -/
theorem poincare1T (hb : 0 < b) (hm : 0 < m) (A : E1T T b m) :
    4 * (∑ p, A p ^ 2) ≤ (b:ℝ)^2 * (∑ i : Dir, ∑ p, d0T (componentT A i) p ^ 2) ∧
    (∑ i : Dir, ∑ p, d0T (componentT A i) p ^ 2) ≤ 16 * (∑ p, A p ^ 2) := by
  have h1 : ∑ p, A p^2 = ∑ i : Dir, ∑ p, componentT A i p^2 := by
    simp only [Fintype.sum_prod_type, componentT]
    rw [sum_comm]
  rw [h1, mul_sum, mul_sum, mul_sum]
  exact ⟨sum_le_sum fun i _ => (poincare0T hb hm (componentT A i)).1,
    sum_le_sum fun i _ => (poincare0T hb hm (componentT A i)).2⟩

#print axioms YM.Copies.L7.Carre.d1T_d0T
#print axioms YM.Copies.L7.Carre.d0T_injective
#print axioms YM.Copies.L7.Carre.poincare1T

end YM.Copies.L7.Carre
