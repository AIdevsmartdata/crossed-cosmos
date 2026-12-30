import KP_Moyenne

/-! # Pinning: the aligned configuration under aligned boundary conditions is the most probable

SU(2) (unit quaternion) spins in an external SU(2) gauge field, at every coupling.

* `S` all spins, `F : S → Prop` the fixed ones (boundary), `E` edges between spins
  (couplings `J ≥ 0`, gauge field `L`), `I` integrated sites, `N` edges from an integrated
  site to a spin (couplings `b ≥ 0`, gauge field `M`).
* `Phi L M σ` is the Boltzmann weight, `Zf L M ω` the partition function with boundary `ω`.
* `pinning`: `Φ_{L,M}(B) · Z_{1,1,1} ≤ Φ_{1,1}(1) · Z_{L,M,ω}`.
* `comparison`: the diamagnetic-type comparison, for couplings of any sign. -/

open MeasureTheory

namespace YM.MK

attribute [local irreducible] haarG
set_option maxHeartbeats 1000000

noncomputable def reL : Q →L[ℝ] ℝ :=
  ⟨QuaternionAlgebra.reₗ (-1 : ℝ) 0 (-1), Quaternion.continuous_re⟩

lemma reL_apply (q : Q) : reL q = q.re := rfl

lemma re_le_norm' (q : Q) : q.re ≤ ‖q‖ := by
  have h := sum_sq q
  exact le_of_sq_le_sq (by nlinarith [sq_nonneg q.imI, sq_nonneg q.imJ, sq_nonneg q.imK])
    (norm_nonneg q)

lemma reG_le_one (g : G) : (g : Q).re ≤ 1 := by
  simpa [norm_coe] using re_le_norm' (g : Q)

lemma exists_right_align (C : Q) : ∃ a : G, C * (a : Q) = ((‖C‖ : ℝ) : Q) := by
  by_cases hC : C = 0
  · exact ⟨1, by simp [hC]⟩
  have hn : ‖C‖ ≠ 0 := norm_ne_zero_iff.2 hC
  have hu : ‖(‖C‖⁻¹ : ℝ) • star C‖ = 1 := by
    rw [norm_smul, norm_inv, norm_norm, norm_star, inv_mul_cancel₀ hn]
  refine ⟨⟨(‖C‖⁻¹ : ℝ) • star C, by simpa using hu⟩, ?_⟩
  show C * ((‖C‖⁻¹ : ℝ) • star C) = _
  rw [mul_smul_comm, Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self,
    ← Quaternion.coe_smul, smul_eq_mul, ← mul_assoc, inv_mul_cancel₀ hn, one_mul]

lemma exists_left_align (A : Q) : ∃ v : G, (v : Q) * A = ((‖A‖ : ℝ) : Q) := by
  obtain ⟨a, ha⟩ := exists_right_align (star A)
  refine ⟨a⁻¹, ?_⟩
  have := congrArg star ha
  rwa [star_mul, star_star, Quaternion.star_coe, norm_star, ← ci] at this

lemma cont_zz : Continuous zz := by
  have c : Continuous (Function.uncurry (fun (t : ℝ) (g : G) => Real.exp (t * (g : Q).re))) :=
    Real.continuous_exp.comp (continuous_fst.mul
      (Quaternion.continuous_re.comp (continuous_coeG.comp continuous_snd)))
  have := continuous_parametric_integral_of_continuous (μ := haarG) c isCompact_univ
  simp only [Measure.restrict_univ] at this
  unfold zz
  exact this

attribute [local irreducible] zz

lemma cont_Lam : Continuous Lam := cont_zz.log (fun t => (zz_pos t).ne')

/-- The mean over `r` of the energy of one edge of the twisted configuration. -/
lemma edge_mean (Hx Hy Bx L By : G) :
    ∫ r : G, (((r * Hx * r⁻¹ * Bx) * L * (r * Hy * r⁻¹ * By)⁻¹ : G) : Q).re ∂haarG
      = ((Hx * Hy⁻¹ : G) : Q).re * ((Bx * L * By⁻¹ : G) : Q).re := by
  set K := Bx * L * By⁻¹ with hK
  have e : ∀ r : G, (((r * Hx * r⁻¹ * Bx) * L * (r * Hy * r⁻¹ * By)⁻¹ : G) : Q).re
      = (((r : Q) * ((Hy⁻¹ * Hx : G) : Q) * star (r : Q)) * (K : Q)).re := by
    intro r
    have g1 : (r * Hx * r⁻¹ * Bx) * L * (r * Hy * r⁻¹ * By)⁻¹
        = (r * Hx * r⁻¹ * K) * (r * Hy⁻¹ * r⁻¹) := by
      rw [hK]; group
    have g2 : (r * Hy⁻¹ * r⁻¹) * (r * Hx * r⁻¹ * K) = r * (Hy⁻¹ * Hx) * r⁻¹ * K := by group
    rw [g1, cm, re_mul_comm', ← cm, g2]
    simp only [cm, ci]
  simp_rw [e]
  rw [integral_conj_mul_re, cm, re_mul_comm', ← cm]

/-- **One integrated site**: the mean of the log of its factor over the twisted configurations. -/
lemma site_ineq {ι : Type*} (s : Finset ι) (b : ι → ℝ) (hb : ∀ n, 0 ≤ b n) (H P M : ι → G) :
    Lam ‖∑ n ∈ s, b n • (H n : Q)‖ + Lam ‖∑ n ∈ s, b n • ((P n : Q) * (M n : Q))‖
        - Lam (∑ n ∈ s, b n)
      ≤ ∫ r : G, Lam ‖∑ n ∈ s, b n • (((r * H n * r⁻¹ * P n : G) : Q) * (M n : Q))‖ ∂haarG := by
  set C : Q := ∑ n ∈ s, b n • ((P n : Q) * (M n : Q)) with hC
  set A : Q := ∑ n ∈ s, b n • (H n : Q) with hA
  set β := ∑ n ∈ s, b n with hβ
  obtain ⟨a, ha⟩ := exists_right_align C
  obtain ⟨v, hv⟩ := exists_left_align A
  set K : ι → G := fun n => P n * M n * a with hK
  set κ : ι → ℝ := fun n => (K n : Q).re with hκ
  have sumκ : ∑ n ∈ s, b n * κ n = ‖C‖ := by
    have h1 : (C * (a : Q)).re = ‖C‖ := by rw [ha]; simp
    rw [← h1, hC, Finset.sum_mul, ← reL_apply, map_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    rw [smul_mul_assoc, map_smul, smul_eq_mul, reL_apply]
    simp only [hκ, hK, cm]
  set f : G → G → ℝ := fun r u => ∑ n ∈ s, b n * (((r * (u * H n) * r⁻¹ * K n : G)) : Q).re with hf
  have cfu : Continuous (Function.uncurry f) := by
    refine continuous_finset_sum _ (fun n _ => continuous_const.mul ?_)
    exact Quaternion.continuous_re.comp (continuous_coeG.comp
      (((continuous_fst.mul (continuous_snd.mul continuous_const)).mul
        continuous_fst.inv).mul continuous_const))
  set w : Q := ∑ n ∈ s, (b n * κ n) • (H n : Q) with hw
  have mean : ∀ u : G, ∫ r, f r u ∂haarG = ((u : Q) * w).re := by
    intro u
    have I : ∀ n ∈ s, Integrable
        (fun r : G => b n * (((r * (u * H n) * r⁻¹ * K n : G)) : Q).re) haarG := by
      intro n _
      refine integrable_of_cont haarG (continuous_const.mul ?_)
      exact Quaternion.continuous_re.comp (continuous_coeG.comp
        (((continuous_id.mul continuous_const).mul continuous_id.inv).mul continuous_const))
    simp only [hf]
    rw [integral_finset_sum _ I, hw, Finset.mul_sum, ← reL_apply, map_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    rw [integral_const_mul]
    have e : ∀ r : G, (((r * (u * H n) * r⁻¹ * K n : G)) : Q).re
        = (((r : Q) * ((u * H n : G) : Q) * star (r : Q)) * (K n : Q)).re := by
      intro r; simp only [cm, ci]
    simp_rw [e]
    rw [integral_conj_mul_re, mul_smul_comm, map_smul, smul_eq_mul, reL_apply]
    simp only [hκ, cm]; ring
  have fact : ∀ r : G, ∫ u : G, Real.exp (f r u) ∂haarG
      = zz ‖∑ n ∈ s, b n • (((r * H n * r⁻¹ * P n : G) : Q) * (M n : Q))‖ := by
    intro r
    set D : Q := ∑ n ∈ s, b n • (((r * H n * r⁻¹ * P n : G) : Q) * (M n : Q)) with hD
    have nD : ‖D * (a : Q)‖ = ‖D‖ := by rw [norm_mul, norm_coe, mul_one]
    rw [← nD, ← integral_exp_mul_re]
    have sub : ∫ g : G, Real.exp ((g : Q) * (D * (a : Q))).re ∂haarG
        = ∫ u : G, Real.exp (((r * u * r⁻¹ : G) : Q) * (D * (a : Q))).re ∂haarG := by
      have h1 := integral_mul_right_eq_self (μ := haarG)
        (fun g : G => Real.exp ((g : Q) * (D * (a : Q))).re) r⁻¹
      have h2 := integral_mul_left_eq_self (μ := haarG)
        (fun g : G => Real.exp (((g * r⁻¹ : G) : Q) * (D * (a : Q))).re) r
      exact (h2.trans h1).symm
    rw [sub]
    congr 1; funext u; congr 1
    simp only [hf]
    rw [hD, Finset.sum_mul, Finset.mul_sum, ← reL_apply, map_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    rw [smul_mul_assoc, mul_smul_comm, map_smul, smul_eq_mul, reL_apply]
    congr 2
    have g : (r * u * r⁻¹) * (r * H n * r⁻¹ * P n * M n * a) = r * (u * H n) * r⁻¹ * K n := by
      simp only [hK]; group
    rw [← g]
    simp only [cm, mul_assoc]
  have J1 := gibbs_J1 haarG haarG f cfu
  simp_rw [mean, integral_exp_mul_re, fact] at J1
  change Lam ‖w‖ ≤ ∫ r : G, Lam ‖∑ n ∈ s, b n • (((r * H n * r⁻¹ * P n : G) : Q) * (M n : Q))‖
    ∂haarG at J1
  have normb : ∀ X : ι → G, ‖∑ n ∈ s, b n • (X n : Q)‖ ≤ β := by
    intro X
    refine (norm_sum_le _ _).trans (le_of_eq (Finset.sum_congr rfl (fun n _ => ?_)))
    rw [norm_smul, norm_coe, mul_one, Real.norm_of_nonneg (hb n)]
  have Ab : ‖A‖ ≤ β := normb H
  have Cb : ‖C‖ ≤ β := by
    have := normb (fun n => P n * M n)
    simpa only [cm] using this
  have low : ‖A‖ + ‖C‖ - β ≤ ‖w‖ := by
    have h1 : ((v : Q) * w).re ≤ ‖w‖ := by
      have := re_le_norm' ((v : Q) * w)
      rwa [norm_mul, norm_coe, one_mul] at this
    have h2 : ((v : Q) * w).re = ∑ n ∈ s, (b n * κ n) * ((v * H n : G) : Q).re := by
      rw [hw, Finset.mul_sum, ← reL_apply, map_sum]
      refine Finset.sum_congr rfl (fun n _ => ?_)
      rw [mul_smul_comm, map_smul, smul_eq_mul, reL_apply, cm]
    have h3 : ∑ n ∈ s, b n * ((v * H n : G) : Q).re = ‖A‖ := by
      have h0 : ((v : Q) * A).re = ‖A‖ := by rw [hv]; simp
      rw [← h0, hA, Finset.mul_sum, ← reL_apply, map_sum]
      refine Finset.sum_congr rfl (fun n _ => ?_)
      rw [mul_smul_comm, map_smul, smul_eq_mul, reL_apply, cm]
    have h4 : ∑ n ∈ s, (b n * κ n + b n * ((v * H n : G) : Q).re - b n)
        ≤ ∑ n ∈ s, (b n * κ n) * ((v * H n : G) : Q).re := by
      refine Finset.sum_le_sum (fun n _ => ?_)
      have p := reG_le_one (v * H n)
      have q : κ n ≤ 1 := reG_le_one (K n)
      have := mul_nonneg (hb n) (mul_nonneg (sub_nonneg.2 p) (sub_nonneg.2 q))
      nlinarith
    rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, sumκ, h3, ← h2] at h4
    linarith
  have m : Lam (max 0 (‖A‖ + ‖C‖ - β)) ≤ Lam ‖w‖ :=
    Lam_mono (le_max_left _ _) (max_le (norm_nonneg _) low)
  have cmp := Lam_comparison (norm_nonneg A) (norm_nonneg C) Ab Cb
  linarith

/-! ### The spin system -/

section
variable {S I E N : Type*} [Fintype S] [Fintype I] [Fintype E] [Fintype N] [DecidableEq S]
  [DecidableEq I]
  (F : S → Prop) [DecidablePred F]
  (src tgt : E → S) (J : E → ℝ) (site : N → I) (nb : N → S) (b : N → ℝ)

/-- The field `C_i = Σ_{n at i} b_n σ_{nb n} M_n` at the integrated site `i`. -/
noncomputable def Csum (M : N → G) (σ : S → G) (i : I) : Q :=
  ∑ n ∈ Finset.univ.filter (fun n => site n = i), b n • ((σ (nb n) : Q) * (M n : Q))

/-- The Boltzmann weight, the integrated sites being already integrated out. -/
noncomputable def Phi (L : E → G) (M : N → G) (σ : S → G) : ℝ :=
  (∏ i, zz ‖Csum site nb b M σ i‖) *
    Real.exp (∑ e, J e * ((σ (src e) * L e * (σ (tgt e))⁻¹ : G) : Q).re)

/-- The configuration equal to `ω` on the fixed spins and to `h` elsewhere. -/
noncomputable def cfg (ω h : S → G) : S → G := fun s => if F s then ω s else h s

/-- Product Haar measure. -/
noncomputable def muS (S : Type*) [Fintype S] : Measure (S → G) := Measure.pi (fun _ => haarG)

instance (S : Type*) [Fintype S] : IsProbabilityMeasure (muS S) := by
  unfold muS; infer_instance

/-- The partition function with boundary condition `ω`. -/
noncomputable def Zf (L : E → G) (M : N → G) (ω : S → G) : ℝ :=
  ∫ h, Phi src tgt J site nb b L M (cfg F ω h) ∂(muS S)

/-- The configuration `x ↦ r H_x r⁻¹ B_x`. -/
noncomputable def tw (r : G) (H B : S → G) : S → G := fun s => r * H s * r⁻¹ * B s

lemma cont_cfg (ω : S → G) : Continuous (cfg F ω) := by
  refine continuous_pi (fun s => ?_)
  unfold cfg
  split_ifs
  · exact continuous_const
  · exact continuous_apply s

lemma cont_Csum (M : N → G) (i : I) : Continuous (fun σ : S → G => Csum site nb b M σ i) := by
  refine continuous_finset_sum _ (fun n _ => Continuous.const_smul ?_ (b n))
  exact (continuous_coeG.comp (continuous_apply (nb n))).mul continuous_const

lemma cont_edge (L : E → G) (e : E) : Continuous (fun σ : S → G =>
    ((σ (src e) * L e * (σ (tgt e))⁻¹ : G) : Q).re) :=
  Quaternion.continuous_re.comp (continuous_coeG.comp
    (((continuous_apply (src e)).mul continuous_const).mul (continuous_apply (tgt e)).inv))

lemma cont_Phi (L : E → G) (M : N → G) : Continuous (Phi (S := S) src tgt J site nb b L M) := by
  refine Continuous.mul (continuous_finset_prod _ (fun i _ => ?_))
    (Real.continuous_exp.comp (continuous_finset_sum _ (fun e _ => ?_)))
  · exact cont_zz.comp (cont_Csum site nb b M i).norm
  · exact continuous_const.mul (cont_edge src tgt L e)

lemma Phi_pos (L : E → G) (M : N → G) (σ : S → G) : 0 < Phi src tgt J site nb b L M σ :=
  mul_pos (Finset.prod_pos (fun _ _ => zz_pos _)) (Real.exp_pos _)

lemma log_Phi (L : E → G) (M : N → G) (σ : S → G) :
    Real.log (Phi src tgt J site nb b L M σ) = (∑ i, Lam ‖Csum site nb b M σ i‖) +
      ∑ e, J e * ((σ (src e) * L e * (σ (tgt e))⁻¹ : G) : Q).re := by
  unfold Phi
  rw [Real.log_mul (Finset.prod_pos (fun _ _ => zz_pos _)).ne' (Real.exp_pos _).ne',
    Real.log_exp, Real.log_prod (fun i _ => (zz_pos _).ne')]
  rfl

/-- Invariance of the product Haar measure: the substitution `σ = h^r B` on the free spins. -/
lemma integral_twist (ω B : S → G) (hB : ∀ s, F s → B s = ω s) (r : G)
    (g : (S → G) → ℝ) (hg : Continuous g) :
    ∫ h, g (tw r (cfg F 1 h) B) ∂(muS S) = ∫ h, g (cfg F ω h) ∂(muS S) := by
  set T : (S → G) → (S → G) := fun h s => if F s then h s else r * h s * r⁻¹ * B s with hT
  have mp : MeasurePreserving T (muS S) (muS S) := by
    refine measurePreserving_pi (fun _ => haarG) (fun _ => haarG)
      (f := fun s x => if F s then x else r * x * r⁻¹ * B s) (fun s => ?_)
    by_cases hs : F s
    · simp only [hs, if_true]; exact MeasurePreserving.id _
    · simp only [hs, if_false]
      have h := (measurePreserving_mul_right haarG (r⁻¹ * B s)).comp
        (measurePreserving_mul_left haarG r)
      have e : (fun x : G => r * x * r⁻¹ * B s)
          = (fun x => x * (r⁻¹ * B s)) ∘ (fun x => r * x) := by
        funext x; simp [mul_assoc]
      rw [e]; exact h
  have e : ∀ h, tw r (cfg F 1 h) B = cfg F ω (T h) := by
    intro h; funext s
    by_cases hs : F s
    · simp [tw, cfg, hs, hB s hs]
    · simp [tw, cfg, hs, hT]
  simp_rw [e]
  conv_rhs => rw [← mp.map_eq]
  exact (integral_map mp.measurable.aemeasurable
    (hg.comp (cont_cfg F ω)).aestronglyMeasurable).symm

lemma cont_tw (B : S → G) : Continuous (fun p : G × (S → G) => tw p.1 (cfg F 1 p.2) B) := by
  refine continuous_pi (fun s => ?_)
  have c : Continuous (fun p : G × (S → G) => cfg F 1 p.2 s) :=
    (continuous_apply s).comp ((cont_cfg F 1).comp continuous_snd)
  unfold tw
  exact ((continuous_fst.mul c).mul continuous_fst.inv).mul continuous_const

lemma cont_tw_r (H B : S → G) : Continuous (fun r : G => tw r H B) := by
  refine continuous_pi (fun s => ?_); unfold tw
  exact ((continuous_id.mul continuous_const).mul continuous_id.inv).mul continuous_const

lemma cont_int_right {Y : Type*} [TopologicalSpace Y] [FirstCountableTopology Y] [LocallyCompactSpace Y] (φ : G → Y → ℝ)
    (hφ : Continuous (Function.uncurry φ)) : Continuous (fun h => ∫ r, φ r h ∂haarG) := by
  have cs : Continuous (Function.uncurry (fun (h : Y) (r : G) => φ r h)) :=
    hφ.comp continuous_swap
  have := continuous_parametric_integral_of_continuous (μ := haarG) cs isCompact_univ
  simpa only [Measure.restrict_univ] using this

/-- The mean over `r` of the log-weight of the twisted configuration. -/
lemma mean_log_Phi (hb : ∀ n, 0 ≤ b n) (hJ : ∀ e, 0 ≤ J e) (L : E → G) (M : N → G)
    (H B : S → G) :
    Real.log (Phi src tgt J site nb b 1 1 H) + Real.log (Phi src tgt J site nb b L M B)
        - Real.log (Phi src tgt J site nb b 1 1 (1 : S → G))
      ≤ ∫ r, Real.log (Phi src tgt J site nb b L M (tw r H B)) ∂haarG := by
  have ctw : Continuous (fun r : G => tw r H B) := cont_tw_r H B
  have Is : ∀ i, Integrable (fun r : G => Lam ‖Csum site nb b M (tw r H B) i‖) haarG :=
    fun i => integrable_of_cont haarG
      (cont_Lam.comp ((cont_Csum site nb b M i).comp ctw).norm)
  have Ie : ∀ e, Integrable (fun r : G => J e *
      ((tw r H B (src e) * L e * (tw r H B (tgt e))⁻¹ : G) : Q).re) haarG :=
    fun e => integrable_of_cont haarG
      (continuous_const.mul ((cont_edge src tgt L e).comp ctw))
  simp only [log_Phi]
  rw [integral_add (integrable_finset_sum _ (fun i _ => Is i))
    (integrable_finset_sum _ (fun e _ => Ie e)), integral_finset_sum _ (fun i _ => Is i),
    integral_finset_sum _ (fun e _ => Ie e)]
  have hs : ∀ i, Lam ‖Csum site nb b 1 H i‖ + Lam ‖Csum site nb b M B i‖
      - Lam ‖Csum site nb b 1 (1 : S → G) i‖
      ≤ ∫ r : G, Lam ‖Csum site nb b M (tw r H B) i‖ ∂haarG := by
    intro i
    have h := site_ineq (Finset.univ.filter (fun n => site n = i)) b hb
      (fun n => H (nb n)) (fun n => B (nb n)) M
    have e1 : Csum site nb b 1 H i
        = ∑ n ∈ Finset.univ.filter (fun n => site n = i), b n • (H (nb n) : Q) := by
      simp [Csum, c1]
    have e2 : ‖Csum site nb b 1 (1 : S → G) i‖
        = ∑ n ∈ Finset.univ.filter (fun n => site n = i), b n := by
      have : Csum site nb b 1 (1 : S → G) i
          = (∑ n ∈ Finset.univ.filter (fun n => site n = i), b n) • (1 : Q) := by
        simp [Csum, c1, Finset.sum_smul]
      rw [this, norm_smul, norm_one, mul_one,
        Real.norm_of_nonneg (Finset.sum_nonneg (fun n _ => hb n))]
    rw [e1, e2]
    exact h
  have he : ∀ e, J e * ((H (src e) * 1 * (H (tgt e))⁻¹ : G) : Q).re
      + J e * ((B (src e) * L e * (B (tgt e))⁻¹ : G) : Q).re
      - J e * (((1 : G) * 1 * (1 : G)⁻¹ : G) : Q).re
      ≤ ∫ r : G, J e * ((tw r H B (src e) * L e * (tw r H B (tgt e))⁻¹ : G) : Q).re ∂haarG := by
    intro e
    rw [integral_const_mul]
    simp only [tw]
    rw [edge_mean]
    have p := reG_le_one (H (src e) * (H (tgt e))⁻¹)
    have q := reG_le_one (B (src e) * L e * (B (tgt e))⁻¹)
    have h1 : (((1 : G) * 1 * (1 : G)⁻¹ : G) : Q).re = 1 := by
      have : (1 : G) * 1 * (1 : G)⁻¹ = 1 := by group
      rw [this, c1]; exact Quaternion.re_one
    rw [h1, mul_one (H (src e))]
    have := mul_nonneg (hJ e) (mul_nonneg (sub_nonneg.2 p) (sub_nonneg.2 q))
    nlinarith
  have S1 := Finset.sum_le_sum (s := Finset.univ) (fun i _ => hs i)
  have S2 := Finset.sum_le_sum (s := Finset.univ) (fun e _ => he e)
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib] at S1 S2
  simp only [Pi.one_apply] at S1 S2 ⊢
  linarith

attribute [local irreducible] Phi tw cfg

/-- **Pinning theorem.** At every coupling, for every gauge field `L, M`, every boundary
condition `ω` and every configuration `B` compatible with `ω`:
`Φ_{L,M}(B) / Z_{L,M}(ω) ≤ Φ_{1,1}(1) / Z_{1,1}(1)`. -/
theorem pinning (hb : ∀ n, 0 ≤ b n) (hJ : ∀ e, 0 ≤ J e) (L : E → G) (M : N → G)
    (ω B : S → G) (hB : ∀ s, F s → B s = ω s) :
    Phi src tgt J site nb b L M B * Zf F src tgt J site nb b 1 1 1
      ≤ Phi src tgt J site nb b 1 1 (1 : S → G) * Zf F src tgt J site nb b L M ω := by
  set P := Phi (S := S) src tgt J site nb b L M with hP
  set P1 := Phi (S := S) src tgt J site nb b 1 1 with hP1
  set φ : G → (S → G) → ℝ := fun r h => Real.log (P (tw r (cfg F 1 h) B)) with hφ
  have cφ : Continuous (Function.uncurry φ) :=
    ((cont_Phi src tgt J site nb b L M).comp (cont_tw F B)).log
      (fun p => (Phi_pos src tgt J site nb b L M _).ne')
  have J2 := jensen_J2 haarG (muS S) φ cφ
  have rhs : ∫ r, ∫ h, Real.exp (φ r h) ∂(muS S) ∂haarG = Zf F src tgt J site nb b L M ω := by
    have : ∀ r, ∫ h, Real.exp (φ r h) ∂(muS S) = Zf F src tgt J site nb b L M ω := by
      intro r
      have e : ∀ h, Real.exp (φ r h) = P (tw r (cfg F 1 h) B) :=
        fun h => Real.exp_log (Phi_pos src tgt J site nb b L M _)
      simp_rw [e]
      exact integral_twist F ω B hB r P (cont_Phi src tgt J site nb b L M)
    simp [this]
  rw [rhs] at J2
  have P1pos : 0 < P1 1 := Phi_pos src tgt J site nb b 1 1 _
  have pt : ∀ h, P1 (cfg F 1 h) * (P B / P1 1) ≤ Real.exp (∫ r, φ r h ∂haarG) := by
    intro h
    have m := mean_log_Phi src tgt J site nb b hb hJ L M (cfg F 1 h) B
    have e : P1 (cfg F 1 h) * (P B / P1 1)
        = Real.exp (Real.log (P1 (cfg F 1 h)) + Real.log (P B) - Real.log (P1 1)) := by
      have a1 : 0 < P1 (cfg F 1 h) := Phi_pos src tgt J site nb b 1 1 _
      have a2 : 0 < P B := Phi_pos src tgt J site nb b L M _
      rw [Real.exp_sub, Real.exp_add, Real.exp_log a1, Real.exp_log a2, Real.exp_log P1pos,
        mul_div_assoc]
    rw [e]
    exact Real.exp_le_exp.2 m
  have I1 : Integrable (fun h => P1 (cfg F 1 h) * (P B / P1 1)) (muS S) :=
    integrable_of_cont (muS S)
      (((cont_Phi src tgt J site nb b 1 1).comp (cont_cfg F 1)).mul continuous_const)
  have I2 : Integrable (fun h => Real.exp (∫ r, φ r h ∂haarG)) (muS S) := by
    exact integrable_of_cont (muS S) (Real.continuous_exp.comp (cont_int_right φ cφ))
  have h := (integral_mono I1 I2 pt).trans J2
  rw [integral_mul_const] at h
  change Zf F src tgt J site nb b 1 1 1 * (P B / P1 1) ≤ Zf F src tgt J site nb b L M ω at h
  rw [mul_div_assoc', div_le_iff₀ P1pos] at h
  linarith

/-- **Comparison theorem** (couplings of any sign). With `κ_e = Re (B_x L_e B_y⁻¹)` for any `B`
compatible with `ω`: the untwisted system with couplings `J κ` and boundary `1` has a smaller
partition function than the system in the gauge field `L` with couplings `J` and boundary `ω`. -/
theorem comparison (L : E → G) (ω B : S → G) (hB : ∀ s, F s → B s = ω s) :
    ∫ h, Real.exp (∑ e, J e * ((B (src e) * L e * (B (tgt e))⁻¹ : G) : Q).re
          * ((cfg F 1 h (src e) * (cfg F 1 h (tgt e))⁻¹ : G) : Q).re) ∂(muS S)
      ≤ ∫ h, Real.exp (∑ e, J e *
          ((cfg F ω h (src e) * L e * (cfg F ω h (tgt e))⁻¹ : G) : Q).re) ∂(muS S) := by
  set g : (S → G) → ℝ := fun σ => ∑ e, J e *
    ((σ (src e) * L e * (σ (tgt e))⁻¹ : G) : Q).re with hg
  have cg : Continuous g :=
    continuous_finset_sum _ (fun e _ => continuous_const.mul (cont_edge src tgt L e))
  set φ : G → (S → G) → ℝ := fun r h => g (tw r (cfg F 1 h) B) with hφ
  have cφ : Continuous (Function.uncurry φ) := cg.comp (cont_tw F B)
  have J2 := jensen_J2 haarG (muS S) φ cφ
  have rhs : ∫ r, ∫ h, Real.exp (φ r h) ∂(muS S) ∂haarG
      = ∫ h, Real.exp (g (cfg F ω h)) ∂(muS S) := by
    have : ∀ r, ∫ h, Real.exp (φ r h) ∂(muS S) = ∫ h, Real.exp (g (cfg F ω h)) ∂(muS S) :=
      fun r => integral_twist F ω B hB r (fun σ => Real.exp (g σ))
        (Real.continuous_exp.comp cg)
    simp [this]
  rw [rhs] at J2
  refine le_trans (le_of_eq (congrArg _ (funext (fun h => ?_)))) J2
  congr 1
  have I : ∀ e, Integrable (fun r : G => J e * ((tw r (cfg F 1 h) B (src e) * L e *
      (tw r (cfg F 1 h) B (tgt e))⁻¹ : G) : Q).re) haarG := by
    intro e
    refine integrable_of_cont haarG (continuous_const.mul ((cont_edge src tgt L e).comp ?_))
    exact cont_tw_r (cfg F 1 h) B
  show _ = ∫ r, ∑ e, J e * ((tw r (cfg F 1 h) B (src e) * L e *
      (tw r (cfg F 1 h) B (tgt e))⁻¹ : G) : Q).re ∂haarG
  rw [integral_finset_sum _ (fun e _ => I e)]
  refine Finset.sum_congr rfl (fun e _ => ?_)
  rw [integral_const_mul]
  simp only [tw]
  rw [edge_mean]; ring
end

end YM.MK

#print axioms YM.MK.pinning
#print axioms YM.MK.comparison

