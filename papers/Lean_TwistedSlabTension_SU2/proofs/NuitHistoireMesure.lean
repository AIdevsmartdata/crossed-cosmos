import NuitHistoireChamps

/-!
Sample the finite gauge uniformly. Keeping this extra index allows
observables that depend on the representative of the gauge orbit.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open PlanLean2 hiding Site
open scoped ENNReal Matrix.Norms.Frobenius BigOperators Topology Classical
set_option maxHeartbeats 2500000
set_option maxRecDepth 8192

def sheets (n : Side) (β : ℝ) (b : Bool) : Measure (Input n) :=
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  (Disk.Wilson.du (Disk.Wilson.Square n.val) 81).withDensity
    (fun U => ENNReal.ofReal (Disk.Wilson.density (β/81) b U))

theorem fiber_weight (n : Side) (hn : 2 ≤ n.val) (β : ℝ) (b : Bool) (i : Tag n b)
    {A : Set (Fine n)} (hA : MeasurableSet A) :
    law (groupe Om) n β (A ∩ Fib Om i.val) =
      ENNReal.ofReal ((massLinks n : ℝ) / partition (groupe Om) n β) *
        sheets n β b (rebuild n hn b i ⁻¹' A) := by
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  have hr := rebuild_meas n hn b i
  have hZ : 0 < partition (groupe Om) n β := partition_pos β
  have hm : Measurable fun U : Fine n => ENNReal.ofReal (bare β U / partition (groupe Om) n β) :=
    ((measurable_bare β).div_const _).ennreal_ofReal
  have hmul (μ : Measure (Fine n)) :
      massLinks n • μ = (massLinks n : ℝ≥0∞) • μ := by
    ext E he
    rw [Measure.smul_apply,Measure.smul_apply,ENNReal.smul_def,smul_eq_mul]
  rw [law,withDensity_apply _ (hA.inter (fib_meas _ _)),← Measure.restrict_restrict hA,
    rebuild_measure n hn b i,← lintegral_indicator hA,hmul,lintegral_smul_measure,smul_eq_mul]
  unfold sheets weight
  rw [lintegral_map (hm.indicator hA) hr,withDensity_apply _ (hr hA),
    ← lintegral_indicator (hr hA),← lintegral_const_mul' _ _ ENNReal.coe_ne_top,
    ← lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
  refine lintegral_congr_ae (Eventually.of_forall fun U => ?_)
  dsimp only
  by_cases hu : rebuild n hn b i U ∈ A
  · have hs : U ∈ rebuild n hn b i ⁻¹' A := hu
    simp only [indicator_of_mem hu,indicator_of_mem hs,rebuild_weight n hn β b i U]
    rw [div_eq_mul_inv _ (partition (groupe Om) n β),div_eq_mul_inv (massLinks n : ℝ),
      ENNReal.ofReal_mul (Disk.Wilson.density_pos (β/81) b U).le,
      ENNReal.ofReal_mul (show 0 ≤ (massLinks n : ℝ) by positivity),ENNReal.ofReal_coe_nnreal]
    ring
  · have hs : U ∉ rebuild n hn b i ⁻¹' A := hu
    simp only [indicator_of_notMem hu,indicator_of_notMem hs,mul_zero]

lemma parts (n : Side) (b : Bool) : Sector n (holo b) = ⋃ i : Tag n b, Fib Om i.val := by
  unfold Sector
  rw [sec_flats]
  ext U
  simp [Tag,tags]

lemma disjoint_parts (n : Side) (b : Bool) :
    Pairwise (Disjoint on (fun i : Tag n b => Fib Om i.val)) := by
  intro i j hne
  exact disjoint_left.mpr fun U h₁ h₂ =>
    hne (Subtype.ext (funext fun e => (h₁ e).symm.trans (h₂ e)))

theorem sector_weight (n : Side) (hn : 2 ≤ n.val) (β : ℝ) (b : Bool)
    {A : Set (Fine n)} (hA : MeasurableSet A) :
    (law (groupe Om) n β).restrict (Sector n (holo b)) A =
      ENNReal.ofReal ((massLinks n : ℝ) / partition (groupe Om) n β) *
        ∑ i : Tag n b, sheets n β b (rebuild n hn b i ⁻¹' A) := by
  rw [Measure.restrict_apply hA,parts,inter_iUnion, measure_iUnion,
    tsum_fintype,Finset.mul_sum]
  · exact Finset.sum_congr rfl fun i _ => fiber_weight n hn β b i hA
  · exact fun i j h => (disjoint_parts n b h).mono inter_subset_right inter_subset_right
  · exact fun i => hA.inter (fib_meas _ _)

def sample (n : Side) (hn : 2 ≤ n.val) (b : Bool) (U : Input n) : Measure (Fine n) :=
  ((orbits Om n : ℝ≥0∞))⁻¹ • Measure.sum (fun i : Tag n b => Measure.dirac (rebuild n hn b i U))

theorem sample_apply (n : Side) (hn : 2 ≤ n.val) (b : Bool) (U : Input n)
    {A : Set (Fine n)} (hA : MeasurableSet A) :
    sample n hn b U A = ((orbits Om n : ℝ≥0∞))⁻¹ *
      ∑ i : Tag n b, (rebuild n hn b i ⁻¹' A).indicator (fun _ => (1:ℝ≥0∞)) U := by
  rw [sample,Measure.smul_apply,smul_eq_mul,Measure.sum_apply _ hA,tsum_fintype]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Measure.dirac_apply' _ hA]
  rfl

theorem sample_meas (n : Side) (hn : 2 ≤ n.val) (b : Bool) : Measurable (sample n hn b) := by
  refine Measure.measurable_of_measurable_coe _ fun A hA => ?_
  simp_rw [sample_apply _ _ _ _ hA]
  exact measurable_const.mul (Finset.measurable_sum _ fun i _ =>
    measurable_const.indicator ((rebuild_meas n hn b i) hA))

instance sample_prob (n : Side) (hn : 2 ≤ n.val) (b : Bool) (U : Input n) :
    IsProbabilityMeasure (sample n hn b U) := by
  constructor
  rw [sample_apply _ _ _ _ MeasurableSet.univ]
  simp only [preimage_univ,indicator_univ,Finset.sum_const,Finset.card_univ,card_tags n hn b,
    nsmul_eq_mul,mul_one]
  exact ENNReal.inv_mul_cancel (by exact_mod_cast (orbit_pos n hn).ne') (by finiteness)

theorem sample_integral (n : Side) (hn : 2 ≤ n.val) (β : ℝ) (b : Bool)
    {A : Set (Fine n)} (hA : MeasurableSet A) :
    (sheets n β b).bind (sample n hn b) A = ((orbits Om n : ℝ≥0∞))⁻¹ *
      ∑ i : Tag n b, sheets n β b (rebuild n hn b i ⁻¹' A) := by
  rw [Measure.bind_apply hA (sample_meas n hn b).aemeasurable]
  simp_rw [sample_apply n hn b _ hA]
  rw [lintegral_const_mul' _ _ (by exact ENNReal.inv_ne_top.mpr (by exact_mod_cast (orbit_pos n hn).ne')),
    lintegral_finsetSum]
  · congr 1
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [lintegral_indicator ((rebuild_meas n hn b i) hA), setLIntegral_one]
  · exact fun i _ => measurable_const.indicator ((rebuild_meas n hn b i) hA)

theorem sector_sample (n : Side) (hn : 2 ≤ n.val) (β : ℝ) (b : Bool) :
    (law (groupe Om) n β).restrict (Sector n (holo b)) =
      ENNReal.ofReal (communT n β) • (sheets n β b).bind (sample n hn b) := by
  ext A hA
  rw [sector_weight n hn β b hA,Measure.smul_apply,smul_eq_mul,sample_integral n hn β b hA]
  have hZ : 0 < partition (groupe Om) n β := partition_pos β
  have he : communT n β = ((massLinks n : ℝ) / partition (groupe Om) n β) * (orbits Om n : ℝ) := by
    unfold communT massLinks
    push_cast
    ring
  rw [he,ENNReal.ofReal_mul (by positivity),ENNReal.ofReal_natCast,mul_assoc,← mul_assoc
    (orbits Om n : ℝ≥0∞),ENNReal.mul_inv_cancel (by exact_mod_cast (orbit_pos n hn).ne')
    (by finiteness),one_mul]

#print axioms sector_sample
end YM.Copies.Carre
