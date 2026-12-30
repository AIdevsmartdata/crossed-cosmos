import ZF_Contract

/-! Module H: confinement at every coupling in the hierarchical `SU(2)` model. -/

open Real MeasureTheory

namespace YM.MK

/-- Wilson weight. -/
noncomputable def wil (β : ℝ) : Q → ℝ := fun q => Real.exp (β * q.re)

/-- Iterates of the Migdal–Kadanoff step. -/
noncomputable def F (β : ℝ) : ℕ → Q → ℝ
  | 0 => wil β
  | n + 1 => T haarG (F β n)

/-- The bound on the stiffness. -/
noncomputable def Jseq (β : ℝ) : ℕ → ℝ
  | 0 => β
  | n + 1 => Jseq β n - Jseq β n / (12 + 6 * Jseq β n)

lemma adm_wil (β : ℝ) : Adm (wil β) := by
  refine ⟨?_, fun q _ => Real.exp_pos _, fun p q _ _ h => by unfold wil; rw [h]⟩
  have e : (fun q : Q => q.re) = al 1 := by funext q; rw [al_one]
  have c : ContDiff ℝ 2 (fun q : Q => q.re) := by rw [e]; exact contDiff_al 1
  exact (contDiff_const.mul c).exp

lemma stiff_wil {β : ℝ} (hβ : 0 ≤ β) : Stiff (wil β) β := by
  intro V X hV hX
  have e : (fun t => Real.log (wil β (V * rot X t)))
      = fun t => β * V.re * Real.cos t + β * (V * X).re * Real.sin t := by
    funext t
    unfold wil
    rw [Real.log_exp, mul_rot_re]; ring
  have d : deriv (fun t => β * V.re * Real.cos t + β * (V * X).re * Real.sin t)
      = fun t => β * V.re * (-Real.sin t) + β * (V * X).re * Real.cos t := by
    funext t
    exact (((Real.hasDerivAt_cos t).const_mul _).add
      ((Real.hasDerivAt_sin t).const_mul _)).deriv
  have d2 := ((((Real.hasDerivAt_sin 0).neg).const_mul (β * V.re)).add
    ((Real.hasDerivAt_cos 0).const_mul (β * (V * X).re))).deriv
  unfold Hs
  rw [e, d]
  change -deriv ((fun t => β * V.re * (-Real.sin) t) + fun t => β * (V * X).re * Real.cos t) 0 ≤ β
  rw [d2]
  have h := re_sq_add_le hV hX
  have h1 : V.re ≤ 1 := by nlinarith [sq_nonneg (V * X).re, sq_nonneg (V.re - 1)]
  have := mul_le_mul_of_nonneg_left h1 hβ
  simp
  linarith

lemma Jseq_nonneg {β : ℝ} (hβ : 0 ≤ β) : ∀ n, 0 ≤ Jseq β n
  | 0 => hβ
  | n + 1 => by
    have ih := Jseq_nonneg hβ n
    have : Jseq β n / (12 + 6 * Jseq β n) ≤ Jseq β n := div_le_self ih (by linarith)
    show 0 ≤ Jseq β n - _
    linarith

lemma adm_F (β : ℝ) : ∀ n, Adm (F β n)
  | 0 => adm_wil β
  | n + 1 => adm_step haarG (convFacts_proved haarG) (adm_F β n)

/-- (i) The stiffness after `n` steps. -/
theorem stiff_iterate {β : ℝ} (hβ : 0 ≤ β) : ∀ n, Stiff (F β n) (Jseq β n)
  | 0 => stiff_wil hβ
  | n + 1 => haar_stiff_step (adm_F β n) (Jseq_nonneg hβ n) (stiff_iterate hβ n)

lemma Jseq_step_le {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) : Jseq β (n + 1) ≤ Jseq β n := by
  have ih := Jseq_nonneg hβ n
  have : 0 ≤ Jseq β n / (12 + 6 * Jseq β n) := div_nonneg ih (by linarith)
  show Jseq β n - _ ≤ _
  linarith

lemma Jseq_le_max {β : ℝ} (hβ : 0 ≤ β) : ∀ n : ℕ, Jseq β n ≤ max 1 (β - n / 18)
  | 0 => by
    show β ≤ _
    simp
  | n + 1 => by
    have ih := Jseq_le_max hβ n
    rcases le_total (Jseq β n) 1 with h | h
    · exact (Jseq_step_le hβ n).trans (h.trans (le_max_left _ _))
    · have d : 1 / 18 ≤ Jseq β n / (12 + 6 * Jseq β n) := by
        rw [div_le_div_iff₀ (by norm_num) (by linarith)]; linarith
      have s : Jseq β (n + 1) ≤ Jseq β n - 1 / 18 := by
        show Jseq β n - _ ≤ _
        linarith
      rcases le_max_iff.1 ih with h1 | h1
      · exact le_max_of_le_left (by linarith)
      · refine le_max_of_le_right ?_
        push_cast
        linarith

lemma Jseq_geom {β : ℝ} (hβ : 0 ≤ β) {m : ℕ} (hm : Jseq β m ≤ 1) :
    ∀ k : ℕ, Jseq β (m + k) ≤ (17 / 18) ^ k
  | 0 => by simpa using hm
  | k + 1 => by
    have ih := Jseq_geom hβ hm k
    have h0 := Jseq_nonneg hβ (m + k)
    have h1 : Jseq β (m + k) ≤ 1 := ih.trans (pow_le_one₀ (by norm_num) (by norm_num))
    have d : Jseq β (m + k) / 18 ≤ Jseq β (m + k) / (12 + 6 * Jseq β (m + k)) :=
      div_le_div_of_nonneg_left h0 (by linarith) (by linarith)
    have s : Jseq β (m + (k + 1)) ≤ 17 / 18 * Jseq β (m + k) := by
      show Jseq β (m + k) - Jseq β (m + k) / (12 + 6 * Jseq β (m + k)) ≤ _
      linarith
    rw [pow_succ']
    exact s.trans (mul_le_mul_of_nonneg_left ih (by norm_num))

/-- The number of steps after which the weight is close to `1`. -/
noncomputable def nstar (β : ℝ) : ℕ := ⌈18 * β⌉₊ + 140

lemma Jseq_small {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : nstar β ≤ n) : Jseq β n ≤ 1 / 2000 := by
  set m := ⌈18 * β⌉₊ with hm
  have h1 : Jseq β m ≤ 1 := by
    refine (Jseq_le_max hβ m).trans (max_le le_rfl ?_)
    have := Nat.le_ceil (18 * β)
    rw [← hm] at this
    linarith
  obtain ⟨k, rfl⟩ : ∃ k, n = m + k := ⟨n - m, by unfold nstar at hn; omega⟩
  have hk : 140 ≤ k := by unfold nstar at hn; omega
  refine (Jseq_geom hβ h1 k).trans ?_
  refine (pow_le_pow_of_le_one (by norm_num) (by norm_num) hk).trans ?_
  norm_num

/-- (ii) After `⌈18β⌉ + 140` steps the weight is within `1/100` of `1`. -/
theorem enters {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : nstar β ≤ n) {U : Q} (hU : ‖U‖ = 1) :
    |F β n U - 1| ≤ 1 / 100 := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by unfold nstar at hn; omega⟩
  exact near_one (adm_F β (m + 1)) (Jseq_nonneg hβ _) (Jseq_small hβ hn) (stiff_iterate hβ _)
    (integral_T (adm_F β m)) hU

/-- Doubly exponential convergence after `nstar β`. -/
lemma decay {β : ℝ} (hβ : 0 ≤ β) : ∀ k : ℕ, ∀ U : Q, ‖U‖ = 1 →
    |F β (nstar β + 1 + k) U - 1| ≤ (1 / 100) ^ (4 ^ k) / 100
  | 0 => by
    intro U hU
    have h := contract (adm_F β (nstar β)) (ε := 1 / 100) (by norm_num) le_rfl
      (fun q hq => enters hβ le_rfl hq) hU
    refine h.trans ?_
    norm_num
  | k + 1 => by
    intro U hU
    have ih := decay hβ k
    set c : ℝ := (1 / 100) ^ (4 ^ k) with hc
    have c0 : 0 ≤ c := by positivity
    have c1 : c ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
    have h := contract (adm_F β (nstar β + 1 + k)) (ε := c / 100) (by positivity)
      (by linarith) ih hU
    refine h.trans ?_
    have e : ((1 : ℝ) / 100) ^ (4 ^ (k + 1)) = c ^ 4 := by
      rw [hc, ← pow_mul, pow_succ]
    rw [e, show 10 * (c / 100) = c / 10 by ring, div_pow]
    have : 0 ≤ c ^ 4 := by positivity
    exact div_le_div_of_nonneg_left this (by norm_num) (by norm_num)

/-- The rate: an explicit positive number. -/
noncomputable def sigma (β : ℝ) : ℝ := Real.log 100 / 4 ^ (nstar β + 1)

lemma sigma_pos (β : ℝ) : 0 < sigma β :=
  div_pos (Real.log_pos (by norm_num)) (by positivity)

/-- (iii) Area law: for loops of side `2^n`, area `4^n`, at every coupling. -/
theorem confinement_explicit {β : ℝ} (hβ : 0 ≤ β) {n : ℕ} (hn : nstar β + 1 ≤ n) {U : Q}
    (hU : ‖U‖ = 1) : |F β n U - 1| ≤ Real.exp (-sigma β * 4 ^ n) := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hn
  refine (decay hβ k U hU).trans ?_
  have e : Real.exp (-sigma β * 4 ^ (nstar β + 1 + k)) = (1 / 100) ^ (4 ^ k) := by
    have a : -sigma β * 4 ^ (nstar β + 1 + k) = ((4 ^ k : ℕ) : ℝ) * -Real.log 100 := by
      unfold sigma
      rw [pow_add (4 : ℝ) (nstar β + 1) k]
      push_cast
      field_simp
    rw [a, Real.exp_nat_mul, Real.exp_neg, Real.exp_log (by norm_num), one_div]
  rw [e]
  exact div_le_self (by positivity) (by norm_num)

theorem confinement (β : ℝ) (hβ : 0 ≤ β) : ∃ σ : ℝ, 0 < σ ∧ ∃ n₀ : ℕ, ∀ n ≥ n₀,
    ∀ U : Q, ‖U‖ = 1 → |F β n U - 1| ≤ Real.exp (-σ * 4 ^ n) :=
  ⟨sigma β, sigma_pos β, nstar β + 1, fun _ hn _ hU => confinement_explicit hβ hn hU⟩

/-- The coefficient of the fundamental representation obeys the area law. -/
theorem fundamental_area_law (β : ℝ) (hβ : 0 ≤ β) : ∃ σ : ℝ, 0 < σ ∧ ∃ n₀ : ℕ, ∀ n ≥ n₀,
    |∫ V : G, (V : Q).re * F β n V ∂haarG| ≤ Real.exp (-σ * 4 ^ n) := by
  refine ⟨sigma β, sigma_pos β, nstar β + 1, fun n hn => ?_⟩
  have cre : Continuous (fun V : G => (V : Q).re) :=
    Quaternion.continuous_re.comp continuous_subtype_val
  have cF : Continuous (fun V : G => F β n V) := cont_sph (adm_F β n).smooth.continuous
  have zre : ∫ V : G, (V : Q).re ∂haarG = 0 := by
    let m : G := ⟨-1, by simp⟩
    have h := integral_mul_left_eq_self (μ := haarG) (fun V : G => (V : Q).re) m
    have e : ∀ V : G, ((m * V : G) : Q).re = -(V : Q).re := by
      intro V
      show ((-1 : Q) * V).re = _
      rw [neg_one_mul, Quaternion.re_neg]
    simp_rw [e] at h
    rw [integral_neg] at h
    linarith
  have i1 : Integrable (fun V : G => (V : Q).re * (F β n V - 1)) haarG :=
    integrable_of_cont haarG (cre.mul (cF.sub continuous_const))
  have e : ∫ V : G, (V : Q).re * F β n V ∂haarG
      = ∫ V : G, (V : Q).re * (F β n V - 1) ∂haarG := by
    have e2 : ∀ V : G, (V : Q).re * F β n V
        = (V : Q).re * (F β n V - 1) + (V : Q).re := by intro V; ring
    rw [integral_congr_ae (Filter.Eventually.of_forall e2),
      integral_add i1 (integrable_of_cont haarG cre), zre, add_zero]
  rw [e, ← Real.norm_eq_abs]
  have h := norm_integral_le_of_norm_le_const (μ := haarG)
    (f := fun V : G => (V : Q).re * (F β n V - 1)) (C := Real.exp (-sigma β * 4 ^ n))
    (Filter.Eventually.of_forall fun V => by
      rw [Real.norm_eq_abs, abs_mul]
      have h1 : |(V : Q).re| ≤ 1 := by
        have h := (norm_one_iff (V : Q)).1 (norm_coe V)
        refine (pow_le_one_iff_of_nonneg (abs_nonneg _) two_ne_zero).1 ?_
        rw [sq_abs]
        nlinarith [sq_nonneg (V : Q).imI, sq_nonneg (V : Q).imJ, sq_nonneg (V : Q).imK]
      have h2 := confinement_explicit hβ hn (norm_coe V)
      simpa using mul_le_mul h1 h2 (abs_nonneg _) zero_le_one)
  simpa using h

#print axioms stiff_iterate
#print axioms enters
#print axioms confinement_explicit
#print axioms confinement
#print axioms fundamental_area_law

end YM.MK
