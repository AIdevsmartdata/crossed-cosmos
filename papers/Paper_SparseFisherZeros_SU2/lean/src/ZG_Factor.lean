import Mathlib

/-! Zeros of an entire function in a small disc: factorization and bound for the
logarithmic derivative of the zero-free factor. -/
namespace YM.Zeros
open Complex Metric Set
set_option autoImplicit false

lemma norm_prod_map_ge {s : Multiset ℂ} {z : ℂ} {d : ℝ} (hd : 0 ≤ d)
    (h : ∀ a ∈ s, d ≤ ‖z - a‖) : d ^ s.card ≤ ‖(s.map fun a => z - a).prod‖ := by
  induction s using Multiset.induction_on with
  | empty => simp
  | cons a s ih =>
    rw [Multiset.map_cons, Multiset.prod_cons, norm_mul, Multiset.card_cons, pow_succ']
    exact mul_le_mul (h a (Multiset.mem_cons_self _ _))
      (ih fun b hb => h b (Multiset.mem_cons_of_mem hb)) (pow_nonneg hd _) (norm_nonneg _)

lemma norm_prod_map_le {s : Multiset ℂ} {z : ℂ} {d : ℝ} (hd : 0 ≤ d)
    (h : ∀ a ∈ s, ‖z - a‖ ≤ d) : ‖(s.map fun a => z - a).prod‖ ≤ d ^ s.card := by
  induction s using Multiset.induction_on with
  | empty => simp
  | cons a s ih =>
    rw [Multiset.map_cons, Multiset.prod_cons, norm_mul, Multiset.card_cons, pow_succ']
    exact mul_le_mul (h a (Multiset.mem_cons_self _ _))
      (ih fun b hb => h b (Multiset.mem_cons_of_mem hb)) (norm_nonneg _) hd

/-- Data of a partial factorization with `n` zeros taken out. -/
def Factored (F : ℂ → ℂ) (y : ℂ) (ρ : ℝ) (n : ℕ) : Prop :=
  ∃ s : Multiset ℂ, ∃ G : ℂ → ℂ, s.card = n ∧ Differentiable ℂ G ∧
    (∀ z, F z = (s.map fun a => z - a).prod * G z) ∧ ∀ a ∈ s, a ∈ closedBall y ρ ∧ F a = 0

/-- Maximum principle for the cofactor. -/
lemma cofactor_le {F G : ℂ → ℂ} {y : ℂ} {R A : ℝ} {s : Multiset ℂ} (hR : 0 < R)
    (hG : Differentiable ℂ G) (hF : ∀ z, F z = (s.map fun a => z - a).prod * G z)
    (hs : ∀ a ∈ s, a ∈ closedBall y (R / 4))
    (hub : ∀ z ∈ closedBall y R, ‖F z‖ ≤ Real.exp A) :
    ∀ z ∈ closedBall y R, ‖G z‖ ≤ Real.exp A / (3 * R / 4) ^ s.card := by
  intro z hz
  have h34 : 0 < 3 * R / 4 := by positivity
  have hfr : ∀ w ∈ frontier (ball y R), ‖G w‖ ≤ Real.exp A / (3 * R / 4) ^ s.card := by
    intro w hw
    rw [frontier_ball y hR.ne', mem_sphere] at hw
    rw [le_div_iff₀ (pow_pos h34 _)]
    have h1 : (3 * R / 4) ^ s.card ≤ ‖(s.map fun a => w - a).prod‖ := by
      refine norm_prod_map_ge h34.le fun a ha => ?_
      have h2 := mem_closedBall.mp (hs a ha)
      have h3 := dist_triangle w a y
      rw [← dist_eq_norm]
      linarith
    calc ‖G w‖ * (3 * R / 4) ^ s.card ≤ ‖G w‖ * ‖(s.map fun a => w - a).prod‖ :=
          mul_le_mul_of_nonneg_left h1 (norm_nonneg _)
      _ = ‖F w‖ := by rw [hF w, norm_mul, mul_comm]
      _ ≤ Real.exp A := hub w (mem_closedBall.mpr hw.le)
  exact Complex.norm_le_of_forall_mem_frontier_norm_le isBounded_ball hG.diffContOnCl hfr
    (by rwa [closure_ball y hR.ne'])

lemma card_le_of_factored {F : ℂ → ℂ} {y : ℂ} {R A : ℝ} {n : ℕ} (hR : 0 < R)
    (hub : ∀ z ∈ closedBall y R, ‖F z‖ ≤ Real.exp A) (hlb : Real.exp (-A) ≤ ‖F y‖)
    (h : Factored F y (R / 4) n) : (n : ℝ) ≤ 2 * A := by
  obtain ⟨s, G, hn, hG, hF, hs⟩ := h
  have hGy := cofactor_le hR hG hF (fun a ha => (hs a ha).1) hub y (mem_closedBall_self hR.le)
  have hP : ‖(s.map fun a => y - a).prod‖ ≤ (R / 4) ^ s.card := by
    refine norm_prod_map_le (by positivity) fun a ha => ?_
    rw [← dist_eq_norm, dist_comm]
    exact mem_closedBall.mp (hs a ha).1
  have h1 : ‖F y‖ ≤ Real.exp A / 3 ^ n := by
    rw [hF y, norm_mul]
    refine (mul_le_mul hP hGy (norm_nonneg _) (by positivity)).trans (le_of_eq ?_)
    rw [hn, show 3 * R / 4 = R / 4 * 3 by ring, mul_pow]
    have : (R / 4) ^ n ≠ 0 := pow_ne_zero _ (by positivity)
    field_simp
  have h2 : (3 : ℝ) ^ n ≤ Real.exp (2 * A) := by
    have h3 := hlb.trans h1
    rw [le_div_iff₀ (by positivity)] at h3
    have h4 := mul_le_mul_of_nonneg_left h3 (Real.exp_pos A).le
    rw [← mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul, ← Real.exp_add] at h4
    rwa [two_mul]
  have h5 : Real.exp (n : ℝ) ≤ (3 : ℝ) ^ n := by
    have e : Real.exp (n : ℝ) = Real.exp 1 ^ n := by
      rw [← Real.exp_nat_mul, mul_one]
    rw [e]
    exact pow_le_pow_left₀ (Real.exp_pos _).le Real.exp_one_lt_three.le n
  exact Real.exp_le_exp.mp (h5.trans h2)

/-- All zeros of `F` in the small disc can be taken out. -/
lemma exists_factor {F : ℂ → ℂ} {y : ℂ} {R A : ℝ} (hR : 0 < R) (hd : Differentiable ℂ F)
    (hub : ∀ z ∈ closedBall y R, ‖F z‖ ≤ Real.exp A) (hlb : Real.exp (-A) ≤ ‖F y‖) :
    ∃ s : Multiset ℂ, ∃ G : ℂ → ℂ, (s.card : ℝ) ≤ 2 * A ∧ Differentiable ℂ G ∧
      (∀ z, F z = (s.map fun a => z - a).prod * G z) ∧
      (∀ a ∈ s, a ∈ closedBall y (R / 4) ∧ F a = 0) ∧
      ∀ z ∈ closedBall y (R / 4), G z ≠ 0 := by
  classical
  set N : ℕ := ⌊2 * A⌋₊ with hN
  have h0 : Factored F y (R / 4) 0 :=
    ⟨0, F, rfl, hd, fun z => by simp, fun a ha => by simp at ha⟩
  have hA : (0 : ℝ) ≤ 2 * A := by simpa using card_le_of_factored hR hub hlb h0
  have hbound : ∀ n, Factored F y (R / 4) n → n ≤ N := fun n hn =>
    Nat.le_floor (card_le_of_factored hR hub hlb hn)
  set n := Nat.findGreatest (Factored F y (R / 4)) N with hn
  have hPn : Factored F y (R / 4) n := Nat.findGreatest_spec (Nat.zero_le N) h0
  have hcard := card_le_of_factored hR hub hlb hPn
  obtain ⟨s, G, hs, hG, hF, hz⟩ := hPn
  refine ⟨s, G, by rw [hs]; exact hcard, hG, hF, hz, fun a ha hGa => ?_⟩
  have hsucc : Factored F y (R / 4) (n + 1) := by
    have hG' : Differentiable ℂ (dslope G a) := by
      rw [← differentiableOn_univ]
      exact (Complex.differentiableOn_dslope Filter.univ_mem).mpr hG.differentiableOn
    have hGe : ∀ z, G z = (z - a) * dslope G a z := by
      intro z
      have := sub_smul_dslope G a z
      rw [hGa, sub_zero, smul_eq_mul] at this
      exact this.symm
    refine ⟨a ::ₘ s, dslope G a, by rw [Multiset.card_cons, hs], hG', fun z => ?_, fun b hb => ?_⟩
    · rw [Multiset.map_cons, Multiset.prod_cons, hF z, hGe z]
      ring
    · rcases Multiset.mem_cons.mp hb with rfl | hb
      · exact ⟨ha, by rw [hF b, hGa, mul_zero]⟩
      · exact hz b hb
  have h1 := hbound _ hsucc
  have h2 : n + 1 ≤ n := Nat.le_findGreatest h1 hsucc
  omega

/-- Logarithmic derivative of a function zero-free on a disc, from an upper bound. -/
lemma logDeriv_bound {G : ℂ → ℂ} {y : ℂ} {ρ M : ℝ} (hρ : 0 < ρ) (hM : 0 < M)
    (hd : DifferentiableOn ℂ G (ball y ρ)) (h0 : ∀ z ∈ ball y ρ, G z ≠ 0)
    (hub : ∀ z ∈ ball y ρ, Real.log ‖G z‖ - Real.log ‖G y‖ ≤ M) :
    ∀ z ∈ ball y (ρ / 4), ‖deriv G z / G z‖ ≤ 8 * M / ρ := by
  have hymem : y ∈ ball y ρ := mem_ball_self hρ
  have hq : DifferentiableOn ℂ (fun z => deriv G z / G z) (ball y ρ) :=
    (hd.deriv isOpen_ball).div hd h0
  obtain ⟨L, hL⟩ := hq.isExactOn_ball
  have hGd : ∀ z ∈ ball y ρ, HasDerivAt G (deriv G z) z := fun z hz =>
    (hd.differentiableAt (isOpen_ball.mem_nhds hz)).hasDerivAt
  set k : ℂ → ℂ := fun z => G z * Complex.exp (-L z) with hk
  have hkd : ∀ z ∈ ball y ρ, HasDerivAt k 0 z := by
    intro z hz
    have := (hGd z hz).mul (hL z hz).neg.cexp
    refine this.congr_deriv ?_
    have := h0 z hz
    simp only [Pi.neg_apply]
    field_simp
    ring
  have hkc : ∀ z ∈ ball y ρ, k z = k y := by
    intro z hz
    refine (convex_ball y ρ).is_const_of_fderivWithin_eq_zero (𝕜 := ℂ)
      (fun w hw => (hkd w hw).differentiableAt.differentiableWithinAt) ?_ hz hymem
    intro w hw
    rw [fderivWithin_of_isOpen isOpen_ball hw, (hkd w hw).hasFDerivAt.fderiv]
    ext; simp
  set f : ℂ → ℂ := fun w => L (y + w) - L y with hf
  have hmap : ∀ w ∈ ball (0 : ℂ) ρ, y + w ∈ ball y ρ := by
    intro w hw
    rw [mem_ball, dist_eq_norm, add_sub_cancel_left]
    rwa [mem_ball_zero_iff] at hw
  have hfd : DifferentiableOn ℂ f (ball 0 ρ) := by
    have : DifferentiableOn ℂ L (ball y ρ) := fun z hz =>
      (hL z hz).differentiableAt.differentiableWithinAt
    exact (this.comp (differentiableOn_id.const_add _) hmap).sub_const _
  have hfre : ∀ w ∈ ball (0 : ℂ) ρ, (f w).re ≤ M := by
    intro w hw
    have hz := hmap w hw
    have h := hkc _ hz
    simp only [hk] at h
    have hn := congrArg (fun u : ℂ => Real.log ‖u‖) h
    simp only [norm_mul, Complex.norm_exp, Complex.neg_re] at hn
    rw [Real.log_mul (norm_ne_zero_iff.mpr (h0 _ hz)) (Real.exp_ne_zero _),
      Real.log_mul (norm_ne_zero_iff.mpr (h0 _ hymem)) (Real.exp_ne_zero _),
      Real.log_exp, Real.log_exp] at hn
    have := hub _ hz
    simp only [hf, Complex.sub_re]
    linarith
  intro z hz
  have hzρ : z ∈ ball y ρ := ball_subset_ball (by linarith) hz
  set w0 : ℂ := z - y with hw0
  have hw0n : ‖w0‖ < ρ / 4 := by rwa [mem_ball, dist_eq_norm] at hz
  have hsub : closedBall w0 (ρ / 4) ⊆ ball (0 : ℂ) ρ := by
    intro w hw
    rw [mem_closedBall, dist_eq_norm] at hw
    rw [mem_ball_zero_iff]
    have := norm_le_norm_sub_add w w0
    linarith
  have hsph : ∀ w ∈ sphere w0 (ρ / 4), ‖f w‖ ≤ 2 * M := by
    intro w hw
    have hwn : ‖w‖ ≤ ρ / 2 := by
      rw [mem_sphere, dist_eq_norm] at hw
      have := norm_le_norm_sub_add w w0
      linarith
    have hwb : w ∈ ball (0 : ℂ) ρ := by
      rw [mem_ball_zero_iff]; linarith
    have key := Complex.borelCaratheodory_zero (f := f) hM hfd hfre hρ hwb (by simp [hf])
    refine key.trans ?_
    have hden : 0 < ρ - ‖w‖ := by linarith
    rw [div_le_iff₀ hden]
    nlinarith [norm_nonneg w]
  have hc : DiffContOnCl ℂ f (ball w0 (ρ / 4)) := by
    refine ⟨hfd.mono (ball_subset_closedBall.trans hsub), ?_⟩
    rw [closure_ball w0 (by positivity : ρ / 4 ≠ 0)]
    exact hfd.continuousOn.mono hsub
  have key := Complex.norm_deriv_le_of_forall_mem_sphere_norm_le (by positivity : 0 < ρ / 4) hc hsph
  have hderiv : deriv f w0 = deriv G z / G z := by
    have e : y + w0 = z := by rw [hw0]; ring
    have h1 : HasDerivAt L (deriv G z / G z) (y + w0) := by rw [e]; exact hL z hzρ
    have h2 := (h1.comp_const_add y w0).sub_const (L y)
    exact h2.deriv
  rw [hderiv] at key
  refine key.trans (le_of_eq ?_)
  ring

/-- Factorization with all the bounds needed later. -/
theorem factor_bounds {F : ℂ → ℂ} {y : ℂ} {R A : ℝ} (hR : 0 < R) (hR1 : R ≤ 1) (hA : 0 < A)
    (hd : Differentiable ℂ F) (hub : ∀ z ∈ closedBall y R, ‖F z‖ ≤ Real.exp A)
    (hlb : Real.exp (-A) ≤ ‖F y‖) :
    ∃ s : Multiset ℂ, ∃ G : ℂ → ℂ, (s.card : ℝ) ≤ 2 * A ∧ Differentiable ℂ G ∧
      (∀ z, F z = (s.map fun a => z - a).prod * G z) ∧
      (∀ a ∈ s, a ∈ closedBall y (R / 4) ∧ F a = 0) ∧
      ∀ z ∈ ball y (R / 16), G z ≠ 0 ∧ ‖deriv G z / G z‖ ≤ 192 * A / R ^ 2 := by
  obtain ⟨s, G, hc, hG, hF, hz, h0⟩ := exists_factor hR hd hub hlb
  refine ⟨s, G, hc, hG, hF, hz, ?_⟩
  have hub' := cofactor_le hR hG hF (fun a ha => (hz a ha).1) hub
  have hR4 : 0 < R / 4 := by positivity
  have h0' : ∀ z ∈ ball y (R / 4), G z ≠ 0 := fun z hz' => h0 z (ball_subset_closedBall hz')
  have hFy : ‖F y‖ ≤ ‖G y‖ := by
    rw [hF y, norm_mul]
    refine mul_le_of_le_one_left (norm_nonneg _) ?_
    refine (norm_prod_map_le (d := R / 4) hR4.le fun a ha => ?_).trans
      (pow_le_one₀ hR4.le (by linarith))
    rw [← dist_eq_norm, dist_comm]
    exact mem_closedBall.mp (hz a ha).1
  have hlGy : -A ≤ Real.log ‖G y‖ := by
    have := Real.log_le_log (Real.exp_pos _) (hlb.trans hFy)
    rwa [Real.log_exp] at this
  set M : ℝ := 6 * A / R with hM
  have hM0 : 0 < M := by positivity
  have hbound : ∀ z ∈ ball y (R / 4), Real.log ‖G z‖ - Real.log ‖G y‖ ≤ M := by
    intro z hz'
    have hzR : z ∈ closedBall y R :=
      ball_subset_closedBall (ball_subset_ball (by linarith) hz')
    have h34 : 0 < 3 * R / 4 := by positivity
    have h1 := Real.log_le_log (norm_pos_iff.mpr (h0' z hz')) (hub' z hzR)
    rw [Real.log_div (Real.exp_ne_zero _) (pow_ne_zero _ h34.ne'), Real.log_exp,
      Real.log_pow] at h1
    have h2 : -Real.log (3 * R / 4) ≤ 2 / R := by
      rw [← Real.log_inv]
      refine (Real.log_le_sub_one_of_pos (inv_pos.mpr h34)).trans ?_
      have e : (3 * R / 4)⁻¹ = 4 / 3 / R := by field_simp
      rw [e]
      have : 4 / 3 / R ≤ 2 / R := div_le_div_of_nonneg_right (by norm_num) hR.le
      linarith
    have h3 : (s.card : ℝ) * (-Real.log (3 * R / 4)) ≤ 2 * A * (2 / R) := by
      refine (mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg _)).trans ?_
      exact mul_le_mul_of_nonneg_right hc (by positivity)
    have h4 : 2 * A ≤ 2 * A / R := by
      rw [le_div_iff₀ hR]
      nlinarith
    have e : M = 2 * A / R + 2 * A * (2 / R) := by rw [hM]; ring
    rw [e]
    linarith
  intro z hz'
  have e16 : R / 4 / 4 = R / 16 := by ring
  have hz4 : z ∈ ball y (R / 4) := ball_subset_ball (by linarith) hz'
  refine ⟨h0' z hz4, ?_⟩
  have key := logDeriv_bound hR4 hM0 hG.differentiableOn h0' hbound z (by rwa [e16])
  refine key.trans (le_of_eq ?_)
  rw [hM]
  field_simp
  ring

/-- Logarithmic derivative of the factorization. -/
lemma logDeriv_factor {F G : ℂ → ℂ} {s : Multiset ℂ} (hG : Differentiable ℂ G)
    (hF : ∀ z, F z = (s.map fun a => z - a).prod * G z) {z : ℂ} (hz : F z ≠ 0) :
    deriv F z / F z = (s.map fun a => (z - a)⁻¹).sum + deriv G z / G z := by
  induction s using Multiset.induction_on generalizing F with
  | empty =>
    have e : F = G := funext fun w => by simp [hF w]
    simp [e]
  | cons a s ih =>
    set F' : ℂ → ℂ := fun w => (s.map fun b => w - b).prod * G w with hF'
    have e : F = fun w => (w - a) * F' w := funext fun w => by
      rw [hF w, Multiset.map_cons, Multiset.prod_cons, mul_assoc]
    have hd' : Differentiable ℂ F' := by
      have hp : ∀ t : Multiset ℂ, Differentiable ℂ fun w => (t.map fun b => w - b).prod := by
        intro t
        induction t using Multiset.induction_on with
        | empty => simp
        | cons b t iht =>
          simp only [Multiset.map_cons, Multiset.prod_cons]
          exact (differentiable_id.sub_const b).mul iht
      exact (hp s).mul hG
    have hz' : (z - a) * F' z ≠ 0 := by rw [e] at hz; exact hz
    have ha : z - a ≠ 0 := left_ne_zero_of_mul hz'
    have h2 : F' z ≠ 0 := right_ne_zero_of_mul hz'
    have h3 := ih (F := F') (fun w => rfl) h2
    have hder : deriv F z = F' z + (z - a) * deriv F' z := by
      rw [e]
      have := ((hasDerivAt_id z).sub_const a).mul (hd' z).hasDerivAt
      simp only [id_eq, one_mul] at this
      exact this.deriv
    have hFz : F z = (z - a) * F' z := by rw [e]
    rw [hder, hFz, Multiset.map_cons, Multiset.sum_cons, add_assoc, ← h3]
    field_simp

end YM.Zeros
