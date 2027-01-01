import UB_FirstSign

/-!
Comparison of the integrated coefficients. Integrability is explicit.
Without it, the Bochner integral in Lean could default to zero.
-/

noncomputable section

open MeasureTheory Set Filter
open scoped Topology

namespace OneLoop
namespace Integrated

/-- Finite Fourier sum for the heat trace of a circle of period r. -/
def circle (r : ℕ) (t : ℝ) : ℝ :=
  ∑ j : Fin r, Real.exp (-4 * t * Real.sin (Real.pi * (j.val : ℝ) / (r : ℝ)) ^ 2)

/-- The empty list gives the point, and periods of length one are allowed. -/
def torus (periods : List ℕ) (t : ℝ) : ℝ :=
  (periods.map (fun r => circle r t)).prod

theorem circle_pos {r : ℕ} (hr : 0 < r) (t : ℝ) : 0 < circle r t := by
  let i : Fin r := ⟨0, hr⟩
  unfold circle
  have h := Finset.single_le_sum
    (f := fun j : Fin r => Real.exp (-4 * t * Real.sin (Real.pi * (j.val : ℝ) / (r : ℝ)) ^ 2))
    (fun j _ => (Real.exp_pos _).le) (Finset.mem_univ i)
  exact (Real.exp_pos _).trans_le h

theorem torus_pos {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r) (t : ℝ) :
    0 < torus periods t := by
  induction periods with
  | nil => simp [torus]
  | cons r rs ih =>
    have hr : 0 < r := hp r (by simp)
    have hs : ∀ s ∈ rs, 0 < s := fun s h => hp s (by simp [h])
    simpa only [torus, List.map_cons, List.prod_cons] using mul_pos (circle_pos hr t) (ih hs)

def FiniteIntegral (p : ℝ → ℝ) (dim a b : ℕ) : Prop :=
  IntegrableOn (fun t => p t * Q dim a b t) (Ioi 0) volume

def weighted (p : ℝ → ℝ) (dim a b : ℕ) : ℝ :=
  ∫ t in Ioi (0 : ℝ), p t * Q dim a b t

def C (p : ℝ → ℝ) (dim a b : ℕ) : ℝ :=
  2 / ((a : ℝ) * (b : ℝ)) ^ 2 * weighted p dim a b

def normalized (p : ℝ → ℝ) (vol : ℝ) (dim a b : ℕ) : ℝ :=
  ((a : ℝ) * (b : ℝ) / vol) * C p dim a b

private theorem positive_halfline {F : ℝ → ℝ}
    (hi : IntegrableOn F (Ioi 0) volume) (h : ∀ x : ℝ, 0 < x → 0 < F x) :
    0 < ∫ x in Ioi (0 : ℝ), F x := by
  have hn : ∀ᵐ x ∂volume.restrict (Ioi (0 : ℝ)), 0 ≤ F x :=
    (ae_restrict_mem measurableSet_Ioi).mono (fun x hx => (h x hx).le)
  refine (integral_pos_iff_support_of_nonneg_ae hn hi).2 ?_
  have hsub : Ioo (0 : ℝ) 1 ⊆ Function.support F := fun x hx => (h x hx.1).ne'
  refine lt_of_lt_of_le ?_ (measure_mono hsub)
  rw [Measure.restrict_apply measurableSet_Ioo,
    inter_eq_left.mpr (show Ioo (0 : ℝ) 1 ⊆ Ioi 0 from fun x hx => hx.1),
    Real.volume_Ioo]
  norm_num

theorem coefficient_pos {p : ℝ → ℝ} (hp : ∀ t : ℝ, 0 < t → 0 < p t)
    {dim a b : ℕ} (h₂ : 2 ≤ dim) (h₄ : dim ≤ 4) (ha : 1 ≤ a) (hb : 1 ≤ b)
    (hab : 1 < a * b) (hi : FiniteIntegral p dim a b) : 0 < C p dim a b := by
  have hw : 0 < weighted p dim a b := by
    refine positive_halfline hi (fun t ht => mul_pos (hp t ht) ?_)
    have hq := positive_integrand dim a b h₂ h₄ ha hb hab t ht
    exact hq.1.trans_le hq.2
  have ha' : 0 < (a : ℝ) := by exact_mod_cast (show 0 < a by omega)
  have hb' : 0 < (b : ℝ) := by exact_mod_cast (show 0 < b by omega)
  unfold C
  exact mul_pos (by positivity) hw

theorem torus_coefficient_pos {periods : List ℕ} (hp : ∀ r ∈ periods, 0 < r)
    {a b : ℕ} (hd : periods.length ≤ 2) (ha : 1 ≤ a) (hb : 1 ≤ b) (hab : 1 < a * b)
    (hi : FiniteIntegral (torus periods) (periods.length + 2) a b) :
    0 < C (torus periods) (periods.length + 2) a b :=
  coefficient_pos (fun t _ => torus_pos hp t) (by omega) (by omega) ha hb hab hi

theorem scaled_C (p : ℝ → ℝ) (dim : ℕ) {a b : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) :
    (b : ℝ)^2 * C p dim a b = 2 / (a : ℝ)^2 * weighted p dim a b := by
  have ha' : 0 < (a : ℝ) := by exact_mod_cast (show 0 < a by omega)
  have hb' : 0 < (b : ℝ) := by exact_mod_cast (show 0 < b by omega)
  unfold C
  field_simp

/-- One cut only. The same transverse trace must appear in all three
terms. All integrations are over the open half-line. -/
theorem cut_of_pointwise {p : ℝ → ℝ} (hp : ∀ t : ℝ, 0 < t → 0 < p t)
    {dim a b₁ b₂ : ℕ} (ha : 1 ≤ a) (h₁ : 1 ≤ b₁) (h₂ : 1 ≤ b₂)
    (i₀ : FiniteIntegral p dim a (b₁ + b₂)) (i₁ : FiniteIntegral p dim a b₁)
    (i₂ : FiniteIntegral p dim a b₂)
    (hcut : ∀ t : ℝ, 0 < t → Q dim a b₁ t + Q dim a b₂ t < Q dim a (b₁ + b₂) t) :
    (b₁ : ℝ)^2 * C p dim a b₁ + (b₂ : ℝ)^2 * C p dim a b₂ <
      ((b₁ + b₂ : ℕ) : ℝ)^2 * C p dim a (b₁ + b₂) := by
  unfold FiniteIntegral at i₀ i₁ i₂
  have hi := positive_halfline (i₀.sub (i₁.add i₂)) (by
    intro t ht
    simp only [Pi.sub_apply, Pi.add_apply]
    rw [sub_pos, ← mul_add]
    exact mul_lt_mul_of_pos_left (hcut t ht) (hp t ht))
  have hsum : IntegrableOn (fun t => p t * Q dim a b₁ t + p t * Q dim a b₂ t)
      (Ioi 0) volume := i₁.add i₂
  simp only [Pi.sub_apply, Pi.add_apply] at hi
  rw [integral_sub i₀ hsum, integral_add i₁ i₂, sub_pos] at hi
  rw [scaled_C p dim ha h₁, scaled_C p dim ha h₂, scaled_C p dim ha (show 1 ≤ b₁ + b₂ by omega),
    ← mul_add]
  have ha' : 0 < (a : ℝ) := by exact_mod_cast (show 0 < a by omega)
  exact mul_lt_mul_of_pos_left hi (by positivity)

theorem cut (hs : QSuperadditive) {p : ℝ → ℝ} (hp : ∀ t : ℝ, 0 < t → 0 < p t)
    {dim a b₁ b₂ : ℕ} (hd : 2 ≤ dim) (hd' : dim ≤ 4)
    (ha : 1 ≤ a) (h₁ : 1 ≤ b₁) (h₂ : 1 ≤ b₂)
    (i₀ : FiniteIntegral p dim a (b₁ + b₂)) (i₁ : FiniteIntegral p dim a b₁)
    (i₂ : FiniteIntegral p dim a b₂) :
    (b₁ : ℝ)^2 * C p dim a b₁ + (b₂ : ℝ)^2 * C p dim a b₂ <
      ((b₁ + b₂ : ℕ) : ℝ)^2 * C p dim a (b₁ + b₂) :=
  cut_of_pointwise hp ha h₁ h₂ i₀ i₁ i₂ (hs dim a b₁ b₂ hd hd' ha h₁ h₂)

theorem doubling (hs : QSuperadditive) {p : ℝ → ℝ} (hp : ∀ t : ℝ, 0 < t → 0 < p t)
    {dim a b : ℕ} (hd : 2 ≤ dim) (hd' : dim ≤ 4) (ha : 1 ≤ a) (hb : 1 ≤ b)
    {vol : ℝ} (hv : 0 < vol)
    (i₀ : FiniteIntegral p dim a (2 * b)) (i₁ : FiniteIntegral p dim a b) :
    normalized p vol dim a b < normalized p vol dim a (2 * b) := by
  rw [two_mul] at i₀ ⊢
  have h := cut hs hp hd hd' ha hb hb i₀ i₁ i₁
  rw [Nat.cast_add] at h
  have hb' : 0 < (b : ℝ) := by exact_mod_cast (show 0 < b by omega)
  have ha' : 0 < (a : ℝ) := by exact_mod_cast (show 0 < a by omega)
  have he : C p dim a b < 2 * C p dim a (b + b) := by
    apply lt_of_mul_lt_mul_left _ (show 0 ≤ 2 * (b : ℝ)^2 by positivity)
    linarith
  unfold normalized
  rw [Nat.cast_add]
  convert! mul_lt_mul_of_pos_left he (show 0 < (a : ℝ) * b / vol by positivity) using 1 <;> ring

/-- At fixed geometry the little-o(1) remainder suffices to invert the
response. Positivity of K at large β follows from the same limit. -/
theorem inverse_limit {K : ℝ → ℝ} {r c : ℝ} (hr : 0 < r)
    (hk : Tendsto (fun β : ℝ => K β - β / r) atTop (𝓝 (-c))) :
    Tendsto (fun β : ℝ => β^2 * (1 / K β - r / β)) atTop (𝓝 (r^2 * c)) := by
  have hs : Tendsto (fun β : ℝ => K β / β) atTop (𝓝 (1 / r)) := by
    have hz : Tendsto (fun β : ℝ => (K β - β / r) / β) atTop (𝓝 0) :=
      hk.div_atTop tendsto_id
    have hl := hz.add (tendsto_const_nhds (x := 1 / r))
    rw [zero_add] at hl
    refine hl.congr' ?_
    filter_upwards [eventually_gt_atTop (0 : ℝ)] with β hβ
    change (K β - β / r) / β + 1 / r = K β / β
    field_simp <;> ring
  have hlim := (hk.const_mul (-r)).div hs (show (1 : ℝ) / r ≠ 0 by positivity)
  rw [show -r * -c / (1 / r) = r^2 * c by field_simp <;> ring] at hlim
  refine hlim.congr' ?_
  filter_upwards [eventually_gt_atTop (0 : ℝ),
    hs.eventually (Ioi_mem_nhds (by positivity : 0 < (1 : ℝ) / r))] with β hβ hpos
  have hK : 0 < K β := by
    have he := (lt_div_iff₀ hβ).mp (show 0 < K β / β from hpos)
    simpa using he
  change -r * (K β - β / r) / (K β / β) = β^2 * (1 / K β - r / β)
  field_simp <;> ring

/-- K b β is a response with the longitudinal size a held fixed.
Here the classical term β / ((a/vol)b) equals β vol/(ab). -/
def Expansion (K : ℕ → ℝ → ℝ) (p : ℝ → ℝ) (vol : ℝ) (dim a b : ℕ) : Prop :=
  Tendsto (fun β : ℝ => K b β - β / (((a : ℝ) / vol) * b)) atTop
    (𝓝 (-C p dim a b))

theorem series_of_coefficients {K : ℕ → ℝ → ℝ} {p : ℝ → ℝ} {vol : ℝ}
    {dim a b₁ b₂ : ℕ} (hv : 0 < vol) (ha : 1 ≤ a) (h₁ : 1 ≤ b₁) (h₂ : 1 ≤ b₂)
    (e₀ : Expansion K p vol dim a (b₁ + b₂))
    (e₁ : Expansion K p vol dim a b₁) (e₂ : Expansion K p vol dim a b₂)
    (hcut : (b₁ : ℝ)^2 * C p dim a b₁ + (b₂ : ℝ)^2 * C p dim a b₂ <
      ((b₁ + b₂ : ℕ) : ℝ)^2 * C p dim a (b₁ + b₂)) :
    ∀ᶠ β : ℝ in atTop, 1 / K b₁ β + 1 / K b₂ β < 1 / K (b₁ + b₂) β := by
  have ha' : 0 < (a : ℝ) := by exact_mod_cast (show 0 < a by omega)
  have h₁' : 0 < (b₁ : ℝ) := by exact_mod_cast (show 0 < b₁ by omega)
  have h₂' : 0 < (b₂ : ℝ) := by exact_mod_cast (show 0 < b₂ by omega)
  unfold Expansion at e₀ e₁ e₂
  have t₀ := inverse_limit (by positivity) e₀
  have t₁ := inverse_limit (by positivity) e₁
  have t₂ := inverse_limit (by positivity) e₂
  have hs := (t₁.add t₂).eventually_lt t₀ (by
    simp only [mul_pow, mul_assoc]
    rw [← mul_add]
    exact mul_lt_mul_of_pos_left hcut (by positivity))
  filter_upwards [eventually_gt_atTop (0 : ℝ), hs] with β hβ h
  rw [Nat.cast_add] at h
  apply lt_of_mul_lt_mul_left _ (sq_nonneg β)
  simp only [Pi.add_apply, div_eq_mul_inv, one_mul] at h ⊢
  linarith only [h]

theorem series (hs : QSuperadditive) {p : ℝ → ℝ} (hp : ∀ t : ℝ, 0 < t → 0 < p t)
    {K : ℕ → ℝ → ℝ} {vol : ℝ} (hv : 0 < vol)
    {dim a b₁ b₂ : ℕ} (hd : 2 ≤ dim) (hd' : dim ≤ 4)
    (ha : 1 ≤ a) (h₁ : 1 ≤ b₁) (h₂ : 1 ≤ b₂)
    (i₀ : FiniteIntegral p dim a (b₁ + b₂)) (i₁ : FiniteIntegral p dim a b₁)
    (i₂ : FiniteIntegral p dim a b₂)
    (e₀ : Expansion K p vol dim a (b₁ + b₂))
    (e₁ : Expansion K p vol dim a b₁) (e₂ : Expansion K p vol dim a b₂) :
    ∀ᶠ β : ℝ in atTop, 1 / K b₁ β + 1 / K b₂ β < 1 / K (b₁ + b₂) β :=
  series_of_coefficients hv ha h₁ h₂ e₀ e₁ e₂ (cut hs hp hd hd' ha h₁ h₂ i₀ i₁ i₂)

#print axioms series
#print axioms torus_coefficient_pos
#print axioms cut
#print axioms doubling

end Integrated
end OneLoop
