import NuitAireBDistance

/-!
Comparison between two temporal periods. Bounds depend only on
positive trace remainders. No nondegeneracy of an inserted trace is needed.
-/
set_option autoImplicit false
noncomputable section
namespace Area
open MeasureTheory
set_option maxHeartbeats 850000

lemma division_error {a x y r : ℝ} (ha : 0 < a) (hr : 0 ≤ r)
    (hy : y = a*(1+r)) (hx : |x| ≤ y) : |x/y - x/a| ≤ r := by
  have hp : 0 < y := hy.symm ▸ (by positivity : 0 < a*(1+r))
  have hb : |x/y| ≤ 1 := by rw [abs_div,abs_of_pos hp,div_le_iff₀ hp,one_mul]; exact hx
  have he : x/y - x/a = -(x/y)*r := by
    rw [hy]
    have hr' : 0 < 1+r := by positivity
    field_simp
    ring
  rw [he,abs_mul,abs_neg,abs_of_nonneg hr]
  exact mul_le_of_le_one_left hr hb

lemma division_triangle {x y x' y' a a' r r' z : ℝ}
    (h : |x/y - x/a| ≤ r) (h' : |x'/y' - x'/a'| ≤ r') (hz : |x/a - x'/a'| ≤ z) :
    |x/y - x'/y'| ≤ r + r' + z := by
  rw [abs_le] at h h' hz ⊢
  constructor <;> linarith only [h,h',hz]

theorem Model.compare {Y : ℕ → ℝ} {w : ℕ → ℕ → ℝ} {E : ℕ → ℝ} (D : Model Y w E)
    {v s t t' : ℕ} (hv : 0 < v) (hs : v < s) (ht : s < t) (ht' : s < t')
    {a : ℝ} (ha : 0 < a) {r : ℕ → ℝ} (hr : ∀ n : ℕ, 0 < n → 0 ≤ r n)
    (hy : ∀ n : ℕ, 0 < n → Y n = a^n * (1+r n))
    (hw : ∀ u n : ℕ, 0 < u → u < n → |w u n| ≤ Y n) :
    |w v t / Y t - w v t' / Y t'| ≤
      r t + r t' + Real.sqrt ((1+r (2*s)) * (r (2*(t-s))+r (2*(t'-s)))) := by
  refine division_triangle (division_error (pow_pos ha t) (hr _ (by omega))
    (hy _ (by omega)) (hw _ _ hv (by omega)))
    (division_error (pow_pos ha t') (hr _ (by omega))
      (hy _ (by omega)) (hw _ _ hv (by omega))) ?_
  obtain ⟨X,_,_,_,_,_,_,μ,_,d,K,L,B,hK,hL,hB,sK,sL,bB,hY,hW,_⟩ := D
  have hZ := fun i hi => (hY i hi).symm.trans (hy i hi)
  have h₀ : W μ K L B (2*v) (2*s) ≤ Z μ K (2*s) := by
    rw [← hW _ _ (by omega) (by omega),← hY _ (by omega)]
    exact (le_abs_self _).trans (hw _ _ (by omega) (by omega))
  rw [hW v t hv (by omega),hW v t' hv (by omega)]
  exact band_diff μ hK hL hB sK sL bB ha hZ hr hv hs ht ht' h₀

#print axioms Model.compare
end Area
