import YM.Copies.Familles

/-! The Wilson boxes in C5 coordinates. The two planes of negative
plaquette signs have their base at the last site of each cyclic axis.
An exact reindexing puts those bases at zero, then places time first. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.C5
open MeasureTheory PlanLean2
open scoped BigOperators
set_option maxHeartbeats 960000

abbrev shape (N M t : ℕ) : Fin 4 → ℕ := ![N,N,M,t]

def planes (s : Bool) (i j : Fin 4) : Bool :=
  decide (i = 0 ∧ j = 1 ∨ i = 1 ∧ j = 0) ||
    (s && decide (i = 2 ∧ j = 3 ∨ i = 3 ∧ j = 2))

def order : Equiv.Perm (Fin 4) where
  toFun := ![3,2,0,1]
  invFun := ![2,3,1,0]
  left_inv := by decide
  right_inv := by decide

lemma planes_sym : ∀ s i j, planes s i j = planes s j i := by decide
lemma planes_order : ∀ s i j, planes s (order i) (order j) = flux s i j := by decide

lemma shape_order (N M t : ℕ) : shape N M t ∘ order = sides N M t := by
  funext i; fin_cases i <;> rfl

lemma shape_pos {N M t : ℕ} (hn : 1 ≤ N) (hm : 1 ≤ M) (ht : 1 ≤ t)
    (i : Fin 4) : NeZero (shape N M t i) := by
  constructor; fin_cases i <;> simp [shape] <;> omega

variable {L : Fin 4 → ℕ} [∀ i, NeZero (L i)]

def sign (s : Bool) (x : Site L) (i j : Fin 4) : ℤ :=
  if planes s i j = true ∧ x i = -1 ∧ x j = -1 then -1 else 1

def energy (s : Bool) (U : Lien L → S.El) : ℝ :=
  ∑ x : Site L, ∑ i : Fin 4, ∑ j : Fin 4, if i < j then
    1 - (sign s x i j : ℝ) * (S.mat (plaq U x i j)).trace.re / 2 else 0

def shift (L : Fin 4 → ℕ) : Site L ≃ Site L where
  toFun x := x + 1
  invFun x := x - 1
  left_inv x := add_sub_cancel_right x 1
  right_inv x := sub_add_cancel x 1

def links (L : Fin 4 → ℕ) : Lien L ≃ Lien L :=
  (shift L).prodCongr (Equiv.refl _)

omit [∀ i, NeZero (L i)] in
lemma shift_plaq (U : Lien L → S.El) (x : Site L) (i j : Fin 4) :
    plaq (U ∘ links L) x i j = plaq U (shift L x) i j := by
  have he (d : Fin 4) : shift L (x + Pi.single d 1) = shift L x + Pi.single d 1 :=
    add_right_comm _ _ _
  change U (shift L x,i) * U (shift L (x + Pi.single i 1),j) *
    (U (shift L (x + Pi.single j 1),i))⁻¹ * (U (shift L x,j))⁻¹ = _
  rw [he,he]
  rfl

omit [∀ i, NeZero (L i)] in
lemma shifted_zero (x : Site L) (i : Fin 4) : shift L x i = 0 ↔ x i = -1 := by
  change x i + 1 = 0 ↔ x i = -1
  exact add_eq_zero_iff_eq_neg

omit [∀ i, NeZero (L i)] in
lemma shift_price (s : Bool) (U : Lien L → S.El) (x : Site L) (i j : Fin 4) :
    priceZ (sign s x i j) (plaq (U ∘ links L) x i j) =
    S.price ((if planes s i j = true ∧ shift L x i = 0 ∧ shift L x j = 0 then negOne else 1) *
      plaq U (shift L x) i j) := by
  simp only [shift_plaq, shifted_zero, sign]
  split
  · exact priceZ_neg _
  · rw [one_mul,priceZ_one]

theorem shift_density (β : ℝ) (s : Bool) (U : Lien L → S.El) :
    Real.exp (-β * energy s (U ∘ links L)) =
      dens (wt β) negOne (planes s) U := by
  unfold energy dens
  simp_rw [Finset.mul_sum, Real.exp_sum]
  refine Fintype.prod_equiv (shift L) _ _ fun x => ?_
  refine Finset.prod_congr rfl fun i _ => Finset.prod_congr rfl fun j _ => ?_
  by_cases hij : i < j
  · rw [if_pos hij,if_pos hij]
    exact congrArg (fun y : ℝ => Real.exp (-β*y)) (shift_price s U x i j)
  · simp [hij]

theorem last_integral (β : ℝ) (s : Bool) :
    (∫ U : Lien L → S.El, Real.exp (-β * energy s U) ∂Measure.pi (fun _ => haarP S.El)) =
      Zt (wt β) negOne (planes s) L := by
  have hp := (measurePreserving_piCongrLeft (α := fun _ => S.El)
    (fun _ => haarP S.El) (links L)).symm
  unfold Zt
  rw [← hp.integral_comp']
  exact integral_congr_ae (ae_of_all _ fun U => shift_density β s U)

/-- Both flux choices, for every positive rectangle, in the coordinates
and with the plaquette normalization used in the statement of C5. -/
theorem boxZ_last (β : ℝ) (s : Bool) {N M t : ℕ}
    (hn : 1 ≤ N) (hm : 1 ≤ M) (ht : 1 ≤ t) :
    letI := shape_pos hn hm ht
    (∫ U : Lien (shape N M t) → S.El, Real.exp (-β * energy s U)
      ∂Measure.pi (fun _ => haarP S.El)) = boxZ β N s M t := by
  letI := shape_pos hn hm ht
  haveI := sides_pos hn hm ht
  haveI : ∀ i, NeZero ((shape N M t ∘ order) i) := by
    rw [shape_order]
    exact sides_pos hn hm ht
  rw [last_integral,boxZ,dif_pos ⟨hn,hm,ht⟩]
  have h := symetrie_des_axes S.El (wt β) negOne (wt_poids β) negOne_comm negOne_sq
    4 order (planes s) (planes_sym s) (shape N M t)
  have he : (fun i j => planes s (order i) (order j)) = flux s :=
    funext fun i => funext fun j => planes_order s i j
  rw [he] at h
  rw [← h]
  congr 1
  exact shape_order N M t

#print axioms shift_density
#print axioms boxZ_last
end YM.Copies.C5
