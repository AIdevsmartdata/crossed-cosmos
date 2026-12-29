import YM.Copies.L7.PenteWilson
import YM.Copies.L7.Coquilles
noncomputable section
namespace YM.Copies.L7
open Finset _root_.L7

theorem pente_sq {b r s j w L : ℝ} (hb : 0 < b) (hw : 0 ≤ w)
    (hu : L ≤ ((101/100:ℝ)*w)^2)
    (hl : (99/100*Real.pi*r/b)^2+(99/100*Real.pi*s/b)^2+
      (99/100*2*Real.pi*j/(9*b))^2 ≤ L) :
    3 * Real.sqrt (9*(r^2+s^2)+4*j^2/9) ≤ 3*b*w := by
  let z := 9*(r^2+s^2)+4*j^2/9
  have hz : 0 ≤ z := by unfold z; positivity
  have hk : 3 * (101/100:ℝ) ≤ 99/100 * Real.pi := by linarith [Real.pi_gt_d2]
  have h := (pow_le_pow_left₀ (by norm_num) hk 2)
  have he : (99/100*Real.pi)^2*z ≤ (9*b^2)*((101/100)*w)^2 := by
    refine le_trans ?_ (mul_le_mul_of_nonneg_left (hl.trans hu) (by positivity : 0 ≤ 9*b^2))
    unfold z
    apply le_of_eq
    field_simp
    ring
  have hf := (mul_le_mul_of_nonneg_right h hz).trans he
  rw [mul_assoc, mul_le_mul_iff_right₀ (by norm_num : (0:ℝ)<3)]
  exact Real.sqrt_le_iff.mpr ⟨by positivity,by change z ≤ _; linarith only [hf]⟩

def angleCost (t : ℝ) := 2 - 2*Real.cos t

lemma angle_nonneg (t : ℝ) : 0 ≤ angleCost t := by
  unfold angleCost
  linarith [Real.cos_le_one t]

lemma angle_linear : ∃ δ : ℝ, 0 < δ ∧ ∀ t w : ℝ, 0 ≤ t → t ≤ Real.pi →
    0 ≤ w → w ≤ δ → angleCost t ≤ ((101/100)*w)^2 →
    ((99/100)*t)^2 ≤ angleCost t := by
  obtain ⟨a,ha,h⟩ := sin_near
  refine ⟨a/2, by positivity, ?_⟩
  intro t w ht hπ hw hw' hc
  by_cases hh : t ≤ a
  · exact angle_small ht (h _ (by positivity) (by linarith))
  · have H := angle_small ha.le (h _ (by positivity) (show a/2 ≤ a by linarith))
    have bad := H.trans ((angle_lower ha (not_le.mp hh).le hπ).trans hc)
    have he := pow_le_pow_left₀ (show 0 ≤ (101/100)*w by positivity)
      (show 101/100*w ≤ 101/100*(a/2) by linarith) 2
    exfalso
    nlinarith only [bad, he, sq_pos_of_pos ha]

lemma slope_small : ∃ δ : ℝ, 0 < δ ∧ ∀ w : ℝ, 0 ≤ w → w ≤ δ →
    2 * Real.cosh w - 2 ≤ ((101/100)*w)^2 := by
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

lemma fold_cost {N n : ℕ} (hN : 0 < N) (hn : n < N) :
    angleCost (2*Real.pi*n/N) = angleCost (2*Real.pi*(foldAt N n:ℝ)/N) := by
  unfold foldAt
  by_cases he : n ≤ N-n
  · rw [min_eq_left he]
  · rw [min_eq_right (not_le.mp he).le,Nat.cast_sub hn.le,
        show 2*Real.pi*((N:ℝ)-n)/N = 2*Real.pi - 2*Real.pi*n/N by field_simp]
    unfold angleCost
    rw [Real.cos_two_pi_sub]

variable {b : ℕ}
lemma phase_cost (hb : 0 < b) (p : Waves b) :
    lam (transverse p.1 p.2) =
      angleCost (Real.pi*(sx p:ℝ)/b) +
      angleCost (Real.pi*(sy p:ℝ)/b) +
      angleCost (2*Real.pi*(sz p:ℝ)/(9*b)) := by
  obtain ⟨hx,hy,hz⟩ := raw_limits p
  have hx' := fold_cost (by positivity) hx
  have hy' := fold_cost (by positivity) hy
  have hz' := fold_cost (by positivity) hz
  simp only [Nat.cast_mul, Nat.cast_ofNat] at hx' hy' hz'
  have h1 : angleCost (transverse p.1 p.2 0) = angleCost (Real.pi*(sx p:ℝ)/b) := by
    convert hx' using 1
    · congr 1
      change 2*Real.pi*((p.2.1.val:ℝ)+(if p.1 = 0 then 0 else 1/2))/b = _
      unfold ux
      split_ifs <;> push_cast <;> ring
    · congr 1; unfold sx; ring
  have h2 : angleCost (transverse p.1 p.2 1) = angleCost (Real.pi*(sy p:ℝ)/b) := by
    convert hy' using 1
    · congr 1
      change 2*Real.pi*((p.2.2.1.val:ℝ)+(if p.1 = 1 then 0 else 1/2))/b = _
      unfold uy
      split_ifs <;> push_cast <;> ring
    · congr 1; unfold sy; ring
  have h3 : angleCost (transverse p.1 p.2 2) = angleCost (2*Real.pi*(sz p:ℝ)/(9*b)) := by
    change angleCost (2*Real.pi*(uz p:ℝ)/((3*3*b:ℕ):ℝ)) = _
    push_cast
    norm_num
    exact hz'
  unfold lam
  rw [Fin.sum_univ_four]
  change angleCost _ + angleCost _ + angleCost _ + angleCost 0 = _
  rw [h1,h2,h3]
  simp [angleCost]


lemma rad_square (p : Waves b) : (↑(rad p):ℝ)^2 ≤ (sx p:ℝ)^2 + (sy p:ℝ)^2 := by
  unfold rad
  rcases le_total (sx p) (sy p) with h | h
  · rw [max_eq_right h]; exact le_add_of_nonneg_left (sq_nonneg _)
  · rw [max_eq_left h]; exact le_add_of_nonneg_right (sq_nonneg _)

lemma phase_le_pi (hb : 0 < b) (p : Waves b) :
    Real.pi*(sx p:ℝ)/b ≤ Real.pi ∧ Real.pi*(sy p:ℝ)/b ≤ Real.pi ∧
    2*Real.pi*(sz p:ℝ)/(9*b) ≤ Real.pi := by
  have ha := (radius_limits p).2.1
  unfold rad at ha
  have h1 : (sx p:ℝ) ≤ b := by exact_mod_cast (max_le_iff.mp ha).1
  have h2 : (sy p:ℝ) ≤ b := by exact_mod_cast (max_le_iff.mp ha).2
  have h3 : 2*(sz p:ℝ) ≤ 9*b := by
    exact_mod_cast (show 2*sz p ≤ 9*b by unfold sz foldAt; omega)
  refine ⟨(div_le_iff₀ (by positivity)).2 (mul_le_mul_of_nonneg_left h1 Real.pi_pos.le),
    (div_le_iff₀ (by positivity)).2 (mul_le_mul_of_nonneg_left h2 Real.pi_pos.le),
    (div_le_iff₀ (by positivity)).2 ?_⟩
  linarith only [mul_le_mul_of_nonneg_left h3 Real.pi_pos.le]

lemma low_slope : ∃ δ : ℝ, 0 < δ ∧ ∀ (b : ℕ) (p : Waves b), 0 < b →
    speedW (transverse p.1 p.2) ≤ δ →
    3 * Real.sqrt (9*((sx p:ℝ)^2+(sy p:ℝ)^2)+4*(sz p:ℝ)^2/9) ≤ massW p.1 p.2 := by
  obtain ⟨δ,hδ,ha⟩ := angle_linear
  obtain ⟨ε,hε,he⟩ := slope_small
  refine ⟨min δ ε,lt_min hδ hε,?_⟩
  intro b p hb hsmall
  let k := transverse p.1 p.2
  have hk : 0 < lam k := transverse_pos hb (by decide : 0 < 3) p.1 p.2
  have hw := (speedW_pos hk).le
  have hi := he (speedW k) hw (le_min_iff.mp hsmall).2
  have hu : lam k ≤ (101/100*speedW k)^2 := by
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
  have hc : angleCost t + angleCost u + angleCost v ≤ (101/100*speedW k)^2 :=
    eq.ge.trans hu
  obtain ⟨ht,hu',hv⟩ := phase_le_pi hb p
  have H (s : ℝ) (hs : 0 ≤ s) (hp : s ≤ Real.pi) (h : angleCost s ≤ (101/100*speedW k)^2) :=
    ha s (speedW k) hs hp hw (le_min_iff.mp hsmall).1 h
  have h1 := H t (by unfold t; positivity) ht (by linarith only [hc,angle_nonneg u,angle_nonneg v])
  have h2 := H u (by unfold u; positivity) hu' (by linarith only [hc,angle_nonneg t,angle_nonneg v])
  have h3 := H v (by unfold v; positivity) hv (by linarith only [hc,angle_nonneg t,angle_nonneg u])
  rw [show lam k = angleCost t + angleCost u + angleCost v from eq]
  apply le_trans _ (add_le_add (add_le_add h1 h2) h3)
  unfold t u v
  exact le_of_eq (by ring)

#print axioms low_slope
end YM.Copies.L7
