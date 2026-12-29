import YM.Copies.PieceFinale
import YM.Copies.L7.Aboutissement

/-!
# NEW FILE. SU(2) lattice gauge theory in four dimensions: a gap uniform in the lattice spacing on a small twisted slab

`twisted_slab_gap` has NO hypothesis. It puts together
* the public renormalization theorem, with a weaker hypothesis on the gauge group (`Moteur.lean`, `Limite.lean`),
* the 81 permuted copies of SU(2), which turn boxes of different shapes into sectors of one theory (`BoitesTordues.lean`),
* the comparison of three integrals at the coarsest level (`Pont.lean` and the folder `L7`): `arrival_proved`,
* the test on one box and the passage from traces to the transfer operator (`Familles.lean`, `Operateur.lean`).

The statement `TwistedGap` and its limits are explained in `PieceFinale.lean`: the short sides are finite and short, one unit
of 't Hooft flux goes through the short plane, only the states without electric flux along the long side are covered, and
nothing is said about a theory without lattice.
-/
namespace YM.Copies

/-- **The gap `0.26/N` on the section `N × N × M`, for all the lattice spacings of the sequence and all even `M ≥ 9N`.** -/
theorem twisted_slab_gap : TwistedGap 0.26 := piece_459 L7.arrival_proved
end YM.Copies

#print axioms YM.Copies.twisted_slab_gap
