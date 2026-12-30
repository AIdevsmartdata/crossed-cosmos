import ZF_Calculus
import ZF_Haar

/-! # Spins on the rays: the curvature of a flux through a ring of plaquettes

Spins `q i` are unit quaternions, `i ∈ I`; an edge `e ∈ E` is a plaquette containing the two spins
`src e`, `tgt e`, with loop `V e = q(src)* · m e · q(tgt)`, and flux `rot X (φ e * Θ)`. -/

open MeasureTheory Finset

namespace YM.Ring

open YM.MK

/-! ### Elementary quaternion identities -/

lemma star_mul_self_one {a : Q} (ha : ‖a‖ = 1) : star a * a = 1 := by
  rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, ha, one_mul,
    Quaternion.coe_one]

lemma mul_star_one {a : Q} (ha : ‖a‖ = 1) : a * star a = 1 := by
  rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, ha, one_mul,
    Quaternion.coe_one]

lemma coe_inv' (V : G) : ((V⁻¹ : G) : Q) = star (V : Q) := by
  have a : (V : Q) * (↑(V⁻¹) : Q) = 1 := congrArg (fun w : G => (w : Q)) (mul_inv_cancel V)
  calc _ = star (V : Q) * (V : Q) * (↑(V⁻¹) : Q) := by
        rw [star_mul_self_one (norm_coe V), one_mul]
    _ = _ := by rw [mul_assoc, a, mul_one]

lemma star_unitIm {a : Q} (ha : UnitIm a) : star a = -a := by
  apply QuaternionAlgebra.ext <;> simp [ha.re]

lemma re_mul_comm (a b : Q) : (a * b).re = (b * a).re := by
  simp [Quaternion.re_mul]; ring

lemma abs_re_le (a : Q) : |a.re| ≤ ‖a‖ := by
  have h := sum_sq a
  exact abs_le_of_sq_le_sq (by nlinarith [sq_nonneg a.imI, sq_nonneg a.imJ, sq_nonneg a.imK])
    (norm_nonneg a)

def qJ : Q := ⟨0, 0, 1, 0⟩
def qK : Q := ⟨0, 0, 0, 1⟩

/-- The three imaginary directions. -/
def axis : Fin 3 → Q := ![qI, qJ, qK]

lemma unitIm_axis (d : Fin 3) : UnitIm (axis d) := by
  fin_cases d
  · exact unitIm_qI
  · exact ⟨rfl, by rw [norm_one_iff]; simp [axis, qJ]⟩
  · exact ⟨rfl, by rw [norm_one_iff]; simp [axis, qK]⟩

lemma sum_axis_sq {V : Q} (hV : ‖V‖ = 1) : ∑ d, ((V * axis d).re) ^ 2 = 1 - V.re ^ 2 := by
  have h := (norm_one_iff V).1 hV
  simp [Fin.sum_univ_three, axis, qI, qJ, qK, Quaternion.re_mul]
  linarith

/-! ### Invariance of the measure gives integration by parts -/

section IBP
variable {α : Type*} [TopologicalSpace α] [CompactSpace α] [MeasurableSpace α]
  [OpensMeasurableSpace α] (μ : Measure α) [IsFiniteMeasure μ]

/-- A measure preserving one-parameter group of maps. -/
structure Flow (T : ℝ → α → α) : Prop where
  cont : Continuous (fun p : ℝ × α => T p.1 p.2)
  zero : ∀ q, T 0 q = q
  add : ∀ r s q, T r (T s q) = T (r + s) q
  inv : ∀ s (g : α → ℝ), Continuous g → ∫ q, g (T s q) ∂μ = ∫ q, g q ∂μ

lemma flow_integral_deriv {T : ℝ → α → α} (hT : Flow μ T) {g g1 : α → ℝ}
    (cg : Continuous g) (cg1 : Continuous g1)
    (d : ∀ q, HasDerivAt (fun s => g (T s q)) (g1 q) 0) : ∫ q, g1 q ∂μ = 0 := by
  have ds : ∀ s q, HasDerivAt (fun r => g (T r q)) (g1 (T s q)) s := by
    intro s q
    have h := d (T s q)
    simp only [hT.add] at h
    rw [← sub_self s] at h
    have h' := h.comp_sub_const s s
    simpa using h'
  have h := hasDerivAt_integral_compact μ (F := fun s q => g (T s q))
    (F' := fun s q => g1 (T s q)) (cg.comp hT.cont) (cg1.comp hT.cont) ds 0
  have c : (fun s => ∫ q, g (T s q) ∂μ) = fun _ => ∫ q, g q ∂μ :=
    funext fun s => hT.inv s g cg
  rw [c] at h
  have := h.unique (hasDerivAt_const 0 _)
  simpa [hT.zero] using this

lemma integral_exp_pos (hμ : μ ≠ 0) {S : α → ℝ} (cS : Continuous S) :
    0 < ∫ q, Real.exp (S q) ∂μ := by
  apply (integral_pos_iff_support_of_nonneg (fun q => (Real.exp_pos _).le)
    (integrable_of_cont μ cS.rexp)).2
  rw [show Function.support (fun q => Real.exp (S q)) = Set.univ from
    Set.eq_univ_of_forall (fun q => (Real.exp_pos _).ne')]
  exact Measure.measure_univ_pos.2 hμ

/-- The mean-plaquette inequality from three flows along which `u` turns at speed `k`. -/
theorem mean_bound (hμ : μ ≠ 0) (T : Fin 3 → ℝ → α → α) (hT : ∀ d, Flow μ (T d))
    (u S : α → ℝ) (u1 u2 S1 S2 : Fin 3 → α → ℝ)
    (cu : Continuous u) (cS : Continuous S) (cu1 : ∀ d, Continuous (u1 d))
    (cu2 : ∀ d, Continuous (u2 d)) (cS1 : ∀ d, Continuous (S1 d)) (cS2 : ∀ d, Continuous (S2 d))
    (du : ∀ d q, HasDerivAt (fun s => u (T d s q)) (u1 d q) 0)
    (du1 : ∀ d q, HasDerivAt (fun s => u1 d (T d s q)) (u2 d q) 0)
    (dS : ∀ d q, HasDerivAt (fun s => S (T d s q)) (S1 d q) 0)
    (dS1 : ∀ d q, HasDerivAt (fun s => S1 d (T d s q)) (S2 d q) 0)
    {k L : ℝ} (hk : 0 < k) (hL : 0 ≤ L)
    (h2 : ∀ d q, u2 d q = -k ^ 2 * u q) (h1 : ∀ q, ∑ d, (u1 d q) ^ 2 = k ^ 2 * (1 - u q ^ 2))
    (hS : ∀ d q, -S2 d q ≤ L) :
    (∫ q, u q * Real.exp (S q) ∂μ) / (∫ q, Real.exp (S q) ∂μ)
      ≤ Real.sqrt (L / (3 * k ^ 2 + L)) := by
  have int : ∀ {f : α → ℝ}, Continuous f → Integrable f μ := fun hf => integrable_of_cont μ hf
  have cw : Continuous (fun q => Real.exp (S q)) := cS.rexp
  set Z := ∫ q, Real.exp (S q) ∂μ with hZ
  set U := ∫ q, u q * Real.exp (S q) ∂μ with hU
  set W := ∫ q, u q ^ 2 * Real.exp (S q) ∂μ with hW
  have Zpos : 0 < Z := integral_exp_pos μ hμ cS
  -- the two integrations by parts
  have ibpu : ∀ d, ∫ q, u1 d q * S1 d q * Real.exp (S q) ∂μ = k ^ 2 * U := by
    intro d
    have h := flow_integral_deriv μ (hT d) (g := fun q => u1 d q * Real.exp (S q))
      (g1 := fun q => u2 d q * Real.exp (S q) + u1 d q * (Real.exp (S q) * S1 d q))
      ((cu1 d).mul cw) (((cu2 d).mul cw).add ((cu1 d).mul (cw.mul (cS1 d))))
      (fun q => by
        have := (du1 d q).fun_mul (dS d q).exp
        simpa [(hT d).zero] using this)
    have e : ∀ q, u2 d q * Real.exp (S q) + u1 d q * (Real.exp (S q) * S1 d q)
        = -k ^ 2 * (u q * Real.exp (S q)) + u1 d q * S1 d q * Real.exp (S q) := by
      intro q; rw [h2]; ring
    simp_rw [e] at h
    have i1 : Integrable (fun q => -k ^ 2 * (u q * Real.exp (S q))) μ :=
      int (continuous_const.mul (cu.mul cw))
    have i2 : Integrable (fun q => u1 d q * S1 d q * Real.exp (S q)) μ :=
      int (((cu1 d).mul (cS1 d)).mul cw)
    rw [integral_add i1 i2, integral_const_mul, ← hU] at h
    linarith
  have ibpS : ∀ d, ∫ q, S1 d q ^ 2 * Real.exp (S q) ∂μ ≤ L * Z := by
    intro d
    have h := flow_integral_deriv μ (hT d) (g := fun q => S1 d q * Real.exp (S q))
      (g1 := fun q => S2 d q * Real.exp (S q) + S1 d q * (Real.exp (S q) * S1 d q))
      ((cS1 d).mul cw) (((cS2 d).mul cw).add ((cS1 d).mul (cw.mul (cS1 d))))
      (fun q => by
        have := (dS1 d q).fun_mul (dS d q).exp
        simpa [(hT d).zero] using this)
    have e : ∀ q, S2 d q * Real.exp (S q) + S1 d q * (Real.exp (S q) * S1 d q)
        = S2 d q * Real.exp (S q) + S1 d q ^ 2 * Real.exp (S q) := by
      intro q; ring
    simp_rw [e] at h
    have i1 : Integrable (fun q => S2 d q * Real.exp (S q)) μ := int ((cS2 d).mul cw)
    have i2 : Integrable (fun q => S1 d q ^ 2 * Real.exp (S q)) μ := int (((cS1 d).pow 2).mul cw)
    rw [integral_add i1 i2] at h
    have i3 : Integrable (fun q => -(S2 d q * Real.exp (S q))) μ := i1.neg
    have i4 : Integrable (fun q => L * Real.exp (S q)) μ := int (continuous_const.mul cw)
    have m : ∫ q, -(S2 d q * Real.exp (S q)) ∂μ ≤ ∫ q, L * Real.exp (S q) ∂μ := by
      refine integral_mono i3 i4 (fun q => ?_)
      show -(S2 d q * Real.exp (S q)) ≤ L * Real.exp (S q)
      rw [← neg_mul]
      exact mul_le_mul_of_nonneg_right (hS d q) (Real.exp_pos _).le
    rw [integral_neg, integral_const_mul, ← hZ] at m
    linarith
  -- Cauchy-Schwarz
  have sumA : ∑ d, ∫ q, u1 d q ^ 2 * Real.exp (S q) ∂μ = k ^ 2 * (Z - W) := by
    rw [← integral_finset_sum _ (fun d _ => (int (((cu1 d).pow 2).mul cw) :
      Integrable (fun q => u1 d q ^ 2 * Real.exp (S q)) μ))]
    have e : ∀ q, ∑ d, u1 d q ^ 2 * Real.exp (S q)
        = k ^ 2 * (Real.exp (S q) - u q ^ 2 * Real.exp (S q)) := by
      intro q; rw [← Finset.sum_mul, h1]; ring
    simp_rw [e]
    have i1 : Integrable (fun q => Real.exp (S q)) μ := int cw
    have i2 : Integrable (fun q => u q ^ 2 * Real.exp (S q)) μ := int ((cu.pow 2).mul cw)
    rw [integral_const_mul, integral_sub i1 i2]
  have quad : ∀ t : ℝ, 0 ≤ (k ^ 2 * (Z - W)) * (t * t) + (-6 * k ^ 2 * U) * t + 3 * L * Z := by
    intro t
    have each : ∀ d, 0 ≤ (∫ q, u1 d q ^ 2 * Real.exp (S q) ∂μ) * (t * t)
        - 2 * (k ^ 2 * U) * t + L * Z := by
      intro d
      have pos : 0 ≤ ∫ q, (t * u1 d q - S1 d q) ^ 2 * Real.exp (S q) ∂μ :=
        integral_nonneg fun q => mul_nonneg (sq_nonneg _) (Real.exp_pos _).le
      have e : ∀ q, (t * u1 d q - S1 d q) ^ 2 * Real.exp (S q)
          = (t * t) * (u1 d q ^ 2 * Real.exp (S q))
            - (2 * t) * (u1 d q * S1 d q * Real.exp (S q)) + S1 d q ^ 2 * Real.exp (S q) := by
        intro q; ring
      simp_rw [e] at pos
      have i1 : Integrable (fun q => (t * t) * (u1 d q ^ 2 * Real.exp (S q))) μ :=
        int (continuous_const.mul (((cu1 d).pow 2).mul cw))
      have i2 : Integrable (fun q => (2 * t) * (u1 d q * S1 d q * Real.exp (S q))) μ :=
        int (continuous_const.mul (((cu1 d).mul (cS1 d)).mul cw))
      have i3 : Integrable (fun q => S1 d q ^ 2 * Real.exp (S q)) μ :=
        int (((cS1 d).pow 2).mul cw)
      have i12 : Integrable (fun q => (t * t) * (u1 d q ^ 2 * Real.exp (S q))
          - (2 * t) * (u1 d q * S1 d q * Real.exp (S q))) μ := i1.sub i2
      rw [integral_add i12 i3, integral_sub i1 i2, integral_const_mul, integral_const_mul,
        ibpu d] at pos
      linarith [ibpS d]
    have h := Finset.sum_nonneg (s := Finset.univ) (fun d _ => each d)
    rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.sum_mul, sumA] at h
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      Nat.cast_ofNat] at h
    linarith
  have disc := discrim_le_zero quad
  unfold discrim at disc
  have jensen : U ^ 2 ≤ Z * W := by
    have q2 : ∀ t : ℝ, 0 ≤ Z * (t * t) + (-2 * U) * t + W := by
      intro t
      have pos : 0 ≤ ∫ q, (t - u q) ^ 2 * Real.exp (S q) ∂μ :=
        integral_nonneg fun q => mul_nonneg (sq_nonneg _) (Real.exp_pos _).le
      have e : ∀ q, (t - u q) ^ 2 * Real.exp (S q)
          = (t * t) * Real.exp (S q) - (2 * t) * (u q * Real.exp (S q))
            + u q ^ 2 * Real.exp (S q) := by
        intro q; ring
      simp_rw [e] at pos
      have i1 : Integrable (fun q => (t * t) * Real.exp (S q)) μ := int (continuous_const.mul cw)
      have i2 : Integrable (fun q => (2 * t) * (u q * Real.exp (S q))) μ :=
        int (continuous_const.mul (cu.mul cw))
      have i3 : Integrable (fun q => u q ^ 2 * Real.exp (S q)) μ := int ((cu.pow 2).mul cw)
      have i12 : Integrable (fun q => (t * t) * Real.exp (S q)
          - (2 * t) * (u q * Real.exp (S q))) μ := i1.sub i2
      rw [integral_add i12 i3, integral_sub i1 i2, integral_const_mul, integral_const_mul,
        ← hZ, ← hU, ← hW] at pos
      linarith
    have d2 := discrim_le_zero q2
    unfold discrim at d2
    nlinarith
  have k2 : 0 < k ^ 2 := by positivity
  have main : 3 * k ^ 2 * U ^ 2 ≤ L * (Z ^ 2 - U ^ 2) := by
    have a : 3 * k ^ 2 * U ^ 2 ≤ L * Z * (Z - W) := by
      have : k ^ 2 * (3 * k ^ 2 * U ^ 2) ≤ k ^ 2 * (L * Z * (Z - W)) := by nlinarith
      exact le_of_mul_le_mul_left this k2
    have b : L * (Z * W) ≥ L * U ^ 2 := mul_le_mul_of_nonneg_left jensen hL
    nlinarith
  have den : 0 < 3 * k ^ 2 + L := by positivity
  refine (le_abs_self _).trans (Real.abs_le_sqrt ?_)
  rw [div_pow, div_le_div_iff₀ (pow_pos Zpos 2) den]
  nlinarith

end IBP

/-! ### The two flows on the spins -/

section Spins
variable {I : Type*} [Fintype I] [DecidableEq I]

/-- Product Haar probability on the spins. -/
noncomputable abbrev μI (I : Type*) [Fintype I] : Measure (I → G) :=
  Measure.pi fun _ : I => haarG

/-- Right multiplication of the spin `j`. -/
noncomputable def Rm (j : I) (h : G) (q : I → G) : I → G := fun x => if x = j then q x * h else q x
/-- Left multiplication of the spin `i`. -/
noncomputable def Lm (i : I) (h : G) (q : I → G) : I → G := fun x => if x = i then h * q x else q x

lemma integral_Rm (j : I) (h : G) (g : (I → G) → ℝ) :
    ∫ q, g (Rm j h q) ∂μI I = ∫ q, g q ∂μI I := by
  let f : I → (G ≃ᵐ G) := fun x => if x = j then MeasurableEquiv.mulRight h else MeasurableEquiv.refl G
  have mp : MeasurePreserving (MeasurableEquiv.piCongrRight f) (μI I) (μI I) := by
    refine measurePreserving_pi _ _ (fun x => ?_)
    show MeasurePreserving (f x) haarG haarG
    by_cases hx : x = j
    · simp only [f, if_pos hx]
      exact measurePreserving_mul_right haarG h
    · simp only [f, if_neg hx]
      exact MeasurePreserving.id haarG
  have e : ∀ q, Rm j h q = MeasurableEquiv.piCongrRight f q := by
    intro q; funext x
    show Rm j h q x = f x (q x)
    unfold Rm
    by_cases hx : x = j
    · simp only [f, if_pos hx]; rfl
    · simp only [f, if_neg hx]; rfl
  simp_rw [e]
  exact mp.integral_comp' g

lemma integral_Lm (i : I) (h : G) (g : (I → G) → ℝ) :
    ∫ q, g (Lm i h q) ∂μI I = ∫ q, g q ∂μI I := by
  let f : I → (G ≃ᵐ G) := fun x => if x = i then MeasurableEquiv.mulLeft h else MeasurableEquiv.refl G
  have mp : MeasurePreserving (MeasurableEquiv.piCongrRight f) (μI I) (μI I) := by
    refine measurePreserving_pi _ _ (fun x => ?_)
    show MeasurePreserving (f x) haarG haarG
    by_cases hx : x = i
    · simp only [f, if_pos hx]
      exact measurePreserving_mul_left haarG h
    · simp only [f, if_neg hx]
      exact MeasurePreserving.id haarG
  have e : ∀ q, Lm i h q = MeasurableEquiv.piCongrRight f q := by
    intro q; funext x
    show Lm i h q x = f x (q x)
    unfold Lm
    by_cases hx : x = i
    · simp only [f, if_pos hx]; rfl
    · simp only [f, if_neg hx]; rfl
  simp_rw [e]
  exact mp.integral_comp' g

/-- A left multiplication of the spin `i` by a factor that does not depend on it. -/
lemma integral_skew (i : I) (c : (I → G) → G) (cc : Continuous c)
    (hc : ∀ h q, c (Lm i h q) = c q) {g : (I → G) → ℝ} (cg : Continuous g) :
    ∫ q, g (Lm i (c q) q) ∂μI I = ∫ q, g q ∂μI I := by
  have cL : ∀ (a : G × (I → G) → G), Continuous a →
      Continuous (fun p : G × (I → G) => g (Lm i (a p) p.2)) := by
    intro a ha
    refine cg.comp (continuous_pi fun x => ?_)
    unfold Lm
    split_ifs
    · exact ha.mul ((continuous_apply x).comp continuous_snd)
    · exact (continuous_apply x).comp continuous_snd
  have c1 : Continuous (fun p : G × (I → G) => g (Lm i (c p.2 * p.1) p.2)) :=
    cL _ ((cc.comp continuous_snd).mul continuous_fst)
  have c2 : Continuous (fun p : G × (I → G) => g (Lm i p.1 p.2)) := cL _ continuous_fst
  have e1 : ∀ h : G, ∫ q, g (Lm i (c q) q) ∂μI I = ∫ q, g (Lm i (c q * h) q) ∂μI I := by
    intro h
    rw [← integral_Lm i h (fun q => g (Lm i (c q) q))]
    refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
    show g (Lm i (c (Lm i h q)) (Lm i h q)) = g (Lm i (c q * h) q)
    rw [hc]
    congr 1
    funext x
    unfold Lm
    split_ifs
    · rw [mul_assoc]
    · rfl
  calc ∫ q, g (Lm i (c q) q) ∂μI I
      = ∫ h : G, ∫ q, g (Lm i (c q * h) q) ∂μI I ∂haarG := by
        rw [integral_congr_ae (Filter.Eventually.of_forall fun h => (e1 h).symm)]
        simp
    _ = ∫ q, ∫ h : G, g (Lm i (c q * h) q) ∂haarG ∂μI I :=
        integral_integral_swap (integrable_of_cont (haarG.prod (μI I))
          (f := Function.uncurry fun (h : G) (q : I → G) => g (Lm i (c q * h) q)) c1)
    _ = ∫ q, ∫ h : G, g (Lm i h q) ∂haarG ∂μI I := by
        refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
        exact integral_mul_left_eq_self (μ := haarG) (fun h => g (Lm i h q)) (c q)
    _ = ∫ h : G, ∫ q, g (Lm i h q) ∂μI I ∂haarG :=
        (integral_integral_swap (integrable_of_cont (haarG.prod (μI I))
          (f := Function.uncurry fun (h : G) (q : I → G) => g (Lm i h q)) c2)).symm
    _ = ∫ q, g q ∂μI I := by
        simp_rw [integral_Lm]
        simp

variable (i j : I) (M : G) (a : Q) (ha : UnitIm a)

/-- The transported rotation `(M q_j) e^{-sa} (M q_j)⁻¹`. -/
noncomputable def carry (s : ℝ) (q : I → G) : G := (M * q j) * grot a ha (-s) * (M * q j)⁻¹

/-- The flow: `q j ↦ q j e^{sa}`, and if `z`, also `q i ↦ carry · q i`. -/
noncomputable def flow (z : Bool) (s : ℝ) (q : I → G) : I → G := fun x =>
  if x = j then q x * grot a ha s
  else if x = i ∧ z = true then carry j M a ha s q * q x else q x

lemma grot_add (s t : ℝ) : grot a ha s * grot a ha t = grot a ha (s + t) := by
  apply Subtype.ext
  exact rot_add ha s t

lemma grot_zero : grot a ha 0 = 1 := by
  apply Subtype.ext
  exact rot_zero a

lemma continuous_grot : Continuous (grot a ha) :=
  ((contDiff_rot a (n := 0)).continuous).subtype_mk _

lemma flow_cont (z : Bool) : Continuous (fun p : ℝ × (I → G) => flow i j M a ha z p.1 p.2) := by
  have q : ∀ x : I, Continuous (fun p : ℝ × (I → G) => p.2 x) :=
    fun x => (continuous_apply x).comp continuous_snd
  have r : Continuous (fun p : ℝ × (I → G) => grot a ha p.1) :=
    (continuous_grot a ha).comp continuous_fst
  have r' : Continuous (fun p : ℝ × (I → G) => grot a ha (-p.1)) :=
    (continuous_grot a ha).comp continuous_fst.neg
  refine continuous_pi fun x => ?_
  unfold flow carry
  split_ifs
  · exact (q x).mul r
  · exact (((continuous_const.mul (q j)).mul r').mul (continuous_const.mul (q j)).inv).mul (q x)
  · exact q x

lemma flow_j (z : Bool) (s : ℝ) (q : I → G) : flow i j M a ha z s q j = q j * grot a ha s := by
  simp [flow]

lemma carry_flow (z : Bool) (r s : ℝ) (q : I → G) :
    carry j M a ha r (flow i j M a ha z s q) = carry j M a ha r q := by
  unfold carry
  rw [flow_j]
  have e : grot a ha s * grot a ha (-r) * (grot a ha s)⁻¹ = grot a ha (-r) := by
    rw [mul_inv_eq_iff_eq_mul, grot_add, grot_add, add_comm]
  have : M * (q j * grot a ha s) * grot a ha (-r) * (M * (q j * grot a ha s))⁻¹
      = M * q j * (grot a ha s * grot a ha (-r) * (grot a ha s)⁻¹) * (M * q j)⁻¹ := by
    group
  rw [this, e]

lemma carry_add (r s : ℝ) (q : I → G) :
    carry j M a ha r q * carry j M a ha s q = carry j M a ha (r + s) q := by
  unfold carry
  rw [neg_add, ← grot_add]
  group

lemma flow_add (z : Bool) (r s : ℝ) (q : I → G) :
    flow i j M a ha z r (flow i j M a ha z s q) = flow i j M a ha z (r + s) q := by
  funext x
  have hc := carry_flow i j M a ha z r s q
  by_cases hx : x = j
  · subst hx
    simp only [flow_j]
    rw [mul_assoc, grot_add, add_comm]
  by_cases hz : x = i ∧ z = true
  · have e : ∀ t (p : I → G), flow i j M a ha z t p x = carry j M a ha t p * p x := by
      intro t p; simp only [flow, if_neg hx, if_pos hz]
    rw [e, e, e, hc, ← mul_assoc, carry_add]
  · have e : ∀ t (p : I → G), flow i j M a ha z t p x = p x := by
      intro t p; simp only [flow, if_neg hx, if_neg hz]
    rw [e, e, e]

lemma flow_zero (z : Bool) (q : I → G) : flow i j M a ha z 0 q = q := by
  funext x
  unfold flow carry
  split_ifs <;> simp [grot_zero]

lemma isFlow (hij : i ≠ j) (z : Bool) : Flow (μI I) (flow i j M a ha z) where
  cont := flow_cont i j M a ha z
  zero := flow_zero i j M a ha z
  add := flow_add i j M a ha z
  inv := by
    intro s g cg
    cases z with
    | false =>
      have e : ∀ q, flow i j M a ha false s q = Rm j (grot a ha s) q := by
        intro q; funext x; simp [flow, Rm]
      simp only [e]
      exact integral_Rm j _ g
    | true =>
      have e : ∀ q, flow i j M a ha true s q
          = Lm i (carry j M a ha s (Rm j (grot a ha s) q)) (Rm j (grot a ha s) q) := by
        intro q
        have hc : carry j M a ha s (Rm j (grot a ha s) q) = carry j M a ha s q := by
          have : Rm j (grot a ha s) q j = flow i j M a ha true s q j := by
            simp [Rm, flow_j]
          have := carry_flow i j M a ha true s s q
          unfold carry at this ⊢
          rw [← this]
          congr 2 <;> simp [Rm, flow_j]
        rw [hc]
        funext x
        by_cases hx : x = j
        · subst hx; simp [flow, Lm, Rm, Ne.symm hij]
        by_cases hxi : x = i
        · subst hxi; simp [flow, Lm, Rm, hx]
        · simp [flow, Lm, Rm, hx, hxi]
      simp only [e]
      have cgL : Continuous (fun q : I → G => g (Lm i (carry j M a ha s q) q)) := by
        refine cg.comp (continuous_pi fun x => ?_)
        unfold Lm carry
        split_ifs
        · exact (((continuous_const.mul (continuous_apply j)).mul continuous_const).mul
            (continuous_const.mul (continuous_apply j)).inv).mul (continuous_apply x)
        · exact continuous_apply x
      rw [integral_Rm j (grot a ha s) (fun q => g (Lm i (carry j M a ha s q) q))]
      refine integral_skew i (carry j M a ha s) ?_ ?_ cg
      · unfold carry
        exact ((continuous_const.mul (continuous_apply j)).mul continuous_const).mul
          (continuous_const.mul (continuous_apply j)).inv
      · intro h q
        unfold carry Lm
        rw [if_neg (Ne.symm hij)]

/-! #### Velocities -/

/-- The transported axis `b = (M q_j) a (M q_j)*`. -/
noncomputable def bax (q : I → G) : Q := ((M : Q) * (q j : Q)) * a * star ((M : Q) * (q j : Q))

/-- Velocity of the spin `x`. -/
noncomputable def D (z : Bool) (q : I → G) (x : I) : Q :=
  if x = j then (q x : Q) * a
  else if x = i ∧ z = true then -(bax j M a q * (q x : Q)) else 0

/-- `1` if the spin `x` moves, `0` otherwise. -/
def nn (z : Bool) (x : I) : ℝ := if x = j then 1 else if x = i ∧ z = true then 1 else 0

lemma norm_Mq (q : I → G) : ‖(M : Q) * (q j : Q)‖ = 1 := by
  rw [norm_mul, norm_coe, norm_coe, one_mul]

include ha in
lemma unitIm_bax (q : I → G) : UnitIm (bax j M a q) := by
  unfold bax
  refine ⟨?_, ?_⟩
  · rw [mul_assoc, re_mul_comm, mul_assoc, star_mul_self_one (norm_Mq j M q), mul_one, ha.re]
  · rw [norm_mul, norm_mul, norm_star, norm_Mq, ha.norm, one_mul, one_mul]

lemma coe_carry (s : ℝ) (q : I → G) : (carry j M a ha s q : Q)
    = ((M : Q) * (q j : Q)) * rot a (-s) * star ((M : Q) * (q j : Q)) := by
  show ((M : Q) * (q j : Q)) * rot a (-s) * (((M * q j)⁻¹ : G) : Q) = _
  rw [coe_inv']
  rfl

lemma norm_D (z : Bool) (q : I → G) (x : I) (ha : UnitIm a) :
    ‖D i j M a z q x‖ = nn i j z x := by
  unfold D nn
  split_ifs
  · rw [norm_mul, norm_coe, ha.norm, one_mul]
  · rw [norm_neg, norm_mul, (unitIm_bax j M a ha q).norm, norm_coe, one_mul]
  · exact norm_zero

lemma hasDerivAt_spin (z : Bool) (q : I → G) (x : I) :
    HasDerivAt (fun s => (flow i j M a ha z s q x : Q)) (D i j M a z q x) 0 := by
  have r0 : HasDerivAt (rot a) a 0 := by
    simpa [rot_zero] using hasDerivAt_rot ha 0
  unfold D
  by_cases hx : x = j
  · have e : (fun s => (flow i j M a ha z s q x : Q)) = fun s => (q x : Q) * rot a s := by
      funext s; simp only [flow, if_pos hx]; rfl
    rw [e, if_pos hx]
    exact r0.const_mul _
  by_cases hz : x = i ∧ z = true
  · have e : (fun s => (flow i j M a ha z s q x : Q)) = fun s =>
        ((M : Q) * (q j : Q)) * rot a (-s) * star ((M : Q) * (q j : Q)) * (q x : Q) := by
      funext s
      simp only [flow, if_neg hx, if_pos hz]
      rw [← coe_carry j M a ha]; rfl
    rw [e, if_neg hx, if_pos hz]
    have rn : HasDerivAt (fun s : ℝ => rot a (-s)) (-a) 0 := by
      have r0' : HasDerivAt (rot a) a (-0) := by rwa [neg_zero]
      have := r0'.scomp (0 : ℝ) (hasDerivAt_neg (0 : ℝ))
      simpa [Function.comp_def] using this
    have := (((rn.const_mul ((M : Q) * (q j : Q))).mul_const
      (star ((M : Q) * (q j : Q)))).mul_const (q x : Q))
    refine this.congr_deriv ?_
    unfold bax
    simp only [mul_neg, neg_mul]
  · have e : (fun s => (flow i j M a ha z s q x : Q)) = fun _ => (q x : Q) := by
      funext s; simp only [flow, if_neg hx, if_neg hz]
    rw [e, if_neg hx, if_neg hz]
    exact hasDerivAt_const _ _

lemma bax_flow (z : Bool) (s : ℝ) (q : I → G) :
    bax j M a (flow i j M a ha z s q) = bax j M a q := by
  unfold bax
  rw [flow_j]
  have e : (((q j * grot a ha s : G)) : Q) = (q j : Q) * rot a s := rfl
  have c : rot a s * a * star (rot a s) = a := by
    have h : rot a s * a = a * rot a s := by
      unfold rot
      rw [add_mul, mul_add, Quaternion.coe_commutes, smul_mul_assoc, mul_smul_comm]
    rw [h, mul_assoc, mul_star_one (norm_rot ha s), mul_one]
  rw [e, ← mul_assoc (M : Q), star_mul]
  calc (M : Q) * (q j : Q) * rot a s * a * (star (rot a s) * star ((M : Q) * (q j : Q)))
      = (M : Q) * (q j : Q) * (rot a s * a * star (rot a s)) * star ((M : Q) * (q j : Q)) := by
        simp only [mul_assoc]
    _ = _ := by rw [c]

lemma hasDerivAt_D (hij : i ≠ j) (z : Bool) (q : I → G) (x : I) :
    HasDerivAt (fun s => D i j M a z (flow i j M a ha z s q) x)
      (-((nn i j z x : ℝ) : Q) * (q x : Q)) 0 := by
  unfold D nn
  by_cases hx : x = j
  · simp only [if_pos hx]
    have h := (hasDerivAt_spin i j M a ha z q x).mul_const a
    refine h.congr_deriv ?_
    unfold D
    rw [if_pos hx, mul_assoc, ha.mul_self]
    simp
  by_cases hz : x = i ∧ z = true
  · simp only [if_neg hx, if_pos hz, bax_flow]
    have h := ((hasDerivAt_spin i j M a ha z q x).const_mul (bax j M a q)).neg
    refine h.congr_deriv ?_
    unfold D
    rw [if_neg hx, if_pos hz, mul_neg, neg_neg, ← mul_assoc,
      (unitIm_bax j M a ha q).mul_self]
    simp
  · simp only [if_neg hx, if_neg hz]
    refine (hasDerivAt_const (0 : ℝ) (0 : Q)).congr_deriv ?_
    simp

end Spins

/-! ### The ring theorem -/

section Ring
variable {I E : Type*} [Fintype I] [DecidableEq I] [Fintype E] [DecidableEq E]
  (src tgt : E → I) (m : E → Q) (φ : E → ℝ)

/-- The loop of the plaquette `e`. -/
noncomputable def V (e : E) (q : I → G) : Q := star (q (src e) : Q) * m e * (q (tgt e) : Q)

/-- The partition function with flux `Θ`. -/
noncomputable def Zr (β : ℝ) (X : Q) (Θ : ℝ) : ℝ :=
  ∫ q, Real.exp (β * ∑ e, (V src tgt m e q * rot X (φ e * Θ)).re) ∂μI I

/-- The number of plaquettes containing the spin `x`. -/
def star' (x : I) : Finset E := univ.filter fun e => src e = x ∨ tgt e = x

lemma mu_ne : (μI I) ≠ 0 := IsProbabilityMeasure.ne_zero _

lemma cont_V (e : E) : Continuous (V src tgt m e) := by
  have c : ∀ x : I, Continuous (fun q : I → G => (q x : Q)) :=
    fun x => continuous_subtype_val.comp (continuous_apply x)
  exact ((c (src e)).star.mul continuous_const).mul (c (tgt e))

lemma norm_V (hm : ∀ e, ‖m e‖ = 1) (e : E) (q : I → G) : ‖V src tgt m e q‖ = 1 := by
  unfold V
  rw [norm_mul, norm_mul, norm_star, norm_coe, norm_coe, hm, one_mul, one_mul]

lemma cont_re : Continuous (fun a : Q => a.re) := Quaternion.continuous_re

lemma hasDerivAt_re {f : ℝ → Q} {f' : Q} {t : ℝ} (h : HasDerivAt f f' t) :
    HasDerivAt (fun s => (f s).re) f'.re t := by
  have := (alL 1).hasFDerivAt.comp_hasDerivAt t h
  simpa [Function.comp_def, coe_alL, al_one] using this

noncomputable def starL : Q →L[ℝ] Q where
  toFun := star
  map_add' := star_add
  map_smul' := by
    intro a b
    change star (a • b) = a • star b
    apply QuaternionAlgebra.ext <;> simp
  cont := continuous_star

lemma hasDerivAt_star' {f : ℝ → Q} {f' : Q} {t : ℝ} (h : HasDerivAt f f' t) :
    HasDerivAt (fun s => star (f s)) (star f') t := by
  have := (starL).hasFDerivAt.comp_hasDerivAt t h
  exact this

/-- `-(log ∫ e^{S})''(0) ≤ E[-S''(0)]`: the variance of `S'` is dropped. -/
lemma neg_log_integral_exp_le {α : Type*} [TopologicalSpace α] [CompactSpace α] [MeasurableSpace α]
    [OpensMeasurableSpace α] (μ : Measure α) [IsFiniteMeasure μ] (hμ : μ ≠ 0)
    (S0 S1 S2 : ℝ → α → ℝ) (c0 : Continuous (Function.uncurry S0))
    (c1 : Continuous (Function.uncurry S1)) (c2 : Continuous (Function.uncurry S2))
    (d0 : ∀ t q, HasDerivAt (fun s => S0 s q) (S1 t q) t)
    (d1 : ∀ t q, HasDerivAt (fun s => S1 s q) (S2 t q) t) :
    -deriv (deriv (fun t => Real.log (∫ q, Real.exp (S0 t q) ∂μ))) 0 ≤
      -(∫ q, Real.exp (S0 0 q) * S2 0 q ∂μ) / ∫ q, Real.exp (S0 0 q) ∂μ := by
  have slice : ∀ {H : ℝ → α → ℝ}, Continuous (Function.uncurry H) → ∀ t, Continuous (H t) :=
    fun h t => h.comp (Continuous.prodMk_right t)
  have cF : Continuous (Function.uncurry fun t q => Real.exp (S0 t q)) := c0.rexp
  have cF1 : Continuous (Function.uncurry fun t q => Real.exp (S0 t q) * S1 t q) := c0.rexp.mul c1
  have cF2 : Continuous (Function.uncurry fun t q =>
      Real.exp (S0 t q) * S1 t q * S1 t q + Real.exp (S0 t q) * S2 t q) :=
    ((c0.rexp.mul c1).mul c1).add (c0.rexp.mul c2)
  have D0 := hasDerivAt_integral_compact μ cF cF1 (fun t q => (d0 t q).exp)
  have D1 := hasDerivAt_integral_compact μ cF1 cF2 (fun t q => (d0 t q).exp.mul (d1 t q))
  have pos : ∀ t, 0 < ∫ q, Real.exp (S0 t q) ∂μ := fun t => integral_exp_pos μ hμ (slice c0 t)
  have e1 : deriv (fun t => Real.log (∫ q, Real.exp (S0 t q) ∂μ))
      = fun t => (∫ q, Real.exp (S0 t q) * S1 t q ∂μ) / ∫ q, Real.exp (S0 t q) ∂μ :=
    funext fun t => ((D0 t).log (pos t).ne').deriv
  rw [e1, ((D1 0).fun_div (D0 0) (pos 0).ne').deriv]
  have cw : Continuous (fun q => Real.exp (S0 0 q)) := (slice c0 0).rexp
  have cs1 := slice c1 0
  have cs2 := slice c2 0
  set Z := ∫ q, Real.exp (S0 0 q) ∂μ with hZ
  set A := ∫ q, Real.exp (S0 0 q) * S1 0 q ∂μ with hA
  set C := ∫ q, Real.exp (S0 0 q) * S1 0 q ^ 2 ∂μ with hC
  set N := ∫ q, Real.exp (S0 0 q) * S2 0 q ∂μ with hN
  have Zpos : 0 < Z := pos 0
  have i2 : Integrable (fun q => Real.exp (S0 0 q) * S1 0 q ^ 2) μ :=
    integrable_of_cont μ (cw.mul (cs1.pow 2))
  have i3 : Integrable (fun q => Real.exp (S0 0 q) * S2 0 q) μ := integrable_of_cont μ (cw.mul cs2)
  have eB : (∫ q, (Real.exp (S0 0 q) * S1 0 q * S1 0 q + Real.exp (S0 0 q) * S2 0 q) ∂μ)
      = C + N := by
    rw [hC, hN, ← integral_add i2 i3]
    refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
    simp only []
    ring
  have jensen : A ^ 2 ≤ Z * C := by
    have q2 : ∀ t : ℝ, 0 ≤ Z * (t * t) + (-2 * A) * t + C := by
      intro t
      have p : 0 ≤ ∫ q, Real.exp (S0 0 q) * (t - S1 0 q) ^ 2 ∂μ :=
        integral_nonneg fun q => mul_nonneg (Real.exp_pos _).le (sq_nonneg _)
      have e : ∀ q, Real.exp (S0 0 q) * (t - S1 0 q) ^ 2
          = (t * t) * Real.exp (S0 0 q) - (2 * t) * (Real.exp (S0 0 q) * S1 0 q)
            + Real.exp (S0 0 q) * S1 0 q ^ 2 := by
        intro q; ring
      simp_rw [e] at p
      have j1 : Integrable (fun q => (t * t) * Real.exp (S0 0 q)) μ :=
        integrable_of_cont _ (continuous_const.mul cw)
      have j2 : Integrable (fun q => (2 * t) * (Real.exp (S0 0 q) * S1 0 q)) μ :=
        integrable_of_cont _ (continuous_const.mul (cw.mul cs1))
      have j12 : Integrable (fun q => (t * t) * Real.exp (S0 0 q)
          - (2 * t) * (Real.exp (S0 0 q) * S1 0 q)) μ := j1.sub j2
      rw [integral_add j12 i2, integral_sub j1 j2, integral_const_mul, integral_const_mul,
        ← hZ, ← hA, ← hC] at p
      linarith
    have d2 := discrim_le_zero q2
    unfold discrim at d2
    nlinarith
  rw [eB, ← neg_div, div_le_div_iff₀ (pow_pos Zpos 2) Zpos]
  have := mul_le_mul_of_nonneg_left jensen Zpos.le
  nlinarith

/-- **Step (a).** `-(log Z)''(0) ≤ β Σ φ_e² E[Re V_e]` (the variance is dropped). -/
theorem curvature_le_mean (β : ℝ) {X : Q} (hX : UnitIm X) :
    -deriv (deriv (fun Θ => Real.log (Zr src tgt m φ β X Θ))) 0 ≤
      β * ∑ e, φ e ^ 2 *
        ((∫ q, (V src tgt m e q).re * Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I) /
          ∫ q, Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I) := by
  let W := fun (t : ℝ) (e : E) (q : I → G) => V src tgt m e q * rot X (φ e * t)
  let S0 := fun (t : ℝ) (q : I → G) => β * ∑ e, (W t e q).re
  let S1 := fun (t : ℝ) (q : I → G) => β * ∑ e, φ e * (W t e q * X).re
  let S2 := fun (t : ℝ) (q : I → G) => β * ∑ e, φ e * (φ e * (W t e q * X * X).re)
  have cW : ∀ e, Continuous (fun p : ℝ × (I → G) => W p.1 e p.2) := fun e =>
    ((cont_V src tgt m e).comp continuous_snd).mul
      ((contDiff_rot X (n := 0)).continuous.comp (continuous_fst.const_mul _))
  have c0 : Continuous (fun p : ℝ × (I → G) => S0 p.1 p.2) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ => cont_re.comp (cW e))
  have c1 : Continuous (fun p : ℝ × (I → G) => S1 p.1 p.2) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ =>
      continuous_const.mul (cont_re.comp ((cW e).mul continuous_const)))
  have c2 : Continuous (fun p : ℝ × (I → G) => S2 p.1 p.2) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ => continuous_const.mul
      (continuous_const.mul (cont_re.comp (((cW e).mul continuous_const).mul continuous_const))))
  have dr : ∀ (e : E) t, HasDerivAt (fun s => rot X (φ e * s))
      (rot X (φ e * t) * X * (φ e : Q)) t := by
    intro e t
    have hc : HasDerivAt (fun s : ℝ => φ e * s) (φ e) t := by
      simpa using (hasDerivAt_id t).const_mul (φ e)
    have h := (hasDerivAt_rot hX (φ e * t)).scomp t hc
    refine h.congr_deriv ?_
    rw [← Quaternion.coe_mul_eq_smul, Quaternion.coe_commutes]
  have re_coe : ∀ (a : Q) (c : ℝ), (a * (c : Q)).re = c * a.re := by
    intro a c
    rw [← Quaternion.coe_commutes, Quaternion.coe_mul_eq_smul]
    simp
  have d0 : ∀ t q, HasDerivAt (fun s => S0 s q) (S1 t q) t := by
    intro t q
    refine (HasDerivAt.fun_sum fun e _ => ?_).const_mul β
    have h := hasDerivAt_re ((dr e t).const_mul (V src tgt m e q))
    refine h.congr_deriv ?_
    rw [← re_coe]
    simp only [W, mul_assoc]
  have d1 : ∀ t q, HasDerivAt (fun s => S1 s q) (S2 t q) t := by
    intro t q
    refine (HasDerivAt.fun_sum fun e _ => ?_).const_mul β
    have h := hasDerivAt_re (((dr e t).const_mul (V src tgt m e q)).mul_const X)
    refine (h.const_mul (φ e)).congr_deriv ?_
    congr 1
    rw [← re_coe]
    congr 1
    simp only [W, mul_assoc, Quaternion.coe_commutes (φ e) X]
  have r0 : ∀ e : E, φ e * 0 = 0 := fun e => mul_zero _
  have S00 : ∀ q, S0 0 q = β * ∑ f, (V src tgt m f q).re := by
    intro q; simp only [S0, W, r0, rot_zero, mul_one]
  have S20 : ∀ q, S2 0 q = -(β * ∑ e, φ e ^ 2 * (V src tgt m e q).re) := by
    intro q
    have h : ∀ e, φ e * (φ e * (W 0 e q * X * X).re) = -(φ e ^ 2 * (V src tgt m e q).re) := by
      intro e
      simp only [W, r0, rot_zero, mul_one]
      rw [mul_assoc, hX.mul_self, mul_neg, mul_one, Quaternion.re_neg]
      ring
    simp only [S2, h, Finset.sum_neg_distrib, mul_neg]
  have eZ : (fun Θ => Real.log (Zr src tgt m φ β X Θ))
      = fun t => Real.log (∫ q, Real.exp (S0 t q) ∂μI I) := rfl
  rw [eZ]
  refine (neg_log_integral_exp_le (μI I) mu_ne S0 S1 S2 c0 c1 c2 d0 d1).trans_eq ?_
  have i : ∀ e : E, Integrable (fun q => (V src tgt m e q).re *
      Real.exp (β * ∑ f, (V src tgt m f q).re)) (μI I) := fun e =>
    integrable_of_cont _ ((cont_re.comp (cont_V src tgt m e)).mul
      (continuous_const.mul (continuous_finset_sum _ fun f _ =>
        cont_re.comp (cont_V src tgt m f))).rexp)
  have eZ0 : ∫ q, Real.exp (S0 0 q) ∂μI I
      = ∫ q, Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I :=
    integral_congr_ae (Filter.Eventually.of_forall fun q => by simp only [S00])
  have eN : -(∫ q, Real.exp (S0 0 q) * S2 0 q ∂μI I) = β * ∑ e, φ e ^ 2 *
      ∫ q, (V src tgt m e q).re * Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I := by
    simp_rw [← integral_const_mul]
    rw [← integral_finset_sum _ (fun e _ => (i e).const_mul _), ← integral_const_mul,
      ← integral_neg]
    refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
    simp only [S00, S20]
    have e : ∑ x, φ x ^ 2 * ((V src tgt m x q).re * Real.exp (β * ∑ f, (V src tgt m f q).re))
        = (∑ x, φ x ^ 2 * (V src tgt m x q).re) * Real.exp (β * ∑ f, (V src tgt m f q).re) := by
      rw [Finset.sum_mul]
      exact Finset.sum_congr rfl fun x _ => by ring
    rw [e]; ring
  rw [eN, eZ0, mul_div_assoc, Finset.sum_div]
  simp only [mul_div_assoc]

/-! #### Step (b) -/

variable (hm : ∀ e, ‖m e‖ = 1)

/-- First and second derivatives of the loop `f` along the flow attached to the edge `e`. -/
noncomputable def V1 (e : E) (a : Q) (z : Bool) (f : E) (q : I → G) : Q :=
  star (D (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a z q (src f)) * m f * (q (tgt f) : Q)
  + star (q (src f) : Q) * m f * D (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a z q (tgt f)

noncomputable def V2 (e : E) (a : Q) (z : Bool) (f : E) (q : I → G) : Q :=
  -(((nn (src e) (tgt e) z (src f) + nn (src e) (tgt e) z (tgt f) : ℝ) : Q) * V src tgt m f q)
  + 2 * (star (D (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a z q (src f)) * m f *
      D (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a z q (tgt f))

lemma cont_D (i j : I) (M : G) (a : Q) (z : Bool) (x : I) :
    Continuous (fun q : I → G => D i j M a z q x) := by
  have c : ∀ y : I, Continuous (fun q : I → G => (q y : Q)) :=
    fun y => continuous_subtype_val.comp (continuous_apply y)
  have cb : Continuous (fun q : I → G => bax j M a q) := by
    unfold bax
    exact ((continuous_const.mul (c j)).mul continuous_const).mul (continuous_const.mul (c j)).star
  unfold D
  split_ifs
  · exact (c x).mul continuous_const
  · exact (cb.mul (c x)).neg
  · exact continuous_const

lemma cont_V1 (e : E) (a : Q) (z : Bool) (f : E) : Continuous (V1 src tgt m hm e a z f) := by
  have c : ∀ y : I, Continuous (fun q : I → G => (q y : Q)) :=
    fun y => continuous_subtype_val.comp (continuous_apply y)
  exact (((cont_D _ _ _ _ _ _).star.mul continuous_const).mul (c _)).add
    (((c _).star.mul continuous_const).mul (cont_D _ _ _ _ _ _))

lemma cont_V2 (e : E) (a : Q) (z : Bool) (f : E) : Continuous (V2 src tgt m hm e a z f) :=
  ((continuous_const.mul (cont_V src tgt m f)).neg).add
    (continuous_const.mul (((cont_D _ _ _ _ _ _).star.mul continuous_const).mul
      (cont_D _ _ _ _ _ _)))

lemma deriv_V {e : E} (he : src e ≠ tgt e) {a : Q} (ha : UnitIm a) (z : Bool) (f : E)
    (q : I → G) :
    HasDerivAt (fun s => V src tgt m f
        (flow (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a ha z s q))
      (V1 src tgt m hm e a z f q) 0 := by
  have s := hasDerivAt_star' (hasDerivAt_spin (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a ha z q (src f))
  have t := hasDerivAt_spin (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a ha z q (tgt f)
  have h := (s.mul_const (m f)).fun_mul t
  refine h.congr_deriv ?_
  simp only [flow_zero]
  rfl

lemma deriv_V1 {e : E} (he : src e ≠ tgt e) {a : Q} (ha : UnitIm a) (z : Bool) (f : E)
    (q : I → G) :
    HasDerivAt (fun s => V1 src tgt m hm e a z f
        (flow (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a ha z s q))
      (V2 src tgt m hm e a z f q) 0 := by
  have s := hasDerivAt_star' (hasDerivAt_spin (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a ha z q (src f))
  have t := hasDerivAt_spin (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a ha z q (tgt f)
  have ds := hasDerivAt_star' (hasDerivAt_D (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a ha he z q (src f))
  have dt := hasDerivAt_D (src e) (tgt e) ⟨m e, by simpa using hm e⟩ a ha he z q (tgt f)
  have h := ((ds.mul_const (m f)).fun_mul t).fun_add ((s.mul_const (m f)).fun_mul dt)
  refine h.congr_deriv ?_
  simp only [flow_zero]
  have e1 : ∀ (c : ℝ) (p : Q), star (-(c : Q) * p) = -((c : Q) * star p) := by
    intro c p
    rw [neg_mul, star_neg, star_mul, Quaternion.star_coe, Quaternion.coe_commutes]
  have e2 : ∀ (c : ℝ) (p w : Q), p * (-(c : Q) * w) = -((c : Q) * (p * w)) := by
    intro c p w
    rw [neg_mul, mul_neg, ← mul_assoc, ← Quaternion.coe_commutes, mul_assoc]
  unfold V2 V
  rw [e1, e2, Quaternion.coe_add, add_mul, two_mul]
  simp only [neg_mul, mul_assoc]
  abel

/-- On the edge `e` itself the loop turns at speed `1` (one spin) or `2` (two spins). -/
lemma self_edge {e : E} (he : src e ≠ tgt e) {a : Q} (ha : UnitIm a) (z : Bool) (q : I → G) :
    V1 src tgt m hm e a z e q = ((if z then 2 else 1 : ℝ) : Q) * (V src tgt m e q * a) ∧
    V2 src tgt m hm e a z e q = -(((if z then 2 else 1 : ℝ) ^ 2 : ℝ) : Q) * V src tgt m e q := by
  set M : G := ⟨m e, by simpa using hm e⟩ with hM
  have Ds : D (src e) (tgt e) M a z q (src e)
      = if z then -(bax (tgt e) M a q * (q (src e) : Q)) else 0 := by
    unfold D; rw [if_neg he]; cases z <;> simp
  have Dt : D (src e) (tgt e) M a z q (tgt e) = (q (tgt e) : Q) * a := by
    unfold D; rw [if_pos rfl]
  have ns : nn (src e) (tgt e) z (src e) = if z then 1 else 0 := by
    unfold nn; rw [if_neg he]; cases z <;> simp
  have nt : nn (src e) (tgt e) z (tgt e) = 1 := by unfold nn; rw [if_pos rfl]
  have hb : bax (tgt e) M a q * (m e * (q (tgt e) : Q)) = m e * (q (tgt e) : Q) * a := by
    have e0 : ((M : Q)) = m e := rfl
    unfold bax
    rw [e0, mul_assoc, star_mul_self_one (by rw [norm_mul, hm, norm_coe, one_mul]), mul_one]
  have sb : star (bax (tgt e) M a q) = -bax (tgt e) M a q :=
    star_unitIm (unitIm_bax (tgt e) M a ha q)
  have key : star (-(bax (tgt e) M a q * (q (src e) : Q))) * m e
      = star (q (src e) : Q) * bax (tgt e) M a q * m e := by
    rw [star_neg, star_mul, sb, mul_neg, neg_neg]
  have W : star (q (src e) : Q) * bax (tgt e) M a q * m e * (q (tgt e) : Q)
      = V src tgt m e q * a := by
    unfold V
    rw [mul_assoc (star (q (src e) : Q) * bax (tgt e) M a q),
      mul_assoc (star (q (src e) : Q)), hb]
    simp only [mul_assoc]
  unfold V1 V2
  rw [← hM, Ds, Dt, ns, nt]
  cases z
  · constructor
    · simp [V, mul_assoc]
    · simp [V]
  · simp only [if_true]
    constructor
    · rw [key, W]
      have : star (q (src e) : Q) * m e * ((q (tgt e) : Q) * a) = V src tgt m e q * a := by
        simp only [V, mul_assoc]
      rw [this, show ((2 : ℝ) : Q) = 2 from rfl, two_mul]
    · have : star (-(bax (tgt e) M a q * (q (src e) : Q))) * m e * ((q (tgt e) : Q) * a)
          = -V src tgt m e q := by
        rw [key, ← mul_assoc, W, mul_assoc, ha.mul_self, mul_neg, mul_one]
      rw [this]
      have e2 : (((1 : ℝ) + 1 : ℝ) : Q) = 2 := by
        rw [Quaternion.coe_add, Quaternion.coe_one, one_add_one_eq_two]
      have e4 : (((2 : ℝ) ^ 2 : ℝ) : Q) = 2 + 2 := by
        rw [show (2 : ℝ) ^ 2 = (1 + 1) + (1 + 1) by norm_num, Quaternion.coe_add, e2]
      rw [e2, e4]
      noncomm_ring

/-- A plaquette that contains the same spin twice does not depend on the flow. -/
lemma self_loop {e f : E} (he : src e ≠ tgt e) (hf : src f = tgt f) {a : Q} (ha : UnitIm a)
    (z : Bool) (q : I → G) : (V2 src tgt m hm e a z f q).re = 0 := by
  set M : G := ⟨m e, by simpa using hm e⟩ with hM
  set x := tgt f with hx
  have tr : ∀ (p w : Q), ‖p‖ = 1 → (star p * w * p).re = w.re := by
    intro p w hp
    rw [re_mul_comm, ← mul_assoc, mul_star_one hp, one_mul]
  have W : (V src tgt m f q).re = (m f).re := by
    unfold V; rw [hf]; exact tr _ _ (norm_coe _)
  have key : (star (D (src e) (tgt e) M a z q x) * m f * D (src e) (tgt e) M a z q x).re
      = nn (src e) (tgt e) z x * (m f).re := by
    unfold D nn
    split_ifs with h1 h2
    · have e1 : star ((q x : Q) * a) * m f * ((q x : Q) * a)
          = star a * (star (q x : Q) * m f * (q x : Q)) * a := by
        simp only [star_mul, mul_assoc]
      rw [e1, star_unitIm ha, re_mul_comm, ← mul_assoc, mul_neg, ha.mul_self, neg_neg, one_mul,
        tr _ _ (norm_coe _), one_mul]
    · have hb := unitIm_bax (tgt e) M a ha q
      have e1 : star (-(bax (tgt e) M a q * (q x : Q))) * m f * (-(bax (tgt e) M a q * (q x : Q)))
          = star (q x : Q) * (star (bax (tgt e) M a q) * m f * bax (tgt e) M a q) * (q x : Q) := by
        simp only [star_neg, star_mul, neg_mul, mul_neg, neg_neg, mul_assoc]
      rw [e1, tr _ _ (norm_coe _), star_unitIm hb, re_mul_comm, ← mul_assoc, mul_neg,
        hb.mul_self, neg_neg, one_mul, one_mul]
    · rw [mul_zero, zero_mul]
      rfl
  unfold V2
  rw [← hM, hf, ← hx]
  have two : ∀ w : Q, (2 * w).re = 2 * w.re := by
    intro w; rw [two_mul, two_mul]; simp
  rw [Quaternion.re_add, Quaternion.re_neg, two, key, Quaternion.coe_mul_eq_smul,
    Quaternion.re_smul, W, smul_eq_mul]
  ring

include hm in
lemma V2_le (e : E) {a : Q} (ha : UnitIm a) (z : Bool) (f : E) (q : I → G) :
    -(V2 src tgt m hm e a z f q).re ≤
      nn (src e) (tgt e) z (src f) + nn (src e) (tgt e) z (tgt f)
        + 2 * (nn (src e) (tgt e) z (src f) * nn (src e) (tgt e) z (tgt f)) := by
  set M : G := ⟨m e, by simpa using hm e⟩ with hM
  set ns := nn (src e) (tgt e) z (src f) with hns
  set nt := nn (src e) (tgt e) z (tgt f) with hnt
  have n0 : ∀ x : I, 0 ≤ nn (src e) (tgt e) z x := by
    intro x; unfold nn; split_ifs <;> norm_num
  set W := star (D (src e) (tgt e) M a z q (src f)) * m f * D (src e) (tgt e) M a z q (tgt f)
    with hW
  have nW : ‖W‖ = ns * nt := by
    rw [hW, norm_mul, norm_mul, norm_star, norm_D _ _ _ _ _ _ _ ha, norm_D _ _ _ _ _ _ _ ha,
      hm, mul_one]
  have re1 : (V src tgt m f q).re ≤ 1 :=
    (le_abs_self _).trans ((abs_re_le _).trans (norm_V src tgt m hm f q).le)
  have re2 : -W.re ≤ ns * nt := nW ▸ (neg_le_abs _).trans (abs_re_le _)
  have two : ∀ w : Q, (2 * w).re = 2 * w.re := by
    intro w; rw [two_mul, two_mul]; simp
  unfold V2
  rw [← hM, ← hW, Quaternion.re_add, Quaternion.re_neg, two, Quaternion.coe_mul_eq_smul,
    Quaternion.re_smul, smul_eq_mul, ← hns, ← hnt]
  have := mul_le_mul_of_nonneg_left re1 (add_nonneg (n0 (src f)) (n0 (tgt f)))
  rw [← hns, ← hnt] at this
  linarith

include hm in
/-- The mean plaquette, from the flow of the edge `e` with one (`z = false`) or two spins. -/
theorem mean_of_flow {β : ℝ} (hβ : 0 ≤ β) {e : E} (he : src e ≠ tgt e) (z : Bool) {C : ℝ}
    (hC : 0 ≤ C)
    (hsum : ∀ (a : Q), UnitIm a → ∀ q : I → G, -∑ f, (V2 src tgt m hm e a z f q).re ≤ C) :
    (∫ q, (V src tgt m e q).re * Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I) /
        (∫ q, Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I)
      ≤ Real.sqrt (β * C / (3 * (if z then 2 else 1 : ℝ) ^ 2 + β * C)) := by
  set M : G := ⟨m e, by simpa using hm e⟩ with hM
  have cr : ∀ {h : (I → G) → Q}, Continuous h → Continuous (fun q => (h q).re) :=
    fun hh => cont_re.comp hh
  refine mean_bound (μI I) mu_ne
    (fun d => flow (src e) (tgt e) M (axis d) (unitIm_axis d) z)
    (fun d => isFlow _ _ _ _ _ he z)
    (fun q => (V src tgt m e q).re) (fun q => β * ∑ f, (V src tgt m f q).re)
    (fun d q => (V1 src tgt m hm e (axis d) z e q).re)
    (fun d q => (V2 src tgt m hm e (axis d) z e q).re)
    (fun d q => β * ∑ f, (V1 src tgt m hm e (axis d) z f q).re)
    (fun d q => β * ∑ f, (V2 src tgt m hm e (axis d) z f q).re)
    (cr (cont_V src tgt m e))
    (continuous_const.mul (continuous_finset_sum _ fun f _ => cr (cont_V src tgt m f)))
    (fun d => cr (cont_V1 src tgt m hm e _ z e))
    (fun d => cr (cont_V2 src tgt m hm e _ z e))
    (fun d => continuous_const.mul
      (continuous_finset_sum _ fun f _ => cr (cont_V1 src tgt m hm e _ z f)))
    (fun d => continuous_const.mul
      (continuous_finset_sum _ fun f _ => cr (cont_V2 src tgt m hm e _ z f)))
    (fun d q => hasDerivAt_re (deriv_V src tgt m hm he (unitIm_axis d) z e q))
    (fun d q => hasDerivAt_re (deriv_V1 src tgt m hm he (unitIm_axis d) z e q))
    (fun d q => (HasDerivAt.fun_sum fun f _ =>
      hasDerivAt_re (deriv_V src tgt m hm he (unitIm_axis d) z f q)).const_mul β)
    (fun d q => (HasDerivAt.fun_sum fun f _ =>
      hasDerivAt_re (deriv_V1 src tgt m hm he (unitIm_axis d) z f q)).const_mul β)
    (k := if z then 2 else 1) (L := β * C) (by split_ifs <;> norm_num) (mul_nonneg hβ hC)
    ?_ ?_ ?_
  · intro d q
    show (V2 src tgt m hm e (axis d) z e q).re = _
    rw [(self_edge src tgt m hm he (unitIm_axis d) z q).2, neg_mul, Quaternion.re_neg,
      Quaternion.coe_mul_eq_smul, Quaternion.re_smul, smul_eq_mul, neg_mul]
  · intro q
    have h : ∀ d, (V1 src tgt m hm e (axis d) z e q).re
        = (if z then 2 else 1 : ℝ) * (V src tgt m e q * axis d).re := by
      intro d
      rw [(self_edge src tgt m hm he (unitIm_axis d) z q).1, Quaternion.coe_mul_eq_smul,
        Quaternion.re_smul, smul_eq_mul]
    simp only [h, mul_pow]
    rw [← Finset.mul_sum, sum_axis_sq (norm_V src tgt m hm e q)]
  · intro d q
    show -(β * ∑ f, (V2 src tgt m hm e (axis d) z f q).re) ≤ β * C
    rw [← mul_neg]
    exact mul_le_mul_of_nonneg_left (hsum _ (unitIm_axis d) q) hβ

/-- Counting: the edge `e` plus the other edges of the star of `x`. -/
lemma sum_star {x : I} {e : E} (he : e ∈ star' src tgt x)
    (hdeg : (star' src tgt x).card ≤ 6) :
    ∑ f ∈ univ.erase e, (if f ∈ star' src tgt x then (1 : ℝ) else 0) ≤ 5 := by
  rw [Finset.sum_boole]
  have e1 : (univ.erase e).filter (fun f => f ∈ star' src tgt x) = (star' src tgt x).erase e := by
    ext f; simp [and_comm]
  rw [e1, Finset.card_erase_of_mem he]
  have : (star' src tgt x).card - 1 ≤ 5 := by omega
  exact_mod_cast this

include hm in
/-- **Mean plaquette, one spin moving**: `E[Re V_e] ≤ √(6β/(6β+3))`. -/
theorem mean_plaquette_one {β : ℝ} (hβ : 0 ≤ β) (hdeg : ∀ x, (star' src tgt x).card ≤ 6)
    {e : E} (he : src e ≠ tgt e) :
    (∫ q, (V src tgt m e q).re * Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I) /
        (∫ q, Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I)
      ≤ Real.sqrt (6 * β / (6 * β + 3)) := by
  have h := mean_of_flow src tgt m hm hβ he false (C := 6) (by norm_num) (fun a ha q => ?_)
  · refine h.trans_eq ?_
    congr 1
    norm_num
    ring
  rw [← Finset.sum_neg_distrib, ← Finset.add_sum_erase _ _ (mem_univ e)]
  have h0 : -(V2 src tgt m hm e a false e q).re ≤ 1 := by
    rw [(self_edge src tgt m hm he ha false q).2]
    simpa using (le_abs_self _).trans ((abs_re_le _).trans (norm_V src tgt m hm e q).le)
  have h1 : ∑ f ∈ univ.erase e, -(V2 src tgt m hm e a false f q).re ≤ 5 := by
    refine le_trans (Finset.sum_le_sum fun f _ => ?_)
      (sum_star src tgt (x := tgt e) (e := e) (by simp [star']) (hdeg _))
    by_cases hf : src f = tgt f
    · rw [self_loop src tgt m hm he hf ha false q, neg_zero]
      split_ifs <;> norm_num
    refine (V2_le src tgt m hm e ha false f q).trans ?_
    have n : ∀ x, nn (src e) (tgt e) false x = if x = tgt e then 1 else 0 := by
      intro x; simp [nn]
    rw [n, n]
    have m1 : f ∈ star' src tgt (tgt e) ↔ src f = tgt e ∨ tgt f = tgt e := by simp [star']
    by_cases h1 : src f = tgt e
    · have h2 : tgt f ≠ tgt e := fun h => hf (h1.trans h.symm)
      rw [if_pos h1, if_neg h2, if_pos (m1.2 (Or.inl h1))]; norm_num
    by_cases h2 : tgt f = tgt e
    · rw [if_neg h1, if_pos h2, if_pos (m1.2 (Or.inr h2))]; norm_num
    · rw [if_neg h1, if_neg h2, if_neg (fun h => (m1.1 h).elim h1 h2)]; norm_num
  linarith

include hm in
/-- **Mean plaquette, two spins moving**: `E[Re V_e] ≤ √(7β/(7β+6))`, when no other plaquette
contains both spins of `e`. -/
theorem mean_plaquette_two {β : ℝ} (hβ : 0 ≤ β) (hdeg : ∀ x, (star' src tgt x).card ≤ 6)
    {e : E} (he : src e ≠ tgt e)
    (hpar : ∀ f, f ≠ e → ¬((src f = src e ∧ tgt f = tgt e) ∨ (src f = tgt e ∧ tgt f = src e))) :
    (∫ q, (V src tgt m e q).re * Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I) /
        (∫ q, Real.exp (β * ∑ f, (V src tgt m f q).re) ∂μI I)
      ≤ Real.sqrt (7 * β / (7 * β + 6)) := by
  have h := mean_of_flow src tgt m hm hβ he true (C := 14) (by norm_num) (fun a ha q => ?_)
  · refine h.trans_eq ?_
    congr 1
    norm_num
    rw [show β * 14 = 2 * (7 * β) by ring, show (12 : ℝ) + 2 * (7 * β) = 2 * (7 * β + 6) by ring,
      mul_div_mul_left _ _ (two_ne_zero)]
  rw [← Finset.sum_neg_distrib, ← Finset.add_sum_erase _ _ (mem_univ e)]
  have h0 : -(V2 src tgt m hm e a true e q).re ≤ 4 := by
    rw [(self_edge src tgt m hm he ha true q).2]
    have r : -(V src tgt m e q).re ≤ 1 :=
      (neg_le_abs _).trans ((abs_re_le _).trans (norm_V src tgt m hm e q).le)
    rw [neg_mul, Quaternion.re_neg, neg_neg, Quaternion.coe_mul_eq_smul, Quaternion.re_smul,
      smul_eq_mul, if_pos rfl]
    have r' : (V src tgt m e q).re ≤ 1 :=
      (le_abs_self _).trans ((abs_re_le _).trans (norm_V src tgt m hm e q).le)
    linarith
  have h1 : ∑ f ∈ univ.erase e, -(V2 src tgt m hm e a true f q).re ≤ 10 := by
    have s1 := sum_star src tgt (x := src e) (e := e) (by simp [star']) (hdeg _)
    have s2 := sum_star src tgt (x := tgt e) (e := e) (by simp [star']) (hdeg _)
    have s := add_le_add s1 s2
    rw [← Finset.sum_add_distrib] at s
    refine le_trans (Finset.sum_le_sum fun f hf' => ?_) (s.trans_eq (by norm_num))
    have hfe : f ≠ e := (Finset.mem_erase.1 hf').1
    by_cases hf : src f = tgt f
    · rw [self_loop src tgt m hm he hf ha true q, neg_zero]
      exact add_nonneg (by split_ifs <;> norm_num) (by split_ifs <;> norm_num)
    refine (V2_le src tgt m hm e ha true f q).trans ?_
    have n : ∀ x, nn (src e) (tgt e) true x
        = (if x = src e then 1 else 0) + (if x = tgt e then 1 else 0) := by
      intro x
      unfold nn
      by_cases h1 : x = tgt e
      · have h2 : x ≠ src e := fun h => he (h.symm.trans h1)
        simp [h1, he.symm]
      · simp [h1]
    have m1 : ∀ y, f ∈ star' src tgt y ↔ src f = y ∨ tgt f = y := by intro y; simp [star']
    have p := hpar f hfe
    simp only [n, m1]
    have he' := he.symm
    by_cases a1 : src f = src e <;> by_cases a2 : src f = tgt e <;>
      by_cases a3 : tgt f = src e <;> by_cases a4 : tgt f = tgt e <;>
      simp_all <;> norm_num
  linarith

/-- **Ring theorem, one spin moving** (no restriction on multiple plaquettes). -/
theorem ring_one {β : ℝ} (hβ : 0 ≤ β) (hm : ∀ e, ‖m e‖ = 1)
    (hdeg : ∀ x, (star' src tgt x).card ≤ 6) (hloop : ∀ e, φ e ≠ 0 → src e ≠ tgt e)
    {X : Q} (hX : UnitIm X) :
    -deriv (deriv (fun Θ => Real.log (Zr src tgt m φ β X Θ))) 0 ≤
      β * Real.sqrt (6 * β / (6 * β + 3)) * ∑ e, φ e ^ 2 := by
  refine (curvature_le_mean src tgt m φ β hX).trans ?_
  rw [mul_assoc, Finset.mul_sum univ _ (Real.sqrt _)]
  refine mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun e _ => ?_) hβ
  by_cases h : φ e = 0
  · simp [h]
  rw [mul_comm (Real.sqrt _)]
  exact mul_le_mul_of_nonneg_left (mean_plaquette_one src tgt m hm hβ hdeg (hloop e h))
    (sq_nonneg _)

/-- **Ring theorem, two spins moving**: the constant of the article. The plaquettes carrying flux
join two distinct spins that no other plaquette joins. -/
theorem ring_two {β : ℝ} (hβ : 0 ≤ β) (hm : ∀ e, ‖m e‖ = 1)
    (hdeg : ∀ x, (star' src tgt x).card ≤ 6) (hloop : ∀ e, φ e ≠ 0 → src e ≠ tgt e)
    (hpar : ∀ e, φ e ≠ 0 → ∀ f, f ≠ e →
      ¬((src f = src e ∧ tgt f = tgt e) ∨ (src f = tgt e ∧ tgt f = src e)))
    {X : Q} (hX : UnitIm X) :
    -deriv (deriv (fun Θ => Real.log (Zr src tgt m φ β X Θ))) 0 ≤
      β * Real.sqrt (7 * β / (7 * β + 6)) * ∑ e, φ e ^ 2 := by
  refine (curvature_le_mean src tgt m φ β hX).trans ?_
  rw [mul_assoc, Finset.mul_sum univ _ (Real.sqrt _)]
  refine mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun e _ => ?_) hβ
  by_cases h : φ e = 0
  · simp [h]
  rw [mul_comm (Real.sqrt _)]
  exact mul_le_mul_of_nonneg_left
    (mean_plaquette_two src tgt m hm hβ hdeg (hloop e h) (hpar e h)) (sq_nonneg _)

/-- The constants are strictly below the classical value. -/
theorem sqrt_seven_lt {β : ℝ} (hβ : 0 < β) :
    Real.sqrt (7 * β / (7 * β + 6)) < 1 - 3 / (7 * β + 6) := by
  have d : 0 < 7 * β + 6 := by linarith
  have e : 1 - 3 / (7 * β + 6) = (7 * β + 3) / (7 * β + 6) := by field_simp; ring
  rw [e, Real.sqrt_lt' (div_pos (by linarith) d), div_pow,
    div_lt_div_iff₀ d (pow_pos d 2)]
  nlinarith

end Ring

#print axioms ring_one
#print axioms ring_two
#print axioms mean_plaquette_one
#print axioms mean_plaquette_two
#print axioms sqrt_seven_lt

end YM.Ring
