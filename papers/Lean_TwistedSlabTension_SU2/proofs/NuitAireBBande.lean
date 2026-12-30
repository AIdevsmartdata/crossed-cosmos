import NuitAireBTrace

set_option autoImplicit false
noncomputable section
namespace Area
open MeasureTheory
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000

variable {X : Type} [TopologicalSpace X] [T2Space X] [MeasurableSpace X]
    [BorelSpace X] [CompactSpace X] [SecondCountableTopology X]
    (μ : Measure X) [IsFiniteMeasure μ]
    {d : ℕ} {B : X → Fin d → ℝ} {K : X → X → ℝ}
    {L : X × Fin d → X × Fin d → ℝ}
    (hK : Continuous (Function.uncurry K)) (hL : Continuous (Function.uncurry L))
    (hB : Continuous B) (sK : ∀ x y, K x y = K y x) (sL : ∀ x y, L x y = L y x)
    (bB : ∀ x, ∑ i, (B x i)^2 ≤ 1)
    {m n u s M : ℕ}

local notation "λₘ" => μ.prod (Measure.count (α := Fin d))

def padded (K : X → X → ℝ) (L : X × Fin d → X × Fin d → ℝ)
    (B : X → Fin d → ℝ) (u s : ℕ) :=
  join μ (beam B (pow λₘ L u)) (pow μ K (s-u))

def band (K : X → X → ℝ) (L : X × Fin d → X × Fin d → ℝ)
    (B : X → Fin d → ℝ) (u s : ℕ) :=
  project B (padded μ K L B u s)

include hK hL hB in
lemma padded_continuous (u s : ℕ) :
    Continuous (Function.uncurry (padded μ K L B u s)) :=
  join_continuous μ (beam_continuous hB (pow_continuous λₘ hL u))
    (pow_continuous μ hK (s-u))

include hK hL hB in
lemma band_continuous (u s : ℕ) :
    Continuous (Function.uncurry (band μ K L B u s)) :=
  project_continuous hB (padded_continuous μ hK hL hB u s)

include hK hL hB sK in
lemma W_band (hs : u < s) (hM : s < M) :
    W μ K L B u M = br μ μ (band μ K L B u s) (pow μ K (M-s)) := by
  have hc := beam_continuous hB (pow_continuous λₘ hL u)
  have hd := pow_continuous μ hK (s-u)
  rw [W_br μ hK sK,band,padded,project_join μ B hc hd,
    br_join μ μ μ (project_continuous hB hc) hd (pow_continuous μ hK _),
    rev_symm (pow_symm μ hK sK _),← pow_join μ hK (show 0 < M-s by omega)
      (show 0 < s-u by omega),show M-s+(s-u)=M-u by omega]

include hK hL hB sK sL in
lemma W_square (hu : 0 < u) (hs : u < s) :
    W μ K L B (2*u) (2*s) =
      br λₘ μ (padded μ K L B u s) (padded μ K L B u s) := by
  have hp : 0 < s-u := by omega
  rw [W_br μ hK sK,padded,
    br_square λₘ μ μ (beam_continuous hB (pow_continuous λₘ hL u)) (pow_continuous μ hK _),
    join_beam μ hL hB sL hu,rev_symm (pow_symm μ hK sK _),
    ← pow_join μ hK hp hp,show s-u+(s-u)=2*s-2*u by omega]

include hK hL hB sK sL bB in
lemma band_le (hu : 0 < u) (hs : u < s) :
    br μ μ (band μ K L B u s) (band μ K L B u s) ≤ W μ K L B (2*u) (2*s) := by
  rw [W_square μ hK hL hB sK sL hu hs]
  exact br_project μ μ hB bB (padded_continuous μ hK hL hB u s)

#print axioms W_band
#print axioms W_square
end Area
