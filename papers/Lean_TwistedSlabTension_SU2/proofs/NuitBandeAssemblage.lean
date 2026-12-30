import NuitBandeCouture

/-! A single marked kernel works for every admissible circumference. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
set_option maxHeartbeats 690000

theorem sewing_of
    (laws : ∀ {X U : Type} [MeasurableSpace X] [MeasurableSpace U]
      (μ : Measure X) (ν : Measure U) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν],
      Laws μ ν) : Sewing := by
  intro X U _ _ _ μ ν _ _ K a w F hw hi hr hk hs hm hb hf hc
  obtain ⟨n,rfl⟩ := Nat.exists_eq_add_of_le' hw
  have h := laws μ ν
  have ha := good_wt hm hb
  have hF : Good F := ⟨hf,hc⟩
  have hp := h.reverse_power ha hk hs
  refine ⟨_,h.bounded _ ((ha (n+1)).mul hF),?_⟩
  intro v hv _
  constructor
  · obtain ⟨r,er⟩ : ∃ r, v = n+1+(r+1) := ⟨v-(n+1)-1,by omega⟩
    subst v
    rw [show n+1+(r+1)-(n+1) = r+1 by omega]
    exact h.one_strip ha hp n r F hF
  · by_cases hv' : v = n+1+(n+1)
    · subst v
      rw [Nat.sub_self]
      exact h.touching ha hi hr n F hF
    · obtain ⟨r,er⟩ : ∃ r, v = n+1+(r+1+(n+1)) := ⟨v-2*(n+1)-1,by omega⟩
      subst v
      rw [show n+1+(r+1+(n+1))-(n+1+(n+1)) = r+1 by omega]
      exact h.two_strips ha hp hi hr n r F hF

#print axioms sewing_of
end Tension.Strip.Path
