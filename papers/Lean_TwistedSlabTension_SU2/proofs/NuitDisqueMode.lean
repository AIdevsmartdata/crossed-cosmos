import YM.RG.PathActions

/-!
The exact zero-frequency metric, including the direct action weight.
Applications may index the array by centre, colour, and signed channel.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG
set_option maxHeartbeats 850000

variable {G : Gauge} (R : PathData G) (c : Clip)
    {α : Type*} [Fintype α]

def row (x : PlaqAxes → ℝ) (i : PlaqAxes) : ℝ := ∑ j, R.symbol0 i j * x j

def norm (x : α → PlaqAxes → ℝ) : ℝ := ∑ a, ∑ i, x a i ^ 2

lemma row_sq (x : PlaqAxes → ℝ) (k : PlaqAxes) :
    row R x k ^ 2 = ∑ i, ∑ j, (R.symbol0 k i * R.symbol0 k j) * (x i * x j) := by
  unfold row
  rw [sq, Finset.sum_mul]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun j _ => by ring

lemma zero_mode (h : R.metric_zero c) (x : PlaqAxes → ℝ) :
    c.direct * (∑ i, x i ^ 2) + (∑ k, row R x k ^ 2) = ∑ i, x i ^ 2 := by
  have hr : (∑ k, row R x k ^ 2) =
      ∑ i, ∑ j, (∑ k, R.symbol0 k i * R.symbol0 k j) * (x i * x j) := by
    simp_rw [row_sq]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun j _ => (Finset.sum_mul _ _ _).symm
  have hd : c.direct * (∑ i, x i ^ 2) =
      ∑ i, ∑ j, (if i = j then c.direct else 0) * (x i * x j) := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by simp [ite_mul, sq]
  rw [hd,hr,← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.sum_add_distrib]
  unfold PathData.metric_zero at h
  simp_rw [← add_mul, h]
  simp [ite_mul,sq]

theorem metric (h : R.metric_zero c) (x : α → PlaqAxes → ℝ) :
    c.direct * norm x + norm (fun a => row R (x a)) = norm x := by
  unfold norm
  rw [Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun a _ => zero_mode R c h (x a)

#print axioms metric
end Disk.Mode
