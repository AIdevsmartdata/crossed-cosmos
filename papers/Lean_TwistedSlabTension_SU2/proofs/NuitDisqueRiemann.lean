import Mathlib

/-!
Riemann sums with arbitrary fixed sampling fraction in each interval.
The estimates are uniform for every slice of a continuous function on
a compact square.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Grid
open Filter Set MeasureTheory
open scoped Topology
set_option maxHeartbeats 650000

def point (n : ℕ) (u t : ℝ) (i : ℕ) := u + (i+t)/n
def mean (n : ℕ) (u t : ℝ) (f : ℝ → ℝ) :=
  (n:ℝ)⁻¹ * ∑ i ∈ Finset.range n, f (point n u t i)

variable {n : ℕ} {u t ε : ℝ}

lemma band (hn : 0 < n) (ht : t ∈ Icc (0:ℝ) 1) (u : ℝ) {i : ℕ} (hi : i < n) :
    point n u t i ∈ Icc (point n u 0 i) (point n u 0 (i+1)) ∧
    Icc (point n u 0 i) (point n u 0 (i+1)) ⊆ Icc u (u+1) := by
  have hp : (0:ℝ) < n := by exact_mod_cast hn
  have h₁ : (i:ℝ)+1 ≤ n := by exact_mod_cast hi
  simp only [point,Nat.cast_add,Nat.cast_one,add_zero]
  constructor
  · exact ⟨add_le_add le_rfl (div_le_div_of_nonneg_right (by linarith only [ht.1]) hp.le),
       add_le_add le_rfl (div_le_div_of_nonneg_right (by linarith only [ht.2]) hp.le)⟩
  · exact Icc_subset_Icc (le_add_of_nonneg_right (by positivity))
      (add_le_add le_rfl (div_le_one_of_le₀ h₁ hp.le))

lemma upper (hn : 0 < n) (ht : t ∈ Icc (0:ℝ) 1) {f : ℝ → ℝ} (hf : Continuous f)
    (modulus : ∀ x ∈ Icc u (u+1), ∀ y ∈ Icc u (u+1),
      dist x y ≤ (n:ℝ)⁻¹ → f x ≤ f y + ε) :
    mean n u t f ≤ (∫ x in u..u+1, f x) + ε := by
  have hp : (0:ℝ) < n := by exact_mod_cast hn
  let a := point n u 0
  have ha (i : ℕ) : a (i+1) - a i = (n:ℝ)⁻¹ := by
    unfold a point
    push_cast
    ring
  have hstep (i : ℕ) (hi : i ∈ Finset.range n) :
      (n:ℝ)⁻¹ * f (point n u t i) ≤ ∫ x in a i..a (i+1), f x + ε := by
    obtain ⟨h₁,h₂⟩ := band hn ht u (Finset.mem_range.mp hi)
    have h₃ : a i ≤ a (i+1) := h₁.1.trans h₁.2
    rw [← ha, ← smul_eq_mul,← intervalIntegral.integral_const]
    refine intervalIntegral.integral_mono_on h₃ intervalIntegrable_const
      ((hf.add continuous_const).intervalIntegrable _ _) ?_
    intro x hx
    apply modulus _ (h₂ h₁) _ (h₂ hx)
    rw [Real.dist_eq]
    change a i ≤ point n u t i ∧ point n u t i ≤ a (i+1) at h₁
    exact abs_le.mpr ⟨by linarith only [h₁.1,hx.2,ha i],by linarith only [h₁.2,hx.1,ha i]⟩
  unfold mean
  rw [Finset.mul_sum]
  apply (Finset.sum_le_sum hstep).trans_eq
  have h₀ : a 0 = u := by simp [a,point]
  have h₁ : a n = u+1 := by simp [a,point,hp.ne']
  rw [intervalIntegral.sum_integral_adjacent_intervals (f := fun x => f x + ε) (a := a) (n := n)
    (fun _ _ => (hf.add continuous_const).intervalIntegrable _ _),h₀,h₁,
    intervalIntegral.integral_add (hf.intervalIntegrable _ _) intervalIntegrable_const]
  simp

def mean2 (n : ℕ) (u t : ℝ) (f : ℝ × ℝ → ℝ) :=
  mean n u t fun x => mean n u t fun y => f (x,y)

lemma upper2 (u : ℝ) (ht : t ∈ Icc (0:ℝ) 1) {f : ℝ × ℝ → ℝ} (hf : Continuous f)
    (hε : 0 < ε) : ∀ᶠ n : ℕ in atTop,
    mean2 n u t f ≤ (∫ x in u..u+1, ∫ y in u..u+1, f (x,y)) + 2*ε := by
  let I := Icc u (u+1)
  have hc : IsCompact (I ×ˢ I) := isCompact_Icc.prod isCompact_Icc
  obtain ⟨δ,hδ,hm⟩ := Metric.uniformContinuousOn_iff.mp
    (hc.uniformContinuousOn_of_continuous hf.continuousOn) ε hε
  have hlim : Tendsto (fun n : ℕ => (n:ℝ)⁻¹) atTop (𝓝 0) :=
    tendsto_natCast_atTop_atTop.inv_tendsto_atTop
  filter_upwards [eventually_gt_atTop 0,hlim.eventually (gt_mem_nhds hδ)] with n hn hn'
  let F (x : ℝ) := ∫ y in u..u+1, f (x,y)
  have hF : Continuous F := by
    unfold F
    apply intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    exact hf
  have hi (x : ℝ) (hx : x ∈ I) :
      mean n u t (fun y => f (x,y)) ≤ F x + ε := by
    apply upper hn ht (hf.comp (f := fun y => (x,y)) (continuous_const.prodMk continuous_id))
    intro y hy z hz h
    have hh := hm (x,y) (show (x,y) ∈ I ×ˢ I from ⟨hx,hy⟩)
      (x,z) (show (x,z) ∈ I ×ˢ I from ⟨hx,hz⟩)
      (by simpa [Prod.dist_eq] using h.trans_lt hn')
    rw [Real.dist_eq] at hh
    simp only [Function.comp_apply]
    linarith only [(abs_lt.mp hh).2]
  have ho : mean n u t F ≤ (∫ x in u..u+1, F x) + ε := by
    apply upper hn ht hF
    intro x hx z hz h
    have hb (x : ℝ) : Continuous (fun y => f (x,y)) :=
      hf.comp (f := fun y => (x,y)) (continuous_const.prodMk continuous_id)
    have hh : F x ≤ ∫ y in u..u+1, f (z,y) + ε := by
      refine intervalIntegral.integral_mono_on (by linarith)
        ((hb x).intervalIntegrable _ _) (((hb z).add continuous_const).intervalIntegrable _ _) ?_
      intro y hy
      have hh := hm (x,y) (show (x,y) ∈ I ×ˢ I from ⟨hx,hy⟩)
        (z,y) (show (z,y) ∈ I ×ˢ I from ⟨hz,hy⟩)
        (by simpa [Prod.dist_eq] using h.trans_lt hn')
      rw [Real.dist_eq] at hh
      linarith only [(abs_lt.mp hh).2]
    rw [intervalIntegral.integral_add ((hb z).intervalIntegrable _ _) intervalIntegrable_const] at hh
    simpa [F] using hh
  have hmain : mean2 n u t f ≤ mean n u t F + ε := by
    unfold mean2 mean
    apply (mul_le_mul_of_nonneg_left (Finset.sum_le_sum (s := Finset.range n)
      (fun i h => hi (point n u t i) (by
        obtain ⟨hy,hI⟩ := band hn ht u (Finset.mem_range.mp h)
        exact hI hy))) (by positivity : 0 ≤ (n:ℝ)⁻¹)).trans_eq
    have hp : (n:ℝ) ≠ 0 := by positivity
    simp [Finset.sum_add_distrib,mul_add,hp]
  exact hmain.trans ((add_le_add ho le_rfl).trans_eq (by unfold F; ring))

#print axioms upper2
end Disk.Grid
