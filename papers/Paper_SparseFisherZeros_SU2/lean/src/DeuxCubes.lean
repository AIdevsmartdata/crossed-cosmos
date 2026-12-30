import DeuxVolumes

/-! Two periodic cubes at the same coupling. The slope only involves the
ordinary mean plaquettes of a cube and of the cube with doubled sides.
In statements about boites all lengths count pairs of links, as in the
earlier modules; plaquetteMean and cubeSignal count links. -/
noncomputable section
namespace YM.TroisCylindres
open Filter Set OneSmallBox OneBox4 MeasureTheory
set_option autoImplicit false
set_option maxHeartbeats 1000000

/-- The defect 16 F(n) - F(2n) of two cubes, F = log Z. The same quantity is
used at fixed coupling in the public notes of DrEli7. -/
def cube (P : Partition) (n : ℕ) : ℝ :=
  16 * Real.log (P n n n n) - Real.log (P (2*n) (2*n) (2*n) (2*n))

private theorem double_log' {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {t a b c : ℕ} (ht : 2 ≤ t) (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) :
    Real.log (P (2*t) a b c) ≤ 2 * Real.log (P t a b c) := by
  have e : P (2*t) a b c ^ t ≤ P t a b c ^ (2*t) := (h.power a b c).pow_le ht (by omega)
  have L := Real.log_le_log (pow_pos (hp _ _ _ _ (by omega) ha hb hc) t) e
  rw [Real.log_pow, Real.log_pow] at L
  have ht' : 0 < t := by omega
  apply le_of_mul_le_mul_left _ (show (0:ℝ) < t by positivity)
  push_cast at L ⊢
  linear_combination L

theorem spatial_le_cube {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n : ℕ} (hn : 2 ≤ n) : 8 * spatial P n ≤ cube P n := by
  have e := double_log' h hp hn hn hn hn
  unfold spatial cube
  linarith only [e]

theorem entry203 {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {m : ℕ} (hm : 2 ≤ m) :
    cube P (4*m) ≤ 203 * (4 * Real.log (P (3*m) (4*m) (4*m) (4*m)) -
      3 * Real.log (P (4*m) (4*m) (4*m) (4*m))) := by
  have h₄ : 2 ≤ 4*m := by omega
  have e := entry195 h hp hm
  have c₀ : 5 * Real.log (P (4*m) (4*m) (4*m) (4*m)) ≤
      Real.log (P (8*m) (4*m) (4*m) (4*m)) + 4 * Real.log (P (3*m) (4*m) (4*m) (4*m)) :=
    corde_cinq (h.power (4*m) (4*m) (4*m)) (fun u hu => hp u _ _ _ hu h₄ h₄ h₄) hm
  unfold spatial at e
  unfold cube
  rw [show 2*(4*m) = 8*m by omega] at e ⊢
  linear_combination e + 8 * c₀

private theorem G_boxes' {n t : ℕ} (hn : 0 < n) (ht : 0 < t)
    (eq : 4*t = 3*n) (β : ℝ) :
    G n β = 4 * Real.log (Grand.boite β t n n n) -
      3 * Real.log (Grand.boite β n n n n) := by
  have e₁ := congrFun (logBoite ht hn) β
  have e₂ := congrFun (logBoite hn hn) β
  have he : 3*n/2 = 2*t := by omega
  unfold G
  rw [e₁,e₂,he]
  unfold facesR
  push_cast
  have eq' : (4:ℝ) * t = 3 * n := by exact_mod_cast eq
  linear_combination -12 * β * (2*(n:ℝ))^3 * eq'

theorem cube_sandwich {n : ℕ} (hn : 8 ≤ n) (h4 : 4 ∣ n) (β : ℝ) :
    G (2*n) β ≤ cube (Grand.boite β) n ∧
      cube (Grand.boite β) n ≤ 203 * G n β := by
  constructor
  · exact (spatial_sandwich hn h4 β).1.trans
      (spatial_le_cube (Grand.boites β) (wilson_pos β) (by omega))
  · obtain ⟨m,rfl⟩ := h4
    rw [G_boxes' (by omega : 0 < 4*m) (by omega : 0 < 3*m) (by omega)]
    exact entry203 (Grand.boites β) (wilson_pos β) (by omega)

/-- N is the number of links on a side of the smaller cube. -/
def cubeSignal (N : ℕ) (β : ℝ) : ℝ :=
  96 * (N : ℝ)^4 *
    (plaquetteMean N N N N β - plaquetteMean (2*N) (2*N) (2*N) (2*N) β)

/-- Exact ordinary derivative in the coupling. -/
theorem cube_deriv {n : ℕ} (hn : 0 < n) (β : ℝ) :
    HasDerivAt (fun b => cube (Grand.boite b) n) (cubeSignal (2*n) β) β := by
  have h₂ : 0 < 2*n := by omega
  have hd := ((logBoite_deriv hn hn β).const_mul 16).sub (logBoite_deriv h₂ h₂ β)
  unfold cubeSignal
  convert hd using 1
  <;> first | rfl | (unfold facesR; push_cast; ring)

theorem cube_continuous {n : ℕ} (hn : 0 < n) :
    Continuous (fun b => cube (Grand.boite b) n) :=
  continuous_iff_continuousAt.mpr fun b => (cube_deriv hn b).continuousAt

/-- The static test at one coupling and one size. -/
theorem gap_of_cube {n : ℕ} (hn : 8 ≤ n) (h4 : 4 ∣ n) {β : ℝ}
    (hc : cube (Grand.boite β) n ≤ threshold) :
    Wide β (2*n) ∧ GapConclusion β (2*n) := by
  have h := (G_iff (2*n) β).mp ((cube_sandwich hn h4 β).1.trans hc)
  exact ⟨h, wide_gap β (by omega) (by omega) h⟩

/-- The open assumption: on the band, the mean plaquette of the smaller cube
exceeds that of the doubled cube by at least a / (96 b N^4), N = 2n links. -/
def CubeBand (base C : ℝ) : Prop :=
  ∃ (n₀ : ℕ) (a : ℝ), 0 < a ∧ ∀ n : ℕ, n₀ ≤ n → 4 ∣ n →
    ∀ b : ℝ, base ≤ b → cube (Grand.boite b) n ∈ Icc threshold (203*C) →
      a ≤ b * cubeSignal (2*n) b

theorem cubes_from_A {β₀ β C : ℝ} (hβ₀ : 0 < β₀) (hβ : β₀ ≤ β)
    (hC : threshold ≤ C) (hr : OneSmallBox.R C) (hs : CubeBand β₀ C)
    (N : ℕ) : ∃ k : ℕ, N ≤ k ∧ 0 < k ∧ 4 ∣ k ∧ Wide β k ∧ GapConclusion β k := by
  obtain ⟨n₀,a,ha,hs⟩ := hs
  have ht : 0 < threshold := by
    unfold threshold
    exact Real.log_pos (by norm_num)
  have hh : threshold ≤ 203*C := by linarith
  have ent (j : ℕ) := hr (n₀ + N + 8) (j:ℝ)
  choose n B he using ent
  have hB : Tendsto B atTop atTop := by
    refine tendsto_atTop_mono (f := fun j : ℕ => (j:ℝ)) ?_ tendsto_natCast_atTop_atTop
    exact fun j => (he j).2.2.2.1
  have hn (j) : 8 ≤ n j := by have := (he j).1; omega
  have hie (j) : cube (Grand.boite (B j)) (n j) ≤ 203*C :=
    (cube_sandwich (hn j) (he j).2.2.1 (B j)).2.trans
      (mul_le_mul_of_nonneg_left (he j).2.2.2.2 (by norm_num))
  have hg := eventual_band (F := fun j b => cube (Grand.boite b) (n j))
    (hβ₀.trans_le hβ) hβ hh hB
    (Eventually.of_forall fun j => cube_continuous (by have := hn j; omega))
    (Eventually.of_forall hie)
    ⟨a,ha,Eventually.of_forall fun j b hb hg =>
      ⟨_, cube_deriv (by have := hn j; omega) b,
        hs (n j) (by have := (he j).1; omega) (he j).2.2.1 b hb.1 hg⟩⟩
  obtain ⟨j,hj⟩ := hg.exists
  have h1 := (he j).1
  have h4 := (he j).2.2.1
  obtain ⟨hw,hgap⟩ := gap_of_cube (hn j) h4 hj
  exact ⟨2*n j, by omega, by omega, by omega, hw, hgap⟩

/-! The integrated form. -/

theorem continuous_mean (a b c d : ℕ) : Continuous (plaquetteMean a b c d) := by
  have h : Continuous (fun x : ℝ × (Link a b c d → SU2) =>
      Real.exp (-x.1 * action a b c d x.2) *
        (∑ p : Site a b c d × Plane, halfTrace (plaquette a b c d x.2 p))) := by
    refine ((continuous_fst.neg.mul
      ((continuous_action a b c d).comp continuous_snd)).rexp).mul ?_
    have e : (fun x : ℝ × (Link a b c d → SU2) =>
        ∑ p : Site a b c d × Plane, halfTrace (plaquette a b c d x.2 p)) =
        fun x => facesR a b c d + -action a b c d x.2 :=
      funext fun x => plaquette_sum a b c d x.2
    rw [e]
    exact continuous_const.add ((continuous_action a b c d).comp continuous_snd).neg
  have hN : Continuous fun β : ℝ => ∫ u : Link a b c d → SU2,
      Real.exp (-β * action a b c d u) *
        (∑ p : Site a b c d × Plane, halfTrace (plaquette a b c d u p))
        ∂(Measure.pi fun _ => haar) :=
    continuousOn_univ.mp
      (continuousOn_integral_of_compact_support isCompact_univ h.continuousOn (by simp))
  exact (hN.div (continuous_Z a b c d) fun β => (Bridge.Z_pos β a b c d).ne').div_const _

theorem Z_zero (a b c d : ℕ) : Z 0 a b c d = 1 := by
  simp [Z]

theorem cube_zero {n : ℕ} (hn : 0 < n) : cube (Grand.boite 0) n = 0 := by
  have h₂ : 0 < 2*n := by omega
  have e₁ := congrFun (logBoite hn hn) 0
  have e₂ := congrFun (logBoite h₂ h₂) 0
  simp only [Z_zero, Real.log_one, zero_mul, add_zero] at e₁ e₂
  unfold cube
  rw [e₁, e₂]
  norm_num

theorem cube_eq_integral {n : ℕ} (hn : 0 < n) (β : ℝ) :
    cube (Grand.boite β) n = ∫ b in (0:ℝ)..β, cubeSignal (2*n) b := by
  have hc : Continuous (cubeSignal (2*n)) :=
    continuous_const.mul ((continuous_mean _ _ _ _).sub (continuous_mean _ _ _ _))
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun x _ => cube_deriv hn x) (hc.intervalIntegrable 0 β), cube_zero hn, sub_zero]

/-- One finite integral of mean plaquettes on two cubes is a sufficient test.
No slope is assumed. -/
theorem gap_of_integral {n : ℕ} (hn : 8 ≤ n) (h4 : 4 ∣ n) {β : ℝ}
    (hi : ∫ b in (0:ℝ)..β, cubeSignal (2*n) b ≤ threshold) :
    Wide β (2*n) ∧ GapConclusion β (2*n) :=
  gap_of_cube hn h4 ((cube_eq_integral (by omega) β).trans_le hi)

#print axioms cube_sandwich
#print axioms cube_deriv
#print axioms cubes_from_A
#print axioms cube_eq_integral
#print axioms gap_of_integral
end YM.TroisCylindres
