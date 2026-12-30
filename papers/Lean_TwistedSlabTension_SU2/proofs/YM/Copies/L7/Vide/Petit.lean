import YM.Copies.L7.Vide.Fond

/-!
# The action of a small field in the Landau gauge

`B` is a flat background, and the field is `U x i = w i x * B.U x i` with unit quaternions `w i x` of
non-negative real part. The one-form is `a i = Im (w i)`.

`a_priori`: if `a` has no divergence and `∑ ‖a‖⁴ ≤ 10⁻⁸`, then
`‖da‖² ≤ 4 S`, `∑ ‖a‖² ≤ N² S` and `∑ ‖a‖⁴ ≤ 43 S²`, where `S` is the action.
-/

open Quaternion Finset

noncomputable section
namespace Vide

lemma one_sub_re_le {W : ℍ[ℝ]} (hW : ‖W‖ = 1) (h : 0 ≤ W.re) : 1 - W.re ≤ ‖W.im‖ ^ 2 := by
  have h1 := dist_one_sq hW
  have h2 := dist_one_sq_le hW h
  linarith

/-- A product of four unit quaternions near `1`, to second order. -/
lemma four_factors {W₁ W₂ W₃ W₄ : ℍ[ℝ]} (h₁ : ‖W₁‖ = 1) (h₂ : ‖W₂‖ = 1) (h₃ : ‖W₃‖ = 1)
    (h₄ : ‖W₄‖ = 1) (r₁ : 0 ≤ W₁.re) (r₂ : 0 ≤ W₂.re) (r₃ : 0 ≤ W₃.re) (r₄ : 0 ≤ W₄.re) :
    ‖W₁ * W₂ * star W₃ * star W₄ - 1 - (W₁.im + W₂.im - W₃.im - W₄.im)‖ ≤
      4 * (‖W₁.im‖ ^ 2 + ‖W₂.im‖ ^ 2 + ‖W₃.im‖ ^ 2 + ‖W₄.im‖ ^ 2) := by
  have s1 : ‖W₁ - 1‖ ≤ ‖W₁ - 1‖ ∧ ‖W₁ - 1 - (W₁ - 1)‖ ≤ 0 := ⟨le_rfl, by simp⟩
  have s2 := tele_step h₂ s1.1 s1.2
  have s3 := tele_step (A := star W₃) (by rw [Quaternion.norm_star, h₃]) s2.1 s2.2
  have s4 := (tele_step (A := star W₄) (by rw [Quaternion.norm_star, h₄]) s3.1 s3.2).2
  have c : ∀ p : ℍ[ℝ], ‖star p - 1‖ = ‖p - 1‖ := by
    intro p
    have : star p - 1 = star (p - 1) := by simp
    rw [this, Quaternion.norm_star]
  rw [c, c] at s4
  have d₁ := dist_one_sq_le h₁ r₁
  have d₂ := dist_one_sq_le h₂ r₂
  have d₃ := dist_one_sq_le h₃ r₃
  have d₄ := dist_one_sq_le h₄ r₄
  -- the real parts
  have re1 : ∀ {W : ℍ[ℝ]}, ‖W‖ = 1 → 0 ≤ W.re → ‖W - 1 - W.im‖ ≤ ‖W.im‖ ^ 2 := by
    intro W hW h
    have e : W - 1 - W.im = ((W.re - 1 : ℝ) : ℍ[ℝ]) := by ext <;> simp
    have h1 : W.re ≤ 1 := by
      have := abs_re_le W; rw [hW] at this; exact (abs_le.1 this).2
    rw [e, Quaternion.norm_coe, Real.norm_eq_abs, abs_of_nonpos (by linarith)]
    linarith [one_sub_re_le hW h]
  have re2 : ∀ {W : ℍ[ℝ]}, ‖W‖ = 1 → 0 ≤ W.re → ‖star W - 1 + W.im‖ ≤ ‖W.im‖ ^ 2 := by
    intro W hW h
    have e : star W - 1 + W.im = star (W - 1 - W.im) := by ext <;> simp
    rw [e, Quaternion.norm_star]
    exact re1 hW h
  have t : W₁ * W₂ * star W₃ * star W₄ - 1 - (W₁.im + W₂.im - W₃.im - W₄.im) =
      (W₁ * W₂ * star W₃ * star W₄ - 1 -
        (W₁ - 1 + (W₂ - 1) + (star W₃ - 1) + (star W₄ - 1))) +
      ((W₁ - 1 - W₁.im) + (W₂ - 1 - W₂.im) + (star W₃ - 1 + W₃.im) + (star W₄ - 1 + W₄.im)) := by
    abel
  rw [t]
  refine (norm_add_le _ _).trans ?_
  have n1 := norm_add_le ((W₁ - 1 - W₁.im) + (W₂ - 1 - W₂.im) + (star W₃ - 1 + W₃.im))
    (star W₄ - 1 + W₄.im)
  have n2 := norm_add_le ((W₁ - 1 - W₁.im) + (W₂ - 1 - W₂.im)) (star W₃ - 1 + W₃.im)
  have n3 := norm_add_le (W₁ - 1 - W₁.im) (W₂ - 1 - W₂.im)
  have g1 := re1 h₁ r₁
  have g2 := re1 h₂ r₂
  have g3 := re2 h₃ r₃
  have g4 := re2 h₄ r₄
  generalize ‖W₁ - 1‖ = r₁ at *
  generalize ‖W₂ - 1‖ = r₂ at *
  generalize ‖W₃ - 1‖ = r₃ at *
  generalize ‖W₄ - 1‖ = r₄ at *
  nlinarith [sq_nonneg (r₁ - r₂), sq_nonneg (r₁ - r₃), sq_nonneg (r₁ - r₄), sq_nonneg (r₂ - r₃),
    sq_nonneg (r₂ - r₄), sq_nonneg (r₃ - r₄)]

/-- The exterior derivative is bounded by the distance of the plaquette to `1`. -/
lemma da_sq_le {W₁ W₂ W₃ W₄ : ℍ[ℝ]} (h₁ : ‖W₁‖ = 1) (h₂ : ‖W₂‖ = 1) (h₃ : ‖W₃‖ = 1)
    (h₄ : ‖W₄‖ = 1) (r₁ : 0 ≤ W₁.re) (r₂ : 0 ≤ W₂.re) (r₃ : 0 ≤ W₃.re) (r₄ : 0 ≤ W₄.re) :
    ‖W₁.im + W₂.im - W₃.im - W₄.im‖ ^ 2 ≤
      3 * (1 - (W₁ * W₂ * star W₃ * star W₄).re) +
      192 * (‖W₁.im‖ ^ 4 + ‖W₂.im‖ ^ 4 + ‖W₃.im‖ ^ 4 + ‖W₄.im‖ ^ 4) := by
  have f := four_factors h₁ h₂ h₃ h₄ r₁ r₂ r₃ r₄
  have hP : ‖W₁ * W₂ * star W₃ * star W₄‖ = 1 := by
    rw [norm_mul, norm_mul, norm_mul, Quaternion.norm_star, Quaternion.norm_star, h₁, h₂, h₃, h₄]
    norm_num
  have d := dist_one_sq hP
  obtain ⟨P, hPe⟩ : ∃ P, P = W₁ * W₂ * star W₃ * star W₄ := ⟨_, rfl⟩
  obtain ⟨u, hu⟩ : ∃ u, u = W₁.im + W₂.im - W₃.im - W₄.im := ⟨_, rfl⟩
  rw [← hPe] at f d ⊢
  rw [← hu] at f ⊢
  have tri : ‖u‖ ≤ ‖P - 1‖ + ‖P - 1 - u‖ := by
    have : u = (P - 1) - (P - 1 - u) := by abel
    calc ‖u‖ = ‖(P - 1) - (P - 1 - u)‖ := by rw [← this]
      _ ≤ _ := norm_sub_le _ _
  have n0 := norm_nonneg u
  have n1 := norm_nonneg (P - 1)
  have n2 := norm_nonneg (P - 1 - u)
  generalize ‖P - 1‖ = p at *
  generalize ‖P - 1 - u‖ = q at *
  generalize ‖W₁.im‖ = b₁ at *
  generalize ‖W₂.im‖ = b₂ at *
  generalize ‖W₃.im‖ = b₃ at *
  generalize ‖W₄.im‖ = b₄ at *
  have s1 : ‖u‖ ^ 2 ≤ 3 / 2 * p ^ 2 + 3 * q ^ 2 := by
    have h1 := pow_le_pow_left₀ n0 tri 2
    nlinarith [sq_nonneg (p - 2 * q)]
  have s2 : q ^ 2 ≤ 16 * (b₁ ^ 2 + b₂ ^ 2 + b₃ ^ 2 + b₄ ^ 2) ^ 2 := by
    have := pow_le_pow_left₀ n2 f 2
    linarith
  have s3 : (b₁ ^ 2 + b₂ ^ 2 + b₃ ^ 2 + b₄ ^ 2) ^ 2 ≤ 4 * (b₁ ^ 4 + b₂ ^ 4 + b₃ ^ 4 + b₄ ^ 4) := by
    nlinarith [sq_nonneg (b₁ ^ 2 - b₂ ^ 2), sq_nonneg (b₁ ^ 2 - b₃ ^ 2),
      sq_nonneg (b₁ ^ 2 - b₄ ^ 2), sq_nonneg (b₂ ^ 2 - b₃ ^ 2), sq_nonneg (b₂ ^ 2 - b₄ ^ 2),
      sq_nonneg (b₃ ^ 2 - b₄ ^ 2)]
  linarith

namespace Data

variable {G : Type*} [AddCommGroup G] {B : Data G}

/-- The plaquette of the field `w B` in the flat background `B`. -/
lemma plaq_split (hB : B.Flat) (w : Fin 4 → G → ℍ[ℝ]) {i j : Fin 4} (hij : i < j) (x : G) :
    B.ζ i j x • ((w i x * B.U x i) * (w j (x + B.e i) * B.U (x + B.e i) j) *
        star (w i (x + B.e j) * B.U (x + B.e j) i) * star (w j x * B.U x j)) =
      w i x * tau (B.W i) (B.e i) (w j) x * star (tau (B.W j) (B.e j) (w i) x) * star (w j x) := by
  have h := hB.comm hij x
  have key : B.ζ i j x • (B.U (x + B.e i) j * star (B.U (x + B.e j) i)) =
      star (B.U x i) * B.U x j := by
    have h1 : B.U (x + B.e i) j * star (B.U (x + B.e j) i) =
        B.ζ i j x • (star (B.U x i) * B.U x j) := by
      have h2 : star (B.U x i) * (B.U x i * B.U (x + B.e i) j) * star (B.U (x + B.e j) i) =
          B.U (x + B.e i) j * star (B.U (x + B.e j) i) := by
        rw [star_mul_cancel_left (B.unit x i)]
      rw [← h2, h]
      simp only [mul_smul_comm, smul_mul_assoc, mul_assoc, mul_star_of_unit (B.unit (x + B.e j) i),
        mul_one]
    rw [h1, smul_smul, B.sign, one_smul]
  calc _ = w i x * B.U x i * w j (x + B.e i) *
        (B.ζ i j x • (B.U (x + B.e i) j * star (B.U (x + B.e j) i))) *
        star (w i (x + B.e j)) * star (B.U x j) * star (w j x) := by
        simp only [star_mul, mul_assoc, mul_smul_comm, smul_mul_assoc]
    _ = _ := by
        rw [key]
        simp only [tau, W, star_mul, star_star, mul_assoc]

variable [Fintype G]

/-- The estimate for one plane. -/
lemma plane_estimate (hB : B.Flat) {w : Fin 4 → G → ℍ[ℝ]} (hw : ∀ i x, ‖w i x‖ = 1)
    (hr : ∀ i x, 0 ≤ (w i x).re) {i j : Fin 4} (hij : i < j) :
    nsq (B.D₁ i (fun x => (w j x).im) - B.D₁ j (fun x => (w i x).im)) ≤
      3 * ∑ x, (1 - (B.ζ i j x • ((w i x * B.U x i) * (w j (x + B.e i) * B.U (x + B.e i) j) *
        star (w i (x + B.e j) * B.U (x + B.e j) i) * star (w j x * B.U x j))).re) +
      384 * (qua (fun x => (w i x).im) + qua (fun x => (w j x).im)) := by
  have s1 : ∑ x, ‖(w j (x + B.e i)).im‖ ^ 4 = qua (fun x => (w j x).im) :=
    sum_shift (fun x => ‖(w j x).im‖ ^ 4) _
  have s2 : ∑ x, ‖(w i (x + B.e j)).im‖ ^ 4 = qua (fun x => (w i x).im) :=
    sum_shift (fun x => ‖(w i x).im‖ ^ 4) _
  calc nsq (B.D₁ i (fun x => (w j x).im) - B.D₁ j (fun x => (w i x).im))
      ≤ ∑ x, (3 * (1 - (B.ζ i j x • ((w i x * B.U x i) * (w j (x + B.e i) * B.U (x + B.e i) j) *
        star (w i (x + B.e j) * B.U (x + B.e j) i) * star (w j x * B.U x j))).re) +
        192 * (‖(w i x).im‖ ^ 4 + ‖(w j (x + B.e i)).im‖ ^ 4 + ‖(w i (x + B.e j)).im‖ ^ 4 +
          ‖(w j x).im‖ ^ 4)) := by
        refine sum_le_sum fun x _ => ?_
        rw [plaq_split hB w hij x]
        have h := da_sq_le (W₁ := w i x) (W₂ := tau (B.W i) (B.e i) (w j) x)
          (W₃ := tau (B.W j) (B.e j) (w i) x) (W₄ := w j x) (hw i x)
          (by rw [tau, norm_conj (B.unitW i x), hw]) (by rw [tau, norm_conj (B.unitW j x), hw])
          (hw j x) (hr i x) (by rw [tau, re_conj (B.unitW i x)]; exact hr _ _)
          (by rw [tau, re_conj (B.unitW j x)]; exact hr _ _) (hr j x)
        have i1 : (tau (B.W i) (B.e i) (w j) x).im =
            B.W i x * (w j (x + B.e i)).im * star (B.W i x) := im_conj (B.unitW i x) _
        have i2 : (tau (B.W j) (B.e j) (w i) x).im =
            B.W j x * (w i (x + B.e j)).im * star (B.W j x) := im_conj (B.unitW j x) _
        rw [i1, i2, norm_conj (B.unitW i x), norm_conj (B.unitW j x)] at h
        have e : (B.D₁ i (fun x => (w j x).im) - B.D₁ j (fun x => (w i x).im)) x =
            (w i x).im + B.W i x * (w j (x + B.e i)).im * star (B.W i x) -
              B.W j x * (w i (x + B.e j)).im * star (B.W j x) - (w j x).im := by
          simp only [Pi.sub_apply, D₁, nab, tau]
          abel
        rw [e]
        exact h
    _ = _ := by
        rw [sum_add_distrib, ← mul_sum, ← mul_sum, sum_add_distrib, sum_add_distrib,
          sum_add_distrib, s1, s2]
        simp only [qua]
        ring

/-- **The a priori estimate.** -/
theorem a_priori (hB : B.Flat) {N m n : ℕ} (hC : B.Closed N m n) {w : Fin 4 → G → ℍ[ℝ]}
    (hw : ∀ i x, ‖w i x‖ = 1) (hr : ∀ i x, 0 ≤ (w i x).re)
    (hd : B.dv (fun i x => (w i x).im) = 0)
    (hs : ∑ i, qua (fun x => (w i x).im) ≤ 1 / 10 ^ 8) :
    B.dsq (fun i x => (w i x).im) ≤ 4 * act B.e B.ζ (fun x i => w i x * B.U x i) ∧
    ∑ i, nsq (fun x => (w i x).im) ≤ (N : ℝ) ^ 2 * act B.e B.ζ (fun x i => w i x * B.U x i) ∧
    ∑ i, qua (fun x => (w i x).im) ≤ 43 * act B.e B.ζ (fun x i => w i x * B.U x i) ^ 2 := by
  obtain ⟨a, ha⟩ : ∃ a : Fin 4 → G → ℍ[ℝ], a = fun i x => (w i x).im := ⟨_, rfl⟩
  have ha' : ∀ i, (fun x => (w i x).im) = a i := fun i => by rw [ha]
  obtain ⟨S, hS⟩ : ∃ S, S = act B.e B.ζ (fun x i => w i x * B.U x i) := ⟨_, rfl⟩
  have im : ∀ i x, (a i x).re = 0 := fun i x => by rw [ha]; simp
  have q0 : ∀ i, 0 ≤ qua (a i) := fun i => sum_nonneg fun x _ => by positivity
  have sq0 : ∀ i, 0 ≤ Real.sqrt (qua (a i)) := fun i => Real.sqrt_nonneg _
  have sq2 : ∀ i, qua (a i) = Real.sqrt (qua (a i)) ^ 2 := fun i => (Real.sq_sqrt (q0 i)).symm
  have P := fun i => poincare_E hB hC (im i)
  have e01 := plane_estimate hB hw hr (i := 0) (j := 1) (by decide)
  have e02 := plane_estimate hB hw hr (i := 0) (j := 2) (by decide)
  have e03 := plane_estimate hB hw hr (i := 0) (j := 3) (by decide)
  have e12 := plane_estimate hB hw hr (i := 1) (j := 2) (by decide)
  have e13 := plane_estimate hB hw hr (i := 1) (j := 3) (by decide)
  have e23 := plane_estimate hB hw hr (i := 2) (j := 3) (by decide)
  simp only [ha'] at e01 e02 e03 e12 e13 e23 hs ⊢
  rw [← ha] at hd ⊢
  rw [← hS]
  have hE := form_energy hB hd
  have total : B.dsq a ≤ 3 * S + 1152 * ∑ i, qua (a i) := by
    rw [hS, act]
    simp only [sum_add_distrib, Fin.sum_univ_four] at e01 e02 e03 e12 e13 e23 ⊢
    rw [dsq]
    linarith
  rw [Fin.sum_univ_four] at hs total ⊢
  rw [Fin.sum_univ_four]
  -- each `√(∑ ‖a i‖⁴)` is at most `10⁻⁴`
  have small : ∀ i, Real.sqrt (qua (a i)) ≤ 1 / 10 ^ 4 := by
    have h : ∀ i, qua (a i) ≤ 1 / 10 ^ 8 := by
      intro i
      have h0 := q0 0; have h1 := q0 1; have h2 := q0 2; have h3 := q0 3
      fin_cases i <;> simp only [Fin.isValue, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] <;> linarith
    intro i
    rw [Real.sqrt_le_left (by positivity)]
    refine (h i).trans (le_of_eq (by norm_num))
  have qs : ∀ i, qua (a i) ≤ 1 / 10 ^ 4 * (13 / 8 * B.E (a i)) := by
    intro i
    calc qua (a i) = Real.sqrt (qua (a i)) * Real.sqrt (qua (a i)) := by
          rw [← sq]; exact sq2 i
      _ ≤ _ := mul_le_mul (small i) (P i).1 (sq0 i) (by positivity)
  have E0 : ∀ i, 0 ≤ B.E (a i) := fun i => B.E_nonneg _
  have ds : B.dsq a ≤ 4 * S := by
    have h0 := qs 0; have h1 := qs 1; have h2 := qs 2; have h3 := qs 3
    have g0 := E0 0; have g1 := E0 1; have g2 := E0 2; have g3 := E0 3
    norm_num at h0 h1 h2 h3
    linarith
  refine ⟨ds, ?_, ?_⟩
  · have h0 := (P 0).2; have h1 := (P 1).2; have h2 := (P 2).2; have h3 := (P 3).2
    have : (N : ℝ) ^ 2 / 4 * B.dsq a ≤ (N : ℝ) ^ 2 / 4 * (4 * S) :=
      mul_le_mul_of_nonneg_left ds (by positivity)
    rw [← hE] at this
    linarith
  · have h0 := (P 0).1; have h1 := (P 1).1; have h2 := (P 2).1; have h3 := (P 3).1
    have g0 := sq0 0; have g1 := sq0 1; have g2 := sq0 2; have g3 := sq0 3
    rw [sq2 0, sq2 1, sq2 2, sq2 3]
    generalize Real.sqrt (qua (a 0)) = r₀ at *
    generalize Real.sqrt (qua (a 1)) = r₁ at *
    generalize Real.sqrt (qua (a 2)) = r₂ at *
    generalize Real.sqrt (qua (a 3)) = r₃ at *
    have hsum : r₀ + r₁ + r₂ + r₃ ≤ 13 / 2 * S := by linarith
    have hsq := pow_le_pow_left₀ (by positivity) hsum 2
    have c : r₀ ^ 2 + r₁ ^ 2 + r₂ ^ 2 + r₃ ^ 2 ≤ (r₀ + r₁ + r₂ + r₃) ^ 2 := by
      have := mul_nonneg g0 g1; have := mul_nonneg g0 g2; have := mul_nonneg g0 g3
      have := mul_nonneg g1 g2; have := mul_nonneg g1 g3; have := mul_nonneg g2 g3
      nlinarith
    nlinarith [sq_nonneg S]

end Data

end Vide
