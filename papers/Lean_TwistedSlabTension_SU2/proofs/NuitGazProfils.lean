import GasMultiple
import NuitGazScalaire

/-!
The initial stage has a fixed price list. The argument of the loop estimate
is the scheduled coupling, regardless of the choice of a valid representative.
This gives a common bound for both the physical floor and every auxiliary link.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR.NuitGaz
open Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
open Legato Vac Vac.Numbers
set_option maxRecDepth 8192

variable {G : Gauge}

def LoopReady (s : ℝ) : Prop :=
  s * (Vac.Numbers.theta s)^3 ≤ 1 ∧ s * (Vac.Numbers.theta s)^4 ≤ 1 ∧
  ∀ v : ℝ, v ≤ 1 → 2 * P s ^ v * (Vac.Numbers.theta s)^2 ≤ 1

lemma profiles (G : Gauge) (b : Stage) : ∀ᶠ x : ℝ in atTop, ∀ s : ℝ, x ≤ s → s ≤ x^2 →
    LoopReady s ∧ fiat G b s ≤ (Real.log x)^2 := by
  obtain ⟨z,hz⟩ := eventually_atTop.1 uniform_loop
  let d : ℝ := Module.finrank ℝ G.Mat
  filter_upwards [eventually_ge_atTop z, eventually_gt_atTop (1:ℝ),
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (fiat G b 1)),
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (4*d+1))] with x hx hx1 h0 h1
  intro s hs hs'
  have hl := Real.log_pos hx1
  have ht := Real.log_le_log ((zero_lt_one.trans hx1).trans_le hs) hs'
  rw [Real.log_pow] at ht
  norm_num at ht
  have hd : 0 ≤ d := Nat.cast_nonneg _
  refine ⟨(hz s (hx.trans hs)).2, ?_⟩
  calc
    _ = fiat G b 1 + 4*d*(Real.log s/2) := by
      unfold fiat d; rw [Real.log_one]; ring
    _ ≤ Real.log x + 4*d*Real.log x := add_le_add h0
      (mul_le_mul_of_nonneg_left (by linarith only [ht]) (by positivity))
    _ ≤ _ := by linarith only [mul_le_mul_of_nonneg_right h1 hl.le]

set_option maxHeartbeats 1500000 in
/-- Pointwise version of the stage estimate in YM.Vac.Treasury. The original
eventual statement for one history does not suffice for varying bars. -/
lemma siteBudget (a : Levels G) (i : ℕ) {n : Side} (R : Rep G n)
    (point : R.p = a.budget i) (clip : R.clip = (a.params i).clip)
    (upper : R.beta ≤ 2*a.clock.hatBeta i) (ready : LoopReady (a.clock.hatBeta i)) :
    2 * R.exCost (a.params i).paths (a.clock.loopCap i) (a.clock.allowance i) +
      a.clock.forcedAllowance i + R.beta * baseBudget R.clip (a.params i).paths (a.clock.hatCoupling i) +
      4 * Module.finrank ℝ G.Mat * Real.log (16 / a.clock.hatCoupling i) ≤
      fiat G (a.params i) (a.clock.hatBeta i) := by
  let s := a.clock.hatBeta i
  let b := a.params i
  have hs : 1 < s := a.fits.delayed i
  have hs0 := zero_lt_one.trans hs
  have hu : 0 < a.clock.hatCoupling i := inv_pos.mpr (Real.sqrt_pos.mpr hs0)
  have hu' : a.clock.hatCoupling i ≤ 1 := by
    refine inv_le_one_of_one_le₀ ?_
    exact Real.le_sqrt_of_sq_le (by simpa using hs.le)
  have hc : a.clock.allowance i ≤ 1 := Real.rpow_le_one hu.le hu' (by norm_num)
  have hf : a.clock.forcedAllowance i ≤ 1 :=
    Real.exp_le_one_iff.mpr (neg_nonpos.mpr (Real.rpow_nonneg (Real.exp_pos _).le _))
  have hl : a.clock.loopCap i * (a.clock.threshold i)^2 ≤ 1 := by
    refine ready.2.2 _ ((a.fits.thetaRange i).2.trans ?_)
    have hj : (1:ℝ) ≤ a.clock.J i := by
      have ha := a.clock.adm i
      exact_mod_cast (by omega : 1 ≤ a.clock.J i)
    exact (inv_anti₀ zero_lt_one hj).trans inv_one.le
  have he : PathData.loopsPrice R.p R.beta b.paths (a.clock.loopCap i) ≤ 4*b.paths+1 := by
    rw [point]
    unfold PathData.loopsPrice
    apply add_le_add _ hl
    have ht := (a.budget i).threshold_pos
    have hp := b.paths_pos
    refine (mul_le_mul_of_nonneg_right upper (by positivity)).trans ?_
    have h3 : s*(a.budget i).threshold^3 ≤ 1 := ready.1
    have h4 : s*(a.budget i).threshold^4 ≤ 1 := ready.2.1
    change 2*s * _ ≤ _
    linarith only [mul_le_mul_of_nonneg_left h3 hp.le,mul_le_mul_of_nonneg_left h4 hp.le]
  have hy : s*(a.clock.hatCoupling i)^2 = 1 := by
    change s*((Real.sqrt s)⁻¹)^2 = 1
    rw [inv_pow, Real.sq_sqrt hs0.le, mul_inv_cancel₀ hs0.ne']
  have hb : R.beta * baseBudget R.clip b.paths (a.clock.hatCoupling i) ≤
      (Fintype.card PlaqAxes:ℝ) * (b.clip.direct + b.paths^2) := by
    rw [clip]
    have hn : 0 ≤ baseBudget b.clip b.paths (a.clock.hatCoupling i) := by
      unfold baseBudget
      have := b.clip.quadratic_pos
      positivity
    refine (mul_le_mul_of_nonneg_right upper hn).trans_eq ?_
    change 2*s * baseBudget b.clip b.paths (a.clock.hatCoupling i) = _
    unfold baseBudget
    linear_combination (norm := ring) (Fintype.card PlaqAxes:ℝ)*(b.clip.direct+b.paths^2)*hy
  have hlog : Real.log (16/a.clock.hatCoupling i) = Real.log 16 + Real.log s/2 := by
    rw [Real.log_div (by norm_num) hu.ne']
    change Real.log 16 - Real.log (Real.sqrt s)⁻¹ = _
    rw [Real.log_inv, sub_neg_eq_add, Real.log_sqrt hs0.le]
  change 2 * R.exCost b.paths _ _ + _ + R.beta * baseBudget R.clip b.paths _ + _ ≤ fiat G b s
  rw [hlog]
  unfold Rep.exCost fiat
  exact add_le_add (add_le_add (add_le_add
    (mul_le_mul_of_nonneg_left (add_le_add hc he) (by norm_num)) hf) hb) le_rfl

lemma volumeEq (S : Schedule) (i : ℕ) :
    gasVolume S 0 i = (((S.period 0).val : ℝ) * (S.denominator i).val)^4 := by
  rw [gasVolume, site_card, Schedule.side, PNat.mul_coe, Nat.cast_pow, Nat.cast_mul]

lemma denVolume (S : Schedule) (i : ℕ) :
    ((S.denominator i).val : ℝ) ≤ gasVolume S 0 i := by
  have hp : (1:ℝ) ≤ (S.period 0).val := by exact_mod_cast (S.period 0).property
  have hd : (1:ℝ) ≤ (S.denominator i).val := by exact_mod_cast (S.denominator i).property
  rw [volumeEq]
  apply le_trans (le_mul_of_one_le_left (zero_le_one.trans hd) hp)
  simpa only [pow_one] using pow_le_pow_right₀ (one_le_mul_of_one_le_of_one_le hp hd)
    (show 1 ≤ 4 by decide)

lemma lengthVolume (S : Schedule) (h : ℕ) : (h:ℝ)+1 ≤ gasVolume S 0 h := by
  apply le_trans _ (denVolume S h)
  have hden : h+1 ≤ (S.denominator h).val := by
    induction h with
    | zero => exact (S.denominator 0).property
    | succ i ih => exact Nat.succ_le_of_lt (ih.trans_lt (S.den_strict (Nat.lt_succ_self i)))
  exact_mod_cast hden

lemma logVolume (S : Schedule) (i : ℕ) : S.scale i ≤ gasVolume S 0 i := by
  simp only [Schedule.scale, Schedule.a, inv_inv]
  refine le_trans ?_ (denVolume S i)
  have hd : (0:ℝ) < (S.denominator i).val := by exact_mod_cast (S.denominator i).property
  linarith only [Real.log_le_sub_one_of_pos hd]

lemma volumeMono (S : Schedule) : Monotone (gasVolume S 0) := by
  apply monotone_nat_of_le_succ
  intro i
  have h : 0 ≤ gasVolume S 0 i := Nat.cast_nonneg _
  linarith only [gasVolume_step S 0 i, h]

lemma hatRange {a : Levels G81} {i : ℕ} {x : ℝ} (bar : a.clock.bar = x)
    (hx : 1 + G81.slopeConstant ≤ x) (vol : gasVolume a.S 0 i ≤ x) :
    x ≤ a.clock.hatBeta i ∧ a.clock.hatBeta i ≤ x^2 := by
  have h0 : 0 ≤ a.S.scale i := by simpa using shallow_mono a.S (Nat.zero_le i)
  have hi := (logVolume a.S i).trans vol
  have hx0 := h0.trans hi
  have slope : 0 ≤ G81.slopeConstant := om81_slope
  change x ≤ a.clock.bar + G81.slopeConstant * a.S.scale i ∧
    a.clock.bar + G81.slopeConstant * a.S.scale i ≤ x^2
  rw [bar]
  exact ⟨le_add_of_nonneg_right (mul_nonneg slope h0),
    by linarith only [mul_le_mul_of_nonneg_left hi slope, mul_le_mul_of_nonneg_right hx hx0]⟩

variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}
variable {N i : ℕ} {r : ℕ → ℝ} {R : PostRep A 0 i}

lemma radiusEq (A : Alloy X D) (i : ℕ) :
    gasRadius81 A i = A.B.a.clock.hatCoupling i := by
  apply min_eq_right
  have hx : 0 ≤ A.B.a.clock.hatCoupling i :=
    inv_nonneg.mpr (Real.sqrt_nonneg _)
  exact le_mul_of_one_le_right hx (Real.one_le_exp (sq_nonneg _))

set_option maxHeartbeats 2200000 in
lemma safeBill (safe : SafePost A N 0 r i R)
    (ready : LoopReady (A.B.a.clock.hatBeta i)) :
    gasExError A 0 i R + gasVolume A.B.a.S 0 i * A.B.a.clock.forcedAllowance i +
      gasTubeCost A 0 i R (gasRadius81 A i) ≤
        gasVolume A.B.a.S 0 i * fiat G81 (A.B.a.params i) (A.B.a.clock.hatBeta i) := by
  have h := siteBudget A.B.a i R safe.1.point safe.1.clip safe.2.2.1.2 ready
  have hv : 0 ≤ gasVolume A.B.a.S 0 i := Nat.cast_nonneg _
  refine le_trans ?_ (mul_le_mul_of_nonneg_left h hv)
  rw [radiusEq]
  unfold gasExError gasTubeCost gasVolume
  rw [Fintype.card_prod, Fintype.card_fin]
  push_cast
  exact le_of_eq (by ring)

set_option maxHeartbeats 1600000 in
lemma clipLower (safe : SafePost A N 0 r i R) :
    (A.B.a.params i).clip.linear / 2 * (P (A.B.a.clock.hatBeta i))^2 ≤
      R.beta * (R.clip.linear * R.p.threshold^2) := by
  let t := A.B.a.clock.hatBeta i
  have ht : 0 < t := zero_lt_one.trans (A.B.a.fits.delayed i)
  have hr : t * R.p.threshold^2 = (P t)^2 := by
    rw [safe.1.point]
    change t * ((Real.sqrt t)⁻¹ * P t)^2 = (P t)^2
    rw [mul_pow, inv_pow, Real.sq_sqrt ht.le, ← mul_assoc, mul_inv_cancel₀ ht.ne', one_mul]
  rw [safe.1.clip]
  have hl := (A.B.a.params i).clip.tail_pos
  calc
    _ = t/2 * ((A.B.a.params i).clip.linear * R.p.threshold^2) := by
      rw [← hr]; ring
    _ ≤ _ := mul_le_mul_of_nonneg_right safe.2.2.1.1 (by positivity)

end YM.PhysicalNext.Repeat.ClearanceR.NuitGaz
