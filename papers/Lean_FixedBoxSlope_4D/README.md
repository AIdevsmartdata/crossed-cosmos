# A slope criterion at fixed box size for a spectral gap on four-dimensional SU(2) Wilson lattices — Lean 4 sources

Version 1.0.0. Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Apache-2.0. DOI 10.5281/zenodo.25796476.

Zenodo: [10.5281/zenodo.25796476](https://doi.org/10.5281/zenodo.25796476)

This folder is the content of the deposited archive. Its own notice is ARCHIVE_README.md and its checksums are in ARCHIVE_SHA256SUMS.

We give a conditional slope criterion for the transfer gap of four-dimensional SU(2) Wilson lattice gauge theory. At fixed coupling the conclusion holds on all sufficiently large even spatial sections. The required uniform lower bound on a difference of plaquette averages in the intermediate regime remains open. There is no continuum conclusion.

The hypotheses in Lean are joint access to arbitrarily large boxes and couplings with a bounded log ratio, and one positive lower bound for either the ordinary or the logarithmic coupling derivative on a closed band. The derivative identity itself has no such hypotheses. The archive contains 23 modules for Lean 4.32.0, a replay driver, the verification records and the notices. The independent Nanoda run checked 47,001 declarations in the exported dependency graph of six targets.

Extract descent-su2-lean-1.0.0.zip. Run python3 -I check.py --check inside the directory to verify the recorded source hashes. See the enclosed README for the separate build and verification commands. The companion paper has DOI 10.5281/zenodo.25796478.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
