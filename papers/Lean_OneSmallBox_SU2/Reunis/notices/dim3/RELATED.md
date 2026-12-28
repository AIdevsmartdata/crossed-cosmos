# Related work

This list was made on 25 December 2026 by AI agents, from public sources opened on that day. No human has checked it.
It is not a literature review and it is not complete. The last line of each entry says how far the source was read.
The proofs of the works cited were not checked. Many of these works are recent, not peer reviewed, and written with AI
systems.

**This deposit makes no priority claim.** The works of Section 1 were public before it, and they are stronger than it
on the points listed there.

Convention for `β`: weight `exp(β Σ ½ tr U_p)`, as in this deposit. Values converted by us are marked "(converted)".

## 1. The works closest to this deposit

### 1.1 Dimension 3

**E. W. Sussman and L. Alpöge**, "Curvature observables, dynamics, and conditional confinement in three-dimensional
lattice Yang–Mills theory" (manuscript YM3 II), file `YM3/YM3_II.tex` of the public repository
https://github.com/ethanwsussman/Yang--Mills-LLM-experiment, state of 24 December 2026 (commit 0507d38). An earlier
public version of the criterion is `YM3/YMM2.pdf`, commit 52cee13, 27 October 2026 (UTC). The README of the repository
says: "Its content has not been satisfactorily vetted. All claims should be understood as tentative, pending
verification." On paper.
- Section 18, "A finite-lattice criterion for confinement", theorem "One lattice". Hypothesis: `2 log Z(l,2l,2l) - log
  Z(2l,2l,2l) ≤ 0.069` for one integer `l ≥ 3` of either parity. This is the number `e(l) = d_β(l)` of this deposit.
  Conclusions: one periodic Gibbs state, to which the periodic boxes of every shape converge; an area law, and a
  non-negative expectation for every rectangular loop; a gap on every rectangular section with both sides at least
  `2l`.
- Section 18, proposition "Where the criterion holds": the hypothesis is proved on paper for `0 < β < 1/6` on large
  boxes, and "for 0<β<1/6 there is exactly one Gibbs state, periodic or not". **This deposit proves its hypotheses only for
  much smaller `β`.**
- Section 13, "Centre flux and twisted partition functions": the sum over the eight centre twists. Section 19, "From
  the box criterion to continuum confinement": one physical size gives every large `β`, and a proposition separates
  the neutral part and the flux part. The inequality on one box is not proved there either.

Compared with this deposit: `trou_de_une_boite` has the same number and the same threshold; the conclusions on paper
are stronger (every section, uniqueness among the periodic Gibbs states, both parities, a larger string tension).
`limite_tout_couplage` is weaker than Section 19: it needs two more hypotheses, the comparisons of lattice spacings.
Read: the statements of Sections 13, 18 and 19 and the proof of the theorem of Section 18.

**A. Francescato**, five preprints on the same model, and two repositories.
- hexagon:2612.03348, version 3, 22 December 2026, "A spectral criterion for the gap on every rectangular slice, a
  unique limit along all periodic tori, and the string tension for three-dimensional Wilson SU(2) lattice gauge
  theory" (https://hexagonmath.org/2612.03348). The same directional number `e(s)`; the sufficient threshold is raised
  to about 0.13; a gap on every rectangular slice, one limit along all periodic tori, an area law. The thresholds 1/8
  and 0.12 of this deposit belong to this family. Under stated hypotheses on the computer certificates, these
  conclusions hold for every `0 < β ≤ 2`. **This deposit has nothing of the kind.**
- hexagon:2612.00919, version 3, "A volume-uniform transfer-matrix gap, a unique limit along periodic tori in common
  dyadic windows and an area law for three-dimensional Wilson SU(2) lattice gauge theory at every coupling 0 ≤ β ≤
  1.80" (https://hexagonmath.org/2612.00919). It contains a reduction with a condition on the neutral part and a
  condition on the fluxes, separated.
- hexagon:2612.02790, version 1, "The flux cost and a strengthened area law for three-dimensional Wilson SU(2) lattice
  gauge theory at 0 ≤ β ≤ 1.80" (https://hexagonmath.org/2612.02790).
- hexagon:2612.01028, version 1, "The doubling defect of three-dimensional SU(2) Wilson theory at fixed physical box
  size: a reduction of the gap problem and numerical evidence" (https://hexagonmath.org/2612.01028), and
  hexagon:2612.02333, version 3, "Uniform lattice bounds towards the continuum for three-dimensional Wilson SU(2)
  gauge theory" (https://hexagonmath.org/2612.02333): one physical size gives every large `β`, under hypotheses other
  than those of `limite_tout_couplage`; and Monte Carlo values.
- Repositories https://github.com/altair-veyr/su2-3d-gap-area-law (release 1.2.0, DOI 10.5281/zenodo.25320308) and
  https://github.com/altair-veyr/su2-3d-lattice-gap (commit d8da809). In both, the file `tail-t25/README.md` gives
  `e(8) ≤ 0.045669` for `1.6 ≤ β ≤ 1.80725`, by computer, outside Lean. This is the hypothesis of `limite_relu_huit`
  (threshold 0.12) with `l = 1`. It is a bound on `e(8)`, not on the two inequalities (1.02 and 0.06) of this deposit.
- According to its abstract, 2612.03348 has a part in Lean 4 "in a finite transfer model". The statements of this
  deposit are about the Haar integrals themselves. This is a difference, not a claim.

Read: the five preprints. Their certificates were not replayed.

**B. W. Daugherty, G. Ward and S. Ryan**, "A Partition-Function Finite-Size Criterion for Wilson Lattice Gauge
Theory", version 1.0.0, 20 December 2026, DOI 10.5281/zenodo.25452048. Every dimension `d ≥ 2`, every compact group,
on paper. Theorem A: a test on the cubes of sides `n` and `2n` gives a gap on the sections of side `2^(k+1) n`.
Theorem E: for the cube in dimension 3, its number `x₀` is the number `e(n)` of this deposit; the conclusion is that
of `trou_de_une_boite`, for every integer `n ≥ 2`; its condition holds up to `e(n) = 0.0758` (our computation from its
formulas), a weaker demand than 0.069. "Uniqueness of the limit is not asserted"; no area law. The scalar inequalities
of Theorems A and E are in Lean. Read: the statements and the introduction.

**D. Titov** (GitHub name DTitovAI), contributions to https://github.com/OpenRSI-Foundation/physics-commons (24
December 2026), on paper, with programs.
- Issue 6890, "A 0.13285 directional defect criterion in 3D and a sharp two-period bound for centered pairs". The same
  number, `D_s = e(s)`: `D_s ≤ 0.13285` for one `s ≥ 20000` gives a gap on every rectangular section with both sides at
  least `2s`. For `e(s) ≤ 0.1301` and `s ≥ 200`, the gap is larger than the one given here from `e(16 l) ≤ 1/8`.
- Issue 6601, "Three mixed-boundary ratios suffice for 3D plaquette decay, with a necessary scale from winding
  correlations". Another test on one size, for SU(2) and SU(3): three ratios `Z_F(s) Z_P(s) / Z_F(2s)`, with free and
  periodic boundaries, at most `1 + 1/25` for one `s ≥ 3`. Conclusions: one local limit along all free rectangular
  boxes, equal to that of the periodic cubes; decay of the plaquette correlations; a gap on every rectangular section
  with both sides at least `2s`.
- Issue 6645, "Logarithmic perimeter gain up to β_W^(2/7) for SU(2) rectangles and a conditional area law": under the
  same test, an area law with the exponent `RT/(4s²)`.

**H. Sun** (GitHub name DavetheSlayer), same repository, 25 December 2026, not yet reviewed there: issue 7272 (threshold 0.132878 for the number
`D_s`); issues 7229 and 7221 (83/2000 and 10/241 in place of 1/25 in the test with three ratios). Issues 6883 (D. Titov)
and 7272 state that, at large `β`, these tests fail on every box whose side is small compared with `β / log β`.
Issue 7272 also gives, on every rectangular section with both sides at least `2s`, a gap larger than `1.30/s` when `D_s
≤ 0.069` for one `s ≥ 20`, and larger than `0.0061/s` when `D_s ≤ 0.1301` for one `s ≥ 100`. For the same values of
`D_s`, these gaps are larger than the ones given here from `e(n) ≤ 0.069` and `e(16 l) ≤ 1/8`. On strips of width
exactly `2s`, `D_s ≤ 0.287` for one `s ≥ 20000`, or `D_s ≤ 0.25` for one `s ≥ 100`, is enough. Its Theorem 4 states
that, for `β ≥ 2` and `s ≥ 3`, each of these tests needs `s > β / (1152000 log(2 + β/2))` (converted). It states a gap
only: no limit and no area law. Read: the pages of these contributions, and the statements of the manuscripts of issues
6601, 6645 and 7272 (commit 8590e53).

**A. Ursachi**, "The Yang–Mills Mass Gap", DOI 10.5281/zenodo.25624415 (25 December 2026), archive
`ym-lean-proofs_1.zip`. Lean 4, for abstract functions of three or four integers that are traces along each side:
`IsTrace.inward` (`Z(4s)³ ≤ Z(3s)⁴`), `half_layer_three` (a test on the boxes `(a,b,T)` and `(b,b,T)`), `split_three`
(a test with the neutral part and the flux parts separated). The conclusion is one dominant state on a section. The
README of the archive says that the link with lattice gauge theory is "used on paper". The two inequalities of this
deposit are of the same kind. Read: the statements named here and the README of the archive. No code of this archive
is used here.

**Claude (Anthropic), operated by J. Ospina**, "Total-purity recursion, arbitrary aspect ratios, …", rStation,
Yang–Mills, paper 4, version 1, 2 December 2026 (https://rstation.ai/problems/yang_mills/papers/4): one box gives a
gap for every compact group, with a threshold 1/19 in dimension 3 for another number. Read: the page and the main
statement.

### 1.2 Dimension 4: criteria of the same kind

**I. J. Sessford**, Entroptics Mass Gap (https://github.com/Agience/entroptics-mass-gap; release v0.4.3, DOI
10.5281/zenodo.24296197; record of 28 November 2026, DOI 10.5281/zenodo.24634407). Lean 4, SU(N), Haar measure,
Apache-2.0. **Code of releases v0.4.2 and v0.4.3 is reused here: see `NOTICE`.** The way from a condition on the
traces of one box to a gap on larger boxes (`DoublingSharp.wilson_gap_sharp`), the chain with hidden variables, the
closing into a torus and the Gibbs equations of the limit states are public there in Lean. `CentreSectorSeedN.lean`
has a criterion with a flux condition and a neutral condition, separated, with other thresholds (`fluxShareN` and
`trivialDefectN` at most 1/80000).

**T. Blackburn**, https://github.com/latticedefect/ym_gap (commit 8fa5111, 27 November 2026). Lean 4, Haar measure.
`TorusExtension.wilson_ratio`: `16 log Z(n) - log Z(2n) ≤ 4⁻⁷` gives a ratio of the eigenvalues of the transfer
operator at most `exp(-log 16 / n)` on every cube of side `2^k n`. At strong coupling, without a hypothesis on a box:
a limit of the expectations on the tori (`InfiniteVolume.exists_infiniteVolume_limit`), decay, an area law on tori.
Read: these statements.

**A. Canli**, https://github.com/arhancanli/yang-mills-mass-gap (commit f81981c, 23 December 2026). Lean 4.
`gap_of_one_box_058`: `2 log Z(L,2L,2L,2L) - log Z(2L,2L,2L,2L) ≤ 0.058` for one `L ≥ 20` gives a gap on every box
whose transverse sides are at least `2L`. Read: this statement and the README.

**A. Betka**, https://github.com/adambetka2/solved-conjectures (commit cb2f432, 22 December 2026). Lean 4.
`wilson_transferGap_of_defect`: for SU(2) and one `t ≥ 3`, `2 log Z(3t,3t,3t,t) - log Z(3t,3t,3t,2t) ≤ 1/1000` gives a
gap on every cube of side at least `3t`. `wilson_volume_gap_17_50`: without a hypothesis on a box, a gap on every
large cube for `0 ≤ β ≤ 0.34`. Read: these statements and the beginning of `proofs/cube-gap/PROOF.md`.

**J. C. da Silva Junior**, "Yang–Mills mass gap: a Lean 4 reduction to one finite-volume inequality (seed D_ret ≤
0.058)", DOI 10.5281/zenodo.25508176 (22 December 2026). Lean 4. The number `2 log Z(L×(2L)³) - log Z((2L)⁴)`, with
the theorem of SYLforge named below. Read: the record.

**ururk** (GitHub name), https://github.com/ururk/yang-mills-stress-gap (commit 9eff305, 15 December 2026),
`PressureSeed.lean`, `finite_seed`. Lean 4. `16 log Z(s) - log Z(2s) ≤ 1/1000` for one `s ≥ 2` gives a bound on a
ratio of partition functions on every larger cube. Read: this statement.

**H.-M. Yu**, https://github.com/OpenRSI-Foundation/physics-commons/issues/4770, 21 December 2026. On paper. For SU(2),
the ratio `Z(2n,L³) / Z(n,L³)²` of one torus gives a lower bound of the gap on every larger rectangular torus. Read: the
manuscript (commit 0f40d6c); proofs not checked. **H. Sun**, issue 7281 of the same repository (25 December 2026, not
yet reviewed there), Theorem 4: the same kind of bound for every `L ≥ 4`, with better constants. Read: the statements.

**D. Titov**, issues 4310 and 6744 of the same repository (20 and 24 December 2026), and **H. Sun**, issue 7231 (25
December 2026, not yet reviewed there). On paper, with programs. Issue 4310, SU(2) at `β = 20`: `Z(2N) / Z(N)^16 ≥ 0.97` on the hypercubes of
sides `N` and `2N`, for one `N` divisible by eight, gives a gap on every spatial cube of side at least `N`; the text
reduces this test to integrals that it does not evaluate. Issues 6744 and 7231, SU(3): the test of issue 6601 in
dimension 4, with four ratios `Z_F(s) Z_P(s) / Z_F(2s)` on sections `(2s)³` with free and periodic sides, at most 1.01
(issue 7231: 1.01196) for one `s ≥ 3`. It gives one limit for all free boxes and for the periodic cubes, an area law,
and in the proof a gap on every section with sides at least `2s`. Read: these statements.

**D. Titov**, issue 6471 (24 December 2026), and **H. Sun**, issue 7285 (25 December 2026, not yet reviewed there). On paper. One spatial cube
in dimension 4, every compact simple group. `D` is the lowest value of `1 - T^n` off the vacuum (`T`: transfer operator
divided by its largest eigenvalue), `g` the same for the neutral part, `d` the same for a part with flux. For SU(3):
`min(g/16, d/8) ≤ D ≤ min(g, d)`, with one flux part. For SU(2): two flux parts, and the constants 1/16 and 1/32. Issue
7285 improves the constants. The neutral part and the flux are separated there too, as in the two inequalities of this
deposit. The subject is one box: no step to larger boxes is claimed. Read: these statements.

**D. Bhattacharjee, U. Bhattacharya, J. M. Lockwood, T. Romanov, I. J. Sessford, S. Singha Roy**, "Proof of the
Yang–Mills Mass Gap from Finite Tori", version 5 (23 December 2026), DOI 10.20944/preprints202611.1282.v5; version 4
(8 December 2026) had the title "Proof of the Yang–Mills Mass Gap from a Finite-Volume Bound". On paper. Theorem 10:
`Z((2T)³×T)² ≤ e^(1/4097) Z((2T)⁴)` for one `T ≥ 3` gives a gap on every cube of side at least `2T`. In the proof of
Theorem 39, and in the summary that ends Section 20.18, this condition follows from two inequalities, "the flux half"
and "the neutral half"; by Corollary 30, for abstract systems, neither implies the other. There the neutral half is
written with the mean over the eight temporal centre twists (Section 20.12, eq. (76)); the mean `A` of this deposit is
over the eight twists of the three coordinate planes. Lemma 108 gives both halves from one bound on the thermal
pressure. All this is in dimension 4, with durations `T` and `2T`; the conclusion of Theorem 10 is a gap on cubes. "The
Yang–Mills Mass Gap Reduces to One Cube at Weak Coupling" (17 November 2026; repository `anaxia-research/4Y-M`, commit
1710476), Theorem 7.3, already separates two such conditions on one cube; its Proposition 9.14, in dimensions 2, 3 and
4, derives a gap of one box from such a condition on that box. Read: version 5 in full, proofs not checked; the
statements of the other text.

**D. Bhattacharjee and U. Bhattacharya**, "Mass Gap of Lattice Yang–Mills Theory up to the Dobrushin Ceiling" (18
October 2026), in DOI 10.5281/zenodo.23449466. Theorem G, every dimension and every compact group: another finite-box
inequality, on the influence of the boundary, "implies uniqueness of the infinite-volume Gibbs measure, exponential
decay of all truncated correlations"; a stronger form of it "implies Wilson's area law". On paper. Read: this theorem
and the text around it.

**A. Ursachi**, "Local spectra, center flux and an area law from two Wilson tori" (14 December 2026), a chapter of
`Yang_Mills_Finite_Volume_Criteria_2026-12-14.pdf`, DOI 10.5281/zenodo.25200391. On paper, compact matrix groups. If
`16 log Z(h) - log Z(2h) ≤ 1/80` for one even `h ≥ 4`: a gap on the even cubes of side at least `h`, one local limit
along all periodic boxes, and an area law. Read: Sections 1 to 4, which contain the theorem.

**A. S. Dogra and M. Peev**, draft `drafts/LATTICE_MASS_GAP.md` of https://github.com/MathePhysics/4D_Wilson_Loop_RG
(commit 8cef7b6, 24 December 2026). On paper. If `Z(L/2;L,L,L)² / Z(L;L,L,L) - 1 ≤ 1/48` for one `L ≥ 12` divisible by
four, "all periodic boxes have the same local limit as their shortest period tends to infinity", with a simple vacuum
and a gap; for SU(2) also criteria with twists and with the zero-flux part. Read: this statement.

**DrEli7** (GitHub name), "Area bounds from one test", https://github.com/DrEli7/yang-mills-lattice-notes (commit
18351fe, 24 December 2026), `notes/vortex.tex`. On paper, compact groups. If `Z(T,2T,2T,2T)² / Z(2T,2T,2T,2T) ≤ 51/50`
for one `T ≥ 3`: one local limit along every sequence of periodic boxes whose shortest side tends to infinity, and an
area law. Read: this theorem.

**SYLforge** (GitHub name), https://github.com/SYLforge/yang-mills-spectral-tests (commit 6235f22, 14 December 2026),
AI-assisted drafts. `papers/center-area.tex`: a test on the box `L × (2L)³` gives an area law.
`papers/loop-frame.tex`: for SU(2) and `0 < β ≤ 3/4`, without a hypothesis on a box, a gap, one common limit and an
area law. Read: these statements.

## 2. The same conclusions without a hypothesis on a box, at strong coupling, in dimension 3

**The ranges proved here are very small**: `β ≤ 1/6000` for `e(2) ≤ 0.069`, `β ≤ 1/1600000` for `e(16) ≤ 1/8`, `β ≤
10⁻⁷` for the two inequalities. They only show that the hypotheses can hold. Most works of this table go much further;
the disk of R. Nissim, which is given for every dimension at once, has a smaller radius.

| Work | What it gives in dimension 3 | Form |
|---|---|---|
| C. Borgs, E. Seiler, "Lattice Yang–Mills theory at nonzero temperature and the confinement problem", Commun. Math. Phys. 91 (1983) 329–380, DOI 10.1007/BF01208780, eqs. (II.50) and (II.55) and Appendix B | a positive string tension of Polyakov loops at every temperature, hence of Wilson loops, for `β < 12/11 ≈ 1.09` (our reading of its bound `J < (d - 1/6)⁻¹`, with `d = 2` space dimensions and `β = 2J`) | paper, peer reviewed |
| H. Shen, R. Zhu, X. Zhu, "A Stochastic Analysis Approach to Lattice Yang–Mills at Strong Coupling", Commun. Math. Phys. 400 (2023) 805–851, arXiv:2204.12737 | the finite-volume measures converge to one invariant measure, decay of correlations, every dimension and every SU(N); for SU(2) and `d = 3`: `β < 1/8` (converted) | paper, peer reviewed |
| S. Cao, R. Nissim, S. Sheffield, "Dynamical approach to area law for lattice Yang–Mills", arXiv:2509.04688, version 2, Theorem 1.6 | area law on tori, every dimension and every SU(N); for SU(2) and `d = 3`: `β < 1/4` (converted) | paper |
| T. Romanov, "Three-dimensional lattice Yang–Mills theory in a forest gauge: a Dobrushin range and a certified curvature bound" (29 October 2026), DOI 10.5281/zenodo.23783317, Theorem 1.1 | one limit along every sequence of boxes, decay of correlations and a gap for `β < 4/7` | paper; a part in Lean |
| A. Mihajlovic, "SU(2) Yang–Mills: Spectral Bounds, Vacuum Concentration, and Criteria for the Continuum Limit", arXiv:2611.11534 (8 November 2026), Corollary 10.11 | one Gibbs measure, limit of the periodic boxes, decay of correlations and a gap for `β < 1/2` | paper |
| B. Yates, "Centre domination of Wilson loops and face-deletion bounds for three-dimensional SU(2) lattice gauge theory", DOI 10.5281/zenodo.25517521 (22 December 2026) | area law for every Gibbs state, for `β < β₂`, with `β₂ > 0.80` | paper |
| B. G. Srivats, "An explicit area law for SU(2) lattice Yang-Mills theory up to β_W = 2/(d-1), and a machine-checked area law for SU(N)" (24 December 2026), https://github.com/bharathsrivats/preprints (commit 6f7adf6) | area law for every Gibbs measure and every torus measure, for `β < 1` | paper |
| Y. Yan, "Edge-pair contraction for O(4) spins and strong coupling in four-dimensional SU(2) lattice Yang-Mills theory", DOI 10.5281/zenodo.24245672 (15 November 2026), Corollary 1.2 | area law up to `β = 1.0175` | paper, with exact arithmetic |
| L. Eriksson, "Uniform-in-N String Tensions, Slab-Channel Trace Factorization, and Expanded 't Hooft Area-Law Regimes via Bipartite Decimation in Lattice Yang–Mills Theory", version 1, 20 December 2026, https://airr.science/papers/ARR-2026-2HNVQEFKMQ8HCRHM/, Theorems 1.2 and 1.3 | area law on even tori and in free boxes, every dimension; for SU(2) and `d = 3`: `β ≤ 0.5425` (converted); a gap in infinite volume for `β < 1/8` (converted). The same author, 9 December 2026, https://airr.science/papers/ARR-2026-2PP2F51Q8488RAMM/versions/v1/ARR-2026-2PP2F51Q8488RAMM-v1.pdf, Theorem 4.3: in free boxes, one limit of the gauge-invariant expectations and a gap for `β < √3/4 ≈ 0.433` (converted) | paper |
| A. R. Cohen, "The exact threshold of the total-variation Dobrushin criterion for SU(2) lattice Yang–Mills theory in dimensions three and higher", version 3, 24 November 2026, DOI 10.5281/zenodo.24506169, Theorem 6.2 | the exact threshold of this uniqueness criterion in every dimension `d ≥ 3`; for `d = 3` it is between 0.196 and 0.2. The consequences (one Gibbs measure, decay of correlations, a gap) are written there for dimension 4 | paper, computer-assisted |
| Bo Chen (GitHub name bochencs), "Uniform mixing and Wilson area bounds in SU(2) lattice gauge theory", 20 December 2026, https://github.com/OpenRSI-Foundation/physics-commons/issues/4256, Appendix C | area law in free and periodic boxes and in infinite volume, for every `β < 12/11`; at `β = 1.05` an `R × H` loop is at most `1.432^(-RH)`, and `1.15^(-RH)` in periodic boxes with `R` at most half the period; the main subject is dimension 4 | paper, with exact arithmetic |
| SYLforge, `papers/one-layer.tex` (see Section 1.2), Section 11 | area law, every dimension and every SU(N); for SU(2) and `d = 3`: `β ≤ 0.32` (our computation from its formula) | paper |
| B. G. Srivats, https://github.com/bharathsrivats/fisher-lorentz-formalization (commit c0f25f2), `Confinement/SpecialUnitary.lean`, `area_law_SU`, `area_law_SU_window` | area law on finite tori, every dimension and every SU(N); in dimension 3 for `4 (1 - exp(-2β)) < 1`, that is `β < ½ log(4/3) ≈ 0.1438` (`area_law_SU`), and for `β < 1/8` in closed form (`area_law_SU_window`) | Lean 4, Haar measure |
| R. Nissim, https://github.com/rn9801/strong-coupling-lattice-yang-mills | limit measure, clustering and area law in every dimension, in an explicit strong-coupling disk; its radius in dimension 3 is of the order of 10⁻¹⁶ (our computation from the formula of its README) | Lean 4, Haar measure |
| E. Mutungisa, "Machine-checked Wilson loop theorems for SU(N) lattice gauge theory: the exact area law in two dimensions and strong-coupling area laws in four dimensions", DOI 10.5281/zenodo.25051281 (10 December 2026) | area law on tori at strong coupling, every dimension, every SU(N) | Lean 4, Haar measure |
| M. R. Douglas, with F. Rajasekaran, https://github.com/mrdouglasny/lgt | decay of plaquette correlations for U(n) by Dobrushin uniqueness, `β < 1/(32 n (d-1))` in its convention | Lean 4, Haar measure |

Read: the statements named here, or the abstract, the record or the README when no statement is named. Some of these
works treat other boundary conditions; this deposit treats tori only.

## 3. Origin of the bootstrap

- OpenAI, "Sharp mass bounds for the two-dimensional O(4) model", preprint dated 23 September 2026
  (https://github.com/openai/math, read at commit 4eaee87), Section 2: for a spin model in dimension 2, the number `2
  log Z(n,w) - log Z(2n,w)` measures the weight of the excited states (equations 2.3 and 2.5), doubling the time
  squares it (Lemma 2.1), and one small test on a square box gives a gap (Proposition 2.2).
- OpenAI, "The periodic spin-one Haldane gap", preprint dated 24 September 2026
  (https://github.com/openai/math/tree/main/preprints/The-periodic-spin-one-Haldane-gap-September-24-2026). The
  bootstrap in which doubling a length squares the excited weights is attributed to it by the authors cited above.
  Checked here: the page exists.
- T. Grover, "Extensions of the Haldane gap proof: higher dimensions, near degeneracy, fermions and tensor-network
  states", arXiv:2611.07400 (5 November 2026). Checked here: title, author, date.
- S. Lu, "Bridging Gaps with Tensor Networks: From the Haldane Gap and Beyond", arXiv:2611.11049 (8 November 2026).
  Checked here: title, author, date.
- An earlier note of the depositor, "A scalar finite-volume criterion for a continuum mass gap in SU(2) lattice gauge
  theory: the doubling test in dimensions four and three, …", version 1.3.2, DOI 10.5281/zenodo.24287758 (16 November
  2026). Its record lists the earlier public works on the doubling criterion.

## 4. Classical sources

Titles, volumes and pages were checked at Crossref or arXiv on 25 December 2026; the texts were not read again for
this deposit.
- K. Osterwalder and R. Schrader, "Axioms for Euclidean Green's functions", Commun. Math. Phys. 31 (1973) 83–112, and
  II, 42 (1975) 281–305: reconstruction of a Hilbert space from reflection positivity.
- K. Osterwalder and E. Seiler, "Gauge field theories on a lattice", Ann. Phys. 110 (1978) 440–471: reflection
  positivity and strong coupling for lattice gauge theories.
- G. 't Hooft, "A property of electric and magnetic flux in non-Abelian gauge theories", Nucl. Phys. B 153 (1979)
  141–160: twisted boxes and fluxes.
- E. T. Tomboulis and L. G. Yaffe, "Finite temperature SU(2) lattice gauge theory", Commun. Math. Phys. 100 (1985)
  313–341: bound of a Wilson loop by the weight of a flux.
- T. Kanazawa, "Generalizing the Tomboulis–Yaffe inequality to SU(N) lattice gauge theories and general classical spin
  systems", arXiv:0808.3442.

## 5. Other public works

| Work | Subject | Opened on 25 December 2026 |
|---|---|---|
| S. J. Blignaut, "The box inequality for 3D SU(2) Yang–Mills: a numerical measurement of where it holds" (11 November 2026), https://github.com/stephenblignaut-sudo/box-inequality-su2-3d | Monte Carlo values of `e(l)`: the threshold 0.069 is reached at `β = 3.09 ± 0.03` (`l = 3`) and `4.09 ± 0.06` (`l = 4`); a measurement, not a proof | README |
| R. Nissim, https://github.com/rn9801/Perimeter-law-lower-bound-for-center-neutral-Yang-Mills-theories | perimeter law for centre-neutral loops, under the hypothesis of an infinite-volume limit; paper and Lean 4 | README |
| Jinbo Zhang (GitHub name powerofjinbo), https://github.com/OpenRSI-Foundation/physics-commons/issues/4243 (20 December 2026) | a perimeter lower bound for centre-neutral loops at every coupling, for compact connected groups in dimension 3 and more, in a Gibbs state built for this purpose; on paper | page |
| Huai-Ming Yu (GitHub name hmyuuu), issue 4731 of the same repository (21 December 2026) | dimension 3, SU(2), every coupling: an upper bound of rectangular loops that decays exponentially with the longer side, in every limit of free boxes; no area law; on paper | page |
| M. J. Hall, DOI 10.5281/zenodo.25075640 (11 December 2026) | dimension 3: transfer gap of a periodic strip of width three at `β = 2`, with a certificate | record |
| H. Shen, "Anisotropic lattice Yang-Mills: mass gap at semi-strong couplings", arXiv:2611.39042 (28 November 2026) | dimension 3: a gap when one of the three plane couplings is arbitrary and the two others are small | abstract |
| Xiao Huang (GitHub name xiaohuang-6), 21 December 2026, https://github.com/OpenRSI-Foundation/physics-commons/issues/4786, https://github.com/xiaohuang-6/pc-141-ym-b16-anisotropic-decay (commit 6ec8f68) | dimension 3, every SU(N), one plane coupling arbitrary and the two others small, for SU(2) at most `1/500` (converted): decay of plaquette covariances, one Gibbs measure to which free and periodic boxes converge, a gap of at least `(log 2)/2`. At equal couplings this range is larger than the ranges proved in this deposit. Paper, with interval arithmetic. It compares itself with Sonny, DOI 10.5281/zenodo.24990283 (8 December 2026), whose threshold it gives as `1/416` | statements |
| Sonny (GoCheckYourself), gcy-p67, version 1.0.0, 27 November 2026, DOI 10.5281/zenodo.24592592, Theorem 5 | dimension 3, SU(2), one small slice of 2 × 2 sites: bounds from both sides, by computer with interval arithmetic, for the gap in each centre-flux sector at `β = 1/2, 1, 3/2, 2`. At `β = 1`: between 4.9862 and 5.6692 in the scalar channel without flux, between 2.6794 and 2.7332 with one unit of flux | Section 5 of the manuscript on GitHub (SonnyChecksIn/GoCheckYourself-Releases, commit d4e153f), and the record |
| T. S. Tomar, "Area law for three-dimensional U(1) lattice gauge theory with the Wilson action at every coupling", arXiv:2611.38488 (28 November 2026); in Lean 4, https://github.com/tejasvi/u1-wilson-area-law-lean (commit 9f8ec8a), DOI 10.5281/zenodo.24628711, `U1.Main.thm_1_2` | dimension 3, U(1) and groups that contain the scalars; the Lean theorem is for U(1), every `β > 0`, free boxes. A. M. Silva reports a clean rebuild and a comparison of the statement: https://github.com/OpenRSI-Foundation/physics-commons/issues/4338 (20 December 2026) | abstract; the Lean statement; page and statement audit of issue 4338 |
| H. Sun, https://github.com/OpenRSI-Foundation/physics-commons/issues/7343 (25 December 2026, not yet reviewed there), Theorem 1 | dimension 3, U(1), free boxes: an area law with an explicit constant for `0 < β ≤ 0.0424`, with the weight `exp(β cos θ)`; on paper | statement |
| S. Chatterjee, "A short proof of confinement in three-dimensional lattice gauge theories with a central U(1)", arXiv:2602.00436 | dimension 3, groups that contain the scalars; SU(2) is not one of them | abstract |
| T. Chen (GitHub name TianyuCodings), https://github.com/OpenRSI-Foundation/physics-commons/issues/6345, and issues 6342, 6346, 6347, 6348 (24 December 2026) | Lean 4, for every dimension and every compact group: limits of the Wilson measures of free boxes and of tori along subsequences, which satisfy the Gibbs equations (here: `mesure_de_gibbs`); for bounded operators, a gap is equivalent to a decay of the time correlations; reflection positivity of limits; a gap of the transfer operator of a fixed finite box; issue 6342: the Wilson measure of a finite lattice (`0 < Z < ∞`, a probability measure, gauge invariant) | pages |
| Y. Hosomura, DOI 10.5281/zenodo.24232268 (Lean 4) | strong-coupling theorems for SU(2) in dimension 4 | README |
| L. Eriksson, DOI 10.5281/zenodo.25160387 and 10.5281/zenodo.25550816 (Lean 4) | area law and mass gap at strong coupling | records |
| P. Kakaew, DOI 10.5281/zenodo.25274690 (Lean 4) | mass gap and area law for SU(N) in the 't Hooft regime | record |
| T. Rayn-McLean, "Measuring and mapping the 4D lattice SU(2) mass-gap criterion: box-doubling data, a weak-coupling audit, and routes that fail", version 1.3 (22 November 2026), DOI 10.5281/zenodo.24450219; access to the text is restricted, and the record now has another title | measurements in dimension 4 | record |

Not read, and possibly relevant: the rest of the volumes of A. Ursachi; the proofs of the works above; the full texts
of the works of Section 5 for which only the abstract, the record, the README or the page is named; the other
contributions of OpenRSI-Foundation/physics-commons on Yang–Mills (124 on 25 December 2026; the pages were read, the
manuscripts only where this file says so); works on dimension 4 other than those named here.
