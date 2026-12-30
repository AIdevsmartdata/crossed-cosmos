import NuitDisqueRectangle
import NuitDisqueSommes

/-!
The four dimensional quadrature uses two separate square grids.
The action depends affinely on both short-coordinate coefficients.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter MeasureTheory Set Real Profile Grid
open scoped Topology
set_option maxHeartbeats 650000

def fieldCost (f : ℝ → ℝ) (p q : ℝ × ℝ) :=
  transverse f (Axis.speed q.1 q.2) (Axis.area q.1 q.2) p

lemma short_upper (a : ℝ → ℝ → ℝ) (ha : Continuous (Function.uncurry a))
    {δ : ℝ} (hδ : 0 < δ) :
    ∀ᶠ n : ℕ in atTop,
      mean2 n 0 0 (Function.uncurry a) ≤ Axis.average a + 2*δ := by
  have he : Continuous (fun p : ℝ × ℝ => a p.2 p.1) :=
    ha.comp (continuous_snd.prodMk continuous_fst)
  filter_upwards [Grid.upper2 0 (show (0:ℝ) ∈ Icc 0 1 by norm_num) he hδ] with n hn
  rw [← mean2_swap]
  simpa [Function.uncurry,Axis.average] using hn

lemma k_nonneg (z : ℂ) : 0 ≤ k z := by
  by_cases hz : z = 0
  · simp [hz,k]
  have h := (le_abs_self z.re).trans (Complex.abs_re_le_norm z)
  have he := (div_le_one (norm_pos_iff.mpr hz)).mpr h
  exact div_nonneg (sub_nonneg.mpr he) (by norm_num)

lemma mass_mono (f : ℝ → ℝ) (z : ℂ) {g g' h h' : ℝ}
    (hg : g ≤ g') (hh : h ≤ h') : mass f g h z ≤ mass f g' h' z := by
  have hk := k_nonneg z
  unfold mass Cartesian B D
  exact add_le_add (add_le_add le_rfl (mul_le_mul_of_nonneg_left hg (by positivity)))
    (mul_le_mul_of_nonneg_left hh (by positivity))

lemma short_exact (f : ℝ → ℝ) (p : ℝ × ℝ) {n : ℕ} (hn : 0 < n) :
    mean2 n 0 0 (fieldCost f p) =
      transverse f (mean2 n 0 0 (Function.uncurry Axis.speed))
        (mean2 n 0 0 (Function.uncurry Axis.area)) p :=
  mean2_affine hn _ _ _ (Function.uncurry Axis.speed) (Function.uncurry Axis.area)

variable {f : ℝ → ℝ} (hf : Collar.SmoothDisk f)
include hf

lemma energy_affine (g h c : ℝ) :
    2 * radialEnergy (g+c) (h+c) f =
      2 * radialEnergy g h f + c * (2 * radialEnergy 1 1 f - 2 * radialEnergy 0 0 f) := by
  simp only [← integral_cost hf]
  have hsub : Integrable (fun z => mass f 1 1 z - mass f 0 0 z) :=
    (mass_int hf 1 1).sub (mass_int hf 0 0)
  rw [← integral_sub (mass_int hf 1 1) (mass_int hf 0 0), ← integral_const_mul,
    ← integral_add (mass_int hf g h)
      (hsub.const_mul c)]
  refine integral_congr_ae (Eventually.of_forall fun z => ?_)
  unfold mass Cartesian
  ring

lemma grid_upper {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n : ℕ in atTop,
      mean2 n lower (1/2) (fun p => mean2 n 0 0 (fieldCost f p)) ≤
        2 * Axis.polarEnergy f + ε := by
  let G := Axis.G₀
  let H := Axis.H₁
  let slope := 2 * radialEnergy 1 1 f - 2 * radialEnergy 0 0 f
  obtain ⟨δ,hδ,hd⟩ : ∃ δ : ℝ, 0 < δ ∧ 2 * δ * slope + 2 * δ < ε := by
    have hc : Continuous (fun x : ℝ => 2 * x * slope + 2 * x) := by fun_prop
    have he := hc.continuousWithinAt (x := 0) (s := Ioi 0)
    have hr : ∀ᶠ δ : ℝ in 𝓝[>] 0, 0 < δ := self_mem_nhdsWithin
    exact (hr.and
      (he.eventually (gt_mem_nhds (show 2 * (0:ℝ) * slope + 2 * 0 < ε by simpa using hε)))).exists
  filter_upwards [eventually_gt_atTop 0, short_upper _ Axis.continuous_speed hδ,
    short_upper _ Axis.continuous_area hδ, transverse_upper hf (G+2*δ) (H+2*δ) hδ]
    with n hn hg hh ht
  have he : mean2 n lower (1/2) (fun p => mean2 n 0 0 (fieldCost f p)) ≤
      mean2 n lower (1/2) (transverse f (G+2*δ) (H+2*δ)) := by
    refine mean2_mono fun p => ?_
    rw [short_exact f p hn]
    exact mass_mono f _ hg hh
  refine he.trans (ht.trans ?_)
  rw [energy_affine hf,Axis.polarEnergy_eq]
  dsimp [slope,G,H] at hd ⊢
  linarith only [hd]

#print axioms grid_upper
end Disk.Quat
