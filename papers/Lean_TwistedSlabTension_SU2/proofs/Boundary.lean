import Sectors
import Scales

set_option autoImplicit false
noncomputable section

namespace Tension
open Filter
open scoped Topology

/-- Transpose the rectangle before estimating its spectral remainder. -/
private theorem boundary_rect (E : Sector) {A : ℕ} (hA : 1 ≤ A) :
    3 * (A : ℝ) * Real.log (E.top A) - (A : ℝ) * Real.log (E.top (3*A))
      ≤ E.r (3*A) A := by
  have hB : 1 ≤ 3*A := by omega
  have ht := E.Y_low hA hB
  rw [E.sym A (3*A) hA hB, E.form (3*A) A hB hA] at ht
  have hp : 0 < 1 + E.r (3*A) A := by linarith [E.r_nonneg hB hA]
  have hl := Real.log_le_log (pow_pos (E.top_pos A hA) (3*A)) ht
  rw [Real.log_pow, Real.log_mul (pow_pos (E.top_pos (3*A) hB) A).ne' hp.ne',
    Real.log_pow, Nat.cast_mul, Nat.cast_ofNat] at hl
  linarith only [hl, Real.log_le_sub_one_of_pos hp]

private theorem boundary_step {a x y c : ℝ} (ha : 0 < a) (hc : 0 ≤ c)
    (h : 3 * a * x - a * y ≤ c) :
    x / a - c / a^2 ≤ y / (3*a) - c / (3*a)^2 := by
  field_simp
  linarith only [h, hc]

/-- At the stopping length the finite-width cost above the limiting
even slope is controlled by the remainder of the first rectangle. -/
theorem Test.boundary {S : Sectors} {N k d : ℕ} {Lstar H ρ : ℝ}
    {D : Bands S N k Lstar} (h : Test S N k Lstar H ρ D) (hs : Stop ρ d)
    {f : ℝ} (hf : Tendsto (fun M : ℕ => Real.log (S.even.top M)/(M:ℝ)) atTop (𝓝 f)) :
    (↑(d*N) : ℝ) * (Real.log (S.even.top (d*N)) - (↑(d*N) : ℝ)*f) ≤ ρ/4 := by
  obtain ⟨j, hd, hj⟩ := hs
  have hL : d*N = side N j := by rw [hd, side, pow_succ]; ring
  rw [hL]
  have hpos (i : ℕ) : 1 ≤ side N i := by
    have hN := h.size
    have hlarge := side_large N i
    omega
  have hc : 0 ≤ ρ/4 := by linarith [h.rho_pos]
  let b := fun i : ℕ => Real.log (S.even.top (side N i)) / (side N i : ℝ)
  let g := fun i : ℕ => b i - (ρ/4) / (side N i : ℝ)^2
  have step (i : ℕ) (hi : j ≤ i) : g i ≤ g (i+1) := by
    have hr := h.scale i (M := 3 * side N i) (by omega) le_rfl
    have he : 3 * 3^j ≤ (3 : ℕ)^(i+1) := by
      rw [mul_comm, ← pow_succ]
      exact Nat.pow_le_pow_right (by decide) (by omega)
    have ht := hr.trans ((pow_le_pow_of_le_one (by norm_num : (0 : ℝ) ≤ 1/2)
      (by norm_num) he).trans hj)
    have ha : (0 : ℝ) < side N i := by exact_mod_cast (show 0 < side N i from hpos i)
    unfold g b
    rw [side_step, Nat.cast_mul, Nat.cast_ofNat]
    exact boundary_step ha hc ((boundary_rect S.even (hpos i)).trans ht)
  have lower (i : ℕ) (hi : j ≤ i) : g j ≤ g i := by
    induction i, hi using Nat.le_induction with
    | base => exact le_rfl
    | succ i hi ih => exact ih.trans (step i hi)
  have ht : Tendsto (side N) atTop atTop := by
    have large (i : ℕ) : i + 1 ≤ side N i := by
      induction i with
      | zero => exact hpos 0
      | succ i ih => rw [side_step]; omega
    refine tendsto_atTop.2 fun m => ?_
    filter_upwards [eventually_ge_atTop m] with i hi
    exact (hi.trans (Nat.le_succ i)).trans (large i)
  -- Drop the nonnegative correction at the far end before taking the limit.
  have hb : Tendsto b atTop (𝓝 f) := hf.comp ht
  have hlim : g j ≤ f := by
    apply ge_of_tendsto hb
    filter_upwards [eventually_ge_atTop j] with i hi
    exact (lower i hi).trans (sub_le_self _ (div_nonneg hc (sq_nonneg _)))
  have ha : (0 : ℝ) < side N j := by exact_mod_cast (show 0 < side N j from hpos j)
  unfold g b at hlim
  field_simp at hlim
  linarith only [hlim]

end Tension
