import NuitAireDDyades

/-!
The terminal reflection contributes the factor four once. It disappears
as the width grows. The two limits will be taken in their physical order.
-/
set_option autoImplicit false
noncomputable section
namespace Area
open Filter
open scoped Topology
set_option maxHeartbeats 600000
variable {S : Tension.Sectors} {w : Readout} {u v M t : ℕ}

def layers (p : ℕ) := 2^(p+1:ℕ)
lemma layers_pos (p : ℕ) : 0 < layers p := by unfold layers; positivity

theorem span_grows (hu : 0 < u) : Tendsto (span u) atTop atTop := by
  apply StrictMono.tendsto_atTop
  apply strictMono_nat_of_lt_succ
  intro p
  rw [span_step]
  unfold span
  exact Nat.mul_lt_mul_of_pos_left (by omega) (by positivity)

theorem layers_grow : Tendsto (fun p => (layers p : ℝ)) atTop atTop := by
  have hh : Tendsto layers atTop atTop := by
    change Tendsto (fun p : ℕ => 2^(p+1:ℕ) : ℕ → ℕ) atTop atTop
    simpa only [span,Nat.mul_one] using
      (show Tendsto (fun p => span 1 p) atTop atTop from span_grows (by decide))
  exact tendsto_natCast_atTop_atTop.comp hh

theorem ratio_cost (S : Tension.Sectors) (hm : 1 ≤ M) (ht : 1 ≤ t) :
    Real.log (S.odd.Y M t / S.even.Y M t) ≤
      -(t:ℝ) * S.gap M + Real.log (1 + S.odd.r M 1) := by
  have hi := S.odd.r_nonneg hm ht
  have hj := S.even.r_nonneg hm ht
  have ho : Real.log (1 + S.odd.r M t) ≤ Real.log (1 + S.odd.r M 1) :=
    Real.log_le_log (by positivity) (add_le_add_right (S.odd.anti hm le_rfl ht) _)
  have he : 0 ≤ Real.log (1 + S.even.r M t) := Real.log_nonneg (by linarith)
  rw [Real.log_div (S.odd.Y_pos hm ht).ne' (S.even.Y_pos hm ht).ne',
      S.odd.log_form hm ht,S.even.log_form hm ht,Tension.Sectors.gap]
  linarith only [ho,he]

lemma Mirrors.rect (h : Mirrors S w) (hu : 0 < u) (hv : 0 < v) (p q : ℕ) :
    |w u v (span u p) (span v q)| ≤ Real.exp
      (Real.log 4/(layers p:ℝ) - S.gap (span u p) / ((span u p:ℕ):ℝ) * ((u:ℝ)*v) +
        (Real.log (1 + S.odd.r (span u p) 1) / (layers p:ℝ)) / (layers q:ℝ)) := by
  have hp := layers_pos p
  have hq := layers_pos q
  have hm := hu.trans (span_gt hu p)
  have ht := hv.trans (span_gt hv q)
  have h0 := S.odd.Y_pos hm ht
  have h1 := S.even.Y_pos hm ht
  apply le_of_pow_le_pow_left₀ (Nat.mul_pos hp hq).ne' (Real.exp_pos _).le
  refine (h.iterate hu hv p q).trans ?_
  rw [← Real.exp_nat_mul]
  have hb : 0 < (4:ℝ) ^ (2^(q+1) : ℕ) * (S.odd.Y (span u p) (span v q) /
      S.even.Y (span u p) (span v q)) := by positivity
  apply (Real.log_le_log_iff hb (Real.exp_pos _)).mp
  rw [Real.log_mul (by positivity) (by positivity),Real.log_pow,Real.log_exp]
  refine (add_le_add_right (ratio_cost S hm ht) _).trans (le_of_eq ?_)
  rw [show (span u p : ℝ) = (layers p : ℝ)*(u:ℝ) by simp only [span,layers,Nat.cast_mul],
      show (span v q : ℝ) = (layers q : ℝ)*(v:ℝ) by simp only [span,layers,Nat.cast_mul]]
  rw [Nat.cast_mul]
  change (layers q:ℝ) * _ + _ = _
  field_simp
  ring

#print axioms Mirrors.rect
end Area
