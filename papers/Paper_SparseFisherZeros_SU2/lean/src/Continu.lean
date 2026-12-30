import Traces

/-! No regularity assumption on the leading eigenvalue is needed.
Two finite traces bracket its logarithm with arbitrary accuracy at one point. -/
noncomputable section
namespace YM.TroisCylindres
open Filter Topology OneBox4
set_option autoImplicit false
set_option maxHeartbeats 550000

variable {P : ℝ → Partition}
def continuousBoxes (P : ℝ → Partition) : Prop :=
  ∀ a b c d : ℕ, 2 ≤ a → 2 ≤ b → 2 ≤ c → 2 ≤ d →
    Continuous (fun t => Real.log (P t a b c d))

theorem topContinuous (h : ∀ t, Boxes (P t)) (hp : ∀ t, BoxPositive (P t))
    (hc : continuousBoxes P) {n : ℕ} (hn : 2 ≤ n) :
    Continuous (fun t => topLog (fun k => P t k n n n)) := by
  let L (t : ℝ) := topLog (fun k => P t k n n n)
  let F (k : ℕ) (t : ℝ) := Real.log (P t k n n n)
  apply continuous_iff_continuousAt.mpr
  intro t
  change ContinuousAt L t
  apply Metric.tendsto_nhds.mpr
  intro ε he
  obtain ⟨k,hk⟩ := exists_nat_gt (max (2:ℝ) (2 + logZNorm (P t) n 2 / ε))
  have hk2 : (2:ℝ) < k := (le_max_left _ _).trans_lt hk
  have hk' : 2 ≤ k := by exact_mod_cast hk2.le
  have hx : logZNorm (P t) n 2 < ((k:ℝ) - 2) * ε := by
    apply (div_lt_iff₀ he).mp
    linarith only [(le_max_right _ _).trans_lt hk]
  have bound (s : ℝ) :
      0 ≤ F k s - (k:ℝ)*L s ∧
      F k s - (k:ℝ)*L s ≤ F 2 s - 2*L s := by
    simpa only [F,L,logZNorm,Nat.cast_ofNat] using
      normBounds (h s) (hp s) hn (le_refl 2) hk'
  change F 2 t - (↑(2:ℕ) : ℝ)*L t < _ at hx
  push_cast at hx
  have A : F k t < (k:ℝ) * (L t + ε) := by
    linarith only [(bound t).2,hx,he]
  have B : ((k:ℝ)-2)*(L t-ε) < F k t - F 2 t := by
    linarith only [(bound t).1,hx]
  have ck : Continuous (F k) := hc k n n n hk' hn hn hn
  have c2 : Continuous (F 2) := hc 2 n n n (le_refl 2) hn hn hn
  filter_upwards [ck.continuousAt.eventually (gt_mem_nhds A),
      (ck.sub c2).continuousAt.eventually (lt_mem_nhds B)] with s hA hB
  change F k s < (k:ℝ) * (L t + ε) at hA
  change ((k:ℝ)-2)*(L t-ε) < F k s - F 2 s at hB
  rw [Real.dist_eq, abs_lt]
  constructor
  · apply lt_of_mul_lt_mul_left _ (sub_nonneg.mpr hk2.le)
    linarith only [hB,(bound s).2]
  · apply lt_of_mul_lt_mul_left _ (Nat.cast_nonneg (α:=ℝ) k)
    linarith only [hA,(bound s).1]

theorem twoU_continuous (hc : continuousBoxes P) {n : ℕ} (hn : 2 ≤ n) :
    Continuous (fun t => twoU (P t) n / 2) := by
  have h2 : 2 ≤ 2*n := by omega
  have h4 : 2 ≤ 4*n := by omega
  exact ((hc _ _ _ _ h2 hn hn hn).add (((hc _ _ _ _ h2 h2 h2 h2).sub
    (hc _ _ _ _ h4 h2 h2 h2)).div_const 8)).div_const 2

theorem delta_continuous (h : ∀ t, Boxes (P t)) (hp : ∀ t, BoxPositive (P t))
    (hc : continuousBoxes P) {n : ℕ} (hn : 2 ≤ n) :
    Continuous (fun t => delta (P t) n) :=
  continuous_const.mul (((topContinuous h hp hc hn).div_const ((n:ℝ)^3)).sub
    ((topContinuous h hp hc (by omega : 2 ≤ 2*n)).div_const (((2*n:ℕ):ℝ)^3)))

#print axioms delta_continuous
end YM.TroisCylindres

