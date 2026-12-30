import NuitAireDFixe
import NuitAireAImpair
import NuitAireAHauteur
import NuitAireABorne
import NuitAireDLimite
import Contrats

/-!
Recover the Wilson expectation with no extra twist on the long plane.
Only the short plane carries the imposed flux. The comparison is made
at fixed spatial size before letting that size tend to infinity.
-/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies TwistedSlab Filter
open scoped Topology
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {N M u v t : ℕ} {β q : ℝ} {S : Tension.Sectors}

def ordinary (β : ℝ) (a : Short N) (u v M t : ℕ) :=
  weighted β N M t false (rectangle a u v) / boxZ β N false M t

lemma Dominates.insertion [NeZero N] [NeZero M] [NeZero t] (h : Dominates N M β q)
    (F : Pair N M t → ℝ) (hf : ∀ b, |F b| ≤ 1) :
    |∫ b, cycle β (fun _ => -1) b * F b ∂vol N M t| ≤ q^t * Yf β N M t := by
  rw [← Real.norm_eq_abs,even_cycle,← integral_const_mul]
  refine (norm_integral_le_integral_norm _).trans (integral_mono_of_nonneg
    (Eventually.of_forall fun _ => norm_nonneg _)
    (((continuous_cycle β (fun _ => 1)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)).const_mul _) (Eventually.of_forall fun b => ?_))
  dsimp only
  rw [Real.norm_eq_abs,abs_mul]
  exact (mul_le_of_le_one_right (abs_nonneg _) (hf b)).trans (h.cycle_abs b)

lemma correction {z y e a d : ℝ} (hy : 0 < y) (hz : y ≤ z)
    (he : |e/y| ≤ 1) (h1 : |a-e| ≤ d*y) (h2 : |z-y| ≤ d*y) :
    |a/z-e/y| ≤ 2*d := by
  have hp := hy.trans_le hz
  have hd : 0 ≤ d := nonneg_of_mul_nonneg_left ((abs_nonneg _).trans h1) hy
  rw [show a/z-e/y = ((a-e) - (e/y)*(z-y))/z by field_simp; ring,
    abs_div,abs_of_pos hp]
  apply (div_le_iff₀ hp).mpr
  apply (abs_sub _ _).trans
  rw [abs_mul]
  have hw := (mul_le_of_le_one_left (abs_nonneg (z-y)) he).trans h2
  linarith only [h1,hw,mul_le_mul_of_nonneg_left hz hd]

lemma Dominates.err [NeZero N] [NeZero M] [NeZero t] (h : Dominates N M β q)
    (hs : WilsonTraces N β S) (a : Short N) (hu : 0 < u) (hv : 0 < v)
    (hm : u < M) (ht : v < t) :
    |ordinary β a u v M t - w β a u v M t| ≤ 2 * q^t := by
  have hn := NeZero.pos N
  have hm' := hu.trans hm
  have ht' := hv.trans ht
  have he := hs.even_eq hm' ht'
  have hy : 0 < Yf β N M t := he ▸ S.even.Y_pos hm' ht'
  have hz : Yf β N M t ≤ boxZ β N false M t := by
    rw [← he,(hs M t hm' ht').1]
    exact le_add_of_nonneg_right (S.odd.Y_pos hm' ht').le
  apply correction hy hz (abs_w β a hn hu hv hm ht)
  · rw [odd_w_cycle β a hm ht]
    exact h.insertion _ (colors_bound a u ht)
  rw [show boxZ β N false M t - Yf β N M t =
    (boxZ β N false M t - boxZ β N true M t)/2 by unfold Yf; ring,
    odd_cycle]
  simpa only [mul_one] using h.insertion (fun _ : Pair N M t => 1) (by simp)

theorem ordinary_limit (hn : 0 < N) (hs : WilsonTraces N β S) (a : Short N)
    (hu : 0 < u) (hv : 0 < v) {x : ℝ} (h : Iterated (w β a) u v x) :
    Iterated (ordinary β a) u v x := by
  letI : NeZero N := ⟨by omega⟩
  obtain ⟨b,hb,hl⟩ := h
  refine ⟨b,hb,?_⟩
  filter_upwards [hl,eventually_gt_atTop u] with M hm hw
  letI : NeZero M := ⟨by omega⟩
  obtain ⟨q,hq,hlq,hd⟩ := dominates_fixed N M β
  have ht : Tendsto (fun n : ℕ => 2 * q^n) atTop (𝓝 0) := by
    simpa only [mul_zero] using (tendsto_pow_atTop_nhds_zero_of_lt_one hq hlq).const_mul 2
  have hc : Tendsto (fun n => ordinary β a u v M n - w β a u v M n) atTop (𝓝 0) := by
    rw [tendsto_iff_dist_tendsto_zero]
    apply squeeze_zero' (Eventually.of_forall fun _ => dist_nonneg) _ ht
    filter_upwards [eventually_gt_atTop v] with t ht'
    letI : NeZero t := ⟨by omega⟩
    simpa only [Real.dist_eq,sub_zero] using hd.err hs a hu hv hw ht'
  simpa only [sub_add_cancel,zero_add] using hc.add hm

#print axioms ordinary_limit
end Area.Wilson
