import YM.Copies.L7.Vide.Petit

/-!
# The Landau gauge has no copies among the small fields

`B` is a flat background and `w` is a field of unit quaternions near `1`, whose imaginary part has no
divergence and is small in `ℓ⁴`. For a gauge transformation `h`, and signs `σ` across the seams of the
directions `2` and `3`, let `w'` be the transformed field. `no_copies`:

`∑ ‖w' - 1‖² - ∑ ‖w - 1‖² ≥ 1/2 ∑ ‖σ τ h - h‖²`.
-/

open Quaternion Finset

noncomputable section
namespace Vide

/-- The change of the functional on one link. -/
lemma link_identity {p h k : ℍ[ℝ]} (hp : ‖p‖ = 1) (hh : ‖h‖ = 1) (hk : ‖k‖ = 1) :
    ‖h * p * star k - 1‖ ^ 2 - ‖p - 1‖ ^ 2 =
      p.re * ‖k - h‖ ^ 2 + 2 * inner ℝ p.im ((star (k - h) * h).im) := by
  have hq : ‖h * p * star k‖ = 1 := by
    rw [norm_mul, norm_mul, Quaternion.norm_star, hp, hh, hk]; norm_num
  rw [dist_one_sq hq, dist_one_sq hp, normsq, Quaternion.inner_def]
  have nh := normsq h
  have nk := normsq k
  rw [hh] at nh
  rw [hk] at nk
  simp only [Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul,
    Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star,
    Quaternion.re_sub, Quaternion.imI_sub, Quaternion.imJ_sub, Quaternion.imK_sub,
    Quaternion.re_im, Quaternion.imI_im, Quaternion.imJ_im, Quaternion.imK_im]
  linear_combination p.re * nh + p.re * nk

lemma im_identity (h k : ℍ[ℝ]) : (star (k - h) * h).im =
    (k.re - h.re) • (h.im + k.im) + (h.im * (k.im - h.im)).im -
      (k.re • k.im - h.re • h.im) := by
  ext
  · simp
  · simp; ring
  · simp; ring
  · simp; ring

/-- A lower bound for the change of the functional on one link. -/
lemma link_ineq {p h k : ℍ[ℝ]} (hp : ‖p‖ = 1) (hh : ‖h‖ = 1) (hk : ‖k‖ = 1) (hr : 3 / 4 ≤ p.re) :
    5 / 8 * ‖k - h‖ ^ 2 - 2 * inner ℝ p.im (k.re • k.im - h.re • h.im) -
        (24 * (‖p.im‖ ^ 2 * ‖h.im‖ ^ 2) + 16 * (‖p.im‖ ^ 2 * ‖k.im‖ ^ 2)) ≤
      ‖h * p * star k - 1‖ ^ 2 - ‖p - 1‖ ^ 2 := by
  have key : inner ℝ p.im ((star (k - h) * h).im) =
      inner ℝ p.im ((k.re - h.re) • (h.im + k.im)) + inner ℝ p.im ((h.im * (k.im - h.im)).im) -
        inner ℝ p.im (k.re • k.im - h.re • h.im) := by
    rw [im_identity, inner_sub_right _ (_ + _), inner_add_right]
  rw [link_identity hp hh hk, key]
  have n : ‖k - h‖ ^ 2 = (k.re - h.re) ^ 2 + ‖k.im - h.im‖ ^ 2 := by
    rw [normsq_re_im, Quaternion.re_sub, im_sub']
  have i1 : |inner ℝ p.im ((k.re - h.re) • (h.im + k.im))| ≤
      ‖p.im‖ * (|k.re - h.re| * (‖h.im‖ + ‖k.im‖)) := by
    refine (abs_real_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_left ?_ (norm_nonneg _))
    rw [norm_smul, Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left (norm_add_le _ _) (abs_nonneg _)
  have i2 : |inner ℝ p.im ((h.im * (k.im - h.im)).im)| ≤ ‖p.im‖ * (‖h.im‖ * ‖k.im - h.im‖) := by
    refine (abs_real_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_left ?_ (norm_nonneg _))
    exact (norm_im_le _).trans (le_of_eq (norm_mul _ _))
  have j1 := (abs_le.1 i1).1
  have j2 := (abs_le.1 i2).1
  have sq1 : (k.re - h.re) ^ 2 = |k.re - h.re| ^ 2 := (sq_abs _).symm
  rw [n, sq1]
  generalize inner ℝ p.im ((k.re - h.re) • (h.im + k.im)) = X at *
  generalize inner ℝ p.im ((h.im * (k.im - h.im)).im) = Y at *
  generalize inner ℝ p.im (k.re • k.im - h.re • h.im) = Z at *
  have na := norm_nonneg p.im
  have nv := norm_nonneg h.im
  have nk := norm_nonneg k.im
  have nd := norm_nonneg (k.im - h.im)
  have nr := abs_nonneg (k.re - h.re)
  generalize ‖p.im‖ = a at *
  generalize ‖h.im‖ = v at *
  generalize ‖k.im‖ = v' at *
  generalize ‖k.im - h.im‖ = d at *
  generalize |k.re - h.re| = r at *
  have k1 : 2 * (a * (r * (v + v'))) ≤ 1 / 8 * r ^ 2 + 16 * (a ^ 2 * v ^ 2) + 16 * (a ^ 2 * v' ^ 2) := by
    have h1 : 2 * (a * (r * (v + v'))) ≤ 1 / 8 * r ^ 2 + 8 * (a * (v + v')) ^ 2 := by
      nlinarith [sq_nonneg (r - 8 * (a * (v + v')))]
    have h2 : (a * (v + v')) ^ 2 ≤ 2 * (a ^ 2 * v ^ 2) + 2 * (a ^ 2 * v' ^ 2) := by
      nlinarith [sq_nonneg (a * (v - v'))]
    linarith
  have k2 : 2 * (a * (v * d)) ≤ 1 / 8 * d ^ 2 + 8 * (a ^ 2 * v ^ 2) := by
    nlinarith [sq_nonneg (d - 8 * (a * v))]
  have k3 : 3 / 4 * (r ^ 2 + d ^ 2) ≤ p.re * (r ^ 2 + d ^ 2) :=
    mul_le_mul_of_nonneg_right hr (by positivity)
  linarith

namespace Data

variable {G : Type*} [AddCommGroup G] {B : Data G}

/-- The covariant shift of `h`, with the sign `σ` on the link. -/
noncomputable def sh (B : Data G) (σ : Fin 4 → G → ℝ) (h : G → ℍ[ℝ]) (i : Fin 4) (x : G) : ℍ[ℝ] :=
  σ i x • (B.U x i * h (x + B.e i) * star (B.U x i))

lemma norm_sign {z : ℝ} (hz : z * z = 1) : ‖z‖ = 1 := by
  rw [Real.norm_eq_abs]
  rcases mul_self_eq_one_iff.1 hz with h | h <;> rw [h] <;> norm_num

variable [Fintype G]

omit [AddCommGroup G] in
lemma sum_sq_mul_sq_le (a v : G → ℍ[ℝ]) :
    ∑ x, ‖a x‖ ^ 2 * ‖v x‖ ^ 2 ≤ Real.sqrt (qua a) * Real.sqrt (qua v) := by
  have h := Real.sum_mul_le_sqrt_mul_sqrt univ (fun x => ‖a x‖ ^ 2) (fun x => ‖v x‖ ^ 2)
  have e : ∀ f : G → ℍ[ℝ], ∑ x, (‖f x‖ ^ 2) ^ 2 = qua f := fun f =>
    sum_congr rfl fun x _ => by ring
  rwa [e, e] at h

omit [AddCommGroup G] in
/-- A small value in `ℓ⁴` gives a real part near `1`. -/
lemma re_large {w : G → ℍ[ℝ]} (hw : ∀ x, ‖w x‖ = 1) (hr : ∀ x, 0 ≤ (w x).re)
    (hs : qua (fun x => (w x).im) ≤ 1 / 10 ^ 8) (x : G) : 3 / 4 ≤ (w x).re := by
  have h1 : ‖(w x).im‖ ^ 4 ≤ qua (fun x => (w x).im) :=
    single_le_sum (f := fun x => ‖(w x).im‖ ^ 4) (fun x _ => by positivity) (mem_univ x)
  have h2 := normsq_re_im (w x)
  rw [hw x] at h2
  have h3 : ‖(w x).im‖ ^ 2 ≤ 1 / 10 ^ 4 := by
    refine (pow_le_pow_iff_left₀ (sq_nonneg _) (by norm_num) two_ne_zero).1 ?_
    calc (‖(w x).im‖ ^ 2) ^ 2 = ‖(w x).im‖ ^ 4 := by ring
      _ ≤ 1 / 10 ^ 8 := h1.trans hs
      _ = _ := by norm_num
  by_contra hlt
  have h4 := not_le.1 hlt
  have h5 := hr x
  norm_num at h3
  nlinarith

/-- **No Gribov copies among the small fields.** -/
theorem no_copies (hB : B.Flat) {N m n : ℕ} (hC : B.Closed N m n) {w : Fin 4 → G → ℍ[ℝ]}
    (hw : ∀ i x, ‖w i x‖ = 1) (hr : ∀ i x, 0 ≤ (w i x).re)
    (hd : B.dv (fun i x => (w i x).im) = 0)
    (hs : ∀ i, qua (fun x => (w i x).im) ≤ 1 / 10 ^ 8) {σ : Fin 4 → G → ℝ}
    (hσ : ∀ i x, σ i x * σ i x = 1) (σ0 : ∀ x, σ 0 x = 1) (σ1 : ∀ x, σ 1 x = 1) {h : G → ℍ[ℝ]}
    (hh : ∀ x, ‖h x‖ = 1) :
    1 / 2 * ∑ i, ∑ x, ‖B.sh σ h i x - h x‖ ^ 2 ≤
      ∑ i, ∑ x, (‖h x * w i x * star (B.sh σ h i x) - 1‖ ^ 2 - ‖w i x - 1‖ ^ 2) := by
  obtain ⟨v, hv⟩ : ∃ v : G → ℍ[ℝ], v = fun x => (h x).im := ⟨_, rfl⟩
  obtain ⟨s, hsd⟩ : ∃ s : G → ℍ[ℝ], s = fun x => (h x).re • (h x).im := ⟨_, rfl⟩
  obtain ⟨d, hdd⟩ : ∃ d : Fin 4 → ℝ, ∀ i, d i = ∑ x, ‖B.sh σ h i x - h x‖ ^ 2 := ⟨_, fun _ => rfl⟩
  have nsh : ∀ i x, ‖B.sh σ h i x‖ = 1 := by
    intro i x
    rw [sh, norm_smul, norm_sign (hσ i x), norm_conj (B.unit x i), hh, one_mul]
  have shim : ∀ i x, (B.sh σ h i x).im = σ i x • (B.U x i * v (x + B.e i) * star (B.U x i)) := by
    intro i x; rw [sh, im_smul', im_conj (B.unit x i), hv]
  have nshim : ∀ i x, ‖(B.sh σ h i x).im‖ = ‖v (x + B.e i)‖ := by
    intro i x
    rw [shim, norm_smul, norm_sign (hσ i x), norm_conj (B.unit x i), one_mul]
  have shprod : ∀ i x, (B.sh σ h i x).re • (B.sh σ h i x).im - (h x).re • (h x).im =
      B.D₁ i s x := by
    intro i x
    have hre : (B.sh σ h i x).re = σ i x * (h (x + B.e i)).re := by
      rw [sh, Quaternion.re_smul, re_conj (B.unit x i), smul_eq_mul]
    have e : B.D₁ i s x = B.U x i * s (x + B.e i) * star (B.U x i) - s x := rfl
    rw [e, hre, shim, smul_smul, mul_right_comm, hσ, one_mul, hsd, hv]
    simp only [mul_smul_comm, smul_mul_assoc]
  -- the imaginary part of `h`
  have diff_im : ∀ i x, ‖(B.sh σ h i x).im - v x‖ ^ 2 ≤ ‖B.sh σ h i x - h x‖ ^ 2 := by
    intro i x
    have : (B.sh σ h i x).im - v x = (B.sh σ h i x - h x).im := by rw [im_sub', hv]
    rw [this]
    exact pow_le_pow_left₀ (norm_nonneg _) (norm_im_le _) 2
  have k01 : ∀ i, (∀ x, σ i x = 1) → nsq (B.D₁ i v) ≤ d i := by
    intro i hi
    rw [hdd]
    refine sum_le_sum fun x _ => ?_
    have e : B.D₁ i v x = (B.sh σ h i x).im - v x := by
      rw [shim, hi, one_smul]; rfl
    rw [e]
    exact diff_im i x
  have k23 : ∀ i, ∑ x, (‖v (x + B.e i)‖ - ‖v x‖) ^ 2 ≤ d i := by
    intro i
    rw [hdd]
    refine sum_le_sum fun x _ => le_trans ?_ (diff_im i x)
    have h2 := abs_norm_sub_norm_le (B.sh σ h i x).im (v x)
    rw [nshim] at h2
    have h3 := pow_le_pow_left₀ (abs_nonneg _) h2 2
    rwa [sq_abs] at h3
  have hvim : ∀ x, (v x).re = 0 := fun x => by rw [hv]; simp
  have P := (poincare_flat hB hC hvim (k01 0 σ0) (k01 1 σ1) (k23 2) (k23 3)).1
  -- the terms of one direction
  have dir : ∀ i, 5 / 8 * d i - 2 * ip (fun x => (w i x).im) (B.D₁ i s) -
      1 / 250 * Real.sqrt (qua v) ≤
      ∑ x, (‖h x * w i x * star (B.sh σ h i x) - 1‖ ^ 2 - ‖w i x - 1‖ ^ 2) := by
    intro i
    have a4 : Real.sqrt (qua (fun x => (w i x).im)) ≤ 1 / 10 ^ 4 := by
      rw [Real.sqrt_le_left (by positivity)]
      exact (hs i).trans (le_of_eq (by norm_num))
    have c1 := sum_sq_mul_sq_le (fun x => (w i x).im) v
    have c2 := sum_sq_mul_sq_le (fun x => (w i x).im) (fun x => v (x + B.e i))
    have e2 : qua (fun x => v (x + B.e i)) = qua v := sum_shift (fun x => ‖v x‖ ^ 4) _
    rw [e2] at c2
    have c3 := mul_le_mul_of_nonneg_right a4 (Real.sqrt_nonneg (qua v))
    calc 5 / 8 * d i - 2 * ip (fun x => (w i x).im) (B.D₁ i s) - 1 / 250 * Real.sqrt (qua v)
        ≤ 5 / 8 * d i - 2 * ip (fun x => (w i x).im) (B.D₁ i s) -
          (24 * ∑ x, ‖(w i x).im‖ ^ 2 * ‖v x‖ ^ 2 +
            16 * ∑ x, ‖(w i x).im‖ ^ 2 * ‖v (x + B.e i)‖ ^ 2) := by
          norm_num at c3 ⊢
          linarith
      _ = ∑ x, (5 / 8 * ‖B.sh σ h i x - h x‖ ^ 2 -
          2 * inner ℝ (w i x).im ((B.sh σ h i x).re • (B.sh σ h i x).im - (h x).re • (h x).im) -
          (24 * (‖(w i x).im‖ ^ 2 * ‖(h x).im‖ ^ 2) +
            16 * (‖(w i x).im‖ ^ 2 * ‖(B.sh σ h i x).im‖ ^ 2))) := by
          rw [sum_sub_distrib, sum_sub_distrib, sum_add_distrib, ← mul_sum, ← mul_sum, ← mul_sum,
            ← mul_sum, hdd]
          simp only [shprod, nshim, ip, hv]
      _ ≤ _ := sum_le_sum fun x _ => link_ineq (hw i x) (hh x) (nsh i x)
          (re_large (hw i) (hr i) (hs i) x)
  -- the divergence is zero
  have div0 : ip (fun x => (w 0 x).im) (B.D₁ 0 s) + ip (fun x => (w 1 x).im) (B.D₁ 1 s) +
      ip (fun x => (w 2 x).im) (B.D₁ 2 s) + ip (fun x => (w 3 x).im) (B.D₁ 3 s) = 0 := by
    rw [ip_D₁, ip_D₁, ip_D₁, ip_D₁, ← ip_add_left, ← ip_add_left, ← ip_add_left]
    have : ip (B.dv (fun i x => (w i x).im)) s = 0 := by rw [hd]; simp [ip]
    exact this
  have dp : ∀ i, 0 ≤ d i := fun i => by rw [hdd]; exact sum_nonneg fun x _ => sq_nonneg _
  have d0 := dp 0
  have d1 := dp 1
  have d2 := dp 2
  have d3 := dp 3
  have t0 := dir 0
  have t1 := dir 1
  have t2 := dir 2
  have t3 := dir 3
  simp only [← hdd]
  rw [Fin.sum_univ_four, Fin.sum_univ_four]
  linarith

end Data

end Vide
