import NuitSignBGauge
import NuitSignBTest

/-! A gauge invariant odd detector supported on a single Wilson slice. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory MassGap.SlabKernelOperator Area.Wilson Haar3.Aire.Flux
set_option maxHeartbeats 850000

variable {N M : ℕ} [NeZero N] [NeZero M]

theorem sign_test {φ ψ : Lp ℝ 2 (μ N M)} {a b : ℝ} (β : ℝ)
    (ha : 0 < a) (hb : 0 < b) (hφ : ‖φ‖ = 1)
    (ho : kernelFun (partie T (plain β) (-1)) (μ N M) φ =ᵐ[μ N M] fun x => a * φ x)
    (he : kernelFun (partie T (plain β) 1) (μ N M) ψ =ᵐ[μ N M] fun x => b * ψ x) :
    ∃ (u : Observable (Slice N M)) (f : Lp ℝ 2 (μ N M)),
      (∀ X, u.val (T X) = -u.val X) ∧ (∀ g X, u.val (gauge g X) = u.val X) ∧
      ‖f‖ = 1 ∧ |inner ℝ f ψ| ≤ inner ℝ φ (u.act (μ N M) ψ) ∧
      ∀ (C : ℝ) (hc : Measurable (Function.uncurry (partie T (plain β) 1)))
        (hC : 0 ≤ C) (hK : ∀ x y, |partie T (plain β) 1 x y| ≤ C),
        a ≤ inner ℝ (kernelCLM (partie T (plain β) 1) C hc hC hK (μ N M) (μ N M) f) f := by
  obtain ⟨u,hu,hg,hs⟩ := signed_vector (plain_bounded β) continuous_T.measurable TT
    ha hb ho he
  exact ⟨u,modulus φ,hu,fun g X => hg _ _ (fun s y => projected_gauge β s g X y),
    (modulus_norm φ).trans hφ,dominates hs,
    eigen_lower (plain_bounded β) continuous_T.measurable (plain_nn β) hφ ho⟩

#print axioms sign_test
end Tension.Detect
