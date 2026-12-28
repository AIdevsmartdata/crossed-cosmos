import Torus.Main

/-!
Check: the statement written out in full, and the axioms used.
-/

open OAI.ClassicalON OAI.ClassicalON.Torus

theorem torus_decay_explicit : ∀ (n : ℕ), 3 ≤ n → ∀ (β : ℝ), 0 < β →
    ∃ (A m : ℝ) (L₀ : ℕ), 0 < m ∧
      ∀ (L₁ L₂ : ℕ) [NeZero L₁] [NeZero L₂], L₀ ≤ L₁ → L₀ ≤ L₂ →
        ∀ b : (ZMod L₁ × ZMod L₂) × Bool → ℝ, (∀ e, 0 ≤ b e ∧ b e ≤ β) →
          ∀ x y, 0 ≤ torusCorrelation n b x y ∧
            torusCorrelation n b x y ≤ A * Real.exp (-m * torusDistance x y) :=
  torus_decay

#print axioms OAI.ClassicalON.Torus.torus_decay
#print axioms torus_decay_explicit
