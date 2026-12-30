import Descente
noncomputable section
namespace Descent
open Set Filter Topology
set_option autoImplicit false

/- n denotes half the long side N. No assumption relates different n. -/
variable (F : ℕ → ℝ → ℝ)

/-- The entry estimate, with the size and bare coupling cofinal together. -/
def Entry (C : ℝ) : Prop :=
  ∀ (n₀ : ℕ) (B : ℝ), ∃ (n : ℕ) (b : ℝ),
    n₀ ≤ n ∧ 0 < n ∧ 4 ∣ n ∧ B ≤ b ∧ F n b ≤ C

/-- The derivative is tested only on boxes failing or just meeting
the threshold, up to the entry level. Choose weight 1 or β. -/
def Slope (w : ℝ → ℝ) (base lo C : ℝ) : Prop :=
  ∃ (n₀ : ℕ) (φ : ℝ → ℝ), ContinuousOn φ (Icc lo C) ∧
    (∀ g ∈ Icc lo C, 0 < φ g) ∧
    ∀ n : ℕ, n₀ ≤ n → 0 < n → 4 ∣ n →
      ∀ b : ℝ, base ≤ b → F n b ∈ Icc lo C →
      ∃ d : ℝ, HasDerivAt (F n) d b ∧ φ (F n b) ≤ w b * d

/-- The slope in the bare coupling gives a fixed additive cost. -/
theorem descent_cost {base lo C : ℝ} (hb : lo ≤ C)
    (hc : ∀ n, Continuous (F n)) (hs : Slope F (fun _ => 1) base lo C) :
    ∃ (n₀ : ℕ) (D : ℝ), 0 < D ∧
    ∀ n : ℕ, n₀ ≤ n → 0 < n → 4 ∣ n →
      ∀ a b : ℝ, base ≤ a → a + D ≤ b → F n b ≤ C → F n a ≤ lo := by
  obtain ⟨n₀,φ,hφ,hp,hs⟩ := hs
  obtain ⟨m,hm,hmin⟩ := lowerOnCompact hb hφ hp
  have hn : 0 ≤ (C - lo) / m := div_nonneg (sub_nonneg.mpr hb) hm.le
  refine ⟨n₀, (C - lo) / m + 1, by linarith, ?_⟩
  intro n hn₀ hn' h4 a b ha hab hentry
  have htime := (div_lt_iff₀ hm).mp (show (C-lo)/m < b-a by linarith)
  apply descend (m:=m) (by linarith : a < b) hb (hc n) hentry _ (by rwa [mul_comm])
  intro x hx hband
  obtain ⟨d,hd,hd'⟩ := hs n hn₀ hn' h4 x (ha.trans hx.1.le) hband
  exact ⟨d, hd, (hmin _ hband).trans (by simpa using hd')⟩

/-- The logarithmic slope gives a fixed multiplicative cost, possibly
arbitrarily large. This need not be enough for continuum reconstruction. -/
theorem log_cost {base lo C : ℝ} (hb : lo ≤ C)
    (hc : ∀ n, Continuous (F n)) (hs : Slope F id base lo C) :
    ∃ (n₀ : ℕ) (K : ℝ), 1 < K ∧
    ∀ n : ℕ, n₀ ≤ n → 0 < n → 4 ∣ n →
      ∀ a b : ℝ, 0 < a → base ≤ a → a * K ≤ b → F n b ≤ C → F n a ≤ lo := by
  obtain ⟨n₀,φ,hφ,hp,hs⟩ := hs
  obtain ⟨m,hm,hmin⟩ := lowerOnCompact hb hφ hp
  let D := (C - lo) / m + 1
  have hD : 0 < D := by
    have := div_nonneg (sub_nonneg.mpr hb) hm.le
    dsimp [D]; linarith
  refine ⟨n₀,Real.exp D, Real.one_lt_exp_iff.mpr hD, ?_⟩
  intro n hn₀ hn' h4 a b ha₀ ha hab hentry
  have hb₀ : 0 < b := (mul_pos ha₀ (Real.exp_pos D)).trans_le hab
  have htime : Real.log a + D ≤ Real.log b := by
    rw [← Real.exp_le_exp, Real.exp_add, Real.exp_log ha₀, Real.exp_log hb₀]
    exact hab
  have hr : C-lo < m * (Real.log b - Real.log a) := by
    rw [mul_comm, ← div_lt_iff₀ hm]
    dsimp [D] at htime
    linarith
  have hbound : (F n ∘ Real.exp) (Real.log a) ≤ lo := by
    apply descend (by linarith : Real.log a < Real.log b) hb
      ((hc n).comp Real.continuous_exp) (by simpa [Real.exp_log hb₀] using hentry) _ hr
    intro x hx hband
    have hax : a ≤ Real.exp x := by
      simpa only [Real.exp_log ha₀] using Real.exp_le_exp.mpr hx.1.le
    obtain ⟨d,hd,hd'⟩ := hs n hn₀ hn' h4 (Real.exp x) (ha.trans hax) hband
    exact ⟨d * Real.exp x,hd.comp x (Real.hasDerivAt_exp x),
      (hmin _ hband).trans (by rw [mul_comm]; exact hd')⟩
  simpa only [Function.comp_apply, Real.exp_log ha₀] using hbound

theorem at_fixed {base lo C : ℝ} (hb : lo ≤ C) (hc : ∀ n, Continuous (F n))
    (hr : Entry F C) (hs : Slope F id base lo C)
    {a : ℝ} (ha₀ : 0 < a) (ha : base ≤ a) (N : ℕ) :
    ∃ n : ℕ, N ≤ n ∧ 0 < n ∧ 4 ∣ n ∧ F n a ≤ lo := by
  obtain ⟨n₀,K,_,H⟩ := log_cost F hb hc hs
  obtain ⟨n,b,hN,hn,h4,hb',he⟩ := hr (max N n₀) (a*K)
  exact ⟨n, (le_max_left _ _).trans hN,hn,h4,
    H n ((le_max_right _ _).trans hN) hn h4 a b ha₀ ha hb' he⟩

theorem at_fixed_uniform {base lo C : ℝ} (hb : lo ≤ C) (hc : ∀ n, Continuous (F n))
    (hr : Entry F C) (hs : Slope F (fun _ => 1) base lo C)
    {a : ℝ} (ha : base ≤ a) (N : ℕ) :
    ∃ n : ℕ, N ≤ n ∧ 0 < n ∧ 4 ∣ n ∧ F n a ≤ lo := by
  obtain ⟨n₀,D,_,H⟩ := descent_cost F hb hc hs
  obtain ⟨n,b,hN,hn,h4,hb',he⟩ := hr (max N n₀) (a+D)
  exact ⟨n,(le_max_left _ _).trans hN,hn,h4,
    H n ((le_max_right _ _).trans hN) hn h4 a b ha hb' he⟩

#print axioms at_fixed
#print axioms at_fixed_uniform
end Descent
