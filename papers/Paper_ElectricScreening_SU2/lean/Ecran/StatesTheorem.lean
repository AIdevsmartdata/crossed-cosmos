/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Complex functions, the published constant, and Theorem 1.1 of the text in full.
Part 26 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.StatesAbsolute
/-! # Théorème 1.1 du texte (doi 10.5281/zenodo.25694870) : énoncés pour les états infinis

« Let `β ≥ 1` and let `μ` be a periodic limit. Suppose `F, G` are local, square integrable and at least one of them is odd under `J`. Take a spatial coordinate `j` and
an integer `t ≥ 0`. If `F` is supported on `x_j ≤ 0` and `G` on `x_j ≥ t`, counting both ends of a link, then
`|μ(F̄ G) - conj μ(F) · μ(G)| ≤ e^{-c_d t/β} ‖F‖ ‖G‖`. The same estimate holds, with the corresponding means and norms, in every translation-invariant probability
state absolutely continuous with respect to a periodic limit at that `β`. »

* `ecrantage_etats`, `ecrantage_periodique` : ces deux phrases, avec la constante `kappa d ≥ c_d` ; `ecrantage_etats_publie`, `ecrantage_periodique_publie` : avec `c_d`.
* `theoreme_1_1` : le théorème entier, avec sa dernière phrase (opérateur de transfert, module `OddGap`) et l'existence des limites périodiques.
* Plus général que le texte : `F` et `G` ne sont pas supposées locales, seulement mesurables presque partout pour la tribu de leur demi-espace ; l'imparité est
  demandée presque partout ; pour `ν`, l'invariance par les translations de l'axe `j` suffit. -/
open MeasureTheory Filter Topology
open scoped BigOperators ComplexConjugate ENNReal
noncomputable section
namespace Ecran
variable {d : ℕ}

/-- **Du réel au complexe** : une forme bilinéaire réelle et sa complexifiée ont la même norme. On tourne `G` d'une phase `u` qui rend l'intégrale positive, puis
`Re (F̄ u G) = Re F · Re (u G) + Im F · Im (u G)`. -/
theorem ep_complexe {Ω : Type*} [MeasurableSpace Ω] {ρ : Measure Ω} {F G : Ω → ℂ} (hF : MemLp F 2 ρ) (hG : MemLp G 2 ρ) {K : ℝ} (hK : 0 ≤ K)
    (h : ∀ u : ℂ, |∫ ω, (F ω).re * (u * G ω).re ∂ρ| ≤ K * √(∫ ω, (F ω).re ^ 2 ∂ρ) * √(∫ ω, (u * G ω).re ^ 2 ∂ρ) ∧
      |∫ ω, (F ω).im * (u * G ω).im ∂ρ| ≤ K * √(∫ ω, (F ω).im ^ 2 ∂ρ) * √(∫ ω, (u * G ω).im ^ 2 ∂ρ)) :
    ‖∫ ω, conj (F ω) * G ω ∂ρ‖ ≤ K * √(∫ ω, ‖F ω‖ ^ 2 ∂ρ) * √(∫ ω, ‖G ω‖ ^ 2 ∂ρ) := by
  obtain ⟨u, hu1, hu2⟩ := Complex.exists_norm_eq_mul_self (∫ ω, conj (F ω) * G ω ∂ρ)
  obtain ⟨h1, h2⟩ := h u
  have hH : MemLp (fun ω => u * G ω) 2 ρ := hG.const_mul u
  have iF1 : MemLp (fun ω => (F ω).re) 2 ρ := hF.re
  have iF2 : MemLp (fun ω => (F ω).im) 2 ρ := hF.im
  have iH1 : MemLp (fun ω => (u * G ω).re) 2 ρ := hH.re
  have iH2 : MemLp (fun ω => (u * G ω).im) 2 ρ := hH.im
  have hi : Integrable (fun ω => conj (F ω) * (u * G ω)) ρ := hF.star.integrable_mul hH
  have e1 : ‖∫ ω, conj (F ω) * G ω ∂ρ‖ = ∫ ω, (F ω).re * (u * G ω).re ∂ρ + ∫ ω, (F ω).im * (u * G ω).im ∂ρ := by
    have h3 : ((‖∫ ω, conj (F ω) * G ω ∂ρ‖ : ℝ) : ℂ) = ∫ ω, conj (F ω) * (u * G ω) ∂ρ := by
      rw [hu2, ← integral_const_mul]
      exact integral_congr_ae (ae_of_all _ fun ω => by ring)
    have h4 : ‖∫ ω, conj (F ω) * G ω ∂ρ‖ = (∫ ω, conj (F ω) * (u * G ω) ∂ρ).re := by rw [← h3, Complex.ofReal_re]
    have h5 : (∫ ω, conj (F ω) * (u * G ω) ∂ρ).re = ∫ ω, (conj (F ω) * (u * G ω)).re ∂ρ := (integral_re hi).symm
    have i5 : Integrable (fun ω => (F ω).re * (u * G ω).re) ρ := iF1.integrable_mul iH1
    have i6 : Integrable (fun ω => (F ω).im * (u * G ω).im) ρ := iF2.integrable_mul iH2
    rw [h4, h5, ← integral_add i5 i6]
    refine integral_congr_ae (ae_of_all _ fun ω => ?_)
    beta_reduce
    rw [Complex.mul_re, Complex.conj_re, Complex.conj_im]
    ring
  have hn : ∀ {A : Ω → ℂ}, MemLp A 2 ρ → ∫ ω, ‖A ω‖ ^ 2 ∂ρ = ∫ ω, (A ω).re ^ 2 ∂ρ + ∫ ω, (A ω).im ^ 2 ∂ρ := by
    intro A hA
    have i1 : MemLp (fun ω => (A ω).re) 2 ρ := hA.re
    have i2 : MemLp (fun ω => (A ω).im) 2 ρ := hA.im
    rw [← integral_add i1.integrable_sq i2.integrable_sq]
    refine integral_congr_ae (ae_of_all _ fun ω => ?_)
    beta_reduce
    rw [Complex.sq_norm, Complex.normSq_apply]
    ring
  have e2 : ∫ ω, ‖G ω‖ ^ 2 ∂ρ = ∫ ω, (u * G ω).re ^ 2 ∂ρ + ∫ ω, (u * G ω).im ^ 2 ∂ρ := by
    rw [← hn hH]
    refine integral_congr_ae (ae_of_all _ fun ω => ?_)
    beta_reduce
    rw [norm_mul, hu1, one_mul]
  rw [e1, hn hF, e2]
  have p1 : 0 ≤ ∫ ω, (F ω).re ^ 2 ∂ρ := integral_nonneg fun ω => sq_nonneg _
  have p2 : 0 ≤ ∫ ω, (F ω).im ^ 2 ∂ρ := integral_nonneg fun ω => sq_nonneg _
  have p3 : 0 ≤ ∫ ω, (u * G ω).re ^ 2 ∂ρ := integral_nonneg fun ω => sq_nonneg _
  have p4 : 0 ≤ ∫ ω, (u * G ω).im ^ 2 ∂ρ := integral_nonneg fun ω => sq_nonneg _
  -- Cauchy–Schwarz dans le plan
  have cs : √(∫ ω, (F ω).re ^ 2 ∂ρ) * √(∫ ω, (u * G ω).re ^ 2 ∂ρ) + √(∫ ω, (F ω).im ^ 2 ∂ρ) * √(∫ ω, (u * G ω).im ^ 2 ∂ρ)
      ≤ √(∫ ω, (F ω).re ^ 2 ∂ρ + ∫ ω, (F ω).im ^ 2 ∂ρ) * √(∫ ω, (u * G ω).re ^ 2 ∂ρ + ∫ ω, (u * G ω).im ^ 2 ∂ρ) := by
    rw [← Real.sqrt_mul (add_nonneg p1 p2)]
    refine Real.le_sqrt_of_sq_le ?_
    nlinarith [sq_nonneg (√(∫ ω, (F ω).re ^ 2 ∂ρ) * √(∫ ω, (u * G ω).im ^ 2 ∂ρ) - √(∫ ω, (F ω).im ^ 2 ∂ρ) * √(∫ ω, (u * G ω).re ^ 2 ∂ρ)),
      Real.sq_sqrt p1, Real.sq_sqrt p2, Real.sq_sqrt p3, Real.sq_sqrt p4]
  calc _ ≤ K * √(∫ ω, (F ω).re ^ 2 ∂ρ) * √(∫ ω, (u * G ω).re ^ 2 ∂ρ) + K * √(∫ ω, (F ω).im ^ 2 ∂ρ) * √(∫ ω, (u * G ω).im ^ 2 ∂ρ) :=
        add_le_add ((le_abs_self _).trans h1) ((le_abs_self _).trans h2)
    _ = K * (√(∫ ω, (F ω).re ^ 2 ∂ρ) * √(∫ ω, (u * G ω).re ^ 2 ∂ρ) + √(∫ ω, (F ω).im ^ 2 ∂ρ) * √(∫ ω, (u * G ω).im ^ 2 ∂ρ)) := by ring
    _ ≤ K * (√(∫ ω, (F ω).re ^ 2 ∂ρ + ∫ ω, (F ω).im ^ 2 ∂ρ) * √(∫ ω, (u * G ω).re ^ 2 ∂ρ + ∫ ω, (u * G ω).im ^ 2 ∂ρ)) := mul_le_mul_of_nonneg_left cs hK
    _ = _ := by ring

section Enonces
variable {β : ℝ} {μ ν : Measure (ChampZ d)}

/-- Une fonction impaire est de moyenne nulle dans un état invariant par `J`. -/
theorem ep_moyenne_nulle (hJ : MeasurePreserving JZ ν ν) {F : ChampZ d → ℂ} (hF : AEStronglyMeasurable F ν) (ho : ∀ᵐ ω ∂ν, F (JZ ω) = -F ω) : ∫ ω, F ω ∂ν = 0 := by
  have h1 : ∫ ω, F (JZ ω) ∂ν = ∫ ω, F ω ∂ν := by
    conv_rhs => rw [← hJ.map_eq]
    rw [integral_map hJ.measurable.aemeasurable (by rw [hJ.map_eq]; exact hF)]
  have h2 : ∫ ω, F (JZ ω) ∂ν = -∫ ω, F ω ∂ν := by
    rw [← integral_neg]
    exact integral_congr_ae ho
  exact self_eq_neg.1 (h1.symm.trans h2)

/-- **(D) : inégalité (1.2) du texte**, avec `kappa d ≥ c_d`, dans tout état `ν` absolument continu par rapport à une limite périodique `μ` et invariant par les
translations de l'axe `j`. `F` lit les hauteurs `x_j ≤ 0`, `G` les hauteurs `x_j ≥ t` (les deux bouts d'un lien comptent), l'une des deux est impaire. -/
theorem ecrantage_etats (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) [IsProbabilityMeasure ν] (hνμ : ν ≪ μ) (j : Fin d)
    (hν : ∀ s : ℤ, ν.map (monte j s) = ν) (t : ℕ) {F G : ChampZ d → ℂ} (hF : MemLp F 2 ν) (hG : MemLp G 2 ν)
    (hFm : AEStronglyMeasurable[tribu {x | x j ≤ 0}] F ν) (hGm : AEStronglyMeasurable[tribu {x | (t : ℤ) ≤ x j}] G ν)
    (hodd : (∀ᵐ ω ∂ν, F (JZ ω) = -F ω) ∨ ∀ᵐ ω ∂ν, G (JZ ω) = -G ω) :
    ‖∫ ω, conj (F ω) * G ω ∂ν - conj (∫ ω, F ω ∂ν) * ∫ ω, G ω ∂ν‖
      ≤ Real.exp (-(kappa d * t / β)) * √(∫ ω, ‖F ω‖ ^ 2 ∂ν) * √(∫ ω, ‖G ω‖ ^ 2 ∂ν) := by
  have hJ := ep_etat_JZ hd hβ hμ hνμ j hν
  have hprod : conj (∫ ω, F ω ∂ν) * ∫ ω, G ω ∂ν = 0 := by
    rcases hodd with h | h
    · rw [ep_moyenne_nulle hJ hF.aestronglyMeasurable h, map_zero, zero_mul]
    · rw [ep_moyenne_nulle hJ hG.aestronglyMeasurable h, mul_zero]
  rw [hprod, sub_zero]
  refine ep_complexe hF hG (Real.exp_pos _).le fun u => ⟨?_, ?_⟩
  · refine ecrantage_etat_reel hd hβ hμ hνμ j hν t hF.re (hG.const_mul u).re (Complex.continuous_re.comp_aestronglyMeasurable hFm)
      ((Complex.continuous_re.comp (continuous_const.mul continuous_id)).comp_aestronglyMeasurable hGm) (hodd.imp (fun h => ?_) fun h => ?_)
    · filter_upwards [h] with ω hω
      rw [hω]
      exact Complex.neg_re _
    · filter_upwards [h] with ω hω
      rw [hω, mul_neg]
      exact Complex.neg_re _
  · refine ecrantage_etat_reel hd hβ hμ hνμ j hν t hF.im (hG.const_mul u).im (Complex.continuous_im.comp_aestronglyMeasurable hFm)
      ((Complex.continuous_im.comp (continuous_const.mul continuous_id)).comp_aestronglyMeasurable hGm) (hodd.imp (fun h => ?_) fun h => ?_)
    · filter_upwards [h] with ω hω
      rw [hω]
      exact Complex.neg_im _
    · filter_upwards [h] with ω hω
      rw [hω, mul_neg]
      exact Complex.neg_im _

/-- **(D) dans une limite périodique** : elle est elle-même un tel état. -/
theorem ecrantage_periodique (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) (t : ℕ) {F G : ChampZ d → ℂ} (hF : MemLp F 2 μ) (hG : MemLp G 2 μ)
    (hFm : AEStronglyMeasurable[tribu {x | x j ≤ 0}] F μ) (hGm : AEStronglyMeasurable[tribu {x | (t : ℤ) ≤ x j}] G μ)
    (hodd : (∀ᵐ ω ∂μ, F (JZ ω) = -F ω) ∨ ∀ᵐ ω ∂μ, G (JZ ω) = -G ω) :
    ‖∫ ω, conj (F ω) * G ω ∂μ - conj (∫ ω, F ω ∂μ) * ∫ ω, G ω ∂μ‖
      ≤ Real.exp (-(kappa d * t / β)) * √(∫ ω, ‖F ω‖ ^ 2 ∂μ) * √(∫ ω, ‖G ω‖ ^ 2 ∂μ) := by
  have := hμ.proba
  exact ecrantage_etats hd hβ hμ Measure.AbsolutelyContinuous.rfl j (fun s => (hμ.mp_decale _).map_eq) t hF hG hFm hGm hodd

/-- La constante publiée `c_d` est plus petite, donc la borne avec `c_d` suit. -/
theorem ep_constante (hd : 2 ≤ d) (hβ : 1 ≤ β) (t : ℕ) {A B : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B) :
    Real.exp (-(kappa d * t / β)) * A * B ≤ Real.exp (-(cPublie d * t / β)) * A * B := by
  have h1 : Real.exp (-(kappa d * t / β)) ≤ Real.exp (-(cPublie d * t / β)) :=
    Real.exp_le_exp.2 (neg_le_neg (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (cPublie_le_kappa hd) (Nat.cast_nonneg t)) (zero_le_one.trans hβ)))
  exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right h1 hA) hB

/-- **Théorème 1.1, seconde phrase**, avec la constante publiée `c_d` : « every translation-invariant probability state absolutely continuous with respect to a
periodic limit at that `β` ». -/
theorem ecrantage_etats_publie (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) [IsProbabilityMeasure ν] (hνμ : ν ≪ μ) (hν : ∀ z, ν.map (decale z) = ν)
    (j : Fin d) (t : ℕ) {F G : ChampZ d → ℂ} (hF : MemLp F 2 ν) (hG : MemLp G 2 ν)
    (hFm : AEStronglyMeasurable[tribu {x | x j ≤ 0}] F ν) (hGm : AEStronglyMeasurable[tribu {x | (t : ℤ) ≤ x j}] G ν)
    (hodd : (∀ᵐ ω ∂ν, F (JZ ω) = -F ω) ∨ ∀ᵐ ω ∂ν, G (JZ ω) = -G ω) :
    ‖∫ ω, conj (F ω) * G ω ∂ν - conj (∫ ω, F ω ∂ν) * ∫ ω, G ω ∂ν‖
      ≤ Real.exp (-(cPublie d * t / β)) * √(∫ ω, ‖F ω‖ ^ 2 ∂ν) * √(∫ ω, ‖G ω‖ ^ 2 ∂ν) :=
  (ecrantage_etats hd hβ hμ hνμ j (fun _ => hν _) t hF hG hFm hGm hodd).trans (ep_constante hd hβ t (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))

/-- **Théorème 1.1, première phrase**, avec la constante publiée `c_d`. -/
theorem ecrantage_periodique_publie (hd : 2 ≤ d) (hβ : 1 ≤ β) (hμ : LimitePeriodique β μ) (j : Fin d) (t : ℕ) {F G : ChampZ d → ℂ} (hF : MemLp F 2 μ)
    (hG : MemLp G 2 μ) (hFm : AEStronglyMeasurable[tribu {x | x j ≤ 0}] F μ) (hGm : AEStronglyMeasurable[tribu {x | (t : ℤ) ≤ x j}] G μ)
    (hodd : (∀ᵐ ω ∂μ, F (JZ ω) = -F ω) ∨ ∀ᵐ ω ∂μ, G (JZ ω) = -G ω) :
    ‖∫ ω, conj (F ω) * G ω ∂μ - conj (∫ ω, F ω ∂μ) * ∫ ω, G ω ∂μ‖
      ≤ Real.exp (-(cPublie d * t / β)) * √(∫ ω, ‖F ω‖ ^ 2 ∂μ) * √(∫ ω, ‖G ω‖ ^ 2 ∂μ) :=
  (ecrantage_periodique hd hβ hμ j t hF hG hFm hGm hodd).trans (ep_constante hd hβ t (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))

end Enonces

/-! ## La dernière phrase du théorème, pour des fonctions complexes -/

/-- **(C), fonctions complexes** : l'opérateur de transfert de noyau (4.1), sur l'espace `L²` complexe d'une tranche. Le noyau est réel : les parties réelle et
imaginaire se traitent séparément, à partir de `trou_impair_publie`. -/
theorem trou_impair_complexe {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)] (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) :
    ∃ (ψ : Tranche N → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ X, 0 < ψ X) ∧ (∀ X, ∫ Y, noyauT β X Y * ψ Y ∂mesT N = lam * ψ X) ∧
      (∀ f : Tranche N → ℂ, MemLp f 2 (mesT N) → ∫ X, ‖∫ Y, (noyauT β X Y : ℂ) * f Y ∂mesT N‖ ^ 2 ∂mesT N ≤ lam ^ 2 * ∫ X, ‖f X‖ ^ 2 ∂mesT N) ∧
      ∀ f : Tranche N → ℂ, MemLp f 2 (mesT N) → (∀ᵐ X ∂mesT N, f (J X) = -f X) →
        ∫ X, ‖∫ Y, (noyauT β X Y : ℂ) * f Y ∂mesT N‖ ^ 2 ∂mesT N ≤ (lam * Real.exp (-(cPublie (d + 2) / β))) ^ 2 * ∫ X, ‖f X‖ ^ 2 ∂mesT N := by
  have := lec_probaT (M := N)
  obtain ⟨ψ, lam, hlam, hψc, hψ0, hψe, hS, h⟩ := trou_impair_publie hN hβ
  have hK := ti_noyau_BM (N := N) β
  have key : ∀ {f : Tranche N → ℂ} {C : ℝ}, MemLp f 2 (mesT N) →
      ∫ X, (∫ Y, noyauT β X Y * (f Y).re ∂mesT N) ^ 2 ∂mesT N ≤ C * ∫ X, (f X).re ^ 2 ∂mesT N →
      ∫ X, (∫ Y, noyauT β X Y * (f Y).im ∂mesT N) ^ 2 ∂mesT N ≤ C * ∫ X, (f X).im ^ 2 ∂mesT N →
      ∫ X, ‖∫ Y, (noyauT β X Y : ℂ) * f Y ∂mesT N‖ ^ 2 ∂mesT N ≤ C * ∫ X, ‖f X‖ ^ 2 ∂mesT N := by
    intro f C hf h1 h2
    have i1 : MemLp (fun X => (f X).re) 2 (mesT N) := hf.re
    have i2 : MemLp (fun X => (f X).im) 2 (mesT N) := hf.im
    have j1 : Integrable (fun X => (f X).re) (mesT N) := i1.integrable one_le_two
    have j2 : Integrable (fun X => (f X).im) (mesT N) := i2.integrable one_le_two
    have e0 : ∀ X, ∫ Y, (noyauT β X Y : ℂ) * f Y ∂mesT N
        = ((∫ Y, noyauT β X Y * (f Y).re ∂mesT N : ℝ) : ℂ) + ((∫ Y, noyauT β X Y * (f Y).im ∂mesT N : ℝ) : ℂ) * Complex.I := by
      intro X
      rw [← integral_complex_ofReal, ← integral_complex_ofReal, ← integral_mul_const, ← integral_add (ti_section hK j1 X).ofReal ((ti_section hK j2 X).ofReal.mul_const _)]
      refine integral_congr_ae (ae_of_all _ fun Y => ?_)
      beta_reduce
      conv_lhs => rw [← Complex.re_add_im (f Y)]
      push_cast
      ring
    have e1 : ∀ a b : ℝ, ‖(a : ℂ) + (b : ℂ) * Complex.I‖ ^ 2 = a ^ 2 + b ^ 2 := fun a b => by
      rw [Complex.sq_norm, Complex.normSq_add_mul_I]
    have e2 : ∀ X, ‖f X‖ ^ 2 = (f X).re ^ 2 + (f X).im ^ 2 := fun X => by
      rw [← e1, Complex.re_add_im]
    simp_rw [e0, e1, e2]
    rw [integral_add (ti_image hK j1).integrable_sq (ti_image hK j2).integrable_sq, integral_add i1.integrable_sq i2.integrable_sq, mul_add]
    exact add_le_add h1 h2
  refine ⟨ψ, lam, hlam, hψc, hψ0, hψe, fun f hf => key hf (hS _ hf.re) (hS _ hf.im), fun f hf ho => key hf (h _ hf.re ?_) (h _ hf.im ?_)⟩
  · filter_upwards [ho] with X hX
    rw [hX]
    exact Complex.neg_re _
  · filter_upwards [ho] with X hX
    rw [hX]
    exact Complex.neg_im _

/-! ## Le théorème 1.1 -/

/-- **Théorème 1.1 du texte, en entier**, avec sa constante `c_d`, en dimension d'espace `d ≥ 2` (écrite ici `d + 2`), pour `β ≥ 1`.
1. Les limites périodiques existent. (Le texte ne le dit pas : ainsi le point 2 n'est pas vide.)
2. Pour toute limite périodique `μ`, et tout état `ν` invariant par translation et absolument continu par rapport à `μ` (dont `μ`), l'inégalité (1.2).
3. Sur toute section transverse périodique de côtés `≥ 4`, donc de dimension `d - 1`, l'opérateur de transfert, de noyau (4.1) `noyauT`, a un état fondamental `ψ`
   continu et strictement positif, de valeur propre `lam` égale à sa norme, et sa norme sur les fonctions impaires est au plus `lam · e^{-c_d/β}`. -/
theorem theoreme_1_1 {β : ℝ} (hβ : 1 ≤ β) :
    (∃ μ : Measure (ChampZ (d + 2)), LimitePeriodique β μ) ∧
    (∀ μ : Measure (ChampZ (d + 2)), LimitePeriodique β μ → (IsProbabilityMeasure μ ∧ μ ≪ μ ∧ ∀ z, μ.map (decale z) = μ) ∧
      ∀ ν : Measure (ChampZ (d + 2)), IsProbabilityMeasure ν → ν ≪ μ → (∀ z, ν.map (decale z) = ν) →
        ∀ (j : Fin (d + 2)) (t : ℕ) (F G : ChampZ (d + 2) → ℂ), MemLp F 2 ν → MemLp G 2 ν →
          AEStronglyMeasurable[tribu {x | x j ≤ 0}] F ν → AEStronglyMeasurable[tribu {x | (t : ℤ) ≤ x j}] G ν →
          ((∀ᵐ ω ∂ν, F (JZ ω) = -F ω) ∨ ∀ᵐ ω ∂ν, G (JZ ω) = -G ω) →
          ‖∫ ω, conj (F ω) * G ω ∂ν - conj (∫ ω, F ω ∂ν) * ∫ ω, G ω ∂ν‖
            ≤ Real.exp (-(cPublie (d + 2) * t / β)) * √(∫ ω, ‖F ω‖ ^ 2 ∂ν) * √(∫ ω, ‖G ω‖ ^ 2 ∂ν)) ∧
    ∀ (N : Fin (d + 1) → ℕ) [∀ i, NeZero (N i)], (∀ i, 4 ≤ N i) →
      ∃ (ψ : Tranche N → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ X, 0 < ψ X) ∧ (∀ X, ∫ Y, noyauT β X Y * ψ Y ∂mesT N = lam * ψ X) ∧
        (∀ f : Tranche N → ℂ, MemLp f 2 (mesT N) → ∫ X, ‖∫ Y, (noyauT β X Y : ℂ) * f Y ∂mesT N‖ ^ 2 ∂mesT N ≤ lam ^ 2 * ∫ X, ‖f X‖ ^ 2 ∂mesT N) ∧
        ∀ f : Tranche N → ℂ, MemLp f 2 (mesT N) → (∀ᵐ X ∂mesT N, f (J X) = -f X) →
          ∫ X, ‖∫ Y, (noyauT β X Y : ℂ) * f Y ∂mesT N‖ ^ 2 ∂mesT N ≤ (lam * Real.exp (-(cPublie (d + 2) / β))) ^ 2 * ∫ X, ‖f X‖ ^ 2 ∂mesT N := by
  refine ⟨existe_limite_periodique β, fun μ hμ => ⟨⟨hμ.proba, Measure.AbsolutelyContinuous.rfl, fun z => (hμ.mp_decale z).map_eq⟩, ?_⟩, fun N _ hN => trou_impair_complexe hN hβ⟩
  intro ν hν1 hνμ hν j t F G hF hG hFm hGm hodd
  exact ecrantage_etats_publie (by omega) hβ hμ hνμ hν j t hF hG hFm hGm hodd

end Ecran
