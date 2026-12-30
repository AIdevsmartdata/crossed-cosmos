# The first doubling of the mean Casimir in four-dimensional SU(2) lattice gauge theory: Lean 4 sources

Companion of "The mean Casimir of the flux between flat walls in four-dimensional SU(2) lattice gauge theory", version 1.1, DOI 10.5281/zenodo.25814328 (version 1.0: 10.5281/zenodo.25810420). Kévin Rémondière, 2026. Apache-2.0, see LICENSE.

The group is the unit sphere of the quaternions (type `G`) with its Haar probability `haarG`. `rot X t` is exp(tX) for a unit imaginary quaternion X (`UnitIm X`).

## The lattice theorem

[`theorem_two`](src/KC_Ward.lean): for all natural numbers b ≥ 2, ℓ₂, ℓ₃ ≥ 1 and every β > 0, with e = √(7β/(7β+6)),

(2b/(ℓ₂ℓ₃)) · K ≤ βe − βe²/(24β+3) < β − 3β/(7β+6),

where K = −(d²/dΘ²) log Z(Θ) at Θ = 0 and Z (`Zcyl`) is the partition function of the Wilson action on the cylinder [0,2]×[0,b]×(ℤ/ℓ₂×ℤ/ℓ₃) with a frozen flat lateral wall of holonomy exp(ΘX). `Zcyl_regular` states that Z > 0 and that log Z is twice differentiable.

The lattice is written out in [KC_Cylindre](src/KC_Cylindre.lean), T being the torus:

| Lean | article | number |
|---|---|---|
| `Ray` = ZMod (2b) × T | links from an interior site (1,y) to the wall | 2b per site of T |
| `ω.1` | links (1,y)–(1,y+1) | b − 2 per site of T |
| `ω.2` | transverse links at the interior sites | 2(b − 1) per site of T |
| `Plaq.inl` | plaquettes of the 01 plane, each with flux Θ/(2b) | 2b per site of T |
| `Plaq.inr` | plaquettes with a ray and its translate | 4b per site of T |
| `innerAction` | 1μ plaquettes on the links `ω.1`, and 23 plaquettes | 2(b − 2) + (b − 1) per site of T |

The holonomy is spread evenly over the 2b plaquettes of each rectangle **in the definition**. The gauge transformation of the wall that achieves this, and the identification of the table with the sublattice of ℤ⁴, are on paper. The constant factor exp(−β·#plaquettes) of the article is omitted; it does not change logarithmic derivatives.

## Width one, at every length (new in version 1.1)

[`su2_slab_series`, `su2_curvature_series`, `su2_Ktilde_double`, `su2_slab_series_torus`](src/KC_HopfSU2.lean). Let V be a finite set with transverse edges (V = ℤ/ℓ₂×ℤ/ℓ₃ with nearest neighbours in the last statement). `Zg β m X Θ` is the partition function of SU(2)-valued spins on m layers × V with Haar measure, coupling β Re(q̄ q′) between neighbours, and end layers fixed to 1 and to exp(ΘX); the length is a = m + 1. For all β ≥ 0, all lengths, all angles and every unit imaginary X, with F = −log Z and K = −(log Z)''(0):

* F_{a+a'}(Θ+Θ') − F_{a+a'}(0) ≤ [F_a(Θ) − F_a(0)] + [F_{a'}(Θ') − F_{a'}(0)];
* K_{a+a'} (x+y)² ≤ K_a x² + K_{a'} y² for all real x, y, hence (2a) K_{2a} ≤ a K_a;
* 1/K_{a+a'} ≥ 1/K_a + 1/K_{a'} **if the three K are positive**; that they are is not proved here.

This is Theorem 6 of the article for the slab model. That the lattice cylinder of width one reduces to this model is on paper. The proof goes through

* [`ginibre_phase`, `ginibre_cov`, `ratio_antitone`](src/KC_Mur1.lean): Ginibre's inequalities with phases on a compact abelian group;
* [`fkg_cube`](src/KC_Mur2.lean): the FKG inequality for continuous functions on [0,1]^I;
* [`R_antitone`](src/KC_Mur3.lean), [`frozen_le_free`](src/KC_Mur4.lean): on any finite graph, with fields and attachments in one coordinate plane, the ratio of the partition functions with and without angles does not increase with the strength of the attachments, and the limit of frozen spins;
* [`slab_series`](src/KC_Couche.lean), [`hopf_haar`](src/KC_Hopf.lean): the slab in Hopf coordinates (r, θ, φ), and the identity ∫ r f dr dθ dφ = ½ ∫ f dHaar. (The header of KC_Mur3, written earlier, still says that this identification is on paper.)

## Positivity on the lattice cylinder (new in version 1.1)

[`cylinder_positive`](src/KC_Positif.lean): for the cylinder of `theorem_two` with β ≥ 0 and every Θ, 0 ≤ K, Z(Θ) ≤ Z(0), Z(0) − Z(Θ) ≤ 2K Z(0) and (1 − KΘ²/2) Z(0) ≤ Z(Θ). The proof is by reflection on the circle. The statement c_n ≥ 0 about SU(2) characters is on paper.

## Other statements

* [`ring_two`, `mean_plaquette_two`](src/KC_Ring.lean): finite systems of spins in S³ with couplings β Re(q̄ᵢ m qⱼ), arbitrary unit quaternions m, at most six couplings per spin. The mean of a coupling between two different spins is at most √(7β/(7β+6)) if no other coupling joins the same two spins, and the response to a flux through such couplings is bounded accordingly. `ring_one` has √(6β/(6β+3)) for couplings between two different spins without the second condition.
* [`ward_ring`](src/KC_Ward.lean): the bound with the second-order operator of the article, for such a system with a ring whose consecutive spins are joined by one coupling only, given a bound ε ≤ 1 on the mean ring couplings and a counting condition on the couplings.
* [`casimir_controls_every_angle`](src/KC_Casimir.lean): for a probability p on the positive integers with a second moment and φ(θ) = Σ pₙ χₙ(θ)/n, −(log φ)''(0) = Σ pₙ(n²−1)/3 =: K, 1 − φ(θ) ≤ Kθ²/2, |1 − φ(θ)| ≤ 2P(n ≥ 2) ≤ 2K, and φ(π) = 1 − 2P(n even). That the cylinder has such a law (c_n ≥ 0) is on paper.
* [`series_step`](src/KC_Series.lean): convolution on the group, fibred over a compact space, adds the bounds on second derivatives like conductances. The reduction of two glued slabs to this statement is on paper.
* [`soft_theorem`, `soft_theorem_general`, `inf_eq_zero`, `tendsto_along_chain`](src/KC_Doux.lean): the conditional theorem of Section 7 as a statement on functions F(n, A). Its hypotheses are **assumed**; none of them is verified for gauge fields.

**Nothing here proves a decrease at more than the first doubling, an area law, a mass gap, or anything on the continuum limit.**

**Rebuild.** `lake exe cache get`, then `lake build`, in this directory (Lean 4.32.0, Mathlib 81a5d257c8e410db227a6665ed08f64fea08e997). `records/` holds the SHA-256 of the source of every module, the replay of the 17 modules with the official `leanchecker`, and the run of the independent checker `nanoda` on the main statements listed in `records/nanoda.json` (58,624 declarations, no error). Mathlib itself was not replayed.

The statements, the proofs and the Lean code were found and written by large language models of several companies; no mathematician has reviewed them.
