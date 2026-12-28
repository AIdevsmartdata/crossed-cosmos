# Two inequalities on periodic boxes of one size, and a spectral gap in four dimensions: a Lean 4 proof

Version 1.0.0, 28 December 2026. Kévin Rémondière (independent researcher, ORCID 0009-0008-2443-7166). Licence: Apache-2.0.

**Authorship.** The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the files.

**In one paragraph.** These files check with Lean 4 the spectral part of the article *Two inequalities on periodic boxes of one size, and a spectral gap in four dimensions* ([10.5281/zenodo.25703388](https://doi.org/10.5281/zenodo.25703388)): its Theorem 1 for the group {1, −1}, and its Theorem 2, the test without twists. Partition functions on four-dimensional periodic boxes are assumed to be symmetric in the four axes (S) and to be traces of powers of a positive transfer operator (T). Two inequalities between them on two boxes, for one size n, imply a gap of the transfer operator on every larger section, uniformly in the section. There is no `sorry`, and no axiom beyond the three usual ones of Mathlib. **The inequalities are hypotheses, and the partition functions are abstract.** The files do not check that lattice gauge theory satisfies (S) and (T). They prove no mass gap for a gauge theory. The lattice spacing is fixed and there is no continuum limit. This is not the Clay problem.

## Start here

| File | Content |
|---|---|
| `Statement4D.lean` | Eight statements alone, in English, with `import Mathlib` only: all the definitions that they need, and no proof of them. |
| `CheckStatement4D.lean` | Proves the eight statements from the folder `OneBox4`. |
| `PROOF.md` | The proof on paper that the Lean files follow, with its numbers. |
| `OneBox4/` | The proofs, in fourteen modules. `PowerSums`, `Sectors`, `Rules`, `Caps`, `Chain`, `Pairs`, `Larger`, `Rounds` contain the argument; `NoTwist`, `Family`, `Test` go from the hypotheses to the theorems; `Operators`, `Diagonal` pass between eigenvalues and operators; `Examples` holds three families. |
| `numbers.py` | Chooses the decimals in `Pairs.lean` and `Rounds.lean`. It proves nothing. |
| `NOTICE`, `LICENSE` | Origin of the reused files; the licence. |
| `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` | Lean 4.34.0 and Mathlib at the revision `5ed2965256430c3649e86755f9576b54eca72435`. |
| `receipts/` | Output of the checkers on these files, and the script that runs them. Some of its lines are in French. |
| `SHA256SUMS` | Checksums: `sha256sum -c SHA256SUMS`. |

## The statements

Notation: `W` is the mean of the 64 partition functions with twists ±1 in the six planes, and `u₀₁` is the weight of one unit of flux in the plane of the axes 0 and 1. The two inequalities, for one positive multiple `n` of 4, are

    W(3n/2, 2n, 2n, 2n)⁴  ≤  (1 + 1/200) W(2n, 2n, 2n, 2n)³ ,        u₀₁(3n/2, 2n, 2n, 2n)  ≤  W(3n/2, 2n, 2n, 2n) / 64 .

| Lean | Meaning |
|---|---|
| `Test` (1), `OperatorTest` (7) | Theorem 1 of the article for the group {1, −1}: the gap is at least 1/(4n) on the cubic sections of even side M ≥ 8n. Statement 7 is the same with operators on Hilbert spaces. |
| `TestAllSections` (3), second half | **Theorem 2 of the article**: without twists, the constant 1.014 and the gap 1/(5n) on all sections M₁ × M₂ × M₃ with even sides at least 2n. |
| `TestAllSections` (3), first half | More than Theorem 1: the gap 1/(3n) on all sections with even sides at least 4n. |
| `TestWithoutTwist` (2), `OperatorTestWithoutTwist` (8) | An earlier form of Theorem 2, on cubes, with the constant 1.011 and the gap 1/(7n). In the file these two statements are still called "Theorem 2 of the text". |
| `OtherPairs` (4) | Other pairs of constants. The three pairs given in the article after Theorem 1, and five wider ones with the gap 1/(7n) on all sections with even sides at least 4n. |
| `Examples` (5) | A family with (S), (T) and both inequalities for every n, with positive flux and more than one level. Two families without any gap, each of which violates only one of the two inequalities. |
| `FormsAgree` (6) | Hypothesis (T) written with eigenvalues is the same as (T) written with operators. |

## What is NOT proved here

1. **The two inequalities for any gauge theory.** They are hypotheses.
2. That the partition functions of lattice gauge theory satisfy (S) and (T) in four dimensions.
3. Theorem 1 for groups of order N ≥ 3, which the article proves on paper.
4. Section 5 of the article: entropy, information in two opposite sections, and the comparison with one and two cuts.
5. The proof of the article is not checked line by line. Lean checks the same theorems by the proof of `PROOF.md`, which has the same method and one scale fewer.
6. The Lean kernel checks that the proofs prove the statements as written. It does not check that the statements are the right ones. `Statement4D.lean` is there so that a reader can judge that.

## How to check

    lake exe cache get
    lake build
    sha256sum -c SHA256SUMS

After Mathlib the build takes about three minutes. It prints the axioms of the main theorems: `propext`, `Classical.choice`, `Quot.sound`.

The files were also checked by two independent programs (`receipts/second_kernels.txt`). lean4lean accepts all the modules. nanoda accepts the 38,959 declarations on which the main theorems depend, with the three usual axioms only. Three false statements, slipped in on purpose, were refused. One of them is Theorem 1 without its second inequality, which Lean proves to be false. The receipts also list one internal file, `CheckPlanA2.lean`, which repeats Statements 1 and 2 and is not included.
