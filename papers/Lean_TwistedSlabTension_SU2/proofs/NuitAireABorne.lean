import NuitAireA

/-! The averaged physical measure has nonnegative density. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 880000

variable {N M t u v : ℕ}

lemma weighted_abs (β : ℝ) (s : Bool)
    (hN : 0 < N) (hM : 0 < M) (ht : 0 < t)
    (F : Field N M t → ℝ) (hF : ∀ U, |F U| ≤ 1) :
    |weighted β N M t s F| ≤ boxZ β N s M t := by
  haveI := sides_pos hN hM ht
  rw [weighted,dif_pos ⟨hN,hM,ht⟩,boxZ,dif_pos ⟨hN,hM,ht⟩,Zt,← Real.norm_eq_abs]
  refine (norm_integral_le_integral_norm _).trans (integral_mono_of_nonneg
    (Filter.Eventually.of_forall fun U => norm_nonneg _)
    ((dens_continue (wt_poids β).cont negOne (flux s)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)) (Filter.Eventually.of_forall fun U => ?_))
  have hd := (dens_pos (wt_poids β).pos negOne (flux s) U).le
  dsimp only
  rw [Real.norm_eq_abs,abs_mul,abs_of_nonneg hd]
  exact mul_le_of_le_one_left hd (hF U)

lemma even_abs (β : ℝ) (hN : 0 < N) (hM : 0 < M) (ht : 0 < t)
    (F : Field N M t → ℝ) (hF : ∀ U, |F U| ≤ 1) :
    |even β N M t F| ≤ Yf β N M t := by
  rw [even,Yf,abs_div,abs_of_pos (by norm_num : (0:ℝ) < 2)]
  exact div_le_div_of_nonneg_right ((abs_add_le _ _).trans
    (add_le_add (weighted_abs β false hN hM ht F hF)
      (weighted_abs β true hN hM ht F hF))) (by norm_num)

theorem abs_w (β : ℝ) (a : Short N) (hN : 0 < N)
    (hu : 0 < u) (hv : 0 < v) (huM : u < M) (hvt : v < t) :
    |w β a u v M t| ≤ 1 := by
  have hm := hu.trans huM
  have ht := hv.trans hvt
  have hy := Yf_pos β hN hm ht
  rw [w,abs_div,abs_of_pos hy]
  exact (div_le_one hy).mpr (even_abs β hN hm ht _ (fun U => half_bound _))

theorem abs_z (β : ℝ) (a : Short N) (hN : 0 < N)
    (hM : 0 < M) (ht : 0 < t) (v : ℕ) :
    |z β a v M t| ≤ 1 := by
  have hy := Yf_pos β hN hM ht
  rw [z,abs_div,abs_of_pos hy]
  apply (div_le_one hy).mpr
  apply even_abs β hN hM ht
  intro U
  rw [loops,abs_mul]
  exact (mul_le_of_le_one_left (abs_nonneg _) (half_bound _)).trans (half_bound _)

#print axioms abs_w
end Area.Wilson
