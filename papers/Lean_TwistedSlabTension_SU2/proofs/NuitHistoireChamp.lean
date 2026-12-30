/- Adapted from YM.Copies.L7.Champ for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import YM.Copies.L7.Interfaces

/-! Magnetic sector on the two actual rectangular tori. Sites are in the
fundamental domain. The adjoint action of the transition functions is a
diagonal sign on the three imaginary quaternion coordinates. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre

def side (T : Box) (b m : ℕ) : Dir → ℕ :=
  ![b,b,m*b,if T = .long then 3*m*b else m*b]

def vol (T : Box) (b m : ℕ) : ℕ := ∏ i : Dir, side T b m i

abbrev Mode (T : Box) (b m : ℕ) := (i : Dir) → Fin (side T b m i)

def momentum {T : Box} {b m : ℕ} (c : Colour) (l : Mode T b m) : Mom :=
  fun i => 2 * Real.pi * (((l i).val : ℝ) + halfShift c i) / side T b m i

def modeSum (T : Box) (b m : ℕ) (f : Mom → ℝ) : ℝ :=
  ∑ c : Colour, ∑ l : Mode T b m, f (momentum (T := T) (b := b) (m := m) c l)

def logGaussian (Q : Symbol) (T : Box) (b m : ℕ) (β : ℝ) : ℝ :=
  (vol T b m : ℝ) * (-3 * Real.log (2 * Real.pi^2) +
    (9/2 : ℝ) * Real.log (2 * Real.pi / β)) + modeSum T b m (ell Q)

/-- The factor 2 counts the four classes divided by the two central gauges. -/
def principal (Q : Symbol) (T : Box) (b m : ℕ) (β : ℝ) : ℝ :=
  2 * Real.exp (logGaussian Q T b m β)

abbrev SiteT (T : Box) (b m : ℕ) := Mode T b m
abbrev AreteT (T : Box) (b m : ℕ) := SiteT T b m × Dir
abbrev ChampT (T : Box) (b m : ℕ) := AreteT T b m → unitary (Quaternion ℝ)
abbrev E0T (T : Box) (b m : ℕ) := (SiteT T b m × Colour) → ℝ
abbrev E1T (T : Box) (b m : ℕ) := (AreteT T b m × Colour) → ℝ
abbrev E2T (T : Box) (b m : ℕ) := ((SiteT T b m × Face) × Colour) → ℝ

variable {T : Box} {b m : ℕ}

def stepT (i : Dir) (x : SiteT T b m) : SiteT T b m :=
  Function.update x i (finRotate _ (x i))

def signT (i : Dir) (x : SiteT T b m) (c : Colour) : ℝ :=
  if (x i).val + 1 = side T b m i ∧ halfShift c i ≠ 0 then -1 else 1

def transT (i : Dir) (v : E0T T b m) : E0T T b m :=
  fun p => signT i p.1 p.2 * v (stepT i p.1, p.2)

def diffT (i : Dir) (v : E0T T b m) : E0T T b m := transT i v - v

def d0T (v : E0T T b m) : E1T T b m :=
  fun p => diffT p.1.2 v (p.1.1, p.2)

def componentT (A : E1T T b m) (i : Dir) : E0T T b m :=
  fun p => A ((p.1, i), p.2)

def d1T (A : E1T T b m) : E2T T b m := fun p =>
  let i := p.1.2.val.1
  let j := p.1.2.val.2
  diffT i (componentT A j) (p.1.1, p.2) - diffT j (componentT A i) (p.1.1, p.2)

end YM.Copies.L7.Carre
