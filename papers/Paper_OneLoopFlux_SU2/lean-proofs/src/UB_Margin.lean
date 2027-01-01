import UB_StrictCut
import UB_Finite

/-!
Quantitative cut in the integrated one-loop coefficient. The transverse
trace is bounded below mode by mode. This is a conservative estimate,
not a lower bound uniform in the size of the two longitudinal sides.
-/

noncomputable section
open MeasureTheory Set
namespace OneLoop
namespace Integrated

def cardSections (periods : List ℕ) : ℝ := periods.prod

theorem circle_lower (r : ℕ) {t : ℝ} (ht : 0 ≤ t) :
    (r : ℝ) * Real.exp (-4*t) ≤ circle r t := by
  have he : (r:ℝ) * Real.exp (-4*t) =
      ∑ _j : Fin r, Real.exp (-4*t) := by simp
  rw [he]
  refine Finset.sum_le_sum fun i _ => Real.exp_le_exp.mpr ?_
  have h := Real.sin_sq_le_one (Real.pi * (i.val:ℝ) / (r:ℝ))
  nlinarith [mul_le_mul_of_nonneg_left h ht]

theorem torus_lower_all (periods : List ℕ) {t : ℝ} (ht : 0 ≤ t) :
    cardSections periods * Real.exp (-4*(periods.length:ℝ)*t) ≤ torus periods t := by
  induction periods with
  | nil => simp [torus, cardSections]
  | cons r rs ih =>
    have hv : 0 ≤ cardSections rs := Nat.cast_nonneg _
    have hs := circle_lower r ht
    have hu := mul_le_mul hs ih (by positivity) (le_trans (by positivity) hs)
    rw [show cardSections (r :: rs) = (r:ℝ) * cardSections rs by
      simp [cardSections], List.length_cons, Nat.cast_add, Nat.cast_one,
      show -4 * ((rs.length:ℝ) + 1) * t = -4*t + -4*(rs.length:ℝ)*t by ring,
      Real.exp_add]
    change _ ≤ circle r t * torus rs t
    linarith only [hu]

theorem margin_integrand {periods : List ℕ} (h : periods.length ≤ 2)
    {dim a b c : ℕ} (h₄ : dim ≤ 4) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c)
    {t : ℝ} (ht : 0 < t) :
    (cardSections periods / 2) * Real.exp (-10*t) ≤
      torus periods t * Q dim a (b+c) t -
        (torus periods t * Q dim a b t + torus periods t * Q dim a c t) := by
  have hv : 0 ≤ cardSections periods := Nat.cast_nonneg _
  have hp : cardSections periods * Real.exp (-8*t) ≤ torus periods t := by
    refine le_trans (mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr ?_) hv)
      (torus_lower_all periods ht.le)
    have h' : (periods.length:ℝ) ≤ 2 := by exact_mod_cast h
    nlinarith [mul_le_mul_of_nonneg_right h' ht.le]
  have hu := mul_le_mul hp (cut_margin cut_lower_bounds dim a b c h₄ ha hb hc ht)
    (by positivity) (le_trans (by positivity) hp)
  rw [show -10*t = -8*t + -2*t by ring, Real.exp_add]
  simp only [cutDiff] at hu
  linarith only [hu]

theorem weighted_margin {periods : List ℕ} (h : periods.length ≤ 2)
    {dim a b c : ℕ} (h₄ : dim ≤ 4) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c)
    (i₀ : FiniteIntegral (torus periods) dim a (b+c))
    (i₁ : FiniteIntegral (torus periods) dim a b)
    (i₂ : FiniteIntegral (torus periods) dim a c) :
    cardSections periods / 20 ≤ weighted (torus periods) dim a (b+c) -
      (weighted (torus periods) dim a b + weighted (torus periods) dim a c) := by
  unfold FiniteIntegral at i₀ i₁ i₂
  have hsum : IntegrableOn (fun t => torus periods t * Q dim a b t +
      torus periods t * Q dim a c t) (Ioi 0) volume := i₁.add i₂
  have h₁ : IntegrableOn (fun t => cardSections periods / 2 * Real.exp (-10*t))
      (Ioi (0 : ℝ)) volume :=
    (integrableOn_exp_mul_Ioi (show (-10:ℝ) < 0 by norm_num) 0).const_mul _
  have he := integral_mono_ae h₁ (i₀.sub hsum) (by
    filter_upwards [ae_restrict_mem (μ := volume) measurableSet_Ioi] with t ht
    exact margin_integrand h h₄ ha hb hc (show 0 < t from ht))
  simp only [Pi.sub_apply] at he
  rw [integral_sub i₀ hsum, integral_add i₁ i₂, integral_const_mul,
      integral_exp_mul_Ioi (show (-10:ℝ) < 0 by norm_num)] at he
  simp only [mul_zero, Real.exp_zero] at he
  unfold weighted
  linarith only [he]

theorem doubling_margin {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r)
    (h : periods.length ≤ 2) {dim a b : ℕ} (h₄ : dim ≤ 4) (ha : 1 ≤ a) (hb : 1 ≤ b)
    (i₀ : FiniteIntegral (torus periods) dim a (2*b))
    (i₁ : FiniteIntegral (torus periods) dim a b) :
    1 / (20 * (a:ℝ) * b) ≤
      normalized (torus periods) (cardSections periods) dim a (2*b) -
      normalized (torus periods) (cardSections periods) dim a b := by
  rw [two_mul] at i₀ ⊢
  have hi := weighted_margin h h₄ ha hb hb i₀ i₁ i₁
  have ha' : 0 < (a:ℝ) := by exact_mod_cast ha
  have hb' : 0 < (b:ℝ) := by exact_mod_cast hb
  have hm : 0 < cardSections periods := by
    unfold cardSections
    exact_mod_cast List.prod_pos hp
  unfold normalized C
  rw [Nat.cast_add, ← two_mul]
  field_simp
  nlinarith only [hi]

theorem torus_doubling_margin {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r)
    {a b : ℕ} (hd : periods.length ≤ 2) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    1 / (20 * (a:ℝ) * b) ≤
      normalized (torus periods) periods.prod (periods.length+2) a (2*b) -
      normalized (torus periods) periods.prod (periods.length+2) a b :=
  doubling_margin hp hd (by omega) ha hb
    (torus_finite hp hd ha (by omega)) (torus_finite hp hd ha hb)

#print axioms doubling_margin
#print axioms torus_doubling_margin
end Integrated
end OneLoop
