import UB_StrictCut

/-!
Symmetry under exchange of the two longitudinal sides. The boundary
terms in the two integrations by parts vanish together because both
displacements vanish at the endpoints.
-/

noncomputable section
open scoped Interval
open MeasureTheory Set
namespace OneLoop

theorem transverse_sym (a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 < t) :
    transverse a b t = transverse b a t := by
  let F (n : ℕ) (x : ℝ) := ∫ s in x..t/2, cD n t s
  let W := fun x => F b x * mD a t x - F a x * mD b t x
  have da := segmentData a ha t ht
  have db := segmentData b hb t ht
  have dF (n : ℕ) (hn : 1 ≤ n) (x : ℝ) : HasDerivAt (F n) (-cD n t x) x := by
    have hc := (segmentData n hn t ht).continuous_D
    exact intervalIntegral.integral_hasDerivAt_left (hc.intervalIntegrable _ _)
      hc.stronglyMeasurable.stronglyMeasurableAtFilter hc.continuousAt
  have dW (x : ℝ) (hx : x ∈ Set.uIcc (0:ℝ) t) :
      HasDerivAt W (cD a t x * mD b t x - cD b t x * mD a t x) x := by
    rw [Set.uIcc_of_le ht.le] at hx
    have hma : HasDerivAt (mD a t) (2 * F a x) x := da.motion_D.2.2 x hx
    have hmb : HasDerivAt (mD b t) (2 * F b x) x := db.motion_D.2.2 x hx
    exact (((dF b hb x).mul hma).sub ((dF a ha x).mul hmb)).congr_deriv (by ring)
  have hm (n : ℕ) : Continuous (mD n t) :=
    (show CEntries (UD (n-1)) from heat_cont (step_D_nn _)).motion_path t
  have hl : Continuous (fun x => cD a t x * mD b t x) := da.continuous_D.mul (hm b)
  have hr : Continuous (fun x => cD b t x * mD a t x) := db.continuous_D.mul (hm a)
  have hc : Continuous (fun x => cD a t x * mD b t x - cD b t x * mD a t x) := hl.sub hr
  have he : (∫ x in (0:ℝ)..t, cD a t x * mD b t x - cD b t x * mD a t x) =
      W t - W 0 := intervalIntegral.integral_eq_sub_of_hasDerivAt dW (hc.intervalIntegrable 0 t)
  have h0 (n : ℕ) (hn : 1 ≤ n) : mD n t t = 0 := by
    have h := (segmentData n hn t ht).motion_D
    simpa only [sub_zero, h.1] using h.2.1 0 ⟨le_rfl, ht.le⟩
  rw [intervalIntegral.integral_sub (hl.intervalIntegrable _ _) (hr.intervalIntegrable _ _)] at he
  simp only [W, h0 a ha, h0 b hb, da.motion_D.1, db.motion_D.1, mul_zero, sub_zero] at he
  exact sub_eq_zero.mp he

theorem Q_sym (dim a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) {t : ℝ} (ht : 0 < t) :
    Q dim a b t = Q dim b a t := by
  have ho : orbital a b t = orbital b a t := by simp only [orbital, add_comm]
  rw [Q, Q, qS_sym a b t, ho, transverse_sym a b ha hb ht]
  unfold qN qT
  ring

theorem strict_cut_left {dim a b c : ℕ} (h₂ : 2 ≤ dim) (h₄ : dim ≤ 4)
    (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c) {t : ℝ} (ht : 0 < t) :
    Q dim a c t + Q dim b c t < Q dim (a+b) c t := by
  rw [Q_sym dim a c ha hc ht, Q_sym dim b c hb hc ht, Q_sym dim (a+b) c (by omega) hc ht]
  exact strict_cut dim c a b h₂ h₄ hc ha hb t ht

namespace Integrated

theorem weighted_sym (p : ℝ → ℝ) (dim a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    weighted p dim a b = weighted p dim b a := by
  unfold weighted
  exact setIntegral_congr_fun measurableSet_Ioi (fun t ht => by rw [Q_sym dim a b ha hb ht])

theorem C_sym (p : ℝ → ℝ) (dim a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    C p dim a b = C p dim b a := by
  rw [C, C, weighted_sym p dim a b ha hb, mul_comm (a:ℝ) (b:ℝ)]

theorem normalized_sym (p : ℝ → ℝ) (vol : ℝ) (dim a b : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    normalized p vol dim a b = normalized p vol dim b a := by
  rw [normalized, normalized, C_sym p dim a b ha hb, mul_comm (a:ℝ) (b:ℝ)]

end Integrated

#print axioms Q_sym
#print axioms strict_cut_left
#print axioms Integrated.C_sym
#print axioms Integrated.normalized_sym
end OneLoop
