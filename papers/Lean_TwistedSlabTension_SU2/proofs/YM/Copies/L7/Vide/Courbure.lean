import YM.Copies.L7.Vide.Calcul

/-!
# The curvature of a lattice field

`Data` is a field of unit quaternions on a finite commutative group with four steps `e 0, …, e 3`, and
a sign `±1` on each plaquette which does not change in the two orthogonal directions.

* `bianchi_sum`: the lattice Bianchi identity, with its error.
* `curvature_inequality`: if the covariant divergence of the curvature is zero, then
  `‖∇K‖₂² ≤ 600 ‖K‖₄⁴ + 8 ‖K‖₃³`.
-/

open Quaternion Finset

noncomputable section
namespace Vide

/-! ### The six faces of a cube -/

/-- The Bianchi identity at one cube. The twelve links of the cube are unit quaternions, and the signs
`z₁ z₂ z₃` belong to the three pairs of opposite faces. -/
lemma cube_bound {i₀ iⱼ iₖ iⱼₖ j₀ jᵢ jₖ jᵢₖ k₀ kᵢ kⱼ kᵢⱼ : ℍ[ℝ]} {z₁ z₂ z₃ : ℝ}
    (h1 : ‖i₀‖ = 1) (h2 : ‖iⱼ‖ = 1) (h3 : ‖iₖ‖ = 1) (h4 : ‖iⱼₖ‖ = 1)
    (h5 : ‖j₀‖ = 1) (h6 : ‖jᵢ‖ = 1) (h7 : ‖jₖ‖ = 1) (h8 : ‖jᵢₖ‖ = 1)
    (h9 : ‖k₀‖ = 1) (h10 : ‖kᵢ‖ = 1) (h11 : ‖kⱼ‖ = 1) (h12 : ‖kᵢⱼ‖ = 1)
    (hz₁ : z₁ * z₁ = 1) (hz₂ : z₂ * z₂ = 1) (hz₃ : z₃ * z₃ = 1)
    {p₁ p₂ p₃ p₄ p₅ p₆ : ℍ[ℝ]}
    (e₁ : p₁ = z₁ • (jᵢ * kᵢⱼ * star jᵢₖ * star kᵢ)) (e₂ : p₂ = z₂ • (i₀ * kᵢ * star iₖ * star k₀))
    (e₃ : p₃ = z₃ • (iₖ * jᵢₖ * star iⱼₖ * star jₖ)) (e₄ : p₄ = z₁ • (j₀ * kⱼ * star jₖ * star k₀))
    (e₅ : p₅ = z₂ • (iⱼ * kᵢⱼ * star iⱼₖ * star kⱼ)) (e₆ : p₆ = z₃ • (i₀ * jᵢ * star iⱼ * star j₀)) :
    ‖(i₀ * p₁.im * star i₀ - p₄.im) - (j₀ * p₅.im * star j₀ - p₂.im) +
        (k₀ * p₃.im * star k₀ - p₆.im)‖ ≤
      5 / 2 * (‖p₁ - 1‖ ^ 2 + ‖p₂ - 1‖ ^ 2 + ‖p₃ - 1‖ ^ 2 + ‖p₄ - 1‖ ^ 2 + ‖p₅ - 1‖ ^ 2 +
        ‖p₆ - 1‖ ^ 2) := by
  have abs_z : ∀ {z : ℝ}, z * z = 1 → ‖z‖ = 1 := by
    intro z hz
    rw [Real.norm_eq_abs]
    rcases mul_self_eq_one_iff.1 hz with h | h <;> rw [h] <;> norm_num
  have np : ∀ {z : ℝ} {a b c d : ℍ[ℝ]}, z * z = 1 → ‖a‖ = 1 → ‖b‖ = 1 → ‖c‖ = 1 → ‖d‖ = 1 →
      ‖z • (a * b * star c * star d)‖ = 1 := by
    intro z a b c d hz ha hb hc hd
    rw [norm_smul, abs_z hz, norm_mul, norm_mul, norm_mul, Quaternion.norm_star,
      Quaternion.norm_star, ha, hb, hc, hd]
    norm_num
  have n2 : ‖p₂‖ = 1 := e₂ ▸ np hz₂ h1 h10 h3 h9
  have n3 : ‖p₃‖ = 1 := e₃ ▸ np hz₃ h3 h8 h4 h7
  have n4 : ‖p₄‖ = 1 := e₄ ▸ np hz₁ h5 h11 h7 h9
  have n5 : ‖p₅‖ = 1 := e₅ ▸ np hz₂ h2 h12 h4 h11
  have n6 : ‖p₆‖ = 1 := e₆ ▸ np hz₃ h1 h6 h2 h5
  -- the product of the six faces
  have hB : (i₀ * (jᵢ * kᵢⱼ * star jᵢₖ * star kᵢ) * star i₀) * (i₀ * kᵢ * star iₖ * star k₀) *
      (k₀ * (iₖ * jᵢₖ * star iⱼₖ * star jₖ) * star k₀) * star (j₀ * kⱼ * star jₖ * star k₀) *
      star (j₀ * (iⱼ * kᵢⱼ * star iⱼₖ * star kⱼ) * star j₀) * star (i₀ * jᵢ * star iⱼ * star j₀) =
      1 := by
    simp only [star_mul, star_star, mul_assoc, star_mul_cancel_left h1, star_mul_cancel_left h2,
      star_mul_cancel_left h3, star_mul_cancel_left h4, star_mul_cancel_left h5,
      star_mul_cancel_left h7, star_mul_cancel_left h8,
      star_mul_cancel_left h9, star_mul_cancel_left h10, star_mul_cancel_left h11,
      mul_star_cancel_left h6, mul_star_cancel_left h12, mul_star_of_unit h1]
  have hprod : (i₀ * p₁ * star i₀) * p₂ * (k₀ * p₃ * star k₀) * star p₄ *
      star (j₀ * p₅ * star j₀) * star p₆ = 1 := by
    have s : (i₀ * p₁ * star i₀) * p₂ * (k₀ * p₃ * star k₀) * star p₄ *
        star (j₀ * p₅ * star j₀) * star p₆ = ((z₁ * z₁) * (z₂ * z₂) * (z₃ * z₃)) •
        ((i₀ * (jᵢ * kᵢⱼ * star jᵢₖ * star kᵢ) * star i₀) * (i₀ * kᵢ * star iₖ * star k₀) *
      (k₀ * (iₖ * jᵢₖ * star iⱼₖ * star jₖ) * star k₀) * star (j₀ * kⱼ * star jₖ * star k₀) *
      star (j₀ * (iⱼ * kᵢⱼ * star iⱼₖ * star kⱼ) * star j₀) *
      star (i₀ * jᵢ * star iⱼ * star j₀)) := by
      rw [e₁, e₂, e₃, e₄, e₅, e₆]
      simp only [Quaternion.star_smul, mul_smul_comm, smul_mul_assoc, smul_smul]
      congr 1
      ring
    rw [s, hB, hz₁, hz₂, hz₃]; simp
  have m3 : ‖k₀ * p₃ * star k₀‖ = 1 := by rw [norm_conj h9, n3]
  have m5 : ‖j₀ * p₅ * star j₀‖ = 1 := by rw [norm_conj h5, n5]
  have six := six_factors n2 m3 (by rw [Quaternion.norm_star, n4])
    (by rw [Quaternion.norm_star, m5]) (by rw [Quaternion.norm_star, n6]) hprod
  have c1 : ∀ {a : ℍ[ℝ]}, ‖a‖ = 1 → ∀ p : ℍ[ℝ], ‖a * p * star a - 1‖ = ‖p - 1‖ := by
    intro a ha p
    have : a * p * star a - 1 = a * (p - 1) * star a := by
      rw [mul_sub, sub_mul, mul_one, mul_star_of_unit ha]
    rw [this, norm_conj ha]
  have c2 : ∀ p : ℍ[ℝ], ‖star p - 1‖ = ‖p - 1‖ := by
    intro p
    have : star p - 1 = star (p - 1) := by simp
    rw [this, Quaternion.norm_star]
  rw [c1 h1, c1 h9, c2, c2, c2, c1 h5] at six
  refine le_trans (le_of_eq_of_le ?_ (norm_im_le _)) six
  congr 1
  have one_im : (1 : ℍ[ℝ]).im = 0 := by ext <;> simp
  simp only [im_add', im_sub', im_star', im_conj h1, im_conj h5, im_conj h9, one_im, sub_zero]
  abel

/-! ### Fields on a finite commutative group -/

/-- A field of unit quaternions on the links of a commutative group with the four steps `e i`, and a
sign on each plaquette. The sign of a plaquette does not change under a step in an orthogonal
direction. -/
structure Data (G : Type*) [AddCommGroup G] where
  U : G → Fin 4 → ℍ[ℝ]
  e : Fin 4 → G
  ζ : Fin 4 → Fin 4 → G → ℝ
  unit : ∀ x i, ‖U x i‖ = 1
  sign : ∀ i j x, ζ i j x * ζ i j x = 1
  ortho : ∀ i j k x, k ≠ i → k ≠ j → ζ i j (x + e k) = ζ i j x

variable {G : Type*} [AddCommGroup G]

namespace Data

variable (D : Data G)

/-- The field on the links of one direction. -/
def W (i : Fin 4) : G → ℍ[ℝ] := fun x => D.U x i

/-- The product around a plaquette, with its sign. -/
noncomputable def P (i j : Fin 4) (x : G) : ℍ[ℝ] :=
  D.ζ i j x • (D.U x i * D.U (x + D.e i) j * star (D.U (x + D.e j) i) * star (D.U x j))

/-- The curvature. -/
noncomputable def K (i j : Fin 4) : G → ℍ[ℝ] := fun x => (D.P i j x).im

/-- Covariant difference in the direction `i`. -/
noncomputable def D₁ (i : Fin 4) (f : G → ℍ[ℝ]) : G → ℍ[ℝ] := nab (D.W i) (D.e i) f

/-- The adjoint of the covariant difference in the direction `i`. -/
noncomputable def D₂ (i : Fin 4) (f : G → ℍ[ℝ]) : G → ℍ[ℝ] := nabInv (D.W i) (D.e i) f

lemma unitW (i : Fin 4) : ∀ x, ‖D.W i x‖ = 1 := fun x => D.unit x i

lemma norm_ζ (i j : Fin 4) (x : G) : ‖D.ζ i j x‖ = 1 := by
  rw [Real.norm_eq_abs]
  rcases mul_self_eq_one_iff.1 (D.sign i j x) with h | h <;> rw [h] <;> norm_num

lemma norm_P (i j : Fin 4) (x : G) : ‖D.P i j x‖ = 1 := by
  rw [P, norm_smul, D.norm_ζ, norm_mul, norm_mul, norm_mul, Quaternion.norm_star,
    Quaternion.norm_star, D.unit, D.unit, D.unit, D.unit]
  norm_num

lemma isCurv (i j : Fin 4) : IsCurv (D.W i) (D.W j) (D.e i) (D.e j) (D.K i j) := by
  intro y
  rw [K, P, im_smul', norm_smul, D.norm_ζ, one_mul]
  rfl

/-- The lattice Bianchi identity at one cube, with its error. -/
lemma bianchi_point {i j k : Fin 4} (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) (x : G)
    (h : ∀ y, 0 ≤ (D.P i j y).re ∧ 0 ≤ (D.P i k y).re ∧ 0 ≤ (D.P j k y).re) :
    ‖(D.D₁ i (D.K j k) - D.D₁ j (D.K i k) + D.D₁ k (D.K i j)) x‖ ≤
      5 * (‖D.K j k (x + D.e i)‖ ^ 2 + ‖D.K i k x‖ ^ 2 + ‖D.K i j (x + D.e k)‖ ^ 2 +
        ‖D.K j k x‖ ^ 2 + ‖D.K i k (x + D.e j)‖ ^ 2 + ‖D.K i j x‖ ^ 2) := by
  have key := cube_bound (D.unit x i) (D.unit (x + D.e j) i) (D.unit (x + D.e k) i)
    (D.unit (x + D.e j + D.e k) i) (D.unit x j) (D.unit (x + D.e i) j) (D.unit (x + D.e k) j)
    (D.unit (x + D.e i + D.e k) j) (D.unit x k) (D.unit (x + D.e i) k) (D.unit (x + D.e j) k)
    (D.unit (x + D.e i + D.e j) k) (D.sign j k x) (D.sign i k x) (D.sign i j x)
    (p₁ := D.P j k (x + D.e i)) (p₂ := D.P i k x) (p₃ := D.P i j (x + D.e k)) (p₄ := D.P j k x)
    (p₅ := D.P i k (x + D.e j)) (p₆ := D.P i j x)
    (by rw [P, D.ortho j k i x hij hik]) rfl
    (by rw [P, D.ortho i j k x hik.symm hjk.symm, add_right_comm x (D.e k) (D.e i),
      add_right_comm x (D.e k) (D.e j)]) rfl
    (by rw [P, D.ortho i k j x hij.symm hjk, add_right_comm x (D.e j) (D.e i)]) rfl
  have d : ∀ a b y, 0 ≤ (D.P a b y).re → ‖D.P a b y - 1‖ ^ 2 ≤ 2 * ‖D.K a b y‖ ^ 2 :=
    fun a b y hy => dist_one_sq_le (D.norm_P a b y) hy
  have d1 := d j k (x + D.e i) (h _).2.2
  have d2 := d i k x (h _).2.1
  have d3 := d i j (x + D.e k) (h _).1
  have d4 := d j k x (h _).2.2
  have d5 := d i k (x + D.e j) (h _).2.1
  have d6 := d i j x (h _).1
  calc ‖(D.D₁ i (D.K j k) - D.D₁ j (D.K i k) + D.D₁ k (D.K i j)) x‖
      = ‖(D.U x i * (D.P j k (x + D.e i)).im * star (D.U x i) - (D.P j k x).im) -
          (D.U x j * (D.P i k (x + D.e j)).im * star (D.U x j) - (D.P i k x).im) +
          (D.U x k * (D.P i j (x + D.e k)).im * star (D.U x k) - (D.P i j x).im)‖ := rfl
    _ ≤ _ := key
    _ ≤ _ := by linarith

variable [Fintype G]

/-- The fourth power of the norm of `ℓ⁴`. -/
noncomputable def _root_.Vide.qua (f : G → ℍ[ℝ]) : ℝ := ∑ x, ‖f x‖ ^ 4

/-- The Bianchi identity summed over the lattice. -/
lemma bianchi_sum {i j k : Fin 4} (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k)
    (h : ∀ y, 0 ≤ (D.P i j y).re ∧ 0 ≤ (D.P i k y).re ∧ 0 ≤ (D.P j k y).re) :
    nsq (D.D₁ i (D.K j k) - D.D₁ j (D.K i k) + D.D₁ k (D.K i j)) ≤
      300 * (qua (D.K j k) + qua (D.K i k) + qua (D.K i j)) := by
  have six : ∀ {n t₁ t₂ t₃ t₄ t₅ t₆ : ℝ}, 0 ≤ n → n ≤ 5 * (t₁ ^ 2 + t₂ ^ 2 + t₃ ^ 2 + t₄ ^ 2 +
      t₅ ^ 2 + t₆ ^ 2) → n ^ 2 ≤ 150 * (t₁ ^ 4 + t₂ ^ 4 + t₃ ^ 4 + t₄ ^ 4 + t₅ ^ 4 + t₆ ^ 4) := by
    intro n t₁ t₂ t₃ t₄ t₅ t₆ hn h
    have h1 := pow_le_pow_left₀ hn h 2
    have q : ∀ a b : ℝ, 2 * (a ^ 2 * b ^ 2) ≤ a ^ 4 + b ^ 4 := by
      intro a b; nlinarith [sq_nonneg (a ^ 2 - b ^ 2)]
    have := q t₁ t₂; have := q t₁ t₃; have := q t₁ t₄; have := q t₁ t₅; have := q t₁ t₆
    have := q t₂ t₃; have := q t₂ t₄; have := q t₂ t₅; have := q t₂ t₆; have := q t₃ t₄
    have := q t₃ t₅; have := q t₃ t₆; have := q t₄ t₅; have := q t₄ t₆; have := q t₅ t₆
    refine h1.trans ?_
    ring_nf at *
    linarith
  have s1 : ∑ x, ‖D.K j k (x + D.e i)‖ ^ 4 = qua (D.K j k) :=
    sum_shift (fun x => ‖D.K j k x‖ ^ 4) _
  have s2 : ∑ x, ‖D.K i k (x + D.e j)‖ ^ 4 = qua (D.K i k) :=
    sum_shift (fun x => ‖D.K i k x‖ ^ 4) _
  have s3 : ∑ x, ‖D.K i j (x + D.e k)‖ ^ 4 = qua (D.K i j) :=
    sum_shift (fun x => ‖D.K i j x‖ ^ 4) _
  calc nsq (D.D₁ i (D.K j k) - D.D₁ j (D.K i k) + D.D₁ k (D.K i j))
      ≤ ∑ x, 150 * (‖D.K j k (x + D.e i)‖ ^ 4 + ‖D.K i k x‖ ^ 4 + ‖D.K i j (x + D.e k)‖ ^ 4 +
        ‖D.K j k x‖ ^ 4 + ‖D.K i k (x + D.e j)‖ ^ 4 + ‖D.K i j x‖ ^ 4) :=
        sum_le_sum fun x _ => six (norm_nonneg _) (D.bianchi_point hij hik hjk x h)
    _ = _ := by
        rw [← mul_sum]
        simp only [sum_add_distrib]
        rw [s1, s2, s3]
        simp only [qua]
        ring

/-- The energy of a function: the sum of the squares of its four covariant differences. -/
noncomputable def E (f : G → ℍ[ℝ]) : ℝ :=
  nsq (D.D₁ 0 f) + nsq (D.D₁ 1 f) + nsq (D.D₁ 2 f) + nsq (D.D₁ 3 f)

/-- **The curvature inequality.** If the covariant divergence of the curvature is zero, then the energy
of the curvature is bounded by its norms in `ℓ⁴` and in `ℓ³`. -/
theorem curvature_inequality (h : ∀ i j, i < j → ∀ y, 0 ≤ (D.P i j y).re)
    (J0 : D.D₂ 1 (D.K 0 1) + D.D₂ 2 (D.K 0 2) + D.D₂ 3 (D.K 0 3) = 0)
    (J1 : D.D₂ 0 (D.K 0 1) - D.D₂ 2 (D.K 1 2) - D.D₂ 3 (D.K 1 3) = 0)
    (J2 : D.D₂ 0 (D.K 0 2) + D.D₂ 1 (D.K 1 2) - D.D₂ 3 (D.K 2 3) = 0)
    (J3 : D.D₂ 0 (D.K 0 3) + D.D₂ 1 (D.K 1 3) + D.D₂ 2 (D.K 2 3) = 0) :
    D.E (D.K 0 1) + D.E (D.K 0 2) + D.E (D.K 0 3) + D.E (D.K 1 2) + D.E (D.K 1 3) +
        D.E (D.K 2 3) ≤
      600 * (qua (D.K 0 1) + qua (D.K 0 2) + qua (D.K 0 3) + qua (D.K 1 2) + qua (D.K 1 3) +
        qua (D.K 2 3)) +
      8 * (cub (D.K 0 1) + cub (D.K 0 2) + cub (D.K 0 3) + cub (D.K 1 2) + cub (D.K 1 3) +
        cub (D.K 2 3)) := by
  have b1 := D.bianchi_sum (i := 0) (j := 1) (k := 2) (by decide) (by decide) (by decide)
    (fun y => ⟨h _ _ (by decide) y, h _ _ (by decide) y, h _ _ (by decide) y⟩)
  have b2 := D.bianchi_sum (i := 0) (j := 1) (k := 3) (by decide) (by decide) (by decide)
    (fun y => ⟨h _ _ (by decide) y, h _ _ (by decide) y, h _ _ (by decide) y⟩)
  have b3 := D.bianchi_sum (i := 0) (j := 2) (k := 3) (by decide) (by decide) (by decide)
    (fun y => ⟨h _ _ (by decide) y, h _ _ (by decide) y, h _ _ (by decide) y⟩)
  have b4 := D.bianchi_sum (i := 1) (j := 2) (k := 3) (by decide) (by decide) (by decide)
    (fun y => ⟨h _ _ (by decide) y, h _ _ (by decide) y, h _ _ (by decide) y⟩)
  have t1 := triple (D.unitW 0) (D.unitW 1) (D.unitW 2) (D.e 0) (D.e 1) (D.e 2) (D.isCurv 1 2)
    (D.isCurv 0 2) (D.isCurv 0 1)
  have t2 := triple (D.unitW 0) (D.unitW 1) (D.unitW 3) (D.e 0) (D.e 1) (D.e 3) (D.isCurv 1 3)
    (D.isCurv 0 3) (D.isCurv 0 1)
  have t3 := triple (D.unitW 0) (D.unitW 2) (D.unitW 3) (D.e 0) (D.e 2) (D.e 3) (D.isCurv 2 3)
    (D.isCurv 0 3) (D.isCurv 0 2)
  have t4 := triple (D.unitW 1) (D.unitW 2) (D.unitW 3) (D.e 1) (D.e 2) (D.e 3) (D.isCurv 2 3)
    (D.isCurv 1 3) (D.isCurv 1 2)
  have j0 := (div_zero (D.unitW 1) (D.unitW 2) (D.unitW 3) (D.e 1) (D.e 2) (D.e 3)).1 J0
  have j1 := (div_zero (D.unitW 0) (D.unitW 2) (D.unitW 3) (D.e 0) (D.e 2) (D.e 3)).2.2 J1
  have j2 := (div_zero (D.unitW 0) (D.unitW 1) (D.unitW 3) (D.e 0) (D.e 1) (D.e 3)).2.1 J2
  have j3 := (div_zero (D.unitW 0) (D.unitW 1) (D.unitW 2) (D.e 0) (D.e 1) (D.e 2)).1 J3
  simp only [E, D₁, D₂] at *
  linarith

end Data

end Vide
