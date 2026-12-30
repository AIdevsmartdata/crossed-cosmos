import NuitCoupeProfil
import NuitRaccord

/-!
Arbitrary histories are not asserted to work. A single selected family
supplies all calibrations, seed inequalities and Wilson traces.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab

theorem profile_of_inputs (disk : DiskInput) (join : Tension.Strip.AllGlued 81)
    (center : CenterAll) : SlabProfile := by
  obtain ⟨s,D,θ,M,C,k,hp,hm,hc,common⟩ := gasFamilies81_AC
  obtain ⟨m,hd⟩ := disk s D θ M C k hp hm hc common
  obtain ⟨_,A,E⟩ := common m Disk.Engine.reading
  have J : ContractD (family81 θ M C k m Disk.Engine.reading) := family81_D join
  exact slab_profile_of_family hc (all_ranks_of_contracts Tension.proposition_two A
    (Disk.contractB _ hd J) E J center (seed_every_cutoff θ M C k m Disk.Engine.reading hc))

#print axioms profile_of_inputs
end TwistedSlab
