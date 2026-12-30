import NuitAireDRotation

set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open PlanLean2 YM.Copies
set_option maxHeartbeats 550000

theorem rot_prod {n : ℕ} (u v : Fin n → S.El) :
    (List.ofFn fun i => rot (u i) (v i)).prod =
      rot (List.ofFn u).prod (List.ofFn v).prod := by
  induction n with
  | zero => simp [rot_one]
  | succ n ih =>
    rw [List.ofFn_succ,List.ofFn_succ,List.ofFn_succ]
    simp only [List.prod_cons]
    rw [ih (fun i => u i.succ) (fun i => v i.succ),rot_mul]

#print axioms rot_prod
end Area.Wilson
