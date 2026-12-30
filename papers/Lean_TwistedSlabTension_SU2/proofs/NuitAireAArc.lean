import NuitAireAPas

/-! A proper transverse arc avoids the twisted link. A full winding
contains it exactly once, at its final step. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 850000
set_option maxRecDepth 4096

variable {N M u : ℕ} [NeZero M]

omit [NeZero M] in
lemma point_zero (a : Short N) (i : ℕ) :
    point (M := M) a i 0 = ((i+1 : ℕ) : ZMod M) :=
  temps_site (N := layout N M) _ _

lemma arc_T (a : Short N) (hu : u < M) (X : Slice N M) :
    arc a u (T X) = arc a u X := by
  refine line_congr _ _ _ fun i hi => ?_
  have h : point (M := M) a i 0 ≠ 0 := by
    rw [point_zero]
    intro he
    change ((i+1 : ℕ) : ZMod M) = 0 at he
    have := congrArg ZMod.val he
    rw [ZMod.val_natCast_of_lt (by omega : i+1 < M),ZMod.val_zero] at this
    omega
  simp only [T,torsion,h,and_false,if_false,one_mul]

lemma arc_T_full (a : Short N) (X : Slice N M) :
    arc a M (T X) = negOne * arc a M X := by
  obtain ⟨m,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (NeZero.ne M)
  have he : T X (point a m,0) = negOne * X (point a m,0) := by
    have h : point (M := m+1) a m 0 = 0 := (point_zero a m).trans (ZMod.natCast_self _)
    simp only [T,torsion,h,show twist 0 = true from rfl,and_self,if_true]
  change arc a m (T X) * T X (point a m,0) =
    negOne * (arc a m X * X (point a m,0))
  rw [arc_T a (by omega : m < m+1),he,← mul_assoc,← negOne_comm,mul_assoc]

lemma pole_T (a : Short N) (X : Slice N M) : pole a (T X) = -pole a X := by
  rw [pole,pole,arc_T_full,half_neg]

end Area.Wilson
