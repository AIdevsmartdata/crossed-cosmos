import NuitCoupeSpectre
import NuitAireDWilson

/-! No change in the selected trajectory or in c at this last step. -/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open Filter
set_option maxHeartbeats 850000

def WithLoops (r : Run) (B : ℝ) (d : ℕ) (j : ℕ) (c : ℝ) : Prop :=
  let N := r.N j
  ∃ (S : Tension.Sectors) (σ : ℝ),
    WilsonTraces N (r.β j) S ∧ HasTension S σ ∧ S.Doublet N σ ∧ Area.Wilson.Loops N (r.β j) σ c ∧
    c ≤ (N:ℝ)^2 * σ ∧
    (r.J₀ ≤ j → rate B / (2 * (d:ℝ)^2) ≤ (N:ℝ)^2 * σ) ∧
    ∀ M : ℕ, 9*N ≤ M →
      EvenGap S M (Real.log 2 / (3*(N:ℝ))) ∧ FullGap S M (c / (N:ℝ)) ∧
      (r.J₀ ≤ j → rate B * (M:ℝ) / (2 * (d:ℝ)^2 * (N:ℝ)^2) ≤ S.gap M)

def SlabWithLoops : Prop :=
  ∃ (U : ℝ) (k : ℕ), 0 < U ∧ ∀ᶠ B : ℝ in atTop,
    ∃ d : ℕ, IsLeast {n : ℕ | Tension.Stop (rate B) n} d ∧
      ∃ r : Run, Refined r ∧ Calibrated r B U k ∧
        ∃ c : ℝ, 0 < c ∧ ∀ j, WithLoops r B d j c

theorem spectral_to_loops (h : SlabSpectrum) : SlabWithLoops := by
  obtain ⟨U,k,hU,hs⟩ := h
  refine ⟨U,k,hU,?_⟩
  filter_upwards [hs] with B he
  obtain ⟨d,hd,r,hf,hb,c,hc,hj⟩ := he
  refine ⟨d,hd,r,hf,hb,c,hc,fun j => ?_⟩
  have hn : 1 ≤ r.N j := Nat.mul_pos hf.1 (hf.2.2.1 j).1
  obtain ⟨S,σ,hw,ht,hp,hσ,hτ,hG⟩ := hj j
  exact ⟨S,σ,hw,ht,hp,Area.Wilson.loops_bound hn hw ht hp hσ,hσ,hτ,hG⟩

#print axioms spectral_to_loops
end TwistedSlab
