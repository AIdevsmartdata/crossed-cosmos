# Zeros of the partition functions of cubes and the volume-uniform gap in lattice gauge theory

- Version 1.0, 2026-12-29
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25734610](https://doi.org/10.5281/zenodo.25734610)
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

29 December 2026. Version 1.0. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Results and scope

At fixed lattice spacing, follow the coupling β of a lattice gauge theory upwards from 0. We prove that a spectral gap uniform in the volume can be lost only if complex zeros of the partition function pinch the real axis, and that they then do so for every sufficiently large cube. This is a proved form of a suggestion of Y. Meurice (arXiv:2612.06189, December 2026). A quantitative version bounds the gap from below by four times the Green function of a symmetric, simply connected region that contains β = 0 and is free of zeros of infinitely many cubes. The statements hold for every compact gauge group with a Wilson-type action, for O(N) spins, and in every dimension d ≥ 2.

The gap counts all sectors of the periodic box, so its loss does not by itself mean a massless particle. The converse is open. We do not prove that the zeros of SU(2) stay away from the axis at weak coupling. We take no continuum limit, and this is not the Clay problem.

## Earlier work

The mechanism is due to O. Penrose and J. L. Lebowitz (1974). D. Bhattacharjee et al. (November 2026) and A. Canli (December 2026) have close results for gauge theory. The note adds a refinement: the zeros approach the first failing coupling for every large cube, not only along pairs or subsequences. We could not read versions 5 to 7 of the preprint of Bhattacharjee et al., and we make no claim of priority. Section 1 of the note gives the details.

## Files and checks

- `zeros-of-cubes-and-the-volume-uniform-gap.pdf`: the note.
- `source-and-checks.zip`: `latex-source/zeros.tex` (run pdfLaTeX three times) and the folder `checks/`, with five Python programs and their recorded outputs. They need the standard library, numpy and scipy, and run in a few seconds each.
- `check_order_ising.py` and `check_order_gauge_z2.py` verify in exact arithmetic, on small boxes, the order to which two boxes agree at β = 0 (Lemma 3). The three other programs work in floating point: constants, the Ising model with d = 2, the test at one size, SU(2) and U(1) gauge theory with d = 2, and the hypothetical domain of Section 6. They are checks, not proofs.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
