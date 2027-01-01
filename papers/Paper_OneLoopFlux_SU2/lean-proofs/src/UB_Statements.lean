import UB_Heat

/-!
Here every public length n is the physical number of links. The internal
argument n-1 of D, N, UD, UN is the number of interior sites. Length zero
is outside every statement. The named propositions record proof goals
without introducing any constants of those types.
-/

noncomputable section

open scoped Matrix Interval

namespace OneLoop

def delta (n : ℕ) (t : ℝ) : ℝ := Matrix.trace (UD (n - 1) t)
def nu (n : ℕ) (t : ℝ) : ℝ := Matrix.trace (UN (n - 1) t)
def k (n : ℕ) (t : ℝ) : ℝ := Matrix.trace (A (n - 1) * UD (n - 1) t)

/-- The positive trace used for |δ'| in the neutral term. -/
def loss (n : ℕ) (t : ℝ) : ℝ := Matrix.trace (D (n - 1) * UD (n - 1) t)

def g (n : ℕ) (u v : ℝ) : ℝ :=
  let m := n - 1
  Matrix.trace (UN m u * P m * UD m v * (P m)ᵀ)

def gLine (n : ℕ) (t u : ℝ) : ℝ := g n u (t - u)
def gamma (n : ℕ) (t u : ℝ) : ℝ := ∫ s in (0 : ℝ)..u, gLine n t s
def G (n : ℕ) (t : ℝ) : ℝ := gamma n t t

def corr {m : ℕ} (U V : Sq m) : ℝ := Matrix.trace ((J m)ᵀ * U * J m * V)
def c (n : ℕ) (u v : ℝ) : ℝ := corr (UD (n - 1) u) (UD (n - 1) v)
def cD (n : ℕ) (t u : ℝ) : ℝ := c n u (t - u)
def cN (n : ℕ) (t u : ℝ) : ℝ := corr (UN (n - 1) u) (UN (n - 1) (t - u))

/-- The constant offset in the site or link positions cancels. -/
def displacement {m : ℕ} (U V : Sq m) : ℝ :=
  ∑ i, ∑ j, ((i.val : ℝ) - (j.val : ℝ)) ^ 2 * U i j * V j i
def mD (n : ℕ) (t u : ℝ) : ℝ := displacement (UD (n - 1) u) (UD (n - 1) (t - u))
def mN (n : ℕ) (t u : ℝ) : ℝ := displacement (UN (n - 1) u) (UN (n - 1) (t - u))

/-- Zero extension in the physical, one-based coordinate x. -/
def entry {m : ℕ} (U : Sq m) (x y : ℕ) : ℝ :=
  if h : 0 < x ∧ x ≤ m ∧ 0 < y ∧ y ≤ m then
    U ⟨x - 1, by omega⟩ ⟨y - 1, by omega⟩
  else 0
def f (n : ℕ) (u : ℝ) (x : ℕ) : ℝ := entry (UD (n - 1) u) x (n - 1)
def e (n r : ℕ) (u v : ℝ) : ℝ :=
  f n u (n - r) * f n v (n - r) - f n u r * f n v r

/-- Natural subtraction implements the positive part of n-2r. -/
def piece (n r : ℕ) (u v : ℝ) : ℝ := ((n - 2 * r : ℕ) : ℝ) * e n r u v

def OneB (n : ℕ) (t : ℝ) : Prop :=
  MonotoneOn (gLine n t) (Set.Icc 0 t) ∧
  gLine n t 0 = 4 * delta n t + deriv (delta n) t ∧
  2 * k n t ≤ gLine n t 0 ∧
  ∀ u ∈ Set.Icc 0 t, gLine n t 0 ≤ gLine n t u

def OneC (n : ℕ) (u v : ℝ) : Prop :=
  g n u v = 4 * delta n v + deriv (delta n) v - ∫ s in (0 : ℝ)..u, c n s v

def OneD (n : ℕ) (t : ℝ) : Prop :=
  (∀ u ∈ Set.Icc 0 t, cD n t (t - u) = cD n t u) ∧
  ConvexOn ℝ (Set.Icc 0 t) (cD n t) ∧
  (∫ u in (0 : ℝ)..t, cD n t u) = k n t ∧
  ∀ u ∈ Set.Icc 0 (t / 2), u * cD n t u ≤ k n t / 2 ∧ k n t / 2 ≤ gLine n t u / 4

def Two (n : ℕ) (t : ℝ) : Prop :=
  (∀ u ∈ Set.Icc 0 t, mN n t u =
    mD n t u + (G n t - gamma n t u - gamma n t (t - u)) / 2) ∧
  (∀ u ∈ Set.Icc 0 t, mN n t u ≤ (∫ v in t / 2..t, gLine n t v) / 2) ∧
  (∫ v in t / 2..t, gLine n t v) / 2 ≤ G n t / 2

def Current (n : ℕ) (u v : ℝ) : Prop :=
  c n u v = 2 * ∑ i : Fin (n - 1),
    (2 * ((i.val : ℝ) + 1) - (n : ℝ)) * f n u (i.val + 1) * f n v (i.val + 1)

def Grouped (n : ℕ) (u v : ℝ) : Prop :=
  c n u v = 2 * ∑ i ∈ Finset.range (n - 1), piece n (i + 1) u v

def Mono (n : ℕ) (u v : ℝ) : Prop :=
  Grouped n u v ∧
  ∀ r : ℕ, 1 ≤ r → 2 * r < n → 0 ≤ e n r u v ∧ e n r u v ≤ e (n + 1) r u v

def CutB (b₁ b₂ : ℕ) (u v : ℝ) : Prop := c b₁ u v + c b₂ u v ≤ c (b₁ + b₂) u v

def qS (a b : ℕ) (t : ℝ) : ℝ :=
  ∫ u in (0 : ℝ)..t, g a u (t - u) * g b (t - u) u
def qT (a b : ℕ) (t : ℝ) : ℝ := nu a t * delta b t + delta a t * nu b t
def qN (a b : ℕ) (t : ℝ) : ℝ := (nu a t * loss b t + loss a t * nu b t) / 4
def orbital (a b : ℕ) (t : ℝ) : ℝ :=
  ∫ u in (0 : ℝ)..t, cD a t u * mN b t u + cD b t u * mN a t u
def transverse (a b : ℕ) (t : ℝ) : ℝ :=
  ∫ u in (0 : ℝ)..t, cD a t u * mD b t u
def Q (dim a b : ℕ) (t : ℝ) : ℝ :=
  qS a b t + qT a b t + qN a b t - orbital a b t +
    (4 - (dim : ℝ)) * transverse a b t

def HeatIdentities : Prop :=
  (∀ n : ℕ, 1 ≤ n → ∀ t : ℝ, 0 ≤ t →
    HasDerivAt (delta n) (-loss n t) t ∧ 0 ≤ loss n t ∧ nu n t = 1 + delta n t) ∧
  (∀ n : ℕ, 2 ≤ n → ∀ t : ℝ, 0 < t → OneB n t ∧ OneD n t ∧ Two n t) ∧
  (∀ n : ℕ, 2 ≤ n → ∀ u v : ℝ, 0 ≤ u → 0 ≤ v → OneC n u v)

/-- Proper-time assertion of the first theorem. -/
def QPositive : Prop :=
  ∀ dim a b : ℕ, 2 ≤ dim → dim ≤ 4 → 1 ≤ a → 1 ≤ b → 1 < a * b →
  ∀ t : ℝ, 0 < t →
    0 < qT a b t + qN a b t + qS a b t / 2 ∧
    qT a b t + qN a b t + qS a b t / 2 ≤ Q dim a b t

/-- Proper-time assertion of the second theorem, including a = 1. -/
def QSuperadditive : Prop :=
  ∀ dim a b₁ b₂ : ℕ, 2 ≤ dim → dim ≤ 4 → 1 ≤ a → 1 ≤ b₁ → 1 ≤ b₂ →
  ∀ t : ℝ, 0 < t → Q dim a b₁ t + Q dim a b₂ t < Q dim a (b₁ + b₂) t

end OneLoop
