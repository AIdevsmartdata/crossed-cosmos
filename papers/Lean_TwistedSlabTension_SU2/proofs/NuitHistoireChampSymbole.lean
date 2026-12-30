/- Adapted from YM.Copies.L7.ChampSymbole for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampPoincare

/-!
Real matrices of the twisted derivatives and their Fourier blocks. The only extra input for the face operator is its action on frequencies. The transform is unnormalized. Its common volume factor cancels when taking adjoints.
-/

set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre
open Finset Matrix
open scoped Matrix

abbrev I0T (T : Box) (b m : ℕ) := SiteT T b m × Colour
abbrev I1T (T : Box) (b m : ℕ) := AreteT T b m × Colour
abbrev I2T (T : Box) (b m : ℕ) := (SiteT T b m × Face) × Colour
abbrev SpectreT (T : Box) (b m : ℕ) := Colour × Mode T b m

variable {T : Box} {b m : ℕ}

def d0LinearT (T : Box) (b m : ℕ) : E0T T b m →ₗ[ℝ] E1T T b m where
  toFun := d0T
  map_add' v w := by funext p; simp [d0T, diffT, transT]; ring
  map_smul' t v := by funext p; simp [d0T, diffT, transT]; ring

def d1LinearT (T : Box) (b m : ℕ) : E1T T b m →ₗ[ℝ] E2T T b m where
  toFun := d1T
  map_add' A B := by funext p; simp [d1T, componentT, diffT, transT]; ring
  map_smul' t A := by funext p; simp [d1T, componentT, diffT, transT]; ring

def DT (T : Box) (b m : ℕ) : Matrix (I1T T b m) (I0T T b m) ℝ :=
  LinearMap.toMatrix' (d0LinearT T b m)

def FT (T : Box) (b m : ℕ) : Matrix (I2T T b m) (I1T T b m) ℝ :=
  LinearMap.toMatrix' (d1LinearT T b m)

theorem DT_apply (v : E0T T b m) : DT T b m *ᵥ v = d0T v :=
  LinearMap.toMatrix'_mulVec _ _

theorem FT_apply (v : E1T T b m) : FT T b m *ᵥ v = d1T v :=
  LinearMap.toMatrix'_mulVec _ _

theorem FT_DT (T : Box) (b m : ℕ) : FT T b m * DT T b m = 0 := by
  apply Matrix.mulVec_injective
  funext v
  rw [← mulVec_mulVec, DT_apply, FT_apply, d1T_d0T, zero_mulVec]

def L0T (T : Box) (b m : ℕ) := (DT T b m)ᵀ * DT T b m
def L1T (q : Matrix (I2T T b m) (I2T T b m) ℝ) :=
  (FT T b m)ᵀ * q * FT T b m + DT T b m * (DT T b m)ᵀ

def HasSymbolT (q : Matrix (I2T T b m) (I2T T b m) ℝ) (Q : Symbol) : Prop :=
  ∀ (v : E2T T b m) (a : Colour) (l : Mode T b m),
    fourier2T (q *ᵥ v) a l =
      Q (momentum (T := T) (b := b) (m := m) a l) *ᵥ fourier2T v a l

namespace FourierT

section MatrixTools
variable {I J K I' J' : Type}

def coeM (A : Matrix J I ℝ) : Matrix J I ℂ := A.map (Complex.ofRealHom : ℝ → ℂ)

theorem coeM_mul [Fintype J] (A : Matrix K J ℝ) (B : Matrix J I ℝ) :
    coeM (A * B) = coeM A * coeM B := by
  ext i j
  simp [coeM, Matrix.mul_apply]

theorem coeM_add (A B : Matrix J I ℝ) :
    coeM (A + B) = coeM A + coeM B := by
  ext i j
  simp [coeM]

theorem coeM_transpose (A : Matrix J I ℝ) :
    coeM Aᵀ = (coeM A)ᴴ := by
  ext i j
  simp [coeM]

theorem coeM_det [Fintype I] [DecidableEq I] (A : Matrix I I ℝ) :
    (A.det : ℂ) = (coeM A).det := Complex.ofRealHom.map_det A

theorem coeM_vec [Fintype I] (A : Matrix J I ℝ) (u : I → ℝ) :
    coeM A *ᵥ (fun i => (u i : ℂ)) = fun j => ((A *ᵥ u) j : ℂ) := by
  funext j
  simp [coeM, mulVec, dotProduct]

theorem bd_vec [Fintype I] [Fintype K] [DecidableEq K] (M : K → Matrix J I ℂ) (u : I × K → ℂ) (j : J) (k : K) :
    (blockDiagonal M *ᵥ u) (j,k) = (M k *ᵥ (fun i => u (i,k))) j := by
  simp [Matrix.mulVec, dotProduct, Fintype.sum_prod_type, blockDiagonal_apply, ite_mul]

/-- Intertwining on real vectors suffices by applying it to columns. -/
theorem inter [Fintype I] [Fintype J] [Fintype I'] [DecidableEq I] {X : Matrix I' I ℂ} {Y : Matrix J' J ℂ}
    {A : Matrix J I ℝ} {M : Matrix J' I' ℂ}
    (h : ∀ u : I → ℝ, Y *ᵥ (fun j => ((A *ᵥ u) j : ℂ)) =
        M *ᵥ (X *ᵥ (fun i => (u i : ℂ)))) :
    Y * coeM A = M * X := by
  ext j i
  have he := h (Pi.single i 1)
  have hc : (fun r : I => (((Pi.single i 1 : I → ℝ) r) : ℂ)) = Pi.single i 1 := by
    funext r
    simp [Pi.single_apply, apply_ite Complex.ofReal]
  rw [← coeM_vec, hc, Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, Matrix.mulVec_single_one,
    Matrix.mulVec_single_one] at he
  exact congrFun he j

/-- An isometry up to the volume factor. -/
structure BasisChange (I J : Type) [Fintype I] [Fintype J] [DecidableEq J] (v : ℂ) where
  idx : J ≃ I
  mat : Matrix J I ℂ
  gram : mat * matᴴ = v • (1 : Matrix J J ℂ)

variable {v : ℂ} [Fintype I] [Fintype J] [DecidableEq I] [DecidableEq J]

theorem BasisChange.gram' (X : BasisChange I J v) (hv : v ≠ 0) :
    X.matᴴ * X.mat = v • (1 : Matrix I I ℂ) := by
  let e := X.idx
  let A := X.mat.submatrix id e
  let B := X.matᴴ.submatrix e id
  have h : A * B = v • (1 : Matrix J J ℂ) := by
    unfold A B
    rw [Matrix.submatrix_mul_equiv, X.gram]
    rfl
  have h1 : A * (v⁻¹ • B) = 1 := by
    rw [Matrix.mul_smul, h, inv_smul_smul₀ hv]
  have h2 : B * A = v • (1 : Matrix J J ℂ) := by
    rw [← mul_eq_one_comm.mp h1, Matrix.smul_mul, smul_inv_smul₀ hv]
  have h3 : B * A = (X.matᴴ * X.mat).submatrix e e :=
    Matrix.submatrix_mul_equiv _ _ e (Equiv.refl J) e
  rw [h3] at h2
  ext i j
  obtain ⟨i,rfl⟩ := e.surjective i
  obtain ⟨j,rfl⟩ := e.surjective j
  simpa [submatrix_apply, Matrix.one_apply] using congrArg (fun M => M i j) h2

omit [DecidableEq I] in
theorem BasisChange.adj [Fintype I'] [Fintype J'] [DecidableEq I'] [DecidableEq J']
    (X : BasisChange I I' v) (Y : BasisChange J J' v)
    (hv : v ≠ 0) {A : Matrix J I ℝ} {M : Matrix J' I' ℂ}
    (h : Y.mat * coeM A = M * X.mat) :
    X.mat * coeM Aᵀ = Mᴴ * Y.mat := by
  have hh := congrArg (fun L => Lᴴ) h
  simp only [Matrix.conjTranspose_mul] at hh
  have he := congrArg (fun L => X.mat * L * Y.mat) hh
  rw [← Matrix.mul_assoc, Matrix.mul_assoc _ Y.matᴴ, Y.gram' hv,
    Matrix.mul_smul, Matrix.mul_one, ← Matrix.mul_assoc X.mat X.matᴴ, X.gram,
    Matrix.smul_mul, Matrix.smul_mul, Matrix.one_mul] at he
  rw [coeM_transpose]
  exact (smul_right_injective _ hv) he

theorem BasisChange.det (X : BasisChange I J v) (hv : v ≠ 0)
    {A : Matrix I I ℝ} {M : Matrix J J ℂ}
    (h : X.mat * coeM A = M * X.mat) : (A.det : ℂ) = M.det := by
  let e := X.idx
  let W := X.mat.submatrix id e
  have he : W * (coeM A).submatrix e e = M * W := by
    rw [show W * (coeM A).submatrix e e = (X.mat * coeM A).submatrix id e from
      Matrix.submatrix_mul_equiv _ _ _ e e, h]
    exact (Matrix.submatrix_mul_equiv _ _ id (Equiv.refl J) e).symm
  have hW : W * Wᴴ = v • (1 : Matrix J J ℂ) := by
    change W * X.matᴴ.submatrix e id = _
    unfold W
    rw [Matrix.submatrix_mul_equiv, X.gram]
    rfl
  have h1 : W * (v⁻¹ • Wᴴ) = 1 := by rw [Matrix.mul_smul, hW, inv_smul_smul₀ hv]
  have hne : W.det ≠ 0 := by
    apply_fun Matrix.det at h1
    rw [Matrix.det_mul, Matrix.det_one] at h1
    exact left_ne_zero_of_mul_eq_one h1
  apply_fun Matrix.det at he
  rw [Matrix.det_mul, Matrix.det_mul, Matrix.det_submatrix_equiv_self, mul_comm M.det] at he
  rw [coeM_det]
  exact mul_left_cancel₀ hne he

omit [Fintype I] [DecidableEq I] [DecidableEq J] in
theorem inter_mul [Fintype K]
    [Fintype I'] [Fintype J'] {K' : Type} [Fintype K']
    {X : Matrix I' I ℂ} {Y : Matrix J' J ℂ} {Z : Matrix K' K ℂ}
    {A : Matrix J I ℝ} {M : Matrix J' I' ℂ} {B : Matrix K J ℝ} {N : Matrix K' J' ℂ}
    (hB : Z * coeM B = N * Y) (hA : Y * coeM A = M * X) :
    Z * coeM (B * A) = (N * M) * X := by
  rw [coeM_mul, ← Matrix.mul_assoc, hB, Matrix.mul_assoc, hA, Matrix.mul_assoc]

omit [Fintype I] [DecidableEq I] [DecidableEq J] in
theorem inter_add [Fintype I']
    {X : Matrix I' I ℂ} {Y : Matrix J' J ℂ}
    {A B : Matrix J I ℝ} {M N : Matrix J' I' ℂ}
    (hA : Y * coeM A = M * X) (hB : Y * coeM B = N * X) :
    Y * coeM (A + B) = (M + N) * X := by
  rw [coeM_add, Matrix.mul_add, hA, hB, Matrix.add_mul]

end MatrixTools

def X0 (T : Box) (b m : ℕ) :
    BasisChange (I0T T b m) (Unit × SpectreT T b m) (vol T b m) where
  idx := { toFun := fun p => (p.2.2,p.2.1), invFun := fun p => ((),p.2,p.1)
           left_inv := fun _ => rfl, right_inv := fun _ => rfl }
  mat := Matrix.of fun p q => if q.2 = p.2.1 then star (waveT p.2.1 p.2.2 q.1) else 0
  gram := by
    ext ⟨_,a,l⟩ ⟨_,c,r⟩
    rw [Matrix.mul_apply, Fintype.sum_prod_type, Matrix.smul_apply, Matrix.one_apply]
    by_cases h : a = c
    · subst c
      simpa [Matrix.conjTranspose_apply, ite_mul, mul_ite, fourierT] using fourierT_wave a l r
    · simp [Matrix.conjTranspose_apply, ite_mul, h]

def X (T : Box) (b m : ℕ) (D : Type) [Fintype D] [DecidableEq D] :
    BasisChange ((SiteT T b m × D) × Colour) (D × SpectreT T b m) (vol T b m) where
  idx := { toFun := fun p => ((p.2.2,p.1),p.2.1), invFun := fun p => (p.1.2,p.2,p.1.1)
           left_inv := fun _ => rfl, right_inv := fun _ => rfl }
  mat := Matrix.of fun p q => if q.2 = p.2.1 then
    (if q.1.2 = p.1 then star (waveT p.2.1 p.2.2 q.1.1) else 0) else 0
  gram := by
    ext ⟨i,a,l⟩ ⟨j,c,r⟩
    rw [Matrix.mul_apply, Fintype.sum_prod_type, Matrix.smul_apply, Matrix.one_apply]
    by_cases hij : i = j
    · subst j
      by_cases h : a = c
      · subst c
        simpa [Fintype.sum_prod_type, Matrix.conjTranspose_apply, ite_mul, mul_ite,
          fourierT] using fourierT_wave a l r
      · simp [Matrix.conjTranspose_apply, ite_mul, h]
    · simp [Fintype.sum_prod_type, Matrix.conjTranspose_apply, ite_mul, hij]

theorem X0_apply (u : E0T T b m) (p : Unit × SpectreT T b m) :
    ((X0 T b m).mat *ᵥ fun j => (u j : ℂ)) p = fourier0T u p.2.1 p.2.2 := by
  simp [X0, fourier0T, fourierT, Matrix.mulVec, dotProduct, Fintype.sum_prod_type, ite_mul]

theorem X_apply {D : Type} [Fintype D] [DecidableEq D]
    (u : ((SiteT T b m × D) × Colour) → ℝ) (p : D × SpectreT T b m) :
    ((X T b m D).mat *ᵥ fun j => (u j : ℂ)) p =
      fourierT p.2.1 (fun x => u ((x,p.1),p.2.1)) p.2.2 := by
  simp [X, fourierT, Matrix.mulVec, dotProduct, Fintype.sum_prod_type, ite_mul]

abbrev mom (p : SpectreT T b m) :=
  momentum (T := T) (b := b) (m := m) p.1 p.2

def g (p : SpectreT T b m) : Matrix Dir Unit ℂ := Matrix.of fun i _ => grad (mom p) i
def f (p : SpectreT T b m) := curl (mom p)

theorem grad_inter (T : Box) (b m : ℕ) :
    (X T b m Dir).mat * coeM (DT T b m) = blockDiagonal g * (X0 T b m).mat := by
  apply inter
  intro u
  funext p
  rcases p with ⟨i,a,l⟩
  rw [DT_apply, X_apply, bd_vec]
  simp only [X0_apply]
  simp only [Matrix.mulVec, dotProduct, Fintype.sum_unique, g, Matrix.of_apply]
  exact fourierT_d0 u a l i

theorem curl_inter (T : Box) (b m : ℕ) :
    (X T b m Face).mat * coeM (FT T b m) = blockDiagonal f * (X T b m Dir).mat := by
  apply inter
  intro u
  funext p
  rcases p with ⟨i,a,l⟩
  rw [FT_apply, X_apply, bd_vec]
  simp only [X_apply]
  exact congrFun (fourierT_d1 u a l) i

theorem symbol_inter {q : Matrix (I2T T b m) (I2T T b m) ℝ} {Q : Symbol}
    (hq : HasSymbolT q Q) :
    (X T b m Face).mat * coeM q = blockDiagonal (fun p => Q (mom p)) * (X T b m Face).mat := by
  apply inter
  intro u
  funext p
  rcases p with ⟨i,a,l⟩
  rw [X_apply, bd_vec]
  simp only [X_apply]
  exact congrFun (hq u a l) i

theorem g_gram_det (p : SpectreT T b m) :
    ((g p)ᴴ * g p).det = (lam (mom p) : ℂ) := by
  rw [Matrix.det_unique, Matrix.mul_apply, lam_sumT, Complex.ofReal_sum]
  refine sum_congr rfl fun i _ => ?_
  simp only [Matrix.conjTranspose_apply, g, Matrix.of_apply]
  rw [mul_comm, Complex.star_def, Complex.mul_conj, Complex.normSq_eq_norm_sq]

theorem g_outer (p : SpectreT T b m) : g p * (g p)ᴴ = longPart (mom p) := by
  ext i j
  simp only [Matrix.mul_apply, Fintype.sum_unique, Matrix.conjTranspose_apply,
    g, Matrix.of_apply, longPart]

theorem L0_inter (T : Box) (hb : 0 < b) (hm : 0 < m) :
    (X0 T b m).mat * coeM (L0T T b m) =
      blockDiagonal (fun p => (g p)ᴴ * g p) * (X0 T b m).mat := by
  have h := grad_inter T b m
  have hv : (vol T b m : ℂ) ≠ 0 := by exact_mod_cast (vol_posT T hb hm).ne'
  have ha := BasisChange.adj (X0 T b m) (X T b m Dir) hv h
  refine (inter_mul ha h).trans ?_
  rw [blockDiagonal_conjTranspose, ← blockDiagonal_mul]
  rfl

theorem L1_inter (hb : 0 < b) (hm : 0 < m)
    {q : Matrix (I2T T b m) (I2T T b m) ℝ} {Q : Symbol} (hq : HasSymbolT q Q) :
    (X T b m Dir).mat * coeM (L1T q) =
      blockDiagonal (fun p => oneForm Q (mom p)) * (X T b m Dir).mat := by
  have hv : (vol T b m : ℂ) ≠ 0 := by exact_mod_cast (vol_posT T hb hm).ne'
  have hD := grad_inter T b m
  have hF := curl_inter T b m
  have hd := BasisChange.adj (X0 T b m) (X T b m Dir) hv hD
  have hf := BasisChange.adj (X T b m Dir) (X T b m Face) hv hF
  have he : (fun p : SpectreT T b m => oneForm Q (mom p)) =
      (fun p => (f p)ᴴ * Q (mom p) * f p) + (fun p => g p * (g p)ᴴ) := by
    funext p
    erw [Pi.add_apply, g_outer]
    rfl
  refine (inter_add (inter_mul (inter_mul hf (symbol_inter hq)) hF) (inter_mul hD hd)).trans ?_
  rw [blockDiagonal_conjTranspose, blockDiagonal_conjTranspose,
    ← blockDiagonal_mul, ← blockDiagonal_mul, ← blockDiagonal_mul,
    ← blockDiagonal_add, he]
  rfl

end FourierT

open FourierT

/-- Determinant of the site Laplacian. The product counts all three colors and every real mode by complexification. -/
theorem det_L0T (T : Box) (hb : 0 < b) (hm : 0 < m) :
    (L0T T b m).det = ∏ a : Colour, ∏ l : Mode T b m,
      lam (momentum (T := T) (b := b) (m := m) a l) := by
  have hv : (vol T b m : ℂ) ≠ 0 := by exact_mod_cast (vol_posT T hb hm).ne'
  apply Complex.ofReal_injective
  rw [BasisChange.det (X0 T b m) hv (L0_inter T hb hm), Matrix.det_blockDiagonal, Fintype.prod_prod_type]
  simp only [g_gram_det, Complex.ofReal_prod, mom]

/-- The real determinant of the complete link operator is the product of the complex 4 × 4 determinants, with no additional square root. -/
theorem det_L1T (hb : 0 < b) (hm : 0 < m)
    {q : Matrix (I2T T b m) (I2T T b m) ℝ} {Q : Symbol} (hq : HasSymbolT q Q) :
    ((L1T q).det : ℂ) = ∏ a : Colour, ∏ l : Mode T b m,
      (oneForm Q (momentum (T := T) (b := b) (m := m) a l)).det := by
  have hv : (vol T b m : ℂ) ≠ 0 := by exact_mod_cast (vol_posT T hb hm).ne'
  rw [BasisChange.det (X T b m Dir) hv (L1_inter hb hm hq), Matrix.det_blockDiagonal,
    Fintype.prod_prod_type]

theorem lam_momentum_posT (a : Colour) (l : Mode T b m) :
    0 < lam (momentum (T := T) (b := b) (m := m) a l) := by
  apply pos_of_mul_pos_right _ (sq_nonneg (b:ℝ))
  exact lt_of_lt_of_le (by norm_num) (lam_lowerT a l)

theorem det_L0T_pos (T : Box) (hb : 0 < b) (hm : 0 < m) :
    0 < (L0T T b m).det := by
  rw [det_L0T T hb hm]
  exact prod_pos fun a _ => prod_pos fun l _ => lam_momentum_posT a l

theorem L0T_inv (T : Box) (hb : 0 < b) (hm : 0 < m) :
    (L0T T b m)⁻¹ * ((DT T b m)ᵀ * DT T b m) = 1 :=
  Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr (det_L0T_pos T hb hm).ne')

theorem det_oneForm_realT {Q : Symbol} (hh : ∀ k, (Q k).IsHermitian) (k : Mom) :
    ((oneForm Q k).det.re : ℂ) = (oneForm Q k).det := by
  have hp : (longPart k)ᴴ = longPart k := by
    ext i j
    simp only [longPart, Matrix.conjTranspose_apply, star_mul, star_star]
  have hw : (oneForm Q k)ᴴ = oneForm Q k := by
    simp only [oneForm, Matrix.conjTranspose_add, Matrix.conjTranspose_mul,
      Matrix.conjTranspose_conjTranspose, hp, (hh k).eq, Matrix.mul_assoc]
  have hs : star (oneForm Q k).det = (oneForm Q k).det := by
    rw [← Matrix.det_conjTranspose, hw]
  have hi := congrArg Complex.im hs
  simp only [Complex.star_def, Complex.conj_im] at hi
  apply Complex.ext
  · rfl
  · rw [Complex.ofReal_im]; linarith

theorem det_L1T_real (hb : 0 < b) (hm : 0 < m)
    {q : Matrix (I2T T b m) (I2T T b m) ℝ} {Q : Symbol} (hq : HasSymbolT q Q)
    (hh : ∀ k, (Q k).IsHermitian) :
    (L1T q).det = ∏ a : Colour, ∏ l : Mode T b m,
      (oneForm Q (momentum (T := T) (b := b) (m := m) a l)).det.re := by
  apply Complex.ofReal_injective
  rw [det_L1T hb hm hq]
  simp only [Complex.ofReal_prod, det_oneForm_realT hh]


/-- Taking the real logarithm of a nonzero determinant. If the full determinant is nonzero, its product formula implies the same for every Hermitian block. -/
theorem modeSum_ellT (hb : 0 < b) (hm : 0 < m)
    {q : Matrix (I2T T b m) (I2T T b m) ℝ} {Q : Symbol} (hq : HasSymbolT q Q)
    (hh : ∀ k, (Q k).IsHermitian) (h1 : (L1T q).det ≠ 0) :
    modeSum T b m (ell Q) =
      Real.log (L0T T b m).det - (1/2:ℝ) * Real.log (L1T q).det := by
  let d (a : Colour) (l : Mode T b m) :=
    (oneForm Q (momentum (T := T) (b := b) (m := m) a l)).det.re
  rw [det_L1T_real hb hm hq hh] at h1
  have hd (a : Colour) (l : Mode T b m) : d a l ≠ 0 :=
    (prod_ne_zero_iff.mp (prod_ne_zero_iff.mp h1 a (mem_univ _))) l (mem_univ _)
  rw [det_L0T T hb hm, det_L1T_real hb hm hq hh]
  rw [Real.log_prod (fun a _ => (prod_pos (fun l _ => lam_momentum_posT a l)).ne'),
    Real.log_prod (fun a _ => prod_ne_zero_iff.mpr (fun l _ => hd a l)), mul_sum, ← sum_sub_distrib]
  refine sum_congr rfl fun a _ => ?_
  rw [Real.log_prod (fun l _ => (lam_momentum_posT a l).ne'),
    Real.log_prod (fun l _ => hd a l), mul_sum, ← sum_sub_distrib]
  rfl

theorem logGaussian_eqT (β : ℝ) (hb : 0 < b) (hm : 0 < m)
    {q : Matrix (I2T T b m) (I2T T b m) ℝ} {Q : Symbol} (hq : HasSymbolT q Q)
    (hh : ∀ k, (Q k).IsHermitian) (h1 : (L1T q).det ≠ 0) :
    logGaussian Q T b m β =
      (vol T b m : ℝ) * (-3 * Real.log (2 * Real.pi ^ 2) +
         (9/2 : ℝ) * Real.log (2 * Real.pi / β)) +
      Real.log (L0T T b m).det - (1/2:ℝ) * Real.log (L1T q).det := by
  rw [logGaussian, modeSum_ellT hb hm hq hh h1, add_sub_assoc]

#print axioms YM.Copies.L7.Carre.logGaussian_eqT

#print axioms YM.Copies.L7.Carre.FT_DT
#print axioms YM.Copies.L7.Carre.det_L0T
#print axioms YM.Copies.L7.Carre.det_L1T
end YM.Copies.L7.Carre
