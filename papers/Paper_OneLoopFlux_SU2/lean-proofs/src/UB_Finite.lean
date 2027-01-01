import UB_StrictCut
import UB_Upper
import UB_Decay
import UB_Continuity

/-!
Absolute integrability for a fixed rectangle and bounded continuous
transverse weight. The Fourier trace on a product of circles is such
a weight. The final inverse-response statement still explicitly assumes
three fixed-geometry expansions.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace OneLoop
namespace Upper

theorem delta_at_rate (n : ℕ) {r : ℝ} (hr : r ≤ rate (n-1)) {t : ℝ} (ht : 0 ≤ t) :
    delta n t ≤ ((n-1 : ℕ) : ℝ)^2 * Real.exp (-r*t) := by
  refine (delta_decay n ht).trans (mul_le_mul_of_nonneg_left ?_ (sq_nonneg _))
  exact Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_right (neg_le_neg hr) ht)

theorem Q_decay {dim a b : ℕ} (h₂ : 2 ≤ dim) (h₄ : dim ≤ 4) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    ∃ r M : ℝ, 0 < r ∧ ∀ t : ℝ, 0 < t → |Q dim a b t| ≤ M * Real.exp (-r*t) := by
  let r := min (rate (a-1)) (rate (b-1))
  let A := ((a-1 : ℕ) : ℝ)^2
  let B := ((b-1 : ℕ) : ℝ)^2
  let P := 32*A*B
  let M := 2*((1+A)*B + A*(1+B))
  have hr : 0 < r := lt_min (rate_pos _) (rate_pos _)
  have ha' (s : ℝ) (hs : 0 ≤ s) : delta a s ≤ A * Real.exp (-r*s) :=
    delta_at_rate a (min_le_left _ _) hs
  have hb' (s : ℝ) (hs : 0 ≤ s) : delta b s ≤ B * Real.exp (-r*s) :=
    delta_at_rate b (min_le_right _ _) hs
  have hA : 0 ≤ A := sq_nonneg _
  have hB : 0 ≤ B := sq_nonneg _
  have hP : 0 ≤ P := by unfold P; positivity
  have hM : 0 ≤ M := by unfold M; positivity
  refine ⟨r/2, P * (2/r) + M, by positivity, ?_⟩
  intro t ht
  obtain ⟨hq,hq'⟩ := Q_range h₂ h₄ ha hb ht
  rw [abs_of_nonneg hq]
  refine hq'.trans (le_trans ?_ (absorb hP hM hr ht.le))
  unfold P M
  linarith only [qS_le ha hb ha' hb' ht, qT_le ha hb hr hA hB ht.le (ha' t ht.le) (hb' t ht.le)]

end Upper

namespace Integrated

theorem finite_of_bounded {p : ℝ → ℝ} (hc : Continuous p)
    {V : ℝ} (hp : ∀ t : ℝ, 0 < t → |p t| ≤ V)
    {dim a b : ℕ} (h₂ : 2 ≤ dim) (h₄ : dim ≤ 4) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    FiniteIntegral p dim a b := by
  obtain ⟨r,M,hr,hm⟩ := Upper.Q_decay h₂ h₄ ha hb
  have hi : IntegrableOn (fun t : ℝ => V*M * Real.exp (-r*t)) (Ioi 0) :=
    (integrableOn_exp_mul_Ioi (neg_lt_zero.mpr hr) 0).const_mul (V*M)
  have hf : Continuous (fun t => p t * Q dim a b t) := hc.mul (Q_continuous dim a b)
  refine hi.mono' hf.aestronglyMeasurable ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
  rw [Real.norm_eq_abs, abs_mul, mul_assoc]
  exact mul_le_mul (hp t ht) (hm t ht) (abs_nonneg _) ((abs_nonneg _).trans (hp t ht))

theorem torus_continuous (periods : List ℕ) : Continuous (torus periods) := by
  have hc (r : ℕ) : Continuous (circle r) := by
    unfold circle
    refine continuous_finsetSum _ (fun j _ => ?_)
    fun_prop
  induction periods with
  | nil => exact (continuous_const (y := (1:ℝ)))
  | cons r rs ih =>
    change Continuous (fun t => circle r t * torus rs t)
    exact (hc r).mul ih

theorem torus_le {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r) {t : ℝ} (ht : 0 ≤ t) :
    torus periods t ≤ (periods.prod : ℝ) := by
  have hc (r : ℕ) : circle r t ≤ (r : ℝ) := by
    have h : circle r t ≤ ∑ _j : Fin r, (1:ℝ) := by
      unfold circle
      refine Finset.sum_le_sum (fun j _ => Real.exp_le_one_iff.mpr ?_)
      exact mul_nonpos_of_nonpos_of_nonneg
        (mul_nonpos_of_nonpos_of_nonneg (by norm_num) ht) (sq_nonneg _)
    simpa using h
  induction periods with
  | nil => simp [torus]
  | cons r rs ih =>
    have hs : ∀ s ∈ rs, 0 < s := fun s h => hp s (by simp [h])
    simpa only [torus, List.map_cons, List.prod_cons, Nat.cast_mul] using
      mul_le_mul (hc r) (ih hs) (torus_pos hs t).le (Nat.cast_nonneg r)

theorem torus_finite {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r)
    {a b : ℕ} (hd : periods.length ≤ 2) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    FiniteIntegral (torus periods) (periods.length + 2) a b := by
  refine finite_of_bounded (torus_continuous periods) (V := (periods.prod : ℝ))
    ?_ (by omega) (by omega) ha hb
  intro t ht
  rw [abs_of_pos (torus_pos hp t)]
  exact torus_le hp ht.le


theorem torus_sign {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r)
    {a b : ℕ} (hd : periods.length ≤ 2) (ha : 1 ≤ a) (hb : 1 ≤ b) (hab : 1 < a * b) :
    0 < C (torus periods) (periods.length + 2) a b :=
  torus_coefficient_pos hp hd ha hb hab (torus_finite hp hd ha hb)

theorem torus_cut {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r)
    {a b₁ b₂ : ℕ} (hd : periods.length ≤ 2) (ha : 1 ≤ a) (h₁ : 1 ≤ b₁) (h₂ : 1 ≤ b₂) :
    (b₁ : ℝ)^2 * C (torus periods) (periods.length+2) a b₁ +
      (b₂ : ℝ)^2 * C (torus periods) (periods.length+2) a b₂ <
      ((b₁+b₂ : ℕ) : ℝ)^2 * C (torus periods) (periods.length+2) a (b₁+b₂) :=
  cut strict_cut (fun t _ => torus_pos hp t) (by omega) (by omega) ha h₁ h₂
    (torus_finite hp hd ha (by omega)) (torus_finite hp hd ha h₁) (torus_finite hp hd ha h₂)

theorem torus_volume_pos {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r) :
    0 < (periods.prod : ℝ) :=
  (torus_pos hp 0).trans_le (torus_le hp le_rfl)

theorem torus_doubling {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r)
    {a b : ℕ} (hd : periods.length ≤ 2) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    normalized (torus periods) periods.prod (periods.length+2) a b <
      normalized (torus periods) periods.prod (periods.length+2) a (2*b) :=
  doubling strict_cut (fun t _ => torus_pos hp t) (by omega) (by omega)
    ha hb (torus_volume_pos hp) (torus_finite hp hd ha (by omega)) (torus_finite hp hd ha hb)

theorem torus_series {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r)
    {K : ℕ → ℝ → ℝ} {a b₁ b₂ : ℕ}
    (hd : periods.length ≤ 2) (ha : 1 ≤ a) (h₁ : 1 ≤ b₁) (h₂ : 1 ≤ b₂)
    (e₀ : Expansion K (torus periods) periods.prod (periods.length+2) a (b₁+b₂))
    (e₁ : Expansion K (torus periods) periods.prod (periods.length+2) a b₁)
    (e₂ : Expansion K (torus periods) periods.prod (periods.length+2) a b₂) :
    ∀ᶠ β : ℝ in atTop, 1 / K b₁ β + 1 / K b₂ β < 1 / K (b₁ + b₂) β :=
  series_of_coefficients (torus_volume_pos hp) ha h₁ h₂ e₀ e₁ e₂ (torus_cut hp hd ha h₁ h₂)

#print axioms torus_finite
#print axioms torus_sign
#print axioms torus_cut
#print axioms torus_doubling
#print axioms torus_series

end Integrated
end OneLoop

