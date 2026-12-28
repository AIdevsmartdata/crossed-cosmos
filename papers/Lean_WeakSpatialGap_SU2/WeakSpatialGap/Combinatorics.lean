import Mathlib
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

/-!
# Exchange, file 1: combinatorics of marked objects on `n + 1` blocks

Objects `o : O` have a foot `foot o ⊆ E`. The object `(t, o)` of the block `t` uses the sites
`(e, t)` and `(e, t + 1)` for `e ∈ foot o`. Either a "cut" separates the bottom from the top, or
there is a chain of `n + 1` distinct marked objects, two consecutive ones being near each other.
-/

open Finset
namespace WeakSpatial.ExchangeIneq
universe v w
variable {E : Type v} {O : Type w} [Fintype E] [DecidableEq E] [Fintype O] [DecidableEq O]

/-- The cut `(J, J')` does not split any object of `S`. -/
def Compat (foot : O → Finset E) (S : Finset O) (J J' : Finset E) : Prop :=
  ∀ o ∈ S, (foot o ⊆ J ∧ foot o ⊆ J') ∨ (Disjoint (foot o) J ∧ Disjoint (foot o) J')

/-- Two objects in the same block or in neighbouring blocks, with a common link. -/
def Near (foot : O → Finset E) {n : ℕ} (a b : Fin (n + 1) × O) : Prop :=
  (a.1.val ≤ b.1.val + 1 ∧ b.1.val ≤ a.1.val + 1) ∧ ¬ Disjoint (foot a.2) (foot b.2)

instance (foot : O → Finset E) {n : ℕ} (a : Fin (n + 1) × O) :
    DecidablePred (Near foot a) := fun _ => by unfold Near; infer_instance

/-- Lists of `m + 1` objects starting at `a`, consecutive ones being near. -/
def chainsFrom (foot : O → Finset E) {n : ℕ} :
    ℕ → Fin (n + 1) × O → Finset (List (Fin (n + 1) × O))
  | 0, a => {[a]}
  | m + 1, a => (univ.filter (Near foot a)).biUnion fun b =>
      (chainsFrom foot m b).image (fun l => a :: l)

theorem mem_chainsFrom (foot : O → Finset E) {n : ℕ} (m : ℕ) (a : Fin (n + 1) × O)
    (l : List (Fin (n + 1) × O)) (hl : l.length = m) (hc : (a :: l).IsChain (Near foot)) :
    a :: l ∈ chainsFrom foot m a := by
  induction m generalizing a l with
  | zero =>
    obtain rfl := List.length_eq_zero_iff.1 hl
    simp [chainsFrom]
  | succ m ih =>
    cases l with
    | nil => simp at hl
    | cons b l =>
      rw [List.isChain_cons_cons] at hc
      simp only [chainsFrom, mem_biUnion, mem_filter, mem_univ, true_and, mem_image]
      exact ⟨b, hc.1, b :: l, ih b l (by simpa using hl) hc.2, rfl⟩

theorem card_near (foot : O → Finset E) (d : ℕ)
    (hd : ∀ o, (univ.filter fun o' => ¬ Disjoint (foot o) (foot o')).card ≤ d) {n : ℕ}
    (a : Fin (n + 1) × O) : (univ.filter (Near foot a)).card ≤ 3 * d := by
  have h1 : univ.filter (Near foot a) ⊆
      (univ.filter fun t : Fin (n + 1) => a.1.val ≤ t.val + 1 ∧ t.val ≤ a.1.val + 1) ×ˢ
        (univ.filter fun o' => ¬ Disjoint (foot a.2) (foot o')) := by
    intro b hb
    simp only [mem_filter, mem_univ, true_and, mem_product] at hb ⊢
    exact hb
  have h2 : (univ.filter fun t : Fin (n + 1) => a.1.val ≤ t.val + 1 ∧ t.val ≤ a.1.val + 1).card
      ≤ 3 := by
    have : ((univ.filter fun t : Fin (n + 1) =>
        a.1.val ≤ t.val + 1 ∧ t.val ≤ a.1.val + 1).image Fin.val) ⊆
          {a.1.val - 1, a.1.val, a.1.val + 1} := by
      intro x hx
      simp only [mem_image, mem_filter, mem_univ, true_and] at hx
      obtain ⟨t, ht, rfl⟩ := hx
      simp only [mem_insert, mem_singleton]
      omega
    have h3 := card_le_card this
    rw [card_image_of_injective _ Fin.val_injective] at h3
    exact h3.trans card_le_three
  calc _ ≤ _ := card_le_card h1
    _ = _ := card_product _ _
    _ ≤ 3 * d := Nat.mul_le_mul h2 (hd _)

theorem card_chainsFrom (foot : O → Finset E) (d : ℕ)
    (hd : ∀ o, (univ.filter fun o' => ¬ Disjoint (foot o) (foot o')).card ≤ d) {n : ℕ} (m : ℕ)
    (a : Fin (n + 1) × O) : (chainsFrom foot m a).card ≤ (3 * d) ^ m := by
  induction m generalizing a with
  | zero => simp [chainsFrom]
  | succ m ih =>
    calc _ ≤ ∑ b ∈ univ.filter (Near foot a), (3 * d) ^ m := by
          refine card_biUnion_le.trans (sum_le_sum fun b _ => ?_)
          exact card_image_le.trans (ih b)
      _ = (univ.filter (Near foot a)).card * (3 * d) ^ m := by simp
      _ ≤ (3 * d) * (3 * d) ^ m := Nat.mul_le_mul_right _ (card_near foot d hd a)
      _ = _ := by ring

/-- All the chains of `n + 1` objects that start in the last block. -/
def topChains (foot : O → Finset E) (n : ℕ) : Finset (List (Fin (n + 1) × O)) :=
  univ.biUnion fun o : O => chainsFrom foot n (Fin.last n, o)

theorem card_topChains (foot : O → Finset E) (d : ℕ)
    (hd : ∀ o, (univ.filter fun o' => ¬ Disjoint (foot o) (foot o')).card ≤ d) (n : ℕ) :
    (topChains foot n).card ≤ Fintype.card O * (3 * d) ^ n := by
  calc _ ≤ ∑ _o : O, (3 * d) ^ n :=
        card_biUnion_le.trans (sum_le_sum fun o _ => card_chainsFrom foot d hd n _)
    _ = _ := by simp

/-- The graph of the marked objects. -/
def markGraph (foot : O → Finset E) {n : ℕ} (S : Fin (n + 1) → Finset O) :
    SimpleGraph (Fin (n + 1) × O) where
  Adj a b := a ≠ b ∧ Near foot a b ∧ a.2 ∈ S a.1 ∧ b.2 ∈ S b.1
  symm := ⟨fun a b h => ⟨h.1.symm, ⟨⟨h.2.1.1.2, h.2.1.1.1⟩, fun hd => h.2.1.2 hd.symm⟩, h.2.2.2, h.2.2.1⟩⟩
  loopless := ⟨fun a h => h.1 rfl⟩

theorem walk_block (foot : O → Finset E) {n : ℕ} (S : Fin (n + 1) → Finset O)
    {a b : Fin (n + 1) × O} (p : (markGraph foot S).Walk a b) :
    a.1.val ≤ b.1.val + p.length := by
  induction p with
  | nil => simp
  | cons h p ih =>
    have := h.2.1.1.1
    simp only [SimpleGraph.Walk.length_cons]
    omega

theorem walk_marked (foot : O → Finset E) {n : ℕ} (S : Fin (n + 1) → Finset O)
    {a b : Fin (n + 1) × O} (p : (markGraph foot S).Walk a b) (ha : a.2 ∈ S a.1) :
    ∀ c ∈ p.support, c.2 ∈ S c.1 := by
  induction p with
  | nil => simpa using ha
  | cons h p ih =>
    intro c hc
    rw [SimpleGraph.Walk.support_cons, List.mem_cons] at hc
    rcases hc with rfl | hc
    · exact ha
    · exact ih h.2.2.2 c hc

/-- Marked and connected to a marked object of the last block. -/
def FromTop (foot : O → Finset E) {n : ℕ} (S : Fin (n + 1) → Finset O)
    (b : Fin (n + 1) × O) : Prop :=
  ∃ o ∈ S (Fin.last n), (markGraph foot S).Reachable (Fin.last n, o) b

/-- Either a cut or a long chain of distinct marked objects. -/
theorem cut_or_chain (foot : O → Finset E) (n : ℕ) (S : Fin (n + 1) → Finset O) :
    (∃ J : ℕ → Finset E, J 0 = ∅ ∧ J (n + 1) = univ ∧
      ∀ t : Fin (n + 1), Compat foot (S t) (J t) (J (t + 1))) ∨
    ∃ l ∈ topChains foot n, l.Nodup ∧ l.length = n + 1 ∧ ∀ a ∈ l, a.2 ∈ S a.1 := by
  classical
  by_cases hcr : ∃ b : Fin (n + 1) × O, b.1.val = 0 ∧ FromTop foot S b
  · right
    obtain ⟨b, hb0, o, ho, ⟨p⟩⟩ := hcr
    have hq := p.bypass_isPath
    set q := p.bypass
    have hlen : n + 1 ≤ q.support.length := by
      have := walk_block foot S q
      rw [SimpleGraph.Walk.length_support]
      simp only [Fin.val_last] at this
      omega
    refine ⟨q.support.take (n + 1), ?_, ?_, ?_, ?_⟩
    · rw [topChains, mem_biUnion]
      refine ⟨o, mem_univ _, ?_⟩
      have hch : q.support.IsChain (Near foot) :=
        q.isChain_adj_support.imp fun a b h => h.2.1
      rw [← q.cons_tail_support] at hch hlen ⊢
      rw [List.take_succ_cons]
      apply mem_chainsFrom
      · simp only [List.length_cons] at hlen
        rw [List.length_take]; omega
      · have := hch.take (n + 1)
        rwa [List.take_succ_cons] at this
    · exact hq.support_nodup.sublist (List.take_sublist _ _)
    · rw [List.length_take]; omega
    · intro a ha
      exact walk_marked foot S q ho a (List.mem_of_mem_take ha)
  · left
    push Not at hcr
    let J : ℕ → Finset E := fun t => univ.filter fun e => t = n + 1 ∨
      ∃ b : Fin (n + 1) × O, FromTop foot S b ∧ b.2 ∈ S b.1 ∧ e ∈ foot b.2 ∧
        (b.1.val = t ∨ b.1.val + 1 = t)
    refine ⟨J, ?_, ?_, ?_⟩
    · ext e
      simp only [J, mem_filter, mem_univ, true_and, notMem_empty, iff_false]
      rintro (h | ⟨b, hb, _, _, h | h⟩)
      · omega
      · exact hcr b h hb
      · omega
    · ext e; simp [J]
    · intro t o ho
      by_cases hr : FromTop foot S (t, o)
      · left
        constructor
        · intro e he
          simp only [J, mem_filter, mem_univ, true_and]
          exact Or.inr ⟨(t, o), hr, ho, he, Or.inl rfl⟩
        · intro e he
          simp only [J, mem_filter, mem_univ, true_and]
          exact Or.inr ⟨(t, o), hr, ho, he, Or.inr rfl⟩
      · right
        have key : ∀ (e : E) (b : Fin (n + 1) × O), e ∈ foot o → FromTop foot S b →
            b.2 ∈ S b.1 → e ∈ foot b.2 → (b.1.val ≤ t.val + 1 ∧ t.val ≤ b.1.val + 1) → False := by
          intro e b he hb hbS heb hbt
          apply hr
          obtain ⟨o', ho', hreach⟩ := hb
          refine ⟨o', ho', ?_⟩
          by_cases hbe : b = (t, o)
          · rwa [← hbe]
          · refine hreach.trans (SimpleGraph.Adj.reachable ?_)
            refine ⟨hbe, ⟨hbt, ?_⟩, hbS, ho⟩
            exact Finset.not_disjoint_iff.2 ⟨e, heb, he⟩
        constructor
        · rw [Finset.disjoint_left]
          intro e he heJ
          simp only [J, mem_filter, mem_univ, true_and] at heJ
          rcases heJ with h | ⟨b, hb, hbS, heb, h⟩
          · have := t.isLt; omega
          · exact key e b he hb hbS heb (by omega)
        · rw [Finset.disjoint_left]
          intro e he heJ
          simp only [J, mem_filter, mem_univ, true_and] at heJ
          rcases heJ with h | ⟨b, hb, hbS, heb, h⟩
          · have ht : t = Fin.last n := by ext; simp; omega
            subst ht
            exact hr ⟨o, ho, SimpleGraph.Reachable.refl _⟩
          · exact key e b he hb hbS heb (by omega)

end WeakSpatial.ExchangeIneq
