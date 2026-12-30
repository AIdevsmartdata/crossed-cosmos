import NuitHistoireMesure

/-!
The unrestricted Wilson field can first be sampled in a sector, then
passed to any measurable kernel for the rest of the history.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open PlanLean2 hiding Site
open scoped ENNReal Matrix.Norms.Frobenius BigOperators Topology Classical
set_option maxHeartbeats 2500000
set_option maxRecDepth 8192
variable {Ω : Type*} [MeasurableSpace Ω]

def draws (n : Side) (hn : 2 ≤ n.val) (κ : Fine n → Measure Ω)
    (b : Bool) (U : Input n) : Measure Ω :=
  (sample n hn b U).bind κ

theorem draws_meas (n : Side) (hn : 2 ≤ n.val) (κ : Fine n → Measure Ω)
    (hκ : Measurable κ) (b : Bool) : Measurable (draws n hn κ b) :=
  (Measure.measurable_bind' hκ).comp (sample_meas n hn b)

theorem draws_law (n : Side) (hn : 2 ≤ n.val) (β : ℝ)
    (κ : Fine n → Measure Ω) (hκ : Measurable κ) (b : Bool) :
    ((law (groupe Om) n β).restrict (Sector n (holo b))).bind κ =
      ENNReal.ofReal (communT n β) • (sheets n β b).bind (draws n hn κ b) := by
  rw [sector_sample n hn β b, Measure.bind_smul, Measure.bind_bind (sample_meas n hn b).aemeasurable hκ.aemeasurable]
  rfl

/-- The averaged draw has the common law of the draws at fixed gauge. -/
theorem draws_map {X : Type*} [MeasurableSpace X] (n : Side) (hn : 2 ≤ n.val)
    (κ : Fine n → Measure Ω) (hκ : Measurable κ) (b : Bool) (U : Input n)
    (f : Ω → X) (hf : Measurable f) (μ : Measure X)
    (h : ∀ i : Tag n b, Measure.map f (κ (rebuild n hn b i U)) = μ) :
    Measure.map f (draws n hn κ b U) = μ := by
  ext A hA
  rw [Measure.map_apply hf hA,draws,Measure.bind_apply (hf hA) hκ.aemeasurable,
    sample,lintegral_smul_measure,smul_eq_mul,lintegral_sum_measure,tsum_fintype]
  have he (i : Tag n b) : (∫⁻ x, κ x (f ⁻¹' A) ∂Measure.dirac (rebuild n hn b i U)) = μ A := by
    rw [lintegral_dirac,← Measure.map_apply hf hA,h]
  simp_rw [he]
  rw [Finset.sum_const,Finset.card_univ,card_tags n hn b,nsmul_eq_mul,← mul_assoc,
    ENNReal.inv_mul_cancel (by exact_mod_cast (orbit_pos n hn).ne') (by finiteness),one_mul]

theorem probability_quotient (n : Side) (hn : 2 ≤ n.val) (β : ℝ) :
    letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
    (law (groupe Om) n β).real (Sector n (holo false)) /
        Disk.Wilson.partition (Disk.Wilson.Square n.val) (β/81) ^ 81 = communT n β := by
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  have heq : Disk.Wilson.partition (Disk.Wilson.Square n.val) (β/81) =
      YM.Copies.boxZ (β/81) n.val false n.val n.val :=
    Disk.Wilson.partition_eq (β/81) n.property n.property n.property
  rw [prob_box n hn false β, card_Om_nat, ← heq]
  exact mul_div_cancel_right₀ _ (pow_pos (Disk.Wilson.partition_pos _ _) _).ne'

open ProbabilityTheory in
private lemma integral_kernel {A : Type*} [MeasurableSpace A] {μ : Measure A}
    {f : A → Measure Ω} (hf : Measurable f) {g : Ω → ℝ} (hg : Integrable g (μ.bind f)) :
    (∫ ω, g ω ∂μ.bind f) = ∫ x, ∫ ω, g ω ∂f x ∂μ := by
  let κ := Kernel.const Unit μ
  let η : Kernel A Ω := ⟨f,hf⟩
  exact Kernel.integral_comp (a := ()) (κ := κ) (η := η) hg

theorem conditional (n : Side) (hn : 2 ≤ n.val) (β : ℝ)
    (κ : Fine n → Measure Ω) (hκ : Measurable κ) {ν : Measure Ω} {SJ : Bool → Set Ω}
    (hν : ∀ b, ν.restrict (SJ b) =
      ((law (groupe Om) n β).restrict (Sector n (holo b))).bind κ)
    (b : Bool) (g : Ω → ℝ) (hg : Integrable g ν) :
    letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
    (∫ ω in SJ b, g ω ∂ν) =
      (law (groupe Om) n β).real (Sector n (holo false)) /
        Disk.Wilson.partition (Disk.Wilson.Square n.val) (β/81) ^ 81 *
      (∫ U, Disk.Wilson.density (β/81) b U *
        (∫ ω, g ω ∂draws n hn κ b U) ∂Disk.Wilson.du (Disk.Wilson.Square n.val) 81) := by
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  have hc := communT_pos n hn β
  have hsub := hg.integrableOn (s := SJ b)
  unfold IntegrableOn at hsub
  rw [hν,draws_law n hn β κ hκ b] at hsub
  have hi : Integrable g ((sheets n β b).bind (draws n hn κ b)) :=
    (integrable_smul_measure (ENNReal.ofReal_pos.mpr hc).ne' ENNReal.ofReal_ne_top).mp hsub
  rw [hν, draws_law n hn β κ hκ b,integral_smul_measure, ENNReal.toReal_ofReal hc.le,
    smul_eq_mul,probability_quotient n hn β,integral_kernel (draws_meas n hn κ hκ b) hi]
  unfold sheets
  rw [integral_withDensity_eq_integral_toReal_smul
    (Disk.Wilson.density_cont (β/81) b).measurable.ennreal_ofReal
    (Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
  congr 1
  apply integral_congr_ae
  refine Eventually.of_forall fun U => ?_
  dsimp only
  rw [ENNReal.toReal_ofReal (Disk.Wilson.density_pos (β/81) b U).le,smul_eq_mul]

#print axioms conditional
end YM.Copies.Carre
