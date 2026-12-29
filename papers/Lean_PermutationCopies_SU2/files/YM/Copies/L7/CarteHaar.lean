import Mathlib

/-!
# L7. Contrôle du poids de la carte, lemme 5.2

Le carré du rayon est la somme non normalisée des carrés. La majoration
par cette somme évite un facteur de volume sur la boule euclidienne.
La formule exacte de changement de variables est traitée dans Carte.lean.
-/

open Filter MeasureTheory
open scoped Topology

noncomputable section
namespace L7

variable {E : Type*} [NormedAddCommGroup E] {I : Type*} [Fintype I]

/-- Densité au centre de la carte d'un seul quaternion. -/
def haarC : ℝ := (2 * Real.pi ^ 2)⁻¹

theorem haarC_pos : 0 < haarC := by unfold haarC; positivity

/-- Densité divisée par sa valeur à l'origine. -/
def haarJ (x : E) : ℝ := (Real.sqrt (1 - ‖x‖ ^ 2))⁻¹

/-- Produit sur les sites ou sur les liens. -/
def haarProd (x : I → E) : ℝ := ∏ i, haarJ (x i)

@[simp] theorem haarJ_zero : haarJ (0 : E) = 1 := by simp [haarJ]

@[simp] theorem haarProd_zero : haarProd (0 : I → E) = 1 := by simp [haarProd]

theorem haarJ_pos {x : E} (hx : ‖x‖ ^ 2 < 1) : 0 < haarJ x :=
  inv_pos.mpr (Real.sqrt_pos.mpr (sub_pos.mpr hx))

theorem haarJ_log {x : E} (hx : ‖x‖ ^ 2 ≤ 1 / 2) :
    0 ≤ Real.log (haarJ x) ∧ Real.log (haarJ x) ≤ ‖x‖ ^ 2 := by
  have hp : 0 < 1 - ‖x‖ ^ 2 := by linarith
  have ha := Real.log_le_sub_one_of_pos hp
  have hb := Real.log_le_sub_one_of_pos (inv_pos.mpr hp)
  rw [Real.log_inv] at hb
  have hc : (1 - ‖x‖ ^ 2)⁻¹ ≤ 2 * ‖x‖ ^ 2 + 1 := by
    rw [← one_div, div_le_iff₀ hp]
    nlinarith [mul_nonneg (sq_nonneg ‖x‖) (sub_nonneg.mpr hx)]
  rw [haarJ, Real.log_inv, Real.log_sqrt hp.le]
  constructor <;> linarith [sq_nonneg ‖x‖]

theorem haarProd_factor (x : I → E) :
    ∏ i, (haarC * haarJ (x i)) = haarC ^ Fintype.card I * haarProd x := by
  rw [Finset.prod_mul_distrib, Finset.prod_const, Finset.card_univ, haarProd]

theorem haarProd_log {x : I → E} (hx : ∀ i, ‖x i‖ ^ 2 ≤ 1 / 2) :
    0 < haarProd x ∧ 0 ≤ Real.log (haarProd x) ∧
      Real.log (haarProd x) ≤ ∑ i, ‖x i‖ ^ 2 := by
  have hp (i : I) := haarJ_pos ((hx i).trans_lt (by norm_num : (1 : ℝ) / 2 < 1))
  unfold haarProd
  refine ⟨Finset.prod_pos (fun i _ => hp i), ?_⟩
  rw [Real.log_prod fun i _ => (hp i).ne']
  exact ⟨Finset.sum_nonneg fun i _ => (haarJ_log (hx i)).1,
    Finset.sum_le_sum fun i _ => (haarJ_log (hx i)).2⟩

/-- Les deux hypothèses demandées sur le poids par laplace_local_weighted. -/
theorem haarProd_ball {x : I → E} {H : ℝ}
    (hH : H ^ 2 ≤ 1 / 2) (hx : ∑ i, ‖x i‖ ^ 2 ≤ H ^ 2) :
    0 < haarProd x ∧ |Real.log (haarProd x)| ≤ H ^ 2 := by
  have hi (i : I) : ‖x i‖ ^ 2 ≤ 1 / 2 :=
    (Finset.single_le_sum (f := fun j => ‖x j‖ ^ 2) (fun j _ => sq_nonneg _)
      (Finset.mem_univ i)).trans (hx.trans hH)
  obtain ⟨hp, hl, hu⟩ := haarProd_log hi
  exact ⟨hp, by rw [abs_of_nonneg hl]; exact hu.trans hx⟩

/-- Variante pour une boîte de rayon R par variable. -/
theorem haarProd_box {x : I → E} {R : ℝ} (hR : R ^ 2 ≤ 1 / 2) (hx : ∀ i, ‖x i‖ ≤ R) :
    0 < haarProd x ∧ 0 ≤ Real.log (haarProd x) ∧
      Real.log (haarProd x) ≤ Fintype.card I * R ^ 2 := by
  have hi (i : I) : ‖x i‖ ^ 2 ≤ R ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (hx i) _
  obtain ⟨hp, hl, hu⟩ := haarProd_log (fun i => (hi i).trans hR)
  refine ⟨hp, hl, hu.trans ?_⟩
  simpa using (Finset.sum_le_sum (s := Finset.univ) (fun i _ => hi i))

theorem haarProd_bounds {x : I → E} {δ : ℝ}
    (hx : ∀ i, ‖x i‖ ^ 2 ≤ 1 / 2) (hδ : ∑ i, ‖x i‖ ^ 2 ≤ δ) :
    1 ≤ haarProd x ∧ haarProd x ≤ Real.exp δ := by
  obtain ⟨hp, hl, hu⟩ := haarProd_log hx
  have h₁ := Real.exp_le_exp.mpr hl
  have h₂ := Real.exp_le_exp.mpr (hu.trans hδ)
  rw [Real.exp_zero, Real.exp_log hp] at h₁
  rw [Real.exp_log hp] at h₂
  exact ⟨h₁, h₂⟩

section Integral

variable {X : Type*} [MeasurableSpace X] {μ : Measure X} {D : Set X}
  {φ : X → I → E} {f : X → ℝ} {δ : ℝ}

/-- Une majoration sur D suffit pour intégrer le produit de jacobiens.
Seule l'intégrabilité de la densité de référence est supposée. -/
theorem haarProd_integral (hD : MeasurableSet D)
    (hf : IntegrableOn f D μ) (hpos : ∀ x ∈ D, 0 ≤ f x)
    (hmeas : AEStronglyMeasurable (fun x => haarProd (φ x)) (μ.restrict D))
    (hφ : ∀ x ∈ D, ∀ i, ‖φ x i‖ ^ 2 ≤ 1 / 2)
    (hδ : ∀ x ∈ D, ∑ i, ‖φ x i‖ ^ 2 ≤ δ) :
    IntegrableOn (fun x => haarProd (φ x) * f x) D μ ∧
      (∫ x in D, f x ∂μ) ≤ (∫ x in D, haarProd (φ x) * f x ∂μ) ∧
      (∫ x in D, haarProd (φ x) * f x ∂μ) ≤ Real.exp δ * (∫ x in D, f x ∂μ) := by
  change Integrable f (μ.restrict D) at hf
  have hb (x : X) (hx : x ∈ D) :
      f x ≤ haarProd (φ x) * f x ∧ haarProd (φ x) * f x ≤ Real.exp δ * f x := by
    obtain ⟨hl, hu⟩ := haarProd_bounds (hφ x hx) (hδ x hx)
    exact ⟨le_mul_of_one_le_left (hpos x hx) hl, mul_le_mul_of_nonneg_right hu (hpos x hx)⟩
  have hi : Integrable (fun x => haarProd (φ x) * f x) (μ.restrict D) := by
    refine (hf.const_mul (Real.exp δ)).mono' (hmeas.mul hf.aestronglyMeasurable) ?_
    filter_upwards [ae_restrict_mem hD] with x hx
    rw [Real.norm_eq_abs, abs_of_nonneg ((hpos x hx).trans (hb x hx).1)]
    exact (hb x hx).2
  refine ⟨hi, integral_mono_ae hf hi ?_, ?_⟩
  · exact (ae_restrict_mem hD).mono fun x hx => (hb x hx).1
  · rw [← integral_const_mul]
    exact integral_mono_ae hi (hf.const_mul _) ((ae_restrict_mem hD).mono fun x hx => (hb x hx).2)

end Integral

/-- Limite sur une famille d'espaces de dimensions variables. -/
theorem haarProd_tendsto {α : Type*} {l : Filter α} {ι : α → Type*}
    [∀ a, Fintype (ι a)] {x : ∀ a, ι a → E} {δ : α → ℝ}
    (hs : ∀ᶠ a in l, ∑ i, ‖x a i‖ ^ 2 ≤ δ a) (hδ : Tendsto δ l (𝓝 0)) :
    Tendsto (fun a => haarProd (x a)) l (𝓝 1) := by
  have hu : Tendsto (fun a => Real.exp (δ a)) l (𝓝 1) := by
    simpa only [Function.comp_def, Real.exp_zero] using (Real.continuous_exp.tendsto _).comp hδ
  have hb : ∀ᶠ a in l, 1 ≤ haarProd (x a) ∧ haarProd (x a) ≤ Real.exp (δ a) := by
    filter_upwards [hs, hδ.eventually (gt_mem_nhds (by norm_num : (0 : ℝ) < 1 / 2))] with a ha hd
    exact haarProd_bounds (fun i =>
      (Finset.single_le_sum (f := fun j => ‖x a j‖ ^ 2) (fun _ _ => sq_nonneg _)
        (Finset.mem_univ i)).trans (ha.trans hd.le)) ha
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hu
    (hb.mono fun _ h => h.1) (hb.mono fun _ h => h.2)

#print axioms haarProd_ball
#print axioms haarProd_integral
#print axioms haarProd_tendsto

end L7
