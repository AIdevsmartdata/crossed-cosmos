import NuitHistoireGrille
import NuitHistoireChamp
import NuitHistoireMiroir

/-!
Two successive triplings turn a square into the next square. For the
first tripling take every third transverse row. For the second, exchange
the two untwisted directions and apply the complete row estimate.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Slab
open Finset _root_.L7
set_option maxHeartbeats 1500000

abbrev Small (b m : ℕ) := Fin b × Fin b × Fin (m*b)
variable {b m : ℕ}

def embed (p : Small b m) : TransverseMode b m :=
  (p.1,p.2.1,⟨3*p.2.2.val,by rw [Nat.mul_assoc]; exact Nat.mul_lt_mul_of_pos_left p.2.2.isLt (by decide)⟩)

lemma embed_injective : Function.Injective (embed (b:=b) (m:=m)) := by
  rintro ⟨i,j,k⟩ ⟨u,v,w⟩ hh
  simp only [embed,Prod.mk.injEq,Fin.mk.injEq] at hh
  obtain ⟨rfl,rfl,hl⟩ := hh
  have he : k = w := Fin.ext (by omega)
  rw [he]

def splitSmall (T : Box) (b m : ℕ) :
    Carre.Mode T b m ≃ Small b m × Fin (Carre.side T b m 3) where
  toFun l := ((l 0, l 1, l 2), l 3)
  invFun x := Fin.cases x.1.1 (Fin.cases x.1.2.1
    (Fin.cases x.1.2.2 (Fin.cases x.2 (fun i => Fin.elim0 i))))
  left_inv l := by funext i; fin_cases i <;> rfl
  right_inv x := by rfl

lemma small_momentum (T : Box) (a : Colour) (p : Small b m) (i : Fin (Carre.side T b m 3)) :
    Carre.momentum (T := T) (b := b) (m := m) a ((splitSmall T b m).symm (p,i)) =
      ldSlice (transverse a (embed p)) ((i.val : ℝ) * (2 * Real.pi / Carre.side T b m 3)) := by
  funext j
  fin_cases j
  · rfl
  · rfl
  · change 2 * Real.pi * ((p.2.2.val : ℝ) + 0) / (m*b : ℕ) =
      2 * Real.pi * ↑(3*p.2.2.val : ℕ) / (3*m*b : ℕ)
    push_cast
    ring
  · change 2 * Real.pi * ((i.val : ℝ) + 0) / Carre.side T b m 3 = i.val * _
    ring

lemma small_rows (T : Box) (b m : ℕ) (f : Mom → ℝ) :
    Carre.modeSum T b m f = ∑ a : Colour, ∑ p : Small b m,
      row a (embed p) f (Carre.side T b m 3) := by
  unfold Carre.modeSum row
  refine sum_congr rfl fun a _ => ?_
  rw [← Equiv.sum_comp (splitSmall T b m).symm, Fintype.sum_prod_type]
  refine sum_congr rfl fun p _ => ?_
  rw [← Fin.sum_univ_eq_sum_range]
  refine sum_congr rfl fun i _ => ?_
  rw [small_momentum]
  simp only [grid, zero_add, gridLine]

lemma first_rows (b m : ℕ) (f : Mom → ℝ) :
    3 * Carre.modeSum .short b m f - Carre.modeSum .long b m f =
      ∑ a : Colour, ∑ p ∈ (univ : Finset (Small b m)).image embed, bill a p f := by
  rw [small_rows,small_rows,mul_sum,← sum_sub_distrib]
  refine sum_congr rfl fun a _ => ?_
  rw [mul_sum,← sum_sub_distrib,sum_image embed_injective.injOn]
  rfl

lemma second_rows (b m : ℕ) (f : Mom → ℝ) :
    3 * modeSum .short b m f - modeSum .long b m f =
      ∑ a : Colour, ∑ p : TransverseMode b m, bill a p f := by
  rw [modeSum_grid,modeSum_grid,mul_sum,← sum_sub_distrib]
  refine sum_congr rfl fun a _ => ?_
  rw [mul_sum,← sum_sub_distrib]
  rfl

def switchShort (b m : ℕ) : Mode .short b m ≃ Carre.Mode .long b m where
  toFun l := Fin.cases (l 0) (Fin.cases (l 1) (Fin.cases (l 3) (Fin.cases (l 2) (fun i => Fin.elim0 i))))
  invFun l := Fin.cases (l 0) (Fin.cases (l 1) (Fin.cases (l 3) (Fin.cases (l 2) (fun i => Fin.elim0 i))))
  left_inv l := by funext i; fin_cases i <;> rfl
  right_inv l := by funext i; fin_cases i <;> rfl

def switchLong (b m : ℕ) : Mode .long b m ≃ Mode .long b m where
  toFun l := Fin.cases (l 0) (Fin.cases (l 1) (Fin.cases (l 3) (Fin.cases (l 2) (fun i => Fin.elim0 i))))
  invFun l := Fin.cases (l 0) (Fin.cases (l 1) (Fin.cases (l 3) (Fin.cases (l 2) (fun i => Fin.elim0 i))))
  left_inv l := by funext i; fin_cases i <;> rfl
  right_inv l := by funext i; fin_cases i <;> rfl

theorem turn_short (b m : ℕ) (Q : Symbol) :
    modeSum .short b m (ell (mirror Q)) = Carre.modeSum .long b m (ell Q) := by
  unfold modeSum Carre.modeSum
  refine sum_congr rfl fun a _ => ?_
  rw [← Equiv.sum_comp (switchShort b m) (fun l => ell Q (Carre.momentum a l))]
  refine sum_congr rfl fun l _ => ?_
  rw [ell_mirror]
  congr 1
  funext i
  fin_cases i <;> rfl

theorem turn_long (b m : ℕ) (Q : Symbol) :
    modeSum .long b m (ell (mirror Q)) = modeSum .long b m (ell Q) := by
  unfold modeSum
  refine sum_congr rfl fun a _ => ?_
  rw [← Equiv.sum_comp (switchLong b m) (fun l => ell Q (momentum a l))]
  refine sum_congr rfl fun l _ => ?_
  rw [ell_mirror]
  congr 1
  funext i
  fin_cases i <;> rfl

theorem gaussian_square (σ C c : ℝ) (hσ : 0 < σ) (hC : 0 < C) (hc : 0 < c) :
    ∃ D : ℝ, 0 < D ∧ ∀ {Q : Symbol}, Admissible Q σ C c → ∀ {b : ℕ}, 0 < b →
      ∀ β : ℝ, Carre.principal Q .short b 1 β ^ 81 ≤ D * principal Q .long b 3 β := by
  obtain ⟨B,hB,H⟩ := subgrid_bound σ C c hσ hC hc
  refine ⟨2^80 * Real.exp (40*B),by positivity,?_⟩
  intro Q hQ b hb β
  have step (m : ℕ) (hm : 0 < m) :
      9 * Carre.modeSum .short b m (ell Q) - modeSum .long b m (ell Q) ≤ 4 * B := by
    have hu := H hQ hb hm ((univ : Finset (Small b m)).image embed)
    have hv := H (mirror_adm hQ) hb hm univ
    rw [← first_rows] at hu
    rw [← second_rows,turn_short,turn_long] at hv
    linarith only [hu,hv]
  have ha := step 1 (by decide)
  have he : modeSum .long b 1 (ell Q) = Carre.modeSum .short b 3 (ell Q) := by rfl
  rw [he] at ha
  have hv : (vol .long b 3 : ℝ) = 81 * Carre.vol .short b 1 := by
    simp [vol,Carre.vol,side,Carre.side,Fin.prod_univ_four]
    ring
  have hlog : 81 * Carre.logGaussian Q .short b 1 β ≤ 40 * B + logGaussian Q .long b 3 β := by
    unfold Carre.logGaussian logGaussian
    rw [hv]
    linarith only [ha,step 3 (by decide)]
  unfold Carre.principal principal
  rw [mul_pow,← Real.exp_nat_mul,Nat.cast_ofNat]
  refine (mul_le_mul_of_nonneg_left (Real.exp_monotone hlog) (by positivity)).trans_eq ?_
  rw [Real.exp_add]
  ring

#print axioms gaussian_square
end YM.Copies.L7.Slab
