# The mean Casimir of the flux between flat walls in four-dimensional SU(2) lattice gauge theory

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.1, 31 December 2026. DOI 10.5281/zenodo.25814328 (version 1.0: 10.5281/zenodo.25810420). Text and data: CC BY 4.0. Programs and Lean sources: Apache-2.0.

Zenodo: [10.5281/zenodo.25814328](https://doi.org/10.5281/zenodo.25814328)

In four-dimensional SU(2) Wilson lattice gauge theory we freeze the lateral wall of a cylinder, a rectangle times a two-dimensional torus, to a flat connection of holonomy h. The curvature of the free energy at h=1 is, up to the factor 4/3, the mean Casimir of the electric flux through the cylinder. If it is small, the partition function hardly depends on h, for every h. Normalized so that classical doubling costs nothing, it equals β for the unit square. We prove that it is at most β−3β/(7β+6) for every rectangle with one side equal to two and the other at least two, at every coupling and for every transverse torus. This bound is checked in Lean 4, with the holonomy already spread over the plaquettes by a gauge transformation of the wall that is done on paper. One open inequality, that a flat median wall is most probable when no flux passes, would extend the bound to all rectangles with both sides at least two and one side even. We prove it at width one, reduce the second-order case that this extension uses to an inequality without flux, and prove the latter in the first case with fluctuating transverse links, the median cut of the square of side two, for β≥7 and even periods at least four. A large abelian flux A can be unwound in SU(2) at a classical cost of at most C A^(3/2). A corresponding bound on the free energy and a monotone, stable comparison with pinned walls, both open, would make nonnegative box stiffnesses vanish along divisibility chains of scales; the comparison contains no rate, but with the first bound it forces a decrease. Two facts separate a small value on flat walls from an area law.

## New in version 1.1

Two further parts are proved in Lean 4. (i) The case of width one (Theorem 6) for SU(2)-valued spins with their Haar measure, at every length, angle and coupling, with an arbitrary finite graph in place of the transverse torus; the proof contains the inequalities of Ginibre and FKG that it uses. (ii) For the lattice cylinder [0,2]×[0,b]×torus, one second derivative controls every angle. The theorems and their proofs are unchanged; the method of the proof of Theorem 6 is now credited to H. Kunz, C.-E. Pfister and P.-A. Vuillermot (1975, 1976) and to F. Dunlop (1976).

## What is not proved

No unconditional bound here improves with the scale, and the comparison inequalities for general rectangles and boxes are open. No area law, no mass gap and no statement on the continuum limit follow, and this is not a solution of the Clay problem. The table of measurements is exploratory and is used in no proof.

## Earlier work

Responses to boundary fields as running couplings are the Schrödinger functional of M. Lüscher, R. Narayanan, P. Weisz, U. Wolff and R. Sommer (1992, 1993). The flux through a box is due to G. 't Hooft (1979). The monotonicity under pinned spins and the passage from monotonicity to a vanishing stiffness are R. Li's for two-dimensional O(N) models (arXiv:2612.44513, December 2026); the section on this passage transposes his argument. The inequalities used are those of J. Ginibre (1970), of C. M. Fortuin, P. W. Kasteleyn and J. Ginibre (1971), and the Gaussian domination of J. Fröhlich, B. Simon and T. Spencer (1976). No claim of priority is made.

## Files

* [Article](mean-casimir-flat-walls.pdf). Section 1 gives the definition and the results, Section 2 the positivity, Section 3 the gluing rules, Section 4 the first doubling, Section 5 rectangles of width one, Section 6 the missing inequality and its first case, Section 7 the route from monotonicity to zero, Section 8 what a small value does not give, Section 9 the measurements.
* [Source, programs and data](source-and-programs/). `cylinder_mc.c` with its output gives the table; `square_check.c` is an independent program for the 2x2 square; `exact_checks.py`, `gaussian_domination.py`, `cube2_flux.c`, `box_flux.c` and `box_flux_table.py` recompute the numbers quoted in the text.
* [Lean 4 sources](lean/), Lean 4.32.0, no `sorry`, three standard axioms, with the replay by the official checker and the run of the independent checker `nanoda`. Their README lists what is formalized and what is not.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The question of what memory the vacuum keeps between two walls is the author's. The statements, the proofs, the programs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
