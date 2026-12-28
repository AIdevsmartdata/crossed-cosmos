import Torus.Rings

/-!
A finite family of pairwise disjoint rings, given by `ρ : K → V → ℤ`. Each site and each edge
gets the label of its ring (or `none`). Once all ring borders are pinned, an edge and its
unpinned ends have the same label.
-/

namespace OAI

universe uE uK uV

noncomputable section
open Set
open scoped BigOperators Classical
namespace ClassicalON.Torus
variable {V : Type uV} {E : Type uE} {K : Type uK}

def DisjointRings (ρ : K → V → ℤ) (N : ℤ) : Prop :=
  ∀ i j, i ≠ j → Disjoint (ring (ρ i) N) (ring (ρ j) N)

def ringLabel (ρ : K → V → ℤ) (N : ℤ) (v : V) : Option K :=
  if h : ∃ i, v ∈ ring (ρ i) N then some h.choose else none

def ringEdgeLabel (left right : E → V) (ρ : K → V → ℤ) (N : ℤ) (e : E) : Option K :=
  if h : ∃ i, left e ∈ ring (ρ i) N ∧ right e ∈ ring (ρ i) N then some h.choose else none

/-- All ring borders. -/
def ringPins (ρ : K → V → ℤ) (N : ℤ) : Set V := {v | ∃ i, ρ i v = N ∨ ρ i v = 2*N}

theorem ring_unique {ρ : K → V → ℤ} {N : ℤ} (hd : DisjointRings ρ N) {v : V} {i j : K}
    (hi : v ∈ ring (ρ i) N) (hj : v ∈ ring (ρ j) N) : i = j := by
  by_contra h
  exact Set.disjoint_left.mp (hd i j h) hi hj

theorem ringLabel_some_iff {ρ : K → V → ℤ} {N : ℤ} (hd : DisjointRings ρ N) (v : V) (i : K) :
    ringLabel ρ N v = some i ↔ v ∈ ring (ρ i) N := by
  unfold ringLabel
  split_ifs with h
  · constructor
    · intro he
      exact Option.some.inj he ▸ h.choose_spec
    · intro hv
      congr 1
      exact ring_unique hd h.choose_spec hv
  · constructor
    · intro he; cases he
    · intro hv; exact False.elim (h ⟨i, hv⟩)

theorem ringEdgeLabel_some_iff (left right : E → V) {ρ : K → V → ℤ} {N : ℤ}
    (hd : DisjointRings ρ N) (e : E) (i : K) :
    ringEdgeLabel left right ρ N e = some i ↔
      left e ∈ ring (ρ i) N ∧ right e ∈ ring (ρ i) N := by
  unfold ringEdgeLabel
  split_ifs with h
  · constructor
    · intro he
      exact Option.some.inj he ▸ h.choose_spec
    · intro hv
      congr 1
      exact ring_unique hd h.choose_spec.1 hv.1
  · constructor
    · intro he; cases he
    · intro hv; exact False.elim (h ⟨i, hv⟩)

theorem ringPins_iff {ρ : K → V → ℤ} {N : ℤ} (hN : 0 ≤ N) (hd : DisjointRings ρ N) (v : V)
    (i : K) (hi : v ∈ ring (ρ i) N) : v ∈ ringPins ρ N ↔ ρ i v = N ∨ ρ i v = 2*N := by
  constructor
  · rintro ⟨j, hj⟩
    have hj' : v ∈ ring (ρ j) N := by
      change N ≤ ρ j v ∧ ρ j v ≤ 2*N
      omega
    exact ring_unique hd hi hj' ▸ hj
  · exact fun h => ⟨i, h⟩

theorem label_of_unpinned (left right : E → V) {ρ : K → V → ℤ} {N : ℤ}
    (hd : DisjointRings ρ N) (hρ : ∀ i, EdgeLipschitz left right (ρ i)) (e : E) (v w : V)
    (he : (v = left e ∧ w = right e) ∨ (v = right e ∧ w = left e)) (hv : v ∉ ringPins ρ N) :
    ringLabel ρ N v = ringEdgeLabel left right ρ N e := by
  cases hl : ringLabel ρ N v with
  | none =>
    cases hel : ringEdgeLabel left right ρ N e with
    | none => rfl
    | some i =>
      have hh := (ringEdgeLabel_some_iff left right hd e i).mp hel
      have hh' : v ∈ ring (ρ i) N := by
        rcases he with ⟨rfl, _⟩ | ⟨rfl, _⟩
        · exact hh.1
        · exact hh.2
      have := (ringLabel_some_iff hd v i).mpr hh'
      rw [hl] at this
      cases this
  | some i =>
    have hi := (ringLabel_some_iff hd v i).mp hl
    have h1 : ρ i v ≠ N := fun h => hv ⟨i, Or.inl h⟩
    have h2 : ρ i v ≠ 2*N := fun h => hv ⟨i, Or.inr h⟩
    have hi' : N ≤ ρ i v ∧ ρ i v ≤ 2*N := hi
    have hs := hρ i e
    symm
    apply (ringEdgeLabel_some_iff left right hd e i).mpr
    rcases he with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact ⟨hi, show N ≤ ρ i (right e) ∧ ρ i (right e) ≤ 2*N by omega⟩
    · exact ⟨show N ≤ ρ i (left e) ∧ ρ i (left e) ≤ 2*N by omega, hi⟩

theorem left_label (left right : E → V) {ρ : K → V → ℤ} {N : ℤ}
    (hd : DisjointRings ρ N) (hρ : ∀ i, EdgeLipschitz left right (ρ i)) (e : E)
    (hv : left e ∉ ringPins ρ N) :
    ringLabel ρ N (left e) = ringEdgeLabel left right ρ N e :=
  label_of_unpinned left right hd hρ e _ _ (Or.inl ⟨rfl, rfl⟩) hv

theorem right_label (left right : E → V) {ρ : K → V → ℤ} {N : ℤ}
    (hd : DisjointRings ρ N) (hρ : ∀ i, EdgeLipschitz left right (ρ i)) (e : E)
    (hv : right e ∉ ringPins ρ N) :
    ringLabel ρ N (right e) = ringEdgeLabel left right ρ N e :=
  label_of_unpinned left right hd hρ e _ _ (Or.inr ⟨rfl, rfl⟩) hv

end ClassicalON.Torus

end

end OAI
