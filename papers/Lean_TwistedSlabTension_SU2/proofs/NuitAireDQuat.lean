import NuitAireA
import YM.Copies.L7.Carte

/-! A real four-component realization of the horizontal transports. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open PlanLean2 YM.Copies YM.Copies.L7 ChartRepresentation
open scoped Matrix.Norms.Frobenius Quaternion
set_option maxHeartbeats 650000

def quat (x : S.El) : ℍ[ℝ] := (isoSU2.symm x : ℍ[ℝ])
lemma quat_mul (x y : S.El) : quat (x*y) = quat x * quat y := by
  exact congrArg (fun z : unitary ℍ[ℝ] => (z:ℍ[ℝ])) (isoSU2.symm.map_mul x y)
lemma quat_inv (x : S.El) : quat x⁻¹ = star (quat x) := by
  change (isoSU2.symm x⁻¹ : ℍ[ℝ]) = _
  rw [map_inv]
  rfl
lemma quat_one : quat 1 = 1 := by
  change (isoSU2.symm 1 : ℍ[ℝ]) = _
  rw [map_one]
  rfl

lemma continuous_quat : Continuous quat := by
  haveI : CompactSpace (unitary ℍ[ℝ]) := by
    have he : (unitary ℍ[ℝ] : Set ℍ[ℝ]) = Metric.sphere 0 1 := by
      ext q
      rw [mem_sphere_zero_iff_norm]
      refine ⟨fun h => chartGroup_norm ⟨q,h⟩,fun h => ?_⟩
      refine Unitary.mem_iff.mpr ⟨?_,?_⟩
      · rw [Quaternion.star_mul_self,Quaternion.normSq_eq_norm_mul_self,h]; norm_num
      · rw [Quaternion.self_mul_star,Quaternion.normSq_eq_norm_mul_self,h]; norm_num
    apply isCompact_iff_compactSpace.mp
    rw [he]
    exact isCompact_sphere _ _
  have hc : Continuous isoSU2.toEquiv := chartToSU2_continuous
  exact continuous_subtype_val.comp (hc.homeoOfEquivCompactToT2.symm.continuous)

lemma half_quat (x : S.El) : half x = (quat x).re := by
  have ht := chartToSU2_trace (isoSU2.symm x)
  change (isoSU2 (isoSU2.symm x)).val.val.trace.re / 2 = (quat x).re at ht
  rw [MulEquiv.apply_symm_apply] at ht
  rw [half_eq]
  exact ht

def comp (q : ℍ[ℝ]) : Fin 4 → ℝ := ![q.re,q.imI,q.imJ,q.imK]
def vec (x : S.El) := comp (quat x)
def basis : Fin 4 → ℍ[ℝ] :=
  ![⟨1,0,0,0⟩,⟨0,1,0,0⟩,⟨0,0,1,0⟩,⟨0,0,0,1⟩]

lemma continuous_comp : Continuous comp := by
  apply continuous_pi
  intro i
  fin_cases i
  · exact Quaternion.continuous_re
  · exact Quaternion.continuous_imI
  · exact Quaternion.continuous_imJ
  · exact Quaternion.continuous_imK

theorem continuous_vec : Continuous vec := continuous_comp.comp continuous_quat

theorem norm_vec (x : S.El) : ∑ i, vec x i ^ 2 = 1 := by
  have he : ‖quat x‖ = 1 := chartGroup_norm (isoSU2.symm x)
  have hh : Quaternion.normSq (quat x) = 1 := by
    rw [Quaternion.normSq_eq_norm_mul_self,he,one_mul]
  rw [Quaternion.normSq_def'] at hh
  rw [Fin.sum_univ_four]
  exact hh

def rot (x y : S.El) : Matrix (Fin 4) (Fin 4) ℝ :=
  Matrix.of (fun i j => comp (quat x * basis j * star (quat y)) i)

theorem continuous_rot : Continuous (Function.uncurry rot) := by
  apply continuous_matrix
  intro i j
  change Continuous (fun p : S.El × S.El => comp (quat p.1 * basis j * star (quat p.2)) i)
  exact (continuous_apply i).comp (continuous_comp.comp
    (((continuous_quat.comp continuous_fst).mul continuous_const).mul
      ((continuous_quat.comp continuous_snd).star)))

#print axioms continuous_quat
#print axioms norm_vec
#print axioms continuous_rot
end Area.Wilson
