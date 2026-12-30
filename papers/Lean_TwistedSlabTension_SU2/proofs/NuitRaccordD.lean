import NuitCoupeCap
import NuitWilsonTout
import NuitWilsonMarques

/-! Spectral and normalization parts of the two cuts on the physical
Wilson boxes. Gluing names the remaining geometric integral identities. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip
open MeasureTheory PlanLean2 YM.Copies TwoSigns TwistedSlab Disk Disk.Wilson
set_option maxHeartbeats 1300000

variable {N M t k : ℕ} {β B : ℝ} {S : Sectors}

lemma convert_cut (hm : 1 ≤ M) (hn : 1 ≤ N) (hs : WilsonTraces N β S)
    {A Q : ℕ → ℝ} (g : Nonempty (Glued N (fun v => boxZ β N false M v ^ k) A Q)) :
    Nonempty (Cut N (S.even.top M ^ k) (fun v => S.Z M v ^ k) A Q) := by
  obtain ⟨g⟩ := g
  apply to_cut S hm hn k
  exact { g with zero := fun v hv => (g.zero v hv).trans (congrArg (fun z : ℝ => z ^ k) (hs M v hm hv).1) }

def Gluing (β : ℝ) (f : View N k → ℝ) : Prop :=
  (∀ M, N ≤ M → Nonempty (Glued N (fun v => boxZ β N false M v ^ k)
      (marked β f {0} M) (marked β f {0,1} M))) ∧
  (∀ t, N ≤ t → Nonempty (Glued N (fun v => boxZ β N false t v ^ k)
      (fun M => marked β f {0,1} M t) (fun M => marked β f Finset.univ M t))) ∧
  (∀ M, N ≤ M → Nonempty (Glued N (fun v => boxZ β N false M v ^ k)
      (marked β f {0,2} M) (marked β f Finset.univ M)))

def AllGlued (k : ℕ) : Prop :=
  ∀ (β : ℝ) (N : ℕ), 0 < β → 1 ≤ N → 4 ∣ N →
    ∀ B : ℝ, ∀ f : View N k → ℝ, Measurable f → (∀ z, 0 ≤ f z ∧ f z ≤ B) →
      Gluing β f

theorem bands (hN : 1 ≤ N) (hs : WilsonTraces N β S)
    (f : View N k → ℝ) (hm : Measurable f) (hcap : ∀ x, 0 ≤ f x ∧ f x ≤ B)
    (g : Gluing β f) :
    ∃ b : Bands S N k B, b.Q = marked β f Finset.univ := by
  classical
  obtain ⟨gt,gs,gq⟩ := g
  let c (M) (h : N ≤ M) := Classical.choice (convert_cut (hN.trans h) hN hs (gq M h))
  refine ⟨⟨marked β f {0},marked β f {0,1},marked β f Finset.univ,?_,?_,?_,?_⟩,rfl⟩
  · intro M t hM ht
    exact cost hN (hN.trans hM) (hN.trans ht) f hm hcap hs
  · exact fun M hM => Classical.choice (convert_cut (hN.trans hM) hN hs (gt M hM))
  · intro t ht
    let d := Classical.choice (convert_cut (hN.trans ht) hN hs (gs t ht))
    refine ⟨d.u,d.a,d.b,d.bounded,d.row_norm,?_,d.marked,d.doubled⟩
    intro v hv
    have hh := hN.trans hv
    have h := hN.trans ht
    rw [Sectors.Z, S.even.sym v t hh h, S.odd.sym v t hh h]
    exact d.bare v hv
  · intro M hM
    let d := c M hM
    exact ⟨d.u,d.b,d.bounded,fun i => (sq_nonneg _).trans (d.row_norm i),d.doubled⟩

theorem realization (hg : AllGlued k) (hb : 0 < β) (hN : 1 ≤ N) (hd : 4 ∣ N)
    (B : ℝ) (f : View N k → ℝ) :
    letI := sides_pos hN hN hN
    (trial (Square N) β k).Capped f B →
    ∃ S, WilsonTraces N β S ∧ ∃ b : Bands S N k B,
      b.Q N N = (trial (Square N) β k).four f * S.Z N N ^ k := by
  letI := sides_pos hN hN hN
  intro hc
  obtain ⟨hm,hcap⟩ := capped hc
  obtain ⟨S,hs⟩ := wilson_traces hb hN
  obtain ⟨b,he⟩ := bands hN hs f hm hcap (hg β N hb hN hd B f hm hcap)
  exact ⟨S,hs,b,by rw [he]; exact norm_square hN β f S hs⟩

#print axioms realization
end Tension.Strip
