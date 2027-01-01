import UB_N_Gap

/-! Quadratic comparison. The error is measured at one endpoint under the
stationary law. No pointwise upper bound on the eigenfunction is assumed. -/
noncomputable section
namespace Neutral
variable {X : Type} [Fintype X]

theorem compare (M : Chain X) {r : X → X → Prop} {a gamma d : ℝ}
    (f g s : X → ℝ) (h : Gap M r a)
    (hi : Fixed r (fun x => s x * g x)) (hs : ∀ x, s x ^ 2 ≤ 1)
    (hD : ∀ x y, 0 ≤ 1 - s x * s y)
    (he : ∀ x, M.P g x = gamma * g x) (hn : M.E (fun x => g x ^ 2) = 1)
    (ho : M.E (fun x => f x * g x) = 0)
    (hd : M.E (fun x => (s x - f x)^2) ≤ d^2) :
    gamma ≤ a + d^2 + M.J (fun x y => (1 - s x * s y) * (g x)^2) := by
  let v : X → ℝ := fun x => s x * g x
  let D := fun x y => (1 - s x * s y) * (g x)^2
  have vn : M.E (fun x => v x ^ 2) ≤ 1 := by
    rw [← hn]
    exact M.E_mono fun x => by
      dsimp [v]
      rw [mul_pow]
      exact mul_le_of_le_one_left (sq_nonneg _) (hs x)
  have vm : (M.E v)^2 ≤ d^2 := by
    have hc := M.E_cs (fun x => s x - f x) g
    simp only [sub_mul, M.E_sub, ho, sub_zero, hn, mul_one] at hc
    exact hc.trans hd
  have vq : M.J (fun x y => v x * v y) ≤ a + d^2 := by
    rw [M.J_pair]
    apply (h.quad v hi).trans
    have hv := mul_le_mul_of_nonneg_left vn h.nonneg
    have hw := mul_le_mul_of_nonneg_left vm (sub_nonneg.mpr h.lt.le)
    nlinarith [mul_nonneg h.nonneg (sq_nonneg d)]
  have gq : M.J (fun x y => g x * g y) = gamma := by
    rw [M.J_pair, M.E_congr (g := fun x => gamma * g x ^ 2)
      (fun x => by rw [he]; ring), M.E_smul, hn, mul_one]
  have z : M.J (fun x y => 2 * (g x * g y)) ≤
      M.J (fun x y => 2 * (v x * v y) + (D x y + D y x)) := by
    apply M.J_mono
    intro x y
    dsimp [D, v]
    linarith only [mul_nonneg (hD x y) (sq_nonneg (g x - g y))]
  rw [M.J_smul, gq, M.J_add, M.J_smul, M.J_add, M.J_swap D] at z
  change gamma ≤ a + d^2 + M.J D
  linarith only [z, vq]

/-- The same real sign acts on both eigenvectors throughout each orbit. -/
def SameSign (r : X → X → Prop) (f g : X → ℝ) : Prop :=
  ∀ x y, r x y → (f y = f x ∧ g y = g x) ∨ (f y = -f x ∧ g y = -g x)

theorem SameSign.fixed {r : X → X → Prop} {f g : X → ℝ} (h : SameSign r f g) :
    Fixed r (fun x => |f x|) ∧ Fixed r (fun x => |g x|) ∧
    Fixed r (fun x => phase f x * g x) := by
  refine ⟨?_, ?_, ?_⟩
  · intro x y hr
    rcases h x y hr with ⟨e, _⟩ | ⟨e, _⟩ <;> simp [e]
  · intro x y hr
    rcases h x y hr with ⟨_, e⟩ | ⟨_, e⟩ <;> simp [e]
  · intro x y hr
    rcases h x y hr with ⟨e, p⟩ | ⟨e, p⟩
    · simp [phase, e, p]
    · rcases lt_trichotomy (f x) 0 with k | k | k
      · simp [phase, e, p, k, k.ne, k.not_gt]
      · simp [phase, e, p, k]
      · simp [phase, e, p, k, k.ne', k.not_gt]

end Neutral
