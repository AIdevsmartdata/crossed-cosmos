# One inequality on two small boxes, and a spectral gap inside the ordered phases of SU(2) lattice gauge theory with a short periodic axis: a Lean 4 proof

Version 1.0.0, 28 December 2026. Kévin Rémondière (independent researcher, ORCID 0009-0008-2443-7166). Licence: Apache-2.0. Zenodo: [10.5281/zenodo.25703205](https://doi.org/10.5281/zenodo.25703205).

**Authorship.** The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the files.

**In one paragraph.** Three articles on the SU(2) Wilson model in three dimensions with one short periodic axis share one step. They are [one time step](https://doi.org/10.5281/zenodo.25699497), [any fixed number of time steps](https://doi.org/10.5281/zenodo.25701259) and [growing time periods at high temperature](https://doi.org/10.5281/zenodo.25702893). The step says that one inequality between partition functions of two small boxes implies a gap of the transfer operator on every larger slice, uniformly in the slice and in the number of time steps. These files check it with Lean 4 for the Haar integrals themselves, in the forms which the three articles use. They also contain a second criterion, which gives two vacua and a gap above them. There is no `sorry`, and no axiom beyond the three usual ones of Mathlib. **The inequality is a hypothesis.** The articles prove it for large β by an analysis which is not in Lean, so these files do not verify the main theorems of the articles. The lattice spacing is fixed, one axis is short, and nothing is said about zero temperature, a continuum limit or dimension four. This is not the Clay problem.

## Start here

| File | Content |
|---|---|
| `Statement.lean` | Eight statements alone, in English, with 2 × 2 complex matrices and `import Mathlib` only: all the definitions that they need, and no proof of them. |
| `CheckStatement.lean` | Proves the eight statements from the folders `TwoPhase` and `OneBox` and from `Haar3.lean`. |
| `TwoPhase/` | The proofs, in twelve modules. `Doubling`, `Rates`, `Examples` are the abstract criteria on sums of powers; `Kernels`, `Planes`, `Proofs`, `Untwisted`, `Reading`, `Thick`, `ThickReading` apply them to SU(2); `Theta` is about the series S. `Criteria` holds a second form of the two criteria, for all real β and even widths, with unit quaternions. Some names in this folder are French. |
| `OneBox/` | Five modules of the deposit [10.5281/zenodo.25701243](https://doi.org/10.5281/zenodo.25701243), without any change. |
| `Haar3.lean` | The file of the deposit [10.5281/zenodo.25628350](https://doi.org/10.5281/zenodo.25628350), without any change: Haar integrals, twists, transfer kernels, exchange of the axes. |
| `NOTICE`, `NOTICE.Haar3`, `LICENSE` | Origin of the reused files; the licence. |
| `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` | Lean 4.34.0 and Mathlib at the revision `5ed2965256430c3649e86755f9576b54eca72435`. |
| `receipts/` | Output of the checkers on these files, and the script that runs them. |
| `SHA256SUMS` | Checksums: `sha256sum -c SHA256SUMS`. |

## The statements

The box `s × a × b` has a short axis with `s ≥ 1` sites. `Z(a,b)` is its ordinary partition function at the coupling `β ≥ 0`, `P(a,b)` is a quarter of the sum of its eight partition functions with centre twists, and `W(a,b)` is half of the sum over the four twists of the two planes which contain the short axis. The transfer operator acts on the slices `s × L`. The neutral sector consists of the functions which are even under the centre symmetry of both axes of the slice.

**1. The form of the articles** (`NeutralGapFromOneBox`). Let `0 < h ≤ 1/4` and `l ≥ 2`. If for this one `l`

    P(l, 2l)²  ≤  (1 + h) P(2l, 2l) ,

then on every slice `s × L` with `L ≥ 2l` the transfer operator has in the neutral sector the gap `(1/6 + log(1/(4h))) / l`. For `h = 1/4`, that is with the constant `5/4` of the articles, the gap is `1/(6l)`. Bounds on the traces `P(u, L)` for `u ≥ L/2` are part of the conclusion.

**1'. With an order parameter** (`NeutralGapFromOrder`). The same conclusion from the ordinary partition functions and the correlation of an odd observable at half a period. This is the form which the first two articles verify. **1''** (`SignIsOdd`): the sign of the articles is an odd observable. **1'''** (`NeutralGapFromThickOrder`): the same with an observable which reads several layers. This is the form of the third article.

**2. Two vacua** (`TwoVacuaFromOneBox`). If `W(6l, 8l)⁴ ≤ 1.094 W(8l, 8l)³` for one `l ≥ 1`, then on every slice `s × L` with `L ≥ 8l` the transfer operator has exactly two eigenvalues above a gap `3/(16l)`, one even and one odd under the centre symmetry. Their relative distance is at most `exp(-3L/(32l))`. This criterion is not in the three articles. In it `W` keeps only the untwisted sector of the plane of the two long axes. It is not the mean over all eight twists, which other texts of the same author also call `W`.

**3. The kernel is the right one** (`KernelReadsLattice`). The partition functions, with all their twists, are the traces of the powers of the kernel written in `Statement.lean`.

**4. The limit of the articles is below the threshold** (`LimitBelowThreshold`). `S(u)²/S(2u) < 5/4` for every `u ≥ 1`, where `S(u) = Σ_{d≥1} exp(-(d²-1)u)`. The convergence of the ratio of partition functions to this limit is not in Lean.

**5. A warning** (`FalseAtZero`). At `β = 0` both inequalities are false for all sizes. They describe the ordered phase.

The gap of statement 1 is larger than the rate `log(1/(3.71 h)) / l` which the articles state. For `h = 1/4` it is `0.167/l` instead of `0.075/l`.

## What is NOT proved here

1. **The two inequalities at any coupling.** They are hypotheses. The abstract hypotheses are satisfied by a model with two levels (`TwoPhase/Examples.lean`), so they do not contradict each other.
2. **The rest of the three articles**, and in particular nothing on Gibbs states. Two eigenvalues close to each other on every finite slice are not two states in infinite volume. Not in Lean: the order of the temporal loops, the limit of the ratio of partition functions, the states in infinite volume and the decay of their correlations.
3. That the sign of a blocked column in the third article satisfies the structure `OddThickObservable` of statement 1'''.
4. The proof is not the one of the articles line by line. For statements 1' and 1''' the Lean proof uses the Cauchy–Schwarz inequality where the articles use involutions on Hilbert–Schmidt operators, Schatten norms and Hölder's inequality. No error was found in the corresponding sections of the articles.
5. The Lean kernel checks that the proofs prove the statements as written. It does not check that the statements are the right ones. `Statement.lean` is there so that a reader can judge that.

## How to check

    lake exe cache get
    lake build
    sha256sum -c SHA256SUMS

After Mathlib the build took eleven minutes on a shared machine with 23 cores, most of it for `Haar3.lean`. `lake build` prints the axioms of the main theorems: `propext`, `Classical.choice`, `Quot.sound`.

The files were also checked by two independent programs (`receipts/second_kernels.txt`). lean4lean accepts all twenty modules. nanoda accepts the 48,370 declarations on which the main theorems depend, with the three usual axioms only. Three false statements, slipped in on purpose, were refused.
