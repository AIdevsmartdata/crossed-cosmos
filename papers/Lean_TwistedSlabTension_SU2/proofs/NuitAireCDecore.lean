import NuitAireCFubini
import NuitAireCNoyaux

/-! Expansion of the ordered matrix product at its final step. -/
set_option autoImplicit false
noncomputable section
namespace Area.Cycle
open MeasureTheory Tension.Strip.Path
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000
set_option maxRecDepth 3000

section Algebra
variable {X H : Type} {d n : ℕ} (q : X → H → X → ℝ) (R : H → Mat d)

def decor (i j : Fin d) : Read X H n :=
  fun x h => wt q x h * ((List.ofFn fun k => R (h k)).prod) i j

def endsValue (B : X → Fin d → ℝ) (i j : Fin d) (F : Read X H n) : Read X H n :=
  fun x h => B (x 0) i * F x h * B (x (Fin.last n)) j

def marked (B : X → Fin d → ℝ) : Read X H n :=
  ∑ i, ∑ j, endsValue B i j (decor q R i j)

def traced : Read X H n := ∑ i, decor q R i i

lemma decor_one (i j : Fin d) :
    (decor q R i j : Read X H 1) = wt (fun x h y => q x h y * R h i j) := by
  funext x h
  simp [decor,wt,List.ofFn_succ]

lemma decor_step (n : ℕ) (i j : Fin d) :
    (decor q R i j : Read X H (n+1)) =
    ∑ k, cat (decor q R i k : Read X H n) (decor q R k j : Read X H 1) := by
  funext x h
  unfold decor
  simp only [Finset.sum_apply]
  have hw := congrFun (congrFun (cat_wt q n 1) x) h
  rw [← hw,List.ofFn_succ',List.concat_eq_append,List.prod_append,List.prod_singleton,
    Matrix.mul_apply,Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  unfold cat
  simp only [List.ofFn_succ,List.ofFn_zero,List.prod_cons,List.prod_nil,mul_one]
  change _ = (wt q (fun i : Fin (n+1) => x i.castSucc) (fun i : Fin n => h i.castSucc) *
    ((List.ofFn fun k : Fin n => R (h k.castSucc)).prod) i k) *
    (wt q (fun i : Fin 2 => x ⟨n+i.val,by omega⟩) (fun i : Fin 1 => h ⟨n+i.val,by omega⟩) *
      R (h (Fin.last n)) k j)
  rw [mul_mul_mul_comm]
  rfl

lemma marked_apply (B : X → Fin d → ℝ) (x : Fin (n+1) → X) (h : Fin n → H) :
    marked q R B x h = wt q x h * (∑ i, ∑ j, B (x 0) i *
      ((List.ofFn fun k => R (h k)).prod) i j * B (x (Fin.last n)) j) := by
  simp only [marked,Finset.sum_apply,endsValue,decor,Finset.mul_sum]
  exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring

lemma traced_apply (x : Fin (n+1) → X) (h : Fin n → H) :
    traced q R x h = wt q x h * Matrix.trace ((List.ofFn fun k => R (h k)).prod) := by
  simp only [traced,Finset.sum_apply,decor,Matrix.trace,Matrix.diag_apply,Finset.mul_sum]

end Algebra

variable {X H : Type} [TopologicalSpace X] [T2Space X] [MeasurableSpace X] [BorelSpace X]
    [CompactSpace X] [SecondCountableTopology X]
    [TopologicalSpace H] [T2Space H] [MeasurableSpace H] [BorelSpace H]
    [CompactSpace H] [SecondCountableTopology H] {d n : ℕ}
    {p q : X → H → X → ℝ} {R : H → Mat d} {B : X → Fin d → ℝ}

lemma good_cts {F : Read X H n} (hf : Continuous (Function.uncurry F)) : Good F := by
  obtain ⟨c,hc⟩ := isCompact_univ.exists_bound_of_continuousOn hf.continuousOn
  exact ⟨hf.measurable,c,fun x h => by
    simpa only [Real.norm_eq_abs,Function.uncurry_apply_pair] using hc (x,h) (Set.mem_univ _)⟩

lemma good_scalar (hp : Cts p) (n : ℕ) : Good (wt p : Read X H n) := by
  apply good_cts
  unfold Function.uncurry wt
  apply continuous_finsetProd
  intro i _
  exact hp.eval (by fun_prop) (by fun_prop) (by fun_prop)

lemma good_decor (hq : Cts q) (hR : Continuous R) (n : ℕ) (i j : Fin d) :
    Good (decor q R i j : Read X H (n+1)) := by
  induction n generalizing i j with
  | zero =>
    rw [decor_one]
    exact good_scalar (show Cts (fun x h y => q x h y * R h i j) from
      (show Continuous _ from hq).mul ((entry hR i j).comp continuous_snd)) _
  | succ n ih =>
    rw [decor_step]
    apply good_sum
    intro k
    exact (ih i k).cat (by
      rw [decor_one]
      exact good_scalar (show Cts (fun x h y => q x h y * R h k j) from
        (show Continuous _ from hq).mul ((entry hR k j).comp continuous_snd)) _)

lemma good_ends (hB : Continuous B) {F : Read X H n} (hF : Good F) (i j : Fin d) :
    Good (endsValue B i j F) := by
  have ha : Good (fun x _ => B (x 0) i : Read X H n) :=
    good_cts ((continuous_apply i).comp (hB.comp ((continuous_apply 0).comp continuous_fst)))
  have hb : Good (fun x _ => B (x (Fin.last n)) j : Read X H n) :=
    good_cts ((continuous_apply j).comp (hB.comp ((continuous_apply _).comp continuous_fst)))
  exact (ha.mul hF).mul hb

lemma good_marked (hq : Cts q) (hR : Continuous R) (hB : Continuous B) (n : ℕ) :
    Good (marked q R B : Read X H (n+1)) :=
  good_sum _ fun i => good_sum _ fun j => good_ends hB (good_decor hq hR n i j) i j

lemma good_traced (hq : Cts q) (hR : Continuous R) (n : ℕ) :
    Good (traced q R : Read X H (n+1)) :=
  good_sum _ fun i => good_decor hq hR n i i

#print axioms good_marked
end Area.Cycle
