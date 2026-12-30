import Interface

set_option autoImplicit false

namespace Tension

def Cut.toMoment {N : ℕ} {cap : ℝ} {Z A Q : ℕ → ℝ}
    (C : Cut N cap Z A Q) : Moment N cap Q where
  u := C.u
  b := C.b
  bounded := C.bounded
  pos i := (sq_nonneg _).trans (C.row_norm i)
  moment := C.doubled

theorem Moment.nonneg {N : ℕ} {cap : ℝ} {Q : ℕ → ℝ}
    (C : Moment N cap Q) {v : ℕ} (hv : N ≤ v) : 0 ≤ Q v :=
  (C.moment v hv).nonneg fun i =>
    mul_nonneg (C.pos i) (pow_nonneg (C.bounded i).1 _)

theorem Moment.step {N : ℕ} {cap : ℝ} {Q : ℕ → ℝ}
    (C : Moment N cap Q) {v w : ℕ} (hv : N ≤ v) (hw : v ≤ w) :
    Q w ≤ cap ^ (w-v) * Q v := by
  refine hasSum_le (fun i => ?_) (C.moment w (hv.trans hw))
    ((C.moment v hv).mul_left (cap ^ (w-v)))
  change C.b i * C.u i ^ (w-N) ≤ cap ^ (w-v) * (C.b i * C.u i ^ (v-N))
  rw [show w - N = (w - v) + (v - N) by omega, pow_add, mul_left_comm (C.b i)]
  exact mul_le_mul_of_nonneg_right
    (pow_le_pow_left₀ (C.bounded i).1 (C.bounded i).2 _)
    (mul_nonneg (C.pos i) (pow_nonneg (C.bounded i).1 _))

/-- Sum the quadratic inequality before choosing the two coefficients.
The common weight is u^(v-N), including at the endpoint v=N. -/
theorem Cut.schwarz {N : ℕ} {cap : ℝ} {Z A Q : ℕ → ℝ}
    (C : Cut N cap Z A Q) {v : ℕ} (hN : 4 ∣ N) (hv : N ≤ v) :
    A v ^ 2 ≤ Q v * Z v := by
  have he : N / 2 * 2 = N := by
    obtain ⟨m, hm⟩ := hN
    omega
  have quad (x y : ℝ) : 2*x*y * A v ≤ x^2 * Q v + y^2 * Z v := by
    refine hasSum_le (fun i => ?_) ((C.marked v hv).mul_left (2*x*y))
      (((C.doubled v hv).mul_left (x^2)).add ((C.bare v hv).mul_left (y^2)))
    have bare : C.u i ^ v = (C.u i ^ (N/2))^2 * C.u i ^ (v-N) := by
      rw [← pow_mul, ← pow_add, he, Nat.add_sub_of_le hv]
    have mark : C.u i ^ (v-N/2) = C.u i ^ (N/2) * C.u i ^ (v-N) := by
      rw [← pow_add, show v - N/2 = N/2 + (v-N) by omega]
    have row : 2*x*y * (C.a i * C.u i ^ (N/2)) ≤
        x^2 * C.b i + y^2 * (C.u i ^ (N/2))^2 := by
      linarith only [sq_nonneg (x * C.a i - y * C.u i ^ (N/2)),
        mul_le_mul_of_nonneg_left (C.row_norm i) (sq_nonneg x)]
    change 2*x*y * (C.a i * C.u i ^ (v-N/2)) ≤
      x^2 * (C.b i * C.u i ^ (v-N)) + y^2 * C.u i ^ v
    rw [bare, mark]
    linarith only [mul_le_mul_of_nonneg_right row
      (pow_nonneg (C.bounded i).1 (v-N))]
  have hz : 0 ≤ Z v := (C.bare v hv).nonneg fun i =>
    pow_nonneg (C.bounded i).1 _
  rcases hz.eq_or_lt with h | h
  · have aux := quad (A v) ((Q v + 1)/2)
    rw [← h] at aux ⊢
    linarith only [aux]
  · apply le_of_mul_le_mul_right _ h
    linarith only [quad (Z v) (A v)]

private theorem normalized_sq {a b z : ℝ} (hz : 0 < z) (h : a^2 ≤ b*z) :
    (a/z)^2 ≤ b/z := by
  rw [div_pow, div_le_div_iff₀ (pow_pos hz 2) hz]
  linarith only [mul_le_mul_of_nonneg_right h hz.le]

theorem Bands.schwarz {S : Sectors} {N k : ℕ} {Lstar : ℝ}
    (D : Bands S N k Lstar) {M t : ℕ} (hN : 4 ∣ N) (hM : N ≤ M)
    (ht : N ≤ t) (hZ : 0 < S.Z M t) :
    (D.A M t / S.Z M t ^ k)^4 ≤ D.Q M t / S.Z M t ^ k := by
  have hz := pow_pos hZ k
  have ha := normalized_sq hz ((D.time M hM).schwarz hN ht)
  have hp := normalized_sq hz ((D.space t ht).schwarz hN hM)
  rw [show (4 : ℕ) = 2 * 2 by rfl, pow_mul]
  exact (pow_le_pow_left₀ (sq_nonneg _) ha 2).trans hp

end Tension
