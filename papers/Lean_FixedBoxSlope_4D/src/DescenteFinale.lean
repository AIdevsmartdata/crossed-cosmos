import TheoremeA
import Moyenne

/-!
The expression appearing in the hypotheses is the difference of the
two plaquette averages, multiplied by 18 N^4, or by 18 β N^4.
The equivalence is exact at each coupling of each finite box.
R and Signal are not proved here. No continuum conclusion is asserted.
-/
noncomputable section
namespace OneSmallBox
set_option autoImplicit false

theorem G_plaquettes (n : ℕ) (β : ℝ) (hn : 0 < n) (h4 : 4 ∣ n) :
    HasDerivAt (G n) (plaquetteSignal n β) β := by
  rw [← score_eq n β hn (by omega) (Bridge.Z_pos _ _ _ _ _) (Bridge.Z_pos _ _ _ _ _)]
  exact G_score_at n β (Bridge.Z_pos _ _ _ _ _) (Bridge.Z_pos _ _ _ _ _)

/-- Theorem A, in terms of actual SU(2) plaquettes.
The same m > 0 controls every size and coupling in the band.
There is no uniform lower bound here as β tends to infinity. -/
theorem gap_of_signal {β₀ β C : ℝ} (hC : threshold ≤ C) (hr : R C)
    (hs : Signal id β₀ C) (hpos : 0 < β) (hb : β₀ ≤ β) (N : ℕ) :
    ∃ n : ℕ, N ≤ n ∧ 0 < n ∧ 4 ∣ n ∧ Wide β n ∧ GapConclusion β n :=
  A_log hC hr ((signal_iff hC Bridge.Z_pos id).mp hs) hpos hb N

theorem gap_of_uniform_signal {β₀ β C : ℝ} (hC : threshold ≤ C) (hr : R C)
    (hs : Signal (fun _ => 1) β₀ C) (hb : β₀ ≤ β) (N : ℕ) :
    ∃ n : ℕ, N ≤ n ∧ 0 < n ∧ 4 ∣ n ∧ Wide β n ∧ GapConclusion β n :=
  A_uniform hC hr ((signal_iff hC Bridge.Z_pos _).mp hs) hb N

#print axioms G_plaquettes
#print axioms gap_of_signal
#print axioms gap_of_uniform_signal
end OneSmallBox
