# A uniform spectral gap for three-dimensional SU(2) lattice gauge theory at every coupling 0 ≤ β ≤ 2.75: a computer-assisted proof

- Version 1.1, 28 December 2026. Preprint, not refereed
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25717783](https://doi.org/10.5281/zenodo.25717783) (previous version: [10.5281/zenodo.25714499](https://doi.org/10.5281/zenodo.25714499))
- Licence: CC BY 4.0

In this repository the two archives of the Zenodo record are unpacked: `latex-source/` holds the contents of `YM55_sources.zip`, and `certificate/` holds the contents of `YM55_calculs.zip`.

Changes in version 1.1. One sentence of the abstract is corrected: the text treats neither the continuum limit nor the four-dimensional theory. The theorems, proofs, calculations and programs are unchanged.

## Result and scope

Theorem 1 gives a logarithmic transfer gap of at least 1/24 throughout 0 ≤ β ≤ 2.60 on every even periodic square of side at least 16, including all electric fluxes. The unit is a single lattice step. The proof uses the published threshold pair (0.040, 0.080) and the 520 closed cells of Sections 1–6. Proposition 1 details the required integer lengths at n = 2.

Theorem 2 in Appendix A extends the result to 2.75. Its 46 additional closed cells use a second moment estimate together with the endpoint bound in Section 4. Appendix A.1 uses 20 cells and a new pair checked with the original algorithm. A.2 adds a uniform trial direction and polynomial interpolation on six cells. A.3 changes the one-size argument and verifies a further pair by dyadic arithmetic for the last 20 cells. No assertion requires monotonicity of the gap in β.

Corollary 1 in Section 7 uses the directional criterion, rectangular gap, common periodic limit and area law of Sussman and Alpöge, in the form given by Francescato (hexagon 2612.03348v3). On periodic rectangular sections with both integer sides at least 144 the gap is at least 1/24 throughout 0 ≤ β ≤ 2.75. On rectangles with both sides at least 32 the additional rational computation gives at least 1/24 through 2.60 and 0.036 through 2.75. The periodic limit is common to all sequences of tori whose shortest side tends to infinity, for bounded local gauge-invariant observables. The lower string tension is at least log(1/0.026)/78². A separate Lean result gives an implication for even sides from a defect bound at time 16. The numerical certificate and the deduction of this input are outside Lean.

The results depend on the programs and arithmetic assumptions in the manuscript. The external mathematical inputs have not been peer reviewed. No claim concerns uniqueness among arbitrary Gibbs states, a continuum gap or four dimensions.

## Verification and files

- The article is `gap-su2-three-dimensions-certified.pdf`. Its source archive contains `gap.tex` and the input files. Run pdfLaTeX three times with shell escape disabled to resolve references.
- The calculation archive `YM55_calculs.zip` contains raw bounds, archived sources by batch, logs, the numerical manifest and the reproduction scripts. Run `bash reproduce.sh quick` from its top directory for the 566 cells. The README in that directory gives the commands for the separate calculations.
- From the calculations directory run `python3 -I VERROU4_R16.py` for the extra rational bounds starting at time 16. These checks use the table in Section 7 as input. The output is recorded in `VERROU4_R16.sortie.txt`.
- Three internal reviews covered the argument through 2.70, including an independent assembly of 540 cells. Two further reviews covered the last 26 cells through 2.75 and the original volume argument. The additional rational computation for rectangles from side 32 received a separate check.
- All eight upper and five lower batches were regenerated on an AMD Ryzen 9 5900X after the original Intel Xeon E5-2680 v3 runs. The 213 upper JSON files and three C4 cell files matched byte for byte. Integer checks confirmed all 3040 C3 endpoints. The four interval checks passed with the regenerated inputs. The machines shared the same software stack. Logs and hashes are in `second_cpu/` in the calculations archive.
- Run `bash reproduce.sh all` for a full regeneration. The three largest upper-bound batches also have a separate driver, `bash replay_large.sh`. Instructions are in `REPLAY.md`.
- The SHA-256 digest of the numerical manifest inside `YM55_calculs.zip` is `564ffe19e2625d66b64ae8139eb69bf5b2f0ae0d99fde66668a84ac39cdcacaf`. The external file `SHA256SUMS` covers the PDF and both archives.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. Statements and proofs were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
