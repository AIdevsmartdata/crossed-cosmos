import NuitAireAPas

/-! Continuity, reflection and parity of a single temporal step. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 960000

variable {N M : ℕ}

lemma continuous_T : Continuous (T (N := N) (M := M)) :=
  torsion_continue _ _

lemma TT (X : Slice N M) : T (T X) = X :=
  torsion_involutive negOne_sq twist X

lemma continuous_arc (a : Short N) (u : ℕ) :
    Continuous (arc (M := M) a u) :=
  line_cont (fun (X : Slice N M) i => X (point a i, 0)) u fun _ => continuous_apply _

lemma continuous_pole (a : Short N) : Continuous (pole (M := M) a) :=
  half_cont.comp (continuous_arc a M)

variable [NeZero N] [NeZero M]

lemma T_measure : MeasurePreserving T (μ N M) (μ N M) :=
  torsion_mesure _ _

lemma step_T (β : ℝ) (X : Slice N M) (H : Up N M) (Y : Slice N M) :
    step β (T X) H (T Y) = step β X H Y :=
  pas_torsion _ negOne_comm _ _ _ _ _

lemma step_move (β : ℝ) (X : Slice N M) (H : Up N M) (Y : Slice N M) :
    step β (T X) H Y = step β X H (T Y) := by
  simpa only [TT] using step_T β X H (T Y)

lemma p_left (β s : ℝ) (hs : s*s = 1) (X : Slice N M) (H : Up N M) (Y : Slice N M) :
    p β s (T X) H Y = s * p β s X H Y := by
  unfold p
  rw [step_move,step_T]
  linear_combination -(step β X H (T Y) / 2) * hs

lemma p_right (β s : ℝ) (hs : s*s = 1) (X : Slice N M) (H : Up N M) (Y : Slice N M) :
    p β s X H (T Y) = s * p β s X H Y := by
  unfold p
  rw [TT]
  linear_combination -(step β X H (T Y) / 2) * hs

lemma step_back (β : ℝ) (X : Slice N M) (H : Up N M) (Y : Slice N M) :
    step β Y H⁻¹ X = step β X H Y :=
  pas_retour (wt_poids β).inv (wt_poids β).centrale _ _ _ _ _

lemma p_back (β s : ℝ) (X : Slice N M) (H : Up N M) (Y : Slice N M) :
    p β s Y H⁻¹ X = p β s X H Y := by
  rw [p,p,step_back β X,step_back β (T X),step_move]

lemma continuous_step (β : ℝ) :
    Continuous fun q : (Slice N M × Slice N M) × Up N M =>
      step β q.1.1 q.2 q.1.2 :=
  pas_continu (wt_poids β).cont _ _

lemma continuous_p (β s : ℝ) :
    Continuous fun q : (Slice N M × Slice N M) × Up N M =>
      p β s q.1.1 q.2 q.1.2 := by
  have hc := continuous_step (N := N) (M := M) β
  exact (hc.add (continuous_const.mul
    (hc.comp (((continuous_fst.comp continuous_fst).prodMk
      (continuous_T.comp (continuous_snd.comp continuous_fst))).prodMk continuous_snd)))).div_const _

lemma ν_inv : MeasurePreserving Inv.inv (ν N M) (ν N M) := by
  have := inverse_haar S.El
  exact measurePreserving_pi (fun _ => haarP S.El) (fun _ => haarP S.El) fun _ =>
    Measure.measurePreserving_inv (haarP S.El)

end Area.Wilson
