/- Adapted from YM.Copies.L7.ChampQuadratique for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampCanaux
import NuitHistoireDeveloppementPauli

/-!
The quadratic term in the Pauli chart. Two frames describe the same wave on ℤ⁴ and on the torus. Translation by offsetT moves the seam. Conjugation by twist depends on the origin but drops out of the norm of the whole row.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre.Dev
open YM.Copies.L7.Dev
open YM.Lattice YM.Wilson YM.RG
open PlanLean2 hiding Site
open scoped Matrix
open Finset

variable {T : Box} {b m : ℕ}

theorem shift_zeroT (u : E0T T b m) : shiftT 0 u = u := by
  apply fourier0T_injective
  funext a l
  simp [shift_fourierT, phaseOffsetT]

theorem shift_stepT (δ : Cover) (i : Dir) (u : E0T T b m) :
    shiftT (δ + step i) u = shiftT δ (shiftPlusT i u) := by
  apply fourier0T_injective
  funext a l
  simp only [shift_fourierT, shiftPlus_fourierT]
  have he (k : Mom) :
      ∑ j : Dir, k j * (((δ + step i : Cover) j : ℤ) : ℝ) =
      (∑ j : Dir, k j * (δ j : ℝ)) + k i := by
    simp only [Pi.add_apply, Int.cast_add, mul_add, sum_add_distrib]
    simp [step, Pi.single_apply, mul_ite]
  simp only [phaseOffsetT, he, Complex.ofReal_add, mul_add, Complex.exp_add, mul_assoc]
  rfl

private theorem cover_inductionT {P : Cover → Prop} (h0 : P 0)
    (hs : ∀ (δ : Cover) (i : Dir), P (δ + step i) ↔ P δ) (δ : Cover) : P δ := by
  have ha (z : Cover) (i : Dir) (d : ℤ) (hz : P z) : P (z + d • step i) := by
    induction d using Int.induction_on with
    | zero => simpa using hz
    | succ d ih =>
      rw [add_smul, one_smul, ← add_assoc]
      exact (hs _ _).mpr ih
    | pred d ih =>
      apply (hs _ i).mp
      rw [sub_smul, one_smul, add_assoc, sub_add_cancel]
      exact ih
  have h := ha _ 3 (δ 3) (ha _ 2 (δ 2) (ha _ 1 (δ 1) (ha _ 0 (δ 0) h0)))
  have he : (0 : Cover) + δ 0 • step 0 + δ 1 • step 1 + δ 2 • step 2 + δ 3 • step 3 = δ := by
    funext j
    fin_cases j <;> simp [step]
  rwa [he] at h

variable [∀ i, NeZero (side T b m i)]

def pointT (T : Box) (b m : ℕ) [∀ i, NeZero (side T b m i)] (z : Cover) : SiteT T b m :=
  (offsetT T b m).symm (modulo (side T b m) z)

theorem point_stepT (z : Cover) (i : Dir) :
    pointT T b m (z + step i) = stepT i (pointT T b m z) := by
  apply (offsetT T b m).injective
  rw [offsetT_step]
  simp only [pointT, Equiv.apply_symm_apply]
  funext j
  by_cases h : j = i
  · subst j; simp [modulo]
  · simp [modulo, h]

def frameColourT (T : Box) (b m : ℕ) (z : Cover) : (Colour → ℝ) →L[ℝ] S.Color :=
  LinearMap.toContinuousLinearMap {
    toFun := fun v => S.adjoint (YM.Copies.L7.Dev.twist (side T b m) z) (colour (WithLp.toLp 2 v))
    map_add' := fun x y => by
      change S.adjoint _ (colour (WithLp.toLp 2 x + WithLp.toLp 2 y)) = _
      rw [colour_add, map_add]
    map_smul' := fun t x => by
      change S.adjoint _ (colour (t • WithLp.toLp 2 x)) = _
      rw [colour_smul, map_smul]; rfl }

theorem frameColour_normT (T : Box) (b m : ℕ) (z : Cover) (v : Colour → ℝ) :
    ‖frameColourT T b m z v‖ ^ 2 = ∑ a, (v a) ^ 2 := by
  change ‖S.adjoint _ (colour (WithLp.toLp 2 v))‖ ^ 2 = _
  rw [S.norm_adjoint, colour_norm, EuclideanSpace.norm_sq_eq]
  simp [Real.norm_eq_abs]

def liftT (z : Cover) (u : E0T T b m) : S.Color :=
  frameColourT T b m z (fun a => u (pointT T b m z, a))

theorem lift_stepT (z : Cover) (i : Dir) (u : E0T T b m) :
    liftT (z + step i) u = liftT z (shiftPlusT i u) := by
  unfold liftT
  rw [point_stepT]
  exact background_adjoint T b m z i
    (WithLp.toLp 2 (fun a => u (stepT i (pointT T b m z),a)))

/-- The same transitions transport negative offsets. Word lengths need no upper bound in terms of the side lengths. -/
theorem lift_shiftT (z δ : Cover) (u : E0T T b m) :
    liftT (z + δ) u = liftT z (shiftT δ u) := by
  suffices H : ∀ d : Cover, ∀ v : E0T T b m, liftT (z+d) v = liftT z (shiftT d v) from H δ u
  apply cover_inductionT
  · intro v; rw [add_zero, shift_zeroT]
  intro d i
  simp only [← add_assoc, lift_stepT, shift_stepT]
  constructor
  · intro h v
    simpa only [shift_cancelT] using h (shiftMinusT i v)
  · exact fun h v => h (shiftPlusT i v)

def coverFormT (A : E1T T b m) : Form S :=
  fun p => liftT p.1 (componentT A p.2)

def edgeReadT (T : Box) (b m : ℕ) [∀ i, NeZero (side T b m i)]
    (x : ChartSpace (Lien (side T b m))) : E1T T b m :=
  fun p => x ((offsetT T b m p.1.1, p.1.2), p.2)

theorem coverForm_eqT (x : ChartSpace (Lien (side T b m))) :
    coverFormT (edgeReadT T b m x) = shifted (YM.Copies.L7.Dev.twist (side T b m)) x := by
  funext p
  simp only [coverFormT, componentT, liftT, edgeReadT, pointT, Equiv.apply_symm_apply]
  rfl

def faceReadT (u : E2T T b m) (q : PlaqAxes) : E0T T b m :=
  fun p => u ((p.1,q),p.2)

theorem curl_liftT (A : E1T T b m) (z : Cover) (q : PlaqAxes) :
    YM.Copies.L7.Dev.curl (coverFormT A) z q = liftT z (faceReadT (d1T A) q) := by
  rw [curl_eq]
  simp only [delta, coverFormT, lift_stepT]
  simp only [liftT, ← map_add, ← map_sub]
  congr 1
  funext a
  let i := q.val.1
  let j := q.val.2
  let p := (pointT T b m z, a)
  change componentT A i p + transT i (componentT A j) p -
      transT j (componentT A i) p - componentT A j p =
    (transT i (componentT A j) p - componentT A j p) -
      (transT j (componentT A i) p - componentT A i p)
  ring


variable {row : Rangs} {w C : ℝ}

theorem canal_liftT (hw : 0 < w) (hrow : ∀ q, Budget row w C q)
    (A : E1T T b m) (z : Cover) (σ : Signed) (q : PlaqAxes) :
    linearRow row (channel (coverFormT A) σ z) q =
      liftT z (faceReadT ((canalT hw hrow σ).mat T b m *ᵥ d1T A) q) := by
  let R := canalT hw hrow σ
  let f (n : ℕ) (a : Colour) :=
    R.coeff q n * R.field (d1T A) q n (pointT T b m z, a)
  have hs : Summable f := by
    refine Summable.of_norm (((R.summable q).mul_right ‖d1T A‖).of_nonneg_of_le
      (fun _ => norm_nonneg _) ?_)
    intro n
    apply (pi_norm_le_iff_of_nonneg (mul_nonneg (abs_nonneg _) (norm_nonneg _))).mpr
    intro a
    dsimp only [f]
    rw [Real.norm_eq_abs, abs_mul]
    refine mul_le_mul_of_nonneg_left (shift_boundT _ ?_ _) (abs_nonneg _)
    exact fun _ => (Real.norm_eq_abs _).ge.trans (norm_le_pi_norm _ _)
  have hv : (fun a => faceReadT (R.mat T b m *ᵥ d1T A) q (pointT T b m z,a)) =
      ∑' n, f n := by
    funext a
    rw [tsum_apply hs, faceReadT, RowT.mat_apply]
  rw [linearRow_eq]
  change _ = frameColourT T b m z (fun a => faceReadT (R.mat T b m *ᵥ d1T A) q
    (pointT T b m z,a))
  rw [hv, ContinuousLinearMap.map_tsum _ hs]
  refine tsum_congr fun n => ?_
  rw [curl_liftT, lift_shiftT, liftT, ← map_smul]; rfl

theorem lift_sumT (u : E2T T b m) :
    (∑ Y : PlanLean2.Site (side T b m), ∑ q : PlaqAxes,
      ‖liftT (rep4 Y) (faceReadT u q)‖^2) = ∑ p, (u p)^2 := by
  rw [← Equiv.sum_comp (offsetT T b m)]
  simp only [liftT, frameColour_normT, pointT, rep_mod, Equiv.symm_apply_apply,
    faceReadT, Fintype.sum_prod_type]

/-- The squared rows carry the factor 1/768. The matrix on 2-forms carries 1/384 before the overall division by two. -/
theorem quadratic_eqT (c : ℝ) (hw : 0 < w) (hrow : ∀ q, Budget row w C q)
    (A : E1T T b m) :
    quadratic c row (side T b m) (coverFormT A) =
      (d1T A ⬝ᵥ (matriceT T b m c hw hrow *ᵥ d1T A)) / 2 := by
  let U := d1T A
  let V (σ : Signed) := (canalT hw hrow σ).mat T b m *ᵥ U
  let f (u : E2T T b m) (Y : PlanLean2.Site (side T b m)) (q : PlaqAxes) :=
    ‖liftT (rep4 Y) (faceReadT u q)‖^2
  have he (u : E2T T b m) : (∑ Y, ∑ q, f u Y q) = ∑ p, (u p)^2 := lift_sumT u
  have hs : (∑ Y, ∑ q, ∑ σ, f (V σ) Y q) = ∑ σ, ∑ Y, ∑ q, f (V σ) Y q := by
    calc
      _ = ∑ Y, ∑ σ, ∑ q, f (V σ) Y q := sum_congr rfl fun _ _ => sum_comm
      _ = _ := sum_comm
  unfold quadratic
  simp_rw [curl_liftT, canal_liftT hw hrow]
  change (∑ Y, ∑ q, (c * (f U Y q / 2) + (1/768) * ∑ σ, f (V σ) Y q)) =
    (U ⬝ᵥ (rangsMatT T b m c (canalT hw hrow) *ᵥ U)) / 2
  simp only [sum_add_distrib, ← mul_sum, ← sum_div]
  rw [hs, rangs_energyT]
  simp only [he, V]
  ring

theorem quadratic_chartT (c : ℝ) (hw : 0 < w) (hrow : ∀ q, Budget row w C q)
    (x : ChartSpace (Lien (side T b m))) :
    let A := edgeReadT T b m x
    let F := FT T b m
    quadratic c row (side T b m) (shifted (YM.Copies.L7.Dev.twist (side T b m)) x) =
      (A ⬝ᵥ ((Fᵀ * matriceT T b m c hw hrow * F) *ᵥ A)) / 2 := by
  intro A F
  rw [← coverForm_eqT (T := T) (b := b) (m := m) x, quadratic_eqT c hw hrow, ← Matrix.mulVec_mulVec,
    ← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec _ Fᵀ, Matrix.vecMul_transpose]
  simp only [F, A, FT_apply]

#print axioms YM.Copies.L7.Carre.Dev.quadratic_chartT
end YM.Copies.L7.Carre.Dev
