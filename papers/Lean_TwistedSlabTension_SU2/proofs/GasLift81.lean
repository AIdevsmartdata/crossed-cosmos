import GasPositive
import YM.Copies.Arrivee

/-!
# Flat lifts for the untwisted long plane of the 81 copies

The first pair of Pauli operators anticommutes. Two quaternion units in
each copy cancel that sign. The third operator contains X on the second
Pauli factor and hence commutes with the first pair. Constant colours
allow arbitrary sheet translations on the last two axes.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR

open YM.Lattice YM.Wilson YM.Copies
open scoped Matrix.Norms.Frobenius

/-- Finite data of S₀, including the second Pauli shift on axis 2
in the zero-based numbering. -/
def gasHol81 (u v : Om) : Axis → Fin3 Om :=
  ![(0,(1,0),0), (0,0,(1,0)), (u,(0,1),0), (v,0,0)]

private def gasI81 : S.El := by
  have h : SU2.A ∈ unitary SU2.M := by
    apply Matrix.mem_unitaryGroup_iff.mpr
    change SU2.A * star SU2.A = (1 : SU2.M)
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [Matrix.star_eq_conjTranspose, SU2.A, Matrix.mul_apply,
        Fin.sum_univ_two]
  refine ⟨⟨SU2.A,h⟩,?_⟩
  change SU2.A.det = 1
  rw [Matrix.det_fin_two]
  simp [SU2.A]

private def gasJ81 : S.El := by
  have h : SU2.B ∈ unitary SU2.M := by
    apply Matrix.mem_unitaryGroup_iff.mpr
    change SU2.B * star SU2.B = (1 : SU2.M)
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [Matrix.star_eq_conjTranspose, SU2.B, Matrix.mul_apply,
        Fin.sum_univ_two]
  refine ⟨⟨SU2.B,h⟩,?_⟩
  change SU2.B.det = 1
  rw [Matrix.det_fin_two]
  simp [SU2.B]

private lemma gasAnti81 :
    S.mat gasI81 * S.mat gasJ81 = -(S.mat gasJ81 * S.mat gasI81) := by
  change SU2.A * SU2.B = -(SU2.B * SU2.A)
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [SU2.A, SU2.B, Matrix.mul_apply, Fin.sum_univ_two]

private def gasColour81 : Axis → S.El := ![gasI81,gasJ81,1,1]

/-- Product formula of Copies.Groupe.T_mul with the sign kept explicit. -/
private lemma gasTmul81 (x y : S.El) (a a' : Om) (α α' γ γ' : V) :
    T Om (fun _ => x) a α γ * T Om (fun _ => y) a' α' γ' =
      ρ Om (J0 (fun _ : Om => (sgn γ α' : ℂ) • (S.mat x * S.mat y)) *
        B (a+a') (α+α') (γ+γ')) := by
  unfold T
  rw [← map_mul]
  apply congrArg (ρ Om)
  calc
    _ = J0 (fun _ : Om => S.mat x) * (B a α γ * J0 (fun _ : Om => S.mat y)) *
        B a' α' γ' := by simp only [mul_assoc]
    _ = J0 (fun _ : Om => S.mat x) * J0 (fun _ : Om => S.mat y) *
        (B a α γ * B a' α' γ') := by rw [B_J]; simp only [mul_assoc]
    _ = _ := by
      rw [B_B, mul_smul_comm, ← smul_mul_assoc, ← map_mul, J0_smul] <;> rfl

set_option maxHeartbeats 1400000 in
private lemma gasColourSign81 (u v : Om) (i j : Axis) :
    (sgn (gasHol81 u v i).2.2 (gasHol81 u v j).2.1 : ℂ) •
      (S.mat (gasColour81 i) * S.mat (gasColour81 j)) =
    (sgn (gasHol81 u v j).2.2 (gasHol81 u v i).2.1 : ℂ) •
      (S.mat (gasColour81 j) * S.mat (gasColour81 i)) := by
  have hz : ∀ γ : V, sgn γ 0 = 1 := by decide
  have hx : sgn (1,0) (1,0) = -1 := by decide
  have hy : sgn (1,0) (0,1) = 1 := by decide
  fin_cases i <;> fin_cases j <;>
    simp [gasHol81, gasColour81, sgn_zero, hz, hx, hy, S.mat_one, gasAnti81]

def gasPeriods81 (u v : Om) (i : Axis) : (groupe Om).El :=
  elt (fun _ => gasColour81 i) (gasHol81 u v i)

set_option maxHeartbeats 1400000 in
theorem gasPeriods81_comm (u v : Om) (i j : Axis) :
    gasPeriods81 u v i * gasPeriods81 u v j =
      gasPeriods81 u v j * gasPeriods81 u v i := by
  apply mt_inj Om
  unfold gasPeriods81
  rw [mt_mul, mt_mul, mt_elt, mt_elt, gasTmul81, gasTmul81,
    add_comm (gasHol81 u v i).1 (gasHol81 u v j).1,
    add_comm (gasHol81 u v i).2.1 (gasHol81 u v j).2.1,
    add_comm (gasHol81 u v i).2.2 (gasHol81 u v j).2.2,
    gasColourSign81 u v i j]

theorem gasFlatLift81 (u v : Om) (s : Side) :
    GasFlatLift (G := groupe Om) (proj Om) {fun i => cls Om (gasHol81 u v i)} s := by
  refine gasFlatLift_of_commuting (G := groupe Om) (gasPeriods81 u v)
    (fun i j _ => gasPeriods81_comm u v i j) ?_ s
  apply Set.mem_singleton_iff.mpr
  funext i
  exact proj_elt Om _ _

end YM.PhysicalNext.Repeat.ClearanceR

