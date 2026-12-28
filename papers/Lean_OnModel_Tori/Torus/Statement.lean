import OAI.Probability.ClassicalON.Model

/-!
# Exponential decay of the O(n) model, n ≥ 3, on discrete two-dimensional tori: statement

The graph is the torus `ZMod L₁ × ZMod L₂`. Every site `v` starts two edges:
`(v, false)` goes from `v` to `v + (1,0)` and `(v, true)` goes from `v` to `v + (0,1)`.
Each edge `e` has its own coupling `b e`. A spin is a unit vector of `ℝⁿ`, and the
reference law `sphereProbability n` is the uniform probability on the sphere.
This file only contains definitions and the statement `TorusDecay`.
It is proved in `Torus/Main.lean`.
-/

namespace OAI

noncomputable section
open MeasureTheory
open scoped BigOperators InnerProductSpace

namespace ClassicalON.Torus

/-- Sites of the torus with sides `L₁` and `L₂`. -/
abbrev TorusSite (L₁ L₂ : ℕ) := ZMod L₁ × ZMod L₂

/-- Edges: a starting site and a direction (`false`: first one, `true`: second one). -/
abbrev TorusEdge (L₁ L₂ : ℕ) := (ZMod L₁ × ZMod L₂) × Bool

variable {L₁ L₂ : ℕ}

def edgeStart (e : TorusEdge L₁ L₂) : TorusSite L₁ L₂ := e.1

def edgeEnd (e : TorusEdge L₁ L₂) : TorusSite L₁ L₂ :=
  if e.2 then (e.1.1, e.1.2 + 1) else (e.1.1 + 1, e.1.2)

/-- `∑ₑ b(e) ⟨σ(start of e), σ(end of e)⟩`. -/
def torusInteraction (n : ℕ) [NeZero L₁] [NeZero L₂] (b : TorusEdge L₁ L₂ → ℝ)
    (σ : TorusSite L₁ L₂ → Spin n) : ℝ :=
  ∑ e, b e * ⟪(σ (edgeStart e)).val, (σ (edgeEnd e)).val⟫_ℝ

def torusPartition (n : ℕ) [NeZero L₁] [NeZero L₂] (b : TorusEdge L₁ L₂ → ℝ) : ℝ :=
  ∫ σ, Real.exp (torusInteraction n b σ) ∂Measure.pi (fun _ => sphereProbability n)

/-- The correlation `⟨σ_x · σ_y⟩` of the torus. -/
def torusCorrelation (n : ℕ) [NeZero L₁] [NeZero L₂] (b : TorusEdge L₁ L₂ → ℝ)
    (x y : TorusSite L₁ L₂) : ℝ :=
  (∫ σ, ⟪(σ x).val, (σ y).val⟫_ℝ * Real.exp (torusInteraction n b σ)
    ∂Measure.pi (fun _ => sphereProbability n)) / torusPartition n b

/-- The larger of the two cyclic distances. `a.valMinAbs` is the integer of smallest
absolute value in the class `a`. -/
def torusDistance (x y : TorusSite L₁ L₂) : ℝ :=
  ((max |(x.1 - y.1).valMinAbs| |(x.2 - y.2).valMinAbs| : ℤ) : ℝ)

/-- Exponential decay, uniform in the couplings in `[0, β]` and in the torus, as soon as
both sides are at least `L₀`. The constants `A`, `m`, `L₀` depend only on `n` and `β`. -/
def TorusDecay : Prop :=
  ∀ (n : ℕ), 3 ≤ n → ∀ (β : ℝ), 0 < β →
    ∃ (A m : ℝ) (L₀ : ℕ), 0 < m ∧
      ∀ (L₁ L₂ : ℕ) [NeZero L₁] [NeZero L₂], L₀ ≤ L₁ → L₀ ≤ L₂ →
        ∀ b : (ZMod L₁ × ZMod L₂) × Bool → ℝ, (∀ e, 0 ≤ b e ∧ b e ≤ β) →
          ∀ x y : ZMod L₁ × ZMod L₂,
            0 ≤ torusCorrelation n b x y ∧
              torusCorrelation n b x y ≤ A * Real.exp (-m * torusDistance x y)

end ClassicalON.Torus

end

end OAI
