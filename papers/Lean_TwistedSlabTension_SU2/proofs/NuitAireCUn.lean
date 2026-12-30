import NuitAireC

/-! The sign sector has a single colour. Its internal trace is one;
all dependence on the path comes from its scalar steps. -/
set_option autoImplicit false
noncomputable section
namespace Area.Cycle
open MeasureTheory Tension.Strip.Path
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000
set_option maxRecDepth 3000


lemma ones (n : ℕ) : (List.ofFn (fun _ : Fin n => (1 : Mat 1))).prod = 1 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.ofFn_succ,List.prod_cons]
    exact (one_mul _).trans ih

variable {X H : Type} {u M : ℕ} (p q : X → H → X → ℝ)

lemma winding_one (z : Pair X H M) :
    winding q (fun _ => (1 : Mat 1)) z = product q z := by
  rw [winding,ones]
  simp [Matrix.trace]

lemma insert_one (b : X → ℝ) (hm : u < M) (z : Pair X H M) :
    insert p q (fun _ => (1 : Mat 1)) (fun x _ => b x) hm z =
      mixed p q u z * (b (z.1 ⟨0,by omega⟩) * b (z.1 ⟨u,hm⟩)) := by
  rw [insert,ones]
  simp

lemma mixed_self (z : Pair X H M) : mixed p p u z = product p z := by
  simp [mixed,product]

lemma one_inv (i j : Fin 1) : (1 : Mat 1) i j = (1 : Mat 1) j i := by
  rw [Subsingleton.elim i j]

end Area.Cycle
