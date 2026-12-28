/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
Part of SmallBoxSU2D4.lean (doi of the deposit in NOTICE), put in the namespace `D4` and cut into modules; the proofs are unchanged.
-/
import D4.M07_Parcours

namespace D4

-- ==== Part HaarCourt ====
section Module_HaarCourt

noncomputable section
namespace Durees
open Real ChaineHaar SeuilOptimal
set_option autoImplicit false

theorem court_vers_transfert (β : ℝ) (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : Hyp (Haar.FHaar β) s)
    (U V W : ℕ) (hu : s*260 ≤ U) (hv : s*260 ≤ V) (hw : s*260 ≤ W) :
    Rectangles.SortieR β U V W 1
      (exp (-(5526/1000000)/(s:ℝ) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  obtain ⟨R,h⟩ := Haar.boite_entiere β hβ
  exact RaccordHaar.vers_transfert β hβ hs
    (vers_cible (RaccordHaar.transfert_table h) hs hx) U V W hu hv hw

theorem douze_seize_six (β : ℝ) (hβ : 0 ≤ β)
    (hx : Q (Haar.FHaar β) 12 12 12 6 ≤ 6174/100000 ∨
          Q (Haar.FHaar β) 16 16 16 6 ≤ 141814/1000000)
    (U V W : ℕ) (hu : 520 ≤ U) (hv : 520 ≤ V) (hw : 520 ≤ W) :
    Rectangles.SortieR β U V W 1
      (exp (-(5526/1000000)/(2:ℝ) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  have hc : Hyp (Haar.FHaar β) 2 := by
    rcases hx with a|b
    · exact .inl a
    · exact .inr (.inl b)
  simpa only [Nat.cast_ofNat] using
    court_vers_transfert β hβ (s:=2) (by decide) hc U V W hu hv hw


theorem sept_vers_transfert (β : ℝ) (hβ : 0 ≤ β) {k : ℕ} (hk : 1 ≤ k)
    (hx : HypSept (Haar.FHaar β) k)
    (U V W : ℕ) (hu : (2*k)*260 ≤ U) (hv : (2*k)*260 ≤ V) (hw : (2*k)*260 ≤ W) :
    Rectangles.SortieR β U V W 1
      (exp (-(5526/1000000)/((2*k : ℕ):ℝ) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  obtain ⟨R,h⟩ := Haar.boite_entiere β hβ
  exact RaccordHaar.vers_transfert β hβ (s:=2*k) (by omega)
    (sept (RaccordHaar.transfert_table h) hk hx) U V W hu hv hw

end Durees
end
end Module_HaarCourt

-- ==== Part: intervals of β, and grids of values of β ====
open MeasureTheory Real Set

namespace Intervalle

variable {Ω : Type*} [MeasurableSpace Ω]

/-- Fonction de partition. -/
noncomputable def Z (μ : Measure Ω) (S : Ω → ℝ) (β : ℝ) : ℝ := ∫ ω, exp (β * S ω) ∂μ

/-- Énergie moyenne (moyenne de S sous la loi de Gibbs à β). -/
noncomputable def m (μ : Measure Ω) (S : Ω → ℝ) (β : ℝ) : ℝ := (∫ ω, S ω * exp (β * S ω) ∂μ) / Z μ S β

variable {μ : Measure Ω} [IsFiniteMeasure μ] {S : Ω → ℝ} {C : ℝ}

omit [MeasurableSpace Ω] in
lemma borne_exp (hC : ∀ ω, |S ω| ≤ C) (β : ℝ) (ω : Ω) : exp (β * S ω) ≤ exp (|β| * C) := by
  apply exp_le_exp.mpr
  calc β * S ω ≤ |β * S ω| := le_abs_self _
    _ = |β| * |S ω| := abs_mul _ _
    _ ≤ |β| * C := mul_le_mul_of_nonneg_left (hC ω) (abs_nonneg _)

lemma integrable_exp (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (β : ℝ) :
    Integrable (fun ω => exp (β * S ω)) μ := by
  refine Integrable.of_bound (by fun_prop) (exp (|β| * C)) (Filter.Eventually.of_forall fun ω => ?_)
  rw [Real.norm_eq_abs, abs_of_pos (exp_pos _)]
  exact borne_exp hC β ω

lemma integrable_S_exp (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (β : ℝ) :
    Integrable (fun ω => S ω * exp (β * S ω)) μ := by
  refine Integrable.of_bound (by fun_prop) (C * exp (|β| * C)) (Filter.Eventually.of_forall fun ω => ?_)
  rw [Real.norm_eq_abs, abs_mul, abs_of_pos (exp_pos _)]
  exact mul_le_mul (hC ω) (borne_exp hC β ω) (exp_pos _).le ((abs_nonneg _).trans (hC ω))

lemma Z_pos (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0) (β : ℝ) : 0 < Z μ S β := by
  have : NeZero μ := ⟨hμ⟩
  exact integral_exp_pos (integrable_exp hS hC β)

/-- log Z est au-dessus de chacune de ses tangentes. -/
theorem tangente (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0) (β β' : ℝ) :
    log (Z μ S β) + m μ S β * (β' - β) ≤ log (Z μ S β') := by
  have hz := Z_pos hS hC hμ β
  set t := β' - β with ht
  set M := m μ S β with hM
  have hI := integrable_exp (μ := μ) hS hC β
  have hJ := integrable_S_exp (μ := μ) hS hC β
  have hMZ : ∫ ω, S ω * exp (β * S ω) ∂μ = M * Z μ S β := by
    rw [hM]; unfold m; rw [div_mul_cancel₀ _ hz.ne']
  have key : ∀ ω, exp (t * M) * ((1 - t * M) * exp (β * S ω) + t * (S ω * exp (β * S ω))) ≤ exp (β' * S ω) := by
    intro ω
    have h1 : t * (S ω - M) + 1 ≤ exp (t * (S ω - M)) := add_one_le_exp _
    have h2 : exp (β' * S ω) = exp (t * M) * exp (β * S ω) * exp (t * (S ω - M)) := by
      rw [← exp_add, ← exp_add]; congr 1; rw [ht]; ring
    rw [h2]
    have h3 : 0 ≤ exp (t * M) * exp (β * S ω) := (mul_pos (exp_pos _) (exp_pos _)).le
    calc exp (t * M) * ((1 - t * M) * exp (β * S ω) + t * (S ω * exp (β * S ω)))
        = exp (t * M) * exp (β * S ω) * (t * (S ω - M) + 1) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left h1 h3
  have hle : exp (t * M) * Z μ S β ≤ Z μ S β' := by
    have h := integral_mono (μ := μ) (((hI.const_mul (1 - t * M)).add (hJ.const_mul t)).const_mul (exp (t * M)))
      (integrable_exp hS hC β') key
    have e : ∫ ω, exp (t * M) * ((1 - t * M) * exp (β * S ω) + t * (S ω * exp (β * S ω))) ∂μ
        = exp (t * M) * Z μ S β := by
      rw [integral_const_mul, integral_add (hI.const_mul _) (hJ.const_mul _), integral_const_mul, integral_const_mul, hMZ]
      unfold Z; ring
    rw [← e]; exact h
  have hlog := log_le_log (mul_pos (exp_pos _) hz) hle
  rw [log_mul (exp_pos _).ne' hz.ne', log_exp] at hlog
  linarith

/-- **De deux couplages à tout l'intervalle.** -/
theorem intervalle {Ω' : Type*} [MeasurableSpace Ω'] {ν : Measure Ω'} [IsFiniteMeasure ν] {R : Ω' → ℝ} {D : ℝ}
    (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0) (hR : Measurable R) (hD : ∀ ω, |R ω| ≤ D) (hν : ν ≠ 0)
    {a b x : ℝ} (hab : a < b) (hx : x ∈ Icc a b) :
    2 * log (Z μ S x) - log (Z ν R x) ≤
      max (2 * log (Z μ S a) - log (Z ν R a)) (2 * log (Z μ S b) - log (Z ν R b))
        + (b - a) * (m ν R b - m ν R a) / 4 := by
  have h1 : 0 ≤ b - x := sub_nonneg.mpr hx.2
  have h2 : 0 ≤ x - a := sub_nonneg.mpr hx.1
  have hd : 0 < b - a := sub_pos.mpr hab
  -- corde pour A, par la tangente en x
  have A1 := mul_le_mul_of_nonneg_left (tangente hS hC hμ x a) h1
  have A2 := mul_le_mul_of_nonneg_left (tangente hS hC hμ x b) h2
  -- tangentes d'extrémité pour B
  have B1 := mul_le_mul_of_nonneg_left (tangente hR hD hν a x) h1
  have B2 := mul_le_mul_of_nonneg_left (tangente hR hD hν b x) h2
  have T1 := tangente hR hD hν a b
  have T2 := tangente hR hD hν b a
  set Fa := log (Z μ S a); set Fb := log (Z μ S b); set Fx := log (Z μ S x)
  set Ga := log (Z ν R a); set Gb := log (Z ν R b); set Gx := log (Z ν R x)
  set p := m ν R a; set q := m ν R b
  have hpq : 0 ≤ q - p := by
    have : 0 ≤ (q - p) * (b - a) := by nlinarith
    exact nonneg_of_mul_nonneg_left this hd
  have M1 := mul_le_mul_of_nonneg_left (le_max_left (2 * Fa - Ga) (2 * Fb - Gb)) h1
  have M2 := mul_le_mul_of_nonneg_left (le_max_right (2 * Fa - Ga) (2 * Fb - Gb)) h2
  set K := max (2 * Fa - Ga) (2 * Fb - Gb)
  have hcar : (b - x) * (x - a) * (q - p) ≤ (b - a) * (b - a) / 4 * (q - p) :=
    mul_le_mul_of_nonneg_right (by nlinarith [sq_nonneg ((b - x) - (x - a))]) hpq
  have fin : (b - a) * (2 * Fx - Gx) ≤ (b - a) * (K + (b - a) * (q - p) / 4) := by nlinarith
  exact le_of_mul_le_mul_left fin hd

/-- Forme d'emploi : si la borne tient aux deux bouts avec la marge de courbure, la prémisse vaut partout. -/
theorem premisse_partout {Ω' : Type*} [MeasurableSpace Ω'] {ν : Measure Ω'} [IsFiniteMeasure ν] {R : Ω' → ℝ} {D : ℝ}
    (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0) (hR : Measurable R) (hD : ∀ ω, |R ω| ≤ D) (hν : ν ≠ 0)
    {a b θ : ℝ} (hab : a < b)
    (h : max (2 * log (Z μ S a) - log (Z ν R a)) (2 * log (Z μ S b) - log (Z ν R b))
        + (b - a) * (m ν R b - m ν R a) / 4 ≤ θ) :
    ∀ x ∈ Icc a b, 2 * log (Z μ S x) - log (Z ν R x) ≤ θ :=
  fun _ hx => (intervalle hS hC hμ hR hD hν hab hx).trans h

end Intervalle


namespace Module_Balayage
noncomputable section
namespace Balayage
open MeasureTheory Set ChaineHaar SeuilOptimal BoiteWilson

/-- Somme des demi-traces de toutes les plaquettes de la boîte a × b × c × d. -/
def action (a b c d : ℕ) (U : Config4 (unitary (Quaternion ℝ)) a b c d) : ℝ :=
  ∑ p : Face4 a b c d, ((TransfertFini.faceHol U (bordCarre (pas4 a b c d) p) : unitary (Quaternion ℝ)) : Quaternion ℝ).re

abbrev mes (a b c d : ℕ) : Measure (Config4 (unitary (Quaternion ℝ)) a b c d) :=
  Measure.pi fun _ : Lien4 a b c d => Haar.haarSU2

instance (a b c d : ℕ) : IsProbabilityMeasure (mes a b c d) := by unfold mes; infer_instance

theorem re_borne (u : unitary (Quaternion ℝ)) : |(u : Quaternion ℝ).re| ≤ 1 :=
  by
    let q : Quaternion ℝ := u
    have hunit : star q * q = 1 := by
      first
      | exact u.property.1
      | exact u.property.2
    have hmul (x y : Quaternion ℝ) :
        (x * y).re = x.re * y.re - x.imI * y.imI - x.imJ * y.imJ - x.imK * y.imK := by
      first
      | rfl
      | exact Quaternion.re_mul _ _
      | exact Quaternion.mul_re _ _
    have hr : (star q * q).re = 1 :=
      congrArg (fun z : Quaternion ℝ => z.re) hunit
    have hsquares : q.re ^ 2 + q.imI ^ 2 + q.imJ ^ 2 + q.imK ^ 2 = 1 := by
      rw [hmul] at hr
      first
      | simp only [Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
          Quaternion.imK_star] at hr
        linear_combination hr
      | simp at hr
        linear_combination hr
    change |q.re| ≤ 1
    rw [abs_le]
    constructor <;>
      nlinarith only [hsquares, sq_nonneg q.imI, sq_nonneg q.imJ, sq_nonneg q.imK,
        sq_nonneg (q.re - 1), sq_nonneg (q.re + 1)]

theorem action_borne (a b c d : ℕ) (U : Config4 (unitary (Quaternion ℝ)) a b c d) :
    |action a b c d U| ≤ Fintype.card (Face4 a b c d) := by
  unfold action
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  refine (Finset.sum_le_sum fun p _ => re_borne _).trans ?_
  simp

theorem poids_exp (β : ℝ) (a b c d : ℕ) (U : Config4 (unitary (Quaternion ℝ)) a b c d) :
    poids4 (WilsonQuat.wilsonW β) a b c d U = Real.exp (β * action a b c d U) := by
  unfold poids4 WilsonQuat.wilsonW action
  rw [Finset.mul_sum, Real.exp_sum]

theorem action_continue (a b c d : ℕ) : Continuous (action a b c d) := by
  have h : action a b c d = fun U => Real.log (poids4 (WilsonQuat.wilsonW 1) a b c d U) := by
    funext U; rw [poids_exp, Real.log_exp, one_mul]
  have hc : Continuous (fun U : Config4 (unitary (Quaternion ℝ)) a b c d => poids4 (WilsonQuat.wilsonW 1) a b c d U) :=
    Haar.continuous_poidsGen (pas4 a b c d) 1
  rw [h]
  exact hc.log fun U => by rw [poids_exp]; exact (Real.exp_pos _).ne'

theorem action_mesurable (a b c d : ℕ) : Measurable (action a b c d) := (action_continue a b c d).measurable

/-- La fonction de partition `ZHaar` est l'intégrale de exp(β S). -/
theorem ZHaar_eq (β : ℝ) (a b c d : ℕ) : Haar.ZHaar β a b c d = Intervalle.Z (mes a b c d) (action a b c d) β := by
  unfold Haar.ZHaar Intervalle.Z
  exact integral_congr_ae (Filter.Eventually.of_forall fun U => poids_exp β a b c d U)

/-- Énergie moyenne de la boîte a × b × c × d au couplage β. -/
def energie (β : ℝ) (a b c d : ℕ) : ℝ := Intervalle.m (mes a b c d) (action a b c d) β

/-- **Une strate** : bornes aux deux bouts et écart d'énergie de la boîte longue ⟹ la prémisse à tout β de la strate. -/
theorem strate {a b c d : ℕ} {x y θ : ℝ} (hxy : x < y)
    (h : max (Q (Haar.FHaar x) a b c d) (Q (Haar.FHaar y) a b c d)
        + (y - x) * (energie y a b c (2 * d) - energie x a b c (2 * d)) / 4 ≤ θ) :
    ∀ β ∈ Icc x y, Q (Haar.FHaar β) a b c d ≤ θ := by
  intro β hβ
  have e : ∀ t, Q (Haar.FHaar t) a b c d = 2 * Real.log (Intervalle.Z (mes a b c d) (action a b c d) t)
      - Real.log (Intervalle.Z (mes a b c (2 * d)) (action a b c (2 * d)) t) := by
    intro t; unfold Q Haar.FHaar; rw [ZHaar_eq, ZHaar_eq]
  rw [e] at h ⊢; rw [e] at h
  exact Intervalle.premisse_partout (action_mesurable a b c d) (action_borne a b c d) (IsProbabilityMeasure.ne_zero _)
    (action_mesurable a b c (2 * d)) (action_borne a b c (2 * d)) (IsProbabilityMeasure.ne_zero _) hxy h β hβ

theorem couverture {x : ℕ → ℝ} {P : ℝ → Prop} : ∀ {K : ℕ}, 0 < K →
    (∀ k, k < K → ∀ β ∈ Icc (x k) (x (k + 1)), P β) → ∀ β ∈ Icc (x 0) (x K), P β := by
  intro K
  induction K with
  | zero => intro h; omega
  | succ n ih =>
    intro _ h β hβ
    rcases le_or_gt β (x n) with h1 | h1
    · rcases Nat.eq_zero_or_pos n with h0 | hn
      · subst h0; exact h 0 (by omega) β hβ
      · exact ih hn (fun k hk => h k (by omega)) β ⟨hβ.1, h1⟩
    · exact h n (by omega) β ⟨h1.le, hβ.2⟩

/-- Le trou garanti : la conclusion de `Durees.court_vers_transfert` pour s = 1. -/
def Trou (β : ℝ) : Prop := ∀ U V W : ℕ, 260 ≤ U → 260 ≤ V → 260 ≤ W →
  Rectangles.SortieR β U V W 1 (Real.exp (-(5526/1000000)/((1:ℕ):ℝ) - (81/10)/((max U (max V W) : ℕ) : ℝ)))

/-- **Balayage, zone I** (boîtes 6³ × 3 et 6³ × 6, seuil 0,06174) : le trou à tout couplage de la grille. -/
theorem zone_un {x : ℕ → ℝ} {K : ℕ} (hK : 0 < K) (h0 : 0 ≤ x 0) (hx : ∀ k, k < K → x k < x (k + 1))
    (h : ∀ k, k < K → max (Q (Haar.FHaar (x k)) 6 6 6 3) (Q (Haar.FHaar (x (k + 1))) 6 6 6 3)
        + (x (k + 1) - x k) * (energie (x (k + 1)) 6 6 6 6 - energie (x k) 6 6 6 6) / 4 ≤ 6174/100000) :
    ∀ β ∈ Icc (x 0) (x K), Trou β := by
  intro β hβ U V W hU hV hW
  have hq : Q (Haar.FHaar β) 6 6 6 3 ≤ 6174/100000 :=
    couverture (P := fun β => Q (Haar.FHaar β) 6 6 6 3 ≤ 6174/100000) hK
      (fun k hk => strate (d := 3) (hx k hk) (h k hk)) β hβ
  exact Durees.court_vers_transfert β (h0.trans hβ.1) (s := 1) le_rfl (.inl hq) U V W hU hV hW

/-- **Balayage, zone II** (boîtes 8³ × 4 et 8³ × 8, seuil 0,063). -/
theorem zone_deux {x : ℕ → ℝ} {K : ℕ} (hK : 0 < K) (h0 : 0 ≤ x 0) (hx : ∀ k, k < K → x k < x (k + 1))
    (h : ∀ k, k < K → max (Q (Haar.FHaar (x k)) 8 8 8 4) (Q (Haar.FHaar (x (k + 1))) 8 8 8 4)
        + (x (k + 1) - x k) * (energie (x (k + 1)) 8 8 8 8 - energie (x k) 8 8 8 8) / 4 ≤ 63/1000) :
    ∀ β ∈ Icc (x 0) (x K), Trou β := by
  intro β hβ U V W hU hV hW
  have hq : Q (Haar.FHaar β) 8 8 8 4 ≤ 63/1000 :=
    couverture (P := fun β => Q (Haar.FHaar β) 8 8 8 4 ≤ 63/1000) hK
      (fun k hk => strate (d := 4) (hx k hk) (h k hk)) β hβ
  exact RaccordHaar.vers_transfert β (h0.trans hβ.1) (s := 1) le_rfl (.inr hq) U V W hU hV hW

end Balayage
end
end Module_Balayage



/- Part Extension -/

section ComposantScalaire

/-!
Écart entre les moyennes arithmétique et géométrique pondérées.
Le changement de variables x = log y / 2 évite les quotients singuliers en y = 1.
-/

namespace ScalaireBalayage
open Set Real

private lemma depuis_zero (f d : ℝ → ℝ) (hz : f 0 = 0)
    (hf : ∀ u, HasDerivAt f (d u) u) (hd : ∀ u, 0 ≤ u → 0 ≤ d u)
    {x : ℝ} (hx : 0 ≤ x) : 0 ≤ f x := by
  have hm : MonotoneOn f (Ici 0) :=
    monotoneOn_of_hasDerivWithinAt_nonneg (f' := d) (convex_Ici 0)
      (fun u _ => (hf u).continuousAt.continuousWithinAt)
      (fun u _ => (hf u).hasDerivWithinAt)
      (fun u hu => hd u (interior_subset hu))
  exact hz ▸ hm (self_mem_Ici) hx hx

private lemma tangente_sinh {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ x * cosh x - sinh x := by
  refine depuis_zero (fun u => u * cosh u - sinh u) (fun u => u * sinh u)
    (by simp) ?_ (fun u hu => mul_nonneg hu (sinh_nonneg_iff.mpr hu)) hx
  intro u
  convert ((hasDerivAt_id' u).mul (hasDerivAt_cosh u)).sub (hasDerivAt_sinh u)
    using 1 <;> first | rfl | ring

private lemma borne_cosh {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ (3 + x^2) * sinh x - 3 * x * cosh x := by
  refine depuis_zero (fun u => (3 + u^2) * sinh u - 3 * u * cosh u)
    (fun u => u * (u * cosh u - sinh u)) (by simp) ?_
    (fun u hu => mul_nonneg hu (tangente_sinh hu)) hx
  intro u
  have du := hasDerivAt_id' u
  convert ((((du.pow 2).const_add 3).mul (hasDerivAt_sinh u))).sub
    ((du.const_mul 3).mul (hasDerivAt_cosh u)) using 1 <;> first | rfl | (simp only [Pi.pow_apply]; ring)

private lemma auxiliaire_un {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ 1 - cosh x + x * sinh x := by
  refine depuis_zero (fun u => 1 - cosh u + u * sinh u) (fun u => u * cosh u)
    (by simp) ?_ (fun u hu => mul_nonneg hu (cosh_pos u).le) hx
  intro u
  convert ((hasDerivAt_cosh u).const_sub 1).add
    ((hasDerivAt_id' u).mul (hasDerivAt_sinh u)) using 1 <;> first | rfl | ring

private lemma auxiliaire_deux {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ x + x * cosh x - 2 * sinh x := by
  refine depuis_zero (fun u => u + u * cosh u - 2 * sinh u)
    (fun u => 1 - cosh u + u * sinh u) (by simp) ?_ (fun _ hu => auxiliaire_un hu) hx
  intro u
  have du := hasDerivAt_id' u
  convert (du.add (du.mul (hasDerivAt_cosh u))).sub
    ((hasDerivAt_sinh u).const_mul 2) using 1 <;> first | rfl | ring

private lemma auxiliaire_trois {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ 1 + x^2/6 - cosh x + x/3 * sinh x := by
  refine depuis_zero (fun u => 1 + u^2/6 - cosh u + u/3 * sinh u)
    (fun u => (u + u * cosh u - 2 * sinh u) / 3) (by simp) ?_
    (fun _ hu => div_nonneg (auxiliaire_deux hu) (by norm_num)) hx
  intro u
  have du := hasDerivAt_id' u
  convert ((((du.pow 2).div_const 6).const_add 1).sub (hasDerivAt_cosh u)).add
    ((du.div_const 3).mul (hasDerivAt_sinh u)) using 1 <;> first | rfl | ring

private lemma borne_sinh {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ x - sinh x * exp (-(x^2/6)) := by
  refine depuis_zero (fun u => u - sinh u * exp (-(u^2/6)))
    (fun u => 1 - (cosh u - u/3 * sinh u) * exp (-(u^2/6))) (by simp) ?_ ?_ hx
  · intro u
    have du := hasDerivAt_id' u
    convert du.sub ((hasDerivAt_sinh u).mul (((du.pow 2).div_const 6).neg.exp))
      using 1 <;> first | rfl | (simp only [Pi.neg_apply, Pi.pow_apply]; ring)
  · intro u hu
    have h : cosh u - u/3 * sinh u ≤ exp (u^2/6) := by
      linarith only [auxiliaire_trois hu, add_one_le_exp (u^2/6)]
    refine sub_nonneg.mpr ((mul_le_mul_of_nonneg_right h (exp_pos _).le).trans ?_)
    rw [← exp_add, add_neg_cancel, exp_zero]

private lemma centree_pos {x : ℝ} (hx : 0 < x) (u : ℝ) :
    cosh x + u * sinh x - exp (u*x) ≤ x * sinh x / 2 := by
  have h1 := mul_le_mul_of_nonneg_left (add_one_le_exp (u*x - x^2/6))
    (sinh_nonneg_iff.mpr hx.le)
  have h2 := mul_le_mul_of_nonneg_right (sub_nonneg.mp (borne_sinh hx.le))
    (exp_pos (u*x)).le
  rw [mul_assoc, ← exp_add, add_comm (-(x^2/6)), ← sub_eq_add_neg] at h2
  apply le_of_mul_le_mul_left _ hx
  linarith only [h1, h2, borne_cosh hx.le]

private lemma centree (x u : ℝ) :
    cosh x + u * sinh x - exp (u*x) ≤ x * sinh x / 2 := by
  rcases lt_trichotomy x 0 with h|h|h
  · simpa only [cosh_neg, sinh_neg, neg_mul_neg] using centree_pos (neg_pos.mpr h) (-u)
  · simp [h]
  · exact centree_pos h u

end ScalaireBalayage

-- Le domaine 0 ≤ t ≤ 1 appartient à l’interface du lemme intégré.
set_option linter.unusedVariables false in
/-- Écart entre moyennes pondérées, contrôlé par la divergence symétrisée. -/
theorem ecart_puissance {y t : ℝ} (hy : 0 < y) (ht : 0 ≤ t) (ht1 : t ≤ 1) :
    (1 - t) + t * y - y ^ t ≤ (y - 1) * Real.log y / 8 := by
  -- La preuve fonctionne pour tout exposant réel.
  clear ht ht1
  let x := Real.log y / 2
  have h1 : Real.exp x * Real.exp x = y := by
    rw [← Real.exp_add, show x + x = Real.log y by unfold x; ring, Real.exp_log hy]
  have h2 : Real.exp (-x) * Real.exp x = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  have h3 : Real.exp ((2*t-1)*x) * Real.exp x = y ^ t := by
    rw [← Real.exp_add, Real.rpow_def_of_pos hy]
    congr 1
    unfold x
    ring
  have hC : Real.cosh x * Real.exp x = (y+1)/2 := by
    rw [Real.cosh_eq, div_mul_eq_mul_div, add_mul, h1, h2]
  have hS : Real.sinh x * Real.exp x = (y-1)/2 := by
    rw [Real.sinh_eq, div_mul_eq_mul_div, sub_mul, h1, h2]
  have H := mul_le_mul_of_nonneg_right (ScalaireBalayage.centree x (2*t-1))
    (Real.exp_pos x).le
  rw [sub_mul, add_mul, mul_assoc (2*t-1), hC, hS, h3, div_mul_eq_mul_div,
    mul_assoc, hS] at H
  unfold x at H
  linarith only [H]


end ComposantScalaire

section ComposantCordeBase

open Real MeasureTheory Set
noncomputable section Parties
namespace Intervalle

theorem point_huit
    (hs : ∀ {y t : ℝ}, 0 < y → 0 ≤ t → t ≤ 1 →
      (1 - t) + t * y - y ^ t ≤ (y - 1) * Real.log y / 8)
    {t : ℝ} (ht : 0 ≤ t) (ht1 : t ≤ 1) (u v : ℝ) :
    (1-t)*exp u+t*exp v-exp ((1-t)*u+t*v) ≤ (exp v-exp u)*(v-u)/8 := by
  have hh := hs (exp_pos (v-u)) ht ht1
  rw [Real.rpow_def_of_pos (exp_pos _), Real.log_exp] at hh
  have he : exp u * exp (v-u) = exp v := by rw [← Real.exp_add];ring_nf
  have hx : exp u * exp ((v-u)*t) = exp ((1-t)*u+t*v) := by
    rw [← Real.exp_add];congr 1;ring
  calc
    _ = exp u * ((1-t)+t*exp (v-u)-exp ((v-u)*t)) := by
      rw [mul_sub,mul_add,← mul_assoc, mul_comm (exp u) t, mul_assoc t, he, hx];ring
    _ ≤ exp u * ((exp (v-u)-1)*(v-u)/8) := mul_le_mul_of_nonneg_left hh (exp_pos _).le
    _ = _ := by rw [← mul_div_assoc,← mul_assoc,mul_sub (exp u) (exp (v-u)) 1,he];ring

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsFiniteMeasure μ]
    {S : Ω → ℝ} {C : ℝ}

def dens (μ : Measure Ω) (S : Ω → ℝ) (x : ℝ) (ω : Ω) : ℝ :=
  exp (x*S ω - log (Z μ S x))

theorem dens_eq (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0) (x : ℝ) (ω : Ω) :
    dens μ S x ω = exp (x*S ω) / Z μ S x := by
  unfold dens
  rw [Real.exp_sub, Real.exp_log (Z_pos hS hC hμ x)]

theorem dens_loi (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0) (x : ℝ) :
    Integrable (dens μ S x) μ ∧ Integrable (fun ω => S ω * dens μ S x ω) μ ∧
    (∫ ω, dens μ S x ω ∂μ) = 1 ∧ (∫ ω, S ω * dens μ S x ω ∂μ) = m μ S x := by
  have h : dens μ S x = fun ω => exp (x*S ω) / Z μ S x := funext (dens_eq hS hC hμ x)
  rw [h]
  simp only [← mul_div_assoc]
  refine ⟨(integrable_exp hS hC x).div_const _, (integrable_S_exp hS hC x).div_const _, ?_, ?_⟩
  · rw [integral_div]
    exact div_self (Z_pos hS hC hμ x).ne'
  · rw [integral_div]; rfl

theorem corde_huit
    (hs : ∀ {y t : ℝ}, 0 < y → 0 ≤ t → t ≤ 1 →
      (1 - t) + t * y - y ^ t ≤ (y - 1) * Real.log y / 8)
    (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0)
    {x y β t : ℝ} (ht : 0 ≤ t) (ht1 : t ≤ 1) (hβ : β = (1-t)*x+t*y) :
    1 - (y-x)*(m μ S y-m μ S x)/8 ≤
      exp (log (Z μ S β) - ((1-t)*log (Z μ S x)+t*log (Z μ S y))) := by
  let k := log (Z μ S β) - ((1-t)*log (Z μ S x)+t*log (Z μ S y))
  let j := log (Z μ S y) - log (Z μ S x)
  let p := dens μ S x
  let q := dens μ S y
  let r := dens μ S β
  have h : ∀ ω, ((1-t)*p ω+t*q ω)-exp k*r ω ≤
      ((y-x)/8)*(S ω*q ω-S ω*p ω)-(j/8)*(q ω-p ω) := by
    intro ω
    have hc := point_huit hs ht ht1 (x*S ω - log (Z μ S x)) (y*S ω - log (Z μ S y))
    have hr : exp k*r ω =
        exp ((1-t)*(x*S ω - log (Z μ S x))+t*(y*S ω - log (Z μ S y))) := by
      dsimp only [r, dens, k]
      rw [← Real.exp_add, hβ]
      congr 1; ring
    rw [hr]
    dsimp only [p,q,dens,j]
    exact hc.trans_eq (by ring)
  obtain ⟨ip,isp,hp,hsp⟩ := dens_loi hS hC hμ x
  obtain ⟨iq,isq,hq,hsq⟩ := dens_loi hS hC hμ y
  obtain ⟨ir,_,hr,_⟩ := dens_loi hS hC hμ β
  have hh := integral_mono (μ := μ)
    (((ip.const_mul (1-t)).add (iq.const_mul t)).sub (ir.const_mul (exp k)))
    (((isq.sub isp).const_mul ((y-x)/8)).sub ((iq.sub ip).const_mul (j/8))) h
  change (∫ ω, ((1-t)*p ω+t*q ω)-exp k*r ω ∂μ) ≤
    ∫ ω, ((y-x)/8)*(S ω*q ω-S ω*p ω)-(j/8)*(q ω-p ω) ∂μ at hh
  dsimp only [p,q,r] at hh
  have i1 : Integrable (fun ω => (1-t)*dens μ S x ω+t*dens μ S y ω) μ :=
    (ip.const_mul (1-t)).add (iq.const_mul t)
  have i2 : Integrable (fun ω => S ω*dens μ S y ω-S ω*dens μ S x ω) μ := isq.sub isp
  have i3 : Integrable (fun ω => dens μ S y ω-dens μ S x ω) μ := iq.sub ip
  rw [integral_sub i1 (ir.const_mul (exp k)),
      integral_add (ip.const_mul (1-t)) (iq.const_mul t),
      integral_sub (i2.const_mul ((y-x)/8)) (i3.const_mul (j/8)),
      integral_const_mul,integral_const_mul,integral_const_mul,integral_const_mul,integral_const_mul,
      integral_sub isq isp,integral_sub iq ip,hp,hq,hr,hsq,hsp] at hh
  change 1 - (y-x)*(m μ S y-m μ S x)/8 ≤ exp k
  linarith

theorem ecart_huit_base
    (hs : ∀ {y t : ℝ}, 0 < y → 0 ≤ t → t ≤ 1 →
      (1 - t) + t * y - y ^ t ≤ (y - 1) * Real.log y / 8)
    (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0)
    {x y β : ℝ} (hxy : x < y) (hβ : β ∈ Icc x y)
    (hH : (y - x) * (m μ S y - m μ S x) < 8) :
    ((y - β) * Real.log (Z μ S x) + (β - x) * Real.log (Z μ S y)) / (y - x) -
       Real.log (Z μ S β) ≤ -Real.log (1 - (y - x) * (m μ S y - m μ S x) / 8) := by
  have hd := sub_pos.mpr hxy
  let t := (β-x)/(y-x)
  have ht : 0 ≤ t := div_nonneg (sub_nonneg.mpr hβ.1) hd.le
  have ht1 : t ≤ 1 := (div_le_one hd).mpr (by linarith [hβ.2])
  have hb : β = (1-t)*x+t*y := by unfold t; field_simp;ring
  have hj := corde_huit hs hS hC hμ ht ht1 hb
  have hpos : 0 < 1 - (y-x)*(m μ S y-m μ S x)/8 := by linarith
  have hz := Real.log_le_log hpos hj
  rw [Real.log_exp] at hz
  have e : ((y - β) * Real.log (Z μ S x) + (β - x) * Real.log (Z μ S y)) / (y - x) =
      (1-t)*log (Z μ S x)+t*log (Z μ S y) := by unfold t; field_simp;ring
  rw [e]; linarith

end Intervalle

end Parties
end ComposantCordeBase

section ComposantCorde

open MeasureTheory Real Set
namespace Intervalle

theorem ecart_huit {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsFiniteMeasure μ]
    {S : Ω → ℝ} {C : ℝ} (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0)
    {x y β : ℝ} (hxy : x < y) (hβ : β ∈ Icc x y) (hH : (y - x) * (m μ S y - m μ S x) < 8) :
    ((y - β) * Real.log (Z μ S x) + (β - x) * Real.log (Z μ S y)) / (y - x) -
       Real.log (Z μ S β) ≤ -Real.log (1 - (y - x) * (m μ S y - m μ S x) / 8) :=
  ecart_huit_base (fun hy ht ht1 => ecart_puissance hy ht ht1) hS hC hμ hxy hβ hH

end Intervalle

end ComposantCorde

section ComposantStrate

/-!
Le contrôle de la boîte longue peut être choisi indépendamment sur chaque
intervalle. La condition logarithmique n'est utilisée que sous H < 8.
Aucun traitement numérique du logarithme n'entre dans cette partie.
-/

open MeasureTheory Set Real

namespace Intervalle

/-- Une majoration de l'écart de la corde longue suffit. Pour la boîte
courte, les deux tangentes prises au point intérieur donnent la corde. -/
theorem bloc_huit {x y β f g fx fy gx gy mβ E : ℝ} (hxy : x < y)
    (hβ : β ∈ Icc x y)
    (hx : f + mβ * (x - β) ≤ fx) (hy : f + mβ * (y - β) ≤ fy)
    (hg : ((y - β) * gx + (β - x) * gy) / (y - x) - g ≤ E) :
    2 * f - g ≤ max (2 * fx - gx) (2 * fy - gy) + E := by
  have hd := sub_pos.mpr hxy
  have h₁ := sub_nonneg.mpr hβ.2
  have h₂ := sub_nonneg.mpr hβ.1
  have A₁ := mul_le_mul_of_nonneg_left hx h₁
  have A₂ := mul_le_mul_of_nonneg_left hy h₂
  have M₁ := mul_le_mul_of_nonneg_left (le_max_left (2 * fx - gx) (2 * fy - gy)) h₁
  have M₂ := mul_le_mul_of_nonneg_left (le_max_right (2 * fx - gx) (2 * fy - gy)) h₂
  have B := (div_le_iff₀ hd).mp (sub_le_iff_le_add.mp hg)
  apply le_of_mul_le_mul_left _ hd
  linear_combination 2 * A₁ + 2 * A₂ + M₁ + M₂ + B

/-- Interpolation pour deux vraies lois de Gibbs de dimensions quelconques. -/
theorem intervalle_huit {Ω Ξ : Type*} [MeasurableSpace Ω] [MeasurableSpace Ξ]
    {μ : Measure Ω} [IsFiniteMeasure μ] {S : Ω → ℝ} {C : ℝ}
    {ν : Measure Ξ} [IsFiniteMeasure ν] {R : Ξ → ℝ} {D : ℝ}
    (hS : Measurable S) (hC : ∀ ω, |S ω| ≤ C) (hμ : μ ≠ 0)
    (hR : Measurable R) (hD : ∀ ω, |R ω| ≤ D) (hν : ν ≠ 0)
    {x y β : ℝ} (hxy : x < y) (hβ : β ∈ Icc x y)
    (hH : (y - x) * (m ν R y - m ν R x) < 8) :
    2 * log (Z μ S β) - log (Z ν R β) ≤
      max (2 * log (Z μ S x) - log (Z ν R x)) (2 * log (Z μ S y) - log (Z ν R y))
        - log (1 - (y - x) * (m ν R y - m ν R x) / 8) := by
  have h := bloc_huit hxy hβ (tangente hS hC hμ β x) (tangente hS hC hμ β y)
    (ecart_huit hR hD hν hxy hβ hH)
  simpa only [sub_eq_add_neg] using h

end Intervalle

namespace Module_Balayage.Balayage

open ChaineHaar SeuilOptimal BoiteWilson

/-- Une strate de Wilson avec la seule marge logarithmique. -/
theorem strate_huit {a b c d : ℕ} {x y θ : ℝ} (hxy : x < y)
    (hH : (y - x) * (energie y a b c (2 * d) - energie x a b c (2 * d)) < 8)
    (h : max (Q (Haar.FHaar x) a b c d) (Q (Haar.FHaar y) a b c d)
        - log (1 - (y - x) * (energie y a b c (2 * d) - energie x a b c (2 * d)) / 8) ≤ θ) :
    ∀ β ∈ Icc x y, Q (Haar.FHaar β) a b c d ≤ θ := by
  intro β hβ
  have e (t : ℝ) : Q (Haar.FHaar t) a b c d =
      2 * log (Intervalle.Z (mes a b c d) (action a b c d) t)
      - log (Intervalle.Z (mes a b c (2 * d)) (action a b c (2 * d)) t) := by
    unfold Q Haar.FHaar
    rw [ZHaar_eq, ZHaar_eq]
  rw [e x, e y] at h
  rw [e β]
  exact (Intervalle.intervalle_huit (action_mesurable a b c d) (action_borne a b c d)
    (IsProbabilityMeasure.ne_zero _) (action_mesurable a b c (2 * d)) (action_borne a b c (2 * d))
    (IsProbabilityMeasure.ne_zero _) hxy hβ hH).trans h

/-- L'ancienne marge H/4 reste disponible sans aucune restriction H < 8. -/
def BudgetHuit (M H θ : ℝ) : Prop :=
  M + H / 4 ≤ θ ∨ (H < 8 ∧ M - log (1 - H / 8) ≤ θ)

/-- Il suffit d'appliquer le test à des majorants des deux entrées M et H. -/
theorem BudgetHuit.majorants {M H M' H' θ : ℝ}
    (hm : M ≤ M') (hh : H ≤ H') (h : BudgetHuit M' H' θ) :
    BudgetHuit M H θ := by
  rcases h with h | ⟨h8, h⟩
  · exact Or.inl (by linarith)
  · have hl := Real.log_le_log (show (0 : ℝ) < 1 - H' / 8 by linarith)
      (show 1 - H' / 8 ≤ 1 - H / 8 by linarith)
    exact Or.inr ⟨hh.trans_lt h8, by linarith⟩

/-- Le test exponentiel entraîne simultanément H < 8 et la marge logarithmique. -/
theorem BudgetHuit.exponentiel {M H θ : ℝ}
    (h : H ≤ 8 * (1 - exp (M - θ))) : BudgetHuit M H θ := by
  have hp := Real.exp_pos (M - θ)
  have he : exp (M - θ) ≤ 1 - H / 8 := by linarith
  have hl := Real.log_le_log hp he
  rw [Real.log_exp] at hl
  exact Or.inr ⟨by linarith, by linarith⟩

/-- Certificat rationnel lorsque les deux majorants et le seuil sont rationnels.
La condition équivaut à H ≤ 8δ/(1+δ) avec δ = θ - M ≥ 0. -/
theorem BudgetHuit.rationnel {M H θ : ℝ} (hm : M ≤ θ)
    (h : H * (1 + (θ - M)) ≤ 8 * (θ - M)) : BudgetHuit M H θ := by
  have hd : 0 < 1 + (θ - M) := by linarith
  have hp : 1 + (θ - M) ≤ exp (θ - M) := by
    linarith only [Real.add_one_le_exp (θ - M)]
  have hinv := one_div_le_one_div_of_le hd hp
  have hr : 1 / (1 + (θ - M)) ≤ 1 - H / 8 := by
    apply (div_le_iff₀ hd).mpr
    nlinarith only [h]
  have he : exp (M - θ) ≤ 1 - H / 8 := by
    rw [show M - θ = -(θ - M) by ring, Real.exp_neg, ← one_div]
    exact hinv.trans hr
  exact BudgetHuit.exponentiel (by linarith)

/-- Certificat pour une boîte et un intervalle. -/
def PasBalayage (a b c d : ℕ) (x y θ : ℝ) : Prop :=
  BudgetHuit (max (Q (Haar.FHaar x) a b c d) (Q (Haar.FHaar y) a b c d))
    ((y - x) * (energie y a b c (2 * d) - energie x a b c (2 * d))) θ

/-- Le contrôle ne demande qu'un majorant de Q aux deux bouts, un minorant
de l'énergie longue à gauche et un majorant de cette énergie à droite. -/
theorem pas_par_bornes {a b c d : ℕ} {x y M l u θ : ℝ} (hxy : x < y)
    (hqx : Q (Haar.FHaar x) a b c d ≤ M) (hqy : Q (Haar.FHaar y) a b c d ≤ M)
    (hex : l ≤ energie x a b c (2 * d)) (hey : energie y a b c (2 * d) ≤ u)
    (h : BudgetHuit M ((y - x) * (u - l)) θ) :
    PasBalayage a b c d x y θ :=
  BudgetHuit.majorants (max_le hqx hqy)
    (mul_le_mul_of_nonneg_left (sub_le_sub hey hex) (sub_nonneg.mpr hxy.le)) h

theorem strate_choix {a b c d : ℕ} {x y θ : ℝ} (hxy : x < y)
    (h : PasBalayage a b c d x y θ) :
    ∀ β ∈ Icc x y, Q (Haar.FHaar β) a b c d ≤ θ := by
  rcases h with hold | ⟨hH, hnew⟩
  · exact strate hxy hold
  · exact strate_huit hxy hH hnew

/-- Un intervalle peut choisir sa boîte et sa marge indépendamment des autres.
Le choix s'effectue avant toute application de la couverture. -/
theorem zones_mixtes {x : ℕ → ℝ} {K : ℕ} (hK : 0 < K) (h0 : 0 ≤ x 0)
    (hx : ∀ k, k < K → x k < x (k + 1))
    (h : ∀ k, k < K →
        PasBalayage 6 6 6 3 (x k) (x (k + 1)) (6174/100000) ∨
        PasBalayage 8 8 8 4 (x k) (x (k + 1)) (63/1000)) :
    ∀ β ∈ Icc (x 0) (x K), Trou β := by
  intro β hβ U V W hU hV hW
  have hq : Q (Haar.FHaar β) 6 6 6 3 ≤ 6174/100000 ∨ Q (Haar.FHaar β) 8 8 8 4 ≤ 63/1000 := by
    refine couverture (x := x)
      (P := fun t => Q (Haar.FHaar t) 6 6 6 3 ≤ 6174/100000 ∨
        Q (Haar.FHaar t) 8 8 8 4 ≤ 63/1000) hK ?_ β hβ
    intro k hk t ht
    rcases h k hk with h1 | h2
    · exact Or.inl (strate_choix (hx k hk) h1 t ht)
    · exact Or.inr (strate_choix (hx k hk) h2 t ht)
  rcases hq with hq | hq
  · exact Durees.court_vers_transfert β (h0.trans hβ.1) (s := 1) le_rfl (.inl hq) U V W hU hV hW
  · exact RaccordHaar.vers_transfert β (h0.trans hβ.1) (s := 1) le_rfl (.inr hq) U V W hU hV hW

theorem zone_un_choix {x : ℕ → ℝ} {K : ℕ} (hK : 0 < K) (h0 : 0 ≤ x 0)
    (hx : ∀ k, k < K → x k < x (k + 1))
    (h : ∀ k, k < K → PasBalayage 6 6 6 3 (x k) (x (k + 1)) (6174/100000)) :
    ∀ β ∈ Icc (x 0) (x K), Trou β :=
  zones_mixtes hK h0 hx fun k hk => Or.inl (h k hk)

theorem zone_deux_choix {x : ℕ → ℝ} {K : ℕ} (hK : 0 < K) (h0 : 0 ≤ x 0)
    (hx : ∀ k, k < K → x k < x (k + 1))
    (h : ∀ k, k < K → PasBalayage 8 8 8 4 (x k) (x (k + 1)) (63/1000)) :
    ∀ β ∈ Icc (x 0) (x K), Trou β :=
  zones_mixtes hK h0 hx fun k hk => Or.inr (h k hk)


end Module_Balayage.Balayage

end ComposantStrate


/- Part Zones -/

/-!
Le certificat d'une strate porte sur sa boîte entière. La réunion d'une famille
de strates est prise au sens ensembliste. Le raccord au segment issu de zéro
est calculé par les seuls recouvrements locaux.
-/

namespace Module_Balayage.Balayage

open Set ChaineHaar SeuilOptimal

/-- La boîte 6³ × 2 active la troisième branche de la prémisse courte. -/
theorem trou_zone_zero {β : ℝ} (hβ : 0 ≤ β)
    (hq : Q (Haar.FHaar β) 6 6 6 2 ≤ 181531/1000000) : Trou β := by
  intro U V W hU hV hW
  have hc : Durees.Hyp (Haar.FHaar β) 1 := .inr (.inr (.inl hq))
  exact Durees.court_vers_transfert β hβ (s := 1) le_rfl hc U V W hU hV hW

/-- Les marges H/4 et logarithmique peuvent alterner sur une grille de zone 0. -/
theorem zone_zero_choix {x : ℕ → ℝ} {K : ℕ} (hK : 0 < K) (h0 : 0 ≤ x 0)
    (hx : ∀ k, k < K → x k < x (k + 1))
    (h : ∀ k, k < K → PasBalayage 6 6 6 2 (x k) (x (k + 1)) (181531/1000000)) :
    ∀ β ∈ Icc (x 0) (x K), Trou β := by
  intro β hβ
  apply trou_zone_zero (h0.trans hβ.1)
  exact couverture (x := x) (P := fun t => Q (Haar.FHaar t) 6 6 6 2 ≤ 181531/1000000)
    hK (fun k hk => strate_choix (hx k hk) (h k hk)) β hβ

/-- Un premier segment inconditionnel par la borne de fort couplage de Haar. -/
noncomputable def amorce : ℝ := 181531 / (1000000 * 10368)

theorem amorce_pos : 0 < amorce := by unfold amorce; norm_num

theorem zone_zero_amorce : ∀ β ∈ Icc 0 amorce, Trou β := by
  intro β hβ
  apply trou_zone_zero hβ.1
  refine (Q_fort_couplage_Haar β hβ.1 6 6 6 2).trans ?_
  have hi := hβ.2
  unfold amorce at hi
  norm_num
  linarith only [hi]

theorem trou_zero : Trou 0 := zone_zero_amorce 0 ⟨le_rfl, amorce_pos.le⟩

/-- Le choix entre les trois boîtes est local à chaque strate. -/
def PasTrois (x y : ℝ) : Prop :=
  PasBalayage 6 6 6 2 x y (181531/1000000) ∨
  PasBalayage 6 6 6 3 x y (6174/100000) ∨
  PasBalayage 8 8 8 4 x y (63/1000)

/-- Sur la partie positive d'une strate, la conclusion est commune aux trois boîtes. -/
theorem strate_trois {x y β : ℝ} (hxy : x < y) (h : PasTrois x y)
    (hβ : 0 ≤ β) (ht : β ∈ Icc x y) : Trou β := by
  rcases h with hZ | hI | hII
  · exact trou_zone_zero hβ (strate_choix hxy hZ β ht)
  · have hq := strate_choix hxy hI β ht
    intro U V W hU hV hW
    exact Durees.court_vers_transfert β hβ (s := 1) le_rfl (.inl hq) U V W hU hV hW
  · have hq := strate_choix hxy hII β ht
    intro U V W hU hV hW
    exact RaccordHaar.vers_transfert β hβ (s := 1) le_rfl (.inr hq) U V W hU hV hW

/-- Réunion littérale, même disjointe, d'un ensemble quelconque de strates.
L'hypothèse n'est demandée qu'aux indices sélectionnés dans J. -/
theorem union_strates {ι : Type*} {x y : ι → ℝ} {J : Set ι}
    (h : ∀ i ∈ J, x i < y i ∧ PasTrois (x i) (y i)) :
    ∀ β ∈ Ici (0 : ℝ) ∩ (⋃ i ∈ J, Icc (x i) (y i)), Trou β := by
  intro β hβ
  obtain ⟨i, hi⟩ := mem_iUnion.mp hβ.2
  obtain ⟨hiJ, ht⟩ := mem_iUnion.mp hi
  exact strate_trois (h i hiJ).1 (h i hiJ).2 hβ.1 ht

/-- Raccord local sur la strate d'origine, sans redemander les prémisses en b. -/
theorem raccorder {b x y : ℝ} (hb : ∀ β ∈ Icc 0 b, Trou β)
    (hxb : x ≤ b) (hby : b < y) (h : PasTrois x y) :
    ∀ β ∈ Icc 0 y, Trou β := by
  intro β hβ
  rcases le_or_gt β b with h1 | h1
  · exact hb β ⟨hβ.1, h1⟩
  · exact strate_trois (hxb.trans_lt hby) h hβ.1 ⟨hxb.trans h1.le, hβ.2⟩

/-- À chaque étape, une strate située au-delà du segment acquis est ignorée.
Une strate antérieurement ignorée peut être présentée de nouveau plus tard. -/
noncomputable def portee (a : ℝ) (x y : ℕ → ℝ) : ℕ → ℝ
  | 0 => a
  | k + 1 => if x k ≤ portee a x y k then max (portee a x y k) (y k) else portee a x y k

theorem portee_monotone (a : ℝ) (x y : ℕ → ℝ) : Monotone (portee a x y) := by
  apply monotone_nat_of_le_succ
  intro k
  rw [portee]
  split
  · exact le_max_left _ _
  · exact le_rfl

/-- Aucun ordre global des intervalles n'est requis. Il suffit de certifier
les strates qui prolongent effectivement le segment déjà acquis. -/
theorem balayage_recouvrant {a : ℝ} {x y : ℕ → ℝ} {K : ℕ}
    (ha : ∀ β ∈ Icc 0 a, Trou β)
    (h : ∀ k, k < K → x k ≤ portee a x y k → portee a x y k < y k → PasTrois (x k) (y k)) :
    ∀ β ∈ Icc 0 (portee a x y K), Trou β := by
  induction K with
  | zero => exact ha
  | succ k ih =>
    have hb := ih (fun i hi => h i (by omega))
    rw [portee]
    split
    · rename_i hleft
      rcases le_or_gt (y k) (portee a x y k) with hdone | hnew
      · rw [max_eq_left hdone]
        exact hb
      · rw [max_eq_right hnew.le]
        exact raccorder hb hleft hnew (h k (Nat.lt_succ_self k) hleft hnew)
    · exact hb

/-- Départ sans prémisse ouverte au couplage nul, grâce à la zone 0. -/
theorem depuis_zero {x y : ℕ → ℝ} {K : ℕ}
    (h : ∀ k, k < K → x k ≤ portee amorce x y k → portee amorce x y k < y k →
      PasTrois (x k) (y k)) :
    ∀ β ∈ Icc 0 (portee amorce x y K), Trou β :=
  balayage_recouvrant zone_zero_amorce h

/-- Cas particulier d'une grille jointive, pour les trois types de boîtes. -/
theorem trois_zones {x : ℕ → ℝ} {K : ℕ} (hK : 0 < K) (h0 : 0 ≤ x 0)
    (hx : ∀ k, k < K → x k < x (k + 1))
    (h : ∀ k, k < K → PasTrois (x k) (x (k + 1))) :
    ∀ β ∈ Icc (x 0) (x K), Trou β := by
  intro β hβ
  have hl : ∀ t ∈ Icc (x 0) (x K), 0 ≤ t → Trou t :=
    couverture (x := x) (P := fun t => 0 ≤ t → Trou t) hK
      (fun k hk _ ht hpos => strate_trois (hx k hk) (h k hk) hpos ht)
  exact hl β hβ (h0.trans hβ.1)


end Module_Balayage.Balayage


/- Part TroisGrilles -/

/-!
Trois grilles de Wilson indépendantes, une par géométrie.

Chaque prémisse PasBalayage ne concerne qu'une strate de la grille d'origine.
L'alternative H/4 ou −log(1−H/8) sous H < 8 est interne à chaque prémisse.
Les deux raccords ci-dessous ne demandent aucune valeur sur une autre grille.

Le théorème trois_grilles traite trois préfixes, éventuellement vides.
Le théorème trois_grilles_selection permet une sélection quelconque de strates.
Les deux conclusions sont conditionnelles aux prémisses exactes de Haar.
-/

namespace Module_Balayage.Balayage

open Set ChaineHaar SeuilOptimal BoiteWilson

/-- Borne obtenue en ajoutant un préfixe de K strates au segment déjà acquis.
Pour K = 0, aucun nœud de la nouvelle grille n'est requis. -/
noncomputable def bout_grille (b : ℝ) (x : ℕ → ℝ) (K : ℕ) : ℝ :=
  if K = 0 then b else max b (x K)

/-- Les bornes de chaque strate sont conservées même si le raccord b tombe à
l'intérieur. Un préfixe qui ne va pas plus loin que b ne réduit pas la portée. -/
theorem prolonger_grille {b : ℝ} {x : ℕ → ℝ} {K : ℕ}
    (hb : ∀ β ∈ Icc 0 b, Trou β)
    (hj : 0 < K → x 0 ≤ b)
    (h : ∀ k, k < K → x k < x (k + 1) ∧ PasTrois (x k) (x (k + 1))) :
    ∀ β ∈ Icc 0 (bout_grille b x K), Trou β := by
  rcases Nat.eq_zero_or_pos K with hK | hK
  · simpa only [bout_grille, if_pos hK] using hb
  rw [bout_grille, if_neg hK.ne']
  intro β hβ
  rcases le_or_gt β b with hleft | hright
  · exact hb β ⟨hβ.1, hleft⟩
  have ht : β ∈ Icc (x 0) (x K) :=
    ⟨(hj hK).trans hright.le, (le_max_iff.mp hβ.2).resolve_left hright.not_ge⟩
  exact couverture (x := x) (P := fun t => 0 ≤ t → Trou t) hK
    (fun k hk _ hu hpos => strate_trois (h k hk).1 (h k hk).2 hpos hu) β ht hβ.1

/-- **Balayage de zéro à βmax sur trois grilles indépendantes.**

Les K₀, K₁, K₂ comptent les strates effectivement retenues dans les préfixes.
Les géométries successives sont 6³ × 2, 6³ × 3, 8³ × 4 avec leur durée doublée.
Chaque préfixe non vide doit commencer au plus tard au bout déjà certifié.
L'amorce de fort couplage autorise le premier raccord près de zéro.
La cible βmax peut couper la dernière strate sans exiger une nouvelle ancre. -/
theorem trois_grilles {x₀ x₁ x₂ : ℕ → ℝ} {K₀ K₁ K₂ : ℕ} {βmax : ℝ}
    (h₀ : ∀ k, k < K₀ → x₀ k < x₀ (k + 1) ∧
      PasBalayage 6 6 6 2 (x₀ k) (x₀ (k + 1)) (181531/1000000))
    (h₁ : ∀ k, k < K₁ → x₁ k < x₁ (k + 1) ∧
      PasBalayage 6 6 6 3 (x₁ k) (x₁ (k + 1)) (6174/100000))
    (h₂ : ∀ k, k < K₂ → x₂ k < x₂ (k + 1) ∧
      PasBalayage 8 8 8 4 (x₂ k) (x₂ (k + 1)) (63/1000))
    (j₀ : 0 < K₀ → x₀ 0 ≤ amorce)
    (j₁ : 0 < K₁ → x₁ 0 ≤ bout_grille amorce x₀ K₀)
    (j₂ : 0 < K₂ → x₂ 0 ≤ bout_grille (bout_grille amorce x₀ K₀) x₁ K₁)
    (fin : βmax ≤ bout_grille (bout_grille (bout_grille amorce x₀ K₀) x₁ K₁) x₂ K₂) :
    ∀ β ∈ Icc 0 βmax, ∀ U V W : ℕ, 260 ≤ U → 260 ≤ V → 260 ≤ W →
      Rectangles.SortieR β U V W 1
        (Real.exp (-(5526/1000000) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  have z₀ := prolonger_grille (x := x₀) (K := K₀) zone_zero_amorce j₀
    (fun k hk => ⟨(h₀ k hk).1, Or.inl (h₀ k hk).2⟩)
  have z₁ := prolonger_grille (x := x₁) (K := K₁) z₀ j₁
    (fun k hk => ⟨(h₁ k hk).1, Or.inr (Or.inl (h₁ k hk).2)⟩)
  have z₂ := prolonger_grille (x := x₂) (K := K₂) z₁ j₂
    (fun k hk => ⟨(h₂ k hk).1, Or.inr (Or.inr (h₂ k hk).2)⟩)
  intro β hβ
  simpa only [Trou, Nat.cast_one, div_one] using z₂ β ⟨hβ.1, hβ.2.trans fin⟩

/-- Réunion des strates retenues sur une grille, sans combler les lacunes. -/
def strates_retenues (x : ℕ → ℝ) (J : Set ℕ) : Set ℝ :=
  ⋃ k ∈ J, Icc (x k) (x (k + 1))

/-- **Version par recouvrement ensembliste.** Des strates peuvent être omises
au sein d'une grille si les autres strates retenues et l'amorce couvrent
encore chaque point de la cible. Aucun ordre global des grilles n'est requis. -/
theorem trois_grilles_selection {x₀ x₁ x₂ : ℕ → ℝ} {J₀ J₁ J₂ : Set ℕ} {βmax : ℝ}
    (h₀ : ∀ k ∈ J₀, x₀ k < x₀ (k + 1) ∧
      PasBalayage 6 6 6 2 (x₀ k) (x₀ (k + 1)) (181531/1000000))
    (h₁ : ∀ k ∈ J₁, x₁ k < x₁ (k + 1) ∧
      PasBalayage 6 6 6 3 (x₁ k) (x₁ (k + 1)) (6174/100000))
    (h₂ : ∀ k ∈ J₂, x₂ k < x₂ (k + 1) ∧
      PasBalayage 8 8 8 4 (x₂ k) (x₂ (k + 1)) (63/1000))
    (recouvrement : Icc 0 βmax ⊆ Icc 0 amorce ∪ strates_retenues x₀ J₀ ∪
      strates_retenues x₁ J₁ ∪ strates_retenues x₂ J₂) :
    ∀ β ∈ Icc 0 βmax, ∀ U V W : ℕ, 260 ≤ U → 260 ≤ V → 260 ≤ W →
      Rectangles.SortieR β U V W 1
        (Real.exp (-(5526/1000000) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  intro β hβ
  have hz : Trou β := by
    rcases recouvrement hβ with ((hm | hz₀) | hz₁) | hz₂
    · exact zone_zero_amorce β hm
    · exact union_strates (x := x₀) (y := fun k => x₀ (k + 1)) (J := J₀)
        (fun k hk => ⟨(h₀ k hk).1, Or.inl (h₀ k hk).2⟩) β ⟨hβ.1, hz₀⟩
    · exact union_strates (x := x₁) (y := fun k => x₁ (k + 1)) (J := J₁)
        (fun k hk => ⟨(h₁ k hk).1, Or.inr (Or.inl (h₁ k hk).2)⟩) β ⟨hβ.1, hz₁⟩
    · exact union_strates (x := x₂) (y := fun k => x₂ (k + 1)) (J := J₂)
        (fun k hk => ⟨(h₂ k hk).1, Or.inr (Or.inr (h₂ k hk).2)⟩) β ⟨hβ.1, hz₂⟩
  simpa only [Trou, Nat.cast_one, div_one] using hz


end Module_Balayage.Balayage


/- Part QuatreGrilles -/

/-!
Les trois premières zones donnent déjà la conclusion aux sections de côtés
au moins 260. La zone III emploie la boîte 12³ × 6 à l'échelle 2.
La conclusion commune aux quatre zones porte sur les sections de côtés
au moins 520, avec le même terme de taille finie dans l'exposant.
-/

namespace Rectangles

/-- On conserve l'opérateur, le vecteur propre et toutes les autres données
de la conclusion spectrale lorsque l'on augmente le majorant σ. -/
theorem SortieR.majorer {β σ τ : ℝ} {U V W M : ℕ}
    (h : SortieR β U V W M σ) (hst : σ ≤ τ) : SortieR β U V W M τ := by
  obtain ⟨C, hC, hkb, φ, c, t, hφ, hc, hnorm, ht, htm, hrest⟩ := h
  refine ⟨C, hC, hkb, φ, c, t, hφ, hc, hnorm, ht, htm.trans hst, ?_⟩
  intro f hf
  obtain ⟨hp, hlambda⟩ := hrest f hf
  refine ⟨hp, fun lam hn he => (hlambda lam hn he).trans ?_⟩
  exact mul_le_mul_of_nonneg_right hst (pow_nonneg (norm_nonneg _) _)

end Rectangles

namespace Module_Balayage.Balayage

open Set ChaineHaar SeuilOptimal BoiteWilson

/-- Taux commun à l'échelle 2, exprimé par pas de réseau. -/
def TrouDeux (β : ℝ) : Prop :=
  ∀ U V W : ℕ, 520 ≤ U → 520 ≤ V → 520 ≤ W →
    Rectangles.SortieR β U V W 1
      (Real.exp (-(2763/1000000) - (81/10)/((max U (max V W) : ℕ) : ℝ)))

/-- Les premières zones vérifient en particulier le taux commun. -/
theorem taux_commun {β : ℝ} (h : Trou β) : TrouDeux β := by
  intro U V W hu hv hw
  have hh := h U V W (by omega) (by omega) (by omega)
  apply hh.majorer
  apply Real.exp_le_exp.mpr
  simp only [Nat.cast_one, div_one]
  linarith

/-- Zone III ponctuelle. Le premier terme de l'exposant est divisé par deux. -/
theorem trou_zone_trois {β : ℝ} (hβ : 0 ≤ β)
    (hq : Q (Haar.FHaar β) 12 12 12 6 ≤ 6174/100000) : TrouDeux β := by
  intro U V W hu hv hw
  have hh := Durees.douze_seize_six β hβ (Or.inl hq) U V W hu hv hw
  rw [show -(5526/1000000)/(2 : ℝ) = -(2763/1000000 : ℝ) by norm_num] at hh
  exact hh

/-- Une strate de zone III, avec la marge propre aux données de ses extrémités. -/
theorem strate_zone_trois {x y β : ℝ} (hxy : x < y)
    (h : PasBalayage 12 12 12 6 x y (6174/100000))
    (hβ : 0 ≤ β) (ht : β ∈ Icc x y) : TrouDeux β :=
  trou_zone_trois hβ (strate_choix hxy h β ht)

/-- Grille de zone III seule, aux durées 6 et 12, avec choix local de la marge. -/
theorem zone_trois_choix {x : ℕ → ℝ} {K : ℕ} (hK : 0 < K) (h0 : 0 ≤ x 0)
    (hx : ∀ k, k < K → x k < x (k + 1))
    (h : ∀ k, k < K → PasBalayage 12 12 12 6 (x k) (x (k + 1)) (6174/100000)) :
    ∀ β ∈ Icc (x 0) (x K), TrouDeux β := by
  intro β hβ
  apply trou_zone_trois (h0.trans hβ.1)
  exact couverture (x := x) (P := fun t => Q (Haar.FHaar t) 12 12 12 6 ≤ 6174/100000)
    hK (fun k hk => strate_choix (hx k hk) (h k hk)) β hβ

/-- Une grille vide laisse le bord initial inchangé, quelle que soit x 0. -/
theorem bout_grille_vide (b : ℝ) (x : ℕ → ℝ) : bout_grille b x 0 = b := by
  simp only [bout_grille, if_true]

/-- Si la zone III recouvre la fin b des premières zones,
elle peut utiliser sa strate entière même lorsque b n'est pas l'un de ses nœuds.
Si K = 0 ou si x K ≤ b, le segment obtenu reste celui des premières zones. -/
theorem prolonger_zone_trois {b : ℝ} {x : ℕ → ℝ} {K : ℕ}
    (hb : ∀ β ∈ Icc 0 b, Trou β)
    (hj : 0 < K → x 0 ≤ b)
    (h : ∀ k, k < K → x k < x (k + 1) ∧
      PasBalayage 12 12 12 6 (x k) (x (k + 1)) (6174/100000)) :
    ∀ β ∈ Icc 0 (bout_grille b x K), TrouDeux β := by
  rcases Nat.eq_zero_or_pos K with hK | hK
  · rw [hK, bout_grille_vide]
    exact fun β hβ => taux_commun (hb β hβ)
  rw [bout_grille, if_neg hK.ne']
  intro β hβ
  rcases le_or_gt β b with hleft | hright
  · exact taux_commun (hb β ⟨hβ.1, hleft⟩)
  have ht : β ∈ Icc (x 0) (x K) :=
    ⟨(hj hK).trans hright.le, (le_max_iff.mp hβ.2).resolve_left hright.not_ge⟩
  exact couverture (x := x) (P := fun t => 0 ≤ t → TrouDeux t) hK
    (fun k hk _ hu hpos => strate_zone_trois (h k hk).1 (h k hk).2 hpos hu) β ht hβ.1

/-- **Quatre grilles indépendantes de zéro à βmax.**
Les longueurs des quatre préfixes sont libres, y compris zéro. Le contrôle
porte sur les nœuds d'origine et la cible peut tronquer la dernière strate.
Chaque PasBalayage admet H/4 ou, si H < 8, −log(1−H/8). -/
theorem quatre_grilles {x₀ x₁ x₂ x₃ : ℕ → ℝ} {K₀ K₁ K₂ K₃ : ℕ} {βmax : ℝ}
    (h₀ : ∀ k, k < K₀ → x₀ k < x₀ (k + 1) ∧
      PasBalayage 6 6 6 2 (x₀ k) (x₀ (k + 1)) (181531/1000000))
    (h₁ : ∀ k, k < K₁ → x₁ k < x₁ (k + 1) ∧
      PasBalayage 6 6 6 3 (x₁ k) (x₁ (k + 1)) (6174/100000))
    (h₂ : ∀ k, k < K₂ → x₂ k < x₂ (k + 1) ∧
      PasBalayage 8 8 8 4 (x₂ k) (x₂ (k + 1)) (63/1000))
    (h₃ : ∀ k, k < K₃ → x₃ k < x₃ (k + 1) ∧
      PasBalayage 12 12 12 6 (x₃ k) (x₃ (k + 1)) (6174/100000))
    (j₀ : 0 < K₀ → x₀ 0 ≤ amorce)
    (j₁ : 0 < K₁ → x₁ 0 ≤ bout_grille amorce x₀ K₀)
    (j₂ : 0 < K₂ → x₂ 0 ≤ bout_grille (bout_grille amorce x₀ K₀) x₁ K₁)
    (j₃ : 0 < K₃ → x₃ 0 ≤ bout_grille (bout_grille (bout_grille amorce x₀ K₀) x₁ K₁) x₂ K₂)
    (fin : βmax ≤ bout_grille
      (bout_grille (bout_grille (bout_grille amorce x₀ K₀) x₁ K₁) x₂ K₂) x₃ K₃) :
    ∀ β ∈ Icc 0 βmax, ∀ U V W : ℕ, 520 ≤ U → 520 ≤ V → 520 ≤ W →
      Rectangles.SortieR β U V W 1
        (Real.exp (-(2763/1000000) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  let b := bout_grille (bout_grille (bout_grille amorce x₀ K₀) x₁ K₁) x₂ K₂
  have hb : ∀ β ∈ Icc 0 b, Trou β := by
    simpa only [Trou, Nat.cast_one, div_one] using
      trois_grilles h₀ h₁ h₂ j₀ j₁ j₂ (le_refl b)
  intro β hβ
  exact prolonger_zone_trois hb j₃ h₃ β ⟨hβ.1, hβ.2.trans fin⟩

/-- **Strates sélectionnées dans quatre grilles.** La zone III peut recouvrir
des lacunes des trois premières et inversement. On exige une couverture de
tous les points de la cible, avec l'amorce inconditionnelle au voisinage de zéro. -/
theorem quatre_grilles_selection {x₀ x₁ x₂ x₃ : ℕ → ℝ} {J₀ J₁ J₂ J₃ : Set ℕ} {βmax : ℝ}
    (h₀ : ∀ k ∈ J₀, x₀ k < x₀ (k + 1) ∧
      PasBalayage 6 6 6 2 (x₀ k) (x₀ (k + 1)) (181531/1000000))
    (h₁ : ∀ k ∈ J₁, x₁ k < x₁ (k + 1) ∧
      PasBalayage 6 6 6 3 (x₁ k) (x₁ (k + 1)) (6174/100000))
    (h₂ : ∀ k ∈ J₂, x₂ k < x₂ (k + 1) ∧
      PasBalayage 8 8 8 4 (x₂ k) (x₂ (k + 1)) (63/1000))
    (h₃ : ∀ k ∈ J₃, x₃ k < x₃ (k + 1) ∧
      PasBalayage 12 12 12 6 (x₃ k) (x₃ (k + 1)) (6174/100000))
    (recouvrement : Icc 0 βmax ⊆ Icc 0 amorce ∪ strates_retenues x₀ J₀ ∪
      strates_retenues x₁ J₁ ∪ strates_retenues x₂ J₂ ∪ strates_retenues x₃ J₃) :
    ∀ β ∈ Icc 0 βmax, ∀ U V W : ℕ, 520 ≤ U → 520 ≤ V → 520 ≤ W →
      Rectangles.SortieR β U V W 1
        (Real.exp (-(2763/1000000) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  intro β hβ
  rcases recouvrement hβ with hprev | hnew
  · apply taux_commun
    rcases hprev with ((hm | hz₀) | hz₁) | hz₂
    · exact zone_zero_amorce β hm
    · exact union_strates (x := x₀) (y := fun k => x₀ (k + 1)) (J := J₀)
        (fun k hk => ⟨(h₀ k hk).1, Or.inl (h₀ k hk).2⟩) β ⟨hβ.1, hz₀⟩
    · exact union_strates (x := x₁) (y := fun k => x₁ (k + 1)) (J := J₁)
        (fun k hk => ⟨(h₁ k hk).1, Or.inr (Or.inl (h₁ k hk).2)⟩) β ⟨hβ.1, hz₁⟩
    · exact union_strates (x := x₂) (y := fun k => x₂ (k + 1)) (J := J₂)
        (fun k hk => ⟨(h₂ k hk).1, Or.inr (Or.inr (h₂ k hk).2)⟩) β ⟨hβ.1, hz₂⟩
  · obtain ⟨k, hk⟩ := mem_iUnion.mp hnew
    obtain ⟨hkJ, ht⟩ := mem_iUnion.mp hk
    exact strate_zone_trois (h₃ k hkJ).1 (h₃ k hkJ).2 hβ.1 ht


end Module_Balayage.Balayage


/- Part Torsion -/
noncomputable section
namespace NuitFlux
open Real NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false

structure Torsion (F R t : Table) : Prop where
  nn    : ∀ l m b c, 0 ≤ t l m b c
  plan₁ : ∀ l m b c, 2 ≤ l → t (2*l) m b c ≤ (t l m b c)^2                 -- lecture électrique, axe 1
  plan₂ : ∀ l m b c, 2 ≤ m → t l (2*m) b c ≤ (t l m b c)^2                 -- lecture électrique, axe 2
  trans : ∀ l m b c, t l m b c = t l m c b                                 -- échange des axes 3 et 4
  pair  : ∀ l m b c, 2 ≤ l → t l m b c * (1 + R m b c l) ≤ exp (F l m b c) * R m b c l   -- vide pair
  col   : ∀ l m b, 2 ≤ l → 2 ≤ m → 2 ≤ b → ∃ ε, 0 ≤ ε ∧                      -- lecture magnétique, axe 4
      (∀ c : ℕ, 2 ≤ c → exp (-(c*ε)) ≤ (1 - 2 * t l m b c / exp (F l m b c)) * (1 + R l m b c)) ∧
      (∀ c n : ℕ, 2 ≤ n → n < c → 1 - 2 * t l m b c / exp (F l m b c) ≤ exp (-(((c:ℝ)-n)*ε)) * (1 + R l m b n))

def y (F t : Table) (l m b c : ℕ) := 2*t l m b c / exp (F l m b c)
variable {F R t : Table}
lemma y_nn (ht : Torsion F R t) (l m b c : ℕ) : 0 ≤ y F t l m b c :=
  div_nonneg (mul_nonneg (by norm_num) (ht.nn ..)) (exp_pos _).le
lemma trans_y (h : Boite F R) (ht : Torsion F R t) (l m b c : ℕ) :
    y F t l m b c = y F t l m c b := by
  unfold y
  rw [h.derniere l m b c, ht.trans l m b c]

theorem temoin : Torsion (fun _ _ _ _ => log 3) (fun _ _ _ _ => 2) (fun _ _ _ _ => 1) := by
  constructor
  · intros; norm_num
  · intros; norm_num
  · intros; norm_num
  · intros; rfl
  · intros; rw [exp_log (by norm_num)]; norm_num
  · intro l m b _ _ _
    refine ⟨0, le_rfl, ?_, ?_⟩ <;> intros <;> rw [exp_log (by norm_num)] <;> norm_num

theorem temoin_boite : Boite (fun _ _ _ _ => log 3) (fun _ _ _ _ => 2) := by
  refine ⟨fun _ _ _ => ?_, by intros; rfl, by intros; rfl⟩
  refine ⟨by intros; norm_num, by intros; norm_num, by intros; norm_num,
          by intros; norm_num, 0, ?_⟩
  intros; norm_num

end NuitFlux
end


/- Part Temoin -/
noncomputable section
namespace NuitFlux
open Real NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
/-- Modèle algébrique fini non nul, sans prétention de représenter les intégrales de Wilson. -/
def residu : Table := fun a b c d => if a=2 ∨ b=2 ∨ c=2 ∨ d=2 then 2 else 0
def libre : Table := fun a b c d => log (1+residu a b c d)
def tem : Table := fun a b _ _ => if a=2 ∧ b=2 then 1 else 0
lemma posR (a b c d : ℕ) : 0 ≤ residu a b c d := by unfold residu;split <;> norm_num
theorem boite_temoin : Boite libre residu := by
  constructor
  · intro a b c
    refine ⟨fun i _ => posR a b c i, ?_, ?_, ?_, 0, by intros; simp [libre]⟩
    · intro i j hi hij
      unfold residu
      split_ifs <;> norm_num <;> omega
    · intro i hi
      unfold residu
      split_ifs <;> norm_num <;> omega
    · intro i j k hi hj hk hij
      unfold residu
      split_ifs <;> norm_num <;> omega
  · intro a b c d
    simp [libre,residu,or_assoc,or_left_comm,or_comm]
  · intro a b c d
    simp [libre,residu,or_assoc,or_left_comm,or_comm]
theorem torsion_temoin : Torsion libre residu tem := by
  constructor
  · intros;unfold tem;split <;> norm_num
  · intro l m b c hl
    have hh : 2*l ≠ 2 := by omega
    simp [tem,hh];positivity
  · intro l m b c hm
    have hh : 2*m ≠ 2 := by omega
    simp [tem,hh];positivity
  · intros;rfl
  · intro l m b c hl
    unfold libre tem
    have hp := posR l m b c
    rw [exp_log (by linarith)]
    split
    · rename_i h
      simp [residu,h.1,h.2];norm_num
    · rw [zero_mul]
      exact mul_nonneg (by linarith) (posR ..)
  · intro l m b hl hm hb
    refine ⟨0,le_rfl,?_,?_⟩
    · intro c hc
      by_cases h : l=2 ∧ m=2
      · norm_num [libre,residu,tem,h.1,h.2,exp_log]
      · simp [tem,h,posR]
    · intro c n hn hc
      have hp := posR l m b n
      simp only [mul_zero,neg_zero,exp_zero,one_mul]
      have nn : 0 ≤ 2*tem l m b c/exp (libre l m b c) := by
        unfold tem
        split <;> positivity
      linarith

theorem existe_torsion_non_nulle :
    ∃ F R t : Table, Boite F R ∧ Torsion F R t ∧
      (∀ s, 1 ≤ s → CibleMultiple F s) ∧ t 2 2 260 260 > 0 := by
  refine ⟨libre,residu,tem,boite_temoin,torsion_temoin,?_,by norm_num [tem]⟩
  intro s hs
  left
  norm_num [libre,residu, show s*6 ≠ 2 by omega, show s*4 ≠ 2 by omega, show s*8 ≠ 2 by omega]

end NuitFlux
end


/- Part Cubes -/
noncomputable section
namespace NuitFlux
open Real NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
variable {F R : Table}
lemma tourne (h : Boite F R) (a b c d : ℕ) : F a b c d = F b c d a := by
  rw [h.perm a b c d,h.derniere b c a d]

lemma defaut (h : Boite F R) (a b c d : ℕ) (hd : 2 ≤ d) :
    0 ≤ 2*F a b c d - F a b c (2*d) ∧
    2*F a b c d - F a b c (2*d) ≤ 2*R a b c d ∧
    log (1+R a b c d) ≤ 2*F a b c d - F a b c (2*d) ∧
    2*F a b c d - F a b c (2*d) =
    2*log (1+R a b c d)-log (1+R a b c (2*d)) := by
  have p := h.courbe a b c
  obtain ⟨z,hz⟩ := p.forme
  have hp := p.nn d hd
  have h2 := p.nn (2*d) (by omega)
  have h3 := log_nonneg (show 1 ≤ 1+R a b c d by linarith)
  have h4 := log_nonneg (show 1 ≤ 1+R a b c (2*d) by linarith)
  have h5 := log_le_log (show 0 < 1+R a b c (2*d) by linarith)
    (add_le_add_right (p.mono d (2*d) hd (by omega)) 1)
  have h6 := log_le_sub_one_of_pos (show 0 < 1+R a b c d by linarith)
  rw [hz d hd,hz (2*d) (by omega),Nat.cast_mul,Nat.cast_ofNat]
  constructor
  · linarith
  constructor
  · linarith
  exact ⟨by linarith, by ring⟩

lemma double_dernier (h : Boite F R) (a b : ℕ) {d : ℕ} (hd : 2 ≤ d) :
    F a b (2*d) (2*d) ≤ 4 * F a b d d := by
  have h1 := (defaut h a b d d hd).1
  have h2 := (defaut h a b (2*d) d hd).1
  rw [h.derniere a b (2*d) d] at h2
  linarith

lemma double_premier (h : Boite F R) (a b : ℕ) {d : ℕ} (hd : 2 ≤ d) :
    F (2*d) (2*d) a b ≤ 4 * F d d a b := by
  rw [tourne h (2*d),tourne h (2*d),tourne h d,tourne h d]
  exact double_dernier h a b hd

lemma cube (h : Boite F R) {L : ℕ} (hl : 2 ≤ L) {e : ℝ}
    (b : ∀ a b c, L ≤ a → a ≤ 2*L → L ≤ b → b ≤ 2*L → L ≤ c → c ≤ 2*L → R a b c L ≤ e) :
    16*F L L L L - F (2*L) (2*L) (2*L) (2*L) ≤ 30*e := by
  have M (i j k : ℕ) (i1 : L ≤ i) (i2 : i ≤ 2*L)
      (j1 : L ≤ j) (j2 : j ≤ 2*L) (k1 : L ≤ k) (k2 : k ≤ 2*L) :
      2 * F L i j k - F i j k (2*L) ≤ 2*e := by
    rw [tourne h L i j k]
    exact (defaut h i j k L hl).2.1.trans
      (mul_le_mul_of_nonneg_left (b i j k i1 i2 j1 j2 k1 k2) (by norm_num))
  have a : L ≤ 2*L := by omega
  linarith only [M L L L le_rfl a le_rfl a le_rfl a, M L L (2*L) le_rfl a le_rfl a a le_rfl,
    M L (2*L) (2*L) le_rfl a a le_rfl a le_rfl, M (2*L) (2*L) (2*L) a le_rfl a le_rfl a le_rfl]

/-- Excès sans pression par récurrence sur le rapport dyadique. -/
theorem exces (h : Boite F R) {l : ℕ} (h2 : 2 ≤ l)
    {e : ℝ} (he : 0 ≤ e)
    (hr : ∀ L, l ≤ L → ∀ a b c, L ≤ a → a ≤ 2*L → L ≤ b → b ≤ 2*L →
      L ≤ c → c ≤ 2*L → R a b c L ≤ e)
    (k : ℕ) (L : ℕ) (hl : l ≤ L) :
    (16:ℝ)^k * (F L L L L - 2*e) ≤
    F (L*2^k) (L*2^k) (L*2^k) (L*2^k) := by
  induction k generalizing L with
  | zero => simp; linarith
  | succ k ih =>
    rw [show L*2^(k+1) = 2*L*2^k by ring,pow_succ]
    have a := cube h (h2.trans hl) (hr L hl)
    have b := ih (2*L) (by omega)
    rw [mul_assoc]
    exact le_trans (mul_le_mul_of_nonneg_left (by linarith only [a] :
      16 * (F L L L L - 2*e) ≤ F (2*L) (2*L) (2*L) (2*L)-2*e) (by positivity)) b

lemma marche (h : Boite F R) {l : ℕ} (hl : 2 ≤ l) (k : ℕ) (a b : ℕ) :
    F a b (l*2^k) (l*2^k) ≤ (4:ℝ)^k * F a b l l := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [show l*2^(k+1) = 2*(l*2^k) by ring,pow_succ,mul_comm _ (4:ℝ),mul_assoc]
    have hp : 1 ≤ 2^k := Nat.one_le_pow _ _ (by decide)
    exact le_trans (double_dernier h a b (show 2 ≤ l*2^k by nlinarith))
      (mul_le_mul_of_nonneg_left ih (by norm_num))

lemma marche2 (h : Boite F R) {l : ℕ} (hl : 2 ≤ l) (k : ℕ) (a b : ℕ) :
    F (l*2^k) (l*2^k) a b ≤ (4:ℝ)^k * F l l a b := by
  rw [tourne h (l*2^k),tourne h (l*2^k),tourne h l,tourne h l]
  exact marche h hl k a b

end NuitFlux
end


/- Part Plan -/
noncomputable section
namespace NuitFlux
open Real NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
variable {F R t : Table}
lemma comparer (h : Boite F R) {l a : ℕ} (hl : 2 ≤ l)
    {e : ℝ} (he : 0 ≤ e)
    (hr : ∀ L, l ≤ L → ∀ u v w, L ≤ u → u ≤ 2*L → L ≤ v → v ≤ 2*L →
      L ≤ w → w ≤ 2*L → R u v w L ≤ e)
    (k : ℕ) (ha : a=l*2^(k+1)) :
    4*F l l a a - F (2*l) (2*l) a a ≤ 8*4^(k+1)*e := by
  have H := exces h hl he hr (k+1) l le_rfl
  have J := marche h hl (k+1) l l
  have I := marche2 h (show 2 ≤ 2*l by omega) k a a
  rw [← ha] at H J
  rw [show 2*l*2^k=a by rw [ha]; ring] at I
  rw [show (16:ℝ)^(k+1)=(4^k)^2*16 by
        rw [pow_succ,← pow_mul,Nat.mul_comm, pow_mul];norm_num] at H
  rw [pow_succ] at J ⊢
  apply le_of_mul_le_mul_left _ (show (0:ℝ) < 4^k by positivity)
  linarith only [H,I,mul_le_mul_of_nonneg_left J (show (0:ℝ) ≤ 4^k by positivity)]

lemma paire_defaut (h : Boite F R) (ht : Torsion F R t) {l a : ℕ} (hl : 2 ≤ l)
    (hd : 4*F l l a a - F (2*l) (2*l) a a ≤ 128/32500) :
    y F t l l a a ≤ 99/50000 := by
  have h0 := defaut h l a a l hl
  have h1 := (defaut h a a (2*l) l hl).1
  rw [← tourne h l l a a, ← tourne h (2*l) l a a] at h0
  rw [← tourne h l a a (2*l),← tourne h (2*l) a a (2*l),
      ← tourne h (2*l) l a a,← tourne h (2*l) (2*l) a a] at h1
  let r := R l a a l
  have hn : 0 ≤ r := (h.courbe ..).nn _ hl
  have h2 := (h.courbe l a a).nn (2*l) (by omega)
  have hc : R l a a (2*l) ≤ r^2 := (h.courbe l a a).carre _ hl
  let D := 2*F l l a a - F (2*l) l a a
  have hb : D ≤ 64/32500 := by unfold D; linarith only [h1,hd]
  have z : r/(1+r) ≤ D := by
    have z := log_le_sub_one_of_pos (show 0 < (1+r)⁻¹ by positivity)
    rw [log_inv] at z
    have w : r/(1+r) = 1-(1+r)⁻¹ := by field_simp; ring
    rw [w]
    exact le_trans (by linarith : 1-(1+r)⁻¹ ≤ log (1+r)) h0.2.2.1
  have hu : r ≤ 1/500 := by
    have hm := (div_le_iff₀ (by positivity : 0 < 1+r)).mp (z.trans hb)
    linarith
  have ee : exp (-D) = (1+R l a a (2*l))/(1+r)^2 := by
    have hz : D=2*log (1+r)-log (1+R l a a (2*l)) := h0.2.2.2
    rw [hz,neg_sub,exp_sub,exp_log (by positivity),two_mul (log (1+r)),exp_add,exp_log (by positivity),sq]
  have hlow := add_one_le_exp (-D)
  rw [ee] at hlow
  have hm := (le_div_iff₀ (by positivity : 0 < (1+r)^2)).mp hlow
  have her : 2*r ≤ (64/32500)*(1+r)^2 := by
    linarith only [hc,hm,mul_le_mul_of_nonneg_right hb (sq_nonneg (1+r))]
  have hh : y F t l l a a ≤ 2*r/(1+r) := by
    unfold y
    rw [div_le_div_iff₀ (exp_pos _) (by positivity)]
    change 2*t l l a a * (1+r) ≤ 2*r * exp (F l l a a)
    have hq : t l l a a*(1+r) ≤ exp (F l l a a)*r := ht.pair l l a a hl
    linarith
  apply hh.trans
  rw [div_le_iff₀ (by positivity)]
  have hsmall : (64/32500:ℝ)*(1+r) ≤ 99/50000 := by linarith
  linarith only [her,mul_le_mul_of_nonneg_right hsmall (by positivity : 0 ≤ 1+r)]

lemma quart (ht : Torsion F R t) {l a : ℕ} (hl : 2 ≤ l)
    (hd : 4*F l l a a - F (2*l) (2*l) a a ≤ 128/32500) :
    y F t (2*l) (2*l) a a ≤ (y F t l l a a)^4 * (21/160) := by
  have h1 : t (2*l) (2*l) a a ≤ (t l l a a)^4 := by
    have hp := ht.plan₁ l l a a hl
    refine (ht.plan₂ (2*l) l a a hl).trans ?_
    rw [show (4:ℕ) = 2*2 by decide,pow_mul]
    exact pow_le_pow_left₀ (ht.nn ..) hp 2
  have z := add_one_le_exp (F (2*l) (2*l) a a-4*F l l a a)
  have hz : (20/21:ℝ) ≤ exp (F (2*l) (2*l) a a-4*F l l a a) := by linarith
  rw [exp_sub, le_div_iff₀ (exp_pos _),show (4:ℝ)*F l l a a = (4:ℕ)*F l l a a by norm_num,
      exp_nat_mul] at hz
  unfold y
  rw [div_pow,div_mul_eq_mul_div,div_le_div_iff₀ (exp_pos _) (by positivity)]
  linarith only [mul_le_mul_of_nonneg_right h1 (show 0 ≤ (exp (F l l a a))^4 by positivity),
    mul_le_mul_of_nonneg_left hz (show 0 ≤ (t l l a a)^4 by positivity)]

end NuitFlux
end


/- Part Trace -/
noncomputable section
namespace NuitFlux
open Real NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
variable {F R : Table}
lemma gros : (130000 : ℝ) ≤ exp (117864/10000) := by
  have P := pow_le_pow_left₀ (by norm_num) exp_one_gt_d9.le 11
  have S := pow_le_pow_left₀ (by norm_num) (add_one_le_exp (7864/640000)) 64
  have D := mul_le_mul P S (by positivity) (by positivity)
  rw [← exp_nat_mul,← exp_nat_mul,← exp_add] at D
  norm_num at D ⊢
  linarith
lemma amorce_flux : (99/50000:ℝ) ≤ (1/25)*exp (-3) := by
  have p := pow_le_pow_left₀ (exp_pos _).le exp_one_lt_d9.le 3
  rw [← exp_nat_mul] at p
  norm_num at p
  rw [exp_neg,← div_eq_mul_inv,le_div_iff₀ (exp_pos _)]
  linarith
lemma gros_j (j : ℕ) :
    130000*(4:ℝ)^j ≤ exp (81/20+77364/10000 * 2^j) := by
  induction j with
  | zero => norm_num;convert gros using 1 <;> norm_num
  | succ j ih =>
    have hp : (1:ℝ) ≤ 2^j := one_le_pow₀ (by norm_num)
    have h : (4:ℝ) ≤ exp (77364/10000 * 2^j) :=
      le_trans (by linarith) (add_one_le_exp _)
    rw [pow_succ,pow_succ,← mul_assoc]
    have w := mul_le_mul ih h (by norm_num) (by positivity)
    rw [← exp_add] at w
    exact w.trans (exp_le_exp.mpr (le_of_eq (by ring)))
lemma relai {s : ℕ} (h : Boite F R) (hs : 1 ≤ s) (hx : CibleMultiple F s)
    (u v w L n : ℕ) (hu : s*260 ≤ u) (hv : s*260 ≤ v) (hw : s*260 ≤ w)
    (hu' : u ≤ L) (hv' : v ≤ L) (hw' : w ≤ L) (hn : long L ≤ n) :
    R u v w n < exp (-((n:ℝ) * (5526/1000000) / s + 81/20)) := by
  have hL : s*260 ≤ L := by omega
  have p := borne_trace h hs hx u v w L n hu hv hw hL hn
  unfold lire at p
  rw [min_eq_left hu',min_eq_left hv',min_eq_left hw'] at p
  have h0 : 0 < (L:ℝ) := by exact_mod_cast (by omega : 0 < L)
  have f : (L:ℝ) ≤ 2*n := by exact_mod_cast (by unfold long at hn; omega : L ≤ 2*n)
  refine lt_of_lt_of_le p (exp_le_exp.mpr ?_)
  unfold cout
  rw [mul_sub, ← mul_div_assoc, ← mul_div_assoc]
  have gx : (81/20:ℝ) ≤ n*(81/10)/L := by
    rw [le_div_iff₀ h0];linarith
  rw [mul_neg,neg_div]
  linarith
lemma defaut_plan (h : Boite F R) {s : ℕ} (hs : 1 ≤ s) (hx : CibleMultiple F s)
    (j : ℕ) {l a : ℕ} (hl : l=1400*s*2^j) (ha : a=11200*s*4^j) :
    4*F l l a a - F (2*l) (2*l) a a ≤ 128/32500 := by
  have hp : 1 ≤ 2^j := Nat.one_le_pow _ _ (by decide)
  have ht : s*260 ≤ l := by rw [hl]; nlinarith
  have hy : a=l*2^(j+2+1) := by
    rw [ha,hl,show (4:ℕ) = 2^2 by decide, ← pow_mul, show 2*j=j+j by omega, pow_add, pow_add _ (j+2),pow_add _ j 2]
    ring
  have hr (L : ℕ) (hL : l ≤ L) (u v w : ℕ) (u0 : L ≤ u) (u1 : u ≤ 2*L)
      (v0 : L ≤ v) (v1 : v ≤ 2*L) (w0 : L ≤ w) (w1 : w ≤ 2*L) :
      R u v w L ≤ 1/(130000*4^j) := by
    have d := relai h hs hx u v w (2*L) L (by omega) (by omega) (by omega)
      u1 v1 w1 (by unfold long; omega)
    rw [exp_neg] at d
    have g : (77364:ℝ)/10000 * 2^j ≤ (L:ℝ)*(5526/1000000)/s := by
      rw [le_div_iff₀ (by positivity)]
      rw [hl] at hL
      have hh : (1400:ℝ)*s*2^j ≤ L := by exact_mod_cast hL
      linarith
    have q := (gros_j j).trans (exp_le_exp.mpr
      (show (81:ℝ)/20 + 77364/10000 * 2^j ≤ L*(5526/1000000)/s+81/20 by linarith))
    rw [one_div]
    refine d.le.trans ?_
    simpa only [one_div] using one_div_le_one_div_of_le (by positivity) q
  have p := comparer h (by omega : 2 ≤ l)
    (show (0:ℝ) ≤ 1/(130000*4^j) by positivity) hr (j+2) hy
  exact p.trans (by rw [pow_add,pow_add]; field_simp; exact le_of_eq (by ring))
lemma thermique (h : Boite F R) {s : ℕ} (hs : 1 ≤ s) (hx : CibleMultiple F s)
    (j : ℕ) {l a n : ℕ} (hl : s*260 ≤ l) (hla : l ≤ a)
    (ha : 11200*s*4^j ≤ a) (hn : long a ≤ n) :
    R l l a n ≤ exp (-(12*4^j))/100000000 := by
  have p := relai h hs hx l l a a n hl hl (by omega) hla hla le_rfl hn
  have g : (30:ℝ) * 4^j ≤ (n:ℝ)*(5526/1000000)/s := by
    rw [le_div_iff₀ (by positivity)]
    have u : 11200*s*4^j ≤ 2*n := by unfold long at hn;omega
    have uu : (11200:ℝ)*s*4^j ≤ 2*n := by exact_mod_cast u
    have t : 0 ≤ (s:ℝ) * 4^j := by positivity
    linarith
  have big : (100000000:ℝ) ≤ exp 20 := by
    have q := pow_le_pow_left₀ (by norm_num) exp_one_gt_d9.le 20
    rw [← exp_nat_mul] at q
    norm_num at q
    linarith
  refine p.le.trans ?_
  rw [le_div_iff₀ (by norm_num)]
  refine (mul_le_mul_of_nonneg_left big (exp_pos _).le).trans ?_
  rw [← exp_add,exp_le_exp]
  linarith [show (1:ℝ) ≤ 4^j from one_le_pow₀ (by norm_num)]

end NuitFlux
end


/- Part Colonne -/
noncomputable section
namespace NuitFlux
open Real NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
variable {F R t : Table}
lemma prix_col {u v e x y : ℝ} (he : 0 ≤ e)
    (hy : 0 ≤ y) (hu : 0 ≤ u) (hu' : u ≤ 1/100)
    (h : 1-u ≤ exp (-x)*(1+e)) (k : exp (-y) ≤ (1-v)*(1+e)) :
    99/100*x ≤ u+e ∧ v ≤ y+e := by
  have p := add_one_le_exp x
  have z := add_one_le_exp (-y)
  have f := mul_le_mul_of_nonneg_left h (exp_pos x).le
  rw [← mul_assoc, ← exp_add, add_neg_cancel, exp_zero, one_mul] at f
  have q := (mul_le_mul_of_nonneg_right p (show 0 ≤ 1-u by linarith)).trans f
  constructor
  · by_cases hx : 0 ≤ x
    · nlinarith
    · linarith
  · by_cases hv : 0 ≤ v
    · nlinarith
    · linarith

lemma colonne (ht : Torsion F R t) {l m b a n c : ℕ}
    (hl : 2 ≤ l) (hm : 2 ≤ m) (hb : 2 ≤ b) (ha : n < a) (hn : 2 ≤ n) (hc : 2 ≤ c)
    {e p : ℝ} (he : 0 ≤ e) (hp : 0 ≤ p)
    (hr : R l m b n ≤ e) (hr' : R l m b c ≤ e)
    (hRc : 0 ≤ R l m b c)
    (hfac : (c:ℝ) ≤ p*(99/100)*((a:ℝ)-n))
    (h0 : y F t l m b a ≤ 1/100) :
    y F t l m b c ≤ p*(y F t l m b a+e)+e := by
  obtain ⟨ε,hε,u,v⟩ := ht.col l m b hl hm hb
  have t1 := (v a n hn ha).trans
    (mul_le_mul_of_nonneg_left (add_le_add_right hr 1) (exp_pos _).le)
  have t2 := u c hc
  have hu : 0 ≤ 1-y F t l m b c := by
    exact nonneg_of_mul_nonneg_left ((exp_pos _).le.trans t2) (by linarith : 0 < 1+R l m b c)
  have t3 := t2.trans (mul_le_mul_of_nonneg_left (add_le_add_right hr' 1) hu)
  obtain ⟨d,f⟩ := prix_col he (mul_nonneg (Nat.cast_nonneg c) hε) (y_nn ht l m b a) h0 t1 t3
  apply f.trans
  refine add_le_add_left ?_ _
  exact le_trans (mul_le_mul_of_nonneg_right hfac hε)
    (by rw [mul_assoc, mul_assoc]; exact mul_le_mul_of_nonneg_left d hp)

lemma paire_col (h : Boite F R) (ht : Torsion F R t) {l a b : ℕ}
    (hl : 2 ≤ l) (ha : 100 ≤ a) (hab : a ≤ b) (hba : 5*b ≤ 8*a)
    {e : ℝ} (he : 0 ≤ e) (he' : e ≤ 1/10000)
    (hr : ∀ i j, a ≤ i → i ≤ b → long i ≤ j → R l l i j ≤ e)
    (h0 : y F t l l a a ≤ 1/1000) :
    y F t l l b b ≤ 40*y F t l l a a+60*e := by
  have pm : (b:ℝ) ≤ 4*(99/100)*((a:ℝ)-long a) := by
    have hh : 100*b+396*long a ≤ 396*a := by unfold long; omega
    have hx : 100*(b:ℝ)+396*long a ≤ 396*a := by exact_mod_cast hh
    linarith
  have qm : (b:ℝ) ≤ 9*(99/100)*((a:ℝ)-long b) := by
    have hh : 100*b+891*long b ≤ 891*a := by unfold long; omega
    have hx : 100*(b:ℝ)+891*long b ≤ 891*a := by exact_mod_cast hh
    linarith
  have hna : 2 ≤ long a := by unfold long; omega
  have hnb : 2 ≤ long b := by unfold long; omega
  have p := colonne ht hl hl (by omega) (show long a < a by unfold long; omega) hna
    (show 2 ≤ b by omega) he (by norm_num : (0:ℝ) ≤ 4)
    (hr a (long a) le_rfl hab le_rfl) (hr a b le_rfl hab (by unfold long; omega))
    ((h.courbe ..).nn b (by omega)) pm (by linarith)
  rw [trans_y h ht l l a b] at p
  have q := colonne ht hl hl (by omega) (show long b < a by unfold long; omega) hnb
    (show 2 ≤ b by omega) he (by norm_num : (0:ℝ) ≤ 9)
    (hr b (long b) hab le_rfl le_rfl) (hr b b hab le_rfl (by unfold long; omega))
    ((h.courbe ..).nn b (by omega)) qm (by linarith)
  linarith [y_nn ht l l a a]

end NuitFlux
end


/- Part FluxAire -/
noncomputable section
namespace NuitFlux
open Real NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
variable {F R t : Table}
lemma ferme (h : Boite F R) (ht : Torsion F R t)
    {l a : ℕ} (hl : 2 ≤ l) (ha : 100 ≤ a) (div : 25 ∣ a)
    {E : ℝ} (he : 0 ≤ E) (he' : E ≤ 1/10)
    (hr : ∀ i j, a ≤ i → long i ≤ j → R l l i j ≤ E/100000000)
    (h0 : y F t l l a a ≤ 4/10000000*E) :
    y F t l l (4*a) (4*a) ≤ (1/25)*E := by
  let b := 8*a/5
  let c := 64*a/25
  have hh (u v : ℕ) (hu : a ≤ u) (hv : u ≤ v) (hw : 5*v ≤ 8*u)
      (hy : y F t l l u u ≤ 1/1000) :
      y F t l l v v ≤ 40 * y F t l l u u + 60 * (E/100000000) :=
    paire_col h ht hl (by omega) hv hw (by positivity) (by linarith)
      (fun i j hi _ hj => hr i j (hu.trans hi) hj) hy
  obtain ⟨k,hk⟩ := div
  have ab : a ≤ b := by unfold b;omega
  have bc : b ≤ c := by unfold b c;omega
  have p := hh a b le_rfl ab (by unfold b;omega) (by linarith)
  have q := hh b c ab bc (by unfold b c;omega) (by linarith)
  have u := hh c (4*a) (ab.trans bc) (by unfold c;omega) (by unfold c;omega) (by linarith)
  linarith

lemma pas_flux (h : Boite F R) (ht : Torsion F R t) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) (j : ℕ) {l a : ℕ}
    (hl : l=1400*s*2^j) (ha : a=11200*s*4^j)
    (hyp : y F t l l a a ≤ (1/25) * exp (-(3*4^j))) :
    y F t (2*l) (2*l) (4*a) (4*a) ≤ (1/25) * exp (-(12*4^j)) := by
  have hp : 1 ≤ 2^j := Nat.one_le_pow _ _ (by decide)
  have ht2 : s*260 ≤ l := by rw [hl]; nlinarith
  have tla : 2*l ≤ a := by
    have hpow : 2^j ≤ (4:ℕ)^j := Nat.pow_le_pow_left (by decide) j
    rw [hl,ha]; nlinarith
  have ha25 : 25 ∣ a := by
    refine ⟨448*s*4^j, ?_⟩
    rw [ha];ring
  have HE : exp (-(12*4^j)) ≤ 1/10 := by
    rw [exp_neg,← one_div]
    exact one_div_le_one_div_of_le (by norm_num)
      ((show (10:ℝ) ≤ 12*4^j+1 by linarith [show (1:ℝ) ≤ 4^j from one_le_pow₀ (by norm_num)]).trans
        (add_one_le_exp _))
  refine ferme h ht (by omega) (by omega) ha25 (exp_pos _).le HE ?_ ?_
  · intro i n hi hn
    exact thermique h hs hx j (by omega) (by omega) (ha ▸ hi) hn
  · have u := quart ht (show 2 ≤ l by omega) (defaut_plan h hs hx j hl ha)
    have v := pow_le_pow_left₀ (y_nn ht l l a a) hyp 4
    rw [mul_pow,← exp_nat_mul,
      show (↑(4:ℕ):ℝ)* -(3*4^j)= -(12*4^j) by push_cast;ring] at v
    linarith [exp_pos (-(12*(4:ℝ)^j))]

theorem flux_y {F R t : Table} (h : Boite F R) (ht : Torsion F R t) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) (j : ℕ) :
    y F t (1400*s*2^j) (1400*s*2^j) (11200*s*4^j) (11200*s*4^j) ≤
      (1/25) * exp (-(3*4^j)) := by
  induction j with
  | zero =>
    refine (paire_defaut h ht ?_ (defaut_plan h hs hx 0 rfl rfl)).trans ?_
    · simp;omega
    · simpa using amorce_flux
  | succ j ih =>
    rw [show (1400*s*2^(j+1))=2*(1400*s*2^j) by ring,
        show (11200*s*4^(j+1))=4*(11200*s*4^j) by ring,
        show (3:ℝ)*4^(j+1) = 12*4^j by ring]
    exact pas_flux h ht hs hx j rfl rfl ih

theorem flux_aire {F R t : Table} (h : Boite F R) (ht : Torsion F R t) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) (j : ℕ) :
    2 * t (1400*s*2^j) (1400*s*2^j) (11200*s*4^j) (11200*s*4^j)
      ≤ (1/25) * exp (-(3*4^j)) * exp (F (1400*s*2^j) (1400*s*2^j) (11200*s*4^j) (11200*s*4^j)) :=
  (div_le_iff₀ (exp_pos _)).mp (flux_y h ht hs hx j)

end NuitFlux
end

/- Part Poids -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory BoiteWilson ChaineHaar.Haar Real NuitFlux NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option linter.unusedSimpArgs false

def signe4 (a b c d : ℕ) (p : Face4 a b c d) : ℝ :=
  if p.1.1.val = 0 ∧ p.1.2.1.val = 0 ∧ p.2.val = (0,1) then -1 else 1

def poidsLocal {V : Type*} [Fintype V] {k : ℕ} (pas : V → Fin k → V)
    (w : V × Plan k → ℝ) (U : V × Fin k → unitary (Quaternion ℝ)) : ℝ :=
  ∏ p : V × Plan k, WilsonQuat.wilsonW (w p) (TransfertFini.faceHol U (bordCarre pas p))

/- NOTE (twisted partition function). `ZTordu β a b c d` is the same integral as `ZHaar β a b c d`, except that β is replaced by −β on the plaquettes of the
plane (0,1) whose base point has coordinates 0 and 1 equal to 0. This is a 't Hooft twist by the centre element −1 of SU(2) in the plane (0,1).
`tHaar` = (ZHaar − ZTordu)/2 is the part of Z with odd electric flux. -/
def ZTordu (β : ℝ) (a b c d : ℕ) : ℝ :=
  ∫ U, poidsLocal (pas4 a b c d) (fun p => β * signe4 a b c d p) U
     ∂(Measure.pi fun _ : Lien4 a b c d => haarSU2)

def tHaar (β : ℝ) (l m b c : ℕ) : ℝ := (ZHaar β l m b c - ZTordu β l m b c) / 2

theorem continu_local {V : Type*} [Fintype V] {k : ℕ} (pas : V → Fin k → V)
    (w : V × Plan k → ℝ) : Continuous (poidsLocal pas w) := by
  have hRe : Continuous (fun q : Quaternion ℝ => q.re) := by
    first
    | exact Quaternion.continuous_re
    | exact Quaternion.continuous_re _
    | exact Quaternion.lipschitzWith_re.continuous
  have hW (p : V × Plan k) : Continuous (WilsonQuat.wilsonW (w p)) := by
    unfold WilsonQuat.wilsonW
    exact Real.continuous_exp.comp (continuous_const.mul (hRe.comp continuous_subtype_val))
  have happ (l : V × Fin k) :
      Continuous (fun U : V × Fin k → unitary (Quaternion ℝ) => U l) :=
    continuous_apply l
  unfold poidsLocal
  refine continuous_finsetProd _ ?_
  intro p _
  refine (hW p).comp ?_
  let v := p.1
  let i := p.2.val.1
  let j := p.2.val.2
  change Continuous (fun U : V × Fin k → unitary (Quaternion ℝ) =>
    U (v, i) * (U (pas v i, j) * ((U (pas v j, i))⁻¹ * ((U (v, j))⁻¹ * 1))))
  exact (happ (v, i)).mul ((happ (pas v i, j)).mul
    ((happ (pas v j, i)).inv.mul ((happ (v, j)).inv.mul continuous_const)))

theorem integrable_local {V : Type*} [Fintype V] {k : ℕ} (pas : V → Fin k → V)
    (w : V × Plan k → ℝ) :
    Integrable (poidsLocal pas w) (Measure.pi fun _ : V × Fin k => haarSU2) :=
  (continu_local pas w).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

theorem ZTordu_pos (β : ℝ) (a b c d : ℕ) : 0 < ZTordu β a b c d := by
  let w := fun p => β * signe4 a b c d p
  let μ := Measure.pi fun _ : Lien4 a b c d => haarSU2
  let f := poidsLocal (pas4 a b c d) w
  have hf (U) : 0 < f U := by
    apply Finset.prod_pos
    intros
    exact exp_pos _
  change 0 < ∫ U, f U ∂μ
  rw [integral_pos_iff_support_of_nonneg (fun U => (hf U).le) (integrable_local _ _)]
  have he : Function.support f = Set.univ := by
    ext x; simp [Function.mem_support, (hf x).ne']
  rw [he]; simp [μ]

theorem ZTordu_zero (a b c d : ℕ) : ZTordu 0 a b c d = 1 := by
  simp [ZTordu, poidsLocal, WilsonQuat.wilsonW]

theorem tHaar_zero (a b c d : ℕ) : tHaar 0 a b c d = 0 := by
  simp [tHaar, ZTordu_zero, ZHaar, poids4, WilsonQuat.wilsonW]


end NuitHaarTordu
end

/- Part Permutation -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory BoiteWilson ChaineHaar.Haar Real NuitFlux NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option linter.unusedSimpArgs false

theorem local_configMap {V V' : Type*} {k : ℕ} [Fintype V] [Fintype V']
    (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (pas : V → Fin k → V) (pas' : V' → Fin k → V')
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i))
    (w : V × Plan k → ℝ) (w' : V' × Plan k → ℝ)
    (hw : ∀ p : V × Plan k, w p = w' (s p.1, planPerm σ p.2))
    (U : V × Fin k → unitary (Quaternion ℝ)) :
    poidsLocal pas w U = poidsLocal pas' w' (configMap σ s U) := by
  let e : (V × Plan k) ≃ (V' × Plan k) := s.prodCongr (planPermEquiv σ)
  unfold poidsLocal
  rw [← Equiv.prod_comp e (fun q : V' × Plan k =>
          WilsonQuat.wilsonW (w' q) (TransfertFini.faceHol (configMap σ s U) (bordCarre pas' q)))]
  apply Finset.prod_congr rfl
  intro p _
  rw [hw p]
  exact ChaineHaar.Geo.poidsGen_face_configMap σ s pas pas' hs _
    (wilsonW_inv_SU2 _) U p

theorem integral_local_perm {V V' : Type*} [Fintype V] [Fintype V'] {k : ℕ}
    (pas : V → Fin k → V) (pas' : V' → Fin k → V') (σ : Fin k ≃ Fin k) (s : V ≃ V')
    (hs : ∀ v i, s (pas v i) = pas' (s v) (σ i)) (w : V × Plan k → ℝ) (w' : V' × Plan k → ℝ)
    (hw : ∀ p : V × Plan k, w p = w' (s p.1, planPerm σ p.2)) :
    ∫ U, poidsLocal pas w U ∂(Measure.pi fun _ : V × Fin k => haarSU2) =
      ∫ U, poidsLocal pas' w' U ∂(Measure.pi fun _ : V' × Fin k => haarSU2) := by
  classical
  let μ := Measure.pi fun _ : V × Fin k => haarSU2
  let ν := Measure.pi fun _ : V' × Fin k => haarSU2
  let e : ((V × Fin k) → unitary (Quaternion ℝ)) ≃ᵐ
      ((V' × Fin k) → unitary (Quaternion ℝ)) :=
    MeasurableEquiv.arrowCongr' (s.prodCongr σ) (MeasurableEquiv.refl (unitary (Quaternion ℝ)))
  have hcfg (U : V × Fin k → unitary (Quaternion ℝ)) : e U = configMap σ s U := by
    first
    | rfl
    | funext l
      rcases l with ⟨v, i⟩
      rfl
  have he : MeasurePreserving e μ ν := by
    dsimp only [e, μ, ν]
    first
    | apply measurePreserving_arrowCongr' <;>
        first
        | exact MeasurePreserving.id _
        | intro i; exact MeasurePreserving.id _
        | infer_instance
    | apply MeasurableEquiv.measurePreserving_arrowCongr' <;>
        first
        | exact MeasurePreserving.id _
        | intro i; exact MeasurePreserving.id _
        | infer_instance
    | apply MeasurePreserving.arrowCongr' <;>
        first
        | exact MeasurePreserving.id _
        | intro i; exact MeasurePreserving.id _
        | infer_instance
  calc
    ∫ U, poidsLocal pas w U ∂μ =
        ∫ U, poidsLocal pas' w' (e U) ∂μ := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun U =>
        (local_configMap σ s pas pas' hs w w' hw U).trans
          (congrArg (poidsLocal pas' w') (hcfg U).symm)
    _ = ∫ U, poidsLocal pas' w' U ∂ν := by
      first
      | exact he.integral_comp' (poidsLocal pas' w')
      | exact he.integral_comp e.measurableEmbedding (poidsLocal pas' w')


theorem plan12 (p : Plan 4) :
    (planPerm (Equiv.swap 0 1) p).val = (0,1) ↔ p.val = (0,1) := by
  revert p
  decide

theorem ZTordu_12 (β : ℝ) (a b c d : ℕ) :
    ZTordu β a b c d = ZTordu β b a c d := by
  unfold ZTordu
  refine integral_local_perm _ _ (Equiv.swap 0 1) (site12 a b c d)
    (pas4_site12 a b c d) _ _ ?_
  intro p
  simp only [signe4, site12, Equiv.coe_fn_mk, plan12]
  simp only [and_left_comm]

theorem tHaar_12 (β : ℝ) (a b c d : ℕ) :
    tHaar β a b c d = tHaar β b a c d := by
  have he := congrArg exp (FHaar_s12 β a b c d)
  simp only [FHaar, exp_log (ZHaar_pos _ _ _ _ _)] at he
  unfold tHaar
  rw [he, ZTordu_12 β a b c d]

theorem plan34 (p : Plan 4) :
    (planPerm (Equiv.swap 2 3) p).val = (0,1) ↔ p.val = (0,1) := by
  revert p
  decide

theorem ZTordu_34 (β : ℝ) (a b c d : ℕ) :
    ZTordu β a b c d = ZTordu β a b d c := by
  unfold ZTordu
  refine integral_local_perm _ _ (Equiv.swap 2 3) (site34 a b c d)
    (pas4_site34 a b c d) _ _ ?_
  intro p
  simp only [signe4, site34, Equiv.coe_fn_mk, plan34]
  <;> rfl

theorem tHaar_34 (β : ℝ) (a b c d : ℕ) :
    tHaar β a b c d = tHaar β a b d c := by
  have he := congrArg exp (FHaar_s34 β a b c d)
  simp only [FHaar, exp_log (ZHaar_pos _ _ _ _ _)] at he
  unfold tHaar
  rw [he, ZTordu_34 β a b c d]


end NuitHaarTordu
end

/- Part Tranches -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory BoiteWilson ChaineHaar.Haar Real NuitFlux NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option linter.unusedSimpArgs false
open ChaineHaar ChaineHaar.Geo

abbrev tw_TranchePair (a b c d : ℕ) :=
  (Fin d → Lien3 a b c → unitary (Quaternion ℝ)) × (Fin d → Site3 a b c → unitary (Quaternion ℝ))

def signe3 (a b c : ℕ) (p : Face3 a b c) : ℝ :=
  if p.1.1.val = 0 ∧ p.1.2.1.val = 0 ∧ p.2.val = (0,1) then -1 else 1

lemma spat_signe {a b c d : ℕ} (t : Fin d) (p : Face3 a b c) :
    signe4 a b c d (faceSpat t p) = signe3 a b c p := by
  have e : ∀ q : Plan 3, (planSpatial q).val = (0,1) ↔ q.val = (0,1) := by decide
  simp only [signe4, signe3, faceSpat,e]
  <;> rfl
lemma temp_signe {a b c d : ℕ} (t : Fin d) (e : Lien3 a b c) :
    signe4 a b c d (faceTemp t e) = 1 := by
  have h : ∀ i : Fin 3, (planTemporel i).val ≠ (0,1) := by decide
  simp [signe4, faceTemp,h]

def espaceTw (β : ℝ) (a b c : ℕ) :=
  poidsLocal (pas3 a b c) (fun p => β * signe3 a b c p)
lemma decodeTw (β : ℝ) (a b c d : ℕ)
    (xs : Fin d → Lien3 a b c → unitary (Quaternion ℝ)) (hs : Fin d → Site3 a b c → unitary (Quaternion ℝ)) :
    poidsLocal (pas4 a b c d) (fun p => β * signe4 a b c d p) (configDe xs hs) =
      ∏ t : Fin d,
        (espaceTw β a b c (xs t) *
          TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β)
            (xs t) (hs t) (xs (suivant t))) := by
  unfold poidsLocal
  calc
    _ = ∏ q : (Fin d × Face3 a b c) ⊕ (Fin d × Lien3 a b c),
          WilsonQuat.wilsonW (β * signe4 a b c d (faceFrom a b c d q)) (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceFrom a b c d q))) := by
      symm
      apply Fintype.prod_equiv (faceEquiv a b c d)
      intro q
      rfl
    _ = (∏ tp : Fin d × Face3 a b c,
          WilsonQuat.wilsonW (β * signe4 a b c d (faceSpat tp.1 tp.2)) (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceSpat tp.1 tp.2)))) *
        (∏ te : Fin d × Lien3 a b c,
          WilsonQuat.wilsonW (β * signe4 a b c d (faceTemp te.1 te.2)) (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceTemp te.1 te.2)))) := by
      rw [Fintype.prod_sum_type]
      rfl
    _ = (∏ t : Fin d,
          espaceTw β a b c (xs t)) *
        (∏ t : Fin d,
          TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β)
            (xs t) (hs t) (xs (suivant t))) := by
      simp only [Fintype.prod_prod_type, Geo.holSpatial, Geo.holTemporel,
        espaceTw, poidsLocal, TransfertFini.temporal, slice3, spat_signe, temp_signe, mul_one]
    _ = _ := by
      rw [Finset.prod_mul_distrib]

theorem ZTordu_tranches (β : ℝ) (a b c d : ℕ) :
    ZTordu β a b c d =
      ∫ p, ∏ t : Fin d,
        (espaceTw β a b c (p.1 t) *
          TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) (p.1 t) (p.2 t) (p.1 (suivant t)))
        ∂(mesTranches a b c d) := by
  let f : tw_TranchePair a b c d → Config4 (unitary (Quaternion ℝ)) a b c d :=
    fun p => configDe p.1 p.2
  let w : Config4 (unitary (Quaternion ℝ)) a b c d → ℝ :=
    poidsLocal (pas4 a b c d) (fun p => β * signe4 a b c d p)
  have hf : Measurable f := (measurePreserving_configDe a b c d).measurable
  have hmap : Measure.map f (mesTranches a b c d) =
      Measure.pi (fun _ : Lien4 a b c d => haarSU2) :=
    (measurePreserving_configDe a b c d).map_eq
  have hwc : Continuous w := continu_local _ _
  have hw : AEStronglyMeasurable w (Measure.map f (mesTranches a b c d)) := by
    first
    | exact hwc.aestronglyMeasurable
    | exact hwc.measurable.aestronglyMeasurable
  unfold ZTordu
  calc
    _ = ∫ U, w U ∂(Measure.map f (mesTranches a b c d)) := by
      rw [hmap] <;> rfl
    _ = ∫ p, w (f p) ∂(mesTranches a b c d) := by
      first
      | exact integral_map hf.aemeasurable hw
      | exact integral_map hf hw
    _ = _ := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun p =>
        decodeTw β a b c d p.1 p.2



end NuitHaarTordu
end

/- Part Cycle -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory BoiteWilson ChaineHaar.Haar Real NuitFlux NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option linter.unusedSimpArgs false
open ChaineHaar
def noyauTw (β : ℝ) (a b c : ℕ) (x y : Lien3 a b c → unitary (Quaternion ℝ)) : ℝ :=
  Real.sqrt (espaceTw β a b c x) *
    (∫ h, TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) x h y
      ∂(Measure.pi fun _ : Site3 a b c => haarSU2)) *
    Real.sqrt (espaceTw β a b c y)

private theorem tw_cyc_integrable_of_continuous_comp
    {Ω Y : Type*} [MeasurableSpace Ω]
    [TopologicalSpace Y] [CompactSpace Y] [MeasurableSpace Y] [OpensMeasurableSpace Y]
    (μ : Measure Ω) [IsFiniteMeasure μ] {w : Y → ℝ} {g : Ω → Y}
    (hw : Continuous w) (hg : Measurable g) :
    Integrable (w ∘ g) μ := by
  have hbdd : BddAbove (Set.range (fun y => ‖w y‖)) := by
    first
    | exact (isCompact_range hw.norm).bddAbove
    | simpa only [Set.image_univ] using (isCompact_univ.image hw.norm).bddAbove
  obtain ⟨C, hC⟩ := hbdd
  have hb : ∀ᵐ x ∂μ, ‖(w ∘ g) x‖ ≤ C :=
    Filter.Eventually.of_forall fun x => hC (Set.mem_range_self (g x))
  have hm : AEStronglyMeasurable (w ∘ g) μ :=
    (hw.measurable.comp hg).aestronglyMeasurable
  first
  | exact (integrable_const (μ := μ) C).mono' hm hb
  | exact Integrable.of_bound hm C hb

theorem tw_cyc_continuous_temporal
    {Ω : Type*} [TopologicalSpace Ω] (β : ℝ) (a b c : ℕ)
    {x y : Ω → Lien3 a b c → unitary (Quaternion ℝ)}
    {h : Ω → Site3 a b c → unitary (Quaternion ℝ)}
    (hx : Continuous x) (hh : Continuous h) (hy : Continuous y) :
    Continuous (fun p =>
      TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) (x p) (h p) (y p)) := by
  have hRe : Continuous (fun q : Quaternion ℝ => q.re) := by
    first
    | exact Quaternion.continuous_re
    | exact Quaternion.continuous_re _
    | exact Quaternion.lipschitzWith_re.continuous
  have hW : Continuous (WilsonQuat.wilsonW β) := by
    unfold WilsonQuat.wilsonW
    exact Real.continuous_exp.comp (continuous_const.mul (hRe.comp continuous_subtype_val))
  unfold TransfertFini.temporal
  first
  | refine continuous_finsetProd _ ?_
  | refine continuous_finset_prod _ ?_
  intro e _
  have hxe : Continuous (fun p => x p e) := (continuous_apply e).comp hx
  have hye : Continuous (fun p => y p e) := (continuous_apply e).comp hy
  have hd : Continuous (fun p => h p ((slice3 a b c).dst e)) :=
    (continuous_apply ((slice3 a b c).dst e)).comp hh
  have hs : Continuous (fun p => h p ((slice3 a b c).src e)) :=
    (continuous_apply ((slice3 a b c).src e)).comp hh
  exact hW.comp (((hxe.mul hd).mul hye.inv).mul hs.inv)

private theorem tw_cyc_suivant_eq_finRotate {n : ℕ} (t : Fin n) :
    suivant t = finRotate n t := by
  cases n with
  | zero => exact Fin.elim0 t
  | succ n =>
    rw [finRotate_succ_apply] <;> apply Fin.ext
    all_goals
      first
      | rfl
      | change (t.val + 1) % (n + 1) =
          (t.val + 1 % (n + 1)) % (n + 1)
        first
        | rw [Nat.add_mod_mod]
        | cases n with
          | zero => simp
          | succ n => rw [Nat.mod_eq_of_lt (show 1 < n.succ + 1 by omega)]

theorem ZTordu_cyc (β : ℝ) (a b c d : ℕ) :
    ZTordu β a b c d = Noyau.cyc (mesTranche a b c) (noyauTw β a b c) d := by
  classical
  let μx : Measure (Fin d → Lien3 a b c → unitary (Quaternion ℝ)) :=
    Measure.pi fun _ : Fin d => mesTranche a b c
  let μh : Measure (Site3 a b c → unitary (Quaternion ℝ)) :=
    Measure.pi fun _ : Site3 a b c => haarSU2
  let ν : Measure (Fin d → Site3 a b c → unitary (Quaternion ℝ)) :=
    Measure.pi fun _ : Fin d => μh
  haveI : IsProbabilityMeasure μx := by
    dsimp only [μx, mesTranche]
    infer_instance
  haveI : IsProbabilityMeasure μh := by
    dsimp only [μh]
    infer_instance
  haveI : IsProbabilityMeasure ν := by
    dsimp only [ν]
    infer_instance
  let D := espaceTw β a b c
  let T := TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β)
  let A := fun x y => ∫ h, T x h y ∂μh
  let F : tw_TranchePair a b c d → ℝ :=
    fun p => ∏ t : Fin d, (D (p.1 t) * T (p.1 t) (p.2 t) (p.1 (suivant t)))

  have hD0 (x : Lien3 a b c → unitary (Quaternion ℝ)) : 0 ≤ D x := by
    dsimp only [D, espaceTw, poidsLocal, WilsonQuat.wilsonW]
    exact Finset.prod_nonneg fun _ _ => (Real.exp_pos _).le

  have hFi : Integrable F (μx.prod ν) := by
    let w : Config4 (unitary (Quaternion ℝ)) a b c d → ℝ :=
      poidsLocal (pas4 a b c d) (fun p => β * signe4 a b c d p)
    let g : tw_TranchePair a b c d → Config4 (unitary (Quaternion ℝ)) a b c d :=
      fun p => configDe p.1 p.2
    have hw : Continuous w := continu_local _ _
    have hg : Measurable g := (measurePreserving_configDe a b c d).measurable
    have hFg : F = w ∘ g := by
      funext p
      exact (decodeTw β a b c d p.1 p.2).symm
    rw [hFg]
    exact tw_cyc_integrable_of_continuous_comp (μx.prod ν) hw hg

  have hinner (xs : Fin d → Lien3 a b c → unitary (Quaternion ℝ)) :
      (∫ hs, F (xs, hs) ∂ν) =
        (∏ t : Fin d, D (xs t)) * (∏ t : Fin d, A (xs t) (xs (suivant t))) := by
    let f : Fin d → (Site3 a b c → unitary (Quaternion ℝ)) → ℝ :=
      fun t h => T (xs t) h (xs (suivant t))
    have hfc (t : Fin d) : Continuous (f t) :=
      tw_cyc_continuous_temporal (Ω := Site3 a b c → unitary (Quaternion ℝ)) β a b c
        (x := fun _ => xs t) (h := id) (y := fun _ => xs (suivant t))
        continuous_const continuous_id continuous_const
    have hfi (t : Fin d) : Integrable (f t) μh :=
      tw_cyc_integrable_of_continuous_comp (g := id) μh (hfc t) measurable_id
    have hprod :
        (∫ hs, (∏ t : Fin d, f t (hs t)) ∂ν) =
          ∏ t : Fin d, (∫ h, f t h ∂μh) := by
      dsimp only [ν]
      apply MeasureTheory.integral_fintype_prod_eq_prod <;>
        first
        | exact hfi
        | exact fun t => (hfc t).aestronglyMeasurable
        | exact fun t => (hfc t).measurable.aestronglyMeasurable
        | exact fun t => (hfc t).measurable.aemeasurable
        | exact fun t => (hfc t).measurable
        | infer_instance
    calc
      (∫ hs, F (xs, hs) ∂ν) =
          ∫ hs, (∏ t : Fin d, D (xs t)) * (∏ t : Fin d, f t (hs t)) ∂ν := by
        apply integral_congr_ae
        exact Filter.Eventually.of_forall fun hs => by
          change (∏ t : Fin d, (D (xs t) * f t (hs t))) = _
          rw [Finset.prod_mul_distrib]
      _ = (∏ t : Fin d, D (xs t)) * (∫ hs, (∏ t : Fin d, f t (hs t)) ∂ν) := by
        first
        | exact integral_mul_left _ _
        | exact integral_const_mul _ _
        | apply integral_mul_left
        | apply integral_const_mul
        | simp only [← smul_eq_mul, integral_smul]
      _ = _ := by rw [hprod] <;> rfl

  have hcycle (xs : Fin d → Lien3 a b c → unitary (Quaternion ℝ)) :
      (∏ t : Fin d, D (xs t)) * (∏ t : Fin d, A (xs t) (xs (suivant t))) =
        ∏ t : Fin d, noyauTw β a b c (xs t) (xs (finRotate d t)) := by
    let s : Fin d → ℝ := fun t => Real.sqrt (D (xs t))
    have hs : (∏ t : Fin d, D (xs t)) =
        (∏ t : Fin d, s t) * (∏ t : Fin d, s t) := by
      calc
        _ = ∏ t : Fin d, (s t * s t) := by
          apply Finset.prod_congr rfl
          intro t _
          exact (Real.mul_self_sqrt (hD0 (xs t))).symm
        _ = _ := by rw [Finset.prod_mul_distrib]
    have hrot : (∏ t : Fin d, s (finRotate d t)) = ∏ t : Fin d, s t :=
      Equiv.prod_comp (finRotate d) s
    have hA : (∏ t : Fin d, A (xs t) (xs (suivant t))) =
        ∏ t : Fin d, A (xs t) (xs (finRotate d t)) := by
      simp only [tw_cyc_suivant_eq_finRotate]
    change _ = ∏ t : Fin d, (s t * A (xs t) (xs (finRotate d t)) * s (finRotate d t))
    simp only [hs, hA, Finset.prod_mul_distrib, hrot] <;> ac_rfl

  rw [ZTordu_tranches]
  change (∫ p, F p ∂(μx.prod ν)) = _
  calc
    _ = ∫ xs, (∫ hs, F (xs, hs) ∂ν) ∂μx := by
      first
      | exact integral_prod F hFi
      | exact integral_prod hFi
      | apply integral_prod <;> exact hFi
    _ = ∫ xs, (∏ t : Fin d, noyauTw β a b c (xs t) (xs (finRotate d t))) ∂μx := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun xs => (hinner xs).trans (hcycle xs)
    _ = _ := rfl


end NuitHaarTordu
end

/- Part ProfilTw -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory BoiteWilson ChaineHaar.Haar Real NuitFlux NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option linter.unusedSimpArgs false
open ChaineHaar SeuilOptimal
theorem noyauTw_continu (β : ℝ) (a b c : ℕ) : Continuous (Function.uncurry (noyauTw β a b c)) := by
  let X := Lien3 a b c → unitary (Quaternion ℝ)
  let H := Site3 a b c → unitary (Quaternion ℝ)
  let μ : Measure H := Measure.pi fun _ : Site3 a b c => haarSU2
  let D := espaceTw β a b c
  let T := TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β)
  let f := fun (p : X × X) (h : H) => T p.1 h p.2
  letI : IsProbabilityMeasure μ := by dsimp [μ]; infer_instance
  have hD : Continuous D := continu_local _ _
  have hf : Continuous f.uncurry :=
    tw_cyc_continuous_temporal β a b c (x := fun p : (X × X) × H => p.1.1)
      (h := fun p => p.2) (y := fun p => p.1.2)
      (continuous_fst.comp continuous_fst) continuous_snd (continuous_snd.comp continuous_fst)
  have hA : Continuous (fun p : X × X => ∫ h, f p h ∂μ) := by
    simpa only [Measure.restrict_univ] using
      (continuous_parametric_integral_of_continuous (μ := μ) hf (isCompact_univ (X := H)))
  exact (((Real.continuous_sqrt.comp hD).comp continuous_fst).mul hA).mul
    ((Real.continuous_sqrt.comp hD).comp continuous_snd)

theorem noyauTw_symm (β : ℝ) (a b c : ℕ) (x y : Lien3 a b c → unitary (Quaternion ℝ)) :
    noyauTw β a b c x y = noyauTw β a b c y x := by
  let L := slice3 a b c
  let μ := Measure.pi fun _ : Site3 a b c => haarSU2
  letI : μ.IsInvInvariant :=
    @Measure.pi.isInvInvariant (Site3 a b c) (fun _ => unitary (Quaternion ℝ))
      inferInstance (fun _ => instMeasurableSpaceSU2) (fun _ => haarSU2)
      (fun _ => inferInstance) (fun _ => inferInstance)
      (fun _ => ⟨continuous_inv.measurable⟩) (fun _ => isInvInvariant_haarSU2)
  let W := WilsonQuat.wilsonW β
  have hconj (s p : unitary (Quaternion ℝ)) : W (s * p * s⁻¹) = W p :=
    WilsonQuat.wilsonW_central β ⊤ ⟨s, trivial⟩ ⟨p, trivial⟩
  have hT : (∫ h, TransfertFini.temporal L W x h y ∂μ) =
      ∫ h, TransfertFini.temporal L W y h x ∂μ :=
    RelaisHaar.temporelSymetrique μ L.src L.dst W hconj (wilsonW_inv_SU2 β) x y
  unfold noyauTw
  rw [hT]
  ring

theorem noyauTw_pos (β : ℝ) (a b c : ℕ) (x y : Lien3 a b c → unitary (Quaternion ℝ)) :
    0 < noyauTw β a b c x y := by
  let H := Site3 a b c → unitary (Quaternion ℝ)
  let μ : Measure H := Measure.pi fun _ : Site3 a b c => haarSU2
  let T := fun h : H => TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) x h y
  letI : IsProbabilityMeasure μ := by dsimp [μ]; infer_instance
  have hD (z : Lien3 a b c → unitary (Quaternion ℝ)) :
      0 < espaceTw β a b c z :=
    Finset.prod_pos fun _ _ => Real.exp_pos _
  have hT (h : H) : 0 < T h := Finset.prod_pos fun _ _ => Real.exp_pos _
  have hc : Continuous T := tw_cyc_continuous_temporal β a b c (x := fun _ : H => x)
    (h := id) (y := fun _ => y) continuous_const continuous_id continuous_const
  have hs : Function.support T = Set.univ :=
    Set.eq_univ_of_forall fun h => (hT h).ne'
  have hA : 0 < ∫ h, T h ∂μ := by
    apply (integral_pos_iff_support_of_nonneg (fun h => (hT h).le)
      (hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace T))).2
    simp [hs]
  exact mul_pos (mul_pos (Real.sqrt_pos.2 (hD x)) hA) (Real.sqrt_pos.2 (hD y))

theorem noyauTw_borne (β : ℝ) (a b c : ℕ) : Noyau.Borne (noyauTw β a b c) := by
  have hc := noyauTw_continu β a b c
  obtain ⟨p, _, hp⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty hc.continuousOn
  refine ⟨hc.measurable, (noyauTw β a b c) p.1 p.2, fun x y => ?_⟩
  rw [abs_of_pos (noyauTw_pos β a b c x y)]
  exact isMaxOn_iff.mp hp (x, y) (Set.mem_univ _)


private theorem tw_forme_iter_nonneg {X : Type*} [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Noyau.Borne k)
    {f : X → ℝ} (hf : Integrable f μ)
    (hp : 0 ≤ ∫ p : X × X, f p.1 * f p.2 * k p.1 p.2 ∂(μ.prod μ)) :
    0 ≤ ∫ x, f x * (∫ y, k x y * f y ∂μ) ∂μ := by
  obtain ⟨C,hC⟩ := hk.borne
  have hi : Integrable (fun p : X × X => f p.1 * f p.2) (μ.prod μ) := hf.mul_prod hf
  have hprod : Integrable (fun p : X × X => f p.1 * f p.2 * k p.1 p.2) (μ.prod μ) := by
    refine (hi.norm.mul_const C).mono' (hi.aestronglyMeasurable.mul
      hk.mes.aestronglyMeasurable) (Filter.Eventually.of_forall fun p => ?_)
    change ‖f p.1 * f p.2 * k p.1 p.2‖ ≤ ‖f p.1 * f p.2‖ * C
    rw [norm_mul, Real.norm_eq_abs (k p.1 p.2)]
    exact mul_le_mul_of_nonneg_left (hC p.1 p.2) (norm_nonneg _)
  refine hp.trans_eq ?_
  rw [integral_prod _ hprod]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  change (∫ y, f x * f y * k x y ∂μ) = f x * (∫ y, k x y * f y ∂μ)
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  change f x * f y * k x y = f x * (k x y * f y)
  ring

/-- La jauge de la tranche d'arrivée donne la plaquette temporelle orientée de Commun. -/
private theorem tw_action_temporelle (β : ℝ) (a b c : ℕ)
    (x y : Lien3 a b c → unitary (Quaternion ℝ)) (g : Site3 a b c → unitary (Quaternion ℝ)) :
    (∏ l, WilsonQuat.wilsonW β (x l *
      (HaarPos.gaugeAct (slice3 a b c).src (slice3 a b c).dst g y l)⁻¹)) =
    TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) x g y := by
  unfold TransfertFini.temporal
  refine Finset.prod_congr rfl (fun l _ => ?_)
  simp only [HaarPos.gaugeAct, _root_.mul_inv_rev, inv_inv, mul_assoc]

/-- Positivité du noyau concret de Wilson, pour toute fonction réelle intégrable. -/
theorem psd_noyauTw_integrable (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ)
    (f : (Lien3 a b c → unitary (Quaternion ℝ)) → ℝ)
    (hf : Integrable f (mesTranche a b c)) :
    0 ≤ ∫ x, f x * (∫ y, noyauTw β a b c x y * f y ∂mesTranche a b c) ∂mesTranche a b c := by
  let D := espaceTw β a b c
  let w := fun x => Real.sqrt (D x)
  have hc : Continuous D := continu_local _ _
  have hw : Continuous w := Real.continuous_sqrt.comp hc
  obtain ⟨W, hW⟩ := (isCompact_range hw.norm).bddAbove
  have hwB : ∀ x, |w x| ≤ W := fun x => by
    rw [← Real.norm_eq_abs]
    exact hW (Set.mem_range_self x)
  apply tw_forme_iter_nonneg (mesTranche a b c) (noyauTw_borne β a b c) hf
  simpa only [tw_action_temporelle, noyauTw, mesTranche, haarSU2, w, D] using
    HaarPos.wilson_transfer_haar_nonneg (slice3 a b c).src (slice3 a b c).dst
      w hw.measurable W hwB β hβ f hf

/-- Version bornée, sans hypothèse sur la parité des périodes. -/
theorem psd_noyauTw (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ)
    (f : (BoiteWilson.Lien3 a b c → unitary (Quaternion ℝ)) → ℝ)
    (hf : Measurable f) (hb : ∃ B : ℝ, ∀ x, |f x| ≤ B) :
    0 ≤ ∫ x, f x * (∫ y, noyauTw β a b c x y * f y ∂mesTranche a b c) ∂mesTranche a b c := by
  obtain ⟨B,hB⟩ := hb
  apply psd_noyauTw_integrable β hβ a b c f
  refine (integrable_const B).mono' hf.aestronglyMeasurable (Filter.Eventually.of_forall fun x => ?_)
  simpa only [Real.norm_eq_abs] using hB x

def FTordu (β : ℝ) (a b c d : ℕ) := log (ZTordu β a b c d)

theorem profil_tw (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ) :
    ∃ R, AxeEntier.Profil (FTordu β a b c) R := by
  let μ := mesTranche a b c
  let k := noyauTw β a b c
  letI : IsProbabilityMeasure μ := by dsimp [μ, mesTranche]; infer_instance
  have hk : Noyau.Borne k := noyauTw_borne β a b c
  have hsym := noyauTw_symm β a b c
  obtain ⟨φ, e, he⟩ := Noyau.existe_estPropre μ (k := k)
    (noyauTw_continu β a b c) hsym (noyauTw_pos β a b c)
  obtain ⟨hl, hp⟩ := Noyau.psd_residu μ hk hsym he (psd_noyauTw β hβ a b c)
  let r := MassGap.KernelPower.rem k e φ
  have hr : Noyau.Borne r := (Noyau.rem_borne_symm μ hk hsym he).1
  have hsymr : ∀ x y, r x y = r y x := (Noyau.rem_borne_symm μ hk hsym he).2
  let R (i : ℕ) := Noyau.cyc μ r i / e^i
  have hn (i : ℕ) (hi : 2 ≤ i) : 0 ≤ R i :=
    div_nonneg (Noyau.cyc_nonneg_psd μ hr hsymr hp i hi) (pow_nonneg hl.le _)
  have hz (i : ℕ) (hi : 2 ≤ i) : ZTordu β a b c i = e^i * (1+R i) := by
    have hh := Noyau.cyc_retrait μ hk hsym he (i-1)
    rw [Nat.sub_add_cancel (by omega : 1 ≤ i)] at hh
    rw [ZTordu_cyc, hh, mul_add, mul_one]
    exact congrArg (fun x => e^i + x) (mul_div_cancel₀ _ (pow_pos hl i).ne').symm
  have hpair (i : ℕ) (hi : 1 ≤ i) :
      R (2*i) = Noyau.momentResiduel μ r e i := by
    unfold R Noyau.momentResiduel
    rw [Noyau.cyc_pair μ hr hsymr i hi]
  refine ⟨R, AxeEntier.intercaler hn ?_ ?_ ?_ ⟨Real.log e, ?_⟩⟩
  · intro i j m hi hj hm heq
    unfold R
    rw [div_pow, div_mul_div_comm, ← pow_add, heq, Nat.mul_comm 2 m, pow_mul]
    exact div_le_div_of_nonneg_right
      (Noyau.cyc_milieu μ hr hsymr hp i j m hi hj hm heq) (by positivity)
  · intro i hi
    have hf := Noyau.faitsPairs_of_estPropre_un μ hk hsym he
    have hcyc (j : ℕ) (hj : 1 ≤ j) :
        ZTordu β a b c (2*j) = Noyau.hs μ (Noyau.iter μ k (j-1)) :=
      (ZTordu_cyc β a b c (2*j)).trans (Noyau.cyc_pair μ hk hsym j hj)
    have h := (hf.2 i hi).2.1
    rw [← hcyc (i+1) (by omega), ← hcyc i hi, abs_of_pos hl,
        hz (2*(i+1)) (by omega), hz (2*i) (by omega),
        show 2*(i+1) = 2+2*i by omega, pow_add, ← mul_assoc] at h
    have hu := le_of_mul_le_mul_left h (show (0:ℝ) < e^2 * e^(2*i) by positivity)
    rw [show 2*(i+1) = 2+2*i by omega]
    linarith
  · intro i hi
    rw [hpair (2*i) (by omega), hpair i hi]
    exact Noyau.momentResiduel_double_le μ hr e hl i hi
  · intro i hi
    have h0 := hn i hi
    unfold FTordu
    rw [hz i hi, Real.log_mul (by positivity) (by positivity), Real.log_pow]


end NuitHaarTordu
end

/- Part ColHaar -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory BoiteWilson ChaineHaar.Haar Real NuitFlux NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option linter.unusedSimpArgs false

lemma pente {f g R S : ℕ → ℝ} (p : AxeEntier.Profil f R) (q : AxeEntier.Profil g S)
    {A B : ℝ} (ha : ∀ i, 2 ≤ i → f i = (i:ℝ)*A + log (1+R i))
    (hb : ∀ i, 2 ≤ i → g i = (i:ℝ)*B + log (1+S i))
    (h : ∀ i, 2 ≤ i → g i ≤ f i) : B ≤ A := by
  by_contra! hBA
  obtain ⟨j,hj⟩ := exists_nat_gt (max (2:ℝ) (log (1+R 2)/(B-A)))
  have hj2 : 2 ≤ j := by exact_mod_cast (le_trans (le_max_left (2:ℝ) _) hj.le)
  have hhi := (div_lt_iff₀ (by linarith : 0 < B-A)).mp (lt_of_le_of_lt (le_max_right _ _) hj)
  have hlow := log_nonneg (show 1 ≤ 1+S j by linarith [q.nn j hj2])
  have hu := p.nn j hj2
  have hu' := log_le_log (show (0:ℝ) < 1+R j by positivity)
    (show 1+R j ≤ 1+R 2 by linarith [p.mono 2 j le_rfl hj2])
  linarith [hb j hj2, ha j hj2, h j hj2]

theorem unicite {f R S : ℕ → ℝ} (p : AxeEntier.Profil f R) (q : AxeEntier.Profil f S)
    {n : ℕ} (hn : 2 ≤ n) : R n = S n := by
  obtain ⟨A,ha⟩ := p.forme
  obtain ⟨B,hb⟩ := q.forme
  have e := le_antisymm (pente q p hb ha (by intros;exact le_rfl)) (pente p q ha hb (by intros;exact le_rfl))
  subst B
  have r := p.nn n hn
  have s := q.nn n hn
  have he : log (1+R n) = log (1+S n) := by linarith [ha n hn,hb n hn]
  have z := congrArg exp he
  rw [exp_log (by positivity), exp_log (by positivity)] at z
  linarith

lemma ratio (β : ℝ) (l m b c : ℕ) :
    1 - 2 * tHaar β l m b c / exp (FHaar β l m b c) =
    exp (FTordu β l m b c - FHaar β l m b c) := by
  have hp := ZHaar_pos β l m b c
  rw [exp_sub]
  unfold tHaar FTordu FHaar
  rw [exp_log hp,exp_log (ZTordu_pos ..)]
  field_simp
  <;> ring

theorem colonne_haar {β : ℝ} (hβ : 0 ≤ β) (l m b : ℕ) {R : ℕ → ℝ}
    (p : AxeEntier.Profil (FHaar β l m b) R)
    (hnn : ∀ c, 2 ≤ c → 0 ≤ tHaar β l m b c) :
    ∃ ε, 0 ≤ ε ∧
      (∀ c : ℕ, 2 ≤ c → exp (-(c*ε)) ≤ (1 - 2 * tHaar β l m b c / exp (FHaar β l m b c)) * (1 + R c)) ∧
      (∀ c n : ℕ, 2 ≤ n → n < c → 1 - 2 * tHaar β l m b c / exp (FHaar β l m b c) ≤ exp (-(((c:ℝ)-n)*ε)) * (1 + R n)) := by
  obtain ⟨S,q⟩ := profil_tw β hβ l m b
  obtain ⟨A,ha⟩ := p.forme
  obtain ⟨B,hb⟩ := q.forme
  have hle (i : ℕ) (hi : 2 ≤ i) : FTordu β l m b i ≤ FHaar β l m b i := by
    apply log_le_log (ZTordu_pos ..)
    have h := hnn i hi
    unfold tHaar at h
    linarith
  refine ⟨A-B,sub_nonneg.mpr (pente p q ha hb hle),?_,?_⟩
  · intro c hc
    have r := p.nn c hc
    rw [ratio, ← exp_log (show 0 < 1+R c by positivity), ← exp_add,exp_le_exp]
    linarith [ha c hc,hb c hc,log_nonneg (show 1 ≤ 1+S c by linarith [q.nn c hc])]
  · intro c n hn hc
    have r := p.nn n hn
    have h2 : 2 ≤ c := by omega
    have v := q.nn c h2
    have u := log_le_log (show (0:ℝ) < 1+S c by positivity)
      (show 1+S c ≤ 1+S n by linarith [q.mono n c hn hc.le])
    rw [ratio, ← exp_log (show 0 < 1+R n by positivity), ← exp_add,exp_le_exp]
    linarith [ha c h2,hb c h2,hb n hn,ha n hn,hle n hn,
      log_nonneg (show 1 ≤ 1+R c by linarith [p.nn c h2])]


end NuitHaarTordu
end

/- Part Secteurs -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory BoiteWilson ChaineHaar.Haar Real NuitFlux NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option linter.unusedSimpArgs false
open ChaineHaar.Noyau

/-- Une seule propriété de chaque secteur est requise, une représentation en
traces de puissances d'un noyau positif. La date 1 est traitée séparément. -/
def EstTrace (u : ℕ → ℝ) : Prop :=
  ∃ (X : Type) (_ : MeasurableSpace X) (μ : Measure X) (_ : IsProbabilityMeasure μ)
    (r : X → X → ℝ), Borne r ∧ (∀ x y, r x y = r y x) ∧
    (∀ f : X → ℝ, Measurable f → (∃ B : ℝ, ∀ x, |f x| ≤ B) →
      0 ≤ ∫ x, f x * (∫ y, r x y * f y ∂μ) ∂μ) ∧
    ∀ i, 2 ≤ i → u i = cyc μ r i

theorem EstTrace.regles {u : ℕ → ℝ} (h : EstTrace u) :
    (∀ n, 2 ≤ n → 0 ≤ u n) ∧ (∀ n, 2 ≤ n → u (2*n) ≤ (u n)^2) := by
  obtain ⟨X,ms,μ,pm,r,hr,hs,hp,e⟩ := h
  have hn (i) (hi : 2 ≤ i) : 0 ≤ u i := by
    rw [e i hi]
    exact cyc_nonneg_psd μ hr hs hp i hi
  have hm (i j k : ℕ) (hi : 2 ≤ i) (hj : 2 ≤ j) (hk : 2 ≤ k) (hij : i+j=2*k) :
      u k ^ 2 ≤ u i * u j := by
    rw [e i hi,e j hj,e k hk]
    exact cyc_milieu μ hr hs hp i j k hi hj hk hij
  have hcarre (i : ℕ) (hi : 1 ≤ i) : u (2*(2*i)) ≤ (u (2*i))^2 := by
    rw [e _ (by omega),e _ (by omega),cyc_pair μ hr hs (2*i) (by omega),cyc_pair μ hr hs i hi]
    simpa only [momentResiduel,one_pow,div_one] using momentResiduel_double_le μ hr 1 (by norm_num) i hi
  refine ⟨hn, ?_⟩
  intro i hi
  have h1 := hm i (3*i) (2*i) hi (by omega) (by omega) (by omega)
  have h2 := hm (2*i) (2*(2*i)) (3*i) (by omega) (by omega) (by omega) (by omega)
  have h2i := hn (2*i) (by omega)
  have h3 := h2.trans (mul_le_mul_of_nonneg_left (hcarre i (by omega)) h2i)
  by_contra! hbad
  have h4 : 0 < u (2*i) := (sq_nonneg _).trans_lt hbad
  have hu := (pow_le_pow_left₀ (sq_nonneg _) h1 2)
  rw [mul_pow] at hu
  have hc := hu.trans (mul_le_mul_of_nonneg_left h3 (sq_nonneg _))
  exact ((mul_lt_mul_of_pos_right hbad (show 0 < u (2*i) * u (2*i)^2 by positivity)).not_ge
      (by convert hc using 1; ring))

/-- Toute suite au moins 1/2 qui vérifie la duplication est au moins 1.
Le défaut initial serait amplifié à chaque doublement. -/
lemma dyadique {x : ℕ → ℝ} (hb : ∀ i, 2 ≤ i → 1/2 ≤ x i)
    (hd : ∀ i, 2 ≤ i → x (2*i) ≤ (x i)^2) (n : ℕ) (hn : 2 ≤ n) : 1 ≤ x n := by
  by_contra! h
  let δ := (1-x n)/2
  have hδ : 0 < δ := by unfold δ; linarith
  have ha (j : ℕ) : ∃ i : ℕ, 2 ≤ i ∧ x i ≤ x n - j*δ := by
    induction j with
    | zero => exact ⟨n,hn,by simp⟩
    | succ j ih =>
      obtain ⟨i,hi,hu⟩ := ih
      have u : x i ≤ x n := by linarith [mul_nonneg (Nat.cast_nonneg (α:=ℝ) j) hδ.le]
      have hh := mul_le_mul (hb i hi) (sub_le_sub_left u 1) (by linarith) (by linarith [hb i hi])
      refine ⟨2*i, by omega, ?_⟩
      rw [Nat.cast_succ,add_mul,one_mul]
      have hδ' : 2*δ = 1-x n := by unfold δ; ring
      nlinarith [hd i hi]
  obtain ⟨j,hj⟩ := exists_nat_gt (x n / δ)
  obtain ⟨i,hi,hu⟩ := ha j
  linarith [hb i hi,(div_lt_iff₀ hδ).mp hj]


end NuitHaarTordu
end

/- Part Jonction -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory BoiteWilson ChaineHaar.Haar Real NuitFlux NuitAxeEntier NuitAxePair NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1400000
set_option linter.unusedSimpArgs false

def partPaire (β : ℝ) (m b c i : ℕ) := ZHaar β i m b c - tHaar β i m b c

/-- Three positivity properties of the flux sectors. They are proved for every β ≥ 0 in `AubeFlux.lecture_electrique`. -/
structure LectureElectrique (β : ℝ) : Prop where
  petite : ∀ l m b c, l < 2 → 0 ≤ tHaar β l m b c
  impair : ∀ m b c, EstTrace (fun i => tHaar β i m b c)
  pair : ∀ m b c, EstTrace (partPaire β m b c)

theorem tHaar_vide (β : ℝ) (m b c : ℕ) : tHaar β 0 m b c = 0 := by
  simp [tHaar,ZTordu,ZHaar,poidsLocal,poids4,Face4,Site4]

theorem decompose (β : ℝ)
    (hi : ∀ m b c, EstTrace (fun i => tHaar β i m b c))
    (he : ∀ m b c, EstTrace (partPaire β m b c))
    (h11 : ∀ b c, 0 ≤ tHaar β 1 1 b c) : LectureElectrique β := by
  refine ⟨?_,hi,he⟩
  intro l m b c hl
  rcases (show l = 0 ∨ l = 1 by omega) with rfl|rfl
  · rw [tHaar_vide]
  rcases (show m = 0 ∨ m = 1 ∨ 2 ≤ m by omega) with rfl|rfl|hm
  · rw [tHaar_12, tHaar_vide]
  · exact h11 b c
  rw [tHaar_12]
  exact (hi 1 b c).regles.1 m hm

theorem ZTordu_le {β : ℝ} (h : LectureElectrique β) (l m b c : ℕ) :
    ZTordu β l m b c ≤ ZHaar β l m b c := by
  have hn : 0 ≤ tHaar β l m b c := by
    by_cases hl : l < 2
    · exact h.petite l m b c hl
    · exact (h.impair m b c).regles.1 l (by omega)
  unfold tHaar at hn
  linarith

lemma permuter (β : ℝ) (i m b c : ℕ) : FHaar β i m b c = FHaar β m b c i := by
  rw [FHaar_s12 β i m b c, FHaar_s23 β m i b c,FHaar_s34 β m b i c]

theorem vide_pair {β : ℝ} (m b c : ℕ) (he : EstTrace (partPaire β m b c))
    {R : ℕ → ℝ} (p : AxeEntier.Profil (FHaar β m b c) R)
    (l : ℕ) (hl : 2 ≤ l) :
    tHaar β l m b c * (1 + R l) ≤ exp (FHaar β l m b c) * R l := by
  obtain ⟨A,ha⟩ := p.forme
  let v (i : ℕ) := exp (i*A)
  have vp (i : ℕ) : 0 < v i := exp_pos _
  have hz (i : ℕ) (hi : 2 ≤ i) : ZHaar β i m b c = v i * (1+R i) := by
    calc
      _ = exp (FHaar β i m b c) := (exp_log (ZHaar_pos ..)).symm
      _ = _ := by
        rw [permuter, ha i hi,exp_add,exp_log (by linarith [p.nn i hi])]
  let x (i : ℕ) := partPaire β m b c i / v i
  have xb (i : ℕ) (hi : 2 ≤ i) : 1/2 ≤ x i := by
    apply (le_div_iff₀ (vp i)).mpr
    unfold partPaire tHaar
    linarith [hz i hi,ZTordu_pos β i m b c,mul_nonneg (vp i).le (p.nn i hi)]
  have xd (i : ℕ) (hi : 2 ≤ i) : x (2*i) ≤ (x i)^2 := by
    have hu : v (2*i) = (v i)^2 := by
      unfold v
      push_cast
      rw [mul_assoc,two_mul,exp_add,pow_two]
    unfold x
    rw [hu,div_pow]
    exact div_le_div_of_nonneg_right (he.regles.2 i hi) (sq_nonneg _)
  have ee := (le_div_iff₀ (vp l)).mp (dyadique xb xd l hl)
  unfold partPaire at ee
  have hn : 0 ≤ 1 + R l := by linarith [p.nn l hl]
  rw [FHaar,exp_log (ZHaar_pos ..)]
  have hh : tHaar β l m b c ≤ v l * R l := by linarith [hz l hl]
  calc
    _ ≤ v l * R l * (1+R l) := mul_le_mul_of_nonneg_right hh hn
    _ = _ := by rw [hz l hl]; ring

theorem torsion_si_electrique (β : ℝ) (hβ : 0 ≤ β) (h : LectureElectrique β) :
    ∃ R, Boite (FHaar β) R ∧ Torsion (FHaar β) R (tHaar β) := by
  obtain ⟨R,hR⟩ := boite_entiere β hβ
  have nn (l m b c : ℕ) : 0 ≤ tHaar β l m b c := by
    unfold tHaar
    linarith [ZTordu_le h l m b c]
  refine ⟨R,RaccordHaar.transfert_table hR,nn,?_,?_,tHaar_34 β,?_,?_⟩
  · intro l m b c hl
    exact (h.impair m b c).regles.2 l hl
  · intro l m b c hm
    rw [tHaar_12 β l (2*m),tHaar_12 β l m]
    exact (h.impair l b c).regles.2 m hm
  · intro l m b c hl
    exact vide_pair m b c (h.pair m b c) (hR.courbe m b c) l hl
  · intro l m b _ _ _
    exact colonne_haar hβ l m b (hR.courbe l m b) (fun c _ => nn l m b c)

theorem flux_si_electrique (β : ℝ) (hβ : 0 ≤ β) (h : LectureElectrique β)
    {s : ℕ} (hs : 1 ≤ s) (hx : CibleMultiple (FHaar β) s) (j : ℕ) :
    2 * tHaar β (1400*s*2^j) (1400*s*2^j) (11200*s*4^j) (11200*s*4^j)
      ≤ (1/25) * exp (-(3*4^j)) * ZHaar β (1400*s*2^j) (1400*s*2^j) (11200*s*4^j) (11200*s*4^j) := by
  obtain ⟨R,hB,hT⟩ := torsion_si_electrique β hβ h
  simpa only [FHaar,exp_log (ZHaar_pos ..)] using flux_aire hB hT hs hx j

end NuitHaarTordu
end

/- Part Arc -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory ChaineHaar.Noyau
set_option autoImplicit false
set_option maxHeartbeats 1400000
variable {X : Type*} [MeasurableSpace X]

/- ATTRIBUTION: the lemmas with the prefix `arc_` are copies of private lemmas of the part "bounded kernels, iterates and cyclic integrals" above. Among
them, `arc_abs_prod_borne_aux`, `arc_pi_split_fubini_aux` and `arc_chemin` with its lemmas follow `abs_prod_le`, `integral_cons` and `chain`,
`chain_succ`, `chain_eq_iter` of `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0), modified. -/
theorem arc_paire_mes {Y : Type*} [MeasurableSpace Y]
    {k : X → X → ℝ} (hk : Borne k) {f g : Y → X}
    (hf : Measurable f) (hg : Measurable g) :
    Measurable (fun w => k (f w) (g w)) := by
  exact hk.mes.comp (hf.prodMk hg)

private theorem arc_borne_positive {k : X → X → ℝ} (hk : Borne k) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x y, |k x y| ≤ C := by
  obtain ⟨C, hC⟩ := hk.borne
  exact ⟨max C 0, le_max_right _ _, fun x y => (hC x y).trans (le_max_left _ _)⟩

theorem arc_integrable_borne_aux {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) [IsFiniteMeasure ν] {f : Y → ℝ}
    (hf : Measurable f) (C : ℝ) (hC : ∀ y, |f y| ≤ C) :
    Integrable f ν := by
  refine (integrable_const C).mono' hf.aestronglyMeasurable ?_
  exact Filter.Eventually.of_forall fun y => by
    simpa only [Real.norm_eq_abs] using hC y

private theorem arc_integral_const_prob_aux {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) [IsProbabilityMeasure ν] (c : ℝ) :
    (∫ _ : Y, c ∂ν) = c := by
  simp [integral_const, Measure.real, measure_univ]

theorem arc_conv_borne_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {a c : X → X → ℝ} (ha : Borne a) (hc : Borne c) :
    Borne (conv μ a c) := by
  constructor
  · have hm : Measurable
        (fun p : (X × X) × X => a p.1.1 p.2 * c p.2 p.1.2) :=
      (arc_paire_mes ha (measurable_fst.comp measurable_fst) measurable_snd).mul
        (arc_paire_mes hc measurable_snd (measurable_snd.comp measurable_fst))
    have hsm : StronglyMeasurable
        (fun p : X × X => ∫ y, a p.1 y * c y p.2 ∂μ) := by
      exact hm.stronglyMeasurable.integral_prod_right'
    exact hsm.measurable
  · obtain ⟨A, hA₀, hA⟩ := arc_borne_positive ha
    obtain ⟨C, _, hC⟩ := arc_borne_positive hc
    refine ⟨A * C, fun x z => ?_⟩
    have hle : ∀ y, ‖a x y * c y z‖ ≤ A * C := by
      intro y
      rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_mul (hA x y) (hC y z) (abs_nonneg _) hA₀
    rw [conv, ← Real.norm_eq_abs]
    calc
      _ ≤ ∫ _ : X, A * C ∂μ :=
        norm_integral_le_of_norm_le (integrable_const _)
          (Filter.Eventually.of_forall hle)
      _ = A * C := arc_integral_const_prob_aux μ (A * C)

theorem iterB (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (i : ℕ) :
    Borne (iter μ k i) := by
  induction i with
  | zero => exact hk
  | succ i ih => exact arc_conv_borne_aux μ hk ih

private theorem arc_mes_prod_aux {Y ι : Type*} [MeasurableSpace Y] [Fintype ι]
    {f : ι → Y → ℝ} (hf : ∀ i, Measurable (f i)) :
    Measurable (fun y => ∏ i, f i y) := by
  classical
  have h (s : Finset ι) : Measurable (fun y => ∏ i ∈ s, f i y) := by
    induction s using Finset.induction_on with
    | empty => simpa only [Finset.prod_empty] using
        (measurable_const : Measurable (fun _ : Y => (1 : ℝ)))
    | @insert i s hi ih =>
      have he : (fun y : Y => ∏ j ∈ insert i s, f j y) =
          f i * (fun y : Y => ∏ j ∈ s, f j y) := by
        funext y
        change (∏ j ∈ insert i s, f j y) = f i y * (∏ j ∈ s, f j y)
        exact Finset.prod_insert hi
      rw [he]
      exact (hf i).mul ih
  exact h Finset.univ

private theorem arc_abs_prod_borne_aux {ι : Type*} [Fintype ι]
    (f : ι → ℝ) (C : ℝ) (hC : ∀ i, |f i| ≤ C) :
    |∏ i, f i| ≤ C ^ Fintype.card ι := by
  classical
  have h (s : Finset ι) : |∏ i ∈ s, f i| ≤ ∏ _i ∈ s, C := by
    induction s using Finset.induction_on with
    | empty => simp
    | @insert i s hi ih =>
      simp only [Finset.prod_insert hi, abs_mul]
      exact mul_le_mul (hC i) ih (abs_nonneg _) ((abs_nonneg _).trans (hC i))
  simpa only [Finset.prod_const, Finset.card_univ] using h Finset.univ

private def arc_ajout_g {m : ℕ} (x : X) (V : Fin m → X) : Fin (m + 1) → X :=
  @Fin.cons m (fun _ : Fin (m + 1) => X) x V

private def arc_ajout_d {m : ℕ} (V : Fin m → X) (z : X) : Fin (m + 1) → X :=
  @Fin.snoc m (fun _ : Fin (m + 1) => X) V z

omit [MeasurableSpace X] in
private theorem arc_ajout_g_zero_aux {m : ℕ} (x : X) (V : Fin m → X) :
    arc_ajout_g x V 0 = x := by
  simp only [arc_ajout_g, Fin.cons_zero]

omit [MeasurableSpace X] in
private theorem arc_ajout_g_succ_aux {m : ℕ} (x : X) (V : Fin m → X) (i : Fin m) :
    arc_ajout_g x V i.succ = V i := by
  simp only [arc_ajout_g, Fin.cons_succ]

omit [MeasurableSpace X] in
private theorem arc_ajout_d_last_aux {m : ℕ} (V : Fin m → X) (z : X) :
    arc_ajout_d V z (Fin.last m) = z := by
  simp only [arc_ajout_d, Fin.snoc_last]

omit [MeasurableSpace X] in
private theorem arc_ajout_d_cast_aux {m : ℕ} (V : Fin m → X) (z : X) (i : Fin m) :
    arc_ajout_d V z i.castSucc = V i := by
  simp only [arc_ajout_d, Fin.snoc_castSucc]

private theorem arc_pi_split_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {m : ℕ} (F : (Fin (m + 1) → X) → ℝ) :
    (∫ W, F W ∂(Measure.pi fun _ => μ)) =
      ∫ p : X × (Fin m → X), F (arc_ajout_g p.1 p.2)
        ∂(μ.prod (Measure.pi fun _ => μ)) := by
  let G : X × (Fin m → X) → ℝ := fun p => F (arc_ajout_g p.1 p.2)
  have hp := measurePreserving_piFinSuccAbove
    (fun _ : Fin (m + 1) => μ) (0 : Fin (m + 1))
  change (∫ W, F W ∂(Measure.pi fun _ => μ)) =
    ∫ p, G p ∂(μ.prod (Measure.pi fun _ => μ))
  rw [← hp.integral_comp' G]
  apply integral_congr_ae
  refine Filter.Eventually.of_forall fun W => ?_
  change F W = F (arc_ajout_g (W 0) (fun i => W ((0 : Fin (m + 1)).succAbove i)))
  apply congrArg F
  funext i
  refine Fin.cases ?_ (fun t => ?_) i
  · simp only [arc_ajout_g_zero_aux]
  · simp [arc_ajout_g_succ_aux]

private theorem arc_pi_split_fubini_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {m : ℕ} {F : (Fin (m + 1) → X) → ℝ} (hF : Measurable F)
    (C : ℝ) (hC : ∀ W, |F W| ≤ C) :
    (∫ W, F W ∂(Measure.pi fun _ => μ)) =
      ∫ x, ∫ V : Fin m → X, F (arc_ajout_g x V) ∂(Measure.pi fun _ => μ) ∂μ := by
  have hm : Measurable (fun p : X × (Fin m → X) => arc_ajout_g p.1 p.2) := by
    apply measurable_pi_lambda
    intro i
    refine Fin.cases ?_ (fun t => ?_) i
    · simpa only [arc_ajout_g_zero_aux] using
        (measurable_fst : Measurable (fun p : X × (Fin m → X) => p.1))
    · simp only [arc_ajout_g_succ_aux]
      exact (measurable_pi_apply t).comp measurable_snd
  have hi : Integrable (fun p : X × (Fin m → X) => F (arc_ajout_g p.1 p.2))
      (μ.prod (Measure.pi fun _ => μ)) :=
    arc_integrable_borne_aux _ (hF.comp hm) C (fun p => hC (arc_ajout_g p.1 p.2))
  rw [arc_pi_split_aux μ F]
  exact integral_prod _ hi

private def arc_chemin (k : X → X → ℝ) (x z : X) {m : ℕ} (V : Fin m → X) : ℝ :=
  ∏ t : Fin (m + 1), k (arc_ajout_g x V t) (arc_ajout_d V z t)

private theorem arc_chemin_mes_aux {k : X → X → ℝ} (hk : Borne k)
    (x z : X) (m : ℕ) : Measurable (arc_chemin k x z : (Fin m → X) → ℝ) := by
  have h₁ (i : Fin (m + 1)) : Measurable (fun V : Fin m → X => arc_ajout_g x V i) := by
    refine Fin.cases ?_ (fun t => ?_) i
    · simpa only [arc_ajout_g_zero_aux] using
        (measurable_const : Measurable (fun _ : Fin m → X => x))
    · simpa only [arc_ajout_g_succ_aux] using
        (measurable_pi_apply t : Measurable (fun V : Fin m → X => V t))
  have h₂ (i : Fin (m + 1)) : Measurable (fun V : Fin m → X => arc_ajout_d V z i) := by
    refine Fin.lastCases ?_ (fun t => ?_) i
    · simpa only [arc_ajout_d_last_aux] using
        (measurable_const : Measurable (fun _ : Fin m → X => z))
    · simpa only [arc_ajout_d_cast_aux] using
        (measurable_pi_apply t : Measurable (fun V : Fin m → X => V t))
  unfold arc_chemin
  exact arc_mes_prod_aux (fun i => arc_paire_mes hk (h₁ i) (h₂ i))

omit [MeasurableSpace X] in
private theorem arc_chemin_cons_aux (k : X → X → ℝ) (x y z : X)
    {m : ℕ} (V : Fin m → X) :
    arc_chemin k x z (arc_ajout_g y V) = k x y * arc_chemin k y z V := by
  have hzero : arc_ajout_d (arc_ajout_g y V) z (0 : Fin (m + 2)) = y := by
    have h : (0 : Fin (m + 1)).castSucc = (0 : Fin (m + 2)) := by
      apply Fin.ext
      simp
    rw [← h, arc_ajout_d_cast_aux, arc_ajout_g_zero_aux]
  have htail (i : Fin (m + 1)) :
      arc_ajout_d (arc_ajout_g y V) z i.succ = arc_ajout_d V z i := by
    refine Fin.lastCases ?_ (fun t => ?_) i
    · have h : (Fin.last m).succ = Fin.last (m + 1) := by
        apply Fin.ext
        rfl
      simp only [h, arc_ajout_d_last_aux]
    · have h : t.castSucc.succ = t.succ.castSucc := by
        apply Fin.ext
        rfl
      simp only [h, arc_ajout_d_cast_aux, arc_ajout_g_succ_aux]
  change
    (∏ t : Fin (m + 2), k (arc_ajout_g x (arc_ajout_g y V) t) (arc_ajout_d (arc_ajout_g y V) z t)) =
      k x y * (∏ t : Fin (m + 1), k (arc_ajout_g y V t) (arc_ajout_d V z t))
  rw [Fin.prod_univ_succ]
  simp only [arc_ajout_g_zero_aux, hzero, arc_ajout_g_succ_aux, htail]

private theorem arc_chemin_integral_aux (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (m : ℕ) (x z : X) :
    (∫ V : Fin m → X, arc_chemin k x z V ∂(Measure.pi fun _ => μ)) = iter μ k m x z := by
  induction m generalizing x z with
  | zero =>
    have h (V : Fin 0 → X) : arc_chemin k x z V = k x z := by
      unfold arc_chemin
      rw [Fin.prod_univ_one, arc_ajout_g_zero_aux]
      have h0 : (0 : Fin 1) = Fin.last 0 := rfl
      rw [h0, arc_ajout_d_last_aux]
    simp only [h, iter, arc_integral_const_prob_aux]
  | succ m ih =>
    obtain ⟨C, hC⟩ := hk.borne
    have hb (W : Fin (m + 1) → X) :
        |arc_chemin k x z W| ≤ C ^ Fintype.card (Fin (m + 2)) :=
      arc_abs_prod_borne_aux (fun t : Fin (m + 2) => k (arc_ajout_g x W t) (arc_ajout_d W z t))
        C (fun t => hC (arc_ajout_g x W t) (arc_ajout_d W z t))
    rw [arc_pi_split_fubini_aux μ (arc_chemin_mes_aux hk x z (m + 1)) _ hb]
    change (∫ y, ∫ V : Fin m → X, arc_chemin k x z (arc_ajout_g y V)
      ∂(Measure.pi fun _ => μ) ∂μ) = ∫ y, k x y * iter μ k m y z ∂μ
    simp only [arc_chemin_cons_aux, integral_const_mul, ih]

private theorem arc_rotation_last_aux (m : ℕ) :
    finRotate (m + 1) (Fin.last m) = 0 := by
  simp

private theorem arc_rotation_cast_aux {m : ℕ} (i : Fin m) :
    finRotate (m + 1) i.castSucc = i.succ := by
  simp

def depart (C : X → X) {n : ℕ} (t : Fin n) (x : X) := if t.val = 0 then C x else x

def boucle (μ : Measure X) (k : X → X → ℝ) (C : X → X) (n : ℕ) :=
  ∫ W : Fin n → X, ∏ t, k (depart C t (W t)) (W (finRotate n t)) ∂(Measure.pi fun _ => μ)

omit [MeasurableSpace X] in
private theorem coupe (k : X → X → ℝ) (C : X → X) (x : X) {m : ℕ} (V : Fin m → X) :
    (∏ t : Fin (m+1), k (depart C t (arc_ajout_g x V t)) (arc_ajout_g x V (finRotate (m+1) t))) =
      arc_chemin k (C x) x V := by
  unfold arc_chemin
  apply Finset.prod_congr rfl
  intro i _
  have e : depart C i (arc_ajout_g x V i) = arc_ajout_g (C x) V i := by
    refine Fin.cases ?_ (fun t => ?_) i <;> simp [depart, arc_ajout_g_zero_aux, arc_ajout_g_succ_aux]
  rw [e]
  apply congrArg (k (arc_ajout_g (C x) V i))
  refine Fin.lastCases ?_ (fun t => ?_) i
  · simp only [arc_rotation_last_aux, arc_ajout_g_zero_aux, arc_ajout_d_last_aux]
  · simp only [arc_rotation_cast_aux, arc_ajout_g_succ_aux, arc_ajout_d_cast_aux]

theorem ouvre (μ : Measure X) [IsProbabilityMeasure μ] {k : X → X → ℝ}
    (hk : Borne k) (C : X → X) (hm : Measurable C) (m : ℕ) :
    boucle μ k C (m+1) = ∫ x, iter μ k m (C x) x ∂μ := by
  let F : (Fin (m+1) → X) → ℝ :=
    fun W => ∏ t, k (depart C t (W t)) (W (finRotate (m+1) t))
  have hd (t : Fin (m+1)) : Measurable (depart C t) := by
    unfold depart
    by_cases h : t.val = 0
    · simpa [h, id_def] using hm
    · simp only [h, if_false]; exact measurable_id
  have hF : Measurable F :=
    arc_mes_prod_aux (fun t => arc_paire_mes hk ((hd t).comp (measurable_pi_apply t))
      (measurable_pi_apply (finRotate (m+1) t)))
  obtain ⟨B,hB⟩ := hk.borne
  have hb (W : Fin (m+1) → X) : |F W| ≤ B ^ Fintype.card (Fin (m+1)) :=
    arc_abs_prod_borne_aux _ B (fun t => hB (depart C t (W t)) (W (finRotate (m+1) t)))
  change (∫ W, F W ∂(Measure.pi fun _ => μ)) = _
  rw [arc_pi_split_fubini_aux μ hF _ hb]
  simp only [F, coupe, arc_chemin_integral_aux μ hk]

end NuitHaarTordu

end

/- Part Involution -/
noncomputable section
namespace NuitHaarTordu
open MeasureTheory ChaineHaar.Noyau
set_option autoImplicit false
set_option maxHeartbeats 1000000
variable {X : Type*} [MeasurableSpace X] {μ : Measure X}
  {C : X → X} {k : X → X → ℝ} {s : ℝ}

structure Reflet (μ : Measure X) (C : X → X) (k : X → X → ℝ) : Prop where
  inv : Function.Involutive C
  mp : MeasurePreserving C μ μ
  fixe : ∀ x y, k (C x) (C y) = k x y

lemma Reflet.glisse (h : Reflet μ C k) (x y : X) : k (C x) y = k x (C y) := by
  simpa only [h.inv y] using h.fixe x (C y)

lemma Reflet.substInt (h : Reflet μ C k) (f : X → ℝ) :
    (∫ x, f (C x) ∂μ) = ∫ x, f x ∂μ := by
  let e : X ≃ᵐ X := ⟨⟨C,C,h.inv,h.inv⟩, h.mp.measurable,h.mp.measurable⟩
  have he : MeasurePreserving e μ μ := h.mp
  exact he.integral_comp' f

def proj (s : ℝ) (C : X → X) (f : X → ℝ) (x : X) := (f x + s * f (C x)) / 2
def secteur (s : ℝ) (C : X → X) (k : X → X → ℝ) (x y : X) :=
  proj s C (fun z => k z y) x

structure MB (f : X → ℝ) : Prop where
  mes : Measurable f
  bd : ∃ B, ∀ x, |f x| ≤ B

variable {f g : X → ℝ}

lemma MB.paire {u v : X → X} (hk : Borne k) (hu : Measurable u) (hv : Measurable v) :
    MB (fun x => k (u x) (v x)) := by
  obtain ⟨B,hB⟩ := hk.borne
  exact ⟨arc_paire_mes hk hu hv,B,fun x => hB _ _⟩

lemma MB.comp (hf : MB f) (hm : Measurable C) : MB (fun x => f (C x)) := by
  obtain ⟨B,hB⟩ := hf.bd
  exact ⟨hf.mes.comp hm,B,fun x => hB _⟩

lemma MB.int (μ : Measure X) [IsProbabilityMeasure μ] (hf : MB f) : Integrable f μ := by
  obtain ⟨B,hB⟩ := hf.bd
  exact arc_integrable_borne_aux μ hf.mes B hB

lemma MB.mul (hf : MB f) (hg : MB g) : MB (fun x => f x * g x) := by
  obtain ⟨A,hA⟩ := hf.bd
  obtain ⟨B,hB⟩ := hg.bd
  refine ⟨hf.mes.mul hg.mes,A*B,fun x => ?_⟩
  rw [abs_mul]
  exact mul_le_mul (hA x) (hB x) (abs_nonneg _) ((abs_nonneg _).trans (hA x))

private lemma maj (s B a b : ℝ) (ha : |a| ≤ B) (hb : |b| ≤ B) :
    |(a + s*b)/2| ≤ (B + |s| *B)/2 := by
  rw [abs_div, abs_of_pos (by norm_num : (0:ℝ) < 2)]
  apply div_le_div_of_nonneg_right _ (by norm_num)
  refine (abs_add_le _ _).trans (add_le_add ha ?_)
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left hb (abs_nonneg _)

lemma MB.proj (hf : MB f) (hm : Measurable C) (s : ℝ) : MB (proj s C f) := by
  obtain ⟨B,hB⟩ := hf.bd
  exact ⟨(hf.mes.add (measurable_const.mul (hf.mes.comp hm))).div_const _,
    _,fun x => maj s B _ _ (hB x) (hB (C x))⟩

lemma secteurB (hk : Borne k) (hm : Measurable C) (s : ℝ) : Borne (secteur s C k) := by
  obtain ⟨B,hB⟩ := hk.borne
  exact ⟨(hk.mes.add (measurable_const.mul
    (arc_paire_mes hk (hm.comp measurable_fst) measurable_snd))).div_const _,
    _,fun x y => maj s B _ _ (hB x y) (hB (C x) y)⟩

lemma secteurS (h : Reflet μ C k) (hs : ∀ x y, k x y = k y x) (s : ℝ) (x y : X) :
    secteur s C k x y = secteur s C k y x := by
  dsimp only [secteur,proj]
  rw [hs x y, h.glisse x y, hs x (C y)]

variable [IsProbabilityMeasure μ]

lemma combine (hf : MB f) (hg : MB g) (μ : Measure X) [IsProbabilityMeasure μ] (s : ℝ) :
    (∫ x, (f x + s*g x)/2 ∂μ) = ((∫ x, f x ∂μ) + s*(∫ x, g x ∂μ))/2 := by
  rw [integral_div, integral_add (hf.int μ) ((hg.int μ).const_mul s), integral_const_mul]

lemma proj_int (hf : MB f) (hg : MB g) (h : Reflet μ C k) (s : ℝ) :
    (∫ x, proj s C f x * g x ∂μ) =
      ((∫ x, f x * g x ∂μ) + s*(∫ x, f (C x) * g x ∂μ))/2 := by
  rw [← combine (hf.mul hg) ((hf.comp h.mp.measurable).mul hg) μ s]
  apply integral_congr_ae
  filter_upwards with x
  dsimp [proj]
  ring

lemma efface (hf : MB f) (hg : MB g) (h : Reflet μ C k) (hs : s*s = 1)
    (hp : ∀ x, g (C x) = s * g x) :
    (∫ x, proj s C f x * g x ∂μ) = ∫ x, f x * g x ∂μ := by
  rw [proj_int hf hg h, ← h.substInt (fun x => f (C x) * g x)]
  simp only [h.inv _, hp, mul_left_comm (f _) s, integral_const_mul]
  rw [← mul_assoc,hs,one_mul]
  ring

omit [IsProbabilityMeasure μ] in
lemma proj_parite (h : Reflet μ C k) (hs : s*s = 1) (f : X → ℝ) (x : X) :
    proj s C f (C x) = s * proj s C f x := by
  unfold proj
  rw [h.inv x, mul_div_assoc', mul_add, ← mul_assoc, hs, one_mul, add_comm]

end NuitHaarTordu
end

/- Part DeuxSecteurs -/
noncomputable section
namespace AubeFlux
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false

variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {C : X → X} {k : X → X → ℝ} {s : ℝ} {f : X → ℝ}

def Positif (ν : Measure X) (r : X → X → ℝ) :=
  ∀ f : X → ℝ, Measurable f → (∃ B : ℝ, ∀ x, |f x| ≤ B) →
    0 ≤ ∫ x, f x * (∫ y, r x y * f y ∂ν) ∂ν

def agit (ν : Measure X) (r : X → X → ℝ) (g : X → ℝ) (x : X) :=
  ∫ y, r x y * g y ∂ν

lemma agit_mb (hk : Borne k) (hf : MB f) : MB (agit μ k f) := by
  have b : Borne (fun x _ => f x) := by
    obtain ⟨B,h⟩ := hf.bd
    exact ⟨hf.mes.comp measurable_fst,B,fun x _ => h x⟩
  exact MB.paire (NuitHaarTordu.arc_conv_borne_aux μ hk b) measurable_id measurable_id

lemma agit_proj (h : Reflet μ C k) (hk : Borne k) (hf : MB f) (s : ℝ) :
    agit μ (secteur s C k) f = proj s C (agit μ k f) := by
  funext x
  have b (z) := (MB.paire (u:=fun _ => z) (v:=id) hk measurable_const measurable_id).mul hf
  refine Eq.trans ?_ (combine (b x) (b (C x)) μ s)
  apply integral_congr_ae
  filter_upwards with y
  dsimp [proj, secteur]
  ring

lemma agit_proj_droite (h : Reflet μ C k) (hk : Borne k) (hf : MB f) (s : ℝ) :
    agit μ k (proj s C f) = proj s C (agit μ k f) := by
  funext x
  have hb : MB (fun y => k x y) :=
    MB.paire hk measurable_const measurable_id
  change (∫ y, k x y * proj s C f y ∂μ) = _
  simp_rw [mul_comm (k x _) (proj s C f _)]
  rw [proj_int hf hb h s, ← h.substInt (fun y => f (C y) * k x y)]
  simp only [h.inv _, ← h.glisse x]
  simp only [agit,proj,mul_comm (f _) (k _ _)]

lemma secteur_psd (h : Reflet μ C k) (hk : Borne k) (hp : Positif μ k) (hs : s*s = 1) :
    Positif μ (secteur s C k) := by
  intro f hmf hbf
  have hf : MB f := ⟨hmf,hbf⟩
  have hf' := hf.proj h.mp.measurable s
  have g := (agit_mb (μ:=μ) hk hf).proj h.mp.measurable s
  have z := hp _ hf'.mes hf'.bd
  change 0 ≤ ∫ x, proj s C f x * agit μ k (proj s C f) x ∂μ at z
  change 0 ≤ ∫ x, f x * agit μ (secteur s C k) f x ∂μ
  rw [agit_proj_droite h hk hf, efface hf g h hs (proj_parite h hs _)] at z
  rw [agit_proj h hk hf]
  exact z

lemma secteur_iter (h : Reflet μ C k) (hk : Borne k) (hs : s*s = 1) (i : ℕ) :
    iter μ (secteur s C k) i = secteur s C (iter μ k i) := by
  induction i with
  | zero => rfl
  | succ i ih =>
    rw [iter, ih, iter]
    funext x z
    let g := fun y => iter μ k i y z
    have hg : MB g := MB.paire (iterB μ hk i) measurable_id measurable_const
    have b : MB (fun y => secteur s C k x y) :=
      MB.paire (secteurB hk h.mp.measurable s) measurable_const measurable_id
    have e (y : X) : secteur s C k x (C y) = s * secteur s C k x y := by
      dsimp only [secteur,proj]
      rw [h.fixe, ← h.glisse, mul_div_assoc', mul_add, ← mul_assoc, hs, one_mul, add_comm]
    change (∫ y, secteur s C k x y * proj s C g y ∂μ) = proj s C (agit μ k g) x
    rw [← agit_proj h hk hg]
    unfold agit
    simp_rw [mul_comm (secteur s C k x _)]
    exact efface hg b h hs e

lemma secteur_cycle (h : Reflet μ C k) (hk : Borne k) (hs : s*s = 1) (n : ℕ) :
    cyc μ (secteur s C k) (n+1) =
      (cyc μ k (n+1) + s*boucle μ k C (n+1))/2 := by
  rw [cyc_succ_diag μ (secteurB hk h.mp.measurable s), secteur_iter h hk hs,
    cyc_succ_diag μ hk, ouvre μ hk C h.mp.measurable]
  have hi := iterB μ hk n
  exact combine (MB.paire hi measurable_id measurable_id)
    (MB.paire hi h.mp.measurable measurable_id) μ s


end AubeFlux
end

/- Part Diagonale -/
noncomputable section
namespace AubeFlux
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false

open Set Topology
variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {k : X → X → ℝ}

/-- La positivité de forme teste les indicatrices de voisinages.
Une valeur négative sur la diagonale persisterait sur un carré ouvert. -/
theorem diagonale [TopologicalSpace X] [OpensMeasurableSpace X] [μ.IsOpenPosMeasure]
    (hk : Borne k) (hc : Continuous (Function.uncurry k)) (hp : Positif μ k)
    (x : X) : 0 ≤ k x x := by
  by_contra! h
  let c := k x x / 2
  have hc' : c < 0 := by unfold c; linarith
  have hv : {p : X × X | k p.1 p.2 < c} ∈ 𝓝 (x,x) :=
    (isOpen_lt hc continuous_const).mem_nhds (show k x x < c by unfold c; linarith)
  obtain ⟨A,hA,B,hB,hAB⟩ := mem_nhds_prod_iff.mp hv
  obtain ⟨V,hV,ho,hx⟩ := mem_nhds_iff.mp (Filter.inter_mem hA hB)
  have cut (y : X) (hy : y ∈ V) (z : X) (hz : z ∈ V) : k y z ≤ c :=
    le_of_lt (show k y z < c from hAB (a:=(y,z)) ⟨(hV hy).1,(hV hz).2⟩)
  have hm := ho.measurableSet
  have hv0 : 0 < μ.real V := ENNReal.toReal_pos (ho.measure_pos μ ⟨x,hx⟩).ne' (measure_ne_top μ _)
  let f : X → ℝ := V.indicator (fun _ => 1)
  have hf : MB f := by
    refine ⟨measurable_const.indicator hm,1,fun y => ?_⟩
    by_cases hy : y ∈ V <;> simp [f,hy]
  have hin (y : X) (hy : y ∈ V) : agit μ k f y ≤ μ.real V * c := by
    have e : (fun z => k y z * f z) = V.indicator (k y) := by
      funext z; by_cases hz : z ∈ V <;> simp [f,hz]
    unfold agit
    rw [e, integral_indicator hm]
    have hb : MB (k y) := MB.paire hk measurable_const measurable_id
    refine (setIntegral_mono_on (hb.int μ).integrableOn (integrable_const c).integrableOn hm (cut y hy)).trans_eq ?_
    rw [setIntegral_const,smul_eq_mul]
  have hout : 0 ≤ ∫ y in V, agit μ k f y ∂μ := by
    rw [← integral_indicator hm]
    have e : V.indicator (agit μ k f) = fun y => f y * agit μ k f y := by
      funext y; by_cases hy : y ∈ V <;> simp [f,hy]
    rw [e]
    exact hp f hf.mes hf.bd
  have hup := hout.trans (setIntegral_mono_on ((agit_mb hk hf).int μ).integrableOn
    (integrable_const (μ.real V * c)).integrableOn hm hin)
  rw [setIntegral_const,smul_eq_mul] at hup
  exact (mul_neg_of_pos_of_neg hv0 (mul_neg_of_pos_of_neg hv0 hc')).not_ge hup

theorem un_pas [TopologicalSpace X] [OpensMeasurableSpace X] [μ.IsOpenPosMeasure]
    (hk : Borne k) (hc : Continuous (Function.uncurry k)) (hp : Positif μ k) :
    0 ≤ cyc μ k 1 := by
  rw [cyc_succ_diag μ hk 0]
  exact integral_nonneg (diagonale hk hc hp)

end AubeFlux
end

/- Part Centre -/
noncomputable section
namespace AubeFlux
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false

abbrev Gg := ↥(unitary (Quaternion ℝ))
abbrev Etat (a b c : ℕ) := Lien3 a b c → Gg

def moins : Gg := ⟨-1, by constructor <;> simp⟩

lemma central (x : Gg) : moins * x = x * moins := by
  apply Subtype.ext
  change (-1 : Quaternion ℝ) * (x : Quaternion ℝ) = (x : Quaternion ℝ) * (-1)
  simp

lemma carre_moins : moins * moins = 1 := by
  apply Subtype.ext
  change (-1 : Quaternion ℝ) * (-1) = 1
  simp

lemma signe_w (β : ℝ) (x : Gg) :
    WilsonQuat.wilsonW (-β) x = WilsonQuat.wilsonW β (moins * x) := by
  unfold WilsonQuat.wilsonW
  change Real.exp (-β * (x : Quaternion ℝ).re) = Real.exp (β * ((-1 : Quaternion ℝ) * (x : Quaternion ℝ)).re)
  simp

variable {a b c : ℕ}

def vise (e : Lien3 a b c) : Prop := e.1.1.val = 0 ∧ e.2 = 0
instance (e : Lien3 a b c) : Decidable (vise e) := by unfold vise; infer_instance

def phase (e : Lien3 a b c) : Gg := if vise e then moins else 1

def retourner (x : Etat a b c) : Etat a b c := phase * x

lemma phase_comm (e : Lien3 a b c) (u : Gg) : phase e * u = u * phase e := by
  unfold phase
  split
  · exact central u
  · simp

lemma retourner_inv : Function.Involutive (retourner (a:=a) (b:=b) (c:=c)) := by
  intro x
  funext e
  change phase e * (phase e * x e) = x e
  rw [← mul_assoc]
  unfold phase
  split <;> simp [carre_moins]

lemma retourner_cont : Continuous (retourner (a:=a) (b:=b) (c:=c)) :=
  continuous_const.mul continuous_id

lemma retourner_mp (a b c : ℕ) :
    MeasurePreserving retourner (mesTranche a b c) (mesTranche a b c) := by
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  unfold mesTranche
  exact measurePreserving_mul_left _ phase

lemma efface_deux (e : Lien3 a b c) (u v w z : Gg) :
    phase e * u * v * (phase e * w)⁻¹ * z = u * v * w⁻¹ * z := by
  rw [mul_inv_rev, ← mul_assoc _ w⁻¹, mul_assoc (phase e) u, mul_assoc (phase e) (u*v),
      phase_comm e (u*v*w⁻¹), mul_assoc _ (phase e), mul_inv_cancel, mul_one]
  
lemma hol_reste (x : Etat a b c) (p : Face3 a b c) :
    TransfertFini.faceHol (retourner x) (bordCarre (pas3 a b c) p) =
    TransfertFini.faceHol x (bordCarre (pas3 a b c) p) := by
  rcases p with ⟨v, ⟨⟨i,j⟩,hij⟩⟩
  change i < j at hij
  have hj : j ≠ 0 := by omega
  have hj' (w : Site3 a b c) : phase (w,j) = 1 := by simp [phase,vise,hj]
  have e : phase (pas3 a b c v j,i) = phase (v,i) := by
    rcases v with ⟨u,v,w⟩
    simp [phase,vise,pas3,hj]
    <;> split <;> rfl
  simp only [TransfertFini.faceHol,bordCarre,List.map_cons,List.map_nil,List.prod_cons,List.prod_nil,
      if_true, Bool.false_eq_true, if_false,retourner, Pi.mul_apply,hj',e,one_mul,mul_inv_rev]
  simp only [← mul_assoc,inv_one,mul_one]
  simpa only [mul_inv_rev, ← mul_assoc] using
    efface_deux (v,i) (x (v,i)) (x (pas3 a b c v i,j)) (x (pas3 a b c v j,i)) (x (v,j))⁻¹

lemma spatial_reste (β : ℝ) (x : Etat a b c) :
    TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) (retourner x) =
    TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) x := by
  simp only [TransfertFini.spatial, slice3, hol_reste]

lemma temporel_reste (β : ℝ) (x y : Etat a b c) (h : Site3 a b c → Gg) :
    TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) (retourner x) h (retourner y) =
    TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) x h y := by
  unfold TransfertFini.temporal
  apply Finset.prod_congr rfl
  intro e _
  apply congrArg
  exact efface_deux e (x e) _ (y e) _

theorem refletK (β : ℝ) (a b c : ℕ) :
    Reflet (mesTranche a b c) retourner (noyauT β a b c) := by
  refine ⟨retourner_inv,retourner_mp a b c,?_⟩
  intro x y
  unfold noyauT
  simp only [spatial_reste, temporel_reste]

end AubeFlux
end

/- Part RotationE -/
noncomputable section
namespace AubeFlux
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false

def rotAxes : Fin 4 ≃ Fin 4 :=
  ((Equiv.swap 0 1).trans (Equiv.swap 1 2)).trans (Equiv.swap 2 3)
def rotSite (l m b c : ℕ) : Site4 l m b c ≃ Site4 m b c l :=
  ((site12 l m b c).trans (site23 m l b c)).trans (site34 m b l c)
lemma pas_rot (l m b c : ℕ) (v : Site4 l m b c) (i : Fin 4) :
    rotSite l m b c (pas4 l m b c v i) = pas4 m b c l (rotSite l m b c v) (rotAxes i) := by
  simp only [rotSite,rotAxes,Equiv.trans_apply,pas4_site12,pas4_site23,pas4_site34]
lemma plan_rot (p : Plan 4) : (planPerm rotAxes p).val = (0,3) ↔ p.val = (0,1) := by
  revert p
  decide

def signeE {a b c d : ℕ} (p : Face4 a b c d) : ℝ :=
  if p.1.1.val = 0 ∧ p.1.2.2.2.val = 0 ∧ p.2.val = (0,3) then -1 else 1

def ZE (β : ℝ) (a b c d : ℕ) : ℝ :=
  ∫ U, poidsLocal (pas4 a b c d) (fun p => β * signeE p) U
     ∂(Measure.pi fun _ : Lien4 a b c d => haarSU2)

theorem ZTordu_rot (β : ℝ) (l m b c : ℕ) :
    ZTordu β l m b c = ZE β m b c l := by
  unfold ZTordu ZE
  refine integral_local_perm _ _ rotAxes (rotSite l m b c)
    (pas_rot l m b c) _ _ ?_
  intro p
  simp only [signe4,signeE,plan_rot,rotSite,Equiv.trans_apply,site12,site23,site34,Equiv.coe_fn_mk]
  simp only [and_left_comm]

variable {a b c d : ℕ}
lemma signeE_spat (t : Fin d) (p : Face3 a b c) :
    signeE (faceSpat t p) = 1 := by
  have h : ∀ q : Plan 3, (planSpatial q).val ≠ (0,3) := by decide
  simp [signeE,faceSpat,h]

lemma signeE_temp (t : Fin d) (e : Lien3 a b c) :
    signeE (faceTemp t e) = if t.val = 0 ∧ vise e then -1 else 1 := by
  have h : ∀ i : Fin 3, (planTemporel i).val = (0,3) ↔ i = 0 := by decide
  simp only [signeE,faceTemp,site4Of,h,vise]
  <;> simp only [and_left_comm]
  <;> split <;> simp_all
  <;> (rename_i hn; exact (if_neg (fun hh => hn hh.1 hh.2.1 hh.2.2)).symm)

lemma temporel_e (β : ℝ) (t : Fin d) (e : Lien3 a b c) (x : Etat a b c)
    (u v w : Gg) :
    WilsonQuat.wilsonW (β * signeE (faceTemp t e)) (x e * u * v * w) =
    WilsonQuat.wilsonW β (depart retourner t x e * u * v * w) := by
  rw [signeE_temp]
  by_cases ht : t.val = 0
  · by_cases he : vise e
    · simp only [ht,he,true_and,if_true,mul_neg_one,signe_w,depart,retourner,
        Pi.mul_apply,phase,mul_assoc]
    · simp [ht,he,depart,retourner,phase]
  · simp [ht,depart]

lemma invariant_D (β : ℝ) (t : Fin d) (x : Etat a b c) :
    TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) (depart retourner t x) =
    TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) x := by
  unfold depart; split
  · exact spatial_reste β x
  · rfl

end AubeFlux
end

/- Part DecoupeE -/
noncomputable section
namespace AubeFlux
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false
lemma decodeE (β : ℝ) (a b c d : ℕ)
    (xs : Fin d → Lien3 a b c → unitary (Quaternion ℝ)) (hs : Fin d → Site3 a b c → unitary (Quaternion ℝ)) :
    poidsLocal (pas4 a b c d) (fun p => β * signeE p) (configDe xs hs) =
      ∏ t : Fin d,
        (TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) (xs t) *
          TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β)
            (depart retourner t (xs t)) (hs t) (xs (suivant t))) := by
  unfold poidsLocal
  calc
    _ = ∏ q : (Fin d × Face3 a b c) ⊕ (Fin d × Lien3 a b c),
          WilsonQuat.wilsonW (β * signeE (faceFrom a b c d q)) (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceFrom a b c d q))) := by
      symm
      apply Fintype.prod_equiv (faceEquiv a b c d)
      intro q
      rfl
    _ = (∏ tp : Fin d × Face3 a b c,
          WilsonQuat.wilsonW (β * signeE (faceSpat tp.1 tp.2)) (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceSpat tp.1 tp.2)))) *
        (∏ te : Fin d × Lien3 a b c,
          WilsonQuat.wilsonW (β * signeE (faceTemp te.1 te.2)) (TransfertFini.faceHol (configDe xs hs)
            (bordCarre (pas4 a b c d) (faceTemp te.1 te.2)))) := by
      rw [Fintype.prod_sum_type]
      rfl
    _ = (∏ t : Fin d,
          TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) (xs t)) *
        (∏ t : Fin d,
          TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β)
            (depart retourner t (xs t)) (hs t) (xs (suivant t))) := by
      simp only [Fintype.prod_prod_type, Geo.holSpatial, Geo.holTemporel,
        TransfertFini.spatial, TransfertFini.temporal, slice3, signeE_spat, temporel_e, mul_one]
    _ = _ := by
      rw [Finset.prod_mul_distrib]

theorem ZE_tranches (β : ℝ) (a b c d : ℕ) :
    ZE β a b c d =
      ∫ p, ∏ t : Fin d,
        (TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) (p.1 t) *
          TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) (depart retourner t (p.1 t)) (p.2 t) (p.1 (suivant t)))
        ∂(mesTranches a b c d) := by
  let f : tw_TranchePair a b c d → Config4 (unitary (Quaternion ℝ)) a b c d :=
    fun p => configDe p.1 p.2
  let w : Config4 (unitary (Quaternion ℝ)) a b c d → ℝ :=
    poidsLocal (pas4 a b c d) (fun p => β * signeE p)
  have hf : Measurable f := (measurePreserving_configDe a b c d).measurable
  have hmap : Measure.map f (mesTranches a b c d) =
      Measure.pi (fun _ : Lien4 a b c d => haarSU2) :=
    (measurePreserving_configDe a b c d).map_eq
  have hwc : Continuous w := continu_local _ _
  have hw : AEStronglyMeasurable w (Measure.map f (mesTranches a b c d)) := by
    first
    | exact hwc.aestronglyMeasurable
    | exact hwc.measurable.aestronglyMeasurable
  unfold ZE
  calc
    _ = ∫ U, w U ∂(Measure.map f (mesTranches a b c d)) := by
      rw [hmap] <;> rfl
    _ = ∫ p, w (f p) ∂(mesTranches a b c d) := by
      first
      | exact integral_map hf.aemeasurable hw
      | exact integral_map hf hw
    _ = _ := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun p =>
        decodeE β a b c d p.1 p.2




end AubeFlux
end

/- Part CycleE -/
noncomputable section
namespace AubeFlux
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false
private theorem el_cyc_integrable_of_continuous_comp
    {Ω Y : Type*} [MeasurableSpace Ω]
    [TopologicalSpace Y] [CompactSpace Y] [MeasurableSpace Y] [OpensMeasurableSpace Y]
    (μ : Measure Ω) [IsFiniteMeasure μ] {w : Y → ℝ} {g : Ω → Y}
    (hw : Continuous w) (hg : Measurable g) :
    Integrable (w ∘ g) μ := by
  have hbdd : BddAbove (Set.range (fun y => ‖w y‖)) := by
    first
    | exact (isCompact_range hw.norm).bddAbove
    | simpa only [Set.image_univ] using (isCompact_univ.image hw.norm).bddAbove
  obtain ⟨C, hC⟩ := hbdd
  have hb : ∀ᵐ x ∂μ, ‖(w ∘ g) x‖ ≤ C :=
    Filter.Eventually.of_forall fun x => hC (Set.mem_range_self (g x))
  have hm : AEStronglyMeasurable (w ∘ g) μ :=
    (hw.measurable.comp hg).aestronglyMeasurable
  first
  | exact (integrable_const (μ := μ) C).mono' hm hb
  | exact Integrable.of_bound hm C hb

private theorem el_cyc_continuous_temporal
    {Ω : Type*} [TopologicalSpace Ω] (β : ℝ) (a b c : ℕ)
    {x y : Ω → Lien3 a b c → unitary (Quaternion ℝ)}
    {h : Ω → Site3 a b c → unitary (Quaternion ℝ)}
    (hx : Continuous x) (hh : Continuous h) (hy : Continuous y) :
    Continuous (fun p =>
      TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) (x p) (h p) (y p)) := by
  have hRe : Continuous (fun q : Quaternion ℝ => q.re) := by
    first
    | exact Quaternion.continuous_re
    | exact Quaternion.continuous_re _
    | exact Quaternion.lipschitzWith_re.continuous
  have hW : Continuous (WilsonQuat.wilsonW β) := by
    unfold WilsonQuat.wilsonW
    exact Real.continuous_exp.comp (continuous_const.mul (hRe.comp continuous_subtype_val))
  unfold TransfertFini.temporal
  first
  | refine continuous_finsetProd _ ?_
  | refine continuous_finset_prod _ ?_
  intro e _
  have hxe : Continuous (fun p => x p e) := (continuous_apply e).comp hx
  have hye : Continuous (fun p => y p e) := (continuous_apply e).comp hy
  have hd : Continuous (fun p => h p ((slice3 a b c).dst e)) :=
    (continuous_apply ((slice3 a b c).dst e)).comp hh
  have hs : Continuous (fun p => h p ((slice3 a b c).src e)) :=
    (continuous_apply ((slice3 a b c).src e)).comp hh
  exact hW.comp (((hxe.mul hd).mul hye.inv).mul hs.inv)

private theorem el_cyc_suivant_eq_finRotate {n : ℕ} (t : Fin n) :
    suivant t = finRotate n t := by
  cases n with
  | zero => exact Fin.elim0 t
  | succ n =>
    rw [finRotate_succ_apply] <;> apply Fin.ext
    all_goals
      first
      | rfl
      | change (t.val + 1) % (n + 1) =
          (t.val + 1 % (n + 1)) % (n + 1)
        first
        | rw [Nat.add_mod_mod]
        | cases n with
          | zero => simp
          | succ n => rw [Nat.mod_eq_of_lt (show 1 < n.succ + 1 by omega)]

theorem ZE_cyc (β : ℝ) (a b c d : ℕ) :
    ZE β a b c d = boucle (mesTranche a b c) (noyauT β a b c) retourner d := by
  classical
  let μx : Measure (Fin d → Lien3 a b c → unitary (Quaternion ℝ)) :=
    Measure.pi fun _ : Fin d => mesTranche a b c
  let μh : Measure (Site3 a b c → unitary (Quaternion ℝ)) :=
    Measure.pi fun _ : Site3 a b c => haarSU2
  let ν : Measure (Fin d → Site3 a b c → unitary (Quaternion ℝ)) :=
    Measure.pi fun _ : Fin d => μh
  haveI : IsProbabilityMeasure μx := by
    dsimp only [μx, mesTranche]
    infer_instance
  haveI : IsProbabilityMeasure μh := by
    dsimp only [μh]
    infer_instance
  haveI : IsProbabilityMeasure ν := by
    dsimp only [ν]
    infer_instance
  let D := TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β)
  let T := TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β)
  let A := fun x y => ∫ h, T x h y ∂μh
  let F : tw_TranchePair a b c d → ℝ :=
    fun p => ∏ t : Fin d, (D (p.1 t) * T (depart retourner t (p.1 t)) (p.2 t) (p.1 (suivant t)))

  have hD0 (x : Lien3 a b c → unitary (Quaternion ℝ)) : 0 ≤ D x := by
    dsimp only [D, TransfertFini.spatial, WilsonQuat.wilsonW]
    exact Finset.prod_nonneg fun _ _ => (Real.exp_pos _).le

  have hFi : Integrable F (μx.prod ν) := by
    let w : Config4 (unitary (Quaternion ℝ)) a b c d → ℝ :=
      poidsLocal (pas4 a b c d) (fun p => β * signeE p)
    let g : tw_TranchePair a b c d → Config4 (unitary (Quaternion ℝ)) a b c d :=
      fun p => configDe p.1 p.2
    have hw : Continuous w := continu_local _ _
    have hg : Measurable g := (measurePreserving_configDe a b c d).measurable
    have hFg : F = w ∘ g := by
      funext p
      exact (decodeE β a b c d p.1 p.2).symm
    rw [hFg]
    exact el_cyc_integrable_of_continuous_comp (μx.prod ν) hw hg

  have hinner (xs : Fin d → Lien3 a b c → unitary (Quaternion ℝ)) :
      (∫ hs, F (xs, hs) ∂ν) =
        (∏ t : Fin d, D (xs t)) * (∏ t : Fin d, A (depart retourner t (xs t)) (xs (suivant t))) := by
    let f : Fin d → (Site3 a b c → unitary (Quaternion ℝ)) → ℝ :=
      fun t h => T (depart retourner t (xs t)) h (xs (suivant t))
    have hfc (t : Fin d) : Continuous (f t) :=
      el_cyc_continuous_temporal (Ω := Site3 a b c → unitary (Quaternion ℝ)) β a b c
        (x := fun _ => depart retourner t (xs t)) (h := id) (y := fun _ => xs (suivant t))
        continuous_const continuous_id continuous_const
    have hfi (t : Fin d) : Integrable (f t) μh :=
      el_cyc_integrable_of_continuous_comp (g := id) μh (hfc t) measurable_id
    have hprod :
        (∫ hs, (∏ t : Fin d, f t (hs t)) ∂ν) =
          ∏ t : Fin d, (∫ h, f t h ∂μh) := by
      dsimp only [ν]
      apply MeasureTheory.integral_fintype_prod_eq_prod <;>
        first
        | exact hfi
        | exact fun t => (hfc t).aestronglyMeasurable
        | exact fun t => (hfc t).measurable.aestronglyMeasurable
        | exact fun t => (hfc t).measurable.aemeasurable
        | exact fun t => (hfc t).measurable
        | infer_instance
    calc
      (∫ hs, F (xs, hs) ∂ν) =
          ∫ hs, (∏ t : Fin d, D (xs t)) * (∏ t : Fin d, f t (hs t)) ∂ν := by
        apply integral_congr_ae
        exact Filter.Eventually.of_forall fun hs => by
          change (∏ t : Fin d, (D (xs t) * f t (hs t))) = _
          rw [Finset.prod_mul_distrib]
      _ = (∏ t : Fin d, D (xs t)) * (∫ hs, (∏ t : Fin d, f t (hs t)) ∂ν) := by
        first
        | exact integral_mul_left _ _
        | exact integral_const_mul _ _
        | apply integral_mul_left
        | apply integral_const_mul
        | simp only [← smul_eq_mul, integral_smul]
      _ = _ := by rw [hprod] <;> rfl

  have hcycle (xs : Fin d → Lien3 a b c → unitary (Quaternion ℝ)) :
      (∏ t : Fin d, D (xs t)) * (∏ t : Fin d, A (depart retourner t (xs t)) (xs (suivant t))) =
        ∏ t : Fin d, noyauT β a b c (depart retourner t (xs t)) (xs (finRotate d t)) := by
    let s : Fin d → ℝ := fun t => Real.sqrt (D (xs t))
    have hs : (∏ t : Fin d, D (xs t)) =
        (∏ t : Fin d, s t) * (∏ t : Fin d, s t) := by
      calc
        _ = ∏ t : Fin d, (s t * s t) := by
          apply Finset.prod_congr rfl
          intro t _
          exact (Real.mul_self_sqrt (hD0 (xs t))).symm
        _ = _ := by rw [Finset.prod_mul_distrib]
    have hrot : (∏ t : Fin d, s (finRotate d t)) = ∏ t : Fin d, s t :=
      Equiv.prod_comp (finRotate d) s
    have hA : (∏ t : Fin d, A (depart retourner t (xs t)) (xs (suivant t))) =
        ∏ t : Fin d, A (depart retourner t (xs t)) (xs (finRotate d t)) := by
      simp only [el_cyc_suivant_eq_finRotate]
    have ee (t : Fin d) : D (depart retourner t (xs t)) = D (xs t) := invariant_D β t _
    change _ = ∏ t : Fin d, (Real.sqrt (D (depart retourner t (xs t))) * A (depart retourner t (xs t)) (xs (finRotate d t)) * s (finRotate d t))
    simp only [ee]
    change _ = ∏ t : Fin d, (s t * A (depart retourner t (xs t)) (xs (finRotate d t)) * s (finRotate d t))
    simp only [hs, hA, Finset.prod_mul_distrib, hrot] <;> ac_rfl

  rw [ZE_tranches]
  change (∫ p, F p ∂(μx.prod ν)) = _
  calc
    _ = ∫ xs, (∫ hs, F (xs, hs) ∂ν) ∂μx := by
      first
      | exact integral_prod F hFi
      | exact integral_prod hFi
      | apply integral_prod <;> exact hFi
    _ = ∫ xs, (∏ t : Fin d, noyauT β a b c (depart retourner t (xs t)) (xs (finRotate d t))) ∂μx := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun xs => (hinner xs).trans (hcycle xs)
    _ = _ := rfl



theorem couture_haar (β : ℝ) (l a b c : ℕ) :
    ZTordu β l a b c = boucle (mesTranche a b c) (noyauT β a b c) retourner l :=
  (ZTordu_rot β l a b c).trans (ZE_cyc β a b c l)

end AubeFlux
end

/- Part FluxHaar -/
noncomputable section
namespace AubeFlux
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false

open NuitFlux NuitRectangles NuitAxeEntier
theorem ZHaar_rot (β : ℝ) (l a b c : ℕ) :
    ZHaar β l a b c = cyc (mesTranche a b c) (noyauT β a b c) l := by
  have hh := congrArg Real.exp (permuter β l a b c)
  simp only [FHaar,Real.exp_log (ZHaar_pos ..)] at hh
  exact hh.trans (ZHaar_cyc ..)

def Ks (s β : ℝ) (a b c : ℕ) := secteur s retourner (noyauT β a b c)

lemma ks_eq {s : ℝ} (hs : s*s = 1) (β : ℝ) (a b c n : ℕ) :
    cyc (mesTranche a b c) (Ks s β a b c) (n+1) =
      (ZHaar β (n+1) a b c + s * ZTordu β (n+1) a b c)/2 := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  rw [ZHaar_rot,couture_haar]
  exact secteur_cycle (refletK β a b c) (noyauT_borne ..) hs n

lemma ks_pos {s : ℝ} (hs : s*s = 1) {β : ℝ} (hβ : 0 ≤ β) (a b c : ℕ) :
    Positif (mesTranche a b c) (Ks s β a b c) := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  exact secteur_psd (refletK β a b c) (noyauT_borne ..) (psd_noyauT β hβ a b c) hs

lemma secteur_cont {X : Type*} [TopologicalSpace X] {C : X → X} {k : X → X → ℝ}
    (hk : Continuous (Function.uncurry k)) (hC : Continuous C) (s : ℝ) :
    Continuous (Function.uncurry (secteur s C k)) := by
  let G : X × X → X × X := fun p => (C p.1,p.2)
  have hg : Continuous G := (hC.comp continuous_fst).prodMk continuous_snd
  exact (hk.add ((continuous_const (y:=s)).mul (hk.comp hg))).div_const 2

lemma ks_cont (s β : ℝ) (a b c : ℕ) :
    Continuous (Function.uncurry (Ks s β a b c)) :=
  secteur_cont (noyauT_continu β a b c) retourner_cont s

lemma ks_trace {s : ℝ} (hs : s*s = 1) {β : ℝ} (hβ : 0 ≤ β) (a b c : ℕ)
    (u : ℕ → ℝ) (e : ∀ i, 2 ≤ i → u i = (ZHaar β i a b c + s * ZTordu β i a b c)/2) :
    EstTrace u := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  refine ⟨Etat a b c, inferInstance, mesTranche a b c, inferInstance, Ks s β a b c,
     secteurB (noyauT_borne ..) retourner_cont.measurable s,
     secteurS (refletK β a b c) (noyauT_symm β a b c) s, ks_pos hs hβ a b c, ?_⟩
  intro i hi
  cases i with
  | zero => omega
  | succ n => rw [e _ hi,ks_eq hs]

theorem un_pas_haar {β : ℝ} (hβ : 0 ≤ β) (a b c : ℕ) :
    0 ≤ tHaar β 1 a b c := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  letI : (mesTranche a b c).IsOpenPosMeasure := by unfold mesTranche; infer_instance
  have hn := un_pas (secteurB (noyauT_borne β a b c) retourner_cont.measurable (-1))
    (ks_cont _ _ _ _ _) (ks_pos (by norm_num) hβ a b c)
  have he := ks_eq (s:=-1) (by norm_num) β a b c 0
  have hv := hn.trans_eq he
  simpa only [zero_add, neg_one_mul, sub_eq_add_neg, tHaar] using hv

/- NOTE (flux sectors). For every β ≥ 0 the odd part `tHaar` and the even part of Z are, as functions of the time, traces of powers of positive kernels. No box
test is needed. -/
theorem lecture_electrique (β : ℝ) (hβ : 0 ≤ β) : LectureElectrique β := by
  refine decompose β ?_ ?_ (un_pas_haar hβ 1)
  · intro a b c
    apply ks_trace (s:=-1) (by norm_num) hβ a b c
    intro i _
    unfold tHaar
    ring
  · intro a b c
    apply ks_trace (s:=1) (by norm_num) hβ a b c
    intro i _
    unfold partPaire tHaar
    ring

theorem tordu_le (β : ℝ) (hβ : 0 ≤ β) (l a b c : ℕ) :
    ZTordu β l a b c ≤ ZHaar β l a b c :=
  ZTordu_le (lecture_electrique β hβ) l a b c

theorem torsion_haar (β : ℝ) (hβ : 0 ≤ β) :
    ∃ R, Boite (FHaar β) R ∧ Torsion (FHaar β) R (tHaar β) :=
  torsion_si_electrique β hβ (lecture_electrique β hβ)

/- NOTE. Under the test at scale s, the odd part of Z is very small on the boxes l × l × a × a with l = 1400 s 2^j and a = 11200 s 4^j. -/
theorem flux_haar (β : ℝ) (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple (FHaar β) s) (j : ℕ) :
    2 * tHaar β (1400*s*2^j) (1400*s*2^j) (11200*s*4^j) (11200*s*4^j)
      ≤ (1/25) * Real.exp (-(3*4^j)) * ZHaar β (1400*s*2^j) (1400*s*2^j) (11200*s*4^j) (11200*s*4^j) :=
  flux_si_electrique β hβ (lecture_electrique β hβ) hs hx j

end AubeFlux
end

/- Part ExtensionLimite -/

/- Part LimitePeriodique -/

/-!
Contrôle simultané de quatre périodes. L'entrée `Comparaison` est locale
à une section fixe. La sortie explicite ne contraint aucun rapport de côtés.
-/
noncomputable section
namespace Limite4D
open Filter Topology
set_option autoImplicit false
set_option maxHeartbeats 800000

/- NOTE (limit along periodic boxes). An `Obs` is a function of the four sides of a periodic box. `Converge f ν` says that f(n₁,n₂,n₃,n₄) tends to ν when the four
sides tend to infinity independently, without any condition on their ratios. `borne s d M m` is the explicit error of the statements below:
  borne s d M m = 8 M exp(−4.05 − μ (m − d)) (1 + u)/(1 − u),   where μ = 0.005526/s and u = exp(−μ (m − 2d)). -/
abbrev Obs := ℕ → ℕ → ℕ → ℕ → ℝ

def Converge (f : Obs) (ν : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ m : ℕ, ∀ n₁ n₂ n₃ n₄ : ℕ,
    m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ → |f n₁ n₂ n₃ n₄ - ν| < ε

def mu (s : ℕ) : ℝ := 5526 / (1000000 * (s : ℝ))

def u (s d m : ℕ) : ℝ := Real.exp (0 - mu s * ((m : ℝ) - 2 * d))

def cout (s d : ℕ) (M : ℝ) (x : ℕ) : ℝ :=
  2 * M * Real.exp (-(81/20) - mu s * ((x : ℝ) - d))

def borne (s d : ℕ) (M : ℝ) (m : ℕ) : ℝ :=
  8 * M * Real.exp (-(81/20) - mu s * ((m : ℝ) - d)) * (1 + u s d m) /
    (1 - u s d m)

def plafond (d x : ℕ) : ℕ := 2 * (x - d)

def Section (s d x i : ℕ) : Prop := 260 * s ≤ i ∧ i ≤ plafond d x

def UnAxe (s d : ℕ) (M : ℝ) (x : ℕ) (g : ℕ → ℝ) : Prop :=
  ∀ y z : ℕ, x ≤ y → y ≤ z → |g y - g z| ≤ cout s d M x

/-- Les trois périodes fixes restent dans la fenêtre. La période modifiée
    peut dépasser le plafond, en particulier lors du dernier pas. -/
def Comparaison (s d : ℕ) (M : ℝ) (f : Obs) : Prop :=
  ∀ x a b c : ℕ, max (260*s) (2*d+1) ≤ x →
    Section s d x a → Section s d x b → Section s d x c →
    UnAxe s d M x (fun y => f y a b c) ∧
    UnAxe s d M x (fun y => f a y b c) ∧
    UnAxe s d M x (fun y => f a b y c) ∧
    UnAxe s d M x (fun y => f a b c y)

variable {s d m x : ℕ} {M : ℝ} {f : Obs}

theorem mu_pos (hs : 1 ≤ s) : 0 < mu s := by
  unfold mu
  positivity

theorem plafond_strict (hx : 2*d+1 ≤ x) : x < plafond d x := by
  unfold plafond
  omega

/-- Durée minimale requise par la borne de trace, même si d = 0. -/
theorem admissible {a y : ℕ} (ha : a ≤ d) (hy : x ≤ y) :
    plafond d x - plafond d x / 2 ≤ y - a := by
  unfold plafond
  omega

theorem u_lt_un (hs : 1 ≤ s) (hm : 2*d+1 ≤ m) : u s d m < 1 := by
  have hd : (2 : ℝ) * d < m := by exact_mod_cast (show 2*d < m by omega)
  exact Real.exp_lt_one_iff.mpr (sub_neg.mpr (mul_pos (mu_pos hs) (sub_pos.mpr hd)))

private theorem cout_nonneg (hM : 0 ≤ M) : 0 ≤ cout s d M x := by
  unfold cout
  positivity

private theorem rapport (hs : 1 ≤ s) (hM : 0 ≤ M) (hm : 2*d+1 ≤ m) (hx : m ≤ x) :
    cout s d M (plafond d x) ≤ cout s d M x * u s d m := by
  have ht : x + m ≤ plafond d x + 2*d := by unfold plafond; omega
  have ht' : (x : ℝ) + m ≤ (plafond d x : ℝ) + 2*d := by exact_mod_cast ht
  unfold cout u
  rw [mul_assoc (2 * M), ← Real.exp_add]
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  apply Real.exp_le_exp.mpr
  linarith only [mul_le_mul_of_nonneg_left ht' (mu_pos hs).le]

private def Compatible (x i j : ℕ) : Prop := i = j ∨ x ≤ i ∧ x ≤ j

private theorem change {g : ℕ → ℝ} {i j : ℕ} (hM : 0 ≤ M) (h : UnAxe s d M x g)
    (hij : Compatible x i j) : |g i - g j| ≤ cout s d M x := by
  rcases hij with rfl | ⟨hi,hj⟩
  · simpa only [sub_self, abs_zero] using (cout_nonneg (s := s) (d := d) (x := x) hM)
  rcases le_total i j with ij | ji
  · exact h i j hi ij
  rw [abs_sub_comm]
  exact h j i hj ji

private theorem quatre (hM : 0 ≤ M) (h : Comparaison s d M f)
    (hx : max (260*s) (2*d+1) ≤ x) {i j k l i' j' k' l' : ℕ}
    (hi' : Section s d x i') (hj : Section s d x j) (hj' : Section s d x j')
    (hk : Section s d x k) (hk' : Section s d x k') (hl : Section s d x l)
    (ci : Compatible x i i') (cj : Compatible x j j')
    (ck : Compatible x k k') (cl : Compatible x l l') :
    |f i j k l - f i' j' k' l'| ≤ 4 * cout s d M x := by
  have h₁ := change hM (h x j k l hx hj hk hl).1 ci
  have h₂ := change hM (h x i' k l hx hi' hk hl).2.1 cj
  have h₃ := change hM (h x i' j' l hx hi' hj' hl).2.2.1 ck
  have h₄ := change hM (h x i' j' k' hx hi' hj' hk').2.2.2 cl
  calc
    _ ≤ _ := abs_sub_le _ (f i' j k l) _
    _ ≤ _ := add_le_add h₁ (abs_sub_le _ (f i' j' k l) _)
    _ ≤ _ := add_le_add le_rfl (add_le_add h₂ (abs_sub_le _ (f i' j' k' l) _))
    _ ≤ _ := add_le_add le_rfl (add_le_add le_rfl (add_le_add h₃ h₄))
    _ = _ := by ring

/-- Une seule branche du télescopage. Le paramètre k borne l'excès
    des côtés au-dessus du plafond courant, qui augmente d'au moins un.
    La récurrence somme directement le majorant géométrique. -/
private theorem branche (hs : 1 ≤ s) (hM : 0 ≤ M) (h : Comparaison s d M f)
    (hm : max (260*s) (2*d+1) ≤ m) {i j k l : ℕ}
    (hi : m ≤ i) (hj : m ≤ j) (hk : m ≤ k) (hl : m ≤ l)
    (hx : m ≤ x) (t : ℕ) (ht : max (max i j) (max k l) ≤ x + t) :
    |f i j k l - f (min i x) (min j x) (min k x) (min l x)| ≤
      4 * cout s d M x / (1 - u s d m) := by
  have hu := sub_pos.mpr (u_lt_un hs ((le_max_right _ _).trans hm))
  induction t generalizing x with
  | zero =>
    rw [min_eq_left (show i ≤ x by omega), min_eq_left (show j ≤ x by omega),
        min_eq_left (show k ≤ x by omega), min_eq_left (show l ≤ x by omega), sub_self,
        abs_zero]
    exact div_nonneg (mul_nonneg (by norm_num) (cout_nonneg hM)) hu.le
  | succ t ih =>
    have hy := plafond_strict (d := d) (x := x) (by omega)
    have hsec : ∀ a : ℕ, m ≤ a → Section s d x (min a x) ∧
        Section s d x (min a (plafond d x)) ∧ Compatible x (min a (plafond d x)) (min a x) := by
      intro a ha
      unfold Section Compatible
      omega
    obtain ⟨hi₀, _, ci⟩ := hsec i hi
    obtain ⟨hj₀, hj₁, cj⟩ := hsec j hj
    obtain ⟨hk₀, hk₁, ck⟩ := hsec k hk
    obtain ⟨_, hl₁, cl⟩ := hsec l hl
    have hc := quatre hM h (hm.trans hx) hi₀ hj₁ hj₀ hk₁ hk₀ hl₁ ci cj ck cl
    have hb := ih (hx.trans hy.le) (by omega)
    refine (abs_sub_le _ _ _).trans ((add_le_add hb hc).trans ?_)
    calc
      _ ≤ _ := add_le_add_left
        (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left
          (rapport hs hM (by omega) hx) (by norm_num : (0 : ℝ) ≤ 4)) hu.le) _
      _ = _ := by field_simp; ring

/-- Deux tores quelconques. Le premier changement des quatre coordonnées
    coûte une seule fois le prix à m, la suite se paie sur les deux branches. -/
theorem deux_tores (hs : 1 ≤ s) (hM : 0 ≤ M) (h : Comparaison s d M f)
    (hm : max (260*s) (2*d+1) ≤ m) {i j k l i' j' k' l' : ℕ}
    (hi : m ≤ i) (hj : m ≤ j) (hk : m ≤ k) (hl : m ≤ l)
    (hi' : m ≤ i') (hj' : m ≤ j') (hk' : m ≤ k') (hl' : m ≤ l') :
    |f i j k l - f i' j' k' l'| ≤ borne s d M m := by
  have hy := plafond_strict (d := d) (x := m) (by omega)
  have hsec : ∀ a : ℕ, m ≤ a → Section s d m (min a (plafond d m)) := by
    intro a ha
    unfold Section
    omega
  have hcmp : ∀ a b : ℕ, m ≤ a → m ≤ b →
      Compatible m (min a (plafond d m)) (min b (plafond d m)) := by
    intro a b ha hb
    exact .inr ⟨le_min ha hy.le, le_min hb hy.le⟩
  have hc := quatre hM h hm (hsec _ hi') (hsec _ hj) (hsec _ hj')
    (hsec _ hk) (hsec _ hk') (hsec _ hl)
    (hcmp _ _ hi hi') (hcmp _ _ hj hj') (hcmp _ _ hk hk') (hcmp _ _ hl hl')
  have hb := branche hs hM h hm hi hj hk hl hy.le (max (max i j) (max k l)) (by omega)
  have hb' := branche hs hM h hm hi' hj' hk' hl' hy.le (max (max i' j') (max k' l')) (by omega)
  rw [abs_sub_comm] at hb'
  have hu := sub_pos.mpr (u_lt_un hs ((le_max_right _ _).trans hm))
  have hr := div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left
    (rapport (d := d) hs hM (by omega) (le_refl m)) (by norm_num : (0 : ℝ) ≤ 4)) hu.le
  refine (abs_sub_le _ _ _).trans ((add_le_add (hb.trans hr)
    ((abs_sub_le _ _ _).trans (add_le_add hc (hb'.trans hr)))).trans ?_)
  unfold cout borne
  exact le_of_eq (by field_simp; ring)

private theorem exp_tend_zero (h : 0 < mu s) (A B : ℝ) :
    Tendsto (fun n : ℕ => Real.exp (A - mu s * ((n : ℝ) - B))) atTop (𝓝 0) := by
  refine Real.tendsto_exp_atBot.comp (f := fun n : ℕ => A - mu s * ((n : ℝ) - B)) ?_
  refine tendsto_atBot.mpr fun b => ?_
  filter_upwards [tendsto_natCast_atTop_atTop.eventually
    (eventually_ge_atTop ((A-b) / mu s + B))] with n hn
  have hn' : (A-b) / mu s ≤ (n : ℝ) - B := by exact le_sub_iff_add_le.mpr hn
  linarith only [(div_le_iff₀ h).mp hn']

theorem borne_tend_zero (hs : 1 ≤ s) (d : ℕ) (M : ℝ) :
    Tendsto (borne s d M) atTop (𝓝 0) := by
  have ht := exp_tend_zero (mu_pos hs) (-(81/20)) d
  have hu : Tendsto (u s d) atTop (𝓝 0) := exp_tend_zero (mu_pos hs) 0 (2*d)
  have hc : Tendsto (fun _ : ℕ => (1 : ℝ)) atTop (𝓝 1) := tendsto_const_nhds
  have ha : Tendsto (fun _ : ℕ => 8 * M) atTop (𝓝 (8 * M)) := tendsto_const_nhds
  simpa only [mul_zero, zero_mul, zero_div] using!
    (((ha.mul ht).mul (hc.add hu)).div (hc.sub hu) (by norm_num))

/-- La suite des cubes donne un point limite. Tous les tores le rejoignent
    avec la même majoration explicite, sans perte de facteur deux. -/
theorem limite_periodique (hs : 1 ≤ s) (hM : 0 ≤ M) (h : Comparaison s d M f) :
    ∃ ν : ℝ, Converge f ν ∧ ∀ n₁ n₂ n₃ n₄ m : ℕ,
      max (260*s) (2*d+1) ≤ m → m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ →
      |f n₁ n₂ n₃ n₄ - ν| ≤ borne s d M m := by
  have petit : ∀ ε : ℝ, 0 < ε → ∃ m : ℕ, max (260*s) (2*d+1) ≤ m ∧ borne s d M m < ε := by
    intro ε hε
    exact ((eventually_ge_atTop (max (260*s) (2*d+1))).and
      ((tendsto_order.mp (borne_tend_zero hs d M)).2 ε hε)).exists
  have hc : CauchySeq (fun n : ℕ => f n n n n) := by
    refine Metric.cauchySeq_iff.mpr fun ε hε => ?_
    obtain ⟨m, hm, he⟩ := petit ε hε
    refine ⟨m, fun i hi j hj => ?_⟩
    rw [Real.dist_eq]
    exact lt_of_le_of_lt (deux_tores hs hM h hm hi hi hi hi hj hj hj hj) he
  obtain ⟨ν, hν⟩ := cauchySeq_tendsto_of_complete hc
  have hb : ∀ i j k l m : ℕ, max (260*s) (2*d+1) ≤ m → m ≤ i → m ≤ j → m ≤ k → m ≤ l →
      |f i j k l - ν| ≤ borne s d M m := by
    intro i j k l m hm hi hj hk hl
    have hcst : Tendsto (fun _ : ℕ => f i j k l) atTop (𝓝 (f i j k l)) := tendsto_const_nhds
    refine le_of_tendsto (hcst.sub hν).abs ?_
    filter_upwards [eventually_ge_atTop m] with n hn
    exact deux_tores hs hM h hm hi hj hk hl hn hn hn hn
  refine ⟨ν, ?_, hb⟩
  intro ε hε
  obtain ⟨m, hm, he⟩ := petit ε hε
  exact ⟨m, fun i j k l hi hj hk hl => (hb i j k l m hm hi hj hk hl).trans_lt he⟩

theorem limite_periodique_seule (hs : 1 ≤ s) (hM : 0 ≤ M) (h : Comparaison s d M f) :
    ∃ ν : ℝ, Converge f ν := by
  obtain ⟨ν, hν, _⟩ := limite_periodique hs hM h
  exact ⟨ν, hν⟩

end Limite4D
end


/- Part ProfilTrace -/

/-! Raccord à la table de Haar. Les données propres et le reste R sont
    construits ensemble pour garantir le même facteur de normalisation. -/
noncomputable section
namespace Limite4D
open ChaineHaar ChaineHaar.Haar NuitRectangles MeasureTheory
set_option autoImplicit false
set_option maxHeartbeats 1400000

def TracePropre (β : ℝ) (a b c : ℕ) (R : ℕ → ℝ) : Prop :=
  ∃ (φ : Rectangles.TrancheR a b c → ℝ) (e : ℝ), 0 < e ∧
    Noyau.EstPropre (mesTranche a b c) (noyauT β a b c) φ e ∧
    ∀ i : ℕ, 2 ≤ i → ZHaar β a b c i = e^i * (1 + R i)

/-- Reprise de ChaineHaar.Haar.profil_entier en gardant les témoins
    φ, e et la factorisation de la fonction de partition. -/
theorem profil_propre (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ) :
    ∃ R, TracePropre β a b c R ∧ AxeEntier.Profil (FHaar β a b c) R := by
  let μ := mesTranche a b c
  let k := noyauT β a b c
  letI : IsProbabilityMeasure μ := by dsimp [μ, mesTranche]; infer_instance
  have hk : Noyau.Borne k := noyauT_borne β a b c
  have hsym := noyauT_symm β a b c
  obtain ⟨φ, e, he⟩ := Noyau.existe_estPropre μ (k := k)
    (noyauT_continu β a b c) hsym (noyauT_pos β a b c)
  obtain ⟨hl, hp⟩ := Noyau.psd_residu μ hk hsym he (psd_noyauT β hβ a b c)
  let r := MassGap.KernelPower.rem k e φ
  have hr : Noyau.Borne r := (Noyau.rem_borne_symm μ hk hsym he).1
  have hsymr : ∀ x y, r x y = r y x := (Noyau.rem_borne_symm μ hk hsym he).2
  let R (i : ℕ) := Noyau.cyc μ r i / e^i
  have hn (i : ℕ) (hi : 2 ≤ i) : 0 ≤ R i :=
    div_nonneg (Noyau.cyc_nonneg_psd μ hr hsymr hp i hi) (pow_nonneg hl.le _)
  have hz (i : ℕ) (hi : 2 ≤ i) : ZHaar β a b c i = e^i * (1+R i) := by
    have hh := Noyau.cyc_retrait μ hk hsym he (i-1)
    rw [Nat.sub_add_cancel (by omega : 1 ≤ i)] at hh
    rw [ZHaar_cyc, hh, mul_add, mul_one]
    exact congrArg (fun x => e^i + x) (mul_div_cancel₀ _ (pow_pos hl i).ne').symm
  have hpair (i : ℕ) (hi : 1 ≤ i) :
      R (2*i) = Noyau.momentResiduel μ r e i := by
    unfold R Noyau.momentResiduel
    rw [Noyau.cyc_pair μ hr hsymr i hi]
  refine ⟨R, ⟨φ, e, hl, he, hz⟩, AxeEntier.intercaler hn ?_ ?_ ?_ ⟨Real.log e, ?_⟩⟩
  · intro i j m hi hj hm heq
    unfold R
    rw [div_pow, div_mul_div_comm, ← pow_add, heq, Nat.mul_comm 2 m, pow_mul]
    exact div_le_div_of_nonneg_right
      (Noyau.cyc_milieu μ hr hsymr hp i j m hi hj hm heq) (by positivity)
  · intro i hi
    have hf := Noyau.faitsPairs_of_estPropre_un μ hk hsym he
    have hcyc (j : ℕ) (hj : 1 ≤ j) :
        ZHaar β a b c (2*j) = Noyau.hs μ (Noyau.iter μ k (j-1)) :=
      (ZHaar_cyc β a b c (2*j)).trans (Noyau.cyc_pair μ hk hsym j hj)
    have h := (hf.2 i hi).2.1
    rw [← hcyc (i+1) (by omega), ← hcyc i hi, abs_of_pos hl,
        hz (2*(i+1)) (by omega), hz (2*i) (by omega),
        show 2*(i+1) = 2+2*i by omega, pow_add, ← mul_assoc] at h
    have hu := le_of_mul_le_mul_left h (show (0:ℝ) < e^2 * e^(2*i) by positivity)
    rw [show 2*(i+1) = 2+2*i by omega]
    linarith
  · intro i hi
    rw [hpair (2*i) (by omega), hpair i hi]
    exact Noyau.momentResiduel_double_le μ hr e hl i hi
  · intro i hi
    have h0 := hn i hi
    unfold FHaar
    rw [hz i hi, Real.log_mul (by positivity) (by positivity), Real.log_pow]


theorem boite_propre (β : ℝ) (hβ : 0 ≤ β) :
    ∃ R : Obs, NuitAxeEntier.Boite (FHaar β) R ∧ ∀ a b c, TracePropre β a b c (R a b c) := by
  choose r hr using profil_propre β hβ
  refine ⟨r, RaccordHaar.transfert_table ?_, fun a b c => (hr a b c).1⟩
  refine ⟨fun a b c => (hr a b c).2, ?_, FHaar_s34 β⟩
  intro a b c d
  rw [FHaar_s12 β a b c d, FHaar_s23 β b a c d]

/-- Coût d'une insertion d'étendue t dans une section inchangée.
    Le reste est celui de la table, valable aussi aux périodes impaires. -/
theorem trace_locale {F R : Obs} {s d x a b c t y : ℕ}
    (h : NuitAxeEntier.Boite F R) (hs : 1 ≤ s) (hC : CibleMultiple F s)
    (hx : max (260*s) (2*d+1) ≤ x)
    (ha : Section s d x a) (hb : Section s d x b) (hc : Section s d x c)
    (ht : t ≤ d) (hy : x ≤ y) :
    R a b c (y-t) < Real.exp (-(81/20) - mu s * ((x : ℝ) - d)) := by
  have hl := plafond_strict (d := d) (x := x) (by omega)
  have ht' := borne_trace h hs hC a b c (plafond d x) (y - t)
    (by rw [Nat.mul_comm]; exact ha.1) (by rw [Nat.mul_comm]; exact hb.1)
    (by rw [Nat.mul_comm]; exact hc.1) (by omega) (admissible ht hy)
  rw [lire, min_eq_left ha.2, min_eq_left hb.2, min_eq_left hc.2] at ht'
  refine ht'.trans_le (Real.exp_le_exp.mpr ?_)
  have hp : (0 : ℝ) < (plafond d x : ℝ) := by exact_mod_cast (show 0 < plafond d x by omega)
  have hs' : (0 : ℝ) < s := by exact_mod_cast (show 0 < s by omega)
  have hd : (x : ℝ) - d ≤ ((y - t : ℕ) : ℝ) := by
    rw [Nat.cast_sub (show t ≤ y by omega)]
    exact sub_le_sub (by exact_mod_cast hy) (by exact_mod_cast ht)
  have he : (x : ℝ) - d = (plafond d x : ℝ) / 2 := by
    rw [plafond, Nat.cast_mul, Nat.cast_sub (show d ≤ x by omega)]
    push_cast
    ring
  have hneg : -NuitRectangles.cout/(s:ℝ) - (81/10)/(plafond d x : ℝ) ≤ 0 := by
    unfold NuitRectangles.cout
    exact sub_nonpos.mpr (le_trans (div_nonpos_of_nonpos_of_nonneg (by norm_num) hs'.le)
      (by positivity))
  refine (mul_le_mul_of_nonpos_right hd hneg).trans_eq ?_
  rw [he]
  unfold mu NuitRectangles.cout
  field_simp
  ring

end Limite4D
end


/- Part Puissances -/

/-!
Les puissances décrivent de vrais noyaux intégraux. Pour n ≥ 2
la différence des puissances normalisées est positive sur chaque paire
de points, y compris si l'un des deux exposants est impair.
-/
noncomputable section
namespace Limite4D
open ChaineHaar ChaineHaar.Noyau NuitHaarTordu AubeFlux MeasureTheory
set_option autoImplicit false
set_option maxHeartbeats 1300000
variable {X : Type*} [MeasurableSpace X] {ν : Measure X} [IsProbabilityMeasure ν]
  {k : X → X → ℝ} {e : ℝ} {f g : X → ℝ}

structure Transfert (ν : Measure X) (k : X → X → ℝ) (e : ℝ) : Prop where
  borne : Borne k
  symm : ∀ x y, k x y = k y x
  nn : ∀ x y, 0 ≤ k x y
  psd : Positif ν k
  epos : 0 < e
  propre : ∃ φ, EstPropre ν k φ e

/-- Utilisé exclusivement à n ≥ 1. L'itéré d'indice zéro est déjà le noyau k. -/
def puissance (ν : Measure X) (k : X → X → ℝ) (n : ℕ) := iter ν k (n-1)

def ecart (ν : Measure X) (k : X → X → ℝ) (e : ℝ) (n m : ℕ) (x y : X) :=
  puissance ν k n x y / e^n - puissance ν k m x y / e^m

lemma mb_const (c : ℝ) : MB (fun _ : X => c) :=
  ⟨measurable_const, |c|, fun _ => le_rfl⟩

lemma mb_add (hf : MB f) (hg : MB g) : MB (fun x => f x + g x) := by
  obtain ⟨A,hA⟩ := hf.bd
  obtain ⟨B,hB⟩ := hg.bd
  exact ⟨hf.mes.add hg.mes, A+B,
    fun x => (abs_add_le _ _).trans (add_le_add (hA x) (hB x))⟩

lemma mb_carre (hf : MB f) : MB (fun x => f x ^ 2) := by simpa [sq] using hf.mul hf

lemma col (hk : Borne k) (x : X) : MB (fun z => k z x) :=
  MB.paire hk measurable_id measurable_const

lemma ligne (hk : Borne k) (x : X) : MB (k x) :=
  MB.paire hk measurable_const measurable_id

lemma diag (hk : Borne k) : MB (fun z => k z z) :=
  MB.paire hk measurable_id measurable_id

namespace Transfert

lemma bor (h : Transfert ν k e) (n : ℕ) : Borne (puissance ν k n) :=
  iterB ν h.borne (n-1)

lemma add (h : Transfert ν k e) {n m : ℕ} (hn : 1 ≤ n) (hm : 1 ≤ m) :
    puissance ν k (n+m) = conv ν (puissance ν k n) (puissance ν k m) := by
  unfold puissance
  rw [show n + m - 1 = n - 1 + (m - 1) + 1 by omega, iter_eq_kernelPower,
      iter_eq_kernelPower ν k (n-1), iter_eq_kernelPower ν k (m-1)]
  exact MassGap.KernelPower.iter_add (μ := ν) (bdd_of_borne h.borne) _ _

lemma succ (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) :
    puissance ν k (n+1) = conv ν k (puissance ν k n) := by
  rw [Nat.add_comm n 1, h.add le_rfl hn]
  rfl

lemma sym (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) (x y : X) :
    puissance ν k n x y = puissance ν k n y x := by
  induction n, hn using Nat.le_induction generalizing x y with
  | base => exact h.symm x y
  | succ n hn ih =>
    have h1 := congrFun (congrFun (h.succ hn) x) y
    have h2 := congrFun (congrFun (h.add hn le_rfl) y) x
    rw [h1,h2]
    change (∫ z, k x z * puissance ν k n z y ∂ν) =
      ∫ z, puissance ν k n y z * k z x ∂ν
    congr 1
    funext z
    rw [h.symm x z, ih z y, mul_comm]

lemma nonneg (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) (x y : X) :
    0 ≤ puissance ν k n x y := by
  induction n, hn using Nat.le_induction generalizing x y with
  | base => exact h.nn x y
  | succ n hn ih =>
    rw [h.succ hn]
    exact integral_nonneg fun z => mul_nonneg (h.nn x z) (ih z y)

lemma cycle (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) :
    cyc ν k n = ∫ x, puissance ν k n x x ∂ν := by
  simpa only [puissance, Nat.sub_add_cancel hn] using cyc_succ_diag ν h.borne (n-1)

lemma agit_succ (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) (hf : MB f) :
    agit ν (puissance ν k (n+1)) f = agit ν k (agit ν (puissance ν k n) f) := by
  have hc : Borne (fun x (_ : X) => f x) := by
    obtain ⟨C,hC⟩ := hf.bd
    exact ⟨hf.mes.comp measurable_fst,C,fun x _ => hC x⟩
  rw [h.succ hn]
  have ha := MassGap.KernelPower.conv_assoc (μ := ν) (bdd_of_borne h.borne)
    (bdd_of_borne (h.bor n)) (bdd_of_borne hc)
  funext x
  exact (congrFun (congrFun ha x) x).symm

lemma norme (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) (hf : MB f) :
    (∫ x, (agit ν (puissance ν k n) f x)^2 ∂ν) ≤ (e^n)^2 * ∫ x, f x ^ 2 ∂ν := by
  obtain ⟨φ, hφ⟩ := h.propre
  have hb := hφ.2.2.2.2.2
  induction n, hn using Nat.le_induction with
  | base =>
    rw [pow_one]
    exact hb f hf.mes hf.bd
  | succ n hn ih =>
    have ha := agit_mb (μ := ν) (h.bor n) hf
    rw [h.agit_succ hn hf, pow_succ e n, mul_comm (e^n), mul_pow, mul_assoc]
    exact (hb _ ha.mes ha.bd).trans (mul_le_mul_of_nonneg_left ih (sq_nonneg _))

lemma forme (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) (hf : MB f) :
    (∫ x, f x * agit ν (puissance ν k n) f x ∂ν) ≤ e^n * ∫ x, f x ^ 2 ∂ν := by
  have hg := agit_mb (μ := ν) (h.bor n) hf
  have ht := MassGap.KernelPower.sq_integral_mul_le
    ((mb_carre hf).int ν) ((mb_carre hg).int ν) ((hf.mul hg).int ν)
  have hn' : 0 ≤ ∫ x, f x ^ 2 ∂ν := integral_nonneg fun x => sq_nonneg _
  refine le_of_sq_le_sq (ht.trans ?_) (mul_nonneg (pow_nonneg h.epos.le n) hn')
  exact (mul_le_mul_of_nonneg_left (h.norme hn hf) hn').trans_eq (by ring)

end Transfert
end Limite4D
end


/- Part Ecart -/

noncomputable section
namespace Limite4D
open ChaineHaar ChaineHaar.Noyau NuitHaarTordu AubeFlux MeasureTheory
set_option autoImplicit false
set_option maxHeartbeats 1300000
variable {X : Type*} [MeasurableSpace X] {ν : Measure X} [IsProbabilityMeasure ν]
  {k : X → X → ℝ} {e : ℝ} {f g : X → ℝ}

private def paire (r : X → X → ℝ) (x y : X) (t : ℝ) (z : X) := t * r z x + r z y

private def quad (r : X → X → ℝ) (x y : X) (t : ℝ) :=
  r x x * (t * t) + (2 * r x y) * t + r y y

private lemma paire_mb (hk : Borne k) (x y : X) (t : ℝ) : MB (paire k x y t) :=
  mb_add ((mb_const t).mul (col hk x)) (col hk y)

private lemma gauche {g' : X → ℝ} (hf : MB f) (hg : MB g) (hg' : MB g') (t : ℝ) :
    (∫ z, (t * g z + g' z) * f z ∂ν) =
    t * (∫ z, g z * f z ∂ν) + ∫ z, g' z * f z ∂ν := by
  simp only [add_mul, mul_assoc]
  rw [integral_add (((hg.mul hf).int ν).const_mul t) ((hg'.mul hf).int ν), integral_const_mul]

private lemma droite {g' : X → ℝ} (hf : MB f) (hg : MB g) (hg' : MB g') (t : ℝ) :
    (∫ z, f z * (t * g z + g' z) ∂ν) =
    t * (∫ z, f z * g z ∂ν) + ∫ z, f z * g' z ∂ν := by
  simpa only [mul_comm (f _)] using gauche (ν := ν) hf hg hg' t

namespace Transfert

private lemma gram (h : Transfert ν k e) {n m : ℕ} (hn : 1 ≤ n) (hm : 1 ≤ m) (x y : X) :
    (∫ z, puissance ν k n z x * puissance ν k m z y ∂ν) = puissance ν k (n+m) x y := by
  rw [h.add hn hm, conv]
  congr 1
  funext z
  rw [h.sym hn z x]

private lemma produit (h : Transfert ν k e) {n m : ℕ} (hn : 1 ≤ n) (hm : 1 ≤ m)
    (x y : X) (t : ℝ) :
    (∫ z, paire (puissance ν k n) x y t z * paire (puissance ν k m) x y t z ∂ν) =
    quad (puissance ν k (n+m)) x y t := by
  have hn' := h.bor n
  have hm' := h.bor m
  rw [show (∫ z, paire (puissance ν k n) x y t z * paire (puissance ν k m) x y t z ∂ν) =
        _ from gauche (ν := ν) (paire_mb hm' x y t) (col hn' x) (col hn' y) t]
  unfold paire quad
  rw [droite (col hn' x) (col hm' x) (col hm' y), droite (col hn' y) (col hm' x) (col hm' y),
      h.gram hn hm x x, h.gram hn hm x y, h.gram hn hm y x, h.gram hn hm y y,
      h.sym (show 1 ≤ n + m by omega) y x]
  ring

private lemma image (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) (x y : X) (t : ℝ) :
    agit ν k (paire (puissance ν k n) x y t) = paire (puissance ν k (n+1)) x y t := by
  rw [h.succ hn]
  funext z
  exact droite (ligne h.borne z) (col (h.bor n) x) (col (h.bor n) y) t

private lemma pas_pair (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) (x y : X) (t : ℝ) :
    quad (puissance ν k (n+n+1)) x y t ≤ e * quad (puissance ν k (n+n)) x y t := by
  have ha := h.forme (show 1 ≤ 1 by decide) (paire_mb (h.bor n) x y t)
  change (∫ z, paire (puissance ν k n) x y t z *
    agit ν k (paire (puissance ν k n) x y t) z ∂ν) ≤ _ at ha
  rw [h.image hn, h.produit hn (show 1 ≤ n+1 by omega), pow_one] at ha
  rw [Nat.add_assoc, ← h.produit hn hn]
  simpa only [sq] using ha

private lemma pas_impair (h : Transfert ν k e) {n : ℕ} (hn : 1 ≤ n) (x y : X) (t : ℝ) :
    quad (puissance ν k (n+n+1+1)) x y t ≤ e * quad (puissance ν k (n+n+1)) x y t := by
  obtain ⟨φ,hφ⟩ := h.propre
  have hf := paire_mb (h.bor n) x y t
  let f := paire (puissance ν k n) x y t
  have ha : (∫ z, (agit ν k f z)^2 ∂ν) ≤ |e| * ∫ z, f z * agit ν k f z ∂ν :=
    psd_contraction ν h.borne h.symm hφ h.psd f hf.mes hf.bd
  unfold f at ha
  rw [h.image hn, h.produit hn (show 1 ≤ n+1 by omega), abs_of_pos h.epos] at ha
  rw [show n+n+1+1 = n+1+(n+1) by omega, show n+n+1 = n+(n+1) by omega,
      ← h.produit (by omega : 1 ≤ n+1) (by omega : 1 ≤ n+1)]
  simpa only [sq] using ha

private lemma pas (h : Transfert ν k e) {n : ℕ} (hn : 2 ≤ n) (x y : X) (t : ℝ) :
    quad (puissance ν k (n+1)) x y t ≤ e * quad (puissance ν k n) x y t := by
  have hi : 1 ≤ n/2 := by omega
  rcases (show n = n/2+n/2 ∨ n = n/2+n/2+1 by omega) with hh | hh
  · rw [hh]; exact h.pas_pair hi x y t
  · rw [hh]; exact h.pas_impair hi x y t

private lemma mono (h : Transfert ν k e) {n m : ℕ} (hn : 2 ≤ n) (hm : n ≤ m)
    (x y : X) (t : ℝ) :
    quad (puissance ν k m) x y t / e^m ≤ quad (puissance ν k n) x y t / e^n := by
  induction m, hm using Nat.le_induction with
  | base => exact le_rfl
  | succ m hm ih =>
    refine le_trans ?_ ih
    rw [pow_succ e m, mul_comm (e^m), div_mul_eq_div_div]
    exact div_le_div_of_nonneg_right ((div_le_iff₀ h.epos).mpr
      (by rw [mul_comm]; exact h.pas (hn.trans hm) x y t)) (pow_nonneg h.epos.le _)

/-- La différence est positive comme forme sur deux points quelconques.
    On n'impose aucun signe à sa valeur hors diagonale. -/
theorem ecart_quad (h : Transfert ν k e) {n m : ℕ} (hn : 2 ≤ n) (hm : n ≤ m) (x y : X) :
    ∀ t : ℝ, 0 ≤ ecart ν k e n m x x * (t * t) + (2 * ecart ν k e n m x y) * t +
      ecart ν k e n m y y := by
  intro t
  have hq := sub_nonneg.mpr (h.mono hn hm x y t)
  unfold quad at hq
  unfold ecart
  exact hq.trans_eq (by ring)

theorem ecart_nn (h : Transfert ν k e) {n m : ℕ} (hn : 2 ≤ n) (hm : n ≤ m) (x : X) :
    0 ≤ ecart ν k e n m x x := by
  simpa only [mul_zero, zero_add] using h.ecart_quad hn hm x x 0

theorem ecart_cs (h : Transfert ν k e) {n m : ℕ} (hn : 2 ≤ n) (hm : n ≤ m) (x y : X) :
    |ecart ν k e n m x y| ≤ Real.sqrt (ecart ν k e n m x x) *
      Real.sqrt (ecart ν k e n m y y) := by
  have hd := discrim_le_zero (h.ecart_quad hn hm x y)
  unfold discrim at hd
  refine le_of_sq_le_sq ?_ (by positivity)
  rw [sq_abs, mul_pow, Real.sq_sqrt (h.ecart_nn hn hm x), Real.sq_sqrt (h.ecart_nn hn hm y)]
  nlinarith only [hd]

end Transfert
end Limite4D
end


/- Part Dalle -/

/-!
Deux faces fixées dans la dalle de longueur t. Pour t = 0, A x x
est la valeur de l'observable sur l'unique tranche. Pour t > 0,
A contient les poids des deux faces et des tranches intérieures.
-/
noncomputable section
namespace Limite4D
open ChaineHaar ChaineHaar.Noyau NuitHaarTordu AubeFlux MeasureTheory
set_option autoImplicit false
set_option maxHeartbeats 1300000
variable {X : Type*} [MeasurableSpace X] {ν : Measure X} [IsProbabilityMeasure ν]
  {k A D E : X → X → ℝ} {e M : ℝ} {t : ℕ}

def insere (ν : Measure X) (t : ℕ) (A D : X → X → ℝ) :=
  if t = 0 then ∫ x, A x x * D x x ∂ν else ∫ x, conv ν A D x x ∂ν

def Domine (ν : Measure X) (k : X → X → ℝ) (M : ℝ) (t : ℕ) (A : X → X → ℝ) : Prop :=
  Borne A ∧ ∀ x y, |A x y| ≤ M * (if t = 0 then 1 else puissance ν k t x y)

/-- Représentation à section fixe. Le noyau inséré est indépendant
    de la longueur restante. Aucun contrôle spectral n'est inclus ici. -/
def Dalle (ν : Measure X) (k : X → X → ℝ) (M : ℝ) (d : ℕ) (g : ℕ → ℝ) : Prop :=
  ∃ t ≤ d, ∃ A, Domine ν k M t A ∧ ∀ y, t + 2 ≤ y →
    g y * cyc ν k y = insere ν t A (puissance ν k (y-t))

private lemma abs_mono {f g : X → ℝ} (hg : MB g) (h : ∀ x, |f x| ≤ M * g x) :
    |∫ x, f x ∂ν| ≤ M * ∫ x, g x ∂ν := by
  rw [← Real.norm_eq_abs, ← integral_const_mul]
  exact norm_integral_le_of_norm_le ((hg.int ν).const_mul M)
    (Filter.Eventually.of_forall fun x => by rw [Real.norm_eq_abs]; exact h x)

lemma insere_domine (h : Transfert ν k e) (hA : Domine ν k M t A)
    (hb : Borne E) (hd : ∀ x y, |D x y| ≤ E x y) :
    |insere ν t A D| ≤ M * (if t = 0 then ∫ x, E x x ∂ν
        else ∫ x, conv ν (puissance ν k t) E x x ∂ν) := by
  unfold insere
  split_ifs with ht
  · refine abs_mono (diag hb) fun x => ?_
    have ha := hA.2 x x
    rw [if_pos ht, mul_one] at ha
    rw [abs_mul]
    exact mul_le_mul ha (hd x x) (abs_nonneg _) ((abs_nonneg _).trans ha)
  · refine abs_mono (diag (arc_conv_borne_aux ν (h.bor t) hb)) fun x => ?_
    refine abs_mono ((ligne (h.bor t) x).mul (col hb x)) fun y => ?_
    have ha := hA.2 x y
    rw [if_neg ht] at ha
    rw [abs_mul, ← mul_assoc]
    exact mul_le_mul ha (hd y x) (abs_nonneg _) ((abs_nonneg _).trans ha)

private lemma integrale_diff {f g w : X → ℝ} (hf : MB f) (hg : MB g) (hw : MB w)
    (a b : ℝ) :
    (∫ x, w x * (f x / a - g x / b) ∂ν) =
    (∫ x, w x * f x ∂ν) / a - (∫ x, w x * g x ∂ν) / b := by
  simp only [mul_sub, ← mul_div_assoc]
  rw [integral_sub (((hw.mul hf).int ν).div_const a) (((hw.mul hg).int ν).div_const b),
      integral_div, integral_div]

lemma insere_diff (ν : Measure X) [IsProbabilityMeasure ν] (hA : Borne A)
    (hD : Borne D) (hE : Borne E) (a b : ℝ) (t : ℕ) :
    insere ν t A (fun x y => D x y / a - E x y / b) =
    insere ν t A D / a - insere ν t A E / b := by
  unfold insere
  split_ifs with ht
  · exact integrale_diff (diag hD) (diag hE) (diag hA) a b
  · have hh (x : X) : conv ν A (fun u v => D u v / a - E u v / b) x x =
        conv ν A D x x / a - conv ν A E x x / b :=
      integrale_diff (col hD x) (col hE x) (ligne hA x) a b
    simp only [hh]
    rw [integral_sub (((diag (arc_conv_borne_aux ν hA hD)).int ν).div_const a)
                      (((diag (arc_conv_borne_aux ν hA hE)).int ν).div_const b),
        integral_div, integral_div]

lemma insere_puissance (h : Transfert ν k e) (hA : Domine ν k M t A)
    {n : ℕ} (hn : 1 ≤ n) :
    |insere ν t A (puissance ν k n)| ≤ M * cyc ν k (t+n) := by
  refine (insere_domine h hA (h.bor n)
    (fun x y => le_of_eq (abs_of_nonneg (h.nonneg hn x y)))).trans_eq ?_
  rw [h.cycle (by omega : 1 ≤ t+n)]
  by_cases ht : t = 0
  · rw [if_pos ht, ht, zero_add]
  rw [if_neg ht, h.add (by omega : 1 ≤ t) hn]

lemma borne_produit {f : X → ℝ} (hf : MB f) :
    Borne (fun x y => f x * f y) := by
  obtain ⟨B,hB⟩ := hf.bd
  refine ⟨(hf.mes.comp measurable_fst).mul (hf.mes.comp measurable_snd), B*B, fun x y => ?_⟩
  rw [abs_mul]
  exact mul_le_mul (hB x) (hB y) (abs_nonneg _) ((abs_nonneg _).trans (hB x))

lemma insere_carre (h : Transfert ν k e) (hM : 0 ≤ M) (hA : Domine ν k M t A)
    {f : X → ℝ} (hf : MB f) (hd : ∀ x y, |D x y| ≤ f x * f y) :
    |insere ν t A D| ≤ M * (e^t * ∫ x, f x ^ 2 ∂ν) := by
  refine (insere_domine h hA (borne_produit hf) hd).trans
    (mul_le_mul_of_nonneg_left ?_ hM)
  split_ifs with ht
  · simp [ht, sq]
  have ht' : 1 ≤ t := by omega
  refine le_trans (le_of_eq ?_) (h.forme ht' hf)
  congr 1
  funext x
  unfold conv agit
  rw [← integral_const_mul]
  congr 1
  funext y
  ring

lemma ecart_racine (h : Transfert ν k e) (n m : ℕ) :
    MB (fun x => Real.sqrt (ecart ν k e n m x x)) := by
  have hd : MB (fun x => ecart ν k e n m x x) := by
    have hh := mb_add ((diag (h.bor n)).mul (mb_const (e^n)⁻¹))
      ((diag (h.bor m)).mul (mb_const (-(e^m)⁻¹)))
    simpa only [ecart, div_eq_mul_inv, sub_eq_add_neg, mul_neg] using hh
  obtain ⟨C,hC⟩ := hd.bd
  exact ⟨hd.mes.sqrt, Real.sqrt C, fun x => by
    rw [abs_of_nonneg (Real.sqrt_nonneg _)]
    exact Real.sqrt_le_sqrt ((le_abs_self _).trans (hC x))⟩

theorem insere_ecart (h : Transfert ν k e) (hM : 0 ≤ M) (hA : Domine ν k M t A)
    {n m : ℕ} (hn : 2 ≤ n) (hm : n ≤ m) :
    |insere ν t A (puissance ν k n) / e^n - insere ν t A (puissance ν k m) / e^m| ≤
      M * (e^t * (cyc ν k n / e^n - cyc ν k m / e^m)) := by
  rw [← insere_diff ν hA.1 (h.bor n) (h.bor m)]
  refine (insere_carre h hM hA (ecart_racine h n m) (h.ecart_cs hn hm)).trans_eq ?_
  simp only [Real.sq_sqrt (h.ecart_nn hn hm _)]
  rw [h.cycle (show 1 ≤ n by omega), h.cycle (show 1 ≤ m by omega)]
  unfold ecart
  rw [integral_sub (((diag (h.bor n)).int ν).div_const (e^n))
      (((diag (h.bor m)).int ν).div_const (e^m)), integral_div, integral_div]

end Limite4D
end


/- Part LimiteHaar -/

/-! Passage des insertions sur le noyau concret de Haar à une limite
    commune avec erreur explicite sur tous les tores. -/
noncomputable section
namespace Limite4D
open ChaineHaar ChaineHaar.Noyau ChaineHaar.Haar NuitHaarTordu AubeFlux MeasureTheory
open NuitRectangles
set_option autoImplicit false
set_option maxHeartbeats 1300000
variable {X : Type*} [MeasurableSpace X] {ν : Measure X} [IsProbabilityMeasure ν]
  {k A : X → X → ℝ} {e M : ℝ} {g R : ℕ → ℝ} {s d t y z : ℕ}

private lemma soustraction {f g a b c r M : ℝ}
    (hM : 0 ≤ M) (hb : 0 ≤ b) (hba : b ≤ a) (hac : a ≤ c) (hr : 0 ≤ r)
    (hg : |g| ≤ M) (h : |f * (1+a) - g * (1+b)| ≤ M * (c-r)) :
    |f - g| ≤ 2 * M * c := by
  have ha := hb.trans hba
  have ht : |g * (a-b)| ≤ M * c := by
    rw [abs_mul, abs_of_nonneg (sub_nonneg.mpr hba)]
    exact mul_le_mul hg (by linarith) (sub_nonneg.mpr hba) hM
  calc
    |f - g| ≤ |f - g| * (1+a) := le_mul_of_one_le_right (abs_nonneg _) (by linarith)
    _ = |(f * (1+a) - g * (1+b)) - g * (a-b)| := by
      rw [show f * (1+a) - g * (1+b) - g * (a-b) = (f-g) * (1+a) by ring,
        abs_mul, abs_of_nonneg (show 0 ≤ 1+a by linarith)]
    _ ≤ _ := abs_sub _ _
    _ ≤ _ := add_le_add h ht
    _ ≤ _ := by linarith [mul_nonneg hM hr]

private lemma division {e u v : ℝ} (he : 0 < e) (h : t ≤ y) :
    u * (e^y * v) / e^(y-t) = e^t * (u * v) := by
  have hpow : e ^ y = e^t * e^(y-t) := by rw [← pow_add, Nat.add_sub_of_le h]
  rw [hpow]
  field_simp

/-- Une seule section fixe, sans parité imposée. La soustraction porte
    sur les deux numérateurs avant toute majoration de leur module. -/
theorem comparaison_dalle (h : Transfert ν k e) (hM : 0 ≤ M)
    (hA : Domine ν k M t A)
    (hZ : ∀ i, 2 ≤ i → cyc ν k i = e^i * (1+R i))
    (hR : ∀ i, 2 ≤ i → 0 ≤ R i)
    (hmono : ∀ i j, 2 ≤ i → i ≤ j → R j ≤ R i)
    (hg : ∀ i, t+2 ≤ i → g i * cyc ν k i = insere ν t A (puissance ν k (i-t)))
    (hy : t+2 ≤ y) (hz : y ≤ z) :
    |g y - g z| ≤ 2 * M * R (y-t) := by
  have he := h.epos
  have hzy : t+2 ≤ z := by omega
  have hzz : 0 < cyc ν k z := by
    rw [hZ z (by omega)]
    have := hR z (by omega)
    positivity
  have hgz : |g z| ≤ M := by
    apply le_of_mul_le_mul_right _ hzz
    rw [← abs_of_pos hzz]
    rw [← abs_mul, hg z hzy]
    have ha := insere_puissance h hA (show 1 ≤ z-t by omega)
    rw [Nat.add_sub_of_le (by omega : t ≤ z)] at ha
    exact ha.trans (mul_le_mul_of_nonneg_left (le_abs_self _) hM)
  refine soustraction hM (hR z (by omega)) (hmono y z (by omega) hz)
    (hmono (y-t) y (by omega) (by omega)) (hR (z-t) (by omega)) hgz ?_
  have hdiff := insere_ecart h hM hA (show 2 ≤ y-t by omega) (show y-t ≤ z-t by omega)
  rw [← hg y hy, ← hg z hzy, hZ _ (by omega : 2 ≤ y), hZ _ (by omega : 2 ≤ z),
      hZ _ (by omega : 2 ≤ y-t), hZ _ (by omega : 2 ≤ z-t),
      division he (show t ≤ y by omega), division he (show t ≤ z by omega),
      mul_div_cancel_left₀ _ (pow_pos he (y-t)).ne',
      mul_div_cancel_left₀ _ (pow_pos he (z-t)).ne',
      ← mul_sub, abs_mul, abs_of_pos (pow_pos he t),
      add_sub_add_left_eq_sub, mul_left_comm M] at hdiff
  exact le_of_mul_le_mul_left hdiff (pow_pos he t)

variable {β : ℝ} {x a b c : ℕ} {f : Obs}

def DalleHaar (β : ℝ) (M : ℝ) (d a b c : ℕ) (g : ℕ → ℝ) : Prop :=
  Dalle (mesTranche a b c) (noyauT β a b c) M d g

/-- Les quatre découpages, sans permutation implicite des spectateurs. -/
def Locale (β : ℝ) (s d : ℕ) (M : ℝ) (f : Obs) : Prop :=
  ∀ a b c : ℕ, 260*s ≤ a → 260*s ≤ b → 260*s ≤ c →
    DalleHaar β M d a b c (fun y => f y a b c) ∧
    DalleHaar β M d a b c (fun y => f a y b c) ∧
    DalleHaar β M d a b c (fun y => f a b y c) ∧
    DalleHaar β M d a b c (fun y => f a b c y)

theorem axe_haar {S : Obs} (hβ : 0 ≤ β) (hs : 1 ≤ s) (hM : 0 ≤ M)
    (hC : CibleMultiple (FHaar β) s) (hS : NuitAxeEntier.Boite (FHaar β) S)
    (hT : TracePropre β a b c (S a b c))
    (hx : max (260*s) (2*d+1) ≤ x)
    (ha : Section s d x a) (hb : Section s d x b) (hc : Section s d x c)
    (hL : DalleHaar β M d a b c g) : UnAxe s d M x g := by
  intro y z hy hz
  obtain ⟨t,ht,A,hA,hg⟩ := hL
  obtain ⟨φ,e,he,hφ,hZ⟩ := hT
  have h : Transfert (mesTranche a b c) (noyauT β a b c) e :=
    ⟨noyauT_borne β a b c, noyauT_symm β a b c, fun r u => (noyauT_pos β a b c r u).le,
      psd_noyauT β hβ a b c, he, φ, hφ⟩
  have hZ' (i) (hi : 2 ≤ i) := (ZHaar_cyc β a b c i).symm.trans (hZ i hi)
  have hc' := hS.courbe a b c
  have hyt : t+2 ≤ y := by omega
  refine (comparaison_dalle h hM hA hZ' hc'.nn hc'.mono hg hyt hz).trans ?_
  exact mul_le_mul_of_nonneg_left (trace_locale hS hs hC hx ha hb hc ht hy).le (by positivity)

theorem comparaison_haar (hβ : 0 ≤ β) (hs : 1 ≤ s) (hM : 0 ≤ M)
    (hC : CibleMultiple (FHaar β) s) (hL : Locale β s d M f) :
    Comparaison s d M f := by
  obtain ⟨S,hS,hT⟩ := boite_propre β hβ
  intro x a b c hx ha hb hc
  obtain ⟨h₁,h₂,h₃,h₄⟩ := hL a b c ha.1 hb.1 hc.1
  have h : ∀ {g}, DalleHaar β M d a b c g → UnAxe s d M x g :=
    fun {_} => axe_haar hβ hs hM hC hS (hT a b c) hx ha hb hc
  exact ⟨h h₁, h h₂, h h₃, h h₄⟩

theorem limite_periodique_haar (hβ : 0 ≤ β) (hs : 1 ≤ s) (hM : 0 ≤ M)
    (hC : CibleMultiple (FHaar β) s) (hL : Locale β s d M f) :
    ∃ ν : ℝ, Converge f ν ∧ ∀ n₁ n₂ n₃ n₄ m : ℕ,
      max (260*s) (2*d+1) ≤ m → m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ →
      |f n₁ n₂ n₃ n₄ - ν| ≤ borne s d M m :=
  limite_periodique hs hM (comparaison_haar hβ hs hM hC hL)

end Limite4D
end



/- Part ExtensionCylindre -/

/- Part DecoupePi -/

/-! Découpages du produit fini en tête et en deux arcs. Les variables
    d'une tranche contiennent aussi ses liens temporels sortants. -/
noncomputable section
namespace Limite4D.Cylindre
open MeasureTheory NuitHaarTordu
set_option autoImplicit false
set_option maxHeartbeats 1300000
variable {X Y Z : Type*} [MeasurableSpace X] [MeasurableSpace Y] [MeasurableSpace Z]
  {n m : ℕ}

lemma mb_pull {f : X → ℝ} (hf : MB f) {g : Y → X} (hg : Measurable g) :
    MB (fun y => f (g y)) := by
  obtain ⟨B,hB⟩ := hf.bd
  exact ⟨hf.mes.comp hg,B,fun y => hB _⟩

lemma mb_prod {ι : Type*} [Fintype ι] {f : ι → X → ℝ} (hf : ∀ i, MB (f i)) :
    MB (fun x => ∏ i, f i x) := by
  classical
  suffices hh : ∀ s : Finset ι, MB (fun x => ∏ i ∈ s, f i x) from hh Finset.univ
  intro s
  induction s using Finset.induction_on with
  | empty => simpa only [Finset.prod_empty] using (mb_const (X := X) 1)
  | @insert i s hi ih =>
    simp only [Finset.prod_insert hi]
    exact (hf i).mul ih

lemma mb_int (ν : Measure Y) [IsProbabilityMeasure ν] {f : X → Y → ℝ}
    (hf : MB (Function.uncurry f)) : MB (fun x => ∫ y, f x y ∂ν) := by
  obtain ⟨B,hB⟩ := hf.bd
  refine ⟨(hf.mes.stronglyMeasurable.integral_prod_right' (ν := ν)).measurable,
    B,fun x => ?_⟩
  rw [← Real.norm_eq_abs]
  simpa only [probReal_univ, one_mul, mul_one] using
    norm_integral_le_of_norm_le_const (μ := ν) (f := f x) (C := B)
      (Filter.Eventually.of_forall fun y => by rw [Real.norm_eq_abs]; exact hB (x,y))

lemma swap (μ : Measure X) (ν : Measure Y) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    {f : X → Y → ℝ} (hf : MB (Function.uncurry f)) :
    (∫ x, ∫ y, f x y ∂ν ∂μ) = ∫ y, ∫ x, f x y ∂μ ∂ν :=
  integral_integral_swap (hf.int (μ.prod ν))

abbrev piN (μ : Measure X) (m : ℕ) := Measure.pi fun _ : Fin m => μ

def cons (x : X) (p : Fin m → X) : Fin (m+1) → X := @Fin.cons m (fun _ => X) x p
omit [MeasurableSpace X] in
@[simp] lemma debut (x : X) (p : Fin m → X) : cons x p 0 = x := by simp [cons]
omit [MeasurableSpace X] in
@[simp] lemma suite (x : X) (p : Fin m → X) (i : Fin m) : cons x p i.succ = p i := by
  simp [cons]

lemma cons_mes {x : Y → X} {p : Y → Fin m → X} (hx : Measurable x) (hp : Measurable p) :
    Measurable (fun y => cons (x y) (p y)) := by
  apply measurable_pi_lambda
  intro i
  refine Fin.cases ?_ (fun j => ?_) i
  · simpa only [debut] using hx
  · simpa only [suite] using! (measurable_pi_apply j).comp hp

lemma pi_cons (μ : Measure X) [IsProbabilityMeasure μ]
    {F : (Fin (m + 1) → X) → ℝ} (hF : MB F) :
    (∫ v, F v ∂piN μ (m+1)) = ∫ x, ∫ p, F (cons x p) ∂piN μ m ∂μ := by
  let G : X × (Fin m → X) → ℝ := fun q => F (cons q.1 q.2)
  have hG : MB G := mb_pull hF (cons_mes measurable_fst measurable_snd)
  have hp := measurePreserving_piFinSuccAbove (fun _ : Fin (m + 1) => μ) (0 : Fin (m + 1))
  refine Eq.trans ?_ (integral_prod G (hG.int (μ.prod (piN μ m))))
  rw [← hp.integral_comp' G]
  congr 1
  funext v
  change F v = F (cons (v 0) (fun i => v ((0 : Fin (m + 1)).succAbove i)))
  apply congrArg F
  funext i
  refine Fin.cases ?_ (fun t => ?_) i <;> simp

lemma append_mes {p : Y → Fin n → X} {q : Y → Fin m → X}
    (hp : Measurable p) (hq : Measurable q) :
    Measurable (fun y => Fin.append (p y) (q y)) := by
  apply measurable_pi_lambda
  intro i
  refine Fin.addCases (fun j => ?_) (fun j => ?_) i
  · simpa only [Fin.append_left] using! (measurable_pi_apply j).comp hp
  · simpa only [Fin.append_right] using! (measurable_pi_apply j).comp hq

lemma pi_append (μ : Measure X) [IsProbabilityMeasure μ]
    {F : (Fin (n+m) → X) → ℝ} (hF : MB F) :
    (∫ v, F v ∂piN μ (n+m)) =
      ∫ p, ∫ q, F (Fin.append p q) ∂piN μ m ∂piN μ n := by
  let G : (Fin n → X) × (Fin m → X) → ℝ := fun r => F (Fin.append r.1 r.2)
  have hG : MB G := mb_pull hF (append_mes measurable_fst measurable_snd)
  have h₁ := measurePreserving_piCongrLeft (fun _ : Fin (n+m) => μ)
    (finSumFinEquiv : Fin n ⊕ Fin m ≃ Fin (n+m))
  have h₂ := measurePreserving_sumPiEquivProdPi (fun _ : Fin n ⊕ Fin m => μ)
  refine Eq.trans ?_ (integral_prod G (hG.int ((piN μ n).prod (piN μ m))))
  rw [← h₁.integral_comp' F, ← h₂.integral_comp' G]
  congr 1
  funext v
  apply congrArg F
  funext i
  obtain ⟨j,rfl⟩ := (finSumFinEquiv : Fin n ⊕ Fin m ≃ Fin (n+m)).surjective i
  rw [MeasurableEquiv.coe_piCongrLeft, Equiv.piCongrLeft_apply_apply]
  cases j with
  | inl j =>
    change v (.inl j) = Fin.append (fun i => v (.inl i)) (fun i => v (.inr i)) (j.castAdd m)
    rw [Fin.append_left]
  | inr j =>
    change v (.inr j) = Fin.append (fun i => v (.inl i)) (fun i => v (.inr i)) (j.natAdd n)
    rw [Fin.append_right]

end Limite4D.Cylindre
end


/- Part ArcCylindre -/

noncomputable section
namespace Limite4D.Cylindre
open MeasureTheory NuitHaarTordu ChaineHaar.Noyau
set_option autoImplicit false
set_option maxHeartbeats 1300000
variable {X Y Z : Type*} {n m : ℕ}

abbrev Trajet (X Y : Type*) (n : ℕ) := Fin n → X × Y

def apres (p : Trajet X Y n) (z : X) (i : Fin n) :=
  if h : i.val + 1 < n then (p ⟨i.val + 1,h⟩).1 else z

def chemin (w : X × Y → X → ℝ) (p : Trajet X Y n) (z : X) :=
  ∏ i : Fin n, w (p i) (apres p z i)

def premier (p : Trajet X Y (n+1)) := (p 0).1

lemma chemin_seul (w : X × Y → X → ℝ) (x : X × Y) (p : Trajet X Y 0) (z : X) :
    chemin w (cons x p) z = w x z := by
  simp [chemin,apres]

lemma chemin_cons (w : X × Y → X → ℝ) (x : X × Y) (p : Trajet X Y (n+1)) (z : X) :
    chemin w (cons x p) z = w x (premier p) * chemin w p z := by
  unfold chemin
  rw [Fin.prod_univ_succ, debut]
  have h0 : apres (cons x p) z 0 = premier p := by
    unfold apres premier
    rw [dif_pos (by simp)]
    exact congrArg Prod.fst (suite x p 0)
  rw [h0]
  congr 1
  refine Finset.prod_congr rfl fun i _ => ?_
  rw [suite]
  congr 1
  unfold apres
  by_cases hi : i.val+1 < n+1
  · rw [dif_pos (show i.succ.val + 1 < n+1+1 from Nat.succ_lt_succ hi), dif_pos hi]
    exact congrArg Prod.fst (suite x p ⟨i.val+1,hi⟩)
  · rw [dif_neg (show ¬ i.succ.val + 1 < n+1+1 from fun h => hi (Nat.lt_of_succ_lt_succ h)), dif_neg hi]

lemma chemin_append (w : X × Y → X → ℝ) (p : Trajet X Y n) (q : Trajet X Y (m+1)) (z : X) :
    chemin w (Fin.append p q) z = chemin w p (premier q) * chemin w q z := by
  unfold chemin
  rw [Fin.prod_univ_add]
  congr 1
  · refine Finset.prod_congr rfl fun i _ => ?_
    rw [Fin.append_left]
    congr 1
    unfold apres premier
    rw [dif_pos (by simp; omega)]
    split_ifs with hi
    · exact congrArg Prod.fst (Fin.append_left p q (⟨i.val+1,hi⟩ : Fin n))
    · have he : (⟨(i.castAdd (m+1)).val+1, by simp; omega⟩ : Fin (n+(m+1))) =
          Fin.natAdd n (0 : Fin (m+1)) := by ext; simp; omega
      rw [he,Fin.append_right]
  · refine Finset.prod_congr rfl fun i _ => ?_
    rw [Fin.append_right]
    congr 1
    unfold apres
    by_cases hi : i.val+1 < m+1
    · rw [dif_pos (show (Fin.natAdd n i).val+1 < n+(m+1) by simp; omega), dif_pos hi]
      have he : (⟨(Fin.natAdd n i).val+1, by simp; omega⟩ : Fin (n+(m+1))) =
          Fin.natAdd n (⟨i.val+1,hi⟩ : Fin (m+1)) := by ext; simp; omega
      rw [he,Fin.append_right]
    · rw [dif_neg (show ¬ (Fin.natAdd n i).val+1 < n+(m+1) by simp; omega), dif_neg hi]

variable [MeasurableSpace X] [MeasurableSpace Y] [MeasurableSpace Z]
  {w : X × Y → X → ℝ}

lemma premier_mes {p : Z → Trajet X Y (n+1)} (hp : Measurable p) :
    Measurable (fun z => premier (p z)) := ((measurable_pi_apply 0).comp hp).fst

lemma chemin_mb {p : Z → Trajet X Y n} {x : Z → X}
    (hw : MB (Function.uncurry w)) (hp : Measurable p) (hx : Measurable x) :
    MB (fun z => chemin w (p z) (x z)) := by
  refine mb_prod (f := fun i z => w (p z i) (apres (p z) (x z) i)) fun i => ?_
  have hi : Measurable (fun z => apres (p z) (x z) i) := by
    unfold apres
    split_ifs with h
    · exact ((measurable_pi_apply ⟨i.val + 1,h⟩).comp hp).fst
    · exact hx
  exact mb_pull hw (((measurable_pi_apply i).comp hp).prodMk hi)

omit [MeasurableSpace X] [MeasurableSpace Y] in
lemma chemin_nn (hw : ∀ u v, 0 ≤ w u v) (p : Trajet X Y n) (z : X) : 0 ≤ chemin w p z :=
  Finset.prod_nonneg fun _ _ => hw _ _

abbrev Cyl (X Y : Type*) (t : ℕ) := Trajet X Y t → X → ℝ

def tranche (μ : Measure X) (ρ : Measure Y) (n : ℕ) :=
  ρ.prod (piN (μ.prod ρ) n)

instance (μ : Measure X) (ρ : Measure Y) [IsProbabilityMeasure μ] [IsProbabilityMeasure ρ]
    (n : ℕ) : IsProbabilityMeasure (tranche μ ρ n) := by
  unfold tranche
  infer_instance

abbrev IntArc (X Y : Type*) (n : ℕ) := Y × Trajet X Y n

def arc (x : X) (a : IntArc X Y n) : Trajet X Y (n+1) := cons (x,a.1) a.2

omit [MeasurableSpace X] [MeasurableSpace Y] in
@[simp] lemma premier_arc (x : X) (a : IntArc X Y n) : premier (arc x a) = x := by
  simp [premier,arc]

lemma arc_mes {x : Z → X} {p : Z → IntArc X Y n} (hx : Measurable x) (hp : Measurable p) :
    Measurable (fun z => arc (x z) (p z)) := cons_mes (hx.prodMk hp.fst) hp.snd

lemma pi_arc (μ : Measure X) (ρ : Measure Y) [IsProbabilityMeasure μ] [IsProbabilityMeasure ρ]
    {F : Trajet X Y (n+1) → ℝ} (hF : MB F) :
    (∫ p, F p ∂piN (μ.prod ρ) (n+1)) =
    ∫ x, ∫ a, F (arc x a) ∂tranche μ ρ n ∂μ := by
  rw [pi_cons _ hF]
  have hi : MB (fun u : X × Y => ∫ p, F (cons u p) ∂piN (μ.prod ρ) n) :=
    mb_int _ (f := fun u p => F (cons u p)) (mb_pull hF (cons_mes measurable_fst measurable_snd))
  rw [integral_prod _ (hi.int (μ.prod ρ))]
  congr 1
  funext x
  exact (integral_prod _ ((mb_pull hF (arc_mes (measurable_const (a := x)) measurable_id)).int
    (tranche μ ρ n))).symm
end Limite4D.Cylindre
end


/- Part PontCylindre -/

noncomputable section
namespace Limite4D.Cylindre
open MeasureTheory NuitHaarTordu ChaineHaar.Noyau
set_option autoImplicit false
set_option maxHeartbeats 1300000
variable {X Y Z : Type*} [MeasurableSpace X] [MeasurableSpace Y] [MeasurableSpace Z]
  {n m : ℕ} {M : ℝ} {μ : Measure X} {ρ : Measure Y}
  [IsProbabilityMeasure μ] [IsProbabilityMeasure ρ]
  {w : X × Y → X → ℝ} {k : X → X → ℝ}

/-- Un pas comporte une configuration spatiale et ses liens sortants. -/
structure Pas (ρ : Measure Y) (w : X × Y → X → ℝ) (k : X → X → ℝ) : Prop where
  mb : MB (Function.uncurry w)
  nn : ∀ u v, 0 ≤ w u v
  pas : ∀ x z, (∫ h, w (x,h) z ∂ρ) = k x z

lemma chemin_int (μ : Measure X) [IsProbabilityMeasure μ]
    (hw : Pas ρ w k) (n : ℕ) (x z : X) :
    (∫ p, chemin w (arc x p) z ∂tranche μ ρ n) = puissance μ k (n+1) x z := by
  induction n generalizing x with
  | zero =>
    have h₀ : MB (fun p : IntArc X Y 0 => chemin w (arc x p) z) :=
      chemin_mb hw.mb (arc_mes measurable_const measurable_id) measurable_const
    unfold tranche
    rw [integral_prod _ (h₀.int _)]
    simp only [arc,chemin_seul,integral_const,probReal_univ,one_smul]
    exact hw.pas x z
  | succ n ih =>
    have hc : MB (fun p : IntArc X Y (n+1) => chemin w (arc x p) z) :=
      chemin_mb hw.mb (arc_mes measurable_const measurable_id) measurable_const
    rw [tranche, integral_prod _ (hc.int _)]
    have h1 (h : Y) :
        (∫ p, chemin w (arc x (h,p)) z ∂piN (μ.prod ρ) (n+1)) =
        ∫ u, w (x,h) u * puissance μ k (n+1) u z ∂μ := by
      have hh : MB (fun p : Trajet X Y (n+1) => chemin w (arc x (h,p)) z) :=
        mb_pull hc (measurable_const.prodMk measurable_id)
      rw [pi_arc μ ρ hh]
      congr 1
      funext u
      rw [← ih u, ← integral_const_mul]
      congr 1
      funext p
      change chemin w (cons (x,h) (arc u p)) z = _
      rw [chemin_cons, premier_arc]
    have hk : MB (fun u => puissance μ k (n+1) u z) := by
      simp_rw [← ih]
      exact mb_int _ (f := fun u p => chemin w (arc u p) z)
        (chemin_mb hw.mb (arc_mes measurable_fst measurable_snd) measurable_const)
    have h2 : MB (fun b : Y × X => w (x,b.1) b.2 * puissance μ k (n+1) b.2 z) :=
      (mb_pull hw.mb ((measurable_const.prodMk measurable_fst).prodMk measurable_snd)).mul
        (mb_pull hk measurable_snd)
    simp_rw [h1]
    rw [swap ρ μ (f := fun h u => w (x,h) u * puissance μ k (n+1) u z) h2]
    simp_rw [integral_mul_const,hw.pas]
    rfl

variable {F : Cyl X Y (n+1)}

def noyau (μ : Measure X) (ρ : Measure Y) (w : X × Y → X → ℝ) (F : Cyl X Y (n+1))
    (x z : X) : ℝ :=
  ∫ p, F (arc x p) z * chemin w (arc x p) z ∂tranche μ ρ n

lemma noyau_domine (μ : Measure X) [IsProbabilityMeasure μ]
    (hw : Pas ρ w k) (hF : MB (Function.uncurry F)) (hM : ∀ p z, |F p z| ≤ M) :
    Domine μ k M (n+1) (noyau μ ρ w F) := by
  have hh : MB (Function.uncurry (noyau μ ρ w F)) := by
    refine mb_int (tranche μ ρ n)
      (f := fun q : X × X => fun p => F (arc q.1 p) q.2 * chemin w (arc q.1 p) q.2) ?_
    have ha : Measurable (fun b : (X × X) × IntArc X Y n => arc b.1.1 b.2) :=
      arc_mes measurable_fst.fst measurable_snd
    exact (mb_pull hF (ha.prodMk measurable_fst.snd)).mul
      (chemin_mb hw.mb ha measurable_fst.snd)
  refine ⟨⟨hh.mes, ?_⟩, ?_⟩
  · obtain ⟨B,hB⟩ := hh.bd
    exact ⟨B,fun x z => hB (x,z)⟩
  intro x z
  have hc : MB (fun p : IntArc X Y n => chemin w (arc x p) z) :=
    chemin_mb hw.mb (arc_mes measurable_const measurable_id) measurable_const
  rw [if_neg (Nat.succ_ne_zero _), ← chemin_int μ hw n x z, ← integral_const_mul, ← Real.norm_eq_abs]
  refine norm_integral_le_of_norm_le ((hc.int _).const_mul M) (Filter.Eventually.of_forall fun p => ?_)
  rw [Real.norm_eq_abs,abs_mul,abs_of_nonneg (chemin_nn hw.nn _ _)]
  exact mul_le_mul_of_nonneg_right (hM _ _) (chemin_nn hw.nn _ _)

end Limite4D.Cylindre
end


/- Part CycleCylindre -/

noncomputable section
namespace Limite4D.Cylindre
open MeasureTheory NuitHaarTordu ChaineHaar.Noyau
set_option autoImplicit false
set_option maxHeartbeats 1300000
variable {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
  {n m : ℕ} {M : ℝ} {μ : Measure X} {ρ : Measure Y}
  [IsProbabilityMeasure μ] [IsProbabilityMeasure ρ]
  {w : X × Y → X → ℝ} {k : X → X → ℝ}

lemma deux_arcs (μ : Measure X) (ρ : Measure Y) [IsProbabilityMeasure μ] [IsProbabilityMeasure ρ]
    {U : Trajet X Y (n+1) → Trajet X Y (m+1) → ℝ} (hU : MB (Function.uncurry U)) :
    (∫ p, ∫ q, U p q ∂piN (μ.prod ρ) (m+1) ∂piN (μ.prod ρ) (n+1)) =
      ∫ x, ∫ z, ∫ a, ∫ b, U (arc x a) (arc z b)
        ∂tranche μ ρ m ∂tranche μ ρ n ∂μ ∂μ := by
  rw [pi_arc μ ρ (mb_int _ (f := U) hU)]
  congr 1
  funext x
  have hh (a : IntArc X Y n) :
      (∫ q, U (arc x a) q ∂piN (μ.prod ρ) (m+1)) =
        ∫ z, ∫ b, U (arc x a) (arc z b) ∂tranche μ ρ m ∂μ :=
    pi_arc μ ρ (mb_pull hU (measurable_const.prodMk measurable_id))
  simp_rw [hh]
  refine swap (tranche μ ρ n) μ (f := fun a z =>
    ∫ b, U (arc x a) (arc z b) ∂tranche μ ρ m) ?_
  exact mb_int _ (f := fun p : IntArc X Y n × X => fun b => U (arc x p.1) (arc p.2 b))
    (mb_pull hU ((arc_mes measurable_const measurable_fst.fst).prodMk
      (arc_mes measurable_fst.snd measurable_snd)))

def cyclique (μ : Measure X) (ρ : Measure Y) (w : X × Y → X → ℝ)
    {r : ℕ} (G : Trajet X Y (r+1) → ℝ) :=
  ∫ p, G p * chemin w p (premier p) ∂piN (μ.prod ρ) (r+1)

theorem cycle_insere (μ : Measure X) [IsProbabilityMeasure μ] (hw : Pas ρ w k)
    {F : Cyl X Y (n+1)}
    {G : Trajet X Y (n+1+(m+1)) → ℝ} (hG : MB G)
    (hloc : ∀ p : Trajet X Y (n+1), ∀ q : Trajet X Y (m+1),
      G (Fin.append p q) = F p (premier q)) :
    cyclique μ ρ w G =
      insere μ (n+1) (noyau μ ρ w F) (puissance μ k (m+1)) := by
  let H := fun v => G v * chemin w v (premier v)
  have hH : MB H := hG.mul (chemin_mb hw.mb measurable_id (premier_mes measurable_id))
  have hpq : MB (fun r : Trajet X Y (n+1) × Trajet X Y (m+1) =>
      H (Fin.append r.1 r.2)) := mb_pull hH (append_mes measurable_fst measurable_snd)
  unfold cyclique
  refine (pi_append (μ.prod ρ) (n := n+1) (m := m+1) hH).trans ?_
  rw [
    deux_arcs μ ρ (U := fun p q => H (Fin.append p q)) hpq,
    insere, if_neg (Nat.succ_ne_zero _)]
  congr 1
  funext x
  unfold conv
  congr 1
  funext z
  rw [noyau, ← chemin_int μ hw m z x, ← integral_mul_const]
  congr 1
  funext a
  rw [← integral_const_mul]
  congr 1
  funext b
  have hp : premier (n := n+1+m) (Fin.append (m := n+1) (n := m+1) (arc (n := n) x a) (arc (n := m) z b)) = x := by
    change (Fin.append (m := n+1) (n := m+1) (arc x a) (arc z b) ((0 : Fin (n+1)).castAdd (m+1))).1 = x
    rw [Fin.append_left]
    exact premier_arc x a
  unfold H
  rw [hloc, hp, chemin_append, premier_arc, mul_assoc]

theorem cycle_tranche (μ : Measure X) [IsProbabilityMeasure μ] (hw : Pas ρ w k)
    {G : Trajet X Y (m+1) → ℝ} (hG : MB G) {f : X → ℝ}
    (hloc : ∀ p, G p = f (premier p)) :
    cyclique μ ρ w G =
      insere μ 0 (fun x _ => f x) (puissance μ k (m+1)) := by
  unfold cyclique
  refine (pi_arc μ ρ (hG.mul (chemin_mb hw.mb measurable_id (premier_mes measurable_id)))).trans ?_
  rw [
    insere, if_pos rfl]
  congr 1
  funext x
  simp only [id_eq,hloc,premier_arc,integral_const_mul,chemin_int μ hw]

end Limite4D.Cylindre
end


/- Part CycleHaar -/

/-! Reconstruction d'une intégrale pondérée sur le produit de Haar en
    conservant les liens temporels dans les variables du cycle. -/
noncomputable section
namespace Limite4D.Cylindre
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 1500000

abbrev Temps (a b c : ℕ) := Site3 a b c → Gg
abbrev Local (a b c t : ℕ) := Cyl (Etat a b c) (Temps a b c) t
abbrev Chemin (a b c n : ℕ) := Trajet (Etat a b c) (Temps a b c) n
/- NOTE (mean values). `Champ a b c n` is the set of link fields of the periodic box a × b × c × n, `mesChamp` the product Haar measure on it, and `moyenne β A` the
mean value of A for the Wilson measure: the integral of A times the weight, divided by Z. -/
abbrev Champ (a b c n : ℕ) := Config4 Gg a b c n
abbrev mesTemps (a b c : ℕ) := Measure.pi (fun _ : Site3 a b c => haarSU2)
abbrev mesChamp (a b c n : ℕ) := Measure.pi (fun _ : Lien4 a b c n => haarSU2)

variable {a b c n : ℕ}

def spatial (β : ℝ) (x : Etat a b c) :=
  TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) x

def temporel (β : ℝ) (x : Etat a b c) (h : Temps a b c) (y : Etat a b c) :=
  TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) x h y

def poidsPas (β : ℝ) (p : Etat a b c × Temps a b c) (y : Etat a b c) : ℝ :=
  Real.sqrt (spatial β p.1) * temporel β p.1 p.2 y * Real.sqrt (spatial β y)

def champ (p : Chemin a b c n) : Champ a b c n := configDe (fun i => (p i).1) (fun i => (p i).2)

def numerateur (β : ℝ) (A : Champ a b c n → ℝ) : ℝ :=
  ∫ U, A U * poids4 (WilsonQuat.wilsonW β) a b c n U ∂mesChamp a b c n

def moyenne (β : ℝ) (A : Champ a b c n → ℝ) : ℝ :=
  numerateur β A / ZHaar β a b c n

theorem pas_haar (β : ℝ) (a b c : ℕ) :
    Pas (mesTemps a b c) (poidsPas β) (noyauT β a b c) := by
  constructor
  · have hs : Continuous (spatial (a := a) (b := b) (c := c) β) := continuous_poidsGen (pas3 a b c) β
    have hc : Continuous (Function.uncurry (poidsPas (a := a) (b := b) (c := c) β)) :=
      ((Real.continuous_sqrt.comp (hs.comp continuous_fst.fst)).mul
        (tw_cyc_continuous_temporal β a b c continuous_fst.fst continuous_fst.snd
          continuous_snd)).mul (Real.continuous_sqrt.comp (hs.comp continuous_snd))
    obtain ⟨B,hB⟩ := (isCompact_range hc.norm).bddAbove
    exact ⟨hc.measurable,B,fun p => by rw [← Real.norm_eq_abs]; exact hB (Set.mem_range_self p)⟩
  · intro p z
    have ht : 0 ≤ temporel β p.1 p.2 z := by
      unfold temporel TransfertFini.temporal WilsonQuat.wilsonW
      exact Finset.prod_nonneg fun _ _ => (Real.exp_pos _).le
    exact mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) ht) (Real.sqrt_nonneg _)
  · intro x z
    dsimp only [poidsPas, noyauT]
    rw [integral_mul_const, integral_const_mul]
    rfl

theorem champ_mp (a b c n : ℕ) :
    MeasurePreserving champ (piN ((mesTranche a b c).prod (mesTemps a b c)) n) (mesChamp a b c n) :=
  (measurePreserving_configDe a b c n).comp
    (measurePreserving_arrowProdEquivProdArrow _ _ (Fin n) (fun _ => mesTranche a b c)
      (fun _ => mesTemps a b c))

lemma apres_cercle (p : Chemin a b c (n+1)) (i : Fin (n+1)) :
    apres p (premier p) i = (p (suivant i)).1 := by
  unfold apres premier
  split_ifs with h
  · have hi : suivant i = ⟨i.val + 1,h⟩ := Fin.ext (Nat.mod_eq_of_lt h)
    rw [hi]
  · have hi : suivant i = 0 := by
      apply Fin.ext
      change (i.val+1) % (n+1) = 0
      rw [show i.val+1 = n+1 by omega, Nat.mod_self]
    rw [hi]

private lemma suivant_rotation {m : ℕ} (i : Fin m) : suivant i = finRotate m i := by
  cases m with
  | zero => exact Fin.elim0 i
  | succ m =>
    rw [finRotate_apply]
    apply Fin.ext
    change (i.val + 1) % (m+1) = (i.val + 1 % (m+1)) % (m+1)
    rw [Nat.add_mod_mod]

lemma poids_cycle (β : ℝ) (p : Chemin a b c (n+1)) :
    poids4 (WilsonQuat.wilsonW β) a b c (n+1) (champ p) =
      chemin (poidsPas β) p (premier p) := by
  let s := fun i => Real.sqrt (spatial β (p i).1)
  have he (i) : spatial β (p i).1 = s i * s i := by
    refine (Real.mul_self_sqrt ?_).symm
    unfold spatial TransfertFini.spatial WilsonQuat.wilsonW
    exact Finset.prod_nonneg fun _ _ => (Real.exp_pos _).le
  have hr : (∏ i, s (suivant i)) = ∏ i, s i := by
    simp_rw [suivant_rotation]
    exact Equiv.prod_comp (finRotate (n+1)) s
  rw [champ,Geo.poids4_decode]
  change (∏ i, spatial β (p i).1 * temporel β (p i).1 (p i).2 (p (suivant i)).1) = _
  unfold chemin poidsPas
  simp only [apres_cercle]
  change _ = ∏ i, s i * temporel β (p i).1 (p i).2 (p (suivant i)).1 * s (suivant i)
  simp only [he,Finset.prod_mul_distrib,hr]
  ac_rfl

theorem numerateur_cycle (β : ℝ) {A : Champ a b c (n+1) → ℝ} (hA : Measurable A) :
    numerateur β A =
      cyclique (mesTranche a b c) (mesTemps a b c) (poidsPas β) (fun p => A (champ p)) := by
  let W := poids4 (WilsonQuat.wilsonW β) a b c (n+1)
  have hw : Continuous W := continuous_poidsGen (pas4 a b c (n+1)) β
  have hp := champ_mp a b c (n+1)
  change (∫ U, A U * W U ∂mesChamp a b c (n+1)) = _
  rw [← hp.map_eq]
  refine (integral_map (f := fun U => A U * W U) hp.measurable.aemeasurable
    (hA.mul hw.measurable).aestronglyMeasurable).trans ?_
  unfold cyclique
  congr 1
  funext p
  rw [show W (champ p) = _ from poids_cycle β p]

end Limite4D.Cylindre
end


/- Part LimiteCylindre -/

/-!
Les hypothèses géométriques ne portent que sur des fonctions de
configurations et leurs restrictions, avant toute intégration.
-/
noncomputable section
namespace Limite4D.Cylindre
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 1500000

variable {a b c d s n : ℕ} {β M : ℝ} {g : ℕ → ℝ} {f : Obs}

/-- Une mesure du réseau avec l'observable sur une seule tranche spatiale. -/
def SurTranche (β M : ℝ) (a b c : ℕ) (g : ℕ → ℝ) : Prop :=
  ∃ F : Etat a b c → ℝ, MB F ∧ (∀ x, |F x| ≤ M) ∧
    ∀ m : ℕ, 1 ≤ m → ∃ A : Champ a b c (m+1) → ℝ,
      MB A ∧ g (m+1) = moyenne β A ∧ ∀ p, A (champ p) = F (premier p)

/-- Une fenêtre de t = n+1 pas, avec les liens temporels sortants en
    chaque tranche sauf la dernière. La même F fonctionne pour tout m. -/
def SurArc (β M : ℝ) (d a b c : ℕ) (g : ℕ → ℝ) : Prop :=
  ∃ n : ℕ, n+1 ≤ d ∧ ∃ F : Local a b c (n+1), MB (Function.uncurry F) ∧
    (∀ p z, |F p z| ≤ M) ∧
    ∀ m : ℕ, 1 ≤ m → ∃ A : Champ a b c (n+1+(m+1)) → ℝ,
      MB A ∧ g (n+1+(m+1)) = moyenne β A ∧
      ∀ p : Chemin a b c (n+1), ∀ q : Chemin a b c (m+1),
        A (champ (Fin.append p q)) = F p (premier q)

def Fenetre (β M : ℝ) (d a b c : ℕ) (g : ℕ → ℝ) : Prop :=
  SurTranche β M a b c g ∨ SurArc β M d a b c g

def Cylindrique (β M : ℝ) (s d : ℕ) (f : Obs) : Prop :=
  ∀ a b c : ℕ, 260*s ≤ a → 260*s ≤ b → 260*s ≤ c →
    Fenetre β M d a b c (fun y => f y a b c) ∧
    Fenetre β M d a b c (fun y => f a y b c) ∧
    Fenetre β M d a b c (fun y => f a b y c) ∧
    Fenetre β M d a b c (fun y => f a b c y)

lemma moyenne_cycle (β : ℝ) {A : Champ a b c (n+1) → ℝ} (hA : MB A) :
    moyenne β A * cyc (mesTranche a b c) (noyauT β a b c) (n+1) =
      cyclique (mesTranche a b c) (mesTemps a b c) (poidsPas β) (fun p => A (champ p)) := by
  rw [← ZHaar_cyc β a b c (n+1), moyenne, div_mul_cancel₀ _ (ZHaar_pos _ _ _ _ _).ne']
  exact numerateur_cycle β hA.mes

theorem fenetre_dalle (h : Fenetre β M d a b c g) : DalleHaar β M d a b c g := by
  have hw := pas_haar β a b c
  rcases h with ⟨F,hF,hM,hloc⟩ | ⟨n,hn,F,hF,hM,hloc⟩
  · refine ⟨0, Nat.zero_le _, fun x _ => F x, ?_, ?_⟩
    · exact ⟨⟨hF.mes.comp measurable_fst, M, fun x _ => hM x⟩,
        fun x _ => by simpa using hM x⟩
    intro y hy
    obtain ⟨m,rfl⟩ : ∃ m : ℕ, y = m+1 := ⟨y-1,by omega⟩
    obtain ⟨A,hA,hg,he⟩ := hloc m (by omega)
    rw [hg,Nat.sub_zero,moyenne_cycle β hA]
    exact cycle_tranche (mesTranche a b c) hw (mb_pull hA (champ_mp _ _ _ _).measurable) he
  · refine ⟨n+1,hn,noyau (mesTranche a b c) (mesTemps a b c) (poidsPas β) F,
      noyau_domine _ hw hF hM,?_⟩
    intro y hy
    obtain ⟨m,rfl⟩ : ∃ m : ℕ, y = n+1+(m+1) := ⟨y-(n+1)-1,by omega⟩
    obtain ⟨A,hA,hg,he⟩ := hloc m (by omega)
    rw [hg, Nat.add_sub_cancel_left]
    refine (moyenne_cycle β hA).trans ?_
    exact cycle_insere (mesTranche a b c) hw (n := n) (m := m)
      (mb_pull hA (champ_mp _ _ _ _).measurable) he

theorem locale (h : Cylindrique β M s d f) : Locale β s d M f := by
  intro a b c ha hb hc
  obtain ⟨h₁,h₂,h₃,h₄⟩ := h a b c ha hb hc
  exact ⟨fenetre_dalle h₁,fenetre_dalle h₂,fenetre_dalle h₃,fenetre_dalle h₄⟩

theorem limite_periodique_cylindre (hβ : 0 ≤ β) (hs : 1 ≤ s) (hM : 0 ≤ M)
    (hC : NuitRectangles.CibleMultiple (FHaar β) s) (h : Cylindrique β M s d f) :
    ∃ ν : ℝ, Converge f ν ∧ ∀ n₁ n₂ n₃ n₄ m : ℕ,
      max (260*s) (2*d+1) ≤ m → m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ →
      |f n₁ n₂ n₃ n₄ - ν| ≤ borne s d M m :=
  limite_periodique_haar hβ hs hM hC (locale h)

end Limite4D.Cylindre
end


/- Part SupportLiens -/

/-! Une famille finie de liens d'un cube, avec leur extrémité d'arrivée.
    Les coordonnées sont projetées modulo les périodes du tore. -/
noncomputable section
namespace Limite4D.Cylindre
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 1500000

/- NOTE (local functions). `Support I d` is a family, indexed by I, of links contained in the cube [0,d]⁴, end points included. `S.extrait U` reads the field U on
these links (coordinates are taken modulo the periods), and `moyenneLocale β S F` is the mean value of F(S.extrait U), as a function of the four sides. -/
structure Support (I : Type*) (d : ℕ) where
  x : I → Fin (d+1)
  y : I → Fin (d+1)
  z : I → Fin (d+1)
  t : I → Fin (d+1)
  axe : I → Fin 4
  hx : ∀ i, axe i = 0 → (x i).val < d
  hy : ∀ i, axe i = 1 → (y i).val < d
  hz : ∀ i, axe i = 2 → (z i).val < d
  ht : ∀ i, axe i = 3 → (t i).val < d

variable {I : Type*} {d a b c n : ℕ} {β M : ℝ} {F : (I → Gg) → ℝ}

def Support.s12 (S : Support I d) : Support I d :=
  ⟨S.y,S.x,S.z,S.t,fun i => Equiv.swap 0 1 (S.axe i),
    fun i h => S.hy i (by
      have e := congrArg (Equiv.swap (0:Fin 4) 1) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide)),
    fun i h => S.hx i (by
      have e := congrArg (Equiv.swap (0:Fin 4) 1) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide)),
    fun i h => S.hz i (by
      have e := congrArg (Equiv.swap (0:Fin 4) 1) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide)),
    fun i h => S.ht i (by
      have e := congrArg (Equiv.swap (0:Fin 4) 1) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide))⟩

def Support.s23 (S : Support I d) : Support I d :=
  ⟨S.x,S.z,S.y,S.t,fun i => Equiv.swap 1 2 (S.axe i),
    fun i h => S.hx i (by
      have e := congrArg (Equiv.swap (1:Fin 4) 2) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide)),
    fun i h => S.hz i (by
      have e := congrArg (Equiv.swap (1:Fin 4) 2) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide)),
    fun i h => S.hy i (by
      have e := congrArg (Equiv.swap (1:Fin 4) 2) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide)),
    fun i h => S.ht i (by
      have e := congrArg (Equiv.swap (1:Fin 4) 2) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide))⟩

def Support.s34 (S : Support I d) : Support I d :=
  ⟨S.x,S.y,S.t,S.z,fun i => Equiv.swap 2 3 (S.axe i),
    fun i h => S.hx i (by
      have e := congrArg (Equiv.swap (2:Fin 4) 3) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide)),
    fun i h => S.hy i (by
      have e := congrArg (Equiv.swap (2:Fin 4) 3) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide)),
    fun i h => S.ht i (by
      have e := congrArg (Equiv.swap (2:Fin 4) 3) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide)),
    fun i h => S.hz i (by
      have e := congrArg (Equiv.swap (2:Fin 4) 3) h
      rw [Equiv.swap_apply_self] at e
      exact e.trans (by decide))⟩

def place (n : ℕ) (hn : 0 < n) (x : ℕ) : Fin n := ⟨x%n,Nat.mod_lt _ hn⟩

def Support.extrait (S : Support I d) (U : Champ a b c n) (i : I) : Gg :=
  if h : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < n then
    U ((place a h.1 (S.x i).val, place b h.2.1 (S.y i).val,
        place c h.2.2.1 (S.z i).val, place n h.2.2.2 (S.t i).val), S.axe i)
  else 1

def moyenneLocale (β : ℝ) (S : Support I d) (F : (I → Gg) → ℝ) : Obs :=
  fun a b c n => moyenne β (fun U : Champ a b c n => F (S.extrait U))

lemma Support.extrait_mes (S : Support I d) (a b c n : ℕ) :
    Measurable (fun U : Champ a b c n => S.extrait U) := by
  apply measurable_pi_lambda
  intro i
  unfold extrait
  split_ifs
  · exact measurable_pi_apply _
  · exact measurable_const

lemma moyenne_perm {u v w l : ℕ} (β : ℝ)
    (σ : Fin 4 ≃ Fin 4) (s : Site4 a b c n ≃ Site4 u v w l)
    (hs : ∀ x i, s (pas4 a b c n x i) = pas4 u v w l (s x) (σ i))
    {A : Champ a b c n → ℝ} {B : Champ u v w l → ℝ}
    (h : ∀ U, A U = B (configMap σ s U)) :
    moyenne β A = moyenne β B := by
  let e : Champ a b c n ≃ᵐ Champ u v w l :=
    MeasurableEquiv.arrowCongr' (s.prodCongr σ) (MeasurableEquiv.refl Gg)
  have he : MeasurePreserving e (mesChamp a b c n) (mesChamp u v w l) := by
    unfold e mesChamp
    apply measurePreserving_arrowCongr'
    intro _
    exact MeasurePreserving.id _
  unfold moyenne
  have hz : ZHaar β a b c n = ZHaar β u v w l :=
    integral_poidsGen_perm _ _ σ s hs β
  rw [hz]
  congr 1
  unfold numerateur
  refine Eq.trans ?_ (he.integral_comp' (fun U => B U * poids4 (WilsonQuat.wilsonW β) u v w l U))
  congr 1
  funext U
  exact congrArg₂ (· * ·) (h U) (Geo.poidsGen_configMap σ s _ _ hs _ (wilsonW_inv_SU2 β) U)

lemma moyenne_s12 (β : ℝ) (S : Support I d) (F : (I → Gg) → ℝ) (a b c n : ℕ) :
    moyenneLocale β S F a b c n = moyenneLocale β S.s12 F b a c n := by
  refine moyenne_perm β _ _ (pas4_site12 a b c n) ?_
  intro U
  apply congrArg F
  funext i
  unfold Support.extrait
  split_ifs with h h' h'
  · simp only [Support.s12,configMap,site12,Equiv.symm_apply_apply] <;> rfl
  · omega
  · omega
  · rfl

lemma moyenne_s23 (β : ℝ) (S : Support I d) (F : (I → Gg) → ℝ) (a b c n : ℕ) :
    moyenneLocale β S F a b c n = moyenneLocale β S.s23 F a c b n := by
  refine moyenne_perm β _ _ (pas4_site23 a b c n) ?_
  intro U
  apply congrArg F
  funext i
  unfold Support.extrait
  split_ifs with h h' h'
  · simp only [Support.s23,configMap,site23,Equiv.symm_apply_apply] <;> rfl
  · omega
  · omega
  · rfl

lemma moyenne_s34 (β : ℝ) (S : Support I d) (F : (I → Gg) → ℝ) (a b c n : ℕ) :
    moyenneLocale β S F a b c n = moyenneLocale β S.s34 F a b n c := by
  refine moyenne_perm β _ _ (pas4_site34 a b c n) ?_
  intro U
  apply congrArg F
  funext i
  unfold Support.extrait
  split_ifs with h h' h'
  · simp only [Support.s34,configMap,site34,Equiv.symm_apply_apply] <;> rfl
  · omega
  · omega
  · rfl

end Limite4D.Cylindre
end


/- Part LimiteLiens -/

/-! Localité dans le cube des sommets [0,d]^4. Le lien sortant de
    la dernière face ne figure jamais dans une telle insertion. -/
noncomputable section
namespace Limite4D.Cylindre
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 1500000
variable {I : Type*} {d a b c n m s : ℕ} {β M : ℝ} {F : (I → Gg) → ℝ}

def Support.debut (S : Support I d) (p : Chemin a b c d) (z : Etat a b c) : I → Gg :=
  S.extrait (champ (Fin.append p (fun _ : Fin 1 => (z,1))))

lemma Support.debut_mes (S : Support I d) (a b c : ℕ) :
    Measurable (fun u : Chemin a b c d × Etat a b c => S.debut u.1 u.2) := by
  have hh : Measurable (fun u : Chemin a b c d × Etat a b c => fun _ : Fin 1 =>
      (u.2,(1 : Temps a b c))) := measurable_pi_iff.2 fun _ =>
    measurable_snd.prodMk measurable_const
  exact (S.extrait_mes a b c (d+1)).comp
    ((champ_mp a b c (d+1)).measurable.comp (append_mes measurable_fst hh))

private lemma place_gauche {u n : ℕ} (hn : 0 < n) (hu : u < d) :
    place (d+n) (by omega) u = Fin.castAdd n (⟨u,hu⟩ : Fin d) :=
  Fin.ext (Nat.mod_eq_of_lt (by omega))

private lemma place_droite {n : ℕ} (d : ℕ) :
    place (d+(n+1)) (by omega) d = Fin.natAdd d (0 : Fin (n+1)) := by
  apply Fin.ext
  change d % (d+(n+1)) = d + 0
  rw [Nat.mod_eq_of_lt (by omega), add_zero]

lemma Support.local (S : Support I d) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
    (p : Chemin a b c d) (q : Chemin a b c (m+1)) :
    S.extrait (champ (Fin.append p q)) = S.debut p (premier q) := by
  have hg : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d + (m+1) := ⟨ha,hb,hc,by omega⟩
  have hg' : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d + 1 := ⟨ha,hb,hc,by omega⟩
  funext i
  simp only [Support.debut,Support.extrait, dif_pos hg, dif_pos hg',champ,configDe]
  by_cases ht : (S.t i).val < d
  · rw [place_gauche (Nat.succ_pos m) ht, place_gauche (Nat.succ_pos 0) ht]
    simp only [Fin.append_left]
  · have he : (S.t i).val = d := by omega
    have hdir : (S.axe i).val < 3 := by
      by_contra hn
      have hd : S.axe i = 3 := by apply Fin.ext; change _ = 3; omega
      exact ht (S.ht i hd)
    simp only [dif_pos hdir,he,place_droite,Fin.append_right,premier]

theorem fenetre_liens (β : ℝ) (S : Support I d)
    (hF : Measurable F) (hM : ∀ u, |F u| ≤ M)
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    Fenetre β M d a b c (moyenneLocale β S F a b c) := by
  have hmb : MB F := ⟨hF,M,hM⟩
  cases d with
  | zero =>
    have he (i : I) : False := by
      have hh := S.hx i
      have hj := S.hy i
      have hk := S.hz i
      have hl := S.ht i
      generalize h : S.axe i = j at hh hj hk hl
      fin_cases j <;> simp at hh hj hk hl
    refine .inl ⟨fun _ => F 1,mb_const _,fun _ => hM _,?_⟩
    intro m _
    refine ⟨fun U => F (S.extrait U), mb_pull hmb (S.extrait_mes _ _ _ _), rfl, fun p => ?_⟩
    exact congrArg F (funext fun i => (he i).elim)
  | succ n =>
    refine .inr ⟨n,le_rfl,fun p z => F (S.debut p z), mb_pull hmb (S.debut_mes a b c),
      fun p z => hM _, ?_⟩
    intro m _
    exact ⟨fun U => F (S.extrait U), mb_pull hmb (S.extrait_mes _ _ _ _), rfl,
      fun p q => congrArg F (S.local ha hb hc p q)⟩

theorem cylindrique_liens (β : ℝ) (S : Support I d)
    (hF : Measurable F) (hM : ∀ u, |F u| ≤ M) (hs : 1 ≤ s) :
    Cylindrique β M s d (moyenneLocale β S F) := by
  intro a b c ha hb hc
  have ha' : 0 < a := by omega
  have hb' : 0 < b := by omega
  have hc' : 0 < c := by omega
  have h (S : Support I d) := fenetre_liens β S hF hM ha' hb' hc'
  have e₁ : (fun y => moyenneLocale β S F y a b c) = moyenneLocale β S.s12.s23.s34 F a b c := by
    funext y
    rw [moyenne_s12 β S F y a b c, moyenne_s23 β S.s12 F a y b c,
      moyenne_s34 β S.s12.s23 F a b y c]
  have e₂ : (fun y => moyenneLocale β S F a y b c) = moyenneLocale β S.s23.s34 F a b c := by
    funext y
    rw [moyenne_s23 β S F a y b c,moyenne_s34 β S.s23 F a b y c]
  have e₃ : (fun y => moyenneLocale β S F a b y c) = moyenneLocale β S.s34 F a b c := by
    funext y
    rw [moyenne_s34 β S F a b y c]
  rw [e₁,e₂,e₃]
  exact ⟨h _, h _, h _,h S⟩

/-- CONDITIONAL STATEMENT, PART (b): one limit. Let β ≥ 0 and s ≥ 1, and suppose that one small box passes the test `CibleMultiple (FHaar β) s`. Let F be a
measurable function, |F| ≤ M, of links contained in the cube [0,d]⁴. Then the mean value of F on the periodic box n₁ × n₂ × n₃ × n₄ has a limit ν when the four
sides tend to infinity in any way, and it differs from ν by at most `borne s d M m` as soon as all sides are ≥ m ≥ max(260 s, 2d + 1). -/
theorem limite_periodique_liens (β : ℝ) (hβ : 0 ≤ β) (hs : 1 ≤ s)
    (hC : NuitRectangles.CibleMultiple (FHaar β) s) (S : Support I d)
    (hF : Measurable F) (hM : ∀ u, |F u| ≤ M) :
    ∃ ν : ℝ, Converge (moyenneLocale β S F) ν ∧ ∀ n₁ n₂ n₃ n₄ m : ℕ,
      max (260*s) (2*d+1) ≤ m → m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ →
      |moyenneLocale β S F n₁ n₂ n₃ n₄ - ν| ≤ borne s d M m :=
  limite_periodique_cylindre hβ hs ((abs_nonneg _).trans (hM 1)) hC
    (cylindrique_liens β S hF hM hs)

end Limite4D.Cylindre
end


/- Part RectangleLocal -/

/-! Spécialisation aux rectangles du plan (0,1) à l'origine. -/
noncomputable section
namespace Limite4D.Rectangle
open Cylindre AubeFlux ChaineHaar.Haar
set_option autoImplicit false
set_option maxHeartbeats 1300000

/- NOTE (Wilson loops). `Bord R T` indexes the 2(R + T) links of the boundary of the R × T rectangle at the origin in the plane (0,1). `hol` is the ordered product
of the link variables along this boundary, `demiTrace` its real part as a quaternion, that is, half the trace of the SU(2) matrix, and `Wilson β R T` the mean
value of `demiTrace` as a function of the four sides of the periodic box. -/
abbrev Bord (R T : ℕ) := (Fin R ⊕ Fin T) × Bool

/-- false is the side through the origin. -/
def bord (R T : ℕ) : Support (Bord R T) (max R T) where
  x := fun p => Sum.elim (fun i : Fin R => ⟨i.val,by omega⟩)
    (fun _ => ⟨if p.2 then R else 0,by split <;> omega⟩) p.1
  y := fun p => Sum.elim (fun _ => ⟨if p.2 then T else 0,by split <;> omega⟩)
    (fun i : Fin T => ⟨i.val,by omega⟩) p.1
  z := fun _ => 0
  t := fun _ => 0
  axe := fun p => Sum.elim (fun _ => 0) (fun _ => 1) p.1
  hx := by rintro ⟨i|i,h⟩ <;> simp
  hy := by rintro ⟨i|i,h⟩ <;> simp
  hz := by rintro ⟨i|i,h⟩ <;> simp
  ht := by rintro ⟨i|i,h⟩ <;> simp

def segment {I : Type} {n : ℕ} (p : Fin n → I) (U : I → Gg) : Gg :=
  (List.ofFn fun i => U (p i)).prod

theorem segment_cont {I : Type} {n : ℕ} (p : Fin n → I) : Continuous (segment p) := by
  unfold segment
  induction n with
  | zero => simp [continuous_const]
  | succ n ih =>
    simp only [List.ofFn_succ,List.prod_cons]
    exact (continuous_apply _).mul (ih fun i => p i.succ)

def hol {R T : ℕ} (U : Bord R T → Gg) : Gg :=
  segment (fun i : Fin R => (Sum.inl i,false)) U *
  segment (fun i : Fin T => (Sum.inr i,true)) U *
  (segment (fun i : Fin R => (Sum.inl i,true)) U)⁻¹ *
  (segment (fun i : Fin T => (Sum.inr i,false)) U)⁻¹

def demiTrace {R T : ℕ} (U : Bord R T → Gg) : ℝ := (hol U : Quaternion ℝ).re

theorem demiTrace_mes (R T : ℕ) : Measurable (@demiTrace R T) := by
  have hh : Continuous (@hol R T) := (((segment_cont _).mul (segment_cont _)).mul
    (segment_cont _).inv).mul (segment_cont _).inv
  exact (Quaternion.continuous_re.comp (continuous_subtype_val.comp hh)).measurable

theorem demiTrace_borne {R T : ℕ} (U : Bord R T → Gg) : |demiTrace U| ≤ 1 := by
  let q : Quaternion ℝ := hol U
  have hp : star q * q = 1 := (hol U).property.1
  have h := congrArg (fun x : Quaternion ℝ => x.re) hp
  simp only [Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
    Quaternion.imK_star,Quaternion.re_one] at h
  change |q.re| ≤ 1
  apply le_of_sq_le_sq _ (by norm_num)
  rw [sq_abs]
  nlinarith [sq_nonneg q.imI,sq_nonneg q.imJ,sq_nonneg q.imK]

def boucle (R T : ℕ) {a b c n : ℕ} (U : Champ a b c n) : ℝ :=
  demiTrace ((bord R T).extrait U)

lemma boucle_mes (R T a b c n : ℕ) :
    Measurable (fun U : Champ a b c n => boucle R T U) :=
  (demiTrace_mes R T).comp ((bord R T).extrait_mes a b c n)

lemma boucle_borne (R T : ℕ) {a b c n : ℕ} (U : Champ a b c n) : |boucle R T U| ≤ 1 :=
  demiTrace_borne _

def Wilson (β : ℝ) (R T : ℕ) : Obs := moyenneLocale β (bord R T) demiTrace

theorem Wilson_eq (β : ℝ) (R T a b c n : ℕ) :
    Wilson β R T a b c n = moyenne β (fun U : Champ a b c n => boucle R T U) := rfl

/- NOTE. Part (b) applied to Wilson loops (d = max(R,T), M = 1). -/
theorem limite_wilson (β : ℝ) (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hC : NuitRectangles.CibleMultiple (FHaar β) s) (R T : ℕ) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ ∀ n₁ n₂ n₃ n₄ m : ℕ,
      max (260*s) (2*max R T+1) ≤ m → m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ →
      |Wilson β R T n₁ n₂ n₃ n₄ - ν| ≤ borne s (max R T) 1 m :=
  limite_periodique_liens β hβ hs hC (bord R T) (demiTrace_mes R T) demiTrace_borne

end Limite4D.Rectangle
end



/- Part ExtensionGeometrie6 -/

/- Part Traverse -/

/-! Traversée du rectangle (0,1) avec l'axe 1 comme temps. -/
noncomputable section
namespace Limite4D.Traversee
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  NuitHaarTordu AubeFlux Cylindre Rectangle
set_option autoImplicit false
set_option maxHeartbeats 1500000

def o (a b c : ℕ) [NeZero a] [NeZero b] [NeZero c] : Site3 a b c := (0,0,0)

variable {a b c n i m : ℕ}

def colonne (z : Site3 a b c) (p : Chemin a b c n) : Gg :=
  (List.ofFn fun j => (p j).2 z).prod

def prefixe (p : Chemin a b c (i+1+(m+1))) : Chemin a b c (i+1) :=
  fun j => p (j.castAdd (m+1))

def finArc (p : Chemin a b c (i+1+(m+1))) : Etat a b c :=
  (p (Fin.natAdd (i+1) (0 : Fin (m+1)))).1

lemma produit_cont {X : Type*} [TopologicalSpace X] {f : Fin n → X → Gg}
    (hf : ∀ i, Continuous (f i)) : Continuous (fun x => (List.ofFn fun i => f i x).prod) := by
  induction n with
  | zero => simp [continuous_const]
  | succ n ih =>
    simp only [List.ofFn_succ,List.prod_cons]
    exact (hf 0).mul (ih fun i => hf i.succ)

lemma colonne_cont (n : ℕ) (z : Site3 a b c) : Continuous (colonne (n := n) z) :=
  produit_cont (f := fun i : Fin n => fun p : Chemin a b c n => (p i).2 z)
    (fun i => (continuous_apply z).comp (continuous_apply i).snd)

variable [NeZero a] [NeZero b] [NeZero c]

def r (R : ℕ) : Site3 a b c := (place a (NeZero.pos _) R,0,0)

def bas (R : ℕ) (x : Etat a b c) : Gg := (List.ofFn fun j : Fin R => x (r j.val,0)).prod

lemma bas_cont (R : ℕ) : Continuous (fun x : Etat a b c => bas R x) :=
  produit_cont (f := fun j : Fin R => fun x : Etat a b c => x (r j.val,0))
    (fun _ => continuous_apply _)

lemma place_zero (a : ℕ) [NeZero a] : place a (NeZero.pos _) 0 = 0 := by
  apply Fin.ext
  exact Nat.zero_mod _

private lemma horizontal (R T : ℕ) (p : Chemin a b c (n+1)) (j : Fin R) (u : Bool) :
    (bord R T).s23.s34.extrait (champ p) (Sum.inl j,u) =
    (p (place (n+1) (Nat.succ_pos _) (if u then T else 0))).1 (r j.val,0) := by
  have hp : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < n+1 :=
    ⟨NeZero.pos _,NeZero.pos _,NeZero.pos _,Nat.succ_pos _⟩
  have he : Equiv.swap (2:Fin 4) 3 (Equiv.swap 1 2 0) = 0 := by decide
  simp only [Support.extrait,dif_pos hp,Support.s34,Support.s23,bord,Sum.elim_inl,
    he, champ,configDe, Fin.val_zero, place_zero,r]
  rfl

private lemma vertical (R T : ℕ) (p : Chemin a b c (n+1)) (j : Fin T) (u : Bool) :
    (bord R T).s23.s34.extrait (champ p) (Sum.inr j,u) =
    (p (place (n+1) (Nat.succ_pos _) j.val)).2 (if u then r R else o a b c) := by
  have hp : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < n+1 :=
    ⟨NeZero.pos _,NeZero.pos _,NeZero.pos _,Nat.succ_pos _⟩
  have he : Equiv.swap (2:Fin 4) 3 (Equiv.swap 1 2 1) = 3 := by decide
  cases u <;> simp only [Support.extrait,dif_pos hp,Support.s34,Support.s23,bord,Sum.elim_inr,
    he, champ,configDe, Fin.val_zero, place_zero, r, o, Bool.false_eq_true, if_false, if_true]
  all_goals rfl

theorem hol_traverse (R i m : ℕ) (p : Chemin a b c (i+1+(m+1))) :
    hol ((bord R (i+1)).s23.s34.extrait (champ p)) =
    bas R (premier p) * colonne (r R) (prefixe (i:=i) (m:=m) p) *
      (bas R (finArc (i:=i) (m:=m) p))⁻¹ *
      (colonne (o a b c) (prefixe (i:=i) (m:=m) p))⁻¹ := by
  have ht : place (i+1+m+1) (Nat.succ_pos _) (i+1) =
      Fin.natAdd (i+1) (0 : Fin (m+1)) := by
    apply Fin.ext
    change (i+1) % (i+1+(m+1)) = i+1+0
    rw [Nat.mod_eq_of_lt (by omega), add_zero]
  have hj (j : Fin (i+1)) :
      place (i+1+m+1) (Nat.succ_pos _) j.val = j.castAdd (m+1) :=
    Fin.ext (Nat.mod_eq_of_lt (by omega))
  unfold hol
  simp only [Rectangle.segment, horizontal (n:=i+1+m), vertical (n:=i+1+m),Bool.false_eq_true,if_false,
    if_true,place_zero,ht,hj]
  rfl

def tour (R i m : ℕ) (p : Chemin a b c (i+1+(m+1))) : ℝ :=
  ((bas R (premier p) * colonne (r R) (prefixe (i:=i) (m:=m) p) *
      (bas R (finArc (i:=i) (m:=m) p))⁻¹ *
      (colonne (o a b c) (prefixe (i:=i) (m:=m) p))⁻¹ : Gg) : Quaternion ℝ).re

theorem traverse (β : ℝ) (R i m : ℕ) (a b c : ℕ) [NeZero a] [NeZero b] [NeZero c] :
    Wilson β R (i+1) a (i+1+(m+1)) b c * ZHaar β a (i+1+(m+1)) b c =
      cyclique (mesTranche a b c) (mesTemps a b c) (poidsPas β)
        (tour (a:=a) (b:=b) (c:=c) R i m) := by
  let l := i+1+(m+1)
  let S := bord R (i+1)
  have he : Wilson β R (i+1) a l b c = moyenneLocale β S.s23.s34 demiTrace a b c l := by
    exact (moyenne_s23 β S demiTrace a l b c).trans (moyenne_s34 β S.s23 demiTrace a b l c)
  have hz : ZHaar β a l b c = cyc (mesTranche a b c) (noyauT β a b c) l := by
    have h₁ : ZHaar β a l b c = ZHaar β a b l c :=
      integral_poidsGen_perm _ _ _ _ (pas4_site23 a l b c) β
    have h₂ : ZHaar β a b l c = ZHaar β a b c l :=
      integral_poidsGen_perm _ _ _ _ (pas4_site34 a b l c) β
    exact h₁.trans (h₂.trans (ZHaar_cyc β a b c l))
  let A := fun U : Champ a b c l => demiTrace (S.s23.s34.extrait U)
  have hA : MB A :=
    ⟨(demiTrace_mes _ _).comp (S.s23.s34.extrait_mes _ _ _ _),1,fun U => demiTrace_borne _⟩
  rw [he,hz]
  refine (moyenne_cycle β (n:=i+1+m) hA).trans ?_
  have hfun : (fun p : Chemin a b c l => A (champ p)) = tour R i m := by
    funext p
    unfold A S demiTrace tour
    rw [hol_traverse R i m p]
  exact congrArg (cyclique (r:=i+1+m) (mesTranche a b c) (mesTemps a b c) (poidsPas β)) hfun

end Limite4D.Traversee
end


/- Part Polyakov -/

/-! Même intégrale de deux boucles de Polyakov avec deux choix de temps.
    La permutation échange les directions 0 et 3 et conserve les axes
    spectateurs ainsi que l'ordre du produit sur chaque boucle. -/
noncomputable section
namespace Limite4D.Traversee
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  NuitHaarTordu AubeFlux Cylindre Rectangle
set_option autoImplicit false
set_option maxHeartbeats 1500000

def site14 (a b c n : ℕ) : Site4 a b c n ≃ Site4 n b c a where
  toFun x := (x.2.2.2, x.2.1, x.2.2.1, x.1)
  invFun x := (x.2.2.2, x.2.1, x.2.2.1, x.1)
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

lemma pas14 (a b c n : ℕ) (x : Site4 a b c n) (i : Fin 4) :
    site14 a b c n (pas4 a b c n x i) =
      pas4 n b c a (site14 a b c n x) (Equiv.swap (0:Fin 4) 3 i) := by
  rcases x with ⟨x,y,z,t⟩
  fin_cases i <;> simp [pas4,site14,Equiv.swap_apply_def]

variable {a b c n : ℕ}

lemma numerateur14 (β : ℝ) (A : Champ a b c n → ℝ) (B : Champ n b c a → ℝ)
    (h : ∀ U, A U = B (configMap (Equiv.swap 0 3) (site14 a b c n) U)) :
    numerateur β A = numerateur β B := by
  have hm := moyenne_perm β _ _ (pas14 a b c n) h
  have hz : ZHaar β a b c n = ZHaar β n b c a :=
    integral_poidsGen_perm _ _ _ _ (pas14 a b c n) β
  unfold moyenne at hm
  rw [hz] at hm
  exact (div_left_inj' (ZHaar_pos _ _ _ _ _).ne').mp hm

def reelle (q : Gg) : ℝ := (q : Quaternion ℝ).re

lemma reelle_cont : Continuous reelle := Quaternion.continuous_re.comp continuous_subtype_val

def temporal (z : Site3 a b c) (U : Champ a b c n) : Gg :=
  (List.ofFn fun j : Fin n => U ((z.1,z.2.1,z.2.2,j),3)).prod

def transversal (j : Fin a) [NeZero b] [NeZero c] (U : Champ n b c a) : Gg :=
  (List.ofFn fun i : Fin n => U ((i,0,0,j),0)).prod

lemma temporal_cont (z : Site3 a b c) : Continuous (temporal (n:=n) z) :=
  produit_cont (f := fun j : Fin n => fun U : Champ a b c n => U ((z.1,z.2.1,z.2.2,j),3))
    (fun _ => continuous_apply _)

lemma transversal_cont (j : Fin a) [NeZero b] [NeZero c] :
    Continuous (fun U : Champ n b c a => transversal j U) :=
  produit_cont (f := fun i : Fin n => fun U : Champ n b c a => U ((i,0,0,j),0))
    (fun _ => continuous_apply _)

lemma temporal_champ (z : Site3 a b c) (p : Chemin a b c n) :
    temporal z (champ p) = colonne z p := by
  rfl

lemma transversal_champ [NeZero b] [NeZero c] [NeZero n] (j : Fin a)
    (p : Chemin n b c a) : transversal j (champ p) = bas n (p j).1 := by
  have hi (i : Fin n) : place n (NeZero.pos n) i.val = i :=
    Fin.ext (Nat.mod_eq_of_lt i.isLt)
  unfold transversal bas r
  simp only [hi]
  rfl

lemma temporal_transversal [NeZero b] [NeZero c] (U : Champ a b c n) (j : Fin a) :
    temporal (j,0,0) U =
      transversal j (configMap (Equiv.swap 0 3) (site14 a b c n) U) := by
  have he : (Equiv.swap (0:Fin 4) 3).symm 0 = 3 := by decide
  simp only [temporal,transversal,configMap,he]
  rfl

variable [NeZero b] [NeZero c]

def paireTemps (R : ℕ) [NeZero a] (p : Chemin a b c n) :=
  reelle (colonne (r R) p) * reelle (colonne (o a b c) p)

def poly (x : Etat n b c) [NeZero n] := reelle (bas n x)

def paireEspace (R : ℕ) [NeZero a] [NeZero n] (p : Chemin n b c a) :=
  poly (p (place a (NeZero.pos a) R)).1 * poly (p 0).1

lemma poly_cont [NeZero n] : Continuous (fun x : Etat n b c => poly x) :=
  reelle_cont.comp (bas_cont n)

theorem polyakov (β : ℝ) (R i m : ℕ) (b c : ℕ) [NeZero b] [NeZero c] :
    cyclique (mesTranche (i+1) b c) (mesTemps (i+1) b c) (poidsPas β)
      (paireTemps (a:=i+1) (b:=b) (c:=c) (n:=m+1) R) =
    cyclique (mesTranche (m+1) b c) (mesTemps (m+1) b c) (poidsPas β)
      (paireEspace (a:=i+1) (b:=b) (c:=c) (n:=m+1) R) := by
  let A := fun U : Champ (i+1) b c (m+1) =>
    reelle (temporal (r R) U) * reelle (temporal (o (i+1) b c) U)
  let B := fun U : Champ (m+1) b c (i+1) =>
    reelle (transversal (place (i+1) (Nat.succ_pos _) R) U) * reelle (transversal 0 U)
  have hA : Measurable A := ((reelle_cont.comp (temporal_cont _)).mul
    (reelle_cont.comp (temporal_cont _))).measurable
  have hB : Measurable B := ((reelle_cont.comp (transversal_cont _)).mul
    (reelle_cont.comp (transversal_cont _))).measurable
  have hAB : numerateur β A = numerateur β B := by
    refine numerateur14 β A B fun U => ?_
    unfold A B r o
    rw [temporal_transversal,temporal_transversal]
  rw [numerateur_cycle β hA,numerateur_cycle β hB] at hAB
  simp only [A,B,temporal_champ,transversal_champ] at hAB
  exact hAB

end Limite4D.Traversee
end


/- Part DeuxTranches -/

/-! Imparité de la boucle spatiale complète et découpe exacte en deux arcs. -/
noncomputable section
namespace Limite4D.Traversee
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  NuitHaarTordu AubeFlux Cylindre Rectangle
set_option autoImplicit false
set_option maxHeartbeats 1500000

variable {a b c n : ℕ}

lemma reelle_borne (x : Gg) : |reelle x| ≤ 1 := by
  let q : Quaternion ℝ := x
  have hp : star q * q = 1 := x.property.1
  have h := congrArg (fun z : Quaternion ℝ => z.re) hp
  simp only [Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
    Quaternion.imK_star,Quaternion.re_one] at h
  change |q.re| ≤ 1
  apply le_of_sq_le_sq _ (by norm_num)
  rw [sq_abs]
  nlinarith [sq_nonneg q.imI,sq_nonneg q.imJ,sq_nonneg q.imK]

section Ligne
variable [NeZero b] [NeZero c] [NeZero n]

lemma poly_borne (x : Etat n b c) : |poly x| ≤ 1 := reelle_borne _

lemma poly_mb : MB (fun x : Etat n b c => poly x) :=
  ⟨poly_cont.measurable,1,fun x => poly_borne x⟩

lemma bas_retourner (x : Etat n b c) : bas n (retourner x) = moins * bas n x := by
  cases n with
  | zero => exact (NeZero.ne 0 rfl).elim
  | succ n =>
    have hh (i : Fin n) : retourner x (r i.succ.val,0) = x (r i.succ.val,0) := by
      have ht : ¬ vise (r (a:=n+1) (b:=b) (c:=c) i.succ.val,0) := by
        intro he
        have h0 : i.succ.val % (n+1) = 0 := he.1
        rw [Nat.mod_eq_of_lt i.succ.isLt,Fin.val_succ] at h0
        omega
      simp only [retourner, Pi.mul_apply,phase,if_neg ht,one_mul]
    have hz : retourner x (r 0,0) = moins * x (r 0,0) := by
      have ht : vise (r (a:=n+1) (b:=b) (c:=c) 0,0) := by
        simp only [vise,r,place_zero,Fin.val_zero,and_self]
      simp only [retourner,Pi.mul_apply,phase,if_pos ht]
    unfold bas
    simp only [List.ofFn_succ,List.prod_cons,Fin.val_zero,hz,hh,mul_assoc]

lemma poly_retourner (x : Etat n b c) : poly (retourner x) = -poly x := by
  unfold poly reelle
  rw [bas_retourner]
  change ((-1 : Quaternion ℝ) * (bas n x : Quaternion ℝ)).re = _
  simp

end Ligne

section Deux
variable {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
  {ρ : Measure Y} [IsProbabilityMeasure ρ]
  {w : X × Y → X → ℝ} {k : X → X → ℝ}

theorem cycle_deux (μ : Measure X) [IsProbabilityMeasure μ] (hw : Pas ρ w k)
    {f : X → ℝ} (hf : MB f) (i m : ℕ) :
    cyclique μ ρ w (r:=i+1+m) (fun p =>
      f (p (place (i+1+m+1) (Nat.succ_pos _) (i+1))).1 * f (p 0).1) =
    ∫ x, ∫ y, f y * f x * puissance μ k (i+1) x y * puissance μ k (m+1) y x ∂μ ∂μ := by
  let G := fun p : Trajet X Y (i+1+m+1) =>
    f (p (place (i+1+m+1) (Nat.succ_pos _) (i+1))).1 * f (p 0).1
  let F : Cyl X Y (i+1) := fun p z => f z * f (premier p)
  have hG : MB G := (mb_pull hf (measurable_pi_apply _).fst).mul
    (mb_pull hf (measurable_pi_apply _).fst)
  have hl (p : Trajet X Y (i+1)) (q : Trajet X Y (m+1)) :
      G (Fin.append (m:=i+1) (n:=m+1) p q) = F p (premier q) := by
    have ht : place (i+1+m+1) (Nat.succ_pos _) (i+1) =
        Fin.natAdd (i+1) (0 : Fin (m+1)) := by
      apply Fin.ext
      change (i+1) % (i+1+m+1) = i+1+0
      rw [Nat.mod_eq_of_lt (by omega), add_zero]
    have hz : (0 : Fin (i+1+m+1)) = (0 : Fin (i+1)).castAdd (m+1) := rfl
    unfold G F premier
    rw [ht,Fin.append_right,hz,Fin.append_left]
  refine (cycle_insere μ hw (n:=i) (m:=m) (F:=F) hG hl).trans ?_
  unfold insere
  rw [if_neg (Nat.succ_ne_zero _)]
  congr 1
  funext x
  unfold conv
  congr 1
  funext y
  unfold noyau F
  simp only [premier_arc,integral_const_mul,chemin_int μ hw]

end Deux

theorem polyakov_double (β : ℝ) (R i m b c : ℕ) [NeZero b] [NeZero c]
    (hR : 1 ≤ R) (hR' : R < i+1) :
    cyclique (mesTranche (i+1) b c) (mesTemps (i+1) b c) (poidsPas β)
      (paireTemps (a:=i+1) (b:=b) (c:=c) (n:=m+1) R) =
    let μ := mesTranche (m+1) b c
    let k := noyauT β (m+1) b c
    ∫ x, ∫ y, poly y * poly x * puissance μ k R x y * puissance μ k (i+1-R) y x ∂μ ∂μ := by
  rw [polyakov]
  obtain ⟨j,rfl⟩ : ∃ j, R = j+1 := ⟨R-1,by omega⟩
  obtain ⟨l,rfl⟩ : ∃ l, i = j+1+l := ⟨i-(j+1),by omega⟩
  simp only [show j+1+l+1 - (j+1) = l+1 by omega]
  exact cycle_deux _ (pas_haar β (m+1) b c) poly_mb j l

end Limite4D.Traversee
end


/- Part TraverseIntegrale -/

/-! Formules intégrales pour la dalle chargée et la diagonale de deux
    boucles de Polyakov. Le complément est retourné par symétrie du noyau. -/
noncomputable section
namespace Limite4D.Traversee
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  NuitHaarTordu AubeFlux Cylindre Rectangle
set_option autoImplicit false
set_option maxHeartbeats 1500000

lemma iter_sym {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsProbabilityMeasure μ]
    {k : X → X → ℝ} (hk : Borne k) (hs : ∀ x y, k x y = k y x)
    (n : ℕ) (x y : X) : iter μ k n x y = iter μ k n y x := by
  induction n generalizing x y with
  | zero => exact hs x y
  | succ n ih =>
    have hh : iter μ k (n+1) = conv μ (iter μ k n) k := by
      rw [iter_eq_kernelPower,iter_eq_kernelPower]
      exact MassGap.KernelPower.iter_add (μ := μ) (bdd_of_borne hk) n 0
    rw [congrFun (congrFun hh y) x]
    change (∫ z, k x z * iter μ k n z y ∂μ) = ∫ z, iter μ k n y z * k z x ∂μ
    congr 1
    funext z
    rw [hs x z,ih z y,mul_comm]

variable {a b c n i m : ℕ} [NeZero a] [NeZero b] [NeZero c]

def insertion (R : ℕ) (p : Chemin a b c (i+1)) (z : Etat a b c) : ℝ :=
  reelle (bas R (premier p) * colonne (r R) p * (bas R z)⁻¹ * (colonne (o a b c) p)⁻¹)

lemma insertion_cont (R i : ℕ) :
    Continuous (Function.uncurry (insertion (a:=a) (b:=b) (c:=c) (i:=i) R)) := by
  have hp : Continuous (fun q : Chemin a b c (i+1) × Etat a b c => premier q.1) :=
    ((continuous_apply 0).comp continuous_fst).fst
  have hb : Continuous (fun x : Etat a b c => bas R x) := bas_cont R
  exact reelle_cont.comp ((((hb.comp hp).mul ((colonne_cont (i+1) (r R)).comp
    continuous_fst)).mul (hb.comp continuous_snd).inv).mul
      ((colonne_cont (i+1) (o a b c)).comp continuous_fst).inv)

local instance chemin_ouvert (a b c n : ℕ) : OpensMeasurableSpace (Chemin a b c n) := by
  letI : OpensMeasurableSpace (Etat a b c × Temps a b c) := by infer_instance
  letI : SecondCountableTopology (Etat a b c × Temps a b c) := by infer_instance
  unfold Chemin Trajet
  infer_instance

local instance chemin_separable (a b c n : ℕ) : SecondCountableTopology (Chemin a b c n) := by
  letI : SecondCountableTopology (Etat a b c × Temps a b c) := by infer_instance
  unfold Chemin Trajet
  infer_instance

lemma insertion_mb (R i : ℕ) :
    MB (Function.uncurry (insertion (a:=a) (b:=b) (c:=c) (i:=i) R)) :=
  ⟨(insertion_cont R i).measurable,1,fun _ => reelle_borne _⟩

lemma tour_mb (R i m : ℕ) : MB (tour (a:=a) (b:=b) (c:=c) R i m) := by
  have hf : Measurable (prefixe (a:=a) (b:=b) (c:=c) (i:=i) (m:=m)) :=
    measurable_pi_iff.2 fun j => measurable_pi_apply _
  have hz : Measurable (finArc (a:=a) (b:=b) (c:=c) (i:=i) (m:=m)) :=
    (measurable_pi_apply _).fst
  have he (p : Chemin a b c (i+1+(m+1))) :
      premier (prefixe (i:=i) (m:=m) p) = premier p := rfl
  have hh := mb_pull (insertion_mb R i) (hf.prodMk hz)
  simpa only [Function.uncurry_apply_pair,insertion,he,reelle,tour] using! hh

lemma tour_append (R : ℕ) (p : Chemin a b c (i+1)) (q : Chemin a b c (m+1)) :
    tour R i m (Fin.append (m:=i+1) (n:=m+1) p q) = insertion R p (premier q) := by
  have hp : prefixe (i:=i) (m:=m) (Fin.append (m:=i+1) (n:=m+1) p q) = p := by
    funext j
    exact Fin.append_left p q j
  have hz : finArc (i:=i) (m:=m) (Fin.append (m:=i+1) (n:=m+1) p q) = premier q :=
    congrArg Prod.fst (Fin.append_right p q 0)
  have he : premier (n:=i+1+m) (Fin.append (m:=i+1) (n:=m+1) p q) = premier p :=
    congrArg Prod.fst (Fin.append_left p q 0)
  unfold tour
  rw [hp,hz,he]
  rfl

theorem traverse_integrale (β : ℝ) (R i m : ℕ) (a b c : ℕ) [NeZero a] [NeZero b] [NeZero c] :
    Wilson β R (i+1) a (i+1+(m+1)) b c * ZHaar β a (i+1+(m+1)) b c =
    let μ := mesTranche a b c
    let ρ := mesTemps a b c
    ∫ x, ∫ z, noyau μ ρ (poidsPas β) (insertion (i:=i) R) x z *
      iter μ (noyauT β a b c) m x z ∂μ ∂μ := by
  rw [traverse]
  refine (cycle_insere (mesTranche a b c) (pas_haar β a b c) (n:=i) (m:=m)
    (F:=insertion (i:=i) R) (tour_mb R i m) (tour_append R)).trans ?_
  unfold insere
  rw [if_neg (Nat.succ_ne_zero _)]
  dsimp only [conv]
  congr 1
  funext x
  congr 1
  funext z
  exact congrArg (fun y => noyau (mesTranche a b c) (mesTemps a b c) (poidsPas β)
      (insertion (i:=i) R) x z * y)
    (iter_sym (mesTranche a b c) (noyauT_borne β a b c) (noyauT_symm β a b c) m z x)

lemma paireTemps_mb (R : ℕ) : MB (paireTemps (a:=a) (b:=b) (c:=c) (n:=n) R) := by
  have h (z : Site3 a b c) : MB (fun p : Chemin a b c n => reelle (colonne z p)) :=
    ⟨(reelle_cont.comp (colonne_cont n z)).measurable,1,fun _ => reelle_borne _⟩
  exact (h (r R)).mul (h (o a b c))

theorem paireTemps_integrale (β : ℝ) (R n a b c : ℕ) [NeZero a] [NeZero b] [NeZero c] :
    cyclique (mesTranche a b c) (mesTemps a b c) (poidsPas β)
      (paireTemps (a:=a) (b:=b) (c:=c) (n:=n+1) R) =
    let μ := mesTranche a b c
    let ρ := mesTemps a b c
    ∫ x, ∫ u, paireTemps R (arc x u) * chemin (poidsPas β) (arc x u) x
      ∂tranche μ ρ n ∂μ := by
  have hw := pas_haar β a b c
  have hh := (paireTemps_mb (a:=a) (b:=b) (c:=c) (n:=n+1) R).mul
    (chemin_mb hw.mb measurable_id (premier_mes measurable_id))
  refine (pi_arc (mesTranche a b c) (mesTemps a b c) hh).trans ?_
  simp only [id_eq,premier_arc]

end Limite4D.Traversee
end



/- Part HolderTY -/

/-!
Scalar part of the Tomboulis–Yaffe inequality: interpolation between two profiles. The doubling property is used only at indices strictly inside the interval, and
no value is needed at the two ends.
-/
noncomputable section
namespace AubeHolder
open Filter Topology
set_option autoImplicit false

structure DoubleCS (n : ℕ) (f : ℕ → ℝ) (a b : ℝ) : Prop where
  gauche : ∀ i, 0 < i → 2*i < n → f i ^ 2 ≤ a * |f (2*i)|
  milieu : ∀ i, 0 < i → 2*i = n → f i ^ 2 ≤ a * b
  droite : ∀ i, i < n → n < 2*i → f i ^ 2 ≤ b * |f (2*i-n)|

variable {n i : ℕ} {f : ℕ → ℝ} {a b : ℝ}

/-- Passage des relations sans valeur absolue à la version intérieure.
Le bord gauche n'est jamais atteint par les indices utilisés. -/
theorem DoubleCS.des_bords (ha : 0 ≤ a) (hb : 0 ≤ b) (hfin : f n ≤ b)
    (h : ∀ j, 0 < j → j < n →
      if 2*j ≤ n then f j ^ 2 ≤ a * f (2*j) else f j ^ 2 ≤ b * f (2*j-n)) :
    DoubleCS n f a b where
  gauche j hj hj' := by
    have H := h j hj (by omega)
    rw [if_pos hj'.le] at H
    exact H.trans (mul_le_mul_of_nonneg_left (le_abs_self _) ha)
  milieu j hj hj' := by
    have H := h j hj (by omega)
    rw [if_pos hj'.le, hj'] at H
    exact H.trans (mul_le_mul_of_nonneg_left hfin ha)
  droite j hj hj' := by
    have H := h j (by omega) hj
    rw [if_neg (not_le.mpr hj')] at H
    exact H.trans (mul_le_mul_of_nonneg_left (le_abs_self _) hb)

/-- On peut majorer séparément les deux bornes. -/
theorem DoubleCS.mono (h : DoubleCS n f a b) {a' b' : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (haa : a ≤ a') (hbb : b ≤ b') :
    DoubleCS n f a' b' where
  gauche j hj hj' := (h.gauche j hj hj').trans (mul_le_mul_of_nonneg_right haa (abs_nonneg _))
  milieu j hj hj' := (h.milieu j hj hj').trans (mul_le_mul haa hbb hb (ha.trans haa))
  droite j hj hj' := (h.droite j hj hj').trans (mul_le_mul_of_nonneg_right hbb (abs_nonneg _))

/-- Au maximum du quotient, son carré est borné par le maximum ou par 1.
Cette preuve couvre simultanément tous les dénominateurs, y compris impairs. -/
private theorem entier_pos (h : DoubleCS n f a b) (ha : 0 < a) (hb : 0 < b)
    (hi : 0 < i) (hin : i < n) :
    |f i| ^ n ≤ a ^ (n-i) * b ^ i := by
  let d (j : ℕ) := a ^ (n-j) * b ^ j
  have hd (j : ℕ) : 0 < d j := mul_pos (pow_pos ha _) (pow_pos hb _)
  let g (j : ℕ) := |f j| ^ n / d j
  have pas (j k : ℕ) (c : ℝ) (hc : 0 < c)
      (hf : f j ^ 2 ≤ c * |f k|) (eq : d j ^ 2 = c ^ n * d k) :
      g j ^ 2 ≤ g k := by
    change (|f j| ^ n / d j)^2 ≤ |f k| ^ n / d k
    rw [div_pow, pow_right_comm, sq_abs, eq]
    calc
      _ ≤ (c * |f k|) ^ n / (c ^ n * d k) :=
        div_le_div_of_nonneg_right (pow_le_pow_left₀ (sq_nonneg _) hf _)
          (mul_pos (pow_pos hc _) (hd _)).le
      _ = _ := by rw [mul_pow, mul_div_mul_left _ _ (pow_pos hc _).ne']
  have hi' : i ∈ Finset.Ioo 0 n := Finset.mem_Ioo.mpr ⟨hi, hin⟩
  obtain ⟨j,hj,H⟩ := Finset.exists_max_image (Finset.Ioo 0 n) g ⟨i,hi'⟩
  obtain ⟨hj0,hjn⟩ := Finset.mem_Ioo.mp hj
  have hmax : g j ≤ 1 := by
    rcases lt_trichotomy (2*j) n with hl|hm|hr
    · have eq : d j ^ 2 = a ^ n * d (2*j) := by
        unfold d
        rw [mul_pow, ← pow_mul, ← pow_mul, ← mul_assoc, ← pow_add,
            show (n-j)*2 = n + (n-2*j) by omega, Nat.mul_comm j 2]
      have hsq := (pas j (2*j) a ha (h.gauche j hj0 hl) eq).trans
        (H _ (Finset.mem_Ioo.mpr ⟨by omega, hl⟩))
      nlinarith
    · have eq : d j ^ 2 = (a*b) ^ n := by
        unfold d
        rw [mul_pow, ← pow_mul, ← pow_mul, show (n-j)*2 = n by omega,
            show j*2 = n by omega, mul_pow]
      have hsq : g j ^ 2 ≤ 1 := by
        change (|f j| ^ n / d j)^2 ≤ 1
        rw [div_pow, pow_right_comm, sq_abs, div_le_one (pow_pos (hd j) 2), eq]
        exact pow_le_pow_left₀ (sq_nonneg _) (h.milieu j hj0 hm) _
      nlinarith
    · have eq : d j ^ 2 = b ^ n * d (2*j-n) := by
        unfold d
        rw [mul_pow, ← pow_mul, ← pow_mul, mul_left_comm (b ^ n), ← pow_add,
            show (n-j)*2 = n-(2*j-n) by omega, show j*2 = n + (2*j-n) by omega]
      have hsq := (pas j (2*j-n) b hb (h.droite j hjn hr) eq).trans
        (H _ (Finset.mem_Ioo.mpr ⟨by omega, by omega⟩))
      nlinarith
  exact (div_le_one (hd i)).mp ((H i hi').trans hmax)

/-- Passage à des bornes éventuellement nulles par continuité polynomiale. -/
theorem DoubleCS.entier (h : DoubleCS n f a b) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hi : 0 < i) (hin : i < n) :
    |f i| ^ n ≤ a ^ (n-i) * b ^ i := by
  have hlim : Tendsto (fun ε : ℝ => (a+ε) ^ (n-i) * (b+ε) ^ i)
      (𝓝[>] 0) (𝓝 (a ^ (n-i) * b ^ i)) := by
    have hc : Continuous (fun ε : ℝ => (a+ε) ^ (n-i) * (b+ε) ^ i) := by fun_prop
    simpa [ContinuousWithinAt] using hc.continuousWithinAt (x := 0) (s := Set.Ioi 0)
  apply ge_of_tendsto hlim
  filter_upwards [self_mem_nhdsWithin] with ε (hε : 0 < ε)
  exact entier_pos (h.mono ha hb (le_add_of_nonneg_right hε.le) (le_add_of_nonneg_right hε.le))
    (add_pos_of_nonneg_of_pos ha hε) (add_pos_of_nonneg_of_pos hb hε) hi hin

/-- Interpolation de Hölder scalaire sous les trois relations de Cauchy–Schwarz. -/
theorem DoubleCS.interpole (h : DoubleCS n f a b) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hi : 0 < i) (hin : i < n) :
    |f i| ≤ a ^ (((n-i:ℕ):ℝ)/n) * b ^ ((i:ℝ)/n) := by
  have H := Real.rpow_le_rpow (pow_nonneg (abs_nonneg _) n) (h.entier ha hb hi hin)
    (show (0:ℝ) ≤ (n:ℝ)⁻¹ by positivity)
  rw [Real.pow_rpow_inv_natCast (abs_nonneg _) (hi.trans hin).ne',
      Real.mul_rpow (pow_nonneg ha _) (pow_nonneg hb _),
      ← Real.rpow_natCast_mul ha, ← Real.rpow_natCast_mul hb, ← div_eq_mul_inv,
      ← div_eq_mul_inv] at H
  exact H

/-- Version normalisée, y compris si la seconde borne vaut zéro. -/
theorem DoubleCS.normalise (h : DoubleCS n f a b) (ha : 0 < a) (hb : 0 ≤ b)
    (hi : 0 < i) (hin : i < n) :
    |f i| / a ≤ (b/a) ^ ((i:ℝ)/n) := by
  have hn : (n:ℝ) ≠ 0 := by exact_mod_cast (hi.trans hin).ne'
  have H : (((n-i:ℕ):ℝ)/n) + (i:ℝ)/n = 1 := by
    rw [← add_div, Nat.cast_sub hin.le, sub_add_cancel, div_self hn]
  apply (div_le_iff₀ ha).mpr
  refine (h.interpole ha.le hb hi hin).trans_eq ?_
  rw [Real.div_rpow hb ha.le, div_mul_eq_mul_div₀,
      eq_div_iff (Real.rpow_pos_of_pos ha _).ne', mul_right_comm,
      ← Real.rpow_add ha, H, Real.rpow_one, mul_comm]

variable {n₁ n₂ R T : ℕ} {Z t P : ℝ} {w p q : ℕ → ℝ}

/-- Deux contributions parcourues en sens opposés entre les mêmes secteurs. -/
theorem ty_polyakov (hR : 1 ≤ R) (hR' : 2*R ≤ n₁)
    (hZ : 0 < Z) (ht : 0 ≤ t) (htZ : t ≤ Z)
    (hs : P ≤ p R + q (n₁-R)) (hp : DoubleCS n₁ p Z t) (hq : DoubleCS n₁ q Z t) :
    P / Z ≤ 2 * (t/Z) ^ ((R:ℝ)/n₁) := by
  have hR₁ : R < n₁ := by omega
  have hpow : (t/Z) ^ (((n₁-R:ℕ):ℝ)/n₁) ≤ (t/Z) ^ ((R:ℝ)/n₁) := by
    apply Real.rpow_le_rpow_of_exponent_ge' (div_nonneg ht hZ.le)
      ((div_le_one hZ).mpr htZ) (by positivity)
    apply div_le_div_of_nonneg_right _ (by positivity)
    exact_mod_cast (show R ≤ n₁-R by omega)
  calc
    _ ≤ (|p R| + |q (n₁-R)|) / Z :=
      div_le_div_of_nonneg_right (hs.trans (add_le_add (le_abs_self _) (le_abs_self _))) hZ.le
    _ ≤ _ := by
      rw [add_div, two_mul]
      exact add_le_add (hp.normalise hZ ht hR hR₁)
        ((hq.normalise hZ ht (by omega) (by omega)).trans hpow)

/-- Dernière interpolation. Le facteur 4 vient de la fermeture du secteur chargé. -/
theorem ty_scalaire_abs (hR : 1 ≤ R) (hR' : 2*R ≤ n₁) (hT : 1 ≤ T) (hT' : T+1 ≤ n₂)
    (hZ : 0 < Z) (ht : 0 ≤ t) (htZ : t ≤ Z) (hP : 0 ≤ P)
    (hs : P ≤ p R + q (n₁-R)) (hp : DoubleCS n₁ p Z t) (hq : DoubleCS n₁ q Z t)
    (hw : DoubleCS n₂ w Z (4*P)) :
    |w T| / Z ≤ 8 ^ ((T:ℝ)/n₂) * (t/Z) ^ (((R:ℝ)*T)/(n₁*n₂)) := by
  have hfour : 0 ≤ 4 * P := by positivity
  have hpoly : 4 * P / Z ≤ 8 * (t/Z) ^ ((R:ℝ)/n₁) := by
    rw [mul_div_assoc]
    have H := ty_polyakov hR hR' hZ ht htZ hs hp hq
    linarith
  calc
    _ ≤ (4 * P / Z) ^ ((T:ℝ)/n₂) := hw.normalise hZ hfour hT hT'
    _ ≤ (8 * (t/Z) ^ ((R:ℝ)/n₁)) ^ ((T:ℝ)/n₂) :=
      Real.rpow_le_rpow (div_nonneg hfour hZ.le) hpoly (by positivity)
    _ = _ := by
      rw [Real.mul_rpow (by norm_num : (0:ℝ) ≤ 8)
            (Real.rpow_nonneg (div_nonneg ht hZ.le) _),
          ← Real.rpow_mul (div_nonneg ht hZ.le), div_mul_div_comm]

/-- The inequality for real numbers. The hypotheses on the three profiles and on the signs are proved for the Haar kernels in the parts below, up to
`TYAube.ty_haar`. The numbers w, p, q and P are not normalised. The ratio t/Z is the electric flux. -/
theorem ty_scalaire (hR : 1 ≤ R) (hR' : 2*R ≤ n₁) (hT : 1 ≤ T) (hT' : T+1 ≤ n₂)
    (hZ : 0 < Z) (ht : 0 ≤ t) (htZ : t ≤ Z) (hP : 0 ≤ P)
    (hs : P ≤ p R + q (n₁-R)) (hp : DoubleCS n₁ p Z t) (hq : DoubleCS n₁ q Z t)
    (hw : DoubleCS n₂ w Z (4*P)) (hwT : 0 ≤ w T) :
    0 ≤ w T / Z ∧ w T / Z ≤ 8 ^ ((T:ℝ)/n₂) * (t/Z) ^ (((R:ℝ)*T)/(n₁*n₂)) := by
  refine ⟨div_nonneg hwT hZ.le, ?_⟩
  simpa only [abs_of_nonneg hwT] using ty_scalaire_abs hR hR' hT hT' hZ ht htZ hP hs hp hq hw


end AubeHolder
end


/- Part MixDef -/

noncomputable section
namespace AubeHolder
open MeasureTheory ChaineHaar.Noyau
variable {X : Type*} [MeasurableSpace X]

/-- Deux arcs de longueurs n−i et i. Utilisé uniquement pour 0 < i < n. -/
def mix (μ : Measure X) (a b : X → X → ℝ) (n i : ℕ) : ℝ :=
  ∫ x, ∫ y, iter μ a (n-i-1) x y * iter μ b (i-1) x y ∂μ ∂μ

end AubeHolder
end


/- Part MixTY -/

/-!
Interpolation between two symmetric kernels on the same space. The convolution acts on the right on each row; its quadratic form is positive for all powers, by
induction in steps of two. The two kernels are not assumed to commute.
-/
noncomputable section
namespace AubeHolder
open MeasureTheory ChaineHaar ChaineHaar.Noyau NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 850000

variable {X : Type*} [MeasurableSpace X] {a b c r : X → X → ℝ}
  (μ : Measure X) [IsProbabilityMeasure μ]

private lemma c_assoc (ha : Borne a) (hb : Borne b) (hc : Borne c) :
    conv μ a (conv μ b c) = conv μ (conv μ a b) c :=
  MassGap.KernelPower.conv_assoc (μ := μ) (bdd_of_borne ha) (bdd_of_borne hb) (bdd_of_borne hc)

private lemma c_pow (ha : Borne a) (i j : ℕ) :
    conv μ (iter μ a i) (iter μ a j) = iter μ a (i+j+1) := by
  simp only [iter_eq_kernelPower]
  exact (MassGap.KernelPower.iter_add (μ := μ) (bdd_of_borne ha) i j).symm

private lemma c_last (ha : Borne a) (i : ℕ) :
    iter μ a (i+1) = conv μ (iter μ a i) a := by
  simpa only [Nat.add_zero, iter] using (c_pow μ ha i 0).symm

omit [IsProbabilityMeasure μ] in
private lemma c_flip (a b : X → X → ℝ) :
    flip (conv μ a b) = conv μ (flip b) (flip a) := by
  funext x y
  simp only [flip, conv, mul_comm (a _ _)]

omit [MeasurableSpace X] in
private lemma eq_flip (sa : ∀ x y, a x y = a y x) : flip a = a :=
  funext fun x => funext fun y => sa y x

private lemma iter_flip (ha : Borne a) (sa : ∀ x y, a x y = a y x) (i : ℕ) :
    flip (iter μ a i) = iter μ a i := by
  induction i with
  | zero => exact eq_flip sa
  | succ i ih =>
    rw [c_last μ ha i, c_flip, eq_flip sa, ih]
    exact (c_last μ ha i).trans rfl

private lemma borne_flip (ha : Borne a) : Borne (flip a) := by
  obtain ⟨A,hA⟩ := ha.borne
  exact ⟨ha.mes.comp measurable_swap, A, fun x y => hA y x⟩

private def produit (μ : Measure X) (a b : X → X → ℝ) :=
  ∫ x, ∫ y, a x y * b x y ∂μ ∂μ

omit [IsProbabilityMeasure μ] in
private lemma produit_symm (a b : X → X → ℝ) :
    produit μ a b = produit μ b a := by
  simp only [produit, mul_comm (a _ _)]

private lemma produit_int (ha : Borne a) (hb : Borne b) :
    Integrable (fun p : X × X => a p.1 p.2 * b p.1 p.2) (μ.prod μ) := by
  obtain ⟨A,hA⟩ := ha.borne
  obtain ⟨B,hB⟩ := hb.borne
  exact MassGap.KernelPower.integrable_mul_of_bdd ha.mes hb.mes
    (Cf := A) (Cg := B) (fun p => hA p.1 p.2) (fun p => hB p.1 p.2)

private lemma produit_flip (ha : Borne a) (hb : Borne b) :
    produit μ a b = produit μ (flip a) (flip b) :=
  integral_integral_swap (μ := μ) (ν := μ)
    (f := fun x y => a x y * b x y) (produit_int μ ha hb)

/-- L'adjoint de la convolution à droite par r est la convolution par rᵀ. -/
private lemma adjoint (ha : Borne a) (hr : Borne r) (sr : ∀ x y, r x y = r y x)
    (hb : Borne b) :
    produit μ (conv μ a r) b = produit μ a (conv μ b r) := by
  change (∫ x, conv μ (conv μ a r) (flip b) x x ∂μ) =
         (∫ x, conv μ a (flip (conv μ b r)) x x ∂μ)
  rw [← c_assoc μ ha hr (borne_flip hb), c_flip, eq_flip sr]

private lemma ferme (ha : Borne a) (sa : ∀ x y, a x y = a y x)
    (hr : Borne r) (sr : ∀ x y, r x y = r y x) :
    produit μ (conv μ a r) a = produit μ r (conv μ a a) := by
  rw [produit_flip μ (arc_conv_borne_aux μ ha hr) ha, c_flip, eq_flip sa, eq_flip sr,
      adjoint μ hr ha sa ha]

private lemma produit_pos (ha : Borne a) (sa : ∀ x y, a x y = a y x) (pa : Positif μ a)
    (k : ℕ) :
    ∀ f : X → X → ℝ, Borne f → 0 ≤ produit μ (conv μ f (iter μ a k)) f := by
  induction k using Nat.twoStepInduction with
  | zero =>
    intro f hf
    apply integral_nonneg
    intro x
    have H := pa (f x) ((bdd_of_borne hf).row x) (by
      obtain ⟨A,hA⟩ := hf.borne
      exact ⟨A, hA x⟩)
    refine H.trans_eq ?_
    change (∫ y, f x y * (∫ z, a y z * f x z ∂μ) ∂μ) =
      ∫ y, (∫ z, f x z * a z y ∂μ) * f x y ∂μ
    congr 1
    funext y
    rw [mul_comm (f x y)]
    simp_rw [sa y, mul_comm (f x _)]
  | one =>
    intro f hf
    change 0 ≤ produit μ (conv μ f (conv μ a a)) f
    rw [c_assoc μ hf ha ha, adjoint μ (arc_conv_borne_aux μ hf ha) ha sa hf]
    exact integral_nonneg fun _ => integral_nonneg fun _ => mul_self_nonneg _
  | more k ih _ =>
    intro f hf
    rw [c_last μ ha (k+1), c_assoc μ hf (iterB μ ha _) ha,
        adjoint μ (arc_conv_borne_aux μ hf (iterB μ ha _)) ha sa hf,
        iter, c_assoc μ hf ha (iterB μ ha _)]
    exact ih _ (arc_conv_borne_aux μ hf ha)

private def lin (t : ℝ) (a b : X → X → ℝ) (x y : X) := t * a x y + b x y

private lemma lin_borne (ha : Borne a) (hb : Borne b) (t : ℝ) :
    Borne (lin t a b) := by
  obtain ⟨A,hA⟩ := ha.borne
  obtain ⟨B,hB⟩ := hb.borne
  refine ⟨(measurable_const.mul ha.mes).add hb.mes, |t| * A + B, fun x y => ?_⟩
  apply (abs_add_le _ _).trans
  rw [abs_mul]
  exact add_le_add (mul_le_mul_of_nonneg_left (hA x y) (abs_nonneg _)) (hB x y)

private lemma c_lin (ha : Borne a) (hb : Borne b) (hr : Borne r) (t : ℝ) :
    conv μ (lin t a b) r = lin t (conv μ a r) (conv μ b r) := by
  funext x y
  have int {f : X → X → ℝ} (hf : Borne f) :
      Integrable (fun z => f x z * r z y) μ :=
    ((MB.paire (u := fun _ => x) (v := id) hf measurable_const measurable_id).mul
      (MB.paire (u := id) (v := fun _ => y) hr measurable_id measurable_const)).int μ
  unfold conv lin
  simp_rw [add_mul, mul_assoc]
  rw [integral_add ((int ha).const_mul t) (int hb), integral_const_mul]

private lemma produit_lin (ha : Borne a) (hb : Borne b) (hr : Borne r) (t : ℝ) :
    produit μ (lin t a b) r = t * produit μ a r + produit μ b r := by
  unfold produit
  rw [← integral_prod _ (produit_int μ (lin_borne ha hb t) hr),
      ← integral_prod _ (produit_int μ ha hr), ← integral_prod _ (produit_int μ hb hr)]
  unfold lin
  simp_rw [add_mul, mul_assoc]
  rw [integral_add ((produit_int μ ha hr).const_mul t) (produit_int μ hb hr), integral_const_mul]

private lemma produit_lin_d (hr : Borne r) (ha : Borne a) (hb : Borne b) (t : ℝ) :
    produit μ r (lin t a b) = t * produit μ r a + produit μ r b := by
  rw [produit_symm, produit_lin μ ha hb hr, produit_symm μ a r, produit_symm μ b r]

private lemma iter_sym (ha : Borne a) (sa : ∀ x y, a x y = a y x) (i : ℕ) (x y : X) :
    iter μ a i x y = iter μ a i y x :=
  congrFun (congrFun (iter_flip μ ha sa i) y) x

/-- Cauchy–Schwarz dans la forme pondérée par a^(k+1).
Les deux profils b et c dans cette étape peuvent être arbitraires. -/
private lemma cs (ha : Borne a) (sa : ∀ x y, a x y = a y x) (pa : Positif μ a)
    (k : ℕ) (hb : Borne b) (hc : Borne c) :
    produit μ (conv μ b (iter μ a k)) c ^ 2 ≤
      produit μ (conv μ b (iter μ a k)) b * produit μ (conv μ c (iter μ a k)) c := by
  let r := iter μ a k
  have hr : Borne r := iterB μ ha k
  have hp := arc_conv_borne_aux μ hb hr
  have hq := arc_conv_borne_aux μ hc hr
  have hquad : ∀ t : ℝ, 0 ≤ produit μ (conv μ b r) b * (t*t) +
      (2 * produit μ (conv μ b r) c)*t + produit μ (conv μ c r) c := by
    intro t
    have H := produit_pos μ ha sa pa k _ (lin_borne hb hc t)
    change 0 ≤ produit μ (conv μ (lin t b c) r) (lin t b c) at H
    rw [c_lin μ hb hc hr, produit_lin μ hp hq (lin_borne hb hc t),
        produit_lin_d μ hp hb hc, produit_lin_d μ hq hb hc,
        adjoint μ hc hr (iter_sym μ ha sa k) hb, produit_symm μ c (conv μ b r)] at H
    linarith only [H]
  have D := discrim_le_zero hquad
  unfold discrim at D
  nlinarith only [D]

private lemma mix_gauche (ha : Borne a) (sa : ∀ x y, a x y = a y x) (pa : Positif μ a)
    (hb : Borne b) (sb : ∀ x y, b x y = b y x) {n i : ℕ} (hi : 0 < i) (hin : 2*i < n) :
    mix μ a b n i ^ 2 ≤ cyc μ a n * |mix μ a b n (2*i)| := by
  have H := cs μ ha sa pa (n-2*i-1) (iterB μ ha (i-1)) (iterB μ hb (i-1))
  have E : produit μ (iter μ a (n-i-1)) (iter μ a (i-1)) = cyc μ a n := by
    unfold produit
    rw [← cyc_deux_arcs μ ha sa, show n-i-1+(i-1)+2=n by omega]
  rw [c_pow μ ha, show i-1+(n-2*i-1)+1=n-i-1 by omega, E,
      ferme μ (iterB μ hb _) (iter_sym μ hb sb _) (iterB μ ha _) (iter_sym μ ha sa _),
      c_pow μ hb, show i-1+(i-1)+1=2*i-1 by omega] at H
  exact H.trans (mul_le_mul_of_nonneg_left (le_abs_self _)
    (cyc_nonneg_psd μ ha sa pa n (by omega)))

omit [IsProbabilityMeasure μ] in
theorem mix_symm (a b : X → X → ℝ) {n i : ℕ} (hi : i ≤ n) :
    mix μ a b n i = mix μ b a n (n-i) := by
  rw [mix, mix, Nat.sub_sub_self hi]
  exact produit_symm μ _ _

/-- Les trois relations de doublement. Le cas 2i=n relève du produit
ordinaire, sans introduire de noyau identité. -/
theorem mix_doubleCS (ha : Borne a) (sa : ∀ x y, a x y = a y x) (pa : Positif μ a)
    (hb : Borne b) (sb : ∀ x y, b x y = b y x) (pb : Positif μ b)
    {n : ℕ} (hn : 2 ≤ n) :
    DoubleCS n (mix μ a b n) (cyc μ a n) (cyc μ b n) where
  gauche i hi hin := mix_gauche μ ha sa pa hb sb hi hin
  milieu i hi hin := by
    subst n
    rw [mix, show 2*i-i-1=i-1 by omega, cyc_pair μ ha sa i hi, cyc_pair μ hb sb i hi]
    exact noyaux_cauchy μ (iterB μ ha _) (iterB μ hb _)
  droite i hin hi := by
    rw [mix_symm μ a b hin.le, mix_symm μ a b (show 2*i-n ≤ n by omega),
        show n-(2*i-n)=2*(n-i) by omega]
    exact mix_gauche μ hb sb pb ha sa (by omega) (by omega)


end AubeHolder
end


/- Part Fibre -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux Limite4D Limite4D.Cylindre AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

abbrev Couleur := Fin 4

def uniforme : Measure Couleur := (4 : ENNReal)⁻¹ • Measure.count

instance proba : IsProbabilityMeasure uniforme := by
  constructor
  norm_num [uniforme,Measure.count_apply_finite, Set.toFinset_univ,Fintype.card_fin]
  exact ENNReal.inv_mul_cancel (by norm_num) (by norm_num)

instance ouvert : uniforme.IsOpenPosMeasure := by
  constructor
  intro s _ h
  obtain ⟨i,hi⟩ := h
  apply ne_of_gt
  refine lt_of_lt_of_le ?_ (measure_mono (Set.singleton_subset_iff.mpr hi))
  simp [uniforme]

theorem somme (f : Couleur → ℝ) :
    (∫ i, f i ∂uniforme) = (∑ i, f i)/4 := by
  have hf : Integrable f Measure.count := by
    have hc : Continuous f := continuous_of_discreteTopology
    exact hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  rw [uniforme, integral_smul_measure,integral_fintype hf]
  norm_num [Measure.real,smul_eq_mul,div_eq_mul_inv,mul_comm]

def v4 (q : Quaternion ℝ) : Couleur → ℝ := ![q.re, q.imI, q.imJ, q.imK]
def coord (q : Gg) : Couleur → ℝ := v4 q
def tr (q : Gg) : ℝ := (q : Quaternion ℝ).re

def uni (i : Couleur) : Quaternion ℝ :=
  ![⟨1,0,0,0⟩, ⟨0,1,0,0⟩, ⟨0,0,1,0⟩, ⟨0,0,0,1⟩] i

def ei (i : Couleur) : Gg := ⟨uni i,by
  constructor <;> apply Quaternion.ext <;> fin_cases i <;>
    norm_num [uni,Quaternion.re_mul, Quaternion.imI_mul,Quaternion.imJ_mul,Quaternion.imK_mul] <;> rfl⟩

lemma tr_sym (p q : Gg) : tr (p * q) = tr (q * p) := by
  change ((p:Quaternion ℝ) * (q:Quaternion ℝ)).re = ((q:Quaternion ℝ) * (p:Quaternion ℝ)).re
  simp only [Quaternion.re_mul]
  ring

lemma tr_inv (p : Gg) : tr (p⁻¹) = tr p := Quaternion.re_star _

lemma tr_pair (p q : Gg) : tr (p * q⁻¹) = tr (q * p⁻¹) := by
  rw [← tr_inv, _root_.mul_inv_rev, inv_inv]

lemma tr_dot (p q : Gg) : tr (p * q⁻¹) = ∑ i, coord p i * coord q i := by
  change ((p:Quaternion ℝ) * star (q:Quaternion ℝ)).re = _
  rw [Fin.sum_univ_four]
  simp [coord,v4,Quaternion.re_mul]

lemma tr_coord (q : Gg) (i : Couleur) : tr (q * (ei i)⁻¹) = coord q i := by
  rw [tr_dot,Fin.sum_univ_four]
  fin_cases i <;> simp [ei,uni,coord,v4]

lemma coord_cont (i : Couleur) : Continuous (fun q => coord q i) := by
  fin_cases i
  · exact Quaternion.continuous_re.comp continuous_subtype_val
  · exact Quaternion.continuous_imI.comp continuous_subtype_val
  · exact Quaternion.continuous_imJ.comp continuous_subtype_val
  · exact Quaternion.continuous_imK.comp continuous_subtype_val

lemma tr_cont : Continuous tr := coord_cont 0

def action (p q x : Gg) := p * x * q⁻¹
lemma orth (p q x y : Gg) :
    tr (action p q x * (action p q y)⁻¹) = tr (x * y⁻¹) := by
  unfold action
  rw [show p*x*q⁻¹*(p*y*q⁻¹)⁻¹ = p*(x*y⁻¹*p⁻¹) by group, tr_sym]
  congr 1
  group

def trans (p q : Gg) (i j : Couleur) : ℝ := coord (action p q (ei j)) i
lemma trans_rev (p q : Gg) (i j : Couleur) :
    trans p q i j = trans p⁻¹ q⁻¹ j i := by
  unfold trans
  rw [← tr_coord,← tr_coord,tr_pair (action ..),← orth p⁻¹ q⁻¹]
  congr 2
  unfold action
  group

lemma action_coord (p q x : Gg) (i : Couleur) :
    (∑ j, trans p q i j * coord x j) = coord (action p q x) i := by
  rw [← tr_coord, tr_pair, ← orth p⁻¹ q⁻¹]
  rw [show action p⁻¹ q⁻¹ (action p q x) = x by unfold action; group, tr_dot]
  exact Finset.sum_congr rfl fun j _ => by rw [trans_rev];rfl

lemma compose (p q s t : Gg) (i j : Couleur) :
    (∑ k, trans p q i k * trans s t k j) = trans (p*s) (q*t) i j := by
  rw [show (∑ k, trans p q i k * trans s t k j) =
    coord (action p q (action s t (ei j))) i from action_coord p q _ i]
  unfold trans action
  rw [_root_.mul_inv_rev];simp only [mul_assoc]

lemma trace_fermee (p q : Gg) :
    (∑ i, trans p q i i) = 4 * (tr p * tr q) := by
  rw [Fin.sum_univ_four]
  have e : (q⁻¹ : Gg).val = star q.val := rfl
  simp only [trans, action, coord, ei, v4, uni, tr]
  simp [Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul]
  rw [e,Quaternion.re_star]
  ring

end TYAube
end


/- Part Releve -/

/-!
Lift of a real kernel to a fibre with four uniform colours, with the real coordinates of the unit quaternion.
-/
noncomputable section
namespace TYAube
open MeasureTheory ChaineHaar ChaineHaar.Noyau NuitHaarTordu AubeFlux AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 900000

variable {X : Type*} [MeasurableSpace X] {k a b : X → X → ℝ} {u v : X → Gg}

def fibre (μ : Measure X) : Measure (X × Couleur) := μ.prod uniforme

instance fibre_proba {μ : Measure X} [IsProbabilityMeasure μ] : IsProbabilityMeasure (fibre μ) := by
  unfold fibre
  infer_instance

def releve (k : X → X → ℝ) (u : X → Gg) (p q : X × Couleur) : ℝ :=
  4 * (coord (u p.1) p.2 * coord (u q.1) q.2) * k p.1 q.1

private lemma mb_moyenne {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y) [IsProbabilityMeasure ν] {F : X × Y → ℝ} (h : MB F) :
    MB (fun x => ∫ y, F (x,y) ∂ν) := by
  obtain ⟨C,hC⟩ := h.bd
  refine ⟨(h.mes.stronglyMeasurable.integral_prod_right' (ν := ν)).measurable,
    C, fun x => ?_⟩
  exact MassGap.KernelPower.abs_integral_le (fun y => hC (x,y))

private lemma mb_paire {Y : Type*} [MeasurableSpace Y] {s t : Y → X}
    (hk : Borne k) (hs : Measurable s) (ht : Measurable t) :
    MB (fun y => k (s y) (t y)) := by
  obtain ⟨C,hC⟩ := hk.borne
  exact ⟨arc_paire_mes hk hs ht,C,fun _ => hC _ _⟩

/-- Fubini, avec les deux variables de couleur à l'intérieur. -/
theorem echange_fibre (μ : Measure X) [IsProbabilityMeasure μ]
    {K : X × Couleur → X × Couleur → ℝ} (hK : Borne K) :
    (∫ p, ∫ q, K p q ∂fibre μ ∂fibre μ) =
    ∫ x, ∫ y, ∫ i, ∫ j, K (x,i) (y,j) ∂uniforme ∂uniforme ∂μ ∂μ := by
  have H := mb_moyenne (fibre μ) (mb_paire hK measurable_fst measurable_snd)
  refine (integral_prod (fun p => ∫ q, K p q ∂fibre μ) (H.int (fibre μ))).trans ?_
  congr 1
  funext x
  have h (i : Couleur) : MB (K (x,i)) := MB.paire hK measurable_const measurable_id
  have E (i : Couleur) : (∫ q, K (x,i) q ∂fibre μ) =
      ∫ y, ∫ j, K (x,i) (y,j) ∂uniforme ∂μ :=
    integral_prod _ ((h i).int (fibre μ))
  simp_rw [E]
  have F : MB (fun p : (Couleur × X) × Couleur => K (x,p.1.1) (p.1.2,p.2)) :=
    mb_paire hK (measurable_const.prodMk measurable_fst.fst)
      (measurable_fst.snd.prodMk measurable_snd)
  exact integral_integral_swap (f := fun i y => ∫ j, K (x,i) (y,j) ∂uniforme)
    ((mb_moyenne uniforme F).int (uniforme.prod μ))

omit [MeasurableSpace X] in
lemma releveS (sk : ∀ x y, k x y = k y x) (u : X → Gg) (p q : X × Couleur) :
    releve k u p q = releve k u q p := by
  unfold releve
  rw [sk p.1 q.1,mul_comm (coord (u p.1) _)]

variable [TopologicalSpace X]

omit [MeasurableSpace X] in
private lemma coord_u (hu : Continuous u) :
    Continuous (fun p : X × Couleur => coord (u p.1) p.2) :=
  continuous_prod_of_discrete_right.mpr fun i => (coord_cont i).comp hu

omit [MeasurableSpace X] in
lemma releve_cont (ck : Continuous (Function.uncurry k)) (hu : Continuous u) :
    Continuous (Function.uncurry (releve k u)) :=
  (continuous_const.mul (((coord_u hu).comp continuous_fst).mul
    ((coord_u hu).comp continuous_snd))).mul
    (ck.comp (continuous_fst.fst.prodMk continuous_snd.fst))

variable [CompactSpace X] [OpensMeasurableSpace X]

private lemma mb_coord_u (hu : Continuous u) :
    MB (fun p : X × Couleur => coord (u p.1) p.2) := by
  obtain ⟨C,hC⟩ := (isCompact_range (coord_u hu).norm).bddAbove
  refine ⟨measurable_from_prod_countable_left (fun i => ((coord_cont i).comp hu).measurable),
    C, fun p => ?_⟩
  rw [← Real.norm_eq_abs]
  exact hC (Set.mem_range_self p)

theorem releveB (hk : Borne k) (hu : Continuous u) : Borne (releve k u) := by
  have h := mb_coord_u hu
  obtain ⟨C,hC⟩ := h.bd
  obtain ⟨B,hB⟩ := hk.borne
  refine ⟨(measurable_const.mul ((h.mes.comp measurable_fst).mul
    (h.mes.comp measurable_snd))).mul (arc_paire_mes hk measurable_fst.fst measurable_snd.fst),
    4 * (C * C) * B, fun p q => ?_⟩
  unfold releve
  rw [abs_mul, abs_mul, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 4)]
  have hC0 := (abs_nonneg _).trans (hC p)
  exact mul_le_mul (mul_le_mul_of_nonneg_left
    (mul_le_mul (hC p) (hC q) (abs_nonneg _) hC0) (by norm_num)) (hB _ _) (abs_nonneg _)
      (by positivity)

private lemma borne_pese {Y : Type*} [MeasurableSpace Y]
    {K : Y → Y → ℝ} {f : Y → ℝ} (hK : Borne K) (hf : MB f) :
    Borne (fun p q => f p * (K p q * f q)) := by
  obtain ⟨B,hB⟩ := hK.borne
  obtain ⟨C,hC⟩ := hf.bd
  refine ⟨(hf.mes.comp measurable_fst).mul (hK.mes.mul (hf.mes.comp measurable_snd)),
    C * (B * C), fun p q => ?_⟩
  rw [abs_mul, abs_mul]
  exact mul_le_mul (hC p)
    (mul_le_mul (hB p q) (hC q) (abs_nonneg _) ((abs_nonneg _).trans (hB p q)))
    (by positivity) ((abs_nonneg _).trans (hC p))

variable (μ : Measure X) [IsProbabilityMeasure μ]

/-- Réduction de la forme quadratique au test de k par la projection
d'une fonction de la fibre sur le vecteur unitaire u. -/
theorem releve_pos (hk : Borne k) (pk : Positif μ k) (hu : Continuous u) :
    Positif (fibre μ) (releve k u) := by
  intro f mf bf
  have hf : MB f := ⟨mf,bf⟩
  let g (x : X) := ∫ i, coord (u x) i * f (x,i) ∂uniforme
  have hg : MB g := mb_moyenne uniforme ((mb_coord_u hu).mul hf)
  have hc (x y : X) :
      (∫ i, ∫ j, f (x,i) * (releve k u (x,i) (y,j) * f (y,j)) ∂uniforme ∂uniforme) =
      4 * (g x * (k x y * g y)) := by
    calc
      _ = ∫ i, ∫ j, 4 * ((coord (u x) i * f (x,i)) *
          (k x y * (coord (u y) j * f (y,j)))) ∂uniforme ∂uniforme := by
        congr 1
        funext i
        congr 1
        funext j
        dsimp only [releve]
        ring
      _ = _ := by
        simp_rw [integral_const_mul, integral_mul_const]
        rfl
  have H := mul_nonneg (by norm_num : (0:ℝ) ≤ 4) (pk g hg.mes hg.bd)
  refine H.trans_eq ?_
  have E := echange_fibre μ (borne_pese (releveB hk hu) hf)
  simp_rw [hc] at E
  rw [← integral_const_mul]
  simp_rw [← integral_const_mul, ← E]

/-- Contraction de deux coordonnées sur la fibre normalisée. -/
lemma moyenne_coord (p q : Gg) :
    (∫ i, 4 * (coord p i * coord q i) ∂uniforme) = tr (p * q⁻¹) := by
  rw [integral_const_mul, somme, tr_dot]
  ring

lemma moyenne_norme (p : Gg) :
    (∫ i, 4 * (coord p i * coord p i) ∂uniforme) = 1 := by
  rw [moyenne_coord,mul_inv_cancel]
  rfl

omit [TopologicalSpace X] [CompactSpace X] [OpensMeasurableSpace X] in
lemma borne_produit (ha : Borne a) (hb : Borne b) : Borne (fun x y => a x y * b x y) := by
  obtain ⟨A,hA⟩ := ha.borne
  obtain ⟨B,hB⟩ := hb.borne
  refine ⟨ha.mes.mul hb.mes,A*B,fun x y => ?_⟩
  rw [abs_mul]
  exact mul_le_mul (hA x y) (hB x y) (abs_nonneg _) ((abs_nonneg _).trans (hA x y))

/-- La convolution sur la fibre contracte une unique copie de la norme
de u à la variable intermédiaire. -/
theorem releve_conv (ha : Borne a) (hb : Borne b) (hu : Continuous u) :
    conv (fibre μ) (releve a u) (releve b u) = releve (conv μ a b) u := by
  funext p q
  have H : MB (fun r => releve a u p r * releve b u r q) :=
    (MB.paire (releveB ha hu) measurable_const measurable_id).mul
      (MB.paire (releveB hb hu) measurable_id measurable_const)
  refine (integral_prod (fun r => releve a u p r * releve b u r q)
    (H.int (fibre μ))).trans ?_
  change (∫ x, ∫ i, releve a u p (x,i) * releve b u (x,i) q ∂uniforme ∂μ) =
      4 * (coord (u p.1) p.2 * coord (u q.1) q.2) * (∫ x, a p.1 x * b x q.1 ∂μ)
  rw [← integral_const_mul]
  congr 1
  funext x
  calc
    _ = ∫ i, 4 * (coord (u x) i * coord (u x) i) *
        (4 * (coord (u p.1) p.2 * coord (u q.1) q.2) * (a p.1 x * b x q.1)) ∂uniforme := by
      congr 1
      funext i
      dsimp only [releve]
      ring
    _ = _ := by rw [integral_mul_const,moyenne_norme,one_mul]

theorem releve_iter (hk : Borne k) (hu : Continuous u) (i : ℕ) :
    iter (fibre μ) (releve k u) i = releve (iter μ k i) u := by
  induction i with
  | zero => rfl
  | succ i ih =>
    rw [iter, ih, iter, releve_conv μ hk (iterB μ hk i) hu]

theorem releve_cyc (hk : Borne k) (hu : Continuous u) {n : ℕ} (hn : 0 < n) :
    cyc (fibre μ) (releve k u) n = cyc μ k n := by
  obtain _|m := n
  · omega
  rw [cyc_succ_diag _ (releveB hk hu), releve_iter μ hk hu, cyc_succ_diag μ hk]
  have H := MB.paire (releveB (iterB μ hk m) hu) measurable_id measurable_id
  refine (integral_prod (fun p => releve (iter μ k m) u p p) (H.int (fibre μ))).trans ?_
  congr 1
  funext x
  change (∫ i, 4 * (coord (u x) i * coord (u x) i) * iter μ k m x x ∂uniforme) = _
  rw [integral_mul_const, moyenne_norme, one_mul]

/-- Les deux contractions indépendantes produisent une demi-trace à chaque
extrémité. Les poids de la mesure uniforme absorbent les deux facteurs 4. -/
theorem releve_mix (ha : Borne a) (hu : Continuous u) (hb : Borne b) (hv : Continuous v)
    (n i : ℕ) :
    mix (fibre μ) (releve a u) (releve b v) n i =
    ∫ x, ∫ y, iter μ a (n-i-1) x y * iter μ b (i-1) x y *
      (tr (u x * (v x)⁻¹) * tr (u y * (v y)⁻¹)) ∂μ ∂μ := by
  rw [mix, releve_iter μ ha hu, releve_iter μ hb hv]
  refine (echange_fibre μ (borne_produit (releveB (iterB μ ha (n-i-1)) hu)
    (releveB (iterB μ hb (i-1)) hv))).trans ?_
  congr 1
  funext x
  congr 1
  funext y
  calc
    _ = ∫ s, ∫ t, (iter μ a (n-i-1) x y * iter μ b (i-1) x y) *
        ((4 * (coord (u x) s * coord (v x) s)) *
         (4 * (coord (u y) t * coord (v y) t))) ∂uniforme ∂uniforme := by
      congr 1
      funext s
      congr 1
      funext t
      dsimp only [releve]
      ring
    _ = _ := by
      simp_rw [integral_const_mul, integral_mul_const, moyenne_coord]
      rw [← integral_const_mul, moyenne_coord]


end TYAube
end


/- Part Projection -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux Limite4D Limite4D.Cylindre AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

open HaarPos
/- Réemploi des lemmes privés d'échange et de Fubini du noyau neutre. -/
theorem aux_mp_refl {S : Type*} [MeasurableSpace S] (m : Measure S) :
    MeasurePreserving (MeasurableEquiv.refl S) m m := by
  refine ⟨measurable_id, ?_⟩
  change Measure.map id m = m
  simp

theorem aux_mp_symm {S T : Type*} [MeasurableSpace S] [MeasurableSpace T]
    {m : Measure S} {n : Measure T} {e : S ≃ᵐ T} (he : MeasurePreserving e m n) :
    MeasurePreserving e.symm n m := by
  refine ⟨e.symm.measurable, ?_⟩
  have hi : (e.symm : T → S) ∘ (e : S → T) = id := by
    funext s
    exact e.symm_apply_apply s
  rw [← he.map_eq, Measure.map_map e.symm.measurable e.measurable, hi, Measure.map_id]

theorem aux_mp_trans {S T U : Type*}
    [MeasurableSpace S] [MeasurableSpace T] [MeasurableSpace U]
    {m : Measure S} {n : Measure T} {k : Measure U}
    {e : S ≃ᵐ T} {d : T ≃ᵐ U}
    (he : MeasurePreserving e m n) (hd : MeasurePreserving d n k) :
    MeasurePreserving (e.trans d) m k :=
  hd.comp he

theorem aux_mp_prod {S S' T T' : Type*}
    [MeasurableSpace S] [MeasurableSpace S'] [MeasurableSpace T] [MeasurableSpace T']
    {m : Measure S} {m' : Measure S'} {n : Measure T} {n' : Measure T'}
    [IsFiniteMeasure m] [IsFiniteMeasure m'] [IsFiniteMeasure n] [IsFiniteMeasure n']
    {e : S ≃ᵐ S'} {d : T ≃ᵐ T'} (he : MeasurePreserving e m m')
    (hd : MeasurePreserving d n n') :
    MeasurePreserving (e.prodCongr d) (m.prod n) (m'.prod n') :=
  he.prod hd

theorem aux_mp_assoc {S T U : Type*}
    [MeasurableSpace S] [MeasurableSpace T] [MeasurableSpace U]
    (m : Measure S) (n : Measure T) (k : Measure U)
    [IsFiniteMeasure m] [IsFiniteMeasure n] [IsFiniteMeasure k] :
    MeasurePreserving (MeasurableEquiv.prodAssoc : (S × T) × U ≃ᵐ S × (T × U))
      ((m.prod n).prod k) (m.prod (n.prod k)) := by
  exact measurePreserving_prodAssoc m n k

theorem aux_mp_comm {S T : Type*} [MeasurableSpace S] [MeasurableSpace T]
    (m : Measure S) (n : Measure T) [IsFiniteMeasure m] [IsFiniteMeasure n] :
    MeasurePreserving (MeasurableEquiv.prodComm : S × T ≃ᵐ T × S)
      (m.prod n) (n.prod m) := by
  refine ⟨(MeasurableEquiv.prodComm : S × T ≃ᵐ T × S).measurable, ?_⟩
  change Measure.map Prod.swap (m.prod n) = n.prod m
  exact Measure.prod_swap

def auxMiddle (X H : Type*) [MeasurableSpace X] [MeasurableSpace H] :
    X × (H × H) ≃ᵐ H × (X × H) :=
  ((MeasurableEquiv.prodAssoc : (X × H) × H ≃ᵐ X × (H × H)).symm.trans
    ((MeasurableEquiv.prodComm : X × H ≃ᵐ H × X).prodCongr
      (MeasurableEquiv.refl H))).trans
    (MeasurableEquiv.prodAssoc : (H × X) × H ≃ᵐ H × (X × H))

def auxShuffle (X H : Type*) [MeasurableSpace X] [MeasurableSpace H] :
    (X × X) × (H × H) ≃ᵐ (X × H) × (X × H) :=
  ((MeasurableEquiv.prodAssoc : (X × X) × (H × H) ≃ᵐ X × (X × (H × H))).trans
    ((MeasurableEquiv.refl X).prodCongr (auxMiddle X H))).trans
    (MeasurableEquiv.prodAssoc : (X × H) × (X × H) ≃ᵐ X × (H × (X × H))).symm

theorem aux_shuffle_preserving {X H : Type*} [MeasurableSpace X] [MeasurableSpace H]
    (μ : Measure X) (ν : Measure H) [IsFiniteMeasure μ] [IsFiniteMeasure ν] :
    MeasurePreserving (auxShuffle X H) ((μ.prod μ).prod (ν.prod ν))
      ((μ.prod ν).prod (μ.prod ν)) := by
  have hm : MeasurePreserving (auxMiddle X H) (μ.prod (ν.prod ν)) (ν.prod (μ.prod ν)) := by
    unfold auxMiddle
    exact aux_mp_trans
      (aux_mp_trans (aux_mp_symm (aux_mp_assoc μ ν ν))
        (aux_mp_prod (aux_mp_comm μ ν) (aux_mp_refl ν)))
      (aux_mp_assoc ν μ ν)
  unfold auxShuffle
  exact aux_mp_trans
    (aux_mp_trans (aux_mp_assoc μ μ (ν.prod ν)) (aux_mp_prod (aux_mp_refl μ) hm))
    (aux_mp_symm (aux_mp_assoc μ ν (μ.prod ν)))



theorem forme_iter_nonneg {X : Type*} [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] {k : X → X → ℝ} (hk : Noyau.Borne k)
    {f : X → ℝ} (hf : Integrable f μ)
    (hp : 0 ≤ ∫ p : X × X, f p.1 * f p.2 * k p.1 p.2 ∂(μ.prod μ)) :
    0 ≤ ∫ x, f x * (∫ y, k x y * f y ∂μ) ∂μ := by
  obtain ⟨C,hC⟩ := hk.borne
  have hi : Integrable (fun p : X × X => f p.1 * f p.2) (μ.prod μ) := hf.mul_prod hf
  have hprod : Integrable (fun p : X × X => f p.1 * f p.2 * k p.1 p.2) (μ.prod μ) := by
    refine (hi.norm.mul_const C).mono' (hi.aestronglyMeasurable.mul
      hk.mes.aestronglyMeasurable) (Filter.Eventually.of_forall fun p => ?_)
    change ‖f p.1 * f p.2 * k p.1 p.2‖ ≤ ‖f p.1 * f p.2‖ * C
    rw [norm_mul, Real.norm_eq_abs (k p.1 p.2)]
    exact mul_le_mul_of_nonneg_left (hC p.1 p.2) (norm_nonneg _)
  refine hp.trans_eq ?_
  rw [integral_prod _ hprod]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  change (∫ y, f x * f y * k x y ∂μ) = f x * (∫ y, k x y * f y ∂μ)
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
  change f x * f y * k x y = f x * (k x y * f y)
  ring



lemma compact_mb {X : Type*} [TopologicalSpace X] [MeasurableSpace X] [OpensMeasurableSpace X] [CompactSpace X]
    {f : X → ℝ} (h : Continuous f) : MB f := by
  obtain ⟨B,hB⟩ := (isCompact_range h.norm).bddAbove
  exact ⟨h.measurable,B,fun p => by rw [← Real.norm_eq_abs]; exact hB (Set.mem_range_self p)⟩

lemma compactB {X : Type*} [TopologicalSpace X] [MeasurableSpace X] [OpensMeasurableSpace X]
    [SecondCountableTopology X] [CompactSpace X] {k : X → X → ℝ}
    (h : Continuous (Function.uncurry k)) : Borne k := by
  obtain ⟨m,B,hB⟩ := compact_mb h
  exact ⟨m,B,fun x y => hB (x,y)⟩

variable {X H : Type} [MeasurableSpace X] [MeasurableSpace H] [TopologicalSpace X] [TopologicalSpace H]
    [CompactSpace X] [CompactSpace H] [OpensMeasurableSpace X] [OpensMeasurableSpace H]
    [SecondCountableTopology X] [SecondCountableTopology H] {ι : Type} [Fintype ι]

theorem gram_charge (μ : Measure X) [IsProbabilityMeasure μ] (v : X → ι → ℝ)
    (hv : ∀ i, Continuous fun x => v x i) (q : X → Gg) (hq : Continuous q)
    (β : ℝ) (hβ : 0 ≤ β) {f : X → ℝ} (hf : MB f) :
    0 ≤ ∫ p : X × X, f p.1 * f p.2 *
      (Real.exp (β * ∑ i, v p.1 i * v p.2 i) * tr (q p.1 * (q p.2)⁻¹)) ∂(μ.prod μ) := by
  let c (i : Couleur) (x : X) := coord (q x) i
  have hc (i) : MB (c i) := compact_mb ((coord_cont i).comp hq)
  have hc' (i) : MB (fun p : X × X => c i p.1 * c i p.2) :=
    (mb_pull (hc i) measurable_fst).mul (mb_pull (hc i) measurable_snd)
  have ha : Continuous (fun p : X × X => Real.exp (β * ∑ i, v p.1 i * v p.2 i)) :=
    (continuous_const.mul (continuous_finsetSum _ (fun i _ =>
      ((hv i).comp continuous_fst).mul ((hv i).comp continuous_snd)))).rexp
  let F (i : Couleur) (p : X × X) := (f p.1 * c i p.1) * (f p.2 * c i p.2) *
    Real.exp (β * ∑ j, v p.1 j * v p.2 j)
  have hF (i) : Integrable (F i) (μ.prod μ) :=
    (((mb_pull (hf.mul (hc i)) measurable_fst).mul
      (mb_pull (hf.mul (hc i)) measurable_snd)).mul (compact_mb ha)).int _
  choose B hB using fun i => (compact_mb (hv i)).bd
  have hb (x : X) (i : ι) : |v x i| ≤ ∑ j, |B j| := by
    refine ((hB i x).trans (le_abs_self _)).trans ?_
    exact Finset.single_le_sum (f:=fun i => |B i|) (fun _ _ => abs_nonneg _) (Finset.mem_univ _)
  have hp (i : Couleur) : 0 ≤ ∫ p, F i p ∂(μ.prod μ) :=
    coeurGram X ι μ v (fun j => (hv j).measurable) _ hb β hβ _ ((hf.mul (hc i)).int μ)
  refine (Finset.sum_nonneg (s := Finset.univ) (fun i _ => hp i)).trans_eq ?_
  rw [← integral_finsetSum _ (fun i _ => hF i)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
  dsimp only [F,c]
  rw [tr_dot,Finset.mul_sum,Finset.mul_sum,Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => by ring

theorem moyenne_positive (μ : Measure X) [IsProbabilityMeasure μ] (ρ : Measure H)
    [IsProbabilityMeasure ρ] (v : X × H → ι → ℝ)
    (hv : ∀ i, Continuous fun x => v x i) (q : X × H → Gg) (hq : Continuous q)
    (β : ℝ) (hβ : 0 ≤ β) {f : X → ℝ} (hf : MB f) :
    0 ≤ ∫ p : X × X, f p.1 * f p.2 *
      (∫ z : H × H, Real.exp (β * ∑ i, v (p.1,z.1) i * v (p.2,z.2) i) *
        tr (q (p.1,z.1) * (q (p.2,z.2))⁻¹) ∂(ρ.prod ρ)) ∂(μ.prod μ) := by
  let F : X × H → ℝ := fun x => f x.1
  have hF : MB F := mb_pull hf measurable_fst
  have hp := gram_charge (μ.prod ρ) v hv q hq β hβ hF
  let G (p : (X × H) × (X × H)) := F p.1 * F p.2 *
    (Real.exp (β * ∑ i, v p.1 i * v p.2 i) * tr (q p.1 * (q p.2)⁻¹))
  have hG : MB G := by
    refine ((mb_pull hF measurable_fst).mul (mb_pull hF measurable_snd)).mul (compact_mb ?_)
    exact ((continuous_const.mul (continuous_finsetSum _ (fun i _ =>
      ((hv i).comp continuous_fst).mul ((hv i).comp continuous_snd)))).rexp).mul
      (tr_cont.comp ((hq.comp continuous_fst).mul (hq.comp continuous_snd).inv))
  let e := auxShuffle X H
  have he := aux_shuffle_preserving μ ρ
  change 0 ≤ ∫ p, G p ∂((μ.prod ρ).prod (μ.prod ρ)) at hp
  rw [← he.integral_comp' G,integral_prod _ ((mb_pull hG he.measurable).int _)] at hp
  apply hp.trans_eq
  refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
  dsimp only
  rw [← integral_const_mul]
  rfl
end TYAube
end


/- Part ChargeBase -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux Limite4D Limite4D.Cylindre AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

variable {a b c : ℕ}
abbrev FibreE (a b c : ℕ) := Etat a b c × Couleur
abbrev Liens (a b c : ℕ) := Lien3 a b c × Couleur


def nue (β : ℝ) (x : Etat a b c) := Real.sqrt (spatial β x)
lemma nue_cont (β : ℝ) : Continuous (nue (a:=a) (b:=b) (c:=c) β) :=
  Real.continuous_sqrt.comp (continuous_poidsGen (pas3 a b c) β)

def champVec (x : FibreE a b c × Temps a b c) (l : Liens a b c) :=
  coord (action (x.2 ((slice3 a b c).src l.1)) (x.2 ((slice3 a b c).dst l.1)) (x.1.1 l.1)) l.2

def spinVec (o r : Site3 a b c) (x : FibreE a b c × Temps a b c) :=
  action (x.2 o) (x.2 r) (ei x.1.2)

lemma champ_cont (i : Liens a b c) :
    Continuous (fun x : FibreE a b c × Temps a b c => champVec x i) := by
  apply (coord_cont i.2).comp
  unfold action
  fun_prop

lemma ei_cont : Continuous ei := continuous_of_discreteTopology

lemma spin_cont (o r : Site3 a b c) : Continuous (spinVec o r) := by
  unfold spinVec action
  have hi : Continuous (fun x : FibreE a b c × Temps a b c => ei x.1.2) :=
    ei_cont.comp continuous_fst.snd
  exact (((continuous_apply o).comp continuous_snd).mul hi).mul ((continuous_apply r).comp continuous_snd).inv

lemma retranche (s t u v x y : Gg) :
    tr (action s t x * (action u v y)⁻¹) = tr (x * (action (s⁻¹*u) (t⁻¹*v) y)⁻¹) := by
  rw [← orth s⁻¹ t⁻¹]
  have e : action s⁻¹ t⁻¹ (action s t x) = x := by unfold action; group
  have g : action s⁻¹ t⁻¹ (action u v y) = action (s⁻¹*u) (t⁻¹*v) y := by unfold action; group
  rw [e,g]

lemma gram_champ (β : ℝ) (x y : FibreE a b c) (s t : Temps a b c) :
    Real.exp (β * ∑ i, champVec (x,s) i * champVec (y,t) i) =
      temporel β x.1 (s⁻¹*t) y.1 := by
  unfold Liens
  rw [Fintype.sum_prod_type,Finset.mul_sum,Real.exp_sum]
  unfold temporel TransfertFini.temporal
  apply Finset.prod_congr rfl
  intro l _
  dsimp only [champVec]
  rw [← tr_dot,retranche]
  unfold WilsonQuat.wilsonW tr action
  simp only [Pi.mul_apply,Pi.inv_apply,_root_.mul_inv_rev,inv_inv,mul_assoc]

lemma gram_spin (o r : Site3 a b c) (x y : FibreE a b c) (s t : Temps a b c) :
    tr (spinVec o r (x,s) * (spinVec o r (y,t))⁻¹) =
      trans ((s⁻¹*t) o) ((s⁻¹*t) r) x.2 y.2 := by
  unfold spinVec trans
  rw [retranche,tr_pair,tr_coord]
  rfl

def nuCharge (β : ℝ) (o r : Site3 a b c) (x y : FibreE a b c) (g : Temps a b c) :=
  temporel β x.1 g y.1 * trans (g o) (g r) x.2 y.2

def projCharge (β : ℝ) (o r : Site3 a b c) (x y : FibreE a b c) :=
  ∫ g, nuCharge β o r x y g ∂mesTemps a b c

def pleinCharge (β : ℝ) (o r : Site3 a b c) (x y : FibreE a b c) :=
  4 * (nue β x.1 * projCharge β o r x y * nue β y.1)

lemma trans_cont : Continuous (fun x : (Gg × Gg) × (Couleur × Couleur) =>
    trans x.1.1 x.1.2 x.2.1 x.2.2) := by
  have ht : Continuous (fun p : Gg × Couleur => coord p.1 p.2) := by
    apply continuous_prod_of_discrete_right.mpr
    intro i
    exact coord_cont i
  exact ht.comp ((((continuous_fst.fst.mul (ei_cont.comp continuous_snd.snd)).mul
    continuous_fst.snd.inv)).prodMk continuous_snd.fst)


abbrev Ds (a b c : ℕ) := (FibreE a b c × FibreE a b c) × Temps a b c
set_option maxHeartbeats 240000 in
lemma t1cont (β : ℝ) (a b c : ℕ) :
    Continuous (fun p : Ds a b c => temporel β p.1.1.1 p.2 p.1.2.1) :=
  tw_cyc_continuous_temporal β a b c (x:=fun p : Ds a b c => p.1.1.1)
     (h:=fun p => p.2) (y:=fun p => p.1.2.1) continuous_fst.fst.fst continuous_snd continuous_fst.snd.fst

lemma coord_discr {X : Type} [TopologicalSpace X] {f : X → Gg} {g : X → Couleur}
    (hf : Continuous f) (hg : Continuous g) :
    Continuous (fun x => coord (f x) (g x)) := by
  have hh : Continuous (fun p : Gg × Couleur => coord p.1 p.2) :=
    continuous_prod_of_discrete_right.mpr coord_cont
  exact hh.comp (hf.prodMk hg)

set_option maxHeartbeats 320000 in
lemma t2cont (o r : Site3 a b c) :
    Continuous (fun p : Ds a b c => trans (p.2 o) (p.2 r) p.1.1.2 p.1.2.2) := by
  have H (i : Site3 a b c) : Continuous (fun p : Ds a b c => p.2 i) :=
    (continuous_apply i).comp continuous_snd
  have hi : Continuous (fun p : Ds a b c => p.1.1.2) := continuous_fst.fst.snd
  have hj : Continuous (fun p : Ds a b c => p.1.2.2) := continuous_fst.snd.snd
  have hk : Continuous (fun p : Ds a b c => action (p.2 o) (p.2 r) (ei p.1.2.2)) :=
    ((H o).mul (ei_cont.comp hj)).mul (H r).inv
  exact (@coord_discr (Ds a b c) _ _ _ hk hi)

set_option maxHeartbeats 240000 in
lemma nuCharge_cont (β : ℝ) (o r : Site3 a b c) :
    Continuous (fun p : Ds a b c => nuCharge β o r p.1.1 p.1.2 p.2) :=
  (t1cont β a b c).mul (t2cont o r)

lemma projCharge_cont (β : ℝ) (o r : Site3 a b c) :
    Continuous (Function.uncurry (projCharge β o r)) := by
  let f := fun (p : FibreE a b c × FibreE a b c) (g : Temps a b c) => nuCharge β o r p.1 p.2 g
  have h : Continuous f.uncurry := nuCharge_cont β o r
  change Continuous (fun x => ∫ y, f x y ∂mesTemps a b c)
  simpa only [Measure.restrict_univ] using
    (continuous_parametric_integral_of_continuous (μ := mesTemps a b c) h (isCompact_univ (X := Temps a b c)))

lemma plein_cont (β : ℝ) (o r : Site3 a b c) :
    Continuous (Function.uncurry (pleinCharge β o r)) :=
  continuous_const.mul ((((nue_cont β).comp continuous_fst.fst).mul (projCharge_cont β o r)).mul
     ((nue_cont β).comp continuous_snd.fst))

lemma plein_borne (β : ℝ) (o r : Site3 a b c) : Borne (pleinCharge β o r) :=
  compactB (plein_cont β o r)


end TYAube
end


/- Part Contraction -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux Limite4D Limite4D.Cylindre AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

open Limite4D.Traversee
variable {X Y Z : Type} [MeasurableSpace X] [MeasurableSpace Y] [MeasurableSpace Z]

lemma permute (μ : Measure X) (ρ : Measure Y) (τ : Measure Z)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ρ] [IsProbabilityMeasure τ]
    (F : X → Y → ℝ) (G : X → Z → ℝ)
    (hF : MB (Function.uncurry F)) (hG : MB (Function.uncurry G)) :
    (∫ x, (∫ y, F x y ∂ρ) * (∫ z, G x z ∂τ) ∂μ) =
      ∫ y, ∫ z, ∫ x, F x y * G x z ∂μ ∂τ ∂ρ := by
  let T (x : X) (y : Y) (z : Z) := F x y * G x z
  have ht : MB (fun p : (X × Y) × Z => T p.1.1 p.1.2 p.2) :=
    (mb_pull hF measurable_fst).mul (mb_pull hG (measurable_fst.fst.prodMk measurable_snd))
  have hs : MB (Function.uncurry (fun x y => ∫ z, T x y z ∂τ)) := mb_int τ
    (f:=fun (a:X × Y) z => T a.1 a.2 z) ht
  simp_rw [← integral_mul_const, ← integral_const_mul]
  rw [swap μ ρ hs]
  apply integral_congr_ae
  filter_upwards with y
  exact swap μ τ (f:=fun x z => F x y * G x z) (mb_pull ht
    ((measurable_fst.prodMk measurable_const).prodMk measurable_snd))

lemma joint (p q u v : Gg) (i j : Couleur) (a b : ℝ) :
    (∫ l, (4 * trans p q i l * a) * (4 * trans u v l j * b) ∂uniforme) =
      4 * trans (p*u) (q*v) i j * (a*b) := by
  rw [somme,← compose]
  simp only [Fin.sum_univ_four]
  ring

lemma liaison (p q x y : Gg) (a b : ℝ) :
    (∫ i, ∫ j, 4 * (coord x i * coord y j) * a *
      (4 * trans p q i j * b) ∂uniforme ∂uniforme) =
      tr (x * q * y⁻¹ * p⁻¹) * b * a := by
  have aux (i : Couleur) :
      (∫ j, 4 * (coord x i * coord y j) * a * (4 * trans p q i j * b) ∂uniforme) =
        4 * coord x i * coord (action p q y) i * b * a := by
    rw [somme,← action_coord]
    simp only [Fin.sum_univ_four]
    ring
  simp_rw [aux]
  rw [somme,show x*q*y⁻¹*p⁻¹ = x * (action p q y)⁻¹ by unfold action;group,tr_dot]
  simp only [Fin.sum_univ_four]
  ring

lemma fermeture (p q : Gg) (a : ℝ) :
    (∫ i, 4 * trans p q i i * a ∂uniforme) = 4 * (tr q * tr p * a) := by
  rw [somme,← Finset.sum_mul,← Finset.mul_sum,trace_fermee]
  ring

variable {a b c n : ℕ}

lemma colonne_cons (z : Site3 a b c) (x : Etat a b c) (g : Temps a b c) (q : Chemin a b c n) :
    colonne z (cons (x,g) q) = g z * colonne z q := by
  simp [colonne,List.ofFn_succ,cons]

lemma colonne_arc (z : Site3 a b c) (x : Etat a b c) (h : IntArc (Etat a b c) (Temps a b c) 0) :
    colonne z (arc x h) = h.1 z := by simp [arc,colonne_cons,colonne]

def couleurArc (β : ℝ) (o r : Site3 a b c) (n : ℕ) (x y : Etat a b c × Couleur) : ℝ :=
  ∫ h, 4 * trans (colonne o (arc x.1 h)) (colonne r (arc x.1 h)) x.2 y.2 *
    chemin (poidsPas β) (arc x.1 h) y.1 ∂tranche (mesTranche a b c) (mesTemps a b c) n


end TYAube
end


/- Part ChargePSD -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux Limite4D Limite4D.Cylindre AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

variable {a b c : ℕ}


lemma moyenne_decouple {H : Type*} [MeasurableSpace H] [Group H] [MeasurableMul₂ H]
    [TopologicalSpace H] [IsTopologicalGroup H] [SecondCountableTopology H] [CompactSpace H]
    [OpensMeasurableSpace H] (ρ : Measure H) [IsProbabilityMeasure ρ] [ρ.IsMulLeftInvariant]
    {h : H → ℝ} (hh : Continuous h) :
    (∫ g, h g ∂ρ) = ∫ z : H × H, h (z.1⁻¹*z.2) ∂(ρ.prod ρ) := by
  have hc : Continuous (fun z : H × H => h (z.1⁻¹*z.2)) :=
    hh.comp (continuous_fst.inv.mul continuous_snd)
  rw [integral_prod _ ((compact_mb hc).int _)]
  simp_rw [integral_mul_left_eq_self h _]
  rw [integral_const,probReal_univ,one_smul]

set_option maxHeartbeats 320000 in
lemma nu_g (β : ℝ) (o r : Site3 a b c) (x y : FibreE a b c) :
    Continuous (nuCharge β o r x y) := by
  have H (i : Site3 a b c) : Continuous (fun g : Temps a b c => g i) := continuous_apply _
  have hx : Continuous (fun g : Temps a b c => action (g o) (g r) (ei y.2)) :=
    ((H o).mul continuous_const).mul (H r).inv
  have ht : Continuous (fun g : Temps a b c => temporel β x.1 g y.1) :=
    tw_cyc_continuous_temporal β a b c (x:=fun _ : Temps a b c => x.1)
     (h:=fun p => p) (y:=fun _ => y.1) continuous_const continuous_id continuous_const
  exact ht.mul (coord_discr hx (continuous_const (y:=x.2)))

set_option maxHeartbeats 320000 in
lemma proj_double (β : ℝ) (o r : Site3 a b c) (x y : FibreE a b c) :
    projCharge β o r x y =
      ∫ z : Temps a b c × Temps a b c, Real.exp (β * ∑ i, champVec (x,z.1) i * champVec (y,z.2) i) *
        tr (spinVec o r (x,z.1) * (spinVec o r (y,z.2))⁻¹) ∂((mesTemps a b c).prod (mesTemps a b c)) := by
  let ρ := mesTemps a b c
  letI : ρ.IsMulLeftInvariant := by
    letI : haarSU2.IsHaarMeasure := by unfold haarSU2;infer_instance
    unfold ρ mesTemps
    infer_instance
  refine (moyenne_decouple ρ (nu_g β o r x y)).trans ?_
  apply integral_congr_ae
  filter_upwards with z
  rw [gram_champ,gram_spin]
  rfl

lemma plein_sym (β : ℝ) (o r : Site3 a b c) (x y : FibreE a b c) :
    pleinCharge β o r x y = pleinCharge β o r y x := by
  have h : projCharge β o r x y = projCharge β o r y x := by
    rw [proj_double,proj_double]
    let ρ := mesTemps a b c
    let f (z : Temps a b c × Temps a b c) :=
      Real.exp (β * ∑ i, champVec (y,z.1) i * champVec (x,z.2) i) *
        tr (spinVec o r (y,z.1) * (spinVec o r (x,z.2))⁻¹)
    refine Eq.trans ?_ (integral_prod_swap (μ:=ρ) (ν:=ρ) f)
    refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
    dsimp only [f,Function.comp_apply,Prod.swap]
    rw [tr_pair]
    simp_rw [mul_comm (champVec (x,z.1) _)]
  unfold pleinCharge
  rw [h];ring

theorem plein_pos (β : ℝ) (hβ : 0 ≤ β) (o r : Site3 a b c) (μ : Measure (FibreE a b c))
    [IsProbabilityMeasure μ] : Positif μ (pleinCharge β o r) := by
  intro f hf hb
  have hfm : MB f := ⟨hf,hb⟩
  apply forme_iter_nonneg μ (plein_borne β o r) (hfm.int _)
  let F (x : FibreE a b c) := f x * nue β x.1
  have hF : MB F := hfm.mul (compact_mb ((nue_cont β).comp continuous_fst))
  have hp := moyenne_positive μ (mesTemps a b c) champVec champ_cont
    (spinVec o r) (spin_cont o r) β hβ hF
  refine (mul_nonneg (show (0:ℝ) ≤ 4 by norm_num) hp).trans_eq ?_
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  dsimp only [F,pleinCharge]
  rw [proj_double]
  ring

lemma plein_pas (β : ℝ) (o r : Site3 a b c) (x y : Etat a b c) (i j : Couleur) :
    pleinCharge β o r (x,i) (y,j) =
      ∫ g : Temps a b c, 4 * trans (g o) (g r) i j * poidsPas β (x,g) y ∂mesTemps a b c := by
  unfold pleinCharge projCharge nuCharge nue
  rw [← integral_const_mul,← integral_mul_const,← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun g => ?_)
  dsimp only [poidsPas]
  ring

end TYAube
end


/- Part Convo -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux Limite4D Limite4D.Cylindre AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 360000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

open Limite4D.Traversee
variable {a b c n : ℕ}
abbrev interieur (a b c n : ℕ) := IntArc (Etat a b c) (Temps a b c) n

def arcQ (β : ℝ) (o r : Site3 a b c) (n : ℕ) (x y : FibreE a b c) (h : interieur a b c n) :=
  4 * trans (colonne o (arc x.1 h)) (colonne r (arc x.1 h)) x.2 y.2 *
    chemin (poidsPas β) (arc x.1 h) y.1

def premierQ (β : ℝ) (o r : Site3 a b c) (x y : FibreE a b c) (h : Temps a b c) :=
  4 * trans (h o) (h r) x.2 y.2 * poidsPas β (x.1,h) y.1

lemma mb4 {Z : Type} [MeasurableSpace Z] {p q : Z → Gg} {i j : Z → Couleur}
    (A : Gg → Gg → Couleur → Couleur → ℝ)
    (hA : Continuous (fun t : (Gg × Gg) × (Couleur × Couleur) =>
        A t.1.1 t.1.2 t.2.1 t.2.2))
    (hp : Measurable p) (hq : Measurable q) (hi : Measurable i) (hj : Measurable j) :
    MB (fun z => 4 * A (p z) (q z) (i z) (j z)) :=
  (mb_const 4).mul (mb_pull (compact_mb hA) ((hp.prodMk hq).prodMk (hi.prodMk hj)))

lemma trans_mb {Z : Type} [MeasurableSpace Z] {p q : Z → Gg} {i j : Z → Couleur}
    (hp : Measurable p) (hq : Measurable q) (hi : Measurable i) (hj : Measurable j) :
    MB (fun z => 4 * trans (p z) (q z) (i z) (j z)) :=
  mb4 trans trans_cont hp hq hi hj

lemma arcQ_mb {Z : Type} [MeasurableSpace Z] (β : ℝ) (o r : Site3 a b c)
    {x y : Z → FibreE a b c} {p : Z → interieur a b c n}
    (hx : Measurable x) (hy : Measurable y) (hp : Measurable p) :
    MB (fun z => arcQ β o r n (x z) (y z) (p z)) := by
  have ha := arc_mes hx.fst hp
  exact (trans_mb ((colonne_cont (n+1) o).measurable.comp ha)
    ((colonne_cont (n+1) r).measurable.comp ha) hx.snd hy.snd).mul
      (chemin_mb (pas_haar β a b c).mb ha hy.fst)

lemma premierQ_mb {Z : Type} [MeasurableSpace Z] (β : ℝ) (o r : Site3 a b c)
    {x y : Z → FibreE a b c} {p : Z → Temps a b c}
    (hx : Measurable x) (hy : Measurable y) (hp : Measurable p) :
    MB (fun z => premierQ β o r (x z) (y z) (p z)) :=
by
  let f : Chemin a b c 0 := fun j => Fin.elim0 j
  have h : MB (fun z => arcQ β o r 0 (x z) (y z) (p z, f)) :=
    arcQ_mb β o r hx hy (hp.prodMk measurable_const)
  have he (z : Z) : arcQ β o r 0 (x z) (y z) (p z, f) = premierQ β o r (x z) (y z) (p z) := by
    unfold arcQ
    rw [colonne_arc,colonne_arc]
    simp only [arc,chemin_seul]
    rfl
  simp_rw [he] at h
  exact h

lemma arcQ_join (β : ℝ) (o r : Site3 a b c) (x y : FibreE a b c) (u : Etat a b c)
    (g : Temps a b c) (p : interieur a b c n) :
    (∫ l, premierQ β o r x (u,l) g * arcQ β o r n (u,l) y p ∂uniforme) =
       arcQ β o r (n+1) x y (g,arc u p) := by
  change _ = 4 * trans (colonne o (cons (x.1,g) (arc u p))) (colonne r (cons (x.1,g) (arc u p))) x.2 y.2 *
    chemin (poidsPas β) (cons (x.1,g) (arc u p)) y.1
  rw [colonne_cons,colonne_cons,chemin_cons,premier_arc]
  exact joint (g o) (g r) (colonne o (arc u p)) (colonne r (arc u p)) x.2 y.2 (poidsPas β (x.1,g) u) (chemin (poidsPas β) (arc u p) y.1)

lemma couleur_zero (β : ℝ) (o r : Site3 a b c) (x y : FibreE a b c) :
    couleurArc β o r 0 x y = ∫ g, premierQ β o r x y g ∂mesTemps a b c := by
  have hc : MB (fun p => arcQ β o r 0 x y p) := arcQ_mb β o r
    measurable_const measurable_const measurable_id
  change (∫ p, arcQ β o r 0 x y p ∂tranche (mesTranche a b c) (mesTemps a b c) 0) = _
  rw [tranche, integral_prod _ (hc.int _)]
  simp only [arcQ,colonne_arc]
  simp only [arc,chemin_seul,integral_const,probReal_univ,one_smul]
  rfl

lemma couleur_succ (β : ℝ) (o r : Site3 a b c) (n : ℕ) (x y : FibreE a b c) :
    couleurArc β o r (n+1) x y =
      ∫ u, (∫ g, premierQ β o r x u g ∂mesTemps a b c) * couleurArc β o r n u y
        ∂fibre (mesTranche a b c) := by
  let μ := mesTranche a b c
  let ρ := mesTemps a b c
  letI : IsProbabilityMeasure μ := by unfold μ mesTranche;infer_instance
  let f := arcQ β o r (n+1) x y
  have hf : MB f := arcQ_mb β o r measurable_const measurable_const measurable_id
  have ha : MB (fun u : FibreE a b c => ∫ g, premierQ β o r x u g ∂ρ) :=
    mb_int ρ (f:=fun u => premierQ β o r x u)
      (premierQ_mb β o r measurable_const measurable_fst measurable_snd)
  have hb : MB (fun u : FibreE a b c => couleurArc β o r n u y) :=
    mb_int (tranche μ ρ n) (f:=fun u => arcQ β o r n u y)
      (arcQ_mb β o r measurable_fst measurable_const measurable_snd)
  change (∫ p, f p ∂tranche μ ρ (n+1)) = _
  rw [tranche,integral_prod _ (hf.int _),fibre,integral_prod _ ((ha.mul hb).int _)]
  have he (g : Temps a b c) :
      (∫ p, f (g,p) ∂piN (μ.prod ρ) (n+1)) =
        ∫ u, ∫ p, f (g,arc u p) ∂tranche μ ρ n ∂μ :=
    pi_arc μ ρ (mb_pull hf (measurable_const.prodMk measurable_id))
  simp_rw [he]
  have hi : MB (fun t : Temps a b c × Etat a b c =>
      ∫ p, f (t.1,arc t.2 p) ∂tranche μ ρ n) :=
    mb_int _ (f:=fun t : Temps a b c × Etat a b c => fun p => f (t.1,arc t.2 p))
      (mb_pull hf (measurable_fst.fst.prodMk (arc_mes measurable_fst.snd measurable_snd)))
  rw [swap ρ μ (f := fun g u => ∫ p, f (g,arc u p) ∂tranche μ ρ n) hi]
  congr 1
  funext u
  exact (by
    have H := permute uniforme ρ (tranche μ ρ n) (fun l => premierQ β o r x (u,l))
       (fun l => arcQ β o r n (u,l) y)
       (premierQ_mb β o r measurable_const (measurable_const.prodMk measurable_fst) measurable_snd)
       (arcQ_mb β o r (measurable_const.prodMk measurable_fst) measurable_const measurable_snd)
    simp_rw [arcQ_join] at H
    exact H.symm)

end TYAube
end


/- Part ExtensionSecteurs -/

/- Part Actions -/

/-! Composition sur les fonctions mesurables bornées. -/
noncomputable section
namespace AubePos
open MeasureTheory ChaineHaar.Noyau NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {a b d : X → X → ℝ} {f g : X → ℝ}

lemma bdd (ha : Borne a) : MassGap.KernelPower.Bdd a := ⟨ha.mes,ha.borne⟩

lemma ligne (hf : MB f) : Borne (fun x _ => f x) := by
  obtain ⟨M,hM⟩ := hf.bd
  exact ⟨hf.mes.comp measurable_fst, M, fun x _ => hM x⟩

lemma colonne (hf : MB f) : Borne (fun _ x => f x) := by
  obtain ⟨M,hM⟩ := hf.bd
  exact ⟨hf.mes.comp measurable_snd, M, fun _ x => hM x⟩

lemma assoc (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Borne a) (hb : Borne b) (hd : Borne d) :
    conv μ a (conv μ b d) = conv μ (conv μ a b) d :=
  MassGap.KernelPower.conv_assoc (bdd ha) (bdd hb) (bdd hd)

omit [IsProbabilityMeasure μ] in
lemma transpose (ha : ∀ x y, a x y = a y x) (hb : ∀ x y, b x y = b y x) (x y : X) :
    conv μ a b x y = conv μ b a y x := by
  unfold conv
  apply integral_congr_ae
  filter_upwards with z
  rw [ha x z, hb z y, mul_comm]

lemma agit_comp (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Borne a) (hb : Borne b) (hf : MB f) :
    agit μ (conv μ a b) f = agit μ a (agit μ b f) := by
  funext x
  exact congrFun (congrFun (assoc μ ha hb (ligne hf)).symm x) x

def dot (μ : Measure X) (f g : X → ℝ) : ℝ := ∫ x, f x * g x ∂μ

omit [IsProbabilityMeasure μ] in
lemma dot_comm (μ : Measure X) (f g : X → ℝ) : dot μ f g = dot μ g f := by
  simp only [dot, mul_comm]

omit [IsProbabilityMeasure μ] in
lemma dot_nn (μ : Measure X) (f : X → ℝ) : 0 ≤ dot μ f f :=
  integral_nonneg fun _ => mul_self_nonneg _

lemma adjoint (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Borne a) (sa : ∀ x y, a x y = a y x) (hf : MB f) (hg : MB g) :
    dot μ f (agit μ a g) = dot μ (agit μ a f) g := by
  obtain ⟨p⟩ := nonempty_of_isProbabilityMeasure μ
  have e := congrFun (congrFun (assoc μ (colonne hf) ha (ligne hg)) p) p
  have r : conv μ (fun _ x => f x) a p = agit μ a f := by
    funext y
    unfold conv agit
    apply integral_congr_ae
    filter_upwards with x
    rw [sa x y, mul_comm]
  change dot μ f (agit μ a g) = dot μ (conv μ (fun _ x => f x) a p) g at e
  rwa [r] at e

def dif (c : ℝ) (f g : X → ℝ) : X → ℝ := fun x => c * f x - g x

lemma dif_mb (hf : MB f) (hg : MB g) (c : ℝ) : MB (dif c f g) := by
  obtain ⟨A,hA⟩ := hf.bd
  obtain ⟨B,hB⟩ := hg.bd
  refine ⟨(measurable_const.mul hf.mes).sub hg.mes, |c| * A + B, fun x => ?_⟩
  refine (abs_sub _ _).trans (add_le_add ?_ (hB x))
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left (hA x) (abs_nonneg _)

lemma dot_dif (μ : Measure X) [IsProbabilityMeasure μ] {h : X → ℝ}
    (hf : MB f) (hg : MB g) (hh : MB h) (c : ℝ) :
    dot μ (dif c f g) h = c * dot μ f h - dot μ g h := by
  simp only [dot, dif, sub_mul, mul_assoc]
  rw [integral_sub (((hf.mul hh).int μ).const_mul _) ((hg.mul hh).int μ), integral_const_mul]

lemma dif_dot (μ : Measure X) [IsProbabilityMeasure μ] {h : X → ℝ}
    (hf : MB f) (hg : MB g) (hh : MB h) (c : ℝ) :
    dot μ h (dif c f g) = c * dot μ h f - dot μ h g := by
  rw [dot_comm, dot_dif μ hf hg hh, dot_comm μ f, dot_comm μ g]

lemma agit_dif (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Borne a) (hf : MB f) (hg : MB g) (c : ℝ) :
    agit μ a (dif c f g) = dif c (agit μ a f) (agit μ a g) := by
  funext x
  exact dif_dot μ hf hg (MB.paire (u := fun _ => x) (v := id) ha measurable_const measurable_id) c

lemma hs_ligne (μ : Measure X) [IsProbabilityMeasure μ] (f : X → ℝ) :
    hs μ (fun x _ => f x) = dot μ f f := by
  simp [hs, dot, sq, integral_const, Measure.real, measure_univ]

/-- Une seule constante majorante sera conservée par tous les retraits. -/
def Majorant (μ : Measure X) (a : X → X → ℝ) (c : ℝ) : Prop :=
  ∀ f : X → ℝ, MB f → dot μ f (agit μ a f) ≤ c * dot μ f f

lemma maj_initial (μ : Measure X) [IsProbabilityMeasure μ] (ha : Borne a) :
    Majorant μ a (1 + hs μ a) := by
  intro f hf
  let g := agit μ a f
  have hg : MB g := agit_mb ha hf
  have h : hs μ (fun x _ => g x) ≤ hs μ a * hs μ (fun x _ => f x) :=
    MassGap.KernelPower.hs_conv_le_mul (bdd ha) (bdd (ligne hf))
  rw [hs_ligne, hs_ligne] at h
  have hh := dot_nn μ (dif 1 f g)
  rw [dot_dif μ hf hg (dif_mb hf hg 1), dif_dot μ hf hg hf,
    dif_dot μ hf hg hg, dot_comm μ g f] at hh
  change dot μ f g ≤ _
  linarith only [dot_nn μ f, dot_nn μ g, hh, h]

lemma contraction (ha : Borne a) (sa : ∀ x y, a x y = a y x)
    (pa : Positif μ a) {c : ℝ} (hc : 0 < c) (ma : Majorant μ a c) (hf : MB f) :
    dot μ (agit μ a f) (agit μ a f) ≤ c * dot μ f (agit μ a f) := by
  let g := agit μ a f
  have hg : MB g := agit_mb ha hf
  have hh : MB (agit μ a g) := agit_mb ha hg
  have hq : 0 ≤ dot μ (dif c f g) (agit μ a (dif c f g)) :=
    pa _ (dif_mb hf hg c).mes (dif_mb hf hg c).bd
  rw [agit_dif μ ha hf hg, dot_dif μ hf hg (dif_mb hg hh c),
    dif_dot μ hg hh hf, dif_dot μ hg hh hg, adjoint μ ha sa hf hg] at hq
  change 0 ≤ c * (c * dot μ f g - dot μ g g) -
    (c * dot μ g g - dot μ g (agit μ a g)) at hq
  change dot μ g g ≤ c * dot μ f g
  apply le_of_mul_le_mul_left _ hc
  linarith only [ma g hg, hq]

end AubePos
end

/- Part Retrait -/

/-! Retrait positif sur le premier noyau. -/
noncomputable section
namespace AubePos
open MeasureTheory ChaineHaar.Noyau NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {a b d : X → X → ℝ} {f : X → ℝ}

def retire (c : ℝ) (a d : X → X → ℝ) (x y : X) := a x y - c * d x y

lemma retire_borne (ha : Borne a) (hd : Borne d) (c : ℝ) : Borne (retire c a d) := by
  obtain ⟨A,hA⟩ := ha.borne
  obtain ⟨D,hD⟩ := hd.borne
  refine ⟨ha.mes.sub (measurable_const.mul hd.mes), A + |c| * D, fun x y => ?_⟩
  refine (abs_sub _ _).trans (add_le_add (hA x y) ?_)
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left (hD x y) (abs_nonneg _)

lemma retire_conv (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Borne a) (hd : Borne d) (hb : Borne b) (c : ℝ) :
    conv μ (retire c a d) b = retire c (conv μ a b) (conv μ d b) := by
  funext x z
  have b₀ : MB (fun y => b y z) := MB.paire hb measurable_id measurable_const
  have a₀ : MB (a x) := MB.paire ha measurable_const measurable_id
  have d₀ : MB (d x) := MB.paire hd measurable_const measurable_id
  simp only [conv, retire, sub_mul, mul_assoc]
  rw [integral_sub ((a₀.mul b₀).int μ) (((d₀.mul b₀).int μ).const_mul _),
    integral_const_mul]

def diag (μ : Measure X) (a : X → X → ℝ) : ℝ := ∫ x, a x x ∂μ

lemma retire_diag (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Borne a) (hd : Borne d) (c : ℝ) :
    diag μ (retire c a d) = diag μ a - c * diag μ d := by
  have i₁ : Integrable (fun x => a x x) μ := (MB.paire ha measurable_id measurable_id).int μ
  have i₂ : Integrable (fun x => d x x) μ := (MB.paire hd measurable_id measurable_id).int μ
  unfold diag retire
  rw [integral_sub i₁ (i₂.const_mul _), integral_const_mul]

def residu (μ : Measure X) (a : X → X → ℝ) (c : ℝ) :=
  retire c⁻¹ a (conv μ a a)

lemma residu_borne (μ : Measure X) [IsProbabilityMeasure μ] (ha : Borne a) (c : ℝ) :
    Borne (residu μ a c) :=
  retire_borne ha (arc_conv_borne_aux μ ha ha) _

omit [IsProbabilityMeasure μ] in
lemma residu_symm (μ : Measure X) (sa : ∀ x y, a x y = a y x) (c : ℝ) (x y : X) :
    residu μ a c x y = residu μ a c y x := by
  unfold residu retire
  rw [sa x y, transpose sa sa x y]

lemma residu_forme (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Borne a) (sa : ∀ x y, a x y = a y x) (hf : MB f) (c : ℝ) :
    dot μ f (agit μ (residu μ a c) f) =
      dot μ f (agit μ a f) - c⁻¹ * dot μ (agit μ a f) (agit μ a f) := by
  have hr : agit μ (residu μ a c) f =
      fun x => agit μ a f x - c⁻¹ * agit μ (conv μ a a) f x := by
    funext x
    exact congrFun (congrFun (retire_conv μ ha (arc_conv_borne_aux μ ha ha) (ligne hf) c⁻¹) x) x
  have hg : MB (agit μ a f) := agit_mb ha hf
  have hh : MB (agit μ a (agit μ a f)) := agit_mb ha hg
  rw [hr, agit_comp μ ha ha hf, ← adjoint μ ha sa hf hg]
  simp only [dot, mul_sub, mul_left_comm (f _) c⁻¹]
  rw [integral_sub ((hf.mul hg).int μ) (((hf.mul hh).int μ).const_mul _), integral_const_mul]

lemma residu_positif (ha : Borne a) (sa : ∀ x y, a x y = a y x)
    (pa : Positif μ a) {c : ℝ} (hc : 0 < c) (ma : Majorant μ a c) :
    Positif μ (residu μ a c) := by
  intro f hfm hfb
  have hf : MB f := ⟨hfm,hfb⟩
  change 0 ≤ dot μ f (agit μ (residu μ a c) f)
  rw [residu_forme μ ha sa hf, sub_nonneg]
  exact (inv_mul_le_iff₀ hc).mpr (contraction ha sa pa hc ma hf)

lemma residu_maj (ha : Borne a) (sa : ∀ x y, a x y = a y x)
    {c : ℝ} (hc : 0 < c) (ma : Majorant μ a c) :
    Majorant μ (residu μ a c) c := by
  intro f hf
  rw [residu_forme μ ha sa hf]
  exact (sub_le_self _ (mul_nonneg (inv_nonneg.mpr hc.le) (dot_nn μ _))).trans (ma f hf)

lemma residu_trace (μ : Measure X) [IsProbabilityMeasure μ]
    (ha : Borne a) (sa : ∀ x y, a x y = a y x) (c : ℝ) :
    diag μ (residu μ a c) = diag μ a - c⁻¹ * hs μ a := by
  have he : diag μ (conv μ a a) = hs μ a := by
    unfold diag hs conv
    apply integral_congr_ae
    filter_upwards with x
    apply integral_congr_ae
    filter_upwards with y
    rw [sa y x, sq]
  rw [residu, retire_diag μ ha (arc_conv_borne_aux μ ha ha), he]

def prod (μ : Measure X) (a b : X → X → ℝ) : ℝ :=
  ∫ x, ∫ y, a x y * b x y ∂μ ∂μ

omit [IsProbabilityMeasure μ] in
lemma prod_diag (μ : Measure X) (a : X → X → ℝ) (sb : ∀ x y, b x y = b y x) :
    prod μ a b = diag μ (conv μ a b) := by
  unfold prod diag conv
  apply integral_congr_ae
  filter_upwards with x
  apply integral_congr_ae
  filter_upwards with y
  rw [sb x y]

lemma carre_positif (ha : Borne a) (hb : Borne b) (sa : ∀ x y, a x y = a y x)
    (sb : ∀ x y, b x y = b y x) (pb : Positif μ b) :
    0 ≤ diag μ (conv μ (conv μ a a) b) := by
  rw [← assoc μ ha ha hb]
  have hd := arc_conv_borne_aux μ ha hb
  obtain ⟨A,hA⟩ := ha.borne
  obtain ⟨D,hD⟩ := hd.borne
  have hm : Measurable (Function.uncurry (fun x y => a x y * conv μ a b y x)) :=
    ha.mes.mul (hd.mes.comp measurable_swap)
  have hc (x y : X) : |a x y * conv μ a b y x| ≤ A * D := by
    rw [abs_mul]
    exact mul_le_mul (hA x y) (hD y x) (abs_nonneg _) ((abs_nonneg _).trans (hA x y))
  change 0 ≤ ∫ x, ∫ y, a x y * conv μ a b y x ∂μ ∂μ
  rw [MassGap.KernelPower.swap_bdd hm hc]
  apply integral_nonneg
  intro y
  have hf : MB (fun x => a x y) := MB.paire ha measurable_id measurable_const
  have e (x : X) : conv μ a b y x = conv μ b a x y := transpose sa sb y x
  simp_rw [e]
  exact pb _ hf.mes hf.bd

lemma residu_prod (ha : Borne a) (hb : Borne b) (sa : ∀ x y, a x y = a y x)
    (sb : ∀ x y, b x y = b y x) (pb : Positif μ b) {c : ℝ} (hc : 0 < c) :
    prod μ (residu μ a c) b ≤ prod μ a b := by
  have hd := arc_conv_borne_aux μ ha ha
  rw [prod_diag μ _ sb, prod_diag μ a sb, residu, retire_conv μ ha hd hb,
    retire_diag μ (arc_conv_borne_aux μ ha hb) (arc_conv_borne_aux μ hd hb)]
  exact sub_le_self _ (mul_nonneg (inv_nonneg.mpr hc.le) (carre_positif ha hb sa sb pb))

end AubePos
end

/- Part DiagSupport -/

/-! La trace reste positive pour une probabilité de support arbitraire. -/
noncomputable section
namespace AubePos
open MeasureTheory ChaineHaar.Noyau NuitHaarTordu AubeFlux Set Topology
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {a b k : X → X → ℝ}

/-- Variante de AubeFlux.diagonale limitée au support de μ. -/
theorem diag_support [TopologicalSpace X] [OpensMeasurableSpace X] 
    (hk : Borne k) (hc : Continuous (Function.uncurry k)) (hp : Positif μ k)
    (x : X) (hxμ : x ∈ μ.support) : 0 ≤ k x x := by
  by_contra! h
  let c := k x x / 2
  have hc' : c < 0 := by unfold c; linarith
  have hv : {p : X × X | k p.1 p.2 < c} ∈ 𝓝 (x,x) :=
    (isOpen_lt hc continuous_const).mem_nhds (show k x x < c by unfold c; linarith)
  obtain ⟨A,hA,B,hB,hAB⟩ := mem_nhds_prod_iff.mp hv
  obtain ⟨V,hV,ho,hx⟩ := mem_nhds_iff.mp (Filter.inter_mem hA hB)
  have cut (y : X) (hy : y ∈ V) (z : X) (hz : z ∈ V) : k y z ≤ c :=
    le_of_lt (show k y z < c from hAB (a:=(y,z)) ⟨(hV hy).1,(hV hz).2⟩)
  have hm := ho.measurableSet
  have hv0 : 0 < μ.real V := ENNReal.toReal_pos ((Measure.mem_support_iff_forall x).mp hxμ V (ho.mem_nhds hx)).ne' (measure_ne_top μ _)
  let f : X → ℝ := V.indicator (fun _ => 1)
  have hf : MB f := by
    refine ⟨measurable_const.indicator hm,1,fun y => ?_⟩
    by_cases hy : y ∈ V <;> simp [f,hy]
  have hin (y : X) (hy : y ∈ V) : agit μ k f y ≤ μ.real V * c := by
    have e : (fun z => k y z * f z) = V.indicator (k y) := by
      funext z; by_cases hz : z ∈ V <;> simp [f,hz]
    unfold agit
    rw [e, integral_indicator hm]
    have hb : MB (k y) := MB.paire hk measurable_const measurable_id
    refine (setIntegral_mono_on (hb.int μ).integrableOn (integrable_const c).integrableOn hm (cut y hy)).trans_eq ?_
    rw [setIntegral_const,smul_eq_mul]
  have hout : 0 ≤ ∫ y in V, agit μ k f y ∂μ := by
    rw [← integral_indicator hm]
    have e : V.indicator (agit μ k f) = fun y => f y * agit μ k f y := by
      funext y; by_cases hy : y ∈ V <;> simp [f,hy]
    rw [e]
    exact hp f hf.mes hf.bd
  have hup := hout.trans (setIntegral_mono_on ((agit_mb hk hf).int μ).integrableOn
    (integrable_const (μ.real V * c)).integrableOn hm hin)
  rw [setIntegral_const,smul_eq_mul] at hup
  exact (mul_neg_of_pos_of_neg hv0 (mul_neg_of_pos_of_neg hv0 hc')).not_ge hup

variable [TopologicalSpace X] [OpensMeasurableSpace X] [SecondCountableTopology X]

lemma diag_nn (ha : Borne a) (ca : Continuous (Function.uncurry a)) (pa : Positif μ a) :
    0 ≤ diag μ a := by
  apply integral_nonneg_of_ae
  filter_upwards [Measure.support_mem_ae (μ := μ)] with x hx
  exact diag_support ha ca pa x hx

variable [CompactSpace X] [T2Space X]
lemma conv_cont (μ : Measure X) [IsProbabilityMeasure μ]
    (ca : Continuous (Function.uncurry a)) (cb : Continuous (Function.uncurry b)) :
    Continuous (Function.uncurry (conv μ a b)) := by
  let f (p : X × X) (z : X) := a p.1 z * b z p.2
  have hc : Continuous f.uncurry :=
    (ca.comp ((continuous_fst.comp continuous_fst).prodMk continuous_snd)).mul
      (cb.comp (continuous_snd.prodMk (continuous_snd.comp continuous_fst)))
  change Continuous (fun p : X × X => ∫ z, f p z ∂μ)
  simpa only [Measure.restrict_univ] using
    (continuous_parametric_integral_of_continuous (μ := μ) hc (isCompact_univ (X := X)))

lemma residu_cont (μ : Measure X) [IsProbabilityMeasure μ]
    (ca : Continuous (Function.uncurry a)) (c : ℝ) :
    Continuous (Function.uncurry (residu μ a c)) :=
  ca.sub (continuous_const.mul (conv_cont μ ca ca))

end AubePos
end

/- Part ProduitPos -/

/-! Deux noyaux positifs de forme ont un produit de Hilbert–Schmidt positif. -/
noncomputable section
namespace AubePos
open MeasureTheory ChaineHaar.Noyau NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {a b : X → X → ℝ}

omit [IsProbabilityMeasure μ] in
lemma hs_nn (μ : Measure X) (k : X → X → ℝ) : 0 ≤ hs μ k :=
  integral_nonneg fun _ => integral_nonneg fun _ => sq_nonneg _

lemma perte (ha : Borne a) (hb : Borne b) {r : ℝ} (hr : r < 0)
    (hi : prod μ a b ≤ r) :
    r^2 / (1 + hs μ b) ≤ hs μ a := by
  apply (div_le_iff₀ (by linarith only [hs_nn μ b] : 0 < 1 + hs μ b)).mpr
  have he : r^2 ≤ (prod μ a b)^2 := by
    simpa only [neg_sq] using pow_le_pow_left₀ (neg_nonneg.mpr hr.le) (neg_le_neg hi) 2
  exact he.trans ((noyaux_cauchy μ ha hb).trans
    (mul_le_mul_of_nonneg_left (le_add_of_nonneg_left zero_le_one) (hs_nn μ a)))

variable [TopologicalSpace X] [OpensMeasurableSpace X] [SecondCountableTopology X]
  [CompactSpace X] [T2Space X]

/-- Si le produit est inférieur à un réel négatif r, on peut retirer
autant de fois que souhaité une quantité de trace minorée uniformément. -/
lemma repeter (ha : Borne a) (hb : Borne b)
    (ca : Continuous (Function.uncurry a))
    (sa : ∀ x y, a x y = a y x) (sb : ∀ x y, b x y = b y x)
    (pa : Positif μ a) (pb : Positif μ b)
    {c : ℝ} (hc : 0 < c) (ma : Majorant μ a c)
    {r : ℝ} (hr : r < 0) (hi : prod μ a b ≤ r) (n : ℕ) :
    (n:ℝ) * (c⁻¹ * (r^2 / (1 + hs μ b))) ≤ diag μ a := by
  induction n generalizing a with
  | zero =>
    rw [Nat.cast_zero, zero_mul]
    exact diag_nn ha ca pa
  | succ n ih =>
    have h' := ih (residu_borne μ ha c) (residu_cont μ ca c) (residu_symm μ sa c)
      (residu_positif ha sa pa hc ma) (residu_maj ha sa hc ma)
      ((residu_prod ha hb sa sb pb hc).trans hi)
    rw [residu_trace μ ha sa c] at h'
    have hδ := mul_le_mul_of_nonneg_left (perte ha hb hr hi) (inv_nonneg.mpr hc.le)
    rw [Nat.cast_succ, add_mul, one_mul]
    exact (add_le_add le_rfl hδ).trans (le_sub_iff_add_le.mp h')

/-- Sur un espace compact séparé à base dénombrable, μ est une probabilité
arbitraire. Seul le premier noyau doit être continu. -/
theorem produit_positif (ha : Borne a) (hb : Borne b)
    (ca : Continuous (Function.uncurry a))
    (sa : ∀ x y, a x y = a y x) (sb : ∀ x y, b x y = b y x)
    (pa : Positif μ a) (pb : Positif μ b) :
    0 ≤ ∫ x, ∫ y, a x y * b x y ∂μ ∂μ := by
  change 0 ≤ prod μ a b
  by_contra! h
  let c := 1 + hs μ a
  let δ := c⁻¹ * ((prod μ a b)^2 / (1 + hs μ b))
  have hc : 0 < c := add_pos_of_pos_of_nonneg zero_lt_one (hs_nn μ a)
  have hd : 0 < δ :=
    mul_pos (inv_pos.mpr hc) (div_pos (sq_pos_of_ne_zero h.ne)
      (add_pos_of_pos_of_nonneg zero_lt_one (hs_nn μ b)))
  obtain ⟨n, hn⟩ := exists_nat_gt (diag μ a / δ)
  exact ((div_lt_iff₀ hd).mp hn).not_ge
    (repeter ha hb ca sa sb pa pb hc (maj_initial μ ha) h le_rfl n)

end AubePos
end

/- Part MixPos -/

/-! Passage du produit de Hilbert–Schmidt aux longueurs entières quelconques. -/
noncomputable section
namespace AubePos
open MeasureTheory ChaineHaar ChaineHaar.Noyau NuitHaarTordu AubeFlux AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {a b : X → X → ℝ}

lemma dernier (μ : Measure X) [IsProbabilityMeasure μ] (ha : Borne a) (i : ℕ) :
    iter μ a (i+1) = conv μ (iter μ a i) a := by
  simp only [iter_eq_kernelPower]
  exact MassGap.KernelPower.iter_add (μ := μ) (bdd ha) i 0
/- ATTRIBUTION: statement of `iter_symm` of `MassGap/CyclicKernel.lean` (Sessford, Apache-2.0), modified. -/
lemma iter_symm (μ : Measure X) [IsProbabilityMeasure μ] (ha : Borne a)
    (sa : ∀ x y, a x y = a y x) (i : ℕ) : ∀ x y, iter μ a i x y = iter μ a i y x := by
  induction i with
  | zero => exact sa
  | succ i ih =>
    intro x y
    change conv μ a (iter μ a i) x y = iter μ a (i+1) y x
    rw [dernier μ ha]
    exact transpose sa ih x y

lemma iter_positif (ha : Borne a) (sa : ∀ x y, a x y = a y x)
    (pa : Positif μ a) (i : ℕ) : Positif μ (iter μ a i) := by
  induction i using Nat.twoStepInduction with
  | zero => exact pa
  | one =>
    intro f hfm hfb
    have hf : MB f := ⟨hfm,hfb⟩
    change 0 ≤ dot μ f (agit μ (conv μ a a) f)
    rw [agit_comp μ ha ha hf, adjoint μ ha sa hf (agit_mb ha hf)]
    exact dot_nn _ _
  | more i ih _ =>
    intro f hfm hfb
    have hf : MB f := ⟨hfm,hfb⟩
    have hg : MB (agit μ a f) := agit_mb ha hf
    change 0 ≤ dot μ f (agit μ (conv μ a (iter μ a (i+1))) f)
    rw [agit_comp μ ha (iterB μ ha _) hf,
      adjoint μ ha sa hf (agit_mb (iterB μ ha _) hf), dernier μ ha i,
      agit_comp μ (iterB μ ha _) ha hf]
    exact ih _ hg.mes hg.bd

variable [TopologicalSpace X] [OpensMeasurableSpace X] [SecondCountableTopology X]
  [CompactSpace X] [T2Space X]

lemma iter_cont (μ : Measure X) [IsProbabilityMeasure μ] (ca : Continuous (Function.uncurry a))
    (i : ℕ) : Continuous (Function.uncurry (iter μ a i)) := by
  induction i with
  | zero => exact ca
  | succ i ih => exact conv_cont μ ca ih

/-- La positivité des formes suffit, sans positivité point par point
et sans commutation. L'assertion couvre aussi les indices tronqués. -/
theorem mix_nonneg (ha : Borne a) (hb : Borne b)
    (ca : Continuous (Function.uncurry a))
    (sa : ∀ x y, a x y = a y x) (sb : ∀ x y, b x y = b y x)
    (pa : Positif μ a) (pb : Positif μ b) (n i : ℕ) :
    0 ≤ mix μ a b n i :=
  produit_positif (iterB μ ha _) (iterB μ hb _) (iter_cont μ ca _)
    (iter_symm μ ha sa _) (iter_symm μ hb sb _) (iter_positif ha sa pa _)
    (iter_positif hb sb pb _)

end AubePos
end

/- Part Echange -/

/-! Identification des deux contributions de parités opposées par
moyenne en la première variable et son image par l'involution. -/
noncomputable section
namespace TYAube
open MeasureTheory ChaineHaar.Noyau NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 600000
variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {C : X → X} {k a b : X → X → ℝ} {u : X → ℝ}

def paire (μ : Measure X) (a b : X → X → ℝ) (u : X → ℝ) : ℝ :=
  ∫ x, ∫ y, a x y * b x y * (u x * u y) ∂μ ∂μ

private lemma mb_noyau (ha : Borne a) :
    MB (fun p : X × X => a p.1 p.2) := by
  obtain ⟨A,hA⟩ := ha.borne
  exact ⟨ha.mes,A,fun p => hA p.1 p.2⟩

private lemma mb_terme (ha : Borne a) (hb : Borne b) (hu : MB u) :
    MB (fun p : X × X => a p.1 p.2 * b p.1 p.2 * (u p.1 * u p.2)) := by
  obtain ⟨M,hM⟩ := hu.bd
  have hx : MB (fun p : X × X => u p.1) :=
    ⟨hu.mes.comp measurable_fst, M, fun p => hM p.1⟩
  have hy : MB (fun p : X × X => u p.2) :=
    ⟨hu.mes.comp measurable_snd, M, fun p => hM p.2⟩
  exact ((mb_noyau ha).mul (mb_noyau hb)).mul (hx.mul hy)

private lemma moyenne_reflet (h : Reflet μ C k)
    {F G H : X × X → ℝ} (hf : MB F) (hg : MB G) (hh : MB H)
    (e : ∀ x y, F (x,y) + F (C x,y) = 2 * (G (x,y) + H (x,y))) :
    (∫ x, ∫ y, F (x,y) ∂μ ∂μ) =
      (∫ x, ∫ y, G (x,y) ∂μ ∂μ) + ∫ x, ∫ y, H (x,y) ∂μ ∂μ := by
  let R : X × X → X × X := fun p => (C p.1, p.2)
  have hm : Measurable R := (h.mp.measurable.comp measurable_fst).prodMk measurable_snd
  have hfr : MB (fun p => F (R p)) := hf.comp hm
  have hr : (∫ p, F (R p) ∂μ.prod μ) = ∫ p, F p ∂μ.prod μ := by
    rw [integral_prod _ (hfr.int _), integral_prod _ (hf.int _)]
    exact h.substInt (fun x => ∫ y, F (x,y) ∂μ)
  have he : (∫ p, F p + F (R p) ∂μ.prod μ) =
      ∫ p, 2 * (G p + H p) ∂μ.prod μ :=
    integral_congr_ae (Filter.Eventually.of_forall fun p => e p.1 p.2)
  rw [integral_add (hf.int _) (hfr.int _), hr, integral_const_mul,
      integral_add (hg.int _) (hh.int _)] at he
  rw [← integral_prod _ (hf.int _), ← integral_prod _ (hg.int _), ← integral_prod _ (hh.int _)]
  linarith only [he]

/-- Les deux choix de la parité du premier arc donnent deux termes.
Aucune hypothèse de signe de la fonction insérée n'est nécessaire. -/
theorem paire_echange (h : Reflet μ C k) (ha : Borne a) (hb : Borne b)
    (hu : MB u) (su : ∀ x, u (C x) = -u x) :
    paire μ a b u =
      paire μ (secteur 1 C a) (secteur (-1) C b) u +
      paire μ (secteur 1 C b) (secteur (-1) C a) u := by
  apply moyenne_reflet h (mb_terme ha hb hu)
    (mb_terme (secteurB ha h.mp.measurable 1) (secteurB hb h.mp.measurable (-1)) hu)
    (mb_terme (secteurB hb h.mp.measurable 1) (secteurB ha h.mp.measurable (-1)) hu)
  intro x y
  dsimp only [secteur,proj]
  rw [su x]
  ring

/-- La projection en secteur commute à toutes les puissances positives. -/
theorem paire_echange_iter (h : Reflet μ C k) (hk : Borne k) (hu : MB u)
    (su : ∀ x, u (C x) = -u x) (i j : ℕ) :
    paire μ (iter μ k i) (iter μ k j) u =
      paire μ (iter μ (secteur 1 C k) i) (iter μ (secteur (-1) C k) j) u +
      paire μ (iter μ (secteur 1 C k) j) (iter μ (secteur (-1) C k) i) u := by
  simp only [secteur_iter h hk (by norm_num : (1:ℝ)*1 = 1),
    secteur_iter h hk (by norm_num : (-1:ℝ)*(-1) = 1)]
  exact paire_echange h (iterB μ hk i) (iterB μ hk j) hu su

end TYAube
end

/- Part PolyProfil -/

/-! Les deux secteurs sur la fibre de couleur du profil de Polyakov. -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  NuitHaarTordu AubeFlux AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 1000000
variable {a b c n R : ℕ} {p : Etat a b c → Gg}

def fpoly (β : ℝ) (p : Etat a b c → Gg) (n i : ℕ) :=
  mix (fibre (mesTranche a b c)) (releve (Ks 1 β a b c) (fun _ => 1))
    (releve (Ks (-1) β a b c) p) n i

def paire_poly (β : ℝ) (p : Etat a b c → Gg) (n R : ℕ) :=
  let μ := mesTranche a b c
  let k := noyauT β a b c
  ∫ x, ∫ y, iter μ k (n-R-1) x y * iter μ k (R-1) x y *
    (tr (p x) * tr (p y)) ∂μ ∂μ

lemma ks_borne (s β : ℝ) (a b c : ℕ) : Borne (Ks s β a b c) :=
  secteurB (noyauT_borne ..) retourner_cont.measurable s

lemma ks_symm (s β : ℝ) (a b c : ℕ) (x y : Etat a b c) :
    Ks s β a b c x y = Ks s β a b c y x :=
  secteurS (refletK β a b c) (noyauT_symm β a b c) s x y

lemma trace_mb (hp : Continuous p) : MB (fun x => tr (p x)) := by
  obtain ⟨C,hC⟩ := (isCompact_range (tr_cont.comp hp).norm).bddAbove
  refine ⟨(tr_cont.comp hp).measurable, C, fun x => ?_⟩
  rw [← Real.norm_eq_abs]
  exact hC (Set.mem_range_self x)

theorem fpoly_nonneg (β : ℝ) (hβ : 0 ≤ β) (hp : Continuous p) (n i : ℕ) :
    0 ≤ fpoly β p n i := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  have hh : Continuous (fun _ : Etat a b c => (1:Gg)) := continuous_const
  exact AubePos.mix_nonneg (releveB (ks_borne 1 β a b c) hh)
    (releveB (ks_borne (-1) β a b c) hp) (releve_cont (ks_cont ..) hh)
    (releveS (ks_symm _ _ _ _ _) _) (releveS (ks_symm _ _ _ _ _) _)
    (releve_pos _ (ks_borne ..) (ks_pos (by norm_num) hβ a b c) hh)
    (releve_pos _ (ks_borne ..) (ks_pos (by norm_num) hβ a b c) hp) n i

theorem fpoly_cs_brut (β : ℝ) (hβ : 0 ≤ β) (hp : Continuous p) (hn : 2 ≤ n) :
    DoubleCS n (fpoly β p n)
      (cyc (fibre (mesTranche a b c)) (releve (Ks 1 β a b c) (fun _ => 1)) n)
      (cyc (fibre (mesTranche a b c)) (releve (Ks (-1) β a b c) p) n) := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  have hh : Continuous (fun _ : Etat a b c => (1:Gg)) := continuous_const
  exact mix_doubleCS _ (releveB (ks_borne 1 β a b c) hh) (releveS (ks_symm _ _ _ _ _) _)
    (releve_pos _ (ks_borne ..) (ks_pos (by norm_num) hβ a b c) hh)
    (releveB (ks_borne (-1) β a b c) hp) (releveS (ks_symm _ _ _ _ _) _)
    (releve_pos _ (ks_borne ..) (ks_pos (by norm_num) hβ a b c) hp) hn

theorem ks_plus (β : ℝ) (a b c : ℕ) (hn : 0 < n) :
    cyc (mesTranche a b c) (Ks 1 β a b c) n =
      (ZHaar β n a b c + ZTordu β n a b c)/2 := by
  cases n with
  | zero => omega
  | succ n => simpa only [one_mul] using ks_eq (s := 1) (by norm_num) β a b c n

theorem ks_moins (β : ℝ) (a b c : ℕ) (hn : 0 < n) :
    cyc (mesTranche a b c) (Ks (-1) β a b c) n = tHaar β n a b c := by
  cases n with
  | zero => omega
  | succ n =>
    simpa only [neg_one_mul, sub_eq_add_neg, tHaar] using
      ks_eq (s := -1) (by norm_num) β a b c n

end TYAube
end

/- Part Secteurs -/

/-! Raccord de l'insertion impaire aux deux secteurs de Haar. -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  NuitHaarTordu AubeFlux AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 1000000
variable {a b c n R : ℕ} {p : Etat a b c → Gg}

theorem fpoly_paire (β : ℝ) (hp : Continuous p) (n i : ℕ) :
    fpoly β p n i = paire (mesTranche a b c)
      (iter (mesTranche a b c) (Ks 1 β a b c) (n-i-1))
      (iter (mesTranche a b c) (Ks (-1) β a b c) (i-1))
      (fun x => tr (p x)) := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  have hh : Continuous (fun _ : Etat a b c => (1:Gg)) := continuous_const
  rw [fpoly, releve_mix _ (ks_borne ..) hh (ks_borne ..) hp, paire]
  simp only [one_mul, tr_inv]

theorem poly_echange (β : ℝ) (hp : Continuous p)
    (hu : ∀ x, tr (p (retourner x)) = -tr (p x)) (hRn : R ≤ n) :
    paire_poly β p n R = fpoly β p n R + fpoly β p n (n-R) := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  rw [fpoly_paire β hp, fpoly_paire β hp, Nat.sub_sub_self hRn]
  exact paire_echange_iter (refletK β a b c) (noyauT_borne ..) (trace_mb hp) hu _ _

/-- La longueur n devient le premier argument géométrique de ZHaar et
de tHaar par ks_eq. La borne paire est élargie à ZHaar. -/
theorem fpoly_cs (β : ℝ) (hβ : 0 ≤ β) (hp : Continuous p) (hn : 2 ≤ n) :
    DoubleCS n (fpoly β p n) (ZHaar β n a b c) (tHaar β n a b c) := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  have hh : Continuous (fun _ : Etat a b c => (1:Gg)) := continuous_const
  have hn' : 0 < n := by omega
  have H := fpoly_cs_brut β hβ hp hn
  rw [releve_cyc _ (ks_borne ..) hh hn', releve_cyc _ (ks_borne ..) hp hn',
    ks_plus β a b c hn', ks_moins β a b c hn'] at H
  have hle := tordu_le β hβ n a b c
  exact H.mono (by have := ZHaar_pos β n a b c; have := ZTordu_pos β n a b c; positivity)
    (div_nonneg (sub_nonneg.mpr hle) (by norm_num)) (by linarith only [hle]) le_rfl

theorem poly_secteurs (β : ℝ) (hβ : 0 ≤ β) (hp : Continuous p)
    (hu : ∀ x, tr (p (retourner x)) = -tr (p x)) (hR : 1 ≤ R) (hr : R < n) :
    paire_poly β p n R = fpoly β p n R + fpoly β p n (n-R) ∧
    DoubleCS n (fpoly β p n) (ZHaar β n a b c) (tHaar β n a b c) ∧
    0 ≤ paire_poly β p n R := by
  have E := poly_echange β hp hu hr.le
  exact ⟨E, fpoly_cs β hβ hp (by omega),
    (add_nonneg (fpoly_nonneg β hβ hp n R)
      (fpoly_nonneg β hβ hp n (n-R))).trans_eq E.symm⟩

theorem poly_borne (β : ℝ) (hβ : 0 ≤ β) (hp : Continuous p)
    (hu : ∀ x, tr (p (retourner x)) = -tr (p x)) (hR : 1 ≤ R) (hr : 2*R ≤ n) :
    0 ≤ paire_poly β p n R ∧
    paire_poly β p n R / ZHaar β n a b c ≤
      2 * (tHaar β n a b c / ZHaar β n a b c) ^ ((R:ℝ)/n) := by
  obtain ⟨E,H,h0⟩ := poly_secteurs β hβ hp hu hR (show R < n by omega)
  have hz := ZHaar_pos β n a b c
  have ht := ZTordu_pos β n a b c
  have hle := tordu_le β hβ n a b c
  exact ⟨h0, ty_polyakov hR hr hz
    (div_nonneg (sub_nonneg.mpr hle) (by norm_num))
    (by unfold tHaar; linarith only [hz,ht]) E.le H H⟩

end TYAube
end


/- Part ProfilsTY -/

/-! Reconstruction de TY à partir des deux identités du noyau chargé. -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  NuitHaarTordu AubeFlux AubeHolder Limite4D Limite4D.Cylindre Limite4D.Rectangle
  Limite4D.Traversee
set_option autoImplicit false
set_option maxHeartbeats 1600000

variable {a b c : ℕ} [NeZero a] [NeZero b] [NeZero c]

/-- Le grand cycle a pour longueur a après permutation. Le produit des
deux traces est invariant par permutation des deux extrémités. -/
theorem paire_poly_temps (β : ℝ) (R l : ℕ) (hR : 1 ≤ R) (hr : R < a) :
    cyclique (mesTranche a b c) (mesTemps a b c) (poidsPas β)
      (paireTemps (a:=a) (b:=b) (c:=c) (n:=l+1) R) =
    paire_poly β (bas (a:=l+1) (b:=b) (c:=c) (l+1)) a R := by
  cases a with
  | zero => omega
  | succ a =>
    rw [polyakov_double β R a l b c hR hr, paire_poly]
    dsimp only [puissance,poly,reelle,tr]
    congr 1
    funext x
    congr 1
    funext y
    rw [Traversee.iter_sym (mesTranche (l+1) b c) (noyauT_borne β (l+1) b c)
      (noyauT_symm β (l+1) b c) (a+1-R-1) y x]
    ring

/-- La quantité de Haar non tordue sur le profil chargé se lit en
deuxième position géométrique par les permutations 23 puis 34. -/
theorem profil_neutre (β : ℝ) (R l : ℕ) (hl : 0 < l) :
    cyc (fibre (mesTranche a b c))
      (releve (noyauT β a b c) (bas R)) l = ZHaar β a l b c := by
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  rw [releve_cyc _ (noyauT_borne ..) (bas_cont R) hl]
  have h₁ : ZHaar β a l b c = ZHaar β a b l c :=
    integral_poidsGen_perm _ _ _ _ (pas4_site23 a l b c) β
  have h₂ : ZHaar β a b l c = ZHaar β a b c l :=
    integral_poidsGen_perm _ _ _ _ (pas4_site34 a b l c) β
  exact (h₁.trans (h₂.trans (ZHaar_cyc β a b c l))).symm

/-- Même rectangle et même β dans les deux orientations. Les prémisses
hcyc et hmix portent sur les vraies intégrales de Haar. -/
theorem ty_par_profils (β : ℝ) (hβ : 0 ≤ β) (R i m : ℕ) (hR : 1 ≤ R) (hr : 2*R ≤ a)
    {K : Etat a b c × Couleur → Etat a b c × Couleur → ℝ}
    (hK : Borne K) (sK : ∀ x y, K x y = K y x) (pK : Positif (fibre (mesTranche a b c)) K)
    (hcyc : cyc (fibre (mesTranche a b c)) K (i+1+(m+1)) =
      4 * cyclique (mesTranche a b c) (mesTemps a b c) (poidsPas β)
        (paireTemps (a:=a) (b:=b) (c:=c) (n:=i+1+(m+1)) R))
    (hmix : mix (fibre (mesTranche a b c)) (releve (noyauT β a b c) (bas R)) K
      (i+1+(m+1)) (i+1) =
      Wilson β R (i+1) a (i+1+(m+1)) b c * ZHaar β a (i+1+(m+1)) b c) :
    0 ≤ Wilson β R (i+1) a (i+1+(m+1)) b c ∧
    Wilson β R (i+1) a (i+1+(m+1)) b c ≤
      (8:ℝ) ^ (((i+1:ℕ):ℝ)/(i+1+(m+1):ℕ)) *
        (tHaar β a (i+1+(m+1)) b c / ZHaar β a (i+1+(m+1)) b c) ^
          (((R:ℝ)*(i+1:ℕ))/((a:ℝ)*(i+1+(m+1):ℕ))) := by
  let l := i+1+(m+1)
  have hl : 2 ≤ l := by dsimp [l]; omega
  have hr' : R < a := by omega
  have hP : Continuous (bas (a:=l) (b:=b) (c:=c) l) := bas_cont l
  obtain ⟨eP, csP, pP⟩ := poly_secteurs β hβ hP
    (fun x => poly_retourner x) hR hr'
  have ecyc : cyc (fibre (mesTranche a b c)) K l =
      4 * paire_poly β (bas (a:=l) (b:=b) (c:=c) l) a R :=
    hcyc.trans (congrArg (fun z : ℝ => 4 * z)
      (paire_poly_temps (a:=a) (b:=b) (c:=c) β R (i+1+m) hR hr'))
  letI : IsProbabilityMeasure (mesTranche a b c) := by unfold mesTranche; infer_instance
  have hu : Continuous (bas (a:=a) (b:=b) (c:=c) R) := bas_cont R
  have ha := releveB (noyauT_borne β a b c) hu
  have sa := releveS (noyauT_symm β a b c) (bas R)
  have pa := releve_pos (mesTranche a b c) (noyauT_borne β a b c)
    (psd_noyauT β hβ a b c) hu
  have hW := mix_doubleCS _ ha sa pa hK sK pK hl
  rw [profil_neutre β R l (by omega), ecyc] at hW
  have h0 := AubePos.mix_nonneg ha hK (releve_cont (noyauT_continu ..) hu)
    sa sK pa pK l (i+1)
  have hz := ZHaar_pos β a l b c
  have ht := ZTordu_pos β a l b c
  have ht0 : 0 ≤ tHaar β a l b c :=
    div_nonneg (sub_nonneg.mpr (tordu_le β hβ a l b c)) (by norm_num)
  have htz : tHaar β a l b c ≤ ZHaar β a l b c := by
    unfold tHaar
    linarith only [hz,ht]
  have H := ty_scalaire hR hr (show 1 ≤ i+1 by omega)
    (show i+1+1 ≤ l by dsimp [l]; omega) hz ht0 htz pP eP.le csP csP hW h0
  have H' : mix (fibre (mesTranche a b c)) (releve (noyauT β a b c) (bas R)) K l
    (i+1) / ZHaar β a l b c = Wilson β R (i+1) a l b c :=
    (div_eq_iff hz.ne').mpr hmix
  rw [H'] at H
  exact H

end TYAube
end


/- Part ArcMixte -/

/-!
Identification of the mixed arc with the unnormalised Wilson integral. The integral representation of the power of the charged kernel is the hypothesis h of this
part; it is proved in `TYAube.iterations`.
-/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  NuitHaarTordu AubeFlux AubeHolder Limite4D Limite4D.Cylindre Limite4D.Rectangle
  Limite4D.Traversee
set_option autoImplicit false
set_option maxHeartbeats 1500000

private lemma commute_couleur {X : Type*} [MeasurableSpace X] (μ : Measure X)
    (F : Couleur → X → ℝ) (hF : ∀ l, Integrable (F l) μ) :
    (∫ l, ∫ x, F l x ∂μ ∂uniforme) = ∫ x, ∫ l, F l x ∂uniforme ∂μ := by
  simp_rw [somme, integral_div, integral_finsetSum Finset.univ (f := F) (fun l _ => hF l)]

private lemma commute_paire {X : Type*} [MeasurableSpace X] (μ : Measure X)
    (F : Couleur → Couleur → X → ℝ) (hF : ∀ l j, Integrable (F l j) μ) :
    (∫ l, ∫ j, ∫ x, F l j x ∂μ ∂uniforme ∂uniforme) =
    ∫ x, ∫ l, ∫ j, F l j x ∂uniforme ∂uniforme ∂μ := by
  simp_rw [fun l => commute_couleur μ (F l) (hF l)]
  refine commute_couleur μ _ (fun l => ?_)
  simp_rw [somme]
  exact (integrable_finsetSum Finset.univ (f := F l) (fun j _ => hF l j)).div_const _

variable {a b c : ℕ}

private lemma trans_chemin_mb (α δ : Site3 a b c) (n : ℕ) (l j : Couleur) :
    MB (fun p : Chemin a b c n => trans (colonne α p) (colonne δ p) l j) := by
  letI : OpensMeasurableSpace (Chemin a b c n) := by
    letI : OpensMeasurableSpace (Etat a b c × Temps a b c) := by infer_instance
    letI : SecondCountableTopology (Etat a b c × Temps a b c) := by infer_instance
    unfold Chemin Trajet
    infer_instance
  have hc : Continuous (fun p : Chemin a b c n => action (colonne α p) (colonne δ p) (ei j)) :=
    ((colonne_cont n α).mul continuous_const).mul (colonne_cont n δ).inv
  refine ⟨((coord_cont l).comp hc).measurable,1,fun p => ?_⟩
  unfold trans
  rw [← tr_coord]
  exact reelle_borne _

variable [NeZero a] [NeZero b] [NeZero c]

private lemma contrat_mixte (β : ℝ) (R i : ℕ) (x z : Etat a b c) (A : ℝ) :
    (∫ l, ∫ j, 4 * (coord (bas R x) l * coord (bas R z) j) * A *
        couleurArc β (o a b c) (r R) i (x,l) (z,j) ∂uniforme ∂uniforme) =
    noyau (mesTranche a b c) (mesTemps a b c) (poidsPas β) (insertion (i:=i) R) x z * A := by
  let U := IntArc (Etat a b c) (Temps a b c) i
  let ν := tranche (mesTranche a b c) (mesTemps a b c) i
  let F (l j : Couleur) (h : U) :=
    4 * (coord (bas R x) l * coord (bas R z) j) * A *
      (4 * trans (colonne (o a b c) (arc x h)) (colonne (r R) (arc x h)) l j *
        chemin (poidsPas β) (arc x h) z)
  have hF (l j : Couleur) : Integrable (F l j) ν := by
    have hm : Measurable (fun h : U => arc x h) := arc_mes measurable_const measurable_id
    have ht := mb_pull (trans_chemin_mb (o a b c) (r R) (i+1) l j) hm
    have hw := chemin_mb (pas_haar β a b c).mb hm (x := fun _ => z) measurable_const
    exact ((((mb_const 4).mul ht).mul hw).int ν).const_mul _
  calc
    _ = ∫ l, ∫ j, ∫ h, F l j h ∂ν ∂uniforme ∂uniforme := by
      unfold F
      simp_rw [integral_const_mul]
      rfl
    _ = ∫ h, ∫ l, ∫ j, F l j h ∂uniforme ∂uniforme ∂ν := commute_paire ν F hF
    _ = _ := by
      unfold F noyau
      rw [← integral_mul_const]
      congr 1
      funext h
      rw [liaison]
      simp only [insertion,premier_arc,tr,reelle]

/-- L'arc de longueur i+1 est chargé, celui de longueur m+1 est neutre. -/
theorem mix_wilson (β : ℝ) (R i m : ℕ)
    {K : Etat a b c × Couleur → Etat a b c × Couleur → ℝ}
    (hk : Borne K)
    (h : iter (fibre (mesTranche a b c)) K i = couleurArc β (o a b c) (r R) i) :
    mix (fibre (mesTranche a b c)) (releve (noyauT β a b c) (bas R)) K
      (i+1+(m+1)) (i+1) =
    Wilson β R (i+1) a (i+1+(m+1)) b c * ZHaar β a (i+1+(m+1)) b c := by
  let μ := mesTranche a b c
  have hb : Continuous (fun x : Etat a b c => bas R x) := bas_cont R
  have hn := noyauT_borne β a b c
  rw [mix, show i+1+(m+1)-(i+1)-1=m by omega, Nat.add_sub_cancel,
      releve_iter (mesTranche a b c) hn hb, traverse_integrale]
  refine (echange_fibre μ (borne_produit (releveB (iterB μ hn m) hb)
    (iterB (fibre μ) hk i))).trans ?_
  dsimp only [μ]
  rw [h]
  congr 1
  funext x
  congr 1
  funext z
  exact contrat_mixte β R i x z (iter (mesTranche a b c) (noyauT β a b c) m x z)

end TYAube
end


/- Part DiagonaleCharge -/

/-! La trace sur la fibre réelle de dimension quatre ferme les deux
    colonnes. La mesure uniforme porte le facteur inverse de quatre. -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  NuitHaarTordu AubeFlux Limite4D Limite4D.Cylindre Limite4D.Traversee
set_option autoImplicit false
set_option maxHeartbeats 400000

private lemma trans_diag_mb :
    MB (fun p : Couleur × (Gg × Gg) => trans p.2.1 p.2.2 p.1 p.1) := by
  have hc : Continuous (fun p : Couleur × (Gg × Gg) => trans p.2.1 p.2.2 p.1 p.1) :=
    continuous_prod_of_discrete_left.mpr fun i => by
      have hp : Continuous (fun x : Gg × Gg => x.1 * (ei i) * x.2⁻¹) :=
        (continuous_fst.mul (continuous_const (y := ei i))).mul continuous_snd.inv
      exact (coord_cont i).comp hp
  obtain ⟨B,hB⟩ := (isCompact_range hc.norm).bddAbove
  exact ⟨hc.measurable,B,fun p => by rw [← Real.norm_eq_abs]; exact hB (Set.mem_range_self p)⟩

private lemma colonne_mes {a b c n : ℕ} (z : Site3 a b c) :
    Measurable (colonne (n:=n) z) := by
  letI : OpensMeasurableSpace (Etat a b c × Temps a b c) := by infer_instance
  letI : SecondCountableTopology (Etat a b c × Temps a b c) := by infer_instance
  letI : OpensMeasurableSpace (Chemin a b c n) := by unfold Chemin Trajet; infer_instance
  exact (colonne_cont n z).measurable

lemma ferme_couleurs (β : ℝ) (R n : ℕ) {a b c : ℕ} [NeZero a] [NeZero b] [NeZero c]
    (x : Etat a b c) :
    (∫ i, couleurArc β (o a b c) (r R) n (x,i) (x,i) ∂uniforme) =
      4 * ∫ u, paireTemps R (arc x u) * chemin (poidsPas β) (arc x u) x
        ∂tranche (mesTranche a b c) (mesTemps a b c) n := by
  let ν := tranche (mesTranche a b c) (mesTemps a b c) n
  let f := fun (i : Couleur) (u : IntArc (Etat a b c) (Temps a b c) n) =>
    4 * trans (colonne (o a b c) (arc x u)) (colonne (r R) (arc x u)) i i *
      chemin (poidsPas β) (arc x u) x
  have ha : Measurable (fun p : Couleur × IntArc (Etat a b c) (Temps a b c) n =>
      arc x p.2) := arc_mes measurable_const measurable_snd
  have ht := mb_pull trans_diag_mb
    (measurable_fst.prodMk (((colonne_mes (o a b c)).comp ha).prodMk ((colonne_mes (r R)).comp ha)))
  have hb : MB (Function.uncurry f) := ((mb_const 4).mul ht).mul
    (chemin_mb (pas_haar β a b c).mb ha measurable_const)
  refine (Limite4D.Cylindre.swap uniforme ν hb).trans ?_
  rw [← integral_const_mul]
  congr 1
  funext u
  exact fermeture (colonne (o a b c) (arc x u)) (colonne (r R) (arc x u))
    (chemin (poidsPas β) (arc x u) x)

theorem diagonale_charge (β : ℝ) (R n : ℕ) {a b c : ℕ} [NeZero a] [NeZero b] [NeZero c]
    {K : Etat a b c × Couleur → Etat a b c × Couleur → ℝ} (hk : Borne K)
    (h : iter (fibre (mesTranche a b c)) K n = couleurArc β (o a b c) (r R) n) :
    cyc (fibre (mesTranche a b c)) K (n+1) =
      4 * cyclique (mesTranche a b c) (mesTemps a b c) (poidsPas β)
        (paireTemps (a:=a) (b:=b) (c:=c) (n:=n+1) R) := by
  let μ := mesTranche a b c
  rw [cyc_succ_diag _ hk n,paireTemps_integrale]
  have hi := diag (iterB (fibre μ) hk n)
  refine (integral_prod (fun p => iter (fibre μ) K n p p) (hi.int (fibre μ))).trans ?_
  dsimp only
  rw [← integral_const_mul]
  change (∫ x, ∫ i, iter (fibre (mesTranche a b c)) K n (x,i) (x,i) ∂uniforme ∂μ) = _
  rw [h]
  congr 1
  funext x
  exact ferme_couleurs β R n x

end TYAube
end



/- Part Yaffe -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux Limite4D Limite4D.Cylindre AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

open Limite4D.Traversee Limite4D.Rectangle
variable {a b c : ℕ}

theorem iterations (β : ℝ) (o r : Site3 a b c) (n : ℕ) :
    iter (fibre (mesTranche a b c)) (pleinCharge β o r) n =
      couleurArc β o r n := by
  induction n with
  | zero =>
    funext x y
    rw [couleur_zero,iter]
    exact plein_pas β o r x.1 y.1 x.2 y.2
  | succ n ih =>
    funext x y
    rw [couleur_succ,iter,ih,conv]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
    dsimp only
    rw [show pleinCharge β o r x z = ∫ g, premierQ β o r x z g ∂mesTemps a b c from
          plein_pas β o r x.1 z.1 x.2 z.2]

/- NOTE (inequality of Tomboulis–Yaffe type). For every β ≥ 0, on every periodic box n₁ × n₂ × b × c with 2R ≤ n₁, T + 1 ≤ n₂ and b, c ≥ 2, the mean value W of
the R × T Wilson loop satisfies 0 ≤ W ≤ 8^(T/n₂) · (tHaar/ZHaar)^(RT/(n₁n₂)). No box test is needed. For the inequality on paper see E. T. Tomboulis and
L. G. Yaffe, Commun. Math. Phys. 100 (1985) 313–341. -/
theorem ty_haar (β : ℝ) (hβ : 0 ≤ β) {n₁ n₂ b c R T : ℕ} (hR : 1 ≤ R)
    (hR' : 2*R ≤ n₁) (hT : 1 ≤ T) (hT' : T+1 ≤ n₂) (hb : 2 ≤ b) (hc : 2 ≤ c) :
    0 ≤ Wilson β R T n₁ n₂ b c ∧
    Wilson β R T n₁ n₂ b c ≤ (8:ℝ) ^ ((T:ℝ)/n₂) *
      (tHaar β n₁ n₂ b c / ZHaar β n₁ n₂ b c) ^ (((R:ℝ)*T)/((n₁:ℝ)*n₂)) := by
  letI : NeZero n₁ := ⟨by omega⟩
  letI : NeZero b := ⟨by omega⟩
  letI : NeZero c := ⟨by omega⟩
  letI : IsProbabilityMeasure (mesTranche n₁ b c) := by unfold mesTranche;infer_instance
  let O := o n₁ b c
  let U : Site3 n₁ b c := r R
  let K := pleinCharge β O U
  have B : Borne K := plein_borne β O U
  cases T with
  | zero => omega
  | succ i =>
    obtain ⟨m,hm⟩ : ∃ m, n₂ = i+1+(m+1) := ⟨n₂-(i+2), by omega⟩
    subst n₂
    exact ty_par_profils β hβ R i m hR hR' B (plein_sym β O U)
      (plein_pos β hβ O U _)
      (diagonale_charge β R (i+1+m) B (iterations β O U _))
      (mix_wilson β R i m B (iterations β O U _))

end TYAube
end


/- Part LoiAire -/

/-!
From the flux bound to the area law. In this part the family of mean values is a parameter, and two inputs are hypotheses: the inequality of Tomboulis–Yaffe type
(`TY`) and the convergence along periodic boxes (`Limite4`). For the Wilson loops they are proved in `TYAube.ty_haar` and in `Limite4D.Rectangle.limite_wilson`, and
`TYAube.loi_aire` combines them.
-/

noncomputable section
namespace AubeAire
open Filter ChaineHaar.Haar NuitHaarTordu NuitRectangles
open scoped Topology
set_option autoImplicit false
set_option maxHeartbeats 800000

abbrev Famille := ℕ → ℕ → ℕ → ℕ → ℕ → ℕ → ℝ

/-- Pour tout ε, un seul seuil vaut pour les quatre longueurs indépendantes. -/
def Limite4 (W : ℕ → ℕ → ℕ → ℕ → ℝ) (ν : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ m : ℕ, ∀ n₁ n₂ b c : ℕ,
    m ≤ n₁ → m ≤ n₂ → m ≤ b → m ≤ c → |W n₁ n₂ b c - ν| < ε

/-- Entrée finie pour le rectangle fixé. Les deux premiers arguments
de Wilson sont ses côtés R et T, puis viennent les quatre périodes. -/
def TY (β : ℝ) (Wilson : Famille) (R T : ℕ) : Prop :=
  ∀ {n₁ n₂ b c : ℕ}, 2*R ≤ n₁ → T+1 ≤ n₂ → 2 ≤ b → 2 ≤ c →
    0 ≤ Wilson R T n₁ n₂ b c ∧
    Wilson R T n₁ n₂ b c ≤ (8:ℝ) ^ ((T:ℝ)/n₂) *
      (tHaar β n₁ n₂ b c / ZHaar β n₁ n₂ b c) ^ (((R:ℝ)*T)/((n₁:ℝ)*n₂))

def L (s j : ℕ) := 1400*s*2^j
def A (s j : ℕ) := 11200*s*4^j

theorem L_inf {s : ℕ} (hs : 1 ≤ s) : Tendsto (L s) atTop atTop := by
  refine tendsto_atTop_mono (f := fun j : ℕ => 2^j) ?_
    (tendsto_pow_atTop_atTop_of_one_lt (by decide : 1 < (2:ℕ)))
  intro j
  exact Nat.le_mul_of_pos_left _ (show 0 < 1400*s by omega)

theorem A_inf {s : ℕ} (hs : 1 ≤ s) : Tendsto (A s) atTop atTop := by
  refine tendsto_atTop_mono (f := fun j : ℕ => 4^j) ?_
    (tendsto_pow_atTop_atTop_of_one_lt (by decide : 1 < (4:ℕ)))
  intro j
  exact Nat.le_mul_of_pos_left _ (show 0 < 11200*s by omega)

/-- La limite annoncée pour toutes les formes de tores identifie en
particulier la limite sur la famille anisotrope servant au flux. -/
theorem Limite4.sur_flux {W : ℕ → ℕ → ℕ → ℕ → ℝ} {ν : ℝ}
    (h : Limite4 W ν) {s : ℕ} (hs : 1 ≤ s) :
    Tendsto (fun j => W (L s j) (L s j) (A s j) (A s j)) atTop (𝓝 ν) := by
  refine Metric.tendsto_nhds.mpr ?_
  intro ε hε
  obtain ⟨m, hm⟩ := h ε hε
  filter_upwards [(L_inf hs).eventually (eventually_ge_atTop m),
    (A_inf hs).eventually (eventually_ge_atTop m)] with j hL hA
  rw [Real.dist_eq]
  exact hm _ _ _ _ hL hL hA hA

theorem quotient_nonneg (β : ℝ) (hβ : 0 ≤ β) (n₁ n₂ b c : ℕ) :
    0 ≤ tHaar β n₁ n₂ b c / ZHaar β n₁ n₂ b c :=
  div_nonneg (div_nonneg (sub_nonneg.mpr (AubeFlux.tordu_le β hβ n₁ n₂ b c))
    (by norm_num)) (ZHaar_pos ..).le

theorem quotient_flux (β : ℝ) (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple (FHaar β) s) (j : ℕ) :
    tHaar β (L s j) (L s j) (A s j) (A s j) /
      ZHaar β (L s j) (L s j) (A s j) (A s j) ≤ Real.exp (-(3*4^j)) / 50 := by
  apply (div_le_iff₀ (ZHaar_pos ..)).mpr
  unfold L A
  linarith only [AubeFlux.flux_haar β hβ hs hx j]

/-- Le terme 4^j disparaît exactement après multiplication par RT/L². -/
theorem exposant {s : ℕ} (hs : 1 ≤ s) (R T j : ℕ) :
    Real.exp (-(3*4^j)) ^ (((R:ℝ)*T)/((L s j:ℝ)*L s j)) =
      Real.exp (-(3/(1400*(s:ℝ))^2) * R * T) := by
  rw [← Real.exp_mul]
  congr 1
  have hs' : 0 < (s:ℝ) := by exact_mod_cast (show 0 < s from hs)
  have e : (4:ℝ)^j = ((2:ℝ)^j)^2 := by
    rw [← pow_mul, Nat.mul_comm, pow_mul]
    norm_num
  unfold L
  push_cast
  rw [e]
  field_simp

/-- Version à volume fini, avec le facteur de bord conservé. -/
theorem aire_finie (β : ℝ) (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple (FHaar β) s) (Wilson : Famille)
    (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) (hty : TY β Wilson R T)
    (j : ℕ) (h₁ : 2*R ≤ L s j) (h₂ : T+1 ≤ L s j) (ha : 2 ≤ A s j) :
    0 ≤ Wilson R T (L s j) (L s j) (A s j) (A s j) ∧
    Wilson R T (L s j) (L s j) (A s j) (A s j) ≤
      (8:ℝ) ^ ((T:ℝ)/L s j) * Real.exp (-(3/(1400*(s:ℝ))^2) * R * T) := by
  obtain ⟨h0, hw⟩ := hty h₁ h₂ ha ha
  refine ⟨h0, hw.trans (mul_le_mul_of_nonneg_left ?_ (by positivity))⟩
  rw [← exposant hs R T j]
  have hL : 0 < L s j := by omega
  have e : 0 < ((R:ℝ)*T)/((L s j:ℝ)*L s j) := by positivity
  exact Real.rpow_le_rpow (quotient_nonneg β hβ ..)
    ((quotient_flux β hβ hs hx j).trans (div_le_self (Real.exp_pos _).le (by norm_num))) e.le

theorem bord_tend_un {s : ℕ} (hs : 1 ≤ s) (T : ℕ) :
    Tendsto (fun j => (8:ℝ) ^ ((T:ℝ)/L s j)) atTop (𝓝 1) := by
  have h : Tendsto (fun j => (T:ℝ)/L s j) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_natCast_atTop_atTop.comp (L_inf hs))
  simpa only [Real.rpow_zero] using
    (tendsto_const_nhds (x := (8:ℝ))).rpow h (.inl (by norm_num))

/-- Area law from the flux bound and the two inputs `TY` and `hlim`, which are hypotheses here (see `TYAube.loi_aire`). -/
theorem loi_aire (β : ℝ) (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple (FHaar β) s) (Wilson : Famille)
    (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) (hty : TY β Wilson R T)
    (hlim : ∃ ν : ℝ, Limite4 (Wilson R T) ν) :
    ∃ ν : ℝ, Limite4 (Wilson R T) ν ∧ 0 ≤ ν ∧
      ν ≤ Real.exp (-(3/(1400*(s:ℝ))^2) * R * T) := by
  obtain ⟨ν, hν⟩ := hlim
  have hv := hν.sur_flux hs
  let B := Real.exp (-(3/(1400*(s:ℝ))^2) * R * T)
  have hb : Tendsto (fun j => (8:ℝ) ^ ((T:ℝ)/L s j) * B) atTop (𝓝 B) := by
    simpa only [one_mul] using (bord_tend_un hs T).mul_const B
  have env : ∀ᶠ j in atTop,
      0 ≤ Wilson R T (L s j) (L s j) (A s j) (A s j) ∧
      Wilson R T (L s j) (L s j) (A s j) (A s j) ≤ (8:ℝ) ^ ((T:ℝ)/L s j) * B := by
    filter_upwards [(L_inf hs).eventually (eventually_ge_atTop (2*R)),
      (L_inf hs).eventually (eventually_ge_atTop (T+1)),
      (A_inf hs).eventually (eventually_ge_atTop 2)] with j h₁ h₂ ha
    exact aire_finie β hβ hs hx Wilson R T hR hT hty j h₁ h₂ ha
  exact ⟨ν, hν,
    le_of_tendsto_of_tendsto tendsto_const_nhds hv (env.mono fun _ h => h.1),
    le_of_tendsto_of_tendsto hv hb (env.mono fun _ h => h.2)⟩

end AubeAire
end


/- Part EntierAire -/

/-! The same statement with the input `TY` in integer powers. -/

noncomputable section
namespace AubeAire
open ChaineHaar.Haar NuitHaarTordu NuitRectangles
set_option autoImplicit false

theorem puissance_iff {w z : ℝ} (hw : 0 ≤ w) (hz : 0 ≤ z)
    {n₁ n₂ : ℕ} (h₁ : 0 < n₁) (h₂ : 0 < n₂) (R T : ℕ) :
    w ≤ (8:ℝ) ^ ((T:ℝ)/n₂) * z ^ (((R:ℝ)*T)/((n₁:ℝ)*n₂)) ↔
      w ^ (n₁*n₂) ≤ (8:ℝ) ^ (T*n₁) * z ^ (R*T) := by
  have hn : n₁*n₂ ≠ 0 := (Nat.mul_pos h₁ h₂).ne'
  have hb : 0 ≤ (8:ℝ) ^ ((T:ℝ)/n₂) * z ^ (((R:ℝ)*T)/((n₁:ℝ)*n₂)) := by positivity
  have e₁ : ((T:ℝ)/n₂)*((n₁*n₂:ℕ):ℝ) = ((T*n₁:ℕ):ℝ) := by
    push_cast
    field_simp
  have e₂ : (((R:ℝ)*T)/((n₁:ℝ)*n₂))*((n₁*n₂:ℕ):ℝ) = ((R*T:ℕ):ℝ) := by
    push_cast
    field_simp
  rw [← pow_le_pow_iff_left₀ hw hb hn, mul_pow,
    ← Real.rpow_mul_natCast (by norm_num : (0:ℝ) ≤ 8),
    ← Real.rpow_mul_natCast hz, e₁, e₂, Real.rpow_natCast, Real.rpow_natCast]

def TYEntier (β : ℝ) (Wilson : Famille) (R T : ℕ) : Prop :=
  ∀ {n₁ n₂ b c : ℕ}, 2*R ≤ n₁ → T+1 ≤ n₂ → 2 ≤ b → 2 ≤ c →
    0 ≤ Wilson R T n₁ n₂ b c ∧
    Wilson R T n₁ n₂ b c ^ (n₁*n₂) ≤ (8:ℝ) ^ (T*n₁) *
      (tHaar β n₁ n₂ b c / ZHaar β n₁ n₂ b c) ^ (R*T)

/-- À couplage nul le quotient peut s'annuler. L'équivalence reste vraie. -/
theorem ty_iff_entier {β : ℝ} (hβ : 0 ≤ β) {Wilson : Famille} {R T : ℕ} (hR : 1 ≤ R) :
    TY β Wilson R T ↔ TYEntier β Wilson R T := by
  constructor
  · intro h n₁ n₂ b c h₁ h₂ hb hc
    obtain ⟨hw, he⟩ := h h₁ h₂ hb hc
    exact ⟨hw, (puissance_iff hw (quotient_nonneg β hβ n₁ n₂ b c)
      (by omega : 0 < n₁) (by omega : 0 < n₂) R T).mp he⟩
  · intro h n₁ n₂ b c h₁ h₂ hb hc
    obtain ⟨hw, he⟩ := h h₁ h₂ hb hc
    exact ⟨hw, (puissance_iff hw (quotient_nonneg β hβ n₁ n₂ b c)
      (by omega : 0 < n₁) (by omega : 0 < n₂) R T).mpr he⟩

theorem loi_aire_entier (β : ℝ) (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple (FHaar β) s) (Wilson : Famille)
    (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) (hty : TYEntier β Wilson R T)
    (hlim : ∃ ν : ℝ, Limite4 (Wilson R T) ν) :
    ∃ ν : ℝ, Limite4 (Wilson R T) ν ∧ 0 ≤ ν ∧
      ν ≤ Real.exp (-(3/(1400*(s:ℝ))^2) * R * T) :=
  loi_aire β hβ hs hx Wilson R T hR hT ((ty_iff_entier hβ hR).mpr hty) hlim


end AubeAire
end


/- Part GrillesAire -/

/-!
The premises of the three grids give `CibleMultiple` at s = 1 before the passage to the spectral conclusion. An upper bound on the spectrum alone does not give the
flux bound that is needed.
-/
noncomputable section
namespace AubeAire

open Set ChaineHaar ChaineHaar.Haar NuitRectangles Module_Balayage.Balayage
set_option autoImplicit false

theorem cible_courte {β : ℝ} (hβ : 0 ≤ β) (h : Durees.Hyp (FHaar β) 1) :
    CibleMultiple (FHaar β) 1 := by
  obtain ⟨_, hboite⟩ := boite_entiere β hβ
  exact Durees.vers_cible (RaccordHaar.transfert_table hboite) le_rfl h

theorem cible_amorce : ∀ β ∈ Icc 0 amorce, CibleMultiple (FHaar β) 1 := by
  intro β hβ
  apply cible_courte hβ.1
  refine .inr (.inr (.inl ((Q_fort_couplage_Haar β hβ.1 6 6 6 2).trans ?_)))
  have hi := hβ.2
  unfold amorce at hi
  norm_num
  linarith only [hi]

theorem cible_strate {x y β : ℝ} (hxy : x < y) (h : PasTrois x y)
    (hβ : 0 ≤ β) (ht : β ∈ Icc x y) : CibleMultiple (FHaar β) 1 := by
  rcases h with h₀ | h₁ | h₂
  · exact cible_courte hβ (.inr (.inr (.inl (strate_choix hxy h₀ β ht))))
  · exact cible_courte hβ (.inl (strate_choix hxy h₁ β ht))
  · exact .inr (strate_choix hxy h₂ β ht)

theorem cible_prolonger {b : ℝ} {x : ℕ → ℝ} {K : ℕ}
    (hb : ∀ β ∈ Icc 0 b, CibleMultiple (FHaar β) 1)
    (hj : 0 < K → x 0 ≤ b)
    (h : ∀ k, k < K → x k < x (k + 1) ∧ PasTrois (x k) (x (k + 1))) :
    ∀ β ∈ Icc 0 (bout_grille b x K), CibleMultiple (FHaar β) 1 := by
  rcases Nat.eq_zero_or_pos K with hK | hK
  · simpa only [bout_grille, if_pos hK] using hb
  rw [bout_grille, if_neg hK.ne']
  intro β hβ
  rcases le_or_gt β b with hleft | hright
  · exact hb β ⟨hβ.1, hleft⟩
  have ht : β ∈ Icc (x 0) (x K) :=
    ⟨(hj hK).trans hright.le, (le_max_iff.mp hβ.2).resolve_left hright.not_ge⟩
  exact couverture (x := x) (P := fun t => 0 ≤ t → CibleMultiple (FHaar t) 1) hK
    (fun k hk _ hu hpos => cible_strate (h k hk).1 (h k hk).2 hpos hu) β ht hβ.1

section Grilles
variable {x₀ x₁ x₂ : ℕ → ℝ} {K₀ K₁ K₂ : ℕ} {βmax : ℝ}
    (h₀ : ∀ k, k < K₀ → x₀ k < x₀ (k + 1) ∧
      PasBalayage 6 6 6 2 (x₀ k) (x₀ (k + 1)) (181531/1000000))
    (h₁ : ∀ k, k < K₁ → x₁ k < x₁ (k + 1) ∧
      PasBalayage 6 6 6 3 (x₁ k) (x₁ (k + 1)) (6174/100000))
    (h₂ : ∀ k, k < K₂ → x₂ k < x₂ (k + 1) ∧
      PasBalayage 8 8 8 4 (x₂ k) (x₂ (k + 1)) (63/1000))
    (j₀ : 0 < K₀ → x₀ 0 ≤ amorce)
    (j₁ : 0 < K₁ → x₁ 0 ≤ bout_grille amorce x₀ K₀)
    (j₂ : 0 < K₂ → x₂ 0 ≤ bout_grille (bout_grille amorce x₀ K₀) x₁ K₁)
    (fin : βmax ≤ bout_grille (bout_grille (bout_grille amorce x₀ K₀) x₁ K₁) x₂ K₂)

include h₀ h₁ h₂ j₀ j₁ j₂ fin

theorem cible_trois_grilles : ∀ β ∈ Icc 0 βmax, CibleMultiple (FHaar β) 1 := by
  have z₀ := cible_prolonger (x := x₀) (K := K₀) cible_amorce j₀
    (fun k hk => ⟨(h₀ k hk).1, Or.inl (h₀ k hk).2⟩)
  have z₁ := cible_prolonger (x := x₁) (K := K₁) z₀ j₁
    (fun k hk => ⟨(h₁ k hk).1, Or.inr (Or.inl (h₁ k hk).2)⟩)
  have z₂ := cible_prolonger (x := x₂) (K := K₂) z₁ j₂
    (fun k hk => ⟨(h₂ k hk).1, Or.inr (Or.inr (h₂ k hk).2)⟩)
  exact fun β hβ => z₂ β ⟨hβ.1, hβ.2.trans fin⟩

/-- The seven premises of `trois_grilles`, then the two inputs `TY` and convergence, which are hypotheses here. -/
theorem loi_aire_trois_grilles (Wilson : ℝ → Famille)
    (hty : ∀ β ∈ Icc 0 βmax, ∀ R T : ℕ, 1 ≤ R → 1 ≤ T → TY β (Wilson β) R T)
    (hlim : ∀ β ∈ Icc 0 βmax, CibleMultiple (FHaar β) 1 →
      ∀ R T : ℕ, 1 ≤ R → 1 ≤ T → ∃ ν : ℝ, Limite4 (Wilson β R T) ν) :
    ∀ β ∈ Icc 0 βmax, ∀ R T : ℕ, 1 ≤ R → 1 ≤ T →
      ∃ ν : ℝ, Limite4 (Wilson β R T) ν ∧ 0 ≤ ν ∧
        ν ≤ Real.exp (-(3/(1400:ℝ)^2) * R * T) := by
  intro β hβ R T hR hT
  have hx := cible_trois_grilles h₀ h₁ h₂ j₀ j₁ j₂ fin β hβ
  simpa only [Nat.cast_one, mul_one] using
    loi_aire β hβ.1 le_rfl hx (Wilson β) R T hR hT
      (hty β hβ R T hR hT) (hlim β hβ hx R T hR hT)

end Grilles

end AubeAire
end


/- Part LoiWilson -/
noncomputable section
namespace TYAube
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu AubeFlux Limite4D Limite4D.Cylindre AubeHolder
set_option autoImplicit false
set_option maxHeartbeats 1500000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

open Limite4D.Rectangle NuitRectangles Module_Balayage.Balayage Set

/- CONDITIONAL STATEMENT, PART (c): area law. Let β ≥ 0 and s ≥ 1, and suppose that one small box passes the test `CibleMultiple (FHaar β) s`. For all integers
R, T ≥ 1 the mean value of the R × T Wilson loop has a limit ν along periodic boxes, with 0 ≤ ν ≤ exp(−3RT/(1400 s)²), and it differs from ν by at most
`borne s (max R T) 1 m` as soon as all sides are ≥ m ≥ max(260 s, 2 max(R,T) + 1). -/
theorem loi_aire (β : ℝ) (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple (FHaar β) s) (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
       ν ≤ Real.exp (-(3/(1400*(s:ℝ))^2) * R * T) ∧
       ∀ a b c d m : ℕ, max (260*s) (2*max R T+1) ≤ m →
         m ≤ a → m ≤ b → m ≤ c → m ≤ d →
         |Wilson β R T a b c d - ν| ≤ borne s (max R T) 1 m := by
  obtain ⟨ν,hν,herr⟩ := limite_wilson β hβ hs hx R T
  have ty : AubeAire.TY β (Wilson β) R T := by
    intro n₁ n₂ b c h₁ h₂ hb hc
    exact ty_haar β hβ hR h₁ hT h₂ hb hc
  obtain ⟨v,hv,h0,hA⟩ := AubeAire.loi_aire β hβ hs hx (Wilson β) R T hR hT ty ⟨ν,hν⟩
  have e : v = ν := tendsto_nhds_unique (AubeAire.Limite4.sur_flux hv (s:=1) le_rfl)
    (AubeAire.Limite4.sur_flux hν (s:=1) le_rfl)
  subst v
  exact ⟨ν,hν,h0,hA,herr⟩

theorem tension_pos {s : ℕ} (hs : 1 ≤ s) : 0 < (3:ℝ)/(1400*(s:ℝ))^2 := by
  have hp : (0:ℝ) < s := by exact_mod_cast (show 0 < s by omega)
  positivity

theorem aire_amorce (β : ℝ) (hβ : 0 ≤ β) (hb : β ≤ amorce)
    (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧ ν ≤ Real.exp (-(3/(1400:ℝ)^2) * R * T) := by
  obtain ⟨ν,hν,h0,hA,_⟩ := loi_aire β hβ le_rfl (AubeAire.cible_amorce β ⟨hβ,hb⟩) R T hR hT
  exact ⟨ν,hν,h0,by simpa only [Nat.cast_one,mul_one] using hA⟩

section Grilles
variable {x₀ x₁ x₂ : ℕ → ℝ} {K₀ K₁ K₂ : ℕ} {βmax : ℝ}
    (h₀ : ∀ k, k < K₀ → x₀ k < x₀ (k + 1) ∧
      PasBalayage 6 6 6 2 (x₀ k) (x₀ (k + 1)) (181531/1000000))
    (h₁ : ∀ k, k < K₁ → x₁ k < x₁ (k + 1) ∧
      PasBalayage 6 6 6 3 (x₁ k) (x₁ (k + 1)) (6174/100000))
    (h₂ : ∀ k, k < K₂ → x₂ k < x₂ (k + 1) ∧
      PasBalayage 8 8 8 4 (x₂ k) (x₂ (k + 1)) (63/1000))
    (j₀ : 0 < K₀ → x₀ 0 ≤ amorce)
    (j₁ : 0 < K₁ → x₁ 0 ≤ bout_grille amorce x₀ K₀)
    (j₂ : 0 < K₂ → x₂ 0 ≤ bout_grille (bout_grille amorce x₀ K₀) x₁ K₁)
    (fin : βmax ≤ bout_grille (bout_grille (bout_grille amorce x₀ K₀) x₁ K₁) x₂ K₂)

include h₀ h₁ h₂ j₀ j₁ j₂ fin

theorem loi_aire_trois_grilles : ∀ β ∈ Icc 0 βmax, ∀ R T : ℕ, 1 ≤ R → 1 ≤ T →
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
      ν ≤ Real.exp (-(3/(1400:ℝ)^2) * R * T) := by
  intro β hβ R T hR hT
  have hx := AubeAire.cible_trois_grilles h₀ h₁ h₂ j₀ j₁ j₂ fin β hβ
  obtain ⟨ν,hν,h0,hA,_⟩ := loi_aire β hβ.1 le_rfl hx R T hR hT
  exact ⟨ν,hν,h0,by simpa only [Nat.cast_one,mul_one] using hA⟩

end Grilles

end TYAube
end


/- Part Raccourci -/
noncomputable section
namespace RotationCourte
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu Limite4D Limite4D.Rectangle
open AxeEntier NuitRectangles Real
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

def Prix (f : ℕ → ℝ) : Prop :=
  2 * f 2 - f 4 ≤ 2 * log (1 + 292/10000)

theorem prix_reste {f r : ℕ → ℝ} (p : Profil f r) (hr : r 2 ≤ 292/10000) : Prix f := by
  obtain ⟨a,h⟩ := p.forme
  have h2 := log_le_log (show 0 < 1+r 2 by linarith [p.nn 2 le_rfl])
      (add_le_add_right hr 1)
  have h4 := log_nonneg (show 1 ≤ 1 + r 4 by linarith [p.nn 4 (by decide)])
  unfold Prix
  rw [h 2 le_rfl,h 4 (by decide)]
  norm_num
  linarith

theorem depart {f : ℕ → ℝ} (h : Prix f) : Bon f 4 2 (172199/1000000) := by
  have H : ((1 + 292/10000:ℝ)^4) * (1+(172199/1000000:ℝ)^4)^2 ≤
      (1+(172199/1000000:ℝ)^2)^4 := by norm_num
  have hL := log_le_log (by positivity) H
  rw [log_mul (by positivity) (by positivity),log_pow,log_pow,log_pow] at hL
  unfold Prix at h
  unfold Bon
  norm_num at hL h ⊢
  linarith

theorem de4vers5 {F R : Table} (h : Boite F R)
    (hx : Bon (F 4 4 4) 4 2 (172199/1000000)) :
    Bon (F 5 5 5) 5 3 (251004/1000000) := by
  refine quatre_axes (t:=172199/1000000) (u:=194594/1000000) (v:=220564/1000000) (w:=251004/1000000)
    h (by decide : 2 ≤ 2) (by decide : 2 < 4) (by decide : 4 ≤ 5)
    (by decide : 2 ≤ 3) (by decide : 3 ≤ 4) ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ hx ?_ ?_ ?_
  all_goals norm_num


theorem de5vers6 {F R : Table} (h : Boite F R)
    (hx : Bon (F 5 5 5) 5 3 (251004/1000000)) :
    Bon (F 6 6 6) 6 4 (315341/1000000) := by
  refine quatre_axes (t:=251004/1000000) (u:=270236/1000000) (v:=291550/1000000) (w:=315341/1000000)
    h (by decide : 2 ≤ 3) (by decide : 3 < 5) (by decide : 5 ≤ 6)
    (by decide : 3 ≤ 4) (by decide : 4 ≤ 5) ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ hx ?_ ?_ ?_
  all_goals norm_num


theorem de6vers7 {F R : Table} (h : Boite F R)
    (hx : Bon (F 6 6 6) 6 4 (315341/1000000)) :
    Bon (F 7 7 7) 7 4 (372249/1000000) := by
  refine quatre_axes (t:=315341/1000000) (u:=332692/1000000) (v:=351578/1000000) (w:=372249/1000000)
    h (by decide : 2 ≤ 4) (by decide : 4 < 6) (by decide : 6 ≤ 7)
    (by decide : 4 ≤ 4) (by decide : 4 ≤ 6) ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ hx ?_ ?_ ?_
  all_goals norm_num


theorem de7vers8 {F R : Table} (h : Boite F R)
    (hx : Bon (F 7 7 7) 7 4 (372249/1000000)) :
    Bon (F 8 8 8) 8 4 (420636/1000000) := by
  refine quatre_axes (t:=372249/1000000) (u:=387400/1000000) (v:=403490/1000000) (w:=420636/1000000)
    h (by decide : 2 ≤ 4) (by decide : 4 < 7) (by decide : 7 ≤ 8)
    (by decide : 4 ≤ 4) (by decide : 4 ≤ 7) ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ hx ?_ ?_ ?_
  all_goals norm_num


theorem lit_q {f r : ℕ → ℝ} {L : ℕ} (p : Profil f r) (hl : 4 < L) (hu : L ≤ 8)
    {t : ℝ} (ht : 0 ≤ t) (ht1 : t < 1) (b : Bon f L 4 t) :
    2 * f 4 - f 8 ≤ 2 * t^4 := by
  have g := borne_croisee p (by decide : 2 ≤ 4) hl le_rfl hl.le hu ht ht1 b
  have h := log_le_sub_one_of_pos (show 0 < 1 + t^4 by positivity)
  have k := log_nonneg (show 1 ≤ 1+t^8 by linarith [show 0 ≤ t^8 by positivity])
  unfold Bon at g
  push_cast at g
  linarith

theorem deux_sorties {F R : Table} (h : Boite F R) (hx : Prix (F 4 4 4)) :
    2 * F 6 6 6 4 - F 6 6 6 8 ≤ 19777/1000000 ∧
    2 * F 8 8 8 4 - F 8 8 8 8 ≤ 62612/1000000 := by
  have b := de5vers6 h (de4vers5 h (depart hx))
  have g := de7vers8 h (de6vers7 h b)
  constructor
  · exact (lit_q (h.courbe ..) (by decide : 4 < 6) (by decide) (by norm_num) (by norm_num) b).trans (by norm_num)
  · exact (lit_q (h.courbe ..) (by decide : 4 < 8) (by decide) (by norm_num) (by norm_num) g).trans (by norm_num)

theorem a_six {F R : Table} (h : Boite F R) (hx : Prix (F 4 4 4)) :
    2 * F 6 6 6 4 - F 6 6 6 8 ≤ 19777/1000000 := by
  have b := de5vers6 h (de4vers5 h (depart hx))
  exact (lit_q (h.courbe ..) (by decide : 4 < 6) (by decide) (by norm_num) (by norm_num) b).trans (by norm_num)

theorem cible {β : ℝ} (hβ : 0 ≤ β) (h : Prix (FHaar β 4 4 4)) :
    CibleMultiple (FHaar β) 1 := by
  obtain ⟨R,b⟩ := boite_entiere β hβ
  exact Or.inl ((a_six b h).trans (by norm_num))

theorem cible_reste {β : ℝ} (hβ : 0 ≤ β) {r : ℕ → ℝ}
    (p : Profil (FHaar β 4 4 4) r) (hr : r 2 ≤ 292/10000) :
    CibleMultiple (FHaar β) 1 := cible hβ (prix_reste p hr)

theorem aire_courte {β : ℝ} (hβ : 0 ≤ β) (h : Prix (FHaar β 4 4 4))
    (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
      ν ≤ exp (-(3/(1400:ℝ)^2) * R * T) := by
  obtain ⟨ν,hν,h0,hA,_⟩ := TYAube.loi_aire β hβ le_rfl (cible hβ h) R T hR hT
  exact ⟨ν,hν,h0,by simpa only [Nat.cast_one,mul_one] using hA⟩


end RotationCourte
end


/- Part PrixDeux -/
noncomputable section
namespace RotationCourte
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu Limite4D Limite4D.Rectangle
open AxeEntier NuitRectangles Real
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

def Eprouvette (β : ℝ) : Prop :=
  (ZHaar β 4 4 4 2)^2 ≤ (2573/2500:ℝ)^2 * ZHaar β 4 4 4 4

theorem prix_iff (β : ℝ) : Prix (FHaar β 4 4 4) ↔ Eprouvette β := by
  have p := ZHaar_pos β 4 4 4 2
  have q := ZHaar_pos β 4 4 4 4
  unfold Prix Eprouvette FHaar
  rw [sub_le_iff_le_add, ← exp_le_exp, exp_add, two_mul, exp_add, exp_log p,
    two_mul, exp_add, exp_log q, exp_log (by norm_num : (0:ℝ)<1+292/10000)]
  norm_num [pow_two]

theorem prix_lambda {β L : ℝ} (h : ZHaar β 4 4 4 2 ≤ L^2 * (1+292/10000))
    (h4 : L^4 ≤ ZHaar β 4 4 4 4) : Prix (FHaar β 4 4 4) := by
  rw [prix_iff]
  calc
    _ ≤ _ := pow_le_pow_left₀ (ZHaar_pos β 4 4 4 2).le h 2
    _ = (2573/2500:ℝ)^2 * L^4 := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_left h4 (by positivity)

/- NOTE. The hypothesis `ext` of the next theorem is not proved in this file. The number 0.17087 and the range 0 ≤ β ≤ 0.87 are those announced on paper in
the public repository `saigyujikingyo-png/yang-mills-math-tools`, directory `research/spatial-perimeter67-2026-12-12` (commit 15eb61cb, 12 December 2026). -/
theorem deux_grilles_870
    (ext : ∀ β ∈ Set.Icc (0:ℝ) (87/100), ∃ L : ℝ,
      ZHaar β 4 4 4 2 ≤ L^2 * (1+(17087/100000:ℝ)^2) ∧ L^4 ≤ ZHaar β 4 4 4 4)
    (β : ℝ) (hβ : β ∈ Set.Icc (0:ℝ) (87/100)) :
    Prix (FHaar β 4 4 4) ∧
    2 * FHaar β 6 6 6 4 - FHaar β 6 6 6 8 ≤ 19777/1000000 ∧
    2 * FHaar β 8 8 8 4 - FHaar β 8 8 8 8 ≤ 62612/1000000 ∧
    ∀ R T : ℕ, 1 ≤ R → 1 ≤ T → ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
      ν ≤ exp (-(3/(1400:ℝ)^2) * R * T) := by
  obtain ⟨L,hl,h4⟩ := ext β hβ
  have h := prix_lambda (hl.trans (mul_le_mul_of_nonneg_left (by norm_num :
    (1+(17087/100000:ℝ)^2) ≤ 1+292/10000) (sq_nonneg L))) h4
  obtain ⟨_,H⟩ := boite_entiere β hβ.1
  obtain ⟨q6,q8⟩ := deux_sorties H h
  exact ⟨h,q6,q8,aire_courte hβ.1 h⟩


end RotationCourte
end


/- Part PetiteBoite -/
noncomputable section
namespace QuatreVersSix
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu Limite4D Limite4D.Rectangle
open NuitAxeEntier NuitRectangles Real
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

/-- A sufficient test on a smaller box, with all lengths multiplied by s: 2 F(4s,4s,4s,2s) − F(4s,4s,4s,4s) ≤ 0.058. -/
def Petite (F : Table) (s : ℕ) : Prop :=
  2 * F (s*4) (s*4) (s*4) (s*2) - F (s*4) (s*4) (s*4) (s*4) ≤ 58/1000

theorem debut {f : ℕ → ℝ} (h : 2 * f 2 - f 4 ≤ 58/1000) :
    Bon f 4 2 (172872/1000000) := by
  let t : ℝ := 172872/1000000
  let x : ℝ := t^2/(1+t^2+t^4)
  have he := Real.sum_range_le_log_div (x:=x) (by unfold x t; norm_num) (by unfold x t; norm_num) 2
  rw [show (1+x)/(1-x) = (1+t^2)^2/(1+t^4) by unfold x t; norm_num,
    log_div (by positivity) (by positivity),log_pow] at he
  unfold Bon
  norm_num [Finset.sum_range_succ,x,t] at he ⊢
  linarith

theorem de4vers5 {F R : Table} (h : Boite F R)
    (hx : Bon (F 4 4 4) 4 2 (172872/1000000)) :
    Bon (F 5 5 5) 5 3 (252075/1000000) := by
  refine quatre_axes (t:=172872/1000000) (u:=195372/1000000) (v:=221471/1000000) (w:=252075/1000000)
    h (by decide : 2 ≤ 2) (by decide : 2 < 4) (by decide : 4 ≤ 5)
    (by decide : 2 ≤ 3) (by decide : 3 ≤ 4) ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ hx ?_ ?_ ?_
  all_goals norm_num


theorem de5vers6 {F R : Table} (h : Boite F R)
    (hx : Bon (F 5 5 5) 5 3 (252075/1000000)) :
    Bon (F 6 6 6) 6 4 (316819/1000000) := by
  refine quatre_axes (t:=252075/1000000) (u:=271420/1000000) (v:=292868/1000000) (w:=316819/1000000)
    h (by decide : 2 ≤ 3) (by decide : 3 < 5) (by decide : 5 ≤ 6)
    (by decide : 3 ≤ 4) (by decide : 4 ≤ 5) ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ hx ?_ ?_ ?_
  all_goals norm_num



theorem lit_q6 {f r : ℕ → ℝ} (p : Profil f r) (b : Bon f 6 4 (316819/1000000)) :
    2 * f 4 - f 8 ≤ 199477/10000000 := by
  have g := borne_croisee p (by decide : 2 ≤ 4) (by decide : 4 < 6)
    le_rfl (by decide : 4 ≤ 6) (by decide : 6 ≤ 8) (by norm_num) (by norm_num) b
  let t : ℝ := 316819/1000000
  let x : ℝ := t^4/(1+t^4+t^8)
  have he := Real.log_div_le_sum_range_add (x:=x) (by unfold x t; norm_num) (by unfold x t; norm_num) 2
  rw [show (1+x)/(1-x) = (1+t^4)^2/(1+t^8) by unfold x t; norm_num,
    log_div (by positivity) (by positivity),log_pow] at he
  unfold Bon at g
  norm_num [Finset.sum_range_succ,x,t] at he g
  linarith

theorem six {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s) (hx : Petite F s) :
    2 * F (s*6) (s*6) (s*6) (s*4) - F (s*6) (s*6) (s*6) (s*8) ≤ 199477/10000000 := by
  have b := h.multiples hs
  exact lit_q6 (b.courbe 6 6 6) (de5vers6 b (de4vers5 b (debut hx)))

theorem cible {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s) (hx : Petite F s) :
    CibleMultiple F s := Or.inl ((six h hs hx).trans (by norm_num))

/- NOTE. For β ≥ 0, the test `Petite` at scale s implies the test `CibleMultiple` at scale s. -/
theorem cible_haar {β : ℝ} (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s) (hx : Petite (FHaar β) s) :
    CibleMultiple (FHaar β) s := by
  obtain ⟨_,h⟩ := boite_entiere β hβ
  exact cible (RaccordHaar.transfert_table h) hs hx


end QuatreVersSix
end


/- Part AirePetite -/
noncomputable section
namespace QuatreVersSix
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu Limite4D Limite4D.Rectangle
open NuitAxeEntier NuitRectangles Real
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

/-- Part (c) from the test on the smaller box: Q_{2s}((4s)³) ≤ 0.058. -/
theorem aire {β : ℝ} (hβ : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : 2 * FHaar β (s*4) (s*4) (s*4) (s*2) - FHaar β (s*4) (s*4) (s*4) (s*4) ≤ 58/1000)
    (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
       ν ≤ exp (-(3/(1400*(s:ℝ))^2) * R * T) ∧
       ∀ a b c d m : ℕ, max (260*s) (2*max R T+1) ≤ m →
         m ≤ a → m ≤ b → m ≤ c → m ≤ d →
         |Wilson β R T a b c d - ν| ≤ borne s (max R T) 1 m :=
  TYAube.loi_aire β hβ hs (cible_haar hβ hs hx) R T hR hT

/- NOTE. The hypothesis `ext` (the test on the smaller box for all 0 ≤ β ≤ 0.87) is not proved in this file. See the note at `aire_de_purete`. -/
theorem aire_intervalle
    (ext : ∀ β ∈ Set.Icc (0:ℝ) (87/100), 2 * FHaar β 4 4 4 2 - FHaar β 4 4 4 4 ≤ 58/1000)
    (β : ℝ) (hβ : β ∈ Set.Icc (0:ℝ) (87/100)) (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
      ν ≤ exp (-(3/(1400:ℝ)^2) * R * T) := by
  obtain ⟨ν,hν,h0,hA,_⟩ := aire hβ.1 le_rfl (ext β hβ) R T hR hT
  exact ⟨ν,hν,h0,by simpa only [Nat.cast_one,mul_one] using hA⟩

/-- A bound on a ratio of two partition functions implies the test on the smaller box at s = 1. The bound h is a hypothesis. -/
theorem petite_de_purete {β : ℝ}
    (h : 94406/100000 * (ZHaar β 4 4 4 2)^2 ≤ ZHaar β 4 4 4 4) :
    2 * FHaar β 4 4 4 2 - FHaar β 4 4 4 4 ≤ 58/1000 := by
  let p : ℝ := 94406/100000
  let x : ℝ := (1-p)/(1+p)
  have he := Real.log_div_le_sum_range_add (x:=x) (by unfold x p; norm_num) (by unfold x p; norm_num) 2
  rw [show (1+x)/(1-x) = p⁻¹ by unfold x p; norm_num,log_inv] at he
  have hp := ZHaar_pos β 4 4 4 2
  have hh := log_le_log (by positivity) h
  rw [log_mul (by positivity) (by positivity),log_pow] at hh
  unfold FHaar
  norm_num [Finset.sum_range_succ,x,p] at he hh
  linarith

/- NOTE. The hypothesis `ext`, that is 0.94406 · Z(4³×2)² ≤ Z(4³×4) for all 0 ≤ β ≤ 0.87, is not proved in this file. The bound and its range are those
announced on paper in the public repository `saigyujikingyo-png/yang-mills-math-tools`, directory `research/spatial-perimeter67-2026-12-12` (commit
15eb61cb, 12 December 2026). -/
theorem aire_de_purete
    (ext : ∀ β ∈ Set.Icc (0:ℝ) (87/100), 94406/100000 * (ZHaar β 4 4 4 2)^2 ≤ ZHaar β 4 4 4 4)
    (β : ℝ) (hβ : β ∈ Set.Icc (0:ℝ) (87/100)) (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
      ν ≤ exp (-(3/(1400:ℝ)^2) * R * T) :=
  aire_intervalle (fun γ hγ => petite_de_purete (ext γ hγ)) β hβ R T hR hT


end QuatreVersSix
end


/- Part CordeHS -/

/-! Contrôle du reste à deux pas par la corde du carré sur [m,M]. -/
noncomputable section
namespace AubeRang
open MeasureTheory ChaineHaar.Noyau Limite4D NuitHaarTordu AubeFlux
set_option autoImplicit false
set_option maxHeartbeats 800000

/-- La multiplication par le carré (uv)² n'impose aucun signe à u ni à v. -/
lemma corde {m M t : ℝ} (hl : m ≤ t) (hu : t ≤ M) (u v : ℝ) :
    (u*t*v)^2 ≤ ((m+M)*u) * ((u*t*v)*v) - (m*M*u^2) * v^2 := by
  have h := mul_nonneg (mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hu))
    (sq_nonneg (u*v))
  linarith only [h]

variable {X : Type*} [MeasurableSpace X] {μ : Measure X} [IsProbabilityMeasure μ]
  {k j : X → X → ℝ} {e m M : ℝ} {D : X → ℝ}

lemma corde_ligne (μ : Measure X) [IsProbabilityMeasure μ]
    (hk : Borne k) (hD : MB D) (h : ∀ x y, k x y = D x * j x y * D y)
    (hj : ∀ x y, m ≤ j x y ∧ j x y ≤ M) (x : X) :
    (∫ y, k x y ^ 2 ∂μ) ≤
      (m+M) * (D x * agit μ k D x) - (m*M*(∫ y, D y ^ 2 ∂μ)) * D x ^ 2 := by
  have hkx := ligne hk x
  have i₁ := ((hkx.mul hD).int μ).const_mul ((m+M)*D x)
  have i₂ := ((mb_carre hD).int μ).const_mul (m*M*D x^2)
  calc
    _ ≤ ∫ y, ((m+M)*D x) * (k x y * D y) - (m*M*D x^2) * D y^2 ∂μ := by
      refine integral_mono ((mb_carre hkx).int μ) (i₁.sub i₂) ?_
      intro y
      dsimp only
      rw [h x y]
      exact corde (hj x y).1 (hj x y).2 (D x) (D y)
    _ = _ := by
      rw [integral_sub i₁ i₂, integral_const_mul, integral_const_mul, agit]
      ring

/-- On teste la majoration de la forme sur le seul vecteur D. -/
theorem hs_corde (ht : Transfert μ k e) (hD : MB D)
    (h : ∀ x y, k x y = D x * j x y * D y)
    (hm : 0 < m) (hmM : m ≤ M) (hj : ∀ x y, m ≤ j x y ∧ j x y ≤ M) :
    hs μ k ≤ (m+M) * e * (∫ x, D x ^ 2 ∂μ) - m*M*(∫ x, D x ^ 2 ∂μ)^2 := by
  have i₀ : Integrable (fun x => ∫ y, k x y ^ 2 ∂μ) μ :=
    MassGap.KernelPower.integrable_rowsq ⟨ht.borne.mes, ht.borne.borne⟩
  have i₁ := ((hD.mul (agit_mb (μ:=μ) ht.borne hD)).int μ).const_mul (m+M)
  have i₂ := ((mb_carre hD).int μ).const_mul (m*M*(∫ x, D x ^ 2 ∂μ))
  have hq : (∫ x, D x * agit μ k D x ∂μ) ≤ e * ∫ x, D x^2 ∂μ := by
    simpa only [pow_one] using! ht.forme (n:=1) le_rfl hD
  have hd := integral_mono i₀ (i₁.sub i₂)
    (corde_ligne μ ht.borne hD h hj)
  simp only [Pi.sub_apply] at hd
  rw [integral_sub i₁ i₂, integral_const_mul, integral_const_mul] at hd
  refine hd.trans ?_
  have h0 : 0 ≤ m+M := by linarith only [hm,hmM]
  linarith only [mul_le_mul_of_nonneg_left hq h0]

/-- Le sommet de la parabole est atteint en X = (m+M)e/(2mM).
La borne reste valable quand le vecteur d'essai est nul. -/
lemma parabole {X Z : ℝ} (hm : 0 < m) (hM : 0 < M)
    (hz : Z ≤ (m+M) * e * X - m*M*X^2) :
    4*m*M*Z ≤ (m+M)^2 * e^2 := by
  have hh := mul_le_mul_of_nonneg_left hz (by positivity : 0 ≤ 4*m*M)
  linarith only [hh, sq_nonneg (2*m*M*X - (m+M)*e)]

theorem reste_corde (ht : Transfert μ k e) (hD : MB D)
    (h : ∀ x y, k x y = D x * j x y * D y)
    (hm : 0 < m) (hmM : m ≤ M) (hj : ∀ x y, m ≤ j x y ∧ j x y ≤ M)
    {r : ℝ} (hz : hs μ k = e^2 * (1+r)) :
    r ≤ (M-m)^2 / (4*m*M) := by
  have hM := hm.trans_le hmM
  have he := ht.epos
  have hp := parabole hm hM (hs_corde ht hD h hm hmM hj)
  rw [hz] at hp
  apply (le_div_iff₀ (by positivity : 0 < 4*m*M)).mpr
  apply le_of_mul_le_mul_left _ (sq_pos_of_pos he)
  linarith only [hp]

end AubeRang
end


/- Part RangUn -/

/-! Reste à deux pas dans la même boîte de Haar que pour la limite périodique. -/
noncomputable section
namespace AubeRang
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
  Limite4D NuitHaarTordu AubeFlux SeuilOptimal
set_option autoImplicit false
set_option maxHeartbeats 1000000
variable {a b c : ℕ}

def D (β : ℝ) (x : Etat a b c) : ℝ :=
  Real.sqrt (TransfertFini.spatial (slice3 a b c) (WilsonQuat.wilsonW β) x)

def J (β : ℝ) (x y : Etat a b c) : ℝ :=
  ∫ h, TransfertFini.temporal (slice3 a b c) (WilsonQuat.wilsonW β) x h y
    ∂(Measure.pi fun _ : Site3 a b c => haarSU2)

lemma D_mb (β : ℝ) (a b c : ℕ) : MB (D (a:=a) (b:=b) (c:=c) β) := by
  have hc : Continuous (D (a:=a) (b:=b) (c:=c) β) :=
    Real.continuous_sqrt.comp (continuous_poidsGen (pas3 a b c) β)
  obtain ⟨C,hC⟩ := (isCompact_range hc.norm).bddAbove
  refine ⟨hc.measurable,C,fun x => ?_⟩
  rw [← Real.norm_eq_abs]
  exact hC (Set.mem_range_self x)

theorem reste_haar (β : ℝ) (hβ : 0 ≤ β) {r : ℕ → ℝ} (ht : TracePropre β a b c r)
    {m M : ℝ} (hm : 0 < m) (hmM : m ≤ M)
    (hJ : ∀ x y : Etat a b c, m ≤ J β x y ∧ J β x y ≤ M) :
    r 2 ≤ (M-m)^2 / (4*m*M) := by
  let μ := mesTranche a b c
  let k := noyauT β a b c
  letI : IsProbabilityMeasure μ := by unfold μ mesTranche; infer_instance
  obtain ⟨φ,e,he,hφ,hZ⟩ := ht
  have h : Transfert μ k e :=
    ⟨noyauT_borne .., noyauT_symm β a b c, fun x y => (noyauT_pos β a b c x y).le,
      psd_noyauT β hβ a b c, he, φ, hφ⟩
  have hh : ZHaar β a b c 2 = hs μ k :=
    (ZHaar_cyc β a b c 2).trans (cyc_pair μ h.borne h.symm 1 le_rfl)
  exact reste_corde h (D_mb β a b c) (fun _ _ => rfl) hm hmM hJ
    (hh.symm.trans (hZ 2 le_rfl))

/-- Toute la table est rendue avec la borne, y compris les axes
qui ne sont pas ceux de la section testée. -/
theorem boite_rang1 (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ)
    {m M : ℝ} (hm : 0 < m) (hmM : m ≤ M)
    (hJ : ∀ x y : Etat a b c, m ≤ J β x y ∧ J β x y ≤ M) :
    ∃ r : Obs, NuitAxeEntier.Boite (FHaar β) r ∧ r a b c 2 ≤ (M-m)^2 / (4*m*M) := by
  obtain ⟨r,hb,ht⟩ := boite_propre β hβ
  exact ⟨r,hb,reste_haar β hβ (ht a b c) hm hmM hJ⟩

theorem profil_rang1 (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ) {M : ℝ} (hM : 1 ≤ M)
    (hJ : ∀ x y : Etat a b c, 1 ≤ J β x y ∧ J β x y ≤ M) :
    ∃ r, AxeEntier.Profil (FHaar β a b c) r ∧ r 2 ≤ (M-1)^2/(4*M) := by
  obtain ⟨r,hb,ht⟩ := profil_propre β hβ a b c
  refine ⟨r,ht,?_⟩
  simpa only [mul_one] using reste_haar β hβ hb zero_lt_one hM hJ

lemma relacher {M : ℝ} (hM : 1 ≤ M) :
    (M-1)^2/(4*M) ≤ ((M-1)/2)^2 := by
  rw [div_pow]
  exact div_le_div_of_nonneg_left (sq_nonneg _) (by norm_num) (by linarith)

theorem profil_demi (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ) {M : ℝ} (hM : 1 ≤ M)
    (hJ : ∀ x y : Etat a b c, 1 ≤ J β x y ∧ J β x y ≤ M) :
    ∃ r, AxeEntier.Profil (FHaar β a b c) r ∧ r 2 ≤ ((M-1)/2)^2 := by
  obtain ⟨r,hp,hr⟩ := profil_rang1 β hβ a b c hM hJ
  exact ⟨r,hp,hr.trans (relacher hM)⟩

theorem q2_profil {β : ℝ} {r : ℕ → ℝ} (hp : AxeEntier.Profil (FHaar β a b c) r)
    {x : ℝ} (hr : r 2 ≤ x) :
    Q (FHaar β) a b c 2 ≤ 2 * Real.log (1+x) := by
  have h₂ := hp.nn 2 le_rfl
  have h₄ := hp.nn 4 (by decide)
  obtain ⟨v,hv⟩ := hp.forme
  have hl := Real.log_le_log (by linarith : 0 < 1 + r 2) (add_le_add_right hr 1)
  have hn := Real.log_nonneg (by linarith : 1 ≤ 1 + r 4)
  change 2 * FHaar β a b c 2 - FHaar β a b c 4 ≤ _
  rw [hv 2 le_rfl, hv 4 (by decide)]
  push_cast
  linarith only [hl,hn]

theorem q2_rang1 (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ) {M : ℝ} (hM : 1 ≤ M)
    (hJ : ∀ x y : Etat a b c, 1 ≤ J β x y ∧ J β x y ≤ M) :
    Q (FHaar β) a b c 2 ≤ 2 * Real.log (1+(M-1)^2/(4*M)) := by
  obtain ⟨_,hp,hr⟩ := profil_rang1 β hβ a b c hM hJ
  exact q2_profil hp hr

theorem q2_demi (β : ℝ) (hβ : 0 ≤ β) (a b c : ℕ) {M : ℝ} (hM : 1 ≤ M)
    (hJ : ∀ x y : Etat a b c, 1 ≤ J β x y ∧ J β x y ≤ M) :
    Q (FHaar β) a b c 2 ≤ 2 * Real.log (1+((M-1)/2)^2) := by
  obtain ⟨_,hp,hr⟩ := profil_demi β hβ a b c hM hJ
  exact q2_profil hp hr

end AubeRang
end


/- Part JaugeSeule -/

/-!
Intégration d'une variable de jauge SU(2) par les huit translations
droites associées aux quatre directions quaternioniques et à leurs opposés.
-/
noncomputable section
namespace AubeRang
open MeasureTheory ChaineHaar.Haar AubeFlux TYAube
set_option autoImplicit false
set_option maxHeartbeats 850000

private theorem exp_cubique {x : ℝ} (hx : |x| ≤ 1) :
    Real.exp x ≤ 1 + x + x^2/2 + x^3/6 + 5/96 * x^4 := by
  have H := (abs_le.mp (Real.exp_bound hx (show 0 < (4:ℕ) by decide))).2
  rw [← abs_pow, abs_of_nonneg (by positivity : 0 ≤ x^4)] at H
  norm_num [Finset.sum_range_succ, Nat.factorial] at H
  linarith only [H]

/-- Les termes de degrés un et trois s'annulent avant la majoration. -/
theorem cosh_borne {β x : ℝ} (hb : 0 ≤ β) (hu : β ≤ 6*0.048) (hx : x^2 ≤ 1) :
    Real.cosh (β*x) ≤ 1 + 0.0424*x^2 := by
  have hb' : β^2 ≤ (6*0.048:ℝ)^2 := pow_le_pow_left₀ hb hu 2
  have h₁ : (β*x)^2 ≤ (6*0.048:ℝ)^2*x^2 := by
    rw [mul_pow]
    exact mul_le_mul_of_nonneg_right hb' (sq_nonneg _)
  have h₂ : (β*x)^2 ≤ (6*0.048:ℝ)^2 :=
    h₁.trans (mul_le_of_le_one_right (sq_nonneg _) hx)
  have h₃ : |β*x| ≤ 1 := by
    rw [abs_le]
    constructor <;> nlinarith only [h₂]
  have h₄ : |-(β*x)| ≤ 1 := by rwa [abs_neg]
  calc
    _ ≤ 1 + (β*x)^2 * (1/2 + 5/96 * (β*x)^2) := by
      rw [Real.cosh_eq]
      linarith only [exp_cubique h₃, exp_cubique h₄]
    _ ≤ 1 + ((6*0.048)^2*x^2) * (1/2 + 5/96 * (6*0.048)^2) := by
      apply add_le_add_right
      exact mul_le_mul h₁ (by linarith only [h₂]) (by positivity) (by positivity)
    _ ≤ _ := by linarith only [sq_nonneg x]

private lemma decalage (F : Gg → ℝ) (s : Gg) :
    (∫ g, F (g*s) ∂haarSU2) = ∫ g, F g ∂haarSU2 := by
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  letI : haarSU2.IsMulRightInvariant := by
    rw [← isInvInvariant_haarSU2.inv_eq_self]
    infer_instance
  exact integral_mul_right_eq_self (μ := haarSU2) F s

private lemma signe (q g : Gg) :
    tr (q * (g * moins)⁻¹) = -tr (q * g⁻¹) := by
  have h : moins⁻¹ = moins := inv_eq_of_mul_eq_one_right carre_moins
  rw [_root_.mul_inv_rev,h,← mul_assoc,← central q,mul_assoc]
  change ((-1 : Quaternion ℝ) * ((q * g⁻¹ : Gg) : Quaternion ℝ)).re = -_
  simp [tr]

theorem jauge_nulle (q : Gg) :
    (∫ g, tr (q * g⁻¹) ∂haarSU2) = 0 := by
  have H := decalage (fun g => tr (q * g⁻¹)) moins
  simp_rw [signe, integral_neg] at H
  linarith

private lemma rotation (q g : Gg) (i : Couleur) :
    tr (q * (g * ei i)⁻¹) = coord (g⁻¹ * q) i := by
  rw [_root_.mul_inv_rev, ← mul_assoc, tr_sym, ← mul_assoc, tr_coord]

private lemma norme_un (p : Gg) : ∑ i, (coord p i)^2 = 1 := by
  simp_rw [pow_two]
  rw [← tr_dot, mul_inv_cancel]
  rfl

private lemma trace_carre (p : Gg) : (tr p)^2 ≤ 1 := by
  change (coord p 0)^2 ≤ 1
  refine le_trans ?_ (norme_un p).le
  exact Finset.single_le_sum (f := fun i => (coord p i)^2)
    (fun _ _ => sq_nonneg _) (Finset.mem_univ _)

private lemma integrable_cont {f : Gg → ℝ} (hf : Continuous f) : Integrable f haarSU2 :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- Les quatre translations par les unités de la base donnent le même
second moment. Leur somme vaut l'intégrale de 1. -/
theorem jauge_carre (q : Gg) :
    (∫ g, (tr (q * g⁻¹))^2 ∂haarSU2) = 1/4 := by
  have E (i : Couleur) :
      (∫ g : Gg, (coord (g⁻¹ * q) i)^2 ∂haarSU2) =
      ∫ g, (tr (q * g⁻¹))^2 ∂haarSU2 := by
    simp_rw [← rotation]
    exact decalage (fun g => (tr (q * g⁻¹))^2) (ei i)
  have hi (i : Couleur) : Integrable (fun g : Gg => (coord (g⁻¹ * q) i)^2) haarSU2 :=
    integrable_cont (((coord_cont i).comp (continuous_inv.mul continuous_const)).pow 2)
  have H : (∫ g : Gg, ∑ i, (coord (g⁻¹ * q) i)^2 ∂haarSU2) = 1 := by
    simp [norme_un]
  rw [integral_finsetSum _ (f := fun i (g : Gg) => (coord (g⁻¹ * q) i)^2)
    (fun i _ => hi i)] at H
  simp only [E,Fin.sum_univ_four] at H
  linarith

private lemma trace_cont_j (q : Gg) : Continuous (fun g : Gg => tr (q * g⁻¹)) :=
  tr_cont.comp (continuous_const.mul continuous_inv)

theorem jauge_cosh (β : ℝ) (q : Gg) :
    (∫ g, Real.exp (β * tr (q * g⁻¹)) ∂haarSU2) =
    ∫ g, Real.cosh (β * tr (q * g⁻¹)) ∂haarSU2 := by
  have hc : Continuous (fun g : Gg => β * tr (q * g⁻¹)) :=
    continuous_const.mul (trace_cont_j q)
  have hi : Integrable (fun g : Gg => Real.exp (β * tr (q * g⁻¹))) haarSU2 :=
    integrable_cont (Real.continuous_exp.comp hc)
  have hj : Integrable (fun g : Gg => Real.exp (-(β * tr (q * g⁻¹)))) haarSU2 :=
    integrable_cont (Real.continuous_exp.comp hc.neg)
  have H := decalage (fun g => Real.exp (β * tr (q * g⁻¹))) moins
  simp_rw [signe,mul_neg] at H
  simp_rw [Real.cosh_eq]
  rw [integral_div,integral_add hi hj,H]
  exact (add_self_div_two _).symm

private lemma moyenne_cosh_bornee {X : Type*} [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 6*0.048) (f : X → ℝ)
    (hi : Integrable (fun g => Real.cosh (β * f g)) μ)
    (hj : Integrable (fun g => (f g)^2) μ)
    (hx : ∀ g, (f g)^2 ≤ 1) (hm : (∫ g, (f g)^2 ∂μ) = 1/4) :
    (∫ g, Real.cosh (β * f g) ∂μ) ≤ 10106/10000 := by
  have hc : Integrable (fun g => 0.0424 * (f g)^2) μ := hj.const_mul 0.0424
  have hone : Integrable (fun _ : X => (1:ℝ)) μ := integrable_const _
  have hpt : ∀ g, Real.cosh (β * f g) ≤ 1 + 0.0424 * (f g)^2 :=
    fun g => cosh_borne hb hu (hx g)
  calc
    _ ≤ ∫ g, (1:ℝ) + 0.0424 * (f g)^2 ∂μ :=
      integral_mono hi (hone.add hc) hpt
    _ = _ := by
      rw [integral_add hone hc,integral_const_mul,hm,integral_const]
      norm_num

theorem jauge_seule {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 6*0.048) (q : Gg) :
    (∫ g, Real.exp (β * tr (q * g⁻¹)) ∂haarSU2) ≤ 10106/10000 := by
  rw [jauge_cosh]
  refine moyenne_cosh_bornee haarSU2 hb hu (fun g => tr (q * g⁻¹)) ?_ ?_
    (fun g => trace_carre (q * g⁻¹)) (jauge_carre q)
  · apply integrable_cont
    exact Real.continuous_cosh.comp (continuous_const.mul (trace_cont_j q))
  · apply integrable_cont
    exact (trace_cont_j q).pow 2

theorem prix_32 : (10106/10000 : ℝ)^32 ≤ 1405/1000 := by norm_num


end AubeRang
end


/- Part Paquets -/

/-! Sur le tore de côté quatre, les liens d'un même axe partant de la
    même classe de parité forment un paquet de 32 liens disjoints. -/
noncomputable section
namespace AubeRang
open BoiteWilson AubeFlux Limite4D.Cylindre TYAube
set_option autoImplicit false
set_option maxHeartbeats 1500000

def blanc (u : Site3 4 4 4) : Bool :=
  decide ((u.1.val + u.2.1.val + u.2.2.val) % 2 = 0)

theorem blanc_pas3 (u : Site3 4 4 4) (d : Fin 3) :
    blanc (pas3 4 4 4 u d) = !blanc u := by
  revert u d
  decide +kernel

theorem card_blanc (b : Bool) :
    ((Finset.univ : Finset (Site3 4 4 4)).filter (fun u => blanc u = b)).card = 32 := by
  cases b <;> decide +kernel

def signes : Temps 4 4 4 := fun u => if blanc u then moins else 1

variable (β : ℝ) (x : Etat 4 4 4) (h : Temps 4 4 4) (y : Etat 4 4 4)

def paquet (p : Fin 3 × Bool) : ℝ :=
  ∏ u : Site3 4 4 4, if blanc u = p.2 then
    Real.exp (6 * β * tr (x (u,p.1) * h (pas3 4 4 4 u p.1) *
      (y (u,p.1))⁻¹ * (h u)⁻¹)) else 1

def trLien (e : Lien3 4 4 4) : ℝ :=
  tr (x e * h (pas3 4 4 4 e.1 e.2) * (y e)⁻¹ * (h e.1)⁻¹)

theorem temporel_exp :
    temporel β x h y = Real.exp (β * ∑ e, trLien x h y e) := by
  rw [Finset.mul_sum, Real.exp_sum]
  rfl

theorem minore_temporel :
    1 + β * (∑ e : Lien3 4 4 4,
      tr (x e * h (pas3 4 4 4 e.1 e.2) * (y e)⁻¹ * (h e.1)⁻¹)) ≤
      temporel β x h y := by
  rw [temporel_exp, add_comm]
  exact Real.add_one_le_exp _

private lemma partage (f : Lien3 4 4 4 → ℝ) :
    (∑ p : Fin 3 × Bool, ∑ u : Site3 4 4 4, if blanc u = p.2 then f (u,p.1) else 0) =
      ∑ e, f e := by
  conv_rhs => rw [Fintype.sum_prod_type, Finset.sum_comm]
  rw [Fintype.sum_prod_type]
  apply Finset.sum_congr rfl
  intro d _
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro u _
  rw [Fintype.sum_bool]
  cases blanc u <;> simp

/-- AM-GM sur les six exponentielles, par la tangente en leur moyenne logarithmique. -/
private lemma amgm (f : Fin 3 × Bool → ℝ) :
    Real.exp ((∑ p, f p) / 6) ≤ (∑ p, Real.exp (f p)) / 6 := by
  let m := (∑ p, f p) / 6
  have ht (p : Fin 3 × Bool) :
      (f p - m + 1) * Real.exp m ≤ Real.exp (f p) := by
    have e := mul_le_mul_of_nonneg_right (Real.add_one_le_exp (f p - m)) (Real.exp_pos m).le
    rwa [← Real.exp_add, sub_add_cancel] at e
  apply (le_div_iff₀ (by norm_num : (0 : ℝ) < 6)).mpr
  refine le_trans (le_of_eq ?_) (Finset.sum_le_sum (s := Finset.univ) fun p _ => ht p)
  rw [← Finset.sum_mul, Finset.sum_add_distrib, Finset.sum_sub_distrib]
  norm_num [m,Fintype.card_prod]
  ring

theorem temporel_le_paquets :
    temporel β x h y ≤ (∑ p : Fin 3 × Bool, paquet β x h y p) / 6 := by
  let f := fun e => 6 * β * trLien x h y e
  let g := fun p : Fin 3 × Bool =>
    ∑ u : Site3 4 4 4, if blanc u = p.2 then f (u,p.1) else 0
  have hg : (∑ p, g p) / 6 = β * ∑ e, trLien x h y e := by
    dsimp only [g]
    rw [partage f]
    dsimp only [f]
    rw [← Finset.mul_sum]
    ring
  have hp (p : Fin 3 × Bool) : paquet β x h y p = Real.exp (g p) := by
    dsimp only [g]
    rw [Real.exp_sum]
    apply Finset.prod_congr rfl
    intro u _
    by_cases hz : blanc u = p.2 <;> simp [hz,f,trLien]
  rw [temporel_exp, ← hg]
  simp_rw [hp]
  exact amgm g

private lemma tr_moins (g : Gg) : tr (moins * g) = -tr g := by
  change ((-1 : Quaternion ℝ) * (g : Quaternion ℝ)).re = -(g : Quaternion ℝ).re
  simp

theorem trLien_signes (e : Lien3 4 4 4) :
    trLien x (signes * h) y e = -trLien x h y e := by
  unfold trLien
  rw [← tr_moins]
  apply congrArg tr
  have hm : moins⁻¹ = moins := inv_eq_of_mul_eq_one_right carre_moins
  simp only [Pi.mul_apply,signes,blanc_pas3]
  cases he : blanc e.1
  · simp only [Bool.not_false,if_true,Bool.false_eq_true,if_false,one_mul]
    rw [← mul_assoc, ← central (x e)]
    simp only [mul_assoc]
  · simp only [Bool.not_true,if_true,Bool.false_eq_true,if_false,one_mul,
      _root_.mul_inv_rev,hm,← mul_assoc]
    rw [← central _]
    simp only [mul_assoc]

theorem deux_le_temporel :
    2 ≤ temporel β x h y + temporel β x (signes * h) y := by
  rw [temporel_exp,temporel_exp]
  simp_rw [trLien_signes, Finset.sum_neg_distrib, mul_neg]
  generalize β * ∑ e, trLien x h y e = t
  linarith only [Real.add_one_le_exp t,Real.add_one_le_exp (-t)]

end AubeRang
end



/- Part Masque -/
noncomputable section
namespace RotationCourte
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu Limite4D
open AxeEntier NuitRectangles Real
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

open AubeFlux TYAube Limite4D.Cylindre

abbrev S4 := Site3 4 4 4
abbrev H4 := Temps 4 4 4
abbrev X4 := Etat 4 4 4
abbrev ρ := mesTemps 4 4 4

lemma invH : ρ.IsMulLeftInvariant := by
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2;infer_instance
  unfold ρ mesTemps
  infer_instance

lemma moyenne_shift {f : H4 → ℝ} (hf : Continuous f) {m : H4 → H4} (hm : Continuous m) :
    (∫ h, f h ∂ρ) = ∫ h, ∫ g, f (m g * h) ∂ρ ∂ρ := by
  letI := invH
  have hc : Continuous (fun p : H4 × H4 => f (m p.2 * p.1)) :=
    hf.comp ((hm.comp continuous_snd).mul continuous_fst)
  rw [swap ρ ρ (f:=fun h g => f (m g * h)) (compact_mb hc)]
  simp_rw [integral_mul_left_eq_self f _]
  rw [integral_const,probReal_univ,one_smul]

def bloc (B : S4 → Bool) (z : Bool) (g : H4) : H4 :=
  fun i => if B i = z then g i else 1

lemma bloc_cont (B : S4 → Bool) (z : Bool) : Continuous (bloc B z) := by
  apply continuous_pi
  intro i
  by_cases hi : B i = z
  · simpa only [bloc,if_pos hi] using (continuous_apply i : Continuous (fun g : H4 => g i))
  · simp only [bloc,if_neg hi]
    exact continuous_const

def matchWeight (B : S4 → Bool) (z : Bool) (d : Fin 3)
    (β : ℝ) (x y : X4) (h : H4) (u : S4) :=
  if B u = z then exp (6*β * tr (x (u,d) * h (pas3 4 4 4 u d) * (y (u,d))⁻¹ * (h u)⁻¹))
  else 1

def lot (B : S4 → Bool) (z : Bool) (d : Fin 3) (β : ℝ) (x y : X4) (h : H4) :=
  ∏ u, matchWeight B z d β x y h u

lemma lot_cont (B : S4 → Bool) (z : Bool) (d : Fin 3) (β : ℝ) (x y : X4) :
    Continuous (lot B z d β x y) := by
  unfold lot
  apply continuous_finsetProd
  intro i _
  by_cases hi : B i = z
  · simp only [matchWeight,if_pos hi]
    have A (u : S4) : Continuous (fun h : H4 => h u) := continuous_apply u
    have H : Continuous (fun h : H4 => x (i,d) * h (pas3 4 4 4 i d) * (y (i,d))⁻¹ * (h i)⁻¹) :=
      (((continuous_const.mul (A (pas3 4 4 4 i d))).mul continuous_const).mul (A i).inv)
    exact (continuous_const.mul (tr_cont.comp H)).rexp
  · simp only [matchWeight,if_neg hi]
    exact continuous_const

lemma injection (B : S4 → Bool) (z : Bool) (d : Fin 3) (β : ℝ) (x y : X4) (h : H4)
    (hB : ∀ i, B i = z → B (pas3 4 4 4 i d) ≠ z) (g : H4) (i : S4) :
    matchWeight B z d β x y (bloc B z g * h) i =
    if B i = z then exp (6*β * tr ((x (i,d) * h (pas3 4 4 4 i d) * (y (i,d))⁻¹ * (h i)⁻¹) * (g i)⁻¹))
    else 1 := by
  by_cases hi : B i = z
  · simp only [matchWeight,Pi.mul_apply,bloc,if_pos hi,if_neg (hB i hi),one_mul,
      _root_.mul_inv_rev,mul_assoc]
  · simp [matchWeight,hi]

theorem cout_lot (B : S4 → Bool) (z : Bool) (d : Fin 3) (β : ℝ) (x y : X4)
    (hB : ∀ i, B i = z → B (pas3 4 4 4 i d) ≠ z)
    (hc : ((Finset.univ : Finset S4).filter (fun i => B i = z)).card = 32)
    {C : ℝ} (hj : ∀ q : Gg, (∫ g, exp (6*β * tr (q*g⁻¹)) ∂haarSU2) ≤ C) :
    (∫ h, lot B z d β x y h ∂ρ) ≤ C^32 := by
  rw [moyenne_shift (lot_cont B z d β x y) (bloc_cont B z)]
  suffices hh : ∀ h : H4, (∫ g, lot B z d β x y (bloc B z g * h) ∂ρ) ≤ C^32 by
    have hhc : Continuous (fun p : H4 × H4 => lot B z d β x y (bloc B z p.2 * p.1)) :=
      (lot_cont B z d β x y).comp (((bloc_cont B z).comp continuous_snd).mul continuous_fst)
    have hmb := mb_int ρ (f:=fun h g => lot B z d β x y (bloc B z g * h)) (compact_mb hhc)
    exact (integral_mono (hmb.int ρ) (integrable_const _) hh).trans_eq
      (by rw [integral_const,probReal_univ,one_smul])
  intro h
  let q (i : S4) := x (i,d) * h (pas3 4 4 4 i d) * (y (i,d))⁻¹ * (h i)⁻¹
  let w (i : S4) (g : Gg) := if B i = z then exp (6*β * tr (q i * g⁻¹)) else 1
  have ep (g : H4) : lot B z d β x y (bloc B z g * h) = ∏ i, w i (g i) :=
    Finset.prod_congr rfl fun i _ => injection B z d β x y h hB g i
  simp_rw [ep]
  rw [integral_fintype_prod_eq_prod (E:=fun _ : S4 => Gg) (μ:=fun _ => haarSU2) w]
  calc
    _ ≤ ∏ i, (if B i = z then C else (1:ℝ)) := by
      apply Finset.prod_le_prod₀
      · intro i _
        apply integral_nonneg
        intro g
        unfold w;split <;> positivity
      · intro i _
        by_cases hi : B i = z
        · simpa only [w,if_pos hi] using hj (q i)
        · simp only [w,if_neg hi,integral_const,probReal_univ,one_smul];exact le_rfl
    _ = _ := by rw [← Finset.prod_filter,Finset.prod_const,hc]

end RotationCourte
end


/- Part Moyenne -/
noncomputable section
namespace RotationCourte
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu Limite4D Limite4D.Rectangle
open AxeEntier NuitRectangles Real
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

open AubeFlux AubeRang TYAube Limite4D.Cylindre

lemma temp_cont (β : ℝ) (x y : X4) :
    Continuous (fun h : H4 => temporel β x h y) :=
  tw_cyc_continuous_temporal β 4 4 4 (x:=fun _ : H4 => x)
    (h:=id) (y:=fun _ => y) continuous_const continuous_id continuous_const

set_option maxRecDepth 8192 in
theorem moyenne_basse (β : ℝ) (x y : X4) : 1 ≤ J β x y := by
  letI := invH
  let f (h : H4) := temporel β x h y
  have hc : Continuous f := temp_cont β x y
  have hmul : Continuous (fun h : H4 => (signes : H4) * h) := continuous_const.mul continuous_id
  have hv : Continuous (fun h : H4 => f (signes*h)) := hc.comp hmul
  have he : (∫ _ : H4, (2:ℝ) ∂ρ) ≤ ∫ h, f h + f (signes*h) ∂ρ :=
    integral_mono (integrable_const _) (((compact_mb hc).int ρ).add ((compact_mb hv).int ρ))
      (fun h => deux_le_temporel β x h y)
  rw [integral_const,probReal_univ,one_smul,integral_add ((compact_mb hc).int ρ)
    ((compact_mb hv).int ρ),integral_mul_left_eq_self f signes] at he
  change 1 ≤ ∫ h, f h ∂ρ
  linarith

theorem moyenne_haute {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 48/1000) (x y : X4) :
    J β x y ≤ 1405/1000 := by
  have hj : ∀ q : Gg, (∫ g, exp (6*β * tr (q*g⁻¹)) ∂haarSU2) ≤ 10106/10000 :=
    jauge_seule (by positivity) (by linarith)
  let F (p : Fin 3 × Bool) (h : H4) := lot blanc p.2 p.1 β x y h
  have hF (p : Fin 3 × Bool) : Integrable (F p) ρ :=
    (compact_mb (lot_cont blanc p.2 p.1 β x y)).int ρ
  have hm (p : Fin 3 × Bool) : (∫ h, F p h ∂ρ) ≤ 1405/1000 := by
    refine (cout_lot blanc p.2 p.1 β x y ?_ (card_blanc _) hj).trans prix_32
    intro i hi
    rw [blanc_pas3,hi]
    cases p.2 <;> decide
  calc
    _ ≤ ∫ h, (∑ p, F p h)/6 ∂ρ := by
      exact integral_mono ((compact_mb (temp_cont β x y)).int ρ)
        ((integrable_finsetSum _ (fun p _ => hF p)).div_const _)
        (fun h => temporel_le_paquets β x h y)
    _ = (∑ p, ∫ h, F p h ∂ρ)/6 := by
      rw [integral_div,integral_finsetSum _ (fun p _ => hF p)]
    _ ≤ (∑ _p : Fin 3 × Bool, (1405/1000:ℝ))/6 := by
      gcongr with p
      exact hm p
    _ = _ := by norm_num

theorem moyenne_profil {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 48/1000) :
    ∃ r, AxeEntier.Profil (FHaar β 4 4 4) r ∧ r 2 ≤ 292/10000 := by
  obtain ⟨r,hp,hr⟩ := profil_rang1 β hb 4 4 4 (M:=1405/1000) (by norm_num)
    (fun x y => ⟨moyenne_basse β x y,moyenne_haute hb hu x y⟩)
  exact ⟨r,hp,hr.trans (by norm_num)⟩


end RotationCourte
end


/- Part AmorceHaar -/
noncomputable section
namespace RotationCourte
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu Limite4D Limite4D.Rectangle
open AxeEntier NuitRectangles Real
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option linter.unusedSimpArgs false
set_option linter.unusedVariables false

open AubeFlux AubeRang Limite4D.Cylindre

/- NOTE. The range 0 ≤ β ≤ 0.048, by a shorter argument. The statements `DamierSU2.*_436` at the end of the file cover a larger range. -/
theorem cible_048 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 48/1000) :
    CibleMultiple (FHaar β) 1 := by
  obtain ⟨_,hp,hr⟩ := moyenne_profil hb hu
  exact cible_reste hb hp hr

theorem amorce_048 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 48/1000) :
    2 * FHaar β 6 6 6 4 - FHaar β 6 6 6 8 ≤ 19777/1000000 ∧
    2 * FHaar β 8 8 8 4 - FHaar β 8 8 8 8 ≤ 62612/1000000 := by
  obtain ⟨_,hp,hr⟩ := moyenne_profil hb hu
  obtain ⟨_,H⟩ := boite_entiere β hb
  exact deux_sorties H (prix_reste hp hr)

theorem aire_048 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 48/1000)
    (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
      ν ≤ exp (-(3/(1400:ℝ)^2) * R * T) := by
  obtain ⟨_,hp,hr⟩ := moyenne_profil hb hu
  exact aire_courte hb (prix_reste hp hr) R T hR hT

theorem transfert_048 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 48/1000)
    (U V W : ℕ) (hU : 260 ≤ U) (hV : 260 ≤ V) (hW : 260 ≤ W) :
    Rectangles.SortieR β U V W 1
      (exp (-(5526/1000000) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  simpa only [Nat.cast_one,div_one] using
    RaccordHaar.vers_transfert β hb le_rfl (cible_048 hb hu) U V W hU hV hW

theorem locale_048 {I : Type*} {d : ℕ} {β M : ℝ} {F : (I → Gg) → ℝ}
    (hb : 0 ≤ β) (hu : β ≤ 48/1000) (S : Support I d)
    (hF : Measurable F) (hM : ∀ u, |F u| ≤ M) :
    ∃ ν : ℝ, Converge (moyenneLocale β S F) ν ∧ ∀ n₁ n₂ n₃ n₄ m : ℕ,
      max 260 (2*d+1) ≤ m → m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ →
      |moyenneLocale β S F n₁ n₂ n₃ n₄ - ν| ≤ borne 1 d M m :=
  limite_periodique_liens β hb le_rfl (cible_048 hb hu) S hF hM

/- NOTE (cost of a twist). Under the test at scale s: 0 ≤ 1 − ZTordu/ZHaar ≤ (1/25) exp(−3·4^j) on the boxes l × l × a × a with l = 1400 s 2^j and
a = 11200 s 4^j. -/
theorem rapport_flux {β : ℝ} (hb : 0 ≤ β) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple (FHaar β) s) (j : ℕ) :
    let l := 1400*s*2^j
    let a := 11200*s*4^j
    0 ≤ 1 - ZTordu β l l a a / ZHaar β l l a a ∧
      1 - ZTordu β l l a a / ZHaar β l l a a ≤ (1/25) * exp (-(3*4^j)) := by
  let l := 1400*s*2^j
  let a := 11200*s*4^j
  have hp := ZHaar_pos β l l a a
  have hr : 1 - ZTordu β l l a a / ZHaar β l l a a =
      (2 * tHaar β l l a a) / ZHaar β l l a a := by
    unfold tHaar
    field_simp
  dsimp only
  constructor
  · exact sub_nonneg.mpr ((div_le_one hp).mpr (tordu_le β hb l l a a))
  · rw [hr]
    exact (div_le_iff₀ hp).mpr (flux_haar β hb hs hx j)

theorem flux_048 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 48/1000) (j : ℕ) :
    let l := 1400*1*2^j
    let a := 11200*1*4^j
    0 ≤ 1 - ZTordu β l l a a / ZHaar β l l a a ∧
      1 - ZTordu β l l a a / ZHaar β l l a a ≤ (1/25) * exp (-(3*4^j)) :=
  rapport_flux hb le_rfl (cible_048 hb hu) j


end RotationCourte
end


/- Part IndicesDamier -/

/-! Les deux couleurs, dans l'ordre lexicographique des triples de coordonnées.
    Les voisins 0 à 2 sont dans le sens positif, 3 à 5 dans le sens négatif. -/
noncomputable section
namespace DamierSU2
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
open Limite4D Limite4D.Cylindre NuitHaarTordu AubeFlux AubeRang NuitRectangles RotationCourte TYAube
set_option autoImplicit false
set_option maxHeartbeats 1800000
set_option maxRecDepth 8192

abbrev Demi := Fin 32 → Gg
abbrev μ32 : Measure Demi := Measure.pi fun _ : Fin 32 => haarSU2

def siteCouleur (b : ℕ) (i : Fin 32) : S4 :=
  let x := i.val / 8
  let y := i.val / 2 % 4
  (⟨x,by dsimp [x];omega⟩,⟨y,by dsimp [y];omega⟩,
    ⟨2*(i.val % 2)+(x+y+b)%2,by omega⟩)

def pair (i : Fin 32) : S4 := siteCouleur 0 i
def impair (i : Fin 32) : S4 := siteCouleur 1 i

def rang (s : S4) : Fin 32 :=
  ⟨8*s.1.val+2*s.2.1.val+s.2.2.val/2, by omega⟩

def codeSite (s : S4) : (Fin 32 ⊕ Fin 32) :=
  if blanc s then Sum.inr (rang s) else Sum.inl (rang s)

def sites : (Fin 32 ⊕ Fin 32) ≃ S4 where
  toFun := Sum.elim impair pair
  invFun := codeSite
  left_inv := by
    intro i
    cases i with
    | inl i => revert i; decide +kernel
    | inr i => revert i; decide +kernel
  right_inv := by
    intro s
    revert s
    decide +kernel

theorem parites : (∀ i, blanc (pair i) = true) ∧ (∀ i, blanc (impair i) = false) := by
  decide +kernel

def recul (s : S4) (a : Fin 3) : S4 :=
  let (x,y,z) := s
  if a=0 then (x+3,y,z) else if a=1 then (x,y+3,z) else (x,y,z+3)

def axe (d : Fin 6) : Fin 3 := ⟨d.val % 3,by omega⟩

def adj (i : Fin 32) (d : Fin 6) : S4 :=
  if d.val < 3 then pas3 4 4 4 (pair i) (axe d) else recul (pair i) (axe d)

def voisine (i : Fin 32) (d : Fin 6) : Fin 32 := rang (adj i d)

theorem site_voisine (i : Fin 32) (d : Fin 6) : impair (voisine i d) = adj i d := by
  revert i d
  decide +kernel

theorem voisine_injective (i : Fin 32) : Function.Injective (voisine i) := by
  intro d e h
  revert h e d i
  decide +kernel

def adresse (i : Fin 32) (d : Fin 6) : Lien3 4 4 4 :=
  (if d.val < 3 then pair i else adj i d,axe d)

def indiceLien (e : Lien3 4 4 4) : Fin 32 × Fin 6 :=
  if blanc e.1 then (rang e.1, ⟨e.2.val,by omega⟩)
  else (rang (pas3 4 4 4 e.1 e.2),⟨e.2.val+3,by omega⟩)

def liens : (Fin 32 × Fin 6) ≃ Lien3 4 4 4 where
  toFun := fun p => adresse p.1 p.2
  invFun := indiceLien
  left_inv := by
    intro p
    revert p
    decide +kernel
  right_inv := by
    intro e
    revert e
    decide +kernel

theorem extremites (i : Fin 32) (d : Fin 6) :
    (adresse i d).1 = (if d.val < 3 then pair i else impair (voisine i d)) ∧
    pas3 4 4 4 (adresse i d).1 (adresse i d).2 =
      (if d.val < 3 then impair (voisine i d) else pair i) := by
  revert i d
  decide +kernel

def gauche (x : X4) (i : Fin 32) (d : Fin 6) : Gg :=
  if d.val < 3 then x (adresse i d) else (x (adresse i d))⁻¹

def droite (y : X4) (i : Fin 32) (d : Fin 6) : Gg :=
  if d.val < 3 then (y (adresse i d))⁻¹ else y (adresse i d)

def etoile (x y : X4) (h : Demi) (i : Fin 32) (d : Fin 6) : Gg :=
  gauche x i d * h (voisine i d) * droite y i d

def champ (x y : X4) (h : Demi) (i : Fin 32) : Quaternion ℝ :=
  ∑ d, (etoile x y h i d : Quaternion ℝ)

end DamierSU2
end

/- Part PivotHaar -/
noncomputable section
namespace DamierSU2.Pivot
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar Limite4D
open AubeFlux TYAube AubeRang Real
open scoped RealInnerProductSpace
set_option autoImplicit false
set_option maxHeartbeats 1300000
local notation "I" => Fin 32
local notation "H" => Quaternion ℝ

lemma produit_inv : μ32.IsMulLeftInvariant := by
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  unfold μ32
  infer_instance

lemma norme_un (g : Gg) : ‖(g : H)‖ = 1 := by
  have h : (g : H) * star (g : H) = 1 := g.property.2
  have h1 : ‖(g : H)‖ ^ 2 = 1 := by
    rw [← real_inner_self_eq_norm_sq,Quaternion.inner_def,h]
    rfl
  nlinarith only [h1,norm_nonneg (g : H)]

/-- Changer un seul spin de Haar dans une loi de 32 spins. -/
theorem integre (i : I) (f : Demi → ℝ) (hf : Continuous f) :
    (∫ h, f h ∂μ32) =
      ∫ h, ∫ g, f (Function.update h i g) ∂haarSU2 ∂μ32 := by
  letI := produit_inv
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  letI : haarSU2.IsMulRightInvariant := by
    rw [← isInvInvariant_haarSU2.inv_eq_self]
    infer_instance
  let m (g : Gg) : Demi := Function.update (1 : Demi) i g
  have hm : Continuous m := by
    apply continuous_pi
    intro j
    by_cases h : j=i
    · subst j
      simpa only [m,Function.update_self] using (continuous_id' : Continuous (fun x : Gg => x))
    · simp only [m,Function.update_of_ne h]
      exact continuous_const
  have hc : Continuous (Function.uncurry (fun g h => f (m g * h))) :=
    hf.comp ((hm.comp continuous_fst).mul continuous_snd)
  have he := integral_integral_swap (μ:=haarSU2) (ν:=μ32)
    (f:=fun g h => f (m g * h))
    (hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
  simp_rw [integral_mul_left_eq_self f _] at he
  rw [integral_const,probReal_univ,one_smul] at he
  rw [he]
  apply integral_congr_ae
  filter_upwards with h
  refine Eq.trans ?_ (integral_mul_right_eq_self (μ:=haarSU2)
    (fun z => f (Function.update h i z)) (h i))
  apply integral_congr_ae
  filter_upwards with g
  apply congrArg f
  funext j
  by_cases hj : j=i
  · subst j
    simp [m]
  · simp [m,Function.update_of_ne hj]

end DamierSU2.Pivot
end

/- Part PivotAlgebre -/
noncomputable section
namespace DamierSU2.Pivot
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar Limite4D
open AubeFlux TYAube AubeRang Real
open scoped RealInnerProductSpace
set_option autoImplicit false
set_option maxHeartbeats 1300000
local notation "I" => Fin 32
local notation "H" => Quaternion ℝ

abbrev Couplage := I → I → H → H
abbrev Poids := I → I → ℝ

def terme (A : Couplage) (h : Demi) (i j : I) : ℝ :=
  if i=j then 0 else ⟪(h i : H), A i j (h j : H)⟫

def energie (A : Couplage) (s : Finset I) (h : Demi) : ℝ :=
  2 * ∑ i ∈ s, ∑ j ∈ s, terme A h i j

def force (A : Couplage) (i : I) (s : Finset I) (h : Demi) : H :=
  ∑ j ∈ s, A i j (h j : H)

def lie (A : Couplage) (i : I) : Couplage := fun j k y =>
  A j k y + A j i (A i k y)

structure Regulier (A : Couplage) (s : Finset I) : Prop where
  cont : ∀ i ∈ s, ∀ j ∈ s, i ≠ j → Continuous (A i j)
  adj : ∀ i ∈ s, ∀ j ∈ s, i ≠ j → ∀ u v : H, ⟪u,A i j v⟫ = ⟪v,A j i u⟫

variable {A : Couplage} {s : Finset I} {i : I}

theorem Regulier.reste (h : Regulier A (insert i s)) : Regulier A s :=
  ⟨fun j hj k hk => h.cont j (Finset.mem_insert_of_mem hj) k (Finset.mem_insert_of_mem hk),
   fun j hj k hk => h.adj j (Finset.mem_insert_of_mem hj) k (Finset.mem_insert_of_mem hk)⟩

theorem Regulier.suivant (h : Regulier A (insert i s)) (hi : i ∉ s) :
    Regulier (lie A i) s := by
  have ha := Finset.mem_insert_self i s
  constructor
  · intro j hj k hk hjk
    have hj' : j ∈ insert i s := Finset.mem_insert_of_mem hj
    have hk' : k ∈ insert i s := Finset.mem_insert_of_mem hk
    have hji : j ≠ i := by rintro rfl; contradiction
    have hik : i ≠ k := by rintro rfl; contradiction
    exact (h.reste.cont j hj k hk hjk).add
      ((h.cont j hj' i ha hji).comp (h.cont i ha k hk' hik))
  · intro j hj k hk hjk u v
    have hji : j ≠ i := by rintro rfl; contradiction
    have hki : k ≠ i := by rintro rfl; contradiction
    unfold lie
    rw [inner_add_right, inner_add_right, h.reste.adj j hj k hk hjk,
      h.adj j (Finset.mem_insert_of_mem hj) i ha hji,
      h.adj k (Finset.mem_insert_of_mem hk) i ha hki,real_inner_comm (A i j u)]

theorem Regulier.cont_energie (h : Regulier A s) : Continuous (energie A s) := by
  apply continuous_const.mul
  refine continuous_finsetSum _ (fun j hj => ?_)
  refine continuous_finsetSum _ (fun k hk => ?_)
  by_cases hjk : j = k
  · simp only [terme, if_pos hjk]
    exact continuous_const
  · simp only [terme, if_neg hjk]
    exact (continuous_subtype_val.comp (continuous_apply j)).inner
      ((h.cont j hj k hk hjk).comp (continuous_subtype_val.comp (continuous_apply k)))

theorem decomposition (h : Regulier A (insert i s)) (hi : i ∉ s) (x : Demi) (g : Gg) :
    energie A (insert i s) (Function.update x i g) =
      energie A s x + 4 * ⟪(g : H), force A i s x⟫ := by
  let z := Function.update x i g
  let f := fun j => ⟪(g : H), A i j (x j : H)⟫
  have ha := Finset.mem_insert_self i s
  have hj (j : I) (hjs : j ∈ s) : j ≠ i := by rintro rfl; contradiction
  have u : (∑ j ∈ insert i s, terme A z i j) = ∑ j ∈ s, f j := by
    rw [Finset.sum_insert hi,show terme A z i i = 0 by simp [terme],zero_add]
    apply Finset.sum_congr rfl
    intro j hjs
    simp [terme,z,f,hj j hjs,(hj j hjs).symm]
  have v : (∑ j ∈ s, ∑ k ∈ insert i s, terme A z j k) =
      (∑ j ∈ s, f j) + ∑ j ∈ s, ∑ k ∈ s, terme A x j k := by
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro j hjs
    rw [Finset.sum_insert hi]
    apply congrArg₂ (·+·)
    · simp only [terme, if_neg (hj j hjs), z, f, Function.update_self,
        Function.update_of_ne (hj j hjs)]
      exact h.adj j (Finset.mem_insert_of_mem hjs) i ha (hj j hjs) _ _
    · apply Finset.sum_congr rfl
      intro k hks
      simp only [terme,z,Function.update_of_ne (hj j hjs),Function.update_of_ne (hj k hks)]
  unfold energie force
  rw [Finset.sum_insert hi,u,v,inner_sum]
  unfold f
  ring

end DamierSU2.Pivot
end

/- Part GeometrieDamier -/

/-! La première coordonnée du produit de deux demi-tranches est la tranche impaire.
    Les spins pairs sont donc intégrés en premier. -/
noncomputable section
namespace DamierSU2
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
open Limite4D Limite4D.Cylindre NuitHaarTordu AubeFlux AubeRang NuitRectangles RotationCourte TYAube
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

def melange : Demi × Demi ≃ᵐ H4 :=
  (MeasurableEquiv.sumPiEquivProdPi (fun _ : Fin 32 ⊕ Fin 32 => Gg)).symm.trans
    (MeasurableEquiv.piCongrLeft (fun _ : S4 => Gg) sites)

theorem melange_pair (h : Demi × Demi) (i : Fin 32) : melange h (pair i) = h.2 i := by
  change Equiv.piCongrLeft (fun _ : S4 => Gg) sites
    ((Equiv.sumPiEquivProdPi (fun _ : Fin 32 ⊕ Fin 32 => Gg)).symm h) (sites (.inr i)) = _
  rw [Equiv.piCongrLeft_apply_apply]
  rfl

theorem melange_impair (h : Demi × Demi) (i : Fin 32) : melange h (impair i) = h.1 i := by
  change Equiv.piCongrLeft (fun _ : S4 => Gg) sites
    ((Equiv.sumPiEquivProdPi (fun _ : Fin 32 ⊕ Fin 32 => Gg)).symm h) (sites (.inl i)) = _
  rw [Equiv.piCongrLeft_apply_apply]
  rfl

theorem melange_haar : MeasurePreserving melange (μ32.prod μ32) ρ := by
  exact (measurePreserving_piCongrLeft (fun _ : S4 => haarSU2) sites).comp
    (measurePreserving_sumPiEquivProdPi_symm (fun _ : Fin 32 ⊕ Fin 32 => haarSU2))

theorem deux_couleurs (β : ℝ) (x y : X4) :
    J β x y = ∫ h, ∫ p, temporel β x (melange (h,p)) y ∂μ32 ∂μ32 := by
  let F : H4 → ℝ := fun h => temporel β x h y
  have hf : Integrable F ρ := (compact_mb (temp_cont β x y)).int ρ
  have hp := melange_haar.integrable_comp_of_integrable hf
  change (∫ h, F h ∂ρ) = _
  rw [← melange_haar.integral_comp' F]
  exact integral_prod (F ∘ melange) hp

lemma trace_retour (x y p h : Gg) :
    tr (x * p * y⁻¹ * h⁻¹) = tr (x⁻¹ * h * y * p⁻¹) := by
  rw [tr_pair]
  rw [show h * (x * p * y⁻¹)⁻¹ = (h * y * p⁻¹) * x⁻¹ by group,
    tr_sym (h * y * p⁻¹)]
  simp only [mul_assoc]

theorem trace_incidente (x y : X4) (h p : Demi) (i : Fin 32) (d : Fin 6) :
    trLien x (melange (h,p)) y (liens (i,d)) = tr (etoile x y h i d * (p i)⁻¹) := by
  change trLien x (melange (h,p)) y (adresse i d) = _
  unfold trLien etoile gauche droite
  rw [(extremites i d).2, (extremites i d).1]
  by_cases hd : d.val < 3
  · simp only [if_pos hd, melange_pair, melange_impair]
  · simp only [if_neg hd, melange_pair, melange_impair]
    exact trace_retour .. 

def localSpin (β : ℝ) (x y : X4) (h : Demi) (i : Fin 32) (g : Gg) : ℝ :=
  Real.exp (β * ∑ d, tr (etoile x y h i d * g⁻¹))

theorem temporel_produit (β : ℝ) (x y : X4) (h p : Demi) :
    temporel β x (melange (h,p)) y = ∏ i, localSpin β x y h i (p i) := by
  rw [temporel_exp, ← liens.sum_comp (trLien x (melange (h,p)) y),
    Fintype.sum_prod_type, Finset.mul_sum, Real.exp_sum]
  simp only [trace_incidente, localSpin]

/-- Les 32 projections locales ont encore des voisins impairs partagés. -/
theorem factorisation (β : ℝ) (x y : X4) :
    J β x y = ∫ h, ∏ i : Fin 32,
      ∫ g, Real.exp (β * ∑ d : Fin 6, tr (etoile x y h i d * g⁻¹)) ∂haarSU2 ∂μ32 := by
  rw [deux_couleurs]
  apply integral_congr_ae
  filter_upwards with h
  simp_rw [temporel_produit]
  exact integral_fintype_prod_eq_prod (E:=fun _ : Fin 32 => Gg)
    (μ:=fun _ => haarSU2) (localSpin β x y h)

open scoped RealInnerProductSpace

theorem champ_trace (x y : X4) (h : Demi) (i : Fin 32) (g : Gg) :
    (∑ d, tr (etoile x y h i d * g⁻¹)) =
      (champ x y h i * star (g : Quaternion ℝ)).re := by
  change (∑ d, ⟪(etoile x y h i d : Quaternion ℝ), (g : Quaternion ℝ)⟫) =
    ⟪champ x y h i, (g : Quaternion ℝ)⟫
  rw [champ, sum_inner]

end DamierSU2
end

/- Part RaccordDamier -/
noncomputable section
namespace DamierSU2
open ChaineHaar ChaineHaar.Haar Limite4D Limite4D.Rectangle Real
open AubeFlux AubeRang NuitRectangles RotationCourte
set_option autoImplicit false
set_option maxHeartbeats 1300000

def base (β : ℝ) : ℝ := 24*β^2 - 17*β^4/4

/- NOTE. J β x y is the integral, over the temporal links of a slice 4³, of the weight of the temporal plaquettes between x and y. `Enveloppe β` says that J lies
between exp(base β) and exp(base β + 0.340) for all x and y. It is proved for 0 ≤ β ≤ 0.436 in `DamierSU2.enveloppe_436`. -/
def Enveloppe (β : ℝ) : Prop :=
  ∀ x y : Etat 4 4 4, exp (base β) ≤ J β x y ∧
     J β x y ≤ exp (base β + 340/1000)

lemma exp_340 : exp (340/1000) ≤ 1405/1000 := by
  refine (Real.exp_bound' (by norm_num : (0:ℝ) ≤ 340/1000)
    (by norm_num) (n:=9) (by decide)).trans ?_
  norm_num [Finset.sum_range_succ, Nat.factorial]

lemma cout_corde (m : ℝ) (hm : 0 < m) :
    (m * (1405/1000) - m)^2/(4*m*(m*(1405/1000))) ≤ 292/10000 := by
  apply (div_le_iff₀ (by positivity)).mpr
  nlinarith only [sq_nonneg m]

theorem profil {β : ℝ} (hb : 0 ≤ β) {m : ℝ} (hm : 0 < m)
    (h : ∀ x y : Etat 4 4 4, m ≤ J β x y ∧ J β x y ≤ m*(1405/1000)) :
    ∃ r, AxeEntier.Profil (FHaar β 4 4 4) r ∧ r 2 ≤ 292/10000 := by
  obtain ⟨r,ht,hp⟩ := profil_propre β hb 4 4 4
  have hh : m ≤ m * (1405/1000) := by linarith
  exact ⟨r,hp,(reste_haar β hb ht hm hh h).trans (cout_corde m hm)⟩

theorem raccord {β : ℝ} (hb : 0 ≤ β) (h : Enveloppe β) :
    CibleMultiple (FHaar β) 1 := by
  have hJ (x y : Etat 4 4 4) : exp (base β) ≤ J β x y ∧
      J β x y ≤ exp (base β) * (1405/1000) := by
    refine ⟨(h x y).1,(h x y).2.trans ?_⟩
    rw [exp_add]
    exact mul_le_mul_of_nonneg_left exp_340 (exp_pos _).le
  obtain ⟨_,hp,hr⟩ := profil hb (exp_pos _) hJ
  exact cible_reste hb hp hr

/-- Area law from the bounds `Enveloppe`. The hypothesis h is proved in `enveloppe_436` at the end of the file. -/
theorem aire_si_enveloppe
    (h : ∀ β ∈ Set.Icc (0:ℝ) (436/1000), Enveloppe β)
    (β : ℝ) (hb : β ∈ Set.Icc (0:ℝ) (436/1000)) (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
       ν ≤ exp (-(3/(1400:ℝ)^2) * R * T) := by
  obtain ⟨ν,hν,h0,hA,_⟩ := TYAube.loi_aire β hb.1 le_rfl (raccord hb.1 (h β hb)) R T hR hT
  exact ⟨ν,hν,h0,by simpa only [Nat.cast_one,mul_one] using hA⟩

end DamierSU2
end

/- Part EtapeLocale -/
noncomputable section
namespace DamierSU2
open ChaineHaar ChaineHaar.Haar Limite4D Limite4D.Rectangle Real
open AubeFlux AubeRang NuitRectangles RotationCourte
set_option autoImplicit false
set_option maxHeartbeats 1300000
/-- Les deux différences de coefficients divisées par cₙ. -/
theorem coefficients (n : ℕ) :
    0 ≤ (4*(n:ℝ)*(n+1))/192 - n/(8*((n:ℝ)+2)) ∧
    0 ≤ (n:ℝ)/(8*(n+2)) + (n:ℝ)*(n-1)/32 - 4*n*(n+1)/192 := by
  have hn : (0:ℝ) ≤ n := by positivity
  have h1 : (4*(n:ℝ)*(n+1))/192 - n/(8*((n:ℝ)+2)) =
      (n:ℝ) * (((n:ℝ)+1)*(n+2)-6)/(48*((n:ℝ)+2)) := by field_simp; ring
  have h2 : (n:ℝ)/(8*(n+2)) + (n:ℝ)*(n-1)/32 - 4*n*(n+1)/192 =
      (n:ℝ)*(n-1)*(n-2)/(96*(n+2)) := by field_simp; ring
  rw [h1,h2]
  rcases n with _|n
  · norm_num
  rcases n with _|n
  · norm_num
  have h : (2:ℝ) ≤ ↑(n+1+1) := by exact_mod_cast (show 2 ≤ n+1+1 by omega)
  have he : (0:ℝ) ≤ (↑(n+1+1)+1:ℝ)*(↑(n+1+1)+2)-6 := by nlinarith
  have h' : (0:ℝ) ≤ (↑(n+1+1):ℝ)-1 := by linarith
  have h'' : (0:ℝ) ≤ (↑(n+1+1):ℝ)-2 := by linarith
  constructor
  · exact div_nonneg (mul_nonneg hn he) (by positivity)
  · exact div_nonneg (mul_nonneg (mul_nonneg hn h') h'') (by positivity)

def g (x : ℝ) := x^2/(1+x/16)
def pente (x : ℝ) := 16*(1-(16/(16+x))^2)

theorem tangente (x q : ℝ) (hx : 0 ≤ x) (hq : 0 ≤ q) :
    g q + pente q*(x-q) ≤ g x := by
  have h : g x - (g q + pente q*(x-q)) =
      4096*(x-q)^2/((16+q)^2*(16+x)) := by
    unfold g pente
    field_simp
    ring
  exact sub_nonneg.mp (h.symm ▸ (show (0:ℝ) ≤ 4096*(x-q)^2/((16+q)^2*(16+x)) by positivity))

theorem cout_local {u Y L : ℝ} (hu : 0 ≤ u) (hY : 0 ≤ Y)
    (h : L ≤ u*Y/8 - g (u*Y)/384) :
    L ≤ 6*u/8 - g (6*u)/384 +
        2*(u*(1/8-pente (6*u)/384)/2)*(Y-6) := by
  linarith only [h, tangente (u*Y) (6*u) (by positivity) (by positivity)]

/-- Another sufficient bound on J, not used for the final statements. -/
def Cycle (β : ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ x y : Etat 4 4 4,
    (847/1000)*c ≤ J β x y ∧ J β x y ≤ (119/100)*c

theorem raccord_cycle {β : ℝ} (hb : 0 ≤ β) (h : Cycle β) :
    CibleMultiple (FHaar β) 1 := by
  obtain ⟨c,hc,h⟩ := h
  have hJ (x y : Etat 4 4 4) : (847/1000)*c ≤ J β x y ∧
      J β x y ≤ ((847/1000)*c)*(1405/1000) := by
    exact ⟨(h x y).1,(h x y).2.trans (by linarith)⟩
  obtain ⟨_,hp,hr⟩ := profil hb (by positivity : 0 < (847/1000)*c) hJ
  exact cible_reste hb hp hr

end DamierSU2
end

/- Part UnSpin -/

/-! Moyenne d'une exponentielle de la partie réelle sous Haar de SU(2). -/
noncomputable section
namespace DamierSU2.UnSpin
open MeasureTheory ChaineHaar ChaineHaar.Haar Real Filter Topology
set_option autoImplicit false
set_option maxHeartbeats 550000
abbrev H := unitary (Quaternion ℝ)
def R (q : H) := (q : Quaternion ℝ).re
def I (q : H) := (q : Quaternion ℝ).imI
def J (q : H) := (q : Quaternion ℝ).imJ
def K (q : H) := (q : Quaternion ℝ).imK

lemma cR : Continuous R := Quaternion.continuous_re.comp continuous_subtype_val
lemma cI : Continuous I := Quaternion.continuous_imI.comp continuous_subtype_val
lemma cJ : Continuous J := Quaternion.continuous_imJ.comp continuous_subtype_val
lemma cK : Continuous K := Quaternion.continuous_imK.comp continuous_subtype_val

private lemma int {f : H → ℝ} (hf : Continuous f) : Integrable f haarSU2 :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

private lemma shift (f : H → ℝ) (u : H) :
    (∫ q, f (u*q) ∂haarSU2) = ∫ q, f q ∂haarSU2 := by
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  exact integral_mul_left_eq_self f u

private def unit (a b c d : ℝ) (h : a^2+b^2+c^2+d^2=1) : H :=
  ⟨⟨a,b,c,d⟩, by
    have hu : Quaternion.normSq (⟨a,b,c,d⟩ : Quaternion ℝ) = 1 := by
      rw [Quaternion.normSq_def']; exact h
    rw [Unitary.mem_iff, Quaternion.self_mul_star, Quaternion.star_mul_self, hu]
    simp⟩

lemma sphere (q : H) : R q ^ 2 + I q ^ 2 + J q ^ 2 + K q ^ 2 = 1 := by
  have h := congrArg (fun z : Quaternion ℝ => z.re) (Unitary.coe_mul_star_self q)
  change ((q : Quaternion ℝ) * star (q : Quaternion ℝ)).re = 1 at h
  rw [← Quaternion.normSq_def, Quaternion.normSq_def'] at h
  exact h

def moment (n : ℕ) := ∫ q, R q^(2*n) ∂haarSU2

private lemma derive (F G : ℝ → H → ℝ)
    (hc : ∀ t, Continuous (F t))
    (hg : Continuous (fun p : ℝ × H => G p.1 p.2))
    (hd : ∀ q t, HasDerivAt (fun z => F z q) (G t q) t)
    {r : ℝ} (hconst : (fun t => ∫ q, F t q ∂haarSU2) = fun _ : ℝ => r) :
    (∫ q, G 0 q ∂haarSU2) = 0 := by
  obtain ⟨C,hC⟩ := (isCompact_Icc (a:=(-1:ℝ)) (b:=1) |>.prod
    (isCompact_univ (X:=H))).exists_bound_of_continuousOn hg.continuousOn
  have h0 : Set.Icc (-1:ℝ) 1 ∈ 𝓝 (0:ℝ) := Icc_mem_nhds (by norm_num) (by norm_num)
  have hG0 : Continuous (G 0) := hg.comp (continuous_const.prodMk continuous_id)
  have deriv := (hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (μ:=haarSU2) (F:=F) (F':=G) (bound:=fun _ => C) h0
    (Eventually.of_forall fun t => (hc t).aestronglyMeasurable) (int (hc 0))
    hG0.aestronglyMeasurable (ae_of_all _ fun q t ht => hC (t,q) ⟨ht,Set.mem_univ _⟩)
    (integrable_const C) (ae_of_all _ fun q t _ => hd q t)).2
  rw [hconst] at deriv
  exact deriv.unique (hasDerivAt_const (0:ℝ) r)

private lemma mixte (n : ℕ) {Y : H → ℝ} (hy : Continuous Y)
    (rot : ∀ t : ℝ, ∃ u : H, ∀ q : H,
      R (u*q) = cos t * R q - sin t * Y q ∧
      Y (u*q) = cos t * Y q + sin t * R q) :
    ((2:ℝ)*n+1)*(∫ q, R q^(2*n)*Y q^2 ∂haarSU2) = moment (n+1) := by
  let A (t : ℝ) (q : H) := cos t * R q - sin t * Y q
  let B (t : ℝ) (q : H) := cos t * Y q + sin t * R q
  let F (t : ℝ) (q : H) := A t q^(2*n+1)*B t q
  let G (t : ℝ) (q : H) := A t q^(2*(n+1)) - (2*(n:ℝ)+1)*(A t q^(2*n)*B t q^2)
  have cr := cR
  have hc : ∀ t, Continuous (F t) := by
    intro t
    unfold F A B
    fun_prop (disch := assumption)
  have hg : Continuous (fun p : ℝ × H => G p.1 p.2) := by
    unfold G A B
    have cr := cR
    fun_prop (disch := assumption)
  have hd (q : H) (t : ℝ) : HasDerivAt (fun z => F z q) (G t q) t := by
    have ha := ((Real.hasDerivAt_cos t).mul_const (R q)).sub
      ((Real.hasDerivAt_sin t).mul_const (Y q))
    have hb := ((Real.hasDerivAt_cos t).mul_const (Y q)).add
      ((Real.hasDerivAt_sin t).mul_const (R q))
    have da : HasDerivAt (fun z => A z q) (-B t q) t := by
      unfold A B
      rw [show -(cos t * Y q + sin t * R q) = -sin t * R q - cos t * Y q by ring]
      exact ha
    have db : HasDerivAt (fun z => B z q) (A t q) t := by
      unfold A B
      rw [show cos t * R q - sin t * Y q = -sin t * Y q + cos t * R q by ring]
      exact hb
    have hx : G t q = ↑(2*n+1 : ℕ) * A t q ^ (2*n+1-1) * -B t q * B t q +
        A t q^(2*n+1)* A t q := by
      simp only [G, Nat.add_sub_cancel]
      push_cast
      ring
    rw [hx]
    exact (da.pow (2*n+1)).mul db
  have hconst : (fun t => ∫ q, F t q ∂haarSU2) =
      fun _ : ℝ => ∫ q, R q^(2*n+1)*Y q ∂haarSU2 := by
    funext t
    obtain ⟨u,hu⟩ := rot t
    rw [← shift (fun q => R q^(2*n+1)*Y q) u]
    apply integral_congr_ae
    exact ae_of_all _ fun q => by simp only [(hu q).1,(hu q).2]; rfl
  have hz := derive F G hc hg hd hconst
  have hG : G 0 = fun q => R q^(2*(n+1)) - (2*(n:ℝ)+1)*(R q^(2*n)*Y q^2) := by
    funext q; simp [G,A,B]
  have hu : Integrable (fun q => R q^(2*(n+1))) haarSU2 := int (cR.pow _)
  have hv : Integrable (fun q => (2*(n:ℝ)+1)*(R q^(2*n)*Y q^2)) haarSU2 :=
    int (continuous_const.mul ((cR.pow _).mul (hy.pow _)))
  rw [hG,integral_sub hu hv,integral_const_mul] at hz
  exact (sub_eq_zero.mp hz).symm


theorem recurrence (n : ℕ) :
    (2*(n:ℝ)+4)*moment (n+1) = (2*n+1)*moment n := by
  have hI := mixte n cI (by
    intro t
    let u := unit (cos t) (sin t) 0 0 (by
      simp only [zero_pow (by decide : (2:ℕ) ≠ 0), add_zero]
      linarith [Real.sin_sq_add_cos_sq t])
    refine ⟨u,fun q => ?_⟩
    change ((u : Quaternion ℝ)*(q : Quaternion ℝ)).re = _ ∧
      ((u : Quaternion ℝ)*(q : Quaternion ℝ)).imI = _
    simp [Quaternion.re_mul, Quaternion.imI_mul, u, unit, R, I] <;> ring)
  have hJ := mixte n cJ (by
    intro t
    let u := unit (cos t) 0 (sin t) 0 (by
      simp only [zero_pow (by decide : (2:ℕ) ≠ 0), add_zero]
      linarith [Real.sin_sq_add_cos_sq t])
    refine ⟨u,fun q => ?_⟩
    change ((u : Quaternion ℝ)*(q : Quaternion ℝ)).re = _ ∧
      ((u : Quaternion ℝ)*(q : Quaternion ℝ)).imJ = _
    simp [Quaternion.re_mul, Quaternion.imJ_mul, u, unit, R, J] <;> ring)
  have hK := mixte n cK (by
    intro t
    let u := unit (cos t) 0 0 (sin t) (by
      simp only [zero_pow (by decide : (2:ℕ) ≠ 0), add_zero]
      linarith [Real.sin_sq_add_cos_sq t])
    refine ⟨u,fun q => ?_⟩
    change ((u : Quaternion ℝ)*(q : Quaternion ℝ)).re = _ ∧
      ((u : Quaternion ℝ)*(q : Quaternion ℝ)).imK = _
    simp [Quaternion.re_mul, Quaternion.imK_mul, u, unit, R, K] <;> ring)
  have eq : moment n = moment (n+1) +
      (∫ q, R q^(2*n)*I q^2 ∂haarSU2) +
      (∫ q, R q^(2*n)*J q^2 ∂haarSU2) +
      (∫ q, R q^(2*n)*K q^2 ∂haarSU2) := by
    have hr : Integrable (fun q => R q^(2*(n+1))) haarSU2 := int (cR.pow (2*(n+1)))
    have hi : Integrable (fun q => R q^(2*n)*I q^2) haarSU2 := int ((cR.pow (2*n)).mul (cI.pow 2))
    have hj : Integrable (fun q => R q^(2*n)*J q^2) haarSU2 := int ((cR.pow (2*n)).mul (cJ.pow 2))
    have hk : Integrable (fun q => R q^(2*n)*K q^2) haarSU2 := int ((cR.pow (2*n)).mul (cK.pow 2))
    have h1 : Integrable (fun q => R q^(2*(n+1)) + R q^(2*n)*I q^2) haarSU2 := hr.add hi
    have h2 : Integrable (fun q => R q^(2*(n+1)) + R q^(2*n)*I q^2 + R q^(2*n)*J q^2)
        haarSU2 := h1.add hj
    unfold moment
    rw [← integral_add hr hi, ← integral_add h1 hj, ← integral_add h2 hk]
    apply integral_congr_ae
    refine ae_of_all _ fun q => ?_
    dsimp
    linear_combination -(R q^(2*n)) * sphere q
  rw [eq]
  linarith only [hI,hJ,hK]

theorem moments_pairs (n : ℕ) :
    moment n = ((2*n).factorial : ℝ) / (4^n * n.factorial * (n+1).factorial) := by
  induction n with
  | zero =>
    simp [moment,integral_const,probReal_univ]
  | succ n ih =>
    apply mul_left_cancel₀ (show (2*(n:ℝ)+4) ≠ 0 by positivity)
    rw [recurrence,ih, show 2*(n+1) = 2*n+1+1 by omega,
      Nat.factorial_succ (2*n+1), Nat.factorial_succ (2*n),
      Nat.factorial_succ (n+1), Nat.factorial_succ n]
    push_cast
    field_simp
    ring

private lemma sym (f : ℝ → ℝ) :
    (∫ q, f (-R q) ∂haarSU2) = ∫ q, f (R q) ∂haarSU2 := by
  rw [← shift (fun q => f (R q)) (-1)]
  apply integral_congr_ae
  exact ae_of_all _ fun q => by simp [R, Unitary.coe_neg]

theorem moments_impairs (n : ℕ) :
    (∫ q, R q^(2*n+1) ∂haarSU2) = 0 := by
  have he := sym (fun x => x^(2*n+1))
  simp only [Odd.neg_pow (show Odd (2*n+1) from ⟨n,rfl⟩), integral_neg] at he
  linarith


def f (x : ℝ) := ∫ q, exp (√x * R q) ∂haarSU2
def c (n : ℕ) : ℝ := 1 / (4^n * n.factorial * (n+1).factorial : ℝ)

lemma f_cosh (x : ℝ) : f x = ∫ q, cosh (√x * R q) ∂haarSU2 := by
  have he := sym (fun y => exp (√x * y))
  simp only [mul_neg] at he
  have hp : Integrable (fun q => exp (√x * R q)) haarSU2 := int (Real.continuous_exp.comp (continuous_const.mul cR : Continuous (fun q => √x * R q)))
  have hn : Integrable (fun q => exp (-(√x * R q))) haarSU2 := int (Real.continuous_exp.comp
    (continuous_const.mul cR : Continuous (fun q => √x * R q)).neg)
  unfold f
  simp_rw [Real.cosh_eq]
  rw [integral_div,integral_add hp hn,he]
  ring

theorem serie {x : ℝ} (hx : 0 ≤ x) : HasSum (fun n => c n * x^n) (f x) := by
  rw [f_cosh]
  let F (n : ℕ) (q : H) := (√x * R q)^(2*n)/((2*n).factorial : ℝ)
  let B (n : ℕ) := (√x)^(2*n)/((2*n).factorial : ℝ)
  have hc : ∀ n, Continuous (F n) := fun n =>
    ((continuous_const.mul cR).pow _).div_const _
  have hb (n : ℕ) (q : H) : ‖F n q‖ ≤ B n := by
    have hr : |R q| ≤ 1 := abs_le.mpr (BoiteWilson.re_unitaire q)
    unfold F B
    rw [Real.norm_eq_abs,abs_div,abs_of_nonneg (by positivity :
      0 ≤ ((2*n).factorial : ℝ)),abs_pow,abs_mul,abs_of_nonneg (Real.sqrt_nonneg _)]
    exact div_le_div_of_nonneg_right (pow_le_pow_left₀ (by positivity)
      (mul_le_of_le_one_right (Real.sqrt_nonneg _) hr) _) (by positivity)
  have hs := hasSum_integral_of_dominated_convergence (μ:=haarSU2)
    (F:=F) (f:=fun q => cosh (√x * R q)) (fun n _ => B n)
    (fun n => (hc n).aestronglyMeasurable) (fun n => ae_of_all _ (hb n))
    (ae_of_all _ fun _ => (Real.hasSum_cosh (√x)).summable)
    (integrable_const _) (ae_of_all _ fun q => Real.hasSum_cosh _)
  apply hs.congr_fun
  intro n
  unfold F
  simp_rw [mul_pow,integral_div,integral_const_mul]
  change c n*x^n = (√x)^(2*n)*moment n/_
  rw [moments_pairs,pow_mul,Real.sq_sqrt hx]
  unfold c
  field_simp


/-- Prolongement par la série entière. -/
def F (x : ℝ) := (∑' n : ℕ, c (n+1)*x^(n+1)) + 1
def dF (x : ℝ) := ∑' n : ℕ, c n*x^n/(4*((n : ℝ)+2))

lemma c_pos (n : ℕ) : 0 < c n := by unfold c; positivity

lemma c_succ (n : ℕ) : c (n+1)*(4*((n:ℝ)+1)*(n+2)) = c n := by
  unfold c
  rw [Nat.factorial_succ (n+1),Nat.factorial_succ n]
  push_cast
  field_simp
  ring

lemma queue {x : ℝ} (hx : 0 ≤ x) :
    HasSum (fun n : ℕ => c (n+1)*x^(n+1)) (f x-1) := by
  apply (hasSum_nat_add_iff (f:=fun n => c n*x^n) 1).mpr
  simpa [show c 0=1 by norm_num [c]] using serie hx

lemma F_eq {x : ℝ} (hx : 0 ≤ x) : F x = f x := by
  unfold F
  rw [(queue hx).tsum_eq]
  ring

lemma F_pos {x : ℝ} (hx : 0 ≤ x) : 0 < F x := by
  have hn : 0 ≤ ∑' n : ℕ, c (n+1)*x^(n+1) :=
    tsum_nonneg fun n => mul_nonneg (c_pos _).le (pow_nonneg hx _)
  unfold F
  linarith

private lemma borne (n : ℕ) {y z : ℝ} (hy : |y| ≤ z) :
    ‖c n*y^n/(4*((n : ℝ)+2))‖ ≤ c n*z^n := by
  rw [Real.norm_eq_abs,abs_div,abs_mul,abs_pow,abs_of_pos (c_pos n),
    abs_of_pos (show 0<4*((n:ℝ)+2) by positivity)]
  exact (div_le_self (mul_nonneg (c_pos n).le (by positivity))
    (by have := Nat.cast_nonneg (α:=ℝ) n; linarith : 1 ≤ 4*((n:ℝ)+2))).trans
      (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (abs_nonneg _) hy n) (c_pos _).le)

lemma serie_dF {x : ℝ} (hx : 0 ≤ x) :
    HasSum (fun n => c n*x^n/(4*((n:ℝ)+2))) (dF x) :=
  (Summable.of_norm_bounded (serie hx).summable (fun n =>
    borne n (show |x| ≤ x by rw [abs_of_nonneg hx]))).hasSum

lemma derive_F {x : ℝ} (hx : 0 ≤ x) : HasDerivAt F (dF x) x := by
  let p (n : ℕ) (y : ℝ) := c (n+1)*y^(n+1)
  let d (n : ℕ) (y : ℝ) := c n*y^n/(4*((n : ℝ)+2))
  have hd (n : ℕ) (y : ℝ) : HasDerivAt (p n) (d n y) y := by
    have eq : d n y = c (n+1)*(↑(n+1 : ℕ)*y^(n+1-1)) := by
      unfold d
      rw [← c_succ n,Nat.add_sub_cancel]
      push_cast
      field_simp
    rw [eq]
    exact (hasDerivAt_pow (n+1) y).const_mul _
  have hx' : x ∈ Set.Ioo (-(x+1)) (x+1) := ⟨by linarith, by linarith⟩
  have hs := hasDerivAt_tsum_of_isPreconnected (g:=p) (g':=d)
    (serie (show 0 ≤ x+1 by linarith)).summable isOpen_Ioo isPreconnected_Ioo
    (fun n y _ => hd n y) (fun n y hy => borne n (abs_le.mpr ⟨hy.1.le, hy.2.le⟩))
    hx' (queue hx).summable hx'
  exact hs.add_const 1


def diff (x : ℝ) := F x/8 - dF x

def terme (n : ℕ) (x : ℝ) := c n*x^n * ((n:ℝ)/(8*(n+2)))

lemma serie_diff {x : ℝ} (hx : 0 ≤ x) :
    HasSum (fun n => terme n x) (diff x) := by
  unfold diff
  rw [F_eq hx]
  apply (((serie hx).div_const 8).sub (serie_dF hx)).congr_fun
  intro n
  unfold terme
  field_simp
  ring

private lemma comparaison (n : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    terme (n+1) x ≤ x*(c n*x^n)/192 ∧
    x*(c n*x^n)/192 ≤ terme (n+1) x + x*terme n x/16 := by
  obtain ⟨hl,hr⟩ := coefficients (n+1)
  have hc : 0 ≤ c (n+1)*x^(n+1) := mul_nonneg (c_pos _).le (by positivity)
  have eq : x*(c n*x^n)/192 =
      c (n+1)*x^(n+1) * (4*↑(n+1 : ℕ)*(↑(n+1 : ℕ)+1)/192) := by
    rw [← c_succ n]
    push_cast
    ring
  have eq' : x*terme n x/16 =
      c (n+1)*x^(n+1) * (↑(n+1 : ℕ)*(↑(n+1 : ℕ)-1)/32) := by
    unfold terme
    rw [← c_succ n]
    push_cast
    field_simp
    ring
  rw [eq,eq']
  unfold terme
  exact ⟨mul_le_mul_of_nonneg_left (sub_nonneg.mp hl) hc,
    by rw [← mul_add]; exact mul_le_mul_of_nonneg_left (sub_nonneg.mp hr) hc⟩

theorem encadrement_diff {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ diff x ∧ diff x ≤ x*F x/192 ∧ x*F x/192 ≤ (1+x/16)*diff x := by
  have hd := serie_diff hx
  have hq : HasSum (fun n => terme (n+1) x) (diff x) := by
    apply (hasSum_nat_add_iff (f:=fun n => terme n x) 1).mpr
    simpa [terme] using hd
  have hs : HasSum (fun n => x*(c n*x^n)/192) (x*F x/192) := by
    rw [F_eq hx]
    exact ((serie hx).mul_left x).div_const 192
  have h0 : 0 ≤ diff x := hd.nonneg fun n => by
    unfold terme
    have := c_pos n
    positivity
  refine ⟨h0, hasSum_le (fun n => (comparaison n hx).1) hq hs, ?_⟩
  rw [show (1+x/16)*diff x = diff x + x*diff x/16 by ring]
  exact hasSum_le (fun n => (comparaison n hx).2) hs (hq.add ((hd.mul_left x).div_const 16))


private def phi (a y : ℝ) := log (F y) - (y/8-y^2/(384*a))
private def dphi (a y : ℝ) := dF y / F y - (1/8-2*y/(384*a))

private lemma derive_phi (a : ℝ) {y : ℝ} (hy : 0 ≤ y) :
    HasDerivAt (phi a) (dphi a y) y := by
  have hd : HasDerivAt (fun z : ℝ => z^2) (2*y) y := by
    simpa using hasDerivAt_pow 2 y
  exact ((derive_F hy).log (F_pos hy).ne').sub
    (((hasDerivAt_id' y).div_const 8).sub (hd.div_const (384*a)))

private lemma phi_zero (a : ℝ) : phi a 0 = 0 := by
  unfold phi
  rw [F_eq le_rfl]
  simp [f, integral_const,probReal_univ]

theorem log_f {x : ℝ} (hx : 0 ≤ x) :
    x/8-x^2/384 ≤ log (f x) ∧ log (f x) ≤ x/8-g x/384 := by
  have hc (a : ℝ) : ContinuousOn (phi a) (Set.Icc 0 x) :=
    fun _ hy => (derive_phi a hy.1).continuousAt.continuousWithinAt
  have hd (a : ℝ) : ∀ y ∈ interior (Set.Icc 0 x),
      HasDerivWithinAt (phi a) (dphi a y) (interior (Set.Icc 0 x)) y :=
    fun _ hy => (derive_phi a (interior_subset hy).1).hasDerivWithinAt
  have lo : MonotoneOn (phi 1) (Set.Icc 0 x) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc 0 x) (hc 1) (hd 1) ?_
    intro y hy
    have hy' : 0 ≤ y := (interior_subset hy).1
    have hF := F_pos hy'
    have h := (encadrement_diff hy').2.1
    unfold diff at h
    unfold dphi
    field_simp
    linarith only [h]
  have hi : AntitoneOn (phi (1+x/16)) (Set.Icc 0 x) := by
    refine antitoneOn_of_hasDerivWithinAt_nonpos (convex_Icc 0 x)
      (hc (1+x/16)) (hd (1+x/16)) ?_
    intro y hy
    obtain ⟨hl,hu⟩ := (show y ∈ Set.Icc 0 x from interior_subset hy)
    have hF := F_pos hl
    obtain ⟨h0,_,hr⟩ := encadrement_diff hl
    have h := hr.trans (mul_le_mul_of_nonneg_right
      (show 1+y/16 ≤ 1+x/16 by linarith) h0)
    unfold diff at h
    unfold dphi
    have ha : 0 < 1+x/16 := by positivity
    field_simp
    linarith only [h]
  have h1 := lo (Set.left_mem_Icc.mpr hx) (Set.right_mem_Icc.mpr hx) hx
  have h2 := hi (Set.left_mem_Icc.mpr hx) (Set.right_mem_Icc.mpr hx) hx
  rw [phi_zero,phi,F_eq hx,mul_one] at h1
  rw [phi_zero,phi,F_eq hx] at h2
  refine ⟨sub_nonneg.mp h1, ?_⟩
  rw [g,show x^2/(1+x/16)/384 = x^2/(384*(1+x/16)) by rw [div_div,mul_comm (1+x/16)]]
  exact sub_nonpos.mp h2

theorem log_f_le {x : ℝ} (hx : 0 ≤ x) : log (f x) ≤ x/8 :=
  (log_f hx).2.trans (sub_le_self _ (by unfold g; positivity))

end DamierSU2.UnSpin
end

/- Part ChampDamier -/

/-! Passage d'un champ quaternionique à l'intégrale radiale, même au champ nul. -/
noncomputable section
namespace DamierSU2
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
open Limite4D Limite4D.Cylindre NuitHaarTordu AubeFlux AubeRang NuitRectangles RotationCourte TYAube
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

theorem direction (S : Quaternion ℝ) : ∃ q : Gg, S = ‖S‖ • (q : Quaternion ℝ) := by
  by_cases hs : S = 0
  · exact ⟨1,by simp [hs]⟩
  let q : Quaternion ℝ := ‖S‖⁻¹ • S
  have hn : ‖S‖ ≠ 0 := norm_ne_zero_iff.mpr hs
  have hnorm : ‖q‖ = 1 := by
    rw [show q = ‖S‖⁻¹ • S from rfl, norm_smul, norm_inv, Real.norm_of_nonneg (norm_nonneg S),
      inv_mul_cancel₀ hn]
  have hu : q ∈ unitary (Quaternion ℝ) := by
    rw [Unitary.mem_iff, Quaternion.self_mul_star, Quaternion.star_mul_self,
      Quaternion.normSq_eq_norm_mul_self, hnorm]
    simp
  refine ⟨⟨q,hu⟩,?_⟩
  change S = ‖S‖ • (‖S‖⁻¹ • S)
  rw [smul_smul,mul_inv_cancel₀ hn,one_smul]

theorem integrale_champ (S : Quaternion ℝ) :
    (∫ g : Gg, Real.exp ((S * star (g : Quaternion ℝ)).re) ∂haarSU2) =
      UnSpin.f (Quaternion.normSq S) := by
  obtain ⟨q,hq⟩ := direction S
  let F : Gg → ℝ := fun g => Real.exp (‖S‖ * tr g)
  have he (g : Gg) : (S * star (g : Quaternion ℝ)).re = ‖S‖ * tr (q⁻¹*g) := by
    calc
      _ = ((‖S‖ • (q : Quaternion ℝ)) * star (g : Quaternion ℝ)).re :=
        congrArg (fun z : Quaternion ℝ => (z * star (g : Quaternion ℝ)).re) hq
      _ = ‖S‖ * tr (q*g⁻¹) := by rw [smul_mul_assoc,Quaternion.re_smul];rfl
      _ = _ := by rw [tr_pair,tr_sym]
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2;infer_instance
  rw [UnSpin.f, Quaternion.normSq_eq_norm_mul_self, ← pow_two, Real.sqrt_sq (norm_nonneg S)]
  simp_rw [he]
  exact integral_mul_left_eq_self F q⁻¹

theorem integrale_champ_beta (β : ℝ) (S : Quaternion ℝ) :
    (∫ g : Gg, Real.exp (β * (S * star (g : Quaternion ℝ)).re) ∂haarSU2) =
      UnSpin.f (β^2 * Quaternion.normSq S) := by
  have h := integrale_champ (β • S)
  simp_rw [smul_mul_assoc, Quaternion.re_smul, smul_eq_mul] at h
  rw [Quaternion.normSq_smul] at h
  exact h

theorem damier (β : ℝ) (x y : X4) :
    J β x y =
      ∫ h, ∏ i : Fin 32, UnSpin.f (β^2 * Quaternion.normSq (champ x y h i)) ∂μ32 := by
  rw [factorisation]
  simp_rw [champ_trace, integrale_champ_beta]

theorem damier_norme (β : ℝ) (x y : X4) :
    J β x y =
      ∫ h, ∏ i : Fin 32, UnSpin.f (β^2 * ‖champ x y h i‖^2) ∂μ32 := by
  rw [damier]
  simp_rw [Quaternion.normSq_eq_norm_mul_self, pow_two]

end DamierSU2
end

/- Part PivotUnSpin -/
noncomputable section
namespace DamierSU2.Pivot
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar Limite4D
open AubeFlux TYAube AubeRang Real
open scoped RealInnerProductSpace
set_option autoImplicit false
set_option maxHeartbeats 1300000
local notation "I" => Fin 32
local notation "H" => Quaternion ℝ

variable {A : Couplage} {s : Finset I} {i : I}

theorem rebranche (h : Regulier A (insert i s)) (hi : i ∉ s) (x : Demi) :
    energie A s x + 2 * ‖force A i s x‖^2 =
    energie (lie A i) s x + 2 * ∑ j ∈ s, ‖A i j (x j : H)‖^2 := by
  let V (j : I) := A i j (x j : H)
  have he (j : I) (hj : j ∈ s) (k : I) :
      terme A x j k + ⟪V j,V k⟫ =
        terme (lie A i) x j k + if j=k then ‖V j‖^2 else 0 := by
    by_cases hjk : j=k
    · subst k
      simp only [terme,if_true,real_inner_self_eq_norm_sq]
    · have hji : j ≠ i := by rintro rfl; contradiction
      simp only [terme,if_neg hjk,lie,inner_add_right,add_zero]
      rw [h.adj j (Finset.mem_insert_of_mem hj) i (Finset.mem_insert_self i s)
        hji _ (A i k _),real_inner_comm (V j)]
  change _ + 2 * ‖∑ j ∈ s, V j‖ ^ 2 = _ + 2 * ∑ j ∈ s, ‖V j‖ ^ 2
  unfold energie
  rw [← real_inner_self_eq_norm_sq, sum_inner, ← mul_add, ← mul_add,
    ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  apply congrArg (fun z : ℝ => 2 * z)
  refine Finset.sum_congr rfl fun j hj => ?_
  rw [inner_sum, ← Finset.sum_add_distrib]
  simp_rw [he j hj,Finset.sum_add_distrib,Finset.sum_ite_eq, if_pos hj]

lemma integrale_spin (V : H) :
    (∫ g : Gg, exp (4 * ⟪(g : H), V⟫) ∂haarSU2) ≤ exp (2 * ‖V‖^2) := by
  simp_rw [real_inner_comm V, Quaternion.inner_def]
  rw [integrale_champ_beta,Quaternion.normSq_eq_norm_mul_self,← sq]
  apply Real.le_exp_of_log_le
  exact (UnSpin.log_f_le (by positivity)).trans (by linarith)

theorem integre_pivot (h : Regulier A (insert i s)) (hi : i ∉ s) (x : Demi) :
    (∫ g, exp (energie A (insert i s) (Function.update x i g)) ∂haarSU2) ≤
      exp (2 * ∑ j ∈ s, ‖A i j (x j : H)‖^2) * exp (energie (lie A i) s x) := by
  simp_rw [decomposition h hi,Real.exp_add]
  rw [integral_const_mul]
  have hm := mul_le_mul_of_nonneg_left (integrale_spin (force A i s x))
    (Real.exp_pos (energie A s x)).le
  apply hm.trans_eq
  rw [← Real.exp_add, rebranche h hi, add_comm, Real.exp_add]

end DamierSU2.Pivot
end

/- Part PivotCredit -/
noncomputable section
namespace DamierSU2.Pivot
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar Limite4D
open AubeFlux TYAube AubeRang Real
open scoped RealInnerProductSpace
set_option autoImplicit false
set_option maxHeartbeats 1300000
local notation "I" => Fin 32
local notation "H" => Quaternion ℝ
/-! Chaque arête réserve sur son plafond W les chemins des pivots encore à éliminer. -/
variable {A : Couplage} {s : Finset I} {i : I} {W : Poids}

def credit (W : Poids) (s : Finset I) (j k : I) :=
  W j k - ∑ p ∈ s.filter (fun p => p < j ∧ p < k), W p j * W p k

def solvable (A : Couplage) (W : Poids) (s : Finset I) : Prop :=
  ∀ j ∈ s, ∀ k ∈ s, j ≠ k → ∀ u : H, ‖A j k u‖ ≤ credit W s j k * ‖u‖

lemma disponible (hi : ∀ j ∈ s, i < j) (j : I) :
    credit W (insert i s) i j = W i j ∧ credit W (insert i s) j i = W j i := by
  have ha (p : I) (hp : p ∈ insert i s) : ¬ p < i := by
    rcases Finset.mem_insert.mp hp with rfl | h
    · exact lt_irrefl _
    · exact not_lt.mpr (hi p h).le
  have h1 : (insert i s).filter (fun p => p < i ∧ p < j) = ∅ :=
    Finset.filter_eq_empty_iff.mpr fun p hp h => ha p hp h.1
  have h2 : (insert i s).filter (fun p => p < j ∧ p < i) = ∅ :=
    Finset.filter_eq_empty_iff.mpr fun p hp h => ha p hp h.2
  simp [credit,h1,h2]

theorem transmission (hw : ∀ j k, 0 ≤ W j k) (hs : ∀ j k, W j k = W k j)
    (hi : ∀ j ∈ s, i < j) (h : solvable A W (insert i s)) :
    solvable (lie A i) W s := by
  intro j hj k hk hjk u
  have ha := Finset.mem_insert_self i s
  have hj' : j ∈ insert i s := Finset.mem_insert_of_mem hj
  have hk' : k ∈ insert i s := Finset.mem_insert_of_mem hk
  have a := h j hj' i ha (hi j hj).ne' (A i k u)
  have b := h i ha k hk' (hi k hk).ne u
  rw [(disponible hi j).2, hs j i] at a
  rw [(disponible hi k).1] at b
  have c := a.trans (mul_le_mul_of_nonneg_left b (hw i j))
  have he : credit W s j k = credit W (insert i s) j k + W i j * W i k := by
    have hh : i ∉ s := fun hm => (hi i hm).false
    have hn : i ∉ s.filter (fun p => p < j ∧ p < k) := fun hp =>
      hh (Finset.mem_filter.mp hp).1
    unfold credit
    rw [Finset.filter_insert,if_pos (show i < j ∧ i < k from ⟨hi j hj,hi k hk⟩),
      Finset.sum_insert hn]
    ring
  unfold lie
  apply (norm_add_le _ _).trans
  rw [he]
  linarith only [c,h j hj' k hk' hjk u]

end DamierSU2.Pivot
end

/- Part PivotTotal -/
noncomputable section
namespace DamierSU2.Pivot
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar Limite4D
open AubeFlux TYAube AubeRang Real
open scoped RealInnerProductSpace
set_option autoImplicit false
set_option maxHeartbeats 1300000
local notation "I" => Fin 32
local notation "H" => Quaternion ℝ

variable {A : Couplage} {s : Finset I} {i : I} {W : Poids}
def depense (W : Poids) (i : I) := 2 * ∑ j ∈ Finset.Ioi i, (W i j)^2

lemma cout_pivot (hi : ∀ j ∈ s, i < j)
    (h : solvable A W (insert i s)) (x : Demi) :
    2 * ∑ j ∈ s, ‖A i j (x j : H)‖^2 ≤ depense W i := by
  refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
  apply le_trans _ (Finset.sum_le_sum_of_subset_of_nonneg
    (show s ⊆ Finset.Ioi i from fun j hj => Finset.mem_Ioi.mpr (hi j hj))
    (fun j _ _ => sq_nonneg (W i j)))
  refine Finset.sum_le_sum ?_
  intro j hj
  have hh := h i (Finset.mem_insert_self i s) j (Finset.mem_insert_of_mem hj)
    (hi j hj).ne (x j)
  rw [(disponible hi j).1,norme_un,mul_one] at hh
  exact pow_le_pow_left₀ (norm_nonneg _) hh 2

def Z (A : Couplage) (s : Finset I) : ℝ := ∫ x, exp (energie A s x) ∂μ32

theorem etape (hi : ∀ j ∈ s, i < j)
    (hr : Regulier A (insert i s)) (h : solvable A W (insert i s)) :
    Z A (insert i s) ≤ exp (depense W i) * Z (lie A i) s := by
  have hnot : i ∉ s := fun hm => (hi i hm).false
  have hc := hr.cont_energie.rexp
  have hn := (hr.suivant hnot).cont_energie.rexp
  have hc' : Continuous (fun z : Demi × Gg => Function.update z.1 i z.2) := by
    refine continuous_pi fun j => ?_
    by_cases hj : j=i
    · subst j
      simp only [Function.update_self]
      exact continuous_snd
    · simp only [Function.update_of_ne hj]
      exact (continuous_apply j).comp continuous_fst
  have hi1 : Integrable (Function.uncurry (fun x g =>
      exp (energie A (insert i s) (Function.update x i g)))) (μ32.prod haarSU2) :=
    (hc.comp hc').integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hi2 : Integrable (fun x => exp (energie (lie A i) s x)) μ32 :=
    hn.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  unfold Z
  rw [integre i _ hc, ← integral_const_mul]
  apply integral_mono hi1.integral_prod_left (hi2.const_mul _)
  intro x
  exact (integre_pivot hr hnot x).trans
    (mul_le_mul_of_nonneg_right (exp_le_exp.mpr (cout_pivot hi h x)) (exp_pos _).le)

theorem elimine (hw : ∀ j k, 0 ≤ W j k) (hs : ∀ j k, W j k = W k j)
    (hr : Regulier A s) (h : solvable A W s) :
    Z A s ≤ exp (∑ i ∈ s, depense W i) := by
  induction s using Finset.induction_on_min generalizing A with
  | empty => simp [Z,energie]
  | insert i s hi ih =>
    have hnot : i ∉ s := fun hm => (hi i hm).false
    rw [Finset.sum_insert hnot, exp_add]
    apply (etape hi hr h).trans
    exact mul_le_mul_of_nonneg_left
      (ih (hr.suivant hnot) (transmission hw hs hi h)) (exp_pos _).le

end DamierSU2.Pivot
end

/- Part IncidenceDamier -/

/-! Transport d'un seul voisin sur la rangée paire r.
    Les entrées absentes et leurs adjointes valent zéro. -/
noncomputable section
namespace DamierSU2
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar Limite4D
open AubeFlux TYAube AubeRang RotationCourte
open scoped RealInnerProductSpace
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
local notation "I" => Fin 32
local notation "H" => Quaternion ℝ

def touche (r i : I) : Bool := decide (∃ d : Fin 6, voisine r d = i)

def multiplicite (i j : I) : ℕ :=
  ∑ r : I, if touche r i && touche r j then 1 else 0

def poidsInitial (k : ℝ) (i j : I) : ℝ := k * multiplicite i j

theorem multiplicite_symm (i j : I) : multiplicite i j = multiplicite j i := by
  apply Finset.sum_congr rfl
  intro r _
  rw [Bool.and_comm]

theorem poidsInitial_symm (k : ℝ) (i j : I) : poidsInitial k i j = poidsInitial k j i := by
  rw [poidsInitial,poidsInitial,multiplicite_symm]

theorem poidsInitial_nonneg {k : ℝ} (hk : 0 ≤ k) (i j : I) : 0 ≤ poidsInitial k i j :=
  mul_nonneg hk (Nat.cast_nonneg _)

theorem touche_voisine (r : I) (d : Fin 6) : touche r (voisine r d) = true :=
  decide_eq_true ⟨d,rfl⟩

theorem somme_voisins {M : Type*} [AddCommMonoid M] (r : I) (f : I → M)
    (hf : ∀ i, touche r i = false → f i = 0) :
    ∑ i, f i = ∑ d, f (voisine r d) := by
  calc
    _ = ∑ i ∈ Finset.univ.image (voisine r), f i := by
        symm
        apply Finset.sum_subset (Finset.subset_univ _)
        intro i _ hi
        apply hf
        simpa [touche] using hi
    _ = _ := Finset.sum_image (voisine_injective r).injOn

private lemma norme_unitaire (g : Gg) : ‖(g : H)‖ = 1 := by
  have h : (g : H) * star (g : H) = 1 := g.property.2
  have he : ‖(g : H)‖^2 = 1 := by
    rw [← real_inner_self_eq_norm_sq,Quaternion.inner_def,h]
    rfl
  nlinarith only [he,norm_nonneg (g : H)]

private def a (x : X4) (r i : I) : H :=
  (gauche x r (Function.invFun (voisine r) i) : H)

private def b (y : X4) (r i : I) : H :=
  (droite y r (Function.invFun (voisine r) i) : H)

def tourne (x y : X4) (r i : I) (u : H) : H :=
  if touche r i then a x r i * u * b y r i else 0

def retourne (x y : X4) (r i : I) (v : H) : H :=
  if touche r i then star (a x r i) * v * star (b y r i) else 0

theorem tourne_cont (x y : X4) (r i : I) : Continuous (tourne x y r i) := by
  unfold tourne
  split_ifs
  · exact (continuous_const.mul continuous_id).mul continuous_const
  · exact continuous_const

theorem retourne_cont (x y : X4) (r i : I) : Continuous (retourne x y r i) := by
  unfold retourne
  split_ifs
  · exact (continuous_const.mul continuous_id).mul continuous_const
  · exact continuous_const

private lemma reel_comm (u v : H) : (u*v).re = (v*u).re := by
  simp only [Quaternion.re_mul]
  ring

theorem retourne_adj (x y : X4) (r i : I) (u v : H) :
    ⟪u, retourne x y r i v⟫ = ⟪tourne x y r i u, v⟫ := by
  unfold tourne retourne
  split_ifs
  · simp only [Quaternion.inner_def,star_mul,star_star]
    rw [← mul_assoc,← mul_assoc,reel_comm _ (a x r i)]
    simp only [mul_assoc]
  · simp

theorem tourne_norme (x y : X4) (r i : I) (u : H) :
    ‖tourne x y r i u‖ = if touche r i then ‖u‖ else 0 := by
  by_cases h : touche r i = true <;>
    simp only [tourne,h, if_true,Bool.false_eq_true,if_false,a,b,norm_mul,
      norme_unitaire,one_mul,mul_one,norm_zero]

theorem retourne_norme (x y : X4) (r i : I) (u : H) :
    ‖retourne x y r i u‖ = if touche r i then ‖u‖ else 0 := by
  by_cases h : touche r i = true <;>
    simp only [retourne,h, if_true,Bool.false_eq_true,if_false,a,b,norm_mul,
      Quaternion.norm_star,norme_unitaire,one_mul,mul_one,norm_zero]

theorem tourne_voisine (x y : X4) (h : Demi) (r : I) (d : Fin 6) :
    tourne x y r (voisine r d) (h (voisine r d) : H) = (etoile x y h r d : H) := by
  have hv : Function.invFun (voisine r) (voisine r d) = d :=
    Function.leftInverse_invFun (voisine_injective r) d
  rw [tourne,touche_voisine,if_pos rfl,a,b,hv]
  rfl

theorem tourne_champ (x y : X4) (h : Demi) (r : I) :
    (∑ i, tourne x y r i (h i : H)) = champ x y h r := by
  rw [somme_voisins r (fun i => tourne x y r i (h i : H)) (by
    intro i hi
    simp [tourne,hi])]
  simp_rw [tourne_voisine]
  rfl

theorem tourne_diagonale (x y : X4) (h : Demi) (r : I) :
    (∑ i, ‖tourne x y r i (h i : H)‖ ^ 2) = 6 := by
  rw [somme_voisins r (fun i => ‖tourne x y r i (h i : H)‖ ^ 2) (by
    intro i hi
    simp [tourne,hi])]
  simp [tourne_voisine]

end DamierSU2
end

/- Part PrixDamier -/
noncomputable section
namespace DamierSU2.PrixDamier
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
local notation "I" => Fin 32

/-! Certificat entier de l'élimination sur les 32 sommets impairs. -/
def ligne : Fin 32 → ℕ :=
  ![2274400000000000000000000000000022744000227440002274400000000000000000000000000000000000000000000000000000000000227440000000000022744000000000000000000000000000227440002274400022744000227440002274400000000000227440002274400022744000227440000000000,
   227440000051729000000000000000002274400000517290232612902326129000000000000000000000000000000000000000000000000022744000005172902274400000517290000000000000000022744000005172902326129023261290232612902326129022744000005172902326129023261290000000002274400,
   5290600052933000000000227440002327306023273330010583802380238000000000000000000000000000000000000000002274400000529060005293300052906000529330000000002274400023273060232733300105838023802380010583802380238023273060232733302380238000000000232612902274400,
   5416500054193022744000005413702382701023827290238275700162494000000000000000000000000000000000227440000054137000541650005419300054165000541930227440000054137023827010238272902382757001624940238275700162494023827010238272900000000023802380232612902274400,
   369902328679023285930232862300112114024370950011217100112201000000000000000000000000022744000005419300054223000036990005427900003699023286790232859302328623001121140243709500112171001122010238657102386601023865140000000002382729023273330005172902274400,
   232874000059274023841650238419602439741001702760011482000114851000000000000000002274400000542790005548600055517000543400000499602328740000592740238416502384196024397410017027600114820001148510244349902443530000000000238651402382701023273060227440000000000,
   238564502385705001175280244245800174465001745250011771202442642000000000227440000055576000556080000634500056875000556690005569802385645023857050011752802442458001744650017452500117712024426420250329500000000024435300238660100162494023802380232612902274400,
   244536302445425024453670017867200178801001788630244555500178860022744000005693500056967000569990005700200007772000570620005709202445363024454250244536700178672001788010017886302445555001788600000000002503295024434990238657102382757001058380232612902274400,
   11957900119610000162920011955600119682001197140011973602497400000040680233005800004072000040750000407802330152023301820233021002393979023940100001629202393956023940820239411402394136000000000017886002442642001148510011220100162494023802380232612902274400,
   12240400122436001198750001915400122514001225460250019600179528023301200005985500004168000041710233021800059866023859680238599702451257024512890239427500073606024513660245139800000000023941360244555500117712001148200011217102382757001058380232612902274400,
   2215500125535001229110012294800125494025032740018383600183905000612860006132300004272023303210238734202387407001183580244448800133696025114760245306502453134025114350000000002451398023941140017886300174525001702760243709502382729023273330005172902274400,
   12602500025309001259640012600202506359001883640018842100188492000628230006286102330396000627980244729602447363024474280017975102514766001967700251463802514709000000000251143502451366023940820017880100174465024397410011211402382701023273060227440000000000,
   12614400126182001262000250626400188644001887180003024600188726000089600238896302388894023889630012599302506085001260650012610602519512025195860251950400000000025147090245313400073606023939560017867202442458023841960232862300054137022744000000000000000000,
   12928200129321025093670018934700193358001934340018937500035003023891170006915402449079024491490250918600189136001292050012924702582917025829930000000002519504025146380245306502394275000162920244536700117528023841650232859302274400000000000000000000000000,
   13260002512780001941350019421800039991001985310019436800194447024508340245094400132410025124190019405100194131001326500251274102649718000000000258299302519586001967700251147602451289023940100244542502385705000592740232867900054193000529330005172902274400,
   251622100199185001992400019932600199477000452570019948200199564025157690251588202515848001989850019915100199233025161800019923400000000026497180258291702519512025147660013369602451257023939790244536302385645023287400000369900054165000529060227440000000000,
   1922402402891000192260001923700019257024030210240305002403089024026960240273600019183024026780240282702402867024028950000000000199234025127410012924700126106001797510244448802385997023302100005709200055698000049960005427900054193000529330005172902274400,
   240327000076963000196770001968802403405000769990246075602460796024603840246042402403050000769170246052202460562000000000240289502516180001326500012920500126065024474280011835802385968023301820005706200055669000543400000369900054165000529060227440000000000,
   7882000078867000201720240385202462517024625960013754802521320001374540252107602462291024623700252103600000000024605620240286700199233001941310018913602506085024473630238740700059866023301520000777200056875000555170005422300054137022744000000000000000000,
   8079500080843024042790008077502524558025246380252470500201111025244550020101102524322025244030000000002521036024605220240282700199151001940510250918600125993024472960238734202330218000040780005700200006345000554860005419302274400000000000000000000000000,
   2548402464553024644790246456200145904025850740014597700146029025293040252938802529310000000000252440302462370000769170240267800198985025124190244914902388963000627980233032100004171000040750005699900055608000542790227440000000000000000000000000000000000,
   246507200087822025267710252685602588637002112880014962000149673025931930259327900000000025293100252432202462291024030500001918302515848001324100244907902388894023303960000427200004168000040720005696700055576022744000000000000000000000000000000000000000000,
   252897502529104001533430259236400216798002168920015362302592736026605210000000002593279025293880020101102521076024604240240273602515882024509440006915402388963000628610006132300059855023300580005693502274400000000000000000000000000000000000000000000000000,
   259621202596344025963060022231600222512002226080259669000222605000000000266052102593193025293040252445500137454024603840240269602515769024508340238911700008960000628230006128602330120000040680227440000000000000000000000000000000000000000000000000000000000,
   253985302539934000426950253981802540121025402010254025500000000002226050259273600149673001460290020111102521320024607960240308900199564001944470003500300188726001884920018390500179528024974000017886002442642001148510011220100162494023802380232612902274400,
   260427702604360025407210010721302604559026046410000000002540255025966900015362300149620001459770252470500137548024607560240305000199482001943680018937500030246001884210018383602500196001197360244555500117712001148200011217102382757001058380232612902274400,
   17504102672420026071240260726002672343000000000260464102540201002226080021689200211288025850740252463802462596000769990240302100045257001985310019343400188718001883640250327400122546001197140017886300174525001702760243709502382729023273330005172902274400,
   267692100246458026767060267684600000000026723430260455902540121002225120021679802588637001459040252455802462517024034050001925700199477000399910019335800188644025063590012549400122514001196820017880100174465024397410011211402382701023273060227440000000000,
   268311702683259026831820000000002676846026072600010721302539818002223160259236402526856024645620008077502403852000196880001923700199326001942180018934702506264001260020012294800019154001195560017867202442458023841960232862300054137022744000000000000000000,
   275496302755109000000000268318202676706026071240254072100042695025963060015334302526771024644790240427900020172000196770001922600199240001941350250936700126200001259640012291100119875000162920244536700117528023841650232859302274400000000000000000000000000,
   283094500000000027551090268325900246458026724200260436002539934025963440252910400087822024645530008084300078867000769630240289100199185025127800012932100126182000253090012553500122436001196100244542502385705000592740232867900054193000529330005172902274400,
   2830945027549630268311702676921001750410260427702539853025962120252897502465072000254840008079500078820024032700001922402516221001326000012928200126144001260250002215500122404001195790244536302385645023287400000369900054165000529060227440000000000]

/-- La ligne i encode les 32 numérateurs dans la base 10^8. -/
def N (i j : I) := ligne i / 100000000^j.val % 100000000

def kmax : ℝ := 11372 / 1000000
def W (i j : I) : ℝ := (N i j : ℝ) / 100000000

theorem kmax_pos : 0 < kmax := by norm_num [kmax]

private theorem table_symm : ∀ i j, N i j = N j i := by decide +kernel
private theorem table_diag : ∀ i, N i i = 0 := by decide +kernel

/-- La condition est vérifiée sur l'incidence du tore lui-même. -/
theorem table_pivot : ∀ i j : I, i < j →
    113720000000000 * multiplicite i j +
    (∑ p ∈ Finset.Iio i, N p i * N p j) ≤ 100000000 * N i j := by
  decide +kernel

theorem table_prix : (2 * ∑ i : I, ∑ j ∈ Finset.Ioi i, (N i j)^2)
    = 2864641473395970 := by decide +kernel

theorem nonneg (i j : I) : 0 ≤ W i j := by unfold W; positivity

theorem symm (i j : I) : W i j = W j i := by
  rw [W,W,table_symm i j]

theorem diag (i : I) : W i i = 0 := by simp [W,table_diag]

theorem pivot {i j : I} (h : i < j) :
    kmax * (multiplicite i j : ℝ) + (∑ p ∈ Finset.Iio i, W p i * W p j) ≤ W i j := by
  have hn : (113720000000000:ℝ) * (multiplicite i j : ℝ) +
      (∑ p ∈ Finset.Iio i, (N p i : ℝ)*(N p j : ℝ)) ≤ 100000000*(N i j : ℝ) := by
    exact_mod_cast table_pivot i j h
  simp only [kmax,W,div_mul_div_comm,← Finset.sum_div]
  linarith only [hn]

theorem prix_exact : 2 * (∑ i, ∑ j ∈ Finset.Ioi i, (W i j)^2) =
    2864641473395970/10000000000000000 := by
  have hn : (2 : ℝ) * (∑ i, ∑ j ∈ Finset.Ioi i, (N i j : ℝ)^2) =
      2864641473395970 := by
    exact_mod_cast table_prix
  simp only [W, div_pow, ← Finset.sum_div]
  linarith only [hn]

theorem prix : 2 * (∑ i, ∑ j ∈ Finset.Ioi i, (W i j)^2) ≤ 2865/10000 := by
  rw [prix_exact]
  norm_num

end DamierSU2.PrixDamier
end

/- Part Calcul -/

/-! Raccord du prix d'élimination à la tangente de la moyenne à un spin. -/
noncomputable section
namespace DamierSU2.PrixDamier
set_option autoImplicit false
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

private lemma expression {u : ℝ} (hu : 0 ≤ u) :
    u*(1/8 - pente (6*u)/384)/2 = u/24 + (16^2/48) * (u/(16+6*u)^2) := by
  unfold pente
  field_simp
  ring

theorem k_le {u : ℝ} (hu : 0 ≤ u) (hb : u ≤ (436/1000)^2) :
    0 ≤ u*(1/8 - pente (6*u)/384)/2 ∧
    u*(1/8 - pente (6*u)/384)/2 ≤ kmax := by
  rw [expression hu]
  refine ⟨by positivity, ?_⟩
  let m : ℝ := (436/1000)^2
  have hm : 0 < m := by unfold m; norm_num
  have h : u ≤ m := hb
  have hratio : u/(16+6*u)^2 ≤ m/(16+6*m)^2 := by
    apply (div_le_div_iff₀ (by positivity) (by positivity)).mpr
    have h' : 0 ≤ 256-36*u*m := by unfold m; linarith
    nlinarith only [mul_nonneg (sub_nonneg.mpr h) h']
  apply le_trans (b:=m/24 + (16^2/48) * (m/(16+6*m)^2))
  · exact add_le_add (by linarith) (mul_le_mul_of_nonneg_left hratio (by norm_num))
  · norm_num [m,kmax]

theorem cout_total {u : ℝ} (hu : 0 ≤ u) (hb : u ≤ (436/1000)^2) :
    17*u^2/4 - g (6*u)/12 + 2865/10000 ≤ 340/1000 := by
  let m : ℝ := (436/1000)^2
  have hm : 0 < m := by unfold m; norm_num
  have h : u ≤ m := hb
  have hq : 3/(1+6*m/16) ≤ 3/(1+6*u/16) := by
    exact div_le_div_of_nonneg_left (by norm_num) (by positivity) (by linarith)
  have he : 17*u^2/4 - g (6*u)/12 = (17/4-3/(1+6*u/16))*u^2 := by
    unfold g
    field_simp
    ring
  rw [he]
  apply le_trans (b:=(17/4-3/(1+6*m/16))*m^2 + 2865/10000)
  · apply add_le_add_left
    exact mul_le_mul (by linarith) (pow_le_pow_left₀ hu h 2) (sq_nonneg _)
      (by norm_num [m])
  · norm_num [m]

theorem largeur {u : ℝ} (hu : 0 ≤ u) (hb : u ≤ (436/1000)^2) :
    24*u - g (6*u)/12 + 2 * (∑ i, ∑ j ∈ Finset.Ioi i, (W i j)^2) ≤
      (24*u - 17*u^2/4) + 340/1000 := by
  linarith only [cout_total hu hb,prix]

theorem raccord {β : ℝ} (h0 : 0 ≤ β) (hb : β ≤ 436/1000) :
    (0 ≤ β^2*(1/8-pente (6*β^2)/384)/2 ∧
     β^2*(1/8-pente (6*β^2)/384)/2 ≤ kmax) ∧
    24*β^2 - g (6*β^2)/12 + 2 * (∑ i, ∑ j ∈ Finset.Ioi i, (W i j)^2) ≤
      (24*β^2 - 17*(β^2)^2/4) + 340/1000 :=
  ⟨k_le (sq_nonneg _) (pow_le_pow_left₀ h0 hb 2),
    largeur (sq_nonneg _) (pow_le_pow_left₀ h0 hb 2)⟩

/-- Une seule unité retirée au premier poids invalide le premier pivot. -/
theorem temoin : multiplicite 0 1 = 2 ∧
    ¬ 113720000000000 * multiplicite 0 1 ≤ 100000000 * (N 0 1 - 1) := by
  decide +kernel

end DamierSU2.PrixDamier
end

/- Part CouplageDamier -/

/-! Matrice des interactions créées par la tangente sur les 32 sites pairs.
    On garde la somme sur les couples ordonnés et retire seulement la diagonale. -/
noncomputable section
namespace DamierSU2
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar Limite4D
open AubeFlux TYAube AubeRang RotationCourte
open scoped RealInnerProductSpace
set_option autoImplicit false
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
local notation "I" => Fin 32
local notation "H" => Quaternion ℝ

def coupleInitial (k : ℝ) (x y : X4) (i j : I) (v : H) : H :=
  k • ∑ r : I, retourne x y r i (tourne x y r j v)

theorem coupleInitial_cont (k : ℝ) (x y : X4) (i j : I) :
    Continuous (coupleInitial k x y i j) := by
  unfold coupleInitial
  refine Continuous.const_smul (g:=fun v : H => ∑ r, retourne x y r i (tourne x y r j v)) ?_ k
  apply continuous_finsetSum
  intro r _
  exact (retourne_cont x y r i).comp (tourne_cont x y r j)

theorem coupleInitial_forme (k : ℝ) (x y : X4) (i j : I) (u v : H) :
    ⟪u,coupleInitial k x y i j v⟫ =
      k * ∑ r, ⟪tourne x y r i u, tourne x y r j v⟫ := by
  simp_rw [coupleInitial, real_inner_smul_right, inner_sum, retourne_adj]

theorem coupleInitial_symm (k : ℝ) (x y : X4) (i j : I) (u v : H) :
    ⟪u,coupleInitial k x y i j v⟫ = ⟪v,coupleInitial k x y j i u⟫ := by
  rw [coupleInitial_forme,coupleInitial_forme]
  apply congrArg (k * ·)
  exact Finset.sum_congr rfl fun _ _ => real_inner_comm _ _

theorem coupleInitial_borne {k : ℝ} (hk : 0 ≤ k) (x y : X4) (i j : I) (v : H) :
    ‖coupleInitial k x y i j v‖ ≤ poidsInitial k i j * ‖v‖ := by
  rw [coupleInitial,norm_smul,Real.norm_of_nonneg hk,poidsInitial,mul_assoc]
  apply mul_le_mul_of_nonneg_left _ hk
  refine (norm_sum_le _ _).trans ?_
  rw [multiplicite,Nat.cast_sum,Finset.sum_mul]
  apply Finset.sum_le_sum
  intro r _
  rw [retourne_norme,tourne_norme]
  cases hi : touche r i <;> cases hj : touche r j <;> simp

private lemma hors_diag (v : I → H) :
    (∑ i, ∑ j, if i=j then 0 else ⟪v i,v j⟫) =
      ‖∑ i, v i‖ ^ 2 - ∑ i, ‖v i‖ ^ 2 := by
  rw [← real_inner_self_eq_norm_sq,sum_inner,← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro i _
  rw [inner_sum,← real_inner_self_eq_norm_sq]
  calc
    _ = ∑ j, (⟪v i,v j⟫ - if i=j then ⟪v i,v j⟫ else 0) := by
        apply Finset.sum_congr rfl
        intro j _
        by_cases hij : i=j <;> simp [hij]
    _ = _ := by
        rw [Finset.sum_sub_distrib,Finset.sum_ite_eq,if_pos (Finset.mem_univ _)]

theorem energie_locale (x y : X4) (h : Demi) (r : I) :
    (∑ i, ∑ j, if i=j then 0 else
        ⟪tourne x y r i (h i : H),tourne x y r j (h j : H)⟫) =
      ‖champ x y h r‖^2 - 6 := by
  rw [hors_diag (fun i => tourne x y r i (h i : H)), tourne_champ, tourne_diagonale]

private lemma rotation_somme (f : I → I → I → ℝ) :
    (∑ i, ∑ j, ∑ r, f r i j) = ∑ r, ∑ i, ∑ j, f r i j := by
  conv_rhs => rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_comm

theorem energie_initiale (k : ℝ) (x y : X4) (h : Demi) :
    2 * (∑ i, ∑ j, if i=j then 0 else
        ⟪(h i : H),coupleInitial k x y i j (h j : H)⟫) =
      2*k * ∑ r : I, (‖champ x y h r‖^2 - 6) := by
  let f (r i j : I) := if i=j then (0 : ℝ) else
    ⟪tourne x y r i (h i : H),tourne x y r j (h j : H)⟫
  have he (i j : I) :
      (if i=j then 0 else ⟪(h i : H),coupleInitial k x y i j (h j : H)⟫) =
        k * ∑ r, f r i j := by
    by_cases hij : i=j <;> simp only [f,hij,if_true,if_false,Finset.sum_const_zero,mul_zero,
      coupleInitial_forme]
  simp_rw [he]
  rw [show (∑ i, ∑ j, k * ∑ r, f r i j) = k * ∑ i, ∑ j, ∑ r, f r i j by
        simp only [Finset.mul_sum],
      ← mul_assoc, rotation_somme]
  exact congrArg (2*k * ·) (Finset.sum_congr rfl fun r _ => energie_locale x y h r)

end DamierSU2
end

/- Part Borne -/
noncomputable section
namespace DamierSU2.UnSpin
open MeasureTheory ChaineHaar ChaineHaar.Haar Real Filter Topology
set_option autoImplicit false
set_option maxHeartbeats 550000

lemma f_pos {x : ℝ} (hx : 0 ≤ x) : 0 < f x := (F_eq hx) ▸ F_pos hx

theorem borne_exp {x : ℝ} (hx : 0 ≤ x) :
    exp (x/8-x^2/384) ≤ f x ∧ f x ≤ exp (x/8-g x/384) ∧ f x ≤ exp (x/8) := by
  have h := Real.exp_log (f_pos hx)
  exact ⟨(Real.exp_le_exp.mpr (log_f hx).1).trans h.le,
    h.symm.le.trans (Real.exp_le_exp.mpr (log_f hx).2),
    h.symm.le.trans (Real.exp_le_exp.mpr (log_f_le hx))⟩

theorem borne_tangente {u y : ℝ} (hu : 0 ≤ u) (hy : 0 ≤ y) :
    log (f (u*y)) ≤ 6*u/8 - g (6*u)/384 +
        2*(u*(1/8-pente (6*u)/384)/2)*(y-6) :=
  cout_local hu hy (log_f (mul_nonneg hu hy)).2

end DamierSU2.UnSpin
end

/- Part PassagePivot -/

/-! Raccord de J au premier pivot. Le changement de mesure et les arêtes
    du damier sont ceux de la tranche 4³. Les 32 spins impairs restent corrélés. -/
noncomputable section
namespace DamierSU2.Pivot
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar Limite4D
open AubeFlux TYAube AubeRang RotationCourte Real
set_option autoImplicit false
set_option maxHeartbeats 1300000
local notation "I" => Fin 32

theorem regulier_initial (k : ℝ) (x y : X4) :
    Regulier (coupleInitial k x y) Finset.univ :=
  ⟨fun i _ j _ _ => coupleInitial_cont k x y i j,
   fun i _ j _ _ => coupleInitial_symm k x y i j⟩

theorem energie_damier (k : ℝ) (x y : X4) (h : Demi) :
    energie (coupleInitial k x y) Finset.univ h =
      2*k * ∑ r : I, (‖champ x y h r‖^2 - 6) :=
  energie_initiale k x y h

def kTangente (β : ℝ) : ℝ := β^2 * (1/8 - pente (6*β^2)/384) / 2

theorem kTangente_nonneg (β : ℝ) : 0 ≤ kTangente β := by
  unfold kTangente
  refine div_nonneg (mul_nonneg (sq_nonneg β) ?_) (by norm_num)
  unfold pente
  linarith only [sq_nonneg (16/(16 + 6*β^2))]

theorem tangente_produit (β : ℝ) (x y : X4) (h : Demi) :
    (∏ r : I, UnSpin.f (β^2 * ‖champ x y h r‖^2)) ≤
      exp (24*β^2 - g (6*β^2)/12) *
        exp (energie (coupleInitial (kTangente β) x y) Finset.univ h) := by
  let a := 6*β^2/8 - g (6*β^2)/384
  calc
    _ ≤ ∏ r : I, exp (a + 2*kTangente β * (‖champ x y h r‖^2 - 6)) := by
        apply Finset.prod_le_prod₀
        · exact fun _ _ => (UnSpin.f_pos (by positivity)).le
        · exact fun r _ => Real.le_exp_of_log_le
            (UnSpin.borne_tangente (sq_nonneg β) (sq_nonneg ‖champ x y h r‖))
    _ = _ := by
        rw [← Real.exp_sum, ← Real.exp_add, energie_damier, Finset.sum_add_distrib,
          ← Finset.mul_sum, Finset.sum_const]
        apply congrArg Real.exp
        simp only [Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, a]
        norm_num
        ring

theorem J_pivot (β : ℝ) (x y : X4) :
    J β x y ≤ exp (24*β^2 - g (6*β^2)/12) *
      ∫ h, exp (energie (coupleInitial (kTangente β) x y) Finset.univ h) ∂μ32 := by
  rw [damier_norme, ← integral_const_mul]
  apply integral_mono_of_nonneg
  · filter_upwards with h
    exact Finset.prod_nonneg fun _ _ => (UnSpin.f_pos (by positivity)).le
  · have hc : Continuous (fun h => exp (24*β^2 - g (6*β^2)/12) *
        exp (energie (coupleInitial (kTangente β) x y) Finset.univ h)) :=
      continuous_const.mul (regulier_initial _ x y).cont_energie.rexp
    exact hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  · filter_upwards with h
    exact tangente_produit β x y h

end DamierSU2.Pivot
end

/- Part PivotJonction -/
noncomputable section
namespace DamierSU2.Pivot
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar Limite4D
open AubeFlux TYAube AubeRang Real
open scoped RealInnerProductSpace
set_option autoImplicit false
set_option maxHeartbeats 1300000
local notation "I" => Fin 32
local notation "H" => Quaternion ℝ
open RotationCourte PrixDamier

lemma credit_symm (i j : I) :
    credit W Finset.univ i j = credit W Finset.univ j i := by
  unfold credit
  rw [PrixDamier.symm i j]
  congr 1
  apply Finset.sum_congr
  · ext p
    simp [and_comm]
  · intro p _
    exact mul_comm _ _

lemma credit_min {i j : I} (h : i < j) : poidsInitial kmax i j ≤ credit W Finset.univ i j := by
  have he : Finset.univ.filter (fun p => p < i ∧ p < j) = Finset.Iio i := by
    ext p
    simp only [Finset.mem_filter,Finset.mem_univ,true_and,Finset.mem_Iio]
    exact and_iff_left_of_imp (fun hp => hp.trans h)
  rw [credit, he, le_sub_iff_add_le]
  exact PrixDamier.pivot h

lemma credit_depart {k : ℝ} (hk : k ≤ kmax) {i j : I} (h : i ≠ j) :
    poidsInitial k i j ≤ credit W Finset.univ i j := by
  apply le_trans (show poidsInitial k i j ≤ poidsInitial kmax i j from
    mul_le_mul_of_nonneg_right hk (Nat.cast_nonneg _))
  rcases h.lt_or_gt with h|h
  · exact credit_min h
  · rw [credit_symm,poidsInitial_symm]
    exact credit_min h

lemma premier {k : ℝ} (hk : 0 ≤ k) (hm : k ≤ kmax) (x y : X4) :
    solvable (coupleInitial k x y) W Finset.univ := by
  intro i _ j _ hij v
  exact (coupleInitial_borne hk x y i j v).trans
    (mul_le_mul_of_nonneg_right (credit_depart hm hij) (norm_nonneg v))

theorem J_majorant {β : ℝ} (hb : 0 ≤ β) (ht : β ≤ 436/1000) (x y : X4) :
    J β x y ≤ exp (base β + 340/1000) := by
  obtain ⟨⟨h0,h1⟩,h2⟩ := PrixDamier.raccord hb ht
  have he := elimine PrixDamier.nonneg PrixDamier.symm
    (regulier_initial (kTangente β) x y) (premier h0 h1 x y)
  apply (J_pivot β x y).trans
  apply (mul_le_mul_of_nonneg_left he (exp_pos _).le).trans
  rw [← exp_add,exp_le_exp]
  simp only [depense,← Finset.mul_sum]
  unfold base
  linarith only [h2]

end DamierSU2.Pivot
end

/- Part RotationSpin -/

/-! Moments d'une somme déterministe après addition d'un spin de Haar indépendant. -/
noncomputable section
namespace DamierSU2
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
open Limite4D Limite4D.Cylindre NuitHaarTordu AubeFlux AubeRang NuitRectangles RotationCourte TYAube
set_option autoImplicit false
set_option maxHeartbeats 800000
set_option maxRecDepth 8192

private lemma norme_un (q : Gg) : Quaternion.normSq (q : Quaternion ℝ) = 1 := by
  rw [Quaternion.normSq_def']
  exact UnSpin.sphere q

private lemma deux_termes (S : Quaternion ℝ) (a b : Gg) :
    ∃ r : Gg, ∀ q : Gg, ‖S + (a*q*b : Gg).val‖^2 =
      (‖S‖^2+1) + 2*‖S‖*UnSpin.R (r*q) := by
  obtain ⟨u,hu⟩ := direction S
  refine ⟨b*(u⁻¹*a), fun q => ?_⟩
  have he : (S * star ((a*q*b : Gg) : Quaternion ℝ)).re =
      ‖S‖ * UnSpin.R (b * (u⁻¹*a) * q) := by
    calc
      _ = ((‖S‖ • (u : Quaternion ℝ)) * star ((a*q*b : Gg) : Quaternion ℝ)).re :=
        congrArg (fun z : Quaternion ℝ => (z * star ((a*q*b : Gg) : Quaternion ℝ)).re) hu
      _ = ‖S‖ * tr (u*(a*q*b)⁻¹) := by rw [smul_mul_assoc,Quaternion.re_smul]; rfl
      _ = ‖S‖ * tr (u⁻¹*(a*q*b)) := by rw [tr_pair,tr_sym]
      _ = ‖S‖ * tr (b*(u⁻¹*a)*q) := by
        rw [← mul_assoc u⁻¹ (a*q) b, tr_sym (u⁻¹*(a*q)) b]
        simp only [mul_assoc]
      _ = _ := rfl
  rw [pow_two, ← Quaternion.normSq_eq_norm_mul_self, Quaternion.normSq_add, norme_un,
    Quaternion.normSq_eq_norm_mul_self, he]
  ring

private lemma moyenne_affine (a b : ℝ) (r : Gg) :
    (∫ q, a + b*UnSpin.R (r*q) ∂haarSU2) = a ∧
    (∫ q, (a + b*UnSpin.R (r*q))^2 ∂haarSU2) = a^2 + b^2/4 := by
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  have hr : (∫ q, UnSpin.R q ∂haarSU2) = 0 := by
    simpa using UnSpin.moments_impairs 0
  have hs : (∫ q, UnSpin.R q ^ 2 ∂haarSU2) = 1/4 := by
    have := UnSpin.moments_pairs 1
    norm_num [UnSpin.moment, Nat.factorial] at this
    exact this
  have ir : Integrable UnSpin.R haarSU2 :=
    UnSpin.cR.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have is : Integrable (fun q => UnSpin.R q ^ 2) haarSU2 :=
    (UnSpin.cR.pow 2).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  rw [integral_mul_left_eq_self (fun q => a+b*UnSpin.R q) r,
    integral_mul_left_eq_self (fun q => (a+b*UnSpin.R q)^2) r]
  constructor
  · rw [integral_add (integrable_const _) (ir.const_mul b), integral_const_mul, hr,
      integral_const, probReal_univ, one_smul, mul_zero, add_zero]
  · have eq (z : ℝ) : (a+b*z)^2 = a^2 + (2*a*b)*z + b^2*z^2 := by ring
    have ih : Integrable (fun q => a^2 + (2*a*b)*UnSpin.R q) haarSU2 :=
      (integrable_const _).add (ir.const_mul _)
    simp_rw [eq]
    rw [integral_add ih (is.const_mul _), integral_add (integrable_const _) (ir.const_mul _),
      integral_const_mul,integral_const_mul,hr,hs,integral_const,probReal_univ,one_smul]
    ring

theorem ajout_spin (S : Quaternion ℝ) (a b : Gg) :
    (∫ q : Gg, ‖S + (a*q*b : Gg).val‖^2 ∂haarSU2) = ‖S‖^2 + 1 ∧
    (∫ q : Gg, ‖S + (a*q*b : Gg).val‖^4 ∂haarSU2) = ‖S‖^4 + 3*‖S‖^2 + 1 := by
  obtain ⟨r,hr⟩ := deux_termes S a b
  have hh := moyenne_affine (‖S‖^2+1) (2*‖S‖) r
  constructor
  · simp_rw [hr]
    exact hh.1
  · have h4 (z : ℝ) : z^4 = (z^2)^2 := by ring
    simp_rw [h4,hr,hh.2]
    ring

end DamierSU2
end

/- Part MomentsDamier -/

/-! Les moments sont locaux à une étoile. Aucune indépendance entre étoiles n'est utilisée. -/
noncomputable section
namespace DamierSU2
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
open Limite4D Limite4D.Cylindre NuitHaarTordu AubeFlux AubeRang NuitRectangles RotationCourte TYAube
set_option autoImplicit false
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

private def decale (v : Fin 32) (q : Gg) : Demi := fun t => if t = v then q else 1

private lemma decale_cont (v : Fin 32) : Continuous (decale v) := by
  apply continuous_pi
  intro t
  by_cases ht : t = v
  · simp only [decale, if_pos ht]
    exact continuous_id
  · simp only [decale, if_neg ht]
    exact continuous_const

private lemma moyenne_site (v : Fin 32) (f : Demi → ℝ) (hf : Continuous f) :
    (∫ h, f h ∂μ32) = ∫ h, ∫ q, f (decale v q * h) ∂haarSU2 ∂μ32 := by
  letI : haarSU2.IsHaarMeasure := by unfold haarSU2; infer_instance
  letI : μ32.IsMulLeftInvariant := by unfold μ32; infer_instance
  have hc : Continuous (fun p : Demi × Gg => f (decale v p.2 * p.1)) :=
    hf.comp (((decale_cont v).comp continuous_snd).mul continuous_fst)
  rw [swap μ32 haarSU2 (f:=fun h q => f (decale v q * h)) (compact_mb hc)]
  simp_rw [integral_mul_left_eq_self f _]
  rw [integral_const,probReal_univ,one_smul]

def partiel (x y : X4) (i : Fin 32) (s : Finset (Fin 6)) (h : Demi) : Quaternion ℝ :=
  ∑ e ∈ s, (etoile x y h i e : Quaternion ℝ)

lemma partiel_cont (x y : X4) (i : Fin 32) (s : Finset (Fin 6)) :
    Continuous (partiel x y i s) := by
  unfold partiel
  apply continuous_finsetSum
  intro e _
  have he : Continuous (fun h : Demi => etoile x y h i e) :=
    (continuous_const.mul (continuous_apply (voisine i e))).mul continuous_const
  exact continuous_subtype_val.comp he

lemma champ_continu (x y : X4) (i : Fin 32) :
    Continuous (fun h => champ x y h i) :=
  partiel_cont x y i Finset.univ

private lemma partiel_insert (x y : X4) (i : Fin 32) (s : Finset (Fin 6)) (d : Fin 6)
    (hd : d ∉ s) (h : Demi) (q : Gg) :
    partiel x y i (insert d s) (decale (voisine i d) q * h) =
      partiel x y i s h +
        (gauche x i d * q * (h (voisine i d) * droite y i d) : Gg).val := by
  have hs : partiel x y i s (decale (voisine i d) q * h) = partiel x y i s h := by
    unfold partiel
    apply Finset.sum_congr rfl
    intro e he
    have hne : voisine i e ≠ voisine i d := fun h =>
      hd ((voisine_injective i h) ▸ he)
    simp only [etoile, Pi.mul_apply, decale, if_neg hne, one_mul]
  unfold partiel at hs ⊢
  rw [Finset.sum_insert hd, hs, add_comm]
  simp only [etoile,Pi.mul_apply,decale,if_true,mul_assoc]

private lemma ajout_deux (S : Quaternion ℝ) (a b : Gg) :
    (∫ q : Gg, ‖S + (a*q*b : Gg).val‖^2 ∂haarSU2) = ‖S‖^2 + 1 :=
  (ajout_spin S a b).1

private lemma ajout_quatre (S : Quaternion ℝ) (a b : Gg) :
    (∫ q : Gg, ‖S + (a*q*b : Gg).val‖^4 ∂haarSU2) = ‖S‖^4 + 3*‖S‖^2 + 1 :=
  (ajout_spin S a b).2

theorem moments_partiels (x y : X4) (i : Fin 32) (s : Finset (Fin 6)) :
    (∫ h, ‖partiel x y i s h‖^2 ∂μ32) = (s.card : ℝ) ∧
    (∫ h, ‖partiel x y i s h‖^4 ∂μ32) = (s.card : ℝ) * (3*(s.card : ℝ)-1)/2 := by
  induction s using Finset.induction_on with
  | empty => simp [partiel]
  | @insert d s hd ih =>
    have hc (n : ℕ) : Continuous (fun h => ‖partiel x y i (insert d s) h‖^n) :=
      (partiel_cont x y i (insert d s)).norm.pow n
    have it (n : ℕ) : Integrable (fun h => ‖partiel x y i s h‖^n) μ32 :=
      ((partiel_cont x y i s).norm.pow n).integrable_of_hasCompactSupport
        (HasCompactSupport.of_compactSpace _)
    rw [Finset.card_insert_of_notMem hd, Nat.cast_add, Nat.cast_one]
    constructor
    · rw [moyenne_site (voisine i d) _ (hc 2)]
      simp_rw [partiel_insert x y i s d hd, ajout_deux]
      rw [integral_add (it 2) (integrable_const _), ih.1, integral_const,probReal_univ,one_smul]
    · have ii : Integrable (fun h => ‖partiel x y i s h‖^4 + 3*‖partiel x y i s h‖^2) μ32 :=
        (it 4).add ((it 2).const_mul 3)
      rw [moyenne_site (voisine i d) _ (hc 4)]
      simp_rw [partiel_insert x y i s d hd, ajout_quatre]
      rw [integral_add ii (integrable_const _), integral_add (it 4) ((it 2).const_mul 3),
        integral_const_mul, ih.1, ih.2, integral_const,probReal_univ,one_smul]
      ring

theorem moment_champ_deux (x y : X4) (i : Fin 32) :
    (∫ h, ‖champ x y h i‖ ^ 2 ∂μ32) = 6 := by
  simpa only [Finset.card_univ,Fintype.card_fin,Nat.cast_ofNat] using!
    (moments_partiels x y i Finset.univ).1

theorem moment_champ_quatre (x y : X4) (i : Fin 32) :
    (∫ h, ‖champ x y h i‖ ^ 4 ∂μ32) = 51 := by
  have he := (moments_partiels x y i Finset.univ).2
  norm_num at he
  exact he

end DamierSU2
end

/- Part JensenDamier -/

/-! Minoration du vrai noyau J par Jensen sur les 32 spins communs. -/
noncomputable section
namespace DamierSU2
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau
open Limite4D Limite4D.Cylindre NuitHaarTordu AubeFlux AubeRang NuitRectangles RotationCourte TYAube
set_option autoImplicit false
set_option maxHeartbeats 850000
set_option maxRecDepth 8192

theorem continu_un_spin : Continuous UnSpin.f := by
  let F (z : ℝ) (q : Gg) := Real.exp (Real.sqrt z * UnSpin.R q)
  have hc : Continuous (Function.uncurry F) :=
    ((Real.continuous_sqrt.comp continuous_fst).mul (UnSpin.cR.comp continuous_snd)).rexp
  change Continuous (fun z => ∫ q, F z q ∂haarSU2)
  simpa only [Measure.restrict_univ] using
    (continuous_parametric_integral_of_continuous (μ := haarSU2) hc (isCompact_univ (X := Gg)))

theorem produit_continu (β : ℝ) (x y : X4) :
    Continuous (fun h => ∏ i : Fin 32, UnSpin.f (β^2 * ‖champ x y h i‖^2)) := by
  apply continuous_finsetProd
  intro i _
  exact continu_un_spin.comp (continuous_const.mul ((champ_continu x y i).norm.pow 2))

def minoreSite (β : ℝ) (x y : X4) (i : Fin 32) (h : Demi) : ℝ :=
  (β^2/8) * ‖champ x y h i‖^2 - (β^4/384) * ‖champ x y h i‖^4

lemma minoreSite_cont (β : ℝ) (x y : X4) (i : Fin 32) : Continuous (minoreSite β x y i) :=
  (continuous_const.mul ((champ_continu x y i).norm.pow 2)).sub
    (continuous_const.mul ((champ_continu x y i).norm.pow 4))

lemma minoreSite_moyenne (β : ℝ) (x y : X4) (i : Fin 32) :
    (∫ h, minoreSite β x y i h ∂μ32) = (β^2/8) * 6 - (β^4/384) * 51 := by
  have it (n : ℕ) : Integrable (fun h => ‖champ x y h i‖^n) μ32 :=
    ((champ_continu x y i).norm.pow n).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  unfold minoreSite
  rw [integral_sub ((it 2).const_mul _) ((it 4).const_mul _),
    integral_const_mul, integral_const_mul, moment_champ_deux, moment_champ_quatre]

theorem integrale_minore (β : ℝ) (x y : X4) :
    (∫ h, ∑ i : Fin 32, minoreSite β x y i h ∂μ32) = base β := by
  have it (i : Fin 32) : Integrable (minoreSite β x y i) μ32 :=
    (minoreSite_cont β x y i).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  rw [integral_finsetSum _ (fun i _ => it i)]
  simp only [minoreSite_moyenne, Finset.sum_const,Finset.card_univ,Fintype.card_fin,nsmul_eq_mul]
  unfold base
  push_cast
  ring

theorem minore_produit (β : ℝ) (x y : X4) :
    Real.exp (base β) ≤ ∫ h, ∏ i : Fin 32, UnSpin.f (β^2 * ‖champ x y h i‖^2) ∂μ32 := by
  let s (h : Demi) := ∑ i : Fin 32, minoreSite β x y i h
  have hs : Continuous s := continuous_finsetSum _ (fun i _ => minoreSite_cont β x y i)
  have int {f : Demi → ℝ} (hf : Continuous f) : Integrable f μ32 :=
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hj : Real.exp (∫ h, s h ∂μ32) ≤ ∫ h, Real.exp (s h) ∂μ32 :=
    convexOn_exp.map_integral_le Real.continuous_exp.continuousOn isClosed_univ
      (ae_of_all _ (fun _ => Set.mem_univ _)) (int hs) (int (Real.continuous_exp.comp hs))
  rw [← integrale_minore β x y]
  refine hj.trans (integral_mono (int hs.rexp) (int (produit_continu β x y)) ?_)
  intro h
  dsimp only [s]
  rw [Real.exp_sum]
  refine Finset.prod_le_prod₀ (fun _ _ => (Real.exp_pos _).le) ?_
  intro i _
  have hx : 0 ≤ β^2 * ‖champ x y h i‖^2 := by positivity
  refine le_trans ?_ (UnSpin.borne_exp hx).1
  apply Real.exp_le_exp.mpr
  unfold minoreSite
  exact le_of_eq (by ring)

theorem damier_bas (β : ℝ) (x y : X4) :
    Real.exp (base β) ≤ J β x y := by
  rw [damier_norme]
  exact minore_produit β x y

theorem damier_log_bas (β : ℝ) (x y : X4) :
    base β ≤ Real.log (J β x y) :=
  (Real.le_log_iff_exp_le (zero_lt_one.trans_le (moyenne_basse β x y))).mpr (damier_bas β x y)

theorem temoin_quatre (x y : X4) (i : Fin 32) :
    (∫ h, ‖champ x y h i‖ ^ 4 ∂μ32) ≠ (∫ h, ‖champ x y h i‖ ^ 2 ∂μ32)^2 := by
  rw [moment_champ_quatre, moment_champ_deux]
  norm_num

end DamierSU2
end

/- Part Damier436 -/

/-! # Statement without a hypothesis on a box, for 0 ≤ β ≤ 0.436

For every β in this interval the bounds `Enveloppe` on the slice 4³ are proved, hence the test on one box with s = 1, hence parts (a), (b) and (c) with s = 1. No
measurement and no external computation is used. The lattice spacing is fixed. This is a strong-coupling range, already covered on paper, and results of the same
kind hold at strong coupling for U(1); see `RELATED.md`. -/
noncomputable section
namespace DamierSU2
open MeasureTheory BoiteWilson ChaineHaar ChaineHaar.Haar ChaineHaar.Noyau NuitHaarTordu Limite4D Limite4D.Rectangle
open AxeEntier NuitRectangles Real RotationCourte AubeFlux AubeRang Limite4D.Cylindre
set_option autoImplicit false
set_option maxHeartbeats 1300000

theorem enveloppe_436 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 436/1000) :
    Enveloppe β :=
  fun x y => ⟨damier_bas β x y, Pivot.J_majorant hb hu x y⟩

theorem profil_436 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 436/1000) :
    ∃ r, AxeEntier.Profil (FHaar β 4 4 4) r ∧ r 2 ≤ 292/10000 := by
  apply profil hb (exp_pos (base β))
  intro x y
  obtain ⟨h0,h1⟩ := enveloppe_436 hb hu x y
  exact ⟨h0,h1.trans (by rw [exp_add]; exact mul_le_mul_of_nonneg_left exp_340 (exp_pos _).le)⟩

/- NOTE. The test on one box holds with s = 1 for every 0 ≤ β ≤ 0.436. -/
theorem cible_436 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 436/1000) :
    CibleMultiple (FHaar β) 1 := by
  obtain ⟨_,hp,hr⟩ := profil_436 hb hu
  exact cible_reste hb hp hr

/- NOTE. Both alternatives of the test hold: Q_4(6³) ≤ 0.019777 and Q_4(8³) ≤ 0.062612. -/
theorem amorce_436 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 436/1000) :
    2 * FHaar β 6 6 6 4 - FHaar β 6 6 6 8 ≤ 19777/1000000 ∧
    2 * FHaar β 8 8 8 4 - FHaar β 8 8 8 8 ≤ 62612/1000000 := by
  obtain ⟨_,hp,hr⟩ := profil_436 hb hu
  obtain ⟨_,H⟩ := boite_entiere β hb
  exact deux_sorties H (prix_reste hp hr)

/- STATEMENT WITHOUT A HYPOTHESIS ON A BOX, PART (c): area law. For 0 ≤ β ≤ 0.436 and all integers R, T ≥ 1, the mean value of the R × T Wilson loop has a limit ν
along periodic boxes, and 0 ≤ ν ≤ exp(−3RT/1400²). The constant 3/1400² ≈ 1.5 · 10⁻⁶ is very small. -/
theorem aire_436 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 436/1000)
    (R T : ℕ) (hR : 1 ≤ R) (hT : 1 ≤ T) :
    ∃ ν : ℝ, Converge (Wilson β R T) ν ∧ 0 ≤ ν ∧
      ν ≤ exp (-(3/(1400:ℝ)^2) * R * T) := by
  obtain ⟨_,hp,hr⟩ := profil_436 hb hu
  exact aire_courte hb (prix_reste hp hr) R T hR hT

/- STATEMENT WITHOUT A HYPOTHESIS ON A BOX, PART (a): gap on each slice. For 0 ≤ β ≤ 0.436, on every periodic slice with sides ≥ 260, the transfer operator
restricted to the orthogonal complement of its leading eigenfunction has norm at most exp(−0.005526 − 8.1/L) times its full norm (L the longest side). -/
theorem transfert_436 {β : ℝ} (hb : 0 ≤ β) (hu : β ≤ 436/1000)
    (U V W : ℕ) (hU : 260 ≤ U) (hV : 260 ≤ V) (hW : 260 ≤ W) :
    Rectangles.SortieR β U V W 1
      (exp (-(5526/1000000) - (81/10)/((max U (max V W) : ℕ) : ℝ))) := by
  simpa only [Nat.cast_one,div_one] using
    RaccordHaar.vers_transfert β hb le_rfl (cible_436 hb hu) U V W hU hV hW

/- STATEMENT WITHOUT A HYPOTHESIS ON A BOX, PART (b): one limit. For 0 ≤ β ≤ 0.436, the mean value of every bounded measurable function of the links of a fixed cube
has one limit when the four sides of the periodic box tend to infinity in any way, with the explicit error `borne 1 d M m`. -/
theorem locale_436 {I : Type*} {d : ℕ} {β M : ℝ} {F : (I → Gg) → ℝ}
    (hb : 0 ≤ β) (hu : β ≤ 436/1000) (S : Support I d)
    (hF : Measurable F) (hM : ∀ u, |F u| ≤ M) :
    ∃ ν : ℝ, Converge (moyenneLocale β S F) ν ∧ ∀ n₁ n₂ n₃ n₄ m : ℕ,
      max 260 (2*d+1) ≤ m → m ≤ n₁ → m ≤ n₂ → m ≤ n₃ → m ≤ n₄ →
      |moyenneLocale β S F n₁ n₂ n₃ n₄ - ν| ≤ borne 1 d M m :=
  limite_periodique_liens β hb le_rfl (cible_436 hb hu) S hF hM

end DamierSU2
end

end D4
