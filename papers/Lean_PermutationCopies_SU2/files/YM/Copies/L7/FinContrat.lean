import YM.Copies.Contrat
import YM.Copies.L7.RapportGauss

/-! The quantitative, conditional interface between the per-torus estimates
and the actual three masses of YM.Copies. No auxiliary sectors are used. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7
open YM.Lattice YM.Wilson YM.RG MeasureTheory

/-- All estimates are for the same density, same Q and same per-copy β. -/
structure TorusBounds (st : Stage) (x : ℝ) (b : Side) (R : Rep (groupe Om) b)
    (Q : Symbol) : Prop where
  long_lower : (1-1/1000:ℝ) * principal Q .long b.val 3 (x/81) ≤
    integrale (x/81) st.clip.direct R.path.row false (big b.val 9) (seuil x)
  short_upper : integrale (x/81) st.clip.direct R.path.row false (big b.val 3) (9 * seuil x) ≤
    (1+1/1000:ℝ) * principal Q .short b.val 3 (x/81)
  twist : integrale (x/81) st.clip.direct R.path.row true (big b.val 3) (9 * seuil x) ^ 3 ≤
    (1/10^16:ℝ) * principal Q .long b.val 3 (x/81)
  comparison : y Q b.val 3 ≤ 1/9
  mass_floor : 4 * Real.exp (-x/4) ≤ facteur b * principal Q .long b.val 3 (x/81)
  tail : Real.exp (-(st.clip.linear * mon x ^ 2 / 2)) ≤
    (1/10^16:ℝ) * (facteur b * principal Q .long b.val 3 (x/81))

theorem at_level {st : Stage} {x : ℝ} {b : Side} {R : Rep (groupe Om) b} {Q : Symbol}
    (hc : ContratAt st x (1/1000) b R) (h : TorusBounds st x b R Q) :
    Real.exp (-x/4) * (∫ U, R.eval U ∂prior (groupe Om) b) ≤ massOf R hol₁ ∧
    massOf R hol₂ ≤ 4.59 * massOf R hol₁ ∧
    massOf R hol₃ ≤ 1/10^15 * massOf R hol₁ := by
  let V := R.v * Fintype.card (Site b)
  have hf : 0 ≤ facteur b := by unfold facteur; positivity
  have hv := (Real.exp_pos V).le
  have hp := mul_nonneg hf hv
  refine final_slack hf hv (principal_pos Q .long b.val 3 (x/81)).le hc.total ?_ ?_ ?_
    (principal_bound (x/81) h.comparison) h.twist h.tail h.mass_floor
  · exact le_trans (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left h.long_lower hp)
      (by norm_num)) hc.minore₁
  · refine le_trans hc.majore₂ ?_
    rw [← Real.exp_add, ← sub_eq_add_neg]
    refine add_le_add_left ?_ _ |>.trans_eq rfl
    refine mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left ?_ hp) (by norm_num)
    rw [← mul_pow]
    exact (Odd.pow_le_pow (by decide : Odd 3)).mpr h.short_upper
  · refine le_trans hc.majore₃ ?_
    rw [← Real.exp_add, ← sub_eq_add_neg]

def TorusEstimates : Prop :=
  ∀ (st : Stage) (θ C : ℝ) (A : ℕ), 0 < θ → θ ≤ 1/4 → ∃ x₂ : ℝ,
  ∀ x : ℝ, x₂ ≤ x → ∀ b : Side, 4 ∣ b.val →
    100 * (Real.log x)^2 ≤ (b.val : ℝ) → (b.val : ℝ) ≤ C * (Real.log x)^A →
    ∀ R : Rep (groupe Om) b, LevelZero st θ x R → ∃ Q, TorusBounds st x b R Q

theorem arrival459 (hc : Contrat) (ht : TorusEstimates) : Arrival 4.59 := by
  intro st θ C A hp hu
  obtain ⟨x₁, h₁⟩ := hc st θ C A hp hu (1/1000) (by norm_num)
  obtain ⟨x₂, h₂⟩ := ht st θ C A hp hu
  refine ⟨max x₁ x₂, ?_⟩
  intro x hx b hb hl hr R hR
  obtain ⟨Q,hQ⟩ := h₂ x ((le_max_right ..).trans hx) b hb hl hr R hR
  exact at_level (h₁ x ((le_max_left ..).trans hx) b hb hl hr R hR) hQ

#print axioms arrival459
end YM.Copies.L7
