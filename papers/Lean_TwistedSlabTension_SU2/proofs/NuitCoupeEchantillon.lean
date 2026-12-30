import NuitCoupeSommes
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut Disk.Collar
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {Q : Rep G n} {m : ℕ}
    {mask : Finset (Site n)} {X : Config G n} {f : ℝ → ℝ}

open Filter
open scoped Topology

def SmoothSample (m : ℕ) (mask : Finset (Site n)) (X : Config G n)
    (f : ℝ → ℝ) (K η : ℝ) : Prop :=
  ∀ s : Signed, chordCost mask X s ≤ 2 * Disk.Axis.polarEnergy f + 0.02 ∧
    uniformFaces mask X s (K / (n.val:ℝ)^2) ∧
    ∀ x ∈ mask, ∀ a : Slot, a.length ≤ m →
      ‖a.atSite (pull s 0 X) ((s⁻¹).act x) - sample X s x a.plaq‖ ≤ η / (n.val:ℝ)^2

lemma allowance_row (C : ℝ) :
    ∃ η : ℝ, 0 < η ∧ Fintype.card PlaqAxes * (C * η)^2 ≤ (0.00001:ℝ) := by
  let f (z : ℝ) := (Fintype.card PlaqAxes : ℝ) * (C * z)^2
  have hc : Continuous f := by unfold f; fun_prop
  have hs : ∀ᶠ z : ℝ in 𝓝[>] 0, f z < 0.00001 :=
    (hc.continuousWithinAt (x := 0)).eventually (gt_mem_nhds (by norm_num [f]))
  obtain ⟨z,hf,hz⟩ := (hs.and (eventually_mem_nhdsWithin)).exists
  exact ⟨z,hz,hf.le⟩

lemma chord_approx (G : Gauge) (K : ℝ) :
    ∀ᶠ N : ℝ in atTop, ∀ {n : Side}, (n.val:ℝ) = N →
    ∀ (mask : Finset (Site n)) (X : Config G n) (s : Signed),
    uniformFaces mask X s (K / N^2) →
    chordCost mask X s ≤ norm (observed mask X s) + 0.02 := by
  obtain ⟨κ,b,hκ,hb,hl⟩ := YM.Work.E05.curvature_lower G
  have hs : Tendsto (fun u : ℝ => K / u^2) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_pow_atTop (by decide : 2 ≠ 0))
  have hr : Tendsto (fun u : ℝ => Fintype.card PlaqAxes * κ * K^4 / u^4) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_pow_atTop (by decide : 4 ≠ 0))
  filter_upwards [eventually_gt_atTop (0:ℝ), hs.eventually (ge_mem_nhds hb),
    hr.eventually (ge_mem_nhds (by norm_num : (0:ℝ) < 0.02))] with N hn hs' hr'
  intro n he A X s h
  have hc := chord_residual hκ.le (fun v hv => (hl v (hv.trans hs')).1) h
  rw [he] at hc
  rw [add_comm, ← sub_le_iff_le_add]
  apply hc.trans
  refine le_trans (le_of_eq ?_) hr'
  field_simp

lemma close_of_sample {K η : ℝ} (h : Q.path.Bounds Q.clip σ C Λ)
    (hu : 0 < η) (hη : Fintype.card PlaqAxes * (C * η)^2 ≤ (0.00001:ℝ))
    (hK : K ≤ Real.exp (σ*m) * η)
    (hs : ∀ s, uniformFaces mask X s (K / (n.val:ℝ)^2) →
      chordCost mask X s ≤ norm (observed mask X s) + 0.02)
    (v : SmoothSample m mask X f K η) : Close Q m mask X f := by
  intro s
  obtain ⟨hv,hb,ht⟩ := v s
  refine ⟨observed mask X s, (observe_le ..).trans hv, hs s hb, ?_⟩
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have hr : K/(n.val:ℝ)^2 ≤ Real.exp (σ*m) * (η/(n.val:ℝ)^2) := by
    rw [← mul_div_assoc]
    exact div_le_div_of_nonneg_right hK (by positivity)
  have he := short_residual h hb (by positivity) hr ht
  apply he.trans
  refine le_trans (le_of_eq ?_) hη
  field_simp

#print axioms chord_approx
#print axioms close_of_sample
end Disk.Mode
