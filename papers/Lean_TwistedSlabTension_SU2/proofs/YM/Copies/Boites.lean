import YM.Copies.Recolle

/-!
# NEW FILE. The three sectors as products of SU(2) partition functions on rectangular boxes

`cover_box` : for the seam field `holo s t`, the integral over the SU(2) variables of the covering is a constant (the same
for all the sectors) times the power `|C|` of the SU(2) partition function of the box `N × N × 9N × rN`.
`sector_boxes` : the statement for the copies theory, with `boxZ` of `Familles.lean`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson Function Set MeasureTheory
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators Topology

variable {n : Side} {r : ℕ} [NeZero r] {C : Type} [Fintype C] {t : ZMod 9} (Fe : Feuilles r C t)

lemma alt_or {m : ℕ} (k : ZMod m) : alt k = 1 ∨ alt k = -1 := by unfold alt; split <;> simp
lemma alt_sq {m : ℕ} (k : ZMod m) : alt k * alt k = 1 := by rcases alt_or k with h | h <;> rw [h] <;> norm_num

/-- The signs which gather the flux of the long plane on one plaquette. -/
def eta (s : Bool) (y : Site n) (μ : Axis) (k : Om) : ℤ :=
  if s then
    (if μ = 3 then (if y 3 = -1 then alt k.1 else 1)
      else if μ = 2 then (if y 2 = -1 ∧ k.1 = 0 then alt (Fe.ψ.symm k.2).1 else 1) else 1)
  else 1

lemma eta_or (s : Bool) (y : Site n) (μ : Axis) (k : Om) : eta Fe s y μ k = 1 ∨ eta Fe s y μ k = -1 := by
  unfold eta; split_ifs <;> first | exact alt_or _ | exact Or.inl rfl

/-- The product of the signs around a plaquette. -/
lemma eta_face (s : Bool) (y : Site n) (i j : Axis) (hij : i < j) (k : Om) :
    twist (seam n (holo s t)) (y,⟨(i,j),hij⟩) *
      (eta Fe s y i k * eta Fe s (y + step i) j (k - (seam n (holo s t) (y,i)).1) *
        eta Fe s (y + step j) i (k - (seam n (holo s t) (y,j)).1) * eta Fe s y j k) =
      if kap s i j = true ∧ (idx Fe (y,k)).2 i = 0 ∧ (idx Fe (y,k)).2 j = 0 then -1 else 1 := by
  rw [twist_seam _ y i j hij, holo_comm s t i j hij]
  have hne : ∀ (a m : Axis), a ≠ m → (y + step m : Site n) a = y a := fun a m h => by simp [step_apply, h]
  have z0 : (idx Fe (y,k)).2 0 = 0 ↔ y 0 = -1 := by
    change (y 0 + 1 : ZMod n.val) = 0 ↔ _; exact eq_neg_iff_add_eq_zero.symm
  have z1 : (idx Fe (y,k)).2 1 = 0 ↔ y 1 = -1 := by
    change (y 1 + 1 : ZMod n.val) = 0 ↔ _; exact eq_neg_iff_add_eq_zero.symm
  have z2 : (idx Fe (y,k)).2 2 = 0 ↔ y 2 = -1 ∧ k.1 = 0 := dig_zero _ _
  have z3 : (idx Fe (y,k)).2 3 = 0 ↔ y 3 = -1 ∧ (Fe.ψ.symm k.2).1 = 0 := dig_zero _ _
  have a0 : (seam n (holo s t) (y,0)).1 = 0 := by unfold seam; split <;> rfl
  have a1 : (seam n (holo s t) (y,1)).1 = 0 := by unfold seam; split <;> rfl
  have a2 : (seam n (holo s t) (y,2)).1 = (if y 2 = -1 then 1 else 0, 0) := by unfold seam; split <;> rfl
  have a3 : (seam n (holo s t) (y,3)).1 = (0, if y 3 = -1 then t else 0) := by unfold seam; split <;> rfl
  have hk0 : kap s 0 1 = true := by cases s <;> rfl
  have hk02 : kap s 0 2 = false := by cases s <;> rfl
  have hk03 : kap s 0 3 = false := by cases s <;> rfl
  have hk12 : kap s 1 2 = false := by cases s <;> rfl
  have hk13 : kap s 1 3 = false := by cases s <;> rfl
  have hk23 : kap s 2 3 = s := by cases s <;> rfl
  have e0 (y : Site n) (k : Om) : eta Fe s y 0 k = 1 := by unfold eta; split <;> rfl
  have e1 (y : Site n) (k : Om) : eta Fe s y 1 k = 1 := by unfold eta; split <;> rfl
  have sq (y : Site n) (μ : Axis) (k : Om) : eta Fe s y μ k * eta Fe s y μ k = 1 := by
    rcases eta_or Fe s y μ k with h | h <;> rw [h] <;> norm_num
  have moves (a : Axis) (μ : Axis) (ha : a = 0 ∨ a = 1) (hμ : μ = 2 ∨ μ = 3) (k : Om) :
      eta Fe s (y + step a) μ k = eta Fe s y μ k := by
    have h2 : (y + step a : Site n) 2 = y 2 := hne 2 a (by rcases ha with rfl | rfl <;> decide)
    have h3 : (y + step a : Site n) 3 = y 3 := hne 3 a (by rcases ha with rfl | rfl <;> decide)
    unfold eta; rw [h2, h3]
  -- the six planes
  have pl : (i = 0 ∧ j = 1) ∨ (i = 0 ∧ j = 2) ∨ (i = 0 ∧ j = 3) ∨ (i = 1 ∧ j = 2) ∨ (i = 1 ∧ j = 3) ∨ (i = 2 ∧ j = 3) := by
    revert hij; revert i j; decide
  rcases pl with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
  · rw [e0, e1, e0, e1, hk0]; simp only [z0, z1]; simp
  · rw [e0, e0, a0, sub_zero, moves 0 2 (Or.inl rfl) (Or.inl rfl), hk02, one_mul, mul_one, sq]; simp
  · rw [e0, e0, a0, sub_zero, moves 0 3 (Or.inl rfl) (Or.inr rfl), hk03, one_mul, mul_one, sq]; simp
  · rw [e1, e1, a1, sub_zero, moves 1 2 (Or.inr rfl) (Or.inl rfl), hk12, one_mul, mul_one, sq]; simp
  · rw [e1, e1, a1, sub_zero, moves 1 3 (Or.inr rfl) (Or.inr rfl), hk13, one_mul, mul_one, sq]; simp
  · rw [hk23]; simp only [z2, z3]; rw [a2, a3]
    cases s
    · simp [eta]
    · obtain ⟨k₁,k₂⟩ := k
      have h1 := Fe.signs (decide (y 2 = -1)) (decide (y 3 = -1)) k₁ (Fe.ψ.symm k₂).1
      have hsh : (Fe.ψ.symm (k₂ - if y 3 = -1 then t else 0)).1 = if y 3 = -1 then (Fe.ψ.symm k₂).1 - 1 else (Fe.ψ.symm k₂).1 := by
        obtain ⟨⟨j,c⟩,rfl⟩ := Fe.ψ.surjective k₂
        split
        · rw [← Fe.shift, Equiv.symm_apply_apply, Equiv.symm_apply_apply]
        · rw [sub_zero]
      have h2 : (y + step 2 : Site n) 3 = y 3 := hne 3 2 (by decide)
      have h3 : (y + step 3 : Site n) 2 = y 2 := hne 2 3 (by decide)
      have hd : (k₁ - if y 2 = -1 then (1 : ZMod 9) else 0) = if y 2 = -1 then k₁ - 1 else k₁ := by split <;> simp
      simp only [eta, if_true, h2, h3, Prod.mk_sub_mk, sub_zero, hsh, hd,
        show ¬ ((2 : Axis) = 3) by decide, if_false]
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h1
      convert h1 using 2 <;> simp [and_assoc]

/-! ### The change of variables -/

/-- Links of the small torus with a copy, and links of the components. -/
def linkE : (Edge (Site n) × Om) ≃ (C × Lien (big n.val r)) :=
  let e := Equiv.ofBijective (idx (n := n) Fe) (idx_bij Fe)
  { toFun := fun p => ((e (p.1.1,p.2)).1, ((e (p.1.1,p.2)).2, p.1.2))
    invFun := fun q => (((e.symm (q.1,q.2.1)).1, q.2.2), (e.symm (q.1,q.2.1)).2)
    left_inv := by rintro ⟨⟨y,μ⟩,k⟩; simp
    right_inv := by rintro ⟨c,⟨Y,μ⟩⟩; simp }

lemma linkE_apply (y : Site n) (μ : Axis) (k : Om) :
    linkE Fe ((y,μ),k) = ((idx Fe (y,k)).1, ((idx Fe (y,k)).2, μ)) := rfl

/-- The SU(2) variables of the copies from the fields of the components. -/
def spread (s : Bool) (Z : C × Lien (big n.val r) → S.El) : Edge (Site n) → Om → S.El :=
  fun e k => el (eta Fe s e.1 e.2 k) * Z (linkE Fe (e,k))

lemma cover_plaq (s : Bool) (Z : C × Lien (big n.val r) → S.El) (y : Site n) (i j : Axis) (hij : i < j) (k : Om) :
    priceZ (twist (seam n (holo s t)) (y,⟨(i,j),hij⟩)) (coverPlaq (seam n (holo s t)) (spread Fe s Z) (y,⟨(i,j),hij⟩) k) =
      S.price ((if kap s i j = true ∧ (idx Fe (y,k)).2 i = 0 ∧ (idx Fe (y,k)).2 j = 0 then negOne else 1) *
        plaq (fun l => Z ((idx Fe (y,k)).1, l)) (idx Fe (y,k)).2 i j) := by
  have htw : twist (seam n (holo s t)) (y,⟨(i,j),hij⟩) = 1 ∨ twist (seam n (holo s t)) (y,⟨(i,j),hij⟩) = -1 := by
    unfold twist; rcases sg_or (seam n (holo s t) (y,i)) (seam n (holo s t) (y + step i, j)) with h | h <;>
      rcases sg_or (seam n (holo s t) (y,j)) (seam n (holo s t) (y + step j, i)) with h' | h' <;> simp [h, h']
  have hp : coverPlaq (seam n (holo s t)) (spread Fe s Z) (y,⟨(i,j),hij⟩) k =
      el (eta Fe s y i k * eta Fe s (y + step i) j (k - (seam n (holo s t) (y,i)).1) *
        eta Fe s (y + step j) i (k - (seam n (holo s t) (y,j)).1) * eta Fe s y j k) *
        plaq (fun l => Z ((idx Fe (y,k)).1, l)) (idx Fe (y,k)).2 i j := by
    unfold coverPlaq spread
    rw [el_four _ _ _ _ (eta_or ..) (eta_or ..) (eta_or ..) (eta_or ..)]
    simp only [linkE_apply, idx_step]
    rfl
  have h4 : (eta Fe s y i k * eta Fe s (y + step i) j (k - (seam n (holo s t) (y,i)).1) *
        eta Fe s (y + step j) i (k - (seam n (holo s t) (y,j)).1) * eta Fe s y j k) = 1 ∨
      (eta Fe s y i k * eta Fe s (y + step i) j (k - (seam n (holo s t) (y,i)).1) *
        eta Fe s (y + step j) i (k - (seam n (holo s t) (y,j)).1) * eta Fe s y j k) = -1 := by
    rcases eta_or Fe s y i k with a | a <;> rcases eta_or Fe s (y + step i) j (k - (seam n (holo s t) (y,i)).1) with b | b <;>
      rcases eta_or Fe s (y + step j) i (k - (seam n (holo s t) (y,j)).1) with c | c <;>
        rcases eta_or Fe s y j k with d | d <;> simp [a, b, c, d]
  rw [hp, priceZ_el htw, ← mul_assoc, el_mul htw h4, eta_face Fe s y i j hij k]
  congr 2
  split <;> simp [el]

lemma prod_planes (f : Fin 4 → Fin 4 → ℝ) : (∏ i, ∏ j, if i < j then f i j else 1) = ∏ q : PlaqAxes, f q.val.1 q.val.2 := by
  calc
    _ = ∏ x : Fin 4 × Fin 4, (if x.1 < x.2 then f x.1 x.2 else 1) :=
      (Fintype.prod_prod_type (fun x : Fin 4 × Fin 4 => if x.1 < x.2 then f x.1 x.2 else (1:ℝ))).symm
    _ = ∏ x ∈ Finset.univ.filter (fun x : Fin 4 × Fin 4 => x.1 < x.2), f x.1 x.2 := (Finset.prod_filter _ _).symm
    _ = _ := Finset.prod_subtype _ (by simp) _

/-- The weight of the covering is the product of the weights of the components. -/
lemma weight_split (s : Bool) (β : ℝ) (Z : C × Lien (big n.val r) → S.El) :
    Real.exp (-β * coverEnergy (seam n (holo s t)) (spread Fe s Z)) =
      ∏ c, dens (wt β) negOne (kap s) (fun l => Z (c,l)) := by
  unfold coverEnergy dens
  simp only [prod_planes]
  let G : C × PlanLean2.Site (big n.val r) → ℝ := fun p => ∏ q : PlaqAxes,
    wt β ((if kap s q.val.1 q.val.2 = true ∧ p.2 q.val.1 = 0 ∧ p.2 q.val.2 = 0 then negOne else 1) *
      plaq (fun l => Z (p.1,l)) p.2 q.val.1 q.val.2)
  have hR : (∏ c, ∏ Y : PlanLean2.Site (big n.val r), G (c,Y)) = ∏ p : Site n × Om, G (idx Fe p) := by
    rw [← Fintype.prod_prod_type G]
    exact ((Equiv.ofBijective (idx (n := n) Fe) (idx_bij Fe)).prod_comp G).symm
  change _ = ∏ c, ∏ Y : PlanLean2.Site (big n.val r), G (c,Y)
  rw [hR, Fintype.prod_prod_type]
  rw [Finset.mul_sum, Real.exp_sum]
  have hL : (∏ p : Face (Per n), Real.exp (-β * ∑ k, priceZ (twist (seam n (holo s t)) p) (coverPlaq (seam n (holo s t)) (spread Fe s Z) p k))) =
      ∏ y : Site n, ∏ q : PlaqAxes, ∏ k : Om, Real.exp (-β * priceZ (twist (seam n (holo s t)) (y,q)) (coverPlaq (seam n (holo s t)) (spread Fe s Z) (y,q) k)) := by
    rw [Fintype.prod_prod_type]
    refine Finset.prod_congr rfl fun y _ => Finset.prod_congr rfl fun q _ => ?_
    rw [Finset.mul_sum, Real.exp_sum]
  rw [hL]
  refine Finset.prod_congr rfl fun y _ => ?_
  rw [Finset.prod_comm]
  refine Finset.prod_congr rfl fun k _ => Finset.prod_congr rfl fun q _ => ?_
  obtain ⟨⟨i,j⟩,hij⟩ := q
  rw [cover_plaq Fe s Z y i j hij k]; rfl
end YM.Copies
