/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2BornesPort
import B2Matrice

noncomputable section
namespace YM.OSGap.Quad

theorem bornes {D L t w : ℕ} {m : ℝ} (hD : 0 < D) (hL : 0 < L) (hm : 0 ≤ m)
    (hw : 4*w+2*(t*D) ≤ L*D) :
    Bornes (L*D) w (t*D) (Real.exp (-m*t)) (Real.exp (-m*L)) := by
  refine bornes_of_diagonal ?_ ?_ hD hL hm hw
  · intro n T h M
    exact B2Matrix.Z_eq_sum h M
  · intro n T X M w s q ε hT i0
    exact B2Matrix.bound (X:=X) hT i0

#print axioms bornes
end YM.OSGap.Quad
