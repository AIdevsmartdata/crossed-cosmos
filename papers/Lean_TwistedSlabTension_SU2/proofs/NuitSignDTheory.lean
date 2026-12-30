import NuitLargeDFamily
import NuitSignDLaw

/-! A bounded, gauge-invariant one-slice detector at every cutoff.
The error per insertion vanishes in the large B limit, uniformly in j. -/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab
open Filter Tension.Telegraph
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192

def SmallLoss (P : ℝ → Run → Prop) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∀ᶠ B : ℝ in atTop, ∀ r, P B r → ∀ j,
    ∀ (S : Tension.Sectors) (σ : ℝ),
      WilsonTraces (r.N j) (r.β j) S → S.Doublet (r.N j) σ →
      1 ≤ r.N j → 0 ≤ σ → 0 ≤ S.gap (9*r.N j) →
      loss (r.N j) (S.gap (9*r.N j)) + S.gap (9*r.N j) ≤ ε

theorem Vanishing.small_loss {P : ℝ → Run → Prop} (hp : Vanishing P) : SmallLoss P := by
  intro ε he
  filter_upwards [hp (min (ε^2/16) (ε/2)) (by positivity)] with B hb
  intro r hr j S σ hw hd hn hs hg
  exact loss_budget he hn hg ((le_add_of_nonneg_left (mul_nonneg (sq_nonneg _) hs)).trans
    (hb r hr j S σ hw hd))

def Visible (r : Run) (B : ℝ) (d : ℕ) (j : ℕ) (c : ℝ) : Prop :=
  let N := r.N j
  ∃ (S : Tension.Sectors) (σ : ℝ) (_i : NeZero N),
    WilsonTraces N (r.β j) S ∧ HasTension S σ ∧ S.Doublet N σ ∧
    Area.Wilson.Loops N (r.β j) σ c ∧
    c ≤ (N:ℝ)^2 * σ ∧
    (r.J₀ ≤ j → rate B / (2 * (d:ℝ)^2) ≤ (N:ℝ)^2 * σ) ∧
    ∀ M : ℕ, 9*N ≤ M →
      EvenGap S M (Real.log 2 / (3*(N:ℝ))) ∧ FullGap S M (c / (N:ℝ)) ∧
      (r.J₀ ≤ j → rate B * (M:ℝ) / (2 * (d:ℝ)^2 * (N:ℝ)^2) ≤ S.gap M) ∧
      ∀ [_m : NeZero M], Measured (r.β j) N M S ∧ CylinderLaw (r.β j) N M S

def SlabSignal : Prop :=
  ∃ (U : ℝ) (k : ℕ) (P : ℝ → Run → Prop), 0 < U ∧ Vanishing P ∧ SmallLoss P ∧
    ∀ᶠ B : ℝ in atTop,
      ∃ d : ℕ, IsLeast {n : ℕ | Tension.Stop (rate B) n} d ∧
        ∃ r : Run, P B r ∧ Refined r ∧ Calibrated r B U k ∧
          ∃ c : ℝ, 0 < c ∧ ∀ j, Visible r B d j c

theorem signal_of_thin (h : ThinDoublet) : SlabSignal := by
  obtain ⟨U,k,P,hU,hp,hs⟩ := h
  refine ⟨U,k,P,hU,hp,hp.small_loss,?_⟩
  filter_upwards [hs] with B he
  obtain ⟨d,hd,r,hr,hf,hb,c,hc,hj⟩ := he
  refine ⟨d,hd,r,hr,hf,hb,c,hc,fun j => ?_⟩
  have hn : 1 ≤ r.N j := Nat.mul_pos hf.1 (hf.2.2.1 j).1
  letI : NeZero (r.N j) := ⟨by omega⟩
  obtain ⟨S,σ,hw,ht,hp',hl,hσ,hτ,hG⟩ := hj j
  refine ⟨S,σ,inferInstance,hw,ht,hp',hl,hσ,hτ,?_⟩
  intro M hm
  obtain ⟨he,hf',hs'⟩ := hG M hm
  refine ⟨he,hf',hs',?_⟩
  intro i
  have hnr : 0 < (r.N j:ℝ) := by exact_mod_cast hn
  have hg := (div_pos hc hnr).trans_le hf'.2
  have ha := measured (hf.2.2.1 j).2 hw hp' hm hg
  exact ⟨ha,ha.cylinders hg⟩

#print axioms signal_of_thin
end TwistedSlab
