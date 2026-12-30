# Two temperatures and a finite number of low levels on Wilson lattices

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.0, CC BY 4.0. DOI 10.5281/zenodo.25800472.

Zenodo: [10.5281/zenodo.25800472](https://doi.org/10.5281/zenodo.25800472)

Consider pure four-dimensional SU(2) Wilson lattice gauge theory at a fixed coupling. On one periodic spatial section of side N, compare the Gibbs weights at durations 3N/4 and N. If along an unbounded sequence of sizes the order-4/3 Rényi entropy stays bounded and the Bhattacharyya distance between the weights tends to zero, then the partition function divided by its bulk factor tends exponentially to an integer p on even boxes of bounded aspect ratio, and every local limit of even periodic cubes has at most p time-ergodic components, with a common positive lower bound on the gap in lattice units. The threshold is uniform in the coupling. The gap bound is not.

## Earlier work

The core of this mechanism is not new. The finite rank test, its success under a bounded cost of changing size and a small midpoint defect read from six boxes, the integer limit and a bound on the number of phases under separation hypotheses were posted by DrEli7 on 29 December 2026 (github.com/DrEli7/yang-mills-lattice-notes). We give independent proofs for a reading with three durations on one section. We add a sufficient inequality in the coupling, one in the size, and examples showing what positivity alone cannot give. Both inequalities remain open for the four-dimensional Wilson model. There is no continuum conclusion and no Lean formalization of this text.

## Files

* [Article](two-temperatures-wilson.pdf). Section 1 states the result and describes the earlier notes with the same mechanism. Sections 2 to 5 give the proofs, Section 6 the two criteria, Section 7 the examples and Section 8 the comparison with previous work.
* [LaTeX sources](latex-source/). Compile alternative.tex three times with pdflatex, shell escape disabled.

The rank-one lemma used in Section 6 at low entropy is formalized in the Lean package 10.5281/zenodo.25790853. The rest of this text has no Lean formalization.

## Authorship and review

The author proposed ideas, leads and analogies, suggested the picture of a vacuum that forgets or keeps a memory, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements and the proofs were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
