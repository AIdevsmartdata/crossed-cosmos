# Elastic walls and flux stiffness in four-dimensional SU(2) lattice gauge theory

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.0, 30 December 2026. DOI 10.5281/zenodo.25808662. Text and data: CC BY 4.0. Programs: Apache-2.0.

Zenodo: [10.5281/zenodo.25808662](https://doi.org/10.5281/zenodo.25808662)

Take a box of the four-dimensional SU(2) Wilson lattice with fixed faces and look at its response to a uniform background flux, that is the second derivative of the free energy at zero flux. We express the change of this response when the box is doubled as an integral over the strength of elastic attachments that hold the four median walls. On the cube of side two the response increases strictly with this strength, at every positive coupling, for the four walls together and for a single wall, and the loss from side one to side two is at least min(1,β)/20. Releasing only four transverse links can have the opposite effect. With every other link fixed at the background, releasing all edges of a four-dimensional cell lowers the response, by an explicit balance in which the coefficient of the transverse loss vanishes in dimension four. One-loop calculations at sides two, four and six and exploratory measurements at side four show a loss at each step.

## What is not proved

The monotonicity for full walls at general side length is open, and so is a loss that does not depend on the scale. No mass gap and no statement on the continuum limit follow, and this is not a solution of the Clay problem. The proofs are not formalized in Lean. The one-loop table and the measurements are numerical and are used in no proof.

## Earlier work

The response to boundary fields as a running coupling is the Schrödinger functional of M. Lüscher, R. Narayanan, P. Weisz, U. Wolff and R. Sommer (1992, 1993). The ordering of stiffness under added pinned spins is in R. Li's proof of exponential decay in two-dimensional O(N) models (arXiv:2612.44513, December 2026). The Gaussian field in the first cube is J. Hubbard's transformation (1959). No claim of priority is made.

## Files

* [Article](elastic-walls-su2.pdf). Section 1 gives the integral formula, Sections 2 and 3 the first cube with four walls and with one, Section 4 the reversed sign for four transverse links, Section 5 the balance for complete cells, Section 6 the one-loop table, Section 7 the measurements and the scope.
* [Source, programs and data](source-and-data/). `murs_mc.c` is the simulation of Section 7 with its 144 results in `res.txt`; `extract_table.py` rebuilds the table; `cell_identity.c` tests the balance of Section 5, with its output; the folder `oneloop` holds the determinants of Section 6 with their outputs. The seeds of the runs behind `res.txt` were not recorded.

To rebuild the article, unpack the archive and run `python3 -B extract_table.py`, then `pdflatex walls.tex` twice.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The attachments come from the author's picture of a tarpaulin shaken by the wind and held at a few anchor points. The statements, the proofs and the simulation code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
