import YM.Copies.L7.Aboutissement

/-!
Sharp finite-volume Wilson estimate at aspect ratio three.

On the first transverse shell we retain the exact sign multiplicities, and
bound the first nine vertical modes by rational certificates. The other
shells admit the elementary geometric estimate of Coquilles. All sums are
finite and all estimates use the same dispersion as wilson_sum.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7
open Finset Filter _root_.L7
open scoped Topology

namespace Fort

/- Near zero the ratio between the dispersion relation and the radius
can be made larger than 3.14 in the folded coordinates. -/
theorem sin_near : ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, 0 ≤ t → t ≤ δ → (9999/10000:ℝ)*t ≤ Real.sin t := by
  have hderiv : HasDerivAt Real.sin 1 0 := by
    simpa using Real.hasDerivAt_sin (0 : ℝ)
  have htend := hasDerivAt_iff_tendsto_slope_zero.mp hderiv
  have hev := htend.eventually
    (Ioi_mem_nhds (show (9999 / 10000 : ℝ) < 1 by norm_num))
  rw [eventually_nhdsWithin_iff] at hev
  rw [Metric.eventually_nhds_iff] at hev
  obtain ⟨ε, hε, hbound⟩ := hev
  refine ⟨ε / 2, by linarith, ?_⟩
  intro t ht_nonneg ht_le
  rcases ht_nonneg.eq_or_lt with rfl | ht_pos
  · norm_num
  · have ht_ne : t ≠ 0 := ne_of_gt ht_pos
    have hdist : dist t 0 < ε := by
      rw [Real.dist_eq, sub_zero, abs_of_pos ht_pos]
      linarith
    have hlt := hbound hdist (by simpa using ht_ne)
    simp only [zero_add, Real.sin_zero, sub_zero] at hlt
    have hlt' : (9999 / 10000 : ℝ) < Real.sin t / t := by
      simpa [smul_eq_mul, div_eq_mul_inv, mul_comm] using hlt
    exact ((lt_div_iff₀ ht_pos).mp hlt').le

theorem sinh_near : ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, 0 ≤ t → t ≤ δ → Real.sinh t ≤ (10001/10000:ℝ)*t := by
  refine ⟨1 / 10000, by norm_num, ?_⟩
  intro t ht htδ
  have ht1 : t < 1 := by linarith
  have hpos : 0 < 1 - t := by linarith
  have hexp_neg : 1 - t ≤ Real.exp (-t) := by
    have h := Real.add_one_le_exp (-t)
    linarith
  have hexp_mul : Real.exp t * Real.exp (-t) = 1 := by
    rw [← Real.exp_add]
    simp
  have hexp_upper : Real.exp t ≤ (1 - t)⁻¹ := by
    rw [inv_eq_one_div, le_div_iff₀ hpos]
    calc
      Real.exp t * (1 - t) ≤ Real.exp t * Real.exp (-t) :=
        mul_le_mul_of_nonneg_left hexp_neg (Real.exp_pos t).le
      _ = 1 := hexp_mul
  have hsinh : Real.sinh t ≤ ((1 - t)⁻¹ - (1 - t)) / 2 := by
    rw [Real.sinh_eq]
    linarith
  have hden : 0 < 2 * (1 - t) := by positivity
  have hcoef : (2 - t) / (2 * (1 - t)) ≤ (10001 / 10000 : ℝ) := by
    rw [div_le_div_iff₀ hden (by norm_num : (0 : ℝ) < 10000)]
    nlinarith
  calc
    Real.sinh t ≤ ((1 - t)⁻¹ - (1 - t)) / 2 := hsinh
    _ = t * ((2 - t) / (2 * (1 - t))) := by
      field_simp [hpos.ne']; ring
    _ ≤ t * (10001 / 10000 : ℝ) := mul_le_mul_of_nonneg_left hcoef ht
    _ = (10001 / 10000 : ℝ) * t := by ring

theorem angle_small {t : ℝ} (ht : 0 ≤ t) (h : 9999/10000*(t/2) ≤ Real.sin (t/2)) :
    (9999/10000*t)^2 ≤ 2-2*Real.cos t := by
  have ha : 0 ≤ (9999/10000 : ℝ) * (t / 2) := by positivity
  have hs : 0 ≤ Real.sin (t / 2) := ha.trans h
  have hsq : ((9999/10000 : ℝ) * (t / 2)) ^ 2 ≤ (Real.sin (t / 2)) ^ 2 := by
    have hprod : 0 ≤ (Real.sin (t / 2) - (9999/10000 : ℝ) * (t / 2)) *
        (Real.sin (t / 2) + (9999/10000 : ℝ) * (t / 2)) :=
      mul_nonneg (sub_nonneg.mpr h) (add_nonneg hs ha)
    nlinarith
  have hcos := Real.cos_two_mul (t / 2)
  have htrig := Real.sin_sq_add_cos_sq (t / 2)
  have harg : 2 * (t / 2) = t := by ring
  rw [harg] at hcos
  nlinarith

theorem pente_sq {b r s j w L : ℝ} (hb : 0 < b) (hw : 0 ≤ w)
    (hu : L ≤ ((10001/10000:ℝ)*w)^2)
    (hl : (9999/10000*Real.pi*r/b)^2+(9999/10000*Real.pi*s/b)^2+
      (9999/10000*2*Real.pi*j/(9*b))^2 ≤ L) :
    3.14 * Real.sqrt (9*(r^2+s^2)+4*j^2/9) ≤ 3*b*w := by
  let z := 9*(r^2+s^2)+4*j^2/9
  have hz : 0 ≤ z := by unfold z; positivity
  have hk : 3.14 * (10001/10000:ℝ) ≤ 9999/10000 * Real.pi := by linarith [Real.pi_gt_d4]
  have h := (pow_le_pow_left₀ (by norm_num) hk 2)
  have he : (9999/10000*Real.pi)^2*z ≤ (9*b^2)*((10001/10000)*w)^2 := by
    refine le_trans ?_ (mul_le_mul_of_nonneg_left (hl.trans hu) (by positivity : 0 ≤ 9*b^2))
    unfold z
    apply le_of_eq
    field_simp
    ring
  have hf := (mul_le_mul_of_nonneg_right h hz).trans he
  have hsq := Real.sq_sqrt hz
  change 3.14 * Real.sqrt z ≤ _
  apply le_of_sq_le_sq _ (by positivity)
  rw [mul_pow (3.14:ℝ), hsq]
  linarith only [hf]

lemma angle_linear : ∃ δ : ℝ, 0 < δ ∧ ∀ t w : ℝ, 0 ≤ t → t ≤ Real.pi →
    0 ≤ w → w ≤ δ → angleCost t ≤ ((10001/10000)*w)^2 →
    ((9999/10000)*t)^2 ≤ angleCost t := by
  obtain ⟨a,ha,h⟩ := sin_near
  refine ⟨a/2, by positivity, ?_⟩
  intro t w ht hπ hw hw' hc
  by_cases hh : t ≤ a
  · exact angle_small ht (h _ (by positivity) (by linarith))
  · have H := angle_small ha.le (h _ (by positivity) (show a/2 ≤ a by linarith))
    have bad := H.trans ((angle_lower ha (not_le.mp hh).le hπ).trans hc)
    have he := pow_le_pow_left₀ (show 0 ≤ (10001/10000)*w by positivity)
      (show 10001/10000*w ≤ 10001/10000*(a/2) by linarith) 2
    exfalso
    nlinarith only [bad, he, sq_pos_of_pos ha]

lemma slope_small : ∃ δ : ℝ, 0 < δ ∧ ∀ w : ℝ, 0 ≤ w → w ≤ δ →
    2 * Real.cosh w - 2 ≤ ((10001/10000)*w)^2 := by
  obtain ⟨a,ha,h⟩ := sinh_near
  refine ⟨a, ha, ?_⟩
  intro w hw hw'
  have he := h (w/2) (by linarith) (by linarith)
  have he' := pow_le_pow_left₀ (Real.sinh_nonneg_iff.mpr (by linarith : 0 ≤ w/2)) he 2
  have hh : 2 * Real.cosh w - 2 = 4 * (Real.sinh (w/2))^2 := by
    conv_lhs => rw [show w = 2*(w/2) by ring, Real.cosh_two_mul, Real.cosh_sq]
    ring
  rw [hh]
  linarith only [he']

lemma low_slope : ∃ δ : ℝ, 0 < δ ∧ ∀ (b : ℕ) (p : Waves b), 0 < b →
    speedW (transverse p.1 p.2) ≤ δ →
    3.14 * Real.sqrt (9*((sx p:ℝ)^2+(sy p:ℝ)^2)+4*(sz p:ℝ)^2/9) ≤ massW p.1 p.2 := by
  obtain ⟨δ,hδ,ha⟩ := angle_linear
  obtain ⟨ε,hε,he⟩ := slope_small
  refine ⟨min δ ε,lt_min hδ hε,?_⟩
  intro b p hb hsmall
  let k := transverse p.1 p.2
  have hk : 0 < lam k := transverse_pos hb (by decide : 0 < 3) p.1 p.2
  have hw := (speedW_pos hk).le
  have hi := he (speedW k) hw (le_min_iff.mp hsmall).2
  have hu : lam k ≤ (10001/10000*speedW k)^2 := by
    have h := cosh_two_arsinh (Real.sqrt (lam k))
    rw [Real.sq_sqrt hk.le] at h
    exact h.ge.trans hi
  change _ ≤ ((3*b:ℕ):ℝ) * speedW k
  push_cast
  refine pente_sq (by positivity) hw hu ?_
  have eq := phase_cost hb p
  let t := Real.pi*(sx p:ℝ)/b
  let u := Real.pi*(sy p:ℝ)/b
  let v := 2*Real.pi*(sz p:ℝ)/(9*b)
  have hc : angleCost t + angleCost u + angleCost v ≤ (10001/10000*speedW k)^2 :=
    eq.ge.trans hu
  obtain ⟨ht,hu',hv⟩ := phase_le_pi hb p
  have H (s : ℝ) (hs : 0 ≤ s) (hp : s ≤ Real.pi) (h : angleCost s ≤ (10001/10000*speedW k)^2) :=
    ha s (speedW k) hs hp hw (le_min_iff.mp hsmall).1 h
  have h1 := H t (by unfold t; positivity) ht (by linarith only [hc,angle_nonneg u,angle_nonneg v])
  have h2 := H u (by unfold u; positivity) hu' (by linarith only [hc,angle_nonneg t,angle_nonneg v])
  have h3 := H v (by unfold v; positivity) hv (by linarith only [hc,angle_nonneg t,angle_nonneg u])
  rw [show lam k = angleCost t + angleCost u + angleCost v from eq]
  apply le_trans _ (add_le_add (add_le_add h1 h2) h3)
  unfold t u v
  exact le_of_eq (by ring)

/- Certificates for the vertical modes. The inputs (r,u,v) are rational
and every rounding direction is verified by norm_num. -/
def mode (s j : ℕ) : ℝ :=
  Real.exp (-(3.14 * Real.sqrt (9 * (s : ℝ) + 4 * (j : ℝ)^2 / 9)))

theorem exp_floor (x : ℝ) (n : ℕ) (u : ℝ) (hu : 0 ≤ u)
    (hx : (n : ℝ) + 8*u ≤ x) :
    (2.71828 : ℝ)^n * (1 + u + u^2/2)^8 ≤ Real.exp x := by
  calc
    _ ≤ Real.exp 1 ^ n * Real.exp u ^ 8 := by
      have h1 : (2.71828 : ℝ) ≤ Real.exp 1 := by linarith [Real.exp_one_gt_d9]
      exact mul_le_mul (pow_le_pow_left₀ (by norm_num) h1 _)
        (pow_le_pow_left₀ (by positivity) (Real.quadratic_le_exp_of_nonneg hu) _)
        (by positivity) (by positivity)
    _ ≤ _ := by
      rw [← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_add, Real.exp_le_exp]
      push_cast
      linarith

theorem mode_certificate (s j n : ℕ) (r u v : ℝ)
    (hr : 0 ≤ r) (hs : r^2 ≤ 9 * (s : ℝ) + 4 * (j : ℝ)^2 / 9)
    (hu : 0 ≤ u) (hx : (n : ℝ) + 8 * u ≤ 3.14 * r)
    (hv : 0 ≤ v) (hc : 1 ≤ v * ((2.71828 : ℝ)^n * (1 + u + u^2/2)^8)) :
    mode s j ≤ v := by
  unfold mode
  rw [Real.exp_neg, ← one_div, div_le_iff₀ (Real.exp_pos _)]
  exact hc.trans (mul_le_mul_of_nonneg_left (exp_floor _ n u hu
    (hx.trans (mul_le_mul (le_refl 3.14) (Real.le_sqrt_of_sq_le hs) hr (by norm_num)))) hv)

theorem m1_0 : mode 1 0 ≤ 8111 / 100000000 := by
  apply mode_certificate 1 0 9 (300000/100000) (5249/100000) <;> norm_num

theorem m1_1 : mode 1 1 ≤ 6449 / 100000000 := by
  apply mode_certificate 1 1 9 (307318/100000) (8122/100000) <;> norm_num

theorem m1_2 : mode 1 2 ≤ 3336 / 100000000 := by
  apply mode_certificate 1 2 10 (328295/100000) (3855/100000) <;> norm_num

theorem m1_3 : mode 1 3 ≤ 1212 / 100000000 := by
  apply mode_certificate 1 3 11 (360555/100000) (4017/100000) <;> norm_num

theorem m1_4 : mode 1 4 ≤ 337 / 100000000 := by
  apply mode_certificate 1 4 12 (401386/100000) (7543/100000) <;> norm_num

theorem m1_5 : mode 1 5 ≤ 77 / 100000000 := by
  apply mode_certificate 1 5 14 (448454/100000) (1018/100000) <;> norm_num

theorem m1_6 : mode 1 6 ≤ 16 / 100000000 := by
  apply mode_certificate 1 6 15 (500000/100000) (8749/100000) <;> norm_num

theorem m1_7 : mode 1 7 ≤ 3 / 100000000 := by
  apply mode_certificate 1 7 17 (554777/100000) (5249/100000) <;> norm_num

theorem m1_8 : mode 1 8 ≤ 1 / 100000000 := by
  apply mode_certificate 1 8 19 (611918/100000) (2677/100000) <;> norm_num

theorem m2_0 : mode 2 0 ≤ 164 / 100000000 := by
  apply mode_certificate 2 0 13 (424264/100000) (4023/100000) <;> norm_num

theorem m2_1 : mode 2 1 ≤ 140 / 100000000 := by
  apply mode_certificate 2 1 13 (429469/100000) (6066/100000) <;> norm_num

theorem m2_2 : mode 2 2 ≤ 87 / 100000000 := by
  apply mode_certificate 2 2 13 (444722/100000) (12053/100000) <;> norm_num

theorem m2_3 : mode 2 3 ≤ 41 / 100000000 := by
  apply mode_certificate 2 3 14 (469041/100000) (9098/100000) <;> norm_num

theorem m2_4 : mode 2 4 ≤ 15 / 100000000 := by
  apply mode_certificate 2 4 15 (501109/100000) (9185/100000) <;> norm_num

theorem m2_5 : mode 2 5 ≤ 5 / 100000000 := by
  apply mode_certificate 2 5 16 (539547/100000) (11772/100000) <;> norm_num

theorem m2_6 : mode 2 6 ≤ 2 / 100000000 := by
  apply mode_certificate 2 6 18 (583095/100000) (3864/100000) <;> norm_num

theorem m2_7 : mode 2 7 ≤ 1 / 100000000 := by
  apply mode_certificate 2 7 19 (630696/100000) (10048/100000) <;> norm_num

theorem m2_8 : mode 2 8 ≤ 1 / 100000000 := by
  apply mode_certificate 2 8 21 (681501/100000) (4989/100000) <;> norm_num

def block9 (s : ℕ) : ℝ :=
  mode s 0 + 2 * (mode s 1 + mode s 2 + mode s 3 + mode s 4 +
    mode s 5 + mode s 6 + mode s 7 + mode s 8)

lemma nine_pair : 4 * (block9 1 + block9 2) ≤ 127 / 100000 := by
  unfold block9
  linarith [m1_0,m1_1,m1_2,m1_3,m1_4,m1_5,m1_6,m1_7,m1_8,
            m2_0,m2_1,m2_2,m2_3,m2_4,m2_5,m2_6,m2_7,m2_8]

lemma vertical_tail_point (s j : ℕ) :
    mode s j ≤ (1/7 : ℝ)^j := by
  have ht : Real.exp (-2) ≤ 1 / 7 := by
    have hu : (7 : ℝ) ≤ Real.exp 2 := by
      have h : (2.7 : ℝ) ≤ Real.exp 1 := by linarith [Real.exp_one_gt_d9]
      rw [show (2 : ℝ) = 1+1 by norm_num, Real.exp_add]
      nlinarith
    rw [Real.exp_neg, ← one_div]
    exact one_div_le_one_div_of_le (by norm_num) hu
  refine le_trans ?_ (pow_le_pow_left₀ (Real.exp_pos _).le ht j)
  unfold mode
  rw [← Real.exp_nat_mul, Real.exp_le_exp]
  have hr : 2 * (j : ℝ) / 3 ≤ Real.sqrt (9*(s : ℝ) + 4*(j : ℝ)^2/9) := by
    apply Real.le_sqrt_of_sq_le
    nlinarith [Nat.cast_nonneg (α := ℝ) s]
  linarith [mul_le_mul (show (3:ℝ) ≤ 3.14 by norm_num) hr (by positivity) (by norm_num)]

lemma vertical_tail (s N : ℕ) :
    (∑ i ∈ range N, mode s (i+9)) ≤ (1/7 : ℝ)^9 * (7/6) := by
  have h : (∑ i ∈ range N, (1/7 : ℝ)^(i+9)) =
      (1/7 : ℝ)^9 * (7/6) * (1-(1/7 : ℝ)^N) := by
    induction N with
    | zero => simp
    | succ N ih =>
      rw [sum_range_succ, ih, pow_add, pow_succ]
      ring
  refine le_trans (sum_le_sum fun i _ => vertical_tail_point s (i+9)) ?_
  rw [h]
  exact mul_le_of_le_one_right (by positivity) (sub_le_self _ (by positivity))

lemma radial_tail (N : ℕ) : (∑ i ∈ range N, ((i : ℝ) + 2) *
    (1/3000 : ℝ)^(i+2)) ≤ 3000 / 2999^2 - 1/3000 := by
  have h := _root_.L7.shell_sum (N+1)
  rw [Finset.sum_range_succ'] at h
  push_cast at h
  have he : (∑ i ∈ range N, ((i : ℝ) + 2) * (1/3000 : ℝ)^(i+2)) =
      ∑ i ∈ range N, ((i : ℝ) + 1 + 1) * (1/3000 : ℝ)^(i+1+1) := by
    refine sum_congr rfl fun i _ => ?_
    ring
  rw [he]
  linarith

theorem expo_volume {c : ℝ} (hc : 0 < c) : ∀ᶠ b : ℕ in atTop,
    189 * (b:ℝ)^3 * Real.exp (-(c*b)) < 1 / 1000000 := by
  have hcb : Tendsto (fun b : ℕ => c * (b : ℝ)) atTop atTop := by
    simpa [mul_comm] using
      (tendsto_natCast_atTop_atTop :
        Tendsto (fun b : ℕ => (b : ℝ)) atTop atTop).atTop_mul_const hc
  have ht : Tendsto
      (fun b : ℕ => (c * (b : ℝ)) ^ 3 * Real.exp (-(c * (b : ℝ))))
      atTop (nhds 0) :=
    (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 3).comp hcb
  have hlim : Tendsto
      (fun b : ℕ => (189 / c ^ 3) *
        ((c * (b : ℝ)) ^ 3 * Real.exp (-(c * (b : ℝ)))))
      atTop (nhds 0) := by
    simpa using ht.const_mul (189 / c ^ 3)
  filter_upwards [hlim.eventually
    (Iio_mem_nhds (show (0 : ℝ) < 1 / 1000000 by norm_num))] with b hb
  have heq : (189 / c ^ 3) *
      ((c * (b : ℝ)) ^ 3 * Real.exp (-(c * (b : ℝ)))) =
      189 * (b : ℝ) ^ 3 * Real.exp (-(c * (b : ℝ))) := by
    field_simp [hc.ne']
  rwa [heq] at hb

/- The three transverse positions at radius one are (0,1), (1,1), (1,0).
On a coordinate of folded size zero, only the positive orientation exists. -/
def first (j i : ℕ) (o : Orientation) : ℝ :=
  if j = 0 ∧ o.2.2 = false then 0
  else if i = 0 then (if o.1 then mode 1 j else 0)
  else if i = 1 then mode 2 j
  else if o.2.1 then mode 1 j else 0

def ticket (a : Address) : ℝ :=
  if a.1 = 0 then first a.2.1 a.2.2.1 a.2.2.2 else tariff a

lemma ticket_nonneg (a : Address) : 0 ≤ ticket a := by
  unfold ticket first tariff mode
  split_ifs <;> positivity

def column (j : ℕ) : ℝ :=
  if j = 0 then 4 * (mode 1 j + mode 2 j) else 8 * (mode 1 j + mode 2 j)

lemma sum_first (j : ℕ) :
    (∑ a ∈ range 3 ×ˢ (univ : Finset Orientation), first j a.1 a.2) = column j := by
  rw [sum_product]
  by_cases hj : j = 0 <;>
    simp [sum_range_succ, Orientation, Fintype.sum_prod_type, first, column, hj] <;> ring

lemma sum_first_nine : (∑ j ∈ range 9, column j) = 4 * (block9 1 + block9 2) := by
  simp [sum_range_succ, column, block9]
  ring

lemma sum_columns {n : ℕ} (hn : 9 ≤ n) :
    (∑ j ∈ range n, column j) ≤ 127/100000 + 16 * (1/7:ℝ)^9 * (7/6) := by
  obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le hn
  rw [sum_range_add, sum_first_nine]
  have he (i : ℕ) : column (9+i) = 8 * (mode 1 (i+9) + mode 2 (i+9)) := by
    rw [add_comm]
    simp [column]
  simp_rw [he, ← mul_sum, sum_add_distrib]
  linarith only [nine_pair, vertical_tail 1 k, vertical_tail 2 k]

def layer (r n : ℕ) :=
  ∑ a ∈ range n ×ˢ range (3*(r+1)) ×ˢ (univ : Finset Orientation),
    ticket ⟨r,a⟩

lemma layer_zero (n : ℕ) : layer 0 n = ∑ j ∈ range n, column j := by
  rw [layer, sum_product]
  refine sum_congr rfl fun j _ => ?_
  simpa only [ticket, if_true, zero_add, mul_one] using sum_first j

lemma layer_succ (i n : ℕ) : layer (i+1) n =
    24 * (((i:ℝ)+2) * (1/3000:ℝ)^(i+2)) * ∑ j ∈ range n, (1/2:ℝ)^j := by
  have hc : Fintype.card Orientation = 8 := by simp [Orientation]
  rw [layer, sum_product, mul_sum]
  refine sum_congr rfl fun j _ => ?_
  simp only [ticket, Nat.succ_ne_zero, if_false, tariff, sum_const,
    card_product, card_range, card_univ, hc, nsmul_eq_mul]
  push_cast
  ring

theorem sum_ticket {b : ℕ} (hb : 0 < b) :
    (∑ a ∈ slots b, ticket a) ≤ 0.001282 := by
  have he : (∑ a ∈ slots b, ticket a) = ∑ r ∈ range b, layer r (9*b) := by
    rw [slots, sum_sigma]
    rfl
  rw [he]
  have hv : (∑ j ∈ range (9*b), (1/2:ℝ)^j) ≤ 2 := by
    have hc := vertical_sum (9*b)
    simp_rw [pow_succ, ← sum_mul] at hc
    linarith
  obtain ⟨k,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hb.ne'
  rw [sum_range_succ', layer_zero]
  simp_rw [layer_succ, ← sum_mul, ← mul_sum]
  have hc := sum_columns (n := 9*(k+1)) (by omega)
  have he' := mul_le_mul (mul_le_mul_of_nonneg_left (radial_tail k) (by norm_num : (0:ℝ) ≤ 24))
    hv (by positivity) (by norm_num)
  linarith only [hc,he']

theorem ticket_bound {b : ℕ} (hb : 0 < b) :
    (∑ p : Waves b, ticket (address p)) ≤ 0.001282 := by
  rw [← sum_image (address_inj.injOn)]
  have hs : (univ : Finset (Waves b)).image address ⊆ slots b := by
    intro x hx
    obtain ⟨p,_,rfl⟩ := mem_image.mp hx
    exact address_mem p
  exact (sum_le_sum_of_subset_of_nonneg hs (fun a _ _ => ticket_nonneg a)).trans (sum_ticket hb)

variable {b : ℕ}

lemma folded_zero {n x : ℕ} (hx : x < n) (h : foldAt n x = 0) : x ≤ n - x := by
  unfold foldAt at h
  omega

lemma ticket_one (p : Waves b) (h : rad p = 1) :
    ticket (address p) = mode (sx p ^ 2 + sy p ^ 2) (sz p) := by
  obtain ⟨hx,hy,hz⟩ := raw_limits p
  have hZ : ¬ (sz p = 0 ∧ decide (uz p ≤ 9*b - uz p) = false) := by
    rintro ⟨he,hf⟩
    have hu := folded_zero hz he
    simp [hu] at hf
  simp only [ticket, address, h, Nat.sub_self, if_true, first, hZ, if_false]
  have hc : (sx p = 0 ∧ sy p = 1) ∨ (sx p = 1 ∧ sy p = 1) ∨
      (sx p = 1 ∧ sy p = 0) := by unfold rad at h; omega
  rcases hc with ⟨hi,hj⟩|⟨hi,hj⟩|⟨hi,hj⟩
  · norm_num [hi,hj,folded_zero hx hi]
  · norm_num [hi,hj]
  · norm_num [hi,hj,folded_zero hy hj]

lemma ticket_outer (p : Waves b) (h : rad p ≠ 1) :
    ticket (address p) = lowW p := by
  have hp := (radius_limits p).1
  have hr : rad p - 1 ≠ 0 := by omega
  simp [ticket, address, hr, tariff, lowW, Nat.sub_add_cancel hp]

theorem damping_ticket : ∃ c : ℝ, 0 < c ∧ ∀ (b : ℕ), 0 < b → ∀ p : Waves b,
    dampW p ≤ ticket (address p) + Real.exp (-(c*b)) := by
  obtain ⟨δ,hδ,hlow⟩ := low_slope
  obtain ⟨a,ha,ho⟩ := damping_grid
  refine ⟨min (3*δ) a, lt_min (by positivity) ha, ?_⟩
  intro b hb p
  by_cases hr : rad p = 1
  · rw [ticket_one p hr]
    by_cases h : speedW (transverse p.1 p.2) ≤ δ
    · refine le_add_of_le_of_nonneg ?_ (Real.exp_pos _).le
      unfold dampW mode
      rw [Real.exp_le_exp, neg_le_neg_iff]
      push_cast
      exact hlow b p hb h
    · refine le_add_of_nonneg_of_le (by unfold mode; positivity) ?_
      unfold dampW massW
      rw [Real.exp_le_exp, neg_le_neg_iff]
      push_cast
      apply le_trans (mul_le_mul_of_nonneg_right (min_le_left (3*δ) a) (by positivity))
      linarith only [mul_le_mul_of_nonneg_left (not_le.mp h).le (show 0 ≤ (b:ℝ) by positivity)]
  · rw [ticket_outer p hr]
    refine (ho b hb p).trans (add_le_add_right ?_ _)
    rw [Real.exp_le_exp, neg_le_neg_iff]
    exact mul_le_mul_of_nonneg_right (min_le_right _ _) (by positivity)

lemma tight_wave {x : ℝ} (hx : 0 < x) (hb : x ≤ 1/2500) :
    6*x/(1-x) ≤ 6.003*x := by
  apply (div_le_iff₀ (by linarith : 0 < 1-x)).mpr
  nlinarith [mul_le_mul_of_nonneg_right hb hx.le]

lemma damping_small : ∀ᶠ b : ℕ in atTop, ∀ p : Waves b, dampW p ≤ 1/2500 := by
  obtain ⟨c,hc,h⟩ := damping_grid
  filter_upwards [expo_volume hc, eventually_ge_atTop (1:ℕ)] with b he hb
  intro p
  have hb' : (1:ℝ) ≤ b := by exact_mod_cast hb
  have hu := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (by norm_num) hb' 3)
    (Real.exp_pos (-(c*b))).le
  linarith only [hu, he, h b hb p, lowW_cap p]

theorem wilson_sharp : ∀ᶠ b : ℕ in atTop, yWilson b 3 ≤ 0.0077 := by
  obtain ⟨c,hc,h⟩ := damping_ticket
  filter_upwards [expo_volume hc, eventually_ge_atTop (1:ℕ), damping_small] with b he hb hs
  have hp (p : Waves b) : 6*dampW p/(1-dampW p) ≤
      6.003 * ticket (address p) + 7 * Real.exp (-(c*b)) := by
    refine (tight_wave (x := dampW p) (Real.exp_pos _) (hs p)).trans ?_
    linarith only [h b hb p, Real.exp_pos (-(c*b))]
  have hcard : Fintype.card (Waves b) = 27*b^3 := by
    simp [Waves,TransverseMode,Colour,Fintype.card_prod]
    ring
  calc
    _ ≤ ∑ p : Waves b, 6*dampW p/(1-dampW p) := by
      rw [Fintype.sum_prod_type]
      exact wilson_upper hb (by decide)
    _ ≤ ∑ p : Waves b, (6.003 * ticket (address p) + 7 * Real.exp (-(c*b))) :=
      sum_le_sum (fun p _ => hp p)
    _ ≤ _ := by
      rw [sum_add_distrib, ← mul_sum, sum_const, card_univ, hcard, nsmul_eq_mul]
      push_cast
      linarith only [ticket_bound hb, he]

end Fort

theorem wilson_fort : ∀ᶠ b : ℕ in atTop, yWilson b 3 ≤ 0.0078 :=
  Fort.wilson_sharp.mono fun _ h => h.trans (by norm_num)

/-- The estimate transfers uniformly to the admissible symbols on the same grids. -/
theorem y_fort (σ C c : ℝ) :
    ∀ᶠ b : ℕ in atTop, ∀ Q : Symbol, Admissible Q σ C c → y Q b 3 ≤ 0.0078 :=
  y_le_of_wilson σ C c (by norm_num : (0.0077:ℝ) < 0.0078) Fort.wilson_sharp

#print axioms YM.Copies.L7.Fort.wilson_sharp
#print axioms YM.Copies.L7.wilson_fort
#print axioms YM.Copies.L7.y_fort
end YM.Copies.L7
