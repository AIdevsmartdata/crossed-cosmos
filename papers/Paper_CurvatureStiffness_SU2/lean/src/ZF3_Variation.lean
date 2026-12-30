import ZF3_LogInt
import ZF3_Pair

open MeasureTheory
namespace YM.MK

/-- Curvature of the integral is bounded by the conditional mean of the
pointwise curvature, using the same displacement on both factors. -/
theorem pairStep_variation (μ : Measure G) [IsProbabilityMeasure μ]
    {f : Q → ℝ} (hf : Adm f) {U X : Q} (hU : ‖U‖ = 1) (hX : UnitIm X) :
    -deriv (deriv (fun t => Real.log (∫ v, pairStep f U X t v ∂μ))) 0 ≤
      (∫ v : G, ((Hs f v X + Hs f (star (v:Q) * U) X) / 4) *
        (f v * f (star (v:Q) * U)) ∂μ) /
      (∫ v : G, f v * f (star (v:Q) * U) ∂μ) := by
  let D := fun (g : Q → ℝ) (q : Q) => Dv X g q * (1/2)
  let A := fun (g : Q → ℝ) (t : ℝ) (v : G) => g ((v:Q) * rot X (1/2*t))
  let B := fun (g : Q → ℝ) (t : ℝ) (v : G) => g ((star (v:Q) * U) * rot X (1/2*t))
  have hr : Continuous (fun p : ℝ × G => rot X (1/2*p.1)) :=
    (contDiff_rot X (n := 0)).continuous.comp (continuous_fst.const_mul _)
  have hv : Continuous (fun p : ℝ × G => (p.2:Q)) :=
    continuous_subtype_val.comp continuous_snd
  have ca : ∀ g, Continuous g → Continuous (Function.uncurry (A g)) :=
    fun _ hg => hg.comp (hv.mul hr)
  have cb : ∀ g, Continuous g → Continuous (Function.uncurry (B g)) :=
    fun _ hg => hg.comp ((hv.star.mul continuous_const).mul hr)
  have half : ∀ x : ℝ, HasDerivAt (fun s : ℝ => 1/2*s) (1/2) x := by
    intro x
    simpa using (hasDerivAt_id' x).const_mul ((1:ℝ)/2)
  have da : ∀ g, Differentiable ℝ g → ∀ t v, HasDerivAt (fun s => A g s v) (A (D g) t v) t :=
    fun _ hg t v => (hasDerivAt_along hX hg (v:Q) _).comp t (half t)
  have db : ∀ g, Differentiable ℝ g → ∀ t v, HasDerivAt (fun s => B g s v) (B (D g) t v) t :=
    fun _ hg t v => (hasDerivAt_along hX hg (star (v:Q) * U) _).comp t (half t)
  have hd : ContDiff ℝ 1 (D f) :=
    (contDiff_Dv X (m := 1) (by simpa [one_add_one_eq_two] using hf.smooth)).mul contDiff_const
  have hdd : Continuous (D (D f)) :=
    (contDiff_Dv X (m := 0) (by simpa using hd)).continuous.mul continuous_const
  have dg := hf.smooth.differentiable (by norm_num)
  have dd := hd.differentiable one_ne_zero
  let F1 := fun t v => A (D f) t v * B f t v + A f t v * B (D f) t v
  let F2 := fun t v => (A (D (D f)) t v * B f t v + A (D f) t v * B (D f) t v) +
    (A (D f) t v * B (D f) t v + A f t v * B (D (D f)) t v)
  have h := logInt_bound μ (F := pairStep f U X) (F1 := F1) (F2 := F2)
    ((ca _ dg.continuous).mul (cb _ dg.continuous))
    (((ca _ dd.continuous).mul (cb _ dg.continuous)).add
      ((ca _ dg.continuous).mul (cb _ dd.continuous)))
    ((((ca _ hdd).mul (cb _ dg.continuous)).add
      ((ca _ dd.continuous).mul (cb _ dd.continuous))).add
      (((ca _ dd.continuous).mul (cb _ dd.continuous)).add
        ((ca _ dg.continuous).mul (cb _ hdd))))
    (fun t v => (da _ dg t v).mul (db _ dg t v))
    (fun t v => ((da _ dd t v).mul (db _ dg t v)).add ((da _ dg t v).mul (db _ dd t v)))
    (pairStep_pos hf hU hX)
  have e : ∀ v : G, pairStep f U X 0 v = f v * f (star (v:Q) * U) := by
    intro v
    simp only [pairStep, mul_zero, rot_zero, mul_one]
  simpa only [pairStep_log hf hU hX, e] using h

#print axioms pairStep_variation
end YM.MK

