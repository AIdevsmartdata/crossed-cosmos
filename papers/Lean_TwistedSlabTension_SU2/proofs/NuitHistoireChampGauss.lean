/- Adapted from YM.Copies.L7.ChampGauss for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampSymbole
import YM.Copies.L7.LogDet
import YM.Copies.L7.Determinant

/-!
The gauge determinant and Fourier log determinant use the same twisted matrices. We evaluate the Gaussian ratio for four classes and two central gauges.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre
open Finset Matrix
open scoped Matrix

variable {T : Box} {b m : ℕ} {σ C c : ℝ} {Q : Symbol}
  {q : Matrix (I2T T b m) (I2T T b m) ℝ}

theorem oneForm_LD (Q : Symbol) (k : Mom) :
    oneForm Q k = ldOneForm Q k := rfl

theorem relativeLog_LD (Q : Symbol) (k : Mom) :
    relativeLog Q k = ldRelative Q k := rfl

theorem longPart_LD (k : Mom) : longPart k = (ldRow (ldGrad k))ᴴ * ldRow (ldGrad k) := by
  ext i j
  simp only [Matrix.mul_apply, Fintype.sum_unique, Matrix.conjTranspose_apply,
    ldRow, star_star, longPart]
  rfl

theorem det_oneForm_ne_zeroT (hQ : Admissible Q σ C c) (a : Colour) (l : Mode T b m) :
    (oneForm Q (momentum (T := T) (b := b) (m := m) a l)).det ≠ 0 := by
  let k := momentum (T := T) (b := b) (m := m) a l
  obtain ⟨J, hJ, _⟩ := ld_wilson_inverse hQ.lower_pos k (lam_momentum_posT a l)
    (Q k) (hQ.elliptic k)
  have he : ((lam k : ℂ)⁻¹ • oneForm Q k) * J = 1 := by
    rw [oneForm, longPart_LD]
    exact hJ
  rw [Matrix.smul_mul] at he
  have he' : oneForm Q k * ((lam k : ℂ)⁻¹ • J) = 1 := by rw [Matrix.mul_smul, he]
  apply_fun Matrix.det at he'
  rw [Matrix.det_mul, Matrix.det_one] at he'
  exact left_ne_zero_of_mul_eq_one he'

theorem det_L1T_ne_zero (hb : 0 < b) (hm : 0 < m)
    (hq : HasSymbolT q Q) (hQ : Admissible Q σ C c) : (L1T q).det ≠ 0 := by
  have h : ((L1T q).det : ℂ) ≠ 0 := by
    rw [det_L1T hb hm hq]
    exact prod_ne_zero_iff.mpr fun a _ => prod_ne_zero_iff.mpr fun l _ =>
      det_oneForm_ne_zeroT hQ a l
  exact_mod_cast h

/-- The longitudinal projection from the site Laplacian. -/
def projectionT (T : Box) (b m : ℕ) :=
  DT T b m * (L0T T b m)⁻¹ * (DT T b m)ᵀ

def gaugeBT (q : Matrix (I2T T b m) (I2T T b m) ℝ) :=
  (FT T b m)ᵀ * q * FT T b m + projectionT T b m

theorem det_splitT (hb : 0 < b) (hm : 0 < m) (q : Matrix (I2T T b m) (I2T T b m) ℝ) :
    (L1T q).det = (gaugeBT q).det * (L0T T b m).det :=
  det_gauge_split _ _ q _ (FT_DT T b m) (L0T_inv T hb hm)


/-- Positivity of the symbol at shifted frequencies implies positivity of the real face matrix. -/
theorem HasSymbolT.posSemidef (hb : 0 < b) (hm : 0 < m)
    (hq : HasSymbolT q Q) (hQ : Admissible Q σ C c) : q.PosSemidef := by
  let X := FourierT.X T b m Face
  let B := blockDiagonal (fun p : SpectreT T b m => Q (FourierT.mom p))
  let V := (vol T b m : ℂ)
  have hv : V ≠ 0 := by unfold V; exact_mod_cast (vol_posT T hb hm).ne'
  have he : X.mat * FourierT.coeM q = B * X.mat := FourierT.symbol_inter hq
  have he' : X.matᴴ * B * X.mat = V • FourierT.coeM q := by
    rw [Matrix.mul_assoc, ← he, ← Matrix.mul_assoc, X.gram' hv, Matrix.smul_mul, Matrix.one_mul]
  have hB : Bᴴ = B := by
    unfold B
    rw [Matrix.blockDiagonal_conjTranspose]
    simp only [(hQ.hermitian _).eq]
  have hqt : FourierT.coeM qᵀ = FourierT.coeM q := by
    have ha := FourierT.BasisChange.adj X X hv he
    rw [hB, ← he] at ha
    have ht := congrArg (fun M => X.matᴴ * M) ha
    simp only [← Matrix.mul_assoc, X.gram' hv, Matrix.smul_mul, Matrix.one_mul] at ht
    exact (smul_right_injective _ hv) ht
  have hpos (w : Face × SpectreT T b m → ℂ) : 0 ≤ (star w ⬝ᵥ (B *ᵥ w)).re := by
    rw [dotProduct, Fintype.sum_prod_type, sum_comm, Complex.re_sum]
    refine sum_nonneg fun p _ => ?_
    simp only [Pi.star_apply, B, FourierT.bd_vec]
    exact le_trans (mul_nonneg hQ.lower_pos.le (sum_nonneg fun _ _ => sq_nonneg _))
      (hQ.elliptic (FourierT.mom p) (fun i => w (i,p)))
  apply Matrix.posSemidef_iff_dotProduct_mulVec.mpr
  constructor
  · ext i j
    have hh := congrArg (fun A => A i j) hqt
    simpa [FourierT.coeM] using hh
  intro u
  let w : I2T T b m → ℂ := fun i => u i
  have hw : star w ⬝ᵥ (FourierT.coeM q *ᵥ w) = ((star u ⬝ᵥ (q *ᵥ u) : ℝ) : ℂ) := by
    unfold w
    rw [FourierT.coeM_vec]
    simp [dotProduct]
  have ht := hpos (X.mat *ᵥ w)
  rw [Matrix.star_mulVec, ← Matrix.dotProduct_mulVec, Matrix.mulVec_mulVec,
    Matrix.mulVec_mulVec, he', Matrix.smul_mulVec, dotProduct_smul,
    smul_eq_mul, hw] at ht
  have hv' : (0 : ℝ) < vol T b m := by exact_mod_cast vol_posT T hb hm
  simp only [V, ← Complex.ofReal_natCast, ← Complex.ofReal_mul, Complex.ofReal_re] at ht
  exact nonneg_of_mul_nonneg_right ht hv'

theorem det_L1T_pos (hb : 0 < b) (hm : 0 < m) (hq : HasSymbolT q Q)
    (hQ : Admissible Q σ C c) : 0 < (L1T q).det := by
  have hh : (L1T q).PosSemidef := by
    simpa only [L1T, Matrix.conjTranspose_eq_transpose_of_trivial] using
      ((hq.posSemidef hb hm hQ).conjTranspose_mul_mul_same (FT T b m)).add
        (Matrix.posSemidef_self_mul_conjTranspose (DT T b m))
  exact lt_of_le_of_ne hh.det_nonneg (det_L1T_ne_zero hb hm hq hQ).symm

theorem det_gaugeBT_pos (hb : 0 < b) (hm : 0 < m) (hq : HasSymbolT q Q)
    (hQ : Admissible Q σ C c) : 0 < (gaugeBT q).det := by
  have h1 := det_L1T_pos hb hm hq hQ
  rw [det_splitT hb hm q] at h1
  exact pos_of_mul_pos_left h1 (det_L0T_pos T hb hm).le

theorem four_classesT (hb : 0 < b) (hm : 0 < m) (hq : HasSymbolT q Q)
    (hQ : Admissible Q σ C c) (β : ℝ) :
    let V := (vol T b m : ℝ)
    let w := Real.log (2 * Real.pi ^ 2)
    let z := Real.log (2 * Real.pi / β)
    4 * (Real.exp (-4*V*w + (12*V/2)*z - (1/2)*Real.log (gaugeBT q).det) /
      (2 * Real.exp (-V*w + (3*V/2)*z - (1/2)*Real.log (L0T T b m).det))) =
    principal Q T b m β := by
  intro V w z
  rw [four_classes_log V w z _ _ _ (det_L0T_pos T hb hm) (det_gaugeBT_pos hb hm hq hQ)
    (det_splitT hb hm q), principal, logGaussian_eqT β hb hm hq hQ.hermitian
      (det_L1T_ne_zero hb hm hq hQ)]

#print axioms YM.Copies.L7.Carre.det_L1T_ne_zero
#print axioms YM.Copies.L7.Carre.det_splitT
#print axioms YM.Copies.L7.Carre.four_classesT
end YM.Copies.L7.Carre
