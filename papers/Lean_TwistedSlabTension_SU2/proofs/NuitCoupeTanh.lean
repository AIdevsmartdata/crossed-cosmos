import Sectors

/-!
The response of the two partition functions is the logistic transform
of the log odds. Its Lipschitz constant is one half.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sectors
open Set
set_option maxHeartbeats 480000

def odds (S : Sectors) (M t : ℕ) := Real.log (S.even.Y M t) - Real.log (S.odd.Y M t)

private def response (x : ℝ) := (Real.exp x - 1) / (Real.exp x + 1)

private lemma response_tanh (x : ℝ) : response x = Real.tanh (x/2) := by
  have he : Real.exp x = Real.exp (x/2)^2 := by
    rw [sq, ← Real.exp_add, add_halves]
  rw [response, Real.tanh_eq, Real.exp_neg, he]
  have hp := Real.exp_pos (x/2)
  field_simp

private lemma response_lipschitz (x y : ℝ) :
    |response x - response y| ≤ (1/2:ℝ) * |x-y| := by
  let d : ℝ → ℝ := fun z => (Real.exp z*(Real.exp z+1) - (Real.exp z-1)*Real.exp z) /
    (Real.exp z+1)^2
  have hd (z : ℝ) : HasDerivAt response (d z) z := by
    exact ((Real.hasDerivAt_exp z).sub_const (1:ℝ)).div
      ((Real.hasDerivAt_exp z).add_const (1:ℝ)) (by simp; positivity)
  have he (z : ℝ) : |d z| ≤ (1/2:ℝ) := by
    unfold d
    rw [show Real.exp z*(Real.exp z+1) - (Real.exp z-1)*Real.exp z = 2*Real.exp z by ring,
      abs_of_nonneg (by positivity)]
    apply (div_le_iff₀ (by positivity)).mpr
    nlinarith only [sq_nonneg (Real.exp z - 1)]
  exact Convex.norm_image_sub_le_of_norm_hasDerivWithin_le
    (fun z _ => (hd z).hasDerivWithinAt) (fun z _ => he z) convex_univ
      (mem_univ y) (mem_univ x)

theorem odds_response (S : Sectors) {M t : ℕ} (hm : 1 ≤ M) (ht : 1 ≤ t) (u : ℝ) :
    2 * |S.R M t - Real.tanh (u/2)| ≤ |S.odds M t - u| := by
  have hp := S.even.Y_pos hm ht
  have hq := S.odd.Y_pos hm ht
  have he : S.R M t = response (S.odds M t) := by
    rw [R, Z, response, odds, Real.exp_sub, Real.exp_log hp,Real.exp_log hq]
    field_simp
  rw [he, ← response_tanh]
  linarith only [response_lipschitz (S.odds M t) u]

#print axioms odds_response
end Tension.Sectors
