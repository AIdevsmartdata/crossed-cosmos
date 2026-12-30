import NuitGazAxes

/-!
Almost invariance at the origin propagates to the whole ordered
box. The only accumulation is linear in the length of a path.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.FrameGrid
set_option maxHeartbeats 600000
variable {M : Type} [PseudoMetricSpace M] {v R : Pt} {i j : Dir}
  {δ C E : ℝ} {A : Action M} {f : Pt → M} {N : ℕ}

lemma commutator (ha : Smooth A R δ) (hf : ∀ i, Good A R i f C)
    (hi : Periodic A i N) (hj : Periodic A j N)
    (hr : go (go 0 i N) j N ≤ R) :
    dist (pass A j 0 N (pass A i 0 N (f 0))) (pass A i 0 N (pass A j 0 N (f 0))) ≤
      4*N*C := by
  have one {a b : Dir} (h : Periodic A a N)
      (hm : go (go 0 a N) b N ≤ R) :
      dist (pass A b 0 N (pass A a 0 N (f 0))) (f (go (go 0 a N) b N)) ≤ 2*N*C := by
    refine (dist_triangle _ (pass A b 0 N (f (go 0 a N))) _).trans ?_
    have he := (hf b).pass_err ha N hm
    rw [h.pass_eq] at he
    rw [ha.pass_iso]
    linarith only [he,(hf a).pass_err ha N ((go_le _ _ _).trans hm)]
  have he := one hj (b:=i) (by rwa [go_comm])
  rw [go_comm] at he
  refine (dist_triangle _ (f (go (go 0 i N) j N)) _).trans ?_
  rw [dist_comm (f _)]
  linarith only [one hi hr,he]

def len (v : Pt) : ℕ := v 0 + v 1 + v 2 + v 3

lemma len_up (v : Pt) (i : Dir) : len (up v i) = len v + 1 := by
  fin_cases i <;> simp [len,up,go] <;> omega

lemma eq_zero_or_up (v : Pt) : v = 0 ∨ ∃ w i, v = up w i := by
  by_cases hv : v = 0
  · exact Or.inl hv
  obtain ⟨i,hi⟩ : ∃ i, v i ≠ 0 := by
    by_contra! h
    exact hv (funext h)
  refine Or.inr ⟨put v i (v i - 1),i,?_⟩
  rw [up_put,Nat.sub_add_cancel (Nat.pos_of_ne_zero hi),put_self]

lemma near (ha : Smooth A R δ) (hf : ∀ j, Good A R j f C)
    (hi : Periodic A i N) (h0 : dist (pass A i 0 N (f 0)) (f 0) ≤ E)
    (hv : go v i N ≤ R) :
    dist (f (go v i N)) (f v) ≤ E + N*C + (len v:ℝ)*(2*C) := by
  induction v using WellFounded.induction (measure len).wf with
  | h v ih =>
    rcases eq_zero_or_up v with rfl | ⟨w,j,rfl⟩
    · refine (dist_triangle _ (pass A i 0 N (f 0)) _).trans ?_
      rw [dist_comm (f _)]
      have hz : len 0 = 0 := rfl
      rw [hz,Nat.cast_zero,zero_mul,add_zero,add_comm]
      exact add_le_add h0 ((hf i).pass_err ha N hv)
    rw [go_up] at hv ⊢
    have hh := ih w (by change len w < len (up w j); rw [len_up]; omega)
      ((up_le _ _).trans hv)
    have h₁ := hf j (go w i N) hv
    have h₂ := hf j w ((go_le _ _ _).trans (show go (up w j) i N ≤ R by rwa [go_up]))
    rw [hi _ _] at h₁
    rw [dist_comm] at h₁
    have he := (dist_triangle (A w j (f (go w i N))) (A w j (f w)) (f (up w j)))
    rw [ha.iso] at he
    refine (dist_triangle _ (A w j (f (go w i N))) _).trans ?_
    rw [len_up,Nat.cast_succ]
    linarith only [hh,h₁,h₂,he]

#print axioms commutator
#print axioms near
end Disk.FrameGrid
