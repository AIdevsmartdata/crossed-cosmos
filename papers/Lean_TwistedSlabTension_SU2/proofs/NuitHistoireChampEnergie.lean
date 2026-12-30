/- Adapted from YM.Copies.L7.ChampEnergie for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampGauss
import NuitHistoireChampRangs

/-!
The same constants control the finite-volume model and the symbol. In the Fourier basis the Wilson identity acts component by component.
-/
set_option autoImplicit false
set_option maxHeartbeats 450000
noncomputable section
namespace YM.Copies.L7.Carre
open Finset Matrix FourierT
open scoped Matrix

variable {T : Box} {b m : ℕ} {σ C c : ℝ} {Q : Symbol}
  {q : Matrix (I2T T b m) (I2T T b m) ℝ}

theorem wilsonT (k : Mom) :
    oneForm (fun _ => 1) k = (lam k : ℂ) • (1 : Matrix Dir Dir ℂ) := by
  have he : longPart k = (ldRow (ldGrad k))ᴴ * ldRow (ldGrad k) := by
    ext i j
    simp [longPart, Matrix.mul_apply, ldRow, ldGrad, grad]
  rw [oneForm, Matrix.mul_one, he]
  exact ld_wilson_identity k

private theorem block_applyT {I J K : Type} [Fintype I] [Fintype J] [Fintype K] [DecidableEq K]
    (M : K → Matrix J J ℂ) (A : Matrix I I ℝ) (X : Matrix (J × K) I ℂ)
    (h : X * coeM A = (blockDiagonal M : Matrix (J × K) (J × K) ℂ) * X)
    (u : I → ℝ) (j : J) (k : K) :
    (X *ᵥ fun i => ((A *ᵥ u) i : ℂ)) (j,k) =
    (M k *ᵥ (fun l => (X *ᵥ fun i => (u i : ℂ)) (l,k))) j := by
  rw [← bd_vec, ← coeM_vec, Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, h]

theorem scalar_laplaceT (hb : 0 < b) (hm : 0 < m) (u : E0T T b m)
    (a : Colour) (l : Mode T b m) :
    fourier0T (L0T T b m *ᵥ u) a l = (lam (mom (a,l)) : ℂ) * fourier0T u a l := by
  have ht := block_applyT (fun p : SpectreT T b m => (g p)ᴴ * g p)
    (L0T T b m) (X0 T b m).mat (L0_inter T hb hm) u () (a,l)
  have hd := g_gram_det (a,l)
  rw [Matrix.det_unique] at hd
  simp only [X0_apply] at ht
  simp only [Matrix.mulVec, dotProduct, Fintype.sum_unique, hd] at ht
  exact ht

theorem wilson_componentT (hb : 0 < b) (hm : 0 < m) (u : E1T T b m) (i : Dir) :
    componentT (L1T 1 *ᵥ u) i = L0T T b m *ᵥ componentT u i := by
  apply fourier0T_injective
  funext a l
  have ht := block_applyT (fun p : SpectreT T b m => oneForm (fun _ => 1) (mom p))
    (L1T (1 : Matrix (I2T T b m) (I2T T b m) ℝ)) (X T b m Dir).mat
    (L1_inter hb hm (HasSymbolT.one T b m)) u i (a,l)
  simp only [wilsonT, Matrix.smul_mulVec, Matrix.one_mulVec, Pi.smul_apply, smul_eq_mul,
    X_apply] at ht
  simp only [scalar_laplaceT hb hm]
  exact ht

theorem wilson_energyT (hb : 0 < b) (hm : 0 < m) (u : E1T T b m) :
    (∑ p, (FT T b m *ᵥ u) p ^ 2) + (∑ p, ((DT T b m)ᵀ *ᵥ u) p ^ 2) =
      ∑ i : Dir, ∑ p, d0T (componentT u i) p ^ 2 := by
  have h0 (v : E0T T b m) : v ⬝ᵥ (L0T T b m *ᵥ v) = ∑ p, d0T v p ^ 2 := by
    rw [L0T, ← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, Matrix.vecMul_transpose, DT_apply]
    simp only [dotProduct, sq]
  calc
    _ = u ⬝ᵥ (L1T 1 *ᵥ u) := by
      rw [L1T, Matrix.mul_one, Matrix.add_mulVec, dotProduct_add,
        ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec,
        Matrix.vecMul_transpose, Matrix.dotProduct_mulVec u (DT T b m), ← Matrix.mulVec_transpose]
      simp only [dotProduct, sq]
    _ = ∑ i, componentT u i ⬝ᵥ componentT (L1T 1 *ᵥ u) i := by
      simp only [dotProduct, Fintype.sum_prod_type, componentT]
      rw [sum_comm]
    _ = _ := by simp only [wilson_componentT hb hm, h0]

#print axioms wilson_energyT

private theorem energy_nonnegT (hb : 0 < b) (hm : 0 < m)
    (hq : HasSymbolT q Q)
    (hp : ∀ (k : Mom) (v : Face → ℂ), 0 ≤ (star v ⬝ᵥ (Q k *ᵥ v)).re)
    (u : E2T T b m) : 0 ≤ u ⬝ᵥ (q *ᵥ u) := by
  let X := FourierT.X T b m Face
  let B := blockDiagonal (fun p : SpectreT T b m => Q (FourierT.mom p))
  let V := (vol T b m : ℂ)
  have hv : V ≠ 0 := by unfold V; exact_mod_cast (vol_posT T hb hm).ne'
  have he : X.mat * FourierT.coeM q = B * X.mat := FourierT.symbol_inter hq
  have he' : X.matᴴ * B * X.mat = V • FourierT.coeM q := by
    rw [Matrix.mul_assoc, ← he, ← Matrix.mul_assoc, X.gram' hv, Matrix.smul_mul, Matrix.one_mul]
  have hpos (w : Face × SpectreT T b m → ℂ) : 0 ≤ (star w ⬝ᵥ (B *ᵥ w)).re := by
    rw [dotProduct, Fintype.sum_prod_type, sum_comm, Complex.re_sum]
    refine sum_nonneg fun p _ => ?_
    simp only [Pi.star_apply, B, FourierT.bd_vec]
    exact hp (FourierT.mom p) (fun i => w (i,p))
  let w : I2T T b m → ℂ := fun i => u i
  have hw : star w ⬝ᵥ (FourierT.coeM q *ᵥ w) = ((u ⬝ᵥ (q *ᵥ u) : ℝ) : ℂ) := by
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

private theorem scalar_energyT (v : Face → ℂ) (t : ℝ) :
    (star v ⬝ᵥ (((t:ℂ) • (1 : Matrix Face Face ℂ)) *ᵥ v)).re =
      t * ∑ i, ‖v i‖ ^ 2 := by
  rw [Matrix.smul_mulVec, Matrix.one_mulVec, dotProduct_smul, smul_eq_mul,
    Complex.re_ofReal_mul, dotProduct, Complex.re_sum]
  congr 1
  refine sum_congr rfl fun i _ => ?_
  simp [Complex.mul_re, Complex.sq_norm, Complex.normSq_apply]

private theorem lower_symbolT (hQ : Admissible Q σ C c) (k : Mom) (v : Face → ℂ) :
    c * ∑ i, ‖v i‖ ^ 2 ≤ (star v ⬝ᵥ (Q k *ᵥ v)).re := hQ.elliptic k v

private theorem upper_symbolT (hQ : Admissible Q σ C c) (k : Mom) (v : Face → ℂ) :
    (star v ⬝ᵥ (Q k *ᵥ v)).re ≤ (6*C) * ∑ i, ‖v i‖ ^ 2 := by
  obtain ⟨E, hR, _, hE⟩ := hQ.extension
  have hc := hQ.bound_pos.le
  have hm (i j : Face) : ‖Q k i j‖ ≤ C := by
    rw [← hR]
    exact hE _ (fun a => by simpa using hQ.strip_pos) i j
  have hi (i j : Face) :
      (star (v i) * (Q k i j * v j)).re ≤ C/2 * (‖v i‖^2 + ‖v j‖^2) := by
    refine (Complex.re_le_norm _).trans ?_
    rw [norm_mul, norm_mul, norm_star]
    apply (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (hm i j)
      (norm_nonneg _)) (norm_nonneg _)).trans
    nlinarith [mul_nonneg hc (sq_nonneg (‖v i‖ - ‖v j‖))]
  calc
    _ ≤ ∑ i : Face, ∑ j : Face, C/2 * (‖v i‖^2 + ‖v j‖^2) := by
      simp only [Matrix.mulVec, dotProduct, Pi.star_apply, mul_sum, Complex.re_sum]
      exact sum_le_sum fun i _ => sum_le_sum fun j _ => hi i j
    _ = _ := by
      simp only [← mul_sum, sum_add_distrib, sum_const, card_univ, nsmul_eq_mul, ← mul_sum,
        show Fintype.card Face = 6 by decide]
      ring


theorem energy_limitsT (hb : 0 < b) (hm : 0 < m)
    (hq : HasSymbolT q Q) (hQ : Admissible Q σ C c) (u : E2T T b m) :
    c * (u ⬝ᵥ u) ≤ u ⬝ᵥ (q *ᵥ u) ∧ u ⬝ᵥ (q *ᵥ u) ≤ 6*C * (u ⬝ᵥ u) := by
  have he {r : Matrix (I2T T b m) (I2T T b m) ℝ} {S : Symbol} (hr : HasSymbolT r S)
      (hp : ∀ (k : Mom) (v : Face → ℂ), 0 ≤ (star v ⬝ᵥ (S k *ᵥ v)).re) :=
    energy_nonnegT hb hm hr hp u
  constructor
  · have hh := he (hq.add ((HasSymbolT.one T b m).smul (-c))) (by
      intro k v
      rw [Matrix.add_mulVec, dotProduct_add, Complex.add_re, scalar_energyT]
      linarith [lower_symbolT hQ k v])
    rw [Matrix.add_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec, dotProduct_add,
      dotProduct_smul, smul_eq_mul] at hh
    linarith
  · have hh := he (((HasSymbolT.one T b m).smul (6*C)).add (hq.smul (-1))) (by
      intro k v
      rw [Matrix.add_mulVec, dotProduct_add, Complex.add_re, scalar_energyT,
        Matrix.smul_mulVec, dotProduct_smul, smul_eq_mul, Complex.re_ofReal_mul]
      linarith [upper_symbolT hQ k v])
    simp only [Matrix.add_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec, dotProduct_add,
      dotProduct_smul, smul_eq_mul] at hh
    linarith

theorem projection_gradT (hb : 0 < b) (hm : 0 < m) :
    (DT T b m)ᵀ * projectionT T b m = (DT T b m)ᵀ := by
  have h := Matrix.mul_nonsing_inv (L0T T b m)
    (isUnit_iff_ne_zero.mpr (det_L0T_pos T hb hm).ne')
  rw [projectionT, ← Matrix.mul_assoc, ← Matrix.mul_assoc,
    ← L0T, h, Matrix.one_mul]

theorem projection_eqT (hb : 0 < b) (hm : 0 < m) (u : E1T T b m) :
    u ⬝ᵥ (projectionT T b m *ᵥ u) =
    (projectionT T b m *ᵥ u) ⬝ᵥ (projectionT T b m *ᵥ u) := by
  let v := (L0T T b m)⁻¹ *ᵥ ((DT T b m)ᵀ *ᵥ u)
  have he : projectionT T b m *ᵥ u = DT T b m *ᵥ v := by
    rw [projectionT, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec]
  have hp := congrArg (fun M => M *ᵥ u) (projection_gradT hb hm (T := T))
  rw [← Matrix.mulVec_mulVec, he] at hp
  rw [he, Matrix.dotProduct_mulVec u (DT T b m), Matrix.dotProduct_mulVec _ (DT T b m),
    ← Matrix.mulVec_transpose, ← Matrix.mulVec_transpose, hp]


theorem projection_limitsT (hb : 0 < b) (hm : 0 < m) (u : E1T T b m) :
    (∑ p, ((DT T b m)ᵀ *ᵥ u) p ^ 2) ≤ 16 * (u ⬝ᵥ (projectionT T b m *ᵥ u)) ∧
    u ⬝ᵥ (projectionT T b m *ᵥ u) ≤ ∑ p, u p ^ 2 := by
  let p := projectionT T b m *ᵥ u
  let v := (DT T b m)ᵀ *ᵥ u
  have he : u ⬝ᵥ p = p ⬝ᵥ p := projection_eqT hb hm u
  have hp : (DT T b m)ᵀ *ᵥ p = v := by
    unfold p v
    rw [Matrix.mulVec_mulVec, projection_gradT hb hm]
  have hv : ∑ j, v j ^ 2 = p ⬝ᵥ d0T v := by
    rw [← DT_apply, Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hp]
    simp only [dotProduct, sq]
  change (∑ j, v j ^ 2) ≤ 16 * (u ⬝ᵥ p) ∧ u ⬝ᵥ p ≤ _
  rw [he]
  constructor
  · have h : p ⬝ᵥ d0T v ≤ 8 * (p ⬝ᵥ p) + (∑ j, d0T v j ^ 2) / 32 := by
      simp only [dotProduct, mul_sum, sum_div, ← sum_add_distrib]
      exact sum_le_sum fun i _ => by nlinarith [sq_nonneg (16 * p i - d0T v i)]
    linarith [(poincare0T hb hm v).2]
  · have h : 2 * (u ⬝ᵥ p) ≤ (∑ j, u j ^ 2) + (p ⬝ᵥ p) := by
      simp only [dotProduct, mul_sum, ← sum_add_distrib]
      exact sum_le_sum fun i _ => by nlinarith [sq_nonneg (u i - p i)]
    linarith

def coercivityT (b : ℕ) (c : ℝ) := 2 * min c (1/16) / (b:ℝ)^2


theorem gauge_limitsT (hb : 0 < b) (hm : 0 < m) (hq : HasSymbolT q Q)
    (hQ : Admissible Q σ C c) (u : E1T T b m) :
    coercivityT b c * (∑ i, u i ^ 2) ≤ (u ⬝ᵥ (gaugeBT q *ᵥ u)) / 2 ∧
    (u ⬝ᵥ (gaugeBT q *ᵥ u)) / 2 ≤ (48*C+1/2) * (∑ i, u i ^ 2) := by
  obtain ⟨hl,hu⟩ := poincare1T hb hm u
  rw [← wilson_energyT hb hm] at hl hu
  rw [gaugeBT, Matrix.add_mulVec, dotProduct_add, ← Matrix.mulVec_mulVec,
    ← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
  obtain ⟨hlq,huq⟩ := energy_limitsT hb hm hq hQ (FT T b m *ᵥ u)
  obtain ⟨hlp,hup⟩ := projection_limitsT hb hm u
  have hf : 0 ≤ ∑ p, (FT T b m *ᵥ u) p ^ 2 := sum_nonneg fun _ _ => sq_nonneg _
  have hd : 0 ≤ ∑ p, ((DT T b m)ᵀ *ᵥ u) p ^ 2 := sum_nonneg fun _ _ => sq_nonneg _
  rw [show (FT T b m *ᵥ u) ⬝ᵥ (FT T b m *ᵥ u) = ∑ p, (FT T b m *ᵥ u) p ^ 2
    by simp only [dotProduct, sq]] at hlq huq
  constructor
  · rw [coercivityT, div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
    let t := min c (1/16)
    have ht : 0 ≤ t := le_min hQ.lower_pos.le (by norm_num)
    have hc : t ≤ c := min_le_left _ _
    have hs : t ≤ 1/16 := min_le_right _ _
    have h : t * ((∑ p, (FT T b m *ᵥ u) p ^ 2) + (∑ p, ((DT T b m)ᵀ *ᵥ u) p ^ 2)) ≤
        (FT T b m *ᵥ u) ⬝ᵥ (q *ᵥ (FT T b m *ᵥ u)) + u ⬝ᵥ (projectionT T b m *ᵥ u) := by
      rw [mul_add]
      exact add_le_add ((mul_le_mul_of_nonneg_right hc hf).trans hlq)
        ((mul_le_mul_of_nonneg_right hs hd).trans (by linarith))
    linarith only [mul_le_mul_of_nonneg_left hl ht,
      mul_le_mul_of_nonneg_left h (sq_nonneg (b:ℝ))]
  · linarith only [hup, huq, mul_le_mul_of_nonneg_left hu hQ.bound_pos.le,
      mul_nonneg hQ.bound_pos.le hd]

#print axioms gauge_limitsT

end YM.Copies.L7.Carre
