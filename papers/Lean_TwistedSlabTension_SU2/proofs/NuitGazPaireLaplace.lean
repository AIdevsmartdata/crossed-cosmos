import YM.Copies.L7.Aboutissement

/- Quantitative refinement of the m = 3 Laplace window. We use exactly
the same chart, scale z and admissibility assumptions. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7
open MeasureTheory Set
variable {T : Box} {b m : ℕ}

theorem exterior_relativeTFort {β R B κ C : ℝ} (hβ : 0 < β) (hκ : 0 < κ)
    (hC : 0 < C) (hB : 0 < B) {q : Tangent1T T b m → ℝ} (hm : Measurable q)
    (hl : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a) (hu : ∀ a, modelT q a ≤ C * ‖a‖ ^ 2)
    (ht : 2 * Real.exp (-(15 * β * R ^ 2 / 32)) ≤ (1/1000000 : ℝ) *
      (((2 * Real.pi ^ 2)⁻¹) ^ Fintype.card (AreteT T b m) *
        (Real.sqrt (Real.pi / (β * C))) ^ Module.finrank ℝ (Tangent1T T b m))) :
    outsideT β R B ≤ 1/1000000 * refT β B q := by
  rw [outsideT, div_mul_eq_mul_div, refT_eq, ← mul_div_assoc]
  refine div_le_div_of_nonneg_right (ht.trans ?_) hB.le
  exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left
    (modelT_mass hβ hκ hC hm hl hu).2 (by positivity)) (by norm_num)

/-- The factor 4 already counts the four classes. -/
theorem laplace_slackTFort {G Z δ ε E : ℝ}
    (hG : 0 ≤ G) (hδ : δ ≤ 1 / 1000000) (hε : ε ≤ 1 / 50000) (hE : E ≤ 1 / 1000000 * G)
    (h : 4 * (Real.exp (-ε) * ((1 - δ) * G)) ≤ Z ∧ Z ≤ 4 * (Real.exp ε * G + E)) :
    (1 - 1 / 20000 : ℝ) * (4 * G) ≤ Z ∧ Z ≤ (1 + 1 / 20000 : ℝ) * (4 * G) := by
  have h₁ : 49999 / 50000 ≤ Real.exp (-ε) := by linarith [Real.add_one_le_exp (-ε)]
  have h₂ : Real.exp ε ≤ 1000040 / 1000000 := by
    have hh := mul_le_mul_of_nonneg_right h₁ (Real.exp_pos ε).le
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero] at hh
    linarith
  constructor
  · have hp := mul_le_mul h₁ (show 999999/1000000 ≤ 1 - δ by linarith) (by norm_num)
      (Real.exp_pos _).le
    linarith [mul_le_mul_of_nonneg_right hp hG, h.1]
  · linarith [mul_le_mul_of_nonneg_right h₂ hG, h.2]


end YM.Copies.L7
end
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7

open MeasureTheory IsolatedVacuum ChartRepresentation
open YM.Lattice YM.RG YM.Wilson
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius Quaternion Fin.CommRing

local instance : MeasurableSpace ℍ[ℝ] := borel _
local instance : BorelSpace ℍ[ℝ] := ⟨rfl⟩

variable {T : Box} {b m : ℕ} [∀ i, NeZero (side T b m i)]

structure LaplaceWindowTFort (T : Box) (b m : ℕ) (β ρ P R H η d κ C : ℝ) : Prop where
  beta : 2 ≤ β
  diameter : 0 < P
  size : ∀ i, (side T b m i : ℝ) ≤ P
  hsmall : H ^ 2 ≤ 1 / 2
  rpos : 0 < R
  order : R ≤ H
  exterior : 8 * P ^ 2 * R ^ 2 ≤ H ^ 2
  separation : P * R < 1
  radius : 0 ≤ ρ
  inclusion : ρ / 8 ≤ R / 4
  wilson : 3 * (vol T b m : ℝ) * ρ ^ 2 ≤ 1 / 10 ^ 5
  landau : (b : ℝ) ^ 2 * (3 * (vol T b m : ℝ) * ρ ^ 2) ≤ (R / 4) ^ 2
  lower : 1 / 2 ≤ Real.exp (-η)
  left : Real.exp (-η) ≤ (1 - gaugeDelta (3 * vol T b m) β H P) *
    Real.exp (-(gaugeEta β H))
  right : Real.exp (gaugeEta β H) + gaugeEpsilon (vol T b m) β H P R ≤ Real.exp η
  coercive : 0 < κ
  bounded : 0 < C
  tail : tailT (12 * vol T b m) β κ (ρ / 8) ≤ 1 / 1000000
  loss : lossT β R η d ≤ 1 / 50000
  remainder : 2 * Real.exp (-(15 * β * R ^ 2 / 32)) ≤ (1/1000000 : ℝ) *
    (((2 * Real.pi ^ 2)⁻¹) ^ (4 * vol T b m) *
      (Real.sqrt (Real.pi / (β * C))) ^ (12 * vol T b m))

set_option maxHeartbeats 650000 in
theorem laplace_integraleTFort
    [NeZero b] [NeZero (3*m*b)] [NeZero (widthT T b m)]
    (h₃ : b ≤ 3*m*b) (h₄ : b ≤ widthT T b m)
    {β ρ P R H η d κ C c : ℝ} (win : LaplaceWindowTFort T b m β ρ P R H η d κ C)
    (hc : 0 ≤ c) {row : Rangs}
    (hs : ∀ g U, actT g U ∈ goodT T b m ρ ↔ U ∈ goodT T b m ρ)
    (hzD : ∀ j U, U * seamT T b m j ∈ goodT T b m ρ ↔ U ∈ goodT T b m ρ)
    (hi : ∀ g (U : ChampT T b m), actionT c row (actT g U) = actionT c row U)
    (hzf : ∀ j (U : ChampT T b m), actionT c row (U * seamT T b m j) = actionT c row U)
    (hsub : ∀ a, ‖a‖ ≤ ρ/8 → nearT (magneticT T b m) a ∈ goodT T b m ρ)
    {q : Tangent1T T b m → ℝ} (hq : Measurable q)
    (hd : ∀ a, ‖a‖ ≤ R → |actionT c row (nearT (magneticT T b m) a) - q a| ≤ d)
    (hm : ∀ (c : ℝ) a, q (c • a) = c ^ 2 * q a)
    (hql : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a) (hqu : ∀ a, modelT q a ≤ C * ‖a‖ ^ 2) :
    let G := 4 * refT β (gaugeB_T T b m β) q
    (1 - 1 / 20000 : ℝ) * G ≤ integrale β c row false (side T b m) ρ ∧
      integrale β c row false (side T b m) ρ ≤ (1 + 1 / 20000 : ℝ) * G := by
  have hβ : 0 < β := lt_of_lt_of_le (by norm_num) win.beta
  have hl := win.left
  have hu := win.right
  rw [← card_siteT] at hl hu
  have hR : R ≤ 1 := by nlinarith [win.order, win.hsmall]
  have hrep := goodT_representable h₃ h₄ win.rpos.le hR win.wilson win.landau
  have hg (g) : actT g ⁻¹' goodT T b m ρ = goodT T b m ρ := Set.ext (hs g)
  have he := laplaceT haarT win.beta win.diameter win.hsmall win.order win.exterior win.size
    win.separation win.rpos (div_nonneg win.radius (by norm_num)) win.inclusion win.lower hl hu
    (measurableSet_goodT ρ) hg hrep hsub (measurable_actionT c row)
    (fun U => forme_nonnegT (s := false) (L := side T b m) hc row (matrixT U))
    (fun g U _ => hi g U) hzD hzf hq hd hm win.coercive win.bounded hql hqu
  have hB := (fieldNormalizerT haarT (magneticT T b m) adjoint_magneticT win.beta
    win.diameter win.hsmall win.order win.exterior win.size (derivativeT_spectral win.size)
    hl hu).1
  have hG : 0 ≤ refT β (gaugeB_T T b m β) q := by
    rw [refT_eq]
    exact div_nonneg (mul_nonneg (by positivity)
      (modelT_mass hβ win.coercive win.bounded hq hql hqu).1.le) hB.le
  have hE := exterior_relativeTFort (R := R) hβ win.coercive win.bounded hB hq hql hqu
    (by rw [card_areteT, dim_tangent1T]; exact win.remainder)
  dsimp only
  rw [integrale_eqT]
  exact laplace_slackTFort hG (by rw [dim_tangent1T]; exact win.tail) win.loss hE he

end YM.Copies.L7


end
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Dev

open YM.Lattice YM.Wilson YM.RG
open scoped Matrix
open MeasureTheory

variable {T : Box} {b m : ℕ} [∀ i, NeZero (side T b m i)]
  {J : Gauge} {P : PathData J} {p : Clip} {w C Λ : ℝ}

theorem finite_laplaceTFort
    [NeZero b] [NeZero (3*m*b)] [NeZero (widthT T b m)]
    (h₃ : b ≤ 3*m*b) (h₄ : b ≤ widthT T b m)
    {β ρ D R H η κ M : ℝ} (hb : P.Bounds p w C Λ)
    (win : LaplaceWindowTFort T b m β ρ D R H η ((vol T b m : ℝ) * cubic p.direct C w * (2*R)^3) κ M)
    {q : Tangent1T T b m → ℝ} (hq : Measurable q)
    (he : ∀ a : Tangent1T T b m,
      let F := FT T b m
      let Q := matriceT T b m p.direct hb.width hb.rows
      q a = (a.ofLp ⬝ᵥ ((Fᵀ * Q * F) *ᵥ a.ofLp)) / 2)
    (hm : ∀ (c : ℝ) a, q (c • a) = c ^ 2 * q a)
    (hlim : ∀ a, κ * ‖a‖ ^ 2 ≤ modelT q a ∧ modelT q a ≤ M * ‖a‖ ^ 2) :
    let G := 4 * refT β (gaugeB_T T b m β) q
    (1 - 1 / 20000 : ℝ) * G ≤ integrale β p.direct P.row false (side T b m) ρ ∧
      integrale β p.direct P.row false (side T b m) ρ ≤ (1 + 1 / 20000 : ℝ) * G := by
  have hR : R < 1 := by nlinarith [win.order, win.hsmall]
  have hr : ρ/8 < 1 := by linarith [win.inclusion]
  refine laplace_integraleTFort h₃ h₄ win p.quadratic_pos.le
    (fun g U => sain_actT g U ρ) (fun j U => sain_seamT j U ρ)
    (fun g U => forme_actT hb.width hb.rows g U p.direct)
    (fun j U => forme_seamT hb.width hb.rows j U p.direct)
    (fun a ha => sain_nearT a ha hr) hq ?_ hm (fun a => (hlim a).1) (fun a => (hlim a).2)
  intro a ha
  have h := forme_nearT hb a ha hR
  rw [quadratic_chartT p.direct hb.width hb.rows, edge_coordsT] at h
  rw [he]
  exact h

#print axioms finite_laplaceTFort

theorem principal_laplaceTFort
    [NeZero b] [NeZero (3*m*b)] [NeZero (widthT T b m)]
    (hb : 0 < b) (hm : 0 < m) (h₃ : b ≤ 3*m*b) (h₄ : b ≤ widthT T b m)
    {β ρ D R H η : ℝ} (h : P.Bounds p w C Λ)
    (win : LaplaceWindowTFort T b m β ρ D R H η ((vol T b m : ℝ) * cubic p.direct C w * (2*R)^3)
      (coercivityT b p.direct) (48 * (p.direct + (Fintype.card PlaqAxes : ℝ) * C^2) + 1/2)) :
    let G := principal (symbol p.direct P.row) T b m β
    (1 - 1 / 20000 : ℝ) * G ≤ integrale β p.direct P.row false (side T b m) ρ ∧
      integrale β p.direct P.row false (side T b m) ρ ≤ (1 + 1 / 20000 : ℝ) * G := by
  let q := matriceT T b m p.direct h.width h.rows
  have hq := canal_symbolT T hb hm p.direct h.width h.rows
  have hQ := admissible h
  have hβ : 0 < β := lt_of_lt_of_le (by norm_num) win.beta
  have he := finite_laplaceTFort h₃ h₄ h win (faceModelT_measurable q)
    (fun _ => rfl) (faceModelT_smul q) (faceModelT_limits hb hm hq hQ)
  dsimp only
  rw [← faceModelT_ref hb hm hq hQ hβ]
  exact he

#print axioms principal_laplaceTFort
end YM.Copies.L7.Dev

end
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7
open Filter

namespace WindowFort
variable {z s : ℝ}

private theorem dominate (hz : 10^9 ≤ z) {a : ℝ} (ha : a ≤ 10^9)
    (i j : ℕ) (h : i < j) : a * z ^ i ≤ z ^ j := by
  have hp : 1 ≤ z := by linarith
  calc
    _ ≤ z * z ^ i := mul_le_mul_of_nonneg_right (ha.trans hz)
      (pow_nonneg (by linarith) _)
    _ = z ^ (i+1) := by rw [pow_succ, mul_comm]
    _ ≤ _ := pow_le_pow_right₀ hp h

private theorem decays (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) (i : ℕ) (hi : i < 100) :
    z ^ i / s ≤ 1 / 10^9 := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  rw [div_le_div_iff₀ hs0 (by norm_num), one_mul, mul_comm]
  exact (dominate hz (by norm_num) i 100 hi).trans hs

private theorem tiny (hz : 10^9 ≤ z) : Real.exp (-(z^2)) ≤ 1 / 10^7 := by
  rw [Real.exp_neg, ← one_div]
  exact one_div_le_one_div_of_le (by norm_num) (by nlinarith [Real.add_one_le_exp (z^2)])

private theorem exp_bound (hz : 10^9 ≤ z) {t : ℝ} {n : ℕ} (ht : 0 < t)
    (hl : Real.log t ≤ z) (hn : (n : ℝ) ≤ 12*z) {u : ℝ} (hu : u ≤ -(24*z^2)) :
    t ^ n * Real.exp u ≤ 1 / 10^7 := by
  have hp : 0 ≤ z := by linarith
  rw [← Real.exp_log ht, ← Real.exp_nat_mul, ← Real.exp_add]
  refine le_trans (Real.exp_le_exp.mpr ?_) (tiny hz)
  have he := mul_le_mul hl hn (Nat.cast_nonneg _) hp
  linarith [sq_nonneg z]

private theorem sqrt_bound (hz : 10^9 ≤ z) : Real.log (Real.sqrt 2) ≤ z := by
  rw [Real.log_sqrt (by norm_num : (0:ℝ) ≤ 2)]
  linarith [Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 2)]

private theorem gauge_exp (a δ e : ℝ) (ha : a ≤ 1 / 10^7)
    (hd : δ ≤ 1 / 10^7) (he : e ≤ 1 / 10^7) :
    1 / 2 ≤ Real.exp (-(1/10^5 : ℝ)) ∧
    Real.exp (-(1/10^5 : ℝ)) ≤ (1-δ)*Real.exp (-a) ∧
    Real.exp a + e ≤ Real.exp (1/10^5) := by
  have h : Real.exp a ≤ 1 + 2 / 10^7 := by
    rw [← neg_neg a, Real.exp_neg, ← one_div, div_le_iff₀ (Real.exp_pos _)]
    linarith [Real.add_one_le_exp (-a)]
  refine ⟨by linarith [Real.add_one_le_exp (-(1/10^5 : ℝ))], ?_,
    by linarith [Real.add_one_le_exp (1/10^5)]⟩
  rw [Real.exp_neg, inv_le_iff_one_le_mul₀ (Real.exp_pos _), mul_assoc, ← Real.exp_add, add_comm (-a)]
  have h₁ : 1 - 1 / 10^7 ≤ 1 - δ := by linarith
  have h₂ : 1 + 1 / 10^5 - 1 / 10^7 ≤ Real.exp (1 / 10^5 + -a) := by
    linarith [Real.add_one_le_exp (1 / 10^5 + -a)]
  exact le_trans (by norm_num : (1:ℝ) ≤ (1 - 1 / 10^7) * (1 + 1 / 10^5 - 1 / 10^7))
    (mul_le_mul h₁ h₂ (by norm_num) (by linarith))

private theorem remainder_bound (hz : 10^9 ≤ z) {β C : ℝ} (hβ : 0 < β) (hC : 0 < C)
    (hl : Real.log β ≤ z) (hCz : C ≤ z) {V : ℕ} (hv : (V : ℝ) ≤ z)
    {u : ℝ} (hu : u ≤ -(24*z^2)) :
    2 * Real.exp u ≤ (1/1000000 : ℝ) * (((2 * Real.pi ^ 2)⁻¹) ^ (4 * V) *
      (Real.sqrt (Real.pi / (β * C))) ^ (12 * V)) := by
  have hp : 0 ≤ z := by linarith
  have hA : Real.exp (-z) ≤ (2 * Real.pi ^ 2)⁻¹ := by
    rw [Real.exp_neg, ← one_div, ← one_div]
    apply one_div_le_one_div_of_le (by positivity : 0 < 2 * Real.pi ^ 2)
    nlinarith [Real.add_one_le_exp z, Real.pi_lt_four, Real.pi_pos]
  have hB : Real.exp (-z) ≤ Real.sqrt (Real.pi / (β*C)) := by
    rw [← Real.log_le_log_iff (Real.exp_pos _) (by positivity), Real.log_exp,
      Real.log_sqrt (by positivity), Real.log_div Real.pi_pos.ne' (by positivity),
      Real.log_mul hβ.ne' hC.ne']
    linarith [Real.log_le_sub_one_of_pos hC, Real.log_nonneg (by linarith [Real.pi_gt_three] : 1 ≤ Real.pi)]
  have he : Real.exp (-(16*z^2)) ≤ ((2 * Real.pi ^ 2)⁻¹) ^ (4 * V) *
      (Real.sqrt (Real.pi / (β * C))) ^ (12 * V) := by
    refine le_trans ?_ (mul_le_mul (pow_le_pow_left₀ (Real.exp_pos _).le hA (4*V))
      (pow_le_pow_left₀ (Real.exp_pos _).le hB (12*V)) (by positivity) (by positivity))
    rw [← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_add, Real.exp_le_exp]
    push_cast
    nlinarith
  refine le_trans ?_ (mul_le_mul_of_nonneg_left he (by norm_num))
  have hg : Real.exp u ≤ Real.exp (-(z^2)) * Real.exp (-(16*z^2)) := by
    rw [← Real.exp_add, Real.exp_le_exp]
    nlinarith [sq_nonneg z]
  refine le_trans (mul_le_mul_of_nonneg_left hg (by norm_num)) ?_
  rw [← mul_assoc]
  exact mul_le_mul_of_nonneg_right (by linarith [tiny hz]) (Real.exp_pos _).le


private theorem gauge_losses (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) {V : ℕ} (hv : (V : ℝ) ≤ z)
    (hl : Real.log (s^2/81) ≤ z) :
    let β := s^2/81
    let R := z^14/s
    let H := z^16/s
    1 / 2 ≤ Real.exp (-(1/10^5 : ℝ)) ∧
    Real.exp (-(1/10^5 : ℝ)) ≤
      (1-gaugeDelta (3 * V) β H z)*Real.exp (-(gaugeEta β H)) ∧
    Real.exp (gaugeEta β H) + gaugeEpsilon V β H z R ≤ Real.exp (1/10^5) := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  dsimp only
  apply gauge_exp
  · have he : gaugeEta (s ^ 2 / 81) (z ^ 16 / s) =
        (500/81) * (z^48/s) + (z^16/s)^2 := by
      unfold gaugeEta
      field_simp
    rw [he]
    nlinarith [decays hz hs 48 (by decide), decays hz hs 16 (by decide),
      (by positivity : 0 ≤ z^16/s)]
  · unfold gaugeDelta
    apply exp_bound hz (by positivity) (sqrt_bound hz) (by push_cast; linarith)
    rw [show -(s^2/81 * (z^16/s)^2 / (16*z^2)) = -(z^30/1296) by field_simp; ring]
    linarith only [dominate hz (show (31104:ℝ) ≤ 10^9 by norm_num) 2 30 (by decide)]
  · unfold gaugeEpsilon
    apply exp_bound hz (by positivity) hl (by push_cast; linarith)
    rw [show s^2/81 * (z^14/s)^2 / 2 - s^2/81 * (z^16/s)^2 / (8*z^2) =
      z^28/162 - z^30/648 by field_simp; ring]
    linarith only [dominate hz (show (31104:ℝ) ≤ 10^9 by norm_num) 2 30 (by decide),
      dominate hz (show (8:ℝ) ≤ 10^9 by norm_num) 28 30 (by decide)]

private theorem cubic_loss (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) {V : ℕ} (hv : (V : ℝ) ≤ z)
    {d : ℝ} (hd : d ≤ z) :
    lossT (s^2/81) (z^14/s) (1/10^5) ((V:ℝ) * d * (2*(z^14/s))^3) ≤ 1 / 50000 := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  have h : (V:ℝ)*d ≤ z*z := mul_le_mul_of_nonneg_left hd (Nat.cast_nonneg V) |>.trans (mul_le_mul_of_nonneg_right hv hz0.le)
  have hR := decays hz hs 14 (by decide)
  have h₁ : s^2/81 * (z*z*(2*(z^14/s))^3) = 8/81 * (z^44/s) := by
    field_simp
    ring
  have h₂ : s^2/81 * ((z^14/s)^4/2) = 1/162 * (z^28/s)^2 := by
    field_simp
    ring
  unfold lossT
  rw [mul_add]
  have h₀ := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right h
    (by positivity : 0 ≤ (2*(z^14/s))^3)) (by positivity : 0 ≤ s^2/81)
  rw [h₁] at h₀
  rw [h₂]
  nlinarith [decays hz hs 44 (by decide), decays hz hs 28 (by decide),
    (by positivity : 0 ≤ z^28/s), (by positivity : 0 ≤ z^14/s)]


private theorem tail_bound (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) {V : ℕ} (hv : (V : ℝ) ≤ z)
    {ρ κ : ℝ} (hρ : z^10/s ≤ ρ) (hκ : 1/z^3 ≤ κ) :
    tailT (12*V) (s^2/81) κ (ρ/8) ≤ 1 / 1000000 := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  have h : 0 < κ := lt_of_lt_of_le (by positivity) hκ
  unfold tailT
  refine le_trans (exp_bound hz (by positivity) (sqrt_bound hz) (by push_cast; linarith) ?_)
    (by norm_num)
  rw [neg_le_neg_iff]
  calc
    _ ≤ z^17/10368 := by
      linarith only [dominate hz (show (248832:ℝ) ≤ 10^9 by norm_num) 2 17 (by decide)]
    _ = s^2/81 * (1/z^3 * (z^10/s/8)^2)/2 := by field_simp; ring
    _ ≤ _ := by gcongr

private theorem domain (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s) {V : ℕ} (hv : (V : ℝ) ≤ z)
    {ρ b : ℝ} (hb : 0 ≤ b) (hb' : b ≤ z) (hρ : 0 ≤ ρ) (hr : ρ ≤ 9*(z^10/s)) :
    ρ/8 ≤ z^14/s/4 ∧ 3*(V:ℝ)*ρ^2 ≤ 1/10^5 ∧
    b^2 * (3*(V:ℝ)*ρ^2) ≤ (z^14/s/4)^2 := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  have hR := decays hz hs 14 (by decide)
  have he : 3*(V:ℝ)*ρ^2 ≤ 3*z*(9*(z^10/s))^2 := by gcongr
  refine ⟨?_, ?_, ?_⟩
  · have hh := div_le_div_of_nonneg_right
      (dominate hz (show (9:ℝ) ≤ 10^9 by norm_num) 10 14 (by decide)) hs0.le
    rw [mul_div_assoc] at hh
    linarith only [hr, hh, hρ]
  · have hhh : 3*z*(9*(z^10/s))^2 ≤ (z^14/s)^2 := by
      field_simp
      first | exact dominate hz (by norm_num) _ _ (by decide)
            | nlinarith [dominate hz (show (243:ℝ) ≤ 10^9 by norm_num) 0 7 (by decide)]
    exact he.trans (hhh.trans (by nlinarith [(by positivity : 0 ≤ z^14/s)]))
  · calc
      _ ≤ z^2 * (3*z*(9*(z^10/s))^2) := by gcongr
      _ ≤ _ := by
        field_simp
        first | exact dominate hz (by norm_num) _ _ (by decide)
              | nlinarith [dominate hz (show (3888:ℝ) ≤ 10^9 by norm_num) 0 5 (by decide)]


set_option maxHeartbeats 650000 in
private theorem choose (hz : 10^9 ≤ z) (hs : z ^ 100 ≤ s)
    (hβ : 2 ≤ s^2/81) (hl : Real.log (s^2/81) ≤ z)
    {T : Box} {b : ℕ} (hb : (b:ℝ) ≤ z) (hv : (vol T b 3 : ℝ) ≤ z)
    (hi : ∀ i, (side T b 3 i : ℝ) ≤ z)
    {ρ κ C d : ℝ} (hρ : z^10/s ≤ ρ) (hr : ρ ≤ 9*(z^10/s))
    (hκ : 1/z^3 ≤ κ) (hC : 0 < C) (hCz : C ≤ z) (hd : d ≤ z) :
    LaplaceWindowTFort T b 3 (s^2/81) ρ z (z^14/s) (z^16/s) (1/10^5)
      ((vol T b 3 : ℝ) * d * (2*(z^14/s))^3) κ C := by
  have hz0 : 0 < z := by linarith
  have hs0 : 0 < s := lt_of_lt_of_le (by positivity) hs
  have hρ0 := le_trans (by positivity : 0 ≤ z^10/s) hρ
  obtain ⟨hlow, hleft, hright⟩ := gauge_losses hz hs hv hl
  obtain ⟨hinc, hw, hla⟩ := domain hz hs hv (Nat.cast_nonneg b) hb hρ0 hr
  refine ⟨hβ, hz0, hi, ?_, by positivity, ?_, ?_, ?_, hρ0, hinc, hw, hla, hlow,
    hleft, hright, lt_of_lt_of_le (by positivity) hκ, hC, tail_bound hz hs hv hρ hκ,
    cubic_loss hz hs hv hd, remainder_bound hz (by positivity) hC hl hCz hv ?_⟩
  · nlinarith [decays hz hs 16 (by decide), (by positivity : 0 ≤ z^16/s)]
  · exact div_le_div_of_nonneg_right (pow_le_pow_right₀ (by linarith : 1 ≤ z)
      (by decide : 14 ≤ 16)) hs0.le
  · field_simp
    nlinarith
  · rw [← mul_div_assoc, ← pow_succ']
    linarith [decays hz hs 15 (by decide)]
  · rw [show -(15*(s^2/81)*(z^14/s)^2/32) = -(15*z^28/2592) by field_simp; ring]
    linarith only [dominate hz (show (50000:ℝ) ≤ 10^9 by norm_num) 2 28 (by decide),
      sq_nonneg z]


private def scale (x : ℝ) : ℝ := Real.exp ((Real.log (Real.log x))^2/10)

private theorem scale_mon (x : ℝ) : scale x ^ 10 = mon x := by
  rw [scale, ← Real.exp_nat_mul, mon]
  congr 1
  push_cast
  ring

private theorem scale_const (c : ℝ) : ∀ᶠ x in atTop, c ≤ scale x := by
  filter_upwards [mon_log 0 (10*c)] with x hx
  rw [scale]
  linarith [Real.add_one_le_exp ((Real.log (Real.log x))^2/10)]

private theorem scale_power {C : ℝ} (hc : 0 < C) (A : ℕ) :
    ∀ᶠ x in atTop, C * (Real.log x)^A ≤ scale x := by
  filter_upwards [mon_log (10*A) (10 * Real.log C), eventually_gt_atTop (1:ℝ)] with x hx h1
  have he : C * Real.log x ^ A =
      Real.exp ((A : ℝ) * Real.log (Real.log x) + Real.log C) := by
    rw [Real.exp_add, Real.exp_nat_mul, Real.exp_log (Real.log_pos h1), Real.exp_log hc, mul_comm]
  rw [he, scale, Real.exp_le_exp]
  linarith

private theorem scale_sqrt : ∀ᶠ x in atTop, scale x ^ 100 ≤ Real.sqrt x := by
  have ht : Tendsto (fun x : ℝ => Real.log (Real.log x)) atTop atTop :=
    Real.tendsto_log_atTop.comp Real.tendsto_log_atTop
  have hf : ∀ᶠ t : ℝ in atTop, t ^ 2 * Real.exp (-t) < (1/20:ℝ) :=
    (tendsto_order.1 (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 2)).2 _ (by norm_num)
  filter_upwards [ht.eventually hf, eventually_gt_atTop (1:ℝ)] with x hw hx
  have hh := mul_le_mul_of_nonneg_right hw.le
    (Real.exp_pos (Real.log (Real.log x))).le
  rw [mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one,
    Real.exp_log (Real.log_pos hx)] at hh
  have hx0 : 0 < x := by linarith
  rw [scale, ← Real.exp_nat_mul, ← Real.log_le_log_iff (Real.exp_pos _) (by positivity),
    Real.log_exp, Real.log_sqrt hx0.le]
  push_cast
  linarith


private theorem scale_boxes (B : ℝ) (A : ℕ) :
    ∀ᶠ x in atTop, ∀ b : ℕ, 0 < b → (b:ℝ) ≤ B*(Real.log x)^A →
      (b:ℝ) ≤ scale x ∧ ∀ T, (vol T b 3 : ℝ) ≤ scale x ∧
        ∀ i, (side T b 3 i : ℝ) ≤ scale x := by
  filter_upwards [scale_power (by positivity : 0 < 81 * (|B|+1)^4) (A*4),
    eventually_gt_atTop (1:ℝ)] with x hw hx
  intro b hb h
  have ht : (b:ℝ) ≤ (|B|+1) * (Real.log x)^A :=
    h.trans (mul_le_mul_of_nonneg_right (by linarith [le_abs_self B])
      (pow_nonneg (Real.log_pos hx).le _))
  have h4 : 81*(b:ℝ)^4 ≤ scale x := by
    refine le_trans (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (Nat.cast_nonneg _) ht 4)
      (by norm_num)) ?_
    rwa [mul_pow, ← pow_mul, ← mul_assoc]
  have h1 : (1:ℝ) ≤ b := by exact_mod_cast hb
  have h9 : 9*(b:ℝ) ≤ scale x := by
    have hh := pow_le_pow_right₀ h1 (by decide : 1 ≤ 4)
    rw [pow_one] at hh
    linarith
  refine ⟨by linarith, fun T => ⟨?_, ?_⟩⟩
  · cases T <;> simp [vol, side, Fin.prod_univ_four] <;>
      linarith [show (0:ℝ) ≤ (b:ℝ)^4 by positivity]
  · intro i
    cases T <;> fin_cases i <;> norm_num [side] <;> first | linarith | split <;> linarith

/-- For any coercivity constant c > 0 and spectral upper bound C, the numerical conditions hold in both boxes at once. -/
theorem eventually_window {c C : ℝ} (hc : 0 < c) (hC : 0 < C) (d B : ℝ) (A : ℕ) :
    ∀ᶠ x in atTop, ∀ b : ℕ, 0 < b → (b:ℝ) ≤ B*(Real.log x)^A → ∀ T : Box,
      ∀ ρ : ℝ, seuil x ≤ ρ → ρ ≤ 9 * seuil x → ∃ D R H,
        LaplaceWindowTFort T b 3 (x/81) ρ D R H (1/10^5)
          ((vol T b 3 : ℝ) * d * (2*R)^3) (c/(b:ℝ)^2) C := by
  filter_upwards [scale_boxes B A, scale_const (10^9), scale_const c⁻¹, scale_const C,
    scale_const d, scale_power (by norm_num : (0:ℝ)<1) 1, scale_sqrt,
    eventually_ge_atTop (162:ℝ)] with x hbox hz hcz hCz hd hl hs hx
  intro b hb h T ρ hlo hhi
  have hx0 : 0 < x := by linarith
  have hz0 : 0 < scale x := by linarith
  have hβ : 2 ≤ (Real.sqrt x)^2/81 := by rw [Real.sq_sqrt hx0.le]; linarith
  have hlog : Real.log ((Real.sqrt x)^2/81) ≤ scale x := by
    rw [Real.sq_sqrt hx0.le]
    simp only [one_mul, pow_one] at hl
    exact (Real.log_le_log (by positivity) (show x / 81 ≤ x by linarith)).trans hl
  obtain ⟨hbz, hv⟩ := hbox b hb h
  have hκ : 1/(scale x)^3 ≤ c/(b:ℝ)^2 := by
    have hu : 1 ≤ c * scale x := (inv_le_iff_one_le_mul₀ hc).mp hcz |>.trans_eq (mul_comm _ _)
    rw [div_le_div_iff₀ (by positivity) (by positivity), one_mul]
    calc
      _ ≤ scale x ^ 2 := pow_le_pow_left₀ (by positivity) hbz 2
      _ ≤ c * scale x ^ 3 := by
        linarith only [mul_le_mul_of_nonneg_right hu (sq_nonneg (scale x))]
  have he : scale x ^ 10 / Real.sqrt x = seuil x := by
    rw [scale_mon, div_eq_mul_inv, mul_comm, seuil]
  rw [← he] at hlo hhi
  have hw := choose hz hs hβ hlog hbz (hv T).1 (hv T).2 hlo hhi hκ hC hCz hd
  rw [Real.sq_sqrt hx0.le] at hw
  exact ⟨_, _, _, hw⟩

#print axioms eventually_window

end WindowFort
end YM.Copies.L7

end
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Dev
open YM.Lattice YM.Wilson YM.RG Filter
theorem level_laplaceTFort (st : Stage) (θ C : ℝ) (A : ℕ) :
    ∀ᶠ x in atTop, ∀ b : Side, (b.val:ℝ) ≤ C * (Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R →
        let Q := symbol st.clip.direct R.path.row
        (1-1/20000:ℝ) * principal Q .long b.val 3 (x/81) ≤
          integrale (x/81) st.clip.direct R.path.row false (big b.val 9) (seuil x) ∧
        integrale (x/81) st.clip.direct R.path.row false (big b.val 3) (9 * seuil x) ≤
          (1+1/20000:ℝ) * principal Q .short b.val 3 (x/81) := by
  have hc : 0 < 2 * min st.clip.direct (1/16) :=
    mul_pos (by norm_num) (lt_min st.clip.quadratic_pos (by norm_num))
  have hM : 0 < 48 * (st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2) + 1/2 := by
    have := st.clip.quadratic_pos
    positivity
  filter_upwards [WindowFort.eventually_window hc hM
    (cubic st.clip.direct st.paths st.width) C A] with x hx
  intro b hb R hR
  have hb' : 0 < b.val := b.property
  letI : NeZero b.val := ⟨hb'.ne'⟩
  letI : ∀ i, NeZero (side .long b.val 3 i) :=
    (inferInstance : ∀ i, NeZero (big b.val 9 i))
  letI : ∀ i, NeZero (side .short b.val 3 i) :=
    (inferInstance : ∀ i, NeZero (big b.val 3 i))
  letI : NeZero (widthT .long b.val 3) := (inferInstance : NeZero (9 * b.val))
  letI : NeZero (widthT .short b.val 3) := (inferInstance : NeZero (3 * b.val))
  have h : seuil x ≤ 9 * seuil x := by
    have hn : 0 ≤ seuil x := by unfold seuil mon; positivity
    linarith
  obtain ⟨_,_,_,hl⟩ := hx b.val hb' hb .long (seuil x) le_rfl h
  obtain ⟨_,_,_,hs⟩ := hx b.val hb' hb .short (9 * seuil x) h le_rfl
  have h₃ : b.val ≤ 3*3*b.val := by omega
  have h₄ : b.val ≤ 3*b.val := by omega
  exact ⟨(principal_laplaceTFort (T := .long) hb' (by decide : 0 < 3) h₃ h₃
    (level_bounds hR) hl).1,
    (principal_laplaceTFort (T := .short) hb' (by decide : 0 < 3) h₃ h₄
    (level_bounds hR) hs).2⟩

#print axioms level_laplaceTFort
end YM.Copies.L7.Dev

end

