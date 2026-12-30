import GasEngine

/-!
# An arbitrarily long initial stage at a fixed first period

The estimate of the initial bill is that of Copies.Moteur.smallTorusWith.
Choose the period before the number of requested iterations. The initial
stage waits until the scale is at least ℓ times the logarithm of its block.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.Legato

open Lattice RG RG.Supply Wilson
open scoped Topology BigOperators Classical

variable {G : Gauge} {s : Sheet G} {D : Rolls s} {θ : Protection D} {V : Delays θ}

/-- The first ℓ steps all use the same block, including the step ending at ℓ. -/
structure GasInitial (D : Rolls s) (a : Levels G) (ℓ : ℕ) : Prop where
  stage : ∀ i ≤ ℓ, a.clock.J i = s.first
  block : ∀ i < ℓ, a.S.block i = D.L s.first
  denominator : ∀ i ≤ ℓ, (a.S.denominator i).val = (D.L s.first).val ^ i
  scale : ∀ i ≤ ℓ, a.S.scale i = (i : ℝ) * Real.log (D.L s.first).val

def gasWait (Z : Bar V) (ℓ : ℕ) : Wait Z :=
  ⟨fun j => if j = s.first then (ℓ : ℝ) * Real.log (D.L s.first).val else 0,
    fun _ _ => 0, fun _ => by simp, 0⟩

lemma gasInitial_paid {Z : Bar V} {ℓ : ℕ} {a : Levels G}
    (ha : Paid (gasWait Z ℓ) a) : GasInitial D a ℓ := by
  obtain ⟨k,hk,_,hrun⟩ := ha.run s.first le_rfl
  have hend : a.clock.J k = s.first := hrun k (Nat.sub_le _ _) (Nat.le_add_right _ _)
  have hj (i : ℕ) (hi : i ≤ k) : a.clock.J i = s.first :=
    le_antisymm ((a.fits.mono hi).trans hend.le)
      (ha.firstZero.ge.trans (a.fits.mono (Nat.zero_le i)))
  have hb (i : ℕ) (hi : i < k) : a.S.block i = D.L s.first := by
    calc
      _ = a.clock.factor (a.clock.J (i+1)) := (a.fits.sameFactor i).symm
      _ = D.L s.first := by rw [ha.lengths, hj (i+1) hi]
  have hd (i : ℕ) (hi : i ≤ k) :
      (a.S.denominator i).val = (D.L s.first).val ^ i := by
    induction i with
    | zero => exact (pow_zero (D.L s.first).val).symm
    | succ i ih =>
      rw [Schedule.denominator, PNat.mul_coe, hb i hi, ih (by omega), pow_succ]
  have ht (i : ℕ) (hi : i ≤ k) :
      a.S.scale i = (i : ℝ) * Real.log (D.L s.first).val := by
    simp only [Schedule.scale, Schedule.a, inv_inv, hd i hi, Nat.cast_pow, Real.log_pow]
  have hready : (gasWait Z ℓ).readyHere s.first =
      (ℓ : ℝ) * Real.log (D.L s.first).val := by simp [gasWait]
  rw [hready, ht k le_rfl] at hk
  have hlarge : 1 < (D.L s.first).val :=
    lt_of_lt_of_le (by norm_num : (1 : ℕ) < 3) (D.large s.first).size
  have hpos : 0 < Real.log (D.L s.first).val := Real.log_pos (by exact_mod_cast hlarge)
  have hle : (ℓ : ℝ) ≤ k := le_of_mul_le_mul_right hk hpos
  have hℓ : ℓ ≤ k := by exact_mod_cast hle
  exact ⟨fun i hi => hj i (hi.trans hℓ), fun i hi => hb i (lt_of_lt_of_le hi hℓ),
    fun i hi => hd i (hi.trans hℓ), fun i hi => ht i (hi.trans hℓ)⟩

/-- All data for one history. The sheet, rolls and protection have been
chosen before x. The requested duration may depend on the exact side b. -/
structure GasWaitResult (θ : Protection D) (x : ℝ) (b ℓ : ℕ) (H : History G) : Prop where
  selected : H.Selected
  engine : Nonempty (GasEngine H.levels H)
  bar : H.levels.clock.bar = x
  penalty : H.levels.clock.kernel.penalty = 401
  period : (H.S.period 0).val = b
  first : H.levels.clock.J 0 = s.first
  stage : H.levels.clock.stage = s.profile
  theta : H.levels.clock.theta = θ.theta
  lengths : H.levels.clock.factor = D.L
  initial : GasInitial D H.levels ℓ

set_option maxHeartbeats 1800000 in
/-- The extra multiplier m+1 permits divisibility requirements fixed after
the rolls. Taking m = 0 gives the original side bound. -/
theorem smallTorusGasWaitMul (hG : G.Simple) :
    ∃ (s : Sheet G) (D : Rolls s) (θ : Protection D) (C x₁ : ℝ) (A : ℕ),
      s.kernel.penalty = 401 ∧ 0 < C ∧
      ∀ x : ℝ, x₁ ≤ x → ∃ b : ℕ, 4 ∣ b ∧
        100 * (Real.log x)^2 ≤ (b : ℝ) ∧ (b : ℝ) ≤ C * (Real.log x)^A ∧
        ∀ m ℓ : ℕ, ∃ H : History G, GasWaitResult θ x ((m+1)*b) ℓ H := by
  obtain ⟨s,D,θ,V,hs,h⟩ := everyPaidLevelGas hG (b := 401) (by norm_num)
  obtain ⟨x₀,hx₀⟩ := Bar.every V
  obtain ⟨C,hC,hbill⟩ := Bar.bill_poly V (Gauge.slopeConstant_pos hG) s.first
  refine ⟨s,D,θ,4*C+8,max x₀ (Real.exp 1),2*(V.growth s.first+1),hs,by positivity,fun x hx => ?_⟩
  obtain ⟨Z,rfl⟩ := hx₀ x ((le_max_left _ _).trans hx)
  have hxe : Real.exp 1 ≤ Z.value := (le_max_right _ _).trans hx
  have hq : 1 ≤ Real.log Z.value := by
    rw [show (1:ℝ) = Real.log (Real.exp 1) from (Real.log_exp 1).symm]
    exact Real.log_le_log (Real.exp_pos _) hxe
  let R : ℝ := C * (Real.log Z.value)^(2*(V.growth s.first+1))
  have hR0 : 0 ≤ R := by positivity
  let K : ℕ := ⌈R⌉₊
  have hK : ∀ y : ℝ, 0 ≤ y → (Z.bill s.first y : ℝ) ≤ K * Real.exp y := fun y hy =>
    (hbill Z hxe y hy).trans (mul_le_mul_of_nonneg_right (Nat.le_ceil R) (Real.exp_pos y).le)
  have hper' : ((4*(K+1) : ℕ) : ℝ) = 4*((K:ℝ)+1) := by push_cast <;> ring
  refine ⟨4*(K+1), ⟨K+1,rfl⟩, ?_, ?_, ?_⟩
  · rw [hper']
    have h0 := hK 0 le_rfl
    rw [Real.exp_zero, mul_one] at h0
    have h1 : 100 * (Real.log Z.value)^2 ≤ (Z.bill s.first 0 : ℝ) := by
      have hc : (Real.log Z.value)^2 ≤ (Nat.ceil ((Real.log Z.value)^2) : ℝ) := Nat.le_ceil _
      have : 100 * Nat.ceil ((Real.log Z.value)^2) ≤ Z.bill s.first 0 := by
        unfold Bar.bill; simp only [mul_zero, add_zero]; omega
      have h2 : (100 * (Nat.ceil ((Real.log Z.value)^2) : ℝ)) ≤ (Z.bill s.first 0 : ℝ) := by exact_mod_cast this
      linarith
    linarith [Nat.cast_nonneg (α := ℝ) K]
  · rw [hper']
    have h1 : (K:ℝ) ≤ R + 1 := (Nat.ceil_lt_add_one hR0).le
    have h2 : 1 ≤ (Real.log Z.value)^(2*(V.growth s.first+1)) := one_le_pow₀ hq
    calc
      _ ≤ 4*(R+1+1) := by linarith
      _ ≤ (4*C+8) * (Real.log Z.value)^(2*(V.growth s.first+1)) := by simp only [R]; nlinarith
  · intro m ℓ
    let K' : ℕ := m*(K+1) + K
    have hKK : K ≤ K' := Nat.le_add_left _ _
    have hK' (y : ℝ) (hy : 0 ≤ y) : (Z.bill s.first y : ℝ) ≤ K' * Real.exp y :=
      (hK y hy).trans (mul_le_mul_of_nonneg_right (by exact_mod_cast hKK) (Real.exp_pos y).le)
    obtain ⟨a,ha,hdiv,hper,hbar⟩ := (gasWait Z ℓ).engineSmall hG K' hK'
    obtain ⟨H,rfl,hH,hE⟩ := h Z (gasWait Z ℓ) a ha hdiv
    refine ⟨H,⟨hH,hE,hbar,(congr_arg KernelChoices.penalty ha.kernel).trans hs,?_,
      ha.firstZero,ha.stage,ha.theta,ha.lengths,gasInitial_paid ha⟩⟩
    change (H.levels.S.period 0).val = _
    rw [hper]
    change 4*(0+K'+1) = _
    unfold K'
    ring

/-- At each sufficiently large bar the same side works for every duration. -/
theorem smallTorusGasWait (hG : G.Simple) :
    ∃ (s : Sheet G) (D : Rolls s) (θ : Protection D) (C x₁ : ℝ) (A : ℕ),
      s.kernel.penalty = 401 ∧ 0 < C ∧
      ∀ x : ℝ, x₁ ≤ x → ∃ b : ℕ, 4 ∣ b ∧
        100 * (Real.log x)^2 ≤ (b : ℝ) ∧ (b : ℝ) ≤ C * (Real.log x)^A ∧
        ∀ ℓ : ℕ, ∃ H : History G, GasWaitResult θ x b ℓ H := by
  obtain ⟨s,D,θ,C,x₁,A,hs,hC,h⟩ := smallTorusGasWaitMul hG
  refine ⟨s,D,θ,C,x₁,A,hs,hC,fun x hx => ?_⟩
  obtain ⟨b,hb,hlo,hhi,hH⟩ := h x hx
  refine ⟨b,hb,hlo,hhi,fun ℓ => ?_⟩
  simpa only [zero_add, one_mul] using hH 0 ℓ

end YM.PhysicalNext.Repeat.Legato
