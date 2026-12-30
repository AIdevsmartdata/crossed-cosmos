import Mathlib

/-! # The FKG inequality on the continuous cube `[0,1]^I`, as a limit of the finite one -/

open MeasureTheory Set Filter Topology Finset

namespace YM.Mur

variable {I : Type*} [Fintype I] [DecidableEq I]

/-- Lebesgue probability on the cube. -/
noncomputable def cube (I : Type*) [Fintype I] : Measure (I → ℝ) :=
  Measure.pi fun _ => volume.restrict (Icc (0:ℝ) 1)

instance unit_prob : IsProbabilityMeasure (volume.restrict (Icc (0:ℝ) 1)) :=
  ⟨by simp⟩

instance : IsProbabilityMeasure (cube I) := by unfold cube; infer_instance

/-- The cube as a set. -/
def Cube (I : Type*) : Set (I → ℝ) := {r | ∀ x, r x ∈ Icc (0:ℝ) 1}

lemma cube_compact : IsCompact (Cube I) := by
  have : Cube I = Set.pi univ (fun _ : I => Icc (0:ℝ) 1) := by
    unfold Cube
    ext r
    simp only [Set.mem_setOf_eq, Set.mem_univ_pi]
  rw [this]
  exact isCompact_univ_pi fun _ => isCompact_Icc

lemma ae_cube : ∀ᵐ r ∂(cube I), r ∈ Cube I := by
  have : ∀ x : I, ∀ᵐ r ∂(cube I), r x ∈ Icc (0:ℝ) 1 := by
    intro x
    exact (Measure.quasiMeasurePreserving_eval (μ := fun _ : I => volume.restrict (Icc (0:ℝ) 1))
      x).ae (ae_restrict_mem measurableSet_Icc)
  exact ae_all_iff.2 this

lemma integrable_cube {h : (I → ℝ) → ℝ} (ch : Continuous h) : Integrable h (cube I) := by
  obtain ⟨C, hC⟩ := (cube_compact (I := I)).exists_bound_of_continuousOn ch.continuousOn
  exact Integrable.of_bound ch.aestronglyMeasurable C (ae_cube.mono fun r hr => hC r hr)

/-! ### Riemann sums -/

/-- The cell of `t` in the grid of mesh `1/(n+1)`. -/
noncomputable def cell (n : ℕ) (t : ℝ) : Fin (n + 1) :=
  ⟨min ⌊((n:ℝ) + 1) * t⌋₊ n, Nat.lt_succ_of_le (min_le_right _ _)⟩

/-- Grid point. -/
noncomputable def pt (n : ℕ) (k : I → Fin (n + 1)) : I → ℝ := fun x => (k x : ℝ) / ((n:ℝ) + 1)

lemma measurable_cell (n : ℕ) : Measurable (cell n) := by
  have h : Measurable (fun t : ℝ => min ⌊((n:ℝ) + 1) * t⌋₊ n) :=
    (Nat.measurable_floor.comp (measurable_id.const_mul _)).min measurable_const
  refine measurable_to_countable' fun j => ?_
  have : cell n ⁻¹' {j} = (fun t : ℝ => min ⌊((n:ℝ) + 1) * t⌋₊ n) ⁻¹' {j.val} := by
    ext t; simp [cell, Fin.ext_iff]
  rw [this]
  exact h (measurableSet_singleton _)

lemma measure_cell (n : ℕ) (j : Fin (n + 1)) :
    (volume.restrict (Icc (0:ℝ) 1)).map (cell n) {j} = ENNReal.ofReal (1 / ((n:ℝ) + 1)) := by
  have n0 : (0:ℝ) < (n:ℝ) + 1 := by positivity
  rw [Measure.map_apply (measurable_cell n) (measurableSet_singleton _),
    ← Measure.restrict_congr_set (Ico_ae_eq_Icc (μ := volume) (a := (0:ℝ)) (b := 1)),
    Measure.restrict_apply (measurable_cell n (measurableSet_singleton _))]
  have e : cell n ⁻¹' {j} ∩ Ico (0:ℝ) 1
      = Ico ((j.val : ℝ) / ((n:ℝ) + 1)) (((j.val : ℝ) + 1) / ((n:ℝ) + 1)) := by
    ext t
    simp only [Set.mem_inter_iff, Set.mem_preimage, Set.mem_singleton_iff, Set.mem_Ico, cell,
      Fin.ext_iff]
    have jn : (j.val : ℝ) ≤ n := by exact_mod_cast Nat.lt_succ_iff.1 j.isLt
    have key : 0 ≤ t → t < 1 → ⌊((n:ℝ) + 1) * t⌋₊ ≤ n := by
      intro h0 h1
      have : ⌊((n:ℝ) + 1) * t⌋₊ < n + 1 := by
        rw [Nat.floor_lt (mul_nonneg n0.le h0)]
        push_cast
        exact mul_lt_of_lt_one_right n0 h1
      omega
    have fl : 0 ≤ t → (⌊((n:ℝ) + 1) * t⌋₊ = j.val ↔
        (j.val : ℝ) ≤ ((n:ℝ) + 1) * t ∧ ((n:ℝ) + 1) * t < j.val + 1) :=
      fun h0 => Nat.floor_eq_iff (mul_nonneg n0.le h0)
    rw [div_le_iff₀ n0, lt_div_iff₀ n0, mul_comm t]
    constructor
    · rintro ⟨h, h0, h1⟩
      rw [min_eq_left (key h0 h1)] at h
      exact (fl h0).1 h
    · rintro ⟨a, c⟩
      have h0 : 0 ≤ t := nonneg_of_mul_nonneg_right ((Nat.cast_nonneg _).trans a) n0
      have h1 : t < 1 := by
        have : ((n:ℝ) + 1) * t < ((n:ℝ) + 1) * 1 := by rw [mul_one]; linarith
        exact lt_of_mul_lt_mul_left this n0.le
      exact ⟨by rw [min_eq_left (key h0 h1)]; exact (fl h0).2 ⟨a, c⟩, h0, h1⟩
  rw [e, Real.volume_Ico]
  congr 1
  field_simp
  ring

lemma integral_grid (n : ℕ) (h : (I → ℝ) → ℝ) :
    ∫ r, h (pt n (fun x => cell n (r x))) ∂(cube I)
      = (1 / ((n:ℝ) + 1)) ^ Fintype.card I * ∑ k : I → Fin (n + 1), h (pt n k) := by
  set ν := (volume.restrict (Icc (0:ℝ) 1)).map (cell n) with hν
  have : IsProbabilityMeasure ν := Measure.isProbabilityMeasure_map (measurable_cell n).aemeasurable
  have mp : (cube I).map (fun r x => cell n (r x)) = Measure.pi (fun _ : I => ν) := by
    unfold cube
    exact Measure.pi_map_pi (fun _ => (measurable_cell n).aemeasurable)
  have meas : Measurable (fun (r : I → ℝ) (x : I) => cell n (r x)) :=
    measurable_pi_lambda _ fun x => (measurable_cell n).comp (measurable_pi_apply x)
  have h' := integral_map (μ := cube I) (φ := fun r x => cell n (r x)) meas.aemeasurable
    (f := fun k => h (pt n k)) (Measurable.of_discrete.aestronglyMeasurable)
  rw [mp] at h'
  rw [← h', integral_fintype Integrable.of_finite, mul_sum]
  refine sum_congr rfl fun k _ => ?_
  have v : (Measure.pi (fun _ : I => ν)).real {k} = (1 / ((n:ℝ) + 1)) ^ Fintype.card I := by
    unfold Measure.real
    rw [Measure.pi_singleton]
    simp only [hν, measure_cell, prod_const, card_univ, ENNReal.toReal_pow]
    rw [ENNReal.toReal_ofReal (by positivity)]
  rw [v, smul_eq_mul]

lemma pt_mem (n : ℕ) (k : I → Fin (n + 1)) : pt n k ∈ Cube I := by
  intro x
  have n0 : (0:ℝ) < (n:ℝ) + 1 := by positivity
  refine ⟨div_nonneg (Nat.cast_nonneg _) n0.le, (div_le_one n0).2 ?_⟩
  have : ((k x).val : ℝ) ≤ n := by exact_mod_cast Nat.lt_succ_iff.1 (k x).isLt
  linarith

lemma tendsto_grid {h : (I → ℝ) → ℝ} (ch : Continuous h) :
    Tendsto (fun n : ℕ => (1 / ((n:ℝ) + 1)) ^ Fintype.card I * ∑ k : I → Fin (n + 1), h (pt n k))
      atTop (𝓝 (∫ r, h r ∂(cube I))) := by
  have e : (fun n : ℕ => (1 / ((n:ℝ) + 1)) ^ Fintype.card I * ∑ k : I → Fin (n + 1), h (pt n k))
      = fun n => ∫ r, h (pt n (fun x => cell n (r x))) ∂(cube I) :=
    funext fun n => (integral_grid n h).symm
  rw [e]
  obtain ⟨C, hC⟩ := (cube_compact (I := I)).exists_bound_of_continuousOn ch.continuousOn
  refine tendsto_integral_of_dominated_convergence (fun _ => C) (fun n => ?_)
    (integrable_const _) (fun n => Eventually.of_forall fun r => hC _ (pt_mem n _)) ?_
  · have meas : Measurable (fun (r : I → ℝ) (x : I) => cell n (r x)) :=
      measurable_pi_lambda _ fun x => (measurable_cell n).comp (measurable_pi_apply x)
    exact ((Measurable.of_discrete (f := fun k : I → Fin (n+1) => h (pt n k))).comp
      meas).aestronglyMeasurable
  · refine ae_cube.mono fun r hr => (ch.tendsto r).comp ?_
    refine tendsto_pi_nhds.2 fun x => ?_
    obtain ⟨h0, h1⟩ := hr x
    have lim : Tendsto (fun n : ℕ => 1 / ((n:ℝ) + 1)) atTop (𝓝 0) :=
      tendsto_one_div_add_atTop_nhds_zero_nat
    have low : Tendsto (fun n : ℕ => r x - 1 / ((n:ℝ) + 1)) atTop (𝓝 (r x)) := by
      simpa using lim.const_sub (r x)
    have bounds : ∀ n : ℕ, r x - 1 / ((n:ℝ) + 1) ≤ pt n (fun x => cell n (r x)) x
        ∧ pt n (fun x => cell n (r x)) x ≤ r x := by
      intro n
      have n0 : (0:ℝ) < (n:ℝ) + 1 := by positivity
      have fle := Nat.floor_le (mul_nonneg n0.le h0)
      have flt := Nat.lt_floor_add_one (((n:ℝ) + 1) * r x)
      simp only [pt, cell]
      constructor
      · rw [le_div_iff₀ n0, sub_mul, one_div_mul_cancel n0.ne', Nat.cast_min]
        rw [le_min_iff]
        constructor
        · rw [mul_comm (r x)]; linarith
        · have := mul_le_of_le_one_left n0.le h1
          linarith
      · rw [div_le_iff₀ n0, mul_comm (r x)]
        refine le_trans ?_ fle
        exact_mod_cast min_le_left _ _
    exact tendsto_of_tendsto_of_tendsto_of_le_of_le low tendsto_const_nhds
      (fun n => (bounds n).1) (fun n => (bounds n).2)

/-! ### FKG -/

lemma pt_mono (n : ℕ) : Monotone (pt (I := I) n) := by
  intro k l h x
  exact div_le_div_of_nonneg_right (Nat.cast_le.2 (h x))
    (by positivity)

lemma pt_sup (n : ℕ) (k l : I → Fin (n + 1)) : pt n (k ⊔ l) = pt n k ⊔ pt n l := by
  funext x
  have m : Monotone (fun j : Fin (n+1) => (j.val : ℝ) / ((n:ℝ) + 1)) := fun a c h =>
    div_le_div_of_nonneg_right (Nat.cast_le.2 h)
    (by positivity)
  exact m.map_sup (k x) (l x)

lemma pt_inf (n : ℕ) (k l : I → Fin (n + 1)) : pt n (k ⊓ l) = pt n k ⊓ pt n l := by
  funext x
  have m : Monotone (fun j : Fin (n+1) => (j.val : ℝ) / ((n:ℝ) + 1)) := fun a c h =>
    div_le_div_of_nonneg_right (Nat.cast_le.2 h)
    (by positivity)
  exact m.map_inf (k x) (l x)

/-- **FKG on the continuous cube.** `ρ ≥ 0` log-supermodular, `F`, `G` nondecreasing. -/
theorem fkg_cube {ρ F G : (I → ℝ) → ℝ} (cρ : Continuous ρ) (cF : Continuous F)
    (cG : Continuous G) (ρ0 : ∀ r ∈ Cube I, 0 ≤ ρ r)
    (lat : ∀ r ∈ Cube I, ∀ s ∈ Cube I, ρ r * ρ s ≤ ρ (r ⊓ s) * ρ (r ⊔ s))
    (mF : MonotoneOn F (Cube I)) (mG : MonotoneOn G (Cube I)) :
    (∫ r, ρ r * F r ∂(cube I)) * (∫ r, ρ r * G r ∂(cube I))
      ≤ (∫ r, ρ r ∂(cube I)) * ∫ r, ρ r * (F r * G r) ∂(cube I) := by
  obtain ⟨a, ha⟩ := (cube_compact (I := I)).exists_bound_of_continuousOn cF.continuousOn
  obtain ⟨c, hc⟩ := (cube_compact (I := I)).exists_bound_of_continuousOn cG.continuousOn
  set F' := fun r => F r + a with hF'
  set G' := fun r => G r + c with hG'
  have cF' : Continuous F' := cF.add continuous_const
  have cG' : Continuous G' := cG.add continuous_const
  have F0 : ∀ r ∈ Cube I, 0 ≤ F' r := fun r hr => by
    have := (abs_le.1 ((Real.norm_eq_abs _) ▸ ha r hr)).1
    simp only [hF']; linarith
  have G0 : ∀ r ∈ Cube I, 0 ≤ G' r := fun r hr => by
    have := (abs_le.1 ((Real.norm_eq_abs _) ▸ hc r hr)).1
    simp only [hG']; linarith
  have shifted : (∫ r, ρ r * F' r ∂(cube I)) * (∫ r, ρ r * G' r ∂(cube I))
      ≤ (∫ r, ρ r ∂(cube I)) * ∫ r, ρ r * (F' r * G' r) ∂(cube I) := by
    refine le_of_tendsto_of_tendsto'
      ((tendsto_grid (cρ.mul cF')).mul (tendsto_grid (cρ.mul cG')))
      ((tendsto_grid cρ).mul (tendsto_grid (cρ.mul (cF'.mul cG')))) (fun n => ?_)
    have h := fkg (α := I → Fin (n + 1)) (β := ℝ) (μ := fun k => ρ (pt n k))
      (f := fun k => F' (pt n k)) (g := fun k => G' (pt n k))
      (fun k => ρ0 _ (pt_mem n k)) (fun k => F0 _ (pt_mem n k)) (fun k => G0 _ (pt_mem n k))
      (fun k l h => by
        have := mF (pt_mem n k) (pt_mem n l) (pt_mono n h)
        simp only [hF']; linarith)
      (fun k l h => by
        have := mG (pt_mem n k) (pt_mem n l) (pt_mono n h)
        simp only [hG']; linarith)
      (fun k l => by
        show ρ (pt n k) * ρ (pt n l) ≤ ρ (pt n (k ⊓ l)) * ρ (pt n (k ⊔ l))
        rw [pt_inf, pt_sup]
        exact lat _ (pt_mem n k) _ (pt_mem n l))
    set w := (1 / ((n:ℝ) + 1)) ^ Fintype.card I with hw
    have w0 : 0 ≤ w * w := mul_self_nonneg _
    have := mul_le_mul_of_nonneg_left h w0
    calc _ = w * w * ((∑ k, ρ (pt n k) * F' (pt n k)) * ∑ k, ρ (pt n k) * G' (pt n k)) := by
          (try simp only [Pi.mul_apply]); ring
      _ ≤ w * w * ((∑ k, ρ (pt n k)) * ∑ k, ρ (pt n k) * (F' (pt n k) * G' (pt n k))) := this
      _ = _ := by (try simp only [Pi.mul_apply]); ring
  -- remove the shifts
  have i := fun {h : (I → ℝ) → ℝ} (ch : Continuous h) => integrable_cube (I := I) ch
  have eF : ∫ r, ρ r * F' r ∂(cube I)
      = (∫ r, ρ r * F r ∂(cube I)) + a * ∫ r, ρ r ∂(cube I) := by
    rw [← integral_const_mul, ← integral_add (i (h := fun r => ρ r * F r) (cρ.mul cF))
      (i (h := fun r => a * ρ r) (continuous_const.mul cρ))]
    exact integral_congr_ae (Eventually.of_forall fun r => by simp only [hF']; ring)
  have eG : ∫ r, ρ r * G' r ∂(cube I)
      = (∫ r, ρ r * G r ∂(cube I)) + c * ∫ r, ρ r ∂(cube I) := by
    rw [← integral_const_mul, ← integral_add (i (h := fun r => ρ r * G r) (cρ.mul cG))
      (i (h := fun r => c * ρ r) (continuous_const.mul cρ))]
    exact integral_congr_ae (Eventually.of_forall fun r => by simp only [hG']; ring)
  have eFG : ∫ r, ρ r * (F' r * G' r) ∂(cube I)
      = (∫ r, ρ r * (F r * G r) ∂(cube I)) + c * (∫ r, ρ r * F r ∂(cube I))
        + a * (∫ r, ρ r * G r ∂(cube I)) + a * c * ∫ r, ρ r ∂(cube I) := by
    have i1 : Integrable (fun r => ρ r * (F r * G r)) (cube I) := i (cρ.mul (cF.mul cG))
    have i2 : Integrable (fun r => c * (ρ r * F r)) (cube I) :=
      i (continuous_const.mul (cρ.mul cF))
    have i3 : Integrable (fun r => a * (ρ r * G r)) (cube I) :=
      i (continuous_const.mul (cρ.mul cG))
    have i4 : Integrable (fun r => a * c * ρ r) (cube I) := i (continuous_const.mul cρ)
    have i12 : Integrable (fun r => ρ r * (F r * G r) + c * (ρ r * F r)) (cube I) := i1.add i2
    have i123 : Integrable (fun r => ρ r * (F r * G r) + c * (ρ r * F r) + a * (ρ r * G r))
        (cube I) := i12.add i3
    rw [← integral_const_mul, ← integral_const_mul, ← integral_const_mul, ← integral_add i1 i2,
      ← integral_add i12 i3, ← integral_add i123 i4]
    exact integral_congr_ae (Eventually.of_forall fun r => by simp only [hF', hG']; ring)
  rw [eF, eG, eFG] at shifted
  nlinarith

#print axioms fkg_cube

end YM.Mur
