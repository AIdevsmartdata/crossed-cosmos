# Local twist insertions and electric flux tension on a refining SU(2) slab

Kévin Rémondière · Independent researcher · ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)  

Zenodo: [10.5281/zenodo.25784154](https://doi.org/10.5281/zenodo.25784154)

Companion Lean 4 sources: [10.5281/zenodo.25784152](https://doi.org/10.5281/zenodo.25784152)
Version 1.0 · 30 December 2026 · CC BY 4.0

We study four-dimensional SU(2) Wilson lattice theory. The two short sides have length N and span a torus with one unit of magnetic flux. For each sufficiently large initial coupling B, we choose a sequence of bare couplings on finer lattices. We give no numerical threshold for B. On this sequence the full logarithmic transfer gap is at least c(B)/N for every integer length M ≥ 9N, and the spectral electric flux tension is at least c(B)/N². The same c(B) > 0 works at every refinement. The two short directions stay compact and twisted. **We obtain no mass gap on ℝ⁴ and do not solve the Clay problem.**

Read [the paper](twisted-slab-su2.pdf) for the model and Theorem 1 on pages 1–2. Appendix C on pages 49–51 explains the formal statements, the transfer interpretation and the checks. The Lean sources and verification records are in the separate companion software package.

## What stays fixed

For each B the proof chooses a positive multiple b of four, strictly increasing integers D(0) = 1, D(1), … and couplings β(0) = B, β(1), … with β(J)/log D(J) → 11/(3π²). At refinement J the short side is N = bD(J) in lattice steps. In units with spacing 1/D(J) its length is b. The construction uses 81 auxiliary copies to compare a local twist insertion at four reflected positions. The final Wilson integrals describe a single copy.

Write Δ(M) for the logarithm of the ratio of the leading even and odd eigenvalues under the centre transformation along M. The tension σ is the limit of Δ(M)/M as M tends to infinity at fixed N and β(J). Within each parity, the gap above its own leading state is at least 1.51/N. For the full gap one must also count the leading odd state. At M = 9N the splitting satisfies 0 < NΔ(9N) ≤ 2.4 × 10⁻⁹.

For a bare rectangular Wilson loop with integer sides u,v ≥ 1 in the long plane, the limiting expectation has absolute value at most exp(−uvσ). Time tends to infinity first, then M, at fixed refinement. The proof gives no joint limit or renormalized continuum loop.

## How the paper matches Lean

Unqualified theorem names below belong to `TwistedSlab`. The spectral statements use the two sector traces at every positive integer time. Section 2 identifies these with the power traces of the physical transfer. The limit of each trace to the power 1/t gives the corresponding leading eigenvalue. Appendix C explains how the bounds on the remaining terms imply simplicity and the gaps.

| Paper | Lean declaration | Scope and differences |
|---|---|---|
| Theorem 1 and Proposition 13 | `twisted_slab_spectrum` | One sequence for all refinements. The explicit estimates with ρ and d apply from J₀(B) onwards. The 1.51/N bound is internal to each parity. |
| Proposition 2 | `Tension.proposition_two` | The formal version uses spectral data for the reflected bands and numerical tests, including a cubic ratio at most 23/20. |
| Sections 3–6 | `gasFamilies81_AC`, `disk_wilson`, `allGlued81`, `centers_wilson` | The proof supplies the inputs for 81 copies. The initial side b can differ from the rounding rule in the paper. |
| Corollary 10 | `twisted_slab_with_loops` | Lean proves the area bound along the chosen sequence. The general implication from (H) alone at a fixed cutoff is on paper only. |
| Proposition 11 | `twisted_slab_thin_doublet` | The same family has N²σ + NΔ(9N) → 0 as B grows, uniformly in J. The exponential rate is on paper only. |
| Section 10 and Appendix A | Paper only | The coefficients π² and 26.9 and the obstruction for smooth fillings. |
| Appendix B | Paper only | A limiting reflection space after subsequence extraction as J grows at fixed B. |
| Appendix C | `twisted_slab_signal` | A lattice sign observable and bounds on probabilities of finite words. The error at M = 9N vanishes as B grows, uniformly in J. |

## Verification record

The checks predate the English translation and anonymization of comments in the companion sources. That package documents the changes and the limits of the verification records. Lean 4.32.0 compiled 637 modules. The record lists 11,707 entries over 38 imports. After removing 107 identical repeats and excluding 16 unsafe or partial entries, the official kernel replayed 11,584 entries. All 35 selected modules passed `leanchecker`, which uses the same kernel. For the four main theorems the reported axioms are `propext`, `Classical.choice` and `Quot.sound`.

The independent checker Nanoda reported 126,097 exported declarations checked without error. The printed signatures cover `SlabSpectrum`, `SlabWithLoops` and `ThinDoublet`. There is no independent check of `SlabSignal`. The original export is unavailable and the surviving records disagree on the input build identifier. The report cannot establish that Nanoda checked this exact source distribution. No `lean4lean` check was run.

## Sources and credits

The Wilson densities and the construction of the sequence of couplings come from OpenAI's [OpenAI-YM-20261028](https://github.com/yang-mills-group/OpenAI-YM-20261028/tree/3456e5e75cf8d4cd558955a5c7638fba2d68f464) at revision `3456e5e75cf8d4cd558955a5c7638fba2d68f464`. The software uses the [Apache License, Version 2.0](https://github.com/yang-mills-group/OpenAI-YM-20261028/blob/3456e5e75cf8d4cd558955a5c7638fba2d68f464/LICENSE). Its [NOTICE](https://github.com/yang-mills-group/OpenAI-YM-20261028/blob/3456e5e75cf8d4cd558955a5c7638fba2d68f464/NOTICE) credits the earlier challenge and solution sources and Mathlib contributors. The companion package retains the software notices. We use the modified group condition from the earlier [permutation copies package](https://doi.org/10.5281/zenodo.25760979) and compare unnormalized weights in the blocking construction.

[Tatsuhiro Misumi](https://arxiv.org/abs/2612.00849) studies weak coupling at fixed short lattice size. [Bo Chen #6909](https://github.com/OpenRSI-Foundation/physics-commons/issues/6909) examines how the estimates depend on that size. [Haoyu Sun #7217](https://github.com/OpenRSI-Foundation/physics-commons/issues/7217) and [Xiao Huang #8980](https://github.com/OpenRSI-Foundation/physics-commons/issues/8980) discuss compact electric sectors and the untwisted theory. For tests on ordinary periodic tori, see [Huai-Ming Yu #4770](https://github.com/OpenRSI-Foundation/physics-commons/issues/4770), [Denis Titov #4310](https://github.com/OpenRSI-Foundation/physics-commons/issues/4310) and [Y. Sultan Abylkairov #12640](https://github.com/OpenRSI-Foundation/physics-commons/issues/12640). The paper cites these contributions for comparison.

## Rebuilding the paper

Extract [latex-source.zip](latex-source.zip) into an empty directory. From that directory run pdfLaTeX twice with a TeX installation that includes Latin Modern, AMS fonts and the packages listed in `tension.tex`.

```sh
export SOURCE_DATE_EPOCH=1798588800 FORCE_SOURCE_DATE=1 TZ=UTC
pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode tension.tex
pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode tension.tex
```

The output is `tension.pdf`. The distributed copy is named `twisted-slab-su2.pdf`. The file `SHA256SUMS` lists the checksums of the distributed files.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
