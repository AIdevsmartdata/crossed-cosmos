import Mathlib

/-! Section 5 of DESCENTE_trois_cylindres. One fixed box and coupling.
The spectral identities and the spatial extension bound are inputs.
All decimal literals in the inequalities denote exact real numbers. -/

set_option autoImplicit false
namespace YM.TroisCylindres

/-- The non-vacuum weights need not have finite support. -/
theorem cube_mass {ι : Type*} {w : ι → ℝ} {a b : ℝ}
    (hw : ∀ i, 0 ≤ w i) (ha : HasSum w a)
    (hb : HasSum (fun i => w i ^ 3) b) : b ≤ a ^ 3 := by
  calc
    b ≤ a ^ 2 * a := by
      refine hasSum_le (fun i => ?_) hb (ha.mul_left (a ^ 2))
      have hi : w i ≤ a := by
        rw [← ha.tsum_eq]
        exact ha.summable.le_tsum i (fun j _ => hw j)
      rw [show 3 = 2 + 1 by rfl, pow_succ]
      exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (hw i) hi 2) (hw i)
    _ = a ^ 3 := by ring

/-- Equation (1) at a second ratio r can supply the bound on δ. -/
theorem delta_le_u {r u δ z ratio : ℝ} (hr : 0 < r)
    (hz : 1 ≤ z) (hq : 1 ≤ ratio)
    (he : r * u = r * δ + Real.log z + Real.log ratio / 8) : δ ≤ u := by
  apply le_of_mul_le_mul_left _ hr
  linarith only [he, Real.log_nonneg hz, Real.log_nonneg hq]

/-- Three successive bounds on the pressure loss relative to p₀(n).
The dᵢ are scaled by n⁴, and the time is 6n. -/
theorem extension_cost {δ d₁ d₂ d₃ L : ℝ}
    (h₁ : d₁ ≤ 7 / 4 * δ) (h₂ : d₂ ≤ 7 / 4 * d₁)
    (h₃ : d₃ ≤ 7 / 4 * d₂) (hL : L ≤ 6 * 8 ^ 3 * d₃) :
    L ≤ 16464 * δ := by
  linarith only [h₁, h₂, h₃, hL]

/-- A rational sixth-power majorant recovers the rounding in (6). -/
theorem log_small : Real.log 1.001 ≤ 0.0009996 := by
  have h := Real.log_le_log (by norm_num : (0 : ℝ) < 1.001)
    (by norm_num : (1.001 : ℝ) ≤ 1.0001666 ^ 6)
  rw [Real.log_pow] at h
  rw [show ((6 : ℕ) : ℝ) = 6 by norm_num] at h
  linarith only [h, Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 1.0001666)]

theorem log_threshold : (0.010584 : ℝ) < Real.log 1.01402 := by
  have h := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < (1.01402 : ℝ)⁻¹)
  rw [Real.log_inv] at h
  have hr : (1.01402 : ℝ)⁻¹ - 1 < -0.010584 := by norm_num
  linarith only [h, hr]

/-- w consists of all weights at 2n except the chosen top weight.
z₂ and z₆ refer to the n-section, y₆ and y₈ to the 8n-section.
ratio is z_{2n}(2n)/z_{2n}(4n), and u is u_{n,2}. -/
theorem seuil {ι : Type*} {w : ι → ℝ} {u δ ratio z₂ z₆ y₆ y₈ G : ℝ}
    (hw : ∀ i, 0 ≤ w i)
    (h₂ : HasSum w (z₂ - 1)) (h₆ : HasSum (fun i => w i ^ 3) (z₆ - 1))
    (hq : 1 ≤ ratio) (hδ : 0 ≤ δ)
    (he : 2 * u = 2 * δ + Real.log z₂ + Real.log ratio / 8)
    (hext : Real.log y₆ - Real.log z₆ ≤ 16464 * δ)
    (hy : 1 ≤ y₈) (hG : G = 4 * Real.log y₆ - 3 * Real.log y₈)
    (hu : 2 * u ≤ Real.log (11 / 10)) (hd : δ ≤ 0.0000001) :
    G ≤ 0.010584 ∧ 0.010584 < Real.log 1.01402 := by
  have h₂₀ : 0 ≤ z₂ - 1 := by
    rw [← h₂.tsum_eq]
    exact tsum_nonneg hw
  have h₆₀ : 0 ≤ z₆ - 1 := by
    rw [← h₆.tsum_eq]
    exact tsum_nonneg (fun i => pow_nonneg (hw i) 3)
  have hz : z₂ ≤ 11 / 10 := by
    apply (Real.log_le_log_iff (by linarith only [h₂₀] : 0 < z₂)
      (by norm_num : (0 : ℝ) < 11 / 10)).mp
    linarith only [he, hu, hδ, Real.log_nonneg hq]
  have hc := pow_le_pow_left₀ h₂₀ (by linarith only [hz] : z₂ - 1 ≤ 0.1) 3
  have hb : z₆ ≤ 1.001 := by linarith only [hc, cube_mass hw h₂ h₆]
  have hl := Real.log_le_log (by linarith only [h₆₀] : 0 < z₆) hb
  exact ⟨by linarith only [hl, log_small, hext, hd, hG, Real.log_nonneg hy], log_threshold⟩

/-- With A = Z(6n,(8n)³) and B = Z[8n], this is Wide at box parameter 4n. -/
theorem wide_of_log {A B : ℝ} (hA : 0 < A) (hB : 0 < B)
    (h : 4 * Real.log A - 3 * Real.log B ≤ 0.010584) :
    A ^ 4 ≤ 1.01402 * B ^ 3 := by
  apply (Real.log_le_log_iff (pow_pos hA 4) (by positivity : 0 < 1.01402 * B ^ 3)).mp
  rw [Real.log_mul (by norm_num) (pow_pos hB 3).ne', Real.log_pow, Real.log_pow]
  rw [show ((4 : ℕ) : ℝ) = 4 by norm_num, show ((3 : ℕ) : ℝ) = 3 by norm_num]
  linarith only [h, log_threshold]

#print axioms seuil
#print axioms wide_of_log
end YM.TroisCylindres
