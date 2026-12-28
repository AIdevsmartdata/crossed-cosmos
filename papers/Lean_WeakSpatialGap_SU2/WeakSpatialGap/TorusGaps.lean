import WeakSpatialGap.SU2Torus
import WeakSpatialGap.GaugeAverage

/-!
# Gap, file 7: the two gaps on the torus, from the exchange inequality of the temporal kernel

The exchange inequality is still an explicit hypothesis in this file.
-/

set_option linter.unusedSectionVars false

open MeasureTheory Filter Topology WeakSpatial
open scoped BigOperators

noncomputable section
namespace UniformGapTorus

instance (L₁ L₂ : ℕ) : IsProbabilityMeasure (fieldMeasure L₁ L₂) := by
  unfold fieldMeasure; infer_instance

/-! ### Gauge transformations -/

section
variable {L₁ L₂ : ℕ}

/-- The gauge transformation `V_e ↦ h(e₋) V_e h(e₊)⁻¹`. -/
def gauge (h : Site L₁ L₂ → SU2) (V : Field L₁ L₂) : Field L₁ L₂ :=
  fun e => h e.1 * V e * (h (shift e.1 e.2))⁻¹

/-- Its inverse. -/
def gauge' (h : Site L₁ L₂ → SU2) (V : Field L₁ L₂) : Field L₁ L₂ :=
  fun e => (h e.1)⁻¹ * V e * h (shift e.1 e.2)

theorem gauge_cont : Continuous (Function.uncurry (gauge (L₁ := L₁) (L₂ := L₂))) := by
  refine continuous_pi fun e => ?_
  simp only [Function.uncurry, gauge]
  fun_prop

theorem gauge'_cont : Continuous (Function.uncurry (gauge' (L₁ := L₁) (L₂ := L₂))) := by
  refine continuous_pi fun e => ?_
  simp only [Function.uncurry, gauge']
  fun_prop

theorem gauge_gauge' (h : Site L₁ L₂ → SU2) (V : Field L₁ L₂) : gauge h (gauge' h V) = V := by
  funext e; simp [gauge, gauge', mul_assoc]

theorem gauge'_gauge (h : Site L₁ L₂ → SU2) (V : Field L₁ L₂) : gauge' h (gauge h V) = V := by
  funext e; simp [gauge, gauge', mul_assoc]

theorem gauge_map (h : Site L₁ L₂ → SU2) :
    Measure.map (gauge h) (fieldMeasure L₁ L₂) = fieldMeasure L₁ L₂ := by
  refine (measurePreserving_pi (fun _ : Link L₁ L₂ => haar) (fun _ => haar)
    (f := fun e g => h e.1 * g * (h (shift e.1 e.2))⁻¹) fun e => ?_).map_eq
  exact (measurePreserving_mul_right haar (h (shift e.1 e.2))⁻¹).comp
    (measurePreserving_mul_left haar (h e.1))

theorem shift_comm (v : Site L₁ L₂) : shift (shift v 1) 0 = shift (shift v 0) 1 := by
  simp [shift]

theorem halfTrace_conj (a g : SU2) : halfTrace (a * g * a⁻¹) = halfTrace g := by
  rw [halfTrace_mul_comm, inv_mul_cancel_left]

theorem plaquette_gauge (h : Site L₁ L₂ → SU2) (V : Field L₁ L₂) (v : Site L₁ L₂) :
    plaquette (gauge h V) v = h v * plaquette V v * (h v)⁻¹ := by
  simp only [plaquette, gauge, shift_comm]
  group

theorem spatialSum_gauge (h : Site L₁ L₂ → SU2) (V : Field L₁ L₂) :
    spatialSum (gauge h V) = spatialSum V := by
  simp only [spatialSum, plaquette_gauge, halfTrace_conj]

theorem link_gauge (h : Site L₁ L₂ → SU2) (U V : Field L₁ L₂) (e : Link L₁ L₂) :
    halfTrace (gauge h U e * (gauge h V e)⁻¹) = halfTrace (U e * (V e)⁻¹) := by
  rw [← halfTrace_conj (h e.1) (U e * (V e)⁻¹)]
  congr 1
  simp only [gauge]
  group

theorem temporalKernel_gauge (β b : ℝ) (h : Site L₁ L₂ → SU2) (U V : Field L₁ L₂) :
    temporalKernel β b L₁ L₂ (gauge h U) (gauge h V) = temporalKernel β b L₁ L₂ U V := by
  simp only [temporalKernel, spatialSum_gauge, link_gauge]

/-- The kernel of the lattice is the average of the temporal kernel over the gauge group. -/
theorem wilsonKernel_eq (β b : ℝ) (U V : Field L₁ L₂) :
    wilsonKernel β b L₁ L₂ U V =
      ∫ h : Site L₁ L₂ → SU2, temporalKernel β b L₁ L₂ U (gauge h V)
        ∂(Measure.pi fun _ => haar) := by
  simp only [temporalKernel, spatialSum_gauge]
  rw [integral_mul_const, integral_const_mul, wilsonKernel]
  congr 2
  refine integral_congr_ae (Eventually.of_forall fun h => ?_)
  simp only []
  congr 2
  refine Finset.sum_congr rfl fun e _ => ?_
  congr 1
  simp only [gauge]
  group

theorem temporalKernel_cont (β b : ℝ) :
    Continuous (Function.uncurry (temporalKernel β b L₁ L₂)) := by
  have := (torus β b L₁ L₂).step_cont.const_mul (mass β ^ Fintype.card (Link L₁ L₂))
  refine this.congr fun p => ?_
  exact (temporalKernel_eq β b L₁ L₂ p.1 p.2).symm

end

/-! ### The gaps -/

theorem temporalGap_of_crossRatio (β b : ℝ) (L₁ L₂ D : ℕ) (hD : 1 ≤ D) {C : ℝ} (hC : 0 ≤ C)
    (hX : CrossRatio (Measure.pi fun _ : Link L₁ L₂ => haar) (torus β b L₁ L₂).step D C) :
    Gap (temporalKernel β b L₁ L₂) (Real.log 2 / D) := by
  have h := hasGap_of_crossRatio (Measure.pi fun _ : Link L₁ L₂ => haar) (torus β b L₁ L₂).step
    (torus β b L₁ L₂).step_cont (torus β b L₁ L₂).step_pos (torus β b L₁ L₂).step_symm D hD C hC hX
  have h2 := h.const_mul (pow_pos (mass_pos β) (Fintype.card (Link L₁ L₂)))
  have e : (fun U V => mass β ^ Fintype.card (Link L₁ L₂) * (torus β b L₁ L₂).step U V) =
      temporalKernel β b L₁ L₂ := by
    funext U V; exact (temporalKernel_eq β b L₁ L₂ U V).symm
  rw [e] at h2
  exact h2

theorem wilsonGap_of_temporalGap (β b : ℝ) (L₁ L₂ : ℕ) {m : ℝ} (hm : 0 < m)
    (h : Gap (temporalKernel β b L₁ L₂) m) : Gap (wilsonKernel β b L₁ L₂) m := by
  have h2 := HasGap.average (fieldMeasure L₁ L₂)
    (Measure.pi fun _ : Site L₁ L₂ => haar) hm (temporalKernel_cont β b) h gauge gauge' gauge_cont
    gauge'_cont gauge_gauge' gauge'_gauge gauge_map (temporalKernel_gauge β b)
  have e : (fun U V => ∫ h : Site L₁ L₂ → SU2, temporalKernel β b L₁ L₂ U (gauge h V)
      ∂(Measure.pi fun _ => haar)) = wilsonKernel β b L₁ L₂ := by
    funext U V; exact (wilsonKernel_eq β b U V).symm
  rw [e] at h2
  exact h2

/-- The exchange inequality for the torus, as a statement: it is needed only when
`360 · D · |b| ≤ 1` for `D = blockLength β`. -/
def TorusExchange : Prop :=
  ∀ β : ℝ, 0 ≤ β → ∀ b : ℝ, 360 * (blockLength β * |b|) ≤ 1 → ∀ L₁ L₂ : ℕ,
    CrossRatio (Measure.pi fun _ : Link L₁ L₂ => haar) (torus β b L₁ L₂).step (blockLength β)
      (Fintype.card (Link L₁ L₂) + Fintype.card (Site L₁ L₂))

/-- **Statement 3, from the exchange inequality.** The bound on the sides of the torus is not used:
for a side 0 there is no link and the space of fields is one point. -/
theorem explicitGap_of_exchange (hA : TorusExchange) : ExplicitGap := by
  intro β hβ b hb L₁ L₂ _ _
  have hE := Real.exp_pos (-(2 * β))
  have hD1 := one_le_blockLength β
  have hDpos : (0 : ℝ) < blockLength β := by exact_mod_cast hD1
  have hD := blockLength_le hβ
  have hprod : Real.exp (2 * β) * Real.exp (-(2 * β)) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  have hsmall : 360 * (blockLength β * |b|) ≤ 1 := by
    have h1 : (blockLength β : ℝ) * |b| ≤
        Real.exp (2 * β) * (2 * (β + 4)) * (Real.exp (-(2 * β)) / (720 * (β + 4))) :=
      mul_le_mul hD hb (abs_nonneg _) (by positivity)
    have h2 : Real.exp (2 * β) * (2 * (β + 4)) * (Real.exp (-(2 * β)) / (720 * (β + 4))) =
        1 / 360 := by
      have h3 : β + 4 ≠ 0 := by positivity
      calc _ = (Real.exp (2 * β) * Real.exp (-(2 * β))) * (2 * (β + 4)) / (720 * (β + 4)) := by ring
        _ = _ := by rw [hprod]; field_simp; norm_num
    rw [h2] at h1
    linarith
  have hg := temporalGap_of_crossRatio β b L₁ L₂ (blockLength β) hD1 (by positivity)
    (hA β hβ b hsmall L₁ L₂)
  have hm : Real.log 2 * Real.exp (-(2 * β)) / (2 * (β + 4)) ≤ Real.log 2 / blockLength β := by
    have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
    rw [div_le_div_iff₀ (by positivity) hDpos]
    calc Real.log 2 * Real.exp (-(2 * β)) * blockLength β
        ≤ Real.log 2 * Real.exp (-(2 * β)) * (Real.exp (2 * β) * (2 * (β + 4))) :=
          mul_le_mul_of_nonneg_left hD (by positivity)
      _ = Real.log 2 * (Real.exp (2 * β) * Real.exp (-(2 * β))) * (2 * (β + 4)) := by ring
      _ = _ := by rw [hprod, mul_one]
  have hg' : Gap (temporalKernel β b L₁ L₂)
      (Real.log 2 * Real.exp (-(2 * β)) / (2 * (β + 4))) := HasGap.mono hm hg
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  exact ⟨hg', wilsonGap_of_temporalGap β b L₁ L₂ (by positivity) hg'⟩

theorem uniformGap_of_explicit (h : ExplicitGap) : UniformGap := fun β hβ =>
  ⟨Real.exp (-(2 * β)) / (720 * (β + 4)), by positivity,
    Real.log 2 * Real.exp (-(2 * β)) / (2 * (β + 4)),
    by have := Real.log_pos (one_lt_two); positivity,
    fun b hb L₁ L₂ h1 h2 => (h β hβ b hb L₁ L₂ h1 h2).1⟩

theorem uniformGapWilson_of_explicit (h : ExplicitGap) : UniformGapWilson := fun β hβ =>
  ⟨Real.exp (-(2 * β)) / (720 * (β + 4)), by positivity,
    Real.log 2 * Real.exp (-(2 * β)) / (2 * (β + 4)),
    by have := Real.log_pos (one_lt_two); positivity,
    fun b hb L₁ L₂ h1 h2 => (h β hβ b hb L₁ L₂ h1 h2).2⟩

/-- The exchange inequality for weakly coupled faces (in the universe of the torus), as a statement. -/
def ExchangeIneq : Prop := ∀ (X : Type) [TopologicalSpace X] [CompactSpace X] [T2Space X]
    [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ] (E F : Type) [Fintype E] [DecidableEq E] [Fintype F] [DecidableEq F]
    (M : Model X μ E F) (D : ℕ) (_ : 1 ≤ D) (r s : ℕ) (_ : ∀ p, (M.supp p).card ≤ r)
    (_ : ∀ e, (Finset.univ.filter fun p => e ∈ M.supp p).card ≤ s) (δ : ℝ)
    (_ : ∀ x y, |iter μ M.q (D - 1) x y - 1| ≤ δ) (_ : 8 * (3 * (r + 1) * (s + 1)) * δ ≤ 1)
    (_ : 8 * (3 * (r + 1) * (s + 1)) * (D * |M.b|) ≤ 1),
    CrossRatio (Measure.pi fun _ : E => μ) M.step D (Fintype.card E + Fintype.card F)

theorem torusExchange_of_exchangeIneq (hA : ExchangeIneq) : TorusExchange := by
  intro β hβ b hb L₁ L₂
  refine hA SU2 haar (Link L₁ L₂) (Site L₁ L₂) (torus β b L₁ L₂) (blockLength β)
    (one_le_blockLength β) 4 2 (fun p => card_boundary p) (fun e => ?_) (1 / 360)
    (link_mixing hβ) (by norm_num) ?_
  · convert card_faces e
    rfl
  · have e : (8 * (3 * (((4 : ℕ) : ℝ) + 1) * (((2 : ℕ) : ℝ) + 1)) : ℝ) = 360 := by norm_num
    rw [e]; exact hb

end UniformGapTorus
