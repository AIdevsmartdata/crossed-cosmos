import WeakSpatialGap.LinearGap

/-!
# The final theorems, restated in full, and their axioms
-/

open UniformGapTorus

/-- Three space-time dimensions, the transfer operator of the lattice (links in the time direction
integrated), explicit constants. The coupling `b` inside the slices is small. The lattice spacing is
fixed. This is not the Clay problem. -/
theorem su2_three_dimensions (β b : ℝ) (hβ : 0 ≤ β) (hb : |b| ≤ 1 / (21600 * max 1 β))
    (L₁ L₂ : ℕ) (h₁ : 1 ≤ L₁) (h₂ : 1 ≤ L₂) :
    Gap (wilsonKernel β b L₁ L₂) (Real.log 2 / (60 * max 1 β)) :=
  (linearGap β hβ b hb L₁ L₂ h₁ h₂).2

/-- Four space-time dimensions, the transfer operator of the lattice, explicit constants. The same
warnings hold. -/
theorem su2_four_dimensions (β b : ℝ) (hβ : 0 ≤ β) (hb : |b| ≤ 1 / (43200 * max 1 β))
    (L : Fin 3 → ℕ) (hL : ∀ i, 1 ≤ L i) :
    UniformGapDim.Gap (UniformGapDim.wilsonKernel β b L) (Real.log 2 / (72 * max 1 β)) := by
  have e : (1440 : ℝ) * (2 * ((3 : ℕ) : ℝ) - 1) * (((3 : ℕ) : ℝ) + 3) * max 1 β =
      43200 * max 1 β := by push_cast; ring
  have e' : (12 : ℝ) * (((3 : ℕ) : ℝ) + 3) * max 1 β = 72 * max 1 β := by push_cast; ring
  have h := UniformGapDim.linearGapDim 3 (by norm_num) β hβ b (by rw [e]; exact hb) L hL
  rw [e'] at h
  exact h.2

#print axioms su2_three_dimensions
#print axioms su2_four_dimensions
#print axioms UniformGapTorus.linearGap
#print axioms UniformGapDim.linearGapDim
#print axioms UniformGapTorus.uniformGap
#print axioms UniformGapTorus.uniformGapWilson
