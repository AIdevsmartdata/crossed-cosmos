import NuitGazPaireFlux
import YM.Copies.L7.Aboutissement

/-! The fourth sector, on one 9b by 9b box with the extra twist, has
only the large-field contribution. Its mass is compared to the same
untwisted box used to normalize the other two sectors. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.PairFlux
open YM.RG YM.Lattice YM.Wilson Filter MeasureTheory
open scoped Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 2300000

theorem upper (st : Stage) (θ C : ℝ) (A : ℕ) (hθ : θ ≤ 1/4) :
    ∀ᶠ x in atTop, ∀ b : Side, 4 ∣ b.val → (b.val : ℝ) ≤ C * (Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R →
      massOf R (holo true 1) ≤
        Real.exp (R.v * Fintype.card (Site b)) * Real.exp (-(st.clip.linear * mon x^2 / 2)) := by
  have hl := st.clip.tail_pos
  have lim : Tendsto (fun x : ℝ => C^4 * (3 + 2*st.paths) * Real.exp (-(Real.log x)/4)) atTop (𝓝 0) := by
    have h1 : Tendsto (fun x : ℝ => -(Real.log x)/4) atTop atBot :=
      (tendsto_neg_atTop_atBot.comp Real.tendsto_log_atTop).atBot_div_const (by norm_num)
    simpa using (Real.tendsto_exp_atBot.comp h1).const_mul (C^4 * (3 + 2*st.paths))
  filter_upwards [lim.eventually (gt_mem_nhds (half_pos hl)), croissance A,
    eventually_ge_atTop (1:ℝ), no_twist_large C A] with x hlim hcr hx1 hno
  intro b h4 hb R hR
  have hx0 : 0 < x := by linarith
  have hη := (petit hR hθ hx1 hb hcr).trans hlim.le
  have hb0 : 0 ≤ R.beta := by rw [hR.beta]; exact hx0.le
  have hw : Real.exp (-(mon x ^ ((1:ℝ)/5))) ≤ 1 :=
    Real.exp_le_one_iff.mpr (neg_nonpos.mpr (Real.rpow_nonneg (by linarith [mon_ge x]) _))
  have hn : 2 ≤ b.val := le_trans (by norm_num) (Nat.le_of_dvd b.property h4)
  have hbt : R.beta * (R.clip.linear * R.p.threshold^2) = st.clip.linear * mon x^2 := by
    rw [hR.beta, hR.clip, hR.threshold, mul_pow, inv_pow, Real.sq_sqrt hx0.le]
    field_simp
  have hs : R.p.threshold = seuil x := hR.threshold
  have h1 := masse_max feuille9 hR.good hw hb0 hn true
  rw [Fintype.card_unit, pow_one, integrale, hs, hno b hb, setIntegral_empty, mul_zero,
    mul_zero, zero_add] at h1
  refine h1.trans ?_
  rw [← Real.exp_add, ← hs, hbt]
  apply Real.exp_le_exp.mpr
  have hm : (1:ℝ) ≤ mon x^2 := one_le_pow₀ (mon_ge x)
  linarith only [hη,mul_le_mul_of_nonneg_left hm hl.le]

theorem fourth (st : Stage) (θ C : ℝ) (A : ℕ) (hp : 0 < θ) (hu : θ ≤ 1/4) :
    ∀ᶠ x in atTop, ∀ b : Side, 4 ∣ b.val →
      100*(Real.log x)^2 ≤ (b.val:ℝ) → (b.val:ℝ) ≤ C*(Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R →
        massOf R (holo true 1) ≤ 1/10^15 * massOf R hol₁ := by
  let M := st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2
  obtain ⟨x₀,h₀⟩ := contrat st θ C A hp hu (1/1000) (by norm_num)
  filter_upwards [eventually_ge_atTop x₀, upper st θ C A hu,
      Dev.level_laplaceT st θ C A, both_bounds st C |M| A (abs_nonneg _)] with x hx h1 h2 h3
  intro b hd hlo hhi R hR
  let Q := Dev.symbol st.clip.direct R.path.row
  have ha := Dev.level_admissible hR
  have hQ : ∀ k i j, ‖Q k i j‖ ≤ |M| := fun k i j =>
    (q_real_bound ha k i j).trans (le_abs_self M)
  have ht := (h3 b hd hlo hhi Q hQ).2
  have hl := (h2 b hhi R hR).1
  have hq := (h₀ x hx b hd hlo hhi R hR).minore₁
  have hf := facteur_nonneg (n := b)
  have hv := (Real.exp_pos (R.v * Fintype.card (Site b))).le
  have hlow := (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hl (mul_nonneg hf hv))
      (by norm_num : (0:ℝ) ≤ 1-1/1000)).trans hq
  have htail := (h1 b hd hhi R hR).trans (mul_le_mul_of_nonneg_left ht hv)
  have hpos := mul_nonneg (mul_nonneg hf hv) (principal_pos Q .long b.val 3 (x/81)).le
  linarith only [htail,hlow,hpos]

#print axioms fourth
end YM.Copies.L7.PairFlux
