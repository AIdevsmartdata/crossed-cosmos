import ZD_SansPincement
import ZE_Propagation
import ZE_Croissance

/-! Tubes of logarithmic width free of zeros, for infinitely many dyadic sizes,
imply one lower bound for the transfer gap on [0,B]. Fixed lattice coupling; the
hypothesis is not proved here. -/
noncomputable section
namespace YM.Zeros
open Filter Set Metric OneSmallBox OneBox4 YM.TroisCylindres Topology
set_option autoImplicit false
set_option maxHeartbeats 1000000

/-- The tube of width c/(k+1) around [0,B] contains no zero of the k-th dyadic cube nor of its double. -/
def LogTube (N₀ : ℕ) (B c : ℝ) (k : ℕ) : Prop :=
  ∀ z : ℂ, (∃ x ∈ Set.Icc (0 : ℝ) B, dist z (x : ℂ) < c / ((k : ℝ) + 1)) →
    Zcube (2 * (2 ^ k * N₀)) z ≠ 0 ∧ Zcube (2 * (2 * (2 ^ k * N₀))) z ≠ 0

variable {N₀ : ℕ}

lemma passing_of_log_tube (hN : 2 ≤ N₀) {B c : ℝ} (hc : 0 < c)
    (hf : ∃ᶠ k : ℕ in atTop, LogTube N₀ B c k) {b : ℝ} (hb : 0 < b) (hbB : b ≤ B)
    (hl : Ico 0 b ⊆ passing N₀) : b ∈ passing N₀ := by
  set δ : ℝ := min (b / 2) (c / 1000) with hδdef
  have hδ : 0 < δ := lt_min (by positivity) (by positivity)
  have hδb : δ ≤ b / 2 := min_le_left _ _
  have hδc : δ ≤ c / 1000 := min_le_right _ _
  obtain ⟨K, hK⟩ := uniform_decay hN (isCompact_Icc : IsCompact (Icc (0 : ℝ) (b - δ)))
    (fun x hx => hl ⟨hx.1, by linarith [hx.2]⟩)
  set C : ℝ := 340 * (12 * ((4 * N₀ : ℕ) : ℝ) ^ 4 * (B + c)) + 1 with hCdef
  have hBc : 0 ≤ B + c := by linarith
  have hC1 : 1 ≤ C := by
    have : (0 : ℝ) ≤ 340 * (12 * ((4 * N₀ : ℕ) : ℝ) ^ 4 * (B + c)) := by positivity
    linarith
  have hC0 : 0 ≤ C := zero_le_one.trans hC1
  have hsmall : ∀ᶠ k : ℕ in atTop, c / (10 * ((k : ℝ) + 1)) ≤ b / 6 := by
    have ht : Tendsto (fun k : ℕ => c / 10 * (1 / ((k : ℝ) + 1))) atTop (𝓝 0) := by
      simpa using (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).const_mul (c / 10)
    filter_upwards [ht.eventually (gt_mem_nhds (by positivity : (0 : ℝ) < b / 6))] with k hk
    have e : c / (10 * ((k : ℝ) + 1)) = c / 10 * (1 / ((k : ℝ) + 1)) := by
      field_simp
    rw [e]
    exact hk.le
  obtain ⟨k, hz, ⟨hg, hsm⟩, hkK⟩ :=
    (hf.and_eventually (((croissance hC0 K).and hsmall).and (eventually_ge_atTop K))).exists
  set h : ℝ := c / (10 * ((k : ℝ) + 1)) with hhdef
  have hk1 : (0 : ℝ) < (k : ℝ) + 1 := by positivity
  have hh : 0 < h := by positivity
  have h10 : 10 * h = c / ((k : ℝ) + 1) := by
    rw [hhdef]
    field_simp
  have h10c : 10 * h ≤ c := by
    rw [h10]
    exact div_le_self hc.le (by linarith [Nat.cast_nonneg (α := ℝ) k])
  set ε : ℝ := (1 / 10 : ℝ) ^ (2 ^ (k - K)) with hεdef
  have hε : 0 < ε := by positivity
  have hε1 : ε ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  set M : ℝ := C * 16 ^ k with hMdef
  have hM1 : 1 ≤ M := one_le_mul_of_one_le_of_one_le hC1 (one_le_pow₀ (by norm_num))
  have hM : 0 < M := zero_lt_one.trans_le hM1
  set J : ℕ := ⌈δ / h⌉₊ with hJdef
  have hJ : 100 * J ≤ k + 201 := by
    have h1 : (J : ℝ) < δ / h + 1 := Nat.ceil_lt_add_one (by positivity)
    have h2 : δ / h ≤ ((k : ℝ) + 1) / 100 := by
      rw [div_le_iff₀ hh]
      have e : ((k : ℝ) + 1) / 100 * h = c / 1000 := by
        rw [hhdef]
        field_simp
        ring
      rw [e]
      exact hδc
    have h3 : (100 : ℝ) * J ≤ (k : ℝ) + 201 := by linarith
    exact_mod_cast h3
  have hJh : δ ≤ (J : ℝ) * h := by
    have := Nat.le_ceil (δ / h)
    rwa [div_le_iff₀ hh] at this
  have hstep : ∀ y ∈ Icc 0 B, ∀ e : ℝ, 0 < e →
      (∀ x ∈ Icc (y - 3 * h) (y - h), cube (Grand.boite x) (2 ^ k * N₀) ≤ e) →
      cube (Grand.boite y) (2 ^ k * N₀) ≤ e ^ (1 / 3 : ℝ) * M ^ (2 / 3 : ℝ) := by
    intro y hy e he hs
    have hfree : ∀ z ∈ ball (y : ℂ) (10 * h),
        Zcube (2 * (2 ^ k * N₀)) z ≠ 0 ∧ Zcube (2 * (2 * (2 ^ k * N₀))) z ≠ 0 := by
      intro z hz'
      rw [mem_ball, h10] at hz'
      exact hz z ⟨y, hy, hz'⟩
    refine (step (size_ge hN k) hh he (fun z hz' => (hfree z hz').1)
      (fun z hz' => (hfree z hz').2) hs).trans ?_
    apply mul_le_mul_of_nonneg_left _ (Real.rpow_nonneg he.le _)
    have habs : |y| = y := abs_of_nonneg hy.1
    apply Real.rpow_le_rpow
    · positivity
    · have e1 : (340 * (12 * ((4 * (2 ^ k * N₀) : ℕ) : ℝ) ^ 4 * (|y| + 10 * h)) : ℝ) =
          340 * (12 * ((4 * N₀ : ℕ) : ℝ) ^ 4 * (|y| + 10 * h)) * 16 ^ k := by
        push_cast
        rw [show (16 : ℝ) = 2 ^ 4 by norm_num, ← pow_mul]
        ring
      rw [e1, hMdef]
      apply mul_le_mul_of_nonneg_right _ (by positivity)
      have hle : |y| + 10 * h ≤ B + c := by
        rw [habs]
        linarith [hy.2]
      have := mul_le_mul_of_nonneg_left hle
        (by positivity : (0 : ℝ) ≤ 340 * (12 * ((4 * N₀ : ℕ) : ℝ) ^ 4))
      rw [hCdef]
      linarith
    · norm_num
  have hbase : ∀ x ∈ Icc 0 (b - δ), cube (Grand.boite x) (2 ^ k * N₀) ≤ ε := by
    intro x hx
    have e : 100000 * cube (Grand.boite x) (2 ^ k * N₀) ≤ ε := hK k hkK x hx
    have p := cube_nonneg (Grand.boites x) (wilson_pos x) (size_ge hN k)
    linarith
  have key := propagation (D := fun x => cube (Grand.boite x) (2 ^ k * N₀)) hbB hh hε hM
    (hε1.trans hM1) hδ.le (by linarith) hstep hbase J b ⟨hb.le, le_rfl⟩ (by linarith)
  refine ⟨k, ?_⟩
  change cube (Grand.boite b) (2 ^ k * N₀) < 1 / 1000000
  refine lt_of_le_of_lt (key.trans ?_) (hg J hJ)
  apply mul_le_mul_of_nonneg_left _ hM.le
  exact Real.rpow_le_rpow (div_pos hε hM).le (div_le_self hε.le hM1) (by positivity)

/-- The constant c is arbitrary and the sizes can be arbitrarily sparse. -/
theorem uniform_gap_of_log_tube {N₀ : ℕ} (hN : 2 ≤ N₀) {B c : ℝ} (hc : 0 < c)
    (h : ∃ᶠ k : ℕ in Filter.atTop, LogTube N₀ B c k) :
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
    refine hbS.2 (passing_of_log_tube hN hc h hb0 hbS.1.2 (fun y hy => ?_))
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

#print axioms uniform_gap_of_log_tube
end YM.Zeros

