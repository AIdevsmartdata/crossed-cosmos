import NuitCoupePlafond
import NuitCoupePaire

/-!
Numerical ceiling for the two low modes, and a normalized spectral
separation from all others. No extrapolation to a growing short period.
-/
set_option autoImplicit false
noncomputable section
namespace Tension.Sectors
open TwistedSlab
set_option maxHeartbeats 650000

variable {S : Sectors} {N : ℕ} {σ : ℝ}

theorem tension_ceiling (hn : 1 ≤ N) (ha : S.Accuracy (9*N) (1.51/(N:ℝ)) σ)
    (hs : (N:ℝ) * S.gap (9*N) ≤ 24/10^10) :
    (N:ℝ)^2 * σ ≤ 55/10^10 := by
  have hp : (0:ℝ) < N := by exact_mod_cast hn
  have hv := (abs_le.mp (ha.1 (9*N) le_rfl)).1
  push_cast at hv
  rw [show -(1.51/(N:ℝ)) * (9*(N:ℝ)) = -13.59 by field_simp; ring] at hv
  have ht := neg_le.mp hv
  have hl := (le_div_iff₀ (by positivity)).mp ht
  linarith only [hl,hs,exp_nine]

def Separated (T : Sector) (N : ℕ) : Prop :=
  ∀ M : ℕ, 9*N ≤ M →
    (∀ i, T.rel M i ≤ Real.exp (-(1.51/(N:ℝ)))) ∧
    ∀ t : ℕ, M ≤ 3*t → T.r M t ≤ (1/2:ℝ)*Real.exp (-(1.51/(N:ℝ))*(t:ℝ))

def Doublet (S : Sectors) (N : ℕ) (σ : ℝ) : Prop :=
  Separated S.even N ∧ Separated S.odd N ∧
  S.Accuracy (9*N) (1.51/(N:ℝ)) σ ∧
  (N:ℝ) * S.gap (9*N) ≤ 24/10^10 ∧ (N:ℝ)^2 * σ ≤ 55/10^10

theorem doublet_of_separation (hn : 1 ≤ N) (ht : HasTension S σ)
    (he : Separated S.even N) (ho : Separated S.odd N)
    (hu : S.odd.Y (9*N) (3*N)^3 ≤ 1.00828 * S.odd.Y (9*N) (9*N))
    (hv : S.even.Y (9*N) (9*N) ≤ (1 + 1/10^13 : ℝ)*S.odd.Y (9*N) (9*N)) :
    S.Doublet N σ := by
  have ha : S.Accuracy (9*N) (1.51/(N:ℝ)) σ :=
    accuracy (by omega) (by positivity) ht (fun M hm => (he M hm).2) (fun M hm => (ho M hm).2)
  have hc := split_ceiling hn hu hv
  exact ⟨he,ho,ha,hc,tension_ceiling hn ha hc⟩

#print axioms doublet_of_separation
end Tension.Sectors
