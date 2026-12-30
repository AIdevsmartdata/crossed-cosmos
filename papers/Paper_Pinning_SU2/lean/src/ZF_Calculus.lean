import ZF_Geometry

/-! Module F2: integration by parts on the unit quaternions and the lower bound of `E_w F`. -/

open Real MeasureTheory

namespace YM.MK

noncomputable instance : MeasurableSpace Q := borel Q
instance : BorelSpace Q := ⟨rfl⟩

/-- The group `SU(2)`, as the unit quaternions. -/
abbrev G := Metric.sphere (0 : Q) 1

lemma norm_coe (V : G) : ‖(V : Q)‖ = 1 := by simpa using V.2

/-- The one-parameter subgroup as elements of the group. -/
noncomputable def grot (X : Q) (hX : UnitIm X) (t : ℝ) : G :=
  ⟨rot X t, by simpa using norm_rot hX t⟩

lemma coe_mul_grot (V : G) (X : Q) (hX : UnitIm X) (t : ℝ) :
    ((V * grot X hX t : G) : Q) = (V : Q) * rot X t := rfl

/-- Derivative along `V exp (t Y)`. -/
noncomputable def Dv (Y : Q) (φ : Q → ℝ) (V : Q) : ℝ := fderiv ℝ φ V (V * Y)

lemma UnitIm.mul_self {Y : Q} (hY : UnitIm Y) : Y * Y = -1 := by
  rw [← sq, Quaternion.sq_eq_neg_normSq.2 hY.re, Quaternion.normSq_eq_norm_mul_self, hY.norm,
    mul_one, Quaternion.coe_one]

lemma hasDerivAt_rot {Y : Q} (hY : UnitIm Y) (t : ℝ) : HasDerivAt (rot Y) (rot Y t * Y) t := by
  have h1 : HasDerivAt (fun t : ℝ => Real.cos t • (1 : Q) + Real.sin t • Y)
      ((-Real.sin t) • (1 : Q) + Real.cos t • Y) t :=
    ((Real.hasDerivAt_cos t).smul_const (1 : Q)).add ((Real.hasDerivAt_sin t).smul_const Y)
  have e : ∀ s : ℝ, rot Y s = Real.cos s • (1 : Q) + Real.sin s • Y := by
    intro s; unfold rot; rw [← Quaternion.coe_mul_eq_smul (Real.cos s) (1 : Q), mul_one]
  have e' : rot Y = fun t : ℝ => Real.cos t • (1 : Q) + Real.sin t • Y := funext e
  have v : rot Y t * Y = (-Real.sin t) • (1 : Q) + Real.cos t • Y := by
    rw [e, add_mul, smul_mul_assoc, smul_mul_assoc, one_mul, hY.mul_self, smul_neg, neg_smul,
      add_comm]
  rw [v, e']
  exact h1

lemma hasDerivAt_along {Y : Q} (hY : UnitIm Y) {φ : Q → ℝ} (hφ : Differentiable ℝ φ)
    (V : Q) (t : ℝ) :
    HasDerivAt (fun t => φ (V * rot Y t)) (Dv Y φ (V * rot Y t)) t := by
  have h := (hφ (V * rot Y t)).hasFDerivAt.comp_hasDerivAt t ((hasDerivAt_rot hY t).const_mul V)
  unfold Dv
  rwa [mul_assoc V (rot Y t) Y]

lemma contDiff_Dv (Y : Q) {φ : Q → ℝ} {m : WithTop ℕ∞} (hφ : ContDiff ℝ (m + 1) φ) :
    ContDiff ℝ m (Dv Y φ) :=
  (hφ.fderiv_right le_rfl).clm_apply (contDiff_id.mul contDiff_const)

/-! ### Differentiation under the integral on a compact space -/

lemma integrable_of_cont {Ω : Type*} [TopologicalSpace Ω] [CompactSpace Ω] [MeasurableSpace Ω]
    [OpensMeasurableSpace Ω] (μ : Measure Ω) [IsFiniteMeasure μ] {f : Ω → ℝ} (hf : Continuous f) :
    Integrable f μ :=
  hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace f)

lemma hasDerivAt_integral_compact {Ω : Type*} [TopologicalSpace Ω] [CompactSpace Ω]
    [MeasurableSpace Ω] [OpensMeasurableSpace Ω] (μ : Measure Ω) [IsFiniteMeasure μ]
    {F F' : ℝ → Ω → ℝ} (hF : Continuous (Function.uncurry F))
    (hF' : Continuous (Function.uncurry F'))
    (h : ∀ t ω, HasDerivAt (fun t => F t ω) (F' t ω) t) (t₀ : ℝ) :
    HasDerivAt (fun t => ∫ ω, F t ω ∂μ) (∫ ω, F' t₀ ω ∂μ) t₀ := by
  have c1 : ∀ t, Continuous (F t) := fun t => hF.comp (Continuous.prodMk_right t)
  have c2 : ∀ t, Continuous (F' t) := fun t => hF'.comp (Continuous.prodMk_right t)
  obtain ⟨C, hC⟩ := ((isCompact_closedBall t₀ (1 : ℝ)).prod
    (isCompact_univ (X := Ω))).exists_bound_of_continuousOn hF'.continuousOn
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := μ) (F := F) (F' := F')
    (x₀ := t₀) (s := Metric.ball t₀ 1) (bound := fun _ => C) (Metric.ball_mem_nhds _ one_pos)
    (Filter.Eventually.of_forall fun t => (integrable_of_cont μ (c1 t)).aestronglyMeasurable)
    (integrable_of_cont μ (c1 t₀)) (integrable_of_cont μ (c2 t₀)).aestronglyMeasurable
    (Filter.Eventually.of_forall fun ω t ht =>
      hC (t, ω) ⟨Metric.ball_subset_closedBall ht, Set.mem_univ _⟩)
    (integrable_const C)
    (Filter.Eventually.of_forall fun ω t _ => h t ω)).2

/-! ### Integration by parts -/

section
variable (μ : Measure G) [IsProbabilityMeasure μ] [μ.IsMulRightInvariant]

lemma integral_Dv_eq_zero {Y : Q} (hY : UnitIm Y) {φ : Q → ℝ} (hφ : ContDiff ℝ 1 φ) :
    ∫ V : G, Dv Y φ V ∂μ = 0 := by
  have hr : Continuous (rot Y) := (contDiff_rot Y (n := 0)).continuous
  have hD : Continuous (Dv Y φ) := (contDiff_Dv Y (m := 0) (by simpa using hφ)).continuous
  have hm : Continuous (fun p : ℝ × G => (p.2 : Q) * rot Y p.1) :=
    (continuous_subtype_val.comp continuous_snd).mul (hr.comp continuous_fst)
  have h := hasDerivAt_integral_compact μ (F := fun t (V : G) => φ ((V : Q) * rot Y t))
    (F' := fun t (V : G) => Dv Y φ ((V : Q) * rot Y t)) (hφ.continuous.comp hm) (hD.comp hm)
    (fun t V => hasDerivAt_along hY (hφ.differentiable one_ne_zero) V t) 0
  have hc : (fun t => ∫ V : G, φ ((V : Q) * rot Y t) ∂μ) = fun _ => ∫ V : G, φ V ∂μ := by
    funext t
    exact integral_mul_right_eq_self (fun V : G => φ V) (grot Y hY t)
  rw [hc] at h
  have h2 := h.unique (hasDerivAt_const (0 : ℝ) _)
  simpa [rot_zero] using h2

lemma integral_parts {Y : Q} (hY : UnitIm Y) {g h : Q → ℝ} (hg : ContDiff ℝ 1 g)
    (hh : ContDiff ℝ 1 h) :
    ∫ V : G, Dv Y g V * h V ∂μ = -∫ V : G, g V * Dv Y h V ∂μ := by
  have h0 := integral_Dv_eq_zero μ hY (hg.mul hh)
  have e : ∀ V : G, Dv Y (fun x => g x * h x) V = Dv Y g V * h V + g V * Dv Y h V := by
    intro V
    unfold Dv
    rw [fderiv_fun_mul (hg.differentiable one_ne_zero _) (hh.differentiable one_ne_zero _)]
    simp [smul_eq_mul]; ring
  have cg : Continuous (Dv Y g) := (contDiff_Dv Y (m := 0) (by simpa using hg)).continuous
  have ch : Continuous (Dv Y h) := (contDiff_Dv Y (m := 0) (by simpa using hh)).continuous
  have i1 : Integrable (fun V : G => Dv Y g V * h V) μ :=
    integrable_of_cont μ ((cg.mul hh.continuous).comp continuous_subtype_val)
  have i2 : Integrable (fun V : G => g V * Dv Y h V) μ :=
    integrable_of_cont μ ((hg.continuous.mul ch).comp continuous_subtype_val)
  have h1 : ∫ V : G, Dv Y (fun x => g x * h x) V ∂μ
      = ∫ V : G, Dv Y g V * h V ∂μ + ∫ V : G, g V * Dv Y h V ∂μ := by
    simp_rw [e]
    exact integral_add i1 i2
  have h2 : ∫ V : G, Dv Y (fun x => g x * h x) V ∂μ = 0 := h0
  linarith

end

/-! ### The frame `X, Y, Z = XY` -/

/-- Coordinates: `al E V = (V * E).re`. -/
noncomputable def al (E V : Q) : ℝ := (V * E).re

/-- `al E` as a continuous linear map. -/
noncomputable def alL (E : Q) : Q →L[ℝ] ℝ :=
  LinearMap.toContinuousLinearMap
    { toFun := al E
      map_add' := fun a b => by simp [al, add_mul]
      map_smul' := fun c a => by simp [al] }

lemma coe_alL (E : Q) : ⇑(alL E) = al E := rfl

lemma contDiff_al (E : Q) {n : WithTop ℕ∞} : ContDiff ℝ n (al E) := by
  rw [← coe_alL]; exact (alL E).contDiff

lemma fderiv_al (E V : Q) : fderiv ℝ (al E) V = alL E := by
  rw [← coe_alL]; exact (alL E).fderiv

lemma hasFDerivAt_al (E V : Q) : HasFDerivAt (al E) (alL E) V := by
  rw [← coe_alL]; exact (alL E).hasFDerivAt

lemma al_neg (E V : Q) : al (-E) V = -al E V := by simp [al]

lemma al_one (V : Q) : al 1 V = V.re := by simp [al]

structure Frame (X Y : Q) : Prop where
  hX : UnitIm X
  hY : UnitIm Y
  orth : X.imI * Y.imI + X.imJ * Y.imJ + X.imK * Y.imK = 0

lemma exists_frame {X : Q} (hX : UnitIm X) : ∃ Y, Frame X Y := by
  have h := hX.sum
  by_cases h0 : X.imI ^ 2 + X.imJ ^ 2 = 0
  · have h1 : X.imI = 0 := by nlinarith [sq_nonneg X.imI, sq_nonneg X.imJ]
    refine ⟨qI, hX, unitIm_qI, ?_⟩
    have h2 : X.imJ = 0 := by nlinarith [sq_nonneg X.imI, sq_nonneg X.imJ]
    simp [qI, h1, h2]
  · have hp : 0 < X.imI ^ 2 + X.imJ ^ 2 :=
      lt_of_le_of_ne (add_nonneg (sq_nonneg _) (sq_nonneg _)) (Ne.symm h0)
    set s := Real.sqrt (X.imI ^ 2 + X.imJ ^ 2) with hs
    have hs0 : 0 < s := Real.sqrt_pos.2 hp
    have hs2 : s ^ 2 = X.imI ^ 2 + X.imJ ^ 2 := Real.sq_sqrt hp.le
    refine ⟨⟨0, -X.imJ / s, X.imI / s, 0⟩, hX, ⟨rfl, ?_⟩, ?_⟩
    · rw [norm_one_iff]
      show (0:ℝ) ^ 2 + (-X.imJ / s) ^ 2 + (X.imI / s) ^ 2 + (0:ℝ) ^ 2 = 1
      field_simp
      linear_combination (-1 : ℝ) * hs2
    · show X.imI * (-X.imJ / s) + X.imJ * (X.imI / s) + X.imK * 0 = 0
      ring

namespace Frame
variable {X Y : Q} (h : Frame X Y)
include h

lemma Z : UnitIm (X * Y) :=
  ⟨by simp [h.hX.re, h.hY.re]; linear_combination (-1 : ℝ) * h.orth,
    by rw [norm_mul, h.hX.norm, h.hY.norm, one_mul]⟩

lemma YX : Y * X = -(X * Y) := by
  have o := h.orth
  refine QuaternionAlgebra.ext ?_ ?_ ?_ ?_
  · simp [h.hX.re, h.hY.re]; linear_combination (-2 : ℝ) * o
  · simp [h.hX.re, h.hY.re]; ring
  · simp [h.hX.re, h.hY.re]; ring
  · simp [h.hX.re, h.hY.re]; ring

lemma YZ : Y * (X * Y) = X := by
  rw [← mul_assoc, h.YX, neg_mul, mul_assoc, h.hY.mul_self]; simp

lemma ZX : (X * Y) * X = Y := by
  rw [mul_assoc, h.YX, mul_neg, ← mul_assoc, h.hX.mul_self]; simp

lemma ZY : (X * Y) * Y = -X := by
  rw [mul_assoc, h.hY.mul_self]; simp

lemma parseval {V : Q} (hV : ‖V‖ = 1) :
    al 1 V ^ 2 + al X V ^ 2 + al Y V ^ 2 + al (X * Y) V ^ 2 = 1 := by
  have h1 := (norm_one_iff V).1 hV
  have gram : ∀ x1 x2 x3 y1 y2 y3 v1 v2 v3 : ℝ,
      (v1 * (x2 * y3 - x3 * y2) + v2 * (x3 * y1 - x1 * y3) + v3 * (x1 * y2 - x2 * y1)) ^ 2
      = (x1^2+x2^2+x3^2) * (y1^2+y2^2+y3^2) * (v1^2+v2^2+v3^2)
        + 2 * (x1*y1+x2*y2+x3*y3) * (y1*v1+y2*v2+y3*v3) * (v1*x1+v2*x2+v3*x3)
        - (x1^2+x2^2+x3^2) * (y1*v1+y2*v2+y3*v3)^2
        - (y1^2+y2^2+y3^2) * (v1*x1+v2*x2+v3*x3)^2
        - (v1^2+v2^2+v3^2) * (x1*y1+x2*y2+x3*y3)^2 := by
    intros; ring
  have g := gram X.imI X.imJ X.imK Y.imI Y.imJ Y.imK V.imI V.imJ V.imK
  rw [h.hX.sum, h.hY.sum, h.orth] at g
  have eX : al X V = -(V.imI * X.imI + V.imJ * X.imJ + V.imK * X.imK) := by
    simp [al, h.hX.re]; ring
  have eY : al Y V = -(Y.imI * V.imI + Y.imJ * V.imJ + Y.imK * V.imK) := by
    simp [al, h.hY.re]; ring
  have eZ : al (X * Y) V = -(V.imI * (X.imJ * Y.imK - X.imK * Y.imJ)
      + V.imJ * (X.imK * Y.imI - X.imI * Y.imK)
      + V.imK * (X.imI * Y.imJ - X.imJ * Y.imI)) := by
    simp [al, h.hX.re, h.hY.re]
    linear_combination (-V.re) * h.orth
  rw [al_one, eX, eY, eZ, neg_sq, neg_sq, neg_sq]
  linear_combination g + h1

end Frame

lemma Dv_al (Y E V : Q) : Dv Y (al E) V = al (Y * E) V := by
  unfold Dv
  rw [fderiv_al]
  show al E (V * Y) = al (Y * E) V
  unfold al
  rw [mul_assoc]

lemma Ft_eq (X : Q) : Ft X = fun V => 1 - al 1 V ^ 2 - al X V ^ 2 := by
  funext V; rw [al_one]; rfl

lemma contDiff_Ft (X : Q) {n : WithTop ℕ∞} : ContDiff ℝ n (Ft X) := by
  rw [Ft_eq]
  exact (contDiff_const.sub ((contDiff_al 1).pow 2)).sub ((contDiff_al X).pow 2)

lemma Dv_Ft (X E V : Q) :
    Dv E (Ft X) V = -2 * al 1 V * al E V - 2 * al X V * al (E * X) V := by
  have d := (((hasFDerivAt_al 1 V).pow 2).const_sub 1).sub ((hasFDerivAt_al X V).pow 2)
  have d' : HasFDerivAt (fun V => 1 - al 1 V ^ 2 - al X V ^ 2)
      (-((2 • al 1 V ^ (2 - 1)) • alL 1) - (2 • al X V ^ (2 - 1)) • alL X) V := d
  unfold Dv
  rw [Ft_eq, d'.fderiv]
  have e1 : al 1 (V * E) = al E V := by simp [al]
  have e2 : al X (V * E) = al (E * X) V := by simp [al, mul_assoc]
  simp [coe_alL, e1, e2]

/-- `D (-2 a p - 2 b q)` for coordinates `a, p, b, q`. -/
lemma Dv_quad (E A B C D V : Q) :
    Dv E (fun W => -2 * al A W * al B W - 2 * al C W * al D W) V
      = -2 * (al (E * A) V * al B V + al A V * al (E * B) V)
        - 2 * (al (E * C) V * al D V + al C V * al (E * D) V) := by
  have d := (((hasFDerivAt_al A V).const_mul (-2)).mul (hasFDerivAt_al B V)).sub
    (((hasFDerivAt_al C V).const_mul 2).mul (hasFDerivAt_al D V))
  have e : ∀ M : Q, al M (V * E) = al (E * M) V := by intro M; simp [al, mul_assoc]
  unfold Dv
  rw [show (fun W => -2 * al A W * al B W - 2 * al C W * al D W)
      = ((fun y => -2 * al A y) * al B) - ((fun y => 2 * al C y) * al D) from rfl, d.fderiv]
  simp [coe_alL, e]
  ring

namespace Frame
variable {X Y : Q} (h : Frame X Y)
include h

lemma Dv_Ft_Y (V : Q) :
    Dv Y (Ft X) V = -2 * al 1 V * al Y V + 2 * al X V * al (X * Y) V := by
  rw [Dv_Ft, h.YX, al_neg]; ring

lemma Dv_Ft_Z (V : Q) :
    Dv (X * Y) (Ft X) V = -2 * al 1 V * al (X * Y) V - 2 * al X V * al Y V := by
  rw [Dv_Ft, h.ZX]

lemma Dv2_Ft_Y (V : Q) : Dv Y (Dv Y (Ft X)) V
    = 2 * (al 1 V ^ 2 + al X V ^ 2) - 2 * (al Y V ^ 2 + al (X * Y) V ^ 2) := by
  have e : Dv Y (Ft X) = fun W => -2 * al 1 W * al Y W - 2 * al X W * al (Y * X) W := by
    funext W; exact Dv_Ft X Y W
  rw [e, Dv_quad, ← mul_assoc Y Y X, h.hY.mul_self, mul_one, h.YX]
  simp only [al_neg, mul_neg, h.YZ, neg_mul, one_mul]
  ring

lemma Dv2_Ft_Z (V : Q) : Dv (X * Y) (Dv (X * Y) (Ft X)) V
    = 2 * (al 1 V ^ 2 + al X V ^ 2) - 2 * (al Y V ^ 2 + al (X * Y) V ^ 2) := by
  have e : Dv (X * Y) (Ft X)
      = fun W => -2 * al 1 W * al (X * Y) W - 2 * al X W * al Y W := by
    funext W; rw [h.Dv_Ft_Z]
  rw [e, Dv_quad]
  simp only [mul_one, h.Z.mul_self, h.ZX, h.ZY, al_neg]
  ring

/-- `ΔF = 4 - 8F` (the third direction `X` kills `F`). -/
lemma laplace {V : Q} (hV : ‖V‖ = 1) :
    Dv Y (Dv Y (Ft X)) V + Dv (X * Y) (Dv (X * Y) (Ft X)) V = 4 - 8 * Ft X V := by
  have p := h.parseval hV
  rw [h.Dv2_Ft_Y, h.Dv2_Ft_Z, congrFun (Ft_eq X) V]
  linear_combination (-4 : ℝ) * p

/-- `|∇F|² = 4F(1-F)`. -/
lemma grad_sq {V : Q} (hV : ‖V‖ = 1) :
    Dv Y (Ft X) V ^ 2 + Dv (X * Y) (Ft X) V ^ 2 = 4 * Ft X V * (1 - Ft X V) := by
  have p := h.parseval hV
  have e : Ft X V = al Y V ^ 2 + al (X * Y) V ^ 2 := by
    rw [congrFun (Ft_eq X) V]; linear_combination (-1 : ℝ) * p
  have e' : 1 - Ft X V = al 1 V ^ 2 + al X V ^ 2 := by
    rw [congrFun (Ft_eq X) V]; ring
  rw [e', e, h.Dv_Ft_Y, h.Dv_Ft_Z]
  ring

end Frame

/-! ### The lower bound -/

/-- `-D² log w` in terms of `w`. -/
lemma Hs_formula {w : Q → ℝ} (hw : ContDiff ℝ 2 w) (hpos : ∀ q : Q, ‖q‖ = 1 → 0 < w q)
    {V Y : Q} (hV : ‖V‖ = 1) (hY : UnitIm Y) :
    Hs w V Y = (Dv Y w V) ^ 2 / (w V) ^ 2 - Dv Y (Dv Y w) V / w V := by
  have hn : ∀ t, ‖V * rot Y t‖ = 1 := fun t => by rw [norm_mul, hV, norm_rot hY, one_mul]
  have hw1 : Differentiable ℝ w := hw.differentiable (by norm_num)
  have hD : Differentiable ℝ (Dv Y w) :=
    (contDiff_Dv Y (m := 1) (by simpa [one_add_one_eq_two] using hw)).differentiable one_ne_zero
  have h1 : deriv (fun t => Real.log (w (V * rot Y t)))
      = fun t => Dv Y w (V * rot Y t) / w (V * rot Y t) := by
    funext t
    exact ((hasDerivAt_along hY hw1 V t).log (hpos _ (hn t)).ne').deriv
  have h2 := ((hasDerivAt_along hY hD V 0).div (hasDerivAt_along hY hw1 V 0)
    (hpos _ (hn 0)).ne').deriv
  unfold Hs
  rw [h1]
  change -deriv ((fun t => Dv Y w (V * rot Y t)) / fun t => w (V * rot Y t)) 0 = _
  rw [h2, rot_zero, mul_one]
  have := (hpos V hV).ne'
  field_simp
  ring

section
variable (μ : Measure G) [IsProbabilityMeasure μ] [μ.IsMulRightInvariant]

/-- **F2.** A density whose logarithm is semi-concave cannot concentrate near the axis. -/
theorem F_lower {w : Q → ℝ} (hw : ContDiff ℝ 2 w) (hpos : ∀ q : Q, ‖q‖ = 1 → 0 < w q)
    (hmass : ∫ V : G, w V ∂μ = 1) {J : ℝ} (hJ0 : 0 ≤ J) (hst : Stiff w (16 * J / 3))
    {X : Q} (hX : UnitIm X) :
    (1 - Real.sqrt (2 * J / (3 + 2 * J))) / 2 ≤ ∫ V : G, Ft X V * w V ∂μ := by
  obtain ⟨Y, h⟩ := exists_frame hX
  set K := 16 * J / 3 with hK
  have cv : Continuous (fun V : G => (V : Q)) := continuous_subtype_val
  have int : ∀ {f : G → ℝ}, Continuous f → Integrable f μ := fun hf => integrable_of_cont μ hf
  have cw : Continuous (fun V : G => w V) := hw.continuous.comp cv
  have wp : ∀ V : G, 0 < w V := fun V => hpos _ (norm_coe V)
  have hw1 : ContDiff ℝ 1 w := hw.of_le (by norm_num)
  have cF : Continuous (fun V : G => Ft X V) := (contDiff_Ft X (n := 0)).continuous.comp cv
  -- facts for one direction `E`
  have dir : ∀ E : Q, UnitIm E →
      Continuous (fun V : G => Dv E w V) ∧ Continuous (fun V : G => Dv E (Ft X) V) ∧
      Continuous (fun V : G => Dv E (Dv E (Ft X)) V) ∧
      (∫ V : G, (Dv E w V / w V) ^ 2 * w V ∂μ ≤ K) ∧
      (∫ V : G, Dv E (Dv E (Ft X)) V * w V ∂μ
        = -∫ V : G, Dv E (Ft X) V * (Dv E w V / w V) * w V ∂μ) := by
    intro E hE
    have hDw : ContDiff ℝ 1 (Dv E w) :=
      contDiff_Dv E (m := 1) (by simpa [one_add_one_eq_two] using hw)
    have hDF : ContDiff ℝ 1 (Dv E (Ft X)) := contDiff_Dv E (m := 1) (contDiff_Ft X)
    have c1 : Continuous (fun V : G => Dv E w V) := hDw.continuous.comp cv
    have c2 : Continuous (fun V : G => Dv E (Ft X) V) := hDF.continuous.comp cv
    have c3 : Continuous (fun V : G => Dv E (Dv E (Ft X)) V) :=
      (contDiff_Dv E (m := 0) (by simpa using hDF)).continuous.comp cv
    have c4 : Continuous (fun V : G => Dv E (Dv E w) V) :=
      (contDiff_Dv E (m := 0) (by simpa using hDw)).continuous.comp cv
    have c5 : Continuous (fun V : G => (Dv E w V / w V) ^ 2 * w V) :=
      ((c1.div cw (fun V => (wp V).ne')).pow 2).mul cw
    refine ⟨c1, c2, c3, ?_, ?_⟩
    · have pt : ∀ V : G, (Dv E w V / w V) ^ 2 * w V ≤ K * w V + Dv E (Dv E w) V := by
        intro V
        have s := hst V E (norm_coe V) hE
        rw [Hs_formula hw hpos (norm_coe V) hE] at s
        have hv := wp V
        have := mul_le_mul_of_nonneg_right s hv.le
        have e : (Dv E w V ^ 2 / w V ^ 2 - Dv E (Dv E w) V / w V) * w V
            = (Dv E w V / w V) ^ 2 * w V - Dv E (Dv E w) V := by
          field_simp
        rw [e] at this
        linarith
      have i := integral_mono (μ := μ) (int c5) ((int (cw.const_mul K)).add (int c4)) pt
      have z : ∫ V : G, Dv E (Dv E w) V ∂μ = 0 := integral_Dv_eq_zero μ hE hDw
      have e : ∫ V : G, (K * w V + Dv E (Dv E w) V) ∂μ = K := by
        rw [integral_add (int (cw.const_mul K)) (int c4), integral_const_mul, hmass, z]; ring
      exact i.trans_eq e
    · rw [integral_parts μ hE hDF hw1]
      congr 1
      refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
      have := (wp V).ne'
      show Dv E (Ft X) V * Dv E w V = Dv E (Ft X) V * (Dv E w V / w V) * w V
      field_simp
  obtain ⟨a1, a2, a3, a4, a5⟩ := dir Y h.hY
  obtain ⟨b1, b2, b3, b4, b5⟩ := dir (X * Y) h.Z
  set s := ∫ V : G, Ft X V * w V ∂μ with hs
  set p : G → ℝ := fun V => Dv Y w V / w V with hp
  set q : G → ℝ := fun V => Dv (X * Y) w V / w V with hq
  set FY : G → ℝ := fun V => Dv Y (Ft X) V with hFY
  set FZ : G → ℝ := fun V => Dv (X * Y) (Ft X) V with hFZ
  have cp : Continuous p := a1.div cw (fun V => (wp V).ne')
  have cq : Continuous q := b1.div cw (fun V => (wp V).ne')
  have cFw : Continuous (fun V : G => Ft X V * w V) := cF.mul cw
  have cross : ∫ V : G, (FY V * p V + FZ V * q V) * w V ∂μ = -(4 - 8 * s) := by
    have lap : ∫ V : G, Dv Y (Dv Y (Ft X)) V * w V ∂μ
        + ∫ V : G, Dv (X * Y) (Dv (X * Y) (Ft X)) V * w V ∂μ = 4 - 8 * s := by
      rw [← integral_add (μ := μ)
        (int (f := fun V : G => Dv Y (Dv Y (Ft X)) V * w V) (a3.mul cw))
        (int (f := fun V : G => Dv (X * Y) (Dv (X * Y) (Ft X)) V * w V) (b3.mul cw))]
      have e : ∀ V : G, Dv Y (Dv Y (Ft X)) V * w V + Dv (X * Y) (Dv (X * Y) (Ft X)) V * w V
          = 4 * w V - 8 * (Ft X V * w V) := by
        intro V
        rw [← add_mul, h.laplace (norm_coe V)]; ring
      rw [integral_congr_ae (Filter.Eventually.of_forall e),
        integral_sub (int (cw.const_mul 4)) (int (cFw.const_mul 8)),
        integral_const_mul, integral_const_mul, hmass, mul_one]
    rw [a5, b5] at lap
    have e : ∫ V : G, (FY V * p V + FZ V * q V) * w V ∂μ
        = ∫ V : G, FY V * p V * w V ∂μ + ∫ V : G, FZ V * q V * w V ∂μ := by
      rw [← integral_add (μ := μ) (int (f := fun V => FY V * p V * w V) ((a2.mul cp).mul cw))
        (int (f := fun V => FZ V * q V * w V) ((b2.mul cq).mul cw))]
      exact integral_congr_ae (Filter.Eventually.of_forall fun V => by
        show (FY V * p V + FZ V * q V) * w V = FY V * p V * w V + FZ V * q V * w V
        ring)
    rw [e]
    linarith
  have gradb : ∫ V : G, (FY V ^ 2 + FZ V ^ 2) * w V ∂μ ≤ 4 * (s - s ^ 2) := by
    have cF2 : Continuous (fun V : G => Ft X V ^ 2 * w V) := (cF.pow 2).mul cw
    have e : ∀ V : G, (FY V ^ 2 + FZ V ^ 2) * w V
        = 4 * (Ft X V * w V) - 4 * (Ft X V ^ 2 * w V) := by
      intro V
      show (Dv Y (Ft X) V ^ 2 + Dv (X * Y) (Ft X) V ^ 2) * w V = _
      rw [h.grad_sq (norm_coe V)]; ring
    rw [integral_congr_ae (Filter.Eventually.of_forall e),
      integral_sub (int (cFw.const_mul 4)) (int (cF2.const_mul 4)),
      integral_const_mul, integral_const_mul, ← hs]
    have var : 0 ≤ ∫ V : G, (Ft X V - s) ^ 2 * w V ∂μ :=
      integral_nonneg fun V => mul_nonneg (sq_nonneg _) (wp V).le
    have ev : ∫ V : G, (Ft X V - s) ^ 2 * w V ∂μ
        = ∫ V : G, Ft X V ^ 2 * w V ∂μ - s ^ 2 := by
      have e2 : ∀ V : G, (Ft X V - s) ^ 2 * w V
          = (Ft X V ^ 2 * w V - 2 * s * (Ft X V * w V)) + s ^ 2 * w V := by
        intro V; ring
      have i1 : Integrable (fun V : G => Ft X V ^ 2 * w V - 2 * s * (Ft X V * w V)) μ :=
        (int cF2).sub (int (cFw.const_mul _))
      rw [integral_congr_ae (Filter.Eventually.of_forall e2),
        integral_add i1 (int (cw.const_mul _)),
        integral_sub (int cF2) (int (cFw.const_mul _)),
        integral_const_mul, integral_const_mul, hmass, ← hs]
      ring
    linarith
  have quad : ∀ l : ℝ, 0 ≤ (4 * (s - s ^ 2)) * (l * l) + (-2 * (4 - 8 * s)) * l + 2 * K := by
    intro l
    have i1 : Integrable (fun V : G => (FY V ^ 2 + FZ V ^ 2) * w V) μ :=
      int (((a2.pow 2).add (b2.pow 2)).mul cw)
    have i2 : Integrable (fun V : G => (FY V * p V + FZ V * q V) * w V) μ :=
      int (((a2.mul cp).add (b2.mul cq)).mul cw)
    have i3 : Integrable (fun V : G => p V ^ 2 * w V) μ := int ((cp.pow 2).mul cw)
    have i4 : Integrable (fun V : G => q V ^ 2 * w V) μ := int ((cq.pow 2).mul cw)
    have pos : 0 ≤ ∫ V : G, ((l * FY V + p V) ^ 2 + (l * FZ V + q V) ^ 2) * w V ∂μ :=
      integral_nonneg fun V => mul_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _)) (wp V).le
    have e : ∀ V : G, ((l * FY V + p V) ^ 2 + (l * FZ V + q V) ^ 2) * w V
        = l ^ 2 * ((FY V ^ 2 + FZ V ^ 2) * w V) + 2 * l * ((FY V * p V + FZ V * q V) * w V)
          + (p V ^ 2 * w V + q V ^ 2 * w V) := by
      intro V; ring
    have j1 : Integrable (fun V : G => l ^ 2 * ((FY V ^ 2 + FZ V ^ 2) * w V)
        + 2 * l * ((FY V * p V + FZ V * q V) * w V)) μ := (i1.const_mul _).add (i2.const_mul _)
    have j2 : Integrable (fun V : G => p V ^ 2 * w V + q V ^ 2 * w V) μ := i3.add i4
    rw [integral_congr_ae (Filter.Eventually.of_forall e), integral_add j1 j2,
      integral_add (i1.const_mul _) (i2.const_mul _), integral_add i3 i4,
      integral_const_mul, integral_const_mul, cross] at pos
    have m := mul_le_mul_of_nonneg_left gradb (sq_nonneg l)
    have a4' : ∫ V : G, p V ^ 2 * w V ∂μ ≤ K := a4
    have b4' : ∫ V : G, q V ^ 2 * w V ∂μ ≤ K := b4
    nlinarith
  have disc := discrim_le_zero quad
  unfold discrim at disc
  set m := 1 - 2 * s with hm
  have key : m ^ 2 ≤ 2 * J / (3 + 2 * J) := by
    rw [le_div_iff₀ (by linarith)]
    have e1 : (-2 * (4 - 8 * s)) ^ 2 = 64 * m ^ 2 := by rw [hm]; ring
    have e2 : 4 * (4 * (s - s ^ 2)) * (2 * K) = (128 * J / 3) * (1 - m ^ 2) := by
      rw [hm, hK]; ring
    rw [e1, e2] at disc
    linarith
  have := Real.le_sqrt_of_sq_le key
  linarith

end

/-- The final numerical step. -/
lemma gain {J s : ℝ} (hJ : 0 ≤ J) (hs : (1 - Real.sqrt (2 * J / (3 + 2 * J))) / 2 ≤ s) :
    J - J / 3 * s ≤ J - J / (12 + 8 * J) := by
  have h3 : 0 < 3 + 2 * J := by linarith
  have h0 : 0 ≤ 2 * J / (3 + 2 * J) := div_nonneg (by linarith) h3.le
  set r := Real.sqrt (2 * J / (3 + 2 * J)) with hr
  have hr0 : 0 ≤ r := Real.sqrt_nonneg _
  have hr2 : r ^ 2 = 2 * J / (3 + 2 * J) := Real.sq_sqrt h0
  have h1 : 1 - r ^ 2 = 3 / (3 + 2 * J) := by rw [hr2]; field_simp; ring
  have hr1 : r ≤ 1 := by
    have : 0 ≤ 1 - r ^ 2 := by rw [h1]; positivity
    nlinarith
  have h2 : 3 / (3 + 2 * J) ≤ 2 * (1 - r) := by
    rw [← h1]; nlinarith [sq_nonneg (1 - r)]
  have h4 : 3 / (4 * (3 + 2 * J)) ≤ s := by
    have e : 3 / (4 * (3 + 2 * J)) = (3 / (3 + 2 * J)) / 4 := by field_simp
    rw [e]; linarith
  have h5 := mul_le_mul_of_nonneg_left h4 (show 0 ≤ J / 3 by linarith)
  have e : J / 3 * (3 / (4 * (3 + 2 * J))) = J / (12 + 8 * J) := by
    rw [show 12 + 8 * J = 4 * (3 + 2 * J) by ring]; field_simp
  linarith

#print axioms F_lower
#print axioms gain

end YM.MK
