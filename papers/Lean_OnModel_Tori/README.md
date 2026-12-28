# Exponential decay of the two-dimensional O(n) model on tori, n ≥ 3: a Lean 4 extension of OpenAI's proof

Version 1.0.0, 28 December 2026. Kévin Rémondière (independent researcher, ORCID 0009-0008-2443-7166). Zenodo [10.5281/zenodo.25731245](https://doi.org/10.5281/zenodo.25731245). Licence: Apache-2.0.

**Authorship.** The folder `OAI` is the work of OpenAI. For the folder `Torus`, the author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statement, the proof and the Lean code were found and written by large language models, and checked by other runs of those models. No mathematician has reviewed the files.

**In one paragraph.** The classical O(n) model puts a unit vector of ℝⁿ on each site of a graph, with weight exp(∑ b(e) σ_v·σ_w) over the edges e = vw. OpenAI proved that for n ≥ 3 the spin correlation decays exponentially on all finite free subgraphs of ℤ², at every temperature, and formalized the proof in Lean 4. These files extend the Lean proof to discrete tori.

## The theorem

`Torus/Statement.lean` holds the definitions and the statement alone. In words:

For every n ≥ 3 and β > 0 there are A, m > 0 and L₀ such that, on every torus ℤ/L₁ × ℤ/L₂ with L₁, L₂ ≥ L₀ and for all couplings 0 ≤ b(e) ≤ β, one for each edge,

    0 ≤ ⟨σ_x·σ_y⟩ ≤ A exp(−m d(x,y))   for all sites x, y,

where d is the larger of the two cyclic distances. The constants depend only on n and β. They are not explicit, and the length 1/m given by the proof is enormous.

In Lean this is `OAI.ClassicalON.Torus.torus_decay : TorusDecay`, proved in `Torus/Main.lean`. `Torus/Check.lean` states it again in full and prints its axioms: `propext`, `Classical.choice`, `Quot.sound`.

## Why

For n = 4 this is property (H_β) in *Three-dimensional SU(2) lattice gauge theory with widely spaced or stiff spatial layers*, version 1.2 ([10.5281/zenodo.25731301](https://doi.org/10.5281/zenodo.25731301)). There it is the only input on the O(4) model. The rest of that article is not formalized.

## The proof in short

OpenAI's estimate for one annulus says that, with both boundaries pinned, the annulus N ≤ |v − z| ≤ 2N is crossed by random-cluster bonds with probability at most ε, uniformly over couplings in [0, β], once N is large. The new files do the following.

| File | Content |
|---|---|
| `Rings`, `RingLabels`, `RingFactor` | Annuli in an arbitrary finite graph with a radius function. Disjoint pinned annuli are crossed independently, and pinning increases the probability. |
| `RingChart`, `Cyclic`, `TorusRadius` | An annulus of a torus with sides at least 4N + 2 has a chart into ℤ², so OpenAI's estimate applies. |
| `Corner`, `Net`, `Chains`, `Codes` | A net of mesh N. A long connection gives a chain of net points with mutual distances above 4N and jumps of at most 11N. A chain of m jumps has at most 5625^m choices. |
| `Tail`, `Main` | Union bound, exponential form, and the passage from connection probabilities to correlations by OpenAI's theorems for arbitrary finite graphs. |

## What is NOT proved here

1. Tori with a side below L₀, explicit constants, infinite volume, a transfer gap or a continuum limit.
2. Decay for observables other than the spin two-point function.
3. Anything about gauge theory.

## How to check

    lake exe cache get
    lake build
    sha256sum -c SHA256SUMS

Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, as in OpenAI's repository. After Mathlib the build takes about eleven minutes on a six-core machine.

The folder `receipts` holds the output of the checks on these exact files. The build from scratch succeeds. The independent checker nanoda accepts the 60157 declarations on which `torus_decay` and OpenAI's `main` depend, with the three usual axioms only. lean4lean accepts the 14 new modules. lean4lean also accepts OpenAI's modules, checked one by one. nanoda refuses an export in which the proof of `torus_decay` was replaced by another one.

The kernel checks that the proof proves the statement as written. `Torus/Statement.lean` is there so that a reader can judge the statement.
