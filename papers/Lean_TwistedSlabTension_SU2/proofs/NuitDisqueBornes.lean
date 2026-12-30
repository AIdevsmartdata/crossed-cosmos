import NuitDisqueQuartiers

/-!
Select a single mesh threshold for all three charts.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter Set
open scoped Topology
set_option maxHeartbeats 850000

structure Scale (f : ℝ → ℝ) (a K η δ : ℝ) : Prop where
  plateau : Plateau f a
  positive : 0 < δ
  width : 8*δ ≤ a
  large : 1 ≤ K
  estimate : ∀ j, ∀ x ∈ region a j, ∀ y, dist y x < δ →
    ∀ d : ℝ, 0 < d → d < δ → (model f j).Uniform (exactCost f) K η x y d

theorem scales {f : ℝ → ℝ} (hf : Collar.SmoothDisk f) :
    ∃ a K : ℝ, 1 ≤ K ∧ ∀ η : ℝ, 0 < η → ∃ δ : ℝ, Scale f a K η δ := by
  obtain ⟨a,ha⟩ := plateau hf
  have hh (j : Patch) := Model.compact (region_compact a j)
    (fun x hx => region_regular hf ha hx)
  choose k hk h using hh
  obtain ⟨K,hK⟩ := (Set.finite_range k).bddAbove
  have he (j : Patch) : k j ≤ K := hK (Set.mem_range_self j)
  have hp := (hk none).trans (he none)
  refine ⟨a,K,hp,?_⟩
  intro η hη
  choose r hr ht using fun j => h j η hη
  let δ := min (a/8) (min (r none) (min (r (some false)) (r (some true))))
  have hd : 0 < δ :=
    lt_min (div_pos ha.positive (by norm_num)) (lt_min (hr _) (lt_min (hr _) (hr _)))
  have hb (j : Patch) : δ ≤ r j := by
    rcases j with _|(_|_) <;> unfold δ <;> simp
  refine ⟨δ,ha,hd,?_,hp,?_⟩
  · have hh : δ ≤ a/8 := min_le_left _ _
    linarith
  · intro j x hx y hy d h₁ h₂
    exact (ht j x hx y (hy.trans_le (hb j)) d h₁ (h₂.trans_le (hb j))).mono
      h₁.le (he j) (zero_le_one.trans (hk j))

#print axioms scales
end Disk.Quat
