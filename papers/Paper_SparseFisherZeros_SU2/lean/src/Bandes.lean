import Descente

/-! Simultaneous descent on the two bands in DESCENTE_trois_cylindres §5.
The entry and slope assumptions concern only the given sequence of boxes.
Here n j is the full side, u n β denotes u_{n,2}(β), and δ n β is the
scaled difference of the vacuum pressures. -/

set_option autoImplicit false
namespace YM.TroisCylindres
open Filter Set

/-- A common positive lower bound on b F'(b), up to the entry coupling.
The lower bound and the starting index can differ between the two bands. -/
def BandSlope (F : ℕ → ℝ → ℝ) (B : ℕ → ℝ) (base lo hi : ℝ) : Prop :=
  ∃ m : ℝ, 0 < m ∧ ∀ᶠ j in atTop,
    ∀ b ∈ Icc base (B j), F j b ∈ Icc lo hi →
      ∃ d : ℝ, HasDerivAt (F j) d b ∧ m ≤ b * d

/-- Logarithmic change of variable for Descent.descend. Only the interval
from the target to B j is used for testing the derivative. -/
theorem eventual_band {F : ℕ → ℝ → ℝ} {B : ℕ → ℝ} {base β lo hi : ℝ}
    (hβ : 0 < β) (hb : base ≤ β) (hband : lo ≤ hi)
    (hB : Tendsto B atTop atTop)
    (hc : ∀ᶠ j in atTop, Continuous (F j))
    (he : ∀ᶠ j in atTop, F j (B j) ≤ hi)
    (hs : BandSlope F B base lo hi) :
    ∀ᶠ j in atTop, F j β ≤ lo := by
  obtain ⟨m, hm, hs⟩ := hs
  let D := (hi - lo) / m + 1
  have hD : 0 < D := by
    have h := div_nonneg (sub_nonneg.mpr hband) hm.le
    dsimp [D]
    linarith
  filter_upwards [hc, he, hs, hB.eventually (eventually_ge_atTop (β * Real.exp D))]
    with j hj hentry hder hlarge
  have hpos : 0 < B j := (mul_pos hβ (Real.exp_pos D)).trans_le hlarge
  have htime : Real.log β + D ≤ Real.log (B j) := by
    rw [← Real.exp_le_exp, Real.exp_add, Real.exp_log hβ, Real.exp_log hpos]
    exact hlarge
  have hcost : hi - lo < m * (Real.log (B j) - Real.log β) := by
    rw [mul_comm, ← div_lt_iff₀ hm]
    dsimp [D] at htime
    linarith
  have hend : (F j ∘ Real.exp) (Real.log (B j)) ≤ hi := by
    simpa only [Function.comp_apply, Real.exp_log hpos] using hentry
  have htarget : (F j ∘ Real.exp) (Real.log β) ≤ lo := by
    apply Descent.descend (by linarith : Real.log β < Real.log (B j)) hband
      (hj.comp Real.continuous_exp) hend _ hcost
    intro x hx hxband
    have hleft : β ≤ Real.exp x := by
      simpa only [Real.exp_log hβ] using Real.exp_le_exp.mpr hx.1.le
    have hright : Real.exp x ≤ B j := by
      simpa only [Real.exp_log hpos] using Real.exp_le_exp.mpr hx.2
    obtain ⟨d, hd, hmin⟩ := hder (Real.exp x) ⟨hb.trans hleft, hright⟩ hxband
    exact ⟨d * Real.exp x, hd.comp x (Real.hasDerivAt_exp x),
      by rw [mul_comm]; exact hmin⟩
  simpa only [Function.comp_apply, Real.exp_log hβ] using htarget

/-- The two inequalities are obtained at the same indices, with no bound
on n (j+1) / n j. The entry bounds follow on paper from G ≤ C. -/
theorem bandes {n : ℕ → ℕ} {u δ : ℕ → ℝ → ℝ} {B : ℕ → ℝ}
    {β₀ β C : ℝ} (hβ₀ : 0 < β₀) (hβ : β₀ ≤ β)
    (hC : Real.log 1.01402 ≤ C) (hB : Tendsto B atTop atTop)
    (hc : ∀ᶠ j in atTop, Continuous (u (n j)) ∧ Continuous (δ (n j)))
    (he : ∀ᶠ j in atTop, 2 * u (n j) (B j) ≤ 58 * C ∧
      δ (n j) (B j) ≤ 41 * C / 2)
    (S1 : BandSlope (fun j b => 2 * u (n j) b) B β₀ (Real.log (11 / 10)) (58 * C))
    (S2 : BandSlope (fun j => δ (n j)) B β₀ 0.0000001 (41 * C / 2)) :
    ∀ᶠ j in atTop, 2 * u (n j) β ≤ Real.log (11 / 10) ∧ δ (n j) β ≤ 0.0000001 := by
  have hlow : (0.01 : ℝ) ≤ C := by
    have hi := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < (1.01402 : ℝ)⁻¹)
    rw [Real.log_inv] at hi
    have hn : (1.01402 : ℝ)⁻¹ - 1 < -0.01 := by norm_num
    linarith only [hn, hi, hC]
  have h₁ : Real.log (11 / 10) ≤ 58 * C := by
    have h := Real.log_le_sub_one_of_pos (by norm_num : (0 : ℝ) < 11 / 10)
    linarith only [h, hlow]
  have h₂ : (0.0000001 : ℝ) ≤ 41 * C / 2 := by linarith only [hlow]
  have hp := hβ₀.trans_le hβ
  have hc₁ : ∀ᶠ j in atTop, Continuous (fun b => 2 * u (n j) b) :=
    hc.mono fun _ h => continuous_const.mul h.1
  have hc₂ : ∀ᶠ j in atTop, Continuous (δ (n j)) := hc.mono fun _ h => h.2
  have hu := eventual_band (F := fun j b => 2 * u (n j) b) hp hβ h₁ hB hc₁
    (he.mono fun _ h => h.1) S1
  have hd := eventual_band (F := fun j => δ (n j)) hp hβ h₂ hB hc₂
    (he.mono fun _ h => h.2) S2
  exact hu.and hd

#print axioms bandes
end YM.TroisCylindres
