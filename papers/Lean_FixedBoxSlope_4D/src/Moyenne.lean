import Score
import LogBeta
noncomputable section
namespace OneSmallBox
open Set Descent MeasureTheory
set_option autoImplicit false
set_option maxHeartbeats 1300000

local instance : SecondCountableTopology (Matrix (Fin 2) (Fin 2) ℂ) :=
  inferInstanceAs (SecondCountableTopology (Fin 2 → Fin 2 → ℂ))
local instance : SecondCountableTopology SU2 := TopologicalSpace.Subtype.secondCountableTopology _
local instance : IsProbabilityMeasure haar := by
  constructor
  simpa [haar] using (Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts SU2)))

def facesR (a b c d : ℕ) : ℝ := 6 * (a:ℝ) * b * c * d

def plaquetteMean (a b c d : ℕ) (β : ℝ) : ℝ :=
  ((∫ u : Link a b c d → SU2, Real.exp (-β * action a b c d u) *
    (∑ p : Site a b c d × Plane, halfTrace (plaquette a b c d u p))
      ∂(Measure.pi fun _ => haar)) / Z β a b c d) / facesR a b c d

lemma plaquette_sum (a b c d : ℕ) (u : Link a b c d → SU2) :
    (∑ p : Site a b c d × Plane, halfTrace (plaquette a b c d u p)) =
      facesR a b c d + -action a b c d u := by
  have hp : Fintype.card Plane = 6 := by decide
  unfold facesR action
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ]
  simp only [nsmul_eq_mul, Fintype.card_prod, Fintype.card_fin, hp]
  push_cast
  ring

lemma mean_eq (a b c d : ℕ) (β : ℝ) (hz : 0 < Z β a b c d) :
    plaquetteMean a b c d β = (facesR a b c d + negEnergy a b c d β) / facesR a b c d := by
  let μ : Measure (Link a b c d → SU2) := Measure.pi fun _ => haar
  let f := fun u => Real.exp (-β * action a b c d u)
  have hc : Continuous f := (continuous_const.mul (continuous_action a b c d)).rexp
  have h₁ : Integrable (fun u => f u * facesR a b c d) μ :=
    (hc.mul continuous_const).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h₂ : Integrable (fun u => f u * (-action a b c d u)) μ :=
    (hc.mul (continuous_action a b c d).neg).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  unfold plaquetteMean
  simp_rw [plaquette_sum, mul_add]
  rw [integral_add h₁ h₂, integral_mul_const, add_div]
  change ((Z β a b c d * _ / Z β a b c d + _) / _) = _
  rw [mul_div_cancel_left₀ _ hz.ne']
  rfl

def plaquetteSignal (n : ℕ) (β : ℝ) : ℝ :=
  18 * (2*(n:ℝ))^4 * (plaquetteMean (3*n/2) (2*n) (2*n) (2*n) β -
    plaquetteMean (2*n) (2*n) (2*n) (2*n) β)

lemma score_eq (n : ℕ) (β : ℝ) (hn : 0 < n) (he : 2 ∣ n)
    (hs : 0 < Z β (3*n/2) (2*n) (2*n) (2*n))
    (hl : 0 < Z β (2*n) (2*n) (2*n) (2*n)) :
    score n β = plaquetteSignal n β := by
  obtain ⟨k,rfl⟩ := he
  have hk : 0 < k := by omega
  unfold plaquetteSignal score
  rw [mean_eq _ _ _ _ _ hs, mean_eq _ _ _ _ _ hl,
    show 3 * (2 * k) / 2 = 3*k by omega]
  unfold facesR
  push_cast
  field_simp
  ring

/-- A single positive constant on a closed band for the difference between
the short-box and long-box mean plaquettes. This statement remains open. -/
def Signal (w : ℝ → ℝ) (β₀ C : ℝ) : Prop :=
  ∃ (n₀ : ℕ) (m : ℝ), 0 < m ∧ ∀ n : ℕ, n₀ ≤ n → 0 < n → 4 ∣ n →
    ∀ β : ℝ, β₀ ≤ β → G n β ∈ Icc threshold C → m ≤ w β * plaquetteSignal n β

theorem signal_iff {β₀ C : ℝ} (hC : threshold ≤ C)
    (hp : ∀ (β : ℝ) (a b c d : ℕ), 0 < Z β a b c d) (w : ℝ → ℝ) :
    Signal w β₀ C ↔ Slope G w β₀ threshold C := by
  have hd (n : ℕ) (β : ℝ) (hn : 0 < n) (h4 : 4 ∣ n) :
      HasDerivAt (G n) (plaquetteSignal n β) β := by
    rw [← score_eq n β hn (by omega) (hp _ _ _ _ _) (hp _ _ _ _ _)]
    exact G_score_at n β (hp _ _ _ _ _) (hp _ _ _ _ _)
  constructor
  · rintro ⟨n₀,m,hm,h⟩
    refine ⟨n₀,fun _ => m, continuousOn_const, fun _ _ => hm, ?_⟩
    intro n h₀ hn h4 β hb hg
    exact ⟨_,hd n β hn h4, h n h₀ hn h4 β hb hg⟩
  · rintro ⟨n₀,φ,hφ,hpos,h⟩
    obtain ⟨m,hm,hmin⟩ := lowerOnCompact hC hφ hpos
    refine ⟨n₀,m,hm,?_⟩
    intro n h₀ hn h4 β hb hg
    obtain ⟨d,hder,hbound⟩ := h n h₀ hn h4 β hb hg
    rw [← hder.unique (hd n β hn h4)]
    exact (hmin _ hg).trans hbound

#print axioms signal_iff
end OneSmallBox
