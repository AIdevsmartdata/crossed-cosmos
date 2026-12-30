import Assembler
import PropTwo

namespace TwistedSlab

/-- All four inputs refer to the same admissibility predicate on runs. -/
theorem slab {a : Family} (A : ContractA a) (B : ContractB a)
    (C : ContractC a) (D : ContractD a) : SlabTension :=
  slab_of_contracts Tension.proposition_two A B C D

#print axioms slab
#check slab
#print SlabTension
end TwistedSlab
