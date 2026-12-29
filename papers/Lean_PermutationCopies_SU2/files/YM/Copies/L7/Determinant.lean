import Mathlib
/- Gauge determinant on rectangular real matrices.
Algebraic identities. -/
noncomputable section
namespace YM.Copies.L7

-- Sylvester identity for the gauge projector. Use Matrix.det_one_add_mul_comm and
-- DᵀD = L0 to move the determinant to the smaller space. Left inverse h suffices.
theorem gauge_det_update {A B : Type} [Fintype A] [Fintype B] [DecidableEq A] [DecidableEq B]
    (D : Matrix A B ℝ) (P : Matrix B B ℝ) (h : P * (D.transpose * D) = 1) :
    (1 + D * (1-P) * D.transpose).det = (D.transpose * D).det := by
  calc
    (1 + D * (1-P) * D.transpose).det
        = (1 + D * ((1-P) * D.transpose)).det := by
          rw [Matrix.mul_assoc]
    _ = (1 + ((1-P) * D.transpose) * D).det :=
      Matrix.det_one_add_mul_comm D ((1-P) * D.transpose)
    _ = (1 + (1-P) * (D.transpose * D)).det := by
      simp only [Matrix.mul_assoc]
    _ = (D.transpose * D).det := by
      rw [sub_mul, one_mul, h]
      abel


-- Factor Q + DDᵀ as B*(1+D*(1-P)*Dᵀ). Then take determinants. Use associativity.
theorem gauge_det_lap {A B : Type} [Fintype A] [Fintype B] [DecidableEq A] [DecidableEq B]
    (D : Matrix A B ℝ) (P : Matrix B B ℝ) (Q : Matrix A A ℝ)
    (hB : (Q + D*P*D.transpose)*D = D)
    (hd : (1 + D*(1-P)*D.transpose).det = (D.transpose*D).det) :
    (Q+D*D.transpose).det = (Q+D*P*D.transpose).det * (D.transpose*D).det := by
  have hfactor :
      (Q + D * P * D.transpose) * (1 + D * (1 - P) * D.transpose) =
        Q + D * D.transpose := by
    calc
      (Q + D * P * D.transpose) * (1 + D * (1 - P) * D.transpose) =
          (Q + D * P * D.transpose) +
            (((Q + D * P * D.transpose) * D) * (1 - P) * D.transpose) := by
              simp only [Matrix.mul_add, Matrix.mul_one, Matrix.mul_assoc]
      _ = (Q + D * P * D.transpose) + D * (1 - P) * D.transpose := by
            rw [hB]
      _ = Q + D * D.transpose := by
            simp only [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_one, Matrix.mul_assoc]
            abel
  calc
    (Q + D * D.transpose).det =
        ((Q + D * P * D.transpose) *
          (1 + D * (1 - P) * D.transpose)).det := by rw [hfactor]
    _ = (Q + D * P * D.transpose).det * (D.transpose * D).det := by
          rw [Matrix.det_mul, hd]


variable {A B C : Type} [Fintype A] [Fintype B] [Fintype C]
  [DecidableEq A] [DecidableEq B]

/-- D is the covariant gradient, F the linearized curvature. No basis
of transverse modes is needed. P is the inverse of the scalar Laplacian. -/
theorem det_gauge_split (D : Matrix A B ℝ) (F : Matrix C A ℝ)
    (Q : Matrix C C ℝ) (P : Matrix B B ℝ)
    (hflat : F * D = 0) (hinv : P * (D.transpose * D) = 1) :
    (F.transpose * Q * F + D * D.transpose).det =
      (F.transpose * Q * F + D * P * D.transpose).det * (D.transpose * D).det := by
  refine gauge_det_lap D P _ ?_ (gauge_det_update D P hinv)
  rw [Matrix.add_mul, Matrix.mul_assoc (F.transpose * Q), hflat, Matrix.mul_zero,
      zero_add, Matrix.mul_assoc (D * P), Matrix.mul_assoc, hinv, Matrix.mul_one]

/-- Normalization in logarithms, retaining the two central gauges and all
four flat classes. The dimensions are 3V and 12V. -/
theorem four_classes_log (V w z d₀ d₁ dB : ℝ)
    (h0 : 0 < d₀) (hB : 0 < dB) (hdet : d₁ = dB * d₀) :
    4 * (Real.exp (-4*V*w + (12*V/2)*z - (1/2)*Real.log dB) /
      (2 * Real.exp (-V*w + (3*V/2)*z - (1/2)*Real.log d₀))) =
    2 * Real.exp (V*(-3*w+(9/2)*z) + Real.log d₀ - (1/2)*Real.log d₁) := by
  rw [hdet, Real.log_mul hB.ne' h0.ne']
  rw [show V*(-3*w+(9/2)*z) + Real.log d₀ - (1/2)*(Real.log dB+Real.log d₀) =
    (-4*V*w+(12*V/2)*z-(1/2)*Real.log dB) -
    (-V*w+(3*V/2)*z-(1/2)*Real.log d₀) by ring]
  conv_rhs => rw [Real.exp_sub]
  field_simp
  <;> ring

#print axioms det_gauge_split
#print axioms four_classes_log
end YM.Copies.L7

namespace YM.Copies.L7

-- From a uniform lower bound on DᵀD obtain positivity. Use Matrix.PosDef of the Gram matrix, or mulVec and injective.
theorem gauge_gram_pos {A B : Type} [Fintype A] [Fintype B] [DecidableEq A] [DecidableEq B]
    (D : Matrix A B ℝ) (h : Function.Injective D.mulVec) :
    0 < (D.transpose * D).det := by
  classical
  have hdot (v : B → ℝ) (w : A → ℝ) :
      dotProduct v (D.transpose.mulVec w) = dotProduct (D.mulVec v) w := by
    simp only [dotProduct, Matrix.mulVec, Matrix.transpose_apply, Finset.mul_sum,
      Finset.sum_mul]
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro i hi
    apply Finset.sum_congr rfl
    intro j hj
    ring
  have hpos : (D.transpose * D).PosDef := by
    refine ⟨?_, ?_⟩
    · have htrans : (D.transpose * D).transpose = D.transpose * D := by
        rw [Matrix.transpose_mul, Matrix.transpose_transpose]
      change (D.transpose * D).transpose.map (starRingEnd ℝ) = D.transpose * D
      rw [htrans]
      ext i j
      simp
    · intro x hx
      have hDx : D.mulVec (x : B → ℝ) ≠ 0 := by
        intro hzero
        apply hx
        have hxf : (x : B → ℝ) = 0 := by
          apply h
          simpa using hzero
        ext i
        simpa using congrFun hxf i
      have hquad :
          x.sum (fun i xi => x.sum (fun j xj =>
            star xi * (D.transpose * D) i j * xj)) =
            dotProduct (D.mulVec (x : B → ℝ)) (D.mulVec (x : B → ℝ)) := by
        calc
          _ = dotProduct (x : B → ℝ) ((D.transpose * D).mulVec (x : B → ℝ)) := by
            simp [Finsupp.sum_fintype, Matrix.mulVec, dotProduct, Finset.mul_sum,
              mul_assoc]
          _ = _ := by
            rw [← Matrix.mulVec_mulVec]
            exact hdot _ _
      rw [hquad]
      have hsum : 0 < ∑ i, (D.mulVec (x : B → ℝ) i) ^ 2 := by
        obtain ⟨i, hi⟩ := Function.ne_iff.mp hDx
        have hi' : D.mulVec (x : B → ℝ) i ≠ 0 := by simpa using hi
        refine Finset.sum_pos' (fun j _ => sq_nonneg (D.mulVec (x : B → ℝ) j)) ?_
        exact ⟨i, Finset.mem_univ i, by
          simpa [pow_two] using (mul_self_pos.mpr hi')⟩
      simpa [dotProduct, pow_two] using hsum
  exact hpos.det_pos

theorem gauge_log_det {A B C : Type} [Fintype A] [Fintype B] [Fintype C]
    [DecidableEq A] [DecidableEq B] (D : Matrix A B ℝ) (F : Matrix C A ℝ)
    (Q : Matrix C C ℝ) (hflat : F * D = 0) (hinj : Function.Injective D.mulVec)
    (h1 : 0 < (F.transpose * Q * F + D * D.transpose).det) :
    let L₀ := D.transpose * D
    let H := F.transpose * Q * F + D * L₀⁻¹ * D.transpose
    0 < H.det ∧ Real.log H.det =
      Real.log (F.transpose * Q * F + D * D.transpose).det - Real.log L₀.det := by
  let L₀ := D.transpose * D
  let H := F.transpose * Q * F + D * L₀⁻¹ * D.transpose
  have h0 := gauge_gram_pos D hinj
  have hdet := det_gauge_split D F Q L₀⁻¹ hflat (Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr h0.ne'))
  have hB : 0 < H.det := by
    rw [hdet] at h1
    exact pos_of_mul_pos_left h1 h0.le
  refine ⟨hB, ?_⟩
  rw [hdet, Real.log_mul hB.ne' h0.ne']
  exact (add_sub_cancel_right _ _).symm

#print axioms gauge_log_det
end YM.Copies.L7
