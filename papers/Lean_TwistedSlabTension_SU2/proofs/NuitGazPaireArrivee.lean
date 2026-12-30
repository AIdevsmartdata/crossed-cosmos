import NuitGazPaireLaplace
import NuitGazPaireWilson

/- Sharp enough for the numerical 81-copy theorem. The same choice of
symbol is used for Laplace, the absolute floor, and comparison. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Tight
open YM.RG YM.Lattice YM.Wilson Filter MeasureTheory

theorem compare_at_level (st : Stage) {u : ℝ} (hu : u < 0.00781)
    (hw : ∀ᶠ b : ℕ in atTop, yWilson b 3 ≤ u) :
    ∀ᶠ x : ℝ in atTop, ∀ b : Side, 100 * (Real.log x)^2 ≤ (b.val:ℝ) →
      ∀ {θ : ℝ} {R : Rep (groupe Om) b}, LevelZero st θ x R →
        y (Dev.symbol st.clip.direct R.path.row) b.val 3 ≤ 0.00781 := by
  obtain ⟨N,hN⟩ := eventually_atTop.1
    (y_le_of_wilson (st.width/2) (st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2)
      st.clip.direct hu hw)
  filter_upwards [Real.tendsto_log_atTop.eventually
    (eventually_ge_atTop ((N:ℝ)+1))] with x hx
  intro b hb θ R hR
  have hn : (N:ℝ) ≤ b.val := by linarith [sq_nonneg (Real.log x - 1/2)]
  exact hN b.val (by exact_mod_cast hn) _ (Dev.level_admissible hR)

theorem principal_bound {Q : Symbol} {b m : ℕ} (β : ℝ)
    (hy : y Q b m ≤ 0.00781) :
    principal Q .short b m β ^ 3 ≤ (4.0315:ℝ) * principal Q .long b m β := by
  rw [principal_triple]
  refine mul_le_mul_of_nonneg_right ?_ (principal_pos ..).le
  have he := Real.add_one_le_exp (-(y Q b m))
  rw [Real.exp_neg] at he
  have hi : (0.99219:ℝ) ≤ (Real.exp (y Q b m))⁻¹ := by linarith
  have ht := (le_inv_mul_iff₀ (Real.exp_pos (y Q b m))).mp
    (show (0.99219:ℝ) ≤ (Real.exp (y Q b m))⁻¹ * 1 by simpa)
  linarith

/-- Scalar inequalities after extracting the common positive normalization. -/
theorem final_slack {x l s d f v t a b c e : ℝ}
    (hf : 0 ≤ f) (hv : 0 ≤ v) (hl : 0 ≤ l)
    (ht : t ≤ 2*v) (h1 : (1-1/20000:ℝ)*(f*v*((1-1/20000)*l)) ≤ a)
    (h2 : b ≤ (1+1/20000:ℝ)*(f*v*((1+1/20000)^3*s)) + v*e)
    (h3 : c ≤ (1+1/20000:ℝ)*(f*v*d) + v*e)
    (hs : s ≤ 4.0315*l) (hd : d ≤ (1/10^16:ℝ)*l)
    (he : e ≤ (1/10^16:ℝ)*(f*l))
    (hx : 4 * Real.exp (-x/4) ≤ f*l) :
    Real.exp (-x/4)*t ≤ a ∧ b ≤ 4.0328*a ∧ c ≤ (1/10^15:ℝ)*a := by
  have hp := mul_nonneg (mul_nonneg hf hv) hl
  have hvs := mul_le_mul_of_nonneg_left hs (mul_nonneg hf hv)
  have hvd := mul_le_mul_of_nonneg_left hd (mul_nonneg hf hv)
  have hve := mul_le_mul_of_nonneg_left he hv
  have hvx := mul_le_mul_of_nonneg_left hx hv
  have hvt := mul_le_mul_of_nonneg_left ht (Real.exp_pos (-x/4)).le
  refine ⟨?_,?_,?_⟩
  · linarith only [h1,hp,hvx,hvt]
  · linarith only [h1,h2,hvs,hve,hp]
  · linarith only [h1,h3,hvd,hve,hp]

structure TorusBounds (st : Stage) (x : ℝ) (b : Side) (R : Rep (groupe Om) b)
    (Q : Symbol) : Prop where
  long_lower : (1-1/20000:ℝ) * principal Q .long b.val 3 (x/81) ≤
    integrale (x/81) st.clip.direct R.path.row false (big b.val 9) (seuil x)
  short_upper : integrale (x/81) st.clip.direct R.path.row false (big b.val 3) (9 * seuil x) ≤
    (1+1/20000:ℝ) * principal Q .short b.val 3 (x/81)
  twist : integrale (x/81) st.clip.direct R.path.row true (big b.val 3) (9 * seuil x) ^ 3 ≤
    (1/10^16:ℝ) * principal Q .long b.val 3 (x/81)
  comparison : y Q b.val 3 ≤ 0.00781
  mass_floor : 4 * Real.exp (-x/4) ≤ facteur b * principal Q .long b.val 3 (x/81)
  tail : Real.exp (-(st.clip.linear * mon x ^ 2 / 2)) ≤
    (1/10^16:ℝ) * (facteur b * principal Q .long b.val 3 (x/81))

theorem at_level {st : Stage} {x : ℝ} {b : Side} {R : Rep (groupe Om) b} {Q : Symbol}
    (hc : ContratAt st x (1/20000) b R) (h : TorusBounds st x b R Q) :
    Real.exp (-x/4) * (∫ U, R.eval U ∂prior (groupe Om) b) ≤ massOf R hol₁ ∧
    massOf R hol₂ ≤ 4.0328 * massOf R hol₁ ∧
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


theorem arrival_tight : Arrival 4.0328 := by
  intro st θ C A hp hu
  let M := st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2
  obtain ⟨x₁, hx₁⟩ := contrat st θ C A hp hu (1/20000) (by norm_num)
  apply eventually_atTop.1
  filter_upwards [eventually_ge_atTop x₁, Dev.level_laplaceTFort st θ C A,
    no_twist_large C A, both_bounds st C |M| A (abs_nonneg _),
    compare_at_level st (by norm_num : (0.0078:ℝ) < 0.00781) wilson_fort]
    with x hx hl hn ha hc
  intro b hd hlo hhi R hR
  let Q := Dev.symbol st.clip.direct R.path.row
  have hh := Dev.level_admissible hR
  have hQ : ∀ k i j, ‖Q k i j‖ ≤ |M| := fun k i j =>
    (q_real_bound hh k i j).trans (le_abs_self M)
  obtain ⟨hf,ht⟩ := ha b hd hlo hhi Q hQ
  obtain ⟨h₁,h₂⟩ := hl b hhi R hR
  refine at_level (hx₁ x hx b hd hlo hhi R hR)
    (Q := Q) ⟨h₁, h₂, ?_, hc b hlo hR, hf, ht⟩
  rw [integrale, hn b hhi]
  simp only [MeasureTheory.setIntegral_empty, zero_pow (by decide : (3:ℕ) ≠ 0)]
  exact mul_nonneg (by norm_num) (principal_pos _ _ _ _ _).le

#print axioms arrival_tight
end YM.Copies.L7.Tight
