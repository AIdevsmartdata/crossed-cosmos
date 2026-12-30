import NuitCoupeDoublet

/-! A fixed upper bound on the twist ratio in two boxes suffices.
Their common long side pN determines explicit rates for both the
splitting at width 9N and the asymptotic tension. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Sectors
set_option maxHeartbeats 650000

variable {S : Sectors} {N p M t : ℕ} {σ : ℝ}

lemma odds_le_one (hm : 1 ≤ M) (ht : 1 ≤ t) (h : S.R M t ≤ 1/3) :
    S.odds M t ≤ 1 := by
  have he := S.even.Y_pos hm ht
  have ho := S.odd.Y_pos hm ht
  rw [R,Z,div_le_iff₀ (add_pos he ho)] at h
  have hy : S.even.Y M t ≤ 2 * S.odd.Y M t := by linarith only [h]
  have hl := Real.log_le_log he hy
  rw [Real.log_mul (by norm_num) ho.ne'] at hl
  unfold odds
  linarith only [hl,Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 2)]

theorem Doublet.two_bounds (hd : S.Doublet N σ) (hn : 1 ≤ N) (hp : 9 ≤ p)
    (h9 : S.R (9*N) (p*N) ≤ 1/3) (hs : S.R (p*N) (p*N) ≤ 1/3) :
    (N:ℝ) * S.gap (9*N) ≤ 2 / (p:ℝ) ∧ (N:ℝ)^2 * σ ≤ 2 / (p:ℝ)^2 := by
  have h9n : 1 ≤ 9*N := by omega
  have hw : 9*N ≤ p*N := Nat.mul_le_mul_right _ hp
  have ht := h9n.trans hw
  have ht' : 0 < ((p*N:ℕ):ℝ) := by exact_mod_cast ht
  have hp' : (0:ℝ) < p := by exact_mod_cast (show 0 < p by omega)
  have he : Real.exp (-(1.51/(N:ℝ))*((p*N:ℕ):ℝ)) ≤ 1 :=
    Real.exp_le_one_iff.mpr (mul_nonpos_of_nonpos_of_nonneg
      (neg_nonpos.mpr (by positivity)) ht'.le)
  have ha := hd.2.2.1
  constructor
  · have hb := (abs_le.mp (ha.2.1 (9*N) (p*N) le_rfl hw)).1
    have hc : ((p*N:ℕ):ℝ) * S.gap (9*N) ≤ 2 := by
      linarith only [hb,he,odds_le_one h9n ht h9]
    rw [Nat.cast_mul] at hc
    exact (le_div_iff₀ hp').mpr (by linarith only [hc])
  · have hb := (ha.2.2 (p*N) (p*N) (by simpa using hw)).2
    simp only [min_self,max_self] at hb
    have hu : ((p*N:ℕ):ℝ) / (3*((p*N:ℕ):ℝ)) = 1/3 := by field_simp
    rw [hu] at hb
    have hc : σ * ((p*N:ℕ):ℝ) * ((p*N:ℕ):ℝ) ≤ 2 := by
      linarith only [(abs_le.mp hb).1,he,odds_le_one ht ht hs]
    rw [Nat.cast_mul] at hc
    exact (le_div_iff₀ (sq_pos_of_pos hp')).mpr (by linarith only [hc])

theorem Doublet.two_tests (ε : ℝ) (hε : 0 < ε) :
    ∃ p : ℕ, 9 ≤ p ∧ ∃ η : ℝ, 0 < η ∧
      ∀ {S : Sectors} {N : ℕ} {σ : ℝ}, 1 ≤ N → S.Doublet N σ →
        S.R (9*N) (p*N) ≤ η → S.R (p*N) (p*N) ≤ η →
        (N:ℝ)^2 * σ + (N:ℝ) * S.gap (9*N) ≤ ε := by
  obtain ⟨p,hp⟩ := exists_nat_gt (max 9 (4 / ε))
  obtain ⟨hw,hd⟩ := max_lt_iff.mp hp
  have hp9 : 9 ≤ p := by exact_mod_cast hw.le
  have hpos : (0:ℝ) < p := by linarith
  refine ⟨p,hp9,1/3,by norm_num,?_⟩
  intro S N σ hn hs hl hr
  obtain ⟨hg,ht⟩ := hs.two_bounds hn hp9 hl hr
  have hy : 2 / (p:ℝ)^2 ≤ 2 / (p:ℝ) :=
    div_le_div_of_nonneg_left (by norm_num) hpos (by nlinarith only [hw])
  have hz : 4 / (p:ℝ) ≤ ε := (div_le_iff₀ hpos).mpr (by
    linarith only [(div_lt_iff₀ hε).mp hd])
  refine (add_le_add (ht.trans hy) hg).trans ?_
  rw [← add_div,show (2:ℝ)+2=4 by norm_num]
  exact hz

#print axioms Doublet.two_bounds
#print axioms Doublet.two_tests
end Tension.Sectors
