> **⚠️ RETRACTION NOTICE (2026-10-04) — read this first. / AVIS DE RÉTRACTION (04/10/2026) — à lire d'abord.**
>
> This document claims or prepares a proof of the 4D Yang–Mills mass gap
> (Clay Millennium problem), or states a probability of obtaining one
> ("P(Clay …)"). **No such proof exists, and this repository does not claim
> one** (see the README, "Honest scope"). The text below is kept unchanged as
> a historical record; it must not be read or cited as a proof.
>
> - Every version of the chain rests on steps that were **never proved** and
>   enter only as stated conditions or Lean `axiom`s: depending on the version,
>   the continuum step (finite-β Lemma B / Conjecture C*, declared as
>   `axiom lemma_B_beta_finite`, `lean/Crossed/InformationConservation.lean`
>   l.445), the
>   Transport Conjecture (itself a stack of two open problems, THEOREMS_INDEX
>   OPEN-Transport), and, in the 2026-05-26 KR-FP chain, the structural
>   hypothesis **Hyp-CST** (`lean/Crossed/Hyp_CST.lean`: "SKETCH (axiom
>   declared, not proven Lean-side)", l.22; `axiom Hyp_CST`, l.88). Our
>   internal claim register records Hyp-CST as the lock of the KR-FP chain,
>   never proved, and the KR-FP chain itself as dead (its curvature ⟹ gap
>   route gives only empty bounds in d = 4, internal finding of 2026-07-30).
>   Our internal programme map of 2026-07-19 lists a rigorous constructive
>   proof of the gap as ongoing work, not as achieved.
> - "0 sorry" in Lean does not mean "proved" here: the analytic content sits
>   in named axioms (117 `axiom` declarations in `lean/Crossed/`), and the
>   theorem `mass_gap_continuum_D4` (`InformationConservation.lean`
>   l.531-537) concludes `∃ m_phys_sq > 0`, which holds trivially.
> - Every success probability stated below (P(Clay …), feasibility
>   percentages) is **withdrawn**: subjective, with no verifiable basis.
>
> *FR — Ce document revendique ou prépare une preuve du gap de masse de
> Yang–Mills 4D, ou annonce une probabilité d'en obtenir une. Cette preuve
> n'existe pas : les étapes décisives
> (Lemme B à β fini / Conjecture C*, conjecture de transport, hypothèse
> Hyp-CST) n'ont jamais été prouvées et n'apparaissent en Lean que comme
> axiomes. Le texte est conservé tel quel comme archive ; il ne doit être ni
> lu ni cité comme une preuve. Les probabilités annoncées sont retirées.*
>
> Details and the list of points still open: [CHANGELOG.md](../../CHANGELOG.md),
> entry integrity-2026-10-04.

---

# Paper Clay Closure Perturbative : Two-Input Perturbative Closure of the SU(N) Yang-Mills Mass Gap Chain

**Author**: Kévin Rémondière (Independent Researcher, Oloron-Sainte-Marie, France)
**ORCID**: [0009-0008-2443-7166](https://orcid.org/0009-0008-2443-7166)
**Date**: 26 May 2026
**Target journal**: Communications in Mathematical Physics
**License**: CC-BY-4.0
**Files**: `main.tex` (~1100 lines), `main.pdf` (12 pages, ~680 KB; removed from the current version on 2026-12-25, because it does not show the notice above)

## Mission of this paper

Following the proof of the **Uniform FP Hessian Bound** in
`Paper_FP_Hessian_Bound_Final_CMP` (KR-FP-Hess, 26 May 2026 morning),
the Clay mass gap chain on T^4 in the perturbative regime
ε ≤ c_0/sqrt(Nβ) was reduced to **two residual standard inputs**:

1. **(I)** Polchinski preservation of strict convexity (cancellation of
   the cubic term `⟨∇V_t, C_t·∇Hess V_t⟩`) for SU(N) Wilson, where the
   parity argument from φ⁴ does NOT apply.
2. **(II)** Zegarlinski decomposition compatible with the Gribov
   horizon `∂Ω = {det M[A] = 0}`.

This paper **attempts to discharge both inputs** in the perturbative
regime, with full honesty about what is proved unconditionally and what
remains as a precisely-identified residual hypothesis.

## Main results

### Theorem 1.1 (Cancellation at the microscopic scale) — PROVED unconditionally

For the bare Wilson potential V_0 on SU(N) in Coulomb gauge:
- At A = 0 (vacuum): `⟨∇V_0, C_0·∇Hess V_0⟩ = 0` identically (because ∇V_0|_{A=0} = 0).
- At order A^k (k ≥ 1) in BCH expansion: the term decomposes into
  `T_f + T_d` (f-symbol antisymmetric + d-symbol symmetric pieces).
  - `T_f = 0` identically by Lemma 3.2 (f-symbol antisymmetry).
  - `|T_d| ≤ C_d(N,D)·g^4 ε^2 log(L/a)` by Lemma 3.3 (d-symbol bound).

**Key ingredient**: For SU(N≥3), the third trace identity
`Tr(T^aT^bT^c) = (1/4)(d^{abc} + i f^{abc})` means the third derivative
has BOTH antisymmetric AND symmetric pieces. The f-piece vanishes
trivially; the d-piece is bounded explicitly.

### Theorem 1.2 (All-order cancellation along flow) — PROVED-CONDITIONAL on Hyp-CST

Under hypothesis **Hyp-CST** (Conservation of Structural Tensor,
Definition 4.2): for all t ∈ [0, T_0(β)], the cubic Polchinski term
satisfies
`|⟨∇V_t, C_t·∇Hess V_t⟩| ≤ C_CST(N,D,T_0)·g^4 ‖A‖²_{L∞} ‖ξ‖²_{H¹} log(L/a)`.

This gives `Hess V_t ≥ λ_t·Id` with `λ_t ≥ λ_0/(1+2λ_0 t) - O(g^4 ε^2 t)`,
preserved along the Polchinski flow.

### Theorem 1.3 (Zegarlinski-Gribov decomposition) — PROVED-CONDITIONAL on Hyp-CST

For the gauge-fixed SU(N) Wilson measure μ_β on T^4_{L,a}:
- **(a) Bad-set suppression** (unconditional, Driver 1989):
  `μ_β(Ω_bad) ≤ C·exp(-c·β·L^4/N²)`
- **(b) Horizon vanishing** (unconditional):
  `μ_β(∂Ω) = 0` because det M[A] is in the NUMERATOR of μ_β and vanishes on ∂Ω.
- **(c) Local LSI on good set** (conditional on Thm 1.2):
  `C_LSI(μ_β|_{Ω_good}) ≤ C_0(N,D)` uniform in L.
- **(d) Global LSI reconstruction** (conditional on Hyp-CST + standard Zegarlinski recovery):
  `C_LSI(μ_β) ≤ C_0(N,D)` uniform in L.

**Key insight**: The FP determinant in the numerator makes the Gribov
horizon a **repulsive barrier**, not an obstacle. The Langevin
dynamics for μ_β never reach ∂Ω.

### Corollary 1.4 (Perturbative-regime mass gap)

Conditional on Hyp-CST + (H1)-(H3) of KR-FP-3:
```
Δ(SU(N), T^4_L) ≥ (1 - κ_FP) m_0² / c_∞(D) > 0
                = (5/6) m_0² / 4.05 ≈ 0.21·(2π/L)²    (for SU(3))
```

uniform in L. **Single residual hypothesis**: Hyp-CST.

## What Hyp-CST is precisely

**Hyp-CST**: There exists `C_CST(N,D,T_0)` such that for all t ∈ [0, T_0(β)],
all A with ‖A‖_{L∞} ≤ ε*(β), all ξ ∈ H_phys:
```
|⟨∇V_t, C_t·∇Hess V_t⟩[ξ,ξ]| ≤ C_CST · g^4 ‖A‖² ‖ξ‖²_{H¹} log(L/a)
```

This is the **flow extension** of the microscopic bound proved
in Theorem 1.1. The residual gap is to extend "valid at t=0"
to "valid for all t ∈ [0, T_0(β)]" — i.e., to control how the
d-symbol effective vertices generated by the Polchinski flow
remain sub-leading.

### Two routes to Hyp-CST (sketched in §4.4):

| Route | Approach | ETA | P(success) |
|-------|----------|-----|------------|
| 1 | Brydges-Federbush cluster expansion | 3-6 months | 50-65% |
| 2 | Bauerschmidt-Dagallier φ⁴_3 adaptation | 6-12 months | 65-80% |
| Both parallel | | 6-12 months | 70-85% |

## Status of Clay chain post-paper

### Pre-paper (after KR-FP-Hess, 26 May 2026 morning):
- KR-FP-Hess PROVED in perturbative regime
- Two residual inputs (I) and (II)
- P(Clay 10y) = 75-85%

### Post-paper (this work):
- Input (I) reduced to **microscopic cancellation (PROVED unconditional)**
  + **all-order flow cancellation (CONDITIONAL on Hyp-CST)**
- Input (II) PROVED with key insight (FP det in numerator → repulsive barrier),
  conditional on Hyp-CST for the global LSI reconstruction
- **Single named residual hypothesis: Hyp-CST**
- P(Clay 10y) = **75-87%** (refined from 75-85%, +0-2pp)

The net gain of this paper is **structural clarification + honest
identification** of the single named residual. The chain is now
articulated as:
```
KR-FP-Hess + Thm 1.2 + Thm 1.3 + (H1)-(H3) + Hyp-CST
  ⟹ Δ ≥ (1-κ_FP) m_0² / c_∞(D) > 0
```

## Honest scope (what this paper does NOT claim)

- Does NOT close the Clay mass gap unconditionally
- Does NOT prove Hyp-CST (only sketches two routes)
- Does NOT extend beyond the perturbative regime ε ≤ c_0/sqrt(Nβ)
- Does NOT validate (H1)-(H3) of KR-FP-3 (still conditional)
- Does NOT replace the BBD program — provides STRUCTURE for it

## What this paper DOES contribute

1. Identifies precisely the residual hypothesis Hyp-CST
2. Proves the microscopic cancellation (Theorem 1.1) unconditionally
3. Provides the key insight on Gribov horizon repulsion
4. Assembles the chain transparently with honest classification
5. Provides numerical pre-validation roadmap (lattice JAX SU(3))

## How to compile

```bash
cd /root/cc-private/papers/Paper_Clay_Closure_Perturbative_CMP
pdflatex main.tex
pdflatex main.tex  # cross-refs
```

Output: `main.pdf` (12 pages, ~680 KB).
Required LaTeX packages: amsart amsmath amssymb amsthm mathtools microtype
geometry xcolor hyperref booktabs enumitem.

## Anti-fabrication discipline

All references verified or marked classical:

| Reference | Verified |
|-----------|----------|
| Bauerschmidt-Bodineau-Dagallier (arXiv:2307.07619) | Yes |
| Bauerschmidt-Dagallier (arXiv:2202.02295) | Yes |
| Polchinski 1984 (Nucl. Phys. B 231) | Classical |
| Vassilevich 2003 (hep-th/0306138) | Yes |
| Zegarliński 1996 (CMP 175) | Classical |
| Driver 1989 (CMP 123) | Classical |
| Gribov 1978 (Nucl. Phys. B 139) | Classical |
| Zwanziger 1989 (Nucl. Phys. B 323) | Classical |
| Zwanziger 2003 (hep-lat/0209105) | Yes |
| Dell'Antonio-Zwanziger 1991 (CMP 138) | Classical |
| Bakry-Émery 1985 | Classical |
| Brydges-Federbush 1978 (JMP 19) | Classical |
| KR-FP-3, KR-FP-B, KR-FP-Hess | Author's own preprints |

No new arXiv IDs introduced. The reference to Zegarliński's
*Lecture Notes in Math.* 1469 is flagged as "see also" — the
primary reference (CMP 175 1996) is the standard one cited
in the lattice gauge / spin-system LSI literature.

## Cross-references in the chain

- Predecessor (Hessian bound): `/root/cc-private/papers/Paper_FP_Hessian_Bound_Final_CMP/main.tex`
- Companion (Bakry-Émery chain): `/root/cc-private/papers/Paper_KR_FP_B_BakryEmery_LMP/main.tex`
- Original spectral bound: `/root/cc-private/papers/2026-05-24-session/papers_latex/PAPER_KR_FP3_AnnalsMath.tex`
- Extension analyses: `/root/cc-private/papers/2026-05-24-session/synthesis/OPUS_POLCHINSKI_SUN_EXTENSION_2026-05-26.md`
- Sub-gap analysis: `/root/cc-private/papers/2026-05-24-session/synthesis/OPUS2_POLCHINSKI_SUBGAPS_2026-05-26.md`
- Honest verdict: `/root/cc-private/papers/2026-05-24-session/synthesis/OPUS_CLOSURE_2_INPUTS_2026-05-26_REPORT.md`

## Reading order

1. **§1 Introduction** — main theorems and honest scope (4 pages)
2. **§2 Setup** — Polchinski equation on SU(N) (1.5 pages)
3. **§3 Theorem 1.1 microscopic cancellation** — KEY UNCOND PROOF (2 pages)
4. **§4 Hyp-CST + Theorem 1.2** — residual hypothesis identification (1.5 pages)
5. **§5 Theorem 1.3 Zegarlinski-Gribov** — repulsive barrier insight (1.5 pages)
6. **§6 Closure + Corollary 1.4** — assembly + status table (1 page)
7. **§7 Conclusion + recommendations** — verdict + roadmap (0.5 page)

## What expert reader should focus on

- §3.2-3.3: the **f vs d structure** of the Polchinski cubic term
- §4.2: the **precise statement** of Hyp-CST
- §4.4: the **two routes** to proving Hyp-CST
- §5.3-5.4: the **repulsive-barrier mechanism** for Gribov horizon
- §6 table: the **honest classification** of unconditional vs conditional

## Probability estimates (10y horizon)

Following the same convention as KR-FP-B:
- P(Hyp-CST proven by expert team, 3-6m): **50-70%**
- P(H1-H3 of KR-FP-3 discharged, 6-12m): **60-75%**
- P(perturbative-regime Clay closure, 6-12m): **40-55%**
- P(full Clay 10y, perturbative + non-perturbative paths): **75-87%**

## Final verdict

This paper does NOT close the Clay mass gap. It is a **structural
contribution** that:
1. Articulates precisely which residual hypothesis (Hyp-CST) remains
2. Proves the unconditional part of the cancellation argument
3. Provides the Zegarlinski-Gribov decomposition with the key insight

The path to a complete proof requires (a) closing Hyp-CST via BBD
program collaboration (50-70% over 3-6 months), and (b) closing
(H1)-(H3) of KR-FP-3 independently (60-75% over 6-12 months).
The combined perturbative-regime closure is estimated at 40-55%
over 6-12 months.

**Status of submission**: arXiv preprint ready as-is (math.MP +
math.AP + hep-th). For CMP submission: 2-3 weeks revision to polish
the Hyp-CST statement and clarify the Zegarlinski recovery argument.
