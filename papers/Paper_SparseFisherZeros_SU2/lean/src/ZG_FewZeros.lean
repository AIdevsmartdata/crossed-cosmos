import ZG_Real
import ZG_Poles
import ZG_Growth
import ZE_Propagation

/-! Few zeros allowed: if for infinitely many dyadic sizes at most `2^(η k)` points of the
tube of width `c/(k+1)` around `[0,B]` are zeros of the two cubic partition functions,
with `η < 1`, then one box size passes the one-box test on the whole interval, and the
transfer gap conclusion holds there. Fixed lattice coupling, SU(2), Wilson action, four
dimensions. The hypothesis is not proved here; nothing is said about the continuum. -/
noncomputable section
namespace YM.Zeros
open Filter Set Metric OneSmallBox OneBox4 YM.TroisCylindres Topology
set_option autoImplicit false
set_option maxHeartbeats 2000000

/-- At most m distinct points of the tube of width c/(k+1) around [0,B] are zeros of the
k-th dyadic cube or of its double. -/
def FewZeros (N₀ : ℕ) (B c : ℝ) (k m : ℕ) : Prop :=
  ∃ S : Finset ℂ, S.card ≤ m ∧ ∀ z : ℂ, (∃ x ∈ Set.Icc (0 : ℝ) B, dist z (x : ℂ) < c / ((k : ℝ) + 1)) →
    (Zcube (2 * (2 ^ k * N₀)) z = 0 ∨ Zcube (2 * (2 * (2 ^ k * N₀))) z = 0) → z ∈ S

variable {N₀ : ℕ}

lemma passing_of_few_zeros (hN : 2 ≤ N₀) {B c η : ℝ} (hc : 0 < c) (hη : η < 1)
    (hf : ∃ᶠ k : ℕ in atTop, ∃ m : ℕ, (m : ℝ) ≤ (2 : ℝ) ^ (η * k) ∧ FewZeros N₀ B c k m)
    {b : ℝ} (hb : 0 < b) (hbB : b ≤ B) (hl : Ico 0 b ⊆ passing N₀) : b ∈ passing N₀ := by
  have hB : 0 < B := hb.trans_le hbB
  set η' : ℝ := max η 0 with hη'def
  have hη0 : 0 ≤ η' := le_max_right _ _
  have hη1 : η' < 1 := max_lt hη one_pos
  set c' : ℝ := min c 1 with hc'def
  have hc' : 0 < c' := lt_min hc one_pos
  have hc'1 : c' ≤ 1 := min_le_right _ _
  have hc'c : c' ≤ c := min_le_left _ _
  set δ : ℝ := min (b / 2) (c' * (1 - η') / 640) with hδdef
  have hgap : 0 < 1 - η' := by linarith
  have hδ : 0 < δ := lt_min (by positivity) (by positivity)
  have hδb : δ ≤ b / 2 := min_le_left _ _
  have hδc : δ ≤ c' * (1 - η') / 640 := min_le_right _ _
  have hδ1 : δ ≤ 1 := by
    refine hδc.trans ?_
    have := mul_le_mul hc'1 (by linarith : 1 - η' ≤ 1) hgap.le zero_le_one
    linarith
  obtain ⟨K, hK⟩ := uniform_decay hN (isCompact_Icc : IsCompact (Icc (0 : ℝ) (b - δ)))
    (fun x hx => hl ⟨hx.1, by linarith [hx.2]⟩)
  set Dc : ℝ := 2 * B + 2 * c + 2 with hDc
  have hDc1 : 1 ≤ Dc := by linarith
  have hDc0 : 0 < Dc := by linarith
  obtain ⟨d, hd⟩ := pow_unbounded_of_one_lt Dc (by norm_num : (1 : ℝ) < 2)
  have hN0 : (0 : ℝ) < N₀ := by exact_mod_cast (by omega : 0 < N₀)
  set CA : ℝ := 3072 * (N₀ : ℝ) ^ 4 * (B + 1) with hCA
  have hCA0 : 0 < CA := by positivity
  set CM : ℝ := 4000 * CA / c' ^ 2 + 1 with hCM
  have hCM1 : 1 ≤ CM := by
    have : 0 ≤ 4000 * CA / c' ^ 2 := by positivity
    linarith
  set C2 : ℝ := 1 + 1283457024 * (N₀ : ℝ) ^ 8 with hC2
  have hC21 : 1 ≤ C2 := by
    have : (0 : ℝ) ≤ 1283457024 * (N₀ : ℝ) ^ 8 := by positivity
    linarith
  set CD : ℝ := 49152 * (N₀ : ℝ) ^ 4 with hCD
  have hCD0 : 0 ≤ CD := by positivity
  set CC : ℝ := CM * C2 + C2 with hCC
  have hCC0 : 0 ≤ CC := by positivity
  have hsmall : ∀ᶠ k : ℕ in atTop, c' / (160 * ((k : ℝ) + 1)) ≤ b / 6 := by
    have ht : Tendsto (fun k : ℕ => c' / 160 * (1 / ((k : ℝ) + 1))) atTop (𝓝 0) := by
      simpa using (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).const_mul (c' / 160)
    filter_upwards [ht.eventually (gt_mem_nhds (by positivity : (0 : ℝ) < b / 6))] with k hk
    have e : c' / (160 * ((k : ℝ) + 1)) = c' / 160 * (1 / ((k : ℝ) + 1)) := by field_simp
    rw [e]
    exact hk.le
  have htail : ∀ᶠ k : ℕ in atTop, 2 * CD * (1 / 2 : ℝ) ^ (15 * k) < 1 / 10 ^ 7 := by
    have ht : Tendsto (fun k : ℕ => 2 * CD * ((1 / 2 : ℝ) ^ 15) ^ k) atTop (𝓝 0) := by
      simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ (1 / 2) ^ 15)
        (by norm_num : ((1 / 2 : ℝ)) ^ 15 < 1)).const_mul (2 * CD)
    filter_upwards [ht.eventually (gt_mem_nhds (by norm_num : (0 : ℝ) < 1 / 10 ^ 7))] with k hk
    rwa [pow_mul]
  obtain ⟨k, ⟨m, hm, S, hSc, hSz⟩, ⟨⟨hg, hsm⟩, htl⟩, hkK⟩ :=
    (hf.and_eventually ((((growth_few hη0 hη1 hCC0 K d).and hsmall).and htail).and
      (eventually_ge_atTop K))).exists
  have hmη : (m : ℝ) ≤ (2 : ℝ) ^ (η' * k) :=
    hm.trans (Real.rpow_le_rpow_of_exponent_le (by norm_num)
      (mul_le_mul_of_nonneg_right (le_max_left _ _) (Nat.cast_nonneg k)))
  have hm2 : (m : ℝ) ≤ (2 : ℝ) ^ k := by
    refine hmη.trans ?_
    rw [← Real.rpow_natCast]
    refine Real.rpow_le_rpow_of_exponent_le (by norm_num) ?_
    exact mul_le_of_le_one_left (Nat.cast_nonneg k) hη1.le
  have hk1 : (0 : ℝ) < (k : ℝ) + 1 := by positivity
  set n : ℕ := 2 ^ k * N₀ with hn
  have hn2 : 2 ≤ n := size_ge hN k
  have hnr : (n : ℝ) = 2 ^ k * N₀ := by rw [hn]; push_cast; rfl
  have hn4 : (n : ℝ) ^ 4 = (N₀ : ℝ) ^ 4 * 16 ^ k := by
    rw [hnr, mul_pow, ← pow_mul, mul_comm k 4, pow_mul]
    norm_num
    ring
  have hn8 : (n : ℝ) ^ 8 = (N₀ : ℝ) ^ 8 * 256 ^ k := by
    rw [hnr, mul_pow, ← pow_mul, mul_comm k 8, pow_mul]
    norm_num
    ring
  set R : ℝ := c' / ((k : ℝ) + 1) with hR
  have hR0 : 0 < R := by positivity
  have hRc' : R ≤ c' := div_le_self hc'.le (by linarith [Nat.cast_nonneg (α := ℝ) k])
  have hR1 : R ≤ 1 := hRc'.trans hc'1
  have hRc : R ≤ c / ((k : ℝ) + 1) := div_le_div_of_nonneg_right hc'c hk1.le
  set h : ℝ := c' / (160 * ((k : ℝ) + 1)) with hh
  have hh0 : 0 < h := by positivity
  have h160 : 160 * h = R := by
    rw [hh, hR]
    field_simp
  -- the exceptional points
  classical
  set S' : Finset ℂ := S.filter (fun a => ∃ x ∈ Set.Icc (0 : ℝ) B, dist a (x : ℂ) < c / ((k : ℝ) + 1))
    with hS'
  have hS'c : S'.card ≤ m := (Finset.card_filter_le _ _).trans hSc
  have hdist : ∀ y ∈ Icc (0 : ℝ) B, ∀ z ∈ ball (y : ℂ) (R / 16), ∀ a ∈ S', ‖z - a‖ ≤ Dc := by
    intro y hy z hz a ha
    obtain ⟨_, x, hx, hax⟩ := Finset.mem_filter.mp ha
    rw [← dist_eq_norm]
    have h1 := dist_triangle4 z (y : ℂ) (x : ℂ) a
    have h2 : dist (y : ℂ) (x : ℂ) ≤ B := by
      rw [Complex.isometry_ofReal.dist_eq, Real.dist_eq, abs_le]
      constructor <;> linarith [hx.1, hx.2, hy.1, hy.2]
    have h3 : dist (x : ℂ) a ≤ c := by
      rw [dist_comm]
      exact hax.le.trans (div_le_self hc.le (by linarith [Nat.cast_nonneg (α := ℝ) k]))
    have h4 := mem_ball.mp hz
    linarith
  -- the defect and its derivatives
  set D : ℝ → ℝ := fun x => cube (Grand.boite x) n with hD
  set q : ℂ → ℂ := fun z => 16 * wz (2 * n) z - wz (2 * (2 * n)) z with hq
  set D1 : ℝ → ℝ := fun x => (q x).re with hD1
  set D2 : ℝ → ℝ := fun x => 16 * (deriv (wz (2 * n)) x).re - (deriv (wz (2 * (2 * n))) x).re
    with hD2
  have h2n : 0 < 2 * n := by omega
  have h4n : 0 < 2 * (2 * n) := by omega
  have hqre : ∀ x : ℝ, D1 x = 16 * (wz (2 * n) x).re - (wz (2 * (2 * n)) x).re := by
    intro x
    simp [hD1, hq, Complex.mul_re]
  have hqreal : ∀ x : ℝ, q x = ((D1 x : ℝ) : ℂ) := by
    intro x
    apply Complex.ext
    · rw [Complex.ofReal_re]
    · rw [Complex.ofReal_im]
      simp [hq, Complex.mul_im, (real_data h2n x).1, (real_data h4n x).1]
  have hder1 : ∀ x, HasDerivAt D (D1 x) x := by
    intro x
    have e : D = fun t => 16 * Real.log (Z t (2 * n) (2 * n) (2 * n) (2 * n)) -
        Real.log (Z t (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n))) := by
      funext t
      exact cube_eq_log (by omega : 0 < n) t
    rw [e, hqre]
    exact ((real_data h2n x).2.2.1.const_mul 16).sub (real_data h4n x).2.2.1
  have hder2 : ∀ x, HasDerivAt D1 (D2 x) x := by
    intro x
    have e : D1 = fun t : ℝ => 16 * (wz (2 * n) t).re - (wz (2 * (2 * n)) t).re := funext hqre
    rw [e]
    exact ((real_data h2n x).2.2.2.1.const_mul 16).sub (real_data h4n x).2.2.2.1
  have hb1 : ∀ x, |D1 x| ≤ CD * 16 ^ k := by
    intro x
    rw [hqre]
    have k1 := (Complex.abs_re_le_norm _).trans (real_data h2n x).2.1
    have k2 := (Complex.abs_re_le_norm _).trans (real_data h4n x).2.1
    have e : CD * 16 ^ k = 16 * (96 * ((2 * n : ℕ) : ℝ) ^ 4) + 96 * ((2 * (2 * n) : ℕ) : ℝ) ^ 4 := by
      rw [hCD]
      push_cast
      rw [mul_assoc, ← hn4]
      ring
    rw [e]
    refine (abs_sub _ _).trans ?_
    rw [abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 16)]
    linarith
  set M2 : ℝ := 1283457024 * (n : ℝ) ^ 8 with hM2
  have hM20 : 0 ≤ M2 := by positivity
  have hb2 : ∀ x, |D2 x| ≤ M2 := by
    intro x
    have k1 := (Complex.abs_re_le_norm _).trans (real_data h2n x).2.2.2.2
    have k2 := (Complex.abs_re_le_norm _).trans (real_data h4n x).2.2.2.2
    have e : M2 = 16 * (18432 * (((2 * n : ℕ) : ℝ) ^ 4) ^ 2) +
        18432 * (((2 * (2 * n) : ℕ) : ℝ) ^ 4) ^ 2 := by
      rw [hM2]
      push_cast
      ring
    rw [e]
    refine (abs_sub _ _).trans ?_
    rw [abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 16)]
    linarith
  have hM2C : 1 + M2 ≤ C2 * 256 ^ k := by
    rw [hM2, hn8, hC2]
    have : (1 : ℝ) ≤ 256 ^ k := one_le_pow₀ (by norm_num)
    nlinarith
  have hDnn : ∀ x, 0 ≤ D x := fun x => cube_nonneg (Grand.boites x) (wilson_pos x) hn2
  set ε : ℝ := (1 / 10 : ℝ) ^ (2 ^ (k - K)) with hε
  have hε0 : 0 < ε := by positivity
  have hbaseD : ∀ x ∈ Icc 0 (b - δ), D x ≤ ε := by
    intro x hx
    have e : 100000 * D x ≤ ε := hK k hkK x hx
    have := hDnn x
    linarith
  -- consequences of the growth lemma without zeros
  have hsq : C2 * 2 ^ (16 * k) * Real.sqrt ε < 1 / 10 ^ 7 := by
    have h0 := hg 0 0 (by
      rw [pow_zero]
      have : (1 : ℝ) ≤ (2 : ℝ) ^ ((1 - η') / 2 * k) :=
        Real.one_le_rpow (by norm_num) (by positivity)
      linarith) (by rw [Nat.cast_zero]; positivity)
    rw [pow_zero, pow_zero, mul_one, ← Real.sqrt_eq_rpow] at h0
    refine lt_of_le_of_lt ?_ h0
    apply mul_le_mul_of_nonneg_right _ (Real.sqrt_nonneg _)
    apply mul_le_mul_of_nonneg_right _ (by positivity)
    have : 0 ≤ CM * C2 := by positivity
    linarith
  have h256 : (256 : ℝ) ^ k ≤ 2 ^ (16 * k) := by
    rw [pow_mul]
    exact pow_le_pow_left₀ (by norm_num) (by norm_num) k
  set ε0 : ℝ := Real.sqrt ε * (1 + M2) with hε0def
  have hε00 : 0 < ε0 := by
    have := Real.sqrt_pos.mpr hε0
    positivity
  have hε01 : ε0 ≤ 1 := by
    have h1 : 1 + M2 ≤ C2 * 2 ^ (16 * k) :=
      hM2C.trans (mul_le_mul_of_nonneg_left h256 (by positivity))
    have h2 := mul_le_mul_of_nonneg_left h1 (Real.sqrt_nonneg ε)
    rw [mul_comm (Real.sqrt ε) (C2 * _)] at h2
    have h3 : (1 : ℝ) / 10 ^ 7 ≤ 1 := by norm_num
    exact h2.trans (hsq.le.trans h3)
  have hεsmall : ε < 1 / 10 ^ 7 := by
    have h1 : ε ≤ Real.sqrt ε := by
      have h2 : ε ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
      refine Real.le_sqrt_of_sq_le ?_
      rw [sq]
      exact mul_le_of_le_one_left hε0.le h2
    have h3 : (1 : ℝ) ≤ C2 * 2 ^ (16 * k) :=
      one_le_mul_of_one_le_of_one_le hC21 (one_le_pow₀ (by norm_num))
    exact (h1.trans (le_mul_of_one_le_left (Real.sqrt_nonneg _) h3)).trans_lt hsq
  set M : ℝ := CM * 64 ^ k with hM
  have hM1 : 1 ≤ M := one_le_mul_of_one_le_of_one_le hCM1 (one_le_pow₀ (by norm_num))
  have hM0 : 0 < M := zero_lt_one.trans_le hM1
  set A : ℝ := CA * 16 ^ k with hA
  have hA0 : 0 < A := by positivity
  have hAR : 4000 * A / R ^ 2 ≤ M := by
    have h1 : ((k : ℝ) + 1) ≤ 2 ^ k := by
      have : k + 1 ≤ 2 ^ k := Nat.lt_two_pow_self
      exact_mod_cast this
    have h2 : ((k : ℝ) + 1) ^ 2 ≤ 4 ^ k := by
      have := pow_le_pow_left₀ hk1.le h1 2
      rwa [← pow_mul, mul_comm, pow_mul, show (2 : ℝ) ^ 2 = 4 by norm_num] at this
    have e : 4000 * A / R ^ 2 = 4000 * CA / c' ^ 2 * (16 ^ k * ((k : ℝ) + 1) ^ 2) := by
      rw [hA, hR]
      field_simp
    have e64 : (64 : ℝ) ^ k = 16 ^ k * 4 ^ k := by rw [← mul_pow]; norm_num
    rw [e, hM, hCM, e64]
    refine mul_le_mul (by linarith) (mul_le_mul_of_nonneg_left h2 (by positivity))
      (by positivity) (by positivity)
  -- the holomorphic function near each real point
  have hlocal : ∀ y ∈ Icc (0 : ℝ) B, ∃ H : ℂ → ℂ, DifferentiableOn ℂ H (ball (y : ℂ) (R / 16)) ∧
      (∀ z ∈ ball (y : ℂ) (R / 16), ‖H z‖ ≤ M) ∧
      ∀ x : ℝ, (x : ℂ) ∈ ball (y : ℂ) (R / 16) → H x = Pz S' Dc x * q x := by
    intro y hy
    have one : ∀ s : ℕ, s ≤ 2 * (2 * n) →
        (∀ a : ℂ, (∃ x ∈ Set.Icc (0 : ℝ) B, dist a (x : ℂ) < c / ((k : ℝ) + 1)) →
          Zcube s a = 0 → a ∈ S) →
        ∃ T : ℂ → ℂ, DifferentiableOn ℂ T (ball (y : ℂ) (R / 16)) ∧
          (∀ z ∈ ball (y : ℂ) (R / 16), ‖T z‖ ≤ 194 * A / R ^ 2) ∧
          ∀ z ∈ ball (y : ℂ) (R / 16), Zcube s z ≠ 0 → T z = Pz S' Dc z * wz s z := by
      intro s hs hzero
      have hsr : (s : ℝ) ≤ 4 * n := by
        have : s ≤ 4 * n := by omega
        exact_mod_cast this
      have hV : 12 * ((s * s * s * s : ℕ) : ℝ) * (B + 1) ≤ A := by
        have h4 : (s : ℝ) ^ 4 ≤ (4 * n) ^ 4 := pow_le_pow_left₀ (Nat.cast_nonneg _) hsr 4
        have e : A = 12 * (4 * (n : ℝ)) ^ 4 * (B + 1) := by
          rw [hA, hCA, mul_pow, hn4]
          ring
        rw [e]
        apply mul_le_mul_of_nonneg_right _ (by linarith)
        apply mul_le_mul_of_nonneg_left _ (by norm_num)
        refine le_trans (le_of_eq ?_) h4
        push_cast
        ring
      have hvol : (0 : ℝ) ≤ 12 * ((s * s * s * s : ℕ) : ℝ) := by positivity
      refine exists_PlogDeriv (F := Zcube s) (y := (y : ℂ)) (R := R) (A := A) (D := Dc)
        (S := S') hR0 hR1 hA0 hDc1 (differentiable_Zc s s s s) ?_ ?_ ?_ (hdist y hy)
      · intro z hz
        refine (norm_Zc_le s s s s z).trans (Real.exp_le_exp.mpr (le_trans ?_ hV))
        apply mul_le_mul_of_nonneg_left _ hvol
        have h1 : |z.re - y| ≤ ‖z - (y : ℂ)‖ := by
          simpa using Complex.abs_re_le_norm (z - (y : ℂ))
        have h2 : ‖z - (y : ℂ)‖ ≤ R := by
          rw [← dist_eq_norm]
          exact mem_closedBall.mp hz
        have h3 := abs_sub_abs_le_abs_sub z.re y
        rw [abs_of_nonneg hy.1] at h3
        linarith [hy.2]
      · have hpos : 0 < Z y s s s s := (Real.exp_pos _).trans_le (Z_lower s s s s y)
        rw [Zcube, Zc_ofReal, Complex.norm_real, Real.norm_of_nonneg hpos.le]
        refine le_trans (Real.exp_le_exp.mpr ?_) (Z_lower s s s s y)
        have h1 := mul_le_mul_of_nonneg_left
          (show |y| ≤ B + 1 by rw [abs_of_nonneg hy.1]; linarith [hy.2]) hvol
        linarith
      · intro a ha ha0
        have hay : dist a (y : ℂ) < c / ((k : ℝ) + 1) :=
          lt_of_le_of_lt (mem_closedBall.mp ha) (by linarith)
        exact Finset.mem_filter.mpr ⟨hzero a ⟨y, hy, hay⟩ ha0, y, hy, hay⟩
    obtain ⟨T1, d1, b1, e1⟩ := one (2 * n) (by omega) (fun a ha h0 => hSz a ha (Or.inl h0))
    obtain ⟨T2, d2, b2, e2⟩ := one (2 * (2 * n)) le_rfl (fun a ha h0 => hSz a ha (Or.inr h0))
    refine ⟨fun z => 16 * T1 z - T2 z, (d1.const_mul 16).sub d2, fun z hz => ?_, fun x hx => ?_⟩
    · refine le_trans ?_ hAR
      have k1 := b1 z hz
      have k2 := b2 z hz
      have h1 : ‖16 * T1 z - T2 z‖ ≤ 16 * ‖T1 z‖ + ‖T2 z‖ := by
        refine (norm_sub_le _ _).trans (le_of_eq ?_)
        rw [norm_mul]
        norm_num
      have h2 : 0 ≤ A / R ^ 2 := by positivity
      have e3 : 194 * A / R ^ 2 = 194 * (A / R ^ 2) := by ring
      have e4 : 4000 * A / R ^ 2 = 4000 * (A / R ^ 2) := by ring
      rw [e3] at k1 k2
      rw [e4]
      linarith
    · have hne : ∀ s : ℕ, Zcube s (x : ℂ) ≠ 0 := by
        intro s
        rw [Zcube, Zc_ofReal, Complex.ofReal_ne_zero]
        exact ((Real.exp_pos _).trans_le (Z_lower s s s s x)).ne'
      change 16 * T1 x - T2 x = _
      rw [e1 _ hx (hne _), e2 _ hx (hne _)]
      simp only [hq]
      ring
  -- propagation
  set P : ℝ → ℝ := fun x => ‖Pz S' Dc (x : ℂ) * q x‖ with hP
  have hPD : ∀ x : ℝ, P x = ‖Pz S' Dc (x : ℂ)‖ * |D1 x| := by
    intro x
    simp only [hP]
    rw [norm_mul, hqreal x, Complex.norm_real, Real.norm_eq_abs]
  have hbase : ∀ x ∈ Icc 0 (b - δ), P x ≤ ε0 := by
    intro x hx
    have hxB : x ∈ Icc (0 : ℝ) B := ⟨hx.1, by linarith [hx.2]⟩
    have h1 : ‖Pz S' Dc (x : ℂ)‖ ≤ 1 :=
      norm_Pz_le hDc0 (hdist x hxB x (mem_ball_self (by positivity)))
    rw [hPD]
    refine (mul_le_of_le_one_left (abs_nonneg _) h1).trans ?_
    exact landau hder1 hder2 hb2 hDnn hε0 (hbaseD x hx)
  have hstep : ∀ y ∈ Icc 0 B, ∀ e : ℝ, 0 < e → (∀ x ∈ Icc (y - 3 * h) (y - h), P x ≤ e) →
      P y ≤ e ^ (1 / 3 : ℝ) * M ^ (2 / 3 : ℝ) := by
    intro y hy e he hs
    obtain ⟨H, hHd, hHb, hHr⟩ := hlocal y hy
    have hsub : ball (y : ℂ) (7 * h) ⊆ ball (y : ℂ) (R / 16) := ball_subset_ball (by linarith)
    have hmem : ∀ x ∈ Icc (y - 3 * h) (y - h), (x : ℂ) ∈ ball (y : ℂ) (R / 16) := by
      intro x hx
      rw [mem_ball, Complex.isometry_ofReal.dist_eq, Real.dist_eq, abs_lt]
      constructor <;> linarith [hx.1, hx.2]
    have key := segment_to_point (F := H) (b := y) (ε := e) (M := M) hh0 he hM0 (hHd.mono hsub)
      (fun z hz => hHb z (hsub hz)) (fun x hx => by
        rw [hHr x (hmem x hx)]
        exact hs x hx)
    rwa [hHr y (mem_ball_self (by positivity))] at key
  set J : ℕ := ⌈δ / h⌉₊ with hJ
  have hJh : δ ≤ (J : ℝ) * h := by
    have := Nat.le_ceil (δ / h)
    rwa [div_le_iff₀ hh0] at this
  have h3J : (3 : ℝ) ^ J ≤ 9 * (2 : ℝ) ^ ((1 - η') / 2 * k) := by
    have h1 : (J : ℝ) < δ / h + 1 := Nat.ceil_lt_add_one (by positivity)
    have h2 : δ / h ≤ (1 - η') * ((k : ℝ) + 1) / 4 := by
      rw [div_le_iff₀ hh0]
      have e : (1 - η') * ((k : ℝ) + 1) / 4 * h = c' * (1 - η') / 640 := by
        rw [hh]
        field_simp
        ring
      rw [e]
      exact hδc
    have h3 : (J : ℝ) ≤ (1 - η') / 4 * k + ((1 - η') / 4 + 1) := by linarith
    have h4 : (3 : ℝ) ^ J ≤ (3 : ℝ) ^ ((1 - η') / 4 * k + ((1 - η') / 4 + 1)) := by
      rw [← Real.rpow_natCast]
      exact Real.rpow_le_rpow_of_exponent_le (by norm_num) h3
    have h5 : (3 : ℝ) ^ ((1 - η') / 4 * k) ≤ (2 : ℝ) ^ ((1 - η') / 2 * k) := by
      have e : (2 : ℝ) ^ ((1 - η') / 2 * k) = (4 : ℝ) ^ ((1 - η') / 4 * k) := by
        rw [show (4 : ℝ) = (2 : ℝ) ^ (2 : ℝ) by norm_num, ← Real.rpow_mul (by norm_num)]
        congr 1
        ring
      rw [e]
      exact Real.rpow_le_rpow (by norm_num) (by norm_num) (by positivity)
    have h6 : (3 : ℝ) ^ ((1 - η') / 4 + 1) ≤ 9 := by
      have : (3 : ℝ) ^ ((1 - η') / 4 + 1) ≤ (3 : ℝ) ^ (2 : ℝ) :=
        Real.rpow_le_rpow_of_exponent_le (by norm_num) (by linarith)
      exact this.trans (by norm_num)
    rw [Real.rpow_add (by norm_num)] at h4
    refine h4.trans ?_
    rw [mul_comm 9]
    exact mul_le_mul h5 h6 (by positivity) (by positivity)
  have key := propagation (D := P) hbB hh0 hε00 hM0 (hε01.trans hM1) hδ.le (by linarith)
    hstep hbase J
  set t : ℝ := (1 / 3 : ℝ) ^ J with ht
  have ht0 : 0 < t := by positivity
  have ht1 : t ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  set E : ℝ := CM * C2 * 2 ^ (14 * k) * ε ^ (t / 2) with hE
  have hE0 : 0 ≤ E := by positivity
  have hPE : ∀ x ∈ Icc (b - δ) b, P x ≤ E := by
    intro x hx
    have h0x : 0 ≤ x := by linarith [hx.1]
    refine (key x ⟨h0x, hx.2⟩ (by linarith [hx.2])).trans ?_
    have h1 : (ε0 / M) ^ t ≤ ε0 ^ t :=
      Real.rpow_le_rpow (div_pos hε00 hM0).le (div_le_self hε00.le hM1) ht0.le
    have h2 : ε0 ^ t ≤ ε ^ (t / 2) * (1 + M2) := by
      rw [hε0def, Real.mul_rpow (Real.sqrt_nonneg _) (by positivity),
        Real.sqrt_eq_rpow, ← Real.rpow_mul hε0.le, show 1 / 2 * t = t / 2 by ring]
      refine mul_le_mul_of_nonneg_left ?_ (by positivity)
      have := Real.rpow_le_rpow_of_exponent_le (by linarith : (1 : ℝ) ≤ 1 + M2) ht1
      rwa [Real.rpow_one] at this
    have h3 : ε0 ^ t ≤ ε ^ (t / 2) * (C2 * 256 ^ k) :=
      h2.trans (mul_le_mul_of_nonneg_left hM2C (by positivity))
    refine (mul_le_mul_of_nonneg_left (h1.trans h3) hM0.le).trans (le_of_eq ?_)
    have e14 : (2 : ℝ) ^ (14 * k) = 64 ^ k * 256 ^ k := by
      rw [pow_mul, ← mul_pow]
      norm_num
    rw [hM, hE, e14]
    ring
  -- integration up to `b`
  set τ : ℝ := (1 / 2 : ℝ) ^ (20 * k) with hτ
  have hτ0 : 0 < τ := by positivity
  have hτ1 : τ ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  set G : ℝ := E * (2 ^ d * 2 ^ (20 * k)) ^ m with hG
  have hG0 : 0 ≤ G := by positivity
  have hgood : ∀ x ∈ Icc (b - δ) b, (∀ a ∈ S', τ ≤ |x - a.re|) → |D1 x| ≤ G := by
    intro x hx hfar
    have h1 := le_norm_Pz (S := S') (D := Dc) hDc0 hτ0.le hfar
    have hτD : τ / Dc ≤ 1 := by
      rw [div_le_one hDc0]
      linarith
    have h2 : (τ / Dc) ^ m ≤ ‖Pz S' Dc (x : ℂ)‖ :=
      (pow_le_pow_of_le_one (by positivity) hτD hS'c).trans h1
    have h3 : (τ / Dc) ^ m * |D1 x| ≤ E := by
      have := mul_le_mul_of_nonneg_right h2 (abs_nonneg (D1 x))
      rw [← hPD] at this
      exact this.trans (hPE x hx)
    have h4 : 1 ≤ (2 ^ d * 2 ^ (20 * k)) ^ m * (τ / Dc) ^ m := by
      rw [← mul_pow]
      refine one_le_pow₀ ?_
      have e : τ * 2 ^ (20 * k) = 1 := by
        rw [hτ, ← mul_pow]
        norm_num
      have e2 : (2 ^ d * 2 ^ (20 * k) : ℝ) * (τ / Dc) = 2 ^ d / Dc * (τ * 2 ^ (20 * k)) := by
        ring
      rw [e2, e, mul_one, le_div_iff₀ hDc0, one_mul]
      exact hd.le
    calc |D1 x| = 1 * |D1 x| := (one_mul _).symm
      _ ≤ ((2 ^ d * 2 ^ (20 * k)) ^ m * (τ / Dc) ^ m) * |D1 x| :=
          mul_le_mul_of_nonneg_right h4 (abs_nonneg _)
      _ = (2 ^ d * 2 ^ (20 * k)) ^ m * ((τ / Dc) ^ m * |D1 x|) := by ring
      _ ≤ (2 ^ d * 2 ^ (20 * k)) ^ m * E := mul_le_mul_of_nonneg_left h3 (by positivity)
      _ = G := by rw [hG, mul_comm]
  have hcont : Continuous D1 :=
    continuous_iff_continuousAt.mpr fun x => (hder2 x).continuousAt
  have hint := integrate_around (D := D) (D1 := D1) (a := b - δ) (b := b) (G := G)
    (Dm := CD * 16 ^ k) (τ := τ) (S := S') (by linarith) hτ0.le hG0 (by positivity) hder1 hcont
    hb1 hgood
  have t1 : D (b - δ) < 1 / 10 ^ 7 :=
    lt_of_le_of_lt (hbaseD _ ⟨by linarith, le_rfl⟩) hεsmall
  have t2 : (b - (b - δ)) * G < 1 / 10 ^ 7 := by
    have e : b - (b - δ) = δ := by ring
    rw [e]
    refine lt_of_le_of_lt (mul_le_of_le_one_left hG0 hδ1) ?_
    refine lt_of_le_of_lt ?_ (hg J m h3J hmη)
    have e2 : G = CM * C2 * 2 ^ (14 * k) * (2 ^ d * 2 ^ (20 * k)) ^ m * ε ^ (t / 2) := by
      rw [hG, hE]
      ring
    rw [e2]
    apply mul_le_mul_of_nonneg_right _ (by positivity)
    apply mul_le_mul_of_nonneg_right _ (by positivity)
    refine mul_le_mul (by linarith) (pow_le_pow_right₀ (by norm_num) (by omega))
      (by positivity) hCC0
  have t3 : (S'.card : ℝ) * (CD * 16 ^ k * (2 * τ)) < 1 / 10 ^ 7 := by
    have h1 : (S'.card : ℝ) ≤ 2 ^ k := le_trans (by exact_mod_cast hS'c) hm2
    refine lt_of_le_of_lt (mul_le_mul_of_nonneg_right h1 (by positivity)) (lt_of_eq_of_lt ?_ htl)
    have e : (2 : ℝ) ^ k * 16 ^ k * (1 / 2) ^ (20 * k) = (1 / 2) ^ (15 * k) := by
      rw [pow_mul, pow_mul, ← mul_pow, ← mul_pow]
      norm_num
    rw [hτ, ← e]
    ring
  refine ⟨k, ?_⟩
  change D b < 1 / 1000000
  have : (1 : ℝ) / 10 ^ 7 + 1 / 10 ^ 7 + 1 / 10 ^ 7 < 1 / 1000000 := by norm_num
  linarith

/-- **Few zeros, no loss of the gap.** At most `2^(η k)` points of the tube of width
`c/(k+1)` may be zeros, for infinitely many dyadic sizes, with `η < 1` and `c > 0`. -/
theorem uniform_gap_of_few_zeros {N₀ : ℕ} (hN : 2 ≤ N₀) {B c η : ℝ} (hc : 0 < c) (hη : η < 1)
    (h : ∃ᶠ k : ℕ in Filter.atTop, ∃ m : ℕ, (m : ℝ) ≤ (2 : ℝ) ^ (η * k) ∧ FewZeros N₀ B c k m) :
    ∃ n : ℕ, 0 < n ∧ 4 ∣ n ∧ ∀ β ∈ Set.Icc 0 B, Wide β n ∧ GapConclusion β n := by
  have hpass : Icc 0 B ⊆ passing N₀ := by
    by_contra hcon
    obtain ⟨x, hx, hxp⟩ := not_subset.mp hcon
    have hS : IsCompact (Icc (0 : ℝ) B ∩ (passing N₀)ᶜ) :=
      isCompact_Icc.inter_right (isOpen_passing hN).isClosed_compl
    obtain ⟨b, hbS, hmin⟩ := hS.exists_isLeast ⟨x, hx, hxp⟩
    have h00 : (0 : ℝ) ∈ passing N₀ := by
      refine ⟨0, ?_⟩
      have hz : cube (Grand.boite 0) (2 ^ 0 * N₀) = 0 := cube_zero (by omega)
      unfold dfct
      rw [hz]
      norm_num
    have hb0 : 0 < b := lt_of_le_of_ne hbS.1.1 (fun e => hbS.2 (e ▸ h00))
    refine hbS.2 (passing_of_few_zeros hN hc hη h hb0 hbS.1.2 (fun y hy => ?_))
    by_contra hyp
    exact absurd (hmin ⟨⟨hy.1, hy.2.le.trans hbS.1.2⟩, hyp⟩) (not_le.mpr hy.2)
  obtain ⟨K, hK⟩ := uniform_decay hN isCompact_Icc hpass
  have h2 := size_ge hN K
  have e8 : 2 ^ (K + 3) * N₀ = 8 * (2 ^ K * N₀) := by ring
  refine ⟨2 * (2 ^ (K + 3) * N₀), by omega, by omega, fun β hβ => gap_of_cube (by omega) (by omega) ?_⟩
  have e := hK (K + 3) (by omega) β hβ
  have p : (1 / 10 : ℝ) ^ (2 ^ (K + 3 - K)) ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  have e' : 100000 * cube (Grand.boite β) (2 ^ (K + 3) * N₀) ≤ 1 := e.trans p
  have t : (0.01 : ℝ) ≤ threshold := by
    unfold threshold
    have := Real.one_sub_inv_le_log_of_pos (by norm_num : (0 : ℝ) < 1.01402)
    refine le_trans (by norm_num) this
  linarith

#print axioms uniform_gap_of_few_zeros
end YM.Zeros
