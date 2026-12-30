import ZG_Factor

/-! The finite product `P` and the holomorphic function equal to `P · F'/F`. -/
namespace YM.Zeros
open Complex Metric Set
set_option autoImplicit false

noncomputable def Pz (S : Finset ℂ) (D : ℝ) (z : ℂ) : ℂ := ∏ a ∈ S, (z - a) / (D : ℂ)

lemma differentiable_Pz (S : Finset ℂ) (D : ℝ) : Differentiable ℂ (Pz S D) :=
  Differentiable.fun_finset_prod fun a _ => (differentiable_id.sub_const a).div_const _

lemma norm_factor_le {D : ℝ} (hD : 0 < D) {z a : ℂ} (h : ‖z - a‖ ≤ D) : ‖(z - a) / (D : ℂ)‖ ≤ 1 := by
  rw [norm_div, Complex.norm_real, Real.norm_of_nonneg hD.le, div_le_one hD]
  exact h

lemma norm_Pz_le {S : Finset ℂ} {D : ℝ} (hD : 0 < D) {z : ℂ} (h : ∀ a ∈ S, ‖z - a‖ ≤ D) :
    ‖Pz S D z‖ ≤ 1 := by
  unfold Pz
  rw [norm_prod]
  exact Finset.prod_le_one (fun _ _ => norm_nonneg _) fun a ha => norm_factor_le hD (h a ha)

lemma le_norm_Pz {S : Finset ℂ} {D τ : ℝ} (hD : 0 < D) (hτ : 0 ≤ τ) {x : ℝ}
    (h : ∀ a ∈ S, τ ≤ |x - a.re|) : (τ / D) ^ S.card ≤ ‖Pz S D (x : ℂ)‖ := by
  unfold Pz
  rw [norm_prod, ← Finset.prod_const]
  refine Finset.prod_le_prod (fun _ _ => by positivity) fun a ha => ?_
  rw [norm_div, Complex.norm_real, Real.norm_of_nonneg hD.le]
  refine div_le_div_of_nonneg_right ((h a ha).trans ?_) hD.le
  simpa using Complex.abs_re_le_norm ((x : ℂ) - a)

/-- One function: a holomorphic bounded extension of `P · F'/F` on a disc. -/
lemma exists_PlogDeriv {F : ℂ → ℂ} {y : ℂ} {R A D : ℝ} {S : Finset ℂ} (hR : 0 < R) (hR1 : R ≤ 1)
    (hA : 0 < A) (hD : 1 ≤ D) (hd : Differentiable ℂ F)
    (hub : ∀ z ∈ closedBall y R, ‖F z‖ ≤ Real.exp A) (hlb : Real.exp (-A) ≤ ‖F y‖)
    (hS : ∀ a ∈ closedBall y (R / 4), F a = 0 → a ∈ S)
    (hdist : ∀ z ∈ ball y (R / 16), ∀ a ∈ S, ‖z - a‖ ≤ D) :
    ∃ T : ℂ → ℂ, DifferentiableOn ℂ T (ball y (R / 16)) ∧
      (∀ z ∈ ball y (R / 16), ‖T z‖ ≤ 194 * A / R ^ 2) ∧
      ∀ z ∈ ball y (R / 16), F z ≠ 0 → T z = Pz S D z * (deriv F z / F z) := by
  classical
  obtain ⟨s, G, hc, hG, hF, hz, hb⟩ := factor_bounds hR hR1 hA hd hub hlb
  have hD0 : 0 < D := zero_lt_one.trans_le hD
  have hsS : ∀ a ∈ s, a ∈ S := fun a ha => hS a (hz a ha).1 (hz a ha).2
  set E : ℂ → ℂ → ℂ := fun a z => Pz (S.erase a) D z / (D : ℂ) with hE
  set T : ℂ → ℂ := fun z => (s.map fun a => E a z).sum + Pz S D z * (deriv G z / G z) with hT
  have hEd : ∀ a, Differentiable ℂ (E a) := fun a => (differentiable_Pz _ _).div_const _
  have hsum : ∀ t : Multiset ℂ, Differentiable ℂ fun z => (t.map fun a => E a z).sum := by
    intro t
    induction t using Multiset.induction_on with
    | empty => simp
    | cons a t ih =>
      simp only [Multiset.map_cons, Multiset.sum_cons]
      exact (hEd a).add ih
  have hdG : Differentiable ℂ (deriv G) := by
    rw [← differentiableOn_univ]
    exact hG.differentiableOn.deriv isOpen_univ
  refine ⟨T, ?_, ?_, ?_⟩
  · refine (hsum s).differentiableOn.add ((differentiable_Pz S D).differentiableOn.mul ?_)
    exact hdG.differentiableOn.div hG.differentiableOn fun z hz' => (hb z hz').1
  · intro z hz'
    have h1 : ‖(s.map fun a => E a z).sum‖ ≤ 2 * A := by
      refine (norm_multiset_sum_le _).trans ?_
      rw [Multiset.map_map]
      have := Multiset.sum_le_card_nsmul (s.map ((fun w => ‖w‖) ∘ fun a => E a z)) 1 (by
        intro w hw
        obtain ⟨a, ha, rfl⟩ := Multiset.mem_map.mp hw
        change ‖Pz (S.erase a) D z / (D : ℂ)‖ ≤ 1
        rw [norm_div, Complex.norm_real, Real.norm_of_nonneg hD0.le, div_le_one hD0]
        exact (norm_Pz_le hD0 fun b hb' => hdist z hz' b (Finset.mem_of_mem_erase hb')).trans hD)
      rw [Multiset.card_map, nsmul_eq_mul, mul_one] at this
      exact this.trans hc
    have h2 : ‖Pz S D z * (deriv G z / G z)‖ ≤ 192 * A / R ^ 2 := by
      rw [norm_mul]
      refine (mul_le_of_le_one_left (norm_nonneg _) (norm_Pz_le hD0 (hdist z hz'))).trans
        (hb z hz').2
    have h3 : 2 * A ≤ 2 * A / R ^ 2 := by
      rw [le_div_iff₀ (by positivity)]
      have : R ^ 2 ≤ 1 := pow_le_one₀ hR.le hR1
      nlinarith
    have e : 194 * A / R ^ 2 = 2 * A / R ^ 2 + 192 * A / R ^ 2 := by ring
    rw [e]
    exact (norm_add_le _ _).trans (add_le_add (h1.trans h3) h2)
  · intro z _ hFz
    have h := logDeriv_factor hG hF hFz
    rw [h, mul_add, ← Multiset.sum_map_mul_left]
    simp only [hT]
    congr 2
    refine Multiset.map_congr rfl fun a ha => ?_
    have haS := hsS a ha
    have hza : z - a ≠ 0 := by
      intro h0
      rw [sub_eq_zero] at h0
      exact hFz (h0 ▸ (hz a ha).2)
    have hDne : (D : ℂ) ≠ 0 := by exact_mod_cast hD0.ne'
    have hP : Pz S D z = (z - a) / (D : ℂ) * Pz (S.erase a) D z :=
      (Finset.mul_prod_erase S (fun b => (z - b) / (D : ℂ)) haS).symm
    simp only [hE]
    rw [hP]
    field_simp

end YM.Zeros
