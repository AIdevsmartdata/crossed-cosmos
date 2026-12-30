import Gas81Wait
import GasRatios
import GasModulus

/-!
# Physical sector floor from level zero

The bolt supplies the physical density at every cutoff. The upper bound
on the partition includes the absolute gas on all fields. The lower bound
uses its exact value one on the flat tube. These two estimates use the
same scalar and it cancels before comparison with the fine Wilson law.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR

open Function Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
set_option maxRecDepth 8192

variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}

set_option maxHeartbeats 3200000 in
theorem gasFloorSafe81 (B : Org.Bolt A) (N : ℕ) :
    SafePost A N 0 (ladderRadius A.B.a 0) 0 (B.history N 0 0) := by
  let H := A.B.bake.make B.history
  have act := ((B.sticks N 0).prices 0 (Nat.zero_le 0) (Nat.zero_le N)).1
  have live : Lives (Roof.spatial A).bake N 0 0 (B.history N 0 0) :=
    ⟨act.path,act.point,act.clip,act.valid,trivial⟩
  exact ⟨live, topGap H B.choice N 0 0 (Nat.zero_le N),
    (B.choice.represents N 0 0 (Nat.zero_le N)).band,
    eval_nonneg H B.choice N 0 0 (Nat.zero_le N)⟩

/-- The extra exponent needed to majorize the gas on arbitrary fields. -/
def gasForced81 (A : Alloy X D) : ℝ :=
  (Fintype.card (Site (A.B.a.S.side 0 0)) : ℝ) * A.B.a.clock.forcedAllowance 0

set_option maxHeartbeats 3800000 in
theorem gasFloorPartition81 (B : Org.Bolt A) (N : ℕ) :
    partition G81 (A.B.a.S.side N 0) ((B.history N 0 N).beta) ≤
      Real.exp ((B.history N 0 0).scalar + gasExError A 0 0 (B.history N 0 0) +
        gasForced81 A) := by
  let H := A.B.bake.make B.history
  let R : PostRep A 0 0 := B.history N 0 0
  let c := R.scalar + gasExError A 0 0 R + gasForced81 A
  have safe : SafePost A N 0 (ladderRadius A.B.a 0) 0 R := gasFloorSafe81 B N
  have bound (U : Config G81 (A.B.a.S.side 0 0)) : R.eval U ≤ Real.exp c := by
    have he := R.exponent_hi safe.1.valid safe.ratio_beta U
    have hg := (le_abs_self _).trans (Activities.gas_abs_le safe.1.valid.labels U)
    unfold Rep.eval
    refine (mul_le_mul_of_nonneg_left hg (Real.exp_pos _).le).trans ?_
    rw [← Real.exp_add]
    exact Real.exp_monotone (add_le_add he le_rfl)
  calc
    _ = ∫ U, R.eval U ∂prior G81 (A.B.a.S.side 0 0) :=
      (H.partition_eq B.choice N 0 0 (Nat.zero_le N)).symm
    _ ≤ ∫ _U : Config G81 (A.B.a.S.side 0 0), Real.exp c
        ∂prior G81 (A.B.a.S.side 0 0) :=
      integral_mono safe.integrable (integrable_const _) bound
    _ = Real.exp c := by rw [integral_const,probReal_univ,one_smul]

set_option maxHeartbeats 3800000 in
theorem gasFloorMass81 (B : Org.Bolt A) (N : ℕ) (u v : Om)
    {t : ℝ} (ht : 0 < t) (ht' : t ≤ (A.B.a.budget 0).threshold) :
    Real.exp ((B.history N 0 0).scalar - gasTubeCost A 0 0 (B.history N 0 0) t) ≤
      ∫ U in tag81 A u v 0, (B.history N 0 0).eval U ∂prior G81 (A.B.a.S.side 0 0) := by
  let Q : ∀ i, i ≤ 0 → PostRep A 0 i := fun i _ => B.history N 0 i
  have safe := gasFloorSafe81 B N
  have low : Real.exp ((B.history N 0 0).scalar - gasTubeCost A 0 0 (B.history N 0 0) t) ≤
      bucket (marked (tag81 A u v)) Q 0 :=
    gasMarked_lower (A := A) (n := 0) (h := 0) Q (le_refl 0) safe
      (copy_price Om) (gasFlatLift81 u v _) ht ht'
  rw [bucket,dif_pos (le_refl 0)] at low
  exact low.trans (setIntegral_mono_set safe.integrable.integrableOn
    (Eventually.of_forall safe.2.2.2) (Eventually.of_forall fun _ hU => hU.2))

private lemma floorCancel81 {s d e w Z z : ℝ}
    (hZ : 0 < Z) (hi : Z ≤ Real.exp (s+e+w)) (lo : Real.exp (s-d) ≤ z) :
    Real.exp (-d-e-w) ≤ z / Z := by
  apply (le_div_iff₀ hZ).mpr
  calc
    _ ≤ Real.exp (-d-e-w) * Real.exp (s+e+w) :=
      mul_le_mul_of_nonneg_left hi (Real.exp_pos _).le
    _ = Real.exp (s-d) := by rw [← Real.exp_add]; congr 1; ring
    _ ≤ _ := lo

/-- A common lower bound for all choices of long translations, at cutoff N. -/
def gasFloor81 (B : Org.Bolt A) (N : ℕ) (t : ℝ) : ℝ :=
  Real.exp (-gasTubeCost A 0 0 (B.history N 0 0) t -
    gasExError A 0 0 (B.history N 0 0) - gasForced81 A)

set_option maxHeartbeats 3600000 in
theorem physicalFloor81 (B : Org.Bolt A) (N : ℕ) (u v : Om)
    {t : ℝ} (ht : 0 < t) (ht' : t ≤ (A.B.a.budget 0).threshold) :
    gasFloor81 B N t ≤
      (∫ U in tag81 A u v 0, (B.history N 0 0).eval U ∂prior G81 (A.B.a.S.side 0 0)) /
        partition G81 (A.B.a.S.side N 0) ((B.history N 0 N).beta) :=
  floorCancel81 (partition_pos _) (gasFloorPartition81 B N) (gasFloorMass81 B N u v ht ht')

set_option maxHeartbeats 4800000 in
/-- The corresponding floor on the fine Wilson law with the two-ends
error still visible, so a separate leakage estimate can be substituted. -/
theorem physicalFloorFine81 (B : Org.Bolt A) (N : ℕ) (u v : Om)
    {t : ℝ} (ht : 0 < t) (ht' : t ≤ (A.B.a.budget 0).threshold) :
    let H := A.B.bake.make B.history
    let μ := law G81 (H.S.side N 0) (H.β N 0 N)
    gasFloor81 B N t ≤ μ.real (Sector (H.S.side N 0) (gasHol81 u v)) +
      (μ.real (Plat (proj Om) _)ᶜ + ∑ j ∈ Finset.Ico 0 N, loss H N 0 j (proj Om)) := by
  let H := A.B.bake.make B.history
  have he := two_ends H B.choice (detects Om) (fibers Om)
    {fun i => cls Om (gasHol81 u v i)} N 0 0 (Nat.zero_le N)
  rw [abs_sub_comm] at he
  exact (physicalFloor81 B N u v ht ht').trans (sub_le_iff_le_add'.mp ((le_abs_self _).trans he))

end YM.PhysicalNext.Repeat.ClearanceR
