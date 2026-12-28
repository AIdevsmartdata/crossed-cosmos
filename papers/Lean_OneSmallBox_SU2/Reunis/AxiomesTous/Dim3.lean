import CheckStatement3D
import CheckLimit

/-! Axioms of the final theorems, dimension 3 (one box test). The `CheckStatement` namespaces of the three packages share names, hence one file per package. -/

-- statements of Statement3D.lean
#print axioms CheckStatement.abstractTest
#print axioms CheckStatement.abstractTest_rectangles
#print axioms CheckStatement.wilsonHypotheses
#print axioms CheckStatement.gapFromOneBox
#print axioms CheckStatement.gapFromOneBox_six
#print axioms CheckStatement.gapFromOneBox_real
#print axioms CheckStatement.kernelReadsLattice
#print axioms CheckStatement.strong_coupling
#print axioms CheckStatement.abstractTest_applies
#print axioms CheckStatement.other_eigenvalues
#print axioms OneBox.wilson_gap
#print axioms OneBox.wilson_gap_even

-- statement of StatementLimit.lean
#print axioms CheckLimit.limitFromOneBox

-- Haar3.lean
#print axioms Haar3.trou_de_une_boite
#print axioms Relecture.chaine_relue_huitieme
#print axioms Relecture.une_boite_relue_huitieme
#print axioms Relecture.universalite_relue
