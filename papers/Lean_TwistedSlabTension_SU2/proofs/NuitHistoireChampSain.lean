/- Adapted from YM.Copies.L7.ChampSain for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import YM.Copies.L7.Vide.CheckLandau
import NuitHistoireChampCarte
import YM.Copies.Contrat

/-!
Connecting the gauge chart for the first flux to Sain. We adapt the cost calculation in Flux to the first flux and both widths.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre

open MeasureTheory IsolatedVacuum ChartRepresentation
open YM.Lattice YM.RG YM.Wilson
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius Quaternion Fin.CommRing

local instance : MeasurableSpace ℍ[ℝ] := borel _
local instance : BorelSpace ℍ[ℝ] := ⟨rfl⟩

variable {T : Box} {b m : ℕ} [∀ i, NeZero (side T b m i)]

abbrev goodT (T : Box) (b m : ℕ) [∀ i, NeZero (side T b m i)] (ρ : ℝ) :
    Set (ChampT T b m) := matrixT ⁻¹' Sain false (side T b m) ρ

theorem readPlaqT (U : ChampT T b m) (x : SiteT T b m) (i j : Dir) :
    plaquette (videReadT U) (videEquivT T b m x) i j =
      (isoSU2.symm (plaq (matrixT U) (offsetT T b m x) i j) : ℍ[ℝ]) := by
  rw [plaquette, ← videEquivT_step, ← videEquivT_step, plaq, ← offsetT_step, ← offsetT_step]
  have he (y) (k) : isoSU2.symm (matrixT U (offsetT T b m y, k)) = U (y,k) := by
    rw [matrixT_apply]
    exact MulEquiv.symm_apply_apply _ _
  simp only [videReadT_apply, map_mul, map_inv, he]
  rfl

private theorem suPriceT (u : S.El) : S.price u = 1 - (isoSU2.symm u : ℍ[ℝ]).re := by
  have ht := chartToSU2_trace (isoSU2.symm u)
  change (isoSU2 (isoSU2.symm u)).val.val.trace.re / 2 =
    (isoSU2.symm u : ℍ[ℝ]).re at ht
  rw [MulEquiv.apply_symm_apply] at ht
  rw [← ht]
  change 1 - u.val.val.trace.re / ((2:ℕ):ℝ) = _
  norm_num; rfl

private theorem suPriceNegT (u : S.El) :
    S.price (negOne*u) = 1 - (-1:ℝ)*(isoSU2.symm u : ℍ[ℝ]).re := by
  have h := suPriceT u
  change 1 - u.val.val.trace.re / ((2:ℕ):ℝ) = _ at h
  change 1 - ((-1:Matrix (Fin (S.n + 1)) (Fin (S.n + 1)) ℂ)*u.val.val).trace.re /
    ((2:ℕ):ℝ) = _
  rw [Matrix.neg_mul, Matrix.one_mul, Matrix.trace_neg, Complex.neg_re]
  linarith

private theorem offsetSign0T (x : SiteT T b m) :
    offsetT T b m x 0 = 0 ↔ (videEquivT T b m x).1 = -1 := by
  rw [eq_neg_iff_add_eq_zero]
  rfl

private theorem offsetSign1T (x : SiteT T b m) :
    offsetT T b m x 1 = 0 ↔ (videEquivT T b m x).2.1 = -1 := by
  rw [eq_neg_iff_add_eq_zero]
  rfl

theorem suPriceFluxT (x : SiteT T b m) (i j : Dir) (hij : i < j) (u : S.El) :
    S.price (coin false (offsetT T b m x) i j * u) =
      1 - fluxSign 0 (videEquivT T b m x) i j * (isoSU2.symm u : ℍ[ℝ]).re := by
  by_cases ha : i = 0 ∧ j = 1
  · rcases ha with ⟨rfl,rfl⟩
    rw [coin, fluxSign]
    by_cases h : (videEquivT T b m x).1 = -1 ∧ (videEquivT T b m x).2.1 = -1
    · rw [if_pos ⟨rfl,(offsetSign0T x).mpr h.1,(offsetSign1T x).mpr h.2⟩,
          if_pos ⟨rfl,rfl,h.1,h.2⟩]
      exact suPriceNegT u
    · rw [if_neg (fun p => h ⟨(offsetSign0T x).mp p.2.1,(offsetSign1T x).mp p.2.2⟩),
          if_neg (fun p => h p.2.2), if_neg (fun p => (by decide : (0:Fin 2) ≠ 1) p.1),
          one_mul, one_mul]
      exact suPriceT u
  have hk : kap false i j = false := by
    revert hij ha
    fin_cases i <;> fin_cases j <;> decide
  rw [coin, if_neg (fun p => Bool.false_ne_true (hk.symm.trans p.1)), fluxSign,
      if_neg (fun p => ha ⟨p.1,p.2.1⟩), if_neg (fun p => (by decide : (0:Fin 2) ≠ 1) p.1),
      one_mul, one_mul]
  exact suPriceT u

theorem oneFaceT {U : ChampT T b m} {ρ : ℝ} (h : U ∈ goodT T b m ρ)
    (x : VideSiteT T b m) (i j : Dir) (hij : i < j) :
    1 - (fluxSign 0 x i j • plaquette (videReadT U) x i j).re ≤ ρ^2/2 := by
  obtain ⟨y,rfl⟩ := (videEquivT T b m).surjective x
  rw [readPlaqT, Quaternion.re_smul, smul_eq_mul, ← suPriceFluxT y i j hij]
  have hc : S.chord (coin false (offsetT T b m y) i j *
    plaq (G := S.El) (matrixT U) (offsetT T b m y) i j) ≤ ρ := h (offsetT T b m y) ⟨(i,j),hij⟩
  have hh := pow_le_pow_left₀ (S.chord_nonneg _) hc 2
  rw [S.chord_price] at hh
  exact (le_div_iff₀' (by norm_num : (0 : ℝ) < 2)).mpr hh


section Control
variable [NeZero b] [NeZero (m*b)] [NeZero (widthT T b m)]

theorem action_upperT {U : ChampT T b m} {ρ : ℝ} (h : U ∈ goodT T b m ρ) :
    action 0 (videReadT U) ≤ 3 * (vol T b m : ℝ) * ρ ^ 2 := by
  have hc : Fintype.card (VideSiteT T b m) = vol T b m :=
    (Fintype.card_congr (videEquivT T b m)).symm.trans (card_siteT T b m)
  have he : ∑ i : Fin 4, (Finset.Ioi i).card = 6 := by decide
  calc
    _ ≤ ∑ _x : VideSiteT T b m, ∑ i : Fin 4, ∑ _j ∈ Finset.Ioi i, ρ ^ 2 / 2 :=
      Finset.sum_le_sum fun x _ => Finset.sum_le_sum fun i _ =>
        Finset.sum_le_sum fun j hj => oneFaceT h x i j (Finset.mem_Ioi.mp hj)
    _ = _ := by
      simp only [Finset.sum_const, nsmul_eq_mul, ← Finset.sum_mul, ← Nat.cast_sum,
        he, Finset.card_univ, hc]
      push_cast
      ring

theorem goodT_representable
    (h₃ : b ≤ m*b) (h₄ : b ≤ widthT T b m)
    {R ρ : ℝ} (hR : 0 ≤ R) (hR' : R ≤ 1)
    (hact : 3 * (vol T b m : ℝ) * ρ ^ 2 ≤ 1 / 10 ^ 5)
    (hbound : (b : ℝ) ^ 2 * (3 * (vol T b m : ℝ) * ρ ^ 2) ≤ (R / 4) ^ 2) :
    representableT R (goodT T b m ρ) :=
  representable_of_landauT small_action_landau_gauge h₃ h₄ hR hR'
    (fun _ hu => (action_upperT hu).trans hact)
    (fun _ hu => (mul_le_mul_of_nonneg_left (action_upperT hu) (sq_nonneg _)).trans hbound)

end Control

section Domain

variable {L : Fin 4 → ℕ} [∀ i, NeZero (L i)] {s : Bool}

theorem measurableSet_sainT (ρ : ℝ) : MeasurableSet (Sain s L ρ) := by
  unfold Sain
  simp only [Set.setOf_forall]
  refine MeasurableSet.iInter fun Y => MeasurableSet.iInter fun q =>
    measurableSet_le ?_ measurable_const
  apply Continuous.measurable
  refine S.continuous_chord.comp ?_
  unfold plaq
  fun_prop

theorem measurable_ligneT (row : Rangs) (σ : Signed) (z : Cover) (q : PlaqAxes) :
    Measurable fun U : Lien L → S.El => ligne row σ (relief s L U) z q := by
  let V := fun U : Lien L → S.El => pull σ 0 (Lattice.translate z (relief s L U))
  have hv : Continuous V := by
    refine continuous_pi fun e => ?_
    simp only [V, pull, Step.read, Lattice.translate, relief]
    split <;> fun_prop
  unfold ligne
  apply Measurable.tsum
  intro i
  exact ((((row q i).2.cont (G := S)).comp hv).const_smul ((row q i).1)).measurable

theorem measurable_formeT (c : ℝ) (row : Rangs) : Measurable (forme c row s L) := by
  unfold forme
  refine Finset.measurable_sum _ fun Y _ => Finset.measurable_sum _ fun q _ =>
    (measurable_const.mul ?_).add (measurable_const.mul ?_)
  · apply Continuous.measurable
    refine S.continuous_price.comp ?_
    unfold plaq
    fun_prop
  · exact Finset.measurable_sum _ fun σ _ => (measurable_ligneT row σ _ _).norm.pow_const _

theorem forme_nonnegT {c : ℝ} (hc : 0 ≤ c) (row : Rangs) (U : Lien L → S.El) :
    0 ≤ forme c row s L U :=
  Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => add_nonneg
    (mul_nonneg hc (S.price_range _).1)
    (mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ => sq_nonneg _))

end Domain


private theorem unit_normT {q : ℍ[ℝ]} (h : ‖q‖ = 1) : q ∈ unitary ℍ[ℝ] := by
  refine Unitary.mem_iff.mpr ⟨?_, ?_⟩
  · rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, h]; norm_num
  · rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, h]; norm_num

local instance : CompactSpace ChartGroup := by
  have he : (unitary ℍ[ℝ] : Set ℍ[ℝ]) = Metric.sphere 0 1 := by
    ext q
    rw [mem_sphere_zero_iff_norm]
    exact ⟨fun h => chartGroup_norm ⟨q, h⟩, unit_normT⟩
  apply isCompact_iff_compactSpace.mp
  rw [he]
  exact isCompact_sphere _ _

def haarT : Measure ChartGroup :=
  Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts ChartGroup)

instance haarT_isHaar : haarT.IsHaarMeasure := by unfold haarT; infer_instance

instance haarT_isProbability : IsProbabilityMeasure haarT where
  measure_univ := Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts ChartGroup))

instance haarT_rightInv : haarT.IsMulRightInvariant := by
  constructor
  intro u
  apply Eq.symm
  refine (Measure.haarMeasure_eq_iff (⊤ : TopologicalSpace.PositiveCompacts ChartGroup) _).2 ?_
  change (Measure.map _ haarT) Set.univ = 1
  rw [Measure.map_apply (measurable_mul_const u) MeasurableSet.univ]
  simp

def actionT (c : ℝ) (row : Rangs) (U : ChampT T b m) :=
  forme c row false (side T b m) (matrixT U)


theorem matrixT_preservesHaar :
    MeasurePreserving (show ChampT T b m → (Lien (side T b m) → S.El) from matrixT) (prodHaarT haarT _)
      (Measure.pi fun _ => S.probHaar) :=
  @matrixT_preserving T b m haarT _ _ _ S.probHaar S.probHaar_isHaar
    S.probHaar_isProbability

theorem measurableSet_goodT (ρ : ℝ) : MeasurableSet (goodT T b m ρ) :=
  (matrixT_preservesHaar (T := T) (b := b) (m := m)).measurable
    (measurableSet_sainT (s := false) (L := side T b m) ρ)

theorem measurable_actionT (c : ℝ) (row : Rangs) :
    Measurable (actionT (T := T) (b := b) (m := m) c row) :=
  (measurable_formeT (s := false) (L := side T b m) c row).comp
    (matrixT_preservesHaar (T := T) (b := b) (m := m)).measurable

theorem integrale_eqT (c β ρ : ℝ) (row : Rangs) :
    integrale β c row false (side T b m) ρ =
      ∫ U in goodT T b m ρ, Real.exp (-(β * actionT c row U)) ∂prodHaarT haarT _ := by
  let F := fun U => Real.exp (-(β * forme c row false (side T b m) U))
  have hF : Measurable F := by
    have hm := measurable_formeT (s := false) (L := side T b m) c row
    unfold F
    fun_prop
  unfold integrale
  simp_rw [neg_mul]
  exact @matrixIntegralT T b m haarT _ _ _ S.probHaar S.probHaar_isHaar
    S.probHaar_isProbability (Sain false (side T b m) ρ) (measurableSet_sainT ρ) F hF


/-- Numerical Laplace conditions for the region of radius ρ. These conditions assume no comparison of integrals. -/
structure LaplaceWindowT (T : Box) (b m : ℕ) (β ρ P R H η d κ C : ℝ) : Prop where
  beta : 2 ≤ β
  diameter : 0 < P
  size : ∀ i, (side T b m i : ℝ) ≤ P
  hsmall : H ^ 2 ≤ 1 / 2
  rpos : 0 < R
  order : R ≤ H
  exterior : 8 * P ^ 2 * R ^ 2 ≤ H ^ 2
  separation : P * R < 1
  radius : 0 ≤ ρ
  inclusion : ρ / 8 ≤ R / 4
  wilson : 3 * (vol T b m : ℝ) * ρ ^ 2 ≤ 1 / 10 ^ 5
  landau : (b : ℝ) ^ 2 * (3 * (vol T b m : ℝ) * ρ ^ 2) ≤ (R / 4) ^ 2
  lower : 1 / 2 ≤ Real.exp (-η)
  left : Real.exp (-η) ≤ (1 - gaugeDelta (3 * vol T b m) β H P) *
    Real.exp (-(gaugeEta β H))
  right : Real.exp (gaugeEta β H) + gaugeEpsilon (vol T b m) β H P R ≤ Real.exp η
  coercive : 0 < κ
  bounded : 0 < C
  tail : tailT (12 * vol T b m) β κ (ρ / 8) ≤ 1 / 10000
  loss : lossT β R η d ≤ 1 / 5000
  remainder : 2 * Real.exp (-(15 * β * R ^ 2 / 32)) ≤ (1/10000 : ℝ) *
    (((2 * Real.pi ^ 2)⁻¹) ^ (4 * vol T b m) *
      (Real.sqrt (Real.pi / (β * C))) ^ (12 * vol T b m))

omit [∀ i, NeZero (side T b m i)] in
theorem card_areteT :
    Fintype.card (AreteT T b m) = 4 * vol T b m := by
  rw [Fintype.card_prod, card_siteT, Fintype.card_fin, mul_comm]

omit [∀ i, NeZero (side T b m i)] in
theorem dim_tangent1T : Module.finrank ℝ (Tangent1T T b m) = 12 * vol T b m := by
  rw [chartSpace_dim, card_areteT]
  ring


set_option maxHeartbeats 650000 in
theorem laplace_integraleT
    [NeZero b] [NeZero (m*b)] [NeZero (widthT T b m)]
    (h₃ : b ≤ m*b) (h₄ : b ≤ widthT T b m)
    {β ρ P R H η d κ C c : ℝ} (win : LaplaceWindowT T b m β ρ P R H η d κ C)
    (hc : 0 ≤ c) {row : Rangs}
    (hs : ∀ g U, actT g U ∈ goodT T b m ρ ↔ U ∈ goodT T b m ρ)
    (hzD : ∀ j U, U * seamT T b m j ∈ goodT T b m ρ ↔ U ∈ goodT T b m ρ)
    (hi : ∀ g (U : ChampT T b m), actionT c row (actT g U) = actionT c row U)
    (hzf : ∀ j (U : ChampT T b m), actionT c row (U * seamT T b m j) = actionT c row U)
    (hsub : ∀ a, ‖a‖ ≤ ρ/8 → nearT (magneticT T b m) a ∈ goodT T b m ρ)
    {q : Tangent1T T b m → ℝ} (hq : Measurable q)
    (hd : ∀ a, ‖a‖ ≤ R → |actionT c row (nearT (magneticT T b m) a) - q a| ≤ d)
    (hm : ∀ (c : ℝ) a, q (c • a) = c ^ 2 * q a)
    (hql : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a) (hqu : ∀ a, modelT q a ≤ C * ‖a‖ ^ 2) :
    let G := 4 * refT β (gaugeB_T T b m β) q
    (1 - 1 / 1000 : ℝ) * G ≤ integrale β c row false (side T b m) ρ ∧
      integrale β c row false (side T b m) ρ ≤ (1 + 1 / 1000 : ℝ) * G := by
  have hβ : 0 < β := lt_of_lt_of_le (by norm_num) win.beta
  have hl := win.left
  have hu := win.right
  rw [← card_siteT] at hl hu
  have hR : R ≤ 1 := by nlinarith [win.order, win.hsmall]
  have hrep := goodT_representable h₃ h₄ win.rpos.le hR win.wilson win.landau
  have hg (g) : actT g ⁻¹' goodT T b m ρ = goodT T b m ρ := Set.ext (hs g)
  have he := laplaceT haarT win.beta win.diameter win.hsmall win.order win.exterior win.size
    win.separation win.rpos (div_nonneg win.radius (by norm_num)) win.inclusion win.lower hl hu
    (measurableSet_goodT ρ) hg hrep hsub (measurable_actionT c row)
    (fun U => forme_nonnegT (s := false) (L := side T b m) hc row (matrixT U))
    (fun g U _ => hi g U) hzD hzf hq hd hm win.coercive win.bounded hql hqu
  have hB := (fieldNormalizerT haarT (magneticT T b m) adjoint_magneticT win.beta
    win.diameter win.hsmall win.order win.exterior win.size (derivativeT_spectral win.size)
    hl hu).1
  have hG : 0 ≤ refT β (gaugeB_T T b m β) q := by
    rw [refT_eq]
    exact div_nonneg (mul_nonneg (by positivity)
      (modelT_mass hβ win.coercive win.bounded hq hql hqu).1.le) hB.le
  have hE := exterior_relativeT (R := R) hβ win.coercive win.bounded hB hq hql hqu
    (by rw [card_areteT, dim_tangent1T]; exact win.remainder)
  dsimp only
  rw [integrale_eqT]
  exact laplace_slackT hG (by rw [dim_tangent1T]; exact win.tail) win.loss hE he

end YM.Copies.L7.Carre

#print axioms YM.Copies.L7.Carre.goodT_representable

#print axioms YM.Copies.L7.Carre.integrale_eqT
#print axioms YM.Copies.L7.Carre.laplace_integraleT
