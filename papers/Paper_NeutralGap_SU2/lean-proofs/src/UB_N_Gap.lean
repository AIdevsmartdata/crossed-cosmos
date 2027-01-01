import UB_N_Base

/-! The invariant subspace is specified by the orbits. This includes actions
of arbitrary finite sign groups, without requiring the action to be free. -/
noncomputable section
namespace Neutral

variable {X : Type} [Fintype X]

def Fixed (r : X → X → Prop) (u : X → ℝ) : Prop :=
  ∀ x y, r x y → u x = u y

def phase (f : X → ℝ) (x : X) : ℝ :=
  if f x = 0 then 0 else if 0 < f x then 1 else -1

structure Gap (M : Chain X) (r : X → X → Prop) (a : ℝ) : Prop where
  nonneg : 0 ≤ a
  lt : a < 1
  stable : ∀ u, Fixed r u → Fixed r (M.P u)
  second : ∀ u, Fixed r u → M.E (fun x => (M.P u x - M.E u)^2) ≤
    a^2 * M.E (fun x => (u x - M.E u)^2)
  quad : ∀ u, Fixed r u → M.E (fun x => u x * M.P u x) ≤
    a * M.E (fun x => u x ^ 2) + (1-a)*(M.E u)^2

end Neutral
