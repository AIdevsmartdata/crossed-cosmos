# Stiffness, confinement in the hierarchical SU(2) gauge model, and one block of the Wilson lattice: Lean 4 sources

Companion of "Curvature lowers the stiffness in the four-dimensional Migdal–Kadanoff recursion", DOI 10.5281/zenodo.25807800. Kévin Rémondière, 2026. Apache-2.0, see LICENSE.

The group is the unit sphere of the quaternions (type `G`), with its Haar probability `haarG`. For a function `f` which is C², positive and central on the sphere (`Adm f`), `Stiff f J` says that −d²/dt² log f(V e^{tX}) at t = 0 is at most J for all V in the group and all unit imaginary X. The recursion is T f = (f⁴/∫f⁴)^{*4}, that is, the fourth power followed by the fourth convolution power. Its iterates from the Wilson weight e^{β Re q} are `F β n`.

Main statements, all in the namespace `YM.MK`, all without hypotheses on β other than β ≥ 0:

* [`haar_stiff_step`](src/ZF3_Final.lean): `Stiff f J` implies `Stiff (T haarG f) (J - J / (12 + 6 * J))`.
* [`stiff_iterate`](src/ZF_Confinement.lean): the stiffness after n steps is at most `Jseq β n`, with J₀ = β and Jₙ₊₁ = Jₙ − Jₙ/(12 + 6 Jₙ).
* `enters`: for n ≥ ⌈18β⌉ + 140, |F β n U − 1| ≤ 1/100 for every U.
* `confinement_explicit`, `confinement`: |F β n U − 1| ≤ exp(−σ 4ⁿ) for n ≥ ⌈18β⌉ + 141, with σ = log 100 / 4^(⌈18β⌉ + 141) > 0.
* [`fundamental_area_law_explicit`](src/ZL_AreaLaw.lean): |∫ Re(V) F β n V dV| ≤ exp(−σ 4ⁿ) for the same n and σ (`fundamental_area_law` is the version with unspecified constants).

For n ≥ 1, F β n is by construction the density of the holonomy of the boundary loop of the hierarchical lattice of depth n. This loop has side 2ⁿ and area 4ⁿ in units of the initial plaquette, so the last statement bounds its expectation by an area law at every coupling. This reading is that of the model; the Lean statements are about the recursion. The number σ is only a lower bound. Convergence to strong coupling and confinement in this model are due to K. R. Ito (Phys. Rev. Lett. 55 (1985) 558) and to V. F. Müller and J. Schiemann (1985–1988). 

One block of the ordinary Wilson lattice:

* [`block_stiff`](src/ZK_Block.lean): a statement on finite graphs. Vertices are the integrated links from an interior site to the boundary (rays), edges are the plaquettes that contain two rays, at most k edges meet at a vertex, and further integrated links carry an arbitrary positive continuous weight. If the plaquette weight has stiffness J, then along B_e e^{t a_e X_e} the second derivative of −log of the block integral is at most (J − J/(12 + (3/2) k J)) Σ a_e², for every boundary field B and every J ≥ 0.
* `block24_stiff`: the box [0,2]⁴ with its eight rays and 24 plaquettes, constant J − J/(12 + 9J).

This is one step. It is not iterated, and **nothing here proves confinement or a mass gap for the Wilson theory on the ordinary four-dimensional lattice, nor anything on the continuum limit.**

**Rebuild.** `lake exe cache get`, then `lake build`, in this directory (Lean 4.32.0, Mathlib 81a5d257c8e410db227a6665ed08f64fea08e997). `records/` holds the SHA-256 of the source of every module, the replay of the 18 modules with the official `leanchecker`, and the run of the independent checker `nanoda` on the statements above. Mathlib itself was not replayed.

The statements, the proofs and the Lean code were found and written by large language models of several companies; no mathematician has reviewed them.
