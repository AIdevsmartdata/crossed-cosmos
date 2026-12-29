import YM.Copies.L7.Vide.Formes

/-!
# The proof of the statement `IsolatedVacuum.SmallActionLandauGauge`

The statement is in `StatementVide.lean`, which depends on Mathlib only.
-/

open Quaternion Finset

noncomputable section

namespace IsolatedVacuum

variable {N n₃ n₄ : ℕ} [NeZero N] [NeZero n₃] [NeZero n₄]

/-! ### Uniqueness -/

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
/-- A function which is multiplied by the signs `σ` along a line. -/
lemma line_sign {h : Site N n₃ n₄ → ℍ[ℝ]} {σ : Site N n₃ n₄ → ℝ} (i : Fin 4)
    (hh : ∀ x, σ x • h (x + step i) = h x) (m : ℕ) :
    h 0 = (∏ k ∈ range m, σ (k • step i)) • h (m • step i) := by
  induction m with
  | zero => simp
  | succ m ih => rw [prod_range_succ, mul_smul, succ_nsmul, hh, ← ih]

omit [NeZero N] [NeZero n₃] [NeZero n₄] in
lemma unit_eq_of_mul {z w : ℤˣ} (h : (((z * w : ℤˣ) : ℤ) : ℝ) = 1) : w = z := by
  rcases Int.units_eq_one_or z with h1 | h1 <;> rcases Int.units_eq_one_or w with h2 | h2 <;>
    rw [h1, h2] at h ⊢ <;> norm_num at h

theorem unique_form (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) {U : Field N n₃ n₄} (hU : IsSU2 U)
    {z₃ z₄ w₃ w₄ : ℤˣ} {g g' : Site N n₃ n₄ → ℍ[ℝ]} {a a' : Field N n₃ n₄}
    (F : LandauForm U z₃ z₄ g a) (F' : LandauForm U w₃ w₄ g' a')
    (hs : ∑ x, ∑ μ, ‖a x μ‖ ^ 4 < 1 / 10 ^ 8) (hs' : ∑ x, ∑ μ, ‖a' x μ‖ ^ 4 < 1 / 10 ^ 8) :
    w₃ = z₃ ∧ w₄ = z₄ ∧ a' = a ∧ (g' = g ∨ g' = -g) := by
  have p1 := phi_le h₃ h₄ hU F hs (w₃ := w₃) (w₄ := w₄) F'.gauge
  have p2 := phi_le h₃ h₄ hU F' hs' (w₃ := z₃) (w₄ := z₄) F.gauge
  obtain ⟨h, hh⟩ : ∃ h : Site N n₃ n₄ → ℍ[ℝ], h = fun x => g' x * star (g x) := ⟨_, rfl⟩
  have hhx : ∀ x, g' x * star (g x) = h x := fun x => by rw [hh]
  simp only [hhx] at p1
  have nn : ∀ (f : Fin 4 → Site N n₃ n₄ → ℍ[ℝ]), 0 ≤ ∑ i, ∑ x, ‖f i x‖ ^ 2 := fun f =>
    sum_nonneg fun i _ => sum_nonneg fun x _ => sq_nonneg _
  have p2' := (mul_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2) (nn _)).trans p2
  have zero : ∑ i, ∑ x, ‖(vac z₃ z₄).sh (sig z₃ z₄ w₃ w₄) h i x - h x‖ ^ 2 = 0 :=
    le_antisymm (by linarith) (nn fun i x => (vac z₃ z₄).sh (sig z₃ z₄ w₃ w₄) h i x - h x)
  have eq : ∀ i x, (vac z₃ z₄).sh (sig z₃ z₄ w₃ w₄) h i x = h x := by
    intro i x
    have h1 := (sum_eq_zero_iff_of_nonneg (fun i _ => sum_nonneg fun x _ => sq_nonneg _)).1 zero i
      (mem_univ i)
    have h2 := (sum_eq_zero_iff_of_nonneg (fun x _ => sq_nonneg _)).1 h1 x (mem_univ x)
    exact sub_eq_zero.1 (norm_eq_zero.1 (pow_eq_zero_iff (n := 2) (by norm_num) |>.1 h2))
  have eq' : ∀ i x, sig z₃ z₄ w₃ w₄ i x • (vacuum z₃ z₄ x i * h (x + step i) *
      star (vacuum z₃ z₄ x i)) = h x := eq
  have nh : ∀ x, ‖h x‖ = 1 := fun x => by
    rw [← hhx, norm_mul, Quaternion.norm_star, F.gauge, F'.gauge, one_mul]
  have nV := vacuum_su2 (N := N) (n₃ := n₃) (n₄ := n₄) z₃ z₄
  -- the imaginary part of the transition function is zero
  obtain ⟨v, hv⟩ : ∃ v : Site N n₃ n₄ → ℍ[ℝ], v = fun x => (h x).im := ⟨_, rfl⟩
  have eqv : ∀ i x, sig z₃ z₄ w₃ w₄ i x • (vacuum z₃ z₄ x i * v (x + step i) *
      star (vacuum z₃ z₄ x i)) = v x := by
    intro i x
    rw [hv]
    simp only
    rw [← Vide.im_conj (nV x i), ← Vide.im_smul', eq']
  have d0 : ∀ i, (∀ x : Site N n₃ n₄, sig z₃ z₄ w₃ w₄ i x = 1) → Vide.nsq ((vac z₃ z₄).D₁ i v) ≤ 0 := by
    intro i hi
    refine le_of_eq (sum_eq_zero fun x _ => ?_)
    have h1 := eqv i x
    rw [hi, one_smul] at h1
    have h2 : (vac z₃ z₄).D₁ i v x = vacuum z₃ z₄ x i * v (x + step i) *
        star (vacuum z₃ z₄ x i) - v x := rfl
    rw [h2, h1, sub_self, norm_zero]
    norm_num
  have d2 : ∀ i, ∑ x, (‖v (x + step i)‖ - ‖v x‖) ^ 2 ≤ 0 := by
    intro i
    refine le_of_eq (sum_eq_zero fun x _ => ?_)
    have h1 := congrArg norm (eqv i x)
    rw [norm_smul, Vide.Data.norm_sign (sig_sq z₃ z₄ w₃ w₄ i x), Vide.norm_conj (nV x i),
      one_mul] at h1
    rw [h1, sub_self]
    norm_num
  have P := (Vide.Data.poincare_flat (vac_flat z₃ z₄) (vac_closed z₃ z₄ h₃ h₄)
    (v := v) (fun x => by rw [hv]; simp) (d0 0 (sig_zero z₃ z₄ w₃ w₄)) (d0 1 (sig_one z₃ z₄ w₃ w₄))
    (d2 2) (d2 3)).2
  rw [add_zero, mul_zero] at P
  have v0 : ∀ x, (h x).im = 0 := by
    intro x
    have h1 : ‖v x‖ ^ 2 ≤ Vide.nsq v :=
      single_le_sum (f := fun x => ‖v x‖ ^ 2) (fun x _ => sq_nonneg _) (mem_univ x)
    have h2 : ‖v x‖ ^ 2 = 0 := le_antisymm (h1.trans P) (sq_nonneg _)
    have h3 := norm_eq_zero.1 (pow_eq_zero_iff (n := 2) (by norm_num) |>.1 h2)
    rw [hv] at h3
    exact h3
  have hreal : ∀ x, h x = ((h x).re : ℍ[ℝ]) := by
    intro x
    have h1 := Quaternion.re_add_im (h x)
    rw [v0, add_zero] at h1
    exact h1.symm
  have step_eq : ∀ i x, sig z₃ z₄ w₃ w₄ i x • h (x + step i) = h x := by
    intro i x
    have h1 := eq' i x
    rw [hreal (x + step i), ← Quaternion.coe_commutes, mul_assoc, Vide.mul_star_of_unit (nV x i),
      mul_one] at h1
    rw [hreal (x + step i)]
    exact h1
  have h0 : h 0 ≠ 0 := by
    intro h1
    have h2 := nh 0
    rw [h1, norm_zero] at h2
    exact zero_ne_one h2
  -- the signs across the seams are equal
  have e3 : w₃ = z₃ := by
    have h1 := line_sign 2 (step_eq 2) n₃
    have h2 : n₃ • (step 2 : Site N n₃ n₄) = 0 := (vac_closed z₃ z₄ h₃ h₄).per2
    have h3 : ∏ k ∈ range n₃, sig z₃ z₄ w₃ w₄ 2 (k • step 2 : Site N n₃ n₄) =
        (((z₃ * w₃ : ℤˣ) : ℤ) : ℝ) := by
      have h4 := prod_range_zmod n₃ (fun z => if z = -1 then (((z₃ * w₃ : ℤˣ) : ℤ) : ℝ) else 1) 0
      rw [prod_ite_eq' univ (-1 : ZMod n₃), if_pos (mem_univ _)] at h4
      rw [← h4]
      refine prod_congr rfl fun k _ => ?_
      rw [sig_two]
      simp [step]
    rw [h2, h3] at h1
    have h5 : ((((z₃ * w₃ : ℤˣ) : ℤ) : ℝ) - 1) • h 0 = 0 := by
      rw [sub_smul, one_smul, ← h1, sub_self]
    exact unit_eq_of_mul (sub_eq_zero.1 ((smul_eq_zero.1 h5).resolve_right h0))
  have e4 : w₄ = z₄ := by
    have h1 := line_sign 3 (step_eq 3) n₄
    have h2 : n₄ • (step 3 : Site N n₃ n₄) = 0 := (vac_closed z₃ z₄ h₃ h₄).per3
    have h3 : ∏ k ∈ range n₄, sig z₃ z₄ w₃ w₄ 3 (k • step 3 : Site N n₃ n₄) =
        (((z₄ * w₄ : ℤˣ) : ℤ) : ℝ) := by
      have h4 := prod_range_zmod n₄ (fun z => if z = -1 then (((z₄ * w₄ : ℤˣ) : ℤ) : ℝ) else 1) 0
      rw [prod_ite_eq' univ (-1 : ZMod n₄), if_pos (mem_univ _)] at h4
      rw [← h4]
      refine prod_congr rfl fun k _ => ?_
      rw [sig_three]
      simp [step]
    rw [h2, h3] at h1
    have h5 : ((((z₄ * w₄ : ℤˣ) : ℤ) : ℝ) - 1) • h 0 = 0 := by
      rw [sub_smul, one_smul, ← h1, sub_self]
    exact unit_eq_of_mul (sub_eq_zero.1 ((smul_eq_zero.1 h5).resolve_right h0))
  subst e3 e4
  -- the transition function is constant
  have sone : ∀ i (x : Site N n₃ n₄), sig w₃ w₄ w₃ w₄ i x = 1 := by
    intro i x
    have q : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by omega
    rcases q with q | q | q | q <;> rw [q]
    · exact sig_zero _ _ _ _ _
    · exact sig_one _ _ _ _ _
    · rw [sig_two, Int.units_mul_self]; simp
    · rw [sig_three, Int.units_mul_self]; simp
  have hconst : ∀ x, h x = h 0 := by
    refine generate (fun x => h x = h 0) rfl fun x i hx => ?_
    have h1 := step_eq i x
    rw [sone, one_smul] at h1
    rw [h1, hx]
  have hpm : h 0 = 1 ∨ h 0 = -1 := by
    have n := Vide.normsq_re_im (h 0)
    rw [nh, v0, norm_zero] at n
    have : (h 0).re = 1 ∨ (h 0).re = -1 := mul_self_eq_one_iff.1 (by linarith)
    rcases this with h1 | h1
    · left; rw [hreal 0, h1]; simp
    · right; rw [hreal 0, h1]; simp
  have hgg : ∀ x, g' x = h 0 * g x := by
    intro x
    rw [← hconst x, ← hhx, mul_assoc, Vide.star_mul_of_unit (F.gauge x), mul_one]
  have hg : g' = g ∨ g' = -g := by
    rcases hpm with h1 | h1
    · left; funext x; rw [hgg, h1, one_mul]
    · right; funext x; rw [hgg, h1, neg_one_mul]; rfl
  refine ⟨rfl, rfl, ?_, hg⟩
  funext x i
  rw [← form_im F i x, ← form_im F' i x]
  rcases hg with h1 | h1
  · rw [h1]
  · rw [h1]
    congr 1
    simp only [Vide.Data.rel, Pi.neg_apply, neg_mul, star_neg, mul_neg, neg_neg]

/-! ### The statement -/

/-- **Statement 2 is proved.** -/
theorem small_action_landau_gauge : SmallActionLandauGauge := by
  intro N n₃ n₄ _ _ _ h₃ h₄ s U hU hS
  have hs : s = 0 := by
    by_contra hne
    have h1 : s = 1 := by omega
    subst h1
    have h2 := second_flux h₃ h₄ U hU
    norm_num at h2 hS
    linarith
  subst hs
  refine ⟨rfl, ?_⟩
  obtain ⟨⟨z₃, z₄⟩, g, hg, hr, hq, hd⟩ := good_of_small h₃ h₄ U hU hS
  have F := form_of_rel hU hg hr hd
  have ap := Vide.Data.a_priori_rel (vac_flat z₃ z₄) (vac_closed z₃ z₄ h₃ h₄) hg hU hr hd hq.le
  have hact : Vide.act (vac z₃ z₄).e (vac z₃ z₄).ζ U = action 0 U := (action_eq 0 U).symm
  rw [hact] at ap
  have en := Vide.Data.form_energy (vac_flat z₃ z₄) hd
  refine ⟨z₃, z₄, g, _, F, ?_, ?_, ?_, ?_⟩
  · refine le_trans (le_of_eq ?_) ap.2.1
    rw [← en, sum_comm, Fin.sum_univ_four]
    have c : ∀ μ : Fin 4, ∑ x, ∑ ν, ‖vacuum z₃ z₄ x ν * ((vac z₃ z₄).rel g U μ (x + step ν)).im *
        star (vacuum z₃ z₄ x ν) - ((vac z₃ z₄).rel g U μ x).im‖ ^ 2 =
        (vac z₃ z₄).E (fun x => ((vac z₃ z₄).rel g U μ x).im) := by
      intro μ
      rw [sum_comm, Fin.sum_univ_four]
      rfl
    rw [c, c, c, c]
  · rw [sum_comm]; exact ap.2.2.1
  · rw [sum_comm]; exact ap.2.2.2
  · intro w₃ w₄ g' a' F' hs'
    refine unique_form h₃ h₄ hU F F' ?_ hs'
    rw [sum_comm]; exact hq

/-- **The fields of action zero** are exactly the gauge transforms of the four flat fields. -/
theorem action_eq_zero_iff (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) (U : Field N n₃ n₄) (hU : IsSU2 U) :
    action 0 U = 0 ↔ ∃ (z₃ z₄ : ℤˣ) (g : Site N n₃ n₄ → ℍ[ℝ]), (∀ x, ‖g x‖ = 1) ∧
      ∀ x μ, g x * U x μ * star (g (x + step μ)) = vacuum z₃ z₄ x μ := by
  constructor
  · intro h0
    obtain ⟨-, z₃, z₄, g, a, F, -, h2, -⟩ :=
      small_action_landau_gauge N n₃ n₄ h₃ h₄ 0 U hU (by rw [h0]; norm_num)
    rw [h0, mul_zero] at h2
    refine ⟨z₃, z₄, g, F.gauge, fun x μ => ?_⟩
    have a0 : a x μ = 0 := by
      have p : ∀ x, 0 ≤ ∑ μ, ‖a x μ‖ ^ 2 := fun x => sum_nonneg fun μ _ => sq_nonneg _
      have h3 := (sum_eq_zero_iff_of_nonneg (fun x _ => p x)).1
        (le_antisymm h2 (sum_nonneg fun x _ => p x)) x (mem_univ x)
      have h4 := (sum_eq_zero_iff_of_nonneg (fun μ _ => sq_nonneg _)).1 h3 μ (mem_univ μ)
      exact norm_eq_zero.1 (pow_eq_zero_iff (n := 2) (by norm_num) |>.1 h4)
    rw [F.field x μ, a0]
    simp
  · rintro ⟨z₃, z₄, g, hg, h⟩
    have e : Vide.Data.gt step g U = vacuum z₃ z₄ := by
      funext x μ; exact h x μ
    rw [action_eq, ← Vide.Data.act_gauge _ _ hg U, e, ← action_eq]
    exact vacuum_action z₃ z₄

/-- **The critical points of small action** are gauge transforms of the four flat fields. -/
theorem critical_is_vacuum (h₃ : N ≤ n₃) (h₄ : N ≤ n₄) (s : Fin 2) (U : Field N n₃ n₄)
    (hU : IsSU2 U) (hc : IsCritical s U) (hs : action s U ≤ 1 / 10 ^ 4) :
    s = 0 ∧ ∃ (z₃ z₄ : ℤˣ) (g : Site N n₃ n₄ → ℍ[ℝ]), (∀ x, ‖g x‖ = 1) ∧
      ∀ x μ, g x * U x μ * star (g (x + step μ)) = vacuum z₃ z₄ x μ := by
  obtain ⟨h0, h1⟩ := critical_small h₃ h₄ s U hU hc hs
  subst h1
  exact ⟨rfl, (action_eq_zero_iff h₃ h₄ U hU).1 h0⟩

end IsolatedVacuum

#print axioms IsolatedVacuum.small_action_landau_gauge
#print axioms IsolatedVacuum.critical_is_vacuum
