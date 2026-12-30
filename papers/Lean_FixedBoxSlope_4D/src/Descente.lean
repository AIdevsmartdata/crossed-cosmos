import Mathlib

/-! A descent lemma on a *closed* band. All derivatives are ordinary
two-sided derivatives. Outside the band we only use continuity.
The lower bound on the derivative is uniform, including in the box size. -/

noncomputable section
namespace Descent
open Set Filter Topology
set_option autoImplicit false

theorem noDownwardZero {h : ℝ → ℝ} {a b : ℝ}
    (hab : a < b) (hc : Continuous h) (ha : 0 < h a) (hb : h b ≤ 0)
    (hup : ∀ t ∈ Ioc a b, h t = 0 → ∃ d : ℝ, HasDerivAt h d t ∧ 0 < d) :
    False := by
  let S := Icc a b ∩ {t | h t = 0}
  have compact : IsCompact S :=
    isCompact_Icc.inter_right (isClosed_eq hc continuous_const)
  have ex : S.Nonempty := by
    obtain ⟨t, ht, hzero⟩ :=
      intermediate_value_Icc' hab.le hc.continuousOn (show (0 : ℝ) ∈ Icc (h b) (h a) from ⟨hb, ha.le⟩)
    exact ⟨t, ht, hzero⟩
  obtain ⟨t, ⟨⟨hat, htb⟩, ht⟩, hfirst⟩ :=
    compact.exists_isLeast ex
  change h t = 0 at ht
  have hat' : a < t := lt_of_le_of_ne hat (fun he => ha.ne' (he.symm ▸ ht))
  obtain ⟨d,hd,hd0⟩ := hup t ⟨hat',htb⟩ ht
  have eventual : ∀ᶠ x in 𝓝[<] t, 0 < slope h t x :=
    (hd.tendsto_slope.mono_left (nhdsLT_le_nhdsNE t)).eventually (Ioi_mem_nhds hd0)
  obtain ⟨x, hx, hpos⟩ := ((show ∀ᶠ x in 𝓝[<] t, x ∈ Ioo a t from
    Ioo_mem_nhdsLT hat').and eventual).exists
  rw [slope_def_field] at hpos
  have hx0 : h x < 0 := by
    have := (lt_div_iff_of_neg (sub_neg.mpr hx.2)).mp hpos
    linarith
  obtain ⟨s, hs, hs0⟩ := intermediate_value_Icc' hx.1.le hc.continuousOn
    (show (0 : ℝ) ∈ Icc (h x) (h a) from ⟨hx0.le, ha.le⟩)
  have hts : t ≤ s := hfirst (show s ∈ S from ⟨⟨hs.1, hs.2.trans (hx.2.le.trans htb)⟩, hs0⟩)
  exact (not_le.mpr hx.2) (hts.trans hs.2)

/-- A straight line from the lower to the upper threshold is a barrier.
Only strict excess over the traversal time is needed. -/
theorem descend {f : ℝ → ℝ} {a b lo hi m : ℝ} (hab : a < b) (hband : lo ≤ hi)
    (hcont : Continuous f) (hentry : f b ≤ hi)
    (hs : ∀ x ∈ Ioc a b, f x ∈ Icc lo hi → ∃ d : ℝ, HasDerivAt f d x ∧ m ≤ d)
    (htime : hi - lo < m * (b - a)) :
    f a ≤ lo := by
  by_contra! hbad
  let r := (hi-lo) / (b-a)
  have hba := sub_pos.mpr hab
  have hr : 0 ≤ r := div_nonneg (sub_nonneg.mpr hband) hba.le
  have hrm : r < m := (div_lt_iff₀ hba).mpr htime
  have he : r * (b-a) = hi-lo := div_mul_cancel₀ _ hba.ne'
  let line := fun t : ℝ => lo + r * (t-a)
  have hc : Continuous line := by unfold line; fun_prop
  apply noDownwardZero (h := fun t => f t - line t) hab (hcont.sub hc)
  · simpa [line] using sub_pos.mpr hbad
  · dsimp [line]
    linarith
  intro t ht hz
  have h0 : f t = lo + r * (t-a) := sub_eq_zero.mp hz
  have hm : f t ∈ Icc lo hi := by
    constructor
    · linarith [mul_nonneg hr (sub_nonneg.mpr ht.1.le)]
    · linarith [mul_le_mul_of_nonneg_left (show t-a ≤ b-a by linarith [ht.2]) hr]
  obtain ⟨d,hd,hle⟩ := hs t ht hm
  have hl : HasDerivAt line r t := by
    simpa [line] using (((hasDerivAt_id' t).sub_const a).const_mul r).const_add lo
  exact ⟨d-r, hd.sub hl, sub_pos.mpr (hrm.trans_le hle)⟩

theorem lowerOnCompact {lo hi : ℝ} {φ : ℝ → ℝ} (h : lo ≤ hi)
    (hc : ContinuousOn φ (Icc lo hi)) (hp : ∀ g ∈ Icc lo hi, 0 < φ g) :
    ∃ m : ℝ, 0 < m ∧ ∀ g ∈ Icc lo hi, m ≤ φ g := by
  obtain ⟨g,hg,hmin⟩ := isCompact_Icc.exists_isMinOn (show (Icc lo hi).Nonempty from ⟨lo, le_rfl, h⟩) hc
  exact ⟨φ g,hp g hg,fun _ hu => hmin hu⟩

#print axioms descend
end Descent
