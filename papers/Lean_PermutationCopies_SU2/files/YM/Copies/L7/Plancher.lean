import YM.Copies.L7.Restes
import YM.Copies.L7.CoutGauss
import YM.Copies.L7.FinContrat

/-! Eliminating the absolute normalization and the large-field remainder
from the actual interface. The entrywise cap is independent of the side. -/
noncomputable section
namespace YM.Copies.L7
open YM.RG YM.Lattice Filter

def costRate (M : ℝ) :=
  3 * |Real.log (2 * Real.pi^2)| + 9/2 * (|Real.log (162 * Real.pi)|+1) +
    3 * (2+detCap M)

lemma costRate_pos (M : ℝ) : 0 < costRate M := by
  unfold costRate detCap
  positivity

lemma costCell (M x u : ℝ) (hu : 1 ≤ u) (hx : 0 < x) (hxu : Real.log x ≤ u) :
    -(costRate M * u) ≤ -3 * Real.log (2 * Real.pi^2) +
      (9/2 : ℝ) * Real.log (2*Real.pi/(x/81)) + 3 * (-(2*u + detCap M)) := by
  have he : 2*Real.pi/(x/81) = (162*Real.pi)/x := by ring
  rw [he, Real.log_div (by positivity) hx.ne']
  have hM : 0 ≤ detCap M := by unfold detCap; positivity
  have ha (r : ℝ) : |r| ≤ |r| * u := le_mul_of_one_le_right (abs_nonneg _) hu
  have hp := le_mul_of_one_le_right hM hu
  have h1 := (le_abs_self (Real.log (2*Real.pi^2))).trans (ha _)
  have h2 := (neg_le_abs (Real.log (162*Real.pi))).trans (ha _)
  unfold costRate
  linarith only [h1,h2,hp,hxu]

lemma costBox {Q : Symbol} {M x c₀ : ℝ} (hM : 0 ≤ M) (hQ : ∀ k i j, ‖Q k i j‖ ≤ M)
    {b : ℕ} (hb : 0 < b) (hx : 0 < x) (hxb : Real.log x ≤ b) (hc₀ : 0 ≤ c₀) :
    c₀ * (b:ℝ)^4 - logGaussian Q .long b 3 (x/81) ≤ (c₀ + 81*costRate M) * (b:ℝ)^5 := by
  have h1 : (1:ℝ) ≤ b := by exact_mod_cast hb
  have hm := modes_lower (T:=.long) (m:=3) hM hQ hb
  have hh := mul_le_mul_of_nonneg_left (costCell M x b h1 hx hxb)
    (show (0:ℝ) ≤ vol .long b 3 by positivity)
  have hpow := mul_le_mul_of_nonneg_left h1 (show 0 ≤ c₀*(b:ℝ)^4 by positivity)
  unfold logGaussian
  rw [vol_long3] at hm hh ⊢
  push_cast at hm hh ⊢
  linarith only [hh,hm,hpow]


theorem both_bounds (st : Stage) (C M : ℝ) (A : ℕ) (hM : 0 ≤ M) :
    ∀ᶠ x in atTop, ∀ b : Side, 4 ∣ b.val →
      100*(Real.log x)^2 ≤ (b.val:ℝ) → (b.val:ℝ) ≤ C*(Real.log x)^A →
      ∀ Q : Symbol, (∀ k i j, ‖Q k i j‖ ≤ M) →
      4 * Real.exp (-x/4) ≤ facteur b * principal Q .long b.val 3 (x/81) ∧
      Real.exp (-(st.clip.linear * mon x^2 / 2)) ≤
        (1/10^16:ℝ) * (facteur b * principal Q .long b.val 3 (x/81)) := by
  obtain ⟨c₀, hc₀, hf⟩ := facteur_min
  have hr := costRate_pos M
  let a := (c₀ + 81*costRate M) * (|C|+1)^5
  have ha : 0 < a := by unfold a; positivity
  filter_upwards [restes_uniform st.clip.linear a (A*5) st.clip.tail_pos ha,
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (1:ℝ)),
    eventually_gt_atTop (0:ℝ)] with x hw hx hx'
  intro b hd hl hu Q hQ
  have hb : 2 ≤ b.val := le_trans (by decide : 2 ≤ (4:ℕ)) (Nat.le_of_dvd b.property hd)
  have hxb : Real.log x ≤ (b.val:ℝ) := by nlinarith
  refine hw b Q c₀ (hf b hb) ((costBox hM hQ b.property hx' hxb hc₀.le).trans ?_)
  have ht : (b.val:ℝ) ≤ (|C|+1) * Real.log x ^ A :=
    hu.trans (mul_le_mul_of_nonneg_right (by linarith [le_abs_self C]) (by
      have : 0 ≤ Real.log x := by linarith
      positivity))
  unfold a
  rw [pow_mul, mul_assoc]
  have hpow := pow_le_pow_left₀ (show (0:ℝ) ≤ b.val by positivity) ht 5
  rw [mul_pow] at hpow
  exact mul_le_mul_of_nonneg_left hpow (by positivity)

/-- The only remaining analytic estimates, besides the symbol bound.
They use one common symbol on both shapes. -/
structure FourBounds (st : Stage) (x : ℝ) (b : Side) (R : Rep (groupe Om) b)
    (Q : Symbol) : Prop where
  long_lower : (1-1/1000:ℝ) * principal Q .long b.val 3 (x/81) ≤
    integrale (x/81) st.clip.direct R.path.row false (big b.val 9) (seuil x)
  short_upper : integrale (x/81) st.clip.direct R.path.row false (big b.val 3) (9 * seuil x) ≤
    (1+1/1000:ℝ) * principal Q .short b.val 3 (x/81)
  twist : integrale (x/81) st.clip.direct R.path.row true (big b.val 3) (9 * seuil x) ^ 3 ≤
    (1/10^16:ℝ) * principal Q .long b.val 3 (x/81)
  comparison : y Q b.val 3 ≤ 1/9

def FourEstimates : Prop :=
  ∀ (st : Stage) (θ C : ℝ) (A : ℕ), 0 < θ → θ ≤ 1/4 → ∃ M : ℝ, 0 ≤ M ∧
    ∀ᶠ x in atTop, ∀ b : Side, 4 ∣ b.val →
      100 * (Real.log x)^2 ≤ (b.val:ℝ) → (b.val:ℝ) ≤ C * (Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R → ∃ Q : Symbol,
        (∀ k i j, ‖Q k i j‖ ≤ M) ∧ FourBounds st x b R Q

theorem torus_of_four (h : FourEstimates) : TorusEstimates := by
  intro st θ C A hp hu
  obtain ⟨M,hM,H⟩ := h st θ C A hp hu
  obtain ⟨x₀,h₀⟩ := eventually_atTop.1 (H.and (both_bounds st C M A hM))
  refine ⟨x₀, ?_⟩
  intro x hx b hb hl hr R hR
  obtain ⟨Q,hQ,hF⟩ := (h₀ x hx).1 b hb hl hr R hR
  obtain ⟨h1,h2⟩ := (h₀ x hx).2 b hb hl hr Q hQ
  exact ⟨Q,hF.long_lower,hF.short_upper,hF.twist,hF.comparison,h1,h2⟩

theorem arrival_of_four (hc : Contrat) (h : FourEstimates) : Arrival 4.59 :=
  arrival459 hc (torus_of_four h)

#print axioms both_bounds
#print axioms arrival_of_four
end YM.Copies.L7
