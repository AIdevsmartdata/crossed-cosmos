import KC_Hopf

/-! # Theorem 6 of the article for SU(2) with its Haar measure

Width one: the free links are one SU(2) variable `q (k, v)` per interior layer `k` and transverse
site `v`; the end links are `1` and `e^{ΘX}`. The action is `β Σ Re(U* U')`. -/

open MeasureTheory Real Filter Topology Finset

namespace YM.Mur

open YM.MK (G Q qI haarG UnitIm)

/-! ### Product of the Hopf identity -/

noncomputable def wd (r : ℝ) : ℝ := max (2 * r) 0

lemma cont_wd : Continuous (fun z : S => wd z.1) :=
  (continuous_const.mul continuous_fst).max continuous_const

lemma int_wd : Integrable (fun z : S => wd z.1) muS := by
  obtain ⟨C, hC⟩ := ((isCompact_Icc (a := (0:ℝ)) (b := 1)).prod
    (isCompact_univ (X := T × T))).exists_bound_of_continuousOn cont_wd.continuousOn
  refine Integrable.of_bound cont_wd.aestronglyMeasurable C ?_
  exact (Measure.quasiMeasurePreserving_fst.ae (ae_restrict_mem measurableSet_Icc)).mono
    fun z hz => hC z ⟨hz, Set.mem_univ _⟩

noncomputable def nu0 : Measure S := muS.withDensity (fun z => ENNReal.ofReal (wd z.1))

instance : IsFiniteMeasure nu0 := isFiniteMeasure_withDensity_ofReal int_wd.2

lemma ae_unit : ∀ᵐ z ∂muS, z.1 ∈ Set.Icc (0:ℝ) 1 :=
  Measure.quasiMeasurePreserving_fst.ae (ae_restrict_mem measurableSet_Icc)

lemma map_nu0 : nu0.map hopf = haarG := by
  have : IsFiniteMeasure (nu0.map hopf) := Measure.isFiniteMeasure_map _ _
  refine ext_of_forall_integral_eq_of_IsFiniteMeasure (fun f => ?_)
  rw [integral_map cont_hopf.measurable.aemeasurable f.continuous.aestronglyMeasurable]
  unfold nu0
  rw [integral_withDensity_eq_integral_toReal_smul
    (cont_wd.measurable.ennreal_ofReal) (Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
  have e : ∫ z, (ENNReal.ofReal (wd z.1)).toReal • f (hopf z) ∂muS
      = ∫ z, 2 * (z.1 * f (hopf z)) ∂muS := by
    refine integral_congr_ae (ae_unit.mono fun z hz => ?_)
    have : wd z.1 = 2 * z.1 := max_eq_left (by linarith [hz.1])
    simp only [this, ENNReal.toReal_ofReal (by linarith [hz.1] : (0:ℝ) ≤ 2 * z.1),
      smul_eq_mul]
    ring
  rw [e, integral_const_mul, hopf_haar f.continuous]
  ring

variable {I : Type*} [Fintype I] [DecidableEq I]

lemma pi_nu0 : Measure.pi (fun _ : I => nu0)
    = (ms I).withDensity (fun z => ENNReal.ofReal (∏ x, wd (z x).1)) := by
  refine Measure.pi_eq (fun s hs => ?_)
  have w0 : ∀ r, 0 ≤ wd r := fun r => le_max_right _ _
  have cp : Continuous (fun z : I → S => ∏ x, wd (z x).1) :=
    continuous_finset_prod _ fun x _ => cont_wd.comp (continuous_apply x)
  rw [withDensity_apply _ (MeasurableSet.univ_pi hs),
    ← ofReal_integral_eq_lintegral_ofReal (integ_s cp).restrict
      (Eventually.of_forall fun z => prod_nonneg fun x _ => w0 _)]
  rw [Measure.restrict_pi_pi, integral_fintype_prod_eq_prod (fun _ (u : S) => wd u.1),
    ENNReal.ofReal_prod_of_nonneg (fun x _ => integral_nonneg fun u => w0 _)]
  refine prod_congr rfl fun x _ => ?_
  unfold nu0
  rw [withDensity_apply _ (hs x), ofReal_integral_eq_lintegral_ofReal int_wd.restrict
    (Eventually.of_forall fun u => w0 _)]

/-- **The product identity**: `∫ Π r F(hopf) = (1/2)^n ∫ F dHaar^n`. -/
theorem hopf_haar_pi {F : (I → G) → ℝ} (cF : Continuous F) :
    ∫ z, (∏ x, (z x).1) * F (fun x => hopf (z x)) ∂ms I
      = (1 / 2) ^ Fintype.card I * ∫ q, F q ∂Measure.pi (fun _ : I => haarG) := by
  have ch : Measurable (fun (z : I → S) (x : I) => hopf (z x)) :=
    measurable_pi_lambda _ fun x => cont_hopf.measurable.comp (measurable_pi_apply x)
  have mp : (Measure.pi (fun _ : I => nu0)).map (fun z x => hopf (z x))
      = Measure.pi (fun _ : I => haarG) := by
    have : ∀ _ : I, SigmaFinite (nu0.map hopf) := fun _ => by rw [map_nu0]; infer_instance
    rw [Measure.pi_map_pi (fun _ => cont_hopf.measurable.aemeasurable), map_nu0]
  have cp : Continuous (fun z : I → S => ∏ x, wd (z x).1) :=
    continuous_finset_prod _ fun x _ => cont_wd.comp (continuous_apply x)
  rw [← mp, integral_map ch.aemeasurable cF.aestronglyMeasurable, pi_nu0,
    integral_withDensity_eq_integral_toReal_smul cp.measurable.ennreal_ofReal
      (Eventually.of_forall fun _ => ENNReal.ofReal_lt_top), ← integral_const_mul]
  refine integral_congr_ae (ae_Ks.mono fun z hz => ?_)
  have w : ∀ x, wd (z x).1 = 2 * (z x).1 := fun x =>
    max_eq_left (by linarith [(hz x (Set.mem_univ _)).1.1])
  have p0 : 0 ≤ ∏ x, wd (z x).1 := prod_nonneg fun x _ => le_max_right _ _
  simp only [ENNReal.toReal_ofReal p0, smul_eq_mul]
  rw [prod_congr rfl fun x _ => w x, prod_mul_distrib, prod_const, card_univ, ← mul_assoc,
    ← mul_assoc, ← mul_pow]
  norm_num

/-! ### The SU(2) slab -/

variable {V Et : Type*} [Fintype V] [DecidableEq V] [Fintype Et] (p q : Et → V)

/-- `e^{ΘX}` as an element of SU(2). -/
noncomputable def rotG (X : Q) (hX : UnitIm X) (Θ : ℝ) : G :=
  ⟨YM.MK.rot X Θ, by simpa using YM.MK.norm_rot hX Θ⟩

/-- The layers: `1`, the free variables, then `e^{ΘX}`. -/
noncomputable def UG (m : ℕ) (E : G) (u : Fin m × V → G) (k : ℕ) (v : V) : G :=
  if k = 0 then 1 else if h : k - 1 < m then u (⟨k - 1, h⟩, v) else E

/-- `β Σ Re(U* U')` over all links of the layers. -/
noncomputable def ActG (β : ℝ) (m : ℕ) (W : ℕ → V → G) : ℝ :=
  β * (∑ k ∈ range (m + 1), ∑ v, (star (W k v : Q) * (W (k + 1) v : Q)).re)
  + β * ∑ k ∈ range m, ∑ e, (star (W (k + 1) (p e) : Q) * (W (k + 1) (q e) : Q)).re

/-- **The SU(2) slab partition function** `Z_a(e^{ΘX})`, `a = m+1`. -/
noncomputable def Zg (β : ℝ) (m : ℕ) (X : Q) (hX : UnitIm X) (Θ : ℝ) : ℝ :=
  ∫ u, Real.exp (ActG p q β m (UG m (rotG X hX Θ) u))
    ∂Measure.pi (fun _ : Fin m × V => haarG)

lemma cont_ActG (β : ℝ) (m : ℕ) (E : G) :
    Continuous (fun u : Fin m × V → G => ActG p q β m (UG m E u)) := by
  have c : ∀ k v, Continuous (fun u : Fin m × V → G => (UG m E u k v : Q)) := by
    intro k v
    refine continuous_subtype_val.comp ?_
    unfold UG
    split_ifs
    exacts [continuous_const, continuous_apply _, continuous_const]
  unfold ActG
  exact (continuous_const.mul (continuous_finset_sum _ fun k _ => continuous_finset_sum _
    fun v _ => Quaternion.continuous_re.comp ((c _ _).star.mul (c _ _)))).add
    (continuous_const.mul (continuous_finset_sum _ fun k _ => continuous_finset_sum _
      fun e _ => Quaternion.continuous_re.comp ((c _ _).star.mul (c _ _))))

lemma hopf_one : hopf (1, 0, 0) = 1 := by
  apply Subtype.ext
  show hopfQ (1, 0, 0) = 1
  unfold hopfQ
  have c : clip 1 = 1 := clip_of ⟨zero_le_one, le_rfl⟩
  have c0 : cosT 0 = 1 := by rw [← AddCircle.coe_zero, cosT_coe, Real.cos_zero]
  have s0 : sinT 0 = 0 := by rw [← AddCircle.coe_zero, sinT_coe, Real.sin_zero]
  apply QuaternionAlgebra.ext <;> simp [c, c0, s0] <;> rfl

lemma hopf_rot (Θ : ℝ) : hopf (1, (Θ : T), 0) = rotG qI YM.MK.unitIm_qI Θ := by
  apply Subtype.ext
  show hopfQ (1, (Θ : T), 0) = YM.MK.rot qI Θ
  unfold hopfQ YM.MK.rot
  have c : clip 1 = 1 := clip_of ⟨zero_le_one, le_rfl⟩
  apply QuaternionAlgebra.ext <;> simp [c, cosT_coe, sinT_coe, qI]

/-- The coordinate model of `KC_Couche` is the SU(2) slab, up to the constant `2^{-n}`. -/
lemma Zsl_eq_Zg (β : ℝ) (m : ℕ) (Θ : ℝ) :
    Zsl p q β m Θ
      = (1 / 2) ^ Fintype.card (Fin m × V) * Zg p q β m qI YM.MK.unitIm_qI Θ := by
  unfold Zsl Zg
  rw [← hopf_haar_pi (F := fun u => Real.exp (ActG p q β m
    (UG m (rotG qI YM.MK.unitIm_qI Θ) u))) (cont_ActG p q β m _).rexp]
  refine integral_congr_ae (ae_Ks.mono fun z hz => ?_)
  have one : (1:ℝ) ∈ Set.Icc (0:ℝ) 1 := ⟨zero_le_one, le_rfl⟩
  have r : ∀ k v, (Ul m Θ z k v).1 ∈ Set.Icc (0:ℝ) 1 := by
    intro k v
    unfold Ul
    split_ifs
    exacts [one, (hz _ (Set.mem_univ _)).1, one]
  have h : ∀ k v, hopf (Ul m Θ z k v)
      = UG m (rotG qI YM.MK.unitIm_qI Θ) (fun x => hopf (z x)) k v := by
    intro k v
    unfold Ul UG
    split_ifs
    exacts [hopf_one, rfl, hopf_rot Θ]
  have d : ∀ k v k' v', dot (Ul m Θ z k v) (Ul m Θ z k' v')
      = (star (UG m (rotG qI YM.MK.unitIm_qI Θ) (fun x => hopf (z x)) k v : Q)
          * (UG m (rotG qI YM.MK.unitIm_qI Θ) (fun x => hopf (z x)) k' v' : Q)).re := by
    intro k v k' v'
    rw [dot_hopf (r _ _) (r _ _), ← h, ← h]
    rfl
  show _ * Real.exp _ = _ * Real.exp _
  congr 2
  unfold Act ActG
  simp only [d]

/-- The end value `e^{ΘX}` can be conjugated to `e^{Θi}`. -/
lemma exists_conj {X : Q} (hX : UnitIm X) : ∃ g : G, qI * (g : Q) = (g : Q) * X := by
  have uI := YM.MK.unitIm_qI
  by_cases h : 1 - qI * X = 0
  · have j : ‖ej‖ = 1 := by
      rw [YM.MK.norm_one_iff]; simp [ej]
    refine ⟨⟨ej, by simpa using j⟩, ?_⟩
    have X' : X = -qI := by
      have a : qI * X = 1 := (sub_eq_zero.1 h).symm
      have b := congrArg (fun w => qI * w) a
      simp only [← mul_assoc, uI.mul_self, neg_one_mul, mul_one] at b
      rw [← b, neg_neg]
    show qI * ej = ej * X
    rw [X']
    apply QuaternionAlgebra.ext <;> simp [qI, ej]
  · set k := 1 - qI * X with hk
    have comm : qI * k = k * X := by
      rw [hk, mul_sub, sub_mul, mul_one, one_mul, ← mul_assoc, uI.mul_self, mul_assoc,
        hX.mul_self]
      simp only [neg_one_mul, mul_neg_one, sub_neg_eq_add]
      rw [add_comm]
    have n0 : ‖k‖ ≠ 0 := norm_ne_zero_iff.2 h
    have nk : ‖(‖k‖⁻¹ : ℝ) • k‖ = 1 := by
      rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ n0]
    refine ⟨⟨(‖k‖⁻¹ : ℝ) • k, by simpa using nk⟩, ?_⟩
    show qI * ((‖k‖⁻¹ : ℝ) • k) = ((‖k‖⁻¹ : ℝ) • k) * X
    rw [mul_smul_comm, smul_mul_assoc, comm]

/-- All unit imaginary directions give the same partition function. -/
lemma Zg_axis (β : ℝ) (m : ℕ) {X : Q} (hX : UnitIm X) (Θ : ℝ) :
    Zg p q β m X hX Θ = Zg p q β m qI YM.MK.unitIm_qI Θ := by
  obtain ⟨g, hg⟩ := exists_conj hX
  set c : G → G := fun u => g⁻¹ * u * g with hc
  have mpc : MeasurePreserving c haarG haarG :=
    (measurePreserving_mul_right haarG g).comp (measurePreserving_mul_left haarG g⁻¹)
  have emb : MeasurableEmbedding c :=
    ((MeasurableEquiv.mulLeft g⁻¹).trans (MeasurableEquiv.mulRight g)).measurableEmbedding
  have mpP : MeasurePreserving (fun (u : Fin m × V → G) x => c (u x))
      (Measure.pi fun _ => haarG) (Measure.pi fun _ => haarG) :=
    measurePreserving_pi _ _ (fun _ => mpc)
  have embP : MeasurableEmbedding (fun (u : Fin m × V → G) x => c (u x)) :=
    (MeasurableEquiv.piCongrRight fun _ : Fin m × V =>
      (MeasurableEquiv.mulLeft g⁻¹).trans (MeasurableEquiv.mulRight g)).measurableEmbedding
  unfold Zg
  rw [← mpP.integral_comp embP (fun u => Real.exp (ActG p q β m (UG m (rotG X hX Θ) u)))]
  refine integral_congr_ae (Eventually.of_forall fun u => ?_)
  have inv : ((g⁻¹ : G) : Q) = star (g : Q) := by
    have a : (g : Q) * ((g⁻¹ : G) : Q) = 1 := congrArg (fun w : G => (w : Q)) (mul_inv_cancel g)
    have b : star (g : Q) * (g : Q) = 1 := by
      rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, YM.MK.norm_coe, one_mul,
        Quaternion.coe_one]
    calc ((g⁻¹ : G) : Q) = star (g : Q) * (g : Q) * ((g⁻¹ : G) : Q) := by rw [b, one_mul]
      _ = star (g : Q) := by rw [mul_assoc, a, mul_one]
  have gs : star (g : Q) * (g : Q) = 1 := by
    rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, YM.MK.norm_coe, one_mul,
      Quaternion.coe_one]
  have sg : (g : Q) * star (g : Q) = 1 := by
    rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, YM.MK.norm_coe, one_mul,
      Quaternion.coe_one]
  have c1 : c 1 = 1 := by simp [hc]
  have cE : c (rotG qI YM.MK.unitIm_qI Θ) = rotG X hX Θ := by
    apply Subtype.ext
    show ((g⁻¹ : G) : Q) * YM.MK.rot qI Θ * (g : Q) = YM.MK.rot X Θ
    have m : YM.MK.rot qI Θ * (g : Q) = (g : Q) * YM.MK.rot X Θ := by
      unfold YM.MK.rot
      rw [add_mul, mul_add, Quaternion.coe_commutes, smul_mul_assoc, mul_smul_comm, hg]
    rw [inv, mul_assoc, m, ← mul_assoc, gs, one_mul]
  have layers : ∀ k v, UG m (rotG X hX Θ) (fun x => c (u x)) k v
      = c (UG m (rotG qI YM.MK.unitIm_qI Θ) u k v) := by
    intro k v
    unfold UG
    split_ifs
    exacts [c1.symm, rfl, cE.symm]
  have re : ∀ a b : G, (star (c a : Q) * (c b : Q)).re = (star (a : Q) * (b : Q)).re := by
    intro a b
    have e : ∀ a : G, (c a : Q) = star (g : Q) * (a : Q) * (g : Q) := by
      intro a
      show ((g⁻¹ : G) : Q) * (a : Q) * (g : Q) = _
      rw [inv]
    have r : star (c a : Q) * (c b : Q) = star (g : Q) * (star (a : Q) * (b : Q)) * (g : Q) := by
      rw [e, e, star_mul, star_mul, star_star]
      simp only [mul_assoc]
      rw [← mul_assoc (g : Q) (star (g : Q)), sg, one_mul]
    have comm : ∀ x y : Q, (x * y).re = (y * x).re := by
      intro x y; simp [Quaternion.re_mul]; ring
    rw [r, comm, ← mul_assoc, sg, one_mul]
  show Real.exp _ = Real.exp _
  congr 1
  unfold ActG
  simp only [layers, re]

lemma Zg_pos (β : ℝ) (m : ℕ) {X : Q} (hX : UnitIm X) (Θ : ℝ) : 0 < Zg p q β m X hX Θ := by
  have h := Zsl_pos p q β m Θ
  rw [Zsl_eq_Zg] at h
  rw [Zg_axis]
  exact pos_of_mul_pos_right h (by positivity)

/-- `F_a = -log Z_a`. -/
noncomputable def Fg (β : ℝ) (m : ℕ) (X : Q) (hX : UnitIm X) (Θ : ℝ) : ℝ :=
  -Real.log (Zg p q β m X hX Θ)

/-- `K_a = -(log Z_a)''(0)`. -/
noncomputable def Kg (β : ℝ) (m : ℕ) (X : Q) (hX : UnitIm X) : ℝ :=
  -deriv (deriv (fun Θ => Real.log (Zg p q β m X hX Θ))) 0

lemma log_Zsl (β : ℝ) (m : ℕ) {X : Q} (hX : UnitIm X) (Θ : ℝ) :
    Real.log (Zsl p q β m Θ)
      = Real.log ((1 / 2) ^ Fintype.card (Fin m × V)) + Real.log (Zg p q β m X hX Θ) := by
  rw [Zsl_eq_Zg, ← Zg_axis p q β m hX Θ,
    Real.log_mul (by positivity) (Zg_pos p q β m hX Θ).ne']

lemma Ksl_eq_Kg (β : ℝ) (m : ℕ) {X : Q} (hX : UnitIm X) : Ksl p q β m = Kg p q β m X hX := by
  unfold Ksl Kg
  have e : (fun Θ => Real.log (Zsl p q β m Θ))
      = fun Θ => Real.log ((1 / 2) ^ Fintype.card (Fin m × V))
        + Real.log (Zg p q β m X hX Θ) := funext fun Θ => log_Zsl p q β m hX Θ
  rw [e, deriv_const_add']

lemma Fsl_sub (β : ℝ) (m : ℕ) {X : Q} (hX : UnitIm X) (Θ : ℝ) :
    Fsl p q β m Θ - Fsl p q β m 0 = Fg p q β m X hX Θ - Fg p q β m X hX 0 := by
  unfold Fsl Fg
  rw [log_Zsl p q β m hX, log_Zsl p q β m hX]
  ring

variable {β : ℝ} (hβ : 0 ≤ β) (m m' : ℕ) {X : Q} (hX : UnitIm X)

include hβ in
/-- **Theorem 6 of the article for SU(2)**, `a = m+1`, `a' = m'+1`. -/
theorem su2_slab_series (Θ Θ' : ℝ) :
    Fg p q β (m + m' + 1) X hX (Θ + Θ') - Fg p q β (m + m' + 1) X hX 0
      ≤ (Fg p q β m X hX Θ - Fg p q β m X hX 0)
        + (Fg p q β m' X hX Θ' - Fg p q β m' X hX 0) := by
  have h := slab_series p q β hβ m m' Θ Θ'
  rwa [Fsl_sub p q β _ hX, Fsl_sub p q β _ hX, Fsl_sub p q β _ hX] at h

include hβ in
theorem su2_curvature_series (x y : ℝ) :
    Kg p q β (m + m' + 1) X hX * (x + y) ^ 2
      ≤ Kg p q β m X hX * x ^ 2 + Kg p q β m' X hX * y ^ 2 := by
  simp only [← Ksl_eq_Kg p q β _ hX]
  exact curvature_series p q β hβ m m' x y

include hβ in
theorem su2_one_div_series (h1 : 0 < Kg p q β m X hX) (h2 : 0 < Kg p q β m' X hX)
    (h3 : 0 < Kg p q β (m + m' + 1) X hX) :
    1 / Kg p q β m X hX + 1 / Kg p q β m' X hX ≤ 1 / Kg p q β (m + m' + 1) X hX := by
  simp only [← Ksl_eq_Kg p q β _ hX] at *
  exact one_div_series p q β hβ m m' h1 h2 h3

include hβ in
/-- `K̃_{2a} ≤ K̃_a`. -/
theorem su2_Ktilde_double :
    ((2 * m + 1 : ℕ) + 1 : ℝ) * Kg p q β (2 * m + 1) X hX / (Fintype.card V : ℝ)
      ≤ ((m : ℝ) + 1) * Kg p q β m X hX / (Fintype.card V : ℝ) := by
  simp only [← Ksl_eq_Kg p q β _ hX]
  exact Ktilde_double p q β hβ m

/-! ### The torus of the article -/

/-- The nearest-neighbour links of `ℤ/ℓ₂ × ℤ/ℓ₃`. -/
def tq (ℓ₂ ℓ₃ : ℕ) (e : (ZMod ℓ₂ × ZMod ℓ₃) × Fin 2) : ZMod ℓ₂ × ZMod ℓ₃ :=
  e.1 + if e.2 = 0 then (1, 0) else (0, 1)

include hβ hX in
theorem su2_slab_series_torus (ℓ₂ ℓ₃ : ℕ) [NeZero ℓ₂] [NeZero ℓ₃] (Θ Θ' : ℝ) :
    let F := fun a t => Fg (V := ZMod ℓ₂ × ZMod ℓ₃) Prod.fst (tq ℓ₂ ℓ₃) β a X hX t
    F (m + m' + 1) (Θ + Θ') - F (m + m' + 1) 0 ≤ (F m Θ - F m 0) + (F m' Θ' - F m' 0) :=
  su2_slab_series _ _ hβ m m' hX Θ Θ'

#print axioms hopf_haar_pi
#print axioms su2_slab_series
#print axioms su2_curvature_series
#print axioms su2_Ktilde_double
#print axioms su2_slab_series_torus

end YM.Mur
