# From a Wilson box to spectral projections in four dimensions

Lean 4.32.0 · Kévin Rémondière · 30 December 2026 · [License](LICENSE)

Companion to *A one-box inequality implies a mass gap in the four-dimensional Yang–Mills theories constructed from Wilson lattices*.

**The input is open.** This package proves an implication. It does not show that the required boxes exist, including for SU(2), and does not solve the Millennium Prize Problem.

## Statements

Start with [B2Periodes](src/B2Periodes.lean) for the test in Wilson variables, [B2Conclusion](src/B2Conclusion.lean) for the combined conclusion and [the verification record](checks/README.md) for what each checker covered.

| Declaration | Hypothesis and conclusion |
|---|---|
| `YM.Nonperturbative.funded_box_finite_cofinal` | Given (B) at arbitrarily large periods with arbitrarily fine successful meshes at each such period, obtains one extraction with the full statement. |
| `YM.Nonperturbative.funded_box_finite` | Given a prescribed extraction order, needs arbitrarily fine successful meshes at all sufficiently late periods in that order. |
| `YM.Nonperturbative.su2_box_finite` | The first result for the specified SU(2) gauge data and kernel penalty one. |

For a fixed positive integer b the test uses the same Wilson coupling on two ordinary periodic tori. For some positive multiple r of four, with r ≤ 2b times the reciprocal mesh, it asks for

    Z(3r/2, 2r, 2r, 2r)^4 ≤ 1.01402 Z(2r, 2r, 2r, 2r)^3.

The bound on physical size is common. The witness r and the successful meshes may vary. A single numerical example at fixed mesh does not establish this hypothesis. The Wilson family is chosen before the period order.

The conclusion retains the construction clauses and adds two spectral facts on the same realization. The zero-energy projection is the rank-one vacuum projection. There is no spectral weight at energies strictly between 0 and 1/(10b), and there is spectral weight in [1/(10b), n] for some finite integer n. Neither a particle pole nor a numerical upper bound on the positive threshold is given. The theorem does not compare the theories of different extractions.

## Build

Use Python 3.10 or later. Set B2 to the absolute path of this extracted directory. The first command checks source hashes, import order and the agreement of the 66 sources with both sets of build records.

    B2="$PWD"
    python3 -I "$B2/rejouer.py" --check

Separately prepare [the upstream source](https://github.com/yang-mills-group/OpenAI-YM-20261028/tree/3456e5e75cf8d4cd558955a5c7638fba2d68f464) at commit `3456e5e75cf8d4cd558955a5c7638fba2d68f464` with Lean 4.32.0 and its pinned dependencies. Build its imports including `Construction` and `YM.Examples.SU2`. We used the [prebuilt release](https://github.com/scottnarmstrong/yang-mills-informalization/releases/tag/lean-build-3456e5e) with verified archive hashes. No changes to the upstream Lean sources are needed. No compiled modules are included here.

From the upstream checkout, in the same shell, supply the toolchain and import paths through Lake.

    lake env python3 -I "$B2/rejouer.py" --compile

The driver copies the proof sources to a fresh temporary directory, invokes Lean with two worker threads, checks the axiom reports and compares the kernel replay with [the reference log](recus/replay.log). A high open-file limit may be needed. We tested the driver with the same imports delivered through an explicit LEAN_PATH. See the [verification record](checks/README.md) for the independent checks and their limits.

## Attribution

See [LICENSE](LICENSE), [upstream notices](amont/NOTICE), [upstream license](amont/LICENSE), [historical notices](NOTICE.D4) and the file headers. The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The statements, the proofs and the Lean code were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed this work. It has not been peer reviewed.
