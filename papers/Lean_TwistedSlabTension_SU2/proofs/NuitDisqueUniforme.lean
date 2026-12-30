import NuitDisqueMajoration

/-!
Cover each compact chart twice, first for the size of the estimates,
then for oscillation on balls. The common constant K is independent
of η, the radius of the balls need not be.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Model
open Filter Set
open scoped Topology
set_option maxHeartbeats 160000

structure Uniform (M : Model Space) (c : Space → ℝ) (K η : ℝ)
    (x y : Space) (d : ℝ) : Prop where
  bound : M.Bounds c K y d
  oscillation : ∀ p : Orient, ‖(M.cell y d p).lead - (M.cell x d p).lead‖ ≤ η

variable {M : Model Space} {c : Space → ℝ} {K η d : ℝ} {x y : Space}

lemma Uniform.mono {K' : ℝ} (h : M.Uniform c K η x y d)
    (hp : 0 ≤ d) (hk : K ≤ K') (he : 0 ≤ K) : M.Uniform c K' η x y d :=
  ⟨h.bound.mono hp hk he,h.oscillation⟩

lemma Regular.oscillation (h : M.Regular c x) (hη : 0 < η) :
    ∃ Z : Orient → Q, ∀ᶠ u in zoom x,
      ∀ p, ‖(M.cell u.1 u.2 p).lead - Z p‖ < η/2 := by
  obtain ⟨r,q,hj,_⟩ := h.jets
  refine ⟨fun p => (value (M.f x) r q p).im,eventually_all.mpr fun p => ?_⟩
  have hh := (limits hj p).lead₀.eventually (Metric.ball_mem_nhds _ (half_pos hη))
  simpa only [Metric.mem_ball,dist_eq_norm] using! hh

theorem compact {s : Set Space} (hs : IsCompact s) (h : ∀ x ∈ s, M.Regular c x) :
    ∃ K : ℝ, 1 ≤ K ∧ ∀ η : ℝ, 0 < η → ∃ δ : ℝ, 0 < δ ∧
      ∀ x ∈ s, ∀ y, dist y x < δ → ∀ d : ℝ, 0 < d → d < δ → M.Uniform c K η x y d := by
  obtain ⟨δ,w,hδ,hb⟩ := cover hs
    (fun K y d => 1 ≤ K ∧ M.Bounds c K y d) (fun x hx => by
      obtain ⟨K,hK,he⟩ := (h x hx).bound
      exact ⟨K,he.mono fun _ ha => ⟨hK,ha⟩⟩)
  obtain ⟨K,hK⟩ := w.finite_toSet.bddAbove
  refine ⟨max 1 K,le_max_left _ _,?_⟩
  intro η hη
  obtain ⟨ε,t,hε,hu⟩ := cover hs
    (fun (Z : Orient → Q) y d => ∀ p, ‖(M.cell y d p).lead - Z p‖ < η/2)
    (fun x hx => (h x hx).oscillation hη)
  refine ⟨min δ ε,lt_min hδ hε,?_⟩
  intro x hx y hy d hd hd'
  obtain ⟨k,hk,hg⟩ := hb x hx
  obtain ⟨ha,hc⟩ := hg y (lt_min_iff.mp hy).1 d hd (lt_min_iff.mp hd').1
  refine ⟨hc.mono hd.le ((hK hk).trans (le_max_right _ _)) (zero_le_one.trans ha),?_⟩
  intro p
  obtain ⟨Z,_,hz⟩ := hu x hx
  have h₁ := hz x (by simpa only [dist_self] using hε) d hd (lt_min_iff.mp hd').2 p
  have h₂ := hz y (lt_min_iff.mp hy).2 d hd (lt_min_iff.mp hd').2 p
  apply (norm_sub_le_norm_sub_add_norm_sub _ (Z p) _).trans
  rw [norm_sub_rev (Z p)]
  linarith only [h₁,h₂]

#print axioms compact
end Disk.Quat.Model
