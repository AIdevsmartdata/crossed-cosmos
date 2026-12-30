/- Adapted from YM.Copies.L7.ChampRangs for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import NuitHistoireChampSymbole

/-!
Rows of words on the cover have integer offsets of unbounded length. Each translation includes the signs from crossing seams. The Fourier series uses the original offsets.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre
open Finset Matrix
open scoped Matrix

variable {T : Box} {b m : ℕ}

def shiftPlusT (i : Dir) : Module.End ℝ (E0T T b m) where
  toFun := transT i
  map_add' u v := by funext p; simp [transT, mul_add]
  map_smul' t v := by funext p; simp [transT, mul_left_comm]

def shiftMinusT (i : Dir) : Module.End ℝ (E0T T b m) where
  toFun u p :=
    let x := (stepEquivT i).symm p.1
    signT i x p.2 * u (x, p.2)
  map_add' u v := by funext p; simp [mul_add]
  map_smul' t v := by funext p; simp [mul_left_comm]

theorem shift_cancelT (i : Dir) (u : E0T T b m) :
    shiftPlusT i (shiftMinusT i u) = u := by
  funext p
  let e : Equiv.Perm (SiteT T b m) := stepEquivT i
  change signT i p.1 p.2 * (signT i (e.symm (e p.1)) p.2 *
    u (e.symm (e p.1), p.2)) = _
  rw [e.symm_apply_apply, ← mul_assoc, ← sq, signT_sq, one_mul]

def shiftAxisT (i : Dir) : ℤ → Module.End ℝ (E0T T b m)
  | .ofNat n => shiftPlusT i ^ n
  | .negSucc n => shiftMinusT i ^ (n + 1)

def shiftT (δ : Dir → ℤ) : Module.End ℝ (E0T T b m) :=
  shiftAxisT 0 (δ 0) * shiftAxisT 1 (δ 1) * shiftAxisT 2 (δ 2) * shiftAxisT 3 (δ 3)

theorem shiftPlus_fourierT (i : Dir) (u : E0T T b m) (a : Colour) (l : Mode T b m) :
    fourier0T (shiftPlusT i u) a l = phaseT a l i * fourier0T u a l := by
  change fourier0T (transT i u) a l = _
  simpa only [fourier0T, transT, Complex.ofReal_mul]
    using fourierT_step a (fun x => (u (x,a) : ℂ)) l i

theorem shiftMinus_fourierT (i : Dir) (u : E0T T b m) (a : Colour) (l : Mode T b m) :
    fourier0T (shiftMinusT i u) a l = (phaseT a l i)⁻¹ * fourier0T u a l := by
  have he := shiftPlus_fourierT i (shiftMinusT i u) a l
  rw [shift_cancelT] at he
  rw [he, inv_mul_cancel_left₀ (show phaseT a l i ≠ 0 from Complex.exp_ne_zero _)]

private theorem shift_powerT (F : Module.End ℝ (E0T T b m))
    (a : Colour) (l : Mode T b m) (z : ℂ)
    (h : ∀ u, fourier0T (F u) a l = z * fourier0T u a l) (n : ℕ) (u : E0T T b m) :
    fourier0T ((F ^ n) u) a l = z ^ n * fourier0T u a l := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ', Module.End.mul_apply, h, ih, pow_succ' z, mul_assoc]

theorem shiftAxis_fourierT (i : Dir) (z : ℤ) (u : E0T T b m) (a : Colour) (l : Mode T b m) :
    fourier0T (shiftAxisT i z u) a l =
      Complex.exp (Complex.I * ((FourierT.mom (a,l) i * (z : ℝ) : ℝ) : ℂ)) *
      fourier0T u a l := by
  cases z with
  | ofNat n =>
    rw [shiftAxisT, shift_powerT _ a l _ (fun u => shiftPlus_fourierT i u a l)]
    unfold phaseT FourierT.mom
    rw [← Complex.exp_nat_mul, show Int.ofNat n = (n:ℤ) from rfl]
    push_cast
    ring_nf
  | negSucc n =>
    rw [shiftAxisT, shift_powerT _ a l _ (fun u => shiftMinus_fourierT i u a l)]
    unfold phaseT FourierT.mom
    rw [inv_pow, ← Complex.exp_nat_mul, ← Complex.exp_neg]
    push_cast
    ring_nf

def phaseOffsetT (k : Mom) (δ : Dir → ℤ) :=
  Complex.exp (Complex.I * ((∑ i, k i * (δ i : ℝ) : ℝ) : ℂ))

theorem shift_fourierT (δ : Dir → ℤ) (u : E0T T b m) (a : Colour) (l : Mode T b m) :
    fourier0T (shiftT δ u) a l = phaseOffsetT (FourierT.mom (a,l)) δ * fourier0T u a l := by
  simp only [shiftT, Module.End.mul_apply, shiftAxis_fourierT,
    phaseOffsetT, Fin.sum_univ_four, Complex.ofReal_add, mul_add, Complex.exp_add, mul_assoc]

private lemma shift_power_boundT (F : Module.End ℝ (E0T T b m)) (D : ℝ)
    (h : ∀ u : E0T T b m, (∀ p, |u p| ≤ D) → ∀ p, |F u p| ≤ D)
    (n : ℕ) {u : E0T T b m} (hu : ∀ p, |u p| ≤ D) : ∀ p, |(F ^ n) u p| ≤ D := by
  induction n with
  | zero => exact hu
  | succ n ih => rw [pow_succ', Module.End.mul_apply]; exact h _ ih

private lemma shiftAxis_boundT (i : Dir) (z : ℤ) {D : ℝ}
    {u : E0T T b m} (hu : ∀ p, |u p| ≤ D) : ∀ p, |shiftAxisT i z u p| ≤ D := by
  cases z with
  | ofNat n =>
    exact shift_power_boundT (shiftPlusT i) D (fun v hv p => by
      change |signT i p.1 p.2 * v (stepT i p.1,p.2)| ≤ D
      unfold signT; split <;> simpa using hv (stepT i p.1,p.2)) _ hu
  | negSucc n =>
    exact shift_power_boundT (shiftMinusT i) D (fun v hv p => by
      let x := (stepEquivT i).symm p.1
      change |signT i x p.2 * v (x,p.2)| ≤ D
      unfold signT; split <;> simpa using hv (x,p.2)) _ hu

theorem shift_boundT (δ : Dir → ℤ) {D : ℝ} {u : E0T T b m} (hu : ∀ p, |u p| ≤ D) :
    ∀ p, |shiftT δ u p| ≤ D :=
  shiftAxis_boundT 0 (δ 0) (shiftAxis_boundT 1 (δ 1) (shiftAxis_boundT 2 (δ 2)
    (shiftAxis_boundT 3 (δ 3) hu)))


structure RowT where
  shift : Face → ℕ → Dir → ℤ
  input : Face → ℕ → Face
  coeff : Face → ℕ → ℝ
  summable : ∀ q, Summable (fun n => |coeff q n|)

namespace RowT

variable (R : RowT)

def symbol (k : Mom) : Matrix Face Face ℂ := Matrix.of fun q i =>
  ∑' n, if R.input q n = i then
    (R.coeff q n : ℂ) * phaseOffsetT k (R.shift q n) else 0

def field (u : E2T T b m) (q : Face) (n : ℕ) : E0T T b m :=
  shiftT (R.shift q n) (fun p => u ((p.1, R.input q n), p.2))

theorem summable_field (u : E2T T b m) (q : Face) (p : I0T T b m) :
    Summable (fun n => R.coeff q n * R.field u q n p) := by
  refine Summable.of_norm (((R.summable q).mul_right ‖u‖).of_nonneg_of_le
    (fun _ => norm_nonneg _) ?_)
  intro n
  rw [Real.norm_eq_abs, abs_mul]
  refine mul_le_mul_of_nonneg_left (shift_boundT _ ?_ p) (abs_nonneg _)
  intro x
  exact (Real.norm_eq_abs _).ge.trans (norm_le_pi_norm _ _)

def action (T : Box) (b m : ℕ) : Module.End ℝ (E2T T b m) where
  toFun u p := ∑' n, R.coeff p.1.2 n * R.field u p.1.2 n (p.1.1,p.2)
  map_add' u v := by
    funext p
    have he (q n) : R.field (u+v) q n = R.field u q n + R.field v q n :=
      map_add (shiftT _ ) _ _
    simp only [Pi.add_apply, he, mul_add, (R.summable_field u _ _).tsum_add
      (R.summable_field v _ _)]
  map_smul' t v := by
    funext p
    have he (q n) : R.field (t • v) q n = t • R.field v q n :=
      map_smul (shiftT _) _ _
    simp only [he, Pi.smul_apply, smul_eq_mul, RingHom.id_apply, ← tsum_mul_left]
    exact tsum_congr fun n => mul_left_comm _ _ _

def mat (T : Box) (b m : ℕ) := LinearMap.toMatrix' (R.action T b m)

theorem mat_apply (u : E2T T b m) (p : I2T T b m) :
    (R.mat T b m *ᵥ u) p = ∑' n, R.coeff p.1.2 n * R.field u p.1.2 n (p.1.1,p.2) := by
  rw [mat, LinearMap.toMatrix'_mulVec]
  rfl


private theorem field_fourier (u : E2T T b m) (q : Face) (n : ℕ) (a : Colour) (l : Mode T b m) :
    fourier0T (R.field u q n) a l =
      phaseOffsetT (FourierT.mom (a,l)) (R.shift q n) * fourier2T u a l (R.input q n) :=
  shift_fourierT _ _ _ _

private theorem symbol_sum (k : Mom) (q i : Face) :
    Summable (fun n => if R.input q n = i then
      (R.coeff q n : ℂ) * phaseOffsetT k (R.shift q n) else 0) := by
  refine Summable.of_norm ((R.summable q).of_nonneg_of_le (fun _ => norm_nonneg _) ?_)
  intro n
  split
  · rw [norm_mul, phaseOffsetT, Complex.norm_exp_I_mul_ofReal, mul_one, Complex.norm_real,
        Real.norm_eq_abs]
  · rw [norm_zero]; exact abs_nonneg _

private theorem symbol_apply (k : Mom) (v : Face → ℂ) (q : Face) :
    (R.symbol k *ᵥ v) q =
      ∑' n, (R.coeff q n : ℂ) * phaseOffsetT k (R.shift q n) * v (R.input q n) := by
  let f (i : Face) (n : ℕ) :=
    (if R.input q n = i then (R.coeff q n : ℂ) * phaseOffsetT k (R.shift q n) else 0) * v i
  have hs : ∀ i ∈ univ, Summable (f i) := fun i _ => (R.symbol_sum k q i).mul_right _
  calc
    _ = ∑ i, ∑' n, f i n := by simp only [f, tsum_mul_right, Matrix.mulVec, dotProduct, symbol,
        Matrix.of_apply]
    _ = _ := by
      rw [← Summable.tsum_finsetSum hs]
      exact tsum_congr fun n => by simp [f, ite_mul]

/-- A real twisted row gives the symbol computed before taking the quotient. -/
theorem hasSymbol (T : Box) (b m : ℕ) : HasSymbolT (R.mat T b m) R.symbol := by
  intro u a l
  funext q
  let f (x : SiteT T b m) (n : ℕ) :=
    star (waveT a l x) * ((R.coeff q n * R.field u q n (x,a) : ℝ) : ℂ)
  have hs : ∀ x ∈ univ, Summable (f x) := by
    intro x _
    refine Summable.mul_left _ (Summable.of_norm ?_)
    simpa only [Complex.norm_real] using (R.summable_field u q (x,a)).norm
  calc
    _ = ∑ x, ∑' n, f x n := by
      simp only [fourier2T, fourierT, mat_apply, f, tsum_mul_left, Complex.ofReal_tsum]
    _ = _ := by
      rw [← Summable.tsum_finsetSum hs, R.symbol_apply]
      refine tsum_congr fun n => ?_
      calc
        _ = (R.coeff q n : ℂ) * fourier0T (R.field u q n) a l := by
          unfold fourier0T fourierT
          rw [mul_sum]
          exact sum_congr rfl fun x _ => by
            dsimp [f]; rw [Complex.ofReal_mul, mul_left_comm]
        _ = _ := by rw [R.field_fourier, ← mul_assoc]

end RowT

#print axioms YM.Copies.L7.Carre.RowT.hasSymbol

namespace HasSymbolT
open FourierT

variable {q r : Matrix (I2T T b m) (I2T T b m) ℝ} {Q R : Symbol}

theorem transpose (hb : 0 < b) (hm : 0 < m) (hq : HasSymbolT q Q) :
    HasSymbolT qᵀ (fun k => (Q k)ᴴ) := by
  have hv : (vol T b m : ℂ) ≠ 0 := by exact_mod_cast (vol_posT T hb hm).ne'
  let U := X T b m Face
  have h := BasisChange.adj U U hv (symbol_inter hq)
  rw [Matrix.blockDiagonal_conjTranspose] at h
  intro u a l
  funext i
  have ht := congrArg (fun A => (A *ᵥ (fun j => (u j : ℂ))) (i,a,l)) h
  rw [← Matrix.mulVec_mulVec, coeM_vec, ← Matrix.mulVec_mulVec, bd_vec] at ht
  simp only [U, X_apply] at ht
  exact ht

theorem mul (hq : HasSymbolT q Q) (hr : HasSymbolT r R) :
    HasSymbolT (q * r) (fun k => Q k * R k) := by
  intro u a l
  rw [← Matrix.mulVec_mulVec, hq (r *ᵥ u) a l, hr u a l, Matrix.mulVec_mulVec]

theorem add (hq : HasSymbolT q Q) (hr : HasSymbolT r R) :
    HasSymbolT (q + r) (fun k => Q k + R k) := by
  intro u a l
  rw [Matrix.add_mulVec, Matrix.add_mulVec, ← hq u a l, ← hr u a l]
  funext i
  simp only [fourier2T, fourierT, Pi.add_apply, Complex.ofReal_add, mul_add, sum_add_distrib]

theorem smul (hq : HasSymbolT q Q) (s : ℝ) :
    HasSymbolT (s • q) (fun k => (s : ℂ) • Q k) := by
  intro u a l
  rw [Matrix.smul_mulVec, Matrix.smul_mulVec, ← hq u a l]
  funext i
  simp only [fourier2T, fourierT, Pi.smul_apply, smul_eq_mul, Complex.ofReal_mul, mul_sum]
  exact sum_congr rfl fun _ _ => mul_left_comm _ _ _

theorem one (T : Box) (b m : ℕ) :
    HasSymbolT (1 : Matrix (I2T T b m) (I2T T b m) ℝ) (fun _ => 1) := by
  intro u a l
  rw [Matrix.one_mulVec, Matrix.one_mulVec]

theorem sum {J : Type} (s : Finset J)
    (A : J → Matrix (I2T T b m) (I2T T b m) ℝ) (B : J → Symbol)
    (ha : ∀ i, HasSymbolT (A i) (B i)) :
    HasSymbolT (∑ i ∈ s, A i) (fun k => ∑ i ∈ s, B i k) := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    intro u a l
    funext j
    simp [fourier2T, fourierT]
  | insert j s hj ih =>
    simp only [sum_insert hj]
    exact (ha j).add ih

end HasSymbolT

def rangsMatT {J : Type} [Fintype J] (T : Box) (b m : ℕ) (c : ℝ) (R : J → RowT) :
    Matrix (I2T T b m) (I2T T b m) ℝ :=
  c • (1 : Matrix (I2T T b m) (I2T T b m) ℝ) +
    (1/384:ℝ) • ∑ j : J, ((R j).mat T b m)ᵀ * (R j).mat T b m

theorem rangs_symbolT {J : Type} [Fintype J] (T : Box) (hb : 0 < b) (hm : 0 < m)
    (c : ℝ) (R : J → RowT) :
    HasSymbolT (rangsMatT T b m c R) (fun k => (c:ℂ) • (1 : Matrix Face Face ℂ) +
      (1/384:ℂ) • ∑ j : J, ((R j).symbol k)ᴴ * (R j).symbol k) := by
  have hs := HasSymbolT.sum (univ : Finset J)
    (fun j => ((R j).mat T b m)ᵀ * (R j).mat T b m)
    (fun j k => ((R j).symbol k)ᴴ * (R j).symbol k) (fun j =>
    (((R j).hasSymbol T b m).transpose hb hm).mul ((R j).hasSymbol T b m))
  simpa only [rangsMatT, show ((1/384 : ℝ) : ℂ) = 1/384 by norm_num] using
    ((HasSymbolT.one T b m).smul c).add (hs.smul (1/384))

#print axioms YM.Copies.L7.Carre.rangs_symbolT


theorem rangs_energyT {J : Type} [Fintype J] (c : ℝ) (R : J → RowT) (u : E2T T b m) :
    u ⬝ᵥ (rangsMatT T b m c R *ᵥ u) =
    c * (∑ p, (u p)^2) + (1/384:ℝ) * ∑ j : J, ∑ p, (((R j).mat T b m *ᵥ u) p)^2 := by
  have he (V : Matrix (I2T T b m) (I2T T b m) ℝ) :
      u ⬝ᵥ ((Vᵀ * V) *ᵥ u) = ∑ p, ((V *ᵥ u) p)^2 := by
    rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec, Matrix.vecMul_transpose]
    simp only [dotProduct, sq]
  rw [rangsMatT, Matrix.add_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec, Matrix.smul_mulVec,
    Matrix.sum_mulVec, dotProduct_add, dotProduct_smul, dotProduct_smul, dotProduct_sum,
    smul_eq_mul, smul_eq_mul]
  simp only [he, show u ⬝ᵥ u = ∑ p, (u p)^2 by simp only [dotProduct, sq]]

#print axioms YM.Copies.L7.Carre.rangs_energyT

end YM.Copies.L7.Carre
