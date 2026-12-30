import NuitAireA

/-! Exchange the two long axes in the physical integral, including the
twisted contribution. The boundary transport is then read backwards. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 920000
set_option maxRecDepth 4096

abbrev swap := Equiv.swap (0 : Fin 4) 1
variable {L J : Fin 4 → ℕ} {N M t u v : ℕ}

def exchangeSite (h : L ∘ swap = J) : Site J ≃ Site L :=
  (Equiv.cast (congrArg Site h.symm)).trans (sitesPerm L swap)

lemma exchangeSite_val (h : L ∘ swap = J) (x : Site J) (i : Fin 4) :
    (exchangeSite h x (swap i)).val = (x i).val := by
  subst J
  exact congrArg ZMod.val (coord_perm swap x i)

def change (h : L ∘ swap = J) (U : Lien L → S.El) (e : Lien J) :=
  U (exchangeSite h e.1, swap e.2)

lemma weighted_change [∀ i, NeZero (L i)] [∀ i, NeZero (J i)]
    (h : L ∘ swap = J) (β : ℝ) (s : Bool) (F : (Lien J → S.El) → ℝ) :
    (∫ U, F U * dens (wt β) negOne (flux s) U ∂Measure.pi (fun _ => haarP S.El)) =
    ∫ U, F (change h U) * dens (wt β) negOne (flux s) U ∂Measure.pi (fun _ => haarP S.El) := by
  subst J
  have he := (measurePreserving_piCongrLeft (α := fun _ => S.El)
    (fun _ => haarP S.El) (liensPerm L swap)).symm
  rw [← he.integral_comp']
  refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
  have ha := dens_perm (wt_poids β).inv negOne_comm negOne_sq (flux_symm s) swap U
  rw [show (fun i j => flux s (swap i) (swap j)) = flux s from
    funext fun i => funext (flux_swap s i)] at ha
  exact congrArg (F (change rfl U) * ·) ha

lemma base_exchange [NeZero N] [NeZero M] [NeZero t] (a : Short N) (i j : ℕ) :
    exchangeSite (sides_swap N M t) (base a i j) = base a j i := by
  haveI := sides_pos (NeZero.pos N) (NeZero.pos M) (NeZero.pos t)
  funext k
  obtain ⟨k,rfl⟩ := swap.surjective k
  apply ZMod.val_injective
  rw [exchangeSite_val]
  fin_cases k <;> rfl

lemma across_exchange [NeZero N] [NeZero M] [NeZero t]
    (a : Short N) (i j : ℕ) (U : Field N M t) :
    across a i j (change (sides_swap N M t) U) = upward a i j U := by
  unfold across upward
  exact line_congr _ _ _ fun k _ => by simp only [change,base_exchange]; rfl

lemma upward_exchange [NeZero N] [NeZero M] [NeZero t]
    (a : Short N) (i j : ℕ) (U : Field N M t) :
    upward a i j (change (sides_swap N M t) U) = across a i j U := by
  unfold across upward
  exact line_congr _ _ _ fun k _ => by simp only [change,base_exchange]; rfl

lemma rectangle_exchange [NeZero N] [NeZero M] [NeZero t]
    (a : Short N) (u v : ℕ) (U : Field N M t) :
    rectangle a v u (change (sides_swap N M t) U) = rectangle a u v U := by
  simp only [rectangle,across_exchange,upward_exchange]
  rw [← half_inv]
  simp only [mul_inv_rev,inv_inv,mul_assoc]

lemma weighted_exchange (β : ℝ) (a : Short N) (s : Bool)
    (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) (u v : ℕ) :
    weighted β N t M s (rectangle a v u) = weighted β N M t s (rectangle a u v) := by
  haveI : NeZero N := ⟨hN.ne'⟩
  haveI : NeZero M := ⟨hM.ne'⟩
  haveI : NeZero t := ⟨ht.ne'⟩
  haveI := sides_pos hN hM ht
  haveI := sides_pos hN ht hM
  unfold weighted
  rw [dif_pos ⟨hN,ht,hM⟩,dif_pos ⟨hN,hM,ht⟩,
    weighted_change (sides_swap N M t)]
  simp only [rectangle_exchange]

theorem exchange (β : ℝ) (a : Short N) (hN : 0 < N)
    (hu : 0 < u) (hv : 0 < v) (huM : u < M) (hvt : v < t) :
    w β a u v M t = w β a v u t M := by
  have hm := hu.trans huM
  have ht := hv.trans hvt
  unfold w even Yf
  rw [weighted_exchange β a false hN hm ht,weighted_exchange β a true hN hm ht,
    boxZ_symm β hN hm ht true,boxZ_symm β hN hm ht false]

#print axioms exchange
end Area.Wilson
