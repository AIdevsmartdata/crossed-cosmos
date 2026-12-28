/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Integration by parts on SU(2) and the measures m_r that count visits.
Part 2 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Model
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}
/-! ## 2. Intégration par parties et mesures des visites (lemmes 1 et 2) -/

/-- Les quaternions `i`, `j`, `k`. -/
def im : Fin 3 → HH := ![⟨0, 1, 0, 0⟩, ⟨0, 0, 1, 0⟩, ⟨0, 0, 0, 1⟩]

/-- `haar` est invariante à gauche (comme `haar_gauche_inv`, Haar3.lean [H], 17930, Apache-2.0). -/
theorem g1_haar_gauche : haar.IsMulLeftInvariant := by
  have : haar.IsHaarMeasure := by unfold haar; infer_instance
  infer_instance

/-- Une fonction continue sur SU(2) est intégrable (comme `DamierSU2.UnSpin.int`, SmallBoxSU2D4.lean [S], Apache-2.0). -/
theorem g1_integrable {f : SU2 → ℝ} (hf : Continuous f) : Integrable f haar :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- Un quaternion de norme 1 est unitaire. -/
theorem g1_unitaire {q : HH} (hq : ‖q‖ = 1) : q ∈ unitary HH := by
  have h : Quaternion.normSq q = 1 := by rw [Quaternion.normSq_eq_norm_mul_self, hq, one_mul]
  rw [Unitary.mem_iff, Quaternion.self_mul_star, Quaternion.star_mul_self, h]
  exact ⟨Quaternion.coe_one, Quaternion.coe_one⟩

/-- `e^{t n}` est unitaire quand `n` est imaginaire. -/
theorem g1_exp_unitaire (n : HH) (hn : n.re = 0) (t : ℝ) : NormedSpace.exp (t • n) ∈ unitary HH := by
  apply g1_unitaire
  have h0 : (t • n).re = 0 := by rw [Quaternion.re_smul, hn, smul_zero]
  rw [Quaternion.norm_exp, h0, NormedSpace.exp_zero, norm_one]

/-- Dérivation sous l'intégrale de Haar, le long d'un paramètre réel. Même preuve que `DamierSU2.UnSpin.derive`
(SmallBoxSU2D4.lean [S], 31437, Apache-2.0), en un point quelconque. -/
theorem g1_derive_integrale (F F' : ℝ → SU2 → ℝ) (hF : ∀ t, Continuous (F t))
    (hF' : Continuous fun p : ℝ × SU2 => F' p.1 p.2) (hd : ∀ u t, HasDerivAt (fun s => F s u) (F' t u) t) (t : ℝ) :
    HasDerivAt (fun s => ∫ u, F s u ∂haar) (∫ u, F' t u ∂haar) t := by
  obtain ⟨C, hC⟩ := ((isCompact_Icc (a := t - 1) (b := t + 1)).prod
    (isCompact_univ (X := SU2))).exists_bound_of_continuousOn hF'.continuousOn
  have hv : Set.Icc (t - 1) (t + 1) ∈ 𝓝 t := Icc_mem_nhds (by linarith) (by linarith)
  have hF't : Continuous (F' t) := hF'.comp (continuous_const.prodMk continuous_id)
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := haar) (F := F) (F' := F') (bound := fun _ => C) hv
    (Eventually.of_forall fun s => (hF s).aestronglyMeasurable) (g1_integrable (hF t)) hF't.aestronglyMeasurable
    (ae_of_all _ fun u s hs => hC (s, u) ⟨hs, Set.mem_univ _⟩) (integrable_const C)
    (ae_of_all _ fun u s _ => hd u s)).2

/-- **Lemme 1.** Dériver `∫ G(e^{θn} u) du`, constant en `θ`. Modèle : `DamierSU2.UnSpin.derive` et `shift` (SmallBoxSU2D4.lean [S], 31437 et 31417). -/
theorem haar_ipp (n : HH) (hn : n.re = 0) (G : HH → ℝ) (hG : ContDiff ℝ 1 G) :
    ∫ u : SU2, fderiv ℝ G (u : HH) (n * u) ∂haar = 0 := by
  have := g1_haar_gauche
  let g : ℝ → HH := fun t => NormedSpace.exp (t • n)
  have hdg : ∀ t, HasDerivAt g (n * g t) t := fun t => hasDerivAt_exp_smul_const' n t
  have hcg : Continuous g := continuous_iff_continuousAt.2 fun t => (hdg t).continuousAt
  have hg0 : g 0 = 1 := by simp only [g, zero_smul, NormedSpace.exp_zero]
  let F : ℝ → SU2 → ℝ := fun t u => G (g t * (u : HH))
  let F' : ℝ → SU2 → ℝ := fun t u => fderiv ℝ G (g t * (u : HH)) (n * g t * (u : HH))
  -- l'intégrale ne dépend pas de `t`
  have hconst : (fun t => ∫ u, F t u ∂haar) = fun _ => ∫ u : SU2, G (u : HH) ∂haar := by
    funext t
    exact integral_mul_left_eq_self (fun u : SU2 => G (u : HH)) (⟨g t, g1_exp_unitaire n hn t⟩ : SU2)
  -- la dérivée ponctuelle
  have hd : ∀ (u : SU2) t, HasDerivAt (fun s => F s u) (F' t u) t := fun u t =>
    ((hG.differentiable one_ne_zero (g t * (u : HH))).hasFDerivAt).comp_hasDerivAt t ((hdg t).mul_const (u : HH))
  have hF : ∀ t, Continuous (F t) := fun t => hG.continuous.comp (continuous_const.mul continuous_subtype_val)
  have hF' : Continuous fun p : ℝ × SU2 => F' p.1 p.2 := by
    have h1 : Continuous fun p : ℝ × SU2 => g p.1 * (p.2 : HH) :=
      (hcg.comp continuous_fst).mul (continuous_subtype_val.comp continuous_snd)
    have h2 : Continuous fun p : ℝ × SU2 => n * g p.1 * (p.2 : HH) :=
      (continuous_const.mul (hcg.comp continuous_fst)).mul (continuous_subtype_val.comp continuous_snd)
    exact ((hG.continuous_fderiv one_ne_zero).comp h1).clm_apply h2
  have h := g1_derive_integrale F F' hF hF' hd 0
  rw [hconst] at h
  have h0 : ∫ u, F' 0 u ∂haar = 0 := h.unique (hasDerivAt_const (0 : ℝ) _)
  simpa only [F', hg0, one_mul, mul_one] using h0

/-- Équation (2) : `ext` puis `ring`. -/
theorem repere (q e : HH) : ∑ n, inner ℝ e (im n * q) • (im n * q) = ‖q‖ ^ 2 • e - inner ℝ e q • q := by
  have hq : ‖q‖ ^ 2 = q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 := by
    rw [pow_two, ← Quaternion.normSq_eq_norm_mul_self, Quaternion.normSq_def']
  rw [Fin.sum_univ_three, hq]
  ext <;>
    simp only [im, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons,
      Quaternion.inner_def, Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul,
      Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star, Quaternion.re_add, Quaternion.imI_add,
      Quaternion.imJ_add, Quaternion.imK_add, Quaternion.re_sub, Quaternion.imI_sub, Quaternion.imJ_sub, Quaternion.imK_sub,
      Quaternion.re_smul, Quaternion.imI_smul, Quaternion.imJ_smul, Quaternion.imK_smul, smul_eq_mul] <;>
    ring

/-- La boule unité fermée des quaternions. -/
abbrev Boule := Metric.closedBall (0 : HH) 1
instance : MeasurableSpace Boule := borel Boule
instance : BorelSpace Boule := ⟨rfl⟩

def versBoule (u : SU2) : Boule := ⟨(u : HH), by
  rw [Metric.mem_closedBall, dist_zero_right]; exact (CStarRing.norm_coe_unitary u).le⟩

/-- Tout ce dont la suite se sert sur les mesures `m_r`. `poids_rec` est (3), `ipp` est (4). -/
structure Famille (m : ℕ → Measure Boule) : Prop where
  finie : ∀ r, IsFiniteMeasure (m r)
  non_nulle : ∀ r, m r ≠ 0
  sphere : m 0 = haar.map versBoule
  paire : ∀ r, MeasurePreserving (fun φ : Boule => -φ) (m r) (m r)
  poids_rec : ∀ r (F : Boule → ℝ), Continuous F →
    ∫ φ, (1 - ‖(φ : HH)‖ ^ 2) * F φ ∂m r = 2 * r * ∫ φ, F φ ∂m (r + 1)
  ipp : ∀ r (e : HH) (F : HH → ℝ), ContDiff ℝ 1 F →
    ∫ φ : Boule, inner ℝ e (φ : HH) * F φ ∂m r = ∫ φ : Boule, fderiv ℝ F (φ : HH) e ∂m (r + 1)

/-- Densité radiale de `m (r + 1)` sur `[0, 1]`. -/
def g1_dens (r : ℕ) (ρ : ℝ) : ℝ := 2 * ρ ^ 3 * (1 - ρ ^ 2) ^ r / (2 ^ (r + 1) * (r.factorial : ℝ))

theorem g1_dens_continue (r : ℕ) : Continuous (g1_dens r) := by
  unfold g1_dens
  fun_prop

theorem g1_dens_nonneg (r : ℕ) {ρ : ℝ} (h0 : 0 ≤ ρ) (h1 : ρ ≤ 1) : 0 ≤ g1_dens r ρ := by
  have h : 0 ≤ 1 - ρ ^ 2 := by nlinarith
  unfold g1_dens
  positivity

theorem g1_dens_pos (r : ℕ) {ρ : ℝ} (h0 : 0 < ρ) (h1 : ρ < 1) : 0 < g1_dens r ρ := by
  have h : 0 < 1 - ρ ^ 2 := by nlinarith
  unfold g1_dens
  positivity

/-- La récurrence des densités, qui donne (3). -/
theorem g1_dens_succ (r : ℕ) (ρ : ℝ) : (1 - ρ ^ 2) * g1_dens r ρ = 2 * ((r + 1 : ℕ) : ℝ) * g1_dens (r + 1) ρ := by
  have h1 : (r.factorial : ℝ) ≠ 0 := Nat.cast_ne_zero.2 r.factorial_ne_zero
  have h2 : ((r + 1 : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.2 r.succ_ne_zero
  unfold g1_dens
  rw [Nat.factorial_succ, Nat.cast_mul]
  field_simp
  ring

/-- Loi du rayon pour `m (r + 1)`. -/
def g1_rayon (r : ℕ) : Measure ℝ :=
  (volume.restrict (Set.Ioc (0 : ℝ) 1)).withDensity fun ρ => ENNReal.ofReal (g1_dens r ρ)

theorem g1_rayon_fini (r : ℕ) : IsFiniteMeasure (g1_rayon r) :=
  isFiniteMeasure_withDensity_ofReal ((g1_dens_continue r).integrableOn_Ioc).2

theorem g1_rayon_integrale (r : ℕ) (f : ℝ → ℝ) :
    ∫ ρ, f ρ ∂g1_rayon r = ∫ ρ in (0 : ℝ)..1, g1_dens r ρ * f ρ := by
  have hm : Measurable fun ρ => ENNReal.ofReal (g1_dens r ρ) := (g1_dens_continue r).measurable.ennreal_ofReal
  rw [g1_rayon, integral_withDensity_eq_integral_toReal_smul hm (ae_of_all _ fun _ => ENNReal.ofReal_lt_top),
    intervalIntegral.integral_of_le zero_le_one]
  refine setIntegral_congr_fun measurableSet_Ioc fun ρ hρ => ?_
  change (ENNReal.ofReal (g1_dens r ρ)).toReal • f ρ = g1_dens r ρ * f ρ
  rw [ENNReal.toReal_ofReal (g1_dens_nonneg r hρ.1.le hρ.2), smul_eq_mul]

/-- Coordonnées polaires `(ρ, u) ↦ ρ u`, le rayon étant ramené dans `[0, 1]`. -/
def g1_polaire (p : ℝ × SU2) : Boule := ⟨max 0 (min 1 p.1) • (p.2 : HH), by
  rw [Metric.mem_closedBall, dist_zero_right, norm_smul, CStarRing.norm_coe_unitary, mul_one, Real.norm_eq_abs,
    abs_of_nonneg (le_max_left _ _)]
  exact max_le zero_le_one (min_le_left _ _)⟩

theorem g1_polaire_continue : Continuous g1_polaire :=
  Continuous.subtype_mk ((continuous_const.max (continuous_const.min continuous_fst)).smul
    (continuous_subtype_val.comp continuous_snd)) _

theorem g1_polaire_coe {ρ : ℝ} (h0 : 0 ≤ ρ) (h1 : ρ ≤ 1) (u : SU2) : (g1_polaire (ρ, u) : HH) = ρ • (u : HH) := by
  simp only [g1_polaire, min_eq_right h1, max_eq_right h0]

theorem g1_versBoule_continue : Continuous versBoule := Continuous.subtype_mk continuous_subtype_val _

/-- Les mesures des visites. -/
def g1_mes : ℕ → Measure Boule
  | 0 => haar.map versBoule
  | r + 1 => ((g1_rayon r).prod haar).map g1_polaire

theorem g1_mes_finie (r : ℕ) : IsFiniteMeasure (g1_mes r) := by
  cases r with
  | zero => exact Measure.isFiniteMeasure_map haar versBoule
  | succ r =>
    have := g1_rayon_fini r
    exact Measure.isFiniteMeasure_map ((g1_rayon r).prod haar) g1_polaire

theorem g1_mes_zero (F : Boule → ℝ) (hF : Continuous F) : ∫ φ, F φ ∂g1_mes 0 = ∫ u, F (versBoule u) ∂haar :=
  integral_map g1_versBoule_continue.measurable.aemeasurable hF.aestronglyMeasurable

/-- La formule du lemme 2 : `m (r + 1)` en coordonnées polaires. -/
theorem g1_mes_succ (r : ℕ) (F : Boule → ℝ) (hF : Continuous F) :
    ∫ φ, F φ ∂g1_mes (r + 1) = ∫ ρ in (0 : ℝ)..1, g1_dens r ρ * ∫ u, F (g1_polaire (ρ, u)) ∂haar := by
  have := g1_rayon_fini r
  have hc : Continuous fun p : ℝ × SU2 => F (g1_polaire p) := hF.comp g1_polaire_continue
  obtain ⟨C, hC⟩ := (isCompact_univ (X := Boule)).exists_bound_of_continuousOn hF.continuousOn
  have hi : Integrable (fun p : ℝ × SU2 => F (g1_polaire p)) ((g1_rayon r).prod haar) :=
    Integrable.of_bound hc.aestronglyMeasurable C (ae_of_all _ fun p => hC _ (Set.mem_univ _))
  change ∫ φ, F φ ∂((g1_rayon r).prod haar).map g1_polaire = _
  rw [integral_map g1_polaire_continue.measurable.aemeasurable hF.aestronglyMeasurable, integral_prod _ hi, g1_rayon_integrale]

theorem g1_mes_non_nulle (r : ℕ) : g1_mes r ≠ 0 := by
  intro h
  cases r with
  | zero =>
    have h1 := g1_mes_zero (fun _ => 1) continuous_const
    rw [h, integral_zero_measure, integral_const, probReal_univ, smul_eq_mul, one_mul] at h1
    exact zero_ne_one h1
  | succ r =>
    have h1 := g1_mes_succ r (fun _ => 1) continuous_const
    rw [h, integral_zero_measure] at h1
    simp only [integral_const, probReal_univ, smul_eq_mul, mul_one] at h1
    exact (intervalIntegral.intervalIntegral_pos_of_pos_on ((g1_dens_continue r).intervalIntegrable 0 1)
      (fun ρ hρ => g1_dens_pos r hρ.1 hρ.2) zero_lt_one).ne h1

/-- L'image d'une mesure invariante par `T` est paire quand `T` relève `φ ↦ -φ`. -/
theorem g1_paire_image {X : Type*} [MeasurableSpace X] {μ : Measure X} {f : X → Boule} {T : X → X} (hf : Measurable f)
    (hT : MeasurePreserving T μ μ) (h : ∀ x, -f x = f (T x)) :
    MeasurePreserving (fun φ : Boule => -φ) (μ.map f) (μ.map f) := by
  have hneg : Measurable fun φ : Boule => -φ := continuous_neg.measurable
  refine ⟨hneg, ?_⟩
  have hcomp : (fun φ : Boule => -φ) ∘ f = f ∘ T := funext h
  rw [Measure.map_map hneg hf, hcomp, ← Measure.map_map hf hT.measurable, hT.map_eq]

theorem g1_mes_paire (r : ℕ) : MeasurePreserving (fun φ : Boule => -φ) (g1_mes r) (g1_mes r) := by
  have := g1_haar_gauche
  have hT : MeasurePreserving (fun u : SU2 => (-1 : SU2) * u) haar haar := measurePreserving_mul_left haar (-1)
  cases r with
  | zero =>
    refine g1_paire_image g1_versBoule_continue.measurable hT fun u => Subtype.ext ?_
    change -(u : HH) = ((-1 : SU2) : HH) * (u : HH)
    rw [Unitary.coe_neg, OneMemClass.coe_one, neg_one_mul]
  | succ r =>
    have := g1_rayon_fini r
    refine g1_paire_image g1_polaire_continue.measurable ((MeasurePreserving.id (g1_rayon r)).prod hT) fun p => Subtype.ext ?_
    change -(max 0 (min 1 p.1) • (p.2 : HH)) = max 0 (min 1 p.1) • (((-1 : SU2) : HH) * (p.2 : HH))
    rw [Unitary.coe_neg, OneMemClass.coe_one, neg_one_mul, smul_neg]

/-- Équation (3). -/
theorem g1_mes_poids (r : ℕ) (F : Boule → ℝ) (hF : Continuous F) :
    ∫ φ, (1 - ‖(φ : HH)‖ ^ 2) * F φ ∂g1_mes r = 2 * r * ∫ φ, F φ ∂g1_mes (r + 1) := by
  have hc : Continuous fun φ : Boule => (1 - ‖(φ : HH)‖ ^ 2) * F φ :=
    (continuous_const.sub (continuous_subtype_val.norm.pow 2)).mul hF
  cases r with
  | zero =>
    rw [g1_mes_zero _ hc]
    have h : ∀ u : SU2, (1 - ‖((versBoule u : Boule) : HH)‖ ^ 2) * F (versBoule u) = 0 := fun u => by
      have hu : ‖((versBoule u : Boule) : HH)‖ = 1 := CStarRing.norm_coe_unitary u
      rw [hu]; ring
    simp only [h, integral_zero, Nat.cast_zero, mul_zero, zero_mul]
  | succ r =>
    rw [g1_mes_succ r _ hc, g1_mes_succ (r + 1) _ hF, ← intervalIntegral.integral_const_mul]
    refine intervalIntegral.integral_congr fun ρ hρ => ?_
    rw [Set.uIcc_of_le zero_le_one] at hρ
    have h : ∀ u : SU2, (1 - ‖(g1_polaire (ρ, u) : HH)‖ ^ 2) * F (g1_polaire (ρ, u)) = (1 - ρ ^ 2) * F (g1_polaire (ρ, u)) := fun u => by
      rw [g1_polaire_coe hρ.1 hρ.2, norm_smul, CStarRing.norm_coe_unitary, mul_one, Real.norm_eq_abs, sq_abs]
    simp only [h, integral_const_mul]
    rw [← mul_assoc, ← mul_assoc, mul_comm (g1_dens r ρ), g1_dens_succ]

/-- Une intégrale de Haar à paramètre réel est continue. -/
theorem g1_integrale_continue (f : ℝ → SU2 → ℝ) (hf : Continuous fun p : ℝ × SU2 => f p.1 p.2) :
    Continuous fun s => ∫ u, f s u ∂haar := by
  have h := continuous_parametric_integral_of_continuous (μ := haar) (f := f) hf (isCompact_univ (X := SU2))
  simpa only [Measure.restrict_univ] using h

theorem g1_im_re (n : Fin 3) : (im n).re = 0 := by
  fin_cases n <;> rfl

theorem g1_im_carre (n : Fin 3) (q : HH) : im n * (im n * q) = -q := by
  have h : im n * im n = -1 := by
    fin_cases n <;> ext <;> simp [im]
  rw [← mul_assoc, h, neg_one_mul]

/-- Lemme 1 pour `q ↦ ⟨e, n q⟩ F(ρ q)`, avec `n² = -1`. -/
theorem g1_une_direction (e : HH) (F : HH → ℝ) (hF : ContDiff ℝ 1 F) (ρ : ℝ) (n : Fin 3) :
    ∫ u : SU2, (ρ * (inner ℝ e (im n * u) * fderiv ℝ F (ρ • (u : HH)) (im n * u)) - inner ℝ e (u : HH) * F (ρ • (u : HH))) ∂haar = 0 := by
  let L : HH →L[ℝ] ℝ := (innerSL ℝ e).comp (ContinuousLinearMap.mul ℝ HH (im n))
  have hLa : ∀ q, L q = inner ℝ e (im n * q) := fun q => rfl
  have hG : ContDiff ℝ 1 fun q => L q * F (ρ • q) := L.contDiff.mul (hF.comp (contDiff_const_smul ρ))
  refine Eq.trans (integral_congr_ae (ae_of_all _ fun u => ?_)) (haar_ipp (im n) (g1_im_re n) _ hG)
  have h1 : HasFDerivAt (fun q : HH => ρ • q) (ρ • ContinuousLinearMap.id ℝ HH) (u : HH) :=
    (hasFDerivAt_id (u : HH)).const_smul ρ
  have h2 : HasFDerivAt (fun q => F (ρ • q)) ((fderiv ℝ F (ρ • (u : HH))).comp (ρ • ContinuousLinearMap.id ℝ HH)) (u : HH) :=
    (hF.differentiable one_ne_zero (ρ • (u : HH))).hasFDerivAt.comp (u : HH) h1
  have h3 : HasFDerivAt (fun q => L q * F (ρ • q))
      (L u • (fderiv ℝ F (ρ • (u : HH))).comp (ρ • ContinuousLinearMap.id ℝ HH) + F (ρ • (u : HH)) • L) (u : HH) :=
    (L.hasFDerivAt (x := (u : HH))).mul h2
  change _ = fderiv ℝ (fun q => L q * F (ρ • q)) (u : HH) (im n * u)
  rw [h3.fderiv]
  change _ = L u * fderiv ℝ F (ρ • (u : HH)) (ρ • (im n * u)) + F (ρ • (u : HH)) * L (im n * u)
  rw [hLa, hLa, g1_im_carre, inner_neg_right, map_smul, smul_eq_mul]
  ring

/-- `(ρ³ A)' = ρ³ B`, où `A ρ = ∫ ⟨e, u⟩ F(ρ u) du` et `B ρ = ∫ DF(ρ u)[e] du` : somme de `g1_une_direction` sur `i`, `j`, `k`, puis `repere`. -/
theorem g1_radiale (e : HH) (F : HH → ℝ) (hF : ContDiff ℝ 1 F) (ρ : ℝ) :
    HasDerivAt (fun s => s ^ 3 * ∫ u : SU2, inner ℝ e (u : HH) * F (s • (u : HH)) ∂haar)
      (ρ ^ 3 * ∫ u : SU2, fderiv ℝ F (ρ • (u : HH)) e ∂haar) ρ := by
  have hcF : Continuous (fderiv ℝ F) := hF.continuous_fderiv one_ne_zero
  have hdF : Differentiable ℝ F := hF.differentiable one_ne_zero
  have hcu : Continuous fun u : SU2 => (u : HH) := continuous_subtype_val
  have hci : Continuous fun u : SU2 => inner ℝ e (u : HH) := continuous_const.inner hcu
  have hcs : Continuous fun p : ℝ × SU2 => p.1 • (p.2 : HH) := continuous_fst.smul (hcu.comp continuous_snd)
  have hcρ : Continuous fun u : SU2 => fderiv ℝ F (ρ • (u : HH)) := hcF.comp (hcu.const_smul ρ)
  -- la dérivée de `A`
  have hA : HasDerivAt (fun s => ∫ u : SU2, inner ℝ e (u : HH) * F (s • (u : HH)) ∂haar)
      (∫ u : SU2, inner ℝ e (u : HH) * fderiv ℝ F (ρ • (u : HH)) (u : HH) ∂haar) ρ := by
    refine g1_derive_integrale (fun s u => inner ℝ e (u : HH) * F (s • (u : HH)))
      (fun s u => inner ℝ e (u : HH) * fderiv ℝ F (s • (u : HH)) (u : HH)) (fun t => ?_) ?_ (fun u t => ?_) ρ
    · exact hci.mul (hF.continuous.comp (hcu.const_smul t))
    · exact (hci.comp continuous_snd).mul ((hcF.comp hcs).clm_apply (hcu.comp continuous_snd))
    · have h1 : HasDerivAt (fun s : ℝ => s • (u : HH)) (u : HH) t := by
        simpa only [one_smul, id] using (hasDerivAt_id t).smul_const (u : HH)
      exact ((hdF (t • (u : HH))).hasFDerivAt.comp_hasDerivAt t h1).const_mul _
  -- la somme des trois directions : `3 A + ρ A' = ρ B`
  have hiA : Integrable (fun u : SU2 => inner ℝ e (u : HH) * F (ρ • (u : HH))) haar :=
    g1_integrable (hci.mul (hF.continuous.comp (hcu.const_smul ρ)))
  have hiA' : Integrable (fun u : SU2 => inner ℝ e (u : HH) * fderiv ℝ F (ρ • (u : HH)) (u : HH)) haar :=
    g1_integrable (hci.mul (hcρ.clm_apply hcu))
  have hiB : Integrable (fun u : SU2 => fderiv ℝ F (ρ • (u : HH)) e) haar := g1_integrable (hcρ.clm_apply continuous_const)
  have hpt : ∀ u : SU2, ∑ n, (ρ * (inner ℝ e (im n * u) * fderiv ℝ F (ρ • (u : HH)) (im n * u)) - inner ℝ e (u : HH) * F (ρ • (u : HH)))
      = ρ * fderiv ℝ F (ρ • (u : HH)) e - ρ * (inner ℝ e (u : HH) * fderiv ℝ F (ρ • (u : HH)) (u : HH))
        - 3 * (inner ℝ e (u : HH) * F (ρ • (u : HH))) := fun u => by
    have h1 := congrArg (fderiv ℝ F (ρ • (u : HH))) (repere (u : HH) e)
    simp only [map_sum, map_sub, map_smul, smul_eq_mul, CStarRing.norm_coe_unitary, one_pow, one_mul] at h1
    rw [Finset.sum_sub_distrib, ← Finset.mul_sum, h1, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    push_cast
    ring
  have hrel : ρ * ∫ u : SU2, fderiv ℝ F (ρ • (u : HH)) e ∂haar
      - ρ * ∫ u : SU2, inner ℝ e (u : HH) * fderiv ℝ F (ρ • (u : HH)) (u : HH) ∂haar
      - 3 * ∫ u : SU2, inner ℝ e (u : HH) * F (ρ • (u : HH)) ∂haar = 0 := by
    have hiBA : Integrable (fun u : SU2 => ρ * fderiv ℝ F (ρ • (u : HH)) e
        - ρ * (inner ℝ e (u : HH) * fderiv ℝ F (ρ • (u : HH)) (u : HH))) haar := (hiB.const_mul ρ).sub (hiA'.const_mul ρ)
    rw [← integral_const_mul, ← integral_const_mul, ← integral_const_mul,
      ← integral_sub (hiB.const_mul ρ) (hiA'.const_mul ρ), ← integral_sub hiBA (hiA.const_mul 3)]
    simp only [← hpt]
    rw [integral_finsetSum]
    · exact Finset.sum_eq_zero fun n _ => g1_une_direction e F hF ρ n
    · intro n _
      have hcn : Continuous fun u : SU2 => im n * (u : HH) := continuous_const.mul hcu
      exact (g1_integrable ((continuous_const.inner hcn).mul (hcρ.clm_apply hcn))).const_mul ρ |>.sub hiA
  have h := (hasDerivAt_pow 3 ρ).mul hA
  convert h using 1
  push_cast
  linear_combination ρ ^ 2 * hrel

/-- Équation (4) : `∫₀¹ Φ' = Φ(1) - Φ(0)` pour `Φ = (1-ρ²)^r ρ³ A(ρ)`. -/
theorem g1_mes_ipp (r : ℕ) (e : HH) (F : HH → ℝ) (hF : ContDiff ℝ 1 F) :
    ∫ φ : Boule, inner ℝ e (φ : HH) * F φ ∂g1_mes r = ∫ φ : Boule, fderiv ℝ F (φ : HH) e ∂g1_mes (r + 1) := by
  have hcF : Continuous (fderiv ℝ F) := hF.continuous_fderiv one_ne_zero
  have hcφ : Continuous fun φ : Boule => (φ : HH) := continuous_subtype_val
  have hcs : Continuous fun p : ℝ × SU2 => p.1 • (p.2 : HH) :=
    continuous_fst.smul (continuous_subtype_val.comp continuous_snd)
  set A : ℝ → ℝ := fun s => ∫ u : SU2, inner ℝ e (u : HH) * F (s • (u : HH)) ∂haar with hA
  set B : ℝ → ℝ := fun s => ∫ u : SU2, fderiv ℝ F (s • (u : HH)) e ∂haar with hB
  have hAB : ∀ ρ, HasDerivAt (fun s => s ^ 3 * A s) (ρ ^ 3 * B ρ) ρ := g1_radiale e F hF
  have hcA : Continuous A := g1_integrale_continue (fun s u => inner ℝ e (u : HH) * F (s • (u : HH)))
    ((continuous_const.inner (continuous_subtype_val.comp continuous_snd)).mul (hF.continuous.comp hcs))
  have hcB : Continuous B := g1_integrale_continue (fun s u => fderiv ℝ F (s • (u : HH)) e)
    ((hcF.comp hcs).clm_apply continuous_const)
  have hcL : Continuous fun φ : Boule => inner ℝ e (φ : HH) * F φ := (continuous_const.inner hcφ).mul (hF.continuous.comp hcφ)
  have hcR : Continuous fun φ : Boule => fderiv ℝ F (φ : HH) e := (hcF.comp hcφ).clm_apply continuous_const
  -- membre de droite
  have hR : ∫ φ : Boule, fderiv ℝ F (φ : HH) e ∂g1_mes (r + 1) = ∫ ρ in (0 : ℝ)..1, g1_dens r ρ * B ρ := by
    rw [g1_mes_succ r _ hcR]
    refine intervalIntegral.integral_congr fun ρ hρ => ?_
    rw [Set.uIcc_of_le zero_le_one] at hρ
    simp only [g1_polaire_coe hρ.1 hρ.2, hB]
  rw [hR]
  cases r with
  | zero =>
    rw [g1_mes_zero _ hcL]
    have h := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := 1) (fun ρ _ => hAB ρ)
      (((continuous_pow 3).mul hcB).intervalIntegrable 0 1)
    have h0 : ∀ ρ, g1_dens 0 ρ * B ρ = ρ ^ 3 * B ρ := fun ρ => by
      simp only [g1_dens, pow_zero, Nat.factorial_zero, Nat.cast_one]
      ring
    simp only [h0]
    rw [h]
    simp only [hA, versBoule, one_smul]
    ring
  | succ k =>
    rw [g1_mes_succ k _ hcL]
    -- membre de gauche
    have hL : ∫ ρ in (0 : ℝ)..1, g1_dens k ρ * ∫ u, inner ℝ e (g1_polaire (ρ, u) : HH) * F (g1_polaire (ρ, u)) ∂haar
        = ∫ ρ in (0 : ℝ)..1, g1_dens k ρ * (ρ * A ρ) := by
      refine intervalIntegral.integral_congr fun ρ hρ => ?_
      rw [Set.uIcc_of_le zero_le_one] at hρ
      simp only [g1_polaire_coe hρ.1 hρ.2, hA, inner_smul_right, mul_assoc, integral_const_mul]
    rw [hL]
    -- la fonction `Φ`
    have hΦ : ∀ ρ, HasDerivAt (fun s : ℝ => (1 - s ^ 2) ^ (k + 1) * (s ^ 3 * A s))
        ((1 - ρ ^ 2) ^ (k + 1) * (ρ ^ 3 * B ρ) - 2 * (k + 1) * ρ * (1 - ρ ^ 2) ^ k * (ρ ^ 3 * A ρ)) ρ := fun ρ => by
      have h1 : HasDerivAt (fun s : ℝ => 1 - s ^ 2) (-(2 * ρ)) ρ := by
        simpa using (hasDerivAt_pow 2 ρ).const_sub 1
      have h2 := (h1.pow (k + 1)).mul (hAB ρ)
      convert h2 using 1
      simp only [Nat.add_sub_cancel, Pi.pow_apply]
      push_cast
      ring
    have hc1 : Continuous fun ρ : ℝ => g1_dens (k + 1) ρ * B ρ := (g1_dens_continue (k + 1)).mul hcB
    have hc2 : Continuous fun ρ : ℝ => g1_dens k ρ * (ρ * A ρ) := (g1_dens_continue k).mul (continuous_id.mul hcA)
    have h := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := 1) (fun ρ _ => hΦ ρ)
      (Continuous.intervalIntegrable (by fun_prop) 0 1)
    have h0 : ∀ ρ : ℝ, g1_dens (k + 1) ρ * B ρ - g1_dens k ρ * (ρ * A ρ)
        = (2 ^ (k + 1) * ((k + 1).factorial : ℝ))⁻¹ * ((1 - ρ ^ 2) ^ (k + 1) * (ρ ^ 3 * B ρ) - 2 * (k + 1) * ρ * (1 - ρ ^ 2) ^ k * (ρ ^ 3 * A ρ)) := fun ρ => by
      have h1 : (k.factorial : ℝ) ≠ 0 := Nat.cast_ne_zero.2 k.factorial_ne_zero
      have h2 : ((k : ℝ) + 1) ≠ 0 := by positivity
      unfold g1_dens
      rw [Nat.factorial_succ]
      push_cast
      field_simp
      ring
    have hz : ∫ ρ in (0 : ℝ)..1, (g1_dens (k + 1) ρ * B ρ - g1_dens k ρ * (ρ * A ρ)) = 0 := by
      simp only [h0]
      rw [intervalIntegral.integral_const_mul, h]
      simp
    rw [intervalIntegral.integral_sub (hc1.intervalIntegrable 0 1) (hc2.intervalIntegrable 0 1)] at hz
    linarith

/-- **Lemme 2.** `m r` = image de `(2ρ³(1-ρ²)^(r-1)/(2^r (r-1)!)) dρ ⊗ haar` par `(ρ, u) ↦ ρ u`, `m 0` = image de `haar`.
`ipp` : lemme 1 pour `q ↦ ⟨e, n q⟩ F(ρ q)`, somme sur `n` avec `repere`, puis `∫₀¹ Φ' = Φ(1) - Φ(0)` pour `Φ = (1-ρ²)^r ρ³ A(ρ)`. -/
theorem famille_existe : ∃ m : ℕ → Measure Boule, Famille m := by
  exact ⟨g1_mes, g1_mes_finie, g1_mes_non_nulle, rfl, g1_mes_paire, g1_mes_poids, g1_mes_ipp⟩

end Ecran
