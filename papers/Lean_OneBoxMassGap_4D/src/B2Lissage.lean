/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Paquets

/-! Localizing a translated reflected pair. We use the public RPPeak.Bulb
construction. Translation occurs in the second coordinate only. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Extraction Table.Pairing Metric
open scoped NNReal Topology InnerProductSpace ContDiff
variable {G : Gauge} {L : Register G} {Z : Table L}

abbrev Bumps (w : Future L timeAxis) := ℕ → Bulb (positions w.val) timeAxis
def concentrates {w : Future L timeAxis} (B : Bumps w) :=
  Tendsto (fun i => (B i).bump.rOut) atTop (𝓝 0)

def lens {w : Future L timeAxis} (B : Bumps w) (i : ℕ) : ProbeT L :=
  (B i).tests (tokens w.val)

def peaksOf {w : Future L timeAxis} (B : Bumps w) (h : concentrates B) : Peaks w.val where
  test i := (lens B i).f
  mass i := by
    change (∫ x, ((B i).r x : ℂ)) = _
    have e : (∫ x, ((B i).r x : ℂ)) = ↑(∫ x, (B i).r x) :=
      integral_ofReal (𝕜:=ℂ) (f:=(B i).r)
    rw [e]; simp [Bulb.r]; exact (B i).bump.integral_normed
  norm i := by
    change (∫ x, ‖((B i).r x : ℂ)‖) = _
    simp only [Complex.norm_real,Real.norm_eq_abs,Bulb.r,abs_of_nonneg ((B i).bump.nonneg_normed _)]
    exact (B i).bump.integral_normed
  shrink r hr := by
    filter_upwards [h.eventually (gt_mem_nhds hr)] with i hi
    intro x hx
    have hm : x ∈ tsupport (B i).f := subset_closure (show x ∈ support (B i).f from hx)
    rw [Bulb.controls] at hm
    exact (mem_closedBall.mp hm).trans_lt hi

lemma one_point (hs : Z.Smooth) {w : Future L timeAxis} (B : Bumps w) (h : concentrates B) :
    Tendsto (fun i => Sample.limit Z (oneProbe (lens B i))) atTop (𝓝 (Z.expect w.val)) :=
  Peaks.tendsto hs w.property.1 (peaksOf B h)

lemma product_limit {w : Future L timeAxis} (B : Bumps w) (h : concentrates B)
    {F : Points w.val.length × Points w.val.length → ℂ}
    (hc : ContinuousAt F (positions w.val,positions w.val))
    (hi : ∀ i, Integrable (fun z => ((B i).r z.1 * (B i).r z.2) • F z) volume) :
    Tendsto (fun i => ∫ z, ((B i).r z.1 * (B i).r z.2) • F z) atTop
      (𝓝 (F (positions w.val,positions w.val))) := by
  let X := Points w.val.length × Points w.val.length
  let x : X := (positions w.val,positions w.val)
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  obtain ⟨r, hr, hδ⟩ := Metric.continuousAt_iff.mp hc (ε/2) (by linarith)
  filter_upwards [h.eventually (gt_mem_nhds hr)] with i he
  let k (z : X) := (B i).r z.1 * (B i).r z.2
  have int : Integrable k volume :=
    (B i).bump.integrable_normed.mul_prod (B i).bump.integrable_normed
  have unit : ∫ z, k z = 1 := by
    calc
      _ = (∫ y, (B i).r y) * (∫ y, (B i).r y) := integral_prod_mul ..
      _ = _ := by simp only [Bulb.r,(B i).bump.integral_normed,mul_one]
  rw [dist_eq_norm]
  calc
    _ = ‖∫ z, (k z • F z - k z • F x)‖ := by
      rw [integral_sub (hi i) (int.smul_const _), integral_smul_const, unit,one_smul]
    _ ≤ ∫ z, ‖k z • F z - k z • F x‖ := norm_integral_le_integral_norm _
    _ ≤ ∫ z, k z * (ε/2) := by
      apply integral_mono ((hi i).sub (int.smul_const (F x))).norm (int.mul_const _)
      intro z
      have hk : 0 ≤ k z := mul_nonneg ((B i).bump.nonneg_normed _) ((B i).bump.nonneg_normed _)
      change ‖k z • F z - k z • F x‖ ≤ k z * (ε/2)
      rw [← smul_sub, norm_smul, Real.norm_eq_abs, abs_of_nonneg hk]
      by_cases hz : k z = 0
      · simp [hz]
      have ht (y) (hy : (B i).r y ≠ 0) : dist y (positions w.val) < r :=
        lt_trans (mem_ball.mp ((B i).bump.support_normed_eq (μ:=volume) ▸ hy)) he
      have hh := mul_ne_zero_iff.mp hz
      have hz' : dist z x < r := by
        rw [Prod.dist_eq]
        exact max_lt (ht _ hh.1) (ht _ hh.2)
      exact mul_le_mul_of_nonneg_left (by rw [← dist_eq_norm]; exact (hδ hz').le) hk
    _ < ε := by rw [integral_mul_const,unit,one_mul]; linarith


lemma two_point (sym : Z.Symmetric) (hs : Z.Smooth) {w : Future L timeAxis}
    (B : Bumps w) (h : concentrates B) (n : ℕ) :
    Tendsto (fun i => Sample.limit Z (twoProbes (lens B i) (pushTime (lens B i) n))) atTop
      (𝓝 (Z.expect (joined w n))) := by
  let d := offset4 w.val.length n
  let X := Points w.val.length × Points w.val.length
  let x := positions w.val
  let E : X := (0,d)
  let a := timeAxis
  let v := tokens w.val
  let t := tied v v a
  let q (z : X) := closedUp a z.1 (z.2 + d)
  let F (z : X) := Z.read (q z) t
  have hx : single x timeAxis := ⟨w.property.1,fun i => w.property.2 _ (List.get_mem ..)⟩
  have hm : q (x,x) ∈ conf _ := spans hx (single_shift n hx)
  have hc : Continuous q := by
    change Continuous (fun z : X => (pairIso a).symm (z.1,z.2+d))
    exact (pairIso a).symm.continuous.comp (continuous_fst.prodMk (continuous_snd.add continuous_const))
  have hF : ContinuousAt F (x,x) :=
    (((Z.smooth_read hs t).continuousOn _ hm).continuousAt
       ((conf_open _).mem_nhds hm)).comp hc.continuousAt
  have hv : F (x,x) = Z.expect (joined w n) := by
    change Z.read (closedUp timeAxis x (x + offset4 w.val.length n)) (tied v v timeAxis) = _
    rw [← displacement Z sym v v hx (single_shift n hx), carry_realize]
    simp [Table.gram,joined,travel,v,x]
  let P i := Z.smeared a (lens B i) (pushTime (lens B i) n)
  have he (i) (z : X) :
      P i (z+E) = ((B i).r z.1 * (B i).r z.2) • F z := by
    change Z.smeared a (lens B i) (pushTime (lens B i) n) ((z.1+(0 : Points w.val.length),z.2+d) : X) = _
    rw [add_zero]
    let V := pushTime (lens B i) n
    refine (corresponding Z sym (lens B i) V z.1 (show Points w.val.length from z.2+d)).symm.trans ?_
    have hg : withOther (lens B i) V (q z) =
        star ((lens B i).f z.1) * V.f (show Points w.val.length from z.2+d) := by
      change star ((lens B i).f ((pairIso a (n:=w.val.length) (m:=w.val.length)) (q z)).1) * V.f ((pairIso a (n:=w.val.length) (m:=w.val.length)) (q z)).2 = _
      unfold q closedUp
      rw [ContinuousLinearEquiv.apply_symm_apply]
    change withOther (lens B i) V (q z) * F z = _
    rw [hg]
    change star (↑((B i).r z.1) : ℂ) * ↑((B i).r (z.2+d+ -d)) * F z = _
    simp [Complex.real_smul]
  have mp : MeasurePreserving (fun z : X => z+E) volume volume :=
    (measurePreserving_add_right volume (0 : Points w.val.length)).prod (measurePreserving_add_right volume d)
  have hi i : Integrable (fun z : X => ((B i).r z.1 * (B i).r z.2) • F z) volume := by
    simp_rw [← he]
    exact mp.integrable_comp_of_integrable
      (pairedIntegrable Z sym hs (lens B i) (pushTime (lens B i) n))
  rw [← hv]
  refine (product_limit B h hF hi).congr ?_
  intro i
  simp_rw [← he]
  exact (mp.integral_comp (Homeomorph.addRight E).measurableEmbedding (P i)).trans
    (at_integral Z sym hs (lens B i) (pushTime (lens B i) n)).symm

#print axioms one_point
#print axioms two_point
end YM.OSGap
