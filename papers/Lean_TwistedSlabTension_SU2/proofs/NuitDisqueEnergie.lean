import NuitDisqueProfil

/-!
Numerical bound for the smooth radial profile. The comparison uses only
polynomials in the squared radius and the rational upper bound on pi.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Profile
open Set MeasureTheory
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

def envelope (s : ℝ) :=
  (8.13 + 13.4*s + (3.35+4.51*s)*s*(1-s)^2) * line s ^ 2

def piece (i : ℕ) (s : ℝ) :=
  1.452^2 * s^(i+1) / ((i:ℝ)+1) - 2*1.452*0.9*s^(i+2)/((i:ℝ)+2) +
    0.9^2*s^(i+3)/((i:ℝ)+3)

lemma piece_deriv (i : ℕ) (s : ℝ) : HasDerivAt (piece i) (s^i * line s ^ 2) s := by
  have hp (k : ℕ) : HasDerivAt (fun x : ℝ => x^(k+1)) (((k:ℝ)+1)*s^k) s := by
    simpa using! (hasDerivAt_id' s).pow (k+1)
  have he := ((((hp i).const_mul (1.452^2)).div_const ((i:ℝ)+1)).sub
    (((hp (i+1)).const_mul (2*1.452*0.9)).div_const ((i:ℝ)+2))).add
    (((hp (i+2)).const_mul (0.9^2)).div_const ((i:ℝ)+3))
  convert! he using 1
  unfold line
  push_cast
  field_simp
  ring

def primitive (s : ℝ) :=
  8.13*piece 0 s + 16.75*piece 1 s - 2.19*piece 2 s - 5.67*piece 3 s + 4.51*piece 4 s

lemma primitive_deriv (s : ℝ) : HasDerivAt primitive (envelope s) s := by
  have he := (((((piece_deriv 0 s).const_mul 8.13).add
    ((piece_deriv 1 s).const_mul 16.75)).sub ((piece_deriv 2 s).const_mul 2.19)).sub
      ((piece_deriv 3 s).const_mul 5.67)).add ((piece_deriv 4 s).const_mul 4.51)
  convert! he using 1
  unfold envelope
  ring

lemma numeric : Real.pi * (primitive 1 - primitive 0) < 45.6 := by
  have hp : Real.pi < 3.1416 := Real.pi_lt_d4
  norm_num [primitive,piece]
  linarith

lemma comparison {r : ℝ} (hr : r ∈ Icc (0:ℝ) radius) :
    integrand r ≤ envelope (scale r) * (2*r/radius^2) := by
  rcases hr.1.eq_or_lt with he | hp
  · subst r
    simp [integrand]
  have hR : 0 < radius := by norm_num [radius]
  have hs : scale r ∈ Icc (0:ℝ) 1 :=
    ⟨by unfold scale; positivity, (div_le_one (by positivity : 0 < radius^2)).mpr
      (pow_le_pow_left₀ hr.1 hr.2 2)⟩
  let s := scale r
  let d := 2*r/radius^2
  obtain ⟨h₁,h₂⟩ := bounds hs
  have hd : 0 ≤ d := by unfold d; positivity
  have hm : 1/(2*radius^2) ≤ 8.13 := by norm_num [radius]
  have hπ : 3*Real.pi^4*radius^2/4 ≤ 4.51 := by
    refine le_trans (b := 3*(3.1416:ℝ)^4*radius^2/4) ?_ (by norm_num [radius])
    have hh : Real.pi < 3.1416 := Real.pi_lt_d4
    gcongr
  have hd₁ : (1/(4*r)+13.4*r/2)*(deriv profile r)^2 ≤
      (8.13+13.4*s)*line s ^ 2*d := by
    rw [(profile_deriv r).deriv]
    calc
      _ = (1/(2*radius^2)+13.4*s)*(velocity s)^2*d := by
        unfold s d scale
        field_simp
        ring
      _ ≤ _ := by
        have hsq := pow_le_pow_left₀ h₁.1 h₁.2 2
        have hs0 : 0 ≤ s := hs.1
        gcongr
  have hd₂ : (13.4/(2*r)+3*r*Real.pi^4/2)*(profile r)^2*(1-profile r)^2 ≤
      (3.35+4.51*s)*s*(1-s)^2*line s ^ 2*d := by
    rw [mul_assoc, ← mul_pow]
    calc
      _ ≤ (13.4/(2*r)+3*r*Real.pi^4/2)*(s*(1-s)*line s)^2 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ h₂.1 h₂.2 _) (by positivity)
      _ = (3.35+3*Real.pi^4*radius^2/4*s)*s*(1-s)^2*line s^2*d := by
        unfold d s scale
        field_simp
        ring
      _ ≤ _ := by
        have hs0 : 0 ≤ s := hs.1
        gcongr
  exact (add_le_add hd₁ hd₂).trans_eq (by unfold envelope s d; ring)

lemma energy : Real.pi * (∫ r in (0:ℝ)..radius, integrand r) < 45.6 := by
  have hr : 0 ≤ radius := by norm_num [radius]
  have hc : Continuous fun r => envelope (scale r) * (2*r/radius^2) := by
    unfold envelope line scale
    fun_prop
  have hd (r) : HasDerivAt (fun r => primitive (scale r))
      (envelope (scale r) * (2*r/radius^2)) r :=
    (primitive_deriv _).comp _ (scale_deriv r)
  apply lt_of_le_of_lt (mul_le_mul_of_nonneg_left
    (intervalIntegral.integral_mono_on hr (continuous_integrand.intervalIntegrable _ _)
      (hc.intervalIntegrable _ _) (fun _ => comparison)) Real.pi_pos.le)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun r _ => hd r)
    (hc.intervalIntegrable _ _), show scale 0 = 0 by norm_num [scale,radius],
    show scale radius = 1 by norm_num [scale,radius]]
  exact numeric

#print axioms energy
end Disk.Profile
