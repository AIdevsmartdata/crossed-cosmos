import Mathlib

/-!
# L7, A3. Comparaison locale de Laplace et queues

Les fonctions sont réelles. On peut incorporer β dans les actions F et q.
La version pondérée sépare l'erreur sur l'action de celle sur le logarithme
du poids de la carte. Les deux estimations unilatérales peuvent employer
des domaines différents et un facteur de normalisation commun.

La limite se prend le long d'un filtre arbitraire. Le volume, l'espace
d'intégration, la mesure et le facteur de normalisation peuvent varier.
-/

open Filter MeasureTheory
open scoped Topology

namespace L7

/-- Une erreur additive sur l'action donne deux facteurs multiplicatifs. -/
theorem laplace_exp_bounds {F q ε : ℝ} (herr : |F - q| ≤ ε) :
    Real.exp (-ε) * Real.exp (-q) ≤ Real.exp (-F) ∧
    Real.exp (-F) ≤ Real.exp ε * Real.exp (-q) := by
  obtain ⟨hl, hu⟩ := abs_le.mp herr
  simp only [← Real.exp_add, Real.exp_le_exp]
  constructor <;> linarith

/-- Le facteur J peut inclure une densité de Haar et un quotient de poids
de jauge après extraction des constantes. Sa stricte positivité est requise. -/
theorem laplace_weighted_bounds {β F q J ε δ : ℝ} (herr : |F - q| ≤ ε)
    (hJ : 0 < J) (hlog : |Real.log J| ≤ δ) :
    Real.exp (-(|β| * ε + δ)) * Real.exp (-(β * q)) ≤ J * Real.exp (-(β * F)) ∧
    J * Real.exp (-(β * F)) ≤ Real.exp (|β| * ε + δ) * Real.exp (-(β * q)) := by
  have he : |(β * F - Real.log J) - β * q| ≤ |β| * ε + δ := by
    rw [show β * F - Real.log J - β * q = β * (F - q) + -Real.log J by ring]
    refine (abs_add_le _ _).trans (add_le_add ?_ ?_)
    · rw [abs_mul]
      exact mul_le_mul_of_nonneg_left herr (abs_nonneg _)
    · rwa [abs_neg]
  have h := laplace_exp_bounds he
  rw [neg_sub, sub_eq_add_neg, Real.exp_add, Real.exp_log hJ] at h
  exact h

section Integral

variable {X : Type*} [MeasurableSpace X] {μ : Measure X} {D : Set X}
  {f g F q J : X → ℝ} {β ε δ : ℝ}

/-- Il suffit d'une domination locale pour justifier l'intégrabilité du
poids à comparer. La mesurabilité n'est demandée que sur D. -/
theorem laplace_integrableOn (hD : MeasurableSet D)
    (hf : AEStronglyMeasurable f (μ.restrict D)) (hg : IntegrableOn g D μ)
    (hdom : ∀ x ∈ D, 0 ≤ f x ∧ f x ≤ Real.exp ε * g x) :
    IntegrableOn f D μ := by
  change Integrable g (μ.restrict D) at hg
  refine (hg.const_mul (Real.exp ε)).mono' hf ?_
  filter_upwards [ae_restrict_mem hD] with x hx
  rw [Real.norm_eq_abs, abs_of_nonneg (hdom x hx).1]
  exact (hdom x hx).2

/-- Comparaison pour deux densités sur D. Les bornes peuvent être données
presque partout, ce qui permet d'écarter le bord d'une carte de mesure nulle. -/
theorem laplace_compare_ae (hf : IntegrableOn f D μ) (hg : IntegrableOn g D μ)
    (hcomp : ∀ᵐ x ∂μ.restrict D, Real.exp (-ε) * g x ≤ f x ∧ f x ≤ Real.exp ε * g x) :
    Real.exp (-ε) * (∫ x in D, g x ∂μ) ≤ (∫ x in D, f x ∂μ) ∧
    (∫ x in D, f x ∂μ) ≤ Real.exp ε * (∫ x in D, g x ∂μ) := by
  change Integrable g (μ.restrict D) at hg
  constructor
  · rw [← integral_const_mul]
    exact integral_mono_ae (hg.const_mul _) hf (hcomp.mono fun _ hx => hx.1)
  · rw [← integral_const_mul]
    exact integral_mono_ae hf (hg.const_mul _) (hcomp.mono fun _ hx => hx.2)

/-- Comparaison sur D avec β déjà absorbé dans les deux actions. -/
theorem laplace_local (hD : MeasurableSet D)
    (hF : IntegrableOn (fun x => Real.exp (-F x)) D μ)
    (hq : IntegrableOn (fun x => Real.exp (-q x)) D μ)
    (herr : ∀ x ∈ D, |F x - q x| ≤ ε) :
    Real.exp (-ε) * (∫ x in D, Real.exp (-q x) ∂μ) ≤
      (∫ x in D, Real.exp (-F x) ∂μ) ∧
    (∫ x in D, Real.exp (-F x) ∂μ) ≤
      Real.exp ε * (∫ x in D, Real.exp (-q x) ∂μ) :=
  laplace_compare_ae (ε := ε) hF hq ((ae_restrict_mem hD).mono fun x hx =>
    laplace_exp_bounds (herr x hx))

/-- Version avec couplage explicite. Pour β ≥ 0 le coût est β ε. -/
theorem laplace_local_beta (hD : MeasurableSet D) (hβ : 0 ≤ β)
    (hF : IntegrableOn (fun x => Real.exp (-(β * F x))) D μ)
    (hq : IntegrableOn (fun x => Real.exp (-(β * q x))) D μ)
    (herr : ∀ x ∈ D, |F x - q x| ≤ ε) :
    Real.exp (-(β * ε)) * (∫ x in D, Real.exp (-(β * q x)) ∂μ) ≤
      (∫ x in D, Real.exp (-(β * F x)) ∂μ) ∧
    (∫ x in D, Real.exp (-(β * F x)) ∂μ) ≤
      Real.exp (β * ε) * (∫ x in D, Real.exp (-(β * q x)) ∂μ) := by
  refine laplace_local (F := fun x => β * F x) (q := fun x => β * q x)
    (ε := β * ε) hD hF hq ?_
  intro x hx
  rw [← mul_sub, abs_mul, abs_of_nonneg hβ]
  exact mul_le_mul_of_nonneg_left (herr x hx) hβ

/-- Version pondérée pour l'intégrale dans la carte de A3. -/
theorem laplace_local_weighted (hD : MeasurableSet D)
    (hF : IntegrableOn (fun x => J x * Real.exp (-(β * F x))) D μ)
    (hq : IntegrableOn (fun x => Real.exp (-(β * q x))) D μ)
    (herr : ∀ x ∈ D, |F x - q x| ≤ ε)
    (hJ : ∀ x ∈ D, 0 < J x) (hlog : ∀ x ∈ D, |Real.log (J x)| ≤ δ) :
    Real.exp (-(|β| * ε + δ)) * (∫ x in D, Real.exp (-(β * q x)) ∂μ) ≤
      (∫ x in D, J x * Real.exp (-(β * F x)) ∂μ) ∧
    (∫ x in D, J x * Real.exp (-(β * F x)) ∂μ) ≤
      Real.exp (|β| * ε + δ) * (∫ x in D, Real.exp (-(β * q x)) ∂μ) :=
  laplace_compare_ae (ε := |β| * ε + δ) hF hq ((ae_restrict_mem hD).mono fun x hx =>
    laplace_weighted_bounds (β := β) (herr x hx) (hJ x hx) (hlog x hx))

variable {c Z T : ℝ}

/-- Minorant. Une sous-région suffit. La seule queue soustraite est celle
de la référence g, à la même normalisation c que sa masse totale. -/
theorem laplace_lower (hD : MeasurableSet D) (hc : 0 ≤ c)
    (hf : IntegrableOn f D μ) (hg : Integrable g μ)
    (hcomp : ∀ x ∈ D, Real.exp (-ε) * g x ≤ f x)
    (hZ : c * (∫ x in D, f x ∂μ) ≤ Z) :
    Real.exp (-ε) * (c * (∫ x, g x ∂μ) - c * (∫ x in Dᶜ, g x ∂μ)) ≤ Z := by
  have h : Real.exp (-ε) * (∫ x in D, g x ∂μ) ≤ ∫ x in D, f x ∂μ := by
    rw [← integral_const_mul]
    exact setIntegral_mono_on (hg.const_mul _).integrableOn hf hD hcomp
  rw [← integral_add_compl hD hg, mul_add, add_sub_cancel_right, mul_left_comm]
  exact (mul_le_mul_of_nonneg_left h hc).trans hZ

/-- Majorant. T est le coût extérieur, exprimé dans les unités de Z.
Aucune estimation de la queue gaussienne n'est nécessaire ici. -/
theorem laplace_upper (hD : MeasurableSet D) (hc : 0 ≤ c)
    (hf : IntegrableOn f D μ) (hg : Integrable g μ) (hg0 : ∀ x, 0 ≤ g x)
    (hcomp : ∀ x ∈ D, f x ≤ Real.exp ε * g x)
    (hZ : Z ≤ c * (∫ x in D, f x ∂μ) + T) :
    Z ≤ Real.exp ε * (c * (∫ x, g x ∂μ)) + T := by
  have h : (∫ x in D, f x ∂μ) ≤ Real.exp ε * (∫ x in D, g x ∂μ) := by
    rw [← integral_const_mul]
    exact setIntegral_mono_on hf (hg.const_mul _).integrableOn hD hcomp
  have hsub : (∫ x in D, g x ∂μ) ≤ ∫ x, g x ∂μ :=
    setIntegral_le_integral hg (ae_of_all _ hg0)
  rw [mul_left_comm]
  exact hZ.trans (add_le_add (mul_le_mul_of_nonneg_left
    (h.trans (mul_le_mul_of_nonneg_left hsub (Real.exp_pos _).le)) hc) le_rfl)

/-- Cas où les deux densités vivent sur le même espace. Leurs queues
sont gardées séparées pour que chaque sens utilise sa propre estimation. -/
theorem laplace_with_tails (hD : MeasurableSet D)
    (hf : Integrable f μ) (hg : Integrable g μ)
    (hf0 : ∀ x, 0 ≤ f x) (hg0 : ∀ x, 0 ≤ g x)
    (hcomp : ∀ x ∈ D, Real.exp (-ε) * g x ≤ f x ∧ f x ≤ Real.exp ε * g x) :
    Real.exp (-ε) * ((∫ x, g x ∂μ) - (∫ x in Dᶜ, g x ∂μ)) ≤ (∫ x, f x ∂μ) ∧
    (∫ x, f x ∂μ) ≤ Real.exp ε * (∫ x, g x ∂μ) + (∫ x in Dᶜ, f x ∂μ) := by
  have hsub : (∫ x in D, f x ∂μ) ≤ ∫ x, f x ∂μ :=
    setIntegral_le_integral hf (ae_of_all _ hf0)
  constructor
  · simpa only [one_mul] using laplace_lower hD (c := 1) zero_le_one hf.integrableOn hg
      (ε := ε) (fun x hx => (hcomp x hx).1) (Z := ∫ x, f x ∂μ) (by rwa [one_mul])
  · simpa only [one_mul] using laplace_upper hD (c := 1) zero_le_one hf.integrableOn hg hg0
      (ε := ε) (fun x hx => (hcomp x hx).2) (Z := ∫ x, f x ∂μ)
      (T := ∫ x in Dᶜ, f x ∂μ) (by simpa only [one_mul] using (integral_add_compl hD hf).symm.le)

/-- En dehors de D, on peut réserver une partie de l'action à la décroissance.
Pour une gaussienne, prendre q = F / 2 et a minorant de F / 2 sur Dᶜ. -/
theorem laplace_tail_bound {a : ℝ} (hD : MeasurableSet D)
    (hF : IntegrableOn (fun x => Real.exp (-F x)) Dᶜ μ)
    (hq : Integrable (fun x => Real.exp (-q x)) μ)
    (hgap : ∀ x ∉ D, a + q x ≤ F x) :
    (∫ x in Dᶜ, Real.exp (-F x) ∂μ) ≤ Real.exp (-a) * (∫ x, Real.exp (-q x) ∂μ) := by
  have hcomp (x : X) (hx : x ∈ Dᶜ) : Real.exp (-F x) ≤ Real.exp (-a) * Real.exp (-q x) := by
    rw [← Real.exp_add, ← neg_add]
    exact Real.exp_le_exp.mpr (neg_le_neg (hgap x hx))
  simpa only [one_mul, add_zero] using laplace_upper hD.compl (c := 1) zero_le_one
    hF hq (fun _ => (Real.exp_pos _).le) hcomp
    (Z := ∫ x in Dᶜ, Real.exp (-F x) ∂μ) (T := 0) (by simp)

/-- Le coût de l'intégrale auxiliaire peut dépendre de la dimension.
Si F est quadratique définie positive sur ℝᵈ et q = F / 2, l'identité
de changement d'échelle à fournir donne B = d log(2) / 2. -/
theorem laplace_tail_ratio_bound {a B : ℝ} (hD : MeasurableSet D)
    (hF : IntegrableOn (fun x => Real.exp (-F x)) Dᶜ μ)
    (hq : Integrable (fun x => Real.exp (-q x)) μ)
    (hgap : ∀ x ∉ D, a + q x ≤ F x)
    (hpos : 0 < ∫ x, Real.exp (-F x) ∂μ)
    (hcost : (∫ x, Real.exp (-q x) ∂μ) ≤ Real.exp B * (∫ x, Real.exp (-F x) ∂μ)) :
    (∫ x in Dᶜ, Real.exp (-F x) ∂μ) / (∫ x, Real.exp (-F x) ∂μ) ≤ Real.exp (B - a) := by
  rw [div_le_iff₀ hpos]
  calc
    _ ≤ Real.exp (-a) * (∫ x, Real.exp (-q x) ∂μ) := laplace_tail_bound hD hF hq hgap
    _ ≤ Real.exp (-a) * (Real.exp B * (∫ x, Real.exp (-F x) ∂μ)) :=
      mul_le_mul_of_nonneg_left hcost (Real.exp_pos _).le
    _ = _ := by rw [← mul_assoc, ← Real.exp_add, show -a + B = B - a by ring]

end Integral

/-- Encadrement relatif à volume fini. G est la référence normalisée,
S sa queue dans le minorant et T le coût extérieur du majorant. -/
theorem laplace_ratio_bounds {G Z S T δ ε : ℝ} (hG : 0 < G)
    (hl : Real.exp (-δ) * (G - S) ≤ Z) (hu : Z ≤ Real.exp ε * G + T) :
    Real.exp (-δ) * (1 - S / G) ≤ Z / G ∧ Z / G ≤ Real.exp ε + T / G := by
  constructor
  · calc
      _ = Real.exp (-δ) * (G - S) / G := by rw [mul_div_assoc, sub_div, div_self hG.ne']
      _ ≤ _ := div_le_div_of_nonneg_right hl hG.le
  · calc
      _ ≤ (Real.exp ε * G + T) / G := div_le_div_of_nonneg_right hu hG.le
      _ = _ := by rw [add_div, mul_div_assoc, div_self hG.ne', mul_one]

section Limit

variable {ι : Type*} {l : Filter ι} {G Z S T δ ε : ι → ℝ}

/-- Passage à la limite du rapport. Les deux erreurs locales et les deux
queues peuvent avoir des vitesses différentes. Aucune borne uniforme
strictement positive sur G n'est nécessaire. -/
theorem laplace_tendsto (hG : ∀ᶠ i in l, 0 < G i)
    (hl : ∀ᶠ i in l, Real.exp (-δ i) * (G i - S i) ≤ Z i)
    (hu : ∀ᶠ i in l, Z i ≤ Real.exp (ε i) * G i + T i)
    (hδ : Tendsto δ l (𝓝 0)) (hε : Tendsto ε l (𝓝 0))
    (hS : Tendsto (fun i => S i / G i) l (𝓝 0))
    (hT : Tendsto (fun i => T i / G i) l (𝓝 0)) :
    Tendsto (fun i => Z i / G i) l (𝓝 1) := by
  have hlo : Tendsto (fun i => Real.exp (-δ i) * (1 - S i / G i)) l (𝓝 1) := by
    simpa only [Function.comp_def, neg_zero, Real.exp_zero, sub_zero, one_mul] using
      ((Real.continuous_exp.tendsto _).comp hδ.neg).mul
        ((tendsto_const_nhds (x := (1 : ℝ))).sub hS)
  have hup : Tendsto (fun i => Real.exp (ε i) + T i / G i) l (𝓝 1) := by
    simpa only [Function.comp_def, Real.exp_zero, add_zero] using
      ((Real.continuous_exp.tendsto _).comp hε).add hT
  have hboth : ∀ᶠ i in l, Real.exp (-δ i) * (1 - S i / G i) ≤ Z i / G i ∧
      Z i / G i ≤ Real.exp (ε i) + T i / G i := by
    filter_upwards [hG, hl, hu] with i hi hi₁ hi₂
    exact laplace_ratio_bounds hi hi₁ hi₂
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' hlo hup
    (hboth.mono fun _ h => h.1) (hboth.mono fun _ h => h.2)

/-- Pour la queue extérieure de A3, on peut prendre B = C V log β et
W = c w². Le préfacteur κ commun peut varier sans aucune borne de taille. -/
theorem laplace_tail_tendsto {κ B W : ι → ℝ}
    (hκ : ∀ᶠ i in l, 0 < κ i)
    (hG : ∀ᶠ i in l, κ i * Real.exp (-B i) ≤ G i)
    (hT : ∀ᶠ i in l, 0 ≤ T i ∧ T i ≤ κ i * Real.exp (-W i))
    (hgap : Tendsto (fun i => B i - W i) l atBot) :
    Tendsto (fun i => T i / G i) l (𝓝 0) := by
  have hpos : ∀ᶠ i in l, 0 < G i := by
    filter_upwards [hκ, hG] with i hi hgi
    exact (mul_pos hi (Real.exp_pos _)).trans_le hgi
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds
    (Real.tendsto_exp_atBot.comp hgap) ?_ ?_
  · filter_upwards [hpos, hT] with i hi hti
    exact div_nonneg hti.1 hi.le
  · filter_upwards [hpos, hG, hT] with i hi hgi hti
    change T i / G i ≤ Real.exp (B i - W i)
    rw [div_le_iff₀ hi]
    calc
      _ ≤ κ i * Real.exp (-W i) := hti.2
      _ = Real.exp (B i - W i) * (κ i * Real.exp (-B i)) := by
        rw [mul_left_comm, ← Real.exp_add, show B i - W i + -B i = -W i by ring]
      _ ≤ _ := mul_le_mul_of_nonneg_left hgi (Real.exp_pos _).le

/-- Version directement applicable aux intégrales sur une famille d'espaces.
Les erreurs de queue sont toutes deux rapportées à la masse totale de g. -/
theorem laplace_integral_tendsto
    {X : ι → Type*} [∀ i, MeasurableSpace (X i)]
    {μ : ∀ i, Measure (X i)} {D : ∀ i, Set (X i)} {f g : ∀ i, X i → ℝ}
    (hD : ∀ᶠ i in l, MeasurableSet (D i))
    (hf : ∀ᶠ i in l, Integrable (f i) (μ i)) (hg : ∀ᶠ i in l, Integrable (g i) (μ i))
    (hf0 : ∀ᶠ i in l, ∀ x, 0 ≤ f i x) (hg0 : ∀ᶠ i in l, ∀ x, 0 ≤ g i x)
    (hG : ∀ᶠ i in l, 0 < ∫ x, g i x ∂μ i)
    (hcomp : ∀ᶠ i in l, ∀ x ∈ D i,
      Real.exp (-ε i) * g i x ≤ f i x ∧ f i x ≤ Real.exp (ε i) * g i x)
    (hε : Tendsto ε l (𝓝 0))
    (hS : Tendsto (fun i => (∫ x in (D i)ᶜ, g i x ∂μ i) / (∫ x, g i x ∂μ i)) l (𝓝 0))
    (hT : Tendsto (fun i => (∫ x in (D i)ᶜ, f i x ∂μ i) / (∫ x, g i x ∂μ i)) l (𝓝 0)) :
    Tendsto (fun i => (∫ x, f i x ∂μ i) / (∫ x, g i x ∂μ i)) l (𝓝 1) := by
  have hboth : ∀ᶠ i in l,
      Real.exp (-ε i) * ((∫ x, g i x ∂μ i) - (∫ x in (D i)ᶜ, g i x ∂μ i)) ≤
        (∫ x, f i x ∂μ i) ∧
      (∫ x, f i x ∂μ i) ≤ Real.exp (ε i) * (∫ x, g i x ∂μ i) +
        (∫ x in (D i)ᶜ, f i x ∂μ i) := by
    filter_upwards [hD, hf, hg, hf0, hg0, hcomp] with i hi hfi hgi hfi₀ hgi₀ hci
    exact laplace_with_tails hi hfi hgi hfi₀ hgi₀ hci
  exact laplace_tendsto (G := fun i => ∫ x, g i x ∂μ i) (Z := fun i => ∫ x, f i x ∂μ i)
    (S := fun i => ∫ x in (D i)ᶜ, g i x ∂μ i) (T := fun i => ∫ x in (D i)ᶜ, f i x ∂μ i)
    hG (hboth.mono fun _ h => h.1) (hboth.mono fun _ h => h.2) hε hε hS hT

end Limit

end L7
