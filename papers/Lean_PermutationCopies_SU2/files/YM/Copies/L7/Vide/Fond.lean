import YM.Copies.L7.Vide.Critique

/-!
# Linear estimates in a flat background

`B` is a flat field: all its plaquettes, with their signs, are `1`. The covariant shifts of `B` commute.

* `form_energy`: for a one-form `a` without divergence, `∑_i ‖∇a_i‖² = ∑_{i<j} ‖∇_i a_j - ∇_j a_i‖²`.
* `poincare_flat`: the Poincaré inequality and the Sobolev inequality for functions with imaginary values.
  The hypotheses in the directions `2` and `3` are only about `‖v‖`, so that signs across the seams are allowed.
-/

open Quaternion Finset

noncomputable section
namespace Vide.Data

variable {G : Type*} [AddCommGroup G] {B : Data G}

/-- All plaquettes are `1`. -/
def Flat (B : Data G) : Prop := ∀ i j, i < j → ∀ x, B.P i j x = 1

lemma Flat.comm (hB : B.Flat) {i j : Fin 4} (hij : i < j) (x : G) :
    B.U x i * B.U (x + B.e i) j = B.ζ i j x • (B.U x j * B.U (x + B.e j) i) := by
  have h := plaq_dist (a := B.U x i) (b := B.U (x + B.e i) j) (B.unit (x + B.e j) i) (B.unit x j)
    (B.sign i j x)
  have h1 : B.ζ i j x • (B.U x i * B.U (x + B.e i) j * star (B.U (x + B.e j) i) *
      star (B.U x j)) = 1 := hB i j hij x
  rw [h1, sub_self, norm_zero, norm_eq_zero, sub_eq_zero] at h
  exact h

lemma tau_comm_lt (hB : B.Flat) {i j : Fin 4} (hij : i < j) (f : G → ℍ[ℝ]) :
    tau (B.W i) (B.e i) (tau (B.W j) (B.e j) f) = tau (B.W j) (B.e j) (tau (B.W i) (B.e i) f) := by
  funext x
  have h := hB.comm hij x
  have e : x + B.e j + B.e i = x + B.e i + B.e j := add_right_comm _ _ _
  have key : ∀ y : ℍ[ℝ], (B.U x i * B.U (x + B.e i) j) * y * star (B.U x i * B.U (x + B.e i) j) =
      (B.U x j * B.U (x + B.e j) i) * y * star (B.U x j * B.U (x + B.e j) i) := by
    intro y
    rw [h, Quaternion.star_smul, smul_mul_assoc, smul_mul_assoc, mul_smul_comm, smul_smul,
      B.sign, one_smul]
  have k := key (f (x + B.e i + B.e j))
  simp only [star_mul, mul_assoc] at k
  simp only [tau, W, e, mul_assoc]
  exact k

lemma tau_comm (hB : B.Flat) {i j : Fin 4} (hij : i ≠ j) (f : G → ℍ[ℝ]) :
    tau (B.W i) (B.e i) (tau (B.W j) (B.e j) f) = tau (B.W j) (B.e j) (tau (B.W i) (B.e i) f) := by
  rcases lt_or_gt_of_ne hij with h | h
  · exact tau_comm_lt hB h f
  · exact (tau_comm_lt hB h f).symm

lemma tauInv_comm (hB : B.Flat) {i j : Fin 4} (hij : i ≠ j) (f : G → ℍ[ℝ]) :
    tauInv (B.W j) (B.e j) (tau (B.W i) (B.e i) f) =
      tau (B.W i) (B.e i) (tauInv (B.W j) (B.e j) f) := by
  have h := tau_comm hB hij (tauInv (B.W j) (B.e j) f)
  rw [tau_tauInv (B.unitW j)] at h
  rw [h, tauInv_tau (B.unitW j)]

variable [Fintype G]

/-- In a flat background the cross terms of the Weitzenböck formula cancel. -/
lemma cross_flat (hB : B.Flat) {i j : Fin 4} (hij : i ≠ j) (u v : G → ℍ[ℝ]) :
    ip (B.D₁ i u) (B.D₁ j v) = ip (B.D₂ i v) (B.D₂ j u) := by
  have h := cross (W := B.W i) (V := B.W j) (B.e i) (B.e j) u v
  rw [tauInv_comm hB hij, sub_self] at h
  have z : ip v (0 : G → ℍ[ℝ]) = 0 := by simp [ip]
  rw [z] at h
  exact sub_eq_zero.1 h

/-- The covariant divergence of a one-form. -/
noncomputable def dv (B : Data G) (a : Fin 4 → G → ℍ[ℝ]) : G → ℍ[ℝ] :=
  B.D₂ 0 (a 0) + B.D₂ 1 (a 1) + B.D₂ 2 (a 2) + B.D₂ 3 (a 3)

/-- The square of the norm of the exterior derivative of a one-form. -/
noncomputable def dsq (B : Data G) (a : Fin 4 → G → ℍ[ℝ]) : ℝ :=
  nsq (B.D₁ 0 (a 1) - B.D₁ 1 (a 0)) + nsq (B.D₁ 0 (a 2) - B.D₁ 2 (a 0)) +
  nsq (B.D₁ 0 (a 3) - B.D₁ 3 (a 0)) + nsq (B.D₁ 1 (a 2) - B.D₁ 2 (a 1)) +
  nsq (B.D₁ 1 (a 3) - B.D₁ 3 (a 1)) + nsq (B.D₁ 2 (a 3) - B.D₁ 3 (a 2))

omit [AddCommGroup G] in
lemma nsq_sub (f g : G → ℍ[ℝ]) : nsq (f - g) = nsq f + nsq g - 2 * ip f g := by
  simp only [← ip_self, ip_sub_left, ip_sub_right]
  rw [ip_comm g f]; ring

lemma form_energy (hB : B.Flat) {a : Fin 4 → G → ℍ[ℝ]} (hd : B.dv a = 0) :
    B.E (a 0) + B.E (a 1) + B.E (a 2) + B.E (a 3) = B.dsq a := by
  have z : ip (B.dv a) (B.dv a) = 0 := by rw [hd]; simp [ip]
  simp only [dv, ip_add_left, ip_add_right] at z
  rw [ip_comm (B.D₂ 1 (a 1)) (B.D₂ 0 (a 0)), ip_comm (B.D₂ 2 (a 2)) (B.D₂ 0 (a 0)),
    ip_comm (B.D₂ 3 (a 3)) (B.D₂ 0 (a 0)), ip_comm (B.D₂ 2 (a 2)) (B.D₂ 1 (a 1)),
    ip_comm (B.D₂ 3 (a 3)) (B.D₂ 1 (a 1)), ip_comm (B.D₂ 3 (a 3)) (B.D₂ 2 (a 2))] at z
  have n : ∀ i, ip (B.D₂ i (a i)) (B.D₂ i (a i)) = nsq (B.D₁ i (a i)) := by
    intro i; rw [ip_self]; exact nsq_nabInv (B.unitW i) _ _
  rw [n, n, n, n] at z
  simp only [E, dsq, nsq_sub]
  rw [cross_flat hB (i := 0) (j := 1) (by decide), cross_flat hB (i := 0) (j := 2) (by decide),
    cross_flat hB (i := 0) (j := 3) (by decide), cross_flat hB (i := 1) (j := 2) (by decide),
    cross_flat hB (i := 1) (j := 3) (by decide), cross_flat hB (i := 2) (j := 3) (by decide)]
  linarith

/-! ### The Poincaré inequality in a flat background -/

lemma kato (B : Data G) (i : Fin 4) (f : G → ℍ[ℝ]) :
    ∑ x, (‖f (x + B.e i)‖ - ‖f x‖) ^ 2 ≤ nsq (B.D₁ i f) := by
  refine sum_le_sum fun x _ => ?_
  have h1 : ‖f (x + B.e i)‖ = ‖B.U x i * f (x + B.e i) * star (B.U x i)‖ :=
    (norm_conj (B.unit x i) _).symm
  have h2 := abs_norm_sub_norm_le (B.U x i * f (x + B.e i) * star (B.U x i)) (f x)
  rw [← h1] at h2
  have h3 := pow_le_pow_left₀ (abs_nonneg _) h2 2
  rwa [sq_abs] at h3

/-- **Poincaré and Sobolev inequalities in a flat background.** -/
theorem poincare_flat (hB : B.Flat) {N m n : ℕ} (hC : B.Closed N m n) {v : G → ℍ[ℝ]}
    (hv : ∀ x, (v x).re = 0) {d₀ d₁ d₂ d₃ : ℝ} (h₀ : nsq (B.D₁ 0 v) ≤ d₀)
    (h₁ : nsq (B.D₁ 1 v) ≤ d₁) (h₂ : ∑ x, (‖v (x + B.e 2)‖ - ‖v x‖) ^ 2 ≤ d₂)
    (h₃ : ∑ x, (‖v (x + B.e 3)‖ - ‖v x‖) ^ 2 ≤ d₃) :
    Real.sqrt (qua v) ≤ 13 / 8 * (d₀ + d₁ + d₂ + d₃) ∧
      nsq v ≤ (N : ℝ) ^ 2 / 4 * (d₀ + d₁) := by
  have Nr : (0 : ℝ) < N := Nat.cast_pos.2 hC.pos
  have n0 := nsq_nonneg (B.D₁ 0 v)
  have n1 := nsq_nonneg (B.D₁ 1 v)
  have nv := nsq_nonneg v
  have hn : nsq v ≤ (N : ℝ) ^ 2 / 4 * (d₀ + d₁) := by
    have l0 := B.line_sum 0 v hC.per0
    have l1 := B.line_sum 1 v hC.per1
    calc nsq v ≤ ∑ x, 1 / 4 * (‖B.T 0 N x * v x * star (B.T 0 N x) - v x‖ ^ 2 +
          ‖B.T 1 N x * v x * star (B.T 1 N x) - v x‖ ^ 2) := by
          refine sum_le_sum fun x _ => ?_
          have r := rigid_pair (B.norm_T 0 N x) (B.norm_T 1 N x) (hv x)
          have h := holonomy_flat (fun x => hB 0 1 (by decide) x) hC.per0 hC.per1 x
          rw [hC.sgn01, neg_one_smul] at h
          rw [h, neg_add_cancel, norm_zero] at r
          linarith
      _ = 1 / 4 * (∑ x, ‖B.T 0 N x * v x * star (B.T 0 N x) - v x‖ ^ 2 +
          ∑ x, ‖B.T 1 N x * v x * star (B.T 1 N x) - v x‖ ^ 2) := by
          rw [← mul_sum, sum_add_distrib]
      _ ≤ _ := by
          have := mul_le_mul_of_nonneg_left (add_le_add h₀ h₁) (sq_nonneg (N : ℝ))
          nlinarith
  refine ⟨?_, hn⟩
  have k0 := (B.kato 0 v).trans h₀
  have k1 := (B.kato 1 v).trans h₁
  have p : ∀ i, 0 ≤ ∑ x, (‖v (x + B.e i)‖ - ‖v x‖) ^ 2 := fun i =>
    sum_nonneg fun x _ => sq_nonneg _
  have p2 := p 2
  have p3 := p 3
  have pos : 0 ≤ 13 / 8 * (d₀ + d₁ + d₂ + d₃) := by linarith
  rw [Real.sqrt_le_left pos]
  refine (hC.sob (fun x => ‖v x‖) (fun x => norm_nonneg _)).trans ?_
  have hF : 2 / (N : ℝ) ^ 2 * nsq v ≤ 1 / 2 * (d₀ + d₁) := by
    calc 2 / (N : ℝ) ^ 2 * nsq v ≤ 2 / (N : ℝ) ^ 2 * ((N : ℝ) ^ 2 / 4 * (d₀ + d₁)) :=
          mul_le_mul_of_nonneg_left hn (by positivity)
      _ = _ := by field_simp; ring
  have hF0 : 0 ≤ 2 / (N : ℝ) ^ 2 * nsq v := by positivity
  have p0 := p 0
  have p1 := p 1
  have ev : ∑ x, ‖v x‖ ^ 2 = nsq v := rfl
  rw [ev]
  refine pow_le_pow_left₀ (by linarith) ?_ 2
  linarith

/-- The same inequalities, with the energy of `v`. -/
lemma poincare_E (hB : B.Flat) {N m n : ℕ} (hC : B.Closed N m n) {v : G → ℍ[ℝ]}
    (hv : ∀ x, (v x).re = 0) :
    Real.sqrt (qua v) ≤ 13 / 8 * B.E v ∧ nsq v ≤ (N : ℝ) ^ 2 / 4 * B.E v := by
  have h := poincare_flat hB hC hv le_rfl le_rfl (B.kato 2 v) (B.kato 3 v)
  refine ⟨h.1, h.2.trans ?_⟩
  have h2 := nsq_nonneg (B.D₁ 2 v)
  have h3 := nsq_nonneg (B.D₁ 3 v)
  refine mul_le_mul_of_nonneg_left ?_ (by positivity)
  rw [E]; linarith

end Vide.Data
