import Sectors
import YM.Copies.Triplement

/-! Spectral consequences of the cubic test. -/
set_option autoImplicit false
noncomputable section
namespace Tension

def Sector.trip (S : Sector) : Triplement.Traces where
  Y := S.Y
  top := S.top
  r := S.r
  sym := S.sym
  top_pos := S.top_pos
  r_nonneg := fun _ _ hM ht => S.r_nonneg hM ht
  form := S.form
  anti := fun _ _ _ hM hs hst => S.anti hM hs hst
  cube := fun _ _ hM ht => S.cube hM ht

def side (N j : ℕ) : ℕ := 3^(j+1) * (3*N)

@[simp] theorem side_zero (N : ℕ) : side N 0 = 9*N := by unfold side; ring

theorem side_step (N j : ℕ) : side N (j+1) = 3 * side N j := by
  unfold side
  rw [pow_succ 3 (j+1)]
  ring

theorem side_large (N j : ℕ) : 9*N ≤ side N j := by
  induction j with
  | zero => simp
  | succ j ih => rw [side_step]; omega

theorem side_cover {N M : ℕ} (hN : 1 ≤ N) (hM : 9*N ≤ M) :
    ∃ j, side N j ≤ M ∧ M ≤ 3 * side N j := by
  have ex : ∃ j, M ≤ 3 * side N j := by
    have h : ∀ i, i+1 ≤ side N i := by
      intro i
      induction i with
      | zero => rw [side_zero]; omega
      | succ i ih => rw [side_step]; omega
    exact ⟨M, by have := h M; omega⟩
  let j := Nat.find ex
  refine ⟨j, ?_, Nat.find_spec ex⟩
  by_cases h : j = 0
  · rw [h, side_zero]; exact hM
  have hi : j - 1 < Nat.find ex := by change j - 1 < j; omega
  have hs : ¬ M ≤ 3 * side N (j-1) := Nat.find_min ex hi
  have hh : side N j = 3 * side N (j-1) := by
    rw [← side_step, Nat.sub_add_cancel (by omega : 1 ≤ j)]
  omega

variable {S : Sectors} {N k : ℕ} {Lstar H ρ : ℝ} {D : Bands S N k Lstar}

theorem Test.start (h : Test S N k Lstar H ρ D) :
    S.even.r (9*N) (3*N) ≤ 1/20 := by
  have hN := h.size
  have h3 : 1 ≤ 3*N := by omega
  have h9 : 1 ≤ 9*N := by omega
  have h0 := S.even.r_nonneg h9 h3
  have ha := S.even.anti h9 h3 (show 3*N ≤ 9*N by omega)
  have hc := S.even.cube h9 h3
  have hr := Triplement.ratio S.even.trip (9*N) (3*N) h9 h3
  simp only [Sector.trip, show 3*(3*N) = 9*N by ring] at hr hc
  have hb := h.cubic
  rw [S.even.sym _ _ h3 h9] at hb
  have hu : (1 + S.even.r (9*N) (3*N))^3 ≤
      (1 + (3/20 : ℝ)) * (1 + S.even.r (9*N) (9*N)) := by
    apply le_of_mul_le_mul_right _ (S.even.Y_pos h9 h9)
    rw [hr]
    have hn := S.even.r_nonneg h9 h9
    nlinarith [mul_le_mul_of_nonneg_left hb (show 0 ≤ 1 + S.even.r (9*N) (9*N) by linarith)]
  have hs := (Triplement.small h0 (d := 3/20) (by norm_num) (by norm_num) ha hc hu).2
  linarith

theorem Test.scale (h : Test S N k Lstar H ρ D) (j : ℕ) {M : ℕ}
    (hM : side N j ≤ M) (hM' : M ≤ 3 * side N j) :
    S.even.r M (side N j) ≤ (1/2 : ℝ) ^ (3^(j+1)) := by
  let n := 3*N
  have hn : 1 ≤ n := by unfold n; have := h.size; omega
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
    exact h.cubic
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

theorem Test.half (h : Test S N k Lstar H ρ D) (j : ℕ) {M : ℕ}
    (hM : side N j ≤ M) (hM' : M ≤ 3 * side N j) :
    S.even.r M (side N j) ≤ (1/2 : ℝ) ^ (j+1) := by
  refine (h.scale j hM hM').trans (pow_le_pow_of_le_one (by norm_num) (by norm_num) ?_)
  clear hM hM'
  induction j with
  | zero => norm_num
  | succ j ih =>
    rw [pow_succ 3 (j+1)]
    omega

theorem Test.even_gap (h : Test S N k Lstar H ρ D) (M i : ℕ) (hM : 9*N ≤ M) :
    S.even.rel M i ≤ Real.exp (-(Real.log 2) / (3*(N : ℝ))) := by
  obtain ⟨j,hlo,hhi⟩ := side_cover h.size hM
  have hn := h.size
  have hj : 1 ≤ side N j := by have := side_large N j; omega
  have hh := (S.even.one_le (by omega : 1 ≤ M) hj i).trans (h.scale j hlo hhi)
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
