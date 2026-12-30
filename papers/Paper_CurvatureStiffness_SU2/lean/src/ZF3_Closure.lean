import ZF3_Base

open MeasureTheory

namespace YM.MK

variable (μ : Measure G) [IsProbabilityMeasure μ]

private lemma bound_closed_product {E : Type} [NormedAddCommGroup E]
    {F : Q × G → E} (h : Continuous F) (x : Q) :
    ∃ C : ℝ, ∀ V : G, ∀ y ∈ Metric.ball x 1, ‖F (y, V)‖ ≤ C := by
  obtain ⟨C, hC⟩ := ((isCompact_closedBall x (1 : ℝ)).prod
    (isCompact_univ (X := G))).exists_bound_of_continuousOn h.continuousOn
  exact ⟨C, fun V y hy => hC (y, V) ⟨Metric.ball_subset_closedBall hy, Set.mem_univ _⟩⟩

private lemma integrable_slice {E : Type} [NormedAddCommGroup E]
    {F : Q × Q → E} (h : Continuous F) (x : Q) :
    Integrable (fun V : G => F (x, V)) μ :=
  (h.comp ((Continuous.prodMk_right x).comp continuous_subtype_val)).integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)

/-- Dérivation en la première variable sous l'intégrale sur la sphère compacte. -/
private lemma smooth_integral_sphere {E : Type} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [CompleteSpace E] {n : ℕ} {F : Q × Q → E} (hF : ContDiff ℝ n F) :
    ContDiff ℝ n (fun x : Q => ∫ V : G, F (x, V) ∂μ) := by
  induction n generalizing E with
  | zero =>
    have hc : Continuous (fun p : Q × G => F (p.1, p.2)) :=
      hF.continuous.comp (continuous_fst.prodMk (continuous_subtype_val.comp continuous_snd))
    rw [Nat.cast_zero, contDiff_zero]
    simpa only [Measure.restrict_univ] using
      (continuous_parametric_integral_of_continuous (μ := μ)
        (f := fun x (V : G) => F (x, V)) hc isCompact_univ)
  | succ n ih =>
    rw [Nat.cast_succ] at hF ⊢
    let D : Q × Q → Q →L[ℝ] E :=
      fun z => (fderiv ℝ F z).comp (ContinuousLinearMap.inl ℝ Q Q)
    have hD : ContDiff ℝ n D := (hF.fderiv_right le_rfl).clm_comp contDiff_const
    have hc : Continuous (fun p : Q × G => D (p.1, p.2)) :=
      hD.continuous.comp (continuous_fst.prodMk (continuous_subtype_val.comp continuous_snd))
    have hd : ∀ x : Q, HasFDerivAt (fun y : Q => ∫ V : G, F (y, V) ∂μ)
        (∫ V : G, D (x, V) ∂μ) x := by
      intro x
      obtain ⟨C, hC⟩ := bound_closed_product (E := Q →L[ℝ] E) hc x
      have hI := integrable_slice μ hF.continuous
      have hJ := integrable_slice μ (E := Q →L[ℝ] E) hD.continuous x
      refine (hasFDerivAt_integral_of_dominated_of_fderiv_le (μ := μ)
        (F := fun y (V : G) => F (y, V)) (F' := fun y (V : G) => D (y, V))
        (x₀ := x) (s := Metric.ball x 1) (bound := fun _ => C) (Metric.ball_mem_nhds _ one_pos)
        (Filter.Eventually.of_forall fun y => (hI y).aestronglyMeasurable) (hI x)
        hJ.aestronglyMeasurable (Filter.Eventually.of_forall hC)
        (integrable_const C) (Filter.Eventually.of_forall fun V y _ => ?_))
      exact ((hF.differentiable (by simp) (y, V)).hasFDerivAt).comp y
        ((hasFDerivAt_id y).prodMk (hasFDerivAt_const (V : Q) y))
    refine contDiff_succ_iff_fderiv.2 ⟨fun x => (hd x).differentiableAt, ?_, ?_⟩
    · simp
    · rw [show fderiv ℝ (fun y : Q => ∫ V : G, F (y, V) ∂μ) = fun x =>
          ∫ V : G, D (x, V) ∂μ from funext fun x => (hd x).fderiv]
      exact ih hD

/-- La réflexion normale à `p - q` envoie `p` sur `q` et fixe le réel. -/
private lemma reflection_unit {p q : Q} (hp : ‖p‖ = 1) (hq : ‖q‖ = 1) (he : p.re = q.re)
    (hne : p ≠ q) : ∃ a : G, q * (a : Q) = (a : Q) * star p := by
  have hn : ‖‖p - q‖⁻¹ • (p - q)‖ = 1 := by
    rw [norm_smul, Real.norm_eq_abs, abs_inv, abs_norm, inv_mul_cancel₀]
    exact norm_ne_zero_iff.mpr (sub_ne_zero.mpr hne)
  refine ⟨⟨‖p - q‖⁻¹ • (p - q), by simpa using hn⟩, ?_⟩
  change q * (‖p - q‖⁻¹ • (p - q)) = (‖p - q‖⁻¹ • (p - q)) * star p
  rw [mul_smul_comm, smul_mul_assoc]
  congr 1
  have hs : p - q = star q - star p := by
    rw [Quaternion.star_eq_two_re_sub, Quaternion.star_eq_two_re_sub, he]
    abel
  calc
    q * (p - q) = q * star q - q * star p := by rw [hs, mul_sub]
    _ = (p - q) * star p := by
      rw [sub_mul, Quaternion.self_mul_star, Quaternion.self_mul_star,
        Quaternion.normSq_eq_norm_mul_self, Quaternion.normSq_eq_norm_mul_self, hq, hp]

variable [μ.IsMulRightInvariant] [μ.IsMulLeftInvariant] [μ.IsInvInvariant]

private lemma central_conv2 {f : Q → ℝ} (hf : Adm f) : Central (conv2 μ f f) := by
  intro p q hp hq he
  by_cases hn : p = q
  · rw [hn]
  obtain ⟨a, ha⟩ := reflection_unit hp hq he hn
  let F : G → ℝ := fun V => f (V : Q) * f (star (V : Q) * q)
  have HI : (∫ V : G, F (a * V⁻¹ * a⁻¹) ∂μ) = conv2 μ f f q := by
    calc
      _ = ∫ V : G, F (a * V * a⁻¹) ∂μ := integral_inv_eq_self (fun V => F (a * V * a⁻¹)) μ
      _ = ∫ V : G, F (V * a⁻¹) ∂μ := integral_mul_left_eq_self (fun V => F (V * a⁻¹)) a
      _ = _ := integral_mul_right_eq_self F a⁻¹
  rw [← HI]
  refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
  have ca : star (a : Q) * (a : Q) = 1 := by
    rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, norm_coe, one_mul,
      Quaternion.coe_one]
  have cy : ∀ w : Q, ‖w‖ = 1 → f ((a : Q) * w) = f (w * (a : Q)) :=
    fun w hw => f3_cyclic hf (norm_coe a) hw
  change f (V : Q) * f (star (V : Q) * p) =
    f ((a : Q) * (↑(V⁻¹) : Q) * (↑(a⁻¹) : Q)) *
      f (star ((a : Q) * (↑(V⁻¹) : Q) * (↑(a⁻¹) : Q)) * q)
  rw [f3_inv_coe, f3_inv_coe]
  congr 1
  · rw [mul_assoc, cy _ (by simp only [norm_mul, norm_star, norm_coe, one_mul]),
      mul_assoc, ca, mul_one]
    exact hf.central _ _ (norm_coe V) (by rw [norm_star, norm_coe]) (Quaternion.re_star _).symm
  · rw [star_mul, star_mul, star_star, star_star, mul_assoc,
      cy _ (by simp only [norm_mul, norm_star, norm_coe, one_mul, hq]), mul_assoc, ha,
      mul_assoc, ← mul_assoc (star (a : Q)), ca, one_mul]
    apply hf.central
    · rw [norm_mul, norm_star, norm_coe, hp, one_mul]
    · rw [norm_mul, norm_star, norm_coe, hp, one_mul]
    · simp <;> ring

/-- La convolution de deux copies d'une fonction admissible est admissible. -/
theorem conv2_adm {f : Q → ℝ} (hf : Adm f) : Adm (conv2 μ f f) := by
  refine ⟨?_, fun _ hU => conv2_pos μ hf hf hU, central_conv2 μ hf⟩
  have h : ContDiff ℝ 2 (fun p : Q × Q => f p.2 * f (star p.2 * p.1)) :=
    (hf.smooth.comp contDiff_snd).mul (hf.smooth.comp
      ((f3_starL.contDiff.comp contDiff_snd).mul contDiff_fst))
  unfold conv2
  simpa only [Nat.cast_ofNat] using smooth_integral_sphere μ (n := 2)
    (F := fun p : Q × Q => f p.2 * f (star p.2 * p.1)) (by simpa only [Nat.cast_ofNat] using h)

#print axioms conv2_adm
end YM.MK
