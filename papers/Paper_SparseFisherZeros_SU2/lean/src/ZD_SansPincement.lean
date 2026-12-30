import ZA_Analysis
import ZB_Partition
import ZC_Doubling

/-! No pinching of the zeros of cubic partition functions implies the lattice gap.
The only hypothesis is `NoPinch`: each coupling of the interval has a complex disc
which, for infinitely many k, contains no zero of the partition functions of the
periodic cubes of sides 2 N₀ 2^k and 2 N₀ 2^(k+1). Fixed lattice coupling, SU(2),
Wilson action, four dimensions. Nothing is said about the continuum limit, and the
hypothesis is not proved here. -/
noncomputable section
namespace YM.Zeros
open Filter Set Metric OneSmallBox OneBox4 YM.TroisCylindres Topology
set_option autoImplicit false
set_option maxHeartbeats 1000000

/-- Partition function of the periodic cube of side s, in links, at complex coupling. -/
abbrev Zcube (s : ℕ) (z : ℂ) : ℂ := Zc s s s s z

/-- Infinitely many dyadic cubes and their doubles have no zero in some disc around b. -/
def NoPinch (N₀ : ℕ) (b : ℝ) : Prop :=
  ∃ r : ℝ, 0 < r ∧ ∃ᶠ k : ℕ in atTop, ∀ z ∈ ball (b : ℂ) r,
    Zcube (2 * (2 ^ k * N₀)) z ≠ 0 ∧ Zcube (2 * (2 * (2 ^ k * N₀))) z ≠ 0

/-- Defect 16 log Z(cube) - log Z(doubled cube) at the k-th dyadic size. -/
def dfct (N₀ k : ℕ) (β : ℝ) : ℝ := cube (Grand.boite β) (2 ^ k * N₀)

def passing (N₀ : ℕ) : Set ℝ := {β | ∃ k, dfct N₀ k β < 1 / 1000000}

variable {N₀ : ℕ}

lemma size_ge (hN : 2 ≤ N₀) (k : ℕ) : 2 ≤ 2 ^ k * N₀ := by
  have h := Nat.one_le_two_pow (n := k)
  nlinarith

lemma isOpen_level (hN : 2 ≤ N₀) (k : ℕ) : IsOpen {β : ℝ | dfct N₀ k β < 1 / 1000000} := by
  have h := size_ge hN k
  exact isOpen_lt (cube_continuous (by omega)) continuous_const

lemma isOpen_passing (hN : 2 ≤ N₀) : IsOpen (passing N₀) := by
  have e : passing N₀ = ⋃ k, {β : ℝ | dfct N₀ k β < 1 / 1000000} := by
    ext β
    simp [passing]
  rw [e]
  exact isOpen_iUnion (isOpen_level hN)

lemma decay (hN : 2 ≤ N₀) {K k i : ℕ} (hk : K ≤ k) (hi : i ≤ K) {β : ℝ}
    (h : dfct N₀ i β < 1 / 1000000) :
    100000 * dfct N₀ k β ≤ (1 / 10 : ℝ) ^ (2 ^ (k - K)) := by
  have hn := size_ge hN i
  have e := cube_iterate (Grand.boites β) (wilson_pos β) hn (le_of_lt h) (k - i)
  have hs : 2 ^ (k - i) * (2 ^ i * N₀) = 2 ^ k * N₀ := by
    rw [← mul_assoc, ← pow_add, Nat.sub_add_cancel (hi.trans hk)]
  rw [hs] at e
  have h0 := cube_nonneg (Grand.boites β) (wilson_pos β) hn
  have h1 : 100000 * cube (Grand.boite β) (2 ^ i * N₀) ≤ 1 / 10 := by
    have h' : cube (Grand.boite β) (2 ^ i * N₀) < 1 / 1000000 := h
    linarith
  calc 100000 * dfct N₀ k β ≤ (100000 * cube (Grand.boite β) (2 ^ i * N₀)) ^ (2 ^ (k - i)) := e
    _ ≤ (1 / 10 : ℝ) ^ (2 ^ (k - i)) := pow_le_pow_left₀ (by positivity) h1 _
    _ ≤ (1 / 10 : ℝ) ^ (2 ^ (k - K)) :=
        pow_le_pow_of_le_one (by norm_num) (by norm_num)
          (Nat.pow_le_pow_right (by norm_num) (by omega))

/-- On a compact set of passing couplings the defect decays doubly exponentially in k. -/
lemma uniform_decay (hN : 2 ≤ N₀) {E : Set ℝ} (hE : IsCompact E) (hsub : E ⊆ passing N₀) :
    ∃ K : ℕ, ∀ k, K ≤ k → ∀ β ∈ E, 100000 * dfct N₀ k β ≤ (1 / 10 : ℝ) ^ (2 ^ (k - K)) := by
  let U : ℕ → Set ℝ := fun K => {β | ∃ i ≤ K, dfct N₀ i β < 1 / 1000000}
  have hcov : E ⊆ ⋃ K, U K := by
    intro β hβ
    obtain ⟨k, hk⟩ := hsub hβ
    exact mem_iUnion.mpr ⟨k, k, le_rfl, hk⟩
  have hop : ∀ K, IsOpen (U K) := by
    intro K
    have e : U K = ⋃ i ∈ Set.Iic K, {β : ℝ | dfct N₀ i β < 1 / 1000000} := by
      ext β
      simp [U]
    rw [e]
    exact isOpen_biUnion fun i _ => isOpen_level hN i
  have hdir : Directed (· ⊆ ·) U := by
    apply Monotone.directed_le
    rintro a b hab β ⟨i, hi, h⟩
    exact ⟨i, hi.trans hab, h⟩
  obtain ⟨K, hK⟩ := hE.elim_directed_cover U hop hcov hdir
  refine ⟨K, fun k hk β hβ => ?_⟩
  obtain ⟨i, hi, h⟩ := hK hβ
  exact decay hN hk hi h

lemma cube_eq_log {n : ℕ} (hn : 0 < n) (β : ℝ) :
    cube (Grand.boite β) n =
      16 * Real.log (Z β (2 * n) (2 * n) (2 * n) (2 * n)) -
        Real.log (Z β (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n)) (2 * (2 * n))) := by
  have h₂ : 0 < 2 * n := by omega
  have e₁ := congrFun (logBoite hn hn) β
  have e₂ := congrFun (logBoite h₂ h₂) β
  unfold cube
  rw [e₁, e₂]
  unfold facesR
  push_cast
  ring

lemma exists_log_volume {s : ℕ} {b R A : ℝ} (hR : 0 < R) (hA : 0 < A)
    (h0 : ∀ z ∈ ball (b : ℂ) R, Zcube s z ≠ 0)
    (hV : 12 * ((s * s * s * s : ℕ) : ℝ) * (|b| + R) ≤ A) :
    ∃ g : ℂ → ℂ, DifferentiableOn ℂ g (ball (b : ℂ) R) ∧
      (∀ x : ℝ, (x : ℂ) ∈ ball (b : ℂ) R → g x = ((Real.log (Z x s s s s) : ℝ) : ℂ)) ∧
      ∀ z ∈ ball (b : ℂ) (3 * R / 4), ‖g z‖ ≤ 20 * A := by
  have hpos : ∀ x : ℝ, 0 < Z x s s s s := fun x => (Real.exp_pos _).trans_le (Z_lower s s s s x)
  have hnorm : ∀ x : ℝ, ‖Zcube s (x : ℂ)‖ = Z x s s s s := by
    intro x
    rw [Zcube, Zc_ofReal, Complex.norm_real, Real.norm_of_nonneg (hpos x).le]
  have hvol : (0 : ℝ) ≤ 12 * ((s * s * s * s : ℕ) : ℝ) := by positivity
  have hub : ∀ z ∈ ball (b : ℂ) R, ‖Zcube s z‖ ≤ Real.exp A := by
    intro z hz
    refine (norm_Zc_le s s s s z).trans (Real.exp_le_exp.mpr (le_trans ?_ hV))
    apply mul_le_mul_of_nonneg_left _ hvol
    have h1 : |z.re - b| ≤ ‖z - (b : ℂ)‖ := by
      simpa using Complex.abs_re_le_norm (z - (b : ℂ))
    have h2 : ‖z - (b : ℂ)‖ < R := by
      simpa [dist_eq_norm] using hz
    have h3 := abs_sub_abs_le_abs_sub z.re b
    linarith
  have hlb : Real.exp (-A) ≤ ‖Zcube s (b : ℂ)‖ := by
    rw [hnorm b]
    refine le_trans (Real.exp_le_exp.mpr ?_) (Z_lower s s s s b)
    have h1 := mul_le_mul_of_nonneg_left (by linarith : |b| ≤ |b| + R) hvol
    linarith
  obtain ⟨g, hd, hr, hb⟩ := exists_log_ball (F := Zcube s) hR hA
    (differentiable_Zc s s s s).differentiableOn h0
    (fun x _ => ⟨Z x s s s s, hpos x, Zc_ofReal s s s s x⟩) hub hlb
  refine ⟨g, hd, fun x hx => ?_, hb⟩
  rw [hr x hx, hnorm x]

/-- Smallness on a real segment crosses a disc free of zeros of two cubes. -/
lemma step {n : ℕ} (hn : 2 ≤ n) {b h ε : ℝ} (hh : 0 < h) (hε : 0 < ε)
    (h1 : ∀ z ∈ ball (b : ℂ) (10 * h), Zcube (2 * n) z ≠ 0)
    (h2 : ∀ z ∈ ball (b : ℂ) (10 * h), Zcube (2 * (2 * n)) z ≠ 0)
    (hs : ∀ x ∈ Icc (b - 3 * h) (b - h), cube (Grand.boite x) n ≤ ε) :
    cube (Grand.boite b) n ≤
      ε ^ (1 / 3 : ℝ) * (340 * (12 * ((4 * n : ℕ) : ℝ) ^ 4 * (|b| + 10 * h))) ^ (2 / 3 : ℝ) := by
  set A : ℝ := 12 * ((4 * n : ℕ) : ℝ) ^ 4 * (|b| + 10 * h) with hAdef
  have hn' : (0 : ℝ) < ((4 * n : ℕ) : ℝ) := by exact_mod_cast (by omega : 0 < 4 * n)
  have hbh : 0 < |b| + 10 * h := by positivity
  have hA : 0 < A := by positivity
  have hR : 0 < 10 * h := by positivity
  have v1 : 12 * (((2 * n) * (2 * n) * (2 * n) * (2 * n) : ℕ) : ℝ) * (|b| + 10 * h) ≤ A := by
    rw [hAdef]
    apply mul_le_mul_of_nonneg_right _ hbh.le
    have hn0 : (0 : ℝ) ≤ n := Nat.cast_nonneg n
    push_cast
    nlinarith [pow_nonneg hn0 4]
  have v2 : 12 * (((2 * (2 * n)) * (2 * (2 * n)) * (2 * (2 * n)) * (2 * (2 * n)) : ℕ) : ℝ) *
      (|b| + 10 * h) ≤ A := by
    rw [hAdef]
    apply le_of_eq
    push_cast
    ring
  obtain ⟨g₁, d₁, r₁, b₁⟩ := exists_log_volume hR hA h1 v1
  obtain ⟨g₂, d₂, r₂, b₂⟩ := exists_log_volume hR hA h2 v2
  let F : ℂ → ℂ := fun z => 16 * g₁ z - g₂ z
  have hreal : ∀ x : ℝ, (x : ℂ) ∈ ball (b : ℂ) (10 * h) →
      F x = ((cube (Grand.boite x) n : ℝ) : ℂ) := by
    intro x hx
    change 16 * g₁ x - g₂ x = _
    rw [r₁ x hx, r₂ x hx, cube_eq_log (by omega : 0 < n) x]
    push_cast
    ring
  have hnn : ∀ x : ℝ, 0 ≤ cube (Grand.boite x) n :=
    fun x => cube_nonneg (Grand.boites x) (wilson_pos x) hn
  have hnorm : ∀ x : ℝ, (x : ℂ) ∈ ball (b : ℂ) (10 * h) → ‖F x‖ = cube (Grand.boite x) n := by
    intro x hx
    rw [hreal x hx, Complex.norm_real, Real.norm_of_nonneg (hnn x)]
  have hsub : ball (b : ℂ) (7 * h) ⊆ ball (b : ℂ) (10 * h) := ball_subset_ball (by linarith)
  have hsub' : ball (b : ℂ) (7 * h) ⊆ ball (b : ℂ) (3 * (10 * h) / 4) :=
    ball_subset_ball (by linarith)
  have hd : DifferentiableOn ℂ F (ball (b : ℂ) (7 * h)) :=
    ((d₁.const_mul 16).sub d₂).mono hsub
  have hbd : ∀ z ∈ ball (b : ℂ) (7 * h), ‖F z‖ ≤ 340 * A := by
    intro z hz
    have k₁ := b₁ z (hsub' hz)
    have k₂ := b₂ z (hsub' hz)
    calc ‖F z‖ ≤ ‖16 * g₁ z‖ + ‖g₂ z‖ := norm_sub_le _ _
      _ = 16 * ‖g₁ z‖ + ‖g₂ z‖ := by rw [norm_mul]; norm_num
      _ ≤ 340 * A := by linarith
  have hseg : ∀ x : ℝ, x ∈ Icc (b - 3 * h) (b - h) → ‖F (x : ℂ)‖ ≤ ε := by
    intro x hx
    have hx' : (x : ℂ) ∈ ball (b : ℂ) (10 * h) := by
      rw [mem_ball, dist_eq_norm, ← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs, abs_lt]
      constructor <;> linarith [hx.1, hx.2]
    rw [hnorm x hx']
    exact hs x hx
  have key := segment_to_point hh hε (by positivity : 0 < 340 * A) hd hbd hseg
  rwa [hnorm b (mem_ball_self hR)] at key

lemma small_eventually {C : ℝ} (hC : 0 ≤ C) (K : ℕ) :
    ∀ᶠ k : ℕ in atTop,
      ((1 / 10 : ℝ) ^ (2 ^ (k - K))) ^ (1 / 3 : ℝ) * (C * 16 ^ k) ^ (2 / 3 : ℝ) < 1 / 1000000 := by
  have hq : Tendsto (fun n : ℕ => (n : ℝ) ^ 8 * (1 / 10 : ℝ) ^ n) atTop (𝓝 0) :=
    tendsto_pow_const_mul_const_pow_of_abs_lt_one 8 (by norm_num [abs_of_pos])
  have hexp : Tendsto (fun k : ℕ => 2 ^ (k - K)) atTop atTop :=
    (tendsto_pow_atTop_atTop_of_one_lt (by norm_num : (1 : ℕ) < 2)).comp (tendsto_sub_atTop_nat K)
  have h1 := (hq.comp hexp).const_mul (C ^ 2 * 256 ^ K)
  rw [mul_zero] at h1
  have h2 := h1.eventually (gt_mem_nhds (by norm_num : (0 : ℝ) < (1 / 1000000) ^ 3))
  filter_upwards [h2, eventually_ge_atTop K] with k hk hkK
  set x : ℝ := (1 / 10 : ℝ) ^ (2 ^ (k - K)) with hx
  have hx0 : 0 ≤ x := by positivity
  have hy0 : 0 ≤ C * 16 ^ k := by positivity
  have hsq : (C * 16 ^ k) ^ 2 = C ^ 2 * 256 ^ K * ((2 ^ (k - K) : ℕ) : ℝ) ^ 8 := by
    obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le hkK
    have e : K + j - K = j := by omega
    rw [e]
    push_cast
    rw [mul_pow, ← pow_mul, ← pow_mul, show (16 : ℝ) = 2 ^ 4 by norm_num,
      show (256 : ℝ) = 2 ^ 8 by norm_num, ← pow_mul, ← pow_mul, mul_assoc, ← pow_add]
    congr 2
    ring
  have hlt : x * (C * 16 ^ k) ^ 2 < (1 / 1000000) ^ 3 := by
    rw [hsq]
    calc x * (C ^ 2 * 256 ^ K * ((2 ^ (k - K) : ℕ) : ℝ) ^ 8)
        = C ^ 2 * 256 ^ K * (((2 ^ (k - K) : ℕ) : ℝ) ^ 8 * x) := by ring
      _ < _ := hk
  have hroot : x ^ (1 / 3 : ℝ) * (C * 16 ^ k) ^ (2 / 3 : ℝ) = (x * (C * 16 ^ k) ^ 2) ^ (1 / 3 : ℝ) := by
    have hy : ((C * 16 ^ k) ^ 2 : ℝ) ^ (1 / 3 : ℝ) = (C * 16 ^ k) ^ (2 / 3 : ℝ) := by
      rw [show ((C * 16 ^ k) ^ 2 : ℝ) = (C * 16 ^ k) ^ ((2 : ℕ) : ℝ) from
        (Real.rpow_natCast _ 2).symm, ← Real.rpow_mul hy0]
      norm_num
    rw [Real.mul_rpow hx0 (by positivity), hy]
  rw [hroot]
  calc (x * (C * 16 ^ k) ^ 2) ^ (1 / 3 : ℝ) < ((1 / 1000000 : ℝ) ^ 3) ^ (1 / 3 : ℝ) :=
        Real.rpow_lt_rpow (by positivity) hlt (by norm_num)
    _ = 1 / 1000000 := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul (by norm_num)]
        norm_num

lemma passing_of_left (hN : 2 ≤ N₀) {b : ℝ} (hb : 0 < b) (hl : Ico 0 b ⊆ passing N₀)
    (hp : NoPinch N₀ b) : b ∈ passing N₀ := by
  obtain ⟨r, hr, hf⟩ := hp
  let h : ℝ := min (r / 10) (b / 4)
  have h0 : 0 < h := lt_min (by positivity) (by positivity)
  have hr10 : 10 * h ≤ r := by
    have := min_le_left (r / 10) (b / 4)
    change 10 * min (r / 10) (b / 4) ≤ r
    linarith
  have hb4 : 4 * h ≤ b := by
    have := min_le_right (r / 10) (b / 4)
    change 4 * min (r / 10) (b / 4) ≤ b
    linarith
  obtain ⟨K, hK⟩ := uniform_decay hN (isCompact_Icc : IsCompact (Icc (b - 3 * h) (b - h)))
    (fun x hx => hl ⟨by linarith [hx.1], by linarith [hx.2]⟩)
  have hC : (0 : ℝ) ≤ 340 * (12 * ((4 * N₀ : ℕ) : ℝ) ^ 4 * (|b| + 10 * h)) := by positivity
  obtain ⟨k, hz, hlt, hkK⟩ :=
    (hf.and_eventually ((small_eventually hC K).and (eventually_ge_atTop K))).exists
  refine ⟨k, lt_of_le_of_lt (step (size_ge hN k) h0
    (by positivity : (0 : ℝ) < (1 / 10 : ℝ) ^ (2 ^ (k - K)))
    (fun z hz' => (hz z (ball_subset_ball hr10 hz')).1)
    (fun z hz' => (hz z (ball_subset_ball hr10 hz')).2) (fun x hx => ?_)) ?_⟩
  · have e := hK k hkK x hx
    have p := cube_nonneg (Grand.boites x) (wilson_pos x) (size_ge hN k)
    have e' : 100000 * cube (Grand.boite x) (2 ^ k * N₀) ≤ (1 / 10 : ℝ) ^ (2 ^ (k - K)) := e
    linarith
  · have e : (340 * (12 * ((4 * (2 ^ k * N₀) : ℕ) : ℝ) ^ 4 * (|b| + 10 * h)) : ℝ) =
        340 * (12 * ((4 * N₀ : ℕ) : ℝ) ^ 4 * (|b| + 10 * h)) * 16 ^ k := by
      push_cast
      rw [show (16 : ℝ) = 2 ^ 4 by norm_num, ← pow_mul]
      ring
    rw [e]
    exact hlt

theorem passing_of_no_pinching (hN : 2 ≤ N₀) {B : ℝ} (h : ∀ b ∈ Icc 0 B, NoPinch N₀ b) :
    Icc 0 B ⊆ passing N₀ := by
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
  refine hbS.2 (passing_of_left hN hb0 (fun y hy => ?_) (h b hbS.1))
  by_contra hyp
  exact absurd (hmin ⟨⟨hy.1, hy.2.le.trans hbS.1.2⟩, hyp⟩) (not_le.mpr hy.2)

/-- **No pinching, no loss of the gap.** If no coupling of [0,B] is pinched along the
dyadic cubes, then one box size passes the one-box test on the whole interval, and the
transfer gap conclusion holds there with one lower bound. -/
theorem uniform_gap_of_no_pinching (hN : 2 ≤ N₀) {B : ℝ} (h : ∀ b ∈ Icc 0 B, NoPinch N₀ b) :
    ∃ n : ℕ, 0 < n ∧ 4 ∣ n ∧ ∀ β ∈ Icc 0 B, Wide β n ∧ GapConclusion β n := by
  obtain ⟨K, hK⟩ := uniform_decay hN isCompact_Icc (passing_of_no_pinching hN h)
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

#print axioms uniform_gap_of_no_pinching
end YM.Zeros
