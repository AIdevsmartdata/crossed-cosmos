import NuitGazSpin

/-!
The signed winding number increases exactly on a seam crossing.
Its conjugation action is independent of the order of the two periods.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion Vide YM YM.Lattice YM.Copies Disk.Engine.Patch81
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side}

def wind (b : Site n) (z : Cover) (i : Fin 4) : ℤ :=
  (((b i).val:ℤ)+z i-((here b z) i).val) / (n.val:ℤ)

def carry (x : Site n) (i j : Fin 4) : ℤ := if i=j ∧ x i = -1 then 1 else 0

lemma wind_eq (b : Site n) (z : Cover) (i : Fin 4) :
    ((here b z) i).val + wind b z i * (n.val:ℤ) - (b i).val = z i := by
  have hh : (n.val:ℤ) ∣ ((b i).val:ℤ)+z i-((here b z) i).val := by
    apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mp
    rw [Int.cast_sub,Int.cast_add,Int.cast_natCast,Int.cast_natCast,
      ZMod.natCast_zmod_val,ZMod.natCast_zmod_val]
    change b i + (z i : Per n) - ((z i : Per n) + b i) = 0
    abel
  rw [wind,Int.ediv_mul_cancel hh]
  abel

lemma wind_lift (b x : Site n) (i : Fin 4) :
    wind b (Lattice.lift (x-b)) i = period b x i := by
  rw [wind,period,here,wrap_lift,sub_add_cancel]

lemma carry_eq (x : Site n) (i j : Fin 4) :
    ((x + step j : Site n) i).val + carry x i j * (n.val:ℤ) =
      (x i).val + if i=j then (1:ℤ) else 0 := by
  by_cases h : i = j
  · subst j
    have hu := (x i).val_lt
    by_cases hn : (x i).val + 1 < n.val
    · have he : (x i + 1).val = (x i).val+1 := by
        rw [show x i + 1 = (((x i).val + 1:ℕ) : Per n) by simp,ZMod.val_natCast_of_lt hn]
      have ht : x i ≠ -1 := by
        intro hz
        rw [hz,neg_add_cancel,ZMod.val_zero] at he
        omega
      simp only [Pi.add_apply,step_apply,if_true,he,carry,ht,and_false,if_false,zero_mul,add_zero]
      exact Nat.cast_add_one _
    · have hv : (x i).val + 1 = n.val := by omega
      have hw : x i + 1 = 0 := by
        rw [show x i + 1 = (((x i).val + 1:ℕ) : Per n) by simp,hv]
        exact ZMod.natCast_self n.val
      have hz := eq_neg_of_add_eq_zero_left hw
      have hc : carry x i i = 1 := if_pos ⟨rfl,hz⟩
      simp only [Pi.add_apply,step_apply,if_true,hw,ZMod.val_zero,Nat.cast_zero,hc,one_mul,zero_add]
      exact_mod_cast hv.symm
  · simp [carry,step_apply,h]

lemma wind_step (b : Site n) (z : Cover) (i j : Fin 4) :
    wind b (z+step j) i = wind b z i + carry (here b z) i j := by
  have he := wind_eq b (z+step j) i
  rw [here_step,Pi.add_apply z,step_apply] at he
  apply mul_right_cancel₀ (show (n.val:ℤ) ≠ 0 by positivity)
  rw [add_mul]
  linarith only [he,wind_eq b z i,carry_eq (here b z) i j]

lemma central (s : Disk.Wilson.Bit) : MulAut.conj (center s) = 1 := by
  apply MulEquiv.ext
  intro u
  change center s * u * (center s)⁻¹ = u
  rw [center_comm,mul_inv_cancel_right]

lemma gcomm : Commute (MulAut.conj gi) (MulAut.conj gj) := by
  have he : gi * gj = center 1 * (gj * gi) := by
    apply Subtype.ext
    change qI*qJ = (center 1 : ℍ[ℝ]) * (qJ*qI)
    rw [center_one,qIJ,qJI,neg_mul_neg,one_mul]
  unfold Commute SemiconjBy
  rw [← map_mul,he,map_mul,central,one_mul,map_mul]

def cycles (b : Site n) (z : Cover) : MulAut U :=
  MulAut.conj (gi ^ wind b z 0 * gj ^ wind b z 1)

lemma cycles_step (b : Site n) (z : Cover) (j : Fin 4) :
    cycles b (z+step j) = cycles b z * MulAut.conj (vac (here b z,j)) := by
  simp only [cycles,wind_step,map_mul,map_zpow,zpow_add]
  by_cases hi : j = 0
  · subst j
    by_cases h : here b z 0 = -1
    · simp [carry,vac,h,gamma_zero,mul_assoc]
      rw [(gcomm.zpow_right _).eq]
    · simp [carry,vac,h]
  by_cases hj : j = 1
  · subst j
    by_cases h : here b z 1 = -1 <;> simp [carry,vac,h,gamma_one,mul_assoc]
  have hk : 2 ≤ j := by omega
  simp [carry,Ne.symm hi,Ne.symm hj,vac,gamma_short hk]

#print axioms cycles_step
end Disk.Quat.Frame
