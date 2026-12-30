import NuitAireBPuissances
import NuitBandeEntiere
import NuitBandeIndices

/-! The two fields of a cycle are integrated separately. Its first u
edges carry matrices in physical order, with open or traced indices. -/
set_option autoImplicit false
noncomputable section
namespace Area.Cycle
open MeasureTheory Tension.Strip.Path
variable {X H : Type} {d M : ℕ}

abbrev Pair (X H : Type) (M : ℕ) := (Fin M → X) × (Fin M → H)
abbrev Mat (d : ℕ) := Matrix (Fin d) (Fin d) ℝ

def product (p : X → H → X → ℝ) (z : Pair X H M) : ℝ :=
  ∏ k, p (z.1 k) (z.2 k) (z.1 (finRotate M k))

def winding (q : X → H → X → ℝ) (R : H → Mat d) (z : Pair X H M) : ℝ :=
  product q z * Matrix.trace ((List.ofFn fun k => R (z.2 k)).prod)

def mixed (p q : X → H → X → ℝ) (u : ℕ) (z : Pair X H M) : ℝ :=
  ∏ k, if k.val < u then q (z.1 k) (z.2 k) (z.1 (finRotate M k))
                     else p (z.1 k) (z.2 k) (z.1 (finRotate M k))

def insert (p q : X → H → X → ℝ) (R : H → Mat d) (B : X → Fin d → ℝ)
    {u : ℕ} (h : u < M) (z : Pair X H M) : ℝ :=
  mixed p q u z *
    (∑ i, ∑ j, B (z.1 ⟨0,by omega⟩) i *
      ((List.ofFn fun k : Fin u => R (z.2 (Fin.castLE h.le k))).prod) i j *
      B (z.1 ⟨u,h⟩) j)

variable [MeasurableSpace X] [MeasurableSpace H]

def vol (μ : Measure X) (ν : Measure H) (M : ℕ) := (law μ M).prod (law ν M)

def K (ν : Measure H) (p : X → H → X → ℝ) (x y : X) :=
  ∫ h, p x h y ∂ν

def L (ν : Measure H) (q : X → H → X → ℝ) (R : H → Mat d)
    (x y : X × Fin d) :=
  ∫ h, q x.1 h y.1 * R h x.2 y.2 ∂ν

end Area.Cycle
