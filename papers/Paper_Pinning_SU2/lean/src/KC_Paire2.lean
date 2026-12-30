import KC_Paire

/-! # Lemma `pair`: two integrated links with a common plaquette -/

open MeasureTheory Real Filter Topology Finset

namespace YM.Mur

open YM.MK (G Q qI haarG)

variable {Rho : Type*} [Fintype Rho] (b : Fin 2 → Rho → ℝ) (e : ℝ)

/-- `F(h, h', K) = -log ∫∫ exp(Σ b Re(g_i h' K h⁻¹) + e Re(g₁ g₂⁻¹))`. -/
noncomputable def Fpair (h h' K : Fin 2 → Rho → G) : ℝ :=
  -Real.log (∫ g : Fin 2 → G, Real.exp (
    (∑ i, ∑ ρ, b i ρ * ((g i * h' i ρ * K i ρ * (h i ρ)⁻¹ : G) : Q).re)
    + e * ((g 0 * (g 1)⁻¹ : G) : Q).re) ∂μ2)

lemma re_flip (x w : Q) : (x * w).re = (star x * star w).re := by
  rw [← star_mul, Quaternion.re_star]
  simp [Quaternion.re_mul]; ring

lemma re_link (g0 g1 : G) : ((g0 * g1⁻¹ : G) : Q).re = (star (g0 : Q) * (g1 : Q)).re := by
  show ((g0 : Q) * ((g1⁻¹ : G) : Q)).re = _
  rw [YM.MK.ci, re_flip, star_star]

/-- `Ψ(a) = log ∫∫ exp(g₁·a₁ + g₂·a₂ + e g₁·g₂)`. -/
noncomputable def Psi (a : Fin 2 → Q) : ℝ := Real.log (∫ g, Real.exp (Wt e a g) ∂μ2)

lemma cont_lin (Δ : Fin 2 → Q) :
    Continuous (fun g : Fin 2 → G => ∑ j, (star (g j : Q) * Δ j).re) :=
  continuous_finset_sum _ fun j _ => cont_dotg j (Δ j)

/-- The derivative of `Ψ` along a line of fields is the Gibbs mean. -/
lemma hasDerivAt_Psi (a Δ : Fin 2 → Q) (t : ℝ) :
    HasDerivAt (fun t : ℝ => Psi e (fun j => a j + t • Δ j))
      (Ev e (fun j => a j + t • Δ j) (fun g => ∑ j, (star (g j : Q) * Δ j).re)) t := by
  set L := fun g : Fin 2 → G => ∑ j, (star (g j : Q) * Δ j).re with hL
  have eW : ∀ (s : ℝ) g, Wt e (fun j => a j + s • Δ j) g = Wt e a g + s * L g := by
    intro s g
    unfold Wt
    have : ∀ j, (star (g j : Q) * (a j + s • Δ j)).re
        = (star (g j : Q) * a j).re + s * (star (g j : Q) * Δ j).re := by
      intro j
      rw [mul_add, mul_smul_comm, Quaternion.re_add, Quaternion.re_smul, smul_eq_mul]
    simp only [this, sum_add_distrib, ← mul_sum, hL]
    ring
  have cL : Continuous L := cont_lin Δ
  have cW := cont_Wt e a
  have c2 : Continuous (fun x : ℝ × (Fin 2 → G) => Real.exp (Wt e a x.2 + x.1 * L x.2)) :=
    ((cW.comp continuous_snd).add (continuous_fst.mul (cL.comp continuous_snd))).rexp
  have d := YM.MK.hasDerivAt_integral_compact μ2
    (F := fun s g => Real.exp (Wt e a g + s * L g))
    (F' := fun s g => L g * Real.exp (Wt e a g + s * L g)) c2 ((cL.comp continuous_snd).mul c2)
    (fun s g => by
      have h := (((hasDerivAt_id s).mul_const (L g)).const_add (Wt e a g)).exp
      refine h.congr_deriv ?_
      simp [mul_comm]) t
  have pos : 0 < ∫ g, Real.exp (Wt e a g + t * L g) ∂μ2 := by
    have := Zw_pos e (fun j => a j + t • Δ j)
    simpa only [eW] using this
  have h := d.log pos.ne'
  have ef : (fun s : ℝ => Psi e (fun j => a j + s • Δ j))
      = fun s => Real.log (∫ g, Real.exp (Wt e a g + s * L g) ∂μ2) := by
    funext s; unfold Psi; simp only [eW]
  rw [ef]
  refine h.congr_deriv ?_
  unfold Ev
  simp only [eW]

lemma Ev_sum {ι : Type*} (s : Finset ι) (a : Fin 2 → Q) (c : ι → ℝ)
    (w : ι → (Fin 2 → G) → ℝ) (cw : ∀ k, Continuous (w k)) :
    Ev e a (fun g => ∑ k ∈ s, c k * w k g) = ∑ k ∈ s, c k * Ev e a (w k) := by
  unfold Ev
  have cE := (cont_Wt e a).rexp
  have i : ∀ k ∈ s, Integrable (fun g => c k * (w k g * Real.exp (Wt e a g))) μ2 := fun k _ =>
    integrable_cont μ2 (continuous_const.mul ((cw k).mul cE))
  have : ∫ g, (∑ k ∈ s, c k * w k g) * Real.exp (Wt e a g) ∂μ2
      = ∑ k ∈ s, c k * ∫ g, w k g * Real.exp (Wt e a g) ∂μ2 := by
    simp_rw [← integral_const_mul]
    rw [← integral_finset_sum _ i]
    refine integral_congr_ae (Eventually.of_forall fun g => ?_)
    simp only []
    rw [sum_mul]
    exact sum_congr rfl fun k _ => by ring
  rw [this, sum_div]
  exact sum_congr rfl fun k _ => by rw [mul_div_assoc]

/-- **Lemma `pair`**: `∫ F(h^r, K) dr ≤ F(h, 1) + F(1, K) - F(1, 1)`. -/
theorem pair_lemma (hb : ∀ i ρ, 0 ≤ b i ρ) (he : 0 ≤ e) (h h' K : Fin 2 → Rho → G)
    (hκ : ∀ i ρ, 0 ≤ (K i ρ : Q).re)
    (hreal : ∀ i, ∃ c : ℝ, ∑ ρ, b i ρ • (K i ρ : Q) = (c : Q)) :
    ∫ r : G, Fpair b e (fun i ρ => r * h i ρ * r⁻¹) (fun i ρ => r * h' i ρ * r⁻¹) K ∂haarG
      ≤ Fpair b e h h' 1 + Fpair b e 1 1 K - Fpair b e 1 1 1 := by
  set κ := fun i ρ => (K i ρ : Q).re with hκd
  have κ1 : ∀ i ρ, κ i ρ ≤ 1 := fun i ρ =>
    (le_abs_self _).trans (((abs_le_of_sq_le_sq' (by
      have s := YM.MK.sum_sq (K i ρ : Q)
      rw [YM.MK.norm_coe] at s
      nlinarith [sq_nonneg (K i ρ : Q).imI, sq_nonneg (K i ρ : Q).imJ,
        sq_nonneg (K i ρ : Q).imK]) zero_le_one |> fun h => abs_le.2 h)))
  set q : Fin 2 → Rho → Q := fun i ρ => star ((h' i ρ * (h i ρ)⁻¹ : G) : Q) with hq
  have nq : ∀ i ρ, ‖q i ρ‖ = 1 := fun i ρ => by simp only [hq, norm_star, YM.MK.norm_coe]
  set a0 : Fin 2 → Q := fun i => ∑ ρ, b i ρ • q i ρ with ha0
  set Δa : Fin 2 → Q := fun i => -∑ ρ, (b i ρ * (1 - κ i ρ)) • q i ρ with hΔa
  set f0 : Fin 2 → ℝ := fun i => ∑ ρ, b i ρ with hf0
  set Δf : Fin 2 → ℝ := fun i => -∑ ρ, b i ρ * (1 - κ i ρ) with hΔf
  have at_eq : ∀ (t : ℝ) i, a0 i + t • Δa i = ∑ ρ, (b i ρ * (1 - t * (1 - κ i ρ))) • q i ρ := by
    intro t i
    simp only [ha0, hΔa, smul_neg, smul_sum, ← sum_neg_distrib, ← sum_add_distrib]
    refine sum_congr rfl fun ρ _ => ?_
    rw [smul_smul, ← neg_smul, ← add_smul]
    congr 1; ring
  have ft_eq : ∀ (t : ℝ) i, f0 i + t * Δf i = ∑ ρ, b i ρ * (1 - t * (1 - κ i ρ)) := by
    intro t i
    simp only [hf0, hΔf, mul_neg, mul_sum, ← sum_neg_distrib, ← sum_add_distrib]
    exact sum_congr rfl fun ρ _ => by ring
  have coef : ∀ t ∈ Set.Icc (0:ℝ) 1, ∀ i ρ, 0 ≤ b i ρ * (1 - t * (1 - κ i ρ)) := by
    intro t ht i ρ
    refine mul_nonneg (hb i ρ) ?_
    have : t * (1 - κ i ρ) ≤ 1 * 1 := mul_le_mul ht.2 (by linarith [show 0 ≤ κ i ρ from hκ i ρ])
      (sub_nonneg.2 (κ1 i ρ)) zero_le_one
    linarith
  set fQ : Fin 2 → Q := fun i => ((f0 i : ℝ) : Q) with hfQ
  set ΔfQ : Fin 2 → Q := fun i => ((Δf i : ℝ) : Q) with hΔfQ
  have fQt : ∀ (t : ℝ), (fun j => fQ j + t • ΔfQ j) = fun j => (((f0 j + t * Δf j : ℝ)) : Q) := by
    intro t; funext j
    simp only [hfQ, hΔfQ]
    rw [Quaternion.coe_add, Quaternion.coe_mul, ← Quaternion.coe_mul_eq_smul]
  -- monotonicity of `D`
  set D := fun t : ℝ => Psi e (fun j => a0 j + t • Δa j) - Psi e (fun j => fQ j + t • ΔfQ j)
    with hD
  have der := fun t => (hasDerivAt_Psi e a0 Δa t).sub (hasDerivAt_Psi e fQ ΔfQ t)
  have mono : MonotoneOn D (Set.Icc 0 1) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc 0 1)
      (continuous_iff_continuousAt.2 fun t => (der t).continuousAt).continuousOn
      (fun t _ => (der t).hasDerivWithinAt) (fun t ht => ?_)
    rw [interior_Icc] at ht
    have ht' := Set.Ioo_subset_Icc_self ht
    have core : ∀ i ρ, Ev e (fun j => a0 j + t • Δa j) (fun g => (star (g i : Q) * q i ρ).re)
        ≤ Ev e (fun j => fQ j + t • ΔfQ j) (fun g => (g i : Q).re) := by
      intro i ρ
      rw [fQt]
      refine pair_core e he _ _ (fun j => ?_) i (q i ρ) (nq i ρ).le
      rw [at_eq, ft_eq]
      refine (norm_sum_le _ _).trans (sum_le_sum fun σ _ => ?_)
      rw [norm_smul, nq, mul_one, Real.norm_eq_abs, abs_of_nonneg (coef t ht' j σ)]
    have cre : ∀ i : Fin 2, Continuous (fun g : Fin 2 → G => (g i : Q).re) := fun i =>
      Quaternion.continuous_re.comp (cont_g i)
    set c := fun x : Fin 2 × Rho => b x.1 x.2 * (1 - κ x.1 x.2) with hc
    have c0 : ∀ x, 0 ≤ c x := fun x => mul_nonneg (hb _ _) (sub_nonneg.2 (κ1 _ _))
    have La : (fun g : Fin 2 → G => ∑ j, (star (g j : Q) * Δa j).re)
        = fun g => ∑ x : Fin 2 × Rho, (-c x) * (star (g x.1 : Q) * q x.1 x.2).re := by
      funext g
      rw [Fintype.sum_prod_type]
      refine sum_congr rfl fun j _ => ?_
      simp only [hΔa, mul_neg, Quaternion.re_neg, mul_sum, hc, neg_mul, sum_neg_distrib]
      congr 1
      have := map_sum (YM.MK.alL 1)
        (fun ρ => star (g j : Q) * ((b j ρ * (1 - κ j ρ)) • q j ρ)) univ
      simp only [YM.MK.coe_alL, YM.MK.al_one] at this
      rw [this]
      exact sum_congr rfl fun ρ _ => by
        rw [mul_smul_comm, Quaternion.re_smul, smul_eq_mul]
    have Lf : (fun g : Fin 2 → G => ∑ j, (star (g j : Q) * ΔfQ j).re)
        = fun g => ∑ x : Fin 2 × Rho, (-c x) * (g x.1 : Q).re := by
      funext g
      rw [Fintype.sum_prod_type]
      refine sum_congr rfl fun j _ => ?_
      have r : (star (g j : Q) * ΔfQ j).re = Δf j * (g j : Q).re := by
        simp only [hΔfQ]
        rw [Quaternion.mul_coe_eq_smul, Quaternion.re_smul, Quaternion.re_star, smul_eq_mul]
      rw [r]
      simp only [hΔf, hc, neg_mul, sum_neg_distrib, sum_mul]
    rw [La, Lf, Ev_sum e univ _ (fun x => -c x) (fun x g => (star (g x.1 : Q) * q x.1 x.2).re)
      (fun x => cont_dotg _ _), Ev_sum e univ _ (fun x => -c x) (fun x g => (g x.1 : Q).re)
      (fun x => cre _), sub_nonneg]
    refine sum_le_sum fun x _ => ?_
    exact mul_le_mul_of_nonpos_left (core x.1 x.2) (neg_nonpos.2 (c0 x))
  have D01 := mono (Set.left_mem_Icc.2 zero_le_one) (Set.right_mem_Icc.2 zero_le_one) zero_le_one
  simp only [hD, zero_smul, add_zero, one_smul] at D01
  -- the four partition functions
  have lin : ∀ (g : Fin 2 → G) (v : Fin 2 → Rho → Q) (i : Fin 2),
      (star (g i : Q) * ∑ ρ, b i ρ • v i ρ).re = ∑ ρ, b i ρ * (star (g i : Q) * v i ρ).re := by
    intro g v i
    have := map_sum (YM.MK.alL 1) (fun ρ => star (g i : Q) * (b i ρ • v i ρ)) univ
    simp only [YM.MK.coe_alL, YM.MK.al_one] at this
    rw [mul_sum, this]
    exact sum_congr rfl fun ρ _ => by rw [mul_smul_comm, Quaternion.re_smul, smul_eq_mul]
  have I0 : Fpair b e h h' 1 = -Psi e a0 := by
    unfold Fpair Psi Wt
    congr 3
    funext g
    congr 1
    rw [re_link]
    congr 1
    refine sum_congr rfl fun i _ => ?_
    rw [lin g q i]
    refine sum_congr rfl fun ρ _ => ?_
    have m : ((g i * h' i ρ * (1 : Fin 2 → Rho → G) i ρ * (h i ρ)⁻¹ : G) : Q)
        = (g i : Q) * ((h' i ρ * (h i ρ)⁻¹ : G) : Q) := by
      rw [show (1 : Fin 2 → Rho → G) i ρ = 1 from rfl, mul_one, mul_assoc]; rfl
    rw [m, re_flip]
  have one : ∀ (g : Fin 2 → G) (i : Fin 2) (ρ : Rho) (k : G),
      ((g i * (1 : Fin 2 → Rho → G) i ρ * k * ((1 : Fin 2 → Rho → G) i ρ)⁻¹ : G) : Q)
        = (g i : Q) * (k : Q) := by
    intro g i ρ k
    rw [show (1 : Fin 2 → Rho → G) i ρ = 1 from rfl, mul_one, inv_one, mul_one]; rfl
  have I1 : Fpair b e 1 1 K = -Psi e (fun j => fQ j + ΔfQ j) := by
    have fq : (fun j => fQ j + ΔfQ j) = fun j => (((∑ ρ, b j ρ * κ j ρ : ℝ)) : Q) := by
      funext j
      simp only [hfQ, hΔfQ]
      rw [← Quaternion.coe_add]
      congr 1
      have := ft_eq 1 j
      simp only [one_mul] at this
      rw [this]
      exact sum_congr rfl fun ρ _ => by ring
    rw [fq]
    unfold Fpair Psi Wt
    congr 3
    funext g
    congr 1
    rw [re_link]
    congr 1
    refine sum_congr rfl fun i _ => ?_
    obtain ⟨c, hc⟩ := hreal i
    have cv : c = ∑ ρ, b i ρ * κ i ρ := by
      have := congrArg (fun x : Q => (YM.MK.alL 1) x) hc
      simp only [map_sum, YM.MK.coe_alL, YM.MK.al_one, Quaternion.re_smul, smul_eq_mul,
        Quaternion.re_coe] at this
      exact this.symm
    have l : ∑ ρ, b i ρ * ((g i : Q) * (K i ρ : Q)).re = ((g i : Q) * (c : Q)).re := by
      rw [← hc, mul_sum]
      have := map_sum (YM.MK.alL 1) (fun ρ => (g i : Q) * (b i ρ • (K i ρ : Q))) univ
      simp only [YM.MK.coe_alL, YM.MK.al_one] at this
      rw [this]
      exact sum_congr rfl fun ρ _ => by rw [mul_smul_comm, Quaternion.re_smul, smul_eq_mul]
    simp only [one]
    rw [l, cv, re_flip, Quaternion.star_coe]
  have I2 : Fpair b e 1 1 1 = -Psi e fQ := by
    unfold Fpair Psi Wt
    congr 3
    funext g
    congr 1
    rw [re_link]
    congr 1
    refine sum_congr rfl fun i _ => ?_
    have t : ∀ ρ, ((g i * (1 : Fin 2 → Rho → G) i ρ * (1 : Fin 2 → Rho → G) i ρ
        * ((1 : Fin 2 → Rho → G) i ρ)⁻¹ : G) : Q).re = (g i : Q).re := by
      intro ρ
      rw [one]
      show ((g i : Q) * 1).re = _
      rw [mul_one]
    simp only [t, hfQ, hf0]
    rw [← sum_mul, Quaternion.mul_coe_eq_smul, Quaternion.re_smul, Quaternion.re_star,
      smul_eq_mul]
  -- Jensen
  set f := fun (r : G) (u : Fin 2 → G) =>
    (∑ i, ∑ ρ, b i ρ * (((h i ρ)⁻¹ * u i * h' i ρ : G) * (r⁻¹ * K i ρ * r : G) : Q).re)
      + e * ((u 0 * (u 1)⁻¹ : G) : Q).re with hf
  have cG : ∀ {α : Type} [TopologicalSpace α] (x : α → G), Continuous x →
      Continuous (fun a => (x a : Q).re) := fun x hx =>
    Quaternion.continuous_re.comp (continuous_subtype_val.comp hx)
  have cf : Continuous (Function.uncurry f) := by
    have u : ∀ j : Fin 2, Continuous (fun p : G × (Fin 2 → G) => p.2 j) :=
      fun j => (continuous_apply j).comp continuous_snd
    refine (continuous_finset_sum _ fun i _ => continuous_finset_sum _ fun ρ _ =>
      continuous_const.mul ?_).add (continuous_const.mul
        (cG (α := G × (Fin 2 → G)) _ ((u 0).mul (u 1).inv)))
    exact Quaternion.continuous_re.comp ((continuous_subtype_val.comp
      ((continuous_const.mul (u i)).mul continuous_const)).mul (continuous_subtype_val.comp
      ((continuous_fst.inv.mul continuous_const).mul continuous_fst)))
  have J := YM.MK.gibbs_J1 haarG μ2 f cf
  have avg : ∀ u : Fin 2 → G, ∫ r, f r u ∂haarG = Wt e (fun j => a0 j + Δa j) u := by
    intro u
    have one_at : ∀ i ρ, ∫ r : G, (((h i ρ)⁻¹ * u i * h' i ρ : G) * (r⁻¹ * K i ρ * r : G) : Q).re
        ∂haarG = κ i ρ * (star (u i : Q) * q i ρ).re := by
      intro i ρ
      set x : G := (h i ρ)⁻¹ * u i * h' i ρ with hx
      have s : ∫ r : G, ((x : Q) * (r⁻¹ * K i ρ * r : G)).re ∂haarG
          = ∫ r : G, (((r : Q) * (K i ρ : Q) * star (r : Q)) * (x : Q)).re ∂haarG := by
        rw [← integral_inv_eq_self (fun r : G =>
          (((r : Q) * (K i ρ : Q) * star (r : Q)) * (x : Q)).re) haarG]
        refine integral_congr_ae (Eventually.of_forall fun r => ?_)
        have e1 : ((r⁻¹ * K i ρ * r : G) : Q) = ((r⁻¹ : G) : Q) * (K i ρ : Q) * (r : Q) := rfl
        have e2 : star ((r⁻¹ : G) : Q) = (r : Q) := by rw [YM.MK.ci, star_star]
        have comm : ∀ x y : Q, (x * y).re = (y * x).re := by
          intro x y; simp [Quaternion.re_mul]; ring
        show ((x : Q) * ((r⁻¹ * K i ρ * r : G) : Q)).re
          = ((((r⁻¹ : G) : Q) * (K i ρ : Q) * star ((r⁻¹ : G) : Q)) * (x : Q)).re
        rw [e1, e2, comm]
      rw [s, YM.MK.integral_conj_mul_re]
      congr 1
      have comm : ∀ x y : Q, (x * y).re = (y * x).re := by
        intro x y; simp [Quaternion.re_mul]; ring
      have xr : (x : Q).re = ((u i : Q) * ((h' i ρ * (h i ρ)⁻¹ : G) : Q)).re := by
        have e1 : (x : Q) = (((h i ρ)⁻¹ : G) : Q) * ((u i : Q) * (h' i ρ : Q)) := by
          rw [hx, mul_assoc]; rfl
        rw [e1, comm, mul_assoc]
        rfl
      rw [xr, re_flip]
    have cr : ∀ i ρ, Continuous (fun r : G =>
        (((h i ρ)⁻¹ * u i * h' i ρ : G) * (r⁻¹ * K i ρ * r : G) : Q).re) := fun i ρ =>
      Quaternion.continuous_re.comp (continuous_const.mul (continuous_subtype_val.comp
        (((@ContinuousInv.continuous_inv G _ _ _).mul continuous_const).mul continuous_id)))
    have i1 : ∀ i ρ, Integrable (fun r : G => b i ρ *
        (((h i ρ)⁻¹ * u i * h' i ρ : G) * (r⁻¹ * K i ρ * r : G) : Q).re) haarG := fun i ρ =>
      integrable_cont haarG (continuous_const.mul (cr i ρ))
    have i2 : ∀ i, Integrable (fun r : G => ∑ ρ, b i ρ *
        (((h i ρ)⁻¹ * u i * h' i ρ : G) * (r⁻¹ * K i ρ * r : G) : Q).re) haarG := fun i =>
      integrable_finset_sum _ fun ρ _ => i1 i ρ
    have i3 : Integrable (fun r : G => ∑ i, ∑ ρ, b i ρ *
        (((h i ρ)⁻¹ * u i * h' i ρ : G) * (r⁻¹ * K i ρ * r : G) : Q).re) haarG :=
      integrable_finset_sum _ fun i _ => i2 i
    simp only [hf]
    rw [integral_add i3 (integrable_const _), integral_const, probReal_univ, one_smul,
      integral_finset_sum _ (fun i _ => i2 i)]
    unfold Wt
    rw [re_link]
    congr 1
    refine sum_congr rfl fun i _ => ?_
    have a1 : a0 i + Δa i = ∑ ρ, b i ρ • (κ i ρ • q i ρ) := by
      have := at_eq 1 i
      rw [one_smul] at this
      rw [this]
      exact sum_congr rfl fun ρ _ => by rw [smul_smul]; congr 1; ring
    beta_reduce
    rw [a1, lin u (fun i ρ => κ i ρ • q i ρ) i, integral_finset_sum _ (fun ρ _ => i1 i ρ)]
    refine sum_congr rfl fun ρ _ => ?_
    rw [integral_const_mul, one_at, mul_smul_comm, Quaternion.re_smul, smul_eq_mul]
  have perr : ∀ r : G, Fpair b e (fun i ρ => r * h i ρ * r⁻¹) (fun i ρ => r * h' i ρ * r⁻¹) K
      = -Real.log (∫ u, Real.exp (f r u) ∂μ2) := by
    intro r
    unfold Fpair
    set c : G → G := fun x => r * x * r⁻¹ with hc
    have mpc : MeasurePreserving c haarG haarG :=
      (measurePreserving_mul_right haarG r⁻¹).comp (measurePreserving_mul_left haarG r)
    have mp : MeasurePreserving (fun (g : Fin 2 → G) j => c (g j)) μ2 μ2 :=
      measurePreserving_pi _ _ (fun _ => mpc)
    have emb : MeasurableEmbedding (fun (g : Fin 2 → G) j => c (g j)) :=
      (MeasurableEquiv.piCongrRight fun _ : Fin 2 =>
        (MeasurableEquiv.mulLeft r).trans (MeasurableEquiv.mulRight r⁻¹)).measurableEmbedding
    rw [← mp.integral_comp emb]
    congr 2
    refine integral_congr_ae (Eventually.of_forall fun u => ?_)
    have cre : ∀ x : G, ((r * x * r⁻¹ : G) : Q).re = (x : Q).re := by
      intro x
      have : ((r * x * r⁻¹ : G) : Q) = (r : Q) * (x : Q) * star (r : Q) := by
        rw [← YM.MK.ci]; rfl
      rw [this, YM.MK.conj_re]
    have t1 : ∀ i ρ, ((c (u i) * (r * h' i ρ * r⁻¹) * K i ρ * (r * h i ρ * r⁻¹)⁻¹ : G) : Q).re
        = (((h i ρ)⁻¹ * u i * h' i ρ : G) * (r⁻¹ * K i ρ * r : G) : Q).re := by
      intro i ρ
      have g : c (u i) * (r * h' i ρ * r⁻¹) * K i ρ * (r * h i ρ * r⁻¹)⁻¹
          = r * (u i * h' i ρ * (r⁻¹ * K i ρ * r) * (h i ρ)⁻¹) * r⁻¹ := by
        simp only [hc]; group
      rw [g, cre]
      have comm : ∀ x y : Q, (x * y).re = (y * x).re := by
        intro x y; simp [Quaternion.re_mul]; ring
      show (((u i : Q) * (h' i ρ : Q) * ((r⁻¹ * K i ρ * r : G) : Q))
          * (((h i ρ)⁻¹ : G) : Q)).re
        = (((((h i ρ)⁻¹ : G) : Q) * (u i : Q) * (h' i ρ : Q))
          * ((r⁻¹ * K i ρ * r : G) : Q)).re
      rw [comm]
      simp only [mul_assoc]
    have t2 : ((c (u 0) * (c (u 1))⁻¹ : G) : Q).re = ((u 0 * (u 1)⁻¹ : G) : Q).re := by
      have g : c (u 0) * (c (u 1))⁻¹ = r * (u 0 * (u 1)⁻¹) * r⁻¹ := by
        simp only [hc]; group
      rw [g, cre]
    show Real.exp _ = Real.exp _
    simp only [hf, t1, t2]
  simp only [perr]
  rw [integral_neg, I0, I1, I2]
  have J' : Psi e (fun j => a0 j + Δa j) ≤ ∫ r, Real.log (∫ u, Real.exp (f r u) ∂μ2) ∂haarG := by
    unfold Psi
    simp only [avg] at J
    exact J
  linarith

#print axioms pair_lemma

end YM.Mur
