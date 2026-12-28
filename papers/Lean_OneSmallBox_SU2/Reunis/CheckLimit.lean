/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox.Limit
import CheckStatement3D
import StatementLimit

/-! # Check: the statement of `StatementLimit.lean` is proved by the folder `OneBox` and by `Haar3.lean` -/

open MeasureTheory Filter Topology

noncomputable section

namespace CheckLimit

theorem Z_eq (β : ℝ) (a b c : ℕ) : OneBoxTest.Z β a b c = Relecture.Ztexte β a b c := rfl

/-- It is the partition function of `Statement.lean` without twist. -/
theorem Z_untwisted (β : ℝ) (a b c : ℕ) : OneBoxTest.Ztwisted β false false false a b c = OneBoxTest.Z β a b c := by
  unfold OneBoxTest.Ztwisted OneBoxTest.Z OneBoxTest.twistedAction OneBoxTest.action OneBoxTest.twistSign
  simp only [Bool.false_eq_true, false_and, or_self, ite_false, one_mul]

theorem expectation_eq (β : ℝ) (a b c : ℕ) (f : OneBoxTest.Field → ℝ) :
    OneBoxTest.expectation β a b c f = Relecture.espTexte3 β a b c f := rfl

theorem loop_eq (x : OneBoxTest.SiteZ) (i j : Fin 3) (R S : ℕ) : OneBoxTest.loop x i j R S = Relecture.boucleTexteC x i j R S := by
  ext U; rfl

/-- `IsLimit` is the property `LimiteTexte` of `Haar3.lean`. -/
theorem limit_iff (β : ℝ) (N : ℕ) (ν : C(OneBoxTest.Field, ℝ) →ₗ[ℝ] ℝ) : OneBoxTest.IsLimit β N ν ↔ Relecture.LimiteTexte β N ν := by
  have hq : (0.9108 : ℝ) = 9108 / 10000 := by norm_num
  constructor
  · intro h
    refine ⟨h.limit, ⟨h.positive, h.normalised, h.invariant, fun i R t hRt f g hf hg => ?_⟩, fun x i j hij R S hR hS => ?_⟩
    · rw [← hq]; exact h.clustering i R t hRt f g hf hg
    · rw [← loop_eq]; exact h.area x i j hij R S hR hS
  · intro h
    refine ⟨h.limite, h.decroissance.positif, h.decroissance.norme, h.decroissance.invariant, fun i R t hRt f g hf hg => ?_,
      fun x i j hij R S hR hS => ?_⟩
    · rw [hq]; exact h.decroissance.correlation i R t hRt f g hf hg
    · rw [loop_eq]; exact h.aire x i j hij R S hR hS

/-- **Statement 5, of `StatementLimit.lean`, is proved.** -/
theorem limitFromOneBox : OneBoxTest.LimitFromOneBox := by
  intro β hβ n hn h2 h
  simp only [limit_iff]
  exact OneBox.limit_from_one_box_matrices hβ hn h2 (CheckStatement.inequalities_quaternions h2 h)

end CheckLimit

#print axioms CheckLimit.limitFromOneBox
