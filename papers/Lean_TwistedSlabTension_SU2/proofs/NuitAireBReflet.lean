import NuitAireBBande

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

include hK hL hB sK sL bB in
lemma W_double (hu : 0 < u) (hs : u < s) :
    W μ K L B u (2*s) ^ 2 ≤ W μ K L B (2*u) (2*s) * Z μ K (2*s) := by
  have hp : 0 < s := by omega
  rw [W_band μ hK hL hB sK hs (show s < 2*s by omega),show 2*s-s=s by omega,
    ← br_self μ hK sK hp]
  exact (br_cauchy μ μ (band_continuous μ hK hL hB u s) (pow_continuous μ hK s)).trans
    (mul_le_mul_of_nonneg_right (band_le μ hK hL hB sK sL bB hu hs) (br_nonneg _ _ _))

include hK hL hB sK sL bB in
lemma W_last (hu : 0 < u) :
    W μ K L B u (2*u) ^ 2 ≤ Z λₘ L (2*u) * Z μ K (2*u) := by
  have hc := pow_continuous λₘ hL u
  have hd := beam_continuous hB hc
  rw [W_br μ hK sK,show 2*u-u=u by omega,← br_self μ hK sK hu,← br_self λₘ hL sL hu]
  exact (br_cauchy μ μ (project_continuous hB hd) (pow_continuous μ hK u)).trans
    (mul_le_mul_of_nonneg_right ((br_project μ μ hB bB hd).trans
      (br_beam μ λₘ hB bB hc)) (br_nonneg _ _ _))

variable {Y : ℕ → ℝ} {w : ℕ → ℕ → ℝ} {E : ℕ → ℝ}

theorem Model.double (D : Model Y w E) (h : 0 < u) (hh : 2*u < M) (he : Even M) :
    w u M ^2 ≤ w (2*u) M * Y M := by
  obtain ⟨X,_,_,_,_,_,_,μ,_,d,K,L,B,hK,hL,hB,sK,sL,bB,hY,hw,_⟩ := D
  obtain ⟨s,rfl⟩ := he
  rw [← two_mul,hw _ _ h (by omega),hw _ _ (by omega) (by omega),hY _ (by omega)]
  exact W_double μ hK hL hB sK sL bB h (by omega)

theorem Model.last (D : Model Y w E) (h : 0 < u) (hh : 2*u = M) :
    w u M ^2 ≤ E M * Y M := by
  obtain ⟨X,_,_,_,_,_,_,μ,_,d,K,L,B,hK,hL,hB,sK,sL,bB,hY,hw,hE⟩ := D
  subst M
  rw [hw _ _ h (by omega),hE _ (by omega),hY _ (by omega)]
  exact W_last μ hK hL hB sK sL bB h

#print axioms Model.double
#print axioms Model.last
end Area
