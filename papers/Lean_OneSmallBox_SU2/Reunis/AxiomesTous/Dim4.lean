import CheckPlanA2
import D4
import Grand.Matrices
import Grand.Rapport
import Grand.MemoireMatrices

/-! Axioms of the final theorems, dimension 4. -/

-- one box test on abstract partition functions (Statement4D.lean)
#print axioms CheckStatement4D.test
#print axioms CheckStatement4D.testWithoutTwist
#print axioms CheckStatement4D.testAllSections
#print axioms CheckStatement4D.otherPairs
#print axioms CheckStatement4D.examples
#print axioms CheckStatement4D.formsAgree
#print axioms CheckStatement4D.operatorTest
#print axioms CheckStatement4D.operatorTestWithoutTwist
#print axioms PlanLean2.test4DSansTorsion
#print axioms PlanLean2.test4D

-- SU(2), the earlier 4D file (namespace D4)
#print axioms D4.RaccordHaar.vers_transfert
#print axioms D4.Limite4D.Cylindre.limite_periodique_liens
#print axioms D4.TYAube.loi_aire
#print axioms D4.QuatreVersSix.cible_haar
#print axioms D4.DamierSU2.cible_436
#print axioms D4.DamierSU2.transfert_436
#print axioms D4.DamierSU2.locale_436
#print axioms D4.DamierSU2.aire_436

-- junction of the two (Grand/, statements of StatementGrand.lean)
#print axioms Grand.boites
#print axioms Grand.entree
#print axioms Grand.entree_lambda
#print axioms Grand.entree_valeur_propre
#print axioms Grand.une_boite_rapport
#print axioms OneSmallBox.Bridge.Z_eq
#print axioms OneSmallBox.Bridge.oneBoxRatio_iff
#print axioms OneSmallBox.Bridge.ratioAtZero
#print axioms OneSmallBox.Bridge.wilsonMeasure_isProbability
#print axioms OneSmallBox.Bridge.memoryAtZero
#print axioms OneSmallBox.Bridge.transferKernel_eq
#print axioms OneSmallBox.Bridge.kernelReadsLattice
#print axioms OneSmallBox.Bridge.mean_eq
#print axioms OneSmallBox.Bridge.mean_shift
#print axioms OneSmallBox.Bridge.gap_of_sortie
#print axioms OneSmallBox.Bridge.limitConclusion_of_quat
#print axioms OneSmallBox.Bridge.areaConclusion_of_quat
#print axioms OneSmallBox.Bridge.conclusions_of_quat

-- test (M), the mutual information of two sections
#print axioms Grand.hs_le_of_information
#print axioms Grand.cyc_le_of_information
#print axioms Grand.loiSections_eq
#print axioms Grand.une_boite_memoire
#print axioms OneSmallBox.Bridge.wilsonMeasure_eq
#print axioms OneSmallBox.Bridge.sectionsLaw_eq
#print axioms OneSmallBox.Bridge.sectionsInformation_eq
#print axioms OneSmallBox.Bridge.sectionsLaw_density
#print axioms OneSmallBox.memoryTest
