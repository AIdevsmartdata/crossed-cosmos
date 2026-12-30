import NuitSignDTransport
import NuitSignDTick
import NuitSignATransfert
import NuitSignBFlip
import NuitSignABit

/-! Vacuum matrix elements of the physical transfer at arbitrary lists
of times. The observable is selected once, before the observation times. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph
open MeasureTheory Area.Wilson TwistedSlab Detect
open scoped InnerProductSpace
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {N M : ℕ} [NeZero N] [NeZero M] {β σ : ℝ} {S : Sectors}

def Measured (β : ℝ) (N M : ℕ) [NeZero N] [NeZero M] (S : Sectors) : Prop :=
  ∃ (ψ φ : Lp ℝ 2 (μ N M)) (u : Observable (Slice N M)),
    Detected β S N M ψ φ u ∧
    (∀ X, u.val X ∈ ({-1,0,1} : Set ℝ)) ∧
    (∀ᵐ X ∂μ N M, u.val X = Detect.phase (φ X * ψ X)) ∧
    weight ψ u 0 ≤ 2 * (N:ℝ) * S.gap M ∧
    weight ψ u (-1) = weight ψ u 1 ∧ weight ψ u 1 = (1 - weight ψ u 0)/2 ∧
    System (transfer β S N M) (u.act (μ N M)) ψ φ (S.gap M) (loss N (S.gap M)) ∧
    (∀ ts : List ℕ,
      |moment (transfer β S N M) (u.act (μ N M)) ψ ts -
        (if phase ts then 0 else Telegraph.factor (S.gap M) (waits ts))| ≤
          (ts.length:ℝ) * loss N (S.gap M)) ∧
    ∀ ts : List ℝ, (∀ t ∈ ts, 0 ≤ t) →
      |moment (transfer β S N M) (u.act (μ N M)) ψ (ts.map (tick (S.gap M))) -
        telegraph ts| ≤ (ts.length:ℝ) * (loss N (S.gap M) + S.gap M)

theorem measured (hb : 0 < β) (hw : WilsonTraces N β S) (hd : S.Doublet N σ)
    (hm : 9*N ≤ M) (hg : 0 < S.gap M) : Measured β N M S := by
  obtain ⟨ψ,φ,_,hv⟩ := detect hb hw hd hm
  obtain ⟨u,h,hu,hv'⟩ := hv.sign
  have hh : System (transfer β S N M) (u.act (μ N M)) ψ φ (S.gap M) (loss N (S.gap M)) :=
    from_overlap h.even.1 h.odd.1 h.orthogonal hg.le (transfer_norm hb hw)
      h.transfer_even h.transfer_odd (fun x => u.norm_act x) (u.flip φ ψ) h.nonneg h.overlap
  exact ⟨ψ,φ,u,h,hu,hv',h.nodal hu,h.balanced 1,
    by linarith only [h.total hu,h.balanced 1],hh,estimate hh,rescale hh hg⟩

#print axioms measured
end Tension.Telegraph
