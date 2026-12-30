import NuitAireAProjection

/-! Each unprojected transition is replaced by the appropriate signed
average without changing the integral. The proof includes periods one. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 960000

variable {N M t : ℕ} [NeZero N] [NeZero M]

lemma mixed_average (β : ℝ) {s : Fin t → ℝ} (hs : ∀ i, s i * s i = 1)
    {F : Pair N M t → ℝ} (hp : Parity s F)
    (j : Fin t) (hj : j.val + 1 < t) (b : Pair N M t) :
    mixed β s j.val F b =
      (mixed β s (j.val+1) F b + mixed β s (j.val+1) F (toggle (finRotate t j) b)) / 2 := by
  let k := finRotate t j
  have hk : k.val = j.val+1 := fin_next j hj
  have hjk : j ≠ k := by omega
  have he : (∏ i ∈ Finset.univ.erase j, edge β s j.val b i) =
      ∏ i ∈ Finset.univ.erase j, edge β s (j.val+1) b i := by
    refine Finset.prod_congr rfl fun i hi => ?_
    have hi' := (Finset.mem_erase.mp hi).1
    unfold edge
    split_ifs <;> first | rfl | omega
  have hw : edge β s (j.val+1) (toggle k b) j =
      step β (b.1 j) (b.2 j) (T (b.1 k)) := by
    dsimp only [edge,toggle]
    rw [if_neg (by omega : ¬ j.val+1 ≤ j.val),if_neg hjk,if_pos (rfl : k = k)]
  unfold mixed
  simp only [← Finset.mul_prod_erase _ _ (Finset.mem_univ j), he,
    except_toggle β hs j hj b,hp j hj b]
  rw [hw]
  rw [show edge β s j.val b j = p β (s j) (b.1 j) (b.2 j) (b.1 k) from if_pos le_rfl,
      show edge β s (j.val+1) b j = step β (b.1 j) (b.2 j) (b.1 k)
        from if_neg (by omega)]
  unfold p
  let A := ∏ i ∈ Finset.univ.erase j, edge β s (j.val+1) b i
  change _ = (_ + _ * (s k * A) * (s j * s k * F b)) / 2
  linear_combination -(step β (b.1 j) (b.2 j) (T (b.1 k)) * A * s j * F b / 2) * hs k

lemma mixed_next (β : ℝ) {s : Fin t → ℝ} (hs : ∀ i, s i * s i = 1)
    {F : Pair N M t → ℝ} (hF : Continuous F) (hp : Parity s F)
    (j : Fin t) (hj : j.val + 1 < t) :
    (∫ b, mixed β s j.val F b ∂vol N M t) =
    ∫ b, mixed β s (j.val+1) F b ∂vol N M t := by
  let k := finRotate t j
  have hi := mixed_int β s (j.val+1) hF
  have hm := toggle_preserves (N := N) (M := M) k
  let e := MeasurableEquiv.ofInvolutive _ (toggle_twice k) hm.measurable
  simp_rw [mixed_average β hs hp j hj]
  have hd : Integrable (fun b => mixed β s (j.val+1) F (toggle (finRotate t j) b)) (vol N M t) :=
    hm.integrable_comp_of_integrable hi
  rw [integral_div,integral_add hi hd,
    hm.integral_comp e.measurableEmbedding (mixed β s (j.val+1) F)]
  ring

lemma project (β : ℝ) {s : Fin t → ℝ} (hs : ∀ i, s i * s i = 1)
    {F : Pair N M t → ℝ} (hF : Continuous F) (hp : Parity s F)
    (ht : 0 < t) :
    (∫ b, mixed β s (t-1) F b ∂vol N M t) =
      ∫ b, cycle β s b * F b ∂vol N M t := by
  suffices hh : ∀ n : ℕ, n < t →
      (∫ b, mixed β s n F b ∂vol N M t) =
        ∫ b, cycle β s b * F b ∂vol N M t from hh (t-1) (by omega)
  intro n
  induction n with
  | zero =>
    intro _
    simp only [mixed,edge,Nat.zero_le,if_true,cycle]
  | succ n ih =>
    intro h
    exact (mixed_next β hs hF hp ⟨n,by omega⟩ h).symm.trans (ih (by omega))

#print axioms project
end Area.Wilson
