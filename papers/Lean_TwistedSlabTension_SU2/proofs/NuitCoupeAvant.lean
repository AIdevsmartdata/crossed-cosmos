import Assembler
import Slope
import Scales

/-!
The even spectral test uses the cubic inequality alone. We separate out
the argument from Scales so that it applies also before the disk cutoff.
-/
set_option autoImplicit false
noncomputable section
namespace Tension
variable {S : Sectors} {N : ℕ}

theorem prefix_scale (hN : 1 ≤ N) (hcub : S.even.Y (3*N) (9*N) ^ 3 ≤ (23/20 : ℝ) * S.even.Y (9*N) (9*N)) (j : ℕ) {M : ℕ}
    (hM : side N j ≤ M) (hM' : M ≤ 3 * side N j) :
    S.even.r M (side N j) ≤ (1/2 : ℝ) ^ (3^(j+1)) := by
  let n := 3*N
  have hn : 1 ≤ n := by unfold n; have := hN; omega
  have h3 : 1 ≤ 3*n := by omega
  have hu : 3*n = 9*N := by unfold n; ring
  let a := S.even.Y n (3*n) ^ 3
  let b := S.even.Y (3*n) (3*n)
  have hb : 0 < b := S.even.Y_pos h3 h3
  have hab : b ≤ a := by
    have hc := Triplement.trace_cube S.even.trip (3*n) n h3 hn
    simp only [Sector.trip] at hc
    unfold a b
    rw [S.even.sym n (3*n) hn h3]
    exact hc
  have hab' : a ≤ 23 / 20 * b := by
    unfold a b
    rw [hu]
    exact hcub
  let x := (a / b - 1) / 3
  have hx0 : 0 ≤ x := div_nonneg (sub_nonneg.mpr ((one_le_div hb).mpr hab)) (by norm_num)
  have hx1 : x ≤ 1 / 20 := by
    have hh := (div_le_iff₀ hb).mpr hab'
    unfold x
    linarith
  have he : a = (1 + 3*x) * b := by
    unfold x
    field_simp
    ring
  have hside : 3^(j+2)*n = 3*side N j := by
    change side N (j+1) = _
    exact side_step N j
  have ht := Triplement.test S.even.trip hn x he hx1 hx0 j M hM (hside.symm ▸ hM')
  refine le_trans ht (pow_le_pow_left₀ (by positivity) ?_ _)
  have h1 : Real.sqrt 27 ≤ 53/10 := by
    apply Real.sqrt_le_iff.mpr
    norm_num
  have h2 := pow_le_pow_left₀ (show 0 ≤ 1+x by linarith)
    (show 1+x ≤ 1+(1/20 : ℝ) by linarith) 12
  calc
    _ ≤ (53/10 : ℝ)*(1+1/20)^12*(1/20) := by gcongr
    _ ≤ 1/2 := by norm_num

theorem prefix_even (hN : 1 ≤ N) (hcub : S.even.Y (3*N) (9*N) ^ 3 ≤ (23/20 : ℝ) * S.even.Y (9*N) (9*N)) (M i : ℕ) (hM : 9*N ≤ M) :
    S.even.rel M i ≤ Real.exp (-(Real.log 2) / (3*(N : ℝ))) := by
  obtain ⟨j,hlo,hhi⟩ := side_cover hN hM
  have hn := hN
  have hj : 1 ≤ side N j := by have := side_large N j; omega
  have hh := (S.even.one_le (by omega : 1 ≤ M) hj i).trans (prefix_scale (S := S) hN hcub j hlo hhi)
  apply le_of_pow_le_pow_left₀ (show side N j ≠ 0 by omega) (Real.exp_pos _).le
  rw [← Real.exp_nat_mul]
  have hpos : (N : ℝ) ≠ 0 := by positivity
  have hp : (side N j : ℝ) * (-(Real.log 2) / (3*(N : ℝ))) =
      (↑(3^(j+1) : ℕ) : ℝ) * (-Real.log 2) := by
    unfold side
    push_cast
    field_simp
  rw [hp, Real.exp_nat_mul, Real.exp_neg, Real.exp_log (by norm_num : (0:ℝ) < 2), ← one_div]
  exact hh

end Tension


namespace TwistedSlab
open Filter
open scoped Topology
set_option maxHeartbeats 550000
variable {S : Tension.Sectors} {N M : ℕ} {q : ℝ}

/-- The tail of each even power trace is bounded uniformly in t. -/
theorem center_gap_at (hM : 1 ≤ M) (hq : 0 < q)
    (bound : ∀ t : ℕ, 1 ≤ t → S.odd.Y M t ≤ q ^ (M*t) * S.even.Y M t) :
    (M : ℝ) * (-Real.log q) ≤ S.gap M := by
  let c := 1 + S.even.r M 1
  have hc : 0 < c := add_pos_of_pos_of_nonneg zero_lt_one (S.even.r_nonneg hM le_rfl)
  let a := (M : ℝ) * (-Real.log q) - S.gap M
  have hu (t : ℕ) (ht : 1 ≤ t) : (t : ℝ) * a ≤ Real.log c := by
    have hm := (S.odd.Y_low hM ht).trans (bound t ht)
    rw [S.even.form M t hM ht] at hm
    have hu := hm.trans (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left
        (add_le_add_right (S.even.anti hM (le_refl 1) ht) (1:ℝ))
        (pow_pos (S.even.top_pos M hM) _).le) (pow_pos hq _).le)
    have he := S.even.top_pos M hM
    have ho := S.odd.top_pos M hM
    have hv := Real.log_le_log (pow_pos ho t) hu
    change Real.log (S.odd.top M ^ t) ≤ Real.log (q ^ (M*t) * (S.even.top M ^ t * c)) at hv
    rw [Real.log_mul (by positivity) (by positivity),
      Real.log_mul (by positivity) hc.ne', Real.log_pow, Real.log_pow, Real.log_pow,
      Nat.cast_mul] at hv
    unfold a Tension.Sectors.gap
    linarith only [hv]
  by_contra! h
  have ha : 0 < a := sub_pos.mpr h
  obtain ⟨t,ht⟩ := exists_nat_gt (Real.log c / a)
  have he : Real.log c / a < ((t+1:ℕ):ℝ) := ht.trans (by push_cast; linarith)
  exact (not_le_of_gt ((div_lt_iff₀ ha).mp he)) (hu (t+1) (by omega))

theorem center_result (hn : 1 ≤ N) {H : ℝ} (seed : Seed S N H) (hq : 0 < q)
    (bound : ∀ M t : ℕ, 1 ≤ M → 1 ≤ t → S.odd.Y M t ≤ q ^ (M*t) * S.even.Y M t) :
    Tension.Result S N 1 (2 * (N:ℝ)^2 * (-Real.log q)) := by
  have ho (M : ℕ) (hm : 9*N ≤ M) :
      2 * (N:ℝ)^2 * (-Real.log q) * (M:ℝ) / (2 * ((1:ℕ):ℝ)^2 * (N:ℝ)^2) ≤ S.gap M := by
    convert center_gap_at (by omega : 1 ≤ M) hq (fun t ht => bound M t (by omega) ht) using 1
    have hn' : 0 < (N:ℝ) := by exact_mod_cast hn
    push_cast
    field_simp
  obtain ⟨f,_,he⟩ := S.even.slope
  obtain ⟨g,_,hg⟩ := S.odd.slope
  have lim : Tendsto (fun M : ℕ => S.gap M / (M : ℝ)) atTop (𝓝 (f-g)) := by
    simpa only [Tension.Sectors.gap, sub_div] using he.sub hg
  refine ⟨Tension.prefix_even hn seed.2.2, ho, f-g, lim, ge_of_tendsto lim ?_⟩
  filter_upwards [eventually_ge_atTop (9*N)] with M hM
  have hp : (0 : ℝ) < M := by exact_mod_cast (show 0 < M by omega)
  apply (le_div_iff₀ hp).mpr
  rw [div_mul_eq_mul_div]
  exact ho M hM

#print axioms center_result
end TwistedSlab
