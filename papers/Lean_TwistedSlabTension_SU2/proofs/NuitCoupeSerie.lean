import YM.RG.History
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}

section General
variable {E : Type*} [NormedAddCommGroup E] [CompleteSpace E]

def chop (m : ℕ) (d : ℕ → ℕ) (f : ℕ → E) := ∑' i : ℕ, if d i ≤ m then f i else 0

def Exponential (d : ℕ → ℕ) (f : ℕ → E) (σ C : ℝ) : Prop :=
  ∃ g : ℕ → ℝ, SumBudget g C ∧ ∀ i, ‖f i‖ * Real.exp (σ*d i) ≤ g i

variable {d : ℕ → ℕ} {f : ℕ → E}

lemma total {g : ℕ → ℝ} (h : SumBudget g C) (hh : ∀ i, ‖f i‖ ≤ g i) :
    Summable f ∧ ‖∑' i, f i‖ ≤ C := by
  have hs := Summable.of_norm_bounded h.2.1 hh
  have hi : Summable (fun i => ‖f i‖) := h.2.1.of_nonneg_of_le (fun _ => norm_nonneg _) hh
  exact ⟨hs,(norm_tsum_le_tsum_norm hi).trans
    ((hi.tsum_le_tsum hh h.2.1).trans h.2.2)⟩

lemma Exponential.cut (h : Exponential d f σ C) (hs : 0 < σ) (m : ℕ) :
    ‖∑' i, f i‖ ≤ C ∧ ‖chop m d f‖ ≤ C ∧
    ‖(∑' i, f i) - chop m d f‖ ≤ C * Real.exp (-(σ*m)) := by
  obtain ⟨g,b,hg⟩ := h
  have h0 (i : ℕ) : ‖f i‖ ≤ g i := (le_mul_of_one_le_right (norm_nonneg _)
    (Real.one_le_exp (show 0 ≤ σ * d i by positivity))).trans (hg i)
  let r := fun i => if d i ≤ m then f i else 0
  have h1 (i : ℕ) : ‖r i‖ ≤ g i := by
    unfold r
    split
    · exact h0 i
    · simpa only [norm_zero] using b.1 i
  have h2 (i : ℕ) : ‖f i - r i‖ ≤ g i * Real.exp (-(σ*m)) := by
    unfold r
    split_ifs with he
    · rw [sub_self,norm_zero]
      exact mul_nonneg (b.1 _) (Real.exp_pos _).le
    rw [sub_zero, Real.exp_neg,← div_eq_mul_inv]
    apply (le_div_iff₀ (Real.exp_pos _)).2
    exact (mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr
      (mul_le_mul_of_nonneg_left (by exact_mod_cast (not_le.mp he).le) hs.le))
      (norm_nonneg _)).trans (hg i)
  have hc : SumBudget (fun i => g i * Real.exp (-(σ*m))) (C * Real.exp (-(σ*m))) :=
    ⟨fun i => mul_nonneg (b.1 _) (Real.exp_pos _).le,b.2.1.mul_right _,
      by rw [tsum_mul_right]; exact mul_le_mul_of_nonneg_right b.2.2 (Real.exp_pos _).le⟩
  have a := total b h0
  have a' := total (f := r) b h1
  refine ⟨a.2,a'.2,?_⟩
  change ‖(∑' i, f i) - ∑' i, r i‖ ≤ _
  rw [← a.1.tsum_sub a'.1]
  exact (total (f := fun i => f i - r i) hc h2).2

omit [CompleteSpace E] in
lemma chop_eq (m : ℕ) (g : ℕ → E) (h : ∀ i, d i ≤ m → f i = g i) :
    chop m d f = chop m d g := by
  apply tsum_congr
  intro i
  split_ifs with hi
  · exact h i hi
  · rfl

end General
end Disk.Cut
