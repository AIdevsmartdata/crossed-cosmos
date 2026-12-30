import NuitDisqueStabilite
import NuitDisqueMouvement
import NuitHistoireRemplit

/-!
Physical specialization of the stability theorem to the simultaneous
81-sheet update. The quotient is unchanged. The only remaining filling
condition is a leading-array comparison for the smooth extension with
a small-chord margin, with no row masks or probability statements.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {u r B σ C Λ : ℝ} {Q : Rep G81 n} {m : ℕ}

def Approximation (Q : Rep G81 n) (m : ℕ) (u r : ℝ) : Prop :=
  ∃ f : ℝ → ℝ, Collar.SmoothDisk f ∧ ∀ y : Carre.Fine n,
    (∃ v, pass u (fill y v)) → ∃ v,
      (∀ p ∈ tested n, G81.chord (faceValue (fill (flip y) v) p) + 8*r ≤ Q.p.threshold) ∧
      Mode.Close Q m (centers n) (fill (flip y) v) f

theorem Cost.mesh (h : Cost Q m B r σ C Λ) (A : Action n) (hut : u ≤ Q.p.threshold)
    (ha : ∀ U, A.L U = ∑ x ∈ centers n, Cut.loc Q m x U) :
    Collar.Mesh (A.D u Q.p.threshold hut) Q m (centers n) (tested n) fill B 1 r (2*r) σ C Λ where
  haar := rfl
  Bpos := h.Bpos
  eps := zero_le_one
  small := by norm_num
  rad := h.rad
  short := h.short
  price := by simpa only [one_mul] using h.price
  beta := h.beta
  coupling := h.coupling
  bounds := h.bounds
  atom := by simpa only [one_mul] using h.atom
  variation := h.variation
  rate := by have := h.rad; positivity
  local_cost _ _ := ha _
  motion y v w := fill_motion y v w h.rad.le
  loose := by
    rintro y ⟨v,hv⟩ w hw
    exact ⟨preserve_compatible (v := v) (y := y) hv.1 w,hw⟩

def Cost.stable (h : Cost Q m B r σ C Λ) (A : Action n) (hut : u ≤ Q.p.threshold)
    (ha : ∀ U, A.L U = ∑ x ∈ centers n, Cut.loc Q m x U)
    (he : Approximation Q m u r) : Collar.Stable (A.D u Q.p.threshold hut) B 1 r := by
  apply (h.mesh A hut ha).stable
  obtain ⟨f,hf,he'⟩ := he
  refine ⟨f,hf,?_⟩
  intro y hy
  obtain ⟨v,hv,hx⟩ := he' y hy
  refine ⟨v,active_patch h.room (fill (flip y) v) ?_,?_,hx⟩
  · intro p hp
    linarith only [hv p hp,h.rad]
  · intro p hp
    rw [show 4*(2*r) = 8*r by ring]
    exact hv p hp

#print axioms Cost.stable
end Disk.Engine.Patch81
