
import Interface
import YM.Copies.Familles

set_option autoImplicit false
noncomputable section

namespace TwistedSlab
open MeasureTheory Filter
open scoped BigOperators Topology

def WilsonTraces (N : ℕ) (β : ℝ)
    (S : Tension.Sectors) : Prop :=
  ∀ M t : ℕ, 1 ≤ M → 1 ≤ t →
    YM.Copies.boxZ β N false M t = S.even.Y M t + S.odd.Y M t ∧
    YM.Copies.boxZ β N true M t  = S.even.Y M t - S.odd.Y M t

lemma WilsonTraces.even_eq {N : ℕ} {β : ℝ} {S : Tension.Sectors}
    (h : WilsonTraces N β S) {M t : ℕ} (hM : 1 ≤ M) (ht : 1 ≤ t) :
    S.even.Y M t = YM.Copies.Yf β N M t := by
  unfold YM.Copies.Yf
  rw [(h M t hM ht).1, (h M t hM ht).2]
  ring

/-- A logarithmic gap bound, allowing zero eigenvalues. -/
def EvenGap (S : Tension.Sectors) (M : ℕ) (g : ℝ) : Prop :=
  ∀ i : ℕ, S.even.rel M i ≤ Real.exp (-g)

/-- The odd sector includes its top eigenvalue. -/
def FullGap (S : Tension.Sectors) (M : ℕ) (g : ℝ) : Prop :=
  EvenGap S M g ∧ g ≤ S.gap M

def HasTension (S : Tension.Sectors) (σ : ℝ) : Prop :=
  Tendsto (fun M : ℕ => S.gap M / (M : ℝ)) atTop (𝓝 σ)

/-- Slab conclusion for an existential sequence of refinements. -/
def SlabTension : Prop :=
  ∃ B₀ : ℝ, ∀ B : ℝ, B₀ ≤ B →
    let ρ : ℝ := (1 / 2 : ℝ) * Real.exp (-46 * B)
    ∃ d : ℕ, IsLeast {n : ℕ | Tension.Stop ρ n} d ∧
    ∃ (b : ℕ) (D : ℕ → ℕ) (β : ℕ → ℝ),
      1 ≤ b ∧ 4 ∣ b ∧
      (∀ J : ℕ, 1 ≤ D J ∧ 0 < β J) ∧
      Tendsto D atTop atTop ∧
      Tendsto (fun J : ℕ => β J / Real.log (D J : ℝ))
        atTop (𝓝 (11 / (3 * Real.pi ^ 2))) ∧
      ∃ (J₀ : ℕ) (c : ℝ) (S : ℕ → Tension.Sectors) (σ : ℕ → ℝ),
        0 < c ∧
        ∀ J : ℕ,
          let N : ℕ := b * D J
          WilsonTraces N (β J) (S J) ∧
          HasTension (S J) (σ J) ∧
          c ≤ (N : ℝ)^2 * σ J ∧
          (J₀ ≤ J → ρ / (2 * (d : ℝ)^2) ≤ (N : ℝ)^2 * σ J) ∧
          ∀ M : ℕ, 9 * N ≤ M →
            EvenGap (S J) M (Real.log 2 / (3 * (N : ℝ))) ∧
            FullGap (S J) M (c / (N : ℝ)) ∧
            (J₀ ≤ J →
              ρ * (M : ℝ) / (2 * (d : ℝ)^2 * (N : ℝ)^2)
                ≤ (S J).gap M)


/-- The measured configurations, four readings of one disk, and the four
bare Wilson insertions. These data must be exhibited on the same history. -/
structure Trial where
  Field : Type
  View : Type
  measurable : MeasurableSpace Field
  ν : @Measure Field measurable
  project : Fin 4 → Field → View
  W : Fin 4 → Field → ℝ
  allowed : (View → ℝ) → Prop
  gasError : ℝ

def Trial.four (T : Trial) (f : T.View → ℝ) : ℝ :=
  letI := T.measurable
  ∫ u, ∏ i : Fin 4, (T.W i u * f (T.project i u) - 1) ∂T.ν

def Trial.Capped (T : Trial) (f : T.View → ℝ) (L : ℝ) : Prop :=
  T.allowed f ∧ ∀ i u, 0 ≤ f (T.project i u) ∧ f (T.project i u) ≤ L

structure Run where
  b : ℕ
  D : ℕ → ℕ
  β : ℕ → ℝ
  J₀ : ℕ
  trial : ℕ → Trial

def Run.N (r : Run) (j : ℕ) := r.b * r.D j

def Seed (S : Tension.Sectors) (N : ℕ) (H : ℝ) : Prop :=
  S.even.r N N ≤ H ∧ S.even.r (3*N) N ≤ H ∧
  S.even.Y (3*N) (9*N) ^ 3 ≤ (23/20 : ℝ) * S.even.Y (9*N) (9*N)

def price (B : ℝ) := Real.exp (46 * 81 * B)

abbrev Family := ℝ → Run → Prop

/-- Uniform gas estimate after the waiting level. -/
def ContractA (admitRun : Family) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∀ᶠ B : ℝ in atTop,
    ∀ r, admitRun B r → ∀ j, r.J₀ ≤ j → (r.trial j).gasError ≤ ε

/-- For sufficiently accurate gas control, a bounded common disk reading
with small signed fourth moment. -/
def ContractB (admitRun : Family) : Prop :=
  ∀ η : ℝ, 0 < η → ∃ ε : ℝ, 0 < ε ∧
    ∀ᶠ B : ℝ in atTop,
      ∀ r, admitRun B r → ∀ j, r.J₀ ≤ j → (r.trial j).gasError ≤ ε →
      ∃ f, (r.trial j).Capped f (price B) ∧ (r.trial j).four f ∈ Set.Icc (0:ℝ) η

/-- A common sequence of refinements and the three even trace bounds. -/
def ContractC (admitRun : Family) : Prop :=
  ∃ H, 0 ≤ H ∧
    ∀ᶠ B : ℝ in atTop, ∃ r, admitRun B r ∧ 1 ≤ r.b ∧ 4 ∣ r.b ∧
      (∀ j, 1 ≤ r.D j ∧ 0 < r.β j) ∧ Tendsto r.D atTop atTop ∧
      Tendsto (fun j => r.β j / Real.log (r.D j : ℝ)) atTop
        (𝓝 (11 / (3 * Real.pi ^ 2))) ∧
      ∀ j, r.J₀ ≤ j → ∀ S, WilsonTraces (r.N j) (r.β j) S → Seed S (r.N j) H

/-- Spectral realization and identification with the normalized integral.
In addition to the cap we allow a designated family of readings via the
projection. The domain of the quantifier must enforce measurability. -/
def ContractD (admitRun : Family) : Prop :=
  ∀ᶠ B : ℝ in atTop, ∀ r, admitRun B r →
    ∀ j, r.J₀ ≤ j → ∀ f, (r.trial j).Capped f (price B) →
    ∃ S, WilsonTraces (r.N j) (r.β j) S ∧
      ∃ bands : Tension.Bands S (r.N j) 81 (price B),
        bands.Q (r.N j) (r.N j) = (r.trial j).four f * S.Z (r.N j) (r.N j) ^ 81

end TwistedSlab
