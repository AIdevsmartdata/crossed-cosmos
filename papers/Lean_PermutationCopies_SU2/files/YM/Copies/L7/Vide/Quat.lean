import Mathlib

/-!
# Unit quaternions: the pointwise lemmas

* conjugation by a unit quaternion;
* `comm4`: the commutator of two parallel transports is bounded by the curvature;
* `six_factors`: six unit quaternions with product `1`;
* `rigid_pair`: two unit quaternions that almost anticommute move every imaginary quaternion.
-/

open Quaternion

namespace Vide

lemma normsq (q : ℍ[ℝ]) : ‖q‖ ^ 2 = q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 := by
  rw [sq, ← Quaternion.normSq_eq_norm_mul_self, Quaternion.normSq_def']

lemma normsq_im (q : ℍ[ℝ]) : ‖q.im‖ ^ 2 = q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 := by
  rw [normsq]; simp

lemma normsq_re_im (q : ℍ[ℝ]) : ‖q‖ ^ 2 = q.re ^ 2 + ‖q.im‖ ^ 2 := by
  rw [normsq, normsq_im]; ring

lemma norm_im_le (q : ℍ[ℝ]) : ‖q.im‖ ≤ ‖q‖ := by
  have h := normsq_re_im q
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (norm_nonneg _) (two_ne_zero)).1
    (by nlinarith [sq_nonneg q.re])

lemma abs_re_le (q : ℍ[ℝ]) : |q.re| ≤ ‖q‖ := by
  have h := normsq_re_im q
  exact abs_le_of_sq_le_sq (by nlinarith [sq_nonneg ‖q.im‖]) (norm_nonneg _)

lemma mul_star_of_unit {a : ℍ[ℝ]} (ha : ‖a‖ = 1) : a * star a = 1 := by
  rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, ha]; norm_num

lemma star_mul_of_unit {a : ℍ[ℝ]} (ha : ‖a‖ = 1) : star a * a = 1 := by
  rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, ha]; norm_num

lemma mul_star_cancel_left {a : ℍ[ℝ]} (ha : ‖a‖ = 1) (z : ℍ[ℝ]) : a * (star a * z) = z := by
  rw [← mul_assoc, mul_star_of_unit ha, one_mul]

lemma star_mul_cancel_left {a : ℍ[ℝ]} (ha : ‖a‖ = 1) (z : ℍ[ℝ]) : star a * (a * z) = z := by
  rw [← mul_assoc, star_mul_of_unit ha, one_mul]

lemma re_mul_comm (a b : ℍ[ℝ]) : (a * b).re = (b * a).re := by
  simp only [Quaternion.re_mul]; ring

lemma norm_conj {a : ℍ[ℝ]} (ha : ‖a‖ = 1) (u : ℍ[ℝ]) : ‖a * u * star a‖ = ‖u‖ := by
  rw [norm_mul, norm_mul, Quaternion.norm_star, ha]; ring

lemma norm_conj' {a : ℍ[ℝ]} (ha : ‖a‖ = 1) (u : ℍ[ℝ]) : ‖star a * u * a‖ = ‖u‖ := by
  rw [norm_mul, norm_mul, Quaternion.norm_star, ha]; ring

lemma inner_conj (a u v : ℍ[ℝ]) :
    inner ℝ (a * u * star a) v = inner ℝ u (star a * v * a) := by
  rw [Quaternion.inner_def, Quaternion.inner_def,
    show a * u * star a * star v = a * (u * star a * star v) by simp only [mul_assoc],
    re_mul_comm]
  simp only [star_mul, star_star, mul_assoc]

lemma re_conj {a : ℍ[ℝ]} (ha : ‖a‖ = 1) (u : ℍ[ℝ]) : (a * u * star a).re = u.re := by
  rw [mul_assoc, re_mul_comm, mul_assoc, star_mul_of_unit ha, mul_one]

lemma im_conj {a : ℍ[ℝ]} (ha : ‖a‖ = 1) (u : ℍ[ℝ]) :
    (a * u * star a).im = a * u.im * star a := by
  have h : a * u * star a = (u.re : ℍ[ℝ]) + a * u.im * star a := by
    calc a * u * star a = a * ((u.re : ℍ[ℝ]) + u.im) * star a := by rw [Quaternion.re_add_im]
      _ = (u.re : ℍ[ℝ]) * (a * star a) + a * u.im * star a := by
          rw [mul_add, add_mul, ← Quaternion.coe_commutes, mul_assoc]
      _ = _ := by rw [mul_star_of_unit ha, mul_one]
  rw [h]
  ext
  · simp; ring
  · simp
  · simp
  · simp

lemma im_star' (u : ℍ[ℝ]) : (star u).im = -u.im := by
  ext <;> simp

lemma im_smul' (r : ℝ) (u : ℍ[ℝ]) : (r • u).im = r • u.im := by
  ext <;> simp

lemma im_add' (u v : ℍ[ℝ]) : (u + v).im = u.im + v.im := by
  ext <;> simp

lemma im_sub' (u v : ℍ[ℝ]) : (u - v).im = u.im - v.im := by
  ext <;> simp

/-! ### The commutator of two transports -/

lemma comm_le (p v : ℍ[ℝ]) : ‖p * v - v * p‖ ≤ 2 * ‖p.im‖ * ‖v‖ := by
  have h : p * v - v * p = p.im * v - v * p.im := by
    ext <;> simp <;> ring
  rw [h]
  calc ‖p.im * v - v * p.im‖ ≤ ‖p.im * v‖ + ‖v * p.im‖ := norm_sub_le _ _
    _ = 2 * ‖p.im‖ * ‖v‖ := by rw [norm_mul, norm_mul]; ring

lemma comm4 {a b c d : ℍ[ℝ]} (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hc : ‖c‖ = 1) (hd : ‖d‖ = 1)
    (u : ℍ[ℝ]) :
    ‖star d * (a * u * star a) * d - c * (star b * u * b) * star c‖ ≤
      2 * ‖(a * b * star c * star d).im‖ * ‖u‖ := by
  have h : (a * b * star c * star d) * (d * (star d * (a * u * star a) * d -
      c * (star b * u * b) * star c) * star d) =
      (a * b * star c * star d) * (a * u * star a) -
        (a * u * star a) * (a * b * star c * star d) := by
    simp only [mul_sub, sub_mul, mul_assoc, mul_star_cancel_left hd, star_mul_cancel_left hd,
      star_mul_cancel_left hc, mul_star_cancel_left hb, star_mul_cancel_left ha,
      mul_star_of_unit hd, mul_one]
  have hP : ‖a * b * star c * star d‖ = 1 := by
    rw [norm_mul, norm_mul, norm_mul, Quaternion.norm_star, Quaternion.norm_star, ha, hb, hc, hd]
    norm_num
  calc ‖star d * (a * u * star a) * d - c * (star b * u * b) * star c‖
      = ‖(a * b * star c * star d) * (d * (star d * (a * u * star a) * d -
          c * (star b * u * b) * star c) * star d)‖ := by
        rw [norm_mul, hP, one_mul, norm_conj hd]
    _ = ‖(a * b * star c * star d) * (a * u * star a) -
          (a * u * star a) * (a * b * star c * star d)‖ := by rw [h]
    _ ≤ _ := comm_le _ _
    _ = _ := by rw [norm_conj ha]

/-! ### Six unit quaternions with product one -/

lemma tele_step {p A s : ℍ[ℝ]} {R D : ℝ} (hA : ‖A‖ = 1) (h1 : ‖p - 1‖ ≤ R)
    (h2 : ‖p - 1 - s‖ ≤ D) :
    ‖p * A - 1‖ ≤ R + ‖A - 1‖ ∧ ‖p * A - 1 - (s + (A - 1))‖ ≤ D + R * ‖A - 1‖ := by
  constructor
  · have e : p * A - 1 = (p - 1) * A + (A - 1) := by noncomm_ring
    rw [e]
    refine (norm_add_le _ _).trans ?_
    rw [norm_mul, hA, mul_one]
    linarith
  · have e : p * A - 1 - (s + (A - 1)) = (p - 1 - s) + (p - 1) * (A - 1) := by noncomm_ring
    rw [e]
    refine (norm_add_le _ _).trans ?_
    rw [norm_mul]
    have := mul_le_mul_of_nonneg_right h1 (norm_nonneg (A - 1))
    linarith

lemma six_factors {A₁ A₂ A₃ A₄ A₅ A₆ : ℍ[ℝ]} (h₂ : ‖A₂‖ = 1) (h₃ : ‖A₃‖ = 1)
    (h₄ : ‖A₄‖ = 1) (h₅ : ‖A₅‖ = 1) (h₆ : ‖A₆‖ = 1) (h : A₁ * A₂ * A₃ * A₄ * A₅ * A₆ = 1) :
    ‖(A₁ - 1) + (A₂ - 1) + (A₃ - 1) + (A₄ - 1) + (A₅ - 1) + (A₆ - 1)‖ ≤
      5 / 2 * (‖A₁ - 1‖ ^ 2 + ‖A₂ - 1‖ ^ 2 + ‖A₃ - 1‖ ^ 2 + ‖A₄ - 1‖ ^ 2 + ‖A₅ - 1‖ ^ 2 +
        ‖A₆ - 1‖ ^ 2) := by
  have s1 : ‖A₁ - 1‖ ≤ ‖A₁ - 1‖ ∧ ‖A₁ - 1 - (A₁ - 1)‖ ≤ 0 := ⟨le_rfl, by simp⟩
  have s2 := tele_step h₂ s1.1 s1.2
  have s3 := tele_step h₃ s2.1 s2.2
  have s4 := tele_step h₄ s3.1 s3.2
  have s5 := tele_step h₅ s4.1 s4.2
  have s6 := (tele_step h₆ s5.1 s5.2).2
  rw [h, sub_self, zero_sub, norm_neg] at s6
  refine s6.trans ?_
  generalize ‖A₁ - 1‖ = r₁
  generalize ‖A₂ - 1‖ = r₂
  generalize ‖A₃ - 1‖ = r₃
  generalize ‖A₄ - 1‖ = r₄
  generalize ‖A₅ - 1‖ = r₅
  generalize ‖A₆ - 1‖ = r₆
  nlinarith [sq_nonneg (r₁ - r₂), sq_nonneg (r₁ - r₃), sq_nonneg (r₁ - r₄), sq_nonneg (r₁ - r₅),
    sq_nonneg (r₁ - r₆), sq_nonneg (r₂ - r₃), sq_nonneg (r₂ - r₄), sq_nonneg (r₂ - r₅),
    sq_nonneg (r₂ - r₆), sq_nonneg (r₃ - r₄), sq_nonneg (r₃ - r₅), sq_nonneg (r₃ - r₆),
    sq_nonneg (r₄ - r₅), sq_nonneg (r₄ - r₆), sq_nonneg (r₅ - r₆)]

/-- For a unit quaternion with non-negative real part, the distance to `1` is controlled by the
imaginary part. -/
lemma dist_one_sq_le {p : ℍ[ℝ]} (hp : ‖p‖ = 1) (h : 0 ≤ p.re) :
    ‖p - 1‖ ^ 2 ≤ 2 * ‖p.im‖ ^ 2 := by
  have h1 := normsq_re_im p
  have h2 := normsq_re_im (p - 1)
  have h3 : (p - 1).im = p.im := by ext <;> simp
  have h4 : (p - 1).re = p.re - 1 := by simp
  rw [h3, h4] at h2
  rw [hp] at h1
  have h5 : p.re ≤ 1 := by nlinarith [sq_nonneg ‖p.im‖]
  nlinarith

/-- For a unit quaternion the square of the distance to `1` is `2 (1 - Re p)`. -/
lemma dist_one_sq {p : ℍ[ℝ]} (hp : ‖p‖ = 1) : ‖p - 1‖ ^ 2 = 2 * (1 - p.re) := by
  have h1 := normsq_re_im p
  have h2 := normsq_re_im (p - 1)
  have h3 : (p - 1).im = p.im := by ext <;> simp
  have h4 : (p - 1).re = p.re - 1 := by simp
  rw [h3, h4] at h2
  rw [hp] at h1
  nlinarith

/-! ### A rigid pair -/

lemma norm_conj_sub_sq {a v : ℍ[ℝ]} (ha : ‖a‖ = 1) (hv : v.re = 0) :
    ‖a * v * star a - v‖ ^ 2 = 4 * ((1 - a.re ^ 2) * ‖v‖ ^ 2 -
      (a.imI * v.imI + a.imJ * v.imJ + a.imK * v.imK) ^ 2) := by
  have h1 : ‖a * v * star a - v‖ = ‖a * v - v * a‖ := by
    have : (a * v * star a - v) * a = a * v - v * a := by
      rw [sub_mul, mul_assoc (a * v), star_mul_of_unit ha, mul_one]
    rw [← this, norm_mul, ha, mul_one]
  have h2 : 1 - a.re ^ 2 = a.imI ^ 2 + a.imJ ^ 2 + a.imK ^ 2 := by
    have := normsq a
    rw [ha] at this
    linarith
  rw [h1, h2, normsq, normsq]
  simp only [Quaternion.re_sub, Quaternion.imI_sub, Quaternion.imJ_sub, Quaternion.imK_sub,
    Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul, hv]
  ring

lemma cauchy3 (p q r x y z : ℝ) :
    (p * x + q * y + r * z) ^ 2 ≤ (p ^ 2 + q ^ 2 + r ^ 2) * (x ^ 2 + y ^ 2 + z ^ 2) := by
  nlinarith [sq_nonneg (p * y - q * x), sq_nonneg (p * z - r * x), sq_nonneg (q * z - r * y)]

/-- The largest eigenvalue of the Gram matrix of two vectors of length at most one. -/
lemma gram_bound {a₁ a₂ a₃ b₁ b₂ b₃ v₁ v₂ v₃ : ℝ} (ha : a₁ ^ 2 + a₂ ^ 2 + a₃ ^ 2 ≤ 1)
    (hb : b₁ ^ 2 + b₂ ^ 2 + b₃ ^ 2 ≤ 1) :
    (a₁ * v₁ + a₂ * v₂ + a₃ * v₃) ^ 2 + (b₁ * v₁ + b₂ * v₂ + b₃ * v₃) ^ 2 ≤
      (1 + |a₁ * b₁ + a₂ * b₂ + a₃ * b₃|) * (v₁ ^ 2 + v₂ ^ 2 + v₃ ^ 2) := by
  obtain ⟨x, hx⟩ : ∃ x, x = a₁ * v₁ + a₂ * v₂ + a₃ * v₃ := ⟨_, rfl⟩
  obtain ⟨y, hy⟩ : ∃ y, y = b₁ * v₁ + b₂ * v₂ + b₃ * v₃ := ⟨_, rfl⟩
  obtain ⟨s, hs⟩ : ∃ s, s = a₁ * b₁ + a₂ * b₂ + a₃ * b₃ := ⟨_, rfl⟩
  rw [← hx, ← hy, ← hs]
  have hV : 0 ≤ v₁ ^ 2 + v₂ ^ 2 + v₃ ^ 2 := by positivity
  rcases (show 0 ≤ x ^ 2 + y ^ 2 by positivity).eq_or_lt with h0 | h0
  · rw [← h0]; positivity
  -- Cauchy-Schwarz for `v` and `x a + y b`
  have e : x ^ 2 + y ^ 2 = (x * a₁ + y * b₁) * v₁ + (x * a₂ + y * b₂) * v₂ +
      (x * a₃ + y * b₃) * v₃ := by rw [sq, sq]; nth_rw 2 [hx]; nth_rw 2 [hy]; ring
  have cs : (x ^ 2 + y ^ 2) ^ 2 ≤ ((x * a₁ + y * b₁) ^ 2 + (x * a₂ + y * b₂) ^ 2 +
      (x * a₃ + y * b₃) ^ 2) * (v₁ ^ 2 + v₂ ^ 2 + v₃ ^ 2) := by
    rw [e]
    exact cauchy3 _ _ _ _ _ _
  have e2 : (x * a₁ + y * b₁) ^ 2 + (x * a₂ + y * b₂) ^ 2 + (x * a₃ + y * b₃) ^ 2 =
      x ^ 2 * (a₁ ^ 2 + a₂ ^ 2 + a₃ ^ 2) + 2 * (x * y) * s +
        y ^ 2 * (b₁ ^ 2 + b₂ ^ 2 + b₃ ^ 2) := by rw [hs]; ring
  have e3 : 2 * (x * y) * s ≤ |s| * (x ^ 2 + y ^ 2) := by
    have h1 : 2 * (x * y) * s ≤ |2 * (x * y)| * |s| := by
      rw [← abs_mul]; exact le_abs_self _
    have h2 : |2 * (x * y)| ≤ x ^ 2 + y ^ 2 := by
      rw [abs_le]; constructor <;> nlinarith [sq_nonneg (x + y), sq_nonneg (x - y)]
    nlinarith [abs_nonneg s]
  have e4 : (x * a₁ + y * b₁) ^ 2 + (x * a₂ + y * b₂) ^ 2 + (x * a₃ + y * b₃) ^ 2 ≤
      (1 + |s|) * (x ^ 2 + y ^ 2) := by
    rw [e2]
    have h1 := mul_le_mul_of_nonneg_left ha (sq_nonneg x)
    have h2 := mul_le_mul_of_nonneg_left hb (sq_nonneg y)
    linarith
  have f : (x ^ 2 + y ^ 2) * (x ^ 2 + y ^ 2) ≤
      (x ^ 2 + y ^ 2) * ((1 + |s|) * (v₁ ^ 2 + v₂ ^ 2 + v₃ ^ 2)) := by
    calc (x ^ 2 + y ^ 2) * (x ^ 2 + y ^ 2) = (x ^ 2 + y ^ 2) ^ 2 := by ring
      _ ≤ _ := cs
      _ ≤ ((1 + |s|) * (x ^ 2 + y ^ 2)) * (v₁ ^ 2 + v₂ ^ 2 + v₃ ^ 2) :=
          mul_le_mul_of_nonneg_right e4 hV
      _ = _ := by ring
  exact le_of_mul_le_mul_left f h0

/-- **A rigid pair.** If the unit quaternions `a` and `b` almost anticommute, then no imaginary
quaternion is almost fixed by the two conjugations. -/
lemma rigid_pair {a b v : ℍ[ℝ]} (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hv : v.re = 0) :
    ‖v‖ ^ 2 ≤ 1 / 4 * (‖a * v * star a - v‖ ^ 2 + ‖b * v * star b - v‖ ^ 2) +
      2 * ‖a * b + b * a‖ * ‖v‖ ^ 2 := by
  obtain ⟨δ, hδ⟩ : ∃ δ, δ = ‖a * b + b * a‖ := ⟨_, rfl⟩
  rw [← hδ]
  have δ0 : 0 ≤ δ := hδ ▸ norm_nonneg _
  have δ2 : δ ≤ 2 := by
    rw [hδ]
    refine (norm_add_le _ _).trans ?_
    rw [norm_mul, norm_mul, ha, hb]; norm_num
  have ra : |a.re| ≤ δ / 2 := by
    have h : 2 * a.re = (star b * (a * b + b * a)).re := by
      rw [mul_add, Quaternion.re_add, star_mul_cancel_left hb, re_mul_comm, mul_assoc,
        mul_star_of_unit hb, mul_one]; ring
    have h2 := abs_re_le (star b * (a * b + b * a))
    rw [← h, norm_mul, Quaternion.norm_star, hb, one_mul, ← hδ, abs_mul, abs_two] at h2
    linarith
  have rb : |b.re| ≤ δ / 2 := by
    have h : 2 * b.re = (star a * (a * b + b * a)).re := by
      rw [mul_add, Quaternion.re_add, star_mul_cancel_left ha, re_mul_comm (star a), mul_assoc,
        mul_star_of_unit ha, mul_one]; ring
    have h2 := abs_re_le (star a * (a * b + b * a))
    rw [← h, norm_mul, Quaternion.norm_star, ha, one_mul, ← hδ, abs_mul, abs_two] at h2
    linarith
  have rab : |(a * b).re| ≤ δ / 2 := by
    have h : 2 * (a * b).re = (a * b + b * a).re := by
      rw [Quaternion.re_add, re_mul_comm b a]; ring
    have h2 := abs_re_le (a * b + b * a)
    rw [← h, ← hδ, abs_mul, abs_two] at h2
    linarith
  have hs : |a.imI * b.imI + a.imJ * b.imJ + a.imK * b.imK| ≤ δ ^ 2 / 4 + δ / 2 := by
    have h : a.imI * b.imI + a.imJ * b.imJ + a.imK * b.imK = a.re * b.re - (a * b).re := by
      rw [Quaternion.re_mul]; ring
    rw [h]
    refine (abs_sub _ _).trans ?_
    rw [abs_mul]
    have := mul_le_mul ra rb (abs_nonneg _) (by positivity)
    nlinarith
  have na := normsq a
  have nb := normsq b
  rw [ha] at na
  rw [hb] at nb
  have g := gram_bound (v₁ := v.imI) (v₂ := v.imJ) (v₃ := v.imK)
    (show a.imI ^ 2 + a.imJ ^ 2 + a.imK ^ 2 ≤ 1 by nlinarith [sq_nonneg a.re])
    (show b.imI ^ 2 + b.imJ ^ 2 + b.imK ^ 2 ≤ 1 by nlinarith [sq_nonneg b.re])
  have nv : v.imI ^ 2 + v.imJ ^ 2 + v.imK ^ 2 = ‖v‖ ^ 2 := by rw [normsq, hv]; ring
  rw [nv] at g
  rw [norm_conj_sub_sq ha hv, norm_conj_sub_sq hb hv]
  have V0 : 0 ≤ ‖v‖ ^ 2 := sq_nonneg _
  have qa : a.re ^ 2 ≤ δ ^ 2 / 4 := by
    have := mul_self_le_mul_self (abs_nonneg _) ra
    rw [abs_mul_abs_self] at this
    nlinarith
  have qb : b.re ^ 2 ≤ δ ^ 2 / 4 := by
    have := mul_self_le_mul_self (abs_nonneg _) rb
    rw [abs_mul_abs_self] at this
    nlinarith
  have q : a.re ^ 2 + b.re ^ 2 + |a.imI * b.imI + a.imJ * b.imJ + a.imK * b.imK| ≤ 2 * δ := by
    nlinarith
  have q2 := mul_le_mul_of_nonneg_right q V0
  nlinarith

end Vide
