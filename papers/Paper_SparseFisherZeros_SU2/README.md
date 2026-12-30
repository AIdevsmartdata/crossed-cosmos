# Sparse Fisher zeros, mean plaquettes and the gap of lattice Yang–Mills theory

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.0, 30 December 2026. DOI 10.5281/zenodo.25803786. Text and data: CC BY 4.0. Lean sources: Apache-2.0.

Zenodo: [10.5281/zenodo.25803786](https://doi.org/10.5281/zenodo.25803786)

We study four-dimensional SU(2) Wilson lattice gauge theory at fixed lattice spacing. If, for infinitely many sizes N, the pressure difference between the periodic cubes of sides N and 2N has at most N^η distinct poles, η < 1, at complex distance less than c/log N from a real coupling interval [0,B], then the transfer matrix has a gap on [0,B] that is uniform in the volume. The constant c > 0 can be arbitrarily small and the sizes arbitrarily sparse. With one cube in each dyadic block, zeros of the partition function are tolerated at distance c/(log L log log L). Without any hypothesis, the zeros stay at distance much larger than L^(-4) from every coupling at which the pressure is differentiable, and at least about L^(-2) from almost every coupling along dyadic sizes. We also give a Lean-checked form of the test that compares two cubes through their mean plaquettes, a conditional descent in the coupling, and measurements on cube pairs up to sides 12 and 24: the slope is positive wherever its sign is resolved, and largest in the crossover.

## What is not proved

No bound on the zeros of SU(2) at intermediate coupling is proved, nor the slope bound of the descent. Everything is at fixed lattice coupling. Nothing is said on the continuum limit, and this is not a solution of the Clay problem.

## Earlier work

The propagation argument is due to Penrose and Lebowitz (1974). For lattice gauge theory see Bhattacharjee et al. (2026) and the notes of A. Canli (December 2026), who has the criterion with zero-free discs of radius c/log n at all large dyadic sizes, the mean-plaquette identity, and a study of the sign of the plaquette difference. The statement that a gap can be lost only if zeros pinch the real axis is in our note of 29 December 2026 (10.5281/zenodo.25734610). The question was raised by Y. Meurice. What is added here is the tolerance to many poles, the sparse sizes, the summation over scales, the Lean proofs and the measurements. No claim of priority is made.

## Files

* [Article](sparse-fisher-zeros-mean-plaquettes.pdf). Section 1 states the results and what was known before. Sections 2 to 5 give the proofs, Section 6 an example showing what positivity alone cannot give, Section 7 the two-cube test, Section 8 the measurements, Section 9 the comparison with earlier work.
* [LaTeX source, program and data](source-and-data/). `data/cubes_slice1.txt` holds the 92 output lines behind the table, `programs/lire_cubes.py` recomputes it (numpy), `programs/elmagcv.c` is the heat-bath program with zero-mean control variates.
* [Lean 4 sources](lean/), Lean 4.32.0, 38 modules, no `sorry`, three standard axioms. They cover the two-cube comparison, the plaquette identity, the integral test and the conditional descent. The entry hypothesis and the slope bound are assumptions there. The theorems on zeros are proved on paper only.

## Authorship and review

The author proposed ideas, leads and analogies, among them the question whether the obstruction in the middle is a true singularity or a fast but regular crossover, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
