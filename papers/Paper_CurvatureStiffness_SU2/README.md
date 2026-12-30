# Curvature lowers the stiffness in the four-dimensional Migdal–Kadanoff recursion

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.0, 30 December 2026. DOI 10.5281/zenodo.25807800. Text: CC BY 4.0. Lean sources: Apache-2.0.

Zenodo: [10.5281/zenodo.25807800](https://doi.org/10.5281/zenodo.25807800)

In the four-dimensional Migdal–Kadanoff recursion a plaquette weight f on a compact group is replaced by its fourth power followed by a fourfold convolution. This is exact on hierarchical lattices. Let J be the largest second derivative of −log f along one-parameter subgroups. We prove an explicit one-step bound for J on every compact connected simple Lie group. On SU(2), seen as the unit three-sphere, J drops by at least J/(12+6J) at each step, and by 1/4+O(1/J) for large J. The reason is a transverse curvature deficit that an abelian group does not have. Starting from the Wilson weight at coupling b, the number of steps to a fixed neighborhood of the constant density is 4b+O(log b). As a consequence, for every h>π/(16 log 2) and every sufficiently large depth, one of two partition functions of the model has a zero in the complex coupling plane at distance less than h from the real axis, with real part j/4+O(log j) at depth j. For SU(2) the one-step bound and the exponential decay in the area of the boundary Wilson loop of the hierarchical lattice, at every coupling, are proved in Lean 4, with explicit constants and without hypotheses. For one block of the ordinary Wilson lattice in four dimensions the same argument, checked in Lean as a statement on finite graphs, bounds the second derivatives of the boundary potential with the factor J−J/(12+9J), for every boundary field and at every coupling.

## What is not proved

The estimate in a block of the ordinary Wilson lattice is a single step and cannot be iterated as it stands. Nothing is proved on confinement or on the mass gap of the four-dimensional Wilson theory, nor on the continuum limit, and this is not a solution of the Clay problem.

## Earlier work

Convergence to strong coupling and confinement in this hierarchical model were proved by K. R. Ito (1985) and by V. F. Müller and J. Schiemann (1985, 1987, 1988), the latter on compact groups with a rate estimate. We could read the papers of Müller and Schiemann only in abstract. D. Horn and C. K. Zachos (1983) found the shift 1/4 in a Gaussian approximation. T. Rayn-McLean (October 2026) proved a uniform drift of a heat-kernel parameter for SU(2) with interval arithmetic. The critical width of the zero-free strip and the two-constants method are due to A. Canli (December 2026), who also computed zeros of this model; D. Bhattacharjee et al. have the analogous value for the four-dimensional theory. What is added here is the explicit constant for the full Hessian at every stiffness, the short proof of the lower bound on the flow time, the unconditional theorem on zeros in this model, and the Lean proofs. No claim of priority is made.

## Files

* [Article](curvature-migdal-kadanoff.pdf). Section 1 states the bound, Sections 2 and 3 prove it, Section 4 gives the number of steps, a zero-free strip and the Lean theorem, Section 5 the lower bound on the flow time and the theorem on zeros, Section 6 the estimate in one block of the Wilson lattice.
* [LaTeX source](source/).
* [Lean 4 sources](lean/), Lean 4.32.0, 18 modules, no `sorry`, three standard axioms, with the replay by the official checker and the run of the independent checker `nanoda`.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
