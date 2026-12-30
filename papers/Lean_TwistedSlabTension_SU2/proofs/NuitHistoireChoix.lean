import GasMultiple
import YM.Copies.Course

/-!
One period, one observation level, one selected history for all cutoffs.
The integer multiple can be fixed after the initial sheet and rolls.
All bounds use the **actual** first side, including this multiplier.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire
open Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
open Legato
set_option maxRecDepth 8192

/-- The growth estimate from YM.Copies.Pont. -/
private lemma preStart (A : ℕ) : ∀ᶠ x : ℝ in atTop,
    (Real.log x)^(4*A) * mon x^4 * (Real.sqrt x)⁻¹ ≤ Real.exp (-(Real.log x)/4) := by
  have h1 : (fun u : ℝ => (4*A:ℝ)*u + 4*u^2) =o[atTop] Real.exp := by
    have a1 := (Real.isLittleO_pow_exp_atTop (n := 1)).const_mul_left (4*A:ℝ)
    have a2 := (Real.isLittleO_pow_exp_atTop (n := 2)).const_mul_left (4:ℝ)
    simpa using a1.add a2
  have h2 := h1.bound (c := 1/4) (by norm_num)
  have h3 := (Real.tendsto_log_atTop.comp Real.tendsto_log_atTop).eventually h2
  filter_upwards [h3, eventually_gt_atTop 0, Real.tendsto_log_atTop.eventually_ge_atTop 1] with x h hx hL
  have hL0 : 0 < Real.log x := by linarith
  have e1 : (Real.log x)^(4*A) = Real.exp ((4*A:ℝ) * Real.log (Real.log x)) := by
    have := Real.exp_nat_mul (Real.log (Real.log x)) (4*A)
    rw [Real.exp_log hL0] at this
    rw [← this]; push_cast; rfl
  have e2 : mon x^4 = Real.exp (4*(Real.log (Real.log x))^2) := by
    unfold mon; rw [← Real.exp_nat_mul]; norm_num
  have e3 : (Real.sqrt x)⁻¹ = Real.exp (-(Real.log x/2)) := by
    rw [Real.exp_neg, Real.exp_half, Real.exp_log hx]
  rw [e1, e2, e3, ← Real.exp_add, ← Real.exp_add]
  apply Real.exp_le_exp.mpr
  simp only [Function.comp_apply, Real.norm_eq_abs, Real.exp_log hL0, abs_of_pos hL0] at h
  have := le_abs_self ((4*A:ℝ)*Real.log (Real.log x) + 4*(Real.log (Real.log x))^2)
  linarith

theorem smallStart (C : ℝ) (k : ℕ) :
    ∀ᶠ x : ℝ in atTop, ∀ b : ℕ, (b:ℝ) ≤ C * (Real.log x)^k →
      (b:ℝ)^4 ≤ x / mon x := by
  filter_upwards [preStart k, eventually_ge_atTop (1:ℝ),
    eventually_ge_atTop ((C^4)^2)] with x he hx hc
  intro b hb
  have hx0 := zero_lt_one.trans_le hx
  have hl := Real.log_nonneg hx
  have hm : 1 ≤ mon x := Real.one_le_exp (sq_nonneg _)
  have hs : C^4 ≤ Real.sqrt x := Real.le_sqrt_of_sq_le hc
  have he' : (Real.log x)^(4*k) * mon x^4 ≤ Real.sqrt x := by
    have hu := he.trans (Real.exp_le_one_iff.mpr (by linarith : -(Real.log x)/4 ≤ 0))
    rwa [← div_eq_mul_inv, div_le_one (Real.sqrt_pos.mpr hx0)] at hu
  apply (le_div_iff₀ (show 0 < mon x from Real.exp_pos _)).mpr
  calc
    _ ≤ (C * (Real.log x)^k)^4 * mon x^4 :=
      mul_le_mul (pow_le_pow_left₀ (Nat.cast_nonneg _) hb 4)
        (by simpa using pow_le_pow_right₀ hm (show 1 ≤ 4 by decide))
        (zero_le_one.trans hm) (by positivity)
    _ = C^4 * ((Real.log x)^(4*k) * mon x^4) := by
      rw [mul_pow, ← pow_mul, Nat.mul_comm k 4, mul_assoc]
    _ ≤ Real.sqrt x * Real.sqrt x :=
      mul_le_mul hs he' (mul_nonneg (by positivity) (by positivity)) (Real.sqrt_nonneg _)
    _ = _ := Real.mul_self_sqrt hx0.le

/-- Fourth powers avoid a choice of real fourth root. -/
theorem crossing {t : ℝ} {b L : ℕ} (hb : 1 ≤ b) (hL : 3 ≤ L) (hs : (b:ℝ)^4 ≤ t) :
    ∃ h : ℕ, t ≤ ((b:ℝ)*(L:ℝ)^h)^4 ∧
      ((b:ℝ)*(L:ℝ)^h)^4 ≤ (L:ℝ)^4 * t ∧
      ∀ i < h, ((b:ℝ)*(L:ℝ)^i)^4 < t := by
  have hb' : (1:ℝ) ≤ b := by exact_mod_cast hb
  have hl : (1:ℝ) < L := by exact_mod_cast (show 1 < L by omega)
  have ex : ∃ h : ℕ, t ≤ ((b:ℝ)*(L:ℝ)^h)^4 := by
    obtain ⟨i,hi⟩ := pow_unbounded_of_one_lt t hl
    have ho := one_le_pow₀ (n := i) hl.le
    have hbi := le_mul_of_one_le_left (zero_le_one.trans ho) hb'
    refine ⟨i, hi.le.trans (hbi.trans ?_)⟩
    simpa using pow_le_pow_right₀ (ho.trans hbi) (show 1 ≤ 4 by decide)
  let h := Nat.find ex
  have prior (i : ℕ) (hi : i < h) : ((b:ℝ)*(L:ℝ)^i)^4 < t :=
    lt_of_not_ge (Nat.find_min ex hi)
  refine ⟨h, Nat.find_spec ex, ?_, prior⟩
  cases h' : h with
  | zero =>
    simp only [pow_zero,mul_one]
    exact hs.trans (le_mul_of_one_le_left (le_trans (by positivity) hs) (one_le_pow₀ hl.le))
  | succ i =>
    have hp := prior i (by omega)
    rw [pow_succ (L:ℝ) i, ← mul_assoc, mul_pow, mul_comm _ ((L:ℝ)^4)]
    exact mul_le_mul_of_nonneg_left hp.le (by positivity)

variable {s : Sheet G81} {D : Rolls s}

def Window (D : Rolls s) (x : ℝ) (b h : ℕ) : Prop :=
  let L : ℝ := (D.L s.first).val
  x / mon x ≤ ((b:ℝ)*L^h)^4 ∧ ((b:ℝ)*L^h)^4 ≤ L^4 * (x / mon x) ∧
    ∀ i < h, ((b:ℝ)*L^i)^4 < x / mon x

theorem Window.ceiling {x : ℝ} {b h : ℕ} (hw : Window D x b h) :
    ((b:ℝ) * ((D.L s.first).val:ℝ)^h)^4 ≤
      ((D.L s.first).val:ℝ)^4 * x / Real.exp ((Real.log (Real.log x))^2) := by
  rw [mul_div_assoc]
  exact hw.2.1

theorem Window.side {θ : Protection D} {x : ℝ} {b h : ℕ} {H : History G81}
    (hw : Window D x b h) (g : GasWaitResult θ x b (h+1) H) :
    x / mon x ≤ ((H.S.side h 0).val : ℝ)^4 ∧
      ((H.S.side h 0).val : ℝ)^4 ≤ ((D.L s.first).val:ℝ)^4 * x / mon x := by
  have hside : (H.S.side h 0).val = (H.S.period 0).val * (H.S.denominator h).val :=
    PNat.mul_coe _ _
  have den : (H.S.denominator h).val = (D.L s.first).val ^ h :=
    g.initial.denominator h (Nat.le_succ h)
  rw [hside, g.period, den, Nat.cast_mul, Nat.cast_pow]
  exact ⟨hw.1,hw.ceiling⟩

set_option maxHeartbeats 4800000 in
theorem common :
    ∃ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (M C : ℝ) (k : ℕ),
      s.kernel.penalty = 401 ∧ 0 < M ∧ 0 < C ∧ ∀ m : ℕ, ∀ᶠ x : ℝ in atTop,
      ∃ (b h : ℕ) (H : History G81) (E : GasEngine H.levels H),
        4 ∣ b ∧ (m+1) ∣ b ∧ 100 * (Real.log x)^2 ≤ (b:ℝ) ∧
        (b:ℝ) ≤ (((m:ℝ)+1)*C) * (Real.log x)^k ∧ Window D x b h ∧
        GasWaitResult θ x b (h+1) H ∧ SmallNoise81 x H ∧ WilsonReturn81 E.A E.N M := by
  obtain ⟨s,D,θ,M,C,k,hp,hm,hc,run⟩ := postingGasWilsonMul81
  refine ⟨s,D,θ,M,C,k,hp,hm,hc,fun m => ?_⟩
  filter_upwards [run m, smallStart (((m:ℝ)+1)*C) k, eventually_gt_atTop (1:ℝ)]
    with x hx hs he
  obtain ⟨n,hd,lo,hi,go⟩ := hx
  let b := (m+1)*n
  have b1 : (n:ℝ) ≤ b := by exact_mod_cast Nat.le_mul_of_pos_left n (Nat.succ_pos m)
  have b2 := lo.trans b1
  have b3 : 1 ≤ b := by
    have hl := Real.log_pos he
    have hb : (0:ℝ) < b := lt_of_lt_of_le (by positivity) b2
    exact_mod_cast hb
  have b4 : (b:ℝ) ≤ (((m:ℝ)+1)*C) * (Real.log x)^k := by
    unfold b
    push_cast
    rw [mul_assoc]
    exact mul_le_mul_of_nonneg_left hi (by positivity)
  obtain ⟨h,hw⟩ := crossing b3 (D.large s.first).size (hs b b4)
  obtain ⟨H,E,g,sm,wr⟩ := go (h+1)
  exact ⟨b,h,H,E,dvd_mul_of_dvd_right hd _,dvd_mul_right _ _,b2,b4,hw,g,sm,wr⟩

theorem refinement {H : History G81} (sel : H.Selected) :
    (∀ j, 1 ≤ (H.S.denominator j).val ∧ 0 < H.β j 0 j / 81) ∧
    Tendsto (fun j => (H.S.denominator j).val) atTop atTop ∧
    Tendsto (fun j => H.β j 0 j / 81 / Real.log (H.S.denominator j).val)
      atTop (𝓝 (11 / (3 * Real.pi ^ 2))) := by
  refine ⟨fun j => ⟨(H.S.denominator j).property,?_⟩, H.S.den_strict.tendsto_atTop, ?_⟩
  · have hh := H.levels.fits.delayed j
    have hi := (sel.represents j 0 j le_rfl).band.1
    exact div_pos (by linarith only [hi,hh]) (by norm_num)
  · have ht := coupling_law sel 0
    rw [show Fintype.card Om = 81 by rw [Fintype.card_prod, ZMod.card]] at ht
    exact_mod_cast ht

#print axioms common
#print axioms refinement
end YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire
