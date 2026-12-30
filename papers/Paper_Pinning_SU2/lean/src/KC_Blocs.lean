import KC_Paire2
import KP_Epingle
import KC_Jensen

/-! # Blocks with interior loops: the abstract form of Theorem `blocks` of the pinning note

`T` = links of the walls, `h : T → SU(2)` with product Haar measure. The background is a choice
of the constants `K`; `K = 1` is the flat one. There are three finite families of factors:
plaquettes of the walls (`E`), integrated links alone in their plaquettes (`I`), and pairs of
integrated links with a common plaquette (`J`).

In the article's geometry: in a box `∏[0, n_μ]` with boundary field `ω` and wall field `B`
satisfying (H1) and (H2) of the note, after the substitution `U = h K` every plaquette with an
interior site has a word conjugate to `H_p(h, u) K_p`, so the Wilson weight has this form. That
geometric step is on paper. -/

open MeasureTheory Real Filter Topology Finset

namespace YM.Mur

open YM.MK (G Q haarG Lam zz)

variable {T : Type*} [Fintype T]

/-- A word map: continuous, trivial at the flat configuration, equivariant under conjugation. -/
structure WordMap (w : (T → G) → G) : Prop where
  cont : Continuous w
  one : w 1 = 1
  conj : ∀ (r : G) (h : T → G), w (fun t => r * h t * r⁻¹) = r * w h * r⁻¹

lemma WordMap.const_one : WordMap (fun _ : T → G => (1 : G)) :=
  ⟨continuous_const, rfl, fun r h => by group⟩

lemma WordMap.proj (t : T) : WordMap (fun h : T → G => h t) :=
  ⟨continuous_apply t, rfl, fun _ _ => rfl⟩

lemma WordMap.mul {v w : (T → G) → G} (hv : WordMap v) (hw : WordMap w) :
    WordMap (fun h => v h * w h) :=
  ⟨hv.cont.mul hw.cont, by rw [hv.one, hw.one, one_mul],
    fun r h => by rw [hv.conj, hw.conj]; group⟩

lemma WordMap.inv {w : (T → G) → G} (hw : WordMap w) : WordMap (fun h => (w h)⁻¹) :=
  ⟨hw.cont.inv, by rw [hw.one, inv_one], fun r h => by rw [hw.conj]; group⟩

noncomputable abbrev μT (T : Type*) [Fintype T] : Measure (T → G) := Measure.pi fun _ => haarG

/-! ### Plaquettes of the walls -/

/-- `c Re(w(h) K)`. -/
noncomputable def Ledge (c : ℝ) (w : (T → G) → G) (K : G) (h : T → G) : ℝ :=
  c * ((w h * K : G) : Q).re

lemma cont_re_G {α : Type*} [TopologicalSpace α] {f : α → G} (cf : Continuous f) :
    Continuous (fun a => (f a : Q).re) :=
  Quaternion.continuous_re.comp (continuous_subtype_val.comp cf)

lemma edge_factor {c : ℝ} (hc : 0 ≤ c) {w : (T → G) → G} (hw : WordMap w) (K : G)
    (h : T → G) :
    Ledge c w 1 h + Ledge c w K 1 - Ledge c w 1 1
      ≤ ∫ r : G, Ledge c w K (fun t => r * h t * r⁻¹) ∂haarG := by
  have re1 : ∀ x : G, (x : Q).re ≤ 1 := fun x => YM.MK.reG_le_one x
  have e : ∫ r : G, Ledge c w K (fun t => r * h t * r⁻¹) ∂haarG
      = c * ((w h : Q).re * (K : Q).re) := by
    unfold Ledge
    rw [integral_const_mul]
    congr 1
    have p : ∀ r : G, ((w (fun t => r * h t * r⁻¹) * K : G) : Q).re
        = (((r : Q) * (w h : Q) * star (r : Q)) * (K : Q)).re := by
      intro r
      rw [hw.conj, ← YM.MK.ci]; rfl
    simp only [p]
    exact YM.MK.integral_conj_mul_re _ _
  rw [e]
  unfold Ledge
  rw [hw.one]
  have a : ((w h * 1 : G) : Q).re = (w h : Q).re := by rw [mul_one]
  have b : ((1 * K : G) : Q).re = (K : Q).re := by rw [one_mul]
  have d : ((1 * 1 : G) : Q).re = 1 := by rw [one_mul]; rfl
  rw [a, b, d, ← mul_add, ← mul_sub]
  refine mul_le_mul_of_nonneg_left ?_ hc
  nlinarith [re1 (w h), re1 K]

/-! ### An integrated link alone -/

variable {Rho : Type*} [Fintype Rho]

/-- `log ∫ du exp(Σ_ρ b_ρ Re(u w'_ρ(h) K_ρ w_ρ(h)⁻¹))`. -/
noncomputable def Lsingle (b : Rho → ℝ) (w w' : Rho → (T → G) → G) (K : Rho → G)
    (h : T → G) : ℝ :=
  Real.log (∫ u : G, Real.exp (∑ ρ, b ρ * ((u * w' ρ h * K ρ * (w ρ h)⁻¹ : G) : Q).re) ∂haarG)

lemma comm_re (x y : Q) : (x * y).re = (y * x).re := by
  simp [Quaternion.re_mul]; ring

lemma sum_re (b : Rho → ℝ) (x : Q) (v : Rho → Q) :
    (x * ∑ ρ, b ρ • v ρ).re = ∑ ρ, b ρ * (x * v ρ).re := by
  have h := map_sum (YM.MK.alL 1) (fun ρ => x * (b ρ • v ρ)) univ
  simp only [YM.MK.coe_alL, YM.MK.al_one] at h
  rw [mul_sum, h]
  exact sum_congr rfl fun ρ _ => by rw [mul_smul_comm, Quaternion.re_smul, smul_eq_mul]

lemma log_int (q : Q) : Real.log (∫ u : G, Real.exp ((u : Q) * q).re ∂haarG) = Lam ‖q‖ := by
  rw [YM.MK.integral_exp_mul_re]; rfl

lemma Lsingle_norm (b : Rho → ℝ) (w w' : Rho → (T → G) → G) (K : Rho → G) (h : T → G) :
    Lsingle b w w' K h = Lam ‖∑ ρ, b ρ • ((w' ρ h * K ρ * (w ρ h)⁻¹ : G) : Q)‖ := by
  unfold Lsingle
  rw [← log_int]
  congr 1
  refine integral_congr_ae (Eventually.of_forall fun u => ?_)
  show Real.exp _ = Real.exp _
  congr 1
  rw [sum_re]
  refine sum_congr rfl fun ρ _ => ?_
  rw [show u * w' ρ h * K ρ * (w ρ h)⁻¹ = u * (w' ρ h * K ρ * (w ρ h)⁻¹) by group]
  rfl

lemma single_factor {b : Rho → ℝ} (hb : ∀ ρ, 0 ≤ b ρ) {w w' : Rho → (T → G) → G}
    (hw : ∀ ρ, WordMap (w ρ)) (hw' : ∀ ρ, WordMap (w' ρ)) (K : Rho → G) {c : ℝ} (hc : 0 ≤ c)
    (hreal : ∑ ρ, b ρ • (K ρ : Q) = (c : Q)) (h : T → G) :
    Lsingle b w w' 1 h + Lsingle b w w' K 1 - Lsingle b w w' 1 1
      ≤ ∫ r : G, Lsingle b w w' K (fun t => r * h t * r⁻¹) ∂haarG := by
  set β := ∑ ρ, b ρ with hβ
  have β0 : 0 ≤ β := sum_nonneg fun ρ _ => hb ρ
  set q : Rho → Q := fun ρ => ((w' ρ h * (w ρ h)⁻¹ : G) : Q) with hq
  set κ : Rho → ℝ := fun ρ => (K ρ : Q).re with hκ
  have nq : ∀ ρ, ‖q ρ‖ = 1 := fun ρ => YM.MK.norm_coe _
  have cκ : c = ∑ ρ, b ρ * κ ρ := by
    have h1 := congrArg (fun x : Q => (YM.MK.alL 1) x) hreal
    simp only [map_sum, map_smul, YM.MK.coe_alL, YM.MK.al_one, smul_eq_mul,
      Quaternion.re_coe] at h1
    exact h1.symm
  set a := ‖∑ ρ, b ρ • q ρ‖ with ha
  have aβ : a ≤ β := by
    refine (norm_sum_le _ _).trans (sum_le_sum fun ρ _ => ?_)
    rw [norm_smul, nq, mul_one, Real.norm_eq_abs, abs_of_nonneg (hb ρ)]
  have cβ : c ≤ β := by
    rw [cκ]
    exact sum_le_sum fun ρ _ => mul_le_of_le_one_right (hb ρ) (YM.MK.reG_le_one _)
  -- the values at the three corners
  have v1 : Lsingle b w w' 1 h = Lam a := by
    rw [Lsingle_norm]
    congr 1
    rw [ha]
    congr 1
    refine sum_congr rfl fun ρ _ => ?_
    simp only [hq, Pi.one_apply, mul_one]
  have v2 : Lsingle b w w' K 1 = Lam c := by
    rw [Lsingle_norm]
    have : ∑ ρ, b ρ • ((w' ρ 1 * K ρ * (w ρ 1)⁻¹ : G) : Q) = (c : Q) := by
      rw [← hreal]
      refine sum_congr rfl fun ρ _ => ?_
      rw [(hw ρ).one, (hw' ρ).one, one_mul, inv_one, mul_one]
    rw [this, Quaternion.norm_coe, Real.norm_eq_abs, abs_of_nonneg hc]
  have v3 : Lsingle b w w' 1 1 = Lam β := by
    rw [Lsingle_norm]
    have : ∑ ρ, b ρ • ((w' ρ 1 * (1 : Rho → G) ρ * (w ρ 1)⁻¹ : G) : Q) = ((β : ℝ) : Q) := by
      have t : ∀ ρ, ((w' ρ 1 * (1 : Rho → G) ρ * (w ρ 1)⁻¹ : G) : Q) = 1 := by
        intro ρ
        rw [(hw ρ).one, (hw' ρ).one, Pi.one_apply, inv_one, mul_one, mul_one]; rfl
      simp only [t]
      rw [← sum_smul, ← hβ, ← Quaternion.coe_mul_eq_smul, mul_one]
    rw [this, Quaternion.norm_coe, Real.norm_eq_abs, abs_of_nonneg β0]
  -- Jensen
  set f := fun (r u : G) => ∑ ρ, b ρ *
    ((((w ρ h)⁻¹ * u * w' ρ h : G) * (r⁻¹ * K ρ * r : G) : G) : Q).re with hf
  have cf : Continuous (Function.uncurry f) := by
    refine continuous_finset_sum _ fun ρ _ => continuous_const.mul (cont_re_G ?_)
    exact ((continuous_const.mul continuous_snd).mul continuous_const).mul
      (((@ContinuousInv.continuous_inv G _ _ _).comp continuous_fst |>.mul
        continuous_const).mul continuous_fst)
  have J := YM.MK.gibbs_J1 haarG haarG f cf
  have per : ∀ r : G, Lsingle b w w' K (fun t => r * h t * r⁻¹)
      = Real.log (∫ u, Real.exp (f r u) ∂haarG) := by
    intro r
    unfold Lsingle
    congr 1
    have mpc : MeasurePreserving (fun u : G => r * u * r⁻¹) haarG haarG :=
      (measurePreserving_mul_right haarG r⁻¹).comp (measurePreserving_mul_left haarG r)
    have emb : MeasurableEmbedding (fun u : G => r * u * r⁻¹) :=
      ((MeasurableEquiv.mulLeft r).trans (MeasurableEquiv.mulRight r⁻¹)).measurableEmbedding
    rw [← mpc.integral_comp emb]
    refine integral_congr_ae (Eventually.of_forall fun u => ?_)
    show Real.exp _ = Real.exp _
    congr 1
    refine sum_congr rfl fun ρ _ => ?_
    have g : r * u * r⁻¹ * w' ρ (fun t => r * h t * r⁻¹) * K ρ
          * (w ρ (fun t => r * h t * r⁻¹))⁻¹
        = r * (u * w' ρ h * (r⁻¹ * K ρ * r) * (w ρ h)⁻¹) * r⁻¹ := by
      rw [(hw ρ).conj, (hw' ρ).conj]; group
    have cre : ∀ x : G, ((r * x * r⁻¹ : G) : Q).re = (x : Q).re := by
      intro x
      have : ((r * x * r⁻¹ : G) : Q) = (r : Q) * (x : Q) * star (r : Q) := by
        rw [← YM.MK.ci]; rfl
      rw [this, YM.MK.conj_re]
    rw [g, cre]
    congr 1
    show (((u : Q) * (w' ρ h : Q) * ((r⁻¹ * K ρ * r : G) : Q)) * (((w ρ h)⁻¹ : G) : Q)).re
      = (((((w ρ h)⁻¹ : G) : Q) * (u : Q) * (w' ρ h : Q)) * ((r⁻¹ * K ρ * r : G) : Q)).re
    rw [comm_re]
    simp only [mul_assoc]
  have one_at : ∀ (u : G) ρ, ∫ r : G,
      ((((w ρ h)⁻¹ * u * w' ρ h : G) * (r⁻¹ * K ρ * r : G) : G) : Q).re ∂haarG
      = κ ρ * ((u : Q) * q ρ).re := by
    intro u ρ
    set x : G := (w ρ h)⁻¹ * u * w' ρ h with hx
    have s : ∫ r : G, ((x * (r⁻¹ * K ρ * r) : G) : Q).re ∂haarG
        = ∫ r : G, (((r : Q) * (K ρ : Q) * star (r : Q)) * (x : Q)).re ∂haarG := by
      rw [← integral_inv_eq_self (fun r : G =>
        (((r : Q) * (K ρ : Q) * star (r : Q)) * (x : Q)).re) haarG]
      refine integral_congr_ae (Eventually.of_forall fun r => ?_)
      have e1 : ((r⁻¹ * K ρ * r : G) : Q) = ((r⁻¹ : G) : Q) * (K ρ : Q) * (r : Q) := rfl
      have e2 : star ((r⁻¹ : G) : Q) = (r : Q) := by rw [YM.MK.ci, star_star]
      show ((x : Q) * ((r⁻¹ * K ρ * r : G) : Q)).re
        = ((((r⁻¹ : G) : Q) * (K ρ : Q) * star ((r⁻¹ : G) : Q)) * (x : Q)).re
      rw [e1, e2, comm_re]
    rw [s, YM.MK.integral_conj_mul_re]
    congr 1
    have e1 : (x : Q) = (((w ρ h)⁻¹ : G) : Q) * ((u : Q) * (w' ρ h : Q)) := by
      rw [hx, mul_assoc]; rfl
    rw [e1, comm_re, mul_assoc]
    rfl
  have avg : ∀ u : G, ∫ r, f r u ∂haarG = ((u : Q) * ∑ ρ, b ρ • (κ ρ • q ρ)).re := by
    intro u
    have i : ∀ ρ, Integrable (fun r : G => b ρ *
        ((((w ρ h)⁻¹ * u * w' ρ h : G) * (r⁻¹ * K ρ * r : G) : G) : Q).re) haarG := fun ρ =>
      integrable_cont haarG (continuous_const.mul (cont_re_G (continuous_const.mul
        (((@ContinuousInv.continuous_inv G _ _ _).mul continuous_const).mul continuous_id))))
    simp only [hf]
    rw [integral_finset_sum _ (fun ρ _ => i ρ), sum_re]
    refine sum_congr rfl fun ρ _ => ?_
    rw [integral_const_mul, one_at, mul_smul_comm, Quaternion.re_smul, smul_eq_mul]
  set z := ∑ ρ, b ρ • (κ ρ • q ρ) with hz
  have J' : Lam ‖z‖ ≤ ∫ r : G, Lsingle b w w' K (fun t => r * h t * r⁻¹) ∂haarG := by
    simp only [avg] at J
    rw [log_int] at J
    simp only [per]
    exact J
  -- the elementary inequality
  have low : a + c - β ≤ ‖z‖ := by
    obtain ⟨v, hv⟩ := YM.MK.exists_left_align (∑ ρ, b ρ • q ρ)
    have αa : ∑ ρ, b ρ * ((v : Q) * q ρ).re = a := by
      rw [← sum_re, hv, Quaternion.re_coe]
    have zr : ((v : Q) * z).re = ∑ ρ, b ρ * (κ ρ * ((v : Q) * q ρ).re) := by
      rw [hz, sum_re]
      exact sum_congr rfl fun ρ _ => by rw [mul_smul_comm, Quaternion.re_smul, smul_eq_mul]
    have le : a + c - β ≤ ((v : Q) * z).re := by
      rw [zr, ← αa, cκ, hβ, ← sum_add_distrib, ← sum_sub_distrib]
      refine sum_le_sum fun ρ _ => ?_
      have k1 : κ ρ ≤ 1 := YM.MK.reG_le_one (K ρ)
      have a1 : ((v : Q) * q ρ).re ≤ 1 := by
        refine (YM.MK.re_le_norm' _).trans_eq ?_
        rw [norm_mul, YM.MK.norm_coe, nq, one_mul]
      have p := mul_nonneg (hb ρ) (mul_nonneg (sub_nonneg.2 k1) (sub_nonneg.2 a1))
      nlinarith
    refine le.trans ((YM.MK.re_le_norm' _).trans_eq ?_)
    rw [norm_mul, YM.MK.norm_coe, one_mul]
  have m : Lam (max 0 (a + c - β)) ≤ Lam ‖z‖ :=
    YM.MK.Lam_mono (le_max_left _ _) (max_le (norm_nonneg _) low)
  have cmp := YM.MK.Lam_comparison (norm_nonneg (∑ ρ, b ρ • q ρ)) hc aβ cβ
  rw [← ha] at cmp
  rw [v1, v2, v3]
  linarith

/-! ### A pair of integrated links with a common plaquette -/

/-- The factor of a pair: links `a = 0, 1` with plaquettes `ρ`, common plaquette
`Re(u₁ v'(h) u₂⁻¹ v(h)⁻¹)`. -/
noncomputable def Lpair (b : Fin 2 → Rho → ℝ) (e : ℝ) (w w' : Fin 2 → Rho → (T → G) → G)
    (v v' : (T → G) → G) (K : Fin 2 → Rho → G) (h : T → G) : ℝ :=
  Real.log (∫ u : Fin 2 → G, Real.exp (
    (∑ a, ∑ ρ, b a ρ * ((u a * w' a ρ h * K a ρ * (w a ρ h)⁻¹ : G) : Q).re)
    + e * ((u 0 * v' h * (u 1)⁻¹ * (v h)⁻¹ : G) : Q).re) ∂μ2)

/-- The substitution `u₂ ↦ v⁻¹ u₂ v'` removes the words of the common plaquette. -/
lemma Lpair_eq (b : Fin 2 → Rho → ℝ) (e : ℝ) (w w' : Fin 2 → Rho → (T → G) → G)
    (v v' : (T → G) → G) (K : Fin 2 → Rho → G) (h : T → G) :
    Lpair b e w w' v v' K h
      = -Fpair b e (fun a ρ => ![w 0 ρ h, v h * w 1 ρ h] a)
          (fun a ρ => ![w' 0 ρ h, v' h * w' 1 ρ h] a) K := by
  unfold Lpair Fpair
  rw [neg_neg]
  congr 1
  set c : Fin 2 → G → G := fun a x => ![x, (v h)⁻¹ * x * v' h] a with hc
  have mpc : ∀ a, MeasurePreserving (c a) haarG haarG := by
    intro a
    fin_cases a
    · exact MeasurePreserving.id haarG
    · exact (measurePreserving_mul_right haarG (v' h)).comp
        (measurePreserving_mul_left haarG (v h)⁻¹)
  have mp : MeasurePreserving (fun (u : Fin 2 → G) a => c a (u a)) μ2 μ2 :=
    measurePreserving_pi _ _ mpc
  have emb : MeasurableEmbedding (fun (u : Fin 2 → G) a => c a (u a)) := by
    let E : Fin 2 → (G ≃ᵐ G) := ![MeasurableEquiv.refl G,
      (MeasurableEquiv.mulLeft (v h)⁻¹).trans (MeasurableEquiv.mulRight (v' h))]
    have : (fun (u : Fin 2 → G) a => c a (u a)) = MeasurableEquiv.piCongrRight E := by
      funext u a
      fin_cases a <;> rfl
    rw [this]
    exact (MeasurableEquiv.piCongrRight E).measurableEmbedding
  rw [← mp.integral_comp emb]
  refine integral_congr_ae (Eventually.of_forall fun u => ?_)
  show Real.exp _ = Real.exp _
  have c0 : c 0 (u 0) = u 0 := rfl
  have c1 : c 1 (u 1) = (v h)⁻¹ * u 1 * v' h := rfl
  have common : c 0 (u 0) * v' h * (c 1 (u 1))⁻¹ * (v h)⁻¹ = u 0 * (u 1)⁻¹ := by
    rw [c0, c1]; group
  have second : ∀ ρ, ((c 1 (u 1) * w' 1 ρ h * K 1 ρ * (w 1 ρ h)⁻¹ : G) : Q).re
      = ((u 1 * (v' h * w' 1 ρ h) * K 1 ρ * (v h * w 1 ρ h)⁻¹ : G) : Q).re := by
    intro ρ
    have g : c 1 (u 1) * w' 1 ρ h * K 1 ρ * (w 1 ρ h)⁻¹
        = (v h)⁻¹ * (u 1 * v' h * w' 1 ρ h * K 1 ρ * (w 1 ρ h)⁻¹) := by rw [c1]; group
    have g' : u 1 * (v' h * w' 1 ρ h) * K 1 ρ * (v h * w 1 ρ h)⁻¹
        = (u 1 * v' h * w' 1 ρ h * K 1 ρ * (w 1 ρ h)⁻¹) * (v h)⁻¹ := by group
    rw [g, g']
    exact comm_re _ _
  have first : ∀ ρ, ((c 0 (u 0) * w' 0 ρ h * K 0 ρ * (w 0 ρ h)⁻¹ : G) : Q).re
      = ((u 0 * w' 0 ρ h * K 0 ρ * (w 0 ρ h)⁻¹ : G) : Q).re := fun ρ => rfl
  rw [common]
  congr 1
  simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, first, second]

lemma pair_factor {b : Fin 2 → Rho → ℝ} (hb : ∀ a ρ, 0 ≤ b a ρ) {e : ℝ} (he : 0 ≤ e)
    {w w' : Fin 2 → Rho → (T → G) → G} {v v' : (T → G) → G}
    (hw : ∀ a ρ, WordMap (w a ρ)) (hw' : ∀ a ρ, WordMap (w' a ρ)) (hv : WordMap v)
    (hv' : WordMap v') (K : Fin 2 → Rho → G) (hκ : ∀ a ρ, 0 ≤ (K a ρ : Q).re)
    (hreal : ∀ a, ∃ c : ℝ, ∑ ρ, b a ρ • (K a ρ : Q) = (c : Q)) (h : T → G) :
    Lpair b e w w' v v' 1 h + Lpair b e w w' v v' K 1 - Lpair b e w w' v v' 1 1
      ≤ ∫ r : G, Lpair b e w w' v v' K (fun t => r * h t * r⁻¹) ∂haarG := by
  have W : ∀ a ρ, WordMap (fun h => ![w 0 ρ h, v h * w 1 ρ h] a) := by
    intro a ρ
    fin_cases a
    · exact hw 0 ρ
    · exact hv.mul (hw 1 ρ)
  have W' : ∀ a ρ, WordMap (fun h => ![w' 0 ρ h, v' h * w' 1 ρ h] a) := by
    intro a ρ
    fin_cases a
    · exact hw' 0 ρ
    · exact hv'.mul (hw' 1 ρ)
  set H : (T → G) → Fin 2 → Rho → G := fun h a ρ => ![w 0 ρ h, v h * w 1 ρ h] a with hH
  set H' : (T → G) → Fin 2 → Rho → G := fun h a ρ => ![w' 0 ρ h, v' h * w' 1 ρ h] a with hH'
  have H1 : H 1 = 1 := by funext a ρ; exact (W a ρ).one
  have H1' : H' 1 = 1 := by funext a ρ; exact (W' a ρ).one
  have eL : ∀ (K : Fin 2 → Rho → G) (h : T → G),
      Lpair b e w w' v v' K h = -Fpair b e (H h) (H' h) K := fun K h =>
    Lpair_eq b e w w' v v' K h
  have p := pair_lemma b e hb he (H h) (H' h) K hκ hreal
  have conj : ∀ r : G, H (fun t => r * h t * r⁻¹) = (fun a ρ => r * H h a ρ * r⁻¹)
      ∧ H' (fun t => r * h t * r⁻¹) = fun a ρ => r * H' h a ρ * r⁻¹ := by
    intro r
    exact ⟨by funext a ρ; exact (W a ρ).conj r h, by funext a ρ; exact (W' a ρ).conj r h⟩
  have eI : ∫ r : G, Lpair b e w w' v v' K (fun t => r * h t * r⁻¹) ∂haarG
      = -∫ r : G, Fpair b e (fun a ρ => r * H h a ρ * r⁻¹)
          (fun a ρ => r * H' h a ρ * r⁻¹) K ∂haarG := by
    rw [← integral_neg]
    refine integral_congr_ae (Eventually.of_forall fun r => ?_)
    show Lpair b e w w' v v' K _ = _
    rw [eL, (conj r).1, (conj r).2]
  rw [eI, eL, eL, eL, H1, H1']
  linarith

/-! ### The theorem -/

section Block
variable {E I J : Type*} [Fintype E] [Fintype I] [Fintype J]

/-- The geometry: wall plaquettes `E`, single links `I`, pairs `J`, with their words and
couplings. -/
structure Block (T E I J Rho : Type*) [Fintype T] where
  c : E → ℝ
  we : E → (T → G) → G
  bs : I → Rho → ℝ
  ws : I → Rho → (T → G) → G
  ws' : I → Rho → (T → G) → G
  bp : J → Fin 2 → Rho → ℝ
  ep : J → ℝ
  wp : J → Fin 2 → Rho → (T → G) → G
  wp' : J → Fin 2 → Rho → (T → G) → G
  v : J → (T → G) → G
  v' : J → (T → G) → G
  c0 : ∀ e, 0 ≤ c e
  bs0 : ∀ i ρ, 0 ≤ bs i ρ
  bp0 : ∀ j a ρ, 0 ≤ bp j a ρ
  ep0 : ∀ j, 0 ≤ ep j
  hwe : ∀ e, WordMap (we e)
  hws : ∀ i ρ, WordMap (ws i ρ)
  hws' : ∀ i ρ, WordMap (ws' i ρ)
  hwp : ∀ j a ρ, WordMap (wp j a ρ)
  hwp' : ∀ j a ρ, WordMap (wp' j a ρ)
  hv : ∀ j, WordMap (v j)
  hv' : ∀ j, WordMap (v' j)

/-- The background constants, with the hypotheses (H2). -/
structure Back (B : Block T E I J Rho) where
  Ke : E → G
  Ks : I → Rho → G
  Kp : J → Fin 2 → Rho → G
  single : ∀ i, ∃ c : ℝ, 0 ≤ c ∧ ∑ ρ, B.bs i ρ • (Ks i ρ : Q) = (c : Q)
  pos : ∀ j a ρ, 0 ≤ (Kp j a ρ : Q).re
  real : ∀ j a, ∃ c : ℝ, ∑ ρ, B.bp j a ρ • (Kp j a ρ : Q) = (c : Q)

/-- `log Φ_K(h)`. -/
noncomputable def logPhi (B : Block T E I J Rho) (Ke : E → G) (Ks : I → Rho → G)
    (Kp : J → Fin 2 → Rho → G) (h : T → G) : ℝ :=
  (∑ e, Ledge (B.c e) (B.we e) (Ke e) h)
  + (∑ i, Lsingle (B.bs i) (B.ws i) (B.ws' i) (Ks i) h)
  + ∑ j, Lpair (B.bp j) (B.ep j) (B.wp j) (B.wp' j) (B.v j) (B.v' j) (Kp j) h

lemma cont_log_int {α β : Type*} [TopologicalSpace α] [FirstCountableTopology α]
    [LocallyCompactSpace α] [TopologicalSpace β] [CompactSpace β] [MeasurableSpace β]
    [OpensMeasurableSpace β] [SecondCountableTopology β] [T2Space β] (ν : Measure β)
    [IsProbabilityMeasure ν] (F : α → β → ℝ) (cF : Continuous (Function.uncurry F)) :
    Continuous (fun a => Real.log (∫ u, Real.exp (F a u) ∂ν)) := by
  have c : Continuous (Function.uncurry fun a u => Real.exp (F a u)) := cF.rexp
  have h := continuous_parametric_integral_of_continuous (μ := ν) c isCompact_univ
  simp only [Measure.restrict_univ] at h
  refine h.log fun a => ne_of_gt ?_
  have ca : Continuous (fun u => Real.exp (F a u)) := c.comp (Continuous.prodMk_right a)
  apply (integral_pos_iff_support_of_nonneg (fun _ => (Real.exp_pos _).le)
    (integrable_cont ν ca)).2
  rw [show Function.support (fun u => Real.exp (F a u)) = Set.univ from
    Set.eq_univ_of_forall (fun _ => (Real.exp_pos _).ne'), measure_univ]
  exact zero_lt_one

attribute [local irreducible] haarG

lemma cont_Ledge (c : ℝ) {w : (T → G) → G} (hw : WordMap w) (K : G) :
    Continuous (Ledge c w K) :=
  continuous_const.mul (cont_re_G (hw.cont.mul continuous_const))

lemma cont_Lsingle (b : Rho → ℝ) {w w' : Rho → (T → G) → G} (hw : ∀ ρ, WordMap (w ρ))
    (hw' : ∀ ρ, WordMap (w' ρ)) (K : Rho → G) : Continuous (Lsingle b w w' K) := by
  refine cont_log_int haarG (fun h u => ∑ ρ, b ρ *
    ((u * w' ρ h * K ρ * (w ρ h)⁻¹ : G) : Q).re) ?_
  refine continuous_finset_sum _ fun ρ _ => continuous_const.mul (cont_re_G ?_)
  have a : Continuous (fun p : (T → G) × G => p.2) := continuous_snd
  have b' : Continuous (fun p : (T → G) × G => w' ρ p.1) := (hw' ρ).cont.comp continuous_fst
  have d : Continuous (fun p : (T → G) × G => w ρ p.1) := (hw ρ).cont.comp continuous_fst
  exact ((a.mul b').mul continuous_const).mul d.inv

lemma cont_Lpair (b : Fin 2 → Rho → ℝ) (e : ℝ) {w w' : Fin 2 → Rho → (T → G) → G}
    {v v' : (T → G) → G} (hw : ∀ a ρ, WordMap (w a ρ)) (hw' : ∀ a ρ, WordMap (w' a ρ))
    (hv : WordMap v) (hv' : WordMap v') (K : Fin 2 → Rho → G) :
    Continuous (Lpair b e w w' v v' K) := by
  refine cont_log_int μ2 (fun h u =>
    (∑ a, ∑ ρ, b a ρ * ((u a * w' a ρ h * K a ρ * (w a ρ h)⁻¹ : G) : Q).re)
    + e * ((u 0 * v' h * (u 1)⁻¹ * (v h)⁻¹ : G) : Q).re) ?_
  have cu : ∀ a : Fin 2, Continuous (fun p : (T → G) × (Fin 2 → G) => p.2 a) :=
    fun a => (continuous_apply a).comp continuous_snd
  have c : ∀ {f : (T → G) → G}, WordMap f →
      Continuous (fun p : (T → G) × (Fin 2 → G) => f p.1) :=
    fun hf => hf.cont.comp continuous_fst
  refine (continuous_finset_sum _ fun a _ => continuous_finset_sum _ fun ρ _ =>
    continuous_const.mul (cont_re_G ?_)).add (continuous_const.mul (cont_re_G ?_))
  · exact (((cu a).mul (c (hw' a ρ))).mul continuous_const).mul (c (hw a ρ)).inv
  · exact (((cu 0).mul (c hv')).mul (cu 1).inv).mul (c hv).inv

lemma cont_logPhi (B : Block T E I J Rho) (Ke : E → G) (Ks : I → Rho → G)
    (Kp : J → Fin 2 → Rho → G) : Continuous (logPhi B Ke Ks Kp) :=
  ((continuous_finset_sum _ fun e _ => cont_Ledge (B.c e) (B.hwe e) (Ke e)).add
    (continuous_finset_sum _ fun i _ => cont_Lsingle (B.bs i) (B.hws i) (B.hws' i) (Ks i))).add
    (continuous_finset_sum _ fun j _ => cont_Lpair (B.bp j) (B.ep j) (B.hwp j) (B.hwp' j)
      (B.hv j) (B.hv' j) (Kp j))

/-- `∫ log Φ_K(h^r) dr ≥ log Φ_1(h) + log Φ_K(1) - log Φ_1(1)`. -/
lemma mean_logPhi (B : Block T E I J Rho) (K : Back B) :
    MeanIneq (logPhi B 1 1 1) (logPhi B K.Ke K.Ks K.Kp) := by
  have c1 : ∀ e, Continuous (Ledge (B.c e) (B.we e) (K.Ke e)) := fun e =>
    cont_Ledge _ (B.hwe e) _
  have c2 : ∀ i, Continuous (Lsingle (B.bs i) (B.ws i) (B.ws' i) (K.Ks i)) := fun i =>
    cont_Lsingle _ (B.hws i) (B.hws' i) _
  have c3 : ∀ j, Continuous (Lpair (B.bp j) (B.ep j) (B.wp j) (B.wp' j) (B.v j) (B.v' j)
      (K.Kp j)) := fun j => cont_Lpair _ _ (B.hwp j) (B.hwp' j) (B.hv j) (B.hv' j) _
  have m1 : ∀ e, MeanIneq (Ledge (B.c e) (B.we e) 1) (Ledge (B.c e) (B.we e) (K.Ke e)) :=
    fun e h => edge_factor (B.c0 e) (B.hwe e) (K.Ke e) h
  have m2 : ∀ i, MeanIneq (Lsingle (B.bs i) (B.ws i) (B.ws' i) 1)
      (Lsingle (B.bs i) (B.ws i) (B.ws' i) (K.Ks i)) := by
    intro i h
    obtain ⟨c, c0, hc⟩ := K.single i
    exact single_factor (B.bs0 i) (B.hws i) (B.hws' i) (K.Ks i) c0 hc h
  have m3 : ∀ j, MeanIneq (Lpair (B.bp j) (B.ep j) (B.wp j) (B.wp' j) (B.v j) (B.v' j) 1)
      (Lpair (B.bp j) (B.ep j) (B.wp j) (B.wp' j) (B.v j) (B.v' j) (K.Kp j)) :=
    fun j h => pair_factor (B.bp0 j) (B.ep0 j) (B.hwp j) (B.hwp' j) (B.hv j) (B.hv' j)
      (K.Kp j) (K.pos j) (K.real j) h
  have s1 := MeanIneq.sum c1 m1
  have s2 := MeanIneq.sum c2 m2
  have s3 := MeanIneq.sum c3 m3
  have cs1 := continuous_finset_sum (univ : Finset E) (fun e _ => c1 e)
  have cs2 := continuous_finset_sum (univ : Finset I) (fun i _ => c2 i)
  have cs3 := continuous_finset_sum (univ : Finset J) (fun j _ => c3 j)
  exact MeanIneq.add (cs1.add cs2) cs3 (MeanIneq.add cs1 cs2 s1 s2) s3

/-- **Theorem `blocks`, analytic content**: `Φ_K(1) ∫ Φ_1 ≤ Φ_1(1) ∫ Φ_K`. -/
theorem blocks (B : Block T E I J Rho) (K : Back B) :
    Real.exp (logPhi B K.Ke K.Ks K.Kp 1) * ∫ h, Real.exp (logPhi B 1 1 1 h) ∂μT T
      ≤ Real.exp (logPhi B 1 1 1 1) * ∫ h, Real.exp (logPhi B K.Ke K.Ks K.Kp h) ∂μT T :=
  integral_le_of_mean (cont_logPhi B _ _ _) (cont_logPhi B _ _ _) (mean_logPhi B K)

end Block

#print axioms single_factor
#print axioms pair_factor
#print axioms blocks

end YM.Mur
