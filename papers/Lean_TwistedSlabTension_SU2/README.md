# Spectral tension and Wilson loops on a twisted SU(2) slab

Kévin Rémondière · 30 December 2026 · Version 1.0.0 · Lean 4.32.0 · Apache License 2.0

Zenodo: [10.5281/zenodo.25784152](https://doi.org/10.5281/zenodo.25784152)

This folder holds our proofs, the check records and the build notes. The complete archive, with the subset of the OpenAI engine needed to build, is on Zenodo. ARCHIVE_README.md and ARCHIVE_SHA256SUMS describe that archive.

Companion paper: [10.5281/zenodo.25784154](https://doi.org/10.5281/zenodo.25784154)

These Lean 4 files concern the four-dimensional SU(2) Wilson lattice with one unit of magnetic flux through the plane of the two short periodic directions. For each sufficiently large initial Wilson coupling B, the proof selects a sequence of lattice sizes and couplings. It gives no numerical starting value for B. The flux and both short directions remain in place. The result gives no continuum gap on ℝ⁴ and does not solve the Clay problem.

For every spatial length M ≥ 9N the full logarithmic transfer gap is at least c(B)/N and the spectral electric flux tension is at least c(B)/N². A single positive c(B) works at every refinement of the chosen sequence. The proof uses 81 auxiliary copies to compare a local twist insertion. Its conclusions concern one copy.

## Comparison with the manuscript

The companion paper is *Local twist insertions and electric flux tension on a refining SU(2) slab*. The declarations below belong to `TwistedSlab`.

| Manuscript claim | Lean declaration | Difference or limit |
|---|---|---|
| Full gap ≥ c(B)/N for M ≥ 9N and N²σ ≥ c(B) | `twisted_slab_spectrum` | Lean gives parity traces on a chosen sequence. The paper explains how positivity and the trace identity recover the transfer spectrum. The initial rounding rule can differ. The bound 1.51/N applies within each parity. |
| Area bound for rectangular loops | `twisted_slab_with_loops` | The bare loops have a common iterated limit on the chosen sequence. Time tends to infinity before M. The general implication from (H) at an individual cutoff is on paper only. |
| Uniform smallness of N²σ + NΔ(9N) as B increases | `twisted_slab_thin_doublet` | This includes the spectral and loop conclusions for the same family. The exponential rate and coefficients π² and 26.9 are on paper only. |
| A sign observable on one spatial slice | `twisted_slab_signal` | This is a separate lattice statement for finite sets of observations. The limiting reflection space is on paper only. |

The trace identity gives a short way to read the first row. Fix the spatial size and the parity. The formal trace is νᵗ(1 + r(t)), where r(t) is a sum of t-th powers of nonnegative ratios. If all ratios are at most exp(−g) with g > 0, then r(t) ≤ r(1) exp(−g(t−1)). The t-th root of the trace tends to ν. For the positive trace-class transfer operator of the paper, that limit equals its largest eigenvalue. A second copy of this eigenvalue would force r(t) ≥ 1. Every other positive eigenvalue α satisfies (α/ν)ᵗ ≤ r(t), hence α/ν ≤ exp(−g). The full gap also has to account for the difference between the two leading levels.

## Files and verification

The ZIP archive contains the Lean sources, the required portion of the engine, notices and licences, historical checks and instructions for rebuilding the project. Its internal README gives the entry points and the normalization. The public file names inside the archive match the module imports. Some Lean identifiers are French. The build guide includes a glossary.

Start in the directory containing this README on a GNU/Linux system with Python 3.11 or newer.

```bash
set -euo pipefail
sha256sum --check --quiet SHA256SUMS
python3 -I -m zipfile -e twisted-slab-su2-lean-1.0.0.zip .
cd twisted-slab-su2-lean-1.0.0
sha256sum --check --quiet SHA256SUMS
python3 -I -B tools/check.py --sources-only
```

These commands check file integrity, the import graphs and the source digests. To compile the proof, run the official kernel replay or export the three statements for Nanoda, follow BUILD.md in the archive. Keep the records in checks/ separate from any new results.

The recorded slab build compiled 637 local modules over existing imports. A grouped replay and 35 leanchecker runs used the official Lean kernel. A separate Nanoda report records 126,097 declarations checked without errors for the first three statements in the comparison above. The original export is unavailable and the surviving records disagree on its input run identifier. The report cannot certify the exact files in this archive. The sign observable falls outside that check. The lean4lean checker was not run.

This distribution includes a separate 92-module check for observation dates and total variation. The two graphs share 85 modules, giving 644 local proof modules in all. In 49 files we translated comments into English, removed drafting labels or clarified references after verification. The original and release digests are recorded separately. The source checks were repeated on the distributed files. A fresh Lean build and independent export of this edition remain to be done.

## Research context and acknowledgements

The Wilson densities and the construction of the coupling sequence use the [OpenAI Wilson Yang–Mills sources](https://github.com/yang-mills-group/OpenAI-YM-20261028/tree/3456e5e75cf8d4cd558955a5c7638fba2d68f464). The engine subset is based on revision `3456e5e75cf8d4cd558955a5c7638fba2d68f464`, under the Apache License 2.0. the NOTICE file lists the changes to the simplicity hypothesis and the initial period. The upstream notice is included. The proof uses the [permutation-copy construction](https://doi.org/10.5281/zenodo.25760979) with 81 auxiliary copies to compare local insertions. The final Wilson integrals are for one copy. See also [T. Misumi on weak coupling with ’t Hooft flux](https://arxiv.org/abs/2612.00849). Related discussions in Physics Commons include [Chen #6909](https://github.com/OpenRSI-Foundation/physics-commons/issues/6909), [Sun #7217](https://github.com/OpenRSI-Foundation/physics-commons/issues/7217), [Huang #8980](https://github.com/OpenRSI-Foundation/physics-commons/issues/8980), [Yu #4770](https://github.com/OpenRSI-Foundation/physics-commons/issues/4770), [Titov #4310](https://github.com/OpenRSI-Foundation/physics-commons/issues/4310) and [Abylkairov #12640](https://github.com/OpenRSI-Foundation/physics-commons/issues/12640). These are context for the research. The Lean import graphs specify the formal dependencies. We claim no priority.

**Authorship.** The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
