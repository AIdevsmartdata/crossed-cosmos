# Two inequalities on periodic boxes of one size, and a spectral gap in four dimensions

- Version 1.3, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25730235](https://doi.org/10.5281/zenodo.25730235) (previous version: [10.5281/zenodo.25717172](https://doi.org/10.5281/zenodo.25717172))
- Licence: CC BY 4.0

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.

## Changes in version 1.3

The abstract now gives the shape of the box in the test with cuts and speaks of SU(N) instead of any gauge theory. For the group Z2 the two inequalities are not expected at weak coupling in four dimensions, where that theory is deconfined. One cross-reference is corrected. The theorems and proofs are unchanged.

## Changes in version 1.2

Section 7 adds references for the one-box criteria, transport in the coupling, the calculation up to 0.91, and fixed-torus asymptotics. The theorems, proofs and programs are unchanged.

## Changes in version 1.1

The section on earlier criteria now compares more results on purity, mutual information, large rectangular sections, limits and area laws. It distinguishes the two time ratios and identifies statements taken from a previous literature survey. The theorems, proofs and programs are unchanged.

## Result

The article considers partition functions on four-dimensional periodic boxes with twists in a finite abelian group of order N. It assumes that they are symmetric in the four axes (S) and that in each direction they are traces of powers of a positive transfer operator which commutes with three representations of the group (T). SU(N) lattice gauge theory with the Wilson action satisfies both.

- Theorem 1. Two inequalities between partition functions on the boxes (3n/2) × (2n)³ and (2n)⁴, for one multiple n of 4, imply a gap of at least 1/(4n) of the transfer operator on every cubic section of even side at least 8n. For N = 2 the constants are 1 + 1/200 and 1/64, for general N they are 1 + 1/(25N³) and 1/(8N³).
- Theorem 2. Without twists the inequality Z(3n/2, 2n, 2n, 2n)⁴ ≤ 1.014 Z(2n, 2n, 2n, 2n)³ implies a gap of at least 1/(5n) on every rectangular section with even sides at least 2n.
- Section 5. The second inequality follows if the entropy of the transfer state on the section (2n)³ at time n is at most h(3/124), or if two opposite sections of the box share at most 1/31 nat of information. The conclusion also follows if, on the untwisted Wilson box n × (2n)³ with 4 | n, the squared partition function with one temporal cut, divided by the product of those with zero and with two opposite cuts, is at least 40/41.

## What is not proved

**The inequalities are hypotheses.** They are not proved for SU(N) gauge theory at weak coupling, and they have not been measured in four dimensions. There is no continuum limit, no statement on infinite-volume correlations and no mass gap theorem for Yang–Mills theory. Tests of a similar kind have been given by several authors. They are cited, and no claim of priority is made.

## Files

- `one-box-test-four-dimensions.pdf` is the article.
- `one-box-test-four-dimensions.tex` is its source. It compiles with pdfLaTeX in three passes. On Zenodo it is in `latex-source.zip`, and the programs are in `programs.zip`.
- `programs/` contains the programs and their outputs. Their comments and outputs are in French.
- The Lean 4 proof of Theorem 1 for N = 2 and of Theorem 2 is a separate deposit, [10.5281/zenodo.25703390](https://doi.org/10.5281/zenodo.25703390).

## Programs

Python 3 is required, with mpmath for the interval arithmetic and NumPy for the tests on exact models.

- `R1_periodic.py` checks in exact rational arithmetic the comparisons in the proof of Theorem 2, the lower half of Table 1, the last rounds and a threshold of Section 5. Output: `R1_periodic.sortie.txt`.
- `R1_certificat.py` computes the upper half of Table 1 in interval arithmetic with 40 digits, with the rules in `R1_moteur.py`. Outputs: `R1_certificat.sortie.txt`, and `R1_plage.sortie.txt` for every N from 2 to 128. `R1_liste_N2.txt` lists every bound of Step 1 for N = 2 with the rule and the box from which it comes.
- `R1_modele.py`, `R1_melange.py`, `R1_mutations.py` and `R1_lemmes.py` are the controls described in Section 8. They compare the bounds with exact values in solvable models, and test whether a rule made false on purpose is detected. They prove nothing.
- `Information31.lean` checks in Lean 4 a scalar implication used for the information threshold. It is not part of the separate Lean deposit.
