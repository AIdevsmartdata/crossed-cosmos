import UB_Position
import UB_Comparison

/-!
Derive the displacement law and the exact sum rule by rotating one
trace. This needs the two generator equations but no semigroup law.
-/

noncomputable section
open scoped Matrix Interval

namespace OneLoop
namespace FluxPath

variable {m : ℕ}

def pair (U : ℝ → Sq m) (t : ℝ) (W X : Sq m) (s : ℝ) : ℝ :=
  Matrix.trace (W * U s * X * U (t - s))

structure Flow (H : Sq m) (U : ℝ → Sq m) : Prop where
  zero : U 0 = 1
  left : ∀ s : ℝ, 0 ≤ s → MatDeriv U (-(H * U s)) s
  right : ∀ s : ℝ, 0 ≤ s → MatDeriv U (-(U s * H)) s

variable {H : Sq m} {U : ℝ → Sq m} {t s : ℝ}

theorem reflected {Z : Sq m} (h : MatDeriv U (-Z) (t - s)) :
    MatDeriv (fun x => U (t-x)) Z s := by
  intro i j
  simpa only [Function.comp_def, Matrix.neg_apply, mul_neg, mul_one, neg_neg] using
    (h i j).comp s ((hasDerivAt_id' s).const_sub t)

theorem second (f : Flow H U) (hs : s ∈ Set.Icc 0 t) (W X : Sq m) :
    HasDerivAt (pair U t W X) (pair U t W (X * H - H * X) s) s := by
  have der := (((MatDeriv.const W s).mul (f.right s hs.1)).right X).mul
    (reflected (f.left (t-s) (sub_nonneg.mpr hs.2)))
  have he : Matrix.trace
      ((0 * U s + W * -(U s * H)) * X * U (t-s) + W * U s * X * (H * U (t-s))) =
      pair U t W (X * H - H * X) s := by
    simp only [pair, zero_mul, zero_add, Matrix.mul_neg, Matrix.neg_mul,
      Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc]
    congr 1
    abel
  rw [← he]
  exact der.tr

theorem first (f : Flow H U) (hs : s ∈ Set.Icc 0 t) (W X : Sq m) :
    HasDerivAt (pair U t W X) (pair U t (H * W - W * H) X s) s := by
  have der := (((MatDeriv.const W s).mul (f.left s hs.1)).right X).mul
    (reflected (f.right (t-s) (sub_nonneg.mpr hs.2)))
  have he : Matrix.trace
      ((0 * U s + W * -(H * U s)) * X * U (t-s) + W * U s * X * (U (t-s) * H)) =
      pair U t (H * W - W * H) X s := by
    rw [Matrix.trace_add, ← Matrix.mul_assoc (W * U s * X) (U (t-s)) H,
      Matrix.trace_mul_comm _ H]
    simp only [pair, zero_mul, zero_add, Matrix.mul_neg, Matrix.neg_mul, Matrix.sub_mul,
      Matrix.trace_sub, Matrix.trace_neg, Matrix.mul_assoc]
    abel
  rw [← he]
  exact der.tr

theorem midpoint (f : Flow H U) (ht : 0 ≤ t) (X : Sq m) :
    pair U t X (X * H - H * X) (t/2) = 0 := by
  have hs : t / 2 ∈ Set.Icc 0 t := by constructor <;> linarith
  have h := (second f hs X X).unique (first f hs X X)
  have he : pair U t (H * X - X * H) X (t/2) = -pair U t X (X * H - H * X) (t/2) := by
    unfold pair
    rw [show t-t/2=t/2 by ring, ← neg_sub, Matrix.neg_mul, Matrix.neg_mul, Matrix.neg_mul,
      Matrix.trace_neg, Matrix.mul_assoc _ X (U (t/2)),
      Matrix.trace_mul_comm _ (X * U (t/2))]
    simp only [Matrix.mul_assoc]
  linarith

theorem current_deriv (f : Flow H U) (hs : s ∈ Set.Icc 0 t)
    (hx : posMat m * H - H * posMat m = J m) :
    HasDerivAt (pair U t (posMat m) (J m)) (corr (U s) (U (t-s))) s := by
  have h := first f hs (posMat m) (J m)
  rw [← neg_sub, hx] at h
  unfold corr
  rw [J_skew]
  exact h

theorem displ_deriv (f : Flow H U) (hs : s ∈ Set.Icc 0 t)
    (hx : posMat m * H - H * posMat m = J m) :
    HasDerivAt (fun x => displacement (U x) (U (t-x)))
      (-2 * pair U t (posMat m) (J m) s) s := by
  have h₁ := second f hs (posMat m ^ 2) 1
  have h₂ := first f hs 1 (posMat m ^ 2)
  have h₃ := second f hs (posMat m) (posMat m)
  rw [hx] at h₃
  have h := (h₁.add h₂).sub (h₃.const_mul 2)
  have he : (fun x => displacement (U x) (U (t-x))) =
      pair U t (posMat m ^ 2) 1 + pair U t 1 (posMat m ^ 2) -
        (fun x => 2 * pair U t (posMat m) (posMat m) x) :=
    funext fun x => displacement_trace _ _
  rw [he]
  simp only [pair, Matrix.one_mul, Matrix.mul_one, sub_self,
    zero_mul, mul_zero, Matrix.trace_zero, zero_add, zero_sub, neg_mul] at h ⊢
  exact h

theorem motion (f : Flow H U) (ht : 0 ≤ t)
    (hx : posMat m * H - H * posMat m = J m)
    (hc : Continuous (fun x => corr (U x) (U (t-x)))) :
    Motion (fun x => displacement (U x) (U (t-x)))
      (fun x => corr (U x) (U (t-x))) t := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [f.zero, displacement_one_left]
  · intro u _
    dsimp only
    rw [sub_sub_cancel, displacement_comm]
  · intro u hu
    have hmid := midpoint f ht (posMat m)
    rw [hx] at hmid
    have he : (∫ x in u..t/2, corr (U x) (U (t-x))) =
        pair U t (posMat m) (J m) (t/2) - pair U t (posMat m) (J m) u := by
      refine intervalIntegral.integral_eq_sub_of_hasDerivAt
        (f := pair U t (posMat m) (J m)) (fun x h => current_deriv f ?_ hx)
        (hc.intervalIntegrable _ _)
      change x ∈ Set.Icc (min u (t / 2)) (max u (t / 2)) at h
      exact ⟨(le_min hu.1 (by linarith : 0 ≤ t / 2)).trans h.1,
        h.2.trans (max_le hu.2 (by linarith))⟩
    rw [he, hmid, zero_sub, mul_neg, ← neg_mul]
    exact displ_deriv f hu hx

theorem total (f : Flow H U) (ht : 0 ≤ t)
    (hx : posMat m * H - H * posMat m = J m)
    (hc : Continuous (fun x => corr (U x) (U (t-x)))) :
    (∫ x in (0:ℝ)..t, corr (U x) (U (t-x))) = Matrix.trace (A m * U t) := by
  have he : (∫ x in (0:ℝ)..t, corr (U x) (U (t-x))) =
      pair U t (posMat m) (J m) t - pair U t (posMat m) (J m) 0 := by
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := pair U t (posMat m) (J m)) (fun x h => current_deriv f ?_ hx)
      (hc.intervalIntegrable _ _)
    rwa [Set.uIcc_of_le ht] at h
  rw [he]
  simp only [pair, f.zero, sub_self, sub_zero, Matrix.mul_one]
  rw [Matrix.trace_mul_comm _ (J m), ← J_pos m, Matrix.sub_mul, Matrix.trace_sub,
    Matrix.mul_assoc (J m)]

theorem flow_D (m : ℕ) (h : KernelODE m) : Flow (D m) (UD m) := by
  refine ⟨heat_zero _, fun s hs => (h s hs).1, ?_⟩
  intro s hs
  rw [UD_comm m hs]
  exact (h s hs).1

theorem flow_N (m : ℕ) (h : KernelODE m) : Flow (N m) (UN m) := by
  refine ⟨heat_zero _, ?_, fun s hs => (h s hs).2⟩
  intro s hs
  have he : UN m s * N m = N m * UN m s :=
    heat_intertwine (step_N_nn m) (step_N_nn m) (N m) rfl hs
  rw [← he]
  exact (h s hs).2

end FluxPath
end OneLoop
