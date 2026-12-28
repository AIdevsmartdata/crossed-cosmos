import Torus.Statement
import Torus.Cyclic
import Torus.RingChart

/-!
The radius `radius z v` on the torus (larger of the two cyclic distances), and the chart
`chart z` of a ring of radii `N ≤ radius ≤ 2N` when both sides are at least `4N + 2`.
-/

namespace OAI

noncomputable section
open scoped Classical
namespace ClassicalON.Torus
variable {L₁ L₂ : ℕ}

def radius (z v : TorusSite L₁ L₂) : ℤ := max (cyc (v.1 - z.1)) (cyc (v.2 - z.2))

theorem radius_le_iff (z v : TorusSite L₁ L₂) (R : ℤ) :
    radius z v ≤ R ↔ cyc (v.1 - z.1) ≤ R ∧ cyc (v.2 - z.2) ≤ R := max_le_iff

theorem radius_nonneg (z v : TorusSite L₁ L₂) : 0 ≤ radius z v :=
  le_trans (cyc_nonneg _) (le_max_left _ _)

@[simp] theorem radius_self (z : TorusSite L₁ L₂) : radius z z = 0 := by simp [radius]

theorem radius_symm (z v : TorusSite L₁ L₂) : radius z v = radius v z := by
  unfold radius
  rw [cyc_sub_comm v.1, cyc_sub_comm v.2]

theorem torusDistance_eq (x y : TorusSite L₁ L₂) : torusDistance x y = (radius x y : ℝ) := by
  rw [radius_symm]
  rfl

theorem radius_triangle [NeZero L₁] [NeZero L₂] (x y z : TorusSite L₁ L₂) :
    radius x z ≤ radius x y + radius y z := by
  have h1 := cyc_add (y.1 - x.1) (z.1 - y.1)
  have h2 := cyc_add (y.2 - x.2) (z.2 - y.2)
  rw [show (y.1 - x.1) + (z.1 - y.1) = z.1 - x.1 by ring] at h1
  rw [show (y.2 - x.2) + (z.2 - y.2) = z.2 - x.2 by ring] at h2
  have h3 := (radius_le_iff x y _).mp le_rfl
  have h4 := (radius_le_iff y z _).mp le_rfl
  exact (radius_le_iff _ _ _).mpr ⟨by omega, by omega⟩

theorem radius_edge [NeZero L₁] [NeZero L₂] (e : TorusEdge L₁ L₂) :
    radius (edgeStart e) (edgeEnd e) ≤ 1 := by
  obtain ⟨v, d⟩ := e
  cases d
  · exact (radius_le_iff _ _ _).mpr ⟨by simpa [edgeStart, edgeEnd] using cyc_one,
      by simp [edgeStart, edgeEnd]⟩
  · exact (radius_le_iff _ _ _).mpr ⟨by simp [edgeStart, edgeEnd],
      by simpa [edgeStart, edgeEnd] using cyc_one⟩

theorem radius_lipschitz [NeZero L₁] [NeZero L₂] (z : TorusSite L₁ L₂) :
    EdgeLipschitz edgeStart edgeEnd (radius z) := by
  intro e
  have h := radius_edge e
  have h1 := radius_triangle z (edgeStart e) (edgeEnd e)
  have h2 := radius_triangle z (edgeEnd e) (edgeStart e)
  rw [radius_symm (edgeEnd e)] at h2
  omega

def chart (z v : TorusSite L₁ L₂) : Site := ((v.1 - z.1).valMinAbs, (v.2 - z.2).valMinAbs)

theorem radius_chart (z v : TorusSite L₁ L₂) : siteRadius 0 (chart z v) = radius z v := by
  simp [siteRadius, chart, radius, cyc]

theorem chart_injective (z : TorusSite L₁ L₂) : Function.Injective (chart z) := by
  intro v w h
  have h1 := ZMod.injective_valMinAbs (congrArg Prod.fst h)
  have h2 := ZMod.injective_valMinAbs (congrArg Prod.snd h)
  exact Prod.ext (sub_left_injective h1) (sub_left_injective h2)

theorem chart_neighbor [NeZero L₁] [NeZero L₂] (z : TorusSite L₁ L₂) (R : ℤ)
    (h₁ : 2*R + 2 ≤ L₁) (h₂ : 2*R + 2 ≤ L₂) (e : TorusEdge L₁ L₂)
    (he : radius z (edgeStart e) ≤ R) :
    PositiveNeighbor (chart z (edgeStart e)) (chart z (edgeEnd e)) := by
  have hr := (radius_le_iff _ _ _).mp he
  obtain ⟨v, d⟩ := e
  cases d
  · left
    refine ⟨?_, rfl⟩
    change (v.1 + 1 - z.1).valMinAbs = (v.1 - z.1).valMinAbs + 1
    rw [add_sub_right_comm]
    exact valMinAbs_add_one _ R hr.1 h₁
  · right
    refine ⟨rfl, ?_⟩
    change (v.2 + 1 - z.2).valMinAbs = (v.2 - z.2).valMinAbs + 1
    rw [add_sub_right_comm]
    exact valMinAbs_add_one _ R hr.2 h₂

theorem torus_ringChart [NeZero L₁] [NeZero L₂] (z : TorusSite L₁ L₂) (N : ℤ)
    (h₁ : 4*N + 2 ≤ L₁) (h₂ : 4*N + 2 ≤ L₂) :
    RingChart edgeStart edgeEnd (radius z) N (chart z) where
  injective v w h := Subtype.ext (chart_injective z h)
  neighbor e := chart_neighbor z (2*N) (by omega) (by omega) e.val e.property.1.2
  radius v := radius_chart z v.val
  edge_injective e f hs he := by
    have h1 := chart_neighbor z (2*N) (by omega) (by omega) e.val e.property.1.2
    have h2 := chart_neighbor z (2*N) (by omega) (by omega) f.val f.property.1.2
    apply Subtype.ext
    obtain ⟨⟨v, d⟩, _⟩ := e
    obtain ⟨⟨w, c⟩, _⟩ := f
    change v = w at hs
    subst hs
    dsimp only at he h1 h2 ⊢
    have hv : ∀ c : Bool, edgeStart ((v, c) : TorusEdge L₁ L₂) = v := fun _ => rfl
    have ht : (chart z (edgeEnd ((v, true) : TorusEdge L₁ L₂))).1 = (chart z v).1 := rfl
    have hf : (chart z (edgeEnd ((v, false) : TorusEdge L₁ L₂))).2 = (chart z v).2 := rfl
    cases d <;> cases c
    · rfl
    · rw [← he, hv] at h2
      rw [hv] at h1
      rw [← he] at ht
      rcases h1 with h1 | h1 <;> omega
    · rw [he, hv] at h1
      rw [hv] at h2
      rw [he] at ht
      rcases h2 with h2 | h2 <;> omega
    · rfl

/-- Estimate for one torus ring, any centre, uniform in the torus. -/
theorem torus_ring_small (β : ℝ) (hβ : 0 ≤ β) (ε : ℝ) (hε : 0 < ε) :
    ∃ N : ℕ, 0 < N ∧ ∀ (L₁ L₂ : ℕ) [NeZero L₁] [NeZero L₂], 4*N + 2 ≤ L₁ → 4*N + 2 ≤ L₂ →
      ∀ b : TorusEdge L₁ L₂ → ℝ, (∀ e, 0 ≤ b e ∧ b e ≤ β) → ∀ z : TorusSite L₁ L₂,
      ringMean edgeStart edgeEnd b (radius z) N
        (crossingIndicator (ringLeft edgeStart edgeEnd (radius z) N)
          (ringRight edgeStart edgeEnd (radius z) N) (ringInner (radius z) N)
          (ringOuter (radius z) N)) ≤ ε := by
  obtain ⟨N, hN, h⟩ := charted_ring_small β hβ ε hε
  refine ⟨N, hN, ?_⟩
  intro L₁ L₂ _ _ h₁ h₂ b hb z
  exact h edgeStart edgeEnd b hb (radius z) (chart z)
    (torus_ringChart z N (by exact_mod_cast h₁) (by exact_mod_cast h₂))

theorem rings_disjoint [NeZero L₁] [NeZero L₂] {K : Type*} (N : ℤ) (z : K → TorusSite L₁ L₂)
    (hz : ∀ i j, i ≠ j → 4*N < radius (z i) (z j)) :
    DisjointRings (fun i => radius (z i)) N := by
  intro i j hij
  apply Set.disjoint_left.mpr
  intro v hv hw
  have ht := radius_triangle (z i) v (z j)
  rw [radius_symm v (z j)] at ht
  have := hz i j hij
  have h1 : radius (z i) v ≤ 2*N := hv.2
  have h2 : radius (z j) v ≤ 2*N := hw.2
  omega

end ClassicalON.Torus

end

end OAI
