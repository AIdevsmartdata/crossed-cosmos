import NuitHistoire
import NuitGazFamille

/-! The two contracts hold for each reading of the same selected family. -/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

open Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.Shoot YM.RG.Supply YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open Org Roost Legato
set_option maxRecDepth 8192
set_option maxHeartbeats 4800000

variable {s : Sheet G81} {D : Rolls s} {θ : Protection D} {M C : ℝ} {k m : ℕ}

theorem family81_C_complete (hist : HasProfiles81 θ M C k m) (hC : 0 < C) (read : Reading) :
    ContractC (family81 θ M C k m read) :=
  family81_C hist (NuitHistoire.seed s D θ (((m:ℝ)+1)*C) k (by positivity)) read

theorem gasFamilies81_AC :
    ∃ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (M C : ℝ) (k : ℕ),
      s.kernel.penalty = 401 ∧ 0 < M ∧ 0 < C ∧ ∀ m : ℕ, ∀ read : Reading,
        (∀ᶠ B : ℝ in atTop, ∃ r, family81 θ M C k m read B r) ∧
        ContractA (family81 θ M C k m read) ∧ ContractC (family81 θ M C k m read) := by
  obtain ⟨s,D,θ,M,C,k,hp,hm,hc,common⟩ := NuitHistoire.common
  exact ⟨s,D,θ,M,C,k,hp,hm,hc,fun m read =>
    ⟨family81_exists (common m) read, family81_A θ hm hc k m read,
      family81_C_complete (common m) hc read⟩⟩

#print axioms family81_C_complete
#print axioms gasFamilies81_AC
end TwistedSlab
