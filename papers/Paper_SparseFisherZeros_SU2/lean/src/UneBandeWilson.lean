import CylindresWilson
import UneBande

/-! A sufficient condition involving only three finite partition functions.
The slope on a fixed band and a sequence of bounded entries are assumptions.
No condition on derivatives of vacuum eigenvalues is used. -/
namespace YM.TroisCylindres
open Filter OneSmallBox
set_option autoImplicit false

theorem wilson_gap_of_one_slope {n : ℕ → ℕ} {B : ℕ → ℝ} {β₀ β H : ℝ}
    (hβ₀ : 0 < β₀) (hβ : β₀ ≤ β)
    (hH : 0.00005 ≤ H) (hB : Tendsto B atTop atTop)
    (hn : ∀ᶠ j in atTop, 2 ≤ n j)
    (he : ∀ᶠ j in atTop, twoU (Grand.boite (B j)) (n j) ≤ H)
    (hs : BandSlope (fun j b => twoU (Grand.boite b) (n j)) B β₀ 0.00005 H) :
    ∀ᶠ j in atTop, Wide β (8*n j) ∧ GapConclusion β (8*n j) := by
  have hh := one_band_rectangles (P := Grand.boite) Grand.boites wilson_pos
    wilson_cont hβ₀ hβ hH hB hn he hs
  filter_upwards [hn,hh] with j hj hq
  have hw : Wide β (8*n j) := by
    apply (Bridge.wide_iff β (by omega : 2 ∣ 8*n j)).mpr
    rw [show 3*(8*n j)/2 = 2*(6*n j) by omega]
    rw [Grand.boite_of_pos β (by omega : 0 < 6*n j) (by omega : 0 < 8*n j)
          (by omega : 0 < 8*n j) (by omega : 0 < 8*n j),
        Grand.boite_of_pos β (by omega : 0 < 8*n j) (by omega : 0 < 8*n j)
          (by omega : 0 < 8*n j) (by omega : 0 < 8*n j)] at hq
    exact hq
  exact ⟨hw, wide_gap β (by omega) (by omega) hw⟩

#print axioms wilson_gap_of_one_slope
end YM.TroisCylindres

