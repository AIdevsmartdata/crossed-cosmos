# A neutral transfer gap and a thermal trace bound for a continuum mass gap in SU(2) Yang–Mills theory

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.0, CC BY 4.0. DOI 10.5281/zenodo.25865308.

Zenodo: [10.5281/zenodo.25865308](https://doi.org/10.5281/zenodo.25865308)

This is a conditional result. Take the Wilson family of the construction of four-dimensional Yang–Mills theory published in October 2026, on large spatial tori. Suppose that at arbitrarily fine meshes

1. every excited state in the sector invariant under the three electric centre translations has energy at least μ > 0, and
2. a neutral heat trace is bounded, with a margin in physical time that grows with the torus.

Then the selected continuum theory has a unique vacuum vector, no spectrum in (0, μ) on its whole Hilbert space, and states above μ. The energies of the electrically charged sectors may tend to zero. The main step is a lemma on reversible Markov operators: a second state of the same character as a state of almost zero energy has energy at least μ in the limit. A time difference then removes the slow terms from periodic correlations.

Sufficient conditions are given in terms of two neutral traces, and in terms of one inequality between two boxes of bounded physical size, in which the partition function may be the ordinary one or one of two sums over the 64 twisted ones.

The hypotheses are not proved for the Wilson family. The text gives no unconditional mass gap.

## Files

* [Article](neutral-gap.pdf). Section 1 states the criterion, Sections 2 and 3 prove the separation and the difference estimate, Section 4 passes to the continuum theory, Section 5 treats the signed test, Section 6 compares with earlier work.
* [Sources and program](source-and-programs/). Compile neutral.tex three times with pdflatex, shell escape disabled. table_check.py verifies the decimal constants of Section 5 in exact rational arithmetic, with the Python standard library only.

There is no Lean formalization of this text.

## Earlier work

The construction is the one of OpenAI (October and November 2026). The one-box reduction is in the author's preprint 10.5281/zenodo.25790855. Neutral heat traces on Wilson time slabs, twisted sums and their sector interpretation are due to S. Ge (Physics Commons, contributions 12974, 14068, 15497, 16740), electric flux reductions to D. Titov (6471) and H. Sun (7285), the transfer of rates to the selected phase to I. Fedotkin and G. I. Rubtsov (5096). The article makes no claim of priority.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and proofs were developed and written by large language models of several companies, and examined by other runs of such models. No mathematician has reviewed the text and it is not peer reviewed.
