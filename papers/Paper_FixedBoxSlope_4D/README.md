# A slope criterion at fixed box size for a spectral gap on four-dimensional SU(2) Wilson lattices

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.0, CC BY 4.0. DOI 10.5281/zenodo.25796478.

Zenodo: [10.5281/zenodo.25796478](https://doi.org/10.5281/zenodo.25796478)

We give a conditional slope criterion for the transfer gap of four-dimensional SU(2) Wilson lattice gauge theory. At fixed coupling the conclusion holds on all sufficiently large even spatial sections. The required uniform lower bound on a difference of plaquette averages in the intermediate regime remains open. There is no continuum conclusion.

The two periodic durations are 3N/4 and N on spatial side N. The test is a logarithmic ratio at most log(1.01402). We derive a finite starting bound from the permutation-copy construction on paper. The slope assumption requires one positive lower bound across sizes on the full band up to that starting bound. The Lean proof takes both the entry and the slope as inputs. A mathematical supplement treats two extreme regimes. Measurements on sides 4, 8 and 12 are exploratory. No priority claim is made.

## Files

* [Article](descent.pdf) contains the statement and proof of Theorem A and the entry calculation. The required intermediate slope is open.
* [Mathematical supplement](supplement.pdf) contains the proofs for very small and very large values of the bare coupling.
* [LaTeX sources](descent-su2-sources-1.0.zip) include the table. Compile descent.tex and supplement.tex separately with pdflatex, shell escape disabled, in a clean directory, three passes each.
* [Measurements](measurements.zip) contains the C simulator, scheduled seeds where recoverable, chain summaries, the analysis and its reconstruction script. After extraction run python3 -I measurements/rebuild.py --verify --require-complete. For side 4 the seeds are known individually for four of the five batches. At side 12 the seed sets are known by batch and geometry, without a unique assignment to asynchronous output rows. The reported errors do not control initialization and quadrature biases. Only side 8 in the Wilson table meets the divisibility hypothesis of Theorem A. The separate mixed-action comparison includes 126 chain summaries and its own analysis script.
* The companion Lean package has DOI 10.5281/zenodo.25796476. It uses Lean 4.32.0 and includes the kernel replay and independent check records.

## Comparisons

Section 1 discusses Canli's FLOW, OBSERVABLE and SIGN, step scaling, previous box tests and nearby spectral and stochastic methods. Section 4 specifies the earlier permutation-copy results used as inputs. Section 7 describes precisely which implications were machine checked.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
