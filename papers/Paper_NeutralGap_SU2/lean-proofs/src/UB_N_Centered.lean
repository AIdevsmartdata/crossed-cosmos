import UB_N_Gap

/-!
The contraction of the centered second moment on invariant functions
implies the required bound on the quadratic form, by Cauchy–Schwarz.
-/

noncomputable section
namespace Neutral

variable {X : Type} [Fintype X]

namespace Chain

theorem E_center_pair (M : Chain X) (f g : X → ℝ) :
    M.E (fun x => (f x - M.E f) * (g x - M.E g)) =
      M.E (fun x => f x * g x) - M.E f * M.E g := by
  calc
    _ = M.E (fun x => (f x * g x - M.E f * g x) - M.E g * f x + M.E f * M.E g) :=
      M.E_congr fun _ => by ring
    _ = _ := by
      rw [M.E_add, M.E_sub, M.E_sub, M.E_smul, M.E_smul, M.E_const]
      ring

theorem E_center_sq (M : Chain X) (u : X → ℝ) :
    M.E (fun x => (u x - M.E u)^2) = M.E (fun x => u x ^ 2) - (M.E u)^2 := by
  simpa only [sq] using M.E_center_pair u u

end Chain

theorem Gap.of_second {M : Chain X} {r : X → X → Prop} {a : ℝ}
    (nonneg : 0 ≤ a) (lt : a < 1)
    (stable : ∀ u, Fixed r u → Fixed r (M.P u))
    (second : ∀ u, Fixed r u → M.E (fun x => (M.P u x - M.E u)^2) ≤
      a^2 * M.E (fun x => (u x - M.E u)^2)) :
    Gap M r a := by
  refine ⟨nonneg, lt, stable, second, ?_⟩
  intro u hu
  let v := fun x => u x - M.E u
  let w := fun x => M.P u x - M.E u
  have hp := M.E_sq_nonneg v
  have h : M.E (fun x => v x * w x) ≤ a * M.E (fun x => v x ^ 2) := by
    refine le_of_sq_le_sq ?_ (mul_nonneg nonneg hp)
    calc
      _ ≤ _ := M.E_cs v w
      _ ≤ M.E (fun x => v x ^ 2) * (a^2 * M.E (fun x => v x ^ 2)) :=
        mul_le_mul_of_nonneg_left (second u hu) hp
      _ = _ := by ring
  have hc := M.E_center_pair u (M.P u)
  rw [M.E_P] at hc
  unfold v w at h
  rw [hc, M.E_center_sq] at h
  linarith only [h]

#print axioms Gap.of_second
end Neutral
