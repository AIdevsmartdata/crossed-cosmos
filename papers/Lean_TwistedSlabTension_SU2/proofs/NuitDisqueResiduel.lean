import NuitDisqueConcordance
import NuitHistoireZone
import NuitGazTypique81

/-!
The reflected half integrals give the reference probability bound. A common
one-tile frame is required on each sufficiently late observation mesh.
The four real insertions are then read on the physical Wilson field.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab Disk.Wilson
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1300000
set_option maxRecDepth 6200

variable {S : Sheet G81} {D : Rolls S} {θ : Protection D} {M C : ℝ} {k d : ℕ}

def HasLayouts (θ : Protection D) (M C : ℝ) (k d : ℕ) : Prop :=
  ∀ q : ℝ, 0 < q → ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : YM.RG.History G81)
    (E : GasEngine H.levels H), Profile81 θ M C k d (81*B) b h H E →
    ∀ J : ℕ, max h ⌈200*(81*B) / Real.log 3⌉₊ ≤ J →
      ∃ (Y I : Type) (_ : Fintype I) (P : LayoutData Y I H J h B q),
        P.Coherent (Chain.baseTile (H.S.side h 0)) (testRadius (81*B))

theorem HasLayouts.base (data : HasLayouts θ M C k d)
    (hM : 0 < M) (hC : 0 < C)
    (hd : 2*cellSide S ∣ d+1) : HasBase θ M C k d := by
  intro q hq
  filter_upwards [data q hq,typical_of_pass81 θ hM hC k d hd hq zero_lt_one]
    with B hB ht
  intro b h H E pf J hj
  obtain ⟨Y,I,fin,P,g⟩ := hB b h H E pf J hj
  have hh : h ≤ J := (le_max_left _ _).trans hj
  refine ⟨P.atlas,P.geometry,?_,?_⟩
  · exact ⟨P.induced,g.invariant,g.support,g.symmetry⟩
  · exact ht b h H E pf J hh P.geometry (fun _ => g.passes)

theorem HasLayouts.contract (data : HasLayouts θ M C k d)
    (hM : 0 < M) (hC : 0 < C)
    (hd : 2*cellSide S ∣ d+1)
    (spectral : ContractD (family81 θ M C k d reading)) :
    ContractB (family81 θ M C k d reading) :=
  (data.base hM hC hd).contract hM hC spectral

#print axioms HasLayouts.contract
end Disk.Engine
