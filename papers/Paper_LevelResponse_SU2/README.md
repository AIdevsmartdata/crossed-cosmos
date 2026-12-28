# A volume-uniform bound on the response of every level of the SU(2) lattice transfer to weak spatial plaquettes

- Version 1.0, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25725586](https://doi.org/10.5281/zenodo.25725586)
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

28 December 2026. Version 1.0. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Results and scope

For the discrete Wilson transfer of SU(2) lattice gauge theory in d = 3, 4 dimensions, let β be the temporal coupling, κ the spatial coupling and λ = (d − 2)βκ. For β ≥ 500 and 0 ≤ λ ≤ 1/6, on untwisted periodic spatial cubes of even side at least 8, every excited energy m_j relative to the vacuum satisfies |∂_λ log m_j| ≤ 16000, uniformly in the volume and in β (Theorem 1). The constant is qualitative.

The proof gives a stronger relative bound between quadratic forms (Proposition 2). Separate estimates give a gap of at least 2.86/β and, when 8 divides the side 2n, a threshold time of at most 21β(1 + log n) for a trace test.

The bound covers only the first part of the path to equal couplings. Nothing is proved here for λ > 1/6, so nothing follows for the isotropic theory at weak coupling. There is no continuum limit and no solution of the Yang–Mills mass gap problem.

## Earlier work

In continuous time larger ranges are known: B. W. Daugherty, G. Ward and S. Ryan compare whole spectra, and A. R. Cohen reports a computer-assisted gap in 2 + 1 dimensions much further. In discrete time H. T. Rajabu has a gap and a trace bound in 3 + 1 dimensions at smaller coupling. The creation coordinates go back to J. R. Kirkwood and L. E. Thomas and to later work on spin systems, and A. Canli formulated the criterion level by level. The section on prior work says what is taken and what is added. Some works were read only in part or as abstracts, and the references say so. We make no claim of priority.

## Files and checks

- `level-response-su2-lattice-transfer.pdf`: the article.
- `source-and-checks.zip`: `latex-source/levels.tex` with its input files, and the folder `checks/`. Run pdfLaTeX three times on the main file.
- `checks/check_constants.py` checks the scalar inequalities with rational bounds. Run `python3 -I check_constants.py`. It needs only the Python standard library and does not check the operator estimates.
- A separate model run refereed the notes behind the text, redid the proof by hand, replayed the constants in rational arithmetic and tested the structure on two small exact cases. It found no error in the proof. The small cases do not test uniformity in the volume.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. Statements and proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
