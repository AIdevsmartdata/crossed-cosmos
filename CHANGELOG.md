# Changelog

All notable changes to ECI are logged here. Format loosely follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), semver.

Scope: v4.0 (first public release) through the current v5.0 pre-release head.
v1–v3 were private drafts and are not archived here.

---

## [removal-2026-12-25] — 2026-12-25 (files removed from the current version; no new result)

The archive of this repository was corrected on Zenodo on the same day:
**v10.0.1**, [doi:10.5281/zenodo.25625566](https://doi.org/10.5281/zenodo.25625566),
replaces v10.0.0, and its page lists what is withdrawn. This entry removes from
the repository the files that v10.0.1 leaves out, and files of the same kinds
that were never in v10.0.0: 276 files in all. **The files remain in the git
history** and under the earlier tags.

### Removed: files left out of v10.0.1 (229)
- **Exchanges with researchers of which the project has no record** (16): files,
  or whole paper folders, that thank or quote researchers for discussions,
  correspondence, encouragement or a reply
  (`papers/OP_A1_HOLDER_LSI_LEDOUX_2026-05-24.md`,
  `papers/OP_FP_UNIFORM_BOUND_ATTACK_2026-05-24.md`, `papers/Paper_NoGo_PRL/`,
  `papers/Paper_Hurwitz_7disc_JNT/`, `papers/morn39_compiled/AN2_YagerSchertz/`).
  These statements must not be relied on.
- **Letters and texts that use researchers' names** (7): five drafts of a message
  to a researcher (`papers/PITCH_BAUERSCHMIDT_*`, `papers/pitch_bauerschmidt_*`),
  a text written by a language model playing the role of a researcher
  (`papers/2026-05-24-session/synthesis/bauerschmidt_extension_attempt.md`), and
  a note that names researchers as co-authors of planned papers
  (`papers/OP_PISTE_E_DEEPEN_2026-05-24.md`). No agreement is documented.
- **Cover letters and submission plans** (28).
- **Copies of an article by other authors** (2): arXiv:2503.14738, in
  `derivations/_cache/`.
- **Raw outputs of language models** (53): `derivations/_mistral_responses/`,
  `papers/DS_BOT_LANE_OUTPUTS_2026-05-23/`.
- **Drafts that the project had rejected or replaced** (85): `papers/archive/`.
- **SU(2) entanglement-entropy results of 25 May 2026** (18): three drafts (with
  their PDF files and time stamps) and nine data files in
  `papers/2026-05-24-session/`. Some come from sampling code that had bugs; the
  others were never validated. They must not be used.
- **PDF files** (13): ten that do not show the notice or correction given in
  their source or in the README of their folder, and three others that v10.0.1
  also leaves out (`papers/Paper_PRL_Theoreme_A_LMP/`,
  `papers/Paper_unified_M142_hierarchy/`). The LaTeX sources remain.
- **Internal documents** (7): two files and one memory file under `docs/`,
  `papers/morn39_compiled/ECI_v14_spec/`, and the outdated `.zenodo.json` of
  v10.0.0.

### Removed: files of the same kinds that were never in v10.0.0 (47)
- **Full texts of articles by other authors** (27): `paper/_rag/*.txt`. The index
  and the short records and abstracts remain.
- **Submission plans that name researchers as hoped-for endorsers or referees**
  (6), in `submission/M41_FINALIZE/`, `submission/M79_ARXIV_STRATEGY/` and
  `submission/epjc/`. They are not evidence of any contact or support.
- **Contact and account details** (7): the compiled `paper/eci.pdf` (its source
  remains) and six raw service responses in `paper/_peer_review_v2/raw/` and
  `paper/_peer_review_v3/raw/` (the `.md` files remain).

- **A grant-application draft and a private exchange** (7):
  `templeton_ofi_2026_08_14/`, which names researchers as paid consultants without
  any documented agreement, and a message from the HAL moderation with its reply
  (`submission/hal/`). A plan of contact is also cut from
  `paper/bec_steinhauer_krylov/notes_g8_closure.md`.

### Changed
- `README.md`: a statement at the top (dated record, no proof of the Yang–Mills
  mass gap, pointer to v10.0.1).
- Mentions of removed files are corrected, or marked "removed 2026-12-25", in
  `README.md`, `PAPERS.md`, `PAPERS_INDEX.md`, `paper/_rag/INDEX.md`,
  `submission/epjc/README.md` and the README of nine paper folders. Other files
  that name a removed file are left as they are.

### Not changed
- The six folders of technical notes published in October and November 2026,
  which have their own DOIs: `papers/Paper_AreaLaw_SU2_4D/`,
  `papers/Paper_Dobrushin_SU2_Wilson/`,
  `papers/Paper_GapVanishes_SU2_WeakCoupling/`,
  `papers/Paper_ScalarCriterion_SU2/`, `papers/Paper_TubeBridge_SU2/` and
  `papers/Paper_Verification_OpenAI_YM/`.
- Lean files, git tags and GitHub releases.

This settles two points left open on 2026-10-04 (below): point 2 as regards the
pitch files, and point 10, since the corrected Zenodo version is v10.0.1. The
other points remain open. As on the page of v10.0.1, the reference "Hairer &
Steele (2024, in preparation)", cited in two Lean files, once as a "personal
communication", is withdrawn: no such work was found and no such communication
is documented. **This is not a full audit of the repository.** Some files that
remain still contain drafts of messages to researchers, or mention planned
contacts, endorsements or collaborations: these are plans of the author, not
evidence of any exchange, agreement or support.

---

## [integrity-2026-10-04] — 2026-10-04 (integrity correction; no new result, no theorem statement changed)

Corrects three over-statements missed by the 2026-07-12 README audit (which
had requalified the "PDG match"): the "First-Principles" framing and the λ₁
mechanism were identified in an internal review of 2026-07-19, the "9-22 %
rigorous" figure in the internal review of 2026-10-04. Adds a dated retraction
notice at the top of the May-2026 documents that claim or prepare a proof of
the Yang–Mills mass gap, and (second pass, below) corrects the authorship of
one draft and of one AI-generated text. A third pass (below) removes that
AI-generated text and marks the "Bauerschmidt–Hairer 2024" references as not
found.
**This is not a full audit of the repository: see "Still open" below.**
All corrections are made **in place, with the original wording kept (struck
through) and a dated note**, so that the history of the claims stays readable;
no file is deleted except the AI-generated text removed in the third pass,
and apart from the false attributions removed in the second pass and the
inline "not found" marks of the third pass, no retracted document is
rewritten.

### Second pass (2026-10-04): authorship correction
- **Names removed as authors: R. Bauerschmidt and B. Dagallier.** The draft
  `papers/Paper_Bauerschmidt_Hyp_CST_Proof_CMP/` (added 2026-05-26) listed
  them as co-authors (README, `main.tex` author block, `main.pdf`), was
  written partly in their name ("our earlier work"), and carried a funding
  statement in their name. **No agreement with them, and no contribution from
  them, is documented**, so their names have been removed as authors. The
  folder is renamed `papers/Paper_Hyp_CST_Proof_Attempt_CMP/` (git mv; links
  updated in `lean/Crossed/Hyp_CST.lean` and
  `papers/2026-05-24-session/H56_HypCST_Wick_pairing_closure_2026-05-26.md`);
  `main.tex` is corrected (author block, two first-person passages, team
  sentence, acknowledgments and funding statement, one reference) and
  `main.pdf` recompiled; the README carries a retraction and authorship
  notice. Their published papers (arXiv:2202.02295, arXiv:2307.07619, and
  Bauerschmidt–Brydges–Slade 2019) remain cited as references.
- **AI-generated "letter" de-attributed.** The file
  `papers/2026-05-24-session/synthesis/BAUERSCHMIDT_AUDACIOUS_RESPONSE_2026-05-26.md`
  was presented as a letter from R. Bauerschmidt (sender line, signature, and
  a closing line stating that he wrote and e-mailed it with no LLM
  involvement). It was in fact generated by an AI model asked to role-play
  his reply (this project's records call it a "persona response"). Renamed
  `AI_ROLEPLAY_EXPERT_RESPONSE_HypCST_2026-05-26.md`; sender line, signature
  and closing line removed; notice added; body unchanged. (Removed from the
  repository in the third pass, below.)
- **Lean comments.** "Joint work Bauerschmidt-Dagallier, in preparation",
  "the open Bauerschmidt-Dagallier collaboration" and the reference
  "Bauerschmidt, R. & Dagallier, B. (2024+, in preparation). *Lattice Gibbs
  measures with random-walk representations*" (no such work exists or is
  documented) are withdrawn in the comments of
  `lean/Crossed/InformationConservation.lean`,
  `lean/Crossed/VariationBetaBound.lean` and `lean/Crossed/Hyp_CST.lean`.
  **Comments only, line numbering preserved**: the comment-stripped sources
  are identical before and after; no declaration changed.
- `MANIFEST_2026-05-27.txt` (OpenTimestamps-stamped) still lists the old
  folder name and hash; it is deliberately left unchanged, since editing it
  would invalidate the timestamp. The pre-correction files remain in the git
  history.

### Second pass (2026-10-04): retraction notice extended
The same dated notice (first sentence widened to documents that state a
"P(Clay …)" probability) now opens every further public file found to claim
or prepare a proof of the mass gap, or a Clay submission, or to state a
"P(Clay …)" probability. Markdown files carry it at the top (after the YAML
header where there is one); `.tex` files carry it as a comment at the top
(their PDFs are unchanged; the folder README governs); Python scripts carry
it as a comment after the shebang line.
- Markdown (30): `docs/session_2026-05-23/CRITICAL_KEVIN_ADDITION_BALABAN_L.md`,
  `docs/session_2026-05-24/CRITICAL_KEVIN_ADDITION_BALABAN_L.md`,
  `docs/session_2026-05-23/theorem_c_docs/PAPERS_AUDIT_2026-05-23.md`,
  `docs/session_2026-05-24/memory/project_clay_information_conservation_2026-05-24.md`,
  `papers/2026-05-24-session/H53_balaban_KR_FP_Hess_backup_2026-05-26.md`,
  `papers/2026-05-24-session/H56_HypCST_Wick_pairing_closure_2026-05-26.md`,
  in `papers/2026-05-24-session/synthesis/`:
  `OPUS2_POLCHINSKI_SUBGAPS_2026-05-26.md` and `…_REPORT.md`,
  `OPUS3_C_BORNE_BAKRY_EMERY_SUN_2026-05-26.md` and `…_REPORT.md`,
  `OPUS4_RESIDUAL_VERROUS_2026-05-26_REPORT.md`,
  `OPUS_BRASCAMP_LIEB_SCHURWEYL_2026-05-26.md` and `…_REPORT.md`,
  `OPUS_CLOSURE_2_INPUTS_2026-05-26_REPORT.md`,
  `OPUS_FINAL_FP_HESSIAN_2026-05-26_REPORT.md`,
  `OPUS_POLCHINSKI_SUN_EXTENSION_2026-05-26.md` and `…_REPORT.md`,
  `bauerschmidt_extension_attempt.md`;
  in `papers/`: `ARXIV_BATCH_SUBMISSION_2026-05-26.md`,
  `OBSERVABLES_DATASET.md`, `OP_B1BIS_TOPOLOGICAL_MASS_GAP_2026-05-24.md`,
  `OP_CNS_2509_DEEP_READ_2026-05-24.md`,
  `OP_FP_UNIFORM_BOUND_ATTACK_2026-05-24.md`,
  `OP_PHYSICS_BRIDGES_EXPLORATORY_2026-05-24.md`,
  `OP_PILLAR_3_FORMAL_2026-05-24.md`, `OP_PILLAR_3_SUB_3_PISTES_2026-05-24.md`,
  `OP_PISTE_E_DEEPEN_2026-05-24.md`, `PITCH_BAUERSCHMIDT_V22_FINAL_2026-05-24.md`,
  `pitch_bauerschmidt_v22.md`, `pitch_bauerschmidt_v22.1_appendix.md`.
- Paper READMEs (3 existing, 3 new): `papers/Paper_Clay_Closure_Perturbative_CMP/`,
  `papers/Paper_FP_Hessian_Bound_Final_CMP/`, `papers/Paper_AHS_Instanton_LSI_CMP/`;
  new `README.md` in `papers/Paper_MassGap_Geometric_Proof/`,
  `papers/Paper_Transport_Conjecture_v2_arXiv/`,
  `papers/Paper_Transport_Conjecture_v3_FINAL/`; plus the authorship-and-retraction
  notices of `papers/Paper_Hyp_CST_Proof_Attempt_CMP/README.md` and of the
  AI-generated text above.
- LaTeX comments (6): `main.tex` of `Paper_Clay_Closure_Perturbative_CMP`,
  `Paper_AHS_Instanton_LSI_CMP`, `Paper_MassGap_Geometric_Proof`,
  `Paper_Transport_Conjecture_v2_arXiv`, `Paper_Transport_Conjecture_v3_FINAL`,
  and `papers/PITCH_BAUERSCHMIDT_V22_FINAL_2026-05-24.tex`.
- Python comments (6), in `papers/`: `FRAMEWORK_GEOMETRIC_FULL_ANALYSIS_2026-05-24.py`,
  `QUICK_WINS_MASTER_2026-05-24.py`, `T5a_BIANCHI_I_KAPPA_ANISOTROPIC_2026-05-24.py`,
  `TENSION_SU3_SU2_INVESTIGATION_2026-05-24.py`,
  `kappa_alpha_cross_N_D_analysis_2026-05-24.py`, `test_all_claims_2026-05-24.py`.
- **Correction notice** (not a retraction: the survey says it is "not a master
  proof") on `papers/Paper_ECI_Survey_Clay_BullAMS/` (new README and a comment
  in `main.tex`): its "λ₁(X_K) ↔ mass gap Δ²" dictionary row (dead mechanism),
  its "Wiles-style" transport (analogy withdrawn) and its report of a result
  "proved conditional on a bridge axiom (B)" (not a proof).
- After this pass, `git grep -l "P(Clay"` lists 73 files; every one of them
  carries a dated notice, except README.md, CHANGELOG.md and THEOREMS_INDEX.md
  (which quote the phrase in order to withdraw it) and
  `papers/Paper_Mass_Gap_First_Principles_PRL/README.md` (whose own banner
  withdraws its probability table).
- `papers/ARXIV_BATCH_SUBMISSION_2026-05-26.md` is a submission *plan*: every
  arXiv identifier in it is "TBD" and its pre-submission checklist is
  unticked. A search of the arXiv API on 2026-10-04 finds no preprint by
  this author.

### Second pass (2026-10-04): pointer fixes
- The Lean pointer for the finite-β Lemma B is now the declaration itself,
  `axiom lemma_B_beta_finite`, `lean/Crossed/InformationConservation.lean`
  l.445 (it was l.99-101, a docstring announcing the axiom), in README.md and
  in the 19 notices of the first pass.
- The provenance of the three over-statements is corrected above and in
  README.md (the 2026-07-19 review did not cover the "9-22 %" figure).

### Third pass (2026-10-04): removal, "not found" marks, further notices
- **AI-generated "letter" removed from the repository** (`git rm`):
  `papers/2026-05-24-session/synthesis/AI_ROLEPLAY_EXPERT_RESPONSE_HypCST_2026-05-26.md`
  (first named `BAUERSCHMIDT_AUDACIOUS_RESPONSE_2026-05-26.md`). Even with its
  notice, its body still spoke in the first person as a real researcher,
  including a proposal of a future co-authored paper. It remains in the git
  history. The links to it are updated: README.md,
  `papers/Paper_Hyp_CST_Proof_Attempt_CMP/README.md`, and the reference
  `RoleplayNote2026` of that paper's `main.tex` (now "formerly repository
  file …, removed on 2026-10-04"); `main.pdf` recompiled (pdflatex, 7 pages).
  The same README now points to the public
  `papers/Paper_Clay_Closure_Perturbative_CMP/main.tex` instead of a private
  path.
- **"Bauerschmidt–Hairer" references marked as not found.** Checks of
  2026-10-04: the arXiv API returns no record co-authored by R. Bauerschmidt
  and M. Hairer (query `au:Bauerschmidt AND au:Hairer`: 0 results; none of
  the 49 arXiv records of R. Bauerschmidt has M. Hairer as co-author);
  Crossref returns one record carrying both names, the Oberwolfach workshop
  report "Arbeitsgemeinschaft: QFT and Stochastic PDEs" (Oberwolfach Reports,
  doi:10.4171/owr/2023/59, 2024, four organisers: Bauerschmidt, Gubinelli,
  Hairer, Shen), which is not the cited joint paper; no Comptes Rendus record
  by R. Bauerschmidt was found. The arXiv identifier given once for it,
  arXiv:2006.04987, is "Langevin dynamic for the 2D Yang–Mills measure" by
  A. Chandra, I. Chevyrev, M. Hairer and H. Shen. The cited
  "Bauerschmidt–Hairer 2024" (with a "Theorem 3.4, equation 3.7", an
  "α = 0.82", a "Comptes Rendus delivery"), and the "Bauerschmidt–Hairer" framework, hypotheses,
  programme or LSI attributed to it, are therefore treated as non-existent.
  Each such occurrence now carries, right after the name, the inline mark
  "[reference not found on arXiv/Crossref — retracted 2026-10-04]"; the rest
  of the text is unchanged. 52 occurrences in 25 files:
  - `lean/Crossed/` (comments only; comment-stripped sources identical, line
    numbering preserved): `DirectAFConvergence.lean` l.59, 86, 101, 243, 249,
    271, 288, 329, 505, 586; `KappaOneSixth.lean` l.38, 74;
    `LemmaB_BetaInfinity.lean` l.87; `LipschitzActionMeasure.lean` l.91, 534;
    `OttoWestdickenberg.lean` l.68, 130; `TheoremCLattice.lean` l.46, 298,
    304; `VariationBetaBound.lean` l.55, 99, 118, 183, 286;
  - `papers/`: `MASTER_CLAY_PROOF_2026-05-26.md` l.207, 218, 273, 305;
    `CLAY_THEOREM_FULL_v17_2026-05-24.md` l.124, 189, 312;
    `CLAY_THEOREM_FULL_v18_2026-05-24.md` l.131;
    `DS_BOT_LANE_OUTPUTS_2026-05-23/A1_holder_stability_beta.md` l.33;
    `DS_BOT_LANE_OUTPUTS_2026-05-23/G6_continuum_BH_2026-05-23.md` l.1, 25;
    `NOTE_FP_UNIFORM_BOUND_2026-05-24.tex` l.138;
    `OP_FP_UNIFORM_BOUND_ATTACK_2026-05-24.md` l.126, 475, 589;
    `OP_ML_META_PATTERN_2026-05-24.md` l.1056;
    `OP_THEORY_B3_X07_CHERN_2026-05-24.md` l.771;
    `PAPER_HEEGNER_COLEMAN_H2_2026-05-24.md` l.64;
    `PAPER_MQ_DESI_FALSIFIED_2026-05-24.md` l.260 and `.tex` l.496;
  - `docs/`: `session_2026-05-23/opus_writeups/OP_CLAY_BH_CLOSURE_2026-05-23.md`
    l.44, `OP_CLAY_FINISH_UNFINISHED_2026-05-23.md` l.458 (twice),
    `OP_CLAY_INFORMATION_CONSERVATION_LAW_2026-05-24.md` l.749 (both copies,
    `session_2026-05-23` and `session_2026-05-24`),
    `session_2026-05-23/theorem_c_docs/CLAY_THEOREM_FULL_v14_2026-05-23.md`
    l.508, `session_2026-05-24/memory/project_clay_information_conservation_2026-05-24.md`
    l.112.
  Not marked: mentions that name the two researchers as people to contact,
  to pitch to or to collaborate with, not as authors of a work
  ("Bauerschmidt/Hairer", "Bauerschmidt or Hairer", "pitch
  Bauerschmidt-Hairer", "collab Bauerschmidt-Hairer-Dagallier": e.g.
  `papers/OP_CLUSTER_EXPANSION_ALTERNATIVES_2026-05-24.md` l.22, 254,
  `papers/CLAY_THEOREM_FULL_v17_2026-05-24.md` l.428, 455), the internal file
  name `BAUERSCHMIDT_HAIRER_FRAMEWORK`, the abbreviation "BH", and
  `papers/2026-05-24-session/OP_GRAVITY_SU2_EMERGENCE_2026-05-25.md` l.18
  ("Bauerschmidt–Hairer hypotheses"), which is OpenTimestamps-stamped and is
  left unchanged so as not to invalidate its timestamp.
  Consequence: the Lean axiom `VariationBetaBound`, described as one of the
  "KNOWN results in the literature (Bauerschmidt-Hairer 2024 for β …)"
  (`papers/MASTER_CLAY_PROOF_2026-05-26.md` l.305), rests on no published
  result: it is an unproved hypothesis.
- **Notice extended to further files that state a probability of solving the
  Clay problem in another wording than "P(Clay …)"** ("$P$(Clay solved)",
  "Probabilité Clay", "Clay full … %", "P(Theorem formalised within 10y)"
  for a conditional reduction of the mass gap). Same dated notice, added on
  top (after the YAML header where there is one; as a `%` comment in `.tex`
  files, whose PDFs are unchanged — the folder README governs):
  `papers/SYNTHESIS_SU3xD4_TRIANGULATION_2026-05-24.md`,
  `papers/SYNTHESIS_SU3xD4_v2_2026-05-24.md` and `.tex`,
  `papers/KR_FP3_two_chainons_proof_2026-05-24.md`,
  `papers/2026-05-24-session/SESSION_DAILY_LOG_2026-05-26_FINAL.md`,
  `docs/session_2026-05-23/opus_writeups/OP_G6_MOSCO_CCHS_4D_EXTENSION_2026-05-23.md`,
  `papers/Paper_KR_FP_B_BakryEmery_LMP/README.md` and `main.tex`
  (`main.pdf` unchanged). Not modified: the OpenTimestamps-stamped copy
  `papers/2026-05-24-session/KR_FP3_two_chainons_proof_2026-05-24.md`
  (l.339, "Probabilité Clay 10y … 65-80 %"), and
  `papers/OBSERVABLES_DATASET.json` (l.515, `"P_Clay_10y"`; JSON cannot carry
  a comment; its twin `OBSERVABLES_DATASET.md` carries the notice). Both
  probabilities are withdrawn like the others. After this pass,
  `git grep -l "P(Clay"` lists 80 files, every one with a dated notice except
  the same four (README.md, CHANGELOG.md, THEOREMS_INDEX.md and the PRL
  README, see above).
- **Single author.** "The authors estimate" becomes "The author estimates" in
  `papers/Paper_Hyp_CST_Proof_Attempt_CMP/` (`main.tex`: abstract and
  section "Honest scope and outlook"; README; `main.pdf` recompiled): the
  draft has one author.

- **Notice also added to two files found by the final check** (same dated
  notice, added on top): `papers/NOTE_FP_UNIFORM_BOUND_2026-05-24.tex` (as a
  `%` comment; there is no compiled PDF of it in the repository), whose
  abstract (l.62) and l.159 estimate a "5--15 % probability of closure in 18
  months" for the full mass-gap chain, and
  `papers/DS_BOT_LANE_OUTPUTS_2026-05-23/G3_BBD_adaptation_YM_2026-05-23.md`,
  which gives a "confiance 3-10 %" (l.285, l.324) to the step said to
  condition the Millennium Prize.
- **Unsupported claim flagged in `papers/Paper_Hyp_CST_Proof_Attempt_CMP/`.**
  The statement that (H2)+(H3) of KR-FP-3 are "standard" cited only the
  removed AI-generated role-play text (`RoleplayNote2026` §4). An inline mark
  "[2026-10-04: unsupported …]" now follows it in `main.tex` and in the
  README; `main.pdf` recompiled (pdflatex, 7 pages). The rest of the text is
  unchanged.

### Requalified
- **"First-Principles Mass Gap Formula" / "zero free parameters" →
  Tier 2 calibrated phenomenological fit** (README headline, PAPERS.md "Latest",
  `papers/Paper_Mass_Gap_First_Principles_PRL/README.md` banner). Aligned with
  THEOREMS_INDEX TH3b: the coefficient c = 9/10 is chosen so that F(3) = 1.
  The formula contains **no Bianchi eigenvalue**. The caveat "λ₁ = 1/F(3) = 1,
  agreement tautological under λ₁ = 1" (EMP9) applies to the arithmetic
  surrogate m_arith (RMS 0.85 % on 6 anchors), not to the 14 % agreement on 78
  channels, which is the agreement of a fit with spin, parity and C factors
  anchored on lattice data. The rational constants β, η_∞ and c_η were
  **identified post hoc** against a free fit to AT2021 (β_∞ = 2.6429;
  a = 0.486(14), b = −0.764(40); `main.tex` l.193-207), and δ = +2 is an
  empirical input. The Lean theorems `K_squared_eq_2pi_e_xi_star` /
  `K_unicity_via_2pi_e_xi_star` are described for what they are (an algebraic
  identity for a defined constant).
- **"Wiles 1995-style"** analogy for the conditional surrogate withdrawn
  (README, PAPERS.md #15).

### Withdrawn
- **"YM Millennium feasibility 9-22 % rigorous"** (README, PAPERS_INDEX.md),
  **"P(Clay-level contribution 15y) ~18-30 %"** (THEOREMS_INDEX) and the
  probability table of the PRL draft README (P(Clay Prize, 10y) = 30-50 %,
  P(PRL accepted) = 95 %, ...): subjective self-assessments with no
  derivation or verifiable basis.
- **λ₁ Selberg falsifier** ("PARI Selberg λ₁ falsifier, $50 KVM") and the
  open question "universal λ₁ lower bound on Bianchi orbifolds"
  (THEOREMS_INDEX OPEN-Transport, PAPERS.md Corpus A).
- Leftover "m_YM matches PDG 2024 0⁺⁺ glueball at <0.1σ" in PAPERS_INDEX.md,
  already retracted in README on 2026-07-12 but missed there.

### Retraction notice added (THEOREMS_INDEX RETR-ClayProof; content not rewritten)
No proof of the Yang–Mills mass gap exists. Every version of the May-2026
chain rests on steps that were never proved and enter Lean only as axioms:
the continuum step (finite-β Lemma B / Conjecture C*;
`axiom lemma_B_beta_finite`, `lean/Crossed/InformationConservation.lean`
l.445) and, in the 2026-05-26
KR-FP chain, the structural hypothesis Hyp-CST (`lean/Crossed/Hyp_CST.lean`
l.22, l.88). A dated notice now opens each of the following 19 files:
- `papers/MASTER_CLAY_PROOF_2026-05-26.md`
- `papers/CLAY_THEOREM_FULL_v17`, `v18`, `v19`, `v21`, `v22`, `v23` (`_2026-05-24.md`)
- `docs/session_2026-05-23/theorem_c_docs/CLAY_THEOREM_FULL_v13`, `v14`
  (`_2026-05-23.md`), `v15`, `v16` (`_2026-05-24.md`)
- `docs/session_2026-05-24/CLAY_THEOREM_FULL_v15`, `v16` (`_2026-05-24.md`)
- `docs/session_2026-05-23/theorem_c_docs/CLAY_SUBMISSION_CHECKLIST_2026-05-23.md`
- `docs/session_2026-05-23/opus_writeups/OP_CLAY_BH_CLOSURE_2026-05-23.md`,
  `OP_CLAY_EINSTEIN_THROUGH_HOLE_2026-05-23.md`,
  `OP_CLAY_FINISH_UNFINISHED_2026-05-23.md`,
  `OP_CLAY_INFORMATION_CONSERVATION_LAW_2026-05-24.md`
- `docs/session_2026-05-24/opus_writeups/OP_CLAY_INFORMATION_CONSERVATION_LAW_2026-05-24.md`

### Recorded as dead (THEOREMS_INDEX RETRACTED / FALSIFIED, README section "Dead mechanisms")
- **DEAD-λ1**: "λ₁ of the Bianchi orbifold is the spectral mechanism of the
  mass gap" — dead unconditionally (internal verdict 2026-07-19).
- FALS-Vol-N2m1 (volume ↔ N²−1, 2026-05-18), FALS-N2-dict (N² dictionary,
  2026-05-19); the Bianchi-cosmology ↔ RG map is listed in the README section.

### Unchanged
- Proved results: Theorem 1.1 (TH-1.1), ξ★ = 2/3 (W1), the form of F(N)
  (TH3a), Humbert volume formula, HSH, D′, CR′. (F(3) = 1 is not listed as a
  result: it holds because c = 9/10 is chosen for it — TH3b.)
- Lean files: no declaration changed (second pass: comments only, see above)
  and **not re-audited** in this correction. What they
  establish: algebraic identities about defined constants (e.g. K² = 2πe·ξ★,
  `lean/Crossed/Transport.lean` l.172-184) and conditional statements whose
  analytic content sits in named axioms (117 `axiom` declarations in
  `lean/Crossed/`). `mass_gap_continuum_D4`
  (`lean/Crossed/InformationConservation.lean` l.531-537) concludes
  `∃ m_phys_sq > 0`, which holds trivially. No Lean file proves a mass gap.
- `papers/Paper_Mass_Gap_First_Principles_PRL/main.tex` and `main.pdf` are
  kept unchanged as a historical record; the banner in the paper README governs
  how they should be read.

### Still open (not corrected by this entry)
1. The "Bauerschmidt–Hairer 2024" references are marked as not found (third
   pass) but the text around them is unchanged: the statements that rely on
   them (e.g. the axiom `VariationBetaBound` presented as a known result) are
   not rewritten. Other unverified references remain, e.g. "Hairer, M. &
   Steele, J. (2024, in preparation) … Personal communication"
   (`lean/Crossed/VariationLatticeBound.lean` l.101; no such work found; a
   personal communication is not documented), and the `CCHS2020` entry of
   `papers/ecibiblio.bib`, whose title and journal do not match its arXiv
   identifier 2006.04987. The references of the repository have not been
   audited as a whole.
2. The `papers/PITCH_BAUERSCHMIDT_*` / `pitch_bauerschmidt_*` files (drafts of
   a message to a researcher) now carry the notice; whether they stay public
   is pending the owner's decision. Planning mentions of a collaboration with
   R. Bauerschmidt or B. Dagallier (e.g. `Paper_MassGap_Geometric_Proof`,
   `Paper_KR_FP_B_BakryEmery_LMP`, several `OP_*` notes), including planned
   co-authorships of future papers ("Co-auteurs : Bauerschmidt + Dagallier +
   Kévin", `papers/OP_PISTE_E_DEEPEN_2026-05-24.md`; "Co-authorship
   Bauerschmidt envisagé", `CLAY_THEOREM_FULL_v15`/`v16`), are left as they are;
   the statement that the pitch was "sent 2026-05-24"
   (`papers/SYNTHESIS_SU3xD4_*`) is not verified here, nor are "A first email
   contact has been initiated by the author (May 2026)"
   (`papers/Paper_KR_FP_B_BakryEmery_LMP/main.tex` l.776 and `main.pdf`) and
   "Email Bauerschmidt v3" (`papers/Paper_Clay_Closure_Perturbative_CMP/main.tex`
   l.1040 and `main.pdf`).
3. `papers/Paper_Mass_Gap_First_Principles_PRL/main.tex` / `main.pdf` still
   say "We derive" (l.63), "zero free parameters" (l.99, 181, 226, 386) and
   "Clay Prize … 30–50 %/10y" (l.515).
4. β = 16/7 (README formula) against β = 13/5 (PRL paper v5) in the parity
   factor (β − P): two public versions of the same formula. (The C-splitting
   term is the same in both, 1/2 − (16/21)/N².)
5. Other subjective percentages left in place: "Honest TOE coverage
   25-35 % / 40-50 % / 55-65 %" (README, PAPERS_INDEX), "Hype 53-62"
   (PAPERS_INDEX), and percentages other than "P(Clay …)" inside the files
   that now carry a notice; and `papers/morn39_compiled/MumfordTate/source.md` (l.8),
   which states a subjective percentage for another Clay problem (the Hodge
   conjecture) and carries no notice.
6. Lean claims elsewhere ("31 PROVED theorems", "19 PROVED zero-sorry",
   "LemmaB_BetaInfinity PROVED", "0 sorry, 1893 lines") not re-audited.
7. Public numerical λ₁ bounds (e.g. `papers/Paper_Lemma_A32_Selberg_JFA/`)
   not re-checked here.
8. The cross-reference title "TRANSPORT CLOSURE FINAL (V3 Wiles-style)"
   in THEOREMS_INDEX is left as is.
9. Apart from this entry, this CHANGELOG stops at 4.8.x-dev (April 2026):
   the later releases (v6, v7.x) are not recorded here.
10. A corrected Zenodo version under the concept DOI has not been issued yet.
    Archived Zenodo versions cannot be edited from this repository; the
    archive of version v10.0.0 (2026-05-28) predates this correction and
    still contains the pre-correction files described above.
11. The git tags and GitHub releases v7.1.0 to v7.5.0 (2026-05-24/25) are
    not modified. Their source archives contain, in Lean comments, the
    non-existent references "Bauerschmidt, R. & Dagallier, B. (2024+, in
    preparation)", "Joint work Bauerschmidt-Dagallier, in preparation" and
    "Bauerschmidt-Hairer 2024" (`lean/Crossed/InformationConservation.lean`,
    `VariationBetaBound.lean`, `DirectAFConvergence.lean`, …). A correction
    note on these releases is pending the owner's decision. Earlier versions
    of the files corrected here also remain in the git history.

---

## [5.0.0] — PLANNED (post-MCMC, pre-EPJ C submission)

Target: release cut at the moment the MCMC posterior on $\xi_\chi$ lands and
the paper is ready to upload to the EPJ C Editorial Manager.

### Planned
- **MCMC posterior integration.** Replace the §3.5 forecast-style bound
  $|\xi_\chi| \lesssim 10^{-3}$ with the measured posterior from the hi_class NMC
  production chains (Planck 2018 + ACT DR6 + DESI DR2 + PantheonPlus + DESY5),
  propagated into the §4 predictions table row 1b (DR3/LSST Y10 horizon).
- **Svjour3 submission format.** Promote `submission/epjc/eci_svjour3.tex` to the
  canonical manuscript, with one compile pass confirming 0 undefined references and
  the journal-provided class file bundle vendored under `submission/epjc/_vendor/`.
- **Editorial Manager upload.** Cover letter, referee suggestions, AI-use
  disclosure, author-status note, and the main PDF bundled as a single zip ready to
  drop into Springer EM.
- **Final Zenodo archive.** Cut `v5.0.0` git tag → Zenodo auto-archives →
  cross-link the new DOI in the EPJ C cover letter and on the repo README.
- **Adversarial review V12 (post-MCMC).** One full SHIP/FIX/BLOCK pass over the
  MCMC-integrated manuscript, logged in `paper/_adversarial_review_v5_0_0.md`.

### Scope guard
No new physics, no new derivation, no new reference after the v5.0 tag. If a v5.0
referee raises a point of substance, it goes into v5.1. v5.0 is the submission
snapshot; v5.1+ is the response-to-referees line.

---

## [4.8.x-dev] — 2026-04-20 → 2026-04-21 (unreleased, HEAD of the v5.0 pre-release line)

Not a tagged release. Umbrella for the MCMC-readiness work that precedes v5.0.

### Added
- `submission/epjc/` — vendored svjour3 bundle (`svjour3.cls`, `svepjc3.clo`,
  `svglov3.clo`, `spphys.bst`) plus the full ECI v4.7 manuscript ported to
  svjour3 format as `eci_svjour3.tex` (commits `29dbe2e`, `b6bc30c`).
- Cover letter compile fix: amsmath + amssymb packages added so `\lesssim`
  renders (`ae80501`).
- Deep citation audit of 14 load-bearing references, with one correction
  propagated into §3.5 (Chiba 1999 parenthetical PRL 82,1836 → PRD 60,083508,
  commits `23c2cf8`, `62e1c95`).
- `mcmc/nmc_patch/hi_class_nmc/` — fork of hi_class_public upstream 50f447c
  with the NMC $(\xi R \chi^2 / 2)$ term implemented as a Horndeski sub-case
  (commits `2eaf5cb`, `a0c23f3`, `4be6354`). Smoke-tested: NMC(ξ=0) reproduces
  `quintessence_monomial` on H(z) to machine precision.
- `mcmc/cobaya-nmc/` — Python Theory plugin wrapping vanilla `classy` with
  D14 $G_{\rm eff}$ / $\eta$ post-processing for a fast pre-screen MCMC
  (`8f5f179`).
- `mcmc-deploy/` — Dockerfile, `run_mcmc.sh`, YAML validator, and an AWS
  spot launch walkthrough for eu-west-3 (commits `07bdae4`, `d65c02f`).
- `mcmc-bench/` — CLASS optimized build + 100-eval local baseline, optimized
  YAML (Plik-lite + drag + explicit blocking), and `REPORT.md` with a 5-target
  projection and a Hetzner recommendation (commits `cade786`, `5ab132b`,
  `fe066f7`).
- Exotic-physics scan updates: §3.4 BSM caveats, §A3 Haferkamp saturation
  cite, Appendix A preamble with HolographicPseudoEnt2024, new bib entries
  MuonG2Final2025 / CMSWmass2024 / HolographicPseudoEnt2024 (commits `fae3f61`,
  `407f1c6`, `fae81bc`).

---

## [4.7.0] — 2026-04-20

Focus: unifying thesis, observer-frame hygiene, exotic-physics sweep, HAL exit.

### Added
- `section_1_5_thesis_B.tex` — Hypothesis B (observer-dependent cosmology,
  scoped to late-time quasi-dS $\Omega_\Lambda \gtrsim 0.7$) integrated via
  `\input` after §1 (commits `ebe9e83`, `50fa5a8`, `91439f9`, `d445ddc`).
- Observer-frame qualifiers propagated to §3.5 (solar-system-frame on the
  Cassini bound), §3.6 (causal-diamond regime on the EFT heuristic), and
  Appendix A (QRF-subregion link for the A3 working-conjecture status)
  (`e13327c`).
- `paper/exotic_physics_scan.md` — arXiv-verified 2024–2026 anomaly scan
  across 6 physics domains (`43613e7`).
- `paper/class_plan.md` — self-training notes on CLASS / hi_class plus the
  NMC patch implementation plan (`7849d52`).
- PRINCIPLES.md §11 — ground-truth discipline rule, plus a DECISIONS.md /
  GROUND_TRUTH.md sync (`d1df706`).

### Changed
- Abstract clause (v) updated to link A3 explicitly to the observer-dependent
  reading of A1 (Team B synthesis).
- Ma–Huang PRU citation upgraded from "effective existence" to "existence
  constructed from quantum one-way functions" at the CFT level; the
  cosmological transposition of A3 remains a working conjecture.

### Removed
- HAL deposit `hal-05598836` withdrawn gracefully — the CNRS moderator
  rejected on affiliation grounds (independent researcher, no laboratory
  backing). Zenodo remains the sole permanent archive (`75f5b32`).

### Verified
- V11-adversarial review via Magistral-medium — SHIP verdict, 3/3 PASS
  (`d683e4b`).

---

## [4.6.0] — 2026-04-20

Focus: §3.7 linear perturbation observables, §5 quarantine, internal RAG.

### Added
- §3.7 — closed-form NMC perturbation observables ($G_{\rm eff}$, $\eta$,
  $f\sigma_8$) from the D14 derivation, reporting null at Euclid / LSST Y10
  precision (commits `de832d8`, `2bfaf7e`). Honest null is the point: detection
  would require $\chi_0 \gtrsim 0.5\,M_P$ or a breach of the current PPN bound.
- §3.6 Res(ii) — D15 minimum chameleon screening profile
  ($\alpha = 0.095$, $\rho_c = 1.3 \times 10^{-8}$ g/cm³) cited as a
  comparison to Khoury–Weltman 2004, not as a derivation
  (commits `2519aa5`, `36319e5`).
- `KhouryWeltman2004` and `Boisseau2000` bib entries (`ef78f34`, `a4a99df`).
- `paper/_internal_rag/INDEX.md`, `GROUND_TRUTH.md`, `DECISIONS.md`,
  `PRINCIPLES.md` — aggregate derivation results, reviews, open caveats, and
  rejected attempts into a single narrative layer for downstream agents
  (commits `0aca46c`, `5c65ae0`).

### Changed
- §5 (A3 toy dictionary) quarantined to Appendix A "Speculative" with an
  explicit italic preamble stating the appendix is not on the critical
  predictive path (`775c184`). Peer-v2 6/6 identified §5 as the single
  weakest element; honest response was to quarantine rather than defend.
- Unicode $\Lambda \to \verb|\Lambda|$ in §3.7 caption (LaTeX compile
  hygiene) (`ef78f34`).

### Fixed
- `section_3_7.tex` — replaced missing `\ref{sec:action}` with a hard §2
  reference; compile clean with 0 undefined references (`6b93377`).

### Verified
- V10-adv via Magistral-medium — SHIP (3 FULL, 1 PARTIAL) (`4f8c8cb`).
- peer-v3 — 1min.ai 3-model eco peer review (qwen3-max + 2 credit-blocked)
  (`a274407`).

---

## [4.5.0] — 2026-04-20

Focus: A3 toy-dictionary attempt, D13 numerical B(Ω_Λ), peer-v2 triangulation.

### Added
- §5 — explicit conjectural CFT→cosmology dictionary naming one testable
  consequence (bulk-geometry exclusion for super-Gibbons–Hawking coarse-grained
  horizon entropy at reheating) (commits `9a03f30`, `d529dce`). A3 axiom kept
  as "working conjecture" status; §5 body rewritten to depend on the
  dictionary, not on A3 itself.
- D13 — full numerical B(Ω_Λ) integration, $B_{\rm num} \in \{9.00, 9.18,
  9.05, 8.11\}$ at $\Omega_\Lambda \in \{0.5, 0.6, 0.7, 0.8\}$, replacing the
  heuristic $(8/\sqrt{3})A$ coefficient (`9912725`).
- §3.5 Caveat 2 + table `tab:B_of_OmegaL` — D13 numerics propagated;
  prediction row 1b rescaled to $\Delta w_a^{\rm ECI} \approx 1.1 \times 10^{-2}$
  (`d8ff646`).
- `paper/_v4.5_A3_decision.md` — decision note for Option Y (toy dictionary)
  over Option X (plain demotion) (`40d37ca`).

### Changed
- Abstract wording for A3: "selection rule" → "working conjecture with §5
  toy dictionary" per V8-adv minor flag (`752408b`).

### Verified
- peer-v2: 3-model frontier pre-review (GPT-5.4 + Gemini 3.1 Pro + Grok 4),
  unanimous MAJOR REVISIONS on §5 (`5ea4bec`).
- V8-adv — SHIP with 1 MINOR (abstract wording) (`4db2c14`).

---

## [4.4.0] — 2026-04-20

Focus: audit artefacts, D11 no-ghost proof, D12 exponential attractor.

### Added
- D11 — no-ghost proof from the kinetic 2×2 matrix, with a Faraoni
  cross-check and explicit numerical margins (`bd13077`).
- D12 — exponential-potential attractor analysis,
  $\alpha \leq \sqrt{2}$ viability band (`40404ec`).
- `paper/equation_map.md` — equation ↔ script cross-reference (`82893f0`).
- `paper/convention_audit.md` — Faraoni metric / NMC sign / M_P unit audit
  (`e9e1438`).
- `paper/literature_map.md` — 29 axiom / phenomenology claims against
  primary references (`d285054`).

### Verified
- V7-adv — SHIP (0 BLOCK, 0 MAJOR, 3 MINOR) (`c857c33`).
- V6-mistral cross-model review — 3/4 FULL-PARTIAL, 1 functional-form
  divergence on D7 PPN (Mistral's linear-in-ξ derivation is known-incomplete;
  canonical Chiba/Faraoni is quadratic) (`4c8ccd1`).
- peer-v1 AI peer pre-review (Claude + Gemini + Magistral triangulation)
  (`16243a6`).

---

## [4.3.0] — 2026-04-20

Focus: convention lock, axiom prose tightening, bib discipline.

### Added
- §2 Conventions subsection — Faraoni mostly-plus signature, reduced Planck
  $M_P = 2.435 \times 10^{18}$ GeV, $\xi > 0$ attractive (`f62ea1d`).
- A4 amendment — $\chi$ is a 4D effective field; decoupling choice flagged
  (`e8b8767`).
- A5 species-scale equation carried in-text (`5d0152c`).
- A6 Matsubara–Yip Euler-characteristic equation carried in-text
  (`d95c52b`).
- No-ghost prose derivation from the kinetic matrix (`aa46ed3`).
- $\alpha \leq \sqrt{2}$ attractor prose line (`4675b05`).
- Bib: 6 entries + DOI upgrades for Calabrese2025 / Calles2025 (`f0d3f2c`);
  Halliwell1987 (`28746a3`).

### Fixed
- 4 orphan bib citations (AAL2023, DESY5, DESIForecast, Matsubara2003) now
  actually cited in-text (`b7510da`).
- 3 stale `% TODO-BIB:` markers removed, including a trailing one in
  `section_3_6` comment block (`4633ce8`).

### Verified
- V5-adv — FIX (4 orphaned bib entries, no physics issues), then rerun SHIP
  (commits `0297eab`, `d921099`).

---

## [4.2.1] — 2026-04-20

Focus: §3.5 and §3.6 rewrite with real DR2+DESY5 covariance and the
species-scale cutoff.

### Added
- D10 — DESI DR2 $(w_0, w_a)$ covariance correction to D7, reconstructed via
  the pivot-minimisation identity ($\sigma(w_0) = 0.057$, $\sigma(w_a) = 0.215$,
  $\rho = -0.89$) (`9bf0bdf`).
- D8 — Swampland × NMC cross-constraint derivation + (c', ξ) 2D plot; bulk
  finding is that the cross-constraint tightens $|\xi|$ by ≈250× and that the
  A4 $\chi$ cannot be the A5 bulk mode (commits `5af5e10`, `22412fa`,
  `26725f3`).
- D9 — numerical NMC Klein–Gordon integration validating the D7 analytic B
  coefficient (`44be544`).
- D7 novelty audit — (a) re-derivation of prior work (Chiba 1999, Wolf 2025);
  (b) novel closed form for the NMC Scherrer–Sen tail (`9ac5aba`).
- §3.6 — Swampland × NMC cross-constraint subsection (`f5cdf47`).
- `paper/_rag/` — primary-source cache for Dark Dimension, Swampland, NMC-PPN,
  DESI DR2 (`926a6e5`).
- Bib: Chiba1999 (gr-qc/9903094) and DamourEspositoFarese1993 (PRL 70, 2220)
  cited explicitly in D7 (`4667039`).

### Changed
- §3.5 Caveat 4 rewritten with the real DR2+DESY5 covariance; Mahalanobis
  distances 3.29σ (ECI), 3.33σ (Scherrer–Sen), 4.36σ (ΛCDM) (`1d74e17`).
- §3.6 primary cutoff value $c' = 1/6$ (species scale) adopted over
  $c' = 0.05$ (de-Sitter slope), which is retained only as a parenthetical
  (`4c31c76`).
- Prediction row 1b updated for DR2+DESY5 $\sigma(w_a) = 0.215$ (`d3cf8df`).

### Verified
- V1 verification of D8 Swampland × NMC cross-constraint (`5c3be27`).
- V2 verification of D10 DESI DR2 covariance + ECI Mahalanobis distances
  (`3623ae2`).
- V3-adv of §3.5 + §3.6 — SHIP verdict (`a20af13`).
- Bib audit of 4 RAG-flagged attribution issues (no fixes needed) (`64939d5`).

---

## [4.2.0] — 2026-04-20

Focus: §3.6 Swampland × NMC, D8/D9/D10 bulk derivations.

Summary tag for the D8-through-D10 work listed under v4.2.1. v4.2.0 was the
first cut of §3.6; v4.2.1 was the audit-cleanup pass. Blog cross-reference
to `ca-se-passe-la-haut` (2025-10 … 2026-04) added (`aa3ce2d`).

---

## [4.1.0] — 2026-04-20

Focus: §3.5 PPN/NMC constraints on $\xi_\chi$, D7 derivation.

### Added
- §3.5 — PPN/NMC constraints on $\xi_\chi$ via the D7 derivation
  (DEF 1993 + Scherrer–Sen + NMC closed form), integrated via `\input` with
  label `sec:xi_constraints` (commits `5dc87f4`, `ec95eef`).
- D7 — $\gamma - 1$ derivation using Damour–Esposito-Farèse 1993, NMC
  Scherrer–Sen extension, and a $(w_0, w_a)$ plot (`ab8627c`).
- §4 predictions table row 1b — DR3 / LSST Y10 is flagged as the true
  ECI-vs-wCDM horizon for $w_a$ (`384df32`).
- D7 night-session report — verdict, numerical outcome, follow-ups
  (`644c6eb`).
- Track C automated bib audit via Crossref + arXiv APIs (`3594a1c`).

### Removed
- `hal/web-form-fields.md` deleted — the HAL deposit was complete at
  `hal-05598836`, the operational note no longer applied (`1e4e91a`).

---

## [4.0.5] — 2026-04-20

Focus: HAL deposit scaffolding, SWORD workarounds, web-deposit fallback.

### Added
- HAL SWORD deposit scaffold — TEI metadata + credential-safe curl wrapper
  (`b362852`).
- HAL deposit ID `hal-05598836` (CNRS timestamp) embedded in the eci.tex
  title-page thanks line (`79f826a`).

### Fixed
- HAL SWORD Content-Disposition filename corrected to TEI (HAL expects `.xml`
  even for zip bundles) (`3a5e182`).
- `eci.tei.xml` renamed to `eci.xml` (HAL's SWORD regex rejects multiple
  dots in filenames) (`c91d1ec`).
- `X-Allow-Completion` header removed (HAL misinterprets it as a
  test-collection lookup) (`e9e1438`-era precursor, `e9a6b68`).
- Documented all web-form fields as a copy-paste fallback after SWORD
  returned "Test collection HAL not found" (known HAL bug on fresh
  accounts) (`523901c`).

Note: the HAL deposit was later withdrawn in v4.7.0 on affiliation grounds;
Zenodo remained the sole permanent archive.

---

## [4.0.4] — 2026-04-20

Focus: v4.0.x scaffold completion — derivations, numerics, MCMC stub,
EPJ C dossier.

### Added
- D1–D4 and D6 derivations + N1–N4 numerical sanity checks, recovered from
  interrupted agents (`0ed63bd`).
- D5 derivation + N5 numerical check + MCMC scaffold + EPJ C submission
  dossier (cover letter, suggested referees) (`3d01776`).

---

## [4.0.3] — 2026-04-20

### Added
- Zenodo DOI `10.5281/zenodo.19686399` embedded in `README.md`,
  `CITATION.cff`, and `eci.tex` (`9b6cadc`).

---

## [4.0.2] — 2026-04-20

Retag of v4.0.1 with no content delta; preserved for Zenodo archival
continuity.

---

## [4.0.1] — 2026-04-20

Focus: v4 self-audit before first peer review.

### Added
- `derivations/`, `numerics/`, `docs/` scaffolding.
- `AI_USE.md` — transparency disclosure of AI-assisted tool usage.
- `docs/REVIEW_NOTES.md` — self-audit response log.

### Changed
- **A3 downgraded from axiom to "working conjecture"** in the manuscript,
  with explicit caveat that Cryptographic Censorship is proven only in
  AdS/CFT and that its cosmological extension is not established.
- **Prediction (1) flagged as non-discriminating** vs wCDM inside the quoted
  $(w_0, w_a)$ band pending the $w_a(w_0; \xi_\chi)$ analytic computation.
- JEPA / modular-flow structural analogy postponed to a companion paper
  (out of scope for the framework paper).
- Editorial target: **EPJ C** (SCOAP3 OA, IF 4.3) primary; *Foundations of
  Physics* backup.
- Explicit Faraoni sign-convention note ($\xi = 1/6$ conformal) added next
  to every NMC equation.

### Fixed (bibliography, carried from the v4.0 private scaffold)
- arXiv:2507.03090 re-attributed to Bedroya–Obied–Vafa–Wu,
  *Evolving Dark Sector and the Dark Dimension Scenario* (v3 had mis-attributed
  to Anchordoqui–Antoniadis–Lüst).
- arXiv:2511.16606 re-attributed to Wang & Piao,
  *Dark energy after pre-recombination EDE in light of DESI DR2, ACT, SPT*
  (v3 had "Jiang–Piao").
- arXiv:2604.09148 removed — it is Rossi-Yu-Michaux on neutrino cosmic web,
  unrelated to Shiu–Cole. Correct Shiu–Cole refs: arXiv:1812.06960 (JHEP 03
  (2019) 054) and arXiv:1712.08159 (JCAP 03 (2018) 025).
- arXiv:2512.09852 de-listed — authors were Calles et al., not "Shiu–Cole".

### Updated (experimental bounds)
- Ġ/G bound updated from Williams–Turyshev–Boggs 2004 to
  Biskupek–Müller–Torre, *Universe* 7(2), 34 (2021), DOI
  10.3390/universe7020034: Ġ/G = (−5.0 ± 9.6) × 10⁻¹⁵ yr⁻¹ (≈ 2 orders of
  magnitude tighter).
- N_eff bound updated from Planck 2018 to ACT DR6 (Calabrese et al.),
  JCAP 11 (2025) 063, arXiv:2503.14454: N_eff = 2.86 ± 0.13. Critical for
  Dark Dimension viability.

---

## [3.x] — private drafts

Not archived publicly. v4 is the first public release.
