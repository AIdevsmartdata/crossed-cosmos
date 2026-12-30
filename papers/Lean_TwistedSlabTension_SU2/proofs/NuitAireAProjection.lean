import NuitAireAInvariance

/-! Move the parity projection through the cycle, one slice at a time.
The transfer starts immediately after the physical seam, so the last
edge of the reindexed cycle is projected before the induction. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 275000
set_option maxRecDepth 4096

variable {N M t : ℕ}

def toggle (k : Fin t) (b : Pair N M t) : Pair N M t :=
  (fun i => if i = k then T (b.1 i) else b.1 i, b.2)

lemma toggle_twice (k : Fin t) :
    Function.Involutive (toggle (N := N) (M := M) k) := by
  intro b
  refine Prod.ext (funext fun i => ?_) rfl
  by_cases h : i = k <;> simp [toggle,h,TT]

def Parity (s : Fin t → ℝ) (F : Pair N M t → ℝ) : Prop :=
  ∀ (j : Fin t), j.val + 1 < t → ∀ b,
    F (toggle (finRotate t j) b) = s j * s (finRotate t j) * F b

variable [NeZero N] [NeZero M]

lemma toggle_preserves (k : Fin t) :
    MeasurePreserving (toggle k) (vol N M t) (vol N M t) := by
  have he : MeasurePreserving
      (fun X : Fin t → Slice N M => fun i => if i = k then T (X i) else X i)
      (Measure.pi fun _ => μ N M) (Measure.pi fun _ => μ N M) := by
    refine measurePreserving_pi (fun _ => μ N M) (fun _ => μ N M) (f := fun i X =>
      if i = k then T X else X) fun i => ?_
    by_cases h : i = k
    · simp only [if_pos h]; exact T_measure
    · simp only [if_neg h]; exact MeasurePreserving.id _
  exact he.prod (MeasurePreserving.id (Measure.pi fun _ : Fin t => ν N M))

def edge (β : ℝ) (s : Fin t → ℝ) (n : ℕ) (b : Pair N M t) (i : Fin t) :=
  if n ≤ i.val then p β (s i) (b.1 i) (b.2 i) (b.1 (finRotate t i))
  else step β (b.1 i) (b.2 i) (b.1 (finRotate t i))

def mixed (β : ℝ) (s : Fin t → ℝ) (n : ℕ) (F : Pair N M t → ℝ) (b : Pair N M t) :=
  (∏ i, edge β s n b i) * F b

lemma mixed_int (β : ℝ) (s : Fin t → ℝ) (n : ℕ) {F : Pair N M t → ℝ}
    (hF : Continuous F) : Integrable (mixed β s n F) (vol N M t) := by
  have he (i : Fin t) : Continuous fun b : Pair N M t => edge β s n b i := by
    have hc : Continuous fun b : Pair N M t => ((b.1 i,b.1 (finRotate t i)),b.2 i) :=
      (((continuous_apply _).comp continuous_fst).prodMk
        ((continuous_apply _).comp continuous_fst)).prodMk
        ((continuous_apply _).comp continuous_snd)
    unfold edge
    split_ifs
    · have h := (continuous_p (N := N) (M := M) β (s i)).comp hc
      simpa only [Function.comp_def] using h
    · have h := (continuous_step (N := N) (M := M) β).comp hc
      simpa only [Function.comp_def] using h
  exact ((continuous_finsetProd _ fun i _ => he i).mul hF).integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)

lemma fin_next (j : Fin t) (hj : j.val + 1 < t) :
    (finRotate t j).val = j.val + 1 := by
  cases t with
  | zero => omega
  | succ t =>
    rw [finRotate_apply, Fin.val_add, Fin.val_one', Nat.add_mod_mod, Nat.mod_eq_of_lt hj]

lemma except_toggle (β : ℝ) {s : Fin t → ℝ} (hs : ∀ i, s i * s i = 1)
    (j : Fin t) (hj : j.val + 1 < t) (b : Pair N M t) :
    (∏ i ∈ Finset.univ.erase j, edge β s (j.val+1) (toggle (finRotate t j) b) i) =
    s (finRotate t j) * ∏ i ∈ Finset.univ.erase j, edge β s (j.val+1) b i := by
  let k := finRotate t j
  have hk : k.val = j.val+1 := fin_next j hj
  have hkj : k ≠ j := by omega
  have hm : k ∈ Finset.univ.erase j := Finset.mem_erase.mpr ⟨hkj,Finset.mem_univ _⟩
  have hh (i : Fin t) (hi : i ≠ j) : finRotate t i ≠ k :=
    fun h => hi ((finRotate t).injective h)
  rw [← Finset.mul_prod_erase _ _ hm, ← Finset.mul_prod_erase _
    (edge β s (j.val+1) b) hm, ← mul_assoc]
  refine congrArg₂ (· * ·) ?_ (Finset.prod_congr rfl fun i hi => ?_)
  · simp only [edge,show j.val+1 ≤ k.val from hk.ge,if_true,toggle,
      if_neg (hh k hkj),k,if_true,p_left β _ (hs _)]
  · have hi₁ := (Finset.mem_erase.mp hi).1
    have hi₂ := (Finset.mem_erase.mp (Finset.mem_erase.mp hi).2).1
    dsimp only [edge,toggle]
    rw [if_neg hi₁,if_neg (hh i hi₂)]

end Area.Wilson
