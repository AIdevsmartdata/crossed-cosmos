import NuitSignDDetect
import NuitSignDFlip
import NuitSignAProba
import NuitSignBProba

/-!
Sign weights use a fair tie-break when the observable vanishes.
The limiting law is stationary with flip probability (1-exp(-t))/2.
The times are in units of the inverse logarithmic splitting.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph
open MeasureTheory Area.Wilson TwistedSlab Detect Markov
open scoped InnerProductSpace
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192
variable {N M : ℕ} [NeZero N] [NeZero M] {β σ : ℝ} {S : Sectors}

def CylinderLaw (β : ℝ) (N M : ℕ) [NeZero N] [NeZero M] (S : Sectors) : Prop :=
  ∃ (ψ φ : Lp ℝ 2 (μ N M)) (u : Observable (Slice N M)),
    Detected β S N M ψ φ u ∧
    (∀ X, u.val X ∈ ({-1,0,1} : Set ℝ)) ∧
    (∀ᵐ X ∂μ N M, u.val X = Detect.phase (φ X * ψ X)) ∧
    weight ψ u 0 ≤ 2 * (N:ℝ) * S.gap M ∧
    weight ψ u (-1) = weight ψ u 1 ∧ weight ψ u 1 = (1 - weight ψ u 0)/2 ∧
    let d := S.gap M
    let P := transfer β S N M
    let U := u.act (μ N M)
    ∀ ts : List ℝ, (∀ t ∈ ts, 0 ≤ t) →
      (∑ p, pathWeight P U ψ d ts p) = 1 ∧
      (∀ p, 0 ≤ pathWeight P U ψ d ts p) ∧
      (∀ p, |pathWeight P U ψ d ts p - law ts p| ≤
          ts.length * ((loss N d + d)/2)) ∧
      |moment P U ψ (ts.map (tick d)) - telegraph ts| ≤
        (ts.length:ℝ) * (loss N d + d)

theorem Measured.cylinders (h : Measured β N M S) (hg : 0 < S.gap M) :
    CylinderLaw β N M S := by
  obtain ⟨ψ,φ,u,h,hu,hv,hz,he,hp,hs,_,hc⟩ := h
  refine ⟨ψ,φ,u,h,hu,hv,hz,he,hp,fun ts ht => ?_⟩
  exact ⟨path_norm hs ts,(fun p => h.path_nonneg ts p),approx_law hs hg ts ht,hc ts ht⟩

#print axioms Measured.cylinders
#print axioms Markov.semigroup
#print axioms Markov.law_norm
#print axioms Markov.law_nonneg
end Tension.Telegraph
