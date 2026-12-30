import NuitDisqueWilson

/-!
Each horizontal sign is repeated exactly N² times on the short torus.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open PlanLean2 YM.Copies
set_option maxHeartbeats 650000

lemma countColumn {N M t : ℕ} [h : ∀ i, NeZero (sides N M t i)] (p : Point (sides N M t)) :
    (∑ x : PlanLean2.Site (sides N M t), if (x 0,x 1) = p then (1:ℝ) else 0) = (N:ℝ)^2 := by
  let D := sides N M t
  letI : ∀ i, NeZero (espace D i) := fun i => h i.succ
  letI : ∀ i, NeZero (espace (espace D) i) := fun i => h i.succ.succ
  let q : ZMod (espace D 0) := p.2
  rw [← Equiv.sum_comp (sitesTemps D),Fintype.sum_prod_type,
    Finset.sum_eq_single_of_mem p.1 (Finset.mem_univ _)]
  · have he (s : Site (espace D)) :
        (((sitesTemps D (p.1,s)) 0, (sitesTemps D (p.1,s)) 1) = p) ↔ s 0 = q := by
      change ((siteTemps (N := D) p.1 s 0,siteTemps (N := D) p.1 s (Fin.succ 0)) = p) ↔ _
      rw [temps_site,espace_site,Prod.ext_iff]
      simp only [true_and]
      rfl
    simp_rw [he]
    rw [← Equiv.sum_comp (sitesTemps (espace D)),Fintype.sum_prod_type,
      Finset.sum_eq_single_of_mem q (Finset.mem_univ _)]
    · have hp (s : Site (espace (espace D))) : (sitesTemps (espace D) (q,s)) 0 = q :=
        temps_site (N := espace D) q s
      simp_rw [hp,if_true]
      rw [Finset.sum_const,Finset.card_univ,nsmul_eq_mul,mul_one,Fintype.card_pi]
      simp only [Fin.prod_univ_two,ZMod.card]
      change ((N*N:ℕ) : ℝ) = _
      rw [Nat.cast_mul,pow_two]
    · intro a _ ha
      exact Finset.sum_eq_zero fun s _ => if_neg fun h' =>
        ha ((temps_site (N := espace D) a s).symm.trans h')
  · intro a _ ha
    exact Finset.sum_eq_zero fun s _ => if_neg fun h' =>
      ha ((temps_site (N := D) a s).symm.trans (congrArg Prod.fst h'))

#print axioms countColumn
end Disk.Wilson
