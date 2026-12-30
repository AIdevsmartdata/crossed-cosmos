import NuitDisqueSens

/-!
The four entries of the sampled continuum connection, in torus order.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter Real Axis
open scoped Topology ContDiff
set_option maxHeartbeats 850000

def grad (f : ℝ → ℝ) (x : Space) : Fin 4 → ℝ :=
  ![0,0,deriv f ‖x.2‖ * si x.2,deriv f ‖x.2‖ * co x.2]

def potential (b : Bool) (x : Space) : Fin 4 → Q :=
  let t := angle b x.2
  let u := q x.1.1 x.1.2
  let p := ‖x.2‖⁻¹ • imag (angular u)
  ![imag (spin t u (d₁ x.1.1 x.1.2)),imag (spin t u (d₂ x.1.1 x.1.2)),
    co x.2 • p,(-si x.2) • p]

variable {f : ℝ → ℝ} (hf : Collar.SmoothDisk f)
    {b : Bool} {x : Space} (hx : side b x.2 ∈ Complex.slitPlane)

lemma nonzero {z : ℂ} (h : side b z ∈ Complex.slitPlane) : z ≠ 0 := by
  rintro rfl
  cases b <;> simp [Complex.mem_slitPlane_iff,side] at h

include hf hx

lemma wave_smooth : ContDiffAt ℝ 1 (wave f b).f x := by
  have hc : ContDiff ℝ 1 f := hf.choose_spec.2.2.1.of_le (by simp)
  exact hc.contDiffAt.comp x ((radius_smooth (nonzero hx)).comp x contDiffAt_snd)

lemma wave_short₁ :
    (wave f b).Jet x (direction 0) 0 (potential b x 0) := by
  refine ⟨wave_smooth hf hx,frame_smooth b hx,?_,?_⟩
  · simpa [wave,slide,direction] using (hasDerivAt_const (0:ℝ) (f ‖x.2‖))
  · have h := (pose_deriv_short (angle b x.2) (deriv₁ x.1.1 x.1.2)).scomp_of_eq
      0 ((hasDerivAt_id' 0).const_add x.1.1) (by simp)
    refine ⟨sn (angle b x.2) • imag (d₁ x.1.1 x.1.2),?_,body _ _ _ (tangent₁ _ _)⟩
    simpa [wave,slide,direction,frame,Function.comp_def] using h

lemma wave_short₂ :
    (wave f b).Jet x (direction 1) 0 (potential b x 1) := by
  refine ⟨wave_smooth hf hx,frame_smooth b hx,?_,?_⟩
  · simpa [wave,slide,direction] using (hasDerivAt_const (0:ℝ) (f ‖x.2‖))
  · have h := (pose_deriv_short (angle b x.2) (deriv₂ x.1.1 x.1.2)).scomp_of_eq
      0 ((hasDerivAt_id' 0).const_add x.1.2) (by simp)
    refine ⟨sn (angle b x.2) • imag (d₂ x.1.1 x.1.2),?_,body _ _ _ (tangent₂ _ _)⟩
    simpa [wave,slide,direction,frame,Function.comp_def] using h

lemma wave_long (w : ℂ) :
    (wave f b).Jet x ((0,0),w)
      (deriv f ‖x.2‖ * (co x.2 * w.re + si x.2 * w.im))
      ((-si x.2 * w.re + co x.2 * w.im) • (‖x.2‖⁻¹ • imag (angular (q x.1.1 x.1.2)))) := by
  refine ⟨wave_smooth hf hx,frame_smooth b hx,?_,?_⟩
  · have hc : Differentiable ℝ f := hf.choose_spec.2.2.1.differentiable (by simp)
    exact (hc ‖x.2‖).hasDerivAt.comp_of_eq 0 (radius_deriv x.2 w (nonzero hx)) (by rw [slide_zero])
  · obtain ⟨a,ha,he⟩ := transverse_frame b hx w _ (q_sq x.1.1 x.1.2)
    refine ⟨a,?_,he⟩
    simpa [wave,frame,slide] using ha

lemma wave_jet (i : Fin 4) :
    (wave f b).Jet x (direction i) (grad f x i) (potential b x i) := by
  fin_cases i
  · exact wave_short₁ hf hx
  · exact wave_short₂ hf hx
  · simpa [direction,grad,potential] using wave_long hf hx Complex.I
  · simpa [direction,grad,potential] using wave_long hf hx 1

#print axioms wave_jet
end Disk.Quat
