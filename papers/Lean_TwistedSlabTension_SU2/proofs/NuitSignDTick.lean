import NuitSignDWalk

/-! Uniform approximation after changing the unit of time by the actual splitting. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph
open Filter
open scoped Topology InnerProductSpace
set_option maxHeartbeats 550000
variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

variable {P U : E →L[ℝ] E} {ψ φ : E} {d η : ℝ}

def tick (d t : ℝ) : ℕ := ⌊t/d⌋₊

lemma tick_bounds (hd : 0 < d) {t : ℝ} (ht : 0 ≤ t) :
    d * (tick d t:ℝ) ≤ t ∧ t ≤ d * (tick d t:ℝ) + d := by
  have h₀ := (le_div_iff₀ hd).mp (Nat.floor_le (div_nonneg ht hd.le))
  have h₁ := (div_lt_iff₀ hd).mp (Nat.lt_floor_add_one (t/d))
  unfold tick
  constructor <;> linarith

lemma phase_map {α β : Type} (f : α → β) (ts : List α) :
    phase (ts.map f) = phase ts := by
  induction ts with
  | nil => rfl
  | cons t ts ih => rw [List.map_cons,phase,ih,phase]

lemma time_bounds (hd : 0 < d) (ts : List ℝ) (hp : ∀ t ∈ ts, 0 ≤ t) :
    0 ≤ waits ts - d * ((waits (ts.map (tick d)):ℕ):ℝ) ∧
    waits ts - d * ((waits (ts.map (tick d)):ℕ):ℝ) ≤ (ts.length:ℝ) * d := by
  induction ts with
  | nil => simp [waits]
  | cons t ts ih =>
    have hi := ih fun u hu => hp u (List.mem_cons_of_mem _ hu)
    have ht := tick_bounds hd (hp t List.mem_cons_self)
    rw [List.map_cons,List.length_cons,Nat.cast_succ,waits,waits,phase_map]
    cases phase ts <;> simp only [Bool.false_eq_true,if_false,if_true,Nat.cast_add] <;>
      constructor <;> linarith

def telegraph (ts : List ℝ) : ℝ := if phase ts then 0 else Real.exp (-(waits ts))

theorem rescale (s : System P U ψ φ d η) (hd : 0 < d)
    (ts : List ℝ) (hp : ∀ t ∈ ts, 0 ≤ t) :
    |moment P U ψ (ts.map (tick d)) - telegraph ts| ≤
      (ts.length:ℝ) * (η + d) := by
  have h := estimate s (ts.map (tick d))
  rw [List.length_map,phase_map] at h
  rw [mul_add]
  refine (abs_sub_le _ _ _).trans (add_le_add h ?_)
  rw [telegraph]
  split
  · rw [sub_self,abs_zero]; positivity
  · obtain ⟨hl,hu⟩ := time_bounds hd ts hp
    let x := d * ((waits (ts.map (tick d)):ℕ):ℝ)
    have hx : 0 ≤ x := by unfold x; positivity
    change 0 ≤ waits ts - x at hl
    change waits ts - x ≤ _ at hu
    rw [factor,neg_mul]
    change |Real.exp (-x) - Real.exp (-waits ts)| ≤ _
    rw [abs_of_nonneg (sub_nonneg.mpr (Real.exp_le_exp.mpr (by linarith)))]
    have hi := mul_le_mul_of_nonneg_right (Real.add_one_le_exp (x-waits ts))
      (Real.exp_pos (-x)).le
    rw [← Real.exp_add,show x - waits ts + -x = -waits ts by ring] at hi
    have hz := mul_le_of_le_one_right hl (Real.exp_le_one_iff.mpr (neg_nonpos.mpr hx))
    linarith

#print axioms rescale
end Tension.Telegraph
