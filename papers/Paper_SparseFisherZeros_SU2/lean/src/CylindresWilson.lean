import Assemblage
import BoiteLarge
import WilsonG

/-! The two-band criterion for the Wilson integrals. The index n counts
pairs of links. The physical section at entry has side 2n. We prove
Wide at parameter 8n (section side 16n) and invoke wide_gap from A. -/
noncomputable section
namespace YM.TroisCylindres
open Filter OneSmallBox D4 D4.ChaineHaar D4.ChaineHaar.Haar
set_option autoImplicit false
set_option maxHeartbeats 650000

theorem wilson_pos (t : ℝ) : BoxPositive (Grand.boite t) := by
  intro a b c d ha hb hc hd
  rw [Grand.boite_of_pos t (by omega : 0 < a) (by omega : 0 < b)
    (by omega : 0 < c) (by omega : 0 < d)]
  exact ZHaar_pos _ _ _ _ _

theorem wilson_cont : continuousBoxes Grand.boite := by
  intro a b c d ha hb hc hd
  have hcst : Continuous (fun t => Bridge.cst t (2*b) (2*c) (2*d) (2*a)) := by
    unfold Bridge.cst
    fun_prop
  have eq : (fun t => Grand.boite t a b c d) = (fun t =>
      Z t (2*b) (2*c) (2*d) (2*a) / Bridge.cst t (2*b) (2*c) (2*d) (2*a)) := by
    funext t
    rw [Grand.boite_of_pos t (by omega : 0 < a) (by omega : 0 < b)
        (by omega : 0 < c) (by omega : 0 < d), Bridge.Z_eq]
    exact (mul_div_cancel_left₀ _ (Bridge.cst_pos _ _ _ _ _).ne').symm
  have hc' : Continuous (fun t => Grand.boite t a b c d) := by
    rw [eq]
    exact (continuous_Z _ _ _ _).div hcst fun t => (Bridge.cst_pos _ _ _ _ _).ne'
  exact hc'.log fun t => (wilson_pos t _ _ _ _ ha hb hc hd).ne'

/-- The two entry bounds, the sequence and the two slopes are the
physical hypotheses. The test only implies a fixed-lattice conclusion. -/
theorem wilson_gap_of_two_slopes {n : ℕ → ℕ} {B : ℕ → ℝ} {β₀ β C : ℝ}
    (hβ₀ : 0 < β₀) (hβ : β₀ ≤ β)
    (hC : Real.log 1.01402 ≤ C) (hB : Tendsto B atTop atTop)
    (hn : ∀ᶠ j in atTop, 2 ≤ n j)
    (he : ∀ᶠ j in atTop, twoU (Grand.boite (B j)) (n j) ≤ 58 * C ∧
      delta (Grand.boite (B j)) (n j) ≤ 41 * C / 2)
    (S1 : BandSlope (fun j b => twoU (Grand.boite b) (n j)) B β₀
      (Real.log (11 / 10)) (58 * C))
    (S2 : BandSlope (fun j b => delta (Grand.boite b) (n j)) B β₀
      0.0000001 (41 * C / 2)) :
    ∀ᶠ j in atTop, Wide β (8*n j) ∧ GapConclusion β (8*n j) := by
  have hs := descent_rectangles Grand.boites wilson_pos wilson_cont hβ₀ hβ hC hB hn he S1 S2
  filter_upwards [hn,hs] with j hj hq
  have hwide : Wide β (8*n j) := by
    apply (Bridge.wide_iff β (by omega : 2 ∣ 8*n j)).mpr
    rw [show 3*(8*n j)/2 = 2*(6*n j) by omega]
    rw [Grand.boite_of_pos β (by omega : 0 < 6*n j) (by omega : 0 < 8*n j)
          (by omega : 0 < 8*n j) (by omega : 0 < 8*n j),
        Grand.boite_of_pos β (by omega : 0 < 8*n j) (by omega : 0 < 8*n j)
          (by omega : 0 < 8*n j) (by omega : 0 < 8*n j)] at hq
    exact hq
  exact ⟨hwide, wide_gap β (by omega) (by omega) hwide⟩

#print axioms wilson_gap_of_two_slopes
end YM.TroisCylindres

