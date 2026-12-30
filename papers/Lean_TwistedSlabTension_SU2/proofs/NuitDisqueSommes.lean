import NuitDisqueRiemann

/-!
Square-grid averages are affine on constants, and positive.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Grid
open Filter Set MeasureTheory
set_option maxHeartbeats 450000

variable {n : ℕ} {u t : ℝ}

lemma mean_mono {f g : ℝ → ℝ} (h : ∀ x, f x ≤ g x) :
    mean n u t f ≤ mean n u t g := by
  unfold mean
  exact mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun _ _ => h _) (by positivity)

lemma mean_const (hn : 0 < n) (a : ℝ) : mean n u t (fun _ => a) = a := by
  have hp : (n:ℝ) ≠ 0 := by positivity
  simp [mean,hp]

lemma mean_add (f g : ℝ → ℝ) :
    mean n u t (fun x => f x + g x) = mean n u t f + mean n u t g := by
  simp only [mean,Finset.sum_add_distrib,mul_add]

lemma mean_mul (a : ℝ) (f : ℝ → ℝ) :
    mean n u t (fun x => a * f x) = a * mean n u t f := by
  unfold mean
  rw [← Finset.mul_sum,mul_left_comm]

lemma mean2_mono {f g : ℝ × ℝ → ℝ} (h : ∀ p, f p ≤ g p) :
    mean2 n u t f ≤ mean2 n u t g := by
  unfold mean2
  exact mean_mono fun _ => mean_mono fun _ => h _

lemma mean2_const (hn : 0 < n) (a : ℝ) : mean2 n u t (fun _ => a) = a := by
  unfold mean2
  simp_rw [mean_const hn]

lemma mean2_add (f g : ℝ × ℝ → ℝ) :
    mean2 n u t (fun x => f x + g x) = mean2 n u t f + mean2 n u t g := by
  unfold mean2
  simp_rw [mean_add]

lemma mean2_mul (a : ℝ) (f : ℝ × ℝ → ℝ) :
    mean2 n u t (fun x => a * f x) = a * mean2 n u t f := by
  unfold mean2
  simp_rw [mean_mul]

lemma mean2_swap (f : ℝ × ℝ → ℝ) :
    mean2 n u t (fun x => f (x.2,x.1)) = mean2 n u t f := by
  unfold mean2 mean
  rw [← Finset.mul_sum,← Finset.mul_sum,Finset.sum_comm]

lemma mean2_affine (hn : 0 < n) (a b d : ℝ) (f g : ℝ × ℝ → ℝ) :
    mean2 n u t (fun x => a + b * f x + d * g x) =
      a + b * mean2 n u t f + d * mean2 n u t g := by
  rw [mean2_add,mean2_add,mean2_const hn,mean2_mul,mean2_mul]

#print axioms mean2_affine
end Disk.Grid
