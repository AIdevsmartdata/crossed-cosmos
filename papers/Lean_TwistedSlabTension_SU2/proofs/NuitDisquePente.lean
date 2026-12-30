import NuitDisqueLimite

/-!
Difference quotients whose base point moves with the mesh.
Only strict differentiability at a single point is needed.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter Asymptotics
open scoped Topology
set_option maxHeartbeats 650000

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    {ι : Type*} {l : Filter ι} {d : ι → ℝ} {a : ι → E} {x : E}

def slide (x : E) (u : E) (d : ℝ) := x + d • u
def slope (f : E → F) (x u : E) (d : ℝ) := d⁻¹ • (f (slide x u d) - f x)

lemma slide_zero (x u : E) : slide x u 0 = x := by simp [slide]

lemma slide_deriv (x u : E) : HasDerivAt (slide x u) u 0 := by
  simpa only [one_smul] using! (((hasDerivAt_id' (0:ℝ)).smul_const u).const_add x)

lemma slide_lim (ha : Tendsto a l (𝓝 x)) (u : E) (hd : Tendsto d l (𝓝 0)) :
    Tendsto (fun i => slide (a i) u (d i)) l (𝓝 x) := by
  simpa only [zero_smul,add_zero] using! ha.add (hd.smul (tendsto_const_nhds (x := u)))

lemma slope_lim {f : E → F} (hf : ContDiffAt ℝ 1 f x) (u : E)
    {v : F} (h : HasDerivAt (fun d => f (slide x u d)) v 0)
    (ha : Tendsto a l (𝓝 x)) (hd : Tendsto d l (𝓝 0)) (hne : ∀ᶠ i in l, d i ≠ 0) :
    Tendsto (fun i => slope f (a i) u (d i)) l (𝓝 v) := by
  have hs := hf.hasStrictFDerivAt one_ne_zero
  have hc : HasFDerivAt f (fderiv ℝ f x) (slide x u 0) := by
    rw [slide_zero]; exact hs.hasFDerivAt
  have he : fderiv ℝ f x u = v :=
    (hc.comp_hasDerivAt 0 (slide_deriv x u)).unique h
  have hl := hs.isLittleO.comp_tendsto ((slide_lim ha u hd).prodMk_nhds ha)
  simp only [Function.comp_def,slide,add_sub_cancel_left,map_smul,he] at hl
  have hb : (fun i => d i • u) =O[l] d :=
    IsBigO.of_bound ‖u‖ (Eventually.of_forall fun i => by rw [norm_smul,mul_comm])
  have ht := (hl.trans_isBigO hb).tendsto_inv_smul_nhds_zero
  have hn := ht.add (tendsto_const_nhds (x := v))
  rw [zero_add] at hn
  refine hn.congr' ?_
  filter_upwards [hne] with i hi
  simp [slope,slide,smul_sub,inv_smul_smul₀ hi]

#print axioms slope_lim
end Disk.Quat
