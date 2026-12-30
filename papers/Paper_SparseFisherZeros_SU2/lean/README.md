# Two periodic cubes and mean plaquettes: Lean 4 sources

Companion of "Sparse Fisher zeros, mean plaquettes and the gap of lattice Yang–Mills theory", DOI 10.5281/zenodo.25803786. Kévin Rémondière, 2026. Apache-2.0, see LICENSE and the NOTICE files.

The last module is [DeuxCubes](src/DeuxCubes.lean). Lengths of `boite` count pairs of links, so n = N/2.

* `cube_sandwich`: G(2n) ≤ D(n) ≤ 203 G(n), D(n) = 16 log Z(cube n) − log Z(cube 2n).
* `gap_of_cube`: if 8 ≤ n, 4 ∣ n and D(n) ≤ log 1.01402 at β, then the one-box test passes at 2n and the transfer gap conclusion holds there.
* `cube_deriv`: dD/dβ = 96 N⁴ (mean plaquette on N⁴ − mean plaquette on (2N)⁴).
* `cube_eq_integral`, `gap_of_integral`: D is the integral of this derivative from 0, so one finite integral of mean plaquettes is a sufficient test.
* `cubes_from_A`: with the entry hypothesis `R C` and the slope bound `CubeBand β₀ C`, both **assumed**, the test passes on arbitrarily large boxes at every β ≥ β₀.

Nothing here proves the slope bound, and nothing concerns the continuum limit.

**Rebuild.** `lake exe cache get`, then `lake build`, in this directory (Lean 4.32.0, Mathlib 81a5d257c8e410db227a6665ed08f64fea08e997). `records/` holds the SHA-256 of every compiled module, the replay of the 38 modules with the official `leanchecker`, and the run of the independent checker `nanoda` on the six statements above. Mathlib itself was not replayed.

The statements, the proofs and the Lean code were found and written by large language models of several companies; no mathematician has reviewed them.
