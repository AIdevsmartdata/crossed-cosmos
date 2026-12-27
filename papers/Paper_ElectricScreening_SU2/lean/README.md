# Electric screening in the SU(2) Wilson model with one periodic time step: a Lean 4 proof of the finite-volume results

Version 1.0.0, 27 December 2026. Deposited by Kévin Rémondière (independent researcher, ORCID 0009-0008-2443-7166). Licence: Apache-2.0.

**In one paragraph.** These files check with Lean 4 two statements of the text *Electric screening in the SU(2) Wilson model with one periodic time step* (doi [10.5281/zenodo.25694870](https://doi.org/10.5281/zenodo.25694870)): Proposition 2.1, with its prefactor and its constant, and the last assertion of Theorem 1.1, on the transfer operator. The model is SU(2) lattice gauge theory with the Wilson action on a periodic spatial lattice of dimension `d ≥ 2` with ONE periodic time step. Observables that are odd under time reflection lose their correlation exponentially with the distance, uniformly in the volume, for every inverse coupling `β ≥ 1`; and in this odd sector the transfer operator has a gap that does not depend on the section. There is no `sorry`, and no axiom beyond the three usual ones of Mathlib. **This is not a complete mass gap and not the Clay problem**: one time step, fixed lattice spacing, odd observables only. The code was written by large language models. No mathematician has reviewed it.

## Start here

| File | Content |
|---|---|
| `Statement.lean` | The two statements alone, in English, with 2 × 2 complex matrices and `import Mathlib` only. All the definitions that they need, and no proof of them. |
| `CheckStatement.lean` | Proves both statements of `Statement.lean` from the folder `Ecran`; and shows that the left side of the first one is not zero and that any two distinct sites meet its hypotheses. |
| `PROOF.md` | The proofs on paper that the Lean files follow, in English, with the numbers of the lemmas quoted in the comments. The proof of the first statement is not the one of the text. |
| `Ecran/` | Seventeen chained modules, 9,618 lines with their comments: the proofs, written with unit quaternions. |
| `NOTICE`, `LICENSE` | Origin of the few reused proofs; the licence. |
| `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` | Lean 4.34.0 and Mathlib v4.34.0 (revision `5ed2965256430c3649e86755f9576b54eca72435`). |
| `receipts/` | Output of the checkers on these files, and the script that runs them. |
| `SHA256SUMS` | Checksums: `sha256sum -c SHA256SUMS`. |

## The statements

**1. Correlations in finite volume** (`ElectricScreening.Screening`, proved by `CheckStatement.screening`).

Spatial torus with sides `N i ≥ 4`, `d ≥ 2`; `U` is a matrix of SU(2) on each spatial link, `V` a matrix of SU(2) on each site (the time link, which comes back to the same site); product of the Haar measures; density proportional to `exp(β Σ_p ½ tr U_p)` over all plaquettes, `β ≥ 1`. The coordinate 0 of `V_x` is half its trace; the coordinates 1, 2, 3 change sign under `V_x ↦ V_x⁻¹`.

Let `A` and `B` be two disjoint sets of sites at graph distance at least `D`, and `M` a product of `q` coordinates of the `V_x`, `x ∈ A ∪ B`, with an odd number of coordinates of index 1, 2, 3 in `A` and an odd number in `B`. Then

    E | E[ M | U ] |  ≤  2 (1 + q) e^{q/2} exp( - c_d D / β ),

with `c_d = ρ/(1+3ρ) · 3/((d+1) 2^28) / 78`, `ρ = (2(8d+8+9/4))^{-8}`: `c_2 ≈ 8.28·10⁻²⁵`, `c_3 ≈ 7.39·10⁻²⁶`.

**2. The transfer operator in the odd sector** (`ElectricScreening.OddSectorGap`, proved by `CheckStatement.oddSectorGap`). Cut the torus across one of its axes; let `T` be the transfer operator from one slice to the next, on the real `L²` of a slice (kernel (4.1) of the text, written out in `Statement.lean`). For `β ≥ 1` and every section with sides at least 4, `T` has a continuous, strictly positive ground state, even under time reflection, whose eigenvalue `λ₀` is the norm of `T`; and on the functions that are odd under time reflection

    ‖T f‖  ≤  λ₀ e^{-c_d/β} ‖f‖ .

The section does not enter the constant. `Ecran.lecture_Z` and `Ecran.lecture_tore` prove that this kernel is the right one: the partition function and the means of the torus are traces of its powers.

The files prove more than these statements. `Ecran.deux_points`: for two sites, `2 exp(-κ_d D/β)` bounds the mean of a function of `U` which dominates every conditional two-point function of the vector parts, with the larger constant `κ_d = 2/(945 (4d+7)(88d+9)^8)`. `Ecran.monomes`: `(q²/2) exp(-κ_d D/β)` for the products above when `D ≥ 1`. `Ecran.trou_impair`: the second statement with `κ_d` in the place of `c_d`.

## What is NOT proved here

1. **Nothing on even observables.** Half the trace of `V_x` is even under time reflection. Its correlations are not treated. No complete mass gap follows, not even for one time step.
2. **Finite volume only.** The rest of the text is not in these files: the estimate of Theorem 1.1 for the periodic limits, the two ordered states, and the last sections.
3. **The proof of Proposition 2.1 in the text is not checked.** Lean checks the same statement by another proof (`PROOF.md`). The write-up of sections 2 and 3 of the text remains unchecked by a machine.
4. **The bound is qualitative.** For two sites and `d = 2` it says nothing before `D ≈ 3.4·10²⁴ β` (`Ecran.Fidelite.portee`: nothing up to `10²⁴ β`, less than 1/100 from `10²⁵ β`).
5. **One time step, fixed lattice spacing.** No longer time period, no continuum limit, no zero temperature limit.
6. The Lean kernel checks that the proofs prove the statement as written. It does not check that the statement is the right one. `Statement.lean` is there so that a reader can judge that, and `Ecran/Fidelity.lean` proves links between the definitions and usual objects.

## Do the definitions mean what they say?

`Ecran/Fidelity.lean` proves, among others:
- `versMatrices`, `haar_matrices`: unit quaternions and matrices of SU(2) are isomorphic, the real part is half the trace, and the image of the measure used is the invariant probability;
- `une_fois`: when the sides are at least 3, each link and each spatial plaquette is counted once;
- `distance_graphe`: the distance used is the distance of the nearest neighbour graph;
- `invariance_de_jauge`: both parts of the action are gauge invariant (a link taken in the wrong direction would break this);
- `loi_proba`, `margeU_marginale`, `moyV_esperance`: the measure has mass one, and the quotient of integrals is the conditional expectation of Mathlib;
- `sans_convention`: no denominator vanishes and every integrated function is integrable, so nothing is zero by convention;
- `proposition_2_1_relue`: the proposition with the conditional expectation and the graph distance of Mathlib;
- `temoin_partout`, `deux_sites`: the left side is positive for every pair of sites, and two distinct sites meet all the hypotheses.

The absolute value is inside the mean over `U`. Outside, the left side would vanish for two distinct sites by gauge invariance (an argument by hand, not in the files).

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

## What was checked, and how to replay

Checked on 27 December 2026 on exactly the Lean files of this package (their SHA-256 are in `receipts/second_kernels.txt`):

| Checker | Result |
|---|---|
| `lake build` in a folder that contained only this package and Mathlib | success, no error, no `sorry` (a few linter warnings); `#print axioms` shows `propext`, `Classical.choice`, `Quot.sound` for the four theorems of `CheckStatement.lean` |
| lean4lean (commit `d51e8ada`), on the nineteen modules | 1,275 declarations, no error |
| nanoda (commit `7aa17cf6`), on the export of eleven theorems with everything they use, Mathlib included | 53,284 declarations, no error; any axiom beyond the three is an error |
| two false statements given to the same checkers | refused, as they must be |

The receipts are `receipts/build.txt` and `receipts/second_kernels.txt`. To replay the first one, with [elan](https://github.com/leanprover/elan) installed:

    lake exe cache get
    lake build

About three minutes on 23 cores of an Intel Xeon E5-2680 v3 once Mathlib is there. The script `receipts/verify_kernels.sh` runs the two independent kernels (about four minutes); its first lines say how to install them.

## Related work

The expansion of spins in walks and loops is classical: K. Symanzik (1969); D. Brydges, J. Fröhlich and T. Spencer (1982); R. Fernández, J. Fröhlich and A. D. Sokal (1992). The symmetry sector (odd under Euclidean time reflection) is the one that P. Arnold and L. G. Yaffe (1995) use to define the Debye screening length. L. Geiger (December 2026) treats the order of the centre for one short periodic direction. The text quotes these works and others with their references. No priority is claimed.

Earlier Lean files of the same depositor on lattice gauge theory: [10.5281/zenodo.25628341](https://doi.org/10.5281/zenodo.25628341) (dimension four) and [10.5281/zenodo.25628350](https://doi.org/10.5281/zenodo.25628350) (dimension three). They treat other statements: criteria on one box, whose hypotheses are not proved at weak coupling.

## Status

The statements and the proofs were found, written and checked by large language models of two companies, under the direction of the depositor. A further language model, which had written none of it, compared the definitions of the first statement with the text. No mathematician has reviewed the files and they are not peer reviewed. Corrections are welcome.
