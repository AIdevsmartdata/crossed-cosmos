# A volume-uniform spectral gap for SU(2) lattice gauge theory with weak coupling inside the time slices: a Lean 4 proof

Version 1.0.0, 28 December 2026. Kévin Rémondière (independent researcher, ORCID 0009-0008-2443-7166). Zenodo [10.5281/zenodo.25731957](https://doi.org/10.5281/zenodo.25731957). Licence: Apache-2.0.

**Authorship.** The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of two companies, and checked by other runs of those models. No mathematician has reviewed the files.

**In one paragraph.** Take SU(2) lattice gauge theory on a periodic box, with a coupling β ≥ 0 on the plaquettes that contain the time direction and another coupling b on the plaquettes inside a time slice. These files prove, without any hypothesis, that the transfer operator has a spectral gap of order 1/max(1, β), whatever the size of the box, for every β ≥ 0 and every b of absolute value at most c/max(1, β). The constants are explicit. The proof works in every dimension. The lattice spacing is fixed and b is small. **There is no continuum limit, and this is not the Clay problem.**

## The theorem

| Space-time | Condition on b | Gap at least |
|---|---|---|
| 3 dimensions, slice L₁ × L₂ | abs(b) ≤ 1 / (21600 max(1, β)) | log 2 / (60 max(1, β)) |
| 4 dimensions, slice L₁ × L₂ × L₃ | abs(b) ≤ 1 / (43200 max(1, β)) | log 2 / (72 max(1, β)) |
| n + 1 dimensions, n ≥ 1 | abs(b) ≤ 1 / (1440 (2n − 1)(n + 3) max(1, β)) | log 2 / (12 (n + 3) max(1, β)) |

The sides are any integers ≥ 1. "Gap m" means that there is a continuous, strictly positive eigenfunction ψ with an eigenvalue λ > 0, and that ‖T f‖ ≤ λ e^(−m) ‖f‖ for every f in L² orthogonal to ψ. The theorem holds for the transfer operator in temporal gauge and for the one in which the links in the time direction are integrated.

Start with `StatementLinear.lean`. It holds the statements `LinearGap` and `LinearGapDim` and uses the definitions of `Statement.lean` and `StatementAnyDimension.lean`. These three files contain no proof of the theorem. `Check.lean` states the cases of three and four dimensions again in full and prints the axioms: `propext`, `Classical.choice`, `Quot.sound`.

## What was already known

Results of this type are not new, and we claim no priority.

- **All couplings small.** Osterwalder and Seiler, 1978.
- **One coupling arbitrary, on paper.** H. T. Rajabu ([10.5281/zenodo.24833771](https://doi.org/10.5281/zenodo.24833771), 4 December 2026) has better constants in four dimensions, for β ≥ 3/2 and cubic slices of side at least 5: the condition ⌈4β⌉ abs(b) ≤ 1/175 and the gap log(8/7)/⌈4β⌉. D. Bhattacharjee et al. (repository [anaxia-research/4Y-M](https://github.com/anaxia-research/4Y-M), Theorems V.3 and V.13) announce a gap for every β in a band of b, and for β/2 + 3b < 1. H. Shen ([arXiv:2611.39042](https://arxiv.org/abs/2611.39042)) treats other anisotropic regimes. Our article *Switching on the spatial plaquettes* ([10.5281/zenodo.25728166](https://doi.org/10.5281/zenodo.25728166), Theorem 1) has better constants than these files.
- **In Lean, with one small coupling on all plaquettes.** L. Eriksson ([10.5281/zenodo.25550816](https://doi.org/10.5281/zenodo.25550816), 13 December 2026) proved a volume-uniform gap for SU(k), also by exchanging two copies. Other uniform gaps in Lean are announced by J. C. da Silva Junior ([10.5281/zenodo.25263851](https://doi.org/10.5281/zenodo.25263851)), P. Kakaew ([10.5281/zenodo.25274690](https://doi.org/10.5281/zenodo.25274690), SU(N) with N ≥ 3), I. J. Sessford (repository [Agience/entroptics-mass-gap](https://github.com/Agience/entroptics-mass-gap)) and A. Novickis ([10.5281/zenodo.20547755](https://doi.org/10.5281/zenodo.20547755), U(1)). We read their statements and did not compile their files.

After a limited search we did not find another complete Lean proof in which the coupling in the time direction is arbitrary. The exchange of two copies is a classical technique; see Shen's article for its history.

## The proof in short

1. **One link.** Between two times a link moves by a random walk on SU(2). After a number of steps of order max(1, β) its kernel is almost constant. This follows from a two-point inequality (Cayley–Hamilton and Cauchy–Schwarz) and from t-th roots in SU(2). No characters and no Bessel functions are used.
2. **Exchange.** Cut time into blocks of that length and take two copies of the system. In each block a link or a plaquette is marked with a small weight. Either the marked objects form a chain from the first time to the last, which is unlikely, or there is a cut along which the final fields of the two copies can be exchanged. So the kernel K of N blocks satisfies K(U,U′) K(V,V′) (1 − C 2^(−N)) ≤ K(U,V′) K(V,U′). Here C is the number of links and plaquettes of the slice.
3. **From exchange to gap.** The eigenfunction ψ is a limit of ratios of kernels. The exchange inequality contracts oscillations, and the log-convexity of n ↦ ‖Tⁿ f‖² removes the constant C. No spectral theorem is used.
4. **Links in the time direction.** Averaging over the gauge group keeps ψ, λ and the gap.

| Files | Content |
|---|---|
| `Statement.lean`, `StatementAnyDimension.lean`, `StatementLinear.lean` | Definitions and statements. The first two also state an earlier form of the theorem with constants of order e^(−2β). |
| `Combinatorics.lean`, `KernelProducts.lean`, `MarkedKernels.lean`, `Paths.lean`, `Blocks.lean`, `Exchange.lean` | Step 2, for an abstract model (`Definitions.lean`). |
| `Iterates.lean`, `Eigenfunction.lean`, `GapFromExchange.lean` | Step 3, for a positive symmetric kernel on a compact space. |
| `SU2Roots.lean`, `RatioContraction.lean`, `LinearMixing.lean` | Step 1. `Mixing.lean` has the earlier estimate of order e^(2β). |
| `SU2Torus.lean`, `GaugeAverage.lean`, `TorusGaps.lean`, `Assembly.lean`, `Main.lean`, `AnyDimension.lean` | Step 4, and the lattice as an instance of the abstract model. |
| `LinearGap.lean`, `Check.lean` | The final theorems. |

All of them are in the folder `WeakSpatialGap`: 25 files, 4,407 lines.

## What is NOT proved here

1. Anything for b of the order of β, unless β is tiny. For b = β the theorem covers only β ≤ 1/21600 in three dimensions, where such results are classical.
2. A continuum limit, correlations in infinite volume, or an area law.
3. The identity between the trace of a power of the transfer operator and the Wilson partition function.
4. The proof of the article. The files prove the same kind of statement by a variant of its argument, with smaller constants.

## How to check

    lake exe cache get
    lake build
    sha256sum -c SHA256SUMS

Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. After Mathlib the build takes about two minutes on a six-core machine.

The folder `receipts` holds the output of the checks on these exact files. The build from scratch succeeds. Two independent checkers accept the files: lean4lean, and nanoda on the 44,436 declarations on which the final theorems depend, with the three usual axioms only. nanoda refuses an export in which the proof of one final theorem was replaced by another one.

The kernel checks that the proofs prove the statements as written. It does not check that the statements are the right ones. The three statement files are there so that a reader can judge that.
