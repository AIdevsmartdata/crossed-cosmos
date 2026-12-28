/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Density of the polynomials of a region in L2; the bound without constant for polynomials.
Part 23 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.StatesPolynomials
/-! # États périodiques : densité des polynômes d'une région, et borne pour les polynômes

1. Stone–Weierstrass sur l'espace compact des champs de la région `P` : les polynômes de `P` sont denses dans les fonctions de carré intégrable mesurables pour
   `tribu P`, et les polynômes impairs parmi les fonctions impaires.
2. La forme de réflexion `(p, q) = ∫ p(θω) q(ω) dμ`, sur les polynômes des hauteurs `≥ 0` : symétrique, positive, donc Cauchy–Schwarz.
3. Racine : `a_k² ≤ a_0 a_{2k}` et `a_k ≤ C r^k` donnent `a_k ≤ a_0 r^k`. La constante `C` disparaît.
4. La borne de (D) pour les polynômes, sans constante. -/
open MeasureTheory Filter Topology
open scoped BigOperators ENNReal
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Densité -/

/-- Champs de la région `P`. -/
abbrev ChampP (P : Set (SiteZ d)) := (liensDe P → SU2) × (P → SU2)

/-- Restriction d'un champ à la région `P`. -/
def restreindre (P : Set (SiteZ d)) : C(ChampZ d, ChampP P) := ⟨fun ω => (fun l => ω.1 l.1, fun x => ω.2 x.1), by fun_prop⟩

theorem ep_tribu_le (P : Set (SiteZ d)) : tribu P ≤ MeasurableSpace.comap (restreindre P) inferInstance := by
  refine sup_le (iSup₂_le fun l hl => ?_) (iSup₂_le fun x hx => ?_)
  · have h : Measurable fun X : ChampP P => X.1 ⟨l, hl⟩ := (measurable_pi_apply _).comp measurable_fst
    have e : (fun ω : ChampZ d => ω.1 l) = (fun X : ChampP P => X.1 ⟨l, hl⟩) ∘ restreindre P := rfl
    rw [e, ← MeasurableSpace.comap_comp]
    exact MeasurableSpace.comap_mono h.comap_le
  · have h : Measurable fun X : ChampP P => X.2 ⟨x, hx⟩ := (measurable_pi_apply _).comp measurable_snd
    have e : (fun ω : ChampZ d => ω.2 x) = (fun X : ChampP P => X.2 ⟨x, hx⟩) ∘ restreindre P := rfl
    rw [e, ← MeasurableSpace.comap_comp]
    exact MeasurableSpace.comap_mono h.comap_le

section Densite
variable {μ : Measure (ChampZ d)} [IsProbabilityMeasure μ]

variable (μ) in
/-- La classe dans `L²(μ)` d'une fonction continue. -/
abbrev classe (p : C(ChampZ d, ℝ)) : Lp ℝ 2 μ := ContinuousMap.toLp 2 μ ℝ p

/-- **Densité des polynômes de la région `P`** dans les fonctions de carré intégrable mesurables pour `tribu P`. -/
theorem ep_dense (P : Set (SiteZ d)) {F : ChampZ d → ℝ} (hF : MemLp F 2 μ) (hFm : Measurable[tribu P] F) :
    hF.toLp F ∈ closure (classe μ '' (polyZ P : Set C(ChampZ d, ℝ))) := by
  obtain ⟨f, hf, rfl⟩ := (hFm.mono (ep_tribu_le P) le_rfl).exists_eq_measurable_comp
  have hρm : Measurable (restreindre P) := (restreindre P).continuous.measurable
  have hρ : MeasurePreserving (restreindre P) μ (μ.map (restreindre P)) := ⟨hρm, rfl⟩
  have : IsProbabilityMeasure (μ.map (restreindre P)) := (Measure.isProbabilityMeasure_map_iff hρm.aemeasurable).2 inferInstance
  have hf2 : MemLp f 2 (μ.map (restreindre P)) := (memLp_map_measure_iff hf.aestronglyMeasurable hρm.aemeasurable).2 hF
  let A : Subalgebra ℝ C(ChampP P, ℝ) := (polyZ P).comap (ContinuousMap.compRightAlgHom ℝ ℝ (restreindre P))
  have hA : A.SeparatesPoints := by
    intro X Y hXY
    by_contra! H
    refine hXY (Prod.ext (funext fun l => Subtype.ext (ti_coord_inj fun i => ?_)) (funext fun x => Subtype.ext (ti_coord_inj fun i => ?_)))
    · let c : C(ChampP P, ℝ) := ⟨fun X => coord (X.1 l : HH) i, (coord_continue i).comp (continuous_subtype_val.comp ((continuous_apply l).comp continuous_fst))⟩
      have hc : c ∈ A := (ep_gen_lien l.2 i : coordLienZ (l.1, i) ∈ polyZ P)
      exact H c ⟨c, hc, rfl⟩
    · let c : C(ChampP P, ℝ) := ⟨fun X => coord (X.2 x : HH) i, (coord_continue i).comp (continuous_subtype_val.comp ((continuous_apply x).comp continuous_snd))⟩
      have hc : c ∈ A := (ep_gen_site x.2 i : coordSiteZ (x.1, i) ∈ polyZ P)
      exact H c ⟨c, hc, rfl⟩
  have hdense : Dense (A : Set C(ChampP P, ℝ)) := by
    have h := ContinuousMap.subalgebra_topologicalClosure_eq_top_of_separatesPoints A hA
    rw [dense_iff_closure_eq, ← Subalgebra.topologicalClosure_coe, h]
    rfl
  have : TopologicalSpace.MetrizableSpace (ChampP P) := TopologicalSpace.metrizableSpace_of_t3_secondCountable _
  have : TopologicalSpace.PseudoMetrizableSpace (ChampP P) := inferInstance
  have : (μ.map (restreindre P)).WeaklyRegular := Measure.WeaklyRegular.of_pseudoMetrizableSpace_of_isFiniteMeasure _
  have h1 : Dense ((ContinuousMap.toLp 2 (μ.map (restreindre P)) ℝ : C(ChampP P, ℝ) →L[ℝ] Lp ℝ 2 (μ.map (restreindre P))) '' (A : Set C(ChampP P, ℝ))) :=
    (ContinuousMap.toLp_denseRange ℝ (μ.map (restreindre P)) ℝ (by norm_num : (2 : ℝ≥0∞) ≠ ⊤)).dense_image (ContinuousMap.toLp 2 (μ.map (restreindre P)) ℝ).continuous hdense
  -- composer avec la restriction : une isométrie de `L²` de la région dans `L²(μ)`
  have hU : Continuous (Lp.compMeasurePreserving (E := ℝ) (p := 2) (restreindre P) hρ) := (Lp.isometry_compMeasurePreserving hρ).continuous
  have e2 : ∀ p : C(ChampP P, ℝ), Lp.compMeasurePreserving (restreindre P) hρ (ContinuousMap.toLp 2 (μ.map (restreindre P)) ℝ p) = classe μ (p.comp (restreindre P)) := by
    intro p
    refine Lp.ext ?_
    have h1 := Lp.coeFn_compMeasurePreserving (ContinuousMap.toLp 2 (μ.map (restreindre P)) ℝ p) hρ
    have h2 := hρ.quasiMeasurePreserving.ae_eq_comp (ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℝ) (μ.map (restreindre P)) p)
    have h3 := ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℝ) μ (p.comp (restreindre P))
    exact h1.trans (h2.trans h3.symm)
  have h2 : hF.toLp (f ∘ restreindre P) ∈ Lp.compMeasurePreserving (restreindre P) hρ ''
      closure ((ContinuousMap.toLp 2 (μ.map (restreindre P)) ℝ : C(ChampP P, ℝ) →L[ℝ] Lp ℝ 2 (μ.map (restreindre P))) '' (A : Set C(ChampP P, ℝ))) :=
    ⟨hf2.toLp f, h1 _, rfl⟩
  refine closure_mono ?_ (image_closure_subset_closure_image hU h2)
  rintro _ ⟨_, ⟨p, hp, rfl⟩, rfl⟩
  exact ⟨p.comp (restreindre P), hp, (e2 p).symm⟩

/-- **Partie impaire** : une fonction impaire est limite de polynômes impairs de la même région. -/
theorem ep_dense_impaire (hJ : MeasurePreserving JZ μ μ) (P : Set (SiteZ d)) {F : ChampZ d → ℝ} (hF : MemLp F 2 μ) (hFm : Measurable[tribu P] F)
    (hodd : ∀ᵐ ω ∂μ, F (JZ ω) = -F ω) : hF.toLp F ∈ closure (classe μ '' {p | p ∈ polyZ P ∧ ∀ ω, p (JZ ω) = -p ω}) := by
  let U : Lp ℝ 2 μ →+ Lp ℝ 2 μ := Lp.compMeasurePreserving JZ hJ
  have hU : Continuous U := (Lp.isometry_compMeasurePreserving hJ).continuous
  let Q : Lp ℝ 2 μ → Lp ℝ 2 μ := fun g => (1 / 2 : ℝ) • (g - U g)
  have hQ : Continuous Q := (continuous_id.sub hU).const_smul (1 / 2 : ℝ)
  have e1 : Q (hF.toLp F) = hF.toLp F := by
    have h : U (hF.toLp F) = -hF.toLp F := by
      refine Lp.ext ?_
      have h1 := Lp.coeFn_compMeasurePreserving (hF.toLp F) hJ
      have h2 := hJ.quasiMeasurePreserving.ae_eq_comp hF.coeFn_toLp
      filter_upwards [h1, h2, hodd, hF.coeFn_toLp, Lp.coeFn_neg (hF.toLp F)] with ω h1 h2 h3 h4 h5
      rw [h5, Pi.neg_apply, h4, ← h3]
      exact h1.trans h2
    change (1 / 2 : ℝ) • (hF.toLp F - U (hF.toLp F)) = _
    rw [h, sub_neg_eq_add, ← two_smul ℝ, smul_smul]
    norm_num
  have e2 : ∀ p : C(ChampZ d, ℝ), Q (classe μ p) = classe μ ((1 / 2 : ℝ) • (p - p.comp JZc)) := by
    intro p
    have h : U (classe μ p) = classe μ (p.comp JZc) := by
      refine Lp.ext ?_
      have h1 := Lp.coeFn_compMeasurePreserving (classe μ p) hJ
      have h2 := hJ.quasiMeasurePreserving.ae_eq_comp (ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℝ) μ p)
      have h3 := ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℝ) μ (p.comp JZc)
      exact h1.trans (h2.trans h3.symm)
    change (1 / 2 : ℝ) • (classe μ p - U (classe μ p)) = (ContinuousMap.toLp 2 μ ℝ : C(ChampZ d, ℝ) →L[ℝ] Lp ℝ 2 μ) ((1 / 2 : ℝ) • (p - p.comp JZc))
    rw [h, map_smul, map_sub]
  have h1 := image_closure_subset_closure_image hQ ⟨_, ep_dense P hF hFm, e1⟩
  refine closure_mono ?_ h1
  rintro _ ⟨_, ⟨p, hp, rfl⟩, rfl⟩
  refine ⟨(1 / 2 : ℝ) • (p - p.comp JZc), ⟨(polyZ P).smul_mem (sub_mem hp (polyZ_JZ hp)) _, fun ω => ?_⟩, (e2 p).symm⟩
  change 1 / 2 * (p (JZ ω) - p (JZ (JZ ω))) = -(1 / 2 * (p ω - p (JZ ω)))
  rw [JZ_JZ]
  ring

end Densite

/-- Une borne bilinéaire passe aux adhérences. -/
theorem ep_prolonge {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {S T : Set E} {K : ℝ} (h : ∀ p ∈ S, ∀ q ∈ T, |inner ℝ p q| ≤ K * ‖p‖ * ‖q‖)
    {f g : E} (hf : f ∈ closure S) (hg : g ∈ closure T) : |inner ℝ f g| ≤ K * ‖f‖ * ‖g‖ := by
  have hc : IsClosed {x : E × E | |inner ℝ x.1 x.2| ≤ K * ‖x.1‖ * ‖x.2‖} := isClosed_le (by fun_prop) (by fun_prop)
  have h1 : S ×ˢ T ⊆ {x : E × E | |inner ℝ x.1 x.2| ≤ K * ‖x.1‖ * ‖x.2‖} := fun x hx => h _ hx.1 _ hx.2
  have h2 : (f, g) ∈ closure (S ×ˢ T) := by
    rw [closure_prod_eq]
    exact ⟨hf, hg⟩
  exact hc.closure_subset_iff.2 h1 h2

/-! ## 2. La forme de réflexion -/

section Forme
variable {μ : Measure (ChampZ d)}

theorem ep_mp_integrale {T : ChampZ d → ChampZ d} (hT : MeasurePreserving T μ μ) {F : ChampZ d → ℝ} (hF : Continuous F) : ∫ ω, F (T ω) ∂μ = ∫ ω, F ω ∂μ := by
  conv_rhs => rw [← hT.map_eq]
  rw [integral_map hT.measurable.aemeasurable hF.aestronglyMeasurable]

variable (μ) in
/-- La forme de réflexion : `∫ p(θω) q(ω) dμ`. -/
def formeR (j : Fin d) (p q : C(ChampZ d, ℝ)) : ℝ := ∫ ω, p (theta j ω) * q ω ∂μ

theorem formeR_symm {j : Fin d} (hθ : MeasurePreserving (theta j) μ μ) (p q : C(ChampZ d, ℝ)) : formeR μ j p q = formeR μ j q p := by
  have h := ep_mp_integrale hθ (F := fun ω => p (theta j ω) * q ω) ((p.continuous.comp (theta_continue j)).mul q.continuous)
  simp only [theta_theta] at h
  unfold formeR
  rw [← h]
  exact integral_congr_ae (ae_of_all _ fun ω => mul_comm _ _)

theorem formeR_combinaison [IsFiniteMeasure μ] {j : Fin d} (hθ : MeasurePreserving (theta j) μ μ) (p q : C(ChampZ d, ℝ)) (s : ℝ) :
    formeR μ j (p + s • q) (p + s • q) = formeR μ j q q * (s * s) + 2 * formeR μ j p q * s + formeR μ j p p := by
  have i : ∀ p q : C(ChampZ d, ℝ), Integrable (fun ω => p (theta j ω) * q ω) μ := fun p q => lec_integrable ((p.continuous.comp (theta_continue j)).mul q.continuous)
  have e : ∀ ω, (p + s • q) (theta j ω) * (p + s • q) ω
      = p (theta j ω) * p ω + s * (p (theta j ω) * q ω) + (s * (q (theta j ω) * p ω) + s * s * (q (theta j ω) * q ω)) := by
    intro ω
    simp only [ContinuousMap.add_apply, ContinuousMap.smul_apply, smul_eq_mul]
    ring
  have i1 : Integrable (fun ω => p (theta j ω) * p ω + s * (p (theta j ω) * q ω)) μ := (i p p).add ((i p q).const_mul s)
  have i2 : Integrable (fun ω => s * (q (theta j ω) * p ω) + s * s * (q (theta j ω) * q ω)) μ := ((i q p).const_mul s).add ((i q q).const_mul (s * s))
  have h : formeR μ j (p + s • q) (p + s • q) = formeR μ j p p + s * formeR μ j p q + (s * formeR μ j q p + s * s * formeR μ j q q) := by
    unfold formeR
    simp_rw [e]
    rw [integral_add i1 i2, integral_add (i p p) ((i p q).const_mul s),
      integral_add ((i q p).const_mul s) ((i q q).const_mul (s * s)), integral_const_mul, integral_const_mul, integral_const_mul]
  rw [h, formeR_symm hθ q p]
  ring

/-- Cauchy–Schwarz pour la forme de réflexion, positive sur un sous-espace. -/
theorem formeR_sq [IsFiniteMeasure μ] {j : Fin d} (hθ : MeasurePreserving (theta j) μ μ) {V : Subalgebra ℝ C(ChampZ d, ℝ)} (hV : ∀ p ∈ V, 0 ≤ formeR μ j p p)
    {p q : C(ChampZ d, ℝ)} (hp : p ∈ V) (hq : q ∈ V) : formeR μ j p q ^ 2 ≤ formeR μ j p p * formeR μ j q q := by
  have h := discrim_le_zero (a := formeR μ j q q) (b := 2 * formeR μ j p q) (c := formeR μ j p p) fun s => by
    rw [← formeR_combinaison hθ p q s]
    exact hV _ (add_mem hp (V.smul_mem hq s))
  unfold discrim at h
  nlinarith

theorem formeR_le [IsFiniteMeasure μ] {j : Fin d} (hθ : MeasurePreserving (theta j) μ μ) (p : C(ChampZ d, ℝ)) : formeR μ j p p ≤ ∫ ω, p ω ^ 2 ∂μ := by
  have i1 : Integrable (fun ω => p (theta j ω) ^ 2) μ := lec_integrable ((p.continuous.comp (theta_continue j)).pow 2)
  have i2 : Integrable (fun ω => p ω ^ 2) μ := lec_integrable (p.continuous.pow 2)
  have h := ep_mp_integrale hθ (F := fun ω => p ω ^ 2) (p.continuous.pow 2)
  calc formeR μ j p p ≤ ∫ ω, (1 / 2 * p (theta j ω) ^ 2 + 1 / 2 * p ω ^ 2) ∂μ := by
        refine integral_mono (lec_integrable ((p.continuous.comp (theta_continue j)).mul p.continuous)) ((i1.const_mul _).add (i2.const_mul _)) fun ω => ?_
        beta_reduce
        nlinarith [sq_nonneg (p (theta j ω) - p ω)]
    _ = ∫ ω, p ω ^ 2 ∂μ := by
        rw [integral_add (i1.const_mul _) (i2.const_mul _), integral_const_mul, integral_const_mul, h]
        ring

end Forme

/-! ## 3. Racine -/

/-- `a_k² ≤ a_0 a_{2k}` et `a_k ≤ C r^k` donnent `a_k ≤ a_0 r^k` : on itère, `(a_k/(a_0 r^k))^{2^i} ≤ C/a_0` pour tout `i`. -/
theorem ep_racine {a : ℕ → ℝ} (h0 : ∀ k, 0 ≤ a k) (h1 : ∀ k, a k ^ 2 ≤ a 0 * a (2 * k)) {C r : ℝ} (hr : 0 < r) (h2 : ∀ k, 1 ≤ k → a k ≤ C * r ^ k) (k : ℕ) :
    a k ≤ a 0 * r ^ k := by
  rcases Nat.eq_zero_or_pos k with rfl | hk
  · rw [pow_zero, mul_one]
  rcases (h0 0).eq_or_lt with h | ha
  · have h3 := h1 k
    rw [← h, zero_mul] at h3
    rw [← h, zero_mul]
    nlinarith [sq_nonneg (a k)]
  let b : ℕ → ℝ := fun m => a m / (a 0 * r ^ m)
  have hb0 : ∀ m, 0 ≤ b m := fun m => div_nonneg (h0 m) (mul_pos ha (pow_pos hr m)).le
  have hb1 : ∀ m, b m ^ 2 ≤ b (2 * m) := by
    intro m
    have hp : 0 < a 0 * r ^ m := mul_pos ha (pow_pos hr m)
    have hp2 : 0 < a 0 * r ^ (2 * m) := mul_pos ha (pow_pos hr _)
    change (a m / (a 0 * r ^ m)) ^ 2 ≤ a (2 * m) / (a 0 * r ^ (2 * m))
    rw [div_pow, div_le_div_iff₀ (pow_pos hp 2) hp2]
    calc a m ^ 2 * (a 0 * r ^ (2 * m)) ≤ a 0 * a (2 * m) * (a 0 * r ^ (2 * m)) := mul_le_mul_of_nonneg_right (h1 m) hp2.le
      _ = a (2 * m) * (a 0 * r ^ m) ^ 2 := by rw [mul_pow, ← pow_mul, mul_comm m 2]; ring
  have hb2 : ∀ i, b k ^ 2 ^ i ≤ b (2 ^ i * k) := by
    intro i
    induction i with
    | zero => simp
    | succ i ih =>
      calc b k ^ 2 ^ (i + 1) = (b k ^ 2 ^ i) ^ 2 := by rw [← pow_mul, pow_succ]
        _ ≤ b (2 ^ i * k) ^ 2 := pow_le_pow_left₀ (pow_nonneg (hb0 k) _) ih 2
        _ ≤ b (2 * (2 ^ i * k)) := hb1 _
        _ = b (2 ^ (i + 1) * k) := by rw [pow_succ]; congr 1; ring
  have hb3 : ∀ m, 1 ≤ m → b m ≤ C / a 0 := by
    intro m hm
    change a m / (a 0 * r ^ m) ≤ C / a 0
    rw [div_le_div_iff₀ (mul_pos ha (pow_pos hr m)) ha]
    calc a m * a 0 ≤ C * r ^ m * a 0 := mul_le_mul_of_nonneg_right (h2 m hm) ha.le
      _ = C * (a 0 * r ^ m) := by ring
  have hle : b k ≤ 1 := by
    by_contra! hlt
    obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (C / a 0) hlt
    have h3 : b k ^ n ≤ b k ^ 2 ^ n := pow_le_pow_right₀ hlt.le (Nat.lt_two_pow_self).le
    have h4 := hb2 n
    have h5 := hb3 (2 ^ n * k) (Nat.mul_pos (pow_pos two_pos n) hk)
    linarith
  exact (div_le_one (mul_pos ha (pow_pos hr k))).1 hle

/-! ## 4. La borne pour les polynômes -/

section Borne
variable {β : ℝ} {μ : Measure (ChampZ d)}

theorem LimitePeriodique.formeR_nonneg (hβ : 0 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) {p : C(ChampZ d, ℝ)} (hp : p ∈ polyZ {x : SiteZ d | 0 ≤ x j}) :
    0 ≤ formeR μ j p p := by
  obtain ⟨R, hR⟩ := polyZ_hauteur j hp
  exact hμ.positive hβ j p.continuous (polyZ_lit hR)

theorem ep_monte_poly (j : Fin d) {q : C(ChampZ d, ℝ)} (hq : q ∈ polyZ {x : SiteZ d | 0 ≤ x j}) (k : ℕ) :
    q.comp (decalec (Pi.single j (k : ℤ))) ∈ polyZ {x : SiteZ d | 0 ≤ x j} := by
  refine polyZ_decale _ (fun x hx => ?_) hq
  change 0 ≤ x j + (Pi.single j (k : ℤ) : SiteZ d) j
  rw [Pi.single_eq_same]
  have : (0 : ℤ) ≤ x j := hx
  omega

/-- **Le carré de réflexion d'un polynôme impair remonté de `k`** : au plus `e^{-2kκ/β}` fois sa norme au carré, sans constante. -/
theorem ep_carre (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) {q : C(ChampZ d, ℝ)} (hq : q ∈ polyZ {x : SiteZ d | 0 ≤ x j})
    (hqo : ∀ ω, q (JZ ω) = -q ω) (k : ℕ) :
    formeR μ j (q.comp (decalec (Pi.single j (k : ℤ)))) (q.comp (decalec (Pi.single j (k : ℤ)))) ≤ (∫ ω, q ω ^ 2 ∂μ) * Real.exp (-(2 * kappa d / β)) ^ k := by
  have := hμ.proba
  have hβ0 : 0 ≤ β := zero_le_one.trans hβ
  have hθ := hμ.mp_theta j
  let a : ℕ → ℝ := fun k => formeR μ j (q.comp (decalec (Pi.single j (k : ℤ)))) (q.comp (decalec (Pi.single j (k : ℤ))))
  -- par translation, `a_k = (q, q remonté de 2k)`
  have ha : ∀ k : ℕ, a k = formeR μ j q (q.comp (decalec (Pi.single j ((2 * k : ℕ) : ℤ)))) := by
    intro k
    have h := ep_mp_integrale (hμ.mp_decale (Pi.single j (k : ℤ))) (F := fun ω => q (monte j (k : ℤ) (theta j ω)) * q (monte j (k : ℤ) ω))
      ((q.continuous.comp ((decale_continue _).comp (theta_continue j))).mul (q.continuous.comp (decale_continue _)))
    change ∫ ω, q (monte j (k : ℤ) (theta j ω)) * q (monte j (k : ℤ) ω) ∂μ = ∫ ω, q (theta j ω) * q (monte j ((2 * k : ℕ) : ℤ) ω) ∂μ
    rw [← h]
    refine integral_congr_ae (ae_of_all _ fun ω => ?_)
    change q (monte j (k : ℤ) (theta j (monte j (k : ℤ) ω))) * q (monte j (k : ℤ) (monte j (k : ℤ) ω)) = _
    rw [theta_monte, monte_monte, monte_monte, add_neg_cancel, monte_zero]
    congr 3
    push_cast
    ring
  have h0 : ∀ k, 0 ≤ a k := fun k => hμ.formeR_nonneg hβ0 j (ep_monte_poly j hq k)
  have hq0 : q.comp (decalec (Pi.single j ((0 : ℕ) : ℤ))) = q := by
    ext ω
    change q (monte j ((0 : ℕ) : ℤ) ω) = q ω
    rw [Nat.cast_zero, monte_zero]
  have h1 : ∀ k, a k ^ 2 ≤ a 0 * a (2 * k) := by
    intro k
    have h := formeR_sq hθ (fun p hp => hμ.formeR_nonneg hβ0 j hp) hq (ep_monte_poly j hq (2 * k))
    rw [← ha k] at h
    have e : a 0 = formeR μ j q q := by simp only [a, hq0]
    rw [e]
    exact h
  -- décroissance avec une constante quelconque
  have hF : q.comp (thetac j) ∈ polyZ {x : SiteZ d | x j ≤ 0} := by
    refine polyZ_theta j (fun x hx => ?_) hq
    change Function.update x j (-x j) j ≤ 0
    rw [Function.update_self]
    have : (0 : ℤ) ≤ x j := hx
    omega
  have hFo : ∀ ω, (q.comp (thetac j)) (JZ ω) = -(q.comp (thetac j)) ω := fun ω => hqo (theta j ω)
  obtain ⟨C, hC⟩ := ep_dec_poly hd hβ hμ j hF hq hFo hqo
  have h2 : ∀ k, 1 ≤ k → a k ≤ C * Real.exp (-(2 * kappa d / β)) ^ k := by
    intro k hk
    have h := (le_abs_self _).trans (hC (2 * k) (by omega))
    rw [ha k]
    refine h.trans_eq ?_
    rw [← Real.exp_nat_mul]
    congr 2
    push_cast
    ring
  have h3 := ep_racine h0 h1 (Real.exp_pos _) h2 k
  refine h3.trans (mul_le_mul_of_nonneg_right ?_ (pow_nonneg (Real.exp_pos _).le k))
  have e : a 0 = formeR μ j q q := by simp only [a, hq0]
  rw [e]
  exact formeR_le hθ q

/-- La norme `L²` de la classe d'une fonction continue. -/
theorem ep_classe_norme [IsProbabilityMeasure μ] (p : C(ChampZ d, ℝ)) : ‖classe μ p‖ ^ 2 = ∫ ω, p ω ^ 2 ∂μ := by
  rw [← real_inner_self_eq_norm_sq, ContinuousMap.inner_toLp]
  refine integral_congr_ae (ae_of_all _ fun ω => ?_)
  beta_reduce
  rw [conj_trivial, sq]

theorem ep_classe_inner [IsProbabilityMeasure μ] (p q : C(ChampZ d, ℝ)) : inner ℝ (classe μ p) (classe μ q) = ∫ ω, p ω * q ω ∂μ := by
  rw [ContinuousMap.inner_toLp]
  refine integral_congr_ae (ae_of_all _ fun ω => ?_)
  beta_reduce
  rw [conj_trivial, mul_comm]

/-- La borne quand le polynôme du haut est impair. -/
theorem ep_poly_haut (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) (t : ℕ) {p q : C(ChampZ d, ℝ)} (hp : p ∈ polyZ {x : SiteZ d | x j ≤ 0})
    (hq : q ∈ polyZ {x : SiteZ d | (t : ℤ) ≤ x j}) (hqo : ∀ ω, q (JZ ω) = -q ω) :
    (∫ ω, p ω * q ω ∂μ) ^ 2 ≤ (∫ ω, p ω ^ 2 ∂μ) * ((∫ ω, q ω ^ 2 ∂μ) * Real.exp (-(2 * kappa d / β)) ^ t) := by
  have := hμ.proba
  have hβ0 : 0 ≤ β := zero_le_one.trans hβ
  have hθ := hμ.mp_theta j
  -- `q` est le remonté de `t` de `q₀`, qui lit les hauteurs `≥ 0` ; `p` est le réfléchi de `p₀`
  let q₀ : C(ChampZ d, ℝ) := q.comp (decalec (Pi.single j (-(t : ℤ))))
  have hq₀ : q₀ ∈ polyZ {x : SiteZ d | 0 ≤ x j} := by
    refine polyZ_decale _ (fun x hx => ?_) hq
    change 0 ≤ x j + (Pi.single j (-(t : ℤ)) : SiteZ d) j
    rw [Pi.single_eq_same]
    have : (t : ℤ) ≤ x j := hx
    omega
  have hq₀o : ∀ ω, q₀ (JZ ω) = -q₀ ω := fun ω => hqo (decale _ ω)
  have e1 : q₀.comp (decalec (Pi.single j (t : ℤ))) = q := by
    ext ω
    change q (monte j (-(t : ℤ)) (monte j (t : ℤ) ω)) = q ω
    rw [monte_monte, neg_add_cancel, monte_zero]
  have e2 : ∫ ω, q₀ ω ^ 2 ∂μ = ∫ ω, q ω ^ 2 ∂μ := ep_mp_integrale (hμ.mp_decale _) (F := fun ω => q ω ^ 2) (q.continuous.pow 2)
  let p₀ : C(ChampZ d, ℝ) := p.comp (thetac j)
  have hp₀ : p₀ ∈ polyZ {x : SiteZ d | 0 ≤ x j} := by
    refine polyZ_theta j (fun x hx => ?_) hp
    change 0 ≤ Function.update x j (-x j) j
    rw [Function.update_self]
    have : x j ≤ (0 : ℤ) := hx
    omega
  have e3 : ∫ ω, p₀ ω ^ 2 ∂μ = ∫ ω, p ω ^ 2 ∂μ := ep_mp_integrale hθ (F := fun ω => p ω ^ 2) (p.continuous.pow 2)
  have e4 : ∫ ω, p ω * q ω ∂μ = formeR μ j p₀ q := by
    unfold formeR
    refine integral_congr_ae (ae_of_all _ fun ω => ?_)
    change p ω * q ω = p (theta j (theta j ω)) * q ω
    rw [theta_theta]
  have h1 := ep_carre hd hβ hμ j hq₀ hq₀o t
  rw [e1, e2] at h1
  have hq' : q ∈ polyZ {x : SiteZ d | 0 ≤ x j} := polyZ_mono (fun x hx => le_trans (Int.natCast_nonneg t) hx) hq
  have h2 := formeR_sq hθ (fun p hp => hμ.formeR_nonneg hβ0 j hp) hp₀ hq'
  have h3 := formeR_le hθ p₀
  rw [e3] at h3
  rw [e4]
  exact h2.trans (mul_le_mul h3 h1 (hμ.formeR_nonneg hβ0 j hq') (integral_nonneg fun ω => sq_nonneg _))

/-- **La borne de (D) pour les polynômes**, l'un des deux étant impair. -/
theorem ep_poly_borne [IsProbabilityMeasure μ] (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) (t : ℕ) {p q : C(ChampZ d, ℝ)}
    (hp : p ∈ polyZ {x : SiteZ d | x j ≤ 0}) (hq : q ∈ polyZ {x : SiteZ d | (t : ℤ) ≤ x j}) (hodd : (∀ ω, p (JZ ω) = -p ω) ∨ ∀ ω, q (JZ ω) = -q ω) :
    |inner ℝ (classe μ p) (classe μ q)| ≤ Real.exp (-(kappa d * t / β)) * ‖classe μ p‖ * ‖classe μ q‖ := by
  have hJ := hμ.mp_JZ
  -- en termes d'intégrales
  have key : (∫ ω, p ω * q ω ∂μ) ^ 2 ≤ (∫ ω, p ω ^ 2 ∂μ) * ((∫ ω, q ω ^ 2 ∂μ) * Real.exp (-(2 * kappa d / β)) ^ t) := by
    rcases hodd with hpo | hqo
    · -- remplacer `q` par sa partie impaire
      let r : C(ChampZ d, ℝ) := (1 / 2 : ℝ) • (q - q.comp JZc)
      have hr : r ∈ polyZ {x : SiteZ d | (t : ℤ) ≤ x j} := Subalgebra.smul_mem _ (sub_mem hq (polyZ_JZ hq)) _
      have hro : ∀ ω, r (JZ ω) = -r ω := fun ω => by
        change 1 / 2 * (q (JZ ω) - q (JZ (JZ ω))) = -(1 / 2 * (q ω - q (JZ ω)))
        rw [JZ_JZ]
        ring
      have h := ep_poly_haut hd hβ hμ j t hp hr hro
      have i1 : Integrable (fun ω => p ω * q ω) μ := lec_integrable (p.continuous.mul q.continuous)
      have i2 : Integrable (fun ω => p ω * q (JZ ω)) μ := lec_integrable (p.continuous.mul (q.continuous.comp JZ_continue))
      have i3 : Integrable (fun ω => q ω ^ 2) μ := lec_integrable (q.continuous.pow 2)
      have i4 : Integrable (fun ω => q (JZ ω) ^ 2) μ := lec_integrable ((q.continuous.comp JZ_continue).pow 2)
      have e1 : ∫ ω, p ω * q (JZ ω) ∂μ = -∫ ω, p ω * q ω ∂μ := by
        have h1 := ep_mp_integrale hJ (F := fun ω => p ω * q (JZ ω)) (p.continuous.mul (q.continuous.comp JZ_continue))
        rw [← h1, ← integral_neg]
        refine integral_congr_ae (ae_of_all _ fun ω => ?_)
        beta_reduce
        rw [JZ_JZ, hpo]
        ring
      have e2 : ∫ ω, p ω * r ω ∂μ = ∫ ω, p ω * q ω ∂μ := by
        have h1 : ∀ ω, p ω * r ω = 1 / 2 * (p ω * q ω) - 1 / 2 * (p ω * q (JZ ω)) := fun ω => by
          change p ω * (1 / 2 * (q ω - q (JZ ω))) = _
          ring
        simp_rw [h1]
        rw [integral_sub (i1.const_mul _) (i2.const_mul _), integral_const_mul, integral_const_mul, e1]
        ring
      have e3 : ∫ ω, r ω ^ 2 ∂μ ≤ ∫ ω, q ω ^ 2 ∂μ := by
        have h1 := ep_mp_integrale hJ (F := fun ω => q ω ^ 2) (q.continuous.pow 2)
        calc ∫ ω, r ω ^ 2 ∂μ ≤ ∫ ω, (1 / 2 * q ω ^ 2 + 1 / 2 * q (JZ ω) ^ 2) ∂μ := by
              refine integral_mono (lec_integrable (r.continuous.pow 2)) ((i3.const_mul _).add (i4.const_mul _)) fun ω => ?_
              change (1 / 2 * (q ω - q (JZ ω))) ^ 2 ≤ 1 / 2 * q ω ^ 2 + 1 / 2 * q (JZ ω) ^ 2
              nlinarith [sq_nonneg (q ω + q (JZ ω))]
          _ = ∫ ω, q ω ^ 2 ∂μ := by
              rw [integral_add (i3.const_mul _) (i4.const_mul _), integral_const_mul, integral_const_mul, h1]
              ring
      rw [e2] at h
      exact h.trans (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right e3 (pow_nonneg (Real.exp_pos _).le t)) (integral_nonneg fun ω => sq_nonneg _))
    · exact ep_poly_haut hd hβ hμ j t hp hq hqo
  rw [ep_classe_inner]
  rw [← ep_classe_norme, ← ep_classe_norme] at key
  refine abs_le_of_sq_le_sq (key.trans_eq ?_) (by positivity)
  have e : Real.exp (-(2 * kappa d / β)) ^ t = Real.exp (-(kappa d * t / β)) ^ 2 := by
    rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  rw [e]
  ring

end Borne

end Ecran
