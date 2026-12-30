import Mathlib

/-!
Numerical statement of Proposition 2 of the twisted slab draft, C3.
Both positive trace-class transfers are given in spectral coordinates.
The two marked-band identities use squared row norms in orthonormal bases.
No Wilson or renormalization assumptions enter this file.
-/

set_option autoImplicit false
noncomputable section

namespace Tension
open Filter
open scoped Topology

/-- Power traces in one parity. The tail omits exactly one top eigenvalue.
The remaining eigenvalues are divided by the spectral radius. -/
structure Sector where
  Y : ℕ → ℕ → ℝ
  top : ℕ → ℝ
  r : ℕ → ℕ → ℝ
  rel : ℕ → ℕ → ℝ
  sym : ∀ M t : ℕ, 1 ≤ M → 1 ≤ t → Y M t = Y t M
  top_pos : ∀ M : ℕ, 1 ≤ M → 0 < top M
  bounded : ∀ M i : ℕ, 1 ≤ M → rel M i ∈ Set.Icc (0 : ℝ) 1
  tail : ∀ M t : ℕ, 1 ≤ M → 1 ≤ t → HasSum (fun i => (rel M i) ^ t) (r M t)
  form : ∀ M t : ℕ, 1 ≤ M → 1 ≤ t → Y M t = top M ^ t * (1 + r M t)

/-- Even and odd power traces. The positive difference corresponds to the
partition integral with an extra twist. No ordering of the top eigenvalues
other than what follows from these assumptions is needed. -/
structure Sectors where
  even : Sector
  odd : Sector
  lt : ∀ M t : ℕ, 1 ≤ M → 1 ≤ t → odd.Y M t < even.Y M t

def Sectors.Z (S : Sectors) (M t : ℕ) : ℝ := S.even.Y M t + S.odd.Y M t

def Sectors.R (S : Sectors) (M t : ℕ) : ℝ :=
  (S.even.Y M t - S.odd.Y M t) / S.Z M t

def Sectors.gap (S : Sectors) (M : ℕ) : ℝ :=
  Real.log (S.even.top M) - Real.log (S.odd.top M)

/-- One cut. The nonnegative eigenvalues u of the unmarked transfer on k
copies include zeros. In that basis let a be the real diagonal of a marked
band P, and b the diagonal of P P*. The three sums encode the partition,
one band and two adjacent reflected bands. This includes length v=N. -/
structure Cut (N : ℕ) (cap : ℝ) (Z A Q : ℕ → ℝ) where
  u : ℕ → ℝ
  a : ℕ → ℝ
  b : ℕ → ℝ
  bounded : ∀ i, u i ∈ Set.Icc (0 : ℝ) cap
  row_norm : ∀ i, a i ^ 2 ≤ b i
  bare : ∀ v, N ≤ v → HasSum (fun i => u i ^ v) (Z v)
  marked : ∀ v, N ≤ v → HasSum (fun i => a i * u i ^ (v - N/2)) (A v)
  doubled : ∀ v, N ≤ v → HasSum (fun i => b i * u i ^ (v - N)) (Q v)

/-- Positive spectral coordinates of the reflected four-insertion trace
in the other direction. No identification of the two bands is assumed. -/
structure Moment (N : ℕ) (cap : ℝ) (Q : ℕ → ℝ) where
  u : ℕ → ℝ
  b : ℕ → ℝ
  bounded : ∀ i, u i ∈ Set.Icc (0 : ℝ) cap
  pos : ∀ i, 0 ≤ b i
  moment : ∀ v, N ≤ v → HasSum (fun i => b i * u i ^ (v - N)) (Q v)

/-- The identities for a single real insertion D=FW-1, its reflected
pair and its quartet. They are required for all lengths, with no smallness
assumed off the initial square. The price bound follows from F ≤ Lstar,
W ≥ 0 and E[W]=R^k. A, P, Q are unnormalized. -/
structure Bands (S : Sectors) (N k : ℕ) (Lstar : ℝ) where
  A : ℕ → ℕ → ℝ
  P : ℕ → ℕ → ℝ
  Q : ℕ → ℕ → ℝ
  cost : ∀ M t : ℕ, N ≤ M → N ≤ t →
    1 + A M t / (S.Z M t)^k ≤ Lstar * (S.R M t)^k
  time : ∀ M : ℕ, N ≤ M → Cut N (S.even.top M ^ k)
    (fun t => S.Z M t ^ k) (A M) (P M)
  space : ∀ t : ℕ, N ≤ t → Cut N (S.even.top t ^ k)
    (fun M => S.Z M t ^ k) (fun M => P M t) (fun M => Q M t)
  other : ∀ M : ℕ, N ≤ M → Moment N (S.even.top M ^ k) (Q M)

/-- H is an upper bound on the two initial even excesses.
The bound 23/20 in the cubic test is slightly weaker than exp(0.139)
as an assumption. The price is written without a real fractional power. -/
structure Test (S : Sectors) (N k : ℕ) (Lstar H ρ : ℝ)
    (D : Bands S N k Lstar) : Prop where
  size : 1 ≤ N
  div : 4 ∣ N
  copies : 1 ≤ k
  bound : 1 ≤ Lstar
  seed : 0 ≤ H
  first : S.even.r N N ≤ H
  second : S.even.r (3*N) N ≤ H
  cubic : S.even.Y (3*N) (9*N) ^ 3 ≤ (23/20 : ℝ) * S.even.Y (9*N) (9*N)
  square : (2 : ℝ)^k * Real.exp ((k : ℝ) * (3*H + 6)) * D.Q N N
    ≤ (1/16 : ℝ) * S.Z N N ^ k
  rho_pos : 0 < ρ
  rho_price : Lstar * ρ ^ k ≤ (1/2 : ℝ)

/-- No minimality is required of d. The manuscript takes the first
admissible integer. L = d*N is the stopping length. -/
def Stop (ρ : ℝ) (d : ℕ) : Prop :=
  ∃ j : ℕ, d = 9 * 3^j ∧ (1/2 : ℝ) ^ (3 * 3^j) ≤ ρ/4

def Result (S : Sectors) (N d : ℕ) (ρ : ℝ) : Prop :=
  (∀ M i : ℕ, 9*N ≤ M →
    S.even.rel M i ≤ Real.exp (-(Real.log 2) / (3*(N : ℝ)))) ∧
  (∀ M : ℕ, 9*N ≤ M →
    ρ * (M : ℝ) / (2 * (d : ℝ)^2 * (N : ℝ)^2) ≤ S.gap M) ∧
  (∃ σ : ℝ, Tendsto (fun M : ℕ => S.gap M / (M : ℝ)) atTop (𝓝 σ) ∧
    ρ / (2 * (d : ℝ)^2 * (N : ℝ)^2) ≤ σ)

/-- Statement only. A proof must inhabit this proposition. -/
def PropositionTwo : Prop :=
  ∀ (S : Sectors) (N k d : ℕ) (Lstar H ρ : ℝ) (D : Bands S N k Lstar),
    Test S N k Lstar H ρ D → Stop ρ d → Result S N d ρ

end Tension
