import UB_One

/-!
Differentiating the shifted heat series.

Only the scalar exponential is used. Put T = 3I - H. The k+1 term of
exp(tT) has derivative t^k T^(k+1)/k!. For |t| < R the absolute value
of this derivative is bounded by the same expression at R, since T
has nonnegative entries. The majorant sums to T exp(RT) entrywise.
This proves an ordinary two-sided derivative even at t = 0.
-/

noncomputable section

open scoped Matrix

namespace OneLoop

namespace HeatODE

variable {m : ℕ}

private def term (H : Sq m) (i j : Fin m) (k : ℕ) (x : ℝ) : ℝ :=
  x ^ k / (k.factorial : ℝ) * (step H ^ k) i j

private def slope (H : Sq m) (i j : Fin m) (k : ℕ) (x : ℝ) : ℝ :=
  x ^ k / (k.factorial : ℝ) * (step H ^ (k + 1)) i j

private def bare (H : Sq m) (x : ℝ) : Sq m :=
  fun i j => ∑' k : ℕ, term H i j k x

private theorem heat_eq (H : Sq m) (x : ℝ) :
    heat H x = Real.exp (-3 * x) • bare H x := by
  ext i j
  rw [Matrix.smul_apply, smul_eq_mul]
  unfold heat bare
  rw [← tsum_mul_left]
  exact tsum_congr fun k => by rw [coeff, term, mul_assoc]

private theorem term_summable_pos {H : Sq m} (h : NonnegEntries (step H))
    (i j : Fin m) {x : ℝ} (hx : 0 ≤ x) : Summable (fun k => term H i j k x) := by
  have he : Real.exp (3 * x) * Real.exp (-3 * x) = 1 := by
    rw [← Real.exp_add, show 3 * x + -3 * x = 0 by ring, Real.exp_zero]
  refine ((heat_series h hx i j).summable.mul_left (Real.exp (3 * x))).congr ?_
  intro k
  change Real.exp (3 * x) * (coeff x k * (step H ^ k) i j) = term H i j k x
  rw [coeff, term, ← mul_assoc, ← mul_assoc, he, one_mul]

private theorem term_summable {H : Sq m} (h : NonnegEntries (step H))
    (i j : Fin m) (x : ℝ) : Summable (fun k => term H i j k x) := by
  refine Summable.of_norm_bounded (term_summable_pos h i j (abs_nonneg x)) ?_
  intro k
  unfold term
  rw [Real.norm_eq_abs, abs_mul, abs_div, abs_pow,
    abs_of_nonneg (Nat.cast_nonneg k.factorial : 0 ≤ (k.factorial : ℝ)),
    abs_of_nonneg (pow_nn h k i j)]

private theorem slope_sum {H : Sq m} (h : NonnegEntries (step H))
    (i j : Fin m) (x : ℝ) :
    HasSum (fun k => slope H i j k x) ((step H * bare H x) i j) := by
  have hs : HasSum (fun k : ℕ => ∑ l, step H i l * term H l j k x)
      ((step H * bare H x) i j) := by
    rw [Matrix.mul_apply]
    apply hasSum_sum
    intro l _
    exact (term_summable h l j x).hasSum.mul_left _
  apply hs.congr_fun
  intro k
  rw [slope, pow_succ', Matrix.mul_apply, Finset.mul_sum]
  exact Finset.sum_congr rfl fun l _ => by unfold term; ring

private theorem term_deriv (H : Sq m) (i j : Fin m) (k : ℕ) (x : ℝ) :
    HasDerivAt (term H i j (k + 1)) (slope H i j k x) x := by
  have he :
      slope H i j k x =
        (((k + 1 : ℕ) : ℝ) * x ^ (k + 1 - 1) / ((k + 1).factorial : ℝ)) *
          (step H ^ (k + 1)) i j := by
    unfold slope
    rw [Nat.add_sub_cancel, Nat.factorial_succ, Nat.cast_mul]
    have hn : ((k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
    have hf : (k.factorial : ℝ) ≠ 0 := by positivity
    field_simp <;> ring
  rw [he]
  exact ((hasDerivAt_pow (k + 1) x).div_const _).mul_const _

private theorem slope_le {H : Sq m} (h : NonnegEntries (step H))
    (i j : Fin m) (k : ℕ) {x R : ℝ} (hx : |x| ≤ R) :
    ‖slope H i j k x‖ ≤ slope H i j k R := by
  unfold slope
  rw [Real.norm_eq_abs, abs_mul, abs_div, abs_pow,
    abs_of_nonneg (Nat.cast_nonneg k.factorial : 0 ≤ (k.factorial : ℝ)),
    abs_of_nonneg (pow_nn h (k + 1) i j)]
  exact mul_le_mul_of_nonneg_right
    (div_le_div_of_nonneg_right (pow_le_pow_left₀ (abs_nonneg x) hx k) (Nat.cast_nonneg _))
    (pow_nn h (k + 1) i j)

private theorem add_constant {H : Sq m} (h : NonnegEntries (step H))
    (i j : Fin m) (x : ℝ) :
    (∑' k : ℕ, term H i j (k + 1) x) + (1 : Sq m) i j = bare H x i j := by
  have hs := (hasSum_nat_add_iff' (f := fun k => term H i j k x) 1).mpr
    (term_summable h i j x).hasSum
  rw [hs.tsum_eq, Finset.sum_range_one]
  have h0 : term H i j 0 x = (1 : Sq m) i j := by simp [term]
  rw [h0, sub_add_cancel] <;> rfl

private theorem bare_deriv {H : Sq m} (h : NonnegEntries (step H))
    (i j : Fin m) (x : ℝ) :
    HasDerivAt (fun y => bare H y i j) ((step H * bare H x) i j) x := by
  let R : ℝ := |x| + 1
  have hx : x ∈ Set.Ioo (-R) R := by
    have he : |x| < R := by dsimp [R]; linarith
    exact abs_lt.mp he
  have htail : Summable (fun k : ℕ => term H i j (k + 1) x) :=
    (summable_nat_add_iff (f := fun k => term H i j k x) 1).mpr (term_summable h i j x)
  have hd := hasDerivAt_tsum_of_isPreconnected
    (g := fun k => term H i j (k + 1)) (g' := slope H i j)
    (slope_sum h i j R).summable isOpen_Ioo isPreconnected_Ioo
    (fun k y _ => term_deriv H i j k y)
    (fun k y hy => slope_le h i j k (abs_le.mpr ⟨hy.1.le, hy.2.le⟩))
    hx htail hx
  have hf : (fun y => (∑' k : ℕ, term H i j (k + 1) y) + (1 : Sq m) i j) =
      fun y => bare H y i j := funext (add_constant h i j)
  rw [← hf, ← (slope_sum h i j x).tsum_eq]
  exact hd.add_const _

/-- Entrywise heat equation in the order H times the heat matrix. -/
theorem left {H : Sq m} (h : NonnegEntries (step H)) (x : ℝ) :
    MatDeriv (heat H) (-(H * heat H x)) x := by
  intro i j
  have hd := (((hasDerivAt_id' x).const_mul (-3 : ℝ)).exp).mul (bare_deriv h i j x)
  have hf : (fun y => heat H y i j) =
      fun y => Real.exp (-3 * y) * bare H y i j := by
    funext y
    rw [heat_eq, Matrix.smul_apply, smul_eq_mul]
  rw [hf, heat_eq, Matrix.mul_smul, Matrix.neg_apply, Matrix.smul_apply, smul_eq_mul]
  convert hd using 1 <;> try rfl
  simp only [step, Matrix.sub_mul, Matrix.add_mul, Matrix.one_mul,
    Matrix.sub_apply, Matrix.add_apply]
  ring

/-- The order on the Neumann side follows by the previously established
intertwining with the generator itself. -/
theorem right {H : Sq m} (h : NonnegEntries (step H)) {x : ℝ} (hx : 0 ≤ x) :
    MatDeriv (heat H) (-(heat H x * H)) x := by
  rw [heat_intertwine h h H rfl hx]
  exact left h x

/-- Continuity on the full real line, including the times outside
the physical segment used by the continuity fields of SideData. -/
theorem continuous_entry {H : Sq m} (h : NonnegEntries (step H)) (i j : Fin m) :
    Continuous (fun t => heat H t i j) :=
  continuous_iff_continuousAt.mpr fun t => (left h t i j).continuousAt

theorem continuous_UD (m : ℕ) (i j : Fin m) : Continuous (fun t => UD m t i j) :=
  continuous_entry (step_D_nn m) i j

theorem continuous_UN (m : ℕ) (i j : Fin (m + 1)) : Continuous (fun t => UN m t i j) :=
  continuous_entry (step_N_nn m) i j

end HeatODE

/-- Removes the heat-equation assumption from the one-dimensional
lemmas of UB_One, for all numbers m of interior sites. -/
theorem kernelODE (m : ℕ) : KernelODE m := by
  intro u hu
  exact ⟨HeatODE.left (step_D_nn m) u, HeatODE.right (step_N_nn m) hu⟩

#print axioms kernelODE

end OneLoop
