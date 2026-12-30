import ZF_Haar

/-! # Averages over the unit quaternions (Haar probability `haarG`)

* `integral_conj_mul_re` (P): the average of `Re (r x r⁻¹ y)` over `r` is `Re x · Re y`.
* `zz t = ∫ exp (t · Re g)`, `Lam = log ∘ zz`: convex, even, monotone on `[0,∞)`.
* `Lam_comparison` (C), `gibbs_J1`, `jensen_J2`. -/

open MeasureTheory

namespace YM.MK

lemma cm (a b : G) : ((a * b : G) : Q) = (a : Q) * (b : Q) := rfl
lemma c1 : ((1 : G) : Q) = 1 := rfl
lemma ci (a : G) : ((a⁻¹ : G) : Q) = star (a : Q) := by
  show (a : Q)⁻¹ = star (a : Q)
  have h : Quaternion.normSq (a : Q) = 1 := by
    rw [Quaternion.normSq_eq_norm_mul_self, norm_coe]; ring
  exact inv_eq_of_mul_eq_one_right (by rw [Quaternion.self_mul_star, h]; simp)
lemma mul_star_G (a : G) : (a : Q) * star (a : Q) = 1 := by
  rw [← ci, ← cm, mul_inv_cancel]; rfl
lemma star_mul_G (a : G) : star (a : Q) * (a : Q) = 1 := by
  rw [← ci, ← cm, inv_mul_cancel]; rfl

lemma re_mul_comm' (a b : Q) : (a * b).re = (b * a).re := by
  simp [Quaternion.re_mul]; ring

lemma continuous_coeG : Continuous (fun g : G => (g : Q)) := continuous_subtype_val

/-- `Re (r x r⁻¹) = Re x`. -/
lemma conj_re (r : G) (x : Q) : ((r : Q) * x * star (r : Q)).re = x.re := by
  rw [re_mul_comm', ← mul_assoc, star_mul_G, one_mul]

def qJ : Q := ⟨0, 0, 1, 0⟩

/-- The average of the conjugates of `x` is the real number `Re x`. -/
lemma integral_conj (x : Q) :
    ∫ r : G, (r : Q) * x * star (r : Q) ∂haarG = ((x.re : ℝ) : Q) := by
  set f : G → Q := fun r => (r : Q) * x * star (r : Q) with hf
  have cf : Continuous f := (continuous_coeG.mul continuous_const).mul continuous_coeG.star
  have If : Integrable f haarG := cf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace f)
  set m := ∫ r : G, f r ∂haarG with hm
  have inv : ∀ s : G, (s : Q) * m * star (s : Q) = m := by
    intro s
    have e : ∀ r : G, (s : Q) * f r * star (s : Q) = f (s * r) := by
      intro r; simp only [hf, cm, star_mul, mul_assoc]
    have I2 : Integrable (fun r => (s : Q) * f r) haarG := If.const_mul _
    rw [hm, ← integral_const_mul_of_integrable If, ← integral_mul_const_of_integrable I2]
    simp_rw [e]
    exact integral_mul_left_eq_self f s
  have comm : ∀ s : G, (s : Q) * m = m * (s : Q) := by
    intro s
    conv_rhs => rw [← inv s]
    rw [mul_assoc, star_mul_G, mul_one]
  have hI : ‖qI‖ = 1 := by rw [norm_one_iff]; simp [qI]
  have hJ : ‖qJ‖ = 1 := by rw [norm_one_iff]; simp [qJ]
  have h1 := comm ⟨qI, by simpa using hI⟩
  have h2 := comm ⟨qJ, by simpa using hJ⟩
  have hre : m.re = x.re := by
    have := ContinuousLinearMap.integral_comp_comm
      (⟨(QuaternionAlgebra.reₗ (-1 : ℝ) 0 (-1)), Quaternion.continuous_re⟩ : Q →L[ℝ] ℝ) If
    change (∫ r, (f r).re ∂haarG) = m.re at this
    rw [← this]
    rw [integral_congr_ae (Filter.Eventually.of_forall
      (fun r => show (f r).re = x.re from conj_re r x))]
    simp
  have a1 := congrArg (fun q : Q => q.imJ) h1
  have a2 := congrArg (fun q : Q => q.imK) h1
  have a3 := congrArg (fun q : Q => q.imK) h2
  simp [Quaternion.imJ_mul, Quaternion.imK_mul, qI, qJ] at a1 a2 a3
  rw [← hre]
  ext
  · simp
  · simp; linarith
  · simp; linarith
  · simp; linarith

/-- **(P)** The Haar average of `Re (r x r⁻¹ y)` is `Re x · Re y`. -/
theorem integral_conj_mul_re (x y : Q) :
    ∫ r : G, (((r : Q) * x * star (r : Q)) * y).re ∂haarG = x.re * y.re := by
  set f : G → Q := fun r => (r : Q) * x * star (r : Q) with hf
  have cf : Continuous f := (continuous_coeG.mul continuous_const).mul continuous_coeG.star
  have If : Integrable f haarG := cf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace f)
  have I2 : Integrable (fun r => f r * y) haarG := If.mul_const _
  have := ContinuousLinearMap.integral_comp_comm
    (⟨(QuaternionAlgebra.reₗ (-1 : ℝ) 0 (-1)), Quaternion.continuous_re⟩ : Q →L[ℝ] ℝ) I2
  change (∫ r, (f r * y).re ∂haarG) = (∫ r, f r * y ∂haarG).re at this
  rw [this, integral_mul_const_of_integrable If, hf, integral_conj, Quaternion.coe_mul_eq_smul]
  simp

/-! ### The one-link integral -/

/-- `zz t = ∫ exp (t · Re g) dg`. -/
noncomputable def zz (t : ℝ) : ℝ := ∫ g : G, Real.exp (t * (g : Q).re) ∂haarG

/-- `Λ = log zz`. -/
noncomputable def Lam (t : ℝ) : ℝ := Real.log (zz t)

lemma cont_zz_int (t : ℝ) : Continuous (fun g : G => Real.exp (t * (g : Q).re)) :=
  Real.continuous_exp.comp (continuous_const.mul (Quaternion.continuous_re.comp continuous_coeG))

lemma zz_pos (t : ℝ) : 0 < zz t := by
  unfold zz
  exact integral_exp_pos (integrable_of_cont haarG (cont_zz_int t))

lemma zz_zero : zz 0 = 1 := by simp [zz]

lemma zz_neg (t : ℝ) : zz (-t) = zz t := by
  unfold zz
  have hm : ‖(-1 : Q)‖ = 1 := by simp
  set n : G := ⟨-1, by simpa using hm⟩ with hn
  rw [← integral_mul_right_eq_self (μ := haarG) (fun g : G => Real.exp (t * (g : Q).re)) n]
  congr 1; funext g
  have : ((g * n : G) : Q) = -(g : Q) := by rw [cm, hn]; simp
  rw [this, Quaternion.re_neg]; ring_nf

/-- `∫ exp (Re (g q)) dg = zz ‖q‖`. -/
theorem integral_exp_mul_re (q : Q) :
    ∫ g : G, Real.exp ((g : Q) * q).re ∂haarG = zz ‖q‖ := by
  by_cases hq : q = 0
  · have : ∀ g : G, ((g : Q) * q).re = 0 := fun g => by rw [hq, mul_zero]; rfl
    simp [this, hq, zz_zero]
    rfl
  have hn : ‖q‖ ≠ 0 := norm_ne_zero_iff.2 hq
  have hu : ‖(‖q‖⁻¹ : ℝ) • q‖ = 1 := by
    rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hn]
  set u : G := ⟨(‖q‖⁻¹ : ℝ) • q, by simpa using hu⟩ with hudef
  unfold zz
  rw [← integral_mul_right_eq_self (μ := haarG) (fun g : G => Real.exp (‖q‖ * (g : Q).re)) u]
  congr 1; funext g
  have : ((g * u : G) : Q) = (‖q‖⁻¹ : ℝ) • ((g : Q) * q) := by
    rw [cm, hudef]; exact mul_smul_comm _ _ _
  rw [this, Quaternion.re_smul, smul_eq_mul, ← mul_assoc, mul_inv_cancel₀ hn, one_mul]

lemma Lam_zero : Lam 0 = 0 := by simp [Lam, zz_zero]

lemma Lam_neg (t : ℝ) : Lam (-t) = Lam t := by simp [Lam, zz_neg]

/-- `Λ` is convex. -/
theorem Lam_convex : ConvexOn ℝ Set.univ Lam := by
  refine ⟨convex_univ, ?_⟩
  intro x _ y _ a b ha hb hab
  simp only [smul_eq_mul]
  set c := a * Lam x + b * Lam y with hc
  have key : zz (a * x + b * y) ≤ Real.exp c := by
    have hpt : ∀ g : G, Real.exp ((a * x + b * y) * (g : Q).re) ≤
        Real.exp c * (a * (Real.exp (x * (g : Q).re) / zz x)
          + b * (Real.exp (y * (g : Q).re) / zz y)) := by
      intro g
      have h := convexOn_exp.2 (Set.mem_univ (x * (g : Q).re - Lam x))
        (Set.mem_univ (y * (g : Q).re - Lam y)) ha hb hab
      simp only [smul_eq_mul] at h
      have ex : ∀ z, Real.exp (z * (g : Q).re - Lam z) = Real.exp (z * (g : Q).re) / zz z := by
        intro z; rw [Real.exp_sub, Lam, Real.exp_log (zz_pos z)]
      rw [ex, ex] at h
      have e : (a * x + b * y) * (g : Q).re
          = c + (a * (x * (g : Q).re - Lam x) + b * (y * (g : Q).re - Lam y)) := by
        rw [hc]; ring
      rw [e, Real.exp_add]
      exact mul_le_mul_of_nonneg_left h (Real.exp_pos _).le
    have I : ∀ z, Integrable (fun g : G => Real.exp (z * (g : Q).re)) haarG :=
      fun z => integrable_of_cont haarG (cont_zz_int z)
    have Ix : Integrable (fun g : G => a * (Real.exp (x * (g : Q).re) / zz x)) haarG :=
      ((I x).div_const _).const_mul _
    have Iy : Integrable (fun g : G => b * (Real.exp (y * (g : Q).re) / zz y)) haarG :=
      ((I y).div_const _).const_mul _
    have Ixy : Integrable (fun g : G => a * (Real.exp (x * (g : Q).re) / zz x)
        + b * (Real.exp (y * (g : Q).re) / zz y)) haarG := Ix.add Iy
    have h := integral_mono (I (a * x + b * y)) (Ixy.const_mul (Real.exp c)) hpt
    rw [integral_const_mul, integral_add Ix Iy, integral_const_mul, integral_const_mul,
      integral_div, integral_div] at h
    change zz _ ≤ Real.exp c * (a * (zz x / zz x) + b * (zz y / zz y)) at h
    rwa [div_self (zz_pos x).ne', div_self (zz_pos y).ne', mul_one, mul_one, hab, mul_one] at h
  have := Real.log_le_log (zz_pos _) key
  rwa [Real.log_exp] at this

/-- Two points inside `[s,t]` with the same sum: convexity. -/
lemma convex_major {f : ℝ → ℝ} (hf : ConvexOn ℝ Set.univ f) {s t x y : ℝ}
    (hs : s ≤ x) (ht : x ≤ t) (he : s + t = x + y) : f x + f y ≤ f s + f t := by
  rcases eq_or_lt_of_le (hs.trans ht) with h | h
  · have hx : x = s := by linarith
    have hy : y = t := by linarith
    rw [hx, hy]
  have hd : t - s ≠ 0 := by linarith
  set a := (x - s) / (t - s) with ha
  have a0 : 0 ≤ a := div_nonneg (by linarith) (by linarith)
  have a1 : a ≤ 1 := by rw [ha, div_le_one (by linarith)]; linarith
  have ex : (1 - a) * s + a * t = x := by rw [ha]; field_simp; ring
  have ey : a * s + (1 - a) * t = y := by
    have : y = s + t - x := by linarith
    rw [this, ← ex]; ring
  have h1 := hf.2 (Set.mem_univ s) (Set.mem_univ t) (sub_nonneg.2 a1) a0 (by ring)
  have h2 := hf.2 (Set.mem_univ s) (Set.mem_univ t) a0 (sub_nonneg.2 a1) (by ring)
  simp only [smul_eq_mul] at h1 h2
  rw [ex] at h1; rw [ey] at h2
  linarith

/-- `Λ` is monotone on `[0,∞)`. -/
theorem Lam_mono {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) : Lam x ≤ Lam y := by
  have h := convex_major Lam_convex (s := -y) (t := y) (x := x) (y := -x)
    (by linarith) hxy (by ring)
  rw [Lam_neg, Lam_neg] at h
  linarith

/-- **(C)** -/
theorem Lam_comparison {x y b : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) (hxb : x ≤ b) (hyb : y ≤ b) :
    Lam x + Lam y ≤ Lam (max 0 (x + y - b)) + Lam b := by
  rcases le_total 0 (x + y - b) with h | h
  · rw [max_eq_right h]
    exact convex_major Lam_convex (by linarith) hxb (by ring)
  · rw [max_eq_left h]
    have h1 := convex_major Lam_convex (s := 0) (t := x + y) (x := x) (y := y)
      hx (by linarith) (by ring)
    have h2 := Lam_mono (add_nonneg hx hy) (show x + y ≤ b by linarith)
    linarith

/-! ### Gibbs–Bogoliubov and Jensen -/

section
variable {R X : Type*} [TopologicalSpace R] [CompactSpace R] [MeasurableSpace R] [BorelSpace R]
  [SecondCountableTopology R] [T2Space R] [TopologicalSpace X] [T2Space X] [CompactSpace X] [MeasurableSpace X]
  [BorelSpace X] [SecondCountableTopology X]
  (ν : Measure R) [IsProbabilityMeasure ν]

/-- **(J1)** `log ∫ exp (∫ f(r,u) dr) du ≤ ∫ log (∫ exp f(r,u) du) dr`. -/
theorem gibbs_J1 (μ : Measure X) [IsProbabilityMeasure μ] (f : R → X → ℝ)
    (hf : Continuous (Function.uncurry f)) :
    Real.log (∫ u, Real.exp (∫ r, f r u ∂ν) ∂μ) ≤
      ∫ r, Real.log (∫ u, Real.exp (f r u) ∂μ) ∂ν := by
  set g : X → ℝ := fun u => ∫ r, f r u ∂ν with hg
  have hfs : Continuous (Function.uncurry (fun (u : X) (r : R) => f r u)) :=
    hf.comp continuous_swap
  have cg : Continuous g := by
    have := continuous_parametric_integral_of_continuous (μ := ν) hfs isCompact_univ
    simpa only [Measure.restrict_univ] using this
  have cf : ∀ r, Continuous (f r) := fun r => hf.comp (Continuous.prodMk_right r)
  have ceg : Continuous (fun u => Real.exp (g u)) := Real.continuous_exp.comp cg
  set Z := ∫ u, Real.exp (g u) ∂μ with hZ
  have Zpos : 0 < Z := integral_exp_pos (integrable_of_cont μ ceg)
  set w : X → ℝ := fun u => Real.exp (g u) / Z with hw
  have cw : Continuous w := ceg.div_const _
  have w0 : ∀ u, 0 ≤ w u := fun u => div_nonneg (Real.exp_pos _).le Zpos.le
  have w1 : ∫ u, w u ∂μ = 1 := by
    simp only [hw]; rw [integral_div, ← hZ, div_self Zpos.ne']
  have cF : Continuous (Function.uncurry (fun (r : R) (u : X) => (f r u - g u) * w u)) :=
    (hf.sub (cg.comp continuous_snd)).mul (cw.comp continuous_snd)
  set c : R → ℝ := fun r => ∫ u, (f r u - g u) * w u ∂μ with hc
  have cc : Continuous c := by
    have := continuous_parametric_integral_of_continuous (μ := μ) cF isCompact_univ
    simpa only [Measure.restrict_univ] using this
  have hr : ∀ r, Real.log Z + c r ≤ Real.log (∫ u, Real.exp (f r u) ∂μ) := by
    intro r
    have I1 : Integrable (fun u => (f r u - g u) * w u) μ :=
      integrable_of_cont μ (((cf r).sub cg).mul cw)
    have I2 : Integrable (fun u => Real.exp (f r u - g u) * w u) μ :=
      integrable_of_cont μ ((Real.continuous_exp.comp ((cf r).sub cg)).mul cw)
    have Iw : Integrable w μ := integrable_of_cont μ cw
    have Ih : Integrable (fun u => (f r u - g u) * w u + (1 - c r) * w u) μ :=
      I1.add (Iw.const_mul _)
    have hpt : ∀ u, (f r u - g u) * w u + (1 - c r) * w u ≤
        Real.exp (-c r) * (Real.exp (f r u - g u) * w u) := by
      intro u
      have h := Real.add_one_le_exp (f r u - g u - c r)
      have h' := mul_le_mul_of_nonneg_right h (w0 u)
      have e : Real.exp (f r u - g u - c r) = Real.exp (-c r) * Real.exp (f r u - g u) := by
        rw [← Real.exp_add]; ring_nf
      rw [e] at h'
      linarith
    have h := integral_mono Ih (I2.const_mul _) hpt
    rw [integral_add I1 (Iw.const_mul _), integral_const_mul, integral_const_mul, w1] at h
    change c r + (1 - c r) * 1 ≤ _ at h
    have e2 : ∫ u, Real.exp (f r u - g u) * w u ∂μ = (∫ u, Real.exp (f r u) ∂μ) / Z := by
      rw [← integral_div]; congr 1; funext u
      simp only [hw]; rw [Real.exp_sub]; field_simp
    rw [e2] at h
    have Pf : 0 < ∫ u, Real.exp (f r u) ∂μ :=
      integral_exp_pos (integrable_of_cont μ (Real.continuous_exp.comp (cf r)))
    have h3 : Real.exp (c r) ≤ (∫ u, Real.exp (f r u) ∂μ) / Z := by
      have : (1 : ℝ) ≤ Real.exp (-c r) * ((∫ u, Real.exp (f r u) ∂μ) / Z) := by linarith
      rw [Real.exp_neg, inv_mul_eq_div, one_le_div (Real.exp_pos _)] at this
      exact this
    have h4 := Real.log_le_log (Real.exp_pos _) h3
    rw [Real.log_exp, Real.log_div Pf.ne' Zpos.ne'] at h4
    linarith
  have c0 : ∫ r, c r ∂ν = 0 := by
    have Ip : Integrable (Function.uncurry (fun (r : R) (u : X) => (f r u - g u) * w u))
        (ν.prod μ) := integrable_of_cont (ν.prod μ) cF
    rw [hc, integral_integral_swap Ip]
    have : ∀ u, ∫ r, (f r u - g u) * w u ∂ν = 0 := by
      intro u
      have I : Integrable (fun r => f r u) ν :=
        integrable_of_cont ν (hf.comp (Continuous.prodMk_left u))
      rw [integral_mul_const, integral_sub I (integrable_const _)]
      simp [hg]
    simp [this]
  have Il : Integrable (fun r => Real.log (∫ u, Real.exp (f r u) ∂μ)) ν := by
    refine integrable_of_cont ν (Continuous.log ?_ (fun r =>
      (integral_exp_pos (integrable_of_cont μ (Real.continuous_exp.comp (cf r)))).ne'))
    have := continuous_parametric_integral_of_continuous (μ := μ)
      (f := fun (r : R) (u : X) => Real.exp (f r u)) (Real.continuous_exp.comp hf) isCompact_univ
    simpa only [Measure.restrict_univ] using this
  have Ic : Integrable c ν := integrable_of_cont ν cc
  have h := integral_mono (f := fun r => Real.log Z + c r) ((integrable_const _).add Ic) Il hr
  rw [integral_add (integrable_const _) Ic, c0] at h
  simpa using h

/-- **(J2)** `∫ exp (∫ φ(r,h) dr) dh ≤ ∫∫ exp φ(r,h) dh dr`. -/
theorem jensen_J2 (μ : Measure X) [IsFiniteMeasure μ] (φ : R → X → ℝ)
    (hφ : Continuous (Function.uncurry φ)) :
    ∫ h, Real.exp (∫ r, φ r h ∂ν) ∂μ ≤ ∫ r, ∫ h, Real.exp (φ r h) ∂μ ∂ν := by
  have ce : Continuous (Function.uncurry (fun (r : R) (h : X) => Real.exp (φ r h))) :=
    Real.continuous_exp.comp hφ
  have Ip : Integrable (Function.uncurry (fun (r : R) (h : X) => Real.exp (φ r h)))
      (ν.prod μ) := integrable_of_cont (ν.prod μ) ce
  rw [integral_integral_swap Ip]
  have cs : Continuous (Function.uncurry (fun (h : X) (r : R) => φ r h)) :=
    hφ.comp continuous_swap
  have c1' : Continuous (fun h => ∫ r, φ r h ∂ν) := by
    have := continuous_parametric_integral_of_continuous (μ := ν) cs isCompact_univ
    simpa only [Measure.restrict_univ] using this
  have c2' : Continuous (fun h => ∫ r, Real.exp (φ r h) ∂ν) := by
    have := continuous_parametric_integral_of_continuous (μ := ν)
      (f := fun (h : X) (r : R) => Real.exp (φ r h)) (Real.continuous_exp.comp cs) isCompact_univ
    simpa only [Measure.restrict_univ] using this
  refine integral_mono (integrable_of_cont μ (Real.continuous_exp.comp c1'))
    (integrable_of_cont μ c2') (fun h => ?_)
  have cr : Continuous (fun r => φ r h) := hφ.comp (Continuous.prodMk_left h)
  exact convexOn_exp.map_integral_le Real.continuous_exp.continuousOn isClosed_univ
    (Filter.Eventually.of_forall fun _ => Set.mem_univ _) (integrable_of_cont ν cr)
    (integrable_of_cont ν (Real.continuous_exp.comp cr))
end

end YM.MK

#print axioms YM.MK.integral_conj_mul_re
#print axioms YM.MK.integral_exp_mul_re
#print axioms YM.MK.Lam_comparison
#print axioms YM.MK.gibbs_J1
#print axioms YM.MK.jensen_J2
