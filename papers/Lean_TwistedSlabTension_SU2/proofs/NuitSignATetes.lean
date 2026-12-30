import NuitSignABase
import NuitAireAPas
import NuitWilsonTout
import NuitCoupeDoublet

/-! Spectral heads on the same Wilson slice. No input on eigenvectors is
assumed in the trace data. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory YM.Copies Area.Wilson TwistedSlab
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

variable {N M : ℕ} [NeZero N] [NeZero M] {β σ : ℝ} {S : Sectors}

def factor (N : ℕ) : ℝ := Real.exp (-(1.51/(N:ℝ)))

omit [NeZero N] [NeZero M] in
lemma tail_rate {V : Sector} (hs : Sectors.Separated V N) (hm : 9*N ≤ M) :
    V.r M M ≤ factor N ^ M := by
  have h := (hs M hm).2 M (by omega)
  rw [factor,← Real.exp_nat_mul,mul_comm (M:ℝ)]
  exact h.trans (mul_le_of_le_one_left (Real.exp_pos _).le (by norm_num))

theorem heads (hb : 0 < β) (hw : WilsonTraces N β S)
    (hd : S.Doublet N σ) (hm : 9*N ≤ M) :
    (∃ ψ, Head (TwoSigns.evenKernel β) (μ N M) (S.even.top M) (factor N) ψ) ∧
    (∃ φ, Head (TwoSigns.signedKernel β) (μ N M) (S.odd.top M) (factor N) φ) := by
  have hn := NeZero.pos N
  have hm' := NeZero.pos M
  have hu : 0 ≤ factor N := (Real.exp_pos _).le
  constructor
  · refine head_of_moments (μ N M) (TwoSigns.even_kernel_cont β)
      (TwoSigns.even_kernel_sym β)
      (noyau_partie_nnKernel hb.le TwoSigns.wall ![true,false,false] 1 (by norm_num))
      hm' ?_ hu (tail_rate hd.1 hm)
    intro t ht
    rw [hw.even_eq hm' ht]
    exact (TwoSigns.even_cycle β hn hm' ht).symm
  · refine head_of_moments (μ N M) (TwoSigns.kernel_cont β)
      (TwoSigns.kernel_sym β)
      (noyau_partie_nnKernel hb.le TwoSigns.wall ![true,false,false] (-1) (by norm_num))
      hm' ?_ hu (tail_rate hd.2.1 hm)
    intro t ht
    refine (TwoSigns.odd_cycle β hn hm' ht).symm.trans ?_
    rw [TwoSigns.odd_eq,
      (hw M t hm' ht).1, (hw M t hm' ht).2]
    ring

#print axioms heads
end Tension.Detect
