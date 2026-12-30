import NuitAireCDecore

/-! The seam of the cyclic word is at the final edge. Only the first
block carries the inserted indices or the opposite parity. -/
set_option autoImplicit false
noncomputable section
namespace Area.Cycle
open MeasureTheory Tension.Strip.Path
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000
set_option maxRecDepth 3000

variable {X H : Type} {d n m : ℕ}

private def wrap (x : Fin (n+1) → X) : Fin (n+1+1) → X :=
  Fin.snoc x (x 0)

private lemma wrap_cast (x : Fin (n+1) → X) (k : Fin (n+1)) :
    wrap x k.castSucc = x k := Fin.snoc_castSucc _ _ _

private lemma wrap_next (x : Fin (n+1) → X) (k : Fin (n+1)) :
    wrap x k.succ = x (finRotate (n+1) k) := by
  refine Fin.lastCases ?_ (fun i => ?_) k
  · rw [finRotate_last,Fin.succ_last]
    exact Fin.snoc_last _ _
  · rw [finRotate_apply,Fin.coeSucc_eq_succ,← Fin.castSucc_succ]
    exact wrap_cast x i.succ

lemma close_mixed (p q : X → H → X → ℝ) (z : Pair X H (n+1+(m+1))) :
    mixed p q (n+1) z = close (n := n+1+m)
      (cat (r := n+1) (s := m+1) (wt q : Read X H (n+1)) (wt p : Read X H (m+1)))
      (fun i => (z.1 i,z.2 i)) := by
  unfold mixed
  rw [Fin.prod_univ_add]
  apply congrArg₂ (· * ·)
  · refine Finset.prod_congr rfl fun k _ => ?_
    have ht : (k.castAdd (m+1)).val < n+1 := k.isLt
    rw [if_pos ht]
    let t := k.castAdd (m+1)
    change q (z.1 t) (z.2 t) (z.1 (finRotate _ t)) =
      q (wrap z.1 t.castSucc) (z.2 t) (wrap z.1 t.succ)
    rw [wrap_cast,wrap_next]
    rfl
  · refine Finset.prod_congr rfl fun k _ => ?_
    have ht : ¬ (Fin.natAdd (n+1) k).val < n+1 := by simp; omega
    rw [if_neg ht]
    let t := Fin.natAdd (n+1) k
    change p (z.1 t) (z.2 t) (z.1 (finRotate _ t)) =
      p (wrap z.1 t.castSucc) (z.2 t) (wrap z.1 t.succ)
    rw [wrap_cast,wrap_next]
    rfl

lemma close_insert (p q : X → H → X → ℝ) (R : H → Mat d) (B : X → Fin d → ℝ)
    (z : Pair X H (n+1+(m+1))) :
    insert p q R B (show n+1 < n+1+(m+1) by omega) z = close (n := n+1+m)
      (cat (r := n+1) (s := m+1) (marked q R B : Read X H (n+1)) (wt p : Read X H (m+1)))
      (fun i => (z.1 i,z.2 i)) := by
  rw [insert,close_mixed]
  unfold close cat
  dsimp only
  rw [marked_apply,mul_right_comm]
  apply congrArg (· * _)
  apply congrArg (_ * ·)
  have hit : n+1 < n+1+(m+1) := Nat.lt_add_of_pos_right (Nat.succ_pos m)
  have he (k : Fin (n+1+1)) :
      wrap (n := n+1+m) z.1 (Fin.castLE (Nat.succ_le_succ hit.le) k)
        = z.1 (Fin.castLE hit k) :=
    wrap_cast (n := n+1+m) z.1 (Fin.castLE hit k)
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  exact congrArg₂ (· * ·)
    (congrArg₂ (· * ·) (congrArg (fun x => B x i) (he 0).symm) rfl)
    (congrArg (fun x => B x j) (he (Fin.last (n+1))).symm)

lemma close_winding (q : X → H → X → ℝ) (R : H → Mat d) (z : Pair X H (n+1)) :
    winding q R z = close (traced q R) (fun i => (z.1 i,z.2 i)) := by
  unfold winding close
  rw [traced_apply]
  exact congrArg (· * _) (close_wt q (fun i => (z.1 i,z.2 i))).symm

#print axioms close_insert
end Area.Cycle
