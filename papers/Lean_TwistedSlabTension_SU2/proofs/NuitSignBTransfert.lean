import NuitSignBReduction
import NuitLargeBWilson

/-! Eigenvectors and orthogonality for the full single-slice Wilson transfer. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory MassGap.SlabKernelOperator Area.Wilson Haar3.Aire.Flux
open PlanLean2 YM.Copies
set_option maxHeartbeats 450000

variable {N M : ℕ} [NeZero N] [NeZero M]

lemma eigen_plain (β : ℝ) {v : Lp ℝ 2 (μ N M)} {a s : ℝ} (ha : 0 < a) (hs : s * s = 1)
    (h : kernelFun (partie T (plain β) s) (μ N M) v =ᵐ[μ N M] fun x => a * v x) :
    kernelFun (plain β) (μ N M) v =ᵐ[μ N M] (fun x => a * v x) ∧
      (∀ᵐ x ∂(μ N M), v (T x) = s * v x) :=
  lift_eigen (plain_bounded β) T_measure TT
    (noyau_torsion (wt β) negOne_comm twist wall) ha hs h

lemma orthogonal_slice {ψ φ : Lp ℝ 2 (μ N M)}
    (he : ∀ᵐ x ∂(μ N M), ψ (T x) = 1 * ψ x)
    (ho : ∀ᵐ x ∂(μ N M), φ (T x) = -1 * φ x) : inner ℝ ψ φ = 0 :=
  orthogonal_turn T_measure TT he ho

#print axioms eigen_plain
#print axioms orthogonal_slice
end Tension.Detect
