/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

The kernel is symmetric, positive and commutes with time reflection; density of polynomials.
Part 14 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Spectral
import Ecran.Checks
/-! # Trou du secteur impair : la tranche

Le renversement `J` et le noyau (4.1) : `J` conserve la mesure de Haar et l'action, le noyau est symétrique, strictement positif et commute avec `J`.
Puis les polynômes d'une tranche : ils séparent les points, `J` les conserve, et les polynômes impairs sont denses parmi les fonctions impaires
(PROOF.md, § 12, étape 6). Enfin l'état fondamental (étape 1) : continu, strictement positif, pair. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

/-! ## 1. Le renversement `J`, et le noyau (4.1) -/

section Renversement
variable {N : Fin d → ℕ} [∀ i, NeZero (N i)]

/-- `Re (ab) = Re (ba)`. -/
theorem ti_re_cyclique (a b : SU2) : ((a * b : SU2) : HH).re = ((b * a : SU2) : HH).re := by
  change ((a : HH) * (b : HH)).re = ((b : HH) * (a : HH)).re
  rw [Quaternion.re_mul, Quaternion.re_mul]
  ring

/-- Une plaquette lue dans l'autre sens : `Re g⁻¹ = Re g`, et `Re` est cyclique. -/
theorem ti_re_retour (a b u v : SU2) : ((b * u * a⁻¹ * v⁻¹ : SU2) : HH).re = ((a * u⁻¹ * b⁻¹ * v : SU2) : HH).re := by
  rw [← lec_re_inv, ti_re_cyclique (a * u⁻¹ * b⁻¹) v]
  simp only [mul_inv_rev, inv_inv, mul_assoc]

omit [∀ i, NeZero (N i)] in
/-- `J` est une involution. -/
theorem ti_J_J (X : Tranche N) : J (J X) = X := by
  unfold J
  simp only [inv_inv]

omit [∀ i, NeZero (N i)] in
theorem ti_J_continue : Continuous (J : Tranche N → Tranche N) := by
  unfold J
  fun_prop

/-- Inverser chaque lien de temps conserve la mesure de Haar. -/
theorem ti_inverse_mesV : MeasurePreserving (fun (h : ChampV N) y => (h y)⁻¹) (mesV N) (mesV N) := by
  have := g0_inversion
  exact measurePreserving_pi (fun _ : Site N => haar) (fun _ => haar) fun _ => Measure.measurePreserving_inv haar

/-- `J` conserve la mesure d'une tranche. -/
theorem ti_J_mes : MeasurePreserving (J : Tranche N → Tranche N) (mesT N) (mesT N) := by
  have := g8b_probaU (N := N)
  have := g8b_probaV (N := N)
  have := g8b_sfiniV (N := N)
  exact (MeasurePreserving.id (mesU N)).prod (ti_inverse_mesV (N := N))

/-- `J`, comme équivalence mesurable. -/
def ti_Jeq : Tranche N ≃ᵐ Tranche N := MeasurableEquiv.ofInvolutive J ti_J_J ti_J_continue.measurable

/-- Une intégrale ne voit pas `J`. -/
theorem ti_J_integrale (f : Tranche N → ℝ) : ∫ X, f (J X) ∂mesT N = ∫ X, f X ∂mesT N :=
  ti_J_mes.integral_comp (ti_Jeq (N := N)).measurableEmbedding f

/-- Renverser les deux sites d'une plaquette mixte ne change pas sa partie réelle. -/
theorem ti_re_J (a b u : SU2) : ((a⁻¹ * u * (b⁻¹)⁻¹ * u⁻¹ : SU2) : HH).re = ((a * u * b⁻¹ * u⁻¹ : SU2) : HH).re := by
  rw [← lec_re_inv (a⁻¹ * u * (b⁻¹)⁻¹ * u⁻¹), mul_assoc a, mul_assoc a, ti_re_cyclique a]
  simp only [mul_inv_rev, inv_inv, mul_assoc]

/-- L'action d'une tranche est paire. -/
theorem ti_actionT_J (X : Tranche N) : actionT (J X) = actionT X := by
  unfold actionT actionV J
  simp only [ti_re_J]

/-- Le noyau commute avec `J`. -/
theorem ti_noyau_J (β : ℝ) (X X' : Tranche N) : noyauT β (J X) (J X') = noyauT β X X' := by
  have e : ∀ h : ChampV N, ∑ y : Site N, (((J X).2 y * h y * ((J X').2 y)⁻¹ * (h y)⁻¹ : SU2) : HH).re
      = ∑ y : Site N, ((X.2 y * h y * (X'.2 y)⁻¹ * (h y)⁻¹ : SU2) : HH).re := fun h =>
    Finset.sum_congr rfl fun y _ => ti_re_J (X.2 y) (X'.2 y) (h y)
  unfold noyauT
  rw [ti_actionT_J, ti_actionT_J]
  simp_rw [e]
  rfl

/-- Le noyau est symétrique : changer `h` en `h⁻¹`. -/
theorem ti_noyau_symm (β : ℝ) (X X' : Tranche N) : noyauT β X X' = noyauT β X' X := by
  unfold noyauT
  rw [add_comm (actionT X') (actionT X)]
  congr 1
  let Φ : ChampV N → ℝ := fun h => Real.exp (β * (∑ l : Lien N, ((X.1 l * h (l.1 + unite N l.2) * (X'.1 l)⁻¹ * (h l.1)⁻¹ : SU2) : HH).re
      + ∑ y : Site N, ((X.2 y * h y * (X'.2 y)⁻¹ * (h y)⁻¹ : SU2) : HH).re))
  have hinv : Function.Involutive fun (h : ChampV N) y => (h y)⁻¹ := fun h => by simp only [inv_inv]
  have h1 := (ti_inverse_mesV (N := N)).integral_comp (MeasurableEquiv.ofInvolutive _ hinv ti_inverse_mesV.measurable).measurableEmbedding Φ
  change ∫ h, Φ h ∂mesV N = _
  rw [← h1]
  refine integral_congr_ae (ae_of_all _ fun h => ?_)
  have e1 : ∀ l : Lien N, ((X'.1 l * h (l.1 + unite N l.2) * (X.1 l)⁻¹ * (h l.1)⁻¹ : SU2) : HH).re
      = ((X.1 l * (h (l.1 + unite N l.2))⁻¹ * (X'.1 l)⁻¹ * ((h l.1)⁻¹)⁻¹ : SU2) : HH).re := fun l => by rw [inv_inv, ti_re_retour]
  have e2 : ∀ y : Site N, ((X'.2 y * h y * (X.2 y)⁻¹ * (h y)⁻¹ : SU2) : HH).re
      = ((X.2 y * (h y)⁻¹ * (X'.2 y)⁻¹ * ((h y)⁻¹)⁻¹ : SU2) : HH).re := fun y => by rw [inv_inv, ti_re_retour]
  beta_reduce
  rw [Finset.sum_congr rfl fun l _ => e1 l, Finset.sum_congr rfl fun y _ => e2 y]

/-- Le noyau est strictement positif : intégrale d'une exponentielle. -/
theorem ti_noyau_pos (β : ℝ) (X X' : Tranche N) : 0 < noyauT β X X' := by
  have := g8b_probaV (N := N)
  have h0 : Continuous fun h : ChampV N => (((X, X'), h) : (Tranche N × Tranche N) × ChampV N) := Continuous.prodMk_right (X, X')
  have h1 := (lec_pas_continu (M := N) β).comp h0
  have h2 : Integrable (fun h : ChampV N => lec_pas β X h X') (mesV N) := lec_integrable h1
  rw [lec_noyauT]
  unfold lec_pas at h2 ⊢
  simp_rw [← Real.exp_add] at h2 ⊢
  exact integral_exp_pos h2

end Renversement

/-! ## 2. Polynômes d'une tranche : séparation, parité, densité dans `L²` -/

section Densite
variable {N : Fin d → ℕ}

variable (N) in
/-- `J` comme application continue. -/
def ti_Jc : C(Tranche N, Tranche N) := ⟨J, ti_J_continue⟩

/-- Un quaternion est déterminé par ses quatre coordonnées. -/
theorem ti_coord_inj {p q : HH} (h : ∀ i, coord p i = coord q i) : p = q :=
  Quaternion.ext p q (h 0) (h 1) (h 2) (h 3)

/-- Les coordonnées d'une tranche la déterminent. -/
theorem ti_separe : (polynomes N).SeparatesPoints := by
  intro X Y hXY
  by_contra! H
  refine hXY (Prod.ext (funext fun l => Subtype.ext (ti_coord_inj fun i => ?_)) (funext fun y => Subtype.ext (ti_coord_inj fun i => ?_)))
  · exact H (coordLien N (l, i)) ⟨coordLien N (l, i), Algebra.subset_adjoin (Or.inl ⟨(l, i), rfl⟩), rfl⟩
  · exact H (coordSite N (y, i)) ⟨coordSite N (y, i), Algebra.subset_adjoin (Or.inr ⟨(y, i), rfl⟩), rfl⟩

/-- `coord (q⁻¹)` : la coordonnée scalaire est gardée, les trois autres changent de signe. -/
theorem ti_coord_inv (u : SU2) (i : Fin 4) : coord ((u⁻¹ : SU2) : HH) i = (if i = 0 then 1 else -1) * coord (u : HH) i := by
  have h : ((u⁻¹ : SU2) : HH) = star (u : HH) := rfl
  rw [h]
  fin_cases i <;> simp [coord]

/-- Les polynômes sont stables par `J`. -/
theorem ti_polynomes_J {F : C(Tranche N, ℝ)} (hF : F ∈ polynomes N) : F.comp (ti_Jc N) ∈ polynomes N := by
  induction hF using Algebra.adjoin_induction with
  | mem F hF =>
    rcases hF with ⟨p, rfl⟩ | ⟨p, rfl⟩
    · exact Algebra.subset_adjoin (Or.inl ⟨p, rfl⟩)
    · have e : (coordSite N p).comp (ti_Jc N) = (if p.2 = 0 then (1 : ℝ) else -1) • coordSite N p := by
        ext X
        exact ti_coord_inv (X.2 p.1) p.2
      rw [e]
      exact (polynomes N).smul_mem (show coordSite N p ∈ polynomes N from Algebra.subset_adjoin (Or.inr ⟨p, rfl⟩)) _
  | algebraMap r => exact (polynomes N).algebraMap_mem r
  | add F G _ _ h1 h2 => exact add_mem h1 h2
  | mul F G _ _ h1 h2 => exact mul_mem h1 h2

variable [∀ i, NeZero (N i)]

/-- **Étape 6 du § 12**, énoncé `densite_impaire`. -/
theorem ti_densite {ψ : Tranche N → ℝ} (hψ : Continuous ψ) (hψ0 : ∀ X, 0 < ψ X) (hψJ : ∀ X, ψ (J X) = ψ X)
    {f : Tranche N → ℝ} (hf : MemLp f 2 (mesT N)) (hodd : ∀ᵐ X ∂mesT N, f (J X) = -f X) {ε : ℝ} (hε : 0 < ε) :
    ∃ F ∈ polynomes N, (∀ X, F (J X) = -F X) ∧ ∫ X, (f X - F X * ψ X) ^ 2 ∂mesT N ≤ ε := by
  have := lec_probaT (M := N)
  -- `ψ ≤ B`
  obtain ⟨X1, -, hX1⟩ := (isCompact_univ (X := Tranche N)).exists_isMaxOn Set.univ_nonempty hψ.continuousOn
  have hB : ∀ X, ψ X ≤ ψ X1 := fun X => isMaxOn_iff.1 hX1 X (Set.mem_univ X)
  have hB0 : 0 < ψ X1 := hψ0 X1
  -- `h = f / ψ`
  have hinv : Continuous fun X => (ψ X)⁻¹ := hψ.inv₀ fun X => (hψ0 X).ne'
  obtain ⟨X2, -, hX2⟩ := (isCompact_univ (X := Tranche N)).exists_isMaxOn Set.univ_nonempty hinv.continuousOn
  have hh : MemLp (fun X => (ψ X)⁻¹ * f X) 2 (mesT N) := by
    refine hf.of_le_mul (c := (ψ X2)⁻¹) (hinv.aestronglyMeasurable.mul hf.aestronglyMeasurable) (ae_of_all _ fun X => ?_)
    rw [norm_mul]
    refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
    rw [Real.norm_eq_abs, abs_of_pos (inv_pos.2 (hψ0 X))]
    exact isMaxOn_iff.1 hX2 X (Set.mem_univ X)
  -- approcher `h` par une fonction continue, puis par un polynôme
  obtain ⟨δ, hδ⟩ : ∃ δ, δ = ε / (4 * ψ X1 ^ 2) := ⟨_, rfl⟩
  have hδ0 : 0 < δ := by rw [hδ]; positivity
  have hh' : MemLp (fun X => (ψ X)⁻¹ * f X) (ENNReal.ofReal 2) (mesT N) := by
    rwa [ENNReal.ofReal_ofNat]
  obtain ⟨G, hG, -⟩ := hh'.exists_boundedContinuous_integral_rpow_sub_le two_pos hδ0
  have hG' : ∫ X, ((ψ X)⁻¹ * f X - G X) ^ 2 ∂mesT N ≤ δ := by
    refine le_trans (le_of_eq (integral_congr_ae (ae_of_all _ fun X => ?_))) hG
    beta_reduce
    rw [Real.rpow_two, Real.norm_eq_abs, sq_abs]
  obtain ⟨P, hP⟩ := ContinuousMap.exists_mem_subalgebra_near_continuous_of_separatesPoints (polynomes N) ti_separe G G.continuous (min 1 δ) (lt_min one_pos hδ0)
  -- la partie impaire
  let F : C(Tranche N, ℝ) := (1 / 2 : ℝ) • ((P : C(Tranche N, ℝ)) - (P : C(Tranche N, ℝ)).comp (ti_Jc N))
  have hFe : ∀ X, F X = 1 / 2 * ((P : C(Tranche N, ℝ)) X - (P : C(Tranche N, ℝ)) (J X)) := fun X => rfl
  refine ⟨F, Subalgebra.smul_mem _ (sub_mem P.2 (ti_polynomes_J P.2)) _, fun X => ?_, ?_⟩
  · rw [hFe, hFe, ti_J_J]
    ring
  -- `u = h - P` est petit dans `L²`
  let u : Tranche N → ℝ := fun X => (ψ X)⁻¹ * f X - (P : C(Tranche N, ℝ)) X
  have hGm : MemLp (fun X => G X) 2 (mesT N) := MemLp.of_bound G.continuous.aestronglyMeasurable ‖G‖ (ae_of_all _ fun X => G.norm_coe_le_norm X)
  have hu : MemLp u 2 (mesT N) := hh.sub (MemLp.of_bound (P : C(Tranche N, ℝ)).continuous.aestronglyMeasurable ‖(P : C(Tranche N, ℝ))‖ (ae_of_all _ fun X => (P : C(Tranche N, ℝ)).norm_coe_le_norm X))
  have hu2 : Integrable (fun X => u X ^ 2) (mesT N) := hu.integrable_sq
  have h1 : ∫ X, u X ^ 2 ∂mesT N ≤ 4 * δ := by
    have i1 : Integrable (fun X => 2 * ((ψ X)⁻¹ * f X - G X) ^ 2) (mesT N) := (hh.sub hGm).integrable_sq.const_mul 2
    have hle : ∀ X, u X ^ 2 ≤ 2 * ((ψ X)⁻¹ * f X - G X) ^ 2 + 2 * δ := by
      intro X
      have h2 := hP X
      rw [Real.norm_eq_abs, lt_min_iff] at h2
      have h3 : ((P : C(Tranche N, ℝ)) X - G X) ^ 2 ≤ δ := by
        rw [← sq_abs, pow_two]
        calc _ ≤ 1 * δ := mul_le_mul h2.1.le h2.2.le (abs_nonneg _) zero_le_one
          _ = δ := one_mul δ
      have h4 : 0 ≤ ((ψ X)⁻¹ * f X - G X + ((P : C(Tranche N, ℝ)) X - G X)) ^ 2 := sq_nonneg _
      simp only [u]
      nlinarith
    calc ∫ X, u X ^ 2 ∂mesT N ≤ ∫ X, (2 * ((ψ X)⁻¹ * f X - G X) ^ 2 + 2 * δ) ∂mesT N := integral_mono hu2 (i1.add (integrable_const _)) hle
      _ = 2 * (∫ X, ((ψ X)⁻¹ * f X - G X) ^ 2 ∂mesT N) + 2 * δ := by
          rw [integral_add i1 (integrable_const _), integral_const_mul, integral_const, probReal_univ, one_smul]
      _ ≤ 4 * δ := by linarith
  -- comparaison, presque partout
  have hJ2 : Integrable (fun X => u (J X) ^ 2) (mesT N) := (ti_J_mes (N := N)).integrable_comp_of_integrable hu2
  have h2 : ∀ᵐ X ∂mesT N, (f X - F X * ψ X) ^ 2 ≤ ψ X1 ^ 2 * (1 / 2) * (u X ^ 2 + u (J X) ^ 2) := by
    filter_upwards [hodd] with X hX
    have hp := hψ0 X
    have e : f X - F X * ψ X = ψ X * (1 / 2 * (u X - u (J X))) := by
      simp only [u, hFe, hψJ, hX]
      field_simp
      ring
    rw [e, mul_pow]
    have h3 : ψ X ^ 2 ≤ ψ X1 ^ 2 := pow_le_pow_left₀ hp.le (hB X) 2
    have h4 : (1 / 2 * (u X - u (J X))) ^ 2 ≤ 1 / 2 * (u X ^ 2 + u (J X) ^ 2) := by nlinarith [sq_nonneg (u X + u (J X))]
    calc _ ≤ ψ X1 ^ 2 * (1 / 2 * (u X ^ 2 + u (J X) ^ 2)) := mul_le_mul h3 h4 (sq_nonneg _) (sq_nonneg _)
      _ = _ := by ring
  calc ∫ X, (f X - F X * ψ X) ^ 2 ∂mesT N ≤ ∫ X, ψ X1 ^ 2 * (1 / 2) * (u X ^ 2 + u (J X) ^ 2) ∂mesT N :=
        integral_mono_of_nonneg (ae_of_all _ fun X => sq_nonneg _) ((hu2.add hJ2).const_mul _) h2
    _ = ψ X1 ^ 2 * ∫ X, u X ^ 2 ∂mesT N := by
        rw [integral_const_mul, integral_add hu2 hJ2, ti_J_integrale fun X => u X ^ 2]
        ring
    _ ≤ ψ X1 ^ 2 * (4 * δ) := mul_le_mul_of_nonneg_left h1 (sq_nonneg _)
    _ = ε := by rw [hδ]; field_simp

end Densite

/-! ## 3. État fondamental : continu, strictement positif, pair -/

section Fondamental
variable {N : Fin d → ℕ} [∀ i, NeZero (N i)]

/-- Le noyau (4.1) est mesurable borné. -/
theorem ti_noyau_BM (β : ℝ) : ti_BM fun p : Tranche N × Tranche N => noyauT β p.1 p.2 := by
  have : SecondCountableTopology (Tranche N) := inferInstance
  have : BorelSpace (Tranche N) := inferInstance
  have : OpensMeasurableSpace (Tranche N × Tranche N) := Prod.opensMeasurableSpace
  exact ti_BM_continue (lec_noyauT_continu (M := N) β)

/-- **Étape 1 du § 12.** L'état fondamental `ψ` est continu, strictement positif, pair sous `J`, de norme 1, et sa valeur propre est la norme de l'opérateur.
Le vecteur de Perron `φ` est rendu pair en l'ajoutant à `φ ∘ J` ; l'unicité ne sert pas. -/
theorem ti_fondamental (β : ℝ) : ∃ (ψ : Tranche N → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ X, 0 < ψ X) ∧ (∀ X, ψ (J X) = ψ X) ∧
    ∫ X, ψ X ^ 2 ∂mesT N = 1 ∧ (∀ X, ∫ Y, noyauT β X Y * ψ Y ∂mesT N = lam * ψ X) ∧
      ∀ f : Tranche N → ℝ, MemLp f 2 (mesT N) → ∫ X, (∫ Y, noyauT β X Y * f Y ∂mesT N) ^ 2 ∂mesT N ≤ lam ^ 2 * ∫ X, f X ^ 2 ∂mesT N := by
  have := lec_probaT (M := N)
  have hKc := lec_noyauT_continu (M := N) β
  obtain ⟨φ, lam, hlam, hφc, hφ0, hφe⟩ := ti_perron (μ := mesT N) hKc (ti_noyau_pos (N := N) β)
  have hφJ : ∀ X, ∫ Y, noyauT β X Y * φ (J Y) ∂mesT N = lam * φ (J X) := by
    intro X
    rw [← hφe, ← ti_J_integrale fun Y => noyauT β (J X) Y * φ Y]
    refine integral_congr_ae (ae_of_all _ fun Y => ?_)
    beta_reduce
    rw [ti_noyau_J]
  let χ : Tranche N → ℝ := fun X => φ X + φ (J X)
  have hφJc : Continuous fun X : Tranche N => φ (J X) := hφc.comp ti_J_continue
  have hχc : Continuous χ := hφc.add hφJc
  have hχ0 : ∀ X, 0 < χ X := fun X => add_pos (hφ0 X) (hφ0 (J X))
  have hχe : ∀ X, ∫ Y, noyauT β X Y * χ Y ∂mesT N = lam * χ X := by
    intro X
    have hKX : Continuous fun Y => noyauT β X Y := lec_noyau_continu hKc continuous_const continuous_id
    have i1 : Integrable (fun Y => noyauT β X Y * φ Y) (mesT N) := lec_integrable (hKX.mul hφc)
    have i2 : Integrable (fun Y => noyauT β X Y * φ (J Y)) (mesT N) := lec_integrable (hKX.mul hφJc)
    simp only [χ, mul_add]
    rw [integral_add i1 i2, hφe, hφJ]
  obtain ⟨n, hn⟩ : ∃ n, n = ∫ X, χ X ^ 2 ∂mesT N := ⟨_, rfl⟩
  have hn0 : 0 < n := by
    have hs : (Function.support fun X => χ X ^ 2) = Set.univ := Set.eq_univ_of_forall fun X => (pow_pos (hχ0 X) 2).ne'
    rw [hn, integral_pos_iff_support_of_nonneg (fun X => sq_nonneg _) (lec_integrable (hχc.pow 2)), hs, measure_univ]
    exact one_pos
  have hr : 0 < (√n)⁻¹ := inv_pos.2 (Real.sqrt_pos.2 hn0)
  have hψc : Continuous fun X => (√n)⁻¹ * χ X := continuous_const.mul hχc
  have hψ0 : ∀ X, 0 < (√n)⁻¹ * χ X := fun X => mul_pos hr (hχ0 X)
  have hψe : ∀ X, ∫ Y, noyauT β X Y * ((√n)⁻¹ * χ Y) ∂mesT N = lam * ((√n)⁻¹ * χ X) := by
    intro X
    have e : ∀ Y, noyauT β X Y * ((√n)⁻¹ * χ Y) = (√n)⁻¹ * (noyauT β X Y * χ Y) := fun Y => by ring
    simp_rw [e]
    rw [integral_const_mul, hχe]
    ring
  refine ⟨fun X => (√n)⁻¹ * χ X, lam, hlam, hψc, hψ0, fun X => ?_, ?_, hψe, fun f hf => ?_⟩
  · simp only [χ, ti_J_J, add_comm]
  · simp_rw [mul_pow]
    rw [integral_const_mul, ← hn, inv_pow, Real.sq_sqrt hn0.le, inv_mul_cancel₀ hn0.ne']
  · obtain ⟨X1, -, h1⟩ := (isCompact_univ (X := Tranche N)).exists_isMinOn Set.univ_nonempty hψc.continuousOn
    obtain ⟨X2, -, h2⟩ := (isCompact_univ (X := Tranche N)).exists_isMaxOn Set.univ_nonempty hψc.continuousOn
    exact ti_schur (ti_noyau_BM β) (fun X Y => (ti_noyau_pos β X Y).le) (ti_noyau_symm β) hψc.measurable (hψ0 X1)
      (fun X => ⟨isMinOn_iff.1 h1 X (Set.mem_univ X), isMaxOn_iff.1 h2 X (Set.mem_univ X)⟩) hlam hψe hf

end Fondamental

end Ecran
