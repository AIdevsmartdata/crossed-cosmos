# Two ordered states at selected temporal periods and exponential spatial decay at all sufficiently large periods in high-temperature three-dimensional SU(2) lattice gauge theory

- Version 1.1, 28 December 2026
- Kévin Rémondière, independent researcher, ORCID [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
- Zenodo: [10.5281/zenodo.25730043](https://doi.org/10.5281/zenodo.25730043) (previous version: [10.5281/zenodo.25702893](https://doi.org/10.5281/zenodo.25702893))
- Licence: CC BY 4.0

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models of two companies, and checked by other runs of those models, with additional checks on parts of the argument by models of a third company. No mathematician has reviewed the text and it is not peer reviewed.

## Changes in version 1.1

The title now says that the result concerns high temperature: the periods are large at a fixed large ratio β/s. The online description of the selected periods is corrected. The theorems and proofs are unchanged.

## Main claims

The manuscript studies the isotropic SU(2) Wilson measure in two spatial dimensions with a periodic third direction of s lattice steps and inverse coupling β. Both spatial periods tend to infinity at each fixed pair (β,s). Write x = β/s.

* Theorem 1.1 uses an odd integer n and a constant A₀. Take x sufficiently large, K a positive multiple of four between A₀ log(2+x) and 4A₀ log(2+x), and s equal to K times a finite product of factors from {n,n+2}. The periodic spatial limit has two ordered components of equal weight, exchanged by the temporal centre. The sign of a blocked temporal loop distinguishes the states. In each state the spatial covariance bound (1.4) holds with rate log(400/371)/ℓ, where ℓ is the rounded length defined in Section 1.
* Theorem 1.2 applies for each sufficiently large fixed x and every integer s ≥ s_*(x). The periodic limit has either one spatially ergodic component or two of equal weight exchanged by the centre. In each component, the bound holds with rate log(400/371)/(4√(βs)). The observables may have either centre parity. The supports lie in opposite spatial half-spaces, counting both ends of a link.

At fixed physical circumference, the second rate in physical distance has a positive lower bound uniform in the lattice spacing at fixed x. Theorems 1.1 and 1.2 concern the original Wilson links.

## Scope

The second theorem leaves the number of components open outside the family in Theorem 1.1. The proof does not give a practical threshold, classify all Gibbs states, establish ordering of an individual fine temporal line uniformly in the refinement, construct continuum fields or address the four-dimensional zero-temperature mass gap. In the two-state case the covariance estimate is within each component. It does not apply to arbitrary observables in the mixture.

## How to read the proof

1. Sections 1–2 isolate finite-volume order and a partition ratio, and show how the transfer argument uses them.
2. Sections 3–9 construct covariant averages and constrained minima, transport local corrections and control errors over the successive integrations. Section 9 treats large defects by freezing nearby links.
3. Sections 10–16 treat the sign, the two partition bounds and the cancellation of the extensive scalar. Check in particular that both tori use the same word of block sizes and that the constants do not grow with its length.
4. Section 17 interpolates in the integer time period at fixed coupling. Its conclusion about the number of components is weaker than that on the reference family.

High-temperature order has classical antecedents discussed in Section 1. The proof uses estimates from the companion preprints on [one time step](https://doi.org/10.5281/zenodo.25699497) and [any fixed number of time steps](https://doi.org/10.5281/zenodo.25701259). Sections 12–15 indicate the comparisons, coercivity and walk estimates used. This manuscript has no full formal verification.

## Files

* `high-temperature-su2-uniform-decay.pdf` is the article.
* `high-temperature-su2-uniform-decay.tex` loads the numbered sources in this directory. The numbers in file names are editorial and can differ from section numbers.
* `high-temperature-su2-uniform-decay-single-file.tex` contains the same article in one source file.

On Zenodo the LaTeX files are in `latex-source.zip`. Run the following command three times from their directory, or use the single-file source in its place.

    pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode high-temperature-su2-uniform-decay.tex
