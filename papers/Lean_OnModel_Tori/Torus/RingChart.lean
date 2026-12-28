import Torus.RingFactor

/-!
Transport of the planar estimate `centered_crossing_small`. If a ring of a finite graph has a
chart `φ` into `ℤ²` (injective on sites, injective on edges, edges go to lattice edges, `ρ` is
the sup norm of the chart), then the ring is crossed with probability at most `ε`.
-/

namespace OAI

universe uE uV

noncomputable section
open Set
open scoped BigOperators Classical
namespace ClassicalON.Torus
variable {V : Type uV} {E : Type uE} [Fintype V] [Fintype E]

structure RingChart (left right : E → V) (ρ : V → ℤ) (N : ℤ) (φ : V → Site) : Prop where
  injective : ∀ v w : RingVertex ρ N, φ v.val = φ w.val → v = w
  edge_injective : ∀ e f : RingEdge left right ρ N,
    left e.val = left f.val → right e.val = right f.val → e = f
  neighbor : ∀ e : RingEdge left right ρ N, PositiveNeighbor (φ (left e.val)) (φ (right e.val))
  radius : ∀ v : RingVertex ρ N, siteRadius 0 (φ v.val) = ρ v.val

namespace RingChart
variable {left right : E → V} {ρ : V → ℤ} {N : ℤ} {φ : V → Site}

def sites (φ : V → Site) (ρ : V → ℤ) (N : ℤ) : Finset Site :=
  Finset.univ.image (fun v : RingVertex ρ N => φ v.val)

def toSite (φ : V → Site) (ρ : V → ℤ) (N : ℤ) (v : RingVertex ρ N) : sites φ ρ N :=
  ⟨φ v.val, Finset.mem_image_of_mem _ (Finset.mem_univ v)⟩

def graph (h : RingChart left right ρ N φ) : LatticeGraph where
  vertices := sites φ ρ N
  edges := Finset.univ.image (fun e : RingEdge left right ρ N =>
    (toSite φ ρ N (ringLeft left right ρ N e), toSite φ ρ N (ringRight left right ρ N e)))
  nearest e he := by
    obtain ⟨f, _, rfl⟩ := Finset.mem_image.mp he
    exact h.neighbor f

omit [Fintype E] in
theorem toSite_bijective (h : RingChart left right ρ N φ) :
    Function.Bijective (toSite φ ρ N) := by
  constructor
  · intro v w hvw
    exact h.injective v w (congrArg Subtype.val hvw)
  · rintro ⟨w, hw⟩
    obtain ⟨v, _, rfl⟩ := Finset.mem_image.mp hw
    exact ⟨v, rfl⟩

def toEdge (h : RingChart left right ρ N φ) (e : RingEdge left right ρ N) : h.graph.edges :=
  ⟨(toSite φ ρ N (ringLeft left right ρ N e), toSite φ ρ N (ringRight left right ρ N e)),
    Finset.mem_image_of_mem _ (Finset.mem_univ e)⟩

theorem toEdge_bijective (h : RingChart left right ρ N φ) : Function.Bijective h.toEdge := by
  constructor
  · intro e f hef
    have hp := congrArg Subtype.val hef
    have h1 := h.toSite_bijective.1 (congrArg Prod.fst hp)
    have h2 := h.toSite_bijective.1 (congrArg Prod.snd hp)
    exact h.edge_injective e f (congrArg Subtype.val h1) (congrArg Subtype.val h2)
  · rintro ⟨w, hw⟩
    obtain ⟨e, _, rfl⟩ := Finset.mem_image.mp hw
    exact ⟨e, rfl⟩

end RingChart

theorem charted_ring_small (β : ℝ) (hβ : 0 ≤ β) (ε : ℝ) (hε : 0 < ε) :
    ∃ N : ℕ, 0 < N ∧ ∀ {V : Type uV} {E : Type uE} [Fintype V] [Fintype E]
      (left right : E → V) (b : E → ℝ), (∀ e, 0 ≤ b e ∧ b e ≤ β) →
      ∀ (ρ : V → ℤ) (φ : V → Site), RingChart left right ρ N φ →
      ringMean left right b ρ N (crossingIndicator (ringLeft left right ρ N)
        (ringRight left right ρ N) (ringInner ρ N) (ringOuter ρ N)) ≤ ε := by
  obtain ⟨k, _, hs⟩ := LatticeGraph.centered_crossing_small β hβ ε hε
  refine ⟨2^k, by positivity, ?_⟩
  intro V E _ _ left right b hb ρ φ h
  let H := h.graph
  let ev : RingVertex ρ (2^k:ℕ) ≃ H.vertices := Equiv.ofBijective _ h.toSite_bijective
  let ee : RingEdge left right ρ (2^k:ℕ) ≃ H.edges := Equiv.ofBijective _ h.toEdge_bijective
  let I := ringInner ρ (2^k:ℕ)
  let O := ringOuter ρ (2^k:ℕ)
  let I' : Set H.vertices := ev.symm ⁻¹' I
  let O' : Set H.vertices := ev.symm ⁻¹' O
  have hi (v) : ev v ∈ I' ↔ v ∈ I := by
    simp only [I', mem_preimage, Equiv.symm_apply_apply]
  have ho (v) : ev v ∈ O' ↔ v ∈ O := by
    simp only [O', mem_preimage, Equiv.symm_apply_apply]
  have hl (e) : (ee e).val.1 = ev (ringLeft left right ρ (2^k:ℕ) e) := rfl
  have hr (e) : (ee e).val.2 = ev (ringRight left right ρ (2^k:ℕ) e) := rfl
  have he (η : H.edges → Bool) :
      crossingIndicator (fun e : H.edges => e.val.1) (fun e => e.val.2) I' O' η =
        crossingIndicator (ringLeft left right ρ (2^k:ℕ)) (ringRight left right ρ (2^k:ℕ)) I O
          (fun e => η (ee e)) := by
    unfold crossingIndicator
    rw [bondCrossing_reindex ev ee _ _ _ _ hl hr I O I' O' hi ho]
  have hrad (v) : siteRadius 0 (ev v).val = ρ v.val := h.radius v
  have hmean := poleBondMean_reindex ev ee (ringLeft left right ρ (2^k:ℕ))
    (ringRight left right ρ (2^k:ℕ)) (fun e : H.edges => e.val.1) (fun e => e.val.2)
    (fun e => b e.val) (fun e => b (ee.symm e).val) (I ∪ O) (I' ∪ O')
    (fun e => by simp) hl hr (fun v => by simp only [mem_union, hi, ho])
    (crossingIndicator (ringLeft left right ρ (2^k:ℕ)) (ringRight left right ρ (2^k:ℕ)) I O)
  have hsmall := hs H 0
    (by
      intro v
      obtain ⟨v, rfl⟩ := ev.surjective v
      rw [hrad]
      exact v.property.2)
    (fun e => b (ee.symm e).val) (fun e => hb _) I' O'
    (by
      intro v hv
      obtain ⟨v, rfl⟩ := ev.surjective v
      rw [hrad]
      exact le_of_eq ((hi v).mp hv))
    (by
      intro v hv
      obtain ⟨v, rfl⟩ := ev.surjective v
      rw [hrad]
      exact le_of_eq ((ho v).mp hv).symm)
  rw [funext he, hmean] at hsmall
  exact hsmall

end ClassicalON.Torus

end

end OAI
