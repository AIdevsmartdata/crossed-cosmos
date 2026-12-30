import NuitDisqueLissage

/-!
Quadratic profile in the squared radius, composed with the smoothed
identity. The derivative and potential have a common linear majorant,
so the radial energy is bounded by an integral of a polynomial.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Profile
open MeasureTheory Filter Set
open scoped ContDiff Topology
set_option maxHeartbeats 4200000
set_option maxRecDepth 8192

def radius : ℝ := 0.248
def scale (r : ℝ) := r^2/radius^2
def shape (s : ℝ) := s + 0.45*s*(1-s)
def cutoff (s : ℝ) := shape (compress s)
def velocity (s : ℝ) := (1.45-0.9*compress s)*slope s
def line (s : ℝ) := 1.452 - 0.9*s

def profile (r : ℝ) := cutoff (scale r)

lemma smooth : ContDiff ℝ ∞ profile := by
  have hc : ContDiff ℝ ∞ shape := by unfold shape; fun_prop
  exact (hc.comp smooth_compress).comp (by unfold scale; fun_prop)

lemma plateaus :
    (∀ r : ℝ, |r| ≤ 0.000001 → profile r = 0) ∧
    ∀ r : ℝ, radius-0.000001 ≤ r → profile r = 1 := by
  constructor
  · intro r hr
    have hs : scale r ≤ 0.00005 := by
      unfold scale radius
      rw [div_le_iff₀ (by norm_num)]
      nlinarith [sq_le_sq.mpr (by rw [abs_of_pos (by norm_num : (0:ℝ)<0.000001)]; exact hr : |r| ≤ |(0.000001:ℝ)|)]
    simp [profile, cutoff, compress_left hs, shape]
  · intro r hr
    have hs : 0.99995 ≤ scale r := by
      unfold scale radius
      unfold radius at hr
      rw [le_div_iff₀ (by norm_num)]
      nlinarith
    norm_num [profile, cutoff, compress_right hs, shape]

lemma shape_deriv (s : ℝ) : HasDerivAt shape (1.45-0.9*s) s := by
  have h := hasDerivAt_id' s
  convert! h.add ((h.const_mul 0.45).mul (h.const_sub 1)) using 1
  ring

lemma cutoff_deriv (s : ℝ) : HasDerivAt cutoff (velocity s) s :=
  (shape_deriv _).comp s (derivative s)

lemma bounds {s : ℝ} (hs : s ∈ Icc (0:ℝ) 1) :
    velocity s ∈ Icc 0 (line s) ∧
    cutoff s * (1-cutoff s) ∈ Icc 0 (s*(1-s)*line s) := by
  obtain ⟨hg,ha,hb,hc⟩ := compression hs
  have hd := slope_bounds s
  have hx : 0 ≤ 1.45 - 0.9*compress s := by linarith [hg.2]
  have hz : 0 ≤ 1-compress s := sub_nonneg.mpr hg.2
  constructor
  · exact ⟨mul_nonneg hx hd.1,
      (mul_le_mul_of_nonneg_left hd.2 hx).trans (by unfold line; linarith [hs.1])⟩
  · have he : cutoff s * (1-cutoff s) = compress s * (1-compress s) *
        (1.45-0.45*compress s)*(1-0.45*compress s) := by
      unfold cutoff shape
      ring
    rw [he, mul_assoc (compress s * (1-compress s))]
    have hn : 0 ≤ (1.45 - 0.45*compress s)*(1-0.45*compress s) :=
      mul_nonneg (by linarith [hg.2]) (by linarith [hg.2])
    refine ⟨mul_nonneg (mul_nonneg hg.1 hz) hn,?_⟩
    calc
      _ ≤ (1.0003*s * (1.0003*(1-s))) * (1.45-0.9*compress s) := by
        exact mul_le_mul (mul_le_mul ha hb hz (by linarith [hg.1])) (by
          nlinarith only [mul_nonneg hg.1 hz]) hn (mul_nonneg (by linarith [hs.1]) (by linarith [hs.2]))
      _ ≤ _ := by
        rw [show 1.0003*s * (1.0003*(1-s)) = s*(1-s)*1.0003^2 by ring, mul_assoc (s*(1-s)) (1.0003^2)]
        apply mul_le_mul_of_nonneg_left _ (mul_nonneg hs.1 (sub_nonneg.mpr hs.2))
        unfold line
        linarith [hs.1]

lemma scale_deriv (r : ℝ) : HasDerivAt scale (2*r/radius^2) r := by
  simpa only [Nat.cast_ofNat,Nat.reduceSub,pow_one,mul_one] using!
    ((hasDerivAt_id' r).pow 2).div_const (radius^2)

lemma profile_deriv (r : ℝ) :
    HasDerivAt profile (velocity (scale r) * (2*r/radius^2)) r :=
  (cutoff_deriv _).comp _ (scale_deriv r)

def integrand (r : ℝ) : ℝ :=
  (1 / (4*r) + 13.4*r/2) * (deriv profile r)^2 +
    (13.4/(2*r) + 3*r*Real.pi^4/2) * (profile r)^2 * (1-profile r)^2

lemma continuous_integrand : Continuous integrand := by
  rw [continuous_iff_continuousAt]
  intro r
  by_cases hr : r = 0
  · subst r
    have he : integrand =ᶠ[𝓝 (0:ℝ)] fun _ => 0 := by
      filter_upwards [Ioo_mem_nhds (by norm_num : -(0.000001:ℝ) < 0)
        (by norm_num : (0:ℝ) < 0.000001)] with r hr
      have ha : |r| ≤ 0.000001 := (abs_lt.mpr hr).le
      have hs : scale r ≤ 0.00005 := by
        unfold scale radius
        rw [div_le_iff₀ (by norm_num)]
        have hh := abs_le.mp ha
        nlinarith
      have hd : deriv profile r = 0 := by
        rw [(profile_deriv r).deriv]
        simp [velocity, slope, left_end hs]
      simp [integrand, plateaus.1 _ ha, hd]
    exact continuousAt_const.congr_of_eventuallyEq he
  · have hf := smooth.continuous
    have hd := smooth.continuous_deriv (by simp)
    unfold integrand
    fun_prop (disch := positivity)

#print axioms bounds
end Disk.Profile
