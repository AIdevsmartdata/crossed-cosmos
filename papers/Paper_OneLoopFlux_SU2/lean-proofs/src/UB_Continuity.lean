import UB_FirstSign

/-!
Joint continuity of the integrands in proper time and insertion time.
Evaluation of the parametric primitive on the diagonal gives continuity
of the signed interval integrals even across t = 0.
-/

noncomputable section
open scoped Matrix Interval

namespace OneLoop
namespace Joint

private theorem UD_cont (m : ℕ) : Continuous (UD m) :=
  continuous_matrix (heat_cont (step_D_nn m))

private theorem UN_cont (m : ℕ) : Continuous (UN m) :=
  continuous_matrix (heat_cont (step_N_nn m))

theorem g_cont (n : ℕ) : Continuous (Function.uncurry (g n)) := by
  change Continuous (fun p : ℝ × ℝ =>
    Matrix.trace (UN (n-1) p.1 * P (n-1) * UD (n-1) p.2 * (P (n-1))ᵀ))
  apply Continuous.matrix_trace
  apply Continuous.matrix_mul _ continuous_const
  apply Continuous.matrix_mul _ ((UD_cont _).comp continuous_snd)
  exact ((UN_cont _).comp continuous_fst).matrix_mul continuous_const

theorem cD_cont (n : ℕ) : Continuous (Function.uncurry (cD n)) := by
  change Continuous (fun p : ℝ × ℝ =>
    Matrix.trace ((J (n-1))ᵀ * UD (n-1) p.2 * J (n-1) * UD (n-1) (p.1-p.2)))
  apply Continuous.matrix_trace
  apply Continuous.matrix_mul _ ((UD_cont _).comp (continuous_fst.sub continuous_snd))
  apply Continuous.matrix_mul _ continuous_const
  exact continuous_const.matrix_mul ((UD_cont _).comp continuous_snd)

private theorem displacement_cont {m : ℕ} {U : ℝ → Sq m} (h : CEntries U) :
    Continuous (fun p : ℝ × ℝ => displacement (U p.2) (U (p.1-p.2))) := by
  unfold displacement
  refine continuous_finsetSum _ (fun i _ => continuous_finsetSum _ (fun j _ => ?_))
  exact (continuous_const.mul ((h i j).comp continuous_snd)).mul
    ((h j i).comp (continuous_fst.sub continuous_snd))

theorem mD_cont (n : ℕ) : Continuous (Function.uncurry (mD n)) :=
  displacement_cont (heat_cont (step_D_nn (n-1)))

theorem mN_cont (n : ℕ) : Continuous (Function.uncurry (mN n)) :=
  displacement_cont (heat_cont (step_N_nn (n-1)))

private theorem diag {f : ℝ → ℝ → ℝ} (hf : Continuous (Function.uncurry f)) :
    Continuous (fun t => ∫ s in (0:ℝ)..t, f t s) := by
  have h : Continuous (fun p : ℝ × ℝ => ∫ s in (0:ℝ)..p.2, f p.1 s) :=
    intervalIntegral.continuous_parametric_primitive_of_continuous hf
  exact h.comp (continuous_id.prodMk continuous_id)

private theorem reverse_prod {f h : ℝ → ℝ → ℝ}
    (hf : Continuous (Function.uncurry f)) (hh : Continuous (Function.uncurry h)) :
    Continuous (fun t => ∫ u in (0:ℝ)..t, f u (t-u) * h (t-u) u) := by
  apply diag (f := fun t u => f u (t-u) * h (t-u) u)
  have hc : Continuous (fun p : ℝ × ℝ => p.1 - p.2) := continuous_fst.sub continuous_snd
  exact (hf.comp (continuous_snd.prodMk hc)).mul (hh.comp (hc.prodMk continuous_snd))

theorem spin (a b : ℕ) : Continuous (qS a b) :=
  reverse_prod (g_cont a) (g_cont b)

theorem orbit (a b : ℕ) : Continuous (orbital a b) := by
  apply diag (f := fun t u => cD a t u * mN b t u + cD b t u * mN a t u)
  exact ((cD_cont a).mul (mN_cont b)).add ((cD_cont b).mul (mN_cont a))

theorem transv (a b : ℕ) : Continuous (transverse a b) := by
  apply diag (f := fun t u => cD a t u * mD b t u)
  exact (cD_cont a).mul (mD_cont b)

end Joint

theorem Q_continuous (dim a b : ℕ) : Continuous (Q dim a b) := by
  have hd (n : ℕ) : Continuous (delta n) := (heat_cont (step_D_nn (n-1))).tr
  have hn (n : ℕ) : Continuous (nu n) := (heat_cont (step_N_nn (n-1))).tr
  have hl (n : ℕ) : Continuous (loss n) :=
    ((CEntries.const (D (n-1))).mul (heat_cont (step_D_nn (n-1)))).tr
  have ht : Continuous (qT a b) :=
    ((hn a).mul (hd b)).add ((hd a).mul (hn b))
  have hN : Continuous (qN a b) :=
    (((hn a).mul (hl b)).add ((hl a).mul (hn b))).div_const 4
  exact ((((Joint.spin a b).add ht).add hN).sub (Joint.orbit a b)).add
    (continuous_const.mul (Joint.transv a b))

#print axioms Q_continuous

end OneLoop
