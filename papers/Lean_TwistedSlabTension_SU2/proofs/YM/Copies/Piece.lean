import YM.Copies.BoitesTordues
import YM.Copies.Arrivee
import YM.Copies.Course
import YM.Copies.Moteur

/-!
# NEW FILE. The gap in the twisted box, uniform in the lattice spacing, from the one hypothesis `Arrival K`

`piece_tordue` : let `Arrival K` hold (one finite integral at one scale, `Arrivee.lean`), and let `x, g` satisfy the three
numerical conditions of the tripling test. Then for every large `βb` there are a number `b` (between `100 (log βb)²` and a
power of `log βb`), odd numbers `1 = D 0 < D 1 < …` and bare couplings `β 0 = βb, β 1, …` with `β J / log (D J) → 11/(3π²)`
such that for EVERY `J` and every even `M ≥ 9 N`, `N = b D J`: the SU(2) theory at the coupling `β J` on the section
`N × N × M`, with one unit of flux through the short plane, has the gap `g / N` on the states without electric flux
along the side `M`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology

/-- The density at level 0 of a selected history is of the class `LevelZero`. -/
theorem levelZero_of_selected {x : ℝ} {H : History (groupe Om)} (h : H.Selected) (hbar : H.levels.clock.bar = x) (N p : ℕ) :
    LevelZero (H.levels.clock.stage (H.levels.clock.J 0)) (H.levels.clock.theta (H.levels.clock.J 0)) x (H.rep N p 0) := by
  have hR := h.represents N p 0 (Nat.zero_le N)
  have hhat : H.levels.clock.hatBeta 0 = x := by
    unfold Calendar.hatBeta; rw [Schedule.scale_zero, mul_zero, add_zero, hbar]
  have hmon : H.levels.clock.monitor 0 = mon x := by unfold Calendar.monitor mon; rw [hhat]
  have hc : H.levels.clock.hatCoupling 0 = (Real.sqrt x)⁻¹ := by unfold Calendar.hatCoupling; rw [hhat]
  refine ⟨(h.reaches N p).trans hbar, hR.clip, ?_, ?_, ?_, ?_, ?_, ?_, eval_nonneg H h N p 0 (Nat.zero_le N)⟩
  · rw [hR.vac]; rfl
  · rw [hR.vac]; rfl
  · rw [hR.vac]; rfl
  · rw [hR.vac]; change Nat.ceil ((Real.log (H.levels.clock.hatBeta 0))^2) = _; rw [hhat]
  · rw [hR.vac]; change H.levels.clock.hatCoupling 0 * H.levels.clock.monitor 0 = _; rw [hc, hmon]
  · have hg := hR.good
    unfold Calendar.loopCap Calendar.allowance Calendar.forcedAllowance at hg
    rw [hmon, hc] at hg; exact hg

/-- Convexity: two cubes. -/
lemma cube_add {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) :
    (a + b)^3 ≤ (1 + 1/10^5)^2 * a^3 + (1 + 10^5)^2 * b^3 := by
  have h1 : 3*a^2*b ≤ 2/10^5 * a^3 + (10^5)^2 * b^3 := by
    -- weighted mean inequality with `u = a / 10^(5/3)`; written with a square
    have h : 0 ≤ (a - 10^5*b)^2 * (2*a + 10^5*b) := by positivity
    nlinarith
  have h2 : 3*a*b^2 ≤ 1/10^10 * a^3 + 2*10^5 * b^3 := by
    have h : 0 ≤ (a - 10^5*b)^2 * (a + 2*10^5*b) := by positivity
    nlinarith
  nlinarith

/-- From the sector probabilities to the number of the test. -/
lemma test_number {κ w δ P₁ P₂ P₃ Z a b K x : ℝ} (hκ : 0 < κ) (hw : 0 < w) (hK0 : 0 ≤ K) (hK5 : K ≤ 5) (hZ : 0 < Z) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hδ : δ ≤ 1/10^15 * w) (e1 : P₁ = κ * Z) (e2 : P₂ = κ * a^3) (e3 : P₃ = κ * b^3)
    (h1 : w - δ ≤ P₁) (h2 : P₂ ≤ K * w + δ) (h3 : P₃ ≤ 1/10^15 * w + δ) (hx : K + 1/5000 ≤ 4 * (1 + 3*x)) :
    (a + b)^3 ≤ 4 * (1 + 3*x) * Z := by
  have hw1 : w ≤ (1 + 2/10^15) * (κ * Z) := by
    rw [← e1]; nlinarith
  have hZ0 : 0 < κ * Z := mul_pos hκ hZ
  have a3 : κ * a^3 ≤ κ * ((K + 1/10^13) * Z) := by
    rw [← e2]
    calc P₂ ≤ (K + 1/10^15) * w := by linarith
      _ ≤ (K + 1/10^15) * ((1 + 2/10^15) * (κ * Z)) := mul_le_mul_of_nonneg_left hw1 (by positivity)
      _ ≤ (K + 1/10^13) * (κ * Z) := by
        have : (K + 1/10^15) * (1 + 2/10^15) ≤ K + 1/10^13 := by nlinarith
        nlinarith
      _ = _ := by ring
  have b3 : κ * b^3 ≤ κ * (3/10^15 * Z) := by
    rw [← e3]
    calc P₃ ≤ 2/10^15 * w := by linarith
      _ ≤ 2/10^15 * ((1 + 2/10^15) * (κ * Z)) := mul_le_mul_of_nonneg_left hw1 (by norm_num)
      _ ≤ 3/10^15 * (κ * Z) := by nlinarith
      _ = _ := by ring
  have a4 := le_of_mul_le_mul_left a3 hκ
  have b4 := le_of_mul_le_mul_left b3 hκ
  calc (a+b)^3 ≤ (1 + 1/10^5)^2 * a^3 + (1 + 10^5)^2 * b^3 := cube_add ha hb
    _ ≤ (1 + 1/10^5)^2 * ((K + 1/10^13) * Z) + (1 + 10^5)^2 * (3/10^15 * Z) := by gcongr
    _ ≤ (K + 1/5000) * Z := by nlinarith
    _ ≤ _ := mul_le_mul_of_nonneg_right hx hZ.le

/-- The error of the renormalization is negligible against the smallest mass. -/
lemma small_error (M C : ℝ) (A : ℕ) (hM : 0 < M) (hC : 0 < C) : ∃ x₃ : ℝ, 1 ≤ x₃ ∧ ∀ x : ℝ, x₃ ≤ x → ∀ q : ℝ, 0 ≤ q → q ≤ C * (Real.log x)^A →
    M * q^4 * Real.exp (-x/2) * (1/3)^0 ≤ 1/10^15 * Real.exp (-x/4) := by
  have h1 := Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero (4*A)
  have h2 : Tendsto (fun x : ℝ => x/4) atTop atTop := tendsto_id.atTop_div_const (by norm_num)
  have h3 := (h1.comp h2).const_mul (M * C^4 * 4^(4*A))
  rw [mul_zero] at h3
  have h4 := h3.eventually (gt_mem_nhds (show (0:ℝ) < 1/10^15 by norm_num))
  obtain ⟨x₀,hx₀⟩ := Filter.eventually_atTop.mp h4
  refine ⟨max x₀ 1, le_max_right _ _, fun x hx q hq hqC => ?_⟩
  have hx1 : 1 ≤ x := (le_max_right _ _).trans hx
  have h5 := hx₀ x ((le_max_left _ _).trans hx)
  simp only [Function.comp_apply] at h5
  have hl0 : 0 ≤ Real.log x := Real.log_nonneg hx1
  have hl : Real.log x ≤ x := (Real.log_le_sub_one_of_pos (by linarith)).trans (by linarith)
  have hq2 : q ≤ C * x^A := hqC.trans (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hl0 hl A) hC.le)
  have hq4 : q^4 ≤ C^4 * x^(4*A) := by
    calc q^4 ≤ (C * x^A)^4 := pow_le_pow_left₀ hq hq2 4
      _ = _ := by rw [mul_pow, ← pow_mul, mul_comm A 4]
  have he : Real.exp (-x/2) = Real.exp (-(x/4)) * Real.exp (-x/4) := by rw [← Real.exp_add]; congr 1; ring
  have h6 : M * C^4 * 4^(4*A) * ((x/4)^(4*A) * Real.exp (-(x/4))) = M * (C^4 * x^(4*A)) * Real.exp (-(x/4)) := by
    rw [div_pow]; field_simp
  rw [h6] at h5
  calc M * q^4 * Real.exp (-x/2) * (1/3)^0 = (M * q^4 * Real.exp (-(x/4))) * Real.exp (-x/4) := by rw [he]; ring
    _ ≤ (M * (C^4 * x^(4*A)) * Real.exp (-(x/4))) * Real.exp (-x/4) := by gcongr
    _ ≤ 1/10^15 * Real.exp (-x/4) := mul_le_mul_of_nonneg_right h5.le (Real.exp_pos _).le

lemma card_Om_nat : Fintype.card Om = 81 := by simp only [Fintype.card_prod, ZMod.card]

lemma communT_pos (n : Side) (hn : 2 ≤ n.val) (β : ℝ) : 0 < communT n β := by
  have h1 : 0 < orbits Om n := by
    unfold orbits
    refine Finset.card_pos.mpr ⟨fun e => cls Om (seam n (0 : Axis → Fin3 Om) e), ?_⟩
    have h := seam_flats (n := n) (0 : Axis → Fin3 Om) hn
    have h1 : (fun i => cls Om ((0 : Axis → Fin3 Om) i)) = 1 := funext fun i => cls_zero Om
    rw [h1] at h
    simpa using h
  have h2 : 0 < massK Om := by
    unfold massK
    refine ENNReal.toNNReal_pos ?_ (measure_ne_top _ _)
    exact ((open_K Om).measure_pos (groupe Om).probHaar ⟨1, (K Om).one_mem⟩).ne'
  unfold communT
  have h3 : (0:ℝ) < orbits Om n := by exact_mod_cast h1
  have h4 : (0:ℝ) < massK Om := by exact_mod_cast h2
  exact div_pos (mul_pos h3 (pow_pos h4 _)) (partition_pos β)

/-- **The gap in the twisted box, uniform in the lattice spacing.** The only hypothesis is `Arrival K`. -/
theorem piece_tordue {K x g : ℝ} (hK0 : 0 ≤ K) (hK5 : K ≤ 5) (hxK : K + 1/5000 ≤ 4 * (1 + 3*x)) (hx : x ≤ 1/20)
    (hg : Real.sqrt 27 * (1+x)^12 * x ≤ Real.exp (-(3*g))) (h7 : Arrival K) :
    ∃ (C β₁ : ℝ) (A : ℕ), 0 < C ∧ ∀ βb : ℝ, β₁ ≤ βb → ∃ (b : ℕ) (D : ℕ → ℕ) (β : ℕ → ℝ),
      4 ∣ b ∧ 100 * (Real.log βb)^2 ≤ (b:ℝ) ∧ (b:ℝ) ≤ C * (Real.log βb)^A ∧
      D 0 = 1 ∧ StrictMono D ∧ (∀ J, Odd (D J)) ∧ β 0 = βb ∧
      Tendsto (fun J => β J / Real.log (D J)) atTop (𝓝 (11 / (3 * Real.pi^2))) ∧
      ∀ J M : ℕ, Even M → 9 * (b * D J) ≤ M → GapAt (β J) (b * D J) M (g / (b * D J : ℕ)) := by
  obtain ⟨s,T,θ,C,x₁,A,-,hC,hE⟩ := YM.PhysicalNext.Repeat.Legato.smallTorus (groupe_simple Om) one_pos
  -- the exponent of level 0 is admissible
  obtain ⟨H₀,-,-,-,-,-,hJ₀,-,hθ₀⟩ := hE x₁ le_rfl
  have hrange := H₀.levels.fits.thetaRange 0
  have hJ4 := H₀.levels.clock.adm 0
  rw [hθ₀, hJ₀] at hrange
  have hθ1 : θ.theta s.first ≤ 1/4 := by
    refine hrange.2.trans ?_
    rw [one_div]; rw [hJ₀] at hJ4
    exact inv_anti₀ (by norm_num) (by exact_mod_cast hJ4)
  obtain ⟨x₂,h7'⟩ := h7 (s.profile s.first) (θ.theta s.first) C A hrange.1 hθ1
  obtain ⟨M₀,hM₀,hu⟩ := copies_uniform Om (by rw [card_Om_nat]; norm_num)
  obtain ⟨x₃,hx₃,herr⟩ := small_error M₀ C A hM₀ hC
  refine ⟨C * 2^A, max 81 (max x₁ (max x₂ x₃)), A, by positivity, fun βb hβb => ?_⟩
  have hb81 : 81 ≤ βb := (le_max_left _ _).trans hβb
  have hbig : βb ≤ 81 * βb := by linarith
  have hx1 : x₁ ≤ 81 * βb := ((le_max_left _ _).trans ((le_max_right _ _).trans hβb)).trans hbig
  have hx2 : x₂ ≤ 81 * βb := ((le_max_left _ _).trans ((le_max_right _ _).trans ((le_max_right _ _).trans hβb))).trans hbig
  have hx3 : x₃ ≤ 81 * βb := ((le_max_right _ _).trans ((le_max_right _ _).trans ((le_max_right _ _).trans hβb))).trans hbig
  obtain ⟨H,hsel,hbar,hpen,hlow,hup,hJ0,hst,hth⟩ := hE (81 * βb) hx1
  have hlog1 : 1 ≤ Real.log βb := by
    rw [show (1:ℝ) = Real.log (Real.exp 1) from (Real.log_exp 1).symm]
    exact Real.log_le_log (Real.exp_pos _) (by linarith [Real.exp_one_lt_d9])
  have hlogmono : Real.log βb ≤ Real.log (81 * βb) := Real.log_le_log (by linarith) hbig
  have hlog2 : Real.log (81 * βb) ≤ 2 * Real.log βb := by
    rw [Real.log_mul (by norm_num) (by linarith)]
    have := Real.log_le_log (by norm_num) hb81
    linarith
  have hside (J : ℕ) : (H.S.side J 0).val = (H.S.period 0).val * (H.S.denominator J).val := PNat.mul_coe _ _
  refine ⟨(H.S.period 0).val, fun J => (H.S.denominator J).val, fun J => H.β J 0 J / 81, H.S.period_four 0, ?_, ?_, rfl,
    H.S.den_strict, H.S.den_odd, ?_, ?_, fun J M hMe hM => ?_⟩
  · exact (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by linarith) hlogmono 2) (by norm_num)).trans hlow
  · calc ((H.S.period 0).val : ℝ) ≤ C * (Real.log (81 * βb))^A := hup
      _ ≤ C * (2 * Real.log βb)^A := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by linarith) hlog2 A) hC.le
      _ = _ := by rw [mul_pow]; ring
  · change H.β 0 0 0 / 81 = βb
    rw [hsel.reaches 0 0, hbar]; field_simp
  · have h := coupling_law hsel 0
    rw [card_Om_nat] at h; exact_mod_cast h
  · -- the test at the finest level
    let n : Side := H.S.side J 0
    have hn4 : 4 ∣ n.val := H.S.side_four J 0
    have hn : 2 ≤ n.val := le_trans (by norm_num) (Nat.le_of_dvd n.property hn4)
    let βc := H.β J 0 J
    let κ := communT n βc
    have hκ : 0 < κ := communT_pos n hn βc
    let R := H.rep J 0 0
    have hR : LevelZero (s.profile s.first) (θ.theta s.first) (81 * βb) R := by
      have h := levelZero_of_selected hsel hbar J 0
      rw [hst, hth, hJ0] at h; exact h
    have hside0 : (H.S.side 0 0).val = (H.S.period 0).val := by rw [hside]; exact mul_one _
    obtain ⟨m1,m2,m3⟩ := h7' (81 * βb) hx2 (H.S.side 0 0) (H.S.side_four 0 0) (by rw [hside0]; exact hlow) (by rw [hside0]; exact hup) R hR
    let Zp := partition (groupe Om) n βc
    have hZp : 0 < Zp := partition_pos βc
    have htot : ∫ U, R.eval U ∂prior (groupe Om) (H.S.side 0 0) = Zp := H.partition_eq hsel J 0 0 (Nat.zero_le J)
    rw [htot] at m1
    let w := massOf R hol₁ / Zp
    have hw0 : Real.exp (-(81 * βb)/4) ≤ w := (le_div_iff₀ hZp).mpr m1
    have hw : 0 < w := (Real.exp_pos _).trans_le hw0
    let δ := M₀ * ((H.S.period 0).val : ℝ)^4 * Real.exp (-(81 * βb)/2) * (1/3)^0
    have hδ : δ ≤ 1/10^15 * w :=
      (herr (81 * βb) hx3 _ (Nat.cast_nonneg _) hup).trans (mul_le_mul_of_nonneg_left hw0 (by norm_num))
    have hclose (h : Axis → Fin3 Om) : |(law (groupe Om) n βc).real (Sector n h) - massOf R h / Zp| ≤ δ := by
      have := hu H hsel (by rw [hbar]; linarith) hpen J 0 0 (Nat.zero_le J) {fun i => cls Om (h i)}
      rw [hbar] at this; exact this
    -- the three probabilities
    let N := n.val
    let Z₁ := boxZ (βc/81) N false (9*N) (9*N)
    let a := boxZ (βc/81) N false (9*N) (3*N)
    let c := boxZ (βc/81) N true (9*N) (3*N)
    have hN : 0 < N := n.property
    have e1 : (law (groupe Om) n βc).real (Sector n hol₁) = κ * Z₁ := by
      rw [holo_one, prob_box feuille9 n hn false βc]; simp only [Fintype.card_unit, pow_one]; rfl
    have e2 : (law (groupe Om) n βc).real (Sector n hol₂) = κ * a^3 := by
      rw [holo_two, prob_box feuille3 n hn false βc]; simp only [Fintype.card_fin]; rfl
    have e3 : (law (groupe Om) n βc).real (Sector n hol₃) = κ * c^3 := by
      rw [holo_three, prob_box feuille3 n hn true βc]; simp only [Fintype.card_fin]; rfl
    have hZ₁ : 0 < Z₁ := boxZ_pos _ hN (by omega) (by omega) _
    have ha : 0 < a := boxZ_pos _ hN (by omega) (by omega) _
    have hc : 0 < c := boxZ_pos _ hN (by omega) (by omega) _
    have q1 := (abs_le.mp (hclose hol₁)).1
    have q2 := (abs_le.mp (hclose hol₂)).2
    have q3 := (abs_le.mp (hclose hol₃)).2
    have r2 : massOf R hol₂ / Zp ≤ K * w := by
      rw [← mul_div_assoc]; exact div_le_div_of_nonneg_right m2 hZp.le
    have r3 : massOf R hol₃ / Zp ≤ 1/10^15 * w := by
      rw [← mul_div_assoc]; exact div_le_div_of_nonneg_right m3 hZp.le
    have hnum := test_number hκ hw hK0 hK5 hZ₁ ha.le hc.le hδ e1 e2 e3 (by linarith) (by linarith) (by linarith) hxK
    have htest : Yf (βc/81) N (3*N) (3*(3*N)) ^ 3 ≤ (1 + 3*x) * Yf (βc/81) N (3*(3*N)) (3*(3*N)) := by
      have h9 : 3*(3*N) = 9*N := by ring
      have hY1 : Yf (βc/81) N (3*N) (9*N) = (a + c)/2 := by
        have y1 := boxZ_symm (βc/81) hN (show 0 < 3*N by omega) (show 0 < 9*N by omega) false
        have y2 := boxZ_symm (βc/81) hN (show 0 < 3*N by omega) (show 0 < 9*N by omega) true
        unfold Yf; rw [y1, y2]
      have hY2 : Z₁/2 ≤ Yf (βc/81) N (9*N) (9*N) := by
        have := boxZ_pos (βc/81) hN (show 0 < 9*N by omega) (show 0 < 9*N by omega) true
        unfold Yf; linarith
      rw [h9, hY1]
      have h13 : 0 ≤ 1 + 3*x := by linarith
      calc ((a+c)/2)^3 = (a+c)^3/8 := by ring
        _ ≤ (4 * (1 + 3*x) * Z₁)/8 := by linarith
        _ = (1 + 3*x) * (Z₁/2) := by ring
        _ ≤ _ := mul_le_mul_of_nonneg_left hY2 h13
    have hNr : (0:ℝ) < N := by exact_mod_cast hN
    have hne : Even (3*N) := by obtain ⟨u,hu⟩ := hn4; exact ⟨6*u, by change 3 * n.val = _; rw [hu]; ring⟩
    have hgg : Real.sqrt 27 * (1+x)^12 * x ≤ Real.exp (-((g/(N:ℝ)) * ((3*N : ℕ):ℝ))) := by
      have : (g/(N:ℝ)) * ((3*N : ℕ):ℝ) = 3*g := by push_cast; field_simp
      rw [this]; exact hg
    have hMN : 3*(3*N) ≤ M := by
      have : N = (H.S.period 0).val * (H.S.denominator J).val := hside J
      rw [this]; linarith
    have hgap := gap_of_test (βc/81) hN (show 0 < 3*N by omega) hne hx htest hgg hMN hMe
    have hNeq : N = (H.S.period 0).val * (H.S.denominator J).val := hside J
    rw [hNeq] at hgap; exact hgap
end YM.Copies
