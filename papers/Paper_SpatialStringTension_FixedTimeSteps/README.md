# The spatial string tension of the SU(2) Wilson model with a fixed number of time steps

- Version 1.1, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25730674](https://doi.org/10.5281/zenodo.25730674) (previous version: [10.5281/zenodo.25702665](https://doi.org/10.5281/zenodo.25702665))
- Licence: CC BY 4.0

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models of two companies, and checked by other runs of models from the same two companies. No mathematician has reviewed the text and it is not peer reviewed.

## Changes in version 1.1

A sentence about simulations without a source is removed from Remark 5.3, which is a heuristic. The description now gives the condition on the periods in Theorem 1.2. The theorems and proofs are unchanged.

## Result

The article studies the isotropic SU(2) Wilson measure with two infinite spatial directions and a periodic time direction of s steps, at fixed lattice spacing. The integer s ≥ 1 is fixed. W(a,b) is the expectation of the normalized trace around a spatial rectangle with sides a and b in one layer.

- Theorem 1.1. For s = 1, −β log W(a,b)/(ab) tends to 3/2 as β tends to infinity, uniformly on all rectangles.
- Theorem 1.2. For every fixed s there is an explicit function L_s(a,b) such that −β log W(a,b)/(ab) = L_s(a,b) + O(ab β^(−1/16) (log β)^(3/4)) as long as the last term is small. The bound is uniform over all tori with both spatial periods at least β^(1/8) + 1. For s ≥ 2 the limit L_s(a,b) is larger than 3/(2s) for every rectangle.
- Theorem 1.3. For every fixed s the spatial string tension σ exists for large β and βσ tends to 3/(2s). The same limit holds for −β log W(a,b)/(ab) when β and min(a,b) tend to infinity together.

- Theorem 6.1. At each fixed s the approximation by L_s(a,b) holds with error tending to zero uniformly over all positive integer side lengths. For fixed width a and any diverging length b, −β log W(a,b)/b tends to 3R_s(a)/2 as β and b tend to infinity. Here R_s is the effective resistance across a separation of a lattice steps on the transverse cylinder.

To leading order 3/(2sβ) is the string tension of two-dimensional Yang–Mills theory at inverse coupling sβ. This value was predicted by dimensional reduction (Caselle and D'Adda, 1994). The article gives a proof.

## What is not proved

The number s of time steps and the lattice spacing are fixed. There is no uniformity in s, no continuum limit, no statement at zero temperature and no mass gap for Yang–Mills theory with three or four infinite directions. An area law for spatial loops is not a criterion for the confinement of static charges. The centre symmetry is broken in the states considered. The lower bound on the tension has no rate. The threshold in β is not explicit. We are not aware of an earlier proof of the statement, and we make no claim of priority.

## Relation to the companion articles

The lower bound on the tension uses four results of two companion articles. For s ≥ 2 the proof for long strips also uses a one-site estimate and an even-sector norm estimate from [2]. Appendix A lists these inputs.

- [1] "Exponential decay of correlations in the two ordered phases of the SU(2) Wilson model with one time step", 27 December 2026, Zenodo, doi:10.5281/zenodo.25699497, for s = 1.
- [2] "Exponential decay of correlations in the two ordered phases of the SU(2) Wilson model with a fixed number of time steps", 28 December 2026, Zenodo, doi:10.5281/zenodo.25701259, for s ≥ 2.

Theorem 1.2 and the upper bounds on the tension do not depend on them.

## Files

- `spatial-string-tension-fixed-time-steps.pdf` is the article.
- `spatial-string-tension-fixed-time-steps.tex` is the master file. It reads `00_companion_numbers.tex` and the files `01_model.tex` to `08_bibliography.tex`.
- `00_companion_numbers.tex` contains every number quoted from the two companion articles. It is the only file to change if one of them is renumbered.
- `spatial-string-tension-fixed-time-steps-single-file.tex` is the same text in a single file.
- `programs/` contains the program, the outputs behind the table of Section 7 and the program that builds the table. The folder `programs/not_in_table/` contains two more runs, at β = 256 on 24 × 24 tori. They are not in the table because the torus is too small there for a comparison with infinite volume.

On Zenodo the LaTeX files are in `latex-source.zip` and the programs in `programs.zip`. Either version compiles with pdfLaTeX in three passes.

    pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode spatial-string-tension-fixed-time-steps.tex

## Reading guide

1. Section 1 states the theorems, explains the relation to dimensional reduction and lists related results.
2. Section 2 introduces a transfer operator with two charged lines. It gives the monotonicity of −log W(a,b)/(ab) and an upper bound on W by the weight of odd electric flux.
3. Section 3 proves Theorem 1.2 by a pressure computation with a source.
4. Section 4 follows the weight of odd electric flux along doubled tori. It is the only place where the comparison of two tori from [1] and [2] enters.
5. Section 5 combines these results and contains remarks on scales, on long thin rectangles and on the speed of convergence. The last remark is a heuristic and is marked as not proved.
6. Section 6 proves Theorem 6.1 using two estimates from [2] for s ≥ 2.
7. Section 7 is a numerical illustration. It is not used in the proofs.

## Programs

Python 3 with NumPy is required. For example `python3 -I programs/rectangles.py 64 2 24 6 400 2000 16 11` runs β = 64, s = 2 on a 24 × 24 spatial torus with 16 independent replicas, 400 thermalization sweeps, 2000 sweeps and seed 11, and measures all rectangles with sides up to 6. One sweep is a heat bath pass and three overrelaxation passes over all links, with a measurement every second sweep. Half of the replicas start from random spatial links. The standard errors come from the spread of the replica means. The first line of each output gives its parameters, and the second line checks the mean total action. `python3 -I programs/table.py` rebuilds the table from the outputs. The simulations illustrate the constants L_s(a,b). They prove nothing and supply no hypothesis of a theorem.
