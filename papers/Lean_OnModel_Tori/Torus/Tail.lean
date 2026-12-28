import Torus.Codes

/-!
Union bound over codes: the connection probability is at most `(1/2)^m` as soon as the distance
is at least `N (11 m + 10)`; then the exponential form.
-/

namespace OAI

noncomputable section
open scoped BigOperators Classical
namespace ClassicalON.Torus

def connectionProbability {L₁ L₂ : ℕ} [NeZero L₁] [NeZero L₂] (b : TorusEdge L₁ L₂ → ℝ)
    (x y : TorusSite L₁ L₂) : ℝ :=
  freeBondMean edgeStart edgeEnd b
    (fun η => if bondConnected edgeStart edgeEnd η x y then 1 else 0)

theorem connectionProbability_le_one {L₁ L₂ : ℕ} [NeZero L₁] [NeZero L₂]
    (b : TorusEdge L₁ L₂ → ℝ) (hb : ∀ e, 0 ≤ b e) (x y : TorusSite L₁ L₂) :
    connectionProbability b x y ≤ 1 := by
  unfold connectionProbability
  calc
    _ ≤ freeBondMean edgeStart edgeEnd b (fun _ => 1) := by
      apply freeBondMean_mono _ _ _ hb
      intro η
      split_ifs <;> norm_num
    _ = 1 := freeBondMean_one _ _ _

def codeEvent {L₁ L₂ : ℕ} (N : ℕ) (z : TorusSite L₁ L₂) {m : ℕ} (c : ChainCode m)
    (η : TorusEdge L₁ L₂ → Bool) : ℝ :=
  ∏ i, ringIndicator edgeStart edgeEnd (radius (chainSite N z c i)) N η

theorem codeEvent_nonneg {L₁ L₂ : ℕ} (N : ℕ) (z : TorusSite L₁ L₂) {m : ℕ} (c : ChainCode m)
    (η : TorusEdge L₁ L₂ → Bool) : 0 ≤ codeEvent N z c η :=
  Finset.prod_nonneg (fun _ _ => ringIndicator_nonneg _ _ _ _ _)

theorem connection_le_codeSum {L₁ L₂ : ℕ} [NeZero L₁] [NeZero L₂] (b : TorusEdge L₁ L₂ → ℝ)
    (hb : ∀ e, 0 ≤ b e) (x y : TorusSite L₁ L₂) (N : ℕ) (hN : 0 < N) (m : ℕ)
    (hfar : (N:ℤ)*(11*m + 10) ≤ radius x y) :
    connectionProbability b x y ≤ ∑ c : SpreadCode N (netPoint N x) m,
      freeBondMean edgeStart edgeEnd b (codeEvent N (netPoint N x) c.val) := by
  rw [← freeBondMean_sum]
  apply freeBondMean_mono _ _ _ hb
  intro η
  split_ifs with hxy
  · obtain ⟨c, hc⟩ := connected_code_crossings N hN η x y m hfar hxy
    have he : codeEvent N (netPoint N x) c.val η = 1 := by
      unfold codeEvent
      simp only [hc, Finset.prod_const_one]
    rw [← he]
    exact Finset.single_le_sum (f := fun c : SpreadCode N (netPoint N x) m =>
      codeEvent N (netPoint N x) c.val η) (fun c _ => codeEvent_nonneg _ _ c.val η)
      (Finset.mem_univ c)
  · exact Finset.sum_nonneg (fun c _ => codeEvent_nonneg _ _ c.val η)

theorem connection_geometric_tail (β : ℝ) (hβ : 0 ≤ β) :
    ∃ N : ℕ, 0 < N ∧ ∀ (L₁ L₂ : ℕ) [NeZero L₁] [NeZero L₂], 4*N + 2 ≤ L₁ → 4*N + 2 ≤ L₂ →
      ∀ b : TorusEdge L₁ L₂ → ℝ, (∀ e, 0 ≤ b e ∧ b e ≤ β) →
      ∀ (x y : TorusSite L₁ L₂) (m : ℕ), (N:ℤ)*(11*m + 10) ≤ radius x y →
        connectionProbability b x y ≤ (1/2:ℝ)^m := by
  let ε : ℝ := (1/2)/5625
  have hε : 0 < ε := by positivity
  have hε1 : ε ≤ 1 := by norm_num [ε]
  obtain ⟨N, hN, hs⟩ := torus_ring_small β hβ ε hε
  refine ⟨N, hN, ?_⟩
  intro L₁ L₂ _ _ h₁ h₂ b hb x y m hfar
  apply le_trans (connection_le_codeSum b (fun e => (hb e).1) x y N hN m hfar)
  calc
    _ ≤ ∑ _c : SpreadCode N (netPoint N x) m, ε^m := by
      apply Finset.sum_le_sum
      intro c _
      have h := rings_small edgeStart edgeEnd b (fun e => (hb e).1) (N := (N:ℤ)) (by positivity)
        (rings_disjoint N (chainSite N (netPoint N x) c.val) c.property)
        (fun i => radius_lipschitz _) ε (fun i => hs L₁ L₂ h₁ h₂ b hb _)
      apply le_trans h
      rw [Fintype.card_fin]
      exact pow_le_pow_of_le_one hε.le hε1 (Nat.le_succ m)
    _ = (Fintype.card (SpreadCode N (netPoint N x) m) : ℝ)*ε^m := by simp
    _ ≤ (5625:ℝ)^m*ε^m := by
      apply mul_le_mul_of_nonneg_right _ (by positivity)
      exact_mod_cast card_spreadCode N (netPoint N x) m
    _ = (1/2:ℝ)^m := by
      rw [← mul_pow]
      congr 1
      dsimp [ε]
      norm_num

theorem connection_exponential (β : ℝ) (hβ : 0 ≤ β) :
    ∃ (m : ℝ) (L₀ : ℕ), 0 < m ∧ ∀ (L₁ L₂ : ℕ) [NeZero L₁] [NeZero L₂], L₀ ≤ L₁ → L₀ ≤ L₂ →
      ∀ b : TorusEdge L₁ L₂ → ℝ, (∀ e, 0 ≤ b e ∧ b e ≤ β) → ∀ x y : TorusSite L₁ L₂,
        connectionProbability b x y ≤ 2*Real.exp (-m*torusDistance x y) := by
  obtain ⟨N, hN, ht⟩ := connection_geometric_tail β hβ
  have hNr : (0:ℝ) < N := by exact_mod_cast hN
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  refine ⟨Real.log 2/(21*N), 4*N + 2, by positivity, ?_⟩
  intro L₁ L₂ _ _ h₁ h₂ b hb x y
  rw [torusDistance_eq]
  have hd : (0:ℝ) ≤ radius x y := by exact_mod_cast radius_nonneg x y
  let f : ℝ := (radius x y:ℝ)/(21*N)
  have hf : 0 ≤ f := by positivity
  let m := Nat.floor f
  have hp : connectionProbability b x y ≤ (1/2:ℝ)^m := by
    by_cases hm : m = 0
    · rw [hm, pow_zero]
      exact connectionProbability_le_one b (fun e => (hb e).1) x y
    · apply ht L₁ L₂ h₁ h₂ b hb x y m
      have h1 : (1:ℝ) ≤ m := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr hm
      have h2 := (le_div_iff₀ (show (0:ℝ) < 21*N by positivity)).mp (Nat.floor_le hf)
      have h3 : (N:ℝ)*(11*m + 10) ≤ (radius x y:ℝ) := by
        change (m:ℝ)*(21*N) ≤ _ at h2
        nlinarith
      exact_mod_cast h3
  apply le_trans hp
  have hfl : f < m + 1 := Nat.lt_floor_add_one f
  rw [half_pow_exp]
  calc
    _ ≤ Real.exp (Real.log 2 + -(Real.log 2/(21*N))*(radius x y:ℝ)) := by
      apply Real.exp_le_exp.mpr
      have he : -(Real.log 2/(21*N))*(radius x y:ℝ) = -Real.log 2*f := by
        dsimp [f]
        ring
      rw [he]
      nlinarith
    _ = _ := by rw [Real.exp_add, Real.exp_log (by norm_num)]

end ClassicalON.Torus

end

end OAI
