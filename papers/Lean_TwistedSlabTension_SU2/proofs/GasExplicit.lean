import GasRatios
import GasFees
import Gas81Wait

/-!
# Explicit three-term loss for the 81-copy comparison

The tube radius uses the scheduled coupling. One sum over all levels
bounds every good-mass ratio uniformly in the long translations. Only
the noise contribution is charged this sum.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR

open Function Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
open Legato
set_option maxRecDepth 8192

variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}
variable {N h : ℕ} {r : ℕ → ℝ}

def gasRadius81 (A : Alloy X D) (i : ℕ) : ℝ :=
  min (A.B.a.budget i).threshold (Real.sqrt (A.B.a.clock.hatBeta i))⁻¹

lemma gasRadius81_pos (A : Alloy X D) (i : ℕ) : 0 < gasRadius81 A i :=
  lt_min (A.B.a.budget i).threshold_pos
    (inv_pos.mpr (Real.sqrt_pos.mpr (zero_lt_one.trans (A.B.a.fits.delayed i))))

lemma gasRadius81_le (A : Alloy X D) (i : ℕ) :
    gasRadius81 A i ≤ (A.B.a.budget i).threshold := min_le_left _ _

def gasWeight81 (A : Alloy X D) (h : ℕ) (Q : ∀ i, i ≤ h → PostRep A 0 i)
    (j : Fin (h+1)) : ℝ :=
  Real.exp (gasExError A 0 j.val (Q j.val (Nat.le_of_lt_succ j.isLt)) +
    gasTubeCost A 0 j.val (Q j.val (Nat.le_of_lt_succ j.isLt)) (gasRadius81 A j.val))

def gasW81 (A : Alloy X D) (h : ℕ) (Q : ∀ i, i ≤ h → PostRep A 0 i) : ℝ :=
  ∑ j : Fin (h+1), gasWeight81 A h Q j

def gasStart81 (A : Alloy X D) (h : ℕ) (Q : ∀ i, i ≤ h → PostRep A 0 i) : ℝ :=
  Real.exp (gasBadError A 0 0 (Q 0 (Nat.zero_le h)) +
    gasTubeCost A 0 0 (Q 0 (Nat.zero_le h)) (gasRadius81 A 0))

def gasBound81 (A : Alloy X D) (h : ℕ) (Q : ∀ i, i ≤ h → PostRep A 0 i) (M : ℝ) : ℝ :=
  let x := A.B.a.clock.bar
  let V := gasVolume A.B.a.S 0 h
  gasStart81 A h Q +
    (V / (32 * x ^ ((11 : ℝ)/10)) + (2 + gasW81 A h Q) * (4 * V * M * Real.exp (-100*x)))

private lemma gasPower81 (x V : ℝ) (hx : 0 < x) :
    V * (Real.sqrt x)⁻¹ ^ ((11 : ℝ)/5) / 32 = V / (32 * x ^ ((11 : ℝ)/10)) := by
  have he : (Real.sqrt x)⁻¹ ^ ((11 : ℝ)/5) = x ^ (-(11/10) : ℝ) := by
    rw [Real.sqrt_eq_rpow, ← Real.rpow_neg hx.le, ← Real.rpow_mul hx.le]
    norm_num
  rw [he, Real.rpow_neg hx.le]
  simp only [div_eq_mul_inv, mul_inv_rev] <;> ring

private lemma gasInitialLog81 {g z b : ℝ} (hg : 0 < g) (hz : g ≤ z)
    (bad : (z-g)/g ≤ b) : Real.log (z/g) ≤ b := by
  refine (Real.log_le_sub_one_of_pos (div_pos (hg.trans_le hz) hg)).trans ?_
  rw [sub_div, div_self hg.ne'] at bad
  exact bad

set_option maxHeartbeats 3200000 in
theorem gasExplicit81 (Q : ∀ i, i ≤ h → PostRep A 0 i)
    (safe : ∀ i (hi : i ≤ h), SafePost A N 0 r i (Q i hi))
    (u v : Om) {M : ℝ} (hM : 0 ≤ M)
    (result : GasConclusion (tag81 A u v) Q (priceNoise A 0 M)) :
    0 ≤ Real.log (bucket (tag81 A u v) Q h / bucket (marked (tag81 A u v)) Q h) ∧
    Real.log (bucket (tag81 A u v) Q h / bucket (marked (tag81 A u v)) Q h) ≤
      gasBound81 A h Q M := by
  have hw (j : Fin (h+1)) : 0 ≤ gasWeight81 A h Q j := (Real.exp_pos _).le
  have hW : 0 ≤ gasW81 A h Q := Finset.sum_nonneg fun j _ => hw j
  have ratios (i : ℕ) (hi : i ≤ h) :=
    gasRatios Q hi (safe i hi) (copy_price Om) (gasFlatLift81 u v _)
      (gasRadius81_pos A i) (gasRadius81_le A i)
  have ratio (i : ℕ) (hi : i < h) :
      openMass Q (i+1) / bucket (marked (tag81 A u v)) Q (i+1) ≤ gasW81 A h Q := by
    let j : Fin (h+1) := ⟨i+1,Nat.succ_lt_succ hi⟩
    have le : gasWeight81 A h Q j ≤ gasW81 A h Q :=
      Finset.single_le_sum (f := gasWeight81 A h Q) (fun k _ => hw k) (Finset.mem_univ j)
    exact (ratios (i+1) hi).2.1.trans le
  have sub : bucket (marked (tag81 A u v)) Q 0 ≤ bucket (tag81 A u v) Q 0 := by
    simp only [bucket,dif_pos (Nat.zero_le h)]
    exact setIntegral_mono_set (safe 0 (Nat.zero_le h)).integrable.integrableOn
      (ae_of_all _ (safe 0 (Nat.zero_le h)).2.2.2)
      (Filter.Eventually.of_forall fun _ hu => hu.2)
  have start : Real.log (bucket (tag81 A u v) Q 0 / bucket (marked (tag81 A u v)) Q 0) ≤
      gasStart81 A h Q :=
    gasInitialLog81 (ratios 0 (Nat.zero_le h)).1 sub (ratios 0 (Nat.zero_le h)).2.2
  have fees := result.fees om81_slope hM hW ratio
  rw [gasPower81 _ _ A.B.a.clock.bar_pos] at fees
  exact ⟨result.1,fees.trans (add_le_add start le_rfl)⟩

/-- All translations share the same representatives and the same bound. -/
def ExplicitChain81 (A : Alloy X D) (B : Org.Bolt A) : Prop :=
  ∀ N h : ℕ, h ≤ N → A.B.a.S.scale h ≤ 4*A.B.a.clock.bar →
    ∃ Q : ∀ i, i ≤ h → PostRep A 0 i, Q h le_rfl = sharpRep (B.history N 0 h) ∧
      (∀ i (hi : i ≤ h), SafePost A N 0 (ladderRadius A.B.a h) i (Q i hi)) ∧
      (∀ i (hi : i < h), PostEdge A 0 i (Q (i+1) hi) (Q i hi.le)) ∧
      (∀ U, flags (B.history N 0 h).p.threshold U = ∅ →
        (Q h le_rfl).eval U = (B.history N 0 h).eval U) ∧
      ∀ u v : Om, (∀ i ≤ h, 0 < bucket (marked (tag81 A u v)) Q i) ∧
        0 ≤ Real.log (bucket (tag81 A u v) Q h / bucket (marked (tag81 A u v)) Q h) ∧
        Real.log (bucket (tag81 A u v) Q h / bucket (marked (tag81 A u v)) Q h) ≤
          gasBound81 A h Q (noiseConstant G81)

set_option maxHeartbeats 3800000 in
theorem explicitOfChain81 {B : Org.Bolt A} (chain : Chain81 A B) : ExplicitChain81 A B := by
  intro N h cut size
  obtain ⟨Q,hq,safe,edge,_,good,all⟩ := chain N h cut size
  exact ⟨Q,hq,safe,edge,good,fun u v =>
    ⟨(all u v).1,gasExplicit81 Q safe u v (noiseConstant_pos G81).le (all u v).2⟩⟩

set_option maxHeartbeats 4400000 in
theorem postingGasExplicit81 :
    ∃ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (C : ℝ) (k : ℕ),
      s.kernel.penalty = 401 ∧ 0 < C ∧ ∀ᶠ x : ℝ in atTop,
      ∃ b : ℕ, 4 ∣ b ∧ 100 * (Real.log x)^2 ≤ (b : ℝ) ∧ (b : ℝ) ≤ C * (Real.log x)^k ∧
        ∀ ℓ : ℕ, ∃ (H : History G81) (E : GasEngine H.levels H),
          GasWaitResult θ x b ℓ H ∧ SmallNoise81 x H ∧ ExplicitChain81 E.A E.N := by
  obtain ⟨s,D,θ,C,k,hs,hc,run⟩ := postingGas81Wait
  refine ⟨s,D,θ,C,k,hs,hc,?_⟩
  filter_upwards [run] with x hx
  obtain ⟨b,hb,lo,hi,go⟩ := hx
  refine ⟨b,hb,lo,hi,fun ℓ => ?_⟩
  obtain ⟨H,E,hw,sm,chain⟩ := go ℓ
  exact ⟨H,E,hw,sm,explicitOfChain81 chain⟩

end YM.PhysicalNext.Repeat.ClearanceR

#check YM.PhysicalNext.Repeat.ClearanceR.postingGasExplicit81
#print axioms YM.PhysicalNext.Repeat.ClearanceR.postingGasExplicit81
