import YM.Copies.BoitesTordues
import YM.Copies.Piece

/-!
Square specialization of Recolle, Boites and BoitesTordues in YM.Copies.
The two long translations vanish. At fixed sheet, translation by one
in each of the four coordinates moves the Wilson stack to the origin.
The third Pauli generator is present on the long axis in both sectors.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators Topology
set_option maxHeartbeats 1500000
variable {n : Side}

abbrev cube (N : ℕ) : Fin 4 → ℕ := fun _ => N

instance cube_pos (n : Side) (i : Fin 4) : NeZero (cube n.val i) := ⟨n.property.ne'⟩

def holo (s : Bool) : Axis → Fin3 Om :=
  ![(0,(1,0),0), (0,0,(1,0)), (0,(0,1),0), (0,0,if s then (0,1) else 0)]

lemma holo_comm (s : Bool) (i j : Axis) (hij : i < j) :
    sg (holo s i) (holo s j) * sg (holo s j) (holo s i) = if kap s i j then -1 else 1 := by
  cases s <;> fin_cases i <;> fin_cases j <;> (first | exact absurd hij (by decide) | rfl)

def idx (p : Site n × Om) : Om × PlanLean2.Site (cube n.val) :=
  (p.2, fun i => p.1 i + 1)

lemma idx_bij : Bijective (idx (n := n)) := by
  have inv : Function.LeftInverse (fun p : Om × PlanLean2.Site (cube n.val) =>
      ((fun i => p.2 i - 1 : Site n), p.1)) (idx (n := n)) := by
    rintro ⟨y,k⟩
    exact Prod.ext (funext fun i => add_sub_cancel_right (y i) _) rfl
  refine ⟨inv.injective, ?_⟩
  rintro ⟨k,Y⟩
  exact ⟨(fun i => Y i - 1,k),Prod.ext rfl (funext fun i => sub_add_cancel (Y i) _)⟩

lemma idx_step (s : Bool) (y : Site n) (μ : Axis) (k : Om) :
    idx (y + step μ, k - (seam n (holo s) (y,μ)).1) =
      ((idx (y,k)).1, (idx (y,k)).2 + Pi.single μ 1) := by
  have ho : (holo s μ).1 = 0 := by fin_cases μ <;> rfl
  have hs : (seam n (holo s) (y,μ)).1 = 0 := by unfold seam; split <;> [exact ho; rfl]
  rw [hs, sub_zero]
  refine Prod.ext rfl (funext fun i => ?_)
  change (y i + (step μ : Site n) i) + 1 = y i + 1 + (Pi.single μ 1 : Site n) i
  rw [step_apply, Pi.single_apply]
  abel

def eta (_s : Bool) (_y : Site n) (_μ : Axis) (_k : Om) : ℤ := 1

lemma eta_or (s : Bool) (y : Site n) (μ : Axis) (k : Om) :
    eta s y μ k = 1 ∨ eta s y μ k = -1 := Or.inl rfl

lemma eta_face (s : Bool) (y : Site n) (i j : Axis) (hij : i < j) (k : Om) :
    twist (seam n (holo s)) (y,⟨(i,j),hij⟩) *
      (eta s y i k * eta s (y + step i) j (k - (seam n (holo s) (y,i)).1) *
        eta s (y + step j) i (k - (seam n (holo s) (y,j)).1) * eta s y j k) =
      if kap s i j = true ∧ (idx (y,k)).2 i = 0 ∧ (idx (y,k)).2 j = 0 then -1 else 1 := by

  have ha (l : Axis) : (idx (y,k)).2 l = 0 ↔ y l = -1 := by
    exact eq_neg_iff_add_eq_zero.symm
  rw [twist_seam _ y i j hij, holo_comm s i j hij]
  simp only [eta, mul_one, ha]
  split_ifs <;> simp_all
/-- Links of the small torus with a copy, and links of the components. -/
def linkE : (Edge (Site n) × Om) ≃ (Om × Lien (cube n.val)) :=
  let e := Equiv.ofBijective (idx (n := n) ) (idx_bij)
  { toFun := fun p => ((e (p.1.1,p.2)).1, ((e (p.1.1,p.2)).2, p.1.2))
    invFun := fun q => (((e.symm (q.1,q.2.1)).1, q.2.2), (e.symm (q.1,q.2.1)).2)
    left_inv := by rintro ⟨⟨y,μ⟩,k⟩; simp
    right_inv := by rintro ⟨c,⟨Y,μ⟩⟩; simp }

lemma linkE_apply (y : Site n) (μ : Axis) (k : Om) :
    linkE ((y,μ),k) = ((idx (y,k)).1, ((idx (y,k)).2, μ)) := rfl

/-- The SU(2) variables of the copies from the fields of the components. -/
def spread (s : Bool) (Z : Om × Lien (cube n.val) → S.El) : Edge (Site n) → Om → S.El :=
  fun e k => el (eta s e.1 e.2 k) * Z (linkE (e,k))

lemma cover_plaq (s : Bool) (Z : Om × Lien (cube n.val) → S.El) (y : Site n) (i j : Axis) (hij : i < j) (k : Om) :
    priceZ (twist (seam n (holo s)) (y,⟨(i,j),hij⟩)) (coverPlaq (seam n (holo s)) (spread s Z) (y,⟨(i,j),hij⟩) k) =
      S.price ((if kap s i j = true ∧ (idx (y,k)).2 i = 0 ∧ (idx (y,k)).2 j = 0 then negOne else 1) *
        plaq (fun l => Z ((idx (y,k)).1, l)) (idx (y,k)).2 i j) := by
  have htw : twist (seam n (holo s)) (y,⟨(i,j),hij⟩) = 1 ∨ twist (seam n (holo s)) (y,⟨(i,j),hij⟩) = -1 := by
    unfold twist; rcases sg_or (seam n (holo s) (y,i)) (seam n (holo s) (y + step i, j)) with h | h <;>
      rcases sg_or (seam n (holo s) (y,j)) (seam n (holo s) (y + step j, i)) with h' | h' <;> simp [h, h']
  have hp : coverPlaq (seam n (holo s)) (spread s Z) (y,⟨(i,j),hij⟩) k =
      el (eta s y i k * eta s (y + step i) j (k - (seam n (holo s) (y,i)).1) *
        eta s (y + step j) i (k - (seam n (holo s) (y,j)).1) * eta s y j k) *
        plaq (fun l => Z ((idx (y,k)).1, l)) (idx (y,k)).2 i j := by
    unfold coverPlaq spread
    rw [el_four _ _ _ _ (eta_or ..) (eta_or ..) (eta_or ..) (eta_or ..)]
    simp only [linkE_apply, idx_step]
    rfl
  have h4 : (eta s y i k * eta s (y + step i) j (k - (seam n (holo s) (y,i)).1) *
        eta s (y + step j) i (k - (seam n (holo s) (y,j)).1) * eta s y j k) = 1 ∨
      (eta s y i k * eta s (y + step i) j (k - (seam n (holo s) (y,i)).1) *
        eta s (y + step j) i (k - (seam n (holo s) (y,j)).1) * eta s y j k) = -1 := by
    rcases eta_or s y i k with a | a <;> rcases eta_or s (y + step i) j (k - (seam n (holo s) (y,i)).1) with b | b <;>
      rcases eta_or s (y + step j) i (k - (seam n (holo s) (y,j)).1) with c | c <;>
        rcases eta_or s y j k with d | d <;> simp [a, b, c, d]
  rw [hp, priceZ_el htw, ← mul_assoc, el_mul htw h4, eta_face s y i j hij k]
  congr 2
  split <;> simp [el]

/-- The weight of the covering is the product of the weights of the components. -/
lemma weight_split (s : Bool) (β : ℝ) (Z : Om × Lien (cube n.val) → S.El) :
    Real.exp (-β * coverEnergy (seam n (holo s)) (spread s Z)) =
      ∏ c, dens (wt β) negOne (kap s) (fun l => Z (c,l)) := by
  unfold coverEnergy dens
  simp only [prod_planes]
  let G : Om × PlanLean2.Site (cube n.val) → ℝ := fun p => ∏ q : PlaqAxes,
    wt β ((if kap s q.val.1 q.val.2 = true ∧ p.2 q.val.1 = 0 ∧ p.2 q.val.2 = 0 then negOne else 1) *
      plaq (fun l => Z (p.1,l)) p.2 q.val.1 q.val.2)
  have hR : (∏ c, ∏ Y : PlanLean2.Site (cube n.val), G (c,Y)) = ∏ p : Site n × Om, G (idx p) := by
    rw [← Fintype.prod_prod_type G]
    exact ((Equiv.ofBijective (idx (n := n) ) (idx_bij)).prod_comp G).symm
  change _ = ∏ c, ∏ Y : PlanLean2.Site (cube n.val), G (c,Y)
  rw [hR, Fintype.prod_prod_type]
  rw [Finset.mul_sum, Real.exp_sum]
  have hL : (∏ p : Face (Per n), Real.exp (-β * ∑ k, priceZ (twist (seam n (holo s)) p) (coverPlaq (seam n (holo s)) (spread s Z) p k))) =
      ∏ y : Site n, ∏ q : PlaqAxes, ∏ k : Om, Real.exp (-β * priceZ (twist (seam n (holo s)) (y,q)) (coverPlaq (seam n (holo s)) (spread s Z) (y,q) k)) := by
    rw [Fintype.prod_prod_type]
    refine Finset.prod_congr rfl fun y _ => Finset.prod_congr rfl fun q _ => ?_
    rw [Finset.mul_sum, Real.exp_sum]
  rw [hL]
  refine Finset.prod_congr rfl fun y _ => ?_
  rw [Finset.prod_comm]
  refine Finset.prod_congr rfl fun k _ => Finset.prod_congr rfl fun q _ => ?_
  obtain ⟨⟨i,j⟩,hij⟩ := q
  rw [cover_plaq s Z y i j hij k]; rfl
lemma spreadE_preserving (s : Bool) : MeasurePreserving (spread (n := n) s) (Measure.pi fun _ => S.probHaar)
    (Measure.pi fun _ : Edge (Site n) => haarΩ Om) := by
  have h1 := spread_preserving (linkE (n := n) )
  have h2 : MeasurePreserving (fun (x : Edge (Site n) → Om → S.El) e k => el (eta s e.1 e.2 k) * x e k)
      (Measure.pi fun _ : Edge (Site n) => haarΩ Om) (Measure.pi fun _ : Edge (Site n) => haarΩ Om) :=
    measurePreserving_pi _ _ fun e => measurePreserving_pi _ _ fun k => measurePreserving_mul_left S.probHaar _
  exact h2.comp h1


/-- **The covering formula with flux.** -/
theorem cover_box (s : Bool) (β : ℝ) :
    ∫ x, Real.exp (-β * coverEnergy (seam n (holo s)) x) ∂haarE Om n =
      ((massK Om : ℝ) ^ Fintype.card (Edge (Site n))) *
        Zt (wt β) negOne (kap s) (cube n.val) ^ Fintype.card Om := by
  rw [haarE_eq, integral_smul_nnreal_measure]
  have hsp := spreadE_preserving (n := n) s
  have hcont : Continuous fun x : Edge (Site n) → Om → S.El => Real.exp (-β * coverEnergy (seam n (holo s)) x) :=
    Real.continuous_exp.comp (continuous_const.mul (coverEnergy_cont _))
  rw [← hsp.map_eq, integral_map hsp.measurable.aemeasurable hcont.aestronglyMeasurable]
  simp only [weight_split s]
  have h3 := mesure_tableau S.probHaar Om (Lien (cube n.val))
  have h4 : ∫ Z : Om × Lien (cube n.val) → S.El, ∏ c, dens (wt β) negOne (kap s) (fun l => Z (c,l)) ∂(Measure.pi fun _ => S.probHaar) =
      ∫ X : Om → Lien (cube n.val) → S.El, ∏ c, dens (wt β) negOne (kap s) (X c) ∂(Measure.pi fun _ => Measure.pi fun _ => S.probHaar) :=
    h3.integral_comp' (g := fun X : Om → Lien (cube n.val) → S.El => ∏ c, dens (wt β) negOne (kap s) (X c))
  rw [h4, integral_fintype_prod_eq_prod (fun _ (X : Lien (cube n.val) → S.El) => dens (wt β) negOne (kap s) X)]
  rw [Finset.prod_const, Finset.card_univ, NNReal.smul_def, smul_eq_mul]
  push_cast
  unfold Zt
  rw [haar_same]

/-! ### The order of the axes -/

lemma cube_sides (N : ℕ) : cube N ∘ axesPerm = sides N N N := by
  funext i; fin_cases i <;> rfl

lemma box_boxZ (n : Side) (s : Bool) (β : ℝ) :
    Zt (wt β) negOne (kap s) (cube n.val) = boxZ β n.val s n.val n.val := by
  have hN : 0 < n.val := n.property
  unfold boxZ; rw [dif_pos ⟨hN,hN,hN⟩]
  haveI h1 := sides_pos hN hN hN
  haveI h2 : ∀ i, NeZero ((cube n.val ∘ axesPerm) i) := by rw [cube_sides]; exact h1
  have h := symetrie_des_axes S.El (wt β) negOne (wt_poids β) negOne_comm negOne_sq 4 axesPerm (kap s)
    (kap_symm s) (cube n.val)
  have hf : (fun i j => kap s (axesPerm i) (axesPerm j)) = flux s :=
    funext fun i => funext fun j => kap_perm s i j
  rw [hf] at h
  rw [← h]
  congr 1
  exact cube_sides n.val

/-- **L1 for the twisted sectors.** -/
theorem prob_box (n : Side) (hn : 2 ≤ n.val) (s : Bool) (β : ℝ) :
    (law (groupe Om) n β).real (Sector n (holo s)) =
      communT n β * boxZ (β/81) n.val s n.val n.val ^ Fintype.card Om := by
  unfold Sector
  rw [law_real β (sec_meas (fibers Om) _), sector_mass (holo s) hn (fun t U => bare_gauge β U t) (bare_integrable β),
    over_cover (seam_flat (holo s)) β]
  have hc : (Fintype.card Om : ℝ) = 81 := by
    have : Fintype.card Om = 81 := by rw [Fintype.card_prod, ZMod.card]
    rw [this]; norm_num
  rw [hc]
  have h := cover_box (n := n) s (β/81)
  simp only [neg_mul] at h ⊢
  rw [h, box_boxZ]; unfold communT; ring

#print axioms prob_box
end YM.Copies.Carre
