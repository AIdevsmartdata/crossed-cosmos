/- Adapted from YM.Copies.L7.ChampCarte for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampPoincare
import YM.Copies.L7.Carte
import YM.Copies.L7.CarteHaar
import YM.Copies.L7.JaugeDouce
import YM.Copies.L7.Laplace
import YM.Copies.L7.Norme
import YM.Copies.L7.Vide.StatementVide

/-!
Links and gauge transformations are unit quaternions. The background K is a field on the fundamental torus. In its chart a link is W(a) K, so its adjoint transport acts on the gauge transformation at the endpoint. The seam runs from the last site to site zero.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre
open MeasureTheory Set
open scoped Quaternion

local instance : MeasurableSpace ℍ[ℝ] := borel _
local instance : BorelSpace ℍ[ℝ] := ⟨rfl⟩

abbrev GaugeT (T : Box) (b m : ℕ) := SiteT T b m → ChartGroup
abbrev Tangent0T (T : Box) (b m : ℕ) := ChartSpace (SiteT T b m)
abbrev Tangent1T (T : Box) (b m : ℕ) := ChartSpace (AreteT T b m)
abbrev prodHaarT (ν : Measure ChartGroup) (I : Type) [Fintype I] :=
  Measure.pi (fun _ : I => ν)

variable {T : Box} {b m : ℕ}
variable (ν : Measure ChartGroup) [ν.IsMulLeftInvariant] [ν.IsMulRightInvariant]
  [IsProbabilityMeasure ν]

section Charts

variable {I : Type} [Fintype I]

theorem chartJac_bounds {H : ℝ} (h : H ^ 2 ≤ 1 / 2)
    (x : ChartSpace I) (hx : x ∈ Metric.closedBall 0 H) :
    1 ≤ chartJac x ∧ chartJac x ≤ Real.exp (H ^ 2) := by
  rw [Metric.mem_closedBall, dist_zero_right] at hx
  have hs := pow_le_pow_left₀ (norm_nonneg _) hx 2
  rw [chartSpace_norm] at hs
  exact _root_.L7.haarProd_bounds (fun i =>
    (Finset.single_le_sum (f := fun j => ‖chartTuple x j‖ ^ 2)
      (fun _ _ => sq_nonneg _) (Finset.mem_univ i)).trans (hs.trans h)) hs

omit [ν.IsMulLeftInvariant] in
theorem prodHaarT_right (u : I → ChartGroup) :
    MeasurePreserving (fun g => g * u) (prodHaarT ν I) (prodHaarT ν I) :=
  measurePreserving_pi _ _ (fun i => measurePreserving_mul_right ν (u i))

omit [ν.IsMulRightInvariant] in
theorem chartIntegralT {R : ℝ} (hR : 0 ≤ R) (hR' : R ^ 2 < 1)
    {F : (I → ChartGroup) → ℝ} (hF : Measurable F) :
    (∫ U in chartPatch I R, F U ∂prodHaarT ν I) =
      ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card I *
      ∫ x in Metric.closedBall (0 : ChartSpace I) R, chartJac x * F (chartGauge x) := by
  have hW : Measurable (fun x : I → ChartVec => fun i => chartW (x i)) :=
    measurable_pi_lambda _ fun i => measurable_chartW.comp (measurable_pi_apply i)
  have he := haar_chart_patch ν (I := I) (measurableSet_chartBall R) (chartBall_subset hR') hF
  refine he.trans ?_
  have hmf : Measurable (fun x : I → ChartVec => chartWeight x * F (fun i => chartW (x i))) :=
    measurable_chartWeight.mul (hF.comp hW)
  rw [chartSpace_integral hR hmf,
      ← integral_const_mul]
  refine setIntegral_congr_fun measurableSet_closedBall fun x _ => ?_
  rw [chartWeight_eq, mul_assoc]
  rfl

end Charts

def actT (g : GaugeT T b m) (U : ChampT T b m) (e : AreteT T b m) : ChartGroup :=
  g e.1 * U e * (g (stepT e.2 e.1))⁻¹

def nearT (K : ChampT T b m) (a : Tangent1T T b m) : ChampT T b m :=
  chartGauge a * K

def phiT (K U : ChampT T b m) : ℝ :=
  ∑ e, ‖((U e * (K e)⁻¹ : ChartGroup) : ℍ[ℝ]) - 1‖ ^ 2

def softT (β : ℝ) (K U : ChampT T b m) := Real.exp (-(β * phiT K U / 2))

def normalT (β : ℝ) (K : ChampT T b m) :=
  _root_.L7.gaugeAverage (prodHaarT ν (SiteT T b m)) actT (softT β K)

theorem measurable_actT :
    Measurable (fun p : ChampT T b m × GaugeT T b m => actT p.2 p.1) := by
  apply Continuous.measurable
  unfold actT
  fun_prop

theorem actT_mul (g h : GaugeT T b m) (U : ChampT T b m) :
    actT g (actT h U) = actT (g * h) U := by
  ext e : 1
  simp only [actT, Pi.mul_apply, mul_inv_rev, mul_assoc]

theorem actT_preserving (g : GaugeT T b m) :
    MeasurePreserving (actT g) (prodHaarT ν _) (prodHaarT ν _) :=
  measurePreserving_pi _ _ fun e : AreteT T b m =>
    (measurePreserving_mul_right ν (g (stepT e.2 e.1))⁻¹).comp
      (measurePreserving_mul_left ν (g e.1))

variable {β : ℝ} (K : ChampT T b m)

theorem measurable_nearT : Measurable (nearT K) :=
  measurable_chartGauge.mul measurable_const

theorem measurable_phiT : Measurable (phiT K) := by
  apply Continuous.measurable
  unfold phiT
  fun_prop

theorem phiT_nonneg (U : ChampT T b m) : 0 ≤ phiT K U :=
  Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem measurable_softT (β : ℝ) : Measurable (softT β K) := by
  have hm := measurable_phiT K
  unfold softT
  fun_prop

theorem softT_bound (hβ : 0 ≤ β) (U : ChampT T b m) : |softT β K U| ≤ 1 := by
  unfold softT
  rw [abs_of_pos (Real.exp_pos _), Real.exp_le_one_iff]
  exact neg_nonpos.mpr (div_nonneg (mul_nonneg hβ (phiT_nonneg K U)) (by norm_num))

omit [ν.IsMulLeftInvariant] [ν.IsMulRightInvariant] in
theorem measurable_normalT (β : ℝ) : Measurable (normalT ν β K) :=
  _root_.L7.gaugeAverage_measurable measurable_actT (measurable_softT K β)

omit [ν.IsMulLeftInvariant] in
theorem normalT_invariant (β : ℝ) (g : GaugeT T b m) (U : ChampT T b m) :
    normalT ν β K (actT g U) = normalT ν β K U :=
  _root_.L7.gaugeAverage_invariant (prodHaarT_right ν) actT_mul measurable_actT
    (measurable_softT K β) g U

omit [ν.IsMulLeftInvariant] [ν.IsMulRightInvariant] in
theorem normalT_pos (hβ : 0 ≤ β) (U : ChampT T b m) : 0 < normalT ν β K U :=
  _root_.L7.gaugeAverage_pos U (fun _ => Real.exp_pos _)
    (_root_.L7.gauge_orbit_integrable measurable_actT (measurable_softT K β) (softT_bound K hβ) U)

theorem insertionT (hβ : 0 ≤ β)
    {D : Set (ChampT T b m)} (hD : MeasurableSet D) (hs : ∀ g, actT g ⁻¹' D = D)
    {F : ChampT T b m → ℝ} (hF : Measurable F) (hFb : ∀ U, |F U| ≤ 1)
    (hi : ∀ g U, U ∈ D → F (actT g U) = F U) :
    IntegrableOn (fun U => F U * (softT β K U / normalT ν β K U)) D (prodHaarT ν _) ∧
    (∫ U in D, F U * (softT β K U / normalT ν β K U) ∂prodHaarT ν _) =
      ∫ U in D, F U ∂prodHaarT ν _ := by
  refine _root_.L7.jaugeDouce (prodHaarT_right ν) actT_mul measurable_actT
    (actT_preserving ν) hD hs hF ?_ hi (measurable_softT K β) (fun _ => Real.exp_pos _)
    (_root_.L7.gauge_orbit_integrable measurable_actT (measurable_softT K β) (softT_bound K hβ))
  exact Integrable.of_bound hF.aestronglyMeasurable 1
    (ae_of_all _ fun U => (Real.norm_eq_abs _).trans_le (hFb U))

theorem phiT_near {a : Tangent1T T b m} (ha : ‖a‖ < 1) :
    0 ≤ phiT K (nearT K a) - ‖a‖ ^ 2 ∧ phiT K (nearT K a) - ‖a‖ ^ 2 ≤ ‖a‖ ^ 4 := by
  obtain ⟨hr, _, hi⟩ := chartGauge_parts ha
  have hu := gauge_chord_quartic (fun i => (chartGauge a i : ℍ[ℝ]))
    (fun _ => chartGroup_norm _) hr
  rw [hi, ← pow_mul] at hu
  simpa only [phiT, nearT, Pi.mul_apply, mul_inv_cancel_right] using hu


/-- The background derivative on Euclidean spaces with volume measure. -/
def derivativeT (T : Box) (b m : ℕ) : Tangent0T T b m →ₗ[ℝ] Tangent1T T b m where
  toFun x := WithLp.toLp 2 (d0T x.ofLp)
  map_add' x y := by
    ext p
    simp [d0T, diffT, transT, mul_add]
    ring
  map_smul' c x := by
    ext p
    simp [d0T, diffT, transT]
    ring

/-- Local condition on adjoint transport across the seam. -/
def AdjointT : Prop :=
  ∀ x : Tangent0T T b m, ∀ e : AreteT T b m,
    (K e : ℍ[ℝ]) * imVec (chartTuple x (stepT e.2 e.1)) * star (K e : ℍ[ℝ]) -
      imVec (chartTuple x e.1) = imVec (chartTuple (derivativeT T b m x) e)

theorem imVec_sq (x : ChartVec) : ‖imVec x‖ ^ 2 = ‖x‖ ^ 2 := by
  simpa using norm_sq_chartPair 0 x

theorem imVec_sub (x y : ChartVec) :
    imVec x - imVec y = imVec (x - y) := by ext <;> simp [imVec]

theorem chartTuple_sub {I : Type} (x y : ChartSpace I) (i : I) :
    chartTuple x i - chartTuple y i = chartTuple (x - y) i := rfl

section Periods
open scoped Fin.CommRing
variable [∀ i, NeZero (side T b m i)]

theorem derivativeT_spectral {P : ℝ} (hp : ∀ i, (side T b m i : ℝ) ≤ P)
    (x : Tangent0T T b m) :
    2 * ‖x‖ ^ 2 ≤ P ^ 2 * ‖derivativeT T b m x‖ ^ 2 := by
  have hb : 0 < b := NeZero.pos (side T b m 0)
  have hm : 0 < m := by
    have h : 0 < m*b := NeZero.pos (side T b m 2)
    by_contra! hle
    rw [show m = 0 by omega] at h
    simp at h
  have h : 4 * ‖x‖ ^ 2 ≤ (b : ℝ) ^ 2 * ‖derivativeT T b m x‖ ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq]
    simp only [Real.norm_eq_abs, sq_abs]
    exact (poincare0T hb hm x.ofLp).1
  have hbp : (b : ℝ) ≤ P := hp 0
  refine le_trans ?_ (mul_le_mul_of_nonneg_right
    (pow_le_pow_left₀ (Nat.cast_nonneg b) hbp 2) (sq_nonneg _))
  linarith [sq_nonneg ‖x‖]

def basisT (T : Box) (b m : ℕ) [∀ i, NeZero (side T b m i)] (i : Dir) :
    SiteT T b m := Pi.single i 1

private theorem shortFinT {n : ℕ} [NeZero n] {P : ℝ} (hn : (n : ℝ) ≤ P) (x : Fin n) :
    ∃ k : ℕ, (k : ℝ) ≤ P / 2 ∧ (x = (k : Fin n) ∨ x = -(k : Fin n)) := by
  by_cases hx : (x.val : ℝ) ≤ P / 2
  · exact ⟨x.val, hx, Or.inl (Fin.cast_val_eq_self x).symm⟩
  refine ⟨n - x.val, ?_, Or.inr ?_⟩
  · rw [Nat.cast_sub x.isLt.le]; linarith
  · rw [Nat.cast_sub x.isLt.le, Fin.natCast_self, Fin.cast_val_eq_self, zero_sub, neg_neg]

theorem shortPathsT {P : ℝ} (h : ∀ i, (side T b m i : ℝ) ≤ P) :
    FourShortPaths (basisT T b m) P := by
  intro a
  refine ⟨fun i => Pi.single i (a i), ?_, ?_⟩
  · ext i : 1
    fin_cases i <;> simp
  intro i
  obtain ⟨n, hn, h1⟩ := shortFinT (h i) (a i)
  refine ⟨n, hn, ?_⟩
  rcases h1 with h1 | h1
  · left
    ext j : 1
    by_cases hj : j = i
    · subst j; simp [basisT, h1, nsmul_eq_mul]
    simp [basisT, hj]
  · right
    ext j : 1
    by_cases hj : j = i
    · subst j; simp [basisT, h1, nsmul_eq_mul]
    simp [basisT, hj]

theorem stepT_add (i : Dir) (x : SiteT T b m) :
    stepT i x = x + basisT T b m i := by
  ext j : 1
  by_cases h : j = i
  · subst j
    simp [basisT, stepT]
  simp [basisT, stepT, h]

def transportT (x : SiteT T b m) (i : Dir) : ℍ[ℝ] := (K (x,i) : ℍ[ℝ])

omit [∀ i, NeZero (side T b m i)] in
theorem transportT_unit (x : SiteT T b m) (i : Dir) : ‖transportT K x i‖ = 1 :=
  chartGroup_norm _

theorem derivativeT_norm (hK : AdjointT K) (x : Tangent0T T b m) :
    ‖derivativeT T b m x‖ ^ 2 = ∑ i, gaugeEnergyDir (basisT T b m) (transportT K)
      (fun y => imVec (chartTuple x y)) i := by
  rw [chartSpace_norm, Fintype.sum_prod_type, Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun y _ => ?_
  rw [← stepT_add, transportT, hK x (y,i), imVec_sq]

theorem derivativeT_upper (hK : AdjointT K) (x : Tangent0T T b m) :
    ‖derivativeT T b m x‖ ^ 2 ≤ 16 * ‖x‖ ^ 2 := by
  rw [derivativeT_norm K hK, chartSpace_norm]
  simpa only [imVec_sq] using gauge_energy_upper (basisT T b m) (transportT K)
    (transportT_unit K) (fun y => imVec (chartTuple x y))

theorem poincareT {P : ℝ} (hK : AdjointT K) (hp : FourShortPaths (basisT T b m) P)
    (hd : ∀ x, 2 * ‖x‖ ^ 2 ≤ P ^ 2 * ‖derivativeT T b m x‖ ^ 2) (u : GaugeT T b m) :
    min (∑ i, ‖(u i : ℍ[ℝ]) - 1‖ ^ 2) (∑ i, ‖(u i : ℍ[ℝ]) + 1‖ ^ 2) ≤
      P ^ 2 * ∑ i, gaugeEnergyDir (basisT T b m) (transportT K) (fun x => u x) i := by
  let x : Tangent0T T b m := WithLp.toLp 2 fun p => chartIm (u p.1) p.2
  have he (y : SiteT T b m) : imVec (chartTuple x y) = (u y : ℍ[ℝ]).im := by
    rfl
  have hs := hd x
  rw [derivativeT_norm K hK, chartSpace_norm] at hs
  have hs' (y : SiteT T b m) : ‖chartTuple x y‖ ^ 2 = ‖(u y : ℍ[ℝ]).im‖ ^ 2 := by
    rw [← imVec_sq, he]
  simp_rw [hs', he] at hs
  simp_rw [gauge_energy_parts _ _ (transportT_unit K) (fun y => (u y : ℍ[ℝ]))]
  rw [Finset.sum_add_distrib]
  exact gauge_poincare_reduce (fun x => u x) (fun x => chartGroup_norm (u x))
    (gauge_shift_four _ hp) hs

def relativeLinkT (a : Tangent1T T b m) (l : Dir × SiteT T b m) : ℍ[ℝ] :=
  chartGauge a (l.2,l.1)

theorem phiT_actT (a : Tangent1T T b m) (u : GaugeT T b m) :
    phiT K (actT u (nearT K a)) = gaugeAction (basisT T b m) (transportT K)
      (relativeLinkT a) (fun x => u x) := by
  rw [phiT, gaugeAction, Fintype.sum_prod_type, Fintype.sum_prod_type, Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun x _ => ?_
  simp only [actT, nearT, Pi.mul_apply, gaugeTransport,
    transportT, relativeLinkT, ← stepT_add, star_mul, star_star, mul_assoc]
  rfl

omit [∀ i, NeZero (side T b m i)] in
theorem relativeLinkT_im {a : Tangent1T T b m} (ha : ‖a‖ < 1) :
    (∑ l, ‖(relativeLinkT a l).im‖ ^ 2) = ‖a‖ ^ 2 := by
  have h := (chartGauge_parts ha).2.2
  rw [Fintype.sum_prod_type, Finset.sum_comm] at h
  rw [Fintype.sum_prod_type]
  exact h

theorem phiT_cubic (hK : AdjointT K) {H : ℝ} (hH : H < 1)
    {a : Tangent1T T b m} (ha : ‖a‖ ≤ H) {x : Tangent0T T b m} (hx : ‖x‖ ≤ H) :
    |phiT K (actT (chartGauge x) (nearT K a)) - ‖a - derivativeT T b m x‖ ^ 2| ≤
      1000 * H ^ 3 := by
  obtain ⟨hr, hi, hs⟩ := chartGauge_parts (hx.trans_lt hH)
  obtain ⟨hr', hi', _⟩ := chartGauge_parts (ha.trans_lt hH)
  have he : ‖a - derivativeT T b m x‖ ^ 2 = ∑ l : Dir × SiteT T b m,
      ‖(relativeLinkT a l).im - (gaugeTransport (basisT T b m) (transportT K)
        (fun y => (chartGauge x y : ℍ[ℝ]).im) l - (chartGauge x l.2 : ℍ[ℝ]).im)‖ ^ 2 := by
    rw [chartSpace_norm, Fintype.sum_prod_type, Fintype.sum_prod_type, Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun y _ => ?_
    simp only [relativeLinkT, gaugeTransport, transportT, hi', hi, ← stepT_add]
    rw [hK x (y,i), imVec_sub, chartTuple_sub, imVec_sq]
  rw [phiT_actT, he]
  exact gaugeAction_cubic _ _ (transportT_unit K) _ (fun y => chartGauge x y)
    (fun l => chartGroup_norm (chartGauge a (l.2,l.1))) (fun _ => chartGroup_norm _)
    (fun l => hr' _) hr ((norm_nonneg _).trans hx)
    ((relativeLinkT_im (ha.trans_lt hH)).trans_le (pow_le_pow_left₀ (norm_nonneg _) ha 2))
    (hs.trans_le (pow_le_pow_left₀ (norm_nonneg _) hx 2))

theorem phiT_far (hK : AdjointT K) {H R P : ℝ} (hP : 0 < P) (hH : H ^ 2 ≤ 1)
    (hR : R ^ 2 < 1) (hR' : 8 * P ^ 2 * R ^ 2 ≤ H ^ 2)
    (hp : FourShortPaths (basisT T b m) P)
    (hd : ∀ x, 2 * ‖x‖ ^ 2 ≤ P ^ 2 * ‖derivativeT T b m x‖ ^ 2)
    {a : Tangent1T T b m} (ha : ‖a‖ ≤ R) (u : GaugeT T b m)
    (hu : u ∈ chartExterior (SiteT T b m) H) :
    H ^ 2 / (4 * P ^ 2) ≤ phiT K (actT u (nearT K a)) := by
  have ha' : ‖a‖ < 1 := ha.trans_lt (by nlinarith)
  rw [phiT_actT]
  exact gaugeAction_exterior _ _ (transportT_unit K) _ (fun y => u y)
    (fun l => chartGroup_norm (chartGauge a (l.2,l.1))) (fun _ => chartGroup_norm _)
    (fun _ => (chartGauge_parts ha').1 _) hP hR.le hR'
    ((relativeLinkT_im ha').trans_le (pow_le_pow_left₀ (norm_nonneg _) ha 2))
    (chartExterior_far hH hu) (poincareT K hK hp hd u)

def gaugeB_T (T : Box) (b m : ℕ) (β : ℝ) :=
  2 * ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card (SiteT T b m) *
    gaugeI0 volume (derivativeT T b m) β

def residualT (a : Tangent1T T b m) : ℝ :=
  ‖a - (LinearMap.range (derivativeT T b m)).starProjection a‖ ^ 2

omit [∀ i, NeZero (side T b m i)] in
theorem residualT_le (a : Tangent1T T b m) : residualT a ≤ ‖a‖ ^ 2 := by
  obtain ⟨y, _, h⟩ := _root_.L7.gauge_complete_square (derivativeT T b m) a
  have hh := h 0
  rw [map_zero, sub_zero] at hh
  rw [hh]
  exact le_add_of_nonneg_right (sq_nonneg _)

omit [∀ i, NeZero (side T b m i)] in
theorem derivativeT_lower {P : ℝ} (hP : 0 < P)
    (hd : ∀ x, 2 * ‖x‖ ^ 2 ≤ P ^ 2 * ‖derivativeT T b m x‖ ^ 2)
    (x : Tangent0T T b m) : ‖x‖ ≤ P * ‖derivativeT T b m x‖ := by
  have h := hd x
  rw [← mul_pow] at h
  nlinarith [norm_nonneg x, mul_nonneg hP.le (norm_nonneg (derivativeT T b m x))]

set_option maxHeartbeats 500000 in
omit [ν.IsMulRightInvariant] in
/-- The normalizing factor in Lemma 5. The geometric assumptions concern only the seam, the torus diameter and the gap of the Laplacian on 0-forms. -/
theorem normalT_bounds (hK : AdjointT K) {H R P : ℝ} (hβ : 2 ≤ β)
    (hP : 0 < P) (hH : H ^ 2 ≤ 1 / 2) (hRH : R ≤ H) (hRH' : 8 * P ^ 2 * R ^ 2 ≤ H ^ 2)
    (hp : FourShortPaths (basisT T b m) P)
    (hd : ∀ x, 2 * ‖x‖ ^ 2 ≤ P ^ 2 * ‖derivativeT T b m x‖ ^ 2)
    {a : Tangent1T T b m} (ha : ‖a‖ ≤ R) :
    let V := Fintype.card (SiteT T b m)
    let ratio := normalT ν β K (nearT K a) /
      (gaugeB_T T b m β * Real.exp (-(β * residualT a / 2)))
    (1 - gaugeDelta (3 * V) β H P) * Real.exp (-(gaugeEta β H)) ≤ ratio ∧
      ratio ≤ Real.exp (gaugeEta β H) + gaugeEpsilon V β H P R := by
  let A := fun u => phiT K (actT u (nearT K a))
  have hm : Measurable A := by
    apply Continuous.measurable
    unfold A phiT actT
    fun_prop
  have hav (u) : 0 ≤ A u := phiT_nonneg _ _
  have hev (u) : A (chartReflect u) = A u := by
    unfold A
    rw [phiT_actT, phiT_actT]
    simp_rw [chartReflect_coe]
    exact gaugeAction_even _ _ _ (fun x => u x)
  obtain ⟨y, _, hsq⟩ := _root_.L7.gauge_complete_square (derivativeT T b m) a
  have hH0 := ((norm_nonneg _).trans ha).trans hRH
  have hH1 : H ^ 2 < 1 := by linarith
  have hR1 := (pow_le_pow_left₀ ((norm_nonneg _).trans ha) hRH 2).trans_lt hH1
  have hPR : P * R ≤ H / 2 := by nlinarith [sq_nonneg (P * R)]
  refine gauge_normalizer (derivativeT T b m) (prodHaarT ν (SiteT T b m))
    (measurable_chartExterior H) A hm hav chartGauge measurable_chartGauge chartJac
    measurable_chartJac hβ hP hPR chartSpace_dim (derivativeT_lower hP hd)
    (derivativeT_upper K hK) ha (sq_nonneg _) hsq (chartJac_bounds hH) ?_
    (phiT_far K hK hP hH1.le hR1 hRH' hp hd ha)
    (haar_chart_normalizer ν hH1 hH0 (by linarith) hm hav hev)
  intro x hx
  rw [Metric.mem_closedBall, dist_zero_right] at hx
  exact phiT_cubic K hK (by nlinarith) (ha.trans hRH) hx

end Periods

/-!
## Contribution of one class
-/

def densityT (β : ℝ) (K : ChampT T b m) (F : ChampT T b m → ℝ)
    (D : Set (ChampT T b m)) (u : ChampT T b m) : ℝ :=
  D.indicator (fun U => F U * (softT β K U / normalT ν β K U)) (u * K)

omit [ν.IsMulLeftInvariant] [ν.IsMulRightInvariant] in
theorem densityT_measurable (β : ℝ)
    {D : Set (ChampT T b m)} (hD : MeasurableSet D)
    {F : ChampT T b m → ℝ} (hF : Measurable F) :
    Measurable (densityT ν β K F D) :=
  ((hF.mul ((measurable_softT K β).div (measurable_normalT ν K β))).indicator hD).comp
    (show Measurable (fun u : ChampT T b m => u * K) from measurable_id.mul measurable_const)

omit [ν.IsMulLeftInvariant] [ν.IsMulRightInvariant] in
theorem densityT_nonneg (hβ : 0 ≤ β)
    {F : ChampT T b m → ℝ} (hF : ∀ U, 0 ≤ F U) (D : Set (ChampT T b m))
    (u : ChampT T b m) : 0 ≤ densityT ν β K F D u :=
  indicator_nonneg (fun U _ => mul_nonneg (hF U)
    (div_nonneg (Real.exp_pos _).le (normalT_pos ν K hβ U).le)) _

theorem integralT_split (hβ : 0 ≤ β)
    {D : Set (ChampT T b m)} (hD : MeasurableSet D) (hs : ∀ g, actT g ⁻¹' D = D)
    {F : ChampT T b m → ℝ} (hF : Measurable F) (hFb : ∀ U, |F U| ≤ 1)
    (hi : ∀ g U, U ∈ D → F (actT g U) = F U)
    {R : ℝ} (hR : 0 ≤ R) (hR' : R ^ 2 < 1) :
    let G := densityT ν β K F D
    Integrable G (prodHaarT ν _) ∧
    (∫ U in D, F U ∂prodHaarT ν _) =
      ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card (AreteT T b m) *
        (∫ a in Metric.closedBall (0 : Tangent1T T b m) R, chartJac a * G (chartGauge a)) +
        ∫ u in (chartPatch (AreteT T b m) R)ᶜ, G u ∂prodHaarT ν _ := by
  let f := D.indicator (fun U => F U * (softT β K U / normalT ν β K U))
  have hm : Measurable f :=
    (hF.mul ((measurable_softT K β).div (measurable_normalT ν K β))).indicator hD
  obtain ⟨hit, he⟩ := insertionT ν K hβ hD hs hF hFb hi
  have hf : Integrable f (prodHaarT ν _) := (integrable_indicator_iff hD).mpr hit
  have hp := prodHaarT_right ν K
  have hg : Integrable (densityT ν β K F D) (prodHaarT ν _) :=
    (hp.integrable_comp hm.aestronglyMeasurable).mpr hf
  have hchange := integral_map (μ := prodHaarT ν (AreteT T b m))
    hp.measurable.aemeasurable hm.aestronglyMeasurable
  rw [hp.map_eq] at hchange
  refine ⟨hg, ?_⟩
  rw [← he, ← integral_indicator hD, hchange, ← chartIntegralT ν hR hR'
    (densityT_measurable ν K β hD hF), integral_add_compl (measurableSet_chartPatch R) hg]
  rfl

def normalApproxT (β R B η : ℝ) (K : ChampT T b m) : Prop :=
  ∀ a : Tangent1T T b m, ‖a‖ ≤ R →
    let ratio := normalT ν β K (nearT K a) / (B * Real.exp (-(β * residualT a / 2)))
    Real.exp (-η) ≤ ratio ∧ ratio ≤ Real.exp η

def lossT (β R η d : ℝ) := η + β * (d + R ^ 4 / 2) + R ^ 2

def outsideT (β R B : ℝ) := 2 / B * Real.exp (-(15 * β * R ^ 2 / 32))

private theorem scalarExteriorT {β R B N A w F : ℝ}
    (hβ : 0 ≤ β) (hB : 0 < B) (hN : 0 < N) (hF : F ≤ 1) (ha : R ^ 2 ≤ A)
    (hw : w ≤ (R / 4) ^ 2) (hn : 1 / 2 ≤ N / (B * Real.exp (-(β * w / 2)))) :
    F * (Real.exp (-(β * A / 2)) / N) ≤ outsideT β R B := by
  have hh := (le_div_iff₀ (by positivity)).mp hn
  calc
    _ ≤ Real.exp (-(β * A / 2)) / N :=
      mul_le_of_le_one_left (by positivity) hF
    _ ≤ Real.exp (-(β * A / 2)) / (1 / 2 * (B * Real.exp (-(β * w / 2)))) :=
      div_le_div_of_nonneg_left (Real.exp_pos _).le (by positivity) hh
    _ = 2 / B * Real.exp (-(β * A / 2) - -(β * w / 2)) := by
      rw [Real.exp_sub]
      field_simp
    _ ≤ _ := by
      refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr ?_) (by positivity)
      linarith [mul_le_mul_of_nonneg_left ha hβ, mul_le_mul_of_nonneg_left hw hβ]

omit [ν.IsMulLeftInvariant] in
theorem densityT_far {R B η : ℝ} (hβ : 0 ≤ β) (hR : 0 ≤ R) (hR' : R ^ 2 ≤ 1)
    (hB : 0 < B) (hη : 1 / 2 ≤ Real.exp (-η)) (hN : normalApproxT ν β R B η K)
    {D : Set (ChampT T b m)}
    (hrep : ∀ U ∈ D, ∃ g a, ‖a‖ ≤ R / 4 ∧ actT g U = nearT K a)
    {F : ChampT T b m → ℝ} (hF : ∀ U, |F U| ≤ 1)
    (u : ChampT T b m) (hu : u ∉ chartPatch (AreteT T b m) R) :
    densityT ν β K F D u ≤ outsideT β R B := by
  unfold densityT
  by_cases h : u * K ∈ D
  · rw [indicator_of_mem h]
    obtain ⟨g, a, ha, he⟩ := hrep (u * K) h
    have hn := (hN a (ha.trans (by linarith))).1
    rw [← he, normalT_invariant] at hn
    have hw := (residualT_le a).trans (pow_le_pow_left₀ (norm_nonneg _) ha 2)
    have hφ : R ^ 2 ≤ phiT K (u * K) := by
      simpa only [phiT, Pi.mul_apply, mul_inv_cancel_right] using (chartPatch_outside hR' hu)
    exact scalarExteriorT hβ hB (normalT_pos ν K hβ _) (le_trans (le_abs_self _) (hF _))
      hφ hw (hη.trans hn)
  · rw [indicator_of_notMem h]
    unfold outsideT
    positivity

private theorem scalarCompareT {β R B N A w E q J η d : ℝ}
    (hβ : 0 ≤ β) (hB : 0 < B) (hN : 0 < N) (hJ : 1 ≤ J) (hJ' : J ≤ Real.exp (R ^ 2))
    (hA : 0 ≤ A) (hA' : A ≤ R ^ 4) (hE : |E - q| ≤ d)
    (hn : Real.exp (-η) ≤ N / (B * Real.exp (-(β * w / 2))))
    (hn' : N / (B * Real.exp (-(β * w / 2))) ≤ Real.exp η)
    (v : ℝ) :
    let Y := Real.exp (-(β * (q + (v - w) / 2))) / B
    let Z := J * (Real.exp (-(β * E)) * (Real.exp (-(β * (v + A) / 2)) / N))
    Real.exp (-lossT β R η d) * Y ≤ Z ∧ Z ≤ Real.exp (lossT β R η d) * Y := by
  have hL := (le_div_iff₀ (by positivity)).mp hn
  have hU := (div_le_iff₀ (by positivity)).mp hn'
  have he (z : ℝ) :
      Real.exp (-(β * E)) * (Real.exp (-(β * (v + A) / 2)) /
        (Real.exp z * (B * Real.exp (-(β * w / 2))))) =
      Real.exp (-(β * E) + (-(β * (v + A) / 2) - (z + -(β * w / 2)))) / B := by
    rw [Real.exp_add, Real.exp_sub, Real.exp_add]
    field_simp
  dsimp only
  constructor
  · refine le_trans ?_ (le_mul_of_one_le_left (by positivity) hJ)
    refine le_trans ?_ (mul_le_mul_of_nonneg_left
      (div_le_div_of_nonneg_left (Real.exp_pos _).le hN hU) (Real.exp_pos _).le)
    rw [he, ← mul_div_assoc, ← Real.exp_add]
    refine div_le_div_of_nonneg_right (Real.exp_le_exp.mpr ?_) hB.le
    unfold lossT
    linarith [mul_le_mul_of_nonneg_left (abs_le.mp hE).2 hβ,
      mul_le_mul_of_nonneg_left hA' hβ, sq_nonneg R]
  · refine le_trans (mul_le_mul hJ' (mul_le_mul_of_nonneg_left
      (div_le_div_of_nonneg_left (Real.exp_pos _).le (by positivity) hL)
      (Real.exp_pos _).le) (by positivity) (Real.exp_pos _).le) ?_
    rw [he, ← mul_div_assoc, ← Real.exp_add, ← mul_div_assoc, ← Real.exp_add]
    refine div_le_div_of_nonneg_right (Real.exp_le_exp.mpr ?_) hB.le
    unfold lossT
    linarith [mul_le_mul_of_nonneg_left (abs_le.mp hE).1 hβ, mul_nonneg hβ hA,
      mul_nonneg hβ (show 0 ≤ R ^ 4 by positivity)]

def modelT (q : Tangent1T T b m → ℝ) (a : Tangent1T T b m) :=
  q a + (‖a‖ ^ 2 - residualT a) / 2

def gaussT (β B : ℝ) (q : Tangent1T T b m → ℝ) (a : Tangent1T T b m) :=
  Real.exp (-(β * modelT q a)) / B

omit [ν.IsMulLeftInvariant] [ν.IsMulRightInvariant] in
theorem densityT_local {R B d η : ℝ} (hβ : 0 ≤ β) (hR : R ^ 2 ≤ 1 / 2)
    (hB : 0 < B) (hN : normalApproxT ν β R B η K)
    {f : ChampT T b m → ℝ} {q : Tangent1T T b m → ℝ}
    (hf : ∀ a, ‖a‖ ≤ R → |f (nearT K a) - q a| ≤ d)
    {a : Tangent1T T b m} (ha : ‖a‖ ≤ R) :
    let U := nearT K a
    let Z := chartJac a * (Real.exp (-(β * f U)) * (softT β K U / normalT ν β K U))
    Real.exp (-lossT β R η d) * gaussT β B q a ≤ Z ∧
      Z ≤ Real.exp (lossT β R η d) * gaussT β B q a := by
  obtain ⟨hl, hu⟩ := phiT_near K (a := a) (by nlinarith)
  obtain ⟨h₁, h₂⟩ := chartJac_bounds hR a (by rwa [Metric.mem_closedBall, dist_zero_right])
  obtain ⟨h₃, h₄⟩ := hN a ha
  have ht := scalarCompareT hβ hB (normalT_pos ν K hβ (nearT K a)) h₁ h₂ hl
    (hu.trans (pow_le_pow_left₀ (norm_nonneg _) ha 4)) (hf a ha) h₃ h₄ (‖a‖ ^ 2)
  rw [show ‖a‖ ^ 2 + (phiT K (nearT K a) - ‖a‖ ^ 2) = phiT K (nearT K a) by ring] at ht
  exact ht

private theorem integrable_of_posT {E : Type*} [MeasurableSpace E] {μ : Measure E}
    {f : E → ℝ} (h : 0 < ∫ x, f x ∂μ) : Integrable f μ := by
  by_contra hn
  rw [integral_undef hn] at h
  exact lt_irrefl _ h

def tailT (n : ℕ) (β κ r : ℝ) :=
  (Real.sqrt 2) ^ n * Real.exp (-(β * (κ * r ^ 2) / 2))

/-- The small Euclidean ball gives the lower bound once β κ r² dominates the dimension. This avoids a union bound over coordinates. -/
theorem gaussT_tail {B κ r : ℝ} (hβ : 0 ≤ β) (hB : 0 < B) (hκ : 0 ≤ κ) (hr : 0 ≤ r)
    {q : Tangent1T T b m → ℝ}
    (hm : ∀ (c : ℝ) a, modelT q (c • a) = c ^ 2 * modelT q a)
    (hp : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a)
    (hi : 0 < ∫ a, Real.exp (-(β * modelT q a))) :
    (∫ a in (Metric.closedBall (0 : Tangent1T T b m) r)ᶜ, gaussT β B q a) ≤
      tailT (Module.finrank ℝ (Tangent1T T b m)) β κ r * ∫ a, gaussT β B q a := by
  let c := (Real.sqrt 2)⁻¹
  have hc : 0 < c := by unfold c; positivity
  have hs : c ^ 2 = (2 : ℝ)⁻¹ := by unfold c; rw [inv_pow, Real.sq_sqrt (by norm_num)]
  let n := Module.finrank ℝ (Tangent1T T b m)
  have he (a) : Real.exp (-(β * modelT q a / 2)) =
      Real.exp (-(β * modelT q (c • a))) := by
    rw [hm, hs]; congr 1; ring
  have hmass : (∫ a, Real.exp (-(β * modelT q a / 2))) =
      (Real.sqrt 2) ^ n * ∫ a, Real.exp (-(β * modelT q a)) := by
    simp_rw [he]
    rw [Measure.integral_comp_smul_of_nonneg volume
      (fun a => Real.exp (-(β * modelT q a))) c (hR := hc.le), smul_eq_mul]
    unfold c
    rw [inv_pow, inv_inv]
  have hi' : 0 < ∫ a, Real.exp (-(β * modelT q a / 2)) :=
    by rw [hmass]; exact mul_pos (by positivity) hi
  have ht := _root_.L7.laplace_tail_bound (μ := volume)
    (D := Metric.closedBall (0 : Tangent1T T b m) r)
    (F := fun a => β * modelT q a) (q := fun a => β * modelT q a / 2)
    (a := β * (κ * r ^ 2) / 2) measurableSet_closedBall
    (integrable_of_posT hi).integrableOn
    (integrable_of_posT hi') (by
      intro a ha
      rw [Metric.mem_closedBall, dist_zero_right, not_le] at ha
      have hh := (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hr ha.le 2) hκ).trans (hp a)
      linarith [mul_le_mul_of_nonneg_left hh hβ])
  rw [hmass, ← mul_assoc, mul_comm (Real.exp _)] at ht
  unfold gaussT tailT
  rw [integral_div, integral_div, ← mul_div_assoc]
  exact div_le_div_of_nonneg_right ht hB.le

def refT (β B : ℝ) (q : Tangent1T T b m → ℝ) :=
  ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card (AreteT T b m) * ∫ a, gaussT β B q a

theorem refT_eq (β B : ℝ) (q : Tangent1T T b m → ℝ) :
    refT β B q = ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card (AreteT T b m) *
      (∫ a, Real.exp (-(β * modelT q a))) / B := by
  rw [refT]
  unfold gaussT
  rw [integral_div, mul_div_assoc]

/-- The residual gives exactly the gauge part of the Laplace model. -/
theorem modelT_eq (q : Tangent1T T b m → ℝ) (a : Tangent1T T b m) :
    modelT q a = q a + ‖(LinearMap.range (derivativeT T b m)).starProjection a‖ ^ 2 / 2 := by
  obtain ⟨y, hy, he⟩ := _root_.L7.gauge_complete_square (derivativeT T b m) a
  have hh := he 0
  rw [map_zero, sub_zero, zero_sub, map_neg, norm_neg, hy] at hh
  unfold modelT residualT
  rw [hh]
  ring

theorem modelT_homogeneous {q : Tangent1T T b m → ℝ}
    (h : ∀ (c : ℝ) a, q (c • a) = c ^ 2 * q a) (c : ℝ) (a) :
    modelT q (c • a) = c ^ 2 * modelT q a := by
  rw [modelT_eq, modelT_eq, h, map_smul, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
  ring

set_option maxHeartbeats 650000 in
/-- Finite bounds for the integral over one class. The lower bound uses the small ball and the upper bound integrates the whole chart. -/
theorem laplaceClasseT {R B d η κ r : ℝ}
    (hβ : 0 ≤ β) (hR : R ^ 2 ≤ 1 / 2) (hB : 0 < B) (hr : 0 ≤ r) (hrR : r ≤ R)
    (hη : 1 / 2 ≤ Real.exp (-η)) (hN : normalApproxT ν β R B η K)
    {D : Set (ChampT T b m)} (hD : MeasurableSet D) (hs : ∀ g, actT g ⁻¹' D = D)
    (hrep : ∀ U ∈ D, ∃ g a, ‖a‖ ≤ R / 4 ∧ actT g U = nearT K a)
    (hsub : ∀ a, ‖a‖ ≤ r → nearT K a ∈ D)
    {f : ChampT T b m → ℝ} (hf : Measurable f) (hf₀ : ∀ U, 0 ≤ f U)
    (hi : ∀ g U, U ∈ D → f (actT g U) = f U)
    {q : Tangent1T T b m → ℝ} (hd : ∀ a, ‖a‖ ≤ R → |f (nearT K a) - q a| ≤ d)
    (hκ : 0 ≤ κ) (hm : ∀ (c : ℝ) a, q (c • a) = c ^ 2 * q a)
    (hp : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a)
    (hI : 0 < ∫ a, Real.exp (-(β * modelT q a))) :
    let Z := ∫ U in D, Real.exp (-(β * f U)) ∂prodHaarT ν _
    let δ := tailT (Module.finrank ℝ (Tangent1T T b m)) β κ r
    Real.exp (-lossT β R η d) * ((1 - δ) * refT β B q) ≤ Z ∧
      Z ≤ Real.exp (lossT β R η d) * refT β B q + outsideT β R B := by
  let F : ChampT T b m → ℝ := fun U => Real.exp (-(β * f U))
  let G := densityT ν β K F D
  let Y : Tangent1T T b m → ℝ := fun a => chartJac a * G (chartGauge a)
  let c := ((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card (AreteT T b m)
  let ε := lossT β R η d
  let δ := tailT (Module.finrank ℝ (Tangent1T T b m)) β κ r
  let L : ℝ → Set (Tangent1T T b m) := fun s => Metric.closedBall 0 s
  let S := (chartPatch (AreteT T b m) R)ᶜ
  have hc : 0 ≤ c := by unfold c; positivity
  have hF : Measurable F := by unfold F; fun_prop
  have hFb (U) : |F U| ≤ 1 := by
    unfold F
    rw [abs_of_pos (Real.exp_pos _), Real.exp_le_one_iff]
    exact neg_nonpos.mpr (mul_nonneg hβ (hf₀ U))
  have hFi (g U) (hu : U ∈ D) : F (actT g U) = F U := by unfold F; rw [hi g U hu]
  have hR' : R ^ 2 < 1 := by linarith
  obtain ⟨hg, he⟩ := integralT_split ν K hβ hD hs hF hFb hFi (hr.trans hrR) hR'
  have hg₀ (u) : 0 ≤ G u := densityT_nonneg ν K hβ (F := F)
    (fun _ => (Real.exp_pos _).le) D u
  have hmY : Measurable Y :=
    measurable_chartJac.mul ((densityT_measurable ν K β hD hF).comp measurable_chartGauge)
  have hY₀ (a) : 0 ≤ Y a := by
    have hj : 0 ≤ chartJac a := Finset.prod_nonneg fun _ _ =>
      inv_nonneg.mpr (Real.sqrt_nonneg _)
    exact mul_nonneg hj (hg₀ _)
  have hI' : Integrable (gaussT β B q) :=
    (integrable_of_posT hI).div_const _
  have hx (a) : 0 ≤ gaussT β B q a := div_nonneg (Real.exp_pos _).le hB.le
  have hU (a) (ha : a ∈ L R) : Y a ≤ Real.exp ε * gaussT β B q a := by
    by_cases h : nearT K a ∈ D
    · change chartJac a * D.indicator _ (nearT K a) ≤ _
      rw [indicator_of_mem h]
      exact (densityT_local ν K hβ hR hB hN hd (a := a)
        (by simpa only [L, Metric.mem_closedBall, dist_zero_right] using ha)).2
    · change chartJac a * D.indicator _ (nearT K a) ≤ _
      rw [indicator_of_notMem h, mul_zero]
      exact mul_nonneg (Real.exp_pos _).le (hx _)
  have hY : IntegrableOn Y (L R) := by
    refine ((hI'.const_mul (Real.exp ε)).integrableOn).mono' hmY.aestronglyMeasurable ?_
    filter_upwards [ae_restrict_mem (show MeasurableSet (L R) from measurableSet_closedBall)]
      with a ha
    rw [Real.norm_of_nonneg (hY₀ a)]
    exact hU a ha
  have hs₀ : 0 ≤ ∫ u in S, G u ∂prodHaarT ν _ := integral_nonneg hg₀
  have hs₁ : (∫ u in S, G u ∂prodHaarT ν _) ≤ outsideT β R B := by
    have ht : Integrable (fun _ : ChampT T b m => outsideT β R B) (prodHaarT ν _) :=
      integrable_const _
    refine le_trans (setIntegral_mono_on hg.integrableOn ht.integrableOn
      (measurableSet_chartPatch R).compl
        (fun u hu => densityT_far ν K hβ (hr.trans hrR) hR'.le hB hη hN hrep hFb u hu)) ?_
    rw [setIntegral_const, smul_eq_mul]
    exact mul_le_of_le_one_left (by unfold outsideT; positivity) measureReal_le_one
  change Real.exp (-ε) * ((1 - δ) * refT β B q) ≤ (∫ U in D, F U ∂prodHaarT ν _) ∧
    (∫ U in D, F U ∂prodHaarT ν _) ≤ Real.exp ε * refT β B q + outsideT β R B
  rw [he]
  constructor
  · have hL : L r ⊆ L R := Metric.closedBall_subset_closedBall hrR
    have hcomp (a) (ha : a ∈ L r) : Real.exp (-ε) * gaussT β B q a ≤ Y a := by
      have ha' : ‖a‖ ≤ r := by simpa only [L, Metric.mem_closedBall, dist_zero_right] using ha
      change _ ≤ chartJac a * D.indicator _ (nearT K a)
      rw [indicator_of_mem (hsub a ha')]
      exact (densityT_local ν K hβ hR hB hN hd (ha'.trans hrR)).1
    have hle : c * (∫ a in L r, Y a) ≤ c * (∫ a in L R, Y a) +
        ∫ u in S, G u ∂prodHaarT ν _ := by
      refine le_trans (mul_le_mul_of_nonneg_left ?_ hc) (le_add_of_nonneg_right hs₀)
      exact setIntegral_mono_set hY (ae_of_all _ hY₀) (Filter.Eventually.of_forall hL)
    refine le_trans ?_ (_root_.L7.laplace_lower measurableSet_closedBall hc
      (hY.mono_set hL) hI' hcomp hle)
    refine mul_le_mul_of_nonneg_left ?_ (Real.exp_pos _).le
    have ht := gaussT_tail hβ hB hκ hr (modelT_homogeneous hm) hp hI
    rw [sub_mul, one_mul, refT, mul_left_comm δ]
    exact sub_le_sub_left (mul_le_mul_of_nonneg_left ht hc) _
  · exact _root_.L7.laplace_upper measurableSet_closedBall hc hY hI' hx hU
      (add_le_add le_rfl hs₁)

section Normalize
open scoped Fin.CommRing
variable [∀ i, NeZero (side T b m i)]

omit [ν.IsMulRightInvariant] in
theorem fieldNormalizerT {P R H η : ℝ} (hK : AdjointT K) (hβ : 2 ≤ β)
    (hP : 0 < P) (hH : H ^ 2 ≤ 1 / 2) (hRH : R ≤ H) (hRH' : 8 * P ^ 2 * R ^ 2 ≤ H ^ 2)
    (hp : ∀ i, (side T b m i : ℝ) ≤ P)
    (hd : ∀ x, 2 * ‖x‖ ^ 2 ≤ P ^ 2 * ‖derivativeT T b m x‖ ^ 2)
    (hl : Real.exp (-η) ≤ (1 - gaugeDelta (3 * Fintype.card (SiteT T b m)) β H P) *
      Real.exp (-(gaugeEta β H)))
    (hu : Real.exp (gaugeEta β H) + gaugeEpsilon (Fintype.card (SiteT T b m)) β H P R ≤
      Real.exp η) :
    0 < gaugeB_T T b m β ∧ 1 ≤ β ^ (10 * Fintype.card (SiteT T b m)) * gaugeB_T T b m β ∧
      normalApproxT ν β R (gaugeB_T T b m β) η K := by
  obtain ⟨hi, hB⟩ := gauge_B_lower (derivativeT T b m) hβ hP chartSpace_dim
    (derivativeT_lower hP hd) (derivativeT_upper K hK)
  refine ⟨by unfold gaugeB_T; positivity, hB, fun a ha => ?_⟩
  have hn := normalT_bounds ν K hK hβ hP hH hRH hRH' (shortPathsT hp) hd ha
  exact ⟨hl.trans hn.1, hn.2.trans hu⟩

end Normalize

private theorem sphericalIntegralT {I : Type} [Fintype I] {α : ℝ} (hα : 0 < α) :
    (∫ x : ChartSpace I, Real.exp (-α * ‖x‖ ^ 2)) =
      (Real.sqrt (Real.pi / α)) ^ Module.finrank ℝ (ChartSpace I) := by
  rw [GaussianFourier.integral_rexp_neg_mul_sq_norm hα, Real.sqrt_eq_rpow,
    ← Real.rpow_mul_natCast (by positivity)]
  congr 1
  ring

theorem modelT_mass {κ C : ℝ} (hβ : 0 < β) (hκ : 0 < κ) (hC : 0 < C)
    {q : Tangent1T T b m → ℝ} (hm : Measurable q)
    (hl : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a) (hu : ∀ a, modelT q a ≤ C * ‖a‖ ^ 2) :
    0 < (∫ a, Real.exp (-(β * modelT q a))) ∧
      (Real.sqrt (Real.pi / (β * C))) ^ Module.finrank ℝ (Tangent1T T b m) ≤
        (∫ a, Real.exp (-(β * modelT q a))) := by
  have hi {α : ℝ} (hα : 0 < α) :
      Integrable (fun x : Tangent1T T b m => Real.exp (-α * ‖x‖ ^ 2)) := by
    apply integrable_of_posT
    rw [sphericalIntegralT hα]
    positivity
  have hg : Integrable (fun a => Real.exp (-(β * modelT q a))) := by
    refine (hi (mul_pos hβ hκ)).mono' ?_ (ae_of_all _ fun a => ?_)
    · unfold modelT residualT
      fun_prop
    rw [Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_le_exp]
    linarith [mul_le_mul_of_nonneg_left (hl a) hβ.le]
  suffices hh : (Real.sqrt (Real.pi / (β * C))) ^ Module.finrank ℝ (Tangent1T T b m) ≤
      ∫ a, Real.exp (-(β * modelT q a)) from ⟨lt_of_lt_of_le (by positivity) hh, hh⟩
  rw [← sphericalIntegralT (mul_pos hβ hC)]
  refine integral_mono (hi (mul_pos hβ hC)) hg fun a => ?_
  rw [Real.exp_le_exp]
  linarith [mul_le_mul_of_nonneg_left (hu a) hβ.le]

/-!
## Relatively open classes

A class consists of fields that a gauge transformation brings strictly close to the given background. This condition imposes no divergence constraint on representatives in the chart.
-/

def tubeT (K : ChampT T b m) (R : ℝ) :=
  {U | ∃ g, phiT K (actT g U) < R ^ 2}

theorem tubeT_open (R : ℝ) : IsOpen (tubeT K R) := by
  have he : tubeT K R = ⋃ g, {U | phiT K (actT g U) < R ^ 2} := by
    ext; simp [tubeT]
  rw [he]
  refine isOpen_iUnion fun g => isOpen_lt ?_ continuous_const
  unfold phiT actT
  fun_prop

theorem tubeT_stable (R : ℝ) (g : GaugeT T b m) :
    actT g ⁻¹' tubeT K R = tubeT K R := by
  ext U
  constructor
  · rintro ⟨h, hh⟩
    exact ⟨h * g, by rwa [← actT_mul]⟩
  · rintro ⟨h, hh⟩
    exact ⟨h * g⁻¹, by rw [actT_mul, inv_mul_cancel_right]; exact hh⟩

theorem tubeT_near {R : ℝ} (hR : 0 < R) (hR' : R ≤ 1) {a : Tangent1T T b m}
    (ha : ‖a‖ ≤ R / 4) : nearT K a ∈ tubeT K R := by
  have he (U : ChampT T b m) : actT 1 U = U := by ext e : 1; simp [actT]
  refine ⟨1, ?_⟩
  rw [he]
  have h := (phiT_near K (a := a) (by linarith)).2
  have hs := pow_le_pow_left₀ (norm_nonneg _) ha 2
  nlinarith [sq_pos_of_pos hR, pow_le_pow_left₀ (norm_nonneg a) (show ‖a‖ ≤ 1 by linarith) 2,
    mul_le_of_le_one_left (sq_nonneg ‖a‖) (show ‖a‖ ^ 2 ≤ 1 by nlinarith)]

def CentralT (Z : ChampT T b m) := ∀ e (u : ChartGroup), Z e * u = u * Z e

theorem actT_central {Z : ChampT T b m} (hZ : CentralT Z) (g : GaugeT T b m)
    (U : ChampT T b m) : actT g (U * Z) = actT g U * Z := by
  ext e : 1
  simp only [actT, Pi.mul_apply, mul_assoc]
  rw [hZ]

theorem phiT_translate (Z U : ChampT T b m) :
    phiT (K * Z) (U * Z) = phiT K U := by
  simp [phiT, mul_inv_rev, mul_assoc]

theorem tubeT_translate {Z : ChampT T b m} (hZ : CentralT Z) (R : ℝ) (U : ChampT T b m) :
    U * Z ∈ tubeT (K * Z) R ↔ U ∈ tubeT K R := by
  simp only [tubeT, mem_setOf_eq, actT_central hZ, phiT_translate]


omit [ν.IsMulLeftInvariant] in
theorem classMassT {R : ℝ} {D : Set (ChampT T b m)} (hD : MeasurableSet D)
    {F : ChampT T b m → ℝ} (hF : Measurable F) (hi : IntegrableOn F D (prodHaarT ν _))
    (Z : Bool × Bool → ChampT T b m) (hZ : ∀ j, CentralT (Z j))
    (hs : ∀ j U, U * Z j ∈ D ↔ U ∈ D) (hf : ∀ j U, F (U * Z j) = F U)
    (hcover : ∀ U ∈ D, ∃ j, U ∈ tubeT (K * Z j) R)
    (huniq : ∀ U ∈ D, ∀ j k, U ∈ tubeT (K * Z j) R → U ∈ tubeT (K * Z k) R → j = k) :
    (∫ U in D, F U ∂prodHaarT ν _) =
      4 * ∫ U in D ∩ tubeT K R, F U ∂prodHaarT ν _ := by
  let E := fun j => D ∩ tubeT (K * Z j) R
  have he (j) : MeasurableSet (E j) := hD.inter (tubeT_open _ _).measurableSet
  have hsingle (j) :
      (∫ U, (E j).indicator F U ∂prodHaarT ν _) =
        ∫ U in D ∩ tubeT K R, F U ∂prodHaarT ν _ := by
    have hp := prodHaarT_right ν (Z j)
    have h := integral_map (μ := prodHaarT ν (AreteT T b m)) hp.measurable.aemeasurable
      (hF.indicator (he j)).aestronglyMeasurable
    rw [hp.map_eq] at h
    rw [h, ← integral_indicator (hD.inter (tubeT_open K R).measurableSet)]
    apply integral_congr_ae
    refine ae_of_all _ fun U => ?_
    have heq : U * Z j ∈ E j ↔ U ∈ D ∩ tubeT K R :=
      and_congr (hs j U) (tubeT_translate K (hZ j) R U)
    change (E j).indicator F (U * Z j) = _
    by_cases h : U ∈ D ∩ tubeT K R
    · rw [indicator_of_mem (heq.mpr h), indicator_of_mem h, hf]
    · rw [indicator_of_notMem (mt heq.mp h), indicator_of_notMem h]
  have hid (U) : D.indicator F U = ∑ j, (E j).indicator F U := by
    by_cases hu : U ∈ D
    · obtain ⟨j, hj⟩ := hcover U hu
      rw [Finset.sum_eq_single j, indicator_of_mem hu,
        indicator_of_mem (show U ∈ E j from ⟨hu, hj⟩)]
      · intro k _ hkj
        exact indicator_of_notMem (fun hk => hkj (huniq U hu k j hk.2 hj)) _
      · simp
    rw [indicator_of_notMem hu]
    exact (Finset.sum_eq_zero fun j _ => indicator_of_notMem (fun h => hu h.1) _).symm
  have hii (j) : Integrable ((E j).indicator F) (prodHaarT ν _) :=
    (integrable_indicator_iff (he j)).mpr (hi.mono_set inter_subset_left)
  rw [← integral_indicator hD]
  simp_rw [hid]
  rw [integral_finsetSum _ (fun j _ => hii j)]
  simp_rw [hsingle]
  simp

private theorem phiT_link {U : ChampT T b m} {R : ℝ} (hR : 0 < R)
    (h : phiT K U < R ^ 2) (e : AreteT T b m) :
    ‖(U e : ℍ[ℝ]) - (K e : ℍ[ℝ])‖ < R := by
  have hl := (Finset.single_le_sum (f := fun i =>
    ‖((U i * (K i)⁻¹ : ChartGroup) : ℍ[ℝ]) - 1‖ ^ 2) (fun _ _ => sq_nonneg _)
      (Finset.mem_univ e)).trans_lt h
  have he := norm_mul (((U e * (K e)⁻¹ : ChartGroup) : ℍ[ℝ]) - 1) (K e : ℍ[ℝ])
  rw [sub_mul, one_mul, chartGroup_norm, mul_one] at he
  have hh : ((U e * (K e)⁻¹ : ChartGroup) : ℍ[ℝ]) * (K e : ℍ[ℝ]) = (U e : ℍ[ℝ]) := by
    change ((U e * (K e)⁻¹ * K e : ChartGroup) : ℍ[ℝ]) = _
    rw [inv_mul_cancel_right]
  rw [hh] at he
  rw [he]
  nlinarith

private theorem linkGaugeT (U : ChampT T b m) (g : GaugeT T b m)
    (e : AreteT T b m) :
    (actT g U e : ℍ[ℝ]) * (g (stepT e.2 e.1) : ℍ[ℝ]) =
      (g e.1 : ℍ[ℝ]) * (U e : ℍ[ℝ]) := by
  change ((g e.1 * U e * (g (stepT e.2 e.1))⁻¹ * g (stepT e.2 e.1) : ChartGroup) : ℍ[ℝ]) = _
  rw [inv_mul_cancel_right]
  rfl

private theorem closeGaugeT {K' U : ChampT T b m} {g : GaugeT T b m} {R : ℝ} (hR : 0 < R)
    (h : phiT K U < R ^ 2) (h' : phiT K' (actT g U) < R ^ 2) (e : AreteT T b m) :
    ‖(g e.1 : ℍ[ℝ]) * (K e : ℍ[ℝ]) - (K' e : ℍ[ℝ]) * (g (stepT e.2 e.1) : ℍ[ℝ])‖ ≤
      2 * R := by
  refine le_trans (norm_sub_le_norm_sub_add_norm_sub _
    ((g e.1 : ℍ[ℝ]) * (U e : ℍ[ℝ])) _) ?_
  rw [← mul_sub, norm_mul, chartGroup_norm, one_mul, norm_sub_rev,
    ← linkGaugeT U g e, ← sub_mul, norm_mul, chartGroup_norm, mul_one]
  linarith [phiT_link K hR h e, phiT_link K' hR h' e]

private theorem gaugeDistanceT {K' U : ChampT T b m} {g : GaugeT T b m} {R : ℝ} (hR : 0 < R)
    (h : phiT K U < R ^ 2) (h' : phiT K' (actT g U) < R ^ 2) (e : AreteT T b m)
    (h1 : K e = 1) (h2 : K' e = 1) :
    ‖(g e.1 : ℍ[ℝ]) - (g (stepT e.2 e.1) : ℍ[ℝ])‖ ≤ 2 * R := by
  have hh := closeGaugeT K hR h h' e
  rw [h1, h2] at hh
  change ‖(g e.1 : ℍ[ℝ]) * 1 - 1 * (g (stepT e.2 e.1) : ℍ[ℝ])‖ ≤ _ at hh
  rwa [mul_one, one_mul] at hh

private theorem gaugeDistanceSignT {K' U : ChampT T b m} {g : GaugeT T b m} {R : ℝ}
    (hR : 0 < R) (h : phiT K U < R ^ 2) (h' : phiT K' (actT g U) < R ^ 2)
    (e : AreteT T b m) (h1 : ∀ v : ChartGroup, v * K e = K e * v)
    (h2 : (K' e : ℍ[ℝ]) = -(K e : ℍ[ℝ])) :
    ‖(g e.1 : ℍ[ℝ]) + (g (stepT e.2 e.1) : ℍ[ℝ])‖ ≤ 2 * R := by
  have hh := closeGaugeT K hR h h' e
  have hs : (g e.1 : ℍ[ℝ]) * (K e : ℍ[ℝ]) = (K e : ℍ[ℝ]) * (g e.1 : ℍ[ℝ]) := by
    exact congrArg (fun z : ChartGroup => (z : ℍ[ℝ])) (h1 (g e.1))
  rw [hs, h2, neg_mul, sub_neg_eq_add, ← mul_add, norm_mul, chartGroup_norm, one_mul] at hh
  exact hh

section Separation
open scoped Fin.CommRing
variable [∀ i, NeZero (side T b m i)]

def lineT (T : Box) (b m : ℕ) [∀ i, NeZero (side T b m i)] (i : Dir) (n : ℕ) :
    SiteT T b m := Pi.single i (n : Fin (side T b m i))

theorem lineT_succ (i : Dir) (n : ℕ) :
    stepT i (lineT T b m i n) = lineT T b m i (n + 1) := by
  rw [stepT_add]
  ext j : 1
  by_cases hj : j = i
  · subst j; simp [lineT, basisT]
  simp [lineT, basisT, hj]

theorem lineT_end (i : Dir) : lineT T b m i (side T b m i) = lineT T b m i 0 := by
  simp [lineT]

/-- The two vacua have opposite signs across one long seam of the line. -/
def OppositeT (K K' : ChampT T b m) (i : Dir) :=
  (∀ x : SiteT T b m, (x i).val + 1 ≠ side T b m i → K (x,i) = 1 ∧ K' (x,i) = 1) ∧
  ∀ x : SiteT T b m, (x i).val + 1 = side T b m i →
    (∀ v : ChartGroup, v * K (x,i) = K (x,i) * v) ∧
      (K' (x,i) : ℍ[ℝ]) = -(K (x,i) : ℍ[ℝ])

theorem disjointT {K' : ChampT T b m} {i : Dir} (hopp : OppositeT K K' i)
    {R : ℝ} (hR : 0 < R) (hsmall : (side T b m i : ℝ) * R < 1) :
    Disjoint (tubeT K R) (tubeT K' R) := by
  refine Set.disjoint_left.mpr ?_
  rintro U ⟨g, hg⟩ ⟨h, hh⟩
  let V := actT g U
  let u := h * g⁻¹
  have hh' : phiT K' (actT u V) < R ^ 2 := by
    unfold u V
    rw [actT_mul, inv_mul_cancel_right]
    exact hh
  let n := side T b m i
  let x := lineT T b m i
  have hx (k : ℕ) (hk : k < n) : (x k i).val = k := by
    unfold x lineT
    rw [Pi.single_eq_same, Fin.val_natCast, Nat.mod_eq_of_lt hk]
  have htel (k : ℕ) (hk : k < n) :
      ‖(u (x 0) : ℍ[ℝ]) - (u (x k) : ℍ[ℝ])‖ ≤ (k : ℝ) * (2 * R) := by
    induction k with
    | zero => simp
    | succ k ih =>
      have hnext : (x k i).val + 1 ≠ n := by rw [hx k (by omega)]; omega
      obtain ⟨h₁, h₂⟩ := hopp.1 (x k) hnext
      have hd := gaugeDistanceT K hR hg hh' (x k, i) h₁ h₂
      change ‖(u (x k) : ℍ[ℝ]) - (u (stepT i (x k)) : ℍ[ℝ])‖ ≤ 2 * R at hd
      rw [show stepT i (x k) = x (k+1) from lineT_succ i k] at hd
      refine le_trans (norm_sub_le_norm_sub_add_norm_sub _ (u (x k) : ℍ[ℝ]) _) ?_
      rw [Nat.cast_succ]
      linarith [ih (by omega)]
  have hn : 0 < n := NeZero.pos _
  have hev : (x (n-1) i).val + 1 = n := by rw [hx (n-1) (by omega)]; omega
  obtain ⟨hc, hneg⟩ := hopp.2 _ hev
  have hd := gaugeDistanceSignT K hR hg hh' (x (n-1), i) hc hneg
  have hlast : stepT i (x (n-1)) = x 0 := by
    unfold x
    rw [lineT_succ, Nat.sub_add_cancel hn, lineT_end]
  change ‖(u (x (n-1)) : ℍ[ℝ]) + (u (stepT i (x (n-1))) : ℍ[ℝ])‖ ≤ 2 * R at hd
  rw [hlast] at hd
  have ht := norm_add_le ((u (x 0) : ℍ[ℝ]) - (u (x (n-1)) : ℍ[ℝ]))
    ((u (x (n-1)) : ℍ[ℝ]) + (u (x 0) : ℍ[ℝ]))
  rw [← add_assoc, sub_add_cancel, ← two_smul ℝ, norm_smul, chartGroup_norm] at ht
  have hl := htel (n-1) (by omega)
  rw [Nat.cast_sub hn, Nat.cast_one] at hl
  have htwo : ‖(2 : ℝ)‖ = 2 := by norm_num
  rw [htwo] at ht
  change (n : ℝ) * R < 1 at hsmall
  linarith
end Separation

def magneticIT : ChartGroup :=
  ⟨⟨0,1,0,0⟩, by apply Unitary.mem_iff.mpr; constructor <;> ext <;> norm_num⟩

def magneticJT : ChartGroup :=
  ⟨⟨0,0,1,0⟩, by apply Unitary.mem_iff.mpr; constructor <;> ext <;> norm_num⟩

def magneticT (T : Box) (b m : ℕ) : ChampT T b m := fun e =>
  if (e.1 e.2).val + 1 = side T b m e.2 then
    if e.2 = 0 then magneticIT else if e.2 = 1 then magneticJT else 1
  else 1

set_option maxHeartbeats 650000 in
theorem adjoint_magneticT : AdjointT (magneticT T b m) := by
  rintro a ⟨x,i⟩
  by_cases h : (x i).val + 1 = side T b m i
  · by_cases hi : i = 0 ∨ i = 1
    · rcases hi with rfl | rfl <;> ext <;>
        norm_num [magneticT, h, magneticIT, magneticJT, derivativeT, chartTuple, d0T,
          diffT, transT, imVec, signT, halfShift, show (2 : Colour) ≠ 0 by decide,
          show (2 : Colour) ≠ 1 by decide]
    push Not at hi
    have hh (c : Colour) : halfShift c i = 0 := by
      fin_cases i <;> first | rfl | exact False.elim (hi.1 rfl) | exact False.elim (hi.2 rfl)
    ext <;> simp [magneticT, hi.1, hi.2, derivativeT, chartTuple, d0T, diffT, transT,
      imVec, signT, hh]
  · ext <;> simp [magneticT, h, derivativeT, chartTuple, d0T, diffT, transT, imVec, signT]

def longSignT (j : Bool) : ChartGroup :=
  if j then ⟨-1, by apply Unitary.mem_iff.mpr; constructor <;> simp⟩ else 1

def seamT (T : Box) (b m : ℕ) (j : Bool × Bool) : ChampT T b m := fun e =>
  if (e.1 e.2).val + 1 = side T b m e.2 then
    if e.2 = 2 then longSignT j.1 else if e.2 = 3 then longSignT j.2 else 1
  else 1

theorem longSignT_central (j : Bool) (u : ChartGroup) :
    longSignT j * u = u * longSignT j := by
  cases j
  · simp [longSignT]
  · apply Subtype.ext
    change (-1 : ℍ[ℝ]) * (u : ℍ[ℝ]) = (u : ℍ[ℝ]) * (-1)
    rw [neg_one_mul, mul_neg_one]

theorem seamT_central (j : Bool × Bool) : CentralT (seamT T b m j) := by
  intro e u
  unfold seamT
  split_ifs <;> first | exact longSignT_central _ _ | simp

theorem longSignT_flip {j k : Bool} (h : j ≠ k) :
    (longSignT k : ℍ[ℝ]) = -(longSignT j : ℍ[ℝ]) := by
  cases j <;> cases k <;> simp [longSignT] at *

theorem seamT_zero : seamT T b m (false,false) = 1 := by
  ext e : 1
  simp [seamT, longSignT]

section Separation
open scoped Fin.CommRing
variable [∀ i, NeZero (side T b m i)]

omit [∀ i, NeZero (side T b m i)] in
theorem opposite_seamT {j k : Bool × Bool} (h : j ≠ k) :
    ∃ i, OppositeT (magneticT T b m * seamT T b m j)
      (magneticT T b m * seamT T b m k) i := by
  by_cases h₁ : j.1 ≠ k.1
  · refine ⟨2, fun x hx => ?_, fun x hx => ?_⟩
    · simp [magneticT, seamT, hx]
    · have he (z : Bool × Bool) : (magneticT T b m * seamT T b m z) (x,2) =
          longSignT z.1 := by simp [magneticT, seamT, hx]
      rw [he, he]
      exact ⟨fun v => (longSignT_central _ v).symm, longSignT_flip h₁⟩
  · have h₂ : j.2 ≠ k.2 := fun hh => h (Prod.ext (not_ne_iff.mp h₁) hh)
    refine ⟨3, fun x hx => ?_, fun x hx => ?_⟩
    · simp [magneticT, seamT, hx]
    · have he (z : Bool × Bool) : (magneticT T b m * seamT T b m z) (x,3) =
          longSignT z.2 := by simp [magneticT, seamT, hx]
      rw [he, he]
      exact ⟨fun v => (longSignT_central _ v).symm, longSignT_flip h₂⟩

theorem disjoint_seamT {R : ℝ} (hR : 0 < R)
    (hsmall : ∀ i, (side T b m i : ℝ) * R < 1)
    {j k : Bool × Bool} (h : j ≠ k) :
    Disjoint (tubeT (magneticT T b m * seamT T b m j) R)
      (tubeT (magneticT T b m * seamT T b m k) R) := by
  obtain ⟨i, hi⟩ := opposite_seamT (T := T) (b := b) (m := m) h
  exact disjointT _ hi hR (hsmall i)

def representableT (R : ℝ) (D : Set (ChampT T b m)) :=
  ∀ U ∈ D, ∃ j g a, ‖a‖ ≤ R / 4 ∧ actT g U = nearT (magneticT T b m * seamT T b m j) a

omit [∀ i, NeZero (side T b m i)] in
theorem tubeT_cover {R : ℝ} (hR : 0 < R) (hR' : R ≤ 1) {D : Set (ChampT T b m)}
    (h : representableT R D) (U) (hu : U ∈ D) :
    ∃ j, U ∈ tubeT (magneticT T b m * seamT T b m j) R := by
  obtain ⟨j, g, a, ha, he⟩ := h U hu
  refine ⟨j, ?_⟩
  rw [← tubeT_stable _ R g, mem_preimage, he]
  exact tubeT_near _ hR hR' ha

theorem tubeT_rep {R : ℝ} (hR : 0 < R) (hR' : R ≤ 1)
    (hsmall : ∀ i, (side T b m i : ℝ) * R < 1)
    {D : Set (ChampT T b m)} (h : representableT R D)
    (U) (hu : U ∈ D ∩ tubeT (magneticT T b m) R) :
    ∃ g a, ‖a‖ ≤ R / 4 ∧ actT g U = nearT (magneticT T b m) a := by
  obtain ⟨j, g, a, ha, he⟩ := h U hu.1
  have hj : U ∈ tubeT (magneticT T b m * seamT T b m j) R := by
    rw [← tubeT_stable _ R g, mem_preimage, he]
    exact tubeT_near _ hR hR' ha
  have h₀ : U ∈ tubeT (magneticT T b m * seamT T b m (false,false)) R := by
    rw [seamT_zero, mul_one]
    exact hu.2
  have hij : j = (false,false) := by
    by_contra hn
    exact Set.disjoint_left.mp (disjoint_seamT hR hsmall hn) hj h₀
  rw [hij, seamT_zero, mul_one] at he
  exact ⟨g, a, ha, he⟩

set_option maxHeartbeats 600000 in
/-- Finite-volume Lemma 6. The spectral bounds use dimension 3V for d₀ and 12V for the quadratic model. A Euclidean ball of radius r lies inside the admissible region. One can take t/8 for the region in the paper. -/
theorem laplaceT {P R H d η κ C r : ℝ} (hβ : 2 ≤ β)
    (hP : 0 < P) (hH : H ^ 2 ≤ 1 / 2) (hRH : R ≤ H) (hRH' : 8 * P ^ 2 * R ^ 2 ≤ H ^ 2)
    (hp : ∀ i, (side T b m i : ℝ) ≤ P) (hPR : P * R < 1)
    (hR : 0 < R) (hr : 0 ≤ r) (hrR : r ≤ R / 4)
    (hη : 1 / 2 ≤ Real.exp (-η))
    (hl : Real.exp (-η) ≤ (1 - gaugeDelta (3 * Fintype.card (SiteT T b m)) β H P) *
      Real.exp (-(gaugeEta β H)))
    (hu : Real.exp (gaugeEta β H) + gaugeEpsilon (Fintype.card (SiteT T b m)) β H P R ≤
      Real.exp η)
    {D : Set (ChampT T b m)} (hD : MeasurableSet D) (hs : ∀ g, actT g ⁻¹' D = D)
    (hrep : representableT R D)
    (hsub : ∀ a, ‖a‖ ≤ r → nearT (magneticT T b m) a ∈ D)
    {f : ChampT T b m → ℝ} (hf : Measurable f) (hf₀ : ∀ U, 0 ≤ f U)
    (hi : ∀ g U, U ∈ D → f (actT g U) = f U)
    (hzD : ∀ j U, U * seamT T b m j ∈ D ↔ U ∈ D)
    (hzf : ∀ j U, f (U * seamT T b m j) = f U)
    {q : Tangent1T T b m → ℝ} (hq : Measurable q)
    (hd : ∀ a, ‖a‖ ≤ R → |f (nearT (magneticT T b m) a) - q a| ≤ d)
    (hm : ∀ (c : ℝ) a, q (c • a) = c ^ 2 * q a)
    (hκ : 0 < κ) (hC : 0 < C)
    (hql : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a) (hqu : ∀ a, modelT q a ≤ C * ‖a‖ ^ 2) :
    let Z := ∫ U in D, Real.exp (-(β * f U)) ∂prodHaarT ν _
    let B := gaugeB_T T b m β
    let δ := tailT (Module.finrank ℝ (Tangent1T T b m)) β κ r
    4 * (Real.exp (-lossT β R η d) * ((1 - δ) * refT β B q)) ≤ Z ∧
      Z ≤ 4 * (Real.exp (lossT β R η d) * refT β B q + outsideT β R B) := by
  let V := magneticT T b m
  let E := D ∩ tubeT V R
  let F : ChampT T b m → ℝ := fun U => Real.exp (-(β * f U))
  have hβ' : 0 < β := by linarith
  have hR' : R ^ 2 ≤ 1 / 2 := (pow_le_pow_left₀ hR.le hRH 2).trans hH
  have hR₁ : R ≤ 1 := by nlinarith
  have hsmall (i) := (mul_le_mul_of_nonneg_right (hp i) hR.le).trans_lt hPR
  have hF : Measurable F := by unfold F; fun_prop
  have hFi : IntegrableOn F D (prodHaarT ν _) := by
    refine Integrable.of_bound hF.aestronglyMeasurable 1 (ae_of_all _ fun U => ?_)
    unfold F
    rw [Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_le_one_iff]
    exact neg_nonpos.mpr (mul_nonneg hβ'.le (hf₀ U))
  have hzF (j U) : F (U * seamT T b m j) = F U := by unfold F; rw [hzf]
  have huniq : ∀ U ∈ D, ∀ j k, U ∈ tubeT (V * seamT T b m j) R →
      U ∈ tubeT (V * seamT T b m k) R → j = k := by
    intro U _ j k hj hk
    by_contra hn
    exact Set.disjoint_left.mp (disjoint_seamT hR hsmall hn) hj hk
  have hfour := classMassT ν V hD hF hFi (seamT T b m) seamT_central hzD hzF
    (tubeT_cover hR hR₁ hrep) huniq
  have hE : MeasurableSet E := hD.inter (tubeT_open _ _).measurableSet
  have hEs (g) : actT g ⁻¹' E = E := by
    unfold E
    rw [preimage_inter, hs, tubeT_stable]
  have hsubE (a) (ha : ‖a‖ ≤ r) : nearT V a ∈ E :=
    ⟨hsub a ha, tubeT_near V hR hR₁ (ha.trans hrR)⟩
  obtain ⟨hB, _, hN⟩ := fieldNormalizerT ν V adjoint_magneticT hβ hP hH hRH hRH'
    hp (derivativeT_spectral hp) hl hu
  have hm₀ := (modelT_mass hβ' hκ hC hq hql hqu).1
  have h := laplaceClasseT ν V hβ'.le hR' hB hr (by linarith) hη hN hE hEs
    (tubeT_rep hR hR₁ hsmall hrep) hsubE hf hf₀ (fun g U h => hi g U h.1)
    hd hκ.le hm hql hm₀
  dsimp only
  rw [hfour]
  exact ⟨mul_le_mul_of_nonneg_left h.1 (by norm_num),
    mul_le_mul_of_nonneg_left h.2 (by norm_num)⟩
end Separation

/-!
## Applying SmallActionLandauGauge from the Vide module
-/

section Landau
open scoped Fin.CommRing
open IsolatedVacuum

abbrev widthT (T : Box) (b m : ℕ) := if T = Box.long then 3*m*b else m*b
abbrev VideSiteT (T : Box) (b m : ℕ) := Site b (m*b) (widthT T b m)
abbrev VideFieldT (T : Box) (b m : ℕ) := Field b (m*b) (widthT T b m)

variable [∀ i, NeZero (side T b m i)]

def videEquivT (T : Box) (b m : ℕ) [∀ i, NeZero (side T b m i)] :
    SiteT T b m ≃ VideSiteT T b m where
  toFun x := (ZMod.finEquiv (side T b m 0) (x 0), ZMod.finEquiv (side T b m 1) (x 1),
    ZMod.finEquiv (side T b m 2) (x 2), ZMod.finEquiv (side T b m 3) (x 3))
  invFun y := fun i => match i with
    | 0 => (ZMod.finEquiv (side T b m 0)).symm y.1
    | 1 => (ZMod.finEquiv (side T b m 1)).symm y.2.1
    | 2 => (ZMod.finEquiv (side T b m 2)).symm y.2.2.1
    | 3 => (ZMod.finEquiv (side T b m 3)).symm y.2.2.2
  left_inv x := by funext i; fin_cases i <;> exact RingEquiv.symm_apply_apply _ _
  right_inv y := by
    obtain ⟨y0,y1,y2,y3⟩ := y
    exact Prod.ext (RingEquiv.apply_symm_apply _ _) (Prod.ext (RingEquiv.apply_symm_apply _ _)
      (Prod.ext (RingEquiv.apply_symm_apply _ _) (RingEquiv.apply_symm_apply _ _)))

def videReadT (U : ChampT T b m) : VideFieldT T b m :=
  fun y i => U ((videEquivT T b m).symm y,i)

theorem videReadT_apply (U : ChampT T b m) (x : SiteT T b m) (i : Dir) :
    videReadT U (videEquivT T b m x) i = (U (x,i) : ℍ[ℝ]) := by
  rw [videReadT, Equiv.symm_apply_apply]

theorem videEquivT_step (x : SiteT T b m) (i : Dir) :
    videEquivT T b m (stepT i x) = videEquivT T b m x + IsolatedVacuum.step i := by
  rw [stepT_add]
  fin_cases i <;> simp [videEquivT, IsolatedVacuum.step, basisT]
  · exact congrArg (fun z : ZMod (side T b m 0) => ZMod.finEquiv _ (x 0) + z)
      (map_one (ZMod.finEquiv (side T b m 0)))
  · exact congrArg (fun z : ZMod (side T b m 1) => ZMod.finEquiv _ (x 1) + z)
      (map_one (ZMod.finEquiv (side T b m 1)))
  · exact congrArg (fun z : ZMod (side T b m 2) => ZMod.finEquiv _ (x 2) + z)
      (map_one (ZMod.finEquiv (side T b m 2)))
  · exact congrArg (fun z : ZMod (side T b m 3) => ZMod.finEquiv _ (x 3) + z)
      (map_one (ZMod.finEquiv (side T b m 3)))

private theorem videEndT {n : ℕ} [NeZero n] (x : Fin n) :
    ZMod.finEquiv n x = -1 ↔ x.val + 1 = n := by
  rw [eq_neg_iff_add_eq_zero, ← map_one (ZMod.finEquiv n), ← map_add,
    ← map_zero (ZMod.finEquiv n), (ZMod.finEquiv n).injective.eq_iff, Fin.ext_iff,
    Fin.val_add, Fin.val_one', Nat.add_mod_mod, Fin.val_zero]
  by_cases h : x.val + 1 = n
  · simp [h]
  rw [Nat.mod_eq_of_lt (by have := x.isLt; omega)]
  omega

private theorem videSignT (z : ℤˣ) :
    ((z : ℤ) : ℍ[ℝ]) = (longSignT (decide (z = -1)) : ℍ[ℝ]) := by
  rcases Int.units_eq_one_or z with h | h <;> subst z <;> simp [longSignT]

def videTurnsT (z w : ℤˣ) : Bool × Bool := (decide (z = -1), decide (w = -1))

theorem videVacuumT (z w : ℤˣ) (x : SiteT T b m) (i : Dir) :
    vacuum z w (videEquivT T b m x) i =
      ((magneticT T b m * seamT T b m (videTurnsT z w)) (x,i) : ℍ[ℝ]) := by
  have h₀ : (videEquivT T b m x).1 = -1 ↔ (x 0).val + 1 = side T b m 0 := videEndT (x 0)
  have h₁ : (videEquivT T b m x).2.1 = -1 ↔ (x 1).val + 1 = side T b m 1 := videEndT (x 1)
  have h₂ : (videEquivT T b m x).2.2.1 = -1 ↔ (x 2).val + 1 = side T b m 2 := videEndT (x 2)
  have h₃ : (videEquivT T b m x).2.2.2 = -1 ↔ (x 3).val + 1 = side T b m 3 := videEndT (x 3)
  fin_cases i <;> simp [vacuum, h₀, h₁, h₂, h₃, magneticT, seamT, videTurnsT]
    <;> split_ifs <;> first | rfl | exact videSignT _

def videGaugeT (g : VideSiteT T b m → ℍ[ℝ]) (hg : ∀ y, ‖g y‖ = 1) : GaugeT T b m :=
  fun x => ⟨g (videEquivT T b m x), by
    refine Unitary.mem_iff.mpr ⟨?_, ?_⟩
    · rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, hg]; norm_num
    · rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, hg]; norm_num⟩

def videFormsT (a : VideFieldT T b m) : Tangent1T T b m :=
  WithLp.toLp 2 fun e =>
    let q := a (videEquivT T b m e.1.1) e.1.2
    ![q.imI, q.imJ, q.imK] e.2

theorem videFormsT_im (a : VideFieldT T b m) (ha : ∀ y i, (a y i).re = 0)
    (x : SiteT T b m) (i : Dir) :
    imVec (chartTuple (videFormsT a) (x,i)) = a (videEquivT T b m x) i := by
  ext
  · exact (ha _ _).symm
  · rfl
  · rfl
  · rfl

theorem videFormsT_norm (a : VideFieldT T b m) (ha : ∀ y i, (a y i).re = 0)
    [Fintype (VideSiteT T b m)] :
    ‖videFormsT a‖ ^ 2 = ∑ y, ∑ i, ‖a y i‖ ^ 2 := by
  rw [chartSpace_norm, Fintype.sum_prod_type, ← Equiv.sum_comp (videEquivT T b m)]
  refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun i _ => ?_
  rw [← imVec_sq, videFormsT_im a ha]

theorem videFormsT_near {U : ChampT T b m} {z w : ℤˣ}
    {g : VideSiteT T b m → ℍ[ℝ]} {a : VideFieldT T b m}
    (h : LandauForm (videReadT U) z w g a) (ha : ‖videFormsT a‖ < 1) :
    actT (videGaugeT g h.gauge) U =
      nearT (magneticT T b m * seamT T b m (videTurnsT z w)) (videFormsT a) := by
  funext e
  rcases e with ⟨x,i⟩
  have he := h.field (videEquivT T b m x) i
  rw [videReadT_apply, ← videEquivT_step, videVacuumT] at he
  have hn := Finset.single_le_sum
    (f := fun j => ‖chartTuple (videFormsT a) j‖ ^ 2)
    (fun _ _ => sq_nonneg _) (Finset.mem_univ (x,i))
  rw [← chartSpace_norm] at hn
  have ht : ‖chartTuple (videFormsT a) (x,i)‖ < 1 := by nlinarith [norm_nonneg (videFormsT a)]
  apply Subtype.ext
  change g (videEquivT T b m x) * (U (x,i) : ℍ[ℝ]) *
    star (g (videEquivT T b m (stepT i x))) =
      (chartW (chartTuple (videFormsT a) (x,i)) : ℍ[ℝ]) *
        ((magneticT T b m * seamT T b m (videTurnsT z w)) (x,i) : ℍ[ℝ])
  rw [chartW_coe ht, ← imVec_sq, videFormsT_im a h.imaginary]
  exact he

theorem representable_of_landauT
    [NeZero b] [NeZero (m*b)] [NeZero (widthT T b m)]
    (hLandau : SmallActionLandauGauge) (h₃ : b ≤ m*b) (h₄ : b ≤ widthT T b m)
    {R : ℝ} (hR : 0 ≤ R) (hR' : R ≤ 1) {D : Set (ChampT T b m)}
    (hact : ∀ U ∈ D, action 0 (videReadT U) ≤ 1 / 10 ^ 5)
    (hbound : ∀ U ∈ D, (b : ℝ) ^ 2 * action 0 (videReadT U) ≤ (R / 4) ^ 2) :
    representableT R D := by
  intro U hu
  have hsu : IsSU2 (videReadT U) := fun _ _ => chartGroup_norm _
  obtain ⟨_, z, w, g, a, h, _, ha, _⟩ :=
    hLandau b (m*b) (widthT T b m) h₃ h₄ 0 (videReadT U) hsu (hact U hu)
  have he := (videFormsT_norm (T := T) (b := b) (m := m) a h.imaginary).trans_le
    (ha.trans (hbound U hu))
  have hr : ‖videFormsT a‖ ≤ R / 4 := by nlinarith
  exact ⟨videTurnsT z w, videGaugeT g h.gauge, videFormsT a, hr,
    videFormsT_near h (hr.trans_lt (by linarith))⟩
end Landau

/-!
## Matrices with the corner at site zero
-/

section MatrixField
open scoped Fin.CommRing
open ChartRepresentation

abbrev MatrixSiteT (T : Box) (b m : ℕ) := (i : Dir) → ZMod (side T b m i)
abbrev MatrixLinkT (T : Box) (b m : ℕ) := MatrixSiteT T b m × Dir

variable [∀ i, NeZero (side T b m i)]

def offsetT (T : Box) (b m : ℕ) [∀ i, NeZero (side T b m i)] :
    SiteT T b m ≃ MatrixSiteT T b m where
  toFun x := fun i => ZMod.finEquiv _ (x i) + 1
  invFun y := fun i => (ZMod.finEquiv _).symm (y i - 1)
  left_inv x := by ext i : 1; simp
  right_inv y := by ext i : 1; simp

def edgeEquivT (T : Box) (b m : ℕ) [∀ i, NeZero (side T b m i)] :
    AreteT T b m ≃ MatrixLinkT T b m :=
  Equiv.prodCongr (offsetT T b m) (Equiv.refl _)

theorem offsetT_step (x : SiteT T b m) (i : Dir) :
    offsetT T b m (stepT i x) = offsetT T b m x + Pi.single i 1 := by
  ext j : 1
  rw [stepT_add]
  by_cases hj : j = i
  · subst j; simp [offsetT, basisT]
  simp [offsetT, basisT, hj]

theorem offsetT_corner (x : SiteT T b m) (i : Dir) :
    offsetT T b m x i = 0 ↔ (x i).val + 1 = side T b m i := by
  change ZMod.finEquiv _ (x i) + 1 = 0 ↔ _
  rw [← eq_neg_iff_add_eq_zero, videEndT]

def matrixT (U : ChampT T b m) (e : MatrixLinkT T b m) : ↥matrices :=
  chartToSU2 (U ((edgeEquivT T b m).symm e))

theorem matrixT_apply (U : ChampT T b m) (x : SiteT T b m) (i : Dir) :
    matrixT U (offsetT T b m x, i) = chartToSU2 (U (x,i)) := by
  change matrixT U (edgeEquivT T b m (x,i)) = _
  rw [matrixT, Equiv.symm_apply_apply]

local instance : MeasurableSpace ↥matrices := borel _
local instance : BorelSpace ↥matrices := ⟨rfl⟩

omit [ν.IsMulLeftInvariant] [ν.IsMulRightInvariant] in
theorem matrixT_preserving [ν.IsHaarMeasure] (σ : Measure ↥matrices)
    [σ.IsHaarMeasure] [IsProbabilityMeasure σ] :
    MeasurePreserving (matrixT (T := T) (b := b) (m := m)) (prodHaarT ν _)
      (Measure.pi fun _ => σ) := by
  have hp := (measurePreserving_piCongrLeft (α := fun _ : AreteT T b m => ChartGroup)
    (fun _ => ν) (edgeEquivT T b m).symm).symm
  have hq : MeasurePreserving (fun (u : MatrixLinkT T b m → ChartGroup) e => chartToSU2 (u e))
      (prodHaarT ν _) (Measure.pi fun _ => σ) :=
    measurePreserving_pi _ _ fun _ => chartToSU2_preserving ν σ
  exact hq.comp hp

omit [ν.IsMulLeftInvariant] [ν.IsMulRightInvariant] in
theorem matrixIntegralT [ν.IsHaarMeasure] (σ : Measure ↥matrices)
    [σ.IsHaarMeasure] [IsProbabilityMeasure σ]
    {D : Set (MatrixLinkT T b m → ↥matrices)} (hD : MeasurableSet D)
    {F : (MatrixLinkT T b m → ↥matrices) → ℝ} (hF : Measurable F) :
    (∫ U in D, F U ∂Measure.pi fun _ => σ) =
      ∫ U in matrixT ⁻¹' D, F (matrixT U) ∂prodHaarT ν _ := by
  have hp := matrixT_preserving (T := T) (b := b) (m := m) ν σ
  have he := integral_map (μ := prodHaarT ν (AreteT T b m)) hp.measurable.aemeasurable
    (hF.indicator hD).aestronglyMeasurable
  rw [hp.map_eq, integral_indicator hD] at he
  rw [he, ← integral_indicator (hp.measurable hD)]
  apply integral_congr_ae
  refine ae_of_all _ fun U => ?_
  change D.indicator F (matrixT U) = _
  by_cases h : matrixT U ∈ D
  · rw [indicator_of_mem h, indicator_of_mem (show U ∈ matrixT ⁻¹' D from h)]
  · rw [indicator_of_notMem h, indicator_of_notMem (show U ∉ matrixT ⁻¹' D from h)]
end MatrixField

/-!
## Finite-volume error bound
-/

theorem exterior_relativeT {β R B κ C : ℝ} (hβ : 0 < β) (hκ : 0 < κ)
    (hC : 0 < C) (hB : 0 < B) {q : Tangent1T T b m → ℝ} (hm : Measurable q)
    (hl : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a) (hu : ∀ a, modelT q a ≤ C * ‖a‖ ^ 2)
    (ht : 2 * Real.exp (-(15 * β * R ^ 2 / 32)) ≤ (1/10000 : ℝ) *
      (((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card (AreteT T b m) *
        (Real.sqrt (Real.pi / (β * C))) ^ Module.finrank ℝ (Tangent1T T b m))) :
    outsideT β R B ≤ 1/10000 * refT β B q := by
  rw [outsideT, div_mul_eq_mul_div, refT_eq, ← mul_div_assoc]
  refine div_le_div_of_nonneg_right (ht.trans ?_) hB.le
  exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left
    (modelT_mass hβ hκ hC hm hl hu).2 (by positivity)) (by norm_num)

/-- The factor 4 already counts the four classes. -/
theorem laplace_slackT {G Z δ ε E : ℝ}
    (hG : 0 ≤ G) (hδ : δ ≤ 1 / 10000) (hε : ε ≤ 1 / 5000) (hE : E ≤ 1 / 10000 * G)
    (h : 4 * (Real.exp (-ε) * ((1 - δ) * G)) ≤ Z ∧ Z ≤ 4 * (Real.exp ε * G + E)) :
    (1 - 1 / 1000 : ℝ) * (4 * G) ≤ Z ∧ Z ≤ (1 + 1 / 1000 : ℝ) * (4 * G) := by
  have h₁ : 4999 / 5000 ≤ Real.exp (-ε) := by linarith [Real.add_one_le_exp (-ε)]
  have h₂ : Real.exp ε ≤ 10004 / 10000 := by
    have hh := mul_le_mul_of_nonneg_right h₁ (Real.exp_pos ε).le
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero] at hh
    linarith
  constructor
  · have hp := mul_le_mul h₁ (show 9999/10000 ≤ 1 - δ by linarith) (by norm_num)
      (Real.exp_pos _).le
    linarith [mul_le_mul_of_nonneg_right hp hG, h.1]
  · linarith [mul_le_mul_of_nonneg_right h₂ hG, h.2]

end YM.Copies.L7.Carre

#print axioms YM.Copies.L7.Carre.derivativeT_spectral
#print axioms YM.Copies.L7.Carre.poincareT
#print axioms YM.Copies.L7.Carre.normalT_bounds
#print axioms YM.Copies.L7.Carre.insertionT
#print axioms YM.Copies.L7.Carre.disjoint_seamT
#print axioms YM.Copies.L7.Carre.representable_of_landauT
#print axioms YM.Copies.L7.Carre.laplaceClasseT
#print axioms YM.Copies.L7.Carre.laplaceT

#print axioms YM.Copies.L7.Carre.matrixIntegralT
