import Mathlib

/-!
# The tripling test (theorem L6 of COPIES), abstract form

`Y M t` is the trace of the `t`-th power of a positive operator on the section `M`, `top M` its largest
eigenvalue and `r M t` the sum of the `t`-th powers of the other normalized eigenvalues. The only inputs are
the symmetry `Y M t = Y t M`, the monotonicity of `r M`, and `r M (3t) ≤ (r M t)^3`.
-/
set_option autoImplicit false
noncomputable section
namespace Triplement

structure Traces where
  Y : ℕ → ℕ → ℝ
  top : ℕ → ℝ
  r : ℕ → ℕ → ℝ
  sym : ∀ M t, 1 ≤ M → 1 ≤ t → Y M t = Y t M
  top_pos : ∀ M, 1 ≤ M → 0 < top M
  r_nonneg : ∀ M t, 1 ≤ M → 1 ≤ t → 0 ≤ r M t
  form : ∀ M t, 1 ≤ M → 1 ≤ t → Y M t = top M ^ t * (1 + r M t)
  anti : ∀ M s t, 1 ≤ M → 1 ≤ s → s ≤ t → r M t ≤ r M s
  cube : ∀ M t, 1 ≤ M → 1 ≤ t → r M (3*t) ≤ r M t ^ 3

/-- The remark (R₃). -/
lemma small {r r' d : ℝ} (hr : 0 ≤ r) (hd : d < 3) (hd0 : 0 ≤ d) (h1 : r' ≤ r) (h3 : r' ≤ r^3)
    (h : (1+r)^3 ≤ (1+d)*(1+r')) : r < 1 ∧ r ≤ d/3 := by
  have hr1 : r < 1 := by
    by_contra hn
    push Not at hn
    have a1 : (1+d)*(1+r') ≤ (1+d)*(1+r) := mul_le_mul_of_nonneg_left (by linarith) (by linarith)
    have a2 : 4*(1+r) ≤ (1+r)^3 := by nlinarith [mul_nonneg hr hr, mul_nonneg (mul_nonneg hr hr) hr]
    nlinarith
  refine ⟨hr1, ?_⟩
  have b1 : (1+r)^3 ≤ (1+d)*(1+r^3) := h.trans (mul_le_mul_of_nonneg_left (by linarith) (by linarith))
  -- 3 r (1+r) ≤ d (1 + r^3) = d (1+r)(1-r+r^2) ≤ d (1+r)
  have b2 : 3*r*(1+r) ≤ d*(1+r) := by
    have e : d*(1+r^3) = d*(1+r)*(1-r+r^2) := by ring
    have c : 3*r*(1+r) ≤ d*(1+r^3) := by nlinarith
    have f : d*(1+r)*(1-r+r^2) ≤ d*(1+r) := by
      have : 1-r+r^2 ≤ 1 := by nlinarith
      have h0 : 0 ≤ d*(1+r) := by positivity
      nlinarith
    linarith
  have : 3*r ≤ d := le_of_mul_le_mul_right b2 (by linarith)
  linarith

/-- Numerical end of the proof. -/
lemma final_num {κ z u r : ℝ} (h5 : 5 ≤ κ) (h88 : κ^2 ≤ 88) (hz : 0 ≤ z) (hz3 : z ≤ 1/8000) (hu0 : 0 ≤ u)
    (hu : u ≤ (κ^2 + 1 + 88/8000) * z) (hr : r ≤ u*(1+u)^2) : r ≤ κ^3 * z := by
  have h25 : 25 ≤ κ^2 := by nlinarith
  have c0 : κ^2 + 1 + 88/8000 ≤ 90 := by linarith
  have hu1 : u ≤ 90*z := hu.trans (mul_le_mul_of_nonneg_right c0 hz)
  have hu2 : u ≤ 1/80 := by linarith
  have a1 : (1+u)^2 ≤ 1.03 := by
    have : (1+u)^2 ≤ (1+1/80)^2 := pow_le_pow_left₀ (by linarith) (by linarith) 2
    norm_num at this ⊢; linarith
  have a2 : u*(1+u)^2 ≤ u*1.03 := mul_le_mul_of_nonneg_left a1 hu0
  have a3 : u*1.03 ≤ (κ^2 + 1 + 88/8000)*1.03*z := by
    have := mul_le_mul_of_nonneg_right hu (by norm_num : (0:ℝ) ≤ 1.03); linarith
  have a4 : (κ^2 + 1 + 88/8000)*1.03 ≤ κ^3 := by
    have : 5*κ^2 ≤ κ^3 := by
      have := mul_le_mul_of_nonneg_right h5 (by linarith : (0:ℝ) ≤ κ^2)
      calc 5*κ^2 ≤ κ*κ^2 := this
        _ = κ^3 := by ring
    norm_num; linarith
  have a5 := mul_le_mul_of_nonneg_right a4 hz
  linarith

lemma cube_minus {u : ℝ} (hu : 0 ≤ u) : (1+u)^3 - 1 ≤ 3*(u*(1+u)^2) := by
  have h2 : 0 ≤ u^2 := sq_nonneg u
  have h3 : 0 ≤ u^3 := pow_nonneg hu 3
  have e : 3*(u*(1+u)^2) - ((1+u)^3 - 1) = 3*u^2 + 2*u^3 := by ring
  linarith

lemma cube_le_self {v : ℝ} (h0 : 0 ≤ v) (h1 : v ≤ 1) : v^3 ≤ v := by
  calc v^3 = v*v^2 := by ring
    _ ≤ v*1 := mul_le_mul_of_nonneg_left (pow_le_one₀ h0 h1) h0
    _ = v := mul_one v

variable (S : Traces) {n : ℕ} (hn : 1 ≤ n)

/-- The quotient `(1+r_M(t))^3/(1+r_M(3t))` written with the traces. -/
lemma ratio (M t : ℕ) (hM : 1 ≤ M) (ht : 1 ≤ t) :
    (1 + S.r M t)^3 * S.Y M (3*t) = (1 + S.r M (3*t)) * S.Y M t ^ 3 := by
  rw [S.form M t hM ht, S.form M (3*t) hM (by omega)]
  have : S.top M ^ (3*t) = (S.top M ^ t)^3 := by rw [← pow_mul, mul_comm]
  rw [this]; ring

lemma Y_pos (M t : ℕ) (hM : 1 ≤ M) (ht : 1 ≤ t) : 0 < S.Y M t := by
  rw [S.form M t hM ht]
  exact mul_pos (pow_pos (S.top_pos M hM) _) (by linarith [S.r_nonneg M t hM ht])

lemma Y_low (M t : ℕ) (hM : 1 ≤ M) (ht : 1 ≤ t) : S.top M ^ t ≤ S.Y M t := by
  rw [S.form M t hM ht]
  exact le_mul_of_one_le_right (pow_pos (S.top_pos M hM) _).le (by linarith [S.r_nonneg M t hM ht])

lemma trace_cube (M t : ℕ) (hM : 1 ≤ M) (ht : 1 ≤ t) : S.Y M (3*t) ≤ S.Y M t ^ 3 := by
  have h := ratio S M t hM ht
  have h0 := S.r_nonneg M t hM ht
  have h1 : 1 + S.r M (3*t) ≤ (1 + S.r M t)^3 := by
    have := S.cube M t hM ht
    nlinarith [mul_nonneg h0 h0]
  have hY := Y_pos S M (3*t) hM (by omega)
  have hp : 0 < (1 + S.r M t)^3 := by positivity
  have : (1 + S.r M t)^3 * S.Y M (3*t) ≤ (1 + S.r M t)^3 * S.Y M t ^ 3 := by
    rw [h]; exact mul_le_mul_of_nonneg_right h1 (pow_nonneg (Y_pos S M t hM ht).le 3)
  exact le_of_mul_le_mul_left this hp

/-- One tripling. `x = r_{3m}(m)`. -/
lemma triple (m : ℕ) (hm : 1 ≤ m) (hx : S.r (3*m) m ≤ 1/20) :
    S.r (3*(3*m)) (3*m) ≤ 27 * (1 + S.r (3*m) m)^24 * S.r (3*m) m ^ 3 := by
  set x := S.r (3*m) m with hxdef
  have hx0 : 0 ≤ x := S.r_nonneg _ _ (by omega) hm
  let M := 3*(3*m)
  have hM : 1 ≤ M := by omega
  let r := S.r M m
  have hr0 : 0 ≤ r := S.r_nonneg _ _ hM hm
  let a := S.top (3*m) ^ m
  have ha : 0 < a := pow_pos (S.top_pos _ (by omega)) _
  have h1 : a^9 ≤ S.Y M (3*m) := by
    rw [S.sym M (3*m) hM (by omega)]
    have := Y_low S (3*m) M (by omega) hM
    have e : S.top (3*m) ^ M = a^9 := by
      change S.top (3*m) ^ (3*(3*m)) = (S.top (3*m) ^ m)^9
      rw [← pow_mul]; congr 1; ring
    rwa [e] at this
  have h2 : S.Y M m ≤ a^3*(1+x)^3 := by
    rw [S.sym M m hM hm]
    have := trace_cube S m (3*m) hm (by omega)
    refine this.trans ?_
    rw [S.sym m (3*m) hm (by omega), S.form (3*m) m (by omega) hm, mul_pow]
  have h3 : (1+r)^3 ≤ (1+x)^9 * (1 + S.r M (3*m)) := by
    have h := ratio S M m hM hm
    have hY := Y_pos S M m hM hm
    have c1 : (1+r)^3 * a^9 ≤ (1 + S.r M (3*m)) * (a^3*(1+x)^3)^3 := by
      calc
        _ ≤ (1+r)^3 * S.Y M (3*m) := mul_le_mul_of_nonneg_left h1 (by positivity)
        _ = (1 + S.r M (3*m)) * S.Y M m ^ 3 := h
        _ ≤ _ := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hY.le h2 3)
          (by linarith [S.r_nonneg M (3*m) hM (by omega)])
    have c2 : (1 + S.r M (3*m)) * (a^3*(1+x)^3)^3 = (1+x)^9 * (1 + S.r M (3*m)) * a^9 := by ring
    rw [c2] at c1
    exact le_of_mul_le_mul_right c1 (by positivity)
  let d := (1+x)^9 - 1
  have hd0 : 0 ≤ d := by have := one_le_pow₀ (show 1 ≤ 1+x by linarith) (n := 9); linarith
  have hd : d < 3 := by
    have : (1+x)^9 ≤ (1+1/20)^9 := pow_le_pow_left₀ (by linarith) (by linarith) 9
    have : (1+1/20 : ℝ)^9 < 4 := by norm_num
    linarith
  have hs := small hr0 hd hd0 (S.anti M m (3*m) hM hm (by omega)) (S.cube M m hM hm) (by
    rw [show 1 + d = (1+x)^9 by ring]; exact h3)
  have hr3 : r ≤ 3*x*(1+x)^8 := by
    have : d ≤ 9*x*(1+x)^8 := by
      -- (1+x)^9 - 1 ≤ 9 x (1+x)^8
      have hp : ∀ k : ℕ, (1+x)^(k+1) - 1 ≤ ((k:ℝ)+1)*x*(1+x)^k := by
        intro k
        induction k with
        | zero => simp
        | succ k ih =>
          have h1 : 1 ≤ (1+x)^(k+1) := one_le_pow₀ (by linarith)
          have e : (1+x)^(k+1+1) - 1 = ((1+x)^(k+1) - 1)*(1+x) + x := by ring
          rw [e]; push_cast
          have : ((1+x)^(k+1) - 1)*(1+x) ≤ ((k:ℝ)+1)*x*(1+x)^k*(1+x) := mul_le_mul_of_nonneg_right ih (by linarith)
          have e2 : ((k:ℝ)+1)*x*(1+x)^k*(1+x) = ((k:ℝ)+1)*x*(1+x)^(k+1) := by ring
          have : x ≤ x*(1+x)^(k+1) := le_mul_of_one_le_right hx0 h1
          nlinarith
      have := hp 8
      norm_num at this ⊢
      linarith
    linarith [hs.2]
  calc
    S.r M (3*m) ≤ r^3 := S.cube M m hM hm
    _ ≤ (3*x*(1+x)^8)^3 := pow_le_pow_left₀ hr0 hr3 3
    _ = _ := by ring

include hn in
set_option maxHeartbeats 4000000 in
/-- **The tripling test.** `xb = (e^y - 1)/3` with `e^y = Y(n,3n)^3 / Y(3n,3n)`, `κ = √27 (1+xb)^12`, `q = κ xb`.
For every section `M` between `3^(j+1) n` and `3^(j+2) n`, the excited part of the trace at time `3^(j+1) n`
is at most `q^(3^(j+1))`. -/
theorem test (xb : ℝ) (hxb : S.Y n (3*n) ^ 3 = (1 + 3*xb) * S.Y (3*n) (3*n)) (h20 : xb ≤ 1/20)
    (h0 : 0 ≤ xb) (j M : ℕ) (hM : 3^(j+1)*n ≤ M) (hM' : M ≤ 3^(j+2)*n) :
    S.r M (3^(j+1)*n) ≤ (Real.sqrt 27 * (1+xb)^12 * xb)^(3^(j+1)) := by
  set κ := Real.sqrt 27 * (1+xb)^12 with hκ
  have h27 : Real.sqrt 27 ^ 2 = 27 := Real.sq_sqrt (by norm_num)
  have hs27 : 5 ≤ Real.sqrt 27 := Real.le_sqrt_of_sq_le (by norm_num)
  have hκ5 : 5 ≤ κ := by
    have h1 : 1 ≤ (1+xb)^12 := one_le_pow₀ (by linarith)
    calc (5:ℝ) ≤ Real.sqrt 27 := hs27
      _ ≤ Real.sqrt 27 * (1+xb)^12 := le_mul_of_one_le_right (by linarith) h1
  have hκ2 : κ^2 = 27*(1+xb)^24 := by rw [hκ, mul_pow, h27, ← pow_mul]
  have hκ88 : κ^2 ≤ 88 := by
    rw [hκ2]
    have : (1+xb)^24 ≤ (1+1/20)^24 := pow_le_pow_left₀ (by linarith) (by linarith) 24
    have : (27:ℝ)*(1+1/20)^24 ≤ 88 := by norm_num
    linarith
  have hq1 : κ*xb ≤ 1/2 := by
    have h1 : (κ*xb)^2 ≤ (1/2)^2 := by
      rw [mul_pow]
      have h2 : xb^2 ≤ (1/20)^2 := pow_le_pow_left₀ h0 h20 2
      have h3 : κ^2 * xb^2 ≤ 88 * (1/20)^2 := mul_le_mul hκ88 h2 (sq_nonneg xb) (by norm_num)
      refine h3.trans ?_; norm_num
    exact le_of_sq_le_sq h1 (by norm_num)
  let N : ℕ → ℕ := fun i => 3^i*n
  have hN (i) : 1 ≤ N i := Nat.one_le_iff_ne_zero.mpr (Nat.mul_ne_zero (pow_ne_zero i (by norm_num)) (by omega))
  have hNs (i) : N (i+1) = 3*N i := by change 3^(i+1)*n = 3*(3^i*n); ring
  let x : ℕ → ℝ := fun i => S.r (3*N i) (N i)
  have hx0 (i) : 0 ≤ x i := S.r_nonneg _ _ (by have := hN i; omega) (hN i)
  -- start
  have hstart : x 0 ≤ xb := by
    have e0 : N 0 = n := by change 3^0*n = n; simp
    change S.r (3*N 0) (N 0) ≤ xb
    rw [e0]
    have h := ratio S (3*n) n (by omega) hn
    have hYp := Y_pos S (3*n) (3*n) (by omega) (by omega)
    rw [S.sym (3*n) n (by omega) hn, hxb] at h
    have h' : (1 + S.r (3*n) n)^3 = (1 + 3*xb) * (1 + S.r (3*n) (3*n)) := by
      have : (1 + S.r (3*n) n)^3 * S.Y (3*n) (3*n) = ((1 + 3*xb) * (1 + S.r (3*n) (3*n))) * S.Y (3*n) (3*n) := by
        rw [h]; ring
      exact mul_right_cancel₀ hYp.ne' this
    have := (small (S.r_nonneg (3*n) n (by omega) hn) (d := 3*xb) (by linarith) (by linarith)
      (S.anti (3*n) n (3*n) (by omega) hn (by omega)) (S.cube (3*n) n (by omega) hn) h'.le).2
    linarith
  -- induction
  have hrec : ∀ i, x i ≤ xb ∧ κ * x i ≤ (κ*xb)^(3^i) := by
    intro i
    induction i with
    | zero => exact ⟨hstart, by simpa using mul_le_mul_of_nonneg_left hstart (by linarith : (0:ℝ) ≤ κ)⟩
    | succ i ih =>
      have h := triple S (N i) (hN i) (ih.1.trans h20)
      have hx : x (i+1) ≤ κ^2 * x i ^ 3 := by
        change S.r (3*N (i+1)) (N (i+1)) ≤ _
        rw [hNs i]
        refine h.trans ?_
        rw [hκ2]
        have : (1 + S.r (3*N i) (N i))^24 ≤ (1+xb)^24 := pow_le_pow_left₀ (by linarith [hx0 i]) (by linarith [ih.1]) 24
        exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left this (by norm_num)) (pow_nonneg (hx0 i) 3)
      have hkx : κ * x (i+1) ≤ (κ * x i)^3 := by
        calc
          _ ≤ κ * (κ^2 * x i ^ 3) := mul_le_mul_of_nonneg_left hx (by linarith)
          _ = _ := by ring
      have hkx0 : 0 ≤ κ * x i := mul_nonneg (by linarith) (hx0 i)
      constructor
      · have h1 : κ * x i ≤ 1/2 := (mul_le_mul_of_nonneg_left ih.1 (by linarith)).trans hq1
        have h2 : (κ * x i)^3 ≤ κ * x i := cube_le_self hkx0 (by linarith)
        have h3 : κ * x (i+1) ≤ κ * xb := (hkx.trans h2).trans (mul_le_mul_of_nonneg_left ih.1 (by linarith))
        exact le_of_mul_le_mul_left h3 (by linarith)
      · calc
          _ ≤ (κ * x i)^3 := hkx
          _ ≤ ((κ*xb)^(3^i))^3 := pow_le_pow_left₀ hkx0 ih.2 3
          _ = _ := by rw [← pow_mul, pow_succ]
  -- all sections
  let L := N (j+1)
  have hL1 : 1 ≤ L := hN _
  have hLM : L ≤ M := hM
  have hM3 : M ≤ 3*L := by
    have : 3*L = 3^(j+2)*n := by change 3*(3^(j+1)*n) = _; ring
    omega
  have hM1 : 1 ≤ M := hL1.trans hLM
  have hxj := hx0 j
  have hxjb := (hrec j).1
  have hxj3 : x j ^ 3 ≤ 1/8000 := by
    have := pow_le_pow_left₀ hxj (hxjb.trans h20) 3
    norm_num at this ⊢; linarith
  have hx1 : x (j+1) ≤ κ^2 * x j ^ 3 := by
    have h := triple S (N j) (hN j) (hxjb.trans h20)
    change S.r (3*N (j+1)) (N (j+1)) ≤ _
    rw [hNs j]
    refine h.trans ?_
    rw [hκ2]
    have : (1 + S.r (3*N j) (N j))^24 ≤ (1+xb)^24 := pow_le_pow_left₀ (by linarith) (by linarith) 24
    exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left this (by norm_num)) (pow_nonneg hxj 3)
  -- r_L(M) ≤ x_j^3
  have hrL : S.r L M ≤ x j ^ 3 := by
    refine (S.anti L L M hL1 hL1 hLM).trans ?_
    change S.r (N (j+1)) (N (j+1)) ≤ _
    rw [hNs j]
    exact S.cube (3*N j) (N j) (by have := hN j; omega) (hN j)
  -- (top L)^3 / top (3L) to the power M
  let A := S.top L
  let Bt := S.top (3*L)
  have hA : 0 < A := S.top_pos L hL1
  have hBt : 0 < Bt := S.top_pos (3*L) (by omega)
  have hquot : (A^3)^L ≤ Bt^L * (1 + x (j+1)) := by
    have h := S.sym (3*L) L (by omega) hL1
    rw [S.form (3*L) L (by omega) hL1, S.form L (3*L) hL1 (by omega)] at h
    have e : A^(3*L) = (A^3)^L := pow_mul _ _ _
    have hr := S.r_nonneg L (3*L) hL1 (by omega)
    calc
      (A^3)^L ≤ A^(3*L)*(1 + S.r L (3*L)) := by rw [e]; exact le_mul_of_one_le_right (by positivity) (by linarith)
      _ = Bt^L * (1 + S.r (3*L) L) := h.symm
  have hu1 : 1 ≤ 1 + x (j+1) := by linarith [hx0 (j+1)]
  have hpowM : (A^3)^M ≤ Bt^M * (1 + x (j+1))^3 := by
    -- compare with exponents M ≤ 3L
    by_cases hc : A^3 ≤ Bt
    · calc
        (A^3)^M ≤ Bt^M := pow_le_pow_left₀ (by positivity) hc M
        _ ≤ _ := le_mul_of_one_le_right (by positivity) (one_le_pow₀ hu1)
    · push Not at hc
      have hc' : 1 ≤ A^3/Bt := (one_le_div hBt).mpr hc.le
      have h1 : (A^3/Bt)^M ≤ (A^3/Bt)^(3*L) := pow_le_pow_right₀ hc' hM3
      have h2 : (A^3/Bt)^L ≤ 1 + x (j+1) := by
        rw [div_pow, div_le_iff₀ (by positivity)]; linarith [hquot]
      have h3 : (A^3/Bt)^(3*L) ≤ (1 + x (j+1))^3 := by
        rw [mul_comm 3 L, pow_mul]; exact pow_le_pow_left₀ (by positivity) h2 3
      have h4 := h1.trans h3
      rw [div_pow, div_le_iff₀ (by positivity)] at h4
      linarith
  let r := S.r M L
  have hr0 : 0 ≤ r := S.r_nonneg M L hM1 hL1
  let u := (1 + x (j+1))*(1 + x j ^ 3) - 1
  have hu0 : 0 ≤ u := by
    have h3 : 0 ≤ x j ^ 3 := pow_nonneg hxj 3
    have h4 : 0 ≤ x (j+1) * x j ^ 3 := mul_nonneg (hx0 (j+1)) h3
    have e : u = x (j+1) + x j ^ 3 + x (j+1) * x j ^ 3 := by simp only [u]; ring
    linarith [hx0 (j+1)]
  have hmain : (1+r)^3 ≤ (1+u)^3 * (1 + S.r M (3*L)) := by
    have h := ratio S M L hM1 hL1
    rw [S.sym M (3*L) hM1 (by omega), S.sym M L hM1 hL1] at h
    have hYb := Y_low S (3*L) M (by omega) hM1
    have hY2 : S.Y L M ≤ A^M * (1 + x j ^ 3) := by
      rw [S.form L M hL1 hM1]
      exact mul_le_mul_of_nonneg_left (by linarith) (by positivity)
    have hYp := Y_pos S L M hL1 hM1
    have hr3 := S.r_nonneg M (3*L) hM1 (by omega)
    have c1 : (1+r)^3 * Bt^M ≤ (1 + S.r M (3*L)) * (Bt^M * (1+u)^3) := by
      calc
        _ ≤ (1+r)^3 * S.Y (3*L) M := mul_le_mul_of_nonneg_left hYb (by positivity)
        _ = (1 + S.r M (3*L)) * S.Y L M ^ 3 := h
        _ ≤ (1 + S.r M (3*L)) * (A^M * (1 + x j ^ 3))^3 :=
          mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hYp.le hY2 3) (by linarith)
        _ = (1 + S.r M (3*L)) * ((A^3)^M * (1 + x j ^ 3)^3) := by
          rw [mul_pow, ← pow_mul, ← pow_mul, mul_comm M 3]
        _ ≤ (1 + S.r M (3*L)) * (Bt^M * (1 + x (j+1))^3 * (1 + x j ^ 3)^3) := by
          refine mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right hpowM ?_) (by linarith)
          have : 0 ≤ x j ^ 3 := pow_nonneg hxj 3
          positivity
        _ = _ := by simp only [u]; ring
    have c2 : (1 + S.r M (3*L)) * (Bt^M * (1+u)^3) = (1+u)^3 * (1 + S.r M (3*L)) * Bt^M := by ring
    rw [c2] at c1
    exact le_of_mul_le_mul_right c1 (by positivity)
  have hxj3' : 0 ≤ x j ^ 3 := pow_nonneg hxj 3
  have hxs : x (j+1) ≤ 88/8000 := by
    have h1 : κ^2 * x j ^ 3 ≤ 88 * x j ^ 3 := mul_le_mul_of_nonneg_right hκ88 hxj3'
    linarith
  have hu : u ≤ (κ^2 + 1 + 88/8000) * x j ^ 3 := by
    have e : u = x (j+1) + x j ^ 3 + x (j+1) * x j ^ 3 := by simp only [u]; ring
    have h1 : x (j+1) * x j ^ 3 ≤ 88/8000 * x j ^ 3 := mul_le_mul_of_nonneg_right hxs hxj3'
    have e2 : (κ^2 + 1 + 88/8000) * x j ^ 3 = κ^2 * x j ^ 3 + x j ^ 3 + 88/8000 * x j ^ 3 := by ring
    linarith
  have hu2 : u ≤ 1/80 := by
    have c0 : (κ^2 + 1 + 88/8000) * x j ^ 3 ≤ 90 * x j ^ 3 := mul_le_mul_of_nonneg_right (by linarith) hxj3'
    linarith
  have hd0 : 0 ≤ (1+u)^3 - 1 := by have := one_le_pow₀ (show 1 ≤ 1+u by linarith) (n := 3); linarith
  have hd : (1+u)^3 - 1 < 3 := by
    have : (1+u)^3 ≤ (1+1/80)^3 := pow_le_pow_left₀ (by linarith) (by linarith) 3
    norm_num at this ⊢; linarith
  have hs := (small hr0 hd hd0 (S.anti M L (3*L) hM1 hL1 (by omega)) (S.cube M L hM1 hL1) (by
    rw [show 1 + ((1+u)^3 - 1) = (1+u)^3 by ring]; exact hmain)).2
  have h1 : r ≤ u*(1+u)^2 := by linarith [cube_minus hu0]
  have h2 : r ≤ κ^3 * x j ^ 3 := final_num hκ5 hκ88 hxj3' hxj3 hu0 hu h1
  calc
    r ≤ κ^3 * x j ^ 3 := h2
    _ = (κ * x j)^3 := by ring
    _ ≤ ((κ*xb)^(3^j))^3 := pow_le_pow_left₀ (mul_nonneg (by linarith) hxj) (hrec j).2 3
    _ = _ := by rw [← pow_mul, pow_succ]
end Triplement
