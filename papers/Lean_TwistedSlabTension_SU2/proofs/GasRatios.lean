import GasPositive
import GasAction
import GasModulus

/-!
# Explicit bounds on good and flagged masses at any level

The term from a flagged face survives every signed channel. The lower
bound uses a tube around one flat lift and the ambient matrix dimension
in the Haar estimate. The two ratios cancel the same scalar term.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR

open Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical

variable {G : Gauge} {X : Metals G} {D : Rolls X.p} {A : Alloy X D}
variable {N n i h : ℕ} {r : ℕ → ℝ}

/-- The extensive error on the exponent, with the parameters of Lives. -/
def gasExError (A : Alloy X D) (n i : ℕ) (R : PostRep A n i) : ℝ :=
  (Fintype.card (Site (A.B.a.S.side i n)) : ℝ) *
    R.exCost (A.B.a.params i).paths (A.B.a.clock.loopCap i) (A.B.a.clock.allowance i)

/-- Upper bound on the flagged exponent after removing the scalar. -/
def gasBadError (A : Alloy X D) (n i : ℕ) (R : PostRep A n i) : ℝ :=
  gasExError A n i R + (Fintype.card (Site (A.B.a.S.side i n)) : ℝ) *
    A.B.a.clock.forcedAllowance i - R.beta * (R.clip.linear * R.p.threshold^2)

/-- Exponent cost of the flat tube, including its volume. -/
def gasTubeCost (A : Alloy X D) (n i : ℕ) (R : PostRep A n i) (t : ℝ) : ℝ :=
  (Fintype.card (Site (A.B.a.S.side i n)) : ℝ) *
    (R.exCost (A.B.a.params i).paths (A.B.a.clock.loopCap i) (A.B.a.clock.allowance i) +
      R.beta * baseBudget R.clip (A.B.a.params i).paths t) +
  (Fintype.card (Edge (Site (A.B.a.S.side i n))) : ℝ) *
    Module.finrank ℝ G.Mat * Real.log (16/t)

lemma SafePost.ratio_beta {R : PostRep A n i} (safe : SafePost A N n r i R) :
    0 ≤ R.beta := by
  have hb : A.B.a.clock.hatBeta i / 2 ≤ R.beta := safe.2.2.1.1
  linarith only [hb,A.B.a.fits.delayed i]

private lemma gasIntegralCap {s : Side} {R : Rep G s} (hR : Integrable R.eval (prior G s))
    {S : Set (Config G s)} (hS : MeasurableSet S) {c : ℝ}
    (hc : ∀ U ∈ S, R.eval U ≤ Real.exp c) :
    (∫ U in S, R.eval U ∂prior G s) ≤ Real.exp c := by
  refine (setIntegral_mono_on hR.integrableOn (integrable_const (Real.exp c)).integrableOn hS hc).trans ?_
  rw [setIntegral_const, smul_eq_mul]
  exact mul_le_of_le_one_left (Real.exp_pos _).le measureReal_le_one

theorem gasOpen_upper (Q : ∀ j, j ≤ h → PostRep A n j)
    (hi : i ≤ h) (safe : SafePost A N n r i (Q i hi)) :
    openMass Q i ≤ Real.exp ((Q i hi).scalar + gasExError A n i (Q i hi)) := by
  rw [openMass, bucket, dif_pos hi]
  refine gasIntegralCap (R := Q i hi) safe.integrable (goodSites_measurable A n i) ?_
  intro U hu
  rw [safe.eval_eq_good hu]
  exact Real.exp_monotone ((Q i hi).exponent_hi safe.1.valid safe.ratio_beta U)

set_option maxHeartbeats 1600000 in
theorem SafePost.eval_flagged {R : PostRep A n i} (safe : SafePost A N n r i R)
    {U : Config G (A.B.a.S.side i n)} (hu : U ∉ goodSites A n i) :
    R.eval U ≤ Real.exp (R.scalar + gasBadError A n i R) := by
  have hf : flags R.p.threshold U ≠ ∅ := by rw [safe.1.point]; exact hu
  have he := R.exponent_flagged safe.1.valid safe.ratio_beta hf
  have hg := (le_abs_self _).trans (Activities.gas_abs_le safe.1.valid.labels U)
  unfold Rep.eval
  refine (mul_le_mul_of_nonneg_left hg (Real.exp_pos _).le).trans ?_
  rw [← Real.exp_add]
  apply Real.exp_monotone
  unfold gasBadError gasExError
  linarith only [he]

set_option maxHeartbeats 1600000 in
/-- m_i is the full sector mass minus its good part. -/
theorem gasBad_upper (T : gasSets A n) (Q : ∀ j, j ≤ h → PostRep A n j)
    (hi : i ≤ h) (safe : SafePost A N n r i (Q i hi)) (hT : MeasurableSet (T i)) :
    bucket T Q i - bucket (marked T) Q i ≤
      Real.exp ((Q i hi).scalar + gasBadError A n i (Q i hi)) := by
  have hm : MeasurableSet (marked T i) := (goodSites_measurable A n i).inter hT
  have hsub : marked T i ⊆ T i := fun _ hU => hU.2
  have hf : IntegrableOn (Q i hi).eval (T i) (prior G (A.B.a.S.side i n)) :=
    safe.integrable.integrableOn
  simp only [bucket,dif_pos hi]
  rw [← setIntegral_sdiff hm hf hsub]
  refine gasIntegralCap (R := Q i hi) safe.integrable (hT.diff hm) ?_
  intro U hu
  exact safe.eval_flagged (fun hU => hu.2 ⟨hU,hu.1⟩)

variable {L : Type*} [Group L] [Finite L] {π : G.El →* L} {T : Set (Axis → L)}

private lemma gasTubeExp (d a : ℕ) (t z c : ℝ) (ht : 0 < t) :
    Real.exp (z - (c + (a : ℝ)*d*Real.log (16/t))) =
      ((t/16)^d)^a * Real.exp (z-c) := by
  have hy : Real.log (16/t) = -Real.log (t/16) := by
    rw [← Real.log_inv]; congr 1; field_simp
  rw [show z - (c + (a : ℝ)*d*Real.log (16/t)) =
      z - c - (a : ℝ)*d*Real.log (16/t) by ring,
    mul_comm _ (Real.exp (z-c)), hy, mul_neg, sub_neg_eq_add,
    Real.exp_add, mul_assoc (a:ℝ), Real.exp_nat_mul, Real.exp_nat_mul,
    Real.exp_log (by positivity)]

set_option maxHeartbeats 1800000 in
/-- g_i is bounded below using one flat representative of the sector. -/
theorem gasMarked_lower (Q : ∀ j, j ≤ h → PostRep A n j)
    (hi : i ≤ h) (safe : SafePost A N n r i (Q i hi))
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (lift : GasFlatLift π T (A.B.a.S.side i n))
    {t : ℝ} (ht : 0 < t) (ht' : t ≤ (A.B.a.budget i).threshold) :
    Real.exp ((Q i hi).scalar - gasTubeCost A n i (Q i hi) t) ≤
      bucket (marked (sectorsOf A n π T)) Q i := by
  obtain ⟨U,flat,hh⟩ := lift
  have htR : t ≤ (Q i hi).p.threshold := by rw [safe.1.point]; exact ht'
  unfold gasTubeCost
  rw [gasTubeExp _ _ _ _ _ ht]
  refine marked_lower_of_exponent Q hi safe hp flat hh ht ht' ?_
  intro V hv
  exact (Q i hi).exponent_faces safe.1.valid safe.ratio_beta t ht htR (gasTube_faces flat hv)

private lemma gasDivide {a b z u d : ℝ} (ha : a ≤ Real.exp (z+u))
    (hb : Real.exp (z-d) ≤ b) : a / b ≤ Real.exp (u+d) := by
  apply (div_le_iff₀ ((Real.exp_pos _).trans_le hb)).mpr
  calc
    _ ≤ Real.exp (z+u) := ha
    _ = Real.exp (u+d) * Real.exp (z-d) := by rw [← Real.exp_add]; congr 1; ring
    _ ≤ _ := mul_le_mul_of_nonneg_left hb (Real.exp_pos _).le

set_option maxHeartbeats 2200000 in
/-- The good-mass and bad-mass ratios of the same sector at the same level.
All parameters in the bounds come from the supplied representative. -/
theorem gasRatios (Q : ∀ j, j ≤ h → PostRep A n j)
    (hi : i ≤ h) (safe : SafePost A N n r i (Q i hi))
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (lift : GasFlatLift π T (A.B.a.S.side i n))
    {t : ℝ} (ht : 0 < t) (ht' : t ≤ (A.B.a.budget i).threshold) :
    let S := sectorsOf A n π T
    let g := bucket (marked S) Q i
    let d := gasTubeCost A n i (Q i hi) t
    0 < g ∧ openMass Q i / g ≤ Real.exp (gasExError A n i (Q i hi) + d) ∧
      (bucket S Q i - g) / g ≤ Real.exp (gasBadError A n i (Q i hi) + d) := by
  have hm : MeasurableSet (sectorsOf A n π T i) :=
    sec_meas (fun q => (gas_fiber_open hp q).measurableSet) T
  have low := gasMarked_lower Q hi safe hp lift ht ht'
  exact ⟨(Real.exp_pos _).trans_le low, gasDivide (gasOpen_upper Q hi safe) low,
    gasDivide (gasBad_upper _ Q hi safe hm) low⟩

end YM.PhysicalNext.Repeat.ClearanceR
