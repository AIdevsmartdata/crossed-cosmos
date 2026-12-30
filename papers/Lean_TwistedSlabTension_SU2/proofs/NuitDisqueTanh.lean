import NuitDisqueParite
import NuitGazIntegrale

/-!
Comparison between both physical Wilson sectors at every positive
bare coupling, before any restriction to late cutoffs.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

theorem odd_even_bound {β : ℝ} {N M t : ℕ} {S : Tension.Sectors}
    (hb : 0 < β) (hn : 1 ≤ N) (hm : 1 ≤ M) (ht : 1 ≤ t) (h : WilsonTraces N β S) :
    S.odd.Y M t ≤ Real.tanh (β * (N:ℝ)^2) ^ (M*t) * S.even.Y M t := by
  letI : NeZero t := ⟨by omega⟩
  letI : NeZero M := ⟨by omega⟩
  exact Signs.ratio hb hm ht h (Disk.Wilson.signed_integral hb hn hm ht)

#print axioms odd_even_bound
end TwistedSlab
