import YM.Copies.L7.Wilson
import YM.Copies.L7.Compare

/-!
A coarse uniform bound for all transverse subgrids, including aspect
one. The inverse fifth-power sum is the same one as in the relative
determinant estimate. Its zero-time summand pays the full Wilson term.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Slab
open Finset Filter _root_.L7 Compare
set_option maxHeartbeats 1300000
variable {b m : ℕ}

private theorem speed_lower (k : Mom) :
    ‖centered k‖ / 6 ≤ speedW k := by
  have hh : lam (centered k) = lam k := by
    refine sum_congr rfl fun i _ => ?_
    unfold centered center
    rw [mul_comm (2*Real.pi), Real.cos_sub_int_mul_two_pi]
  have hl : ‖centered k‖^2 / 4 ≤ lam k := by
    rw [← hh]
    exact (div_le_div_of_nonneg_right (radius_sq _) (by norm_num)).trans
      (ld_wilson_center _ (fun i => center_bound _))
  have hu : lam k ≤ 16 := by
    calc
      _ ≤ ∑ _i : Dir, (4:ℝ) := sum_le_sum fun i _ => by linarith [Real.neg_one_le_cos (k i)]
      _ = 16 := by norm_num
  have h0 : 0 ≤ lam k := le_trans (by positivity) hl
  have hs : ‖centered k‖ / 2 ≤ Real.sqrt (lam k) :=
    Real.le_sqrt_of_sq_le (by rw [div_pow]; norm_num; exact hl)
  let a := Real.sqrt (lam k)/2
  have ha : 0 ≤ a := by unfold a; positivity
  have ha' : a ≤ 2 := by
    have hu' := Real.sqrt_le_sqrt hu
    norm_num at hu'
    unfold a
    linarith
  have hlog : a/3 ≤ Real.log (a+1) := by
    have hi := Real.log_le_sub_one_of_pos (inv_pos.mpr (by positivity : 0 < a+1))
    rw [Real.log_inv] at hi
    have ht := mul_le_mul_of_nonneg_right hi (by positivity : 0 ≤ a+1)
    rw [sub_mul,inv_mul_cancel₀ (by positivity), one_mul] at ht
    have hp := Real.log_nonneg (show 1 ≤ a+1 by linarith)
    nlinarith
  have hw : Real.log (a+1) ≤ Real.arsinh a := by
    unfold Real.arsinh
    apply Real.log_le_log (by positivity)
    have hsq : 1 ≤ Real.sqrt (1 + a^2) := Real.le_sqrt_of_sq_le (by nlinarith)
    exact add_le_add le_rfl hsq
  change _ ≤ 2 * Real.arsinh a
  change ‖centered k‖ / 2 ≤ Real.sqrt (lam k) at hs
  have he : a = Real.sqrt (lam k)/2 := rfl
  linarith

lemma mesh_le (hb : 0 < b) (hm : 0 < m) (a : Colour) (p : TransverseMode b m) (t : ℝ) :
    mesh (m*b) ≤ radius (transverse a p) t := by
  refine le_trans ?_ (gap hb a p t)
  have hm' : (1:ℝ) ≤ m := by exact_mod_cast hm
  have hmp : (0:ℝ) < m := by linarith
  unfold mesh
  push_cast
  field_simp
  linarith

lemma mass_radius (hb : 0 < b) (hm : 0 < m) (a : Colour) (p : TransverseMode b m) :
    1/2 ≤ massW a p ∧
    ((m*b:ℕ):ℝ)*radius (transverse a p) 0 / 6 ≤ massW a p := by
  have he : ldSlice (transverse a p) 0 = transverse a p := by
    funext j
    by_cases hj : j = 3
    · subst j; rfl
    · simp [ldSlice,hj]
  have hh : radius (transverse a p) 0 / 6 ≤ speedW (transverse a p) := by
    rw [radius, he]
    exact speed_lower _
  have hlow : ((m*b:ℕ):ℝ)*radius (transverse a p) 0 / 6 ≤ massW a p := by
    rw [mul_div_assoc]
    exact mul_le_mul_of_nonneg_left hh (by positivity)
  have hm' : (1:ℝ) ≤ m := by exact_mod_cast hm
  refine ⟨le_trans ?_ hlow, hlow⟩
  have hle := mul_le_mul_of_nonneg_left (gap hb a p 0) (by positivity : 0 ≤ ((m*b:ℕ):ℝ))
  rw [Nat.cast_mul, mul_assoc, mul_div_cancel₀ _ (by positivity : (b:ℝ) ≠ 0)] at hle
  rw [Nat.cast_mul]
  linarith only [hle, Real.pi_gt_three, le_mul_of_one_le_left Real.pi_pos.le hm']

private theorem wave_control {t : ℝ} (ht : 1/2 ≤ t) :
    waveW t * t^5 ≤ 18 * 5^5 := by
  have hp : 0 < t := by linarith
  have h0 : 0 < 1 - Real.exp (-t) := sub_pos.mpr (Real.exp_lt_one_iff.mpr (by linarith))
  have hl : Real.exp (-t) ≤ 2/3 := by
    rw [Real.exp_neg, inv_eq_one_div, div_le_div_iff₀ (Real.exp_pos _) (by norm_num)]
    linarith [Real.add_one_le_exp t]
  have hw : waveW t ≤ 18 * Real.exp (-t) := by
    refine (F_bounds t hp).2.trans ((div_le_iff₀ h0).mpr ?_)
    nlinarith [Real.exp_pos (-t)]
  have he : t^5 ≤ 5^5 * Real.exp t := by
    have h := pow_le_pow_left₀ hp.le (show t ≤ 5*Real.exp (t/5) by
      linarith [Real.add_one_le_exp (t/5)]) 5
    rw [mul_pow,← Real.exp_nat_mul,show (↑(5:ℕ):ℝ)*(t/5)=t by push_cast; ring] at h
    exact h
  refine (mul_le_mul hw he (by positivity) (by positivity)).trans_eq ?_
  rw [Real.exp_neg]
  field_simp

def Wconstant : ℝ := 18 * 5^5 * 6^5 * 2592 * (3/Real.pi)^5

def radii (a : Colour) (p : TransverseMode b m) (i : ℕ) :=
  1 / radius (transverse a p) ((i:ℝ) * mesh (m*b))^5

lemma radii_nonneg (a : Colour) (p : TransverseMode b m) (i : ℕ) : 0 ≤ radii a p i :=
  div_nonneg zero_le_one (pow_nonneg (norm_nonneg _) _)

lemma subsum (hb : 0 < b) (hm : 0 < m) (a : Colour) (F : Finset (TransverseMode b m)) :
    (∑ p ∈ F, ∑ i ∈ range (3*(m*b)), radii a p i) ≤ (2592 * (K m)^5) * (b:ℝ)^5 := by
  refine le_trans (sum_le_sum_of_subset_of_nonneg (subset_univ F) ?_) (coded_sum hb hm a)
  exact fun p _ _ => sum_nonneg fun i _ => radii_nonneg a p i

lemma wave_sum (hb : 0 < b) (hm : 0 < m) (a : Colour) (F : Finset (TransverseMode b m)) :
    (∑ p ∈ F, waveW (massW a p)) ≤ Wconstant := by
  let c : ℝ := 18*5^5 * 6^5 / ((m*b:ℕ):ℝ)^5
  have hc : 0 < c := by unfold c; positivity
  have term (p : TransverseMode b m) : waveW (massW a p) ≤ c * radii a p 0 := by
    have hp := mass_radius hb hm a p
    have hn : 0 < waveW (massW a p) := (F_bounds _ (massW_pos hb hm a p)).1
    have hr : 0 < radius (transverse a p) 0 :=
      lt_of_lt_of_le (by positivity) (gap hb a p 0)
    have he := (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) hp.2 5)
      hn.le).trans (wave_control hp.1)
    simp only [c,radii,Nat.cast_zero,zero_mul]
    rw [div_pow,mul_pow] at he
    field_simp at he ⊢
    linarith only [he]
  refine le_trans (b := c*((2592 * (K m)^5) * (b:ℝ)^5)) ?_ ?_
  · refine le_trans ?_ (mul_le_mul_of_nonneg_left (subsum hb hm a F) hc.le)
    rw [mul_sum]
    exact sum_le_sum fun p _ => (term p).trans (mul_le_mul_of_nonneg_left
      (single_le_sum (f := radii a p) (fun i _ => radii_nonneg a p i)
        (mem_range.mpr (by positivity : 0 < 3*(m*b)))) hc.le)
  · apply le_of_eq
    unfold c Wconstant K
    push_cast
    field_simp

#print axioms wave_sum
end YM.Copies.L7.Slab
