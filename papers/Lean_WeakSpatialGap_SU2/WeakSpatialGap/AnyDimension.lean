import WeakSpatialGap.TorusGaps
import WeakSpatialGap.StatementAnyDimension

/-!
# Gap, file 9: every dimension
-/

set_option linter.unusedSectionVars false

open MeasureTheory Filter Topology WeakSpatial
open scoped BigOperators

noncomputable section
namespace UniformGapDim

open UniformGapTorus (SU2 haar halfTrace next linkKernel mass)

variable {n : ℕ} {L : Fin n → ℕ}

instance : IsProbabilityMeasure (fieldMeasure L) := by unfold fieldMeasure; infer_instance

/-! ### Mixing time -/

/-- An explicit mixing time. -/
def blockLength (n : ℕ) (β : ℝ) : ℕ := ⌈Real.exp (2 * β) * (2 * β + 2 * n + 5)⌉₊ + 1

theorem one_le_blockLength (n : ℕ) (β : ℝ) : 1 ≤ blockLength n β := Nat.le_add_left _ _

theorem blockLength_le (n : ℕ) {β : ℝ} (hβ : 0 ≤ β) :
    (blockLength n β : ℝ) ≤ Real.exp (2 * β) * (2 * β + 2 * n + 7) := by
  have h3 : 1 ≤ Real.exp (2 * β) := Real.one_le_exp (by linarith)
  have := (Nat.ceil_lt_add_one (a := Real.exp (2 * β) * (2 * β + 2 * n + 5)) (by positivity)).le
  unfold blockLength
  push_cast
  linarith

theorem link_mixing (n : ℕ) {β : ℝ} (hβ : 0 ≤ β) (g h : SU2) :
    |iter haar (linkKernel β) (blockLength n β - 1) g h - 1| ≤ 1 / (120 * (2 * n + 1)) := by
  refine iter_mixing haar (UniformGapTorus.linkKernel_cont β) (UniformGapTorus.linkKernel_symm β)
    (UniformGapTorus.linkKernel_mass β) (c := Real.exp (-(2 * β))) (M := Real.exp (2 * β))
    (UniformGapTorus.linkKernel_lower hβ) ?_ (Real.exp_pos _)
    (UniformGapTorus.linkKernel_sub_one hβ) (by positivity) ?_ g h
  · exact Real.exp_le_one_iff.2 (by linarith)
  · have h6 : Real.log (120 * (2 * n + 1)) ≤ 2 * n + 5 := by
      rw [Real.log_le_iff_le_exp (by positivity)]
      have h1 : (2.7 : ℝ) ≤ Real.exp 1 := by have := Real.exp_one_gt_d9; linarith
      have h5 : (120 : ℝ) ≤ Real.exp 5 := by
        calc (120 : ℝ) ≤ 2.7 ^ 5 := by norm_num
          _ ≤ Real.exp 1 ^ 5 := pow_le_pow_left₀ (by norm_num) h1 5
          _ = Real.exp 5 := by rw [← Real.exp_nat_mul]; norm_num
      calc (120 : ℝ) * (2 * n + 1) ≤ Real.exp 5 * Real.exp (2 * n) :=
            mul_le_mul h5 (Real.add_one_le_exp _) (by positivity) (Real.exp_pos _).le
        _ = Real.exp (2 * n + 5) := by rw [← Real.exp_add]; congr 1; ring
    rw [div_div_eq_mul_div, div_one, Real.log_mul (Real.exp_pos _).ne' (by positivity),
      Real.log_exp]
    have e : blockLength n β - 1 = ⌈Real.exp (2 * β) * (2 * β + 2 * n + 5)⌉₊ := rfl
    rw [e]
    have h2 := Nat.le_ceil (Real.exp (2 * β) * (2 * β + 2 * n + 5))
    have h4 := mul_le_mul_of_nonneg_left h2 (Real.exp_pos (-(2 * β))).le
    rw [← mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, one_mul] at h4
    linarith

/-! ### The box -/

/-- The four links around a plaquette. -/
def boundary (p : Site L × Plane n) : Finset (Link L) :=
  {(p.1, p.2.val.1), (shift p.1 p.2.val.1, p.2.val.2), (shift p.1 p.2.val.2, p.2.val.1),
    (p.1, p.2.val.2)}

theorem card_boundary (p : Site L × Plane n) : (boundary p).card ≤ 4 := Finset.card_le_four

theorem shift_injective (i : Fin n) : Function.Injective fun v : Site L => shift v i := by
  intro v w h
  funext j
  have hj := congrFun h j
  simp only [shift] at hj
  by_cases hij : j = i
  · subst hij
    rw [Function.update_self, Function.update_self] at hj
    exact UniformGapTorus.next_injective hj
  · rwa [Function.update_of_ne hij, Function.update_of_ne hij] at hj

/-- The two faces of the plane `{k, l}` through the link `(w, k)`: the origin is `w` (`true`) or
one step before `w` along `l` (`false`). -/
theorem face_cases (w : Site L) (k : Fin n) (p : Site L × Plane n) (h : (w, k) ∈ boundary p) :
    ∃ l, (p.1 = w ∨ shift p.1 l = w) ∧
      ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k)) := by
  simp only [boundary, Finset.mem_insert, Finset.mem_singleton, Prod.mk.injEq] at h
  rcases h with h | h | h | h
  · exact ⟨p.2.val.2, Or.inl h.1.symm, Or.inl ⟨h.2.symm, rfl⟩⟩
  · exact ⟨p.2.val.1, Or.inr h.1.symm, Or.inr ⟨rfl, h.2.symm⟩⟩
  · exact ⟨p.2.val.2, Or.inr h.1.symm, Or.inl ⟨h.2.symm, rfl⟩⟩
  · exact ⟨p.2.val.1, Or.inl h.1.symm, Or.inr ⟨rfl, h.2.symm⟩⟩

/-- Each link lies on at most `2 n` plaquettes (in fact `2 (n - 1)`). -/
theorem card_faces (e : Link L) :
    (Finset.univ.filter fun p : Site L × Plane n => e ∈ boundary p).card ≤ 2 * n := by
  classical
  obtain ⟨w, k⟩ := e
  -- a face through the link is recovered from `l` and from the choice of the origin
  have hsub : (Finset.univ.filter fun p : Site L × Plane n => (w, k) ∈ boundary p) ⊆
      (Finset.univ : Finset (Fin n)).biUnion fun l =>
        (Finset.univ.filter fun p : Site L × Plane n => p.1 = w ∧
          ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))) ∪
        (Finset.univ.filter fun p : Site L × Plane n => shift p.1 l = w ∧
          ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))) := by
    intro p hp
    obtain ⟨l, h1, h2⟩ := face_cases w k p (Finset.mem_filter.1 hp).2
    refine Finset.mem_biUnion.2 ⟨l, Finset.mem_univ _, Finset.mem_union.2 ?_⟩
    rcases h1 with h1 | h1
    · exact Or.inl (Finset.mem_filter.2 ⟨Finset.mem_univ _, h1, h2⟩)
    · exact Or.inr (Finset.mem_filter.2 ⟨Finset.mem_univ _, h1, h2⟩)
  have hplane : ∀ (l : Fin n) (p q : Plane n),
      ((p.val.1 = k ∧ p.val.2 = l) ∨ (p.val.1 = l ∧ p.val.2 = k)) →
      ((q.val.1 = k ∧ q.val.2 = l) ∨ (q.val.1 = l ∧ q.val.2 = k)) → p = q := by
    intro l p q hp hq
    have p1 := p.2
    have q1 := q.2
    refine Subtype.ext (Prod.ext ?_ ?_) <;>
      rcases hp with ⟨a, b⟩ | ⟨a, b⟩ <;> rcases hq with ⟨c, d⟩ | ⟨c, d⟩ <;>
      rw [a, b] at p1 <;> rw [c, d] at q1 <;> simp only [a, b, c, d] <;>
      first
        | rfl
        | exact absurd p1 (lt_asymm q1)
  refine (Finset.card_le_card hsub).trans (Finset.card_biUnion_le.trans ?_)
  have hl : ∀ l ∈ (Finset.univ : Finset (Fin n)),
      ((Finset.univ.filter fun p : Site L × Plane n => p.1 = w ∧
          ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))) ∪
        (Finset.univ.filter fun p : Site L × Plane n => shift p.1 l = w ∧
          ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k)))).card ≤ 2 := by
    intro l _
    refine (Finset.card_union_le _ _).trans ?_
    have a1 : (Finset.univ.filter fun p : Site L × Plane n => p.1 = w ∧
        ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))).card ≤ 1 :=
      Finset.card_le_one.2 fun a ha b hb => by
        have ha := (Finset.mem_filter.1 ha).2
        have hb := (Finset.mem_filter.1 hb).2
        exact Prod.ext (ha.1.trans hb.1.symm) (hplane l _ _ ha.2 hb.2)
    have a2 : (Finset.univ.filter fun p : Site L × Plane n => shift p.1 l = w ∧
        ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))).card ≤ 1 :=
      Finset.card_le_one.2 fun a ha b hb => by
        have ha := (Finset.mem_filter.1 ha).2
        have hb := (Finset.mem_filter.1 hb).2
        exact Prod.ext (shift_injective l (ha.1.trans hb.1.symm)) (hplane l _ _ ha.2 hb.2)
    omega
  refine (Finset.sum_le_sum hl).trans ?_
  simp [mul_comm]

/-- The lattice theory in temporal gauge, as a `Model`. -/
def box (β b : ℝ) (L : Fin n → ℕ) : Model SU2 haar (Link L) (Site L × Plane n) where
  q := linkKernel β
  q_cont := UniformGapTorus.linkKernel_cont β
  q_pos := fun _ _ => div_pos (Real.exp_pos _) (UniformGapTorus.mass_pos β)
  q_symm := UniformGapTorus.linkKernel_symm β
  q_mass := UniformGapTorus.linkKernel_mass β
  supp := boundary
  x := fun p U => halfTrace (plaquette U p)
  x_cont := fun p => UniformGapTorus.halfTrace_cont.comp (by unfold plaquette; fun_prop)
  x_local := fun p U V h => by
    unfold plaquette
    rw [h (p.1, p.2.val.1) (by simp [boundary]),
      h (shift p.1 p.2.val.1, p.2.val.2) (by simp [boundary]),
      h (shift p.1 p.2.val.2, p.2.val.1) (by simp [boundary]),
      h (p.1, p.2.val.2) (by simp [boundary])]
  x_bound := fun _ _ => UniformGapTorus.abs_halfTrace_le _
  b := b

theorem temporalKernel_eq (β b : ℝ) (U V : Field L) :
    temporalKernel β b L U V = mass β ^ Fintype.card (Link L) * (box β b L).step U V := by
  have h : Real.exp (β * ∑ e, halfTrace (U e * (V e)⁻¹)) =
      mass β ^ Fintype.card (Link L) * ∏ e, linkKernel β (U e) (V e) := by
    unfold linkKernel
    rw [Finset.prod_div_distrib, Finset.prod_const, Finset.card_univ, Finset.mul_sum, Real.exp_sum]
    field_simp [(UniformGapTorus.mass_pos β).ne']
  unfold temporalKernel Model.step
  rw [h]
  change _ = mass β ^ Fintype.card (Link L) * (Real.exp (b / 2 * spatialSum U) *
    (∏ e, linkKernel β (U e) (V e)) * Real.exp (b / 2 * spatialSum V))
  ring

/-! ### Gauge transformations -/

/-- The gauge transformation `V_e ↦ h(e₋) V_e h(e₊)⁻¹`. -/
def gauge (h : Site L → SU2) (V : Field L) : Field L :=
  fun e => h e.1 * V e * (h (shift e.1 e.2))⁻¹

/-- Its inverse. -/
def gauge' (h : Site L → SU2) (V : Field L) : Field L :=
  fun e => (h e.1)⁻¹ * V e * h (shift e.1 e.2)

theorem gauge_cont : Continuous (Function.uncurry (gauge (L := L))) := by
  refine continuous_pi fun e => ?_
  simp only [Function.uncurry, gauge]
  fun_prop

theorem gauge'_cont : Continuous (Function.uncurry (gauge' (L := L))) := by
  refine continuous_pi fun e => ?_
  simp only [Function.uncurry, gauge']
  fun_prop

theorem gauge_gauge' (h : Site L → SU2) (V : Field L) : gauge h (gauge' h V) = V := by
  funext e; simp [gauge, gauge', mul_assoc]

theorem gauge'_gauge (h : Site L → SU2) (V : Field L) : gauge' h (gauge h V) = V := by
  funext e; simp [gauge, gauge', mul_assoc]

theorem gauge_map (h : Site L → SU2) : Measure.map (gauge h) (fieldMeasure L) = fieldMeasure L := by
  refine (measurePreserving_pi (fun _ : Link L => haar) (fun _ => haar)
    (f := fun e g => h e.1 * g * (h (shift e.1 e.2))⁻¹) fun e => ?_).map_eq
  exact (measurePreserving_mul_right haar (h (shift e.1 e.2))⁻¹).comp
    (measurePreserving_mul_left haar (h e.1))

theorem shift_comm (v : Site L) {i j : Fin n} (hij : i ≠ j) :
    shift (shift v j) i = shift (shift v i) j := by
  unfold shift
  rw [Function.update_of_ne hij, Function.update_of_ne hij.symm, Function.update_comm hij]

theorem plaquette_gauge (h : Site L → SU2) (V : Field L) (p : Site L × Plane n) :
    plaquette (gauge h V) p = h p.1 * plaquette V p * (h p.1)⁻¹ := by
  simp only [plaquette, gauge, shift_comm p.1 (ne_of_lt p.2.2)]
  group

theorem spatialSum_gauge (h : Site L → SU2) (V : Field L) :
    spatialSum (gauge h V) = spatialSum V := by
  simp only [spatialSum, plaquette_gauge, UniformGapTorus.halfTrace_conj]

theorem link_gauge (h : Site L → SU2) (U V : Field L) (e : Link L) :
    halfTrace (gauge h U e * (gauge h V e)⁻¹) = halfTrace (U e * (V e)⁻¹) := by
  rw [← UniformGapTorus.halfTrace_conj (h e.1) (U e * (V e)⁻¹)]
  congr 1
  simp only [gauge]
  group

theorem temporalKernel_gauge (β b : ℝ) (h : Site L → SU2) (U V : Field L) :
    temporalKernel β b L (gauge h U) (gauge h V) = temporalKernel β b L U V := by
  simp only [temporalKernel, spatialSum_gauge, link_gauge]

theorem wilsonKernel_eq (β b : ℝ) (U V : Field L) :
    wilsonKernel β b L U V =
      ∫ h : Site L → SU2, temporalKernel β b L U (gauge h V) ∂(Measure.pi fun _ => haar) := by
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

theorem temporalKernel_cont (β b : ℝ) : Continuous (Function.uncurry (temporalKernel β b L)) := by
  have := (box β b L).step_cont.const_mul (mass β ^ Fintype.card (Link L))
  refine this.congr fun p => ?_
  exact (temporalKernel_eq β b p.1 p.2).symm

/-! ### The gaps -/

theorem temporalGap_of_crossRatio (β b : ℝ) (L : Fin n → ℕ) (D : ℕ) (hD : 1 ≤ D) {C : ℝ}
    (hC : 0 ≤ C) (hX : CrossRatio (Measure.pi fun _ : Link L => haar) (box β b L).step D C) :
    Gap (temporalKernel β b L) (Real.log 2 / D) := by
  have h := hasGap_of_crossRatio (Measure.pi fun _ : Link L => haar) (box β b L).step
    (box β b L).step_cont (box β b L).step_pos (box β b L).step_symm D hD C hC hX
  have h2 := h.const_mul (pow_pos (UniformGapTorus.mass_pos β) (Fintype.card (Link L)))
  have e : (fun U V => mass β ^ Fintype.card (Link L) * (box β b L).step U V) =
      temporalKernel β b L := by
    funext U V; exact (temporalKernel_eq β b U V).symm
  rw [e] at h2
  exact h2

theorem wilsonGap_of_temporalGap (β b : ℝ) (L : Fin n → ℕ) {m : ℝ} (hm : 0 < m)
    (h : Gap (temporalKernel β b L) m) : Gap (wilsonKernel β b L) m := by
  have h2 := HasGap.average (fieldMeasure L) (Measure.pi fun _ : Site L => haar) hm
    (temporalKernel_cont β b) h gauge gauge' gauge_cont gauge'_cont gauge_gauge' gauge'_gauge
    gauge_map (temporalKernel_gauge β b)
  have e : (fun U V => ∫ h : Site L → SU2, temporalKernel β b L U (gauge h V)
      ∂(Measure.pi fun _ => haar)) = wilsonKernel β b L := by
    funext U V; exact (wilsonKernel_eq β b U V).symm
  rw [e] at h2
  exact h2

/-- Every dimension, given the exchange inequality. -/
theorem explicitGapDim_of_exchangeIneq (hA : UniformGapTorus.ExchangeIneq) : ExplicitGapDim := by
  intro n β hβ b hb L _
  have hE := Real.exp_pos (-(2 * β))
  have hD1 := one_le_blockLength n β
  have hDpos : (0 : ℝ) < blockLength n β := by exact_mod_cast hD1
  have hD := blockLength_le n hβ
  have hprod : Real.exp (2 * β) * Real.exp (-(2 * β)) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  have hsmall : 120 * (2 * n + 1) * (blockLength n β * |b|) ≤ 1 := by
    have h1 : (blockLength n β : ℝ) * |b| ≤ Real.exp (2 * β) * (2 * β + 2 * n + 7) *
        (Real.exp (-(2 * β)) / (120 * (2 * n + 1) * (2 * β + 2 * n + 7))) :=
      mul_le_mul hD hb (abs_nonneg _) (by positivity)
    have h2 : Real.exp (2 * β) * (2 * β + 2 * n + 7) *
        (Real.exp (-(2 * β)) / (120 * (2 * n + 1) * (2 * β + 2 * n + 7))) =
        1 / (120 * (2 * n + 1)) := by
      have h3 : 2 * β + 2 * n + 7 ≠ 0 := by positivity
      have h4 : (2 * n + 1 : ℝ) ≠ 0 := by positivity
      calc _ = (Real.exp (2 * β) * Real.exp (-(2 * β))) * (2 * β + 2 * n + 7) /
            (120 * (2 * n + 1) * (2 * β + 2 * n + 7)) := by ring
        _ = _ := by rw [hprod]; field_simp
    rw [h2, le_div_iff₀ (by positivity)] at h1
    linarith
  have hX := hA SU2 haar (Link L) (Site L × Plane n) (box β b L) (blockLength n β) hD1 4 (2 * n)
    (fun p => card_boundary p) (fun e => by convert card_faces e; rfl) (1 / (120 * (2 * n + 1)))
    (link_mixing n hβ)
    (by
      have h4 : (2 * n + 1 : ℝ) ≠ 0 := by positivity
      push_cast
      refine le_of_eq ?_
      field_simp
      norm_num)
    (by
      have e : (8 * (3 * (((4 : ℕ) : ℝ) + 1) * (((2 * n : ℕ) : ℝ) + 1)) : ℝ) =
        120 * (2 * n + 1) := by push_cast; ring
      rw [e]; exact hsmall)
  have hg := temporalGap_of_crossRatio β b L (blockLength n β) hD1 (by positivity) hX
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hm : Real.log 2 * Real.exp (-(2 * β)) / (2 * β + 2 * n + 7) ≤
      Real.log 2 / blockLength n β := by
    rw [div_le_div_iff₀ (by positivity) hDpos]
    calc Real.log 2 * Real.exp (-(2 * β)) * blockLength n β
        ≤ Real.log 2 * Real.exp (-(2 * β)) * (Real.exp (2 * β) * (2 * β + 2 * n + 7)) :=
          mul_le_mul_of_nonneg_left hD (by positivity)
      _ = Real.log 2 * (Real.exp (2 * β) * Real.exp (-(2 * β))) * (2 * β + 2 * n + 7) := by ring
      _ = _ := by rw [hprod, mul_one]
  have hg' : Gap (temporalKernel β b L)
      (Real.log 2 * Real.exp (-(2 * β)) / (2 * β + 2 * n + 7)) := HasGap.mono hm hg
  exact ⟨hg', wilsonGap_of_temporalGap β b L (by positivity) hg'⟩

end UniformGapDim
