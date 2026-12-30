import NuitGazCopiesPile

/-!
The stack on an 01 column reads a single temporal step. Exchanging
its endpoints and inverting the temporal links preserves its value.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns.Bare
open PlanLean2 MeasureTheory Disk Disk.Wilson
open scoped BigOperators
set_option maxHeartbeats 650000
set_option maxRecDepth 4096

def costRatio (β : ℝ) (g : S.El) := wt β (negOne * g) / wt β g

theorem costRatio_inv (β : ℝ) (g : S.El) : costRatio β g⁻¹ = costRatio β g := by
  unfold costRatio
  rw [← (wt_poids β).inv (negOne * g), mul_inv_rev, inv_eq_of_mul_eq_one_right negOne_sq,
    negOne_comm g⁻¹, (wt_poids β).inv g]

theorem costRatio_conj (β : ℝ) (g h : S.El) : costRatio β (h * g * h⁻¹) = costRatio β g := by
  unfold costRatio
  rw [← mul_assoc, ← mul_assoc, negOne_comm h, mul_assoc h, (wt_poids β).centrale,
    (wt_poids β).centrale]

section Column
variable {k : ℕ} {L : Fin 3 → ℕ} [∀ i, NeZero (L i)]

def columnStep (β : ℝ) (m : ZMod (L 0)) (x : X k L) (u : U k L) (y : X k L) : ℝ :=
  ∏ a : Fin k, ∏ s : Site L, if s 0 = m then
    costRatio β (u a s * y a (s,0) * (u a (s + Pi.single 0 1))⁻¹ * (x a (s,0))⁻¹)
    else 1

theorem step_back (β : ℝ) (x : X k L) (u : U k L) (y : X k L) :
    step k L β y u⁻¹ x = step k L β x u y :=
  Finset.prod_congr rfl fun _ _ =>
    pas_retour (wt_poids β).inv (wt_poids β).centrale negOne wall _ _ _

theorem columnStep_back (β : ℝ) (m : ZMod (L 0)) (x : X k L) (u : U k L) (y : X k L) :
    columnStep β m y u⁻¹ x = columnStep β m x u y := by
  refine Finset.prod_congr rfl fun a _ => Finset.prod_congr rfl fun s _ => ?_
  split
  · let g := u a s * y a (s,0) * (u a (s + Pi.single 0 1))⁻¹ * (x a (s,0))⁻¹
    refine Eq.trans ?_ ((costRatio_conj β g⁻¹ (u a s)⁻¹).trans (costRatio_inv β g))
    unfold g
    simp only [Pi.inv_apply, mul_inv_rev, inv_inv, mul_assoc, inv_mul_cancel, mul_one]
  · rfl
end Column

section Density
variable {k : ℕ} {D : Shape} [∀ i, NeZero (D i)] [∀ i, NeZero (espace D i)]

lemma stack_step (β : ℝ) (p : Point D) (q : Field D k) :
    stack β p q = columnStep (L := espace D) β p.2
      (fun a => tranche (q a) p.1) (fun a => montant (q a) p.1)
      (fun a => tranche (q a) (p.1+1)) := by
  rw [stack_column]
  refine Finset.prod_congr rfl fun a _ => ?_
  rw [← Equiv.prod_comp (sitesTemps D), Fintype.prod_prod_type]
  rw [Finset.prod_eq_single_of_mem p.1 (Finset.mem_univ _)]
  · refine Finset.prod_congr rfl fun s _ => ?_
    have he : (((sitesTemps D (p.1,s)) 0, (sitesTemps D (p.1,s)) 1) = p) ↔ s 0 = p.2 := by
      change ((siteTemps (N := D) p.1 s 0, siteTemps (N := D) p.1 s (Fin.succ 0)) = p) ↔ _
      rw [temps_site, espace_site, Prod.ext_iff]
      simp only [true_and]
    have hq : plaq (q a) (sitesTemps D (p.1,s)) 0 1 =
        montant (q a) p.1 s * tranche (q a) (p.1 + 1) (s,0) *
          (montant (q a) p.1 (s + Pi.single 0 1))⁻¹ * (tranche (q a) p.1 (s,0))⁻¹ :=
      plaq_temps (q a) p.1 s 0
    rw [if_congr he rfl rfl,hq]
    rfl
  · intro t _ ht
    refine Finset.prod_eq_one fun s _ => if_neg fun h => ?_
    exact ht ((temps_site (N := D) t s).symm.trans (congrArg Prod.fst h))

end Density

section Unpack
variable {N M v k : ℕ} [NeZero v] [∀ i, NeZero (layout N M i)] [∀ i, NeZero (sides N M v i)]

lemma stack_pile (β : ℝ) (t : Fin v) (m : ZMod M) (z : Pile k N M v) :
    stack β (tick v t,m) (unpack z) =
      columnStep β m (z t).1 (z t).2 (z (finRotate v t)).1 := by
  haveI : ∀ i, NeZero (espace (sides N M v) i) :=
    (inferInstance : ∀ i, NeZero (layout N M i))
  rw [stack_step]
  have hx (t : Fin v) :
      (fun a => tranche (unpack z a) (tick v t)) = (z t).1 :=
    funext fun a => funext (unpack_space z a t)
  have hu : (fun a => montant (unpack z a) (tick v t)) = (z t).2 :=
    funext fun a => funext (unpack_time z a t)
  dsimp only
  rw [hx,hu]
  erw [← tick_rotate, hx]
  rfl

end Unpack
#print axioms stack_pile
#print axioms columnStep_back
end YM.Copies.TwoSigns.Bare
