import NuitDisqueCoordonnees

/-!
Compactness makes local estimates uniform in both the base point and
the mesh size. The auxiliary index can be a local bound or a centre
for the oscillation of the curvature.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter Set
open scoped Topology
set_option maxHeartbeats 450000

def zoom (x : Space) := 𝓝[{p : Space × ℝ | 0 < p.2}] (x,0)

lemma zoom_fst (x : Space) : Tendsto Prod.fst (zoom x) (𝓝 x) :=
  continuousAt_fst.tendsto.mono_left nhdsWithin_le_nhds

lemma zoom_snd (x : Space) : Tendsto Prod.snd (zoom x) (𝓝 0) :=
  continuousAt_snd.tendsto.mono_left nhdsWithin_le_nhds

lemma zoom_pos (x : Space) : ∀ᶠ p in zoom x, 0 < p.2 := self_mem_nhdsWithin

lemma cover {s : Set Space} (hs : IsCompact s) {ι : Type*} (P : ι → Space → ℝ → Prop)
    (h : ∀ x ∈ s, ∃ i, ∀ᶠ p in zoom x, P i p.1 p.2) :
    ∃ (δ : ℝ) (t : Finset ι), 0 < δ ∧ ∀ x ∈ s, ∃ i ∈ t, ∀ y, dist y x < δ →
      ∀ d : ℝ, 0 < d → d < δ → P i y d := by
  classical
  refine hs.induction_on ?_ ?_ ?_ ?_
  · exact ⟨1,∅,one_pos,by simp⟩
  · intro s t hst ht
    obtain ⟨δ,w,hδ,hh⟩ := ht
    exact ⟨δ,w,hδ,fun x hx => hh x (hst hx)⟩
  · intro s t h₁ h₂
    obtain ⟨δ,w,hδ,hh⟩ := h₁
    obtain ⟨ε,v,hε,hg⟩ := h₂
    refine ⟨min δ ε,w ∪ v,lt_min hδ hε,?_⟩
    rintro x (hx|hx)
    · obtain ⟨i,hi,hu⟩ := hh x hx
      exact ⟨i,Finset.mem_union_left _ hi,
        fun y hy d hd hd' => hu y (lt_min_iff.mp hy).1 d hd (lt_min_iff.mp hd').1⟩
    · obtain ⟨i,hi,hu⟩ := hg x hx
      exact ⟨i,Finset.mem_union_right _ hi,
        fun y hy d hd hd' => hu y (lt_min_iff.mp hy).2 d hd (lt_min_iff.mp hd').2⟩
  · intro x hx
    obtain ⟨i,hi⟩ := h x hx
    obtain ⟨δ,hδ,hh⟩ := Metric.mem_nhdsWithin_iff.mp hi
    have hp := half_pos hδ
    refine ⟨Metric.ball x (δ/2),mem_nhdsWithin_of_mem_nhds (Metric.ball_mem_nhds x hp),
      δ/2,{i},hp,?_⟩
    intro z hz
    refine ⟨i,Finset.mem_singleton_self _,?_⟩
    intro y hy d hd hd'
    apply hh (a := (y,d))
    refine ⟨?_,hd⟩
    rw [Metric.mem_ball,Prod.dist_eq]
    change max (dist y x) (dist d (0:ℝ)) < δ
    rw [dist_zero_right,Real.norm_of_nonneg hd.le]
    rw [Metric.mem_ball] at hz
    exact max_lt ((dist_triangle _ z _).trans_lt (by linarith)) (by linarith)

#print axioms cover
end Disk.Quat
