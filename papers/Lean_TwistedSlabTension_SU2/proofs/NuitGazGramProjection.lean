import YM.Hilbert.Kolmogorov
import NuitGazGram

/-!
The even and odd projections remain positive. Real coefficients suffice
because the order-two character is real. This uses the shared Hilbert
completion for sampled positive kernels.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open PlanLean2 MeasureTheory YM.Analysis
open scoped BigOperators Topology Matrix.Norms.Frobenius InnerProductSpace ComplexOrder ComplexConjugate
set_option maxRecDepth 2048
set_option maxHeartbeats 400000

private lemma gram_family {X : Type} (D : Hilbert) (p : X → D) :
    NNKernel (fun i j => inner ℂ (p i) (p j)) := by
  apply NNKernel.criterion
  · intro i j; exact inner_conj_symm ..
  intro n x c
  let v := ∑ i, c i • p (x i)
  have he : inner ℂ v v = ∑ i, ∑ j, star (c i)*inner ℂ (p (x i)) (p (x j))*c j := by
    unfold v
    rw [sum_inner]
    simp only [inner_sum, inner_smul_left, inner_smul_right, Complex.star_def, mul_comm]
  rw [← he, inner_self_eq_norm_sq_to_K]
  positivity

theorem partie_nnKernel {X : Type} {K : X → X → ℝ} {J : X → X}
    (hk : NNKernel (fun x y => (K x y : ℂ)))
    (hj : ∀ x, J (J x) = x) (hi : ∀ x y, K (J x) (J y) = K x y)
    (s : ℝ) (hs : s*s = 1) :
    NNKernel (fun x y => (Haar3.Aire.Flux.partie J K s x y : ℂ)) := by
  obtain ⟨G⟩ := YM.Kernel.host hk
  let f (x : X) := G.plant x + (s:ℂ) • G.plant (J x)
  have hg := (gram_family G.H f).scaled (c := (4:ℂ)⁻¹) (by positivity)
  have he (x y : X) : K x (J y) = K (J x) y := by
    simpa only [hj] using (hi x (J y)).symm
  have hc : (s:ℂ)*(s:ℂ) = 1 := by exact_mod_cast hs
  refine WilsonGram.byEquality hg ?_
  intro x y
  simp only [Haar3.Aire.Flux.partie, f, inner_add_left, inner_add_right, inner_smul_left,
    inner_smul_right, Complex.conj_ofReal, G.measure, hi, he]
  push_cast
  linear_combination -(K x y : ℂ) / 4 * hc

theorem noyau_partie_nnKernel {d : ℕ} {L : Fin d → ℕ} [∀ i, NeZero (L i)] {β : ℝ}
    (hb : 0 ≤ β) (wall : Fin d → Fin d → Bool) (s₁ : Fin d → Bool)
    (signo : ℝ) (hs : signo * signo = 1) :
    NNKernel (fun X Y : Lien L → S.El =>
      (Haar3.Aire.Flux.partie (torsion negOne s₁) (noyau (wt β) negOne wall) signo X Y : ℂ)) :=
  partie_nnKernel (noyau_nnKernel hb wall) (torsion_involutive negOne_sq s₁)
    (noyau_torsion (wt β) negOne_comm s₁ wall) signo hs

#check YM.Kernel.host
#check noyau_partie_nnKernel
#print axioms noyau_partie_nnKernel
end YM.Copies
