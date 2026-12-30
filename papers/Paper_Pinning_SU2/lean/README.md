# A pinning inequality for O(4) spins and SU(2) lattice gauge fields: Lean 4 sources

Companion of "A pinning inequality for O(4) spins and SU(2) lattice gauge fields at every coupling", DOI 10.5281/zenodo.25814327. Kévin Rémondière, 2026. Apache-2.0, see LICENSE.

The group is the unit sphere of the quaternions (type `G`) with its Haar probability `haarG`; `(g : Q).re` is half the trace.

## Main statements

* [`pinning`](src/KP_Epingle.lean). A finite set S of spins with values in SU(2), some of them fixed to values ω; edges e between spins with couplings J_e ≥ 0 and arbitrary group elements L_e; integrated sites i, each coupled to spins n with b_n ≥ 0 and arbitrary group elements M_n. The weight after integration over the sites i is

  Φ_{L,M}(σ) = ∏_i z(‖Σ_n b_n σ_n M_n‖) · exp(Σ_e J_e Re(σ_x L_e σ_y⁻¹)), z(t) = ∫ exp(t Re g) dg.

  For every L, M, ω and every configuration B equal to ω on the fixed spins, **Φ_{L,M}(B) · Z_{1,1}(1) ≤ Φ_{1,1}(1) · Z_{L,M}(ω)**: the density at B under any boundary condition and external field is at most the density at the aligned configuration under the aligned boundary condition.
* [`comparison`](src/KP_Epingle.lean). For couplings J_e of any sign, Z(Jκ) ≤ Z_{L,ω}(J), where κ_e = Re(B_x L_e B_y⁻¹) for any B equal to ω on the fixed spins, and the left side has fixed spins 1 and L = 1.
* [`cube_pinning`](src/KP_Cube.lean). The Wilson weight on the cube [0,2]^(n+1), in the links at its centre: `k 0`, `k 1` are the two links towards x₀ = 0 and x₀ = 2, `B` the 2n links of the median wall x₀ = 1. The products of the boundary links are arbitrary group elements `T` (side plaquettes) and `L` (wall plaquettes). For every β ≥ 0, every T, L and every wall field B, the inequality above holds for the density of B.
* [`wilson_cube_density_le`](src/KP_Reseau.lean). The same statement written on the lattice: vertices {0,1,2}^(n+1), a unit quaternion on every link, the Wilson action as the sum of Re of the holonomies of all plaquettes, an arbitrary field ω on the links of the topological boundary. `wallDensity β ω B` is the density, with respect to Haar measure, of the field B on the free links of the wall x₀ = 1. **For every β ≥ 0, ω and B, wallDensity β ω B ≤ wallDensity β 1 1.**
* [`chain_pinning`, `chain_density_le`](src/KP_Chaine.lean). The block [0,m+1]×[0,2]^d with all its walls x₀ = 1,…,m, for every m and d and every β ≥ 0. The wall fields are `σ (s,w)`; the links between consecutive walls are integrated, which gives factors z(‖C_i‖) with C_i = Σ_w β σ_{i+1,w} M_{i,w} σ_{i,w}⁻¹; the products of boundary links are the arbitrary group elements M (side plaquettes) and L (wall plaquettes), and the spins of the end faces are 1.
* [`pair_core`, `pair_lemma`](src/KC_Paire2.lean). Two coupled integrated links: ∫ F(h^r, K) dr ≤ F(h, 1) + F(1, K) − F(1, 1) under the hypotheses of the lemma of the article. It uses, on any finite graph, `planar_angle` and `planar_field` ([KC_Paire](src/KC_Paire.lean)), which rest on Ginibre's inequality with phases ([KC_Mur1](src/KC_Mur1.lean)), the FKG inequality on a cube ([KC_Mur2](src/KC_Mur2.lean)) and Hopf coordinates ([KC_Hopf](src/KC_Hopf.lean)).
* [`blocks`](src/KC_Blocs.lean). The analytic content of the theorem on larger blocks with closed interior loops: a product of wall factors, factors with one integrated link and factors with two coupled integrated links, whose words are functions of the wall field that commute with conjugation. The geometric step from the lattice to this form is on paper.
The proofs use the average of r x r⁻¹ over the group (`integral_conj_mul_re`), the convexity of log z (`Lam_convex`, `Lam_comparison`), and the convexity of f ↦ log ∫ exp f (`gibbs_J1`), all in [KP_Moyenne](src/KP_Moyenne.lean).

## Modules shared with another article

The modules KC_Mur3, KC_Mur4, KC_Doux, KC_Couche and KC_HopfSU2 also contain theorems of "The mean Casimir of the flux between flat walls in four-dimensional SU(2) lattice gauge theory", doi:10.5281/zenodo.25810420. They are included because later modules depend on them. In the comments of these modules, "the article" and the numbers "Theorem 6" and "Theorem 10" refer to that article, not to the one this archive accompanies. In KC_Blocs, KC_Paire and KC_Paire2, "Theorem `blocks`" and "Lemma `pair`" are Theorem 3 and Lemma 5 of the present article.

## Not formalized

The geometric step from the lattice to the forms above, except for the cube, the two-dimensional theorem and its lemma on zeros, the determinant inequality and the counterexample. **Nothing here proves an area law, a mass gap, or anything on the continuum limit.**

**Rebuild.** `lake exe cache get`, then `lake build`, in this directory (Lean 4.32.0, Mathlib 81a5d257c8e410db227a6665ed08f64fea08e997). `records/` holds the SHA-256 of the source of every module, the replay of the modules with the official `leanchecker`, and the run of the independent checker `nanoda` on the statements above (53,887 declarations, no error). Mathlib itself was not replayed.

The statements, the proofs and the Lean code were found and written by large language models of several companies; no mathematician has reviewed them.
