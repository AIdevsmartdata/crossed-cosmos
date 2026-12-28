import Mathlib

/-!
Scalar proof of the periodic information test. In the notation of Section 5,
q is the normalised mass of the spectral tail, t = sqrt(p₁/p₀), and x,y are
the two higher moments. The spectral inequalities, including those involving
the rank-one subtraction, are hypotheses. No estimate of Wilson data is made.
-/
namespace TwoSections31

theorem upper_polynomial {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y)
    (hymax : y ≤ 0.002) (hu : x ≤ 0.00348 + 0.75*y) :
    (1+x)^4 ≤ 1.014 * (1+y)^3 := by
  have hh : (1+x)^4 ≤ (1+(0.00348+0.75*y))^4 :=
    pow_le_pow_left₀ (by linarith) (by linarith) 4
  linarith only [hh, hy, pow_le_pow_left₀ hy hymax 2,
    pow_le_pow_left₀ hy hymax 3, pow_le_pow_left₀ hy hymax 4]

theorem bound_scalar {q t x y : ℝ}
    (hq : 0 ≤ q) (ht : 0 ≤ t) (hx : 0 ≤ x) (hy : 0 ≤ y)
    (hwt : t^2 ≤ q) (hmax : x ≤ q*t) (hxy : x^2 ≤ q*y)
    (hyq : y ≤ q^2) (hcost : 30*q + 31/3*t^2 ≤ 1) :
    (1+x)^4 ≤ 1.014 * (1+y)^3 := by
  have hq' : q ≤ 1/30 := by linarith [sq_nonneg t]
  have ht' : t ≤ 0.158 := by nlinarith only [hwt,hcost,sq_nonneg (t-0.158)]
  apply upper_polynomial hx hy
  · linarith only [hyq, pow_le_pow_left₀ hq hq' 2]
  rcases hq.eq_or_lt with h | h
  · rw [← h, zero_mul] at hmax
    linarith
  have hsup : 2*t*x - q*t^2 ≤ y := by
    apply le_of_mul_le_mul_left _ h
    linarith only [hxy, sq_nonneg (x-q*t)]
  have he : x - 0.75*y ≤ q*t*(1-0.75*t) := by
    linarith only [hsup,mul_nonneg (sub_nonneg.mpr hmax)
      (show 0 ≤ 1-1.5*t by linarith)]
  let d : ℝ := 0.158
  have hd : t ≤ d := ht'
  have hu : 0 ≤ 1 - 0.75*(d+t) - 31/3*(d^2+d*t+t^2)
      + 31/4*(d^3+d^2*t+d*t^2+t^3) := by
    dsimp [d]
    linarith only [ht,ht',pow_le_pow_left₀ ht ht' 2,sq_nonneg t,pow_nonneg ht 3]
  have hmon := mul_nonneg (sub_nonneg.mpr hd) hu
  dsimp [d] at hmon
  have hup := mul_le_mul_of_nonneg_right hcost
    (mul_nonneg ht (show 0 ≤ 1-0.75*t by linarith))
  linarith only [he,hmon,hup]

theorem periodic_box {I q t x y b e s : ℝ}
    (hi : I ≤ 1/31) (hq : 0 ≤ q) (ht : 0 ≤ t) (hx : 0 ≤ x) (hy : 0 ≤ y)
    (hwt : t^2 ≤ q) (hmax : x ≤ q*t) (hxy : x^2 ≤ q*y)
    (hyq : y ≤ q^2) (hs : 0 ≤ s)
    (hscale : s^2*(1+q) = t^2)
    (htrace : s ≤ e + Real.sqrt 2 * b)
    (hinfo : q/(1+q) + e^2 + b^2 ≤ I) :
    (1+x)^4 ≤ 1.014 * (1+y)^3 := by
  apply bound_scalar hq ht hx hy hwt hmax hxy hyq
  have hschwarz : s^2 ≤ 3*(e^2+b^2) := by
    have hr := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
    linarith only [pow_le_pow_left₀ hs htrace 2,
      sq_nonneg (Real.sqrt 2*e-b), congrArg (fun z : ℝ => z*e^2) hr,
      congrArg (fun z : ℝ => z*b^2) hr]
  have hpop : 0 < 1+q := by linarith
  have hu : q/(1+q) ≤ 1/31 - s^2/3 := by linarith
  linarith only [(div_le_iff₀ hpop).mp hu,hscale]

#print axioms periodic_box
end TwoSections31
