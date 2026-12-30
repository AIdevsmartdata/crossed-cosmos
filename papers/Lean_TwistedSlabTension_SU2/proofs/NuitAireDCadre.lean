import NuitCoupePente

/-!
Scalar consequences of the two reflected kernels. The arguments of w
are the loop width and height, followed by the two torus lengths.
-/
set_option autoImplicit false
noncomputable section
namespace Area

abbrev Readout := ℕ → ℕ → ℕ → ℕ → ℝ

def Compare (T : Tension.Sector) (w : Readout) : Prop :=
  ∀ (u v M s t t' : ℕ), 0 < u → 0 < v → 2*u < M → v < s → s < t → s < t' →
    |w u v M t - w u v M t'| ≤ T.r M t + T.r M t' +
      Real.sqrt ((1 + T.r M (2*s)) * (T.r M (2*(t-s)) + T.r M (2*(t'-s))))

def Exchange (w : Readout) : Prop :=
  ∀ (u v M t : ℕ), 0 < u → 0 < v → 2*u < M → 2*v < t →
    w u v M t = w v u t M

def Mirrors (S : Tension.Sectors) (w : Readout) : Prop :=
  ∃ z : ℕ → ℕ → ℕ → ℝ,
  (∀ (u v M t : ℕ), 0 < u → 0 < v → v < t → 2*u < M → Even M →
    w u v M t ^ 2 ≤ w (2*u) v M t) ∧
  (∀ (u v M t : ℕ), 0 < u → 0 < v → v < t → 2*u = M →
    w u v M t ^ 2 ≤ 4 * z v M t) ∧
  (∀ (v M t : ℕ), 0 < v → 0 < M → 2*v < t → Even t →
    z v M t ^ 2 ≤ z (2*v) M t) ∧
  (∀ (v M t : ℕ), 0 < v → 0 < M → 2*v = t →
    z v M t ^ 2 ≤ S.odd.Y M t / S.even.Y M t)

end Area
