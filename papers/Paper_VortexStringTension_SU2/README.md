# The string tension of SU(2) lattice gauge theory on a small twisted torus times a plane: the exponent at weak coupling

- Version 1.0, 2026-12-29
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25749159](https://doi.org/10.5281/zenodo.25749159)
- Licence: CC BY 4.0

[ORCID 0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)

29 December 2026. Version 1.0. Preprint, not refereed.

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)

## Results and scope

We consider SU(2) lattice gauge theory with the Wilson action on Z² × (Z/N)², with one unit of 't Hooft flux through the small torus. Let σ_N(β) be the string tension, that is the energy per unit length of the lowest state with one unit of electric flux along a long circle. We prove that, for each fixed N ≥ 1, −log σ_N(β) = β S_*(N) + O((log β)³) when β → ∞. Here S_*(N) is the least action of a vortex: the infimum of an explicit action on lattice fields that are trivial outside a finite part of the plane. We also prove that S_*(1) = 2, that S_*(N) ≤ π² for all N, and that S_*(N) → π² when N → ∞. As β = 4/g₀², the number π²β = 4π²/g₀² is half of the action of an instanton, which is the exponent of the semiclassical estimate.

The geometry is almost two-dimensional, and N is fixed when β → ∞. The positivity of the tension is easy and known in this geometry. What is added is the exponent. This is not a statement on infinite volume in four dimensions, it is not a continuum limit, and it does not concern the mass gap problem. With the constants of the proof it is only an asymptotic statement. The bound S_*(N) ≤ π² uses the theorem of Donaldson on stable bundles; the other results do not.

## Earlier work

T. Misumi (arXiv:2612.00849) studies the same geometry, proves the area law with tanh(βN²), and quotes the semiclassical value without proof. For fixed N the model is a two-dimensional lattice gauge theory, and confinement in such theories goes back to G. Mack (1979). The description of confinement by fractional instantons and centre vortices is due to A. González-Arroyo and collaborators, Y. Tanizaki and M. Ünsal, and others. We make no claim of priority. Section 10 of the article gives the details.

## Files and checks

- `string-tension-su2-small-twisted-torus-weak-coupling.pdf`: the article (18 pages).
- `source-and-checks.zip`: `latex-source/` (run pdfLaTeX three times on `vortex.tex`) and the folder `checks/`, with 14 Python programs, small C programs, their recorded outputs and a table of what each one checks. Each runs in about ten seconds or less. The program `certificate_upper_bounds.py` works in exact integer arithmetic. The others work in floating point on small boxes. They are checks, not proofs.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
