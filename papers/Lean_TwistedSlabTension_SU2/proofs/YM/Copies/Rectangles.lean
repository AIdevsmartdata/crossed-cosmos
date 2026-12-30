import YM.Copies.Orbites
import YM.Copies.Familles
import YM.Copies.Chiffres

/-!
# NEW FILE. The covering formula for rectangular boxes, without flux

Let the translations `a μ` of the copies along the four axes generate a rectangular lattice: the copies are
`(∏ μ, ℤ/r μ) × C`, and the translation by `a μ` lowers the coordinate `μ` by one (`Nappe`). Then the integral of the
Wilson weight of the copies theory over the sector with these holonomies is a constant, which does not depend on the
sector, times the power `|C|` of the SU(2) partition function of the box with sides `r μ * n`, at the coupling `β/|Ω|`.
No sign appears.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson Function Set MeasureTheory
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators Topology

variable {Ω : Type} [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

/-- Rectangular sheets. -/
structure Nappe (a : Axis → Ω) (r : Axis → ℕ) (C : Type) where
  ψ : ((μ : Axis) → ZMod (r μ)) × C ≃ Ω
  shift : ∀ j c μ, ψ (j - Pi.single μ 1, c) = ψ (j,c) - a μ

/-- Holonomies made of translations of the copies only. -/
def transl (a : Axis → Ω) : Axis → Fin3 Ω := fun μ => (a μ, 0, 0)

variable {n : Side} {a : Axis → Ω} {r : Axis → ℕ} [∀ μ, NeZero (r μ)] {C : Type} [Fintype C] (Na : Nappe a r C)

abbrev longs (n : Side) (r : Axis → ℕ) : Fin 4 → ℕ := fun μ => r μ * n.val

instance side_ne' (n : Side) : NeZero n.val := ⟨n.property.ne'⟩
instance longs_ne (n : Side) (μ : Fin 4) : NeZero (longs n r μ) := ⟨Nat.mul_ne_zero (NeZero.ne _) (NeZero.ne _)⟩

def place (p : Site n × Ω) : C × PlanLean2.Site (longs n r) :=
  ((Na.ψ.symm p.2).2, fun μ => dig n.val (r μ) (p.1 μ, (Na.ψ.symm p.2).1 μ))

lemma place_bij : Bijective (place (n := n) Na) := by
  have hinj : Injective (place (n := n) Na) := by
    rintro ⟨y,k⟩ ⟨y',k'⟩ h
    have h1 : (Na.ψ.symm k).2 = (Na.ψ.symm k').2 := congr_arg Prod.fst h
    have h2 (μ : Axis) : (y μ, (Na.ψ.symm k).1 μ) = (y' μ, (Na.ψ.symm k').1 μ) := dig_inj (congr_fun (congr_arg Prod.snd h) μ)
    have hy : y = y' := funext fun μ => congr_arg Prod.fst (h2 μ)
    have hk : k = k' := Na.ψ.symm.injective (Prod.ext (funext fun μ => congr_arg Prod.snd (h2 μ)) h1)
    rw [hy, hk]
  refine (Fintype.bijective_iff_injective_and_card _).mpr ⟨hinj, ?_⟩
  have hc : Fintype.card Ω = (∏ μ, r μ) * Fintype.card C := by
    have := Fintype.card_congr Na.ψ
    rw [Fintype.card_prod, Fintype.card_pi] at this
    simp only [ZMod.card] at this
    exact this.symm
  have hs : Fintype.card (PlanLean2.Site (longs n r)) = (∏ μ, r μ) * n.val ^ 4 := by
    unfold PlanLean2.Site
    rw [Fintype.card_pi]
    simp only [ZMod.card, Finset.prod_mul_distrib, Finset.prod_const, Finset.card_univ, Fintype.card_fin]
  rw [Fintype.card_prod, Fintype.card_prod, hs, hc, site_card]; ring

lemma seam_transl (y : Site n) (μ : Axis) : (seam n (transl a) (y,μ)).1 = if y μ = -1 then a μ else 0 := by
  unfold seam transl; split <;> rfl

/-- Crossing a link is one step in the box. -/
lemma place_step (y : Site n) (μ : Axis) (k : Ω) :
    place Na (y + step μ, k - (seam n (transl a) (y,μ)).1) = ((place Na (y,k)).1, (place Na (y,k)).2 + Pi.single μ 1) := by
  obtain ⟨⟨j,c⟩,rfl⟩ := Na.ψ.surjective k
  have hsh : Na.ψ.symm (Na.ψ (j,c) - (seam n (transl a) (y,μ)).1) = (if y μ = -1 then j - Pi.single μ 1 else j, c) := by
    rw [seam_transl]; split
    · rw [← Na.shift, Equiv.symm_apply_apply]
    · rw [sub_zero, Equiv.symm_apply_apply]
  unfold place; dsimp only
  rw [hsh, Equiv.symm_apply_apply]
  refine Prod.ext rfl (funext fun ν => ?_)
  by_cases hν : ν = μ
  · subst hν
    have h1 : (y + step ν : Site n) ν = y ν + 1 := by simp [step_apply]
    have h2 : (if y ν = -1 then j - Pi.single ν 1 else j) ν = if y ν = -1 then j ν - 1 else j ν := by split <;> simp
    change dig n.val (r ν) ((y + step ν : Site n) ν, (if y ν = -1 then j - Pi.single ν 1 else j) ν) = dig n.val (r ν) (y ν, j ν) + (Pi.single ν 1 : PlanLean2.Site (longs n r)) ν
    rw [h1, h2, dig_step, Pi.single_eq_same]
  · have h1 : (y + step μ : Site n) ν = y ν := by simp [step_apply, hν]
    have h2 : (if y μ = -1 then j - Pi.single μ 1 else j) ν = j ν := by split <;> simp [Pi.single_eq_of_ne hν]
    change dig n.val (r ν) ((y + step μ : Site n) ν, (if y μ = -1 then j - Pi.single μ 1 else j) ν) = dig n.val (r ν) (y ν, j ν) + (Pi.single μ 1 : PlanLean2.Site (longs n r)) ν
    rw [h1, h2, Pi.single_eq_of_ne hν, add_zero]

lemma twist_transl (p : Face (Per n)) : twist (seam n (transl a)) p = 1 := by
  have h (e : Edge (Site n)) : (seam n (transl a) e).2 = (0,0) := by unfold seam transl; split <;> rfl
  have h2 (b b' : Fin3 Ω) (hb : b.2 = (0,0)) : sg b b' = 1 := by unfold sg; rw [hb]; exact sgn_zero _
  unfold twist; rw [h2 _ _ (h _), h2 _ _ (h _), one_mul]

def linkN : (Edge (Site n) × Ω) ≃ (C × Lien (longs n r)) :=
  let e := Equiv.ofBijective (place (n := n) Na) (place_bij Na)
  { toFun := fun p => ((e (p.1.1,p.2)).1, ((e (p.1.1,p.2)).2, p.1.2))
    invFun := fun q => (((e.symm (q.1,q.2.1)).1, q.2.2), (e.symm (q.1,q.2.1)).2)
    left_inv := by rintro ⟨⟨y,μ⟩,k⟩; simp
    right_inv := by rintro ⟨c,⟨Y,μ⟩⟩; simp }

lemma linkN_apply (y : Site n) (μ : Axis) (k : Ω) :
    linkN Na ((y,μ),k) = ((place Na (y,k)).1, ((place Na (y,k)).2, μ)) := rfl

/-- The weight of a box without flux. -/
def boxW (β : ℝ) (L : Fin 4 → ℕ) [∀ i, NeZero (L i)] : ℝ := Zt (wt β) (1 : S.El) (fun _ _ => false) L

lemma cover_plaqN (Z : C × Lien (longs n r) → S.El) (y : Site n) (q : PlaqAxes) (k : Ω) :
    priceZ (twist (seam n (transl a)) (y,q)) (coverPlaq (seam n (transl a)) (fun e k => Z (linkN Na (e,k))) (y,q) k) =
      S.price ((if (false = true ∧ (place Na (y,k)).2 q.val.1 = 0 ∧ (place Na (y,k)).2 q.val.2 = 0) then 1 else 1) *
        plaq (fun l => Z ((place Na (y,k)).1, l)) (place Na (y,k)).2 q.val.1 q.val.2) := by
  rw [twist_transl, priceZ_one, ite_self, one_mul]
  congr 1
  unfold coverPlaq
  simp only [linkN_apply, place_step]
  rfl

lemma prod_planes' (f : Fin 4 → Fin 4 → ℝ) : (∏ i, ∏ j, if i < j then f i j else 1) = ∏ q : PlaqAxes, f q.val.1 q.val.2 := by
  calc
    _ = ∏ x : Fin 4 × Fin 4, (if x.1 < x.2 then f x.1 x.2 else 1) :=
      (Fintype.prod_prod_type (fun x : Fin 4 × Fin 4 => if x.1 < x.2 then f x.1 x.2 else (1:ℝ))).symm
    _ = ∏ x ∈ Finset.univ.filter (fun x : Fin 4 × Fin 4 => x.1 < x.2), f x.1 x.2 := (Finset.prod_filter _ _).symm
    _ = _ := Finset.prod_subtype _ (by simp) _

lemma weight_splitN (β : ℝ) (Z : C × Lien (longs n r) → S.El) :
    Real.exp (-β * coverEnergy (seam n (transl a)) (fun e k => Z (linkN Na (e,k)))) =
      ∏ c, dens (wt β) (1 : S.El) (fun _ _ => false) (fun l => Z (c,l)) := by
  unfold coverEnergy dens
  simp only [prod_planes']
  let G : C × PlanLean2.Site (longs n r) → ℝ := fun p => ∏ q : PlaqAxes,
    wt β ((if (false = true ∧ p.2 q.val.1 = 0 ∧ p.2 q.val.2 = 0) then 1 else 1) *
      plaq (fun l => Z (p.1,l)) p.2 q.val.1 q.val.2)
  have hR : (∏ c, ∏ Y : PlanLean2.Site (longs n r), G (c,Y)) = ∏ p : Site n × Ω, G (place Na p) := by
    rw [← Fintype.prod_prod_type G]
    exact ((Equiv.ofBijective (place (n := n) Na) (place_bij Na)).prod_comp G).symm
  change _ = ∏ c, ∏ Y : PlanLean2.Site (longs n r), G (c,Y)
  rw [hR, Fintype.prod_prod_type, Finset.mul_sum, Real.exp_sum, Fintype.prod_prod_type]
  refine Finset.prod_congr rfl fun y _ => ?_
  have hL (q : PlaqAxes) : Real.exp (-β * ∑ k, priceZ (twist (seam n (transl a)) (y,q)) (coverPlaq (seam n (transl a)) (fun e k => Z (linkN Na (e,k))) (y,q) k)) =
      ∏ k : Ω, Real.exp (-β * priceZ (twist (seam n (transl a)) (y,q)) (coverPlaq (seam n (transl a)) (fun e k => Z (linkN Na (e,k))) (y,q) k)) := by
    rw [Finset.mul_sum, Real.exp_sum]
  rw [Finset.prod_congr rfl fun q _ => hL q, Finset.prod_comm]
  refine Finset.prod_congr rfl fun k _ => Finset.prod_congr rfl fun q _ => ?_
  rw [cover_plaqN Na Z y q k]; rfl

/-! ### Measures -/

variable (Ω) in
lemma haarE_eq (n : Side) : haarE Ω n = (massK Ω ^ Fintype.card (Edge (Site n))) • Measure.pi fun _ : Edge (Site n) => haarΩ Ω := by
  unfold haarE
  refine Measure.pi_eq fun t _ => ?_
  rw [Measure.smul_apply, Measure.pi_pi]
  simp only [Measure.smul_apply, Finset.prod_const, Finset.card_univ, ENNReal.smul_def, smul_eq_mul, Finset.prod_mul_distrib]
  push_cast; rfl

/-- The SU(2) variables of the copies, seen as the fields of the components. -/
lemma spread_preserving {I J : Type} [Fintype I] [Fintype J] (E : I × Ω ≃ J) :
    MeasurePreserving (fun (Z : J → S.El) (e : I) (k : Ω) => Z (E (e,k))) (Measure.pi fun _ => S.probHaar)
      (Measure.pi fun _ : I => haarΩ Ω) := by
  have h1 := (measurePreserving_piCongrLeft (α := fun _ : J => S.El) (fun _ => S.probHaar) E).symm
  have h2 := mesure_tableau S.probHaar I Ω
  exact h2.comp h1

include Na in
/-- **The covering formula.** -/
theorem rect_cover (β : ℝ) :
    ∫ x, Real.exp (-β * coverEnergy (seam n (transl a)) x) ∂haarE Ω n =
      ((massK Ω : ℝ) ^ Fintype.card (Edge (Site n))) * boxW β (longs n r) ^ Fintype.card C := by
  rw [haarE_eq, integral_smul_nnreal_measure]
  have hsp := spread_preserving (linkN (n := n) Na)
  have hcont : Continuous fun x : Edge (Site n) → Ω → S.El => Real.exp (-β * coverEnergy (seam n (transl a)) x) := by
    refine Real.continuous_exp.comp (continuous_const.mul ?_)
    unfold coverEnergy priceZ coverPlaq
    refine continuous_finsetSum _ fun p _ => continuous_finsetSum _ fun k _ => ?_
    have hc (e : Edge (Site n)) (k : Ω) : Continuous fun x : Edge (Site n) → Ω → S.El => x e k :=
      (continuous_apply k).comp (continuous_apply e)
    have hm : Continuous fun x : Edge (Site n) → Ω → S.El => S.mat (x (p.1, p.2.val.1) k * x (p.1 + step p.2.val.1, p.2.val.2) (k - (seam n (transl a) (p.1, p.2.val.1)).1) *
        (x (p.1 + step p.2.val.2, p.2.val.1) (k - (seam n (transl a) (p.1, p.2.val.2)).1))⁻¹ * (x (p.1, p.2.val.2) k)⁻¹) :=
      S.continuous_mat.comp ((((hc _ _).mul (hc _ _)).mul (hc _ _).inv).mul (hc _ _).inv)
    exact continuous_const.sub ((continuous_const.mul (Complex.continuous_re.comp hm.matrix_trace)).div_const 2)
  rw [← hsp.map_eq, integral_map hsp.measurable.aemeasurable hcont.aestronglyMeasurable]
  simp only [weight_splitN Na]
  have h3 := mesure_tableau S.probHaar C (Lien (longs n r))
  have h4 : ∫ Z : C × Lien (longs n r) → S.El, ∏ c, dens (wt β) (1 : S.El) (fun _ _ => false) (fun l => Z (c,l)) ∂(Measure.pi fun _ => S.probHaar) =
      ∫ X : C → Lien (longs n r) → S.El, ∏ c, dens (wt β) (1 : S.El) (fun _ _ => false) (X c) ∂(Measure.pi fun _ => Measure.pi fun _ => S.probHaar) :=
    h3.integral_comp' (g := fun X : C → Lien (longs n r) → S.El => ∏ c, dens (wt β) (1 : S.El) (fun _ _ => false) (X c))
  rw [h4, integral_fintype_prod_eq_prod (fun _ (X : Lien (longs n r) → S.El) => dens (wt β) (1 : S.El) (fun _ _ => false) X)]
  rw [Finset.prod_const, Finset.card_univ, NNReal.smul_def, smul_eq_mul]
  push_cast
  unfold boxW Zt
  rw [haar_same]
end YM.Copies
