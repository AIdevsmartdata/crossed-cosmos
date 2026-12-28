import WeakSpatialGap.Mixing
import WeakSpatialGap.Statement

/-!
# Gap, file 5: SU(2) and the torus as an instance of `Model`
-/

set_option linter.unusedSectionVars false

open MeasureTheory Filter Topology WeakSpatial
open scoped BigOperators

noncomputable section
namespace UniformGapTorus

instance : SecondCountableTopology (Matrix (Fin 2) (Fin 2) ℂ) :=
  inferInstanceAs (SecondCountableTopology (Fin 2 → Fin 2 → ℂ))
instance : SecondCountableTopology SU2 := TopologicalSpace.Subtype.secondCountableTopology _

instance haar_isHaar : haar.IsHaarMeasure := by unfold haar; infer_instance

instance haar_isProbability : IsProbabilityMeasure haar := by
  constructor
  simpa [haar] using
    (Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts SU2)))

instance haar_right : haar.IsMulRightInvariant := by
  constructor
  intro g
  have : IsProbabilityMeasure (haar.map (· * g)) :=
    (Measure.isProbabilityMeasure_map_iff (measurable_mul_const g).aemeasurable).2 inferInstance
  exact Measure.isHaarMeasure_eq_of_isProbabilityMeasure (haar.map (· * g)) haar

/-! ### Half the trace -/

theorem halfTrace_cont : Continuous halfTrace := by
  unfold halfTrace
  exact (Complex.continuous_re.comp (Continuous.matrix_trace continuous_subtype_val)).div_const 2

theorem halfTrace_mul_comm (g h : SU2) : halfTrace (g * h) = halfTrace (h * g) := by
  unfold halfTrace
  rw [Submonoid.coe_mul, Submonoid.coe_mul, Matrix.trace_mul_comm]

theorem coe_inv_SU2 (g : SU2) :
    ((g⁻¹ : SU2) : Matrix (Fin 2) (Fin 2) ℂ) = star (g : Matrix (Fin 2) (Fin 2) ℂ) := rfl

theorem halfTrace_inv (g : SU2) : halfTrace g⁻¹ = halfTrace g := by
  unfold halfTrace
  rw [coe_inv_SU2, Matrix.star_eq_conjTranspose, Matrix.trace_conjTranspose]
  simp

theorem abs_halfTrace_le (g : SU2) : |halfTrace g| ≤ 1 := by
  have h := fun i => entry_norm_bound_of_unitary (Matrix.mem_specialUnitaryGroup_iff.1 g.2).1 i i
  unfold halfTrace
  rw [Matrix.trace_fin_two, Complex.add_re, abs_div, abs_two, div_le_one (by norm_num)]
  refine (abs_add_le _ _).trans ?_
  have h0 := (Complex.abs_re_le_norm _).trans (h 0)
  have h1 := (Complex.abs_re_le_norm _).trans (h 1)
  linarith

/-! ### The motion of one link -/

/-- The mass of `exp (β ½ tr)`. -/
def mass (β : ℝ) : ℝ := ∫ g, Real.exp (β * halfTrace g) ∂haar

theorem weight_cont (β : ℝ) : Continuous fun g => Real.exp (β * halfTrace g) :=
  Real.continuous_exp.comp (continuous_const.mul halfTrace_cont)

theorem mass_pos (β : ℝ) : 0 < mass β :=
  integral_pos_of_cont haar (weight_cont β) fun _ => Real.exp_pos _

theorem weight_bounds {β : ℝ} (hβ : 0 ≤ β) (g : SU2) :
    Real.exp (-β) ≤ Real.exp (β * halfTrace g) ∧ Real.exp (β * halfTrace g) ≤ Real.exp β := by
  have h := abs_le.1 (abs_halfTrace_le g)
  constructor <;> refine Real.exp_le_exp.2 ?_ <;> nlinarith

theorem mass_bounds {β : ℝ} (hβ : 0 ≤ β) : Real.exp (-β) ≤ mass β ∧ mass β ≤ Real.exp β := by
  have i := integrable_cont haar (weight_cont β)
  constructor
  · have := integral_mono (integrable_const (Real.exp (-β))) i fun g => (weight_bounds hβ g).1
    simpa [mass] using this
  · have := integral_mono i (integrable_const (Real.exp β)) fun g => (weight_bounds hβ g).2
    simpa [mass] using this

/-- The transition density of one link. -/
def linkKernel (β : ℝ) (g h : SU2) : ℝ := Real.exp (β * halfTrace (g * h⁻¹)) / mass β

theorem linkKernel_cont (β : ℝ) : Continuous (Function.uncurry (linkKernel β)) :=
  ((weight_cont β).comp (continuous_fst.mul continuous_snd.inv)).div_const _

theorem linkKernel_symm (β : ℝ) (g h : SU2) : linkKernel β g h = linkKernel β h g := by
  unfold linkKernel
  rw [← halfTrace_inv (g * h⁻¹), mul_inv_rev, inv_inv]

theorem linkKernel_mass (β : ℝ) (g : SU2) : ∫ h, linkKernel β g h ∂haar = 1 := by
  have e : ∀ h, linkKernel β g h = Real.exp (β * halfTrace (g⁻¹ * h)) / mass β := fun h => by
    rw [linkKernel_symm, linkKernel, halfTrace_mul_comm]
  simp only [e]
  rw [integral_div, integral_mul_left_eq_self (μ := haar) (fun h => Real.exp (β * halfTrace h)) g⁻¹]
  exact div_self (mass_pos β).ne'

theorem linkKernel_lower {β : ℝ} (hβ : 0 ≤ β) (g h : SU2) :
    Real.exp (-(2 * β)) ≤ linkKernel β g h := by
  unfold linkKernel
  rw [le_div_iff₀ (mass_pos β)]
  calc Real.exp (-(2 * β)) * mass β ≤ Real.exp (-(2 * β)) * Real.exp β :=
        mul_le_mul_of_nonneg_left (mass_bounds hβ).2 (Real.exp_pos _).le
    _ = Real.exp (-β) := by rw [← Real.exp_add]; congr 1; ring
    _ ≤ _ := (weight_bounds hβ _).1

theorem linkKernel_upper {β : ℝ} (hβ : 0 ≤ β) (g h : SU2) :
    linkKernel β g h ≤ Real.exp (2 * β) := by
  unfold linkKernel
  rw [div_le_iff₀ (mass_pos β)]
  calc Real.exp (β * halfTrace (g * h⁻¹)) ≤ Real.exp β := (weight_bounds hβ _).2
    _ = Real.exp (2 * β) * Real.exp (-β) := by rw [← Real.exp_add]; congr 1; ring
    _ ≤ _ := mul_le_mul_of_nonneg_left (mass_bounds hβ).1 (Real.exp_pos _).le

theorem linkKernel_sub_one {β : ℝ} (hβ : 0 ≤ β) (g h : SU2) :
    |linkKernel β g h - 1| ≤ Real.exp (2 * β) := by
  have h1 := linkKernel_lower hβ g h
  have h2 := linkKernel_upper hβ g h
  have h3 : 1 ≤ Real.exp (2 * β) := Real.one_le_exp (by linarith)
  have h4 := Real.exp_pos (-(2 * β))
  rw [abs_le]; constructor <;> linarith

/-- An explicit mixing time. -/
def blockLength (β : ℝ) : ℕ := ⌈Real.exp (2 * β) * (2 * β + 6)⌉₊ + 1

theorem one_le_blockLength (β : ℝ) : 1 ≤ blockLength β := Nat.le_add_left _ _

theorem blockLength_le {β : ℝ} (hβ : 0 ≤ β) :
    (blockLength β : ℝ) ≤ Real.exp (2 * β) * (2 * (β + 4)) := by
  have h3 : 1 ≤ Real.exp (2 * β) := Real.one_le_exp (by linarith)
  have := (Nat.ceil_lt_add_one (a := Real.exp (2 * β) * (2 * β + 6)) (by positivity)).le
  unfold blockLength
  push_cast
  linarith

theorem link_mixing {β : ℝ} (hβ : 0 ≤ β) (g h : SU2) :
    |iter haar (linkKernel β) (blockLength β - 1) g h - 1| ≤ 1 / 360 := by
  refine iter_mixing haar (linkKernel_cont β) (linkKernel_symm β) (linkKernel_mass β)
    (c := Real.exp (-(2 * β))) (M := Real.exp (2 * β)) (linkKernel_lower hβ) ?_ (Real.exp_pos _)
    (linkKernel_sub_one hβ) (by norm_num) ?_ g h
  · exact Real.exp_le_one_iff.2 (by linarith)
  · have h6 : Real.log 360 ≤ 6 := by
      rw [Real.log_le_iff_le_exp (by norm_num)]
      have h1 : (2.7 : ℝ) ≤ Real.exp 1 := by have := Real.exp_one_gt_d9; linarith
      calc (360 : ℝ) ≤ 2.7 ^ 6 := by norm_num
        _ ≤ Real.exp 1 ^ 6 := pow_le_pow_left₀ (by norm_num) h1 6
        _ = Real.exp 6 := by rw [← Real.exp_nat_mul]; norm_num
    rw [div_div_eq_mul_div, div_one, Real.log_mul (Real.exp_pos _).ne' (by norm_num), Real.log_exp]
    have e : blockLength β - 1 = ⌈Real.exp (2 * β) * (2 * β + 6)⌉₊ := rfl
    rw [e]
    have h2 := Nat.le_ceil (Real.exp (2 * β) * (2 * β + 6))
    have h4 := mul_le_mul_of_nonneg_left h2 (Real.exp_pos (-(2 * β))).le
    rw [← mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, one_mul] at h4
    linarith

/-! ### The torus -/

/-- The four links around a plaquette. -/
def boundary {L₁ L₂ : ℕ} (v : Site L₁ L₂) : Finset (Link L₁ L₂) :=
  {(v, 0), (shift v 0, 1), (shift v 1, 0), (v, 1)}

theorem card_boundary {L₁ L₂ : ℕ} (v : Site L₁ L₂) : (boundary v).card ≤ 4 := Finset.card_le_four

theorem next_injective {n : ℕ} : Function.Injective (next (n := n)) := by
  intro x y h
  have h1 : (x.val + 1) % n = (y.val + 1) % n := congrArg Fin.val h
  have hx := x.isLt
  have hy := y.isLt
  ext
  rcases Nat.lt_or_ge (x.val + 1) n with hx1 | hx1 <;>
    rcases Nat.lt_or_ge (y.val + 1) n with hy1 | hy1
  · rw [Nat.mod_eq_of_lt hx1, Nat.mod_eq_of_lt hy1] at h1; omega
  · have : y.val + 1 = n := by omega
    rw [this, Nat.mod_self, Nat.mod_eq_of_lt hx1] at h1; omega
  · have : x.val + 1 = n := by omega
    rw [this, Nat.mod_self, Nat.mod_eq_of_lt hy1] at h1; omega
  · omega

theorem shift_injective {L₁ L₂ : ℕ} (i : Fin 2) :
    Function.Injective fun v : Site L₁ L₂ => shift v i := by
  intro v w h
  unfold shift at h
  by_cases hi : i = 0
  · simp only [hi, ite_true, Prod.mk.injEq] at h
    exact Prod.ext (next_injective h.1) h.2
  · simp only [hi, ite_false, Prod.mk.injEq] at h
    exact Prod.ext h.1 (next_injective h.2)

/-- Each link lies on at most two plaquettes. -/
theorem card_faces {L₁ L₂ : ℕ} (e : Link L₁ L₂) :
    (Finset.univ.filter fun v : Site L₁ L₂ => e ∈ boundary v).card ≤ 2 := by
  obtain ⟨w, i⟩ := e
  have key : ∀ j : Fin 2, (Finset.univ.filter fun v : Site L₁ L₂ => v = w ∨ shift v j = w).card ≤ 2 := by
    intro j
    rw [Finset.filter_or]
    refine (Finset.card_union_le _ _).trans ?_
    have h1 : (Finset.univ.filter fun v : Site L₁ L₂ => v = w).card ≤ 1 :=
      Finset.card_le_one.2 fun a ha b hb => by
        rw [(Finset.mem_filter.1 ha).2, (Finset.mem_filter.1 hb).2]
    have h2 : (Finset.univ.filter fun v : Site L₁ L₂ => shift v j = w).card ≤ 1 :=
      Finset.card_le_one.2 fun a ha b hb =>
        shift_injective j ((Finset.mem_filter.1 ha).2.trans (Finset.mem_filter.1 hb).2.symm)
    omega
  fin_cases i
  · refine (Finset.card_le_card fun v hv => ?_).trans (key 1)
    simp only [boundary, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert,
      Finset.mem_singleton, Prod.mk.injEq] at hv ⊢
    simp at hv
    rcases hv with h | h
    · exact Or.inl h.symm
    · exact Or.inr h.symm
  · refine (Finset.card_le_card fun v hv => ?_).trans (key 0)
    simp only [boundary, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert,
      Finset.mem_singleton, Prod.mk.injEq] at hv ⊢
    simp at hv
    rcases hv with h | h
    · exact Or.inr h.symm
    · exact Or.inl h.symm

/-- The lattice theory in temporal gauge, as a `Model`. -/
def torus (β b : ℝ) (L₁ L₂ : ℕ) : Model SU2 haar (Link L₁ L₂) (Site L₁ L₂) where
  q := linkKernel β
  q_cont := linkKernel_cont β
  q_pos := fun _ _ => div_pos (Real.exp_pos _) (mass_pos β)
  q_symm := linkKernel_symm β
  q_mass := linkKernel_mass β
  supp := boundary
  x := fun v U => halfTrace (plaquette U v)
  x_cont := fun v => halfTrace_cont.comp (by unfold plaquette; fun_prop)
  x_local := fun v U V h => by
    unfold plaquette
    rw [h (v, 0) (by simp [boundary]), h (shift v 0, 1) (by simp [boundary]),
      h (shift v 1, 0) (by simp [boundary]), h (v, 1) (by simp [boundary])]
  x_bound := fun _ _ => abs_halfTrace_le _
  b := b

theorem temporalKernel_eq (β b : ℝ) (L₁ L₂ : ℕ) (U V : Field L₁ L₂) :
    temporalKernel β b L₁ L₂ U V =
      mass β ^ Fintype.card (Link L₁ L₂) * (torus β b L₁ L₂).step U V := by
  have h : Real.exp (β * ∑ e, halfTrace (U e * (V e)⁻¹)) =
      mass β ^ Fintype.card (Link L₁ L₂) * ∏ e, linkKernel β (U e) (V e) := by
    unfold linkKernel
    rw [Finset.prod_div_distrib, Finset.prod_const, Finset.card_univ, Finset.mul_sum, Real.exp_sum]
    field_simp [(mass_pos β).ne']
  unfold temporalKernel Model.step
  rw [h]
  change _ = mass β ^ Fintype.card (Link L₁ L₂) * (Real.exp (b / 2 * spatialSum U) *
    (∏ e, linkKernel β (U e) (V e)) * Real.exp (b / 2 * spatialSum V))
  ring

end UniformGapTorus

namespace WeakSpatial.Model
universe u v w
variable {X : Type u} [TopologicalSpace X] [MeasurableSpace X] {μ : Measure X}
  {E : Type v} {F : Type w} [Fintype E] [Fintype F] (M : Model X μ E F)

theorem action_cont : Continuous M.action := continuous_finsetSum _ fun p _ => M.x_cont p

theorem step_cont : Continuous (Function.uncurry M.step) := by
  have h := M.action_cont
  have hq : Continuous fun p : (E → X) × (E → X) => ∏ e, M.q (p.1 e) (p.2 e) :=
    continuous_finsetProd _ fun e _ => M.q_cont.comp (g := Function.uncurry M.q)
      (f := fun p : (E → X) × (E → X) => (p.1 e, p.2 e)) (((continuous_apply e).comp continuous_fst).prodMk ((continuous_apply e).comp continuous_snd))
  exact ((Real.continuous_exp.comp (continuous_const.mul (h.comp continuous_fst))).mul hq).mul
    (Real.continuous_exp.comp (continuous_const.mul (h.comp continuous_snd)))

theorem step_pos (U V : E → X) : 0 < M.step U V :=
  mul_pos (mul_pos (Real.exp_pos _) (Finset.prod_pos fun _ _ => M.q_pos _ _)) (Real.exp_pos _)

theorem step_symm (U V : E → X) : M.step U V = M.step V U := by
  unfold step
  simp only [fun e => M.q_symm (U e) (V e)]
  ring

end WeakSpatial.Model
