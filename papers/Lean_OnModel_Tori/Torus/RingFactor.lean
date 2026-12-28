import Torus.RingLabels

/-!
Product bound for disjoint rings in an arbitrary finite graph. If each ring, taken alone and
with pinned borders, is crossed with probability at most `ε`, then `card K` disjoint rings are
all crossed with probability at most `ε ^ card K` under the free law of the whole graph.
-/

namespace OAI

universe uE uK uV

noncomputable section
open Set
open scoped BigOperators Classical
namespace ClassicalON.Torus
variable {V : Type uV} {E : Type uE} {K : Type uK} [Fintype V] [Fintype E]

/-- Crossing probability of one ring taken alone, with both borders pinned. -/
def ringMean (left right : E → V) (b : E → ℝ) (ρ : V → ℤ) (N : ℤ)
    (f : (RingEdge left right ρ N → Bool) → ℝ) : ℝ :=
  poleBondMean (ringLeft left right ρ N) (ringRight left right ρ N) (fun e => b e.val)
    (ringInner ρ N ∪ ringOuter ρ N) (fun _ => true) f

def ringFreeEquiv {ρ : K → V → ℤ} {N : ℤ} (hN : 0 ≤ N) (hd : DisjointRings ρ N) (i : K) :
    BlockVertex (ringPins ρ N) (ringLabel ρ N) (some i) ≃
      ↥((ringInner (ρ i) N ∪ ringOuter (ρ i) N)ᶜ) where
  toFun v := ⟨⟨v.val.val, (ringLabel_some_iff hd _ i).mp v.property⟩,
    fun hp => v.val.property ⟨i, hp⟩⟩
  invFun v := ⟨⟨v.val.val, fun hp => v.property ((ringPins_iff hN hd _ i v.val.property).mp hp)⟩,
    (ringLabel_some_iff hd _ i).mpr v.val.property⟩
  left_inv _ := rfl
  right_inv _ := rfl

def ringEdgesEquiv (left right : E → V) {ρ : K → V → ℤ} {N : ℤ} (hd : DisjointRings ρ N)
    (i : K) :
    {e : E // ringEdgeLabel left right ρ N e = some i} ≃ RingEdge left right (ρ i) N :=
  Equiv.subtypeEquivRight (fun e => ringEdgeLabel_some_iff left right hd e i)

omit [Fintype V] [Fintype E] in
theorem ring_blockSpin {ρ : K → V → ℤ} {N : ℤ} (hN : 0 ≤ N) (hd : DisjointRings ρ N) (i : K)
    (s : ↥((ringInner (ρ i) N ∪ ringOuter (ρ i) N)ᶜ) → Spin 3) (v : RingVertex (ρ i) N) :
    glueFamily (ringInner (ρ i) N ∪ ringOuter (ρ i) N) (fun _ => poleSpin true) s v =
      blockSpin (ringPins ρ N) (ringLabel ρ N) (some i)
        (fun w => s (ringFreeEquiv hN hd i w)) v.val := by
  by_cases hp : v ∈ ringInner (ρ i) N ∪ ringOuter (ρ i) N
  · have hB : v.val ∈ ringPins ρ N := ⟨i, hp⟩
    rw [show glueFamily (ringInner (ρ i) N ∪ ringOuter (ρ i) N) (fun _ => poleSpin true) s v =
      poleSpin true from glueFamily_in _ _ _ ⟨v, hp⟩]
    simp only [blockSpin, hB, ↓reduceDIte]
  · have hB : v.val ∉ ringPins ρ N := fun h =>
      hp ((ringPins_iff hN hd v.val i v.property).mp h)
    have hl : ringLabel ρ N v.val = some i := (ringLabel_some_iff hd v.val i).mpr v.property
    rw [show glueFamily (ringInner (ρ i) N ∪ ringOuter (ρ i) N) (fun _ => poleSpin true) s v =
      s ⟨v, hp⟩ from glueFamily_out _ _ _ ⟨v, hp⟩]
    simp only [blockSpin, hB, hl, ↓reduceDIte]
    rfl

theorem ring_blockMean (left right : E → V) (b : E → ℝ) {ρ : K → V → ℤ} {N : ℤ} (hN : 0 ≤ N)
    (hd : DisjointRings ρ N) (i : K) (f : (RingEdge left right (ρ i) N → Bool) → ℝ) :
    ringMean left right b (ρ i) N f =
    blockBondMean left right b (ringPins ρ N) (ringLabel ρ N) (ringEdgeLabel left right ρ N)
      (some i) (fun η => f (arrowEquiv (ringEdgesEquiv left right hd i) η)) := by
  apply blockBondMean_local left right b (ringPins ρ N) (ringLabel ρ N)
    (ringEdgeLabel left right ρ N) (some i) (ringLeft left right (ρ i) N)
    (ringRight left right (ρ i) N) (fun e => b e.val) (ringInner (ρ i) N ∪ ringOuter (ρ i) N)
    (ringFreeEquiv hN hd i) (ringEdgesEquiv left right hd i)
  · intro e; rfl
  · intro s e
    exact ring_blockSpin hN hd i s (ringLeft left right (ρ i) N (ringEdgesEquiv left right hd i e))
  · intro s e
    exact ring_blockSpin hN hd i s (ringRight left right (ρ i) N (ringEdgesEquiv left right hd i e))

variable [Fintype K]

theorem rings_factor (left right : E → V) (b : E → ℝ) {ρ : K → V → ℤ} {N : ℤ} (hN : 0 ≤ N)
    (hd : DisjointRings ρ N) (hρ : ∀ i, EdgeLipschitz left right (ρ i))
    (f : (i : K) → (RingEdge left right (ρ i) N → Bool) → ℝ) :
    poleBondMean left right b (ringPins ρ N) (fun _ => true)
      (fun η => ∏ i, f i (fun e => η e.val)) = ∏ i, ringMean left right b (ρ i) N (f i) := by
  let F : (k : Option K) → ({e : E // ringEdgeLabel left right ρ N e = k} → Bool) → ℝ :=
    fun k => match k with
    | none => fun _ => 1
    | some i => fun η => f i (arrowEquiv (ringEdgesEquiv left right hd i) η)
  have he (η : E → Bool) : (∏ k, F k (fun e => η e.val)) = ∏ i, f i (fun e => η e.val) := by
    rw [Fintype.prod_option]
    simp only [F, one_mul]
    rfl
  have hp := poleBondMean_blocks left right b (ringPins ρ N) (ringLabel ρ N)
    (ringEdgeLabel left right ρ N) (left_label left right hd hρ) (right_label left right hd hρ) F
  simpa only [he, Fintype.prod_option, F, blockBondMean_one, one_mul,
    ← ring_blockMean left right b hN hd] using hp

omit [Fintype K] in
theorem ringMean_nonneg (left right : E → V) (b : E → ℝ) (hb : ∀ e, 0 ≤ b e) {ρ : K → V → ℤ}
    {N : ℤ} (hN : 0 ≤ N) (hd : DisjointRings ρ N) (i : K)
    {f : (RingEdge left right (ρ i) N → Bool) → ℝ} (hf : ∀ η, 0 ≤ f η) :
    0 ≤ ringMean left right b (ρ i) N f := by
  rw [ring_blockMean left right b hN hd i]
  exact blockBondMean_nonneg _ _ _ hb _ _ _ _ (fun η => hf _)

theorem rings_small (left right : E → V) (b : E → ℝ) (hb : ∀ e, 0 ≤ b e) {ρ : K → V → ℤ}
    {N : ℤ} (hN : 0 ≤ N) (hd : DisjointRings ρ N) (hρ : ∀ i, EdgeLipschitz left right (ρ i))
    (ε : ℝ) (hε : ∀ i, ringMean left right b (ρ i) N
      (crossingIndicator (ringLeft left right (ρ i) N) (ringRight left right (ρ i) N)
        (ringInner (ρ i) N) (ringOuter (ρ i) N)) ≤ ε) :
    freeBondMean left right b (fun η => ∏ i, ringIndicator left right (ρ i) N η) ≤
      ε^Fintype.card K := by
  apply le_trans (freeBondMean_le_poleBondMean _ _ _ hb (ringPins ρ N) _
    (fun η => Finset.prod_nonneg (fun i _ => ringIndicator_nonneg _ _ _ _ η)) ?_)
  · have h := rings_factor left right b hN hd hρ (fun i =>
      crossingIndicator (ringLeft left right (ρ i) N) (ringRight left right (ρ i) N)
        (ringInner (ρ i) N) (ringOuter (ρ i) N))
    change poleBondMean left right b (ringPins ρ N) (fun _ => true)
      (fun η => ∏ i, ringIndicator left right (ρ i) N η) = _ at h
    rw [h]
    calc
      _ ≤ ∏ _i : K, ε := by
        apply Finset.prod_le_prod₀
        · intro i _
          exact ringMean_nonneg left right b hb hN hd i (fun η => crossingIndicator_nonneg _ _ _ _ _)
        · intro i _
          exact hε i
      _ = ε^Fintype.card K := by simp
  · intro η ξ h
    apply Finset.prod_le_prod₀
    · intro i _; exact ringIndicator_nonneg _ _ _ _ η
    · intro i _; exact ringIndicator_monotone _ _ _ _ h

end ClassicalON.Torus

end

end OAI
