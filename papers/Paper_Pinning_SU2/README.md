# A pinning inequality for O(4) spins and SU(2) lattice gauge fields at every coupling

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.0, 31 December 2026. DOI 10.5281/zenodo.25814327. Text and data: CC BY 4.0. Programs and Lean sources: Apache-2.0.

Zenodo: [10.5281/zenodo.25814327](https://doi.org/10.5281/zenodo.25814327)

Consider SU(2)-valued, that is O(4), spins on a finite graph with nonnegative couplings, an arbitrary external SU(2) gauge field and arbitrary fixed spins. Integrate out a set of pairwise non-adjacent sites. We prove that at every coupling the density of the remaining spins, at any configuration, is at most the density at the aligned configuration when the fixed spins are aligned and the external field is trivial. The same holds in SU(2) Wilson lattice gauge theory on the block [0,n]×[0,2]^(d−1), for the field on all the walls x₀=1,…,n−1 and for every boundary field, abelian or not. It also holds in blocks of any size, with closed interior loops, for dense walls and special boundary and wall fields, for instance some uniform abelian fluxes. For arbitrary sets of walls we prove a comparison of determinants at large β under conditions on the minimum of the action. In two dimensions the inequality holds for walls at any distances and every β; the proof shows that the weight of a rectangle, as a function of the half trace of its holonomy, has only real zeros, all at most −1. The spin theorem is checked in Lean 4, as is the theorem on [0,n]×[0,2]^(d−1): for n=2 directly on the lattice, and for general n in the form obtained after integrating the links between the walls, a reduction that is on paper.

## What is not proved

In dimension three and higher the inequality for larger blocks with general boundary fields or distant walls is open, except as stated above. The estimate behind the theorems fails when a flux crosses a plaquette shared by two integrated links, by an explicit example. The general inequality would bound the running stiffness of the flux, but would not show that it decays. No area law, no mass gap and no statement on the continuum limit follow, and this is not a solution of the Clay problem.

## Earlier work

When the boundary and wall fields lie in one plane and there is no external field, the inequality follows from the inequalities of J. Ginibre (1970) and of C. M. Fortuin, P. W. Kasteleyn and J. Ginibre (1971), by the method of H. Kunz, C.-E. Pfister and P.-A. Vuillermot (1975, 1976) and of F. Dunlop (1976), which is also used in one of the lemmas. For O(2) spins it is a consequence of Ginibre's inequality. For components of O(N) spins see F. Dunlop and C. M. Newman (1975), F. Dunlop (1976) and B. Lees (2022); that the second Griffiths inequality for invariant observables is open for N ≥ 3 is stated by A. Abdesselam (2022). The coefficientwise product of polynomials with only negative zeros is due to E. Malo (1895).

## Files

* [Article](pinning-inequality.pdf)
* [Source and programs](source-and-programs/): random tests of the two lemmas, the counterexample by quadrature, a Monte Carlo illustration on the cube, the zeros of the two-dimensional weights and of a small three-dimensional cylinder, and their output
* [Lean 4 sources](lean/), Lean 4.32.0, no `sorry`, three standard axioms, with the replay by the official checker and the run of the independent checker `nanoda`. Their README lists what is formalized and what is not

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The picture of a sheet held at some points in the wind, from which the pinning of walls comes, is the author's. The statements, the proofs, the Lean code and the programs were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
