import OAI.Probability.ClassicalON.Main

/-!
Rings in an arbitrary graph. A function `ρ : V → ℤ` plays the role of the distance to a
centre; the ring is `N ≤ ρ ≤ 2N`. If `ρ` changes by at most one along each edge, an open
path from `ρ ≤ N` to `ρ ≥ 2N` crosses the ring inside the ring.
-/

namespace OAI

universe uE uV

noncomputable section
open Set
open scoped BigOperators Classical
namespace ClassicalON.Torus
variable {V : Type uV} {E : Type uE}

def ring (ρ : V → ℤ) (N : ℤ) : Set V := {v | N ≤ ρ v ∧ ρ v ≤ 2*N}

abbrev RingVertex (ρ : V → ℤ) (N : ℤ) := {v : V // v ∈ ring ρ N}

abbrev RingEdge (left right : E → V) (ρ : V → ℤ) (N : ℤ) :=
  {e : E // left e ∈ ring ρ N ∧ right e ∈ ring ρ N}

def ringLeft (left right : E → V) (ρ : V → ℤ) (N : ℤ) (e : RingEdge left right ρ N) :
    RingVertex ρ N := ⟨left e.val, e.property.1⟩

def ringRight (left right : E → V) (ρ : V → ℤ) (N : ℤ) (e : RingEdge left right ρ N) :
    RingVertex ρ N := ⟨right e.val, e.property.2⟩

def ringInner (ρ : V → ℤ) (N : ℤ) : Set (RingVertex ρ N) := {v | ρ v.val = N}
def ringOuter (ρ : V → ℤ) (N : ℤ) : Set (RingVertex ρ N) := {v | ρ v.val = 2*N}

/-- One if the ring is crossed by an open path that stays in the ring, zero otherwise. -/
def ringIndicator (left right : E → V) (ρ : V → ℤ) (N : ℤ) (η : E → Bool) : ℝ :=
  crossingIndicator (ringLeft left right ρ N) (ringRight left right ρ N)
    (ringInner ρ N) (ringOuter ρ N) (fun e => η e.val)

theorem ringIndicator_nonneg (left right : E → V) (ρ : V → ℤ) (N : ℤ) (η : E → Bool) :
    0 ≤ ringIndicator left right ρ N η := crossingIndicator_nonneg _ _ _ _ _

theorem ringIndicator_monotone (left right : E → V) (ρ : V → ℤ) (N : ℤ) :
    Monotone (ringIndicator left right ρ N) := by
  intro η ξ h
  apply crossingIndicator_monotone
  intro e
  exact h e.val

def EdgeLipschitz (left right : E → V) (ρ : V → ℤ) : Prop :=
  ∀ e, ρ (left e) ≤ ρ (right e) + 1 ∧ ρ (right e) ≤ ρ (left e) + 1

/-- Extension of signs from the ring: `false` inside, `true` outside. -/
def extendRingSign (ρ : V → ℤ) (N : ℤ) (s : RingVertex ρ N → Bool) (v : V) : Bool :=
  if h : v ∈ ring ρ N then s ⟨v, h⟩ else decide (2*N < ρ v)

theorem extendRingSign_in (ρ : V → ℤ) (N : ℤ) (s : RingVertex ρ N → Bool)
    (v : RingVertex ρ N) : extendRingSign ρ N s v.val = s v := by
  simp only [extendRingSign, v.property, ↓reduceDIte]

theorem extendRingSign_inner (ρ : V → ℤ) (N : ℤ) (hN : 0 < N) (s : RingVertex ρ N → Bool)
    (hs : ∀ v ∈ ringInner ρ N ∪ ringOuter ρ N, s v = layerSigns (ringInner ρ N) v)
    (v : V) (hv : ρ v ≤ N) : extendRingSign ρ N s v = false := by
  unfold extendRingSign
  split_ifs with h
  · have hw : (⟨v, h⟩ : RingVertex ρ N) ∈ ringInner ρ N := le_antisymm hv h.1
    have hh := hs _ (Or.inl hw)
    simpa only [layerSigns, hw, ite_true] using hh
  · have hh : ¬2*N < ρ v := by omega
    simp only [decide_eq_false hh]

theorem extendRingSign_outer (ρ : V → ℤ) (N : ℤ) (hN : 0 < N) (s : RingVertex ρ N → Bool)
    (hs : ∀ v ∈ ringInner ρ N ∪ ringOuter ρ N, s v = layerSigns (ringInner ρ N) v)
    (v : V) (hv : 2*N ≤ ρ v) : extendRingSign ρ N s v = true := by
  unfold extendRingSign
  split_ifs with h
  · have hw : (⟨v, h⟩ : RingVertex ρ N) ∈ ringOuter ρ N := le_antisymm h.2 hv
    have hw' : (⟨v, h⟩ : RingVertex ρ N) ∉ ringInner ρ N := by
      change ρ v ≠ N
      omega
    have hh := hs _ (Or.inr hw)
    simpa only [layerSigns, hw', ite_false] using hh
  · have hh : 2*N < ρ v := by
      by_contra hn
      exact h ⟨by omega, by omega⟩
    simp only [decide_eq_true hh]

theorem extendRingSign_compatible (left right : E → V) (ρ : V → ℤ) (N : ℤ) (hN : 0 < N)
    (hρ : EdgeLipschitz left right ρ) (η : E → Bool) (s : RingVertex ρ N → Bool)
    (hs : s ∈ prescribedCompatibleSigns (ringLeft left right ρ N) (ringRight left right ρ N)
      (ringInner ρ N ∪ ringOuter ρ N) (layerSigns (ringInner ρ N)) (fun e => η e.val)) :
    extendRingSign ρ N s ∈ compatibleSigns left right η := by
  intro e he
  have hstep := hρ e
  by_cases h1 : ρ (left e) < N
  · rw [extendRingSign_inner ρ N hN s hs.2 (left e) (by omega),
      extendRingSign_inner ρ N hN s hs.2 (right e) (by omega)]
  by_cases h2 : 2*N < ρ (left e)
  · rw [extendRingSign_outer ρ N hN s hs.2 (left e) (by omega),
      extendRingSign_outer ρ N hN s hs.2 (right e) (by omega)]
  by_cases h3 : ρ (right e) < N
  · rw [extendRingSign_inner ρ N hN s hs.2 (left e) (by omega),
      extendRingSign_inner ρ N hN s hs.2 (right e) (by omega)]
  by_cases h4 : 2*N < ρ (right e)
  · rw [extendRingSign_outer ρ N hN s hs.2 (left e) (by omega),
      extendRingSign_outer ρ N hN s hs.2 (right e) (by omega)]
  let e' : RingEdge left right ρ N := ⟨e, ⟨by omega, by omega⟩, ⟨by omega, by omega⟩⟩
  have hcomp : s (ringLeft left right ρ N e') = s (ringRight left right ρ N e') := hs.1 e' he
  rw [← extendRingSign_in ρ N s (ringLeft left right ρ N e'),
    ← extendRingSign_in ρ N s (ringRight left right ρ N e')] at hcomp
  exact hcomp

theorem ring_crossed (left right : E → V) (ρ : V → ℤ) (N : ℤ) (hN : 0 < N)
    (hρ : EdgeLipschitz left right ρ) (η : E → Bool) (x y : V) (hx : ρ x ≤ N) (hy : 2*N ≤ ρ y)
    (hxy : bondConnected left right η x y) : ringIndicator left right ρ N η = 1 := by
  have hd : Disjoint (ringInner ρ N) (ringOuter ρ N) := by
    apply Set.disjoint_left.mpr
    intro v hv hw
    change ρ v.val = N at hv
    change ρ v.val = 2*N at hw
    omega
  have hc : bondCrossing (ringLeft left right ρ N) (ringRight left right ρ N)
      (ringInner ρ N) (ringOuter ρ N) (fun e => η e.val) := by
    by_contra hn
    obtain ⟨s, hs⟩ := (layerSigns_consistent_iff (ringLeft left right ρ N)
      (ringRight left right ρ N) _ _ hd _).mpr hn
    have he := compatibleSigns_connected _ _ η
      (extendRingSign_compatible left right ρ N hN hρ η s hs) hxy
    rw [extendRingSign_inner ρ N hN s hs.2 x hx, extendRingSign_outer ρ N hN s hs.2 y hy] at he
    cases he
  exact ite_eq_left hc

end ClassicalON.Torus

end

end OAI
