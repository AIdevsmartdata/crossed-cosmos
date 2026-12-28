/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Abstract kernels: ground state by iteration, Schur test, a trace inequality, roots and limits.
Part 13 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.TorusTrace
/-! # Trou du secteur impair, partie abstraite

Un noyau `K` symétrique sur un espace de probabilité, et ses puissances `itere`. Rien ici ne parle du tore (préfixe `ti_`).

1. Fonctions mesurables bornées (`ti_BM`) : tout y est intégrable, Fubini est libre.
2. Puissances du noyau, et inégalité (16) de PROOF.md (§ 12, étape 3) : `ti_trace_minoree`.
3. Vecteur de Perron d'un noyau continu strictement positif sur un compact (étape 1) : `ti_perron`, par itération normalisée.
4. Normes `L²` : le vecteur de Perron donne la norme de l'opérateur (test de Schur, `ti_schur`) ; trace des puissances ; racine (étape 5, `ti_racine`) ;
   `ti_impair` réunit les étapes 3 et 5 ; `ti_limite` est le passage à la limite de l'étape 6.

Haar3.lean [H] (Apache-2.0) contient des énoncés voisins (`iter_decomp`, 2880 ; `hs_iter_le`, 2747 ; `norm_pow_chain`, 3003 ; `existe_estPropre_norme`, 3331).
Rien n'en est copié : les preuves d'ici sont autres et n'emploient ni opérateurs de `L²` ni théorie spectrale. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran

/-! ## 1. Fonctions mesurables bornées -/

/-- Mesurable et bornée. -/
def ti_BM {Y : Type*} [MeasurableSpace Y] (f : Y → ℝ) : Prop := Measurable f ∧ ∃ C, ∀ y, |f y| ≤ C

section Bornees
variable {X Y Y' : Type*} [MeasurableSpace X] [MeasurableSpace Y] [MeasurableSpace Y'] {f g : Y → ℝ}

/-- Les fonctions mesurables bornées sont stables par les opérations usuelles. -/
theorem ti_BM.const (c : ℝ) : ti_BM fun _ : Y => c := ⟨measurable_const, |c|, fun _ => le_rfl⟩

theorem ti_BM.mul (hf : ti_BM f) (hg : ti_BM g) : ti_BM fun y => f y * g y := by
  obtain ⟨hf, C, hC⟩ := hf
  obtain ⟨hg, D, hD⟩ := hg
  refine ⟨hf.mul hg, C * D, fun y => ?_⟩
  rw [abs_mul]
  exact mul_le_mul (hC y) (hD y) (abs_nonneg _) ((abs_nonneg _).trans (hC y))

theorem ti_BM.add (hf : ti_BM f) (hg : ti_BM g) : ti_BM fun y => f y + g y := by
  obtain ⟨hf, C, hC⟩ := hf
  obtain ⟨hg, D, hD⟩ := hg
  exact ⟨hf.add hg, C + D, fun y => (abs_add_le _ _).trans (add_le_add (hC y) (hD y))⟩

theorem ti_BM.sub (hf : ti_BM f) (hg : ti_BM g) : ti_BM fun y => f y - g y := by
  obtain ⟨hf, C, hC⟩ := hf
  obtain ⟨hg, D, hD⟩ := hg
  exact ⟨hf.sub hg, C + D, fun y => (abs_sub _ _).trans (add_le_add (hC y) (hD y))⟩

theorem ti_BM.comp (hf : ti_BM f) {φ : Y' → Y} (hφ : Measurable φ) : ti_BM fun y => f (φ y) :=
  ⟨hf.1.comp hφ, hf.2.imp fun _ h y => h (φ y)⟩

theorem ti_BM.sq (hf : ti_BM f) : ti_BM fun y => f y ^ 2 := by
  simpa only [pow_two] using hf.mul hf

/-- Une fonction mesurable bornée est intégrable, et de carré intégrable, pour toute mesure finie. -/
theorem ti_BM.integrable (hf : ti_BM f) (ν : Measure Y) [IsFiniteMeasure ν] : Integrable f ν := by
  obtain ⟨hf, C, hC⟩ := hf
  exact Integrable.of_bound hf.aestronglyMeasurable C (ae_of_all _ fun y => (Real.norm_eq_abs _).trans_le (hC y))

theorem ti_BM.memLp (hf : ti_BM f) (ν : Measure Y) [IsFiniteMeasure ν] : MemLp f 2 ν := by
  obtain ⟨hf, C, hC⟩ := hf
  exact MemLp.of_bound hf.aestronglyMeasurable C (ae_of_all _ fun y => (Real.norm_eq_abs _).trans_le (hC y))

/-- Une fonction continue sur un compact est mesurable bornée. -/
theorem ti_BM_continue [TopologicalSpace Y] [CompactSpace Y] [OpensMeasurableSpace Y] (hf : Continuous f) : ti_BM f :=
  ⟨hf.measurable, (isCompact_univ.exists_bound_of_continuousOn hf.continuousOn).imp fun _ h y => h y (Set.mem_univ y)⟩

variable {μ : Measure X} [IsProbabilityMeasure μ]

/-- L'intégrale partielle d'une fonction mesurable bornée est mesurable bornée. -/
theorem ti_BM.integral {f : Y → X → ℝ} (hf : ti_BM fun p : Y × X => f p.1 p.2) : ti_BM fun y => ∫ x, f y x ∂μ := by
  obtain ⟨hf, C, hC⟩ := hf
  refine ⟨(hf.stronglyMeasurable.integral_prod_right' (ν := μ)).measurable, C, fun y => ?_⟩
  have h := norm_integral_le_of_norm_le_const (μ := μ) (f := fun x => f y x) (C := C) (ae_of_all _ fun x => (Real.norm_eq_abs _).trans_le (hC (y, x)))
  simpa only [Real.norm_eq_abs, probReal_univ, mul_one] using h

/-- Fubini pour une fonction mesurable bornée. -/
theorem ti_BM.swap {f : X → X → ℝ} (hf : ti_BM fun p : X × X => f p.1 p.2) : ∫ x, ∫ y, f x y ∂μ ∂μ = ∫ y, ∫ x, f x y ∂μ ∂μ :=
  integral_integral_swap (hf.integrable _)

/-- Une section d'un noyau mesurable borné. -/
theorem ti_BM.gauche {f : Y → X → ℝ} (hf : ti_BM fun p : Y × X => f p.1 p.2) (y : Y) : ti_BM fun x => f y x :=
  hf.comp (measurable_const.prodMk measurable_id)

theorem ti_BM.droite {f : Y → X → ℝ} (hf : ti_BM fun p : Y × X => f p.1 p.2) (x : X) : ti_BM fun y => f y x :=
  hf.comp (measurable_id.prodMk measurable_const)

/-- Un noyau mesurable borné, lu en deux points qui varient de façon mesurable. -/
theorem ti_BM.deux {A : X → X → ℝ} (hA : ti_BM fun p : X × X => A p.1 p.2) {u v : Y → X} (hu : Measurable u) (hv : Measurable v) :
    ti_BM fun y => A (u y) (v y) := hA.comp (hu.prodMk hv)

end Bornees

/-! ## 2. Puissances d'un noyau mesurable borné -/

section Puissances
variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ] {K : X → X → ℝ}

/-- Les puissances d'un noyau mesurable borné sont mesurables bornées. -/
theorem ti_itere_BM (hK : ti_BM fun p : X × X => K p.1 p.2) : ∀ n, ti_BM fun p : X × X => itere μ K n p.1 p.2
  | 0 => hK
  | n + 1 => by
    have h := ti_itere_BM hK n
    exact ti_BM.integral (f := fun (p : X × X) y => K p.1 y * itere μ K n y p.2)
      ((hK.deux (measurable_fst.comp measurable_fst) measurable_snd).mul (h.deux measurable_snd (measurable_snd.comp measurable_fst)))

/-- `K^{a+1} K^{b+1} = K^{a+b+2}`. -/
theorem ti_itere_add (hK : ti_BM fun p : X × X => K p.1 p.2) (b : ℕ) : ∀ (a : ℕ) (x z : X),
    itere μ K (a + b + 1) x z = ∫ y, itere μ K a x y * itere μ K b y z ∂μ
  | 0, x, z => by
    rw [Nat.zero_add]
    rfl
  | a + 1, x, z => by
    have ih := ti_itere_add hK b a
    have ha := ti_itere_BM (μ := μ) hK a
    have hb := ti_itere_BM (μ := μ) hK b
    rw [show a + 1 + b + 1 = (a + b + 1) + 1 by omega]
    change ∫ w, K x w * itere μ K (a + b + 1) w z ∂μ = ∫ y, (∫ w, K x w * itere μ K a w y ∂μ) * itere μ K b y z ∂μ
    simp_rw [ih, ← integral_const_mul, ← integral_mul_const]
    rw [ti_BM.swap (f := fun w y => K x w * (itere μ K a w y * itere μ K b y z))
      ((hK.deux measurable_const measurable_fst).mul ((ha.deux measurable_fst measurable_snd).mul (hb.deux measurable_snd measurable_const)))]
    simp_rw [mul_assoc]

/-- Les puissances d'un noyau symétrique sont symétriques. -/
theorem ti_itere_symm (hK : ti_BM fun p : X × X => K p.1 p.2) (hsym : ∀ x y, K x y = K y x) : ∀ (n : ℕ) (x y : X), itere μ K n x y = itere μ K n y x
  | 0, x, y => hsym x y
  | n + 1, x, y => by
    have ih := ti_itere_symm hK hsym n
    have h := ti_itere_add (μ := μ) hK 0 n y x
    rw [Nat.add_zero] at h
    rw [h]
    change ∫ w, K x w * itere μ K n w y ∂μ = ∫ w, itere μ K n y w * K w x ∂μ
    refine integral_congr_ae (ae_of_all _ fun w => ?_)
    beta_reduce
    rw [hsym x w, ih w y, mul_comm]

/-- Un vecteur propre de `K` est un vecteur propre des puissances. -/
theorem ti_itere_propre (hK : ti_BM fun p : X × X => K p.1 p.2) {ψ : X → ℝ} (hψ : ti_BM ψ) {lam : ℝ} (he : ∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x) :
    ∀ (n : ℕ) (x : X), ∫ y, itere μ K n x y * ψ y ∂μ = lam ^ (n + 1) * ψ x
  | 0, x => by rw [zero_add, pow_one]; exact he x
  | n + 1, x => by
    have ih := ti_itere_propre hK hψ he n
    have hn := ti_itere_BM (μ := μ) hK n
    change ∫ y, (∫ w, K x w * itere μ K n w y ∂μ) * ψ y ∂μ = _
    simp_rw [← integral_mul_const]
    rw [ti_BM.swap (f := fun y w => K x w * itere μ K n w y * ψ y)
      (((hK.deux measurable_const measurable_snd).mul (hn.deux measurable_snd measurable_fst)).mul (hψ.comp measurable_fst))]
    simp_rw [mul_assoc, integral_const_mul, ih]
    calc ∫ w, K x w * (lam ^ (n + 1) * ψ w) ∂μ = ∫ w, lam ^ (n + 1) * (K x w * ψ w) ∂μ := by
          refine integral_congr_ae (ae_of_all _ fun w => ?_)
          beta_reduce
          ring
      _ = lam ^ (n + 1 + 1) * ψ x := by rw [integral_const_mul, he]; ring

/-- La forme quadratique de `A²` est un carré : `⟨g, A² g⟩ = ‖A g‖²`. -/
theorem ti_forme {A : X → X → ℝ} (hA : ti_BM fun p : X × X => A p.1 p.2) (hAs : ∀ x y, A x y = A y x) {g : X → ℝ} (hg : ti_BM g) :
    ∫ x, ∫ y, g x * (∫ z, A x z * A z y ∂μ) * g y ∂μ ∂μ = ∫ z, (∫ y, A z y * g y ∂μ) ^ 2 ∂μ := by
  have hAg : ti_BM fun z => ∫ y, A z y * g y ∂μ := ti_BM.integral (f := fun z y => A z y * g y) (hA.mul (hg.comp measurable_snd))
  have h1 : ∀ x, ∫ y, g x * (∫ z, A x z * A z y ∂μ) * g y ∂μ = ∫ z, A z x * g x * ∫ y, A z y * g y ∂μ ∂μ := by
    intro x
    simp_rw [← integral_const_mul, ← integral_mul_const]
    rw [ti_BM.swap (f := fun y z => g x * (A x z * A z y) * g y)
      (((ti_BM.const (g x)).mul ((hA.deux measurable_const measurable_snd).mul (hA.deux measurable_snd measurable_fst))).mul (hg.comp measurable_fst))]
    refine integral_congr_ae (ae_of_all _ fun z => integral_congr_ae (ae_of_all _ fun y => ?_))
    beta_reduce
    rw [hAs x z]
    ring
  simp_rw [h1]
  rw [ti_BM.swap (f := fun x z => A z x * g x * ∫ y, A z y * g y ∂μ)
    (((hA.deux measurable_snd measurable_fst).mul (hg.comp measurable_fst)).mul (hAg.comp measurable_snd))]
  refine integral_congr_ae (ae_of_all _ fun z => ?_)
  beta_reduce
  rw [integral_mul_const, pow_two]

/-- **Inégalité (16)**, cœur abstrait. Avec `R = K^{b+1} - λ^{b+1} ψ ψ`, on a `K^{2b+2} = λ^{2b+2} ψ ψ + R R` ; le terme en `R` est
`∫ ‖K^{a+1} (F R(·, w))‖² dw ≥ 0`. -/
theorem ti_trace_minoree (hK : ti_BM fun p : X × X => K p.1 p.2) (hsym : ∀ x y, K x y = K y x) {ψ F : X → ℝ} (hψ : ti_BM ψ) (hF : ti_BM F)
    (hψ1 : ∫ x, ψ x ^ 2 ∂μ = 1) {lam : ℝ} (he : ∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x) (a b : ℕ) :
    lam ^ (2 * (b + 1)) * ∫ x, (∫ y, itere μ K a x y * (F y * ψ y) ∂μ) ^ 2 ∂μ
      ≤ ∫ x, ∫ y, F x * itere μ K (a + a + 1) x y * F y * itere μ K (b + b + 1) y x ∂μ ∂μ := by
  have hA := ti_itere_BM (μ := μ) hK a
  have hB := ti_itere_BM (μ := μ) hK b
  have hAA := ti_itere_BM (μ := μ) hK (a + a + 1)
  have hAs := ti_itere_symm (μ := μ) hK hsym a
  have hBs := ti_itere_symm (μ := μ) hK hsym b
  have heb := ti_itere_propre (μ := μ) hK hψ he b
  -- le reste `R`, symétrique et orthogonal à `ψ`
  let R : X → X → ℝ := fun y w => itere μ K b y w - lam ^ (b + 1) * (ψ y * ψ w)
  have hR : ti_BM fun p : X × X => R p.1 p.2 := hB.sub ((ti_BM.const _).mul ((hψ.comp measurable_fst).mul (hψ.comp measurable_snd)))
  have hRψ : ∀ y, ∫ w, R y w * ψ w ∂μ = 0 := by
    intro y
    have e : ∀ w, R y w * ψ w = itere μ K b y w * ψ w - lam ^ (b + 1) * ψ y * ψ w ^ 2 := fun w => by simp only [R]; ring
    simp_rw [e]
    rw [integral_sub (((hB.gauche y).mul hψ).integrable μ) ((((ti_BM.const _).mul hψ.sq)).integrable μ), heb, integral_const_mul, hψ1, mul_one, sub_self]
  have hBB : ∀ x y, itere μ K (b + b + 1) y x = lam ^ (2 * (b + 1)) * (ψ y * ψ x) + ∫ w, R x w * R y w ∂μ := by
    intro x y
    rw [ti_itere_add hK]
    have e : ∀ w, itere μ K b y w * itere μ K b w x = R x w * R y w + (lam ^ (b + 1) * ψ x * (R y w * ψ w)
        + (lam ^ (b + 1) * ψ y * (R x w * ψ w) + lam ^ (2 * (b + 1)) * (ψ y * ψ x) * ψ w ^ 2)) := by
      intro w
      rw [hBs w x]
      simp only [R]
      ring
    have b1 := (hR.gauche x).mul (hR.gauche y)
    have b2 := (ti_BM.const (lam ^ (b + 1) * ψ x)).mul ((hR.gauche y).mul hψ)
    have b3 := (ti_BM.const (lam ^ (b + 1) * ψ y)).mul ((hR.gauche x).mul hψ)
    have b4 := (ti_BM.const (lam ^ (2 * (b + 1)) * (ψ y * ψ x))).mul hψ.sq
    simp_rw [e]
    rw [integral_add (b1.integrable μ) ((b2.add (b3.add b4)).integrable μ), integral_add (b2.integrable μ) ((b3.add b4).integrable μ),
      integral_add (b3.integrable μ) (b4.integrable μ), integral_const_mul, integral_const_mul, integral_const_mul, hRψ, hRψ, hψ1]
    ring
  -- le terme en `ψ`, puis le terme en `R`
  have hFψ := hF.mul hψ
  have h1 := ti_forme (μ := μ) hA hAs hFψ
  have hRw : ∀ w, ti_BM fun y => F y * R y w := fun w => hF.mul (hR.droite w)
  have h2 := fun w => ti_forme (μ := μ) hA hAs (hRw w)
  simp_rw [← ti_itere_add (μ := μ) hK a a] at h1 h2
  let G : X → X → X → ℝ := fun x y w => F x * R x w * itere μ K (a + a + 1) x y * (F y * R y w)
  have hG : ti_BM fun p : (X × X) × X => G p.1.1 p.1.2 p.2 :=
    ((((hF.comp (measurable_fst.comp measurable_fst)).mul (hR.deux (measurable_fst.comp measurable_fst) measurable_snd)).mul (hAA.comp measurable_fst)).mul
      ((hF.comp (measurable_snd.comp measurable_fst)).mul (hR.deux (measurable_snd.comp measurable_fst) measurable_snd)))
  have h3 : ∫ x, ∫ y, ∫ w, G x y w ∂μ ∂μ ∂μ = ∫ w, ∫ x, ∫ y, G x y w ∂μ ∂μ ∂μ := by
    have e1 : ∀ x, ∫ y, ∫ w, G x y w ∂μ ∂μ = ∫ w, ∫ y, G x y w ∂μ ∂μ := fun x =>
      ti_BM.swap (f := fun y w => G x y w) (hG.comp ((measurable_const.prodMk measurable_fst).prodMk measurable_snd))
    simp_rw [e1]
    refine ti_BM.swap (f := fun x w => ∫ y, G x y w ∂μ) ?_
    exact ti_BM.integral (f := fun (p : X × X) y => G p.1 y p.2)
      (hG.comp (((measurable_fst.comp measurable_fst).prodMk measurable_snd).prodMk (measurable_snd.comp measurable_fst)))
  have h4 : 0 ≤ ∫ x, ∫ y, ∫ w, G x y w ∂μ ∂μ ∂μ := by
    rw [h3]
    refine integral_nonneg fun w => ?_
    change 0 ≤ ∫ x, ∫ y, F x * R x w * itere μ K (a + a + 1) x y * (F y * R y w) ∂μ ∂μ
    rw [h2]
    exact integral_nonneg fun z => sq_nonneg _
  have hP : ti_BM fun p : X × X => lam ^ (2 * (b + 1)) * (F p.1 * ψ p.1 * itere μ K (a + a + 1) p.1 p.2 * (F p.2 * ψ p.2)) :=
    (ti_BM.const _).mul (((hFψ.comp measurable_fst).mul hAA).mul (hFψ.comp measurable_snd))
  have hQ : ti_BM fun p : X × X => ∫ w, G p.1 p.2 w ∂μ := ti_BM.integral (f := fun (p : X × X) w => G p.1 p.2 w) hG
  have e : ∀ x y, F x * itere μ K (a + a + 1) x y * F y * itere μ K (b + b + 1) y x
      = lam ^ (2 * (b + 1)) * (F x * ψ x * itere μ K (a + a + 1) x y * (F y * ψ y)) + ∫ w, G x y w ∂μ := by
    intro x y
    have e' : ∀ w, G x y w = F x * itere μ K (a + a + 1) x y * F y * (R x w * R y w) := fun w => by simp only [G]; ring
    simp_rw [e']
    rw [hBB x y, integral_const_mul]
    ring
  have h5 : ∫ x, ∫ y, F x * itere μ K (a + a + 1) x y * F y * itere μ K (b + b + 1) y x ∂μ ∂μ
      = lam ^ (2 * (b + 1)) * (∫ x, ∫ y, F x * ψ x * itere μ K (a + a + 1) x y * (F y * ψ y) ∂μ ∂μ) + ∫ x, ∫ y, ∫ w, G x y w ∂μ ∂μ ∂μ := by
    simp_rw [e]
    have e2 : ∀ x, ∫ y, (lam ^ (2 * (b + 1)) * (F x * ψ x * itere μ K (a + a + 1) x y * (F y * ψ y)) + ∫ w, G x y w ∂μ) ∂μ
        = (∫ y, lam ^ (2 * (b + 1)) * (F x * ψ x * itere μ K (a + a + 1) x y * (F y * ψ y)) ∂μ) + ∫ y, ∫ w, G x y w ∂μ ∂μ := fun x =>
      integral_add ((hP.gauche (f := fun x y => lam ^ (2 * (b + 1)) * (F x * ψ x * itere μ K (a + a + 1) x y * (F y * ψ y))) x).integrable μ)
        ((hQ.gauche (f := fun x y => ∫ w, G x y w ∂μ) x).integrable μ)
    simp_rw [e2]
    rw [integral_add ((ti_BM.integral (f := fun x y => lam ^ (2 * (b + 1)) * (F x * ψ x * itere μ K (a + a + 1) x y * (F y * ψ y))) hP).integrable μ)
      ((ti_BM.integral (f := fun x y => ∫ w, G x y w ∂μ) hQ).integrable μ)]
    simp_rw [integral_const_mul]
  rw [h5, h1]
  linarith

end Puissances

/-! ## 3. Vecteur de Perron d'un noyau continu strictement positif

Itération `h ↦ K h / ∫ K h` : si `m h ≤ K h ≤ M h`, l'écart `M - m` est multiplié par `1 - ε/C` au plus à chaque pas (`ε ≤ K ≤ C`).
La suite converge donc uniformément. Ni compacité dans `L²`, ni théorie spectrale. -/

section Perron
variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [T2Space X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X]
  {μ : Measure X} [IsProbabilityMeasure μ] {K : X → X → ℝ}

omit [T2Space X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] in
/-- Un noyau continu strictement positif sur un compact est compris entre deux constantes strictement positives. -/
theorem ti_encadre [Nonempty X] (hK : Continuous fun p : X × X => K p.1 p.2) (hpos : ∀ x y, 0 < K x y) :
    ∃ ε C : ℝ, 0 < ε ∧ ∀ x y, ε ≤ K x y ∧ K x y ≤ C := by
  obtain ⟨p, -, hp⟩ := (isCompact_univ (X := X × X)).exists_isMinOn Set.univ_nonempty hK.continuousOn
  obtain ⟨q, -, hq⟩ := (isCompact_univ (X := X × X)).exists_isMaxOn Set.univ_nonempty hK.continuousOn
  exact ⟨K p.1 p.2, K q.1 q.2, hpos _ _, fun x y => ⟨isMinOn_iff.1 hp (x, y) (Set.mem_univ _), isMaxOn_iff.1 hq (x, y) (Set.mem_univ _)⟩⟩

/-- L'opérateur de noyau `K`. -/
def ti_op (μ : Measure X) (K : X → X → ℝ) (f : X → ℝ) (x : X) : ℝ := ∫ y, K x y * f y ∂μ

/-- L'image par `K` d'une fonction continue est continue. -/
theorem ti_op_continue (hK : Continuous fun p : X × X => K p.1 p.2) {f : X → ℝ} (hf : Continuous f) : Continuous (ti_op μ K f) :=
  lec_partielle (f := fun x y => K x y * f y) (hK.mul (hf.comp continuous_snd))

/-- Un pas de contraction : si `m f ≤ K f ≤ M f` avec `f ≥ 0` d'intégrale 1 et `a = ∫ K f`, alors `K f` vérifie le même encadrement avec
`m + (ε/C) (a - m)` et `M - (ε/C) (M - a)`. -/
theorem ti_contraction (hK : Continuous fun p : X × X => K p.1 p.2) {ε C : ℝ} (hε : 0 < ε) (hb : ∀ x y, ε ≤ K x y ∧ K x y ≤ C)
    {f : X → ℝ} (hf : Continuous f) (h0 : ∀ x, 0 ≤ f x) (h1 : ∫ x, f x ∂μ = 1) {m M : ℝ}
    (hm : ∀ x, m * f x ≤ ti_op μ K f x) (hM : ∀ x, ti_op μ K f x ≤ M * f x) (x : X) :
    (m + ε / C * ((∫ y, ti_op μ K f y ∂μ) - m)) * ti_op μ K f x ≤ ti_op μ K (ti_op μ K f) x ∧
      ti_op μ K (ti_op μ K f) x ≤ (M - ε / C * (M - ∫ y, ti_op μ K f y ∂μ)) * ti_op μ K f x := by
  have hC : 0 < C := hε.trans_le ((hb x x).1.trans (hb x x).2)
  have hg : Continuous (ti_op μ K f) := ti_op_continue hK hf
  have hKx : Continuous fun y => K x y := lec_noyau_continu hK continuous_const continuous_id
  have i1 : Integrable (fun y => K x y * ti_op μ K f y) μ := lec_integrable (hKx.mul hg)
  have i2 : ∀ c : ℝ, Integrable (fun y => c * (K x y * f y)) μ := fun c => lec_integrable (continuous_const.mul (hKx.mul hf))
  have i3 : ∀ c : ℝ, Integrable (fun y => c * f y) μ := fun c => lec_integrable (continuous_const.mul hf)
  have i4 : Integrable (fun y => ti_op μ K f y) μ := lec_integrable hg
  have g0 : 0 ≤ ti_op μ K f x := integral_nonneg fun y => mul_nonneg (hε.le.trans (hb x y).1) (h0 y)
  have gC : ti_op μ K f x ≤ C := by
    calc ti_op μ K f x ≤ ∫ y, C * f y ∂μ := integral_mono (lec_integrable (hKx.mul hf)) (lec_integrable (continuous_const.mul hf))
          fun y => mul_le_mul_of_nonneg_right (hb x y).2 (h0 y)
      _ = C := by rw [integral_const_mul, h1, mul_one]
  have g1 : ε / C * ti_op μ K f x ≤ ε := by
    rw [div_mul_eq_mul_div, div_le_iff₀ hC]
    exact mul_le_mul_of_nonneg_left gC hε.le
  -- minoration : on compare `K (g - m f)` à `ε ∫ (g - m f)`
  have hlow : ε * ((∫ y, ti_op μ K f y ∂μ) - m) ≤ ti_op μ K (ti_op μ K f) x - m * ti_op μ K f x := by
    have e1 : ti_op μ K (ti_op μ K f) x - m * ti_op μ K f x = ∫ y, K x y * (ti_op μ K f y - m * f y) ∂μ := by
      have : ∀ y, K x y * (ti_op μ K f y - m * f y) = K x y * ti_op μ K f y - m * (K x y * f y) := fun y => by ring
      simp_rw [this]
      rw [integral_sub i1 (i2 m), integral_const_mul]
      rfl
    have e2 : ε * ((∫ y, ti_op μ K f y ∂μ) - m) = ∫ y, ε * (ti_op μ K f y - m * f y) ∂μ := by
      rw [integral_const_mul, integral_sub i4 (i3 m), integral_const_mul, h1, mul_one]
    rw [e1, e2]
    exact integral_mono (lec_integrable (continuous_const.mul (hg.sub (continuous_const.mul hf)))) (lec_integrable (hKx.mul (hg.sub (continuous_const.mul hf))))
      fun y => mul_le_mul_of_nonneg_right (hb x y).1 (sub_nonneg.2 (hm y))
  have hup : ε * (M - ∫ y, ti_op μ K f y ∂μ) ≤ M * ti_op μ K f x - ti_op μ K (ti_op μ K f) x := by
    have e1 : M * ti_op μ K f x - ti_op μ K (ti_op μ K f) x = ∫ y, K x y * (M * f y - ti_op μ K f y) ∂μ := by
      have : ∀ y, K x y * (M * f y - ti_op μ K f y) = M * (K x y * f y) - K x y * ti_op μ K f y := fun y => by ring
      simp_rw [this]
      rw [integral_sub (i2 M) i1, integral_const_mul]
      rfl
    have e2 : ε * (M - ∫ y, ti_op μ K f y ∂μ) = ∫ y, ε * (M * f y - ti_op μ K f y) ∂μ := by
      rw [integral_const_mul, integral_sub (i3 M) i4, integral_const_mul, h1, mul_one]
    rw [e1, e2]
    exact integral_mono (lec_integrable (continuous_const.mul ((continuous_const.mul hf).sub hg))) (lec_integrable (hKx.mul ((continuous_const.mul hf).sub hg)))
      fun y => mul_le_mul_of_nonneg_right (hb x y).1 (sub_nonneg.2 (hM y))
  have ham : 0 ≤ (∫ y, ti_op μ K f y ∂μ) - m := by
    have h : ∫ y, m * f y ∂μ ≤ ∫ y, ti_op μ K f y ∂μ := integral_mono (lec_integrable (continuous_const.mul hf)) (lec_integrable hg) hm
    rw [integral_const_mul, h1, mul_one] at h
    linarith
  have haM : 0 ≤ M - ∫ y, ti_op μ K f y ∂μ := by
    have h : ∫ y, ti_op μ K f y ∂μ ≤ ∫ y, M * f y ∂μ := integral_mono (lec_integrable hg) (lec_integrable (continuous_const.mul hf)) hM
    rw [integral_const_mul, h1, mul_one] at h
    linarith
  constructor
  · nlinarith [mul_le_mul_of_nonneg_right g1 ham]
  · nlinarith [mul_le_mul_of_nonneg_right g1 haM]

/-- La suite `h ↦ K h / ∫ K h`, partie de `1`. -/
def ti_suite (μ : Measure X) (K : X → X → ℝ) : ℕ → X → ℝ
  | 0 => fun _ => 1
  | n + 1 => fun x => ti_op μ K (ti_suite μ K n) x / ∫ y, ti_op μ K (ti_suite μ K n) y ∂μ

/-- Si `f ≥ 0` est d'intégrale 1, `K f` et son intégrale sont entre `ε` et `C`. -/
theorem ti_op_encadre (hK : Continuous fun p : X × X => K p.1 p.2) {ε C : ℝ} (hb : ∀ x y, ε ≤ K x y ∧ K x y ≤ C)
    {f : X → ℝ} (hf : Continuous f) (h0 : ∀ x, 0 ≤ f x) (h1 : ∫ x, f x ∂μ = 1) :
    (∀ x, ε ≤ ti_op μ K f x ∧ ti_op μ K f x ≤ C) ∧ ε ≤ ∫ x, ti_op μ K f x ∂μ ∧ ∫ x, ti_op μ K f x ∂μ ≤ C := by
  have hg : Continuous (ti_op μ K f) := ti_op_continue hK hf
  have h2 : ∀ x, ε ≤ ti_op μ K f x ∧ ti_op μ K f x ≤ C := by
    intro x
    have hKx : Continuous fun y => K x y := lec_noyau_continu hK continuous_const continuous_id
    have hc : ∀ c : ℝ, ∫ y, c * f y ∂μ = c := fun c => by rw [integral_const_mul, h1, mul_one]
    constructor
    · calc ε = ∫ y, ε * f y ∂μ := (hc ε).symm
        _ ≤ ti_op μ K f x := integral_mono (lec_integrable (continuous_const.mul hf)) (lec_integrable (hKx.mul hf))
          fun y => mul_le_mul_of_nonneg_right (hb x y).1 (h0 y)
    · calc ti_op μ K f x ≤ ∫ y, C * f y ∂μ := integral_mono (lec_integrable (hKx.mul hf)) (lec_integrable (continuous_const.mul hf))
              fun y => mul_le_mul_of_nonneg_right (hb x y).2 (h0 y)
        _ = C := hc C
  have hc : ∀ c : ℝ, ∫ _x : X, c ∂μ = c := fun c => by rw [integral_const, probReal_univ, one_smul]
  refine ⟨h2, ?_, ?_⟩
  · calc ε = ∫ _x : X, ε ∂μ := (hc ε).symm
      _ ≤ _ := integral_mono (integrable_const _) (lec_integrable hg) fun x => (h2 x).1
  · calc ∫ x, ti_op μ K f x ∂μ ≤ ∫ _x : X, C ∂μ := integral_mono (lec_integrable hg) (integrable_const _) fun x => (h2 x).2
      _ = C := hc C

/-- Ce que vérifie la suite : bornes uniformes, intégrale 1, encadrement de `K h / h` d'amplitude `(C - ε) (1 - ε/C)^n`. -/
theorem ti_suite_invariant [Nonempty X] (hK : Continuous fun p : X × X => K p.1 p.2) {ε C : ℝ} (hε : 0 < ε) (hb : ∀ x y, ε ≤ K x y ∧ K x y ≤ C) :
    ∀ n, Continuous (ti_suite μ K n) ∧ (∀ x, ε / C ≤ ti_suite μ K n x ∧ ti_suite μ K n x ≤ C / ε) ∧ ∫ x, ti_suite μ K n x ∂μ = 1 ∧
      ∃ m M : ℝ, ε ≤ m ∧ (∀ x, m * ti_suite μ K n x ≤ ti_op μ K (ti_suite μ K n) x) ∧
        (∀ x, ti_op μ K (ti_suite μ K n) x ≤ M * ti_suite μ K n x) ∧ M - m ≤ (C - ε) * (1 - ε / C) ^ n := by
  obtain ⟨x0⟩ := ‹Nonempty X›
  have hεC : ε ≤ C := (hb x0 x0).1.trans (hb x0 x0).2
  have hC : 0 < C := hε.trans_le hεC
  have hq : ε / C ≤ 1 := (div_le_one hC).2 hεC
  intro n
  induction n with
  | zero =>
    have h1 : ∫ _x : X, (1 : ℝ) ∂μ = 1 := by rw [integral_const, probReal_univ, one_smul]
    have h := ti_op_encadre (μ := μ) hK hb continuous_const (fun _ => zero_le_one) h1
    refine ⟨continuous_const, fun x => ⟨hq, (one_le_div hε).2 hεC⟩, h1, ε, C, le_rfl, fun x => ?_, fun x => ?_, ?_⟩
    · exact (mul_one ε).trans_le (h.1 x).1
    · exact (h.1 x).2.trans_eq (mul_one C).symm
    · rw [pow_zero, mul_one]
  | succ n ih =>
    obtain ⟨hf, hfb, h1, m, M, hm, hmf, hMf, hd⟩ := ih
    have h0 : ∀ x, 0 ≤ ti_suite μ K n x := fun x => (div_pos hε hC).le.trans (hfb x).1
    obtain ⟨hg, ha1, ha2⟩ := ti_op_encadre (μ := μ) hK hb hf h0 h1
    have hgc : Continuous (ti_op μ K (ti_suite μ K n)) := ti_op_continue hK hf
    have ha : 0 < ∫ x, ti_op μ K (ti_suite μ K n) x ∂μ := hε.trans_le ha1
    have hctr := ti_contraction (μ := μ) hK hε hb hf h0 h1 hmf hMf
    -- `K` appliqué au quotient
    have e : ∀ x, ti_op μ K (ti_suite μ K (n + 1)) x = ti_op μ K (ti_op μ K (ti_suite μ K n)) x / ∫ y, ti_op μ K (ti_suite μ K n) y ∂μ := by
      intro x
      change ∫ y, K x y * (ti_op μ K (ti_suite μ K n) y / ∫ y, ti_op μ K (ti_suite μ K n) y ∂μ) ∂μ = _
      simp_rw [← mul_div_assoc]
      rw [integral_div]
      rfl
    have ham : m ≤ ∫ y, ti_op μ K (ti_suite μ K n) y ∂μ := by
      have h : ∫ y, m * ti_suite μ K n y ∂μ ≤ ∫ y, ti_op μ K (ti_suite μ K n) y ∂μ :=
        integral_mono (lec_integrable (continuous_const.mul hf)) (lec_integrable hgc) hmf
      rwa [integral_const_mul, h1, mul_one] at h
    refine ⟨hgc.div_const _, fun x => ⟨?_, ?_⟩, ?_, m + ε / C * ((∫ y, ti_op μ K (ti_suite μ K n) y ∂μ) - m),
      M - ε / C * (M - ∫ y, ti_op μ K (ti_suite μ K n) y ∂μ), ?_, fun x => ?_, fun x => ?_, ?_⟩
    · exact div_le_div₀ (hε.le.trans (hg x).1) (hg x).1 ha ha2
    · exact div_le_div₀ hC.le (hg x).2 hε ha1
    · change ∫ x, ti_op μ K (ti_suite μ K n) x / ∫ y, ti_op μ K (ti_suite μ K n) y ∂μ ∂μ = 1
      rw [integral_div, div_self ha.ne']
    · have := mul_nonneg (div_pos hε hC).le (sub_nonneg.2 ham)
      linarith
    · rw [e]
      change _ * (_ / _) ≤ _
      rw [← mul_div_assoc]
      exact div_le_div_of_nonneg_right (hctr x).1 ha.le
    · rw [e]
      change _ ≤ _ * (_ / _)
      rw [← mul_div_assoc]
      exact div_le_div_of_nonneg_right (hctr x).2 ha.le
    · have h := mul_le_mul_of_nonneg_left hd (sub_nonneg.2 hq)
      calc _ = (1 - ε / C) * (M - m) := by ring
        _ ≤ (1 - ε / C) * ((C - ε) * (1 - ε / C) ^ n) := h
        _ = (C - ε) * (1 - ε / C) ^ (n + 1) := by ring

/-- **Perron.** Un noyau continu strictement positif sur un compact a un vecteur propre continu strictement positif. -/
theorem ti_perron (hK : Continuous fun p : X × X => K p.1 p.2) (hpos : ∀ x y, 0 < K x y) :
    ∃ (ψ : X → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ x, 0 < ψ x) ∧ ∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x := by
  have : Nonempty X := nonempty_of_isProbabilityMeasure μ
  obtain ⟨ε, C, hε, hb⟩ := ti_encadre hK hpos
  obtain ⟨x0⟩ := ‹Nonempty X›
  have hεC : ε ≤ C := (hb x0 x0).1.trans (hb x0 x0).2
  have hC : 0 < C := hε.trans_le hεC
  have : Nonempty X := ⟨x0⟩
  have H := ti_suite_invariant (μ := μ) hK hε hb
  have h0 : ∀ n x, 0 ≤ ti_suite μ K n x := fun n x => (div_pos hε hC).le.trans ((H n).2.1 x).1
  have hT := fun n => ti_op_encadre (μ := μ) hK hb (H n).1 (h0 n) (H n).2.2.1
  have hTc : ∀ n, Continuous (ti_op μ K (ti_suite μ K n)) := fun n => ti_op_continue hK (H n).1
  let h : ℕ → C(X, ℝ) := fun n => ⟨ti_suite μ K n, (H n).1⟩
  have hd : ∀ n, dist (h n) (h (n + 1)) ≤ ((C - ε) * (C / ε) / ε) * (1 - ε / C) ^ n := by
    intro n
    have hq : 0 ≤ 1 - ε / C := sub_nonneg.2 ((div_le_one hC).2 hεC)
    have hD : 0 ≤ ((C - ε) * (C / ε) / ε) * (1 - ε / C) ^ n :=
      mul_nonneg (div_nonneg (mul_nonneg (sub_nonneg.2 hεC) (div_pos hC hε).le) hε.le) (pow_nonneg hq n)
    refine (ContinuousMap.dist_le hD).2 fun x => ?_
    obtain ⟨hf, hfb, h1, m, M, hm, hmf, hMf, hdM⟩ := H n
    obtain ⟨hg, ha1, ha2⟩ := hT n
    let a : ℝ := ∫ x, ti_op μ K (ti_suite μ K n) x ∂μ
    have ha : 0 < a := hε.trans_le ha1
    have ham : m ≤ a := by
      have h : ∫ y, m * ti_suite μ K n y ∂μ ≤ ∫ y, ti_op μ K (ti_suite μ K n) y ∂μ :=
        integral_mono (lec_integrable (continuous_const.mul hf)) (lec_integrable (hTc n)) hmf
      rwa [integral_const_mul, h1, mul_one] at h
    have haM : a ≤ M := by
      have h : ∫ y, ti_op μ K (ti_suite μ K n) y ∂μ ≤ ∫ y, M * ti_suite μ K n y ∂μ :=
        integral_mono (lec_integrable (hTc n)) (lec_integrable (continuous_const.mul hf)) hMf
      rwa [integral_const_mul, h1, mul_one] at h
    have h2 : |ti_op μ K (ti_suite μ K n) x - a * ti_suite μ K n x| ≤ (M - m) * ti_suite μ K n x := by
      have h3 := hmf x
      have h4 := hMf x
      have h5 := mul_le_mul_of_nonneg_right ham (h0 n x)
      have h6 := mul_le_mul_of_nonneg_right haM (h0 n x)
      rw [abs_le]
      constructor <;> nlinarith
    have h3 : (M - m) * ti_suite μ K n x ≤ ((C - ε) * (1 - ε / C) ^ n) * (C / ε) :=
      mul_le_mul hdM (hfb x).2 (h0 n x) (mul_nonneg (sub_nonneg.2 hεC) (pow_nonneg hq n))
    rw [dist_comm, Real.dist_eq]
    change |ti_op μ K (ti_suite μ K n) x / a - ti_suite μ K n x| ≤ _
    have e : ti_op μ K (ti_suite μ K n) x / a - ti_suite μ K n x = (ti_op μ K (ti_suite μ K n) x - a * ti_suite μ K n x) / a := by
      field_simp
    rw [e, abs_div, abs_of_pos ha]
    calc |ti_op μ K (ti_suite μ K n) x - a * ti_suite μ K n x| / a ≤ (((C - ε) * (1 - ε / C) ^ n) * (C / ε)) / ε :=
          div_le_div₀ (mul_nonneg (mul_nonneg (sub_nonneg.2 hεC) (pow_nonneg hq n)) (div_pos hC hε).le) (h2.trans h3) hε ha1
      _ = _ := by ring
  obtain ⟨ψ, hψ⟩ := cauchySeq_tendsto_of_complete (cauchySeq_of_le_geometric (1 - ε / C) _ (by linarith [div_pos hε hC]) hd)
  have hx : ∀ x, Tendsto (fun n => ti_suite μ K n x) atTop (𝓝 (ψ x)) := fun x => ((continuous_eval_const (F := C(X, ℝ)) x).tendsto ψ).comp hψ
  have hTx : ∀ x, Tendsto (fun n => ti_op μ K (ti_suite μ K n) x) atTop (𝓝 (ti_op μ K ψ x)) := by
    intro x
    have hKx : Continuous fun y => K x y := lec_noyau_continu hK continuous_const continuous_id
    refine tendsto_integral_of_dominated_convergence (fun _ => C * (C / ε)) (fun n => (hKx.mul (H n).1).aestronglyMeasurable) (integrable_const _)
      (fun n => ae_of_all _ fun y => ?_) (ae_of_all _ fun y => (hx y).const_mul _)
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (hε.le.trans (hb x y).1), abs_of_nonneg (h0 n y)]
    exact mul_le_mul (hb x y).2 ((H n).2.1 y).2 (h0 n y) hC.le
  have ha : Tendsto (fun n => ∫ x, ti_op μ K (ti_suite μ K n) x ∂μ) atTop (𝓝 (∫ x, ti_op μ K ψ x ∂μ)) := by
    refine tendsto_integral_of_dominated_convergence (fun _ => C) (fun n => (hTc n).aestronglyMeasurable) (integrable_const _)
      (fun n => ae_of_all _ fun x => ?_) (ae_of_all _ hTx)
    rw [Real.norm_eq_abs, abs_of_nonneg (hε.le.trans ((hT n).1 x).1)]
    exact ((hT n).1 x).2
  refine ⟨ψ, ∫ x, ti_op μ K ψ x ∂μ, hε.trans_le (ge_of_tendsto' ha fun n => (hT n).2.1), ψ.continuous,
    fun x => (div_pos hε hC).trans_le (ge_of_tendsto' (hx x) fun n => ((H n).2.1 x).1), fun x => ?_⟩
  have e : ∀ n, (∫ x, ti_op μ K (ti_suite μ K n) x ∂μ) * ti_suite μ K (n + 1) x = ti_op μ K (ti_suite μ K n) x := fun n =>
    mul_div_cancel₀ _ (hε.trans_le (hT n).2.1).ne'
  exact tendsto_nhds_unique (hTx x) ((ha.mul ((tendsto_add_atTop_iff_nat 1).2 (hx x))).congr e)

end Perron

/-! ## 4. Normes `L²` : test de Schur, trace, racine, densité -/

section Normes
variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ] {K : X → X → ℝ}

omit [IsProbabilityMeasure μ] in
/-- Cauchy–Schwarz, écrit sans norme. -/
theorem ti_cs {u v : X → ℝ} (hu : Integrable (fun x => u x ^ 2) μ) (hv : Integrable (fun x => v x ^ 2) μ) (huv : Integrable (fun x => u x * v x) μ) :
    (∫ x, u x * v x ∂μ) ^ 2 ≤ (∫ x, u x ^ 2 ∂μ) * ∫ x, v x ^ 2 ∂μ := by
  have h := discrim_le_zero (a := ∫ x, v x ^ 2 ∂μ) (b := -2 * ∫ x, u x * v x ∂μ) (c := ∫ x, u x ^ 2 ∂μ) fun t => by
    have e : ∀ x, (u x - t * v x) ^ 2 = u x ^ 2 + (-2 * t * (u x * v x) + t * t * v x ^ 2) := fun x => by ring
    have h1 : 0 ≤ ∫ x, (u x - t * v x) ^ 2 ∂μ := integral_nonneg fun x => sq_nonneg _
    simp_rw [e] at h1
    have i1 : Integrable (fun x => -2 * t * (u x * v x)) μ := huv.const_mul _
    have i2 : Integrable (fun x => t * t * v x ^ 2) μ := hv.const_mul _
    have i3 : Integrable (fun x => -2 * t * (u x * v x) + t * t * v x ^ 2) μ := i1.add i2
    rw [integral_add hu i3, integral_add i1 i2, integral_const_mul, integral_const_mul] at h1
    linarith
  unfold discrim at h
  nlinarith

/-- Un noyau mesurable borné, devant une fonction intégrable de la seconde variable. -/
theorem ti_produit {A : X → X → ℝ} (hA : ti_BM fun p : X × X => A p.1 p.2) {u : X → ℝ} (hu : Integrable u μ) :
    Integrable (fun p : X × X => A p.1 p.2 * u p.2) (μ.prod μ) := by
  obtain ⟨hAm, C, hC⟩ := hA
  exact (hu.comp_snd μ).bdd_mul hAm.aestronglyMeasurable (ae_of_all _ fun p => (Real.norm_eq_abs _).trans_le (hC p))

/-- L'image par `K` d'une fonction intégrable est de carré intégrable. -/
theorem ti_image (hK : ti_BM fun p : X × X => K p.1 p.2) {f : X → ℝ} (hf : Integrable f μ) : MemLp (fun x => ∫ y, K x y * f y ∂μ) 2 μ := by
  have hi := (ti_produit (μ := μ) hK hf).integral_prod_left
  obtain ⟨-, C, hC⟩ := hK
  refine MemLp.of_bound hi.aestronglyMeasurable (∫ y, C * |f y| ∂μ) (ae_of_all _ fun x => ?_)
  refine norm_integral_le_of_norm_le (hf.abs.const_mul C) (ae_of_all _ fun y => ?_)
  rw [Real.norm_eq_abs, abs_mul]
  exact mul_le_mul_of_nonneg_right (hC (x, y)) (abs_nonneg _)

omit [IsProbabilityMeasure μ] in
/-- Une section : `y ↦ K x y f y` est intégrable si `f` l'est. -/
theorem ti_section (hK : ti_BM fun p : X × X => K p.1 p.2) {f : X → ℝ} (hf : Integrable f μ) (x : X) : Integrable (fun y => K x y * f y) μ := by
  obtain ⟨hKm, C, hC⟩ := hK.gauche x
  exact hf.bdd_mul hKm.aestronglyMeasurable (ae_of_all _ fun p => (Real.norm_eq_abs _).trans_le (hC p))

/-- **Test de Schur.** Un vecteur propre strictement positif d'un noyau symétrique positif donne la norme : `‖K f‖ ≤ λ ‖f‖` pour toute `f` de `L²`. -/
theorem ti_schur (hK : ti_BM fun p : X × X => K p.1 p.2) (h0 : ∀ x y, 0 ≤ K x y) (hsym : ∀ x y, K x y = K y x)
    {ψ : X → ℝ} (hψ : Measurable ψ) {m B : ℝ} (hm : 0 < m) (hψb : ∀ x, m ≤ ψ x ∧ ψ x ≤ B) {lam : ℝ} (hlam : 0 < lam)
    (he : ∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x) {f : X → ℝ} (hf : MemLp f 2 μ) :
    ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ lam ^ 2 * ∫ x, f x ^ 2 ∂μ := by
  have hψ0 : ∀ x, 0 < ψ x := fun x => hm.trans_le (hψb x).1
  have hψ' : ti_BM ψ := ⟨hψ, B, fun x => by rw [abs_of_pos (hψ0 x)]; exact (hψb x).2⟩
  have hinv : ti_BM fun x => (ψ x)⁻¹ := ⟨hψ.inv, m⁻¹, fun x => by
    rw [abs_of_pos (inv_pos.2 (hψ0 x))]; exact inv_anti₀ hm (hψb x).1⟩
  have hf1 : Integrable f μ := hf.integrable one_le_two
  have hf2 : Integrable (fun x => f x ^ 2) μ := hf.integrable_sq
  have hu : Integrable (fun x => (ψ x)⁻¹ * f x ^ 2) μ := by
    obtain ⟨hi, C, hC⟩ := hinv
    exact hf2.bdd_mul hi.aestronglyMeasurable (ae_of_all _ fun p => (Real.norm_eq_abs _).trans_le (hC p))
  -- en chaque point : Cauchy–Schwarz contre `K x y ψ y dy`
  have hpt : ∀ x, (∫ y, K x y * f y ∂μ) ^ 2 ≤ ∫ y, lam * ψ x * K x y * ((ψ y)⁻¹ * f y ^ 2) ∂μ := by
    intro x
    let b : ℝ := ∫ y, K x y * f y ∂μ
    have hA : 0 < lam * ψ x := mul_pos hlam (hψ0 x)
    have e : ∀ y, K x y * (ψ y)⁻¹ * (b / (lam * ψ x) * ψ y - f y) ^ 2
        = (b / (lam * ψ x)) ^ 2 * (K x y * ψ y) + (-2 * (b / (lam * ψ x)) * (K x y * f y) + K x y * ((ψ y)⁻¹ * f y ^ 2)) := by
      intro y
      have := (hψ0 y).ne'
      field_simp
      ring
    have h1 : 0 ≤ ∫ y, K x y * (ψ y)⁻¹ * (b / (lam * ψ x) * ψ y - f y) ^ 2 ∂μ :=
      integral_nonneg fun y => mul_nonneg (mul_nonneg (h0 x y) (inv_pos.2 (hψ0 y)).le) (sq_nonneg _)
    simp_rw [e] at h1
    have i1 : Integrable (fun y => (b / (lam * ψ x)) ^ 2 * (K x y * ψ y)) μ := (((hK.gauche x).mul hψ').integrable μ).const_mul _
    have i2 : Integrable (fun y => -2 * (b / (lam * ψ x)) * (K x y * f y)) μ := (ti_section hK hf1 x).const_mul _
    have i3 : Integrable (fun y => K x y * ((ψ y)⁻¹ * f y ^ 2)) μ := ti_section hK hu x
    have i23 : Integrable (fun y => -2 * (b / (lam * ψ x)) * (K x y * f y) + K x y * ((ψ y)⁻¹ * f y ^ 2)) μ := i2.add i3
    rw [integral_add i1 i23, integral_add i2 i3, integral_const_mul, integral_const_mul, he x] at h1
    change 0 ≤ (b / (lam * ψ x)) ^ 2 * (lam * ψ x) + (-2 * (b / (lam * ψ x)) * b + _) at h1
    have e2 : (b / (lam * ψ x)) ^ 2 * (lam * ψ x) = b / (lam * ψ x) * b := by field_simp
    have h2 : b / (lam * ψ x) * b ≤ ∫ y, K x y * ((ψ y)⁻¹ * f y ^ 2) ∂μ := by
      rw [e2] at h1
      linarith
    have h3 := mul_le_mul_of_nonneg_left h2 hA.le
    have e3 : lam * ψ x * (b / (lam * ψ x) * b) = b ^ 2 := by rw [← mul_assoc, mul_div_cancel₀ _ hA.ne', pow_two]
    rw [e3, ← integral_const_mul] at h3
    refine h3.trans_eq (integral_congr_ae (ae_of_all _ fun y => ?_))
    beta_reduce
    ring
  -- puis Fubini
  have hG : ti_BM fun p : X × X => lam * ψ p.1 * K p.1 p.2 := ((ti_BM.const lam).mul (hψ'.comp measurable_fst)).mul hK
  have hP := ti_produit (μ := μ) (A := fun x y => lam * ψ x * K x y) hG hu
  calc ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ ∫ x, ∫ y, lam * ψ x * K x y * ((ψ y)⁻¹ * f y ^ 2) ∂μ ∂μ :=
        integral_mono_of_nonneg (ae_of_all _ fun x => sq_nonneg _) hP.integral_prod_left (ae_of_all _ hpt)
    _ = ∫ y, ∫ x, lam * ψ x * K x y * ((ψ y)⁻¹ * f y ^ 2) ∂μ ∂μ :=
        integral_integral_swap (f := fun x y => lam * ψ x * K x y * ((ψ y)⁻¹ * f y ^ 2)) hP
    _ = ∫ y, lam ^ 2 * f y ^ 2 ∂μ := by
        refine integral_congr_ae (ae_of_all _ fun y => ?_)
        beta_reduce
        have e : ∀ x, lam * ψ x * K x y * ((ψ y)⁻¹ * f y ^ 2) = lam * ((ψ y)⁻¹ * f y ^ 2) * (K y x * ψ x) := fun x => by rw [hsym x y]; ring
        simp_rw [e]
        rw [integral_const_mul, he y]
        have := (hψ0 y).ne'
        field_simp
    _ = lam ^ 2 * ∫ x, f x ^ 2 ∂μ := integral_const_mul _ _

/-- La trace de `K^{2n+2}` : son noyau est de carré intégrable, et chaque facteur coûte `λ`. -/
theorem ti_trace_borne (hK : ti_BM fun p : X × X => K p.1 p.2) (hsym : ∀ x y, K x y = K y x) {D : ℝ} (hD : ∀ x y, |K x y| ≤ D) {lam : ℝ}
    (hS : ∀ f : X → ℝ, MemLp f 2 μ → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ lam ^ 2 * ∫ x, f x ^ 2 ∂μ) (n : ℕ) :
    ∫ x, itere μ K (n + n + 1) x x ∂μ ≤ lam ^ (2 * n) * D ^ 2 := by
  have h1 : ∀ (n : ℕ) (x : X), ∫ y, itere μ K n y x ^ 2 ∂μ ≤ lam ^ (2 * n) * D ^ 2 := by
    intro n x
    induction n with
    | zero =>
      rw [mul_zero, pow_zero, one_mul]
      calc ∫ y, itere μ K 0 y x ^ 2 ∂μ ≤ ∫ _y : X, D ^ 2 ∂μ :=
            integral_mono (((ti_itere_BM (μ := μ) hK 0).droite x).sq.integrable μ) (integrable_const _) fun y => sq_le_sq' (abs_le.1 (hD y x)).1 (abs_le.1 (hD y x)).2
        _ = D ^ 2 := by rw [integral_const, probReal_univ, one_smul]
    | succ n ih =>
      calc ∫ y, itere μ K (n + 1) y x ^ 2 ∂μ ≤ lam ^ 2 * ∫ y, itere μ K n y x ^ 2 ∂μ := hS (fun y => itere μ K n y x) (((ti_itere_BM hK n).droite x).memLp μ)
        _ ≤ lam ^ 2 * (lam ^ (2 * n) * D ^ 2) := mul_le_mul_of_nonneg_left ih (sq_nonneg _)
        _ = lam ^ (2 * (n + 1)) * D ^ 2 := by ring
  have h2 : ∀ x, itere μ K (n + n + 1) x x = ∫ y, itere μ K n y x ^ 2 ∂μ := by
    intro x
    rw [ti_itere_add hK]
    refine integral_congr_ae (ae_of_all _ fun y => ?_)
    beta_reduce
    rw [ti_itere_symm hK hsym n x y, pow_two]
  simp_rw [h2]
  calc ∫ x, ∫ y, itere μ K n y x ^ 2 ∂μ ∂μ ≤ ∫ _x : X, lam ^ (2 * n) * D ^ 2 ∂μ :=
        integral_mono ((ti_BM.integral (f := fun x y => itere μ K n y x ^ 2) ((ti_itere_BM hK n).comp measurable_swap).sq).integrable μ) (integrable_const _) (h1 n)
    _ = _ := by rw [integral_const, probReal_univ, one_smul]

/-- **Racine.** `a_k² ≤ G a_{2k}` et `a_k ≤ c q^k` pour tout `k ≥ 1` donnent `a_1 ≤ G q`. -/
theorem ti_racine {a : ℕ → ℝ} {G q c : ℝ} (hG : 0 ≤ G) (hq : 0 < q)
    (h1 : ∀ k, 1 ≤ k → a k ^ 2 ≤ G * a (2 * k)) (h2 : ∀ k, 1 ≤ k → a k ≤ c * q ^ k) : a 1 ≤ G * q := by
  by_contra! h
  rcases hG.eq_or_lt with rfl | hG
  · have h3 := h1 1 le_rfl
    rw [zero_mul] at h h3
    exact absurd h3 (not_le.2 (pow_pos h 2))
  · have hGq : 0 < G * q := mul_pos hG hq
    obtain ⟨b, hb⟩ : ∃ b, b = a 1 / (G * q) := ⟨_, rfl⟩
    have hb1 : 1 < b := by rw [hb]; exact (one_lt_div hGq).2 h
    have hb0 : 0 < b := one_pos.trans hb1
    have H : ∀ i : ℕ, G * (q ^ 2 ^ i * b ^ 2 ^ i) ≤ a (2 ^ i) := by
      intro i
      induction i with
      | zero =>
        refine le_of_eq ?_
        rw [pow_zero, pow_one, pow_one, hb]
        field_simp
      | succ i ih =>
        have h3 := h1 (2 ^ i) Nat.one_le_two_pow
        have h4 : (G * (q ^ 2 ^ i * b ^ 2 ^ i)) ^ 2 ≤ G * a (2 * 2 ^ i) :=
          (pow_le_pow_left₀ (by positivity) ih 2).trans h3
        rw [pow_succ' 2 i]
        refine le_of_mul_le_mul_left ?_ hG
        calc G * (G * (q ^ (2 * 2 ^ i) * b ^ (2 * 2 ^ i))) = (G * (q ^ 2 ^ i * b ^ 2 ^ i)) ^ 2 := by ring
          _ ≤ _ := h4
    obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (c / G) hb1
    have h5 : b ^ n ≤ b ^ 2 ^ n := pow_le_pow_right₀ hb1.le n.lt_two_pow_self.le
    have h6 := (H n).trans (h2 (2 ^ n) Nat.one_le_two_pow)
    have hqn : 0 < q ^ 2 ^ n := pow_pos hq _
    have h7 : G * b ^ 2 ^ n ≤ c := by
      refine le_of_mul_le_mul_right ?_ hqn
      calc G * b ^ 2 ^ n * q ^ 2 ^ n = G * (q ^ 2 ^ n * b ^ 2 ^ n) := by ring
        _ ≤ _ := h6
    rw [div_lt_iff₀ hG] at hn
    nlinarith

/-- **Passage à la limite.** Si `‖K g‖ ≤ r ‖g‖` pour des `g` aussi proches qu'on veut de `f` dans `L²`, alors `‖K f‖ ≤ r ‖f‖`. -/
theorem ti_limite (hK : ti_BM fun p : X × X => K p.1 p.2) {lam r : ℝ}
    (hS : ∀ f : X → ℝ, MemLp f 2 μ → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ lam ^ 2 * ∫ x, f x ^ 2 ∂μ) {f : X → ℝ} (hf : MemLp f 2 μ)
    (happ : ∀ ε : ℝ, 0 < ε → ∃ g : X → ℝ, MemLp g 2 μ ∧ ∫ x, (f x - g x) ^ 2 ∂μ ≤ ε ∧
      ∫ x, (∫ y, K x y * g y ∂μ) ^ 2 ∂μ ≤ r ^ 2 * ∫ x, g x ^ 2 ∂μ) :
    ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ r ^ 2 * ∫ x, f x ^ 2 ∂μ := by
  -- `(a + b)² ≤ (1 + η) a² + (1 + 1/η) b²`, avec `‖f - g‖² ≤ η²`
  have hab : ∀ η : ℝ, 0 < η → ∀ u v : X → ℝ, MemLp u 2 μ → MemLp v 2 μ → ∫ x, (u x + v x) ^ 2 ∂μ ≤ (1 + η) * ∫ x, u x ^ 2 ∂μ + (1 + η⁻¹) * ∫ x, v x ^ 2 ∂μ := by
    intro η hη u v hu hv
    have i1 : Integrable (fun x => (1 + η) * u x ^ 2) μ := hu.integrable_sq.const_mul _
    have i2 : Integrable (fun x => (1 + η⁻¹) * v x ^ 2) μ := hv.integrable_sq.const_mul _
    rw [← integral_const_mul, ← integral_const_mul, ← integral_add i1 i2]
    refine integral_mono (hu.add hv).integrable_sq (i1.add i2) fun x => ?_
    have h1 : 0 ≤ η⁻¹ * (η * u x - v x) ^ 2 := mul_nonneg (inv_pos.2 hη).le (sq_nonneg _)
    have h2 : η⁻¹ * (η * u x - v x) ^ 2 = η * u x ^ 2 - 2 * (u x * v x) + η⁻¹ * v x ^ 2 := by field_simp; ring
    change (u x + v x) ^ 2 ≤ (1 + η) * u x ^ 2 + (1 + η⁻¹) * v x ^ 2
    nlinarith
  have hmain : ∀ η : ℝ, 0 < η → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ
      ≤ (1 + η) * (r ^ 2 * ((1 + η) * ∫ x, f x ^ 2 ∂μ + (η ^ 2 + η))) + (η ^ 2 + η) * lam ^ 2 := by
    intro η hη
    obtain ⟨g, hg, hfg, hgr⟩ := happ (η ^ 2) (pow_pos hη 2)
    have hd : MemLp (fun x => f x - g x) 2 μ := hf.sub hg
    have hηη : (1 + η⁻¹) * η ^ 2 = η ^ 2 + η := by field_simp
    have hη1 : 0 ≤ 1 + η⁻¹ := by positivity
    have e1 : ∀ x, ∫ y, K x y * f y ∂μ = (∫ y, K x y * g y ∂μ) + ∫ y, K x y * (f y - g y) ∂μ := by
      intro x
      rw [← integral_add (ti_section hK (hg.integrable one_le_two) x) (ti_section hK (hd.integrable one_le_two) x)]
      refine integral_congr_ae (ae_of_all _ fun y => ?_)
      beta_reduce
      ring
    have h1 : ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ (1 + η) * ∫ x, (∫ y, K x y * g y ∂μ) ^ 2 ∂μ + (1 + η⁻¹) * ∫ x, (∫ y, K x y * (f y - g y) ∂μ) ^ 2 ∂μ := by
      simp_rw [e1]
      exact hab η hη _ _ (ti_image hK (hg.integrable one_le_two)) (ti_image hK (hd.integrable one_le_two))
    have h2 : ∫ x, g x ^ 2 ∂μ ≤ (1 + η) * ∫ x, f x ^ 2 ∂μ + (η ^ 2 + η) := by
      have h := hab η hη f (fun x => g x - f x) hf (hg.sub hf)
      have e2 : ∀ x, f x + (g x - f x) = g x := fun x => by ring
      have e3 : ∀ x, (g x - f x) ^ 2 = (f x - g x) ^ 2 := fun x => by ring
      simp_rw [e2, e3] at h
      refine h.trans (add_le_add le_rfl ?_)
      rw [← hηη]
      exact mul_le_mul_of_nonneg_left hfg hη1
    have h3 : (1 + η⁻¹) * ∫ x, (∫ y, K x y * (f y - g y) ∂μ) ^ 2 ∂μ ≤ (η ^ 2 + η) * lam ^ 2 := by
      rw [← hηη, mul_assoc]
      refine mul_le_mul_of_nonneg_left ?_ hη1
      rw [mul_comm]
      exact (hS _ hd).trans (mul_le_mul_of_nonneg_left hfg (sq_nonneg _))
    refine h1.trans (add_le_add (mul_le_mul_of_nonneg_left (hgr.trans (mul_le_mul_of_nonneg_left h2 (sq_nonneg _))) (by positivity)) h3)
  -- `η → 0`
  have hc : Continuous fun η : ℝ => (1 + η) * (r ^ 2 * ((1 + η) * ∫ x, f x ^ 2 ∂μ + (η ^ 2 + η))) + (η ^ 2 + η) * lam ^ 2 := by fun_prop
  have ht : Tendsto (fun η : ℝ => (1 + η) * (r ^ 2 * ((1 + η) * ∫ x, f x ^ 2 ∂μ + (η ^ 2 + η))) + (η ^ 2 + η) * lam ^ 2) (𝓝[>] 0) (𝓝 (r ^ 2 * ∫ x, f x ^ 2 ∂μ)) := by
    have h := hc.tendsto 0
    have e : (1 + (0 : ℝ)) * (r ^ 2 * ((1 + 0) * ∫ x, f x ^ 2 ∂μ + (0 ^ 2 + 0))) + (0 ^ 2 + 0) * lam ^ 2 = r ^ 2 * ∫ x, f x ^ 2 ∂μ := by ring
    rw [e] at h
    exact h.mono_left nhdsWithin_le_nhds
  exact ge_of_tendsto ht (eventually_mem_nhdsWithin.mono fun η hη => hmain η hη)

/-- **Étapes 3 et 5.** Si `⟨F, T_{2k} F⟩` le long du cycle de `4k` pas décroît comme `r^{2k}` fois la trace, alors `‖K (F ψ)‖ ≤ λ r ‖F ψ‖`. -/
theorem ti_impair (hK : ti_BM fun p : X × X => K p.1 p.2) (hsym : ∀ x y, K x y = K y x) {ψ : X → ℝ} (hψ : ti_BM ψ) (hψ1 : ∫ x, ψ x ^ 2 ∂μ = 1)
    {lam : ℝ} (hlam : 0 < lam) (he : ∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x)
    (hS : ∀ f : X → ℝ, MemLp f 2 μ → ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ lam ^ 2 * ∫ x, f x ^ 2 ∂μ)
    {F : X → ℝ} (hF : ti_BM F) {r C : ℝ} (hr : 0 < r)
    (hdec : ∀ k : ℕ, ∫ x, ∫ y, F x * itere μ K (k + k + 1) x y * F y * itere μ K (k + k + 1) y x ∂μ ∂μ
      ≤ C * r ^ (2 * (k + 1)) * ∫ x, itere μ K ((k + k + 1) + (k + k + 1) + 1) x x ∂μ) :
    ∫ x, (∫ y, K x y * (F y * ψ y) ∂μ) ^ 2 ∂μ ≤ (lam * r) ^ 2 * ∫ x, (F x * ψ x) ^ 2 ∂μ := by
  have hg : ti_BM fun x => F x * ψ x := hF.mul hψ
  obtain ⟨D, hD⟩ := hK.2
  have hD' : ∀ x y, |K x y| ≤ D := fun x y => hD (x, y)
  let a : ℕ → ℝ := fun k => ∫ x, (∫ y, itere μ K (k - 1) x y * (F y * ψ y) ∂μ) ^ 2 ∂μ
  have hl2 : (0 : ℝ) < lam ^ 2 := pow_pos hlam 2
  -- étape 5 : `a_k² ≤ ‖g‖² a_{2k}`
  have h1 : ∀ k, 1 ≤ k → a k ^ 2 ≤ (∫ x, (F x * ψ x) ^ 2 ∂μ) * a (2 * k) := by
    intro k hk
    obtain ⟨n, rfl⟩ : ∃ n, k = n + 1 := ⟨k - 1, by omega⟩
    have hT : ti_BM fun x => ∫ y, itere μ K (n + n + 1) x y * (F y * ψ y) ∂μ :=
      ti_BM.integral (f := fun x y => itere μ K (n + n + 1) x y * (F y * ψ y)) ((ti_itere_BM hK _).mul (hg.comp measurable_snd))
    have h2 : a (n + 1) = ∫ x, F x * ψ x * ∫ y, itere μ K (n + n + 1) x y * (F y * ψ y) ∂μ ∂μ := by
      change ∫ x, (∫ y, itere μ K n x y * (F y * ψ y) ∂μ) ^ 2 ∂μ = _
      rw [← ti_forme (ti_itere_BM hK n) (ti_itere_symm hK hsym n) hg]
      simp_rw [← ti_itere_add (μ := μ) hK n n, mul_assoc (_ * _), integral_const_mul]
    have h3 : a (2 * (n + 1)) = ∫ x, (∫ y, itere μ K (n + n + 1) x y * (F y * ψ y) ∂μ) ^ 2 ∂μ := by
      change ∫ x, (∫ y, itere μ K (2 * (n + 1) - 1) x y * (F y * ψ y) ∂μ) ^ 2 ∂μ = _
      rw [show 2 * (n + 1) - 1 = n + n + 1 by omega]
    rw [h2, h3]
    exact ti_cs (hg.sq.integrable μ) (hT.sq.integrable μ) ((hg.mul hT).integrable μ)
  -- étape 3 : l'inégalité (16) à `M = 2 k`, et la trace
  have h2 : ∀ k, 1 ≤ k → a k ≤ |C| * D ^ 2 / lam ^ 2 * ((lam * r) ^ 2) ^ k := by
    intro k hk
    obtain ⟨n, rfl⟩ : ∃ n, k = n + 1 := ⟨k - 1, by omega⟩
    have h3 := (ti_trace_minoree (μ := μ) hK hsym hψ hF hψ1 he n n).trans (hdec n)
    have h4 := ti_trace_borne (μ := μ) hK hsym hD' hS (n + n + 1)
    have hrn : 0 < r ^ (2 * (n + 1)) := pow_pos hr _
    have hln : 0 < lam ^ (2 * (n + 1)) := pow_pos hlam _
    have hT0 : 0 ≤ ∫ x, itere μ K ((n + n + 1) + (n + n + 1) + 1) x x ∂μ := by
      refine integral_nonneg fun x => ?_
      change 0 ≤ itere μ K ((n + n + 1) + (n + n + 1) + 1) x x
      rw [ti_itere_add hK]
      refine integral_nonneg fun y => ?_
      change 0 ≤ itere μ K (n + n + 1) x y * itere μ K (n + n + 1) y x
      rw [ti_itere_symm hK hsym _ x y]
      exact mul_self_nonneg _
    have h5 : lam ^ (2 * (n + 1)) * a (n + 1) ≤ |C| * r ^ (2 * (n + 1)) * (lam ^ (2 * (n + n + 1)) * D ^ 2) :=
      h3.trans ((mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (le_abs_self C) hrn.le) hT0).trans
        (mul_le_mul_of_nonneg_left h4 (mul_nonneg (abs_nonneg C) hrn.le)))
    refine le_of_mul_le_mul_left (h5.trans_eq ?_) hln
    have e1 : lam ^ (2 * (n + n + 1)) * lam ^ 2 = lam ^ (2 * (n + 1)) * lam ^ (2 * (n + 1)) := by ring
    have e2 : ((lam * r) ^ 2) ^ (n + 1) = lam ^ (2 * (n + 1)) * r ^ (2 * (n + 1)) := by ring
    rw [e2]
    field_simp
    linear_combination |C| * D ^ 2 * r ^ (2 * (n + 1)) * e1
  have h := ti_racine (a := a) (integral_nonneg fun x => sq_nonneg _) (pow_pos (mul_pos hlam hr) 2) h1 h2
  rw [mul_comm] at h
  exact h

end Normes

end Ecran
