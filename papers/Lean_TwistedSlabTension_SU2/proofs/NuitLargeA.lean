import NuitGazPaireMasse

/-! A vanishing bound on the fourth mass at level zero. Keep part of the
large-field exponent after paying for the principal Gaussian factor. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.PairFlux
open YM.RG YM.Lattice YM.Wilson Filter MeasureTheory
open scoped Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 1300000

lemma tail_exponent (st : Stage) : ∀ᶠ x in atTop,
    Real.exp (-(st.clip.linear * mon x^2 / 2)) ≤
      Real.exp (-(mon x)) * Real.exp (-(st.clip.linear / 2 * mon x^2 / 2)) := by
  have ht := st.clip.tail_pos
  filter_upwards [mon_large (4 / st.clip.linear)] with x hw
  rw [← Real.exp_add,Real.exp_le_exp]
  have he := mul_le_mul_of_nonneg_right ((div_le_iff₀ ht).mp hw)
    ((show (0:ℝ) ≤ 1 by norm_num).trans (mon_ge x))
  linarith only [he]

lemma tail_vanish (st : Stage) (C M : ℝ) (A : ℕ) (hM : 0 ≤ M) :
    ∀ᶠ x in atTop, ∀ b : Side, 4 ∣ b.val →
      100*(Real.log x)^2 ≤ (b.val:ℝ) → (b.val:ℝ) ≤ C*(Real.log x)^A →
      ∀ Q : Symbol, (∀ k i j, ‖Q k i j‖ ≤ M) →
      Real.exp (-(st.clip.linear * mon x^2 / 2)) ≤
        Real.exp (-(mon x)) * ((1/10^16:ℝ) * (facteur b * principal Q .long b.val 3 (x/81))) := by
  obtain ⟨c₀, hc₀, hf⟩ := facteur_min
  have hr := costRate_pos M
  let a := (c₀ + 81*costRate M) * (|C|+1)^5
  have ha : 0 < a := by unfold a; positivity
  filter_upwards [restes_uniform (st.clip.linear/2) a (A*5) (half_pos st.clip.tail_pos) ha,
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ)),
    eventually_gt_atTop (0:ℝ),tail_exponent st] with x hw hx hx' he
  intro b hd hl hu Q hQ
  have hb : 2 ≤ b.val := le_trans (by decide : 2 ≤ (4:ℕ)) (Nat.le_of_dvd b.property hd)
  have hxb : Real.log x ≤ (b.val:ℝ) := by nlinarith
  refine he.trans (mul_le_mul_of_nonneg_left (hw b Q c₀ (hf b hb)
    ((costBox hM hQ b.property hx' hxb hc₀.le).trans ?_)).2 (Real.exp_pos _).le)
  have ht : (b.val:ℝ) ≤ (|C|+1) * Real.log x ^ A :=
    hu.trans (mul_le_mul_of_nonneg_right (by linarith [le_abs_self C]) (by
      have : 0 ≤ Real.log x := by linarith
      positivity))
  unfold a
  rw [pow_mul,mul_assoc]
  have hpow := pow_le_pow_left₀ (show (0:ℝ) ≤ b.val by positivity) ht 5
  rw [mul_pow] at hpow
  exact mul_le_mul_of_nonneg_left hpow (by positivity)

theorem fourth_vanish (st : Stage) (θ C : ℝ) (A : ℕ) (hp : 0 < θ) (hu : θ ≤ 1/4) :
    ∀ᶠ x in atTop, ∀ b : Side, 4 ∣ b.val →
      100*(Real.log x)^2 ≤ (b.val:ℝ) → (b.val:ℝ) ≤ C*(Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R →
        massOf R (holo true 1) ≤ Real.exp (-(mon x)) * massOf R hol₁ := by
  let M := st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2
  obtain ⟨x₀,h₀⟩ := contrat st θ C A hp hu (1/1000) (by norm_num)
  filter_upwards [eventually_ge_atTop x₀, upper st θ C A hu,
      Dev.level_laplaceT st θ C A, tail_vanish st C |M| A (abs_nonneg _)] with x hx h1 h2 h3
  intro b hd hlo hhi R hR
  let Q := Dev.symbol st.clip.direct R.path.row
  have ha := Dev.level_admissible hR
  have hQ : ∀ k i j, ‖Q k i j‖ ≤ |M| := fun k i j =>
    (q_real_bound ha k i j).trans (le_abs_self M)
  have ht := h3 b hd hlo hhi Q hQ
  have hl := (h2 b hhi R hR).1
  have hq := (h₀ x hx b hd hlo hhi R hR).minore₁
  have hf := facteur_nonneg (n := b)
  have hv := (Real.exp_pos (R.v * Fintype.card (Site b))).le
  have hlow := (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hl (mul_nonneg hf hv))
      (by norm_num : (0:ℝ) ≤ 1-1/1000)).trans hq
  have htail := (h1 b hd hhi R hR).trans (mul_le_mul_of_nonneg_left ht hv)
  have hpos := mul_nonneg (mul_nonneg hf hv) (principal_pos Q .long b.val 3 (x/81)).le
  have hr := (Real.exp_pos (-(mon x))).le
  linarith only [htail,mul_le_mul_of_nonneg_left hlow hr,mul_nonneg hr hpos]

#print axioms fourth_vanish
end YM.Copies.L7.PairFlux
