import YM.Copies.Uniforme

/-!
Separate the Wilson defect budget (cutoff N) from the sum of the link
noise budgets (observation level m). N denotes the cutoff index here.
This file bounds the sum used in a union bound, without constructing
the joint law. The auxiliary step below is used only inside leak.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology Classical

variable {G : Gauge} {Q : Type*} [Group Q] {π : G.El →* Q} {c f : Side}

theorem leak_scaled (S : StepData c f)
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (hπ : MeasurableSet {u : G.El | π u = 1})
    {β y : ℝ} (hy : y = β * S.kernel.penalty) (h1 : 1 ≤ y) :
    leak S β π ≤ ((((Real.sqrt y)⁻¹/4)^(Module.finrank ℝ G.Mat)) * Real.exp (-1))⁻¹ *
      Real.exp (-y) := by
  let R : StepData c f :=
    { S with kernel := { S.kernel with penalty := 1, penalty_pos := zero_lt_one } }
  have hw : S.penaltyWeight (G := G) β = R.penaltyWeight y := by
    funext u
    unfold StepData.penaltyWeight
    rw [show R.kernel.penalty = 1 from rfl, mul_one, hy, neg_mul]
  have he : leak S β π = leak R y π := by
    unfold leak StepData.penaltyZ
    simp only [hw]
  rw [he]
  exact leak_le R hp hπ rfl h1

/-- Adapted from Chaine.sectors_uniform. Keep the two decay rates separate. -/
theorem penalty_budget (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (hπ : ∀ q, MeasurableSet {u : G.El | π u = q})
    (hs : 10 + 1/16 ≤ G.slopeConstant) :
    ∃ M : ℝ, 0 < M ∧ ∀ H : History G, H.Selected → 1 ≤ H.levels.clock.bar →
      H.levels.clock.kernel.penalty = 401 → ∀ N p m : ℕ, m ≤ N →
      (law G (H.S.side N p) (H.β N p N)).real (Plat π _)ᶜ +
        (∑ j ∈ Finset.Ico m N, loss H N p j π) ≤
      6 * M * (((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2)) * (1/3)^N +
      8 * M * (((H.S.period p).val : ℝ)^4 * Real.exp (-401*H.levels.clock.bar/2)) * (1/3)^m := by
  obtain ⟨M,hM,hC⟩ := constants G
  refine ⟨M,hM,fun H h hbar hpen N p m hm => ?_⟩
  refine add_le_add (defects_le hπ hp hs hM (fun β hβ => (hC β hβ).2) H h hbar N p) ?_
  let P : ℝ := ((H.S.period p).val : ℝ)^4 * Real.exp (-401*H.levels.clock.bar/2)
  have hP : 0 ≤ P := by positivity
  have hj (j : ℕ) (hj : j < N) : loss H N p j π ≤ 4 * M * P * (1/3)^j := by
    let β := H.β N p (j+1)
    have hg : H.levels.clock.bar + (G.slopeConstant - 1/16) * H.S.scale j ≤ β := by
      refine le_trans ?_ (grows H h N p (j+1) hj)
      rw [H.S.scale_succ]
      have hL : 0 ≤ Real.log (H.S.block j).val := Real.log_nonneg (by exact_mod_cast (H.S.block j).property)
      nlinarith
    have hscale : 0 ≤ (G.slopeConstant - 1/16) * H.S.scale j :=
      mul_nonneg (by linarith) ((mul_nonneg (Nat.cast_nonneg j) (Real.log_nonneg (by norm_num))).trans (scale_large H j))
    have h1 : 1 ≤ β * 401 := by linarith
    have hy : β * 401 = β * (H.levels.clock.op j p).kernel.penalty := by
      rw [show (H.levels.clock.op j p).kernel.penalty = 401 from hpen]
    have hl := (leak_scaled (H.levels.clock.op j p) hp (hπ 1) hy h1).trans (hC _ h1).1
    have hcard : (Fintype.card (Edge (Site (H.S.side j p))) : ℝ) = 4 * ((H.S.side j p).val : ℝ)^4 := by
      have : Fintype.card (Edge (Site (H.S.side j p))) = (H.S.side j p).val^4 * 4 := by
        rw [Fintype.card_prod, site_card, Fintype.card_fin]
      rw [this]; push_cast; ring
    have hv := volume_term H hs j p hg
    unfold loss
    rw [hcard]
    calc
      _ ≤ 4 * ((H.S.side j p).val : ℝ)^4 * (M * Real.exp (-(β*401)/2)) :=
        mul_le_mul_of_nonneg_left hl (by positivity)
      _ ≤ 4 * ((H.S.side j p).val : ℝ)^4 *
          (M * (Real.exp (-β/2) * Real.exp (-200*H.levels.clock.bar))) := by
        rw [← Real.exp_add]
        exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left
          (Real.exp_le_exp.mpr (by linarith)) hM.le) (by positivity)
      _ = 4 * M * (((H.S.side j p).val : ℝ)^4 * Real.exp (-β/2)) *
          Real.exp (-200*H.levels.clock.bar) := by ring
      _ ≤ 4 * M * (((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2) * (1/3)^j) *
          Real.exp (-200*H.levels.clock.bar) :=
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hv (by positivity)) (Real.exp_pos _).le
      _ = _ := by
        dsimp only [P]
        rw [show -401*H.levels.clock.bar/2 = -H.levels.clock.bar/2 + -200*H.levels.clock.bar by ring,
          Real.exp_add]
        ring
  change _ ≤ 8 * M * P * (1/3)^m
  calc
    _ ≤ ∑ j ∈ Finset.Ico m N, 4 * M * P * (1/3)^j := Finset.sum_le_sum fun j hj' => hj j (Finset.mem_Ico.mp hj').2
    _ = 4 * M * P * ((1/3)^m * ∑ j ∈ Finset.range (N-m), (1/3:ℝ)^j) := by
      rw [Finset.sum_Ico_eq_sum_range, Finset.mul_sum, Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ => by rw [pow_add]
    _ ≤ 4 * M * P * ((1/3)^m * 2) := by
      refine mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left ?_ (by positivity)) (by positivity)
      rw [geom_sum_eq (by norm_num)]
      have : (0:ℝ) ≤ (1/3)^(N-m) := by positivity
      rw [div_le_iff_of_neg (by norm_num)]; linarith
    _ = _ := by ring

variable (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

theorem copies_penalty_budget (hk : 28 ≤ Fintype.card Ω) :
    ∃ M : ℝ, 0 < M ∧ ∀ H : History (groupe Ω), H.Selected → 1 ≤ H.levels.clock.bar →
      H.levels.clock.kernel.penalty = 401 → ∀ N p m : ℕ, m ≤ N →
      (law (groupe Ω) (H.S.side N p) (H.β N p N)).real (Plat (proj Ω) _)ᶜ +
        (∑ j ∈ Finset.Ico m N, loss H N p j (proj Ω)) ≤
      6 * M * (((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2)) * (1/3)^N +
      8 * M * (((H.S.period p).val : ℝ)^4 * Real.exp (-401*H.levels.clock.bar/2)) * (1/3)^m :=
  penalty_budget (π := proj Ω) (fun u hu => (price_one Ω u fun h => hu ((proj_one Ω u).mpr h)).ge)
    (fibers Ω) (slope_large Ω hk)

end YM.Copies
