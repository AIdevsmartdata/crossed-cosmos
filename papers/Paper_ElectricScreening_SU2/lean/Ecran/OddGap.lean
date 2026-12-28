/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

The gap of the transfer operator in the sector odd under time reflection.
Part 16 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.TorusTrace
import Ecran.OddPolynomials
/-! # Trou du secteur impair pour le transfert : énoncé (C)

Les preuves sont dans `Spectral` (noyaux abstraits), `SliceKernel` (le noyau (4.1), `J`, densité, état fondamental) et `OddPolynomials` (étape 4) ;
ce fichier les assemble. -/
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}

/-- **Inégalité (16)**, cœur abstrait, pour un noyau symétrique borné quelconque. On écrit `T_{2j} = λ^{2j} ψψ + R R` avec `R` symétrique ; le terme en `R` est
`∫ ‖T^k (F R(·, z))‖² dz ≥ 0`. Ni positivité de `K`, ni simplicité de `lam`. -/
theorem trace_minoree {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ] {K : X → X → ℝ}
    (hK : Measurable (Function.uncurry K)) {C : ℝ} (hC : ∀ x y, |K x y| ≤ C) (hsym : ∀ x y, K x y = K y x)
    {ψ F : X → ℝ} (hψ : Measurable ψ) (hF : Measurable F) {B : ℝ} (hψB : ∀ x, |ψ x| ≤ B) (hFB : ∀ x, |F x| ≤ B) (hψ1 : ∫ x, ψ x ^ 2 ∂μ = 1)
    {lam : ℝ} (he : ∀ x, ∫ y, K x y * ψ y ∂μ = lam * ψ x) {k j : ℕ} (hk : 1 ≤ k) (hj : 1 ≤ j) :
    lam ^ (2 * j) * ∫ x, (∫ y, itere μ K (k - 1) x y * (F y * ψ y) ∂μ) ^ 2 ∂μ
      ≤ ∫ x, ∫ y, F x * itere μ K (2 * k - 1) x y * F y * itere μ K (2 * j - 1) y x ∂μ ∂μ := by
  obtain ⟨a, rfl⟩ : ∃ a, k = a + 1 := ⟨k - 1, by omega⟩
  obtain ⟨b, rfl⟩ : ∃ b, j = b + 1 := ⟨j - 1, by omega⟩
  rw [show 2 * (a + 1) - 1 = a + a + 1 by omega, show 2 * (b + 1) - 1 = b + b + 1 by omega, Nat.add_sub_cancel]
  exact ti_trace_minoree ⟨hK, C, fun p => hC p.1 p.2⟩ hsym ⟨hψ, B, hψB⟩ ⟨hF, B, hFB⟩ hψ1 he a b

/-- Étape 4 du § 12 : `lecture_tore` sur le tore `2M × N` (axe 0), `monomes` entre les hauteurs `0` et `2k`, à distance `2k` car `2k ≤ M`. `C` ne dépend ni de `k` ni de `M`. -/
theorem decroissance_polynomes {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)] (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β)
    {F : C(Tranche N, ℝ)} (hF : F ∈ polynomes N) (hodd : ∀ X, F (J X) = -F X) :
    ∃ C : ℝ, ∀ k M : ℕ, 1 ≤ k → 2 * k ≤ M →
      ∫ X, ∫ Y, F X * itere (mesT N) (noyauT β) (2 * k - 1) X Y * F Y * itere (mesT N) (noyauT β) (2 * (M - k) - 1) Y X ∂mesT N ∂mesT N
        ≤ C * Real.exp (-(2 * k * kappa (d + 2) / β)) * ∫ X, itere (mesT N) (noyauT β) (2 * M - 1) X X ∂mesT N := by
  exact ti_decroissance hN hβ hF hodd

/-- Étape 6 du § 12 : Stone–Weierstrass, puis partie impaire. L'imparité de `f` est demandée presque partout, comme dans `L²`. -/
theorem densite_impaire {N : Fin d → ℕ} [∀ i, NeZero (N i)] {ψ : Tranche N → ℝ} (hψ : Continuous ψ) (hψ0 : ∀ X, 0 < ψ X) (hψJ : ∀ X, ψ (J X) = ψ X)
    {f : Tranche N → ℝ} (hf : MemLp f 2 (mesT N)) (hodd : ∀ᵐ X ∂mesT N, f (J X) = -f X) {ε : ℝ} (hε : 0 < ε) :
    ∃ F ∈ polynomes N, (∀ X, F (J X) = -F X) ∧ ∫ X, (f X - F X * ψ X) ^ 2 ∂mesT N ≤ ε := by
  exact ti_densite hψ hψ0 hψJ hf hodd hε

/-- **(C)** Sur chaque section transverse, de dimension `d + 1 ≥ 1`, donc en dimension d'espace `d + 2` : `ψ` est l'état fondamental, strictement positif et pair,
`lam` la norme de l'opérateur, et sur les fonctions impaires (presque partout) la norme est au plus `lam · e^{-κ/β}`. -/
theorem trou_impair {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)] (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) :
    ∃ (ψ : Tranche N → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ X, 0 < ψ X) ∧ (∀ X, ψ (J X) = ψ X) ∧ (∀ X, ∫ Y, noyauT β X Y * ψ Y ∂mesT N = lam * ψ X) ∧
      (∀ f : Tranche N → ℝ, MemLp f 2 (mesT N) → ∫ X, (∫ Y, noyauT β X Y * f Y ∂mesT N) ^ 2 ∂mesT N ≤ lam ^ 2 * ∫ X, f X ^ 2 ∂mesT N) ∧
      ∀ f : Tranche N → ℝ, MemLp f 2 (mesT N) → (∀ᵐ X ∂mesT N, f (J X) = -f X) →
        ∫ X, (∫ Y, noyauT β X Y * f Y ∂mesT N) ^ 2 ∂mesT N ≤ (lam * Real.exp (-(kappa (d + 2) / β))) ^ 2 * ∫ X, f X ^ 2 ∂mesT N := by
  have := lec_probaT (M := N)
  -- étape 1 : l'état fondamental
  obtain ⟨ψ, lam, hlam, hψc, hψ0, hψJ, hψ1, hψe, hS⟩ := ti_fondamental (N := N) β
  refine ⟨ψ, lam, hlam, hψc, hψ0, hψJ, hψe, hS, fun f hf hodd => ?_⟩
  -- étape 6 : il suffit de traiter `F ψ`, avec `F` un polynôme impair
  refine ti_limite (ti_noyau_BM β) hS hf fun ε hε => ?_
  obtain ⟨F, hF, hFo, hfF⟩ := densite_impaire hψc hψ0 hψJ hf hodd hε
  have hFb : ti_BM fun X => F X := ti_BM_continue F.continuous
  have hψb : ti_BM ψ := ti_BM_continue hψc
  refine ⟨fun X => F X * ψ X, (hFb.mul hψb).memLp _, hfF, ?_⟩
  -- étapes 3 à 5, sur le tore de hauteur `2 M = 4 (k + 1)`
  obtain ⟨C, hC⟩ := decroissance_polynomes hN hβ hF hFo
  refine ti_impair (ti_noyau_BM β) (ti_noyau_symm β) hψb hψ1 hlam hψe hS hFb (C := C) (Real.exp_pos _) fun k => ?_
  have h := hC (k + 1) (2 * (k + 1)) (by omega) le_rfl
  have e : Real.exp (-(kappa (d + 2) / β)) ^ (2 * (k + 1)) = Real.exp (-(2 * ((k + 1 : ℕ) : ℝ) * kappa (d + 2) / β)) := by
    rw [← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  rw [show 2 * (k + 1) - 1 = k + k + 1 by omega, show 2 * (2 * (k + 1) - (k + 1)) - 1 = k + k + 1 by omega,
    show 2 * (2 * (k + 1)) - 1 = (k + k + 1) + (k + k + 1) + 1 by omega, ← e] at h
  exact h

/-- La même borne avec la constante du texte publié. -/
theorem trou_impair_publie {N : Fin (d + 1) → ℕ} [∀ i, NeZero (N i)] (hN : ∀ i, 4 ≤ N i) {β : ℝ} (hβ : 1 ≤ β) :
    ∃ (ψ : Tranche N → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ X, 0 < ψ X) ∧ (∀ X, ∫ Y, noyauT β X Y * ψ Y ∂mesT N = lam * ψ X) ∧
      (∀ f : Tranche N → ℝ, MemLp f 2 (mesT N) → ∫ X, (∫ Y, noyauT β X Y * f Y ∂mesT N) ^ 2 ∂mesT N ≤ lam ^ 2 * ∫ X, f X ^ 2 ∂mesT N) ∧
      ∀ f : Tranche N → ℝ, MemLp f 2 (mesT N) → (∀ᵐ X ∂mesT N, f (J X) = -f X) →
        ∫ X, (∫ Y, noyauT β X Y * f Y ∂mesT N) ^ 2 ∂mesT N ≤ (lam * Real.exp (-(cPublie (d + 2) / β))) ^ 2 * ∫ X, f X ^ 2 ∂mesT N := by
  obtain ⟨ψ, lam, hlam, hψc, hψ0, -, hψe, hS, h⟩ := trou_impair hN hβ
  refine ⟨ψ, lam, hlam, hψc, hψ0, hψe, hS, fun f hf hodd => (h f hf hodd).trans ?_⟩
  have h1 : Real.exp (-(kappa (d + 2) / β)) ≤ Real.exp (-(cPublie (d + 2) / β)) :=
    Real.exp_le_exp.2 (neg_le_neg (div_le_div_of_nonneg_right (cPublie_le_kappa (by omega)) (zero_le_one.trans hβ)))
  exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (mul_pos hlam (Real.exp_pos _)).le (mul_le_mul_of_nonneg_left h1 hlam.le) 2)
    (integral_nonneg fun X => sq_nonneg _)

end Ecran
