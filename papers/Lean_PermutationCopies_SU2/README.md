# Permutation copies in SU(2) lattice gauge theory · Lean 4 files

Version 1.0.0, 29 December 2026. Kévin Rémondière (independent researcher, ORCID 0009-0008-2443-7166). Apache-2.0.

Zenodo: [10.5281/zenodo.25760979](https://doi.org/10.5281/zenodo.25760979)

**Authorship.** The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.

**Scope.** These files prove a gap on a twisted slab. The result on full periodic sections assumes one strict inequality, `M4`, which remains open. Both results concern four-dimensional Wilson lattice theories along sequences of lattice spacings tending to zero. Neither proves a continuum mass gap or solves the Clay problem.

The proofs use the renormalization construction from [OpenAI-YM-20261028](https://github.com/yang-mills-group/OpenAI-YM-20261028/tree/3456e5e75cf8d4cd558955a5c7638fba2d68f464). The patch changes `YM.Gauge.Simple` throughout that source. It requires a nonabelian Lie algebra with no nonzero proper ideal invariant under conjugation by the whole group. The original condition survives as `SimpleStrict` and implies the new one. This allows a finite group to permute the SU(2) factors transitively. Sectors of one theory then give partition functions on different boxes at the same coupling per copy.

## A. The twisted slab

`YM.Copies.twisted_slab_gap : TwistedGap 0.26` in `YM/Copies/TwistedSlab.lean` has no hypothesis. See `PieceFinale.lean` for the quantifiers and `Operateur.lean` for `GapOp`.

There are C > 0, β₁ and a natural number A such that for every β̄ ≥ β₁ one can choose

* a positive integer b divisible by four, with 100 (log β̄)² ≤ b ≤ C (log β̄)ᴬ,
* odd integers 1 = D(0) < D(1) < …,
* couplings β(0) = β̄, β(1), … with β(J)/log D(J) → 11/(3π²).

For **every J and every even M ≥ 9N**, with N = bD(J), consider a section N × N × M with one unit of magnetic flux through the short plane. The Wilson plaquette action is 1 − Re tr(U)/2, with a sign change of U at the corner of each short plane. The transfer operator T has a continuous, strictly positive eigenfunction ψ with eigenvalue λ > 0. It satisfies

`‖Tf‖₂ ≤ λ exp(−0.26/N) ‖f‖₂`

for every real square-integrable f orthogonal to ψ and invariant almost everywhere under the centre transformation along M. This transformation changes the sign of the long links starting on slice zero. It fixes ψ pointwise. The bound covers states without electric flux along M. It requires no gauge invariance of f.

With lattice spacing 1/D(J) the short sides have fixed length b and the gap bound is 0.26/b. The threshold β₁ is implicit, b can be very large and the coupling law fixes only the leading term. It does not determine b in units of the dynamical scale. The proof uses 81 copies and m = 3. Odd M and the stronger constants in the article lie outside this Lean statement.

## B. Sector probabilities

For each finite abelian group Ω of order k ≥ 28, `YM/Copies/Uniforme.lean` gives bounds for every `Selected` history with bottom coupling x ≥ 1. At a fixed period with first side b, `copies_uniform` assumes penalty one. For each union of sectors, the absolute difference between its probability at the finest level J and its normalized integral at level i ≤ J is at most K b⁴ exp(−x/2) 3⁻ⁱ. The defect probability satisfies a bound of the same form at i = J by `copies_defects`, which allows other penalties. The proofs give the existence of these constants for each Ω.

For every sufficiently large x, `copies_theorem` in `YM/Copies/Limite.lean` gives one history for which the sector probabilities have limits at every period and the flatness probability tends to one. The proof uses convergence of normalized effective expectations at each fixed level and period (`Settles` in `Cauchy.lean`).

## C. A conditional result for periodic sections

`YM.Copies.uniformGap_of_M4 (h4 : M4) : UniformGap` is in `YM/Copies/MasseGap4D.lean`. See `Masse4D.lean` for the definitions.

Take 768 copies indexed by ℤ/12 × (ℤ/4)³. For a history H, period index p and cutoff J, let b be the initial side for p, D(J) the scale factor and ℓ = bD(J) the side at cutoff J. The bare coupling per copy is β = `H.β J p J / 768`. Two sector probabilities have the same positive factor c and satisfy

`probS = c Zβ(3ℓ,4ℓ,4ℓ,4ℓ)⁴` and `probC = c Zβ(4ℓ,4ℓ,4ℓ,4ℓ)³`.

`Good x H` means that H is selected, has bottom coupling x and penalty one, and satisfies `Settles`. The theorem `m4_well_posed` gives such a history for every sufficiently large x, with both limits pS and pC at every period. **M4 asks for one x ≥ 1, one such history and one period with pS < 1.014 pC. This is unproved.**

The conclusion gives a positive integer b, strictly increasing integers D(J) starting at 1 and couplings with β(J)/log D(J) → 11/(3π²). For **all sufficiently large J and all even spatial sides M₁, M₂, M₃ ≥ 4bD(J)**, the periodic transfer operator has a continuous strictly positive eigenfunction with eigenvalue λ > 0. On its full real L² orthogonal complement the norm is at most λ exp(−1/(10bD(J))). In units with spacing 1/D(J), the gap bound is 1/(10b). The proof uses the witnesses of `M4`. The proposition `UniformGap` states only the existence of the sequences. `OneSmallBox.Gap` in `StatementGrand.lean` depends on Mathlib alone.

## Proof guide

Paths below are relative to `files/YM/Copies/`.

| Files | Role |
|---|---|
| `Critere.lean`, `Groupe.lean` | The copies group satisfies the new hypothesis. |
| `Moteur.lean` | `smallTorus` gives one selected history for each sufficiently large x, with first side between 100 (log x)² and C (log x)ᴬ. |
| `Rectangles.lean`, `BoitesTordues.lean` | Covering identities for the rectangular sectors used here, without and with flux. |
| `Pont.lean`, `Contrat.lean` | `contrat` gives one-sided integral bounds, including an error for large fields. |
| `L7/Aboutissement.lean`, `Arrivee.lean` | `arrival_proved` proves `Arrival 4.59`. For the specified level-zero densities at large x, M₁ ≥ exp(−x/4) ∫ρ, M₂ ≤ 4.59 M₁ and M₃ ≤ 10⁻¹⁵ M₁. |
| `Triplement.lean`, `Familles.lean`, `Operateur.lean` | The tripling test for even lengths and even trace powers, then the operator estimate. |
| `MasseGap4D.lean` | `oneBox_proved` uses `Grand/PortWilson.lean` at the root of `files/` for the periodic one-box implication. |

## How to check the sources

Use Bash, Git, Lean 4.32.0 and Lake. The upstream `lake-manifest.json` pins Mathlib at `81a5d257c8e410db227a6665ed08f64fea08e997`. Start in the unpacked package directory, with a free sibling directory name `copies-check`. Run the blocks in the same shell.

```bash
set -eu
pkg="$PWD"
git clone https://github.com/yang-mills-group/OpenAI-YM-20261028.git ../copies-check
cd ../copies-check
git checkout --detach 3456e5e75cf8d4cd558955a5c7638fba2d68f464
```

The following optional check applies `patch.diff` to temporary copies of the 15 existing files and compares every result byte for byte with `files/`. Run it before copying the package into the checkout.

```bash
(
  set -eu
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  git init -q "$tmp"
  paths=()
  while IFS= read -r source; do
    path=${source#"$pkg/files/"}
    if test -f "$path"; then
      paths+=("$path")
      mkdir -p "$tmp/$(dirname "$path")"
      git show "HEAD:$path" > "$tmp/$path"
    fi
  done < <(find "$pkg/files" -type f -name '*.lean')
  test "${#paths[@]}" -eq 15
  git -C "$tmp" apply --check "$pkg/patch.diff"
  git -C "$tmp" apply "$pkg/patch.diff"
  for path in "${paths[@]}"; do
    cmp "$tmp/$path" "$pkg/files/$path"
  done
  echo 'All 15 replacements match.'
)
```

Copy the complete overlay once. It already contains all patched files. Keep the upstream toolchain, Lake configuration and lockfile. The first 14 lines of `ORDER.txt` build modules outside the `YM` library, including `StatementGrand` needed by `YM.Copies.Raccord`. Build the four Lake targets before the final four lines.

```bash
cp -R "$pkg/files/." .
lake exe cache get
compile_module() {
  local mod="$1"
  local out=".lake/build/lib/lean/$mod.olean"
  mkdir -p "$(dirname "$out")"
  lake env lean -DmaxHeartbeats=0 -DmaxRecDepth=4096 -o "$out" "$mod.lean"
}
while IFS= read -r mod; do
  compile_module "$mod"
done < <(head -n 14 "$pkg/ORDER.txt")
lake build YM.Copies.L7.Aboutissement YM.Copies.Piece YM.Copies.Limite YM.Copies.Masse4D
while IFS= read -r mod; do
  compile_module "$mod"
done < <(tail -n 4 "$pkg/ORDER.txt")
```

Inspect the `#print axioms` output for `twisted_slab_gap`, `oneBox_proved`, `m4_well_posed` and `uniformGap_of_M4`. The expected axioms are `propext`, `Classical.choice` and `Quot.sound`. A check of the conditional theorem leaves `M4` as an explicit premise.

The two final modules together import ten of the fifteen changed upstream modules. For an additional build covering the other five, run `lake build ConcreteSU2`. This larger build is separate from checking the two results. Any logs in `receipts/` document only the checks recorded in them.

## Files and credits

The overlay contains 143 Lean files. Of these, 128 are additions to the pinned tree, comprising 113 under `YM/Copies/`, one `PetitCote.lean` under `YM/PhysicalNext/` and 14 outside `YM/`. The latter include earlier one-box work. `PetitCote.lean` adapts `Wait.engine` from `Divisors.lean`. `files/YM/Copies/L7/ORDER.txt` lists the 72 L7 modules and is internal to that component.

**Notice of modifications.** Kévin Rémondière's package modifies the following 15 files of the Wilson Yang–Mills source distribution. `patch.diff` records every change relative to the revision above. The public challenge retains its original simplicity requirement.

```text
ConcreteSU2.lean
WilsonBridge.lean
YM/AnalyticBridge/VERIFIED_RESET_STEP/Projection.lean
YM/Examples/SU2.lean
YM/Extra/WEAK_SCALING_ACTLAW/Color.lean
YM/Gauge/Casimir.lean
YM/Gauge/Lie.lean
YM/Next/MAXWELL/Simple.lean
YM/Next/STATIONARY/Films/LeadingRay.lean
YM/Next/STATIONARY/Joint/OnShell.lean
YM/Push/FINITE_DETECTION/NoLinear.lean
YM/Push/LOOP_COEFFICIENT/Color.lean
YM/Push/STRESS_FLUX/Color.lean
YM/RG08/Rudder/Loop/Console.lean
YM/UVNext/FREE_STRESS_CERTIFICATE/Color.lean
```

The distribution uses the Apache License, Version 2.0 (`LICENSE`). Retain the source headers and the upstream `NOTICE`, `THIRD_PARTY.md` and `third_party_licenses/` in the combined tree. The following attribution is from the Wilson Yang–Mills source distribution's `NOTICE`.

> The public gauge, Wightman and OPE interfaces and portions of the proof adapters
> in PublicTheory.lean, ChallengeSpec.lean, PublicView.lean, WilsonBridge.lean and
> HierarchyBridge.lean adapt earlier challenge and solution sources at revision
> eea94292e31734d46498be7836d7e8fa50ca8cd2. Changes include the explicit
> Wilson limit, geometric Poincaré action, shared spectator hierarchy and the
> projection of the detailed construction.

`files/YM/Copies/L7/NOTICE` and `NOTICE_L7.md` give further credits, including Xavier Roblot's Mathlib contribution. The L7 directory includes both licence texts.

The periodic test uses material from [One small box decides the rest](https://doi.org/10.5281/zenodo.25706991) and earlier packages by Kévin Rémondière. `files/NOTICE.D4` describes the earlier split of [SmallBoxSU2D4](https://doi.org/10.5281/zenodo.25628341). This overlay includes only `D4/M01_Socle`, `M02_Bloc092`, `M03_Commun` and `Cycle` in that directory, for Lean 4.32.0. The `OneBox4` files draw on the [four-dimensional test](https://doi.org/10.5281/zenodo.25703390) and [earlier three-dimensional work](https://doi.org/10.5281/zenodo.25701243).

`D4/M03_Commun.lean`, `D4/Cycle.lean`, `Grand/Trace.lean` and `YM/Copies/Spectre.lean` include excerpts or adaptations of [Entroptics Mass Gap](https://doi.org/10.5281/zenodo.24296197), Ikailo John Sessford, v0.4.3, `research/lean/MassGap/`.

```text
Entroptics Mass Gap
Copyright 2026 Ikailo Inc.
This product includes software developed by Ikailo Inc.
Licensed under the Apache License, Version 2.0.
```

An article with the proofs on paper is in preparation. It discusses the earlier covering constructions, replicas and one-box tests. Our search was limited and we claim no priority.
