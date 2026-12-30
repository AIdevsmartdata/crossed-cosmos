import NuitDisqueCentre
import NuitDisqueVoisinage
import NuitCoupeMasque

/-!
Physical stability from one discretized smooth extension per admissible
collar. Only the extension centre carries an array approximation. The
variation on the whole tube, including the cost of the retained series,
is derived from link perturbations.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Collar
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData YM.Copies Disk.Cut MeasureTheory
open scoped Matrix.Norms.Frobenius ContDiff
set_option maxHeartbeats 850000

variable {G : Gauge} {n : Side} {I Y : Type} [Fintype I]

def SmoothDisk (f : ℝ → ℝ) : Prop :=
  ∃ η : ℝ, 0 < η ∧ 4 * η < Profile.radius ∧
    ContDiff ℝ ∞ f ∧ (∀ r ≤ η, f r = 0) ∧ (∀ r ≥ Profile.radius - η, f r = 1) ∧
    Disk.Axis.polarEnergy f < 45.6

def chosen : ℝ → ℝ := Disk.Axis.competitor.choose

lemma chosen_smooth : SmoothDisk chosen := Disk.Axis.competitor.choose_spec

structure Mesh (D : Core Y (I → S.El)) (Q : Rep G n) (m : ℕ)
    (mask : Finset (Site n)) (tested : Finset (Face (Per n)))
    (put : Y → (I → S.El) → Config G n) (B ε r ρ σ C Λ : ℝ) : Prop where
  haar : D.dv = Measure.pi (fun _ : I => S.probHaar)
  Bpos : 0 < B
  eps : 0 ≤ ε
  small : 3 * ε ≤ 81 / 5
  rad : 0 < r
  short : r ≤ 1
  price : volumeCost S (Fintype.card I) r ≤ ε * B
  beta : 0 ≤ Q.beta
  coupling : Q.beta ≤ 1.0005*81*B
  bounds : Q.path.Bounds Q.clip σ C Λ
  atom : mask.card * toll C Λ Q.beta Q.p.threshold ≤ ε * B
  variation : bill Q C m mask ρ ≤ 0.1 * 81 * B
  rate : 0 ≤ ρ
  local_cost : ∀ y v, D.L y v = ∑ x ∈ mask, loc Q m x (put y v)
  motion : ∀ y v w, (∀ i, S.chord (w i * (v i)⁻¹) ≤ r) →
    ∀ e, step G (put y w e) (put y v e) ≤ ρ
  loose : ∀ y, (∃ v, D.A y v) → ∀ w,
    (∀ p ∈ tested, G.chord (faceValue (put (D.C y) w) p) ≤ Q.p.threshold) → D.T (D.C y) w

variable {D : Core Y (I → S.El)} {Q : Rep G n} {m : ℕ}
    {mask : Finset (Site n)} {tested : Finset (Face (Per n))}
    {put : Y → (I → S.El) → Config G n} {B ε r ρ σ C Λ : ℝ}

def Extensions (D : Core Y (I → S.El)) (Q : Rep G n) (m : ℕ)
    (mask : Finset (Site n)) (tested : Finset (Face (Per n)))
    (put : Y → (I → S.El) → Config G n) (ρ : ℝ) : Prop :=
  ∃ f : ℝ → ℝ, SmoothDisk f ∧ ∀ y, (∃ v, D.A y v) → ∃ v,
    Active Q mask (put (D.C y) v) ∧
    (∀ p ∈ tested, G.chord (faceValue (put (D.C y) v) p) + 4*ρ ≤ Q.p.threshold) ∧
    Mode.Close Q m mask (put (D.C y) v) f

def Mesh.stable (h : Mesh D Q m mask tested put B ε r ρ σ C Λ)
    (he : Extensions D Q m mask tested put ρ) : Stable D B ε r where
  haar := h.haar
  Bpos := h.Bpos
  eps := h.eps
  small := h.small
  rad := h.rad
  short := h.short
  bill := h.price
  kinetic y v := kinetic Q m mask (put y v)
  pos y v _ := kinetic_nonneg Q h.beta m mask _
  remainder y v _ := by
    rw [h.local_cost]
    exact (mask_toll Q h.bounds m mask _).trans h.atom
  centers := by
    obtain ⟨f,⟨η,hη,hη',hs,h₀,h₁,hf⟩,hf'⟩ := he
    intro y hy
    obtain ⟨v,hk,hp,hx⟩ := hf' y hy
    refine ⟨v,hx.cost h.beta h.coupling h.Bpos h.bounds.metric hf,?_⟩
    intro w hw
    have hh := h.motion (D.C y) v w hw
    refine ⟨h.loose y hy w ?_,(kinetic_change Q h.beta h.bounds m mask hh h.rate hk).trans
      h.variation⟩
    intro p hpt
    exact (step_chord G _ _).trans ((add_le_add le_rfl (change_face hh p)).trans (hp p hpt))

#print axioms Mesh.stable
end Disk.Collar
