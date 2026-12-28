import Torus.Tail

/-!
Exponential decay of the O(n) model, n ≥ 3, on tori: end of the proof. The passage from
connection probabilities to correlations uses the theorems of OpenAI for arbitrary finite graphs.
-/

namespace OAI

noncomputable section
open MeasureTheory
open scoped InnerProductSpace BigOperators Classical
namespace ClassicalON.Torus

theorem torusCorrelation_eq_freeSpinMean (n : ℕ) {L₁ L₂ : ℕ} [NeZero L₁] [NeZero L₂]
    (b : TorusEdge L₁ L₂ → ℝ) (x y : TorusSite L₁ L₂) :
    torusCorrelation n b x y = freeSpinMean n edgeStart edgeEnd b
      (fun s => ⟪(s x).val, (s y).val⟫_ℝ) := by
  unfold torusCorrelation torusPartition torusInteraction freeSpinMean weightedMean freeSpinEnergy
    freeSpinReference
  congr 1
  apply integral_congr_ae
  filter_upwards with s
  exact mul_comm _ _

theorem torus_decay : TorusDecay := by
  intro n hn β hβ
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hn
  have : NeZero (3+k) := ⟨by omega⟩
  obtain ⟨m, L₀, hm, hexp⟩ := connection_exponential β hβ.le
  refine ⟨(3+k:ℕ)*2, m, L₀, hm, ?_⟩
  intro L₁ L₂ _ _ h₁ h₂ b hb x y
  have hthree (c : TorusEdge L₁ L₂ → ℝ) (hc : ∀ e, 0 ≤ c e ∧ c e ≤ b e) :
      0 ≤ freeSpinMean 3 edgeStart edgeEnd c (firstSpinProduct x y) ∧
      freeSpinMean 3 edgeStart edgeEnd c (firstSpinProduct x y) ≤
        2*Real.exp (-m*torusDistance x y) := by
    have hfirst := firstSpinMean_bounds edgeStart edgeEnd c (fun e => (hc e).1) x y
    exact ⟨hfirst.1, hfirst.2.trans
      (hexp L₁ L₂ h₁ h₂ c (fun e => ⟨(hc e).1, (hc e).2.trans (hb e).2⟩) x y)⟩
  have hbound := coordinateSpinMean_block_bounds k edgeStart edgeEnd b
    (fun e => (hb e).1) x y (2*Real.exp (-m*torusDistance x y)) hthree
  rw [torusCorrelation_eq_freeSpinMean, innerSpinMean_eq_coordinate (3+k)
    edgeStart edgeEnd b ⟨0, by omega⟩ x y]
  constructor
  · exact mul_nonneg (Nat.cast_nonneg _) hbound.1
  · calc
      _ ≤ (3+k:ℕ)*(2*Real.exp (-m*torusDistance x y)) :=
        mul_le_mul_of_nonneg_left hbound.2 (Nat.cast_nonneg _)
      _ = _ := by ring

end ClassicalON.Torus

end

end OAI
