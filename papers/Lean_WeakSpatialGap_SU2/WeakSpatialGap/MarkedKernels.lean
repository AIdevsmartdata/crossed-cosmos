import WeakSpatialGap.Combinatorics
import WeakSpatialGap.KernelProducts
set_option linter.unusedSectionVars false

/-!
# Exchange, file 3: the exchange inequality for abstract marked block kernels

`G S z z'` is the part of the block kernel `B z z'` in which exactly the objects of `S` are marked.
-/

open MeasureTheory Finset
open scoped BigOperators

noncomputable section
namespace WeakSpatial.ExchangeIneq
universe u v w
variable {Z : Type u} [TopologicalSpace Z] [CompactSpace Z] [T2Space Z] [SecondCountableTopology Z]
  [MeasurableSpace Z] [BorelSpace Z] (ν : Measure Z) [IsProbabilityMeasure ν]
  {E : Type v} {O : Type w} [Fintype E] [DecidableEq E] [Fintype O] [DecidableEq O]

/-- Domination for one list of distinct objects. -/
theorem list_bound (G : Finset O → Z → Z → ℝ) (B : Z → Z → ℝ) (ρ : ℝ)
    (hGc : ∀ S, Continuous (Function.uncurry (G S))) (hBc : Continuous (Function.uncurry B))
    (hG0 : ∀ S z z', 0 ≤ G S z z')
    (hdom : ∀ P z z', ∑ S : Finset O, (if P ⊆ S then G S z z' else 0) ≤ ρ ^ P.card * B z z')
    (n : ℕ) (l : List (Fin (n + 1) × O)) (hl : l.Nodup) (z z' : Z) :
    ∑ S : Fin (n + 1) → Finset O,
      (if ∀ a ∈ l, a.2 ∈ S a.1 then chainK ν n (fun t => G (S t)) z z' else 0) ≤
      ρ ^ l.length * iter ν B n z z' := by
  classical
  let P : Fin (n + 1) → Finset O := fun t => univ.filter fun o => (t, o) ∈ l
  let H : Fin (n + 1) → Finset O → Z → Z → ℝ := fun t S z z' => if P t ⊆ S then G S z z' else 0
  have hHc : ∀ t S, Continuous (Function.uncurry (H t S)) := by
    intro t S
    by_cases h : P t ⊆ S
    · have : H t S = G S := by ext; simp [H, h]
      rw [this]; exact hGc S
    · have : H t S = fun _ _ => 0 := by ext; simp [H, h]
      rw [this]; exact continuous_const
  have hH0 : ∀ t S z z', 0 ≤ H t S z z' := by
    intro t S z z'
    simp only [H]; split_ifs
    · exact hG0 S z z'
    · exact le_rfl
  have hcard : ∑ t, (P t).card = l.length := by
    rw [← List.toFinset_card_of_nodup hl]
    have : l.toFinset = univ.filter fun a : Fin (n + 1) × O => a ∈ l := by ext; simp
    rw [this, Finset.card_filter, Fintype.sum_prod_type]
    simp only [P, Finset.card_filter]
  calc _ ≤ ∑ S : Fin (n + 1) → Finset O, chainK ν n (fun t => H t (S t)) z z' := by
        refine sum_le_sum fun S _ => ?_
        split_ifs with h
        · have : (fun t => H t (S t)) = fun t => G (S t) := by
            funext t
            have : P t ⊆ S t := by
              intro o ho
              exact h (t, o) (by simpa [P] using ho)
            ext; simp [H, this]
          rw [this]
        · exact chainK_nonneg ν n _ (fun t => hH0 t _) z z'
    _ = chainK ν n (fun t z z' => ∑ S, H t S z z') z z' := chainK_sum ν n H hHc z z'
    _ ≤ chainK ν n (fun t z z' => ρ ^ (P t).card * B z z') z z' := by
        refine chainK_mono ν n _ _ (fun t => ?_) (fun t => ?_) (fun t z z' => ?_)
          (fun t z z' => hdom (P t) z z') z z'
        · exact continuous_finsetSum _ fun S _ => hHc t S
        · exact continuous_const.mul hBc
        · exact sum_nonneg fun S _ => hH0 t S z z'
    _ = ρ ^ l.length * iter ν B n z z' := by
        rw [chainK_smul ν n (fun t => ρ ^ (P t).card) (fun _ => B), chainK_const,
          Finset.prod_pow_eq_pow_sum, hcard]

/-- The exchange inequality for marked block kernels. -/
theorem exchange_core (foot : O → Finset E) (sw : Finset E → Z → Z)
    (hsw : ∀ J, MeasurePreserving (sw J) ν ν) (hsw0 : ∀ z, sw ∅ z = z)
    (G : Finset O → Z → Z → ℝ) (B : Z → Z → ℝ) (ρ : ℝ) (hρ : 0 ≤ ρ)
    (hGc : ∀ S, Continuous (Function.uncurry (G S))) (hBc : Continuous (Function.uncurry B))
    (hG0 : ∀ S z z', 0 ≤ G S z z')
    (hsum : ∀ z z', ∑ S, G S z z' = B z z')
    (hdom : ∀ P z z', ∑ S : Finset O, (if P ⊆ S then G S z z' else 0) ≤ ρ ^ P.card * B z z')
    (hcut : ∀ S J J', Compat foot S J J' → ∀ z z', G S (sw J z) (sw J' z') = G S z z')
    (d : ℕ) (hd1 : 1 ≤ d)
    (hd : ∀ o, (univ.filter fun o' => ¬ Disjoint (foot o) (foot o')).card ≤ d)
    (hρd : ρ * (3 * d) ≤ 1 / 2) (n : ℕ) (z z' : Z) :
    iter ν B n z z' - iter ν B n z (sw univ z') ≤
      Fintype.card O * (1 / 2) ^ (n + 1) * iter ν B n z z' := by
  classical
  let W : (Fin (n + 1) → Finset O) → Z → Z → ℝ := fun S => chainK ν n fun t => G (S t)
  have hW0 : ∀ S z z', 0 ≤ W S z z' := fun S z z' =>
    chainK_nonneg ν n _ (fun t => hG0 _) z z'
  have hexp : ∀ z z', iter ν B n z z' = ∑ S, W S z z' := by
    intro z z'
    rw [chainK_sum ν n (fun _ S => G S) (fun _ S => hGc S), ← chainK_const]
    simp_rw [hsum]
  have hB0 : 0 ≤ iter ν B n z z' := by rw [hexp]; exact sum_nonneg fun S _ => hW0 S z z'
  let L := (topChains foot n).filter fun l => l.Nodup ∧ l.length = n + 1
  have key : ∀ S, W S z z' ≤ W S z (sw univ z') +
      ∑ l ∈ L, if ∀ a ∈ l, a.2 ∈ S a.1 then W S z z' else 0 := by
    intro S
    have hs0 : ∀ l ∈ L, 0 ≤ if ∀ a ∈ l, a.2 ∈ S a.1 then W S z z' else 0 := by
      intro l _; split_ifs
      · exact hW0 S z z'
      · exact le_rfl
    rcases cut_or_chain foot n S with ⟨J, hJ0, hJ1, hJ⟩ | ⟨l, hl, hnd, hlen, hmem⟩
    · have h := chainK_cut ν n (fun t => G (S t)) (fun t => hGc _) (fun t => sw (J t))
        (fun t => hsw _) (fun t z z' => hcut _ _ _ (hJ t) z z') z z'
      simp only [hJ0, hJ1, hsw0] at h
      have : W S z z' = W S z (sw univ z') := h.symm
      rw [← this]
      exact le_add_of_nonneg_right (sum_nonneg hs0)
    · have hlL : l ∈ L := mem_filter.2 ⟨hl, hnd, hlen⟩
      have h1 := single_le_sum hs0 hlL
      rw [ite_eq_left hmem] at h1
      exact h1.trans (le_add_of_nonneg_left (hW0 _ _ _))
  have h2 : iter ν B n z z' ≤ iter ν B n z (sw univ z') +
      ∑ l ∈ L, ρ ^ (n + 1) * iter ν B n z z' := by
    calc iter ν B n z z' = ∑ S, W S z z' := hexp z z'
      _ ≤ ∑ S, (W S z (sw univ z') +
          ∑ l ∈ L, if ∀ a ∈ l, a.2 ∈ S a.1 then W S z z' else 0) := sum_le_sum fun S _ => key S
      _ = iter ν B n z (sw univ z') +
          ∑ l ∈ L, ∑ S, if ∀ a ∈ l, a.2 ∈ S a.1 then W S z z' else 0 := by
            rw [sum_add_distrib, ← hexp, sum_comm]
      _ ≤ _ := by
          gcongr with l hl
          obtain ⟨_, hnd, hlen⟩ := mem_filter.1 hl
          have := list_bound ν G B ρ hGc hBc hG0 hdom n l hnd z z'
          rwa [hlen] at this
  have hcardL : (L.card : ℝ) ≤ Fintype.card O * (3 * d) ^ n := by
    have := (card_filter_le _ _ : L.card ≤ _).trans (card_topChains foot d hd n)
    exact_mod_cast this
  have h3 : (L.card : ℝ) * ρ ^ (n + 1) ≤ Fintype.card O * (1 / 2) ^ (n + 1) := by
    have hρ2 : ρ ≤ 1 / 2 := by
      have : (1 : ℝ) ≤ d := by exact_mod_cast hd1
      nlinarith
    calc (L.card : ℝ) * ρ ^ (n + 1) ≤ (Fintype.card O * (3 * d) ^ n) * ρ ^ (n + 1) := by gcongr
      _ = Fintype.card O * ((ρ * (3 * d)) ^ n * ρ) := by ring
      _ ≤ Fintype.card O * ((1 / 2) ^ n * (1 / 2)) := by gcongr
      _ = _ := by ring
  have h4 := mul_le_mul_of_nonneg_right h3 hB0
  rw [sum_const, nsmul_eq_mul] at h2
  linarith

end WeakSpatial.ExchangeIneq
