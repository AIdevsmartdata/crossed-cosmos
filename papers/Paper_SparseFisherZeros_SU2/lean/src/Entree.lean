import CordeEntree
import Traces

/-! A single entry box controls all three cylinders at the same coupling.
The short side is 3m, the long side 4m. -/
namespace YM.TroisCylindres
open OneBox4
set_option autoImplicit false
set_option maxHeartbeats 650000

theorem entry40 {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {m : ℕ} (hm : 2 ≤ m) :
    twoU P (4*m) ≤ 40 * (4 * Real.log (P (3*m) (4*m) (4*m) (4*m)) -
      3 * Real.log (P (4*m) (4*m) (4*m) (4*m))) := by
  have h₃ : 2 ≤ 3*m := by omega
  have h₄ : 2 ≤ 4*m := by omega
  have h₈ : 2 ≤ 8*m := by omega
  have stretch {i j : ℕ} (hi : 2 ≤ i) (hj : 2 ≤ j) :
      Real.log (P (3*m) (8*m) i j) ≤ 2 * Real.log (P (3*m) (4*m) i j) := by
    have e : P (8*m) (3*m) i j ^ (4*m) ≤ P (4*m) (3*m) i j ^ (8*m) :=
      (h.power (3*m) i j).pow_le h₄ (by omega)
    rw [h.symm01 (8*m) (3*m) i j, h.symm01 (4*m) (3*m) i j] at e
    have L := Real.log_le_log (pow_pos (hp _ _ _ _ h₃ h₈ hi hj) (4*m)) e
    rw [Real.log_pow, Real.log_pow] at L
    have hm' : 0 < m := by omega
    apply le_of_mul_le_mul_left _ (show 0 < ((4*m : ℕ) : ℝ) by positivity)
    push_cast at L ⊢
    linear_combination L
  have d₀ := stretch h₄ h₄
  have d₁ := stretch h₈ h₄
  have d₂ := stretch h₈ h₈
  rw [h.symm12 (3*m) (4*m) (8*m) (4*m)] at d₁
  rw [h.symm12 (3*m) (4*m) (8*m) (8*m),
    h.symm23 (3*m) (8*m) (4*m) (8*m)] at d₂
  have chord {i j k : ℕ} (hi : 2 ≤ i) (hj : 2 ≤ j) (hk : 2 ≤ k) :
      5 * Real.log (P (4*m) i j k) ≤
        Real.log (P (8*m) i j k) + 4 * Real.log (P (3*m) i j k) :=
    corde_cinq (h.power i j k) (fun u hu => hp u i j k hu hi hj hk) hm
  have c₀ := chord h₄ h₄ h₄
  have c₁ := chord h₈ h₄ h₄
  have c₂ := chord h₈ h₈ h₄
  have c₃ := chord h₈ h₈ h₈
  rw [h.symm01 (4*m) (8*m) (4*m) (4*m)] at c₁
  rw [h.symm01 (4*m) (8*m) (8*m) (4*m),
    h.symm12 (8*m) (4*m) (8*m) (4*m)] at c₂
  rw [h.symm01 (4*m) (8*m) (8*m) (8*m),
    h.symm12 (8*m) (4*m) (8*m) (8*m),
    h.symm23 (8*m) (8*m) (4*m) (8*m)] at c₃
  have c₄ : 13 * Real.log (P (8*m) (8*m) (8*m) (8*m)) ≤
      5 * Real.log (P (16*m) (8*m) (8*m) (8*m)) +
        8 * Real.log (P (3*m) (8*m) (8*m) (8*m)) :=
    corde_treize (h.power (8*m) (8*m) (8*m))
      (fun u hu => hp u _ _ _ hu h₈ h₈ h₈) hm
  unfold twoU
  rw [show 2*(4*m) = 8*m by omega, show 4*(4*m) = 16*m by omega]
  linear_combination 24 * c₀ + 5 * c₁ + c₂ + 1 / 5 * c₃ + 1 / 40 * c₄ +
    32 * d₀ + 6 * d₁ + d₂

#print axioms entry40
end YM.TroisCylindres
