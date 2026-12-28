# Two inequalities on periodic boxes of one size, and a spectral gap in three dimensions: a Lean 4 proof

Version 1.0.0, 28 December 2026. Kévin Rémondière (independent researcher, ORCID 0009-0008-2443-7166). Licence: Apache-2.0.

**In one paragraph.** These files check with Lean 4 Theorem 1 of the text *Two inequalities on periodic boxes of one size, and a spectral gap in three dimensions* (doi [10.5281/zenodo.25701241](https://doi.org/10.5281/zenodo.25701241)), with its constants 1.026 and 1/10, and its application to SU(2) lattice gauge theory with the Wilson action, for the Haar integrals themselves. Two inequalities between partition functions with centre twists on the boxes `(3n/2) × 2n × 2n` and `2n × 2n × 2n`, for one `n`, imply a gap of the transfer operator on all larger square sections. The gap does not depend on the section. There is no `sorry`, and no axiom beyond the three usual ones of Mathlib. **The two inequalities are hypotheses.** For SU(2) they are proved here only at very strong coupling, where the conclusion is classical. So no mass gap is proved here at any other coupling. There is no continuum limit, and this is not the Clay problem. The code was written by large language models. No mathematician has reviewed it.

## Start here

| File | Content |
|---|---|
| `Statement.lean` | Four statements alone, in English, with 2 × 2 complex matrices and `import Mathlib` only: all the definitions that they need, and no proof of them. |
| `CheckStatement.lean` | Proves the four statements from the folder `OneBox` and `Haar3.lean`. |
| `StatementLimit.lean`, `CheckLimit.lean` | One more statement, on the infinite volume, and its proof. |
| `PROOF.md` | The proof on paper that the Lean files follow, with all its numbers. It is shorter than the proof of the text. |
| `OneBox/` | The proofs, in fourteen modules. `PowerSums`, `Sectors`, `Chain`, `Squares`, `Rectangles`, `Abstract`, `Operators`, `Diagonal` need Mathlib only; the other six apply them to SU(2). |
| `Haar3.lean` | The file of the deposit [10.5281/zenodo.25628350](https://doi.org/10.5281/zenodo.25628350), without any change: Haar integrals, twists, transfer kernels, exchange of the axes, infinite volume. |
| `NOTICE`, `NOTICE.Haar3`, `LICENSE` | Origin of the reused files and proofs; the licence. |
| `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` | Lean 4.34.0 and Mathlib v4.34.0 (revision `5ed2965256430c3649e86755f9576b54eca72435`). |
| `receipts/` | Output of the checkers on these files, and the two scripts that run them. |
| `SHA256SUMS` | Checksums: `sha256sum -c SHA256SUMS`. |

## The statements

Notation: `Z x y z a b c` is a partition function on the periodic box `a × b × c`, with the binary twists `x`, `y`, `z` of the axes 0, 1, 2; `w_h` is the mean of the eight numbers with the signs `(-1)^(h·κ)`, `κ = (x,y,z)`, and `W = w_000`. The two inequalities are

    W(3n/2, 2n, 2n)^4  ≤  1.026 W(2n, 2n, 2n)^3 ,        w_010(3n/2, 2n, 2n)  ≤  W(3n/2, 2n, 2n) / 10 .

**1. The abstract test** (`OneBoxTest.AbstractTest`, proved by `CheckStatement.abstractTest`). Assume (S), the symmetry under permutations of the axes, and (T): on each section and for each twist of the time axis there are a bounded operator `T ≥ 0` on a Hilbert space with `T²` of trace class, and two self-adjoint involutions `C₁`, `C₂`, all commuting, with `Z x y z a b c = Tr (C₂^y C₁^z T^a)`. The lengths are the multiples of a fixed `d ≥ 1` that are at least 2. If the two inequalities hold for one positive multiple `n` of `2d`, and `W(2n,2n,2n) > 0`, then on every section `M × M` with `M ≥ 8n`, `d ∣ M`, the operator `T` without twist has a simple largest eigenvalue `λ₀ > 0`, and

    log (λ₀ / λ₁)  ≥  1 / (12 n) .

Theorem 1 of the text is the case `d = 2` (even lengths, `4 ∣ n`). The remark after it is the case `d = 1` (all lengths at least 2, `n` even).

**2. SU(2) satisfies the hypotheses** (`WilsonHypotheses`, proved by `CheckStatement.wilsonHypotheses`). (S) and (T) hold for the partition functions of SU(2), for `β ≥ 0` and all sides at least 2.

**3. The test for SU(2)** (`GapFromOneBox`, proved by `CheckStatement.gapFromOneBox`). Let `β ≥ 0` and let `n` be positive and even. If the two inequalities hold for the Haar integrals with twists, then on every slice `M × M`, `M ≥ 8n`, the transfer operator has a continuous, strictly positive eigenfunction `ψ` with an eigenvalue `λ₀ > 0`, and `‖T f‖ ≤ λ₀ e^{-1/(12n)} ‖f‖` for every `f` in `L²` orthogonal to `ψ`. The kernel of `T` is written out in `Statement.lean`. The smallest case is `n = 2`: the boxes `3 × 4 × 4` and `4 × 4 × 4`.

**4. The kernel is the right one** (`KernelReadsLattice`, proved by `CheckStatement.kernelReadsLattice`). The partition function of the box `M × M × m` is the trace of the power `m` of this kernel.

**5. Infinite volume** (`LimitFromOneBox` in `StatementLimit.lean`, proved by `CheckLimit.limitFromOneBox`). Under the same two inequalities, `β ≥ 0` and `n` even, there is exactly one linear form which is the limit of the Wilson expectations along the tori with even sides; it has decaying correlations and an area law, with the length `768 n`.

The files prove a little more.
* The gap is `1/(10n)`, on all rectangular sections with both sides at least `6n`: `CheckStatement.abstractTest_rectangles` for the abstract test, `OneBox.wilson_gap` for SU(2) with unit quaternions, `CheckStatement.gapFromOneBox_six` for SU(2) with matrices on the squares.
* For every real `β` the same holds with `4 ∣ n` and even sides: `OneBox.wilson_gap_even`, `CheckStatement.gapFromOneBox_real`.
* `CheckStatement.other_eigenvalues`: every eigenvalue on `L²` other than `λ₀` is at most `λ₀ e^{-m}` in absolute value, if `m` is the gap.
* `CheckStatement.strong_coupling`: the two inequalities hold for `n = 4` and `0 ≤ β ≤ 10⁻⁷`. `CheckStatement.abstractTest_applies`: there SU(2) meets all the hypotheses of the abstract test together. So the hypotheses do not contradict each other.

## What is NOT proved here

1. **The two inequalities at a coupling of physical interest.** They are hypotheses.
2. **Nothing on the limit of a fine lattice.** The gap is counted per lattice step, at a fixed coupling.
3. The other pairs of constants of the text, its extension to finite abelian groups of twists and to SU(N), and its Monte Carlo part.
4. **The proof of the text is not checked line by line.** Lean checks the same theorem by the proof of `PROOF.md`, which has the same ideas and a shorter chain of sections.
5. Statement 5 does not say that the Gibbs measure is unique.
6. The Lean kernel checks that the proofs prove the statements as written. It does not check that the statements are the right ones. `Statement.lean` is there so that a reader can judge that.

## Main names of the folder `OneBox`

| Lean | Meaning |
|---|---|
| `IsPowerSum f` | `f k = ∑ z_j^k` for `k ≥ 2`, with `z_j ≥ 0` |
| `Top f x L s` | `L` is the largest base of `f`, the others are at most `x L` |
| `flux V h₀ h₁ h₂`, `sector V x h₁ h₂` | the signed means `w_h`; the trace over one sector of electric fluxes |
| `Cells V` | (S) and (T) in the form that the proof uses |
| `chain` | from the two inequalities to the square of side `6n` |
| `SquareState`, `SectionState` | the largest base dominates on a section, with the ratio `r` |
| `half_step`, `iterate`, `all_rectangles` | one side longer; doublings; all larger sections |
| `TwistedFamily`, `TransferData` | (S) and (T) with eigenvalues; (T) with operators |
| `one_box_test`, `one_box_test_rectangles`, `one_box_test_operators` | the abstract theorem |
| `wilson_cells`, `wilson_gap`, `limit_from_one_box` | (S) and (T) for SU(2); the gap; infinite volume |

The names and many comments of `Haar3.lean` are French: `Z8` are the eight partition functions, `poids` is `w_h`, `noyau2` the kernel of the transfer operator, `mesTranche2` the measure of a slice.

## What was checked, and how to replay

Checked on 28 December 2026 on exactly the Lean files of this package (their SHA-256 are in both receipts):

| Checker | Result |
|---|---|
| `lake build` in a folder that contained only this package and Mathlib | success, no error, no `sorry` (linter warnings in `Haar3.lean` and `OneBox/Positivity.lean` only); `#print axioms` shows `propext`, `Classical.choice`, `Quot.sound` for every theorem of `CheckStatement.lean` and `CheckLimit.lean` named above |
| lean4lean (commit `d51e8ada`), on the nineteen modules | 3,944 declarations, no error |
| nanoda (commit `7aa17cf6`), on the export of sixteen theorems with everything they use, Mathlib included | 51,404 declarations, no error; any axiom beyond the three is an error |
| two false statements given to the same checkers | refused, as they must be |

The receipts are `receipts/build.txt` and `receipts/second_kernels.txt`. To replay the first one, with [elan](https://github.com/leanprover/elan) installed:

    lake exe cache get
    lake build

Allow 12 GB of memory. With four threads `Haar3.lean` alone takes about ten minutes, the rest about three. The script `receipts/verify_kernels.sh` runs the two independent kernels (five to ten minutes); its first lines say how to install them. The script `receipts/fresh_build.sh` made `receipts/build.txt`.

## Related work

The text quotes the earlier works with their references. The deposit [10.5281/zenodo.25628350](https://doi.org/10.5281/zenodo.25628350) has a theorem with the same two inequalities and the constants 1.02 and 0.06; its file `RELATED.md` has a longer list. The reasoning of `Haar3.lean` comes from public works of other authors, in particular E. W. Sussman and L. Alpöge, and A. Francescato. No priority is claimed for any statement.

## Status

The questions, ideas and intuitions of the author, given as prompts, guided the work. The theorem comes from the text, which was found and written by large language models of two companies and checked by models of three. The Lean files and `PROOF.md` were written by a large language model and checked by the programs named above. No mathematician has reviewed the files and they are not peer reviewed. Corrections are welcome.
