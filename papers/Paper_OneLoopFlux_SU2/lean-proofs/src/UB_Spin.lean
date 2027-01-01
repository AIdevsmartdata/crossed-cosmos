import UB_LossCut

/-!
Comparison for the spin integral. A nonnegative tail integral against
an increasing nonnegative weight has nonnegative integral. The proof
only differentiates primitives on compact intervals.
-/

noncomputable section
open scoped Interval
namespace OneLoop
namespace SpinCut

theorem tail_product {t : ℝ} (ht : 0 ≤ t) (w v f : ℝ → ℝ)
    (hw : Continuous w) (hf : Continuous f) (hw₀ : 0 ≤ w 0)
    (hd : ∀ x ∈ Set.Icc 0 t, HasDerivAt w (v x) x)
    (hv : ∀ x ∈ Set.Icc 0 t, 0 ≤ v x)
    (hF : ∀ x ∈ Set.Icc 0 t, 0 ≤ ∫ s in x..t, f s) :
    0 ≤ ∫ s in (0:ℝ)..t, w s * f s := by
  let F : ℝ → ℝ := fun x => ∫ s in x..t, f s
  let H : ℝ → ℝ := fun x => (∫ s in (0:ℝ)..x, w s * f s) + w x * F x
  have hp := hw.mul hf
  have dh (x : ℝ) (hx : x ∈ Set.Icc 0 t) : HasDerivAt H (v x * F x) x := by
    have dF : HasDerivAt F (-f x) x :=
      intervalIntegral.integral_hasDerivAt_left (hf.intervalIntegrable _ _)
        hf.stronglyMeasurable.stronglyMeasurableAtFilter hf.continuousAt
    have dP : HasDerivAt (fun y => ∫ s in (0:ℝ)..y, w s * f s) (w x * f x) x :=
      intervalIntegral.integral_hasDerivAt_right (hp.intervalIntegrable _ _)
        hp.stronglyMeasurable.stronglyMeasurableAtFilter hp.continuousAt
    exact (dP.add ((hd x hx).mul dF)).congr_deriv (by ring)
  have hm : MonotoneOn H (Set.Icc 0 t) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg (f' := fun x => v x * F x)
      (convex_Icc 0 t) ?_ ?_ ?_
    · exact fun x hx => (dh x hx).continuousAt.continuousWithinAt
    · exact fun x hx => (dh x (interior_subset hx)).hasDerivWithinAt
    · exact fun x hx => mul_nonneg (hv x (interior_subset hx)) (hF x (interior_subset hx))
  have hi := hm (show (0:ℝ) ∈ Set.Icc 0 t from ⟨le_rfl, ht⟩) ⟨ht, le_rfl⟩ ht
  simp only [H, F, intervalIntegral.integral_same, mul_zero, add_zero, zero_add] at hi
  exact (mul_nonneg hw₀ (hF _ ⟨le_rfl, ht⟩)).trans hi

theorem delta_cont (n : ℕ) : Continuous (delta n) :=
  (show CEntries (UD (n-1)) from heat_cont (step_D_nn (n-1))).tr

theorem diff_cont (b c : ℕ) : Continuous (cutDiff b c delta) :=
  ((delta_cont (b+c)).sub (delta_cont b)).sub (delta_cont c)

theorem spin (a b c : ℕ) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : 1 ≤ c) {t : ℝ}
    (ht : 0 < t)
    (tails : ∀ u ∈ Set.Icc 0 t,
      2 * (∫ s in (t-u)..t, cutDiff b c delta s) ≤ cutDiff b c (fun n => gamma n t) u) :
    2 * (∫ s in (0:ℝ)..t, gLine a t s * cutDiff b c delta s) ≤
      cutDiff b c (fun n => qS a n) t := by
  let W := gLine a t
  let R := fun n x => gLine n t (t-x)
  let d := cutDiff b c delta
  have hw : Continuous W := (segmentData a ha t ht).continuous_g
  have hR (n : ℕ) (hn : 1 ≤ n) : Continuous (R n) :=
    (segmentData n hn t ht).continuous_g.comp (continuous_const.sub continuous_id)
  have h₁ := hR (b+c) (by omega)
  have h₂ := hR b hb
  have h₃ := hR c hc
  have hd : Continuous d := diff_cont b c
  let T := fun s => R (b+c) s - R b s - R c s - 2 * d s
  have hT : Continuous T := ((h₁.sub h₂).sub h₃).sub (continuous_const.mul hd)
  have hi (n : ℕ) (x : ℝ) : (∫ s in x..t, R n s) = gamma n t (t-x) := by
    unfold R gamma
    rw [intervalIntegral.integral_comp_sub_left (gLine n t) t, sub_self]
  have htail (x : ℝ) (hx : x ∈ Set.Icc 0 t) : 0 ≤ ∫ s in x..t, T s := by
    unfold T
    have p₁ : Continuous (fun x => R (b+c) x - R b x) := h₁.sub h₂
    have p₂ : Continuous (fun x => R (b+c) x - R b x - R c x) := p₁.sub h₃
    rw [intervalIntegral.integral_sub (p₂.intervalIntegrable _ _)
      ((hd.intervalIntegrable _ _).const_mul 2),
      intervalIntegral.integral_sub (p₁.intervalIntegrable _ _) (h₃.intervalIntegrable _ _),
      intervalIntegral.integral_sub (h₁.intervalIntegrable _ _) (h₂.intervalIntegrable _ _),
      hi, hi, hi, intervalIntegral.integral_const_mul]
    have h := tails (t-x) ⟨sub_nonneg.mpr hx.2, sub_le_self _ hx.1⟩
    rw [sub_sub_cancel] at h
    exact sub_nonneg.mpr h
  have htest := tail_product ht.le W (boundaryTrace a t) T hw hT
    (g_nn a le_rfl (sub_nonneg.mpr ht.le))
    (fun _ hx => gLine_deriv a (kernelODE _) hx)
    (fun x hx => boundary_nn a t x hx) htail
  have hh (n : ℕ) : (∫ s in (0:ℝ)..t, W s * R n s) = qS a n t := by
    simp only [W, R, gLine, sub_sub_cancel, qS]
  simp only [T, mul_sub, show ∀ s, W s * (2 * d s) = 2 * (W s * d s) from fun s => by ring] at htest
  have p₁ : Continuous (fun x => W x * R (b+c) x) := hw.mul h₁
  have p₂ : Continuous (fun x => W x * R b x) := hw.mul h₂
  have p₃ : Continuous (fun x => W x * R c x) := hw.mul h₃
  have p₄ : Continuous (fun x => W x * R (b+c) x - W x * R b x) := p₁.sub p₂
  have p₅ : Continuous (fun x => W x * R (b+c) x - W x * R b x - W x * R c x) := p₄.sub p₃
  have p₆ : Continuous (fun x => W x * d x) := hw.mul hd
  rw [intervalIntegral.integral_sub (p₅.intervalIntegrable _ _) ((p₆.intervalIntegrable _ _).const_mul 2),
      intervalIntegral.integral_sub (p₄.intervalIntegrable _ _) (p₃.intervalIntegrable _ _),
      intervalIntegral.integral_sub (p₁.intervalIntegrable _ _) (p₂.intervalIntegrable _ _),
      hh, hh, hh, intervalIntegral.integral_const_mul] at htest
  exact sub_nonneg.mp htest

end SpinCut
#print axioms SpinCut.spin
end OneLoop
