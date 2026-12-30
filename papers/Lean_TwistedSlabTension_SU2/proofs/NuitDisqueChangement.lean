import NuitGazFamille

/-!
The four readings are bounded by exp(184*x) in product, with x=81*B.
The cutoff is chosen before the comparison to ensure that the fine
defect has the same exponential order as the penalized noise. The
positive reference mass is bounded using the Wilson floor from A.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open RG.Shoot RG.Supply Org Roost Legato TwistedSlab
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

lemma delayed {x : ℝ} {J : ℕ} (hj : ⌈200*x / Real.log 3⌉₊ ≤ J) :
    (1/3 : ℝ)^J ≤ Real.exp (-200*x) := by
  have hp : 0 < Real.log 3 := Real.log_pos (by norm_num)
  have he : 200*x / Real.log 3 ≤ (J:ℝ) :=
    (Nat.le_ceil _).trans (Nat.cast_le.mpr hj)
  have hj' := (div_le_iff₀ hp).mp he
  rw [one_div, inv_pow, ← Real.exp_log (by norm_num : (0:ℝ) < 3),
    ← Real.exp_nat_mul, ← Real.exp_neg, Real.exp_le_exp]
  linarith

lemma leak_price {x M q V : ℝ} {J h : ℕ} (hx : 0 < x) (hM : 0 < M) (hq : 0 < q)
    (_hv : 0 ≤ V) (hv' : V ≤ x) (hj : ⌈200*x / Real.log 3⌉₊ ≤ J)
    (he : 14 * (4*M/q) * x * Real.exp (-x/2) ≤ Real.exp (-x/4)/2) :
    Real.exp (184*x) * (2 * (6*M * (V * Real.exp (-x/2)) * (1/3)^J +
      8*M * (V * Real.exp (-401*x/2)) * (1/3)^h)) ≤ Real.exp (-x/4)/2 * (q/2) := by
  have hh : (1/3:ℝ)^h ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  calc
    _ ≤ Real.exp (184*x) * (2 * (6*M * (x * Real.exp (-x/2)) * Real.exp (-200*x) +
        8*M * (x * Real.exp (-401*x/2)) * 1)) := by
      have hdel := delayed hj
      gcongr
    _ = 28*M*x * Real.exp (184*x + (-401*x/2)) := by
      rw [show -401*x/2 = -x/2 + -200*x by ring, Real.exp_add, Real.exp_add, Real.exp_add]
      ring
    _ ≤ 28*M*x * Real.exp (-x/2) := by
      apply mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr _) (by positivity)
      linarith
    _ = (14 * (4*M/q) * x * Real.exp (-x/2)) * (q/2) := by field_simp; ring
    _ ≤ _ := mul_le_mul_of_nonneg_right he (by positivity)

variable {s : Sheet G81} {D : Rolls s}

theorem weighted_loss (θ : Protection D) {M : ℝ} (hM : 0 < M) (C : ℝ)
    (k m : ℕ) {M' q : ℝ} (hm : 0 < M') (hq : 0 < q) :
    ∀ᶠ B : ℝ in atTop, ∀ b h : ℕ, ∀ (H : YM.RG.History G81)
      (E : GasEngine H.levels H), Profile81 θ M C k m (81*B) b h H E →
      ∀ J : ℕ, max h ⌈200*(81*B) / Real.log 3⌉₊ ≤ J →
        Real.exp (184*81*B) * (2 * gasLeak81 H J h M') ≤
          gasP81 H J 0 0 * (q/2) := by
  let C' := max (((m:ℝ)+1)*C) (((D.L s.first).val:ℝ)^4)
  filter_upwards [bar81.eventually (eventually_ge_atTop (1:ℝ)),
    bar81.eventually (NuitGaz.uniform (s.profile s.first) C' M 1 k one_pos),
    bar81.eventually (NuitGaz.expLeak (4*M'/q))]
    with B hx hu he
  intro b h H E pf J hJ
  have bnd : (b:ℝ) ≤ C'*(Real.log (81*B))^k ∧
      ((b:ℝ)*((D.L s.first).val:ℝ)^h)^4 ≤ C'*(81*B) /
        Real.exp ((Real.log (Real.log (81*B)))^2) := profile81_bounds hx pf
  obtain ⟨_,_,_,_,_,hw,_,wr⟩ := pf
  have box := NuitGaz.boxOfWait E hw bnd.1 bnd.2
  have hl := (NuitGaz.logVolume E.A.B.a.S h).trans (NuitGaz.volBound hu box le_rfl).1
  have hs : E.A.B.a.S.scale h ≤ 4*E.A.B.a.clock.bar := by
    rw [box.bar]; linarith
  obtain ⟨_,_,_,_,_,_,all⟩ := wr J h (le_max_left _ _ |>.trans hJ) hs
  obtain ⟨_,low,_⟩ := all 0 0
  have floor := NuitGaz.floor hu box E.N J
  have h0 := NuitGaz.leak hu box hM E.N J 0
  have hp : Real.exp (-(81*B)/4)/2 ≤ gasP81 H J 0 0 := by
    rw [E.history] at low h0
    linarith only [floor, low, h0.2]
  have hv : ((H.S.period 0).val:ℝ)^4 ≤ 81*B := by
    have hh := (NuitGaz.volBound hu box (Nat.zero_le h)).1
    rw [E.levels, NuitGaz.volZero] at hh
    exact hh
  refine le_trans ?_ (mul_le_mul_of_nonneg_right hp (by positivity : 0 ≤ q/2))
  unfold gasLeak81
  rw [hw.bar, mul_assoc (184:ℝ) 81 B]
  exact leak_price hu.pos hm hq (by positivity) hv
    (le_max_right _ _ |>.trans hJ) he

#print axioms weighted_loss
end Disk.Engine
