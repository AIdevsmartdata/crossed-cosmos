import Bandes
import Corde
import Continu

/-! Conditional on two slopes and the corresponding entry bounds.
Here n counts pairs of links. No passage to the continuum is asserted. -/
noncomputable section
namespace YM.TroisCylindres
open Filter OneBox4
set_option autoImplicit false

theorem rectangles {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n : ℕ} (hn : 2 ≤ n) (hu : twoU P n ≤ Real.log (11/10))
    (hd : delta P n ≤ 0.0000001) :
    P (6*n) (8*n) (8*n) (8*n) ^ 4 ≤ 1.01402 * P (8*n) (8*n) (8*n) (8*n) ^ 3 := by
  apply short_to_wide h hp hn hu hd
  refine (etirement_8 h hn (hp _ _ _ _ hn hn hn hn)).trans ?_
  have hch := mul_le_mul_of_nonneg_left (corde_8 h hp hn)
    (by positivity : 0 ≤ (6:ℝ) * 8^3 * (n:ℝ)^4)
  unfold delta
  exact hch.trans_eq (by ring)

/-- Upper bounds at the stiff end are explicitly assumed, along a sequence
of sections. The two derivative inequalities are the remaining input. -/
theorem descent_rectangles {P : ℝ → Partition} (h : ∀ t, Boxes (P t))
    (hp : ∀ t, BoxPositive (P t)) (hc : continuousBoxes P)
    {n : ℕ → ℕ} {B : ℕ → ℝ} {β₀ β C : ℝ}
    (hβ₀ : 0 < β₀) (hβ : β₀ ≤ β)
    (hC : Real.log 1.01402 ≤ C) (hB : Tendsto B atTop atTop)
    (hn : ∀ᶠ j in atTop, 2 ≤ n j)
    (he : ∀ᶠ j in atTop, twoU (P (B j)) (n j) ≤ 58 * C ∧
      delta (P (B j)) (n j) ≤ 41 * C / 2)
    (S1 : BandSlope (fun j b => twoU (P b) (n j)) B β₀ (Real.log (11 / 10)) (58 * C))
    (S2 : BandSlope (fun j b => delta (P b) (n j)) B β₀ 0.0000001 (41 * C / 2)) :
    ∀ᶠ j in atTop, P β (6*n j) (8*n j) (8*n j) (8*n j) ^ 4 ≤
      1.01402 * P β (8*n j) (8*n j) (8*n j) (8*n j) ^ 3 := by
  have half (r : ℝ) : 2 * (r / 2) = r := by ring
  have hh := bandes (n:=n) (u:=fun k t => twoU (P t) k / 2)
    (δ:=fun k t => delta (P t) k) hβ₀ hβ hC hB
    (hn.mono fun _ hk => ⟨twoU_continuous hc hk, delta_continuous h hp hc hk⟩)
    (by simpa only [half] using he)
    (by simpa only [half] using S1) S2
  filter_upwards [hn,hh] with j hj ht
  exact rectangles (h β) (hp β) hj (by linarith only [ht.1]) ht.2

#print axioms rectangles
#print axioms descent_rectangles
end YM.TroisCylindres

