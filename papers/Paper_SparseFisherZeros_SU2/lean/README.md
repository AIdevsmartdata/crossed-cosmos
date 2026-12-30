# Two periodic cubes and mean plaquettes: Lean 4 sources

Companion of "Sparse Fisher zeros, mean plaquettes and the gap of lattice Yang–Mills theory", DOI 10.5281/zenodo.25808759 (version 1.1; version 1.0 is 10.5281/zenodo.25803786). Kévin Rémondière, 2026. Apache-2.0, see LICENSE and the NOTICE files.

The last module is [DeuxCubes](src/DeuxCubes.lean). Lengths of `boite` count pairs of links, so n = N/2.

* `cube_sandwich` (8 ≤ n, 4 ∣ n): G(2n) ≤ D(n) ≤ 203 G(n), D(n) = 16 log Z(cube n) − log Z(cube 2n).
* `gap_of_cube`: if 8 ≤ n, 4 ∣ n and D(n) ≤ log 1.01402 at β, then the one-box test passes at 2n and the transfer gap conclusion holds there.
* `cube_deriv`: dD/dβ = 96 N⁴ (mean plaquette on N⁴ − mean plaquette on (2N)⁴).
* `cube_eq_integral`, `gap_of_integral`: D is the integral of this derivative from 0, so one finite integral of mean plaquettes is a sufficient test.
* `cubes_from_A`: with the entry hypothesis `R C` and the slope bound `CubeBand β₀ C`, both **assumed**, with β₀ > 0 and C ≥ log 1.01402, the test passes on arbitrarily large boxes at every β ≥ β₀.

**New in version 1.1: the theorems on zeros.** `Zcube s z` is the partition function of the periodic cube with s links per side at complex coupling z, and the two cubes of rank k have sides 2·2^k·N₀ and 4·2^k·N₀, with N₀ ≥ 2. The conclusion of the three theorems is the same: there is one n > 0, a multiple of 4, such that for every β in [0,B] the box test passes (`Wide β n`: Z(3n/2,2n,2n,2n)⁴ ≤ 1.01402 Z(2n,2n,2n,2n)³, sides in links) and the transfer operator has a gap at least 1/(5n), per lattice step, on every periodic section whose three sides are even and at least 2n links (`GapConclusion β n`). Sections with an odd side and twisted sectors are not covered.

* [`uniform_gap_of_no_pinching`](src/ZD_SansPincement.lean): enough that every b in [0,B] has a disc in which, for infinitely many ranks k (which may depend on b), the two partition functions have no zero.
* [`uniform_gap_of_log_tube`](src/ZE_TubeLog.lean): enough that, for infinitely many ranks k, they have no zero at distance less than c/(k+1) from [0,B], for some fixed c > 0.
* [`uniform_gap_of_few_zeros`](src/ZG_FewZeros.lean): enough that, for infinitely many ranks k, at most 2^(ηk) distinct points at that distance are zeros of one of them, for some fixed η < 1.

Two consequences need no hypothesis on the zeros ([ZH_Dichotomy](src/ZH_Dichotomy.lean)):

* `gap_or_pinching`: for every B, either the conclusion above holds on [0,B], or there is a real coupling b in [0,B] such that every disc around b contains, for all large ranks k, a zero of one of the two partition functions.
* `gap_or_many_zeros`: for every B, c > 0 and η < 1, either the conclusion holds on [0,B], or for all large k no set of at most 2^(ηk) points contains all the zeros at distance less than c/(k+1) from [0,B].

`uniform_gap_of_few_zeros` is a form of the criterion of the article for dyadic sizes, with a stronger hypothesis (it counts distinct zeros of the two partition functions, not poles of the derivative of the pressure difference) and a gap on sections with even sides only. **No hypothesis on zeros is verified in these sources for any B > 0, and none is proved for SU(2) at intermediate coupling.**

Nothing here proves the slope bound, and nothing concerns the continuum limit.

**Rebuild.** `lake exe cache get`, then `lake build`, in this directory (Lean 4.32.0, Mathlib 81a5d257c8e410db227a6665ed08f64fea08e997). `records/` holds the SHA-256 of the source of every compiled module, the replay of the 53 modules with the official `leanchecker`, and the run of the independent checker `nanoda` on the eleven statements above. Mathlib itself was not replayed.

The statements, the proofs and the Lean code were found and written by large language models of several companies; no mathematician has reviewed them.
