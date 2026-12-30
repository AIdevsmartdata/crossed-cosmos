import YM.Copies.Classe
import YM.RG.History

/-!
# NEW FILE. The one hypothesis of the final theorem (statement L7), as a definition

Nothing is proved here except that the densities at level 0 of a selected history belong to the class `LevelZero`.

`Arrival` speaks of ONE finite-dimensional integral at ONE scale: the density `R.eval` of a representation of the
public files, on the fields of the copies group `(SU(2)^81 ⋊ (ℤ/9)²)·Pauli` on the torus of side `b`, where the coupling
`x` is large and `b` is between `100 (log x)²` and a power of `log x`. It compares the masses of three sectors of flat
finite parts. On the covering these sectors are, with one unit of flux through the short plane:
* `hol₁` : one box `b × b × 9b × 9b`;
* `hol₂` : three boxes `b × b × 9b × 3b`;
* `hol₃` : three boxes `b × b × 9b × 3b`, with one more unit of flux through the long plane.
Paper proof: `COPIES_preuve.md`, § 7 and lemma 6.1. The ratio of the second mass to the first tends to
`4 exp(y) = 4.0304…`; `Arrival K` asks only for a ratio at most `K`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG MeasureTheory
open scoped Matrix.Norms.Frobenius BigOperators

/-- The 81 copies. -/
abbrev Om := ZMod 9 × ZMod 9

/-- Finite parts of the three sectors along the four axes: (translation of the copies, exponents of the Pauli `X`,
exponents of the Pauli `Z`). -/
def hol₁ : Axis → Fin3 Om := ![(0,(1,0),0), (0,0,(1,0)), ((1,0),0,0), ((0,1),0,0)]
def hol₂ : Axis → Fin3 Om := ![(0,(1,0),0), (0,0,(1,0)), ((1,0),0,0), ((0,3),0,0)]
def hol₃ : Axis → Fin3 Om := ![(0,(1,0),0), (0,0,(1,0)), ((1,0),(0,1),0), ((0,3),0,(0,1))]

/-- The fields whose finite part is flat, with holonomies `h` along the four axes. -/
def Sector (n : Side) (h : Axis → Fin3 Om) : Set (Config (groupe Om) n) := Sec (proj Om) n {fun i => cls Om (h i)}

/-- `exp ((log log x)²)`, `monitor` in the public files. -/
def mon (x : ℝ) : ℝ := Real.exp ((Real.log (Real.log x))^2)

/-- The class of the densities at level 0 for the coupling `x`: `st` is the stage data of level 0 and `θ` a small
exponent, both fixed before `x`. These are the data and bounds that every selected history satisfies at level 0. -/
structure LevelZero (st : Stage) (θ x : ℝ) {n : Side} (R : Rep (groupe Om) n) : Prop where
  beta : R.beta = x
  clip : R.clip = st.clip
  order : R.p.order = st.order
  power : R.p.power = st.power
  exponent : R.p.supportExponent = st.supportExponent
  cover : R.p.B = Nat.ceil ((Real.log x)^2)
  threshold : R.p.threshold = (Real.sqrt x)⁻¹ * mon x
  good : R.Lawful st.width st.paths (2 * mon x ^ θ) ((Real.sqrt x)⁻¹ ^ ((11:ℝ)/5)) (Real.exp (-(mon x ^ ((1:ℝ)/5))))
  nonneg : ∀ U, 0 ≤ R.eval U

/-- The mass of a sector under a density. -/
def massOf {n : Side} (R : Rep (groupe Om) n) (h : Axis → Fin3 Om) : ℝ :=
  ∫ U in Sector n h, R.eval U ∂prior (groupe Om) n

/-- **The hypothesis L7**, with the threshold `K` (`K = 4.59` is enough for a gap, `K = 4.032` gives `1.4/N`). -/
def Arrival (K : ℝ) : Prop :=
  ∀ (st : Stage) (θ C : ℝ) (A : ℕ), 0 < θ → θ ≤ 1/4 → ∃ x₂ : ℝ, ∀ x : ℝ, x₂ ≤ x → ∀ b : Side, 4 ∣ b.val →
    100 * (Real.log x)^2 ≤ (b.val : ℝ) → (b.val : ℝ) ≤ C * (Real.log x)^A →
    ∀ R : Rep (groupe Om) b, LevelZero st θ x R →
      Real.exp (-x/4) * (∫ U, R.eval U ∂prior (groupe Om) b) ≤ massOf R hol₁ ∧
      massOf R hol₂ ≤ K * massOf R hol₁ ∧
      massOf R hol₃ ≤ 1/10^15 * massOf R hol₁

lemma Arrival.mono {K K' : ℝ} (h : K ≤ K') (hK : Arrival K) : Arrival K' := by
  intro st θ C A h1 h2
  obtain ⟨x₂,H⟩ := hK st θ C A h1 h2
  refine ⟨x₂,fun x hx b hb h3 h4 R hR => ?_⟩
  obtain ⟨a1,a2,a3⟩ := H x hx b hb h3 h4 R hR
  have h0 : 0 ≤ massOf R hol₁ := MeasureTheory.integral_nonneg fun U => hR.nonneg U
  exact ⟨a1, a2.trans (mul_le_mul_of_nonneg_right h h0), a3⟩
end YM.Copies
