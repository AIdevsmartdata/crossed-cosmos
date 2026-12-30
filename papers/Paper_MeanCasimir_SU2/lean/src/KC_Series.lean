import ZF_Calculus

/-! # The series step: the bound on the Hessian along left rotations is preserved by the
fibred convolution on SU(2), with harmonic composition of the constants.

`G` is the group of unit quaternions, `Ω` a compact space of parameters (the cut fields),
`F h = ∫_Ω ∫_G f₁ ω k * f₂ ω (k⁻¹ h) dμ dν`. No centrality of `f₁`, `f₂` is assumed. -/

open MeasureTheory

namespace YM.MK

/-- `-D_X² log F (q)` along the left rotation `t ↦ e^{tX} q`. -/
noncomputable def HsL (F : Q → ℝ) (q X : Q) : ℝ :=
  -deriv (deriv (fun t => Real.log (F (rot X t * q)))) 0

/-- A family of positive `C²` functions, with `f` and its first two derivatives jointly
continuous in the parameter and the point. -/
structure Fam {Ω : Type*} [TopologicalSpace Ω] (f : Ω → Q → ℝ) : Prop where
  cont : Continuous (fun p : Ω × Q => f p.1 p.2)
  smooth : ∀ ω, ContDiff ℝ 2 (f ω)
  cont_d1 : Continuous (fun p : Ω × Q => fderiv ℝ (f p.1) p.2)
  cont_d2 : Continuous (fun p : Ω × Q => fderiv ℝ (fderiv ℝ (f p.1)) p.2)
  pos : ∀ ω (q : Q), ‖q‖ = 1 → 0 < f ω q

/-- `-D_X² log f(ω, ·) ≤ j` along left rotations, everywhere on the sphere. -/
def SemiL {Ω : Type*} (f : Ω → Q → ℝ) (j : ℝ) : Prop :=
  ∀ ω (q X : Q), ‖q‖ = 1 → UnitIm X → HsL (f ω) q X ≤ j

/-- The fibred convolution `F h = ∫∫ f₁(ω,k) f₂(ω,k⁻¹h) dμ(k) dν(ω)` (`k⁻¹ = star k`). -/
noncomputable def fconv {Ω : Type*} [MeasurableSpace Ω] (ν : Measure Ω) (μ : Measure G)
    (f₁ f₂ : Ω → Q → ℝ) (h : Q) : ℝ :=
  ∫ ω, ∫ k : G, f₁ ω (k : Q) * f₂ ω (star (k : Q) * h) ∂μ ∂ν

/-! ### Curvature of the logarithm of an integral (the variance is dropped) -/

private lemma neg_log_second {f g h : ℝ → ℝ}
    (d0 : ∀ t, HasDerivAt f (g t) t) (d1 : ∀ t, HasDerivAt g (h t) t)
    (hp : ∀ t, 0 < f t) :
    -deriv (deriv (fun t => Real.log (f t))) 0 * f 0 = (g 0)^2 / f 0 - h 0 := by
  have he : deriv (fun t => Real.log (f t)) = g / f := by
    funext t
    exact ((d0 t).log (hp t).ne').deriv
  rw [he, ((d1 0).div (d0 0) (hp 0).ne').deriv]
  have := (hp 0).ne'
  field_simp
  ring

lemma logInt_le {α : Type*} [TopologicalSpace α] [CompactSpace α] [MeasurableSpace α]
    [OpensMeasurableSpace α] (μ : Measure α) [IsFiniteMeasure μ] (hμ : μ ≠ 0)
    {F F1 F2 : ℝ → α → ℝ}
    (c0 : Continuous (Function.uncurry F)) (c1 : Continuous (Function.uncurry F1))
    (c2 : Continuous (Function.uncurry F2))
    (d0 : ∀ t v, HasDerivAt (fun s => F s v) (F1 t v) t)
    (d1 : ∀ t v, HasDerivAt (fun s => F1 s v) (F2 t v) t)
    (hp : ∀ t v, 0 < F t v) {B : ℝ}
    (hB : ∀ v, -deriv (deriv (fun s => Real.log (F s v))) 0 ≤ B) :
    -deriv (deriv (fun t => Real.log (∫ v, F t v ∂μ))) 0 ≤ B := by
  have cf : ∀ t, Continuous (F t) := fun t => c0.comp (Continuous.prodMk_right t)
  have cg : Continuous (F1 0) := c1.comp (Continuous.prodMk_right 0)
  have ch : Continuous (F2 0) := c2.comp (Continuous.prodMk_right 0)
  have pos : ∀ t, 0 < ∫ v, F t v ∂μ := by
    intro t
    apply (integral_pos_iff_support_of_nonneg (fun v => (hp t v).le)
      (integrable_of_cont μ (cf t))).2
    rw [show Function.support (F t) = Set.univ from
      Set.eq_univ_of_forall (fun v => (hp t v).ne')]
    exact Measure.measure_univ_pos.2 hμ
  have hleft := neg_log_second
    (f := fun t => ∫ v, F t v ∂μ) (g := fun t => ∫ v, F1 t v ∂μ)
    (h := fun t => ∫ v, F2 t v ∂μ)
    (hasDerivAt_integral_compact μ c0 c1 d0) (hasDerivAt_integral_compact μ c1 c2 d1) pos
  have hpt : ∀ v, (F1 0 v)^2 / F 0 v - F2 0 v ≤ B * F 0 v := by
    intro v
    have e := neg_log_second (f := fun t => F t v) (g := fun t => F1 t v)
      (h := fun t => F2 t v) (fun t => d0 t v) (fun t => d1 t v) (fun t => hp t v)
    rw [← e]
    exact mul_le_mul_of_nonneg_right (hB v) (hp 0 v).le
  refine le_of_mul_le_mul_right ?_ (pos 0)
  rw [hleft, ← integral_const_mul]
  let a := (∫ v, F1 0 v ∂μ) / (∫ v, F 0 v ∂μ)
  have if1 := integrable_of_cont μ (cg.const_mul (2 * a))
  have if0 := integrable_of_cont μ ((cf 0).const_mul (a^2))
  have if10 : Integrable (fun v => 2 * a * F1 0 v - a^2 * F 0 v) μ := if1.sub if0
  have if2 := integrable_of_cont μ ch
  have iB := integrable_of_cont μ ((cf 0).const_mul B)
  have hpt' : ∀ v, 2 * a * F1 0 v - a^2 * F 0 v - F2 0 v ≤ B * F 0 v := by
    intro v
    refine le_trans (sub_le_sub_right ?_ _) (hpt v)
    rw [le_div_iff₀ (hp 0 v)]
    nlinarith [sq_nonneg (F1 0 v - a * F 0 v)]
  have he : (∫ v, 2 * a * F1 0 v - a^2 * F 0 v - F2 0 v ∂μ) =
      (∫ v, F1 0 v ∂μ)^2 / (∫ v, F 0 v ∂μ) - ∫ v, F2 0 v ∂μ := by
    rw [integral_sub if10 if2, integral_sub if1 if0,
      integral_const_mul, integral_const_mul]
    dsimp [a]
    have := (pos 0).ne'
    field_simp
    ring
  exact he.symm.trans_le (integral_mono (if10.sub if2) iB hpt')

/-! ### A family evaluated along a moving rotation `A · e^{ctX} · B` -/

section Curve
variable {Ω : Type*} [TopologicalSpace Ω] {f : Ω → Q → ℝ} (hf : Fam f)
  {α : Type*} [TopologicalSpace α] {w : α → Ω} (hw : Continuous w)
  {A B X : α → Q} (hA : Continuous A) (hB : Continuous B) (hX : Continuous X)

/-- The point `A · e^{ctX} · B`. -/
noncomputable def γ0 (A B X : α → Q) (c t : ℝ) (v : α) : Q := A v * rot (X v) (c * t) * B v
/-- Its velocity. -/
noncomputable def γ1 (A B X : α → Q) (c t : ℝ) (v : α) : Q :=
  A v * (rot (X v) (c * t) * X v * (c : Q)) * B v
/-- Its acceleration. -/
noncomputable def γ2 (A B X : α → Q) (c t : ℝ) (v : α) : Q :=
  A v * (rot (X v) (c * t) * X v * X v * (c : Q) * (c : Q)) * B v

lemma hasDerivAt_γ0 (c t : ℝ) (v : α) (hX : UnitIm (X v)) :
    HasDerivAt (fun s => γ0 A B X c s v) (γ1 A B X c t v) t := by
  have hc : HasDerivAt (fun s : ℝ => c * s) c t := by
    simpa using (hasDerivAt_id t).const_mul c
  have h := (hasDerivAt_rot hX (c * t)).scomp t hc
  have e : c • (rot (X v) (c * t) * X v) = rot (X v) (c * t) * X v * (c : Q) := by
    rw [← Quaternion.coe_mul_eq_smul, Quaternion.coe_commutes]
  rw [e] at h
  exact (h.const_mul (A v)).mul_const (B v)

lemma hasDerivAt_γ1 (c t : ℝ) (v : α) (hX : UnitIm (X v)) :
    HasDerivAt (fun s => γ1 A B X c s v) (γ2 A B X c t v) t := by
  have hc : HasDerivAt (fun s : ℝ => c * s) c t := by
    simpa using (hasDerivAt_id t).const_mul c
  have h := (hasDerivAt_rot hX (c * t)).scomp t hc
  have e : c • (rot (X v) (c * t) * X v) = rot (X v) (c * t) * X v * (c : Q) := by
    rw [← Quaternion.coe_mul_eq_smul, Quaternion.coe_commutes]
  rw [e] at h
  have h' := (((h.mul_const (X v)).mul_const (c : Q)).const_mul (A v)).mul_const (B v)
  have e' : rot (X v) (c * t) * X v * (c : Q) * X v * (c : Q)
      = rot (X v) (c * t) * X v * X v * (c : Q) * (c : Q) := by
    rw [mul_assoc (rot (X v) (c * t) * X v) (c : Q) (X v), Quaternion.coe_commutes,
      ← mul_assoc]
  rw [e'] at h'
  exact h'

include hA hB hX in
lemma cont_γ (c : ℝ) :
    Continuous (fun p : ℝ × α => γ0 A B X c p.1 p.2) ∧
    Continuous (fun p : ℝ × α => γ1 A B X c p.1 p.2) ∧
    Continuous (fun p : ℝ × α => γ2 A B X c p.1 p.2) := by
  have a : Continuous (fun p : ℝ × α => A p.2) := hA.comp continuous_snd
  have b : Continuous (fun p : ℝ × α => B p.2) := hB.comp continuous_snd
  have x : Continuous (fun p : ℝ × α => X p.2) := hX.comp continuous_snd
  have r : Continuous (fun p : ℝ × α => rot (X p.2) (c * p.1)) := by
    unfold rot
    exact (Quaternion.continuous_coe.comp (Real.continuous_cos.comp (continuous_fst.const_mul c))).add
      ((Real.continuous_sin.comp (continuous_fst.const_mul c)).smul x)
  unfold γ0 γ1 γ2
  exact ⟨(a.mul r).mul b, (a.mul ((r.mul x).mul continuous_const)).mul b,
    (a.mul ((((r.mul x).mul x).mul continuous_const).mul continuous_const)).mul b⟩

/-- `f` along the curve, with its two derivatives. -/
noncomputable def g0 (f : Ω → Q → ℝ) (w : α → Ω) (A B X : α → Q) (c t : ℝ) (v : α) : ℝ :=
  f (w v) (γ0 A B X c t v)
noncomputable def g1 (f : Ω → Q → ℝ) (w : α → Ω) (A B X : α → Q) (c t : ℝ) (v : α) : ℝ :=
  fderiv ℝ (f (w v)) (γ0 A B X c t v) (γ1 A B X c t v)
noncomputable def g2 (f : Ω → Q → ℝ) (w : α → Ω) (A B X : α → Q) (c t : ℝ) (v : α) : ℝ :=
  fderiv ℝ (fderiv ℝ (f (w v))) (γ0 A B X c t v) (γ1 A B X c t v) (γ1 A B X c t v)
    + fderiv ℝ (f (w v)) (γ0 A B X c t v) (γ2 A B X c t v)

include hf in
lemma hasDerivAt_g0 (c t : ℝ) (v : α) (hX : UnitIm (X v)) :
    HasDerivAt (fun s => g0 f w A B X c s v) (g1 f w A B X c t v) t :=
  ((hf.smooth (w v)).differentiable (by norm_num) _).hasFDerivAt.comp_hasDerivAt t
    (hasDerivAt_γ0 c t v hX)

include hf in
lemma hasDerivAt_g1 (c t : ℝ) (v : α) (hX : UnitIm (X v)) :
    HasDerivAt (fun s => g1 f w A B X c s v) (g2 f w A B X c t v) t := by
  have d : Differentiable ℝ (fderiv ℝ (f (w v))) :=
    ((hf.smooth (w v)).fderiv_right (m := 1) (by norm_num)).differentiable one_ne_zero
  have h : HasDerivAt (fun s => fderiv ℝ (f (w v)) (γ0 A B X c s v))
      (fderiv ℝ (fderiv ℝ (f (w v))) (γ0 A B X c t v) (γ1 A B X c t v)) t := by
    have h1 : HasDerivAt (fun s => γ0 A B X c s v) (γ1 A B X c t v) t :=
      hasDerivAt_γ0 c t v hX
    have h2 : HasFDerivAt (𝕜 := ℝ) (E := Q) (F := Q →L[ℝ] ℝ) (fderiv ℝ (f (w v)))
        (fderiv ℝ (fderiv ℝ (f (w v))) (γ0 A B X c t v)) (γ0 A B X c t v) :=
      (d (γ0 A B X c t v)).hasFDerivAt
    exact HasFDerivAt.comp_hasDerivAt (E := Q →L[ℝ] ℝ) t h2 h1
  exact h.clm_apply (hasDerivAt_γ1 c t v hX)

include hf hw hA hB hX in
lemma cont_g (c : ℝ) :
    Continuous (Function.uncurry (g0 f w A B X c)) ∧
    Continuous (Function.uncurry (g1 f w A B X c)) ∧
    Continuous (Function.uncurry (g2 f w A B X c)) := by
  obtain ⟨c0, c1, c2⟩ := cont_γ hA hB hX c
  have pr : Continuous (fun p : ℝ × α => (w p.2, γ0 A B X c p.1 p.2)) :=
    (hw.comp continuous_snd).prodMk c0
  have k0 := hf.cont.comp pr
  have k1 := hf.cont_d1.comp pr
  have k2 := hf.cont_d2.comp pr
  exact ⟨k0, k1.clm_apply c1, ((k2.clm_apply c1).clm_apply c1).add (k1.clm_apply c2)⟩

end Curve

/-! ### The series step -/

lemma conj_unitIm {k X : Q} (hk : ‖k‖ = 1) (hX : UnitIm X) : UnitIm (star k * X * k) := by
  refine ⟨?_, by rw [norm_mul, norm_mul, norm_star, hk, hX.norm, one_mul, one_mul]⟩
  have h := hX.re
  simp [Quaternion.re_mul, h]
  ring

lemma star_mul_rot {k X : Q} (hk : ‖k‖ = 1) (s : ℝ) (q : Q) :
    star k * (rot X s * q) = rot (star k * X * k) s * (star k * q) := by
  have e1 : star k * k = 1 := by
    rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, hk, one_mul,
      Quaternion.coe_one]
  have e2 : k * star k = 1 := by
    rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, hk, one_mul,
      Quaternion.coe_one]
  have key : star k * rot X s = rot (star k * X * k) s * star k := by
    unfold rot
    rw [mul_add, add_mul, ← Quaternion.coe_commutes, mul_smul_comm, smul_mul_assoc]
    congr 2
    rw [mul_assoc (star k * X), e2, mul_one]
  rw [← mul_assoc, key, mul_assoc]

/-- A rescaled parameter multiplies the curvature of the logarithm by `c²`. -/
lemma curv_scale (L : ℝ → ℝ) (c : ℝ) :
    deriv (deriv (fun t => L (c * t))) 0 = c ^ 2 * deriv (deriv L) 0 := by
  have h1 : deriv (fun t => L (c * t)) = fun t => c * deriv L (c * t) :=
    funext fun t => by rw [deriv_comp_mul_left, smul_eq_mul]
  rw [h1, deriv_const_mul_field, deriv_comp_mul_left, smul_eq_mul, mul_zero]
  ring

lemma contDiff_logrot {f : Q → ℝ} (hf : ContDiff ℝ 2 f) (hp : ∀ q : Q, ‖q‖ = 1 → 0 < f q)
    {q X : Q} (hq : ‖q‖ = 1) (hX : UnitIm X) :
    ContDiff ℝ (1 + 1) (fun t => Real.log (f (rot X t * q))) := by
  have hc : ContDiff ℝ 2 (fun t => rot X t * q) := (contDiff_rot X).mul contDiff_const
  rw [one_add_one_eq_two]
  exact (hf.comp hc).log (fun t => (hp _ (by rw [norm_mul, norm_rot hX, hq, one_mul])).ne')

section Series
variable {Ω : Type*} [TopologicalSpace Ω] [CompactSpace Ω] [MeasurableSpace Ω]
  [OpensMeasurableSpace Ω] (ν : Measure Ω) [IsFiniteMeasure ν]
  (μ : Measure G) [IsProbabilityMeasure μ] [μ.IsMulLeftInvariant]
  {f₁ f₂ : Ω → Q → ℝ}

omit [μ.IsMulLeftInvariant] in
lemma fconv_eq_prod (h₁ : Fam f₁) (h₂ : Fam f₂) (h : Q) :
    fconv ν μ f₁ f₂ h
      = ∫ p : Ω × G, f₁ p.1 (p.2 : Q) * f₂ p.1 (star (p.2 : Q) * h) ∂(ν.prod μ) := by
  have cv : Continuous (fun p : Ω × G => (p.2 : Q)) := continuous_subtype_val.comp continuous_snd
  have c : Continuous (fun p : Ω × G => f₁ p.1 (p.2 : Q) * f₂ p.1 (star (p.2 : Q) * h)) :=
    (h₁.cont.comp (continuous_fst.prodMk cv)).mul
      (h₂.cont.comp (continuous_fst.prodMk (cv.star.mul continuous_const)))
  exact (integral_prod _ (integrable_of_cont (ν.prod μ) c)).symm

/-- The substitution `k → e^{stX} k`. -/
lemma fconv_shift {X : Q} (hX : UnitIm X) (s t : ℝ) (h : Q) :
    fconv ν μ f₁ f₂ (rot X t * h)
      = ∫ ω, ∫ k : G, f₁ ω (rot X (s * t) * (k : Q))
          * f₂ ω (star (k : Q) * (rot X ((1 - s) * t) * h)) ∂μ ∂ν := by
  unfold fconv
  congr 1
  funext ω
  rw [← integral_mul_left_eq_self (μ := μ)
    (fun k : G => f₁ ω (k : Q) * f₂ ω (star (k : Q) * (rot X t * h))) (grot X hX (s * t))]
  congr 1
  funext k
  have e : ((grot X hX (s * t) * k : G) : Q) = rot X (s * t) * (k : Q) := rfl
  have e1 : star (rot X (s * t)) * rot X (s * t) = 1 := by
    rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, norm_rot hX, one_mul,
      Quaternion.coe_one]
  have e2 : rot X t = rot X (s * t) * rot X ((1 - s) * t) := by
    rw [rot_add hX]; congr 1; ring
  rw [e, star_mul, e2]
  congr 2
  simp only [mul_assoc]
  rw [← mul_assoc (star (rot X (s * t))), e1, one_mul]

/-- **The series step.** If `-D_X² log f₁ ≤ j₁` and `-D_X² log f₂ ≤ j₂` along all left rotations,
then `-D_X² log F ≤ j₁ j₂ / (j₁ + j₂)` for the fibred convolution `F`. -/
theorem series_step (h₁ : Fam f₁) (h₂ : Fam f₂) {j₁ j₂ : ℝ} (hj₁ : 0 < j₁) (hj₂ : 0 < j₂)
    (s₁ : SemiL f₁ j₁) (s₂ : SemiL f₂ j₂) {h X : Q} (hh : ‖h‖ = 1) (hX : UnitIm X) :
    HsL (fconv ν μ f₁ f₂) h X ≤ j₁ * j₂ / (j₁ + j₂) := by
  have hj : 0 < j₁ + j₂ := add_pos hj₁ hj₂
  by_cases hν : ν = 0
  · have e : (fun t => Real.log (fconv ν μ f₁ f₂ (rot X t * h))) = fun _ => 0 := by
      funext t; simp [fconv, hν]
    unfold HsL
    rw [e]
    simp only [deriv_const', neg_zero]
    positivity
  set s := j₂ / (j₁ + j₂) with hs
  let w : Ω × G → Ω := Prod.fst
  let K : Ω × G → Q := fun p => (p.2 : Q)
  have cw : Continuous w := continuous_fst
  have cK : Continuous K := continuous_subtype_val.comp continuous_snd
  let one : Ω × G → Q := fun _ => 1
  have c1 : Continuous one := continuous_const
  let Xc : Ω × G → Q := fun _ => X
  have cX : Continuous Xc := continuous_const
  let hc : Ω × G → Q := fun _ => h
  have chc : Continuous hc := continuous_const
  have cKs : Continuous (fun p => star (K p)) := cK.star
  -- the two factors along their curves
  let a0 := g0 f₁ w one K Xc s
  let a1 := g1 f₁ w one K Xc s
  let a2 := g2 f₁ w one K Xc s
  let b0 := g0 f₂ w (fun p => star (K p)) hc Xc (1 - s)
  let b1 := g1 f₂ w (fun p => star (K p)) hc Xc (1 - s)
  let b2 := g2 f₂ w (fun p => star (K p)) hc Xc (1 - s)
  obtain ⟨ca0, ca1, ca2⟩ := cont_g h₁ cw c1 cK cX s
  obtain ⟨cb0, cb1, cb2⟩ := cont_g h₂ cw cKs chc cX (1 - s)
  have ea : ∀ t p, a0 t p = f₁ p.1 (rot X (s * t) * (p.2 : Q)) := by
    intro t p
    change f₁ p.1 (1 * rot X (s * t) * (p.2 : Q)) = _
    rw [one_mul]
  have eb : ∀ t p, b0 t p = f₂ p.1 (star (p.2 : Q) * (rot X ((1 - s) * t) * h)) := by
    intro t p
    change f₂ p.1 (star (p.2 : Q) * rot X ((1 - s) * t) * h) = _
    rw [mul_assoc]
  have na : ∀ t (p : Ω × G), ‖rot X (s * t) * (p.2 : Q)‖ = 1 := by
    intro t p; rw [norm_mul, norm_rot hX, norm_coe, one_mul]
  have nb : ∀ t (p : Ω × G), ‖star (p.2 : Q) * (rot X ((1 - s) * t) * h)‖ = 1 := by
    intro t p; rw [norm_mul, norm_star, norm_coe, norm_mul, norm_rot hX, hh, one_mul, one_mul]
  have pa : ∀ t p, 0 < a0 t p := fun t p => by rw [ea]; exact h₁.pos _ _ (na t p)
  have pb : ∀ t p, 0 < b0 t p := fun t p => by rw [eb]; exact h₂.pos _ _ (nb t p)
  have e : (fun t => Real.log (fconv ν μ f₁ f₂ (rot X t * h)))
      = fun t => Real.log (∫ p, a0 t p * b0 t p ∂(ν.prod μ)) := by
    funext t
    have i : Integrable (fun p => a0 t p * b0 t p) (ν.prod μ) :=
      integrable_of_cont (ν.prod μ) ((ca0.comp (Continuous.prodMk_right t)).mul
        (cb0.comp (Continuous.prodMk_right t)))
    rw [fconv_shift ν μ hX s t h, integral_prod _ i]
    simp only [ea, eb]
  unfold HsL
  rw [e]
  have hne : ν.prod μ ≠ 0 := by
    intro h0
    have := congrArg (fun m : Measure (Ω × G) => m Set.univ) h0
    rw [← Set.univ_prod_univ] at this
    simp only [Measure.prod_prod, measure_univ, mul_one, Measure.coe_zero, Pi.zero_apply] at this
    exact hν (Measure.measure_univ_eq_zero.1 this)
  refine logInt_le (ν.prod μ) hne
    (F := fun t p => a0 t p * b0 t p)
    (F1 := fun t p => a1 t p * b0 t p + a0 t p * b1 t p)
    (F2 := fun t p => (a2 t p * b0 t p + a1 t p * b1 t p) + (a1 t p * b1 t p + a0 t p * b2 t p))
    (ca0.mul cb0) ((ca1.mul cb0).add (ca0.mul cb1))
    (((ca2.mul cb0).add (ca1.mul cb1)).add ((ca1.mul cb1).add (ca0.mul cb2)))
    (fun t p => (hasDerivAt_g0 h₁ s t p hX).mul (hasDerivAt_g0 h₂ (1 - s) t p hX))
    (fun t p => ((hasDerivAt_g1 h₁ s t p hX).mul (hasDerivAt_g0 h₂ (1 - s) t p hX)).add
      ((hasDerivAt_g0 h₁ s t p hX).mul (hasDerivAt_g1 h₂ (1 - s) t p hX)))
    (fun t p => mul_pos (pa t p) (pb t p)) (fun p => ?_)
  -- the pointwise bound
  set k : Q := (p.2 : Q) with hk
  have nk : ‖k‖ = 1 := norm_coe p.2
  set Y := star k * X * k with hY
  have uY : UnitIm Y := conj_unitIm nk hX
  set q := star k * h with hq
  have nq : ‖q‖ = 1 := by rw [hq, norm_mul, norm_star, nk, hh, one_mul]
  set L1 := fun t => Real.log (f₁ p.1 (rot X t * k)) with hL1
  set L2 := fun t => Real.log (f₂ p.1 (rot Y t * q)) with hL2
  have s1 := contDiff_logrot (h₁.smooth p.1) (h₁.pos p.1) nk hX
  have s2 := contDiff_logrot (h₂.smooth p.1) (h₂.pos p.1) nq uY
  have el : (fun t => Real.log (a0 t p * b0 t p)) = fun t => L1 (s * t) + L2 ((1 - s) * t) := by
    funext t
    rw [Real.log_mul (pa t p).ne' (pb t p).ne', ea, eb, star_mul_rot (norm_coe p.2)]
  have d1 : Differentiable ℝ (fun t => L1 (s * t)) :=
    (s1.differentiable (by norm_num)).comp (differentiable_id.const_mul s)
  have d2 : Differentiable ℝ (fun t => L2 ((1 - s) * t)) :=
    (s2.differentiable (by norm_num)).comp (differentiable_id.const_mul (1 - s))
  have dd : ∀ (L : ℝ → ℝ), ContDiff ℝ (1 + 1) L → ∀ c : ℝ,
      Differentiable ℝ (deriv (fun t => L (c * t))) := by
    intro L hL c
    have : ContDiff ℝ (1 + 1) (fun t => L (c * t)) := hL.comp (contDiff_const.mul contDiff_id)
    exact (contDiff_succ_iff_deriv.1 this).2.2.differentiable one_ne_zero
  have dsum : deriv (fun t => L1 (s * t) + L2 ((1 - s) * t))
      = fun t => deriv (fun t => L1 (s * t)) t + deriv (fun t => L2 ((1 - s) * t)) t :=
    funext fun t => ((d1 t).hasDerivAt.add (d2 t).hasDerivAt).deriv
  have dsum2 := ((dd L1 s1 s 0).hasDerivAt.add (dd L2 s2 (1 - s) 0).hasDerivAt).deriv
  simp only [Pi.add_def] at dsum2
  rw [el, dsum, dsum2, curv_scale, curv_scale]
  have b1 : -deriv (deriv L1) 0 ≤ j₁ := s₁ p.1 k X nk hX
  have b2 : -deriv (deriv L2) 0 ≤ j₂ := s₂ p.1 q Y nq uY
  have m1 := mul_le_mul_of_nonneg_left b1 (sq_nonneg s)
  have m2 := mul_le_mul_of_nonneg_left b2 (sq_nonneg (1 - s))
  have alg : s ^ 2 * j₁ + (1 - s) ^ 2 * j₂ = j₁ * j₂ / (j₁ + j₂) := by
    rw [hs]; field_simp; ring
  linarith

/-- The statement is not vacuous: along every left rotation, `F > 0` (if `ν ≠ 0`) and
`log F` is twice differentiable. -/
theorem fconv_regular (h₁ : Fam f₁) (h₂ : Fam f₂) (hν : ν ≠ 0) {h X : Q} (hh : ‖h‖ = 1)
    (hX : UnitIm X) :
    (∀ t, 0 < fconv ν μ f₁ f₂ (rot X t * h)) ∧
    Differentiable ℝ (fun t => Real.log (fconv ν μ f₁ f₂ (rot X t * h))) ∧
    Differentiable ℝ (deriv (fun t => Real.log (fconv ν μ f₁ f₂ (rot X t * h)))) := by
  let w : Ω × G → Ω := Prod.fst
  let K : Ω × G → Q := fun p => (p.2 : Q)
  have cw : Continuous w := continuous_fst
  have cK : Continuous K := continuous_subtype_val.comp continuous_snd
  have cKs : Continuous (fun p => star (K p)) := cK.star
  let Xc : Ω × G → Q := fun _ => X
  have cX : Continuous Xc := continuous_const
  let hc : Ω × G → Q := fun _ => h
  have chc : Continuous hc := continuous_const
  let c0 : Ω × G → ℝ → ℝ := fun p _ => f₁ p.1 (p.2 : Q)
  let b0 := g0 f₂ w (fun p => star (K p)) hc Xc 1
  let b1 := g1 f₂ w (fun p => star (K p)) hc Xc 1
  let b2 := g2 f₂ w (fun p => star (K p)) hc Xc 1
  obtain ⟨cb0, cb1, cb2⟩ := cont_g h₂ cw cKs chc cX 1
  have ca : Continuous (fun x : ℝ × (Ω × G) => f₁ x.2.1 (x.2.2 : Q)) :=
    h₁.cont.comp ((cw.comp continuous_snd).prodMk (cK.comp continuous_snd))
  have eb : ∀ t p, b0 t p = f₂ p.1 (star (p.2 : Q) * (rot X t * h)) := by
    intro t p
    change f₂ p.1 (star (p.2 : Q) * rot X (1 * t) * h) = _
    rw [one_mul, mul_assoc]
  let F := fun t p => f₁ p.1 (p.2 : Q) * b0 t p
  let F1 := fun (t : ℝ) (p : Ω × G) => f₁ p.1 (p.2 : Q) * b1 t p
  let F2 := fun (t : ℝ) (p : Ω × G) => f₁ p.1 (p.2 : Q) * b2 t p
  have cF : Continuous (Function.uncurry F) := ca.mul cb0
  have cF1 : Continuous (Function.uncurry F1) := ca.mul cb1
  have cF2 : Continuous (Function.uncurry F2) := ca.mul cb2
  have pF : ∀ t p, 0 < F t p := by
    intro t p
    refine mul_pos (h₁.pos _ _ (norm_coe _)) ?_
    rw [eb]
    exact h₂.pos _ _ (by rw [norm_mul, norm_star, norm_coe, norm_mul, norm_rot hX, hh, one_mul,
      one_mul])
  have d0 := hasDerivAt_integral_compact (ν.prod μ) cF cF1
    (fun t p => (hasDerivAt_g0 h₂ 1 t p hX).const_mul _)
  have d1 := hasDerivAt_integral_compact (ν.prod μ) cF1 cF2
    (fun t p => (hasDerivAt_g1 h₂ 1 t p hX).const_mul _)
  have eF : (fun t => fconv ν μ f₁ f₂ (rot X t * h)) = fun t => ∫ p, F t p ∂(ν.prod μ) := by
    funext t
    rw [fconv_eq_prod ν μ h₁ h₂]
    simp only [F, eb]
  have hne : ν.prod μ ≠ 0 := by
    intro h0
    have := congrArg (fun m : Measure (Ω × G) => m Set.univ) h0
    rw [← Set.univ_prod_univ] at this
    simp only [Measure.prod_prod, measure_univ, mul_one, Measure.coe_zero, Pi.zero_apply] at this
    exact hν (Measure.measure_univ_eq_zero.1 this)
  have pos : ∀ t, 0 < ∫ p, F t p ∂(ν.prod μ) := by
    intro t
    have i : Integrable (F t) (ν.prod μ) :=
      integrable_of_cont (ν.prod μ) (cF.comp (Continuous.prodMk_right t))
    apply (integral_pos_iff_support_of_nonneg (fun p => (pF t p).le) i).2
    rw [show Function.support (F t) = Set.univ from
      Set.eq_univ_of_forall (fun p => (pF t p).ne')]
    exact Measure.measure_univ_pos.2 hne
  have eF' : ∀ t, fconv ν μ f₁ f₂ (rot X t * h) = ∫ p, F t p ∂(ν.prod μ) := congrFun eF
  have dl : ∀ t, HasDerivAt (fun t => Real.log (fconv ν μ f₁ f₂ (rot X t * h)))
      ((∫ p, F1 t p ∂(ν.prod μ)) / ∫ p, F t p ∂(ν.prod μ)) t := by
    intro t
    simp only [eF']
    exact (d0 t).log (pos t).ne'
  refine ⟨fun t => by rw [eF']; exact pos t, fun t => (dl t).differentiableAt, ?_⟩
  rw [show deriv (fun t => Real.log (fconv ν μ f₁ f₂ (rot X t * h)))
    = fun t => (∫ p, F1 t p ∂(ν.prod μ)) / ∫ p, F t p ∂(ν.prod μ) from
      funext fun t => (dl t).deriv]
  exact fun t => ((d1 t).div (d0 t) (pos t).ne').differentiableAt

/-- `j` is the best constant of the curvature bound along left rotations for the family `f`. -/
def BestL {Ω : Type*} (f : Ω → Q → ℝ) (j : ℝ) : Prop := IsLeast {x | SemiL f x} j

/-- **Corollary**: `1 / j(T₁ + T₂) ≥ 1 / j(T₁) + 1 / j(T₂)` for the best constants. -/
theorem one_div_best_superadditive (h₁ : Fam f₁) (h₂ : Fam f₂) {j₁ j₂ j : ℝ}
    (hj₁ : 0 < j₁) (hj₂ : 0 < j₂) (hj : 0 < j) (b₁ : BestL f₁ j₁) (b₂ : BestL f₂ j₂)
    (b : BestL (fun _ : Unit => fconv ν μ f₁ f₂) j) :
    1 / j₁ + 1 / j₂ ≤ 1 / j := by
  have hle : j ≤ j₁ * j₂ / (j₁ + j₂) :=
    b.2 fun _ _ _ hq hX => series_step ν μ h₁ h₂ hj₁ hj₂ b₁.1 b₂.1 hq hX
  have e : 1 / j₁ + 1 / j₂ = 1 / (j₁ * j₂ / (j₁ + j₂)) := by
    rw [one_div_div]; field_simp; ring
  rw [e]
  exact one_div_le_one_div_of_le hj hle

end Series

#print axioms series_step
#print axioms fconv_regular
#print axioms one_div_best_superadditive

end YM.MK
