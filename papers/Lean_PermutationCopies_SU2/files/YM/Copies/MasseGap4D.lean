import YM.Copies.Masse4D
import Grand.PortWilson

/-!
# NEW FILE. SU(2) lattice gauge theory in four dimensions: a gap uniform in the lattice spacing, from ONE inequality

This file assembles the public renormalization theorem (with a weaker hypothesis on the gauge group), the 768 permuted
copies of SU(2), and the one-box theorem of the project (`Grand/PortWilson.lean`).
`M4` (in `Masse4D.lean`) is the only hypothesis: a strict inequality between two limits which exist (`m4_well_posed`).
It is NOT proved. The conclusion `UniformGap` is about lattice theories only.
-/
namespace YM.Copies

/-- The one-box theorem. -/
theorem oneBox_proved : OneBox := by
  intro β _ n hn h4 hR
  exact OneSmallBox.ratioTestGapOnly β hn h4 hR

/-- **M4 implies a gap uniform in the volume and in the lattice spacing.** -/
theorem uniformGap_of_M4 (h4 : M4) : UniformGap := chaine_4D oneBox_proved h4
end YM.Copies

#print axioms YM.Copies.oneBox_proved
#print axioms YM.Copies.m4_well_posed
#print axioms YM.Copies.uniformGap_of_M4
