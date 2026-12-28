/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
The questions, ideas and intuitions of the author, given as prompts, guided the work. The code, the statements and the proofs were found, written and checked
by large language models of two companies. No mathematician has reviewed the files.

Expansion of moments of the spins in open walks, with positive weights; mass bound.
Part 5 of 27. Names and comments are in French; README.md explains the main names in English.
-/
import Ecran.Weights
open MeasureTheory Filter Topology
open scoped BigOperators
noncomputable section
namespace Ecran
variable {d : ℕ}
section Marches
variable {N : Fin d → ℕ}
variable [∀ i, NeZero (N i)]
/-! ## 5. Développement en marches ouvertes (lemme 4) -/

section Sources
variable {ι : Type*} [DecidableEq ι]

/-- `I_r(Q)` : sources de positions `p α`, de vecteurs `a α`, `α ∈ Q`. -/
def I (m : ℕ → Measure Boule) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) (p : ι → Site N) (a : ι → HH) (Q : Finset ι) : ℝ :=
  ∫ φ : Site N → Boule, (∏ α ∈ Q, inner ℝ (a α) (φ (p α) : HH)) * Real.exp (energie β U fun x => (φ x : HH)) ∂Measure.pi fun x => m (r x)

/-- `I_r({(x, b)} ∪ Q)`. -/
def I1 (m : ℕ → Measure Boule) (β : ℝ) (U : ChampU N) (r : Site N → ℕ) (x : Site N) (b : HH) (p : ι → Site N) (a : ι → HH) (Q : Finset ι) : ℝ :=
  ∫ φ : Site N → Boule, inner ℝ b (φ x : HH) * (∏ α ∈ Q, inner ℝ (a α) (φ (p α) : HH)) * Real.exp (energie β U fun x => (φ x : HH))
    ∂Measure.pi fun x => m (r x)

variable {m : ℕ → Measure Boule} (hm : Famille m) (hN : ∀ i, 2 ≤ N i) {β : ℝ} (hβ : 0 ≤ β) (U : ChampU N)
  (p : ι → Site N) (a : ι → HH) (ha : ∀ α, ‖a α‖ ≤ 1)
-- Sans `include`, Lean oublierait ces hypothèses et les énoncés deviendraient faux.
include hm hN hβ

omit hm hN hβ [DecidableEq ι] in
/-- Sur les champs à valeurs dans la boule (compacte), toute fonction continue est intégrable. -/
theorem g3_integrable (hm : Famille m) (r : Site N → ℕ) {F : (Site N → Boule) → ℝ} (hF : Continuous F) :
    Integrable F (Measure.pi fun y => m (r y)) := by
  have : ∀ k, IsFiniteMeasure (m k) := hm.finie
  exact hF.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace F)

omit hm hN hβ [DecidableEq ι] [∀ i, NeZero (N i)] in
/-- Oublier que les spins sont dans la boule est continu. -/
theorem g3_coe_continue : Continuous (fun φ : Site N → Boule => fun y => (φ y : HH)) :=
  continuous_pi fun y => continuous_subtype_val.comp (continuous_apply y)

omit hm hN hβ [DecidableEq ι] in
/-- `H_U` est un polynôme, donc de classe `C^n` pour tout `n`. -/
theorem g3_energie_contDiff (β : ℝ) (U : ChampU N) {n : WithTop ℕ∞} : ContDiff ℝ n (energie β U) := by
  unfold energie
  refine contDiff_const.mul (ContDiff.sum fun l _ => ContDiff.inner ℝ (contDiff_apply ℝ HH l.1) ?_)
  exact (contDiff_const.mul (contDiff_apply ℝ HH (l.1 + unite N l.2))).mul contDiff_const

omit hm hN hβ [DecidableEq ι] in
/-- Le produit des sources est un polynôme. -/
theorem g3_sources_contDiff (Q : Finset ι) {n : WithTop ℕ∞} :
    ContDiff ℝ n (fun φ : Site N → HH => ∏ α ∈ Q, inner ℝ (a α) (φ (p α))) :=
  contDiff_prod fun α _ => contDiff_const.inner ℝ (contDiff_apply ℝ HH (p α))

omit hm hN hβ [DecidableEq ι] in
/-- `⟨b, g q g⁻¹⟩ = ⟨g⁻¹ b g, q⟩`. -/
theorem g3_transpose (g : SU2) (b q : HH) :
    inner ℝ b ((g : HH) * q * star (g : HH)) = inner ℝ (tourne g b) q := by
  simp only [tourne, Quaternion.inner_def, Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul,
    Quaternion.imK_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star, Quaternion.imK_star]
  ring

omit hm hN hβ [DecidableEq ι] [∀ i, NeZero (N i)] in
/-- `⟨b, b_x⟩` : somme sur les pas, le vecteur `b` étant transporté chez le voisin. -/
theorem g3_champLocal (β : ℝ) (U : ChampU N) (φ : Site N → HH) (x : Site N) (b : HH) :
    inner ℝ b (champLocal β U φ x) = β * ∑ l : Pas d, inner ℝ (tourne (transport U x l) b) (φ (x + dep N l)) := by
  unfold champLocal
  rw [real_inner_smul_right, inner_sum]
  simp only [g3_transpose]

omit hm hN hβ in
/-- Dérivée du produit des sources par `e^H`, au site `x` dans la direction `b`. -/
theorem g3_derivee (φ : Site N → HH) (x : Site N) (b : HH) (Q : Finset ι) :
    fderiv ℝ (fun φ : Site N → HH => (∏ α ∈ Q, inner ℝ (a α) (φ (p α))) * Real.exp (energie β U φ)) φ (Pi.single x b)
      = (∑ α ∈ Q, if p α = x then
            inner ℝ b (a α) * ((∏ γ ∈ Q.erase α, inner ℝ (a γ) (φ (p γ))) * Real.exp (energie β U φ)) else 0)
        + β * ∑ l : Pas d, inner ℝ (tourne (transport U x l) b) (φ (x + dep N l))
            * (∏ α ∈ Q, inner ℝ (a α) (φ (p α))) * Real.exp (energie β U φ) := by
  have h1 : ∀ α ∈ Q, HasFDerivAt (fun φ : Site N → HH => inner ℝ (a α) (φ (p α)))
      ((innerSL ℝ (a α)).comp (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Site N => HH) (p α))) φ :=
    fun α _ => ((innerSL ℝ (a α)).comp (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Site N => HH) (p α))).hasFDerivAt
  have h2 : HasFDerivAt (fun φ : Site N → HH => Real.exp (energie β U φ))
      (Real.exp (energie β U φ) • fderiv ℝ (energie β U) φ) φ :=
    ((g3_energie_contDiff β U (n := 1)).differentiable one_ne_zero φ).hasFDerivAt.exp
  have h3 := ((HasFDerivAt.finsetProd h1).mul h2).fderiv
  simp only [Pi.mul_def] at h3
  rw [h3]
  simp only [add_apply, smul_apply, sum_apply, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.proj_apply, innerSL_apply_apply, energie_derivee, g3_champLocal, smul_eq_mul]
  rw [add_comm]
  congr 1
  · rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun α _ => ?_
    split_ifs with h
    · subst h
      rw [Pi.single_eq_same, real_inner_comm]
      ring
    · rw [Pi.single_eq_of_ne h, inner_zero_right]
      ring
  · simp only [Finset.mul_sum]
    refine Finset.sum_congr rfl fun l _ => ?_
    ring

/-- Un pas : `ipp_site` pour `F = ∏ ⟨a α, φ (p α)⟩ e^H`, et `energie_derivee`. -/
theorem un_pas (r : Site N → ℕ) (x : Site N) (b : HH) (Q : Finset ι) :
    I1 m β U r x b p a Q
      = (∑ α ∈ Q, if p α = x then inner ℝ b (a α) * I m β U (r + Pi.single x 1) p a (Q.erase α) else 0)
        + β * ∑ l : Pas d, I1 m β U (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b) p a Q := by
  -- L'identité vaut pour tous les côtés et tout `β` : `hN` et `hβ`, inclus dans l'énoncé, ne servent qu'à partir de `developpement`.
  have hexp : Continuous (fun φ : Site N → Boule => Real.exp (energie β U fun y => (φ y : HH))) :=
    ((g3_energie_contDiff β U (n := 0)).continuous.comp g3_coe_continue).rexp
  have hprod : ∀ Q' : Finset ι, Continuous (fun φ : Site N → Boule => ∏ α ∈ Q', inner ℝ (a α) (φ (p α) : HH)) := fun Q' =>
    (g3_sources_contDiff p a Q' (n := 0)).continuous.comp g3_coe_continue
  have hF : ContDiff ℝ 1 (fun φ : Site N → HH => (∏ α ∈ Q, inner ℝ (a α) (φ (p α))) * Real.exp (energie β U φ)) :=
    (g3_sources_contDiff p a Q).mul (g3_energie_contDiff β U).exp
  have h1 : I1 m β U r x b p a Q = ∫ φ : Site N → Boule, inner ℝ b (φ x : HH)
      * ((∏ α ∈ Q, inner ℝ (a α) (φ (p α) : HH)) * Real.exp (energie β U fun y => (φ y : HH))) ∂(Measure.pi fun y => m (r y)) := by
    unfold I1
    simp only [mul_assoc]
  rw [h1, ipp_site hm r x b hF]
  simp only [g3_derivee]
  rw [integral_add, integral_finsetSum, integral_const_mul, integral_finsetSum]
  · congr 1
    refine Finset.sum_congr rfl fun α _ => ?_
    split_ifs with h
    · rw [integral_const_mul]
      rfl
    · exact integral_zero _ _
  · intro l _
    exact g3_integrable hm _ (((continuous_const.inner (continuous_subtype_val.comp (continuous_apply _))).mul (hprod Q)).mul hexp)
  · intro α _
    split_ifs with h
    · exact g3_integrable hm _ (continuous_const.mul ((hprod _).mul hexp))
    · exact integrable_zero _ _ _
  · refine g3_integrable hm _ (continuous_finsetSum _ fun α _ => ?_)
    split_ifs with h
    · exact continuous_const.mul ((hprod _).mul hexp)
    · exact continuous_const
  · exact g3_integrable hm _ (continuous_const.mul (continuous_finsetSum _ fun l _ =>
      ((continuous_const.inner (continuous_subtype_val.comp (continuous_apply _))).mul (hprod Q)).mul hexp))

omit hm hN hβ [DecidableEq ι] [∀ i, NeZero (N i)] in
/-- Un facteur constant sort de `SL`. -/
theorem g3_SL_mul (n : ℕ) (c : ℝ) (F : List (Pas d) → ℝ) : SL n (fun s => c * F s) = c * SL n F := by
  induction n generalizing F with
  | zero => rfl
  | succ n ih =>
    calc SL (n + 1) (fun s => c * F s) = ∑ l : Pas d, SL n (fun s => c * F (l :: s)) := rfl
      _ = ∑ l : Pas d, c * SL n (fun s => F (l :: s)) := Finset.sum_congr rfl fun l _ => ih _
      _ = c * ∑ l : Pas d, SL n (fun s => F (l :: s)) := (Finset.mul_sum _ _ _).symm
      _ = c * SL (n + 1) F := rfl

omit hm hN hβ [DecidableEq ι] [∀ i, NeZero (N i)] in
theorem g3_tourne_un (b : HH) : tourne 1 b = b := by
  simp only [tourne, OneMemClass.coe_one, star_one, one_mul, mul_one]

omit hm hN hβ [DecidableEq ι] [∀ i, NeZero (N i)] in
/-- Les transports se composent dans l'ordre de la marche. -/
theorem g3_tourne_mul (g h : SU2) (b : HH) : tourne (g * h) b = tourne h (tourne g b) := by
  simp only [tourne, Submonoid.coe_mul, star_mul, mul_assoc]

omit hm hN hβ [DecidableEq ι] [∀ i, NeZero (N i)] in
/-- Transporter un vecteur garde sa norme. -/
theorem g3_tourne_norme (g : SU2) (b : HH) : ‖tourne g b‖ = ‖b‖ := by
  have hg : ‖(g : HH)‖ = 1 := CStarRing.norm_of_mem_unitary g.2
  rw [tourne, norm_mul, norm_mul, norm_star, hg, one_mul, mul_one]

/-- Le terme de longueur `n` du développement (8). -/
def g3_terme (m : ℕ → Measure Boule) (β : ℝ) (U : ChampU N) (p : ι → Site N) (a : ι → HH) (Q : Finset ι)
    (n : ℕ) (r : Site N → ℕ) (x : Site N) (b : HH) : ℝ :=
  ∑ α ∈ Q, SL n fun s => if arrivee x s = p α then
    β ^ n * inner ℝ (tourne (hol U x s) b) (a α) * I m β U (r + visites x s) p a (Q.erase α) else 0

/-- Le reste après `n` pas : `un_pas` appliqué `n` fois en ne gardant que son second terme. -/
def g3_reste (m : ℕ → Measure Boule) (β : ℝ) (U : ChampU N) (p : ι → Site N) (a : ι → HH) (Q : Finset ι) :
    ℕ → (Site N → ℕ) → Site N → HH → ℝ
  | 0, r, x, b => I1 m β U r x b p a Q
  | n + 1, r, x, b => β * ∑ l : Pas d, g3_reste m β U p a Q n (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b)

omit hm hN hβ in
/-- La marche vide : les sources placées au point de départ. -/
theorem g3_terme_zero (Q : Finset ι) (r : Site N → ℕ) (x : Site N) (b : HH) :
    g3_terme m β U p a Q 0 r x b
      = ∑ α ∈ Q, if p α = x then inner ℝ b (a α) * I m β U (r + Pi.single x 1) p a (Q.erase α) else 0 := by
  refine Finset.sum_congr rfl fun α _ => ?_
  simp only [SL, arrivee, hol, visites, g3_tourne_un, pow_zero, one_mul, @eq_comm _ x (p α)]

omit hm hN hβ in
/-- Une marche de `n + 1` pas est un premier pas, puis une marche de `n` pas partie du voisin. -/
theorem g3_terme_succ (Q : Finset ι) (n : ℕ) (r : Site N → ℕ) (x : Site N) (b : HH) :
    g3_terme m β U p a Q (n + 1) r x b
      = β * ∑ l : Pas d, g3_terme m β U p a Q n (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b) := by
  have h : ∀ α ∈ Q, ∀ l : Pas d,
      (SL n fun s => if arrivee x (l :: s) = p α then
        β ^ (n + 1) * inner ℝ (tourne (hol U x (l :: s)) b) (a α) * I m β U (r + visites x (l :: s)) p a (Q.erase α) else 0)
      = β * SL n fun s => if arrivee (x + dep N l) s = p α then
        β ^ n * inner ℝ (tourne (hol U (x + dep N l) s) (tourne (transport U x l) b)) (a α)
          * I m β U (r + Pi.single x 1 + visites (x + dep N l) s) p a (Q.erase α) else 0 := by
    intro α _ l
    rw [← g3_SL_mul]
    congr 1
    funext s
    simp only [arrivee, hol, visites, g3_tourne_mul, ← add_assoc]
    split_ifs
    · ring
    · rw [mul_zero]
  calc g3_terme m β U p a Q (n + 1) r x b
      = ∑ α ∈ Q, ∑ l : Pas d, SL n fun s => if arrivee x (l :: s) = p α then
        β ^ (n + 1) * inner ℝ (tourne (hol U x (l :: s)) b) (a α) * I m β U (r + visites x (l :: s)) p a (Q.erase α) else 0 := rfl
    _ = ∑ α ∈ Q, ∑ l : Pas d, β * SL n fun s => if arrivee (x + dep N l) s = p α then
        β ^ n * inner ℝ (tourne (hol U (x + dep N l) s) (tourne (transport U x l) b)) (a α)
          * I m β U (r + Pi.single x 1 + visites (x + dep N l) s) p a (Q.erase α) else 0 :=
      Finset.sum_congr rfl fun α hα => Finset.sum_congr rfl fun l _ => h α hα l
    _ = _ := by
      rw [Finset.sum_comm, Finset.mul_sum]
      exact Finset.sum_congr rfl fun l _ => (Finset.mul_sum _ _ _).symm

/-- `un_pas` itéré : somme des marches de moins de `K` pas, plus le reste. -/
theorem g3_somme_partielle (Q : Finset ι) (K : ℕ) (r : Site N → ℕ) (x : Site N) (b : HH) :
    I1 m β U r x b p a Q = ∑ n ∈ Finset.range K, g3_terme m β U p a Q n r x b + g3_reste m β U p a Q K r x b := by
  induction K generalizing r x b with
  | zero => rw [Finset.sum_range_zero, zero_add, g3_reste]
  | succ K ih =>
    have h : ∑ l : Pas d, I1 m β U (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b) p a Q
        = ∑ n ∈ Finset.range K, ∑ l : Pas d,
            g3_terme m β U p a Q n (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b)
          + ∑ l : Pas d, g3_reste m β U p a Q K (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b) := by
      rw [Finset.sum_comm, ← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun l _ => ih _ _ _
    rw [un_pas hm hN hβ U p a r x b Q, h, Finset.sum_range_succ', g3_terme_zero, g3_reste, mul_add, Finset.mul_sum]
    simp only [g3_terme_succ]
    ring

omit hm hN hβ [DecidableEq ι] in
theorem g3_W_nonneg (r : Site N → ℕ) : 0 ≤ W m β U r :=
  integral_nonneg fun _ => (Real.exp_pos _).le

omit hm hN hβ [DecidableEq ι] in
theorem g3_exp_integrable (hm : Famille m) (r : Site N → ℕ) :
    Integrable (fun φ : Site N → Boule => Real.exp (energie β U fun y => (φ y : HH))) (Measure.pi fun y => m (r y)) :=
  g3_integrable hm r ((g3_energie_contDiff β U (n := 0)).continuous.comp g3_coe_continue).rexp

omit hm hN hβ [DecidableEq ι] [∀ i, NeZero (N i)] in
/-- Une source de norme au plus 1 est bornée par 1 sur la boule. -/
theorem g3_source_borne {b : HH} (hb : ‖b‖ ≤ 1) (q : Boule) : |inner ℝ b (q : HH)| ≤ 1 :=
  calc |inner ℝ b (q : HH)| ≤ ‖b‖ * ‖(q : HH)‖ := abs_real_inner_le_norm _ _
    _ ≤ 1 * 1 := mul_le_mul hb (mem_closedBall_zero_iff.mp q.2) (norm_nonneg _) zero_le_one
    _ = 1 := one_mul 1

omit hm hN hβ [DecidableEq ι] [∀ i, NeZero (N i)] in
include ha in
theorem g3_produit_borne (Q : Finset ι) (φ : Site N → Boule) : |∏ α ∈ Q, inner ℝ (a α) (φ (p α) : HH)| ≤ 1 := by
  rw [Finset.abs_prod]
  exact Finset.prod_le_one₀ (fun _ _ => abs_nonneg _) fun α _ => g3_source_borne (ha α) _

omit hN hβ [DecidableEq ι] in
include ha in
/-- `|I_r(Q)| ≤ W_r`. -/
theorem g3_I_borne (r : Site N → ℕ) (Q : Finset ι) : |I m β U r p a Q| ≤ W m β U r := by
  unfold I W
  rw [← Real.norm_eq_abs]
  refine norm_integral_le_of_norm_le (g3_exp_integrable U hm r) (ae_of_all _ fun φ => ?_)
  rw [Real.norm_eq_abs, abs_mul, abs_of_pos (Real.exp_pos _)]
  exact mul_le_of_le_one_left (Real.exp_pos _).le (g3_produit_borne p a ha Q φ)

omit hN hβ [DecidableEq ι] in
include ha in
/-- `|I_r({(x, b)} ∪ Q)| ≤ W_r`. -/
theorem g3_I1_borne (r : Site N → ℕ) (x : Site N) {b : HH} (hb : ‖b‖ ≤ 1) (Q : Finset ι) : |I1 m β U r x b p a Q| ≤ W m β U r := by
  unfold I1 W
  rw [← Real.norm_eq_abs]
  refine norm_integral_le_of_norm_le (g3_exp_integrable U hm r) (ae_of_all _ fun φ => ?_)
  rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_of_pos (Real.exp_pos _)]
  exact mul_le_of_le_one_left (Real.exp_pos _).le
    ((mul_le_of_le_one_left (abs_nonneg _) (g3_source_borne hb _)).trans (g3_produit_borne p a ha Q φ))

omit hm hN [DecidableEq ι] in
/-- Une suite de fonctions qui avance d'un pas à la fois, en multipliant par `β`, grandit au plus comme `(2dβ)^n` fois une borne des poids
`W_{r+v}` à `n + j` visites. Sert pour les termes (`j = 1`) et pour le reste (`j = 0`). -/
theorem g3_iteration (f : ℕ → (Site N → ℕ) → Site N → HH → ℝ) (j : ℕ) (c : ℝ)
    (hrec : ∀ n r x b, f (n + 1) r x b = β * ∑ l : Pas d, f n (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b))
    (hzero : ∀ r x b C, ‖b‖ ≤ 1 → (∀ v : Site N → ℕ, ∑ z, v z = j → W m β U (r + v) ≤ C) → |f 0 r x b| ≤ c * C)
    (n : ℕ) (r : Site N → ℕ) (x : Site N) (b : HH) (C : ℝ) (hb : ‖b‖ ≤ 1)
    (hC : ∀ v : Site N → ℕ, ∑ z, v z = n + j → W m β U (r + v) ≤ C) : |f n r x b| ≤ (2 * d * β) ^ n * (c * C) := by
  induction n generalizing r x b with
  | zero =>
    rw [pow_zero, one_mul]
    exact hzero r x b C hb fun v hv => hC v (by rw [hv, zero_add])
  | succ n ih =>
    have h : ∀ l : Pas d, |f n (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b)| ≤ (2 * d * β) ^ n * (c * C) := by
      intro l
      refine ih _ _ _ ((g3_tourne_norme _ _).trans_le hb) fun v hv => ?_
      rw [add_assoc]
      refine hC _ ?_
      simp only [Pi.add_apply, Finset.sum_add_distrib, Finset.sum_pi_single', Finset.mem_univ, ite_true, hv]
      ring
    calc |f (n + 1) r x b| = β * |∑ l : Pas d, f n (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b)| := by
          rw [hrec, abs_mul, abs_of_nonneg hβ]
      _ ≤ β * ∑ _l : Pas d, (2 * d * β) ^ n * (c * C) :=
          mul_le_mul_of_nonneg_left ((Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun l _ => h l)) hβ
      _ = (2 * d * β) ^ (n + 1) * (c * C) := by
          rw [Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_fin, Fintype.card_bool, nsmul_eq_mul]
          push_cast
          ring

omit [DecidableEq ι] in
/-- Équation (7) avec `t = 2dβ + 1` (la valeur `β = 0` n'est pas à part) : chaque visite de plus fait gagner un facteur `2t`. -/
theorem g3_poids_geometrique (r v : Site N → ℕ) :
    W m β U (r + v) ≤ W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N)) * ((2 * (2 * d * β + 1)) ^ (∑ z, v z))⁻¹ := by
  have ht : 0 < 2 * d * β + 1 := by positivity
  have hcard : ((Finset.univ.filter fun z => 0 < v z).card : ℝ) ≤ Fintype.card (Site N) := by
    exact_mod_cast Finset.card_filter_le _ _
  calc W m β U (r + v)
      ≤ W m β U r * ((2 * (2 * d * β + 1)) ^ (∑ z, v z))⁻¹ * Real.exp ((2 * d * β + 1) * (Finset.univ.filter fun z => 0 < v z).card) :=
        poids_visites hm hN hβ U r v ht
    _ ≤ W m β U r * ((2 * (2 * d * β + 1)) ^ (∑ z, v z))⁻¹ * Real.exp ((2 * d * β + 1) * Fintype.card (Site N)) := by
        refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left hcard ht.le)) ?_
        exact mul_nonneg (g3_W_nonneg U r) (by positivity)
    _ = _ := by ring

omit [DecidableEq ι] in
/-- Une suite comme dans `g3_iteration` décroît au moins comme `2⁻ⁿ`. -/
theorem g3_decroissance (f : ℕ → (Site N → ℕ) → Site N → HH → ℝ) (j : ℕ) {c : ℝ} (hc : 0 ≤ c)
    (hrec : ∀ n r x b, f (n + 1) r x b = β * ∑ l : Pas d, f n (r + Pi.single x 1) (x + dep N l) (tourne (transport U x l) b))
    (hzero : ∀ r x b C, ‖b‖ ≤ 1 → (∀ v : Site N → ℕ, ∑ z, v z = j → W m β U (r + v) ≤ C) → |f 0 r x b| ≤ c * C)
    (r : Site N → ℕ) (x : Site N) (b : HH) (hb : ‖b‖ ≤ 1) (n : ℕ) :
    |f n r x b| ≤ c * (W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N))) * (1 / 2) ^ n := by
  have hs : 0 ≤ 2 * d * β := by positivity
  have hM : 0 ≤ W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N)) := mul_nonneg (g3_W_nonneg U r) (Real.exp_pos _).le
  have hC : ∀ v : Site N → ℕ, ∑ z, v z = n + j → W m β U (r + v)
      ≤ W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N)) * ((2 * (2 * d * β + 1)) ^ n)⁻¹ := by
    intro v hv
    refine (g3_poids_geometrique hm hN hβ U r v).trans (mul_le_mul_of_nonneg_left ?_ hM)
    rw [hv]
    exact inv_anti₀ (by positivity) (pow_le_pow_right₀ (by linarith) (Nat.le_add_right n j))
  have hquot : (2 * d * β) ^ n * ((2 * (2 * d * β + 1)) ^ n)⁻¹ ≤ (1 / 2) ^ n := by
    rw [← inv_pow, ← mul_pow]
    refine pow_le_pow_left₀ (by positivity) ?_ n
    rw [← div_eq_mul_inv, div_le_div_iff₀ (by positivity) (by norm_num)]
    linarith
  calc |f n r x b|
      ≤ (2 * d * β) ^ n * (c * (W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N)) * ((2 * (2 * d * β + 1)) ^ n)⁻¹)) :=
        g3_iteration hβ U f j c hrec hzero n r x b _ hb hC
    _ = c * (W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N))) * ((2 * d * β) ^ n * ((2 * (2 * d * β + 1)) ^ n)⁻¹) := by ring
    _ ≤ c * (W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N))) * (1 / 2) ^ n :=
        mul_le_mul_of_nonneg_left hquot (mul_nonneg hc hM)

include ha in
/-- **Lemme 4**, équation (8). Récurrence sur `n` pour la somme partielle et le reste, puis reste `≤ C 2⁻ⁿ` par `poids_visites` avec `t = 2dβ`
(cas `β = 0` à part). La somme sur les marches est rangée par longueur. -/
theorem developpement (r : Site N → ℕ) (x : Site N) (b : HH) (hb : ‖b‖ ≤ 1) (Q : Finset ι) :
    HasSum (fun n => ∑ α ∈ Q, SL n fun s => if arrivee x s = p α then
        β ^ n * inner ℝ (tourne (hol U x s) b) (a α) * I m β U (r + visites x s) p a (Q.erase α) else 0)
      (I1 m β U r x b p a Q) := by
  have hterme : ∀ n, ‖g3_terme m β U p a Q n r x b‖
      ≤ Q.card * (W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N))) * (1 / 2) ^ n := by
    refine g3_decroissance hm hN hβ U (g3_terme m β U p a Q) 1 (Nat.cast_nonneg _) (g3_terme_succ U p a Q) ?_ r x b hb
    intro r x b C hb hC
    have h1 : W m β U (r + Pi.single x 1) ≤ C := hC _ (by simp)
    rw [g3_terme_zero, ← nsmul_eq_mul, ← Finset.sum_const]
    refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun α _ => ?_)
    split_ifs with h
    · rw [abs_mul]
      have h2 : |inner ℝ b (a α)| ≤ 1 := (abs_real_inner_le_norm _ _).trans ((mul_le_of_le_one_left (norm_nonneg _) hb).trans (ha α))
      exact (mul_le_of_le_one_left (abs_nonneg _) h2).trans ((g3_I_borne hm U p a ha _ _).trans h1)
    · rw [abs_zero]
      exact (g3_W_nonneg U _).trans h1
  have hreste : ∀ n, ‖g3_reste m β U p a Q n r x b‖
      ≤ 1 * (W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N))) * (1 / 2) ^ n := by
    refine g3_decroissance hm hN hβ U (g3_reste m β U p a Q) 0 zero_le_one (fun _ _ _ _ => rfl) ?_ r x b hb
    intro r x b C hb hC
    have h1 : W m β U (r + 0) ≤ C := hC 0 (by simp)
    rw [add_zero] at h1
    rw [one_mul]
    exact (g3_I1_borne hm U p a ha r x hb Q).trans h1
  have hgeo : Summable fun n : ℕ => ((1 : ℝ) / 2) ^ n := summable_geometric_two
  have hsum : Summable fun n => g3_terme m β U p a Q n r x b := Summable.of_norm_bounded (hgeo.mul_left _) hterme
  have hlim : Tendsto (fun n => g3_reste m β U p a Q n r x b) atTop (𝓝 0) := by
    refine squeeze_zero_norm hreste ?_
    simpa only [mul_zero] using hgeo.tendsto_atTop_zero.const_mul (1 * (W m β U r * Real.exp ((2 * d * β + 1) * Fintype.card (Site N))))
  have hpart : ∀ K, ∑ n ∈ Finset.range K, g3_terme m β U p a Q n r x b = I1 m β U r x b p a Q - g3_reste m β U p a Q K r x b := by
    intro K
    rw [g3_somme_partielle hm hN hβ U p a Q K r x b, add_sub_cancel_right]
  change HasSum (fun n => g3_terme m β U p a Q n r x b) (I1 m β U r x b p a Q)
  rw [hsum.hasSum_iff_tendsto_nat]
  simp only [hpart]
  simpa only [sub_zero] using (tendsto_const_nhds (x := I1 m β U r x b p a Q)).sub hlim

omit hm hN hβ [DecidableEq ι] [∀ i, NeZero (N i)] in
/-- Tous les transports fixent le scalaire 1. -/
theorem g3_tourne_scalaire (g : SU2) : tourne g 1 = 1 := by
  rw [tourne, mul_one, Unitary.coe_star_mul_self]

omit hm hN hβ [DecidableEq ι] in
/-- Sans source, `I_r(∅) = W_r`. -/
theorem g3_I_vide (r : Site N → ℕ) : I m β U r p a ∅ = W m β U r := by
  simp only [I, W, Finset.prod_empty, one_mul]

/-- **Borne de masse**, équation (9) : `developpement` pour deux sources égales au quaternion 1. -/
theorem masse (r : Site N → ℕ) (x y : Site N) :
    Summable (fun n => SL n fun s => if arrivee x s = y then β ^ n * W m β U (r + visites x s) else 0) ∧
      ∑' n, SL n (fun s => if arrivee x s = y then β ^ n * W m β U (r + visites x s) else 0) ≤ W m β U r := by
  have hun : ‖(1 : HH)‖ ≤ 1 := norm_one.le
  have hdev := developpement hm hN hβ U (fun _ : Unit => y) (fun _ => (1 : HH)) (fun _ => hun) r x 1 hun {()}
  have hterme : (fun n => ∑ α ∈ ({()} : Finset Unit), SL n fun s => if arrivee x s = (fun _ : Unit => y) α then
        β ^ n * inner ℝ (tourne (hol U x s) 1) ((fun _ : Unit => (1 : HH)) α)
          * I m β U (r + visites x s) (fun _ : Unit => y) (fun _ => (1 : HH)) (({()} : Finset Unit).erase α) else 0)
      = fun n => SL n fun s => if arrivee x s = y then β ^ n * W m β U (r + visites x s) else 0 := by
    funext n
    rw [Finset.sum_singleton]
    congr 1
    funext s
    rw [g3_tourne_scalaire, Finset.erase_singleton, g3_I_vide, real_inner_self_eq_norm_sq, norm_one, one_pow, mul_one]
  rw [hterme] at hdev
  refine ⟨hdev.summable, ?_⟩
  rw [hdev.tsum_eq]
  exact (le_abs_self _).trans (g3_I1_borne hm U _ _ (fun _ => hun) r x hun _)

end Sources
end Marches

end Ecran
