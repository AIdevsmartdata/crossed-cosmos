import NuitAireDEntrees
import NuitAireDLoi
import NuitAireDPur
import NuitAireCWilson

/-!
Limit of bare, normalized rectangles at an arbitrary position in the
two short directions. The limiting statement keeps the twist on the
short torus only. There is no claim of a renormalized continuum loop.
-/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open TwistedSlab
set_option maxHeartbeats 850000

def Loops (N : ℕ) (β σ c : ℝ) : Prop :=
  ∀ (a : Short N) (u v : ℕ), 0 < u → 0 < v →
    ∃ ℓ : ℝ, Iterated (ordinary β a) u v ℓ ∧ Iterated (w β a) u v ℓ ∧
      |ℓ| ≤ Real.exp (-((u:ℝ)*v)*σ) ∧ |ℓ| ≤ Real.exp (-(c*u*v)/(N:ℝ)^2)

theorem loops_bound {S : Tension.Sectors} {N : ℕ} (hn : 1 ≤ N) {β σ c : ℝ}
    (hw : WilsonTraces N β S) (ht : HasTension S σ)
    (hd : S.Doublet N σ) (hc : c ≤ (N:ℝ)^2 * σ) : Loops N β σ c := by
  intro a u v hu hv
  have H : Models β a :=
    ⟨fun _ _ h h' => width_model β a hn h h',fun _ h => time_model β a hn h⟩
  obtain ⟨x,hx,hb⟩ := (H.kernels hn hw).uniform hn ht hd hc hu hv
  exact ⟨x,ordinary_limit hn hw a hu hv hx,hx,hb⟩

#print axioms loops_bound
end Area.Wilson
