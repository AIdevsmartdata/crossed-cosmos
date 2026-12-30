import UneBandeWilson
import Moyenne

/-! Plaquette form of the single-band hypothesis on the three Wilson tori.
Grand.boite counts pairs of links. The actual spatial side is N = 2 n.
The plaquette means below are those of OneSmallBox, with the time side first. -/

noncomputable section
namespace YM.TroisCylindres
open Filter Set OneSmallBox D4 D4.ChaineHaar D4.ChaineHaar.Haar
set_option autoImplicit false
set_option maxHeartbeats 1300000

/-- Undo the constant shift in the matrix action and move the time axis. -/
theorem logBoite {t s : ℕ} (ht : 0 < t) (hs : 0 < s) :
    (fun b => Real.log (Grand.boite b t s s s)) =
      (fun b => Real.log (Z b (2*t) (2*s) (2*s) (2*s)) +
        b * facesR (2*t) (2*s) (2*s) (2*s)) := by
  funext b
  rw [Grand.boite_of_pos b ht hs hs hs, Bridge.Z_eq,
    Real.log_mul (Bridge.cst_pos _ _ _ _ _).ne' (ZHaar_pos _ _ _ _ _).ne',
    Bridge.ZHaar_move]
  unfold Bridge.cst facesR
  rw [Real.log_exp]
  ring

theorem logBoite_deriv {t s : ℕ} (ht : 0 < t) (hs : 0 < s) (β : ℝ) :
    HasDerivAt (fun b => Real.log (Grand.boite b t s s s))
      (facesR (2*t) (2*s) (2*s) (2*s) *
        plaquetteMean (2*t) (2*s) (2*s) (2*s) β) β := by
  have hz := Bridge.Z_pos β (2*t) (2*s) (2*s) (2*s)
  have hf : 0 < facesR (2*t) (2*s) (2*s) (2*s) := by
    unfold facesR
    positivity
  rw [logBoite ht hs, OneSmallBox.mean_eq _ _ _ _ _ hz, ← mul_div_assoc,
    mul_div_cancel_left₀ _ hf.ne', add_comm (facesR _ _ _ _)]
  have h := (logZ_score _ _ _ _ β hz).add
      ((hasDerivAt_id' β).mul_const (facesR (2*t) (2*s) (2*s) (2*s)))
  rw [one_mul] at h
  exact h

/-- The argument N is the number of links, rather than pairs, in the
smallest spatial period. -/
def cylinderSignal (N : ℕ) (β : ℝ) : ℝ :=
  12 * (N : ℝ)^4 *
    (plaquetteMean (2*N) N N N β +
      plaquetteMean (2*N) (2*N) (2*N) (2*N) β -
      2 * plaquetteMean (4*N) (2*N) (2*N) (2*N) β)

/-- Exact ordinary derivative of 2u at ratio two. -/
theorem twoU_deriv {n : ℕ} (hn : 0 < n) (β : ℝ) :
    HasDerivAt (fun b => twoU (Grand.boite b) n) (cylinderSignal (2*n) β) β := by
  have h₂ : 0 < 2*n := by omega
  have h₄ : 0 < 4*n := by omega
  have hd := (logBoite_deriv h₂ hn β).add
    (((logBoite_deriv h₂ h₂ β).sub (logBoite_deriv h₄ h₂ β)).div_const 8)
  unfold cylinderSignal
  rw [show 4*(2*n) = 2*(4*n) by omega]
  convert hd using 1
  <;> first | rfl | (unfold facesR; push_cast; ring)

/-- A positive plaquette signal on the closed band is sufficient. No
derivative hypothesis on the vacuum energy is used. -/
theorem wilson_gap_of_plaquettes {n : ℕ → ℕ} {B : ℕ → ℝ} {β₀ β H : ℝ}
    (hβ₀ : 0 < β₀) (hβ : β₀ ≤ β)
    (hH : 0.00005 ≤ H) (hB : Tendsto B atTop atTop)
    (hn : ∀ᶠ j in atTop, 2 ≤ n j)
    (he : ∀ᶠ j in atTop, twoU (Grand.boite (B j)) (n j) ≤ H)
    (hs : ∃ m : ℝ, 0 < m ∧ ∀ᶠ j in atTop,
      ∀ b ∈ Icc β₀ (B j), twoU (Grand.boite b) (n j) ∈ Icc 0.00005 H →
        m ≤ b * cylinderSignal (2 * n j) b) :
    ∀ᶠ j in atTop, Wide β (8*n j) ∧ GapConclusion β (8*n j) := by
  apply wilson_gap_of_one_slope hβ₀ hβ hH hB hn he
  obtain ⟨m, hm, hs⟩ := hs
  refine ⟨m, hm, ?_⟩
  filter_upwards [hn, hs] with j hj hsignal
  intro b hb hband
  exact ⟨_, twoU_deriv (by omega : 0 < n j) b, hsignal b hb hband⟩

#print axioms logBoite_deriv
#print axioms twoU_deriv
#print axioms wilson_gap_of_plaquettes
end YM.TroisCylindres
