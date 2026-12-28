# Electric screening in the SU(2) Wilson model with one periodic time step: a Lean 4 proof of the main theorem

Version 1.1.0, 28 December 2026. Deposited by Kévin Rémondière (independent researcher, ORCID 0009-0008-2443-7166). Licence: Apache-2.0.

**In one paragraph.** These files check with Lean 4 Theorem 1.1, now in full, and Proposition 2.1 of the text *Electric screening in the SU(2) Wilson model with one periodic time step* (doi [10.5281/zenodo.25694870](https://doi.org/10.5281/zenodo.25694870)), both with the constant of the text. The model is SU(2) lattice gauge theory with the Wilson action on a spatial lattice of dimension `d ≥ 2` with ONE periodic time step. For every inverse coupling `β ≥ 1` we prove a volume-independent estimate for conditional means of specified products of time-link coordinates on finite tori. In periodic limits and in translation-invariant probability states absolutely continuous with respect to a periodic limit, we bound correlations of square-integrable functions on separated coordinate half-spaces whenever at least one function is odd under time reflection. In this odd sector the transfer operator has a gap that does not depend on the section. There is no `sorry`, and no axiom beyond the three usual ones of Mathlib. **This is not a complete mass gap and not the Clay problem**: one time step, fixed lattice spacing, odd observables only, and a tiny constant.

The author, Kévin Rémondière, proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The code, the statements and the proofs were found, written and checked by large language models of two companies. No mathematician has reviewed the files.

**New in version 1.1.0.** Version 1.0.0 (doi [10.5281/zenodo.25699501](https://doi.org/10.5281/zenodo.25699501)) covered the finite volume only: Proposition 2.1 and the last sentence of Theorem 1.1. This version adds the infinite states, that is, the rest of Theorem 1.1: the statement `StatementStates.lean`, its check `CheckStates.lean`, the ten modules `Ecran/States*.lean` and section 13 of `PROOF.md`. `Statement.lean` and `CheckStatement.lean` have not changed. The code of the seventeen older modules has not changed either; only their headers and a few comments have.

## Start here

| File | Content |
|---|---|
| `StatementStates.lean` | The statement on the infinite states alone, in English, with 2 × 2 complex matrices. It imports only Mathlib and `Statement.lean`. Eleven short definitions, each explained in words, and a guide to the symbols for readers who do not know Lean. |
| `Statement.lean` | The two statements in finite volume alone, in English, with 2 × 2 complex matrices and `import Mathlib` only. |
| `CheckStates.lean`, `CheckStatement.lean` | Prove the statements of these two files from the folder `Ecran`. They also show that the two bounds on correlations are not empty: there are functions that meet the hypotheses and for which the left side is not zero. |
| `PROOF.md` | The proofs on paper that the Lean files follow, in English, with the numbers of the lemmas quoted in the comments. |
| `Ecran/` | Twenty-seven chained modules, 12,632 lines with their comments: the proofs, written with unit quaternions. The ten modules `States*` treat the infinite states. |
| `NOTICE`, `LICENSE` | Origin of the few reused proofs; the licence. |
| `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` | Lean 4.34.0 and Mathlib v4.34.0 (revision `5ed2965256430c3649e86755f9576b54eca72435`). |
| `receipts/` | Output of the checkers on these files, and the script that runs them. |
| `SHA256SUMS` | Checksums: `sha256sum -c SHA256SUMS`. |

## The statements

Statements 1 and 3 together are Theorem 1.1 of the text (`CheckStates.theorem_1_1`). Statement 2 is its Proposition 2.1. In all three, `c_d = ρ/(1+3ρ) · 3/((d+1) 2^28) / 78` with `ρ = (2(8d+8+9/4))^{-8}`, formula (3.1) of the text: `c_2 ≈ 8.28·10⁻²⁵`, `c_3 ≈ 7.39·10⁻²⁶`.

**1. The infinite states** (`ElectricScreening.InfiniteVolumeScreening`, proved by `CheckStates.infiniteVolumeScreening`).

A field on `ℤ^d` is a matrix of SU(2) on each spatial link and a matrix `V_x` of SU(2) on each site: the time link, which comes back to the same site. A *periodic limit* is a weak limit of the Wilson measures of a sequence of tori, all of whose sides tend to infinity. Let `d ≥ 2` and `β ≥ 1`.

* There is at least one periodic limit, and every periodic limit is invariant under translations.
* Let `ν` be a probability measure that is invariant under translations and absolutely continuous with respect to a periodic limit; every periodic limit is such a measure. Take an axis `j` and an integer `t ≥ 0`. Let `F` and `G` be complex Borel functions, square integrable for `ν`. Let `F` depend only on the half-space `x_j ≤ 0`, and `G` only on the half-space `x_j ≥ t` (a link counts when both its ends do). Let at least one of them be odd under time reflection, which replaces every `V_x` by its inverse. Then

      | ν(F̄ G) − conj ν(F) · ν(G) |  ≤  exp( − c_d t / β ) ‖F‖ ‖G‖ ,    with the norms of L²(ν).

**2. Correlations in finite volume** (`ElectricScreening.Screening`, proved by `CheckStatement.screening`).

Spatial torus with sides `N i ≥ 4`, `d ≥ 2`; `U` is a matrix of SU(2) on each spatial link, `V` a matrix of SU(2) on each site; product of the Haar measures; density proportional to `exp(β Σ_p ½ tr U_p)` over all plaquettes, `β ≥ 1`. The coordinate 0 of `V_x` is half its trace; the coordinates 1, 2, 3 change sign under `V_x ↦ V_x⁻¹`.

Let `A` and `B` be two disjoint sets of sites at graph distance at least `D`, and `M` a product of `q` coordinates of the `V_x`, `x ∈ A ∪ B`, with an odd number of coordinates of index 1, 2, 3 in `A` and an odd number in `B`. Then

    E | E[ M | U ] |  ≤  2 (1 + q) e^{q/2} exp( − c_d D / β ).

**3. The transfer operator in the odd sector** (`ElectricScreening.OddSectorGap`, proved by `CheckStatement.oddSectorGap`). Cut the torus across one of its axes; let `T` be the transfer operator from one slice to the next, on the real `L²` of a slice (kernel (4.1) of the text, written out in `Statement.lean`). For `β ≥ 1` and every section with sides at least 4, `T` has a continuous, strictly positive ground state, even under time reflection, whose eigenvalue `λ₀` is the norm of `T`; and on the functions that are odd under time reflection

    ‖T f‖  ≤  λ₀ e^{−c_d/β} ‖f‖ .

The section does not enter the constant. `Ecran.lecture_Z` and `Ecran.lecture_tore` give the corresponding cyclic integral identities. The partition function is the trace of a power of `T`. For two continuous slice observables, the numerator of the expectation is the corresponding trace with both insertions. `Ecran.trou_impair_complexe` proves the same bounds on the complex `L²`.

The files prove more than these statements:
* `Ecran.ecrantage_etats`: statement 1 with the larger constant `κ_d = 2/(945 (4d+7)(88d+9)^8)` in the place of `c_d`; `ν` need only be invariant along the axis `j`, and `F` and `G` need only be equal, almost everywhere, to functions of their half-spaces. `Ecran.theoreme_1_1` is Theorem 1.1 in one statement.
* `Ecran.existe_limite_periodique_le_long`: every sequence of tori whose sides tend to infinity has a subsequence with a periodic limit. `Ecran.LimitePeriodique.reflexion_positive`: every periodic limit is reflection positive with respect to the planes of sites, for `β ≥ 0`.
* `Ecran.deux_points`: for two sites, `2 exp(−κ_d D/β)` bounds the mean of a function of `U` which dominates every conditional two-point function of the vector parts; this contains formula (1.3) of the text. `Ecran.monomes`: `(q²/2) exp(−κ_d D/β)` for the products of statement 2 when `D ≥ 1`. `Ecran.trou_impair`: statement 3 with `κ_d`.

## What is NOT proved here

1. **Nothing on even observables.** Half the trace of `V_x` is even under time reflection. Its correlations are not treated. No complete mass gap follows, not even for one time step.
2. **Sections 5 and 6 of the text are not checked.** Section 5 constructs two ordered states for `d = 2` and large `β`: their existence is not checked here (if they exist as stated, statement 1 applies to both). Section 6 discusses longer time periods.
3. **Nothing on the number of periodic limits**, and no example of a state `ν` other than the periodic limits.
4. **The proof of Proposition 2.1 in the text is not checked.** Lean checks the same statement by another proof (`PROOF.md`, sections 1 to 11). The write-up of sections 2 and 3 of the text remains unchecked by a machine. For the infinite states the Lean proof follows section 4 of the text, with three simplifications (`PROOF.md`, section 13).
5. **The bound is qualitative.** In statement 2, for two sites and `d = 2`, it says nothing before `D ≈ 3.4·10²⁴ β` (`Ecran.Fidelite.portee`: nothing up to `10²⁴ β`, less than 1/100 from `10²⁵ β`). In statement 1, at the distance `10²⁴ β` and for `d = 2`, it is better than the Cauchy–Schwarz inequality by less than a factor 3.
6. **One time step, fixed lattice spacing.** No longer time period, no continuum limit, no zero temperature limit.
7. The Lean kernel checks that the proofs prove the statement as written. It does not check that the statement is the right one. `Statement.lean` and `StatementStates.lean` are there so that a reader can judge that, and `Ecran/Fidelity.lean` and `Ecran/StatesFidelity.lean` prove links between the definitions and usual objects.

## Do the definitions mean what they say?

For the infinite states, `Ecran/StatesFidelity.lean` proves, among others:
- `limite_faible`: a periodic limit is a limit in the space `ProbabilityMeasure` of Mathlib, whose topology is that of weak convergence;
- `mesurable_tribu_iff`: a function is measurable for the σ-algebra of a region if and only if it is Borel and depends only on the sites of the region and on the links with both ends in it;
- `periodise_injective`: reading a field of a torus periodically on `ℤ^d` loses nothing;
- `temoin_limite`, `egalite_zero`: the first vector coordinate of a time link has a positive norm in every periodic limit; at `t = 0` the bound is then an equality between positive numbers (`CheckStates.equality_at_zero` with matrices);
- `exempleJauge_admissible`, `exemple_ecrante`: the example of the text, `v_x · Im U_p`, is gauge invariant, odd, continuous and local; and what the theorem says of it.

For the finite volume, `Ecran/Fidelity.lean` proves, among others:
- `versMatrices`, `haar_matrices`: unit quaternions and matrices of SU(2) are isomorphic, the real part is half the trace, and the image of the measure used is the invariant probability;
- `une_fois`: when the sides are at least 3, each link and each spatial plaquette is counted once;
- `distance_graphe`: the distance used is the distance of the nearest neighbour graph;
- `invariance_de_jauge`: both parts of the action are gauge invariant (a link taken in the wrong direction would break this);
- `loi_proba`, `margeU_marginale`, `moyV_esperance`: the measure has mass one, and the quotient of integrals is the conditional expectation of Mathlib;
- `sans_convention`: no denominator vanishes and every integrated function is integrable, so nothing is zero by convention;
- `proposition_2_1_relue`: the proposition with the conditional expectation and the graph distance of Mathlib;
- `temoin_partout`, `deux_sites`: the left side is positive for every pair of sites, and two distinct sites meet all the hypotheses.

In statement 2 the absolute value is inside the mean over `U`. Outside, the left side would vanish for two distinct sites by gauge invariance (an argument by hand, not in the files).

## Main names

The names and the comments of the folder `Ecran` are French.

| Lean | Meaning | Lean | Meaning |
|---|---|---|---|
| `ChampU`, `ChampV` | fields on the links, on the sites | `Pas`, `arrivee`, `visites`, `hol` | step of a walk, its end, its visits, holonomy |
| `actionU`, `actionV` | spatial part, part with the time direction | `boite`, `mot`, `insere` | box, detour, insertion |
| `poids`, `Z` | weight, partition function | `Bon`, `perte` | good pair, loss |
| `moyV`, `margeU` | conditional mean given `U`, law of `U` | `touche`, `commence` | touches a box, starts a detour in it |
| `coord`, `distance` | coordinates of a quaternion, distance | `deux_points`, `monomes` | two-point bound, products |
| `cPublie`, `kappa` | constant of the text, larger constant | `temoin`, `portee` | witness, range |
| `Tranche`, `noyauT`, `J` | slice, transfer kernel, time reflection | `itere`, `couper` | powers of a kernel, slice of a field |
| `ChampZ`, `periodise` | fields on `ℤ^d`, a field of a torus read on `ℤ^d` | `loiZ`, `LimitePeriodique` | law of a torus read on `ℤ^d`, periodic limit |
| `decale`, `JZ`, `theta` | translation, time reflection, reflection in a plane | `tribu`, `Lit`, `polyZ` | σ-algebra of a region, reads only the region, its polynomials |
| `Pile`, `plier` | pile of slices, folding | `formeR`, `racine` | reflection form, square root of the density |
| `ecrantage_etats` | the bound in the infinite states | `theoreme_1_1` | Theorem 1.1 of the text |

## What was checked, and how to replay

Checked on 28 December 2026 on exactly the Lean files of this package (their SHA-256 are in `receipts/second_kernels.txt`):

| Checker | Result |
|---|---|
| `lake build` in a folder that contained only this package and Mathlib | success, no error, no `sorry` (a few linter warnings); `#print axioms` shows `propext`, `Classical.choice`, `Quot.sound` for the seven theorems of `CheckStatement.lean` and `CheckStates.lean` that it is asked about |
| lean4lean (commit `d51e8ada`), on the thirty-one modules | 1,664 declarations, no error |
| nanoda (commit `7aa17cf6`), on the export of twenty-four theorems with everything they use, Mathlib included | 55,467 declarations, no error; any axiom beyond the three is an error |
| three false statements given to these two kernels (the one that uses `sorry` to nanoda only) | refused, as they must be |

The third false statement is about this model: the bound of statement 1 for the periodic limits, with `t + 1` in the place of `t`, given with the proof of the true bound. Lean proves that it is false; both kernels refuse it.

The receipts are `receipts/build.txt` and `receipts/second_kernels.txt`. To replay the first one, with [elan](https://github.com/leanprover/elan) installed:

    lake exe cache get
    lake build

About six minutes on 23 cores of an Intel Xeon E5-2680 v3, shared with other programs, once Mathlib is there. The script `receipts/verify_kernels.sh` runs the two independent kernels (about nine minutes there); its first lines say how to install them.

## Related work

The expansion of spins in walks and loops is classical: K. Symanzik (1969); D. Brydges, J. Fröhlich and T. Spencer (1982); R. Fernández, J. Fröhlich and A. D. Sokal (1992). For reflection positivity and the transfer matrix in lattice gauge theory: M. Lüscher (1977); K. Osterwalder and E. Seiler (1978). The symmetry sector (odd under Euclidean time reflection) is the one that P. Arnold and L. G. Yaffe (1995) use to define the Debye screening length. L. Geiger (December 2026) treats the order of the centre for one short periodic direction. The text quotes these works and others with their references. No priority is claimed.

Earlier Lean files of the same depositor on lattice gauge theory: [10.5281/zenodo.25628341](https://doi.org/10.5281/zenodo.25628341) (dimension four) and [10.5281/zenodo.25628350](https://doi.org/10.5281/zenodo.25628350) (dimension three). They treat other statements: criteria on one box, whose hypotheses are not proved at weak coupling.

## Status

The author, Kévin Rémondière, proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The code, the statements and the proofs were found, written and checked by large language models of two companies. No mathematician has reviewed the files. They are not peer reviewed. Corrections are welcome.
