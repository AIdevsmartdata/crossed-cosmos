import KC_Couche
import ZF_Calculus
import ZF_Haar

/-! # From Hopf coordinates to SU(2) with its Haar measure

`SU(2)` is the group `G` of unit quaternions with Haar probability `haarG`. -/

open MeasureTheory Real Filter Topology Finset

namespace YM.Mur

open YM.MK (G Q qI haarG)

open scoped Classical

def ei : Q := ⟨0, 1, 0, 0⟩
def ej : Q := ⟨0, 0, 1, 0⟩
def ek : Q := ⟨0, 0, 0, 1⟩

/-! ### The Hopf map -/

noncomputable def clip (r : ℝ) : ℝ := max 0 (min r 1)

lemma clip_of {r : ℝ} (h : r ∈ Set.Icc (0:ℝ) 1) : clip r = r := by
  unfold clip; rw [min_eq_left h.2, max_eq_right h.1]

lemma clip_sq (r : ℝ) : 0 ≤ 1 - clip r ^ 2 := by
  have a : 0 ≤ clip r := le_max_left _ _
  have b : clip r ≤ 1 := max_le zero_le_one (min_le_right _ _)
  nlinarith

/-- `(r, θ, φ) ↦ r cos θ + r sin θ i + √(1-r²) cos φ j + √(1-r²) sin φ k`. -/
noncomputable def hopfQ (z : S) : Q :=
  ⟨clip z.1 * cosT z.2.1, clip z.1 * sinT z.2.1,
    √(1 - clip z.1 ^ 2) * cosT z.2.2, √(1 - clip z.1 ^ 2) * sinT z.2.2⟩

lemma cos_sq_sin_sq (x : T) : cosT x ^ 2 + sinT x ^ 2 = 1 := by
  induction x using QuotientAddGroup.induction_on with | _ x => exact Real.cos_sq_add_sin_sq x

lemma norm_hopfQ (z : S) : ‖hopfQ z‖ = 1 := by
  rw [YM.MK.norm_one_iff]
  show (clip z.1 * cosT z.2.1) ^ 2 + (clip z.1 * sinT z.2.1) ^ 2
    + (√(1 - clip z.1 ^ 2) * cosT z.2.2) ^ 2 + (√(1 - clip z.1 ^ 2) * sinT z.2.2) ^ 2 = 1
  have h := Real.sq_sqrt (clip_sq z.1)
  have a := cos_sq_sin_sq z.2.1
  have b := cos_sq_sin_sq z.2.2
  linear_combination (clip z.1) ^ 2 * a + (√(1 - clip z.1 ^ 2)) ^ 2 * b + h

noncomputable def hopf (z : S) : G := ⟨hopfQ z, by simpa using norm_hopfQ z⟩

def mq (a b c d : ℝ) : Q := ⟨a, b, c, d⟩

lemma continuous_quat {α : Type*} [TopologicalSpace α] {a b c d : α → ℝ} (ca : Continuous a)
    (cb : Continuous b) (cc : Continuous c) (cd : Continuous d) :
    Continuous (fun x => mq (a x) (b x) (c x) (d x)) := by
  have e : (fun x => mq (a x) (b x) (c x) (d x))
      = fun x => ((a x : ℝ) : Q) + b x • ei + c x • ej + d x • ek := by
    funext x
    apply QuaternionAlgebra.ext <;> simp [mq, ei, ej, ek]
  rw [e]
  exact (((Quaternion.continuous_coe.comp ca).add (cb.smul continuous_const)).add
    (cc.smul continuous_const)).add (cd.smul continuous_const)

lemma cont_hopf : Continuous hopf := by
  refine Continuous.subtype_mk ?_ _
  have c1 : Continuous (fun z : S => clip z.1) :=
    continuous_const.max (continuous_fst.min continuous_const)
  have c2 : Continuous (fun z : S => √(1 - clip z.1 ^ 2)) :=
    Real.continuous_sqrt.comp (continuous_const.sub (c1.pow 2))
  have t : Continuous (fun z : S => z.2.1) := continuous_fst.comp continuous_snd
  have p : Continuous (fun z : S => z.2.2) := continuous_snd.comp continuous_snd
  exact continuous_quat (c1.mul (cont_cosT.comp t)) (c1.mul (cont_sinT.comp t))
    (c2.mul (cont_cosT.comp p)) (c2.mul (cont_sinT.comp p))

/-- The scalar product of two spins is `Re(u* w)`. -/
lemma dot_hopf {u w : S} (hu : u.1 ∈ Set.Icc (0:ℝ) 1) (hw : w.1 ∈ Set.Icc (0:ℝ) 1) :
    dot u w = (star (hopfQ u) * hopfQ w).re := by
  have s : ∀ a b : T, cosT (a - b) = cosT a * cosT b + sinT a * sinT b := by
    intro a b
    induction a using QuotientAddGroup.induction_on with | _ a => ?_
    induction b using QuotientAddGroup.induction_on with | _ b => exact Real.cos_sub a b
  unfold dot hopfQ
  rw [s, s, clip_of hu, clip_of hw, Quaternion.re_mul]
  simp only [QuaternionAlgebra.re_star, Quaternion.re_star, Quaternion.imI_star,
    Quaternion.imJ_star, Quaternion.imK_star]
  ring

/-! ### The Gaussian measure of directions -/

noncomputable def dir (x : Q) : G :=
  if h : x = 0 then 1 else ⟨(‖x‖⁻¹ : ℝ) • x, by
    rw [mem_sphere_zero_iff_norm, norm_smul, norm_inv, norm_norm,
      inv_mul_cancel₀ (norm_ne_zero_iff.2 h)]⟩

lemma measurable_dir : Measurable dir := by
  have : Measurable (fun x : Q => (dir x : Q)) := by
    have e : (fun x : Q => (dir x : Q))
        = fun x => if x = 0 then 1 else (‖x‖⁻¹ : ℝ) • x := by
      funext x
      unfold dir
      split_ifs <;> rfl
    rw [e]
    exact Measurable.ite (measurableSet_singleton _) measurable_const
      (measurable_norm.inv.smul measurable_id)
  exact this.subtype_mk

/-- `∫ f(x/‖x‖) e^{-‖x‖²} dx`. -/
noncomputable def gm (f : G → ℝ) : ℝ := ∫ x : Q, f (dir x) * Real.exp (-‖x‖ ^ 2)

lemma gauss_int : Integrable (fun x : Q => Real.exp (-‖x‖ ^ 2)) := by
  have h := GaussianFourier.integrable_cexp_neg_mul_sq_norm_add (V := Q) (b := 1)
    (by simp) 0 0
  have h' := h.norm
  refine h'.congr (Eventually.of_forall fun x => ?_)
  simp only [neg_mul, one_mul, zero_mul, add_zero, Complex.norm_exp, Complex.neg_re]
  norm_cast

variable {f : G → ℝ} (cf : Continuous f)

include cf in
lemma integrable_dir (g : G) : Integrable (fun x : Q => f (g * dir x) * Real.exp (-‖x‖ ^ 2)) := by
  obtain ⟨C, hC⟩ := (isCompact_univ (X := G)).exists_bound_of_continuousOn cf.continuousOn
  refine gauss_int.bdd_mul (c := C) ?_ (Eventually.of_forall fun x => hC _ (Set.mem_univ _))
  exact (cf.measurable.comp ((measurable_const_mul g).comp measurable_dir)).aestronglyMeasurable

/-- Left multiplication by a unit quaternion, as a linear isometry. -/
noncomputable def lm (g : G) : Q ≃ₗᵢ[ℝ] Q where
  toFun x := (g : Q) * x
  invFun x := star (g : Q) * x
  map_add' := mul_add _
  map_smul' c x := by simp [mul_smul_comm]
  left_inv x := by
    have h : star (g : Q) * (g : Q) = 1 := by
      rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, YM.MK.norm_coe, one_mul,
        Quaternion.coe_one]
    show star (g : Q) * ((g : Q) * x) = x
    rw [← mul_assoc, h, one_mul]
  right_inv x := by
    have h : (g : Q) * star (g : Q) = 1 := by
      rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, YM.MK.norm_coe, one_mul,
        Quaternion.coe_one]
    show (g : Q) * (star (g : Q) * x) = x
    rw [← mul_assoc, h, one_mul]
  norm_map' x := by
    show ‖(g : Q) * x‖ = ‖x‖
    rw [norm_mul, YM.MK.norm_coe, one_mul]

lemma gm_left (g : G) (f : G → ℝ) : gm (fun u => f (g * u)) = gm f := by
  have mp := (lm g).measurePreserving
  have e := mp.integral_comp (lm g).toHomeomorph.measurableEmbedding
    (fun x => f (dir x) * Real.exp (-‖x‖ ^ 2))
  unfold gm
  rw [← e]
  refine integral_congr_ae ?_
  have ne : ∀ᵐ x : Q, x ≠ 0 := by
    rw [ae_iff]; simp
  filter_upwards [ne] with x hx
  have n : ‖(lm g) x‖ = ‖x‖ := (lm g).norm_map x
  have gx : (lm g) x ≠ 0 := by
    rw [← norm_ne_zero_iff, n, norm_ne_zero_iff]; exact hx
  have d : dir ((lm g) x) = g * dir x := by
    apply Subtype.ext
    show ((dir ((lm g) x) : G) : Q) = (g : Q) * (dir x : Q)
    unfold dir
    rw [dif_neg gx, dif_neg hx]
    show (‖(lm g) x‖⁻¹ : ℝ) • (lm g) x = (g : Q) * ((‖x‖⁻¹ : ℝ) • x)
    rw [n, mul_smul_comm]
    rfl
  show f (g * dir x) * Real.exp (-‖x‖ ^ 2) = f (dir ((lm g) x)) * Real.exp (-‖(lm g) x‖ ^ 2)
  rw [d, n]

include cf in
/-- The directions are Haar distributed. -/
lemma gm_haar : gm f = (∫ g, f g ∂haarG) * gm (fun _ => 1) := by
  have h1 : gm f = ∫ g, gm (fun u => f (g * u)) ∂haarG := by
    simp only [gm_left]
    simp
  obtain ⟨C, hC⟩ := (isCompact_univ (X := G)).exists_bound_of_continuousOn cf.continuousOn
  have i : Integrable (Function.uncurry fun (g : G) (x : Q) =>
      f (g * dir x) * Real.exp (-‖x‖ ^ 2)) (haarG.prod volume) := by
    have b : Integrable (fun p : G × Q => Real.exp (-‖p.2‖ ^ 2)) (haarG.prod volume) :=
      (integrable_const (1:ℝ) (μ := haarG)).mul_prod gauss_int |>.congr
        (Eventually.of_forall fun p => one_mul _)
    refine b.bdd_mul (c := C) ?_ (Eventually.of_forall fun p => hC _ (Set.mem_univ _))
    exact (cf.measurable.comp (measurable_fst.mul
      (measurable_dir.comp measurable_snd))).aestronglyMeasurable
  rw [h1]
  unfold gm
  rw [integral_integral_swap i, ← integral_const_mul]
  refine integral_congr_ae (Eventually.of_forall fun x => ?_)
  show ∫ g, f (g * dir x) * Real.exp (-‖x‖ ^ 2) ∂haarG
    = (∫ g, f g ∂haarG) * (1 * Real.exp (-‖x‖ ^ 2))
  rw [integral_mul_const, integral_mul_right_eq_self (μ := haarG) f (dir x), one_mul]

/-! ### Polar coordinates -/

/-- `Q ≅ ℝ² × ℝ²`. -/
noncomputable def qe : Q ≃ᵐ (ℝ × ℝ) × (ℝ × ℝ) :=
  (Quaternion.linearIsometryEquivTuple.toHomeomorph.toMeasurableEquiv).trans
    ((MeasurableEquiv.toLp 2 (Fin 4 → ℝ)).symm.trans
      ((MeasurableEquiv.piCongrLeft (fun _ : Fin 4 => ℝ) (finSumFinEquiv : Fin 2 ⊕ Fin 2 ≃ Fin 4)).symm.trans
        ((MeasurableEquiv.sumPiEquivProdPi (fun _ : Fin 2 ⊕ Fin 2 => ℝ)).trans
          (MeasurableEquiv.prodCongr MeasurableEquiv.finTwoArrow MeasurableEquiv.finTwoArrow))))

lemma mp_qe : MeasurePreserving qe volume volume := by
  have a : MeasurePreserving Quaternion.linearIsometryEquivTuple.toHomeomorph.toMeasurableEquiv
      volume volume := Quaternion.linearIsometryEquivTuple.measurePreserving
  have b := PiLp.volume_preserving_ofLp (Fin 4)
  have c := (volume_measurePreserving_piCongrLeft (fun _ : Fin 4 => ℝ) (finSumFinEquiv : Fin 2 ⊕ Fin 2 ≃ Fin 4)).symm
  have d := volume_measurePreserving_sumPiEquivProdPi (fun _ : Fin 2 ⊕ Fin 2 => ℝ)
  have e := (volume_preserving_finTwoArrow ℝ).prod (volume_preserving_finTwoArrow ℝ)
  exact a.trans (b.trans (c.trans (d.trans e)))

noncomputable def mkq (a b : ℝ × ℝ) : Q := ⟨a.1, a.2, b.1, b.2⟩

lemma qe_symm (a b : ℝ × ℝ) : qe.symm (a, b) = mkq a b := by
  apply qe.injective
  rw [MeasurableEquiv.apply_symm_apply]
  refine Prod.ext (Prod.ext ?_ ?_) (Prod.ext ?_ ?_) <;> rfl

/-- The integrand in Cartesian coordinates. -/
noncomputable def Hc (f : G → ℝ) (a b : ℝ × ℝ) : ℝ :=
  f (dir (mkq a b)) * Real.exp (-(a.1 ^ 2 + a.2 ^ 2)) * Real.exp (-(b.1 ^ 2 + b.2 ^ 2))

lemma norm_mkq (a b : ℝ × ℝ) : ‖mkq a b‖ ^ 2 = a.1 ^ 2 + a.2 ^ 2 + (b.1 ^ 2 + b.2 ^ 2) := by
  rw [← YM.MK.sum_sq]
  show a.1 ^ 2 + a.2 ^ 2 + b.1 ^ 2 + b.2 ^ 2 = _
  ring

lemma measurable_mkq : Measurable (fun p : (ℝ × ℝ) × (ℝ × ℝ) => mkq p.1 p.2) :=
  (continuous_quat (continuous_fst.comp continuous_fst) (continuous_snd.comp continuous_fst)
    (continuous_fst.comp continuous_snd) (continuous_snd.comp continuous_snd)).measurable

lemma gm_prod (f : G → ℝ) : gm f = ∫ p : (ℝ × ℝ) × (ℝ × ℝ), Hc f p.1 p.2 := by
  have e := (mp_qe.symm qe).integral_comp' (fun x : Q => f (dir x) * Real.exp (-‖x‖ ^ 2))
  unfold gm
  rw [← e]
  refine integral_congr_ae (Eventually.of_forall fun p => ?_)
  obtain ⟨a, b⟩ := p
  show f (dir (qe.symm (a, b))) * Real.exp (-‖qe.symm (a, b)‖ ^ 2) = Hc f a b
  rw [qe_symm, norm_mkq, neg_add, Real.exp_add, Hc, mul_assoc]

/-- The half-line times the angle. -/
noncomputable def ρm : Measure (ℝ × ℝ) := volume.restrict polarCoord.target

instance : SFinite ρm := by unfold ρm; infer_instance

lemma ρm_prod : ρm = (volume.restrict (Set.Ioi (0:ℝ))).prod (volume.restrict (Set.Ioo (-π) π)) := by
  unfold ρm
  rw [polarCoord_target, Measure.prod_restrict, Measure.volume_eq_prod]

lemma polar (g : ℝ × ℝ → ℝ) : ∫ a : ℝ × ℝ, g a
    = ∫ q, q.1 * g (q.1 * Real.cos q.2, q.1 * Real.sin q.2) ∂ρm := by
  rw [← integral_comp_polarCoord_symm g]
  refine integral_congr_ae (Eventually.of_forall fun q => ?_)
  show q.1 • g (polarCoord.symm q) = _
  rw [smul_eq_mul, polarCoord_symm_apply]

lemma rho_gauss : Integrable (fun q : ℝ × ℝ => q.1 * Real.exp (-q.1 ^ 2)) ρm := by
  rw [ρm_prod]
  have a : Integrable (fun x : ℝ => x * Real.exp (-x ^ 2)) (volume.restrict (Set.Ioi 0)) := by
    have h := integrable_mul_exp_neg_mul_sq (b := 1) one_pos
    simp only [neg_mul, one_mul] at h
    exact h.restrict
  have b : Integrable (fun _ : ℝ => (1:ℝ)) (volume.restrict (Set.Ioo (-π) π)) :=
    integrable_const _
  exact (a.mul_prod b).congr (Eventually.of_forall fun q => mul_one _)

include cf in
lemma integrable_Hc : Integrable (fun p : (ℝ × ℝ) × (ℝ × ℝ) => Hc f p.1 p.2) := by
  have g := (mp_qe.symm qe).integrable_comp_emb qe.symm.measurableEmbedding
    (g := fun x : Q => f (dir x) * Real.exp (-‖x‖ ^ 2))
  have i := integrable_dir cf 1
  simp only [one_mul] at i
  refine (g.2 i).congr (Eventually.of_forall fun p => ?_)
  obtain ⟨a, b⟩ := p
  show f (dir (qe.symm (a, b))) * Real.exp (-‖qe.symm (a, b)‖ ^ 2) = Hc f a b
  rw [qe_symm, norm_mkq, neg_add, Real.exp_add, Hc, mul_assoc]

/-- The integrand in the two half-lines and the two angles. -/
noncomputable def Fp (f : G → ℝ) (q q' : ℝ × ℝ) : ℝ :=
  q.1 * q'.1 * Hc f (q.1 * Real.cos q.2, q.1 * Real.sin q.2)
    (q'.1 * Real.cos q'.2, q'.1 * Real.sin q'.2)

/-- `∫_0^1 r f(hopf(r, θ, φ)) dr`. -/
noncomputable def Jr (f : G → ℝ) (θ φ : T) : ℝ :=
  ∫ r in (0:ℝ)..1, r * f (hopf (r, θ, φ))

noncomputable def cR : ℝ := ∫ R in Set.Ioi (0:ℝ), R ^ 3 * Real.exp (-R ^ 2)

include cf in
/-- The two radial variables: `ρ₁ = R cos α`, `ρ₂ = R sin α`, `r = cos α`. -/
lemma radial (θ φ : ℝ) :
    ∫ p : ℝ × ℝ, (Set.Ioi (0:ℝ) ×ˢ Set.Ioi (0:ℝ)).indicator (fun p => p.1 * p.2 *
        Hc f (p.1 * Real.cos θ, p.1 * Real.sin θ) (p.2 * Real.cos φ, p.2 * Real.sin φ)) p
      = cR * Jr f (θ : T) (φ : T) := by
  set F : ℝ → ℝ := fun r => f (hopf (r, (θ : T), (φ : T))) with hF
  have cF : Continuous F := cf.comp (cont_hopf.comp
    (continuous_id.prodMk continuous_const))
  set A : ℝ → ℝ := (Set.Ioo 0 (π / 2)).indicator
    (fun α => Real.cos α * Real.sin α * F (Real.cos α)) with hA
  set B : ℝ → ℝ := fun R => R ^ 3 * Real.exp (-R ^ 2) with hB
  rw [polar]
  have key : ∀ q : ℝ × ℝ, q ∈ polarCoord.target →
      q.1 * (Set.Ioi (0:ℝ) ×ˢ Set.Ioi (0:ℝ)).indicator (fun p => p.1 * p.2 *
        Hc f (p.1 * Real.cos θ, p.1 * Real.sin θ) (p.2 * Real.cos φ, p.2 * Real.sin φ))
        (q.1 * Real.cos q.2, q.1 * Real.sin q.2)
      = B q.1 * A q.2 := by
    rintro ⟨R, α⟩ hq
    rw [polarCoord_target] at hq
    obtain ⟨hR, hα⟩ := hq
    have R0 : 0 < R := hR
    have pi := Real.pi_pos
    by_cases h : α ∈ Set.Ioo 0 (π / 2)
    · have c0 : 0 < Real.cos α := Real.cos_pos_of_mem_Ioo ⟨by linarith [h.1], h.2⟩
      have s0 : 0 < Real.sin α := Real.sin_pos_of_pos_of_lt_pi h.1 (by linarith [h.2])
      have mem : (R * Real.cos α, R * Real.sin α) ∈ Set.Ioi (0:ℝ) ×ˢ Set.Ioi (0:ℝ) :=
        ⟨mul_pos R0 c0, mul_pos R0 s0⟩
      rw [Set.indicator_of_mem mem]
      simp only [hA, Set.indicator_of_mem h]
      set x := mkq (R * Real.cos α * Real.cos θ, R * Real.cos α * Real.sin θ)
        (R * Real.sin α * Real.cos φ, R * Real.sin α * Real.sin φ) with hx
      have hr : Real.cos α ∈ Set.Icc (0:ℝ) 1 := ⟨c0.le, Real.cos_le_one α⟩
      have sq : √(1 - Real.cos α ^ 2) = Real.sin α := by
        rw [← Real.sin_sq, Real.sqrt_sq s0.le]
      have ex : x = R • hopfQ (Real.cos α, (θ : T), (φ : T)) := by
        unfold hopfQ
        rw [hx]
        simp only [clip_of hr, sq, cosT_coe, sinT_coe]
        apply QuaternionAlgebra.ext <;> simp [mkq] <;> ring
      have nx : ‖x‖ = R := by
        rw [ex, norm_smul, norm_hopfQ, mul_one, Real.norm_eq_abs, abs_of_pos R0]
      have x0 : x ≠ 0 := by
        rw [← norm_ne_zero_iff, nx]; exact R0.ne'
      have dx : dir x = hopf (Real.cos α, (θ : T), (φ : T)) := by
        apply Subtype.ext
        unfold dir
        rw [dif_neg x0]
        show (‖x‖⁻¹ : ℝ) • x = hopfQ (Real.cos α, (θ : T), (φ : T))
        rw [nx, ex, smul_smul, inv_mul_cancel₀ R0.ne', one_smul]
      have expo : Real.exp (-((R * Real.cos α * Real.cos θ) ^ 2
            + (R * Real.cos α * Real.sin θ) ^ 2))
          * Real.exp (-((R * Real.sin α * Real.cos φ) ^ 2 + (R * Real.sin α * Real.sin φ) ^ 2))
          = Real.exp (-R ^ 2) := by
        rw [← Real.exp_add]
        congr 1
        have a := Real.cos_sq_add_sin_sq θ
        have b := Real.cos_sq_add_sin_sq φ
        have c := Real.cos_sq_add_sin_sq α
        linear_combination (-(R ^ 2 * Real.cos α ^ 2)) * a - (R ^ 2 * Real.sin α ^ 2) * b
          - R ^ 2 * c
      unfold Hc
      rw [← hx, dx]
      simp only [hB, hF]
      rw [mul_assoc (f _), expo]
      ring
    · have nm : (R * Real.cos α, R * Real.sin α) ∉ Set.Ioi (0:ℝ) ×ˢ Set.Ioi (0:ℝ) := by
        rintro ⟨a, b⟩
        have c0 : 0 < Real.cos α := pos_of_mul_pos_right a R0.le
        have s0 : 0 < Real.sin α := pos_of_mul_pos_right b R0.le
        refine h ⟨?_, ?_⟩
        · by_contra hn
          have := Real.sin_nonpos_of_nonpos_of_neg_pi_le (not_lt.1 hn) hα.1.le
          linarith
        · by_contra hn
          have := Real.cos_nonpos_of_pi_div_two_le_of_le (not_lt.1 hn) (by linarith [hα.2])
          linarith
      rw [Set.indicator_of_notMem nm]
      simp only [hA, Set.indicator_of_notMem h, mul_zero]
  have mt : MeasurableSet polarCoord.target := polarCoord.open_target.measurableSet
  have k : ∀ᵐ q ∂ρm, _ := (ae_restrict_mem mt).mono key
  rw [integral_congr_ae k, ρm_prod, integral_prod_mul]
  have eA : ∫ α in Set.Ioo (-π) π, A α = Jr f (θ : T) (φ : T) := by
    have pi := Real.pi_pos
    rw [hA, setIntegral_indicator measurableSet_Ioo,
      Set.inter_eq_right.2 (Set.Ioo_subset_Ioo (by linarith) (by linarith)),
      ← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le (by positivity)]
    have cg : Continuous (fun r : ℝ => r * F r) := continuous_id.mul cF
    have h := intervalIntegral.integral_comp_mul_deriv (a := (0:ℝ)) (b := π / 2)
      (f := Real.cos) (f' := fun α => -Real.sin α) (g := fun r => r * F r)
      (fun α _ => Real.hasDerivAt_cos α) (Real.continuous_sin.neg.continuousOn) cg
    rw [Real.cos_zero, Real.cos_pi_div_two, intervalIntegral.integral_symm 0 1] at h
    unfold Jr
    have e : (fun α => Real.cos α * Real.sin α * F (Real.cos α))
        = fun α => -(((fun r => r * F r) ∘ Real.cos) α * -Real.sin α) := by
      funext α; simp only [Function.comp]; ring
    rw [e, intervalIntegral.integral_neg, h, neg_neg]
  rw [eA]
  rfl

set_option maxHeartbeats 1000000 in
include cf in
lemma gm_hopf : gm f = cR * ∫ θ in Set.Ioo (-π) π, ∫ φ in Set.Ioo (-π) π,
    Jr f (θ : T) (φ : T) := by
  obtain ⟨C, hC⟩ := (isCompact_univ (X := G)).exists_bound_of_continuousOn cf.continuousOn
  have mF : Measurable (fun p : (ℝ × ℝ) × (ℝ × ℝ) => Fp f p.1 p.2) := by
    have m1 : Measurable (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
        ((p.1.1 * Real.cos p.1.2, p.1.1 * Real.sin p.1.2),
          (p.2.1 * Real.cos p.2.2, p.2.1 * Real.sin p.2.2))) :=
      (by fun_prop : Continuous (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
        ((p.1.1 * Real.cos p.1.2, p.1.1 * Real.sin p.1.2),
          (p.2.1 * Real.cos p.2.2, p.2.1 * Real.sin p.2.2)))).measurable
    have m2 : Measurable (fun p : (ℝ × ℝ) × (ℝ × ℝ) => Hc f p.1 p.2) := by
      unfold Hc
      refine ((cf.measurable.comp (measurable_dir.comp measurable_mkq)).mul
        (by fun_prop : Continuous (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
          Real.exp (-(p.1.1 ^ 2 + p.1.2 ^ 2)))).measurable).mul
        (by fun_prop : Continuous (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
          Real.exp (-(p.2.1 ^ 2 + p.2.2 ^ 2)))).measurable
    unfold Fp
    exact ((measurable_fst.comp measurable_fst).mul (measurable_fst.comp measurable_snd)).mul
      (m2.comp m1)
  have iF : Integrable (fun p : (ℝ × ℝ) × (ℝ × ℝ) => Fp f p.1 p.2) (ρm.prod ρm) := by
    have b : Integrable (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
        C * ((p.1.1 * Real.exp (-p.1.1 ^ 2)) * (p.2.1 * Real.exp (-p.2.1 ^ 2))))
        (ρm.prod ρm) := (rho_gauss.mul_prod rho_gauss).const_mul C
    refine b.mono' mF.aestronglyMeasurable ?_
    have mt : MeasurableSet polarCoord.target := polarCoord.open_target.measurableSet
    have h1 : ∀ᵐ p ∂(ρm.prod ρm), p.1 ∈ polarCoord.target :=
      Measure.quasiMeasurePreserving_fst.ae (ae_restrict_mem mt)
    have h2 : ∀ᵐ p ∂(ρm.prod ρm), p.2 ∈ polarCoord.target :=
      Measure.quasiMeasurePreserving_snd.ae (ae_restrict_mem mt)
    filter_upwards [h1, h2] with p a c
    rw [polarCoord_target] at a c
    have a0 : 0 < p.1.1 := a.1
    have c0 : 0 < p.2.1 := c.1
    have e : ∀ (ρ t : ℝ), (ρ * Real.cos t) ^ 2 + (ρ * Real.sin t) ^ 2 = ρ ^ 2 := by
      intro ρ t
      have := Real.cos_sq_add_sin_sq t
      linear_combination ρ ^ 2 * this
    simp only [Fp, Hc, e]
    rw [Real.norm_eq_abs, abs_mul, abs_of_pos (mul_pos a0 c0), abs_mul, abs_mul,
      abs_of_pos (Real.exp_pos _), abs_of_pos (Real.exp_pos _)]
    have hf : |f (dir (mkq (p.1.1 * Real.cos p.1.2, p.1.1 * Real.sin p.1.2)
        (p.2.1 * Real.cos p.2.2, p.2.1 * Real.sin p.2.2)))| ≤ C := by
      rw [← Real.norm_eq_abs]; exact hC _ (Set.mem_univ _)
    refine le_trans (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right hf (Real.exp_pos _).le) (Real.exp_pos _).le)
      (mul_pos a0 c0).le) (le_of_eq ?_)
    ring
  -- Cartesian to polar in each factor
  have s1 : gm f = ∫ q, ∫ q', Fp f q q' ∂ρm ∂ρm := by
    rw [gm_prod, Measure.volume_eq_prod,
      integral_prod _ (by rw [← Measure.volume_eq_prod]; exact integrable_Hc cf), polar]
    refine integral_congr_ae (Eventually.of_forall fun q => ?_)
    show q.1 * ∫ b, Hc f (q.1 * Real.cos q.2, q.1 * Real.sin q.2) b = _
    rw [polar, ← integral_const_mul]
    exact integral_congr_ae (Eventually.of_forall fun q' => by simp only [Fp]; ring)
  -- exchange the order
  set τ := volume.restrict (Set.Ioi (0:ℝ)) with hτ
  set α := volume.restrict (Set.Ioo (-π) π) with hα
  have hρ : ρm = τ.prod α := ρm_prod
  set E : ((ℝ × ℝ) × (ℝ × ℝ)) ≃ᵐ ((ℝ × ℝ) × (ℝ × ℝ)) :=
    (MeasurableEquiv.prodAssoc).trans
      ((MeasurableEquiv.prodCongr (MeasurableEquiv.refl ℝ) (MeasurableEquiv.prodAssoc).symm).trans
      ((MeasurableEquiv.prodCongr (MeasurableEquiv.refl ℝ)
        (MeasurableEquiv.prodCongr MeasurableEquiv.prodComm (MeasurableEquiv.refl ℝ))).trans
      ((MeasurableEquiv.prodCongr (MeasurableEquiv.refl ℝ) MeasurableEquiv.prodAssoc).trans
      ((MeasurableEquiv.prodAssoc).symm.trans
        (MeasurableEquiv.prodCongr MeasurableEquiv.prodComm MeasurableEquiv.prodComm))))) with hE
  have mpe : MeasurePreserving E ((α.prod α).prod (τ.prod τ)) (ρm.prod ρm) := by
    rw [hρ]
    have m1 := measurePreserving_prodAssoc α α (τ.prod τ)
    have m2 := (MeasurePreserving.id α).prod ((measurePreserving_prodAssoc α τ τ).symm _)
    have m3 := (MeasurePreserving.id α).prod
      ((Measure.measurePreserving_swap (μ := α) (ν := τ)).prod (MeasurePreserving.id τ))
    have m4 := (MeasurePreserving.id α).prod (measurePreserving_prodAssoc τ α τ)
    have m5 := (measurePreserving_prodAssoc α τ (α.prod τ)).symm _
    have m6 := (Measure.measurePreserving_swap (μ := α) (ν := τ)).prod
      (Measure.measurePreserving_swap (μ := α) (ν := τ))
    exact m1.trans (m2.trans (m3.trans (m4.trans (m5.trans m6))))
  set e : (ℝ × ℝ) × (ℝ × ℝ) → (ℝ × ℝ) × (ℝ × ℝ) :=
    fun w => ((w.2.1, w.1.1), (w.2.2, w.1.2)) with he
  have eE : ⇑E = e := by funext w; rfl
  have eme : MeasurableEmbedding e := eE ▸ E.measurableEmbedding
  rw [eE] at mpe
  have iG : Integrable (fun w => Fp f (e w).1 (e w).2) ((α.prod α).prod (τ.prod τ)) :=
    (mpe.integrable_comp_emb eme).2 iF
  have s2 : gm f = ∫ t : ℝ × ℝ, ∫ r : ℝ × ℝ, Fp f (r.1, t.1) (r.2, t.2) ∂τ.prod τ ∂α.prod α := by
    rw [s1, ← integral_prod _ iF, ← mpe.integral_comp eme]
    exact integral_prod _ iG
  have s3 : ∀ t : ℝ × ℝ, ∫ r : ℝ × ℝ, Fp f (r.1, t.1) (r.2, t.2) ∂τ.prod τ
      = cR * Jr f (t.1 : T) (t.2 : T) := by
    intro t
    have m : τ.prod τ = volume.restrict (Set.Ioi (0:ℝ) ×ˢ Set.Ioi (0:ℝ)) := by
      rw [hτ, Measure.prod_restrict, Measure.volume_eq_prod]
    rw [m, ← integral_indicator (measurableSet_Ioi.prod measurableSet_Ioi)]
    exact radial cf t.1 t.2
  rw [s2]
  simp only [s3]
  rw [integral_const_mul]
  congr 1
  have cJ : Continuous (fun t : ℝ × ℝ => Jr f (t.1 : T) (t.2 : T)) := by
    have c : Continuous (Function.uncurry fun (t : ℝ × ℝ) (r : ℝ) =>
        r * f (hopf (r, (t.1 : T), (t.2 : T)))) := by
      have m1 : Continuous (fun p : (ℝ × ℝ) × ℝ => (p.2, (p.1.1 : T), (p.1.2 : T))) :=
        continuous_snd.prodMk (((AddCircle.continuous_mk' (2 * π)).comp
          (continuous_fst.comp continuous_fst)).prodMk
          ((AddCircle.continuous_mk' (2 * π)).comp (continuous_snd.comp continuous_fst)))
      exact continuous_snd.mul (cf.comp (cont_hopf.comp m1))
    exact intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' c 0 1
  have iJ : Integrable (fun t : ℝ × ℝ => Jr f (t.1 : T) (t.2 : T)) (α.prod α) := by
    have h := cJ.continuousOn.integrableOn_compact (μ := volume)
      ((isCompact_Icc (a := -π) (b := π)).prod (isCompact_Icc (a := -π) (b := π)))
    have h' := h.mono_set (Set.prod_mono (Set.Ioo_subset_Icc_self (a := -π) (b := π))
      (Set.Ioo_subset_Icc_self (a := -π) (b := π)))
    rwa [hα, Measure.prod_restrict, ← Measure.volume_eq_prod]
  exact integral_prod _ iJ

/-- Angles in `(-π, π)` and the Haar probability of the circle. -/
lemma angle (h : T → ℝ) : ∫ θ in Set.Ioo (-π) π, h (θ : T)
    = (2 * π) * ∫ x, h x ∂(AddCircle.haarAddCircle : Measure T) := by
  have a := AddCircle.intervalIntegral_preimage (2 * π) (-π) h
  rw [show -π + 2 * π = π by ring, intervalIntegral.integral_of_le (by linarith [Real.pi_pos]),
    integral_Ioc_eq_integral_Ioo] at a
  rw [a, AddCircle.volume_eq_smul_haarAddCircle, integral_smul_measure,
    ENNReal.toReal_ofReal (by positivity), smul_eq_mul]

include cf in
lemma gm_muS : gm f = cR * (2 * π) ^ 2 * ∫ z, z.1 * f (hopf z) ∂muS := by
  rw [gm_hopf cf]
  have a1 : ∀ θ : ℝ, ∫ φ in Set.Ioo (-π) π, Jr f (θ : T) (φ : T)
      = (2 * π) * ∫ y, Jr f (θ : T) y ∂(AddCircle.haarAddCircle : Measure T) :=
    fun θ => angle (fun y => Jr f (θ : T) y)
  simp only [a1]
  rw [integral_const_mul,
    angle (fun x => ∫ y, Jr f x y ∂(AddCircle.haarAddCircle : Measure T))]
  set κ : Measure T := AddCircle.haarAddCircle with hκ
  have cg : Continuous (fun z : S => clip z.1 * f (hopf z)) :=
    (continuous_const.max (continuous_fst.min continuous_const)).mul (cf.comp cont_hopf)
  have ig : Integrable (fun z : S => clip z.1 * f (hopf z)) muS := by
    obtain ⟨C, hC⟩ := ((isCompact_Icc (a := (0:ℝ)) (b := 1)).prod
      (isCompact_univ (X := T × T))).exists_bound_of_continuousOn cg.continuousOn
    refine Integrable.of_bound cg.aestronglyMeasurable C ?_
    exact (Measure.quasiMeasurePreserving_fst.ae (ae_restrict_mem measurableSet_Icc)).mono
      fun z hz => hC z ⟨hz, Set.mem_univ _⟩
  have e1 : ∫ z, z.1 * f (hopf z) ∂muS = ∫ z, clip z.1 * f (hopf z) ∂muS := by
    refine integral_congr_ae ?_
    exact (Measure.quasiMeasurePreserving_fst.ae (ae_restrict_mem measurableSet_Icc)).mono
      fun z hz => by simp only [clip_of hz]
  have e2 : ∫ z, clip z.1 * f (hopf z) ∂muS = ∫ t : T × T, Jr f t.1 t.2 ∂κ.prod κ := by
    unfold muS
    rw [integral_prod_symm _ ig]
    refine integral_congr_ae (Eventually.of_forall fun t => ?_)
    show ∫ r in Set.Icc (0:ℝ) 1, clip r * f (hopf (r, t.1, t.2)) = Jr f t.1 t.2
    rw [Jr, intervalIntegral.integral_of_le zero_le_one, ← integral_Icc_eq_integral_Ioc]
    exact setIntegral_congr_fun measurableSet_Icc fun r hr => by simp only [clip_of hr]
  have cJ : Continuous (fun t : T × T => Jr f t.1 t.2) := by
    have c : Continuous (Function.uncurry fun (t : T × T) (r : ℝ) =>
        r * f (hopf (r, t.1, t.2))) := by
      have m1 : Continuous (fun p : (T × T) × ℝ => (p.2, p.1.1, p.1.2)) :=
        continuous_snd.prodMk ((continuous_fst.comp continuous_fst).prodMk
          (continuous_snd.comp continuous_fst))
      exact continuous_snd.mul (cf.comp (cont_hopf.comp m1))
    exact intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' c 0 1
  rw [e1, e2, integral_prod _ (integrable_cont (κ.prod κ) cJ)]
  ring

include cf in
/-- **Hopf coordinates are Haar measure**: `∫ r f(hopf(r,θ,φ)) dr dθ dφ = (1/2) ∫ f dHaar`
(angles with their probability measure). -/
theorem hopf_haar : ∫ z, z.1 * f (hopf z) ∂muS = (1 / 2) * ∫ g, f g ∂haarG := by
  have a := gm_muS cf
  have b := gm_muS (f := fun _ => (1:ℝ)) continuous_const
  have c := gm_haar cf
  have one : ∫ z : S, z.1 * (1:ℝ) ∂muS = 1 / 2 := by
    simp only [mul_one]
    unfold muS
    rw [integral_fun_fst (fun r : ℝ => r), probReal_univ, one_smul,
      integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le zero_le_one, integral_id]
    norm_num
  rw [one] at b
  have pos : 0 < gm (fun _ => (1:ℝ)) := by
    unfold gm
    simp only [one_mul]
    refine (integral_pos_iff_support_of_nonneg (fun _ => (Real.exp_pos _).le) gauss_int).2 ?_
    rw [show Function.support (fun x : Q => Real.exp (-‖x‖ ^ 2)) = Set.univ from
      Set.eq_univ_of_forall (fun _ => (Real.exp_pos _).ne')]
    exact Measure.measure_univ_pos.2 (NeZero.ne _)
  have K0 : cR * (2 * π) ^ 2 ≠ 0 := by
    intro h
    rw [h, zero_mul] at b
    linarith
  rw [a, b] at c
  have := mul_left_cancel₀ K0 (show cR * (2 * π) ^ 2 * (∫ z, z.1 * f (hopf z) ∂muS)
    = cR * (2 * π) ^ 2 * ((1 / 2) * ∫ g, f g ∂haarG) by rw [c]; ring)
  exact this

#print axioms hopf_haar
#print axioms dot_hopf

end YM.Mur
