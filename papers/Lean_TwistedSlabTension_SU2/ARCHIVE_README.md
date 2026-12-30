# Spectral tension and Wilson loops on a twisted SU(2) slab

Lean 4.32.0 sources · 30 December 2026 · Kévin Rémondière · [Apache 2.0](LICENSE)

These Lean 4 files concern the four-dimensional SU(2) Wilson lattice with one unit of magnetic flux through the plane of the two short periodic directions. For each sufficiently large initial Wilson coupling B, the proof selects a sequence of lattice sizes and couplings. It gives no numerical starting value for B. The flux and both short directions remain in place. The result gives no continuum gap on ℝ⁴ and does not solve the Clay problem.

The main theorem gives a strictly positive lower bound on the rescaled spectral tension and an exponential area upper bound for rectangular Wilson loops. Both hold at every rank of the same refinement sequence. A further theorem makes the rescaled tension and the splitting of the leading pair simultaneously small as the initial coupling grows.

**Authorship.** The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.

[Build and audit guide](BUILD.md) · [Verification records](checks/README.md) · [Source notices](NOTICE)

**Verification status.** The recorded slab build compiled 637 local modules over existing imports. A grouped replay and 35 leanchecker runs used the official Lean kernel. A separate Nanoda report records 126,097 declarations checked without errors for the first three statements in the comparison below. The original export is unavailable and the surviving records disagree on its input run identifier. The report cannot certify the exact files in this archive. The sign observable falls outside that check. The lean4lean checker was not run. See the [historical statements](checks/nanoda/statements.txt) and [provenance limits](checks/README.md).

This distribution includes a separate 92-module check for observation dates and total variation. The two graphs share 85 modules, giving 644 local proof modules in all. In 49 files we translated comments into English, removed drafting labels or clarified references after verification. The original and release digests are recorded separately. The source checks were repeated on the distributed files. A fresh Lean build and independent export of this edition remain to be done.

## Comparison with the manuscript

The companion paper is *Local twist insertions and electric flux tension on a refining SU(2) slab*. The declarations below belong to `TwistedSlab`.

| Manuscript claim | Lean declaration | Difference or limit |
|---|---|---|
| Full gap ≥ c(B)/N for M ≥ 9N and N²σ ≥ c(B) | `twisted_slab_spectrum` | Lean gives parity traces on a chosen sequence. The paper explains how positivity and the trace identity recover the transfer spectrum. The initial rounding rule can differ. The bound 1.51/N applies within each parity. |
| Area bound for rectangular loops | `twisted_slab_with_loops` | The bare loops have a common iterated limit on the chosen sequence. Time tends to infinity before M. The general implication from (H) at an individual cutoff is on paper only. |
| Uniform smallness of N²σ + NΔ(9N) as B increases | `twisted_slab_thin_doublet` | This includes the spectral and loop conclusions for the same family. The exponential rate and coefficients π² and 26.9 are on paper only. |
| A sign observable on one spatial slice | `twisted_slab_signal` | This is a separate lattice statement for finite sets of observations. The limiting reflection space is on paper only. |

The trace identity gives a short way to read the first row. Fix the spatial size and the parity. The formal trace is νᵗ(1 + r(t)), where r(t) is a sum of t-th powers of nonnegative ratios. If all ratios are at most exp(−g) with g > 0, then r(t) ≤ r(1) exp(−g(t−1)). The t-th root of the trace tends to ν. For the positive trace-class transfer operator of the paper, that limit equals its largest eigenvalue. A second copy of this eigenvalue would force r(t) ≥ 1. Every other positive eigenvalue α satisfies (α/ν)ᵗ ≤ r(t), hence α/ν ≤ exp(−g). The full gap also has to account for the difference between the two leading levels.

## Where to start

Each theorem in this table has namespace `TwistedSlab`. The top-level statements are closed propositions. Their definitions contain the quantifiers, including the choices of lattice, coupling and sectors.

| Entry point | Theorem | Read the proposition |
|---|---|---|
| [NuitCoupePreuve](proofs/NuitCoupePreuve.lean) | `twisted_slab_tension` | [SlabTension](proofs/Contrats.lean) |
| [NuitCoupeTotal](proofs/NuitCoupeTotal.lean) | `twisted_slab_spectrum` | [SlabSpectrum and Resolved](proofs/NuitCoupeSpectre.lean) |
| [NuitAireTotal](proofs/NuitAireTotal.lean) | `twisted_slab_with_loops` | [SlabWithLoops and WithLoops](proofs/NuitAireDConclusion.lean) |
| [NuitLargeTotal](proofs/NuitLargeTotal.lean) | `twisted_slab_thin_doublet` | [ThinDoublet and Vanishing](proofs/NuitLargeDFamily.lean) |
| [NuitSignTotal](proofs/NuitSignTotal.lean) | `twisted_slab_signal` | [SlabSignal and Visible](proofs/NuitSignDTheory.lean) |

### Geometry and normalization

A finite spatial slice has sides M, N, N. The time extent is t. Throughout the two short directions have extent N and carry the prescribed twist. The extra twist in the long plane is optional. [WilsonTraces](proofs/Contrats.lean) identifies the partition integrals without and with this extra twist with the sum and the difference of the two parity traces, respectively. These identities hold at all positive integer M and t. The action and seams are specified in [YM.Copies.Familles](proofs/YM/Copies/Familles.lean) and its imports. The trace coordinates and the convention for omitting the leading eigenvalue from a tail are in [Interface](proofs/Interface.lean).

Write Δ(M) for the logarithm of the leading even eigenvalue minus the logarithm of the leading odd eigenvalue. The tension σ is the limit of Δ(M)/M as M tends to infinity at one fixed rank.

### Choice of lattices

There are a positive real U and a natural number k such that for every sufficiently large initial coupling B one can choose a positive integer b divisible by four, a strictly increasing sequence of integers Dⱼ starting at 1, and positive couplings βⱼ starting at B. The short size at rank j is N = bDⱼ. In the notation of [Refined](proofs/NuitCoupeSuffit.lean) and [Calibrated](proofs/NuitCoupeProfil.lean),

- 100 log²(81B) ≤ b ≤ U logᵏ(81B),
- βⱼ ≥ B and |βⱼ − B − 11 log(Dⱼ)/(3π²)| ≤ log(Dⱼ)/1296,
- βⱼ/log(Dⱼ) → 11/(3π²) as j → ∞.

The choice is existential. The statements give no numerical starting value for B. A single positive constant c applies to **all ranks** of this choice and can depend on B and on the chosen run.

### Spectrum

At every rank, the spectral tension obeys

```text
c ≤ N² σ ≤ 55 / 10¹⁰,                 N Δ(9N) ≤ 24 / 10¹⁰.
```

For every integer M ≥ 9N the full logarithmic gap is at least c/N in the sense of [FullGap](proofs/Contrats.lean). In each parity the remaining eigenvalues relative to that parity’s leader are at most exp(−1.51/N). At positive integer times satisfying M ≤ 3t, the sum of their t-th powers is at most exp(−1.51t/N)/2. See [Doublet](proofs/NuitCoupeDoublet.lean) and [Accuracy](proofs/NuitCoupePaire.lean). In particular,

```text
|Δ(M) − Mσ| ≤ exp(−1.51M/N) / (3M).
```

Additional explicit lower bounds apply from the rank J₀ of the chosen run. With ρ = exp(−46B)/2 and d the least natural number satisfying [Stop](proofs/Interface.lean) for ρ, these give N²σ ≥ ρ/(2d²) and Δ(M) ≥ ρM/(2d²N²) for j ≥ J₀ and M ≥ 9N.

### Rectangles and the order of limits

For each position in the short directions and fixed positive integer side lengths u and v in the two long directions, take t → ∞ at fixed sufficiently large M, then M → ∞. The two long base coordinates are both 1, just after the optional seam. The expectation of the real half-trace of the rectangle has the same iterated limit ℓ with the short twist alone and with the even projection. It satisfies

```text
|ℓ| ≤ exp(−uv σ) ≤ exp(−cuv/N²).
```

See [the loop integral](proofs/NuitAireA.lean), [the expectation with only the short twist](proofs/NuitAireDPur.lean), [Iterated](proofs/NuitAireDLimite.lean) and [Loops](proofs/NuitAireDWilson.lean). The bound concerns bare lattice loops. It gives an upper bound and does not identify an asymptotic loop decay rate with σ.

### Uniform smallness and the sign observable

The theorem [ThinDoublet](proofs/NuitLargeDFamily.lean) chooses a class of runs before the requested accuracy. For every ε > 0, all sufficiently large B give N²σ + NΔ(9N) ≤ ε at every rank for the runs and sectors specified in `Vanishing`. The threshold is uniform in rank. There is a run in the class with the spectral and loop conclusions for each sufficiently large B. No rate as B increases is asserted. The positive lower bound c for a fixed choice may decrease with B.

At width M ≥ 9N let δ = Δ(M). The sign theorem constructs a measurable gauge-invariant, centre-odd slice observable taking values in {−1, 0, 1}. Under the vacuum weight its two signs have equal masses and the mass at zero is at most 2Nδ. A binary reading assigns equal probabilities at a zero. For k nonnegative delays, replace a delay t by ⌊t/δ⌋ steps. The probability of each binary word differs by at most k(√(4Nδ) + δ)/2 from that in the stationary two-state chain with switching probability (1 − exp(−t))/2. See [Measured](proofs/NuitSignDDetect.lean) and [CylinderLaw](proofs/NuitSignDLaw.lean).

The separate module [NuitSignATV](proofs/NuitSignATV.lean) proves `Tension.Telegraph.TV.both` under the Wilson trace, positivity and detector hypotheses shown there. The total variation distance on words of length k is at most max(k − 1, 0)√(δ² + 2Nδ)/2. This also applies when one rounds absolute observation dates before differencing. [NuitSignADates](proofs/NuitSignADates.lean) and [NuitSignADatesPas](proofs/NuitSignADatesPas.lean) treat deletion of observations for that convention.

## Limits of the claims

The short directions retain the imposed flux. These results do not give a four-dimensional mass gap for the ordinary periodic lattice, a continuum reconstruction, a continuum mass gap, a joint infinite-volume limit for renormalized loops or convergence on a path space. The statement concerns selected refinement sequences. Kernel checks certify formal declarations in the specified environment. Their interpretation as physical statements and correspondence with any accompanying paper call for separate review.

## Research context and acknowledgements

The Wilson densities and the construction of the coupling sequence use the [OpenAI Wilson Yang–Mills sources](https://github.com/yang-mills-group/OpenAI-YM-20261028/tree/3456e5e75cf8d4cd558955a5c7638fba2d68f464). The engine subset is based on revision `3456e5e75cf8d4cd558955a5c7638fba2d68f464`, under the Apache License 2.0. [NOTICE](NOTICE) lists the changes to the simplicity hypothesis and the initial period. The [upstream notice](engine/NOTICE) is included. The proof uses the [permutation-copy construction](https://doi.org/10.5281/zenodo.25760979) with 81 auxiliary copies to compare local insertions. The final Wilson integrals are for one copy. See also [T. Misumi on weak coupling with ’t Hooft flux](https://arxiv.org/abs/2612.00849). Related discussions in Physics Commons include [Chen #6909](https://github.com/OpenRSI-Foundation/physics-commons/issues/6909), [Sun #7217](https://github.com/OpenRSI-Foundation/physics-commons/issues/7217), [Huang #8980](https://github.com/OpenRSI-Foundation/physics-commons/issues/8980), [Yu #4770](https://github.com/OpenRSI-Foundation/physics-commons/issues/4770), [Titov #4310](https://github.com/OpenRSI-Foundation/physics-commons/issues/4310) and [Abylkairov #12640](https://github.com/OpenRSI-Foundation/physics-commons/issues/12640). These are context for the research. The Lean import graphs specify the formal dependencies. We claim no priority.
