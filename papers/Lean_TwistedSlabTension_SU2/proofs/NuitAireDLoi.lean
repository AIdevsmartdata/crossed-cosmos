import NuitAireDModele
import NuitAireDBorne
import NuitCoupeDoublet

/-! The area constant is the same one as in the two-sector theorem. -/
set_option autoImplicit false
noncomputable section
namespace Area
open TwistedSlab

theorem RectangleKernels.uniform {S : Tension.Sectors} {w : Readout} {z : ℕ → ℕ → ℕ → ℝ}
    (h : RectangleKernels S w z) {N u v : ℕ} (hn : 1 ≤ N) {σ c : ℝ} (ht : HasTension S σ)
    (hd : S.Doublet N σ) (hc : c ≤ (N:ℝ)^2 * σ) (hu : 0 < u) (hv : 0 < v) :
    ∃ a : ℝ, Iterated w u v a ∧
      |a| ≤ Real.exp (-((u:ℝ)*v)*σ) ∧ |a| ≤ Real.exp (-(c*u*v)/(N:ℝ)^2) := by
  have he : S.even.LightTail (9*N) (1.51/(N:ℝ)) := fun M hm => (hd.1 M hm).2
  obtain ⟨a,ha,hb⟩ := area_law h.mirrors h.compare h.exchange he (by positivity) ht hu hv
  refine ⟨a,ha,hb,hb.trans (Real.exp_le_exp.mpr ?_)⟩
  have hp : (0:ℝ) < N := by exact_mod_cast hn
  apply (le_div_iff₀ (by positivity)).mpr
  linarith only [mul_le_mul_of_nonneg_right hc (by positivity : 0 ≤ (u:ℝ)*v)]

#print axioms RectangleKernels.uniform
end Area
