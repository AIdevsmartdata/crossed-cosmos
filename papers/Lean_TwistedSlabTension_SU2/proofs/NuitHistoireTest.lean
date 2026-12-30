import NuitHistoireChoix
import NuitHistoireSpectre
import NuitHistoireDepliage
import YM.Copies.Arrivee

/-!
The three even tests on the same history at every cutoff. The old
arrival bound uses the two large shapes only. The remaining estimate
compares the mass over the 81 disjoint sheets to the long square.
The original penalty-one estimate is replaced by the two-term budget
for penalty 401 from GasReturn.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire
open Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
open Legato TwistedSlab
set_option maxRecDepth 8192
set_option maxHeartbeats 4200000

def CoarseSquare (st : Stage) (θ C : ℝ) (A : ℕ) : Prop :=
  ∃ K : ℝ, 0 < K ∧ ∀ᶠ x in atTop, ∀ b : Side, 4 ∣ b.val →
    100 * (Real.log x)^2 ≤ (b.val:ℝ) → (b.val:ℝ) ≤ C * (Real.log x)^A →
    ∀ R : Rep G81 b, LevelZero st θ x R →
      massOf R (YM.Copies.Carre.holo false) ≤ K * massOf R hol₁

lemma square_number {p P w K δ : ℝ} (hw : 0 < w) (hK : 0 < K)
    (hδ : δ ≤ 1 / 10^15 * w) (hp : w - δ ≤ p) (hP : P ≤ K*w + δ) :
    P ≤ (2*K+1)*p := by
  have h1 : w ≤ 2*p := by linarith
  linarith only [hδ,hp,hP,hw,mul_le_mul_of_nonneg_left h1 hK.le]

lemma closeZero {M : ℝ} (hm : 0 < M) (budget : gasBudget81 M)
    {H : History G81} (sel : H.Selected) (bar : 1 ≤ H.levels.clock.bar)
    (pen : H.levels.clock.kernel.penalty = 401) (j : ℕ) (u : Axis → Fin3 Om) :
    |(law G81 (H.S.side j 0) (H.β j 0 j)).real (Sector (H.S.side j 0) u) -
      massOf (H.rep j 0 0) u / gasZ81 H j| ≤
      (14*M) * ((H.S.period 0).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2) * (1/3)^0 := by
  refine ((two_ends H sel (detects Om) (fibers Om) {fun i => cls Om (u i)}
    j 0 0 (Nat.zero_le _)).trans (budget H sel bar pen j 0 (Nat.zero_le _))).trans ?_
  unfold gasLeak81
  have h1 : (1/3:ℝ)^j ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  have he : Real.exp (-401 * H.levels.clock.bar/2) ≤ Real.exp (-H.levels.clock.bar/2) :=
    Real.exp_monotone (by linarith)
  simp only [pow_zero,mul_one]
  have hv : 0 ≤ M * ((H.S.period 0).val:ℝ)^4 := by positivity
  linarith only [mul_le_mul_of_nonneg_left he hv,
    mul_le_mul_of_nonneg_left h1 (mul_nonneg hv (Real.exp_pos (-H.levels.clock.bar/2)).le)]

variable {s : Sheet G81} {D : Rolls s} {θ : Protection D}

lemma theta_range {x : ℝ} {b ℓ : ℕ} {H : History G81} (g : GasWaitResult θ x b ℓ H) :
    0 < θ.theta s.first ∧ θ.theta s.first ≤ 1/4 := by
  have hrange := H.levels.fits.thetaRange 0
  have hJ4 := H.levels.clock.adm 0
  rw [g.theta, g.first] at hrange
  rw [g.first] at hJ4
  refine ⟨hrange.1, hrange.2.trans ?_⟩
  rw [one_div]
  exact inv_anti₀ (by norm_num) (by exact_mod_cast hJ4)

def UniformSeed (s : Sheet G81) (D : Rolls s) (θ : Protection D) (C : ℝ) (k : ℕ) : Prop :=
  ∃ K : ℝ, 0 ≤ K ∧ ∀ᶠ x : ℝ in atTop,
    ∀ b h : ℕ, 100*(Real.log x)^2 ≤ (b:ℝ) → (b:ℝ) ≤ C*(Real.log x)^k →
      ∀ H : History G81, GasWaitResult θ x b (h+1) H →
        ∀ j (S : Tension.Sectors), WilsonTraces (b * (H.S.denominator j).val) (H.β j 0 j / 81) S →
          Seed S (b * (H.S.denominator j).val) K

theorem seedOfCoarse (arrival : Arrival 4.59) (s : Sheet G81) (D : Rolls s) (θ : Protection D) (C : ℝ) (k : ℕ)
    (hC : 0 < C)
    (square : 0 < θ.theta s.first → θ.theta s.first ≤ 1/4 →
      CoarseSquare (s.profile s.first) (θ.theta s.first) C k) : UniformSeed s D θ C k := by
  by_cases hr : 0 < θ.theta s.first ∧ θ.theta s.first ≤ 1/4
  swap
  · exact ⟨0, le_rfl, Eventually.of_forall fun _ _ _ _ _ _ g => (hr (theta_range g)).elim⟩
  obtain ⟨K,hK,hsq⟩ := square hr.1 hr.2
  obtain ⟨x₂,h7⟩ := arrival (s.profile s.first) (θ.theta s.first) C k hr.1 hr.2
  obtain ⟨M,hm,hbud⟩ := gasBudget81_exists
  obtain ⟨x₃,hx₃,herr⟩ := small_error (14*M) C k (by positivity) hC
  refine ⟨Real.exp (Real.log ((2*K+1)*2)), (Real.exp_pos _).le, ?_⟩
  filter_upwards [hsq, eventually_ge_atTop x₂,eventually_ge_atTop x₃] with x hs hx₂ hx
  intro b h lo hi H g j S tr
  let n := H.S.side j 0
  let β := H.β j 0 j
  have hn : 2 ≤ n.val := le_trans (by norm_num : 2 ≤ 4) (Nat.le_of_dvd n.property (H.S.side_four j 0))
  have side : n.val = b * (H.S.denominator j).val := by
    rw [← g.period]
    exact PNat.mul_coe _ _
  rw [← side] at tr ⊢
  let R := H.rep j 0 0
  have hR : LevelZero (s.profile s.first) (θ.theta s.first) x R := by
    have hu := levelZero_of_selected g.selected g.bar j 0
    rw [g.stage,g.theta,g.first] at hu
    exact hu
  have side0 : (H.S.side 0 0).val = b := by
    have hu : (H.S.side 0 0).val = (H.S.period 0).val * (H.S.denominator 0).val :=
      PNat.mul_coe _ _
    rw [hu,g.period]
    exact mul_one _
  have blo : 100*(Real.log x)^2 ≤ ((H.S.side 0 0).val:ℝ) := by rw [side0]; exact lo
  have bhi : ((H.S.side 0 0).val:ℝ) ≤ C*(Real.log x)^k := by rw [side0]; exact hi
  obtain ⟨m1,m2,m3⟩ := h7 x hx₂ _ (H.S.side_four 0 0) blo bhi R hR
  have m0 := hs _ (H.S.side_four 0 0) blo bhi R hR
  let Z := gasZ81 H j
  have hz : 0 < Z := partition_pos β
  have htot : ∫ U, R.eval U ∂prior G81 (H.S.side 0 0) = Z :=
    H.partition_eq g.selected j 0 0 (Nat.zero_le j)
  rw [htot] at m1
  let w := massOf R hol₁ / Z
  have hw0 : Real.exp (-x/4) ≤ w := (le_div_iff₀ hz).mpr m1
  have hw := (Real.exp_pos _).trans_le hw0
  let δ := (14*M) * ((b:ℝ)^4) * Real.exp (-x/2) * (1/3)^0
  have hδ : δ ≤ 1 / 10^15 * w := (herr x hx _ (Nat.cast_nonneg _) hi).trans
    (mul_le_mul_of_nonneg_left hw0 (by norm_num))
  have close (u : Axis → Fin3 Om) : |(law G81 n β).real (Sector n u) - massOf R u / Z| ≤ δ := by
    have hu := closeZero hm hbud g.selected (by rw [g.bar]; exact hx₃.trans hx) g.penalty j u
    rw [g.period, g.bar] at hu
    exact hu
  let κ := communT n β
  have hκ : 0 < κ := communT_pos n hn β
  let N := n.val
  let Z₁ := boxZ (β/81) N false (9*N) (9*N)
  let a := boxZ (β/81) N false (9*N) (3*N)
  let c := boxZ (β/81) N true (9*N) (3*N)
  have hN : 0 < N := n.property
  have e1 : (law G81 n β).real (Sector n hol₁) = κ * Z₁ := by
    rw [holo_one, prob_box feuille9 n hn false β]; simp only [Fintype.card_unit, pow_one]; rfl
  have e2 : (law G81 n β).real (Sector n hol₂) = κ * a^3 := by
    rw [holo_two, prob_box feuille3 n hn false β]; simp only [Fintype.card_fin]; rfl
  have e3 : (law G81 n β).real (Sector n hol₃) = κ * c^3 := by
    rw [holo_three, prob_box feuille3 n hn true β]; simp only [Fintype.card_fin]; rfl
  have wp : w - δ ≤ (law G81 n β).real (Sector n hol₁) := by
    have hu := (abs_le.mp (close hol₁)).1
    change -δ ≤ _ - w at hu
    linarith
  have upper (u : Axis → Fin3 Om) {L : ℝ} (hu : massOf R u ≤ L * massOf R hol₁) :
      (law G81 n β).real (Sector n u) ≤ L*w+δ := by
    have hh : massOf R u / Z ≤ L*w := by
      rw [← mul_div_assoc]; exact div_le_div_of_nonneg_right hu hz.le
    linarith only [hh,(abs_le.mp (close u)).2]
  have hsquare := square_number hw hK hδ wp (upper _ m0)
  rw [YM.Copies.Carre.prob_box n hn false β, card_Om_nat, e1] at hsquare
  have hu : boxZ (β/81) N false N N ^ 81 ≤ (2*K+1) * Z₁ := by
    apply le_of_mul_le_mul_left _ hκ
    rw [mul_left_comm κ]
    exact hsquare
  refine seed_of_square hN tr (by positivity : 0 < 2*K+1) hu ?_
  have hZ₁ : 0 < Z₁ := boxZ_pos _ hN (by omega) (by omega) _
  have ha : 0 < a := boxZ_pos _ hN (by omega) (by omega) _
  have hc : 0 < c := boxZ_pos _ hN (by omega) (by omega) _
  have hnum := test_number (x := 1/20) hκ hw (by norm_num : (0:ℝ) ≤ 4.59)
    (by norm_num) hZ₁ ha.le hc.le hδ e1 e2 e3 wp (upper _ m2) (upper _ m3) (by norm_num)
  have hy : Yf (β/81) N (3*N) (9*N) = (a+c)/2 := by
    unfold Yf
    rw [boxZ_symm _ hN (by omega : 0 < 3*N) (by omega : 0 < 9*N) false,
        boxZ_symm _ hN (by omega : 0 < 3*N) (by omega : 0 < 9*N) true]
  have hy' : Z₁/2 ≤ Yf (β/81) N (9*N) (9*N) := by
    have ht := boxZ_pos (β/81) hN (by omega : 0 < 9*N) (by omega : 0 < 9*N) true
    unfold Yf Z₁
    linarith
  change Yf (β/81) N (3*N) (9*N) ^ 3 ≤ (23/20:ℝ) * Yf (β/81) N (9*N) (9*N)
  rw [hy]
  linarith only [hnum,hy']

#print axioms seedOfCoarse
end YM.PhysicalNext.Repeat.ClearanceR.NuitHistoire
