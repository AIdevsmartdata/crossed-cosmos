/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2LocalBlocMat

/-! Concrete thermal matrices. No inverse transfer operator is required.
A zero eigenvalue has weight zero and its normalized column is set to zero
when its normalizer vanishes. -/
noncomputable section
namespace YM.B2Local.Cluster
open scoped Matrix BigOperators
open B2Matrix
set_option autoImplicit false
set_option maxHeartbeats 850000
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {r : ι → ℝ} {M w a : ℕ}
    {T X : Matrix ι ι ℂ} {q δ R : ℝ}

def occupation (r : ι → ℝ) (M : ℕ) (i : ι) := r i ^ M / Z (D r) M

def amp (r : ι → ℝ) (X : Matrix ι ι ℂ) (w : ℕ) : Matrix ι ι ℂ :=
  fun j i => X j i / (((r i)^w : ℝ):ℂ)

lemma occupation_one (hz : 0 < Z (D r) M) :
    (∑ i, occupation r M i) = 1 := by
  simp only [occupation,← Finset.sum_div]
  rw [← ZD, div_self hz.ne']

lemma cancel_power {𝕜 : Type*} [Field 𝕜] (x : 𝕜) (h : w < M) :
    x^M / x^w = x^(M-w) := by
  by_cases hx : x = 0
  · rw [hx,zero_pow (show M ≠ 0 by omega),zero_div,zero_pow (show M-w ≠ 0 by omega)]
  rw [div_eq_iff (pow_ne_zero _ hx),← pow_add,Nat.sub_add_cancel h.le]

lemma weight_as_columns (hr : ∀ i, 0 ≤ r i) (X : Matrix ι ι ℂ)
    (h : 2*w < M) :
    measure (occupation r M) (amp r X w) = weight r X M w := by
  funext z
  unfold measure occupation amp weight
  rw [norm_div, Complex.norm_of_nonneg (pow_nonneg (hr _) _), div_pow, ← pow_mul,
    Nat.mul_comm w 2]
  have hw := cancel_power (r z.1) h
  linear_combination (‖X z.2 z.1‖^2 / Z (D r) M) * hw


lemma column_mean (r : ι → ℝ) (X : Matrix ι ι ℂ) (h : w < M) :
    scalar (occupation r M) (amp r X w) Finset.univ = mean (D r) X M w := by
  rw [scalar,mean,Dtrace,Finset.sum_div]
  refine Finset.sum_congr rfl ?_
  intro i _
  simp only [occupation,amp,Complex.ofReal_div,Complex.ofReal_pow]
  have hw := cancel_power (r i : ℂ) h
  linear_combination (X i i / (Z (D r) M : ℂ)) * hw

def spectrumWeight (hT : T.IsHermitian) (M : ℕ) := occupation hT.eigenvalues M
def column (hT : T.IsHermitian) (X : Matrix ι ι ℂ) (w : ℕ) :=
  amp hT.eigenvalues ((rot hT.eigenvectorUnitary).symm X) w

theorem W_bound (hT : T.IsHermitian) (hr : ∀ i, 0 ≤ hT.eigenvalues i)
    (hz : 0 < Z T M) (X : Matrix ι ι ℂ) (hq : 0 ≤ q) (hδ : 0 ≤ δ)
    (hl : 2*w+2*a < M) (G : Finset ι) (hR : 0 < R) (c : ℂ)
    (hg : 0 < ∑ i ∈ G, spectrumWeight hT M i)
    (hgap : ∀ i ∈ G, ∀ j ∉ G, (hT.eigenvalues j / hT.eigenvalues i)^a ≤ q+δ) :
    let p := spectrumWeight hT M
    let V := column hT X w
    W hT X M w a q ≤ δ * C T X M w 0 + Real.sqrt
      ((variance p V G c +
        (2*‖mean T X M w‖^2 + 2*outside p G * C T X M w 0) /
          (∑ i ∈ G, p i) +
        (R*outside p G + entropy p (rowSum V) / Real.log (1+R))) *
        C T X M w (2*a)) := by
  dsimp only
  let U := hT.eigenvectorUnitary
  let A := D hT.eigenvalues
  let X₀ := (rot U).symm X
  have he : T = rot U A := hT.spectral_theorem
  have hx : X = rot U X₀ := ((rot U).apply_symm_apply X).symm
  have ha : Z T M = Z A M := (congrArg (Z · M) he).trans (rot_Z U A M)
  have hc (t : ℕ) (h : 2*w+t*a < M) :
      corr (weight hT.eigenvalues X₀ M w) (ratio hT.eigenvalues a) t =
       C T X M w (t*a) := by
    refine (corr_eq _ _ t h).trans ?_
    conv_rhs => rw [he,hx,rot_C]
  have hz0 := hc 0 (by rw [Nat.zero_mul]; omega)
  rw [Nat.zero_mul] at hz0
  have hh : leak (weight hT.eigenvalues X₀ M w) (ratio hT.eigenvalues a) q =
      W hT X M w a q := leak_eq hr X₀ (by omega)
  have hs : scalar (spectrumWeight hT M) (column hT X w) Finset.univ = mean T X M w := by
    refine (column_mean hT.eigenvalues X₀ (by omega : w < M)).trans ?_
    conv_rhs => rw [he,hx,rot_mean]
  have hw : measure (spectrumWeight hT M) (column hT X w) = weight hT.eigenvalues X₀ M w :=
    weight_as_columns hr X₀ (by omega)
  rw [ha] at hz
  have hp (i) : 0 ≤ spectrumWeight hT M i := div_nonneg (pow_nonneg (hr i) _) hz.le
  have hx' := (diagonal_data hr X₀ hz w a).2
  have hb := scalar_log_bound hp hx' hq hδ G hR (column hT X w) c hg hgap
  rw [hs,hw,hh,hz0,hc 2 hl] at hb
  exact hb

#print axioms occupation_one
#print axioms W_bound
end YM.B2Local.Cluster

