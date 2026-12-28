/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Grand.Trace
import OneBox4.NoTwist

/-!
# The partition function of SU(2) satisfies the hypotheses of `OneBox4`

`D4.ChaineHaar.Haar.ZHaar β a b c d` is the partition function of the Wilson action of SU(2) on the periodic box `a × b × c × d`; the time is the fourth side. In `OneBox4` the time is the first side
and the unit of length is two lattice steps. `boite β a b c d` is `ZHaar β (2b) (2c) (2d) (2a)`, and 0 if one side is 0. `boites` says that it is symmetric in its four sides and that it is a sum of powers
in the first one. No hypothesis on the sign of `β` is needed: only even times are used.
-/

noncomputable section

namespace Grand

open OneBox OneBox4 D4
open MeasureTheory D4.ChaineHaar D4.ChaineHaar.Haar

theorem eq_of_FHaar {β : ℝ} {a b c d a' b' c' d' : ℕ} (h : FHaar β a b c d = FHaar β a' b' c' d') : ZHaar β a b c d = ZHaar β a' b' c' d' :=
  Real.log_injOn_pos (ZHaar_pos β a b c d) (ZHaar_pos β a' b' c' d') h

theorem ZHaar_s12 (β : ℝ) (a b c d : ℕ) : ZHaar β a b c d = ZHaar β b a c d := eq_of_FHaar (FHaar_s12 β a b c d)

theorem ZHaar_s23 (β : ℝ) (a b c d : ℕ) : ZHaar β a b c d = ZHaar β a c b d := eq_of_FHaar (FHaar_s23 β a b c d)

theorem ZHaar_s34 (β : ℝ) (a b c d : ℕ) : ZHaar β a b c d = ZHaar β a b d c := eq_of_FHaar (FHaar_s34 β a b c d)

theorem ZHaar_s14 (β : ℝ) (a b c d : ℕ) : ZHaar β a b c d = ZHaar β d b c a := by
  rw [ZHaar_s12 β a b c d, ZHaar_s23 β b a c d, ZHaar_s34 β b c a d, ZHaar_s23 β b c d a, ZHaar_s12 β b d c a]

/-- For one section, the partition function at the even times is a sum of powers. -/
theorem ZHaar_isPowerSum (β : ℝ) (U V W : ℕ) : IsPowerSum fun a => ZHaar β U V W (2 * a) := by
  simp only [ZHaar_cyc β U V W]
  exact cyc_isPowerSum_even (μ := mesTranche U V W) (noyauT_continu β U V W) (noyauT_symm β U V W)

/-- The partition function in the conventions of `OneBox4`: the time is the first side, the unit is two lattice steps, and the value is 0 if one side is 0. -/
def boite (β : ℝ) (a b c d : ℕ) : ℝ := if a = 0 ∨ b = 0 ∨ c = 0 ∨ d = 0 then 0 else ZHaar β (2 * b) (2 * c) (2 * d) (2 * a)

theorem boite_of_pos (β : ℝ) {a b c d : ℕ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) : boite β a b c d = ZHaar β (2 * b) (2 * c) (2 * d) (2 * a) := by
  unfold boite
  rw [ite_eq_right (by omega)]

theorem boite_congr (β : ℝ) {a b c d a' b' c' d' : ℕ} (h0 : (a = 0 ∨ b = 0 ∨ c = 0 ∨ d = 0) ↔ (a' = 0 ∨ b' = 0 ∨ c' = 0 ∨ d' = 0))
    (h : ZHaar β (2 * b) (2 * c) (2 * d) (2 * a) = ZHaar β (2 * b') (2 * c') (2 * d') (2 * a')) : boite β a b c d = boite β a' b' c' d' := by
  unfold boite
  by_cases hz : a = 0 ∨ b = 0 ∨ c = 0 ∨ d = 0
  · rw [ite_eq_left hz, ite_eq_left (h0.1 hz)]
  · rw [ite_eq_right hz, ite_eq_right (fun h' => hz (h0.2 h')), h]

/-- **The partition function of SU(2) satisfies the hypotheses of `OneBox4/Larger.lean`**, for every real `β`. -/
theorem boites (β : ℝ) : Boxes (boite β) where
  symm01 a b c d := boite_congr β (by tauto) (ZHaar_s14 β _ _ _ _)
  symm12 a b c d := boite_congr β (by tauto) (ZHaar_s12 β _ _ _ _)
  symm23 a b c d := boite_congr β (by tauto) (ZHaar_s23 β _ _ _ _)
  power b c d := by
    by_cases h : b = 0 ∨ c = 0 ∨ d = 0
    · exact isPowerSum_zero.congr fun a _ => by unfold boite; rw [ite_eq_left (Or.inr h)]
    · exact (ZHaar_isPowerSum β (2 * b) (2 * c) (2 * d)).congr fun a ha => boite_of_pos β (by omega) (by omega) (by omega) (by omega)

end Grand
