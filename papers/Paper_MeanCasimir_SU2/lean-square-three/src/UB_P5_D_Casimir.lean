import Mathlib

/-! Scalar estimate for a summand of the SU(2) tensor product decomposition.
Nonnegativity, monotonicity and the sign of the second differences of the
Bessel ratios are hypotheses. No analytic facts about Bessel functions are
used here. -/

noncomputable section
namespace P5

def casimir (n : ℕ) : ℝ := (n : ℝ) * (n + 2)

def meanRatio (b : ℝ) (r : ℕ → ℝ) (n : ℕ) : ℝ := (n : ℝ) / b + r n

/-- The chord from 0 to k controls the intermediate values of a discretely
convex sequence. The proof compares both secants with the forward slope at l. -/
private theorem chord (r : ℕ → ℝ)
    (hc : ∀ n : ℕ, 0 ≤ r n - 2*r (n+1) + r (n+2))
    (l k : ℕ) (hlk : l ≤ k) :
    (k : ℝ) * r l ≤ ((k : ℝ)-l) * r 0 + (l : ℝ) * r k := by
  have hd : Monotone (fun n : ℕ => r (n+1) - r n) := by
    apply monotone_nat_of_le_succ
    intro n
    change r (n+1) - r n ≤ r (n+2) - r (n+1)
    linarith only [hc n]
  have left (n : ℕ) (hn : n ≤ l) :
      r n - r 0 ≤ (n : ℝ) * (r (l+1) - r l) := by
    induction n with
    | zero => simp
    | succ n ih =>
      have h : n ≤ l := by omega
      push_cast
      linarith only [ih h, hd h]
  have right : ((k : ℝ)-l) * (r (l+1) - r l) ≤ r k - r l := by
    induction k, hlk using Nat.le_induction with
    | base => simp
    | succ n hn ih =>
      push_cast
      linarith only [ih, hd hn]
  have h : (l : ℝ) ≤ k := by exact_mod_cast hlk
  linarith only [mul_le_mul_of_nonneg_left (left l le_rfl) (sub_nonneg.mpr h),
    mul_le_mul_of_nonneg_left right (show 0 ≤ (l : ℝ) by positivity)]

private theorem ratio_bound (r : ℕ → ℝ) (hr : ∀ n, 0 ≤ r n) (ha : Antitone r)
    (hc : ∀ n : ℕ, 0 ≤ r n - 2*r (n+1) + r (n+2)) (l k : ℕ) :
    (l : ℝ)*k*r l - (l : ℝ)^2*r k ≤ r 0 * casimir k / 4 := by
  rcases le_total k l with h | h
  · have hkl : (k : ℝ) ≤ l := by exact_mod_cast h
    have hp : 0 ≤ casimir k := by unfold casimir; positivity
    linarith only [mul_le_mul_of_nonneg_left (ha h) (show 0 ≤ (l : ℝ)*k by positivity),
      mul_le_mul_of_nonneg_left hkl (mul_nonneg (show 0 ≤ (l : ℝ) by positivity) (hr k)),
      mul_nonneg (hr 0) hp]
  · have hs : (l : ℝ)*((k : ℝ)-l) ≤ casimir k / 4 := by
      unfold casimir
      linarith only [sq_nonneg ((k : ℝ)-2*(l : ℝ)), show 0 ≤ (k : ℝ) by positivity]
    linarith only [mul_le_mul_of_nonneg_left (chord r hc l k h)
      (show 0 ≤ (l : ℝ) by positivity), mul_le_mul_of_nonneg_left hs (hr 0)]

/-- Bound on (8). Only two triangle inequalities are needed. In the zero
channel j = k, so the Casimir difference vanishes before any comparison. -/
theorem casimir_bound (b : ℝ) (hb : 0 < b) (r : ℕ → ℝ)
    (hr : ∀ n, 0 ≤ r n) (ha : Antitone r)
    (hc : ∀ n : ℕ, 0 ≤ r n - 2*r (n+1) + r (n+2))
    (j k l : ℕ) (hj : j ≤ l+k) (hk : k ≤ l+j) :
    (3*meanRatio b r l - casimir l/b) * meanRatio b r k +
      (meanRatio b r l - 1/b)/b * ((casimir j - casimir l - casimir k)/2) ≤
      3*meanRatio b r l * meanRatio b r k + r 0*casimir k/(4*b) := by
  have hpos : 0 ≤ casimir k := by unfold casimir; positivity
  by_cases h : l = 0
  · have hzero : casimir l = 0 := by simp [h, casimir]
    have heq : j = k := by omega
    rw [heq, hzero]
    simpa using div_nonneg (mul_nonneg (hr 0) hpos) (show 0 ≤ 4*b by positivity)
  have hl : (1 : ℝ) ≤ l := by exact_mod_cast (show 1 ≤ l by omega)
  have hm : 0 ≤ (meanRatio b r l - 1/b)/b := by
    apply div_nonneg _ hb.le
    unfold meanRatio
    linarith only [div_le_div_of_nonneg_right hl hb.le, hr l]
  have hj' : (j : ℝ) ≤ (l : ℝ) + k := by exact_mod_cast hj
  have hcas : (casimir j - casimir l - casimir k)/2 ≤ (l : ℝ)*k := by
    have hmul : (j : ℝ)*(j+2) ≤ ((l : ℝ)+k)*((l : ℝ)+k+2) := by gcongr
    unfold casimir
    linarith only [hmul]
  calc
    _ ≤ (3*meanRatio b r l - casimir l/b) * meanRatio b r k +
        (meanRatio b r l - 1/b)/b * ((l : ℝ)*k) :=
      add_le_add le_rfl (mul_le_mul_of_nonneg_left hcas hm)
    _ = 3*meanRatio b r l * meanRatio b r k +
        ((l : ℝ)*k*r l - (l : ℝ)^2*r k)/b -
        (2*(l : ℝ)*r k/b + 3*(l : ℝ)*k/b^2) := by
      unfold meanRatio casimir
      field_simp
      ring
    _ ≤ 3*meanRatio b r l * meanRatio b r k +
        ((l : ℝ)*k*r l - (l : ℝ)^2*r k)/b := by
      have hrk := hr k
      exact sub_le_self _ (by positivity)
    _ ≤ _ := by
      rw [show r 0*casimir k/(4*b) = (r 0*casimir k/4)/b by ring]
      exact add_le_add le_rfl (div_le_div_of_nonneg_right (ratio_bound r hr ha hc l k) hb.le)

#print axioms casimir_bound
end P5
