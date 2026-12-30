import NuitSignADatesPas

/-! A telescoping bound on the sum of errors over *all* sign words.
Cost is measured at the preceding sign, including its weight. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph.TV
open Markov Dates
open scoped InnerProductSpace
set_option maxHeartbeats 900000
set_option maxRecDepth 8192

variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

structure Budget (P U : E →L[ℝ] E) (ψ : E) (d R : ℝ)
    (L : Bool → E → ℝ) : Prop where
  fixed : ∀ n : ℕ, (P^n) ψ = ψ
  stationary : ∀ (n : ℕ) v, ⟪ψ,(P^n) v⟫_ℝ = ⟪ψ,v⟫_ℝ
  uniform : ∀ x, ⟪ψ,pick U x ψ⟫_ℝ = 1/2
  vacuum : ‖ψ‖ = 1
  bound : ∀ x v, |⟪ψ,pick U x v⟫_ℝ| ≤ L x v
  zero : ∀ x, L x 0 = 0
  tri : ∀ x v w, L x (v+w) ≤ L x v + L x w
  scale : ∀ x (c : ℝ) v, L x (c • v) = |c| * L x v
  transport : ∀ (n : ℕ) x v, ∑ y, L y ((P^n) (pick U x v)) ≤ L x v
  local_cost : ∀ (n : ℕ) (q : ℝ), q ∈ Set.Icc (0:ℝ) 1 → |factor d n - q| ≤ d →
    ∑ y, L y ((P^n) (U ψ) - (q * val y) • ψ) ≤ R

variable {P U : E →L[ℝ] E} {ψ : E} {d R a t : ℝ} {L : Bool → E → ℝ}

lemma split (h : Budget P U ψ d R L) (n : ℕ) (x y : Bool) (v : E) (b t : ℝ) :
    (P^n) (pick U x v) - (step t y x * b) • ψ =
    (P^n) (pick U x (v - b • ψ)) + (val x * (b/2)) •
      ((P^n) (U ψ) - (Real.exp (-t) * val y) • ψ) := by
  cases x <;> cases y <;>
    simp only [pick,val,step,Bool.false_eq_true,Bool.true_eq_false,if_true,if_false,
      map_smul,map_add,map_sub,h.fixed n] <;> module

lemma one (h : Budget P U ψ d R L) (n : ℕ) (x : Bool) (v : E) {b : ℝ}
    (hb : 0 ≤ b) (ht : 0 ≤ t) (hn : |factor d n - Real.exp (-t)| ≤ d) :
    ∑ y, L y ((P^n) (pick U x v) - (step t y x * b) • ψ) ≤
      L x (v - b • ψ) + (b/2)*R := by
  have hh : |val x * (b/2)| = b/2 := by
    rw [abs_mul,abs_val,one_mul,abs_of_nonneg (by positivity)]
  have he := h.local_cost n (Real.exp (-t))
    ⟨(Real.exp_pos _).le,Real.exp_le_one_iff.mpr (by linarith)⟩ hn
  refine le_trans ?_ (add_le_add (h.transport n x (v - b • ψ))
    (mul_le_mul_of_nonneg_left he (by positivity : 0 ≤ b/2)))
  rw [Finset.mul_sum,← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro y _
  rw [split h]
  exact (h.tri _ _ _).trans_eq (by rw [h.scale,hh])

structure Schedule (P U : E →L[ℝ] E) (ψ : E) (d : ℝ)
    (V : ℝ → (ts : List ℝ) → Path ts.length → E) : Prop where
  empty : ∀ a p, V a [] p = ψ
  next : ∀ {a t}, 0 ≤ a → 0 ≤ t → ∃ (n : ℕ) (b : ℝ), 0 ≤ b ∧
    |factor d n - Real.exp (-t)| ≤ d ∧
    ∀ (ts : List ℝ) (p : Path (ts.length+1)),
      V a (t::ts) p = (P^n) (pick U (p 0) (V b ts (tail p)))

variable {V : ℝ → (ts : List ℝ) → Path ts.length → E}

def error (V : ℝ → (ts : List ℝ) → Path ts.length → E) (ψ : E) (L : Bool → E → ℝ)
    (a : ℝ) (ts : List ℝ) :=
  ∑ p, ∑ y, L y (V a ts p - (given ts y p) • ψ)

lemma error_le (h : Budget P U ψ d R L) (s : Schedule P U ψ d V) (ha : 0 ≤ a)
    (ts : List ℝ) (ht : ∀ t ∈ ts, 0 ≤ t) :
    error V ψ L a ts ≤ (ts.length:ℝ) * R := by
  induction ts generalizing a with
  | nil => simp [error,s.empty,given,h.zero]
  | cons t ts ih =>
    obtain ⟨ht,hp⟩ := List.forall_mem_cons.mp ht
    obtain ⟨n,b,hb,hn,hs⟩ := s.next ha ht
    have hi := ih hb hp
    have h₁ : ∑ x, ∑ q, L x (V b ts q - given ts x q • ψ)
        ≤ (ts.length:ℝ)*R := by rw [Finset.sum_comm]; exact hi
    have h₂ : (∑ x : Bool, ∑ q, (given ts x q/2) * R) = R := by
      simp only [← Finset.sum_mul,← Finset.sum_div,given_norm,Fintype.sum_bool]
      ring
    refine (sum_paths (n:=ts.length) (fun p => ∑ y, L y (V a (t::ts) p - given (t::ts) y p • ψ))).le.trans ?_
    rw [List.length_cons,Nat.cast_succ,add_mul,one_mul]
    refine le_trans ?_ (add_le_add h₁ h₂.le)
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_le_sum
    intro x _
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_le_sum
    intro q _
    simp only [hs,given,push_zero,tail_push]
    exact one h _ x _ (given_nonneg ts hp x q) ht hn

lemma first (h : Budget P U ψ d R L) (n : ℕ) (x : Bool) (v : E) (b : ℝ) :
    |⟪ψ,(P^n) (pick U x v)⟫_ℝ - (1/2:ℝ) * b| ≤ L x (v - b • ψ) := by
  have he : pick U x (v - b • ψ) = pick U x v - b • pick U x ψ := by
    simp only [pick,map_sub,map_smul]
    module
  have hb := h.bound x (v - b • ψ)
  rw [he,inner_sub_right,real_inner_smul_right,h.uniform,mul_comm b] at hb
  rw [h.stationary]
  exact hb

theorem words (h : Budget P U ψ d R L) (s : Schedule P U ψ d V) (ha : 0 ≤ a)
    (ts : List ℝ) (ht : ∀ t ∈ ts, 0 ≤ t) :
    (∑ p, |⟪ψ,V a ts p⟫_ℝ - law ts p|) ≤ ((ts.length - 1 : ℕ):ℝ)*R := by
  cases ts with
  | nil =>
    simp [s.empty,law_nil,h.vacuum]
  | cons t ts =>
    obtain ⟨ht,hp⟩ := List.forall_mem_cons.mp ht
    obtain ⟨n,b,hb,hn,hs⟩ := s.next ha ht
    refine (sum_paths (n:=ts.length) (fun p => |⟪ψ,V a (t::ts) p⟫_ℝ - law (t::ts) p|)).le.trans ?_
    rw [Finset.sum_comm,List.length_cons,Nat.add_sub_cancel]
    refine le_trans ?_ (error_le h s hb ts hp)
    apply Finset.sum_le_sum
    intro q _
    apply Finset.sum_le_sum
    intro x _
    simp only [hs,push_zero,tail_push,law_cons]
    exact first h _ x _ _

#print axioms words
end Tension.Telegraph.TV
