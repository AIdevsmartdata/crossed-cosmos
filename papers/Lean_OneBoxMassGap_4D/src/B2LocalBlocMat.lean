/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2LocalBloc

/-! A locally scalar, possibly highly degenerate, vacuum sector.
The mean need not vanish at finite quadrature. -/
noncomputable section
namespace YM.B2Local.Cluster
open scoped Matrix BigOperators ComplexConjugate
open B2Matrix
set_option autoImplicit false
set_option maxHeartbeats 800000
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {p : ι → ℝ} {Y : Matrix ι ι ℂ}
    {x : ι×ι → ℝ} {q δ R : ℝ}

def measure (p : ι → ℝ) (Y : Matrix ι ι ℂ) (z : ι×ι) :=
  p z.1 * ‖Y z.2 z.1‖^2

def rowSum (Y : Matrix ι ι ℂ) (i : ι) := ∑ j, ‖Y j i‖ ^ 2

def scalar (p : ι → ℝ) (Y : Matrix ι ι ℂ) (G : Finset ι) : ℂ :=
  ∑ i ∈ G, (p i : ℂ)*Y i i

def variance (p : ι → ℝ) (Y : Matrix ι ι ℂ) (G : Finset ι) (c : ℂ) :=
  ∑ i ∈ G, ∑ j ∈ G, p i * ‖Y j i - (if i = j then c else 0)‖^2

lemma variance_eq (p : ι → ℝ) (Y : Matrix ι ι ℂ) (G : Finset ι) (c : ℂ) :
    variance p Y G c = head (measure p Y) G +
      (∑ i ∈ G, p i) * ‖c‖^2 - 2* (conj c * scalar p Y G).re := by
  rw [scalar,Finset.mul_sum,Complex.re_sum, Finset.mul_sum, Finset.sum_mul,head,
    ← Finset.sum_add_distrib,← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl ?_
  intro i hi
  rw [← Finset.add_sum_erase _ _ hi, ← Finset.add_sum_erase G (fun j => measure p Y (i,j)) hi]
  have hs : ∑ j ∈ G.erase i, p i * ‖Y j i - (if i = j then c else 0)‖^2 =
      ∑ j ∈ G.erase i, measure p Y (i,j) := by
    refine Finset.sum_congr rfl ?_
    intro j hj
    rw [if_neg (Ne.symm (Finset.mem_erase.mp hj).1), sub_zero]
    rfl
  rw [hs, if_pos rfl]
  simp only [measure, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply,
    Complex.sub_re,Complex.sub_im,Complex.mul_re,Complex.mul_im, Complex.conj_re,
    Complex.conj_im,Complex.ofReal_re, Complex.ofReal_im]
  ring

lemma scalar_control (p : ι → ℝ) (Y : Matrix ι ι ℂ) (G : Finset ι) (c : ℂ)
    (hg : 0 < ∑ i ∈ G, p i) :
    head (measure p Y) G ≤ variance p Y G c +
      ‖scalar p Y G‖^2 / (∑ i ∈ G, p i) := by
  rw [variance_eq, ← sub_le_iff_le_add',le_div_iff₀ hg]
  have hh := sq_nonneg ‖scalar p Y G - ((∑ i ∈ G, p i : ℝ):ℂ)*c‖
  simp only [← Complex.normSq_eq_norm_sq, Complex.normSq_apply,
    Complex.sub_re,Complex.sub_im,Complex.mul_re,Complex.mul_im, Complex.conj_re,
    Complex.conj_im,Complex.ofReal_re, Complex.ofReal_im] at hh ⊢
  linarith only [hh]


lemma scalar_cs (hp : ∀ i, 0 ≤ p i) (Y : Matrix ι ι ℂ) (A : Finset ι) (x : ι×ι → ℝ) :
    ‖scalar p Y A‖^2 ≤ (∑ i ∈ A, p i) * corr (measure p Y) x 0 := by
  let d (i : ι) := p i * ‖Y i i‖ ^ 2
  have hd (i : ι) : 0 ≤ d i := mul_nonneg (hp i) (sq_nonneg _)
  have he (i : ι) : ‖(p i:ℂ)*Y i i‖ = Real.sqrt (p i)*Real.sqrt (d i) := by
    rw [norm_mul, Complex.norm_of_nonneg (hp i),← Real.sqrt_mul (hp i)]
    unfold d
    rw [← mul_assoc, ← sq, ← mul_pow,Real.sqrt_sq (mul_nonneg (hp _) (norm_nonneg _))]
  have hh := pow_le_pow_left₀ (norm_nonneg _)
    (norm_sum_le A (fun i => (p i : ℂ)*Y i i)) 2
  simp only [he] at hh
  have hc := Finset.sum_mul_sq_le_sq_mul_sq A (fun i => Real.sqrt (p i))
    (fun i => Real.sqrt (d i))
  simp only [Real.sq_sqrt (hp _),Real.sq_sqrt (hd _)] at hc
  refine hh.trans (hc.trans (mul_le_mul_of_nonneg_left ?_
    (Finset.sum_nonneg fun i _ => hp i)))
  simp only [corr,pow_zero,mul_one,Fintype.sum_prod_type,measure]
  refine (Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ A)
    (fun i _ _ => hd i)).trans ?_
  refine Finset.sum_le_sum ?_
  intro i _
  exact Finset.single_le_sum (f:=fun j => p i*‖Y j i‖^2)
    (fun j _ => mul_nonneg (hp i) (sq_nonneg _)) (Finset.mem_univ i)

theorem scalar_error (hp : ∀ i, 0 ≤ p i) (Y : Matrix ι ι ℂ) (G : Finset ι) (c : ℂ)
    (hg : 0 < ∑ i ∈ G, p i) (x : ι×ι → ℝ) :
    head (measure p Y) G ≤ variance p Y G c +
      (2*‖scalar p Y Finset.univ‖^2 + 2*outside p G * corr (measure p Y) x 0) /
        (∑ i ∈ G, p i) := by
  refine (scalar_control p Y G c hg).trans
    (add_le_add_right (div_le_div_of_nonneg_right ?_ hg.le) _)
  have he : scalar p Y G = scalar p Y Finset.univ - scalar p Y (Gᶜ) := by
    rw [eq_sub_iff_add_eq]
    exact Finset.sum_add_sum_compl G _
  rw [he]
  have hs := B2Matrix.norm_sub (scalar p Y Finset.univ) (scalar p Y (Gᶜ))
  have hc := scalar_cs hp Y Gᶜ x
  unfold outside
  linarith only [hs,hc]

theorem scalar_log_bound (hp : ∀ i, 0 ≤ p i) (hx : ∀ z, 0 ≤ x z)
    (hq : 0 ≤ q) (hδ : 0 ≤ δ) (G : Finset ι) (hR : 0 < R)
    (Y : Matrix ι ι ℂ) (c : ℂ) (hg : 0 < ∑ i ∈ G, p i)
    (hgap : ∀ i ∈ G, ∀ j ∉ G, x (i,j) ≤ q+δ) :
    leak (measure p Y) x q ≤ δ * corr (measure p Y) x 0 + Real.sqrt
      ((variance p Y G c +
        (2*‖scalar p Y Finset.univ‖^2 + 2*outside p G * corr (measure p Y) x 0) /
          (∑ i ∈ G, p i) +
        (R*outside p G + entropy p (rowSum Y) / Real.log (1+R))) *
        corr (measure p Y) x 2) := by
  have hμ (z : ι×ι) : 0 ≤ measure p Y z := mul_nonneg (hp _) (sq_nonneg _)
  have hb (i : ι) : 0 ≤ rowSum Y i := Finset.sum_nonneg fun j _ => sq_nonneg _
  have hr (i : ι) : ∑ j, measure p Y (i,j) = p i * rowSum Y i := by
    rw [rowSum, Finset.mul_sum]
    rfl
  refine (log_bound hμ hx hq hδ G hR hp hb hr hgap).trans ?_
  exact add_le_add_right (Real.sqrt_le_sqrt (mul_le_mul_of_nonneg_right
    (add_le_add_left (scalar_error hp Y G c hg x) _) (corr_nonneg hμ hx 2))) _

#print axioms scalar_error
#print axioms scalar_log_bound
end YM.B2Local.Cluster

