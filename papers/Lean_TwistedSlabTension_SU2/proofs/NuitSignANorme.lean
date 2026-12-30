import NuitSignATetes
import NuitLargeBWilson

/-! The transfer on the full real L² space and its contraction estimate. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory MassGap.SlabKernelOperator TwistedSlab Area.Wilson
open scoped InnerProductSpace
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

private lemma norm_le {E I : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (b : HilbertBasis I ℝ E) (A : E →L[ℝ] E) (hs : A.IsSymmetric)
    {l : I → ℝ} (he : ∀ i, A (b i) = l i • b i) {R : ℝ} (hR : 0 < R)
    (ht : ∀ i, 0 ≤ l i ∧ l i ≤ R) : ‖A‖ ≤ R := by
  refine A.opNorm_le_bound hR.le fun f => ?_
  have hi (i : I) : ⟪b i,A f⟫_ℝ^2 ≤ R^2 * ⟪b i,f⟫_ℝ^2 := by
    have hh : ⟪b i,A f⟫_ℝ = ⟪A (b i),f⟫_ℝ := (hs _ _).symm
    rw [hh,he,real_inner_smul_left,mul_pow]
    exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (ht i).1 (ht i).2 2) (sq_nonneg _)
  have hu := hasSum_le hi (Mercer.parseval b (A f)) ((Mercer.parseval b f).mul_left (R^2))
  rw [real_inner_self_eq_norm_sq,real_inner_self_eq_norm_sq,← mul_pow] at hu
  exact le_of_sq_le_sq hu (by positivity)

variable {N M : ℕ} [NeZero N] [NeZero M] {β : ℝ} {S : Sectors}

def bare (β : ℝ) (N M : ℕ) [NeZero N] [NeZero M] :
    Lp ℝ 2 (μ N M) →L[ℝ] Lp ℝ 2 (μ N M) :=
  let hc := plain_cont (N:=N) (M:=M) β
  let h := OneBox.exists_bound hc
  kernelCLM (plain β) h.choose hc.measurable h.choose_spec.1 h.choose_spec.2 (μ N M) (μ N M)

def transfer (β : ℝ) (S : Sectors) (N M : ℕ) [NeZero N] [NeZero M] :
    Lp ℝ 2 (μ N M) →L[ℝ] Lp ℝ 2 (μ N M) := (S.even.top M)⁻¹ • bare β N M

theorem bare_ae (β : ℝ) (v : Lp ℝ 2 (μ N M)) :
    ⇑(bare β N M v) =ᵐ[μ N M] kernelFun (plain β) (μ N M) v :=
  coeFn_kernelCLM _ _ _ _ _ _ _ _

theorem bare_sym (β : ℝ) (N M : ℕ) [NeZero N] [NeZero M] :
    (bare β N M).IsSymmetric :=
  (MassGap.SlabTransferAdjoint.isSelfAdjoint_kernelCLM_of_symm _ _ _ _ _ _ (plain_sym β)).isSymmetric

theorem bare_eigen {v : Lp ℝ 2 (μ N M)} {a : ℝ}
    (h : kernelFun (plain β) (μ N M) v =ᵐ[μ N M] fun x => a * v x) :
    bare β N M v = a • v := by
  apply Lp.ext
  filter_upwards [bare_ae β v,h,Lp.coeFn_smul a v] with x h1 h2 h3
  rw [h1,h2,h3]
  rfl

theorem bare_trace (β : ℝ) (N M : ℕ) [NeZero N] [NeZero M] {t : ℕ} (ht : 1 ≤ t) :
    ChaineHaar.Noyau.cyc (μ N M) (plain β) t = YM.Copies.boxZ β N false M t := by
  obtain ⟨k,rfl⟩ : ∃ k, t = k+1 := ⟨t-1,by omega⟩
  rw [(both_traces β N M ht).1,
    ← twisted_cycle _ (plain_bounded β) measurable_id ht]
  exact (PlanLean2.traceTordue_id _ _ _).symm

theorem transfer_norm (hb : 0 < β) (hw : WilsonTraces N β S) :
    ‖transfer β S N M‖ ≤ 1 := by
  have hm := NeZero.pos M
  have hp := S.even.top_pos M hm
  obtain ⟨I,b,l,hl,he,h⟩ := Mercer.spectrum (μ N M) (plain_cont β) (plain_sym β)
    (YM.Copies.noyau_nnKernel hb.le wall)
  have ht (i : I) : 0 ≤ l i ∧ l i ≤ S.even.top M := by
    refine ⟨hl i,?_⟩
    by_contra! hlt
    obtain ⟨k,hk⟩ := pow_unbounded_of_one_lt (2 * (1 + S.even.r M 1)) ((one_lt_div hp).mpr hlt)
    have h1 : 1 ≤ k := by
      by_contra! h0
      rw [show k = 0 by omega,pow_zero] at hk
      linarith [S.even.r_nonneg hm le_rfl]
    have hu := le_hasSum (h k h1) i fun j _ => pow_nonneg (hl j) k
    rw [bare_trace β N M h1,(hw M k hm h1).1] at hu
    have hh : l i ^ k ≤ 2 * S.even.Y M k := by linarith only [hu,S.lt M k hm h1]
    rw [S.even.form M k hm h1] at hh
    rw [div_pow] at hk
    have hi := mul_le_mul_of_nonneg_left (S.even.anti hm le_rfl h1) (pow_pos hp k).le
    linarith only [hh,hi,(lt_div_iff₀ (pow_pos hp k)).mp hk]
  have hz := norm_le b (bare β N M) (bare_sym β N M) (fun i => bare_eigen (he i)) hp ht
  rw [transfer,norm_smul,Real.norm_eq_abs,abs_of_pos (inv_pos.mpr hp)]
  exact (inv_mul_le_iff₀ hp).mpr (by simpa using hz)

#print axioms transfer_norm
end Tension.Detect
