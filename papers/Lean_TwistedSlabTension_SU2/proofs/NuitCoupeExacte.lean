import NuitCoupeUniforme
import NuitCoupeTaille
import NuitCoupeMasque

set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


lemma residual (T : Stage) {x b V δ : ℝ} (hx : 0 < x)
    (hv : 0 ≤ V) (hvx : V ≤ x) (hb : 0 ≤ b) (hb' : b ≤ 2*x^2)
    (hΛ : Λ ≤ x^2) (hd : δ ≤ x ^ (-(11:ℝ)/10)) :
    V * (price T.paths Λ b * Real.exp (-(T.width * length T x)) + δ)
      ≤ factor T / x + x ^ (-(1:ℝ)/10) := by
  have ht := T.paths_pos
  have hf : 0 ≤ factor T := by unfold factor; positivity
  have hp := mul_le_mul (price_bound T hb hb' hΛ) (exp_length T hx)
    (Real.exp_pos _).le (by positivity)
  calc
    _ ≤ V * (factor T * x^2 * (x^4)⁻¹ + x ^ (-(11:ℝ)/10)) :=
      mul_le_mul_of_nonneg_left (add_le_add hp hd) hv
    _ ≤ x * (factor T * x^2 * (x^4)⁻¹ + x ^ (-(11:ℝ)/10)) :=
      mul_le_mul_of_nonneg_right hvx (by positivity)
    _ = _ := by
      rw [mul_add,mul_comm x (x ^ (-(11:ℝ)/10)), ← Real.rpow_add_one hx.ne',
        show -(11:ℝ)/10 + 1 = -1/10 by norm_num]
      apply congrArg (· + x ^ (-(1:ℝ)/10))
      field_simp

structure Confined (Q : Rep G n) (Z q r : ℝ) (m : ℕ) : Prop where
  range : (radius Q.clip Q.p m : ℝ) ≤ r
  meas : Measurable (cut Q Z m)
  approx : ∀ U, |(Real.log Z - Q.exponent U) - cut Q Z m U| ≤ q
  lower : ∃ K : ℝ, ∀ x U, K ≤ loc Q m x U
  measLoc : ∀ x, Measurable (loc Q m x)
  localize : ∀ x U V g, Agrees (box x (radius Q.clip Q.p m)) (Lattice.gauge g U) V →
    loc Q m x U = loc Q m x V

lemma confined (Q : Rep G n) (T : Stage) (Z : ℝ) {x q δ w : ℝ}
    (hx : 2 ≤ x) (hl : 1 ≤ Real.log x)
    (hvx : (Fintype.card (Site n) : ℝ) ≤ x)
    (hc : Q.clip = T.clip) (hth : x⁻¹ ≤ Q.p.threshold)
    (h : Q.Lawful T.width T.paths Λ δ w)
    (hb : 0 ≤ Q.beta) (hb' : Q.beta ≤ 2*x^2)
    (hΛ : Λ ≤ x^2) (hd : δ ≤ x ^ (-(11:ℝ)/10))
    (hq : factor T / x + x ^ (-(1:ℝ)/10) ≤ q) :
    Confined Q Z q (extent T * Real.log x) (length T x) := by
  refine ⟨?_,cut_meas ..,?_,bounded_below Q h.paths hb _, loc_meas Q _,loc_agrees Q h.paths _⟩
  · rw [hc]
    exact extent_bound T Q.p hx hl hth
  · intro U
    exact (cut_cost h Z _ U).trans ((residual T (by linarith : 0 < x)
      (Nat.cast_nonneg _) hvx hb hb' hΛ hd).trans hq)

#print axioms confined
end Disk.Cut
